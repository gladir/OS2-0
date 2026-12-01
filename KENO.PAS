{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: KENO - Keno pour le Presentation Manager d'OS2-Zero
                (dossier Jeux du bureau).
}

Program KENO;

{$R-,S-,I-}

{ Compilation : OS2PC KENO.PAS   (produit KENO.EXE)

  Realise a partir du prototype KENO.PAS du depot 7iles (Keno en Turbo
  Pascal et BGI : grille de 80 numeros, 10 au plus, 20 tires, mise et
  argent). Fenetre de Presentation Manager avec les menus et l'apparence
  d'OS/2 : le billet de Keno (80 cases, 1 a 40 en haut, 41 a 80 en bas),
  le boulier a air ou tourbillonnent les 80 boules, la rangee des 20
  boules tirees, la table des gains du billet, boutons et barre d'etat.

  Regles du Keno : on marque de 1 a 10 numeros (les "numeros joues") sur
  80. Le tirage sort 20 numeros. Le gain depend du nombre de numeros joues
  et du nombre de bons numeros (les numeros joues qui sont sortis) ; il
  est multiplie par la mise (1, 2, 5, 10 ou 25 $). Table des gains pour
  une mise de 1 $ :
     1 numero    1 bon : 3
     2 numeros   2 : 12
     3 numeros   2 : 1      3 : 42
     4 numeros   2 : 1      3 : 4      4 : 110
     5 numeros   3 : 1      4 : 12     5 : 750
     6 numeros   3 : 1      4 : 5      5 : 75     6 : 1 500
     7 numeros   3 : 1      4 : 2      5 : 15     6 : 300    7 : 5 000
     8 numeros   5 : 10     6 : 80     7 : 1 400  8 : 25 000
     9 numeros   4 : 1      5 : 3      6 : 35     7 : 250    8 : 3 000
                 9 : 30 000
    10 numeros   0 : 2      5 : 1      6 : 15     7 : 120    8 : 1 000
                 9 : 5 000  10 : 100 000
  Le retour theorique (de 68 a 75 % selon le nombre de numeros, comme au
  Keno des casinos) et les chances de chaque gain sont calcules par le
  programme (loi hypergeometrique : C(n, b) C(80 - n, 20 - b) / C(80, 20)),
  menu Aide -> Table des gains et probabilites. Le meme billet peut etre
  rejoue pour 2, 5, 10 ou 20 tirages consecutifs ; chaque tirage est paye
  a son depart.

  Ce qui reprend le prototype : grille de 80 numeros, 10 au plus, 20
  tires, choix a la souris ou au clavier, au hasard, effacer, mise
  ajustable, argent. Ce qui est corrige : les gains du prototype ne
  suivaient pas de table (et payaient des billets perdants), un meme
  numero pouvait etre tire deux fois, le tirage bloquait le programme.
  Ce qui s'ajoute : boulier anime, table des gains et probabilites,
  tirages consecutifs, statistiques, vitesse, demonstration, bruitages.

  Souris : cliquer un numero (le jouer ou l'enlever), les boutons.
  Clavier : fleches et Espace, chiffres (numero tape), A (choix au
  hasard), Retour arriere (effacer), + et - (mise), Entree ou T (jouer ;
  rejouer), Echap (arreter une serie de tirages), F2 (nouvelle partie),
  F3 (statistiques), F1 (regles).
  Parametres : /SEED:n ; /AUTO (demonstration) ; /NOSOUND ; /TEST
  (table des gains et probabilites, 20 000 tirages, 300 000 billets,
  billets construits, 200 tirages complets avec le boulier ; resultats
  sur le port serie COM1). Sans MDM.DLL, le jeu est muet. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEWGAME = 101; CM_DRAW = 102; CM_AUTO = 103; CM_CLEAR = 104; CM_STOP = 105; CM_STATS = 106; CM_QUIT = 107;
  CM_BET0 = 201; CM_RACE0 = 211;
  CM_SLOW = 301; CM_NORMAL = 302; CM_FAST = 303; CM_SOUND = 304; CM_DEMO = 305;
  CM_RULES = 401; CM_ODDS = 402; CM_ABOUT = 403;
  { image : BW x BH, recopiee en (OX, OY) }
  BW = 608; BH = 368; OX = 8; OY = 8;
  CWant = 624; CHWant = 436;
  BtnY = 382; BtnW = 148; BtnH = 26;
  NMax = 80; NDraw = 20; MaxSpots = 10;
  { billet de Keno : 10 x 8 cases, separation entre 40 et 41 }
  BX0 = 12; BY0 = 48; BCW = 32; BCH = 29; BGap = 8;
  { rangee des boules tirees (2 x 10) }
  RwX0 = 28; RwY0 = 314; RwDx = 32; RwDy = 30;
  { boulier }
  DrX = 476; DrY = 128; DrR = 80; BR = 6;
  { table des gains }
  PtX = 352; PtY = 224;
  { etats }
  S_PICK = 0; S_MIX = 1; S_DRAW = 2; S_DONE = 3;
  { couleurs de l'image }
  C_BG = 0;
  C_WHITE = 16; C_BLACK = 17; C_SHADOW = 18; C_PAPER = 19; C_PAPER2 = 20; C_SLIP = 21; C_INK = 22; C_GOLD = 23;
  C_GOLD2 = 24; C_TEXT = 25; C_DIM = 26; C_CURSOR = 27; C_BANNER = 28; C_GLASS = 29; C_GLASS2 = 30; C_RED = 31;
  C_GREEN = 32; C_YEL = 33; C_GRAY = 34; C_DRUM = 35; C_SLOT = 36; C_SLOTR = 37; C_LABEL = 38; C_SLIPT = 39;
  C_HIT = 40; C_FADE = 41; C_PANEL = 42; C_PANEL2 = 43;
  C_BALL = 48;                                { 48 + groupe * 8 + nuance ; groupe 8 : boule grisee }
  SndRate = 11025;
  BallBase : Array[0..8] Of LongInt = ($F0BE10, $2E6CD8, $D83434, $2EA84A, $8C40CC, $F07820, $20A8B0, $A06838,
                                       $9AA0B0);
  BetVal : Array[0..4] Of LongInt = (1, 2, 5, 10, 25);
  RaceVal : Array[0..4] Of LongInt = (1, 2, 5, 10, 20);
  { gains pour 1 $ : Pay[(n - 1) * 11 + b], n numeros joues, b bons numeros }
  Pay : Array[0..109] Of LongInt = (
    0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 1, 42, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 1, 4, 110, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 1, 12, 750, 0, 0, 0, 0, 0,
    0, 0, 0, 1, 5, 75, 1500, 0, 0, 0, 0,
    0, 0, 0, 1, 2, 15, 300, 5000, 0, 0, 0,
    0, 0, 0, 0, 0, 10, 80, 1400, 25000, 0, 0,
    0, 0, 0, 0, 1, 3, 35, 250, 3000, 30000, 0,
    2, 0, 0, 0, 0, 1, 15, 120, 1000, 5000, 100000);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { billet : TkMark[n] <> 0 si le numero n est joue }
  TkMark : Array[1..NMax] Of LongInt;
  Spots, LastSpots, CurX, CurY : LongInt;
  { tirage }
  Drawn : Array[0..NDraw - 1] Of LongInt;
  IsOut : Array[1..NMax] Of LongInt;
  NDrawn, Hits, LastWin : LongInt;
  { boulier : boules presentes, position et vitesse (1/16 de point) }
  InDrum : Array[1..NMax] Of LongInt;
  Bx, By, Vx, Vy : Array[1..NMax] Of LongInt;
  MovN, MovT, MovLen, MovX0, MovY0, MovX1, MovY1 : LongInt;
  { partie }
  State, StateT, Speed, AutoAll, SoundOn, TestMode, Seed, Tick, Modal, MenuUp, MenuStale, WasActive : LongInt;
  Balance, Bet, Races, RaceNo, SeriesWon, DrawNo, Dirty, BackDirty, LastBtn, DemoT, DigBuf, DigT, Gift : LongInt;
  { statistiques de la seance }
  StDraws, StSpent, StWon, StBest : LongInt;
  StHits : Array[0..10] Of LongInt;
  Freq : Array[1..NMax] Of LongInt;
  Banner, Banner2, Msg, LastMsg : String;
  BannerC : LongInt;
  { boules precalculees : nuance de chaque point (255 : hors de la boule) }
  ShAll : Array[0..4 * 33 * 33 - 1] Of Byte;   { rayons 11, 12, 16 et 6 }
  { bruitages }
  SndBuf : Array[0..39999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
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
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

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

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ montant avec espaces entre les milliers : 5 000 000 }
Function Money(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(Abs(V)); R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If V < 0 Then R := '-' + R;
  Money := R;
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

Function ISqrt(N : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  X := N;
  Y := (X + 1) Div 2;
  While Y < X Do
  Begin
    X := Y;
    Y := (X + N Div X) Div 2;
  End;
  ISqrt := X;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ journal : port serie COM1 (mode /TEST) }
Procedure Log(S : String);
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

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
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
  Modal := 1;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ ==================================================================== }
{ Regles : billet, tirage, gains, probabilites                          }
{ ==================================================================== }

{ groupe de couleur d'un numero : 1-10, 11-20, ..., 71-80 }
Function Grp(N : LongInt) : LongInt;
Begin
  Grp := (N - 1) Div 10;
End;

{ gain pour 1 $ avec N numeros joues et B bons numeros }
Function PayOf(N, B : LongInt) : LongInt;
Begin
  If (N < 1) Or (N > MaxSpots) Or (B < 0) Or (B > N) Then PayOf := 0
  Else PayOf := Pay[(N - 1) * 11 + B];
End;

Function CountHits : LongInt;
Var N, H : LongInt;
Begin
  H := 0;
  For N := 1 To NMax Do
    If (TkMark[N] <> 0) And (IsOut[N] <> 0) Then Inc(H);
  CountHits := H;
End;

Procedure ClearTicket;
Var N : LongInt;
Begin
  For N := 1 To NMax Do TkMark[N] := 0;
  Spots := 0;
End;

{ joue ou enleve le numero N (10 numeros au plus) }
Function Toggle(N : LongInt) : Boolean;
Begin
  Toggle := False;
  If (N < 1) Or (N > NMax) Then Exit;
  If TkMark[N] <> 0 Then
  Begin
    TkMark[N] := 0; Dec(Spots);
    Toggle := True;
  End
  Else If Spots < MaxSpots Then
  Begin
    TkMark[N] := 1; Inc(Spots);
    Toggle := True;
  End;
End;

{ nouveau billet de Cnt numeros au hasard }
Procedure QuickPick(Cnt : LongInt);
Var N : LongInt;
Begin
  ClearTicket;
  If Cnt < 1 Then Cnt := 1;
  If Cnt > MaxSpots Then Cnt := MaxSpots;
  While Spots < Cnt Do
  Begin
    N := 1 + Rnd(NMax);
    If TkMark[N] = 0 Then
    Begin
      TkMark[N] := 1; Inc(Spots);
    End;
  End;
End;

{ tire une boule presente dans le boulier }
Function PickBall : LongInt;
Var N, K, R : LongInt;
Begin
  R := 0;
  For K := 1 To NMax Do R := R + InDrum[K];
  N := Rnd(R);
  PickBall := 0;
  For K := 1 To NMax Do
    If InDrum[K] <> 0 Then
    Begin
      If N = 0 Then
      Begin
        PickBall := K;
        Exit;
      End;
      Dec(N);
    End;
End;

{ C(n, k) en virgule flottante (C(80, 20) = 3,5 x 10^18 depasse un LongInt) }
Function CombD(N, K : LongInt) : Double;
Var I : LongInt; R : Double;
Begin
  If (K < 0) Or (K > N) Then
  Begin
    CombD := 0.0;
    Exit;
  End;
  R := 1.0;
  For I := 0 To K - 1 Do R := R * (N - I) / (I + 1);
  CombD := R;
End;

{ probabilite d'avoir B bons numeros sur N joues (loi hypergeometrique) }
Function ProbHit(N, B : LongInt) : Double;
Begin
  ProbHit := CombD(N, B) * CombD(NMax - N, NDraw - B) / CombD(NMax, NDraw);
End;

{ retour theorique (part des mises rendue en gains) avec N numeros joues }
Function Rtp(N : LongInt) : Double;
Var B : LongInt; R : Double;
Begin
  R := 0.0;
  For B := 0 To N Do R := R + ProbHit(N, B) * PayOf(N, B);
  Rtp := R;
End;

{ pourcentage avec une decimale : 75,0 }
Function PctText(R : Double) : String;
Var V : LongInt;
Begin
  V := Trunc(R * 1000.0 + 0.5);
  PctText := IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

{ chances : 1 sur 1/p }
Function OneIn(P : Double) : String;
Var Q : Double; V : LongInt;
Begin
  If P <= 0.0 Then
  Begin
    OneIn := '-';
    Exit;
  End;
  Q := 1.0 / P;
  If Q < 100.0 Then
  Begin
    V := Trunc(Q * 10.0 + 0.5);
    OneIn := '1 sur ' + IStr(V Div 10) + ',' + IStr(V Mod 10);
  End
  Else If Q < 2.0E9 Then OneIn := '1 sur ' + Money(Trunc(Q + 0.5))
  Else OneIn := '1 sur plus de 2 milliards';
End;
{ Image en memoire (8 bits, palette en vraies couleurs)                 }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ nuances d'une boule de rayon R eclairee en haut a gauche (0 sombre .. 7 reflet) }
Procedure MakeShade(Base, R : LongInt);
Var X, Y, D2, Hx, Hy, S, Dh : LongInt;
Begin
  For Y := 0 To 32 Do
    For X := 0 To 32 Do ShAll[Base + Y * 33 + X] := 255;
  Hx := -R Div 3; Hy := -R Div 3;
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If D2 <= R * R + R Then
      Begin
        Dh := ISqrt(((X - Hx) * (X - Hx) + (Y - Hy) * (Y - Hy)) * 64) * 8 Div (R * 12);
        S := 7 - Dh;
        If S < 0 Then S := 0;
        If S > 7 Then S := 7;
        If D2 > (R - 1) * (R - 1) Then S := MaxI(0, S - 2);
        ShAll[Base + (Y + 16) * 33 + X + 16] := S;
      End;
    End;
End;

Procedure InitPal;
Var I, K, C : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  { fond : feutre vert de salle de Keno }
  For I := 0 To 15 Do SetPal(C_BG + I, Mix($0A3020, $1E6A46, I, 15));
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $101010); SetPal(C_SHADOW, $041810); SetPal(C_PAPER, $FFFBEE);
  SetPal(C_PAPER2, $F6EED8); SetPal(C_SLIP, $E07070); SetPal(C_INK, $1C3C9C); SetPal(C_GOLD, $F4C83C);
  SetPal(C_GOLD2, $A0801C); SetPal(C_TEXT, $E4F4E8); SetPal(C_DIM, $7CA890); SetPal(C_CURSOR, $1C8CFF);
  SetPal(C_BANNER, $082414); SetPal(C_GLASS, $C0E4D4); SetPal(C_GLASS2, $68A890); SetPal(C_RED, $E8463C);
  SetPal(C_GREEN, $6CE890); SetPal(C_YEL, $FFE04A); SetPal(C_GRAY, $A0A8B0); SetPal(C_DRUM, $0C2A1E);
  SetPal(C_SLOT, $08201A); SetPal(C_SLOTR, $3C7C60); SetPal(C_LABEL, $FAFAF4); SetPal(C_SLIPT, $B03030);
  SetPal(C_HIT, $FFD84A); SetPal(C_FADE, $D8C8C0); SetPal(C_PANEL, $0E3828); SetPal(C_PANEL2, $2C7A58);
  For K := 0 To 8 Do
  Begin
    C := BallBase[K];
    For I := 0 To 7 Do
      If I <= 5 Then SetPal(C_BALL + K * 8 + I, Mix(Mix(C, $000000, 6, 10), C, I, 5))
      Else SetPal(C_BALL + K * 8 + I, Mix(C, $FFFFFF, (I - 5) * 4, 10));
  End;
  MakeShade(0, 11); MakeShade(1089, 12); MakeShade(2178, 16); MakeShade(3267, 6);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Fb[B + X] := C;
  End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure Ring(Cx, Cy, R, T, C : LongInt);
Var X, Y, D2 : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If (D2 <= R * R + R) And (D2 > (R - T) * (R - T) + (R - T)) Then Pix(Cx + X, Cy + Y, C);
    End;
End;

Procedure RRect(X1, Y1, X2, Y2, R, C : LongInt);
Var Y, D, W : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    D := 0;
    If Y < Y1 + R Then D := Y1 + R - Y;
    If Y > Y2 - R Then D := Y - (Y2 - R);
    If D > 0 Then W := R - ISqrt(R * R - D * D) Else W := 0;
    Rect(X1 + W, Y, X2 - W, Y, C);
  End;
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    End;
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, C_SHADOW, Sc);
  If Sc > 1 Then FbText(X + 2, Y + 2, S, C_SHADOW, Sc);
  FbText(X, Y, S, C, Sc);
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbTextSh(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

Procedure FbMid(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(Cx - Length(S) * 4, Y, S, C, 1);
End;

{ chiffres etroits (colonnes 1 a 6 de la police, 7 points par chiffre) centres en Cx }
Procedure FbNarrow(Cx, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, X : LongInt;
Begin
  If FontH = 0 Then Exit;
  X := Cx - (Length(S) * 7 - 1) Div 2;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 1 To 6 Do
        If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K - 1, Y + R, C);
    End;
End;


{ boule numerotee : sphere precalculee, etiquette blanche, numero ; G = 8 : boule grisee }
Procedure PaintBall(Cx, Cy, R, N, G : LongInt);
Var X, Y, S, Lr, Base, Off : LongInt;
Begin
  If G < 0 Then G := Grp(N);
  Base := C_BALL + G * 8;
  If R = 11 Then Off := 0 Else If R = 12 Then Off := 1089 Else If R = 16 Then Off := 2178 Else Off := 3267;
  Disc(Cx + R Div 6 + 1, Cy + R Div 5 + 1, R, C_SHADOW);
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      S := ShAll[Off + (Y + 16) * 33 + X + 16];
      If S <> 255 Then Pix(Cx + X, Cy + Y, Base + S);
    End;
  Lr := R * 6 Div 10;
  If R >= 11 Then Disc(Cx, Cy, Lr, C_LABEL) Else Disc(Cx, Cy, 1, C_LABEL);
  If N > 0 Then
  Begin
    If R >= 16 Then FbMid(Cx + 1, Cy - 8, IStr(N), C_BLACK)
    Else FbNarrow(Cx + 1, Cy - 7, IStr(N), C_BLACK);
  End;
End;

{ ==================================================================== }
{ Scene                                                                 }
{ ==================================================================== }

Procedure CellPos(N : LongInt; Var X, Y : LongInt);
Var R : LongInt;
Begin
  R := (N - 1) Div 10;
  X := BX0 + ((N - 1) Mod 10) * BCW;
  Y := BY0 + R * BCH;
  If R >= 4 Then Y := Y + BGap;
End;

Function Drawing : Boolean;
Begin
  Drawing := (State = S_DRAW) Or (State = S_DONE);
End;

{ le billet de Keno : 80 cases }
Procedure DrawBoard;
Var N, X, Y, Cx, Cy : LongInt; S : String;
Begin
  RRect(BX0 - 6 + 3, BY0 - 6 + 3, BX0 + 10 * BCW + 4 + 3, BY0 + 8 * BCH + BGap + 4 + 3, 8, C_SHADOW);
  RRect(BX0 - 6, BY0 - 6, BX0 + 10 * BCW + 4, BY0 + 8 * BCH + BGap + 4, 8, C_PAPER);
  Rect(BX0, BY0 + 4 * BCH + 2, BX0 + 10 * BCW - 2, BY0 + 4 * BCH + BGap - 3, C_SLIP);
  For N := 1 To NMax Do
  Begin
    CellPos(N, X, Y);
    Cx := X + BCW Div 2 - 1; Cy := Y + BCH Div 2 - 1;
    S := IStr(N);
    If Drawing And (IsOut[N] <> 0) Then
    Begin
      Rect(X + 1, Y + 1, X + BCW - 3, Y + BCH - 3, C_PAPER2);
      If TkMark[N] <> 0 Then
      Begin
        { bon numero : fond dore }
        Rect(X + 1, Y + 1, X + BCW - 3, Y + BCH - 3, C_HIT);
        Frame2(X + 1, Y + 1, X + BCW - 3, Y + BCH - 3, C_GOLD2);
      End;
      PaintBall(Cx, Cy, 12, N, -1);
    End
    Else
    Begin
      Rect(X + 1, Y + 1, X + BCW - 3, Y + BCH - 3, C_PAPER2);
      Frame2(X + 1, Y + 1, X + BCW - 3, Y + BCH - 3, C_SLIP);
      If TkMark[N] <> 0 Then
      Begin
        If Drawing Then
        Begin
          { numero joue, pas (encore) sorti }
          Frame2(X + 3, Y + 3, X + BCW - 5, Y + BCH - 5, C_INK);
          Frame2(X + 4, Y + 4, X + BCW - 6, Y + BCH - 6, C_INK);
          FbMid(Cx, Cy - 8, S, C_INK);
        End
        Else
        Begin
          { marque au crayon }
          Rect(X + 3, Y + 3, X + BCW - 5, Y + BCH - 5, C_INK);
          FbMid(Cx, Cy - 8, S, C_WHITE);
        End;
      End
      Else If Drawing Then FbMid(Cx, Cy - 8, S, C_FADE)
      Else FbMid(Cx, Cy - 8, S, C_SLIPT);
    End;
    If (State = S_PICK) And (N = CurY * 10 + CurX + 1) Then
    Begin
      Frame2(X - 1, Y - 1, X + BCW - 1, Y + BCH - 1, C_CURSOR);
      Frame2(X, Y, X + BCW - 2, Y + BCH - 2, C_CURSOR);
    End;
  End;
End;

{ rangee des 20 boules tirees }
Procedure RowPos(K : LongInt; Var X, Y : LongInt);
Begin
  X := RwX0 + (K Mod 10) * RwDx; Y := RwY0 + (K Div 10) * RwDy;
End;

Procedure DrawRow;
Var K, X, Y : LongInt;
Begin
  RRect(BX0 - 6, RwY0 - 18, BX0 + 10 * BCW + 4, RwY0 + RwDy + 16, 8, C_SLOT);
  For K := 0 To NDraw - 1 Do
  Begin
    RowPos(K, X, Y);
    Disc(X, Y, 13, C_SLOTR);
    Disc(X, Y, 12, C_SLOT);
    If K < NDrawn Then
    Begin
      If TkMark[Drawn[K]] <> 0 Then Disc(X, Y, 14, C_HIT);
      PaintBall(X, Y, 12, Drawn[K], -1);
    End
    Else FbNarrow(X, Y - 7, IStr(K + 1), C_DIM);
  End;
End;

{ le boulier a air (fond fixe : verre, socle, tube de sortie vers le haut) }
Procedure DrawDrumBack;
Var Y, W : LongInt;
Begin
  Rect(DrX - 9, 40, DrX + 9, DrY - DrR + 4, C_GLASS2);
  Rect(DrX - 6, 40, DrX + 6, DrY - DrR + 4, C_DRUM);
  RRect(DrX - 64, DrY + DrR + 2, DrX + 64, DrY + DrR + 16, 4, C_GOLD2);
  RRect(DrX - 60, DrY + DrR + 2, DrX + 60, DrY + DrR + 11, 4, C_GOLD);
  Disc(DrX + 4, DrY + 6, DrR + 2, C_SHADOW);
  Disc(DrX, DrY, DrR + 3, C_GLASS2);
  Disc(DrX, DrY, DrR, C_DRUM);
  For Y := -DrR + 14 To -DrR + 34 Do
  Begin
    W := ISqrt(DrR * DrR - Y * Y);
    Rect(DrX - W + 10, DrY + Y, DrX - W + 13, DrY + Y, C_GLASS);
  End;
  Ring(DrX, DrY, DrR + 3, 3, C_GLASS);
End;

{ table des gains du billet joue (mise courante) }
Procedure DrawPaytable;
Var B, Y, V, C : LongInt; S : String;
Begin
  RRect(PtX, PtY, BW - 8, BH - 6, 8, C_PANEL);
  Frame2(PtX + 3, PtY + 3, BW - 11, BH - 9, C_PANEL2);
  If Spots = 0 Then
  Begin
    FbText(PtX + 12, PtY + 10, 'Table des gains', C_GOLD, 1);
    FbText(PtX + 12, PtY + 36, 'Jouez de 1 ' + Chr(133) + ' 10', C_TEXT, 1);
    FbText(PtX + 12, PtY + 52, 'num' + Chr(130) + 'ros sur 80 :', C_TEXT, 1);
    FbText(PtX + 12, PtY + 68, '20 seront tir' + Chr(130) + 's.', C_TEXT, 1);
    FbText(PtX + 12, PtY + 96, 'Mise : ' + IStr(BetVal[Bet]) + ' $', C_YEL, 1);
    Exit;
  End;
  S := IStr(Spots) + ' num' + Chr(130) + 'ro';
  If Spots > 1 Then S := S + 's';
  FbText(PtX + 12, PtY + 8, S + ', mise ' + IStr(BetVal[Bet]) + ' $', C_GOLD, 1);
  Y := PtY + 28;
  For B := Spots DownTo 0 Do
  Begin
    V := PayOf(Spots, B);
    If V = 0 Then Continue;
    C := C_TEXT;
    If Drawing And (B = Hits) Then
    Begin
      Rect(PtX + 8, Y - 1, BW - 16, Y + 15, C_GOLD);
      C := C_BLACK;
    End;
    S := IStr(B) + ' bon';
    If B > 1 Then S := S + 's';
    FbText(PtX + 14, Y, S, C, 1);
    S := Money(V * BetVal[Bet]) + ' $';
    FbText(BW - 20 - Length(S) * 8, Y, S, C, 1);
    Y := Y + 17;
  End;
  If Drawing Then
  Begin
    S := IStr(Hits) + ' bon(s) sur ' + IStr(Spots);
    FbText(PtX + 14, BH - 26, S, C_YEL, 1);
  End;
End;

Procedure DrawHeader;
Var S : String;
Begin
  FbTextSh(16, 2, 'KENO', C_GOLD, 2);
  FbText(92, 4, '20 num' + Chr(130) + 'ros sur 80', C_DIM, 1);
  S := 'Solde : ' + Money(Balance) + ' $';
  FbTextSh(BW - 16 - Length(S) * 8, 4, S, C_YEL, 1);
  S := 'Tirage n' + Chr(248) + ' ' + IStr(DrawNo) + ' - mise ' + IStr(BetVal[Bet]) + ' $';
  If Races > 1 Then S := S + ' - s' + Chr(130) + 'rie ' + IStr(MaxI(RaceNo, 1)) + '/' + IStr(Races);
  FbText(BW - 16 - Length(S) * 8, 20, S, C_TEXT, 1);
End;

{ fond : degrade, en-tete, billet, rangee, boulier, table des gains }
Procedure RenderBack;
Var Y : LongInt;
Begin
  For Y := 0 To BH - 1 Do Rect(0, Y, BW - 1, Y, C_BG + MinI(15, Y * 16 Div BH));
  Rect(0, 38, BW - 1, 38, C_DIM);
  DrawHeader;
  DrawBoard;
  DrawRow;
  DrawDrumBack;
  DrawPaytable;
  Move(Fb, Back, SizeOf(Fb));
  BackDirty := 0;
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 28;
  X := DrX - W Div 2; Y := DrY - 34;
  If X + W > BW - 4 Then X := BW - 4 - W;
  H := 44;
  If Banner2 <> '' Then H := 64;
  RRect(X + 3, Y + 3, X + W + 3, Y + H + 3, 8, C_SHADOW);
  RRect(X, Y, X + W, Y + H, 8, C_BANNER);
  Frame2(X + 3, Y + 3, X + W - 3, Y + H - 3, BannerC);
  FbCenter(X + W Div 2, Y + 8, Banner, BannerC, 2);
  If Banner2 <> '' Then FbMid(X + W Div 2, Y + 42, Banner2, C_TEXT);
End;

Procedure RenderScene;
Var K, J, N, Ord_ : LongInt; L : Array[0..NMax] Of LongInt;
Begin
  If BackDirty <> 0 Then RenderBack Else Move(Back, Fb, SizeOf(Fb));
  { boules du boulier, de haut en bas }
  N := 0;
  For K := 1 To NMax Do
    If InDrum[K] <> 0 Then
    Begin
      J := N;
      While (J > 0) And (By[L[J - 1]] > By[K]) Do
      Begin
        L[J] := L[J - 1];
        Dec(J);
      End;
      L[J] := K;
      Inc(N);
    End;
  For J := 0 To N - 1 Do
  Begin
    Ord_ := L[J];
    PaintBall(DrX + Bx[Ord_] Div 16, DrY + By[Ord_] Div 16, BR, 0, Grp(Ord_));
  End;
  Ring(DrX, DrY, DrR + 3, 3, C_GLASS);
  { boule qui sort par le tube et va dans la rangee }
  If MovN > 0 Then
  Begin
    If MovT < MovLen Div 3 Then
      PaintBall(DrX, DrY - DrR + 4 - (DrY - DrR - 44) * MovT * 3 Div MovLen, 12, MovN, -1)
    Else
      PaintBall(MovX0 + (MovX1 - MovX0) * (MovT - MovLen Div 3) Div (MovLen - MovLen Div 3),
                MovY0 + (MovY1 - MovY0) * (MovT - MovLen Div 3) Div (MovLen - MovLen Div 3), 12, MovN, -1);
  End;
  If State = S_DONE Then DrawBanner;
End;

{ ==================================================================== }
{ Boulier : mouvement des boules                                        }
{ ==================================================================== }

Procedure FillDrum;
Var K, A, D : LongInt;
Begin
  For K := 1 To NMax Do
  Begin
    InDrum[K] := 1;
    Repeat
      Bx[K] := (Rnd(2 * DrR) - DrR) * 16; By[K] := (Rnd(DrR) + 10) * 16;
      D := ISqrt((Bx[K] Div 16) * (Bx[K] Div 16) + (By[K] Div 16) * (By[K] Div 16));
    Until D < DrR - BR - 4;
    A := Rnd(60) - 30;
    Vx[K] := A; Vy[K] := Rnd(40) - 20;
  End;
End;

{ un pas : gravite, souffle d'air par le fond, rebonds sur le verre et entre les boules }
Procedure StepDrum(Blow : LongInt);
Var K, J, D, Lim, Nx, Ny, Dot, Dx, Dy, Push : LongInt;
Begin
  Lim := (DrR - BR - 2) * 16;
  For K := 1 To NMax Do
    If InDrum[K] <> 0 Then
    Begin
      Vy[K] := Vy[K] + 6;
      { souffle : les boules du bas sont projetees vers le haut }
      If (Blow <> 0) And (By[K] > 28 * 16) And (Rnd(100) < 22) Then
      Begin
        Vy[K] := Vy[K] - 40 - Rnd(60);
        Vx[K] := Vx[K] + Rnd(41) - 20;
      End;
      Vx[K] := MaxI(-120, MinI(120, Vx[K])); Vy[K] := MaxI(-140, MinI(140, Vy[K]));
      Bx[K] := Bx[K] + Vx[K]; By[K] := By[K] + Vy[K];
      D := ISqrt((Bx[K] Div 4) * (Bx[K] Div 4) + (By[K] Div 4) * (By[K] Div 4)) * 4;
      If D > Lim Then
      Begin
        { rebond : on retire la composante normale (et un peu plus), avec perte }
        Nx := Bx[K] * 256 Div D; Ny := By[K] * 256 Div D;
        Dot := (Vx[K] * Nx + Vy[K] * Ny) Div 256;
        If Dot > 0 Then
        Begin
          Vx[K] := (Vx[K] - 2 * Dot * Nx Div 256) * 8 Div 10;
          Vy[K] := (Vy[K] - 2 * Dot * Ny Div 256) * 8 Div 10;
        End;
        Bx[K] := Bx[K] * Lim Div D; By[K] := By[K] * Lim Div D;
      End;
    End;
  { les boules ne se traversent pas (poussee simple) }
  For K := 1 To NMax - 1 Do
    If InDrum[K] <> 0 Then
      For J := K + 1 To NMax Do
        If InDrum[J] <> 0 Then
        Begin
          Dx := Bx[J] - Bx[K]; Dy := By[J] - By[K];
          If (Abs(Dx) < 2 * BR * 16) And (Abs(Dy) < 2 * BR * 16) Then
          Begin
            D := ISqrt((Dx Div 4) * (Dx Div 4) + (Dy Div 4) * (Dy Div 4)) * 4;
            If D < 2 * BR * 16 - 16 Then
            Begin
              If D < 4 Then
              Begin
                Dx := 16; D := 16;
              End;
              Push := (2 * BR * 16 - D) Div 2;
              Bx[K] := Bx[K] - Dx * Push Div D; By[K] := By[K] - Dy * Push Div D;
              Bx[J] := Bx[J] + Dx * Push Div D; By[J] := By[J] + Dy * Push Div D;
            End;
          End;
        End;
End;

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

{ appel MDM : debut }
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  F := MdmFn; R := 0;
  If F <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,Ch
      push eax
      mov eax,Bits
      push eax
      mov eax,Rate
      push eax
      mov eax,Bytes
      push eax
      mov eax,PData
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  MdmPlay := R;
End;
{ appel MDM : fin }

Procedure MakeTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Procedure MakeNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  R := 4321 + N; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;


Const
  SN_MIX = 0; SN_TOK = 1; SN_WIN = 2; SN_BIG = 3; SN_NONE = 4; SN_CLICK = 5; SN_HIT = 6;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeNoise(SN_MIX, 900, 40, 6);           { souffle du boulier }
  SndPrio := 1; MakeTone(SN_TOK, 700, 420, 80, 45);      { boule tiree }
  SndPrio := 1; MakeTone(SN_HIT, 900, 1400, 120, 45);    { boule tiree sur un numero joue }
  SndPrio := 2; MakeTone(SN_WIN, 520, 1560, 600, 45);    { gain }
  SndPrio := 3; MakeTone(SN_BIG, 400, 2000, 1400, 50);   { gros gain }
  SndPrio := 2; MakeTone(SN_NONE, 300, 200, 250, 35);    { aucun gain }
  SndPrio := 0; MakeTone(SN_CLICK, 1500, 1500, 25, 25);  { crayon }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Fenetre : PM (texte, boutons, barre d'etat), recopie de l'image        }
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

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ compare Fb a Prv (par mots de 4 octets) et recopie le rectangle qui englobe les changements }
Procedure BlitChanged(H : LongInt);
Var R, K, A, B, NW, X1, X2, R1, R2, F, L : LongInt; P, Q : PLong;
Begin
  NW := BW Div 4;
  X1 := NW; X2 := -1; R1 := -1; R2 := -1;
  A := LongInt(@Fb); B := LongInt(@Prv);
  For R := 0 To BH - 1 Do
  Begin
    F := -1; L := -1;
    For K := 0 To NW - 1 Do
    Begin
      P := Pointer(A + K * 4); Q := Pointer(B + K * 4);
      If P^ <> Q^ Then
      Begin
        If F < 0 Then F := K;
        L := K;
        Q^ := P^;
      End;
    End;
    If F >= 0 Then
    Begin
      If R1 < 0 Then R1 := R;
      R2 := R;
      If F < X1 Then X1 := F;
      If L > X2 Then X2 := L;
    End;
    A := A + BW; B := B + BW;
  End;
  If R1 < 0 Then Exit;
  BlitRect(H, X1 * 4, BH - 1 - R2, X2 * 4 + 3, BH - 1 - R1);
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Var Fg : LongInt;
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, Fg, CLR_PALEGRAY);
End;


Function BtnX(I : LongInt) : LongInt;
Begin
  BtnX := 8 + I * 152;
End;

Function Picking : Boolean;
Begin
  Picking := (State = S_PICK) And (AutoAll = 0);
End;

{ une serie de tirages consecutifs est en cours }
Function InSeries : Boolean;
Begin
  InSeries := (RaceNo > 0) And (RaceNo < Races) And (State <> S_PICK);
End;

Function BtnSig : LongInt;
Begin
  BtnSig := State * 64 + Ord(Picking) + 2 * Ord(InSeries) + 4 * AutoAll + 8 * Bet;
End;

Procedure DrawButtons;
Begin
  Button(BtnX(0), BtnY, BtnW, BtnH, 'Choix auto (A)', Picking Or ((State = S_DONE) And (AutoAll = 0)));
  Button(BtnX(1), BtnY, BtnW, BtnH, 'Effacer le billet', (Picking Or ((State = S_DONE) And (AutoAll = 0) And
         Not InSeries)) And (Spots > 0));
  Button(BtnX(2), BtnY, BtnW, BtnH, 'Mise : ' + IStr(BetVal[Bet]) + ' $ (+)', Picking Or ((State = S_DONE) And
         (AutoAll = 0) And Not InSeries));
  If InSeries And (AutoAll = 0) Then Button(BtnX(3), BtnY, BtnW, BtnH, 'Arr' + Chr(136) + 'ter (Echap)', True)
  Else If State = S_DONE Then Button(BtnX(3), BtnY, BtnW, BtnH, 'Rejouer (Entr' + Chr(130) + 'e)', AutoAll = 0)
  Else If State = S_PICK Then Button(BtnX(3), BtnY, BtnW, BtnH, 'Jouer ! (Entr' + Chr(130) + 'e)', Picking)
  Else Button(BtnX(3), BtnY, BtnW, BtnH, 'Tirage...', False);
  LastBtn := BtnSig;
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  RenderScene;
  Move(Fb, Prv, SizeOf(Fb));
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawButtons;
  DrawStatus;
  LastMsg := Msg; Dirty := 0;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If (Dirty = 0) And (Msg = LastMsg) And (BtnSig = LastBtn) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Dirty <> 0 Then
  Begin
    RenderScene;
    BlitChanged(Hps);
    Dirty := 0;
  End;
  If BtnSig <> LastBtn Then DrawButtons;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

Procedure Touch;
Begin
  Dirty := 1; BackDirty := 1;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

Procedure PickMsg;
Begin
  If AutoAll <> 0 Then
    Msg := 'D' + Chr(130) + 'monstration : l''ordinateur joue des billets au hasard.'
  Else If Spots = 0 Then
    Msg := 'Jouez de 1 ' + Chr(133) + ' 10 num' + Chr(130) + 'ros (clic, fl' + Chr(138) + 'ches et Espace, ou A : au hasard).'
  Else If Spots < MaxSpots Then
    Msg := IStr(Spots) + ' num' + Chr(130) + 'ro(s) jou' + Chr(130) + '(s). Entr' + Chr(130) + 'e : jouer ; ' +
           'encore ' + IStr(MaxSpots - Spots) + ' possible(s).'
  Else Msg := '10 num' + Chr(130) + 'ros jou' + Chr(130) + 's (le maximum). Entr' + Chr(130) + 'e : jouer.';
End;

Procedure ClearDraw;
Var K : LongInt;
Begin
  NDrawn := 0; Hits := 0; MovN := 0;
  For K := 1 To NMax Do IsOut[K] := 0;
End;

{ les 80 boules reposent au fond du boulier }
Procedure SettleDrum;
Var K : LongInt;
Begin
  FillDrum;
  For K := 1 To 40 Do StepDrum(0);
End;

Procedure StartPick;
Begin
  State := S_PICK; StateT := 0;
  ClearDraw;
  If TestMode = 0 Then SettleDrum;
  Banner := ''; Banner2 := '';
  PickMsg;
  Touch;
End;

Procedure NewGame;
Var K : LongInt;
Begin
  Balance := 100; DrawNo := 1; RaceNo := 0; SeriesWon := 0; Gift := 0;
  StDraws := 0; StSpent := 0; StWon := 0; StBest := 0;
  For K := 0 To 10 Do StHits[K] := 0;
  For K := 1 To NMax Do Freq[K] := 0;
  CurX := 0; CurY := 0; DigBuf := 0; DigT := 0;
  ClearTicket;
  StartPick;
End;

{ vitesse : brassage avant la premiere boule, pause entre les boules, sortie d'une boule }
Function MixLen : LongInt;
Begin
  Case Speed Of
    0 : MixLen := 75;
    1 : MixLen := 45;
  Else
    MixLen := 18;
  End;
End;

Function GapLen : LongInt;
Begin
  Case Speed Of
    0 : GapLen := 16;
    1 : GapLen := 7;
  Else
    GapLen := 2;
  End;
End;

Function MoveLen : LongInt;
Begin
  Case Speed Of
    0 : MoveLen := 18;
    1 : MoveLen := 12;
  Else
    MoveLen := 6;
  End;
End;

{ lance un tirage avec le billet courant (paye a son depart) }
Function StartDraw : Boolean;
Var Cost : LongInt;
Begin
  StartDraw := False;
  If State = S_DONE Then StartPick;
  If State <> S_PICK Then Exit;
  If Spots = 0 Then
  Begin
    If (AutoAll = 0) And (TestMode = 0) Then
      If Ask('Aucun num' + Chr(130) + 'ro jou' + Chr(130) + '. En choisir ' + IStr(LastSpots) + ' au hasard ?', 'Keno',
             MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    QuickPick(LastSpots);
  End;
  LastSpots := Spots;
  Cost := BetVal[Bet];
  If Balance < Cost Then
  Begin
    If (AutoAll = 0) And (TestMode = 0) Then
    Begin
      RaceNo := 0;
      Dummy := Ask('Solde insuffisant (' + Money(Balance) + ' $ pour une mise de ' + Money(Cost) + ' $). Baissez la ' +
                   'mise, ou F2 pour une nouvelle partie (solde de 100 $).', 'Keno', MB_OK Or MB_INFORMATION);
      PickMsg;
      Touch;
      Exit;
    End;
    { demonstration ou essais : le solde est renfloue }
    Balance := Balance + 100; Gift := Gift + 100;
  End;
  Balance := Balance - Cost;
  StSpent := StSpent + Cost;
  If (RaceNo <= 0) Or (RaceNo >= Races) Then
  Begin
    RaceNo := 1; SeriesWon := 0;
  End
  Else Inc(RaceNo);
  ClearDraw;
  FillDrum;
  State := S_MIX; StateT := 0;
  Msg := 'Brassage des 80 boules...';
  PlaySnd(SN_MIX);
  Touch;
  StartDraw := True;
End;

Procedure Results;
Var K, Won, Big : LongInt; S : String;
Begin
  Hits := CountHits;
  Won := PayOf(Spots, Hits) * BetVal[Bet];
  LastWin := Won;
  Inc(StHits[Hits]);
  For K := 0 To NDraw - 1 Do Inc(Freq[Drawn[K]]);
  Inc(StDraws);
  Balance := Balance + Won; StWon := StWon + Won; SeriesWon := SeriesWon + Won;
  If Won > StBest Then StBest := Won;
  Big := 100 * BetVal[Bet];
  S := IStr(Hits) + ' bon';
  If Hits > 1 Then S := S + 's';
  S := S + ' sur ' + IStr(Spots);
  If Won >= Big Then
  Begin
    Banner := 'GROS GAIN !'; BannerC := C_YEL;
    Banner2 := S + ' : ' + Money(Won) + ' $';
    PlaySnd(SN_BIG);
  End
  Else If Won > 0 Then
  Begin
    Banner := 'GAGN' + Chr(144) + ' !'; BannerC := C_GREEN;
    Banner2 := S + ' : ' + Money(Won) + ' $';
    PlaySnd(SN_WIN);
  End
  Else
  Begin
    Banner := 'Pas de gain'; BannerC := C_GRAY;
    Banner2 := S;
    PlaySnd(SN_NONE);
  End;
  Msg := 'Tirage n' + Chr(248) + ' ' + IStr(DrawNo) + ' : ' + S + ', gain ' + Money(Won) + ' $ ; solde ' +
         Money(Balance) + ' $.';
  If Races > 1 Then
  Begin
    If RaceNo < Races Then Msg := Msg + ' Tirage suivant de la s' + Chr(130) + 'rie...'
    Else Msg := Msg + ' Fin de la s' + Chr(130) + 'rie : ' + Money(SeriesWon) + ' $ gagn' + Chr(130) + 's.';
  End;
  Inc(DrawNo);
  State := S_DONE; StateT := 0; DemoT := 0;
  Touch;
End;

{ un pas du tirage (40 ms) }
Procedure DrawStep;
Var N, X, Y : LongInt;
Begin
  Inc(StateT);
  Case State Of
    S_MIX :
      Begin
        StepDrum(1);
        If StateT >= MixLen Then
        Begin
          State := S_DRAW; StateT := GapLen;
          BackDirty := 1;
        End;
        Dirty := 1;
      End;
    S_DRAW :
      Begin
        StepDrum(1);
        If MovN > 0 Then
        Begin
          Inc(MovT);
          If MovT >= MovLen Then
          Begin
            Drawn[NDrawn] := MovN;
            IsOut[MovN] := 1;
            Inc(NDrawn);
            Hits := CountHits;
            If TkMark[MovN] <> 0 Then PlaySnd(SN_HIT) Else PlaySnd(SN_TOK);
            Msg := 'Boule ' + IStr(NDrawn) + ' : ' + IStr(MovN) + '   (' + IStr(Hits) + ' bon(s) sur ' + IStr(Spots) + ')';
            MovN := 0; StateT := 0;
            BackDirty := 1;
            If NDrawn >= NDraw Then Results;
          End;
        End
        Else If StateT >= GapLen Then
        Begin
          N := PickBall;
          InDrum[N] := 0;
          MovN := N; MovT := 0; MovLen := MoveLen * 3 Div 2;
          RowPos(NDrawn, X, Y);
          MovX0 := DrX; MovY0 := 44; MovX1 := X; MovY1 := Y;
        End;
        Dirty := 1;
      End;
  End;
End;

{ demonstration : billet au hasard, tirage(s), attente, recommence }
Procedure DemoStep;
Begin
  If (State = S_PICK) Or ((State = S_DONE) And Not InSeries) Then Inc(DemoT);
  If (State = S_PICK) And (DemoT > 40) Then
  Begin
    QuickPick(1 + Rnd(MaxSpots));
    Bet := Rnd(3);
    If Rnd(3) = 0 Then Races := 5 Else Races := 1;
    RaceNo := 0;
    DemoT := 0;
    Touch;
    If StartDraw Then DemoT := 0;
  End
  Else If (State = S_DONE) And Not InSeries And (DemoT > 120) Then
  Begin
    DemoT := 0;
    StartPick;
  End;
End;

Procedure TimerTick;
Var Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci : rien n'avance ni n'est
    dessine hors de WM_PAINT pendant qu'un menu est ouvert ou qu'une autre fenetre est active }
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    WasActive := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
    Exit;
  End;
  Inc(Tick);
  If (State = S_MIX) Or (State = S_DRAW) Then DrawStep
  Else If State = S_DONE Then
  Begin
    Inc(StateT);
    { tirages consecutifs : le suivant part apres une pause }
    If InSeries And (StateT >= 75) Then
      If Not StartDraw Then RaceNo := 0;
  End;
  If AutoAll <> 0 Then DemoStep;
  { numero tape au clavier : un chiffre seul est pris apres une seconde }
  If DigT > 0 Then
  Begin
    Dec(DigT);
    If DigT = 0 Then
    Begin
      If (State = S_PICK) And Toggle(DigBuf) Then
      Begin
        PlaySnd(SN_CLICK);
        PickMsg;
        Touch;
      End;
      DigBuf := 0;
    End;
  End;
  Frame1;
End;

{ ==================================================================== }
{ Commandes, clavier, souris                                            }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  For K := 0 To 4 Do
  Begin
    SetMark(CM_BET0 + K, Bet = K);
    SetMark(CM_RACE0 + K, Races = RaceVal[K]);
  End;
  SetMark(CM_SLOW, Speed = 0); SetMark(CM_NORMAL, Speed = 1); SetMark(CM_FAST, Speed = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Au Keno, on joue de 1 ' + Chr(133) + ' 10 num' + Chr(130) + 'ros sur 80, puis le boulier en tire 20. ' +
       'Les bons num' + Chr(130) + 'ros sont les num' + Chr(130) + 'ros jou' + Chr(130) + 's qui sont sortis.' +
       Chr(10) + Chr(10));
  LAdd('Le gain d' + Chr(130) + 'pend du nombre de num' + Chr(130) + 'ros jou' + Chr(130) + 's et du nombre de bons ' +
       'num' + Chr(130) + 'ros (table des gains ' + Chr(133) + ' droite, en dollars pour la mise choisie) ; il est ' +
       'multipli' + Chr(130) + ' par la mise : 1, 2, 5, 10 ou 25 $. ');
  LAdd('Avec 10 num' + Chr(130) + 'ros, n''en avoir aucun de bon rapporte aussi.' + Chr(10) + Chr(10));
  LAdd('Le m' + Chr(136) + 'me billet peut ' + Chr(136) + 'tre rejou' + Chr(130) + ' pour 2, 5, 10 ou 20 tirages ' +
       'cons' + Chr(130) + 'cutifs (menu Mise) ; chaque tirage est pay' + Chr(130) + ' ' + Chr(133) +
       ' son d' + Chr(130) + 'part, Echap arr' + Chr(136) + 'te la s' + Chr(130) + 'rie.' + Chr(10) + Chr(10));
  LAdd('Billet : cliquez les num' + Chr(130) + 'ros (ou fl' + Chr(138) + 'ches et Espace, ou tapez le num' + Chr(130) +
       'ro) ; A : billet au hasard ; Retour arri' + Chr(138) + 're : effacer ; + et - : mise ; ');
  LAdd('Entr' + Chr(130) + 'e : jouer, puis rejouer le m' + Chr(136) + 'me billet ; F2 : nouvelle partie (solde de ' +
       '100 $) ; F3 : statistiques.');
  Dummy := LMsgBox('Keno - R' + Chr(138) + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

{ table des gains et chances pour le nombre de numeros joues (8 si aucun) }
Procedure ShowOdds;
Var N, B, K : LongInt; P, Any : Double; S : String;
Begin
  N := Spots;
  If N = 0 Then N := LastSpots;
  LClr;
  LAdd('Combinaisons de 20 num' + Chr(130) + 'ros sur 80 : C(80, 20), environ 3,5 x 10^18.' + Chr(10));
  LAdd('Billet de ' + IStr(N) + ' num' + Chr(130) + 'ro(s), gains pour une mise de 1 $ :' + Chr(10) + Chr(10));
  Any := 0.0;
  For B := N DownTo 0 Do
  Begin
    P := ProbHit(N, B);
    If PayOf(N, B) > 0 Then
    Begin
      Any := Any + P;
      LAdd(IStr(B) + ' bon(s) : ' + Money(PayOf(N, B)) + ' $ - ' + OneIn(P) + Chr(10));
    End;
  End;
  LAdd('Un gain, quel qu''il soit : ' + OneIn(Any) + Chr(10));
  LAdd('Retour th' + Chr(130) + 'orique : ' + PctText(Rtp(N)) + ' % des mises.' + Chr(10) + Chr(10));
  S := '';
  For K := 1 To MaxSpots Do
  Begin
    S := S + IStr(K) + ' : ' + PctText(Rtp(K)) + ' %';
    If K < MaxSpots Then S := S + ' ; ';
    If K = 5 Then
    Begin
      LAdd('Retour selon le nombre de num' + Chr(130) + 'ros : ' + S + Chr(10));
      S := '';
    End;
  End;
  LAdd(S);
  Dummy := LMsgBox('Keno - Table des gains et probabilit' + Chr(130) + 's', MB_OK Or MB_INFORMATION);
End;

Procedure ShowStats;
Var K, J, B, Bv : LongInt; S : String; Used : Array[1..NMax] Of LongInt;
Begin
  LClr;
  LAdd('Tirages : ' + IStr(StDraws) + ' ; mises : ' + Money(StSpent) + ' $ ; gains : ' + Money(StWon) + ' $' + Chr(10));
  LAdd('Bilan : ' + Money(StWon - StSpent) + ' $ ; plus gros gain : ' + Money(StBest) + ' $ ; solde : ' +
       Money(Balance) + ' $' + Chr(10) + Chr(10));
  S := '';
  For K := 0 To 10 Do
    If StHits[K] > 0 Then S := S + IStr(K) + ' bon(s) : ' + IStr(StHits[K]) + '  ';
  If S <> '' Then LAdd('Bons num' + Chr(130) + 'ros par tirage : ' + S + Chr(10));
  If StDraws > 0 Then
  Begin
    For K := 1 To NMax Do Used[K] := 0;
    S := '';
    For J := 1 To 8 Do
    Begin
      B := 1; Bv := -1;
      For K := 1 To NMax Do
        If (Used[K] = 0) And (Freq[K] > Bv) Then
        Begin
          Bv := Freq[K]; B := K;
        End;
      Used[B] := 1;
      S := S + IStr(B) + ' (' + IStr(Bv) + ') ';
    End;
    LAdd(Chr(10) + 'Num' + Chr(130) + 'ros les plus sortis : ' + S + Chr(10));
    S := '';
    For K := 1 To NMax Do Used[K] := 0;
    For J := 1 To 8 Do
    Begin
      B := 1; Bv := 1000000;
      For K := 1 To NMax Do
        If (Used[K] = 0) And (Freq[K] < Bv) Then
        Begin
          Bv := Freq[K]; B := K;
        End;
      Used[B] := 1;
      S := S + IStr(B) + ' (' + IStr(Bv) + ') ';
    End;
    LAdd('Num' + Chr(130) + 'ros les moins sortis : ' + S);
  End;
  Dummy := LMsgBox('Keno - Statistiques de la s' + Chr(130) + 'ance', MB_OK Or MB_INFORMATION);
End;

Procedure SetBet(B : LongInt);
Begin
  If (B < 0) Or (B > 4) Then Exit;
  If (State <> S_PICK) And (State <> S_DONE) Then Exit;
  If InSeries Then Exit;
  Bet := B;
  PlaySnd(SN_CLICK);
  Touch;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEWGAME :
      If (AutoAll <> 0) Or (StDraws = 0) Or
         (Ask('Commencer une nouvelle partie (solde de 100 $) ?', 'Keno', MB_YESNO Or MB_QUERY) = MBID_YES) Then
      Begin
        NewGame;
        Redraw;
      End;
    CM_DRAW :
      If AutoAll = 0 Then
      Begin
        If InSeries Then
        Begin
          RaceNo := 0;
          Msg := 'S' + Chr(130) + 'rie arr' + Chr(136) + 't' + Chr(130) + 'e.';
        End
        Else If (State = S_PICK) Or (State = S_DONE) Then
        Begin
          RaceNo := 0;
          Dummy := Ord(StartDraw);
        End;
      End;
    CM_STOP :
      If InSeries And (AutoAll = 0) Then
      Begin
        RaceNo := 0;
        Msg := 'S' + Chr(130) + 'rie arr' + Chr(136) + 't' + Chr(130) + 'e apr' + Chr(138) + 's ce tirage.';
      End;
    CM_AUTO :
      If (AutoAll = 0) And ((State = S_PICK) Or ((State = S_DONE) And Not InSeries)) Then
      Begin
        If State = S_DONE Then StartPick;
        If Spots > 0 Then QuickPick(Spots) Else QuickPick(LastSpots);
        PlaySnd(SN_CLICK);
        PickMsg;
        Touch;
      End;
    CM_CLEAR :
      If Picking Or ((State = S_DONE) And (AutoAll = 0) And Not InSeries) Then
      Begin
        If State = S_DONE Then StartPick;
        ClearTicket;
        PickMsg;
        Touch;
      End;
    CM_STATS : ShowStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    201..205 : SetBet(Id - CM_BET0);
    211..215 :
      If Not InSeries Then
      Begin
        Races := RaceVal[Id - CM_RACE0];
        RaceNo := 0;
        Touch;
      End;
    CM_SLOW : Speed := 0;
    CM_NORMAL : Speed := 1;
    CM_FAST : Speed := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        DemoT := 0;
        If AutoAll = 0 Then
        Begin
          RaceNo := 0; Races := 1;
          If State = S_PICK Then PickMsg;
        End;
        Touch;
      End;
    CM_RULES : ShowRules;
    CM_ODDS : ShowOdds;
    CM_ABOUT : Dummy := Ask('Keno pour OS2-Zero (Presentation Manager) : de 1 ' + Chr(133) + ' 10 num' + Chr(130) +
                            'ros sur 80, 20 tir' + Chr(130) + 's par un boulier ' + Chr(133) + ' air anim' + Chr(130) +
                            ', table des gains et probabilit' + Chr(130) + 's calcul' + Chr(130) + 'es.' + Chr(10) +
                            'R' + Chr(130) + 'alis' + Chr(130) + ' ' + Chr(133) + ' partir du prototype KENO.PAS du ' +
                            'd' + Chr(130) + 'p' + Chr(147) + 't 7iles ; programme en Pascal compil' + Chr(130) +
                            ' par OS2PC.', 'A propos de Keno', MB_OK Or MB_INFORMATION);
  End;
  SetMarks;
  Frame1;
End;

Procedure CellAction(N : LongInt);
Begin
  If AutoAll <> 0 Then Exit;
  If (State = S_DONE) And Not InSeries Then StartPick;
  If Not Picking Then Exit;
  If Toggle(N) Then
  Begin
    PlaySnd(SN_CLICK);
    PickMsg;
    Touch;
  End
  Else Msg := 'Dix num' + Chr(130) + 'ros au plus : enlevez-en un avant d''en jouer un autre.';
  Frame1;
End;

Procedure MoveCur(Dx, Dy : LongInt);
Begin
  If (State = S_DONE) And Not InSeries And (AutoAll = 0) Then StartPick;
  If Not Picking Then Exit;
  CurX := (CurX + Dx + 10) Mod 10; CurY := (CurY + Dy + 8) Mod 8;
  Touch;
  Frame1;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And (KC_CTRL Or KC_ALT)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEWGAME); Exit; End;
      VK_F3 : Begin Command(CM_STATS); Exit; End;
      VK_ESC : Begin Command(CM_STOP); Exit; End;
      VK_LEFT : Begin MoveCur(-1, 0); Exit; End;
      VK_RIGHT : Begin MoveCur(1, 0); Exit; End;
      VK_UP : Begin MoveCur(0, -1); Exit; End;
      VK_DOWN : Begin MoveCur(0, 1); Exit; End;
      VK_SPACE : Begin CellAction(CurY * 10 + CurX + 1); Exit; End;
      VK_NEWLINE, VK_ENTER : Begin Command(CM_DRAW); Exit; End;
      VK_BACKSPACE, VK_DELETE : Begin Command(CM_CLEAR); Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      '0'..'9' :
        If (AutoAll = 0) And ((State = S_PICK) Or ((State = S_DONE) And Not InSeries)) Then
        Begin
          If State = S_DONE Then StartPick;
          DigBuf := DigBuf * 10 + Ch - Ord('0');
          { deux chiffres : le numero est pris tout de suite }
          If DigBuf >= 10 Then DigT := 1 Else DigT := 25;
          Msg := 'Num' + Chr(130) + 'ro tap' + Chr(130) + ' : ' + IStr(DigBuf);
          Frame1;
        End;
      ' ' : CellAction(CurY * 10 + CurX + 1);
      'A' : Command(CM_AUTO);
      'T' : Command(CM_DRAW);
      '+', '=' : Begin SetBet(Bet + 1); SetMarks; Frame1; End;
      '-', '_' : Begin SetBet(Bet - 1); SetMarks; Frame1; End;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, N : LongInt;
Begin
  X := Mx; Y := CH - 1 - My;
  If (Y >= BtnY) And (Y < BtnY + BtnH) Then
  Begin
    If (X >= BtnX(0)) And (X < BtnX(0) + BtnW) Then Command(CM_AUTO)
    Else If (X >= BtnX(1)) And (X < BtnX(1) + BtnW) Then Command(CM_CLEAR)
    Else If (X >= BtnX(2)) And (X < BtnX(2) + BtnW) Then
    Begin
      SetBet((Bet + 1) Mod 5);
      SetMarks; Frame1;
    End
    Else If (X >= BtnX(3)) And (X < BtnX(3) + BtnW) Then Command(CM_DRAW);
    Exit;
  End;
  X := X - OX; Y := Y - OY;
  { une case du billet }
  If (X >= BX0) And (X < BX0 + 10 * BCW) And (Y >= BY0) And (Y < BY0 + 8 * BCH + BGap) Then
  Begin
    Y := Y - BY0;
    If Y >= 4 * BCH + BGap Then Y := Y - BGap
    Else If Y >= 4 * BCH Then Exit;
    CurX := (X - BX0) Div BCW; CurY := Y Div BCH;
    N := CurY * 10 + CurX + 1;
    Touch;
    CellAction(N);
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Procedure RunTests;
Var Ok, K, N, J, B, Bad, Lo, Hi, Steps, Sp, Exp_ : LongInt; P, R, Sum : Double; S : String;
    Obs : Array[0..10] Of LongInt; Paid, Ret : Array[1..10] Of LongInt;
Begin
  Ok := 0;
  Log('KENO /TEST : debut');
  { TEST1 : probabilites (somme 1), retour theorique de chaque billet entre 65 et 78 %, gains croissants }
  Bad := 0; S := '';
  For N := 1 To MaxSpots Do
  Begin
    Sum := 0.0;
    For B := 0 To N Do Sum := Sum + ProbHit(N, B);
    If (Sum < 0.999999) Or (Sum > 1.000001) Then Inc(Bad);
    R := Rtp(N);
    If (R < 0.65) Or (R > 0.78) Then Inc(Bad);
    For B := 1 To N Do
      If (PayOf(N, B) < PayOf(N, B - 1)) And (B > 1) Then Inc(Bad);
    If PayOf(N, N) = 0 Then Inc(Bad);
    S := S + IStr(N) + ':' + PctText(R) + ' ';
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST1 OK retour theorique ' + S);
  End
  Else Log('TEST1 ECHEC ' + IStr(Bad) + ' erreurs ; ' + S);
  Log('  10 numeros : 10 bons ' + OneIn(ProbHit(10, 10)) + ', 0 bon ' + OneIn(ProbHit(10, 0)) + ' ; 1 numero : ' +
      OneIn(ProbHit(1, 1)));
  { TEST2 : 20 000 tirages : 20 numeros distincts de 1 a 80, frequences proches de 5 000 }
  Seed := 8080;
  For K := 1 To NMax Do Freq[K] := 0;
  Bad := 0;
  For J := 1 To 20000 Do
  Begin
    For K := 1 To NMax Do InDrum[K] := 1;
    For K := 0 To NDraw - 1 Do
    Begin
      N := PickBall;
      If (N < 1) Or (N > NMax) Or (InDrum[N] = 0) Then Inc(Bad);
      InDrum[N] := 0;
      Inc(Freq[N]);
    End;
  End;
  Lo := 1000000; Hi := 0;
  For K := 1 To NMax Do
  Begin
    Lo := MinI(Lo, Freq[K]); Hi := MaxI(Hi, Freq[K]);
  End;
  S := 'erreurs=' + IStr(Bad) + ' frequences ' + IStr(Lo) + '..' + IStr(Hi) + ' (attendu ~5000)';
  If (Bad = 0) And (Lo > 4700) And (Hi < 5300) Then
  Begin
    Inc(Ok);
    Log('TEST2 OK ' + S);
  End
  Else Log('TEST2 ECHEC ' + S);
  { TEST3 : 300 000 billets au hasard : bons numeros conformes a la loi, retour mesure des billets de 1 a 4 }
  Bad := 0;
  For K := 0 To 10 Do Obs[K] := 0;
  For K := 1 To 10 Do
  Begin
    Paid[K] := 0; Ret[K] := 0;
  End;
  For J := 1 To 300000 Do
  Begin
    If J Mod 20 = 1 Then
    Begin
      For K := 1 To NMax Do
      Begin
        InDrum[K] := 1; IsOut[K] := 0;
      End;
      For K := 0 To NDraw - 1 Do
      Begin
        N := PickBall;
        InDrum[N] := 0; IsOut[N] := 1;
      End;
    End;
    Sp := 1 + (J Mod 10);
    QuickPick(Sp);
    B := CountHits;
    If Sp = 10 Then Inc(Obs[B]);
    Inc(Paid[Sp]); Ret[Sp] := Ret[Sp] + PayOf(Sp, B);
  End;
  S := '';
  For B := 0 To 5 Do
  Begin
    Exp_ := Trunc(30000.0 * ProbHit(10, B) + 0.5);
    S := S + IStr(B) + ':' + IStr(Obs[B]) + '/' + IStr(Exp_) + ' ';
    If Abs(Obs[B] - Exp_) > Exp_ Div 10 + 30 Then Inc(Bad);
  End;
  Log('  10 numeros, bons observes/attendus : ' + S);
  { retour mesure des billets de 1 a 4 numeros (100 000 chacun, un tirage pour 4 billets) }
  For K := 1 To 10 Do
  Begin
    Paid[K] := 0; Ret[K] := 0;
  End;
  For J := 0 To 399999 Do
  Begin
    If J Mod 4 = 0 Then
    Begin
      For K := 1 To NMax Do
      Begin
        InDrum[K] := 1; IsOut[K] := 0;
      End;
      For K := 0 To NDraw - 1 Do
      Begin
        N := PickBall;
        InDrum[N] := 0; IsOut[N] := 1;
      End;
    End;
    Sp := 1 + (J Mod 4);
    QuickPick(Sp);
    Inc(Paid[Sp]); Ret[Sp] := Ret[Sp] + PayOf(Sp, CountHits);
  End;
  S := '';
  For Sp := 1 To 4 Do
  Begin
    R := Ret[Sp] / Paid[Sp];
    S := S + IStr(Sp) + ':' + PctText(R) + '/' + PctText(Rtp(Sp)) + ' ';
    If Abs(R - Rtp(Sp)) > 0.06 Then Inc(Bad);
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST3 OK retour mesure/theorique ' + S);
  End
  Else Log('TEST3 ECHEC ' + IStr(Bad) + ' ; ' + S);
  { TEST4 : billets construits, 10 numeros au plus, choix au hasard }
  Bad := 0;
  For K := 1 To NMax Do IsOut[K] := 0;
  For K := 0 To NDraw - 1 Do
  Begin
    Drawn[K] := K * 4 + 1; IsOut[K * 4 + 1] := 1;
  End;
  ClearTicket;
  For K := 0 To 6 Do Dummy := Ord(Toggle(Drawn[K]));
  If (Spots <> 7) Or (CountHits <> 7) Or (PayOf(Spots, CountHits) <> 5000) Then Inc(Bad);
  Dummy := Ord(Toggle(2)); Dummy := Ord(Toggle(3)); Dummy := Ord(Toggle(4));
  If (Spots <> 10) Or (CountHits <> 7) Or (PayOf(Spots, CountHits) <> 120) Then Inc(Bad);
  If Toggle(6) Or (Spots <> 10) Then Inc(Bad);
  If Not Toggle(2) Or (Spots <> 9) Then Inc(Bad);
  ClearTicket;
  For K := 2 To 11 Do
    If K Mod 4 <> 1 Then Dummy := Ord(Toggle(K));
  For K := 12 To 20 Do
    If (Spots < 10) And (K Mod 4 <> 1) Then Dummy := Ord(Toggle(K));
  If (Spots <> 10) Or (CountHits <> 0) Or (PayOf(10, 0) <> 2) Then Inc(Bad);
  For J := 1 To 1000 Do
  Begin
    QuickPick(1 + J Mod 10);
    N := 0;
    For K := 1 To NMax Do N := N + TkMark[K];
    If (N <> 1 + J Mod 10) Or (Spots <> N) Then Inc(Bad);
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST4 OK 7 bons sur 7, 7 sur 10, limite de 10, 0 sur 10, 1000 choix au hasard');
  End
  Else Log('TEST4 ECHEC ' + IStr(Bad));
  { TEST5 : 200 tirages complets avec le boulier (series de 5), comptes du solde }
  Seed := 2026; Bad := 0; Steps := 0;
  NewGame;
  AutoAll := 1;
  For J := 1 To 40 Do
  Begin
    Speed := J Mod 3;
    StartPick;
    QuickPick(1 + Rnd(MaxSpots));
    Bet := Rnd(5); Races := 5; RaceNo := 0;
    For K := 1 To 5 Do
    Begin
      If Not StartDraw Then Inc(Bad);
      If RaceNo <> K Then Inc(Bad);
      N := 0;
      While (State <> S_DONE) And (N < 3000) Do
      Begin
        DrawStep;
        Inc(N);
      End;
      Steps := Steps + N;
      If (State <> S_DONE) Or (NDrawn <> NDraw) Then Inc(Bad);
      For B := 0 To NDraw - 1 Do
        For Sp := B + 1 To NDraw - 1 Do
          If Drawn[B] = Drawn[Sp] Then Inc(Bad);
      If Hits <> CountHits Then Inc(Bad);
    End;
    If InSeries Then Inc(Bad);
  End;
  If Balance <> 100 + Gift - StSpent + StWon Then Inc(Bad);
  S := 'tirages=' + IStr(StDraws) + ' pas=' + IStr(Steps) + ' mises=' + IStr(StSpent) + ' gains=' + IStr(StWon) +
       ' meilleur=' + IStr(StBest);
  If (Bad = 0) And (StDraws = 200) Then
  Begin
    Inc(Ok);
    Log('TEST5 OK ' + S);
  End
  Else Log('TEST5 ECHEC erreurs=' + IStr(Bad) + ' ' + S);
  Log('KENO /TEST : ' + IStr(Ok) + '/5 essais reussis');
  Log('KENO /TEST : fin');
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MItem(Style_, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDepth > 0 Then Inc(MCnt[MDepth - 1]);
  MW(Style_); MW(Attr); MW(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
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
Var K : LongInt; S : String;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEWGAME, '~Nouvelle partie' + Chr(9) + 'F2');
  MSep;
  MItem(MIS_TEXT, 0, CM_DRAW, '~Jouer / rejouer' + Chr(9) + 'Entr' + Chr(130) + 'e');
  MItem(MIS_TEXT, 0, CM_AUTO, '~Choix au hasard' + Chr(9) + 'A');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer le billet' + Chr(9) + 'Ret. arr.');
  MItem(MIS_TEXT, 0, CM_STOP, '~Arr' + Chr(136) + 'ter la s' + Chr(130) + 'rie' + Chr(9) + 'Echap');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques' + Chr(9) + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Mise');
  MenuOpen;
  For K := 0 To 4 Do MItem(MIS_TEXT, 0, CM_BET0 + K, 'Mise de ~' + IStr(BetVal[K]) + ' $');
  MSep;
  For K := 0 To 4 Do
  Begin
    If K = 0 Then S := '~Un tirage' Else S := '~' + IStr(RaceVal[K]) + ' tirages cons' + Chr(130) + 'cutifs';
    MItem(MIS_TEXT, 0, CM_RACE0 + K, S);
  End;
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SLOW, 'Tirage ~lent');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'Tirage ~normal');
  MItem(MIS_TEXT, 0, CM_FAST, 'Tirage ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_ODDS, '~Table des gains et probabilit' + Chr(130) + 's');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Keno');
  MenuClose;
  MenuClose;
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := RdB(P + K);
End;

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Banner := ''; Banner2 := ''; Tick := 0; Client := 0; Frame := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Dirty := 1; BackDirty := 1; LastBtn := -1; Modal := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; BannerC := C_GOLD;
  MdmFn := 0; FontH := 0; DemoT := 0; Bet := 1; Races := 1; RaceNo := 0; LastSpots := 8; LastWin := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('KENO'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('KENO'), Z2('Keno'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  NewGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
