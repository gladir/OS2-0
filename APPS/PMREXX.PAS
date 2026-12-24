{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PMREXX - execute un programme REXX (.CMD) dans une fenetre
                du Presentation Manager ; interpreteur porte de REXX.PAS du
                depot DEV-COOLS.
}

(* Compilation : OS2PC PMREXX.PAS PMREXX.EXE

  Syntaxe :  PMREXX [unite:][chemin]nomfich [arguments]

  PMREXX lance un programme REXX (un fichier .CMD, extension prise par
  defaut) dans une fenetre de Presentation Manager, comme le PMREXX d'OS/2
  Warp : les arguments qui suivent le nom du fichier sont passes au
  programme (PARSE ARG, ARG, ARG()). Sans nom de fichier, une boite
  demande le programme a executer.

  Origine : l'interpreteur est celui de REXX.PAS du depot DEV-COOLS
  (Sylvain Maltais, Turbo Pascal 7 et Free Pascal). Son code est garde
  dans ce fichier (parties "Noyau REXX") ; seules les entrees/sorties
  ont ete remplacees par les routines Rx* ecrites plus bas :

    REXX.PAS (Crt, DOS)          PMREXX (Presentation Manager)
    ---------------------------  -----------------------------------------
    WriteLn (SAY, LINEOUT)       RxSay : ligne ajoutee a la zone de sortie
    messages d'erreur            RxErr : ligne en rouge
    Write (CHAROUT, SysGetKey)   RxRaw : texte sans fin de ligne
    ReadLn (PULL, PARSE PULL,    RxReadLine : attend la ligne tapee dans
     LINEIN, PARSE LINEIN)        la zone de saisie (touche Entree)
    KeyPressed / ReadKey         RxKeyPressed / RxReadKey : caracteres de
     (CHARIN, SysGetKey, CHARS)   la ligne de saisie
    ClrScr (SysCls)              RxCls : efface la sortie
    WhereX/WhereY/GotoXY         RxWhereX/RxWhereY/RxGotoXY : position
     (SysCurPos)                  approchee dans la sortie
    Sound/Delay/NoSound (BEEP)   RxBeep : DosBeep
    Delay (SysSleep)             RxSleep : DosSleep par tranches de 50 ms
    Exec(COMSPEC,'/C ...')       RxCommand : CMD.EXE dans une fenetre OS/2
     (ADDRESS CMD, commandes)
    GetEnv (VALUE(...,'OS2ENVIRONMENT'))  RxGetEnv : DosScanEnv

  Ajouts au moteur de REXX.PAS (pour les programmes .CMD d'OS/2) :
   - expressions : &, |, &&, prefixe \, comparaisons strictes (==, \==,
     >>, <<...), \=, ><, concatenation par juxtaposition, chaines 'x'X et
     'b'B, apostrophe doublee dans une chaine ('l''an') ; un caractere
     inattendu ne fait plus boucler l'analyseur ;
   - source : commentaires sur plusieurs lignes ou en fin de ligne, clauses
     separees par ';', continuation par une virgule en fin de ligne,
     etiquette suivie d'une instruction ("carre: procedure") ;
   - instruction ARG (= PARSE UPPER ARG) ; une clause qui commence par une
     chaine ('dir *.cmd') est une commande pour CMD.EXE ; '@echo off',
     'echo off' et 'cls' sont traites par PMREXX lui-meme ;
   - SIGNAL ON HALT : menu Options -> Arreter le script ; sans SIGNAL ON
     HALT le programme s'arrete ; appels imbriques limites (pile du fil).

  Fonctionnement :
   - le programme REXX s'execute dans un fil separe (DosCreateThread) : le
     fil des fenetres reste libre (menus, defilement, saisie). Les fils de
     PM ne sont pas preemptes : l'interpreteur appelle RxPoll avant et
     apres chaque clause ; RxPoll cede le processeur (DosSleep(0)) toutes
     les 20 ms environ, attend pendant une pause et voit la demande
     d'arret ;
   - la sortie est un anneau de 1000 lignes (texte + couleur) ; le fil de
     l'interpreteur ne dessine jamais : il ajoute des lignes et leve
     OutDirty ; la minuterie de la fenetre (100 ms) redessine la zone de
     sortie, la barre de defilement et la ligne d'etat ;
   - entree : la ligne tapee dans la zone de saisie (en bas) est placee
     dans une file de 32 lignes quand on appuie sur Entree ; RxReadLine
     attend (DosSleep(50)) qu'une ligne arrive ou qu'on arrete le script,
     puis la recopie en bleu dans la sortie. On peut taper a l'avance ;
   - une commande pour CMD.EXE est confiee au fil des fenetres
     (WM_RXCMD) : CMD.EXE /C commande s'ouvre dans une fenetre OS/2 ; le
     programme REXX continue sans attendre (RC = 0) ;
   - la virgule flottante : le fil de l'interpreteur masque les
     exceptions du x87 (comme QuietBegin de MATH.PAS).

  Menus :
   Fichier   : Enregistrer la sortie sous... (fichier .TXT), Quitter
   Edition   : Copier (toute la sortie dans le presse-papiers), Effacer
               la sortie
   Options   : Pause (coche), Arreter le script (HALT), Relancer le script
   Aide      : Utilisation de PMREXX, A propos de PMREXX

  Limites : pas de TRACE interactif ni de file RXQUEUE nommee ; la sortie
  d'une commande CMD.EXE va dans sa propre fenetre ; SysCurPos n'est
  qu'une approximation (la sortie est un journal de lignes).

  Exemples : C:\PMREXX\BONJOUR.CMD, BOUCLES.CMD, CHAINES.CMD, CALCUL.CMD.
*)

Program PmRexx;

{$R-,S-,I-}

Uses DOS;

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_CHAR = $007A; WM_USER = $1000;
  WM_RXCMD = WM_USER + 1;              { commande CMD.EXE (fil REXX -> fenetre) }
  WM_RXASK = WM_USER + 2;              { demander le programme a executer }
  WM_RXSTART = WM_USER + 3;            { lancer le fil de l'interpreteur }
  WM_RXFOCUS = WM_USER + 9;            { focus a la ligne de saisie }
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  { clavier }
  KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_KEYUP = $40;
  PVK_NEWLINE = $08; PVK_ESC = $0F; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12;
  PVK_ENTER = $1E; PVK_F3 = $22;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrWhite = $FFFFFF; ClrBlack = 0; ClrNavy = $000080; ClrRed = $C00000;
  ClrBlue = $0000C0; ClrGray = $606060; ClrGreen = $006000;
  { couleurs des lignes de sortie }
  OC_TEXT = 0; OC_ERR = 1; OC_INPUT = 2; OC_CMD = 3; OC_INFO = 4;
  { commandes des menus }
  CM_SAVE = 100; CM_EXIT = 101;
  CM_COPY = 120; CM_CLEAR = 121;
  CM_PAUSE = 140; CM_HALT = 141; CM_RERUN = 142;
  CM_HELP = 160; CM_ABOUT = 161;
  SM_FILE = 900; SM_EDIT = 901; SM_OPT = 902; SM_HELP = 903;
  { tailles }
  OutMax = 1000;                       { lignes gardees dans la sortie }
  InMax = 32;                          { lignes tapees d'avance }
  RxMaxDepth = 64;                     { appels imbriques (pile du fil) }
  RxStack = 2097152;                   { pile du fil de l'interpreteur }
  SbW = 16;
  ChW = 8; ChH = 16;                   { police 8 x 16 }
  AppTitle = 'PMREXX';
  AppVer = 'PMREXX pour OS2-Zero 1.0 (REXX.PAS de DEV-COOLS)';

Type
  PByt = ^Byte;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Duration : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flag, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
{ ---- PMVIOP (fenetre OS/2 pour CMD.EXE) ---- }
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  Frame, MainWnd, Inp, OutSb : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure MoveB(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsb
    pop edi
    pop esi
  end;
End;

Procedure ZeroB(A, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,A
    mov ecx,N
    xor eax,eax
    cld
    rep stosb
    pop edi
  end;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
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

Function GetZ(A : LongInt) : String;
Var S : String; P : PByt;
Begin
  S := '';
  If A = 0 Then
  Begin
    GetZ := '';
    Exit;
  End;
  P := PByt(A);
  While (P^ <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(P^);
    P := PByt(LongInt(P) + 1);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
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

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

{ memoire neuve : PAG_COMMIT Or PAG_READ Or PAG_WRITE }
Function NewMem(N : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  NewMem := P;
End;

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);   { QSV_MS_COUNT }
  MsCount := V;
End;

{ ==================================================================== }
{ Etat partage entre le fil des fenetres et le fil de l'interpreteur   }
{ ==================================================================== }

Var
  { sortie : anneau de lignes }
  OutLine : Array[0..OutMax - 1] Of String;
  OutClr : Array[0..OutMax - 1] Of Byte;
  OutHead, OutCount : LongInt;
  OutOpen : Boolean;                   { la derniere ligne attend la suite (CHAROUT) }
  OutDirty : Boolean;
  OutCols : LongInt;                   { colonnes de la zone de sortie }
  OutScroll : LongInt;                 { lignes remontees depuis le bas }
  { entree : lignes tapees }
  InQueue : Array[0..InMax - 1] Of String;
  InHead, InCount : LongInt;
  InWait : Boolean;                    { l'interpreteur attend une ligne }
  RxKeyBuf : String;                   { caracteres pour CHARIN / SysGetKey }
  { controle du fil }
  RxHaltReq, RxPaused, RxQuit : Boolean;
  RxRunning, RxDone : Boolean;
  RxExit : LongInt;
  RxYieldT, RxYieldN : LongInt;
  { commande pour CMD.EXE }
  CmdText : String;
  CmdPending : Boolean;
  { zone de texte du fil de l'interpreteur (DosScanEnv) }
  RxZ : Array[0..299] Of Byte;

{ ---- sortie ---- }

Function OutIndex(N : LongInt) : LongInt;    { N : 0 = plus ancienne }
Begin
  OutIndex := (OutHead + N) Mod OutMax;
End;

Procedure OutNewLine(S : String; C : LongInt);
Var K : LongInt;
Begin
  If OutCount < OutMax Then
  Begin
    K := OutIndex(OutCount);
    Inc(OutCount);
  End
  Else
  Begin
    K := OutHead;
    OutHead := (OutHead + 1) Mod OutMax;
  End;
  OutLine[K] := S;
  OutClr[K] := C;
  If OutScroll > 0 Then Inc(OutScroll);
  OutDirty := True;
End;

{ ajoute S a la sortie : coupe a la largeur de la zone ; Open = la ligne
  reste ouverte (texte de CHAROUT sans fin de ligne) }
Procedure OutText(S : String; C : LongInt; Open : Boolean);
Var K, W : LongInt; T : String;
Begin
  W := OutCols;
  If W < 20 Then W := 20;
  If OutOpen And (OutCount > 0) Then
  Begin
    K := OutIndex(OutCount - 1);
    T := OutLine[K];
    If Length(T) < W Then
    Begin
      OutLine[K] := T + Copy(S, 1, W - Length(T));
      Delete(S, 1, W - Length(T));
      OutDirty := True;
      If S = '' Then
      Begin
        OutOpen := Open;
        Exit;
      End;
    End;
  End;
  Repeat
    OutNewLine(Copy(S, 1, W), C);
    Delete(S, 1, W);
  Until S = '';
  OutOpen := Open;
End;

{ ==================================================================== }
{ Entrees/sorties de l'interpreteur (appelees par le fil REXX)          }
{ ==================================================================== }

Function RxIntStr(V : LongInt) : String;
Begin
  RxIntStr := IStr(V);
End;

Procedure RxSay(S : String);
Begin
  OutText(S, OC_TEXT, False);
End;

Procedure RxErr(S : String);
Begin
  OutText(S, OC_ERR, False);
End;

{ texte sans fin de ligne ; CR et LF dans le texte passent a la ligne }
Procedure RxRaw(S : String);
Var K : LongInt; T : String;
Begin
  T := '';
  For K := 1 To Length(S) Do
    If S[K] = #10 Then
    Begin
      OutText(T, OC_TEXT, False);
      T := '';
    End
    Else If S[K] = #13 Then
    Begin
      If (K = Length(S)) Or (S[K + 1] <> #10) Then
      Begin
        OutText(T, OC_TEXT, False);
        T := '';
      End;
    End
    Else If S[K] = #7 Then Dummy := DosBeep(800, 100)
    Else T := T + S[K];
  If T <> '' Then OutText(T, OC_TEXT, True);
End;

{ partage du processeur, pause ; appelee avant et apres chaque clause }
Procedure RxPoll;
Var T : LongInt;
Begin
  Inc(RxYieldN);
  If (RxYieldN And 15) = 0 Then
  Begin
    T := MsCount;
    If (T - RxYieldT >= 20) Or (T < RxYieldT) Then
    Begin
      Dummy := DosSleep(0);
      RxYieldT := MsCount;
    End;
  End;
  While RxPaused And Not RxHaltReq And Not RxQuit Do Dummy := DosSleep(50);
End;

Procedure RxSleep(Ms : LongInt);
Var T : LongInt;
Begin
  While (Ms > 0) And Not RxHaltReq And Not RxQuit Do
  Begin
    T := MinI(Ms, 50);
    Dummy := DosSleep(T);
    Ms := Ms - T;
  End;
  RxYieldT := MsCount;
End;

{ ligne tapee : attend Entree (ou l'arret du script) }
Function RxReadLine : String;
Var S : String;
Begin
  RxReadLine := '';
  InWait := True;
  OutDirty := True;
  While (InCount = 0) And Not RxHaltReq And Not RxQuit Do Dummy := DosSleep(50);
  InWait := False;
  OutDirty := True;
  RxYieldT := MsCount;
  If InCount = 0 Then Exit;
  S := InQueue[InHead];
  InHead := (InHead + 1) Mod InMax;
  Dec(InCount);
  OutText(S, OC_INPUT, False);
  RxReadLine := S;
End;

Function RxKeyPressed : Boolean;
Begin
  RxKeyPressed := (RxKeyBuf <> '') Or (InCount > 0);
End;

Function RxReadKey : Char;
Begin
  If RxKeyBuf = '' Then RxKeyBuf := RxReadLine + #13;
  RxReadKey := RxKeyBuf[1];
  Delete(RxKeyBuf, 1, 1);
End;

Procedure RxCls;
Begin
  OutCount := 0; OutHead := 0; OutOpen := False; OutScroll := 0;
  OutDirty := True;
End;

Procedure RxBeep(F, D : LongInt);
Begin
  Dummy := DosBeep(F, D);
End;

Function RxWhereX : Integer;
Begin
  If OutOpen And (OutCount > 0) Then RxWhereX := Length(OutLine[OutIndex(OutCount - 1)]) + 1
  Else RxWhereX := 1;
End;

Function RxWhereY : Integer;
Begin
  If OutOpen Then RxWhereY := OutCount Else RxWhereY := OutCount + 1;
End;

{ approximation : on ne revient pas en arriere dans la sortie ; on ajoute
  des lignes vides ou des blancs pour atteindre la position demandee }
Procedure RxGotoXY(X, Y : Integer);
Var K : LongInt; S : String;
Begin
  If Y > RxWhereY Then
  Begin
    If OutOpen Then OutText('', OC_TEXT, False);
    While RxWhereY < Y Do OutText('', OC_TEXT, False);
  End;
  If X > RxWhereX Then
  Begin
    S := '';
    For K := RxWhereX To X - 1 Do S := S + ' ';
    OutText(S, OC_TEXT, True);
  End;
End;

Function RxGetEnv(N : String) : String;
Var P : LongInt;
Begin
  RxGetEnv := '';
  P := 0;
  PutZ(LongInt(@RxZ), UpS(N));
  If DosScanEnv(LongInt(@RxZ), LongInt(@P)) = 0 Then RxGetEnv := GetZ(P);
End;

{ commande pour CMD.EXE : quelques commandes sont faites ici ; les autres
  sont confiees au fil des fenetres, qui ouvre une fenetre OS/2 }
Function RxCommand(C : String) : LongInt;
Var U : String;
Begin
  RxCommand := 0;
  C := TrimS(C);
  U := UpS(C);
  If (U <> '') And (U[1] = '@') Then
  Begin
    Delete(C, 1, 1);
    Delete(U, 1, 1);
    C := TrimS(C); U := TrimS(U);
  End;
  If (U = '') Or (U = 'ECHO OFF') Or (U = 'ECHO ON') Then Exit;
  If U = 'CLS' Then
  Begin
    RxCls;
    Exit;
  End;
  If (Copy(U, 1, 5) = 'ECHO ') Then
  Begin
    RxSay(Copy(C, 6, 255));
    Exit;
  End;
  CmdText := C;
  CmdPending := True;
  Dummy := WinPostMsg(MainWnd, WM_RXCMD, 0, 0);
  While CmdPending And Not RxQuit Do Dummy := DosSleep(20);
  RxYieldT := MsCount;
End;

{ ==================================================================== }
{ Noyau REXX : REXX.PAS du depot DEV-COOLS (entrees/sorties par Rx*)    }
{ ==================================================================== }

Const
 CommandList:Array[0..161]of String[24]=(
  'ABBREV','ABS','ADDRESS','ARG','B2X','BEEP','BITAND','BITOR',
  'BITXOR','CALL','CENTER','CHANGESTR','CHARIN','CHAROUT',
  'CHARS','COMPARE','CONDITION','COPIES','COUNTSTR','C2D',
  'C2X','DATATYPE','DATE','DELSTR','DELWORD','DIGITS',
  'DIRECTORY','D2C','D2X','ENDLOCAL','ERRORTEXT','EXIT','FILESPEC',
  'FORM','FORMAT','FUZZ','IF','INSERT','LASTPOS','LEFT',
  'LENGTH','LINEIN','LINEOUT','LINES','MAX','MIN',
  'OPTIONS','OVERLAY','PARSE','PROCEDURE','POS','PULL',
  'PUSH','QUEUE','QUEUED','RANDOM','RETURN','REVERSE',
  'RIGHT','RXFUNCADD','RXFUNCDROP','RXFUNCQUERY','RXMESSAGEBOX',
  'RXQUEUE','RXWINEXEC','SAY','SELECT','SETLOCAL','SIGN',
  'SOURCELINE','SPACE','STREAM','STRIP','SUBSTR','SUBWORD',
  'SYMBOL','SYSADDREXXMACRO','SYSBOOTDRIVE','SYSCLEARREXXMACROSPACE',
  'SYSCLOSEEVENTSEM','SYSCLOSEMUTEXSEM','SYSCLS','SYSCREATEEVENTSEM',
  'SYSCREATEMUTEXSEM','SYSCREATEOBJECT','SYSCURPOS','SYSCURSTATE',
  'SYSDEREGISTEROBJECTCLASS','SYSDESTROYOBJECT','SYSDRIVEINFO',
  'SYSDRIVEMAP','SYSDROPFUNCS','SYSDROPREXXMACRO','SYSFILEDELETE',
  'SYSFILETREE','SYSFILESEARCH','SYSFILESYSTEMTYPE',
  'SYSGETEA','SYSGETKEY','SYSGETMESSAGE','SYSINI','SYSLOADFUNCS',
  'SYSLOADREXXMACROSPACE','SYSMKDIR','SYSOPENEVENTSEM',
  'SYSOPENMUTEXSEM','SYSOS2VER','SYSPOSTEVENTSEM','SYSPULSEEVENTSEM',
  'SYSPUTEA','SYSQUERYCLASSLIST','SYSQUERYREXXMACRO',
  'SYSREGISTEROBJECTCLASS','SYSRELEASEMUTEXSEM',
  'SYSREORDERREXXMACRO','SYSREQUESTMUTEXSEM','SYSRESETEVENTSEM',
  'SYSRMDIR','SYSSAVEREXXMACROSPACE','SYSSEARCHPATH','SYSSETICON',
  'SYSSETOBJECTDATA','SYSSETPRIORITY','SYSSLEEP','SYSSWITCHSESSION',
  'SYSSYSTEMDIRECTORY','SYSTEMPFILENAME','SYSTEXTSCREENREAD',
  'SYSTEXTSCREENSIZE','SYSVOLUMELABEL','SYSWAITEVENTSEM',
  'SYSWAITNAMEDPIPE','SYSWINVER','THEN','TIME','TRACE',
  'TRANSLATE','TRUNC','VALUE','VAR','VERIFY','WORD',
  'WORDINDEX','WORDLENGTH','WORDPOS','WORDS','XRANGE',
  'X2B','X2C','X2D',
  { Instructions de controle ajoutees apres la table historique afin de ne
    pas modifier les numeros encore utilises par l'ancien moteur. }
  'DO','ELSE','END','EXPOSE','ITERATE','LEAVE','NAME','NOP','NUMERIC',
  'OTHERWISE','SIGNAL','WHEN'
 );

 MaxLine=1024;

Type
 StrPointer=^String;

Var
 Terminated:Boolean;
 ProgramExitRequested:Boolean;
 ProgramExitCode:Integer;
 CurrCommand:String;
 FileName,CurrLine:String;
 PA:Array[1..MaxLine] of StrPointer;
 CurrLinePtr,NumberLine:Integer;
 CurrNumberLine:Integer;
 I:Integer;
 CurrPos:Byte;

Type
 RexxValue=Record
  Text:String;
  Number:Real;
  IsNumber:Boolean;
 End;
 PRexxVariable=^RexxVariable;
 RexxVariable=Record
  Name:String[64];
  Value:String;
  Next:PRexxVariable;
 End;
 PExposedVariable=^ExposedVariable;
 ExposedVariable=Record
  Name:String[64];
  Value:String;
  Next:PExposedVariable;
 End;
 PLocalEnvironment=^LocalEnvironment;
 LocalEnvironment=Record
  DirectoryName:String;
  Next:PLocalEnvironment;
 End;
 PRexxQueueEntry=^RexxQueueEntry;
 RexxQueueEntry=Record
  Value:String;
  Next:PRexxQueueEntry;
 End;

Var
 Variables:PRexxVariable;
 ExprText:String;
 ExprPos:Integer;

Const
 MaxRoutineArgs=16;

Var
 InvokeArgs:Array[1..MaxRoutineArgs]of String;
 InvokeArgCount:Integer;
 CurrentArgs:Array[1..MaxRoutineArgs]of String;
 CurrentArgCount:Integer;
 InitialArgs:Array[1..MaxRoutineArgs]of String;
 InitialArgCount:Integer;
 RoutineReturning:Boolean;
 RoutineResult:String;
 RoutineDepth:Integer;
 NumericDigitsValue:Integer;
 NumericFuzzValue:Integer;
 NumericFormValue:String[16];
 SignalTargetLine:Integer;
 SignalHalt,SignalNoValue,SignalError,SignalSyntax:Boolean;
 SignalHaltName,SignalNoValueName,SignalErrorName,SignalSyntaxName:String[64];
 CurrentConditionName:String[16];
 CurrentConditionDescription:String;
 CurrentConditionInstruction:String[8];
 CurrentConditionStatus:String[8];
 CurrentAddress,PreviousAddress:String[64];
 CurrentOptions:String;
 CurrentTraceSetting:String[2];
 TimeElapsedStart:Real;
 CharInNames:Array[1..MaxRoutineArgs]of String;
 CharInPositions:Array[1..MaxRoutineArgs]of LongInt;
 CharInStreamCount:Integer;
 CharOutNames:Array[1..MaxRoutineArgs]of String;
 CharOutPositions:Array[1..MaxRoutineArgs]of LongInt;
 CharOutStreamCount:Integer;
 LocalEnvironments:PLocalEnvironment;
 RexxQueueHead,RexxQueueTail:PRexxQueueEntry;
 RexxQueueCount:LongInt;

Procedure PushQueue(Value:String);
Var Entry:PRexxQueueEntry;
Begin
 New(Entry);Entry^.Value:=Value;Entry^.Next:=RexxQueueHead;
 RexxQueueHead:=Entry;
 If RexxQueueTail=Nil Then RexxQueueTail:=Entry;
 Inc(RexxQueueCount);
End;

Procedure AppendQueue(Value:String);
Var Entry:PRexxQueueEntry;
Begin
 New(Entry);Entry^.Value:=Value;Entry^.Next:=Nil;
 If RexxQueueTail=Nil Then RexxQueueHead:=Entry
  Else RexxQueueTail^.Next:=Entry;
 RexxQueueTail:=Entry;Inc(RexxQueueCount);
End;

Procedure PullQueue(Var Value:String;Var Found:Boolean);
Var Entry:PRexxQueueEntry;
Begin
 Found:=RexxQueueHead<>Nil;
 If Not Found Then Begin Value:='';Exit;End;
 Entry:=RexxQueueHead;Value:=Entry^.Value;
 RexxQueueHead:=Entry^.Next;
 If RexxQueueHead=Nil Then RexxQueueTail:=Nil;
 Dispose(Entry);Dec(RexxQueueCount);
End;

Procedure FreeQueue;
Var Entry:PRexxQueueEntry;
Begin
 While RexxQueueHead<>Nil Do Begin
  Entry:=RexxQueueHead;RexxQueueHead:=RexxQueueHead^.Next;Dispose(Entry);
 End;
 RexxQueueTail:=Nil;RexxQueueCount:=0;
End;

Function LTrim(S:String):String;
Var
 I:Integer;
Begin
 I:=1;
 While(I<=Length(s)) and (S[I] in [#9,' ']) do Inc(I);
 Delete(S,1,I-1);
 LTrim:=S;
End;

Function StrToUpper(S:String):String;
Var
 I:Byte;
Begin
 For I:=1 to Length(S)do Begin
  If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

 { Traitement de la liste }
Function AddLine(S:String):Boolean;
Var
 P:StrPointer;
Begin
 If NumberLine>=MaxLine Then Begin
  AddLine:=False;
  Exit;
 End;
 Inc(NumberLine);
 GetMem(P,Length(S)+1);
 P^:=S;
 PA[NumberLine]:=P;
 AddLine:=True;
End;

Function IsStringValue:Boolean;Begin
 IsStringValue:=False;
 If CurrLine[CurrPos]in['''','"']Then Begin
  IsStringValue:=True;
 End;
End;

Function ExtractCommand:Byte;
Var
 I:Byte;
Begin
 ExtractCommand:=255;
 CurrCommand:='';
 For I:=CurrPos to Length(CurrLine)do Begin
  If Not(CurrLine[I]in['A'..'Z','a'..'z','_'])Then Begin
   CurrCommand:=StrToUpper(Copy(CurrLine,CurrPos,I-CurrPos));
   CurrPos:=I;
   Break;
  End;
 End;
 If CurrCommand=''Then Begin
  CurrCommand:=StrToUpper(Copy(CurrLine,CurrPos,255));
  CurrPos:=Length(CurrLine)+1;
 End;
 For I:=Low(CommandList)to High(CommandList)do Begin
  If CurrCommand=CommandList[I]Then Begin
   ExtractCommand:=I;
   Exit;
  End;
 End;
End;

Function GetStringValue:String;
Var
 J:Integer;
 _Result:Real;
 FunctionFound:Boolean;
 S,VarName:String;
Begin
 GetStringValue:='';
 S:='';
 If CurrLine[CurrPos]=''''Then Begin
  Inc(CurrPos);
  While(CurrLine[CurrPos]<>'''')and(CurrPos<=Length(CurrLine))do Begin
   S:=S+CurrLine[CurrPos];
   Inc(CurrPos);
  End;
  If CurrLine[CurrPos]=''''Then Inc(CurrPos);
 End
  Else
 If CurrLine[CurrPos]='"'Then Begin
  Inc(CurrPos);
  While(CurrLine[CurrPos]<>'"')and(CurrPos<=Length(CurrLine))do Begin
   S:=S+CurrLine[CurrPos];
   Inc(CurrPos);
  End;
  If CurrLine[CurrPos]='"'Then Inc(CurrPos);
 End;
 GetStringValue:=S;
End;

Procedure SkipSpace;Begin
 While(CurrLine[CurrPos]in[' '])and(CurrPos<Length(CurrLine))do Inc(CurrPos);
End;


Procedure SayCommand;Begin
 SkipSpace;
 If IsStringValue Then Begin
  RxSay(GetStringValue);
 End;
End;

{ -----------------------------------------------------------------
  Noyau REXX executable. L'ancien RunLine ci-dessus est conserve pour
  documenter la table historique, mais ce moteur prend en charge les
  expressions, variables et structures de controle reelles. }

Function RTrim(S:String):String;
Begin
 While(Length(S)>0)and(S[Length(S)]in[' ',#9])do Delete(S,Length(S),1);
 RTrim:=S;
End;

Function Clean(S:String):String;Begin Clean:=RTrim(LTrim(S));End;

{ Lecture du programme. PMREXX prepare le source avant de le confier au
  moteur, qui travaille ligne par ligne :
   - les commentaires sont retires, meme sur plusieurs lignes ou imbriques ;
   - une virgule en fin de ligne continue la clause sur la ligne suivante ;
   - le point-virgule separe deux clauses (une ligne chacune) ;
   - une etiquette suivie d'une instruction (ex. "carre: procedure") est
     placee seule sur sa ligne.
  Les chaines entre apostrophes ou guillemets ne sont jamais decoupees. }

Var
 SrcDepth:Integer;
 SrcClause:String;
 SrcFull:Boolean;

Procedure SrcAdd(S:String);
Begin
 If Not SrcFull Then If Not AddLine(S)Then SrcFull:=True;
End;

Procedure SrcEmit(C:String);
Var P,K:Integer;T:String;
Begin
 T:=Clean(C);
 P:=1;
 While(P<=Length(T))and(T[P]in['A'..'Z','a'..'z','0'..'9','_','.','!','?','@','#','$'])Do Inc(P);
 K:=P;
 While(K<=Length(T))and(T[K]in[' ',#9])Do Inc(K);
 If(P>1)and(K<=Length(T))and(T[K]=':')and(K<Length(T))Then Begin
  SrcAdd(Copy(T,1,P-1)+':');
  SrcAdd(Clean(Copy(T,K+1,255)));
 End
  Else
 SrcAdd(T);
End;

Procedure SrcLine(S:String);
Var J:Integer;C,Q:Char;Cur,T:String;
Begin
 Cur:=SrcClause;SrcClause:='';Q:=#0;J:=1;
 While J<=Length(S)Do Begin
  C:=S[J];
  If SrcDepth>0Then Begin
   If(C='*')and(J<Length(S))and(S[J+1]='/')Then Begin
    Dec(SrcDepth);Inc(J);
    If SrcDepth=0Then Cur:=Cur+' ';
   End
    Else
   If(C='/')and(J<Length(S))and(S[J+1]='*')Then Begin
    Inc(SrcDepth);Inc(J);
   End;
  End
   Else
  If Q<>#0Then Begin
   Cur:=Cur+C;
   If C=Q Then Q:=#0;
  End
   Else
  If(C='/')and(J<Length(S))and(S[J+1]='*')Then Begin
   Inc(SrcDepth);Inc(J);
  End
   Else
  If(C='''')or(C='"')Then Begin
   Q:=C;Cur:=Cur+C;
  End
   Else
  If C=';'Then Begin
   SrcEmit(Cur);Cur:='';
  End
   Else
  Cur:=Cur+C;
  Inc(J);
 End;
 T:=RTrim(Cur);
 If SrcDepth>0Then Begin
  { le commentaire continue : la clause reprend apres lui }
  SrcClause:=Cur;SrcAdd('');
 End
  Else
 If(Q=#0)and(Length(T)>0)and(T[Length(T)]=',')Then Begin
  SrcClause:=Copy(T,1,Length(T)-1)+' ';SrcAdd('');
 End
  Else
 SrcEmit(Cur);
End;

Procedure LoadCommand;
Var
 FileLoad:Text;
 S:String;
Begin
 SrcDepth:=0;SrcClause:='';SrcFull:=False;
 If FileName<>''Then Begin
  {$I-}Assign(FileLoad,FileName);
  Reset(FileLoad);{$I+}
  If IoResult<>0Then Begin
   RxErr('Fichier introuvable : '+FileName);
   Exit;
  End;
  While Not EOF(FileLoad)and Not SrcFull do Begin
   ReadLn(FileLoad,S);
   SrcLine(S);
  End;
  If Clean(SrcClause)<>''Then SrcEmit(SrcClause);
  Close(FileLoad);
  If SrcFull Then RxErr('Manque de m'#130'moire (programme trop long)');
 End
  Else
 RxErr('Nom du fichier absent');
End;

Function NormalizeRexxNumber(S:String):String;
Var J:Integer;R:String;
Begin
 S:=Clean(S);R:='';
 If(Length(S)>0)and(S[1]in['+','-'])Then Begin
  R:=S[1];J:=2;
  While(J<=Length(S))and(S[J]in[' ',#9])Do Inc(J);
  R:=R+Copy(S,J,255);
 End Else R:=S;
 NormalizeRexxNumber:=R;
End;

Function NumToText(N:Real):String;
Var S:String;
Begin
 If Abs(N-Round(N))<0.000000001Then Str(Round(N),S)
 Else Begin Str(N:0:8,S);While(System.Pos('.',S)>0)and(S[Length(S)]='0')do Delete(S,Length(S),1);End;
 NumToText:=Clean(S);
End;

Procedure RVText(S:String;Var V:RexxValue);
Var C:Integer;
Begin V.Text:=S;Val(NormalizeRexxNumber(S),V.Number,C);V.IsNumber:=C=0;
 If Not V.IsNumber Then V.Number:=0;End;
Procedure RVNum(N:Real;Var V:RexxValue);
Begin V.Number:=N;V.IsNumber:=True;V.Text:=NumToText(N);End;

Procedure SourceLineValue(LineNumber:LongInt;NumberSpecified:Boolean;
 Var ResultValue:RexxValue);
Begin
 If Not NumberSpecified Then Begin
  RVNum(NumberLine,ResultValue);
  Exit;
 End;
 If(LineNumber<1)or(LineNumber>NumberLine)Then
  RVText('',ResultValue)
 Else RVText(PA[LineNumber]^,ResultValue);
End;

Procedure RandomValue(MinimumValue,MaximumValue,SeedValue:RexxValue;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var LowValue,HighValue,GeneratedValue:LongInt;IntervalSize:Real;
Begin
 Case ArgumentCount Of
  0:Begin LowValue:=0;HighValue:=999;End;
  1:Begin LowValue:=0;HighValue:=System.Trunc(MinimumValue.Number);End;
 Else Begin
  LowValue:=System.Trunc(MinimumValue.Number);
  HighValue:=System.Trunc(MaximumValue.Number);
 End;
 End;
 If ArgumentCount>2Then RandSeed:=System.Trunc(SeedValue.Number);
 { Un intervalle inverse est invalide en REXX. Le moteur ne possede pas
   encore de mecanisme d'exception pour les appels incorrects: retourner
   zero evite ici un debordement ou une valeur hors intervalle. }
 If HighValue<LowValue Then Begin RVNum(0,ResultValue);Exit;End;
 IntervalSize:=HighValue-LowValue+1.0;
 GeneratedValue:=LowValue+System.Trunc(System.Random*IntervalSize);
 If GeneratedValue>HighValue Then GeneratedValue:=HighValue;
 RVNum(GeneratedValue,ResultValue);
End;

Function VarFind(Head:PRexxVariable;N:String):PRexxVariable;
Var P:PRexxVariable;
Begin
 N:=StrToUpper(N);
 P:=Head;
 While P<>Nil Do Begin
  If P^.Name=N Then Begin VarFind:=P;Exit;End;
  P:=P^.Next;
 End;
 VarFind:=Nil;
End;

Procedure VarGet(N:String;Var ResultValue:RexxValue);
Var P:PRexxVariable;
Begin
 P:=VarFind(Variables,N);
 If P=Nil Then RVText(StrToUpper(N),ResultValue)
        Else RVText(P^.Value,ResultValue);
End;

Procedure VarSet(N,S:String);
Var P:PRexxVariable;
Begin
 N:=StrToUpper(Clean(N));
 P:=VarFind(Variables,N);
 If P=Nil Then Begin
  New(P);P^.Name:=N;P^.Value:='';P^.Next:=Variables;Variables:=P;
 End;
 P^.Value:=S;
End;

Procedure SymbolValue(SymbolName:String;Var ResultValue:RexxValue);
Var J:Integer;ValidSymbol,VariableSymbol:Boolean;
Begin
 SymbolName:=Clean(SymbolName);ValidSymbol:=SymbolName<>'';
 For J:=1 To Length(SymbolName)Do
  If Not(SymbolName[J]in['a'..'z','A'..'Z','0'..'9','.','!','?',
   '_','#','$','@'])Then ValidSymbol:=False;
 If Not ValidSymbol Then Begin RVText('BAD',ResultValue);Exit;End;
 VariableSymbol:=Not(SymbolName[1]in['0'..'9','.']);
 If VariableSymbol and(VarFind(Variables,SymbolName)<>Nil)Then
  RVText('VAR',ResultValue)
 Else RVText('LIT',ResultValue);
End;

Procedure ValueFunction(VariableName,NewValue,Selector:String;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var SelectorName:String;
Begin
 If ArgumentCount<1Then Begin RVText('',ResultValue);Exit;End;
 SelectorName:=StrToUpper(Clean(Selector));
 If(ArgumentCount>2)and(SelectorName<>'')Then Begin
  If(SelectorName='ENVIRONMENT')or(SelectorName='OS2ENVIRONMENT')or
    (SelectorName='DOSENVIRONMENT')or(SelectorName='SYSTEM')Then
   RVText(RxGetEnv(StrToUpper(Clean(VariableName))),ResultValue)
  Else RVText('',ResultValue);
  Exit;
 End;
 VarGet(VariableName,ResultValue);
 If ArgumentCount>1Then VarSet(VariableName,NewValue);
End;

Procedure FreeVariables(Var Head:PRexxVariable);
Var P:PRexxVariable;
Begin
 While Head<>Nil Do Begin P:=Head;Head:=Head^.Next;Dispose(P);End;
End;

Procedure ESkip;Begin
 While(ExprPos<=Length(ExprText))and(ExprText[ExprPos]in[' ',#9])do Inc(ExprPos);
End;

Procedure ECompare(Var ResultValue:RexxValue);Forward;
Function FindRoutineLabel(Name:String):Integer;Forward;
Function CallRoutine(Name:String):String;Forward;
Function CommandIndex(N:String):Integer;Forward;
Function Truth(V:RexxValue):Boolean;Forward;

Procedure FunctionNotImplemented(FunctionByte:Byte;Var ResultValue:RexxValue);
Begin
 RxErr('Fonction non impl'#130'ment'#130'e : '+CommandList[FunctionByte]);
 RVText(CommandList[FunctionByte],ResultValue);
End;

Function BinaryToHex(BinaryText:String):String;
Const HexDigits:Array[0..15]of Char='0123456789ABCDEF';
Var
 Bits,ResultText:String;J,DigitValue,BitCount:Integer;
Begin
 Bits:='';
 For J:=1 To Length(BinaryText)Do Begin
  If BinaryText[J]in['0','1']Then Bits:=Bits+BinaryText[J]
  Else If Not(BinaryText[J]in[' ',#9])Then Begin
   RxErr('B2X : caract'#138're binaire invalide : '+BinaryText[J]);BinaryToHex:='';Exit;
  End;
 End;
 If Bits=''Then Begin BinaryToHex:='';Exit;End;
 While(Length(Bits)mod 4)<>0Do Bits:='0'+Bits;
 ResultText:='';J:=1;
 While J<=Length(Bits)Do Begin
  DigitValue:=0;
  For BitCount:=0 To 3 Do Begin
   DigitValue:=DigitValue*2;
   If Bits[J+BitCount]='1'Then Inc(DigitValue);
  End;
  ResultText:=ResultText+HexDigits[DigitValue];Inc(J,4);
 End;
 BinaryToHex:=ResultText;
End;

Function HexToBinary(HexText:String):String;
Var J,DigitValue,BitValue:Integer;HexCharacter:Char;ResultText:String;
Begin
 ResultText:='';
 For J:=1 To Length(HexText)Do Begin
  HexCharacter:=UpCase(HexText[J]);
  If HexCharacter in['0'..'9']Then DigitValue:=Ord(HexCharacter)-Ord('0')
  Else If HexCharacter in['A'..'F']Then
   DigitValue:=Ord(HexCharacter)-Ord('A')+10
  Else If HexCharacter in[' ',#9]Then Continue
  Else Begin
   RxErr('X2B : caract'#138're hexad'#130'cimal invalide : '+HexText[J]);
   HexToBinary:='';
   Exit;
  End;
  { Chaque chiffre exige quatre caracteres. Ne jamais produire un groupe
    partiel lorsque la limite des String Turbo Pascal est atteinte. }
  If Length(ResultText)>251Then Break;
  BitValue:=8;
  While BitValue>0Do Begin
   If(DigitValue and BitValue)<>0Then ResultText:=ResultText+'1'
   Else ResultText:=ResultText+'0';
   BitValue:=BitValue div 2;
  End;
 End;
 HexToBinary:=ResultText;
End;

Function HexNibbleValue(HexCharacter:Char):Integer;
Begin
 HexCharacter:=UpCase(HexCharacter);
 If HexCharacter in['0'..'9']Then
  HexNibbleValue:=Ord(HexCharacter)-Ord('0')
 Else If HexCharacter in['A'..'F']Then
  HexNibbleValue:=Ord(HexCharacter)-Ord('A')+10
 Else HexNibbleValue:=-1;
End;

Function HexToCharacter(HexText:String):String;
Var J,DigitsInGroup,HighNibble,LowNibble:Integer;
 HexDigitsText,ResultText:String;LastWasBlank:Boolean;
Begin
 HexDigitsText:='';DigitsInGroup:=0;LastWasBlank:=False;
 For J:=1 To Length(HexText)Do Begin
  If HexNibbleValue(HexText[J])>=0Then Begin
   HexDigitsText:=HexDigitsText+HexText[J];
   Inc(DigitsInGroup);LastWasBlank:=False;
  End Else If HexText[J]in[' ',#9]Then Begin
   If(DigitsInGroup=0)and(Length(HexDigitsText)=0)Then Begin
    RxErr('X2C : espace hexad'#130'cimal mal plac'#130);HexToCharacter:='';Exit;
   End;
   If(DigitsInGroup mod 2)<>0Then Begin
    RxErr('X2C : espace hors d''une fronti'#138're d''octet');HexToCharacter:='';Exit;
   End;
   DigitsInGroup:=0;LastWasBlank:=True;
  End Else Begin
   RxErr('X2C : caract'#138're hexad'#130'cimal invalide : '+HexText[J]);
   HexToCharacter:='';Exit;
  End;
 End;
 If LastWasBlank Then Begin
  RxErr('X2C : espace hexad'#130'cimal final');HexToCharacter:='';Exit;
 End;
 If HexDigitsText=''Then Begin HexToCharacter:='';Exit;End;
 If(Length(HexDigitsText)mod 2)<>0Then HexDigitsText:='0'+HexDigitsText;
 ResultText:='';J:=1;
 While J<=Length(HexDigitsText)Do Begin
  HighNibble:=HexNibbleValue(HexDigitsText[J]);
  LowNibble:=HexNibbleValue(HexDigitsText[J+1]);
  ResultText:=ResultText+Chr(HighNibble*16+LowNibble);
  Inc(J,2);
 End;
 HexToCharacter:=ResultText;
End;

Procedure HexToDecimal(HexText:String;RequestedDigits:LongInt;
 DigitsSpecified:Boolean;Var ResultValue:RexxValue);
Var J,DigitsInGroup,OriginalLength,FirstDigit,UsedDigits:Integer;
 DigitValue:Integer;DecimalValue,SignValue:Real;
 HexDigitsText:String;LastWasBlank:Boolean;
Begin
 HexDigitsText:='';DigitsInGroup:=0;LastWasBlank:=False;
 For J:=1 To Length(HexText)Do Begin
  If HexNibbleValue(HexText[J])>=0Then Begin
   HexDigitsText:=HexDigitsText+HexText[J];
   Inc(DigitsInGroup);LastWasBlank:=False;
  End Else If HexText[J]in[' ',#9]Then Begin
   If(DigitsInGroup=0)and(Length(HexDigitsText)=0)Then Begin
    RVNum(0,ResultValue);Exit;
   End;
   If(DigitsInGroup mod 2)<>0Then Begin RVNum(0,ResultValue);Exit;End;
   DigitsInGroup:=0;LastWasBlank:=True;
  End Else Begin RVNum(0,ResultValue);Exit;End;
 End;
 If LastWasBlank Then Begin RVNum(0,ResultValue);Exit;End;
 OriginalLength:=Length(HexDigitsText);
 If OriginalLength=0Then Begin RVNum(0,ResultValue);Exit;End;
 If DigitsSpecified Then Begin
  If RequestedDigits<=0Then Begin RVNum(0,ResultValue);Exit;End;
  If RequestedDigits<OriginalLength Then
   FirstDigit:=OriginalLength-RequestedDigits+1
  Else FirstDigit:=1;
 End Else FirstDigit:=1;
 UsedDigits:=OriginalLength-FirstDigit+1;
 { Le type Real de Turbo Pascal deborde au-dela d'environ 31 chiffres
   hexadecimaux. Ne pas laisser une conversion invalide lever l'erreur 205. }
 If UsedDigits>31Then Begin
  RxErr('X2D : valeur trop grande');
  RVNum(0,ResultValue);Exit;
 End;
 DecimalValue:=0;
 For J:=FirstDigit To OriginalLength Do Begin
  DigitValue:=HexNibbleValue(HexDigitsText[J]);
  DecimalValue:=DecimalValue*16.0+DigitValue;
 End;
 If DigitsSpecified and(RequestedDigits<=OriginalLength)and
   (HexNibbleValue(HexDigitsText[FirstDigit])>=8)Then Begin
  SignValue:=1;
  For J:=1 To RequestedDigits Do SignValue:=SignValue*16.0;
  DecimalValue:=DecimalValue-SignValue;
 End;
 RVNum(DecimalValue,ResultValue);
End;

Function CharacterToHex(SourceText:String):String;
Const HexDigits:Array[0..15]of Char='0123456789ABCDEF';
Var J,ByteValue:Integer;ResultText:String;
Begin
 ResultText:='';J:=1;
 { Deux caracteres sont produits par octet. Une String Turbo Pascal ne peut
   contenir que 255 caracteres, donc au plus 127 octets peuvent etre rendus
   sans couper une paire hexadecimale. }
 While(J<=Length(SourceText))and(Length(ResultText)<=253)Do Begin
  ByteValue:=Ord(SourceText[J]);
  ResultText:=ResultText+HexDigits[ByteValue div 16]+HexDigits[ByteValue mod 16];
  Inc(J);
 End;
 CharacterToHex:=ResultText;
End;

Procedure BeepSound(Frequency,Duration:LongInt;Var ResultValue:RexxValue);
Begin
 If Frequency<37Then Frequency:=37;
 If Frequency>32767Then Frequency:=32767;
 If Duration<0Then Duration:=0;
 If Duration>32767Then Duration:=32767;
 If Duration>0Then Begin
  RxBeep(Frequency,Duration);
 End;
 RVNum(0,ResultValue);
End;

Function BitAndText(LeftText,RightText,PadText:String;UsePad:Boolean):String;
Var J,ResultLength:Integer;LeftByte,RightByte,PadByte:Byte;ResultText:String;
Begin
 If UsePad Then Begin
  If PadText=''Then PadByte:=0 Else PadByte:=Ord(PadText[1]);
  If Length(LeftText)>Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End Else Begin
  PadByte:=0;
  If Length(LeftText)<Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End;
 ResultText:='';
 For J:=1 To ResultLength Do Begin
  If J<=Length(LeftText)Then LeftByte:=Ord(LeftText[J]) Else LeftByte:=PadByte;
  If J<=Length(RightText)Then RightByte:=Ord(RightText[J]) Else RightByte:=PadByte;
  ResultText:=ResultText+Chr(LeftByte and RightByte);
 End;
 BitAndText:=ResultText;
End;

Function BitOrText(LeftText,RightText,PadText:String;UsePad:Boolean):String;
Var J,ResultLength:Integer;LeftByte,RightByte,PadByte:Byte;ResultText:String;
Begin
 If UsePad Then Begin
  If PadText=''Then PadByte:=0 Else PadByte:=Ord(PadText[1]);
  If Length(LeftText)>Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End Else Begin
  PadByte:=0;
  If Length(LeftText)<Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End;
 ResultText:='';
 For J:=1 To ResultLength Do Begin
  If J<=Length(LeftText)Then LeftByte:=Ord(LeftText[J]) Else LeftByte:=PadByte;
  If J<=Length(RightText)Then RightByte:=Ord(RightText[J]) Else RightByte:=PadByte;
  ResultText:=ResultText+Chr(LeftByte or RightByte);
 End;
 BitOrText:=ResultText;
End;

Function BitXorText(LeftText,RightText,PadText:String;UsePad:Boolean):String;
Var J,ResultLength:Integer;LeftByte,RightByte,PadByte:Byte;ResultText:String;
Begin
 If UsePad Then Begin
  If PadText=''Then PadByte:=0 Else PadByte:=Ord(PadText[1]);
  If Length(LeftText)>Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End Else Begin
  PadByte:=0;
  If Length(LeftText)<Length(RightText)Then ResultLength:=Length(LeftText) Else ResultLength:=Length(RightText);
 End;
 ResultText:='';
 For J:=1 To ResultLength Do Begin
  If J<=Length(LeftText)Then LeftByte:=Ord(LeftText[J]) Else LeftByte:=PadByte;
  If J<=Length(RightText)Then RightByte:=Ord(RightText[J]) Else RightByte:=PadByte;
  ResultText:=ResultText+Chr(LeftByte xor RightByte);
 End;
 BitXorText:=ResultText;
End;

Function RepeatCharacter(C:Char;Count:Integer):String;
Var J:Integer;S:String;
Begin
 S:='';For J:=1 To Count Do S:=S+C;RepeatCharacter:=S;
End;

Function ChangeString(Needle,SourceText,Replacement:String):String;
Var P:Integer;ResultText,RemainingText:String;
Begin
 If Needle=''Then Begin ChangeString:=SourceText;Exit;End;
 ResultText:='';RemainingText:=SourceText;
 P:=System.Pos(Needle,RemainingText);
 While P>0Do Begin
  ResultText:=ResultText+Copy(RemainingText,1,P-1)+Replacement;
  Delete(RemainingText,1,P+Length(Needle)-1);
  P:=System.Pos(Needle,RemainingText);
 End;
 ChangeString:=ResultText+RemainingText;
End;

Function CompareText(LeftText,RightText,PadText:String):Integer;
Var J,CompareLength:Integer;LeftChar,RightChar,PadChar:Char;
Begin
 If PadText=''Then PadChar:=' ' Else PadChar:=PadText[1];
 If Length(LeftText)>Length(RightText)Then CompareLength:=Length(LeftText)
  Else CompareLength:=Length(RightText);
 For J:=1 To CompareLength Do Begin
  If J<=Length(LeftText)Then LeftChar:=LeftText[J] Else LeftChar:=PadChar;
  If J<=Length(RightText)Then RightChar:=RightText[J] Else RightChar:=PadChar;
  If LeftChar<>RightChar Then Begin CompareText:=J;Exit;End;
 End;
 CompareText:=0;
End;

Procedure ConditionValue(OptionText:String;Var ResultValue:RexxValue);
Var OptionCode:Char;
Begin
 { CONDITION ne decrit que la condition qui a effectivement transfere le
   controle au gestionnaire courant. Armer un piege avec SIGNAL ON ne suffit
   donc pas a creer une condition. }
 If CurrentConditionName=''Then Begin
  RVText('',ResultValue);Exit;
 End;
 OptionText:=StrToUpper(Clean(OptionText));
 If OptionText=''Then OptionCode:='I'Else OptionCode:=OptionText[1];
 Case OptionCode Of
  'C':RVText(CurrentConditionName,ResultValue);
  'D':RVText(CurrentConditionDescription,ResultValue);
  'I':RVText(CurrentConditionInstruction,ResultValue);
  'S':RVText(CurrentConditionStatus,ResultValue);
 Else
  RVText('',ResultValue);
 End;
End;

Function CopiesText(SourceText:String;Count:LongInt):String;
Var ResultText:String;
Begin
 ResultText:='';
 If(Count<=0)or(SourceText='')Then Begin CopiesText:=ResultText;Exit;End;
 { Une String Turbo Pascal est limitee a 255 caracteres. On construit donc
   autant de copies completes que le type de retour peut en contenir. }
 While(Count>0)and(Length(ResultText)+Length(SourceText)<=255)Do Begin
  ResultText:=ResultText+SourceText;Dec(Count);
 End;
 CopiesText:=ResultText;
End;

Function CountStringOccurrences(Needle,SourceText:String):LongInt;
Var MatchPosition:Integer;OccurrenceCount:LongInt;
Begin
 OccurrenceCount:=0;
 If Needle=''Then Begin CountStringOccurrences:=0;Exit;End;
 MatchPosition:=System.Pos(Needle,SourceText);
 While MatchPosition>0Do Begin
  Inc(OccurrenceCount);
  { La recherche reprend apres toute l'occurrence trouvee: les occurrences
    qui se chevauchent ne sont pas comptees par COUNTSTR. }
  Delete(SourceText,1,MatchPosition+Length(Needle)-1);
  MatchPosition:=System.Pos(Needle,SourceText);
 End;
 CountStringOccurrences:=OccurrenceCount;
End;

Function ReverseText(SourceText:String):String;
Var LeftIndex,RightIndex:Integer;TemporaryCharacter:Char;
Begin
 LeftIndex:=1;RightIndex:=Length(SourceText);
 While LeftIndex<RightIndex Do Begin
  TemporaryCharacter:=SourceText[LeftIndex];
  SourceText[LeftIndex]:=SourceText[RightIndex];
  SourceText[RightIndex]:=TemporaryCharacter;
  Inc(LeftIndex);Dec(RightIndex);
 End;
 ReverseText:=SourceText;
End;

Procedure CharacterToDecimal(SourceText:String;CharacterCount:LongInt;
 CountSpecified:Boolean;Var ResultValue:RexxValue);
Var J,FirstCharacter:Integer;DecimalValue,SignValue:Real;
Begin
 If SourceText=''Then Begin RVNum(0,ResultValue);Exit;End;
 If CountSpecified Then Begin
  If CharacterCount<=0Then Begin RVNum(0,ResultValue);Exit;End;
  If CharacterCount<Length(SourceText)Then
   FirstCharacter:=Length(SourceText)-CharacterCount+1
  Else FirstCharacter:=1;
 End Else FirstCharacter:=1;
 DecimalValue:=0;
 For J:=FirstCharacter To Length(SourceText)Do
  DecimalValue:=DecimalValue*256+Ord(SourceText[J]);
 If CountSpecified Then Begin
  { Lorsque N depasse la longueur, le remplissage a gauche est fait avec
    des octets nuls: la valeur reste donc positive. }
  If CharacterCount<=Length(SourceText)Then
   If Ord(SourceText[FirstCharacter])>=128Then Begin
    SignValue:=1;
    For J:=1 To CharacterCount Do SignValue:=SignValue*256;
    DecimalValue:=DecimalValue-SignValue;
   End;
 End;
 RVNum(DecimalValue,ResultValue);
End;

Function DecimalToCharacter(NumberValue,CharacterCount:LongInt;
 CountSpecified:Boolean):String;
Var ResultText:String;ByteValue:Integer;
Begin
 ResultText:='';
 If CountSpecified Then Begin
  If CharacterCount<=0Then Begin DecimalToCharacter:='';Exit;End;
  If CharacterCount>255Then CharacterCount:=255;
  While CharacterCount>0Do Begin
   ByteValue:=NumberValue mod 256;
   If ByteValue<0Then Inc(ByteValue,256);
   ResultText:=Chr(ByteValue)+ResultText;
   NumberValue:=(NumberValue-ByteValue)div 256;
   Dec(CharacterCount);
  End;
 End Else Begin
  { Sans longueur, REXX choisit la representation non signee minimale. }
  If NumberValue<=0Then Begin DecimalToCharacter:='';Exit;End;
  While NumberValue>0Do Begin
   ByteValue:=NumberValue mod 256;
   ResultText:=Chr(ByteValue)+ResultText;
   NumberValue:=NumberValue div 256;
  End;
 End;
 DecimalToCharacter:=ResultText;
End;

Function DecimalToHex(NumberValue,HexLength:LongInt;
 LengthSpecified:Boolean):String;
Const HexDigits:Array[0..15]of Char='0123456789ABCDEF';
Var ResultText:String;DigitValue:Integer;
Begin
 ResultText:='';
 If LengthSpecified Then Begin
  If HexLength<=0Then Begin DecimalToHex:='';Exit;End;
  If HexLength>255Then HexLength:=255;
  While HexLength>0Do Begin
   DigitValue:=NumberValue mod 16;
   If DigitValue<0Then Inc(DigitValue,16);
   ResultText:=HexDigits[DigitValue]+ResultText;
   NumberValue:=(NumberValue-DigitValue)div 16;
   Dec(HexLength);
  End;
 End Else Begin
  If NumberValue=0Then Begin DecimalToHex:='0';Exit;End;
  If NumberValue<0Then Begin DecimalToHex:='';Exit;End;
  While NumberValue>0Do Begin
   DigitValue:=NumberValue mod 16;
   ResultText:=HexDigits[DigitValue]+ResultText;
   NumberValue:=NumberValue div 16;
  End;
 End;
 DecimalToHex:=ResultText;
End;

Function IsRexxNumber(SourceText:String;Var NumberValue:Real):Boolean;
Var ErrorPosition:Integer;
Begin
 SourceText:=NormalizeRexxNumber(SourceText);
 If SourceText=''Then Begin IsRexxNumber:=False;Exit;End;
 Val(SourceText,NumberValue,ErrorPosition);
 IsRexxNumber:=ErrorPosition=0;
End;

Procedure DataTypeValue(SourceText,TypeText:String;TypeSpecified:Boolean;
 Var ResultValue:RexxValue);
Var J,DigitsInGroup,WholeDigits:Integer;TypeCode:Char;Matches,SeenBlank:Boolean;
 NumberValue,AbsoluteWhole:Real;
Begin
 If Not TypeSpecified Then Begin
  If IsRexxNumber(SourceText,NumberValue)Then RVText('NUM',ResultValue)
  Else RVText('CHAR',ResultValue);
  Exit;
 End;
 TypeText:=StrToUpper(Clean(TypeText));
 If TypeText=''Then Begin RVNum(0,ResultValue);Exit;End;
 TypeCode:=TypeText[1];Matches:=SourceText<>'';
 Case TypeCode Of
  'A':For J:=1 To Length(SourceText)Do
       If Not(SourceText[J]in['a'..'z','A'..'Z','0'..'9'])Then Matches:=False;
  'B':For J:=1 To Length(SourceText)Do
       If Not(SourceText[J]in['0','1'])Then Matches:=False;
  'C','D':Matches:=False; { Les jeux DBCS ne sont pas geres par ce moteur. }
  'L':For J:=1 To Length(SourceText)Do If Not(SourceText[J]in['a'..'z'])Then Matches:=False;
  'M':For J:=1 To Length(SourceText)Do
       If Not(SourceText[J]in['a'..'z','A'..'Z'])Then Matches:=False;
  'N':Matches:=IsRexxNumber(SourceText,NumberValue);
  'S':For J:=1 To Length(SourceText)Do
       If Not(SourceText[J]in['a'..'z','A'..'Z','0'..'9','.','!','?',
        '_','#','$','@'])Then Matches:=False;
  'U':For J:=1 To Length(SourceText)Do If Not(SourceText[J]in['A'..'Z'])Then Matches:=False;
  'W':Begin
       Matches:=IsRexxNumber(SourceText,NumberValue);
       If Matches Then Matches:=NumberValue=System.Trunc(NumberValue);
       If Matches Then Begin
        AbsoluteWhole:=Abs(NumberValue);WholeDigits:=1;
        While AbsoluteWhole>=10Do Begin AbsoluteWhole:=AbsoluteWhole/10;Inc(WholeDigits);End;
        Matches:=WholeDigits<=NumericDigitsValue;
       End;
      End;
  'X':Begin
       Matches:=True;DigitsInGroup:=0;SeenBlank:=False;
       For J:=1 To Length(SourceText)Do Begin
        If SourceText[J]=' 'Then Begin
         If DigitsInGroup>0Then Begin
          If SeenBlank and((DigitsInGroup mod 2)<>0)Then Matches:=False;
          DigitsInGroup:=0;SeenBlank:=True;
         End Else If Not SeenBlank Then Matches:=False;
        End Else Begin
         If Not(SourceText[J]in['0'..'9','a'..'f','A'..'F'])Then Matches:=False;
         Inc(DigitsInGroup);
        End;
       End;
       If(Length(SourceText)>0)and(DigitsInGroup=0)Then Matches:=False;
       If SeenBlank and((DigitsInGroup mod 2)<>0)Then Matches:=False;
      End;
 Else Matches:=False;
 End;
 If Matches Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);
End;

Function IsLeapYear(Year:Word):Boolean;
Begin
 IsLeapYear:=((Year mod 4)=0)and(((Year mod 100)<>0)or((Year mod 400)=0));
End;

Function DaysBeforeYear(Year:Word):LongInt;
Var PreviousYear:LongInt;
Begin
 PreviousYear:=Year-1;
 DaysBeforeYear:=PreviousYear*365+PreviousYear div 4-
  PreviousYear div 100+PreviousYear div 400;
End;

Function DayOfYearValue(Year,Month,Day:Word):Integer;
Const DaysPerMonth:Array[1..12]of Byte=(31,28,31,30,31,30,31,31,30,31,30,31);
Var J,ResultDay:Integer;
Begin
 ResultDay:=Day;
 For J:=1 To Month-1Do Begin
  Inc(ResultDay,DaysPerMonth[J]);
  If(J=2)and IsLeapYear(Year)Then Inc(ResultDay);
 End;
 DayOfYearValue:=ResultDay;
End;

Function PaddedNumber(Value,Width:Integer):String;
Var S:String;
Begin
 Str(Value,S);S:=Clean(S);
 While Length(S)<Width Do S:='0'+S;
 PaddedNumber:=S;
End;

Procedure DateValue(OptionText:String;Var ResultValue:RexxValue);
Const
 ShortMonth:Array[1..12]of String[3]=('Jan','Feb','Mar','Apr','May','Jun',
  'Jul','Aug','Sep','Oct','Nov','Dec');
 FullMonth:Array[1..12]of String[9]=('January','February','March','April',
  'May','June','July','August','September','October','November','December');
 WeekDayName:Array[1..7]of String[9]=('Monday','Tuesday','Wednesday',
  'Thursday','Friday','Saturday','Sunday');
Var Year,Month,Day,DosDayOfWeek:Word;OptionCode:Char;DayOfYear:Integer;
 BaseDays,CenturyDays:LongInt;S:String;
Begin
 GetDate(Year,Month,Day,DosDayOfWeek);
 OptionText:=StrToUpper(Clean(OptionText));
 If OptionText=''Then OptionCode:='N'Else OptionCode:=OptionText[1];
 DayOfYear:=DayOfYearValue(Year,Month,Day);
 BaseDays:=DaysBeforeYear(Year)+DayOfYear-1;
 Case OptionCode Of
  'B':RVNum(BaseDays,ResultValue);
  'C':Begin
       CenturyDays:=BaseDays-DaysBeforeYear((Year div 100)*100)+1;
       RVNum(CenturyDays,ResultValue);
      End;
  'D':RVNum(DayOfYear,ResultValue);
  'E':RVText(PaddedNumber(Day,2)+'/'+PaddedNumber(Month,2)+'/'+
       PaddedNumber(Year mod 100,2),ResultValue);
  'J':RVText(PaddedNumber(Year mod 100,2)+PaddedNumber(DayOfYear,3),ResultValue);
  'M':RVText(FullMonth[Month],ResultValue);
  'N':Begin Str(Day,S);S:=Clean(S);RVText(S+' '+ShortMonth[Month]+' '+
       PaddedNumber(Year,4),ResultValue);End;
  'O':RVText(PaddedNumber(Year mod 100,2)+'/'+PaddedNumber(Month,2)+'/'+
       PaddedNumber(Day,2),ResultValue);
  'S':RVText(PaddedNumber(Year,4)+PaddedNumber(Month,2)+PaddedNumber(Day,2),ResultValue);
  'U':RVText(PaddedNumber(Month,2)+'/'+PaddedNumber(Day,2)+'/'+
       PaddedNumber(Year mod 100,2),ResultValue);
  'W':RVText(WeekDayName[(BaseDays mod 7)+1],ResultValue);
 Else RVText('',ResultValue);
 End;
End;

Function DeleteStringPart(SourceText:String;StartPosition,DeleteLength:LongInt;
 LengthSpecified:Boolean):String;
Var DeleteCount:Integer;
Begin
 If(StartPosition<1)or(StartPosition>Length(SourceText))Then Begin
  DeleteStringPart:=SourceText;Exit;
 End;
 If LengthSpecified Then Begin
  If DeleteLength<=0Then Begin DeleteStringPart:=SourceText;Exit;End;
  If DeleteLength>255Then DeleteCount:=255 Else DeleteCount:=DeleteLength;
 End Else DeleteCount:=Length(SourceText)-StartPosition+1;
 Delete(SourceText,StartPosition,DeleteCount);
 DeleteStringPart:=SourceText;
End;

Function DeleteWords(SourceText:String;FirstWord,WordCount:LongInt;
 CountSpecified:Boolean):String;
Var Position,DeleteStart,WordsSeen:Integer;WordsToDelete:LongInt;
Begin
 If FirstWord<1Then Begin DeleteWords:=SourceText;Exit;End;
 If CountSpecified and(WordCount<=0)Then Begin DeleteWords:=SourceText;Exit;End;
 Position:=1;WordsSeen:=0;DeleteStart:=0;
 While Position<=Length(SourceText)Do Begin
  While(Position<=Length(SourceText))and(SourceText[Position]in[' ',#9])Do Inc(Position);
  If Position>Length(SourceText)Then Break;
  Inc(WordsSeen);
  If WordsSeen=FirstWord Then Begin DeleteStart:=Position;Break;End;
  While(Position<=Length(SourceText))and Not(SourceText[Position]in[' ',#9])Do Inc(Position);
 End;
 If DeleteStart=0Then Begin DeleteWords:=SourceText;Exit;End;
 If CountSpecified Then WordsToDelete:=WordCount Else WordsToDelete:=32767;
 Position:=DeleteStart;
 While(Position<=Length(SourceText))and(WordsToDelete>0)Do Begin
  While(Position<=Length(SourceText))and Not(SourceText[Position]in[' ',#9])Do Inc(Position);
  Dec(WordsToDelete);
  { Les blancs places apres le dernier mot supprime appartiennent eux aussi
    a la sous-chaine DELWORD. }
  While(Position<=Length(SourceText))and(SourceText[Position]in[' ',#9])Do Inc(Position);
 End;
 Delete(SourceText,DeleteStart,Position-DeleteStart);
 DeleteWords:=SourceText;
End;

Procedure DirectoryValue(NewDirectory:String;DirectorySpecified:Boolean;
 Var ResultValue:RexxValue);
Var CurrentDirectory:String;ErrorCode:Integer;
Begin
 If DirectorySpecified Then Begin
  {$I-}ChDir(NewDirectory);{$I+}
  ErrorCode:=IoResult;
  If ErrorCode<>0Then Begin RVText('',ResultValue);Exit;End;
 End;
 GetDir(0,CurrentDirectory);
 RVText(CurrentDirectory,ResultValue);
End;

Procedure SysDeleteFile(FilePath:String;Var ResultValue:RexxValue);
Var TargetFile:File;ErrorCode:Integer;
Begin
 If FilePath=''Then Begin RVNum(2,ResultValue);Exit;End;
 Assign(TargetFile,FilePath);
 {$I-}Erase(TargetFile);{$I+}
 ErrorCode:=IoResult;
 RVNum(ErrorCode,ResultValue);
End;

Procedure SysSearchFile(TargetText,FilePath,StemName,OptionsText:String;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var SourceFile:Text;LineText,ComparedLine,ComparedTarget,VariableName:String;
 LineNumberText:String;LineNumber,MatchCount,ErrorCode:LongInt;
 CaseSensitive,IncludeLineNumber,Matches:Boolean;
Begin
 If ArgumentCount<3Then Begin RVNum(87,ResultValue);Exit;End;
 StemName:=StrToUpper(Clean(StemName));
 If StemName=''Then Begin RVNum(87,ResultValue);Exit;End;
 If StemName[Length(StemName)]<>'.'Then StemName:=StemName+'.';
 OptionsText:=StrToUpper(OptionsText);
 CaseSensitive:=System.Pos('C',OptionsText)>0;
 IncludeLineNumber:=System.Pos('N',OptionsText)>0;
 VarSet(StemName+'0','0');
 {$I-}Assign(SourceFile,FilePath);Reset(SourceFile);{$I+}
 ErrorCode:=IoResult;
 If ErrorCode<>0Then Begin RVNum(3,ResultValue);Exit;End;
 If CaseSensitive Then ComparedTarget:=TargetText
 Else ComparedTarget:=StrToUpper(TargetText);
 LineNumber:=0;MatchCount:=0;
 While Not Eof(SourceFile)Do Begin
  ReadLn(SourceFile,LineText);Inc(LineNumber);
  If CaseSensitive Then ComparedLine:=LineText
  Else ComparedLine:=StrToUpper(LineText);
  Matches:=(ComparedTarget='')or(System.Pos(ComparedTarget,ComparedLine)>0);
  If Matches Then Begin
   Inc(MatchCount);Str(MatchCount,VariableName);
   VariableName:=StemName+Clean(VariableName);
   If IncludeLineNumber Then Begin
    Str(LineNumber,LineNumberText);
    VarSet(VariableName,Clean(LineNumberText)+' '+LineText);
   End Else VarSet(VariableName,LineText);
  End;
 End;
 Close(SourceFile);Str(MatchCount,LineNumberText);
 VarSet(StemName+'0',Clean(LineNumberText));
 RVNum(0,ResultValue);
End;

Procedure SysMakeDirectory(DirectoryName:String;Var ResultValue:RexxValue);
Var ErrorCode:Integer;
Begin
 If DirectoryName=''Then Begin RVNum(3,ResultValue);Exit;End;
 {$I-}MkDir(DirectoryName);{$I+}
 ErrorCode:=IoResult;
 RVNum(ErrorCode,ResultValue);
End;

Procedure SysRemoveDirectory(DirectoryName:String;Var ResultValue:RexxValue);
Var ErrorCode:Integer;
Begin
 If DirectoryName=''Then Begin RVNum(3,ResultValue);Exit;End;
 {$I-}RmDir(DirectoryName);{$I+}
 ErrorCode:=IoResult;
 RVNum(ErrorCode,ResultValue);
End;

Procedure SysSleepValue(Seconds:Real;ArgumentSpecified:Boolean;
 Var ResultValue:RexxValue);
Var RemainingMilliseconds:Real;FinalDelay:Word;
Begin
 If(Not ArgumentSpecified)or(Seconds<0)Then Begin
  RVNum(87,ResultValue);
  Exit;
 End;
 RemainingMilliseconds:=Seconds*1000.0;
 { Crt.Delay recoit un Word sous Turbo Pascal. Fractionner l'attente
   permet donc de supporter une duree superieure a 65,535 secondes. }
 While RemainingMilliseconds>=60000.0Do Begin
  RxSleep(60000);If RxHaltReq Then Break;
  RemainingMilliseconds:=RemainingMilliseconds-60000.0;
 End;
 FinalDelay:=System.Trunc(RemainingMilliseconds);
 If FinalDelay>0Then RxSleep(FinalDelay);
 RVNum(0,ResultValue);
End;

Procedure SysClearScreen(ArgumentCount:Integer;Var ResultValue:RexxValue);
Begin
 If ArgumentCount<>0Then Begin RVNum(87,ResultValue);Exit;End;
 RxCls;
 RVNum(0,ResultValue);
End;

Procedure SysCursorPosition(RowValue,ColumnValue:RexxValue;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var OldRow,OldColumn,NewRow,NewColumn:LongInt;RowText,ColumnText:String;
Begin
 OldRow:=RxWhereY-1;OldColumn:=RxWhereX-1;
 If OldRow<0Then OldRow:=0;
 If OldColumn<0Then OldColumn:=0;
 Str(OldRow,RowText);Str(OldColumn,ColumnText);
 RowText:=Clean(RowText);ColumnText:=Clean(ColumnText);
 If ArgumentCount=2Then Begin
  NewRow:=System.Trunc(RowValue.Number);
  NewColumn:=System.Trunc(ColumnValue.Number);
  { GotoXY utilise des Byte et des coordonnees commencant a 1. }
  If(NewRow<0)or(NewRow>254)or(NewColumn<0)or(NewColumn>254)Then Begin
   RVText('',ResultValue);Exit;
  End;
  RxGotoXY(NewColumn+1,NewRow+1);
 End Else If ArgumentCount<>0Then Begin
  RVText('',ResultValue);Exit;
 End;
 RVText(RowText+' '+ColumnText,ResultValue);
End;

Procedure SysVolumeLabelValue(DriveText:String;Var ResultValue:RexxValue);
Var DriveName,RootPath,CurrentDirectory,VolumeLabel:String;
 J:Integer;SearchData:SearchRec;
Begin
 DriveText:=Clean(DriveText);
 If DriveText=''Then Begin
  GetDir(0,CurrentDirectory);
  If(Length(CurrentDirectory)>=2)and(CurrentDirectory[2]=':')Then
   DriveName:=Copy(CurrentDirectory,1,2)Else Begin RVText('',ResultValue);Exit;End;
 End Else Begin
  If Not(DriveText[1]in['a'..'z','A'..'Z'])Then Begin RVText('',ResultValue);Exit;End;
  DriveName:=UpCase(DriveText[1])+':';
 End;
 RootPath:=DriveName+'\';
 FindFirst(RootPath+'*.*',VolumeID,SearchData);
 If DosError=0Then RVText(SearchData.Name,ResultValue)
  Else RVText('',ResultValue);
End;

Function TwoDigits(Value:Word):String;
Var S:String;
Begin
 Str(Value,S);
 If Length(S)<2Then S:='0'+S;
 TwoDigits:=S;
End;

Function CurrentTimeSeconds:Real;
Var HourValue,MinuteValue,SecondValue,HundredthValue:Word;
Begin
 GetTime(HourValue,MinuteValue,SecondValue,HundredthValue);
 CurrentTimeSeconds:=HourValue*3600.0+MinuteValue*60.0+SecondValue+
 HundredthValue/100.0;
End;

Procedure SysGetKeyValue(EchoOption:String;TimeoutSeconds:Real;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var EchoKey,HasTimeout:Boolean;KeyCharacter:Char;
 StartTime,CurrentTime,ElapsedTime:Real;UpperOption:String;
Begin
 If ArgumentCount>2Then Begin RVText('',ResultValue);Exit;End;
 If TimeoutSeconds<0Then Begin RVText('',ResultValue);Exit;End;
 UpperOption:=StrToUpper(Clean(EchoOption));
 EchoKey:=Not((UpperOption='N')or(UpperOption='NO')or
  (UpperOption='NOECHO'));
 HasTimeout:=(ArgumentCount>1)and(TimeoutSeconds>0);
 StartTime:=CurrentTimeSeconds;
 While Not RxKeyPressed Do Begin
  If HasTimeout Then Begin
   CurrentTime:=CurrentTimeSeconds;
   ElapsedTime:=CurrentTime-StartTime;
   If ElapsedTime<0Then ElapsedTime:=ElapsedTime+86400.0;
   If ElapsedTime>=TimeoutSeconds Then Begin RVText('',ResultValue);Exit;End;
  End;
  RxSleep(10);If RxHaltReq Then Begin RVText('',ResultValue);Exit;End;
 End;
 KeyCharacter:=RxReadKey;
 If EchoKey Then RxRaw(KeyCharacter);
 RVText(KeyCharacter,ResultValue);
End;

Procedure TimeValue(OptionText:String;ArgumentCount:Integer;
 Var ResultValue:RexxValue);
Var HourValue,MinuteValue,SecondValue,HundredthValue,CivilHour:Word;
 OptionCharacter:Char;CurrentSeconds,ElapsedSeconds:Real;S,Suffix:String;
Begin
 If ArgumentCount>1Then Begin RVText('',ResultValue);Exit;End;
 OptionText:=StrToUpper(Clean(OptionText));
 If OptionText=''Then OptionCharacter:='N'Else OptionCharacter:=OptionText[1];
 GetTime(HourValue,MinuteValue,SecondValue,HundredthValue);
 CurrentSeconds:=HourValue*3600.0+MinuteValue*60.0+SecondValue+
  HundredthValue/100.0;
 Case OptionCharacter Of
  'C':Begin
   CivilHour:=HourValue mod 12;If CivilHour=0Then CivilHour:=12;
   If HourValue<12Then Suffix:='am'Else Suffix:='pm';
   Str(CivilHour,S);RVText(S+':'+TwoDigits(MinuteValue)+Suffix,ResultValue);
  End;
  'E','R':Begin
   ElapsedSeconds:=CurrentSeconds-TimeElapsedStart;
   If ElapsedSeconds<0Then ElapsedSeconds:=ElapsedSeconds+86400.0;
   Str(ElapsedSeconds:0:6,S);RVText(S,ResultValue);
   If OptionCharacter='R'Then TimeElapsedStart:=CurrentSeconds;
  End;
  'H':RVNum(HourValue,ResultValue);
  'L':RVText(TwoDigits(HourValue)+':'+TwoDigits(MinuteValue)+':'+
   TwoDigits(SecondValue)+'.'+TwoDigits(HundredthValue)+'0000',ResultValue);
  'M':RVNum(HourValue*60+MinuteValue,ResultValue);
  'N':RVText(TwoDigits(HourValue)+':'+TwoDigits(MinuteValue)+':'+
   TwoDigits(SecondValue),ResultValue);
  'S':RVNum(System.Trunc(CurrentSeconds),ResultValue);
 Else RVText('',ResultValue);
 End;
End;

Function FileSpecPart(OptionText,FileSpecification:String):String;
Var J,LastSeparator,NameStart:Integer;OptionCode:Char;
Begin
 OptionText:=StrToUpper(Clean(OptionText));
 If OptionText=''Then Begin FileSpecPart:='';Exit;End;
 OptionCode:=OptionText[1];
 If(Length(FileSpecification)>=2)and(FileSpecification[2]=':')Then NameStart:=3
 Else NameStart:=1;
 LastSeparator:=0;
 For J:=NameStart To Length(FileSpecification)Do
  If FileSpecification[J]in['\','/']Then LastSeparator:=J;
 Case OptionCode Of
  'D':Begin
       If NameStart=3 Then FileSpecPart:=Copy(FileSpecification,1,2)
       Else FileSpecPart:='';
      End;
  'P':Begin
       If LastSeparator>=NameStart Then
        FileSpecPart:=Copy(FileSpecification,NameStart,LastSeparator-NameStart+1)
       Else FileSpecPart:='';
      End;
  'N':Begin
       If LastSeparator>0 Then FileSpecPart:=Copy(FileSpecification,LastSeparator+1,255)
       Else FileSpecPart:=Copy(FileSpecification,NameStart,255);
      End;
 Else FileSpecPart:='';
 End;
End;

Function RexxSignificantDigits(NumberText:String):Integer;
Var J,Count:Integer;SeenNonZero:Boolean;
Begin
 Count:=0;SeenNonZero:=False;NumberText:=StrToUpper(Clean(NumberText));
 J:=1;
 While(J<=Length(NumberText))and(NumberText[J]<>'E')Do Begin
  If NumberText[J]in['0'..'9']Then Begin
   If NumberText[J]<>'0'Then SeenNonZero:=True;
   If SeenNonZero Then Inc(Count);
  End;
  Inc(J);
 End;
 If Count=0Then Count:=1;
 RexxSignificantDigits:=Count;
End;

Function FormatRexxNumber(NumberValue:Real;OriginalText,BeforeText,AfterText,
 ExponentPlacesText,ExponentTriggerText:String;ArgumentCount:Integer):String;
Var BeforeSpecified,AfterSpecified,ExponentPlacesSpecified,
 ExponentTriggerSpecified,UseExponent:Boolean;
 BeforePlaces,AfterPlaces,ExponentPlaces,ExponentTrigger,ErrorPosition,
 ExponentValue,IntegerLength,PointPosition,J,SignificantDigits:Integer;
 Mantissa,AbsoluteValue:Real;S,ExponentText:String;
Begin
 If ArgumentCount<2Then Begin FormatRexxNumber:=NumToText(NumberValue);Exit;End;
 BeforeSpecified:=(ArgumentCount>=2)and(BeforeText<>'');
 AfterSpecified:=(ArgumentCount>=3)and(AfterText<>'');
 ExponentPlacesSpecified:=(ArgumentCount>=4)and(ExponentPlacesText<>'');
 ExponentTriggerSpecified:=(ArgumentCount>=5)and(ExponentTriggerText<>'');
 BeforePlaces:=0;AfterPlaces:=0;ExponentPlaces:=0;ExponentTrigger:=NumericDigitsValue;
 If BeforeSpecified Then Val(BeforeText,BeforePlaces,ErrorPosition);
 If AfterSpecified Then Val(AfterText,AfterPlaces,ErrorPosition);
 If ExponentPlacesSpecified Then Val(ExponentPlacesText,ExponentPlaces,ErrorPosition);
 If ExponentTriggerSpecified Then Val(ExponentTriggerText,ExponentTrigger,ErrorPosition);
 If(BeforePlaces<0)or(AfterPlaces<0)or(ExponentPlaces<0)or(ExponentTrigger<0)Then Begin
  FormatRexxNumber:='';Exit;
 End;
 If BeforePlaces>255Then BeforePlaces:=255;
 If AfterPlaces>100Then AfterPlaces:=100;
 If ExponentPlaces>9Then Begin FormatRexxNumber:='';Exit;End;
 AbsoluteValue:=Abs(NumberValue);ExponentValue:=0;Mantissa:=NumberValue;
 If AbsoluteValue>0Then Begin
  While AbsoluteValue>=10Do Begin AbsoluteValue:=AbsoluteValue/10;Inc(ExponentValue);End;
  While AbsoluteValue<1Do Begin AbsoluteValue:=AbsoluteValue*10;Dec(ExponentValue);End;
 End;
 UseExponent:=False;
 If ExponentTriggerSpecified Then Begin
  If ExponentTrigger=0Then UseExponent:=ExponentValue<>0
  Else UseExponent:=(ExponentValue+1>ExponentTrigger)or
    (ExponentValue<-(2*ExponentTrigger));
 End;
 If ExponentPlacesSpecified and(ExponentPlaces=0)Then UseExponent:=False;
 If UseExponent Then Begin
  If NumericFormValue='ENGINEERING'Then Begin
   While(ExponentValue mod 3)<>0Do Dec(ExponentValue);
  End;
  Mantissa:=NumberValue;
  If ExponentValue>0Then For J:=1 To ExponentValue Do Mantissa:=Mantissa/10
  Else For J:=1 To -ExponentValue Do Mantissa:=Mantissa*10;
  If Not AfterSpecified Then Begin
   SignificantDigits:=RexxSignificantDigits(OriginalText);
   IntegerLength:=1;
   If Abs(Mantissa)>=10Then IntegerLength:=2;
   If Abs(Mantissa)>=100Then IntegerLength:=3;
   AfterPlaces:=SignificantDigits-IntegerLength;If AfterPlaces<0Then AfterPlaces:=0;
  End;
  Str(Mantissa:0:AfterPlaces,S);S:=Clean(S);
 End Else Begin
  If AfterSpecified Then Begin Str(NumberValue:0:AfterPlaces,S);S:=Clean(S);End
  Else S:=NumToText(NumberValue);
 End;
 PointPosition:=System.Pos('.',S);If PointPosition=0Then IntegerLength:=Length(S)
  Else IntegerLength:=PointPosition-1;
 If BeforeSpecified Then Begin
  If IntegerLength>BeforePlaces Then Begin FormatRexxNumber:='';Exit;End;
  While IntegerLength<BeforePlaces Do Begin S:=' '+S;Inc(IntegerLength);End;
 End;
 If UseExponent Then Begin
  Str(Abs(ExponentValue),ExponentText);ExponentText:=Clean(ExponentText);
  If ExponentPlacesSpecified Then Begin
   If Length(ExponentText)>ExponentPlaces Then Begin FormatRexxNumber:='';Exit;End;
   While Length(ExponentText)<ExponentPlaces Do ExponentText:='0'+ExponentText;
  End;
  If ExponentValue<0Then S:=S+'E-'+ExponentText Else S:=S+'E+'+ExponentText;
 End Else If ExponentPlacesSpecified and(ExponentPlaces>0)Then
  S:=S+RepeatCharacter(' ',ExponentPlaces+2);
 FormatRexxNumber:=S;
End;

Function InsertText(NewText,TargetText:String;InsertPosition,InsertLength:LongInt;
 PositionSpecified,LengthSpecified,PadSpecified:Boolean;PadText:String):String;
Var PadCharacter:Char;Insertion,ResultText:String;RequiredPadding:LongInt;
Begin
 If PadSpecified and(PadText<>'')Then PadCharacter:=PadText[1]Else PadCharacter:=' ';
 If Not PositionSpecified Then InsertPosition:=0;
 If InsertPosition<0Then InsertPosition:=0;
 If InsertPosition>255Then InsertPosition:=255;
 RequiredPadding:=InsertPosition-Length(TargetText);
 If RequiredPadding>0Then
  TargetText:=TargetText+RepeatCharacter(PadCharacter,RequiredPadding);
 If LengthSpecified Then Begin
  If InsertLength<0Then InsertLength:=0;
  If InsertLength>255Then InsertLength:=255;
 End Else InsertLength:=Length(NewText);
 If InsertLength<=Length(NewText)Then Insertion:=Copy(NewText,1,InsertLength)
 Else Insertion:=NewText+RepeatCharacter(PadCharacter,InsertLength-Length(NewText));
 ResultText:=Copy(TargetText,1,InsertPosition)+Insertion+
  Copy(TargetText,InsertPosition+1,255);
 InsertText:=Copy(ResultText,1,255);
End;

Function OverlayText(NewText,TargetText:String;OverlayPosition,OverlayLength:LongInt;
 PositionSpecified,LengthSpecified,PadSpecified:Boolean;PadText:String):String;
Var PadCharacter:Char;Replacement,ResultText:String;RequiredPadding:LongInt;
Begin
 If PadSpecified and(PadText<>'')Then PadCharacter:=PadText[1]Else PadCharacter:=' ';
 If Not PositionSpecified Then OverlayPosition:=1;
 If OverlayPosition<1Then OverlayPosition:=1;
 If OverlayPosition>255Then OverlayPosition:=255;
 If LengthSpecified Then Begin
  If OverlayLength<0Then OverlayLength:=0;
  If OverlayLength>255Then OverlayLength:=255;
 End Else OverlayLength:=Length(NewText);
 RequiredPadding:=OverlayPosition-1-Length(TargetText);
 If RequiredPadding>0Then
  TargetText:=TargetText+RepeatCharacter(PadCharacter,RequiredPadding);
 If OverlayLength<=Length(NewText)Then Replacement:=Copy(NewText,1,OverlayLength)
 Else Replacement:=NewText+RepeatCharacter(PadCharacter,OverlayLength-Length(NewText));
 ResultText:=Copy(TargetText,1,OverlayPosition-1)+Replacement+
  Copy(TargetText,OverlayPosition+OverlayLength,255);
 OverlayText:=Copy(ResultText,1,255);
End;

Function LastPosition(Needle,Haystack:String;StartPosition:LongInt;
 StartSpecified:Boolean):Integer;
Var Candidate,LastCandidate:Integer;
Begin
 LastPosition:=0;
 If(Needle='')or(Haystack='')Then Exit;
 If StartSpecified Then Begin
  If StartPosition<1Then Exit;
  If StartPosition>Length(Haystack)Then StartPosition:=Length(Haystack);
 End Else StartPosition:=Length(Haystack);
 LastCandidate:=Length(Haystack)-Length(Needle)+1;
 If LastCandidate<1Then Exit;
 If StartPosition<LastCandidate Then Candidate:=StartPosition
 Else Candidate:=LastCandidate;
 While Candidate>=1 Do Begin
  If Copy(Haystack,Candidate,Length(Needle))=Needle Then Begin
   LastPosition:=Candidate;
   Exit;
  End;
 Dec(Candidate);
 End;
End;

Function ForwardPosition(Needle,Haystack:String;StartPosition:LongInt;
 StartSpecified:Boolean):Integer;
Var RelativePosition:Integer;
Begin
 ForwardPosition:=0;
 If(Needle='')or(Haystack='')Then Exit;
 If Not StartSpecified Then StartPosition:=1;
 If(StartPosition<1)or(StartPosition>Length(Haystack))Then Exit;
 RelativePosition:=System.Pos(Needle,Copy(Haystack,StartPosition,255));
 If RelativePosition>0Then
  ForwardPosition:=RelativePosition+StartPosition-1;
End;

Function SubStringText(SourceText:String;StartPosition,RequestedLength:LongInt;
 LengthSpecified,PadSpecified:Boolean;PadText:String):String;
Var PadCharacter:Char;AvailableLength,PaddingLength:LongInt;ResultText:String;
Begin
 If StartPosition<1Then Begin SubStringText:='';Exit;End;
 If PadSpecified and(PadText<>'')Then PadCharacter:=PadText[1]
 Else PadCharacter:=' ';
 If Not LengthSpecified Then Begin
  If StartPosition>Length(SourceText)Then ResultText:=''
  Else ResultText:=Copy(SourceText,StartPosition,255);
  SubStringText:=ResultText;
  Exit;
 End;
 If RequestedLength<=0Then Begin SubStringText:='';Exit;End;
 If RequestedLength>255Then RequestedLength:=255;
 If StartPosition>Length(SourceText)Then AvailableLength:=0
 Else Begin
  AvailableLength:=Length(SourceText)-StartPosition+1;
  If AvailableLength>RequestedLength Then AvailableLength:=RequestedLength;
 End;
 If AvailableLength>0Then ResultText:=Copy(SourceText,StartPosition,AvailableLength)
 Else ResultText:='';
 PaddingLength:=RequestedLength-AvailableLength;
 If PaddingLength>0Then ResultText:=ResultText+
  RepeatCharacter(PadCharacter,PaddingLength);
 SubStringText:=ResultText;
End;

Function SubWordText(SourceText:String;FirstWord,RequestedWords:LongInt;
 WordCountSpecified:Boolean):String;
Var CharacterPosition,CurrentWord,StartPosition,EndPosition:Integer;
 WordsRemaining:LongInt;
Begin
 SubWordText:='';
 If FirstWord<1Then Exit;
 If WordCountSpecified and(RequestedWords<=0)Then Exit;
 CharacterPosition:=1;CurrentWord:=0;StartPosition:=0;
 While CharacterPosition<=Length(SourceText)Do Begin
  While(CharacterPosition<=Length(SourceText))and
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
  If CharacterPosition>Length(SourceText)Then Break;
  Inc(CurrentWord);
  If CurrentWord=FirstWord Then Begin StartPosition:=CharacterPosition;Break;End;
  While(CharacterPosition<=Length(SourceText))and not
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
 End;
 If StartPosition=0Then Exit;
 If WordCountSpecified Then WordsRemaining:=RequestedWords
 Else WordsRemaining:=2147483647;
 EndPosition:=StartPosition-1;
 While(CharacterPosition<=Length(SourceText))and(WordsRemaining>0)Do Begin
  While(CharacterPosition<=Length(SourceText))and not
   (SourceText[CharacterPosition]in[' ',#9])Do Begin
   EndPosition:=CharacterPosition;Inc(CharacterPosition);
  End;
  Dec(WordsRemaining);
  If WordsRemaining=0Then Break;
  While(CharacterPosition<=Length(SourceText))and
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
 End;
 If EndPosition>=StartPosition Then
 SubWordText:=Copy(SourceText,StartPosition,EndPosition-StartPosition+1);
End;

Function WordStartIndex(SourceText:String;RequestedWord:LongInt):Integer;
Var CharacterPosition:Integer;CurrentWord:LongInt;
Begin
 WordStartIndex:=0;
 If RequestedWord<1Then Exit;
 CharacterPosition:=1;CurrentWord:=0;
 While CharacterPosition<=Length(SourceText)Do Begin
  While(CharacterPosition<=Length(SourceText))and
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
  If CharacterPosition>Length(SourceText)Then Exit;
  Inc(CurrentWord);
  If CurrentWord=RequestedWord Then Begin
   WordStartIndex:=CharacterPosition;
   Exit;
  End;
  While(CharacterPosition<=Length(SourceText))and not
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
 End;
End;

Function SpaceText(SourceText:String;SeparatorCount:LongInt;
 CountSpecified,PadSpecified:Boolean;PadText:String):String;
Var CharacterPosition:Integer;AddedSeparators:LongInt;PadCharacter:Char;
 ResultText:String;FirstWord:Boolean;
Begin
 If Not CountSpecified Then SeparatorCount:=1;
 If SeparatorCount<0Then Begin SpaceText:='';Exit;End;
 If PadSpecified and(PadText<>'')Then PadCharacter:=PadText[1]
 Else PadCharacter:=' ';
 CharacterPosition:=1;ResultText:='';FirstWord:=True;
 While CharacterPosition<=Length(SourceText)Do Begin
  While(CharacterPosition<=Length(SourceText))and
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
  If CharacterPosition>Length(SourceText)Then Break;
  If Not FirstWord Then Begin
   AddedSeparators:=0;
   While(AddedSeparators<SeparatorCount)and(Length(ResultText)<255)Do Begin
    ResultText:=ResultText+PadCharacter;
    Inc(AddedSeparators);
   End;
  End;
  While(CharacterPosition<=Length(SourceText))and not
   (SourceText[CharacterPosition]in[' ',#9])Do Begin
   If Length(ResultText)<255Then ResultText:=ResultText+SourceText[CharacterPosition];
   Inc(CharacterPosition);
  End;
  FirstWord:=False;
 End;
 SpaceText:=ResultText;
End;

Function CountWords(SourceText:String):Integer;
Var CharacterPosition,WordCount:Integer;
Begin
 WordCount:=0;CharacterPosition:=1;
 While CharacterPosition<=Length(SourceText)Do Begin
  While(CharacterPosition<=Length(SourceText))and
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
  If CharacterPosition>Length(SourceText)Then Begin
   CountWords:=WordCount;
   Exit;
  End;
  Inc(WordCount);
  While(CharacterPosition<=Length(SourceText))and not
   (SourceText[CharacterPosition]in[' ',#9])Do Inc(CharacterPosition);
 End;
 CountWords:=WordCount;
End;

Function WordPhrasePosition(PhraseText,SourceText:String;StartWord:LongInt;
 StartSpecified:Boolean):Integer;
Var PhraseWords,SourceWords,Candidate,LastCandidate:Integer;
 NormalizedPhrase,NormalizedCandidate:String;
Begin
 WordPhrasePosition:=0;
 NormalizedPhrase:=SpaceText(PhraseText,1,True,False,'');
 PhraseWords:=CountWords(NormalizedPhrase);
 If PhraseWords=0Then Exit;
 If Not StartSpecified Then StartWord:=1;
 If StartWord<1Then Exit;
 SourceWords:=CountWords(SourceText);
 LastCandidate:=SourceWords-PhraseWords+1;
 Candidate:=StartWord;
 While Candidate<=LastCandidate Do Begin
  NormalizedCandidate:=SpaceText(SubWordText(SourceText,Candidate,
   PhraseWords,True),1,True,False,'');
  If NormalizedCandidate=NormalizedPhrase Then Begin
   WordPhrasePosition:=Candidate;
   Exit;
  End;
  Inc(Candidate);
 End;
End;

Function StripText(SourceText,OptionText,StripCharacterText:String;
 OptionSpecified,CharacterSpecified:Boolean):String;
Var OptionCharacter,StripCharacter:Char;
Begin
 If OptionSpecified and(OptionText<>'')Then
  OptionCharacter:=UpCase(OptionText[1])
 Else OptionCharacter:='B';
 If CharacterSpecified and(StripCharacterText<>'')Then
  StripCharacter:=StripCharacterText[1]
 Else StripCharacter:=' ';
 If Not(OptionCharacter in['B','L','T'])Then Begin StripText:='';Exit;End;
 If OptionCharacter in['B','L']Then
  While(Length(SourceText)>0)and(SourceText[1]=StripCharacter)Do
   Delete(SourceText,1,1);
 If OptionCharacter in['B','T']Then
  While(Length(SourceText)>0)and
   (SourceText[Length(SourceText)]=StripCharacter)Do
   Delete(SourceText,Length(SourceText),1);
 StripText:=SourceText;
End;

Function TranslateText(SourceText,OutputTable,InputTable,PadText:String;
 ArgumentCount:Integer):String;
Var CharacterPosition,TablePosition:Integer;PadCharacter:Char;
Begin
 If ArgumentCount<=1Then Begin
  TranslateText:=StrToUpper(SourceText);
  Exit;
 End;
 If(ArgumentCount>3)and(PadText<>'')Then PadCharacter:=PadText[1]
 Else PadCharacter:=' ';
 For CharacterPosition:=1 To Length(SourceText)Do Begin
  If ArgumentCount>2Then
   TablePosition:=System.Pos(SourceText[CharacterPosition],InputTable)
  Else TablePosition:=Ord(SourceText[CharacterPosition])+1;
  If TablePosition>0Then Begin
   If TablePosition<=Length(OutputTable)Then
    SourceText[CharacterPosition]:=OutputTable[TablePosition]
   Else SourceText[CharacterPosition]:=PadCharacter;
  End;
 End;
 TranslateText:=SourceText;
End;

Function VerifyText(SourceText,ReferenceText,OptionText:String;
 StartPosition:LongInt;OptionSpecified,StartSpecified:Boolean):Integer;
Var CharacterPosition:Integer;OptionCharacter:Char;CharacterMatches:Boolean;
Begin
 VerifyText:=0;
 If OptionSpecified and(OptionText<>'')Then OptionCharacter:=UpCase(OptionText[1])
 Else OptionCharacter:='N';
 If Not(OptionCharacter in['M','N'])Then Exit;
 If Not StartSpecified Then StartPosition:=1;
 If(StartPosition<1)or(StartPosition>Length(SourceText))Then Exit;
 CharacterPosition:=StartPosition;
 While CharacterPosition<=Length(SourceText)Do Begin
  CharacterMatches:=System.Pos(SourceText[CharacterPosition],ReferenceText)>0;
  If((OptionCharacter='M')and CharacterMatches)or
    ((OptionCharacter='N')and Not CharacterMatches)Then Begin
   VerifyText:=CharacterPosition;
   Exit;
  End;
  Inc(CharacterPosition);
 End;
End;

Function XRangeText(StartText,EndText:String;ArgumentCount:Integer):String;
Var CurrentValue,FinalValue:Byte;GeneratedCount:Integer;ResultText:String;
Begin
 If(ArgumentCount>0)and(StartText<>'')Then CurrentValue:=Ord(StartText[1])
 Else CurrentValue:=0;
 If(ArgumentCount>1)and(EndText<>'')Then FinalValue:=Ord(EndText[1])
 Else FinalValue:=255;
 ResultText:='';GeneratedCount:=0;
 Repeat
  ResultText:=ResultText+Chr(CurrentValue);
  Inc(GeneratedCount);
  If(CurrentValue=FinalValue)or(GeneratedCount>=255)Then Break;
  If CurrentValue=255Then CurrentValue:=0 Else Inc(CurrentValue);
 Until False;
 XRangeText:=ResultText;
End;

Function NormalizeTraceSetting(SettingText:String):String;
Var SettingCharacter:Char;
Begin
 SettingText:=StrToUpper(Clean(SettingText));
 While(Length(SettingText)>0)and(SettingText[1]in['?','!'])Do
  Delete(SettingText,1,1);
 If SettingText=''Then Begin NormalizeTraceSetting:='N';Exit;End;
 SettingCharacter:=SettingText[1];
 If SettingCharacter in['A','C','E','F','I','L','N','O','R','S']Then
  NormalizeTraceSetting:=SettingCharacter
 Else NormalizeTraceSetting:=CurrentTraceSetting;
End;

Procedure TraceValue(SettingText:String;ArgumentCount:Integer;
 Var ResultValue:RexxValue);
Var PreviousSetting:String;
Begin
 PreviousSetting:=CurrentTraceSetting;
 If ArgumentCount>0Then CurrentTraceSetting:=NormalizeTraceSetting(SettingText);
 RVText(PreviousSetting,ResultValue);
End;

Procedure SetLocalValue(Var ResultValue:RexxValue);
Var SavedEnvironment:PLocalEnvironment;
Begin
 New(SavedEnvironment);
 If SavedEnvironment=Nil Then Begin RVNum(0,ResultValue);Exit;End;
 GetDir(0,SavedEnvironment^.DirectoryName);
 SavedEnvironment^.Next:=LocalEnvironments;
 LocalEnvironments:=SavedEnvironment;
 RVNum(1,ResultValue);
End;

Procedure EndLocalValue(Var ResultValue:RexxValue);
Var SavedEnvironment:PLocalEnvironment;ErrorCode:Integer;
Begin
 If LocalEnvironments=Nil Then Begin RVNum(0,ResultValue);Exit;End;
 SavedEnvironment:=LocalEnvironments;
 {$I-}ChDir(SavedEnvironment^.DirectoryName);{$I+}
 ErrorCode:=IoResult;
 If ErrorCode<>0Then Begin RVNum(0,ResultValue);Exit;End;
 LocalEnvironments:=SavedEnvironment^.Next;Dispose(SavedEnvironment);
 RVNum(1,ResultValue);
End;

Procedure RestoreLocalEnvironments;
Var SavedEnvironment:PLocalEnvironment;ErrorCode:Integer;
Begin
 While LocalEnvironments<>Nil Do Begin
  SavedEnvironment:=LocalEnvironments;
  {$I-}ChDir(SavedEnvironment^.DirectoryName);{$I+}
  ErrorCode:=IoResult;
  LocalEnvironments:=SavedEnvironment^.Next;Dispose(SavedEnvironment);
 End;
End;

Function RexxErrorText(ErrorNumber:Integer):String;
Begin
 Case ErrorNumber Of
   3:RexxErrorText:='Program is unreadable';
   4:RexxErrorText:='Program interrupted';
   5:RexxErrorText:='Machine storage exhausted';
   6:RexxErrorText:='Unmatched "/*" or quote';
   7:RexxErrorText:='WHEN or OTHERWISE expected';
   8:RexxErrorText:='Unexpected THEN or ELSE';
   9:RexxErrorText:='Unexpected WHEN or OTHERWISE';
  10:RexxErrorText:='Unexpected or unmatched END';
  11:RexxErrorText:='Control stack full';
  12:RexxErrorText:='Clause too long';
  13:RexxErrorText:='Invalid character in program';
  14:RexxErrorText:='Incomplete DO/SELECT/IF';
  15:RexxErrorText:='Invalid hexadecimal or binary string';
  16:RexxErrorText:='Label not found';
  17:RexxErrorText:='Unexpected PROCEDURE';
  18:RexxErrorText:='THEN expected';
  19:RexxErrorText:='String or symbol expected';
  20:RexxErrorText:='Symbol expected';
  21:RexxErrorText:='Invalid data on end of clause';
  22:RexxErrorText:='Invalid character string';
  23:RexxErrorText:='Invalid data string';
  24:RexxErrorText:='Invalid TRACE request';
  25:RexxErrorText:='Invalid sub-keyword found';
  26:RexxErrorText:='Invalid whole number';
  27:RexxErrorText:='Invalid DO syntax';
  28:RexxErrorText:='Invalid LEAVE or ITERATE';
  29:RexxErrorText:='Environment name too long, or not found';
  30:RexxErrorText:='Name or string too long';
  31:RexxErrorText:='Name starts with number or "."';
  32:RexxErrorText:='';
  33:RexxErrorText:='Invalid expression result';
  34:RexxErrorText:='Logical value not 0 or 1';
  35:RexxErrorText:='Invalid expression';
  36:RexxErrorText:='Unmatched "(" in expression';
  37:RexxErrorText:='Unexpected "," or ")"';
  38:RexxErrorText:='Invalid template or pattern';
  39:RexxErrorText:='Evaluation stack overflow (too many arguments)';
  40:RexxErrorText:='Incorrect call to routine';
  41:RexxErrorText:='Bad arithmetic conversion';
  42:RexxErrorText:='Arithmetic overflow/underflow';
  43:RexxErrorText:='Routine not found';
  44:RexxErrorText:='Function did not return data';
  45:RexxErrorText:='No data specified on function RETURN';
  46:RexxErrorText:='Invalid variable reference';
  47:RexxErrorText:='';
  48:RexxErrorText:='Failure in system service';
  49:RexxErrorText:='Interpretation error';
 Else RexxErrorText:='';
 End;
End;

Procedure RequestProgramExit(ExitValue:RexxValue;ValueSpecified:Boolean;
 Var ResultValue:RexxValue);
Var ExitNumber:LongInt;
Begin
 ExitNumber:=0;
 If ValueSpecified and ExitValue.IsNumber Then ExitNumber:=System.Trunc(ExitValue.Number);
 { Sous DOS et Windows, le code de sortie observable est limite a un octet. }
 If ExitNumber<0Then ExitNumber:=0;
 If ExitNumber>255Then ExitNumber:=255;
 ProgramExitCode:=ExitNumber;ProgramExitRequested:=True;Terminated:=True;
 RVNum(ProgramExitCode,ResultValue);
End;

Procedure CharInValue(StreamName:String;StartPosition,RequestedCount:LongInt;
 UseStart,UseCount:Boolean;Var ResultValue:RexxValue);
Var F:File;Buffer:Array[1..255]of Byte;J,StreamIndex,ReadCount,Count:Integer;
 Position:LongInt;ResultText:String;
Begin
 If Not UseCount Then RequestedCount:=1;
 If RequestedCount<0Then RequestedCount:=0;
 If RequestedCount>255Then RequestedCount:=255;
 Count:=RequestedCount;ResultText:='';
 If StreamName=''Then Begin
  For J:=1 To Count Do ResultText:=ResultText+RxReadKey;
  RVText(ResultText,ResultValue);Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharInStreamCount Do If CharInNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Begin
  If CharInStreamCount<MaxRoutineArgs Then Begin
   Inc(CharInStreamCount);StreamIndex:=CharInStreamCount;
   CharInNames[StreamIndex]:=StreamName;CharInPositions[StreamIndex]:=1;
  End Else StreamIndex:=1;
 End;
 If UseStart Then Position:=StartPosition Else Position:=CharInPositions[StreamIndex];
 If Position<1Then Position:=1;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin RVText('',ResultValue);Exit;End;
 If Position-1<FileSize(F)Then Begin
  Seek(F,Position-1);BlockRead(F,Buffer,Count,ReadCount);
  For J:=1 To ReadCount Do ResultText:=ResultText+Chr(Buffer[J]);
 End Else ReadCount:=0;
 Close(F);CharInPositions[StreamIndex]:=Position+ReadCount;
 RVText(ResultText,ResultValue);
End;

Procedure CharOutValue(StreamName,SourceText:String;StartPosition:LongInt;
 UseStart:Boolean;Var ResultValue:RexxValue);
Var F:File;J,StreamIndex,WrittenCount:Integer;Position:LongInt;
Begin
 If StreamName=''Then Begin
  RxRaw(SourceText);RVNum(0,ResultValue);Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharOutStreamCount Do If CharOutNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Begin
  If CharOutStreamCount<MaxRoutineArgs Then Begin
   Inc(CharOutStreamCount);StreamIndex:=CharOutStreamCount;
   CharOutNames[StreamIndex]:=StreamName;CharOutPositions[StreamIndex]:=0;
  End Else StreamIndex:=1;
 End;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin
  {$I-}Rewrite(F,1);{$I+}
  If IoResult<>0Then Begin RVNum(Length(SourceText),ResultValue);Exit;End;
 End;
 If UseStart Then Position:=StartPosition
 Else Begin
  Position:=CharOutPositions[StreamIndex];
  If Position=0Then Position:=FileSize(F)+1;
 End;
 If Position<1Then Position:=1;
 Seek(F,Position-1);WrittenCount:=0;
 If SourceText<>''Then BlockWrite(F,SourceText[1],Length(SourceText),WrittenCount);
 Close(F);CharOutPositions[StreamIndex]:=Position+WrittenCount;
 RVNum(Length(SourceText)-WrittenCount,ResultValue);
End;

Procedure CharsValue(StreamName:String;Var ResultValue:RexxValue);
Var F:File;J,StreamIndex:Integer;Position,Remaining:LongInt;
Begin
 If StreamName=''Then Begin
  If RxKeyPressed Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);
  Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharInStreamCount Do If CharInNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Position:=1 Else Position:=CharInPositions[StreamIndex];
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin RVNum(0,ResultValue);Exit;End;
 Remaining:=FileSize(F)-(Position-1);Close(F);
 If Remaining<0Then Remaining:=0;
 RVNum(Remaining,ResultValue);
End;

Procedure LinesValue(StreamName:String;Var ResultValue:RexxValue);
Var F:File;J,StreamIndex,ReadCount:Integer;Position,LineCount:LongInt;
 CharacterByte:Byte;PreviousWasCR,LastWasTerminator,HaveData:Boolean;
Begin
 If StreamName=''Then Begin
  If RxKeyPressed Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);
  Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharInStreamCount Do
  If CharInNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Position:=1 Else Position:=CharInPositions[StreamIndex];
 If Position<1Then Position:=1;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin RVNum(0,ResultValue);Exit;End;
 If Position-1>=FileSize(F)Then Begin Close(F);RVNum(0,ResultValue);Exit;End;
 Seek(F,Position-1);LineCount:=0;PreviousWasCR:=False;
 LastWasTerminator:=False;HaveData:=False;
 Repeat
  BlockRead(F,CharacterByte,1,ReadCount);
  If ReadCount>0Then Begin
   HaveData:=True;
   If CharacterByte=13Then Begin
    Inc(LineCount);PreviousWasCR:=True;LastWasTerminator:=True;
   End Else If CharacterByte=10Then Begin
    If Not PreviousWasCR Then Inc(LineCount);
    PreviousWasCR:=False;LastWasTerminator:=True;
   End Else Begin
    PreviousWasCR:=False;LastWasTerminator:=False;
   End;
  End;
 Until ReadCount=0;
 Close(F);
 If HaveData and Not LastWasTerminator Then Inc(LineCount);
 RVNum(LineCount,ResultValue);
End;

Procedure LineInValue(StreamName:String;RequestedLine,RequestedCount:LongInt;
 UseLine,UseCount:Boolean;Var ResultValue:RexxValue);
Var F:File;J,StreamIndex,ReadCount:Integer;Position,CurrentLine,FileLength:LongInt;
 CharacterByte,FollowingByte:Byte;LineText:String;LineFinished:Boolean;
Begin
 If Not UseCount Then RequestedCount:=1;
 If StreamName=''Then Begin
  If RequestedCount<=0Then RVText('',ResultValue)
   Else Begin LineText:=RxReadLine;RVText(LineText,ResultValue);End;
  Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharInStreamCount Do
  If CharInNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Begin
  If CharInStreamCount<MaxRoutineArgs Then Begin
   Inc(CharInStreamCount);StreamIndex:=CharInStreamCount;
   CharInNames[StreamIndex]:=StreamName;CharInPositions[StreamIndex]:=1;
  End Else StreamIndex:=1;
 End;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin RVText('',ResultValue);Exit;End;
 FileLength:=FileSize(F);
 If UseLine and(RequestedLine>0)Then Begin
  Position:=1;CurrentLine:=1;Seek(F,0);
  While(CurrentLine<RequestedLine)and(Position<=FileLength)Do Begin
   BlockRead(F,CharacterByte,1,ReadCount);
   If ReadCount=0Then Break;
   Inc(Position);
   If CharacterByte=13Then Begin
    If Position<=FileLength Then Begin
     BlockRead(F,FollowingByte,1,ReadCount);
     If(ReadCount>0)and(FollowingByte=10)Then Inc(Position)
      Else If ReadCount>0Then Seek(F,Position-1);
    End;
    Inc(CurrentLine);
   End Else If CharacterByte=10Then Inc(CurrentLine);
  End;
 End Else Begin
  Position:=CharInPositions[StreamIndex];If Position<1Then Position:=1;
 End;
 If Position-1>FileLength Then Position:=FileLength+1;
 Seek(F,Position-1);LineText:='';
 If RequestedCount>0Then Begin
  LineFinished:=False;
  While Not LineFinished Do Begin
   BlockRead(F,CharacterByte,1,ReadCount);
   If ReadCount=0Then LineFinished:=True
   Else Begin
    Inc(Position);
    If CharacterByte=13Then Begin
     If Position<=FileLength Then Begin
      BlockRead(F,FollowingByte,1,ReadCount);
      If(ReadCount>0)and(FollowingByte=10)Then Inc(Position)
       Else If ReadCount>0Then Seek(F,Position-1);
     End;
     LineFinished:=True;
    End Else If CharacterByte=10Then LineFinished:=True
    Else If Length(LineText)<255Then LineText:=LineText+Chr(CharacterByte);
   End;
  End;
 End;
 Close(F);CharInPositions[StreamIndex]:=Position;
 RVText(LineText,ResultValue);
End;

Procedure LineOutValue(StreamName,SourceText:String;RequestedLine:LongInt;
 TextSpecified,LineSpecified:Boolean;Var ResultValue:RexxValue);
Var F:File;J,StreamIndex,ReadCount,WrittenCount:Integer;
 Position,CurrentLine,FileLength:LongInt;CharacterByte,FollowingByte:Byte;
 EndOfLine:Array[1..2]of Byte;
Begin
 If StreamName=''Then Begin
  If TextSpecified and(SourceText<>'')Then RxSay(SourceText);
  RVNum(0,ResultValue);Exit;
 End;
 StreamIndex:=0;
 For J:=1 To CharOutStreamCount Do
  If CharOutNames[J]=StreamName Then StreamIndex:=J;
 If StreamIndex=0Then Begin
  If CharOutStreamCount<MaxRoutineArgs Then Begin
   Inc(CharOutStreamCount);StreamIndex:=CharOutStreamCount;
   CharOutNames[StreamIndex]:=StreamName;CharOutPositions[StreamIndex]:=0;
  End Else StreamIndex:=1;
 End;
 If Not LineSpecified and((Not TextSpecified)or(SourceText=''))Then Begin
  CharOutPositions[StreamIndex]:=0;RVNum(0,ResultValue);Exit;
 End;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}
 If IoResult<>0Then Begin
  {$I-}Rewrite(F,1);{$I+}
  If IoResult<>0Then Begin RVNum(1,ResultValue);Exit;End;
 End;
 FileLength:=FileSize(F);
 If LineSpecified and(RequestedLine>0)Then Begin
  Position:=1;CurrentLine:=1;Seek(F,0);
  While(CurrentLine<RequestedLine)and(Position<=FileLength)Do Begin
   BlockRead(F,CharacterByte,1,ReadCount);
   If ReadCount=0Then Break;
   Inc(Position);
   If CharacterByte=13Then Begin
    If Position<=FileLength Then Begin
     BlockRead(F,FollowingByte,1,ReadCount);
     If(ReadCount>0)and(FollowingByte=10)Then Inc(Position)
      Else If ReadCount>0Then Seek(F,Position-1);
    End;
    Inc(CurrentLine);
   End Else If CharacterByte=10Then Inc(CurrentLine);
  End;
  EndOfLine[1]:=13;EndOfLine[2]:=10;
  While CurrentLine<RequestedLine Do Begin
   Seek(F,FileSize(F));BlockWrite(F,EndOfLine,2,WrittenCount);
   Inc(CurrentLine);Position:=FileSize(F)+1;
  End;
 End Else Begin
  Position:=CharOutPositions[StreamIndex];
  If Position=0Then Position:=FileLength+1;
 End;
 If Position<1Then Position:=1;
 If SourceText=''Then Begin
  Close(F);CharOutPositions[StreamIndex]:=Position;
  RVNum(0,ResultValue);Exit;
 End;
 Seek(F,Position-1);WrittenCount:=0;
 If SourceText<>''Then BlockWrite(F,SourceText[1],Length(SourceText),WrittenCount);
 If WrittenCount<>Length(SourceText)Then Begin
  Close(F);RVNum(1,ResultValue);Exit;
 End;
 EndOfLine[1]:=13;EndOfLine[2]:=10;
 BlockWrite(F,EndOfLine,2,WrittenCount);
 Close(F);
 If WrittenCount<>2Then RVNum(1,ResultValue)
 Else Begin
  CharOutPositions[StreamIndex]:=Position+Length(SourceText)+2;
  RVNum(0,ResultValue);
 End;
End;

Function StreamLineAtPosition(StreamName:String;Position:LongInt):LongInt;
Var F:File;CharacterByte:Byte;ReadCount,ErrorCode:Integer;
 BytesRead,LineNumber:LongInt;PreviousWasCR:Boolean;
Begin
 LineNumber:=1;BytesRead:=0;PreviousWasCR:=False;
 {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
 If ErrorCode<>0Then Begin StreamLineAtPosition:=0;Exit;End;
 While(BytesRead<Position-1)and(BytesRead<FileSize(F))Do Begin
  BlockRead(F,CharacterByte,1,ReadCount);
  If ReadCount=0Then Break;
  Inc(BytesRead);
  If CharacterByte=13Then Begin Inc(LineNumber);PreviousWasCR:=True;End
  Else If CharacterByte=10Then Begin
   If Not PreviousWasCR Then Inc(LineNumber);PreviousWasCR:=False;
  End Else PreviousWasCR:=False;
 End;
 Close(F);StreamLineAtPosition:=LineNumber;
End;

Procedure StreamValue(StreamName,OptionText,CommandText:String;
 ArgumentCount:Integer;Var ResultValue:RexxValue);
Var F:File;J,K,ErrorCode,ReadIndex,WriteIndex:Integer;
 FileLength,NewPosition,OffsetValue:LongInt;OptionCode:Char;
 UpperCommand,PositionText,ExpandedName:String;PositionCode:Char;
Begin
 StreamName:=Clean(StreamName);OptionText:=StrToUpper(Clean(OptionText));
 CommandText:=Clean(CommandText);UpperCommand:=StrToUpper(CommandText);
 If OptionText=''Then OptionCode:='S'Else OptionCode:=OptionText[1];
 ReadIndex:=0;WriteIndex:=0;
 For J:=1 To CharInStreamCount Do If CharInNames[J]=StreamName Then ReadIndex:=J;
 For J:=1 To CharOutStreamCount Do If CharOutNames[J]=StreamName Then WriteIndex:=J;
 If OptionCode='S'Then Begin
  If StreamName=''Then RVText('READY',ResultValue)
  Else Begin
   {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
   If ErrorCode=0Then Begin Close(F);RVText('READY',ResultValue);End
    Else RVText('NOTREADY',ResultValue);
  End;
  Exit;
 End;
 If OptionCode='D'Then Begin
  If StreamName=''Then RVText('READY',ResultValue)
  Else Begin
   {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
   If ErrorCode=0Then Begin Close(F);RVText('READY',ResultValue);End
    Else RVText('NOTREADY: FILE NOT FOUND',ResultValue);
  End;
  Exit;
 End;
 If OptionCode<>'C'Then Begin RVText('',ResultValue);Exit;End;

 If UpperCommand='QUERY EXISTS'Then Begin
  {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
  If ErrorCode=0Then Begin Close(F);ExpandedName:=FExpand(StreamName);RVText(ExpandedName,ResultValue);End
   Else RVText('',ResultValue);
  Exit;
 End;
 If UpperCommand='QUERY SIZE'Then Begin
  {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
  If ErrorCode=0Then Begin FileLength:=FileSize(F);Close(F);RVNum(FileLength,ResultValue);End
   Else RVNum(0,ResultValue);
  Exit;
 End;
 If UpperCommand='QUERY LINEPOS READ'Then Begin
  If ReadIndex=0Then RVNum(1,ResultValue)
   Else RVNum(StreamLineAtPosition(StreamName,CharInPositions[ReadIndex]),ResultValue);
  Exit;
 End;
 If UpperCommand='QUERY LINEPOS WRITE'Then Begin
  If WriteIndex=0Then RVNum(0,ResultValue)
   Else RVNum(StreamLineAtPosition(StreamName,CharOutPositions[WriteIndex]),ResultValue);
  Exit;
 End;
 If UpperCommand='CLOSE'Then Begin
  If ReadIndex>0Then Begin
   For J:=ReadIndex To CharInStreamCount-1 Do Begin
    CharInNames[J]:=CharInNames[J+1];CharInPositions[J]:=CharInPositions[J+1];
   End;
   Dec(CharInStreamCount);
  End;
  If WriteIndex>0Then Begin
   For J:=WriteIndex To CharOutStreamCount-1 Do Begin
    CharOutNames[J]:=CharOutNames[J+1];CharOutPositions[J]:=CharOutPositions[J+1];
   End;
   Dec(CharOutStreamCount);
  End;
  RVText('READY:',ResultValue);Exit;
 End;
 If(UpperCommand='RESET')or(UpperCommand='FLUSH')Then Begin
  If(UpperCommand='RESET')Then Begin
   If ReadIndex>0Then CharInPositions[ReadIndex]:=1;
   If WriteIndex>0Then CharOutPositions[WriteIndex]:=0;
  End;
  RVText('READY:',ResultValue);Exit;
 End;
 If Copy(UpperCommand,1,4)='OPEN'Then Begin
  {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
  If ErrorCode<>0Then Begin
   If(System.Pos('WRITE',UpperCommand)>0)or(System.Pos('APPEND',UpperCommand)>0)or
     (System.Pos('REPLACE',UpperCommand)>0)or(UpperCommand='OPEN')Then Begin
    {$I-}Rewrite(F,1);{$I+}ErrorCode:=IoResult;
   End;
  End Else If System.Pos('REPLACE',UpperCommand)>0Then Begin
   Close(F);{$I-}Rewrite(F,1);{$I+}ErrorCode:=IoResult;
  End;
  If ErrorCode<>0Then Begin RVText('ERROR',ResultValue);Exit;End;
  FileLength:=FileSize(F);Close(F);
  If ReadIndex=0Then Begin
   If CharInStreamCount<MaxRoutineArgs Then Begin
    Inc(CharInStreamCount);ReadIndex:=CharInStreamCount;
    CharInNames[ReadIndex]:=StreamName;
   End;
  End;
  If ReadIndex>0Then CharInPositions[ReadIndex]:=1;
  If WriteIndex=0Then Begin
   If CharOutStreamCount<MaxRoutineArgs Then Begin
    Inc(CharOutStreamCount);WriteIndex:=CharOutStreamCount;
    CharOutNames[WriteIndex]:=StreamName;
   End;
  End;
  If WriteIndex>0Then Begin
   If System.Pos('APPEND',UpperCommand)>0Then CharOutPositions[WriteIndex]:=FileLength+1
    Else CharOutPositions[WriteIndex]:=1;
  End;
  RVText('READY:',ResultValue);Exit;
 End;

 If Copy(UpperCommand,1,7)='READPOS'Then Begin
  PositionText:=Clean(Copy(CommandText,8,255));K:=ReadIndex;
 End Else If Copy(UpperCommand,1,8)='WRITEPOS'Then Begin
  PositionText:=Clean(Copy(CommandText,9,255));K:=WriteIndex;
 End Else Begin RVText('ERROR',ResultValue);Exit;End;
 If K=0Then Begin
  If Copy(UpperCommand,1,7)='READPOS'Then Begin
   If CharInStreamCount>=MaxRoutineArgs Then Begin RVText('ERROR',ResultValue);Exit;End;
   Inc(CharInStreamCount);K:=CharInStreamCount;CharInNames[K]:=StreamName;
   CharInPositions[K]:=1;
  End Else Begin
   If CharOutStreamCount>=MaxRoutineArgs Then Begin RVText('ERROR',ResultValue);Exit;End;
   Inc(CharOutStreamCount);K:=CharOutStreamCount;CharOutNames[K]:=StreamName;
   CharOutPositions[K]:=1;
  End;
 End;
 If Copy(UpperCommand,1,7)='READPOS'Then NewPosition:=CharInPositions[K]
  Else NewPosition:=CharOutPositions[K];
 If PositionText<>''Then Begin
  PositionCode:='=';
  If PositionText[1]in['=','+','-','<']Then Begin
   PositionCode:=PositionText[1];Delete(PositionText,1,1);PositionText:=Clean(PositionText);
  End;
  Val(PositionText,OffsetValue,ErrorCode);
  If ErrorCode<>0Then Begin RVText('ERROR',ResultValue);Exit;End;
  If PositionCode='='Then NewPosition:=OffsetValue
  Else If PositionCode='+'Then NewPosition:=NewPosition+OffsetValue
  Else If PositionCode='-'Then NewPosition:=NewPosition-OffsetValue
  Else Begin
   {$I-}Assign(F,StreamName);Reset(F,1);{$I+}ErrorCode:=IoResult;
   If ErrorCode=0Then Begin FileLength:=FileSize(F);Close(F);NewPosition:=FileLength-OffsetValue+1;End;
  End;
  If NewPosition<1Then NewPosition:=1;
  If Copy(UpperCommand,1,7)='READPOS'Then CharInPositions[K]:=NewPosition
   Else CharOutPositions[K]:=NewPosition;
 End;
 RVNum(NewPosition,ResultValue);
End;

Function CenterText(SourceText:String;TargetLength:Integer;PadText:String):String;
Var LeftCount,RightCount,StartPosition:Integer;PadChar:Char;
Begin
 If TargetLength<=0Then Begin CenterText:='';Exit;End;
 If PadText=''Then PadChar:=' ' Else PadChar:=PadText[1];
 If Length(SourceText)>TargetLength Then Begin
  StartPosition:=((Length(SourceText)-TargetLength)div 2)+1;
  CenterText:=Copy(SourceText,StartPosition,TargetLength);Exit;
 End;
 LeftCount:=(TargetLength-Length(SourceText))div 2;
 RightCount:=TargetLength-Length(SourceText)-LeftCount;
 CenterText:=RepeatCharacter(PadChar,LeftCount)+SourceText+RepeatCharacter(PadChar,RightCount);
End;

Procedure EPrimary(Var ResultValue:RexxValue);
Var Q:Char;S,Nm:String;N:Real;C,J,MinimumLength,LocalInvokeCount:Integer;
 FunctionByte:Byte;A,B,D,E:RexxValue;
 LocalInvokeArgs:Array[1..MaxRoutineArgs]of String;
Begin
 ESkip;
 If ExprPos>Length(ExprText)Then Begin
  RVText('',ResultValue);
  Exit;
 End;
 If ExprText[ExprPos]in['''','"']Then Begin
  Q:=ExprText[ExprPos];
  Inc(ExprPos);S:='';
  While ExprPos<=Length(ExprText)do Begin
   If ExprText[ExprPos]=Q Then Begin
    If(ExprPos<Length(ExprText))and(ExprText[ExprPos+1]=Q)Then Begin
     S:=S+Q;Inc(ExprPos,2);
    End
     Else
    Break;
   End
    Else
   Begin
    S:=S+ExprText[ExprPos];
    Inc(ExprPos);
   End;
  End;
  If ExprPos<=Length(ExprText)Then Inc(ExprPos);
  { 'hh'X et 'bbbb'B : chaines hexadecimales et binaires }
  If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]in['X','x','B','b'])and
    ((ExprPos=Length(ExprText))or Not(ExprText[ExprPos+1]in['A'..'Z','a'..'z','0'..'9','_','.']))Then Begin
   If ExprText[ExprPos]in['X','x']Then S:=HexToCharacter(S)
    Else S:=HexToCharacter(BinaryToHex(S));
   Inc(ExprPos);
  End;
  RVText(S,ResultValue);
  Exit;
 End;
 If ExprText[ExprPos]='('Then Begin
  Inc(ExprPos);
  ECompare(ResultValue);
  ESkip;
  If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]=')')Then Inc(ExprPos);
  Exit;
 End;
 If ExprText[ExprPos]='-'Then Begin Inc(ExprPos);EPrimary(A);RVNum(-A.Number,ResultValue);Exit;End;
 If ExprText[ExprPos]='+'Then Begin Inc(ExprPos);EPrimary(A);RVNum(A.Number,ResultValue);Exit;End;
 If(ExprText[ExprPos]in['\',#170])and(Copy(ExprText,ExprPos+1,1)<>'=')Then Begin
  Inc(ExprPos);EPrimary(A);If Truth(A)Then RVNum(0,ResultValue)Else RVNum(1,ResultValue);Exit;
 End;
 If ExprText[ExprPos]in['0'..'9','.']Then Begin
  S:='';
  While(ExprPos<=Length(ExprText))and(ExprText[ExprPos]in['0'..'9','.'])do Begin
   S:=S+ExprText[ExprPos];
   Inc(ExprPos);
  End;
  Val(S,N,C);
  If C<>0Then N:=0;
  RVNum(N,ResultValue);
  Exit;
 End;
 Nm:='';
 While(ExprPos<=Length(ExprText))and(ExprText[ExprPos]in['A'..'Z','a'..'z','0'..'9','_','.'])do Begin
  Nm:=Nm+ExprText[ExprPos];
  Inc(ExprPos);
 End;
 If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]='(')Then Begin
  Inc(ExprPos);LocalInvokeCount:=0;ESkip;
  While(ExprPos<=Length(ExprText))and(ExprText[ExprPos]<>')')and(LocalInvokeCount<MaxRoutineArgs)do Begin
   ECompare(A);Inc(LocalInvokeCount);LocalInvokeArgs[LocalInvokeCount]:=A.Text;ESkip;
   If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]=',')Then Begin Inc(ExprPos);ESkip;End Else Break;
  End;
  If ExprPos<=Length(ExprText)Then If ExprText[ExprPos]=')'Then Inc(ExprPos);
  InvokeArgCount:=LocalInvokeCount;
  For J:=1 To InvokeArgCount Do InvokeArgs[J]:=LocalInvokeArgs[J];
  If InvokeArgCount>0Then RVText(InvokeArgs[1],A)Else RVText('',A);
  If InvokeArgCount>1Then RVText(InvokeArgs[2],B)Else RVText('',B);
  If InvokeArgCount>2Then RVText(InvokeArgs[3],D)Else RVText('',D);
  If InvokeArgCount>3Then RVText(InvokeArgs[4],E)Else RVText('',E);
  Nm:=StrToUpper(Nm);
  C:=CommandIndex(Nm);If C<0Then FunctionByte:=255 Else FunctionByte:=Byte(C);
  Case FunctionByte Of
   0:Begin { ABBREV }
    If InvokeArgCount>2Then MinimumLength:=System.Trunc(D.Number)
     Else MinimumLength:=Length(B.Text);
    If MinimumLength<0Then MinimumLength:=0;
    If(Length(B.Text)>=MinimumLength)and(Length(B.Text)<=Length(A.Text))and
      (Copy(A.Text,1,Length(B.Text))=B.Text)Then RVNum(1,ResultValue)
     Else RVNum(0,ResultValue);
   End;
   1:RVNum(Abs(A.Number),ResultValue); { ABS }
   2:RVText(CurrentAddress,ResultValue); { ADDRESS }
   3:Begin { ARG }
    If InvokeArgCount=0Then RVNum(CurrentArgCount,ResultValue)
    Else Begin
     J:=System.Trunc(A.Number);
     If InvokeArgCount=1Then Begin
      If(J>=1)and(J<=CurrentArgCount)Then RVText(CurrentArgs[J],ResultValue)Else RVText('',ResultValue);
     End Else Begin
      S:=StrToUpper(B.Text);
      If S='E'Then Begin If(J>=1)and(J<=CurrentArgCount)Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);End
      Else If S='O'Then Begin If(J<1)or(J>CurrentArgCount)Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);End
      Else RVText('',ResultValue);
     End;
    End;
   End;
   4:RVText(BinaryToHex(A.Text),ResultValue); { B2X }
   5:Begin { BEEP }
    If InvokeArgCount=0Then BeepSound(800,200,ResultValue)
    Else If InvokeArgCount=1Then BeepSound(System.Trunc(A.Number),200,ResultValue)
    Else BeepSound(System.Trunc(A.Number),System.Trunc(B.Number),ResultValue);
   End;
   6:RVText(BitAndText(A.Text,B.Text,D.Text,InvokeArgCount>2),ResultValue); { BITAND }
   7:RVText(BitOrText(A.Text,B.Text,D.Text,InvokeArgCount>2),ResultValue); { BITOR }
   8:RVText(BitXorText(A.Text,B.Text,D.Text,InvokeArgCount>2),ResultValue); { BITXOR }
   9:Begin { CALL }
    { Forme fonctionnelle pratique: CALL('routine',arg1,...). Le premier
      argument est le nom et les suivants deviennent les arguments REXX. }
    S:=A.Text;
    If InvokeArgCount>0Then Begin
     For J:=1 To InvokeArgCount-1 Do InvokeArgs[J]:=InvokeArgs[J+1];
     Dec(InvokeArgCount);
    End;
    RVText(CallRoutine(S),ResultValue);
   End;
   10:RVText(CenterText(A.Text,System.Trunc(B.Number),D.Text),ResultValue); { CENTER }
   11:RVText(ChangeString(A.Text,B.Text,D.Text),ResultValue); { CHANGESTR }
   12:CharInValue(A.Text,System.Trunc(B.Number),System.Trunc(D.Number),
    InvokeArgCount>1,InvokeArgCount>2,ResultValue); { CHARIN }
   13:CharOutValue(A.Text,B.Text,System.Trunc(D.Number),InvokeArgCount>2,ResultValue); { CHAROUT }
   14:CharsValue(A.Text,ResultValue); { CHARS }
   15:RVNum(CompareText(A.Text,B.Text,D.Text),ResultValue); { COMPARE }
   16:ConditionValue(A.Text,ResultValue); { CONDITION }
   17:RVText(CopiesText(A.Text,System.Trunc(B.Number)),ResultValue); { COPIES }
   18:RVNum(CountStringOccurrences(A.Text,B.Text),ResultValue); { COUNTSTR }
   19:CharacterToDecimal(A.Text,System.Trunc(B.Number),InvokeArgCount>1,
    ResultValue); { C2D }
   20:RVText(CharacterToHex(A.Text),ResultValue); { C2X }
   21:DataTypeValue(A.Text,B.Text,InvokeArgCount>1,ResultValue); { DATATYPE }
   22:DateValue(A.Text,ResultValue); { DATE }
   23:RVText(DeleteStringPart(A.Text,System.Trunc(B.Number),
    System.Trunc(D.Number),InvokeArgCount>2),ResultValue); { DELSTR }
   24:RVText(DeleteWords(A.Text,System.Trunc(B.Number),System.Trunc(D.Number),
    InvokeArgCount>2),ResultValue); { DELWORD }
   25:RVNum(NumericDigitsValue,ResultValue); { DIGITS }
   26:DirectoryValue(A.Text,InvokeArgCount>0,ResultValue); { DIRECTORY }
   27:RVText(DecimalToCharacter(System.Trunc(A.Number),System.Trunc(B.Number),
    InvokeArgCount>1),ResultValue); { D2C }
   28:RVText(DecimalToHex(System.Trunc(A.Number),System.Trunc(B.Number),
    InvokeArgCount>1),ResultValue); { D2X }
   29:EndLocalValue(ResultValue); { ENDLOCAL }
   30:RVText(RexxErrorText(System.Trunc(A.Number)),ResultValue); { ERRORTEXT }
   31:RequestProgramExit(A,InvokeArgCount>0,ResultValue); { EXIT }
   32:RVText(FileSpecPart(A.Text,B.Text),ResultValue); { FILESPEC }
   33:RVText(NumericFormValue,ResultValue); { FORM }
   34:RVText(FormatRexxNumber(A.Number,A.Text,InvokeArgs[2],InvokeArgs[3],
    InvokeArgs[4],InvokeArgs[5],InvokeArgCount),ResultValue); { FORMAT }
   35:RVNum(NumericFuzzValue,ResultValue); { FUZZ }
   36:Begin { IF, forme fonctionnelle du repartiteur interne }
    If Truth(A)Then RVNum(1,ResultValue)Else RVNum(0,ResultValue);
   End;
   37:RVText(InsertText(A.Text,B.Text,System.Trunc(D.Number),
    System.Trunc(E.Number),InvokeArgCount>2,
    InvokeArgCount>3,InvokeArgCount>4,InvokeArgs[5]),ResultValue); { INSERT }
   38:RVNum(LastPosition(A.Text,B.Text,System.Trunc(D.Number),
    InvokeArgCount>2),ResultValue); { LASTPOS }
   39:RVText(Copy(A.Text,1,System.Trunc(B.Number)),ResultValue); { LEFT }
   40:RVNum(Length(A.Text),ResultValue); { LENGTH }
   41:LineInValue(A.Text,System.Trunc(B.Number),System.Trunc(D.Number),
    InvokeArgCount>1,InvokeArgCount>2,ResultValue); { LINEIN }
   42:LineOutValue(A.Text,B.Text,System.Trunc(D.Number),InvokeArgCount>1,
    InvokeArgCount>2,ResultValue); { LINEOUT }
   43:LinesValue(A.Text,ResultValue); { LINES }
   44:Begin { MAX }
    If A.Number>B.Number Then N:=A.Number Else N:=B.Number;RVNum(N,ResultValue);
   End;
   45:Begin { MIN }
    If A.Number<B.Number Then N:=A.Number Else N:=B.Number;RVNum(N,ResultValue);
   End;
   46:FunctionNotImplemented(FunctionByte,ResultValue); { OPTIONS }
   47:RVText(OverlayText(A.Text,B.Text,System.Trunc(D.Number),
    System.Trunc(E.Number),InvokeArgCount>2,InvokeArgCount>3,
    InvokeArgCount>4,InvokeArgs[5]),ResultValue); { OVERLAY }
   48:FunctionNotImplemented(FunctionByte,ResultValue); { PARSE }
   49:FunctionNotImplemented(FunctionByte,ResultValue); { PROCEDURE }
   50:RVNum(ForwardPosition(A.Text,B.Text,System.Trunc(D.Number),
    InvokeArgCount>2),ResultValue); { POS }
   51:FunctionNotImplemented(FunctionByte,ResultValue); { PULL }
   52:FunctionNotImplemented(FunctionByte,ResultValue); { PUSH }
   53:FunctionNotImplemented(FunctionByte,ResultValue); { QUEUE }
   54:RVNum(RexxQueueCount,ResultValue); { QUEUED }
   55:RandomValue(A,B,D,InvokeArgCount,ResultValue); { RANDOM }
   56:FunctionNotImplemented(FunctionByte,ResultValue); { RETURN }
   57:RVText(ReverseText(A.Text),ResultValue); { REVERSE }
   58:Begin { RIGHT }
    J:=Length(A.Text)-System.Trunc(B.Number)+1;If J<1Then J:=1;RVText(Copy(A.Text,J,255),ResultValue);
   End;
   59:FunctionNotImplemented(FunctionByte,ResultValue); { RXFUNCADD }
   60:FunctionNotImplemented(FunctionByte,ResultValue); { RXFUNCDROP }
   61:FunctionNotImplemented(FunctionByte,ResultValue); { RXFUNCQUERY }
   62:FunctionNotImplemented(FunctionByte,ResultValue); { RXMESSAGEBOX }
   63:FunctionNotImplemented(FunctionByte,ResultValue); { RXQUEUE }
   64:FunctionNotImplemented(FunctionByte,ResultValue); { RXWINEXEC }
   65:FunctionNotImplemented(FunctionByte,ResultValue); { SAY }
   66:FunctionNotImplemented(FunctionByte,ResultValue); { SELECT }
   67:SetLocalValue(ResultValue); { SETLOCAL }
   68:Begin { SIGN }
    If A.Number<0Then N:=-1 Else If A.Number>0Then N:=1 Else N:=0;RVNum(N,ResultValue);
   End;
   69:SourceLineValue(System.Trunc(A.Number),InvokeArgCount>0,
    ResultValue); { SOURCELINE }
   70:RVText(SpaceText(A.Text,System.Trunc(B.Number),InvokeArgCount>1,
    InvokeArgCount>2,D.Text),ResultValue); { SPACE }
   71:StreamValue(A.Text,B.Text,D.Text,InvokeArgCount,ResultValue); { STREAM }
   72:RVText(StripText(A.Text,B.Text,D.Text,InvokeArgCount>1,
    InvokeArgCount>2),ResultValue); { STRIP }
   73:RVText(SubStringText(A.Text,System.Trunc(B.Number),
    System.Trunc(D.Number),InvokeArgCount>2,InvokeArgCount>3,E.Text),
    ResultValue); { SUBSTR }
   74:RVText(SubWordText(A.Text,System.Trunc(B.Number),
    System.Trunc(D.Number),InvokeArgCount>2),ResultValue); { SUBWORD }
   75:SymbolValue(A.Text,ResultValue); { SYMBOL }
   76:FunctionNotImplemented(FunctionByte,ResultValue); { SYSADDREXXMACRO }
   77:FunctionNotImplemented(FunctionByte,ResultValue); { SYSBOOTDRIVE }
   78:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCLEARREXXMACROSPACE }
   79:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCLOSEEVENTSEM }
   80:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCLOSEMUTEXSEM }
   81:SysClearScreen(InvokeArgCount,ResultValue); { SYSCLS }
   82:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCREATEEVENTSEM }
   83:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCREATEMUTEXSEM }
   84:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCREATEOBJECT }
   85:SysCursorPosition(A,B,InvokeArgCount,ResultValue); { SYSCURPOS }
   86:FunctionNotImplemented(FunctionByte,ResultValue); { SYSCURSTATE }
   87:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDEREGISTEROBJECTCLASS }
   88:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDESTROYOBJECT }
   89:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDRIVEINFO }
   90:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDRIVEMAP }
   91:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDROPFUNCS }
   92:FunctionNotImplemented(FunctionByte,ResultValue); { SYSDROPREXXMACRO }
   93:SysDeleteFile(A.Text,ResultValue); { SYSFILEDELETE }
   94:FunctionNotImplemented(FunctionByte,ResultValue); { SYSFILETREE }
   95:SysSearchFile(A.Text,B.Text,D.Text,E.Text,InvokeArgCount,
    ResultValue); { SYSFILESEARCH }
   96:FunctionNotImplemented(FunctionByte,ResultValue); { SYSFILESYSTEMTYPE }
   97:FunctionNotImplemented(FunctionByte,ResultValue); { SYSGETEA }
   98:SysGetKeyValue(A.Text,B.Number,InvokeArgCount,ResultValue); { SYSGETKEY }
   99:FunctionNotImplemented(FunctionByte,ResultValue); { SYSGETMESSAGE }
   100:FunctionNotImplemented(FunctionByte,ResultValue); { SYSINI }
   101:FunctionNotImplemented(FunctionByte,ResultValue); { SYSLOADFUNCS }
   102:FunctionNotImplemented(FunctionByte,ResultValue); { SYSLOADREXXMACROSPACE }
   103:SysMakeDirectory(A.Text,ResultValue); { SYSMKDIR }
   104:FunctionNotImplemented(FunctionByte,ResultValue); { SYSOPENEVENTSEM }
   105:FunctionNotImplemented(FunctionByte,ResultValue); { SYSOPENMUTEXSEM }
   106:FunctionNotImplemented(FunctionByte,ResultValue); { SYSOS2VER }
   107:FunctionNotImplemented(FunctionByte,ResultValue); { SYSPOSTEVENTSEM }
   108:FunctionNotImplemented(FunctionByte,ResultValue); { SYSPULSEEVENTSEM }
   109:FunctionNotImplemented(FunctionByte,ResultValue); { SYSPUTEA }
   110:FunctionNotImplemented(FunctionByte,ResultValue); { SYSQUERYCLASSLIST }
   111:FunctionNotImplemented(FunctionByte,ResultValue); { SYSQUERYREXXMACRO }
   112:FunctionNotImplemented(FunctionByte,ResultValue); { SYSREGISTEROBJECTCLASS }
   113:FunctionNotImplemented(FunctionByte,ResultValue); { SYSRELEASEMUTEXSEM }
   114:FunctionNotImplemented(FunctionByte,ResultValue); { SYSREORDERREXXMACRO }
   115:FunctionNotImplemented(FunctionByte,ResultValue); { SYSREQUESTMUTEXSEM }
   116:FunctionNotImplemented(FunctionByte,ResultValue); { SYSRESETEVENTSEM }
   117:SysRemoveDirectory(A.Text,ResultValue); { SYSRMDIR }
   118:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSAVEREXXMACROSPACE }
   119:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSEARCHPATH }
   120:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSETICON }
   121:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSETOBJECTDATA }
   122:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSETPRIORITY }
   123:SysSleepValue(A.Number,InvokeArgCount>0,ResultValue); { SYSSLEEP }
   124:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSWITCHSESSION }
   125:FunctionNotImplemented(FunctionByte,ResultValue); { SYSSYSTEMDIRECTORY }
   126:FunctionNotImplemented(FunctionByte,ResultValue); { SYSTEMPFILENAME }
   127:FunctionNotImplemented(FunctionByte,ResultValue); { SYSTEXTSCREENREAD }
   128:FunctionNotImplemented(FunctionByte,ResultValue); { SYSTEXTSCREENSIZE }
   129:SysVolumeLabelValue(A.Text,ResultValue); { SYSVOLUMELABEL }
   130:FunctionNotImplemented(FunctionByte,ResultValue); { SYSWAITEVENTSEM }
   131:FunctionNotImplemented(FunctionByte,ResultValue); { SYSWAITNAMEDPIPE }
   132:FunctionNotImplemented(FunctionByte,ResultValue); { SYSWINVER }
   133:FunctionNotImplemented(FunctionByte,ResultValue); { THEN }
   134:TimeValue(A.Text,InvokeArgCount,ResultValue); { TIME }
   135:TraceValue(A.Text,InvokeArgCount,ResultValue); { TRACE }
   136:RVText(TranslateText(A.Text,B.Text,D.Text,E.Text,InvokeArgCount),
    ResultValue); { TRANSLATE }
   137:RVNum(System.Trunc(A.Number),ResultValue); { TRUNC }
   138:ValueFunction(A.Text,B.Text,D.Text,InvokeArgCount,ResultValue); { VALUE }
   139:FunctionNotImplemented(FunctionByte,ResultValue); { VAR }
   140:RVNum(VerifyText(A.Text,B.Text,D.Text,System.Trunc(E.Number),
    InvokeArgCount>2,InvokeArgCount>3),ResultValue); { VERIFY }
   141:RVText(SubWordText(A.Text,System.Trunc(B.Number),1,True),
    ResultValue); { WORD }
   142:RVNum(WordStartIndex(A.Text,System.Trunc(B.Number)),
    ResultValue); { WORDINDEX }
   143:RVNum(Length(SubWordText(A.Text,System.Trunc(B.Number),1,True)),
    ResultValue); { WORDLENGTH }
   144:RVNum(WordPhrasePosition(A.Text,B.Text,System.Trunc(D.Number),
    InvokeArgCount>2),ResultValue); { WORDPOS }
   145:RVNum(CountWords(A.Text),ResultValue); { WORDS }
   146:RVText(XRangeText(A.Text,B.Text,InvokeArgCount),ResultValue); { XRANGE }
   147:RVText(HexToBinary(A.Text),ResultValue); { X2B }
   148:RVText(HexToCharacter(A.Text),ResultValue); { X2C }
   149:HexToDecimal(A.Text,System.Trunc(B.Number),InvokeArgCount>1,
    ResultValue); { X2D }
   150:FunctionNotImplemented(FunctionByte,ResultValue); { DO }
   151:FunctionNotImplemented(FunctionByte,ResultValue); { ELSE }
   152:FunctionNotImplemented(FunctionByte,ResultValue); { END }
   153:FunctionNotImplemented(FunctionByte,ResultValue); { EXPOSE }
   154:FunctionNotImplemented(FunctionByte,ResultValue); { ITERATE }
   155:FunctionNotImplemented(FunctionByte,ResultValue); { LEAVE }
   156:FunctionNotImplemented(FunctionByte,ResultValue); { NAME }
   157:FunctionNotImplemented(FunctionByte,ResultValue); { NOP }
   158:FunctionNotImplemented(FunctionByte,ResultValue); { NUMERIC }
   159:FunctionNotImplemented(FunctionByte,ResultValue); { OTHERWISE }
   160:FunctionNotImplemented(FunctionByte,ResultValue); { SIGNAL }
   161:FunctionNotImplemented(FunctionByte,ResultValue); { WHEN }
   Else If FindRoutineLabel(Nm)>0Then RVText(CallRoutine(Nm),ResultValue)
    Else RVText(Nm,ResultValue);
  End;
  Exit;
 End;
 VarGet(Nm,ResultValue);
