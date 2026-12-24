{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: OTHELLO - jeu d'Othello (Reversi) pour le Presentation
                Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program OTHELLO;

{$R-,S-,I-}

{ Compilation : OS2PC OTHELLO.PAS   (produit OTHELLO.EXE)

  Portage vers OS/2-0 du prototype OTHELLO.PAS du depot 7iles (Turbo
  Pascal et BGI, clavier seulement, ecran de titre) : fenetre de
  Presentation Manager avec menus, souris, panneau des scores, barre
  d'etat et apparence d'OS/2.

  But : avoir le plus de pions de sa couleur a la fin. Chaque coup doit
  encadrer, en ligne droite (horizontale, verticale ou diagonale), au moins
  un pion adverse entre le pion pose et un pion de sa couleur ; tous les
  pions encadres sont retournes. Un joueur qui ne peut pas jouer passe son
  tour (automatiquement) ; la partie finit quand personne ne peut jouer.
  Noir commence.

  Modes (comme le prototype) : contre l'ordinateur (vous jouez les Noirs)
  ou deux joueurs. Niveaux de l'ordinateur : Facile (coup glouton avec du
  hasard, comme le prototype), Moyen (poids des cases, mobilite) et
  Difficile (recherche alpha-beta sur quatre demi-coups avec les poids
  des cases, la mobilite et les coins).

  Souris : cliquer une case. Clavier : fleches, Entree ou Espace (jouer),
  H (indices : coups possibles avec le nombre de pions retournes),
  Ctrl+Z (annuler), F2 (nouvelle partie), F1 (regles), D (demonstration).
  Les coups possibles sont marques d'un point, le dernier coup d'un carre
  rouge, la case choisie au clavier ou a la manette d'un cadre jaune.
  Parametres : /SEED:n (hasard reproductible, pour les essais) ; /AUTO
  (demarre en mode Demonstration) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 160). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans 1942
  et Hockey : sans elle, le jeu reste muet. Les sons sont fabriques en
  memoire au demarrage (8 bits, 11025 Hz, aucun fichier) : notes en onde
  triangulaire et bruit, additionnees dans un accumulateur puis ramenees
  sur 8 bits (AccTone, AccBake). Pion pose : un choc bref et une note grave
  qui s'eteint ; retournement : un petit clic par pion retourne, en
  cascade (un toutes les 45 ms, de plus en plus aigu) ; coup refuse : deux
  notes douces ; passe : deux notes qui descendent ; fin de partie : arpege
  montant (victoire), descendant (defaite) ou trois notes (nulle). Un coup
  est assemble dans un tampon (ComposeMove : pion, cascade, puis le son du
  passe ou de la fin), et comme MDM lit le son la ou il est, les tampons
  servent a tour de role. Partie -> Sons coupe ou remet les sons (sans
  sons, un coup refuse fait le bip de WinAlarm, comme avant).

  Manette de jeu (demande 160, menu Manette), comme 1942, Bubble ou
  Hockey : GAMEPAD.DLL est chargee au demarrage par DosLoadModule et ses
  fonctions cherchees par nom (GpOpen, GpPoll, GpInfo, GpRumble...) ;
  sans elle, le menu Manette est grise (sauf "Etat de la manette...").
  GpPoll est appele a chaque tic de la minuterie (50 ms) ; PadApply
  traduit l'etat lu : croix, chapeau ou stick gauche deplacent le curseur
  de case (diagonales comprises ; repetition apres 300 ms, puis toutes les
  150 ms), A joue sur la case du curseur, B annule, X ou Y montre ou
  masque les indices, Start (Menu) commence une nouvelle partie,
  Affichage (View) lance la demonstration. Avec la manette, la fin de
  partie ne passe pas par une boite de message : le resultat est dans la
  barre d'etat et A ou Start commence une autre partie. Courte vibration
  pour un coup refuse (option Vibrations).

  Demonstration (demande 160, Partie -> Demonstration, ou D) :
  l'ordinateur joue les deux couleurs avec le moteur et le niveau choisis,
  un coup environ toutes les 0,8 s (16 tics de 50 ms de la minuterie : PM
  n'est jamais bloque entre deux coups), avec les sons ; une partie
  finie, la suivante commence 4 s plus tard. Un clic, une touche, un
  bouton (ou la croix) de la manette, ou une commande du menu Partie
  arrete la demonstration : une nouvelle partie commence dans le mode
  choisi. Le titre de la fenetre devient "Othello - Demonstration" et la
  barre d'etat le rappelle.

  Reglages : OTHELLO.INI, a cote d'OTHELLO.EXE (mode, niveau, indices,
  sons, manette), lu au demarrage et ecrit a chaque changement ; sur le
  CD-ROM (lecture seule), l'ecriture echoue sans bruit. }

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
  { VK_SPACE valait 0Eh (VK_CAPSLOCK) : Verr. Maj jouait un coup }
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_UNDO = 102; CM_HINTS = 103; CM_QUIT = 104; CM_DEMO = 105; CM_SOUND = 106;
  CM_VSCPU = 111; CM_TWO = 112;
  CM_EASY = 121; CM_MEDIUM = 122; CM_HARD = 123;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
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
  SN_PLACE = 0; SN_FLIP = 1; SN_DENY = 7; SN_PASS = 8; SN_WIN = 9; SN_LOSE = 10; SN_DRAW = 11; NSnd = 12;
  AccMax = 16000; MixMax = 30000;
  { pions }
  Empty = 0; PBlack = 1; PWhite = 2;
  { disposition (zone client, Y vers le bas) }
  Cell = 46; GX = 14; GY = 12; Rad = 19;
  PX = 404; PW = 196;
  CWant = 612; CHWant = 412;
  MaxHist = 70;
  Inf = 1000000;

Type
  TBd = Array[0..63] Of LongInt;

