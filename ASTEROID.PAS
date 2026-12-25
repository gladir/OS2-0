{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024 (prototype), 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ASTEROID - Asteroide (jeu d'adresse) pour le Presentation
                Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program ASTEROID;

{$R-,S-,I-}

{ Compilation : OS2PC ASTEROID.PAS   (produit ASTEROID.EXE)

  Portage vers OS/2-0 du prototype ASTEROID.PAS du depot 7iles (Turbo
  Pascal et BGI : vaisseau en triangle, asteroides en cercles, tirs en
  points, fleches et Espace) : fenetre de Presentation Manager avec menus,
  image en memoire (GpiDrawBits, seules les parties qui bougent sont
  recopiees), espace etoile avec une planete, asteroides en roches
  crateres, vaisseau en relief, tirs lumineux, explosions, panneau du
  pointage, pause, sons (demande 202 : voir plus bas), barre d'etat et
  apparence d'OS/2.

  Regles du prototype : le vaisseau reste au centre et tourne ; les
  asteroides arrivent des bords en ligne droite ; un tir detruit un
  asteroide (10 points) ; un asteroide qui touche le vaisseau coute une
  vie et vide le ciel ; trois vies.
  Ce qui est ajoute : des vagues (tous les 15 asteroides detruits, ils
  sont plus nombreux et plus rapides), le record de la seance, la souris.

  Clavier : fleches gauche et droite (tourner), Espace (tirer ; maintenue :
  tir continu), P (pause), F2 (nouvelle partie), D (demonstration), F1
  (regles).
  Souris : le vaisseau vise le pointeur, clic : tirer.
  Parametres : /SEED:n ; /AUTO (demarre en mode Demonstration) ;
  /NOSOUND (sans les sons) ; /TEST (essais sans fenetre, resultat sur le
  port serie COM1 ; demande 202).

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom
  (DosQueryProcAddr : GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble,
  GpHostCount), puis appelees par GpCall (adresse dans un registre, comme
  au Casse-Brique). Sans la DLL, ou sans manette branchee, le jeu se joue
  comme avant au clavier et a la souris (le menu Manette est alors grise,
  sauf "Etat de la manette..."). GpOpen est appele une fois, GpPoll a
  chaque tic de la minuterie du jeu (WM_TIMER, 40 ms) et GpClose en
  sortant. Commandes : stick gauche (ou droit) : le vaisseau vise la
  direction du stick (il tourne vers elle, plus ou moins vite selon la
  sensibilite ; zone morte au centre) ; croix gauche et droite, ou LB et
  RB : tourner (comme les fleches) ; A ou gachette droite (RT) : tirer,
  maintenu : tir continu ; A reprend aussi apres une pause et rejoue apres
  la fin de la partie ; Menu (Start) : pause ; Affichage (View/Back) :
  nouvelle partie, confirmee dans le jeu par A (B ou Menu : non) si une
  partie est en cours ; Y : demonstration (demande 202). Vibrations : une
  forte secousse quand le vaisseau est touche, une petite pour un
  asteroide detruit (un peu plus forte pour un gros), une breve a chaque
  nouvelle vague ; aucune en demonstration. Une manette debranchee
  pendant la partie la met en pause avec un message ; rebranchee, Menu, A
  ou P reprend. Reglages : utiliser la manette, vibrations, sensibilite
  lente, normale ou rapide (vitesse de rotation), manette 1 a 4. Pendant
  une boite de message, la minuterie ne fait rien (InDlg) et les
  vibrations sont coupees. La lecture de la manette (PadPoll) passe par
  PadApply, que les essais /TEST appellent avec des etats fabriques.

  Sons (demande 202). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans le
  Billard et Hex 2048 (avant, elle etait importee) : sans elle, ou sans
  carte son (MDMPLAY rend 5053, et le jeu cesse alors de l'appeler), le
  jeu reste muet et rien n'attend. Les sons sont fabriques en memoire au
  demarrage (8 bits, 11025 Hz, aucun fichier) : notes en onde
  triangulaire et bruits (percussif, filtre, ou "tenu" : plus chaque
  echantillon de bruit est tenu longtemps, plus le bruit est grave),
  additionnes dans un accumulateur puis ramenes sur 8 bits. Tir (un
  "piou" qui descend), asteroide brise (trois sons selon sa taille : un
  gros est plus long et plus grave qu'un moyen, un moyen qu'un petit),
  vaisseau detruit (grondement et note qui tombe), bouclier (le vaisseau
  revient, protege : note qui monte en scintillant), vague finie (quatre
  notes qui montent), nouvelle partie, partie finie (arpege descendant).
  Le vaisseau d'origine ne se deplace pas (il reste au centre et n'a ni
  propulsion ni hyperespace) : pas de son de propulsion ; les regles
  n'ont pas de vie gagnee. Melange (comme le Billard) : les sons sont
  places dans une ligne de temps (Live), au plus un tir et trois
  asteroides brises par tic de 40 ms ; MDM ne jouant qu'un son a la fois,
  le melange est rejoue a partir de maintenant avec la fin des sons deja
  partis (tout de suite si rien ne jouait, sinon au plus un depart tous
  les deux tics ; les deux tampons de sortie servent a tour de role).
  Partie -> Sons coupe ou remet les sons (avant : Options -> Son).

  Demonstration (demande 202, Partie -> Demonstration, D, Y de la
  manette, ou /AUTO) : l'ordinateur pilote le vaisseau au rythme reel
  (minuterie de 40 ms). A chaque tic, il cherche l'asteroide le plus
  menacant : celui qui passera le plus pres du vaisseau (distance au
  point le plus proche de sa trajectoire inferieure a son rayon plus une
  marge) le plus tot ; a defaut, le plus proche. Il anticipe : le point
  de visee est la ou l'asteroide sera quand le tir l'atteindra (trois
  approximations du temps de vol, tir de 9 points par tic parti du nez a
  24 points). Il tourne de 7 degres par tic au plus, tire quand il est
  aligne a la taille apparente de l'asteroide pres et que le point de
  rencontre est dans le ciel, et laisse de cote un asteroide deja vise par
  un tir en vol. Il n'est pas parfait : un petit ecart de visee et un
  temps de reaction tires au hasard a chaque nouvelle cible, si bien que
  les vagues rapides finissent par l'emporter. La partie finie, la
  suivante commence 4 s plus tard. Le titre devient "Asteroide -
  Demonstration" et la barre d'etat le rappelle ; le record n'est pas
  change par la demonstration. Un clic, une touche, un bouton (la croix,
  ou le stick sorti de sa zone morte) de la manette, ou une commande du
  menu Partie l'arrete : une nouvelle partie attend le joueur.

  Reglages (demande 202) : ASTEROID.INI, a cote d'ASTEROID.EXE (sons,
  manette, vibrations, sensibilite, numero de la manette), lu au
  demarrage et ecrit a chaque changement ; sur le CD-ROM (lecture
  seule), l'ecriture echoue sans bruit. Aide -> Commandes resume la
  souris, le clavier, la manette et la demonstration. }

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
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  VK_UP = $16; VK_PAUSE = $0D;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 104;
  CM_RULES = 301; CM_ABOUT = 302;
  { demande 202 : demonstration, sons (menu Partie), commandes }
  CM_DEMO = 105; CM_SOUND = 106; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_SENS1 = 411; CM_SENS2 = 412; CM_SENS3 = 413;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick (visee) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 12000;
  { minuterie : 40 ms ; demonstration : partie suivante 4 s apres la fin,
    rotation de 7 degres par tic au plus }
  TickMs = 40; DemoWaitGame = 100; DemoRot = 7;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_SHOT = 0; SN_BIG = 1; SN_MED = 2; SN_SMALL = 3; SN_SHIP = 4; SN_SHIELD = 5; SN_WAVE = 6; SN_OVER = 7;
  SN_START = 8; NSnd = 9;
  AccMax = 22000; LiveMax = 44100;
  MaxExpTick = 3;                  { asteroides brises entendus par tic }
  BW = 456; BH = 400; OX = 8; OY = 8;
  PnX = 472; PW = 146;
  CWant = 624; CHWant = 436;
  MaxDirty = 160; MaxSpr = 130;
  SCX = 228; SCY = 200;                   { le vaisseau (prototype : au centre) }
  MaxRock = 20; MaxShot = 20; MaxPart = 64;
  { couleurs de l'image }
  C_SPACE = 0; C_WHITE = 1; C_STAR1 = 2; C_STAR2 = 3; C_STAR3 = 4; C_PLANET = 5; C_PLSHADE = 6; C_PLLIGHT = 7;
  C_RING = 8; C_NEB1 = 9; C_ROCKD = 10; C_ROCKM = 11; C_ROCKL = 12; C_CRATER = 13; C_HULL = 14; C_HULLD = 15;
  C_ACCENT = 16; C_COCKPIT = 17; C_FLAME1 = 18; C_FLAME2 = 19; C_SHOT = 20; C_GLOW = 21; C_EXP1 = 22;
  C_EXP2 = 23; C_EXP3 = 24; C_EXP4 = 25; C_BANNER = 26; C_YELLOW = 27; C_RED = 28; C_GREEN = 29; C_NEB2 = 30;
  C_SHIELD = 31;
  NPal = 32;
  Pal : Array[0..NPal - 1] Of LongInt = (
    $050814, $FFFFFF, $5A6478, $A0AAC0, $F0F4FF, $3C5AA0, $1E2D64, $78A0DC,
    $B4A078, $1C1430, $46403A, $6E6258, $9A8A7C, $37302C, $C8CDD7, $787D8C,
    $D23228, $50C8FF, $FFDC50, $FF821E, $FFFFC8, $FF783C, $FFFADC, $FFE650,
    $FF9628, $C83214, $14143C, $FFE650, $FF5050, $50DC78, $140C24, $50A0FF);
  S_TITLE = 0; S_PLAY = 1; S_HIT = 2; S_PAUSE = 3; S_OVER = 4;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DX1, DY1, DX2, DY2 : Array[0..MaxDirty - 1] Of LongInt;
  SX1, SY1, SX2, SY2 : Array[0..MaxSpr - 1] Of LongInt;
  NDirty, NSpr : LongInt;
  { asteroides : position et vitesse en 1/16 de pixel }
  RX, RY, RVX, RVY, RR, RAlive : Array[0..MaxRock - 1] Of LongInt;
  RowL, RowR : Array[0..MaxRock - 1, 0..48] Of LongInt;
  CrX, CrY, CrR : Array[0..MaxRock - 1, 0..2] Of LongInt;
  { tirs }
  TX, TY, TVX, TVY, TLife : Array[0..MaxShot - 1] Of LongInt;
  { eclats }
  PX, PY, PVX, PVY, PLife, PCol : Array[0..MaxPart - 1] Of LongInt;
  ShipA, RotDir, RotTime, FireHeld, FireCool, Invul, Lives, Score, Best, Wave, Killed, SpawnWait : LongInt;
  State, Wait, Seed, AutoAll, Tick, MouseAim, AimA : LongInt;
  Banner, Banner2, Msg : String;
  BannerC : LongInt;
  CosT, SinT : Array[0..359] Of LongInt;   { x 1024 }
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { demande 202 : essais, demonstration, compteurs }
  TestMode, InTick, ShotTick, ExpTick, NShots, NHits, NRumble : LongInt;
  DemoTgt, DemoErr, DemoReact, DemoUntil : LongInt;
  DemoCov : Array[0..MaxRock - 1] Of LongInt;   { asteroide deja vise jusqu'au tic }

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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  InDlg : LongInt;                     { boite de message ouverte : minuterie au repos }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadSens, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadAskPend, RumbleT, RumbleBig : LongInt;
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

{ vibration de T tics (40 ms) ; une petite (Big = 0) n'interrompt pas une
  grande }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Inc(NRumble);
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;


Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

{ ==================================================================== }
{ Sons (demande 202) : fabriques en memoire (8 bits, 11025 Hz),         }
{ melanges, joues par MDM.DLL chargee a l'execution                     }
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

Var
  SndBuf : Array[0..89999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LpPrev : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays, LiveFresh, NFastFlush : LongInt;
  SndCount : Array[0..NSnd - 1] Of LongInt;    { sons places (essais) }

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
  AccLen := SndRate * Ms Div 1000;
  If AccLen > AccMax Then AccLen := AccMax;
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 note percussive (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif, 4 bruit filtre percussif, 5 bruit "tenu" (grondement) :
  chaque valeur de bruit est tenue de F1 a F2 echantillons (plus c'est
  long, plus c'est grave), decroissance lineaire }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel, H, Nv : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100; H := 0; Nv := 0;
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
    Else If Kind = 5 Then
    Begin
      Env := 255 * (Len - K) Div Len;
      If K < 30 Then Env := Env * K Div 30;
    End
    Else
    Begin
      Env := 255 * (Len - K) Div Len;
      Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind = 5 Then
    Begin
      If H <= 0 Then
      Begin
        NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
        Nv := ((NoiseR Shr 16) And 255) - 128;
        H := F;
        If H < 1 Then H := 1;
      End;
      Dec(H);
      V := Nv * Vol Div 128;
    End
    Else If Kind >= 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
      If Kind = 4 Then
      Begin
        { filtre passe-bas (moyenne glissante) : bruit plus doux }
        LpPrev := (LpPrev * 3 + V * 2) Div 4;
        V := LpPrev;
      End;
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
  NSndBuf := 0; NoiseR := 7177; LpPrev := 0;
  { tir : un "piou" qui descend (deux partiels) et un petit claquement }
  AccClear(110);
  AccTone(0, 8, 0, 0, 40, 2);
  AccTone(0, 100, 1900, 520, 90, 0);
  AccTone(0, 60, 3800, 1040, 25, 0);
  AccBake(SN_SHOT);
  { asteroide brise : grondement d'autant plus long et grave qu'il est gros }
  AccClear(600);
  AccTone(0, 30, 0, 0, 70, 2);
  AccTone(0, 600, 7, 16, 110, 5);
  AccTone(0, 360, 120, 45, 80, 0);
  AccBake(SN_BIG);
  AccClear(380);
  AccTone(0, 25, 0, 0, 65, 2);
  AccTone(0, 380, 4, 8, 105, 5);
  AccTone(0, 220, 210, 95, 70, 0);
  AccBake(SN_MED);
  AccClear(230);
  AccTone(0, 20, 0, 0, 60, 2);
  AccTone(0, 230, 2, 4, 100, 5);
  AccTone(0, 130, 340, 160, 60, 0);
  AccBake(SN_SMALL);
  { vaisseau detruit : choc, long grondement et note qui tombe }
  AccClear(1300);
  AccTone(0, 40, 0, 0, 110, 2);
  AccTone(0, 1300, 6, 22, 110, 5);
  AccTone(0, 900, 300, 50, 75, 1);
  AccTone(260, 520, 10, 18, 70, 5);
  AccBake(SN_SHIP);
  { bouclier : le vaisseau revient, protege (notes qui montent et
    scintillent) }
  AccClear(460);
  AccTone(0, 420, 440, 1320, 55, 1);
  AccTone(40, 400, 660, 1980, 30, 1);
  For K := 0 To 5 Do AccTone(60 + K * 60, 30, 2200 + K * 200, 2400 + K * 200, 25, 0);
  AccBake(SN_SHIELD);
  { vague finie : do mi sol, puis do aigu avec sol tenus }
  AccClear(780);
  AccTone(0, 110, 523, 523, 65, 1);
  AccTone(110, 110, 659, 659, 65, 1);
  AccTone(220, 110, 784, 784, 65, 1);
  AccTone(330, 440, 1047, 1047, 55, 1);
  AccTone(330, 440, 784, 784, 30, 1);
  AccBake(SN_WAVE);
  { partie finie : arpege descendant, plus lent }
  AccClear(1520);
  AccTone(0, 240, 392, 392, 65, 1);
  AccTone(260, 240, 330, 330, 65, 1);
  AccTone(520, 240, 262, 262, 65, 1);
  AccTone(780, 720, 196, 196, 70, 1);
  AccBake(SN_OVER);
  { nouvelle partie : mi si mi (quinte, octave) }
  AccClear(520);
  AccTone(0, 90, 330, 330, 60, 1);
  AccTone(100, 90, 494, 494, 60, 1);
  AccTone(200, 300, 659, 659, 60, 1);
  AccTone(200, 300, 988, 988, 22, 1);
  AccBake(SN_START);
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
  Inc(SndCount[N]);
  If (SoundOn = 0) Or ((MdmFn = 0) And (TestMode = 0)) Or (SndLen[N] = 0) Then Exit;
  If Vol > 256 Then Vol := 256;
  If Vol <= 0 Then Exit;
  { plus rien ne joue : la ligne de temps repart de maintenant }
  If (LivePend = 0) And (LiveNow >= LiveEnd) Then
  Begin
    For K := 0 To LiveEnd - 1 Do Live[K] := 0;
    LiveEnd := 0; LiveTicks := 0; LiveFresh := 1;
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
  If (LiveTicks < 2) And (LiveFresh = 0) Then Inc(NFastFlush);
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
    LiveCur := 1 - LiveCur;
  End;
End;

{ un son tout de suite : si rien ne jouait, il part aussitot (pendant un
  tic, a la fin du tic, avec les autres sons du tic) }
Procedure PlaySnd(N : LongInt);
Begin
  SndAt(N, 0, 256);
  If (InTick = 0) And (LiveFresh <> 0) Then SndFlush;
End;

{ asteroide brise de rayon R : son selon la taille, au plus MaxExpTick
  par tic }
Procedure RockSnd(R : LongInt);
Begin
  If ExpTick >= MaxExpTick Then Exit;
  Inc(ExpTick);
  If R >= 18 Then PlaySnd(SN_BIG)
  Else If R >= 13 Then PlaySnd(SN_MED)
  Else PlaySnd(SN_SMALL);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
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
{ Image en memoire (8 bits, palette en vraies couleurs) : fond fixe     }
{ (Back), image affichee (Fb), rectangles a recopier (GpiDrawBits)      }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure InitBmi;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To NPal - 1 Do SetPal(I, Pal[I]);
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

{ ellipse pleine de centre (Cx, Cy) }
Procedure Ell(Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -Ry To Ry Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) * Ry * Ry + Dy * Dy * Rx * Rx <= Rx * Rx * Ry * Ry + Rx * Ry Do Inc(W);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure FDisc(Cx, Cy, R, C : LongInt);
Begin
  If R <= 0 Then Pix(Cx, Cy, C) Else Ell(Cx, Cy, R, R, C);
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

{ trait epais (carre de cote 2T + 1 le long du trait) }
Procedure TLine(X1, Y1, X2, Y2, T, C : LongInt);
Var N, K, Dx, Dy, X, Y : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := Abs(Dx);
  If Abs(Dy) > N Then N := Abs(Dy);
  If N = 0 Then N := 1;
  For K := 0 To N Do
  Begin
    X := X1 + (Dx * K) Div N; Y := Y1 + (Dy * K) Div N;
    Rect(X - T, Y - T, X + T, Y + T, C);
  End;
End;

{ texte dans l'image (police 8 x FontH du VGA ; Sc : 1 ou 2) }
Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + (I - 1) * 16 + K * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 + 1, Y + R * 2 + 1, C);
        End;
    End;
End;

{ texte avec une ombre d'un pixel }
Procedure FbTextSh(X, Y : LongInt; S : String; C, Sh, Sc : LongInt);
Begin
  FbText(X + 1, Y + 1, S, Sh, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ --- fond fixe --- }
Procedure SaveBack;
Begin
  Move(Fb, Back, SizeOf(Fb));
End;

Procedure RestoreRect(X1, Y1, X2, Y2 : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW + X1;
    Move(Back[B], Fb[B], X2 - X1 + 1);
  End;
End;

{ --- rectangles a recopier --- }
Procedure AddDirty(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  If NDirty >= MaxDirty Then
  Begin
    NDirty := 1;
    DX1[0] := 0; DY1[0] := 0; DX2[0] := BW - 1; DY2[0] := BH - 1;
    Exit;
  End;
  DX1[NDirty] := X1; DY1[NDirty] := Y1; DX2[NDirty] := X2; DY2[NDirty] := Y2;
  Inc(NDirty);
End;

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ --- objets mobiles : effaces (fond fixe) puis redessines --- }
Procedure SprBegin;
Var K : LongInt;
Begin
  For K := 0 To NSpr - 1 Do
  Begin
    RestoreRect(SX1[K], SY1[K], SX2[K], SY2[K]);
    AddDirty(SX1[K], SY1[K], SX2[K], SY2[K]);
  End;
  NSpr := 0;
End;

Procedure SprRect(X1, Y1, X2, Y2 : LongInt);
Begin
  If NSpr >= MaxSpr Then Exit;
  SX1[NSpr] := X1; SY1[NSpr] := Y1; SX2[NSpr] := X2; SY2[NSpr] := Y2;
  Inc(NSpr);
  AddDirty(X1, Y1, X2, Y2);
End;


Function MinX(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinX := A Else MinX := B;
End;

Function MaxX(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxX := A Else MaxX := B;
End;

Procedure InitTrig;
Var A : LongInt;
Begin
  For A := 0 To 359 Do
  Begin
    CosT[A] := Round(Cos(A * Pi / 180) * 1024);
    SinT[A] := Round(Sin(A * Pi / 180) * 1024);
  End;
End;

Function Norm(A : LongInt) : LongInt;
Begin
  A := A Mod 360;
  If A < 0 Then A := A + 360;
  Norm := A;
End;

{ angle (0 vers le haut, sens horaire) du point (Dx, Dy) vu du vaisseau }
Function AngleTo(Dx, Dy : LongInt) : LongInt;
Var A : Real;
Begin
  If (Dx = 0) And (Dy = 0) Then
  Begin
    AngleTo := ShipA;
    Exit;
  End;
  A := ArcTan(Abs(Dx) / (Abs(Dy) + 0.0001)) * 180 / Pi;
  If Dy > 0 Then A := 180 - A;
  If Dx < 0 Then A := 360 - A;
  AngleTo := Norm(Round(A));
End;

{ ==================================================================== }
{ Ciel (dessine une fois)                                               }
{ ==================================================================== }

Procedure RenderSky;
Var X, Y, K, Dx, Dy, D2, L, C, S : LongInt;
Begin
  { fond et nebuleuse }
  For Y := 0 To BH - 1 Do
    For X := 0 To BW - 1 Do
    Begin
      C := C_SPACE;
      Dx := X - 340; Dy := Y - 90;
      D2 := Dx * Dx Div 2 + Dy * Dy * 2;
      If D2 < 9000 Then
      Begin
        If ((X + Y) Mod 2 = 0) Or (D2 < 4000) Then C := C_NEB1;
        If (D2 < 2500) And ((X * 3 + Y) Mod 4 = 0) Then C := C_NEB2;
      End;
      Fb[(BH - 1 - Y) * BW + X] := C;
    End;
  { etoiles }
  S := 12345;
  For K := 1 To 320 Do
  Begin
    S := (S * 1103515245 + 12345) And $7FFFFFFF;
    X := (S Shr 8) Mod BW;
    S := (S * 1103515245 + 12345) And $7FFFFFFF;
    Y := (S Shr 8) Mod BH;
    S := (S * 1103515245 + 12345) And $7FFFFFFF;
    L := (S Shr 8) Mod 10;
    If L < 6 Then Pix(X, Y, C_STAR1)
    Else If L < 9 Then Pix(X, Y, C_STAR2)
    Else
    Begin
      Pix(X, Y, C_STAR3);
      Pix(X - 1, Y, C_STAR1); Pix(X + 1, Y, C_STAR1); Pix(X, Y - 1, C_STAR1); Pix(X, Y + 1, C_STAR1);
    End;
  End;
  { planete avec anneau (eclairee d'en haut a droite) }
  For Y := -50 To 50 Do
    For X := -50 To 50 Do
    Begin
      D2 := X * X + Y * Y;
      If D2 <= 46 * 46 Then
      Begin
        L := X - Y;
        If L > 30 Then C := C_PLLIGHT Else If L < -26 Then C := C_PLSHADE Else C := C_PLANET;
        If ((Y + 50) Div 9) Mod 2 = 0 Then
          If C = C_PLANET Then C := C_PLLIGHT Else If C = C_PLSHADE Then C := C_PLANET;
        Pix(66 + X, 336 + Y, C);
      End;
    End;
  For X := -78 To 78 Do
  Begin
    Y := Round(Sqrt(Abs(1 - (X * X) / (78.0 * 78))) * 12);
    If (X * X + Y * Y > 46 * 46) Or (X < -30) Then Pix(66 + X, 336 + Y - X Div 6, C_RING);
    If X * X + Y * Y > 46 * 46 Then Pix(66 + X, 336 - Y - X Div 6, C_RING);
  End;
  SaveBack;
End;

{ ==================================================================== }
{ Dessin des objets                                                     }
{ ==================================================================== }

{ triangle plein }
Procedure FillTri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var T, Y, Xa, Xb : LongInt;
Begin
  If Y2 < Y1 Then Begin T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T; End;
  If Y3 < Y1 Then Begin T := X1; X1 := X3; X3 := T; T := Y1; Y1 := Y3; Y3 := T; End;
  If Y3 < Y2 Then Begin T := X2; X2 := X3; X3 := T; T := Y2; Y2 := Y3; Y3 := T; End;
  If Y3 = Y1 Then Exit;
  For Y := Y1 To Y3 Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1)
    Else If Y3 = Y2 Then Xb := X2
    Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    Rect(Xa, Y, Xb, Y, C);
  End;
End;

{ point du vaisseau (repere du vaisseau : X a droite, Y vers l'avant) }
Procedure ShipPt(Lx, Ly : LongInt; Var X, Y : LongInt);
Begin
  X := SCX + (Lx * CosT[ShipA] + Ly * SinT[ShipA]) Div 1024;
  Y := SCY + (Lx * SinT[ShipA] - Ly * CosT[ShipA]) Div 1024;
End;

Procedure DrawShip;
Var Nx, Ny, Lx, Ly, Rx, Ry, Bx, By, Fx, Fy, Ax, Ay, Cx, Cy, K : LongInt;
Begin
  If (State = S_HIT) Or (State = S_OVER) Then Exit;
  ShipPt(0, 22, Nx, Ny); ShipPt(-14, -12, Lx, Ly); ShipPt(14, -12, Rx, Ry); ShipPt(0, -5, Bx, By);
  { flamme du reacteur }
  ShipPt(-5, -7, Ax, Ay); ShipPt(5, -7, Cx, Cy);
  ShipPt(0, -14 - (Tick Mod 3) * 3, Fx, Fy);
  FillTri(Ax, Ay, Cx, Cy, Fx, Fy, C_FLAME2);
  ShipPt(0, -10 - (Tick Mod 2) * 2, Fx, Fy);
  FillTri(Ax, Ay, Cx, Cy, Fx, Fy, C_FLAME1);
  { coque : moitie gauche claire, moitie droite ombree }
  FillTri(Nx, Ny, Lx, Ly, Bx, By, C_HULL);
  FillTri(Nx, Ny, Rx, Ry, Bx, By, C_HULLD);
  DLine(Nx, Ny, Bx, By, C_ACCENT);
  ShipPt(-12, -10, Ax, Ay); ShipPt(-6, -3, Cx, Cy); DLine(Ax, Ay, Cx, Cy, C_ACCENT);
  ShipPt(12, -10, Ax, Ay); ShipPt(6, -3, Cx, Cy); DLine(Ax, Ay, Cx, Cy, C_ACCENT);
  ShipPt(0, 9, Cx, Cy);
  FDisc(Cx, Cy, 2, C_COCKPIT);
  { bouclier (invulnerable apres un choc) }
  If (Invul > 0) And (Tick Mod 4 < 2) Then
    For K := 0 To 23 Do Pix(SCX + 26 * CosT[K * 15] Div 1024, SCY + 26 * SinT[K * 15] Div 1024, C_SHIELD);
  SprRect(SCX - 28, SCY - 28, SCX + 28, SCY + 28);
End;

Procedure DrawRock(K : LongInt);
Var X, Y, R, Dy, L, Wr, Dx, C, J : LongInt;
Begin
  X := RX[K] Div 16; Y := RY[K] Div 16; R := RR[K];
  For Dy := -R To R Do
  Begin
    L := RowL[K, Dy + R]; Wr := RowR[K, Dy + R];
    For Dx := -L To Wr Do
    Begin
      { eclairage d'en haut a gauche }
      J := Dx + Dy;
      If J < -R Div 2 Then C := C_ROCKL Else If J > R Div 2 Then C := C_ROCKD Else C := C_ROCKM;
      Pix(X + Dx, Y + Dy, C);
    End;
  End;
  For J := 0 To 2 Do
    If CrR[K, J] > 0 Then
    Begin
      FDisc(X + CrX[K, J], Y + CrY[K, J], CrR[K, J], C_CRATER);
      Pix(X + CrX[K, J] + CrR[K, J], Y + CrY[K, J] + CrR[K, J] Div 2, C_ROCKL);
    End;
  SprRect(X - R - 2, Y - R - 1, X + R + 2, Y + R + 1);
End;

Procedure DrawShot(K : LongInt);
Var X, Y, Bx, By : LongInt;
Begin
  X := TX[K] Div 16; Y := TY[K] Div 16;
  Bx := (TX[K] - TVX[K] * 2) Div 16; By := (TY[K] - TVY[K] * 2) Div 16;
  DLine(Bx, By, X, Y, C_GLOW);
  Rect(X - 1, Y - 1, X + 1, Y + 1, C_SHOT);
  SprRect(MinX(X, Bx) - 2, MinX(Y, By) - 2, MaxX(X, Bx) + 2, MaxX(Y, By) + 2);
End;

Procedure BannerDraw;
Var W, X, Y : LongInt;
Begin
  If Banner = '' Then Exit;
  W := Length(Banner) * 16;
  If Length(Banner2) * 8 > W Then W := Length(Banner2) * 8;
  W := W + 28;
  X := (BW - W) Div 2; Y := 120;
  Rect(X, Y, X + W - 1, Y + 58, C_BANNER);
  Rect(X, Y, X + W - 1, Y, C_SHIELD); Rect(X, Y + 58, X + W - 1, Y + 58, C_SHIELD);
  Rect(X, Y, X, Y + 58, C_SHIELD); Rect(X + W - 1, Y, X + W - 1, Y + 58, C_SHIELD);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 6, Banner, BannerC, C_SPACE, 2);
  FbText(X + (W - Length(Banner2) * 8) Div 2, Y + 38, Banner2, C_WHITE, 1);
  SprRect(X, Y, X + W - 1, Y + 58);
End;

Procedure DrawSprites;
Var K : LongInt;
Begin
  SprBegin;
  For K := 0 To MaxRock - 1 Do If RAlive[K] <> 0 Then DrawRock(K);
  For K := 0 To MaxPart - 1 Do
    If PLife[K] > 0 Then
    Begin
      Rect(PX[K] Div 16, PY[K] Div 16, PX[K] Div 16 + 1, PY[K] Div 16 + 1, PCol[K]);
      SprRect(PX[K] Div 16, PY[K] Div 16, PX[K] Div 16 + 1, PY[K] Div 16 + 1);
    End;
  For K := 0 To MaxShot - 1 Do If TLife[K] > 0 Then DrawShot(K);
  DrawShip;
  BannerDraw;
End;

Procedure BlitAll(H : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NDirty - 1 Do BlitRect(H, DX1[K], DY1[K], DX2[K], DY2[K]);
  NDirty := 0;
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

{ petit vaisseau (vies) }
Procedure LifeIcon(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 9 Do FBar(X + 6 - K Div 2, Y + K, X + 6 + K Div 2, Y + K, CLR_DARKBLUE);
  FBar(X + 5, Y + 3, X + 7, Y + 5, CLR_CYAN);
End;

Procedure DrawCounters;
Var S : String; K : LongInt;
Begin
  FBar(PnX + 2, 72, PnX + PW - 3, 106, CLR_WHITE);
  S := IStr(Score);
  BigText(PnX + PW - 8 - Length(S) * 16, 73, S, CLR_DARKBLUE, CLR_WHITE);
  FBar(PnX, 114, PnX + PW - 1, 196, CLR_PALEGRAY);
  OutTxt(PnX, 114, 'Vague : ' + IStr(Wave), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, 134, 'Vies :', CLR_BLACK, CLR_PALEGRAY);
  For K := 0 To Lives - 1 Do LifeIcon(PnX + 52 + K * 16, 137);
  OutTxt(PnX, 154, 'D' + Chr(130) + 'truits : ' + IStr(Killed), CLR_BLACK, CLR_PALEGRAY);
  If Best > 0 Then OutTxt(PnX, 174, 'Record : ' + IStr(Best), CLR_DARKRED, CLR_PALEGRAY);
End;

{ etat de la manette sous l'aide du panneau (seulement avec GAMEPAD.DLL) }
Procedure DrawPadLine;
Begin
  If GpMod = 0 Then Exit;
  FBar(PnX, 384, PnX + PW - 1, 400, CLR_PALEGRAY);
  If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, 384, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
  Else If PadConn <> 0 Then OutTxt(PnX, 384, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te', CLR_DARKGREEN, CLR_PALEGRAY)
  Else OutTxt(PnX, 384, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
End;

Procedure DrawPanel;
Begin
  BigText(PnX + (PW - 9 * 16) Div 2, 8, 'AST' + Chr(144) + 'RO' + Chr(139) + 'DE', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, 48, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, 68, PnX + PW - 1, 110, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, 69, PnX + PW - 2, 109, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, 70, PnX + PW - 3, 108, CLR_WHITE);
  DrawCounters;
  Button(PnX, 206, PW, 28, 'Nouvelle partie');
  Button(PnX, 240, PW, 28, 'Pause');
  OutTxt(PnX, 284, Chr(27) + ' ' + Chr(26) + ' : tourner', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 300, 'Espace : tirer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 316, 'Souris : viser', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 332, 'Clic : tirer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 348, 'P : pause', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 364, 'D : d' + Chr(130) + 'monstration', CLR_DARKGRAY, CLR_PALEGRAY);
  DrawPadLine;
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
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  DrawSprites;
  NDirty := 0;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1(Counters : Boolean);
Begin
  If Client = 0 Then Exit;
  DrawSprites;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitAll(Hps);
  If Counters Then
  Begin
    DrawCounters;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure Show(B1, B2 : String; C : LongInt);
Begin
  Banner := B1; Banner2 := B2; BannerC := C;
End;

{ ligne d'etat pendant le jeu }
Procedure PlayMsg;
Begin
  If AutoAll <> 0 Then
  Begin
    Msg := 'D' + Chr(130) + 'monstration : un clic, une touche ou un bouton l''arr' + Chr(136) + 'te.';
    Exit;
  End;
  If PadReady Then
  Begin
    Msg := 'Manette : stick : viser, croix : tourner, A : tirer, Menu : pause.';
    Exit;
  End;
  Msg := 'Fl' + Chr(138) + 'ches : tourner, Espace : tirer (ou la souris).';
End;

Procedure ClearSky;
Var K : LongInt;
Begin
  For K := 0 To MaxRock - 1 Do RAlive[K] := 0;
  For K := 0 To MaxShot - 1 Do TLife[K] := 0;
End;

Procedure NewGame;
Var K : LongInt;
Begin
  ClearSky;
  For K := 0 To MaxPart - 1 Do PLife[K] := 0;
  Score := 0; Lives := 3; Wave := 1; Killed := 0; SpawnWait := 20; ShipA := 0; Invul := 0;
  RotDir := 0; RotTime := 0; FireHeld := 0; FireCool := 0; MouseAim := 0;
  State := S_PLAY; Banner := '';
  For K := 0 To MaxRock - 1 Do DemoCov[K] := 0;
  DemoTgt := -1; DemoErr := 0; DemoReact := 0; DemoUntil := 0;
  If AutoAll <> 0 Then
    Show('Vague 1', 'D' + Chr(130) + 'monstration : l''ordinateur joue', C_YELLOW)
  Else Show('Vague 1', 'D' + Chr(130) + 'truisez les ast' + Chr(130) + 'ro' + Chr(139) + 'des !', C_YELLOW);
  Wait := 40;
  PlaySnd(SN_START);
  PlayMsg;
  Redraw;
End;

Procedure NewRock;
Var K, E, X, Y, Tx, Ty, Sp, D, R, J, Dy, W : LongInt; Dd : Real;
Begin
  K := 0;
  While (K < MaxRock) And (RAlive[K] <> 0) Do Inc(K);
  If K >= MaxRock Then Exit;
  { taille du prototype : 10, 15 ou 20 }
  R := 10 + Rnd(3) * 5 + Rnd(3);
  E := Rnd(4);
  Case E Of
    0 : Begin X := Rnd(BW); Y := -R; End;
    1 : Begin X := Rnd(BW); Y := BH + R; End;
    2 : Begin X := -R; Y := Rnd(BH); End;
  Else
    Begin X := BW + R; Y := Rnd(BH); End;
  End;
  { vers le centre, a peu pres }
  Tx := SCX - 140 + Rnd(281); Ty := SCY - 110 + Rnd(221);
  Sp := 10 + Wave * 2 + Rnd(8);
  Dd := Sqrt(Sqr(Tx - X * 1.0) + Sqr(Ty - Y * 1.0));
  If Dd < 1 Then Dd := 1;
  RX[K] := X * 16; RY[K] := Y * 16;
  RVX[K] := Round((Tx - X) * Sp / Dd); RVY[K] := Round((Ty - Y) * Sp / Dd);
  RR[K] := R;
  { contour irregulier : largeur de chaque rangee, a gauche et a droite }
  For Dy := -R To R Do
  Begin
    W := Round(Sqrt(R * R - Dy * Dy + 0.0));
    D := Rnd(3);
    J := W - D;
    If J < 0 Then J := 0;
    RowL[K, Dy + R] := J;
    D := Rnd(3);
    J := W - D;
    If J < 0 Then J := 0;
    RowR[K, Dy + R] := J;
  End;
  { lissage du contour (pas de dents) }
  For Dy := 1 To 2 * R - 1 Do
  Begin
    RowL[K, Dy] := (RowL[K, Dy - 1] + 2 * RowL[K, Dy] + RowL[K, Dy + 1]) Div 4;
    RowR[K, Dy] := (RowR[K, Dy - 1] + 2 * RowR[K, Dy] + RowR[K, Dy + 1]) Div 4;
  End;
  For J := 0 To 2 Do
  Begin
    CrR[K, J] := 1 + Rnd(R Div 5 + 1);
    CrX[K, J] := Rnd(R) - R Div 2; CrY[K, J] := Rnd(R) - R Div 2;
  End;
  RAlive[K] := 1; DemoCov[K] := 0;
End;

Procedure Burst(X, Y, N : LongInt);
Var K, A, Sp, M : LongInt;
Begin
  M := 0;
  For K := 0 To MaxPart - 1 Do
    If (PLife[K] <= 0) And (M < N) Then
    Begin
      A := Rnd(360); Sp := 8 + Rnd(28);
      PX[K] := X * 16; PY[K] := Y * 16;
      PVX[K] := Sp * CosT[A] Div 1024; PVY[K] := Sp * SinT[A] Div 1024;
      PLife[K] := 10 + Rnd(14);
      Case Rnd(4) Of
        0 : PCol[K] := C_EXP1;
        1 : PCol[K] := C_EXP2;
        2 : PCol[K] := C_EXP3;
      Else
        PCol[K] := C_EXP4;
      End;
      Inc(M);
    End;
End;

Procedure Fire;
Var K, Nx, Ny : LongInt;
Begin
  If (State <> S_PLAY) Or (FireCool > 0) Then Exit;
  K := 0;
  While (K < MaxShot) And (TLife[K] > 0) Do Inc(K);
  If K >= MaxShot Then Exit;
  ShipPt(0, 24, Nx, Ny);
  TX[K] := Nx * 16; TY[K] := Ny * 16;
  TVX[K] := 9 * SinT[ShipA] * 16 Div 1024; TVY[K] := -9 * CosT[ShipA] * 16 Div 1024;
  TLife[K] := 60;
  FireCool := 5;
  Inc(NShots);
  { au plus un son de tir par tic }
  If ShotTick = 0 Then PlaySnd(SN_SHOT);
  Inc(ShotTick);
End;

Procedure GameOver;
Begin
  State := S_OVER;
  { le son de fin suit celui du vaisseau detruit }
  SndAt(SN_OVER, 700, 256);
  Wait := 0;
  If AutoAll <> 0 Then
  Begin
    { demonstration : le record ne change pas, la partie suivante suit }
    Show('Partie termin' + Chr(130) + 'e', 'Pointage : ' + IStr(Score) + '   partie suivante dans 4 s', C_RED);
    Msg := 'D' + Chr(130) + 'monstration : partie termin' + Chr(130) + 'e (pointage ' + IStr(Score) +
           ') ; la suivante commence dans 4 s.';
    Redraw;
    Exit;
  End;
  If Score > Best Then Best := Score;
  If PadReady Then
  Begin
    Show('Partie termin' + Chr(130) + 'e', 'Pointage : ' + IStr(Score) + '   F2 ou A : nouvelle partie', C_RED);
    Msg := 'Vous avez perdu ! Pointage : ' + IStr(Score) + '. F2 ou A : nouvelle partie.';
  End
  Else
  Begin
    Show('Partie termin' + Chr(130) + 'e', 'Pointage : ' + IStr(Score) + '   F2 : nouvelle partie', C_RED);
    Msg := 'Vous avez perdu ! Pointage : ' + IStr(Score) + '. F2 : nouvelle partie.';
  End;
  Wait := 0;
  Redraw;
End;

Procedure ShipHit;
Begin
  Burst(SCX, SCY, 40);
  PlaySnd(SN_SHIP);
  PadRumble(230, 170, 12, 1);
  Dec(Lives);
  ClearSky;
  If Lives <= 0 Then
  Begin
    Lives := 0;
    GameOver;
    Exit;
  End;
  State := S_HIT; Wait := 0;
  Show('Touch' + Chr(130) + ' !', 'Vous avez ' + Chr(130) + 't' + Chr(130) + ' touch' + Chr(130) + ' ; il reste ' +
       IStr(Lives) + ' vie(s)', C_RED);
  Msg := 'Vous avez ' + Chr(130) + 't' + Chr(130) + ' touch' + Chr(130) + ' !';
  If AutoAll <> 0 Then Msg := 'D' + Chr(130) + 'monstration : le vaisseau a ' + Chr(130) + 't' + Chr(130) +
                              ' touch' + Chr(130) + ' !';
End;

{ demonstration (demande 202) : l'ordinateur pilote le vaisseau. Cible :
  l'asteroide le plus menacant (sa trajectoire passe pres du vaisseau, et
  le plus tot), sinon le plus proche ; un asteroide deja vise par un tir
  en vol passe apres les autres. Visee anticipee (point de rencontre du
  tir et de l'asteroide), rotation de DemoRot degres par tic au plus, tir
  quand le vaisseau est aligne a la taille apparente pres. Un petit ecart
  de visee et un temps de reaction tires au hasard a chaque cible. }
Procedure DemoPilot;
Var K, Bk, Bs, Sc, Px, Py, Vx, Vy, Pv, Vv, Tc, Dx, Dy, Dm, T, J, Qx, Qy, A, Df, Tol, N0, Sx, Sy : LongInt;
    D : Real;
Begin
  Bk := -1; Bs := MaxLongInt;
  For K := 0 To MaxRock - 1 Do
    If RAlive[K] <> 0 Then
    Begin
      { position (1/16 de point) et vitesse par rapport au vaisseau }
      Px := RX[K] - SCX * 16; Py := RY[K] - SCY * 16;
      Vx := RVX[K]; Vy := RVY[K];
      Pv := Px * Vx + Py * Vy; Vv := Vx * Vx + Vy * Vy;
      If (Vv > 0) And (Pv < 0) Then Tc := -Pv Div Vv Else Tc := 0;
      Dx := (Px + Vx * Tc) Div 16; Dy := (Py + Vy * Tc) Div 16;
      Dm := Dx * Dx + Dy * Dy;
      If (Pv < 0) And (Dm <= Sqr(RR[K] + 26)) Then Sc := Tc
      Else Sc := 100000 + Sqr(Px Div 16) + Sqr(Py Div 16);
      If DemoCov[K] > Tick Then Sc := Sc + 1000000;
      If Sc < Bs Then
      Begin
        Bs := Sc; Bk := K;
      End;
    End;
  If Bk < 0 Then Exit;
  If Bk <> DemoTgt Then
  Begin
    DemoTgt := Bk; DemoErr := Rnd(7) - 3; DemoReact := 2 + Rnd(5);
  End;
  { point de rencontre : le tir part du nez (24 points) a 9 points par tic }
  Px := RX[Bk] - SCX * 16; Py := RY[Bk] - SCY * 16;
  T := 0;
  For J := 1 To 3 Do
  Begin
    Qx := Px + RVX[Bk] * T; Qy := Py + RVY[Bk] * T;
    D := Sqrt(Sqr(Qx / 16.0) + Sqr(Qy / 16.0));
    T := Round((D - 24) / 9);
    If T < 0 Then T := 0;
    If T > 90 Then T := 90;
  End;
  Qx := Px + RVX[Bk] * T; Qy := Py + RVY[Bk] * T;
  A := Norm(AngleTo(Qx Div 16, Qy Div 16) + DemoErr);
  Df := Norm(A - ShipA + 180) - 180;
  If Df > DemoRot Then ShipA := Norm(ShipA + DemoRot)
  Else If Df < -DemoRot Then ShipA := Norm(ShipA - DemoRot)
  Else ShipA := A;
  Df := Norm(A - ShipA + 180) - 180;
  If DemoReact > 0 Then
  Begin
    Dec(DemoReact);
    Exit;
  End;
  D := Sqrt(Sqr(Qx / 16.0) + Sqr(Qy / 16.0));
  Tol := Round(ArcTan((RR[Bk] - 1) / (D + 1.0)) * 180 / Pi);
  If Tol < 1 Then Tol := 1;
  Sx := SCX + Qx Div 16; Sy := SCY + Qy Div 16;
  If (Abs(Df) <= Tol) And (T <= 55) And (Sx >= 0) And (Sx < BW) And (Sy >= 0) And (Sy < BH) And
     (FireCool = 0) Then
  Begin
    N0 := NShots;
    Fire;
    If NShots <> N0 Then
    Begin
      DemoCov[Bk] := Tick + T + 3;
      DemoTgt := -1;
    End;
  End;
End;

Procedure Step;
Var K, J, X, Y, Df, Maxc, N : LongInt;
Begin
  Inc(Tick);
  If FireCool > 0 Then Dec(FireCool);
  If Invul > 0 Then Dec(Invul);
  { rotation : touches tenues ou souris }
  If RotTime > 0 Then
  Begin
    Dec(RotTime);
    ShipA := Norm(ShipA + RotDir * 6);
  End;
  If (MouseAim <> 0) And (RotTime = 0) Then
  Begin
    Df := Norm(AimA - ShipA + 180) - 180;
    If Df > 8 Then ShipA := Norm(ShipA + 8) Else If Df < -8 Then ShipA := Norm(ShipA - 8) Else ShipA := AimA;
  End;
  If (AutoAll <> 0) And (State = S_PLAY) Then DemoPilot;
  If FireHeld > 0 Then
  Begin
    Dec(FireHeld);
    Fire;
  End;
  { eclats }
  For K := 0 To MaxPart - 1 Do
    If PLife[K] > 0 Then
    Begin
      Dec(PLife[K]);
      PX[K] := PX[K] + PVX[K]; PY[K] := PY[K] + PVY[K];
    End;
  If State <> S_PLAY Then Exit;
  { nouveaux asteroides (plus nombreux a chaque vague) }
  Dec(SpawnWait);
  N := 0;
  For K := 0 To MaxRock - 1 Do N := N + RAlive[K];
  Maxc := 3 + Wave;
  If Maxc > MaxRock Then Maxc := MaxRock;
  If (SpawnWait <= 0) And (N < Maxc) Then
  Begin
    NewRock;
    SpawnWait := 26 - Wave * 2;
    If SpawnWait < 6 Then SpawnWait := 6;
  End;
  { asteroides : avancent ; sortis du ciel, ils disparaissent (prototype) }
  For K := 0 To MaxRock - 1 Do
    If RAlive[K] <> 0 Then
    Begin
      RX[K] := RX[K] + RVX[K]; RY[K] := RY[K] + RVY[K];
      X := RX[K] Div 16; Y := RY[K] Div 16;
      If (X < -40) Or (Y < -40) Or (X > BW + 40) Or (Y > BH + 40) Then RAlive[K] := 0;
      If (RAlive[K] <> 0) And (Invul = 0) And (Sqr(X - SCX) + Sqr(Y - SCY) <= Sqr(RR[K] + 12)) Then
      Begin
        ShipHit;
        Exit;
      End;
    End;
  { tirs : touchent un asteroide (10 points, comme le prototype) }
  For J := 0 To MaxShot - 1 Do
    If TLife[J] > 0 Then
    Begin
      Dec(TLife[J]);
      TX[J] := TX[J] + TVX[J]; TY[J] := TY[J] + TVY[J];
      X := TX[J] Div 16; Y := TY[J] Div 16;
      If (X < 0) Or (Y < 0) Or (X >= BW) Or (Y >= BH) Then TLife[J] := 0;
      For K := 0 To MaxRock - 1 Do
        If (TLife[J] > 0) And (RAlive[K] <> 0) Then
          If Sqr(X - RX[K] Div 16) + Sqr(Y - RY[K] Div 16) <= Sqr(RR[K] + 2) Then
          Begin
            RAlive[K] := 0; TLife[J] := 0;
            Burst(RX[K] Div 16, RY[K] Div 16, 8 + RR[K] Div 2);
            RockSnd(RR[K]);
            Inc(NHits);
            If RR[K] >= 18 Then PadRumble(0, 110, 3, 0) Else PadRumble(0, 60, 2, 0);
            Score := Score + 10;
            Inc(Killed);
            If Killed Mod 15 = 0 Then
            Begin
              Inc(Wave);
              SndAt(SN_WAVE, 150, 256);
              PadRumble(90, 90, 4, 0);
              Show('Vague ' + IStr(Wave), 'Les ast' + Chr(130) + 'ro' + Chr(139) + 'des acc' + Chr(130) +
                   'l' + Chr(138) + 'rent !', C_YELLOW);
              Wait := 50;
            End;
          End;
    End;
End;

Procedure TimerTick;
Var C : Boolean;
Begin
  If (State = S_PAUSE) Or (State = S_TITLE) Then Exit;
  C := False;
  Step;
  Case State Of
    S_PLAY :
      If Wait > 0 Then
      Begin
        Dec(Wait);
        If Wait = 0 Then Banner := '';
      End;
    S_HIT :
      Begin
        Inc(Wait);
        If Wait > 45 Then
        Begin
          State := S_PLAY; Banner := ''; Wait := 0; Invul := 60; SpawnWait := 30;
          PlaySnd(SN_SHIELD);
          PlayMsg;
          C := True;
        End;
      End;
    S_OVER :
      If AutoAll <> 0 Then
      Begin
        { demonstration : la partie suivante 4 s plus tard }
        Inc(Wait);
        If Wait > DemoWaitGame Then NewGame;
      End;
  End;
  If Tick Mod 5 = 0 Then C := True;
  Frame1(C);
End;

Procedure TogglePause;
Begin
  If State = S_PLAY Then
  Begin
    State := S_PAUSE;
    If PadReady Then Show('Pause', 'P, Espace, Menu ou A : reprendre', C_GREEN)
    Else Show('Pause', 'P ou Espace : reprendre', C_GREEN);
    Msg := 'Pause.';
    Frame1(True);
  End
  Else If State = S_PAUSE Then
  Begin
    State := S_PLAY; Banner := '';
    PlayMsg;
    Frame1(True);
  End;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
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
  If Length(S) > 32 Then S := Copy(S, 1, 32);
  If S <> '' Then PadName := ' (' + S + ')';
End;

{ partie commencee (une nouvelle partie demande alors confirmation) }
Function GameRunning : Boolean;
Begin
  GameRunning := Not ((State = S_OVER) Or (State = S_TITLE) Or
                      ((Score = 0) And (Killed = 0) And (Lives = 3)));
End;

{ Affichage (View/Back) pendant une partie : pause et question dans le jeu,
  pour y repondre avec la manette (A ou Affichage : oui ; B ou Menu : non) }
Procedure PadAskNew;
Begin
  If State = S_PLAY Then TogglePause;
  If State <> S_PAUSE Then
  Begin
    { vaisseau touche : la question attend la reprise du jeu }
    PadAskPend := 1;
    Exit;
  End;
  PadAskPend := 0; PadAsk := 1;
  Show('Nouvelle partie ?', 'A ou Affichage : oui    B ou Menu : non', C_YELLOW);
  Msg := 'Abandonner la partie en cours ? A : oui ; B ou Menu : non.';
  Frame1(True);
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
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 2 Do SetMark(CM_SENS1 + K, PadSens = K);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then
    Dummy := WinSetWindowText(Frame, Z('Ast' + Chr(130) + 'ro' + Chr(139) + 'de - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Ast' + Chr(130) + 'ro' + Chr(139) + 'de'));
End;

{ ==================================================================== }
{ Demonstration (demande 202)                                           }
{ ==================================================================== }

{ Partie -> Demonstration, D, Y de la manette, /AUTO : l'ordinateur
  pilote le vaisseau }
Procedure StartDemo;
Begin
  If AutoAll <> 0 Then Exit;
  AutoAll := 1;
  MouseAim := 0; FireHeld := 0; RotTime := 0; PadAsk := 0; PadAskPend := 0; PadPend := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  une nouvelle partie attend le joueur }
Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

Var
  TestUnplug : LongInt;  { essais : manette debranchee }
  PadIdle : LongInt;     { croix au centre et sticks dans la zone morte (tic precedent) }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY, stick
  droit RX2, RY2, gachette droite RTrig) -> visee, tir et commandes ; appele
  a chaque tic par PadPoll (et par les essais /TEST avec des etats
  fabriques) }
Procedure PadApply(B, Hat, LX, LY, RX2, RY2, RTrig : LongInt);
Var Nw, X, Y, A, Df, D, Rt, Idle : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  If ((B And (GB_LEFT Or GB_RIGHT Or $1800)) = 0) And ((Hat < 0) Or (Hat > 7)) And
     (Sqr(LX Div 64) + Sqr(LY Div 64) <= Sqr(GP_DZ Div 64)) And
     (Sqr(RX2 Div 64) + Sqr(RY2 Div 64) <= Sqr(GP_DZ Div 64)) Then Idle := 1 Else Idle := 0;
  { demonstration : un bouton, la croix ou un stick qui sort de sa zone
    morte l'arrete (sans tirer ni tourner) }
  If AutoAll <> 0 Then
  Begin
    If (Nw <> 0) Or ((Idle = 0) And (PadIdle <> 0)) Then StopDemo;
    PadIdle := Idle;
    Exit;
  End;
  PadIdle := Idle;
  { question "Nouvelle partie ?" }
  If (PadAsk <> 0) And (State <> S_PAUSE) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0;
      NewGame;
    End
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then
    Begin
      PadAsk := 0;
      TogglePause;
    End;
    Exit;
  End;
  If State = S_OVER Then PadAskPend := 0;
  If (PadAskPend <> 0) And (State = S_PLAY) Then
  Begin
    PadAskNew;
    Exit;
  End;
  { visee : croix gauche/droite ou LB/RB (tourner, comme les fleches),
    sinon stick gauche (ou droit) : le vaisseau tourne vers la direction
    du stick, de Rt degres par tic au plus }
  If State = S_PLAY Then
  Begin
    Case PadSens Of
      0 : Rt := 5;
      2 : Rt := 12;
    Else
      Rt := 8;
    End;
    D := 0;
    If ((B And (GB_LEFT Or GB_LB)) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then D := -1;
    If ((B And (GB_RIGHT Or GB_RB)) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then D := 1;
    X := LX; Y := LY;
    If Sqr(X Div 64) + Sqr(Y Div 64) <= Sqr(GP_DZ Div 64) Then
    Begin
      X := RX2; Y := RY2;
    End;
    If D <> 0 Then
    Begin
      MouseAim := 0; RotTime := 0;
      ShipA := Norm(ShipA + D * (Rt * 3 Div 4));
    End
    Else If Sqr(X Div 64) + Sqr(Y Div 64) > Sqr(GP_DZ Div 64) Then
    Begin
      { LY : haut > 0 ; l'ecran : Y vers le bas }
      MouseAim := 0; RotTime := 0;
      A := AngleTo(X Div 16, -(Y Div 16));
      Df := Norm(A - ShipA + 180) - 180;
      If Df > Rt Then ShipA := Norm(ShipA + Rt) Else If Df < -Rt Then ShipA := Norm(ShipA - Rt) Else ShipA := A;
    End;
    { tir : A ou gachette droite tenus (cadence du tir continu) }
    If ((B And GB_A) <> 0) Or (RTrig > 100) Then Fire;
  End;
  { boutons (a l'appui) : A comme Espace, Menu comme P, Affichage :
    nouvelle partie, Y : demonstration }
  If (Nw And GB_A) <> 0 Then
  Begin
    If State = S_PAUSE Then TogglePause
    Else If State = S_OVER Then NewGame;
  End
  Else If (Nw And GB_MENU) <> 0 Then TogglePause
  Else If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then PadAskNew Else NewGame;
  End
  Else If (Nw And GB_Y) <> 0 Then StartDemo;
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
  If TestMode <> 0 Then
  Begin
    { essais : l'etat de la manette vient de PadApply ; TestUnplug simule
      une manette debranchee }
    If TestUnplug = 0 Then Exit;
    R := -1;
  End
  Else R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadIdle := 0;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
      If State = S_PAUSE Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAsk := 0; PadAskPend := 0;
      If (State <> S_OVER) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    Redraw;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant la partie : pause avec un message (vaisseau
      touche : des la reprise du jeu) }
    If State = S_OVER Then PadPend := 0;
    If (PadPend <> 0) And ((State = S_PLAY) Or (State = S_PAUSE)) Then
    Begin
      PadPend := 0;
      If State <> S_PAUSE Then TogglePause;
      Show('Manette d' + Chr(130) + 'branch' + Chr(130) + 'e', 'Rebranchez-la, puis Menu, A ou P', C_RED);
      Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : partie en pause (Menu, A ou P : reprendre).';
      Frame1(True);
    End;
    Exit;
  End;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3], GpSt[4], GpSt[5], GpSt[7]);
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
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0; PadPrev := 0;
End;

{ ==================================================================== }
{ Reglages (demande 202) : ASTEROID.INI, a cote d'ASTEROID.EXE          }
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
  IniPath := S + 'ASTEROID.INI';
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

{ contenu du fichier (IniBuf, IniLen) }
Procedure IniBuild;
Begin
  IniLen := 0;
  IniPut('[Asteroide]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('Sensibilite=' + IStr(PadSens));
  IniPut('NumManette=' + IStr(PadIdx + 1));
End;

Procedure SaveIni;
Var H, Act : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  IniBuild;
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
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'SENSIBILITE' Then
  Begin
    If (V >= 0) And (V <= 2) Then PadSens := V;
  End
  Else If Key = 'NUMMANETTE' Then
  Begin
    If V < 1 Then V := 1;
    If V > 4 Then V := 4;
    PadIdx := V - 1;
  End;
End;

{ lignes de IniBuf (IniLen octets) }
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
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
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

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (tourner), Espace ou fl' + Chr(138) + 'che haut ' +
       '(tirer ; maintenue : tir continu), P ou Pause (pause), F2 ou N (nouvelle partie), D (d' + Chr(130) +
       'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Souris : le vaisseau vise le pointeur ; clic : tirer. Boutons du panneau : Nouvelle partie, Pause.' +
       Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : stick gauche (ou droit) : viser (zone morte au ' +
       'centre, vitesse selon la sensibilit' + Chr(130) + ') ; croix gauche et droite, LB et RB : tourner ; ');
  LAdd('A ou g' + Chr(131) + 'chette droite : tirer (maintenu : tir continu), reprendre ou rejouer ; Menu ' +
       '(Start) : pause ; Affichage : nouvelle partie (confirm' + Chr(130) + 'e par A, B : non) ; Y : ' +
       'd' + Chr(130) + 'monstration.' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur pilote le vaisseau ; une autre partie suit ' +
       'la fin. Un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Ast' + Chr(130) + 'ro' + Chr(139) + 'de - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons et
    Quitter) ; Nouvelle partie et Pause n'ont alors rien d'autre a faire }
  If (AutoAll <> 0) And (Id < 200) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If (Id = CM_NEW) Or (Id = CM_PAUSE) Then Exit;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_KEYS : ShowKeys;
    CM_PAUSE : TogglePause;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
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
    CM_SENS1, CM_SENS2, CM_SENS3 :
      Begin
        PadSens := Id - CM_SENS1;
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
    CM_RULES :
      Begin
        If State = S_PLAY Then TogglePause;
        LClr;
        LAdd('Votre vaisseau est au centre du ciel ; il tourne sur lui-m' + Chr(136) + 'me. Les ast' + Chr(130) +
             'ro' + Chr(139) + 'des arrivent des bords en ligne droite : d' + Chr(130) + 'truisez-les avant ' +
             'qu''ils ne vous touchent. Chaque ast' + Chr(130) + 'ro' + Chr(139) + 'de d' + Chr(130) +
             'truit vaut 10 points.' + Chr(10) + Chr(10));
        LAdd('Un ast' + Chr(130) + 'ro' + Chr(139) + 'de qui touche le vaisseau co' + Chr(150) + 'te une vie et ' +
             'vide le ciel ; trois vies. Tous les 15 ast' + Chr(130) + 'ro' + Chr(139) + 'des d' + Chr(130) +
             'truits, une nouvelle vague : ils sont plus nombreux et plus rapides.' + Chr(10) + Chr(10));
        LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (tourner), Espace (tirer ; maintenue : tir ' +
             'continu), P (pause), F2 (nouvelle partie). Souris : le vaisseau vise le pointeur, clic : tirer.');
        LAdd(Chr(10) + Chr(10) + 'Manette de jeu (menu Manette, avec GAMEPAD.DLL) : stick gauche (ou droit) : ' +
             'le vaisseau vise la direction du stick ; croix : tourner ; A ou g' + Chr(131) + 'chette droite : ' +
             'tirer (maintenu : tir continu), reprendre ou rejouer ; Menu (Start) : pause ; ');
        LAdd('Affichage (View/Back) : nouvelle partie, confirm' + Chr(130) + 'e par A (B : non) si une partie ' +
             'est en cours. Vibrations quand le vaisseau est touch' + Chr(130) + ' et, l' + Chr(130) + 'g' +
             Chr(138) + 'res, pour chaque ast' + Chr(130) + 'ro' + Chr(139) + 'de d' + Chr(130) + 'truit. ');
        LAdd('Une manette d' + Chr(130) + 'branch' + Chr(130) + 'e met la partie en pause. Y : d' + Chr(130) +
             'monstration.' + Chr(10) + Chr(10));
        LAdd('D' + Chr(130) + 'monstration (D, menu Partie) : l''ordinateur pilote le vaisseau. Sons : tir, ' +
             'ast' + Chr(130) + 'ro' + Chr(139) + 'des bris' + Chr(130) + 's (selon leur taille), vaisseau ' +
             'd' + Chr(130) + 'truit, bouclier, vague, partie (menu Partie, Sons). D' + Chr(130) +
             'tails : Aide, Commandes.');
        Dummy := LMsgBox('Ast' + Chr(130) + 'ro' + Chr(139) + 'de - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT : Dummy := Ask('Ast' + Chr(130) + 'ro' + Chr(139) + 'de pour OS/2-0 (Presentation Manager), port' +
                            Chr(130) + ' du prototype ASTEROID.PAS de 7iles ; sons, manette de jeu et ' +
                            'd' + Chr(130) + 'monstration.' + Chr(10) + 'Programme ' + Chr(130) +
                            'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos d''Ast' + Chr(130) + 'ro' + Chr(139) + 'de', MB_OK Or MB_INFORMATION);
  End;
End;

{ tic de la minuterie (40 ms) : sons, manette, jeu (rien pendant une
  boite de message, sauf la fin des sons) }
Procedure OnTimer;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  ShotTick := 0; ExpTick := 0; InTick := 1;
  If InDlg = 0 Then
  Begin
    PadPoll;
    TimerTick;
  End;
  InTick := 0;
  { sons : au plus un depart de MDM tous les deux tics, tout de suite si
    rien ne jouait }
  If (LivePend <> 0) And ((LiveTicks >= 2) Or (LiveFresh <> 0)) Then SndFlush;
End;

Procedure StartRot(D : LongInt);
Begin
  If State <> S_PLAY Then Exit;
  MouseAim := 0;
  If (RotTime = 0) Or (RotDir <> D) Then ShipA := Norm(ShipA + D * 12);
  RotDir := D; RotTime := 14;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    { touche relachee : fin de la rotation ou du tir continu }
    If (Fl And KC_VIRTUALKEY) <> 0 Then
    Begin
      If (Vk = VK_LEFT) Or (Vk = VK_RIGHT) Then RotTime := 0;
      If (Vk = VK_SPACE) Or (Vk = VK_UP) Then FireHeld := 0;
    End;
    KeyChar := False;
    Exit;
  End;
  { une touche arrete la demonstration (Alt reste aux menus) }
  If AutoAll <> 0 Then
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
    If Vk = VK_LEFT Then Begin StartRot(-1); Exit; End;
    If Vk = VK_RIGHT Then Begin StartRot(1); Exit; End;
    If (Vk = VK_SPACE) Or (Vk = VK_UP) Then
    Begin
      If State = S_PLAY Then
      Begin
        Fire;
        FireHeld := 14;
      End
      Else If State = S_PAUSE Then TogglePause
      Else If State = S_OVER Then NewGame;
      Exit;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'P' : TogglePause;
      'N' : NewGame;
      'D' : StartDemo;
      ' ' : If State = S_PLAY Then Begin Fire; FireHeld := 14; End Else If State = S_PAUSE Then TogglePause;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  { un clic arrete la demonstration (sans tirer) }
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 206) And (Y < 234) Then NewGame
    Else If (Y >= 240) And (Y < 268) Then TogglePause;
    Exit;
  End;
  If (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) Then
  Begin
    If State = S_PLAY Then
    Begin
      MouseAim := 1;
      AimA := AngleTo(X - OX - SCX, Y - OY - SCY);
      ShipA := AimA;
      Fire;
    End
    Else If State = S_PAUSE Then TogglePause
    Else If State = S_OVER Then NewGame;
  End;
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
    WM_TIMER :
      If Lo16(Mp1) = 1 Then OnTimer;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If (X >= OX) And (X < OX + BW) And (Y >= OY) And (Y < OY + BH) And (State = S_PLAY) And (AutoAll = 0) Then
        Begin
          MouseAim := 1;
          AimA := AngleTo(X - OX - SCX, Y - OY - SCY);
        End;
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
{ Essais (/TEST, demande 202) : sans fenetre, resultat sur COM1         }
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

{ passages par zero par seconde du son N (plus c'est grave, moins il y en a) }
Function SndZc(N : LongInt) : LongInt;
Var K, C, P, V : LongInt;
Begin
  C := 0; P := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    V := SndBuf[SndOfs[N] + K] - 128;
    If V <> 0 Then
    Begin
      If (P <> 0) And ((V > 0) <> (P > 0)) Then Inc(C);
      P := V;
    End;
  End;
  If SndLen[N] > 0 Then SndZc := C * SndRate Div SndLen[N] Else SndZc := 0;
End;

{ energie moyenne du dernier melange entre A et B ms }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base, I1, I2 : LongInt;
Begin
  I1 := A * SndRate Div 1000; I2 := B * SndRate Div 1000;
  If I2 > LiveLen Then I2 := LiveLen;
  Base := LiveCur * LiveMax; S := 0;
  For K := I1 To I2 - 1 Do S := S + Abs(LiveOut[Base + K] - 128);
  If I2 > I1 Then MixEnergy := S Div (I2 - I1) Else MixEnergy := 0;
End;

{ melange vide (rien ne joue) }
Procedure LiveReset;
Var K : LongInt;
Begin
  For K := 0 To LiveMax - 1 Do Live[K] := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveLen := 0; LivePeak := 0; LiveFresh := 0;
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do OnTimer;
End;

{ touche : Fl (KC_*), caractere Ch, touche virtuelle Vk }
Procedure Key(Fl, Ch, Vk : LongInt);
Begin
  Dummy := Ord(KeyChar(Fl, Ch Or (Vk Shl 16)));
End;

{ bouton de manette appuye puis relache }
Procedure Press(B : LongInt);
Begin
  PadApply(B, -1, 0, 0, 0, 0, 0);
  PadApply(0, -1, 0, 0, 0, 0, 0);
End;

{ ciel vide, sans nouvel asteroide }
Procedure Empty;
Var K : LongInt;
Begin
  ClearSky;
  For K := 0 To MaxPart - 1 Do PLife[K] := 0;
  SpawnWait := 1000000; Banner := ''; Wait := 0;
End;

{ asteroide K de rayon R en (X, Y) points, vitesse (Vx, Vy) en 1/16 }
Procedure PutRock(K, X, Y, R, Vx, Vy : LongInt);
Var Dy : LongInt;
Begin
  RX[K] := X * 16; RY[K] := Y * 16; RVX[K] := Vx; RVY[K] := Vy; RR[K] := R; RAlive[K] := 1;
  DemoCov[K] := 0;
  For Dy := 0 To 2 * R Do
  Begin
    RowL[K, Dy] := R; RowR[K, Dy] := R;
  End;
End;

{ un asteroide de rayon R detruit par un tir : son attendu N }
Procedure ShootRock(R, N : LongInt);
Var C, S0 : LongInt;
Begin
  Empty;
  PutRock(0, SCX, SCY - 150, R, 0, 0);
  ShipA := 0; FireCool := 0; S0 := Score;
  C := SndCount[N];
  Key(KC_VIRTUALKEY, 0, VK_SPACE);
  Key(KC_VIRTUALKEY Or KC_KEYUP, 0, VK_SPACE);
  Ticks(20);
  If RAlive[0] <> 0 Then Bad('asteroide de rayon ' + IStr(R) + ' pas detruit');
  If Score <> S0 + 10 Then Bad('pointage ' + IStr(Score) + ' au lieu de ' + IStr(S0 + 10));
  If SndCount[N] <> C + 1 Then Bad('son de l''asteroide de rayon ' + IStr(R));
End;

Procedure RunTests;
Var K, A, E, P1, P2, T, G, A0, Mx, Gap, LastShot, Sh0, Over0, OverT, Games, Sc0, Rot, Tk0, Hi0,
    Wv, Best0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('ASTEROID /TEST : Asteroide (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; AutoAll := 0; SoundOn := 1; CW := CWant; CH := CHWant;
  InitTrig;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet, gros plus grave que petit,
    melange, nombre limite par tic }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes tir ' + IStr(SndPeak(SN_SHOT)) + ', gros ' +
         IStr(SndPeak(SN_BIG)) + ', moyen ' + IStr(SndPeak(SN_MED)) + ', petit ' + IStr(SndPeak(SN_SMALL)) +
         ', vaisseau ' + IStr(SndPeak(SN_SHIP)) + ', bouclier ' + IStr(SndPeak(SN_SHIELD)) + ', vague ' +
         IStr(SndPeak(SN_WAVE)) + ', fin ' + IStr(SndPeak(SN_OVER)) + ', debut ' + IStr(SndPeak(SN_START)));
  ComLog('  durees (ms) gros ' + IStr(SndLen[SN_BIG] * 1000 Div SndRate) + ', moyen ' +
         IStr(SndLen[SN_MED] * 1000 Div SndRate) + ', petit ' + IStr(SndLen[SN_SMALL] * 1000 Div SndRate) +
         ' ; passages par zero/s gros ' + IStr(SndZc(SN_BIG)) + ', moyen ' + IStr(SndZc(SN_MED)) + ', petit ' +
         IStr(SndZc(SN_SMALL)) + ', tir ' + IStr(SndZc(SN_SHOT)));
  If Not ((SndLen[SN_BIG] > SndLen[SN_MED]) And (SndLen[SN_MED] > SndLen[SN_SMALL])) Then
    Bad('durees des asteroides brises');
  If Not ((SndZc(SN_BIG) < SndZc(SN_MED)) And (SndZc(SN_MED) < SndZc(SN_SMALL))) Then
    Bad('le gros asteroide n''est pas le plus grave');
  LiveReset; SndAt(SN_SHOT, 0, 256); SndFlush; P1 := MixEnergy(0, 80);
  LiveReset; SndAt(SN_SHOT, 0, 256); SndAt(SN_BIG, 0, 256); SndFlush; P2 := MixEnergy(0, 80);
  If LiveLen <> SndLen[SN_BIG] Then Bad('melange tir + gros : ' + IStr(LiveLen) + ' echantillons');
  If P2 <= P1 Then Bad('melange : energie ' + IStr(P2) + ' pas plus forte que le tir seul ' + IStr(P1));
  ComLog('  melange : energie 0-80 ms tir seul ' + IStr(P1) + ', tir + gros asteroide ' + IStr(P2));
  { la fin d'un son deja parti est gardee sous le suivant }
  LiveReset; SndAt(SN_SHIP, 0, 256); SndFlush;
  LiveTicks := 5; SndAt(SN_SHOT, 0, 256); SndFlush;
  If LiveLen <> SndLen[SN_SHIP] - 5 * TickMs * SndRate Div 1000 Then
    Bad('fin du son du vaisseau perdue (' + IStr(LiveLen) + ')');
  { au plus MaxExpTick asteroides brises entendus par tic }
  LiveReset; ExpTick := 0; A := SndCount[SN_BIG] + SndCount[SN_MED] + SndCount[SN_SMALL];
  For K := 1 To 6 Do RockSnd(10 + K * 2);
  E := SndCount[SN_BIG] + SndCount[SN_MED] + SndCount[SN_SMALL] - A;
  If E <> MaxExpTick Then Bad(IStr(E) + ' asteroides entendus dans un tic');
  ExpTick := 0;
  { sans les sons : rien n'est place }
  LiveReset; SoundOn := 0; PlaySnd(SN_SHOT);
  If LivePend <> 0 Then Bad('son place sans les sons');
  SoundOn := 1;
  Verdict('sons');

  { TEST2 : regles, clavier et souris }
  Seed := 4242; NewGame; Ticks(1);
  If (State <> S_PLAY) Or (Lives <> 3) Or (Wave <> 1) Or (Score <> 0) Then Bad('nouvelle partie');
  If SndCount[SN_START] < 1 Then Bad('son de nouvelle partie');
  Empty; ShipA := 0;
  Key(KC_VIRTUALKEY, 0, VK_LEFT);
  If ShipA <> 348 Then Bad('fleche gauche : angle ' + IStr(ShipA));
  Ticks(3);
  If ShipA <> 330 Then Bad('fleche gauche tenue : angle ' + IStr(ShipA));
  Key(KC_VIRTUALKEY Or KC_KEYUP, 0, VK_LEFT); A := ShipA; Ticks(2);
  If ShipA <> A Then Bad('la rotation continue apres la fleche relachee');
  Key(KC_VIRTUALKEY, 0, VK_RIGHT); Key(KC_VIRTUALKEY Or KC_KEYUP, 0, VK_RIGHT);
  If ShipA <> Norm(A + 12) Then Bad('fleche droite');
  { tir continu : Espace tenu }
  Empty; FireCool := 0; Sh0 := NShots; A := SndCount[SN_SHOT];
  Key(KC_VIRTUALKEY, 0, VK_SPACE);
  If NShots <> Sh0 + 1 Then Bad('Espace ne tire pas');
  Ticks(12);
  If NShots < Sh0 + 3 Then Bad('tir continu : ' + IStr(NShots - Sh0) + ' tirs en 12 tics');
  Key(KC_VIRTUALKEY Or KC_KEYUP, 0, VK_SPACE); P1 := NShots; Ticks(12);
  If NShots <> P1 Then Bad('le tir continue apres Espace relache');
  If SndCount[SN_SHOT] - A <> NShots - Sh0 Then Bad('un son par tir');
  ComLog('  tir continu : ' + IStr(P1 - Sh0) + ' tirs en 12 tics');
  { asteroides brises : son selon la taille }
  ShootRock(20, SN_BIG); ShootRock(15, SN_MED); ShootRock(11, SN_SMALL);
  { souris : viser et tirer }
  Empty; FireCool := 0; Sh0 := NShots;
  Click(OX + SCX + 100, CH - 1 - (OY + SCY));
  If (ShipA <> 90) Or (NShots <> Sh0 + 1) Then Bad('clic : angle ' + IStr(ShipA) + ', tirs ' + IStr(NShots - Sh0));
  { nouvelle vague au 15e asteroide }
  A := SndCount[SN_WAVE]; Killed := 14; Wv := Wave;
  ShootRock(18, SN_BIG);
  If (Wave <> Wv + 1) Or (SndCount[SN_WAVE] <> A + 1) Then Bad('nouvelle vague');
  { pause }
  Key(KC_CHAR, Ord('p'), 0);
  If State <> S_PAUSE Then Bad('P : pas de pause');
  T := Tick; Ticks(5);
  If Tick <> T Then Bad('le jeu avance pendant la pause');
  Key(KC_CHAR, Ord('p'), 0);
  If State <> S_PLAY Then Bad('P : pas de reprise');
  { vaisseau touche, bouclier, fin de partie }
  Empty; Invul := 0; A := SndCount[SN_SHIP]; E := SndCount[SN_SHIELD];
  PutRock(0, SCX + 30, SCY, 12, -32, 0);
  Ticks(3);
  If (Lives <> 2) Or (State <> S_HIT) Or (SndCount[SN_SHIP] <> A + 1) Then Bad('vaisseau touche');
  Ticks(47);
  If (State <> S_PLAY) Or (Invul = 0) Or (SndCount[SN_SHIELD] <> E + 1) Then Bad('retour du vaisseau et bouclier');
  Lives := 1; Invul := 0; Empty; A := SndCount[SN_OVER]; Best0 := Best;
  PutRock(0, SCX, SCY + 30, 12, 0, -32);
  Ticks(3);
  If (State <> S_OVER) Or (SndCount[SN_OVER] <> A + 1) Then Bad('fin de partie');
  If Best <> Score Then Bad('record ' + IStr(Best) + ' au lieu de ' + IStr(Score));
  Key(KC_VIRTUALKEY, 0, VK_SPACE);
  If State <> S_PLAY Then Bad('Espace ne rejoue pas apres la fin');
  If NFastFlush <> 0 Then Bad(IStr(NFastFlush) + ' departs de MDM trop rapproches');
  Verdict('regles, clavier et souris');

  { TEST3 : manette (etats fabriques) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 1; PadSens := 1; PadIdx := 0; FnRumble := 0; FnPoll := 0;
  PadPrev := 0; PadIdle := 1;
  NewGame; Empty; ShipA := 0;
  PadApply(0, -1, 5000, 3000, 0, 0, 0);
  If ShipA <> 0 Then Bad('zone morte du stick : angle ' + IStr(ShipA));
  PadApply(0, -1, 30000, 0, 0, 0, 0);
  If ShipA <> 8 Then Bad('stick a droite : ' + IStr(ShipA) + ' au lieu de 8');
  For K := 1 To 12 Do PadApply(0, -1, 30000, 0, 0, 0, 0);
  If ShipA <> 90 Then Bad('stick a droite : ' + IStr(ShipA) + ' au lieu de 90');
  For K := 1 To 30 Do PadApply(0, -1, -30000, 30000, 0, 0, 0);
  If ShipA <> 315 Then Bad('stick en haut a gauche : ' + IStr(ShipA));
  For K := 1 To 30 Do PadApply(0, -1, 0, 0, 0, -30000, 0);
  If ShipA <> 180 Then Bad('stick droit vers le bas : ' + IStr(ShipA));
  PadApply(0, -1, 0, 0, 0, 0, 0);
  A := ShipA; PadApply(GB_LEFT, 6, 0, 0, 0, 0, 0);
  If ShipA <> Norm(A - 6) Then Bad('croix gauche');
  A := ShipA; PadApply(0, 2, 0, 0, 0, 0, 0);
  If ShipA <> Norm(A + 6) Then Bad('chapeau a droite');
  A := ShipA; PadApply(GB_LB, -1, 0, 0, 0, 0, 0);
  If ShipA <> Norm(A - 6) Then Bad('LB');
  A := ShipA; PadApply(GB_RB, -1, 0, 0, 0, 0, 0);
  If ShipA <> Norm(A + 6) Then Bad('RB');
  PadApply(0, -1, 0, 0, 0, 0, 0);
  PadSens := 2; ShipA := 0; PadApply(0, -1, 30000, 0, 0, 0, 0);
  If ShipA <> 12 Then Bad('sensibilite rapide : ' + IStr(ShipA));
  PadSens := 0; ShipA := 0; PadApply(0, -1, 30000, 0, 0, 0, 0);
  If ShipA <> 5 Then Bad('sensibilite lente : ' + IStr(ShipA));
  PadSens := 1; PadApply(0, -1, 0, 0, 0, 0, 0);
  { A tenu et gachette droite : tir continu }
  Empty; FireCool := 0; Sh0 := NShots;
  For K := 1 To 20 Do Begin PadApply(GB_A, -1, 0, 0, 0, 0, 0); OnTimer; End;
  PadApply(0, -1, 0, 0, 0, 0, 0);
  If NShots - Sh0 < 3 Then Bad('A tenu : ' + IStr(NShots - Sh0) + ' tirs');
  P1 := NShots - Sh0; Sh0 := NShots;
  For K := 1 To 20 Do Begin PadApply(0, -1, 0, 0, 0, 0, 200); OnTimer; End;
  PadApply(0, -1, 0, 0, 0, 0, 0);
  If NShots - Sh0 < 3 Then Bad('gachette droite : ' + IStr(NShots - Sh0) + ' tirs');
  ComLog('  manette : en 20 tics, A tenu ' + IStr(P1) + ' tirs, gachette droite ' + IStr(NShots - Sh0) + ' tirs');
  { Menu : pause et reprise ; Affichage : nouvelle partie confirmee }
  Press(GB_MENU);
  If State <> S_PAUSE Then Bad('Menu : pas de pause');
  Press(GB_MENU);
  If State <> S_PLAY Then Bad('Menu : pas de reprise');
  Score := 50; Press(GB_VIEW);
  If (PadAsk = 0) Or (State <> S_PAUSE) Then Bad('Affichage : pas de question');
  Press(GB_B);
  If (PadAsk <> 0) Or (State <> S_PLAY) Or (Score <> 50) Then Bad('B : la partie ne reprend pas');
  Press(GB_VIEW); Press(GB_A);
  If (State <> S_PLAY) Or (Score <> 0) Then Bad('Affichage puis A : pas de nouvelle partie');
  { vibrations : asteroide detruit (pas en demonstration) }
  A := NRumble; ShootRock(20, SN_BIG);
  If NRumble <= A Then Bad('pas de vibration pour un asteroide detruit');
  { Y : demonstration ; un stick ou un bouton l'arrete sans tirer }
  Press(GB_Y);
  If AutoAll <> 1 Then Bad('Y : pas de demonstration');
  Ticks(3); PadApply(0, -1, 0, 0, 0, 0, 0);
  PadApply(0, -1, 30000, 0, 0, 0, 0);
  If AutoAll <> 0 Then Bad('le stick n''arrete pas la demonstration');
  PadApply(0, -1, 0, 0, 0, 0, 0);
  Press(GB_Y); Ticks(2); Sh0 := NShots;
  PadApply(GB_A, -1, 0, 0, 0, 0, 0);
  If (AutoAll <> 0) Or (NShots <> Sh0) Then Bad('A n''arrete pas la demonstration (ou tire)');
  PadApply(0, -1, 0, 0, 0, 0, 0);
  { manette debranchee : pause }
  NewGame; Ticks(1); TestUnplug := 1; PadPoll;
  If (PadConn <> 0) Or (State <> S_PAUSE) Then Bad('manette debranchee : pas de pause');
  TestUnplug := 0; PadOk := 0; PadUse := 1; PadConn := 0; TogglePause;
  Verdict('manette');

  { TEST4 : demonstration (trois parties completes, au rythme de la
    minuterie : un tic = 40 ms) }
  Seed := 2026; Best := 0; Best0 := 0; NRumble := 0;
  PadOk := 1; PadConn := 1; PadVib := 1;
  StartDemo;
  If AutoAll <> 1 Then Bad('demonstration pas lancee');
  Games := 0; T := 0; Over0 := 0; OverT := 0; Mx := 0; Gap := 1000; LastShot := -1000;
  Sh0 := NShots; Hi0 := NHits; Sc0 := 0; Tk0 := 0; G := 0;
  While (Games < 3) And (T < 400000) Do
  Begin
    A0 := ShipA; P1 := NShots; E := State;
    OnTimer; Inc(T);
    If E = S_PLAY Then
    Begin
      Rot := Abs(Norm(ShipA - A0 + 180) - 180);
      If Rot > Mx Then Mx := Rot;
    End;
    If NShots <> P1 Then
    Begin
      If Tick - LastShot < Gap Then Gap := Tick - LastShot;
      LastShot := Tick;
    End;
    If (State = S_OVER) And (Over0 = 0) Then
    Begin
      Over0 := 1; OverT := T; Inc(Games);
      ComLog('  partie ' + IStr(Games) + ' : pointage ' + IStr(Score) + ', vague ' + IStr(Wave) + ', ' +
             IStr((T - Tk0) * TickMs Div 1000) + ' s, tirs ' + IStr(NShots - Sh0) + ', au but ' +
             IStr(NHits - Hi0));
      If Score < 150 Then Bad('partie ' + IStr(Games) + ' : pointage trop faible');
      Sc0 := Sc0 + Score;
    End;
    If (State = S_PLAY) And (Over0 <> 0) Then
    Begin
      If T - OverT <> DemoWaitGame Then Bad('partie suivante apres ' + IStr(T - OverT) + ' tics');
      Over0 := 0; Tk0 := T; Sh0 := NShots; Hi0 := NHits;
      If Score <> 0 Then Bad('la partie suivante ne repart pas de zero');
    End;
  End;
  If Games < 3 Then Bad('seulement ' + IStr(Games) + ' parties en ' + IStr(T) + ' tics');
  If Mx > DemoRot Then Bad('rotation de ' + IStr(Mx) + ' degres en un tic');
  If Gap < 5 Then Bad('deux tirs a ' + IStr(Gap) + ' tics');
  If Best <> Best0 Then Bad('la demonstration a change le record');
  If NRumble <> 0 Then Bad('vibrations en demonstration');
  If NFastFlush <> 0 Then Bad(IStr(NFastFlush) + ' departs de MDM trop rapproches');
  ComLog('  demonstration : ' + IStr(Games) + ' parties en ' + IStr(T * TickMs Div 60000) + ' min, ' +
         'pointage moyen ' + IStr(Sc0 Div 3) + ', rotation max ' + IStr(Mx) + ' degres par tic, ' + IStr(Gap) +
         ' tics au moins entre deux tirs, ' + IStr(LivePlays) + ' departs de MDM');
  { arret : touche, clic, menu ; Sons ne l'arrete pas }
  Key(KC_CHAR, Ord('x'), 0);
  If (AutoAll <> 0) Or (State <> S_PLAY) Or (Score <> 0) Then Bad('une touche n''arrete pas la demonstration');
  Key(KC_CHAR, Ord('d'), 0);
  If AutoAll <> 1 Then Bad('D ne lance pas la demonstration');
  Sh0 := NShots; Click(OX + SCX + 50, CH - 1 - (OY + SCY));
  If (AutoAll <> 0) Or (NShots <> Sh0) Then Bad('un clic n''arrete pas la demonstration (ou tire)');
  StartDemo; Command(CM_SOUND);
  If AutoAll <> 1 Then Bad('Sons a arrete la demonstration');
  Command(CM_SOUND);
  Command(CM_NEW);
  If AutoAll <> 0 Then Bad('Nouvelle partie n''arrete pas la demonstration');
  StartDemo; Command(CM_DEMO);
  If AutoAll <> 0 Then Bad('Partie, Demonstration n''arrete pas la demonstration');
  PadOk := 0; PadConn := 0;
  Verdict('demonstration');

  { TEST5 : reglages (ASTEROID.INI) }
  SoundOn := 0; PadUse := 0; PadVib := 0; PadSens := 2; PadIdx := 2;
  IniBuild;
  SoundOn := 1; PadUse := 1; PadVib := 1; PadSens := 1; PadIdx := 0;
  IniParse;
  If (SoundOn <> 0) Or (PadUse <> 0) Or (PadVib <> 0) Or (PadSens <> 2) Or (PadIdx <> 2) Then
    Bad('relecture des reglages');
  IniLen := 0; IniPut('sensibilite=7'); IniPut('NumManette=9'); IniPut('Son=1'); IniParse;
  If (PadSens <> 2) Or (PadIdx <> 3) Or (SoundOn <> 1) Then Bad('valeurs hors limites');
  A := SoundOn; Command(CM_SOUND);
  If SoundOn = A Then Bad('Partie, Sons');
  Command(CM_SOUND);
  Verdict('reglages');

  ComLog('ASTEROID /TEST : ' + IStr(TOk) + ' essais reussis sur ' + IStr(TN));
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
  Fl, H0, H1, H2, H3, H4, Dis, Sw, Sh, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; AutoAll := 0; Banner := ''; Banner2 := ''; NSpr := 0; NDirty := 0; Best := 0; Tick := 0;
  MouseAim := 0; Client := 0; Frame := 0; Lives := 3; Wave := 1; State := S_TITLE;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0;
  LiveLen := 0; LivePeak := 0; LivePlays := 0; LiveFresh := 0; NFastFlush := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  TestMode := 0; InTick := 0; ShotTick := 0; ExpTick := 0; NShots := 0; NHits := 0; NRumble := 0;
  DemoTgt := -1; DemoErr := 0; DemoReact := 0; DemoUntil := 0; PadIdle := 1; TestUnplug := 0;
  InDlg := 0; PadUse := 1; PadVib := 1; PadSens := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadAskPend := 0;
  RumbleT := 0; RumbleBig := 0; GpMod := 0; PadOk := 0; PadErr := 0;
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
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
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
    End;
  End;
  MakeSounds;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitBmi;
  InitTrig;
  ClearSky;
  For K := 0 To MaxPart - 1 Do PLife[K] := 0;
  RenderSky;
  Dummy := WinRegisterClass(Hab, Z('ASTEROID'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ASTEROID'), Z2('Ast' + Chr(130) + 'ro' + Chr(139) + 'de'),
                              0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'M~anette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Dis, CM_SENS1, 'Sensibilit' + Chr(130) + ' ~lente');
  MItem(MIS_TEXT, Dis, CM_SENS2, 'Sensibilit' + Chr(130) + ' ~normale');
  MItem(MIS_TEXT, Dis, CM_SENS3, 'Sensibilit' + Chr(130) + ' ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H4, 13);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Ast' + Chr(130) + 'ro' + Chr(139) + 'de');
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
