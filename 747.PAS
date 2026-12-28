{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype 649.PAS), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: 747 - Loto 7/47 pour le Presentation Manager d'OS2-Zero
                (dossier Jeux du bureau).
}

Program LOTO747;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC 747.PAS   (produit 747.EXE)

  Realise a partir du prototype 649.PAS du depot 7iles (Lotto 6/49 en
  Turbo Pascal et BGI, 640 x 480) : memes regles que la 6/49, mais sept
  numeros sur 47 au lieu de six sur 49. Fenetre de Presentation Manager
  avec les menus et l'apparence d'OS/2 : billets a gauche, bulletin de
  47 cases a droite (cases AUTO et EFF.), boulier de verre ou les 47
  boules tourbillonnent pendant le tirage, rampe des boules tirees en
  bas, boutons et barre d'etat.

  Regles : chaque billet porte sept numeros differents de 1 a 47 (3 $ le
  billet, de 1 a 5 billets par tirage). Le tirage sort sept boules, puis
  une huitieme : le numero complementaire. Lots :
     7/7          gros lot (5 000 000 $ au depart, 1 000 000 $ de plus
                  a chaque tirage sans gagnant)
     6/7 + compl. 250 000 $
     6/7            5 000 $
     5/7              150 $
     4/7               20 $
     3/7 + compl.      10 $
     3/7          un billet gratuit (3 $)
  Les chances (une sur C(47,7) = 62 891 499 pour le gros lot) sont
  calculees par le programme (Aide -> Probabilites et lots).

  Ce qui reprend le prototype : de 1 a 5 billets, choix au clavier, a la
  souris ou au hasard, tirage anime dans un boulier rond, resultats par
  billet. Ce qui est corrige : le tirage bloquait le programme cinq
  secondes (il avance maintenant a la minuterie, le bureau reste libre) ;
  les boules du boulier n'etaient pas celles du tirage (les numeros
  sortent du boulier un a un) ; un billet incomplet pouvait etre joue ;
  la saisie au clavier ouvrait une zone qui bloquait le jeu (les
  chiffres tapes forment le numero). Ce qui s'ajoute : numero
  complementaire, lots et solde, gros lot qui grossit, vitesse du
  tirage, garder les memes numeros, statistiques (numeros les plus et
  les moins sortis), demonstration, bruitages.

  Souris : cliquer un numero du bulletin (le choisir ou l'enlever), un
  billet (le rendre courant), AUTO ou EFF., les boutons. Clavier :
  fleches et Espace (bulletin), chiffres (numero tape directement),
  A (choix automatique), Q (choix automatique de tous les billets),
  Retour arriere (effacer le billet), Tab (billet suivant), + et -
  (ajouter, retirer un billet), T ou Entree (tirage), F2 (nouvelle
  partie), F3 (statistiques), F1 (regles).
  Parametres : /SEED:n ; /AUTO (demonstration) ; /NOSOUND ; /TEST
  (combinaisons et chances, tirages, classement des billets et
  deroulement complet, resultats sur le port serie COM1) ; /BENCH
  (demande 342 : mesure, sans fenetre ni son, de la palette et des sons,
  d'une demonstration avec image, du fond et de la simulation seule, trois
  tours ; temps et empreintes sur COM1). }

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
  VK_BACKSPACE = $05; VK_TAB = $06; VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEWGAME = 101; CM_DRAW = 102; CM_AUTO1 = 103; CM_AUTOALL = 104; CM_CLEAR = 105; CM_ADD = 106; CM_REMOVE = 107;
  CM_NEXT = 108; CM_STATS = 109; CM_QUIT = 110;
  CM_SLOW = 201; CM_NORMAL = 202; CM_FAST = 203; CM_KEEP = 204; CM_SOUND = 205; CM_DEMO = 206;
  CM_RULES = 301; CM_ODDS = 302; CM_ABOUT = 303;
  { image : BW x BH, recopiee en (OX, OY) }
  BW = 608; BH = 368; OX = 8; OY = 8;
  CWant = 624; CHWant = 436;
  BtnY = 382; BtnW = 148; BtnH = 26;
  { billets }
  NTk = 5; NPick = 7; NMax = 47;
  TkX = 8; TkY = 44; TkW = 288; TkH = 52; TkDy = 55;
  { bulletin : 7 x 7 cases (47 numeros, AUTO, EFF.) }
  GX0 = 312; GY0 = 48; GCW = 40; GCH = 38;
  { boulier }
  DrX = 452; DrY = 176; DrR = 128; BR = 11;
  { rampe des boules tirees }
  RmY = 345; RmX0 = 100; RmDx = 42; RmR = 16; RmCX = 396;
  TicketPrice = 3;
  { etats }
  S_PICK = 0; S_MIX = 1; S_DRAW = 2; S_DONE = 3;
  { couleurs de l'image }
  C_BG = 0;                                   { 0..15 : fond degrade }
  C_WHITE = 16; C_BLACK = 17; C_SHADOW = 18; C_PAPER = 19; C_PAPER2 = 20; C_SLIP = 21; C_INK = 22; C_GOLD = 23;
  C_GOLD2 = 24; C_TEXT = 25; C_DIM = 26; C_CURSOR = 27; C_BANNER = 28; C_GLASS = 29; C_GLASS2 = 30; C_RED = 31;
  C_GREEN = 32; C_YEL = 33; C_GRAY = 34; C_DRUM = 35; C_SLOT = 36; C_SLOTR = 37; C_LABEL = 38; C_SLIPT = 39;
  C_BALL = 48;                                { 48 + groupe * 8 + nuance ; groupe 5 : boule grisee }
  SndRate = 11025;
  BallBase : Array[0..5] Of LongInt = ($F0BE10, $2E6CD8, $D83434, $2EA84A, $8C40CC, $9AA0B0);
  { lots : 0 rien, 1 3/7, 2 3/7+C, 3 4/7, 4 5/7, 5 6/7, 6 6/7+C, 7 7/7 }
  Prize : Array[0..7] Of LongInt = (0, 3, 10, 20, 150, 5000, 250000, 0);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { billets : Tk[t * 8 + k], 0 = vide ; Cnt[t] numeros choises }
  Tk : Array[0..NTk * 8 - 1] Of LongInt;
  Cnt, Cat : Array[0..NTk - 1] Of LongInt;
  NTick, Cur, CurX, CurY : LongInt;
  { tirage : Drawn[0..6] les sept boules, Drawn[7] le complementaire }
  Drawn : Array[0..7] Of LongInt;
  NDrawn : LongInt;
  { boulier : boules presentes, position et vitesse (1/16 de point) }
  InDrum : Array[1..NMax] Of LongInt;
  Bx, By, Vx, Vy : Array[1..NMax] Of LongInt;
  MovN, MovT, MovLen, MovX0, MovY0, MovX1, MovY1 : LongInt;
  { partie }
  State, StateT, Speed, Keep, AutoAll, SoundOn, TestMode, Seed, Tick, Modal, MenuUp, MenuStale, WasActive : LongInt;
  Balance, Jackpot, DrawNo, Dirty, BackDirty, LastBtn, DemoT, DigBuf, DigT : LongInt;
  { statistiques de la seance }
  StDraws, StLines, StSpent, StWon : LongInt;
  StCat : Array[0..7] Of LongInt;
  Freq : Array[1..NMax] Of LongInt;
  Banner, Banner2, Msg, LastMsg : String;
  BannerC : LongInt;
  { boules precalculees : nuance de chaque point (255 : hors de la boule) }
  ShAll : Array[0..3 * 33 * 33 - 1] Of Byte;   { rayons 11, 12 et 16 }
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
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt); Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrW(A, V : LongInt); Register;
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt; Register;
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

