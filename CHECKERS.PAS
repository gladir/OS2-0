{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CHECKERS - jeu de Dames (dames anglaises, checkers) pour
                le Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
                Nom visible : Dames (autrefois Checkers) ; le fichier
                reste CHECKERS.EXE et l'identifiant en ligne CHECKERS.
}

Program CHECKERS;

{$R-,S-,I-}

{ Compilation : OS2PC CHECKERS.PAS   (produit CHECKERS.EXE)

  Portage vers OS/2-0 du prototype CHECKERS.PAS du depot 7iles (Turbo
  Pascal et BGI, deux curseurs au clavier, historique des coups) : fenetre
  de Presentation Manager avec menus, souris, panneau des pions et des
  coups, barre d'etat et apparence d'OS/2.

  Regles des dames anglaises (checkers), sur les cases foncees d'un damier
  de 8 x 8 : un pion avance d'une case en diagonale ; il prend en sautant
  par-dessus un pion adverse voisin (vers l'avant seulement), et continue
  tant qu'il peut prendre (rafle). La prise est obligatoire. Un pion qui
  atteint la derniere rangee devient une dame (couronne), qui avance et
  prend dans les quatre directions, d'une case a la fois. On perd quand on
  n'a plus de pion ou plus de coup ; 40 coups de chaque cote sans prise ni
  pion avance : partie nulle. Le prototype ne connaissait ni la prise
  obligatoire ni les rafles, et les dames ne prenaient pas.

  Vous jouez les blancs (en bas) contre l'ordinateur (rouges), qui
  cherche ses coups par alpha-beta (Facile, Moyen, Difficile), ou a deux
  joueurs. Comme dans le prototype, on choisit qui commence (menu Partie).
  Souris : cliquer un de ses pions puis une case marquee d'un point ; une
  rafle se joue d'un clic sur sa case d'arrivee. Clavier : fleches, Entree
  ou Espace (choisir puis jouer ; un pion choisi, le curseur saute a sa
  premiere case d'arrivee), Tab (pion jouable ou case d'arrivee
  suivante), Echap, Ctrl+Z (annuler), D (demonstration), F2 (nouvelle
  partie), F1 (regles). Coups notes comme le prototype (colonne A a H,
  rangee 1 a 8 depuis le haut ; x pour une prise).
  Parametres : /SEED:n ; /AUTO (demarre en mode Demonstration :
  l'ordinateur joue les deux couleurs) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 194). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle (ou sans carte son), le jeu reste muet et rien
  n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : ondes triangulaires et bruit additionnes
  dans un accumulateur (AccTone), ramenes sur 8 bits (AccBake).
  Deplacement : le pion glisse et se pose ("toc" de bois) ; prise : un
  petit saut qui monte, puis un claquement sec ; prise multiple (rafle) :
  un saut et un claquement par pion pris, toutes les 150 ms, de plus en
  plus aigus ; promotion en dame : carillon de quatre notes qui montent ;
  coup refuse : deux notes douces et graves (au lieu du bip) ; victoire :
  petite fanfare (re re fa diese la) ; defaite : quatre notes qui
  descendent ; nulle : trois notes qui hesitent. Un coup est assemble
  dans un tampon (ComposeMove : deplacement ou prises, promotion, puis
  l'air de fin de partie qui en decoule) ; comme MDM lit le son la ou il
  est, deux tampons servent a tour de role. Partie -> Sons coupe ou
  remet les sons.

  Manette de jeu (demande 194, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage si elle est la (fonctions cherchees par nom :
  GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu Manette est
  grise (sauf "Etat de la manette..."). GpPoll est appele a chaque tic de
  la minuterie (50 ms) et PadApply traduit l'etat lu : croix, chapeau ou
  stick gauche deplacent le curseur de case (cadre bleu, diagonales
  comprises ; repetition apres 300 ms, puis toutes les 150 ms) ; A choisit
  le pion sous le curseur (le curseur saute a sa premiere case
  d'arrivee) ou le joue sur la case du curseur ; X va au pion jouable (ou
  a la case d'arrivee) suivant ; B annule le choix ; Y annule le coup ;
  Start (Menu) commence une nouvelle partie ; Affichage (View) lance la
  demonstration. Avec la manette, la fin de partie ne passe pas par une
  boite de message : le resultat est dans la barre d'etat et A ou Start
  commence une autre partie. Courte vibration pour un coup refuse ou une
  de vos pieces prise par l'ordinateur, plus longue pour une partie
  perdue (option Vibrations).

  Demonstration (demande 194, Partie -> Demonstration, ou D) :
  l'ordinateur joue les deux couleurs avec le niveau choisi, un coup
  environ toutes les 0,8 s (16 tics de 50 ms de la minuterie : PM n'est
  jamais bloque entre deux coups), avec les sons ; une partie finie, la
  suivante commence 4 s plus tard. Un clic, une touche, un bouton (ou la
  croix) de la manette, ou une commande du menu Partie arrete la
  demonstration : une nouvelle partie commence dans le mode choisi. Le
  titre de la fenetre devient "Dames - Demonstration" et le panneau le
  rappelle.

  Reglages : CHECKERS.INI, a cote de CHECKERS.EXE (mode, niveau, qui
  commence, sons, manette), lu au demarrage et ecrit a chaque
  changement ; sur le CD-ROM (lecture seule), l'ecriture echoue sans
  bruit.

  Jeu en ligne (Partie -> Jouer en ligne...) : a deux, par le Serveur de
  jeux d'OS2-Zero (GAMESRV.EXE, protocole GNP/1 sur TCP 7700, jeu
  CHECKERS). GAMENET.DLL n'est chargee qu'a ce moment (DosLoadModule,
  fonctions cherchees par nom, appelees par NetCall) ; sa boite "Jouer en
  ligne" demande le serveur, le joueur et le mot de passe (ou un fichier
  de clef .GSK, ou rien pour un invite) et rend la main quand
  l'adversaire est la. La place 0 du salon a les blancs (en bas) et
  commence ; la place 1 a les rouges. Paquets (relayes tels quels) :
    'M' n L c1 .. cL   coup numero n (modulo 256) : chemin de L cases
                       (0 a 63 ; depart, puis chaque arrivee d'une rafle)
    'O'                abandon
  Le coup recu est verifie : numero attendu, tour de l'adversaire, et le
  chemin doit etre un des coups permis (Gen : prise obligatoire, rafle
  complete) ; un paquet incoherent arrete la partie. La reception
  (GnNext, 16 trames au plus par tic d'une minuterie de 100 ms) ne bloque
  jamais. Pendant le tour de l'adversaire, on ne peut pas jouer ; pas
  d'annulation en ligne ; Nouvelle partie demande d'abandonner (la partie
  est perdue). Fin : chacun envoie son resultat au serveur (GnResult :
  gagne, perdu ou nul) ; un adversaire qui quitte perd par forfait ; une
  connexion perdue arrete la partie. }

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
  VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_UNDO = 102; CM_CPUFIRST = 103; CM_QUIT = 104;
  CM_VSCPU = 111; CM_TWO = 112;
  CM_EASY = 121; CM_MEDIUM = 122; CM_HARD = 123;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  CM_ONLINE = 105; CM_DEMO = 106; CM_SOUND = 107;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; l'ordinateur joue apres 12 tics (0,6 s), 16 en demonstration (0,8 s) }
  TickMs = 50; CpuWait = 12; DemoWaitMove = 16; DemoWaitGame = 80;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025;
  SN_MOVE = 0; SN_CAP = 1; SN_KING = 5; SN_DENY = 6; SN_WIN = 7; SN_LOSE = 8; SN_DRAW = 9; NSnd = 10;
  AccMax = 16000; MixMax = 40000;
  NET_DATA = $A0; NET_PEERLEFT = $93;
  { pieces : pions et dames blancs (vous), rouges (l'ordinateur) }
  SW = 1; SR = 2;
  WMan = 1; WKing = 2; RMan = 3; RKing = 4; Gone = 9;
  { disposition (zone client, Y vers le bas) }
  Cell = 46; GX = 14; GY = 12; Rad = 17;
  PnX = 404; PW = 196;
  CWant = 612; CHWant = 412;
  { recherche }
  MaxPly = 12; MaxM = 40; MaxP = 10;
  MaxHist = 200;
  Inf = 1000000;

Type
  TBd = Array[0..63] Of LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Bd : TBd;
  Turn, Mode, Level, CpuFirst, Sel, SelC, LastF, LastT, Over, Thinking, Seed, Demo, NoProg, NMoves : LongInt;
  DemoWait, DemoGames, SndPend, PendCap, PendKing : LongInt;
  { coups generes, par profondeur }
  GN : Array[0..MaxPly] Of LongInt;
  GLen : Array[0..(MaxPly + 1) * MaxM - 1] Of LongInt;
  GPath, GCap : Array[0..(MaxPly + 1) * MaxM * MaxP - 1] Of LongInt;
  TPath, TCap : Array[0..MaxP] Of LongInt;
  { historique (annuler) et liste des coups }
  Hist : Array[0..MaxHist - 1] Of TBd;
  HTurn, HNoProg, HLastF, HLastT : Array[0..MaxHist - 1] Of LongInt;
  NHist : LongInt;
  MoveTxt : Array[0..MaxHist - 1] Of String[24];
  Msg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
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
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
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

Var
  TestMode, SoundOn, DenyN : LongInt;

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

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), joues par MDM         }
{ ==================================================================== }

Var
  SndBuf : Array[0..69999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, MdmFn, MixCur, NoiseR, LastSnd, SndCount, LastSndLen, LastSndPeak, LastCaps, LastKing : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  Mix : Array[0..MixMax - 1] Of LongInt; { assemblage d'un coup }
  MixOut : Array[0..2 * MixMax - 1] Of Byte;  { deux tampons joues a tour de role }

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
Var K : LongInt;
Begin
  NSndBuf := 0; NoiseR := 1357;
  { deplacement : le pion glisse, puis se pose ("toc" de bois) }
  AccClear(120);
  AccTone(0, 40, 0, 0, 16, 2);
  AccTone(32, 80, 620, 470, 95, 0);
  AccTone(32, 25, 1500, 1300, 30, 0);
  AccBake(SN_MOVE);
  { prise : petit saut qui monte, puis claquement sec ; quatre hauteurs
    pour les prises d'une rafle }
  For K := 0 To 3 Do
  Begin
    AccClear(170);
    AccTone(0, 45, 500 + K * 90, 900 + K * 120, 45, 0);
    AccTone(50, 14, 0, 0, 85, 2);
    AccTone(50, 110, 330 + K * 45, 220 + K * 35, 105, 0);
    AccBake(SN_CAP + K);
  End;
  { promotion en dame : carillon de quatre notes qui montent (do mi sol do) }
  AccClear(700);
  AccTone(0, 95, 1047, 1047, 50, 1);
  AccTone(95, 95, 1319, 1319, 50, 1);
  AccTone(190, 95, 1568, 1568, 50, 1);
  AccTone(285, 400, 2093, 2093, 45, 1);
  AccTone(285, 400, 1047, 1047, 22, 1);
  AccBake(SN_KING);
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 220, 220, 55, 1);
  AccTone(125, 140, 185, 185, 55, 1);
  AccBake(SN_DENY);
  { victoire : petite fanfare (re re fa diese la) et accord }
  AccClear(1250);
  AccTone(0, 110, 587, 587, 65, 1);
  AccTone(130, 110, 587, 587, 65, 1);
  AccTone(260, 150, 740, 740, 65, 1);
  AccTone(420, 800, 880, 880, 60, 1);
  AccTone(420, 800, 587, 587, 28, 1);
  AccTone(420, 800, 740, 740, 25, 1);
  AccBake(SN_WIN);
  { defaite : quatre notes qui descendent (sol, fa diese, fa, do) }
  AccClear(1350);
  AccTone(0, 230, 392, 392, 70, 1);
  AccTone(240, 230, 370, 370, 70, 1);
  AccTone(480, 230, 349, 349, 70, 1);
  AccTone(720, 620, 262, 262, 75, 1);
  AccBake(SN_LOSE);
  { nulle : trois notes qui hesitent (do si do), un sol en dessous }
  AccClear(950);
  AccTone(0, 200, 523, 523, 60, 1);
  AccTone(210, 200, 494, 494, 60, 1);
  AccTone(420, 500, 523, 523, 60, 1);
  AccTone(420, 500, 392, 392, 35, 1);
  AccBake(SN_DRAW);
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

{ joue le son N (compte pour les essais : LastSnd, SndCount) }
Procedure PlaySnd(N : LongInt);
Begin
  If SoundOn = 0 Then Exit;
  LastSnd := N; Inc(SndCount);
  If (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ajoute le son N au tampon d'assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ un coup : deplacement, ou NCap prises (une toutes les 150 ms, de plus
  en plus aigues), la promotion en dame (King), puis le son After (fin de
  partie ; -1 : aucun). Rend la longueur et laisse le resultat dans le
  tampon MixCur }
Function ComposeMove(NCap, King, After : LongInt) : LongInt;
Var K, G, E, A, Kt, Tot, V, Base, Pk : LongInt;
Begin
  G := SndRate * 150 Div 1000;
  If NCap <= 0 Then E := SndLen[SN_MOVE]
  Else E := (NCap - 1) * G + SndLen[SN_CAP + MinL(NCap - 1, 3)];
  Kt := 0;
  If King <> 0 Then
  Begin
    Kt := E + SndRate * 30 Div 1000;
    E := Kt + SndLen[SN_KING];
  End;
  A := 0; Tot := E;
  If After >= 0 Then
  Begin
    A := E + SndRate * 60 Div 1000;
    Tot := A + SndLen[After];
  End;
  If Tot > MixMax Then Tot := MixMax;
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  If NCap <= 0 Then AddSnd(SN_MOVE, 0, Tot)
  Else For K := 0 To NCap - 1 Do AddSnd(SN_CAP + MinL(K, 3), K * G, Tot);
  If King <> 0 Then AddSnd(SN_KING, Kt, Tot);
  If After >= 0 Then AddSnd(After, A, Tot);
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
  ComposeMove := Tot;
End;

Procedure PlayMove(NCap, King, After : LongInt);
Var L : LongInt;
Begin
  If SoundOn = 0 Then Exit;
  Inc(SndCount); LastCaps := NCap; LastKing := King; LastSnd := After;
  L := ComposeMove(NCap, King, After);
  If (TestMode <> 0) Or (MdmFn = 0) Then Exit;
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
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Or (TestMode <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

{ coup refuse ou impossible : son doux (ou bip, sans les sons) et courte
  vibration }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Var
  InDlg : LongInt;                               { boite ouverte : la minuterie ne lit pas le reseau }

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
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
  Inc(InDlg);
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function Opp(S : LongInt) : LongInt;
Begin
  Opp := 3 - S;
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux, protocole GNP/1)         }
{ ==================================================================== }

Type
  TNetBuf = Array[0..1023] Of Byte;

Var
  NetMod, FnLobby, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer : LongInt;
  Online, NetGame, NetH, NetSlot, MyP, NetPend, NetPendNo, NetGone : LongInt;
  OppName : String;
  NetBuf : TNetBuf;
  NetInf : Array[0..8] Of LongInt;

{ appel d'une fonction de GAMENET.DLL par son adresse (quatre parametres
  empiles, ESP remis en place apres l'appel) }
Function NetCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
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
      pop ebx
      mov R,eax
    end;
  NetCall := R;
End;

Function NetProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosQueryProcAddr(NetMod, 0, Z(S), LongInt(@A)) <> 0 Then A := 0;
  NetProc := A;
End;

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" }
Procedure NetLoad;
Var Fail : Array[0..63] Of Byte;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  FnLobby := NetProc('GNLOBBY'); FnSend := NetProc('GNSEND'); FnNext := NetProc('GNNEXT');
  FnNInfo := NetProc('GNINFO'); FnResult := NetProc('GNRESULT'); FnNClose := NetProc('GNCLOSE');
  FnPeer := NetProc('GNPEERNAME');
  If (FnLobby = 0) Or (FnSend = 0) Or (FnNext = 0) Or (FnNInfo = 0) Or (FnNClose = 0) Then NetMod := 0;
End;

Procedure NetPut(N : LongInt);
Begin
  If (Online = 0) Or (NetH = 0) Then Exit;
  Dummy := NetCall(FnSend, NetH, 255, LongInt(@NetBuf), N);
End;

{ fin de la partie en ligne : resultat au serveur (0 perdu, 1 gagne,
  2 nul ; -1 : aucun), puis la connexion est fermee }
Procedure NetEnd(Score, Outcome : LongInt);
Begin
  If Online = 0 Then Exit;
  If (FnResult <> 0) And (Outcome >= 0) Then Dummy := NetCall(FnResult, NetH, Score, Outcome, 0);
  Dummy := NetCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ boite "Jouer en ligne" de GAMENET.DLL ; True quand l'adversaire est la }
Function NetOpen(Id, Title : String) : Boolean;
Var H, K : LongInt; B : Array[0..63] Of Byte;
Begin
  NetOpen := False;
  If Online <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Inc(InDlg);
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) +
                           'seau TCP/IP (composant R' + Chr(130) + 'seau de l''installation).'),
                           Z2('Jouer en ligne'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Dec(InDlg);
    Exit;
  End;
  Inc(InDlg);
  H := NetCall(FnLobby, Frame, Z(Id), Z2(Title), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If H <= 0 Then Exit;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := NetCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  NetPend := -1; NetPendNo := 0; NetGone := 0;
  OppName := 'Adversaire';
  If FnPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If NetCall(FnPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
    Begin
      OppName := '';
      K := 0;
      While (K < 40) And (B[K] <> 0) Do
      Begin
        OppName := OppName + Chr(B[K]);
        Inc(K);
      End;
      If OppName = '' Then OppName := 'Adversaire';
    End;
  End;
  NetOpen := True;
End;


Var
  NetNo, NetPLen : LongInt;                      { numero du coup ; chemin recu en attente }
  NetPath : Array[0..15] Of LongInt;

Function SideOf(P : LongInt) : LongInt;
Begin
  If (P = WMan) Or (P = WKing) Then SideOf := SW
  Else If (P = RMan) Or (P = RKing) Then SideOf := SR
  Else SideOf := 0;
End;

Function IsKing(P : LongInt) : Boolean;
Begin
  IsKing := (P = WKing) Or (P = RKing);
End;

Function SideName(S : LongInt) : String;
Begin
  If S = SW Then SideName := 'Blancs' Else SideName := 'Rouges';
End;

Function IsCpu(S : LongInt) : Boolean;
Begin
  IsCpu := (NetGame = 0) And ((Demo <> 0) Or ((Mode = 0) And (S = SR)));
End;

Function SqName(Q : LongInt) : String;
Begin
  SqName := Chr(65 + Q Mod 8) + Chr(49 + Q Div 8);
End;

{ ==================================================================== }
{ Coups (case = rangee * 8 + colonne ; rangee 0 en haut)                }
{ ==================================================================== }

Procedure AddMove(Ply, Len : LongInt);
Var M, K : LongInt;
Begin
  M := GN[Ply];
  If M >= MaxM Then Exit;
  GLen[Ply * MaxM + M] := Len;
  For K := 0 To Len - 1 Do GPath[(Ply * MaxM + M) * MaxP + K] := TPath[K];
  For K := 0 To Len - 2 Do GCap[(Ply * MaxM + M) * MaxP + K] := TCap[K];
  GN[Ply] := M + 1;
End;

{ rafles depuis la case Sq (pion Pc ; Len cases deja dans le chemin) ;
  resultat : au moins une prise trouvee }
Function Jumps(Var B : TBd; Ply, S, Pc, Sq, Len : LongInt) : Boolean;
Var D, Dr, Dc, R, C, Mid, Land, Old : LongInt; Any : Boolean;
Begin
  Any := False;
  R := Sq Div 8; C := Sq Mod 8;
  For D := 0 To 3 Do
  Begin
    If D < 2 Then Dr := -1 Else Dr := 1;
    If D Mod 2 = 0 Then Dc := -1 Else Dc := 1;
    If IsKing(Pc) Or ((S = SW) And (Dr = -1)) Or ((S = SR) And (Dr = 1)) Then
      If (R + 2 * Dr >= 0) And (R + 2 * Dr <= 7) And (C + 2 * Dc >= 0) And (C + 2 * Dc <= 7) Then
      Begin
        Mid := Sq + Dr * 8 + Dc; Land := Sq + 2 * (Dr * 8 + Dc);
        If (SideOf(B[Mid]) = Opp(S)) And (B[Land] = 0) And (Len < MaxP) Then
        Begin
          Any := True;
          TPath[Len] := Land; TCap[Len - 1] := Mid;
          Old := B[Mid];
          B[Sq] := 0; B[Mid] := Gone; B[Land] := Pc;
          { un pion qui arrive sur la derniere rangee devient dame : fin du coup }
          If (Not IsKing(Pc)) And (((S = SW) And (Land Div 8 = 0)) Or ((S = SR) And (Land Div 8 = 7))) Then
            AddMove(Ply, Len + 1)
          Else If Not Jumps(B, Ply, S, Pc, Land, Len + 1) Then AddMove(Ply, Len + 1);
          B[Land] := 0; B[Mid] := Old; B[Sq] := Pc;
        End;
      End;
  End;
  Jumps := Any;
End;

{ tous les coups permis de S (prise obligatoire) dans GN[Ply] }
Procedure Gen(Var B : TBd; Ply, S : LongInt);
Var Q, D, Dr, Dc, R, C, T : LongInt;
Begin
  GN[Ply] := 0;
  For Q := 0 To 63 Do
    If SideOf(B[Q]) = S Then
    Begin
      TPath[0] := Q;
      Dummy := Ord(Jumps(B, Ply, S, B[Q], Q, 1));
    End;
  If GN[Ply] > 0 Then Exit;
  For Q := 0 To 63 Do
    If SideOf(B[Q]) = S Then
    Begin
      R := Q Div 8; C := Q Mod 8;
      For D := 0 To 3 Do
      Begin
        If D < 2 Then Dr := -1 Else Dr := 1;
        If D Mod 2 = 0 Then Dc := -1 Else Dc := 1;
        If IsKing(B[Q]) Or ((S = SW) And (Dr = -1)) Or ((S = SR) And (Dr = 1)) Then
          If (R + Dr >= 0) And (R + Dr <= 7) And (C + Dc >= 0) And (C + Dc <= 7) Then
          Begin
            T := Q + Dr * 8 + Dc;
            If B[T] = 0 Then
            Begin
              TPath[0] := Q; TPath[1] := T;
              AddMove(Ply, 2);
            End;
          End;
      End;
    End;
End;

Function MFrom(Ply, M : LongInt) : LongInt;
Begin
  MFrom := GPath[(Ply * MaxM + M) * MaxP];
End;

Function MTo(Ply, M : LongInt) : LongInt;
Begin
  MTo := GPath[(Ply * MaxM + M) * MaxP + GLen[Ply * MaxM + M] - 1];
End;

Function IsJump(Ply, M : LongInt) : Boolean;
Var A, B0 : LongInt;
Begin
  A := MFrom(Ply, M); B0 := GPath[(Ply * MaxM + M) * MaxP + 1];
  IsJump := Abs(A Div 8 - B0 Div 8) = 2;
End;

{ joue le coup M ; resultat : une prise ou un pion a avance }
Function DoMove(Var B : TBd; Ply, M : LongInt) : Boolean;
Var F, T, Pc, K, L : LongInt;
Begin
  F := MFrom(Ply, M); T := MTo(Ply, M);
  Pc := B[F];
  L := GLen[Ply * MaxM + M];
  B[F] := 0;
  If IsJump(Ply, M) Then
    For K := 0 To L - 2 Do B[GCap[(Ply * MaxM + M) * MaxP + K]] := 0;
  If (Pc = WMan) And (T Div 8 = 0) Then Pc := WKing;
  If (Pc = RMan) And (T Div 8 = 7) Then Pc := RKing;
  B[T] := Pc;
  DoMove := IsJump(Ply, M) Or (Pc = WMan) Or (Pc = RMan);
End;

Function MoveName(Ply, M : LongInt) : String;
Var S : String; K, L : LongInt;
Begin
  L := GLen[Ply * MaxM + M];
  S := SqName(GPath[(Ply * MaxM + M) * MaxP]);
  For K := 1 To L - 1 Do
    If IsJump(Ply, M) Then S := S + 'x' + SqName(GPath[(Ply * MaxM + M) * MaxP + K])
    Else S := S + '-' + SqName(GPath[(Ply * MaxM + M) * MaxP + K]);
  MoveName := S;
End;

Function Count(Var B : TBd; S : LongInt; Kings : Boolean) : LongInt;
Var Q, N : LongInt;
Begin
  N := 0;
  For Q := 0 To 63 Do
    If SideOf(B[Q]) = S Then
      If (Not Kings) Or IsKing(B[Q]) Then Inc(N);
  Count := N;
End;

{ ==================================================================== }
{ Ordinateur : alpha-beta                                               }
{ ==================================================================== }

Function Eval(Var B : TBd; S : LongInt) : LongInt;
Var Q, V, P, R, C, W : LongInt;
Begin
  V := 0;
  For Q := 0 To 63 Do
  Begin
    P := B[Q];
    If P <> 0 Then
    Begin
      R := Q Div 8; C := Q Mod 8;
      Case P Of
        WMan : W := 100 + (7 - R) * 4;
        RMan : W := 100 + R * 4;
      Else
        W := 165;
      End;
      If (C >= 2) And (C <= 5) And (R >= 2) And (R <= 5) Then W := W + 5;
      If ((P = WMan) And (R = 7)) Or ((P = RMan) And (R = 0)) Then W := W + 8;
      If SideOf(P) = S Then V := V + W Else V := V - W;
    End;
  End;
  Eval := V;
End;

Function Search(Var B : TBd; S, Ply, Depth, Alpha, Beta : LongInt) : LongInt;
Var M, V, Best : LongInt; T : TBd; Prog : Boolean;
Begin
  Gen(B, Ply, S);
  If GN[Ply] = 0 Then
  Begin
    Search := -Inf + Ply;
    Exit;
  End;
  { les prises se poursuivent au-dela de l'horizon }
  If ((Depth <= 0) And Not IsJump(Ply, 0)) Or (Ply >= MaxPly - 1) Then
  Begin
    Search := Eval(B, S);
    Exit;
  End;
  Best := -Inf - 1;
  For M := 0 To GN[Ply] - 1 Do
  Begin
    T := B;
    Prog := DoMove(T, Ply, M);
    V := -Search(T, Opp(S), Ply + 1, Depth - 1, -Beta, -Alpha);
    If V > Best Then Best := V;
    If V > Alpha Then Alpha := V;
    If Alpha >= Beta Then
    Begin
      Search := Best;
      Exit;
    End;
  End;
  Search := Best;
End;

{ meilleur coup de S (indice dans GN[0]) ; au hasard entre coups egaux }
Function BestMove(S : LongInt) : LongInt;
Var M, V, Best, Raw, BestM, Depth, Sc : LongInt; T : TBd; Prog : Boolean;
Begin
  Case Level Of
    0 : Depth := 2;
    2 : Depth := 7;
  Else
    Depth := 4;
  End;
  Gen(Bd, 0, S);
  BestM := 0; Best := -Inf - 100; Raw := -Inf - 2;
  For M := 0 To GN[0] - 1 Do
  Begin
    T := Bd;
    Prog := DoMove(T, 0, M);
    If Level = 0 Then
    Begin
      V := -Search(T, Opp(S), 1, Depth - 1, -Inf - 2, Inf + 2);
      Sc := V + Rnd(60);
    End
    Else
    Begin
      V := -Search(T, Opp(S), 1, Depth - 1, -Inf - 2, -(Raw - 1));
      Sc := V * 4 + Rnd(3);
    End;
    If V > Raw Then Raw := V;
    If Sc > Best Then
    Begin
      Best := Sc; BestM := M;
    End;
  End;
  BestMove := BestM;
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

{ ==================================================================== }
{ Dessin (Y vers le bas)                                                }
{ ==================================================================== }

{ pion ou dame P centre en (X, Y) }
Procedure Piece(X, Y, P : LongInt);
Var C, Ci : LongInt;
Begin
  If SideOf(P) = SW Then
  Begin
    C := CLR_WHITE; Ci := CLR_PALEGRAY;
  End
  Else
  Begin
    C := CLR_RED; Ci := CLR_DARKRED;
  End;
  Disc(X + 2, Y + 3, Rad, CLR_BLACK);
  Disc(X, Y, Rad, CLR_BLACK);
  Disc(X, Y, Rad - 1, Ci);
  Disc(X - 1, Y - 2, Rad - 3, C);
  Disc(X - 1, Y - 2, Rad - 8, Ci);
  Disc(X - 1, Y - 2, Rad - 9, C);
  If IsKing(P) Then
  Begin
    { couronne }
    FBar(X - 8, Y + 1, X + 6, Y + 4, CLR_YELLOW);
    FBar(X - 8, Y - 6, X - 6, Y + 1, CLR_YELLOW);
    FBar(X - 2, Y - 8, X, Y + 1, CLR_YELLOW);
    FBar(X + 4, Y - 6, X + 6, Y + 1, CLR_YELLOW);
    FBar(X - 8, Y + 4, X + 6, Y + 4, CLR_BROWN);
  End;
End;

Function HumanToMove : Boolean;
Begin
  HumanToMove := (Over = 0) And Not IsCpu(Turn) And (Thinking = 0) And
                 ((NetGame = 0) Or ((Online <> 0) And (Turn = MyP)));
End;

{ la case T est-elle l'arrivee d'un coup du pion choisi ? }
Function IsDest(T : LongInt) : Boolean;
Var M : LongInt;
Begin
  IsDest := False;
  If (Sel < 0) Or Not HumanToMove Then Exit;
  For M := 0 To GN[0] - 1 Do
    If (MFrom(0, M) = Sel) And (MTo(0, M) = T) Then IsDest := True;
End;

Procedure DrawCell(Q : LongInt);
Var X, Y : LongInt;
Begin
  X := GX + 2 + (Q Mod 8) * Cell; Y := GY + 2 + (Q Div 8) * Cell;
  If ((Q Div 8) + (Q Mod 8)) Mod 2 = 0 Then FBar(X, Y, X + Cell - 1, Y + Cell - 1, CLR_PALEGRAY)
  Else FBar(X, Y, X + Cell - 1, Y + Cell - 1, CLR_DARKGRAY);
  If (Q = LastF) Or (Q = LastT) Then Edge(X + 1, Y + 1, X + Cell - 2, Y + Cell - 2, CLR_CYAN, CLR_CYAN);
  If Bd[Q] <> 0 Then Piece(X + Cell Div 2, Y + Cell Div 2, Bd[Q]);
  If Q = Sel Then
  Begin
    Edge(X + 1, Y + 1, X + Cell - 2, Y + Cell - 2, CLR_YELLOW, CLR_YELLOW);
    Edge(X + 2, Y + 2, X + Cell - 3, Y + Cell - 3, CLR_YELLOW, CLR_YELLOW);
  End;
  If IsDest(Q) Then
  Begin
    Disc(X + Cell Div 2, Y + Cell Div 2, 6, CLR_BLACK);
    Disc(X + Cell Div 2, Y + Cell Div 2, 5, CLR_YELLOW);
  End;
  If (Q = SelC) And (Over = 0) And Not IsCpu(Turn) Then
    Edge(X + 3, Y + 3, X + Cell - 4, Y + Cell - 4, CLR_BLUE, CLR_BLUE);
End;

Procedure DrawBoard;
Var K, W : LongInt;
Begin
  W := 8 * Cell + 4;
  Edge(GX - 2, GY - 2, GX + W + 1, GY + W + 1, CLR_DARKGRAY, CLR_WHITE);
  FBar(GX - 1, GY - 1, GX + W, GY + W, CLR_BLACK);
  For K := 0 To 63 Do DrawCell(K);
End;

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure SideBox(Y, S : LongInt);
Var P : LongInt;
Begin
  FBar(PnX, Y, PnX + PW - 1, Y + 53, CLR_WHITE);
  Edge(PnX, Y, PnX + PW - 1, Y + 53, CLR_DARKGRAY, CLR_WHITE);
  If (Turn = S) And (Over = 0) Then
  Begin
    Edge(PnX + 1, Y + 1, PnX + PW - 2, Y + 52, CLR_BLUE, CLR_BLUE);
    Edge(PnX + 2, Y + 2, PnX + PW - 3, Y + 51, CLR_BLUE, CLR_BLUE);
  End;
  If S = SW Then P := WMan Else P := RMan;
  Piece(PnX + 26, Y + 26, P);
  OutTxt(PnX + 52, Y + 4, SideName(S), CLR_BLACK, CLR_WHITE);
  If NetGame <> 0 Then
  Begin
    If S = MyP Then OutTxt(PnX + 108, Y + 4, 'vous', CLR_DARKGRAY, CLR_WHITE)
    Else OutTxt(PnX + 108, Y + 4, Copy(OppName, 1, 10), CLR_DARKGRAY, CLR_WHITE);
  End
  Else If IsCpu(S) Then OutTxt(PnX + 108, Y + 4, 'ordinateur', CLR_DARKGRAY, CLR_WHITE)
  Else If Mode = 0 Then OutTxt(PnX + 108, Y + 4, 'vous', CLR_DARKGRAY, CLR_WHITE);
  OutTxt(PnX + 52, Y + 20, 'Pions : ' + IStr(Count(Bd, S, False) - Count(Bd, S, True)), CLR_DARKBLUE, CLR_WHITE);
  OutTxt(PnX + 52, Y + 36, 'Dames : ' + IStr(Count(Bd, S, True)), CLR_DARKBLUE, CLR_WHITE);
End;

Procedure DrawPanel;
Var K, First, Y : LongInt; S : String;
Begin
  BigText(PnX + (PW - 5 * 16) Div 2, GY + 2, 'DAMES', CLR_DARKRED, CLR_PALEGRAY);
  SideBox(GY + 44, SR);
  SideBox(GY + 104, SW);
  If NetGame <> 0 Then
  Begin
    If Online <> 0 Then S := 'En ligne : ' Else S := 'Partie en ligne : ';
    If MyP = SW Then S := S + 'blancs' Else S := S + 'rouges';
    OutTxt(PnX, GY + 164, S, CLR_DARKRED, CLR_PALEGRAY);
  End
  Else If (Mode = 0) Or (Demo <> 0) Then
  Begin
    Case Level Of
      0 : S := 'Facile';
      2 : S := 'Difficile';
    Else
      S := 'Moyen';
    End;
    If Demo <> 0 Then OutTxt(PnX, GY + 164, 'D' + Chr(130) + 'monstration (' + S + ')', CLR_DARKRED, CLR_PALEGRAY)
    Else OutTxt(PnX, GY + 164, 'Niveau : ' + S, CLR_BLACK, CLR_PALEGRAY);
  End
  Else OutTxt(PnX, GY + 164, 'Deux joueurs', CLR_BLACK, CLR_PALEGRAY);
  { derniers coups (cinq) }
  FBar(PnX, GY + 184, PnX + PW - 1, GY + 275, CLR_WHITE);
  Edge(PnX, GY + 184, PnX + PW - 1, GY + 275, CLR_DARKGRAY, CLR_WHITE);
  First := NHist - 5;
  If First < 0 Then First := 0;
  Y := GY + 188;
  For K := First To NHist - 1 Do
  Begin
    S := IStr(K + 1) + '. ' + MoveTxt[K];
    If HTurn[K] = SW Then OutTxt(PnX + 6, Y, S, CLR_BLACK, CLR_WHITE)
    Else OutTxt(PnX + 6, Y, S, CLR_DARKRED, CLR_WHITE);
    Y := Y + 17;
  End;
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, GY + 280, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, GY + 280, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, GY + 280, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  Button(PnX, GY + 304, PW, 30, 'Nouvelle partie');
  Button(PnX, GY + 340, PW, 30, 'Annuler le coup');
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
  DrawBoard;
  DrawPanel;
  DrawStatus;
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
  SetMark(CM_VSCPU, Mode = 0); SetMark(CM_TWO, Mode = 1);
  SetMark(CM_EASY, Level = 0); SetMark(CM_MEDIUM, Level = 1); SetMark(CM_HARD, Level = 2);
  SetMark(CM_CPUFIRST, CpuFirst <> 0);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Dames - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Dames'));
End;

{ attente avant un coup de l'ordinateur, en tics de 50 ms }
Function CpuDelay : LongInt;
Begin
  If Demo <> 0 Then CpuDelay := DemoWaitMove Else CpuDelay := CpuWait;
End;

Procedure TurnMsg;
Var M : LongInt; Jump : Boolean;
Begin
  Jump := (GN[0] > 0) And IsJump(0, 0);
  If NetGame <> 0 Then
  Begin
    If Turn = MyP Then
    Begin
      Msg := 'En ligne contre ' + OppName + ' : ' + Chr(133) + ' vous de jouer';
      If Jump Then Msg := Msg + ' (prise obligatoire !)' Else Msg := Msg + ' (' + SideName(MyP) + ').';
    End
    Else Msg := 'En ligne : au tour de ' + OppName + '...';
  End
  Else If Demo <> 0 Then
  Begin
    Msg := 'D' + Chr(130) + 'monstration : les ' + SideName(Turn) + ' r' + Chr(130) + 'fl' + Chr(130) + 'chissent';
    If Jump Then Msg := Msg + ' (prise obligatoire)';
    Msg := Msg + '... (clic ou touche : arr' + Chr(136) + 't)';
  End
  Else If IsCpu(Turn) Then Msg := 'L''ordinateur r' + Chr(130) + 'fl' + Chr(130) + 'chit...'
  Else
  Begin
    If Mode = 0 Then Msg := 'A vous (blancs) : ' Else Msg := 'Au tour des ' + SideName(Turn) + ' : ';
    If Jump Then Msg := Msg + 'prise obligatoire !'
    Else If PadReady Then Msg := Msg + 'croix ou stick, puis A (choisir, jouer).'
    Else Msg := Msg + 'cliquez un pion, puis sa case d''arriv' + Chr(130) + 'e.';
  End;
  M := 0;
End;

{ air de fin de partie selon le gagnant W (0 : nulle) }
Function EndSnd(W : LongInt) : LongInt;
Begin
  If W = 0 Then EndSnd := SN_DRAW
  Else If NetGame <> 0 Then
  Begin
    If W = MyP Then EndSnd := SN_WIN Else EndSnd := SN_LOSE;
  End
  Else If (Mode = 0) And (Demo = 0) And (W = SR) Then EndSnd := SN_LOSE
  Else EndSnd := SN_WIN;
End;

Procedure GameOver(W : LongInt; Why : String);
Var S : String; R : LongInt;
Begin
  Over := 1; Sel := -1;
  { partie perdue contre l'ordinateur : vibration plus longue }
  If (W = SR) And (Mode = 0) And (Demo = 0) And (NetGame = 0) Then PadRumble(70, 70, 8);
  If NetGame <> 0 Then
  Begin
    { partie en ligne : resultat au serveur (gagne, perdu ou nul) }
    If W = 0 Then
    Begin
      R := 2;
      S := 'Partie nulle contre ' + OppName + ' : ' + Why;
    End
    Else If W = MyP Then
    Begin
      R := 1;
      S := 'Victoire en ligne contre ' + OppName + ' : ' + Why;
    End
    Else
    Begin
      R := 0;
      S := 'D' + Chr(130) + 'faite en ligne contre ' + OppName + ' : ' + Why;
    End;
    NetEnd(Count(Bd, MyP, False), R);
    Msg := S + '  F2 : nouvelle partie.';
    Redraw;
    Dummy := Ask(S, 'Dames en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If W = 0 Then S := 'Partie nulle : ' + Why
  Else S := 'Les ' + SideName(W) + ' gagnent : ' + Why;
  Msg := S + '  F2 : nouvelle partie.';
  If Demo <> 0 Then
  Begin
    { demonstration : la partie suivante commence 4 s plus tard }
    Inc(DemoGames);
    Msg := 'D' + Chr(130) + 'monstration : ' + S + ' Une autre partie suit...';
    DemoWait := DemoWaitGame;
    Redraw;
    Exit;
  End;
  If PadReady Or (TestMode <> 0) Then
  Begin
    { manette : pas de boite de message, A ou Start pour rejouer }
    Msg := S + '  A, Start ou F2 : nouvelle partie.';
    Redraw;
    Exit;
  End;
  Redraw;
  If (Mode = 0) And (W = SW) Then S := S + Chr(10) + 'Bravo, vous avez battu l''ordinateur !'
  Else If (Mode = 0) And (W = SR) Then S := S + Chr(10) + 'L''ordinateur gagne cette fois.';
  If Ask(S + Chr(10) + Chr(10) + 'Une nouvelle partie ?', 'Dames', MB_YESNO Or MB_QUERY) = MBID_YES Then
  Begin
    Over := 0;
    Dummy := WinPostMsg(Client, WM_COMMAND, CM_NEW, 0);
  End;
End;

{ son du coup qui vient d'etre joue (Play), avec l'air de fin de partie
  qui en decoule (After, -1 : aucun) }
Procedure FlushSnd(After : LongInt);
Begin
  If SndPend = 0 Then Exit;
  SndPend := 0;
  PlayMove(PendCap, PendKing, After);
End;

{ joueur suivant : fin de partie s'il ne peut plus jouer }
Procedure NextTurn;
Begin
  Sel := -1;
  Gen(Bd, 0, Turn);
  If GN[0] = 0 Then
  Begin
    FlushSnd(EndSnd(Opp(Turn)));
    If Count(Bd, Turn, False) = 0 Then GameOver(Opp(Turn), 'les ' + SideName(Turn) + ' n''ont plus de pion.')
    Else GameOver(Opp(Turn), 'les ' + SideName(Turn) + ' ne peuvent plus jouer.');
    Exit;
  End;
  If NoProg >= 80 Then
  Begin
    FlushSnd(SN_DRAW);
    GameOver(0, '40 coups sans prise ni pion avanc' + Chr(130) + '.');
    Exit;
  End;
  FlushSnd(-1);
  TurnMsg;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  Redraw;
End;

Procedure NewGame;
Var Q : LongInt;
Begin
  For Q := 0 To 63 Do
  Begin
    Bd[Q] := 0;
    If ((Q Div 8) + (Q Mod 8)) Mod 2 = 1 Then
    Begin
      If Q Div 8 <= 2 Then Bd[Q] := RMan;
      If Q Div 8 >= 5 Then Bd[Q] := WMan;
    End;
  End;
  If CpuFirst <> 0 Then Turn := SR Else Turn := SW;
  Over := 0; Sel := -1; SelC := 42; LastF := -1; LastT := -1; NHist := 0; NoProg := 0; Thinking := 0;
  NetGame := 0; NetPLen := -1; NetNo := 0; DemoWait := 0; SndPend := 0;
  NextTurn;
End;

Procedure Play(M : LongInt);
Var K, L : LongInt;
Begin
  If (Online <> 0) And (Turn = MyP) Then
  Begin
    L := GLen[M];
    NetBuf[0] := Ord('M'); NetBuf[1] := NetNo And 255; NetBuf[2] := L;
    For K := 0 To L - 1 Do NetBuf[3 + K] := GPath[M * MaxP + K];
    NetPut(3 + L);
  End;
  Inc(NetNo);
  If NHist < MaxHist Then
  Begin
    Hist[NHist] := Bd;
    HTurn[NHist] := Turn; HNoProg[NHist] := NoProg; HLastF[NHist] := LastF; HLastT[NHist] := LastT;
    MoveTxt[NHist] := MoveName(0, M);
    Inc(NHist);
  End;
  LastF := MFrom(0, M); LastT := MTo(0, M);
  { son : deplacement ou prises (une par pion pris), promotion en dame ;
    joue par NextTurn avec l'air de fin de partie s'il y a lieu }
  If IsJump(0, M) Then PendCap := GLen[M] - 1 Else PendCap := 0;
  K := Bd[LastF];
  If ((K = WMan) And (LastT Div 8 = 0)) Or ((K = RMan) And (LastT Div 8 = 7)) Then PendKing := 1 Else PendKing := 0;
  SndPend := 1;
  { une de vos pieces prise par l'ordinateur : courte vibration }
  If (PendCap > 0) And IsCpu(Turn) And (Mode = 0) And (Demo = 0) Then PadRumble(60, 60, 4);
  If DoMove(Bd, 0, M) Then NoProg := 0 Else Inc(NoProg);
  Turn := Opp(Turn);
  NextTurn;
End;

Procedure CpuMove;
Begin
  If (Over <> 0) Or Not IsCpu(Turn) Then
  Begin
    Thinking := 0;
    Exit;
  End;
  Play(BestMove(Turn));
  If Not IsCpu(Turn) Then Thinking := 0;
End;

{ annuler : jusqu'au dernier coup du joueur (contre l'ordinateur) }
Procedure Undo;
Begin
  If NetGame <> 0 Then
  Begin
    Deny;
    Msg := 'Pas d''annulation dans une partie en ligne.';
    Redraw;
    Exit;
  End;
  If (NHist = 0) Or (Thinking <> 0) Then
  Begin
    Deny;
    Exit;
  End;
  Repeat
    Dec(NHist);
    Bd := Hist[NHist];
    Turn := HTurn[NHist]; NoProg := HNoProg[NHist]; LastF := HLastF[NHist]; LastT := HLastT[NHist];
  Until (NHist = 0) Or Not IsCpu(Turn);
  Over := 0;
  NextTurn;
End;

{ clic (ou Entree) sur la case Q }
Procedure Choose(Q : LongInt);
Var M, Any, Jump : LongInt;
Begin
  If Not HumanToMove Then Exit;
  Gen(Bd, 0, Turn);
  If Sel >= 0 Then
    For M := 0 To GN[0] - 1 Do
      If (MFrom(0, M) = Sel) And (MTo(0, M) = Q) Then
      Begin
        Play(M);
        Exit;
      End;
  If SideOf(Bd[Q]) = Turn Then
  Begin
    Any := 0;
    For M := 0 To GN[0] - 1 Do If MFrom(0, M) = Q Then Any := 1;
    If Any <> 0 Then
    Begin
      Sel := Q;
      TurnMsg;
    End
    Else
    Begin
      Deny;
      Jump := 0;
      If (GN[0] > 0) And IsJump(0, 0) Then Jump := 1;
      If Jump <> 0 Then Msg := 'Prise obligatoire : un autre pion doit prendre.'
      Else Msg := 'Ce pion ne peut pas avancer.';
      Sel := -1;
    End;
    Redraw;
    Exit;
  End;
  If Sel >= 0 Then Deny;
  Sel := -1;
  Redraw;
End;

{ ==================================================================== }
{ Reglages : CHECKERS.INI, a cote de CHECKERS.EXE (sinon C:\)           }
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
  IniPath := S + 'CHECKERS.INI';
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
  IniPut('[Dames]');
  IniPut('Mode=' + IStr(Mode));
  IniPut('Niveau=' + IStr(Level));
  IniPut('RougesCommencent=' + IStr(CpuFirst));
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
Var Key : String; P, V, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 10), V, E);
  If E <> 0 Then Exit;
  If Key = 'MODE' Then Mode := Ord(V = 1)
  Else If Key = 'NIVEAU' Then Level := MaxL(0, MinL(V, 2))
  Else If Key = 'ROUGESCOMMENCENT' Then CpuFirst := Ord(V <> 0)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(V - 1, 3));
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

Procedure SetLevel(L : LongInt);
Begin
  Level := L;
  SetMarks;
  SaveIni;
  Redraw;
End;

Procedure SetMode(M : LongInt);
Begin
  Mode := M;
  SetMarks;
  SaveIni;
  NewGame;
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur joue les deux couleurs                   }
{ ==================================================================== }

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
  LAdd('Souris : cliquer un de ses pions, puis une case marqu' + Chr(130) + 'e d''un point (une rafle se joue ' +
       'sur sa case d''arriv' + Chr(130) + 'e) ; boutons du panneau (Nouvelle partie, Annuler le coup).' + Chr(10) +
       Chr(10));
  LAdd('Clavier : fl' + Chr(138) + 'ches (curseur de case, cadre bleu), Entr' + Chr(130) + 'e ou Espace ' +
       '(choisir le pion, puis jouer), Tab (pion ou case suivante), ' + Chr(144) + 'chap, Ctrl+Z (annuler), ' +
       'D (d' + Chr(130) + 'monstration), F2, F1.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (curseur, diagonales ' +
       'comprises), A (choisir le pion, puis le jouer), X (pion jouable ou case d''arriv' + Chr(130) + 'e ' +
       'suivante), ');
  LAdd('B (annuler le choix), Y (annuler le coup), Start (nouvelle partie), Affichage (d' + Chr(130) +
       'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue les deux couleurs, un coup environ ' +
       'toutes les 0,8 s ; une autre partie suit la fin. Un clic, une touche, un bouton de la manette ou le ' +
       'menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Dames - Commandes', MB_OK Or MB_INFORMATION);
End;

{ --- jeu en ligne : partie, reception, abandon --- }

{ la partie en ligne s'arrete sans resultat (connexion perdue, paquet
  incoherent) }
Procedure NetStop(Why : String);
Begin
  NetEnd(0, -1);
  If Over = 0 Then Over := 1;
  NetPLen := -1; Sel := -1;
  Msg := Why + '  F2 : nouvelle partie.';
  Redraw;
End;

{ victoire par forfait (l'adversaire abandonne ou quitte) }
Procedure NetForfeit(Why : String);
Var S : String;
Begin
  If Over <> 0 Then
  Begin
    NetEnd(0, -1);
    Exit;
  End;
  Over := 1; Sel := -1; NetPLen := -1;
  NetEnd(Count(Bd, MyP, False), 1);
  S := 'Victoire en ligne par forfait : ' + Why;
  Msg := S + '  F2 : nouvelle partie.';
  Redraw;
  Dummy := Ask(S, 'Dames en ligne', MB_OK Or MB_INFORMATION);
End;

{ abandon demande par le joueur (Nouvelle partie, mode, fermeture) ;
  True : la partie en ligne est finie, on peut continuer }
Function NetQuit(AskIt : Boolean) : Boolean;
Begin
  NetQuit := True;
  If NetGame = 0 Then Exit;
  If (Online <> 0) And (Over = 0) Then
  Begin
    If AskIt Then
      If Ask('Abandonner la partie en ligne contre ' + OppName + ' ? Elle sera perdue.', 'Dames en ligne',
             MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Begin
        NetQuit := False;
        Exit;
      End;
    If (Online <> 0) And (Over = 0) Then
    Begin
      NetBuf[0] := Ord('O');
      NetPut(1);
      NetEnd(Count(Bd, MyP, False), 0);
    End;
  End;
  NetEnd(0, -1);
  NetGame := 0;
End;

{ coup recu en attente : le chemin doit etre un des coups permis }
Procedure NetApply;
Var M, K, L, Found, Ok : LongInt;
Begin
  L := NetPLen;
  NetPLen := -1;
  If Over <> 0 Then Exit;
  If (Turn = MyP) Or (NetPendNo <> (NetNo And 255)) Then
  Begin
    NetStop('Coup incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' : partie arr' + Chr(136) + 't' +
            Chr(130) + 'e.');
    Exit;
  End;
  Gen(Bd, 0, Turn);
  Found := -1;
  For M := 0 To GN[0] - 1 Do
    If (Found < 0) And (GLen[M] = L) Then
    Begin
      Ok := 1;
      For K := 0 To L - 1 Do
        If GPath[M * MaxP + K] <> NetPath[K] Then Ok := 0;
      If Ok <> 0 Then Found := M;
    End;
  If Found < 0 Then
  Begin
    NetStop(OppName + ' a jou' + Chr(130) + ' un coup interdit : partie arr' + Chr(136) + 't' + Chr(130) + 'e.');
    Exit;
  End;
  Sel := -1;
  Play(Found);
End;

Procedure NetRecv(Var B : TNetBuf; N : LongInt);
Var K, L : LongInt;
Begin
  Case Chr(B[0]) Of
    'M' :
      Begin
        L := 0;
        If N >= 3 Then L := B[2];
        If (L < 2) Or (L > MaxP) Or (N < 3 + L) Or (NetPLen >= 0) Then
        Begin
          NetStop('Paquet incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' : partie arr' + Chr(136) +
                  't' + Chr(130) + 'e.');
          Exit;
        End;
        For K := 0 To L - 1 Do NetPath[K] := B[3 + K];
        NetPendNo := B[1];
        NetPLen := L;
      End;
    'O' : NetForfeit(OppName + ' abandonne la partie.');
  End;
End;

{ trames recues (16 au plus par tic) ; l'appel ne bloque jamais }
Procedure NetPoll;
Var T, K : LongInt; Inf : Array[0..1] Of LongInt; B : TNetBuf;
Begin
  For K := 1 To 16 Do
  Begin
    If Online = 0 Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := NetCall(FnNext, NetH, LongInt(@B), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetStop('Connexion au serveur de jeux perdue : partie arr' + Chr(136) + 't' + Chr(130) + 'e.');
      Exit;
    End;
    If (T = NET_DATA) And (Inf[0] >= 1) Then NetRecv(B, Inf[0])
    Else If T = NET_PEERLEFT Then
    Begin
      { le dernier coup de l'adversaire (gagnant) peut arriver juste avant :
        le forfait n'est compte qu'apres l'avoir joue }
      NetGone := 1;
      Exit;
    End;
    If NetPLen >= 0 Then Exit;
  End;
End;

{ minuterie du reseau (100 ms) }
Procedure NetTick;
Begin
  If Online <> 0 Then NetPoll;
  If NetPLen >= 0 Then
  Begin
    NetApply;
    Exit;
  End;
  If (NetGone <> 0) And (Online <> 0) Then
  Begin
    NetGone := 0;
    NetForfeit(OppName + ' a quitt' + Chr(130) + ' la partie.');
  End;
End;

{ Partie -> Jouer en ligne... }
Procedure NetStart;
Begin
  If (NetGame <> 0) And (Online <> 0) And (Over = 0) Then
  Begin
    Deny;
    Exit;
  End;
  Dummy := NetQuit(False);
  Thinking := 0;
  If Not NetOpen('CHECKERS', 'Dames') Then
  Begin
    Msg := 'Partie en ligne annul' + Chr(130) + 'e.';
    Redraw;
    Exit;
  End;
  Demo := 0;
  SetMarks;
  SetTitle;
  NewGame;
  NetGame := 1;
  If NetSlot = 0 Then MyP := SW Else MyP := SR;
  Turn := SW; Thinking := 0; Over := 0; Sel := -1; NetNo := 0; NetPLen := -1;
  Gen(Bd, 0, Turn);
  TurnMsg;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons et
    Quitter) ; Nouvelle partie et Annuler s'arretent la }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If (Id = CM_NEW) Or (Id = CM_UNDO) Then Exit;
  End;
  If (NetGame <> 0) And ((Id = CM_NEW) Or (Id = CM_CPUFIRST) Or (Id = CM_VSCPU) Or (Id = CM_TWO) Or
                         (Id = CM_DEMO)) Then
    If Not NetQuit(True) Then Exit;
  Case Id Of
    CM_ONLINE : NetStart;
    CM_NEW : NewGame;
    CM_UNDO : Undo;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_CPUFIRST : Begin CpuFirst := 1 - CpuFirst; SetMarks; SaveIni; NewGame; End;
    CM_VSCPU : SetMode(0);
    CM_TWO : SetMode(1);
    CM_EASY : SetLevel(0);
    CM_MEDIUM : SetLevel(1);
    CM_HARD : SetLevel(2);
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
    CM_KEYS : ShowKeys;
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Dames anglaises (checkers) sur les cases fonc' + Chr(130) + 'es. Un pion avance ' +
           'd''une case en diagonale ; il prend en sautant par-dessus un pion adverse voisin ');
      LAdd('' + '(vers l''avant) et continue tant qu''il peut prendre (rafle). La prise est ' +
           'obligatoire. Un pion qui atteint la derni' + Chr(138) + 're rang' + Chr(130) + 'e ');
      LAdd('' + 'devient une dame (couronne), qui avance et prend dans les quatre directions. On ' +
           'perd quand on n''a plus de pion ou plus de coup ; 40 coups de chaque c' + Chr(147) + 't' + Chr(130) +
           ' sans prise ni pion avanc' + Chr(130) + ' : partie nulle.' + Chr(10) + Chr(10));
      LAdd('' + 'Souris : un pion puis une case marqu' + Chr(130) + 'e d''un point (une rafle ' +
           'se joue sur sa case d''arriv' + Chr(130) + 'e). Clavier : fl' + Chr(138) + 'ches, ' + 'Entr' +
           Chr(130) + 'e, ' + Chr(144) + 'chap, Ctrl+Z (annuler), F2 (nouvelle partie).' + Chr(10));
      LAdd('Manette : croix ou stick (curseur), A (choisir, jouer), B (annuler le choix), Y (annuler le coup). ' +
           'D' + Chr(130) + 'tails : Aide, Commandes.' + Chr(10) + Chr(10));
      LAdd('Sons : d' + Chr(130) + 'placement, prise, rafle, promotion en dame, fin de partie (menu Partie, Sons).');
      Dummy := LMsgBox('Dames - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : Dummy := Ask('Dames (dames anglaises) pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'CHECKERS.PAS de 7iles : dames anglaises contre l''ordinateur (alpha-b' + Chr(130) +
                            'ta) ou ' + Chr(133) + ' deux joueurs ; sons, manette de jeu et d' + Chr(130) +
                            'monstration.' + Chr(10) + 'Programme ' + Chr(130) + 'crit en ' +
                            'Pascal et compil' + Chr(130) + ' par OS2PC.', 'A propos de Dames',
                            MB_OK Or MB_INFORMATION);
  End;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, C, R : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= GX + 2) And (Y >= GY + 2) Then
  Begin
    C := (X - GX - 2) Div Cell; R := (Y - GY - 2) Div Cell;
    If (C < 8) And (R < 8) Then
    Begin
      SelC := R * 8 + C;
      Choose(SelC);
      Exit;
    End;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= GY + 304) And (Y < GY + 334) Then Command(CM_NEW)
    Else If (Y >= GY + 340) And (Y < GY + 370) Then Undo;
  End;
End;

{ ==================================================================== }
{ Curseur de case (clavier, manette)                                    }
{ ==================================================================== }

{ Dir = 1 gauche, 2 droite, 4 haut, 8 bas (cumulables : diagonales) }
Procedure MoveSel(Dir : LongInt);
Var R, C : LongInt;
Begin
  R := SelC Div 8; C := SelC Mod 8;
  If ((Dir And 1) <> 0) And (C > 0) Then Dec(C);
  If ((Dir And 2) <> 0) And (C < 7) Then Inc(C);
  If ((Dir And 4) <> 0) And (R > 0) Then Dec(R);
  If ((Dir And 8) <> 0) And (R < 7) Then Inc(R);
  SelC := R * 8 + C;
  Redraw;
End;

{ le curseur va a la premiere case d'arrivee du pion choisi }
Procedure SelToDest;
Var M : LongInt;
Begin
  If Sel < 0 Then Exit;
  For M := 0 To GN[0] - 1 Do
    If MFrom(0, M) = Sel Then
    Begin
      SelC := MTo(0, M);
      Exit;
    End;
End;

{ A, Entree : choisir le pion du curseur (le curseur saute a sa premiere
  case d'arrivee) ou le jouer sur la case du curseur ; fin de partie :
  nouvelle partie }
Procedure CurAct;
Var Old : LongInt;
Begin
  If Over <> 0 Then
  Begin
    Command(CM_NEW);
    Exit;
  End;
  Old := Sel;
  Choose(SelC);
  If (Sel >= 0) And (Sel <> Old) And HumanToMove Then
  Begin
    SelToDest;
    Redraw;
  End;
End;

{ X, Tab : le curseur va au pion jouable suivant (ou, un pion choisi, a
  sa case d'arrivee suivante) }
Procedure NextPick;
Var K, Q, M : LongInt; Ok : Boolean;
Begin
  If Not HumanToMove Then
  Begin
    Deny;
    Exit;
  End;
  Gen(Bd, 0, Turn);
  Q := SelC;
  For K := 1 To 64 Do
  Begin
    Q := (Q + 1) Mod 64;
    Ok := False;
    For M := 0 To GN[0] - 1 Do
      If Sel >= 0 Then
      Begin
        If (MFrom(0, M) = Sel) And (MTo(0, M) = Q) Then Ok := True;
      End
      Else If MFrom(0, M) = Q Then Ok := True;
    If Ok Then
    Begin
      SelC := Q;
      Redraw;
      Exit;
    End;
  End;
  Deny;
End;

{ B, Echap : le pion n'est plus choisi }
Procedure Deselect;
Begin
  Sel := -1;
  Redraw;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> curseur et commandes ; appele a chaque tic par PadPoll
  (et par les essais /TEST avec des etats fabriques) }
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
  { curseur : tout de suite, puis repetition }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    MoveSel(Dir);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      MoveSel(Dir);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then Command(CM_NEW)
  Else If (Nw And GB_VIEW) <> 0 Then Command(CM_DEMO)
  Else If (Nw And GB_A) <> 0 Then CurAct
  Else If (Nw And GB_B) <> 0 Then Deselect
  Else If (Nw And GB_X) <> 0 Then NextPick
  Else If (Nw And GB_Y) <> 0 Then Undo;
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

{ tic de la minuterie (50 ms) : manette, demonstration, coup de
  l'ordinateur ; rien tant qu'une boite de message est ouverte }
Procedure Tick;
Begin
  If InDlg > 0 Then Exit;
  PadPoll;
  If InDlg > 0 Then Exit;
  If Over <> 0 Then
  Begin
    If (Demo <> 0) And (DemoWait > 0) Then
    Begin
      Dec(DemoWait);
      If DemoWait = 0 Then NewGame;
    End;
    Exit;
  End;
  If Thinking > 0 Then
  Begin
    { attente : le coup precedent reste affiche }
    Dec(Thinking);
    If Thinking = 0 Then
    Begin
      Thinking := 1;
      CpuMove;
    End;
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
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 26) Or (Ch = Ord('z')) Or (Ch = Ord('Z')) Then Undo Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_LEFT Then Begin MoveSel(1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveSel(2); Exit; End;
    If Vk = VK_UP Then Begin MoveSel(4); Exit; End;
    If Vk = VK_DOWN Then Begin MoveSel(8); Exit; End;
    If Vk = VK_TAB Then Begin NextPick; Exit; End;
    If Vk = VK_ESC Then Begin Deselect; Exit; End;
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Or (Vk = VK_SPACE) Then Begin CurAct; Exit; End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And KC_ALT) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If Ch = 32 Then CurAct
  Else If (Ch = 68) Or (Ch = 100) Then Command(CM_DEMO)      { D : demonstration }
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
      If (InDlg = 0) And (Lo16(Mp1) = 2) Then NetTick
      Else If Lo16(Mp1) = 1 Then Tick;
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
        Dummy := NetQuit(False);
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
Var K, Pk, V : LongInt;
Begin
  Pk := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    V := Abs(SndBuf[SndOfs[N] + K] - 128);
    If V > Pk Then Pk := V;
  End;
  SndPeak := Pk;
End;

{ energie moyenne du tampon de coup entre A et B (echantillons) }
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

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Procedure Key(Fl, Vk, Ch : LongInt);
Begin
  Dummy := Ord(KeyChar(Fl, (Vk Shl 16) Or Ch));
End;

{ plateau vide, aux blancs de jouer }
Procedure Empty;
Var Q : LongInt;
Begin
  NewGame;
  For Q := 0 To 63 Do Bd[Q] := 0;
  Turn := SW; Over := 0; Sel := -1; Thinking := 0; NHist := 0;
End;

{ partie de demonstration complete au niveau L ; rend le nombre de tics }
Function DemoGame(L : LongInt; Var Moves, Caps, Kings, Gap, Mute : LongInt) : LongInt;
Var T, Last, G0, S0, H0, Q, NW, NR : LongInt;
Begin
  Level := L;
  Demo := 0; StartDemo;
  T := 0; Moves := 0; Caps := 0; Kings := 0; Gap := -1; Last := -1; Mute := 0;
  G0 := DemoGames;
  While (DemoGames = G0) And (T < 60000) Do
  Begin
    S0 := SndCount; H0 := NetNo;
    Tick; Inc(T);
    If NetNo <> H0 Then
    Begin
      { un coup : ecart avec le precedent, son joue }
      If Last >= 0 Then
        If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Moves);
      If SndCount = S0 Then Inc(Mute)
      Else
      Begin
        Caps := Caps + LastCaps;
        Kings := Kings + LastKing;
      End;
    End;
    NW := 0; NR := 0;
    For Q := 0 To 63 Do
    Begin
      If SideOf(Bd[Q]) = SW Then Inc(NW);
      If SideOf(Bd[Q]) = SR Then Inc(NR);
      If (Bd[Q] <> 0) And (((Q Div 8) + (Q Mod 8)) Mod 2 = 0) Then
      Begin
        Bad('piece sur une case claire');
        T := 60000;
      End;
    End;
    If (NW > 12) Or (NR > 12) Then
    Begin
      Bad('trop de pieces');
      T := 60000;
    End;
  End;
  DemoGame := T;
End;

Procedure RunTests;
Var K, T, L, E, A, G, S0, D0, Moves, Caps, Kings, Gap, Mute, N0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('CHECKERS /TEST : Dames (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; Demo := 0; Mode := 0; Level := 1; CpuFirst := 0; SoundOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; rafle de trois prises + dame + victoire }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes deplacement ' + IStr(SndPeak(SN_MOVE)) + ', prise ' +
         IStr(SndPeak(SN_CAP)) + ', dame ' + IStr(SndPeak(SN_KING)) + ', refus ' + IStr(SndPeak(SN_DENY)) +
         ', victoire ' + IStr(SndPeak(SN_WIN)) + ', defaite ' + IStr(SndPeak(SN_LOSE)) + ', nulle ' +
         IStr(SndPeak(SN_DRAW)));
  L := ComposeMove(3, 1, SN_WIN);
  If L <> LastSndLen Then Bad('longueur du coup');
  G := SndRate * 150 Div 1000;
  For K := 0 To 2 Do
  Begin
    A := K * G + SndRate * 50 Div 1000;
    E := MixEnergy(A, A + SndRate * 40 Div 1000);
    If E < 8 Then Bad('claquement ' + IStr(K + 1) + ' de la rafle trop faible (' + IStr(E) + ')');
  End;
  A := 2 * G + SndLen[SN_CAP + 2] + SndRate * 30 Div 1000;
  E := MixEnergy(A, A + SndLen[SN_KING]);
  If E < 4 Then Bad('carillon de la dame muet (' + IStr(E) + ')');
  E := MixEnergy(L - SndLen[SN_WIN], L);
  If E < 5 Then Bad('air de victoire muet apres le coup (' + IStr(E) + ')');
  ComLog('  rafle de 3 prises + dame + victoire : ' + IStr(L) + ' echantillons (' + IStr(L * 1000 Div SndRate) +
         ' ms), crete ' + IStr(LastSndPeak));
  L := ComposeMove(0, 0, -1);
  If L <> SndLen[SN_MOVE] Then Bad('deplacement simple : ' + IStr(L));
  Verdict('sons (' + IStr(NSnd) + ' sons, rafle, promotion, air de fin)');

  { TEST2 : clavier }
  PadOk := 0; NewGame;
  If (SelC <> 42) Or (Turn <> SW) Then Bad('depart : curseur ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If SelC <> 43 Then Bad('fleche droite : ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_LEFT, 0);
  Key(KC_VIRTUALKEY, VK_UP, 0);
  If SelC <> 34 Then Bad('fleche haut : ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_DOWN, 0);
  If SelC <> 42 Then Bad('fleche bas : ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If Sel <> 42 Then Bad('Entree n''a pas choisi le pion 42');
  If (SelC <> 33) And (SelC <> 35) Then Bad('curseur pas sur une arrivee : ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_TAB, 0);
  If (SelC <> 33) And (SelC <> 35) Then Bad('Tab : arrivee suivante ' + IStr(SelC));
  Key(KC_VIRTUALKEY, VK_ESC, 0);
  If Sel <> -1 Then Bad('Echap');
  SelC := 42;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  S0 := SndCount; E := SelC;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If (NHist <> 1) Or (Bd[42] <> 0) Or (Bd[E] <> WMan) Or (Turn <> SR) Then Bad('Entree n''a pas joue');
  If (SndCount <> S0 + 1) Or (LastCaps <> 0) Then Bad('son du deplacement');
  If Thinking <> CpuWait Then Bad('attente de l''ordinateur : ' + IStr(Thinking));
  Ticks(CpuWait);
  If NHist <> 2 Then Bad('l''ordinateur n''a pas joue apres ' + IStr(CpuWait) + ' tics');
  Key(KC_CTRL Or KC_CHAR, 0, 26);
  If (NHist <> 0) Or (Bd[42] <> WMan) Or (Turn <> SW) Then Bad('Ctrl+Z');
  D0 := DenyN;
  SelC := 56;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If DenyN <> D0 + 1 Then Bad('pion bloque accepte');
  Verdict('clavier (fleches, Entree, Tab, Echap, Ctrl+Z, coup de l''ordinateur apres 0,6 s)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  NewGame;
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 43 Then Bad('croix droite : ' + IStr(SelC));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 43 Then Bad('repetition trop tot : ' + IStr(SelC));
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 44 Then Bad('premiere repetition (300 ms) : ' + IStr(SelC));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 45 Then Bad('repetition (150 ms) : ' + IStr(SelC));
  Pad(0, -1, 0, 0);
  Pad(0, 7, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 36 Then Bad('diagonale haut-gauche : ' + IStr(SelC));
  Pad(0, 5, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 43 Then Bad('diagonale bas-gauche : ' + IStr(SelC));
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If SelC <> 42 Then Bad('stick gauche : ' + IStr(SelC));
  Pad(0, -1, 0, 30000); Pad(0, -1, 0, 0);
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If SelC <> 42 Then Bad('stick haut puis bas : ' + IStr(SelC));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If SelC <> 42 Then Bad('zone morte du stick : ' + IStr(SelC));
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If (SelC <> 44) Then Bad('X : pion jouable suivant ' + IStr(SelC));
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Sel <> 44) Or ((SelC <> 35) And (SelC <> 37)) Then Bad('A : choix du pion 44 (' + IStr(Sel) + ', ' + IStr(SelC) + ')');
  Pad(GB_B, -1, 0, 0); Pad(0, -1, 0, 0);
  If Sel <> -1 Then Bad('B n''a pas annule le choix');
  SelC := 44;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  E := SelC;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NHist <> 1) Or (Bd[E] <> WMan) Then Bad('A n''a pas joue');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If NHist <> 1 Then Bad('A a joue pendant le tour de l''ordinateur');
  Ticks(CpuWait);
  Pad(GB_Y, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NHist <> 0) Or (Bd[44] <> WMan) Then Bad('Y n''a pas annule');
  { rafle de trois prises qui finit en dame, a la manette }
  Empty;
  Bd[51] := WMan; Bd[44] := RMan; Bd[28] := RMan; Bd[10] := RMan; Bd[7] := RMan;
  Sel := -1; Gen(Bd, 0, SW);
  SelC := 51;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Sel <> 51) Or (SelC <> 1) Then Bad('rafle : choix (' + IStr(Sel) + ', curseur ' + IStr(SelC) + ')');
  S0 := SndCount;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Bd[1] <> WKing) Or (Bd[44] <> 0) Or (Bd[28] <> 0) Or (Bd[10] <> 0) Or (Bd[51] <> 0) Then Bad('rafle non jouee');
  If (SndCount <> S0 + 1) Or (LastCaps <> 3) Or (LastKing <> 1) Then
    Bad('son de la rafle : ' + IStr(LastCaps) + ' prises, dame ' + IStr(LastKing));
  ComLog('  rafle 51x37x19x1 (dame) : son de ' + IStr(LastSndLen * 1000 Div SndRate) + ' ms');
  Pad(GB_MENU, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NHist <> 0) Or (Bd[42] <> WMan) Or (Over <> 0) Then Bad('Start : nouvelle partie');
  D0 := DenyN; Turn := SR;
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If DenyN <> D0 + 1 Then Bad('X pendant le tour de l''ordinateur non refuse');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Demo <> 0) Or (NHist <> 0) Then Bad('A n''a pas arrete la demonstration (ou a joue)');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  { fin de partie a la manette : pas de boite, A rejoue }
  Empty;
  Bd[44] := WMan; Bd[35] := RMan;
  Gen(Bd, 0, SW);
  SelC := 44; Sel := -1;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Over <> 1 Then Bad('fin de partie non vue');
  If LastSnd <> SN_WIN Then Bad('air de victoire');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Over <> 0) Or (Bd[42] <> WMan) Then Bad('A en fin de partie : nouvelle partie');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, Start, Affichage, rafle, fin)');

  { TEST4 : demonstration (minuterie simulee, deux niveaux) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  For N0 := 0 To 1 Do
  Begin
    T := DemoGame(N0, Moves, Caps, Kings, Gap, Mute);
    ComLog('  niveau ' + IStr(N0) + ' : ' + IStr(Moves) + ' coups, ' + IStr(Caps) + ' prises, ' + IStr(Kings) +
           ' dames, ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) + ' s), plus court ecart ' + IStr(Gap) +
           ' tics ; ' + Msg);
    If Over = 0 Then Bad('niveau ' + IStr(N0) + ' : partie non finie');
    If Moves < 10 Then Bad('trop peu de coups');
    If Gap <> DemoWaitMove Then Bad('ecart entre deux coups : ' + IStr(Gap) + ' tics');
    If Mute <> 0 Then Bad(IStr(Mute) + ' coups sans son');
    If Caps = 0 Then Bad('aucune prise entendue');
    If DemoWait <> DemoWaitGame Then Bad('attente avant la partie suivante');
    Ticks(DemoWaitGame);
    If (Over <> 0) Or (NHist <> 0) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
    Ticks(DemoWaitMove);
    If NHist <> 1 Then Bad('premier coup de la partie suivante');
  End;
  Key(KC_CHAR, 0, Ord('x'));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (NHist <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_HARD);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  If Level <> 2 Then Bad('la commande du menu n''a pas suivi');
  Level := 1;
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Key(KC_CHAR, 0, Ord('d'));
  If Demo <> 1 Then Bad('touche D');
  Command(CM_DEMO);
  Verdict('demonstration (2 parties completes, 0,8 s par coup, reprise, arret)');

  { TEST5 : reglages (CHECKERS.INI) et sons de fin de partie }
  IniLine('Son=0'); IniLine('Niveau=2'); IniLine('Mode=1'); IniLine('RougesCommencent=1'); IniLine('NumManette=3');
  IniLine('Manette=0');
  If (SoundOn <> 0) Or (Level <> 2) Or (Mode <> 1) Or (CpuFirst <> 1) Or (PadIdx <> 2) Or (PadUse <> 0) Then
    Bad('lecture des reglages');
  IniLine('niveau=9'); IniLine('Son=x');
  If (Level <> 2) Or (SoundOn <> 0) Then Bad('reglage invalide accepte');
  SoundOn := 1; Level := 1; Mode := 0; CpuFirst := 0; PadIdx := 0;
  If (EndSnd(SW) <> SN_WIN) Or (EndSnd(SR) <> SN_LOSE) Or (EndSnd(0) <> SN_DRAW) Then Bad('air de fin selon le gagnant');
  { les rouges prennent le dernier pion blanc : defaite }
  Empty;
  Bd[35] := WMan; Bd[26] := RMan;
  Turn := SR; Gen(Bd, 0, SR);
  K := -1;
  For E := 0 To GN[0] - 1 Do If (MFrom(0, E) = 26) And (MTo(0, E) = 44) Then K := E;
  If K < 0 Then Bad('prise 26x44 introuvable')
  Else
  Begin
    Play(K);
    If Over <> 1 Then Bad('fin de partie (defaite) non vue');
    If LastSnd <> SN_LOSE Then Bad('son de defaite');
    If LastSndLen < SndLen[SN_CAP] + SndLen[SN_LOSE] Then Bad('air de fin absent du coup');
  End;
  { 40 coups chacun sans prise ni pion avance : nulle }
  Empty;
  Bd[1] := RKing; Bd[62] := WKing;
  NoProg := 79; Turn := SW; Gen(Bd, 0, SW);
  Play(0);
  If (Over <> 1) Or (LastSnd <> SN_DRAW) Then Bad('nulle : son ' + IStr(LastSnd));
  Verdict('reglages (CHECKERS.INI) et sons de fin de partie');

  ComLog('CHECKERS /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

Var
  Fl, H0, H1, H2, H3, Dis, ScrW, ScrH, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; Demo := 0; Mode := 0; Level := 1; CpuFirst := 0; Over := 1; Thinking := 0; Sel := -1;
  Client := 0; Frame := 0; SelC := 42; DemoWait := 0; DemoGames := 0; SndPend := 0;
  Online := 0; NetGame := 0; NetMod := 0; NetH := 0; InDlg := 0; NetPLen := -1; NetNo := 0; MyP := SW;
  OppName := '';
  TestMode := 0; SoundOn := 1; MdmFn := 0; MixCur := 0; DenyN := 0; LastSnd := -1; SndCount := 0;
  LastSndLen := 0; LastSndPeak := 0; LastCaps := 0; LastKing := 0;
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
  Dummy := WinRegisterClass(Hab, Z('CHECKERS'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CHECKERS'), Z2('Dames'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le coup' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_CPUFIRST, 'Les rouges ~commencent');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, MIA_CHECKED, CM_VSCPU, '~Contre l''ordinateur');
  MItem(MIS_TEXT, 0, CM_TWO, '~Deux joueurs');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, MIA_CHECKED, CM_MEDIUM, '~Moyen');
  MItem(MIS_TEXT, 0, CM_HARD, 'Di~fficile');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'mons~tration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 16);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Dames');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - Fw) Div 2; Y := (ScrH - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SetMarks;
  SetTitle;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TickMs);
  Dummy := WinStartTimer(Hab, Client, 2, 100);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
