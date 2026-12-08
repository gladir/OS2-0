{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MANETTE - Manette de jeu : essai et informations sur les
                manettes USB (Xbox 360, Xbox One/Series, HID) branchees,
                par le pilote GAMEPAD.DLL (dossier Multimedia du bureau).
}

{ MANETTE [/TEST]

  Manette de jeu sert a essayer la manette en service et a savoir ce
  qu'elle est. La fenetre (Presentation Manager, apparence d'OS/2 Warp 3)
  a trois vues, choisies par les onglets du haut ou par le menu Affichage :

  - Test : une manette dessinee dont les boutons s'allument quand on les
    presse (A, B, X, Y, LB, RB, View, Menu, Xbox, Partager, clics des
    sticks, croix), les deux sticks en cercle avec un point qui bouge et
    leurs valeurs (-32768 a 32767), les gachettes en barres (0 a 255), la
    croix en angle (hat), les 32 boutons du masque, le nombre de rapports
    recus et leur debit par seconde ;
  - Informations : VID/PID, fabricant, produit, numero de serie,
    protocole, vitesse USB, controleur hote et port, points d'acces,
    intervalle, nombre de boutons et d'axes, vibreur, erreurs, puis la
    liste des controleurs USB (GpHostCount, GpHostInfo) et de leurs ports
    racine (GpPortInfo) ;
  - Donnees brutes : le dernier rapport recu en hexadecimal (GpRaw) et
    les descripteurs USB (GpDesc) en hexadecimal avec un court decodage
    (appareil, configuration, interface, point d'acces, HID).

  Les boutons 1 a 4 en haut a droite (ou le menu Manette, ou les touches
  1 a 4) choisissent la manette ; un voyant vert indique celles qui sont
  branchees. Manette -> Vibrations... ouvre une boite de dialogue avec un
  curseur par moteur (gauche : gros moteur, droit : petit) et le bouton
  Tester les vibrations, qui joue un court motif.

  Pilote : GAMEPAD.DLL (DLL/GAMEPAD.PAS) est chargee a la demande par
  DosLoadModule et ses fonctions sont cherchees par leur nom
  (DosQueryProcAddr) : sans la DLL, le programme demarre quand meme et
  explique ce qui manque. Le pilote est scrute (pas d'interruption) :
  une minuterie de 30 ms appelle GpPoll pour chacune des 4 manettes
  (Affichage -> Actualisation automatique ; F5 relit tout).

  Dessin : toute la zone cliente est dessinee dans une image en memoire
  de 632 x 420 points (16 couleurs du VGA, police 8 x 16 lue par
  VioGetFont) ; seule la partie qui a change depuis l'image precedente
  est recopiee par GpiDrawBits. Les minuteries de la fenetre sont
  arretees tant qu'une boite de message ou de dialogue est ouverte (la
  boite des vibrations a sa propre minuterie, qui continue de servir le
  pilote).

  Fichier -> Enregistrer le rapport ecrit tout (manettes, etats, rapports
  bruts, descripteurs, controleurs et ports) dans C:\MANETTE.TXT.

  MANETTE /TEST ecrit les informations, quelques etats lus et la duree du
  dessin d'une image sur COM1, sans ouvrir de fenetre (essais
  automatiques) ; MANETTE /TEST /CON les ecrit sur la sortie standard a
  la place (lance depuis la console serie, la sortie standard va deja sur
  COM1 : ecrire aux deux endroits doublerait chaque ligne). }

Program Manette;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PLong = ^LongInt;

Const
  { zone cliente et image en memoire }
  CW = 632; CH = 420;
  BW = 632; BH = 420;
  TopH = 26;                       { barre des onglets et des manettes }
  BodyY1 = 28; BodyY2 = 397;       { corps de la vue }
  StatY = 400;                     { barre d'etat }
  TxtRows = 22;                    { lignes visibles des vues de texte }
  TxtY0 = 33;
  MaxLines = 600;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_QUERY = $10; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30;
  MB_MOVEABLE = $4000; MBID_OK = 1;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  WC_BUTTON = $FFFF0003;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400; BN_CLICKED = 1;

  { commandes }
  cmSave = 100; cmQuit = 101;
  cmScan = 110; cmPad0 = 111; cmVib = 115;
  cmView0 = 120; cmAuto = 123;
  cmHelp = 130; cmBtnHelp = 131; cmAbout = 132;

  { boite des vibrations }
  ID_VTEST = 201; ID_VSTOP = 202; ID_VCLOSE = 203;
  VDW = 380; VDH = 214;

  { minuteries }
  TM_POLL = 1; TM_VIB = 2;
  PollMs = 30;

  { couleurs : les 16 du VGA (indices de la palette de l'image) }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);

  { couleurs RVB pour le dessin GPI de la boite des vibrations }
  rGris = $C0C0C0; rBlanc = $FFFFFF; rNoir = $000000; rOmbre = $808080; rBleu = $000080;
  rCyan = $008080; rRouge = $800000;

  { noms des 32 boutons du masque (cases de la vue Test) }
  BtnName : Array[0..15] Of String[4] = (
    'A', 'B', 'X', 'Y', 'LB', 'RB', 'View', 'Menu', 'LS', 'RS', 'Xbox', 'Haut', 'Bas', 'Gch', 'Drt', 'Part');
  BtnLong : Array[0..15] Of String[24] = (
    'A', 'B', 'X', 'Y', 'LB ('#130'paule gauche)', 'RB ('#130'paule droite)',
    'View / Back', 'Menu / Start', 'LS (clic stick gauche)', 'RS (clic stick droit)',
    'Guide (bouton Xbox)', 'Croix : haut', 'Croix : bas', 'Croix : gauche', 'Croix : droite',
    'Share / Partager');
  HatName : Array[0..7] Of String[12] = (
    'haut', 'haut-droite', 'droite', 'bas-droite', 'bas', 'bas-gauche', 'gauche', 'haut-gauche');
  HatDX : Array[0..7] Of LongInt = (0, 21, 30, 21, 0, -21, -30, -21);
  HatDY : Array[0..7] Of LongInt = (-30, -21, 0, 21, 30, 21, 0, -21);
  ViewName : Array[0..2] Of String[16] = ('Test', 'Informations', 'Donn'#130'es brutes');

  { motif de Tester les vibrations : gauche, droit, duree en ms }
  PatN = 9;
  PatL : Array[0..8] Of LongInt = (255, 0, 0, 0, 128, 0, 255, 255, 0);
  PatR : Array[0..8] Of LongInt = (0, 0, 255, 0, 0, 128, 255, 0, 0);
  PatT : Array[0..8] Of LongInt = (400, 150, 400, 150, 300, 300, 500, 100, 0);

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH, PaintH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  BigBuf : Array[0..3071] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;

  { image en memoire (8 bits par point, palette des 16 couleurs du VGA) }
  Fb, Prev : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  PrevOk : Boolean;

  { GAMEPAD.DLL }
  DllH, DllState, OpenRc : LongInt;   { DllState : 0 absente, 1 incomplete, 2 prete }
  FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnRaw, FnDesc : LongInt;
  FnHostCount, FnHostInfo, FnPortInfo : LongInt;
  DllMissing : String[40];

  { etat des manettes }
  NPads, CurPad, View, TopLine, NLines : LongInt;
  St : Array[0..3, 0..15] Of LongInt;          { TGpState de chaque manette }
  PollRc : Array[0..3] Of LongInt;
  LastSt : Array[0..15] Of LongInt;
  Info : Array[0..127] Of LongInt;             { TGpInfo de la manette choisie }
  InfoRc : LongInt;
  Raw : Array[0..1023] Of Byte;
  RawLen : LongInt;
  Desc : Array[0..4095] Of Byte;
  DescLen : LongInt;
  HostBuf, PortBuf : Array[0..31] Of LongInt;
  Lines : Array[0..MaxLines - 1] Of String[90];
  AutoOn, Dirty, TimerOn : Boolean;
  InDlg : LongInt;
  RateT0, RateN0, Rate, LastInfoT, LastMask, NextDraw : LongInt;
  DrawPending : Boolean;
  TestEnv : Boolean;
  VibL, VibR, VibRc : LongInt;

  { boite des vibrations }
  VibFr, VibCl, VibEnd, VibSel, VibDrag, PatStep, PatLeft, VibBtnTest : LongInt;
  VibReg : Boolean;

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

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf), S);
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf2), S);
  Z2 := LongInt(@ZBuf2);
End;

