{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HEX2048 - jeu de 2048 sur une grille hexagonale pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program HEX2048;

{$R-,S-,I-}

{ Compilation : OS2PC HEX2048.PAS   (produit HEX2048.EXE)

  Portage vers OS/2-0 du prototype HEX2048.PAS du depot 7iles (Turbo
  Pascal et BGI, touches Q W E A S D) : fenetre de Presentation Manager
  avec menus, souris, panneau du pointage, rose des directions, barre
  d'etat et apparence d'OS/2.

  But : en faisant glisser toutes les tuiles dans une des six directions
  de la grille hexagonale (19 cases, 3-4-5-4-3), reunir deux tuiles de
  meme valeur pour qu'elles fusionnent (2 + 2 = 4, 4 + 4 = 8...) et
  atteindre la tuile 2048. Chaque glissement ajoute une tuile (2, parfois
  4) ; la partie finit quand plus rien ne peut bouger. Le pointage
  augmente de la valeur de chaque fusion.

  Clavier : Q (haut gauche), W (haut), E (haut droite), A (bas gauche),
  S (bas), D (bas droite), comme le prototype ; aussi 7 8 9 1 2 3 du pave
  numerique, Debut, Pg prec, Fin, Pg suiv et les fleches haut et bas.
  Ctrl+Z (annuler le dernier glissement), F2 ou R (nouvelle partie), F1
  (regles), M (demonstration). Souris : cliquer sur le plateau du cote ou
  glisser les tuiles, ou sur la rose des directions.
  Parametres : /SEED:n (hasard reproductible, pour les essais) ; /AUTO
  (demarre en mode Demonstration) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 190). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello et Hockey : sans elle, ou sans carte son, le jeu reste muet et
  rien n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : notes en onde triangulaire et bruit,
  additionnees dans un accumulateur puis ramenees sur 8 bits (AccTone,
  AccBake). Glissement : un souffle bref (bruit et note grave qui
  descend) ; fusion : une note claire, d'autant plus aigue que la tuile
  obtenue est forte (gamme pentatonique, de 4 a 8192) ; nouvelle tuile :
  un petit "pop" aigu ; tuile 2048 atteinte : fanfare ; partie perdue :
  cinq notes qui descendent ; glissement impossible : deux notes douces ;
  annulation : une note qui monte. Un glissement est assemble dans un
  tampon (ComposeMove : souffle, fusions en cascade toutes les 45 ms -
  les quatre plus fortes -, nouvelle tuile, puis la fanfare ou la fin) ;
  comme MDM lit le son la ou il est, deux tampons servent a tour de role.
  Partie -> Sons coupe ou remet les sons (sans sons, un glissement
  impossible fait le bip de WinAlarm, comme avant).

  Manette de jeu (demande 190, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees
  par nom (GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu
  Manette est grise (sauf "Etat de la manette..."). GpPoll est appele a
  chaque tic de la minuterie (50 ms) ; PadDir traduit l'etat lu en une des
  six directions de la grille (les cotes de l'hexagone n'ont ni gauche ni
  droite pure) :
    croix ou chapeau : haut = haut (W), bas = bas (S), diagonales =
      haut gauche (Q), haut droite (E), bas gauche (A), bas droite (D) ;
      gauche ou droite seule ne glisse pas (la barre d'etat demande d'y
      ajouter haut ou bas) ;
    gachettes : LB = haut gauche, RB = haut droite, LT = bas gauche,
      RT = bas droite (le cote gauche de la manette pour les directions
      de gauche, le haut pour celles du haut) ;
    stick gauche : six secteurs de 60 degres, comme un clic sur le
      plateau.
  Une direction doit rester la meme deux tics (100 ms) avant de glisser,
  pour qu'une diagonale de la croix ne parte pas en haut ou en bas, et ne
  glisse qu'une fois : il faut revenir au repos pour glisser de nouveau.
  B annule le dernier glissement, Start (Menu) commence une nouvelle
  partie, Affichage (View) lance la demonstration ; apres la fin, A
  commence une nouvelle partie. Avec la manette, la fin de partie et la
  tuile 2048 ne passent pas par une boite de message (que la manette ne
  pourrait pas fermer) : la barre d'etat les annonce. Vibrations (option) :
  glissement impossible, tuile 2048, partie perdue.

  Demonstration (demande 190, Partie -> Demonstration, ou M) :
  l'ordinateur joue seul, un glissement toutes les 0,4 s (8 tics de 50 ms
  de la minuterie : PM n'est jamais bloque), avec les sons. Il essaie les
  six directions et garde celle dont la grille obtenue vaut le plus
  (EvalGrid) : cases vides, grosses tuiles rassemblees vers le coin du
  bas (poids qui decroissent avec la distance a ce coin, carre du
  logarithme de la tuile), voisines egales (fusions a venir) et ecarts
  entre voisines (monotonie), plus les points du glissement. Elle depasse
  2048 presque a chaque partie ; une partie finie, la suivante commence
  4 s plus tard. Un clic, une touche, un bouton ou une direction de la
  manette, ou une commande du menu Partie arrete la demonstration : une
  nouvelle partie attend le joueur. Le titre de la fenetre devient
  "Hex 2048 - Demonstration" et la barre d'etat le rappelle.

  Reglages : HEX2048.INI, a cote de HEX2048.EXE (sons, manette,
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
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_UP = $16; VK_DOWN = $18;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_UNDO = 102; CM_QUIT = 104; CM_DEMO = 105; CM_SOUND = 106;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, seuils du stick et des gachettes }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000; PadTrig = 100;    { gachettes : 0 a 255 }
  PadSettle = 2;                 { une direction doit tenir 2 tics (100 ms) }
  { minuterie : 50 ms ; demonstration : un glissement tous les 8 tics }
  TickMs = 50; FlashTics = 3; DemoWaitMove = 8; DemoWaitGame = 80;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025;
  SN_SLIDE = 0; SN_NEW = 1; SN_DENY = 2; SN_UNDO = 3; SN_2048 = 4; SN_LOSE = 5; SN_MERGE = 6;
  NMerge = 12; NSnd = 18;
  AccMax = 20000; MixMax = 26000;
  NC = 19;                          { cases de la grille }
  { disposition (zone client, Y vers le bas) }
  HR = 36;                          { rayon d'un hexagone (centre - sommet) }
  HH = 31;                          { demi-hauteur (rayon * racine de 3 / 2) }
  GXLeft = 10; GYTop = 12;          { cadre du plateau (320 x 342) }
  BX = 170; BY = 183;               { centre du plateau }
  PnX = 346; PW = 180;
  PadX = 436; PadY = 196;           { centre de la rose des directions }
  CWant = 536; CHWant = 386;
  { directions : 0 haut gauche (Q), 1 haut (W), 2 haut droite (E),
    3 bas gauche (A), 4 bas (S), 5 bas droite (D) }
  DQ : Array[0..5] Of LongInt = (-1, 0, 1, -1, 0, 1);
  DR : Array[0..5] Of LongInt = (0, -1, -1, 1, 1, 0);
  { notes des fusions (Hz) : tuile 4, 8, 16... 8192 }
  MergeHz : Array[0..NMerge - 1] Of LongInt = (392, 440, 523, 587, 659, 784, 880, 1047, 1175, 1319, 1568, 1760);

Type
  TGrid = Array[0..NC - 1] Of LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  CQ, CR : Array[0..NC - 1] Of LongInt;  { coordonnees axiales des cases }
  NB : Array[0..NC * 6 - 1] Of LongInt;  { voisine de chaque case dans chaque direction (-1 : bord) }
  Wt : Array[0..NC - 1] Of LongInt;      { poids des cases pour la demonstration }
  V, Shown, UndoV : TGrid;
  Score, Best, UndoScore, CanUndo, Over, Won, Moves, Seed, PopC, Flash : LongInt;
  LScore, LBest : LongInt;
  Demo, DemoWait, Modal, TestMode, DenyN, LastAfter : LongInt;
  MergeN : LongInt;                       { fusions du dernier glissement }
  MergeV : Array[0..9] Of LongInt;
  Msg, LMsg : String;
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

{ logarithme en base 2 d'une tuile (2 -> 1, 2048 -> 11) }
Function Lg2(T : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While T > 1 Do
  Begin
    T := T Shr 1;
    Inc(N);
  End;
  Lg2 := N;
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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), joues par MDM         }
{ ==================================================================== }

Var
  SndBuf : Array[0..79999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, MixCur, NoiseR, LastSndLen, LastSndPeak : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  Mix : Array[0..MixMax - 1] Of LongInt; { assemblage d'un glissement }
  MixOut : Array[0..2 * MixMax - 1] Of Byte;  { deux tampons joues a tour de role }
  MixAt : Array[0..7] Of LongInt;        { debut de chaque morceau du dernier assemblage }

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
Var K, F : LongInt;
Begin
  NSndBuf := 0; NoiseR := 2048;
  { glissement : souffle (bruit) et note grave qui descend }
  AccClear(110);
  AccTone(0, 100, 0, 0, 24, 2);
  AccTone(0, 100, 270, 150, 50, 0);
  AccBake(SN_SLIDE);
  { nouvelle tuile : petit pop aigu }
  AccClear(65);
  AccTone(0, 8, 0, 0, 22, 2);
  AccTone(0, 60, 1320, 1760, 55, 0);
  AccBake(SN_NEW);
  { glissement impossible : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
  { annulation : une note qui monte }
  AccClear(170);
  AccTone(0, 160, 330, 660, 60, 0);
  AccBake(SN_UNDO);
  { tuile 2048 : fanfare (do mi sol do, sol, accord de do) }
  AccClear(1350);
  AccTone(0, 120, 523, 523, 65, 1);
  AccTone(125, 120, 659, 659, 65, 1);
  AccTone(250, 120, 784, 784, 65, 1);
  AccTone(375, 160, 1047, 1047, 65, 1);
  AccTone(540, 110, 784, 784, 60, 1);
  AccTone(655, 680, 1047, 1047, 55, 1);
  AccTone(655, 680, 1319, 1319, 30, 1);
  AccTone(655, 680, 784, 784, 30, 1);
  AccBake(SN_2048);
  { partie perdue : cinq notes qui descendent, la derniere tenue }
  AccClear(1650);
  AccTone(0, 210, 494, 494, 65, 1);
  AccTone(220, 210, 440, 440, 65, 1);
  AccTone(440, 210, 392, 392, 65, 1);
  AccTone(660, 240, 330, 330, 65, 1);
  AccTone(910, 700, 262, 262, 70, 1);
  AccTone(910, 700, 196, 196, 35, 1);
  AccBake(SN_LOSE);
  { fusions : note claire et son octave, plus aigue pour une plus forte tuile }
  For K := 0 To NMerge - 1 Do
  Begin
    F := MergeHz[K];
    AccClear(160);
    AccTone(0, 10, 0, 0, 25, 2);
    AccTone(0, 150, F, F, 70, 0);
    AccTone(0, 110, 2 * F, 2 * F, 25, 0);
    AccBake(SN_MERGE + K);
  End;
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

Procedure PlaySnd(N : LongInt);
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ son de fusion d'une tuile de valeur T }
Function MergeSnd(T : LongInt) : LongInt;
Begin
  MergeSnd := SN_MERGE + MaxL(0, MinL(Lg2(T) - 2, NMerge - 1));
End;

{ ajoute le son N a l'assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ un glissement : souffle, fusions (MergeN, MergeV : les quatre plus
  fortes, par valeur croissante, toutes les 45 ms), nouvelle tuile, puis
  le son After (2048 ou fin de partie ; -1 : aucun). Rend la longueur et
  laisse le resultat dans le tampon MixCur ; MixAt garde le debut de
  chaque morceau (0 souffle, 1 a 4 fusions, 5 tuile, 6 After) }
Function ComposeMove(After : LongInt) : LongInt;
Var K, J, T, G, E, A, Tp, Tot, V, Base, Pk, NM : LongInt; Mv : Array[0..9] Of LongInt;
Begin
  NM := MinL(MergeN, 10);
  For K := 0 To NM - 1 Do Mv[K] := MergeV[K];
  { tri croissant (dix valeurs au plus) }
  For K := 1 To NM - 1 Do
    For J := NM - 1 DownTo K Do
      If Mv[J - 1] > Mv[J] Then
      Begin
        V := Mv[J - 1]; Mv[J - 1] := Mv[J]; Mv[J] := V;
      End;
  If NM > 4 Then
  Begin
    For K := 0 To 3 Do Mv[K] := Mv[NM - 4 + K];
    NM := 4;
  End;
  T := SndRate * 40 Div 1000; G := SndRate * 45 Div 1000;
  E := SndLen[SN_SLIDE];
  If NM > 0 Then E := MaxL(E, T + (NM - 1) * G + SndLen[SN_MERGE]);
  Tp := MaxL(SndRate * 110 Div 1000, T + NM * G);
  E := MaxL(E, Tp + SndLen[SN_NEW]);
  A := 0; Tot := E;
  If After >= 0 Then
  Begin
    A := E + SndRate * 60 Div 1000;
    Tot := A + SndLen[After];
  End;
  If Tot > MixMax Then Tot := MixMax;
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  For K := 0 To 7 Do MixAt[K] := -1;
  AddSnd(SN_SLIDE, 0, Tot); MixAt[0] := 0;
  For K := 0 To NM - 1 Do
  Begin
    AddSnd(MergeSnd(Mv[K]), T + K * G, Tot);
    MixAt[1 + K] := T + K * G;
  End;
  AddSnd(SN_NEW, Tp, Tot); MixAt[5] := Tp;
  If After >= 0 Then
  Begin
    AddSnd(After, A, Tot);
    MixAt[6] := A;
  End;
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

Procedure PlayMove(After : LongInt);
Var L : LongInt;
Begin
  If (TestMode = 0) And ((SoundOn = 0) Or (MdmFn = 0)) Then Exit;
  L := ComposeMove(After);
  If TestMode <> 0 Then Exit;
  Dummy := MdmPlay(LongInt(@MixOut[MixCur * MixMax]), L, SndRate, 8, 1);
  MixCur := 1 - MixCur;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
  PadDirPrev, PadCnt, PadFired : LongInt;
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

{ ==================================================================== }
{ Grille hexagonale (coordonnees axiales q, r ; |q|, |r|, |q+r| <= 2)   }
{ ==================================================================== }

Function CellAt(Q, R : LongInt) : LongInt;
Var K : LongInt;
Begin
  CellAt := -1;
  For K := 0 To NC - 1 Do
    If (CQ[K] = Q) And (CR[K] = R) Then CellAt := K;
End;

{ cases, voisines et poids de la demonstration (gradient vers le coin du
  bas, q = 0, r = 2 : distance hexagonale 0 a 4, poids (5 - d) au carre) }
Procedure InitCells;
Var Q, R, N, K, D : LongInt;
Begin
  N := 0;
  For Q := -2 To 2 Do
    For R := -2 To 2 Do
      If Abs(Q + R) <= 2 Then
      Begin
        CQ[N] := Q; CR[N] := R;
        Inc(N);
      End;
  For K := 0 To NC - 1 Do
  Begin
    For D := 0 To 5 Do NB[K * 6 + D] := CellAt(CQ[K] + DQ[D], CR[K] + DR[D]);
    D := (Abs(CQ[K]) + Abs(CR[K] - 2) + Abs(CQ[K] + CR[K] - 2)) Div 2;
    Wt[K] := (5 - D) * (5 - D);
  End;
End;

Function Neighbor(K, D : LongInt) : LongInt;
Begin
  Neighbor := NB[K * 6 + D];
End;

Function CenterX(K : LongInt) : LongInt;
Begin
  CenterX := BX + CQ[K] * 54;
End;

Function CenterY(K : LongInt) : LongInt;
Begin
  CenterY := BY + (2 * CR[K] + CQ[K]) * HH;
End;

Function Empties : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NC - 1 Do If V[K] = 0 Then Inc(N);
  Empties := N;
End;

{ nouvelle tuile (2, ou 4 une fois sur dix) dans une case vide au hasard }
Procedure AddTile;
Var K, N, P : LongInt;
Begin
  N := Empties;
  If N = 0 Then Exit;
  P := Rnd(N);
  For K := 0 To NC - 1 Do
    If V[K] = 0 Then
    Begin
      If P = 0 Then
      Begin
        If Rnd(10) = 0 Then V[K] := 4 Else V[K] := 2;
        PopC := K;
      End;
      Dec(P);
    End;
End;

Function CanMove : Boolean;
Var K, D, N : LongInt;
Begin
  CanMove := True;
  For K := 0 To NC - 1 Do
  Begin
    If V[K] = 0 Then Exit;
    For D := 0 To 5 Do
    Begin
      N := Neighbor(K, D);
      If N >= 0 Then If V[N] = V[K] Then Exit;
    End;
  End;
  CanMove := False;
End;

Function MaxTile : LongInt;
Var K, M : LongInt;
Begin
  M := 0;
  For K := 0 To NC - 1 Do If V[K] > M Then M := V[K];
  MaxTile := M;
End;

{ glisse toutes les tuiles dans la direction D (regles du 2048 : chaque
  tuile ne fusionne qu'une fois par glissement) ; Gain = points gagnes ;
  MergeN, MergeV : les tuiles nees des fusions (pour les sons) }
Function Slide(Var G : TGrid; D : LongInt; Var Gain : LongInt) : Boolean;
Var K, C, N, I, J, Last : LongInt; L, W : Array[0..4] Of LongInt; Moved : Boolean;
Begin
  Moved := False; Gain := 0; MergeN := 0;
  For K := 0 To NC - 1 Do
    If Neighbor(K, D) < 0 Then
    Begin
      { K est au bout de la ligne : on la parcourt a reculons }
      N := 0; C := K;
      While C >= 0 Do
      Begin
        L[N] := C; Inc(N);
        C := Neighbor(C, 5 - D);
      End;
      J := 0; Last := 0;
      For I := 0 To 4 Do W[I] := 0;
      For I := 0 To N - 1 Do
        If G[L[I]] <> 0 Then
        Begin
          If (Last <> 0) And (G[L[I]] = Last) Then
          Begin
            W[J - 1] := Last * 2;
            Gain := Gain + Last * 2;
            If MergeN < 10 Then
            Begin
              MergeV[MergeN] := Last * 2;
              Inc(MergeN);
            End;
            Last := 0;
          End
          Else
          Begin
            W[J] := G[L[I]]; Last := G[L[I]];
            Inc(J);
          End;
        End;
      For I := 0 To N - 1 Do
      Begin
        If G[L[I]] <> W[I] Then Moved := True;
        G[L[I]] := W[I];
      End;
    End;
  Slide := Moved;
End;

{ direction du secteur (six secteurs de 60 degres) ou se trouve (Dx, Dy),
  Dy vers le bas }
Function DirSector(Dx, Dy : LongInt) : LongInt;
Begin
  If Dy < 0 Then
  Begin
    If Abs(Dy) * 1000 > Abs(Dx) * 1732 Then DirSector := 1
    Else If Dx > 0 Then DirSector := 2 Else DirSector := 0;
  End
  Else
  Begin
    If Abs(Dy) * 1000 > Abs(Dx) * 1732 Then DirSector := 4
    Else If Dx > 0 Then DirSector := 5 Else DirSector := 3;
  End;
End;

{ ==================================================================== }
{ Demonstration : choix du glissement                                   }
{ ==================================================================== }

{ valeur d'une grille : cases vides, grosses tuiles vers le coin du bas,
  voisines egales (fusions a venir), ecarts entre voisines (monotonie) }
Function EvalGrid(Var G : TGrid) : LongInt;
Var K, D, N, S, E, A, B : LongInt;
Begin
  S := 0; E := 0;
  For K := 0 To NC - 1 Do
    If G[K] = 0 Then Inc(E)
    Else
    Begin
      A := Lg2(G[K]);
      S := S + A * A * Wt[K];
      { voisines vers le bas (directions 3, 4, 5) : chaque paire une fois }
      For D := 3 To 5 Do
      Begin
        N := NB[K * 6 + D];
        If (N >= 0) And (G[N] <> 0) Then
        Begin
          B := Lg2(G[N]);
          If A = B Then S := S + A * 8 Else S := S - Abs(A - B) * 4;
        End;
      End;
    End;
  EvalGrid := S + E * 60;
End;

{ meilleur glissement (-1 : aucun) : la grille obtenue qui vaut le plus,
  plus les points gagnes }
Function Choose : LongInt;
Var D, Gn, X, Bv, Bd : LongInt; T : TGrid;
Begin
  Bd := -1; Bv := -2000000000;
  For D := 0 To 5 Do
  Begin
    T := V;
    If Slide(T, D, Gn) Then
    Begin
      X := EvalGrid(T) + Gn;
      If X > Bv Then
      Begin
        Bv := X; Bd := D;
      End;
    End;
  End;
  Choose := Bd;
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

{ hexagone a sommets gauche et droit : moitie haute en CTop, basse en CBot }
Procedure HexFill(X, Y, R, H, CTop, CBot : LongInt);
Var Dy, W, C : LongInt;
Begin
  For Dy := -H To H Do
  Begin
    W := R - Abs(Dy) * R Div (2 * H);
    If Dy < 0 Then C := CTop Else C := CBot;
    FBar(X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

Function TileColor(T : LongInt) : LongInt;
Begin
  Case T Of
    0 : TileColor := CLR_PALEGRAY;
    2 : TileColor := CLR_WHITE;
    4 : TileColor := CLR_YELLOW;
    8 : TileColor := CLR_CYAN;
    16 : TileColor := CLR_GREEN;
    32 : TileColor := CLR_PINK;
    64 : TileColor := CLR_RED;
    128 : TileColor := CLR_BLUE;
    256 : TileColor := CLR_DARKCYAN;
    512 : TileColor := CLR_DARKGREEN;
    1024 : TileColor := CLR_DARKPINK;
    2048 : TileColor := CLR_DARKRED;
    4096 : TileColor := CLR_BROWN;
    8192 : TileColor := CLR_DARKBLUE;
  Else
    TileColor := CLR_BLACK;
  End;
End;

Function TxtColor(T : LongInt) : LongInt;
Begin
  If T <= 32 Then TxtColor := CLR_BLACK
  Else If (T = 2048) Or (T >= 8192) Then TxtColor := CLR_YELLOW
  Else TxtColor := CLR_WHITE;
End;

{ case K (Code : valeur, + 1 pendant l'apparition d'une nouvelle tuile) }
Procedure DrawHex(K, Code : LongInt);
Var X, Y, T, N, R, H : LongInt; S : String;
Begin
  X := CenterX(K); Y := CenterY(K);
  T := Code And (Not 1);
  { alveole en creux }
  HexFill(X, Y, HR - 3, HH - 3, CLR_DARKGRAY, CLR_WHITE);
  HexFill(X, Y, HR - 5, HH - 5, CLR_PALEGRAY, CLR_PALEGRAY);
  If T = 0 Then Exit;
  If (Code And 1) <> 0 Then
  Begin
    { nouvelle tuile : d'abord plus petite }
    HexFill(X, Y, HR - 16, HH - 14, CLR_BLACK, CLR_BLACK);
    HexFill(X, Y, HR - 17, HH - 15, TileColor(T), TileColor(T));
    Exit;
  End;
  { tuile en relief }
  R := HR - 4; H := HH - 4;
  HexFill(X + 1, Y + 1, R, H, CLR_BLACK, CLR_BLACK);
  HexFill(X, Y, R, H, CLR_WHITE, CLR_DARKGRAY);
  HexFill(X, Y, R - 2, H - 2, TileColor(T), TileColor(T));
  S := IStr(T); N := Length(S);
  If N <= 3 Then BigText(X - N * 8, Y - 16, S, TxtColor(T), TileColor(T))
  Else OutTxt(X - N * 4, Y - 8, S, TxtColor(T), TileColor(T));
End;

Function CodeOf(K : LongInt) : LongInt;
Begin
  If (K = PopC) And (Flash > 0) Then CodeOf := V[K] + 1 Else CodeOf := V[K];
End;

{ bouton poussoir de PM }
Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ rose des directions : six petits hexagones autour du centre }
Procedure PadXY(D : LongInt; Var X, Y : LongInt);
Begin
  X := PadX + DQ[D] * 35;
  Y := PadY + (2 * DR[D] + DQ[D]) * 20;
End;

Procedure DrawPad;
Var D, X, Y : LongInt;
Begin
  HexFill(PadX, PadY, 18, 15, CLR_DARKGRAY, CLR_WHITE);
  HexFill(PadX, PadY, 16, 13, CLR_DARKBLUE, CLR_DARKBLUE);
  Disc(PadX, PadY, 3, CLR_YELLOW);
  For D := 0 To 5 Do
  Begin
    PadXY(D, X, Y);
    HexFill(X + 1, Y + 1, 18, 15, CLR_BLACK, CLR_BLACK);
    HexFill(X, Y, 18, 15, CLR_WHITE, CLR_DARKGRAY);
    HexFill(X, Y, 16, 13, CLR_PALEGRAY, CLR_PALEGRAY);
    OutTxt(X - 4, Y - 8, Copy('QWEASD', D + 1, 1), CLR_DARKBLUE, CLR_PALEGRAY);
  End;
End;

Procedure DrawDyn(All : Boolean);
Var S : String;
Begin
  If All Or (LScore <> Score) Then
  Begin
    FBar(PnX + 3, GYTop + 66, PnX + PW - 4, GYTop + 98, CLR_WHITE);
    S := IStr(Score);
    BigText(PnX + PW - 8 - Length(S) * 16, GYTop + 66, S, CLR_DARKBLUE, CLR_WHITE);
    LScore := Score;
  End;
  If All Or (LBest <> Best) Then
  Begin
    OutTxt(PnX, GYTop + 108, 'Meilleur : ' + IStr(Best) + '     ', CLR_BLACK, CLR_PALEGRAY);
    LBest := Best;
  End;
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
  LMsg := Msg;
End;

Procedure SyncAll;
Var K, C : LongInt;
Begin
  For K := 0 To NC - 1 Do
  Begin
    C := CodeOf(K);
    If C <> Shown[K] Then
    Begin
      DrawHex(K, C);
      Shown[K] := C;
    End;
  End;
  DrawDyn(False);
  If Msg <> LMsg Then DrawStatus;
End;

Procedure Sync;
Begin
  If Client = 0 Then Exit;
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
  { plateau en creux }
  Edge(GXLeft, GYTop, GXLeft + 319, GYTop + 341, CLR_DARKGRAY, CLR_WHITE);
  Edge(GXLeft + 1, GYTop + 1, GXLeft + 318, GYTop + 340, CLR_BLACK, CLR_PALEGRAY);
  BigText(PnX + (PW - 8 * 16) Div 2, GYTop + 2, 'HEX 2048', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, GYTop + 44, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, GYTop + 62, PnX + PW - 1, GYTop + 102, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, GYTop + 63, PnX + PW - 2, GYTop + 101, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, GYTop + 64, PnX + PW - 3, GYTop + 100, CLR_WHITE);
  DrawPad;
  Button(PnX, GYTop + 266, PW, 28, 'Nouvelle partie');
  Button(PnX, GYTop + 302, PW, 28, 'Annuler');
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, GYTop + 334, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, GYTop + 334, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, GYTop + 334, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  For K := 0 To NC - 1 Do Shown[K] := -1;
  DrawDyn(True);
  DrawStatus;
  SyncAll;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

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
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Hex 2048 - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Hex 2048'));
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure NewGame;
Var K : LongInt;
Begin
  For K := 0 To NC - 1 Do V[K] := 0;
  Score := 0; Over := 0; Won := 0; Moves := 0; CanUndo := 0; Flash := 0; LastAfter := -1;
  AddTile; AddTile;
  PopC := -1;
  If Demo <> 0 Then
  Begin
    DemoWait := DemoWaitMove;
    Msg := 'D' + Chr(130) + 'monstration : l''ordinateur joue (clic ou touche : arr' + Chr(136) + 't).';
  End
  Else If PadReady Then Msg := 'Manette : croix, gachettes ou stick pour glisser ; B : annuler.'
  Else Msg := 'Glissez les tuiles (Q W E A S D ou clic) pour atteindre 2048.';
  Redraw;
End;

{ glissement impossible ou refuse : son doux (ou bip, sans les sons) }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Function DirName(D : LongInt) : String;
Begin
  Case D Of
    0 : DirName := 'en haut ' + Chr(133) + ' gauche';
    1 : DirName := 'en haut';
    2 : DirName := 'en haut ' + Chr(133) + ' droite';
    3 : DirName := 'en bas ' + Chr(133) + ' gauche';
    4 : DirName := 'en bas';
  Else
    DirName := 'en bas ' + Chr(133) + ' droite';
  End;
End;

{ fin de partie : resultat (demonstration : la suivante dans 4 s ;
  manette : pas de boite de message) }
Procedure GameOver;
Var S : String;
Begin
  PadRumble(220, 220, 10);
  S := IStr(Score) + ' points (tuile ' + IStr(MaxTile) + ')';
  If Demo <> 0 Then
  Begin
    Msg := 'D' + Chr(130) + 'monstration finie : ' + S + '. Une autre suit...';
    DemoWait := DemoWaitGame;
    Sync;
    Exit;
  End;
  If PadReady Or (TestMode <> 0) Then
  Begin
    Msg := 'Fin : ' + S + '. A, Start ou F2 : nouvelle partie.';
    Sync;
    Exit;
  End;
  Msg := 'Partie termin' + Chr(130) + 'e : ' + S + '.  F2 : nouvelle partie.';
  Sync;
  S := 'Plus rien ne peut glisser : partie termin' + Chr(130) + 'e.' + Chr(10) + 'Pointage : ' + IStr(Score) +
       ' (plus grande tuile : ' + IStr(MaxTile) + ', ' + IStr(Moves) + ' glissements).' + Chr(10) + Chr(10) +
       'Une nouvelle partie ?';
  If Ask(S, 'Hex 2048', MB_YESNO Or MB_QUERY) = MBID_YES Then NewGame;
End;

Procedure Play(D : LongInt);
Var Gain, After : LongInt;
Begin
  If Over <> 0 Then
  Begin
    Deny;
    Exit;
  End;
  UndoV := V; UndoScore := Score;
  If Not Slide(V, D, Gain) Then
  Begin
    Deny;
    Msg := 'Rien ne peut glisser ' + DirName(D) + '.';
    Sync;
    Exit;
  End;
  CanUndo := 1;
  Score := Score + Gain;
  If Score > Best Then Best := Score;
  Inc(Moves);
  AddTile;
  Flash := FlashTics;
  If Gain > 0 Then Msg := 'Glissement ' + DirName(D) + ' : + ' + IStr(Gain) + ' points.'
  Else Msg := 'Glissement ' + DirName(D) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Msg;
  { son : souffle, fusions, nouvelle tuile, puis la fanfare ou la fin }
  After := -1;
  If Not CanMove Then
  Begin
    Over := 1;
    After := SN_LOSE;
  End
  Else If (Won = 0) And (MaxTile >= 2048) Then After := SN_2048;
  LastAfter := After;
  PlayMove(After);
  Sync;
  If After = SN_2048 Then
  Begin
    Won := 1;
    PadRumble(160, 160, 6);
    If (Demo <> 0) Or PadReady Or (TestMode <> 0) Then
    Begin
      Msg := 'Bravo : la tuile 2048 est atteinte ! La partie continue.';
      If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : tuile 2048 atteinte !';
      Sync;
    End
    Else If Ask('Bravo, vous avez atteint la tuile 2048 !' + Chr(10) + Chr(10) + 'Continuer la partie ?',
                'Hex 2048', MB_YESNO Or MB_QUERY) <> MBID_YES Then NewGame;
  End;
  If Over <> 0 Then GameOver;
End;

Procedure Undo;
Begin
  If CanUndo = 0 Then
  Begin
    Deny;
    Exit;
  End;
  V := UndoV; Score := UndoScore;
  CanUndo := 0; Over := 0; Flash := 0;
  If Moves > 0 Then Dec(Moves);
  PlaySnd(SN_UNDO);
  Msg := 'Dernier glissement annul' + Chr(130) + '.';
  Sync;
End;

{ ==================================================================== }
{ Reglages : HEX2048.INI, a cote de HEX2048.EXE (sinon C:\)             }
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
  IniPath := S + 'HEX2048.INI';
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
  IniPut('[Hex2048]');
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
  If Key = 'SON' Then SoundOn := Ord(X <> 0)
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
{ Demonstration                                                         }
{ ==================================================================== }

{ Partie -> Demonstration : l'ordinateur joue seul }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie pour le joueur }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0; DemoWait := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un glissement de l'ordinateur }
Procedure DemoMove;
Var D : LongInt;
Begin
  D := Choose;
  If D >= 0 Then Play(D);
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
  PadConn := 0; PadPrev := 0; PadDirPrev := -1; PadCnt := 0; PadFired := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquer sur le plateau du c' + Chr(147) + 't' + Chr(130) + ' o' + Chr(151) + ' glisser, ou sur ' +
       'la rose des directions ; boutons Nouvelle partie et Annuler.' + Chr(10) + Chr(10));
  LAdd('Clavier : Q W E (haut gauche, haut, haut droite), A S D (bas gauche, bas, bas droite), 7 8 9 1 2 3 ' +
       'du pav' + Chr(130) + ' num' + Chr(130) + 'rique, Ctrl+Z (annuler), F2 ou R (nouvelle partie), ' +
       'M (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix ou chapeau, haut et bas (haut, bas) et ' +
       'diagonales (les quatre obliques) ; LB haut gauche, RB haut droite, LT bas gauche, RT bas droite ; ');
  LAdd('stick gauche : six secteurs de 60 degr' + Chr(130) + 's. Un glissement par appui. B (annuler), ' +
       'Start (nouvelle partie), Affichage (d' + Chr(130) + 'monstration), A (nouvelle partie apr' + Chr(138) +
       's la fin).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue seul, un glissement toutes les 0,4 s ; ' +
       'une autre partie suit la fin. Un clic, une touche, la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Hex 2048 - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  Case Id Of
    CM_NEW : NewGame;
    CM_UNDO : Undo;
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
      LAdd('' + 'Faites glisser toutes les tuiles dans une des six directions de la grille ' +
           'hexagonale. Deux tuiles de m' + Chr(136) + 'me valeur qui se rencontrent ');
      LAdd('' + 'fusionnent (2 + 2 = 4, 4 + 4 = 8...) et le pointage augmente de la nouvelle ' +
           'valeur. Chaque glissement ajoute une tuile (2, parfois 4). Atteignez 2048 ! ' +
           'La partie finit quand plus rien ne peut glisser.');
      LAdd('' + Chr(10) + Chr(10) + 'Clavier : Q W E (haut gauche, haut, haut droite), A S D (bas gauche, bas, ' +
           'bas droite), ou 7 8 9 1 2 3 du pav' + Chr(130) + ' num' + Chr(130) + 'rique. ' +
           'Souris : cliquer sur le plateau du c' + Chr(147) + 't' + Chr(130) + ' o' + Chr(151));
      LAdd('' + ' glisser, ou sur la rose des directions. ' + 'Ctrl+Z : annuler ; F2 : nouvelle partie.');
      LAdd(Chr(10) + 'Manette, sons et d' + Chr(130) + 'monstration : Aide, Commandes.');
      Dummy := LMsgBox('Hex 2048 - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_KEYS : ShowKeys;
    CM_ABOUT : Dummy := Ask('Hex 2048 pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'HEX2048.PAS de 7iles : le 2048 sur une grille hexagonale de 19 cases ; sons, ' +
                            'manette de jeu et d' + Chr(130) + 'monstration.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos de Hex 2048', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ direction de la manette : 0 a 5, -1 au repos, -2 gauche ou droite
  seule (sans direction sur la grille) ; croix, puis chapeau, puis
  gachettes, puis stick gauche (LY > 0 vers le haut) }
Function PadDir(B, Hat, LX, LY, LT, RT : LongInt) : LongInt;
Var U, Dn, L, R : Boolean;
Begin
  U := (B And GB_UP) <> 0; Dn := (B And GB_DOWN) <> 0;
  L := (B And GB_LEFT) <> 0; R := (B And GB_RIGHT) <> 0;
  If U And Not Dn Then
  Begin
    If L And Not R Then PadDir := 0
    Else If R And Not L Then PadDir := 2
    Else PadDir := 1;
    Exit;
  End;
  If Dn And Not U Then
  Begin
    If L And Not R Then PadDir := 3
    Else If R And Not L Then PadDir := 5
    Else PadDir := 4;
    Exit;
  End;
  If (L And Not R) Or (R And Not L) Then
  Begin
    PadDir := -2;
    Exit;
  End;
  If (Hat >= 0) And (Hat <= 7) Then
  Begin
    Case Hat Of
      0 : PadDir := 1;
      1 : PadDir := 2;
      3 : PadDir := 5;
      4 : PadDir := 4;
      5 : PadDir := 3;
      7 : PadDir := 0;
    Else
      PadDir := -2;
    End;
    Exit;
  End;
  If (B And GB_LB) <> 0 Then PadDir := 0
  Else If (B And GB_RB) <> 0 Then PadDir := 2
  Else If LT > PadTrig Then PadDir := 3
  Else If RT > PadTrig Then PadDir := 5
  Else If (Abs(LX) > PadStick) Or (Abs(LY) > PadStick) Then PadDir := DirSector(LX, -LY)
  Else PadDir := -1;
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY,
  gachettes LT, RT) -> glissements et commandes ; appele a chaque tic par
  PadPoll (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY, LT, RT : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := PadDir(B, Hat, LX, LY, LT, RT);
  { demonstration : un bouton ou une direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir <> -1) And (PadDirPrev = -1)) Then
    Begin
      StopDemo;
      PadFired := Ord(Dir <> -1); PadCnt := 0;
    End;
    PadDirPrev := Dir;
    Exit;
  End;
  { direction : tenue PadSettle tics, un seul glissement par appui }
  If Dir = -1 Then
  Begin
    PadFired := 0; PadCnt := 0;
  End
  Else If PadFired = 0 Then
  Begin
    If Dir = PadDirPrev Then Inc(PadCnt) Else PadCnt := 1;
    If (Dir >= 0) And (PadCnt >= PadSettle) Then
    Begin
      PadFired := 1;
      Play(Dir);
    End
    Else If (Dir = -2) And (PadCnt = PadSettle) Then
    Begin
      Msg := 'Gauche ou droite seule : ajoutez haut ou bas (ou LB, RB, LT, RT).';
      Sync;
    End;
  End;
  PadDirPrev := Dir;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then NewGame
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If ((Nw And GB_A) <> 0) And (Over <> 0) Then NewGame
  Else If (Nw And GB_B) <> 0 Then Undo;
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
    PadConn := Cn; PadDirPrev := -1; PadCnt := 0; PadFired := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3], GpSt[6], GpSt[7]);
End;

{ tic de la minuterie (50 ms) : nouvelle tuile, manette, demonstration ;
  rien tant qu'une boite de message est ouverte }
Procedure Tick;
Begin
  If Modal <> 0 Then Exit;
  If Flash > 0 Then
  Begin
    Dec(Flash);
    If Flash = 0 Then Sync;
  End;
  PadPoll;
  If (Modal <> 0) Or (Demo = 0) Then Exit;
  If DemoWait > 0 Then Dec(DemoWait);
  If DemoWait > 0 Then Exit;
  If Over <> 0 Then NewGame
  Else
  Begin
    DemoWait := DemoWaitMove;
    DemoMove;
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y, D, Px, Py : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= GXLeft) And (X < GXLeft + 320) And (Y >= GYTop) And (Y < GYTop + 342) Then
  Begin
    If Abs(X - BX) + Abs(Y - BY) > 12 Then Play(DirSector(X - BX, Y - BY));
    Exit;
  End;
  For D := 0 To 5 Do
  Begin
    PadXY(D, Px, Py);
    If (Abs(X - Px) <= 16) And (Abs(Y - Py) <= 14) Then
    Begin
      Play(D);
      Exit;
    End;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= GYTop + 266) And (Y < GYTop + 294) Then NewGame
    Else If (Y >= GYTop + 302) And (Y < GYTop + 330) Then Undo;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, P : LongInt;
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
  If ((Fl And KC_CHAR) <> 0) And ((Fl And KC_ALT) = 0) And (Ch > 32) Then
  Begin
    If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 32;
    P := Pos(Chr(Ch), 'QWEASD');
    If P > 0 Then Begin Play(P - 1); Exit; End;
    P := Pos(Chr(Ch), '789123');
    If P > 0 Then Begin Play(P - 1); Exit; End;
    If Ch = Ord('R') Then Begin NewGame; Exit; End;
    If Ch = Ord('M') Then Begin StartDemo; Exit; End;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_HOME Then Begin Play(0); Exit; End;
    If Vk = VK_UP Then Begin Play(1); Exit; End;
    If Vk = VK_PAGEUP Then Begin Play(2); Exit; End;
    If Vk = VK_END Then Begin Play(3); Exit; End;
    If Vk = VK_DOWN Then Begin Play(4); Exit; End;
    If Vk = VK_PAGEDOWN Then Begin Play(5); Exit; End;
  End;
  KeyChar := False;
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
      If Lo16(Mp1) = 1 Then Tick;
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

{ energie moyenne du tampon assemble entre A et B (echantillons) }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base : LongInt;
Begin
  S := 0; Base := MixCur * MixMax;
  If B > LastSndLen Then B := LastSndLen;
  For K := A To B - 1 Do S := S + Abs(MixOut[Base + K] - 128);
  If B > A Then MixEnergy := S Div (B - A) Else MixEnergy := 0;
End;

Procedure Pad(B, Hat, LX, LY, LT, RT : LongInt);
Begin
  PadApply(B, Hat, LX, LY, LT, RT);
End;

{ appui tenu deux tics, puis repos }
Procedure PadPress(B, Hat, LX, LY, LT, RT : LongInt);
Begin
  Pad(B, Hat, LX, LY, LT, RT); Pad(B, Hat, LX, LY, LT, RT);
  Pad(0, -1, 0, 0, 0, 0);
End;

{ un tic de minuterie sans fenetre }
Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Procedure ClearGrid;
Var K : LongInt;
Begin
  For K := 0 To NC - 1 Do V[K] := 0;
  Over := 0; Won := 0; Score := 0; Moves := 0; CanUndo := 0;
End;

Procedure SetCell(Q, R, X : LongInt);
Begin
  V[CellAt(Q, R)] := X;
End;

Function GetCell(Q, R : LongInt) : LongInt;
Begin
  GetCell := V[CellAt(Q, R)];
End;

Function Tiles : LongInt;
Begin
  Tiles := NC - Empties;
End;

{ partie de demonstration complete ; rend le nombre de tics }
Function DemoGame(Var Mv, Gap, Snd, W2048 : LongInt) : LongInt;
Var T, M0, Last : LongInt;
Begin
  Demo := 0; StartDemo;
  T := 0; Mv := 0; Gap := -1; Last := 0; Snd := 0; W2048 := 0;
  While (Over = 0) And (T < 200000) Do
  Begin
    M0 := Moves;
    Tick; Inc(T);
    If Moves <> M0 Then
    Begin
      If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Mv);
      If LastSndPeak < 20 Then Inc(Snd);
      If LastAfter = SN_2048 Then Inc(W2048);
    End;
  End;
  DemoGame := T;
End;

Procedure RunTests;
Var K, D, L, E, T, Mv, Gap, Sd, W2, S0, Tq, Tr, Tot, Big : LongInt; Ks1, Ks2 : String;
Begin
  Ks1 := 'qweasd'; Ks2 := '789123';
  TOk := 0; TBad := 0; TN := 0;
  ComLog('HEX2048 /TEST : Hex 2048 (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1;
  InitCells;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; assemblage d'un glissement }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes glissement ' + IStr(SndPeak(SN_SLIDE)) + ', tuile ' +
         IStr(SndPeak(SN_NEW)) + ', fusion ' + IStr(SndPeak(SN_MERGE)) + ', refus ' + IStr(SndPeak(SN_DENY)) +
         ', 2048 ' + IStr(SndPeak(SN_2048)) + ', fin ' + IStr(SndPeak(SN_LOSE)));
  If (MergeSnd(4) <> SN_MERGE) Or (MergeSnd(2048) <> SN_MERGE + 9) Or (MergeSnd(65536) <> SN_MERGE + NMerge - 1) Then
    Bad('note des fusions');
  MergeN := 6;
  MergeV[0] := 8; MergeV[1] := 4; MergeV[2] := 64; MergeV[3] := 16; MergeV[4] := 4; MergeV[5] := 32;
  L := ComposeMove(SN_2048);
  If L <> LastSndLen Then Bad('longueur de l''assemblage');
  If L < SndLen[SN_2048] + SndRate * 250 Div 1000 Then Bad('assemblage trop court : ' + IStr(L));
  For K := 1 To 4 Do
  Begin
    E := MixEnergy(MixAt[K], MixAt[K] + SndRate * 30 Div 1000);
    If E < 3 Then Bad('fusion ' + IStr(K) + ' muette (' + IStr(E) + ')');
  End;
  If MixAt[5] < MixAt[4] Then Bad('la nouvelle tuile passe avant les fusions');
  E := MixEnergy(MixAt[5], MixAt[5] + SndLen[SN_NEW]);
  If E < 3 Then Bad('nouvelle tuile muette (' + IStr(E) + ')');
  E := MixEnergy(MixAt[6], L);
  If E < 5 Then Bad('fanfare 2048 muette (' + IStr(E) + ')');
  ComLog('  glissement a 6 fusions (4 jouees : 8 16 32 64) + 2048 : ' + IStr(L) + ' echantillons (' +
         IStr(L * 1000 Div SndRate) + ' ms), crete ' + IStr(LastSndPeak));
  MergeN := 0;
  L := ComposeMove(-1);
  If (MixAt[1] <> -1) Or (L > SndRate * 200 Div 1000) Then Bad('glissement sans fusion : ' + IStr(L));
  Verdict('sons (' + IStr(NSnd) + ' sons, fusions en cascade, nouvelle tuile, fanfare)');

  { TEST2 : regles du glissement et clavier }
  PadOk := 0; PadUse := 0; PadConn := 0; Seed := 99;
  ClearGrid;
  SetCell(0, -2, 2); SetCell(0, -1, 2); SetCell(0, 0, 4); SetCell(0, 2, 4);
  Dummy := Ord(KeyChar(KC_CHAR, Ord('s')));
  If (GetCell(0, 2) <> 8) Or (GetCell(0, 1) <> 4) Or (GetCell(0, 0) <> 0) Then Bad('S : colonne ' +
    IStr(GetCell(0, 2)) + ' ' + IStr(GetCell(0, 1)) + ' ' + IStr(GetCell(0, 0)));
  If (Score <> 12) Or (Moves <> 1) Or (MergeN <> 2) Or (Tiles <> 3) Then
    Bad('S : pointage ' + IStr(Score) + ', fusions ' + IStr(MergeN) + ', tuiles ' + IStr(Tiles));
  Dummy := Ord(KeyChar(KC_CTRL Or KC_CHAR, 26));
  If (GetCell(0, -2) <> 2) Or (GetCell(0, 2) <> 4) Or (Score <> 0) Or (Moves <> 0) Then Bad('Ctrl+Z');
  { une tuile au centre glisse jusqu'au bord dans chaque direction }
  For K := 0 To 17 Do
  Begin
    ClearGrid;
    SetCell(0, 0, 2);
    D := K Mod 6;
    Case K Div 6 Of
      0 : Dummy := Ord(KeyChar(KC_CHAR, Ord(Ks1[D + 1])));
      1 : Dummy := Ord(KeyChar(KC_CHAR, Ord(Ks2[D + 1])));
    Else
      Case D Of
        0 : Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_HOME Shl 16));
        1 : Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_UP Shl 16));
        2 : Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_PAGEUP Shl 16));
        3 : Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_END Shl 16));
        4 : Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_DOWN Shl 16));
      Else
        Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_PAGEDOWN Shl 16));
      End;
    End;
    Tq := 2 * DQ[D]; Tr := 2 * DR[D];
    { (la nouvelle tuile peut tomber au centre, libere) }
    If (GetCell(Tq, Tr) <> 2) Or (Tiles <> 2) Or (Moves <> 1) Then
      Bad('touche ' + IStr(K) + ' : direction ' + IStr(D) + ' mal suivie');
  End;
  { glissement impossible : refuse, sans tuile ajoutee }
  ClearGrid; SetCell(0, 2, 2); S0 := DenyN;
  Dummy := Ord(KeyChar(KC_CHAR, Ord('s')));
  If (DenyN <> S0 + 1) Or (Moves <> 0) Or (Tiles <> 1) Then Bad('glissement impossible accepte');
  Verdict('regles et clavier (fusions, annulation, 18 touches de direction, refus)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadDirPrev := -1; PadCnt := 0; PadFired := 0;
  { correspondance des directions }
  If PadDir(GB_UP, -1, 0, 0, 0, 0) <> 1 Then Bad('croix haut');
  If PadDir(GB_DOWN, -1, 0, 0, 0, 0) <> 4 Then Bad('croix bas');
  If PadDir(GB_UP Or GB_LEFT, -1, 0, 0, 0, 0) <> 0 Then Bad('croix haut gauche');
  If PadDir(GB_UP Or GB_RIGHT, -1, 0, 0, 0, 0) <> 2 Then Bad('croix haut droite');
  If PadDir(GB_DOWN Or GB_LEFT, -1, 0, 0, 0, 0) <> 3 Then Bad('croix bas gauche');
  If PadDir(GB_DOWN Or GB_RIGHT, -1, 0, 0, 0, 0) <> 5 Then Bad('croix bas droite');
  If (PadDir(GB_LEFT, -1, 0, 0, 0, 0) <> -2) Or (PadDir(GB_RIGHT, -1, 0, 0, 0, 0) <> -2) Then Bad('croix gauche seule');
  If (PadDir(0, 0, 0, 0, 0, 0) <> 1) Or (PadDir(0, 1, 0, 0, 0, 0) <> 2) Or (PadDir(0, 2, 0, 0, 0, 0) <> -2) Or
     (PadDir(0, 3, 0, 0, 0, 0) <> 5) Or (PadDir(0, 4, 0, 0, 0, 0) <> 4) Or (PadDir(0, 5, 0, 0, 0, 0) <> 3) Or
     (PadDir(0, 6, 0, 0, 0, 0) <> -2) Or (PadDir(0, 7, 0, 0, 0, 0) <> 0) Then Bad('chapeau');
  If (PadDir(GB_LB, -1, 0, 0, 0, 0) <> 0) Or (PadDir(GB_RB, -1, 0, 0, 0, 0) <> 2) Or
     (PadDir(0, -1, 0, 0, 200, 0) <> 3) Or (PadDir(0, -1, 0, 0, 0, 200) <> 5) Then Bad('gachettes');
  If PadDir(0, -1, 0, 0, 60, 60) <> -1 Then Bad('gachettes a peine enfoncees');
  If (PadDir(0, -1, 0, 30000, 0, 0) <> 1) Or (PadDir(0, -1, 0, -30000, 0, 0) <> 4) Or
     (PadDir(0, -1, 30000, 10000, 0, 0) <> 2) Or (PadDir(0, -1, -30000, 10000, 0, 0) <> 0) Or
     (PadDir(0, -1, 30000, -10000, 0, 0) <> 5) Or (PadDir(0, -1, -30000, -10000, 0, 0) <> 3) Then Bad('stick');
  If PadDir(0, -1, 5000, -5000, 0, 0) <> -1 Then Bad('zone morte du stick');
  { une direction tenue : un seul glissement, apres deux tics }
  ClearGrid; SetCell(0, 0, 2);
  Pad(GB_UP, -1, 0, 0, 0, 0);
  If Moves <> 0 Then Bad('glissement des le premier tic');
  Pad(GB_UP, -1, 0, 0, 0, 0);
  If (Moves <> 1) Or (GetCell(0, -2) <> 2) Then Bad('croix haut : pas de glissement');
  For K := 1 To 10 Do Pad(GB_UP, -1, 0, 0, 0, 0);
  If Moves <> 1 Then Bad('direction tenue : glissements repetes');
  Pad(0, -1, 0, 0, 0, 0);
  { une diagonale qui commence par haut ne glisse pas en haut }
  Pad(GB_B, -1, 0, 0, 0, 0); Pad(0, -1, 0, 0, 0, 0);
  If (Moves <> 0) Or (GetCell(0, 0) <> 2) Then Bad('B n''a pas annule');
  Pad(GB_UP, -1, 0, 0, 0, 0); Pad(GB_UP Or GB_LEFT, -1, 0, 0, 0, 0); Pad(GB_UP Or GB_LEFT, -1, 0, 0, 0, 0);
  Pad(GB_UP, -1, 0, 0, 0, 0); Pad(0, -1, 0, 0, 0, 0);
  If (Moves <> 1) Or (GetCell(-2, 0) <> 2) Then Bad('diagonale haut gauche de la croix');
  { chaque geste pousse la tuile du centre au bon bord }
  For K := 0 To 5 Do
  Begin
    ClearGrid; SetCell(0, 0, 2);
    Case K Of
      0 : PadPress(GB_LB, -1, 0, 0, 0, 0);
      1 : PadPress(0, 0, 0, 0, 0, 0);
      2 : PadPress(GB_RB, -1, 0, 0, 0, 0);
      3 : PadPress(0, -1, 0, 0, 255, 0);
      4 : PadPress(0, -1, 0, -30000, 0, 0);
    Else
      PadPress(0, -1, 0, 0, 0, 255);
    End;
    If (GetCell(2 * DQ[K], 2 * DR[K]) <> 2) Or (Moves <> 1) Then Bad('geste de la manette ' + IStr(K));
  End;
  { gauche seule : rien ne glisse, la barre d'etat l'explique }
  ClearGrid; SetCell(0, 0, 2); Msg := '';
  PadPress(GB_LEFT, -1, 0, 0, 0, 0);
  If (Moves <> 0) Or (Pos('Gauche', Msg) <> 1) Then Bad('gauche seule');
  { Start, A apres la fin, Affichage, arret de la demonstration }
  PadPress(GB_MENU, -1, 0, 0, 0, 0);
  If (Moves <> 0) Or (Tiles <> 2) Then Bad('Start : nouvelle partie');
  Over := 1;
  PadPress(GB_A, -1, 0, 0, 0, 0);
  If (Over <> 0) Or (Tiles <> 2) Then Bad('A en fin de partie : nouvelle partie');
  PadPress(GB_VIEW, -1, 0, 0, 0, 0);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  PadPress(GB_A, -1, 0, 0, 0, 0);
  If (Demo <> 0) Or (Moves <> 0) Then Bad('A n''a pas arrete la demonstration (ou a joue)');
  PadPress(GB_VIEW, -1, 0, 0, 0, 0);
  Pad(0, 4, 0, 0, 0, 0); Pad(0, 4, 0, 0, 0, 0); Pad(0, 4, 0, 0, 0, 0); Pad(0, -1, 0, 0, 0, 0);
  If (Demo <> 0) Or (Moves <> 0) Then Bad('le chapeau n''a pas arrete la demonstration (ou a glisse)');
  Verdict('manette (croix, chapeau, gachettes, stick, tenue, B, Start, A, Affichage)');

  { TEST4 : demonstration (minuterie simulee, trois parties) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  Tot := 0; Big := 0;
  For K := 1 To 3 Do
  Begin
    Seed := 1000 + K * 77;
    T := DemoGame(Mv, Gap, Sd, W2);
    ComLog('  partie ' + IStr(K) + ' : ' + IStr(Mv) + ' glissements, ' + IStr(Score) + ' points, tuile ' +
           IStr(MaxTile) + ', ' + IStr(T) + ' tics, plus court ecart ' + IStr(Gap) + ' tics');
    If Over = 0 Then Bad('partie ' + IStr(K) + ' non finie');
    If CanMove Then Bad('fin de partie avec un glissement possible');
    If Gap <> DemoWaitMove Then Bad('ecart entre deux glissements : ' + IStr(Gap) + ' tics');
    If Sd <> 0 Then Bad(IStr(Sd) + ' glissements sans son');
    If (MaxTile >= 2048) And (W2 <> 1) Then Bad('fanfare 2048 : ' + IStr(W2));
    If LastAfter <> SN_LOSE Then Bad('son de fin absent');
    If MaxTile > Big Then Big := MaxTile;
    If MaxTile >= 2048 Then Inc(Tot);
    If DemoWait <> DemoWaitGame Then Bad('attente avant la partie suivante');
    Ticks(DemoWaitGame);
    If (Over <> 0) Or (Moves <> 0) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
    Ticks(DemoWaitMove);
    If Moves <> 1 Then Bad('premier glissement de la partie suivante');
  End;
  ComLog('  2048 atteint dans ' + IStr(Tot) + ' parties sur 3 ; plus grande tuile ' + IStr(Big));
  If Tot = 0 Then Bad('la demonstration n''atteint jamais 2048');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (Moves <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_NEW);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('m')));
  If Demo <> 1 Then Bad('M : demonstration');
  StopDemo;
  Verdict('demonstration (3 parties completes, 0,4 s par glissement, reprise, arret)');

  { TEST5 : 2048, fin de partie, reglages }
  ClearGrid; SetCell(0, 0, 1024); SetCell(0, 1, 1024); SetCell(-2, 0, 2);
  Play(4);
  If (GetCell(0, 2) <> 2048) Or (LastAfter <> SN_2048) Or (Won <> 1) Or (Over <> 0) Then Bad('tuile 2048');
  Play(1);
  If LastAfter = SN_2048 Then Bad('fanfare 2048 rejouee');
  { grille pleine de tuiles toutes differentes, sauf le coin du bas : le
    glissement vers le bas remplit la grille et finit la partie }
  ClearGrid;
  For K := 0 To NC - 1 Do V[K] := 8 Shl K;
  SetCell(0, 2, 0);
  Play(4);
  If (Over <> 1) Or (LastAfter <> SN_LOSE) Then Bad('fin de partie non vue');
  S0 := DenyN; Play(1);
  If DenyN <> S0 + 1 Then Bad('glissement accepte apres la fin');
  IniLine('Son=0'); IniLine('Manette=0'); IniLine('Vibrations=0'); IniLine('NumManette=3');
  If (SoundOn <> 0) Or (PadUse <> 0) Or (PadVib <> 0) Or (PadIdx <> 2) Then Bad('lecture des reglages');
  IniLine('NumManette=9'); IniLine('Son=x');
  If (PadIdx <> 3) Or (SoundOn <> 0) Then Bad('reglage hors bornes ou invalide');
  Verdict('2048, fin de partie et reglages (HEX2048.INI)');

  ComLog('HEX2048 /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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
  Msg := ''; LMsg := ''; Best := 0; PopC := -1; Flash := 0;
  Demo := 0; DemoWait := 0; Modal := 0; TestMode := 0; DenyN := 0; LastAfter := -1; MergeN := 0;
  Frame := 0; Client := 0; SoundOn := 1; MdmFn := 0; MixCur := 0; LastSndLen := 0; LastSndPeak := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadDirPrev := -1; PadCnt := 0; PadFired := 0;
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
  Dummy := WinRegisterClass(Hab, Z('HEX2048'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  InitCells;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('HEX2048'), Z2('Hex 2048'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le glissement' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + Chr(130) + 'monstration' + Chr(9) + 'M');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Hex 2048');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  SetMarks;
  SetTitle;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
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
