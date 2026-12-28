{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ARRAYP - Casse-tete de fleches, jeu de reflexion pour le
                Presentation Manager d'OS2-Zero (dossier Jeux du bureau).
}

Program ARRAYP;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC ARRAYP.PAS   (produit ARRAYP.EXE)

  Le genre du "puzzle de fleches" : la grille est couverte de fleches en
  serpentins (des traits qui suivent les cases et se terminent par une
  pointe). Cliquer une fleche la fait avancer dans la direction de sa
  pointe : tout le serpentin suit la pointe et sort de la grille. Si une
  autre fleche se trouve sur le chemin de la pointe, la fleche la heurte,
  revient a sa place et l'on perd une vie (trois coeurs par grille). Il
  faut vider la grille en choisissant les fleches dans le bon ordre.

  Les grilles sont fabriquees par le programme pour etre toujours
  gagnables : les fleches sont posees une a une, chacune avec un chemin
  de sortie libre au moment ou elle est posee ; l'ordre inverse de la pose
  est donc une solution. Retirer une fleche ne fait que liberer des cases :
  la grille reste gagnable quel que soit l'ordre choisi par le joueur, et
  une fleche au moins peut toujours sortir.

  Fenetre de Presentation Manager avec menus et apparence d'OS/2 : en
  haut le niveau, les coeurs, le temps et le nombre de fleches ; la grille
  blanche aux fleches noires (image en memoire recopiee par GpiDrawBits) ;
  la fleche sous la souris est surlignee en bleu, celle qui heurte devient
  rouge ; barre d'etat en bas. Niveaux : facile (7 x 9), moyen (10 x 12),
  difficile (14 x 17), cauchemar (22 x 27).

  Souris : cliquer une fleche. Clavier : H (indice : une fleche qui peut
  sortir clignote), G (grille), R (recommencer la meme grille), F2
  (nouvelle grille), F1 (regles).
  Parametres : /SEED:n ; /NIVEAU:n (1 a 4) ; /AUTO (demonstration) ;
  /NOSOUND ; /TEST (300 grilles de tous les niveaux : couverture, chaque
  grille videe par l'ordre inverse de la pose et par des ordres au
  hasard, collisions et vies, animation ; resultats sur le port serie
  COM1) ; /BENCH (demande 346 : mesure, sans fenetre ni son, de la
  fabrication de 160 grilles, d'une demonstration avec image, de l'image
  Cauchemar et de la simulation seule, trois tours ; temps et empreintes
  sur COM1). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_RESTART = 102; CM_HINT = 103; CM_QUIT = 104;
  CM_LV0 = 201; CM_LV1 = 202; CM_LV2 = 203; CM_LV3 = 204;
  CM_GRID = 301; CM_SOUND = 302; CM_DEMO = 303;
  CM_RULES = 401; CM_ABOUT = 402;

  BW = 448; BH = 392; OX = 8; OY = 8;
  CWant = 464; CHWant = 428;
  HdrH = 34;                       { bande du haut : niveau, coeurs, temps }
  AreaW = 432; AreaH = 352;        { place de la grille }
  MaxCols = 22; MaxRows = 27; MaxCell = MaxCols * MaxRows;
  MaxAr = 400; MaxPath = 2 * MaxCell;
  S_PLAY = 0; S_MOVE = 1; S_WON = 2; S_LOST = 3;

  C_BG = 0; C_PAPER = 1; C_GRID = 2; C_INK = 3; C_HOVER = 4; C_BAD = 5; C_HINT = 6; C_HEART = 7; C_HEART2 = 8;
  C_TITLE = 9; C_TEXT = 10; C_DIM = 11; C_WHITE = 12; C_BLACK = 13; C_SHADOW = 14; C_FRAME = 15; C_GOLD = 16;
  C_BAND = 17; C_EMPTYH = 18;

  LvName : Array[0..3] Of String[10] = ('Facile', 'Moyen', 'Difficile', 'Cauchemar');
  LvCols : Array[0..3] Of LongInt = (7, 10, 14, 22);
  LvRows : Array[0..3] Of LongInt = (9, 12, 17, 27);
  LvMaxLen : Array[0..3] Of LongInt = (5, 7, 9, 12);
  { directions : 0 haut, 1 droite, 2 bas, 3 gauche }
  DirX : Array[0..3] Of LongInt = (0, 1, 0, -1);
  DirY : Array[0..3] Of LongInt = (-1, 0, 1, 0);
  SndRate = 11025;

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { grille }
  Cols, Rows, CellSz, GX0, GY0, Level, NCellG : LongInt;
  Owner : Array[0..MaxCell - 1] Of LongInt;
  { fleches : cases de la queue a la pointe }
  NAr, NPath, NAlive : LongInt;
  ArStart, ArLen, ArDir, ArAlive, ArOrder : Array[0..MaxAr - 1] Of LongInt;
  PathC : Array[0..MaxPath - 1] Of LongInt;
  { partie }
  State, StT, Lives, Mistakes, Hover, HintAr, HintT, ShowGrid, AutoAll, SoundOn, TestMode, Seed, GameSeed : LongInt;
  Modal, MenuUp, MenuStale, WasActive, Tick, Dirty, Elapsed, Started, DemoT, Solved : LongInt;
  BestT : Array[0..3] Of LongInt;
  { animation : fleche MovAr, avance MovPos (1/8 de case), jusqu'a MovGoal ; MovBack : rebond }
  MovAr, MovPos, MovGoal, MovBack, MovSpd, MovHit : LongInt;
  Msg, LastMsg : String;
  SndBuf : Array[0..19999] Of Byte;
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
Var I, R, K, B, F : LongInt;
Begin
  For I := 1 To N Do
  Begin
    F := RdB(P + I) * FontH;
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

{ ==================================================================== }
{ Grille : fabrication, chemin de sortie                                }
{ ==================================================================== }

Function CellX(C : LongInt) : LongInt; Register;
Begin
  CellX := C Mod Cols;
End;

Function CellY(C : LongInt) : LongInt; Register;
Begin
  CellY := C Div Cols;
End;

Function Inside(X, Y : LongInt) : Boolean; Register;
Begin
  Inside := (X >= 0) And (X < Cols) And (Y >= 0) And (Y < Rows);
End;

Function HeadCell(A : LongInt) : LongInt; Register;
Begin
  HeadCell := PathC[ArStart[A] + ArLen[A] - 1];
End;

{ chemin de sortie de la fleche A : -1 s'il est libre, sinon nombre de cases libres avant l'obstacle }
Function Blocked(A : LongInt) : LongInt; Register;
Var X, Y, D, N, O : LongInt;
Begin
  Blocked := -1;
  X := CellX(HeadCell(A)); Y := CellY(HeadCell(A)); D := ArDir[A];
  N := 0;
  While True Do
  Begin
    X := X + DirX[D]; Y := Y + DirY[D];
    If Not Inside(X, Y) Then Exit;
    O := Owner[Y * Cols + X];
    If (O >= 0) And (O <> A) Then
    Begin
      Blocked := N;
      Exit;
    End;
    Inc(N);
  End;
End;

{ nombre de cases du chemin de sortie jusqu'au bord }
Function ExitDist(A : LongInt) : LongInt; Register;
Var X, Y, D, N : LongInt;
Begin
  X := CellX(HeadCell(A)); Y := CellY(HeadCell(A)); D := ArDir[A];
  N := 0;
  While Inside(X + DirX[D], Y + DirY[D]) Do
  Begin
    X := X + DirX[D]; Y := Y + DirY[D];
    Inc(N);
  End;
  ExitDist := N;
End;

Var
  WalkC : Array[0..31] Of LongInt;
  NWalk : LongInt;

Function InWalk(C : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  InWalk := False;
  For K := 0 To NWalk - 1 Do
    If WalkC[K] = C Then
    Begin
      InWalk := True;
      Exit;
    End;
End;

{ le chemin de sortie depuis la case C dans la direction D est libre (cases vides, hors du serpentin) }
Function RayFree(C, D : LongInt) : Boolean; Register;
Var X, Y : LongInt;
Begin
  RayFree := False;
  X := CellX(C); Y := CellY(C);
  While True Do
  Begin
    X := X + DirX[D]; Y := Y + DirY[D];
    If Not Inside(X, Y) Then Break;
    If (Owner[Y * Cols + X] >= 0) Or InWalk(Y * Cols + X) Then Exit;
  End;
  RayFree := True;
End;

Function DirBetween(A, B : LongInt) : LongInt; Register;
Var Dx, Dy : LongInt;
Begin
  Dx := CellX(B) - CellX(A); Dy := CellY(B) - CellY(A);
  If Dy < 0 Then DirBetween := 0
  Else If Dx > 0 Then DirBetween := 1
  Else If Dy > 0 Then DirBetween := 2
  Else DirBetween := 3;
End;

{ essaie de poser un serpentin d'environ L cases a partir de la case S : marche au hasard (surtout
  tout droit), puis une pointe dont le chemin de sortie est libre }
Function TryPlace(S, L : LongInt) : Boolean; Register;
Var K, D, Nd, X, Y, C, J, Pick, Hd, E, Side, R : LongInt; Ok : Boolean; Cand : Array[0..3] Of LongInt;
Begin
  TryPlace := False;
  If (NAr >= MaxAr) Or (NPath + L + 1 > MaxPath) Or (Owner[S] >= 0) Then Exit;
  NWalk := 1; WalkC[0] := S;
  D := Rnd(4);
  For K := 1 To L - 2 Do
  Begin
    If Rnd(100) < 62 Then
    Begin
      Cand[0] := D; Cand[1] := (D + 1) And 3; Cand[2] := (D + 3) And 3;
    End
    Else If Rnd(2) = 0 Then
    Begin
      Cand[0] := (D + 1) And 3; Cand[1] := D; Cand[2] := (D + 3) And 3;
    End
    Else
    Begin
      Cand[0] := (D + 3) And 3; Cand[1] := D; Cand[2] := (D + 1) And 3;
    End;
    Pick := -1;
    For J := 0 To 2 Do
      If Pick < 0 Then
      Begin
        Nd := Cand[J];
        X := CellX(WalkC[NWalk - 1]) + DirX[Nd]; Y := CellY(WalkC[NWalk - 1]) + DirY[Nd];
        If Inside(X, Y) Then
        Begin
          C := Y * Cols + X;
          If (Owner[C] < 0) And Not InWalk(C) Then Pick := Nd;
        End;
      End;
    If Pick < 0 Then Break;
    D := Pick;
    WalkC[NWalk] := (CellY(WalkC[NWalk - 1]) + DirY[D]) * Cols + CellX(WalkC[NWalk - 1]) + DirX[D];
    Inc(NWalk);
  End;
  { pointe : a une extremite, une case de plus dans une direction dont la sortie est libre }
  Ok := False;
  For Side := 0 To 1 Do
  Begin
    If Ok Then Break;
    If Side = 1 Then
      For K := 0 To NWalk Div 2 - 1 Do
      Begin
        C := WalkC[K]; WalkC[K] := WalkC[NWalk - 1 - K]; WalkC[NWalk - 1 - K] := C;
      End;
    E := WalkC[NWalk - 1];
    { d'abord la direction de la derniere marche, sans case de plus }
    If NWalk >= 2 Then
    Begin
      Hd := DirBetween(WalkC[NWalk - 2], E);
      If RayFree(E, Hd) Then
      Begin
        Ok := True;
        Break;
      End;
    End;
    R := Rnd(4);
    For J := 0 To 3 Do
    Begin
      Hd := (R + J) And 3;
      X := CellX(E) + DirX[Hd]; Y := CellY(E) + DirY[Hd];
      If Not Inside(X, Y) Then Continue;
      C := Y * Cols + X;
      If (Owner[C] >= 0) Or InWalk(C) Then Continue;
      If RayFree(C, Hd) Then
      Begin
        WalkC[NWalk] := C; Inc(NWalk);
        Ok := True;
        Break;
      End;
    End;
  End;
  If Not Ok Or (NWalk < 2) Then Exit;
  ArStart[NAr] := NPath; ArLen[NAr] := NWalk; ArDir[NAr] := Hd; ArAlive[NAr] := 1; ArOrder[NAr] := NAr;
  For K := 0 To NWalk - 1 Do
  Begin
    PathC[NPath + K] := WalkC[K];
    Owner[WalkC[K]] := NAr;
  End;
  NPath := NPath + NWalk;
  Inc(NAr);
  TryPlace := True;
End;

Procedure Generate(Lv : LongInt); Register;
Var C, K, T, Mx, D, Md, N : LongInt; Ord_, RingD : Array[0..MaxCell - 1] Of LongInt;
Begin
  Level := Lv;
  Cols := LvCols[Lv]; Rows := LvRows[Lv]; NCellG := Cols * Rows; Mx := LvMaxLen[Lv];
  CellSz := MinI(AreaW Div Cols, AreaH Div Rows);
  GX0 := (BW - Cols * CellSz) Div 2; GY0 := HdrH + 2 + (AreaH - Rows * CellSz) Div 2;
  For C := 0 To NCellG - 1 Do Owner[C] := -1;
  NAr := 0; NPath := 0;
  { du centre vers les bords : les premieres fleches traversent des cases encore vides, les
    dernieres, pres des bords, ont un chemin de sortie court }
  N := 0;
  Md := (MinI(Cols, Rows) + 1) Div 2;
  { distance de chaque case au bord, calculee une fois (et non a chaque anneau) }
  For C := 0 To NCellG - 1 Do
    RingD[C] := MinI(MinI(CellX(C), Cols - 1 - CellX(C)), MinI(CellY(C), Rows - 1 - CellY(C)));
  For D := Md DownTo 0 Do
    For C := 0 To NCellG - 1 Do
      If RingD[C] = D Then
      Begin
        Ord_[N] := C; Inc(N);
      End;
  { melange leger a l'interieur de chaque anneau }
  For K := 0 To N - 2 Do
    If Rnd(3) = 0 Then
    Begin
      C := Ord_[K]; Ord_[K] := Ord_[K + 1]; Ord_[K + 1] := C;
    End;
  For T := 0 To 2 Do
    For K := 0 To N - 1 Do
      If Owner[Ord_[K]] < 0 Then Dummy := Ord(TryPlace(Ord_[K], 2 + Rnd(Mx - 1)));
  For T := 0 To 3 Do
    For K := 0 To N - 1 Do
      If Owner[Ord_[K]] < 0 Then Dummy := Ord(TryPlace(Ord_[K], 1 + Rnd(3)));
  NAlive := NAr;
End;

Function Coverage : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  For C := 0 To NCellG - 1 Do
    If Owner[C] >= 0 Then Inc(N);
  Coverage := N * 100 Div NCellG;
End;

{ une fleche qui peut sortir (-1 s'il n'y en a pas) }
Function FindFree : LongInt;
Var A, N, Pick : LongInt;
Begin
  FindFree := -1; N := 0;
  For A := 0 To NAr - 1 Do
    If (ArAlive[A] <> 0) And (Blocked(A) < 0) Then Inc(N);
  If N = 0 Then Exit;
  Pick := Rnd(N);
  For A := 0 To NAr - 1 Do
    If (ArAlive[A] <> 0) And (Blocked(A) < 0) Then
    Begin
      If Pick = 0 Then
      Begin
        FindFree := A;
        Exit;
      End;
      Dec(Pick);
    End;
End;

Procedure RemoveArrow(A : LongInt); Register;
Var K : LongInt;
Begin
  For K := 0 To ArLen[A] - 1 Do Owner[PathC[ArStart[A] + K]] := -1;
  ArAlive[A] := 0;
  Dec(NAlive);
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure InitPal;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_BG, $CCCCCC); SetPal(C_PAPER, $FFFFFF); SetPal(C_GRID, $D8DCE8); SetPal(C_INK, $1C1C30);
  SetPal(C_HOVER, $2850D0); SetPal(C_BAD, $E02828); SetPal(C_HINT, $18A040); SetPal(C_HEART, $F04860);
  SetPal(C_HEART2, $FFA0B0); SetPal(C_TITLE, $E83C5C); SetPal(C_TEXT, $000000); SetPal(C_DIM, $606060);
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000); SetPal(C_SHADOW, $000000); SetPal(C_FRAME, $808080);
  SetPal(C_GOLD, $C89010); SetPal(C_BAND, $E4E4EC); SetPal(C_EMPTYH, $C8C8D0);
End;

{ dans la grille seulement }
Procedure GRect(X1, Y1, X2, Y2, C : LongInt);
Var Bx1, By1, Bx2, By2 : LongInt;
Begin
  Bx1 := GX0; By1 := GY0; Bx2 := GX0 + Cols * CellSz - 1; By2 := GY0 + Rows * CellSz - 1;
  If X1 < Bx1 Then X1 := Bx1;
  If Y1 < By1 Then Y1 := By1;
  If X2 > Bx2 Then X2 := Bx2;
  If Y2 > By2 Then Y2 := By2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rect(X1, Y1, X2, Y2, C);
End;

Function PixOfCell(V : LongInt) : LongInt; Register;
Begin
  PixOfCell := V * CellSz + CellSz Div 2;
End;

{ case I du chemin prolonge de la fleche A (au-dela de la pointe : tout droit) }
Procedure ExtCell(A, I : LongInt; Var X, Y : LongInt);
Var H : LongInt;
Begin
  If I < ArLen[A] Then
  Begin
    X := CellX(PathC[ArStart[A] + I]); Y := CellY(PathC[ArStart[A] + I]);
  End
  Else
  Begin
    H := HeadCell(A);
    X := CellX(H) + DirX[ArDir[A]] * (I - ArLen[A] + 1);
    Y := CellY(H) + DirY[ArDir[A]] * (I - ArLen[A] + 1);
  End;
End;

{ point (en 1/8 de case) a la position P (1/8) du chemin prolonge }
Procedure ExtPoint(A, P : LongInt; Var Px, Py : LongInt);
Var I, F, X1, Y1, X2, Y2 : LongInt;
Begin
  I := P Div 8; F := P Mod 8;
  ExtCell(A, I, X1, Y1); ExtCell(A, I + 1, X2, Y2);
  Px := X1 * 8 + (X2 - X1) * F; Py := Y1 * 8 + (Y2 - Y1) * F;
End;

Procedure Seg(X1, Y1, X2, Y2, W, C : LongInt);
Var T : LongInt;
Begin
  { X, Y en 1/8 de case -> points }
  X1 := GX0 + X1 * CellSz Div 8 + CellSz Div 2; Y1 := GY0 + Y1 * CellSz Div 8 + CellSz Div 2;
  X2 := GX0 + X2 * CellSz Div 8 + CellSz Div 2; Y2 := GY0 + Y2 * CellSz Div 8 + CellSz Div 2;
  If X1 > X2 Then
  Begin
    T := X1; X1 := X2; X2 := T;
  End;
  If Y1 > Y2 Then
  Begin
    T := Y1; Y1 := Y2; Y2 := T;
  End;
  GRect(X1 - W Div 2, Y1 - W Div 2, X2 + (W - 1) Div 2, Y2 + (W - 1) Div 2, C);
End;

{ pointe : triangle plein, sommet dans la direction D }
Procedure HeadTri(Px, Py, D, C : LongInt);
Var Cx, Cy, S, K, Hw : LongInt;
Begin
  Cx := GX0 + Px * CellSz Div 8 + CellSz Div 2; Cy := GY0 + Py * CellSz Div 8 + CellSz Div 2;
  S := MaxI(4, CellSz * 2 Div 5);
  For K := 0 To S Do
  Begin
    Hw := (S - K) * 3 Div 5;
    Case D Of
      0 : GRect(Cx - Hw, Cy - K, Cx + Hw, Cy - K, C);
      2 : GRect(Cx - Hw, Cy + K, Cx + Hw, Cy + K, C);
      1 : GRect(Cx + K, Cy - Hw, Cx + K, Cy + Hw, C);
      3 : GRect(Cx - K, Cy - Hw, Cx - K, Cy + Hw, C);
    End;
  End;
End;

{ la fleche A avancee de P (1/8 de case) }
Procedure DrawArrow(A, P, C : LongInt); Register;
Var I, I0, I1, W, X1, Y1, X2, Y2, Ex, Ey : LongInt;
Begin
  W := MaxI(2, CellSz Div 6);
  I0 := P Div 8; I1 := (P + (ArLen[A] - 1) * 8) Div 8;
  ExtPoint(A, P, X1, Y1);
  For I := I0 + 1 To I1 Do
  Begin
    ExtCell(A, I, X2, Y2);
    X2 := X2 * 8; Y2 := Y2 * 8;
    Seg(X1, Y1, X2, Y2, W, C);
    X1 := X2; Y1 := Y2;
  End;
  ExtPoint(A, P + (ArLen[A] - 1) * 8, Ex, Ey);
  Seg(X1, Y1, Ex, Ey, W, C);
  HeadTri(Ex, Ey, ArDir[A], C);
End;

Procedure DrawHeart(X, Y, C, C2 : LongInt);
Const
  Hp : Array[0..10] Of String[13] = ('  ###   ###  ', ' ##### ##### ', '#############', '#############',
                                      '#############', ' ########### ', '  #########  ', '   #######   ',
                                      '    #####    ', '     ###     ', '      #      ');
Var I, J : LongInt;
Begin
  For J := 0 To 10 Do
    For I := 1 To 13 Do
      If Hp[J][I] = '#' Then Pix(X + I - 1, Y + J, C);
  Pix(X + 3, Y + 2, C2); Pix(X + 2, Y + 3, C2); Pix(X + 3, Y + 3, C2);
End;

Function TimeText(S : LongInt) : String;
Var T : String;
Begin
  T := IStr(S Mod 60);
  If Length(T) < 2 Then T := '0' + T;
  TimeText := IStr(S Div 60) + ':' + T;
End;

Procedure RenderAll;
Var X, Y, A, C, K, W : LongInt; S : String;
Begin
  Rect(0, 0, BW - 1, BH - 1, C_BG);
  { bande du haut }
  Rect(0, 0, BW - 1, HdrH - 3, C_BAND);
  Rect(0, HdrH - 2, BW - 1, HdrH - 2, C_FRAME); Rect(0, HdrH - 1, BW - 1, HdrH - 1, C_WHITE);
  FbText((BW - Length(LvName[Level]) * 8) Div 2, 1, LvName[Level], C_TITLE, 1);
  For K := 0 To 2 Do
    If K < Lives Then DrawHeart(BW Div 2 - 24 + K * 17, 19, C_HEART, C_HEART2)
    Else DrawHeart(BW Div 2 - 24 + K * 17, 19, C_EMPTYH, C_EMPTYH);
  FbText(10, 9, TimeText(Elapsed), C_DIM, 1);
  S := IStr(NAlive) + ' fl' + Chr(138) + 'che';
  If NAlive > 1 Then S := S + 's';
  FbText(BW - 10 - Length(S) * 8, 9, S, C_DIM, 1);
  { la grille }
  W := Cols * CellSz;
  Rect(GX0 - 2, GY0 - 2, GX0 + W + 1, GY0 + Rows * CellSz + 1, C_FRAME);
  Rect(GX0 - 1, GY0 - 1, GX0 + W, GY0 + Rows * CellSz, C_WHITE);
  Rect(GX0, GY0, GX0 + W - 1, GY0 + Rows * CellSz - 1, C_PAPER);
  If ShowGrid <> 0 Then
  Begin
    For X := 1 To Cols - 1 Do Rect(GX0 + X * CellSz, GY0, GX0 + X * CellSz, GY0 + Rows * CellSz - 1, C_GRID);
    For Y := 1 To Rows - 1 Do Rect(GX0, GY0 + Y * CellSz, GX0 + W - 1, GY0 + Y * CellSz, C_GRID);
  End;
  For A := 0 To NAr - 1 Do
  Begin
    If (ArAlive[A] = 0) Or ((State = S_MOVE) And (A = MovAr)) Then Continue;
    C := C_INK;
    If A = Hover Then C := C_HOVER;
    If (A = HintAr) And (HintT > 0) And ((HintT Div 5) Mod 2 = 0) Then C := C_HINT;
    DrawArrow(A, 0, C);
  End;
  If State = S_MOVE Then
  Begin
    If MovHit <> 0 Then C := C_BAD Else C := C_HOVER;
    DrawArrow(MovAr, MovPos, C);
  End;
  { fin de grille }
  If (State = S_WON) Or (State = S_LOST) Then
  Begin
    If State = S_WON Then S := 'Grille termin' + Chr(130) + 'e !' Else S := 'Plus de vies';
    X := BW Div 2; Y := GY0 + Rows * CellSz Div 2 - 30;
    Rect(X - 150 + 4, Y + 4, X + 150 + 4, Y + 62, C_FRAME);
    Rect(X - 150, Y, X + 150, Y + 58, C_BAND);
    Rect(X - 150, Y, X + 150, Y, C_WHITE); Rect(X - 150, Y, X - 150, Y + 58, C_WHITE);
    Rect(X - 150, Y + 58, X + 150, Y + 58, C_FRAME); Rect(X + 150, Y, X + 150, Y + 58, C_FRAME);
    FbText(X - Length(S) * 8, Y + 6, S, C_TITLE, 2);
    If State = S_WON Then S := 'Temps ' + TimeText(Elapsed) + ', erreurs : ' + IStr(Mistakes)
    Else S := 'R : recommencer   F2 : nouvelle grille';
    FbText(X - Length(S) * 4, Y + 38, S, C_TEXT, 1);
  End;
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Const
  SN_GO = 0; SN_BUMP = 1; SN_WIN = 2; SN_LOSE = 3; SN_HINT = 4;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; MakeTone(SN_GO, 700, 1500, 120, 35);     { la fleche sort }
  SndPrio := 2; MakeNoise(SN_BUMP, 160, 90, 3);          { la fleche heurte }
  SndPrio := 3; MakeTone(SN_WIN, 500, 1800, 700, 40);    { grille videe }
  SndPrio := 3; MakeTone(SN_LOSE, 600, 120, 800, 45);    { plus de vies }
  SndPrio := 0; MakeTone(SN_HINT, 1200, 1200, 60, 25);
  SndPrio := 0;
End;

Procedure PlayMsg;
Begin
  If AutoAll <> 0 Then Msg := 'D' + Chr(130) + 'monstration : l''ordinateur vide la grille. F2 : jouer.'
  Else Msg := 'Cliquez une fl' + Chr(138) + 'che ; H : indice, R : recommencer.';
End;

{ nouvelle grille (Same : la meme qu'avant) }
Procedure NewGrid(Same : Boolean);
Begin
  If Not Same Then GameSeed := (Seed Shr 4) Mod 1000000;
  Seed := GameSeed + Level * 7919;
  Generate(Level);
  Seed := Seed Xor $5A5A;
  State := S_PLAY; StT := 0; Lives := 3; Mistakes := 0; Hover := -1; HintAr := -1; HintT := 0;
  Elapsed := 0; Started := 0; DemoT := 0; MovAr := -1;
  PlayMsg;
  Dirty := 1;
End;

{ clic sur la fleche A }
Procedure ShootArrow(A : LongInt);
Var B : LongInt;
Begin
  If (State <> S_PLAY) Or (A < 0) Or (A >= NAr) Then Exit;
  If ArAlive[A] = 0 Then Exit;
  If Started = 0 Then Started := 1;
  HintT := 0;
  B := Blocked(A);
  MovAr := A; MovPos := 0; MovHit := 0; MovBack := 0;
  If B < 0 Then
  Begin
    { la fleche sort : ses cases sont liberees tout de suite }
    MovGoal := (ExitDist(A) + ArLen[A] + 1) * 8;
    RemoveArrow(A);
    MovSpd := 3;
    PlaySnd(SN_GO);
  End
  Else
  Begin
    { elle avance jusqu'a l'obstacle, le touche et revient }
    MovGoal := B * 8 + 4;
    MovHit := 1; MovSpd := 4;
    Dec(Lives); Inc(Mistakes);
    PlaySnd(SN_BUMP);
    Msg := 'La fl' + Chr(138) + 'che heurte une autre fl' + Chr(138) + 'che : une vie de moins.';
  End;
  State := S_MOVE;
  Dirty := 1;
End;

Procedure EndMove;
Begin
  State := S_PLAY;
  MovAr := -1;
  If NAlive = 0 Then
  Begin
    State := S_WON; StT := 0;
    If (BestT[Level] = 0) Or (Elapsed < BestT[Level]) Then BestT[Level] := MaxI(1, Elapsed);
    PlaySnd(SN_WIN);
    Msg := 'Grille termin' + Chr(130) + 'e en ' + TimeText(Elapsed) + ' (record ' + TimeText(BestT[Level]) +
           '). F2 : nouvelle.';
  End
  Else If Lives <= 0 Then
  Begin
    State := S_LOST; StT := 0;
    PlaySnd(SN_LOSE);
    Msg := 'Plus de vies. R : recommencer ; F2 : nouvelle grille.';
  End;
  Dirty := 1;
End;

{ un pas d'animation (30 ms) }
Procedure StepMove;
Begin
  If State <> S_MOVE Then Exit;
  If MovBack = 0 Then
  Begin
    MovPos := MovPos + MovSpd;
    If MovHit = 0 Then MovSpd := MinI(16, MovSpd + 1);
    If MovPos >= MovGoal Then
    Begin
      MovPos := MovGoal;
      If MovHit <> 0 Then MovBack := 1 Else EndMove;
    End;
  End
  Else
  Begin
    MovPos := MovPos - MovSpd;
    If MovPos <= 0 Then
    Begin
      MovPos := 0;
      EndMove;
    End;
  End;
  Dirty := 1;
End;

Procedure ShowHint;
Begin
  If State <> S_PLAY Then Exit;
  HintAr := FindFree;
  If HintAr >= 0 Then
  Begin
    HintT := 60;
    PlaySnd(SN_HINT);
    Msg := 'Indice : la fl' + Chr(138) + 'che qui clignote en vert peut sortir.';
  End;
  Dirty := 1;
End;

Procedure GameTick;
Begin
  Inc(StT);
  If (Started <> 0) And ((State = S_PLAY) Or (State = S_MOVE)) And (StT Mod 33 = 0) Then
  Begin
    Inc(Elapsed);
    Dirty := 1;
  End;
  If HintT > 0 Then
  Begin
    Dec(HintT);
    If HintT Mod 5 = 0 Then Dirty := 1;
  End;
  StepMove;
  If AutoAll <> 0 Then
  Begin
    Inc(DemoT);
    If (State = S_PLAY) And (DemoT >= 12) Then
    Begin
      DemoT := 0;
      ShootArrow(FindFree);
    End
    Else If ((State = S_WON) Or (State = S_LOST)) And (DemoT > 100) Then
    Begin
      Level := (Level + 1) Mod 4;
      NewGrid(False);
    End;
  End;
End;

{ fleche sous le point (X, Y) de l'image }
Function ArrowAt(X, Y : LongInt) : LongInt; Register;
Var Cx, Cy : LongInt;
Begin
  ArrowAt := -1;
  If (X < GX0) Or (Y < GY0) Then Exit;
  Cx := (X - GX0) Div CellSz; Cy := (Y - GY0) Div CellSz;
  If Not Inside(Cx, Cy) Then Exit;
  ArrowAt := Owner[Cy * Cols + Cx];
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

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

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
  RenderAll;
  CopyL(LongInt(@Fb), LongInt(@Prv), SizeOf(Fb) Div 4);
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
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
  If (Dirty = 0) And (Msg = LastMsg) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Dirty <> 0 Then
  Begin
    RenderAll;
    BlitChanged(Hps);
    Dirty := 0;
  End;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

Procedure TimerTick;
Var Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci }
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
  GameTick;
  Frame1;
End;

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
  SetMark(CM_LV0, Level = 0); SetMark(CM_LV1, Level = 1); SetMark(CM_LV2, Level = 2); SetMark(CM_LV3, Level = 3);
  SetMark(CM_GRID, ShowGrid <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('La grille est couverte de fl' + Chr(138) + 'ches en serpentins. Cliquez une fl' + Chr(138) + 'che : elle ' +
       'avance dans la direction de sa pointe, tout le serpentin suit la pointe et sort de la grille.' + Chr(13) +
       Chr(10) + Chr(13) + Chr(10));
  LAdd('Si une autre fl' + Chr(138) + 'che se trouve sur le chemin de la pointe, la fl' + Chr(138) + 'che la heurte ' +
       'et revient ' + Chr(133) + ' sa place : vous perdez une vie. Trois vies par grille.' + Chr(13) + Chr(10) +
       Chr(13) + Chr(10));
  LAdd('Videz la grille en choisissant les fl' + Chr(138) + 'ches dans le bon ordre. Chaque grille est fabriqu' +
       Chr(130) + 'e pour ' + Chr(136) + 'tre gagnable, et elle le reste quel que soit l''ordre choisi : une ' +
       'fl' + Chr(138) + 'che au moins peut toujours sortir.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
  LAdd('H : indice (une fl' + Chr(138) + 'che qui peut sortir clignote en vert) ; G : grille ; R : recommencer la ' +
       'm' + Chr(136) + 'me grille ; F2 : nouvelle grille.');
  Dummy := LMsgBox('Casse-t' + Chr(136) + 'te de fl' + Chr(138) + 'ches - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : Begin AutoAll := 0; NewGrid(False); End;
    CM_RESTART : Begin AutoAll := 0; NewGrid(True); End;
    CM_HINT : ShowHint;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_LV0, CM_LV1, CM_LV2, CM_LV3 :
      Begin
        Level := Id - CM_LV0;
        NewGrid(False);
      End;
    CM_GRID : ShowGrid := 1 - ShowGrid;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        NewGrid(False);
      End;
    CM_RULES : ShowRules;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Casse-t' + Chr(136) + 'te de fl' + Chr(138) + 'ches pour OS2-Zero' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Jeu de r' + Chr(130) + 'flexion du genre du puzzle de fl' + Chr(138) + 'ches : quatre niveaux, grilles ' +
             'fabriqu' + Chr(130) + 'es par le programme et toujours gagnables.' + Chr(13) + Chr(10) + Chr(13) + Chr(10));
        LAdd('Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos du Casse-t' + Chr(136) + 'te de fl' + Chr(138) + 'ches', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Dirty := 1;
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
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
    End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'H', '?' : Command(CM_HINT);
      'G' : Command(CM_GRID);
      'R' : Command(CM_RESTART);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure MouseAt(Mx, My : LongInt; Click : Boolean);
Var A : LongInt;
Begin
  A := ArrowAt(Mx - OX, CH - 1 - My - OY);
  If Click Then
  Begin
    If AutoAll <> 0 Then Exit;
    If State = S_PLAY Then ShootArrow(A);
  End
  Else If A <> Hover Then
  Begin
    Hover := A;
    Dirty := 1;
  End;
  Frame1;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_MOUSEMOVE :
      Begin
        If (Modal = 0) And (MenuUp = 0) Then MouseAt(S16(Mp1), S16(Mp1 Shr 16), False);
        MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseAt(S16(Mp1), S16(Mp1 Shr 16), True);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  If TBad < 12 Then Log('  erreur : ' + S);
End;

Procedure Verdict(N : LongInt; S : String);
Begin
  If TBad = 0 Then
  Begin
    Inc(TOk);
    Log('TEST' + IStr(N) + ' OK ' + S);
  End
  Else Log('TEST' + IStr(N) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

{ termine l'animation en cours }
Procedure Settle;
Var K : LongInt;
Begin
  K := 0;
  While (State = S_MOVE) And (K < 2000) Do
  Begin
    StepMove; Inc(K);
  End;
  If State = S_MOVE Then Bad('animation sans fin');
End;

Procedure RunTests;
Var G, Lv, A, K, N, C, Cov, Free, Tries, Ar, Moves, Bumps : LongInt; CovS : Array[0..3] Of LongInt;
    NArS : Array[0..3] Of LongInt; S : String;
Begin
  TOk := 0; TBad := 0;
  Log('ARRAYP /TEST : Casse-tete de fleches');
  InitPal;
  For Lv := 0 To 3 Do
  Begin
    CovS[Lv] := 0; NArS[Lv] := 0;
  End;
  { TEST1 : 300 grilles : couverture, cases et serpentins coherents }
  For G := 0 To 299 Do
  Begin
    Lv := G Mod 4; Seed := 1000 + G * 37;
    Generate(Lv);
    Cov := Coverage;
    CovS[Lv] := CovS[Lv] + Cov; NArS[Lv] := NArS[Lv] + NAr;
    If Cov < 70 Then Bad('grille ' + IStr(G) + ' couverte a ' + IStr(Cov) + ' %');
    N := 0;
    For A := 0 To NAr - 1 Do
    Begin
      If ArLen[A] < 2 Then Bad('fleche trop courte');
      For K := 0 To ArLen[A] - 1 Do
      Begin
        C := PathC[ArStart[A] + K];
        If Owner[C] <> A Then Bad('case ' + IStr(C) + ' mal attribuee');
        If K > 0 Then
          If Abs(CellX(C) - CellX(PathC[ArStart[A] + K - 1])) + Abs(CellY(C) - CellY(PathC[ArStart[A] + K - 1])) <> 1 Then
            Bad('serpentin discontinu');
      End;
      N := N + ArLen[A];
    End;
    C := 0;
    For K := 0 To NCellG - 1 Do
      If Owner[K] >= 0 Then Inc(C);
    If C <> N Then Bad('cases occupees ' + IStr(C) + ' / ' + IStr(N));
  End;
  S := '';
  For Lv := 0 To 3 Do S := S + LvName[Lv] + ' ' + IStr(CovS[Lv] Div 75) + ' % (' + IStr(NArS[Lv] Div 75) + ' fleches) ';
  Verdict(1, '300 grilles : ' + S);
  { TEST2 : chaque grille se vide dans l'ordre inverse de la pose }
  For G := 0 To 299 Do
  Begin
    Lv := G Mod 4; Seed := 1000 + G * 37;
    Generate(Lv);
    For A := NAr - 1 DownTo 0 Do
    Begin
      If Blocked(A) >= 0 Then
      Begin
        Bad('grille ' + IStr(G) + ' : fleche ' + IStr(A) + ' bloquee dans l''ordre inverse');
        Break;
      End;
      RemoveArrow(A);
    End;
  End;
  Verdict(2, '300 grilles videes dans l''ordre inverse de la pose');
  { TEST3 : ordres au hasard : il reste toujours une fleche libre, la grille se vide }
  Tries := 0; Bumps := 0;
  For G := 0 To 199 Do
  Begin
    Lv := G Mod 4; Seed := 5000 + G * 11;
    Generate(Lv);
    While NAlive > 0 Do
    Begin
      Free := FindFree;
      If Free < 0 Then
      Begin
        Bad('grille ' + IStr(G) + ' : plus aucune fleche libre avec ' + IStr(NAlive) + ' fleches');
        Break;
      End;
      A := Rnd(NAr);
      If ArAlive[A] = 0 Then Continue;
      Inc(Tries);
      If Blocked(A) >= 0 Then Inc(Bumps) Else RemoveArrow(A);
    End;
  End;
  Verdict(3, '200 grilles videes au hasard (' + IStr(Tries) + ' essais, ' + IStr(Bumps) + ' fleches bloquees)');
  { TEST4 : partie : collision et vies, sortie animee, defaite }
  Level := 0; Seed := 77; GameSeed := 4242; NewGrid(True);
  Ar := -1;
  For A := 0 To NAr - 1 Do
    If (Ar < 0) And (Blocked(A) >= 0) Then Ar := A;
  If Ar < 0 Then Bad('aucune fleche bloquee au depart')
  Else
  Begin
    N := NAlive;
    ShootArrow(Ar); Settle;
    If (Lives <> 2) Or (ArAlive[Ar] = 0) Or (NAlive <> N) Or (State <> S_PLAY) Then Bad('collision : vies ' + IStr(Lives));
    ShootArrow(Ar); Settle; ShootArrow(Ar); Settle;
    If (Lives <> 0) Or (State <> S_LOST) Then Bad('defaite apres trois collisions');
  End;
  NewGrid(True);
  A := FindFree; N := NAlive;
  ShootArrow(A);
  K := 0;
  While (State = S_MOVE) And (K < 500) Do
  Begin
    StepMove; Inc(K);
  End;
  If (ArAlive[A] <> 0) Or (NAlive <> N - 1) Or (Lives <> 3) Or (State <> S_PLAY) Then Bad('sortie d''une fleche libre');
  Verdict(4, 'collision (une vie de moins, la fleche revient), trois erreurs : defaite, sortie en ' + IStr(K) + ' pas');
  { TEST5 : la demonstration vide 40 grilles sans erreur }
  AutoAll := 1; Moves := 0; N := 0;
  For G := 0 To 39 Do
  Begin
    Level := G Mod 4; Seed := 900 + G;
    NewGrid(False);
    K := 0;
    While (State <> S_WON) And (State <> S_LOST) And (K < 20000) Do
    Begin
      GameTick; Inc(K);
    End;
    If State = S_WON Then Inc(N) Else Bad('grille de demonstration ' + IStr(G) + ' non videe');
    If Mistakes <> 0 Then Bad('erreurs en demonstration');
    Moves := Moves + K;
  End;
  AutoAll := 0;
  Verdict(5, IStr(N) + '/40 grilles videes par la demonstration en ' + IStr(Moves) + ' pas');
  Log('ARRAYP /TEST : ' + IStr(TOk) + '/5 essais reussis');
  Log('ARRAYP /TEST : fin');
End;

{ ==================================================================== }
{ Mesure (/BENCH) : sans fenetre ni son, resultats sur COM1             }
{ ==================================================================== }

{ Trois tours ; dans chaque tour : fabrication de 40 grilles de chaque
  niveau (Generate) ; une demonstration de 6 000 pas avec l'image de
  chaque pas qui change (comme Frame1 : RenderAll, puis la comparaison
  avec l'image precedente de BlitChanged) ; l'image seule d'une grille
  Cauchemar (RenderAll, 300 fois) ; la simulation seule (demonstration
  de 40 000 pas sans image). Les empreintes (hachage des tampons, une
  image sur 32) doivent etre les memes d'une version du programme a
  l'autre ; le temps du hachage est retire des mesures. }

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
  Log('ARRAYP /BENCH : tour ' + IStr(Tour) + ' : ' + S + ' ' + IStr(T) + ' ms, empreinte ' + IStr(BenchH));
End;

Procedure BenchStart(Sd, Lv : LongInt);
Var K : LongInt;
Begin
  Seed := Sd; Level := Lv; AutoAll := 1; ShowGrid := 0; Tick := 0;
  For K := 0 To 3 Do BestT[K] := 0;
  NewGrid(False);
End;

Procedure RunBench;
Var Tour, K, N, T, Tot, X1, R1, X2, R2, Nb, Lv, Na : LongInt;
Begin
  Log('ARRAYP /BENCH : debut');
  LoadFont;
  InitPal;
  For Tour := 1 To 3 Do
  Begin
    Tot := 0;
    { fabrication des grilles }
    BenchH := 0; BenchHT := 0; Na := 0;
    T := KTicks;
    For Lv := 0 To 3 Do
    Begin
      Seed := 1000 + Lv;
      For K := 1 To 40 Do
      Begin
        Generate(Lv);
        Na := Na + NAr;
        BenchH := (BenchH * 31 + NAr) * 31 + NPath;
        BenchH := BenchH * 31 + Coverage;
      End;
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@Owner), SizeOf(Owner));
    BenchBuf(LongInt(@PathC), NPath * 4);
    BenchLog(Tour, 'fabrication de 160 grilles (' + IStr(Na) + ' fleches)', T); Tot := Tot + T;
    { demonstration avec l'image }
    BenchStart(777, 0);
    FillChar(Prv, SizeOf(Prv), 0);
    Nb := 0;
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 6000 Do
    Begin
      Inc(Tick);
      GameTick;
      If Dirty <> 0 Then
      Begin
        RenderAll;
        If ChangedRect(X1, R1, X2, R2) Then Nb := Nb + (X2 - X1 + 1) * (R2 - R1 + 1);
        Dirty := 0;
      End;
      If N Mod 32 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchH := (BenchH * 31 + Nb) * 31 + Level;
    BenchLog(Tour, 'demonstration de 6000 pas avec image (niveau ' + IStr(Level) + ', ' + IStr(NAlive) + ' fleches)',
             T); Tot := Tot + T;
    { image seule d'une grille Cauchemar }
    BenchStart(31337, 3);
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 300 Do
    Begin
      Hover := N Mod NAr; HintAr := (N * 7) Mod NAr; HintT := N Mod 20; ShowGrid := (N Shr 3) And 1;
      RenderAll;
      If N Mod 8 = 0 Then BenchBuf(LongInt(@Fb), SizeOf(Fb));
    End;
    T := KTicks - T - BenchHT;
    BenchLog(Tour, 'image Cauchemar (x300)', T); Tot := Tot + T;
    ShowGrid := 0;
    { simulation seule }
    BenchStart(4242, 1);
    BenchH := 0; BenchHT := 0;
    T := KTicks;
    For N := 1 To 40000 Do
    Begin
      Inc(Tick);
      GameTick;
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@Owner), SizeOf(Owner));
    BenchH := ((BenchH * 31 + Level) * 31 + NAlive) * 31 + Mistakes;
    BenchLog(Tour, 'simulation seule 40000 pas (niveau ' + IStr(Level) + ', ' + IStr(NAlive) + ' fleches)', T);
    Tot := Tot + T;
    Log('ARRAYP /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms');
  End;
  Log('ARRAYP /BENCH : fin');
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
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle grille' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer la grille' + Chr(9) + 'R');
  MItem(MIS_TEXT, 0, CM_HINT, '~Indice' + Chr(9) + 'H');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Niveau');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_LV0, '~Facile (7 x 9)');
  MItem(MIS_TEXT, 0, CM_LV1, '~Moyen (10 x 12)');
  MItem(MIS_TEXT, 0, CM_LV2, '~Difficile (14 x 17)');
  MItem(MIS_TEXT, 0, CM_LV3, '~Cauchemar (22 x 27)');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_GRID, 'Afficher la ~grille' + Chr(9) + 'G');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos du Casse-t' + Chr(136) + 'te de fl' + Chr(138) + 'ches');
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
  Msg := ''; LastMsg := '-'; Tick := 0; Client := 0; Frame := 0; Level := 1; ShowGrid := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; AutoAll := 0; Dirty := 1;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; MdmFn := 0; FontH := 0;
  For K := 0 To 3 Do BestT[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/NIVEAU:') Then
    Begin
      Val(Copy(S, 9, 20), Level, E);
      Level := MaxI(0, MinI(3, Level - 1));
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 2 Then
  Begin
    SoundOn := 0;
    RunBench;
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('ARRAYP'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('ARRAYP'), Z2('Casse-t' + Chr(136) + 'te de fl' +
                              Chr(138) + 'ches'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  NewGrid(False);
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