{ chaine ASCIIZ a l'adresse A (au plus N caracteres) }
Function ZStr(A, N : LongInt) : String;
Var S : String; P : PBytes; K : LongInt;
Begin
  S := '';
  P := Pointer(A);
  K := 0;
  While (K < N) And (K < 250) And (P^[K] <> 0) Do
  Begin
    If P^[K] >= 32 Then S := S + Chr(P^[K]) Else S := S + '.';
    Inc(K);
  End;
  ZStr := S;
End;

Procedure BigAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BigLen < SizeOf(BigBuf) - 2 Then
    Begin
      BigBuf[BigLen] := Ord(S[K]);
      Inc(BigLen);
    End;
  BigBuf[BigLen] := 0;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure WrL(A, V : LongInt);
Begin
  PLong(A)^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := PLong(A)^;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function LPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  LPad := S;
End;

Function RPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  RPad := S;
End;

Function HexN(V, N : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do S := S + Dg[((V Shr (K * 4)) And 15) + 1];
  HexN := S;
End;

Function Hex2(V : LongInt) : String;
Begin
  Hex2 := HexN(V, 2);
End;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := HexN(V, 4);
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexN(V, 8);
End;

{ version BCD (0200h -> 2.00) }
Function Bcd(V : LongInt) : String;
Var S : String;
Begin
  S := HexN((V Shr 8) And 255, 2);
  If S[1] = '0' Then S := Copy(S, 2, 1);
  Bcd := S + '.' + HexN(V And 255, 2);
End;

Function MsNow : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsNow := T;
End;

Function OuiNon(B : Boolean) : String;
Begin
  If B Then OuiNon := 'oui' Else OuiNon := 'non';
End;

{ COM1 (mode /TEST) }
Procedure ComOut(S : String);
Var I, C : LongInt;
Begin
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

{ ==================================================================== }
{ GAMEPAD.DLL (chargee a la demande)                                     }
{ ==================================================================== }

{ appel d'une exportation de la DLL : 3 parametres au plus (les
  parametres en trop ne sont pas lus ; la pile est remise par ESP) }
Function GpCall(F, P1, P2, P3 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  GpCall := R;
End;

Function GetFn(N : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(DllH, 0, Z(N), LongInt(@F)) <> 0 Then F := 0;
  If (F = 0) And (DllMissing = '') Then DllMissing := N;
  GetFn := F;
End;

Procedure LoadDll;
Var Fail : Array[0..63] Of Byte;
Begin
  DllState := 0; DllH := 0; DllMissing := ''; OpenRc := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  FnRaw := 0; FnDesc := 0; FnHostCount := 0; FnHostInfo := 0; FnPortInfo := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@DllH)) <> 0 Then
  Begin
    DllH := 0;
    Exit;
  End;
  FnOpen := GetFn('GpOpen');
  FnClose := GetFn('GpClose');
  FnCount := GetFn('GpCount');
  FnPoll := GetFn('GpPoll');
  FnInfo := GetFn('GpInfo');
  FnRumble := GetFn('GpRumble');
  FnRaw := GetFn('GpRaw');
  FnDesc := GetFn('GpDesc');
  FnHostCount := GetFn('GpHostCount');
  FnHostInfo := GetFn('GpHostInfo');
  FnPortInfo := GetFn('GpPortInfo');
  If (FnOpen = 0) Or (FnPoll = 0) Or (FnInfo = 0) Or (FnCount = 0) Then DllState := 1
  Else DllState := 2;
End;

Function DllReady : Boolean;
Begin
  DllReady := (DllState = 2) And (OpenRc >= 0);
End;

Procedure GpStart;
Begin
  OpenRc := 0;
  If DllState = 2 Then OpenRc := GpCall(FnOpen, 0, 0, 0);
End;

Procedure GpStop;
Begin
  If (DllState = 2) And (OpenRc >= 0) Then Dummy := GpCall(FnClose, 0, 0, 0);
End;

Function Connected(P : LongInt) : Boolean;
Begin
  Connected := DllReady And (PollRc[P] = 0) And (St[P][0] <> 0);
End;

{ lit l'etat des manettes connues du pilote et de la manette choisie
  (GpPoll sert aussi les controleurs : la manette 1 est toujours lue, ce
  qui suffit a voir une nouvelle manette branchee) }
Procedure PollAll;
Var P : LongInt;
Begin
  For P := 0 To 3 Do
  Begin
    FillChar(St[P], 64, 0);
    St[P][10] := -1;
    PollRc[P] := 1;
    If DllReady And ((P = 0) Or (P < NPads) Or (P = CurPad)) Then
      PollRc[P] := GpCall(FnPoll, P, LongInt(@St[P]), 0);
  End;
  If DllReady Then NPads := GpCall(FnCount, 0, 0, 0) Else NPads := 0;
  If (NPads < 0) Or (NPads > 4) Then NPads := 0;
End;

Procedure ReadInfo(P : LongInt);
Begin
  FillChar(Info, SizeOf(Info), 0);
  InfoRc := 87;
  If DllReady Then InfoRc := GpCall(FnInfo, P, LongInt(@Info), 0);
End;

Procedure ReadRaw(P : LongInt);
Begin
  RawLen := 0;
  If DllReady And (FnRaw <> 0) Then RawLen := GpCall(FnRaw, P, LongInt(@Raw), SizeOf(Raw));
  If (RawLen < 0) Or (RawLen > SizeOf(Raw)) Then RawLen := 0;
End;

Procedure ReadDesc(P : LongInt);
Begin
  DescLen := 0;
  If DllReady And (FnDesc <> 0) Then DescLen := GpCall(FnDesc, P, LongInt(@Desc), SizeOf(Desc));
  If (DescLen < 0) Or (DescLen > SizeOf(Desc)) Then DescLen := 0;
End;

Function Rumble(P, L, R : LongInt) : LongInt;
Begin
  Rumble := -1;
  If DllReady And (FnRumble <> 0) Then Rumble := GpCall(FnRumble, P, L, R);
End;

{ ==================================================================== }
{ Textes des informations                                               }
{ ==================================================================== }

Function InfoS(O : LongInt) : String;
Begin
  InfoS := ZStr(LongInt(@Info) + O, 63);
End;

Function HostTypeName(T : LongInt) : String;
Begin
  Case T Of
    1 : HostTypeName := 'UHCI';
    2 : HostTypeName := 'OHCI';
    3 : HostTypeName := 'EHCI';
    4 : HostTypeName := 'xHCI';
  Else
    HostTypeName := 'type ' + IStr(T);
  End;
End;

Function SpeedName(V : LongInt) : String;
Begin
  Case V Of
    0 : SpeedName := 'basse vitesse (1,5 Mb/s)';
    1 : SpeedName := 'pleine vitesse (12 Mb/s)';
    2 : SpeedName := 'haute vitesse (480 Mb/s)';
    3 : SpeedName := 'super vitesse (5 Gb/s)';
  Else
    SpeedName := 'vitesse ' + IStr(V);
  End;
End;

Function SpeedShort(V : LongInt) : String;
Begin
  Case V Of
    0 : SpeedShort := 'basse';
    1 : SpeedShort := 'pleine';
    2 : SpeedShort := 'haute';
    3 : SpeedShort := 'super';
  Else
    SpeedShort := '?';
  End;
End;

Function ProtoName : String;
Var S : String;
Begin
  S := InfoS(320);
  If S = '' Then
    Case Info[2] Of
      1 : S := 'Xbox 360 (XInput)';
      2 : S := 'Xbox One/Series (GIP)';
      3 : S := 'HID manette/joystick';
    Else
      S := 'inconnu';
    End;
  ProtoName := S;
End;

Function ClassName(C : LongInt) : String;
Begin
  Case C Of
    0 : ClassName := 'par interface';
    3 : ClassName := 'HID';
    9 : ClassName := 'concentrateur';
    $58 : ClassName := 'Xbox (XID)';
    $FF : ClassName := 'propre au fabricant';
  Else
    ClassName := 'classe ' + Hex2(C) + 'h';
  End;
End;

Function PadTitle : String;
Var S : String;
Begin
  S := InfoS(192);
  If S = '' Then S := InfoS(128);
  If S = '' Then S := 'Manette USB';
  PadTitle := S;
End;

{ une ligne de texte ; coupee a 74 colonnes (largeur de la vue), la
  suite en retrait sur les lignes suivantes }
Procedure AddL(S : String);
Var K, Ind, Cut : LongInt; Pre : String;
Begin
  Ind := 0;
  While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
  If Ind > 20 Then Ind := 20;
  Pre := '';
  For K := 1 To Ind + 4 Do Pre := Pre + ' ';
  While (Length(S) > 74) And (NLines < MaxLines) Do
  Begin
    Cut := 74;
    While (Cut > Ind + 12) And (S[Cut] <> ' ') Do Dec(Cut);
    If Cut <= Ind + 12 Then Cut := 74;
    Lines[NLines] := Copy(S, 1, Cut);
    Inc(NLines);
    S := Pre + Copy(S, Cut + 1, 255);
  End;
  If NLines < MaxLines Then
  Begin
    Lines[NLines] := S;
    Inc(NLines);
  End;
End;

{ titre de section (marque #1 : dessine en bleu et souligne) }
Procedure AddT(S : String);
Begin
  If NLines > 0 Then AddL('');
  AddL(#1 + S);
End;

Procedure AddKV(K, V : String);
Begin
  AddL('  ' + RPad(K, 22) + ': ' + V);
End;

Function HatStr(H : LongInt) : String;
Begin
  If (H >= 0) And (H <= 7) Then HatStr := IStr(H) + ' (' + HatName[H] + ')'
  Else HatStr := IStr(H) + ' (rien)';
End;

{ etat lu, sur une ligne }
Function StateLine(P : LongInt) : String;
Begin
  StateLine := 'B=' + Hex8(St[P][1]) + ' LX=' + IStr(St[P][2]) + ' LY=' + IStr(St[P][3]) +
               ' RX=' + IStr(St[P][4]) + ' RY=' + IStr(St[P][5]) + ' LT=' + IStr(St[P][6]) +
               ' RT=' + IStr(St[P][7]) + ' Hat=' + IStr(St[P][10]) + ' N=' + IStr(St[P][8]);
End;

Procedure AddPadList;
Var P : LongInt; S : String; Sv : Array[0..127] Of LongInt;
Begin
  AddT('Manettes connues du pilote : ' + IStr(NPads));
  Move(Info, Sv, SizeOf(Info));
  For P := 0 To 3 Do
  Begin
    ReadInfo(P);
    S := '  Manette ' + IStr(P + 1) + ' : ';
    If Connected(P) Then S := S + 'branch'#130'e'
    Else If P < NPads Then S := S + 'd'#130'branch'#130'e'
    Else S := S + 'aucune';
    If (P < NPads) And (InfoRc = 0) And ((Info[0] <> 0) Or (Info[1] <> 0)) Then
      S := S + ' - ' + Hex4(Info[0]) + ':' + Hex4(Info[1]) + ' ' + PadTitle + ' (' + ProtoName + ')';
    AddL(S);
  End;
  Move(Sv, Info, SizeOf(Info));
End;

Procedure AddPadInfo(P : LongInt);
Var S : String; B : LongInt;
Begin
  ReadInfo(P);
  AddT('Manette ' + IStr(P + 1) + ' : ' + PadTitle);
  If InfoRc <> 0 Then
  Begin
    AddL('  GpInfo a rendu ' + IStr(InfoRc) + ' : aucune information.');
    Exit;
  End;
  If Connected(P) Then S := 'branch'#130'e et pr'#136'te'
  Else If PollRc[P] = 1 Then S := 'd'#130'branch'#130'e'
  Else S := 'absente (GpPoll = ' + IStr(PollRc[P]) + ')';
  AddKV('Etat', S);
  If (Info[0] = 0) And (Info[1] = 0) Then Exit;
  AddKV('VID / PID', Hex4(Info[0]) + 'h / ' + Hex4(Info[1]) + 'h');
  S := InfoS(128); If S = '' Then S := '(aucun)';
  AddKV('Fabricant', S);
  S := InfoS(192); If S = '' Then S := '(aucun)';
  AddKV('Produit', S);
  S := InfoS(256); If S = '' Then S := '(aucun)';
  AddKV('Num'#130'ro de s'#130'rie', S);
  AddKV('Protocole', ProtoName + ' [' + IStr(Info[2]) + ']');
  AddKV('USB', Bcd(Info[7]) + ', ' + SpeedName(Info[6]));
  AddKV('Version de l''appareil', Bcd(Info[8]) + ' (bcdDevice)');
  S := HostTypeName(Info[3]) + ' n'#248 + IStr(Info[4]);
  If InfoS(384) <> '' Then S := S + ' - ' + InfoS(384);
  AddKV('Contr'#147'leur h'#147'te', S);
  AddKV('Port racine', IStr(Info[5]) + ', adresse USB ' + IStr(Info[10]));
  B := Info[18];
  AddKV('Interface', 'classe ' + Hex2(B And 255) + 'h (' + ClassName(B And 255) + '), sous-classe ' +
        Hex2((B Shr 8) And 255) + 'h, protocole ' + Hex2((B Shr 16) And 255) + 'h');
  S := 'entr'#130'e ' + Hex2(Info[11]) + 'h, sortie ';
  If Info[12] = 0 Then S := S + 'aucune' Else S := S + Hex2(Info[12]) + 'h';
  AddKV('Points d''acc'#138's', S);
  AddKV('Intervalle', IStr(Info[13]) + ' ms');
  AddKV('Paquet du point 0', IStr(Info[9]) + ' octets');
  AddKV('Taille d''un rapport', IStr(Info[17]) + ' octets');
  AddKV('Boutons / axes', IStr(Info[14]) + ' / ' + IStr(Info[15]));
  AddKV('Vibrations', OuiNon(Info[16] <> 0));
  AddKV('Erreurs de transfert', IStr(Info[19]));
  AddKV('Rapports re'#135'us', IStr(St[P][8]));
End;

Procedure AddHosts;
Var H, N, K, NP, T, E : LongInt; S : String;
Begin
  If FnHostCount = 0 Then N := 0 Else N := GpCall(FnHostCount, 0, 0, 0);
  If Not DllReady Then N := 0;
  AddT('Contr'#147'leurs USB : ' + IStr(N));
  If Not DllReady Then AddL('  (pilote absent : liste indisponible)')
  Else If N <= 0 Then AddL('  (aucun contr'#147'leur USB trouv'#130' sur le bus PCI)');
  For H := 0 To N - 1 Do
  Begin
    FillChar(HostBuf, SizeOf(HostBuf), 0);
    If GpCall(FnHostInfo, H, LongInt(@HostBuf), 0) <> 0 Then Continue;
    T := HostBuf[0];
    S := '  ' + IStr(H) + ' : ' + HostTypeName(T);
    If ZStr(LongInt(@HostBuf) + 64, 63) <> '' Then S := S + ' - ' + ZStr(LongInt(@HostBuf) + 64, 63);
    S := S + ', PCI ' + Hex4(HostBuf[1]) + ':' + Hex4(HostBuf[2]);
    AddL(S);
    S := '      bus ' + IStr((HostBuf[3] Shr 8) And 255) + ', p'#130'riph. ' + IStr((HostBuf[3] Shr 3) And 31) +
         ', fonction ' + IStr(HostBuf[3] And 7);
    If T = 1 Then S := S + ', E/S ' + Hex4(HostBuf[4]) + 'h' Else S := S + ', m'#130'moire ' + Hex8(HostBuf[4]) + 'h';
    S := S + ', IRQ ' + IStr(HostBuf[6]) + ', ' + IStr(HostBuf[5]) + ' port(s), ';
    Case HostBuf[7] Of
      0 : S := S + 'pr'#136't';
      1 : S := S + 'en erreur';
      2 : S := S + 'laiss'#130' au BIOS';
    Else
      S := S + 'Etat ' + IStr(HostBuf[7]);
    End;
    AddL(S);
    NP := HostBuf[5];
    If NP > 15 Then NP := 15;
    If FnPortInfo = 0 Then NP := 0;
    K := 1;
    While K <= NP Do
    Begin
      FillChar(PortBuf, SizeOf(PortBuf), 0);
      If GpCall(FnPortInfo, H, K, LongInt(@PortBuf)) <> 0 Then
        S := '      Port ' + LPad(IStr(K), 2) + ' : (GpPortInfo en erreur)'
      Else If PortBuf[0] = 0 Then
      Begin
        { ports vides consecutifs sur une seule ligne }
        E := K;
        While (E < NP) And (GpCall(FnPortInfo, H, E + 1, LongInt(@PortBuf)) = 0) And (PortBuf[0] = 0) Do Inc(E);
        If E > K Then S := '      Ports ' + IStr(K) + ' ' + #133 + ' ' + IStr(E) + ' : (vides)'
        Else S := '      Port ' + LPad(IStr(K), 2) + ' : (vide)';
        K := E;
      End
      Else
      Begin
        S := '      Port ' + LPad(IStr(K), 2) + ' : ' + Hex4(PortBuf[4]) + ':' + Hex4(PortBuf[5]) + ' ' +
             SpeedShort(PortBuf[2]) + ' adr. ' + IStr(PortBuf[3]) + ' cl. ' + Hex2(PortBuf[6]) + 'h';
        If PortBuf[1] = 0 Then S := S + ' (d'#130'sactiv'#130')';
        If ZStr(LongInt(@PortBuf) + 64, 63) <> '' Then S := S + ' - ' + ZStr(LongInt(@PortBuf) + 64, 63);
        If PortBuf[7] >= 0 Then S := S + ' [manette ' + IStr(PortBuf[7] + 1) + ']';
      End;
      AddL(S);
      Inc(K);
    End;
  End;
End;

{ lignes d'en-tete quand la DLL ou les manettes manquent }
Procedure AddDllState;
Begin
  If DllState = 0 Then
  Begin
    AddT('GAMEPAD.DLL est introuvable');
    AddL('  Le pilote des manettes USB n''est pas install'#130' (C:\GAMEPAD.DLL).');
  End
  Else If DllState = 1 Then
  Begin
    AddT('GAMEPAD.DLL est incompl'#138'te');
    AddL('  La fonction ' + DllMissing + ' manque : la DLL n''est pas la bonne version.');
  End
  Else If OpenRc < 0 Then
  Begin
    AddT('GpOpen a '#130'chou'#130);
    AddL('  Le pilote a rendu l''erreur ' + IStr(OpenRc) + ' (contr'#147'leurs USB introuvables ?).');
  End;
End;

{ octets en hexadecimal, 16 par ligne ; Org : decalage affiche du 1er }
Procedure AddHexDump(P : PBytes; N, Org : LongInt);
Var K, J : LongInt; S, A : String;
Begin
  K := 0;
  While K < N Do
  Begin
    S := '  ' + Hex4(Org + K) + ': ';
    A := '';
    For J := 0 To 15 Do
      If K + J < N Then
      Begin
        S := S + Hex2(P^[K + J]) + ' ';
        If (P^[K + J] >= 32) And (P^[K + J] < 127) Then A := A + Chr(P^[K + J]) Else A := A + '.';
      End
      Else S := S + '   ';
    AddL(S + ' ' + A);
    K := K + 16;
  End;
End;

Function W16(P : PBytes; O : LongInt) : LongInt;
Begin
  W16 := P^[O] Or (P^[O + 1] Shl 8);
End;

{ descripteurs : un en-tete, un decodage et les octets de chacun }
Procedure AddDescs;
Var O, L, T, A : LongInt; P : PBytes; S : String;
Begin
  AddT('Descripteurs (GpDesc) : ' + IStr(DescLen) + ' octets');
  If DescLen = 0 Then
  Begin
    AddL('  (aucun)');
    Exit;
  End;
  P := @Desc;
  O := 0;
  While O + 2 <= DescLen Do
  Begin
    L := P^[O]; T := P^[O + 1];
    If (L < 2) Or (O + L > DescLen) Then
    Begin
      AddL('  ' + Hex4(O) + ': longueur invalide (' + IStr(L) + '), reste non d'#130'cod'#130' :');
      AddHexDump(@P^[O], DescLen - O, O);
      Exit;
    End;
    S := '';
    Case T Of
      1 :
        If L >= 18 Then
        Begin
          AddL('  Appareil (01h, ' + IStr(L) + ' octets) : USB ' + Bcd(W16(P, O + 2)) + ', classe ' + Hex2(P^[O + 4]) + 'h/' +
               Hex2(P^[O + 5]) + 'h/' + Hex2(P^[O + 6]) + 'h, paquet 0 : ' + IStr(P^[O + 7]));
          S := '    VID ' + Hex4(W16(P, O + 8)) + 'h PID ' + Hex4(W16(P, O + 10)) + 'h, version ' + Bcd(W16(P, O + 12)) +
               ', cha'#140'nes ' + IStr(P^[O + 14]) + '/' + IStr(P^[O + 15]) + '/' + IStr(P^[O + 16]) +
               ', configurations : ' + IStr(P^[O + 17]);
        End
        Else S := '  Appareil (01h) trop court';
      2 :
        If L >= 9 Then
          S := '  Configuration (02h) : longueur totale ' + IStr(W16(P, O + 2)) + ', interfaces ' + IStr(P^[O + 4]) +
               ', valeur ' + IStr(P^[O + 5]) + ', attributs ' + Hex2(P^[O + 7]) + 'h, ' + IStr(P^[O + 8] * 2) + ' mA'
        Else S := '  Configuration (02h) trop courte';
      4 :
        If L >= 9 Then
          S := '  Interface (04h) : n'#248 + IStr(P^[O + 2]) + ', alternative ' + IStr(P^[O + 3]) + ', points d''acc'#138's ' +
               IStr(P^[O + 4]) + ', classe ' + Hex2(P^[O + 5]) + 'h/' + Hex2(P^[O + 6]) + 'h/' + Hex2(P^[O + 7]) + 'h (' +
               ClassName(P^[O + 5]) + ')'
        Else S := '  Interface (04h) trop courte';
      5 :
        If L >= 7 Then
        Begin
          A := P^[O + 2];
          S := '  Point d''acc'#138's (05h) : ' + Hex2(A) + 'h ';
          If (A And $80) <> 0 Then S := S + 'entr'#130'e' Else S := S + 'sortie';
          Case P^[O + 3] And 3 Of
            0 : S := S + ', contr'#147'le';
            1 : S := S + ', isochrone';
            2 : S := S + ', bloc';
            3 : S := S + ', interruption';
          End;
          S := S + ', paquet ' + IStr(W16(P, O + 4) And $7FF) + ', intervalle ' + IStr(P^[O + 6]);
        End
        Else S := '  Point d''acc'#138's (05h) trop court';
      $21 :
        If L >= 9 Then
          S := '  HID (21h) : version ' + Bcd(W16(P, O + 2)) + ', pays ' + IStr(P^[O + 4]) + ', ' + IStr(P^[O + 5]) +
               ' descripteur(s), type ' + Hex2(P^[O + 6]) + 'h de ' + IStr(W16(P, O + 7)) + ' octets'
        Else S := '  Descripteur 21h (' + IStr(L) + ' octets) : propre au fabricant (Xbox 360)';
    Else
      S := '  Descripteur de type ' + Hex2(T) + 'h (' + IStr(L) + ' octets)';
    End;
    If S <> '' Then AddL(S);
    AddHexDump(@P^[O], L, O);
    O := O + L;
  End;
End;

Procedure AddRaw(P : LongInt);
Begin
  ReadRaw(P);
  AddT('Dernier rapport (GpRaw) : ' + IStr(RawLen) + ' octets, rapport n'#248 + IStr(St[P][8]));
  If RawLen = 0 Then AddL('  (aucun rapport re'#135'u)')
  Else AddHexDump(@Raw, RawLen, 0);
  ReadDesc(P);
  AddDescs;
End;

{ lignes de la vue en cours (Informations ou Donnees brutes) }
Procedure BuildLines;
Begin
  NLines := 0;
  If Not DllReady Then AddDllState;
  If View = 1 Then
  Begin
    If DllReady Then AddPadInfo(CurPad);
    AddPadList;
    AddHosts;
  End
  Else If View = 2 Then
  Begin
    If DllReady Then
    Begin
      AddT('Etat de la manette ' + IStr(CurPad + 1) + ' (GpPoll = ' + IStr(PollRc[CurPad]) + ')');
      AddL('  ' + StateLine(CurPad));
      AddRaw(CurPad);
    End;
  End;
  If TopLine > NLines - TxtRows Then TopLine := NLines - TxtRows;
  If TopLine < 0 Then TopLine := 0;
End;

{ ==================================================================== }
{ Image en memoire                                                      }
{ ==================================================================== }

Procedure InitBmi;
Var I, A : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  Bmi[12] := 1; Bmi[13] := 0;
  Bmi[14] := 8; Bmi[15] := 0;
  For I := 0 To 15 Do
  Begin
    A := 16 + I * 4;
    Bmi[A] := VgaRgb[I] And 255;
    Bmi[A + 1] := (VgaRgb[I] Shr 8) And 255;
    Bmi[A + 2] := (VgaRgb[I] Shr 16) And 255;
  End;
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := PBytes(P)^[K];
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

{ rectangle plein (bornes comprises) }
Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb[B + X1], X2 - X1 + 1, C);
  End;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Box(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Box(X, Y1, X, Y2, C);
End;

Procedure Frame(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

{ relief : clair en haut a gauche, sombre en bas a droite }
Procedure Edge(X1, Y1, X2, Y2, CL, CD : LongInt);
Begin
  HLine(X1, X2, Y1, CL); VLine(X1, Y1, Y2, CL);
  HLine(X1, X2, Y2, CD); VLine(X2, Y1, Y2, CD);
End;

Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cWhite, cBlack);
  Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cGray, cDGray);
End;

Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cDGray, cWhite);
End;

Function ISqrt(V : LongInt) : LongInt;
Var R, Lo, Hi : LongInt;
Begin
  If V <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  { recherche par dichotomie (V < 2^30) }
  Lo := 0; Hi := 32768;
  While Hi - Lo > 1 Do
  Begin
    R := (Lo + Hi) Div 2;
    If R * R <= V Then Lo := R Else Hi := R;
  End;
  ISqrt := Lo;
End;

Procedure Disc(CX, CY, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R - Dy * Dy + R);
    HLine(CX - W, CX + W, CY + Dy, C);
  End;
End;

Procedure Ellipse(CX, CY, RX, RY, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -RY To RY Do
  Begin
    W := ISqrt((RY * RY - Dy * Dy) * RX * RX Div (RY * RY));
    HLine(CX - W, CX + W, CY + Dy, C);
  End;
End;

{ cercle (contour d'un point d'epaisseur) }
Procedure Ring(CX, CY, R, C : LongInt);
Var X, Y, D : LongInt;
Begin
  X := R; Y := 0; D := 1 - R;
  While X >= Y Do
  Begin
    Pix(CX + X, CY + Y, C); Pix(CX - X, CY + Y, C); Pix(CX + X, CY - Y, C); Pix(CX - X, CY - Y, C);
    Pix(CX + Y, CY + X, C); Pix(CX - Y, CY + X, C); Pix(CX + Y, CY - X, C); Pix(CX - Y, CY - X, C);
    Inc(Y);
    If D < 0 Then D := D + 2 * Y + 1
    Else
    Begin
      Dec(X);
      D := D + 2 * (Y - X) + 1;
    End;
  End;
End;

{ rectangle aux coins arrondis (rayon R) }
Procedure RBox(X1, Y1, X2, Y2, R, C : LongInt);
Begin
  Box(X1 + R, Y1, X2 - R, Y2, C);
  Box(X1, Y1 + R, X2, Y2 - R, C);
  Disc(X1 + R, Y1 + R, R, C); Disc(X2 - R, Y1 + R, R, C);
  Disc(X1 + R, Y2 - R, R, C); Disc(X2 - R, Y2 - R, R, C);
End;

{ texte (police 8 x 16 du VGA) }
Procedure Txt(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Y0 : LongInt;
Begin
  If FontH = 0 Then Exit;
  Y0 := Y + (16 - FontH) Div 2;
  For I := 1 To Length(S) Do
  Begin
    If X + (I - 1) * 8 >= BW Then Exit;
    If S[I] <> ' ' Then
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 8 + K, Y0 + R, C);
      End;
  End;
End;

Procedure TxtC(CX, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(CX - Length(S) * 4, Y, S, C);
End;

{ cadre de groupe grave, titre en haut a gauche }
Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Frame(X1, Y1 + 8, X2 - 1, Y2 - 1, cDGray);
  Frame(X1 + 1, Y1 + 9, X2, Y2, cWhite);
  If T <> '' Then
  Begin
    Box(X1 + 6, Y1, X1 + 10 + Length(T) * 8, Y1 + 15, cGray);
    Txt(X1 + 8, Y1, T, cDBlue);
  End;
End;

{ bouton dessine (enfonce : On) }
Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; On : Boolean);
Begin
  Box(X1, Y1, X2, Y2, cGray);
  If On Then
  Begin
    Edge(X1, Y1, X2, Y2, cBlack, cWhite);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cDGray, cGray);
    TxtC((X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 - 7, S, cBlack);
  End
  Else
  Begin
    Raised(X1, Y1, X2, Y2);
    TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, S, cBlack);
  End;
End;

{ ==================================================================== }
{ Vue Test : la manette dessinee                                         }
{ ==================================================================== }

Function Pressed(Bit : LongInt) : Boolean;
Begin
  Pressed := Connected(CurPad) And ((St[CurPad][1] And (1 Shl Bit)) <> 0);
End;

Function Lit(Bit, COn, COff : LongInt) : LongInt;
Begin
  If Pressed(Bit) Then Lit := COn Else Lit := COff;
End;

{ bouton rond de la face (lettre au centre) }
Procedure FaceBtn(CX, CY, Bit, COn, COff : LongInt; L : String);
Var C : LongInt;
Begin
  Disc(CX, CY, 10, cBlack);
  C := Lit(Bit, COn, COff);
  Disc(CX, CY, 9, C);
  If Pressed(Bit) Then TxtC(CX + 1, CY - 8, L, cBlack) Else TxtC(CX + 1, CY - 8, L, cWhite);
End;

{ stick dans la manette : socle, chapeau decale par les axes }
Procedure PadStick(CX, CY, RB, RC, AX, AY, Bit : LongInt);
Var Dx, Dy, M : LongInt;
Begin
  Disc(CX, CY, RB, cBlack);
  Ring(CX, CY, RB - 2, cDGray);
  M := RB - RC - 1;
  If Connected(CurPad) Then
  Begin
    Dx := AX * M Div 32768;
    Dy := -AY * M Div 32768;
  End
  Else
  Begin
    Dx := 0; Dy := 0;
  End;
  Disc(CX + Dx, CY + Dy, RC + 1, cBlack);
  Disc(CX + Dx, CY + Dy, RC, Lit(Bit, cCyan, cDGray));
  Ring(CX + Dx, CY + Dy, RC - 4, Lit(Bit, cWhite, cGray));
End;

{ gachette en barre verticale (0..255) }
Procedure TrigBar(X, Y1, Y2, V : LongInt; L : String);
Var H : LongInt;
Begin
  TxtC(X + 9, Y1 - 18, L, cBlack);
  Box(X, Y1, X + 18, Y2, cWhite);
  Sunken(X - 1, Y1 - 1, X + 19, Y2 + 1);
  H := V * (Y2 - Y1 - 1) Div 255;
  If V > 0 Then Box(X + 1, Y2 - 1 - H, X + 17, Y2 - 1, cBlue);
  TxtC(X + 9, Y2 + 4, IStr(V), cBlack);
End;

Procedure DrawPad;
Var P, LT, RT, Hat, K, C : LongInt; On : Boolean;
Begin
  P := CurPad;
  On := Connected(P);
  If On Then
  Begin
    LT := St[P][6]; RT := St[P][7]; Hat := St[P][10];
  End
  Else
  Begin
    LT := 0; RT := 0; Hat := -1;
  End;
  If LT < 0 Then LT := 0;
  If LT > 255 Then LT := 255;
  If RT < 0 Then RT := 0;
  If RT > 255 Then RT := 255;
  { gachettes (derriere) }
  Box(213, 61, 263, 82, cBlack);
  Box(214, 62, 262, 81, cGray);
  If LT > 0 Then Box(214, 81 - LT * 19 Div 255, 262, 81, cCyan);
  Box(369, 61, 419, 82, cBlack);
  Box(370, 62, 418, 81, cGray);
  If RT > 0 Then Box(370, 81 - RT * 19 Div 255, 418, 81, cCyan);
  TxtC(238, 62, 'LT', cBlack);
  TxtC(394, 62, 'RT', cBlack);
  { boutons d'epaule }
  RBox(203, 79, 277, 99, 6, cBlack);
  RBox(204, 80, 276, 98, 5, Lit(4, cCyan, cGray));
  RBox(355, 79, 429, 99, 6, cBlack);
  RBox(356, 80, 428, 98, 5, Lit(5, cCyan, cGray));
  { corps : contour noir puis gris fonce }
  Ellipse(316, 142, 120, 52, cBlack);
  Disc(240, 190, 42, cBlack);
  Disc(392, 190, 42, cBlack);
  Ellipse(316, 142, 118, 50, cDGray);
  Disc(240, 190, 40, cDGray);
  Disc(392, 190, 40, cDGray);
  { boutons du centre : View, Xbox, Menu, Partager }
  Disc(296, 122, 7, cBlack); Disc(296, 122, 6, Lit(6, cCyan, cGray));
  Disc(336, 122, 7, cBlack); Disc(336, 122, 6, Lit(7, cCyan, cGray));
  Disc(316, 104, 11, cBlack); Disc(316, 104, 10, Lit(10, cWhite, cGray));
  Ring(316, 104, 6, cBlack);
  Disc(316, 142, 5, cBlack); Disc(316, 142, 4, Lit(15, cCyan, cGray));
  { sticks }
  PadStick(252, 132, 21, 13, St[P][2], St[P][3], 8);
  PadStick(346, 172, 19, 12, St[P][4], St[P][5], 9);
  { croix : la croix est allumee par les boutons 11..14 ou par le hat }
  Box(280, 152, 292, 188, cBlack);
  Box(268, 164, 304, 176, cBlack);
  C := cGray;
  If Pressed(11) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Then C := cCyan;
  Box(281, 153, 291, 163, C);
  C := cGray;
  If Pressed(12) Or (Hat = 3) Or (Hat = 4) Or (Hat = 5) Then C := cCyan;
  Box(281, 177, 291, 187, C);
  C := cGray;
  If Pressed(13) Or (Hat = 5) Or (Hat = 6) Or (Hat = 7) Then C := cCyan;
  Box(269, 165, 279, 175, C);
  C := cGray;
  If Pressed(14) Or (Hat = 1) Or (Hat = 2) Or (Hat = 3) Then C := cCyan;
  Box(293, 165, 303, 175, C);
  Box(281, 165, 291, 175, cDGray);
  { A B X Y }
  FaceBtn(382, 149, 0, cGreen, cDGreen, 'A');
  FaceBtn(400, 131, 1, cRed, cDRed, 'B');
  FaceBtn(364, 131, 2, cBlue, cDBlue, 'X');
  FaceBtn(382, 113, 3, cYellow, cBrown, 'Y');
  { gachettes en barres et croix en angle (a gauche et a droite) }
  TrigBar(140, 76, 196, LT, 'LT');
  TrigBar(474, 76, 196, RT, 'RT');
  TxtC(66, 58, 'Croix (hat)', cBlack);
  Disc(66, 128, 37, cWhite);
  Ring(66, 128, 37, cDGray);
  Disc(66, 128, 5, cGray);
  For K := 0 To 7 Do
  Begin
    If K = Hat Then C := cCyan Else C := cGray;
    Disc(66 + HatDX[K], 128 + HatDY[K], 6, cBlack);
    Disc(66 + HatDX[K], 128 + HatDY[K], 5, C);
  End;
  If (Hat >= 0) And (Hat <= 7) Then TxtC(66, 172, HatName[Hat], cBlack)
  Else TxtC(66, 172, '(rien)', cDGray);
  TxtC(66, 190, 'Hat = ' + IStr(Hat), cBlack);
End;

{ diagramme d'un stick : cercle, croix, point et valeurs }
Procedure StickPanel(X1 : LongInt; T : String; AX, AY, Bit : LongInt);
Var CX, CY, Dx, Dy, C : LongInt;
Begin
  Group(X1, 250, X1 + 150, 396, T);
  CX := X1 + 75; CY := 306;
  If Pressed(Bit) Then C := cCyan Else C := cWhite;
  Disc(CX, CY, 38, C);
  Ring(CX, CY, 38, cBlack);
  Ring(CX, CY, 4, cGray);
  HLine(CX - 37, CX + 37, CY, cGray);
  VLine(CX, CY - 37, CY + 37, cGray);
  If Connected(CurPad) Then
  Begin
    Dx := AX * 34 Div 32768;
    Dy := -AY * 34 Div 32768;
    Disc(CX + Dx, CY + Dy, 4, cRed);
    Ring(CX + Dx, CY + Dy, 5, cBlack);
  End;
  Txt(X1 + 20, 350, 'X = ' + LPad(IStr(AX), 6), cBlack);
  Txt(X1 + 20, 368, 'Y = ' + LPad(IStr(AY), 6), cBlack);
End;

Procedure ButtonGrid;
Var K, X, Y, C, T : LongInt; S : String; On : Boolean;
Begin
  Group(162, 250, 470, 396, 'Boutons (masque de 32 bits)');
  For K := 0 To 31 Do
  Begin
    X := 168 + (K Mod 8) * 37;
    Y := 270 + (K Div 8) * 18;
    If K < 16 Then S := BtnName[K] Else S := IStr(K);
    On := Pressed(K);
    If On Then
    Begin
      Case K Of
        0 : C := cGreen;
        1 : C := cRed;
        2 : C := cBlue;
        3 : C := cYellow;
      Else
        C := cCyan;
      End;
      T := cBlack;
      If K = 2 Then T := cWhite;
    End
    Else
    Begin
      C := cWhite;
      T := cDGray;
    End;
    Box(X, Y, X + 34, Y + 15, C);
    Frame(X, Y, X + 34, Y + 15, cDGray);
    TxtC(X + 18, Y, S, T);
  End;
  If Connected(CurPad) Then
  Begin
    Txt(170, 346, 'Masque : ' + Hex8(St[CurPad][1]) + 'h', cBlack);
    ReadInfo(CurPad);
    If InfoRc = 0 Then
      Txt(170, 364, 'Boutons : ' + IStr(Info[14]) + ', axes : ' + IStr(Info[15]) + ', vibreur : ' + OuiNon(Info[16] <> 0), cBlack);
  End;
End;

{ message a la place des valeurs : pas de DLL ou pas de manette }
Procedure NoPadPanel;
Var Y : LongInt;
Begin
  Box(8, 252, 623, 394, cWhite);
  Sunken(7, 251, 624, 395);
  Y := 258;
  If DllState = 0 Then
  Begin
    TxtC(316, Y, 'GAMEPAD.DLL est introuvable', cRed);
    Txt(20, Y + 24, 'Le pilote des manettes USB n''est pas install'#130' : copiez GAMEPAD.DLL dans', cBlack);
    Txt(20, Y + 40, 'C:\ (composant Multim'#130'dia de l''installation) et relancez Manette de jeu.', cBlack);
  End
  Else If DllState = 1 Then
  Begin
    TxtC(316, Y, 'GAMEPAD.DLL est incompl'#138'te', cRed);
    Txt(20, Y + 24, 'La fonction ' + DllMissing + ' manque : installez la version de GAMEPAD.DLL', cBlack);
    Txt(20, Y + 40, 'livr'#130'e avec ce syst'#138'me.', cBlack);
  End
  Else If OpenRc < 0 Then
  Begin
    TxtC(316, Y, 'Le pilote n''a pas d'#130'marr'#130' (GpOpen = ' + IStr(OpenRc) + ')', cRed);
    Txt(20, Y + 24, 'Aucun contr'#147'leur USB utilisable n''a '#130't'#130' trouv'#130' sur le bus PCI.', cBlack);
    Txt(20, Y + 40, 'Voir Affichage -> Informations pour la liste des contr'#147'leurs.', cBlack);
  End
  Else
  Begin
    TxtC(316, Y, 'Aucune manette branch'#130'e', cRed);
    Txt(20, Y + 24, 'Branchez une manette USB (Xbox 360, Xbox One/Series ou HID) ; elle est', cBlack);
    Txt(20, Y + 40, 'reconnue d''elle-m'#136'me en quelques instants.', cBlack);
  End;
  Txt(20, Y + 64, 'VirtualBox : menu P'#130'riph'#130'riques -> USB -> choisir la manette.', cDBlue);
  Txt(20, Y + 80, 'QEMU (essai) : SET GAMEPAD=TEST dans CONFIG.SYS et -device usb-tablet :', cDBlue);
  Txt(20, Y + 96, 'la tablette est pr'#130'sent'#130'e comme une manette (X/Y -> stick gauche).', cDBlue);
  If TestEnv Then Txt(20, Y + 116, 'Le mode d''essai (GAMEPAD=TEST) est actif.', cDGreen)
  Else Txt(20, Y + 116, 'F5 ou Manette -> Rechercher les manettes : relire la liste.', cDGray);
End;

Procedure DrawTest;
Var P, Age : LongInt; S : String;
Begin
  P := CurPad;
  { en-tete }
  If Connected(P) Then
  Begin
    ReadInfo(P);
    S := 'Manette ' + IStr(P + 1) + ' : ' + PadTitle + ' - ' + ProtoName + ' - ' + Hex4(Info[0]) + ':' + Hex4(Info[1]);
    If Length(S) > 76 Then S := Copy(S, 1, 76);
    Txt(8, 32, S, cDBlue);
  End
  Else
  Begin
    S := 'Manette ' + IStr(P + 1) + ' : ';
    If Not DllReady Then S := S + 'pilote absent' Else S := S + 'aucune manette branch'#130'e';
    Txt(8, 32, S, cDRed);
  End;
  DrawPad;
  { statistiques a droite }
  Txt(510, 58, 'Paquets', cDBlue);
  Txt(510, 74, IStr(St[P][8]), cBlack);
  Txt(510, 96, 'Paquets/s', cDBlue);
  If Connected(P) Then Txt(510, 112, IStr(Rate), cBlack) Else Txt(510, 112, '-', cBlack);
  Txt(510, 134, 'Dernier', cDBlue);
  If Connected(P) And (St[P][8] > 0) Then
  Begin
    { au dixieme de seconde : la valeur ne change pas a chaque lecture }
    Age := MsNow - St[P][9];
    If Age < 0 Then Age := 0;
    Age := Age Div 100 * 100;
    S := 'il y a ' + IStr(Age) + ' ms';
    Txt(510, 150, S, cBlack);
  End
  Else Txt(510, 150, '-', cBlack);
  Button(508, 196, 624, 222, 'Vibrations...', False);
  If Connected(P) Then
  Begin
    StickPanel(6, 'Stick gauche', St[P][2], St[P][3], 8);
    ButtonGrid;
    StickPanel(476, 'Stick droit', St[P][4], St[P][5], 9);
  End
  Else NoPadPanel;
End;

{ vues de texte : Informations et Donnees brutes }
Procedure DrawText;
Var K, L, Y, TH, TY : LongInt; S : String;
Begin
  Box(5, 30, 608, 394, cWhite);
  Sunken(4, 29, 609, 395);
  For K := 0 To TxtRows - 1 Do
  Begin
    L := TopLine + K;
    If L >= NLines Then Break;
    Y := TxtY0 + K * 16;
    S := Lines[L];
    If (Length(S) > 0) And (S[1] = #1) Then
    Begin
      S := Copy(S, 2, 90);
      If Length(S) > 74 Then S := Copy(S, 1, 74);
      Txt(10, Y, S, cDBlue);
      HLine(10, 10 + Length(S) * 8, Y + 15, cDBlue);
    End
    Else
    Begin
      If Length(S) > 74 Then S := Copy(S, 1, 74);
      Txt(10, Y, S, cBlack);
    End;
  End;
  { barre de defilement }
  Box(611, 29, 627, 395, cGray);
  Button(611, 29, 627, 45, #24, False);
  Button(611, 379, 627, 395, #25, False);
  Box(612, 46, 626, 378, cDGray);
  If NLines > TxtRows Then
  Begin
    TH := 332 * TxtRows Div NLines;
    If TH < 12 Then TH := 12;
    TY := 46 + (332 - TH) * TopLine Div (NLines - TxtRows);
    Box(612, TY, 626, TY + TH, cGray);
    Raised(612, TY, 626, TY + TH);
  End
  Else
  Begin
    Box(612, 46, 626, 378, cGray);
    Raised(612, 46, 626, 378);
  End;
End;

Procedure RenderAll;
Var K, X, W, C : LongInt; S : String;
Begin
  Box(0, 0, BW - 1, BH - 1, cGray);
  { onglets des vues }
  X := 4;
  For K := 0 To 2 Do
  Begin
    W := Length(ViewName[K]) * 8 + 20;
    If K = View Then
    Begin
      Box(X, 2, X + W, TopH, cGray);
      HLine(X, X + W, 2, cWhite);
      VLine(X, 2, TopH, cWhite);
      VLine(X + W, 2, TopH, cBlack);
      VLine(X + W - 1, 3, TopH, cDGray);
      Txt(X + 10, 6, ViewName[K], cBlack);
    End
    Else
    Begin
      Box(X, 5, X + W, TopH - 1, cGray);
      HLine(X, X + W, 5, cWhite);
      VLine(X, 5, TopH - 1, cWhite);
      VLine(X + W, 5, TopH - 1, cDGray);
      Txt(X + 10, 8, ViewName[K], cDGray);
    End;
    X := X + W + 2;
  End;
  { choix de la manette : boutons 1..4 avec voyant }
  Txt(456, 6, 'Manette :', cBlack);
  For K := 0 To 3 Do
  Begin
    X := 536 + K * 23;
    Button(X, 2, X + 21, 23, IStr(K + 1), K = CurPad);
    { voyant : vert branchee, rouge connue mais debranchee }
    If Connected(K) Or (K < NPads) Then
    Begin
      If Connected(K) Then C := cGreen Else C := cRed;
      Box(X + 14, 5, X + 18, 9, cBlack);
      Box(X + 15, 6, X + 17, 8, C);
    End;
  End;
  HLine(0, BW - 1, TopH, cWhite);
  { corps }
  If View = 0 Then DrawTest Else DrawText;
  { barre d'etat }
  Box(2, StatY, BW - 3, BH - 2, cGray);
  Sunken(2, StatY, BW - 3, BH - 2);
  If DllState = 0 Then S := 'GAMEPAD.DLL absente'
  Else If DllState = 1 Then S := 'GAMEPAD.DLL incompl'#138'te'
  Else If OpenRc < 0 Then S := 'Pilote : erreur ' + IStr(OpenRc)
  Else
  Begin
    S := IStr(NPads) + ' manette(s)';
    If Connected(CurPad) Then S := S + ' - manette ' + IStr(CurPad + 1) + ' branch'#130'e, ' + IStr(St[CurPad][8]) + ' paquets'
    Else S := S + ' - manette ' + IStr(CurPad + 1) + ' : rien';
  End;
  Txt(8, StatY + 2, S, cBlack);
  If View > 0 Then
  Begin
    If NLines > 0 Then S := 'Ligne ' + IStr(TopLine + 1) + '/' + IStr(NLines) Else S := '';
    Txt(BW - 8 - 8 * 26, StatY + 2, S, cBlack);
  End;
  If AutoOn Then Txt(BW - 8 - 8 * 12, StatY + 2, 'Auto. 30 ms', cDBlue)
  Else Txt(BW - 8 - 8 * 12, StatY + 2, 'Arr'#136't'#130'e', cDRed);
End;

{ recopie d'un rectangle de l'image (coordonnees depuis le haut) }
Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CH - 1 - Y2; P[2] := X2 + 1; P[3] := CH - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ recopie ce qui a change depuis l'image precedente : l'image est vue
  par bandes de 16 lignes ; dans chaque bande, de la premiere a la
  derniere colonne changee ; les bandes voisines sont reunies }
Procedure Present;
Var A, B : PLongs; R, K, Base, Band, BX1, BX2, X1, X2, Y1, Y2, Hps, L4 : LongInt; Any : Boolean;
Begin
  If Not PrevOk Then
  Begin
    Hps := WinGetPS(MainCl);
    If Hps = 0 Then Exit;
    BlitRect(Hps, 0, 0, BW - 1, BH - 1);
    Dummy := WinReleasePS(Hps);
    Move(Fb, Prev, SizeOf(Fb));
    PrevOk := True;
    Exit;
  End;
  A := @Fb; B := @Prev;
  L4 := BW Div 4;
  Hps := 0;
  Any := False;
  X1 := 0; X2 := -1; Y1 := 0; Y2 := -1;
  For Band := 0 To (BH + 15) Div 16 - 1 Do
  Begin
    BX1 := BW; BX2 := -1;
    For R := Band * 16 To Band * 16 + 15 Do
      If R < BH Then
      Begin
        Base := (BH - 1 - R) * L4;
        For K := 0 To L4 - 1 Do
          If A^[Base + K] <> B^[Base + K] Then
          Begin
            If K * 4 < BX1 Then BX1 := K * 4;
            If K * 4 + 3 > BX2 Then BX2 := K * 4 + 3;
          End;
      End;
    If BX2 >= 0 Then
    Begin
      If Any Then
      Begin
        { bande voisine : reunie au rectangle en cours }
        If BX1 < X1 Then X1 := BX1;
        If BX2 > X2 Then X2 := BX2;
        Y2 := Band * 16 + 15;
      End
      Else
      Begin
        X1 := BX1; X2 := BX2; Y1 := Band * 16; Y2 := Band * 16 + 15;
        Any := True;
      End;
    End
    Else If Any Then
    Begin
      If Hps = 0 Then Hps := WinGetPS(MainCl);
      If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
      Any := False;
    End;
  End;
  If Any Then
  Begin
    If Hps = 0 Then Hps := WinGetPS(MainCl);
    If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
  End;
  If Hps <> 0 Then Dummy := WinReleasePS(Hps);
  Move(Fb, Prev, SizeOf(Fb));
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  If Dirty Then
  Begin
    If View > 0 Then BuildLines;
    RenderAll;
    Dirty := False;
  End;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  Move(Fb, Prev, SizeOf(Fb));
  PrevOk := True;
  Dummy := WinEndPaint(Hps);
End;

{ redessine dans l'image puis recopie ce qui a change }
Procedure Update;
Begin
  If MainCl = 0 Then Exit;
  If View > 0 Then BuildLines;
  RenderAll;
  Dirty := False;
  Present;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To 3 Do MenuCheck(cmPad0 + K, K = CurPad);
  For K := 0 To 2 Do MenuCheck(cmView0 + K, K = View);
  MenuCheck(cmAuto, AutoOn);
End;

Procedure StartPoll;
Begin
  If AutoOn And (InDlg = 0) And Not TimerOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_POLL, PollMs);
    TimerOn := True;
  End;
End;

Procedure StopPoll;
Begin
  If TimerOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_POLL);
    TimerOn := False;
  End;
End;

{ boite de message (minuterie arretee pendant qu'elle est ouverte) }
Function Box2(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  StopPoll;
  Box2 := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
  StartPoll;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := Box2('Manette de jeu', MB_OK Or Ico);
End;

{ une lecture : etats, debit par seconde }
{ La lecture (GpPoll) se fait a chaque minuterie ; le dessin est espace
  de sorte qu'il prenne au plus la moitie du temps : PM n'est pas
  preempte, un programme qui dessine sans arret ralentirait le bureau. }
Procedure Tick;
Var T, P, K, Mask, T0 : LongInt; Chg : Boolean;
Begin
  PollAll;
  P := CurPad;
  T := MsNow;
  If T - RateT0 >= 1000 Then
  Begin
    Rate := (St[P][8] - RateN0) * 1000 Div (T - RateT0);
    If Rate < 0 Then Rate := 0;
    RateT0 := T; RateN0 := St[P][8];
    Dirty := True;
  End;
  Chg := False;
  For K := 0 To 10 Do
    If St[P][K] <> LastSt[K] Then
      If K <> 9 Then Chg := True;
  Mask := NPads Shl 8;
  For K := 0 To 3 Do
    If Connected(K) Then Mask := Mask Or (1 Shl K);
  If Mask <> LastMask Then Chg := True;
  LastMask := Mask;
  If (View = 1) And (T - LastInfoT >= 1000) Then
  Begin
    LastInfoT := T;
    Chg := True;
  End;
  Move(St[P], LastSt, 64);
  If Chg Then DrawPending := True;
  If (DrawPending Or Dirty) And (T - NextDraw >= 0) Then
  Begin
    T0 := MsNow;
    Update;
    DrawPending := False;
    T := MsNow;
    NextDraw := T + (T - T0);
  End;
End;

{ F5 : la DLL est recherchee de nouveau si elle manquait, GpOpen est
  rappele s'il avait echoue ; sinon GpPoll suffit (le pilote enumere
  lui-meme les manettes branchees ou debranchees) }
Procedure Rescan;
Begin
  If DllState = 0 Then
  Begin
    LoadDll;
    GpStart;
  End
  Else If (DllState = 2) And (OpenRc < 0) Then GpStart;
  RateT0 := MsNow; RateN0 := 0; Rate := 0;
  PollAll;
  FillChar(LastSt, SizeOf(LastSt), $FF);
  Dirty := True;
  Update;
End;

Procedure SetPad(P : LongInt);
Begin
  If (P < 0) Or (P > 3) Then Exit;
  CurPad := P;
  TopLine := 0;
  RateT0 := MsNow; RateN0 := St[P][8]; Rate := 0;
  SyncMenu;
  Dirty := True;
  Update;
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V > 2) Then Exit;
  If V <> View Then TopLine := 0;
  View := V;
  SyncMenu;
  Dirty := True;
  Update;
End;

Procedure SetAuto(On : Boolean);
Begin
  AutoOn := On;
  If On Then StartPoll Else StopPoll;
  SyncMenu;
  Update;
End;

Procedure Scroll(N : LongInt);
Begin
  If View = 0 Then Exit;
  TopLine := TopLine + N;
  If TopLine > NLines - TxtRows Then TopLine := NLines - TxtRows;
  If TopLine < 0 Then TopLine := 0;
  Update;
End;

{ rapport complet dans un fichier texte ; rend le code d'erreur }
Function SaveReport(Name : String) : LongInt;
Var F : Text; K, P, E, SvTop : LongInt; S : String;
Begin
  Assign(F, Name);
  Rewrite(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    SaveReport := E;
    Exit;
  End;
  WriteLn(F, 'Manette de jeu - rapport - OS2-Zero');
  WriteLn(F, '===================================');
  PollAll;
  NLines := 0;
  AddDllState;
  If DllReady Then
  Begin
    AddPadList;
    For P := 0 To 3 Do
      If (P < NPads) Or Connected(P) Then
      Begin
        AddPadInfo(P);
        AddL('  Etat lu : ' + StateLine(P));
        AddRaw(P);
      End;
  End;
  AddHosts;
  For K := 0 To NLines - 1 Do
  Begin
    S := Lines[K];
    If (Length(S) > 0) And (S[1] = #1) Then
    Begin
      S := Copy(S, 2, 90);
      WriteLn(F, S);
      E := Length(S);
      S := '';
      While Length(S) < E Do S := S + '-';
      WriteLn(F, S);
    End
    Else WriteLn(F, S);
  End;
  Close(F);
  SaveReport := IOResult;
  SvTop := TopLine;
  Dirty := True;
  TopLine := SvTop;
End;

Procedure DoSave;
Var E : LongInt;
Begin
  BigLen := 0;
  BigAdd('Enregistrer le rapport dans C:\MANETTE.TXT ?'#10#10);
  BigAdd('Il contient les manettes, leurs '#130'tats, les donn'#130'es'#10);
  BigAdd('brutes, les descripteurs, les contr'#147'leurs USB'#10);
  BigAdd('et leurs ports.');
  If Box2('Enregistrer le rapport', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  E := SaveReport('C:\MANETTE.TXT');
  If E = 0 Then MsgBox('Rapport enregistr'#130' dans C:\MANETTE.TXT.', '', '', MB_ICONINFO)
  Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\MANETTE.TXT.', '', '', MB_ICONEXCLAMATION);
  Update;
End;

{ boites de message : lignes de 56 caracteres au plus (la boite coupe
  les lignes plus longues) }
Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('Manette de jeu essaie la manette USB en service.'#10#10);
  BigAdd('Onglets (menu Affichage, touche Tab) :'#10);
  BigAdd('- Test : boutons, sticks, g'#131'chettes, croix ;'#10);
  BigAdd('- Informations : VID/PID, protocole, USB, ports ;'#10);
  BigAdd('- Donn'#130'es brutes : rapport et descripteurs.'#10#10);
  BigAdd('Touches 1 '#133' 4 ou boutons du haut : choix de la'#10);
  BigAdd('manette (voyant vert : branch'#130'e, rouge : d'#130'branch'#130'e).'#10);
  BigAdd('V : vibrations ; F5 : rechercher les manettes.'#10);
  BigAdd('Fichier -> Enregistrer le rapport : C:\MANETTE.TXT.'#10#10);
  BigAdd('Sans manette : VirtualBox, P'#130'riph'#130'riques -> USB ;'#10);
  BigAdd('essai sous QEMU : SET GAMEPAD=TEST (CONFIG.SYS)'#10);
  BigAdd('et -device usb-tablet.');
  Dummy := Box2('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure ShowButtons;
Var K : LongInt;
Begin
  BigLen := 0;
  BigAdd('Masque des boutons (GpPoll, convention XInput) :'#10#10);
  For K := 0 To 15 Do
  Begin
    BigAdd(LPad(IStr(K), 2) + ' ' + BtnLong[K]);
    If (K And 1) = 0 Then BigAdd(RPad('', 25 - Length(BtnLong[K]))) Else BigAdd(#10);
  End;
  BigAdd('16 '#133' 31 : autres boutons des manettes HID'#10#10);
  BigAdd('Sticks : -32768 '#133' 32767 (droite et haut > 0).'#10);
  BigAdd('G'#131'chettes LT et RT : 0 '#133' 255.'#10);
  BigAdd('Croix en angle (hat) : -1 rien, 0 haut,'#10);
  BigAdd('1 haut-droite, 2 droite ... 7 haut-gauche.');
  Dummy := Box2('Boutons et axes', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  MsgBox('Manette de jeu - OS2-Zero'#10#10'Essai et informations sur les manettes USB (Xbox 360,',
         ' Xbox One/Series, HID) par le pilote GAMEPAD.DLL.'#10#10,
         'Sylvain Maltais - www.gladir.com/os2-0', MB_ICONINFO);
End;

{ ==================================================================== }
{ Boite des vibrations                                                  }
{ ==================================================================== }

Procedure DBar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := VDH - 1 - Y2;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := VDH - 1 - Y1;
  Dummy := GpiBox(Hps, 3, LongInt(@P[0]), 0, 0);
End;

Procedure DTxt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := VDH - Y - 13;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), Z2(S));
End;

Function SlY(K : LongInt) : LongInt;
Begin
  SlY := 58 + K * 52;
End;

Procedure DrawSlider(Hps, K, V : LongInt; T : String);
Var Y, X : LongInt;
Begin
  Y := SlY(K);
  DBar(Hps, 8, Y - 24, VDW - 9, Y + 22, rGris);
  If VibSel = K Then DTxt(Hps, 12, Y - 22, '>', rBleu);
  DTxt(Hps, 24, Y - 22, T, rNoir);
  { piste }
  DBar(Hps, 24, Y, 300, Y + 15, rOmbre);
  DBar(Hps, 25, Y + 1, 300, Y + 15, rBlanc);
  DBar(Hps, 26, Y + 2, 299, Y + 14, rBlanc);
  X := 26 + V * 262 Div 255;
  If X > 26 Then DBar(Hps, 26, Y + 2, X, Y + 14, rCyan);
  { curseur }
  DBar(Hps, X - 4, Y - 3, X + 5, Y + 18, rNoir);
  DBar(Hps, X - 4, Y - 3, X + 4, Y + 17, rBlanc);
  DBar(Hps, X - 3, Y - 2, X + 4, Y + 17, rOmbre);
  DBar(Hps, X - 3, Y - 2, X + 3, Y + 16, rGris);
  DTxt(Hps, 312, Y, LPad(IStr(V), 3) + ' ', rNoir);
End;

Procedure VibStatus(Hps : LongInt);
Var S : String;
Begin
  DBar(Hps, 8, 158, VDW - 9, 174, rGris);
  If Not Connected(CurPad) Then S := 'Aucune manette branch'#130'e.'
  Else If VibRc = -2 Then S := 'Moteurs '#133' l''arr'#136't.'
  Else If VibRc = 0 Then S := 'GpRumble(' + IStr(VibL) + ', ' + IStr(VibR) + ') : bon.'
  Else If VibRc = 50 Then S := 'Cette manette n''a pas de vibreur (50).'
  Else S := 'GpRumble a rendu ' + IStr(VibRc) + '.';
  If PatStep >= 0 Then S := 'Motif d''essai : ' + IStr(PatStep + 1) + '/' + IStr(PatN);
  DTxt(Hps, 12, 158, S, rRouge);
End;

Procedure VibPaintAll(Hps : LongInt);
Var S : String;
Begin
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  DBar(Hps, 0, 0, VDW - 1, VDH - 1, rGris);
  S := 'Manette ' + IStr(CurPad + 1) + ' : ';
  If Connected(CurPad) Then
  Begin
    ReadInfo(CurPad);
    S := S + PadTitle;
    If (InfoRc = 0) And (Info[16] = 0) Then S := S + ' (sans vibreur)';
  End
  Else S := S + 'aucune';
  If Length(S) > 44 Then S := Copy(S, 1, 44);
  DTxt(Hps, 12, 8, S, rBleu);
  DrawSlider(Hps, 0, VibL, 'Moteur gauche (gros) :');
  DrawSlider(Hps, 1, VibR, 'Moteur droit (petit) :');
  VibStatus(Hps);
End;

Procedure VibRedraw;
Var Hps : LongInt;
Begin
  Hps := WinGetPS(VibCl);
  If Hps = 0 Then Exit;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  DrawSlider(Hps, 0, VibL, 'Moteur gauche (gros) :');
  DrawSlider(Hps, 1, VibR, 'Moteur droit (petit) :');
  VibStatus(Hps);
  Dummy := WinReleasePS(Hps);
End;

Procedure VibApply;
Begin
  If VibL < 0 Then VibL := 0;
  If VibL > 255 Then VibL := 255;
  If VibR < 0 Then VibR := 0;
  If VibR > 255 Then VibR := 255;
  VibRc := Rumble(CurPad, VibL, VibR);
  If (VibL = 0) And (VibR = 0) And (VibRc = 0) Then VibRc := -2;
  VibRedraw;
End;

{ curseur sous la souris : 0, 1 ou -1 }
Function VibHit(Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  VibHit := -1;
  For K := 0 To 1 Do
    If (Y >= SlY(K) - 4) And (Y <= SlY(K) + 19) Then VibHit := K;
End;

Procedure VibSetFromX(K, X : LongInt);
Var V : LongInt;
Begin
  V := (X - 26) * 255 Div 262;
  If V < 0 Then V := 0;
  If V > 255 Then V := 255;
  PatStep := -1;
  If K = 0 Then VibL := V Else VibR := V;
  VibApply;
End;

Procedure PatStart;
Begin
  PatStep := 0;
  PatLeft := PatT[0];
  VibL := PatL[0]; VibR := PatR[0];
  VibApply;
End;

Procedure PatTick;
Begin
  { le pilote est scrute : GpPoll sert les transferts en cours }
  PollAll;
  If PatStep < 0 Then Exit;
  PatLeft := PatLeft - 50;
  If PatLeft > 0 Then Exit;
  Inc(PatStep);
  If (PatStep >= PatN) Or (PatT[PatStep] = 0) Then
  Begin
    PatStep := -1;
    VibL := 0; VibR := 0;
    VibApply;
    Exit;
  End;
  PatLeft := PatT[PatStep];
  VibL := PatL[PatStep]; VibR := PatR[PatStep];
  VibApply;
End;

Function VibProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk, Y, K, Cc : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  VibProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Rc[0] := 0; Rc[1] := 0; Rc[2] := VDW; Rc[3] := VDH;
        Ps := WinBeginPaint(H, 0, LongInt(@Rc));
        If Ps <> 0 Then
        Begin
          VibPaintAll(Ps);
          Dummy := WinEndPaint(Ps);
        End;
      End;
    WM_ERASEBACKGROUND : VibProc := 0;
    WM_TIMER : If (Mp1 And $FFFF) = TM_VIB Then PatTick;
    WM_BUTTON1DOWN :
      Begin
        Y := VDH - 1 - ((Mp1 Shr 16) And $FFFF);
        K := VibHit(Y);
        If K >= 0 Then
        Begin
          VibSel := K;
          VibDrag := K;
          VibSetFromX(K, Mp1 And $FFFF);
        End;
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        VibProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If VibDrag >= 0 Then VibSetFromX(VibDrag, Mp1 And $FFFF);
        VibProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        VibDrag := -1;
        VibProc := 1;
      End;
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        ID_VTEST : PatStart;
        ID_VSTOP :
          Begin
            PatStep := -1;
            VibL := 0; VibR := 0;
            VibApply;
          End;
        ID_VCLOSE : VibEnd := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF; Cc := Mp2 And $FFFF;
        VibProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then VibProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then VibEnd := 1
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PatStart
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_UP) Or (Vk = VK_DOWN)) Then
        Begin
          VibSel := 1 - VibSel;
          VibRedraw;
        End
        Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_LEFT) Or (Vk = VK_RIGHT)) Then
        Begin
          If Vk = VK_LEFT Then K := -16 Else K := 16;
          PatStep := -1;
          If VibSel = 0 Then VibL := VibL + K Else VibR := VibR + K;
          VibApply;
        End
        Else If ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('g')) Or (Cc = Ord('G'))) Then
        Begin
          VibSel := 0;
          VibRedraw;
        End
        Else If ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('d')) Or (Cc = Ord('D'))) Then
        Begin
          VibSel := 1;
          VibRedraw;
        End
        Else If ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('t')) Or (Cc = Ord('T'))) Then PatStart
        Else If ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('a')) Or (Cc = Ord('A'))) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_VSTOP, 0)
        Else VibProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : VibEnd := 1;
  Else
    VibProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure VibButton(S : String; X, W, Id, Style : LongInt);
Var Hb : LongInt;
Begin
  Hb := WinCreateWindow(VibCl, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or Style,
                        X, 10, W, 28, VibCl, HWND_TOP, Id, 0, 0);
  If Id = ID_VTEST Then VibBtnTest := Hb;
End;

{ boite de dialogue modale des vibrations }
Procedure VibDialog;
Var Fl, X, Y, W, H : LongInt; Rc : Array[0..3] Of LongInt; Qm : Array[0..7] Of LongInt;
Begin
  If Not VibReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('ManetteVib'), LongInt(@VibProc), 0, 0);
    VibReg := True;
  End;
  Inc(InDlg);
  StopPoll;
  VibL := 0; VibR := 0; VibRc := -2; VibSel := 0; VibDrag := -1; PatStep := -1; VibEnd := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  VibCl := 0;
  VibFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ManetteVib'), Z2('Vibrations'), 0, 0, 0, LongInt(@VibCl));
  If VibFr = 0 Then
  Begin
    Dec(InDlg);
    StartPoll;
    Exit;
  End;
  VibButton('~Tester les vibrations', 12, 184, ID_VTEST, BS_DEFAULT);
  VibButton('~Arr'#136't', 204, 76, ID_VSTOP, 0);
  VibButton('Fermer', 288, 80, ID_VCLOSE, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := VDW; Rc[3] := VDH;
  Dummy := WinCalcFrameRect(VibFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2;
  Y := (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(VibFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(MainFr, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, VibFr);
  Dummy := WinSetFocus(HWND_DESKTOP, VibCl);
  Dummy := WinStartTimer(Hab, VibCl, TM_VIB, 50);
  While VibEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then
    Begin
      VibEnd := 1;
      Dummy := WinPostMsg(MainCl, WM_QUIT, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  Dummy := WinStopTimer(Hab, VibCl, TM_VIB);
  Dummy := Rumble(CurPad, 0, 0);
  Dummy := WinEnableWindow(MainFr, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  Dummy := WinDestroyWindow(VibFr);
  VibFr := 0; VibCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  Dec(InDlg);
  StartPoll;
  Dirty := True;
  Update;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure Click(X, Y : LongInt);
Var K, XX, W : LongInt;
Begin
  If Y < TopH Then
  Begin
    XX := 4;
    For K := 0 To 2 Do
    Begin
      W := Length(ViewName[K]) * 8 + 20;
      If (X >= XX) And (X <= XX + W) Then SetView(K);
      XX := XX + W + 2;
    End;
    For K := 0 To 3 Do
      If (X >= 536 + K * 23) And (X <= 557 + K * 23) Then SetPad(K);
    Exit;
  End;
  If View = 0 Then
  Begin
    If (X >= 508) And (X <= 624) And (Y >= 196) And (Y <= 222) Then VibDialog;
  End
  Else If (X >= 611) And (X <= 627) Then
  Begin
    If Y <= 45 Then Scroll(-1)
    Else If Y >= 379 Then Scroll(1)
    Else If Y < 212 Then Scroll(-(TxtRows - 1))
    Else Scroll(TxtRows - 1);
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk, Cc : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If ((Mp1 And $FFFF) = TM_POLL) And (InDlg = 0) Then Tick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(Mp1 And $FFFF, CH - 1 - ((Mp1 Shr 16) And $FFFF));
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        Case Id Of
          cmSave : DoSave;
          cmQuit : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          cmScan : Rescan;
          cmPad0..cmPad0 + 3 : SetPad(Id - cmPad0);
          cmVib : VibDialog;
          cmView0..cmView0 + 2 : SetView(Id - cmView0);
          cmAuto : SetAuto(Not AutoOn);
          cmHelp : ShowHelp;
          cmBtnHelp : ShowButtons;
          cmAbout : About;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF; Cc := Mp2 And $FFFF;
        MainProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_F1 : ShowHelp;
            VK_F3 : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
            VK_F5 : Rescan;
            VK_TAB : SetView((View + 1) Mod 3);
            VK_BACKTAB : SetView((View + 2) Mod 3);
            VK_UP : Scroll(-1);
            VK_DOWN : Scroll(1);
            VK_PAGEUP : Scroll(-(TxtRows - 1));
            VK_PAGEDOWN : Scroll(TxtRows - 1);
            VK_HOME : Scroll(-MaxLines);
            VK_END : Scroll(MaxLines);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else If ((Fl And KC_CHAR) <> 0) And (Cc >= Ord('1')) And (Cc <= Ord('4')) Then SetPad(Cc - Ord('1'))
        Else If ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('v')) Or (Cc = Ord('V'))) Then VibDialog
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ --- menus (gabarit de PM) --- }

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
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmSave, '~Enregistrer le rapport...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Manette');
  MAdd(cmScan, '~Rechercher les manettes'#9'F5');
  MAdd(0, '');
  MAdd(cmPad0, 'Manette ~1'#9'1');
  MAdd(cmPad0 + 1, 'Manette ~2'#9'2');
  MAdd(cmPad0 + 2, 'Manette ~3'#9'3');
  MAdd(cmPad0 + 3, 'Manette ~4'#9'4');
  MAdd(0, '');
  MAdd(cmVib, '~Vibrations...'#9'V');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmView0, '~Test');
  MAdd(cmView0 + 1, '~Informations');
  MAdd(cmView0 + 2, '~Donn'#130'es brutes');
  MAdd(0, '');
  MAdd(cmAuto, 'Actualisation a~utomatique');
  MSubEnd;
  MSubBegin(303, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmBtnHelp, '~Boutons et axes');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de Manette de jeu...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ==================================================================== }
{ Mode /TEST : sortie sur COM1 et la sortie standard                    }
{ ==================================================================== }

{ /TEST : COM1 (comme les autres programmes d'OS2-Zero) ; /TEST /CON :
  sortie standard seulement (lancee depuis la console serie, la sortie
  standard va deja sur COM1 : les deux en meme temps doubleraient tout) }
Var
  ToCon : Boolean;

Procedure Out(S : String);
Begin
  If ToCon Then WriteLn(S) Else ComOut(S);
End;

Procedure RunTest;
Var K, P, N : LongInt; S : String;
Begin
  Out('MANETTE /TEST');
  Case DllState Of
    0 : Out('GAMEPAD.DLL : absente');
    1 : Out('GAMEPAD.DLL : incomplete (' + DllMissing + ' manque)');
  Else
    Out('GAMEPAD.DLL : chargee');
  End;
  If DllState = 2 Then Out('GpOpen = ' + IStr(OpenRc));
  If TestEnv Then Out('GAMEPAD=TEST');
  PollAll;
  PollAll;
  Out('GpCount = ' + IStr(NPads));
  NLines := 0;
  AddDllState;
  If DllReady Then
  Begin
    AddPadList;
    For P := 0 To 3 Do
      If (P < NPads) Or Connected(P) Then
      Begin
        AddPadInfo(P);
        ReadRaw(P);
        AddL('  GpRaw = ' + IStr(RawLen) + ' octets');
        ReadDesc(P);
        AddL('  GpDesc = ' + IStr(DescLen) + ' octets');
      End;
  End;
  AddHosts;
  For K := 0 To NLines - 1 Do
  Begin
    S := Lines[K];
    If (Length(S) > 0) And (S[1] = #1) Then S := '== ' + Copy(S, 2, 90);
    Out(S);
  End;
  If DllReady Then
    For N := 1 To 10 Do
    Begin
      Dummy := DosSleep(100);
      PollAll;
      For P := 0 To 3 Do
        If Connected(P) Then Out('Etat ' + IStr(N) + ' manette ' + IStr(P + 1) + ' : ' + StateLine(P));
    End;
  { duree du dessin d'une image complete (vue Test) }
  LoadFont;
  Out('Police : 8 x ' + IStr(FontH));
  K := MsNow;
  For N := 1 To 10 Do RenderAll;
  Out('Dessin de la vue Test : ' + IStr((MsNow - K) Div 10) + ' ms par image');
  If DllReady Then
  Begin
    For P := 0 To 3 Do
      If Connected(P) Then Out('GpRumble manette ' + IStr(P + 1) + ' (0,0) = ' + IStr(Rumble(P, 0, 0)));
  End;
  GpStop;
  Out('MANETTE /TEST : fin');
End;

Var
  Fl, CX, CY, K, E, PV : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;
  TestMode : Boolean;

Begin
  TestMode := False; ToCon := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('MANETTE : Manette de jeu - essai et informations sur les manettes USB.');
      WriteLn;
      WriteLn('Syntaxe : MANETTE [/TEST [/CON]]');
      WriteLn;
      WriteLn('  /TEST  '#130'crire les informations et quelques '#130'tats sur COM1 (sans fen'#136'tre)');
      WriteLn('  /CON   avec /TEST : sur la sortie standard au lieu de COM1');
      Halt(0);
    End;
    If (S = '/TEST') Or (S = '/test') Or (S = '-TEST') Then TestMode := True;
    If (S = '/CON') Or (S = '/con') Then ToCon := True;
  End;
  CurPad := 0; View := 0; TopLine := 0; NLines := 0; NPads := 0; InDlg := 0;
  AutoOn := True; TimerOn := False; Dirty := True; PrevOk := False; VibReg := False;
  MainCl := 0; MainFr := 0; MenuH := 0; VibFr := 0; VibCl := 0;
  FillChar(St, SizeOf(St), 0);
  FillChar(LastSt, SizeOf(LastSt), $FF);
  For K := 0 To 3 Do PollRc[K] := 1;
  PV := 0;
  TestEnv := False;
  If DosScanEnv(Z('GAMEPAD'), LongInt(@PV)) = 0 Then
    If PV <> 0 Then
    Begin
      S := ZStr(PV, 20);
      TestEnv := (S = 'TEST') Or (S = 'test') Or (S = 'Test');
    End;
  LoadDll;
  GpStart;
  If TestMode Then
  Begin
    RunTest;
    Halt(0);
  End;
  PollAll;
  PollAll;
  RateT0 := MsNow; RateN0 := St[0][8]; Rate := 0; LastInfoT := 0;
  LastMask := -1; NextDraw := 0; DrawPending := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  Dummy := WinRegisterClass(Hab, Z('ManetteMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ManetteMain'), Z2('Manette de jeu'),
                               0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then
  Begin
    GpStop;
    Halt(1);
  End;
  BuildMenu;
  SyncMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := CX - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := CY - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  StartPoll;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopPoll;
  Dummy := Rumble(CurPad, 0, 0);
  GpStop;
  Dummy := WinDestroyWindow(MainFr);
End.
