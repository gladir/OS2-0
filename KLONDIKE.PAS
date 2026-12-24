{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: KLONDIKE - jeu de patience Klondike (solitaire) pour le
                Presentation Manager d'OS/2-0.
}

Program KLONDIKE;

{$R-,S-,I-}

{ Compilation : OS2PC KLONDIKE.PAS   (produit KLONDIKE.EXE)

  Patience Klondike (le jeu de cartes traditionnel), du dossier Jeux du
  bureau (Systeme OS2-Zero, Jeux) : 52 cartes, une pioche, une defausse,
  quatre fondations (de l'as au roi, par couleur) et sept colonnes (cartes
  descendantes, rouges et noires en alternance ; seul un roi va dans une
  colonne vide).

  Souris : cliquer la pioche retourne une carte (ou trois, selon les
  options) ; glisser une carte (et celles qui la recouvrent) vers une
  colonne ou une fondation, ou cliquer la carte puis sa destination ;
  double clic : la carte va sur sa fondation ; une carte cachee au bas
  d'une colonne se retourne d'un clic.
  Clavier : F2 nouvelle partie, Ctrl+Z annuler, F1 regles.
  Parametre : /SEED:n (donne reproductible, pour les essais).
  Score (comme les patiences habituelles) : vers une fondation +10,
  defausse vers une colonne +5, carte retournee +5, d'une fondation vers
  une colonne -15, pioche recyclee (tirage de 1 carte) -100.

  Ajouts de la demande 159 (sons, manette, demonstration, apparence) :

  Sons : la meme voie que les autres jeux PM (MDM.DLL, MDMPLAY) ; les
  sons sont fabriques en memoire au demarrage (MakeSounds : bruit filtre
  ou onde triangulaire, 11025 Hz, 8 bits) : carte prise, carte posee,
  pioche (froissement), carte retournee, carte montee sur une fondation
  (deux notes claires), coup refuse (note grave et douce), recyclage de la
  pioche, melange d'une nouvelle donne et un petit air a la victoire.
  Un son d'une priorite plus basse ne coupe pas un son plus important en
  cours ; le son de la carte retournee qui suit un deplacement attend
  quelques tics (PlayLater). Options -> Sons (coche) les coupe.
  Victoire : l'air, puis les cartes quittent les fondations une a une et
  rebondissent sur le tapis en laissant leur trace (minuterie, quatre pas
  par tic, dessin par WinGetPS : PM n'est jamais bloque) ; un clic ou une
  touche l'arrete, puis vient la boite "Bravo".

  Curseur (clavier et manette) : un cadre jaune entoure la pile ou la
  sequence visee. Rangee du haut : pioche, defausse, quatre fondations ;
  rangee du bas : les sept colonnes. Fleches gauche et droite : pile
  voisine ; haut et bas : dans une colonne, la carte de depart de la
  sequence (de la premiere carte visible a la derniere), puis l'autre
  rangee. Entree (A) : prendre la carte ou la sequence visee, ou la poser
  sur la pile visee (une carte cachee au bas d'une colonne se retourne,
  la pioche donne) ; Echap (B) : lacher la carte prise ; Espace (X) :
  piocher ; F (Y) : la carte visee (ou prise) va sur sa fondation.

  Manette de jeu (menu Manette), comme les autres jeux : GAMEPAD.DLL est
  chargee au demarrage par DosLoadModule, ses fonctions trouvees par nom
  (GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble, GpHostCount) et
  appelees par GpCall ; sans la DLL ou sans manette, rien ne change.
  La manette est lue a chaque tic (40 ms) de la minuterie, sauf pendant
  une boite de dialogue. Croix ou stick gauche : curseur (un pas par
  appui, puis repetition apres 360 ms, un pas toutes les 160 ms) ; A
  prendre ou poser ; B lacher ; X piocher ; Y vers la fondation ; LB ou
  Vue : annuler le dernier coup ; RB : terminer automatiquement ; Menu
  (Start) : nouvelle partie (confirmee par A, B pour non, si la partie
  est commencee). Petite vibration sur un coup refuse (menu Manette ->
  Vibrations).

  Demonstration (Partie -> Demonstration, F3) : l'ordinateur joue seul,
  un coup toutes les 0,7 s environ, par la minuterie (DemoTick) : la carte
  deplacee glisse de sa pile a sa destination (six images, seule la zone
  touchee est redessinee), avec les sons. Strategie (DemoChoose) : une
  carte qui peut monter sur sa fondation d'abord ; puis une sequence qui
  decouvre une carte cachee (un roi qui couvre des cartes cachees va dans
  une colonne vide) ; puis la carte de la defausse vers une colonne ; puis
  une colonne entiere deplacee si elle libere une place pour un roi qui
  attend ; sinon piocher. Quand un tour complet de la pioche se fait sans
  aucun coup utile, la partie est perdue : nouvelle donne. Apres une
  victoire (cartes qui rebondissent), nouvelle donne aussi. Le titre et la
  barre d'etat disent "Demonstration" ; un clic, une touche, un bouton de
  la manette ou un choix du menu l'arretent (nouvelle partie pour le
  joueur). Les regles et le score ne changent pas : l'ordinateur ne fait
  que des coups permis par MoveCards et DealStock.

  Apparence des cartes (Options -> Apparence des cartes...) : boite de
  dialogue grise d'OS/2 construite en memoire (modele de dialogue,
  WinCreateDlg) : huit dos originaux dessines par programme (treillis
  bleu, quadrille bleu, losanges rouges, motif ecossais, poisson,
  chateau, fleur, nuit etoilee : images de 60 x 88 points en 256
  couleurs faites au demarrage par MakeBacks, copiees par GpiDrawBits),
  style des faces (classiques, ou grands indices : coin colore et grand
  rang au centre, dessine avec la police du VGA agrandie) et couleur du
  tapis (vert, bleu, rouge, gris). Un apercu (fenetre KLAPERCU de la
  boite) montre le choix en direct. Les reglages (tirage, sons, dos,
  faces, tapis, manette) sont gardes dans KLONDIKE.INI, a cote de
  KLONDIKE.EXE.

  /TEST : essais sans fenetre, resultat sur le port serie COM1 : sons
  (longueur et amplitude), dos (couleurs, empreintes differentes),
  curseur et manette (etats de GpPoll simules : deplacements, prise et
  pose d'une carte, annuler, Start), clavier, demonstration jouee sur des
  donnes reproductibles (parties gagnees ou bloquees, nombre de coups),
  lecture et ecriture des reglages. }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_CONTROL = $0030; WM_INITDLG = $003B;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_CHAR = $007A; WM_QUIT = $002A;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  FS_DLGBORDER = $80;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_KEYUP = $40; KC_CHAR = 1;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  { controles et boite de dialogue }
  BS_PUSHBUTTON = 0; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_MNEMONIC = $2000;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  DID_OK = 1; DID_CANCEL = 2;
  WCC_FRAME = 1; WCC_BUTTON = 3; WCC_STATIC = 5;
  MaxDI = 32;
  ID_BACK = 500; ID_FACE = 520; ID_FELT = 530; ID_PREV = 540;
  { commandes }
  CM_NEW = 101; CM_UNDO = 102; CM_AUTO = 103; CM_QUIT = 104; CM_DEMO = 105;
  CM_DRAW1 = 201; CM_DRAW3 = 202; CM_SOUND = 203; CM_LOOK = 204;
  CM_RULES = 301; CM_ABOUT = 302;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState ; inclinaison du stick
    qui vaut un appui sur la croix ; repetition (tics de 40 ms) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DIG = 14000; PAD_DELAY = 9; PAD_RATE = 4;
  { piles : pioche, defausse, fondations 2 a 5, colonnes 6 a 12 }
  P_STOCK = 0; P_WASTE = 1; P_FOUND = 2; P_TAB = 6; NPile = 13;
  CardW = 70; CardH = 96;
  MaxUndo = 60;
  { dos des cartes : images de BKW x BKH points (8 bits) }
  NBack = 8; BKW = 60; BKH = 88; BKSZ = 5280;
  { sons }
  SndRate = 11025;
  S_PICK = 0; S_DROP = 1; S_DEAL = 2; S_FLIP = 3; S_FOUND = 4; S_BAD = 5; S_WIN = 6; S_RECY = 7; S_SHUF = 8;
  { minuterie }
  TICK = 40;
  { tapis : fond, trait des places vides }
  FeltClr : Array[0..3] Of LongInt = (CLR_DARKGREEN, CLR_DARKBLUE, CLR_DARKRED, CLR_DARKGRAY);
  FeltLn : Array[0..3] Of LongInt = (CLR_GREEN, CLR_CYAN, CLR_PINK, CLR_PALEGRAY);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH : LongInt;
  { etat du jeu : cartes et faces (pile * 52 + rang), nombre de cartes
    des piles, score, coups ; copies pour Annuler }
  Cards, Up : Array[0..NPile * 52 - 1] Of Byte;
  PN : Array[0..NPile - 1] Of LongInt;
  Score, Moves : LongInt;
  UCards, UUp : Array[0..MaxUndo * NPile * 52 - 1] Of Byte;
  UN : Array[0..MaxUndo * NPile - 1] Of LongInt;
  UScore, UMoves : Array[0..MaxUndo - 1] Of LongInt;
  NUndo : LongInt;
  Draw3 : Boolean;
  SelPile, SelIdx : LongInt;          { carte choisie (-1) }
  DragPile, DragIdx, DownX, DownY : LongInt;
  Won : Boolean;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Seed : LongInt;
  { demande 159 }
  TestMode, InDlg, SoundOn : LongInt;
  BackStyle, FaceStyle, Felt : LongInt;       { apparence }
  CurOn : Boolean; CurPile, CurIdx : LongInt; { curseur du clavier et de la manette }
  StMsg : String; StMsgT : LongInt;           { message de la barre d'etat (tics) }
  Demo : Boolean; DemoWait, DemoProg, DemoNew, DemoWins, DemoDeals : LongInt;
  AutoOn : Boolean; AutoT : LongInt;          { Terminer automatiquement, par la minuterie }
  { glissement d'une carte (demonstration) }
  AnimOn : Boolean; AnimFrom, AnimIdx, AnimDest, AnimStep, AnimX0, AnimY0, AnimX1, AnimY1, AnimX, AnimY : LongInt;
  { victoire : cartes qui rebondissent }
  VicOn : Boolean; VicN, VicCur, VicX, VicY, VicVx, VicVy, VicTicks : LongInt;
  VicLeft : Array[0..3] Of LongInt;
  { police du VGA (grands indices) }
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  { dos des cartes }
  BackBits : Array[0..NBack * BKSZ - 1] Of Byte;
  BmiB : Array[0..16 + 256 * 4 - 1] Of Byte;
  { sons }
  SndBuf : Array[0..59999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, PendSnd, PendT : LongInt;
  { reglages }
  IniPath : String;
  IniBuf : Array[0..2047] Of Byte;
  IniLen : LongInt;

{ --- PMWIN.DLL, PMGPI.DLL, DOSCALLS.DLL --- }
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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinCreateDlg(HPar, HOwn, Proc, P, PCr : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendDlgItemMsg(H, Id, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMPLAY';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Type PByte = ^Byte;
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

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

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

Procedure ShowMsg(Text, Cap : String);
Begin
  If TestMode <> 0 Then
  Begin
    Log('[boite] ' + Text);
    Exit;
  End;
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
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
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ --- dessin --- }
Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl, R : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), R, R);
End;

Procedure GLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ texte : coin bas gauche (X, Y) }
Procedure TextXY(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte agrandi Sc fois avec la police du VGA (fond transparent) : une
  boite pleine par suite de points allumes d'une ligne du caractere }
Procedure BigText(Hps, X, Y : LongInt; S : String; Sc, Fg : LongInt);
Var I, R, K, K0, B, Yr : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      Yr := Y + (FontH - 1 - R) * Sc;
      K := 0;
      While K < 8 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          K0 := K;
          While (K < 8) And ((B And ($80 Shr K)) <> 0) Do Inc(K);
          GBox(Hps, X + ((I - 1) * 8 + K0) * Sc, Yr, X + ((I - 1) * 8 + K) * Sc - 1, Yr + Sc - 1, Fg, DRO_FILL, 0);
        End
        Else Inc(K);
    End;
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

{ --- barre de menus : modele de PM (cb, version, nombre, articles) --- }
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

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  If Frame = 0 Then Exit;
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

{ ==================================================================== }
{ Sons : fabriques en memoire, joues par MDM.DLL                        }
{ ==================================================================== }

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0; SndPri[N] := SndPrio;
End;

Procedure SndPut(N, V : LongInt);
Begin
  If NSndBuf >= SizeOf(SndBuf) Then Exit;
  If V > 127 Then V := 127;
  If V < -127 Then V := -127;
  SndBuf[NSndBuf] := 128 + V;
  Inc(NSndBuf);
  Inc(SndLen[N]);
End;

{ onde : 0 carree adoucie, 1 triangle ; enveloppe : attaque breve puis
  decroissance (Bell <> 0 : decroissance au carre, son de clochette) }
Procedure ToneAdd(N, F1, F2, Ms, Vol, Wave, Bell : LongInt);
Var K, Len, F, Ph, V, Env, T : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Bell <> 0 Then Env := Env * Env Div 255;
    If Wave = 1 Then
    Begin
      T := Ph Shr 8;
      If T < 128 Then V := T * 2 - 128 Else V := 383 - T * 2;
      V := V * Vol Div 128;
    End
    Else
    Begin
      If Ph < 32768 Then V := Vol Else V := -Vol;
      If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    End;
    SndPut(N, V * Env Div 255);
  End;
End;

Procedure MakeTone(N, F1, F2, Ms, Vol, Wave : LongInt);
Begin
  SndBegin(N);
  ToneAdd(N, F1, F2, Ms, Vol, Wave, 0);
End;

{ bruit (carte qui glisse) : Hold echantillons repetes (plus grand :
  plus sourd) ; Flut <> 0 : amplitude hachee (froissement) }
Procedure NoiseAdd(N, Ms, Vol, Hold, Flut : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  R := 12345 + Ms; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold + K * Hold Div Len;
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    Env := Env * Env Div 255;
    If (Flut <> 0) And (((K Div Flut) And 1) = 1) Then Env := Env Div 3;
    SndPut(N, V * Vol Div 128 * Env Div 255);
  End;
End;

Procedure MakeNoise(N, Ms, Vol, Hold, Flut : LongInt);
Begin
  SndBegin(N);
  NoiseAdd(N, Ms, Vol, Hold, Flut);
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeNoise(S_PICK, 32, 45, 1, 0);                   { carte prise }
  SndPrio := 0; MakeNoise(S_DROP, 60, 75, 3, 0);                   { carte posee }
  SndPrio := 0; MakeNoise(S_DEAL, 130, 55, 1, 90);                 { pioche : froissement }
  SndPrio := 0;                                                    { carte retournee : bruit et petit claquement }
  SndBegin(S_FLIP); NoiseAdd(S_FLIP, 28, 55, 2, 0); ToneAdd(S_FLIP, 700, 1100, 30, 30, 1, 1);
  SndPrio := 1;                                                    { fondation : deux notes claires }
  SndBegin(S_FOUND); ToneAdd(S_FOUND, 1319, 1319, 70, 55, 1, 1); ToneAdd(S_FOUND, 1976, 1976, 120, 55, 1, 1);
  SndPrio := 0; MakeTone(S_BAD, 260, 190, 170, 30, 1);             { coup refuse : doux }
  SndPrio := 3;                                                    { victoire : petit air }
  SndBegin(S_WIN);
  ToneAdd(S_WIN, 523, 523, 120, 70, 1, 1); ToneAdd(S_WIN, 659, 659, 120, 70, 1, 1);
  ToneAdd(S_WIN, 784, 784, 120, 70, 1, 1); ToneAdd(S_WIN, 1047, 1047, 180, 70, 1, 1);
  ToneAdd(S_WIN, 784, 784, 110, 60, 1, 1); ToneAdd(S_WIN, 1047, 1047, 110, 70, 1, 1);
  ToneAdd(S_WIN, 1319, 1319, 160, 70, 1, 1); ToneAdd(S_WIN, 1568, 1568, 420, 75, 1, 1);
  SndPrio := 1; MakeNoise(S_RECY, 260, 50, 2, 0);                  { pioche recyclee }
  SndPrio := 1;                                                    { nouvelle donne : melange }
  SndBegin(S_SHUF); NoiseAdd(S_SHUF, 90, 50, 1, 25); NoiseAdd(S_SHUF, 90, 55, 1, 25); NoiseAdd(S_SHUF, 140, 60, 2, 30);
  SndPrio := 0;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ son joue T tics plus tard (apres celui d'un deplacement) }
Procedure PlayLater(N, T : LongInt);
Begin
  PendSnd := N; PendT := T;
End;

{ ==================================================================== }
{ Dos des cartes : huit motifs originaux dessines par programme         }
{ ==================================================================== }
{ image de BKW x BKH points, 8 bits, lignes de bas en haut (GpiDrawBits) ;
  les procedures B* prennent Y vers le bas (0 en haut de l'image) }

Const
  { palette des dos }
  K_WHITE = 0; K_BLACK = 1; K_DBLUE = 2; K_BLUE = 3; K_LBLUE = 4; K_DRED = 5; K_RED = 6; K_PINK = 7;
  K_DGREEN = 8; K_GREEN = 9; K_YELLOW = 10; K_ORANGE = 11; K_GRAY = 12; K_DGRAY = 13; K_CYAN = 14;
  K_BROWN = 15; K_LGRAY = 16; K_SAND = 17; K_CREAM = 18; K_NIGHT = 19; K_VIOLET = 20;
  BackPal : Array[0..20] Of LongInt = ($FFFFFF, $000000, $10287C, $2850C8, $78A0F0, $7C1010, $D02020, $F08080,
    $106020, $30A040, $F0D020, $F08020, $909090, $505050, $40C8E0, $8A5020, $C8C8C8, $E8D8A0, $FFF4C0, $0A1040,
    $C060C0);

Var
  BBase : LongInt;                    { motif en cours de dessin }

Procedure BP(X, Y, C : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= BKW) Or (Y >= BKH) Then Exit;
  BackBits[BBase + (BKH - 1 - Y) * BKW + X] := C;
End;

Function BGet(X, Y : LongInt) : LongInt;
Begin
  BGet := BackBits[BBase + (BKH - 1 - Y) * BKW + X];
End;

Procedure BFill(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do BP(X, Y, C);
End;

Procedure BFrame(X1, Y1, X2, Y2, C : LongInt);
Var K : LongInt;
Begin
  For K := X1 To X2 Do
  Begin
    BP(K, Y1, C); BP(K, Y2, C);
  End;
  For K := Y1 To Y2 Do
  Begin
    BP(X1, K, C); BP(X2, K, C);
  End;
End;

Procedure BEll(Cx, Cy, Rx, Ry, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -Ry To Ry Do
    For X := -Rx To Rx Do
      If X * X * Ry * Ry + Y * Y * Rx * Rx <= Rx * Rx * Ry * Ry + Rx * Ry Then BP(Cx + X, Cy + Y, C);
End;

Procedure BDisc(Cx, Cy, R, C : LongInt);
Begin
  BEll(Cx, Cy, R, R, C);
End;

Procedure BRing(Cx, Cy, R, C : LongInt);
Var X, Y, D : LongInt;
Begin
  For Y := -R - 1 To R + 1 Do
    For X := -R - 1 To R + 1 Do
    Begin
      D := X * X + Y * Y;
      If (D >= R * R - R) And (D <= R * R + R) Then BP(Cx + X, Cy + Y, C);
    End;
End;

{ triangle plein : signe des trois aretes }
Procedure BTri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var X, Y, A, B, D, Xa, Xb, Ya, Yb : LongInt;
Begin
  Xa := MinI(X1, MinI(X2, X3)); Xb := MaxI(X1, MaxI(X2, X3));
  Ya := MinI(Y1, MinI(Y2, Y3)); Yb := MaxI(Y1, MaxI(Y2, Y3));
  For Y := Ya To Yb Do
    For X := Xa To Xb Do
    Begin
      A := (X2 - X1) * (Y - Y1) - (Y2 - Y1) * (X - X1);
      B := (X3 - X2) * (Y - Y2) - (Y3 - Y2) * (X - X2);
      D := (X1 - X3) * (Y - Y3) - (Y1 - Y3) * (X - X3);
      If ((A >= 0) And (B >= 0) And (D >= 0)) Or ((A <= 0) And (B <= 0) And (D <= 0)) Then BP(X, Y, C);
    End;
End;

Procedure BLine(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    BP(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Exit;
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy; X1 := X1 + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx; Y1 := Y1 + Sy;
    End;
  End;
End;

{ etoile a cinq branches (petite croix et diagonales) }
Procedure BStar(X, Y, C : LongInt);
Begin
  BP(X, Y, C); BP(X - 1, Y, C); BP(X + 1, Y, C); BP(X, Y - 1, C); BP(X, Y + 1, C);
  BP(X - 2, Y, C); BP(X + 2, Y, C); BP(X, Y - 2, C); BP(X, Y + 2, C);
  BP(X - 1, Y - 1, K_WHITE); BP(X + 1, Y + 1, K_WHITE); BP(X - 1, Y + 1, K_WHITE); BP(X + 1, Y - 1, K_WHITE);
End;

{ 0 : treillis bleu (le dos d'origine du jeu) }
Procedure Back0;
Var X, Y : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_DBLUE);
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If ((X + Y) Mod 8 = 0) Or ((X - Y + 800) Mod 8 = 0) Then BP(X, Y, K_BLUE);
  BFrame(2, 2, BKW - 3, BKH - 3, K_LBLUE);
  BEll(30, 44, 14, 12, K_YELLOW);
  BEll(30, 44, 11, 9, K_DBLUE);
  For Y := -6 To 6 Do
    For X := -6 To 6 Do
      If Abs(X) + Abs(Y) <= 6 Then BP(30 + X, 44 + Y, K_YELLOW);
  For Y := -3 To 3 Do
    For X := -3 To 3 Do
      If Abs(X) + Abs(Y) <= 2 Then BP(30 + X, 44 + Y, K_ORANGE);
End;

{ 1 : quadrille bleu sur blanc }
Procedure Back1;
Var X, Y : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_WHITE);
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If ((X Mod 6) = 2) Or ((Y Mod 6) = 2) Then BP(X, Y, K_BLUE)
      Else If (((X Div 6) + (Y Div 6)) And 1) = 0 Then BP(X, Y, K_LBLUE);
  BFrame(0, 0, BKW - 1, BKH - 1, K_DBLUE);
  BFrame(1, 1, BKW - 2, BKH - 2, K_DBLUE);
  BFrame(3, 3, BKW - 4, BKH - 4, K_WHITE);
End;

{ 2 : losanges rouges }
Procedure Back2;
Var X, Y, Cx, Cy, D, Ox : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_DRED);
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
    Begin
      Cy := ((Y + 6) Div 12) * 12;
      If (((Y + 6) Div 12) And 1) = 0 Then Ox := 0 Else Ox := 6;
      Cx := ((X + 6 - Ox) Div 12) * 12 + Ox;
      D := Abs(X - Cx) + Abs(Y - Cy);
      If D <= 3 Then BP(X, Y, K_PINK)
      Else If D <= 5 Then BP(X, Y, K_RED);
    End;
  BFrame(2, 2, BKW - 3, BKH - 3, K_WHITE);
  BFrame(3, 3, BKW - 4, BKH - 4, K_DRED);
End;

{ 3 : motif ecossais (bandes croisees, armure en serge) }
Function Tartan(V : LongInt) : LongInt;
Begin
  V := V Mod 22;
  If V < 7 Then Tartan := K_DBLUE
  Else If V = 10 Then Tartan := K_RED
  Else If (V = 15) Or (V = 16) Then Tartan := K_YELLOW
  Else If V >= 19 Then Tartan := K_BLACK
  Else Tartan := K_DGREEN;
End;

Procedure Back3;
Var X, Y : LongInt;
Begin
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If ((X + Y) And 1) = 0 Then BP(X, Y, Tartan(X + 3)) Else BP(X, Y, Tartan(Y + 5));
  BFrame(0, 0, BKW - 1, BKH - 1, K_DRED);
  BFrame(1, 1, BKW - 2, BKH - 2, K_DRED);
End;

{ 4 : poisson dans la mer }
Procedure Back4;
Const Wave : Array[0..9] Of LongInt = (0, 1, 2, 2, 1, 0, -1, -2, -2, -1);
Var X, Y, Dx, Dy : LongInt;
Begin
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If Y < 34 Then BP(X, Y, K_LBLUE)
      Else If (Y < 50) And (((X + Y) And 1) = 0) Then BP(X, Y, K_LBLUE)
      Else BP(X, Y, K_BLUE);
  { sable et algues }
  For Y := 76 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If Y >= 79 - Wave[X Mod 10] Div 2 Then
      Begin
        If ((X * 7 + Y * 13) Mod 11) = 0 Then BP(X, Y, K_BROWN) Else BP(X, Y, K_SAND);
      End;
  For Y := 54 To 80 Do
  Begin
    BP(8 + Wave[Y Mod 10], Y, K_GREEN); BP(9 + Wave[Y Mod 10], Y, K_GREEN);
    BP(50 + Wave[(Y + 5) Mod 10], Y + 4, K_GREEN); BP(51 + Wave[(Y + 5) Mod 10], Y + 4, K_DGREEN);
    BP(15 + Wave[(Y + 3) Mod 10], Y + 10, K_DGREEN);
  End;
  { corps, rayures, nageoires, queue, oeil }
  BTri(42, 42, 54, 31, 54, 53, K_ORANGE);
  BTri(46, 42, 54, 35, 54, 49, K_YELLOW);
  BTri(24, 34, 36, 34, 30, 25, K_RED);
  BEll(28, 42, 16, 9, K_ORANGE);
  For Dy := -9 To 9 Do
    For Dx := -16 To 16 Do
      If Dx * Dx * 81 + Dy * Dy * 256 <= 81 * 256 Then
      Begin
        If ((Dx = -4) Or (Dx = -3) Or (Dx = 5) Or (Dx = 6)) Then BP(28 + Dx, 42 + Dy, K_WHITE)
        Else If Dy >= 4 Then BP(28 + Dx, 42 + Dy, K_YELLOW);
      End;
  BTri(26, 47, 33, 47, 30, 54, K_RED);
  BDisc(18, 40, 2, K_WHITE);
  BP(17, 40, K_BLACK); BP(18, 40, K_BLACK);
  BP(12, 44, K_DRED); BP(13, 44, K_DRED);
  { bulles }
  BRing(11, 26, 2, K_WHITE); BRing(8, 17, 3, K_WHITE); BRing(13, 8, 2, K_WHITE);
  BFrame(0, 0, BKW - 1, BKH - 1, K_DBLUE);
End;

{ 5 : chateau sur la colline }
Procedure Back5;
Var X, Y : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_LBLUE);
  BEll(14, 12, 8, 3, K_WHITE); BEll(19, 10, 5, 3, K_WHITE); BEll(46, 18, 7, 3, K_WHITE);
  { colline }
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If Y >= 66 + ((X - 30) * (X - 30)) Div 120 Then BP(X, Y, K_GREEN);
  For X := 0 To BKW - 1 Do
    If (X Mod 5) = 2 Then BP(X, 84 - (X Mod 3), K_DGREEN);
  { donjon, creneaux, briques }
  BFill(15, 38, 44, 72, K_GRAY);
  X := 15;
  While X <= 42 Do
  Begin
    BFill(X, 34, X + 2, 37, K_GRAY);
    X := X + 5;
  End;
  For Y := 38 To 72 Do
    For X := 15 To 44 Do
      If ((Y Mod 5) = 0) Or (((X + (Y Div 5) * 3) Mod 7) = 0) Then BP(X, Y, K_DGRAY);
  { tours et toits }
  BFill(6, 28, 16, 74, K_LGRAY); BFill(43, 28, 53, 74, K_LGRAY);
  BFrame(6, 28, 16, 74, K_DGRAY); BFrame(43, 28, 53, 74, K_DGRAY);
  BTri(4, 28, 18, 28, 11, 12, K_RED); BTri(41, 28, 55, 28, 48, 12, K_RED);
  BLine(11, 12, 11, 6, K_BLACK); BTri(12, 6, 16, 8, 12, 10, K_YELLOW);
  BLine(48, 12, 48, 6, K_BLACK); BTri(49, 6, 53, 8, 49, 10, K_YELLOW);
  { fenetres et porte }
  BFill(10, 38, 12, 42, K_BLACK); BFill(47, 38, 49, 42, K_BLACK);
  BFill(10, 54, 12, 58, K_BLACK); BFill(47, 54, 49, 58, K_BLACK);
  BFill(21, 46, 23, 50, K_BLACK); BFill(36, 46, 38, 50, K_BLACK);
  BFill(25, 62, 34, 73, K_BROWN);
  BDisc(29, 62, 5, K_BROWN);
  BLine(29, 58, 29, 73, K_BLACK);
  BFrame(0, 0, BKW - 1, BKH - 1, K_DBLUE);
End;

{ 6 : fleur }
Procedure Back6;
Const Px : Array[0..5] Of LongInt = (0, 10, 10, 0, -10, -10);
      Py : Array[0..5] Of LongInt = (-11, -5, 6, 11, 6, -5);
Var X, Y, K : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_CREAM);
  For X := 0 To BKW - 1 Do
    If (X Mod 4) = 1 Then
    Begin
      BP(X, 2, K_GREEN); BP(X, BKH - 3, K_GREEN);
    End;
  For Y := 0 To BKH - 1 Do
    If (Y Mod 4) = 1 Then
    Begin
      BP(2, Y, K_GREEN); BP(BKW - 3, Y, K_GREEN);
    End;
  { tige et feuilles }
  For Y := 46 To 82 Do
  Begin
    BP(29 + (Y Div 12) Mod 2, Y, K_DGREEN); BP(30 + (Y Div 12) Mod 2, Y, K_DGREEN);
  End;
  BEll(21, 68, 8, 3, K_GREEN); BEll(39, 60, 8, 3, K_GREEN);
  BLine(14, 68, 28, 68, K_DGREEN); BLine(32, 60, 46, 60, K_DGREEN);
  { petales, coeur }
  For K := 0 To 5 Do BDisc(30 + Px[K], 33 + Py[K], 7, K_RED);
  For K := 0 To 5 Do BDisc(30 + Px[K], 33 + Py[K], 5, K_PINK);
  BDisc(30, 33, 6, K_ORANGE);
  BDisc(30, 33, 4, K_YELLOW);
  BP(29, 32, K_ORANGE); BP(31, 34, K_ORANGE); BP(31, 31, K_ORANGE);
  { petites fleurs des coins }
  BDisc(9, 10, 2, K_VIOLET); BP(9, 10, K_YELLOW);
  BDisc(50, 10, 2, K_VIOLET); BP(50, 10, K_YELLOW);
  BDisc(9, 78, 2, K_VIOLET); BP(9, 78, K_YELLOW);
  BDisc(50, 78, 2, K_VIOLET); BP(50, 78, K_YELLOW);
End;

{ 7 : nuit etoilee et croissant de lune }
Procedure Back7;
Var X, Y, K, R : LongInt;
Begin
  BFill(0, 0, BKW - 1, BKH - 1, K_NIGHT);
  For Y := 60 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If ((X + Y) And 1) = 0 Then BP(X, Y, K_DBLUE);
  R := 777;
  For K := 1 To 46 Do
  Begin
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    X := (R Shr 8) Mod BKW;
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    Y := (R Shr 8) Mod BKH;
    If (K Mod 3) = 0 Then BP(X, Y, K_YELLOW) Else BP(X, Y, K_LGRAY);
  End;
  BDisc(40, 22, 10, K_YELLOW);
  BDisc(45, 18, 9, K_NIGHT);
  BStar(14, 14, K_YELLOW); BStar(24, 46, K_YELLOW); BStar(48, 58, K_YELLOW); BStar(11, 72, K_YELLOW);
  BStar(36, 80, K_LGRAY);
  { colline sombre et petite maison eclairee }
  For Y := 0 To BKH - 1 Do
    For X := 0 To BKW - 1 Do
      If Y >= 82 + ((X - 40) * (X - 40)) Div 200 Then BP(X, Y, K_BLACK);
  BFrame(0, 0, BKW - 1, BKH - 1, K_DBLUE);
  BFrame(1, 1, BKW - 2, BKH - 2, K_VIOLET);
End;

Procedure SetBPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@BmiB) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255); WrB(A + 3, 0);
End;

Procedure MakeBacks;
Var N, K : LongInt;
Begin
  FillChar(BmiB, SizeOf(BmiB), 0);
  WrL(LongInt(@BmiB), 16);
  WrL(LongInt(@BmiB) + 4, BKW);
  WrL(LongInt(@BmiB) + 8, BKH);
  WrW(LongInt(@BmiB) + 12, 1);
  WrW(LongInt(@BmiB) + 14, 8);
  For K := 0 To 20 Do SetBPal(K, BackPal[K]);
  For N := 0 To NBack - 1 Do
  Begin
    BBase := N * BKSZ;
    Case N Of
      0 : Back0;
      1 : Back1;
      2 : Back2;
      3 : Back3;
      4 : Back4;
      5 : Back5;
      6 : Back6;
    Else
      Back7;
    End;
    { coins arrondis (le blanc de la carte) }
    BP(0, 0, K_WHITE); BP(1, 0, K_WHITE); BP(0, 1, K_WHITE);
    BP(BKW - 1, 0, K_WHITE); BP(BKW - 2, 0, K_WHITE); BP(BKW - 1, 1, K_WHITE);
    BP(0, BKH - 1, K_WHITE); BP(1, BKH - 1, K_WHITE); BP(0, BKH - 2, K_WHITE);
    BP(BKW - 1, BKH - 1, K_WHITE); BP(BKW - 2, BKH - 1, K_WHITE); BP(BKW - 1, BKH - 2, K_WHITE);
  End;
End;

Function BackName(N : LongInt) : String;
Begin
  Case N Of
    0 : BackName := 'Treillis bleu';
    1 : BackName := 'Quadrill' + #130 + ' bleu';
    2 : BackName := 'Losanges rouges';
    3 : BackName := 'Motif ' + #130 + 'cossais';
    4 : BackName := 'Poisson';
    5 : BackName := 'Ch' + #131 + 'teau';
    6 : BackName := 'Fleur';
  Else
    BackName := 'Nuit ' + #130 + 'toil' + #130 + 'e';
  End;
End;

{ ==================================================================== }
{ Cartes                                                                }
{ ==================================================================== }
{ carte : couleur * 13 + rang (0 as ... 12 roi) ; couleurs : 0 coeur,
  1 carreau, 2 trefle, 3 pique }

Function Rank(C : LongInt) : LongInt;
Begin
  Rank := C Mod 13;
End;

Function Suit(C : LongInt) : LongInt;
Begin
  Suit := C Div 13;
End;

Function IsRed(C : LongInt) : Boolean;
Begin
  IsRed := Suit(C) < 2;
End;

Function RankName(R : LongInt) : String;
Begin
  Case R Of
    0 : RankName := 'A';
    10 : RankName := 'V';
    11 : RankName := 'D';
    12 : RankName := 'R';
  Else
    RankName := IStr(R + 1);
  End;
End;

{ symbole de la couleur (police : 3 coeur, 4 carreau, 5 trefle, 6 pique) }
Function SuitCh(C : LongInt) : String;
Begin
  SuitCh := Chr(3 + Suit(C));
End;

{ position de la pile P (coin bas gauche de sa premiere carte) }
Procedure PileXY(P : LongInt; Var X, Y : LongInt);
Var Gap : LongInt;
Begin
  Gap := (CW - 7 * CardW) Div 8;
  Y := CH - 10 - CardH;
  If P = P_STOCK Then X := Gap
  Else If P = P_WASTE Then X := Gap * 2 + CardW
  Else If P < P_TAB Then X := Gap + (P - P_FOUND + 3) * (CardW + Gap)
  Else
  Begin
    X := Gap + (P - P_TAB) * (CardW + Gap);
    Y := CH - 10 - CardH - CardH - 16;
  End;
End;

{ decalage vertical entre les cartes d'une colonne (resserre si elle est
  longue) : cachees, visibles }
Procedure ColStep(P : LongInt; Var DDown, DUp : LongInt);
Var NDown, NUp, Avail, X, Y : LongInt;
Begin
  DDown := 6; DUp := 18;
  NDown := 0; NUp := 0;
  For X := 0 To PN[P] - 2 Do
    If Up[(P) * 52 + X] <> 0 Then Inc(NUp) Else Inc(NDown);
  PileXY(P, X, Y);
  Avail := Y - 26;
  If NDown * DDown + NUp * DUp > Avail Then
    If NUp > 0 Then DUp := MaxI(8, (Avail - NDown * DDown) Div NUp);
End;

{ coin bas gauche de la carte I de la pile P }
Procedure CardXY(P, I : LongInt; Var X, Y : LongInt);
Var K, DDown, DUp, Base : LongInt;
Begin
  PileXY(P, X, Y);
  If P >= P_TAB Then
  Begin
    ColStep(P, DDown, DUp);
    For K := 0 To I - 1 Do
      If Up[(P) * 52 + K] <> 0 Then Y := Y - DUp Else Y := Y - DDown;
  End
  Else If (P = P_WASTE) And Draw3 Then
  Begin
    Base := MaxI(0, PN[P] - 3);
    If I > Base Then X := X + (I - Base) * 16;
  End;
End;

{ dos : carte blanche arrondie, motif choisi copie par GpiDrawBits }
Procedure DrawBack(Hps, X, Y : LongInt);
Var P : Array[0..7] Of LongInt; N : LongInt;
Begin
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_WHITE, DRO_FILL, 10);
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_BLACK, DRO_OUTLINE, 10);
  N := BackStyle;
  If (N < 0) Or (N >= NBack) Then N := 0;
  P[0] := X + 5; P[1] := Y + 4; P[2] := X + 5 + BKW; P[3] := Y + 4 + BKH;
  P[4] := 0; P[5] := 0; P[6] := BKW; P[7] := BKH;
  Dummy := GpiDrawBits(Hps, LongInt(@BackBits[N * BKSZ]), LongInt(@BmiB), 4, LongInt(@P), $CC, 0);
End;

{ disposition des symboles d'une carte numerotee : colonne (G, C, D) et
  ligne (0 a 6) de chaque symbole }
Function PipLayout(N : LongInt) : String;
Begin
  Case N Of
    1 : PipLayout := 'C3';
    2 : PipLayout := 'C0C6';
    3 : PipLayout := 'C0C3C6';
    4 : PipLayout := 'G0D0G6D6';
    5 : PipLayout := 'G0D0C3G6D6';
    6 : PipLayout := 'G0D0G3D3G6D6';
    7 : PipLayout := 'G0D0C1G3D3G6D6';
    8 : PipLayout := 'G0D0C1G3D3C5G6D6';
    9 : PipLayout := 'G0D0G2D2C3G4D4G6D6';
  Else
    PipLayout := 'G0D0C1G2D2G4D4C5G6D6';
  End;
End;

Procedure DrawPips(Hps, X, Y, C : LongInt; Fg : LongInt);
Var L, S : String; K, Px, Py, Cx : LongInt;
Begin
  L := PipLayout(Rank(C) + 1);
  S := SuitCh(C);
  Cx := X + CardW Div 2 - 4;
  K := 1;
  While K < Length(L) Do
  Begin
    Case L[K] Of
      'G' : Px := Cx - 14;
      'D' : Px := Cx + 14;
    Else
      Px := Cx;
    End;
    Py := Y + CardH - 34 - ((Ord(L[K + 1]) - 48) * (CardH - 50)) Div 6;
    TextXY(Hps, Px, Py, S, Fg, CLR_WHITE);
    K := K + 2;
  End;
End;

{ face : Full = carte entierement visible (le centre et l'indice du bas
  ne sont dessines que pour elle) ; FaceStyle 1 : grands indices }
Procedure DrawFace(Hps, X, Y, C : LongInt; Hilite, Full : Boolean);
Var Fg, Bg, W : LongInt; S : String;
Begin
  If Hilite Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, Bg, DRO_FILL, 10);
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_BLACK, DRO_OUTLINE, 10);
  If IsRed(C) Then Fg := CLR_RED Else Fg := CLR_BLACK;
  S := RankName(Rank(C));
  If (FaceStyle = 1) And (FontH > 0) Then
  Begin
    { grands indices : coin plein de la couleur, texte blanc }
    W := (Length(S) + 1) * 8 + 4;
    GBox(Hps, X + 3, Y + CardH - 20, X + 3 + W, Y + CardH - 4, Fg, DRO_FILL, 4);
    TextXY(Hps, X + 5, Y + CardH - 20, S + SuitCh(C), CLR_WHITE, Fg);
    If Not Full Then Exit;
    BigText(Hps, X + CardW Div 2 - Length(S) * 8, Y + 42, S, 2, Fg);
    BigText(Hps, X + CardW Div 2 - 8, Y + 8, SuitCh(C), 2, Fg);
    GBox(Hps, X + CardW - 4 - W, Y + 4, X + CardW - 4, Y + 20, Fg, DRO_FILL, 4);
    TextXY(Hps, X + CardW - 2 - W, Y + 4, S + SuitCh(C), CLR_WHITE, Fg);
    Exit;
  End;
  TextXY(Hps, X + 4, Y + CardH - 20, S, Fg, Bg);
  TextXY(Hps, X + 4 + Length(S) * 8, Y + CardH - 20, SuitCh(C), Fg, Bg);
  If Not Full Then Exit;
  If Rank(C) >= 10 Then
  Begin
    { figure : cadre colore, lettre et symbole }
    GBox(Hps, X + 16, Y + 22, X + CardW - 17, Y + CardH - 23, CLR_DARKBLUE, DRO_OUTLINE, 0);
    GBox(Hps, X + 17, Y + 23, X + CardW - 18, Y + CardH - 24, CLR_YELLOW, DRO_FILL, 0);
    GBox(Hps, X + 22, Y + CardH Div 2 - 2, X + CardW - 23, Y + CardH - 30, Fg, DRO_FILL, 8);
    TextXY(Hps, X + CardW Div 2 - 8, Y + CardH Div 2 - 18, S + SuitCh(C), Fg, CLR_YELLOW);
    GLn(Hps, X + 22, Y + CardH Div 2 - 2, X + CardW Div 2, Y + CardH - 30, CLR_YELLOW);
    GLn(Hps, X + CardW Div 2, Y + CardH - 30, X + CardW - 23, Y + CardH Div 2 - 2, CLR_YELLOW);
  End
  Else If Rank(C) = 0 Then
  Begin
    GBox(Hps, X + CardW Div 2 - 14, Y + CardH Div 2 - 14, X + CardW Div 2 + 14, Y + CardH Div 2 + 14, Fg,
         DRO_OUTLINE, 28);
    TextXY(Hps, X + CardW Div 2 - 4, Y + CardH Div 2 - 8, SuitCh(C), Fg, Bg);
  End
  Else DrawPips(Hps, X, Y, C, Fg);
  { indice du coin bas droit apres les symboles (leur fond ne le cache pas) }
  TextXY(Hps, X + CardW - 6 - (Length(S) + 1) * 8, Y + 4, S + SuitCh(C), Fg, Bg);