End;

Procedure EPower(Var ResultValue:RexxValue);
Var
 A,B:RexxValue;
 J:Integer;
 N:Real;
Begin
 EPrimary(A);
 ESkip;
 While Copy(ExprText,ExprPos,2)='**'do Begin
  Inc(ExprPos,2);
  EPrimary(B);N:=1;
  For J:=1To System.Trunc(B.Number)do N:=N*A.Number;RVNum(N,A);
  ESkip;
 End;
 ResultValue:=A;
End;

Procedure EMul(Var ResultValue:RexxValue);
Var A,B:RexxValue;Op:String[2];
Begin
 EPower(A);
 While True Do Begin
  ESkip;Op:='';
  If Copy(ExprText,ExprPos,2)='//'Then Begin
   Op:='//';
   Inc(ExprPos,2);
  End
   Else
  If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]in['*','/','%'])Then Begin
   Op:=ExprText[ExprPos];
   Inc(ExprPos);
  End;
  If Op=''Then Break;
  EPower(B);
  If Op='*'Then RVNum(A.Number*B.Number,A)Else
  If(Op='/')and(B.Number<>0)Then RVNum(A.Number/B.Number,A)Else
  If(Op='%')and(B.Number<>0)Then RVNum(System.Trunc(A.Number/B.Number),A)Else
  If(Op='//')and(B.Number<>0)Then RVNum(System.Trunc(A.Number)mod
System.Trunc(B.Number),A)Else RVNum(0,A);
 End;
 ResultValue:=A;
