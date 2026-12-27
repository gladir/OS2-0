{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: RCDEMO - programme de Presentation Manager dont le menu,
                les touches, la boite de dialogue et les chaines viennent
                des ressources de RCDEMO.RC (exemple de la commande RC).
}

{ Exemple de la commande RC d'OS2-Zero (C:\RC).

  Le programme ne contient ni menu, ni dialogue, ni texte : tout vient
  des ressources d'OS/2 compilees par RC a partir de RCDEMO.RC et liees
  au programme :
    OS2PC RCDEMO.PAS RCDEMO.EXE      (le programme)
    RC RCDEMO.RC RCDEMO.EXE          (compile RCDEMO.RES et le lie)
  - WinCreateStdWindow avec FCF_MENU et FCF_ACCELTABLE charge le MENU 1
    et l'ACCELTABLE 1 (F1, F3, Ctrl+B, Ctrl+R) ;
  - WinLoadString lit le titre et les textes de la STRINGTABLE ;
  - WinDlgBox affiche le DLGTEMPLATE 500 (A propos) ;
  - DosGetResource lit le RCDATA 1.
  Sans ressources (programme non lie), il affiche un message qui
  explique la commande RC a lancer. }

Program RcDemo;

{$R-,S-,I-}

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8;
  FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20; FCF_TASKLIST = $800;
  FCF_ACCELTABLE = $8000;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKBLUE = 9;
  DT_CENTER = $100; DT_VCENTER = $400; DT_TOP = 0; DT_BOTTOM = $800;
  MB_OK = 0; MB_INFORMATION = $30;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000;
  FID_MENU = $8005;
  { numeros de RCDEMO.H }
  ID_RCDEMO = 1;
  IDM_APROPOS = 101; IDM_QUITTER = 102; IDM_BLEU = 201; IDM_ROUGE = 202;
  IDM_AIDE = 300;
  IDD_APROPOS = 500;
  IDS_TITRE = 1; IDS_BONJOUR = 2; IDS_BLEU = 3; IDS_ROUGE = 4; IDS_AIDE = 17;
  RT_RCDATA = 9;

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
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinLoadString(Hab, Hmod, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinDlgBox(HPar, HOwn, Proc, Hmod, Id, PCreate : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCapt, Id, Style : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindow(H, Cmd : LongInt) : LongInt; External 'PMWIN';
Function DosGetResource(Hmod, Typ, Id, PPb : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, Fl, Dummy : LongInt;
  Rouge, AvecRes : Boolean;
  Qmsg : Array[0..7] Of LongInt;
  Txt, Txt2 : Array[0..255] Of Char;
  Titre, Bonjour, Couleur, Aide, Donnees : String;

{ chaine Pascal -> chaine terminee par un zero (pour PM) }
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

{ chaine de la STRINGTABLE (vide si absente) }
Function Chaine(Id : LongInt) : String;
Var
  Buf : Array[0..255] Of Char;
  N, K : LongInt;
  S : String;
Begin
  N := WinLoadString(Hab, 0, Id, 255, LongInt(@Buf));
  S := '';
  For K := 0 To N - 1 Do S := S + Buf[K];
  Chaine := S;
End;

{ RCDATA 1 : 1, 2, 3, 0x12345678L, "RCDATA" (mots de 16 bits, un
  DWORD avec L, chaine terminee par un zero) }
Type
  TOctets = Array[0..255] Of Byte;
  POctets = ^TOctets;

Function LireRCData : String;
Const Hex : String[16] = '0123456789ABCDEF';
Var
  P, V : LongInt;
  Pb : POctets;
  S, T : String;
  K : Integer;
Begin
  LireRCData := '';
  P := 0;
  If (DosGetResource(0, RT_RCDATA, ID_RCDEMO, LongInt(@P)) <> 0) Or (P = 0) Then Exit;
  Pb := POctets(P);
  S := 'RCDATA 1 :';
  For K := 0 To 2 Do
  Begin
    Str(Pb^[K * 2] + Pb^[K * 2 + 1] * 256, T);
    S := S + ' ' + T;
  End;
  V := Pb^[6] Or (LongInt(Pb^[7]) Shl 8) Or (LongInt(Pb^[8]) Shl 16) Or (LongInt(Pb^[9]) Shl 24);
  T := '';
  For K := 7 DownTo 0 Do T := T + Hex[((V Shr (K * 4)) And 15) + 1];
  S := S + ' ' + T + 'h "';
  K := 10;
  While (K < 255) And (Pb^[K] <> 0) Do
  Begin
    S := S + Chr(Pb^[K]);
    Inc(K);
  End;
  LireRCData := S + '"';
End;

Procedure Cocher;
Var Menu : LongInt;
Begin
  Menu := WinWindowFromID(Frame, FID_MENU);
  If Rouge Then
  Begin
    Dummy := WinSendMsg(Menu, MM_SETITEMATTR, IDM_BLEU Or $10000, MIA_CHECKED);
    Dummy := WinSendMsg(Menu, MM_SETITEMATTR, IDM_ROUGE Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
  End
  Else
  Begin
    Dummy := WinSendMsg(Menu, MM_SETITEMATTR, IDM_ROUGE Or $10000, MIA_CHECKED);
    Dummy := WinSendMsg(Menu, MM_SETITEMATTR, IDM_BLEU Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
  End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, C : LongInt; Rc, R2 : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        If Rouge Then C := CLR_RED Else C := CLR_BLUE;
        If AvecRes Then
        Begin
          Dummy := WinDrawText(Hps, -1, Z(Bonjour), LongInt(@Rc), C, CLR_WHITE,
                               DT_CENTER Or DT_VCENTER);
          R2[0] := Rc[0]; R2[1] := Rc[1] + 8; R2[2] := Rc[2]; R2[3] := Rc[3] - 8;
          Dummy := WinDrawText(Hps, -1, Z(Aide), LongInt(@R2), CLR_BLACK, CLR_WHITE,
                               DT_CENTER Or DT_TOP);
          Dummy := WinDrawText(Hps, -1, Z(Couleur + ' - ' + Donnees), LongInt(@R2),
                               CLR_DARKBLUE, CLR_WHITE, DT_CENTER Or DT_BOTTOM);
        End
        Else
          Dummy := WinDrawText(Hps, -1, Z('Pas de ressources : lancer RC RCDEMO.RC RCDEMO.EXE'),
                               LongInt(@Rc), CLR_RED, CLR_WHITE, DT_CENTER Or DT_VCENTER);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        IDM_APROPOS : Dummy := WinDlgBox(HWND_DESKTOP, Frame, 0, 0, IDD_APROPOS, 0);
        IDM_QUITTER : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
        IDM_BLEU, IDM_ROUGE :
          Begin
            Rouge := (Mp1 And $FFFF) = IDM_ROUGE;
            If Rouge Then Couleur := Chaine(IDS_ROUGE) Else Couleur := Chaine(IDS_BLEU);
            Cocher;
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        IDM_AIDE : Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Aide), Z2(Titre), 0,
                                          MB_OK Or MB_INFORMATION);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Begin
  Rouge := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Titre := Chaine(IDS_TITRE);
  AvecRes := Titre <> '';
  If Not AvecRes Then Titre := 'RCDEMO (sans ressources)';
  Bonjour := Chaine(IDS_BONJOUR);
  Couleur := Chaine(IDS_BLEU);
  Aide := Chaine(IDS_AIDE);
  Donnees := LireRCData;
  Dummy := WinRegisterClass(Hab, Z('RCDEMO'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or
        FCF_TASKLIST;
  If AvecRes Then Fl := Fl Or FCF_MENU Or FCF_ACCELTABLE;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('RCDEMO'), Z2(Titre), 0, 0,
                              ID_RCDEMO, LongInt(@Client));
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 60, 100, 520, 240,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ACTIVATE);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
End.
