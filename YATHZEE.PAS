{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: YATHZEE - jeu de des Yahtzee pour le Presentation Manager
                d'OS/2-0 (dossier Jeux du bureau).
}

Program YATHZEE;

{$R-,S-,I-}

{ Compilation : OS2PC YATHZEE.PAS   (produit YATHZEE.EXE)

  Portage vers OS/2-0 du prototype YATHZEE.PAS du depot 7iles (Turbo
  Pascal, mode texte, feuille de pointage en caracteres semi-graphiques,
  des choisis en tapant leur numero) : fenetre de Presentation Manager
  avec menus, des dessines, feuille de pointage cliquable (les points
  possibles sont affiches en gris), barre d'etat et apparence d'OS/2.

  Treize tours : a chaque tour, jusqu'a trois lancers des cinq des ; entre
  les lancers, on garde les des voulus (clic). Puis on inscrit le resultat
  dans une case libre de la feuille (clic sur la ligne). Section
  superieure : as a six (somme des des de cette valeur), prime de 35 si
  elle totalise 63 ou plus. Section inferieure : brelan et carre (somme
  des des), full (25), petite suite de 4 (30), grande suite de 5 (40),
  Yahtzee : cinq des pareils (50), chance (somme) ; prime de 100 pour
  chaque Yahtzee de plus apres un premier Yahtzee de 50.

  Modes : seul (comme le prototype), contre l'ordinateur ou deux joueurs.
  Clavier : Espace ou Entree (lancer), 1 a 5 (garder un de), fleches
  gauche et droite (curseur de de), haut et bas (curseur de case), G
  (garder le de du curseur), I (inscrire dans la case du curseur), F2
  (nouvelle partie), D (demonstration), F1 (regles).
  Parametres : /SEED:n (hasard reproductible) ; /AUTO (demarre en mode
  Demonstration) ; /NOSOUND (sans les sons) ; /TEST (essais sans
  fenetre, resultat sur le port serie COM1).

  Ordinateur (contre l'ordinateur et demonstration ; demande 195) : pour
  chaque facon de garder les des (32 au plus, celles qui gardent les memes
  valeurs ne sont comptees qu'une fois), il calcule exactement la moyenne,
  sur tous les resultats possibles des des relances (6 puissance n), de
  la meilleure inscription qu'il pourrait faire ensuite (points ajustes :
  section superieure jugee par rapport a trois des de la valeur, prime
  Yahtzee, suites, full...) ; il garde les des de la meilleure moyenne, et
  s'arrete quand tout garder vaut le plus. Puis il inscrit les des dans la
  case qui rapporte le plus. Le calcul est decoupe : quelques milliers de
  tirages par tic de la minuterie (ThinkStep), PM n'est jamais bloque.

  Sons (demande 195). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle, ou sans carte son, le jeu reste muet et rien
  n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier : ondes triangulaires et bruit, AccTone,
  AccBake). Lancer : les des qui roulent, des chocs de plus en plus
  espaces (quatre plus deux par de lance, cinq variantes) et un choc
  sourd final ; de garde : un clic qui monte (qui descend quand on le
  libere) ; points inscrits : deux notes (zero : deux notes graves ;
  combinaison de 25 points et plus : un arpege) ; Yahtzee aux des : une
  fanfare ; prime de 35 ou de 100 : une montee rapide ; fin de partie :
  une cadence (victoire, partie seule ou demonstration) ou trois notes qui
  descendent (l'ordinateur gagne) ; geste refuse : deux notes douces.
  Une inscription est assemblee (ComposeSeq : points, prime, fin) dans un
  tampon ; comme MDM lit le son la ou il est, deux tampons servent a tour
  de role. Partie -> Sons coupe ou remet les sons.

  Manette de jeu (demande 195, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees
  par nom ; sans elle, le menu Manette est grise (sauf "Etat de la
  manette..."). GpPoll est appele a chaque tic (50 ms) ; PadApply traduit
  l'etat lu : croix, chapeau ou stick gauche, gauche et droite, deplacent
  le curseur de de (barre bleue sous le de), haut et bas le curseur de
  case (cadre bleu dans la colonne du joueur, seulement sur les cases
  libres) ; repetition apres 300 ms, puis toutes les 150 ms. A lance ou
  relance les des (apres la fin : nouvelle partie), X garde ou libere le
  de du curseur, Y inscrit les des dans la case du curseur, B libere tous
  les des gardes, Start (Menu) commence une nouvelle partie, Affichage
  (View) lance la demonstration. Avec la manette, la fin de partie ne
  passe pas par une boite de message : le resultat est dans la barre
  d'etat. Vibrations (option) : geste refuse, Yahtzee, fin de partie.

  Demonstration (demande 195, Partie -> Demonstration, ou D) :
  l'ordinateur joue seul une partie de treize tours avec la strategie
  ci-dessus, a un rythme lisible (le roulement des des 0,5 s, les des
  gardes montres 0,9 s avant de relancer), avec les sons ; une partie
  finie, la suivante commence 4 s plus tard. Un clic, une touche, un
  bouton (ou la croix) de la manette, ou une commande du menu Partie
  arrete la demonstration : une nouvelle partie commence dans le mode
  choisi. Le titre de la fenetre devient "Yahtzee - Demonstration".

  Reglages : YATHZEE.INI, a cote de YATHZEE.EXE (mode, sons, manette,
  vibrations, numero de la manette), lu au demarrage et ecrit a chaque
  changement ; sur le CD-ROM (lecture seule), l'ecriture echoue sans
  bruit. }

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
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_ROLL = 102; CM_QUIT = 104; CM_DEMO = 105; CM_SOUND = 106;
  CM_SOLO = 111; CM_VSCPU = 112; CM_TWO = 113;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; roulement des des : 10 tics ; attentes de
    l'ordinateur (en tics, une fois et demie en demonstration) }
  TickMs = 50; AnimTics = 10; WTurn = 10; WRoll = 8; WHold = 12; DemoWaitGame = 80;
  ThinkBudget = 3000;            { tirages examines par tic au plus (un masque entier au moins) }
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025;
  SN_ROLL = 0;                   { 0 a 4 : un a cinq des lances }
  SN_HOLD = 5; SN_FREE = 6; SN_SCORE = 7; SN_ZERO = 8; SN_BIG = 9; SN_YAHTZEE = 10; SN_BONUS = 11;
  SN_END = 12; SN_LOSE = 13; SN_DENY = 14; NSnd = 15;
  AccMax = 20000; MixMax = 36000;
  NCat = 13;
  { feuille (zone client, Y vers le bas) }
  SX = 10; SY = 10; LabW = 168; ColW = 68; RowH = 20;
  DX0 = 352; DY0 = 120; DSz = 44; DStep = 52;   { des }
  PnX = 344; PW = 254;
  CWant = 606; CHWant = 412;
  { hauteur et force des chocs du roulement (pseudo-hasard fixe) }
  RollHz : Array[0..15] Of LongInt = (2300, 1700, 2600, 1900, 2100, 1500, 2450, 1800, 2000, 2700, 1650, 2200,
                                      1950, 2400, 1750, 2050);

Type
  TCnt = Array[0..6] Of LongInt;   { nombre de des de chaque valeur }

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Sc : Array[0..2 * NCat - 1] Of LongInt;         { joueur * 13 + case ; -1 : case libre }
  YBonus : Array[0..1] Of LongInt;               { primes Yahtzee (100 chacune) }
  Dice, Held : Array[0..4] Of LongInt;
  Turn, NPlay, Mode, Rolls, RoundNo, Anim, Over, Seed, CpuStep, Wait, Best : LongInt;
  Demo, DemoWait, Modal, TestMode, DenyN, DieSel, CatSel, CurOn, NRolls, NTakes : LongInt;
  Msg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ journal : port serie COM1 (mode /TEST) }
Procedure ComLog(S : String);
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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), joues par MDM         }
{ ==================================================================== }