End;

Procedure EAdd(Var ResultValue:RexxValue);
Var A,B:RexxValue;O:Char;
Begin
 EMul(A);
 While True Do Begin
  ESkip;
  If(ExprPos>Length(ExprText))or Not(ExprText[ExprPos]in['+','-'])Then Break;
  O:=ExprText[ExprPos];Inc(ExprPos);
  EMul(B);
  If O='+'Then RVNum(A.Number+B.Number,A)
          Else RVNum(A.Number-B.Number,A);
 End;
 ResultValue:=A;
End;

{ Expressions : la priorite des operateurs de REXX (du plus faible au plus
  fort) est | et && (ou, ou exclusif), & (et), les comparaisons, la
  concatenation (||, blanc ou juxtaposition), + et -, * / % //, ** et les
  operateurs prefixes (- + \). ECompare analyse une expression complete
  (elle est aussi appelee pour les arguments et les parentheses). }

Function ECmpOp:String;
Const
 Ops:Array[1..18]of String[3]=('\==','\>>','\<<','>>=','<<=','==','>>','<<',
  '\=','<>','><','>=','<=','\>','\<','=','>','<');
Var J:Integer;
Begin
 ECmpOp:='';
 For J:=1 To 18 Do
  If Copy(ExprText,ExprPos,Length(Ops[J]))=Ops[J]Then Begin
   ECmpOp:=Ops[J];
   Exit;
  End;
