{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024 (prototype), 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CENTIPED - Mille-pattes (jeu d'adresse) pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program CENTIPED;

{$R-,S-,I-}

{ Compilation : OS2PC CENTIPED.PAS   (produit CENTIPED.EXE)

  Portage vers OS/2-0 du prototype CENTIPED.PAS du depot 7iles (Turbo
  Pascal, mode texte de 40 x 23 caracteres) : fenetre de Presentation
  Manager avec menus, image en memoire (GpiDrawBits, seuls les carreaux
  changes sont recopies), dessins en couleur (jardin de nuit, bordure de
  pierres, champignons, mille-pattes, araignee, canon), panneau du
  pointage, pause, sons, manette de jeu, mode Demonstration, barre
  d'etat et apparence d'OS/2. Le terrain, les regles et les deplacements
  du prototype sont repris tels quels.

  But (comme le prototype) : empechez le mille-pattes de descendre sur
  terre. Tirez-lui dessus ; touche au milieu, il se coupe en deux
  mille-pattes (et accelere) ; chaque anneau touche devient un
  champignon. Un champignon tient deux tirs. Mefiez-vous de l'araignee :
  elle ne peut pas etre tuee, seme des champignons et detruit le canon
  au contact. Un mille-pattes detruit, le suivant arrive, plus long.
  Pointage (comme le prototype) : 50 au depart, -2 par tir, +10 par
  champignon detruit, +100 par anneau.
  Differences avec le prototype : un mille-pattes qui atteint la terre
  coute une vie (le prototype terminait la partie) ; 3 vies.

  Clavier : fleches gauche et droite (ou 1 et 3, 4 et 6, 7 et 9 pour
  aller plus vite, comme le prototype), Espace (tirer ; maintenue : tir
  continu), P (pause), F2 ou N (nouvelle partie), D (demonstration), F1
  (regles).
  Souris : le canon suit la souris, clic : tirer.
  Parametres : /SEED:n (parties reproductibles) ; /AUTO (demarre en mode
  Demonstration) ; /NOSOUND (sans les sons) ; /TEST (essais sans
  fenetre, resultat sur le port serie COM1).

  Sons (demande 201). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY) ; avant, elle
  etait importee par le chargeur. Sans elle, ou sans carte son (MDMPLAY
  rend 5053, et le jeu cesse alors de l'appeler), le jeu reste muet et
  rien n'attend. Les sons sont fabriques en memoire au demarrage (8
  bits, 11025 Hz, aucun fichier : ondes carrees et triangulaires, bruit) :
  tir (court, qui descend), champignon entame (choc sec), champignon
  detruit (petit eclat), anneau touche (eclat et note qui tombe),
  araignee (gazouillis tant qu'elle rode dans le bas du terrain, petit
  "pop" quand elle seme un champignon), canon perdu (longue descente et
  bruit), vague finie (arpege qui monte), nouvelle vague (montee),
  partie finie (trois notes qui
  descendent). Comme dans le Billard, les sons sont places dans une
  ligne de temps (Live) et rejoues avec la fin des sons deja partis (MDM
  ne joue qu'un son a la fois) : rien n'est coupe net. Pour un jeu
  d'arcade : au plus trois sons par tic (les plus importants : priorite
  par son), et MDM n'est relance qu'un tic sur deux, sauf si rien ne
  jouait (le son part alors tout de suite) : pas de retard visible, pas
  de saccade. Partie -> Sons coupe ou remet les sons (avant :
  Options -> Son).

  Manette de jeu (demande 201, menu Manette), comme le Yahtzee :
  GAMEPAD.DLL est chargee au demarrage par DosLoadModule ; sans elle, le
  menu Manette est grise (sauf "Etat de la manette..."). GpPoll est
  appele a chaque tic (40 ms) ; PadApply traduit l'etat lu. Stick
  gauche : le canon va d'autant plus vite qu'on l'incline (zone morte au
  centre, une colonne par tic au plus) ; croix ou chapeau : 15 colonnes
  par seconde. Tir : A, gachette droite ou croix vers le haut, tenus :
  tir continu. Start (Menu) : pause, reprendre, ou commencer la partie ;
  A commence aussi la partie (ou la reprend apres un canon perdu) ; Y :
  nouvelle partie (en jeu, la premiere pression met en pause : Y une
  seconde fois pour recommencer) ; Affichage (View) : demonstration.
  Vibrations (option) : canon perdu, partie finie, vague finie.

  Demonstration (demande 201, Partie -> Demonstration, ou D, ou /AUTO) :
  l'ordinateur pilote le canon, au rythme reel du jeu, avec les sons. A
  chaque tic, il va d'une colonne vers celle de l'anneau le plus bas (le
  plus proche en cas d'egalite), dans les limites que lui laissent les
  champignons de la rangee du canon, et tire sans arret (comme l'ancien
  canon automatique) ; nouveau : il esquive l'araignee (il ne va pas
  vers une colonne ou elle passe bientot, et quitte une telle colonne du
  cote sur) et ne vise plus les anneaux de la rangee du canon, qu'un tir
  ne peut pas toucher. Dans l'essai /TEST, sur six parties, il fait
  deux fois plus de points que l'ancien canon automatique et perd
  quatre fois moins de canons sous l'araignee. Un canon perdu, la partie reprend 1,5 s plus
  tard ; une partie finie, la suivante commence 4 s plus tard. Un clic,
  une touche, un bouton (ou le stick) de la manette, ou une commande du
  menu Partie ou Options arrete la demonstration : une nouvelle partie
  attend le joueur. Le titre devient "Mille-pattes - Demonstration" ; le
  record n'est pas change par la demonstration. Options -> Canon
  automatique (le meme pilote, pour la partie du joueur) est garde.

  Reglages : CENTIPED.INI, a cote de CENTIPED.EXE (vitesse, sons,
  manette, vibrations, numero de la manette, record), lu au demarrage et
  ecrit a chaque changement ; sur le CD-ROM (lecture seule), l'ecriture
  echoue sans bruit. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15;
  VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_AUTO = 103; CM_QUIT = 104; CM_DEMO = 105;
  CM_SLOW = 111; CM_NORMAL = 112; CM_FAST = 113;
  CM_SOUND = 114;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState ; stick : seuil d'une
    direction, zone morte du deplacement analogique }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000; PadDead = 6000; PadCross = 600;
  { minuterie : 40 ms ; attentes de la demonstration (tics) }
  TickMs = 40; DemoLife = 38; DemoGame = 100;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_SHOT = 0; SN_MHIT = 1; SN_MDEAD = 2; SN_SEG = 3; SN_SPIDER = 4; SN_SOW = 5; SN_LOSE = 6; SN_WEND = 7;
  SN_WAVE = 8; SN_OVER = 9; NSnd = 10;
  AccMax = 16000; LiveMax = 33075; PendMax = 8; SndTick = 3;
  { terrain du prototype : 23 rangees, 40 colonnes (bordure, terre en bas) }
  ScreenRow = 23; ScreenCol = 40;
  CW_ = 12; CH_ = 16;                    { taille d'un carreau }
  BW = 480; BH = 368;                    { image : 40 x 12, 23 x 16 }
  OX = 8; OY = 8;
  PnX = 496; PW = 120;
  CWant = 624; CHWant = 406;
  InitMoveWhen = 9; InitNumMushs = 30; InitLenCent = 12;
  { objets du terrain (ceux du prototype) }
  O_BLANK = 0; O_WEAKMUSH = 1; O_STRONGMUSH = 2; O_WEAKSEG = 3; O_STRONGSEG = 4; O_CANNON = 5; O_WALL = 6;
  O_EARTH = 7; O_CENT = 8; O_SHOT = 9;
  MaxSeg = 80; MaxCh = 80; MaxDirty = 120;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Scr : Array[1..ScreenRow, 1..ScreenCol] Of Byte;
  SegAt : Array[1..ScreenRow, 1..ScreenCol] Of LongInt;
  { anneaux (Suivant vers la queue) et mille-pattes (dans l'ordre de la liste du prototype) }
  SR, SC, SNx, SPv, SUsed : Array[0..MaxSeg - 1] Of LongInt;
  KHead, KTail, KDir : Array[0..MaxCh - 1] Of LongInt;
  NCh : LongInt;
  YouX, NumMoves, Score, Lives, NumMush, NumCent, MoveWhen, Speed, Wave : LongInt;
  SpiderY, SpiderX, SpiderDX, SpiderDY, ShotY, ShotX, Target : LongInt;
  ShotGoing : Boolean;
  State, Seed, Best, Auto, LostFlag : LongInt;   { State : 0 en jeu, 1 message, 2 fin }
  Banner1, Banner2 : String;
  DX1, DY1, DX2, DY2 : Array[0..MaxDirty - 1] Of LongInt;
  NDirty : LongInt;
  Msg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { sons }
  SndBuf : Array[0..59999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen, SndCnt, SndPri, SndVol : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LastSnd, SndDrop : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays, LiveFresh : LongInt;
  { sons demandes pendant le tic (places a la fin du tic) }
  PendS, PendD : Array[0..PendMax - 1] Of LongInt;
  PendN : LongInt;
  { demonstration, essais, boites de message }
  Demo, DemoWait, Modal, TestMode, NoDraw, SpiderT, Shots, AutoKind, WaveDone, GamesOver, MixOff, DieSpider, DieCent : LongInt;
  { manette }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadDir, PadAcc, PadPause : LongInt;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL (chargee a l'execution)                                       }
{ ==================================================================== }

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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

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
  percussif, 3 onde carree percussive (sons d'arcade, comme le
  prototype) }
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
      If Kind <> 3 Then Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind = 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
    End
    Else If Kind = 3 Then
    Begin
      If Ph < 32768 Then V := Vol Else V := -Vol;
      If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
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
  NSndBuf := 0; NoiseR := 1984;
  { tir : onde carree qui descend (comme le prototype), court }
  AccClear(60);
  AccTone(0, 60, 1500, 600, 34, 3);
  AccBake(SN_SHOT); SndPri[SN_SHOT] := 1; SndVol[SN_SHOT] := 200;
  { champignon entame : choc sec }
  AccClear(45);
  AccTone(0, 30, 0, 0, 45, 2);
  AccTone(0, 45, 700, 450, 35, 0);
  AccBake(SN_MHIT); SndPri[SN_MHIT] := 2; SndVol[SN_MHIT] := 230;
  { champignon detruit : petit eclat, plus grave }
  AccClear(100);
  AccTone(0, 70, 0, 0, 60, 2);
  AccTone(0, 100, 520, 180, 45, 0);
  AccTone(25, 40, 1300, 900, 25, 0);
  AccBake(SN_MDEAD); SndPri[SN_MDEAD] := 3; SndVol[SN_MDEAD] := 240;
  { anneau touche : eclat et note qui tombe }
  AccClear(160);
  AccTone(0, 60, 0, 0, 65, 2);
  AccTone(0, 150, 950, 260, 60, 0);
  AccTone(0, 40, 1800, 1500, 30, 0);
  AccBake(SN_SEG); SndPri[SN_SEG] := 4; SndVol[SN_SEG] := 256;
  { araignee qui rode dans le bas : trois gazouillis }
  AccClear(130);
  For K := 0 To 2 Do AccTone(K * 42, 34, 1900 + K * 250, 2500 + K * 250, 26, 0);
  AccBake(SN_SPIDER); SndPri[SN_SPIDER] := 0; SndVol[SN_SPIDER] := 150;
  { l'araignee seme un champignon : "pop" }
  AccClear(55);
  AccTone(0, 55, 280, 640, 40, 0);
  AccBake(SN_SOW); SndPri[SN_SOW] := 0; SndVol[SN_SOW] := 170;
  { canon perdu : longue descente (comme le prototype) et bruit }
  AccClear(760);
  AccTone(0, 750, 620, 70, 42, 3);
  AccTone(0, 240, 0, 0, 60, 2);
  AccBake(SN_LOSE); SndPri[SN_LOSE] := 9; SndVol[SN_LOSE] := 256;
  { vague finie : arpege qui monte }
  AccClear(470);
  AccTone(0, 95, 523, 523, 55, 1);
  AccTone(95, 95, 659, 659, 55, 1);
  AccTone(190, 95, 784, 784, 55, 1);
  AccTone(285, 180, 1047, 1047, 55, 1);
  AccBake(SN_WEND); SndPri[SN_WEND] := 7; SndVol[SN_WEND] := 256;
  { nouvelle vague : montee (comme le prototype) }
  AccClear(360);
  AccTone(0, 350, 300, 900, 45, 1);
  AccBake(SN_WAVE); SndPri[SN_WAVE] := 6; SndVol[SN_WAVE] := 220;
  { partie finie : trois notes qui descendent }
  AccClear(1250);
  AccTone(0, 260, 392, 392, 65, 1);
  AccTone(270, 260, 330, 330, 65, 1);
  AccTone(540, 700, 262, 262, 65, 1);
  AccTone(540, 700, 131, 131, 35, 1);
  AccBake(SN_OVER); SndPri[SN_OVER] := 10; SndVol[SN_OVER] := 256;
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

{ temps ecoule depuis le dernier depart de MDM (echantillons) }
Function LiveNow : LongInt;
Begin
  LiveNow := LiveTicks * TickMs * SndRate Div 1000;
End;

{ place le son N dans le melange, DelayMs apres maintenant, au volume
  Vol (256 : plein) ; SndFlush le fait entendre }
Procedure SndAt(N, DelayMs, Vol : LongInt);
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  Inc(SndCnt[N]);
  LastSnd := N;
  If MixOff <> 0 Then Exit;
  If (SoundOn = 0) Or ((MdmFn = 0) And (TestMode = 0)) Or (SndLen[N] = 0) Then Exit;
  If Vol > 256 Then Vol := 256;
  If Vol <= 0 Then Exit;
  { plus rien ne joue : la ligne de temps repart de maintenant, et le
    son partira tout de suite }
  If (LivePend = 0) And (LiveNow >= LiveEnd) Then
  Begin
    For K := 0 To LiveEnd - 1 Do Live[K] := 0;
    LiveEnd := 0; LiveTicks := 0;
    LiveFresh := 1;
  End;
  At := LiveNow + DelayMs * SndRate Div 1000;
  If (LivePend = 0) Or (At < LiveMin) Then LiveMin := At;
  LivePend := 1;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    I := At + K;
    If I >= LiveMax Then Break;
    Live[I] := Live[I] + (SndBuf[SndOfs[N] + K] - 128) * Vol Div 256;
  End;
  I := At + SndLen[N];
  If I > LiveMax Then I := LiveMax;
  If I > LiveEnd Then LiveEnd := I;
End;

{ joue le melange a partir de maintenant (avec la fin des sons deja
  partis) ; l'indice 0 devient maintenant }
Procedure SndFlush;
Var S, K, V, L, Base, Pk : LongInt;
Begin
  If LivePend = 0 Then Exit;
  S := LiveNow;
  If LiveMin < S Then S := LiveMin;
  If S < 0 Then S := 0;
  If S > LiveEnd Then S := LiveEnd;
  L := LiveEnd - S;
  For K := 0 To L - 1 Do Live[K] := Live[K + S];
  For K := L To LiveEnd - 1 Do Live[K] := 0;
  LiveEnd := L; LiveTicks := 0; LivePend := 0; LiveFresh := 0;
  Base := LiveCur * LiveMax; Pk := 0;
  For K := 0 To L - 1 Do
  Begin
    V := Live[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    LiveOut[Base + K] := 128 + V;
  End;
  LiveLen := L; LivePeak := Pk; Inc(LivePlays);
  If (TestMode = 0) And (MdmFn <> 0) And (L > 0) Then
  Begin
    { sans carte son, MDM rend 5053 : on cesse de l'appeler }
    If MdmPlay(LongInt(@LiveOut[Base]), L, SndRate, 8, 1) = MCIERR_NO_CARD Then MdmFn := 0;
  End;
  LiveCur := 1 - LiveCur;
End;

{ demande un son (DelayMs plus tard) : garde pour la fin du tic ; au
  plus PendMax demandes, les moins importantes cedent la place }
Procedure SndD(N, DelayMs : LongInt);
Var K, Lo : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  For K := 0 To PendN - 1 Do
    If (PendS[K] = N) And (PendD[K] = DelayMs) Then Exit;
  If PendN < PendMax Then
  Begin
    PendS[PendN] := N; PendD[PendN] := DelayMs;
    Inc(PendN);
    Exit;
  End;
  Lo := 0;
  For K := 1 To PendN - 1 Do If SndPri[PendS[K]] < SndPri[PendS[Lo]] Then Lo := K;
  If SndPri[N] > SndPri[PendS[Lo]] Then
  Begin
    PendS[Lo] := N; PendD[Lo] := DelayMs;
  End;
End;

Procedure Snd(N : LongInt);
Begin
  SndD(N, 0);
End;

{ fin du tic : les SndTick sons les plus importants sont places dans le
  melange ; MDM est relance un tic sur deux (tout de suite si rien ne
  jouait) }
Procedure SndCommit;
Var K, B, Done : LongInt;
Begin
  Done := 0;
  While (PendN > 0) And (Done < SndTick) Do
  Begin
    B := 0;
    For K := 1 To PendN - 1 Do If SndPri[PendS[K]] > SndPri[PendS[B]] Then B := K;
    SndAt(PendS[B], PendD[B], SndVol[PendS[B]]);
    PendS[B] := PendS[PendN - 1]; PendD[B] := PendD[PendN - 1];
    Dec(PendN); Inc(Done);
  End;
  SndDrop := SndDrop + PendN;
  PendN := 0;
  If (LivePend <> 0) And ((LiveTicks >= 2) Or (LiveFresh <> 0)) Then SndFlush;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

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

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0;
End;

{ vibration de T tics (40 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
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
{ Image en memoire                                                      }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Const
  { 0 noir ; 1-3 terre ; 4-6 pierres ; 7-9 terre et herbe ; 10-16 champignons ;
    17-24 mille-pattes ; 25-27 araignee ; 28-31 canon ; 32-33 tir }
  Pal : Array[0..34] Of LongInt = (
    $000000, $221C14, $3A3020, $1C2C14, $6E6E76, $A0A0AA, $3C3C42, $5A3C1E,
    $288C28, $5ABE3C, $DC5A1E, $963214, $FAF0D2, $EBDCB4, $BEAA82, $963CBE,
    $5A1E78, $3CC83C, $147820, $A0F078, $E6D228, $FFFFFF, $1E1E1E, $DC1E1E,
    $50321E, $9A5028, $D08850, $FF2828, $2858DC, $8CB4FF, $14287A, $BEBEC8,
    $FFF050, $FFFFDC, $B4A082);

Procedure InitBmi;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 34 Do SetPal(I, Pal[I]);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do Pix(X, Y, C);
End;

{ ellipse pleine de centre (Cx, Cy) ; Top : seulement la moitie du haut }
Procedure Ell(Cx, Cy, Rx, Ry, C : LongInt; Top : Boolean);
Var Dy, W, Y2 : LongInt;
Begin
  If Top Then Y2 := 0 Else Y2 := Ry;
  For Dy := -Ry To Y2 Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) * Ry * Ry + Dy * Dy * Rx * Rx <= Rx * Rx * Ry * Ry + Rx * Ry Do Inc(W);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure DLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K, Dx, Dy : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := Abs(Dx);
  If Abs(Dy) > N Then N := Abs(Dy);
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (Dx * K) Div N, Y1 + (Dy * K) Div N, C);
End;

{ ==================================================================== }
{ Dessins des carreaux (originaux)                                      }
{ ==================================================================== }

Function CellX(C : LongInt) : LongInt;
Begin
  CellX := (C - 1) * CW_;
End;

Function CellY(R : LongInt) : LongInt;
Begin
  CellY := (R - 1) * CH_;
End;

{ fond : terre de jardin, quelques grains (toujours les memes) }
Procedure DrawSoil(R, C : LongInt);
Var X, Y, H : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  Rect(X, Y, X + CW_ - 1, Y + CH_ - 1, 1);
  H := (R * 31 + C * 17) Mod 23;
  Pix(X + H Mod 11, Y + H Mod 15, 2);
  Pix(X + (H * 7) Mod 11, Y + (H * 5) Mod 15, 3);
  If H Mod 3 = 0 Then Pix(X + (H * 3) Mod 11, Y + (H * 11) Mod 15, 2);
End;

Procedure DrawStone(R, C : LongInt);
Var X, Y : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  Rect(X, Y, X + CW_ - 1, Y + CH_ - 1, 0);
  Rect(X + 1, Y + 1, X + CW_ - 2, Y + CH_ - 2, 4);
  Rect(X + 1, Y + 1, X + CW_ - 2, Y + 2, 5);
  Rect(X + 1, Y + 1, X + 2, Y + CH_ - 2, 5);
  Rect(X + 2, Y + CH_ - 3, X + CW_ - 2, Y + CH_ - 2, 6);
  Rect(X + CW_ - 3, Y + 3, X + CW_ - 2, Y + CH_ - 2, 6);
  If (R + C) Mod 2 = 0 Then Pix(X + 6, Y + 8, 5) Else Pix(X + 5, Y + 6, 6);
End;

Procedure DrawEarth(C : LongInt);
Var X, Y, K : LongInt;
Begin
  X := CellX(C); Y := CellY(ScreenRow);
  Rect(X, Y, X + CW_ - 1, Y + CH_ - 1, 7);
  Rect(X, Y, X + CW_ - 1, Y + 2, 8);
  For K := 0 To 3 Do DLine(X + K * 3 + 1, Y + 3, X + K * 3 + (C + K) Mod 2, Y, 9);
  Pix(X + (C * 5) Mod 11, Y + 9, 1); Pix(X + (C * 7) Mod 11, Y + 13, 2);
End;

{ champignon : Strong (deux tirs) ou entame ; Seg : ne d'un anneau (violet) }
Procedure DrawMush(R, C : LongInt; Strong, Seg : Boolean);
Var X, Y, Cap, Dk : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  If Seg Then
  Begin
    Cap := 15; Dk := 16;
  End
  Else
  Begin
    Cap := 10; Dk := 11;
  End;
  Rect(X + 4, Y + 9, X + 7, Y + 14, 13);
  Rect(X + 7, Y + 9, X + 7, Y + 14, 14);
  Rect(X + 3, Y + 14, X + 8, Y + 14, 14);
  If Strong Then
  Begin
    Ell(X + 6, Y + 9, 6, 7, Dk, True);
    Ell(X + 5, Y + 8, 5, 6, Cap, True);
    Rect(X + 3, Y + 4, X + 4, Y + 5, 12);
    Rect(X + 7, Y + 3, X + 8, Y + 4, 12);
    Pix(X + 9, Y + 7, 12); Pix(X + 2, Y + 7, 12);
  End
  Else
  Begin
    { chapeau entame par un tir }
    Ell(X + 6, Y + 9, 6, 3, Dk, True);
    Ell(X + 5, Y + 9, 5, 2, Cap, True);
    Pix(X + 4, Y + 8, 12);
    Pix(X + 2, Y + 6, Dk); Pix(X + 9, Y + 5, Dk);
  End;
End;

{ chaine dont l'anneau S est la tete (-1 : aucune) }
Function ChainOfHead(S : LongInt) : LongInt;
Var K : LongInt;
Begin
  ChainOfHead := -1;
  For K := 0 To NCh - 1 Do If KHead[K] = S Then ChainOfHead := K;
End;

Procedure DrawSeg(R, C : LongInt);
Var X, Y, S, K, D, Ph : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  S := SegAt[R, C];
  Ph := (R + C + NumMoves Div 4) Mod 2;
  { pattes }
  DLine(X + 1, Y + 11 + Ph, X + 3, Y + 9, 24); DLine(X + 10, Y + 12 - Ph, X + 8, Y + 9, 24);
  DLine(X + 2, Y + 14 - Ph, X + 4, Y + 11, 24); DLine(X + 9, Y + 13 + Ph, X + 7, Y + 11, 24);
  If (S >= 0) And (SPv[S] < 0) Then
  Begin
    { tete : jaune, yeux du cote ou elle va, antennes }
    K := ChainOfHead(S);
    If K >= 0 Then D := KDir[K] Else D := -1;
    Ell(X + 6, Y + 9, 5, 5, 18, False);
    Ell(X + 6, Y + 8, 4, 4, 20, False);
    DLine(X + 4, Y + 4, X + 2, Y, 24); DLine(X + 8, Y + 4, X + 10, Y, 24);
    Pix(X + 2, Y, 23); Pix(X + 10, Y, 23);
    If D < 0 Then
    Begin
      Rect(X + 3, Y + 7, X + 4, Y + 8, 21); Pix(X + 3, Y + 8, 22);
      Rect(X + 6, Y + 7, X + 7, Y + 8, 21); Pix(X + 6, Y + 8, 22);
    End
    Else
    Begin
      Rect(X + 5, Y + 7, X + 6, Y + 8, 21); Pix(X + 6, Y + 8, 22);
      Rect(X + 8, Y + 7, X + 9, Y + 8, 21); Pix(X + 9, Y + 8, 22);
    End;
    Rect(X + 5, Y + 11, X + 7, Y + 11, 23);
  End
  Else
  Begin
    Ell(X + 6, Y + 9, 5, 5, 18, False);
    Ell(X + 6, Y + 8, 4, 4, 17, False);
    Rect(X + 4, Y + 6, X + 5, Y + 7, 19);
    Rect(X + 2, Y + 9, X + 10, Y + 9, 18);
  End;
End;

Procedure DrawSpider(R, C : LongInt);
Var X, Y, K : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  For K := 0 To 3 Do
  Begin
    DLine(X + 4, Y + 8 + K, X + K Mod 2, Y + 3 + K * 3, 34);
    DLine(X + 7, Y + 8 + K, X + 11 - K Mod 2, Y + 3 + K * 3, 34);
  End;
  Ell(X + 6, Y + 10, 4, 4, 25, False);
  Ell(X + 6, Y + 9, 3, 3, 26, False);
  Ell(X + 6, Y + 5, 2, 2, 25, False);
  Pix(X + 5, Y + 5, 27); Pix(X + 7, Y + 5, 27);
  Pix(X + 6, Y + 10, 23); Pix(X + 6, Y + 11, 23);
End;

Procedure DrawCannon;
Var X, Y : LongInt;
Begin
  { fut (rangee 22) }
  X := CellX(YouX); Y := CellY(ScreenRow - 1);
  Rect(X + 4, Y + 3, X + 7, Y + CH_ - 1, 30);
  Rect(X + 5, Y + 2, X + 6, Y + CH_ - 1, 31);
  Rect(X + 5, Y + 2, X + 5, Y + CH_ - 1, 21);
  Rect(X + 4, Y + 1, X + 7, Y + 2, 29);
  { tourelle sur la terre (rangee 23) }
  Y := CellY(ScreenRow);
  Ell(X + 6, Y + 11, 6, 9, 30, True);
  Ell(X + 5, Y + 10, 5, 8, 28, True);
  Rect(X + 3, Y + 5, X + 4, Y + 6, 29);
  Rect(X, Y + 12, X + CW_ - 1, Y + CH_ - 1, 22);
  Pix(X + 2, Y + 14, 31); Pix(X + 6, Y + 14, 31); Pix(X + 9, Y + 14, 31);
End;

Procedure DrawShot(R, C : LongInt);
Var X, Y : LongInt;
Begin
  X := CellX(C); Y := CellY(R);
  Rect(X + 5, Y + 3, X + 6, Y + 12, 32);
  Rect(X + 5, Y + 4, X + 5, Y + 10, 33);
End;

{ --- rectangles a recopier --- }
Procedure AddDirty(X1, Y1, X2, Y2 : LongInt);
Begin
  If NDirty >= MaxDirty Then
  Begin
    NDirty := 1;
    DX1[0] := 0; DY1[0] := 0; DX2[0] := BW - 1; DY2[0] := BH - 1;
    Exit;
  End;
  DX1[NDirty] := X1; DY1[NDirty] := Y1; DX2[NDirty] := X2; DY2[NDirty] := Y2;
  Inc(NDirty);
End;

{ redessine le carreau (R, C) dans l'image : fond, objet, araignee }
Procedure DrawCell(R, C : LongInt);
Begin
  If NoDraw <> 0 Then Exit;
  If (R < 1) Or (R > ScreenRow) Or (C < 1) Or (C > ScreenCol) Then Exit;
  Case Scr[R, C] Of
    O_WALL : DrawStone(R, C);
    O_EARTH : DrawEarth(C);
  Else
    DrawSoil(R, C);
  End;
  Case Scr[R, C] Of
    O_WEAKMUSH : DrawMush(R, C, False, False);
    O_STRONGMUSH : DrawMush(R, C, True, False);
    O_WEAKSEG : DrawMush(R, C, False, True);
    O_STRONGSEG : DrawMush(R, C, True, True);
    O_CENT : DrawSeg(R, C);
    O_SHOT : DrawShot(R, C);
  End;
  If (R >= ScreenRow - 1) And (C = YouX) Then
  Begin
    If R = ScreenRow Then DrawEarth(C);
    DrawCannon;
  End;
  If (R = SpiderY) And (C = SpiderX) And (State <> 2) Then DrawSpider(R, C);
  AddDirty(CellX(C), CellY(R), CellX(C) + CW_ - 1, CellY(R) + CH_ - 1);
End;

Procedure DrawAll;
Var R, C : LongInt;
Begin
  For R := 1 To ScreenRow Do
    For C := 1 To ScreenCol Do DrawCell(R, C);
  NDirty := 0;
  AddDirty(0, 0, BW - 1, BH - 1);
End;

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawCounters;
Var S : String; K, X : LongInt;
Begin
  FBar(PnX + 2, 90, PnX + PW - 3, 124, CLR_WHITE);
  S := IStr(Score);
  If Length(S) > 7 Then S := Copy(S, Length(S) - 6, 7);
  BigText(PnX + PW - 8 - Length(S) * 16, 91, S, CLR_DARKGREEN, CLR_WHITE);
  FBar(PnX, 132, PnX + PW - 1, 200, CLR_PALEGRAY);
  OutTxt(PnX, 132, 'Vague : ' + IStr(Wave), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, 150, 'Vies :', CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To Lives - 1 Do
  Begin
    X := PnX + 56 + K * 12;
    FBar(X + 4, 151, X + 6, 158, CLR_DARKGRAY);
    FBar(X + 1, 159, X + 9, 165, CLR_BLUE);
    FBar(X + 3, 157, X + 7, 158, CLR_BLUE);
  End;
  OutTxt(PnX, 170, 'Champignons ' + IStr(NumMush), CLR_BLACK, CLR_PALEGRAY);
  If Best > 0 Then OutTxt(PnX, 186, 'Record : ' + IStr(Best), CLR_DARKRED, CLR_PALEGRAY);
End;

Procedure DrawPanel;
Begin
  BigText(PnX + (PW - 5 * 16) Div 2, 4, 'MILLE', CLR_DARKGREEN, CLR_PALEGRAY);
  BigText(PnX + (PW - 6 * 16) Div 2, 36, 'PATTES', CLR_DARKGREEN, CLR_PALEGRAY);
  OutTxt(PnX, 68, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, 86, PnX + PW - 1, 128, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, 87, PnX + PW - 2, 127, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, 88, PnX + PW - 3, 126, CLR_WHITE);
  DrawCounters;
  Button(PnX, 214, PW, 28, 'Nouvelle partie');
  Button(PnX, 248, PW, 28, 'Pause');
  OutTxt(PnX, 290, Chr(27) + ' ' + Chr(26) + ' : canon', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 306, 'Espace : tirer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 322, 'Souris : viser', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 338, 'P : pause', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 354, 'D : d' + Chr(130) + 'mo', CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawBanner;
Var W, X, Y : LongInt;
Begin
  If State = 0 Then Exit;
  W := Length(Banner1) * 16;
  If Length(Banner2) * 8 > W Then W := Length(Banner2) * 8;
  W := W + 40;
  X := OX + (BW - W) Div 2; Y := OY + 130;
  FBar(X, Y, X + W - 1, Y + 75, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + 75, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + 74, CLR_PALEGRAY, CLR_DARKGRAY);
  FBar(X + 2, Y + 2, X + W - 3, Y + 20, CLR_DARKBLUE);
  OutTxt(X + (W - 12 * 8) Div 2, Y + 3, 'Mille-pattes', CLR_WHITE, CLR_DARKBLUE);
  If State = 2 Then BigText(X + (W - Length(Banner1) * 16) Div 2, Y + 24, Banner1, CLR_DARKRED, CLR_PALEGRAY)
  Else BigText(X + (W - Length(Banner1) * 16) Div 2, Y + 24, Banner1, CLR_DARKGREEN, CLR_PALEGRAY);
  OutTxt(X + (W - Length(Banner2) * 8) Div 2, Y + 56, Banner2, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawBanner;
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
  NDirty := 0;
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure FlushScr(Counters : Boolean);
Var K : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  For K := 0 To NDirty - 1 Do BlitRect(Hps, DX1[K], DY1[K], DX2[K], DY2[K]);
  NDirty := 0;
  DrawBanner;
  If Counters Then
  Begin
    DrawCounters;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Partie (logique du prototype)                                         }
{ ==================================================================== }

Function RndR(Lb, Ub : LongInt) : LongInt;
Begin
  RndR := Lb + Rnd(Ub - Lb + 1);
End;

Procedure SetCell(R, C, O : LongInt);
Begin
  Scr[R, C] := O;
  DrawCell(R, C);
End;

Function NewSeg(R, C : LongInt) : LongInt;
Var K : LongInt;
Begin
  NewSeg := -1;
  For K := 0 To MaxSeg - 1 Do
    If SUsed[K] = 0 Then
    Begin
      SUsed[K] := 1; SR[K] := R; SC[K] := C; SNx[K] := -1; SPv[K] := -1;
      NewSeg := K;
      Exit;
    End;
End;

Procedure FreeSeg(S : LongInt);
Begin
  If S < 0 Then Exit;
  SUsed[S] := 0;
  If SegAt[SR[S], SC[S]] = S Then SegAt[SR[S], SC[S]] := -1;
End;

Procedure RemoveChain(K : LongInt);
Var I : LongInt;
Begin
  For I := K To NCh - 2 Do
  Begin
    KHead[I] := KHead[I + 1]; KTail[I] := KTail[I + 1]; KDir[I] := KDir[I + 1];
  End;
  Dec(NCh);
End;

{ insere un mille-pattes juste apres K dans la liste }
Function InsertChain(K : LongInt) : LongInt;
Var I : LongInt;
Begin
  If NCh >= MaxCh Then
  Begin
    InsertChain := -1;
    Exit;
  End;
  For I := NCh - 1 DownTo K + 1 Do
  Begin
    KHead[I + 1] := KHead[I]; KTail[I + 1] := KTail[I]; KDir[I + 1] := KDir[I];
  End;
  Inc(NCh);
  InsertChain := K + 1;
End;

Function ChainOf(S : LongInt) : LongInt;
Var K, T : LongInt;
Begin
  ChainOf := -1;
  For K := 0 To NCh - 1 Do
  Begin
    T := KHead[K];
    While T >= 0 Do
    Begin
      If T = S Then
      Begin
        ChainOf := K;
        Exit;
      End;
      T := SNx[T];
    End;
  End;
End;

{ efface tous les mille-pattes (vie perdue) }
Procedure ClearCents;
Var R, C, K : LongInt;
Begin
  For R := 1 To ScreenRow Do
    For C := 1 To ScreenCol Do
    Begin
      SegAt[R, C] := -1;
      If Scr[R, C] = O_CENT Then SetCell(R, C, O_BLANK);
    End;
  For K := 0 To MaxSeg - 1 Do SUsed[K] := 0;
  NCh := 0;
End;

Procedure AddScore(N : LongInt);
Begin
  Score := Score + N;
End;

Procedure ShowBanner(St : LongInt; S1, S2 : String);
Begin
  State := St; Banner1 := S1; Banner2 := S2;
  Redraw;
End;

Procedure ResetSpider;
Var R, C : LongInt;
Begin
  R := SpiderY; C := SpiderX;
  SpiderY := 2; SpiderX := 10; SpiderDY := 1; SpiderDX := 1;
  DrawCell(R, C);
  DrawCell(SpiderY, SpiderX);
End;

Procedure SaveIni; Forward;

{ vie perdue : araignee sur le canon, ou mille-pattes sur la terre }
Procedure LoseLife(Why : String);
Begin
  If Pos('araign', Why) > 0 Then Inc(DieSpider) Else Inc(DieCent);
  Snd(SN_LOSE);
  If (SoundOn = 0) And (TestMode = 0) And (Demo = 0) Then Dummy := WinAlarm(HWND_DESKTOP, 1);
  PadRumble(255, 255, 12);
  Dec(Lives);
  LostFlag := 1;
  If ShotGoing Then
  Begin
    ShotGoing := False;
    If Scr[ShotY, ShotX] = O_SHOT Then SetCell(ShotY, ShotX, O_BLANK);
  End;
  If Lives <= 0 Then
  Begin
    Lives := 0;
    Inc(GamesOver);
    SndD(SN_OVER, 700);
    If (Demo = 0) And (Score > Best) Then
    Begin
      Best := Score;
      SaveIni;
    End;
    If Demo <> 0 Then
    Begin
      Msg := 'D' + Chr(130) + 'monstration : ' + IStr(Score) + ' points (vague ' + IStr(Wave) + '). Une autre ' +
             'partie suit.';
      ShowBanner(2, 'Partie termin' + Chr(130) + 'e', 'D' + Chr(130) + 'monstration : une autre partie suit');
    End
    Else
    Begin
      Msg := Why + ' Partie termin' + Chr(130) + 'e : ' + IStr(Score) + ' points (vague ' + IStr(Wave) + ').';
      ShowBanner(2, 'Partie termin' + Chr(130) + 'e', 'Espace ou F2 : nouvelle partie');
    End;
    Exit;
  End;
  ResetSpider;
  Msg := Why + ' Il reste ' + IStr(Lives) + ' vie(s).';
  If Demo <> 0 Then ShowBanner(1, 'Canon perdu !', 'D' + Chr(130) + 'monstration : la partie reprend')
  Else ShowBanner(1, 'Canon perdu !', 'Espace ou clic : continuer');
End;

{ un pas du mille-pattes K : nouvelle tete en (R, C), la queue s'en va }
Procedure AddHead(K, R, C : LongInt);
Var S, T, OldH : LongInt;
Begin
  S := NewSeg(R, C);
  If S < 0 Then Exit;
  OldH := KHead[K];
  SNx[S] := OldH; SPv[OldH] := S; KHead[K] := S;
  T := KTail[K];
  SetCell(SR[T], SC[T], O_BLANK);
  SegAt[SR[T], SC[T]] := -1;
  KTail[K] := SPv[T];
  SNx[KTail[K]] := -1;
  SUsed[T] := 0;
  SegAt[R, C] := S;
  SetCell(R, C, O_CENT);
  If (OldH <> T) And (SUsed[OldH] <> 0) Then DrawCell(SR[OldH], SC[OldH]);
End;

Function IsMush(O : LongInt) : Boolean;
Begin
  IsMush := (O = O_WEAKMUSH) Or (O = O_STRONGMUSH) Or (O = O_WEAKSEG) Or (O = O_STRONGSEG);
End;

{ MoveThisCent du prototype ; resultat False si une vie a ete perdue }
Function MoveThisCent(K : LongInt) : Boolean;
Var Hr, Hc, D, Dir, O : LongInt;
Begin
  MoveThisCent := True;
  Hr := SR[KHead[K]]; Hc := SC[KHead[K]]; D := KDir[K];
  O := Scr[Hr, Hc + D];
  If O = O_BLANK Then AddHead(K, Hr, Hc + D)
  Else If (O = O_WALL) Or (O = O_CENT) Or IsMush(O) Then
  Begin
    O := Scr[Hr + 1, Hc];
    If IsMush(O) Then
    Begin
      If Scr[Hr + 1, Hc + D] = O_BLANK Then AddHead(K, Hr + 1, Hc + D)
      Else
      Begin
        KDir[K] := -D; D := -D;
        If Scr[Hr + 1, Hc + D] = O_BLANK Then AddHead(K, Hr + 1, Hc + D)
        Else
        Begin
          Case RndR(1, 3) Of
            1 : Dir := 1;
            2 : Dir := -1;
          Else
            Dir := 0;
          End;
          If IsMush(Scr[Hr + 1, Hc + Dir]) Then
          Begin
            If (Scr[Hr + 1, Hc + Dir] = O_STRONGMUSH) Or (Scr[Hr + 1, Hc + Dir] = O_WEAKMUSH) Then Dec(NumMush);
            AddHead(K, Hr + 1, Hc + Dir);
          End;
        End;
      End;
    End
    Else If O = O_BLANK Then
    Begin
      KDir[K] := -D;
      AddHead(K, Hr + 1, Hc);
    End
    Else If (O = O_CANNON) Or (O = O_EARTH) Then
    Begin
      MoveThisCent := False;
      ClearCents;
      Dec(NumCent);
      LoseLife('Le mille-pattes est descendu sur terre !');
    End;
  End
  Else If O = O_CANNON Then
  Begin
    MoveThisCent := False;
    ClearCents;
    Dec(NumCent);
    LoseLife('Le mille-pattes a atteint le canon !');
  End;
End;

Procedure NewCentipede;
Var Len, Cnt, S, Prev, Col : LongInt;
Begin
  Inc(NumCent);
  Wave := NumCent;
  MoveWhen := InitMoveWhen - NumCent + Speed;
  If MoveWhen <= 1 Then MoveWhen := 2;
  Len := InitLenCent + NumCent;
  If Len >= 37 Then Len := 37;
  NCh := 1; KHead[0] := -1; KTail[0] := -1; KDir[0] := -1;
  Prev := -1;
  For Cnt := 1 To Len Do
  Begin
    Col := 39 - Len + Cnt - 1 + 1;
    If Col < 2 Then Col := 2;
    S := NewSeg(2, Col);
    If S < 0 Then Break;
    If KHead[0] < 0 Then KHead[0] := S;
    SPv[S] := Prev;
    If Prev >= 0 Then SNx[Prev] := S;
    Scr[2, Col] := O_CENT; SegAt[2, Col] := S;
    Prev := S;
  End;
  KTail[0] := Prev;
  For Col := 2 To 39 Do DrawCell(2, Col);
  Msg := 'Vague ' + IStr(Wave) + ' : un mille-pattes de ' + IStr(Len) + ' anneaux arrive !';
  If Wave > 1 Then
  Begin
    { apres l'arpege de la vague finie }
    If WaveDone <> 0 Then SndD(SN_WAVE, 430) Else Snd(SN_WAVE);
  End;
  WaveDone := 0;
End;

Procedure MoveCentipede;
Var I, Cnt : LongInt;
Begin
  If NCh = 0 Then
  Begin
    NewCentipede;
    Exit;
  End;
  I := 0;
  While I < NCh Do
  Begin
    Cnt := 0;
    While (Cnt < NumMoves Mod MoveWhen) And (I < NCh) Do
    Begin
      Inc(I); Inc(Cnt);
    End;
    If I < NCh Then
    Begin
      If Not MoveThisCent(I) Then Exit;
      While (Cnt < MoveWhen) And (I < NCh) Do
      Begin
        Inc(I); Inc(Cnt);
      End;
    End;
  End;
End;

{ DeleteSegment du prototype : l'anneau touche devient un champignon }
Procedure DeleteSegment(R, C : LongInt);
Var S, K, N, H : LongInt;
Begin
  S := SegAt[R, C];
  If S < 0 Then Exit;
  K := ChainOf(S);
  SegAt[R, C] := -1;
  Scr[R, C] := O_STRONGSEG;
  If K < 0 Then
  Begin
    SUsed[S] := 0;
    DrawCell(R, C);
    Exit;
  End;
  If KHead[K] = S Then
  Begin
    If SNx[S] < 0 Then RemoveChain(K)
    Else
    Begin
      KHead[K] := SNx[S]; SPv[KHead[K]] := -1;
      DrawCell(SR[KHead[K]], SC[KHead[K]]);
    End;
  End
  Else If KTail[K] = S Then
  Begin
    KTail[K] := SPv[S]; SNx[KTail[K]] := -1;
  End
  Else
  Begin
    { au milieu : deux mille-pattes, et ils accelerent }
    Dec(MoveWhen);
    If MoveWhen <= 1 Then MoveWhen := 2;
    N := InsertChain(K);
    If N >= 0 Then
    Begin
      H := SNx[S];
      KHead[N] := H; SPv[H] := -1;
      KTail[N] := KTail[K];
      If Scr[SR[H], SC[H] + 1] = O_STRONGMUSH Then KDir[N] := 1 Else KDir[N] := -1;
      KTail[K] := SPv[S]; SNx[KTail[K]] := -1;
      DrawCell(SR[H], SC[H]);
    End;
  End;
  SUsed[S] := 0;
  DrawCell(R, C);
  { dernier anneau : vague finie }
  If NCh = 0 Then
  Begin
    Snd(SN_WEND);
    WaveDone := 1;
    PadRumble(120, 120, 5);
  End;
End;

Procedure MoveShot;
Var Cnt : LongInt;
Begin
  For Cnt := 1 To 2 Do
    If ShotGoing Then
    Begin
      If Scr[ShotY, ShotX] = O_SHOT Then SetCell(ShotY, ShotX, O_BLANK);
      Dec(ShotY);
      Case Scr[ShotY, ShotX] Of
        O_BLANK : SetCell(ShotY, ShotX, O_SHOT);
        O_WEAKSEG :
          Begin
            SetCell(ShotY, ShotX, O_BLANK);
            ShotGoing := False; AddScore(10);
            Snd(SN_MDEAD);
          End;
        O_WEAKMUSH :
          Begin
            Dec(NumMush);
            SetCell(ShotY, ShotX, O_BLANK);
            ShotGoing := False; AddScore(10);
            Snd(SN_MDEAD);
          End;
        O_STRONGMUSH :
          Begin
            SetCell(ShotY, ShotX, O_WEAKMUSH);
            ShotGoing := False;
            Snd(SN_MHIT);
          End;
        O_STRONGSEG :
          Begin
            SetCell(ShotY, ShotX, O_WEAKSEG);
            ShotGoing := False;
            Snd(SN_MHIT);
          End;
        O_CENT :
          Begin
            AddScore(100);
            Snd(SN_SEG);
            DeleteSegment(ShotY, ShotX);
            ShotGoing := False;
          End;
      Else
        ShotGoing := False;
      End;
    End;
End;

Procedure Fire;
Begin
  If (State <> 0) Or ShotGoing Then Exit;
  ShotGoing := True;
  ShotY := ScreenRow - 1; ShotX := YouX;
  Snd(SN_SHOT);
  Inc(Shots);
  AddScore(-2);
End;

{ deplace le canon de M colonnes (bloque par les champignons) }
Procedure MoveCannon(M : LongInt);
Var Nx, St, Old : LongInt;
Begin
  If (State <> 0) Or (M = 0) Then Exit;
  If M > 0 Then St := 1 Else St := -1;
  While M <> 0 Do
  Begin
    Nx := YouX + St;
    If (Nx <= 1) Or (Nx >= ScreenCol) Then Exit;
    If Scr[ScreenRow - 1, Nx] = O_CENT Then
    Begin
      ClearCents; Dec(NumCent);
      LoseLife('Le canon a heurt' + Chr(130) + ' le mille-pattes !');
      Exit;
    End;
    If (Scr[ScreenRow - 1, Nx] <> O_BLANK) And (Scr[ScreenRow - 1, Nx] <> O_SHOT) Then Exit;
    Old := YouX;
    Scr[ScreenRow - 1, Old] := O_BLANK; Scr[ScreenRow, Old] := O_EARTH;
    YouX := Nx;
    Scr[ScreenRow - 1, YouX] := O_CANNON; Scr[ScreenRow, YouX] := O_CANNON;
    DrawCell(ScreenRow - 1, Old); DrawCell(ScreenRow, Old);
    DrawCell(ScreenRow - 1, YouX); DrawCell(ScreenRow, YouX);
    If (SpiderY >= ScreenRow - 1) And (SpiderX = YouX) Then
    Begin
      LoseLife('L''araign' + Chr(130) + 'e a d' + Chr(130) + 'truit le canon !');
      Exit;
    End;
    M := M - St;
  End;
End;

Procedure MoveSpider;
Var O, R, C : LongInt;
Begin
  R := SpiderY; C := SpiderX;
  O := Scr[R, C];
  If O = O_CANNON Then
  Begin
    LoseLife('L''araign' + Chr(130) + 'e a d' + Chr(130) + 'truit le canon !');
    Exit;
  End;
  { elle seme des champignons dans le bas du terrain }
  If (O = O_BLANK) And (R < ScreenRow - 1) And (R > ScreenRow Div 3) And (NumMush < InitNumMushs) Then
    If RndR(1, ScreenRow - R) = 1 Then
    Begin
      Scr[R, C] := O_STRONGMUSH;
      Inc(NumMush);
      Snd(SN_SOW);
    End;
  O := Scr[R + SpiderDY, C + SpiderDX];
  If (O = O_WALL) Or (O = O_EARTH) Then
  Begin
    If (R + SpiderDY = ScreenRow) Or (R + SpiderDY = 1) Then SpiderDY := -SpiderDY;
    If (C + SpiderDX = ScreenCol) Or (C + SpiderDX = 1) Then SpiderDX := -SpiderDX;
    DrawCell(R, C);
    Exit;
  End;
  If O = O_CANNON Then
  Begin
    LoseLife('L''araign' + Chr(130) + 'e a d' + Chr(130) + 'truit le canon !');
    Exit;
  End;
  SpiderY := R + SpiderDY; SpiderX := C + SpiderDX;
  DrawCell(R, C);
  DrawCell(SpiderY, SpiderX);
End;

Procedure SetUp;
Var R, C, Cnt : LongInt;
Begin
  Score := 50; Lives := 3; NumMoves := 1; NumCent := 0; Wave := 1; NCh := 0; LostFlag := 0;
  ShotGoing := False; Target := 0; SpiderT := 0; WaveDone := 0;
  For C := 0 To MaxSeg - 1 Do SUsed[C] := 0;
  For R := 1 To ScreenRow Do
    For C := 1 To ScreenCol Do
    Begin
      SegAt[R, C] := -1;
      If (R = 1) Or (C = 1) Or (C = ScreenCol) Then Scr[R, C] := O_WALL
      Else If R = ScreenRow Then Scr[R, C] := O_EARTH
      Else Scr[R, C] := O_BLANK;
    End;
  Cnt := 0;
  While Cnt < InitNumMushs Do
  Begin
    R := RndR(3, ScreenRow - 2); C := RndR(2, ScreenCol - 1);
    If Scr[R, C] = O_BLANK Then
    Begin
      Scr[R, C] := O_STRONGMUSH;
      Inc(Cnt);
    End;
  End;
  NumMush := InitNumMushs;
  YouX := 20;
  Scr[ScreenRow - 1, YouX] := O_CANNON; Scr[ScreenRow, YouX] := O_CANNON;
  SpiderY := 2; SpiderX := 10; SpiderDY := 1; SpiderDX := 1;
  DrawAll;
End;

Procedure NewGame;
Begin
  State := 1;
  SetUp;
  Msg := 'Emp' + Chr(136) + 'chez le mille-pattes de descendre sur terre. M' + Chr(130) + 'fiez-vous de ' +
         'l''araign' + Chr(130) + 'e !';
  ShowBanner(1, 'Mille-pattes', 'Espace ou clic : commencer');
End;

Procedure Resume;
Begin
  If State = 2 Then
  Begin
    NewGame;
    Exit;
  End;
  If State = 0 Then Exit;
  State := 0;
  DrawAll;
  Redraw;
End;

Procedure TogglePause;
Begin
  If State = 0 Then
  Begin
    Msg := 'Pause.';
    ShowBanner(1, 'Pause', 'Espace, P ou clic : reprendre');
  End
  Else If State = 1 Then Resume;
End;

{ colonne C dangereuse pour le canon : l'araignee y passe bientot }
Function Danger(C : LongInt) : Boolean;
Var D, Land, K : LongInt;
Begin
  Danger := True;
  { araignee : pres du canon, ou en descente vers sa colonne d'arrivee }
  If (SpiderY >= ScreenRow - 4) And (Abs(SpiderX - C) <= 2) Then Exit;
  If (SpiderDY > 0) And (SpiderY >= ScreenRow - 9) Then
  Begin
    D := ScreenRow - 1 - SpiderY;
    Land := SpiderX + SpiderDX * D;
    If Land < 2 Then Land := 4 - Land;
    If Land > ScreenCol - 1 Then Land := 2 * (ScreenCol - 1) - Land;
    If Abs(Land - C) <= 1 Then Exit;
  End;
  Danger := False;
End;

{ ancien pilote (avant la demande 201), garde pour l'essai de
  comparaison : sous l'anneau le plus bas, et tirer sans arret }
Procedure OldAuto;
Var K, S, BestR, BestC : LongInt;
Begin
  BestR := 0; BestC := YouX;
  For K := 0 To NCh - 1 Do
  Begin
    S := KHead[K];
    While S >= 0 Do
    Begin
      If SR[S] > BestR Then
      Begin
        BestR := SR[S]; BestC := SC[S];
      End;
      S := SNx[S];
    End;
  End;
  If BestC < YouX Then MoveCannon(-1) Else If BestC > YouX Then MoveCannon(1);
  If State = 0 Then Fire;
End;

{ pilote du canon (demonstration et canon automatique) : vers la colonne
  de l'anneau le plus bas (le plus proche en cas d'egalite), dans les
  limites de la rangee du canon (les champignons y bloquent) ; il ne fait
  pas un pas vers une colonne ou l'araignee passe bientot et quitte une
  telle colonne du cote le plus sur ; il tire sans arret }
Procedure AutoPlay;
Var K, S, Lo, Hi, Tc, Br, St : LongInt;
Begin
  If AutoKind <> 0 Then
  Begin
    OldAuto;
    Exit;
  End;
  Lo := YouX;
  While (Lo - 1 > 1) And ((Scr[ScreenRow - 1, Lo - 1] = O_BLANK) Or (Scr[ScreenRow - 1, Lo - 1] = O_SHOT)) Do
    Dec(Lo);
  Hi := YouX;
  While (Hi + 1 < ScreenCol) And ((Scr[ScreenRow - 1, Hi + 1] = O_BLANK) Or (Scr[ScreenRow - 1, Hi + 1] = O_SHOT)) Do
    Inc(Hi);
  { anneau le plus bas au-dessus du canon (rangee 21 au plus : ceux de la
    rangee du canon ne peuvent pas etre tires) }
  Br := 0; Tc := YouX;
  For K := 0 To NCh - 1 Do
  Begin
    S := KHead[K];
    While S >= 0 Do
    Begin
      If SR[S] < ScreenRow - 1 Then
        If (SR[S] > Br) Or ((SR[S] = Br) And (Abs(SC[S] - YouX) < Abs(Tc - YouX))) Then
        Begin
          Br := SR[S]; Tc := SC[S];
        End;
      S := SNx[S];
    End;
  End;
  If Tc < Lo Then Tc := Lo;
  If Tc > Hi Then Tc := Hi;
  If Tc < YouX Then St := -1 Else If Tc > YouX Then St := 1 Else St := 0;
  If Danger(YouX) Then
  Begin
    { fuir : le cote sur, de preference vers la cible ; sinon loin de l'araignee }
    If (St = 0) Or (YouX + St < Lo) Or (YouX + St > Hi) Or Danger(YouX + St) Then
    Begin
      If (YouX - 1 >= Lo) And Not Danger(YouX - 1) Then St := -1
      Else If (YouX + 1 <= Hi) And Not Danger(YouX + 1) Then St := 1
      Else If (SpiderX >= YouX) And (YouX - 1 >= Lo) Then St := -1
      Else If YouX + 1 <= Hi Then St := 1
      Else St := -1;
    End;
  End
  Else If (St <> 0) And Danger(YouX + St) Then St := 0;
  If St <> 0 Then MoveCannon(St);
  If State <> 0 Then Exit;
  Fire;
End;

Procedure TimerTick;
Var S0, L0 : LongInt;
Begin
  If State <> 0 Then Exit;
  S0 := Score; L0 := Lives;
  Inc(NumMoves);
  MoveCentipede;
  If State <> 0 Then Exit;
  If NumMoves Mod 3 = 0 Then
  Begin
    MoveSpider;
    If State <> 0 Then Exit;
  End;
  { l'araignee rode dans le bas du terrain : gazouillis toutes les 0,5 s }
  If SpiderY > ScreenRow * 2 Div 3 Then
  Begin
    Inc(SpiderT);
    If SpiderT Mod 12 = 1 Then Snd(SN_SPIDER);
  End
  Else SpiderT := 0;
  If (Auto <> 0) Or (Demo <> 0) Then AutoPlay
  Else If (Target > 0) And (Target <> YouX) Then
  Begin
    If Target < YouX Then MoveCannon(-1) Else MoveCannon(1);
  End;
  If State <> 0 Then Exit;
  If ShotGoing Then MoveShot;
  FlushScr((Score <> S0) Or (Lives <> L0) Or (NumMoves Mod 25 = 0));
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
  SetMark(CM_SLOW, Speed = 3); SetMark(CM_NORMAL, Speed = 0); SetMark(CM_FAST, Speed = -3);
  SetMark(CM_AUTO, Auto <> 0);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, Demo <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Mille-pattes - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Mille-pattes'));
End;

Procedure SetSpeed(V : LongInt);
Begin
  MoveWhen := MoveWhen - Speed + V;
  If MoveWhen <= 1 Then MoveWhen := 2;
  Speed := V;
  SetMarks;
End;

{ ==================================================================== }
{ Reglages : CENTIPED.INI, a cote de CENTIPED.EXE (sinon C:\)           }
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
  IniPath := S + 'CENTIPED.INI';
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
  IniPut('[Mille-pattes]');
  IniPut('Vitesse=' + IStr(Speed));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  IniPut('Record=' + IStr(Best));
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
  Val(Copy(S, P + 1, 12), X, E);
  If E <> 0 Then Exit;
  If Key = 'VITESSE' Then
  Begin
    If (X = -3) Or (X = 0) Or (X = 3) Then Speed := X;
  End
  Else If Key = 'SON' Then SoundOn := Ord(X <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(X <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(X <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(X - 1, 3))
  Else If Key = 'RECORD' Then
  Begin
    If (X >= 0) And (X < 100000000) Then Best := X;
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
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
End;

{ ==================================================================== }
{ Demonstration                                                         }
{ ==================================================================== }

{ Partie -> Demonstration : l'ordinateur pilote le canon }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; DemoWait := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
  Resume;
  Msg := 'D' + Chr(130) + 'monstration : l''ordinateur pilote le canon (clic ou touche : arr' + Chr(136) + 't).';
  FlushScr(True);
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  une nouvelle partie attend le joueur }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0; DemoWait := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ demonstration : apres un canon perdu, la partie reprend ; apres la fin,
  une autre commence }
Procedure DemoTick;
Begin
  If (Demo = 0) Or (State = 0) Then Exit;
  If DemoWait <= 0 Then
  Begin
    If State = 2 Then DemoWait := DemoGame Else DemoWait := DemoLife;
    Exit;
  End;
  Dec(DemoWait);
  If DemoWait > 0 Then Exit;
  If State = 2 Then
  Begin
    NewGame;
    Resume;
    Msg := 'D' + Chr(130) + 'monstration : nouvelle partie (clic ou touche : arr' + Chr(136) + 't).';
    FlushScr(True);
  End
  Else Resume;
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
  PadConn := 0; PadPrev := 0; PadDir := 0; PadAcc := 0; PadPause := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (canon ; 1 et 3, 4 et 6, 7 et 9 pour aller plus ' +
       'vite), Espace ou fl' + Chr(138) + 'che haut (tirer ; tenue : tir continu ; aussi commencer ou ' +
       'reprendre), P (pause), F2 ou N (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) +
       'gles).' + Chr(10) + Chr(10));
  LAdd('Souris : le canon suit la souris, clic : tirer (ou commencer, reprendre) ; boutons Nouvelle partie et ' +
       'Pause du panneau.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : stick gauche (le canon va d''autant plus vite qu''on ' +
       'l''incline), croix ou chapeau (canon) ; A, g' + Chr(131) + 'chette droite ou croix vers le haut, tenus ' +
       '(tir continu ; A commence aussi la partie), ');
  LAdd('Start (pause, reprendre, commencer), Y (nouvelle partie ; en jeu, la premi' + Chr(138) + 're pression met ' +
       'en pause), Affichage (d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur pilote le canon ; apr' + Chr(138) + 's un ' +
       'canon perdu la partie reprend, et les parties s''encha' + Chr(140) + 'nent. Un clic, une touche, la ' +
       'manette ou le menu l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Mille-pattes - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande des menus Partie et Options arrete la demonstration
    (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  Case Id Of
    CM_NEW : NewGame;
    CM_PAUSE : TogglePause;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_AUTO :
      Begin
        Auto := 1 - Auto;
        SetMarks;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_SLOW :
      Begin
        SetSpeed(3);
        SaveIni;
      End;
    CM_NORMAL :
      Begin
        SetSpeed(0);
        SaveIni;
      End;
    CM_FAST :
      Begin
        SetSpeed(-3);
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
    CM_PADINFO :
      Begin
        If State = 0 Then TogglePause;
        PadStatus;
      End;
    CM_KEYS :
      Begin
        If State = 0 Then TogglePause;
        ShowKeys;
      End;
    CM_RULES :
      Begin
        If State = 0 Then TogglePause;
        LClr;
        LAdd('Emp' + Chr(136) + 'chez le mille-pattes de descendre sur terre. Tirez-lui dessus ; touch' +
             Chr(130) + ' au milieu, il se coupe en deux mille-pattes, qui vont plus vite. Chaque anneau ' +
             'touch' + Chr(130) + ' devient un champignon (violet). Un champignon tient deux tirs. ');
        LAdd('M' + Chr(130) + 'fiez-vous de l''araign' + Chr(130) + 'e : elle ne peut pas ' + Chr(136) +
             'tre tu' + Chr(130) + 'e, s' + Chr(138) + 'me des champignons et d' + Chr(130) +
             'truit le canon au contact. Un mille-pattes qui atteint la terre co' + Chr(150) +
             'te aussi une vie ; vous en avez trois.' +
             Chr(10) + Chr(10));
        LAdd('Pointage : 50 au d' + Chr(130) + 'part, -2 par tir, +10 par champignon d' + Chr(130) + 'truit, ' +
             '+100 par anneau.' + Chr(10) + Chr(10));
        LAdd('Clavier : fl' + Chr(138) + 'ches (ou 1 3, 4 6, 7 9 pour aller plus vite), Espace (tirer), P ' +
             '(pause), F2 (nouvelle partie). Souris : le canon suit la souris, clic pour tirer.' + Chr(10) +
             'Manette, sons et d' + Chr(130) + 'monstration : Aide, Commandes.');
        Dummy := LMsgBox('Mille-pattes - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT :
      Begin
        If State = 0 Then TogglePause;
        Dummy := Ask('Mille-pattes pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                     'CENTIPED.PAS de 7iles (2024, mode texte) et dessin' + Chr(130) + ' en couleur ; sons, ' +
                     'manette de jeu et d' + Chr(130) + 'monstration.' + Chr(10) +
                     'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                     'A propos de Mille-pattes', MB_OK Or MB_INFORMATION);
      End;
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut ; gachette droite RT) -> canon, tir et commandes ; appele
  a chaque tic par PadPoll (et par les essais /TEST avec des etats
  fabriques) }
Procedure PadApply(B, Hat, LX, LY, RT : LongInt);
Var Nw, Dir, Sp : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then Dir := Dir Or 2;
  If LX < -PadDead Then Dir := Dir Or 16;
  If LX > PadDead Then Dir := Dir Or 32;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir <> 0) And (Dir <> PadDir)) Or (Abs(LX) > PadStick) Then
    Begin
      StopDemo;
      PadDir := Dir; PadAcc := 0;
    End;
    Exit;
  End;
  { boutons, a l'appui }
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    StartDemo;
    Exit;
  End;
  If (Nw And GB_Y) <> 0 Then
  Begin
    If State = 0 Then
    Begin
      TogglePause;
      Msg := 'Pause. Y : nouvelle partie ; Start ou A : reprendre.';
      Redraw;
    End
    Else NewGame;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    If State = 0 Then TogglePause Else Resume;
    Exit;
  End;
  If State <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then Resume;
    PadDir := Dir; PadAcc := 0;
    Exit;
  End;
  { deplacement : croix a vitesse fixe (tout de suite a l'appui), stick
    d'autant plus vite qu'il est incline }
  Sp := 0;
  If (Dir And 3) <> 0 Then
  Begin
    If (Dir And 3) <> (PadDir And 3) Then PadAcc := 1000;
    If (Dir And 1) <> 0 Then Sp := -PadCross Else Sp := PadCross;
  End
  Else If (Dir And 48) <> 0 Then
  Begin
    If (Dir And 48) <> (PadDir And 48) Then PadAcc := 0;
    Sp := (MinL(Abs(LX), 32767) - PadDead) * 1000 Div (32767 - PadDead);
    If LX < 0 Then Sp := -Sp;
  End;
  If Sp = 0 Then PadAcc := 0
  Else
  Begin
    Target := 0;
    PadAcc := PadAcc + Abs(Sp);
    If PadAcc >= 1000 Then
    Begin
      PadAcc := PadAcc - 1000;
      If Sp < 0 Then MoveCannon(-1) Else MoveCannon(1);
    End;
  End;
  PadDir := Dir;
  If State <> 0 Then Exit;
  { tir tenu : A, gachette droite, croix ou chapeau vers le haut }
  If ((B And (GB_A Or GB_UP)) <> 0) Or (RT > 100) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (LY > PadStick) Then Fire;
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
    PadConn := Cn; PadDir := 0; PadAcc := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    FlushScr(True);
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3], GpSt[7]);
End;

{ tic de la minuterie (40 ms) ; rien tant qu'une boite de message est
  ouverte }
Procedure Tick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  If Modal <> 0 Then Exit;
  PadPoll;
  If Modal = 0 Then
  Begin
    DemoTick;
    TimerTick;
  End;
  SndCommit;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Function MouseCol(Mx : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := (Mx - OX) Div CW_ + 1;
  If C < 2 Then C := 2;
  If C > ScreenCol - 1 Then C := ScreenCol - 1;
  MouseCol := C;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) Then
  Begin
    If State <> 0 Then
    Begin
      Resume;
      Exit;
    End;
    Target := MouseCol(X);
    Fire;
    Exit;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 214) And (Y < 242) Then Command(CM_NEW)
    Else If (Y >= 248) And (Y < 276) Then Command(CM_PAUSE);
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
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_PAUSE Then Begin TogglePause; Exit; End;
    If Vk = VK_LEFT Then Begin Target := 0; MoveCannon(-1); FlushScr(False); Exit; End;
    If Vk = VK_RIGHT Then Begin Target := 0; MoveCannon(1); FlushScr(False); Exit; End;
    If (Vk = VK_SPACE) Or (Vk = VK_UP) Then
    Begin
      If State = 0 Then Fire Else Resume;
      Exit;
    End;
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin Resume; Exit; End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Target := 0;
    Case UpCase(Chr(Ch)) Of
      '1', '<', ',' : MoveCannon(-1);
      '3', '>', '.' : MoveCannon(1);
      '4' : MoveCannon(-2);
      '6' : MoveCannon(2);
      '7' : MoveCannon(-3);
      '9' : MoveCannon(3);
      '2', '5', '8', ' ' : If State = 0 Then Fire Else Resume;
      'P' : TogglePause;
      'N' : NewGame;
      'D' : StartDemo;
    Else
      KeyChar := False;
    End;
    If State = 0 Then FlushScr(False);
    Exit;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; X, Y : LongInt;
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
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If (State = 0) And (Demo = 0) And (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) Then
          Target := MouseCol(X);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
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

Function SndMs(N : LongInt) : LongInt;
Begin
  SndMs := SndLen[N] * 1000 Div SndRate;
End;

Procedure LiveReset;
Var K : LongInt;
Begin
  For K := 0 To LiveMax - 1 Do Live[K] := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveLen := 0; LivePeak := 0; LiveFresh := 0; PendN := 0;
End;

Procedure SndZero;
Var K : LongInt;
Begin
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
End;

Procedure Pad(B, Hat, LX, LY, RT : LongInt);
Begin
  PadApply(B, Hat, LX, LY, RT);
End;

{ appui puis repos }
Procedure PadPress(B : LongInt);
Begin
  Pad(B, -1, 0, 0, 0); Pad(0, -1, 0, 0, 0);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

{ terrain vide (bordure, terre, canon en colonne 20), sans mille-pattes }
Procedure EmptyField;
Var R, C : LongInt;
Begin
  ClearCents;
  For R := 2 To ScreenRow - 1 Do
    For C := 2 To ScreenCol - 1 Do Scr[R, C] := O_BLANK;
  For C := 2 To ScreenCol - 1 Do Scr[ScreenRow, C] := O_EARTH;
  YouX := 20;
  Scr[ScreenRow - 1, YouX] := O_CANNON; Scr[ScreenRow, YouX] := O_CANNON;
  NumMush := 0; ShotGoing := False;
  SpiderY := 2; SpiderX := 10; SpiderDX := 1; SpiderDY := 1;
End;

{ tire et fait avancer le tir jusqu'a ce qu'il s'arrete }
Procedure ShootOut;
Var K : LongInt;
Begin
  Fire;
  K := 0;
  While ShotGoing And (K < 30) Do
  Begin
    MoveShot;
    Inc(K);
  End;
  SndCommit;
End;

{ une partie de demonstration (minuterie simulee) ; rend les tics ;
  Lost : tics entre un canon perdu et la reprise (le plus long) }
Function DemoPlay(Var Lost : LongInt) : LongInt;
Var T, G0, T0 : LongInt;
Begin
  T := 0; G0 := GamesOver; Lost := 0; T0 := -1;
  While (GamesOver = G0) And (T < 60000) Do
  Begin
    Tick; Inc(T);
    If (State = 1) And (T0 < 0) Then T0 := T;
    If (State = 0) And (T0 >= 0) Then
    Begin
      If T - T0 > Lost Then Lost := T - T0;
      T0 := -1;
    End;
  End;
  DemoPlay := T;
End;

Procedure RunTests;
Var K, T, L, E, S0, Y0, Lost, Sum, SumOld, Mn, Mx, W, Tk, G : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('CENTIPED /TEST : Mille-pattes (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1; Auto := 0; NoDraw := 1; Speed := 0;
  MakeSounds;

  { TEST1 : sons (aucun muet, courts pour l'arcade), limite par tic,
    relance de MDM un tic sur deux, fin d'un son gardee }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; tir ' + IStr(SndMs(SN_SHOT)) + ' ms, champignon ' +
         IStr(SndMs(SN_MHIT)) + ' et ' + IStr(SndMs(SN_MDEAD)) + ' ms, anneau ' + IStr(SndMs(SN_SEG)) +
         ' ms, araignee ' + IStr(SndMs(SN_SPIDER)) + ' ms, canon perdu ' + IStr(SndMs(SN_LOSE)) + ' ms, fin ' +
         IStr(SndMs(SN_OVER)) + ' ms');
  If (SndMs(SN_SHOT) > 80) Or (SndMs(SN_MHIT) > 80) Or (SndMs(SN_SEG) > 200) Or (SndMs(SN_MDEAD) > 120) Then
    Bad('sons d''arcade trop longs');
  { six demandes dans un tic : les trois plus importantes }
  LiveReset; SndZero;
  Snd(SN_SPIDER); Snd(SN_SHOT); Snd(SN_SOW); Snd(SN_SEG); Snd(SN_MHIT); Snd(SN_WEND);
  SndCommit;
  If (SndCnt[SN_WEND] <> 1) Or (SndCnt[SN_SEG] <> 1) Or (SndCnt[SN_MHIT] <> 1) Or (SndCnt[SN_SHOT] <> 0) Or
     (SndCnt[SN_SPIDER] <> 0) Then Bad('choix des trois sons du tic');
  { rien ne jouait : depart tout de suite ; puis un tic sur deux }
  LiveReset; L := LivePlays;
  Snd(SN_SHOT); SndCommit;
  If LivePlays <> L + 1 Then Bad('premier son pas parti tout de suite');
  Inc(LiveTicks); Snd(SN_MHIT); SndCommit;
  If LivePlays <> L + 1 Then Bad('MDM relance au tic suivant');
  Inc(LiveTicks); SndCommit;
  If LivePlays <> L + 2 Then Bad('MDM pas relance apres deux tics');
  { la fin d'un son long reste sous le suivant }
  LiveReset; Snd(SN_LOSE); SndCommit;
  For K := 1 To 4 Do Inc(LiveTicks);
  Snd(SN_SHOT); SndCommit;
  E := SndLen[SN_LOSE] - 4 * TickMs * SndRate Div 1000;
  If Abs(LiveLen - E) > 2 Then Bad('fin du son precedent perdue : ' + IStr(LiveLen) + ' au lieu de ' + IStr(E));
  Verdict('sons (' + IStr(NSnd) + ' sons, trois par tic, MDM un tic sur deux, melange)');

  { TEST2 : logique du jeu et sons qui l'accompagnent }
  Seed := 2010; SetUp; State := 0; EmptyField; SndZero; LiveReset;
  Scr[10, 20] := O_STRONGMUSH; NumMush := 1; S0 := Score;
  ShootOut;
  If (Scr[10, 20] <> O_WEAKMUSH) Or (SndCnt[SN_SHOT] <> 1) Or (SndCnt[SN_MHIT] <> 1) Then Bad('champignon entame');
  ShootOut;
  If (Scr[10, 20] <> O_BLANK) Or (NumMush <> 0) Or (SndCnt[SN_MDEAD] <> 1) Or (Score <> S0 - 4 + 10) Then
    Bad('champignon detruit (pointage ' + IStr(Score - S0) + ')');
  { mille-pattes : un anneau du milieu touche, il se coupe en deux }
  NewCentipede;
  MoveCannon(10);
  If YouX <> 30 Then Bad('canon en colonne ' + IStr(YouX));
  S0 := Score; SndZero;
  ShootOut;
  If (Score <> S0 + 98) Or (SndCnt[SN_SEG] <> 1) Or (Scr[2, 30] <> O_STRONGSEG) Or (NCh <> 2) Then
    Bad('anneau touche (' + IStr(Score - S0) + ' points, ' + IStr(NCh) + ' mille-pattes)');
  { tous les anneaux : vague finie, puis la suivante }
  SndZero;
  K := 0;
  While (NCh > 0) And (K < 200) Do
  Begin
    DeleteSegment(SR[KHead[0]], SC[KHead[0]]);
    Inc(K);
  End;
  SndCommit;
  If (NCh <> 0) Or (SndCnt[SN_WEND] <> 1) Then Bad('vague finie');
  W := Wave;
  Inc(LiveTicks); MoveCentipede; SndCommit;
  If (Wave <> W + 1) Or (SndCnt[SN_WAVE] <> 1) Or (NCh <> 1) Then Bad('nouvelle vague');
  { araignee sur le canon : vie perdue ; derniere vie : partie finie }
  EmptyField; SndZero; Lives := 2; Score := 777; Best := 100;
  SpiderY := ScreenRow - 2; SpiderX := YouX - 1; SpiderDX := 1; SpiderDY := 1;
  MoveSpider; SndCommit;
  If (Lives <> 1) Or (State <> 1) Or (SndCnt[SN_LOSE] <> 1) Then Bad('araignee sur le canon');
  State := 0;
  SpiderY := ScreenRow - 2; SpiderX := YouX + 1; SpiderDX := -1; SpiderDY := 1;
  MoveSpider; SndCommit;
  If (Lives <> 0) Or (State <> 2) Or (SndCnt[SN_OVER] <> 1) Or (Best <> 777) Then Bad('partie finie');
  { un champignon de la rangee du canon le bloque }
  State := 0; EmptyField;
  Scr[ScreenRow - 1, 18] := O_STRONGMUSH;
  MoveCannon(-5);
  If YouX <> 19 Then Bad('canon pas bloque : colonne ' + IStr(YouX));
  { l'araignee seme un champignon : son }
  SndZero; EmptyField; K := 0;
  While (SndCnt[SN_SOW] = 0) And (K < 500) Do
  Begin
    SpiderY := 15; SpiderX := 10 + K Mod 20; SpiderDX := 1; SpiderDY := 1; State := 0;
    MoveSpider; SndCommit;
    Inc(K);
  End;
  If (SndCnt[SN_SOW] = 0) Or (NumMush = 0) Then Bad('araignee qui seme');
  Verdict('logique (champignons, anneau, coupure, vagues, vies, araignee, blocage) et sons');

  { TEST3 : clavier }
  Seed := 31; NewGame; EmptyField; Shots := 0;
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If State <> 0 Then Bad('Espace : commencer');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_LEFT Shl 16));
  If YouX <> 19 Then Bad('fleche gauche');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('6')));
  If YouX <> 21 Then Bad('6 : deux colonnes');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Not ShotGoing) Or (Shots <> 1) Then Bad('Espace : tirer');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('p')));
  If State <> 1 Then Bad('P : pause');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('p')));
  If State <> 0 Then Bad('P : reprendre');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('n')));
  If (State <> 1) Or (Score <> 50) Then Bad('N : nouvelle partie');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('d')));
  If (Demo <> 1) Or (State <> 0) Then Bad('D : demonstration');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If (Demo <> 0) Or (State <> 1) Then Bad('une touche n''a pas arrete la demonstration');
  Verdict('clavier (commencer, fleches, 6, tir, pause, nouvelle partie, demonstration)');

  { TEST4 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadDir := 0; PadAcc := 0;
  NewGame; EmptyField;
  PadPress(GB_A);
  If State <> 0 Then Bad('A : commencer');
  For K := 1 To 10 Do Pad(0, -1, 32767, 0, 0);
  If YouX <> 30 Then Bad('stick a fond : colonne ' + IStr(YouX) + ' (30 attendu)');
  Pad(0, -1, 0, 0, 0); Y0 := YouX;
  For K := 1 To 10 Do Pad(0, -1, -19000, 0, 0);
  If (Y0 - YouX < 3) Or (Y0 - YouX > 6) Then Bad('stick a moitie : ' + IStr(Y0 - YouX) + ' colonnes en 10 tics');
  ComLog('  stick : a fond 10 colonnes en 10 tics, a -19000 ' + IStr(Y0 - YouX) + ' colonnes');
  Pad(0, -1, 0, 0, 0); Y0 := YouX;
  For K := 1 To 10 Do Pad(0, -1, 5000, 0, 0);
  If YouX <> Y0 Then Bad('zone morte du stick');
  For K := 1 To 10 Do Pad(GB_LEFT, -1, 0, 0, 0);
  If Y0 - YouX <> 7 Then Bad('croix : ' + IStr(Y0 - YouX) + ' colonnes en 10 tics (7 attendues)');
  Pad(0, -1, 0, 0, 0); Y0 := YouX;
  Pad(0, 2, 0, 0, 0); Pad(0, -1, 0, 0, 0);
  If YouX <> Y0 + 1 Then Bad('chapeau droite');
  { tir tenu : A, gachette, croix haut }
  Shots := 0;
  For K := 1 To 30 Do
  Begin
    Pad(GB_A, -1, 0, 0, 0);
    If ShotGoing Then MoveShot;
  End;
  If Shots < 2 Then Bad('A tenu : ' + IStr(Shots) + ' tirs');
  Pad(0, -1, 0, 0, 0); ShotGoing := False; Shots := 0;
  Pad(0, -1, 0, 0, 200);
  If Shots <> 1 Then Bad('gachette droite');
  ShotGoing := False; Pad(GB_UP, -1, 0, 0, 0);
  If Shots <> 2 Then Bad('croix haut');
  ShotGoing := False; Pad(0, -1, 0, 0, 0);
  { Start : pause, reprendre ; Y : pause, puis nouvelle partie }
  PadPress(GB_MENU);
  If State <> 1 Then Bad('Start : pause');
  PadPress(GB_MENU);
  If State <> 0 Then Bad('Start : reprendre');
  Score := 1234;
  PadPress(GB_Y);
  If (State <> 1) Or (Score <> 1234) Then Bad('Y en jeu : pause');
  PadPress(GB_Y);
  If (State <> 1) Or (Score <> 50) Then Bad('Y en pause : nouvelle partie');
  PadPress(GB_A);
  If State <> 0 Then Bad('A : commencer la nouvelle partie');
  PadPress(GB_VIEW);
  If (Demo <> 1) Or (State <> 0) Then Bad('Affichage : demonstration');
  Pad(0, -1, 4000, 0, 0);
  If Demo <> 1 Then Bad('zone morte : demonstration arretee');
  Pad(0, -1, 0, 0, 0); Pad(0, -1, 30000, 0, 0);
  If Demo <> 0 Then Bad('le stick n''a pas arrete la demonstration');
  Pad(0, -1, 0, 0, 0);
  PadPress(GB_VIEW); PadPress(GB_B);
  If Demo <> 0 Then Bad('B n''a pas arrete la demonstration');
  Verdict('manette (stick analogique, zone morte, croix, chapeau, tir tenu, Start, Y, A, Affichage)');

  { TEST5 : demonstration : 6 parties completes (nouveau pilote), puis
    les memes avec l'ancien pilote pour comparer }
  PadOk := 0; PadUse := 0; PadConn := 0;
  MixOff := 1; Best := 4321; Sum := 0; SumOld := 0; Mn := 1000000; Mx := 0; Tk := 0; SndZero; SndDrop := 0;
  For G := 0 To 1 Do
    For K := 1 To 6 Do
    Begin
      AutoKind := G;
      Seed := 500 + K * 37;
      Demo := 0; StartDemo;
      T := DemoPlay(Lost);
      If State <> 2 Then Bad('partie ' + IStr(K) + ' non finie en ' + IStr(T) + ' tics');
      If G = 0 Then
      Begin
        Sum := Sum + Score; Tk := Tk + T;
        If Score < Mn Then Mn := Score;
        If Score > Mx Then Mx := Score;
        If (Lost > 0) And ((Lost < DemoLife - 2) Or (Lost > DemoLife + 3)) Then
          Bad('reprise apres un canon perdu : ' + IStr(Lost) + ' tics');
        ComLog('  partie ' + IStr(K) + ' : ' + IStr(Score) + ' points, vague ' + IStr(Wave) + ', ' + IStr(T) +
               ' tics (' + IStr(T * TickMs Div 1000) + ' s)');
      End
      Else
        ComLog('  ancien pilote, partie ' + IStr(K) + ' : ' + IStr(Score) + ' points, vague ' + IStr(Wave) + ', ' +
               IStr(T) + ' tics');
      If G <> 0 Then SumOld := SumOld + Score;
      ComLog('    canons perdus : araignee ' + IStr(DieSpider) + ', mille-pattes ' + IStr(DieCent));
      DieSpider := 0; DieCent := 0;
    End;
  AutoKind := 0; MixOff := 0;
  ComLog('  sons joues (12 parties) : ' + IStr(SndCnt[SN_SHOT]) + ' tirs, ' + IStr(SndCnt[SN_SEG]) + ' anneaux, ' +
         IStr(SndCnt[SN_MHIT] + SndCnt[SN_MDEAD]) + ' champignons, ' + IStr(SndCnt[SN_SPIDER]) + ' araignee, ' +
         IStr(SndCnt[SN_LOSE]) + ' canons perdus, ' + IStr(SndCnt[SN_WEND]) + ' vagues finies, ' +
         IStr(SndCnt[SN_OVER]) + ' fins ; ' + IStr(SndDrop) + ' sons laisses (plus de 3 par tic)');
  ComLog('  moyenne : ' + IStr(Sum Div 6) + ' points (de ' + IStr(Mn) + ' a ' + IStr(Mx) + '), ' +
         IStr(Tk Div 6 * TickMs Div 1000) + ' s par partie ; ancien pilote : ' + IStr(SumOld Div 6) + ' points');
  If Sum <= SumOld Then Bad('pas meilleur que l''ancien pilote');
  If Best <> 4321 Then Bad('la demonstration a change le record');
  If (SndCnt[SN_SHOT] = 0) Or (SndCnt[SN_SEG] = 0) Or (SndCnt[SN_OVER] < 12) Then Bad('sons de la demonstration');
  { la partie suivante commence seule, au rythme du jeu }
  Ticks(DemoGame + 2);
  If (State <> 0) Or (Demo <> 1) Or (Lives <> 3) Then Bad('la partie suivante n''a pas commence');
  Ticks(10);
  If NumMoves < 10 Then Bad('la partie suivante n''avance pas');
  Click(100, 100);
  If (Demo <> 0) Or (State <> 1) Then Bad('un clic n''a pas arrete la demonstration');
  StartDemo; Command(CM_NEW);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Verdict('demonstration (6 parties completes, reprise, partie suivante, pilote, sons, record, arret)');

  { TEST6 : reglages }
  IniLine('Vitesse=3'); IniLine('Son=0'); IniLine('Manette=0'); IniLine('NumManette=3'); IniLine('Record=9876');
  If (Speed <> 3) Or (SoundOn <> 0) Or (PadUse <> 0) Or (PadIdx <> 2) Or (Best <> 9876) Then Bad('lecture des reglages');
  IniLine('Vitesse=7'); IniLine('Son=x'); IniLine('Record=-5');
  If (Speed <> 3) Or (SoundOn <> 0) Or (Best <> 9876) Then Bad('reglage hors bornes ou invalide');
  Verdict('reglages (CENTIPED.INI)');

  ComLog('CENTIPED /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

Var
  Fl, H0, H1, H2, H3, H4, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Auto := 0; Best := 0; Speed := 0; NDirty := 0; State := 1; Frame := 0; Lives := 3; Wave := 1;
  Client := 0;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0; LiveLen := 0;
  LivePeak := 0; LivePlays := 0; LiveFresh := 0; LastSnd := -1; SndDrop := 0; PendN := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  Demo := 0; DemoWait := 0; Modal := 0; TestMode := 0; NoDraw := 0; SpiderT := 0; Shots := 0;
  AutoKind := 0; WaveDone := 0; GamesOver := 0; MixOff := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadDir := 0; PadAcc := 0; PadPause := 0;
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
  InitBmi;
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
    { manette deja branchee : le premier message la cite }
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
  Dummy := WinRegisterClass(Hab, Z('CENTIPED'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CENTIPED'), Z2('Mille-pattes'), 0, 0, 0,
                              LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, 'S~ons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SLOW, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'Vitesse ~normale');
  MItem(MIS_TEXT, 0, CM_FAST, 'Vitesse ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_AUTO, 'Canon ~automatique');
  MenuClose(H3, 5);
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
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Mille-pattes');
  MenuClose(H2, 3);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  SetMarks;
  If Demo <> 0 Then
  Begin
    { /AUTO : demonstration des le depart }
    Demo := 0;
    StartDemo;
  End
  Else NewGame;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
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