Function Lo16(V : LongInt) : LongInt; Register;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt; Register;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ racine carree entiere par defaut (Newton). Le depart 2^B (4^B > N) est
  deja au-dessus de la racine : meme resultat qu'en partant de N, en
  quelques pas au lieu d'une quinzaine pour les grands N }
Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y, B : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  B := 0; X := N;
  While X > 0 Do
  Begin
    X := X Shr 2;
    Inc(B);
  End;
  X := 1 Shl B;
  Y := (X + N Div X) Div 2;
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
{ Regles : combinaisons, classement d'un billet, tirage                  }
{ ==================================================================== }

{ C(n, k) : C(47, 7) = 62 891 499 tient dans un LongInt (calcul pas a pas) }
Function Comb(N, K : LongInt) : LongInt; Register;
Var I, R : LongInt;
Begin
  If (K < 0) Or (K > N) Then
  Begin
    Comb := 0;
    Exit;
  End;
  R := 1;
  For I := 0 To K - 1 Do R := R * (N - I) Div (I + 1);
  Comb := R;
End;

{ nombre de combinaisons gagnantes de la categorie C (sur C(47, 7)) }
Function CatCount(C : LongInt) : LongInt; Register;
Begin
  Case C Of
    7 : CatCount := 1;
    6 : CatCount := Comb(7, 6);                          { 6 bons + le complementaire }
    5 : CatCount := Comb(7, 6) * Comb(39, 1);            { 6 bons, ni complementaire }
    4 : CatCount := Comb(7, 5) * Comb(40, 2);            { 5 bons }
    3 : CatCount := Comb(7, 4) * Comb(40, 3);            { 4 bons }
    2 : CatCount := Comb(7, 3) * Comb(39, 3);            { 3 bons + le complementaire }
    1 : CatCount := Comb(7, 3) * Comb(39, 4);            { 3 bons sans le complementaire }
  Else
    CatCount := 0;
  End;
End;

Function CatName(C : LongInt) : String;
Begin
  Case C Of
    7 : CatName := '7/7';
    6 : CatName := '6/7 + compl.';
    5 : CatName := '6/7';
    4 : CatName := '5/7';
    3 : CatName := '4/7';
    2 : CatName := '3/7 + compl.';
    1 : CatName := '3/7';
  Else
    CatName := 'aucun';
  End;
End;

Function CatPrize(C : LongInt) : LongInt; Register;
Begin
  If C = 7 Then CatPrize := Jackpot Else CatPrize := Prize[C];
End;

Function PrizeText(C : LongInt) : String;
Begin
  If C = 7 Then PrizeText := 'GROS LOT : ' + Money(Jackpot) + ' $'
  Else If C = 1 Then PrizeText := 'billet gratuit (3 $)'
  Else If C > 0 Then PrizeText := Money(Prize[C]) + ' $'
  Else PrizeText := 'aucun gain';
End;

Function OnTicket(T, N : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  OnTicket := False;
  For K := 0 To Cnt[T] - 1 Do
    If Tk[T * 8 + K] = N Then OnTicket := True;
End;

Function IsDrawn(N : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  IsDrawn := False;
  For K := 0 To MinI(NDrawn, 7) - 1 Do
    If Drawn[K] = N Then IsDrawn := True;
End;

{ categorie d'un billet de 7 numeros contre le tirage (Drawn[0..6] + Drawn[7]) }
Function Classify(T : LongInt) : LongInt; Register;
Var K, J, M, B : LongInt;
Begin
  M := 0; B := 0;
  For K := 0 To 6 Do
  Begin
    For J := 0 To 6 Do
      If Tk[T * 8 + K] = Drawn[J] Then Inc(M);
    If Tk[T * 8 + K] = Drawn[7] Then B := 1;
  End;
  Case M Of
    7 : Classify := 7;
    6 : If B <> 0 Then Classify := 6 Else Classify := 5;
    5 : Classify := 4;
    4 : Classify := 3;
    3 : If B <> 0 Then Classify := 2 Else Classify := 1;
  Else
    Classify := 0;
  End;
End;

Function Matches(T : LongInt) : LongInt; Register;
Var K, J, M : LongInt;
Begin
  M := 0;
  For K := 0 To Cnt[T] - 1 Do
    For J := 0 To MinI(NDrawn, 7) - 1 Do
      If Tk[T * 8 + K] = Drawn[J] Then Inc(M);
  Matches := M;
End;

Procedure SortTicket(T : LongInt); Register;
Var I, J, V : LongInt;
Begin
  For I := 0 To Cnt[T] - 2 Do
    For J := I + 1 To Cnt[T] - 1 Do
      If Tk[T * 8 + J] < Tk[T * 8 + I] Then
      Begin
        V := Tk[T * 8 + I]; Tk[T * 8 + I] := Tk[T * 8 + J]; Tk[T * 8 + J] := V;
      End;
End;

{ complete le billet T au hasard (garde les numeros deja choisis) }
Procedure QuickPick(T : LongInt); Register;
Var N : LongInt;
Begin
  While Cnt[T] < NPick Do
  Begin
    N := 1 + Rnd(NMax);
    If Not OnTicket(T, N) Then
    Begin
      Tk[T * 8 + Cnt[T]] := N;
      Inc(Cnt[T]);
    End;
  End;
  SortTicket(T);
End;

Procedure ClearTicket(T : LongInt); Register;
Var K : LongInt;
Begin
  For K := 0 To 7 Do Tk[T * 8 + K] := 0;
  Cnt[T] := 0; Cat[T] := -1;
End;

{ choisit ou enleve le numero N du billet courant }
Function Toggle(N : LongInt) : Boolean; Register;
Var K, J : LongInt;
Begin
  Toggle := False;
  If (N < 1) Or (N > NMax) Then Exit;
  For K := 0 To Cnt[Cur] - 1 Do
    If Tk[Cur * 8 + K] = N Then
    Begin
      For J := K To Cnt[Cur] - 2 Do Tk[Cur * 8 + J] := Tk[Cur * 8 + J + 1];
      Dec(Cnt[Cur]);
      Tk[Cur * 8 + Cnt[Cur]] := 0;
      Toggle := True;
      Exit;
    End;
  If Cnt[Cur] >= NPick Then Exit;
  Tk[Cur * 8 + Cnt[Cur]] := N;
  Inc(Cnt[Cur]);
  SortTicket(Cur);
  Toggle := True;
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

{ ==================================================================== }
{ Image en memoire (8 bits, palette en vraies couleurs)                 }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt); Register;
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
Procedure MakeShade(Base, R : LongInt); Register;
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
  For I := 0 To 15 Do SetPal(C_BG + I, Mix($0C1844, $2A4C9C, I, 15));
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $101010); SetPal(C_SHADOW, $060A1E); SetPal(C_PAPER, $FFFBEE);
  SetPal(C_PAPER2, $F4EAD2); SetPal(C_SLIP, $E07070); SetPal(C_INK, $1C3C9C); SetPal(C_GOLD, $F4C83C);
  SetPal(C_GOLD2, $A0801C); SetPal(C_TEXT, $DCE4FF); SetPal(C_DIM, $6070AC); SetPal(C_CURSOR, $1C8CFF);
  SetPal(C_BANNER, $101A48); SetPal(C_GLASS, $B8D4F4); SetPal(C_GLASS2, $6888C0); SetPal(C_RED, $E8463C);
  SetPal(C_GREEN, $6CE890); SetPal(C_YEL, $FFE04A); SetPal(C_GRAY, $A0A8C0); SetPal(C_DRUM, $16245C);
  SetPal(C_SLOT, $101C4C); SetPal(C_SLOTR, $4A5C9C); SetPal(C_LABEL, $FAFAF4); SetPal(C_SLIPT, $B03030);
  For K := 0 To 5 Do
  Begin
    C := BallBase[K];
    For I := 0 To 7 Do
      If I <= 5 Then SetPal(C_BALL + K * 8 + I, Mix(Mix(C, $000000, 6, 10), C, I, 5))
      Else SetPal(C_BALL + K * 8 + I, Mix(C, $FFFFFF, (I - 5) * 4, 10));
  End;
  MakeShade(0, 11); MakeShade(1089, 12); MakeShade(2178, 16);
End;

{ copie de N mots de 4 octets (REP MOVSD : Move copie octet par octet) }
Procedure CopyL(Src, Dst, N : LongInt);
Begin
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsd
    pop edi
    pop esi
  end;
End;

Procedure Pix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

{ remplit N octets (N > 0) a l'adresse Dst avec l'octet C : par mots de
  4 octets (REP STOSD), puis les 0 a 3 derniers (REP STOSB) }
Procedure FillB(Dst, N, C : LongInt); Register;
Begin
  asm
    push edi
    mov edi,Dst
    mov eax,C
    and eax,0FFh
    mov edx,01010101h
    mul edx
    mov ecx,N
    mov edx,ecx
    shr ecx,2
    cld
    rep stosd
    mov ecx,edx
    and ecx,3
    rep stosb
    pop edi
  end;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  If X2 - X1 >= 7 Then
    { rangees de 8 points ou plus : FillB (mots de 4 octets) }
    For Y := Y1 To Y2 Do FillB(LongInt(@Fb[(BH - 1 - Y) * BW + X1]), X2 - X1 + 1, C)
  Else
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

{ demi-largeurs des rangees des disques de rayon 0 a 40 (ISqrt(R^2 + R -
  Dy^2), Dy = 0..R), calculees au premier usage : les boules (rayons 7 a
  16) en dessinent des centaines par image }
Var
  DiscW : Array[0..40, 0..40] Of LongInt;
  DiscOk : LongInt;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W, I, J : LongInt;
Begin
  If (R >= 0) And (R <= 40) Then
  Begin
    If DiscOk = 0 Then
    Begin
      For I := 0 To 40 Do
        For J := 0 To I Do DiscW[I, J] := ISqrt(I * I + I - J * J);
      DiscOk := 1;
    End;
    For Dy := -R To R Do
    Begin
      W := DiscW[R, Abs(Dy)];
      Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
    End;
    Exit;
  End;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

{ anneau : les points (X, Y) avec (R - T)^2 + (R - T) < X^2 + Y^2 <= R^2 + R ;
  pour chaque rangee, ISqrt (racine entiere par defaut) donne directement
  les deux segments de l'anneau au lieu d'essayer les (2R + 1)^2 points }
{ les bornes de chaque rangee du dernier anneau dessine (R, T) sont
  gardees : le boulier redessine le meme anneau a chaque image }
Var
  RingR, RingT : LongInt;
  RingW1, RingW0 : Array[0..1023] Of LongInt;

Procedure Ring(Cx, Cy, R, T, C : LongInt);
Var X, Y, Hi, Lo, W1, W0 : LongInt;
Begin
  If R < 0 Then Exit;
  Hi := R * R + R; Lo := (R - T) * (R - T) + (R - T);
  If R > 511 Then
  Begin
    { trop grand pour les tables : bornes calculees rangee par rangee }
    For Y := -R To R Do
    Begin
      W1 := MinI(R, ISqrt(Hi - Y * Y));
      If Lo - Y * Y >= 0 Then W0 := ISqrt(Lo - Y * Y) Else W0 := -1;
      For X := -W1 To -W0 - 1 Do Pix(Cx + X, Cy + Y, C);
      For X := MaxI(W0 + 1, -W1) To W1 Do Pix(Cx + X, Cy + Y, C);
    End;
    Exit;
  End;
  If (R <> RingR) Or (T <> RingT) Or (R = 0) Then
  Begin
    For Y := -R To R Do
    Begin
      RingW1[Y + R] := MinI(R, ISqrt(Hi - Y * Y));
      If Lo - Y * Y >= 0 Then RingW0[Y + R] := ISqrt(Lo - Y * Y) Else RingW0[Y + R] := -1;
    End;
    RingR := R; RingT := T;
  End;
  For Y := -R To R Do
  Begin
    W1 := RingW1[Y + R]; W0 := RingW0[Y + R];
    For X := -W1 To -W0 - 1 Do Pix(Cx + X, Cy + Y, C);
    For X := MaxI(W0 + 1, -W1) To W1 Do Pix(Cx + X, Cy + Y, C);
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

{ les routines de texte lisent les N caracteres a l'adresse P + 1 (P : la
  chaine) : sans chaine a recopier, leurs variables vont dans les registres }
Procedure FbTextP(X, Y, P, N, C, Sc : LongInt);
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[F + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    End;
  End;
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbTextP(X, Y, LongInt(@S), Length(S), C, Sc);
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
Procedure FbNarrowP(X, Y, P, N, C : LongInt);
Var I, R, K, B, F, X0, O : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
    X0 := X + (I - 1) * 7 - 1;
    If (X0 + 1 >= 0) And (X0 + 6 < BW) And (Y >= 0) And (Y + FontH - 1 < BH) Then
      { caractere entier dans l'image : ecriture directe (sans le test de Pix) }
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[F + R];
        O := (BH - 1 - (Y + R)) * BW + X0;
        For K := 1 To 6 Do
          If (B And ($80 Shr K)) <> 0 Then Fb[O + K] := C;
      End
    Else
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[F + R];
        For K := 1 To 6 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K - 1, Y + R, C);
      End;
  End;
End;

Procedure FbNarrow(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  If FontH = 0 Then Exit;
  FbNarrowP(Cx - (Length(S) * 7 - 1) Div 2, Y, LongInt(@S), Length(S), C);
End;

{ groupe de couleur d'un numero : 1-9, 10-19, 20-29, 30-39, 40-47 }
Function Grp(N : LongInt) : LongInt; Register;
Begin
  Grp := MinI(N Div 10, 4);
End;

{ boule numerotee : sphere precalculee, etiquette blanche, numero ; G = 5 : boule grisee }
Procedure PaintBall(Cx, Cy, R, N, G : LongInt);
Var X, Y, S, Lr, Base, Off, X0, X1, B, O : LongInt;
Begin
  If G < 0 Then G := Grp(N);
  Base := C_BALL + G * 8;
  If R = 11 Then Off := 0 Else If R = 12 Then Off := 1089 Else Off := 2178;
  Disc(Cx + R Div 6, Cy + R Div 5, R, C_SHADOW);
  { sphere : ecriture directe dans l'image, rangee par rangee, avec le
    decoupage aux bords (ce que faisait Pix point par point) }
  X0 := MaxI(-R, -Cx); X1 := MinI(R, BW - 1 - Cx);
  For Y := -R To R Do
  Begin
    If (Cy + Y < 0) Or (Cy + Y >= BH) Then Continue;
    B := (BH - 1 - (Cy + Y)) * BW + Cx;
    O := Off + (Y + 16) * 33 + 16;
    For X := X0 To X1 Do
    Begin
      S := ShAll[O + X];
      If S <> 255 Then Fb[B + X] := Base + S;
    End;
  End;
  Lr := R * 6 Div 10;
  Disc(Cx, Cy, Lr, C_LABEL);
  If N > 0 Then
  Begin
    If R >= 16 Then FbMid(Cx + 1, Cy - 8, IStr(N), C_BLACK)
    Else FbNarrow(Cx + 1, Cy - 7, IStr(N), C_BLACK);
  End;
End;

{ ==================================================================== }
{ Scene                                                                 }
{ ==================================================================== }

Function TicketTop(T : LongInt) : LongInt; Register;
Begin
  TicketTop := TkY + T * TkDy;
End;

Procedure DrawTicket(T : LongInt); Register;
Var Y, K, X, N, G, C : LongInt; S : String;
Begin
  Y := TicketTop(T);
  If T >= NTick Then
  Begin
    { billet non joue : silhouette }
    RRect(TkX, Y, TkX + TkW, Y + TkH - 4, 6, C_BG + 6);
    FbMid(TkX + TkW Div 2, Y + 16, '+ ajouter un billet', C_DIM);
    Exit;
  End;
  RRect(TkX + 3, Y + 3, TkX + TkW + 3, Y + TkH - 1, 6, C_SHADOW);
  RRect(TkX, Y, TkX + TkW, Y + TkH - 4, 6, C_PAPER);
  Rect(TkX + 30, Y + 2, TkX + 30, Y + TkH - 6, C_SLIP);
  If (T = Cur) And (State = S_PICK) Then
  Begin
    Frame2(TkX - 2, Y - 2, TkX + TkW + 2, Y + TkH - 2, C_GOLD);
    Frame2(TkX - 1, Y - 1, TkX + TkW + 1, Y + TkH - 3, C_GOLD);
  End;
  { lettre du billet }
  Disc(TkX + 15, Y + 15, 10, C_SLIP);
  FbMid(TkX + 15, Y + 7, Chr(Ord('A') + T), C_WHITE);
  For K := 0 To NPick - 1 Do
  Begin
    X := TkX + 50 + K * 33;
    N := Tk[T * 8 + K];
    If K < Cnt[T] Then
    Begin
      G := -1;
      If (State = S_DONE) Or (State = S_DRAW) Then
        If Not IsDrawn(N) Then
        Begin
          If (State = S_DONE) Or (NDrawn >= 7) Then G := 5;
          If (NDrawn >= 8) And (N = Drawn[7]) Then G := -1;
        End;
      If (State = S_DONE) Or (State = S_DRAW) Then
        If IsDrawn(N) Or ((NDrawn >= 8) And (N = Drawn[7])) Then Disc(X, Y + 15, 15, C_GOLD);
      PaintBall(X, Y + 15, 12, N, G);
    End
    Else
    Begin
      Ring(X, Y + 15, 12, 1, C_GRAY);
      FbNarrow(X + 1, Y + 8, '?', C_GRAY);
    End;
  End;
  { ligne du bas : etat du billet ou resultat }
  If State = S_DONE Then
  Begin
    C := Cat[T];
    If C > 0 Then
    Begin
      S := CatName(C) + ' : ' + PrizeText(C);
      FbText(TkX + 36, Y + 30, S, C_INK, 1);
    End
    Else FbText(TkX + 36, Y + 30, IStr(Matches(T)) + '/7 : aucun gain', C_GRAY, 1);
  End
  Else If State = S_PICK Then
  Begin
    If Cnt[T] < NPick Then S := 'Choisissez ' + IStr(NPick - Cnt[T]) + ' num' + Chr(130) + 'ro(s)'
    Else S := 'Billet complet - 3 $';
    FbText(TkX + 36, Y + 30, S, C_SLIPT, 1);
  End
  Else FbText(TkX + 36, Y + 30, IStr(Matches(T)) + ' bon(s) num' + Chr(130) + 'ro(s)', C_INK, 1);
End;

{ bulletin : 7 x 7 cases }
Procedure DrawSlip;
Var K, X, Y, N, C : LongInt; S : String;
Begin
  RRect(GX0 - 8, GY0 - 8, GX0 + 7 * GCW + 4, GY0 + 7 * GCH + 4, 8, C_SHADOW);
  RRect(GX0 - 10, GY0 - 10, GX0 + 7 * GCW + 2, GY0 + 7 * GCH + 2, 8, C_PAPER);
  For K := 0 To 48 Do
  Begin
    X := GX0 + (K Mod 7) * GCW; Y := GY0 + (K Div 7) * GCH;
    N := K + 1;
    If N <= NMax Then
    Begin
      C := C_PAPER2;
      Rect(X + 2, Y + 2, X + GCW - 4, Y + GCH - 4, C);
      Frame2(X + 2, Y + 2, X + GCW - 4, Y + GCH - 4, C_SLIP);
      S := IStr(N);
      If N < 10 Then S := '0' + S;
      If OnTicket(Cur, N) Then
      Begin
        { marque au crayon }
        Rect(X + 5, Y + 5, X + GCW - 7, Y + GCH - 7, C_INK);
        FbMid(X + GCW Div 2 - 1, Y + GCH Div 2 - 9, S, C_WHITE);
      End
      Else FbMid(X + GCW Div 2 - 1, Y + GCH Div 2 - 9, S, C_SLIPT);
    End
    Else
    Begin
      Rect(X + 2, Y + 2, X + GCW - 4, Y + GCH - 4, C_SLIP);
      If N = 48 Then S := 'AUTO' Else S := 'EFF.';
      FbMid(X + GCW Div 2 - 1, Y + GCH Div 2 - 9, S, C_WHITE);
    End;
    If (K = CurY * 7 + CurX) And (State = S_PICK) Then
    Begin
      Frame2(X, Y, X + GCW - 2, Y + GCH - 2, C_CURSOR);
      Frame2(X + 1, Y + 1, X + GCW - 3, Y + GCH - 3, C_CURSOR);
    End;
  End;
End;

{ le boulier (fond fixe : verre, socle, tube de sortie) }
Procedure DrawDrumBack;
Var Y, W : LongInt;
Begin
  { socle et tube }
  Rect(DrX - 10, DrY + DrR - 6, DrX + 10, RmY - RmR - 6, C_GLASS2);
  Rect(DrX - 7, DrY + DrR - 6, DrX + 7, RmY - RmR - 6, C_DRUM);
  RRect(DrX - 60, DrY + DrR + 4, DrX + 60, DrY + DrR + 16, 4, C_GOLD2);
  RRect(DrX - 56, DrY + DrR + 4, DrX + 56, DrY + DrR + 12, 4, C_GOLD);
  Disc(DrX + 4, DrY + 6, DrR + 2, C_SHADOW);
  Disc(DrX, DrY, DrR + 3, C_GLASS2);
  Disc(DrX, DrY, DrR, C_DRUM);
  { reflets du verre }
  For Y := -DrR + 18 To -DrR + 40 Do
  Begin
    W := ISqrt(DrR * DrR - Y * Y);
    Rect(DrX - W + 12, DrY + Y, DrX - W + 15, DrY + Y, C_GLASS);
  End;
  Ring(DrX, DrY, DrR + 3, 3, C_GLASS);
End;

Procedure DrawTray;
Var K, X : LongInt;
Begin
  RRect(8, RmY - RmR - 8, BW - 9, RmY + RmR + 6, 8, C_SLOT);
  FbText(18, RmY - 8, 'Tirage', C_TEXT, 1);
  For K := 0 To 7 Do
  Begin
    If K < 7 Then X := RmX0 + K * RmDx Else X := RmCX;
    Disc(X, RmY, RmR + 2, C_SLOTR);
    Disc(X, RmY, RmR, C_SLOT);
    If K < NDrawn Then PaintBall(X, RmY, RmR, Drawn[K], -1)
    Else FbMid(X, RmY - 8, IStr(K + 1), C_DIM);
  End;
  FbText(RmX0 + 6 * RmDx + 18, RmY - 8, '+', C_TEXT, 1);
  FbText(RmCX + 20, RmY - 16, 'compl' + Chr(130) + '-', C_TEXT, 1);
  FbText(RmCX + 20, RmY, 'mentaire', C_TEXT, 1);
  FbText(BW - 92, RmY - 16, 'Solde', C_DIM, 1);
  FbText(BW - 92, RmY, Money(Balance) + ' $', C_GOLD, 1);
End;

Procedure DrawHeader;
Var S : String;
Begin
  FbTextSh(16, 2, 'LOTO 7/47', C_GOLD, 2);
  S := 'Gros lot : ' + Money(Jackpot) + ' $';
  FbTextSh(BW - 16 - Length(S) * 8, 4, S, C_YEL, 1);
  S := 'Tirage n' + Chr(248) + ' ' + IStr(DrawNo) + ' - ' + IStr(NTick) + ' billet(s) : ' + IStr(NTick * TicketPrice) + ' $';
  FbText(BW - 16 - Length(S) * 8, 20, S, C_TEXT, 1);
End;

{ fond : degrade, en-tete, billets, bulletin ou boulier, rampe }
Procedure RenderBack;
Var Y, T : LongInt;
Begin
  For Y := 0 To BH - 1 Do Rect(0, Y, BW - 1, Y, C_BG + MinI(15, Y * 16 Div BH));
  Rect(0, 38, BW - 1, 38, C_DIM);
  DrawHeader;
  For T := 0 To NTk - 1 Do DrawTicket(T);
  If State = S_PICK Then DrawSlip Else DrawDrumBack;
  DrawTray;
  CopyL(LongInt(@Fb), LongInt(@Back), SizeOf(Fb) Div 4);
  BackDirty := 0;
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 28;
  X := DrX - W Div 2; Y := DrY - 34;
  H := 44;
  If Banner2 <> '' Then H := 64;
  RRect(X + 3, Y + 3, X + W + 3, Y + H + 3, 8, C_SHADOW);
  RRect(X, Y, X + W, Y + H, 8, C_BANNER);
  Frame2(X + 3, Y + 3, X + W - 3, Y + H - 3, BannerC);
  FbCenter(DrX, Y + 8, Banner, BannerC, 2);
  If Banner2 <> '' Then FbMid(DrX, Y + 42, Banner2, C_TEXT);
End;

Procedure RenderScene;
Var K, J, N, Ord_ : LongInt; L : Array[0..NMax] Of LongInt;
Begin
  If BackDirty <> 0 Then RenderBack Else CopyL(LongInt(@Back), LongInt(@Fb), SizeOf(Fb) Div 4);
  If State <> S_PICK Then
  Begin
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
      PaintBall(DrX + Bx[Ord_] Div 16, DrY + By[Ord_] Div 16, BR, Ord_, -1);
    End;
    { reflet du verre par-dessus }
    Ring(DrX, DrY, DrR + 3, 3, C_GLASS);
    { boule qui descend vers la rampe }
    If MovN > 0 Then
      PaintBall(MovX0 + (MovX1 - MovX0) * MovT Div MovLen, MovY0 + (MovY1 - MovY0) * MovT Div MovLen, BR + 1, MovN, -1);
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
Procedure StepDrum(Blow : LongInt); Register;
Var K, J, D, Lim, Nx, Ny, Dot, Dx, Dy, Push, Q, QLim, QNear : LongInt;
Begin
  Lim := (DrR - BR - 2) * 16;
  { ISqrt(Q) * 4 > Lim  <=>  Q >= (Lim Div 4 + 1)^2 (Lim est multiple de 4) ;
    ISqrt(Q) * 4 < 2 * BR * 16 - 16  <=>  Q < ((2 * BR * 16 - 16) Div 4)^2 :
    la racine n'est calculee que pour les boules qui touchent le verre ou
    une autre boule }
  QLim := (Lim Div 4 + 1) * (Lim Div 4 + 1);
  QNear := ((2 * BR * 16 - 16) Div 4) * ((2 * BR * 16 - 16) Div 4);
  For K := 1 To NMax Do
    If InDrum[K] <> 0 Then
    Begin
      Vy[K] := Vy[K] + 6;
      { souffle : les boules du bas sont projetees vers le haut }
      If (Blow <> 0) And (By[K] > 50 * 16) And (Rnd(100) < 22) Then
      Begin
        Vy[K] := Vy[K] - 40 - Rnd(60);
        Vx[K] := Vx[K] + Rnd(41) - 20;
      End;
      Vx[K] := MaxI(-120, MinI(120, Vx[K])); Vy[K] := MaxI(-140, MinI(140, Vy[K]));
      Bx[K] := Bx[K] + Vx[K]; By[K] := By[K] + Vy[K];
      Q := (Bx[K] Div 4) * (Bx[K] Div 4) + (By[K] Div 4) * (By[K] Div 4);
      If Q >= QLim Then
      Begin
        D := ISqrt(Q) * 4;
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
            Q := (Dx Div 4) * (Dx Div 4) + (Dy Div 4) * (Dy Div 4);
            If Q < QNear Then
            Begin
              D := ISqrt(Q) * 4;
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

{ ==================================================================== }
{ Bruitages (MDM.DLL chargee a l'execution : sans elle, pas de son)     }
{ ==================================================================== }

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

Procedure PlaySnd(N : LongInt); Register;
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
  SN_MIX = 0; SN_TOK = 1; SN_WIN = 2; SN_BIG = 3; SN_NONE = 4; SN_CLICK = 5;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeNoise(SN_MIX, 900, 40, 6);           { souffle du boulier }
  SndPrio := 1; MakeTone(SN_TOK, 700, 420, 90, 50);      { boule dans la rampe }
  SndPrio := 2; MakeTone(SN_WIN, 520, 1560, 600, 45);    { gain }
  SndPrio := 3; MakeTone(SN_BIG, 400, 2000, 1400, 50);   { gros lot }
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

{ indice du premier mot de 4 octets different entre A et B (N mots, N > 0) ;
  N s'ils sont tous egaux (REPE CMPSD) }
Function FirstDiff(A, B, N : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := N;
  asm
    push esi
    push edi
    mov esi,A
    mov edi,B
    mov ecx,N
    cld
    repe cmpsd
    je @fd
    mov eax,N
    sub eax,ecx
    dec eax
    mov R,eax
  @fd:
    pop edi
    pop esi
  end;
  FirstDiff := R;
End;

{ indice du dernier mot different (il y en a au moins un) : REPE CMPSD a rebours }
Function LastDiff(A, B, N : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := 0;
  asm
    push esi
    push edi
    mov ecx,N
    mov eax,ecx
    dec eax
    shl eax,2
    mov esi,A
    add esi,eax
    mov edi,B
    add edi,eax
    std
    repe cmpsd
    cld
    mov R,ecx
    pop edi
    pop esi
  end;
  LastDiff := R;
End;

{ compare Fb a Prv (par mots de 4 octets), met Prv a jour et rend le
  rectangle qui englobe les changements (mots X1..X2, rangees R1..R2 de
  l'image) ; False si rien n'a change. Chaque rangee : premier et dernier
  mot different par REPE CMPSD, puis copie de l'intervalle (les mots
  egaux qu'il contient restent egaux) }
Function ChangedRect(Var X1, R1, X2, R2 : LongInt) : Boolean;
Var R, A, B, NW, F, L : LongInt;
Begin
  NW := BW Div 4;
  X1 := NW; X2 := -1; R1 := -1; R2 := -1;
  A := LongInt(@Fb); B := LongInt(@Prv);
  For R := 0 To BH - 1 Do
  Begin
    F := FirstDiff(A, B, NW);
    If F < NW Then
    Begin
      L := LastDiff(A, B, NW);
      CopyL(A + F * 4, B + F * 4, L - F + 1);
      If R1 < 0 Then R1 := R;
      R2 := R;
      If F < X1 Then X1 := F;
      If L > X2 Then X2 := L;
    End;
    A := A + BW; B := B + BW;
  End;
  ChangedRect := R1 >= 0;
End;

{ recopie le rectangle qui englobe les changements }
Procedure BlitChanged(H : LongInt);
Var X1, X2, R1, R2 : LongInt;
Begin
  If ChangedRect(X1, R1, X2, R2) Then BlitRect(H, X1 * 4, BH - 1 - R2, X2 * 4 + 3, BH - 1 - R1);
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

Function BtnX(I : LongInt) : LongInt; Register;
Begin
  BtnX := 8 + I * 152;
End;

Function Picking : Boolean;
Begin
  Picking := (State = S_PICK) And (AutoAll = 0);
End;

Function BtnSig : LongInt;
Begin
  BtnSig := State * 16 + Ord(Picking) + 2 * Ord(NTick < NTk) + 4 * AutoAll;
End;

Procedure DrawButtons;
Begin
  Button(BtnX(0), BtnY, BtnW, BtnH, 'Choix auto (A)', Picking);
  Button(BtnX(1), BtnY, BtnW, BtnH, 'Effacer le billet', Picking);
  Button(BtnX(2), BtnY, BtnW, BtnH, 'Ajouter un billet', Picking And (NTick < NTk));
  If State = S_DONE Then Button(BtnX(3), BtnY, BtnW, BtnH, 'Nouveau tirage', AutoAll = 0)
  Else Button(BtnX(3), BtnY, BtnW, BtnH, 'Tirage ! (T)', Picking);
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
  CopyL(LongInt(@Fb), LongInt(@Prv), SizeOf(Fb) Div 4);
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
    Msg := 'D' + Chr(130) + 'monstration : l''ordinateur choisit les num' + Chr(130) + 'ros et lance les tirages.'
  Else If Cnt[Cur] < NPick Then
    Msg := 'Billet ' + Chr(Ord('A') + Cur) + ' : encore ' + IStr(NPick - Cnt[Cur]) + ' num' + Chr(130) +
           'ro(s) ' + Chr(133) + ' choisir (A : au hasard).'
  Else Msg := 'Billet ' + Chr(Ord('A') + Cur) + ' complet. T : tirage ; Tab : billet suivant ; + : un de plus.';
End;

Procedure StartPick(KeepNums : Boolean);
Var T : LongInt;
Begin
  State := S_PICK; StateT := 0; NDrawn := 0; MovN := 0;
  Banner := ''; Banner2 := '';
  For T := 0 To NTk - 1 Do
  Begin
    If Not KeepNums Then ClearTicket(T);
    Cat[T] := -1;
  End;
  Cur := 0;
  PickMsg;
  Touch;
End;

Procedure NewGame;
Var K : LongInt;
Begin
  Balance := 100; Jackpot := 5000000; DrawNo := 1; NTick := 1;
  StDraws := 0; StLines := 0; StSpent := 0; StWon := 0;
  For K := 0 To 7 Do StCat[K] := 0;
  For K := 1 To NMax Do Freq[K] := 0;
  CurX := 0; CurY := 0; DigBuf := 0; DigT := 0;
  StartPick(False);
End;

{ vitesse : brassage avant la premiere boule, pause entre les boules, descente }
Function MixLen : LongInt;
Begin
  Case Speed Of
    0 : MixLen := 90;
    1 : MixLen := 55;
  Else
    MixLen := 22;
  End;
End;

Function GapLen : LongInt;
Begin
  Case Speed Of
    0 : GapLen := 45;
    1 : GapLen := 28;
  Else
    GapLen := 10;
  End;
End;

Function MoveLen : LongInt;
Begin
  Case Speed Of
    0 : MoveLen := 22;
    1 : MoveLen := 15;
  Else
    MoveLen := 8;
  End;
End;

{ lance le tirage (billets complets, solde suffisant) }
Function StartDraw : Boolean;
Var T, Cost, Missing : LongInt;
Begin
  StartDraw := False;
  If State <> S_PICK Then Exit;
  Missing := 0;
  For T := 0 To NTick - 1 Do
    If Cnt[T] < NPick Then Inc(Missing);
  If Missing > 0 Then
  Begin
    If (AutoAll = 0) And (TestMode = 0) Then
      If Ask(IStr(Missing) + ' billet(s) incomplet(s). Les compl' + Chr(130) + 'ter au hasard ?', 'Loto 7/47',
             MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    For T := 0 To NTick - 1 Do QuickPick(T);
  End;
  Cost := NTick * TicketPrice;
  If Balance < Cost Then
  Begin
    If (AutoAll = 0) And (TestMode = 0) Then
    Begin
      Dummy := Ask('Solde insuffisant (' + Money(Balance) + ' $ pour ' + Money(Cost) + ' $). Retirez un billet, ou F2 ' +
                   'pour une nouvelle partie (solde de 100 $).', 'Loto 7/47', MB_OK Or MB_INFORMATION);
      Exit;
    End;
    { demonstration ou essais : le solde est renfloue }
    Balance := Balance + 100;
  End;
  Balance := Balance - Cost;
  StSpent := StSpent + Cost; StLines := StLines + NTick;
  FillDrum;
  NDrawn := 0; MovN := 0;
  State := S_MIX; StateT := 0;
  Msg := 'Brassage des 47 boules...';
  PlaySnd(SN_MIX);
  Touch;
  StartDraw := True;
End;

Procedure Results;
Var T, C, Won, Best : LongInt;
Begin
  Won := 0; Best := 0;
  For T := 0 To NTick - 1 Do
  Begin
    C := Classify(T);
    Cat[T] := C;
    Inc(StCat[C]);
    Won := Won + CatPrize(C);
    If C > Best Then Best := C;
  End;
  For T := 0 To 7 Do Inc(Freq[Drawn[T]]);
  Inc(StDraws);
  Balance := Balance + Won; StWon := StWon + Won;
  If Best = 7 Then
  Begin
    Banner := 'GROS LOT !'; BannerC := C_YEL;
    Banner2 := 'Vous gagnez ' + Money(Won) + ' $';
    Jackpot := 5000000;
    PlaySnd(SN_BIG);
  End
  Else If Won > 0 Then
  Begin
    Banner := 'GAGNANT !'; BannerC := C_GREEN;
    Banner2 := 'Gain : ' + Money(Won) + ' $ (' + CatName(Best) + ')';
    Jackpot := Jackpot + 1000000;
    PlaySnd(SN_WIN);
  End
  Else
  Begin
    Banner := 'Pas de chance'; BannerC := C_GRAY;
    Banner2 := 'Aucun gain cette fois';
    Jackpot := Jackpot + 1000000;
    PlaySnd(SN_NONE);
  End;
  Msg := 'Tirage n' + Chr(248) + ' ' + IStr(DrawNo) + ' : ';
  For T := 0 To 6 Do Msg := Msg + IStr(Drawn[T]) + ' ';
  Msg := Msg + '(compl. ' + IStr(Drawn[7]) + '). Gain : ' + Money(Won) + ' $ ; solde : ' + Money(Balance) + ' $.';
  Inc(DrawNo);
  State := S_DONE; StateT := 0; DemoT := 0;
  Touch;
End;

{ un pas du tirage (40 ms) }
Procedure DrawStep;
Var N, K : LongInt;
Begin
  Inc(StateT);
  Case State Of
    S_MIX :
      Begin
        StepDrum(1);
        If StateT >= MixLen Then
        Begin
          State := S_DRAW; StateT := GapLen;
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
            Inc(NDrawn);
            MovN := 0; StateT := 0;
            PlaySnd(SN_TOK);
            If NDrawn = 8 Then Msg := 'Num' + Chr(130) + 'ro compl' + Chr(130) + 'mentaire : ' + IStr(Drawn[7]) + '.'
            Else Msg := 'Boule ' + IStr(NDrawn) + ' : ' + IStr(Drawn[NDrawn - 1]) + '.';
            BackDirty := 1;
            If NDrawn >= 8 Then Results;
          End;
        End
        Else If StateT >= GapLen Then
        Begin
          N := PickBall;
          InDrum[N] := 0;
          MovN := N; MovT := 0; MovLen := MoveLen;
          MovX0 := DrX; MovY0 := DrY + DrR - BR;
          If NDrawn < 7 Then MovX1 := RmX0 + NDrawn * RmDx Else MovX1 := RmCX;
          MovY1 := RmY;
          K := 0;
        End;
        Dirty := 1;
      End;
  End;
End;

{ demonstration : choix automatique, tirage, attente, recommence }
Procedure DemoStep;
Var T : LongInt;
Begin
  If (State = S_PICK) Or (State = S_DONE) Then Inc(DemoT);
  If (State = S_PICK) And (DemoT > 40) Then
  Begin
    NTick := 1 + Rnd(NTk);
    For T := 0 To NTick - 1 Do
    Begin
      ClearTicket(T);
      QuickPick(T);
    End;
    Touch;
    DemoT := 0;
    If StartDraw Then DemoT := 0;
  End
  Else If (State = S_DONE) And (DemoT > 150) Then
  Begin
    DemoT := 0;
    StartPick(False);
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
  If (State = S_MIX) Or (State = S_DRAW) Then DrawStep;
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
Begin
  SetMark(CM_SLOW, Speed = 0); SetMark(CM_NORMAL, Speed = 1); SetMark(CM_FAST, Speed = 2);
  SetMark(CM_KEEP, Keep <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Le Loto 7/47 suit les r' + Chr(138) + 'gles de la 6/49, avec sept num' + Chr(130) + 'ros sur 47 au lieu ' +
       'de six sur 49. Chaque billet (3 $) porte sept num' + Chr(130) + 'ros diff' + Chr(130) + 'rents de 1 ' +
       Chr(133) + ' 47 ; on joue de 1 ' + Chr(133) + ' 5 billets par tirage.' + Chr(10) + Chr(10));
  LAdd('Le tirage sort sept boules du boulier, puis une huiti' + Chr(138) + 'me : le num' + Chr(130) +
       'ro compl' + Chr(130) + 'mentaire, qui ne compte que pour les lots 6/7 + compl. et 3/7 + compl.' +
       Chr(10) + Chr(10));
  LAdd('Lots : 7/7 gros lot (5 000 000 $, et 1 000 000 $ de plus ' + Chr(133) + ' chaque tirage sans ' +
       'gagnant) ; 6/7 + compl. 250 000 $ ; 6/7 5 000 $ ; 5/7 150 $ ; 4/7 20 $ ; 3/7 + compl. 10 $ ; ');
  LAdd('3/7 un billet gratuit (3 $). Un billet ne gagne que son meilleur lot.' + Chr(10) + Chr(10));
  LAdd('Bulletin : cliquez les num' + Chr(130) + 'ros (ou fl' + Chr(138) + 'ches et Espace, ou tapez le num' +
       Chr(130) + 'ro), AUTO ou A pour un choix au hasard, EFF. ou Retour arri' + Chr(138) + 're pour effacer. ');
  LAdd('Tab : billet suivant ; + et - : un billet de plus ou de moins ; T : tirage ; F2 : nouvelle partie ' +
       '(solde de 100 $) ; F3 : statistiques.');
  Dummy := LMsgBox('Loto 7/47 - R' + Chr(138) + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

{ chances : une sur total / combinaisons gagnantes }
Function OddsText(C : LongInt) : String;
Var T, N, Q : LongInt;
Begin
  T := Comb(NMax, NPick); N := CatCount(C);
  If N <= 0 Then
  Begin
    OddsText := '-';
    Exit;
  End;
  Q := (T + N Div 2) Div N;
  If T Mod N = 0 Then OddsText := '1 sur ' + Money(Q)
  Else If T Div N >= 100 Then OddsText := '1 sur ' + Money(Q)
  Else OddsText := '1 sur ' + IStr(T Div N) + ',' + IStr((T Mod N) * 10 Div N);
End;

Procedure ShowOdds;
Var C, Sum, T : LongInt;
Begin
  T := Comb(NMax, NPick);
  LClr;
  LAdd('Combinaisons possibles : C(47, 7) = ' + Money(T) + Chr(10) + Chr(10));
  For C := 7 DownTo 1 Do
    LAdd(CatName(C) + ' : ' + PrizeText(C) + ' - ' + Money(CatCount(C)) + ' combinaisons, ' + OddsText(C) + Chr(10));
  Sum := 0;
  For C := 1 To 7 Do Sum := Sum + CatCount(C);
  LAdd(Chr(10) + 'Un lot, quel qu''il soit : 1 sur ' + IStr(T Div Sum) + ',' + IStr((T Mod Sum) * 10 Div Sum) +
       ' (' + Money(Sum) + ' combinaisons).');
  Dummy := LMsgBox('Loto 7/47 - Probabilit' + Chr(130) + 's et lots', MB_OK Or MB_INFORMATION);
End;

Procedure ShowStats;
Var C, K, J, B, Bv : LongInt; S : String; Used : Array[1..NMax] Of LongInt;
Begin
  LClr;
  LAdd('Tirages : ' + IStr(StDraws) + ' ; billets jou' + Chr(130) + 's : ' + IStr(StLines) + Chr(10));
  LAdd('Mises : ' + Money(StSpent) + ' $ ; gains : ' + Money(StWon) + ' $ ; bilan : ' + Money(StWon - StSpent) +
       ' $' + Chr(10) + 'Solde : ' + Money(Balance) + ' $ ; gros lot : ' + Money(Jackpot) + ' $' + Chr(10) + Chr(10));
  For C := 7 DownTo 1 Do LAdd(CatName(C) + ' : ' + IStr(StCat[C]) + Chr(10));
  LAdd('sans gain : ' + IStr(StCat[0]) + Chr(10));
  If StDraws > 0 Then
  Begin
    For K := 1 To NMax Do Used[K] := 0;
    S := '';
    For J := 1 To 7 Do
    Begin
      B := 0; Bv := -1;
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
    For J := 1 To 7 Do
    Begin
      B := 0; Bv := 1000000;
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
  Dummy := LMsgBox('Loto 7/47 - Statistiques de la s' + Chr(130) + 'ance', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Var T : LongInt;
Begin
  Case Id Of
    CM_NEWGAME :
      If (AutoAll <> 0) Or (StDraws = 0) Or
         (Ask('Commencer une nouvelle partie (solde de 100 $, gros lot de 5 000 000 $) ?', 'Loto 7/47',
              MB_YESNO Or MB_QUERY) = MBID_YES) Then NewGame;
    CM_DRAW :
      If State = S_DONE Then
      Begin
        If AutoAll = 0 Then StartPick(Keep <> 0);
      End
      Else If Picking Then
      Begin
        If StartDraw Then Msg := 'Brassage des 47 boules...';
      End;
    CM_NEXT :
      If State = S_DONE Then StartPick(Keep <> 0);
    CM_AUTO1 :
      If Picking Then
      Begin
        ClearTicket(Cur);
        QuickPick(Cur);
        PlaySnd(SN_CLICK);
        If Cur < NTick - 1 Then Inc(Cur);
        PickMsg;
        Touch;
      End;
    CM_AUTOALL :
      If Picking Then
      Begin
        For T := 0 To NTick - 1 Do QuickPick(T);
        PickMsg;
        Touch;
      End;
    CM_CLEAR :
      If Picking Then
      Begin
        ClearTicket(Cur);
        PickMsg;
        Touch;
      End;
    CM_ADD :
      If Picking And (NTick < NTk) Then
      Begin
        ClearTicket(NTick);
        Cur := NTick;
        Inc(NTick);
        PickMsg;
        Touch;
      End;
    CM_REMOVE :
      If Picking And (NTick > 1) Then
      Begin
        Dec(NTick);
        ClearTicket(NTick);
        If Cur >= NTick Then Cur := NTick - 1;
        PickMsg;
        Touch;
      End;
    CM_STATS : ShowStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SLOW : Speed := 0;
    CM_NORMAL : Speed := 1;
    CM_FAST : Speed := 2;
    CM_KEEP : Keep := 1 - Keep;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        DemoT := 0;
        If (AutoAll = 0) And (State = S_PICK) Then PickMsg;
        Touch;
      End;
    CM_RULES : ShowRules;
    CM_ODDS : ShowOdds;
    CM_ABOUT : Dummy := Ask('Loto 7/47 pour OS2-Zero (Presentation Manager) : sept num' + Chr(130) + 'ros sur 47, ' +
                            'num' + Chr(130) + 'ro compl' + Chr(130) + 'mentaire, boulier anim' + Chr(130) + '.' +
                            Chr(10) + 'R' + Chr(130) + 'alis' + Chr(130) + ' ' + Chr(133) + ' partir du prototype ' +
                            '649.PAS (Lotto 6/49) du d' + Chr(130) + 'p' + Chr(147) + 't 7iles ; programme en Pascal ' +
                            'compil' + Chr(130) + ' par OS2PC.', 'A propos de Loto 7/47', MB_OK Or MB_INFORMATION);
  End;
  SetMarks;
  Frame1;
End;

Procedure CellAction(K : LongInt); Register;
Begin
  If Not Picking Then Exit;
  If K = 47 Then Command(CM_AUTO1)
  Else If K = 48 Then Command(CM_CLEAR)
  Else If Toggle(K + 1) Then
  Begin
    PlaySnd(SN_CLICK);
    PickMsg;
    Touch;
  End
  Else If Cnt[Cur] >= NPick Then
  Begin
    Msg := 'Le billet ' + Chr(Ord('A') + Cur) + ' a d' + Chr(130) + 'j' + Chr(133) + ' sept num' + Chr(130) +
           'ros : enlevez-en un, ou passez au billet suivant (Tab).';
  End;
  Frame1;
End;

Procedure MoveCur(Dx, Dy : LongInt); Register;
Begin
  CurX := (CurX + Dx + 7) Mod 7; CurY := (CurY + Dy + 7) Mod 7;
  Touch;
  Frame1;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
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
      VK_F5 : Begin Command(CM_DRAW); Exit; End;
      VK_LEFT : Begin If Picking Then MoveCur(-1, 0); Exit; End;
      VK_RIGHT : Begin If Picking Then MoveCur(1, 0); Exit; End;
      VK_UP : Begin If Picking Then MoveCur(0, -1); Exit; End;
      VK_DOWN : Begin If Picking Then MoveCur(0, 1); Exit; End;
      VK_SPACE : Begin CellAction(CurY * 7 + CurX); Exit; End;
      VK_NEWLINE, VK_ENTER : Begin Command(CM_DRAW); Exit; End;
      VK_BACKSPACE, VK_DELETE : Begin Command(CM_CLEAR); Exit; End;
      VK_TAB :
        Begin
          If Picking Then
          Begin
            Cur := (Cur + 1) Mod NTick;
            PickMsg;
            Touch;
            Frame1;
          End;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      '0'..'9' :
        If Picking Then
        Begin
          DigBuf := DigBuf * 10 + Ch - Ord('0');
          If DigBuf >= 10 Then
          Begin
            { deux chiffres : le numero est pris tout de suite }
            DigT := 1;
          End
          Else DigT := 25;
          Msg := 'Num' + Chr(130) + 'ro tap' + Chr(130) + ' : ' + IStr(DigBuf);
          Frame1;
        End;
      ' ' : CellAction(CurY * 7 + CurX);
      'A' : Command(CM_AUTO1);
      'Q' : Command(CM_AUTOALL);
      'T' : Command(CM_DRAW);
      '+', '=' : Command(CM_ADD);
      '-', '_' : Command(CM_REMOVE);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, T, K : LongInt;
Begin
  X := Mx; Y := CH - 1 - My;
  If (Y >= BtnY) And (Y < BtnY + BtnH) Then
  Begin
    If (X >= BtnX(0)) And (X < BtnX(0) + BtnW) Then Command(CM_AUTO1)
    Else If (X >= BtnX(1)) And (X < BtnX(1) + BtnW) Then Command(CM_CLEAR)
    Else If (X >= BtnX(2)) And (X < BtnX(2) + BtnW) Then Command(CM_ADD)
    Else If (X >= BtnX(3)) And (X < BtnX(3) + BtnW) Then Command(CM_DRAW);
    Exit;
  End;
  X := X - OX; Y := Y - OY;
  If State = S_DONE Then
  Begin
    If (X >= 300) And (X < BW) And (Y >= 40) And (Y < BH) Then Command(CM_DRAW);
    Exit;
  End;
  If Not Picking Then Exit;
  { un billet }
  For T := 0 To NTk - 1 Do
    If (X >= TkX) And (X <= TkX + TkW) And (Y >= TicketTop(T)) And (Y < TicketTop(T) + TkH - 4) Then
    Begin
      If T < NTick Then Cur := T
      Else Command(CM_ADD);
      PickMsg;
      Touch;
      Frame1;
      Exit;
    End;
  { le bulletin }
  If (X >= GX0) And (X < GX0 + 7 * GCW) And (Y >= GY0) And (Y < GY0 + 7 * GCH) Then
  Begin
    CurX := (X - GX0) Div GCW; CurY := (Y - GY0) Div GCH;
    K := CurY * 7 + CurX;
    Touch;
    CellAction(K);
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
Var Ok, C, K, N, J, Sum, Bad, Lo, Hi, Steps : LongInt; Obs : Array[0..7] Of LongInt; S : String;
Begin
  Ok := 0;
  Log('747 /TEST : debut');
  { TEST1 : combinaisons et categories : la somme des categories et des billets perdants donne C(47, 7) }
  Sum := 0;
  For C := 1 To 7 Do Sum := Sum + CatCount(C);
  { perdants : 0, 1 ou 2 bons numeros (le complementaire quelconque) }
  N := Comb(7, 0) * Comb(40, 7) + Comb(7, 1) * Comb(40, 6) + Comb(7, 2) * Comb(40, 5);
  S := 'C(47,7)=' + IStr(Comb(47, 7)) + ' gagnants=' + IStr(Sum) + ' perdants=' + IStr(N);
  If (Comb(47, 7) = 62891499) And (Sum + N = Comb(47, 7)) Then
  Begin
    Inc(Ok);
    Log('TEST1 OK ' + S);
  End
  Else Log('TEST1 ECHEC ' + S);
  For C := 7 DownTo 1 Do Log('  ' + CatName(C) + ' : ' + IStr(CatCount(C)) + ' combinaisons, ' + OddsText(C));
  { TEST2 : 20 000 tirages : huit numeros distincts de 1 a 47, frequences proches de 20000 * 8 / 47 }
  Seed := 4747;
  For K := 1 To NMax Do Freq[K] := 0;
  Bad := 0;
  For J := 1 To 20000 Do
  Begin
    For K := 1 To NMax Do InDrum[K] := 1;
    For K := 0 To 7 Do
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
  S := 'erreurs=' + IStr(Bad) + ' frequences ' + IStr(Lo) + '..' + IStr(Hi) + ' (attendu ~3404)';
  If (Bad = 0) And (Lo > 3150) And (Hi < 3660) Then
  Begin
    Inc(Ok);
    Log('TEST2 OK ' + S);
  End
  Else Log('TEST2 ECHEC ' + S);
  { TEST3 : 300 000 billets au hasard contre un tirage fixe : frequence des categories }
  For K := 0 To 7 Do Drawn[K] := K * 5 + 3;
  NDrawn := 8;
  For K := 0 To 7 Do Obs[K] := 0;
  For J := 1 To 300000 Do
  Begin
    ClearTicket(0);
    QuickPick(0);
    Inc(Obs[Classify(0)]);
  End;
  Bad := 0;
  For C := 1 To 4 Do
  Begin
    N := 300000 Div (Comb(47, 7) Div CatCount(C));
    Log('  ' + CatName(C) + ' : ' + IStr(Obs[C]) + ' (attendu ~' + IStr(N) + ')');
    If Abs(Obs[C] - N) > N Div 8 + 5 Then Inc(Bad);
  End;
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST3 OK classement conforme aux probabilites');
  End
  Else Log('TEST3 ECHEC ' + IStr(Bad) + ' categorie(s) hors tolerance');
  { TEST4 : classement de billets construits }
  Bad := 0;
  For K := 0 To 6 Do Tk[K] := Drawn[K];
  Cnt[0] := 7;
  If Classify(0) <> 7 Then Inc(Bad);
  Tk[6] := Drawn[7];
  If Classify(0) <> 6 Then Inc(Bad);
  Tk[6] := 46;
  If Classify(0) <> 5 Then Inc(Bad);
  Tk[5] := 45;
  If Classify(0) <> 4 Then Inc(Bad);
  Tk[4] := 44; Tk[3] := Drawn[7];
  If Classify(0) <> 2 Then Inc(Bad);
  Tk[3] := 42;
  If Classify(0) <> 1 Then Inc(Bad);
  Tk[2] := 41;
  If Classify(0) <> 0 Then Inc(Bad);
  If Bad = 0 Then
  Begin
    Inc(Ok);
    Log('TEST4 OK 7/7, 6/7+C, 6/7, 5/7, 3/7+C, 3/7, perdant');
  End
  Else Log('TEST4 ECHEC ' + IStr(Bad));
  { TEST5 : 200 tirages complets (brassage, huit boules, resultats) aux trois vitesses }
  Seed := 2026; Bad := 0; Steps := 0;
  NewGame;
  AutoAll := 1;
  For J := 1 To 200 Do
  Begin
    Speed := J Mod 3;
    StartPick(False);
    NTick := 1 + Rnd(NTk);
    For K := 0 To NTick - 1 Do QuickPick(K);
    If Not StartDraw Then Inc(Bad);
    N := 0;
    While (State <> S_DONE) And (N < 2000) Do
    Begin
      DrawStep;
      Inc(N);
    End;
    Steps := Steps + N;
    If State <> S_DONE Then Inc(Bad);
    For K := 0 To 7 Do
      For C := K + 1 To 7 Do
        If Drawn[K] = Drawn[C] Then Inc(Bad);
  End;
  S := 'tirages=' + IStr(StDraws) + ' pas=' + IStr(Steps) + ' mises=' + IStr(StSpent) + ' gains=' + IStr(StWon) +
       ' 3/7=' + IStr(StCat[1]) + ' 3/7+C=' + IStr(StCat[2]) + ' 4/7=' + IStr(StCat[3]) + ' 5/7=' + IStr(StCat[4]);
  If (Bad = 0) And (StDraws = 200) Then
  Begin
    Inc(Ok);
    Log('TEST5 OK ' + S);
  End
  Else Log('TEST5 ECHEC erreurs=' + IStr(Bad) + ' ' + S);
  Log('747 /TEST : ' + IStr(Ok) + '/5 essais reussis');
  Log('747 /TEST : fin');
End;

{ ==================================================================== }
{ Mesure (/BENCH) : sans fenetre ni son, resultats sur COM1             }
{ ==================================================================== }

{ Trois tours ; dans chaque tour : palette et boules precalculees
  (InitPal, 20 fois) et sons (MakeSounds, 5 fois) ; une demonstration de
  2 500 pas avec l'image de chaque pas qui change (comme Frame1 :
  RenderScene, puis la comparaison avec l'image precedente de
  BlitChanged) ; le fond seul (billets, bulletin, boulier, rampe :
  RenderBack, 60 fois) ; la simulation seule (demonstration de 20 000
  pas sans image). Les empreintes (hachage des tampons, une image sur
  32) doivent etre les memes d'une version du programme a l'autre ; le
  temps du hachage est retire des mesures. }

Var
  BenchH, BenchHT : LongInt;

Procedure BenchBuf(A, N : LongInt);
Var I, H, T : LongInt; P : PByte;
Begin
  T := KTicks;
  H := BenchH;
  For I := 0 To N - 1 Do
  Begin
    P := Pointer(A + I);
    H := H * 31 + P^;
  End;
  BenchH := H;
  BenchHT := BenchHT + KTicks - T;
End;

Procedure BenchLog(Tour : LongInt; S : String; T : LongInt);
Begin
  Log('747 /BENCH : tour ' + IStr(Tour) + ' : ' + S + ' ' + IStr(T) + ' ms, empreinte ' + IStr(BenchH));
End;

Procedure RunBench;
Var Tour, K, N, T, Tot, X1, R1, X2, R2, Nb : LongInt;
Begin
  Log('747 /BENCH : debut');
  LoadFont;
  For Tour := 1 To 3 Do
  Begin
    Tot := 0;
    { palette, boules precalculees, sons }
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For K := 1 To 20 Do InitPal;
    For K := 1 To 5 Do MakeSounds;
    T := KTicks - T;
    BenchBuf(LongInt(@Bmi), SizeOf(Bmi));
    BenchBuf(LongInt(@ShAll), SizeOf(ShAll));
    BenchBuf(LongInt(@SndBuf), NSndBuf);
    BenchLog(Tour, 'palette, boules et sons', T); Tot := Tot + T;
    { demonstration avec l'image }
    Seed := 747; Speed := 1; AutoAll := 1; Keep := 1; DemoT := 0;
    NewGame;
    FillChar(Prv, SizeOf(Prv), 0);
    Nb := 0;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 2500 Do
    Begin
      If (State = S_MIX) Or (State = S_DRAW) Then DrawStep;
      DemoStep;
      If Dirty <> 0 Then
      Begin
        RenderScene;
        If ChangedRect(X1, R1, X2, R2) Then Nb := Nb + (X2 - X1 + 1) * (R2 - R1 + 1);
        Dirty := 0;
      End;
      If N Mod 32 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchH := (BenchH * 31 + Nb) * 31 + Balance;
    BenchLog(Tour, 'demonstration de 2500 pas avec image (' + IStr(StDraws) + ' tirages, solde ' + IStr(Balance) +
             ')', T); Tot := Tot + T;
    { fond seul }
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 60 Do
    Begin
      If N Mod 2 = 0 Then State := S_PICK Else State := S_DONE;
      Cur := N Mod NTick; CurX := N Mod 7; CurY := (N Div 7) Mod 7;
      RenderBack;
      If N Mod 4 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchLog(Tour, 'fond (x60)', T); Tot := Tot + T;
    { simulation seule }
    Seed := 4711; AutoAll := 1; DemoT := 0;
    NewGame;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 20000 Do
    Begin
      If (State = S_MIX) Or (State = S_DRAW) Then DrawStep;
      DemoStep;
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@Freq), SizeOf(Freq));
    BenchBuf(LongInt(@StCat), SizeOf(StCat));
    BenchBuf(LongInt(@Bx), SizeOf(Bx));
    BenchBuf(LongInt(@By), SizeOf(By));
    BenchLog(Tour, 'simulation seule 20000 pas (' + IStr(StDraws) + ' tirages, gains ' + IStr(StWon) + ')', T);
    Tot := Tot + T;
    Log('747 /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms');
  End;
  Log('747 /BENCH : fin');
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
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEWGAME, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_DRAW, '~Tirage' + Chr(9) + 'T');
  MItem(MIS_TEXT, 0, CM_NEXT, 'Nouveau ~billet apr' + Chr(138) + 's le tirage');
  MSep;
  MItem(MIS_TEXT, 0, CM_AUTO1, '~Choix automatique du billet' + Chr(9) + 'A');
  MItem(MIS_TEXT, 0, CM_AUTOALL, 'Choix automatique de ~tous les billets' + Chr(9) + 'Q');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer le billet' + Chr(9) + 'Retour arri' + Chr(138) + 're');
  MItem(MIS_TEXT, 0, CM_ADD, '~Ajouter un billet' + Chr(9) + '+');
  MItem(MIS_TEXT, 0, CM_REMOVE, '~Retirer un billet' + Chr(9) + '-');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques' + Chr(9) + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SLOW, 'Tirage ~lent');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'Tirage ~normal');
  MItem(MIS_TEXT, 0, CM_FAST, 'Tirage ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_KEEP, '~Garder les m' + Chr(136) + 'mes num' + Chr(130) + 'ros');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + Chr(130) + 'monstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_ODDS, '~Probabilit' + Chr(130) + 's et lots');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Loto 7/47');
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
  Flg, Sw, Sh, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Banner := ''; Banner2 := ''; Tick := 0; Client := 0; Frame := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Dirty := 1; BackDirty := 1; LastBtn := -1; Modal := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; Speed := 1; Keep := 1; BannerC := C_GOLD;
  MdmFn := 0; FontH := 0; DemoT := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 2 Then
  Begin
    RunBench;
    Halt(0);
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
  Dummy := WinRegisterClass(Hab, Z('LOTO747'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('LOTO747'), Z2('Loto 7/47'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  NewGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