End;

Procedure DrawEmpty(Hps, X, Y : LongInt; S : String);
Var L : LongInt;
Begin
  L := FeltLn[Felt And 3];
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, L, DRO_OUTLINE, 10);
  GBox(Hps, X + 1, Y + 1, X + CardW - 2, Y + CardH - 2, L, DRO_OUTLINE, 10);
  If S <> '' Then TextXY(Hps, X + CardW Div 2 - Length(S) * 4, Y + CardH Div 2 - 8, S, L, FeltClr[Felt And 3]);
End;

{ cadre du curseur : rectangle (bas gauche, haut droit) de la pile ou de
  la sequence visee }
Procedure CurRect(Var X1, Y1, X2, Y2 : LongInt);
Var X, Y : LongInt;
Begin
  If (CurPile >= P_TAB) And (PN[CurPile] > 0) And (CurIdx >= 0) Then
  Begin
    CardXY(CurPile, CurIdx, X, Y);
    Y2 := Y + CardH - 1;
    CardXY(CurPile, PN[CurPile] - 1, X, Y);
    X1 := X; Y1 := Y; X2 := X + CardW - 1;
  End
  Else
  Begin
    If (CurPile < P_TAB) And (PN[CurPile] > 0) Then CardXY(CurPile, PN[CurPile] - 1, X, Y)
    Else PileXY(CurPile, X, Y);
    X1 := X; Y1 := Y; X2 := X + CardW - 1; Y2 := Y + CardH - 1;
  End;