Var
  SndBuf : Array[0..109999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen, SndCnt : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, MixCur, NoiseR, LastSndLen, LastSndPeak, LastSnd : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  Mix : Array[0..MixMax - 1] Of LongInt; { assemblage d'une inscription }
  MixOut : Array[0..2 * MixMax - 1] Of Byte;  { deux tampons joues a tour de role }
  MixAt : Array[0..2] Of LongInt;        { debut de chaque morceau du dernier assemblage }

{ onde triangulaire : phase sur 16 bits, amplitude Vol }
Function Tri(Ph, Vol : LongInt) : LongInt;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then Tri := Ph * Vol Div 16384 - Vol
  Else Tri := Vol - (Ph - 32768) * Vol Div 16384;
End;

Procedure AccClear(Ms : LongInt);
Var K : LongInt;
Begin
  AccLen := MinL(SndRate * Ms Div 1000, AccMax);
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 percussion (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100;
  For K := 0 To Len - 1 Do
  Begin
    I := St + K;
    If I >= AccLen Then Break;
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If Kind = 1 Then
    Begin
      If K < 60 Then Env := K * 255 Div 60
      Else If K > Rel Then Env := 255 * (Len - K) Div (Len - Rel)
      Else Env := 255 - (K * 40 Div Len);
    End
    Else
    Begin
      Env := 255 * (Len - K) Div Len;
      Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind = 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
    End
    Else V := Tri(Ph, Vol);
    Acc[I] := Acc[I] + V * Env Div 255;
  End;
End;

{ l'accumulateur devient le son N (8 bits non signes) }
Procedure AccBake(N : LongInt);
Var K, V : LongInt;
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
  If NSndBuf + AccLen > SizeOf(SndBuf) Then Exit;
  For K := 0 To AccLen - 1 Do
  Begin
    V := Acc[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    SndBuf[NSndBuf + K] := 128 + V;
  End;
  SndLen[N] := AccLen;
  NSndBuf := NSndBuf + AccLen;
End;

Procedure MakeSounds;
Var K, N, I, T, G : LongInt;
Begin
  NSndBuf := 0; NoiseR := 1313;
  { roulement de N des : K = 4 + 2 N chocs de plus en plus espaces (les
    des ralentissent : 16 ms entre les deux premiers, puis un ecart qui
    grandit de facon reguliere jusqu'a 420 ms), puis un choc sourd sur la
    table }
  For N := 1 To 5 Do
  Begin
    AccClear(520);
    K := 4 + 2 * N;
    G := (420 - 16 * (K - 1)) * 200 Div ((K - 1) * (K - 2));
    T := 0;
    For I := 0 To K - 1 Do
    Begin
      AccTone(T, 8, 0, 0, 45 - I * 15 Div K, 2);
      AccTone(T, 18, RollHz[(I + N * 3) Mod 16], RollHz[(I + N * 3) Mod 16] - 300, 55 - I * 20 Div K, 0);
      T := T + 16 + G * I Div 100;
    End;
    AccTone(440, 70, 140, 90, 70, 0);
    AccTone(440, 20, 0, 0, 35, 2);
    AccBake(SN_ROLL + N - 1);
  End;
  { de garde : clic qui monte ; libere : clic qui descend }
  AccClear(70);
  AccTone(0, 6, 0, 0, 25, 2);
  AccTone(0, 60, 900, 1400, 60, 0);
  AccBake(SN_HOLD);
  AccClear(70);
  AccTone(0, 6, 0, 0, 25, 2);
  AccTone(0, 60, 1300, 850, 55, 0);
  AccBake(SN_FREE);
  { points inscrits : deux notes (sol, do) }
  AccClear(330);
  AccTone(0, 110, 784, 784, 60, 1);
  AccTone(115, 210, 1047, 1047, 60, 1);
  AccBake(SN_SCORE);
  { zero inscrit : deux notes graves }
  AccClear(400);
  AccTone(0, 150, 220, 220, 60, 1);
  AccTone(160, 230, 185, 185, 60, 1);
  AccBake(SN_ZERO);
  { combinaison de 25 points et plus : arpege (do mi sol do) }
  AccClear(560);
  AccTone(0, 100, 523, 523, 60, 1);
  AccTone(100, 100, 659, 659, 60, 1);
  AccTone(200, 100, 784, 784, 60, 1);
  AccTone(300, 250, 1047, 1047, 60, 1);
  AccBake(SN_BIG);
  { Yahtzee aux des : fanfare (sol do mi sol, accord tenu, trille) }
  AccClear(1450);
  AccTone(0, 110, 392, 392, 65, 1);
  AccTone(115, 110, 523, 523, 65, 1);
  AccTone(230, 110, 659, 659, 65, 1);
  AccTone(345, 220, 784, 784, 65, 1);
  For I := 0 To 5 Do AccTone(575 + I * 60, 55, 1047 + (I And 1) * 128, 1047 + (I And 1) * 128, 45, 1);
  AccTone(940, 500, 1047, 1047, 55, 1);
  AccTone(940, 500, 784, 784, 30, 1);
  AccTone(940, 500, 659, 659, 30, 1);
  AccBake(SN_YAHTZEE);
  { prime (35 ou 100) : montee rapide }
  AccClear(380);
  For I := 0 To 5 Do AccTone(I * 45, 60, 880 + I * 147, 880 + I * 147, 50, 0);
  AccTone(270, 110, 1760, 1760, 45, 1);
  AccBake(SN_BONUS);
  { fin de partie : cadence (fa sol do, accord) }
  AccClear(1350);
  AccTone(0, 220, 698, 698, 60, 1);
  AccTone(230, 220, 784, 784, 60, 1);
  AccTone(460, 850, 1047, 1047, 60, 1);
  AccTone(460, 850, 659, 659, 30, 1);
  AccTone(460, 850, 523, 523, 30, 1);
  AccBake(SN_END);
  { l'ordinateur gagne : trois notes qui descendent }
  AccClear(1150);
  AccTone(0, 240, 392, 392, 65, 1);
  AccTone(250, 240, 330, 330, 65, 1);
  AccTone(500, 620, 262, 262, 70, 1);
  AccBake(SN_LOSE);
  { geste refuse : deux notes douces }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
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

{ joue le son N (en /TEST : seulement compte) }
Procedure PlaySnd(N : LongInt);
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  LastSnd := N;
  Inc(SndCnt[N]);
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ajoute le son N a l'assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ trois sons a la suite (-1 : aucun), 50 ms entre deux ; rend la
  longueur et laisse le resultat dans le tampon MixCur }
Function ComposeSeq(A, B, C : LongInt) : LongInt;
Var K, T, Tot, V, Base, Pk : LongInt; Ns : Array[0..2] Of LongInt;
Begin
  Ns[0] := A; Ns[1] := B; Ns[2] := C;
  T := 0;
  For K := 0 To 2 Do
  Begin
    MixAt[K] := -1;
    If Ns[K] >= 0 Then
    Begin
      MixAt[K] := T;
      T := T + SndLen[Ns[K]] + SndRate * 50 Div 1000;
    End;
  End;
  Tot := MinL(T, MixMax);
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  For K := 0 To 2 Do
    If Ns[K] >= 0 Then AddSnd(Ns[K], MixAt[K], Tot);
  Base := MixCur * MixMax; Pk := 0;
  For K := 0 To Tot - 1 Do
  Begin
    V := Mix[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    MixOut[Base + K] := 128 + V;
  End;
  LastSndLen := Tot; LastSndPeak := Pk;
  ComposeSeq := Tot;
End;

Procedure PlaySeq(A, B, C : LongInt);
Var L : LongInt;
Begin
  If A >= 0 Then Inc(SndCnt[A]);
  If B >= 0 Then Inc(SndCnt[B]);
  If C >= 0 Then Inc(SndCnt[C]);
  LastSnd := A;
  If (TestMode = 0) And ((SoundOn = 0) Or (MdmFn = 0)) Then Exit;
  L := ComposeSeq(A, B, C);
  If TestMode <> 0 Then Exit;
  Dummy := MdmPlay(LongInt(@MixOut[MixCur * MixMax]), L, SndRate, 8, 1);
  MixCur := 1 - MixCur;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadRepD, PadRepT : LongInt;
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
  RumbleT := 0;
End;

{ vibration de T tics (50 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

Function CatName(C : LongInt) : String;
Begin
  Case C Of
    0 : CatName := 'As';
    1 : CatName := 'Deux';
    2 : CatName := 'Trois';
    3 : CatName := 'Quatre';
    4 : CatName := 'Cinq';
    5 : CatName := 'Six';
    6 : CatName := 'Brelan';
    7 : CatName := 'Carr' + Chr(130);
    8 : CatName := 'Full (25)';
    9 : CatName := 'Petite suite (30)';
    10 : CatName := 'Grande suite (40)';
    11 : CatName := 'Yahtzee (50)';
  Else
    CatName := 'Chance';
  End;
End;

Function IsCpu(P : LongInt) : Boolean;
Begin
  IsCpu := (Demo <> 0) Or ((Mode = 1) And (P = 1));
End;

Function PName(P : LongInt) : String;
Begin
  If Demo <> 0 Then PName := 'Ordi'
  Else If Mode = 0 Then PName := 'Vous'
  Else If Mode = 1 Then
  Begin
    If P = 0 Then PName := 'Vous' Else PName := 'Ordi';
  End
  Else PName := 'Joueur ' + IStr(P + 1);
End;

{ attente de l'ordinateur : une fois et demie en demonstration }
Function CpuW(N : LongInt) : LongInt;
Begin
  If Demo <> 0 Then CpuW := N * 3 Div 2 Else CpuW := N;
End;

{ ==================================================================== }
{ Points                                                                }
{ ==================================================================== }

Procedure DiceCnt(Var N : TCnt);
Var K : LongInt;
Begin
  For K := 0 To 6 Do N[K] := 0;
  For K := 0 To 4 Do Inc(N[Dice[K]]);
End;

Function MaxSameN(Var N : TCnt) : LongInt;
Var K, M : LongInt;
Begin
  M := 0;
  For K := 1 To 6 Do If N[K] > M Then M := N[K];
  MaxSameN := M;
End;

{ plus longue suite de valeurs differentes }
Function RunLenN(Var N : TCnt) : LongInt;
Var K, R, M : LongInt;
Begin
  R := 0; M := 0;
  For K := 1 To 6 Do
    If N[K] > 0 Then
    Begin
      Inc(R);
      If R > M Then M := R;
    End
    Else R := 0;
  RunLenN := M;
End;

Function SumN(Var N : TCnt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 1 To 6 Do S := S + N[K] * K;
  SumN := S;
End;

{ points que vaudraient des des de comptes N dans la case C }
Function ScoreN(C : LongInt; Var N : TCnt) : LongInt;
Var K, S, M : LongInt; Two, Three : Boolean;
Begin
  M := MaxSameN(N);
  S := 0;
  Case C Of
    0..5 : S := N[C + 1] * (C + 1);
    6 : If M >= 3 Then S := SumN(N);
    7 : If M >= 4 Then S := SumN(N);
    8 :
      Begin
        Two := False; Three := False;
        For K := 1 To 6 Do
        Begin
          If N[K] = 2 Then Two := True;
          If N[K] = 3 Then Three := True;
        End;
        If Two And Three Then S := 25;
      End;
    9 : If RunLenN(N) >= 4 Then S := 30;
    10 : If RunLenN(N) >= 5 Then S := 40;
    11 : If M = 5 Then S := 50;
  Else
    S := SumN(N);
  End;
  ScoreN := S;
End;

Function MaxSame : LongInt;
Var N : TCnt;
Begin
  DiceCnt(N);
  MaxSame := MaxSameN(N);
End;

{ points que vaudraient les des dans la case C }
Function Score(C : LongInt) : LongInt;
Var N : TCnt;
Begin
  DiceCnt(N);
  Score := ScoreN(C, N);
End;

Function Upper(P : LongInt) : LongInt;
Var C, S : LongInt;
Begin
  S := 0;
  For C := 0 To 5 Do If Sc[P * NCat + C] > 0 Then S := S + Sc[P * NCat + C];
  Upper := S;
End;

Function Bonus(P : LongInt) : LongInt;
Begin
  If Upper(P) >= 63 Then Bonus := 35 Else Bonus := 0;
End;

Function Total(P : LongInt) : LongInt;
Var C, S : LongInt;
Begin
  S := 0;
  For C := 0 To NCat - 1 Do If Sc[P * NCat + C] > 0 Then S := S + Sc[P * NCat + C];
  Total := S + Bonus(P) + YBonus[P];
End;

Function Free(P, C : LongInt) : Boolean;
Begin
  Free := Sc[P * NCat + C] < 0;
End;

{ ==================================================================== }
{ Ordinateur                                                            }
{ ==================================================================== }

{ valeur d'une inscription pour l'ordinateur (points ajustes) }
Function WorthN(C : LongInt; Var N : TCnt) : LongInt;
Var S, W : LongInt;
Begin
  S := ScoreN(C, N);
  Case C Of
    0..5 :
      Begin
        W := (S - 3 * (C + 1)) * 2 + S;
        If S = 0 Then W := -4 * (C + 1);
      End;
    6, 7 : If S > 0 Then W := S - 12 Else W := -18 + C;
    8 : If S > 0 Then W := 30 Else W := -16;
    9 : If S > 0 Then W := 32 Else W := -18;
    10 : If S > 0 Then W := 45 Else W := -22;
    11 : If S > 0 Then W := 80 Else W := -30 + RoundNo * 2;
  Else
    W := S - 24;
  End;
  WorthN := W;
End;

Function Worth(P, C : LongInt) : LongInt;
Var N : TCnt;
Begin
  DiceCnt(N);
  Worth := WorthN(C, N);
End;

{ meilleure inscription possible pour P avec les comptes N (et la prime
  d'un Yahtzee de plus) }
Function BestValN(P : LongInt; Var N : TCnt) : LongInt;
Var C, B, W : LongInt;
Begin
  B := -100000;
  For C := 0 To NCat - 1 Do
    If Free(P, C) Then
    Begin
      W := WorthN(C, N);
      If W > B Then B := W;
    End;
  If (Sc[P * NCat + 11] = 50) And (MaxSameN(N) = 5) Then B := B + 100;
  BestValN := B;
End;

Function CpuCategory(P : LongInt) : LongInt;
Var C, B, W, Bw : LongInt;
Begin
  B := -1; Bw := -100000;
  For C := 0 To NCat - 1 Do
    If Free(P, C) Then
    Begin
      W := Worth(P, C);
      If W > Bw Then
      Begin
        Bw := W; B := C;
      End;
    End;
  CpuCategory := B;
End;

{ moyenne (x 1000) de la meilleure inscription apres avoir garde les des
  du masque Mask et relance les autres : tous les tirages (6 puissance n) }
Function HoldEV(P, Mask : LongInt) : LongInt;
Var Bc, N : TCnt; K, Nu, I, Sum, Tot : LongInt; O, U : Array[0..4] Of LongInt;
Begin
  For K := 0 To 6 Do Bc[K] := 0;
  Nu := 0;
  For K := 0 To 4 Do
    If ((Mask Shr K) And 1) <> 0 Then Inc(Bc[Dice[K]])
    Else
    Begin
      U[Nu] := K;
      Inc(Nu);
    End;
  If Nu = 0 Then
  Begin
    HoldEV := BestValN(P, Bc) * 1000;
    Exit;
  End;
  For I := 0 To Nu - 1 Do O[I] := 1;
  Sum := 0; Tot := 0;
  Repeat
    N := Bc;
    For I := 0 To Nu - 1 Do Inc(N[O[I]]);
    Sum := Sum + BestValN(P, N);
    Inc(Tot);
    I := 0;
    While (I < Nu) And (O[I] = 6) Do
    Begin
      O[I] := 1;
      Inc(I);
    End;
    If I < Nu Then Inc(O[I]);
  Until I >= Nu;
  HoldEV := Sum * 1000 Div Tot;
End;

{ reflexion decoupee : les masques de 31 (tout garder) a 0, ThinkBudget
  tirages par tic ; les masques qui gardent les memes valeurs ne sont
  calcules qu'une fois }
Var
  ThinkM, ThinkBest, ThinkVal, ThinkTicks, ThinkWork, ThinkMaxWork, NSeen : LongInt;
  SeenK : Array[0..31] Of LongInt;

Procedure ThinkStart;
Begin
  ThinkM := 31; ThinkBest := 31; ThinkVal := -2000000000; ThinkTicks := 0; NSeen := 0;
End;

Function MaskKey(Mask : LongInt) : LongInt;
Var K, Key : LongInt; Pw : Array[0..6] Of LongInt;
Begin
  Pw[1] := 1;
  For K := 2 To 6 Do Pw[K] := Pw[K - 1] * 6;
  Key := 0;
  For K := 0 To 4 Do
    If ((Mask Shr K) And 1) <> 0 Then Key := Key + Pw[Dice[K]];
  MaskKey := Key;
End;

{ un tic de reflexion ; True quand tout est examine (ThinkBest) }
Function ThinkStep(P : LongInt) : Boolean;
Var Work, K, Key, E, Nu, Seen : LongInt;
Begin
  Inc(ThinkTicks);
  Work := 0;
  While (ThinkM >= 0) And ((Work = 0) Or (Work < ThinkBudget)) Do
  Begin
    Key := MaskKey(ThinkM);
    Seen := 0;
    For K := 0 To NSeen - 1 Do If SeenK[K] = Key Then Seen := 1;
    If Seen = 0 Then
    Begin
      SeenK[NSeen] := Key; Inc(NSeen);
      Nu := 0;
      For K := 0 To 4 Do If ((ThinkM Shr K) And 1) = 0 Then Inc(Nu);
      E := 1;
      For K := 1 To Nu Do E := E * 6;
      Work := Work + E;
      E := HoldEV(P, ThinkM);
      If E > ThinkVal Then
      Begin
        ThinkVal := E; ThinkBest := ThinkM;
      End;
    End;
    Dec(ThinkM);
  End;
  If Work > ThinkMaxWork Then ThinkMaxWork := Work;
  ThinkWork := ThinkWork + Work;
  ThinkStep := ThinkM < 0;
End;

{ reflexion complete d'un coup (essais) }
Function CpuHoldNow(P : LongInt) : LongInt;
Begin
  ThinkStart;
  While Not ThinkStep(P) Do;
  CpuHoldNow := ThinkBest;
End;

{ ==================================================================== }
{ Dessin (Y vers le bas)                                                }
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

Var
  Face : Array[0..4] Of LongInt;    { faces affichees (hasard pendant le roulement) }

{ curseurs (clavier ou manette) visibles ? }
Function CursorShown : Boolean;
Begin
  CursorShown := ((CurOn <> 0) Or PadReady) And (Demo = 0) And (Over = 0) And Not IsCpu(Turn);
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawDie(K : LongInt);
Var X, Y, V, Bg, Fg, C, D, Lb : LongInt; Cur : Boolean;
Begin
  X := DX0 + K * DStep; Y := DY0;
  { le cadre rouge d'un de garde monte jusqu'a DY0 - 6 : tout effacer }
  FBar(X - 4, Y - 8, X + DSz + 6, Y + DSz + 27, CLR_PALEGRAY);
  Cur := CursorShown And (K = DieSel);
  If Cur Then Lb := CLR_YELLOW Else Lb := CLR_PALEGRAY;
  If Rolls = 0 Then
  Begin
    Bg := CLR_PALEGRAY; Fg := CLR_DARKGRAY;
  End
  Else
  Begin
    Bg := CLR_WHITE; Fg := CLR_BLACK;
  End;
  If Held[K] <> 0 Then Y := Y - 3;
  FBar(X + 3, Y + 3, X + DSz + 2, Y + DSz + 2, CLR_DARKGRAY);
  FBar(X + 2, Y, X + DSz - 3, Y + DSz - 1, Bg);
  FBar(X, Y + 2, X + DSz - 1, Y + DSz - 3, Bg);
  Edge(X, Y + 2, X + DSz - 1, Y + DSz - 3, Bg, CLR_DARKGRAY);
  If Held[K] <> 0 Then
  Begin
    Edge(X - 2, Y - 2, X + DSz + 1, Y + DSz + 1, CLR_RED, CLR_RED);
    Edge(X - 3, Y - 3, X + DSz + 2, Y + DSz + 2, CLR_RED, CLR_RED);
    OutTxt(X + (DSz - 40) Div 2, DY0 + DSz + 8, 'gard' + Chr(130), CLR_DARKRED, Lb);
  End
  Else If (Rolls > 0) And (Rolls < 3) And Not IsCpu(Turn) And (Over = 0) Then
    OutTxt(X + DSz Div 2 - 4, DY0 + DSz + 8, IStr(K + 1), CLR_DARKGRAY, Lb);
  { curseur de de : barre bleue dessous }
  If Cur Then FBar(X, DY0 + DSz + 24, X + DSz - 1, DY0 + DSz + 26, CLR_BLUE);
  If Rolls = 0 Then
  Begin
    OutTxt(X + DSz Div 2 - 4, Y + DSz Div 2 - 8, '?', Fg, Bg);
    Exit;
  End;
  V := Face[K]; C := DSz Div 2; D := 11;
  If (V = 1) Or (V = 3) Or (V = 5) Then Disc(X + C, Y + C, 4, Fg);
  If V >= 2 Then
  Begin
    Disc(X + C - D, Y + C - D, 4, Fg); Disc(X + C + D, Y + C + D, 4, Fg);
  End;
  If V >= 4 Then
  Begin
    Disc(X + C + D, Y + C - D, 4, Fg); Disc(X + C - D, Y + C + D, 4, Fg);
  End;
  If V = 6 Then
  Begin
    Disc(X + C - D, Y + C, 4, Fg); Disc(X + C + D, Y + C, 4, Fg);
  End;
End;

Function RowY(R : LongInt) : LongInt;
Begin
  RowY := SY + R * RowH;
End;

Function CatRow(C : LongInt) : LongInt;
Begin
  If C < 6 Then CatRow := 1 + C Else CatRow := 3 + C;
End;

Procedure Cell(R, P : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  X := SX + LabW + P * ColW; Y := RowY(R);
  FBar(X, Y, X + ColW - 1, Y + RowH - 1, Bg);
  FBar(X, Y, X, Y + RowH - 1, CLR_DARKGRAY);
  FBar(X, Y + RowH - 1, X + ColW - 1, Y + RowH - 1, CLR_DARKGRAY);
  OutTxt(X + ColW - 8 - Length(S) * 8, Y + 2, S, Fg, Bg);
End;

Procedure Lab(R : LongInt; S : String; Fg, Bg : LongInt);
Var Y : LongInt;
Begin
  Y := RowY(R);
  FBar(SX, Y, SX + LabW - 1, Y + RowH - 1, Bg);
  FBar(SX, Y + RowH - 1, SX + LabW - 1, Y + RowH - 1, CLR_DARKGRAY);
  OutTxt(SX + 6, Y + 2, S, Fg, Bg);
End;

Procedure DrawSheet;
Var P, C, R, V, W, X, Y : LongInt; Bg : LongInt;
Begin
  W := LabW + NPlay * ColW;
  Edge(SX - 2, SY - 2, SX + W + 1, RowY(18) + 1, CLR_DARKGRAY, CLR_WHITE);
  Lab(0, 'Feuille de pointage', CLR_WHITE, CLR_DARKBLUE);
  For P := 0 To NPlay - 1 Do
    If (P = Turn) And (Over = 0) Then Cell(0, P, PName(P), CLR_YELLOW, CLR_DARKBLUE)
    Else Cell(0, P, PName(P), CLR_WHITE, CLR_DARKBLUE);
  For C := 0 To NCat - 1 Do
  Begin
    R := CatRow(C);
    Bg := CLR_WHITE;
    Lab(R, CatName(C), CLR_BLACK, Bg);
    For P := 0 To NPlay - 1 Do
    Begin
      V := Sc[P * NCat + C];
      If V >= 0 Then Cell(R, P, IStr(V), CLR_BLACK, Bg)
      Else If (P = Turn) And (Rolls > 0) And (Over = 0) And (Anim = 0) Then
        Cell(R, P, IStr(Score(C)), CLR_DARKGRAY, CLR_YELLOW)
      Else Cell(R, P, '', CLR_BLACK, Bg);
    End;
  End;
  { curseur de case : cadre bleu dans la colonne du joueur }
  If CursorShown And Free(Turn, CatSel) Then
  Begin
    X := SX + LabW + Turn * ColW; Y := RowY(CatRow(CatSel));
    Edge(X + 1, Y, X + ColW - 1, Y + RowH - 2, CLR_BLUE, CLR_BLUE);
    Edge(X + 2, Y + 1, X + ColW - 2, Y + RowH - 3, CLR_BLUE, CLR_BLUE);
  End;
  Lab(7, 'Total sup' + Chr(130) + 'rieur', CLR_DARKBLUE, CLR_PALEGRAY);
  Lab(8, 'Prime 35 (63 et +)', CLR_DARKBLUE, CLR_PALEGRAY);
  Lab(16, 'Prime Yahtzee', CLR_DARKBLUE, CLR_PALEGRAY);
  Lab(17, 'TOTAL', CLR_WHITE, CLR_DARKBLUE);
  For P := 0 To NPlay - 1 Do
  Begin
    Cell(7, P, IStr(Upper(P)) + '/63', CLR_DARKBLUE, CLR_PALEGRAY);
    Cell(8, P, IStr(Bonus(P)), CLR_DARKBLUE, CLR_PALEGRAY);
    Cell(16, P, IStr(YBonus[P]), CLR_DARKBLUE, CLR_PALEGRAY);
    Cell(17, P, IStr(Total(P)), CLR_YELLOW, CLR_DARKBLUE);
  End;
End;

Function RollLabel : String;
Begin
  If Rolls = 0 Then RollLabel := 'Lancer les d' + Chr(130) + 's'
  Else If Rolls < 3 Then RollLabel := 'Relancer (' + IStr(3 - Rolls) + ')'
  Else RollLabel := 'Choisissez une case';
End;

Procedure DrawPanel;
Var K : LongInt;
Begin
  BigText(PnX + (PW - 7 * 16) Div 2, SY + 2, 'YAHTZEE', CLR_DARKRED, CLR_PALEGRAY);
  FBar(PnX, SY + 44, PnX + PW - 1, SY + 100, CLR_PALEGRAY);
  If Over = 0 Then
  Begin
    OutTxt(PnX, SY + 48, 'Tour ' + IStr(RoundNo) + ' sur 13', CLR_BLACK, CLR_PALEGRAY);
    OutTxt(PnX, SY + 66, 'A jouer : ' + PName(Turn), CLR_DARKBLUE, CLR_PALEGRAY);
    OutTxt(PnX, SY + 84, 'Lancers : ' + IStr(Rolls) + ' sur 3', CLR_BLACK, CLR_PALEGRAY);
  End
  Else OutTxt(PnX, SY + 48, 'Partie termin' + Chr(130) + 'e', CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To 4 Do DrawDie(K);
  Button(PnX + 8, SY + 194, PW - 16, 32, RollLabel, (Over = 0) And (Rolls < 3) And Not IsCpu(Turn) And (Anim = 0));
  FBar(PnX, SY + 240, PnX + PW - 1, SY + 318, CLR_PALEGRAY);
  OutTxt(PnX, SY + 244, 'Meilleur pointage : ' + IStr(Best), CLR_BLACK, CLR_PALEGRAY);
  If Demo <> 0 Then OutTxt(PnX, SY + 262, 'Mode : d' + Chr(130) + 'monstration', CLR_BLACK, CLR_PALEGRAY)
  Else If Mode = 0 Then OutTxt(PnX, SY + 262, 'Mode : seul', CLR_BLACK, CLR_PALEGRAY)
  Else If Mode = 1 Then OutTxt(PnX, SY + 262, 'Mode : contre l''ordinateur', CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(PnX, SY + 262, 'Mode : deux joueurs', CLR_BLACK, CLR_PALEGRAY);
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, SY + 284, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, SY + 284, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, SY + 284, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  Button(PnX + 8, SY + 330, PW - 16, 30, 'Nouvelle partie', True);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  DrawSheet;
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ des seulement (pendant le roulement : pas de scintillement) }
Procedure ShowDice;
Var K : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  For K := 0 To 4 Do DrawDie(K);
  Dummy := WinReleasePS(Hps);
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
  SetMark(CM_SOLO, Mode = 0); SetMark(CM_VSCPU, Mode = 1); SetMark(CM_TWO, Mode = 2);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Yahtzee - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Yahtzee'));
End;

{ geste refuse : son doux (ou bip, sans les sons) }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

{ premiere case libre de P a partir de C, dans le sens Dir (+1 ou -1) }
Function NextFree(P, C, Dir : LongInt) : LongInt;
Begin
  NextFree := -1;
  While (C >= 0) And (C < NCat) Do
  Begin
    If Free(P, C) Then
    Begin
      NextFree := C;
      Exit;
    End;
    C := C + Dir;
  End;
End;

Procedure StartTurn;
Var K : LongInt;
Begin
  Rolls := 0;
  For K := 0 To 4 Do Held[K] := 0;
  If Not Free(Turn, CatSel) Then
  Begin
    K := NextFree(Turn, CatSel, 1);
    If K < 0 Then K := NextFree(Turn, CatSel, -1);
    If K >= 0 Then CatSel := K;
  End;
  If IsCpu(Turn) Then
  Begin
    CpuStep := 1; Wait := CpuW(WTurn);
    If Demo = 0 Then Msg := Msg + ' L''ordinateur joue.';
  End
  Else
  Begin
    CpuStep := 0;
    If Msg = '' Then Msg := 'Lancez les d' + Chr(130) + 's (Espace).'
    Else If PName(Turn) = 'Vous' Then Msg := Msg + ' A vous de lancer.'
    Else Msg := Msg + ' A ' + PName(Turn) + ' de lancer.';
  End;
  Redraw;
End;

Procedure NewGame;
Var K : LongInt;
Begin
  For K := 0 To 2 * NCat - 1 Do Sc[K] := -1;
  YBonus[0] := 0; YBonus[1] := 0;
  If Mode = 0 Then NPlay := 1 Else NPlay := 2;
  If Demo <> 0 Then NPlay := 1;
  Turn := 0; RoundNo := 1; Over := 0; Anim := 0; DemoWait := 0; CatSel := 0; DieSel := 0;
  For K := 0 To 4 Do
  Begin
    Dice[K] := K + 1; Face[K] := K + 1;
  End;
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : l''ordinateur joue (clic ou touche : arr' + Chr(136) + 't).'
  Else If PadReady Then Msg := 'Manette : A lance les d' + Chr(130) + 's, X garde, Y inscrit.'
  Else Msg := '';
  StartTurn;
End;

Procedure Roll;
Var K, N : LongInt;
Begin
  If (Over <> 0) Or (Rolls >= 3) Or (Anim > 0) Then
  Begin
    Deny;
    Exit;
  End;
  If Rolls = 0 Then For K := 0 To 4 Do Held[K] := 0;
  N := 0;
  For K := 0 To 4 Do
    If Held[K] = 0 Then
    Begin
      Dice[K] := 1 + Rnd(6);
      Inc(N);
    End;
  If N = 0 Then
  Begin
    { tous les des gardes : rien a lancer }
    Deny;
    Msg := 'Tous les d' + Chr(130) + 's sont gard' + Chr(130) + 's : inscrivez-les dans une case.';
    Redraw;
    Exit;
  End;
  Inc(Rolls); Inc(NRolls);
  Anim := AnimTics;
  PlaySnd(SN_ROLL + N - 1);
  Msg := 'Lancer ' + IStr(Rolls) + ' sur 3.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Msg
  Else If Not IsCpu(Turn) Then
  Begin
    If PadReady Then
    Begin
      If Rolls < 3 Then Msg := Msg + ' X : garder, A : relancer, Y : inscrire.'
      Else Msg := Msg + ' Choisissez une case (haut, bas), puis Y.';
    End
    Else If Rolls < 3 Then Msg := Msg + ' Cliquez les d' + Chr(130) + 's ' + Chr(133) + ' garder, relancez ou ' +
      'choisissez une case.'
    Else Msg := Msg + ' Choisissez une case de la feuille.';
  End;
  Redraw;
End;

Procedure GameOver;
Var S : String; T0, T1 : LongInt;
Begin
  Over := 1;
  T0 := Total(0); T1 := Total(1);
  If T0 > Best Then Best := T0;
  If (NPlay = 2) And (T1 > Best) Then Best := T1;
  If NPlay = 1 Then S := 'Partie termin' + Chr(130) + 'e : ' + IStr(T0) + ' points.'
  Else If T0 > T1 Then S := PName(0) + ' gagne ' + IStr(T0) + ' ' + Chr(133) + ' ' + IStr(T1) + ' !'
  Else If T1 > T0 Then S := PName(1) + ' gagne ' + IStr(T1) + ' ' + Chr(133) + ' ' + IStr(T0) + ' !'
  Else S := Chr(144) + 'galit' + Chr(130) + ' : ' + IStr(T0) + ' points chacun.';
  PadRumble(200, 200, 8);
  If Demo <> 0 Then
  Begin
    Msg := 'D' + Chr(130) + 'monstration : ' + S + ' Une autre partie suit...';
    DemoWait := DemoWaitGame;
    Redraw;
    Exit;
  End;
  If PadReady Or (TestMode <> 0) Then
  Begin
    Msg := S + '  A, Start ou F2 : nouvelle partie.';
    Redraw;
    Exit;
  End;
  Msg := S + '  F2 : nouvelle partie.';
  Redraw;
  If Ask(S + Chr(10) + Chr(10) + 'Une nouvelle partie ?', 'Yahtzee', MB_YESNO Or MB_QUERY) = MBID_YES Then
    NewGame;
End;

{ son de fin : l'ordinateur gagne contre vous, sinon la cadence }
Function EndSnd : LongInt;
Begin
  If (Mode = 1) And (Demo = 0) And (NPlay = 2) And (Total(1) > Total(0)) Then EndSnd := SN_LOSE
  Else EndSnd := SN_END;
End;

{ inscrit les des dans la case C du joueur }
Procedure Take(C : LongInt);
Var V, U0, A, B, E, Pl, K : LongInt;
Begin
  If (Over <> 0) Or (Rolls = 0) Or (Anim > 0) Or (C < 0) Or (C >= NCat) Then
  Begin
    Deny;
    Exit;
  End;
  If Not Free(Turn, C) Then
  Begin
    Deny;
    Exit;
  End;
  Pl := Turn;
  V := Score(C); U0 := Upper(Pl);
  B := -1;
  If (MaxSame = 5) And (Sc[Pl * NCat + 11] = 50) Then
  Begin
    YBonus[Pl] := YBonus[Pl] + 100;
    Msg := 'Prime Yahtzee (+100) ! ';
    B := SN_BONUS;
  End
  Else Msg := '';
  Sc[Pl * NCat + C] := V;
  Inc(NTakes);
  If (U0 < 63) And (Upper(Pl) >= 63) Then
  Begin
    B := SN_BONUS;
    Msg := Msg + 'Prime de 35 ! ';
  End;
  { son : points, prime, puis la fin de partie }
  If V = 0 Then A := SN_ZERO
  Else If (C >= 6) And (C <= 11) And (V >= 25) Then A := SN_BIG
  Else A := SN_SCORE;
  Msg := Msg + PName(Pl) + ' : ' + IStr(V) + ' en ' + CatName(C) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Msg;
  Inc(Turn);
  If Turn >= NPlay Then
  Begin
    Turn := 0;
    Inc(RoundNo);
  End;
  If RoundNo > 13 Then
  Begin
    Rolls := 0;
    For K := 0 To 4 Do Held[K] := 0;
    E := EndSnd;
    PlaySeq(A, B, E);
    GameOver;
    Exit;
  End;
  PlaySeq(A, B, -1);
  StartTurn;
End;

Procedure ToggleHold(K : LongInt);
Begin
  If (Over <> 0) Or (Rolls = 0) Or (Rolls >= 3) Or IsCpu(Turn) Or (Anim > 0) Then
  Begin
    Deny;
    Exit;
  End;
  Held[K] := 1 - Held[K];
  If Held[K] <> 0 Then PlaySnd(SN_HOLD) Else PlaySnd(SN_FREE);
  ShowDice;
End;

{ libere tous les des gardes (manette : B) }
Procedure FreeAll;
Var K, N : LongInt;
Begin
  If (Over <> 0) Or (Rolls = 0) Or (Rolls >= 3) Or IsCpu(Turn) Or (Anim > 0) Then
  Begin
    Deny;
    Exit;
  End;
  N := 0;
  For K := 0 To 4 Do
  Begin
    N := N + Held[K];
    Held[K] := 0;
  End;
  If N > 0 Then PlaySnd(SN_FREE);
  ShowDice;
End;

{ curseur de de (gauche, droite) et de case (haut, bas : cases libres) }
Procedure MoveDie(D : LongInt);
Begin
  CurOn := 1;
  DieSel := MaxL(0, MinL(4, DieSel + D));
  ShowDice;
End;

Procedure MoveCat(D : LongInt);
Var C : LongInt;
Begin
  CurOn := 1;
  C := NextFree(Turn, CatSel + D, D);
  If C >= 0 Then CatSel := C;
  Redraw;
End;

Function DiceText : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To 4 Do
    If Held[K] <> 0 Then S := S + ' ' + IStr(Dice[K]);
  DiceText := S;
End;

{ un tic (50 ms) : roulement des des, attente de la demonstration, coups
  de l'ordinateur (reflexion decoupee) }
Procedure CpuTick;
Var K, N : LongInt;
Begin
  If Anim > 0 Then
  Begin
    Dec(Anim);
    For K := 0 To 4 Do
      If (Held[K] = 0) And (Anim > 0) Then Face[K] := 1 + Rnd(6) Else Face[K] := Dice[K];
    If Anim = 0 Then
    Begin
      If MaxSame = 5 Then
      Begin
        { cinq des pareils : fanfare }
        PlaySnd(SN_YAHTZEE);
        PadRumble(220, 220, 8);
        Msg := 'YAHTZEE ! Cinq ' + IStr(Dice[0]) + '.';
        If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Msg;
      End;
      Redraw;
    End
    Else ShowDice;
    Exit;
  End;
  If Over <> 0 Then
  Begin
    If (Demo <> 0) And (DemoWait > 0) Then
    Begin
      Dec(DemoWait);
      If DemoWait = 0 Then NewGame;
    End;
    Exit;
  End;
  If (CpuStep = 0) Or Not IsCpu(Turn) Then Exit;
  If Wait > 0 Then
  Begin
    Dec(Wait);
    Exit;
  End;
  Case CpuStep Of
    1 :
      If Rolls = 0 Then
      Begin
        Roll;
        Wait := CpuW(WRoll);
      End
      Else If Rolls >= 3 Then Take(CpuCategory(Turn))
      Else
      Begin
        ThinkStart;
        CpuStep := 3;
      End;
    3 :
      If ThinkStep(Turn) Then
      Begin
        If ThinkBest = 31 Then Take(CpuCategory(Turn))
        Else
        Begin
          N := 0;
          For K := 0 To 4 Do
          Begin
            Held[K] := (ThinkBest Shr K) And 1;
            N := N + Held[K];
          End;
          If N > 0 Then
          Begin
            PlaySnd(SN_HOLD);
            Msg := PName(Turn) + ' garde' + DiceText + ' et relance.';
          End
          Else Msg := PName(Turn) + ' relance les cinq d' + Chr(130) + 's.';
          If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Msg;
          CpuStep := 2; Wait := CpuW(WHold);
          Redraw;
        End;
      End;
  Else
    Begin
      CpuStep := 1;
      Roll;
      Wait := CpuW(WRoll);
    End;
  End;
End;

{ ==================================================================== }
{ Reglages : YATHZEE.INI, a cote de YATHZEE.EXE (sinon C:\)             }
{ ==================================================================== }

{ Le fichier est lu et ecrit par DosOpen / DosRead / DosWrite : sur le
  CD-ROM (lecture seule) l'ecriture echoue sans bruit et la lecture d'un
  fichier absent rend une erreur franche (reglages par defaut). }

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
  IniPath := S + 'YATHZEE.INI';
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
  If TestMode <> 0 Then Exit;
  IniLen := 0;
  IniPut('[Yahtzee]');
  IniPut('Mode=' + IStr(Mode));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key : String; P, X, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 10), X, E);
  If E <> 0 Then Exit;
  If Key = 'MODE' Then Mode := MaxL(0, MinL(X, 2))
  Else If Key = 'SON' Then SoundOn := Ord(X <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(X <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(X <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(X - 1, 3));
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
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
End;

{ ==================================================================== }
{ Modes, demonstration                                                  }
{ ==================================================================== }

Procedure SetMode(M : LongInt);
Begin
  Mode := M;
  SetMarks;
  SaveIni;
  NewGame;
End;

{ Partie -> Demonstration : l'ordinateur joue seul }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; PadRepD := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie dans le mode choisi }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ ==================================================================== }
{ Manette : etat, choix                                                 }
{ ==================================================================== }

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

Function Hex4(X : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + Copy('0123456789ABCDEF', ((X Shr (K * 4)) And 15) + 1, 1);
  Hex4 := S;
End;

{ Manette -> Etat de la manette... }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue ' + Chr(133) +
         ' la souris et au clavier.');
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
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPrev := 0; PadRepD := 0; PadRepT := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquer un d' + Chr(130) + ' pour le garder (ou le lib' + Chr(130) + 'rer), le bouton Lancer, ' +
       'puis une case libre de votre colonne.' + Chr(10) + Chr(10));
  LAdd('Clavier : Espace ou Entr' + Chr(130) + 'e (lancer), 1 ' + Chr(133) + ' 5 (garder un d' + Chr(130) + '), ' +
       'fl' + Chr(138) + 'ches gauche et droite (curseur de d' + Chr(130) + '), haut et bas (curseur de case), ' +
       'G (garder le d' + Chr(130) + ' du curseur), I (inscrire), F2 (nouvelle partie), ');
  LAdd('D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche, gauche et droite ' +
       '(curseur de d' + Chr(130) + '), haut et bas (curseur de case) ; A (lancer, relancer), X (garder ou ' +
       'lib' + Chr(130) + 'rer le d' + Chr(130) + '), Y (inscrire dans la case), ');
  LAdd('B (lib' + Chr(130) + 'rer tous les d' + Chr(130) + 's), Start (nouvelle partie), Affichage (d' + Chr(130) +
       'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue seul ; une autre partie suit la fin. ' +
       'Un clic, une touche, la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Yahtzee - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  Case Id Of
    CM_NEW : NewGame;
    CM_ROLL : If Not IsCpu(Turn) Then Roll;
    CM_SOLO : SetMode(0);
    CM_VSCPU : SetMode(1);
    CM_TWO : SetMode(2);
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then Msg := 'Manette de jeu activ' + Chr(130) + 'e.'
        Else Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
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
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Treize tours. A chaque tour : jusqu''' + Chr(133) + ' trois lancers ' + 'des cinq d' + Chr(130) +
           's ; entre les lancers, cliquez les d' + Chr(130) + 's ' + Chr(133) +
           ' garder. Puis cliquez une case libre de votre colonne (les points ');
      LAdd('' + 'possibles sont en gris sur fond jaune).' + Chr(10) + 'Section sup' + Chr(130) + 'rieure : as ' +
           Chr(133) + ' six = somme des d' + Chr(130) +
           's de cette valeur ; prime de 35 si elle totalise 63 ou plus.' + Chr(10) + 'Brelan, carr' + Chr(130) +
           ' : somme des d' + Chr(130) + 's (3 ou 4 pareils). Full : ');
      LAdd('' + '25 (3 + 2). Petite suite (4 qui se suivent) : 30. Grande suite (5) : 40. ' +
           'Yahtzee (5 pareils) : 50, puis 100 de prime par Yahtzee de plus. Chance : somme ' + 'des d' +
           Chr(130) + 's.' + Chr(10) + Chr(10) + 'Clavier : Espace (lancer), 1 ' + Chr(133));
      LAdd('' + ' 5 (garder un d' + Chr(130) + '), F2 (nouvelle partie).' + Chr(10) +
           'Manette, sons et d' + Chr(130) + 'monstration : Aide, Commandes.');
      Dummy := LMsgBox('Yahtzee - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_KEYS : ShowKeys;
    CM_ABOUT : Dummy := Ask('Yahtzee pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'YATHZEE.PAS de 7iles (mode texte) : seul, contre l''ordinateur, ' + Chr(133) +
                            ' deux ou en d' + Chr(130) + 'monstration ; sons et manette de jeu.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) +
                            ' par OS2PC.', 'A propos de Yahtzee', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ deplace les curseurs selon Dir : 1 gauche, 2 droite, 4 haut, 8 bas }
Procedure PadMove(Dir : LongInt);
Begin
  If (Dir And 1) <> 0 Then MoveDie(-1)
  Else If (Dir And 2) <> 0 Then MoveDie(1);
  If (Dir And 4) <> 0 Then MoveCat(-1)
  Else If (Dir And 8) <> 0 Then MoveCat(1);
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> curseurs et commandes ; appele a chaque tic par
  PadPoll (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (LX < -PadStick) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (LX > PadStick) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (LY > PadStick) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (LY < -PadStick) Then Dir := Dir Or 8;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir <> 0) And (Dir <> PadRepD)) Then
    Begin
      StopDemo;
      PadRepD := Dir; PadRepT := PadRep1;
    End;
    Exit;
  End;
  { curseurs : tout de suite, puis repetition }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    PadMove(Dir);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      PadMove(Dir);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then NewGame
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If Over <> 0 Then NewGame
    Else If Not IsCpu(Turn) Then Roll;
  End
  Else If (Nw And GB_X) <> 0 Then
  Begin
    CurOn := 1;
    ToggleHold(DieSel);
  End
  Else If (Nw And GB_Y) <> 0 Then
  Begin
    If Not IsCpu(Turn) Then Take(CatSel) Else Deny;
  End
  Else If (Nw And GB_B) <> 0 Then FreeAll;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadRepD := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (50 ms) ; rien tant qu'une boite de message est
  ouverte }
Procedure Tick;
Begin
  If Modal <> 0 Then Exit;
  PadPoll;
  If Modal <> 0 Then Exit;
  CpuTick;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y, K, R, C : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  { des }
  If (Y >= DY0 - 4) And (Y < DY0 + DSz + 4) Then
    For K := 0 To 4 Do
      If (X >= DX0 + K * DStep) And (X < DX0 + K * DStep + DSz) Then
      Begin
        DieSel := K;
        ToggleHold(K);
        Exit;
      End;
  { feuille : colonne du joueur qui joue }
  If (X >= SX + LabW + Turn * ColW) And (X < SX + LabW + (Turn + 1) * ColW) And (Y >= SY) And Not IsCpu(Turn) Then
  Begin
    R := (Y - SY) Div RowH;
    For C := 0 To NCat - 1 Do
      If CatRow(C) = R Then
      Begin
        CatSel := C;
        Take(C);
        Exit;
      End;
  End;
  If (X >= PnX + 8) And (X < PnX + PW - 8) Then
  Begin
    If (Y >= SY + 194) And (Y < SY + 226) And Not IsCpu(Turn) Then Roll
    Else If (Y >= SY + 330) And (Y < SY + 360) Then NewGame;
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
  { une touche arrete la demonstration (Alt reste aux menus) }
  If Demo <> 0 Then
  Begin
    If (Fl And KC_ALT) <> 0 Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_LEFT Then Begin MoveDie(-1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveDie(1); Exit; End;
    If Vk = VK_UP Then Begin MoveCat(-1); Exit; End;
    If Vk = VK_DOWN Then Begin MoveCat(1); Exit; End;
    If (Vk = VK_SPACE) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then
    Begin
      If Over <> 0 Then NewGame
      Else If Not IsCpu(Turn) Then Roll;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Ch >= 49) And (Ch <= 53) Then
  Begin
    DieSel := Ch - 49;
    ToggleHold(Ch - 49);
  End
  Else If Ch = 32 Then
  Begin
    If Not IsCpu(Turn) Then Roll;
  End
  Else If (Ch = Ord('g')) Or (Ch = Ord('G')) Then
  Begin
    CurOn := 1;
    ToggleHold(DieSel);
  End
  Else If (Ch = Ord('i')) Or (Ch = Ord('I')) Then
  Begin
    CurOn := 1;
    If Not IsCpu(Turn) Then Take(CatSel) Else Deny;
  End
  Else If (Ch = Ord('d')) Or (Ch = Ord('D')) Then StartDemo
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
    WM_TIMER : If Lo16(Mp1) = 1 Then Tick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : sans fenetre, resultat sur COM1                      }
{ ==================================================================== }

Var
  TOk, TBad, TN : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  ComLog('  erreur : ' + S);
End;

Procedure Verdict(S : String);
Begin
  Inc(TN);
  If TBad = 0 Then
  Begin
    Inc(TOk);
    ComLog('TEST' + IStr(TN) + ' OK ' + S);
  End
  Else ComLog('TEST' + IStr(TN) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

{ amplitude la plus forte du son N (ecart a 128) }
Function SndPeak(N : LongInt) : LongInt;
Var K, Pk, X : LongInt;
Begin
  Pk := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    X := Abs(SndBuf[SndOfs[N] + K] - 128);
    If X > Pk Then Pk := X;
  End;
  SndPeak := Pk;
End;

{ nombre de chocs d'un son (montees au-dessus de 30 apres 20 ms calmes) }
Function SndHits(N : LongInt) : LongInt;
Var K, H, Calm : LongInt;
Begin
  H := 0; Calm := 1000;
  For K := 0 To SndLen[N] - 1 Do
    If Abs(SndBuf[SndOfs[N] + K] - 128) > 30 Then
    Begin
      If Calm > SndRate * 8 Div 1000 Then Inc(H);
      Calm := 0;
    End
    Else Inc(Calm);
  SndHits := H;
End;

{ energie moyenne du tampon assemble entre A et B (echantillons) }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base : LongInt;
Begin
  S := 0; Base := MixCur * MixMax;
  If B > LastSndLen Then B := LastSndLen;
  For K := A To B - 1 Do S := S + Abs(MixOut[Base + K] - 128);
  If B > A Then MixEnergy := S Div (B - A) Else MixEnergy := 0;
End;

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

{ appui puis repos }
Procedure PadPress(B : LongInt);
Begin
  Pad(B, -1, 0, 0); Pad(0, -1, 0, 0);
End;

{ un tic de minuterie sans fenetre }
Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Procedure SetDice(A, B, C, D, E : LongInt);
Begin
  Dice[0] := A; Dice[1] := B; Dice[2] := C; Dice[3] := D; Dice[4] := E;
End;

Function HeldMask : LongInt;
Var K, M : LongInt;
Begin
  M := 0;
  For K := 0 To 4 Do If Held[K] <> 0 Then M := M Or (1 Shl K);
  HeldMask := M;
End;

{ partie de demonstration complete ; rend le nombre de tics }
Function DemoGame(Var Rl, Gap, Tk : LongInt) : LongInt;
Var T, R0, Last : LongInt;
Begin
  Demo := 0; StartDemo;
  T := 0; Rl := 0; Gap := -1; Last := 0; Tk := 0;
  While (Over = 0) And (T < 20000) Do
  Begin
    R0 := NRolls;
    Tick; Inc(T);
    If NRolls <> R0 Then
    Begin
      If (Rl > 0) And ((Gap < 0) Or (T - Last < Gap)) Then Gap := T - Last;
      Last := T;
      Inc(Rl);
    End;
    If ThinkTicks > Tk Then Tk := ThinkTicks;
  End;
  DemoGame := T;
End;

Procedure RunTests;
Var K, L, E, T, Rl, Gap, Tk, S0, Sum, Mx, Mn, Ny, R0, C0, Fill : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('YATHZEE /TEST : Yahtzee (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; roulement selon le nombre de des }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; chocs du roulement (1 a 5 des) : ' + IStr(SndHits(SN_ROLL)) + ' ' +
         IStr(SndHits(SN_ROLL + 1)) + ' ' + IStr(SndHits(SN_ROLL + 2)) + ' ' + IStr(SndHits(SN_ROLL + 3)) + ' ' +
         IStr(SndHits(SN_ROLL + 4)) + ' ; cretes yahtzee ' + IStr(SndPeak(SN_YAHTZEE)) + ', fin ' +
         IStr(SndPeak(SN_END)));
  For K := 1 To 4 Do
    If SndHits(SN_ROLL + K) <= SndHits(SN_ROLL + K - 1) Then Bad('roulement de ' + IStr(K + 1) + ' des pas plus riche');
  If SndHits(SN_ROLL) < 6 Then Bad('roulement d''un de : ' + IStr(SndHits(SN_ROLL)) + ' chocs seulement');
  If SndLen[SN_ROLL] * 1000 Div SndRate > AnimTics * TickMs + 50 Then Bad('roulement plus long que l''animation');
  L := ComposeSeq(SN_BIG, SN_BONUS, SN_END);
  If L < SndLen[SN_BIG] + SndLen[SN_BONUS] + SndLen[SN_END] Then Bad('assemblage trop court');
  For K := 0 To 2 Do
  Begin
    E := MixEnergy(MixAt[K], MixAt[K] + SndRate * 80 Div 1000);
    If E < 4 Then Bad('morceau ' + IStr(K) + ' de l''assemblage muet (' + IStr(E) + ')');
  End;
  ComLog('  inscription + prime + fin : ' + IStr(L) + ' echantillons (' + IStr(L * 1000 Div SndRate) + ' ms)');
  Verdict('sons (' + IStr(NSnd) + ' sons, roulement de 1 a 5 des, assemblage points-prime-fin)');

  { TEST2 : points et choix de l'ordinateur }
  Mode := 0; Seed := 4242; PadOk := 0; PadUse := 0; PadConn := 0;
  NewGame;
  SetDice(3, 3, 3, 5, 5);
  If (Score(8) <> 25) Or (Score(6) <> 19) Or (Score(12) <> 19) Or (Score(2) <> 9) Or (Score(7) <> 0) Then
    Bad('points du full 3 3 3 5 5');
  SetDice(1, 2, 3, 4, 6);
  If (Score(9) <> 30) Or (Score(10) <> 0) Then Bad('petite suite');
  SetDice(6, 2, 4, 3, 5);
  If (Score(10) <> 40) Or (Score(9) <> 30) Then Bad('grande suite');
  SetDice(4, 4, 4, 4, 4);
  If (Score(11) <> 50) Or (Score(7) <> 20) Or (Score(3) <> 20) Then Bad('Yahtzee');
  { ordinateur : garder les trois 6 ; garder 1 2 3 4 ; s'arreter sur un Yahtzee }
  SetDice(6, 1, 6, 2, 6);
  If CpuHoldNow(0) <> 21 Then Bad('6 1 6 2 6 : garde ' + IStr(ThinkBest) + ' au lieu de 21');
  SetDice(1, 2, 3, 4, 6);
  If CpuHoldNow(0) <> 15 Then Bad('1 2 3 4 6 : garde ' + IStr(ThinkBest) + ' au lieu de 15');
  SetDice(5, 5, 5, 5, 5);
  If CpuHoldNow(0) <> 31 Then Bad('Yahtzee : relance (' + IStr(ThinkBest) + ')');
  SetDice(5, 5, 5, 5, 5);
  If CpuCategory(0) <> 11 Then Bad('Yahtzee : case ' + IStr(CpuCategory(0)));
  SetDice(2, 3, 4, 5, 1);
  If CpuCategory(0) <> 10 Then Bad('grande suite : case ' + IStr(CpuCategory(0)));
  { reflexion decoupee : 7776 tirages au plus par tic au dela du budget }
  ThinkMaxWork := 0; ThinkWork := 0;
  SetDice(1, 3, 5, 2, 6);
  Dummy := CpuHoldNow(0);
  ComLog('  reflexion 1 3 5 2 6 : ' + IStr(ThinkWork) + ' tirages en ' + IStr(ThinkTicks) + ' tics, au plus ' +
         IStr(ThinkMaxWork) + ' par tic');
  If (ThinkTicks < 2) Or (ThinkMaxWork > ThinkBudget + 7776) Then Bad('reflexion mal decoupee');
  Verdict('points (full, suites, Yahtzee) et choix de l''ordinateur');

  { TEST3 : clavier et souris (seul, puis contre l'ordinateur) }
  Mode := 0; NewGame; S0 := DenyN;
  Dummy := Ord(KeyChar(KC_CHAR, Ord('1')));
  If (Held[0] <> 0) Or (DenyN <> S0 + 1) Then Bad('garder avant le premier lancer');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Rolls <> 1) Or (Anim <> AnimTics) Or (LastSnd <> SN_ROLL + 4) Then Bad('Espace : lancer (son ' + IStr(LastSnd) + ')');
  Ticks(AnimTics);
  If Anim <> 0 Then Bad('roulement non fini');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('2')));
  Dummy := Ord(KeyChar(KC_CHAR, Ord('4')));
  If (HeldMask <> 10) Or (LastSnd <> SN_HOLD) Then Bad('2 et 4 : des gardes ' + IStr(HeldMask));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  Dummy := Ord(KeyChar(KC_CHAR, Ord('g')));
  If (DieSel <> 4) Or (Held[4] <> 1) Then Bad('fleche droite et G : de ' + IStr(DieSel));
  Dummy := Ord(KeyChar(KC_CHAR, Ord('g')));
  If (Held[4] <> 0) Or (LastSnd <> SN_FREE) Then Bad('G : liberer');
  R0 := Dice[1];
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  Ticks(AnimTics);
  If (Rolls <> 2) Or (Dice[1] <> R0) Then Bad('relance : de garde change');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_DOWN Shl 16));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_DOWN Shl 16));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_UP Shl 16));
  If CatSel <> 1 Then Bad('fleches haut et bas : case ' + IStr(CatSel));
  E := Score(1);
  Dummy := Ord(KeyChar(KC_CHAR, Ord('i')));
  If (Sc[1] <> E) Or (RoundNo <> 2) Or (Rolls <> 0) Then Bad('I : inscrire dans Deux');
  If E = 0 Then C0 := SN_ZERO Else C0 := SN_SCORE;
  If LastSnd <> C0 Then Bad('son de l''inscription ' + IStr(LastSnd));
  { la case Deux est prise : le curseur passe a la suivante libre }
  If CatSel <> 2 Then Bad('curseur apres inscription : ' + IStr(CatSel));
  S0 := DenyN;
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16)); Ticks(AnimTics);
  CatSel := 1; Take(1);
  If DenyN <> S0 + 1 Then Bad('case prise acceptee');
  { contre l'ordinateur : il joue son tour seul, puis c'est a vous }
  Mode := 1; NewGame;
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16)); Ticks(AnimTics);
  Take(12);
  If (Turn <> 1) Or Not IsCpu(Turn) Then Bad('tour de l''ordinateur');
  T := 0;
  While (Turn = 1) And (T < 2000) Do
  Begin
    Tick; Inc(T);
  End;
  Fill := 0;
  For K := 0 To NCat - 1 Do If Sc[NCat + K] >= 0 Then Inc(Fill);
  If (Turn <> 0) Or (Fill <> 1) Then Bad('l''ordinateur n''a pas joue son tour');
  ComLog('  tour de l''ordinateur : ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) + ' s)');
  Verdict('clavier (lancer, garder, curseurs, inscrire, refus) et tour de l''ordinateur');

  { TEST4 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  Mode := 0; NewGame;
  If Not CursorShown Then Bad('curseurs caches avec la manette');
  PadPress(GB_A);
  If Rolls <> 1 Then Bad('A : lancer');
  Ticks(AnimTics);
  Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 1 Then Bad('croix droite : de ' + IStr(DieSel));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 1 Then Bad('repetition trop tot');
  Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 2 Then Bad('premiere repetition (300 ms)');
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 3 Then Bad('repetition (150 ms)');
  For K := 1 To 20 Do Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 4 Then Bad('curseur hors des des');
  Pad(0, -1, 0, 0);
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If DieSel <> 3 Then Bad('chapeau gauche');
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If DieSel <> 2 Then Bad('stick gauche');
  Pad(0, -1, 5000, 5000); Pad(0, -1, 0, 0);
  If DieSel <> 2 Then Bad('zone morte du stick');
  PadPress(GB_X);
  If Held[2] <> 1 Then Bad('X : garder');
  PadPress(GB_X);
  If Held[2] <> 0 Then Bad('X : liberer');
  PadPress(GB_X); Pad(0, 6, 0, 0); Pad(0, -1, 0, 0); PadPress(GB_X);
  If HeldMask <> 6 Then Bad('X sur deux des : ' + IStr(HeldMask));
  PadPress(GB_B);
  If HeldMask <> 0 Then Bad('B : liberer tout');
  PadPress(GB_X);
  R0 := Dice[1];
  PadPress(GB_A); Ticks(AnimTics);
  If (Rolls <> 2) Or (Dice[1] <> R0) Then Bad('A : relancer');
  Pad(GB_DOWN, -1, 0, 0); Pad(0, -1, 0, 0); Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If CatSel <> 2 Then Bad('bas, stick bas : case ' + IStr(CatSel));
  Pad(0, 0, 0, 0); Pad(0, -1, 0, 0);
  If CatSel <> 1 Then Bad('chapeau haut : case ' + IStr(CatSel));
  E := Score(1);
  PadPress(GB_Y);
  If (Sc[1] <> E) Or (RoundNo <> 2) Then Bad('Y : inscrire');
  Pad(GB_UP, -1, 0, 0); Pad(0, -1, 0, 0);
  If CatSel <> 0 Then Bad('haut apres inscription : case ' + IStr(CatSel));
  Pad(GB_DOWN, -1, 0, 0); Pad(0, -1, 0, 0);
  If CatSel <> 2 Then Bad('bas saute la case prise : case ' + IStr(CatSel));
  S0 := DenyN;
  PadPress(GB_Y);
  If DenyN <> S0 + 1 Then Bad('Y avant de lancer accepte');
  PadPress(GB_MENU);
  If (RoundNo <> 1) Or (Sc[1] <> -1) Then Bad('Start : nouvelle partie');
  Over := 1;
  PadPress(GB_A);
  If Over <> 0 Then Bad('A en fin de partie');
  PadPress(GB_VIEW);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  PadPress(GB_A);
  If (Demo <> 0) Or (Rolls <> 0) Then Bad('A n''a pas arrete la demonstration (ou a lance)');
  PadPress(GB_VIEW);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (curseurs, repetition, A, X, Y, B, Start, Affichage)');

  { TEST5 : demonstration (minuterie simulee, 10 parties) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  Sum := 0; Mx := 0; Mn := 10000; Ny := 0; Tk := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  For K := 1 To 10 Do
  Begin
    Seed := 500 + K * 31;
    T := DemoGame(Rl, Gap, E);
    If E > Tk Then Tk := E;
    Fill := 0;
    For L := 0 To NCat - 1 Do If Sc[L] >= 0 Then Inc(Fill);
    If (Over = 0) Or (Fill <> NCat) Then Bad('partie ' + IStr(K) + ' non finie (' + IStr(Fill) + ' cases)');
    If Rl < 13 Then Bad('partie ' + IStr(K) + ' : ' + IStr(Rl) + ' lancers');
    If Gap < AnimTics + CpuW(WRoll) Then Bad('lancers trop rapproches : ' + IStr(Gap) + ' tics');
    If Sc[11] = 50 Then Inc(Ny);
    E := Total(0);
    Sum := Sum + E;
    If E > Mx Then Mx := E;
    If E < Mn Then Mn := E;
    If K <= 3 Then ComLog('  partie ' + IStr(K) + ' : ' + IStr(E) + ' points, ' + IStr(Rl) + ' lancers, ' + IStr(T) +
                          ' tics (' + IStr(T * TickMs Div 1000) + ' s), plus court ecart ' + IStr(Gap) + ' tics');
    If DemoWait <> DemoWaitGame Then Bad('attente avant la partie suivante');
  End;
  ComLog('  10 parties : moyenne ' + IStr(Sum Div 10) + ', de ' + IStr(Mn) + ' a ' + IStr(Mx) + ', ' + IStr(Ny) +
         ' Yahtzee ; reflexion la plus longue ' + IStr(Tk) + ' tics');
  ComLog('  sons joues : ' + IStr(SndCnt[0] + SndCnt[1] + SndCnt[2] + SndCnt[3] + SndCnt[4]) + ' lancers, ' +
         IStr(SndCnt[SN_HOLD]) + ' des gardes, ' + IStr(SndCnt[SN_SCORE] + SndCnt[SN_ZERO] + SndCnt[SN_BIG]) +
         ' inscriptions, ' + IStr(SndCnt[SN_YAHTZEE]) + ' fanfares, ' + IStr(SndCnt[SN_END]) + ' fins');
  If Sum Div 10 < 170 Then Bad('moyenne trop faible');
  If SndCnt[SN_SCORE] + SndCnt[SN_ZERO] + SndCnt[SN_BIG] <> 130 Then Bad('inscriptions sans son');
  If SndCnt[SN_END] <> 10 Then Bad('fins sans son');
  If Tk > 12 Then Bad('reflexion trop longue : ' + IStr(Tk) + ' tics');
  Ticks(DemoWaitGame);
  If (Over <> 0) Or (RoundNo <> 1) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
  Ticks(CpuW(WTurn) + 1);
  If Rolls <> 1 Then Bad('premier lancer de la partie suivante');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (Rolls <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_NEW);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('d')));
  If Demo <> 1 Then Bad('D : demonstration');
  StopDemo;
  Verdict('demonstration (10 parties completes, rythme, sons, reprise, arret)');

  { TEST6 : sons de fin, prime de 35, reglages }
  Mode := 1; NewGame;
  For K := 0 To 2 * NCat - 1 Do Sc[K] := 0;
  Sc[12] := -1; Sc[NCat + 12] := -1;
  Sc[NCat + 0] := 50;
  Rolls := 1; SetDice(1, 1, 1, 1, 2); RoundNo := 13; Turn := 0;
  Take(12);
  If Turn <> 1 Then Bad('tour de l''ordinateur au dernier tour');
  Rolls := 1; SetDice(1, 1, 1, 1, 2);
  Take(12);
  If (Over <> 1) Or (EndSnd <> SN_LOSE) Then Bad('son de defaite');
  Mode := 0; NewGame;
  For K := 0 To NCat - 1 Do Sc[K] := 0;
  Sc[5] := -1; Sc[4] := 25; Sc[3] := 20;
  Rolls := 1; SetDice(6, 6, 6, 6, 1); RoundNo := 13;
  Take(5);
  If (Bonus(0) <> 35) Or (Over <> 1) Or (EndSnd <> SN_END) Then Bad('prime de 35 et fin');
  If (MixAt[1] < 0) Or (MixAt[2] < 0) Then Bad('prime ou fin absente du son');
  If HeldMask <> 0 Then Bad('des encore gardes apres la fin');
  IniLine('Mode=2'); IniLine('Son=0'); IniLine('Manette=0'); IniLine('NumManette=2');
  If (Mode <> 2) Or (SoundOn <> 0) Or (PadUse <> 0) Or (PadIdx <> 1) Then Bad('lecture des reglages');
  IniLine('Mode=7'); IniLine('Son=x');
  If (Mode <> 2) Or (SoundOn <> 0) Then Bad('reglage hors bornes ou invalide');
  Verdict('fin de partie, prime de 35 et reglages (YATHZEE.INI)');

  ComLog('YATHZEE /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(X : LongInt);
Begin
  MenuT[MenuLen] := X And 255;
  Inc(MenuLen);
End;

Procedure MW(X : LongInt);
Begin
  MB(X And 255); MB((X Shr 8) And 255);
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

Var
  Fl, H0, H1, H2, H3, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; Mode := 1; Best := 0; Over := 1; Anim := 0; Rolls := 0; NPlay := 2; Turn := 0;
  Demo := 0; DemoWait := 0; Modal := 0; TestMode := 0; DenyN := 0; DieSel := 0; CatSel := 0; CurOn := 0;
  NRolls := 0; NTakes := 0; CpuStep := 0; Wait := 0;
  Frame := 0; Client := 0; SoundOn := 1; MdmFn := 0; MixCur := 0; LastSndLen := 0; LastSndPeak := 0; LastSnd := -1;
  ThinkMaxWork := 0; ThinkWork := 0; ThinkTicks := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  For K := 0 To 2 * NCat - 1 Do Sc[K] := -1;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode = 0 Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then Demo := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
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
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('YATHZEE'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('YATHZEE'), Z2('Yahtzee'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_ROLL, '~Lancer les d' + Chr(130) + 's' + Chr(9) + 'Espace');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOLO, '~Seul');
  MItem(MIS_TEXT, 0, CM_VSCPU, '~Contre l''ordinateur');
  MItem(MIS_TEXT, 0, CM_TWO, '~Deux joueurs');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, 'S~ons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 11);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H3 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H3, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Yahtzee');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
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
  SetTitle;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TickMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