End;

Function EOperandStart:Boolean;
Begin
 EOperandStart:=(ExprPos<=Length(ExprText))and
  (ExprText[ExprPos]in['''','"','(','A'..'Z','a'..'z','0'..'9','.','_','!','?','@','#','$']);
End;

Procedure EConcat(Var ResultValue:RexxValue);
Var A,B:RexxValue;Q:Integer;Blank:Boolean;
Begin
 EAdd(A);
 While True Do Begin
  ESkip;Q:=ExprPos;
  { les niveaux inferieurs ont deja saute les blancs : on regarde le
    caractere qui precede l'operande }
  Blank:=(Q>1)and(Q<=Length(ExprText)+1)and(ExprText[Q-1]in[' ',#9]);
  If Copy(ExprText,ExprPos,2)='||'Then Begin
   Inc(ExprPos,2);EAdd(B);RVText(A.Text+B.Text,A);
  End
   Else
  If EOperandStart Then Begin
   EAdd(B);
   If ExprPos=Q Then Break;
   If Blank Then RVText(A.Text+' '+B.Text,A)
          Else RVText(A.Text+B.Text,A);
  End
   Else
  Break;
 End;
 ResultValue:=A;
End;

{ comparaison : stricte (==, >>...) ou normale (nombres compares comme des
  nombres, sinon chaines sans les blancs aux extremites, completees par des
  blancs) }
Procedure ECmp(Var ResultValue:RexxValue);
Var A,B:RexxValue;O:String[3];T:Boolean;R:Integer;X,Y:String;
Begin
 EConcat(A);
 While True Do Begin
  ESkip;O:=ECmpOp;
  If O=''Then Break;
  Inc(ExprPos,Length(O));EConcat(B);
  If(O='==')or(O='\==')or(O='>>')or(O='<<')or(O='>>=')or(O='<<=')or
    (O='\>>')or(O='\<<')Then Begin
   If A.Text<B.Text Then R:=-1 Else If A.Text>B.Text Then R:=1 Else R:=0;
  End
   Else
  If A.IsNumber and B.IsNumber Then Begin
   If A.Number<B.Number Then R:=-1 Else If A.Number>B.Number Then R:=1 Else R:=0;
  End
   Else
  Begin
   X:=Clean(A.Text);Y:=Clean(B.Text);
   While Length(X)<Length(Y)Do X:=X+' ';
   While Length(Y)<Length(X)Do Y:=Y+' ';
   If X<Y Then R:=-1 Else If X>Y Then R:=1 Else R:=0;
  End;
  If(O='=')or(O='==')Then T:=R=0 Else
  If(O='\=')or(O='<>')or(O='><')or(O='\==')Then T:=R<>0 Else
  If(O='>')or(O='>>')Then T:=R>0 Else
  If(O='<')or(O='<<')Then T:=R<0 Else
  If(O='>=')or(O='>>=')or(O='\<')or(O='\<<')Then T:=R>=0
   Else T:=R<=0;
  If T Then RVNum(1,A)Else RVNum(0,A);
 End;
 ResultValue:=A;
End;

Procedure EAndE(Var ResultValue:RexxValue);
Var A,B:RexxValue;
Begin
 ECmp(A);
 While True Do Begin
  ESkip;
  If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]='&')and
    (Copy(ExprText,ExprPos,2)<>'&&')Then Begin
   Inc(ExprPos);ECmp(B);
   If Truth(A)and Truth(B)Then RVNum(1,A)Else RVNum(0,A);
  End
   Else
  Break;
 End;
 ResultValue:=A;
End;

Procedure ECompare(Var ResultValue:RexxValue);
Var A,B:RexxValue;
Begin
 EAndE(A);
 While True Do Begin
  ESkip;
  If Copy(ExprText,ExprPos,2)='&&'Then Begin
   Inc(ExprPos,2);EAndE(B);
   If Truth(A)<>Truth(B)Then RVNum(1,A)Else RVNum(0,A);
  End
   Else
  If(ExprPos<=Length(ExprText))and(ExprText[ExprPos]='|')and
    (Copy(ExprText,ExprPos,2)<>'||')Then Begin
   Inc(ExprPos);EAndE(B);
   If Truth(A)or Truth(B)Then RVNum(1,A)Else RVNum(0,A);
  End
   Else
  Break;
 End;
 ResultValue:=A;
End;

{ expression complete ; un caractere que l'analyseur ne reconnait pas est
  garde tel quel (aucune boucle sans fin sur une expression mal formee) }
Procedure Eval(S:String;Var ResultValue:RexxValue);
Var A,B:RexxValue;P:Integer;
Begin
 ExprText:=S;ExprPos:=1;ECompare(A);
 While ExprPos<=Length(ExprText)do Begin
  ESkip;
  If ExprPos>Length(ExprText)Then Break;
  P:=ExprPos;
  ECompare(B);
  If ExprPos=P Then Begin
   RVText(A.Text+ExprText[P],A);
   Inc(ExprPos);
  End
   Else
  RVText(A.Text+' '+B.Text,A);
 End;
 ResultValue:=A;
End;

Function Truth(V:RexxValue):Boolean;Begin If V.IsNumber Then Truth:=V.Number<>0 Else Truth:=(V.Text<>'')and(V.Text<>'0');End;
Function CommandIndex(N:String):Integer;
Var J:Integer;
Begin
 CommandIndex:=-1;N:=StrToUpper(Clean(N));
 For J:=Low(CommandList)To High(CommandList)Do
  If N=CommandList[J]Then Begin CommandIndex:=J;Exit;End;
End;

Function WordStart(S,W:String):Boolean;
Var
 U,FirstWord:String;P:Integer;
Begin
 U:=StrToUpper(Clean(S));
 W:=StrToUpper(W);
 P:=System.Pos(' ',W);If P=0Then FirstWord:=W Else FirstWord:=Copy(W,1,P-1);
 { Toute reconnaissance d'instruction passe par CommandList. Les mots qui
   n'y figurent pas ne peuvent donc pas etre pris accidentellement pour une
   commande REXX. }
 WordStart:=(CommandIndex(FirstWord)>=0)and(Copy(U,1,Length(W))=W)and
  ((Length(U)=Length(W))or(U[Length(W)+1]in[' ',#9]));
End;

Function ClauseStart(S,W:String):Boolean;
Var U:String;
Begin
 U:=StrToUpper(Clean(S));W:=StrToUpper(W);
 ClauseStart:=(Copy(U,1,Length(W))=W)and
  ((Length(U)=Length(W))or(U[Length(W)+1]in[' ',#9]));
End;

Function FindWord(S,W:String):Integer;
Var
 J,D:Integer;
 Q:Char;
 U:String;
Begin
 U:=StrToUpper(S);
 W:=StrToUpper(W);
 J:=1;D:=0;Q:=#0;FindWord:=0;
 While J<=Length(S)-Length(W)+1 Do Begin
  If Q<>#0 Then Begin
   If S[J]=Q Then Q:=#0;Inc(J);
  End
   Else
  If S[J]in['''','"']Then Begin
   Q:=S[J];Inc(J);
  End
   Else
  Begin
   If S[J]='('Then Inc(D)Else
   If S[J]=')'Then Dec(D);
   If(D=0)and(Copy(U,J,Length(W))=W)and((J=1)or(S[J-1]in[' ',#9]))and
     ((J+Length(W)>Length(S))or(S[J+Length(W)]in[' ',#9]))Then Begin
    FindWord:=J;
    Exit;
   End;
   Inc(J);
  End;
 End;
End;

Function BlockEnd(A,Z:Integer):Integer;
Var
 J,D:Integer;U:String;
Begin
 D:=1;J:=A;
 While J<=Z Do Begin
  U:=StrToUpper(Clean(PA[J]^));
  If WordStart(U,'DO')or WordStart(U,'SELECT')or
    (System.Pos(' THEN DO',U)>0)or WordStart(U,'ELSE DO')or
    WordStart(U,'OTHERWISE DO')Then Inc(D);
  If WordStart(U,'END')Then Begin
   Dec(D);
   If D=0Then Begin
    BlockEnd:=J;
    Exit;
   End;
  End;
  Inc(J);
 End;
 BlockEnd:=Z;
End;

Var
 LoopSignal:Byte;

Procedure ExecRange(A,Z:Integer);Forward;

Procedure ParseTemplate(Value,Template:String;MakeUpper:Boolean);
Const MaxParseTokens=64;
Var
 Tokens:Array[1..MaxParseTokens]of String;
 LiteralToken:Array[1..MaxParseTokens]of Boolean;
 TokenCount,J,K,P,CursorPos,EndPos,Code,AbsolutePos:Integer;
 Q:Char;Token,Piece:String;IsNumber:Boolean;
Begin
 If MakeUpper Then Value:=StrToUpper(Value);
 TokenCount:=0;J:=1;
 While(J<=Length(Template))and(TokenCount<MaxParseTokens)Do Begin
  While(J<=Length(Template))and(Template[J]in[' ',#9])Do Inc(J);
  If J>Length(Template)Then Break;
  Inc(TokenCount);LiteralToken[TokenCount]:=False;Token:='';
  If Template[J]in['''','"']Then Begin
   Q:=Template[J];Inc(J);LiteralToken[TokenCount]:=True;
   While(J<=Length(Template))and(Template[J]<>Q)Do Begin Token:=Token+Template[J];Inc(J);End;
   If(J<=Length(Template))and(Template[J]=Q)Then Inc(J);
  End Else
   While(J<=Length(Template))and Not(Template[J]in[' ',#9])Do Begin Token:=Token+Template[J];Inc(J);End;
  Tokens[TokenCount]:=Token;
 End;

 CursorPos:=1;J:=1;
 While J<=TokenCount Do Begin
  Token:=Tokens[J];IsNumber:=Token<>'';
  For K:=1 To Length(Token)Do If Not(Token[K]in['0'..'9'])Then IsNumber:=False;
  If LiteralToken[J] Then Begin
   P:=System.Pos(Token,Copy(Value,CursorPos,255));
   If P>0Then CursorPos:=CursorPos+P-1+Length(Token)Else CursorPos:=Length(Value)+1;
   Inc(J);Continue;
  End;
  If IsNumber Then Begin Val(Token,AbsolutePos,Code);CursorPos:=AbsolutePos;Inc(J);Continue;End;

  { Une variable est delimitee par le prochain litteral ou la prochaine
    position. Entre deux variables, elle recoit un mot; la derniere recoit
    tout le reste, conformement aux modeles PARSE de REXX. }
  If J=TokenCount Then Begin Piece:=Clean(Copy(Value,CursorPos,255));CursorPos:=Length(Value)+1;End
  Else If LiteralToken[J+1]Then Begin
   P:=System.Pos(Tokens[J+1],Copy(Value,CursorPos,255));
   If P>0Then Begin Piece:=Clean(Copy(Value,CursorPos,P-1));CursorPos:=CursorPos+P-1+Length(Tokens[J+1]);End
    Else Begin Piece:=Clean(Copy(Value,CursorPos,255));CursorPos:=Length(Value)+1;End;
   Inc(J);
  End Else Begin
   IsNumber:=Tokens[J+1]<>'';
   For K:=1 To Length(Tokens[J+1])Do If Not(Tokens[J+1][K]in['0'..'9'])Then IsNumber:=False;
   If IsNumber Then Begin
    Val(Tokens[J+1],AbsolutePos,Code);EndPos:=AbsolutePos-1;
    If EndPos<CursorPos Then Piece:=''Else Piece:=Clean(Copy(Value,CursorPos,EndPos-CursorPos+1));
    CursorPos:=AbsolutePos;Inc(J);
   End Else Begin
    While(CursorPos<=Length(Value))and(Value[CursorPos]in[' ',#9])Do Inc(CursorPos);
    EndPos:=CursorPos;While(EndPos<=Length(Value))and Not(Value[EndPos]in[' ',#9])Do Inc(EndPos);
    Piece:=Copy(Value,CursorPos,EndPos-CursorPos);CursorPos:=EndPos;
   End;
  End;
  If Token<>'.'Then VarSet(Token,Piece);
  Inc(J);
 End;
End;

Procedure RunAddressCommand(EnvironmentName,CommandText:String);
Var CommandProcessor:String;
Begin
 If CommandText=''Then Exit;
 If CurrentTraceSetting='C'Then RxSay('+++ '+CommandText);
 EnvironmentName:=StrToUpper(Clean(EnvironmentName));
 If(EnvironmentName='SYSTEM')or(EnvironmentName='COMMAND')or(EnvironmentName='CMD')or
   (EnvironmentName='OS2ENVIRONMENT')or(EnvironmentName='DOSENVIRONMENT')Then Begin
  VarSet('RC',RxIntStr(RxCommand(CommandText)));
 End Else Begin RxErr('Environnement ADDRESS non support'#130' : '+EnvironmentName);VarSet('RC','-3');End;
End;

Procedure ExecOne(S:String);
Var P,J:Integer;V:RexxValue;Name,Rest,ArgName,FirstWord,CommandText,OldAddress,
 SourceText,Template:String;Found,MakeUpper:Boolean;CommandByte:Byte;
Begin
 S:=Clean(S);If S=''Then Exit;
 P:=1;While(P<=Length(S))and(S[P]in['A'..'Z','a'..'z','_'])Do Inc(P);
 FirstWord:=Copy(S,1,P-1);J:=CommandIndex(FirstWord);
 If J<0Then CommandByte:=255 Else CommandByte:=Byte(J);
 If CommandByte=3Then Begin S:='PARSE UPPER '+S;CommandByte:=48;End;
 Case CommandByte Of
  2:Begin { ADDRESS }
   Rest:=Clean(Copy(S,8,255));
   If Rest=''Then Begin
    OldAddress:=CurrentAddress;CurrentAddress:=PreviousAddress;PreviousAddress:=OldAddress;
   End Else If ClauseStart(Rest,'VALUE')Then Begin
    Eval(Clean(Copy(Rest,6,255)),V);Name:=StrToUpper(V.Text);
    PreviousAddress:=CurrentAddress;CurrentAddress:=Name;
   End Else Begin
    P:=System.Pos(' ',Rest);
    If P=0Then Begin Name:=Rest;CommandText:='';End
     Else Begin Name:=Copy(Rest,1,P-1);CommandText:=Clean(Copy(Rest,P+1,255));End;
    Name:=StrToUpper(Name);PreviousAddress:=CurrentAddress;CurrentAddress:=Name;
    If CommandText<>''Then Begin Eval(CommandText,V);RunAddressCommand(CurrentAddress,V.Text);End;
   End;
  End;
  65:Begin { SAY }
   Eval(Copy(S,4,255),V);RxSay(V.Text);
  End;
  9:Begin { CALL }
   Rest:=Clean(Copy(S,5,255));P:=System.Pos(' ',Rest);
   If P>0Then Begin Name:=Copy(Rest,1,P-1);Rest:=Clean(Copy(Rest,P+1,255));End Else Begin Name:=Rest;Rest:='';End;
   InvokeArgCount:=0;
   While(Rest<>'')and(InvokeArgCount<MaxRoutineArgs)do Begin
    P:=System.Pos(',',Rest);If P>0Then Begin
     Eval(Copy(Rest,1,P-1),V);
     Delete(Rest,1,P);
     Rest:=Clean(Rest);
    End
     Else
    Begin
     Eval(Rest,V);
     Rest:='';
    End;
    Inc(InvokeArgCount);InvokeArgs[InvokeArgCount]:=V.Text;
   End;
   VarSet('RESULT',CallRoutine(Name));
  End;
  46:Begin { OPTIONS }
   Rest:=Clean(Copy(S,8,255));
   If Rest=''Then CurrentOptions:=''
   Else Begin
    Eval(Rest,V);
    CurrentOptions:=V.Text;
   End;
  End;
  51:Begin { PULL }
   PullQueue(Rest,Found);
   If Not Found Then Rest:=RxReadLine;
   ArgName:=Clean(Copy(S,5,255));
   If ArgName<>''Then ParseTemplate(Rest,ArgName,True);
  End;
  52:Begin { PUSH }
   Rest:=Clean(Copy(S,5,255));
   If Rest<>''Then Eval(Rest,V)Else RVText('',V);
   PushQueue(V.Text);
  End;
  53:Begin { QUEUE }
   Rest:=Clean(Copy(S,6,255));
   If Rest<>''Then Eval(Rest,V)Else RVText('',V);
   AppendQueue(V.Text);
  End;
  48:Begin { PARSE }
   Rest:=Clean(Copy(S,6,255));MakeUpper:=False;
   If ClauseStart(Rest,'UPPER')Then Begin
    MakeUpper:=True;Rest:=Clean(Copy(Rest,6,255));
   End;
   If ClauseStart(Rest,'ARG')Then Begin
    Rest:=Clean(Copy(Rest,4,255));J:=1;
    While Rest<>''Do Begin
     P:=System.Pos(',',Rest);
     If P>0Then Begin Template:=Clean(Copy(Rest,1,P-1));Delete(Rest,1,P);Rest:=Clean(Rest);End
      Else Begin Template:=Rest;Rest:='';End;
     If J<=CurrentArgCount Then SourceText:=CurrentArgs[J]Else SourceText:='';
     ParseTemplate(SourceText,Template,MakeUpper);Inc(J);
    End;
   End Else If ClauseStart(Rest,'VAR')Then Begin
    Rest:=Clean(Copy(Rest,4,255));P:=System.Pos(' ',Rest);
    If P>0Then Begin
     Name:=Copy(Rest,1,P-1);Template:=Clean(Copy(Rest,P+1,255));
     VarGet(Name,V);ParseTemplate(V.Text,Template,MakeUpper);
    End;
   End Else If ClauseStart(Rest,'VALUE')Then Begin
    Rest:=Clean(Copy(Rest,6,255));P:=FindWord(Rest,'WITH');
    If P>0Then Begin
     Eval(Clean(Copy(Rest,1,P-1)),V);Template:=Clean(Copy(Rest,P+4,255));
     ParseTemplate(V.Text,Template,MakeUpper);
    End;
   End Else If ClauseStart(Rest,'PULL')Then Begin
    Template:=Clean(Copy(Rest,5,255));PullQueue(SourceText,Found);
    If Not Found Then SourceText:=RxReadLine;
    ParseTemplate(SourceText,Template,MakeUpper);
   End Else If ClauseStart(Rest,'LINEIN')Then Begin
    Template:=Clean(Copy(Rest,7,255));SourceText:=RxReadLine;
    ParseTemplate(SourceText,Template,MakeUpper);
   End Else If ClauseStart(Rest,'VERSION')Then
    ParseTemplate('REXX-DEVCOOLS 1.0',Clean(Copy(Rest,8,255)),MakeUpper)
   Else If ClauseStart(Rest,'SOURCE')Then
    ParseTemplate('WINDOWS COMMAND '+FileName,Clean(Copy(Rest,7,255)),MakeUpper);
  End;
  56:Begin { RETURN }
   Rest:=Clean(Copy(S,7,255));
   If Rest<>''Then Eval(Rest,V)Else RVText('',V);
   If RoutineDepth>0Then Begin
    RoutineResult:=V.Text;
    RoutineReturning:=True;
   End
    Else
   RequestProgramExit(V,Rest<>'',V);
  End;
  49:; { PROCEDURE est traite lors de l'entree dans CallRoutine }
  135:Begin { TRACE }
   Rest:=Clean(Copy(S,6,255));
   If ClauseStart(Rest,'VALUE')Then Begin
    Eval(Clean(Copy(Rest,6,255)),V);
    CurrentTraceSetting:=NormalizeTraceSetting(V.Text);
   End Else CurrentTraceSetting:=NormalizeTraceSetting(Rest);
  End;
  158:Begin { NUMERIC }
   If WordStart(S,'NUMERIC DIGITS')Then Begin
    Rest:=Clean(Copy(S,15,255));If Rest=''Then NumericDigitsValue:=9
     Else Begin Eval(Rest,V);J:=System.Trunc(V.Number);If J>0Then NumericDigitsValue:=J;End;
    If NumericFuzzValue>=NumericDigitsValue Then NumericFuzzValue:=NumericDigitsValue-1;
   End Else If WordStart(S,'NUMERIC FUZZ')Then Begin
    Rest:=Clean(Copy(S,13,255));If Rest=''Then NumericFuzzValue:=0
     Else Begin Eval(Rest,V);J:=System.Trunc(V.Number);If(J>=0)and(J<NumericDigitsValue)Then NumericFuzzValue:=J;End;
   End Else If WordStart(S,'NUMERIC FORM')Then Begin
    Rest:=StrToUpper(Clean(Copy(S,13,255)));If Rest=''Then NumericFormValue:='SCIENTIFIC'
     Else If(Rest='SCIENTIFIC')or(Rest='ENGINEERING')Then NumericFormValue:=Rest;
   End;
  End;
  160:Begin { SIGNAL }
   If WordStart(S,'SIGNAL ON')Then Begin
    Rest:=Clean(Copy(S,10,255));P:=FindWord(Rest,'NAME');
    If P>0Then Begin Name:=StrToUpper(Clean(Copy(Rest,P+4,255)));Rest:=StrToUpper(Clean(Copy(Rest,1,P-1)));End
     Else Begin Rest:=StrToUpper(Rest);Name:=Rest;End;
    If Rest='HALT'Then Begin SignalHalt:=True;SignalHaltName:=Name;End
    Else If Rest='NOVALUE'Then Begin SignalNoValue:=True;SignalNoValueName:=Name;End
    Else If Rest='ERROR'Then Begin SignalError:=True;SignalErrorName:=Name;End
    Else If Rest='SYNTAX'Then Begin SignalSyntax:=True;SignalSyntaxName:=Name;End;
   End Else If WordStart(S,'SIGNAL OFF')Then Begin
    Rest:=StrToUpper(Clean(Copy(S,11,255)));If Rest='HALT'Then SignalHalt:=False
    Else If Rest='NOVALUE'Then SignalNoValue:=False Else If Rest='ERROR'Then SignalError:=False
    Else If Rest='SYNTAX'Then SignalSyntax:=False;
   End Else If WordStart(S,'SIGNAL VALUE')Then Begin
    Eval(Clean(Copy(S,13,255)),V);Name:=V.Text;SignalTargetLine:=FindRoutineLabel(Name);
   End Else Begin Name:=Clean(Copy(S,7,255));SignalTargetLine:=FindRoutineLabel(Name);End;
  End;
  157:; { NOP }
  155:LoopSignal:=1; { LEAVE }
  154:LoopSignal:=2; { ITERATE }
 31:Begin { EXIT }
   Rest:=Clean(Copy(S,5,255));
   If Rest<>''Then Begin Eval(Rest,V);RequestProgramExit(V,True,V);End
   Else Begin RVNum(0,V);RequestProgramExit(V,False,V);End;
  End;
  36:Begin { IF imbrique ou transmis comme clause simple }
   P:=FindWord(S,'THEN');
   If P=0Then RxErr('THEN manquant')
   Else Begin
    Eval(Copy(S,3,P-3),V);Rest:=Clean(Copy(S,P+4,255));
    J:=FindWord(Rest,'ELSE');
    If J>0Then Begin
     If Truth(V)Then ExecOne(Clean(Copy(Rest,1,J-1)))
     Else ExecOne(Clean(Copy(Rest,J+4,255)));
    End Else If Truth(V)Then ExecOne(Rest);
   End;
  End;
  Else Begin
   If S[Length(S)]=':'Then Exit;
   If S[1]in['''','"']Then Begin Eval(S,V);RunAddressCommand(CurrentAddress,V.Text);Exit;End;
   P:=System.Pos('=',S);If P>1Then Begin Eval(Copy(S,P+1,255),V);VarSet(Copy(S,1,P-1),V.Text);End
    Else RxErr('Commande non reconnue : '+S);
  End;
 End;
End;

{ Appelee avant et apres chaque clause : partage du processeur, pause et
  demande d'arret (menu Options -> Arreter le script). Avec SIGNAL ON HALT
  le programme saute a l'etiquette ; sinon il s'arrete. }
Procedure RxCheckHalt;
Begin
 RxPoll;
 If RxHaltReq Then Begin
  RxHaltReq:=False;
  If SignalHalt Then Begin
   SignalHalt:=False;
   CurrentConditionName:='HALT';CurrentConditionDescription:='';
   CurrentConditionInstruction:='SIGNAL';CurrentConditionStatus:='OFF';
   SignalTargetLine:=FindRoutineLabel(SignalHaltName);
   If SignalTargetLine=0Then Terminated:=True;
  End
   Else
  Begin
   RxErr('Programme REXX interrompu (HALT)');
   Terminated:=True;
  End;
 End;
End;

Procedure ExecRange(A,Z:Integer);
Var
 J,P,E,K,ToPos,ByPos,EqPos,RepeatCount:Integer;
 S,C,Act,LoopVar:String;
 V:RexxValue;Done:Boolean;
 LoopValue,LoopEnd,LoopStep:Real;
Begin
 J:=A;RxCheckHalt;
 While(J<=Z)and Not Terminated and Not RoutineReturning and(LoopSignal=0)do Begin
 S:=Clean(PA[J]^);
  If(S<>'')and(Copy(S,1,2)<>'/*')Then Begin
   If CurrentTraceSetting[1]in['A','I','R']Then RxSay('+++ '+S)
   Else If(CurrentTraceSetting='L')and(Length(S)>0)and
    (S[Length(S)]=':')Then RxSay('+++ '+S);
  End;
  If(S='')or(Copy(S,1,2)='/*')Then Inc(J) Else
  If WordStart(S,'IF')Then Begin
   P:=FindWord(S,'THEN');
   If P=0Then Begin
    RxErr('THEN manquant ligne '+RxIntStr(J));
    Inc(J);
   End
    Else
   Begin
    C:=Copy(S,3,P-3);
    Act:=Clean(Copy(S,P+4,255));
    Eval(C,V);
    If StrToUpper(Act)='DO'Then Begin
     E:=BlockEnd(J+1,Z);
     If Truth(V)Then ExecRange(J+1,E-1);J:=E+1;If(J<=Z)and WordStart(PA[J]^,'ELSE')Then Begin
      Act:=Clean(Copy(Clean(PA[J]^),5,255));If StrToUpper(Act)='DO'Then Begin
      E:=BlockEnd(J+1,Z);
      If Not Truth(V)Then ExecRange(J+1,E-1);
      J:=E+1;
     End
      Else
     Begin
      If Not Truth(V)Then ExecOne(Act);
      Inc(J);
     End;
    End;
   End
    Else
   Begin
    K:=FindWord(Act,'ELSE');
    If K>0Then Begin
     If Truth(V)Then ExecOne(Clean(Copy(Act,1,K-1)))
     Else ExecOne(Clean(Copy(Act,K+4,255)));
     Inc(J);
    End Else Begin
     If Truth(V)Then ExecOne(Act);
     Inc(J);
     If(J<=Z)and WordStart(PA[J]^,'ELSE')Then Begin
      If Not Truth(V)Then ExecOne(Copy(Clean(PA[J]^),5,255));
      Inc(J);
     End;
    End;
   End;
  End;
 End
  Else
 If WordStart(S,'SELECT')Then Begin
  E:=BlockEnd(J+1,Z);Done:=False;K:=J+1;
  While K<E Do Begin
   Act:=Clean(PA[K]^);
   If WordStart(Act,'WHEN')Then Begin
    P:=FindWord(Act,'THEN');
    If P=0Then Begin
     RxErr('THEN manquant ligne '+RxIntStr(K));
     Inc(K);
    End Else Begin
     C:=Clean(Copy(Act,P+4,255));
     If StrToUpper(C)='DO'Then Begin
      ToPos:=BlockEnd(K+1,E-1);
      If Not Done Then Begin
       Eval(Copy(Act,5,P-5),V);
       If Truth(V)Then Begin
        ExecRange(K+1,ToPos-1);
        Done:=True;
       End;
      End;
      K:=ToPos+1;
     End Else Begin
      If Not Done Then Begin
       Eval(Copy(Act,5,P-5),V);
       If Truth(V)Then Begin
        ExecOne(C);
        Done:=True;
       End;
      End;
      Inc(K);
     End;
    End;
   End Else If WordStart(Act,'OTHERWISE')Then Begin
    C:=Clean(Copy(Act,10,255));
    If StrToUpper(C)='DO'Then Begin
     ToPos:=BlockEnd(K+1,E-1);
     If Not Done Then Begin ExecRange(K+1,ToPos-1);Done:=True;End;
     K:=ToPos+1;
    End Else Begin
     If Not Done Then Begin ExecOne(C);Done:=True;End;
     Inc(K);
    End;
   End Else Inc(K);
  End;
  If Not Done Then RxErr('WHEN ou OTHERWISE attendu ligne '+RxIntStr(J));
  J:=E+1;
 End
  Else
 If WordStart(S,'DO WHILE')or WordStart(S,'DO UNTIL')Then Begin
  E:=BlockEnd(J+1,Z);
  C:=Copy(S,9,255);
  Repeat
   Eval(C,V);
   If WordStart(S,'DO WHILE')Then Begin
    If Not Truth(V)Then Break;
   End
    Else
   If Truth(V)Then Break;
   LoopSignal:=0;ExecRange(J+1,E-1);If SignalTargetLine>0Then Break;
   If LoopSignal=1Then Begin
    LoopSignal:=0;
    Break;
   End;
   If LoopSignal=2Then LoopSignal:=0;
  Until Terminated;J:=E+1;
 End
  Else
 If WordStart(S,'DO FOREVER')Then Begin
  E:=BlockEnd(J+1,Z);
  Repeat
   LoopSignal:=0;ExecRange(J+1,E-1);If SignalTargetLine>0Then Break;
   If LoopSignal=1Then Begin
    LoopSignal:=0;
    Break;
   End;
   If LoopSignal=2Then LoopSignal:=0;
   Until Terminated;
   J:=E+1;
  End
   Else
  If WordStart(S,'DO')and(System.Pos('=',S)>0)and(FindWord(S,'TO')>0)Then Begin
   E:=BlockEnd(J+1,Z);
   EqPos:=System.Pos('=',S);
   ToPos:=FindWord(S,'TO');
   ByPos:=FindWord(S,'BY');
   LoopVar:=Clean(Copy(S,3,EqPos-3));
   Eval(Copy(S,EqPos+1,ToPos-EqPos-1),V);LoopValue:=V.Number;
   If ByPos>0Then Begin
    Eval(Copy(S,ToPos+2,ByPos-ToPos-2),V);LoopEnd:=V.Number;
    Eval(Copy(S,ByPos+2,255),V);LoopStep:=V.Number;
   End
    Else
   Begin
    Eval(Copy(S,ToPos+2,255),V);LoopEnd:=V.Number;
    LoopStep:=1;
   End;
   If LoopStep=0Then LoopStep:=1;
   While (((LoopStep>0)and(LoopValue<=LoopEnd))or((LoopStep<0)and(LoopValue>=LoopEnd)))and Not Terminated Do Begin
    VarSet(LoopVar,NumToText(LoopValue));LoopSignal:=0;ExecRange(J+1,E-1);If SignalTargetLine>0Then Break;
    If LoopSignal=1Then Begin LoopSignal:=0;Break;End;
    If LoopSignal=2Then LoopSignal:=0;
    LoopValue:=LoopValue+LoopStep;
   End;
   J:=E+1;
  End
   Else
  If WordStart(S,'DO')and(Clean(Copy(S,3,255))<>'')Then Begin
   E:=BlockEnd(J+1,Z);
   Eval(Copy(S,3,255),V);RepeatCount:=System.Trunc(V.Number);
   For K:=1 To RepeatCount Do Begin
    LoopSignal:=0;
    ExecRange(J+1,E-1);If SignalTargetLine>0Then Break;
    If LoopSignal=1Then Begin
     LoopSignal:=0;
     Break;
    End;
    If LoopSignal=2Then LoopSignal:=0;
    If Terminated Then Break;
   End;
   J:=E+1;
  End
  Else
  If WordStart(S,'DO')Then Begin
   E:=BlockEnd(J+1,Z);
   ExecRange(J+1,E-1);
   J:=E+1;
  End
   Else
  If WordStart(S,'END')or WordStart(S,'ELSE')Then Inc(J)
   Else
  Begin
   ExecOne(S);
   Inc(J);
  End;
  RxCheckHalt;
  If SignalTargetLine>0Then Begin
   If(SignalTargetLine>=A)and(SignalTargetLine<=Z)Then Begin J:=SignalTargetLine+1;SignalTargetLine:=0;End
    Else Exit;
  End;
 End;
End;

Function FindRoutineLabel(Name:String):Integer;
Var J:Integer;S:String;
Begin
 FindRoutineLabel:=0;Name:=StrToUpper(Clean(Name));
 For J:=1 To NumberLine Do Begin
  S:=Clean(PA[J]^);
  If(Length(S)>1)and(S[Length(S)]=':')Then
   If StrToUpper(Clean(Copy(S,1,Length(S)-1)))=Name Then Begin FindRoutineLabel:=J;Exit;End;
 End;
End;

Function CallRoutine(Name:String):String;
Var
 LabelLine,EndLine,J,K,SavedArgCount,SavedExprPos,
  SavedInvokeCount:Integer;
 S,ProcedureText,ExposeName:String;
 SavedReturning,HasProcedure:Boolean;
 SavedResult,SavedExprText:String;
 SavedVariables:PRexxVariable;
 VariableEntry:PRexxVariable;
 ExposedHead,ExposedEntry,NextExposed:PExposedVariable;
 SavedArgs,SavedInvokeArgs:Array[1..MaxRoutineArgs]of String;
Begin
 Name:=StrToUpper(Clean(Name));LabelLine:=FindRoutineLabel(Name);
 If LabelLine=0Then Begin CallRoutine:=Name;Exit;End;
 If RoutineDepth>=RxMaxDepth Then Begin
  RxErr('Trop de niveaux d''appel imbriqu'#130's ('+Name+')');
  Terminated:=True;CallRoutine:='';Exit;
 End;

 { Sauvegarder tout l'etat que l'evaluation recursive peut modifier. }
 SavedExprText:=ExprText;SavedExprPos:=ExprPos;
 SavedReturning:=RoutineReturning;SavedResult:=RoutineResult;
 SavedArgCount:=CurrentArgCount;
 For J:=1 To MaxRoutineArgs Do Begin
  SavedArgs[J]:=CurrentArgs[J];
  SavedInvokeArgs[J]:=InvokeArgs[J];
  If J<=InvokeArgCount Then CurrentArgs[J]:=InvokeArgs[J]Else CurrentArgs[J]:='';
 End;
 CurrentArgCount:=InvokeArgCount;SavedInvokeCount:=InvokeArgCount;

 EndLine:=NumberLine;
 For J:=LabelLine+1 To NumberLine Do Begin
  S:=Clean(PA[J]^);
  If(Length(S)>1)and(S[Length(S)]=':')Then Begin EndLine:=J-1;Break;End;
 End;

 J:=LabelLine+1;
 While(J<=EndLine)and(Clean(PA[J]^)='')Do Inc(J);
 ProcedureText:='';HasProcedure:=False;ExposedHead:=Nil;
 If(J<=EndLine)and WordStart(Clean(PA[J]^),'PROCEDURE')Then Begin
  HasProcedure:=True;ProcedureText:=Clean(Copy(Clean(PA[J]^),10,255));
  If WordStart(ProcedureText,'EXPOSE')Then Begin
   ProcedureText:=Clean(Copy(ProcedureText,7,255));
   While ProcedureText<>''Do Begin
    K:=1;
    While(K<=Length(ProcedureText))and not(ProcedureText[K]in[' ',#9])Do Inc(K);
    ExposeName:=Copy(ProcedureText,1,K-1);
    Delete(ProcedureText,1,K-1);
    While(Length(ProcedureText)>0)and(ProcedureText[1]in[' ',#9])Do
     Delete(ProcedureText,1,1);
    If ExposeName<>''Then Begin
     New(ExposedEntry);
     ExposedEntry^.Name:=StrToUpper(ExposeName);
     ExposedEntry^.Value:='';
     ExposedEntry^.Next:=ExposedHead;
     ExposedHead:=ExposedEntry;
    End;
   End;
  End;
 End;

 If HasProcedure Then Begin
  SavedVariables:=Variables;Variables:=Nil;
  ExposedEntry:=ExposedHead;
  While ExposedEntry<>Nil Do Begin
   VariableEntry:=VarFind(SavedVariables,ExposedEntry^.Name);
   If VariableEntry<>Nil Then ExposedEntry^.Value:=VariableEntry^.Value;
   VarSet(ExposedEntry^.Name,ExposedEntry^.Value);
   ExposedEntry:=ExposedEntry^.Next;
  End;
 End;

 RoutineReturning:=False;RoutineResult:='';Inc(RoutineDepth);
 ExecRange(LabelLine+1,EndLine);
 Dec(RoutineDepth);
 CallRoutine:=RoutineResult;

 If HasProcedure Then Begin
  ExposedEntry:=ExposedHead;
  While ExposedEntry<>Nil Do Begin
   VariableEntry:=VarFind(Variables,ExposedEntry^.Name);
   If VariableEntry<>Nil Then ExposedEntry^.Value:=VariableEntry^.Value
    Else ExposedEntry^.Value:='';
   ExposedEntry:=ExposedEntry^.Next;
  End;
  FreeVariables(Variables);Variables:=SavedVariables;
  ExposedEntry:=ExposedHead;
  While ExposedEntry<>Nil Do Begin
   VarSet(ExposedEntry^.Name,ExposedEntry^.Value);
   ExposedEntry:=ExposedEntry^.Next;
  End;
 End;

 ExposedEntry:=ExposedHead;
 While ExposedEntry<>Nil Do Begin
  NextExposed:=ExposedEntry^.Next;
  Dispose(ExposedEntry);
  ExposedEntry:=NextExposed;
 End;

 CurrentArgCount:=SavedArgCount;InvokeArgCount:=SavedInvokeCount;
 For J:=1 To MaxRoutineArgs Do Begin CurrentArgs[J]:=SavedArgs[J];InvokeArgs[J]:=SavedInvokeArgs[J];End;
 RoutineReturning:=SavedReturning;RoutineResult:=SavedResult;
 ExprText:=SavedExprText;ExprPos:=SavedExprPos;
End;

Procedure ExecuteCommand;Begin
 Variables:=Nil;
 RexxQueueHead:=Nil;RexxQueueTail:=Nil;RexxQueueCount:=0;
 Terminated:=False;
 ProgramExitRequested:=False;ProgramExitCode:=0;
 LoopSignal:=0;
 CurrentArgCount:=InitialArgCount;
 For I:=1 To MaxRoutineArgs Do CurrentArgs[I]:=InitialArgs[I];
 InvokeArgCount:=0;RoutineReturning:=False;RoutineResult:='';RoutineDepth:=0;
 NumericDigitsValue:=9;NumericFuzzValue:=0;NumericFormValue:='SCIENTIFIC';
 SignalTargetLine:=0;SignalHalt:=False;SignalNoValue:=False;SignalError:=False;SignalSyntax:=False;
 SignalHaltName:='HALT';SignalNoValueName:='NOVALUE';SignalErrorName:='ERROR';SignalSyntaxName:='SYNTAX';
 CurrentConditionName:='';CurrentConditionDescription:='';
 CurrentConditionInstruction:='';CurrentConditionStatus:='';
 CurrentAddress:='SYSTEM';PreviousAddress:='SYSTEM';
 CurrentOptions:='';
 CurrentTraceSetting:='N';
 TimeElapsedStart:=CurrentTimeSeconds;
 CharInStreamCount:=0;
 CharOutStreamCount:=0;
 LocalEnvironments:=Nil;
 If NumberLine>0Then ExecRange(1,NumberLine);
 RestoreLocalEnvironments;
 FreeQueue;
 FreeVariables(Variables);
End;


{ ==================================================================== }
{ Fil de l'interpreteur                                                 }
{ ==================================================================== }

Var
  ScriptName : String;                 { nom du fichier (sans chemin) }
  ScriptArgs : String;
  ThreadTid : LongInt;

{ efface le programme charge (pour Relancer) }
Procedure FreeProgram;
Var J : Integer;
Begin
  For J := 1 To NumberLine Do
    If PA[J] <> Nil Then
    Begin
      FreeMem(PA[J], Length(PA[J]^) + 1);
      PA[J] := Nil;
    End;
  NumberLine := 0; CurrNumberLine := 0;
End;

Function RxThread(Arg : LongInt) : LongInt;
Var Sv, Mk : LongInt;
Begin
  RxThread := 0;
  { exceptions du x87 masquees dans ce fil (debordement, division par zero,
    operation invalide) : un calcul REXX ne doit pas arreter PMREXX }
  Sv := 0; Mk := 0;
  asm
    fnstcw Sv
    mov eax,Sv
    or eax,3Fh
    mov Mk,eax
    fldcw Mk
  end;
  RxYieldT := MsCount; RxYieldN := 0;
  FreeProgram;
  LoadCommand;
  If NumberLine > 0 Then ExecuteCommand;
  If ProgramExitRequested Then RxExit := ProgramExitCode Else RxExit := 0;
  RxRunning := False;
  RxDone := True;
  OutDirty := True;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Var
  CW, CH, PaintH : LongInt;            { taille de la zone client }
  PT, PB : LongInt;                    { haut et bas de la zone de sortie (Y vers le bas) }
  TxX : LongInt;
  StH, InH : LongInt;                  { ligne d'etat, ligne de saisie }
  LastState : LongInt;
  ModalOn : Boolean;
  TimerOn : Boolean;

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

Procedure Line(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := PaintH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P[0]));
End;

{ cadre en relief (Up) ou en creux }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then
  Begin
    A := ClrHi; B := ClrShadow;
  End
  Else
  Begin
    A := ClrShadow; B := ClrHi;
  End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Txt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

Function PaneRows : LongInt;
Begin
  PaneRows := MaxI(1, (PB - PT - 4) Div ChH);
End;

Function MaxScroll : LongInt;
Begin
  MaxScroll := MaxI(0, OutCount - PaneRows);
End;

Procedure Layout;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  StH := 20; InH := 30;
  PT := 2;
  PB := CH - StH - InH - 2;
  If PB < PT + ChH + 4 Then PB := PT + ChH + 4;
  TxX := 6;
  OutCols := MaxI(20, (CW - SbW - 4 - TxX - 4) Div ChW);
  { coordonnees de PM (origine en bas a gauche) }
  Dummy := WinSetWindowPos(OutSb, HWND_TOP, CW - SbW - 3, CH - PB + 1, SbW, PB - PT - 2,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(Inp, HWND_TOP, 76, StH + 4, CW - 82, InH - 8, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
End;

Procedure SyncScroll;
Var N, V, M : LongInt;
Begin
  If MainWnd = 0 Then Exit;
  N := OutCount;
  V := PaneRows;
  M := MaxScroll;
  If OutScroll > M Then OutScroll := M;
  If OutScroll < 0 Then OutScroll := 0;
  Dummy := WinSendMsg(OutSb, SBM_SETSCROLLBAR, M - OutScroll, Mk2(0, M));
  Dummy := WinSendMsg(OutSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
End;

Function StateText : String;
Begin
  If RxDone Then
    StateText := 'Programme REXX termin'#130' (code de retour ' + IStr(RxExit) + ')'
  Else If Not RxRunning Then StateText := 'Pr'#136't'
  Else If RxPaused Then StateText := 'En pause (Options -> Pause pour reprendre)'
  Else If InWait Then StateText := 'Entr'#130'e attendue : tapez une ligne puis Entr'#130'e'
  Else StateText := 'Ex'#130'cution de ' + ScriptName + '...';
End;

Function StateCode : LongInt;
Begin
  If RxDone Then StateCode := 1
  Else If Not RxRunning Then StateCode := 2
  Else If RxPaused Then StateCode := 3
  Else If InWait Then StateCode := 4
  Else StateCode := 5;
End;

Procedure PaintAll(H : LongInt);
Var Hps, Y, N, K, C, Rows : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { fond gris de la fenetre }
  Bar(Hps, 0, 0, CW, PT, ClrFace);
  Bar(Hps, 0, PB, CW, CH, ClrFace);
  Bar(Hps, 0, PT, 2, PB, ClrFace);
  Bar(Hps, CW - 2, PT, CW, PB, ClrFace);
  { zone de sortie (blanche, en creux) }
  Bar(Hps, 3, PT + 1, CW - SbW - 3, PB - 1, ClrWhite);
  Bevel(Hps, 2, PT, CW - 2, PB, False);
  Rows := PaneRows;
  N := OutCount - OutScroll - Rows;
  If N < 0 Then N := 0;
  Y := PT + 3;
  K := 0;
  While (K < Rows) And (N < OutCount - OutScroll) Do
  Begin
    C := OutClr[OutIndex(N)];
    Case C Of
      OC_ERR : C := ClrRed;
      OC_INPUT : C := ClrBlue;
      OC_CMD : C := ClrGray;
      OC_INFO : C := ClrGreen;
    Else
      C := ClrBlack;
    End;
    Txt(Hps, TxX, Y, OutLine[OutIndex(N)], C);
    Y := Y + ChH;
    Inc(N);
    Inc(K);
  End;
  { ligne de saisie }
  Txt(Hps, 8, PB + 8, 'Entr'#130'e :', ClrBlack);
  { ligne d'etat }
  Line(Hps, 0, CH - StH - 1, CW - 1, CH - StH - 1, ClrShadow);
  Line(Hps, 0, CH - StH, CW - 1, CH - StH, ClrHi);
  If InWait And Not RxPaused Then C := ClrNavy Else C := ClrBlack;
  Txt(Hps, 8, CH - StH + 2, StateText, C);
  If OutScroll > 0 Then
    Txt(Hps, CW - 26 * ChW, CH - StH + 2, '(' + IStr(OutScroll) + ' lignes plus bas)', ClrGray);
  Dummy := WinEndPaint(Hps);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

Procedure UpdateTitle;
Var S : String;
Begin
  If ScriptName = '' Then S := AppTitle Else S := ScriptName + ' - ' + AppTitle;
  If RxDone Then S := S + ' (termin'#130')';
  Dummy := WinSetWindowText(Frame, Z(S));
End;

{ ==================================================================== }
{ Menus (modeles de PM : MENUTEMPLATE)                                  }
{ ==================================================================== }

Var
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdr, MnOuter : Array[0..3] Of LongInt;
  MenuBar : LongInt;

Procedure PutW(A, V : LongInt);
Begin
  PByt(A)^ := V And 255; PByt(A + 1)^ := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MItemA(Id : LongInt; S : String; Attr : LongInt);
Begin
  If MnLen > 4000 Then Exit;
  If Id = 0 Then PutW(LongInt(@MnTpl) + MnLen, MIS_SEPARATOR) Else PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT);
  PutW(LongInt(@MnTpl) + MnLen + 2, Attr);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MItem(Id : LongInt; S : String);
Begin
  MItemA(Id, S, 0);
End;

Procedure MSep;
Begin
  MItemA(0, '', 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT Or MIS_SUBMENU);
  PutW(LongInt(@MnTpl) + MnLen + 2, 0);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 2, 0);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
End;

Function MDone(Owner : LongInt) : LongInt;
Begin
  PutW(LongInt(@MnTpl), MnLen); PutW(LongInt(@MnTpl) + 2, 0); PutW(LongInt(@MnTpl) + 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure BuildMenuBar;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_SAVE, '~Enregistrer la sortie sous...');
  MSep;
  MItem(CM_EXIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_EDIT, '~'#144'dition');
  MItem(CM_COPY, '~Copier la sortie');
  MSep;
  MItem(CM_CLEAR, '~Effacer la sortie');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_PAUSE, '~Pause');
  MItem(CM_HALT, '~Arr'#136'ter le script'#9'Ctrl+Pause');
  MSep;
  MItem(CM_RERUN, '~Relancer le script');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELP, '~Utilisation de PMREXX');
  MSep;
  MItem(CM_ABOUT, '~A propos de PMREXX');
  MSubEnd;
  MenuBar := MDone(Frame);
End;

{ attribut d'un article (il est cherche dans les sous-menus par PM) }
Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If MenuBar = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy := WinSendMsg(MenuBar, MM_SETITEMATTR, Id Or $10000, Mask Or (V Shl 16));
End;

Procedure UpdateMenus;
Begin
  MAttr(CM_PAUSE, MIA_CHECKED, RxPaused);
  MAttr(CM_PAUSE, MIA_DISABLED, Not RxRunning);
  MAttr(CM_HALT, MIA_DISABLED, Not RxRunning);
  MAttr(CM_RERUN, MIA_DISABLED, RxRunning Or (ScriptName = ''));
End;

{ ==================================================================== }
{ Boites (cadre de boite, controles de PM)                              }
{ ==================================================================== }

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DlgEdit : LongInt;
  DlgVal : String;

Procedure TimerOff;
Begin
  If TimerOn Then Dummy := WinStopTimer(Hab, MainWnd, 1);
  TimerOn := False;
End;

Procedure TimerOnAgain;
Begin
  If Not TimerOn Then Dummy := WinStartTimer(Hab, MainWnd, 1, 100);
  TimerOn := True;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  ModalOn := True;
  TimerOff;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  ModalOn := False;
  TimerOnAgain;
  Invalidate;
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk, OldH : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          OldH := PaintH;
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          Line(Hps, 8, Rc[3] - 46, Rc[2] - 9, Rc[3] - 46, ClrShadow);
          Line(Hps, 8, Rc[3] - 45, Rc[2] - 9, Rc[3] - 45, ClrHi);
          Dummy := WinEndPaint(Hps);
          PaintH := OldH;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          Begin
            ZeroB(LongInt(@TxtBuf), 260);
            Dummy := WinQueryWindowText(DlgEdit, 255, LongInt(@TxtBuf));
            DlgVal := GetZ(LongInt(@TxtBuf));
            DlgRes := 1; DlgDone := True;
          End;
        2 :
          Begin
            DlgRes := 2; DlgDone := True;
          End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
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

{ saisie d'une ligne : rend False si Annuler }
Function InputBox(Title, Prompt, Prompt2 : String; Var S : String) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, Q, Y : LongInt;
Begin
  InputBox := False;
  DlgDone := False; DlgRes := 2; DlgVal := S;
  DlgW := 460; DlgH := 124;
  If Prompt2 <> '' Then DlgH := 146;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'RxDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  If DlgFrm = 0 Then Exit;
  ModalOn := True;
  TimerOff;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := DlgW; Rc[3] := DlgH;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Gray(DMake(WC_STATIC, Prompt, SS_TEXT Or DT_VCENTER, 12, 10, DlgW - 24, 22, 0));
  Y := 38;
  If Prompt2 <> '' Then
  Begin
    Gray(DMake(WC_STATIC, Prompt2, SS_TEXT Or DT_VCENTER, 12, 32, DlgW - 24, 22, 0));
    Y := 60;
  End;
  DlgEdit := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, 12, Y, DlgW - 24, 22, 100);
  Dummy := WinSendMsg(DlgEdit, EM_SETTEXTLIMIT, 250, 0);
  Dummy := WinSetWindowText(DlgEdit, Z(S));
  Dummy := DMake(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEdit);
  Dummy := WinSendMsg(DlgEdit, EM_SETSEL, Mk2(0, 255), 0);
  Q := 0;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := 1;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Inp);
  ModalOn := False;
  TimerOnAgain;
  Invalidate;
  If Q <> 0 Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
  If DlgRes = 1 Then
  Begin
    S := DlgVal;
    InputBox := True;
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Var
  ShieldOk : Boolean;

{ CMD.EXE /C commande dans une fenetre OS/2 (comme RunWindow de NC.PAS) }
Procedure RunCommand(C : String);
Var
  Res : Array[0..1] Of LongInt; Rc, S, Hc, K, J : LongInt; Ci, Args, Title : String;
  Fail : Array[0..63] Of Byte;
  ArgBuf : Array[0..523] Of Byte;
Begin
  Ci := RxGetEnv('COMSPEC');
  If Ci = '' Then Ci := 'C:\CMD.EXE';
  { & PAUSE : CMD prend tout ce qui suit /C comme une seule commande, un
    second /C PAUSE devenait un parametre et la fenetre se fermait }
  Args := '/C ' + C + ' & PAUSE';
  For K := 1 To Length(Ci) Do ArgBuf[K - 1] := Ord(Ci[K]);
  ArgBuf[Length(Ci)] := 0;
  J := Length(Ci) + 1;
  For K := 1 To Length(Args) Do ArgBuf[J + K - 1] := Ord(Args[K]);
  ArgBuf[J + Length(Args)] := 0;
  ArgBuf[J + Length(Args) + 1] := 0;
  OutText('[CMD.EXE] ' + C, OC_CMD, False);
  Title := 'PMREXX - ' + C;
  If Length(Title) > 60 Then Title := Copy(Title, 1, 60);
  S := KSes(4, Z(UpS(Title)), 0);
  If S < 0 Then
  Begin
    OutText('Trop de sessions : la commande n''est pas lanc'#130'e.', OC_ERR, False);
    Exit;
  End;
  Dummy := KSes(12, S, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@Fail), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Ci));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    OutText('Impossible de lancer ' + Ci + ' (erreur ' + IStr(Rc) + ').', OC_ERR, False);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then Dummy := KSes(3, S, 0);
End;

{ texte de toute la sortie (CR LF entre les lignes) dans une memoire neuve }
Function OutAll(Var N : LongInt) : LongInt;
Var M, P, I, L : LongInt; S : String;
Begin
  M := NewMem(OutCount * 258 + 16);
  OutAll := M;
  N := 0;
  If M = 0 Then Exit;
  P := 0;
  For I := 0 To OutCount - 1 Do
  Begin
    S := OutLine[OutIndex(I)];
    L := Length(S);
    If L > 0 Then MoveB(LongInt(@S[1]), M + P, L);
    P := P + L;
    PByt(M + P)^ := 13; PByt(M + P + 1)^ := 10;
    P := P + 2;
  End;
  PByt(M + P)^ := 0;
  N := P;
End;

Procedure DoCopy;
Var M, N : LongInt;
Begin
  M := OutAll(N);
  If M = 0 Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, M, 1, $400);   { CF_TEXT, CFI_POINTER }
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure DoSave;
Var S : String; H, A, M, N, W : LongInt; K : LongInt;
Begin
  S := ScriptName;
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K - 1);
  If S = '' Then S := 'PMREXX';
  S := S + '.TXT';
  If Not InputBox('Enregistrer la sortie sous', 'Nom du fichier texte :', '', S) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  If Pos('.', S) = 0 Then S := S + '.TXT';
  H := 0; A := 0;
  { OPEN_ACTION_CREATE_IF_NEW Or OPEN_ACTION_REPLACE_IF_EXISTS, ecriture }
  If DosOpen(Z(S), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    Dummy := Ask('Impossible de cr'#130'er le fichier ' + S + '.', AppTitle, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  M := OutAll(N);
  W := 0;
  If (M <> 0) And (N > 0) Then Dummy := DosWrite(H, M, N, LongInt(@W));
  Dummy := DosClose(H);
  If M <> 0 Then Dummy := DosFreeMem(M);
  OutText('Sortie enregistr'#130'e dans ' + S + '.', OC_INFO, False);
End;

{ lance (ou relance) le programme dans le fil de l'interpreteur }
Procedure StartScript;
Var Tid : LongInt;
Begin
  If RxRunning Or (ScriptName = '') Then Exit;
  RxHaltReq := False; RxPaused := False; RxDone := False; RxQuit := False;
  InCount := 0; InHead := 0; RxKeyBuf := '';
  Terminated := False;
  RxRunning := True;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@RxThread), 0, 0, RxStack) <> 0 Then
  Begin
    RxRunning := False;
    OutText('Impossible de cr'#130'er le fil de l''interpr'#130'teur.', OC_ERR, False);
  End;
  ThreadTid := Tid;
  UpdateTitle;
  UpdateMenus;
  Invalidate;
End;

Procedure DoHalt;
Begin
  If Not RxRunning Then Exit;
  RxPaused := False;
  RxHaltReq := True;
  UpdateMenus;
  Invalidate;
End;

{ fichier et arguments : "[unite:][chemin]nomfich arguments" ; .CMD par
  defaut }
Procedure SetScript(Line : String);
Var K, P : LongInt; F : String;
Begin
  Line := TrimS(Line);
  K := Pos(' ', Line);
  If K = 0 Then
  Begin
    F := Line; ScriptArgs := '';
  End
  Else
  Begin
    F := Copy(Line, 1, K - 1); ScriptArgs := TrimS(Copy(Line, K + 1, 255));
  End;
  If (F <> '') And (F[1] = '"') Then
  Begin
    Delete(F, 1, 1);
    If (F <> '') And (F[Length(F)] = '"') Then Delete(F, Length(F), 1);
  End;
  P := Length(F);
  While (P > 0) And (F[P] <> '\') And (F[P] <> ':') And (F[P] <> '.') Do Dec(P);
  If (P = 0) Or (F[P] <> '.') Then F := F + '.CMD';
  FileName := F;
  P := Length(F);
  While (P > 0) And (F[P] <> '\') And (F[P] <> ':') Do Dec(P);
  ScriptName := UpS(Copy(F, P + 1, 255));
  If ScriptArgs <> '' Then
  Begin
    InitialArgCount := 1;
    InitialArgs[1] := ScriptArgs;
  End
  Else
    InitialArgCount := 0;
End;

Procedure AskScript;
Var S : String;
Begin
  S := '';
  If Not InputBox('PMREXX - Ex'#130'cuter un programme REXX',
                  'Programme REXX (.CMD) suivi de ses arguments :',
                  'Exemple : C:\PMREXX\BONJOUR.CMD Bonjour', S) Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_QUIT, 0, 0);
    Exit;
  End;
  If TrimS(S) = '' Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_QUIT, 0, 0);
    Exit;
  End;
  SetScript(S);
  UpdateTitle;
  StartScript;
End;

Procedure DoCommand(Id : LongInt);
Begin
  Case Id Of
    CM_SAVE : DoSave;
    CM_EXIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_COPY : DoCopy;
    CM_CLEAR :
      Begin
        RxCls;
        SyncScroll;
        Invalidate;
      End;
    CM_PAUSE :
      If RxRunning Then
      Begin
        RxPaused := Not RxPaused;
        UpdateMenus;
        Invalidate;
      End;
    CM_HALT : DoHalt;
    CM_RERUN :
      If Not RxRunning And (ScriptName <> '') Then
      Begin
        OutText('', OC_TEXT, False);
        OutText('--- ' + ScriptName + ' relanc'#130' ---', OC_INFO, False);
        StartScript;
      End;
    CM_HELP :
      Dummy := Ask('Syntaxe : PMREXX [unit'#130':][chemin]nomfich [arguments]'#13#13 +
                   'Le programme REXX (extension .CMD par d'#130'faut) s''ex'#130'cute dans cette fen'#136'tre. ' +
                   'Ce qu''il affiche (SAY) appara'#140't dans la zone de sortie ; quand il lit une ligne ' +
                   '(PULL, PARSE PULL, LINEIN), tapez-la dans la zone Entr'#130'e puis appuyez sur Entr'#130'e.'#13#13 +
                   'Options -> Arr'#136'ter le script envoie la condition HALT.',
                   'Utilisation de PMREXX', MB_OK Or MB_ICONINFO);
    CM_ABOUT :
      Dummy := Ask(AppVer + #13#13 + 'Interpr'#130'teur REXX port'#130' de REXX.PAS (d'#130'p'#147't DEV-COOLS) ' +
                   'pour le Presentation Manager d''OS2-Zero.'#13'Sylvain Maltais - www.gladir.com',
                   'A propos de PMREXX', MB_OK Or MB_ICONINFO);
  End;
End;

{ ligne tapee (Entree) : file des lignes lues par l'interpreteur }
Procedure InputLine;
Var S : String;
Begin
  ZeroB(LongInt(@TxtBuf), 260);
  Dummy := WinQueryWindowText(Inp, 255, LongInt(@TxtBuf));
  S := GetZ(LongInt(@TxtBuf));
  Dummy := WinSetWindowText(Inp, Z(''));
  If Not RxRunning Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  If InCount >= InMax Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  InQueue[(InHead + InCount) Mod InMax] := S;
  Inc(InCount);
  OutScroll := 0;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Cmd, St : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 1;
    WM_SIZE :
      Begin
        If Inp <> 0 Then Layout;
        SyncScroll;
        Invalidate;
      End;
    WM_COMMAND : DoCommand(Lo16(Mp1));
    WM_TIMER :
      Begin
        If ModalOn Then Exit;
        St := StateCode;
        If OutDirty Or (St <> LastState) Then
        Begin
          OutDirty := False;
          If St <> LastState Then
          Begin
            If (St = 4) And (LastState <> 4) Then Dummy := WinSetFocus(HWND_DESKTOP, Inp);
            LastState := St;
            UpdateTitle;
            UpdateMenus;
          End;
          SyncScroll;
          Invalidate;
        End;
      End;
    WM_RXCMD :
      Begin
        If CmdPending Then RunCommand(CmdText);
        CmdPending := False;
      End;
    WM_RXASK : AskScript;
    WM_RXSTART : StartScript;
    WM_VSCROLL :
      Begin
        Cmd := Hi16(Mp2);
        Case Cmd Of
          SB_LINEUP : Inc(OutScroll);
          SB_LINEDOWN : Dec(OutScroll);
          SB_PAGEUP : Inc(OutScroll, PaneRows - 1);
          SB_PAGEDOWN : Dec(OutScroll, PaneRows - 1);
          SB_SLIDERTRACK, SB_SLIDERPOSITION : OutScroll := MaxScroll - S16(Mp2);
        End;
        SyncScroll;
        Invalidate;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        MainProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then InputLine
        Else If Vk = PVK_PAGEUP Then
        Begin
          Inc(OutScroll, PaneRows - 1);
          SyncScroll;
          Invalidate;
        End
        Else If Vk = PVK_PAGEDOWN Then
        Begin
          Dec(OutScroll, PaneRows - 1);
          SyncScroll;
          Invalidate;
        End
        Else If Vk = PVK_F3 Then Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
        Else If (Vk = PVK_ESC) And RxRunning And ((Fl And KC_CTRL) <> 0) Then DoHalt
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_SETFOCUS :
      If (Mp2 <> 0) And (Inp <> 0) Then Dummy := WinPostMsg(H, WM_RXFOCUS, 0, 0);
    WM_RXFOCUS : If DlgFrm = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Inp);
    WM_CLOSE :
      Begin
        If RxRunning Then
          If Ask('Le programme REXX ' + ScriptName + ' est en cours.'#13'Arr'#136'ter le programme et quitter ?',
                 AppTitle, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, T, K : LongInt;
  CmdLine : String;

BEGIN
  Randomize;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; MainWnd := 0; Inp := 0; OutSb := 0; MenuBar := 0; DlgFrm := 0;
  OutHead := 0; OutCount := 0; OutOpen := False; OutDirty := False; OutCols := 76; OutScroll := 0;
  InHead := 0; InCount := 0; InWait := False; RxKeyBuf := '';
  RxHaltReq := False; RxPaused := False; RxQuit := False; RxRunning := False; RxDone := False;
  RxExit := 0; CmdPending := False; ShieldOk := False; ModalOn := False; TimerOn := False;
  LastState := 0;
  FileName := ''; ScriptName := ''; ScriptArgs := '';
  InitialArgCount := 0; NumberLine := 0; CurrNumberLine := 0;
  For K := 1 To MaxLine Do PA[K] := Nil;
  { parametres : fichier puis arguments du programme REXX }
  CmdLine := '';
  For K := 1 To ParamCount Do
  Begin
    If CmdLine <> '' Then CmdLine := CmdLine + ' ';
    CmdLine := CmdLine + ParamStr(K);
  End;
  If TrimS(CmdLine) <> '' Then SetScript(CmdLine);
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('PmRexx'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('RxDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'PmRexx');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppTitle), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  Inp := WinCreateWindow(MainWnd, WC_ENTRYFIELD, Z(''), WS_VISIBLE Or ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP,
                         76, 24, 300, 22, MainWnd, HWND_TOP, 20, 0, 0);
  Dummy := WinSendMsg(Inp, EM_SETTEXTLIMIT, 255, 0);
  OutSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           10, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 640); Fh := MinI(Sh, 440);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  SyncScroll;
  UpdateTitle;
  UpdateMenus;
  TimerOnAgain;
  Dummy := WinSetFocus(HWND_DESKTOP, Inp);
  { les boites et le fil ne partent qu'une fois la boucle des messages
    commencee (pas de boite modale avant WinGetMsg) }
  If ScriptName = '' Then Dummy := WinPostMsg(MainWnd, WM_RXASK, 0, 0)
  Else Dummy := WinPostMsg(MainWnd, WM_RXSTART, 0, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  { arret du fil de l'interpreteur (2 s au plus) }
  RxQuit := True; RxHaltReq := True; Terminated := True; RxPaused := False;
  T := 0;
  While RxRunning And (T < 100) Do
  Begin
    Dummy := DosSleep(20);
    Inc(T);
  End;
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, RxExit);
END.