End;

Procedure PaintAll(H : LongInt);
Var Hps, P, I, X, Y, First, Cnt, X1, Y1, X2, Y2, Bg : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  Bg := FeltClr[Felt And 3];
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  For P := 0 To NPile - 1 Do
  Begin
    PileXY(P, X, Y);
    Cnt := PN[P];
    { cartes qui glissent (demonstration) : dessinees a part }
    If AnimOn And (P = AnimFrom) Then Cnt := AnimIdx;
    If Cnt = 0 Then
    Begin
      If P = P_STOCK Then DrawEmpty(Hps, X, Y, 'O')
      Else If (P >= P_FOUND) And (P < P_TAB) Then DrawEmpty(Hps, X, Y, Chr(3 + P - P_FOUND))
      Else DrawEmpty(Hps, X, Y, '');
    End
    Else
    Begin
      First := 0;
      If P < P_TAB Then
      Begin
        First := Cnt - 1;
        If (P = P_WASTE) And Draw3 Then First := MaxI(0, Cnt - 3);
      End;
      For I := First To Cnt - 1 Do
      Begin
        CardXY(P, I, X, Y);
        If Up[(P) * 52 + I] <> 0 Then
          DrawFace(Hps, X, Y, Cards[(P) * 52 + I], (P = SelPile) And (I >= SelIdx), I = Cnt - 1)
        Else DrawBack(Hps, X, Y);
      End;
    End;
  End;
  If AnimOn Then
    For I := AnimIdx To PN[AnimFrom] - 1 Do
      DrawFace(Hps, AnimX, AnimY - (I - AnimIdx) * 18, Cards[AnimFrom * 52 + I], False, I = PN[AnimFrom] - 1);
  { curseur du clavier et de la manette : cadre jaune }
  If CurOn And Not Demo Then
  Begin
    CurRect(X1, Y1, X2, Y2);
    GBox(Hps, X1 - 2, Y1 - 2, X2 + 2, Y2 + 2, CLR_YELLOW, DRO_OUTLINE, 12);
    GBox(Hps, X1 - 3, Y1 - 3, X2 + 3, Y2 + 3, CLR_YELLOW, DRO_OUTLINE, 12);
    GBox(Hps, X1 - 4, Y1 - 4, X2 + 4, Y2 + 4, CLR_BLACK, DRO_OUTLINE, 12);
  End;
  If Demo Then
    S := 'D' + #130 + 'monstration - score : ' + IStr(Score) + ', coups : ' + IStr(Moves) +
         ' - clic ou touche : arr' + #136 + 'ter'
  Else If StMsg <> '' Then S := StMsg
  Else
  Begin
    S := 'Score : ' + IStr(Score) + '    Coups : ' + IStr(Moves) + '    Pioche : ' + IStr(PN[P_STOCK]);
    If Draw3 Then S := S + '    (tirage de 3 cartes)' Else S := S + '    (tirage de 1 carte)';
  End;
  TextXY(Hps, 8, 4, S, CLR_WHITE, Bg);
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ message de la barre d'etat pendant T tics }
Procedure Status(S : String; T : LongInt);
Begin
  StMsg := S; StMsgT := T;
  If TestMode <> 0 Then Log('[etat] ' + S);
  Redraw;
