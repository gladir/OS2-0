{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TRACEFMT - afficher les evenements de tracage du systeme.
}

{ TRACEFMT [/F:fichier]

  Sous OS/2, TRACEFMT met en forme et affiche le contenu du tampon de
  tracage du systeme (TRACE= et TRACEBUF= de CONFIG.SYS, commande TRACE),
  du plus recent au plus ancien.

  Le noyau d'OS2-Zero garde les evenements dans un tampon circulaire
  (KrnTaskCtl 110 : etat ; 111 : evenement n, 0 = le plus recent) ; chaque
  enregistrement de 64 octets contient :
    +0 top (10 ms)  +4 numero  +8 code majeur  +9 code mineur
    +10 longueur du texte  +12 PID  +16 TID  +20 texte (44 octets)
  Codes majeurs : 1 PROC, 2 THREAD, 3 MODULE, 4 FILE, 5 SESSION, 6 EXCEPT,
  7 VDM, 8 MEM, 9 LOG.

  La fenetre (Presentation Manager, apparence de Warp 3) montre une ligne
  par evenement : temps depuis le demarrage, numero, PID, TID, type, code
  mineur et texte, dans la couleur du type. Le menu Tracage envoie les
  commandes TRACE ON / OFF / /S / /R / /C au noyau (KrnTaskCtl 109) ;
  Affichage -> Actualisation automatique relit le tampon chaque seconde.
  Fichier -> Enregistrer ecrit la liste dans C:\TRACEFMT.TXT.

  TRACEFMT /F:fichier ecrit la liste dans un fichier texte sans ouvrir de
  fenetre (pour les fichiers de commandes et les essais). }

Program TraceFmt;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TEv = Record
    Ticks, Seq : LongInt;
    Maj, Min, Len, Pad : Byte;
    Pid, Tid : LongInt;
    Txt : Array[0..43] Of Char;
  End;

Const
  CW = 632; CH = 420;
  RowY0 = 44; RowH = 16; NRows = 22;
  MaxEv = 4096;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_ICONINFO = $30; MB_ICONEXCLAMATION = $20; MB_MOVEABLE = $4000;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_UP = $16; VK_DOWN = $18;
  VK_F3 = $22; VK_F5 = $24;

  cmQuit = 100; cmRefresh = 101; cmSave = 102;
  cmOn = 110; cmOff = 111; cmSusp = 112; cmResume = 113; cmClear = 114;
  cmTop = 120; cmBottom = 121; cmAuto = 122;
  cmCodes = 130; cmAbout = 131;

  { couleurs RVB }
  rGris = $C0C0C0; rBlanc = $FFFFFF; rNoir = $000000; rOmbre = $808080; rSel = $000080;

  TrcNames : Array[1..9] Of String[7] = (
    'PROC', 'THREAD', 'MODULE', 'FILE', 'SESSION', 'EXCEPT', 'VDM', 'MEM', 'LOG');
  TrcDesc : Array[1..9] Of String[40] = (
    'd'#130'but et fin des processus',
    'cr'#130'ation et fin des fils',
    'DLL charg'#130'es et lib'#130'r'#130'es',
    'fichiers (partage, verrous, DELDIR)',
    'bascules de session',
    'exceptions (trappes du processeur)',
    'sessions DOS et leurs programmes',
    'allocations de m'#130'moire (4 Ko et plus)',
    'messages du journal du noyau');
  TrcCol : Array[0..9] Of LongInt = (
    $000000, $000080, $008080, $008000, $000000, $800080, $800000, $808000, $606060, $404040);

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
{$IFDEF OS2PC}
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ELSE}
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; Begin KTaskCtl := 0; End;
{$ENDIF}

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH, PaintH : LongInt;
  St : Array[0..15] Of LongInt;
  Ev : Array[0..MaxEv - 1] Of TEv;
  NEv, TopRow, Sel, LastTotal : LongInt;
  AutoOn : Boolean;
  ZBuf, ZBuf2, TxtBuf : Array[0..299] Of Byte;
  BigBuf : Array[0..2047] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;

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

{ texte long (boites de message) : morceaux ajoutes bout a bout }
Procedure BigAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BigLen < 2046 Then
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

{ ==================================================================== }
{ Lecture du tampon de tracage du noyau                                 }
{ ==================================================================== }