Const
  { poids des cases (coins tres bons, cases X et C a eviter) }
  Weight : Array[0..63] Of LongInt = (
    120, -20, 20,  5,  5, 20, -20, 120,
    -20, -40, -5, -5, -5, -5, -40, -20,
     20,  -5, 15,  3,  3, 15,  -5,  20,
      5,  -5,  3,  3,  3,  3,  -5,   5,
      5,  -5,  3,  3,  3,  3,  -5,   5,
     20,  -5, 15,  3,  3, 15,  -5,  20,
    -20, -40, -5, -5, -5, -5, -40, -20,
    120, -20, 20,  5,  5, 20, -20, 120);
  DR : Array[0..7] Of LongInt = (-1, -1, -1, 0, 0, 1, 1, 1);
  DC : Array[0..7] Of LongInt = (-1, 0, 1, -1, 1, -1, 0, 1);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Bd : TBd;                         { plateau de la partie }
  Turn, Mode, Level, SelC, LastP, Over, Hints, Thinking, Seed, NMoves : LongInt;
  Demo, DemoWait, Modal, TestMode, LastFlips, DenyN : LongInt;
  Msg : String;                     { message de la barre d'etat }
  Hist : Array[0..MaxHist - 1] Of TBd;
  HTurn, HLast, HMoves : Array[0..MaxHist - 1] Of LongInt;
  NHist : LongInt;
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
  SndBuf : Array[0..59999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, MixCur, NoiseR, LastSndLen, LastSndPeak : LongInt;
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
  NSndBuf := 0; NoiseR := 4321;
  { pion pose : choc bref (bruit) et note grave qui s'eteint }
  AccClear(95);
  AccTone(0, 14, 0, 0, 60, 2);
  AccTone(0, 90, 300, 190, 100, 0);
  AccTone(0, 45, 620, 430, 35, 0);
  AccBake(SN_PLACE);
  { retournement : petit clic, six hauteurs pour la cascade }
  For K := 0 To 5 Do
  Begin
    AccClear(40);
    AccTone(0, 6, 0, 0, 30, 2);
    AccTone(0, 38, 1100 + K * 130, 1000 + K * 130, 70, 0);
    AccBake(SN_FLIP + K);
  End;
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
  { passe : deux notes qui descendent }
  AccClear(390);
  AccTone(0, 150, 784, 784, 60, 1);
  AccTone(165, 220, 523, 523, 60, 1);
  AccBake(SN_PASS);
  { victoire : arpege montant (do mi sol do) et accord final }
  AccClear(1150);
  AccTone(0, 140, 523, 523, 70, 1);
  AccTone(140, 140, 659, 659, 70, 1);
  AccTone(280, 140, 784, 784, 70, 1);
  AccTone(420, 700, 1047, 1047, 60, 1);
  AccTone(420, 700, 659, 659, 30, 1);
  AccTone(420, 700, 784, 784, 30, 1);
  AccBake(SN_WIN);
  { defaite : arpege descendant, plus lent (sol mi bemol do sol) }
  AccClear(1300);
  AccTone(0, 220, 392, 392, 70, 1);
  AccTone(230, 220, 311, 311, 70, 1);
  AccTone(460, 220, 262, 262, 70, 1);
  AccTone(690, 600, 196, 196, 75, 1);
  AccBake(SN_LOSE);
  { nulle : do re do, avec un sol en dessous }
  AccClear(900);
  AccTone(0, 180, 523, 523, 65, 1);
  AccTone(185, 180, 587, 587, 65, 1);
  AccTone(370, 500, 523, 523, 65, 1);
  AccTone(370, 500, 392, 392, 40, 1);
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

Procedure PlaySnd(N : LongInt);
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ajoute le son N au coup en assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ un coup : pion pose, NFl clics de retournement en cascade (45 ms), puis
  le son After (passe ou fin de partie ; -1 : aucun). Rend la longueur et
  laisse le resultat dans le tampon MixCur }
Function ComposeMove(NFl, After : LongInt) : LongInt;
Var K, T, G, E, A, Tot, V, Base, Pk : LongInt;
Begin
  T := SndRate * 55 Div 1000; G := SndRate * 45 Div 1000;
  E := SndLen[SN_PLACE];
  If NFl > 0 Then E := MaxL(E, T + (NFl - 1) * G + SndLen[SN_FLIP]);
  A := 0; Tot := E;
  If After >= 0 Then
  Begin
    A := E + SndRate * 60 Div 1000;
    Tot := A + SndLen[After];
  End;
  If Tot > MixMax Then Tot := MixMax;
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  AddSnd(SN_PLACE, 0, Tot);
  For K := 0 To NFl - 1 Do AddSnd(SN_FLIP + MinL(K, 5), T + K * G, Tot);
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

Procedure PlayMove(NFl, After : LongInt);
Var L : LongInt;
Begin
  If (TestMode = 0) And ((SoundOn = 0) Or (MdmFn = 0)) Then Exit;
  L := ComposeMove(NFl, After);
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

Function Opp(P : LongInt) : LongInt;
Begin
  If P = PBlack Then Opp := PWhite Else Opp := PBlack;
End;

Function PlayerName(P : LongInt) : String;
Begin
  If P = PBlack Then PlayerName := 'Noir' Else PlayerName := 'Blanc';
End;

Function LevelName : String;
Begin
  Case Level Of
    0 : LevelName := 'Facile';
    2 : LevelName := 'Difficile';
  Else
    LevelName := 'Moyen';
  End;
End;

{ l'ordinateur joue-t-il la couleur P ? }
Function IsCpu(P : LongInt) : Boolean;
Begin
  IsCpu := ((Mode = 0) And (P = PWhite)) Or (Demo <> 0);
End;

{ attente avant un coup de l'ordinateur, en tics de 50 ms }
Function CpuDelay : LongInt;
Begin
  If Demo <> 0 Then CpuDelay := DemoWaitMove Else CpuDelay := CpuWait;
End;

{ ==================================================================== }
{ Regles (plateau B : 0 vide, 1 noir, 2 blanc ; case = ligne * 8 + col) }
{ ==================================================================== }

{ pions adverses encadres depuis la case P dans la direction D }
Function FlipsDir(Var B : TBd; P, D, Pl : LongInt) : LongInt;
Var R, C, N, O : LongInt;
Begin
  FlipsDir := 0;
  O := Opp(Pl);
  R := P Div 8 + DR[D]; C := P Mod 8 + DC[D]; N := 0;
  While (R >= 0) And (R < 8) And (C >= 0) And (C < 8) And (B[R * 8 + C] = O) Do
  Begin
    Inc(N);
    R := R + DR[D]; C := C + DC[D];
  End;
  If (N > 0) And (R >= 0) And (R < 8) And (C >= 0) And (C < 8) Then
    If B[R * 8 + C] = Pl Then FlipsDir := N;
End;

{ nombre de pions retournes par un coup en P (0 : coup impossible) }
Function Flips(Var B : TBd; P, Pl : LongInt) : LongInt;
Var D, N : LongInt;
Begin
  N := 0;
  If B[P] = Empty Then
    For D := 0 To 7 Do N := N + FlipsDir(B, P, D, Pl);
  Flips := N;
End;

Function Valid(Var B : TBd; P, Pl : LongInt) : Boolean;
Var D : LongInt;
Begin
  Valid := False;
  If B[P] <> Empty Then Exit;
  For D := 0 To 7 Do
    If FlipsDir(B, P, D, Pl) > 0 Then
    Begin
      Valid := True;
      Exit;
    End;
End;

{ poser un pion en P et retourner les pions encadres }
Procedure DoMove(Var B : TBd; P, Pl : LongInt);
Var D, N, K, R, C : LongInt;
Begin
  For D := 0 To 7 Do
  Begin
    N := FlipsDir(B, P, D, Pl);
    R := P Div 8; C := P Mod 8;
    For K := 1 To N Do
    Begin
      R := R + DR[D]; C := C + DC[D];
      B[R * 8 + C] := Pl;
    End;
  End;
  B[P] := Pl;
End;

Function Mobility(Var B : TBd; Pl : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To 63 Do
    If Valid(B, P, Pl) Then Inc(N);
  Mobility := N;
End;

Function CountOf(Var B : TBd; Pl : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To 63 Do
    If B[P] = Pl Then Inc(N);
  CountOf := N;
End;

{ ==================================================================== }
{ Ordinateur                                                            }
{ ==================================================================== }

{ evaluation pour Pl : poids des cases, mobilite ; en fin de partie, le
  nombre de pions }
Function Eval(Var B : TBd; Pl : LongInt) : LongInt;
Var P, S, O, Mp, Mo : LongInt;
Begin
  O := Opp(Pl);
  Mp := Mobility(B, Pl); Mo := Mobility(B, O);
  If (Mp = 0) And (Mo = 0) Then
  Begin
    S := CountOf(B, Pl) - CountOf(B, O);
    If S > 0 Then Eval := 100000 + S
    Else If S < 0 Then Eval := -100000 + S
    Else Eval := 0;
    Exit;
  End;
  S := 0;
  For P := 0 To 63 Do
    If B[P] = Pl Then S := S + Weight[P]
    Else If B[P] = O Then S := S - Weight[P];
  Eval := S + (Mp - Mo) * 8;
End;

{ recherche alpha-beta (negamax) : valeur de la position pour Pl, qui a
  le trait ; Depth demi-coups }
Function Search(Var B : TBd; Pl, Depth, Alpha, Beta : LongInt) : LongInt;
Var P, V, Best, Any : LongInt; T : TBd;
Begin
  If Depth <= 0 Then
  Begin
    Search := Eval(B, Pl);
    Exit;
  End;
  Best := -Inf; Any := 0;
  For P := 0 To 63 Do
    If Valid(B, P, Pl) Then
    Begin
      Any := 1;
      Move(B, T, SizeOf(TBd));
      DoMove(T, P, Pl);
      V := -Search(T, Opp(Pl), Depth - 1, -Beta, -Alpha);
      If V > Best Then Best := V;
      If Best > Alpha Then Alpha := Best;
      If Alpha >= Beta Then
      Begin
        Search := Best;
        Exit;
      End;
    End;
  If Any = 0 Then
  Begin
    { pas de coup : passer (ou fin de partie) }
    If Mobility(B, Opp(Pl)) = 0 Then Best := Eval(B, Pl)
    Else Best := -Search(B, Opp(Pl), Depth - 1, -Beta, -Alpha);
  End;
  Search := Best;
End;

{ meilleur coup de Pl selon le niveau (-1 : aucun) }
Function BestMove(Pl : LongInt) : LongInt;
Var P, V, Best, BestP : LongInt; T : TBd;
Begin
  Best := -Inf - 1; BestP := -1;
  For P := 0 To 63 Do
    If Valid(Bd, P, Pl) Then
    Begin
      Move(Bd, T, SizeOf(TBd));
      DoMove(T, P, Pl);
      Case Level Of
        0 : V := Flips(Bd, P, Pl) * 2 + Rnd(10);       { comme le prototype : glouton et hasard }
        1 : V := Eval(T, Pl) + Rnd(6);
      Else
        V := -Search(T, Opp(Pl), 3, -Inf, Inf);
      End;
      If V > Best Then
      Begin
        Best := V; BestP := P;
      End;
    End;
  BestMove := BestP;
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

{ pion : contour noir, ombre, reflet }
Procedure Piece(X, Y, P : LongInt);
Begin
  Disc(X + 2, Y + 2, Rad, CLR_DARKGRAY);
  Disc(X, Y, Rad, CLR_BLACK);
  If P = PWhite Then
  Begin
    Disc(X, Y, Rad - 1, CLR_PALEGRAY);
    Disc(X - 1, Y - 1, Rad - 3, CLR_WHITE);
  End
  Else
  Begin
    Disc(X - 6, Y - 6, 3, CLR_DARKGRAY);
  End;
End;

Procedure CellXY(P : LongInt; Var X, Y : LongInt);
Begin
  X := GX + 2 + (P Mod 8) * Cell;
  Y := GY + 2 + (P Div 8) * Cell;
End;

Procedure DrawCell(P : LongInt);
Var X, Y, N : LongInt; S : String;
Begin
  CellXY(P, X, Y);
  FBar(X, Y, X + Cell - 1, Y + Cell - 1, CLR_BLACK);
  FBar(X + 1, Y + 1, X + Cell - 1, Y + Cell - 1, CLR_DARKGREEN);
  If Bd[P] <> Empty Then Piece(X + Cell Div 2, Y + Cell Div 2, Bd[P])
  Else If (Over = 0) And Valid(Bd, P, Turn) And Not IsCpu(Turn) Then
  Begin
    { coup possible : point, ou (indices) nombre de pions retournes }
    If Hints <> 0 Then
    Begin
      N := Flips(Bd, P, Turn);
      S := IStr(N);
      FBar(X + 12, Y + 12, X + Cell - 12, Y + Cell - 12, CLR_YELLOW);
      OutTxt(X + (Cell - Length(S) * 8) Div 2, Y + (Cell - 16) Div 2, S, CLR_BLACK, CLR_YELLOW);
    End
    Else Disc(X + Cell Div 2, Y + Cell Div 2, 3, CLR_YELLOW);
  End;
  If P = LastP Then FBar(X + Cell Div 2 - 2, Y + Cell Div 2 - 2, X + Cell Div 2 + 2, Y + Cell Div 2 + 2, CLR_RED);
  If (P = SelC) And (Over = 0) And (Demo = 0) Then
  Begin
    Edge(X + 2, Y + 2, X + Cell - 2, Y + Cell - 2, CLR_YELLOW, CLR_YELLOW);
    Edge(X + 3, Y + 3, X + Cell - 3, Y + Cell - 3, CLR_YELLOW, CLR_YELLOW);
  End;
End;

Procedure DrawBoard;
Var K, W, X, Y : LongInt;
Begin
  W := 8 * Cell + 4;
  Edge(GX - 2, GY - 2, GX + W + 1, GY + W + 1, CLR_DARKGRAY, CLR_WHITE);
  FBar(GX - 1, GY - 1, GX + W, GY + W, CLR_BLACK);
  For K := 0 To 63 Do DrawCell(K);
  { les quatre points du plateau }
  For K := 0 To 3 Do
  Begin
    X := GX + 2 + (2 + (K Mod 2) * 4) * Cell; Y := GY + 2 + (2 + (K Div 2) * 4) * Cell;
    Disc(X, Y, 3, CLR_BLACK);
  End;
End;

{ bouton poussoir de PM }
Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

{ case de score d'un joueur }
Procedure ScoreBox(Y, P : LongInt);
Var S : String;
Begin
  FBar(PX, Y, PX + PW - 1, Y + 53, CLR_WHITE);
  Edge(PX, Y, PX + PW - 1, Y + 53, CLR_DARKGRAY, CLR_WHITE);
  If (Turn = P) And (Over = 0) Then
  Begin
    Edge(PX + 1, Y + 1, PX + PW - 2, Y + 52, CLR_BLUE, CLR_BLUE);
    Edge(PX + 2, Y + 2, PX + PW - 3, Y + 51, CLR_BLUE, CLR_BLUE);
  End;
  Disc(PX + 28, Y + 27, Rad, CLR_BLACK);
  If P = PWhite Then
  Begin
    Disc(PX + 28, Y + 27, Rad - 1, CLR_PALEGRAY);
    Disc(PX + 27, Y + 26, Rad - 3, CLR_WHITE);
  End;
  OutTxt(PX + 56, Y + 6, PlayerName(P), CLR_BLACK, CLR_WHITE);
  S := IStr(CountOf(Bd, P));
  BigText(PX + 56, Y + 22, S, CLR_DARKBLUE, CLR_WHITE);
  If IsCpu(P) Then OutTxt(PX + 104, Y + 30, 'ordinateur', CLR_DARKGRAY, CLR_WHITE)
  Else If Mode = 0 Then OutTxt(PX + 104, Y + 30, 'vous', CLR_DARKGRAY, CLR_WHITE);
End;

Procedure DrawPanel;
Var S : String;
Begin
  BigText(PX + (PW - 7 * 16) Div 2, GY + 2, 'OTHELLO', CLR_DARKGREEN, CLR_PALEGRAY);
  ScoreBox(GY + 48, PBlack);
  ScoreBox(GY + 110, PWhite);
  If Demo <> 0 Then S := 'D' + Chr(130) + 'monstration'
  Else If Mode = 0 Then S := 'Contre l''ordinateur' Else S := 'Deux joueurs';
  OutTxt(PX, GY + 176, S, CLR_BLACK, CLR_PALEGRAY);
  If (Mode = 0) Or (Demo <> 0) Then OutTxt(PX, GY + 194, 'Niveau : ' + LevelName, CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PX, GY + 212, 'Coups : ' + IStr(NMoves), CLR_BLACK, CLR_PALEGRAY);
  Button(PX, GY + 250, PW, 30, 'Nouvelle partie');
  Button(PX, GY + 288, PW, 30, 'Annuler le coup');
  If Hints <> 0 Then Button(PX, GY + 326, PW, 30, 'Masquer les indices')
  Else Button(PX, GY + 326, PW, 30, 'Indices');
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PX, GY + 360, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PX, GY + 360, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te', CLR_DARKGREEN,
                                     CLR_PALEGRAY)
    Else OutTxt(PX, GY + 360, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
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
  SetMark(CM_VSCPU, Mode = 0); SetMark(CM_TWO, Mode = 1); SetMark(CM_DEMO, Demo <> 0);
  SetMark(CM_EASY, Level = 0); SetMark(CM_MEDIUM, Level = 1); SetMark(CM_HARD, Level = 2);
  SetMark(CM_HINTS, Hints <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Othello - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Othello'));
End;

{ message du tour a jouer }
Procedure TurnMsg;
Begin
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + PlayerName(Turn) + ' r' + Chr(130) + 'fl' + Chr(130) +
                           'chit... (clic ou touche : arr' + Chr(136) + 't)'
  Else If IsCpu(Turn) Then Msg := 'L''ordinateur r' + Chr(130) + 'fl' + Chr(130) + 'chit...'
  Else If (Mode = 0) And PadReady Then Msg := 'A vous de jouer (Noir) : croix ou stick, puis A pour jouer.'
  Else If Mode = 0 Then Msg := 'A vous de jouer (Noir) : cliquez une case marqu' + Chr(130) + 'e d''un point.'
  Else Msg := 'Au tour de ' + PlayerName(Turn) + '.';
End;

Procedure NewGame;
Var K : LongInt;
Begin
  For K := 0 To 63 Do Bd[K] := Empty;
  Bd[27] := PWhite; Bd[28] := PBlack; Bd[35] := PBlack; Bd[36] := PWhite;
  Turn := PBlack; Over := 0; LastP := -1; SelC := 19; NHist := 0; NMoves := 0; Thinking := 0; DemoWait := 0;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  TurnMsg;
  Redraw;
End;

{ coup refuse ou impossible : son doux (ou bip, sans les sons) }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

{ son de fin de partie : victoire, defaite (contre l'ordinateur) ou nulle }
Function EndSnd : LongInt;
Var Nb, Nw : LongInt;
Begin
  Nb := CountOf(Bd, PBlack); Nw := CountOf(Bd, PWhite);
  If Nb = Nw Then EndSnd := SN_DRAW
  Else If (Mode = 0) And (Demo = 0) And (Nw > Nb) Then EndSnd := SN_LOSE
  Else EndSnd := SN_WIN;
End;

{ fin de partie : resultat }
Procedure GameOver;
Var Nb, Nw : LongInt; S : String;
Begin
  Over := 1;
  Nb := CountOf(Bd, PBlack); Nw := CountOf(Bd, PWhite);
  If Nb > Nw Then S := 'Noir gagne ' + IStr(Nb) + ' ' + Chr(133) + ' ' + IStr(Nw) + ' !'
  Else If Nw > Nb Then S := 'Blanc gagne ' + IStr(Nw) + ' ' + Chr(133) + ' ' + IStr(Nb) + ' !'
  Else S := 'Match nul (' + IStr(Nb) + ' ' + Chr(133) + ' ' + IStr(Nw) + ').';
  If Demo <> 0 Then
  Begin
    { demonstration : la partie suivante commence 4 s plus tard }
    Msg := 'D' + Chr(130) + 'monstration : ' + S + ' Une autre partie suit...';
    DemoWait := DemoWaitGame;
    Redraw;
    Exit;
  End;
  Msg := 'Partie termin' + Chr(130) + 'e : ' + S + '  F2 : nouvelle partie.';
  If PadReady Or (TestMode <> 0) Then
  Begin
    { manette : pas de boite de message, A ou Start pour rejouer }
    Msg := 'Partie termin' + Chr(130) + 'e : ' + S + '  A, Start ou F2 : nouvelle partie.';
    Redraw;
    Exit;
  End;
  Redraw;
  If Mode = 0 Then
  Begin
    If Nb > Nw Then S := S + Chr(10) + 'Bravo, vous avez battu l''ordinateur !'
    Else If Nw > Nb Then S := S + Chr(10) + 'L''ordinateur gagne cette fois.';
  End;
  Dummy := Ask(S + Chr(10) + Chr(10) + 'Une nouvelle partie ?', 'Othello', MB_YESNO Or MB_QUERY);
  If Dummy = MBID_YES Then NewGame;
End;

{ apres un coup : joueur suivant, passe automatique, fin de partie }
Procedure NextTurn;
Var O : LongInt;
Begin
  O := Opp(Turn);
  If Mobility(Bd, O) > 0 Then
  Begin
    Turn := O;
    TurnMsg;
  End
  Else If Mobility(Bd, Turn) > 0 Then
  Begin
    { l'adversaire ne peut pas jouer : il passe son tour }
    TurnMsg;
    If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + PlayerName(O) + ' ne peut pas jouer et passe son tour.'
    Else Msg := PlayerName(O) + ' ne peut pas jouer et passe son tour. ' + Msg;
  End
  Else
  Begin
    GameOver;
    Exit;
  End;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  Redraw;
End;

Procedure Play(P : LongInt);
Var N, After : LongInt;
Begin
  If (Over <> 0) Or (P < 0) Or (P > 63) Then Exit;
  If Not Valid(Bd, P, Turn) Then
  Begin
    Deny;
    Msg := 'Coup impossible : il faut encadrer au moins un pion adverse.';
    Redraw;
    Exit;
  End;
  If NHist < MaxHist Then
  Begin
    Move(Bd, Hist[NHist], SizeOf(TBd));
    HTurn[NHist] := Turn; HLast[NHist] := LastP; HMoves[NHist] := NMoves;
    Inc(NHist);
  End;
  N := Flips(Bd, P, Turn);
  DoMove(Bd, P, Turn);
  LastP := P; SelC := P; LastFlips := N;
  Inc(NMoves);
  { son du coup : pion pose, retournements en cascade, puis le passe ou
    la fin de partie qui en decoule }
  After := -1;
  If Mobility(Bd, Opp(Turn)) = 0 Then
  Begin
    If Mobility(Bd, Turn) > 0 Then After := SN_PASS Else After := EndSnd;
  End;
  PlayMove(N, After);
  NextTurn;
End;

{ coup de l'ordinateur (minuterie : l'ecran montre d'abord le coup du
  joueur) }
Procedure CpuMove;
Var P : LongInt;
Begin
  If (Over <> 0) Or Not IsCpu(Turn) Then
  Begin
    Thinking := 0;
    Exit;
  End;
  P := BestMove(Turn);
  Thinking := 0;
  If P >= 0 Then
  Begin
    Play(P);
    { le joueur garde le curseur la ou il etait }
  End;
End;

{ annuler : en mode contre l'ordinateur, jusqu'au dernier coup du joueur }
Procedure Undo;
Begin
  If NHist = 0 Then
  Begin
    Deny;
    Exit;
  End;
  Repeat
    Dec(NHist);
    Move(Hist[NHist], Bd, SizeOf(TBd));
    Turn := HTurn[NHist]; LastP := HLast[NHist]; NMoves := HMoves[NHist];
  Until (NHist = 0) Or Not IsCpu(Turn);
  Over := 0; Thinking := 0;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  TurnMsg;
  Redraw;
End;

{ ==================================================================== }
{ Reglages : OTHELLO.INI, a cote d'OTHELLO.EXE (sinon C:\)              }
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
  IniPath := S + 'OTHELLO.INI';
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
  IniPut('[Othello]');
  IniPut('Mode=' + IStr(Mode));
  IniPut('Niveau=' + IStr(Level));
  IniPut('Indices=' + IStr(Hints));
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
  Else If Key = 'INDICES' Then Hints := Ord(V <> 0)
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

{ ==================================================================== }
{ Modes de jeu, demonstration                                           }
{ ==================================================================== }

Procedure SetMode(M : LongInt);
Begin
  If M = Mode Then Exit;
  Mode := M;
  SetMarks;
  SaveIni;
  NewGame;
End;

Procedure SetLevel(L : LongInt);
Begin
  Level := L;
  SetMarks;
  SaveIni;
  Redraw;
End;

Procedure ToggleHints;
Begin
  Hints := 1 - Hints;
  SetMarks;
  SaveIni;
  Redraw;
End;

{ Partie -> Demonstration : l'ordinateur joue les deux couleurs }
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

{ curseur de case : Dir = 1 gauche, 2 droite, 4 haut, 8 bas (cumulables) }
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
  LAdd('Souris : cliquer une case pour y jouer ; boutons du panneau (Nouvelle partie, Annuler le coup, ' +
       'Indices).' + Chr(10) + Chr(10));
  LAdd('Clavier : fl' + Chr(138) + 'ches (curseur de case, cadre jaune), Entr' + Chr(130) + 'e ou Espace (jouer), ' +
       'H (indices), Ctrl+Z (annuler), F2 ou N (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) +
       'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (curseur, ' +
       'diagonales comprises), A (jouer), B (annuler), X ou Y (indices), Start (nouvelle partie), ' +
       'Affichage (d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue contre lui-m' + Chr(136) + 'me, un coup ' +
       'environ toutes les 0,8 s ; une autre partie suit la fin. Un clic, une touche, un bouton de la manette ' +
       'ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Othello - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  Case Id Of
    CM_NEW : NewGame;
    CM_UNDO : Undo;
    CM_HINTS : ToggleHints;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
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
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Ayez le plus de pions de votre couleur ' + Chr(133) + ' la fin de la partie. ' +
           'Chaque coup doit encadrer, en ligne droite (horizontale, verticale ou diagonale), ' +
           'au moins un pion adverse entre le pion pos' + Chr(130));
      LAdd('' + ' et un de vos pions : ' + 'tous les pions encadr' + Chr(130) + 's sont retourn' + Chr(130) +
           's. ' + 'Qui ne peut pas jouer passe son tour ; la partie finit quand personne ne peut ' +
           'jouer. Noir commence.' + Chr(10) + Chr(10));
      LAdd('' + 'Souris : cliquer une case. Clavier : fl' + Chr(138) + 'ches, Entr' + Chr(130) +
           'e ou Espace (jouer), H (indices), Ctrl+Z (annuler), F2 (nouvelle partie), D (d' + Chr(130) +
           'monstration).' + Chr(10));
      LAdd('Manette : croix ou stick (curseur), A (jouer), B (annuler), X ou Y (indices), Start (nouvelle ' +
           'partie). D' + Chr(130) + 'tails : Aide, Commandes.' + Chr(10) + Chr(10));
      LAdd('Sons : pion pos' + Chr(130) + ', pions retourn' + Chr(130) + 's, coup refus' + Chr(130) +
           ', passe et fin de partie (menu Partie, Sons).');
      Dummy := LMsgBox('Othello - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_KEYS : ShowKeys;
    CM_ABOUT : Dummy := Ask('Othello pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'OTHELLO.PAS de 7iles. Contre l''ordinateur (trois niveaux ; Difficile : ' +
                            'recherche alpha-b' + Chr(130) + 'ta), ' + Chr(133) + ' deux joueurs ou en ' +
                            'd' + Chr(130) + 'monstration ; sons et manette de jeu.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos d''Othello', MB_OK Or MB_INFORMATION);
  End;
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
  If (Nw And GB_MENU) <> 0 Then NewGame
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If Over <> 0 Then NewGame
    Else If (Thinking = 0) And Not IsCpu(Turn) Then Play(SelC);
  End
  Else If (Nw And GB_B) <> 0 Then Undo
  Else If (Nw And (GB_X Or GB_Y)) <> 0 Then ToggleHints;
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
  If Modal <> 0 Then Exit;
  PadPoll;
  If Modal <> 0 Then Exit;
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

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Function HitCell(X, Y : LongInt) : LongInt;
Var C, R : LongInt;
Begin
  HitCell := -1;
  If (X < GX + 2) Or (Y < GY + 2) Then Exit;
  C := (X - GX - 2) Div Cell; R := (Y - GY - 2) Div Cell;
  If (C >= 0) And (C < 8) And (R >= 0) And (R < 8) Then HitCell := R * 8 + C;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, P : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  P := HitCell(X, Y);
  If P >= 0 Then
  Begin
    SelC := P;
    If (Thinking = 0) And Not IsCpu(Turn) Then Play(P) Else Redraw;
    Exit;
  End;
  If (X >= PX) And (X < PX + PW) Then
  Begin
    If (Y >= GY + 250) And (Y < GY + 280) Then NewGame
    Else If (Y >= GY + 288) And (Y < GY + 318) Then Undo
    Else If (Y >= GY + 326) And (Y < GY + 356) Then ToggleHints;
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
    If Vk = VK_LEFT Then Begin MoveSel(1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveSel(2); Exit; End;
    If Vk = VK_UP Then Begin MoveSel(4); Exit; End;
    If Vk = VK_DOWN Then Begin MoveSel(8); Exit; End;
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Or (Vk = VK_SPACE) Then
    Begin
      If Over <> 0 Then NewGame
      Else If (Thinking = 0) And Not IsCpu(Turn) Then Play(SelC);
      Exit;
    End;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 26) Or (Ch = Ord('z')) Or (Ch = Ord('Z')) Then Undo Else KeyChar := False;
    Exit;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And KC_ALT) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Ch = 72) Or (Ch = 104) Then ToggleHints             { H }
  Else If (Ch = 78) Or (Ch = 110) Then NewGame            { N (comme le prototype) }
  Else If (Ch = 68) Or (Ch = 100) Then StartDemo          { D : demonstration }
  Else If Ch = 32 Then
  Begin
    If (Thinking = 0) And Not IsCpu(Turn) Then Play(SelC);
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

{ un tic de minuterie sans fenetre }
Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

{ partie de demonstration complete au niveau L ; rend le nombre de tics }
Function DemoGame(L : LongInt; Var Moves, Passes, Nb, Nw, Gap, Snd : LongInt) : LongInt;
Var T, M0, Last, P0 : LongInt;
Begin
  Level := L;
  Demo := 0; StartDemo;
  T := 0; Moves := 0; Passes := 0; Gap := -1; Last := 0; Snd := 0;
  While (Over = 0) And (T < 20000) Do
  Begin
    M0 := NMoves; P0 := Turn;
    Tick; Inc(T);
    If NMoves <> M0 Then
    Begin
      { ecart entre deux coups, en tics }
      If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Moves);
      If LastSndPeak < 20 Then Inc(Snd);
      If (Over = 0) And (Turn = P0) Then Inc(Passes);
    End;
  End;
  Nb := CountOf(Bd, PBlack); Nw := CountOf(Bd, PWhite);
  DemoGame := T;
End;

Procedure RunTests;
Var K, N, L, A, E, T, Mv, Ps, Nb, Nw, Gap, Sd, S0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('OTHELLO /TEST : Othello (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0;
  Mode := 0; Level := 1; Hints := 0; SoundOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes pion ' + IStr(SndPeak(SN_PLACE)) + ', clic ' +
         IStr(SndPeak(SN_FLIP)) + ', refus ' + IStr(SndPeak(SN_DENY)) + ', passe ' + IStr(SndPeak(SN_PASS)) +
         ', victoire ' + IStr(SndPeak(SN_WIN)) + ', defaite ' + IStr(SndPeak(SN_LOSE)) + ', nulle ' +
         IStr(SndPeak(SN_DRAW)));
  L := ComposeMove(5, SN_WIN);
  If L <> LastSndLen Then Bad('longueur du coup');
  If L < SndLen[SN_WIN] + SndRate * 220 Div 1000 Then Bad('coup trop court : ' + IStr(L));
  { chaque clic de la cascade s'entend (energie dans sa fenetre de 45 ms) }
  For K := 0 To 4 Do
  Begin
    A := SndRate * 55 Div 1000 + K * (SndRate * 45 Div 1000);
    E := MixEnergy(A, A + SndRate * 30 Div 1000);
    If E < 3 Then Bad('clic ' + IStr(K + 1) + ' de la cascade muet (' + IStr(E) + ')');
  End;
  E := MixEnergy(L - SndLen[SN_WIN], L);
  If E < 5 Then Bad('air de victoire muet apres le coup (' + IStr(E) + ')');
  ComLog('  coup a 5 retournements + victoire : ' + IStr(L) + ' echantillons (' + IStr(L * 1000 Div SndRate) +
         ' ms), crete ' + IStr(LastSndPeak));
  Verdict('sons (' + IStr(NSnd) + ' sons, cascade de retournements, air de fin)');

  { TEST2 : clavier (fleches, Entree ; Verr. Maj ne joue plus) }
  PadOk := 0; NewGame;
  If SelC <> 19 Then Bad('curseur de depart ' + IStr(SelC));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  If SelC <> 20 Then Bad('fleche droite : ' + IStr(SelC));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_LEFT Shl 16));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_UP Shl 16));
  If SelC <> 11 Then Bad('fleche haut : ' + IStr(SelC));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_DOWN Shl 16));
  If SelC <> 19 Then Bad('fleche bas : ' + IStr(SelC));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, $0E Shl 16));
  If NMoves <> 0 Then Bad('Verr. Maj a joue un coup');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (NMoves <> 1) Or (Bd[19] <> PBlack) Or (Bd[27] <> PBlack) Then Bad('Entree n''a pas joue en d3');
  If LastFlips <> 1 Then Bad('retournements : ' + IStr(LastFlips));
  If (Turn <> PWhite) Or (Thinking <> CpuWait) Then Bad('tour de l''ordinateur : ' + IStr(Thinking));
  Ticks(CpuWait);
  If NMoves <> 2 Then Bad('l''ordinateur n''a pas joue apres ' + IStr(CpuWait) + ' tics');
  Verdict('clavier (fleches, Entree, coup de l''ordinateur apres 0,6 s)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  NewGame;
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 20 Then Bad('croix droite : ' + IStr(SelC));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 20 Then Bad('repetition trop tot : ' + IStr(SelC));
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 21 Then Bad('premiere repetition (300 ms) : ' + IStr(SelC));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 22 Then Bad('repetition (150 ms) : ' + IStr(SelC));
  Pad(0, -1, 0, 0);
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 21 Then Bad('chapeau gauche : ' + IStr(SelC));
  Pad(0, -1, 0, 30000); Pad(0, -1, 0, 0);
  If SelC <> 13 Then Bad('stick haut : ' + IStr(SelC));
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If SelC <> 21 Then Bad('stick bas : ' + IStr(SelC));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If SelC <> 21 Then Bad('zone morte du stick : ' + IStr(SelC));
  Pad(0, 5, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 28 Then Bad('diagonale bas-gauche : ' + IStr(SelC));
  Pad(0, 7, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 19 Then Bad('diagonale haut-gauche : ' + IStr(SelC));
  Pad(GB_A, -1, 0, 0);
  If (NMoves <> 1) Or (Bd[19] <> PBlack) Then Bad('A n''a pas joue');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0); Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If NMoves <> 1 Then Bad('A a joue pendant le tour de l''ordinateur');
  Pad(GB_B, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NMoves <> 0) Or (Bd[19] <> Empty) Or (Turn <> PBlack) Then Bad('B n''a pas annule');
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If Hints <> 1 Then Bad('X : indices');
  Pad(GB_Y, -1, 0, 0); Pad(0, -1, 0, 0);
  If Hints <> 0 Then Bad('Y : indices');
  SelC := 0; S0 := DenyN;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NMoves <> 0) Or (DenyN <> S0 + 1) Then Bad('coup impossible accepte');
  SelC := 19;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(GB_MENU, -1, 0, 0); Pad(0, -1, 0, 0);
  If (NMoves <> 0) Or (Bd[19] <> Empty) Then Bad('Start : nouvelle partie');
  Over := 1;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Over <> 0 Then Bad('A en fin de partie : nouvelle partie');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Demo <> 0) Or (NMoves <> 0) Then Bad('A n''a pas arrete la demonstration (ou a joue)');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, Start, Affichage)');

  { TEST4 : demonstration (minuterie simulee, trois niveaux) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  For N := 0 To 2 Do
  Begin
    T := DemoGame(N, Mv, Ps, Nb, Nw, Gap, Sd);
    ComLog('  niveau ' + IStr(N) + ' : ' + IStr(Mv) + ' coups, ' + IStr(Ps) + ' passes, ' + IStr(Nb) + '-' +
           IStr(Nw) + ', ' + IStr(T) + ' tics, plus court ecart ' + IStr(Gap) + ' tics');
    If Over = 0 Then Bad('niveau ' + IStr(N) + ' : partie non finie');
    If Nb + Nw <> 4 + Mv Then Bad('niveau ' + IStr(N) + ' : pions ' + IStr(Nb + Nw) + ' pour ' + IStr(Mv) + ' coups');
    If (Mobility(Bd, PBlack) <> 0) Or (Mobility(Bd, PWhite) <> 0) Then Bad('fin de partie avec un coup possible');
    If Gap <> DemoWaitMove Then Bad('ecart entre deux coups : ' + IStr(Gap) + ' tics');
    If Sd <> 0 Then Bad(IStr(Sd) + ' coups sans son');
    If DemoWait <> DemoWaitGame Then Bad('attente avant la partie suivante');
    Ticks(DemoWaitGame);
    If (Over <> 0) Or (NMoves <> 0) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
    Ticks(DemoWaitMove);
    If NMoves <> 1 Then Bad('premier coup de la partie suivante');
  End;
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (NMoves <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_HINTS);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  If Hints <> 1 Then Bad('la commande du menu n''a pas suivi');
  Hints := 0;
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Verdict('demonstration (3 parties completes, 0,8 s par coup, reprise, arret)');

  { TEST5 : reglages (OTHELLO.INI) et fin de partie }
  IniLine('Son=0'); IniLine('Niveau=2'); IniLine('Mode=1'); IniLine('Indices=1'); IniLine('NumManette=3');
  IniLine('Manette=0');
  If (SoundOn <> 0) Or (Level <> 2) Or (Mode <> 1) Or (Hints <> 1) Or (PadIdx <> 2) Or (PadUse <> 0) Then
    Bad('lecture des reglages');
  IniLine('niveau=9'); IniLine('Son=x');
  If (Level <> 2) Or (SoundOn <> 0) Then Bad('reglage invalide accepte');
  SoundOn := 1; Level := 1; Mode := 0; Hints := 0; PadIdx := 0;
  { fin de partie fabriquee : Noir joue le dernier coup et gagne }
  NewGame;
  For K := 0 To 63 Do Bd[K] := PBlack;
  Bd[63] := Empty; Bd[62] := PWhite;
  Play(63);
  If Over <> 1 Then Bad('fin de partie non vue');
  If EndSnd <> SN_WIN Then Bad('son de victoire');
  If LastSndLen < SndLen[SN_WIN] Then Bad('air de fin absent du coup');
  NewGame;
  For K := 0 To 63 Do Bd[K] := PWhite;
  Bd[0] := Empty; Bd[1] := PWhite; Bd[2] := PBlack; Bd[63] := PBlack;
  Play(0);
  If EndSnd <> SN_LOSE Then Bad('son de defaite');
  Verdict('reglages (OTHELLO.INI) et sons de fin de partie');

  ComLog('OTHELLO /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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

Var
  Fl, H0, H1, H2, H3, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Mode := 0; Level := 1; Hints := 0; Msg := ''; Demo := 0; DemoWait := 0; Modal := 0; TestMode := 0;
  Frame := 0; Client := 0; SoundOn := 1; MdmFn := 0; MixCur := 0; LastFlips := 0; DenyN := 0;
  LastSndLen := 0; LastSndPeak := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0;
  IniPathSet;
  K := 1;
  While K <= ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
    Inc(K);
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
  Dummy := WinRegisterClass(Hab, Z('OTHELLO'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OTHELLO'), Z2('Othello'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le coup' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_HINTS, '~Indices' + Chr(9) + 'H');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_VSCPU, '~Contre l''ordinateur');
  MItem(MIS_TEXT, 0, CM_TWO, '~Deux joueurs');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, 0, CM_MEDIUM, '~Moyen');
  MItem(MIS_TEXT, 0, CM_HARD, 'Di~fficile');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 15);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Othello');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  SetMarks;
  SetTitle;
  { zone client de 612 x 412 (ecran plus petit : coin haut gauche) }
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