End;

{ ==================================================================== }
{ Regles                                                                }
{ ==================================================================== }

{ copie de l'etat S (0..MaxUndo-1) vers l'etat D ; -1 : etat courant }
Procedure CopyState(Src, Dst : LongInt);
Var K, A, B : LongInt;
Begin
  For K := 0 To NPile * 52 - 1 Do
  Begin
    If Src < 0 Then
    Begin
      A := Cards[K]; B := Up[K];
    End
    Else
    Begin
      A := UCards[Src * NPile * 52 + K]; B := UUp[Src * NPile * 52 + K];
    End;
    If Dst < 0 Then
    Begin
      Cards[K] := A; Up[K] := B;
    End
    Else
    Begin
      UCards[Dst * NPile * 52 + K] := A; UUp[Dst * NPile * 52 + K] := B;
    End;
  End;
  For K := 0 To NPile - 1 Do
    If Src < 0 Then UN[Dst * NPile + K] := PN[K]
    Else If Dst < 0 Then PN[K] := UN[Src * NPile + K]
    Else UN[Dst * NPile + K] := UN[Src * NPile + K];
  If Src < 0 Then
  Begin
    UScore[Dst] := Score; UMoves[Dst] := Moves;
  End
  Else If Dst < 0 Then
  Begin
    Score := UScore[Src]; Moves := UMoves[Src];
  End
  Else
  Begin
    UScore[Dst] := UScore[Src]; UMoves[Dst] := UMoves[Src];
  End;
End;

Procedure SaveUndo;
Var K : LongInt;
Begin
  If NUndo >= MaxUndo Then
  Begin
    For K := 1 To MaxUndo - 1 Do CopyState(K, K - 1);
    NUndo := MaxUndo - 1;
  End;
  CopyState(-1, NUndo);
  Inc(NUndo);
End;