Procedure LoadEvents;
Var K, N : LongInt;
Begin
  For K := 0 To 15 Do St[K] := 0;
  Dummy := KTaskCtl(110, LongInt(@St), 0, 0);
  N := St[3];
  If N > MaxEv Then N := MaxEv;
  NEv := 0;
  For K := 0 To N - 1 Do
  Begin
    FillChar(Ev[NEv], SizeOf(TEv), 0);
    If KTaskCtl(111, K, LongInt(@Ev[NEv]), 0) > K Then Inc(NEv);
  End;
  LastTotal := St[4];
  If Sel >= NEv Then Sel := NEv - 1;
  If Sel < 0 Then Sel := 0;
  If TopRow > NEv - NRows Then TopRow := NEv - NRows;
  If TopRow < 0 Then TopRow := 0;
End;

Function TypeName(M : LongInt) : String;
Begin
  If (M >= 1) And (M <= 9) Then TypeName := TrcNames[M]
  Else TypeName := IStr(M);
End;

Function EvText(K : LongInt) : String;
Var S : String; J, L : LongInt;
Begin
  S := '';
  L := Ev[K].Len;
  If L > 44 Then L := 44;
  For J := 0 To L - 1 Do S := S + Ev[K].Txt[J];
  EvText := S;
End;

Function TimeStr(T : LongInt) : String;
Var S, C : String;
Begin
  S := IStr(T Div 100);
  C := IStr(T Mod 100);
  If Length(C) < 2 Then C := '0' + C;
  TimeStr := S + ',' + C;
End;

{ une ligne : temps, numero, PID, TID, type, mineur, texte (78 colonnes) }
Function EvLine(K : LongInt) : String;
Begin
  EvLine := LPad(TimeStr(Ev[K].Ticks), 8) + ' ' + LPad(IStr(Ev[K].Seq), 5) + ' ' +
            LPad(IStr(Ev[K].Pid), 3) + ' ' + LPad(IStr(Ev[K].Tid), 3) + ' ' +
            RPad(TypeName(Ev[K].Maj), 7) + ' ' + LPad(IStr(Ev[K].Min), 2) + ' ' + EvText(K);
End;

Function HeadLine : String;
Begin
  HeadLine := '   Temps   N'#248'   PID TID Type    Mi Texte';
End;

Function StateLine : String;
Var S : String;
Begin
  If St[0] = 0 Then S := 'Tra'#135'age arr'#136't'#130
  Else If St[14] <> 0 Then S := 'Tra'#135'age suspendu'
  Else S := 'Tra'#135'age actif';
  S := S + ' - ' + IStr(St[3]) + ' '#130'v'#130'nement(s) sur ' + IStr(St[2]) +
       ' (total ' + IStr(St[4]) + '), TRACEBUF=' + IStr(St[5]);
  If St[1] <> 0 Then S := S + ', PID ' + IStr(St[1]);
  StateLine := S;
End;

Function CodesLine : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To 9 Do
    If (St[6] And (1 Shl K)) <> 0 Then
    Begin
      If S <> '' Then S := S + ',';
      S := S + TrcNames[K];
    End;
  If S = '' Then S := 'aucun';
  CodesLine := 'Codes : ' + S;
End;

