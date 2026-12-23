{ Presentation Manager : dessiner avec GPI (lignes, boites, cercles)

  Exemple 47 de Pascal Developer (C:\PASCAL).

  Sur WM_PAINT, WinBeginPaint donne un espace de presentation (HPS) ou
  l'on dessine avec les fonctions Gpi de PMGPI.DLL : GpiSetColor
  choisit la couleur, GpiMove place la position courante, GpiLine trace
  jusqu'a un point, GpiBox trace un rectangle (DRO_OUTLINE, DRO_FILL),
  GpiFullArc un cercle autour de la position courante (rayon en
  virgule fixe : R * 65536), GpiCharStringAt ecrit du texte. Un point
  (POINTL) est un couple de LongInt ; en PM, l'origine (0, 0) est en
  BAS a gauche. Chaque clic ajoute un cercle a l'endroit clique ; le
  bouton 2 efface. }

Program DessinPM;

Const
  WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON2DOWN = $0074;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKGREEN = 12;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  MAXPTS = 50;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiFullArc(Hps, Fl, Mult : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Type
  TPoint = Record
    X, Y : LongInt;
  End;

Var
  Hab, Hmq, Frame, Client, Fl, Dummy, NbPts : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Txt, Txt2 : Array[0..255] Of Char;
  Pts : Array[1..MAXPTS] Of TPoint;

Function Z(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt[K - 1] := S[K];
  Txt[Length(S)] := #0;
  Z := LongInt(@Txt);
End;

Function Z2(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt2[K - 1] := S[K];
  Txt2[Length(S)] := #0;
  Z2 := LongInt(@Txt2);
End;

Procedure Va(Hps, X, Y : LongInt);
Var P : TPoint;
Begin
  P.X := X; P.Y := Y;
  Dummy := GpiMove(Hps, LongInt(@P));
End;

Procedure Trait(Hps, X, Y : LongInt);
Var P : TPoint;
Begin
  P.X := X; P.Y := Y;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Boite(Hps, X1, Y1, X2, Y2, Couleur, Mode : LongInt);
Var P : TPoint;
Begin
  Dummy := GpiSetColor(Hps, Couleur);
  Va(Hps, X1, Y1);
  P.X := X2; P.Y := Y2;
  Dummy := GpiBox(Hps, Mode, LongInt(@P), 0, 0);
End;

Procedure Cercle(Hps, X, Y, R, Couleur, Mode : LongInt);
Begin
  Dummy := GpiSetColor(Hps, Couleur);
  Va(Hps, X, Y);
  Dummy := GpiFullArc(Hps, Mode, R * 65536);
End;

Procedure Texte(Hps, X, Y, Couleur : LongInt; S : String);
Var P : TPoint;
Begin
  Dummy := GpiSetColor(Hps, Couleur);
  P.X := X; P.Y := Y;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), Length(S), Z(S));
End;

Procedure Dessiner(Hps : LongInt);
Var Rc : Array[0..3] Of LongInt; I, W, H : LongInt;
Begin
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  W := Rc[2]; H := Rc[3];
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
  { une maison }
  Boite(Hps, 40, 30, 200, 150, CLR_YELLOW, DRO_FILL);
  Boite(Hps, 40, 30, 200, 150, CLR_BLACK, DRO_OUTLINE);
  Boite(Hps, 100, 30, 140, 100, CLR_DARKGREEN, DRO_FILL);
  Boite(Hps, 60, 100, 85, 125, CLR_CYAN, DRO_FILL);
  Boite(Hps, 155, 100, 180, 125, CLR_CYAN, DRO_FILL);
  Dummy := GpiSetColor(Hps, CLR_RED);
  Va(Hps, 30, 150); Trait(Hps, 120, 215); Trait(Hps, 210, 150); Trait(Hps, 30, 150);
  { un soleil : cercle plein et rayons }
  Cercle(Hps, W - 70, H - 70, 30, CLR_YELLOW, DRO_FILL);
  Dummy := GpiSetColor(Hps, CLR_RED);
  For I := 0 To 11 Do
  Begin
    Va(Hps, W - 70 + Round(36 * Cos(I * Pi / 6)), H - 70 + Round(36 * Sin(I * Pi / 6)));
    Trait(Hps, W - 70 + Round(50 * Cos(I * Pi / 6)), H - 70 + Round(50 * Sin(I * Pi / 6)));
  End;
  { le sol }
  Dummy := GpiSetColor(Hps, CLR_DARKGREEN);
  Va(Hps, 0, 30); Trait(Hps, W, 30);
  { les cercles cliques, relies par des traits }
  For I := 1 To NbPts Do
  Begin
    Cercle(Hps, Pts[I].X, Pts[I].Y, 12, 1 + I Mod 6, DRO_FILL);
    If I > 1 Then
    Begin
      Dummy := GpiSetColor(Hps, CLR_DARKBLUE);
      Va(Hps, Pts[I - 1].X, Pts[I - 1].Y);
      Trait(Hps, Pts[I].X, Pts[I].Y);
    End;
  End;
  Texte(Hps, 8, 10, CLR_DARKGRAY, 'Clic : un cercle ; bouton 2 : tout effacer');
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dessiner(Hps);
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN :
      Begin
        { Mp1 : X dans le mot bas, Y dans le mot haut }
        If NbPts < MAXPTS Then
        Begin
          Inc(NbPts);
          Pts[NbPts].X := Mp1 And $FFFF;
          Pts[NbPts].Y := (Mp1 Shr 16) And $FFFF;
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON2DOWN :
      Begin
        NbPts := 0;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Begin
  NbPts := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('DESSINPM'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DESSINPM'), Z2('Dessin GPI (exemple 47)'), 0, 0, 0,
                              LongInt(@Client));
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 80, 60, 480, 340, SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ACTIVATE);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
End.