{ premiere carte visible d'une colonne (PN si aucune) }
Function FirstUp(P : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := PN[P];
  While (K > 0) And (Up[P * 52 + K - 1] <> 0) Do Dec(K);
  FirstUp := K;
End;

{ curseur ramene sur une carte valable de sa pile }
Procedure CurFix;
Var F : LongInt;
Begin
  If (CurPile < 0) Or (CurPile >= NPile) Then CurPile := P_TAB;
  If CurPile < P_TAB Then
  Begin
    CurIdx := PN[CurPile] - 1;
    Exit;
  End;
  If PN[CurPile] = 0 Then
  Begin
    CurIdx := -1;
    Exit;
  End;
  F := FirstUp(CurPile);
  If F >= PN[CurPile] Then F := PN[CurPile] - 1;
  If CurIdx < F Then CurIdx := F;
  If CurIdx > PN[CurPile] - 1 Then CurIdx := PN[CurPile] - 1;
End;

Procedure NewGame;
Var Deck : Array[0..51] Of LongInt; K, J, T, P : LongInt;
Begin
  For K := 0 To 51 Do Deck[K] := K;
  For K := 51 DownTo 1 Do
  Begin
    J := Rnd(K + 1);
    T := Deck[K]; Deck[K] := Deck[J]; Deck[J] := T;
  End;
  For P := 0 To NPile - 1 Do PN[P] := 0;
  K := 0;
  For P := 0 To 6 Do
    For J := 0 To P Do
    Begin
      Cards[(P_TAB + P) * 52 + J] := Deck[K];
      If J = P Then Up[(P_TAB + P) * 52 + J] := 1 Else Up[(P_TAB + P) * 52 + J] := 0;
      Inc(K);
    End;
  For P := 0 To 6 Do PN[P_TAB + P] := P + 1;
  While K < 52 Do
  Begin
    Cards[(P_STOCK) * 52 + PN[P_STOCK]] := Deck[K];
    Up[(P_STOCK) * 52 + PN[P_STOCK]] := 0;
    Inc(PN[P_STOCK]);
    Inc(K);
  End;
  Score := 0; Moves := 0;
  NUndo := 0; SelPile := -1; DragPile := -1; Won := False;
  AnimOn := False; VicOn := False; AutoOn := False;
  DemoProg := 1; DemoNew := 0;
  CurPile := P_TAB; CurIdx := 0; CurFix;
  StMsg := ''; StMsgT := 0;
  PlaySnd(S_SHUF);
  Redraw;
End;

Function TopCard(P : LongInt) : LongInt;
Begin
  If PN[P] = 0 Then TopCard := -1 Else TopCard := Cards[(P) * 52 + PN[P] - 1];
End;

{ la carte C peut-elle aller sur la pile P (Count cartes deplacees) ? }
Function CanDrop(C, P, Count : LongInt) : Boolean;
Var T : LongInt;
Begin
  CanDrop := False;
  T := TopCard(P);
  If (P >= P_FOUND) And (P < P_TAB) Then
  Begin
    If Count <> 1 Then Exit;
    If T < 0 Then CanDrop := (Rank(C) = 0) And (Suit(C) = P - P_FOUND)
    Else CanDrop := (Suit(C) = Suit(T)) And (Rank(C) = Rank(T) + 1);
  End
  Else If P >= P_TAB Then
  Begin
    If T < 0 Then CanDrop := Rank(C) = 12
    Else CanDrop := (Up[(P) * 52 + PN[P] - 1] <> 0) And (IsRed(C) <> IsRed(T)) And (Rank(C) + 1 = Rank(T));
  End;
End;

Procedure VicStart; Forward;

Procedure CheckWin;
Var P, N : LongInt;
Begin
  N := 0;
  For P := P_FOUND To P_FOUND + 3 Do N := N + PN[P];
  If (N = 52) And Not Won Then
  Begin
    Won := True;
    AutoOn := False;
    Redraw;
    If TestMode <> 0 Then Exit;
    PlaySnd(S_WIN);
    VicStart;
  End;
End;

{ deplacer les cartes From[Idx..] vers To }
Function MoveCards(From, Idx, Dest : LongInt) : Boolean;
Var Count, K : LongInt;
Begin
  MoveCards := False;
  If (From = Dest) Or (Idx < 0) Or (Idx >= PN[From]) Or (Up[(From) * 52 + Idx] = 0) Then Exit;
  Count := PN[From] - Idx;
  If (From < P_TAB) And (Count <> 1) Then Exit;
  If Not CanDrop(Cards[(From) * 52 + Idx], Dest, Count) Then Exit;
  SaveUndo;
  For K := 0 To Count - 1 Do
  Begin
    Cards[(Dest) * 52 + PN[Dest] + K] := Cards[(From) * 52 + Idx + K];
    Up[(Dest) * 52 + PN[Dest] + K] := 1;
  End;
  PN[Dest] := PN[Dest] + Count;
  PN[From] := Idx;
  { score }
  If (Dest >= P_FOUND) And (Dest < P_TAB) Then Score := Score + 10
  Else If From = P_WASTE Then Score := Score + 5
  Else If (From >= P_FOUND) And (From < P_TAB) Then Score := MaxI(0, Score - 15);
  If (Dest >= P_FOUND) And (Dest < P_TAB) Then PlaySnd(S_FOUND) Else PlaySnd(S_DROP);
  { la carte cachee decouverte se retourne }
  If (From >= P_TAB) And (PN[From] > 0) And (Up[(From) * 52 + PN[From] - 1] = 0) Then
  Begin
    Up[(From) * 52 + PN[From] - 1] := 1;
    Score := Score + 5;
    PlayLater(S_FLIP, 4);
  End;
  Inc(Moves);
  MoveCards := True;
  SelPile := -1;
  CurFix;
  Redraw;
  CheckWin;
End;

Procedure DealStock;
Var K, N : LongInt;
Begin
  SaveUndo;
  SelPile := -1;
  If PN[P_STOCK] = 0 Then
  Begin
    { la defausse redevient la pioche }
    If PN[P_WASTE] = 0 Then
    Begin
      Dec(NUndo);
      PlaySnd(S_BAD);
      Exit;
    End;
    For K := PN[P_WASTE] - 1 DownTo 0 Do
    Begin
      Cards[(P_STOCK) * 52 + PN[P_STOCK]] := Cards[(P_WASTE) * 52 + K];
      Up[(P_STOCK) * 52 + PN[P_STOCK]] := 0;
      Inc(PN[P_STOCK]);
    End;
    PN[P_WASTE] := 0;
    If Not Draw3 Then Score := MaxI(0, Score - 100);
    PlaySnd(S_RECY);
  End
  Else
  Begin
    If Draw3 Then N := MinI(3, PN[P_STOCK]) Else N := 1;
    For K := 1 To N Do
    Begin
      Cards[(P_WASTE) * 52 + PN[P_WASTE]] := Cards[(P_STOCK) * 52 + PN[P_STOCK] - 1];
      Up[(P_WASTE) * 52 + PN[P_WASTE]] := 1;
      Inc(PN[P_WASTE]);
      Dec(PN[P_STOCK]);
    End;
    PlaySnd(S_DEAL);
  End;
  Inc(Moves);
  CurFix;
  Redraw;
End;

{ carte cachee au bas d'une colonne : retournee }
Procedure FlipTop(P : LongInt);
Begin
  SaveUndo;
  Up[(P) * 52 + PN[P] - 1] := 1;
  Score := Score + 5;
  PlaySnd(S_FLIP);
  CurFix;
  Redraw;
End;

{ la carte du dessus de P va sur sa fondation }
Function ToFoundation(P : LongInt) : Boolean;
Var F : LongInt;
Begin
  ToFoundation := False;
  If (PN[P] = 0) Or ((P >= P_FOUND) And (P < P_TAB)) Or (P = P_STOCK) Then Exit;
  If Up[P * 52 + PN[P] - 1] = 0 Then Exit;
  For F := P_FOUND To P_FOUND + 3 Do
    If CanDrop(TopCard(P), F, 1) Then
    Begin
      ToFoundation := MoveCards(P, PN[P] - 1, F);
      Exit;
    End;
End;

{ fin automatique : une carte vers sa fondation ; False s'il n'y en a plus }
Function AutoStep : Boolean;
Var P : LongInt;
Begin
  AutoStep := False;
  For P := P_WASTE To P_TAB + 6 Do
    If (P < P_FOUND) Or (P >= P_TAB) Then
      If ToFoundation(P) Then
      Begin
        AutoStep := True;
        Exit;
      End;
End;

{ fin automatique : toutes les cartes vont aux fondations (une par
  cinq tics de la minuterie, avec le son ; d'un coup sans fenetre) }
Procedure AutoFinish;
Begin
  If Client = 0 Then
  Begin
    While AutoStep And Not Won Do ;
    Exit;
  End;
  AutoOn := True; AutoT := 0;
End;

{ pile et carte sous le point (X, Y) : P, I (-1 : rien) }
Procedure HitTest(X, Y : LongInt; Var P, I : LongInt);
Var K, Q, Cx, Cy, First : LongInt;
Begin
  P := -1; I := -1;
  For Q := 0 To NPile - 1 Do
  Begin
    PileXY(Q, Cx, Cy);
    If PN[Q] = 0 Then
    Begin
      If (X >= Cx) And (X < Cx + CardW) And (Y >= Cy) And (Y < Cy + CardH) Then
      Begin
        P := Q; I := -1;
      End;
    End
    Else
    Begin
      First := 0;
      If Q < P_TAB Then First := PN[Q] - 1;
      For K := First To PN[Q] - 1 Do
      Begin
        CardXY(Q, K, Cx, Cy);
        If (X >= Cx) And (X < Cx + CardW) And (Y >= Cy) And (Y < Cy + CardH) Then
        Begin
          P := Q; I := K;
        End;
      End;
    End;
  End;
End;

Procedure ButtonDown(X, Y : LongInt);
Var P, I : LongInt;
Begin
  HitTest(X, Y, P, I);
  DragPile := -1;
  CurOn := False;
  If P < 0 Then
  Begin
    SelPile := -1;
    Redraw;
    Exit;
  End;
  If P = P_STOCK Then
  Begin
    DealStock;
    Exit;
  End;
  { carte cachee au bas d'une colonne : retournee }
  If (I >= 0) And (P >= P_TAB) And (I = PN[P] - 1) And (Up[(P) * 52 + I] = 0) Then
  Begin
    FlipTop(P);
    Exit;
  End;
  { une carte choisie et un clic sur une autre pile : deplacement }
  If (SelPile >= 0) And (P <> SelPile) Then
  Begin
    If Not MoveCards(SelPile, SelIdx, P) Then
    Begin
      SelPile := -1;
      PlaySnd(S_BAD);
      Redraw;
    End;
    Exit;
  End;
  If (I >= 0) And (Up[(P) * 52 + I] <> 0) Then
  Begin
    DragPile := P; DragIdx := I; DownX := X; DownY := Y;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
  End;
End;

Procedure ButtonUp(X, Y : LongInt);
Var P, I : LongInt;
Begin
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If DragPile < 0 Then Exit;
  HitTest(X, Y, P, I);
  If (P >= 0) And (P <> DragPile) Then
  Begin
    If Not MoveCards(DragPile, DragIdx, P) Then
    Begin
      PlaySnd(S_BAD);
      Redraw;
    End;
  End
  Else
  Begin
    { simple clic : la carte (et celles qui la recouvrent) est choisie }
    If (SelPile = DragPile) And (SelIdx = DragIdx) Then SelPile := -1
    Else
    Begin
      SelPile := DragPile; SelIdx := DragIdx;
      PlaySnd(S_PICK);
    End;
    Redraw;
  End;
  DragPile := -1;
End;

Procedure DoUndo;
Begin
  If NUndo = 0 Then
  Begin
    PlaySnd(S_BAD);
    Exit;
  End;
  Dec(NUndo);
  CopyState(NUndo, -1);
  SelPile := -1; Won := False; AutoOn := False;
  PlaySnd(S_PICK);
  CurFix;
  Redraw;
End;

{ ==================================================================== }
{ Curseur : clavier et manette                                          }
{ ==================================================================== }

{ colonne d'ecran (0 a 6) d'une pile }
Function PileCol(P : LongInt) : LongInt;
Begin
  If P = P_STOCK Then PileCol := 0
  Else If P = P_WASTE Then PileCol := 1
  Else If P < P_TAB Then PileCol := 3 + P - P_FOUND
  Else PileCol := P - P_TAB;
End;

{ D : 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure CurMove(D : LongInt);
Var C : LongInt;
Begin
  If Not CurOn Then
  Begin
    CurOn := True;
    CurFix;
    Redraw;
    Exit;
  End;
  Case D Of
    0 :
      If (CurPile >= P_TAB) And (CurIdx > FirstUp(CurPile)) And (CurIdx > 0) Then Dec(CurIdx)
      Else If CurPile >= P_TAB Then
      Begin
        C := CurPile - P_TAB;
        If C = 0 Then CurPile := P_STOCK
        Else If C <= 2 Then CurPile := P_WASTE
        Else CurPile := P_FOUND + C - 3;
      End;
    1 :
      If CurPile < P_TAB Then
      Begin
        CurPile := P_TAB + PileCol(CurPile);
        CurIdx := PN[CurPile] - 1;
      End
      Else If CurIdx < PN[CurPile] - 1 Then Inc(CurIdx);
    2 :
      If CurPile < P_TAB Then
      Begin
        If CurPile = P_STOCK Then CurPile := P_FOUND + 3 Else Dec(CurPile);
      End
      Else
      Begin
        If CurPile = P_TAB Then CurPile := P_TAB + 6 Else Dec(CurPile);
        CurIdx := PN[CurPile] - 1;
      End;
    3 :
      If CurPile < P_TAB Then
      Begin
        If CurPile = P_FOUND + 3 Then CurPile := P_STOCK Else Inc(CurPile);
      End
      Else
      Begin
        If CurPile = P_TAB + 6 Then CurPile := P_TAB Else Inc(CurPile);
        CurIdx := PN[CurPile] - 1;
      End;
  End;
  CurFix;
  Redraw;
End;

{ A ou Entree : prendre, poser, retourner, piocher ; False : refuse }
Function CurAction : Boolean;
Var P : LongInt;
Begin
  CurAction := True;
  CurOn := True;
  CurFix;
  P := CurPile;
  If SelPile < 0 Then
  Begin
    If P = P_STOCK Then
    Begin
      DealStock;
      Exit;
    End;
    If PN[P] = 0 Then
    Begin
      CurAction := False;
      Exit;
    End;
    If (P >= P_TAB) And (Up[P * 52 + PN[P] - 1] = 0) Then
    Begin
      FlipTop(P);
      Exit;
    End;
    SelPile := P;
    If P >= P_TAB Then SelIdx := CurIdx Else SelIdx := PN[P] - 1;
    PlaySnd(S_PICK);
    Redraw;
    Exit;
  End;
  If P = SelPile Then
  Begin
    SelPile := -1;
    PlaySnd(S_DROP);
    Redraw;
    Exit;
  End;
  If Not MoveCards(SelPile, SelIdx, P) Then CurAction := False;
End;

{ B ou Echap : lacher la carte prise }
Procedure CurCancel;
Begin
  If SelPile >= 0 Then
  Begin
    SelPile := -1;
    Redraw;
  End;
End;

{ Y ou F : la carte prise (si c'est la derniere de sa pile) ou celle de
  la pile visee va sur sa fondation }
Function CurFound : Boolean;
Begin
  If (SelPile >= 0) And (SelIdx = PN[SelPile] - 1) Then CurFound := ToFoundation(SelPile)
  Else CurFound := ToFoundation(CurPile);
End;

{ ==================================================================== }
{ Glissement d'une carte (demonstration)                                }
{ ==================================================================== }

Const AnimN = 6;

{ rectangle des cartes qui glissent a la position (X, Y), redessine }
Procedure AnimInval(X, Y : LongInt);
Var Rc : Array[0..3] Of LongInt; N : LongInt;
Begin
  N := PN[AnimFrom] - AnimIdx;
  Rc[0] := X - 1; Rc[1] := Y - (N - 1) * 18 - 1; Rc[2] := X + CardW + 1; Rc[3] := Y + CardH + 1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure AnimStart(From, Idx, Dest : LongInt);
Var X, Y : LongInt;
Begin
  If (Client = 0) Or (TestMode <> 0) Then
  Begin
    If Not MoveCards(From, Idx, Dest) Then ;
    Exit;
  End;
  AnimFrom := From; AnimIdx := Idx; AnimDest := Dest; AnimStep := 0;
  CardXY(From, Idx, AnimX0, AnimY0);
  If (Dest >= P_TAB) And (PN[Dest] > 0) Then
  Begin
    CardXY(Dest, PN[Dest] - 1, X, Y);
    Y := Y - 18;
  End
  Else PileXY(Dest, X, Y);
  AnimX1 := X; AnimY1 := Y;
  AnimX := AnimX0; AnimY := AnimY0;
  AnimOn := True;
  PlaySnd(S_PICK);
  AnimInval(AnimX, AnimY);
End;

Procedure AnimTick;
Begin
  AnimInval(AnimX, AnimY);
  Inc(AnimStep);
  AnimX := AnimX0 + (AnimX1 - AnimX0) * AnimStep Div AnimN;
  AnimY := AnimY0 + (AnimY1 - AnimY0) * AnimStep Div AnimN;
  If AnimStep >= AnimN Then
  Begin
    AnimOn := False;
    If Not MoveCards(AnimFrom, AnimIdx, AnimDest) Then Redraw;
    Exit;
  End;
  AnimInval(AnimX, AnimY);
End;

{ ==================================================================== }
{ Victoire : les cartes quittent les fondations et rebondissent         }
{ ==================================================================== }
{ positions en 1/16 de point ; la trace reste sur le tapis jusqu'au
  prochain dessin complet de la fenetre }

Procedure VicLaunch;
Var F, K, X, Y : LongInt;
Begin
  VicCur := -1;
  For K := 0 To 3 Do
  Begin
    F := (VicN + K) Mod 4;
    If VicLeft[F] > 0 Then
    Begin
      Dec(VicLeft[F]);
      VicCur := Cards[(P_FOUND + F) * 52 + VicLeft[F]];
      PileXY(P_FOUND + F, X, Y);
      VicX := X * 16; VicY := Y * 16;
      VicVx := (3 + Rnd(5)) * 16 + Rnd(16);
      If Rnd(3) > 0 Then VicVx := -VicVx;
      VicVy := Rnd(5) * 16;
      Inc(VicN);
      Exit;
    End;
  End;
End;

Procedure VicStart;
Var K : LongInt;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  For K := 0 To 3 Do VicLeft[K] := PN[P_FOUND + K];
  VicN := 0; VicTicks := 0;
  VicOn := True;
  VicLaunch;
End;

Procedure VicEnd;
Begin
  If Not VicOn Then Exit;
  VicOn := False;
  Redraw;
  If Demo Then DemoWait := 30
  Else ShowMsg('Bravo, vous avez gagn' + #130 + ' ! Score : ' + IStr(Score) + ', en ' + IStr(Moves) + ' coups.',
               'Klondike');
End;

Procedure VicTick;
Var Hps, K, X, Y, F : LongInt;
Begin
  Inc(VicTicks);
  If (VicCur < 0) Or (Demo And (VicN > 10)) Or (VicTicks > 1500) Then
  Begin
    VicEnd;
    Exit;
  End;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  For K := 1 To 4 Do
  Begin
    VicX := VicX + VicVx; VicY := VicY + VicVy;
    VicVy := VicVy - 10;
    If VicY < 0 Then
    Begin
      VicY := 0;
      VicVy := -VicVy * 3 Div 4;
    End;
    DrawFace(Hps, VicX Div 16, VicY Div 16, VicCur, False, True);
  End;
  { carte sortie de la fenetre : la suivante (la fondation montre sa
    nouvelle carte du dessus) }
  If (VicX Div 16 < -CardW) Or (VicX Div 16 > CW) Then
  Begin
    For F := 0 To 3 Do
    Begin
      PileXY(P_FOUND + F, X, Y);
      If VicLeft[F] > 0 Then DrawFace(Hps, X, Y, Cards[(P_FOUND + F) * 52 + VicLeft[F] - 1], False, True)
      Else
      Begin
        GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, FeltClr[Felt And 3], DRO_FILL, 0);
        DrawEmpty(Hps, X, Y, Chr(3 + F));
      End;
    End;
    VicLaunch;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur joue seul                                }
{ ==================================================================== }

{ coup choisi : 1 deplacement (From, Idx, Dest), 2 piocher, 0 aucun }
Function DemoChoose(Var From, Idx, Dest : LongInt) : LongInt;
Var P, D, F, C, K : LongInt; KingWait, Empty : Boolean;
Begin
  DemoChoose := 1;
  { 1. une carte vers sa fondation }
  For P := P_WASTE To P_TAB + 6 Do
    If ((P < P_FOUND) Or (P >= P_TAB)) And (PN[P] > 0) Then
      If Up[P * 52 + PN[P] - 1] <> 0 Then
        For D := P_FOUND To P_FOUND + 3 Do
          If CanDrop(TopCard(P), D, 1) Then
          Begin
            From := P; Idx := PN[P] - 1; Dest := D;
            Exit;
          End;
  { 2. une sequence qui decouvre une carte cachee (un roi va dans une
    colonne vide) }
  For P := P_TAB To P_TAB + 6 Do
  Begin
    F := FirstUp(P);
    If (F > 0) And (F < PN[P]) Then
    Begin
      C := Cards[P * 52 + F];
      For D := P_TAB To P_TAB + 6 Do
        If (D <> P) And (PN[D] > 0) And CanDrop(C, D, PN[P] - F) Then
        Begin
          From := P; Idx := F; Dest := D;
          Exit;
        End;
      For D := P_TAB To P_TAB + 6 Do
        If (D <> P) And (PN[D] = 0) And CanDrop(C, D, PN[P] - F) Then
        Begin
          From := P; Idx := F; Dest := D;
          Exit;
        End;
    End;
  End;
  { 3. la carte de la defausse vers une colonne }
  If PN[P_WASTE] > 0 Then
  Begin
    C := TopCard(P_WASTE);
    For D := P_TAB To P_TAB + 6 Do
      If (PN[D] > 0) And CanDrop(C, D, 1) Then
      Begin
        From := P_WASTE; Idx := PN[P_WASTE] - 1; Dest := D;
        Exit;
      End;
    For D := P_TAB To P_TAB + 6 Do
      If (PN[D] = 0) And CanDrop(C, D, 1) Then
      Begin
        From := P_WASTE; Idx := PN[P_WASTE] - 1; Dest := D;
        Exit;
      End;
  End;
  { 4. une colonne entiere (qui ne commence pas par un roi) deplacee pour
    liberer une place quand un roi attend (defausse, ou roi qui couvre
    des cartes cachees) et qu'aucune colonne n'est vide }
  KingWait := (PN[P_WASTE] > 0) And (Rank(TopCard(P_WASTE)) = 12);
  Empty := False;
  For P := P_TAB To P_TAB + 6 Do
  Begin
    If PN[P] = 0 Then Empty := True;
    F := FirstUp(P);
    If (F > 0) And (F < PN[P]) And (Rank(Cards[P * 52 + F]) = 12) Then KingWait := True;
  End;
  If KingWait And Not Empty Then
    For P := P_TAB To P_TAB + 6 Do
      If (PN[P] > 0) And (FirstUp(P) = 0) And (Rank(Cards[P * 52]) <> 12) Then
        For D := P_TAB To P_TAB + 6 Do
          If (D <> P) And (PN[D] > 0) And CanDrop(Cards[P * 52], D, PN[P]) Then
          Begin
            From := P; Idx := 0; Dest := D;
            Exit;
          End;
  { 5. piocher (ou recycler la defausse) }
  K := PN[P_STOCK] + PN[P_WASTE];
  If K > 0 Then DemoChoose := 2 Else DemoChoose := 0;
End;

{ un coup de la demonstration ; Sync : sans glissement (essais) ;
  rend 0 coup joue, 1 partie gagnee, 2 partie bloquee }
Function DemoPlay(Sync : Boolean) : LongInt;
Var A, From, Idx, Dest : LongInt;
Begin
  DemoPlay := 0;
  { garde-fou : une donne qui n'en finit pas est abandonnee }
  If Moves > 2000 Then
  Begin
    DemoPlay := 2;
    Exit;
  End;
  If Won Then
  Begin
    DemoPlay := 1;
    Exit;
  End;
  A := DemoChoose(From, Idx, Dest);
  If A = 1 Then
  Begin
    DemoProg := 1;
    If Sync Then
    Begin
      If Not MoveCards(From, Idx, Dest) Then DemoPlay := 2;
    End
    Else AnimStart(From, Idx, Dest);
    If Won Then DemoPlay := 1;
  End
  Else If A = 2 Then
  Begin
    { tour complet de la pioche sans coup utile : partie bloquee }
    If PN[P_STOCK] = 0 Then
    Begin
      If DemoProg = 0 Then
      Begin
        DemoPlay := 2;
        Exit;
      End;
      DemoProg := 0;
    End;
    DealStock;
  End
  Else DemoPlay := 2;
End;

Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo Then Dummy := WinSetWindowText(Frame, Z('Klondike - D' + #130 + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Klondike'));
  SetMark(CM_DEMO, Demo);
End;

Procedure StartDemo;
Begin
  Demo := True; CurOn := False; DemoWait := 20; DemoNew := 0;
  SetTitle;
  NewGame;
End;

{ arret : nouvelle partie pour le joueur }
Procedure StopDemo;
Begin
  If Not Demo Then Exit;
  Demo := False; AnimOn := False; VicOn := False; AutoOn := False;
  SetTitle;
  NewGame;
  Status('D' + #130 + 'monstration arr' + #136 + 't' + #130 + 'e : ' + #133 + ' vous de jouer.', 60);
End;

Procedure DemoTick;
Var R : LongInt;
Begin
  If DemoWait > 0 Then
  Begin
    Dec(DemoWait);
    Exit;
  End;
  If DemoNew <> 0 Then
  Begin
    Inc(DemoDeals);
    NewGame;
    DemoWait := 20;
    Exit;
  End;
  R := DemoPlay(False);
  If R = 1 Then
  Begin
    Inc(DemoWins);
    DemoNew := 1;
    If Not VicOn Then DemoWait := 30;
  End
  Else If R = 2 Then
  Begin
    DemoNew := 1; DemoWait := 45;
    Status('D' + #130 + 'monstration : plus aucun coup utile, nouvelle donne...', 45);
  End
  Else DemoWait := 11;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadDir, PadRep, PadAsk, RumbleT : LongInt;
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

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or Demo Or (FnRumble = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Function GpZStr(Ofs : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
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
  If Length(S) > 32 Then S := Copy(S, 1, 32);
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
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au ' +
         'clavier et ' + #133 + ' la souris.');
    Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais GpOpen a ' + #130 + 'chou' + #130 +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + #147 + 'leur USB utilisable.');
    Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + #130 + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + #130 + 'e et pr' + #136 + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + #135 + 'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d' + #130 + 'branch' + #130 + 'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + #130 + 'tect' + #130 + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + #147 + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.' + Chr(10) + Chr(10) + 'Croix ou stick : curseur ; A : prendre ou poser ; B : l' + #131 + 'cher ; ' +
       'X : piocher ; Y : vers la fondation ; LB ou Vue : annuler ; RB : terminer ; Menu : nouvelle partie.');
  Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadDir := -1; PadRep := 0; PadAsk := 0; PadPrev := 0;
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  SetMark(CM_DRAW1, Not Draw3); SetMark(CM_DRAW3, Draw3);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, Demo);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ un etat de la manette (boutons B, stick X et Y) a chaque tic ; appelee
  aussi par les essais (/TEST) avec des etats simules }
Procedure PadHandle(B, X, Y : LongInt);
Var Nw, D : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  { demonstration, victoire : un bouton les arrete }
  If Demo Then
  Begin
    If Nw <> 0 Then StopDemo;
    PadDir := -1;
    Exit;
  End;
  If VicOn Then
  Begin
    If Nw <> 0 Then VicEnd;
    PadDir := -1;
    Exit;
  End;
  { question : nouvelle partie ? }
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then
    Begin
      PadAsk := 0;
      NewGame;
    End
    Else If (Nw And GB_B) <> 0 Then
    Begin
      PadAsk := 0;
      Status('', 0);
    End;
    PadDir := -1;
    Exit;
  End;
  { direction : croix, ou stick franchement incline (l'axe le plus marque
    l'emporte) ; 0 haut, 1 bas, 2 gauche, 3 droite }
  D := -1;
  If (Abs(X) > GP_DIG) Or (Abs(Y) > GP_DIG) Then
  Begin
    If Abs(X) >= Abs(Y) Then
    Begin
      If X > 0 Then D := 3 Else D := 2;
    End
    Else If Y > 0 Then D := 0 Else D := 1;
  End;
  If (B And GB_UP) <> 0 Then D := 0
  Else If (B And GB_DOWN) <> 0 Then D := 1
  Else If (B And GB_LEFT) <> 0 Then D := 2
  Else If (B And GB_RIGHT) <> 0 Then D := 3;
  If D < 0 Then PadDir := -1
  Else If D <> PadDir Then
  Begin
    PadDir := D; PadRep := PAD_DELAY;
    CurMove(D);
  End
  Else
  Begin
    Dec(PadRep);
    If PadRep <= 0 Then
    Begin
      PadRep := PAD_RATE;
      CurMove(D);
    End;
  End;
  If (Nw And GB_A) <> 0 Then
    If Not CurAction Then
    Begin
      PlaySnd(S_BAD);
      PadRumble(0, 60, 3);
    End;
  If (Nw And GB_B) <> 0 Then CurCancel;
  If (Nw And GB_X) <> 0 Then
  Begin
    CurOn := True;
    DealStock;
  End;
  If (Nw And GB_Y) <> 0 Then
  Begin
    CurOn := True;
    If Not CurFound Then
    Begin
      PlaySnd(S_BAD);
      PadRumble(0, 60, 3);
    End;
  End;
  If (Nw And (GB_LB Or GB_VIEW)) <> 0 Then DoUndo;
  If (Nw And GB_RB) <> 0 Then AutoFinish;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    If (Moves = 0) Or Won Then NewGame
    Else
    Begin
      PadAsk := 1;
      Status('Nouvelle partie (' + IStr(Moves) + ' coups perdus) ? A : oui ; B : non.', 0);
    End;
  End;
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
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadDir := -1; PadRep := 0; PadAsk := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      CurOn := True;
      Status('Manette ' + IStr(PadIdx + 1) + ' branch' + #130 + 'e' + PadName + '.', 75);
    End
    Else
    Begin
      RumbleT := 0;
      Status('Manette ' + IStr(PadIdx + 1) + ' d' + #130 + 'branch' + #130 + 'e : le clavier et la souris ' +
             'restent utilisables.', 75);
    End;
  End;
  If PadConn = 0 Then Exit;
  PadHandle(GpSt[1], GpSt[2], GpSt[3]);
End;

{ ==================================================================== }
{ Reglages : KLONDIKE.INI, a cote de KLONDIKE.EXE                       }
{ ==================================================================== }

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'KLONDIKE.INI';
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

Procedure IniMake;
Begin
  IniLen := 0;
  IniPut('[Klondike]');
  If Draw3 Then IniPut('Tirage=3') Else IniPut('Tirage=1');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Dos=' + IStr(BackStyle));
  IniPut('Faces=' + IStr(FaceStyle));
  IniPut('Tapis=' + IStr(Felt));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumeroManette=' + IStr(PadIdx + 1));
End;

Procedure SaveIni;
Var H, Act : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  IniMake;
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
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
  If Key = 'TIRAGE' Then Draw3 := V = 3
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'DOS' Then BackStyle := Clamp(V, 0, NBack - 1)
  Else If Key = 'FACES' Then FaceStyle := Clamp(V, 0, 1)
  Else If Key = 'TAPIS' Then Felt := Clamp(V, 0, 3)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMEROMANETTE' Then PadIdx := Clamp(V, 1, 4) - 1;
End;

{ lecture du texte de IniBuf (IniLen octets) }
Procedure IniParse;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 80 Then S := S + Chr(IniBuf[K]);
End;

Procedure LoadIni;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  IniParse;
End;

{ ==================================================================== }
{ Boite "Apparence des cartes" : modele de dialogue construit en        }
{ memoire (comme l'Horloge), avec une fenetre d'apercu                  }
{ ==================================================================== }

Var
  DN, DlgHw, PrevHw, PendBack, PendFace, PendFelt : LongInt;
  DCls, DSt, DX, DY, DW, DH, DId : Array[0..MaxDI - 1] Of LongInt;
  DTxt : Array[0..MaxDI - 1] Of String[40];
  DtB : Array[0..4095] Of Byte;

Procedure DlgNew(T : String; W, H : LongInt);
Begin
  DN := 1;
  DCls[0] := WCC_FRAME; DTxt[0] := T; DW[0] := W; DH[0] := H; DId[0] := 100;
  DSt[0] := WS_VISIBLE Or FS_DLGBORDER;
End;

Procedure DlgAdd(Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt);
Begin
  If DN >= MaxDI Then Exit;
  DCls[DN] := Cls; DTxt[DN] := T; DSt[DN] := St Or WS_VISIBLE;
  DX[DN] := X; DY[DN] := Y; DW[DN] := W; DH[DN] := H; DId[DN] := Id;
  Inc(DN);
End;

Procedure DGroup(T : String; X, Y, W, H : LongInt);
Begin
  DlgAdd(WCC_STATIC, T, SS_GROUPBOX Or WS_GROUP, X, Y, W, H, 98);
End;

Procedure DRadio(T : String; X, Y, W, Id : LongInt; First : Boolean);
Var St : LongInt;
Begin
  St := WS_TABSTOP Or BS_AUTORADIOBUTTON;
  If First Then St := St Or WS_GROUP;
  DlgAdd(WCC_BUTTON, T, St, X, Y, W, 20, Id);
End;

Procedure DButton(T : String; X, Y, W, Id : LongInt; Def : Boolean);
Var St : LongInt;
Begin
  St := WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  DlgAdd(WCC_BUTTON, T, St, X, Y, W, 26, Id);
End;

{ ecriture du modele (unites de 2 points), boite centree sur la fenetre }
Procedure DlgBuild;
Var A, K, Off, FcOff, L, Sx, Sy, Wt, Ht, Fx, Fy, Fw, Fh : LongInt; Swp : Array[0..8] Of LongInt; S : String;
  Procedure It(K, NCh, Cls, St, X, Y, Cx, Cy, Id, Ctl : LongInt);
  Begin
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A, 0); WrW(A + 2, NCh); WrW(A + 4, 0); WrW(A + 6, Cls); WrW(A + 8, 0); WrW(A + 10, 0);
    WrL(A + 12, St); WrW(A + 16, X); WrW(A + 18, Y); WrW(A + 20, Cx); WrW(A + 22, Cy); WrW(A + 24, Id);
    WrW(A + 26, $FFFF); WrW(A + 28, Ctl);
  End;
Begin
  FillChar(DtB, SizeOf(DtB), 0);
  Off := 14 + DN * 30;
  FcOff := Off;
  WrW(LongInt(@DtB) + Off, 10); WrL(LongInt(@DtB) + Off + 2, FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER);
  Off := Off + 10;
  Sx := WinQuerySysValue(HWND_DESKTOP, 20); Sy := WinQuerySysValue(HWND_DESKTOP, 21);
  Wt := DW[0] + 6; Ht := DH[0] + 26;
  For K := 0 To 8 Do Swp[K] := 0;
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  Fx := Swp[4]; Fy := Swp[3]; Fw := Swp[2]; Fh := Swp[1];
  If Fw <= 0 Then
  Begin
    Fx := 0; Fy := 0; Fw := Sx; Fh := Sy;
  End;
  Fx := Fx + (Fw - Wt) Div 2;
  Fy := Fy + (Fh - Ht) Div 2;
  If Fx + Wt > Sx Then Fx := Sx - Wt;
  If Fy + Ht > Sy Then Fy := Sy - Ht;
  If Fx < 0 Then Fx := 0;
  If Fy < 0 Then Fy := 0;
  It(0, DN - 1, WCC_FRAME, DSt[0], Fx Div 2, Fy Div 2, Wt Div 2, Ht Div 2, DId[0], FcOff);
  For K := 1 To DN - 1 Do
    It(K, 0, DCls[K], DSt[K], (3 + DX[K]) Div 2, (3 + DH[0] - DY[K] - DH[K]) Div 2, DW[K] Div 2, DH[K] Div 2,
       DId[K], $FFFF);
  For K := 0 To DN - 1 Do
  Begin
    S := DTxt[K];
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A + 8, Length(S)); WrW(A + 10, Off);
    PutZ(LongInt(@DtB) + Off, S);
    Off := Off + Length(S) + 1;
  End;
  WrW(LongInt(@DtB), Off); WrW(LongInt(@DtB) + 2, 0); WrW(LongInt(@DtB) + 4, 850); WrW(LongInt(@DtB) + 6, 14);
  L := $FFFF;
  For K := DN - 1 DownTo 1 Do
    If (DCls[K] = WCC_BUTTON) And ((DSt[K] And BS_DEFAULT) <> 0) Then L := K;
  WrW(LongInt(@DtB) + 8, 1); WrW(LongInt(@DtB) + 10, L); WrW(LongInt(@DtB) + 12, 0);
End;

{ apercu : tapis, un dos et deux faces avec les choix en cours }
Function PrevProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, B0, F0, T0 : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  PrevProc := 0;
  If Msg = WM_PAINT Then
  Begin
    Hps := WinBeginPaint(H, 0, 0);
    If Hps = 0 Then Exit;
    B0 := BackStyle; F0 := FaceStyle; T0 := Felt;
    BackStyle := PendBack; FaceStyle := PendFace; Felt := PendFelt;
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), FeltClr[Felt And 3]);
    DrawBack(Hps, 8, (Rc[3] - CardH) Div 2);
    DrawFace(Hps, 86, (Rc[3] - CardH) Div 2, 3 * 13 + 9, False, True);
    DrawFace(Hps, 164, (Rc[3] - CardH) Div 2, 12, False, True);
    BackStyle := B0; FaceStyle := F0; Felt := T0;
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  PrevProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Procedure SetCheck(Id : LongInt; On : Boolean);
Begin
  Dummy := WinSendDlgItemMsg(DlgHw, Id, BM_SETCHECK, Ord(On), 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, K : LongInt;
Begin
  DlgProc := 0;
  DlgHw := H;
  Case Msg Of
    WM_INITDLG :
      Begin
        For K := 0 To NBack - 1 Do SetCheck(ID_BACK + K, K = PendBack);
        For K := 0 To 1 Do SetCheck(ID_FACE + K, K = PendFace);
        For K := 0 To 3 Do SetCheck(ID_FELT + K, K = PendFelt);
        { fenetre d'apercu, au meme endroit que le cadre "Apercu" }
        PrevHw := WinCreateWindow(H, Z('KLAPERCU'), 0, WS_VISIBLE, 3 + 218, 3 + DH[0] - 28 - 112, 242, 112, H,
                                  HWND_TOP, ID_PREV, 0, 0);
        Exit;
      End;
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1);
        If Hi16(Mp1) = BN_CLICKED Then
        Begin
          If (Id >= ID_BACK) And (Id < ID_BACK + NBack) Then PendBack := Id - ID_BACK
          Else If (Id >= ID_FACE) And (Id < ID_FACE + 2) Then PendFace := Id - ID_FACE
          Else If (Id >= ID_FELT) And (Id < ID_FELT + 4) Then PendFelt := Id - ID_FELT;
          If PrevHw <> 0 Then Dummy := WinInvalidateRect(PrevHw, 0, 0);
        End;
        Exit;
      End;
  End;
  DlgProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

Procedure LookDialog;
Var K, H, R : LongInt;
Begin
  PendBack := BackStyle; PendFace := FaceStyle; PendFelt := Felt; PrevHw := 0;
  DlgNew('Apparence des cartes', 474, 322);
  For K := 0 To NBack - 1 Do DRadio(BackName(K), 22, 30 + K * 29, 178, ID_BACK + K, K = 0);
  DRadio('~Classiques', 226, 172, 100, ID_FACE, True);
  DRadio('~Grands indices', 330, 172, 132, ID_FACE + 1, False);
  DRadio('~Vert', 226, 222, 100, ID_FELT, True);
  DRadio('~Bleu', 330, 222, 100, ID_FELT + 1, False);
  DRadio('~Rouge', 226, 244, 100, ID_FELT + 2, False);
  DRadio('Gr~is', 330, 244, 100, ID_FELT + 3, False);
  DButton('OK', 10, 284, 96, DID_OK, True);
  DButton('Annuler', 116, 284, 96, DID_CANCEL, False);
  { cadres apres les boutons : ils passent sous eux (HWND_BOTTOM) }
  DGroup('Dos des cartes', 10, 6, 196, 262);
  DGroup('Aper' + #135 + 'u', 214, 6, 250, 140);
  DGroup('Faces des cartes', 214, 150, 250, 50);
  DGroup('Tapis', 214, 204, 250, 64);
  DlgBuild;
  Inc(InDlg);
  H := WinCreateDlg(HWND_DESKTOP, Frame, LongInt(@DlgProc), LongInt(@DtB), 0);
  If H = 0 Then
  Begin
    Dec(InDlg);
    Exit;
  End;
  DlgHw := H;
  R := WinProcessDlg(H);
  Dummy := WinDestroyWindow(H);
  DlgHw := 0; PrevHw := 0;
  Dec(InDlg);
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If R = DID_OK Then
  Begin
    BackStyle := PendBack; FaceStyle := PendFace; Felt := PendFelt;
    SaveIni;
    Status('Apparence : ' + BackName(BackStyle) + ', faces ' +
           Copy('classiquesgrands indices', 1 + FaceStyle * 10, 10 + FaceStyle * 4) + '.', 75);
  End;
  Redraw;
End;

{ ==================================================================== }
{ Commandes, fenetre                                                    }
{ ==================================================================== }

Procedure SetDraw(Three : Boolean);
Begin
  Draw3 := Three;
  SetMarks;
End;

Procedure Command(Id : LongInt);
Begin
  { le menu arrete la demonstration }
  If Demo Then
  Begin
    StopDemo;
    If (Id = CM_DEMO) Or (Id = CM_NEW) Then Exit;
  End;
  If VicOn Then VicEnd;
  Case Id Of
    CM_NEW : NewGame;
    CM_UNDO : DoUndo;
    CM_AUTO : AutoFinish;
    CM_DEMO : StartDemo;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_DRAW1, CM_DRAW3 :
      Begin
        SetDraw(Id = CM_DRAW3);
        SaveIni;
        NewGame;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_LOOK : LookDialog;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then Status('Manette de jeu activ' + #130 + 'e.', 60)
        Else Status('Manette de jeu d' + #130 + 'sactiv' + #130 + 'e.', 60);
        SetMarks;
        SaveIni;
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
        Status('Manette ' + IStr(PadIdx + 1) + ' choisie.', 60);
        SetMarks;
        SaveIni;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Faites monter les quatre couleurs sur les fondations, de l''as au roi. Dans les colonnes, ' +
           'posez une carte sur une carte de rang sup' + #130 + 'rieur et de couleur oppos' + #130 + 'e ; ');
      LAdd('seul un roi va dans ' +
           'une colonne vide. Glissez les cartes, ou cliquez une carte puis sa destination ; double clic : ' +
           'vers la fondation. F2 : nouvelle partie, Ctrl+Z : annuler.' + Chr(10) + Chr(10));
      LAdd('Clavier : fl' + #138 + 'ches : curseur jaune (gauche, droite : pile voisine ; haut, bas : carte ' +
           'de d' + #130 + 'part de la s' + #130 + 'quence, puis l''autre rang' + #130 + 'e) ; Entr' + #130 +
           'e : prendre ou poser ; ');
      LAdd(#144 + 'chap : l' + #131 + 'cher ; Espace : piocher ; F : vers la fondation.' + Chr(10));
      LAdd('Manette : croix ou stick : curseur ; A : prendre ou poser ; B : l' + #131 + 'cher ; X : piocher ; ' +
           'Y : vers la fondation ; LB ou Vue : annuler ; RB : terminer automatiquement ; Menu : nouvelle ' +
           'partie.' + Chr(10) + Chr(10));
      LAdd('Partie -> D' + #130 + 'monstration (F3) : l''ordinateur joue seul ; un clic, une touche ou le ' +
           'menu l''arr' + #136 + 'te. Options -> Apparence des cartes : dos, faces et tapis. Options -> ' +
           'Sons.');
      Dummy := LMsgBox('Klondike - R' + #138 + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : ShowMsg('Klondike, patience pour OS2-Zero (Presentation Manager) : sons, manette de jeu, ' +
                       'd' + #130 + 'monstration et apparence des cartes. Programme ' + #130 + 'crit en Pascal ' +
                       'et compil' + #130 + ' par OS2PC.', 'A propos de Klondike');
  End;
End;

{ touches du curseur ; True si la touche est prise }
Function KeyHandle(Vk, Cc : LongInt) : Boolean;
Begin
  KeyHandle := True;
  Case Vk Of
    VK_UP : CurMove(0);
    VK_DOWN : CurMove(1);
    VK_LEFT : CurMove(2);
    VK_RIGHT : CurMove(3);
    VK_ENTER, VK_NEWLINE :
      If Not CurAction Then PlaySnd(S_BAD);
    VK_ESC : CurCancel;
    VK_SPACE :
      Begin
        CurOn := True;
        DealStock;
      End;
  Else
    If (Cc = Ord('f')) Or (Cc = Ord('F')) Then
    Begin
      CurOn := True;
      If Not CurFound Then PlaySnd(S_BAD);
    End
    Else KeyHandle := False;
  End;
End;

Procedure TimerTick;
Begin
  If InDlg > 0 Then Exit;
  PadPoll;
  If PendT > 0 Then
  Begin
    Dec(PendT);
    If PendT = 0 Then PlaySnd(PendSnd);
  End;
  If StMsgT > 0 Then
  Begin
    Dec(StMsgT);
    If StMsgT = 0 Then
    Begin
      StMsg := '';
      Redraw;
    End;
  End;
  If VicOn Then
  Begin
    VicTick;
    Exit;
  End;
  If AnimOn Then
  Begin
    AnimTick;
    Exit;
  End;
  If AutoOn Then
  Begin
    Inc(AutoT);
    If AutoT >= 4 Then
    Begin
      AutoT := 0;
      If Not AutoStep Then AutoOn := False;
    End;
    Exit;
  End;
  If Demo Then DemoTick;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; P, I, Vk, Cc : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : TimerTick;
    WM_BUTTON1DOWN :
      Begin
        If Demo Then StopDemo
        Else If VicOn Then VicEnd
        Else If Not AnimOn Then ButtonDown(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        If Not Demo And Not VicOn Then
        Begin
          HitTest(S16(Mp1), S16(Mp1 Shr 16), P, I);
          If P = P_STOCK Then DealStock
          Else If (P >= 0) And (I = PN[P] - 1) And (I >= 0) Then
            If Not ToFoundation(P) Then
            Begin
              PlaySnd(S_BAD);
              Redraw;
            End;
        End;
        DragPile := -1;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If (Lo16(Mp1) And KC_KEYUP) = 0 Then
      Begin
        Vk := 0; Cc := 0;
        If (Lo16(Mp1) And KC_VIRTUALKEY) <> 0 Then Vk := Hi16(Mp2);
        If (Lo16(Mp1) And KC_CHAR) <> 0 Then Cc := Lo16(Mp2) And 255;
        If Demo Then
        Begin
          { une touche arrete la demonstration (F3 aussi) }
          StopDemo;
          MainProc := 1;
        End
        Else If VicOn Then
        Begin
          VicEnd;
          MainProc := 1;
        End
        Else If Vk = VK_F2 Then NewGame
        Else If Vk = VK_F1 Then Command(CM_RULES)
        Else If Vk = VK_F3 Then Command(CM_DEMO)
        Else If ((Lo16(Mp1) And KC_CTRL) <> 0) And ((Lo16(Mp2) = 26) Or (Lo16(Mp2) = Ord('z')) Or
                (Lo16(Mp2) = Ord('Z'))) Then DoUndo
        Else If AnimOn Or AutoOn Then MainProc := 1
        Else If Not KeyHandle(Vk, Cc) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else MainProc := 1;
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultat sur COM1                                    }
{ ==================================================================== }

Var
  TFail : LongInt;

Procedure Check(Ok : Boolean; S : String);
Begin
  If Ok Then Log('  OK    ' + S)
  Else
  Begin
    Log('  ECHEC ' + S);
    Inc(TFail);
  End;
End;

Function CurStr : String;
Begin
  CurStr := 'curseur pile ' + IStr(CurPile) + ' carte ' + IStr(CurIdx);
End;

{ appui puis relache d'un bouton (deux tics) }
Procedure Press(B : LongInt);
Begin
  PadHandle(B, 0, 0);
  PadHandle(0, 0, 0);
End;

{ curseur amene sur la pile P (carte I dans une colonne) par la croix }
Function PadGoto(P, I : LongInt) : Boolean;
Var N, Tp, Cp, Lc, Lt : LongInt;
Begin
  PadGoto := False;
  For N := 1 To 60 Do
  Begin
    If (CurPile = P) And ((P < P_TAB) Or (CurIdx = I)) Then
    Begin
      PadGoto := True;
      Exit;
    End;
    Tp := Ord(P >= P_TAB); Cp := Ord(CurPile >= P_TAB);
    If Tp <> Cp Then
    Begin
      If Tp = 1 Then Press(GB_DOWN) Else Press(GB_UP);
    End
    Else If CurPile <> P Then
    Begin
      Lc := CurPile; Lt := P;
      If Lc < Lt Then Press(GB_RIGHT) Else Press(GB_LEFT);
    End
    Else If CurIdx > I Then Press(GB_UP)
    Else Press(GB_DOWN);
  End;
End;

Procedure TestSounds;
Var N, K, Pk, V : LongInt;
Begin
  Log('-- sons (MakeSounds, 11025 Hz, 8 bits)');
  MakeSounds;
  For N := 0 To 8 Do
  Begin
    Pk := 0;
    For K := 0 To SndLen[N] - 1 Do
    Begin
      V := Abs(SndBuf[SndOfs[N] + K] - 128);
      If V > Pk Then Pk := V;
    End;
    Check((SndLen[N] > 200) And (Pk > 8), 'son ' + IStr(N) + ' : ' + IStr(SndLen[N]) + ' echantillons (' +
          IStr(SndLen[N] * 1000 Div SndRate) + ' ms), crete ' + IStr(Pk));
  End;
  Check(SndLen[S_WIN] * 1000 Div SndRate > 1000, 'air de la victoire de plus d''une seconde');
End;

Procedure TestBacks;
Var N, K, C, Sum, Nc : LongInt; Seen : Array[0..255] Of Byte; Sums : Array[0..NBack - 1] Of LongInt; Diff : Boolean;
Begin
  Log('-- dos des cartes (MakeBacks, ' + IStr(BKW) + ' x ' + IStr(BKH) + ' points)');
  MakeBacks;
  Diff := True;
  For N := 0 To NBack - 1 Do
  Begin
    FillChar(Seen, SizeOf(Seen), 0);
    Sum := 0; Nc := 0;
    For K := 0 To BKSZ - 1 Do
    Begin
      C := BackBits[N * BKSZ + K];
      If Seen[C] = 0 Then
      Begin
        Seen[C] := 1;
        Inc(Nc);
      End;
      Sum := (Sum * 31 + C + K) And $FFFFFF;
    End;
    Sums[N] := Sum;
    For K := 0 To N - 1 Do
      If Sums[K] = Sum Then Diff := False;
    Check(Nc >= 3, 'dos ' + IStr(N) + ' (' + BackName(N) + ') : ' + IStr(Nc) + ' couleurs, empreinte ' + IStr(Sum));
  End;
  Check(Diff, 'les huit dos sont differents');
End;

Procedure TestPad;
Var A, From, Idx, Dest, K, M0, N0, Tries, D0 : LongInt; Ok : Boolean;
Begin
  Log('-- manette (etats de GpPoll simules) et curseur');
  Seed := 159; Draw3 := False;
  NewGame;
  PadUse := 1; PadConn := 1; PadPrev := 0; PadDir := -1; PadAsk := 0;
  Log('  donne /SEED:159 ; ' + CurStr);
  { X : piocher }
  N0 := PN[P_STOCK];
  Press(GB_X);
  Check((PN[P_STOCK] = N0 - 1) And (PN[P_WASTE] = 1), 'X pioche une carte (pioche ' + IStr(N0) + ' -> ' +
        IStr(PN[P_STOCK]) + ')');
  { deplacements du curseur }
  CurOn := True; CurPile := P_TAB; CurFix;
  Press(GB_RIGHT); Check(CurPile = P_TAB + 1, 'droite : colonne 2 (' + CurStr + ')');
  Press(GB_LEFT); Press(GB_LEFT); Check(CurPile = P_TAB + 6, 'gauche deux fois : colonne 7 (bouclage) (' + CurStr + ')');
  Press(GB_UP); Check(CurPile = P_FOUND + 3, 'haut depuis la colonne 7 : 4e fondation (' + CurStr + ')');
  Press(GB_RIGHT); Check(CurPile = P_STOCK, 'droite : pioche (bouclage de la rangee du haut) (' + CurStr + ')');
  Press(GB_RIGHT); Check(CurPile = P_WASTE, 'droite : defausse (' + CurStr + ')');
  Press(GB_DOWN); Check(CurPile = P_TAB + 1, 'bas : colonne 2 (' + CurStr + ')');
  { stick : un pas, puis repetition apres PAD_DELAY tics }
  CurPile := P_TAB; CurFix;
  For K := 1 To 14 Do PadHandle(0, 30000, 0);
  PadHandle(0, 0, 0);
  Check(CurPile = P_TAB + 3, 'stick a droite tenu 14 tics : 3 pas (1 + repetitions) (' + CurStr + ')');
  For K := 1 To 3 Do PadHandle(0, 0, -30000);
  PadHandle(0, 0, 0);
  Check(CurPile = P_TAB + 3, 'stick en bas dans une colonne d''une carte visible : reste (' + CurStr + ')');
  { un vrai coup, joue a la manette : prendre (A), aller, poser (A) }
  Ok := False; Tries := 0;
  While (Not Ok) And (Tries < 40) Do
  Begin
    Inc(Tries);
    A := DemoChoose(From, Idx, Dest);
    If A = 1 Then
    Begin
      M0 := Moves; D0 := PN[Dest];
      Ok := PadGoto(From, Idx);
      Check(Ok, 'curseur amene sur la pile ' + IStr(From) + ' carte ' + IStr(Idx) + ' (' + CurStr + ')');
      Press(GB_A);
      Check((SelPile = From) And (SelIdx = Idx), 'A prend la carte ' + RankName(Rank(Cards[From * 52 + Idx])) +
            ' (pile ' + IStr(SelPile) + ', carte ' + IStr(SelIdx) + ')');
      If PadGoto(Dest, PN[Dest] - 1) Then ;
      Press(GB_A);
      Check((Moves = M0 + 1) And (PN[Dest] > D0), 'A la pose sur la pile ' + IStr(Dest) + ' (coups ' + IStr(M0) +
            ' -> ' + IStr(Moves) + ', pile ' + IStr(D0) + ' -> ' + IStr(PN[Dest]) + ' cartes)');
      Ok := True;
    End
    Else If A = 2 Then Press(GB_X)
    Else Tries := 99;
  End;
  Check(Ok, 'un coup joue entierement a la manette');
  { LB : annuler }
  M0 := Moves;
  Press(GB_LB);
  Check(Moves = M0 - 1, 'LB annule le dernier coup (coups ' + IStr(M0) + ' -> ' + IStr(Moves) + ')');
  { A puis B : prendre puis lacher }
  CurPile := P_TAB + 6; CurFix;
  Press(GB_A);
  K := SelPile;
  Press(GB_B);
  Check((K = P_TAB + 6) And (SelPile = -1), 'A prend la colonne 7, B la lache');
  { coup refuse : la carte reste prise }
  CurPile := P_TAB + 6; CurFix; Press(GB_A);
  M0 := Moves;
  If PadGoto(P_FOUND, -1) Then ;
  Press(GB_A);
  Check((Moves = M0) Or (Rank(Cards[(P_TAB + 6) * 52 + 6]) = 0), 'pose refusee sur une fondation (sauf un as)');
  Press(GB_B);
  { Y : vers la fondation (cherche un as visible) }
  Ok := False;
  For K := P_TAB To P_TAB + 6 Do
    If (Not Ok) And (PN[K] > 0) And (Rank(TopCard(K)) = 0) Then
    Begin
      If PadGoto(K, PN[K] - 1) Then ;
      M0 := PN[P_FOUND + Suit(TopCard(K))];
      N0 := Suit(TopCard(K));
      Press(GB_Y);
      Check(PN[P_FOUND + N0] = M0 + 1, 'Y envoie l''as de la colonne ' + IStr(K - P_TAB + 1) + ' sur sa fondation');
      Ok := True;
    End;
  If Not Ok Then Log('  (pas d''as visible dans cette donne : essai de Y saute)');
  { Start : question, B non, Start puis A oui }
  M0 := Moves;
  Press(GB_MENU);
  Check(PadAsk = 1, 'Start (Menu) demande confirmation (' + StMsg + ')');
  Press(GB_B);
  Check((PadAsk = 0) And (Moves = M0), 'B : non, la partie continue');
  Press(GB_MENU); Press(GB_A);
  Check((PadAsk = 0) And (Moves = 0) And (PN[P_STOCK] = 24), 'Start puis A : nouvelle partie');
End;

Procedure TestKeys;
Var N0 : LongInt;
Begin
  Log('-- clavier (fleches, Entree, Espace, Echap, F)');
  Seed := 7; NewGame;
  CurOn := False;
  If KeyHandle(VK_RIGHT, 0) Then ;
  Check(CurOn And (CurPile = P_TAB), 'premiere fleche : le curseur apparait (' + CurStr + ')');
  If KeyHandle(VK_RIGHT, 0) Then ;
  If KeyHandle(VK_RIGHT, 0) Then ;
  Check(CurPile = P_TAB + 2, 'fleche droite deux fois : colonne 3 (' + CurStr + ')');
  N0 := PN[P_STOCK];
  If KeyHandle(VK_SPACE, 32) Then ;
  Check(PN[P_STOCK] = N0 - 1, 'Espace : pioche');
  If KeyHandle(VK_ENTER, 13) Then ;
  Check(SelPile = P_TAB + 2, 'Entree : prend la carte visee');
  If KeyHandle(VK_ESC, 27) Then ;
  Check(SelPile = -1, 'Echap : la lache');
  Check(KeyHandle(0, Ord('f')), 'F : vers la fondation (touche prise)');
End;

Procedure TestDemo(Three : Boolean; N : LongInt);
Var G, St, R, W, Bl, TotM : LongInt;
Begin
  If Three Then Log('-- demonstration, tirage de 3 cartes, ' + IStr(N) + ' donnes')
  Else Log('-- demonstration, tirage de 1 carte, ' + IStr(N) + ' donnes');
  Draw3 := Three;
  W := 0; Bl := 0; TotM := 0;
  For G := 1 To N Do
  Begin
    Seed := 1000 + G;
    NewGame;
    St := 0; R := 0;
    While (R = 0) And (St < 3000) Do
    Begin
      R := DemoPlay(True);
      Inc(St);
    End;
    If R = 1 Then Inc(W) Else If R = 2 Then Inc(Bl);
    TotM := TotM + Moves;
    Log('  donne ' + IStr(1000 + G) + ' : ' + Copy('en cours gagnee   bloquee  ', 1 + R * 9, 9) + ' en ' +
        IStr(Moves) + ' coups, score ' + IStr(Score) + ', fondations ' + IStr(PN[2] + PN[3] + PN[4] + PN[5]));
  End;
  Check(W + Bl = N, 'chaque donne se termine (gagnee ou bloquee) : ' + IStr(W) + ' gagnees, ' + IStr(Bl) +
        ' bloquees, ' + IStr(TotM) + ' coups');
  Check(W > 0, 'au moins une donne gagnee par la demonstration');
End;

Procedure TestIni;
Begin
  Log('-- reglages (KLONDIKE.INI)');
  Draw3 := True; SoundOn := 0; BackStyle := 5; FaceStyle := 1; Felt := 2; PadUse := 0; PadVib := 0; PadIdx := 2;
  IniMake;
  Draw3 := False; SoundOn := 1; BackStyle := 0; FaceStyle := 0; Felt := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  IniParse;
  Check(Draw3 And (SoundOn = 0) And (BackStyle = 5) And (FaceStyle = 1) And (Felt = 2) And (PadUse = 0) And
        (PadVib = 0) And (PadIdx = 2), 'ecriture puis relecture : tirage 3, son coupe, dos 5, grands indices, ' +
        'tapis rouge, manette 3');
  IniLen := 0;
  IniPut('[Klondike]'); IniPut('Dos=99'); IniPut('Tapis=-4'); IniPut('Faces=x');
  IniParse;
  Check((BackStyle = NBack - 1) And (Felt = 0) And (FaceStyle = 1), 'valeurs hors bornes ramenees, valeur ' +
        'illisible ignoree');
End;

Procedure RunTests;
Begin
  TFail := 0;
  CW := 632; CH := 406;
  Log('KLONDIKE /TEST : essais de la demande 159');
  TestSounds;
  TestBacks;
  TestPad;
  TestKeys;
  TestDemo(False, 20);
  TestDemo(True, 10);
  TestIni;
  If TFail = 0 Then Log('KLONDIKE /TEST : tous les essais ont reussi')
  Else Log('KLONDIKE /TEST : ' + IStr(TFail) + ' essai(s) en echec');
End;

Var
  Fl, H0, H1, H2, H3, H4, Sw, Sh, M, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  K, E : LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919 + Dt[4] * 104729;
  Draw3 := False; NUndo := 0; SelPile := -1; DragPile := -1;
  TestMode := 0; InDlg := 0; SoundOn := 1; BackStyle := 0; FaceStyle := 0; Felt := 0;
  CurOn := False; CurPile := P_TAB; CurIdx := 0; StMsg := ''; StMsgT := 0;
  Demo := False; DemoWait := 0; DemoProg := 1; DemoNew := 0; DemoWins := 0; DemoDeals := 0;
  AutoOn := False; AnimOn := False; VicOn := False; PendSnd := 0; PendT := 0; SndCur := 0; SndEnd := 0;
  Frame := 0; Client := 0; FontH := 0;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadDir := -1; PadRep := 0; PadAsk := 0; RumbleT := 0;
  IniPathSet;
  LoadIni;
  { /SEED:n : donne choisie (parties reproductibles) ; /DEMO ; /TEST }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/DEMO' Then Demo := True;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MakeBacks;
  LoadFont;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee : le curseur se montre tout de suite }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
      CurOn := True;
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('KLONDIKE'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('KLAPERCU'), LongInt(@PrevProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('KLONDIKE'), Z2('Klondike'), 0, 0, 0,
                              LongInt(@Client));
  { barre de menus : Partie, Options, Manette, Aide }
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_AUTO, '~Terminer automatiquement');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + #130 + 'monstration' + Chr(9) + 'F3');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_DRAW1, 'Tirer ~1 carte');
  MItem(MIS_TEXT, 0, CM_DRAW3, 'Tirer ~3 cartes');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_LOOK, 'A~pparence des cartes...');
  MenuClose(H2, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, #144 + 'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Klondike');
  MenuClose(H3, 2);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, MaxI(0, Sh - 470), MinI(Sw, 640), MinI(Sh, 470),
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  SetMarks;
  If Demo Then StartDemo Else NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TICK);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
