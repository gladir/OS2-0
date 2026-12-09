{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GAMESTAT - Statistiques de jeu : pointages, parties,
                temps de jeu et trophees (or, argent, bronze) du joueur
                courant, gardes par GAMERS.DLL, avec graphiques et
                comparaisons, pour le Presentation Manager d'OS2-Zero.
}

Program GAMESTAT;

{$R-,S-,I-}

{ Compilation : OS2PC GAMESTAT.PAS   (produit GAMESTAT.EXE)

  GAMERS.DLL est le point central des statistiques de jeu du systeme :
  les jeux y inscrivent le debut et la fin de chaque partie (pointage,
  resultat, duree) et les trophees gagnes ; le bureau y compte les
  lancements des jeux du dossier Jeux. GAMESTAT est l'application qui
  montre tout cela en detail. On l'ouvre par la banderole des trophees du
  dossier Jeux (premier bouton de la souris, ou menu contextuel
  « Statistiques detaillees... »), par le menu Partie de certains jeux,
  ou depuis la ligne de commande.

  La fenetre est un carnet a quatre onglets (comme les carnets d'OS/2) :
  - Vue d'ensemble : le joueur, ses medailles d'or, d'argent et de
    bronze, le resume (jeux, lancements, parties jouees, gagnees,
    perdues, abandonnees, taux de victoire, temps de jeu, points,
    meilleur pointage, derniere partie), un graphique en pointes de tarte
    des resultats et un histogramme des parties par jeu ;
  - Par jeu : la liste des jeux (fleches, souris) et la fiche du jeu
    choisi (compteurs, pointages meilleur / moyen / dernier, dates,
    duree moyenne, resultats en barre empilee, part du temps de jeu) ;
  - Trophees : tous les trophees, du plus recent au plus ancien (jeu,
    date, heure, pointage, motif), avec defilement ;
  - Comparaisons : les jeux compares selon un critere (temps de jeu,
    parties jouees, taux de victoire, trophees empiles or / argent /
    bronze) et les joueurs du systeme compares entre eux.

  Menus d'OS/2 : Fichier (Exporter les statistiques..., Importer les
  statistiques..., Remettre a zero, Quitter), Joueur (Changer de
  joueur..., Nouveau joueur..., Renommer le joueur..., Supprimer le
  joueur...), Affichage (les quatre pages, le critere de comparaison,
  Actualiser), Aide. Les boites de saisie sont faites de controles de PM
  (zone de saisie, liste, case a cocher, boutons).

  L'exportation ecrit un fichier texte lisible (format decrit dans
  DLL/GAMERS.PAS) ; l'importation l'ajoute au joueur courant (fusion) ou
  remplace ses statistiques. Le dessin est fait dans une image en memoire
  (palette de 256 couleurs, police 8 x 16 du systeme) recopiee par
  GpiDrawBits. Une minuterie relit GAMERS.DLL quand son compteur de
  modifications change : une partie qui se termine pendant que la
  fenetre est ouverte apparait aussitot.

  Parametres : /IMPORT (ouvre la boite d'importation), /EXPORT,
  /PAGE:n (page de depart, 1 a 4), /TEST (essais sans fenetre, resultats
  sur le port serie COM1 : joueur d'essai, parties, trophees, calculs,
  exportation, importation, dessin des quatre pages). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A; WM_USER = $1000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;

  CM_EXPORT = 101; CM_IMPORT = 102; CM_RESET = 103; CM_QUIT = 104;
  CM_PLCHANGE = 201; CM_PLNEW = 202; CM_PLRENAME = 203; CM_PLDELETE = 204;
  CM_PAGE0 = 301; CM_CRIT0 = 311; CM_REFRESH = 321;
  CM_HELP = 401; CM_ABOUT = 402;

  { image : toute la zone client sauf la barre d'etat }
  BW = 624; BH = 398; CWant = 624; CHWant = 420;
  NPage = 4;
  MaxG = 160; MaxT = 320; MaxP = 8;

  { couleurs de la palette }
  P_FACE = 1; P_WHITE = 2; P_SHADOW = 3; P_BLACK = 4; P_NAVY = 5; P_DKGRAY = 7; P_LTGRAY = 8;
  P_GOLD = 10; P_SILVER = 13; P_BRONZE = 16; P_RIB1 = 19; P_RIB2 = 20;
  P_WON = 21; P_LOST = 22; P_ABAN = 23; P_BAR = 24; P_BAR2 = 25; P_TEAL = 27; P_DIM = 28;
  P_GRID = 29; P_PALE = 30; P_GREEN = 31; P_ORANGE = 32; P_PURPLE = 33;

  PageName : Array[0..NPage - 1] Of String[20] = ('Vue d''ensemble', 'Par jeu', 'Troph'#130'es', 'Comparaisons');
  CritName : Array[0..3] Of String[16] = ('Temps de jeu', 'Parties', 'Victoires (%)', 'Troph'#130'es');

Type
  PByte = ^Byte;
  TArr3 = Array[0..2] Of LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Info : Array[0..127] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  { GAMERS.DLL }
  GmMod : LongInt;
  FnSerial, FnPlayer, FnSetPlayer, FnPlayerName, FnRename, FnDelete, FnGameCount, FnGameInfo,
  FnGameCountOf, FnGameInfoOf, FnTrCount, FnTrInfo, FnTrOf, FnExport, FnImport, FnReset, FnDataPath : LongInt;
  { donnees lues }
  Serial, CurP, NPl, NG, NT : LongInt;
  PlName : Array[0..MaxP - 1] Of String[31];
  PlOn, PlGold, PlSil, PlBro, PlGames, PlPlayed, PlWon, PlSecs : Array[0..MaxP - 1] Of LongInt;
  GName : Array[0..MaxG - 1] Of String[47];
  GLaunch, GPlayed, GWon, GLost, GBest, GLast, GTotal, GSecs, GGold, GSil, GBro, GFirst, GLastD, GLastT,
  GBestD : Array[0..MaxG - 1] Of LongInt;
  GOrd : Array[0..MaxG - 1] Of LongInt;
  TGame : Array[0..MaxT - 1] Of String[47];
  TReason : Array[0..MaxT - 1] Of String[63];
  TMedal, TDate, TTime, TScore : Array[0..MaxT - 1] Of LongInt;
  PlayerNm, DataFile : String;
  { totaux du joueur courant }
  TotLaunch, TotPlayed, TotWon, TotLost, TotSecs, TotPoints, TotGold, TotSil, TotBro : LongInt;
  { affichage }
  Page, Crit, Sel, Top, TrTop, Modal, TestMode, StartCmd : LongInt;
  StatusMsg : String;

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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Outils                                                                }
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

Function GetZ(A, Max : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While Length(S) < Max Do
  Begin
    C := RdB(A + Length(S));
    If C = 0 Then Break;
    S := S + Chr(C);
  End;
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec espaces entre les milliers : 12 500 }
Function NStr(V : LongInt) : String;
Var S, R : String; N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V); R := '';
  N := 0;
  While Length(S) > 0 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[Length(S)] + R;
    Delete(S, Length(S), 1);
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  NStr := R;
End;

Function Two(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  If Length(S) < 2 Then S := '0' + S;
  Two := S;
End;

{ AAAAMMJJ -> JJ/MM/AAAA }
Function DateStr(D : LongInt) : String;
Begin
  If D <= 0 Then DateStr := '-'
  Else DateStr := Two(D Mod 100) + '/' + Two((D Div 100) Mod 100) + '/' + IStr(D Div 10000);
End;

Function HourStr(T : LongInt) : String;
Begin
  HourStr := Two(T Div 100) + ':' + Two(T Mod 100);
End;

{ duree : 2 h 05 min, 12 min 30 s, 45 s }
Function DurStr(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S >= 3600 Then DurStr := IStr(S Div 3600) + ' h ' + Two((S Div 60) Mod 60) + ' min'
  Else If S >= 60 Then DurStr := IStr(S Div 60) + ' min ' + Two(S Mod 60) + ' s'
  Else DurStr := IStr(S) + ' s';
End;

Function Pct(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then Pct := 0 Else Pct := (A * 100 + B Div 2) Div B;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Cut := Copy(S, 1, N - 1) + '.' Else Cut := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

{ port serie COM1 (/TEST) }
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

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ appel d'une fonction de DLL par son adresse (quatre parametres empiles) }
Function DllCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P4
      push eax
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
  DllCall := R;
End;

Function ProcOf(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (GmMod = 0) Or (DosQueryProcAddr(GmMod, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ ==================================================================== }
{ GAMERS.DLL                                                            }
{ ==================================================================== }

Function GmLoad : Boolean;
Begin
  GmMod := 0;
  GmLoad := False;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnSerial := ProcOf('GmSerial'); FnPlayer := ProcOf('GmPlayer'); FnSetPlayer := ProcOf('GmSetPlayer');
  FnPlayerName := ProcOf('GmPlayerName'); FnRename := ProcOf('GmRenamePlayer'); FnDelete := ProcOf('GmDeletePlayer');
  FnGameCount := ProcOf('GmGameCount'); FnGameInfo := ProcOf('GmGameInfo');
  FnGameCountOf := ProcOf('GmGameCountOf'); FnGameInfoOf := ProcOf('GmGameInfoOf');
  FnTrCount := ProcOf('GmTrophyCount'); FnTrInfo := ProcOf('GmTrophyInfo'); FnTrOf := ProcOf('GmTrophiesOf');
  FnExport := ProcOf('GmExport'); FnImport := ProcOf('GmImport'); FnReset := ProcOf('GmReset');
  FnDataPath := ProcOf('GmDataPath');
  GmLoad := (FnSerial <> 0) And (FnGameInfo <> 0) And (FnTrInfo <> 0);
End;

Function GmSerial : LongInt;
Begin
  GmSerial := DllCall(FnSerial, 0, 0, 0, 0);
End;

{ lit tout : joueurs, jeux et trophees du joueur courant, totaux }
Procedure LoadData;
Var K, J, P, T, N : LongInt; B : Array[0..63] Of Byte;
Begin
  NG := 0; NT := 0; NPl := 0;
  TotLaunch := 0; TotPlayed := 0; TotWon := 0; TotLost := 0; TotSecs := 0; TotPoints := 0;
  TotGold := 0; TotSil := 0; TotBro := 0;
  If GmMod = 0 Then Exit;
  Serial := GmSerial;
  B[0] := 0;
  CurP := DllCall(FnPlayer, LongInt(@B), 40, 0, 0);
  PlayerNm := GetZ(LongInt(@B), 40);
  For K := 0 To 127 Do TxtBuf[K] := 0;
  Dummy := DllCall(FnDataPath, LongInt(@TxtBuf), 100, 0, 0);
  DataFile := GetZ(LongInt(@TxtBuf), 100);
  { joueurs }
  For P := 0 To MaxP - 1 Do
  Begin
    PlOn[P] := 0; PlName[P] := '';
    PlGold[P] := 0; PlSil[P] := 0; PlBro[P] := 0; PlGames[P] := 0; PlPlayed[P] := 0; PlWon[P] := 0; PlSecs[P] := 0;
    B[0] := 0;
    If DllCall(FnPlayerName, P, LongInt(@B), 40, 0) = 1 Then
    Begin
      PlOn[P] := 1; Inc(NPl);
      PlName[P] := GetZ(LongInt(@B), 40);
      PlGold[P] := DllCall(FnTrOf, P, 1, 0, 0);
      PlSil[P] := DllCall(FnTrOf, P, 2, 0, 0);
      PlBro[P] := DllCall(FnTrOf, P, 3, 0, 0);
      N := DllCall(FnGameCountOf, P, 0, 0, 0);
      PlGames[P] := N;
      For J := 0 To N - 1 Do
        If DllCall(FnGameInfoOf, P, J, LongInt(@Info), 0) = 1 Then
        Begin
          PlPlayed[P] := PlPlayed[P] + RdL(LongInt(@Info) + 52);
          PlWon[P] := PlWon[P] + RdL(LongInt(@Info) + 56);
          PlSecs[P] := PlSecs[P] + RdL(LongInt(@Info) + 76);
        End;
    End;
  End;
  { jeux du joueur courant }
  N := DllCall(FnGameCount, 0, 0, 0, 0);
  For J := 0 To N - 1 Do
    If (NG < MaxG) And (DllCall(FnGameInfo, J, LongInt(@Info), 0, 0) = 1) Then
    Begin
      K := NG;
      GName[K] := GetZ(LongInt(@Info), 47);
      GLaunch[K] := RdL(LongInt(@Info) + 48); GPlayed[K] := RdL(LongInt(@Info) + 52);
      GWon[K] := RdL(LongInt(@Info) + 56); GLost[K] := RdL(LongInt(@Info) + 60);
      GBest[K] := RdL(LongInt(@Info) + 64); GLast[K] := RdL(LongInt(@Info) + 68);
      GTotal[K] := RdL(LongInt(@Info) + 72); GSecs[K] := RdL(LongInt(@Info) + 76);
      GGold[K] := RdL(LongInt(@Info) + 80); GSil[K] := RdL(LongInt(@Info) + 84); GBro[K] := RdL(LongInt(@Info) + 88);
      GFirst[K] := RdL(LongInt(@Info) + 92); GLastD[K] := RdL(LongInt(@Info) + 96);
      GLastT[K] := RdL(LongInt(@Info) + 100); GBestD[K] := RdL(LongInt(@Info) + 104);
      TotLaunch := TotLaunch + GLaunch[K]; TotPlayed := TotPlayed + GPlayed[K]; TotWon := TotWon + GWon[K];
      TotLost := TotLost + GLost[K]; TotSecs := TotSecs + GSecs[K]; TotPoints := TotPoints + GTotal[K];
      TotGold := TotGold + GGold[K]; TotSil := TotSil + GSil[K]; TotBro := TotBro + GBro[K];
      Inc(NG);
    End;
  { ordre alphabetique (liste de la page Par jeu) }
  For K := 0 To NG - 1 Do GOrd[K] := K;
  For K := 1 To NG - 1 Do
  Begin
    T := GOrd[K]; J := K - 1;
    While (J >= 0) And (UpStr(GName[GOrd[J]]) > UpStr(GName[T])) Do
    Begin
      GOrd[J + 1] := GOrd[J];
      Dec(J);
    End;
    GOrd[J + 1] := T;
  End;
  { trophees (le plus recent en premier) }
  N := DllCall(FnTrCount, 0, 0, 0, 0);
  For J := 0 To N - 1 Do
    If (NT < MaxT) And (DllCall(FnTrInfo, J, LongInt(@Info), 0, 0) = 1) Then
    Begin
      TGame[NT] := GetZ(LongInt(@Info), 47);
      TMedal[NT] := RdL(LongInt(@Info) + 48); TDate[NT] := RdL(LongInt(@Info) + 52);
      TTime[NT] := RdL(LongInt(@Info) + 56); TScore[NT] := RdL(LongInt(@Info) + 60);
      TReason[NT] := GetZ(LongInt(@Info) + 64, 63);
      Inc(NT);
    End;
  If Sel >= NG Then Sel := NG - 1;
  If Sel < 0 Then Sel := 0;
  If TrTop > NT - 1 Then TrTop := MaxI(0, NT - 1);
End;

{ ==================================================================== }
{ Dessin dans l'image                                                   }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure InitPal;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, BW); WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(P_FACE, $CCCCCC); SetPal(P_WHITE, $FFFFFF); SetPal(P_SHADOW, $808080); SetPal(P_BLACK, $000000);
  SetPal(P_NAVY, $000080); SetPal(P_DKGRAY, $404040); SetPal(P_LTGRAY, $E4E4E4);
  SetPal(P_GOLD, $E8B82C); SetPal(P_GOLD + 1, $FFE680); SetPal(P_GOLD + 2, $9C700C);
  SetPal(P_SILVER, $B4BAC6); SetPal(P_SILVER + 1, $F0F2F8); SetPal(P_SILVER + 2, $70768A);
  SetPal(P_BRONZE, $C47838); SetPal(P_BRONZE + 1, $ECAC74); SetPal(P_BRONZE + 2, $7C4418);
  SetPal(P_RIB1, $2850B0); SetPal(P_RIB2, $C03030);
  SetPal(P_WON, $3C9C3C); SetPal(P_LOST, $CC3C3C); SetPal(P_ABAN, $9C9CAC);
  SetPal(P_BAR, $3C64B4); SetPal(P_BAR2, $86A8E4); SetPal(P_TEAL, $008080); SetPal(P_DIM, $606060);
  SetPal(P_GRID, $D8D8D8); SetPal(P_PALE, $FFFFE0); SetPal(P_GREEN, $3C9C3C); SetPal(P_ORANGE, $E08020);
  SetPal(P_PURPLE, $8050B0);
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

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Rect(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Rect(X, Y1, X, Y2, C);
End;

{ relief d'OS/2 : En = 1 en relief, 0 en creux }
Procedure Bevel(X1, Y1, X2, Y2, En : LongInt);
Var Lt, Dk : LongInt;
Begin
  If En <> 0 Then
  Begin
    Lt := P_WHITE; Dk := P_SHADOW;
  End
  Else
  Begin
    Lt := P_SHADOW; Dk := P_WHITE;
  End;
  HLine(X1, X2, Y1, Lt); VLine(X1, Y1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1, Y2, Dk);
End;

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  If R < 0 Then Exit;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure Ring(Cx, Cy, R, C : LongInt);
Var X, Y, D2 : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If (D2 <= R * R + R) And (D2 > (R - 1) * (R - 1) + (R - 1)) Then Pix(Cx + X, Cy + Y, C);
    End;
End;

Procedure TextAt(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

{ texte gras (decale d'un point) }
Procedure TextB(X, Y : LongInt; S : String; C : LongInt);
Begin
  TextAt(X, Y, S, C);
  TextAt(X + 1, Y, S, C);
End;

Procedure TextR(X2, Y : LongInt; S : String; C : LongInt);
Begin
  TextAt(X2 - Length(S) * 8, Y, S, C);
End;

Procedure TextC(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TextAt(Cx - Length(S) * 4, Y, S, C);
End;

{ cadre de groupe d'OS/2 (trait grave) avec son titre }
Procedure Group(X1, Y1, X2, Y2 : LongInt; Title : String);
Begin
  Rect(X1, Y1 + 8, X2, Y2, P_FACE);
  HLine(X1, X2 - 1, Y1 + 8, P_SHADOW); HLine(X1 + 1, X2, Y1 + 9, P_WHITE);
  VLine(X1, Y1 + 8, Y2 - 1, P_SHADOW); VLine(X1 + 1, Y1 + 9, Y2, P_WHITE);
  HLine(X1, X2 - 1, Y2 - 1, P_SHADOW); HLine(X1, X2, Y2, P_WHITE);
  VLine(X2 - 1, Y1 + 8, Y2 - 1, P_SHADOW); VLine(X2, Y1 + 8, Y2, P_WHITE);
  If Title <> '' Then
  Begin
    Rect(X1 + 8, Y1, X1 + 12 + Length(Title) * 8, Y1 + 16, P_FACE);
    TextAt(X1 + 10, Y1, Title, P_NAVY);
  End;
End;

{ zone blanche en creux (listes, graphiques) }
Procedure Well(X1, Y1, X2, Y2 : LongInt);
Begin
  Rect(X1, Y1, X2, Y2, P_WHITE);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, 0);
  HLine(X1, X2, Y1, P_DKGRAY); VLine(X1, Y1, Y2, P_DKGRAY);
End;

{ couleur d'une medaille : 1 or, 2 argent, 3 bronze ; V 0 normale,
  1 claire, 2 foncee }
Function MedCol(M, V : LongInt) : LongInt;
Begin
  Case M Of
    1 : MedCol := P_GOLD + V;
    2 : MedCol := P_SILVER + V;
  Else
    MedCol := P_BRONZE + V;
  End;
End;

{ medaille : ruban, disque, anneau grave, reflet ; S est ecrit dessus }
Procedure Medal(Cx, Cy, R, M : LongInt; S : String);
Var K, W : LongInt;
Begin
  W := MaxI(3, R Div 3);
  For K := 0 To R Do
  Begin
    Rect(Cx - R Div 2 - W + K Div 3, Cy - R - R Div 2 + K, Cx - R Div 2 + K Div 3, Cy - R - R Div 2 + K, P_RIB1);
    Rect(Cx + R Div 2 - K Div 3, Cy - R - R Div 2 + K, Cx + R Div 2 + W - K Div 3, Cy - R - R Div 2 + K, P_RIB2);
  End;
  Disc(Cx, Cy, R, MedCol(M, 2));
  Disc(Cx, Cy, R - 1, MedCol(M, 0));
  If R >= 10 Then Ring(Cx, Cy, R - 4, MedCol(M, 2));
  { reflet en haut a gauche }
  For K := 0 To R Div 2 Do
  Begin
    Pix(Cx - R Div 2 + K Div 2, Cy - R + 3 + K Div 3, MedCol(M, 1));
    Pix(Cx - R + 3 + K Div 3, Cy - R Div 2 + K Div 2, MedCol(M, 1));
  End;
  If S <> '' Then
  Begin
    TextC(Cx + 1, Cy - 7, S, MedCol(M, 1));
    TextC(Cx, Cy - 8, S, P_BLACK);
  End;
End;

Function MedName(M : LongInt) : String;
Begin
  Case M Of
    1 : MedName := 'Or';
    2 : MedName := 'Argent';
  Else
    MedName := 'Bronze';
  End;
End;

{ angle (0 a 359, sens horaire depuis midi) du point (Dx, Dy) }
Function AngleOf(Dx, Dy : LongInt) : LongInt;
Var A : Real; D : LongInt;
Begin
  If (Dx = 0) And (Dy = 0) Then
  Begin
    AngleOf := 0;
    Exit;
  End;
  If Dx = 0 Then
  Begin
    If Dy < 0 Then A := 0 Else A := 180;
  End
  Else
  Begin
    A := ArcTan(Dy / Dx) * 180 / 3.14159265;
    { A : angle mathematique de -90 a 90 (axe y vers le bas) }
    If Dx > 0 Then A := 90 + A Else A := 270 + A;
  End;
  D := Trunc(A);
  If D < 0 Then D := D + 360;
  If D >= 360 Then D := D - 360;
  AngleOf := D;
End;

{ graphique en pointes de tarte : N parts (valeurs V, couleurs C) }
Procedure Pie(Cx, Cy, R, N : LongInt; Var V, C : TArr3);
Var X, Y, A, K, Tot, Acc, Lim : LongInt; Bound : Array[0..7] Of LongInt;
Begin
  Tot := 0;
  For K := 0 To N - 1 Do Tot := Tot + V[K];
  Disc(Cx + 3, Cy + 3, R, P_SHADOW);
  If Tot <= 0 Then
  Begin
    Disc(Cx, Cy, R, P_LTGRAY);
    Ring(Cx, Cy, R, P_DKGRAY);
    Exit;
  End;
  Acc := 0;
  For K := 0 To N - 1 Do
  Begin
    Acc := Acc + V[K];
    Bound[K] := Acc * 360 Div Tot;
  End;
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then
      Begin
        A := AngleOf(X, Y);
        K := 0;
        Lim := Bound[0];
        While (K < N - 1) And (A >= Lim) Do
        Begin
          Inc(K);
          Lim := Bound[K];
        End;
        Pix(Cx + X, Cy + Y, C[K]);
      End;
  Ring(Cx, Cy, R, P_DKGRAY);
  { traits de separation }
  If N > 1 Then
    For K := 0 To N - 1 Do
      If (V[K] > 0) And (V[K] < Tot) Then
      Begin
        A := Bound[K];
        Line(Cx, Cy, Cx + Trunc(Sin(A * 3.14159265 / 180) * R), Cy - Trunc(Cos(A * 3.14159265 / 180) * R), P_WHITE);
      End;
End;

{ barre horizontale avec relief }
Procedure HBar(X, Y, W, H, C, C2 : LongInt);
Begin
  If W <= 0 Then Exit;
  Rect(X, Y, X + W - 1, Y + H - 1, C);
  If W > 2 Then HLine(X, X + W - 1, Y, C2);
  Pix(X + W - 1, Y, C);
  VLine(X + W - 1, Y, Y + H - 1, P_DKGRAY);
  HLine(X, X + W - 1, Y + H - 1, P_DKGRAY);
End;

Procedure Legend(X, Y, C : LongInt; S : String);
Begin
  Rect(X, Y + 3, X + 10, Y + 13, C);
  Bevel(X - 1, Y + 2, X + 11, Y + 14, 0);
  TextAt(X + 16, Y, S, P_BLACK);
End;

Function Abandoned(K : LongInt) : LongInt;
Begin
  Abandoned := MaxI(0, GPlayed[K] - GWon[K] - GLost[K]);
End;

{ ==================================================================== }
{ Onglets et pages                                                      }
{ ==================================================================== }

Function TabX(I : LongInt) : LongInt;
Begin
  TabX := 8 + I * 152;
End;

Procedure DrawTabs;
Var I, X, Y1 : LongInt;
Begin
  Rect(0, 0, BW - 1, BH - 1, P_FACE);
  { page du carnet }
  Bevel(4, 28, BW - 5, BH - 3, 1);
  Bevel(5, 29, BW - 6, BH - 4, 1);
  For I := 0 To NPage - 1 Do
  Begin
    X := TabX(I);
    If I = Page Then Y1 := 4 Else Y1 := 8;
    Rect(X, Y1, X + 146, 28, P_FACE);
    HLine(X + 2, X + 144, Y1, P_WHITE); VLine(X, Y1 + 2, 28, P_WHITE); Pix(X + 1, Y1 + 1, P_WHITE);
    VLine(X + 146, Y1 + 2, 28, P_DKGRAY); Pix(X + 145, Y1 + 1, P_DKGRAY);
    VLine(X + 145, Y1 + 2, 28, P_SHADOW);
    If I = Page Then
    Begin
      HLine(X + 1, X + 144, 28, P_FACE); HLine(X + 1, X + 144, 29, P_FACE);
      TextB(X + 73 - Length(PageName[I]) * 4, Y1 + 4, PageName[I], P_BLACK);
    End
    Else TextAt(X + 73 - Length(PageName[I]) * 4, Y1 + 3, PageName[I], P_DKGRAY);
  End;
End;

Procedure DrawNoData(Y : LongInt);
Begin
  TextC(BW Div 2, Y, 'Aucune statistique pour ce joueur : jouez une partie depuis le dossier Jeux.', P_DIM);
End;

{ ----- page 1 : vue d'ensemble ----- }

Procedure Row(X1, X2, Y : LongInt; L, V : String);
Begin
  TextAt(X1, Y, L, P_BLACK);
  Rect(X1 + Length(L) * 8 + 4, Y + 12, X2 - Length(V) * 8 - 6, Y + 12, P_SHADOW);
  TextR(X2, Y, V, P_NAVY);
End;

Procedure PageOverview;
Var K, J, Y, Mx, B, W, Best_, BestK, LastK, Aban : LongInt; V, C : TArr3; Top8 : Array[0..7] Of LongInt;
    S : String;
Begin
  TextB(16, 38, 'Joueur : ' + PlayerNm, P_NAVY);
  TextR(BW - 16, 38, Cut(DataFile, 34), P_DIM);
  { medailles }
  Group(12, 58, 300, 158, 'Troph' + #130 + 'es');
  For K := 1 To 3 Do
  Begin
    Case K Of
      1 : S := IStr(TotGold);
      2 : S := IStr(TotSil);
    Else
      S := IStr(TotBro);
    End;
    Medal(64 + (K - 1) * 92, 106, 24, K, S);
    TextC(64 + (K - 1) * 92, 134, MedName(K), P_BLACK);
  End;
  { resume }
  Group(12, 164, 300, 388, 'R' + #130 + 'sum' + #130);
  Aban := MaxI(0, TotPlayed - TotWon - TotLost);
  Best_ := 0; BestK := -1; LastK := -1;
  For K := 0 To NG - 1 Do
  Begin
    If GBest[K] > Best_ Then
    Begin
      Best_ := GBest[K]; BestK := K;
    End;
    If (LastK < 0) Or (GLastD[K] * 10000 + GLastT[K] > GLastD[LastK] * 10000 + GLastT[LastK]) Then LastK := K;
  End;
  { treize lignes de 15 points : la derniere finit a 378, dans le cadre }
  Y := 182;
  Row(24, 288, Y, 'Jeux diff' + #130 + 'rents', IStr(NG)); Y := Y + 15;
  Row(24, 288, Y, 'Lancements', NStr(TotLaunch)); Y := Y + 15;
  Row(24, 288, Y, 'Parties jou' + #130 + 'es', NStr(TotPlayed)); Y := Y + 15;
  Row(24, 288, Y, 'Gagn' + #130 + 'es', NStr(TotWon)); Y := Y + 15;
  Row(24, 288, Y, 'Perdues', NStr(TotLost)); Y := Y + 15;
  Row(24, 288, Y, 'Abandonn' + #130 + 'es', NStr(Aban)); Y := Y + 15;
  Row(24, 288, Y, 'Taux de victoire', IStr(Pct(TotWon, TotWon + TotLost)) + ' %'); Y := Y + 15;
  Row(24, 288, Y, 'Temps de jeu', DurStr(TotSecs)); Y := Y + 15;
  Row(24, 288, Y, 'Points marqu' + #130 + 's', NStr(TotPoints)); Y := Y + 15;
  If BestK >= 0 Then S := NStr(Best_) Else S := '-';
  Row(24, 288, Y, 'Meilleur pointage', S); Y := Y + 15;
  If BestK >= 0 Then
  Begin
    TextR(288, Y, Cut(GName[BestK], 30), P_DIM);
    Y := Y + 15;
  End;
  If LastK >= 0 Then
  Begin
    Row(24, 288, Y, 'Derni' + #138 + 're partie', DateStr(GLastD[LastK]));
    Y := Y + 15;
    TextR(288, Y, Cut(GName[LastK], 30), P_DIM);
  End;
  { pointes de tarte : resultats }
  Group(310, 58, BW - 12, 206, 'R' + #130 + 'sultats des parties');
  V[0] := TotWon; V[1] := TotLost; V[2] := Aban;
  C[0] := P_WON; C[1] := P_LOST; C[2] := P_ABAN;
  Pie(380, 134, 52, 3, V, C);
  Legend(452, 96, P_WON, 'Gagn' + #130 + 'es  ' + IStr(TotWon) + ' (' + IStr(Pct(TotWon, TotPlayed)) + ' %)');
  Legend(452, 122, P_LOST, 'Perdues  ' + IStr(TotLost) + ' (' + IStr(Pct(TotLost, TotPlayed)) + ' %)');
  Legend(452, 148, P_ABAN, 'Abandon  ' + IStr(Aban) + ' (' + IStr(Pct(Aban, TotPlayed)) + ' %)');
  If TotPlayed = 0 Then TextAt(452, 174, 'Aucune partie jou' + #130 + 'e', P_DIM);
  { histogramme : parties par jeu (les 8 premiers) }
  Group(310, 212, BW - 12, 388, 'Parties jou' + #130 + 'es par jeu');
  W := 0;
  For K := 0 To NG - 1 Do
  Begin
    J := W;
    While (J > 0) And (GPlayed[Top8[J - 1]] * 100000 + GLaunch[Top8[J - 1]] < GPlayed[K] * 100000 + GLaunch[K]) Do
    Begin
      If J < 8 Then Top8[J] := Top8[J - 1];
      Dec(J);
    End;
    If J < 8 Then Top8[J] := K;
    If W < 8 Then Inc(W);
  End;
  Mx := 1;
  For K := 0 To W - 1 Do Mx := MaxI(Mx, MaxI(GPlayed[Top8[K]], GLaunch[Top8[K]]));
  If W = 0 Then TextC((310 + BW - 12) Div 2, 290, 'Aucun jeu', P_DIM);
  Legend(322, 230, P_BAR, 'Parties');
  Legend(430, 230, P_BAR2, 'Lancements');
  For K := 0 To W - 1 Do
  Begin
    J := Top8[K];
    Y := 254 + K * 16;
    TextAt(320, Y, Cut(GName[J], 13), P_BLACK);
    B := (BW - 70 - 432) * GLaunch[J] Div Mx;
    HBar(432, Y + 9, B, 5, P_BAR2, P_WHITE);
    B := (BW - 70 - 432) * GPlayed[J] Div Mx;
    HBar(432, Y + 2, B, 8, P_BAR, P_BAR2);
    TextAt(436 + MaxI(B, (BW - 70 - 432) * GLaunch[J] Div Mx), Y, IStr(GPlayed[J]), P_NAVY);
  End;
End;

{ ----- page 2 : par jeu ----- }

Const
  LRows = 19;

Procedure PageGames;
Var K, J, Y, X, Mx, W, Aban, Tot, Avg : LongInt; S : String;
Begin
  TextAt(16, 38, 'Jeux (' + IStr(NG) + ')', P_NAVY);
  Well(14, 58, 214, 58 + LRows * 17 + 6);
  If NG = 0 Then TextAt(22, 66, 'Aucun jeu', P_DIM);
  If Sel < Top Then Top := Sel;
  If Sel >= Top + LRows Then Top := Sel - LRows + 1;
  For K := 0 To LRows - 1 Do
    If Top + K < NG Then
    Begin
      J := GOrd[Top + K];
      Y := 62 + K * 17;
      If Top + K = Sel Then
      Begin
        Rect(16, Y, 204, Y + 16, P_NAVY);
        TextAt(20, Y, Cut(GName[J], 23), P_WHITE);
      End
      Else TextAt(20, Y, Cut(GName[J], 23), P_BLACK);
    End;
  { ascenseur }
  Rect(206, 59, 213, 58 + LRows * 17 + 5, P_LTGRAY);
  If NG > LRows Then
  Begin
    Y := 59 + (LRows * 17 + 4) * Top Div NG;
    W := MaxI(10, (LRows * 17 + 4) * LRows Div NG);
    Rect(206, Y, 213, MinI(Y + W, 58 + LRows * 17 + 5), P_FACE);
    Bevel(206, Y, 213, MinI(Y + W, 58 + LRows * 17 + 5), 1);
  End;
  If NG = 0 Then
  Begin
    TextC(420, 200, 'Choisissez un jeu dans la liste.', P_DIM);
    Exit;
  End;
  J := GOrd[Sel];
  { fiche }
  TextB(232, 38, Cut(GName[J], 46), P_NAVY);
  Group(226, 56, BW - 12, 246, 'Fiche du jeu');
  For K := 1 To 3 Do
  Begin
    Case K Of
      1 : W := GGold[J];
      2 : W := GSil[J];
    Else
      W := GBro[J];
    End;
    Medal(258 + (K - 1) * 120, 92, 13, K, '');
    TextAt(278 + (K - 1) * 120, 84, MedName(K) + ' : ' + IStr(W), P_BLACK);
  End;
  Aban := Abandoned(J);
  If GPlayed[J] > 0 Then Avg := GTotal[J] Div GPlayed[J] Else Avg := 0;
  Y := 116;
  Row(238, 414, Y, 'Lancements', NStr(GLaunch[J]));
  Row(428, BW - 24, Y, 'Meilleur', NStr(GBest[J])); Y := Y + 17;
  Row(238, 414, Y, 'Parties', NStr(GPlayed[J]));
  Row(428, BW - 24, Y, 'Moyen', NStr(Avg)); Y := Y + 17;
  Row(238, 414, Y, 'Gagn' + #130 + 'es', NStr(GWon[J]));
  Row(428, BW - 24, Y, 'Dernier', NStr(GLast[J])); Y := Y + 17;
  Row(238, 414, Y, 'Perdues', NStr(GLost[J]));
  Row(428, BW - 24, Y, 'Record le', DateStr(GBestD[J])); Y := Y + 17;
  Row(238, 414, Y, 'Abandonn' + #130 + 'es', NStr(Aban));
  Row(428, BW - 24, Y, '1re partie', DateStr(GFirst[J])); Y := Y + 17;
  Row(238, 414, Y, 'Victoires', IStr(Pct(GWon[J], GWon[J] + GLost[J])) + ' %');
  Row(428, BW - 24, Y, 'Derni' + #138 + 're', DateStr(GLastD[J])); Y := Y + 17;
  Row(238, 414, Y, 'Temps de jeu', DurStr(GSecs[J]));
  If GPlayed[J] > 0 Then S := DurStr(GSecs[J] Div GPlayed[J]) Else S := '-';
  Row(428, BW - 24, Y, 'Dur' + #130 + 'e moy.', S);
  { graphiques }
  Group(226, 252, BW - 12, 388, 'Graphiques');
  TextAt(238, 270, 'R' + #130 + 'sultats', P_BLACK);
  Tot := GPlayed[J];
  Well(320, 272, BW - 26, 284);
  If Tot > 0 Then
  Begin
    X := 321;
    W := (BW - 26 - 321) * GWon[J] Div Tot;
    Rect(X, 273, X + W - 1, 283, P_WON); X := X + W;
    W := (BW - 26 - 321) * GLost[J] Div Tot;
    Rect(X, 273, X + W - 1, 283, P_LOST); X := X + W;
    W := (BW - 26 - 321) * Aban Div Tot;
    Rect(X, 273, X + W - 1, 283, P_ABAN);
  End;
  Legend(320, 290, P_WON, 'gagn' + #130 + 'es'); Legend(420, 290, P_LOST, 'perdues');
  Legend(514, 290, P_ABAN, 'abandon');
  { pointages compares }
  Mx := MaxI(1, MaxI(GBest[J], MaxI(Avg, GLast[J])));
  TextAt(238, 314, 'Meilleur', P_BLACK); HBar(320, 318, (BW - 100 - 320) * GBest[J] Div Mx, 9, P_GOLD, P_GOLD + 1);
  TextR(BW - 26, 314, NStr(GBest[J]), P_NAVY);
  TextAt(238, 330, 'Moyen', P_BLACK); HBar(320, 334, (BW - 100 - 320) * Avg Div Mx, 9, P_BAR, P_BAR2);
  TextR(BW - 26, 330, NStr(Avg), P_NAVY);
  TextAt(238, 346, 'Dernier', P_BLACK); HBar(320, 350, (BW - 100 - 320) * GLast[J] Div Mx, 9, P_TEAL, P_BAR2);
  TextR(BW - 26, 346, NStr(GLast[J]), P_NAVY);
  { part du temps de jeu }
  TextAt(238, 364, 'Part du temps', P_BLACK);
  Well(352, 368, BW - 70, 378);
  W := (BW - 70 - 353) * GSecs[J] Div MaxI(1, TotSecs);
  If W > 0 Then Rect(353, 369, 353 + W - 1, 377, P_ORANGE);
  TextR(BW - 26, 364, IStr(Pct(GSecs[J], TotSecs)) + ' %', P_NAVY);
End;

{ ----- page 3 : trophees ----- }

Const
  TRows = 15;

Procedure PageTrophies;
Var K, I, Y, X : LongInt;
Begin
  X := 24;
  For K := 1 To 3 Do
  Begin
    Medal(X + 10, 50, 10, K, '');
    Case K Of
      1 : I := TotGold;
      2 : I := TotSil;
    Else
      I := TotBro;
    End;
    TextAt(X + 26, 42, MedName(K) + ' : ' + IStr(I), P_BLACK);
    X := X + 140;
  End;
  TextR(BW - 16, 42, 'Total : ' + IStr(NT) + ' troph' + #130 + 'e(s)', P_NAVY);
  Well(14, 70, BW - 15, 70 + 20 + TRows * 20 + 4);
  Rect(15, 71, BW - 16, 89, P_FACE);
  Bevel(15, 71, BW - 16, 89, 1);
  TextAt(46, 72, 'Jeu', P_BLACK); TextAt(214, 72, 'Date', P_BLACK); TextAt(310, 72, 'Heure', P_BLACK);
  TextR(442, 72, 'Pointage', P_BLACK); TextAt(454, 72, 'Motif', P_BLACK);
  If NT = 0 Then
  Begin
    TextC(BW Div 2, 160, 'Aucun troph' + #130 + 'e pour l''instant.', P_DIM);
    TextC(BW Div 2, 184, 'Gagnez une partie de Globule blanc pour obtenir', P_DIM);
    TextC(BW Div 2, 200, 'un troph' + #130 + 'e d''or, d''argent ou de bronze !', P_DIM);
    Exit;
  End;
  If TrTop > MaxI(0, NT - TRows) Then TrTop := MaxI(0, NT - TRows);
  For K := 0 To TRows - 1 Do
  Begin
    I := TrTop + K;
    If I >= NT Then Break;
    Y := 92 + K * 20;
    If (I And 1) = 1 Then Rect(16, Y, BW - 18, Y + 19, P_LTGRAY);
    Medal(30, Y + 11, 7, TMedal[I], '');
    TextAt(46, Y + 2, Cut(TGame[I], 20), P_BLACK);
    TextAt(214, Y + 2, DateStr(TDate[I]), P_BLACK);
    TextAt(310, Y + 2, HourStr(TTime[I]), P_BLACK);
    TextR(442, Y + 2, NStr(TScore[I]), P_NAVY);
    TextAt(454, Y + 2, Cut(TReason[I], 19), P_DKGRAY);
  End;
  If NT > TRows Then
    TextR(BW - 16, 70 + 20 + TRows * 20 + 8, 'Troph' + #130 + 'es ' + IStr(TrTop + 1) + ' ' + #133 + ' ' +
          IStr(MinI(NT, TrTop + TRows)) + ' sur ' + IStr(NT) + ' (fl' + #138 + 'ches, Pg.pr' + #130 + 'c., Pg.suiv.)', P_DIM);
End;

{ ----- page 4 : comparaisons ----- }

Function CritVal(K : LongInt) : LongInt;
Begin
  Case Crit Of
    0 : CritVal := GSecs[K];
    1 : CritVal := GPlayed[K];
    2 : CritVal := Pct(GWon[K], GWon[K] + GLost[K]);
  Else
    CritVal := GGold[K] * 3 + GSil[K] * 2 + GBro[K];
  End;
End;

Function CritStr(K : LongInt) : String;
Begin
  Case Crit Of
    0 : CritStr := DurStr(GSecs[K]);
    1 : CritStr := NStr(GPlayed[K]);
    2 : CritStr := IStr(Pct(GWon[K], GWon[K] + GLost[K])) + ' %';
  Else
    CritStr := IStr(GGold[K] + GSil[K] + GBro[K]);
  End;
End;

Function CritBtnX(I : LongInt) : LongInt;
Begin
  CritBtnX := 112 + I * 126;
End;

Procedure PageCompare;
Var K, J, T, N, Y, Mx, W, X, P, Tr : LongInt; Ord_ : Array[0..MaxG - 1] Of LongInt;
    POrd : Array[0..MaxP - 1] Of LongInt;
Begin
  TextAt(16, 40, 'Comparer :', P_BLACK);
  For K := 0 To 3 Do
  Begin
    X := CritBtnX(K);
    Rect(X, 37, X + 120, 58, P_FACE);
    If K = Crit Then
    Begin
      Bevel(X, 37, X + 120, 58, 0);
      Rect(X + 1, 38, X + 119, 57, P_LTGRAY);
      TextB(X + 61 - Length(CritName[K]) * 4, 40, CritName[K], P_NAVY);
    End
    Else
    Begin
      Bevel(X, 37, X + 120, 58, 1);
      TextAt(X + 60 - Length(CritName[K]) * 4, 39, CritName[K], P_BLACK);
    End;
  End;
  { les jeux }
  Group(12, 64, BW - 12, 244, 'Comparaison des jeux : ' + CritName[Crit]);
  N := 0;
  For K := 0 To NG - 1 Do
  Begin
    J := N;
    While (J > 0) And (CritVal(Ord_[J - 1]) < CritVal(K)) Do
    Begin
      Ord_[J] := Ord_[J - 1];
      Dec(J);
    End;
    Ord_[J] := K;
    Inc(N);
  End;
  If N > 9 Then N := 9;
  Mx := 1;
  For K := 0 To N - 1 Do Mx := MaxI(Mx, CritVal(Ord_[K]));
  If Crit = 2 Then Mx := 100;
  If N = 0 Then TextC(BW Div 2, 140, 'Aucun jeu', P_DIM);
  For K := 0 To N - 1 Do
  Begin
    J := Ord_[K];
    Y := 84 + K * 17;
    TextAt(24, Y, IStr(K + 1) + '.', P_DIM);
    TextAt(48, Y, Cut(GName[J], 18), P_BLACK);
    { quadrillage }
    W := BW - 120 - 200;
    If Crit = 3 Then
    Begin
      X := 200;
      T := W * GGold[J] * 3 Div Mx; HBar(X, Y + 3, T, 10, P_GOLD, P_GOLD + 1); X := X + T;
      T := W * GSil[J] * 2 Div Mx; HBar(X, Y + 3, T, 10, P_SILVER, P_SILVER + 1); X := X + T;
      T := W * GBro[J] Div Mx; HBar(X, Y + 3, T, 10, P_BRONZE, P_BRONZE + 1); X := X + T;
    End
    Else
    Begin
      T := W * CritVal(J) Div Mx;
      Case Crit Of
        0 : HBar(200, Y + 3, T, 10, P_ORANGE, P_PALE);
        1 : HBar(200, Y + 3, T, 10, P_BAR, P_BAR2);
      Else
        HBar(200, Y + 3, T, 10, P_WON, P_PALE);
      End;
      X := 200 + T;
    End;
    TextR(BW - 24, Y, CritStr(J), P_NAVY);
  End;
  { les joueurs }
  Group(12, 250, BW - 12, 388, 'Comparaison des joueurs');
  TextAt(24, 268, 'Joueur', P_DIM); TextAt(200, 268, 'Troph' + #130 + 'es (or, argent, bronze)', P_DIM);
  TextR(500, 268, 'Parties', P_DIM); TextR(BW - 24, 268, 'Temps', P_DIM);
  N := 0;
  For P := 0 To MaxP - 1 Do
    If PlOn[P] <> 0 Then
    Begin
      J := N;
      While (J > 0) And (PlGold[POrd[J - 1]] * 9 + PlSil[POrd[J - 1]] * 3 + PlBro[POrd[J - 1]] <
                         PlGold[P] * 9 + PlSil[P] * 3 + PlBro[P]) Do
      Begin
        POrd[J] := POrd[J - 1];
        Dec(J);
      End;
      POrd[J] := P;
      Inc(N);
    End;
  If N > 6 Then N := 6;
  Mx := 1;
  For K := 0 To N - 1 Do Mx := MaxI(Mx, PlGold[POrd[K]] + PlSil[POrd[K]] + PlBro[POrd[K]]);
  For K := 0 To N - 1 Do
  Begin
    P := POrd[K];
    Y := 286 + K * 16;
    If P = CurP Then
    Begin
      Rect(16, Y, BW - 16, Y + 15, P_PALE);
      TextB(24, Y, Cut(PlName[P], 20), P_NAVY);
    End
    Else TextAt(24, Y, Cut(PlName[P], 20), P_BLACK);
    W := 200;
    X := 200;
    Tr := PlGold[P] + PlSil[P] + PlBro[P];
    T := W * PlGold[P] Div Mx; HBar(X, Y + 3, T, 10, P_GOLD, P_GOLD + 1); X := X + T;
    T := W * PlSil[P] Div Mx; HBar(X, Y + 3, T, 10, P_SILVER, P_SILVER + 1); X := X + T;
    T := W * PlBro[P] Div Mx; HBar(X, Y + 3, T, 10, P_BRONZE, P_BRONZE + 1); X := X + T;
    TextAt(X + 6, Y, IStr(Tr), P_NAVY);
    TextR(500, Y, NStr(PlPlayed[P]), P_BLACK);
    TextR(BW - 24, Y, DurStr(PlSecs[P]), P_BLACK);
  End;
End;

Procedure Render;
Begin
  DrawTabs;
  If GmMod = 0 Then
  Begin
    TextC(BW Div 2, 180, 'GAMERS.DLL est introuvable : aucune statistique de jeu.', P_LOST);
    Exit;
  End;
  Case Page Of
    0 : PageOverview;
    1 : PageGames;
    2 : PageTrophies;
  Else
    PageCompare;
  End;
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function StatusText : String;
Begin
  If StatusMsg <> '' Then StatusText := StatusMsg
  Else If GmMod = 0 Then StatusText := 'GAMERS.DLL introuvable.'
  Else StatusText := 'Joueur : ' + PlayerNm + '  -  ' + IStr(NG) + ' jeu(x), ' + IStr(TotPlayed) + ' partie(s), ' +
                     IStr(NT) + ' troph' + #130 + 'e(s)';
End;

Procedure PaintAll(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Render;
  P[0] := 0; P[1] := CH - BH; P[2] := BW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  FBar(0, BH, CW - 1, CH - 1, CLR_PALEGRAY);
  FBar(4, BH + 1, CW - 5, BH + 1, CLR_DARKGRAY); FBar(4, BH + 1, 4, CH - 3, CLR_DARKGRAY);
  FBar(4, CH - 2, CW - 5, CH - 2, CLR_WHITE); FBar(CW - 5, BH + 1, CW - 5, CH - 2, CLR_WHITE);
  OutTxt(10, BH + 3, Copy(StatusText, 1, (CW - 24) Div 8), CLR_BLACK, CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (controles de PM)                                  }
{ ==================================================================== }

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH, DlgList, DlgEdit : LongInt;
  DlgDone : Boolean;
  DlgText : String;
  DlgChk : Boolean;
  DlgChkH : LongInt;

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
  CtlText := GetZ(LongInt(@TxtBuf), 255);
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh : LongInt;
Begin
  DlgDone := False; DlgRes := 2; DlgW := W; DlgH := H; DlgList := 0; DlgEdit := 0; DlgChkH := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('GstDlg'), Z(Title), 0, 0, 0, LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP, MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP, Id, 0, 0);
End;

Procedure DLabel(T : String; X, Y, W : LongInt);
Begin
  Gray(DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Procedure DEdit(T : String; X, Y, W : LongInt);
Begin
  DlgEdit := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100);
  Dummy := WinSendMsg(DlgEdit, EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(DlgEdit, Z(T));
End;

Procedure DButtons(OkText : String);
Begin
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Modal := 1;
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If DlgEdit <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DlgEdit);
    Dummy := WinSendMsg(DlgEdit, EM_SETSEL, 255 Shl 16, 0);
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
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Modal := 0;
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Procedure DlgOk;
Begin
  If DlgEdit <> 0 Then DlgText := CtlText(DlgEdit);
  If DlgChkH <> 0 Then DlgChk := WinSendMsg(DlgChkH, BM_QUERYCHECK, 0, 0) <> 0;
  DlgRes := 1; DlgDone := True;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Rc[1] := 46; Rc[3] := 47; Rc[0] := 8; Rc[2] := Rc[2] - 8;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[1] := 45; Rc[3] := 46;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_CONTROL :
      If (Lo16(Mp1) = 101) And (DlgList <> 0) Then
      Begin
        I := WinSendMsg(DlgList, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (DlgEdit <> 0) Then
        Begin
          { le nom choisi dans la liste va dans la zone de saisie }
          Fl := 0;
          For Vk := 0 To MaxP - 1 Do
            If PlOn[Vk] <> 0 Then
            Begin
              If Fl = I Then Dummy := WinSetWindowText(DlgEdit, Z(PlName[Vk]));
              Inc(Fl);
            End;
        End;
        If Hi16(Mp1) = LN_ENTER Then DlgOk;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : DlgOk;
        2 :
          Begin
            DlgRes := 2; DlgDone := True;
          End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then DlgOk
        Else If Vk = VK_ESC Then
        Begin
          DlgRes := 2; DlgDone := True;
        End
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

{ saisie d'une ligne ; Chk <> '' ajoute une case a cocher }
Function InputBox(Title, Prompt : String; Var S : String; Chk : String; Var ChkOn : Boolean) : Boolean;
Var H : LongInt;
Begin
  InputBox := False;
  If Chk <> '' Then H := 150 Else H := 124;
  If Not DlgCreate(Title, 470, H) Then Exit;
  DLabel(Prompt, 12, 10, 446);
  DEdit(S, 12, 38, 446);
  If Chk <> '' Then
  Begin
    DlgChkH := DMake(WC_BUTTON, Chk, BS_AUTOCHECKBOX Or WS_TABSTOP, 12, 68, 446, 22, 102);
    Gray(DlgChkH);
    Dummy := WinSendMsg(DlgChkH, BM_SETCHECK, Ord(ChkOn), 0);
  End;
  DButtons('OK');
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DlgText;
    ChkOn := DlgChk;
    InputBox := True;
  End;
End;

{ choix d'un joueur : liste des joueurs + nom (existant ou nouveau) }
Function PlayerBox(Title : String; Var S : String) : Boolean;
Var P, N, Ix : LongInt;
Begin
  PlayerBox := False;
  If Not DlgCreate(Title, 400, 268) Then Exit;
  DLabel('Joueurs du syst' + #138 + 'me :', 12, 8, 376);
  DlgList := DMake(WC_LISTBOX, '', WS_TABSTOP, 12, 32, 376, 120, 101);
  N := 0; Ix := 0;
  For P := 0 To MaxP - 1 Do
    If PlOn[P] <> 0 Then
    Begin
      Dummy := WinSendMsg(DlgList, LM_INSERTITEM, -1, Z(PlName[P]));
      If P = CurP Then Ix := N;
      Inc(N);
    End;
  Dummy := WinSendMsg(DlgList, LM_SELECTITEM, Ix, 1);
  DLabel('Nom du joueur (un nouveau nom cr' + #130 + 'e le joueur) :', 12, 160, 376);
  DEdit(S, 12, 184, 376);
  DButtons('OK');
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DlgText;
    PlayerBox := S <> '';
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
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
  For K := 0 To NPage - 1 Do SetMark(CM_PAGE0 + K, Page = K);
  For K := 0 To 3 Do SetMark(CM_CRIT0 + K, Crit = K);
End;

Procedure Refresh;
Begin
  LoadData;
  Redraw;
End;

Function DefaultExport : String;
Var S : String;
Begin
  S := 'D:\';
  If (Length(DataFile) >= 3) And (DataFile[2] = ':') Then S := Copy(DataFile, 1, 3);
  DefaultExport := S + 'STATJEUX.TXT';
End;

Procedure DoExport;
Var S : String; B : Boolean; R : LongInt;
Begin
  If GmMod = 0 Then Exit;
  S := DefaultExport; B := False;
  If Not InputBox('Exporter les statistiques', 'Fichier texte o' + #151 + ' ' + #130 + 'crire les statistiques de ' +
                  PlayerNm + ' :', S, '', B) Then Exit;
  If S = '' Then Exit;
  R := DllCall(FnExport, Z(S), 0, 0, 0);
  If R = 0 Then
  Begin
    StatusMsg := 'Statistiques export' + #130 + 'es dans ' + S + '.';
    Dummy := Ask('Les statistiques de ' + PlayerNm + ' sont export' + #130 + 'es dans ' + S + '.',
                 'Exporter les statistiques', MB_OK Or MB_INFORMATION);
  End
  Else Dummy := Ask('Impossible d''' + #130 + 'crire ' + S + ' (erreur ' + IStr(R) + ').', 'Exporter les statistiques',
                    MB_OK Or MB_ERROR);
  Redraw;
End;

Procedure DoImport;
Var S : String; Rep : Boolean; R : LongInt;
Begin
  If GmMod = 0 Then Exit;
  S := DefaultExport; Rep := False;
  If Not InputBox('Importer les statistiques', 'Fichier de statistiques ' + #133 + ' importer (texte export' + #130 +
                  ') :', S, '~Remplacer les statistiques de ' + PlayerNm + ' (sinon : les ajouter)', Rep) Then Exit;
  If S = '' Then Exit;
  If Rep Then
    If Ask('Remplacer toutes les statistiques de ' + PlayerNm + ' par celles de ' + S + ' ?',
           'Importer les statistiques', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  R := DllCall(FnImport, Z(S), Ord(Rep), 0, 0);
  LoadData;
  If R >= 0 Then
  Begin
    StatusMsg := 'Statistiques import' + #130 + 'es de ' + S + ' (' + IStr(R) + ' ligne(s)).';
    Dummy := Ask(IStr(R) + ' ligne(s) de statistiques import' + #130 + 'e(s) de ' + S + '.', 'Importer les statistiques',
                 MB_OK Or MB_INFORMATION);
  End
  Else Dummy := Ask('Le fichier ' + S + ' est introuvable ou n''est pas un fichier de statistiques (erreur ' + IStr(R) +
                    ').', 'Importer les statistiques', MB_OK Or MB_ERROR);
  Redraw;
End;

Procedure Command(Id : LongInt);
Var S : String; R : LongInt; Bo : Boolean;
Begin
  StatusMsg := ''; Bo := False;
  Case Id Of
    CM_EXPORT : DoExport;
    CM_IMPORT : DoImport;
    CM_RESET :
      If GmMod <> 0 Then
        If Ask('Effacer toutes les statistiques et tous les troph' + #130 + 'es de ' + PlayerNm + ' ?',
               'Remettre ' + #133 + ' z' + #130 + 'ro', MB_YESNO Or MB_WARNING) = MBID_YES Then
        Begin
          Dummy := DllCall(FnReset, 0, 0, 0, 0);
          StatusMsg := 'Statistiques de ' + PlayerNm + ' remises ' + #133 + ' z' + #130 + 'ro.';
          LoadData;
        End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_PLCHANGE, CM_PLNEW :
      If GmMod <> 0 Then
      Begin
        If Id = CM_PLNEW Then
        Begin
          S := ''; Bo := True;
        End
        Else S := PlayerNm;
        If Bo Then R := Ord(PlayerBox('Nouveau joueur', S)) Else R := Ord(PlayerBox('Changer de joueur', S));
        If R <> 0 Then
        Begin
          R := DllCall(FnSetPlayer, Z(S), 0, 0, 0);
          If R < 0 Then Dummy := Ask('Impossible de cr' + #130 + 'er le joueur : huit joueurs au plus.', 'Joueur',
                                     MB_OK Or MB_WARNING)
          Else StatusMsg := 'Joueur courant : ' + S + '.';
          LoadData;
        End;
      End;
    CM_PLRENAME :
      If GmMod <> 0 Then
      Begin
        S := PlayerNm;
        If InputBox('Renommer le joueur', 'Nouveau nom de ' + PlayerNm + ' :', S, '', Bo) Then
          If DllCall(FnRename, CurP, Z(S), 0, 0) <> 1 Then
            Dummy := Ask('Nom refus' + #130 + ' (vide ou d' + #130 + 'j' + #133 + ' pris).', 'Renommer le joueur',
                         MB_OK Or MB_WARNING);
        LoadData;
      End;
    CM_PLDELETE :
      If GmMod <> 0 Then
      Begin
        If NPl <= 1 Then Dummy := Ask('Le dernier joueur ne peut pas ' + #136 + 'tre supprim' + #130 + '.',
                                      'Supprimer le joueur', MB_OK Or MB_WARNING)
        Else If Ask('Supprimer le joueur ' + PlayerNm + ' et toutes ses statistiques ?', 'Supprimer le joueur',
                    MB_YESNO Or MB_WARNING) = MBID_YES Then
          Dummy := DllCall(FnDelete, CurP, 0, 0, 0);
        LoadData;
      End;
    CM_PAGE0, CM_PAGE0 + 1, CM_PAGE0 + 2, CM_PAGE0 + 3 : Page := Id - CM_PAGE0;
    CM_CRIT0, CM_CRIT0 + 1, CM_CRIT0 + 2, CM_CRIT0 + 3 :
      Begin
        Crit := Id - CM_CRIT0;
        Page := 3;
      End;
    CM_REFRESH :
      Begin
        LoadData;
        StatusMsg := 'Statistiques relues dans GAMERS.DLL.';
      End;
    CM_HELP :
      Begin
        LClr;
        LAdd('Statistiques de jeu montre ce que GAMERS.DLL garde pour chaque joueur du syst' + #138 + 'me : les ' +
             'lancements des jeux du dossier Jeux, les parties jou' + #130 + 'es, gagn' + #130 + 'es, perdues ou ' +
             'abandonn' + #130 + 'es, les pointages, le temps de jeu et les troph' + #130 + 'es. ');
        LAdd(#13#10#13#10 + 'Onglets (clic, fl' + #138 + 'ches gauche et droite, Tab) : Vue d''ensemble, Par jeu ' +
             '(fl' + #138 + 'ches haut et bas pour choisir le jeu), Troph' + #130 + 'es (d' + #130 + 'filement), ' +
             'Comparaisons (clic sur le crit' + #138 + 're).');
        LAdd(#13#10#13#10 + 'Fichier -> Exporter : fichier texte lisible, pour garder ou transporter les ' +
             'statistiques. Importer : ajoute ce fichier au joueur courant ou remplace ses statistiques. Joueur : ' +
             'changer, cr' + #130 + 'er, renommer ou supprimer un joueur (huit au plus).');
        LAdd(#13#10#13#10 + 'Les troph' + #130 + 'es (or, argent, bronze) sont donn' + #130 + 's par les jeux ' +
             'qui les connaissent, par exemple Globule blanc.');
        Dummy := LMsgBox('Aide - Statistiques de jeu', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Statistiques de jeu pour OS2-Zero' + #13#10#13#10 + 'Pointages, parties, temps de jeu et troph' + #130 +
             'es du joueur, gard' + #130 + 's par GAMERS.DLL.' + #13#10#13#10 + 'Sylvain Maltais - www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Statistiques de jeu', MB_OK Or MB_INFORMATION);
      End;
  End;
  SetMarks;
  Redraw;
End;

Procedure Click(X, Y : LongInt);
Var K : LongInt;
Begin
  If (Y >= 4) And (Y < 29) Then
  Begin
    For K := 0 To NPage - 1 Do
      If (X >= TabX(K)) And (X <= TabX(K) + 146) Then Command(CM_PAGE0 + K);
    Exit;
  End;
  Case Page Of
    1 :
      If (X >= 16) And (X <= 204) And (Y >= 62) And (Y < 62 + LRows * 17) Then
      Begin
        K := Top + (Y - 62) Div 17;
        If K < NG Then
        Begin
          Sel := K;
          Redraw;
        End;
      End
      Else If (X >= 206) And (X <= 213) And (Y >= 59) And (Y < 62 + LRows * 17) And (NG > LRows) Then
      Begin
        If Y < 59 + (LRows * 17 + 4) * Top Div NG Then Sel := MaxI(0, Sel - LRows)
        Else Sel := MinI(NG - 1, Sel + LRows);
        Redraw;
      End;
    3 :
      If (Y >= 37) And (Y <= 58) Then
        For K := 0 To 3 Do
          If (X >= CritBtnX(K)) And (X <= CritBtnX(K) + 120) Then Command(CM_CRIT0 + K);
  End;
End;

Procedure Move_(D : LongInt);
Begin
  Case Page Of
    1 : Sel := MaxI(0, MinI(NG - 1, Sel + D));
    2 : TrTop := MaxI(0, MinI(MaxI(0, NT - TRows), TrTop + D));
    3 : Crit := (Crit + 4 + D) Mod 4;
  End;
  SetMarks;
  Redraw;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Or ((Fl And KC_ALT) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Case Vk Of
    VK_LEFT : Command(CM_PAGE0 + (Page + NPage - 1) Mod NPage);
    VK_RIGHT, VK_TAB : Command(CM_PAGE0 + (Page + 1) Mod NPage);
    VK_BACKTAB : Command(CM_PAGE0 + (Page + NPage - 1) Mod NPage);
    VK_UP : Move_(-1);
    VK_DOWN : Move_(1);
    VK_PAGEUP : Move_(-10);
    VK_PAGEDOWN : Move_(10);
    VK_HOME : Move_(-1000);
    VK_END : Move_(1000);
    VK_F1 : Command(CM_HELP);
    VK_F3 : Command(CM_QUIT);
    VK_F5 : Command(CM_REFRESH);
  Else
    KeyChar := False;
  End;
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
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER :
      If (Lo16(Mp1) = 1) And (Modal = 0) And (GmMod <> 0) Then
        If GmSerial <> Serial Then Refresh;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(Lo16(Mp1), CH - 1 - Hi16(Mp1));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_USER : Command(Mp1);
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MWd(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MWd(0); MWd(0); MWd(0);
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
  MWd(Style_); MWd(Attr); MWd(Id);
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
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_EXPORT, '~Exporter les statistiques...');
  MItem(MIS_TEXT, 0, CM_IMPORT, '~Importer les statistiques...');
  MSep;
  MItem(MIS_TEXT, 0, CM_RESET, '~Remettre ' + #133 + ' z' + #130 + 'ro...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter' + #9 + 'F3');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Joueur');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_PLCHANGE, '~Changer de joueur...');
  MItem(MIS_TEXT, 0, CM_PLNEW, '~Nouveau joueur...');
  MItem(MIS_TEXT, 0, CM_PLRENAME, '~Renommer le joueur...');
  MItem(MIS_TEXT, 0, CM_PLDELETE, '~Supprimer le joueur...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Affichage');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_PAGE0, '~Vue d''ensemble');
  MItem(MIS_TEXT, 0, CM_PAGE0 + 1, '~Par jeu');
  MItem(MIS_TEXT, 0, CM_PAGE0 + 2, '~Troph' + #130 + 'es');
  MItem(MIS_TEXT, 0, CM_PAGE0 + 3, '~Comparaisons');
  MSep;
  MItem(MIS_TEXT, 0, CM_CRIT0, 'Comparer le te~mps de jeu');
  MItem(MIS_TEXT, 0, CM_CRIT0 + 1, 'Comparer les p~arties jou' + #130 + 'es');
  MItem(MIS_TEXT, 0, CM_CRIT0 + 2, 'Comparer les ~victoires');
  MItem(MIS_TEXT, 0, CM_CRIT0 + 3, 'Comparer les tr~oph' + #130 + 'es');
  MSep;
  MItem(MIS_TEXT, 0, CM_REFRESH, '~Actualiser' + #9 + 'F5');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide sur les statistiques' + #9 + 'F1');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Statistiques de jeu');
  MenuClose;
  MenuClose;
End;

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

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Verdict(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('  OK      ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('  ECHEC   ' + S);
  End;
End;

Function Sum : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To BW * BH - 1 Do S := S + Fb[K] * ((K And 15) + 1);
  Sum := S;
End;

Procedure RunTests;
Var Old, Path : String; Id, P0, K, S1, S2, N, FStart, FEnd, FAward, FLaunch : LongInt;
Begin
  TOk := 0; TBad := 0;
  Log('GAMESTAT /TEST : Statistiques de jeu');
  If Not GmLoad Then
  Begin
    Log('  ECHEC   GAMERS.DLL introuvable');
    Exit;
  End;
  Verdict(True, 'GAMERS.DLL chargee, fonctions trouvees');
  LoadData;
  Old := PlayerNm; P0 := CurP;
  Log('  joueur courant : ' + Old + ' (' + IStr(NG) + ' jeux, ' + IStr(NT) + ' trophees), fichier ' + DataFile);
  FStart := ProcOf('GmGameStart'); FEnd := ProcOf('GmGameEnd'); FAward := ProcOf('GmAward');
  FLaunch := ProcOf('GmLaunched');
  { joueur d'essai, vide }
  Dummy := DllCall(FnSetPlayer, Z('Essai GAMESTAT'), 0, 0, 0);
  Dummy := DllCall(FnReset, 0, 0, 0, 0);
  LoadData;
  Verdict((PlayerNm = 'Essai GAMESTAT') And (NG = 0) And (NT = 0), 'joueur d''essai cree, vide');
  { parties }
  Dummy := DllCall(FLaunch, Z('Jeu A'), 0, 0, 0);
  Dummy := DllCall(FLaunch, Z('Jeu A'), 0, 0, 0);
  Id := DllCall(FStart, Z('Jeu A'), 0, 0, 0);
  Dummy := DllCall(FEnd, Id, 1200, 1, 300);
  Dummy := DllCall(FAward, Id, 1, Z('Victoire sans faute'), 1200);
  Id := DllCall(FStart, Z('Jeu A'), 0, 0, 0);
  Dummy := DllCall(FEnd, Id, 800, 0, 200);
  Id := DllCall(FStart, Z('Jeu B'), 0, 0, 0);
  Dummy := DllCall(FEnd, Id, 50, 2, 40);
  Id := DllCall(FStart, Z('Jeu B'), 0, 0, 0);
  Dummy := DllCall(FEnd, Id, 2500, 1, 100);
  Dummy := DllCall(FAward, Id, 3, Z('Victoire lente'), 2500);
  LoadData;
  Verdict(NG = 2, 'deux jeux (' + IStr(NG) + ')');
  Verdict((TotPlayed = 4) And (TotWon = 2) And (TotLost = 1) And (TotLaunch = 2),
          'parties 4, gagnees 2, perdues 1, lancements 2 (' + IStr(TotPlayed) + ', ' + IStr(TotWon) + ', ' +
          IStr(TotLost) + ', ' + IStr(TotLaunch) + ')');
  Verdict((TotSecs = 640) And (TotPoints = 4550), 'temps 640 s, points 4550 (' + IStr(TotSecs) + ', ' +
          IStr(TotPoints) + ')');
  Verdict((NT = 2) And (TMedal[0] = 3) And (TMedal[1] = 1) And (TotGold = 1) And (TotBro = 1),
          'trophees : bronze (le plus recent) puis or');
  Verdict((GName[GOrd[0]] = 'Jeu A') And (GBest[GOrd[0]] = 1200) And (GLast[GOrd[0]] = 800),
          'Jeu A : meilleur 1200, dernier 800');
  { dessin des quatre pages }
  N := 0;
  For K := 0 To NPage - 1 Do
  Begin
    Page := K;
    Render;
    If Sum <> 0 Then Inc(N);
  End;
  Verdict(N = NPage, 'dessin des quatre pages');
  { exportation, remise a zero, importation }
  Path := DefaultExport;
  Verdict(DllCall(FnExport, Z(Path), 0, 0, 0) = 0, 'exportation dans ' + Path);
  Dummy := DllCall(FnReset, 0, 0, 0, 0);
  LoadData;
  S1 := NG;
  N := DllCall(FnImport, Z(Path), 1, 0, 0);
  LoadData;
  Verdict((S1 = 0) And (N > 0) And (NG = 2) And (NT = 2) And (TotPlayed = 4) And (TotSecs = 640),
          'importation (remplacer) : ' + IStr(N) + ' lignes, tout est revenu');
  N := DllCall(FnImport, Z(Path), 0, 0, 0);
  LoadData;
  Verdict((TotPlayed = 8) And (NT = 2), 'importation (fusion) : parties additionnees, trophees deja presents ignores');
  S2 := DllCall(FnImport, Z('D:\NEXISTE.PAS'), 0, 0, 0);
  Verdict(S2 < 0, 'fichier absent : erreur ' + IStr(S2));
  { joueurs }
  Verdict(NPl >= 2, IStr(NPl) + ' joueurs, comparaison possible');
  Dummy := DllCall(FnDelete, CurP, 0, 0, 0);
  Dummy := DllCall(FnSetPlayer, Z(Old), 0, 0, 0);
  LoadData;
  Verdict((PlayerNm = Old) And (CurP = P0), 'joueur d''essai supprime, retour a ' + Old);
  Log('GAMESTAT /TEST : ' + IStr(TOk) + ' bons, ' + IStr(TBad) + ' echecs.');
End;

Var
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  Client := 0; Frame := 0; Modal := 0; TestMode := 0; StartCmd := 0; Page := 0; Crit := 0; Sel := 0; Top := 0;
  TrTop := 0; StatusMsg := ''; PlayerNm := ''; DataFile := ''; CW := CWant; CH := CHWant; GmMod := 0; FontH := 0;
  Serial := -1; NG := 0; NT := 0; NPl := 0;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := 1;
    If S = '/IMPORT' Then StartCmd := CM_IMPORT;
    If S = '/EXPORT' Then StartCmd := CM_EXPORT;
    If (Length(S) = 7) And (Copy(S, 1, 6) = '/PAGE:') And (S[7] >= '1') And (S[7] <= '4') Then Page := Ord(S[7]) - 49;
  End;
  InitPal;
  If TestMode <> 0 Then
  Begin
    LoadFont;
    RunTests;
    Halt(0);
  End;
  If GmLoad Then LoadData Else GmMod := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('GAMESTAT'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GstDlg'), LongInt(@DlgProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('GAMESTAT'), Z2('Statistiques de jeu'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 1000);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If StartCmd <> 0 Then Dummy := WinPostMsg(Client, WM_USER, StartCmd, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
  E := 0;
END.