{ ecrire la liste dans un fichier texte ; rend le code d'erreur }
Function SaveTo(Name : String) : LongInt;
Var F : Text; K, E : LongInt;
Begin
  Assign(F, Name);
  Rewrite(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    SaveTo := E;
    Exit;
  End;
  WriteLn(F, 'TRACEFMT - OS2-Zero');
  WriteLn(F, StateLine);
  WriteLn(F, CodesLine);
  WriteLn(F);
  WriteLn(F, HeadLine);
  For K := 0 To NEv - 1 Do WriteLn(F, EvLine(K));
  Close(F);
  SaveTo := IOResult;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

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

Procedure Txt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  If Length(S) > 78 Then S := Copy(S, 1, 78);
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

{ cadre en creux de la liste }
Procedure Sunken(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  Bar(Hps, X1, Y1, X2, Y1 + 1, rOmbre);
  Bar(Hps, X1, Y1, X1 + 1, Y2, rOmbre);
  Bar(Hps, X1, Y2 - 1, X2, Y2, rBlanc);
  Bar(Hps, X2 - 1, Y1, X2, Y2, rBlanc);
End;

Procedure Paint(H : LongInt);
Var Hps, K, R, Y, C : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { etat en haut }
  Bar(Hps, 0, 0, CW, 42, rGris);
  Txt(Hps, 4, 2, StateLine, rNoir);
  Txt(Hps, 4, 20, CodesLine, rNoir);
  { liste }
  Bar(Hps, 0, 42, CW, RowY0 + NRows * RowH + 4, rBlanc);
  Sunken(Hps, 0, 42, CW, RowY0 + NRows * RowH + 4);
  { en-tete des colonnes }
  Bar(Hps, 2, 44, CW - 2, 44 + RowH, rGris);
  Txt(Hps, 4, 44, HeadLine, rNoir);
  For R := 1 To NRows - 1 Do
  Begin
    K := TopRow + R - 1;
    Y := RowY0 + R * RowH;
    If K >= NEv Then Break;
    If K = Sel Then
    Begin
      Bar(Hps, 2, Y, CW - 2, Y + RowH, rSel);
      C := rBlanc;
    End
    Else If Ev[K].Maj <= 9 Then C := TrcCol[Ev[K].Maj]
    Else C := rNoir;
    Txt(Hps, 4, Y, EvLine(K), C);
  End;
  If NEv = 0 Then
  Begin
    If St[0] = 0 Then Txt(Hps, 12, RowY0 + 2 * RowH, 'Aucun '#130'v'#130'nement : le tra'#135'age est arr'#136't'#130' (menu Tra'#135'age -> Activer).', rOmbre)
    Else Txt(Hps, 12, RowY0 + 2 * RowH, 'Aucun '#130'v'#130'nement dans le tampon.', rOmbre);
  End;
  { ligne d'etat en bas }
  Y := RowY0 + NRows * RowH + 4;
  Bar(Hps, 0, Y, CW, CH, rGris);
  If NEv > 0 Then
    Txt(Hps, 4, Y + 1, #130'v'#130'nement ' + IStr(Sel + 1) + ' de ' + IStr(NEv) +
        ' (du plus r'#130'cent au plus ancien)', rNoir);
  If AutoOn Then Txt(Hps, CW - 8 * 23, Y + 1, 'Actualisation auto.', rNoir);
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure Refresh;
Begin
  LoadEvents;
  Redraw;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z('TRACEFMT'), 0, MB_OK Or Ico Or MB_MOVEABLE);
End;

Procedure TraceDo(S : String);
Var R : LongInt;
Begin
  R := KTaskCtl(109, Z2(S), 0, 0);
  If R <> 0 Then MsgBox('SYS0087: La commande TRACE ' + S + ' a '#130'chou'#130'.', '', '', MB_ICONEXCLAMATION);
  Sel := 0; TopRow := 0;
  Refresh;
End;

Procedure ShowCodes;
Var K : LongInt;
Begin
  BigLen := 0;
  BigAdd('Codes majeurs du tra'#135'age d''OS2-Zero :'#10#10);
  For K := 1 To 9 Do
  Begin
    If (St[6] And (1 Shl K)) <> 0 Then BigAdd('* ') Else BigAdd('   ');
    BigAdd(IStr(K) + ' ' + RPad(TrcNames[K], 8) + TrcDesc[K] + #10);
  End;
  BigAdd(#10'* = code activ'#130'. Commande : TRACE ON|OFF [codes] [/P:pid] [/S] [/R] [/C]');
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z('Codes de tra'#135'age'), 0,
                         MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Procedure About;
Begin
  MsgBox('TRACEFMT - OS2-Zero'#10#10'Mise en forme du tampon de tra'#135'age du syst'#138'me',
         ' (TRACE=, TRACEBUF= de CONFIG.SYS et commande TRACE), du plus r'#130'cent au plus ancien.'#10#10,
         'Sylvain Maltais - www.gladir.com/os2-0', MB_ICONINFO);
End;

Procedure SetSel(N : LongInt);
Begin
  If N > NEv - 1 Then N := NEv - 1;
  If N < 0 Then N := 0;
  Sel := N;
  If Sel < TopRow Then TopRow := Sel;
  If Sel > TopRow + NRows - 2 Then TopRow := Sel - (NRows - 2);
  Redraw;
End;

Procedure SetAuto(On : Boolean);
Begin
  AutoOn := On;
  If On Then Dummy := WinStartTimer(Hab, MainCl, 1, 1000)
  Else Dummy := WinStopTimer(Hab, MainCl, 1);
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmAuto Or $10000, MIA_CHECKED Or (Ord(On) * MIA_CHECKED) Shl 16);
  Redraw;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk, Y, E : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER :
      Begin
        Dummy := KTaskCtl(110, LongInt(@St), 0, 0);
        If St[4] <> LastTotal Then Refresh;
      End;
    WM_BUTTON1DOWN :
      Begin
        Y := CH - 1 - ((Mp1 Shr 16) And $FFFF);
        If (Y >= RowY0 + RowH) And (Y < RowY0 + NRows * RowH) Then
          SetSel(TopRow + (Y - RowY0) Div RowH - 1);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        Case Id Of
          cmRefresh : Refresh;
          cmSave :
            Begin
              E := SaveTo('C:\TRACEFMT.TXT');
              If E = 0 Then MsgBox(IStr(NEv) + ' '#130'v'#130'nement(s) enregistr'#130'(s) dans C:\TRACEFMT.TXT.', '', '', MB_ICONINFO)
              Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\TRACEFMT.TXT.', '', '', MB_ICONEXCLAMATION);
            End;
          cmOn : TraceDo('ON');
          cmOff : TraceDo('OFF');
          cmSusp : TraceDo('/S');
          cmResume : TraceDo('/R');
          cmClear : TraceDo('/C');
          cmTop : SetSel(0);
          cmBottom : SetSel(NEv - 1);
          cmAuto : SetAuto(Not AutoOn);
          cmCodes : ShowCodes;
          cmAbout : About;
          cmQuit : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_PAGEUP) Or (Vk = VK_PAGEDOWN) Or (Vk = VK_HOME) Or (Vk = VK_END) Or
            (Vk = VK_UP) Or (Vk = VK_DOWN) Or (Vk = VK_F3) Or (Vk = VK_F5)) Then
        Begin
          Case Vk Of
            VK_UP : SetSel(Sel - 1);
            VK_DOWN : SetSel(Sel + 1);
            VK_PAGEUP : SetSel(Sel - (NRows - 1));
            VK_PAGEDOWN : SetSel(Sel + (NRows - 1));
            VK_HOME : SetSel(0);
            VK_END : SetSel(NEv - 1);
            VK_F5 : Refresh;
            VK_F3 : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          End;
          MainProc := 1;
        End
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
  MAdd(cmRefresh, '~Actualiser'#9'F5');
  MAdd(cmSave, '~Enregistrer dans C:\TRACEFMT.TXT');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Tra'#135'age');
  MAdd(cmOn, '~Activer (TRACE ON)');
  MAdd(cmOff, '~D'#130'sactiver (TRACE OFF)');
  MAdd(0, '');
  MAdd(cmSusp, '~Suspendre (/S)');
  MAdd(cmResume, '~Reprendre (/R)');
  MAdd(0, '');
  MAdd(cmClear, '~Vider le tampon (/C)');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmTop, '~Plus r'#130'cent'#9'D'#130'but');
  MAdd(cmBottom, 'Plus ~ancien'#9'Fin');
  MAdd(0, '');
  MAdd(cmAuto, 'Actualisation a~utomatique');
  MSubEnd;
  MSubBegin(303, 'A~ide');
  MAdd(cmCodes, '~Codes de tra'#135'age...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de TRACEFMT...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, OutF : String;

Begin
  OutF := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('TRACEFMT : Cette commande permet d''afficher les '#130'v'#130'nements de tra'#135'age du syst'#138'me.');
      WriteLn;
      WriteLn('Syntaxe : TRACEFMT [/F:fichier]');
      WriteLn;
      WriteLn('  /F:fichier  '#130'crire la liste dans un fichier texte (sans fen'#136'tre)');
      Halt(0);
    End;
    If (Length(S) > 3) And ((Copy(S, 1, 3) = '/F:') Or (Copy(S, 1, 3) = '/f:')) Then OutF := Copy(S, 4, 255);
  End;
  Sel := 0; TopRow := 0; AutoOn := False;
  LoadEvents;
  If OutF <> '' Then
  Begin
    E := SaveTo(OutF);
    If E <> 0 Then
    Begin
      WriteLn('SYS', E, ': Impossible d'''#130'crire ', OutF, '.');
      Halt(E);
    End;
    WriteLn(NEv, ' '#130'v'#130'nement(s) '#130'crit(s) dans ', OutF, '.');
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('TraceFmtMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MainCl := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TraceFmtMain'), Z2('TRACEFMT - Tampon de tra'#135'age'),
                               0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
  BuildMenu;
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
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If AutoOn Then Dummy := WinStopTimer(Hab, MainCl, 1);
  Dummy := WinDestroyWindow(MainFr);
End.
