{ Presentation Manager : une fenetre OS/2 native (WinCreateStdWindow)

  Exemple 46 de Pascal Developer (C:\PASCAL).

  Un programme PM n'utilise pas WriteLn : il cree une fenetre et
  repond aux messages que PM lui envoie. Les etapes :
    WinInitialize et WinCreateMsgQueue : connexion a PM ;
    WinRegisterClass : la classe de la fenetre et sa procedure ;
    WinCreateStdWindow : le cadre (titre, menu systeme, bordure...) et
      la zone client ;
    la boucle WinGetMsg / WinDispatchMsg distribue les messages a la
      procedure de fenetre jusqu'a WM_QUIT.
  La procedure (ClientProc) dessine sur WM_PAINT et termine sur
  WM_CLOSE ; les autres messages vont a WinDefWindowProc. Les fonctions
  de PMWIN.DLL se declarent External ; leurs parametres sont des
  LongInt et les chaines se passent terminees par un zero.
  Destination : OS/2 Presentation Manager (menu Compiler). }

Program FenetrePM;

Const
  WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  DT_CENTER = $100; DT_VCENTER = $400; DT_TOP = 0; DT_BOTTOM = $800;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq, Frame, Client, Fl, Dummy, Clics : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Txt, Txt2 : Array[0..255] Of Char;

{ chaine Pascal -> chaine terminee par un zero (pour PM) }
Function Z(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt[K - 1] := S[K];
  Txt[Length(S)] := #0;
  Z := LongInt(@Txt);
End;

{ meme chose dans un second tampon (deux chaines dans un meme appel) }
Function Z2(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt2[K - 1] := S[K];
  Txt2[Length(S)] := #0;
  Z2 := LongInt(@Txt2);
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc, R2 : Array[0..3] Of LongInt; S : String;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));   { gauche, bas, droite, haut }
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Dummy := WinDrawText(Hps, -1, Z('Bonjour de Presentation Manager !'), LongInt(@Rc),
                             CLR_DARKBLUE, CLR_WHITE, DT_CENTER Or DT_VCENTER);
        R2[0] := Rc[0]; R2[1] := Rc[1] + 8; R2[2] := Rc[2]; R2[3] := Rc[3] - 8;
        Str(Clics, S);
        Dummy := WinDrawText(Hps, -1, Z('Clics de souris : ' + S), LongInt(@R2),
                             CLR_RED, CLR_WHITE, DT_CENTER Or DT_BOTTOM);
        Dummy := WinDrawText(Hps, -1, Z('Cliquez dans la fen'#136'tre ; Alt+F4 la ferme.'), LongInt(@R2),
                             CLR_BLACK, CLR_WHITE, DT_CENTER Or DT_TOP);
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN :
      Begin
        Inc(Clics);
        Dummy := WinInvalidateRect(H, 0, 0);       { redessiner (WM_PAINT) }
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Begin
  Clics := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('FENETREPM'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FENETREPM'), Z2('Fen'#136'tre PM (exemple 46)'), 0, 0, 0, LongInt(@Client));
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 100, 120, 440, 220, SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ACTIVATE);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
End.
