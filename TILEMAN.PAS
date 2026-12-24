{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TILEMAN - jeu de conquete de territoire pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program TILEMAN;

{$R-,S-,I-}

{ Compilation : OS2PC TILEMAN.PAS   (produit TILEMAN.EXE)

  Portage vers OS/2-0 du prototype TILEMAN.PAS du depot 7iles (Turbo
  Pascal et BGI, clavier seulement, ecrans de titre et de fin) : fenetre
  de Presentation Manager avec menus, panneau du pointage, barre d'etat
  et apparence d'OS/2.

  But : conquerir le terrain. Le joueur (disque jaune) part de son
  territoire (tuiles bleues) ; en sortant, il laisse une trace (cyan).
  En revenant dans son territoire, la trace devient territoire et toutes
  les zones fermees ou il n'y a pas d'ennemi sont conquises. Les ennemis
  (rouges) rebondissent sur les murs et le territoire : s'ils touchent le
  joueur ou sa trace, ou si le joueur recoupe sa propre trace, il perd
  une vie et repart du point ou il etait sorti. Un niveau est termine a
  75 % du terrain (bonus) ; chaque niveau ajoute un ennemi plus rapide.

  Clavier : fleches (direction), Espace (s'arreter dans son territoire),
  P ou Pause (pause), F2 (nouvelle partie), F1 (regles). Le jeu s'arrete
  de lui-meme pendant qu'un menu ou une boite de message est ouvert.
  Parametres : /SEED:n (hasard reproductible, pour les essais) ; /AUTO
  (le joueur est conduit par l'ordinateur : demonstration et essais).

  Ajouts de la demande 161 (son, manette, demonstration) :

  Sons : bruitages fabriques en memoire au demarrage (8 bits, mono,
  11025 Hz, somme de voix sinusoidales avec enveloppe) et joues par
  MDMPLAY de MDM.DLL, chargee a l'execution par DosLoadModule (sans elle,
  ou sans carte son, le jeu reste muet au lieu de refuser de demarrer),
  comme HOCKEY.PAS. Un petit "tic" discret tous les deux pas de trace ;
  une zone conquise (deux notes pour une petite zone, un arpege pour une
  moyenne, une montee et un accord pour une grande, a partir de 100
  cases) ; une vie perdue (glissando descendant) ; un niveau reussi
  (fanfare) ; la fin de la partie (descente chromatique). Les regles
  n'ont pas de vie gagnee, donc pas de son pour cela. Chaque son a une
  priorite : un son plus important n'est pas coupe par un moins
  important, et le tic ne coupe jamais rien. Menu Options -> Sons.

  Manette (GAMEPAD.DLL, chargee si elle est la, comme dans BREAKOUT.PAS) :
  la croix, le chapeau ou le stick gauche dirigent comme les fleches ;
  Menu (Start) met en pause ou reprend ; A : comme Espace (s'arreter dans
  son territoire), reprendre une partie en pause, ou nouvelle partie apres
  la fin ; Affichage (View/Back) : nouvelle partie (confirmee dans le jeu
  par A ou Affichage, B ou Menu : non, si une partie est en cours).
  Vibrations : vie perdue (forte), niveau reussi, grande zone conquise.
  Une manette debranchee met la partie en pause. Avec la manette, la fin
  de partie ne pose pas de question dans une boite de message (que la
  manette ne pourrait pas fermer) : le bandeau indique "F2 ou A". Menu
  Manette : utiliser la manette, vibrations, manette 1 a 4, etat.

  Demonstration (menu Partie, ou /AUTO) : l'ordinateur joue seul ;
  "Demonstration" est dans le titre de la fenetre et devant la barre
  d'etat. L'IA cherche dans son territoire (parcours en largeur) un point
  de sortie loin des ennemis, trace un petit rectangle (une avancee de 2
  a 5 cases, un cote de 2 a 7 cases), puis revient par le plus court
  chemin qui evite sa trace et les ennemis ; elle rentre tout de suite si
  un ennemi approche du joueur ou de la trace. Elle tourne dans la
  minuterie du jeu (rien ne bloque PM), les sons restent actifs, et une
  nouvelle partie commence deux secondes apres la fin. Un clic, une
  touche, un bouton de la manette, Partie -> Demonstration ou Nouvelle
  partie l'arretent (une partie normale attend alors le joueur).

  Reglages retenus dans TILEMAN.INI, a cote de TILEMAN.EXE : Sons,
  Vitesse, Manette, Vibrations, NumeroManette. /NOSOUND : muet pour la
  seance. /TEST : essais sans fenetre (sons fabriques, choix du son de
  capture, logique de la manette par des etats simules, parties jouees
  par l'IA de demonstration), resultats sur le port serie COM1. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_PAUSE = $0D; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 104; CM_DEMO = 105;
  CM_SLOW = 111; CM_NORMAL = 112; CM_FAST = 113;
  CM_SOUND = 201;
  CM_RULES = 301; CM_ABOUT = 302;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424;
  CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_VIEW = $40; GB_MENU = $80; GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000;
  GB_RIGHT = $4000;
  GP_DZ = 12000;
  { sons (8 bits, mono) }
  SndRate = 11025;
  SN_TICK = 0; SN_CAP1 = 1; SN_CAP2 = 2; SN_CAP3 = 3; SN_DIE = 4; SN_LEVEL = 5; SN_OVER = 6; NSnd = 7;
  { terrain : 35 x 25 cases (bords = murs), comme le prototype }
  GW = 35; GH = 25; NCell = 875; Inner = 759;
  TEmpty = 0; TOwned = 1; TTrail = 2; TWall = 3;
  { disposition (zone client, Y vers le bas) }
  Cs = 13; GX = 10; GY = 10;
  PnX = 479; PW = 134;
  CWant = 623; CHWant = 369;
  MaxEn = 6;
  Target = 750;                     { 75,0 % (en dixiemes) }
  PPeriod = 2;                      { le joueur avance tous les 2 tops }

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  G, Shown, Mk, Qu, Prev : Array[0..NCell - 1] Of LongInt;
  Px, Py, PDir, NextDir, TrailLen, SafeX, SafeY, Drawing : LongInt;
  Ex, Ey, EDx, EDy : Array[0..MaxEn - 1] Of LongInt;
  NEn, Score, Lives, Level, Owned, State, Paused, Freeze, Blnk, Tick, Seed, AutoAll, BotLen, Speed : LongInt;
  TestMode, SoundOn, NoIni, LastGain : LongInt;
  { IA de la demonstration : phase (0 dans le territoire, 1 avancee, 2 cote,
    3 retour), direction de sortie et de cote, longueurs prevues, pas faits,
    case de depart choisie }
  BPh, BDir, BSide, BOut, BWid, BCnt, BTgt : LongInt;
  { statistiques (essais /TEST) }
  NCapt, NHitSelf, NHitEn, NHitTr, NLevelUp, NGames : LongInt;
  Msg, Banner, Banner2, LMsg : String;
  BnX1, BnY1, BnX2, BnY2, BnShown, NewBn : LongInt;
  LScore, LLevel, LLives, LTrail, LOwned, LPaused, LPad : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;    { police 8 x 16 du VGA (textes agrandis) }
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;


{ --- PMWIN.DLL, PMGPI.DLL, VIOCALLS.DLL, DOSCALLS.DLL --- }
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
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Type
  PByte = ^Byte;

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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';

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

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadLastD, RumbleT, RumbleBig : LongInt;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

{ appel d'une fonction de GAMEPAD.DLL par son adresse ; trois parametres
  sont toujours empiles (les derniers sont ignores par une fonction qui en
  prend moins) et ESP est remis en place apres l'appel }
Function GpCall(F, P1, P2, P3 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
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
      pop ebx
      mov R,eax
    end;
  GpCall := R;
End;

Function GpProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosQueryProcAddr(GpMod, 0, Z(S), LongInt(@A)) <> 0 Then A := 0;
  GpProc := A;
End;

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) ;
  sans la DLL, PadOk reste a 0 et le jeu se passe de la manette }
Procedure PadLoad;
Var Fail : Array[0..63] Of Byte; R : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0; FnHosts := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := GpProc('GpOpen'); FnClose := GpProc('GpClose'); FnCount := GpProc('GpCount');
  FnPoll := GpProc('GpPoll'); FnInfo := GpProc('GpInfo'); FnRumble := GpProc('GpRumble');
  FnHosts := GpProc('GpHostCount');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then
  Begin
    PadErr := -1000;
    Exit;
  End;
  R := GpCall(FnOpen, 0, 0, 0);
  If R < 0 Then
  Begin
    PadErr := R;
    Exit;
  End;
  PadOk := 1;
End;

{ manette prete a jouer }
Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
End;

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T tops ; une petite (Big = 0) n'interrompt pas une grande }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (TestMode <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

{ ==================================================================== }
{ Sons : bruitages fabriques au demarrage, joues par MDM.DLL            }
{ ==================================================================== }

Var
  SndBuf : Array[0..79999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SCur, SndCur, SndEnd, MdmFn : LongInt;

{ sinus approche (parabole par demi-periode) : P de 0 a 255, rend -127..127 }
Function SinA(P : LongInt) : LongInt;
Var X, V : LongInt;
Begin
  X := P And 127;
  V := X * (128 - X) * 127 Div 4096;
  If (P And 128) <> 0 Then V := -V;
  SinA := V;
End;

Procedure SBegin(N, Pri : LongInt);
Begin
  SCur := N;
  SndOfs[N] := NSndBuf; SndLen[N] := 0; SndPri[N] := Pri;
End;

{ ajoute une voix au son en cours : At ms apres son debut, frequence de F1
  a F2 Hz pendant Ms ms, volume Vol (0..100) ; Kind : 0 sinus, 1 sinus et
  harmonique 3 (plus "carre"), 2 cloche (harmoniques, decroissance
  rapide), 3 sinus avec vibrato, 4 bruit sourd }
Procedure Voice(At, F1, F2, Ms, Vol, Kind : LongInt);
Var P0, Len, A, K, F, Ph, V, Env, S, Ns : LongInt;
Begin
  P0 := SndOfs[SCur] + SndRate * At Div 1000;
  Len := SndRate * Ms Div 1000;
  A := SndRate * 4 Div 1000;
  If (Len <= A + 1) Or (P0 + Len > SizeOf(SndBuf)) Then Exit;
  While NSndBuf < P0 + Len Do
  Begin
    SndBuf[NSndBuf] := 128;
    Inc(NSndBuf);
  End;
  Ph := 0; Ns := 12345 + F1;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    If Kind = 3 Then F := F + F * SinA((K * 6 * 256 Div SndRate) And 255) Div 2540;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    V := SinA(Ph Shr 8);
    Case Kind Of
      1 : V := V + SinA(((Ph * 3) Shr 8) And 255) Div 3;
      2 : V := V + SinA(((Ph * 2) Shr 8) And 255) Div 2 + SinA(((Ph * 3) Shr 8) And 255) Div 4;
      4 : Begin
            Ns := (Ns * 1103515245 + 12345) And $7FFFFFFF;
            V := V Div 2 + ((Ns Shr 16) And 255) - 128;
          End;
    End;
    If K < A Then Env := K * 255 Div A Else Env := (Len - K) * 255 Div (Len - A + 1);
    If (Kind = 2) Or (Kind = 4) Then Env := Env * Env Div 255;
    S := SndBuf[P0 + K] + V * Vol Div 127 * Env Div 255;
    If S < 0 Then S := 0;
    If S > 255 Then S := 255;
    SndBuf[P0 + K] := S;
  End;
  If P0 + Len - SndOfs[SCur] > SndLen[SCur] Then SndLen[SCur] := P0 + Len - SndOfs[SCur];
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  { tic du tracage : tres court et discret }
  SBegin(SN_TICK, 0);
  Voice(0, 1480, 1320, 22, 20, 0);
  { petite zone : deux notes (do6, sol6) }
  SBegin(SN_CAP1, 2);
  Voice(0, 1047, 1047, 70, 55, 2);
  Voice(65, 1568, 1568, 140, 55, 2);
  { zone moyenne : arpege do-mi-sol-do puis accord }
  SBegin(SN_CAP2, 2);
  Voice(0, 523, 523, 80, 50, 2);
  Voice(65, 659, 659, 80, 50, 2);
  Voice(130, 784, 784, 80, 50, 2);
  Voice(195, 1047, 1047, 260, 45, 2);
  Voice(195, 1319, 1319, 260, 30, 2);
  { grande zone : montee, arpege sur deux octaves, accord tenu }
  SBegin(SN_CAP3, 3);
  Voice(0, 330, 1320, 160, 35, 1);
  Voice(150, 523, 523, 90, 45, 2);
  Voice(210, 659, 659, 90, 45, 2);
  Voice(270, 784, 784, 90, 45, 2);
  Voice(330, 1047, 1047, 90, 45, 2);
  Voice(390, 1319, 1319, 90, 45, 2);
  Voice(450, 1568, 1568, 90, 45, 2);
  Voice(510, 1047, 1047, 420, 32, 3);
  Voice(510, 1319, 1319, 420, 28, 3);
  Voice(510, 1568, 1568, 420, 28, 3);
  { vie perdue : glissando descendant et choc sourd }
  SBegin(SN_DIE, 4);
  Voice(0, 880, 140, 620, 55, 1);
  Voice(0, 90, 60, 160, 50, 4);
  { niveau reussi : fanfare sol-do-mi-sol, mi, accord de do }
  SBegin(SN_LEVEL, 5);
  Voice(0, 784, 784, 110, 50, 1);
  Voice(110, 1047, 1047, 110, 50, 1);
  Voice(220, 1319, 1319, 110, 50, 1);
  Voice(330, 1568, 1568, 200, 50, 1);
  Voice(560, 1319, 1319, 120, 45, 1);
  Voice(680, 1047, 1047, 650, 32, 3);
  Voice(680, 1319, 1319, 650, 28, 3);
  Voice(680, 1568, 1568, 650, 28, 3);
  Voice(680, 523, 523, 650, 30, 3);
  { fin de partie : descente chromatique (mi, re#, re, do#) }
  SBegin(SN_OVER, 6);
  Voice(0, 659, 659, 330, 50, 1);
  Voice(340, 622, 622, 330, 50, 1);
  Voice(680, 587, 587, 330, 50, 1);
  Voice(1020, 554, 550, 800, 50, 3);
  Voice(1020, 277, 275, 800, 30, 3);
End;

{ MDM.DLL (composant Multimedia) est chargee a l'execution : sans elle, le
  jeu fonctionne sans son au lieu de refuser de demarrer }
Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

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

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

{ joue un son ; un son moins important ne coupe pas celui qui joue, et le
  tic (priorite 0) ne coupe jamais rien }
Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  T := SndNow;
  If (T < SndEnd) And (T >= SndEnd - 60000) Then
    If (SndPri[N] = 0) Or (SndPri[N] < SndCur) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate + 20;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ son d'une zone conquise selon le nombre de cases gagnees }
Function CapSound(Gain : LongInt) : LongInt;
Begin
  If Gain >= 100 Then CapSound := SN_CAP3
  Else If Gain >= 25 Then CapSound := SN_CAP2
  Else CapSound := SN_CAP1;
End;


Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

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
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Idx(X, Y : LongInt) : LongInt;
Begin
  Idx := Y * GW + X;
End;

Function PctStr(V : LongInt) : String;
Begin
  PctStr := IStr(V Div 10) + ',' + IStr(V Mod 10) + ' %';
End;

{ deplacement d'une direction (1 haut, 2 bas, 3 gauche, 4 droite) }
Function DirX(D : LongInt) : LongInt;
Begin
  If D = 3 Then DirX := -1 Else If D = 4 Then DirX := 1 Else DirX := 0;
End;

Function DirY(D : LongInt) : LongInt;
Begin
  If D = 1 Then DirY := -1 Else If D = 2 Then DirY := 1 Else DirY := 0;
End;

Function Reverse(D : LongInt) : LongInt;
Begin
  Case D Of
    1 : Reverse := 2;
    2 : Reverse := 1;
    3 : Reverse := 4;
    4 : Reverse := 3;
  Else
    Reverse := 0;
  End;
End;

Function Cell(X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X >= GW) Or (Y < 0) Or (Y >= GH) Then Cell := TWall Else Cell := G[Idx(X, Y)];
End;

{ case bloquante pour un ennemi : mur ou territoire }
Function EBlock(X, Y : LongInt) : Boolean;
Var C : LongInt;
Begin
  C := Cell(X, Y);
  EBlock := (C = TWall) Or (C = TOwned);
End;

Function CountOwned : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NCell - 1 Do If G[K] = TOwned Then Inc(N);
  CountOwned := N;
End;

Function EnemyAt(X, Y : LongInt) : Boolean;
Var K : LongInt;
Begin
  EnemyAt := False;
  For K := 0 To NEn - 1 Do If (Ex[K] = X) And (Ey[K] = Y) Then EnemyAt := True;
End;

{ ==================================================================== }
{ Niveau                                                                }
{ ==================================================================== }

Procedure InitGrid;
Var X, Y : LongInt;
Begin
  For Y := 0 To GH - 1 Do
    For X := 0 To GW - 1 Do
      If (X = 0) Or (X = GW - 1) Or (Y = 0) Or (Y = GH - 1) Then G[Idx(X, Y)] := TWall
      Else G[Idx(X, Y)] := TEmpty;
  { zone de depart au centre (5 x 5) }
  For Y := GH Div 2 - 2 To GH Div 2 + 2 Do
    For X := GW Div 2 - 2 To GW Div 2 + 2 Do G[Idx(X, Y)] := TOwned;
  Owned := CountOwned;
End;

Procedure PlaceEnemy(K : LongInt);
Begin
  Case K Of
    0 : Begin Ex[K] := 5; Ey[K] := 5; End;
    1 : Begin Ex[K] := GW - 6; Ey[K] := GH - 6; End;
    2 : Begin Ex[K] := GW - 6; Ey[K] := 5; End;
    3 : Begin Ex[K] := 5; Ey[K] := GH - 6; End;
    4 : Begin Ex[K] := GW Div 2; Ey[K] := 4; End;
  Else
    Begin Ex[K] := GW Div 2; Ey[K] := GH - 5; End;
  End;
  If Rnd(2) = 0 Then EDx[K] := -1 Else EDx[K] := 1;
  If Rnd(2) = 0 Then EDy[K] := -1 Else EDy[K] := 1;
End;

{ periode des ennemis (en tops) : de plus en plus rapides }
Function EPeriod : LongInt;
Begin
  If Level <= 1 Then EPeriod := 4
  Else If Level <= 3 Then EPeriod := 3
  Else EPeriod := 2;
End;

Procedure SetBanner(S1, S2 : String);
Begin
  Banner := S1; Banner2 := S2; NewBn := 1;
End;

Procedure StartLevel;
Var K : LongInt;
Begin
  InitGrid;
  Px := GW Div 2; Py := GH Div 2; SafeX := Px; SafeY := Py;
  PDir := 0; NextDir := 0; TrailLen := 0; Drawing := 0;
  NEn := Level + 1;
  If NEn > MaxEn Then NEn := MaxEn;
  For K := 0 To NEn - 1 Do PlaceEnemy(K);
  State := 0; Freeze := 0; Tick := 0; BotLen := 0;
  If PadReady Then SetBanner('NIVEAU ' + IStr(Level), 'Fl' + Chr(138) + 'che, croix ou stick pour partir')
  Else SetBanner('NIVEAU ' + IStr(Level), 'Appuyez sur une fl' + Chr(138) + 'che pour partir');
  Msg := 'Niveau ' + IStr(Level) + ' : ' + IStr(NEn) + ' ennemis. Conqu' + Chr(130) +
         'rez 75 % du terrain.';
End;

{ ==================================================================== }
{ Conquete                                                              }
{ ==================================================================== }

{ marque (Mk = 1) la zone vide atteignable depuis (X, Y) }
Procedure MarkZone(X, Y : LongInt);
Var H, T, I, Cx, Cy, D, Nx, Ny, J : LongInt;
Begin
  I := Idx(X, Y);
  If (G[I] <> TEmpty) Or (Mk[I] <> 0) Then Exit;
  Mk[I] := 1; Qu[0] := I; H := 0; T := 1;
  While H < T Do
  Begin
    I := Qu[H]; Inc(H);
    Cx := I Mod GW; Cy := I Div GW;
    For D := 1 To 4 Do
    Begin
      Nx := Cx + DirX(D); Ny := Cy + DirY(D);
      If (Nx >= 0) And (Nx < GW) And (Ny >= 0) And (Ny < GH) Then
      Begin
        J := Idx(Nx, Ny);
        If (G[J] = TEmpty) And (Mk[J] = 0) Then
        Begin
          Mk[J] := 1; Qu[T] := J; Inc(T);
        End;
      End;
    End;
  End;
End;

Procedure Capture;
Var K, N, Old, Gain : LongInt;
Begin
  Old := Owned;
  { la trace devient territoire }
  For K := 0 To NCell - 1 Do If G[K] = TTrail Then G[K] := TOwned;
  { les zones ou se trouve un ennemi restent libres ; les autres sont
    conquises }
  For K := 0 To NCell - 1 Do Mk[K] := 0;
  For K := 0 To NEn - 1 Do MarkZone(Ex[K], Ey[K]);
  N := 0;
  For K := 0 To NCell - 1 Do
    If (G[K] = TEmpty) And (Mk[K] = 0) Then
    Begin
      G[K] := TOwned;
      Inc(N);
    End;
  Owned := CountOwned;
  Gain := (TrailLen + N) * 10;
  Score := Score + Gain;
  Msg := 'Zone conquise : ' + IStr(Owned - Old) + ' cases, ' + IStr(Gain) + ' points.';
  TrailLen := 0; Drawing := 0; SafeX := Px; SafeY := Py;
  LastGain := Owned - Old;
  Inc(NCapt);
  If Owned * 1000 Div Inner < Target Then
  Begin
    PlaySnd(CapSound(LastGain));
    If LastGain >= 100 Then PadRumble(90, 90, 4, 0);
  End;
  If Owned * 1000 Div Inner >= Target Then
  Begin
    Inc(NLevelUp);
    PlaySnd(SN_LEVEL);
    PadRumble(150, 150, 8, 1);
    K := (Owned * 1000 Div Inner) * 10 + Lives * 500;
    Score := Score + K;
    State := 3; Freeze := 40;
    SetBanner('BRAVO !', 'Niveau ' + IStr(Level) + ' termin' + Chr(130) + ' : bonus de ' + IStr(K) + ' points');
    Msg := 'Niveau ' + IStr(Level) + ' termin' + Chr(130) + ' avec ' + PctStr(Owned * 1000 Div Inner) +
           ' du terrain ; bonus de ' + IStr(K) + ' points.';
  End;
End;

{ le joueur est touche : une vie de moins, la trace s'efface }
Procedure Hit(Why : String);
Var K : LongInt;
Begin
  If State <> 1 Then Exit;
  If Copy(Why, 1, 12) = 'Vous avez re' Then Inc(NHitSelf)
  Else If Copy(Why, 1, 13) = 'Un ennemi a c' Then Inc(NHitTr)
  Else Inc(NHitEn);
  For K := 0 To NCell - 1 Do If G[K] = TTrail Then G[K] := TEmpty;
  Dec(Lives);
  TrailLen := 0; Drawing := 0;
  PadRumble(220, 180, 10, 1);
  If Lives <= 0 Then
  Begin
    Lives := 0;
    State := 4; Freeze := 0;
    Inc(NGames);
    PlaySnd(SN_OVER);
    If PadReady Then
      SetBanner('PARTIE TERMIN' + Chr(144) + 'E', 'Pointage : ' + IStr(Score) + '   F2 ou A : nouvelle partie')
    Else
      SetBanner('PARTIE TERMIN' + Chr(144) + 'E', 'Pointage : ' + IStr(Score) + '   F2 : nouvelle partie');
    Msg := Why + ' Partie termin' + Chr(130) + 'e au niveau ' + IStr(Level) + ' avec ' + IStr(Score) + ' points.';
    Exit;
  End;
  State := 2; Freeze := 24;
  PlaySnd(SN_DIE);
  SetBanner('A' + Chr(139) + 'E !', Why);
  Msg := Why + ' Il vous reste ' + IStr(Lives) + ' vie(s).';
End;

Procedure MovePlayer;
Var Nx, Ny, C : LongInt;
Begin
  If (NextDir <> 0) Then
  Begin
    { pas de demi-tour sur sa propre trace }
    If (Drawing = 0) Or (NextDir <> Reverse(PDir)) Then PDir := NextDir;
    NextDir := 0;
  End;
  If PDir = 0 Then Exit;
  Nx := Px + DirX(PDir); Ny := Py + DirY(PDir);
  C := Cell(Nx, Ny);
  If C = TWall Then
  Begin
    PDir := 0;
    Exit;
  End;
  If C = TTrail Then
  Begin
    Hit('Vous avez recoup' + Chr(130) + ' votre trace !');
    Exit;
  End;
  If (Drawing = 0) And (C = TOwned) Then
  Begin
    SafeX := Nx; SafeY := Ny;
  End;
  Px := Nx; Py := Ny;
  If EnemyAt(Px, Py) And (C <> TOwned) Then
  Begin
    Hit('Un ennemi vous a touch' + Chr(130) + ' !');
    Exit;
  End;
  If C = TOwned Then
  Begin
    If (Drawing <> 0) And (TrailLen > 0) Then Capture
    Else Begin SafeX := Px; SafeY := Py; End;
  End
  Else
  Begin
    Drawing := 1;
    G[Idx(Px, Py)] := TTrail;
    Inc(TrailLen);
    { petit tic regulier pendant le tracage (un pas sur deux) }
    If (TrailLen Mod 2) = 1 Then PlaySnd(SN_TICK);
  End;
End;

Procedure MoveEnemies;
Var K, X, Y, Bx, By : LongInt;
Begin
  For K := 0 To NEn - 1 Do
  Begin
    X := Ex[K]; Y := Ey[K];
    { rebond (comme une bille) sur les murs et le territoire }
    If EBlock(X + EDx[K], Y + EDy[K]) Then
    Begin
      Bx := 0; By := 0;
      If EBlock(X + EDx[K], Y) Then Bx := 1;
      If EBlock(X, Y + EDy[K]) Then By := 1;
      If (Bx = 0) And (By = 0) Then
      Begin
        Bx := 1; By := 1;
      End;
      If Bx <> 0 Then EDx[K] := -EDx[K];
      If By <> 0 Then EDy[K] := -EDy[K];
    End;
    If Not EBlock(X + EDx[K], Y + EDy[K]) Then
    Begin
      Ex[K] := X + EDx[K]; Ey[K] := Y + EDy[K];
    End;
    If State = 1 Then
    Begin
      If (Ex[K] = Px) And (Ey[K] = Py) And (Cell(Px, Py) <> TOwned) Then
        Hit('Un ennemi vous a touch' + Chr(130) + ' !')
      Else If Cell(Ex[K], Ey[K]) = TTrail Then
        Hit('Un ennemi a coup' + Chr(130) + ' votre trace !');
    End;
  End;
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur joue (menu Partie, ou /AUTO)             }
{ ==================================================================== }

{ distance (en cases, diagonales comprises) de l'ennemi le plus proche }
Function EnDist(X, Y : LongInt) : LongInt;
Var K, D, M, A : LongInt;
Begin
  M := 999;
  For K := 0 To NEn - 1 Do
  Begin
    D := Abs(Ex[K] - X);
    A := Abs(Ey[K] - Y);
    If A > D Then D := A;
    If D < M Then M := D;
  End;
  EnDist := M;
End;

{ un ennemi a moins de M cases du rectangle (X1, Y1)-(X2, Y2) ? }
Function BoxNear(X1, Y1, X2, Y2, M : LongInt) : Boolean;
Var K, Dx, Dy, T : LongInt;
Begin
  BoxNear := False;
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  For K := 0 To NEn - 1 Do
  Begin
    Dx := 0; Dy := 0;
    If Ex[K] < X1 Then Dx := X1 - Ex[K] Else If Ex[K] > X2 Then Dx := Ex[K] - X2;
    If Ey[K] < Y1 Then Dy := Y1 - Ey[K] Else If Ey[K] > Y2 Then Dy := Ey[K] - Y2;
    If Dy > Dx Then Dx := Dy;
    If Dx < M Then BoxNear := True;
  End;
End;

{ un ennemi a M cases ou moins d'une case de la trace ? }
Function TrailNear(M : LongInt) : Boolean;
Var I : LongInt;
Begin
  TrailNear := False;
  For I := 0 To NCell - 1 Do
    If G[I] = TTrail Then
      If EnDist(I Mod GW, I Div GW) <= M Then
      Begin
        TrailNear := True;
        Exit;
      End;
End;

{ premier pas du plus court chemin vers le territoire, sans passer sur la
  trace ; Avoid : sans passer non plus a cote d'un ennemi }
Function PathHome(Avoid : Boolean) : LongInt;
Var H, T, I, J, D, Nx, Ny, S, C : LongInt;
Begin
  PathHome := 0;
  For I := 0 To NCell - 1 Do Prev[I] := -1;
  S := Idx(Px, Py);
  Prev[S] := S; Qu[0] := S; H := 0; T := 1;
  While H < T Do
  Begin
    I := Qu[H]; Inc(H);
    If (I <> S) And (G[I] = TOwned) Then
    Begin
      While Prev[I] <> S Do I := Prev[I];
      For D := 1 To 4 Do
        If Idx(Px + DirX(D), Py + DirY(D)) = I Then PathHome := D;
      Exit;
    End;
    For D := 1 To 4 Do
    Begin
      Nx := I Mod GW + DirX(D); Ny := I Div GW + DirY(D);
      C := Cell(Nx, Ny);
      If (C = TEmpty) Or (C = TOwned) Then
        If Not (Avoid And (C = TEmpty) And (EnDist(Nx, Ny) <= 1)) Then
        Begin
          J := Idx(Nx, Ny);
          If Prev[J] < 0 Then
          Begin
            Prev[J] := I; Qu[T] := J; Inc(T);
          End;
        End;
    End;
  End;
End;

{ parcours en largeur du territoire depuis le joueur (Prev, Qu) ; rend le
  nombre de cases atteintes (dans Qu, de la plus proche a la plus loin) }
Function OwnedBFS : LongInt;
Var H, T, I, J, D, Nx, Ny, S : LongInt;
Begin
  For I := 0 To NCell - 1 Do Prev[I] := -1;
  S := Idx(Px, Py);
  Prev[S] := S; Qu[0] := S; H := 0; T := 1;
  While H < T Do
  Begin
    I := Qu[H]; Inc(H);
    For D := 1 To 4 Do
    Begin
      Nx := I Mod GW + DirX(D); Ny := I Div GW + DirY(D);
      If Cell(Nx, Ny) = TOwned Then
      Begin
        J := Idx(Nx, Ny);
        If Prev[J] < 0 Then
        Begin
          Prev[J] := I; Qu[T] := J; Inc(T);
        End;
      End;
    End;
  End;
  OwnedBFS := T;
End;

{ premier pas vers la case Tg d'apres Prev (0 : pas de chemin) }
Function FirstStep(Tg : LongInt) : LongInt;
Var S, I, D : LongInt;
Begin
  FirstStep := 0;
  S := Idx(Px, Py);
  If (Tg < 0) Or (Prev[Tg] < 0) Or (Tg = S) Then Exit;
  I := Tg;
  While Prev[I] <> S Do I := Prev[I];
  For D := 1 To 4 Do
    If Idx(Px + DirX(D), Py + DirY(D)) = I Then FirstStep := D;
End;

{ cases vides en ligne droite depuis (X, Y) dans la direction D (Max au plus) }
Function EmptyRun(X, Y, D, Max : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (N < Max) And (Cell(X + DirX(D) * (N + 1), Y + DirY(D) * (N + 1)) = TEmpty) Do Inc(N);
  EmptyRun := N;
End;

{ prepare un rectangle qui part de la case I du territoire dans la
  direction D, avec une marge M autour des ennemis ; False s'il n'est pas
  sur }
Function PlanRect(I, D, M : LongInt) : Boolean;
Var X, Y, Ln, Cx, Cy, S, K, W, BestS, BestW : LongInt;
Begin
  PlanRect := False;
  X := I Mod GW; Y := I Div GW;
  Ln := EmptyRun(X, Y, D, 2 + Rnd(4));
  If Ln < 1 Then Exit;
  Cx := X + DirX(D) * Ln; Cy := Y + DirY(D) * Ln;
  If BoxNear(X + DirX(D), Y + DirY(D), Cx, Cy, M) Then Exit;
  { cote : la perpendiculaire la plus sure et la plus libre }
  BestS := 0; BestW := 0;
  If D <= 2 Then S := 3 Else S := 1;
  For K := 0 To 1 Do
  Begin
    W := EmptyRun(Cx, Cy, S + K, 2 + Rnd(6));
    If (W > BestW) And Not BoxNear(X + DirX(D), Y + DirY(D), Cx + DirX(S + K) * W, Cy + DirY(S + K) * W, M) Then
    Begin
      BestS := S + K; BestW := W;
    End;
  End;
  If BestS = 0 Then Exit;
  BDir := D; BSide := BestS; BOut := Ln; BWid := BestW; BTgt := I;
  PlanRect := True;
End;

{ choisit une case de depart sure dans le territoire (la plus proche, ou
  une des suivantes pour varier) ; Prev donne ensuite le chemin }
Var BWait : LongInt;

Function FindLaunch : Boolean;
Var N, H, I, K, D, M, Want, Got, D0 : LongInt;
Begin
  FindLaunch := False;
  BTgt := -1;
  N := OwnedBFS;
  If BWait < 60 Then M := 4 Else If BWait < 150 Then M := 3 Else M := 2;
  Want := 1 + Rnd(3); Got := 0;
  For H := 0 To N - 1 Do
  Begin
    I := Qu[H];
    D0 := Rnd(4);
    For K := 0 To 3 Do
    Begin
      D := 1 + (D0 + K) Mod 4;
      If Cell(I Mod GW + DirX(D), I Div GW + DirY(D)) = TEmpty Then
        If PlanRect(I, D, M) Then
        Begin
          Inc(Got);
          FindLaunch := True;
          If Got >= Want Then Exit;
          Break;
        End;
    End;
  End;
  { moins de Want cases sures : la derniere trouvee est gardee }
End;

Procedure BotThink;
Var D, C, X, Y : LongInt;
Begin
  If Drawing = 0 Then
  Begin
    { dans le territoire : aller a la case de depart, puis sortir }
    If BPh <> 0 Then
    Begin
      BPh := 0; BTgt := -1;
    End;
    If (BTgt >= 0) And ((G[BTgt] <> TOwned) Or
       (Cell(BTgt Mod GW + DirX(BDir), BTgt Div GW + DirY(BDir)) <> TEmpty) Or
       (EnDist(BTgt Mod GW + DirX(BDir), BTgt Div GW + DirY(BDir)) < 4)) Then BTgt := -1;
    If BTgt < 0 Then
      If Not FindLaunch Then
      Begin
        Inc(BWait);
        PDir := 0; NextDir := 0;
        Exit;
      End;
    If Idx(Px, Py) = BTgt Then
    Begin
      { derniere verification avant de sortir }
      X := Px + DirX(BDir); Y := Py + DirY(BDir);
      If BoxNear(X, Y, Px + DirX(BDir) * BOut + DirX(BSide) * BWid, Py + DirY(BDir) * BOut + DirY(BSide) * BWid, 3) Then
      Begin
        Inc(BWait);
        BTgt := -1; PDir := 0; NextDir := 0;
        Exit;
      End;
      BWait := 0;
      PDir := BDir; BPh := 1; BCnt := 1;
    End
    Else
    Begin
      Dummy := OwnedBFS;
      D := FirstStep(BTgt);
      If D = 0 Then BTgt := -1;
      PDir := D;
    End;
    NextDir := 0;
    Exit;
  End;
  { hors du territoire : rentrer tout de suite si un ennemi approche }
  If (BPh = 0) Or (EnDist(Px, Py) <= 3) Or TrailNear(2) Then BPh := 3;
  If BPh = 1 Then
  Begin
    C := Cell(Px + DirX(BDir), Py + DirY(BDir));
    If (BCnt >= BOut) Or (C <> TEmpty) Then
    Begin
      BPh := 2; BCnt := 0;
    End
    Else
    Begin
      PDir := BDir; Inc(BCnt);
    End;
  End;
  If BPh = 2 Then
  Begin
    C := Cell(Px + DirX(BSide), Py + DirY(BSide));
    If (BCnt >= BWid) Or (C <> TEmpty) Then BPh := 3
    Else
    Begin
      PDir := BSide; Inc(BCnt);
    End;
  End;
  If BPh = 3 Then
  Begin
    D := PathHome(True);
    If D = 0 Then D := PathHome(False);
    If D = 0 Then
      For C := 1 To 4 Do
        If (D = 0) And ((Cell(Px + DirX(C), Py + DirY(C)) = TEmpty) Or (Cell(Px + DirX(C), Py + DirY(C)) = TOwned)) Then
          D := C;
    If D <> 0 Then PDir := D;
  End;
  NextDir := 0;
End;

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

{ texte agrandi deux fois (police du VGA) }
Procedure BigText(X, Y : LongInt; S : String; C, Bg : LongInt);
Var I, R, K, B, Run : LongInt;
Begin
  If FontH = 0 Then
  Begin
    OutTxt(X, Y + 8, S, C, Bg);
    Exit;
  End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      K := 0;
      While K < 8 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Run := K;
          While (K < 8) And ((B And ($80 Shr K)) <> 0) Do Inc(K);
          FBar(X + (I - 1) * 16 + Run * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 - 1, Y + R * 2 + 1, C);
        End
        Else Inc(K);
    End;
End;

{ disque plein de rayon R centre en (X, Y) }
Procedure Disc(X, Y, R, C : LongInt);
Var Dy, W, Rr : LongInt;
Begin
  Rr := R * R + R;
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= Rr Do Inc(W);
    FBar(X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ case de terrain (code : 0..3 = tuile ; + 10 joueur ; + 20 ennemi) }
Procedure DrawCell(I, Code : LongInt);
Var X, Y, T, Cx, Cy : LongInt;
Begin
  X := GX + (I Mod GW) * Cs; Y := GY + (I Div GW) * Cs;
  T := Code Mod 10;
  Case T Of
    TEmpty :
      Begin
        FBar(X, Y, X + Cs - 2, Y + Cs - 2, CLR_DARKGRAY);
        FBar(X + Cs - 1, Y, X + Cs - 1, Y + Cs - 1, CLR_BLACK);
        FBar(X, Y + Cs - 1, X + Cs - 2, Y + Cs - 1, CLR_BLACK);
      End;
    TOwned :
      Begin
        FBar(X, Y, X + Cs - 1, Y + Cs - 1, CLR_BLUE);
        FBar(X + Cs - 1, Y, X + Cs - 1, Y + Cs - 1, CLR_DARKBLUE);
        FBar(X, Y + Cs - 1, X + Cs - 1, Y + Cs - 1, CLR_DARKBLUE);
        FBar(X + 3, Y + 3, X + 4, Y + 4, CLR_CYAN);
      End;
    TTrail :
      Begin
        FBar(X, Y, X + Cs - 1, Y + Cs - 1, CLR_CYAN);
        FBar(X + Cs - 1, Y, X + Cs - 1, Y + Cs - 1, CLR_DARKCYAN);
        FBar(X, Y + Cs - 1, X + Cs - 1, Y + Cs - 1, CLR_DARKCYAN);
      End;
  Else
    Begin
      FBar(X, Y, X + Cs - 1, Y + Cs - 1, CLR_PALEGRAY);
      Edge(X, Y, X + Cs - 1, Y + Cs - 1, CLR_WHITE, CLR_DARKGRAY);
    End;
  End;
  Cx := X + Cs Div 2; Cy := Y + Cs Div 2;
  If Code >= 20 Then
  Begin
    { ennemi : bille rouge avec deux yeux }
    Disc(Cx, Cy, 5, CLR_BLACK);
    Disc(Cx, Cy, 4, CLR_RED);
    FBar(Cx - 3, Cy - 2, Cx - 2, Cy - 1, CLR_WHITE);
    FBar(Cx + 1, Cy - 2, Cx + 2, Cy - 1, CLR_WHITE);
  End
  Else If Code >= 10 Then
  Begin
    { joueur : disque jaune avec reflet }
    Disc(Cx, Cy, 5, CLR_BLACK);
    Disc(Cx, Cy, 4, CLR_YELLOW);
    FBar(Cx - 2, Cy - 2, Cx - 1, Cy - 1, CLR_WHITE);
  End;
End;

Function CodeOf(I : LongInt) : LongInt;
Var C, K : LongInt;
Begin
  C := G[I];
  If (I = Idx(Px, Py)) And ((State <> 2) Or (Blnk = 0)) Then C := C + 10;
  For K := 0 To NEn - 1 Do
    If I = Idx(Ex[K], Ey[K]) Then C := (C Mod 10) + 20;
  CodeOf := C;
End;

{ bandeau au milieu du terrain (pause, niveau, vie perdue, fin) }
Procedure DrawBanner;
Var W, X, Y, L1, L2 : LongInt;
Begin
  L1 := Length(Banner) * 16; L2 := Length(Banner2) * 8;
  W := L1;
  If L2 > W Then W := L2;
  W := W + 32;
  X := GX + (GW * Cs - W) Div 2; Y := GY + (GH * Cs - 68) Div 2;
  BnX1 := X; BnY1 := Y; BnX2 := X + W - 1; BnY2 := Y + 67; BnShown := 1;
  FBar(X + 3, Y + 3, X + W + 2, Y + 70, CLR_BLACK);
  FBar(X, Y, X + W - 1, Y + 67, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + 67, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + 66, CLR_PALEGRAY, CLR_DARKGRAY);
  BigText(X + (W - L1) Div 2, Y + 8, Banner, CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(X + (W - L2) Div 2, Y + 44, Banner2, CLR_BLACK, CLR_PALEGRAY);
End;

{ le bandeau disparait : les cases dessous seront redessinees }
Procedure ClearBanner;
Var X, Y, X1, Y1, X2, Y2 : LongInt;
Begin
  If BnShown = 0 Then Exit;
  BnShown := 0;
  X1 := (BnX1 - GX) Div Cs - 1; X2 := (BnX2 + 4 - GX) Div Cs + 1;
  Y1 := (BnY1 - GY) Div Cs - 1; Y2 := (BnY2 + 4 - GY) Div Cs + 1;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > GW - 1 Then X2 := GW - 1;
  If Y2 > GH - 1 Then Y2 := GH - 1;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do Shown[Idx(X, Y)] := -1;
End;

{ bouton poussoir de PM }
Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ parties du panneau qui changent (redessinees si besoin) }
Procedure DrawDyn(All : Boolean);
Var S : String; K, W : LongInt;
Begin
  If All Or (LScore <> Score) Then
  Begin
    FBar(PnX + 3, GY + 66, PnX + PW - 4, GY + 98, CLR_WHITE);
    S := IStr(Score);
    BigText(PnX + PW - 8 - Length(S) * 16, GY + 66, S, CLR_DARKBLUE, CLR_WHITE);
    LScore := Score;
  End;
  If All Or (LLevel <> Level) Then
  Begin
    S := 'Niveau : ' + IStr(Level) + '   ';
    OutTxt(PnX, GY + 112, S, CLR_BLACK, CLR_PALEGRAY);
    LLevel := Level;
  End;
  If All Or (LLives <> Lives) Then
  Begin
    OutTxt(PnX, GY + 132, 'Vies :', CLR_BLACK, CLR_PALEGRAY);
    FBar(PnX + 52, GY + 132, PnX + PW - 1, GY + 147, CLR_PALEGRAY);
    For K := 0 To Lives - 1 Do
      If K < 6 Then
      Begin
        Disc(PnX + 60 + K * 14, GY + 140, 5, CLR_BLACK);
        Disc(PnX + 60 + K * 14, GY + 140, 4, CLR_YELLOW);
      End;
    LLives := Lives;
  End;
  If All Or (LTrail <> TrailLen) Then
  Begin
    S := 'Trace : ' + IStr(TrailLen) + '    ';
    OutTxt(PnX, GY + 152, S, CLR_BLACK, CLR_PALEGRAY);
    LTrail := TrailLen;
  End;
  If All Or (LOwned <> Owned) Then
  Begin
    K := Owned * 1000 Div Inner;
    S := 'Terrain : ' + PctStr(K) + '  ';
    OutTxt(PnX, GY + 180, S, CLR_BLACK, CLR_PALEGRAY);
    { barre de progression (le trait rouge marque l'objectif de 75 %) }
    Edge(PnX, GY + 200, PnX + PW - 1, GY + 215, CLR_DARKGRAY, CLR_WHITE);
    FBar(PnX + 1, GY + 201, PnX + PW - 2, GY + 214, CLR_WHITE);
    W := (PW - 2) * K Div 1000;
    If W > 0 Then FBar(PnX + 1, GY + 201, PnX + W, GY + 214, CLR_BLUE);
    W := (PW - 2) * Target Div 1000;
    FBar(PnX + 1 + W, GY + 199, PnX + 2 + W, GY + 216, CLR_RED);
    LOwned := Owned;
  End;
  If All Or (LPaused <> Paused) Then
  Begin
    If Paused <> 0 Then Button(PnX, GY + 274, PW, 28, 'Reprendre')
    Else Button(PnX, GY + 274, PW, 28, 'Pause');
    LPaused := Paused;
  End;
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  K := 0;
  If (PadOk <> 0) And (PadUse <> 0) Then
    If PadConn <> 0 Then K := 2 + PadIdx * 4 Else K := 3 + PadIdx * 4;
  If (GpMod <> 0) And (All Or (LPad <> K)) Then
  Begin
    FBar(PnX, GY + 312, PnX + PW + 5, GY + 327, CLR_PALEGRAY);
    If K = 0 Then OutTxt(PnX, GY + 312, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, GY + 312, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, GY + 312, 'Aucune manette ' + IStr(PadIdx + 1), CLR_DARKRED, CLR_PALEGRAY);
    LPad := K;
  End;
End;

Procedure DrawPanel;
Begin
  BigText(PnX + (PW - 7 * 16) Div 2, GY + 2, 'TILEMAN', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, GY + 44, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, GY + 62, PnX + PW - 1, GY + 102, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, GY + 63, PnX + PW - 2, GY + 101, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, GY + 64, PnX + PW - 3, GY + 100, CLR_WHITE);
  Button(PnX, GY + 238, PW, 28, 'Nouvelle partie');
  DrawDyn(True);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  If AutoAll <> 0 Then OutTxt(8, CH - 19, Copy('D' + Chr(130) + 'monstration - ' + Msg, 1, 75), CLR_DARKBLUE, CLR_PALEGRAY)
  Else OutTxt(8, CH - 19, Copy(Msg, 1, 75), CLR_BLACK, CLR_PALEGRAY);
  LMsg := Msg;
End;

{ met l'ecran a jour : seulement ce qui a change }
Procedure SyncAll;
Var K, C : LongInt;
Begin
  For K := 0 To NCell - 1 Do
  Begin
    C := CodeOf(K);
    If C <> Shown[K] Then
    Begin
      DrawCell(K, C);
      Shown[K] := C;
    End;
  End;
  If (Banner <> '') And (BnShown = 0) Then DrawBanner;
  DrawDyn(False);
  If Msg <> LMsg Then DrawStatus;
End;

Procedure Sync;
Begin
  If Client = 0 Then Exit;
  If (Banner = '') Or (NewBn <> 0) Then ClearBanner;
  NewBn := 0;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  SyncAll;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var K : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(GX - 2, GY - 2, GX + GW * Cs + 1, GY + GH * Cs + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(GX - 1, GY - 1, GX + GW * Cs, GY + GH * Cs, CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To NCell - 1 Do Shown[K] := -1;
  BnShown := 0;
  DrawPanel;
  DrawStatus;
  SyncAll;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  If Frame = 0 Then Exit;
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  SetMark(CM_PAUSE, Paused <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_SLOW, Speed = 0); SetMark(CM_NORMAL, Speed = 1); SetMark(CM_FAST, Speed = 2);
  SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Procedure NewGame;
Begin
  Score := 0; Lives := 3; Level := 1; Paused := 0; PadAsk := 0;
  BPh := 0; BTgt := -1; BWait := 0;
  StartLevel;
  SetMarks;
  Redraw;
End;

{ titre de la fenetre : "Demonstration" pendant la demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then Dummy := WinSetWindowText(Frame, Z('TileMan - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('TileMan'));
End;

Procedure StartDemo;
Begin
  AutoAll := 1;
  SetTitle;
  NewGame;
  Msg := 'L''ordinateur joue seul. Un clic, une touche ou le menu Partie arr' + Chr(136) + 'te la d' + Chr(130) +
         'monstration.';
End;

{ fin de la demonstration : une partie normale attend le joueur }
Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
  SetTitle;
  NewGame;
  Msg := 'D' + Chr(130) + 'monstration arr' + Chr(136) + 't' + Chr(130) + 'e. ' + Msg;
  Redraw;
End;

{ ==================================================================== }
{ Reglages : TILEMAN.INI, a cote de TILEMAN.EXE                         }
{ ==================================================================== }

Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

Var
  IniPath : String;
  IniBuf : Array[0..1023] Of Byte;
  IniLen : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'TILEMAN.INI';
End;

Procedure IniPut(S : String);
Var K : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For K := 1 To Length(S) Do
    If IniLen < SizeOf(IniBuf) Then
    Begin
      IniBuf[IniLen] := Ord(S[K]);
      Inc(IniLen);
    End;
End;

Procedure SaveIni;
Var H, Act : LongInt;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  IniLen := 0;
  IniPut('[TileMan]');
  IniPut('Sons=' + IStr(SoundOn));
  IniPut('Vitesse=' + IStr(Speed));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumeroManette=' + IStr(PadIdx + 1));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key : String; P, V, Er, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 20), V, Er);
  If Er <> 0 Then Exit;
  If Key = 'SONS' Then SoundOn := Ord(V <> 0)
  Else If Key = 'VITESSE' Then
  Begin
    If (V >= 0) And (V <= 2) Then Speed := V;
  End
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMEROMANETTE' Then
  Begin
    If (V >= 1) And (V <= 4) Then PadIdx := V - 1;
  End;
End;

Procedure LoadIni;
Var H, Act, K : LongInt; S : String;
Begin
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 200 Then S := S + Chr(IniBuf[K]);
End;

Procedure GameOverBox;
Var S : String;
Begin
  S := 'Partie termin' + Chr(130) + 'e au niveau ' + IStr(Level) + ' avec ' + IStr(Score) + ' points (' +
       PctStr(Owned * 1000 Div Inner) + ' du terrain).' + Chr(10) + Chr(10) + 'Une nouvelle partie ?';
  If Ask(S, 'TileMan', MB_YESNO Or MB_QUERY) = MBID_YES Then NewGame;
End;

{ une partie est-elle commencee (une nouvelle partie demande confirmation) ? }
Function GameRunning : Boolean;
Begin
  GameRunning := (State <> 4) And Not ((State = 0) And (Score = 0) And (Level = 1));
End;

Procedure SetPause(P : LongInt);
Begin
  If (P <> 0) And (State <> 1) Then Exit;
  If P = Paused Then Exit;
  Paused := P;
  If P <> 0 Then
  Begin
    If PadReady Then SetBanner('PAUSE', 'P, Menu ou A : reprendre la partie')
    Else SetBanner('PAUSE', 'P ou Pause : reprendre la partie');
    Msg := 'Partie en pause.';
  End
  Else
  Begin
    SetBanner('', '');
    Msg := 'Partie reprise.';
  End;
  SetMarks;
  Sync;
End;

{ un top de la minuterie }
Procedure GameTick;
Begin
  If (Paused <> 0) Or (PadAsk <> 0) Then Exit;
  If (State = 0) And (AutoAll <> 0) Then
  Begin
    State := 1;
    SetBanner('', '');
  End;
  If (State = 0) Or (State = 4) Then
  Begin
    If (State = 4) And (AutoAll <> 0) Then
    Begin
      Inc(Freeze);
      If Freeze > 40 Then NewGame;
    End;
    Exit;
  End;
  Inc(Tick);
  If (State = 2) Or (State = 3) Then
  Begin
    Dec(Freeze);
    Blnk := (Freeze Div 3) Mod 2;
    If Freeze <= 0 Then
    Begin
      Blnk := 0;
      If State = 2 Then
      Begin
        { on repart du point de sortie du territoire }
        Px := SafeX; Py := SafeY; PDir := 0; NextDir := 0;
        State := 1;
        SetBanner('', '');
      End
      Else
      Begin
        Inc(Level);
        StartLevel;
      End;
    End;
    Sync;
    Exit;
  End;
  If Tick Mod PPeriod = 0 Then
  Begin
    If AutoAll <> 0 Then BotThink;
    MovePlayer;
  End;
  If (State = 1) And (Tick Mod EPeriod = 0) Then MoveEnemies;
  Sync;
  If (State = 4) And (AutoAll = 0) And Not PadReady Then GameOverBox;
End;

Procedure SetSpeed(S : LongInt);
Begin
  Speed := S;
  Case S Of
    0 : Dummy := WinStartTimer(Hab, Client, 1, 75);
    2 : Dummy := WinStartTimer(Hab, Client, 1, 35);
  Else
    Dummy := WinStartTimer(Hab, Client, 1, 50);
  End;
  SetMarks;
End;

Procedure Steer(D : LongInt);
Begin
  If (Paused <> 0) Or (State = 4) Or (PadAsk <> 0) Then Exit;
  If State = 0 Then
  Begin
    State := 1;
    SetBanner('', '');
    Msg := 'Sortez de votre territoire (bleu) et revenez-y pour conqu' + Chr(130) + 'rir du terrain.';
  End;
  NextDir := D;
  Sync;
End;

{ ==================================================================== }
{ Manette : lecture a chaque top de la minuterie                        }
{ ==================================================================== }

Var
  AskB1, AskB2 : String;               { bandeau cache par la question }

{ chaine ASCIIZ de TGpInfo (64 octets au plus) }
Function GpZStr(Ofs : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (K < 63) And (GpInf[Ofs + K] <> 0) Do
  Begin
    S := S + Chr(GpInf[Ofs + K]);
    Inc(K);
  End;
  GpZStr := S;
End;

{ nom de la manette choisie, entre parentheses, ou rien }
Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) <> 0) Then Exit;
  S := GpZStr(192);
  If Length(S) > 24 Then S := Copy(S, 1, 24);
  If S <> '' Then PadName := ' (' + S + ')';
End;

{ direction donnee par la croix, le chapeau ou le stick gauche (0 : aucune) }
Function PadDir(B, Lx, Ly, Hat : LongInt) : LongInt;
Begin
  PadDir := 0;
  If ((B And GB_UP) <> 0) Or (Hat = 0) Then PadDir := 1
  Else If ((B And GB_DOWN) <> 0) Or (Hat = 4) Then PadDir := 2
  Else If ((B And GB_LEFT) <> 0) Or (Hat = 6) Then PadDir := 3
  Else If ((B And GB_RIGHT) <> 0) Or (Hat = 2) Then PadDir := 4
  Else If (Abs(Lx) > GP_DZ) Or (Abs(Ly) > GP_DZ) Then
  Begin
    { l'axe le plus incline l'emporte ; Ly > 0 : stick pousse vers le haut }
    If Abs(Lx) >= Abs(Ly) Then
    Begin
      If Lx > 0 Then PadDir := 4 Else PadDir := 3;
    End
    Else If Ly > 0 Then PadDir := 1 Else PadDir := 2;
  End;
End;

{ fin de la question "Nouvelle partie ?" : la partie reprend ou recommence }
Procedure PadAskEnd(Yes : Boolean);
Begin
  PadAsk := 0;
  If Yes Then NewGame
  Else
  Begin
    SetBanner(AskB1, AskB2);
    Msg := 'Partie reprise.';
    Sync;
  End;
End;

{ Affichage pendant une partie : la partie s'arrete et la question est
  posee dans le jeu, pour y repondre avec la manette }
Procedure PadAskNew;
Begin
  AskB1 := Banner; AskB2 := Banner2;
  If Paused <> 0 Then
  Begin
    Paused := 0;
    SetMarks;
    AskB1 := ''; AskB2 := '';
  End;
  PadAsk := 1;
  SetBanner('NOUVELLE PARTIE ?', 'A ou Affichage : oui    B ou Menu : non');
  Msg := 'Abandonner la partie en cours ? A : oui ; B ou Menu : non.';
  Sync;
End;

{ boutons et directions de la manette (B : boutons, Lx, Ly : stick gauche,
  Hat : chapeau) ; separe de la lecture pour les essais /TEST }
Procedure PadHandle(B, Lx, Ly, Hat : LongInt);
Var Nw, D : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  D := PadDir(B, Lx, Ly, Hat);
  { la demonstration s'arrete au premier bouton appuye }
  If AutoAll <> 0 Then
  Begin
    PadLastD := D;
    If (Nw And (GB_A Or GB_B Or GB_VIEW Or GB_MENU)) <> 0 Then StopDemo;
    Exit;
  End;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then PadAskEnd(True)
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then PadAskEnd(False);
    PadLastD := D;
    Exit;
  End;
  { direction : seulement quand elle change (comme une fleche appuyee) }
  If (D <> 0) And (D <> PadLastD) Then Steer(D);
  PadLastD := D;
  If (Nw And GB_MENU) <> 0 Then SetPause(1 - Paused)
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If Paused <> 0 Then SetPause(0)
    Else If State = 4 Then NewGame
    Else If Drawing = 0 Then
    Begin
      { comme Espace : s'arreter dans son territoire }
      PDir := 0; NextDir := 0;
    End;
  End
  Else If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then PadAskNew Else NewGame;
  End;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then
    Begin
      Dummy := GpCall(FnRumble, PadIdx, 0, 0);
      RumbleBig := 0;
    End;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadLastD := PadDir(GpSt[1], GpSt[2], GpSt[3], GpSt[10]);
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
      If Paused <> 0 Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0;
      If PadAsk <> 0 Then PadAskEnd(False);
      If (State <> 4) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    Sync;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant la partie : pause avec un message }
    If State = 4 Then PadPend := 0;
    If (PadPend <> 0) And (State = 1) Then
    Begin
      PadPend := 0;
      SetPause(1);
      SetBanner('PAUSE', 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : P pour reprendre');
      Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : partie en pause (Menu, A ou P : reprendre).';
      Sync;
    End;
    Exit;
  End;
  PadHandle(GpSt[1], GpSt[2], GpSt[3], GpSt[10]);
End;

Function Hex4(V : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + Copy('0123456789ABCDEF', ((V Shr (K * 4)) And 15) + 1, 1);
  Hex4 := S;
End;

{ Manette -> Etat de la manette... }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au ' +
         'clavier et ' + Chr(133) + ' la souris.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + Chr(130) + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + Chr(135) + 'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d' + Chr(130) + 'branch' + Chr(130) + 'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'tect' + Chr(130) + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + Chr(10)) Else LAdd(' ; vibreur : non' + Chr(10));
    LAdd('Contr' + Chr(147) + 'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Commandes : croix ou stick gauche (direction), A (s''arr' + Chr(136) + 'ter dans son ' +
       'territoire, reprendre, rejouer), Menu (pause), Affichage (nouvelle partie).' + Chr(10));
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  If PadAsk <> 0 Then PadAskEnd(False);
  PadConn := 0; PadPend := 0; PadPrev := 0; PadLastD := 0;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      If AutoAll <> 0 Then StopDemo
      Else
      Begin
        If PadAsk <> 0 Then PadAsk := 0;
        NewGame;
      End;
    CM_PAUSE : If AutoAll <> 0 Then StopDemo Else If PadAsk = 0 Then SetPause(1 - Paused);
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else Begin PadAsk := 0; StartDemo; End;
    CM_SLOW : Begin SetSpeed(0); SaveIni; End;
    CM_NORMAL : Begin SetSpeed(1); SaveIni; End;
    CM_FAST : Begin SetSpeed(2); SaveIni; End;
    CM_SOUND :
      Begin
        If SoundOn <> 0 Then SoundOn := 0 Else SoundOn := 1;
        If SoundOn <> 0 Then Msg := 'Sons activ' + Chr(130) + 's.' Else Msg := 'Sons coup' + Chr(130) + 's.';
        SetMarks;
        SaveIni;
        Sync;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        If PadUse <> 0 Then
        Begin
          PadUse := 0;
          Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
        End
        Else
        Begin
          PadUse := 1;
          Msg := 'Manette de jeu activ' + Chr(130) + 'e.';
        End;
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADVIB :
      Begin
        If PadVib <> 0 Then PadVib := 0 Else PadVib := 1;
        PadQuiet;
        SetMarks;
        SaveIni;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Conqu' + Chr(130) + 'rez 75 % du terrain pour passer au niveau suivant. ' +
           'Votre disque jaune part de votre territoire (bleu) ; en dehors, il laisse ');
      LAdd('' + 'une trace (cyan). Revenez dans votre territoire : la trace et toutes les ' + 'zones ferm' +
           Chr(130) + 'es sans ennemi deviennent ' + Chr(133) + ' vous.' + Chr(10) +
           'Une vie de moins si un ennemi (rouge) vous touche ou touche votre trace, ou ');
      LAdd('' + 'si vous recoupez votre trace. Trois vies ; chaque niveau ajoute un ennemi ' + 'plus rapide.' +
           Chr(10) + Chr(10) + 'Clavier : fl' + Chr(138) + 'ches (direction), Espace (s''arr' + Chr(136) +
           'ter dans son territoire), P ou Pause, F2 (nouvelle partie).');
      LAdd('' + Chr(10) + 'Manette : croix ou stick gauche (direction), A (comme Espace ; reprendre ; rejouer ' +
           'apr' + Chr(138) + 's la fin), Menu (pause), Affichage (nouvelle partie).' + Chr(10));
      LAdd('' + 'D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur trace de petits rectangles et ' +
           'rentre d' + Chr(138) + 's qu''un ennemi approche ; un clic, une touche ou le menu l''arr' + Chr(136) +
           'te. Options -> Sons : bruitages (trac' + Chr(130) + ', zone conquise, vie perdue, niveau, fin).');
      Dummy := LMsgBox('TileMan - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : Dummy := Ask('TileMan pour OS/2-0 (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'TILEMAN.PAS de 7iles.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos de TileMan', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= GY + 238) And (Y < GY + 266) Then NewGame
    Else If (Y >= GY + 274) And (Y < GY + 302) Then SetPause(1 - Paused);
  End;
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
  { une touche arrete la demonstration }
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    KeyChar := False;
    Exit;
  End;
  If PadAsk <> 0 Then PadAskEnd(False);
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_UP Then Begin Steer(1); Exit; End;
    If Vk = VK_DOWN Then Begin Steer(2); Exit; End;
    If Vk = VK_LEFT Then Begin Steer(3); Exit; End;
    If Vk = VK_RIGHT Then Begin Steer(4); Exit; End;
    If Vk = VK_PAUSE Then Begin SetPause(1 - Paused); Exit; End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And KC_ALT) <> 0) Or ((Fl And KC_CTRL) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Ch = 80) Or (Ch = 112) Then SetPause(1 - Paused)    { P }
  Else If (Ch = 78) Or (Ch = 110) Then NewGame            { N (comme le prototype) }
  Else If Ch = 32 Then
  Begin
    { Espace : s'arreter (seulement dans son territoire) }
    If Drawing = 0 Then
    Begin
      PDir := 0; NextDir := 0;
    End;
  End
  Else KeyChar := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      If Lo16(Mp1) = 1 Then
        { arret de fait pendant les menus et les boites de message }
        If WinQueryFocus(HWND_DESKTOP) = Client Then
        Begin
          PadPoll;
          GameTick;
        End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        SaveIni;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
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

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

{ police 8 x 16 du VGA (VIOCALLS) pour les textes agrandis }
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
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Procedure RunTests;
Var Ok, K, N, Mn, Mx, V, T, Nt : LongInt; S : String; Good : Boolean;
Begin
  Ok := 0; Nt := 0;
  Log('TILEMAN : essais (/TEST)');
  { TEST1 : sons fabriques, longueur et amplitude }
  Good := True; S := '';
  For N := 0 To NSnd - 1 Do
  Begin
    Mn := 255; Mx := 0;
    For K := 0 To SndLen[N] - 1 Do
    Begin
      V := SndBuf[SndOfs[N] + K];
      If V < Mn Then Mn := V;
      If V > Mx Then Mx := V;
    End;
    S := S + ' ' + IStr(SndLen[N] * 1000 Div SndRate) + 'ms/' + IStr(Mx - Mn);
    If (SndLen[N] = 0) Or (Mx - Mn < 20) Then Good := False;
  End;
  { le tic est court et plus discret que les autres ; les sons de capture
    sont de plus en plus longs }
  If (SndLen[SN_TICK] * 1000 Div SndRate > 40) Then Good := False;
  If Not ((SndLen[SN_CAP1] < SndLen[SN_CAP2]) And (SndLen[SN_CAP2] < SndLen[SN_CAP3])) Then Good := False;
  For N := 1 To NSnd - 1 Do If SndPri[N] <= SndPri[SN_TICK] Then Good := False;
  Log('TILEMAN : TEST1 sons' + S + ' (' + IStr(NSndBuf) + ' octets)');
  Inc(Nt); If Good Then Inc(Ok);
  { TEST2 : son d'une zone conquise selon sa taille }
  S := IStr(CapSound(1)) + IStr(CapSound(24)) + IStr(CapSound(25)) + IStr(CapSound(99)) + IStr(CapSound(100)) +
       IStr(CapSound(400));
  Log('TILEMAN : TEST2 son de capture ' + S);
  Inc(Nt); If S = '112233' Then Inc(Ok);
  { TEST3 : manette (etats simules) }
  Good := True; S := '';
  AutoAll := 0; PadOk := 1; PadUse := 1; PadConn := 1; PadPrev := 0; PadLastD := 0; PadAsk := 0;
  Seed := 7; NewGame;
  PadHandle(0, 30000, 0, -1);                 { stick a droite : la partie part vers la droite }
  If (State <> 1) Or (NextDir <> 4) Then Good := False;
  S := S + 'd' + IStr(NextDir);
  NextDir := 0;
  PadHandle(0, 30000, 2000, -1);              { toujours a droite : rien de plus }
  If NextDir <> 0 Then Good := False;
  PadHandle(GB_UP, 0, 0, 0);                  { croix haut }
  If NextDir <> 1 Then Good := False;
  S := S + IStr(NextDir);
  PadHandle(0, 0, 0, 6);                      { chapeau a gauche }
  If NextDir <> 3 Then Good := False;
  S := S + IStr(NextDir);
  PadHandle(0, 0, -30000, -1);                { stick vers le bas }
  If NextDir <> 2 Then Good := False;
  S := S + IStr(NextDir);
  PadHandle(0, 5000, 5000, -1);               { zone morte }
  PadHandle(GB_MENU, 0, 0, -1);               { Menu : pause }
  If Paused <> 1 Then Good := False;
  S := S + ' p' + IStr(Paused);
  PadHandle(GB_MENU, 0, 0, -1);               { tenu : rien }
  If Paused <> 1 Then Good := False;
  PadHandle(0, 0, 0, -1);
  PadHandle(GB_MENU, 0, 0, -1);               { Menu : reprise }
  If Paused <> 0 Then Good := False;
  S := S + IStr(Paused);
  PadHandle(0, 0, 0, -1);
  PadHandle(GB_VIEW, 0, 0, -1);               { Affichage : question }
  If PadAsk <> 1 Then Good := False;
  S := S + ' q' + IStr(PadAsk);
  PadHandle(0, 0, 0, -1);
  PadHandle(GB_B, 0, 0, -1);                  { B : non }
  If (PadAsk <> 0) Or (State <> 1) Then Good := False;
  S := S + IStr(PadAsk);
  Lives := 1; Score := 1234;
  Hit('Essai.');                               { derniere vie : fin de partie }
  If State <> 4 Then Good := False;
  S := S + ' fin' + IStr(State);
  PadHandle(0, 0, 0, -1);
  PadHandle(GB_A, 0, 0, -1);                  { A apres la fin : nouvelle partie }
  If (State <> 0) Or (Lives <> 3) Or (Score <> 0) Then Good := False;
  S := S + ' a' + IStr(State) + IStr(Lives);
  { demonstration : un bouton l'arrete }
  AutoAll := 1; NewGame;
  PadHandle(0, 30000, 0, -1);
  If AutoAll <> 1 Then Good := False;
  PadHandle(GB_A, 30000, 0, -1);
  If (AutoAll <> 0) Or (State <> 0) Then Good := False;
  S := S + ' demo' + IStr(AutoAll);
  Log('TILEMAN : TEST3 manette ' + S);
  Inc(Nt); If Good Then Inc(Ok);
  PadOk := 0; PadUse := 0; PadConn := 0;
  { TEST4 : parties jouees par l'IA de la demonstration (graine fixe) }
  Seed := 2026; AutoAll := 1;
  NCapt := 0; NHitSelf := 0; NHitEn := 0; NHitTr := 0; NLevelUp := 0; NGames := 0;
  NewGame;
  Mx := 1;
  For T := 1 To 40000 Do
  Begin
    GameTick;
    If Level > Mx Then Mx := Level;
  End;
  S := 'tops 40000 zones ' + IStr(NCapt) + ' niveaux ' + IStr(NLevelUp) + ' parties finies ' + IStr(NGames) +
       ' vies perdues : ennemi ' + IStr(NHitEn) + ', trace coupee ' + IStr(NHitTr) + ', trace recoupee ' +
       IStr(NHitSelf) + ' ; meilleur niveau ' + IStr(Mx);
  Log('TILEMAN : TEST4 demonstration ' + S);
  Inc(Nt);
  If (NHitSelf = 0) And (NLevelUp >= 2) And (NCapt >= 50) Then Inc(Ok);
  { TEST5 : la demonstration s'arrete et laisse une partie normale }
  StopDemo;
  Inc(Nt);
  If (AutoAll = 0) And (State = 0) And (Lives = 3) Then Inc(Ok);
  Log('TILEMAN : TEST5 arret de la demonstration etat ' + IStr(State) + ' demo ' + IStr(AutoAll));
  Log('TILEMAN : ' + IStr(Ok) + '/' + IStr(Nt) + ' essais reussis');
End;

Var
  Fl, H0, H1, H2, H3, H4, Dis, Sw, Sh, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LMsg := ''; AutoAll := 0; Speed := 1; Banner := ''; Banner2 := ''; BnShown := 0; NewBn := 0;
  Client := 0; Frame := 0; TestMode := 0; SoundOn := 1; NoIni := 0; LPad := -1; LastGain := 0;
  BPh := 0; BTgt := -1; BWait := 0; SndCur := 0; SndEnd := 0;
  NCapt := 0; NHitSelf := 0; NHitEn := 0; NHitTr := 0; NLevelUp := 0; NGames := 0;
  PadOk := 0; GpMod := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; PadPend := 0;
  PadAsk := 0; PadLastD := 0; RumbleT := 0; RumbleBig := 0;
  IniPathSet;
  LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then
    Begin
      SoundOn := 0; NoIni := 1;
    End;
    If S = '/TEST' Then TestMode := 1;
  End;
  MakeSounds;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee : les messages de la premiere partie la citent }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
      PadLastD := PadDir(GpSt[1], GpSt[2], GpSt[3], GpSt[10]);
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('TILEMAN'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Score := 0; Lives := 3; Level := 1; Paused := 0;
  StartLevel;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TILEMAN'), Z2('TileMan'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + Chr(130) + 'monstration');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SLOW, 'Vitesse ~lente');
  MItem(MIS_TEXT, MIA_CHECKED, CM_NORMAL, 'Vitesse n~ormale');
  MItem(MIS_TEXT, 0, CM_FAST, 'Vitesse ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MenuClose(H3, 1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de TileMan');
  MenuClose(H2, 2);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SetMarks;
  SetSpeed(Speed);
  SetTitle;
  If AutoAll <> 0 Then Msg := 'L''ordinateur joue seul. Un clic, une touche ou le menu Partie arr' + Chr(136) +
                              'te la d' + Chr(130) + 'monstration.';
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
