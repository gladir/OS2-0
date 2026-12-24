{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024 (prototype), 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BABY - sauvetage de bebes (jeu d'adresse) pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program BABY;

{$R-,S-,I-}

{ Compilation : OS2PC BABY.PAS   (produit BABY.EXE)

  Portage vers OS/2-0 du prototype BABY.PAS du depot 7iles (Turbo Pascal
  et BGI, 2024) : fenetre de Presentation Manager avec menus, image en
  memoire (GpiDrawBits, sans scintillement), ciel de nuit etoile, flammes
  animees, panneau du pointage, pause, barre d'etat et apparence d'OS/2.
  Les images du prototype (immeuble en feu, bebes, pompiers, ambulance)
  sont reprises telles quelles.

  But : l'immeuble brule ; des bebes sautent par la fenetre. Les deux
  pompiers tiennent une toile : placez-la sous chaque bebe pour le faire
  rebondir (trois rebonds) jusqu'a l'ambulance. Un bebe sauve rapporte 25
  points ; apres 26 bebes, la vague suivante arrive, plus vite. Un bebe
  manque coute une vie ; la partie se termine a la troisieme.

  Clavier : fleches gauche et droite (deplacer les pompiers, comme le
  prototype), A B C ou 1 2 3 (aller directement a la position 1, 2 ou 3),
  P ou Pause (pause), Espace (reprendre), F2 (nouvelle partie), F1
  (regles), D (demonstration). Souris : cliquer au-dessus d'une position
  y envoie les pompiers. Parametres : /SEED:n (parties reproductibles,
  pour les essais) ; /AUTO (demarre en mode Demonstration : les pompiers
  jouent seuls) ; /NOSOUND (sans les sons) ; /TEST (essais sans fenetre,
  resultat sur le port serie COM1).

  Sons (demande 199). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello et le Billard : sans elle, ou sans carte son (MDMPLAY rend
  5053, et le jeu cesse alors de l'appeler), le jeu reste muet et rien
  n'attend ; un bebe manque fait alors le bip de WinAlarm, comme avant.
  Les sons sont fabriques en memoire au demarrage (8 bits, 11025 Hz,
  aucun fichier) : notes en onde triangulaire et bruit (percussif ou
  filtre), additionnes dans un accumulateur puis ramenes sur 8 bits.
  Rebond sur la toile : un "boing" qui monte et le choc sourd de la
  toile, plus aigu a chaque rebond (sol, re, la) ; bebe dans l'ambulance
  : deux notes claires ; bebe manque : un sifflement qui tombe et un
  choc mou ; pas des pompiers : un petit bruit sourd par position
  franchie ; feu : un crepitement doux, de temps en temps (Partie ->
  Crepitement du feu) ; vague finie : une sirene courte (deux tons) ;
  vie perdue : deux notes qui descendent ; partie finie : quatre notes
  qui descendent, la derniere tenue. Melange : les sons sont places dans
  une ligne de temps (Live), au plus trois sons ordinaires par tic de 50
  ms (les sons de fin, de vie et de vague passent toujours) ; MDM ne
  jouant qu'un son a la fois, le melange est rejoue a partir de
  maintenant avec la fin des sons deja partis, au plus une fois par tic
  (tout de suite si rien ne jouait : une touche s'entend sans attendre).
  Partie -> Sons coupe ou remet les sons.

  Manette de jeu (demande 199, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees
  par nom ; sans elle, le menu Manette est grise (sauf "Etat de la
  manette..."). GpPoll est appele a chaque tic (50 ms). Croix, chapeau
  ou stick gauche (zone morte : la moitie de la course) : gauche et
  droite deplacent les pompiers d'une position par appui, puis
  repetition apres 300 ms et toutes les 150 ms (sans passer d'un bout a
  l'autre, contrairement aux fleches) ; LB, A, RB (ou X, A, B) : aller
  directement a la position 1, 2 ou 3 ; Y : pause ; Start (Menu) :
  nouvelle partie ; Affichage (View) : demonstration. Pendant un message
  (debut de vague, bebe perdu, fin), A, B, X, LB ou RB reprend la partie
  (apres la fin : nouvelle partie). Vibration (option) : bebe manque, plus
  longue a la fin de la partie.

  Demonstration (demande 199, Partie -> Demonstration, ou D ; /AUTO) :
  les pompiers jouent seuls, au rythme reel du jeu (minuterie de 50 ms :
  PM n'est jamais bloque). Ils vont sous le bebe le plus proche de son
  rebond, d'une position par tic (on les voit passer par le milieu, avec
  leurs pas) ; a chaque rebond, ils se trompent de cote une fois sur 100
  a la premiere vague (1 % de plus a chaque vague, au plus 6 %), pour que
  la partie finisse ; deux bebes qui rebondissent en meme temps a deux
  places differentes en font aussi perdre un, comme au joueur. Les messages se ferment seuls apres 2 s ; la partie
  finie, la suivante commence 4 s plus tard. Un clic, une touche, un
  bouton ou une direction de la manette, ou une commande du menu Partie
  arrete la demonstration : une nouvelle partie attend le joueur. Le
  titre de la fenetre devient "Baby - Demonstration" et la barre d'etat
  le rappelle. Avant, /AUTO et Partie -> Pompiers automatiques faisaient
  jouer des pompiers parfaits, sans titre ni arret.

  Corrige (demande 199) : un nouveau bebe sautait d'autant plus tard que
  la vague avancait (l'attente n'etait decomptee que pour les places
  libres de la vague) : le dernier bebe d'une vague se faisait attendre
  une minute et demie en moyenne, et la premiere vague durait presque six
  minutes. L'attente est maintenant decomptee une fois
  par pas, avec la meme moyenne qu'au debut d'une vague (environ 3,5 s a
  la premiere vague, de moins en moins ensuite). Et un bebe ne saute plus
  quand il devrait rebondir au meme pas qu'un autre, a une autre place
  (un bebe en 7, 9 ou 15 : l'un des deux etait perdu quoi qu'on fasse) ;
  il attend un pas.

  Reglages : BABY.INI, a cote de BABY.EXE (sons, crepitement du feu,
  manette, vibrations, numero de la manette), lu au demarrage et ecrit a
  chaque changement ; sur le CD-ROM (lecture seule), l'ecriture echoue
  sans bruit. }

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
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15;
  VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_PAUSE = 102; CM_QUIT = 104;
  CM_RULES = 301; CM_ABOUT = 302;
  { demande 199 : demonstration, sons, manette, commandes }
  CM_DEMO = 105; CM_SOUND = 106; CM_FIRE = 107; CM_KEYS = 303;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, seuil du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;              { zone morte du stick : la moitie de sa course }
  PadRep1 = 6; PadRep2 = 3;      { repetition : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; demonstration : messages fermes apres 2 s, partie suivante apres 4 s }
  TimerMs = 50; DemoWaitMsg = 40; DemoWaitGame = 80;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_BOUNCE = 0;                        { 0, 1, 2 : premier, deuxieme, troisieme rebond }
  SN_SAVED = 3; SN_MISS = 4; SN_STEP = 5; SN_FIRE = 6; SN_WAVE = 7; SN_LIFE = 8; SN_OVER = 9; NSnd = 10;
  SndMaxTick = 3;                       { sons ordinaires places au plus par tic }
  AccMax = 22000; LiveMax = 44100;
  { image du jeu (celle du prototype : 480 x 296, plus la chaussee) }
  BW = 480; BH = 312;
  OX = 8; OY = 8;                       { coin haut gauche de l'image dans la zone client }
  PnX = 496; PW = 120;
  CWant = 624; CHWant = 350;
  NSlot = 26;                           { bebes d'une vague }
  B_SAVED = 255;
  MaxDirty = 80;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Bg : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  BabyI : Array[0..NSlot - 1] Of LongInt;   { position (1 a 26) de chaque bebe ; 0 : pas encore saute }
  FirePlace, Lives, Score, Wave, WaveLeft, Wait, Seed, Acc, Ticks, Flip, Best, Saved : LongInt;
  { demande 199 : demonstration, essais, compteurs }
  Demo, DemoWait, DemoKey, DemoMiss, DemoNoErr, Modal, TestMode, LastEnd, NSteps, GSteps, NRumble, NDemoErr : LongInt;
  State : LongInt;                       { 0 en jeu, 1 message (pause), 2 partie terminee }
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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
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

{ images du prototype BABY.PAS (16 couleurs, deux points par octet) :
  0 flammes, 1 immeuble, 2 a 27 bebe aux positions 1 a 26, 28 ambulance,
  29 vie, 30 pompiers }
Const
  SprOff : Array[0..30] Of LongInt = (
    0, 480, 5760, 5980, 6222, 6442, 6706, 6948, 7190, 7421, 7663, 7883,
    8136, 8389, 8642, 8882, 9124, 9366, 9619, 9850, 10081, 10301, 10543, 10796,
    11049, 11269, 11500, 11764, 12006, 13590, 13850);
  SprX : Array[0..30] Of LongInt = (
    0, 0, 40, 62, 77, 82, 89, 93, 92, 92, 114, 128,
    141, 165, 187, 203, 222, 228, 248, 268, 296, 320, 340, 361,
    381, 405, 429, 447, 432, 100, 45);
  SprY : Array[0..30] Of LongInt = (
    0, 32, 58, 72, 97, 123, 163, 189, 227, 257, 240, 211,
    182, 164, 183, 211, 233, 255, 229, 210, 194, 211, 234, 255,
    228, 201, 183, 209, 230, 0, 260);
  SprW : Array[0..30] Of LongInt = (
    32, 40, 22, 22, 22, 22, 22, 22, 22, 22, 22, 22,
    22, 22, 24, 22, 22, 22, 22, 22, 22, 22, 22, 22,
    22, 22, 24, 22, 48, 20, 108);
  SprH : Array[0..30] Of LongInt = (
    30, 264, 20, 22, 20, 24, 22, 22, 21, 22, 20, 23,
    23, 23, 20, 22, 22, 23, 21, 21, 20, 22, 23, 23,
    20, 21, 22, 22, 66, 26, 35);
  SprD : Array[0..15739] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$85,$50,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$D8,$88,$77,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$50,$00,$57,$DD,$DD,$55,$50,$00,$00,$00,$00,$00,$00,$00,
    $00,$07,$80,$00,$05,$DD,$DD,$88,$70,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $D8,$50,$00,$58,$DD,$DD,$DD,$50,$00,$00,$00,$00,$00,$00,$00,$00,$5D,$75,
    $00,$58,$DD,$DD,$DD,$50,$00,$00,$00,$00,$00,$00,$00,$00,$08,$DD,$55,$5D,
    $DD,$DD,$8D,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$DD,$88,$DD,$DD,$DD,
    $D5,$00,$00,$00,$00,$00,$00,$00,$00,$00,$04,$D8,$DD,$DD,$DD,$DD,$70,$00,
    $75,$00,$00,$00,$00,$00,$00,$00,$00,$5D,$DD,$DD,$DD,$DD,$70,$00,$85,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$70,$00,$DD,$70,$00,$00,
    $00,$00,$00,$00,$00,$57,$DD,$DD,$DD,$D5,$40,$57,$DD,$70,$00,$00,$00,$00,
    $00,$00,$00,$58,$DD,$DD,$DD,$70,$00,$58,$DD,$70,$00,$00,$00,$00,$00,$07,
    $80,$58,$DD,$DD,$DD,$00,$00,$58,$DD,$70,$00,$00,$00,$00,$00,$75,$00,$58,
    $DD,$DD,$DD,$05,$D5,$DD,$85,$00,$57,$00,$00,$00,$00,$85,$00,$57,$DD,$DD,
    $DD,$57,$DD,$DD,$D5,$00,$77,$00,$00,$00,$00,$DD,$80,$00,$88,$DD,$DD,$DD,
    $DD,$88,$00,$58,$DD,$00,$00,$00,$00,$DD,$87,$00,$55,$DD,$DD,$DD,$DD,$55,
    $05,$78,$DD,$00,$00,$00,$00,$77,$DD,$55,$55,$DD,$DD,$DD,$DD,$55,$57,$DD,
    $77,$00,$00,$00,$00,$05,$DD,$88,$88,$DD,$DD,$DD,$DD,$88,$88,$DD,$50,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$88,$88,$88,$88,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,
    $00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,
    $00,$00,$00,$00,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$77,$8F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$7F,$FF,$80,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$07,$77,$F8,$77,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$0F,$70,$F7,$0F,$70,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$70,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$07,$8F,$78,$F7,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$07,$F0,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F0,$00,$00,
    $00,$00,$00,$0F,$8D,$F7,$00,$00,$00,$00,$00,$00,$00,$02,$77,$8F,$FF,$F7,
    $77,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,
    $FF,$FF,$FF,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$0F,$70,$FF,
    $FF,$FF,$FF,$FF,$FF,$F7,$0F,$70,$84,$0F,$88,$F7,$00,$00,$00,$00,$00,$07,
    $77,$F8,$7F,$FF,$FF,$FF,$87,$F8,$77,$00,$D5,$7F,$77,$F7,$00,$00,$00,$00,
    $00,$00,$7F,$F7,$0F,$FF,$FF,$FF,$70,$FF,$F0,$00,$DD,$88,$20,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$70,$07,$80,$00,$07,$88,$60,$88,
    $70,$00,$00,$00,$00,$00,$00,$00,$07,$8F,$FF,$F7,$00,$07,$85,$00,$00,$78,
    $60,$88,$85,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F0,$00,$07,$D8,$55,
    $00,$08,$60,$88,$DD,$00,$00,$00,$00,$00,$00,$00,$07,$88,$88,$88,$20,$00,
    $5D,$88,$00,$08,$60,$88,$DD,$50,$00,$00,$00,$00,$77,$00,$08,$DD,$DD,$DD,
    $00,$07,$88,$DD,$55,$78,$60,$88,$75,$00,$00,$00,$00,$00,$7F,$00,$58,$DD,
    $DD,$DD,$70,$08,$F7,$DD,$DD,$88,$60,$88,$70,$00,$00,$00,$00,$00,$7F,$FF,
    $FF,$88,$DD,$8F,$FF,$FF,$F0,$78,$DD,$88,$60,$88,$70,$00,$85,$00,$00,$00,
    $07,$78,$FF,$88,$DD,$8F,$FF,$77,$70,$55,$DD,$88,$60,$88,$70,$00,$87,$50,
    $00,$00,$00,$07,$FF,$88,$88,$8F,$F8,$00,$00,$00,$88,$88,$60,$88,$70,$05,
    $DD,$70,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$88,$88,$60,$86,
    $00,$78,$DD,$70,$88,$88,$88,$88,$88,$88,$88,$88,$88,$F7,$78,$77,$66,$76,
    $00,$F7,$00,$5D,$DD,$70,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$75,$08,$00,
    $00,$00,$00,$F7,$00,$5D,$DD,$70,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$07,
    $DD,$50,$00,$00,$00,$F8,$DD,$DD,$85,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$00,$5D,$75,$00,$00,$00,$F8,$DD,$DD,$50,$07,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$00,$07,$DD,$50,$00,$00,$88,$DD,$77,$00,$5D,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$00,$00,$5D,$85,$00,$00,$88,$DD,$50,$07,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$75,$00,$00,$00,$00,$00,$88,$DD,$D5,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$85,$00,$00,$00,$00,$00,$88,$DD,$D8,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$50,$00,$00,$00,$88,
    $DD,$DD,$DD,$70,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$77,$00,$00,
    $00,$88,$DD,$DD,$D5,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $55,$55,$55,$88,$77,$77,$70,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$88,$88,$88,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$F7,$00,$00,
    $00,$00,$FF,$FF,$F8,$88,$88,$88,$88,$88,$88,$88,$FF,$FF,$FF,$FF,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$88,$88,$88,$88,$88,$88,$87,$02,$00,$00,$7F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$77,$75,$77,$77,$77,$77,$74,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$7F,$88,$F7,$00,$00,
    $00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,
    $00,$00,$00,$00,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,
    $D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$DD,$F7,$00,$00,$00,$00,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$8D,$F7,$00,$00,
    $00,$00,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$8F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,$00,$00,
    $00,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,$00,$00,
    $00,$00,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$7F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$88,$F7,$00,$00,$00,$00,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,$00,$00,
    $00,$00,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$7D,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$40,
    $88,$88,$88,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$40,$55,$55,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$77,$DD,$55,$00,$00,$57,$F6,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$07,$DD,$88,$00,$00,$00,$86,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$00,$58,$DD,$75,$00,$00,$88,$70,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$00,$07,$DD,$85,$00,$00,$88,$70,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$85,$00,$78,$85,$00,$00,$88,$70,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$85,$00,$55,$50,$00,$00,$87,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D5,$00,$00,$00,$00,
    $00,$86,$00,$55,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$70,$00,
    $00,$00,$00,$86,$00,$77,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$00,$00,$00,$00,$86,$00,$5D,$75,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$40,$00,$00,$00,$F6,$00,$DD,$85,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$70,$00,$00,$00,$00,$F7,$58,$DD,$85,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$55,$70,$00,$00,$00,$58,$F7,$58,$DD,$85,$00,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$78,$87,$66,$66,$66,$88,$F7,$5D,$DD,$70,$05,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$FF,$F8,$88,$88,$88,$88,$88,$DD,$DD,
    $00,$58,$00,$00,$00,$00,$00,$00,$00,$00,$D8,$85,$00,$78,$8D,$88,$60,$88,
    $DD,$50,$07,$DD,$00,$00,$00,$00,$00,$00,$00,$00,$58,$85,$00,$57,$DD,$88,
    $60,$88,$D5,$00,$57,$DD,$00,$00,$00,$00,$00,$00,$00,$00,$78,$DD,$85,$05,
    $DD,$88,$60,$88,$75,$05,$DD,$DD,$00,$00,$00,$00,$00,$00,$00,$00,$05,$DD,
    $88,$78,$DD,$88,$60,$88,$8D,$87,$DD,$D5,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$57,$58,$DD,$DD,$88,$60,$88,$DD,$DD,$8D,$20,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$58,$DD,$DD,$88,$60,$88,$DD,$DD,$85,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$58,$DD,$88,$20,$88,$8D,$87,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$55,$78,$77,$F7,$55,$55,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$88,$F7,$00,$00,$00,$00,$77,$77,
    $77,$77,$77,$77,$77,$77,$77,$77,$77,$78,$77,$8F,$88,$F7,$00,$00,$00,$00,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$F7,$00,$00,
    $00,$00,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$88,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,$00,$00,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,$00,$00,
    $00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$F7,
    $00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$D8,$F7,$00,$00,$00,$00,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,
    $DD,$DD,$DD,$DD,$DD,$DD,$DD,$F5,$00,$00,$00,$00,$88,$88,$88,$88,$88,$88,
    $88,$88,$88,$88,$88,$88,$88,$88,$88,$F8,$77,$70,$00,$00,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$77,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$88,
    $00,$00,$00,$00,$00,$08,$FF,$70,$00,$0F,$00,$00,$00,$00,$00,$00,$08,$F7,
    $00,$00,$2F,$87,$00,$00,$00,$00,$00,$08,$80,$00,$00,$0F,$F8,$00,$00,$00,
    $00,$00,$FF,$80,$00,$00,$00,$8F,$F0,$00,$00,$00,$00,$FF,$F5,$75,$07,$77,
    $FF,$F0,$00,$77,$70,$00,$FF,$F8,$8D,$08,$FF,$FF,$F7,$00,$8F,$F7,$00,$88,
    $DD,$D8,$FF,$FF,$FF,$FF,$FF,$F8,$08,$00,$DD,$DD,$D8,$FF,$FF,$FF,$FF,$87,
    $8F,$7F,$00,$DD,$DD,$D8,$FF,$FF,$FF,$FF,$80,$8F,$FF,$00,$88,$DD,$D8,$FF,
    $FF,$FF,$FF,$FF,$F8,$0F,$00,$FF,$8D,$DD,$78,$FF,$FF,$F7,$77,$FF,$77,$00,
    $FF,$F7,$77,$07,$F8,$FF,$F0,$00,$8F,$F0,$00,$FF,$80,$00,$00,$00,$8F,$F0,
    $00,$00,$00,$00,$7F,$80,$00,$00,$07,$F8,$70,$00,$00,$00,$00,$08,$80,$00,
    $00,$2F,$F7,$00,$00,$00,$00,$77,$08,$FF,$70,$00,$2F,$00,$00,$00,$00,$00,
    $87,$02,$77,$00,$00,$07,$77,$00,$00,$00,$00,$DD,$00,$00,$00,$00,$00,$88,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $87,$75,$55,$78,$87,$00,$00,$00,$00,$00,$08,$FF,$88,$88,$8F,$F8,$00,$00,
    $00,$00,$8F,$FF,$FF,$DD,$DD,$8F,$FF,$FF,$70,$00,$00,$88,$77,$78,$DD,$DD,
    $88,$77,$7F,$70,$00,$00,$87,$00,$58,$DD,$DD,$DD,$00,$08,$70,$00,$00,$00,
    $00,$58,$DD,$DD,$DD,$00,$00,$00,$00,$00,$00,$00,$00,$88,$8F,$70,$00,$00,
    $00,$00,$00,$00,$00,$00,$8F,$FF,$80,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,
    $FF,$FF,$00,$00,$00,$00,$00,$78,$80,$7F,$FF,$FF,$FF,$00,$88,$70,$00,$00,
    $8F,$F7,$7F,$FF,$FF,$FF,$77,$FF,$70,$00,$7F,$07,$FF,$FF,$FF,$FF,$FF,$FF,
    $F0,$7F,$00,$02,$00,$28,$FF,$FF,$FF,$FF,$F8,$00,$07,$00,$00,$00,$07,$88,
    $FF,$FF,$F8,$87,$00,$00,$00,$00,$00,$00,$00,$8F,$FF,$80,$00,$00,$00,$00,
    $00,$00,$00,$00,$88,$0F,$80,$00,$00,$00,$00,$00,$00,$00,$00,$F8,$0F,$82,
    $00,$00,$00,$00,$00,$00,$00,$7F,$FF,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,
    $7F,$77,$F2,$7F,$00,$00,$00,$00,$00,$00,$00,$08,$77,$F7,$78,$00,$00,$00,
    $00,$00,$00,$00,$00,$FF,$FF,$80,$00,$00,$00,$00,$00,$00,$00,$00,$07,$F0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$87,$00,$00,$07,$77,$00,$00,$00,
    $00,$00,$00,$0F,$70,$00,$0F,$FF,$00,$00,$00,$00,$00,$07,$8F,$70,$00,$00,
    $7F,$00,$00,$00,$00,$00,$27,$F8,$70,$00,$00,$7F,$70,$00,$00,$00,$00,$FF,
    $F0,$00,$00,$00,$7F,$F7,$00,$8F,$F0,$00,$8F,$F8,$F8,$05,$77,$8F,$F7,$07,
    $78,$F7,$77,$FF,$FF,$FF,$77,$88,$8F,$F7,$7F,$07,$FF,$FF,$FF,$FF,$FF,$F8,
    $DD,$DD,$D5,$7F,$FF,$F0,$7F,$FF,$FF,$FF,$FF,$DD,$DD,$D5,$7F,$88,$F7,$7F,
    $FF,$FF,$FF,$F8,$DD,$DD,$85,$7F,$07,$FF,$FF,$FF,$FF,$FF,$F8,$8D,$DD,$85,
    $00,$8F,$F0,$00,$8F,$FF,$FF,$05,$88,$8F,$F7,$00,$77,$70,$00,$8F,$F7,$77,
    $05,$55,$8F,$F7,$00,$00,$00,$00,$8F,$F0,$00,$00,$00,$7F,$F7,$00,$00,$00,
    $00,$07,$FF,$70,$00,$00,$7F,$00,$00,$00,$00,$00,$00,$7F,$70,$00,$07,$8F,
    $00,$00,$00,$00,$00,$00,$0F,$70,$00,$0F,$FF,$00,$00,$00,$00,$00,$07,$F0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$07,$77,$87,$00,$00,$00,$00,$00,$00,$00,$00,$08,
    $FF,$F7,$00,$00,$00,$00,$00,$00,$00,$07,$F0,$7F,$07,$F0,$00,$00,$00,$00,
    $00,$00,$07,$F7,$8F,$78,$F0,$00,$00,$00,$00,$00,$00,$07,$FF,$F8,$FF,$80,
    $00,$00,$00,$00,$00,$00,$00,$0F,$70,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $0F,$87,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$F7,$00,$00,$00,$00,
    $00,$00,$00,$FF,$FF,$FF,$FF,$FF,$70,$00,$00,$07,$80,$28,$FF,$FF,$FF,$FF,
    $FF,$87,$07,$80,$07,$F0,$7F,$8F,$FF,$FF,$FF,$F8,$FF,$07,$80,$00,$0F,$FF,
    $07,$FF,$FF,$FF,$F0,$7F,$F7,$00,$00,$07,$77,$07,$FF,$FF,$FF,$F0,$07,$70,
    $00,$00,$00,$00,$07,$8F,$FF,$FF,$80,$00,$00,$00,$00,$00,$00,$00,$0F,$FF,
    $F7,$00,$00,$00,$00,$00,$00,$00,$04,$78,$88,$88,$70,$00,$00,$00,$00,$00,
    $00,$05,$8D,$DD,$DD,$70,$00,$00,$00,$00,$0F,$70,$05,$DD,$DD,$DD,$70,$00,
    $F7,$00,$00,$0F,$F8,$88,$F8,$DD,$D8,$F8,$88,$F7,$00,$00,$08,$88,$FF,$F8,
    $DD,$D8,$FF,$F8,$87,$00,$00,$00,$00,$FF,$F8,$88,$88,$FF,$70,$00,$00,$00,
    $00,$00,$02,$54,$55,$05,$07,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$07,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$70,$00,$00,$00,$00,
    $00,$8F,$F0,$00,$07,$80,$00,$00,$00,$00,$00,$00,$F8,$70,$00,$07,$F7,$00,
    $00,$00,$00,$00,$00,$F7,$00,$00,$07,$FF,$70,$00,$00,$00,$00,$7F,$F7,$00,
    $00,$00,$0F,$F8,$00,$00,$00,$00,$7F,$F8,$55,$50,$77,$7F,$FF,$00,$07,$77,
    $00,$7F,$FF,$88,$50,$FF,$FF,$FF,$00,$0F,$FF,$00,$58,$8D,$DD,$8F,$FF,$FF,
    $FF,$FF,$FF,$70,$F7,$5D,$8D,$DD,$8F,$FF,$FF,$FF,$F8,$7F,$87,$F7,$5D,$DD,
    $DD,$8F,$FF,$FF,$FF,$F7,$0F,$FF,$F7,$5D,$DD,$DD,$8F,$FF,$FF,$FF,$FF,$FF,
    $70,$F7,$78,$88,$88,$77,$FF,$FF,$FF,$77,$7F,$87,$70,$7F,$FF,$88,$50,$8F,
    $FF,$FF,$00,$08,$FF,$00,$7F,$F7,$00,$00,$00,$08,$FF,$00,$00,$00,$00,$07,
    $F7,$00,$00,$00,$7F,$87,$00,$00,$00,$00,$00,$F7,$00,$00,$07,$FF,$70,$00,
    $00,$00,$00,$00,$FF,$F0,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$77,$70,$00,
    $00,$77,$70,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$70,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$07,$FF,$8D,$DD,$DF,$FF,$00,$00,$00,$00,$28,$78,
    $FF,$8D,$DD,$DF,$FF,$88,$70,$00,$00,$7F,$F8,$8F,$8D,$DD,$DF,$F8,$FF,$F0,
    $00,$00,$7F,$00,$08,$8D,$DD,$D8,$50,$07,$F0,$00,$00,$07,$00,$08,$8D,$DD,
    $D8,$50,$00,$70,$00,$00,$00,$00,$0D,$8D,$DD,$D8,$50,$00,$00,$00,$00,$00,
    $00,$00,$7F,$FF,$F0,$00,$00,$00,$00,$00,$00,$00,$07,$8F,$FF,$F8,$70,$00,
    $00,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$70,$00,$00,$00,$00,$7F,$F7,$0F,$FF,
    $FF,$FF,$70,$FF,$F0,$00,$08,$77,$FF,$8F,$FF,$FF,$FF,$88,$F8,$78,$70,$08,
    $70,$8F,$FF,$FF,$FF,$FF,$FF,$87,$08,$70,$00,$00,$07,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$00,$00,$70,$7F,$FF,$F7,$20,$00,$00,$00,$00,$00,$00,$00,
    $7F,$8F,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$07,$F0,$00,$00,$00,$00,
    $00,$00,$00,$08,$FF,$8F,$F8,$70,$00,$00,$00,$00,$00,$00,$0F,$F8,$F8,$8F,
    $70,$00,$00,$00,$00,$00,$00,$0F,$70,$F7,$0F,$70,$00,$00,$00,$00,$00,$00,
    $00,$78,$FF,$87,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$77,
    $00,$00,$07,$77,$00,$00,$00,$00,$00,$00,$0F,$70,$00,$0F,$FF,$00,$00,$00,
    $00,$00,$07,$FF,$70,$00,$00,$7F,$00,$00,$00,$00,$00,$78,$F7,$00,$00,$00,
    $7F,$70,$00,$00,$00,$00,$FF,$F0,$00,$00,$00,$7F,$F7,$00,$FF,$80,$00,$FF,
    $FF,$F8,$00,$87,$8F,$F7,$07,$78,$F7,$77,$FF,$FF,$FF,$77,$DD,$88,$F5,$7F,
    $07,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$DD,$85,$7F,$FF,$F0,$7F,$FF,$FF,$FF,$F8,
    $DD,$DD,$85,$7F,$78,$F7,$8F,$FF,$FF,$FF,$F8,$DD,$DD,$85,$7F,$07,$FF,$FF,
    $FF,$FF,$FF,$F8,$DD,$88,$87,$00,$FF,$F0,$00,$FF,$FF,$FF,$05,$8D,$FF,$F7,
    $00,$77,$70,$00,$FF,$F7,$77,$00,$55,$8F,$F7,$00,$00,$00,$00,$8F,$F0,$00,
    $00,$00,$7F,$F7,$00,$00,$00,$00,$07,$FF,$70,$00,$00,$7F,$00,$00,$00,$00,
    $00,$00,$7F,$70,$00,$07,$8F,$00,$00,$00,$00,$00,$00,$0F,$70,$00,$08,$F8,
    $00,$00,$00,$00,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$07,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$87,$7F,$77,$87,$00,
    $00,$00,$00,$00,$00,$00,$F7,$0F,$70,$F7,$00,$00,$00,$00,$00,$00,$00,$FF,
    $FF,$FF,$F7,$00,$00,$00,$00,$00,$00,$00,$08,$F7,$8F,$70,$00,$00,$00,$00,
    $00,$00,$00,$07,$F0,$7F,$00,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$00,
    $00,$00,$00,$00,$00,$00,$78,$88,$FF,$FF,$88,$80,$00,$00,$00,$00,$00,$7F,
    $FF,$FF,$FF,$FF,$F7,$00,$20,$00,$F7,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$70,$F7,
    $00,$07,$8F,$80,$FF,$FF,$FF,$F7,$7F,$F8,$70,$00,$07,$88,$70,$FF,$FF,$FF,
    $F7,$08,$88,$00,$00,$00,$00,$00,$FF,$FF,$FF,$F7,$00,$00,$00,$00,$00,$00,
    $00,$08,$FF,$FF,$20,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$F8,$00,$00,$00,
    $00,$00,$00,$00,$00,$DD,$DD,$DD,$85,$00,$00,$00,$00,$07,$80,$00,$DD,$DD,
    $DD,$D5,$00,$78,$00,$00,$07,$F7,$27,$88,$DD,$DD,$87,$72,$8F,$00,$00,$07,
    $FF,$FF,$FF,$DD,$DD,$FF,$FF,$FF,$00,$00,$00,$00,$7F,$F8,$DD,$D8,$FF,$F0,
    $00,$00,$77,$77,$77,$8F,$FF,$88,$88,$FF,$F7,$77,$77,$00,$00,$00,$00,$00,
    $07,$80,$00,$00,$00,$00,$00,$77,$70,$00,$00,$77,$70,$00,$00,$00,$00,$00,
    $7F,$F7,$00,$00,$F7,$00,$00,$00,$00,$00,$00,$7F,$00,$00,$00,$FF,$80,$00,
    $00,$00,$00,$07,$8F,$00,$00,$00,$78,$F7,$00,$00,$00,$00,$0F,$FF,$50,$00,
    $00,$07,$FF,$70,$00,$00,$00,$0F,$FF,$88,$70,$7F,$FF,$FF,$70,$07,$FF,$70,
    $08,$88,$DD,$87,$8F,$FF,$FF,$87,$7F,$F7,$77,$07,$DD,$DD,$8F,$FF,$FF,$FF,
    $FF,$FF,$80,$88,$57,$DD,$DD,$8F,$FF,$FF,$FF,$F8,$07,$FF,$F8,$07,$DD,$DD,
    $8F,$FF,$FF,$FF,$FF,$78,$87,$88,$08,$88,$DD,$88,$FF,$FF,$FF,$F8,$FF,$80,
    $88,$0F,$FF,$8D,$70,$7F,$FF,$FF,$70,$08,$FF,$70,$0F,$FF,$55,$00,$07,$78,
    $FF,$70,$00,$77,$00,$08,$F8,$00,$00,$00,$07,$FF,$70,$00,$00,$00,$00,$7F,
    $00,$00,$00,$FF,$F0,$00,$00,$00,$00,$00,$7F,$82,$00,$00,$F7,$00,$00,$00,
    $00,$00,$00,$78,$F7,$00,$00,$87,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $08,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$00,$00,$00,$00,$00,
    $00,$00,$07,$55,$55,$55,$77,$00,$00,$00,$00,$00,$00,$8F,$F8,$88,$88,$FF,
    $80,$00,$00,$00,$07,$88,$FF,$F8,$DD,$D8,$FF,$F8,$87,$00,$00,$08,$F8,$88,
    $F8,$DD,$D8,$F8,$88,$F8,$00,$00,$08,$80,$00,$8D,$DD,$DD,$85,$00,$88,$00,
    $00,$00,$00,$00,$8D,$DD,$DD,$85,$00,$00,$00,$00,$00,$00,$00,$78,$88,$88,
    $70,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,
    $00,$8F,$FF,$FF,$F2,$00,$00,$00,$00,$00,$77,$00,$FF,$FF,$FF,$F7,$07,$72,
    $00,$00,$08,$FF,$70,$FF,$FF,$FF,$F7,$0F,$F8,$00,$00,$F7,$7F,$FF,$FF,$FF,
    $FF,$F8,$FF,$77,$F7,$00,$70,$07,$8F,$FF,$FF,$FF,$FF,$F8,$00,$80,$00,$00,
    $00,$7F,$FF,$FF,$FF,$FF,$80,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$00,$00,
    $00,$00,$00,$00,$00,$00,$08,$F7,$F8,$00,$00,$00,$00,$00,$00,$00,$00,$08,
    $80,$88,$00,$00,$00,$00,$00,$00,$00,$00,$8F,$FF,$FF,$F7,$00,$00,$00,$00,
    $00,$00,$00,$F8,$7F,$88,$F7,$00,$00,$00,$00,$00,$00,$00,$F7,$0F,$20,$F7,
    $00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$00,
    $07,$77,$77,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$F7,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$08,$80,$00,$08,$FF,$20,$00,$00,$00,$00,$00,$7F,$80,$00,$02,$7F,
    $20,$00,$00,$00,$00,$07,$FF,$80,$00,$00,$2F,$70,$00,$00,$00,$00,$8F,$F0,
    $00,$00,$00,$7F,$F8,$00,$78,$80,$00,$8F,$F8,$78,$05,$55,$7F,$F8,$00,$7F,
    $F7,$00,$8F,$FF,$FF,$75,$88,$8F,$F8,$0F,$20,$FF,$FF,$FF,$FF,$FF,$FF,$8D,
    $DD,$D7,$0F,$88,$F7,$7F,$FF,$FF,$FF,$FF,$8D,$DD,$D7,$0F,$FF,$F7,$7F,$FF,
    $FF,$FF,$FF,$8D,$DD,$87,$0F,$20,$FF,$FF,$FF,$FF,$FF,$FF,$8D,$D8,$D7,$07,
    $78,$F7,$77,$8F,$FF,$FF,$77,$88,$8F,$F7,$00,$7F,$F0,$00,$8F,$FF,$88,$00,
    $77,$8F,$F8,$00,$00,$00,$00,$8F,$F0,$00,$00,$00,$5F,$F8,$00,$00,$00,$00,
    $07,$F8,$70,$00,$00,$5F,$70,$00,$00,$00,$00,$00,$8F,$80,$00,$00,$7F,$20,
    $00,$00,$00,$00,$00,$08,$80,$00,$08,$FF,$70,$00,$00,$00,$00,$00,$87,$00,
    $00,$00,$77,$00,$00,$00,$00,$00,$00,$80,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$07,$F8,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$77,$7F,
    $F8,$72,$00,$00,$00,$00,$00,$00,$00,$88,$08,$80,$88,$00,$00,$00,$00,$00,
    $00,$00,$8F,$FF,$F8,$F8,$00,$00,$00,$00,$00,$00,$00,$78,$F8,$8F,$87,$00,
    $00,$00,$00,$00,$00,$00,$07,$F0,$7F,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $FF,$FF,$00,$00,$00,$00,$00,$00,$00,$07,$78,$FF,$FF,$77,$70,$00,$00,$00,
    $00,$00,$7F,$FF,$FF,$FF,$FF,$F0,$00,$00,$00,$88,$08,$FF,$FF,$FF,$FF,$FF,
    $FF,$70,$88,$00,$77,$7F,$87,$8F,$FF,$FF,$F8,$7F,$87,$77,$00,$07,$FF,$70,
    $8F,$FF,$FF,$F7,$08,$FF,$00,$00,$00,$00,$00,$8F,$FF,$FF,$F8,$00,$00,$00,
    $00,$00,$00,$00,$78,$FF,$FF,$77,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,
    $00,$00,$00,$00,$00,$00,$00,$00,$7D,$DD,$D8,$87,$00,$00,$00,$00,$00,$70,
    $00,$7D,$DD,$DD,$87,$00,$07,$00,$00,$07,$F7,$00,$78,$DD,$D8,$87,$00,$7F,
    $00,$00,$07,$FF,$FF,$FF,$DD,$D8,$FF,$FF,$FF,$00,$00,$00,$77,$7F,$FF,$8D,
    $D8,$FF,$F7,$77,$00,$00,$00,$00,$2F,$F8,$7D,$D8,$FF,$F0,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$07,$70,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$0F,$70,$00,$00,$00,$00,$00,$00,$8F,$F0,$00,$07,$F0,$00,$00,$00,
    $00,$00,$00,$00,$88,$70,$00,$07,$F8,$70,$00,$00,$00,$00,$00,$00,$F7,$00,
    $00,$07,$FF,$70,$00,$00,$00,$00,$00,$7F,$F7,$00,$00,$00,$08,$FF,$00,$00,
    $00,$00,$00,$7F,$F8,$57,$50,$77,$7F,$FF,$00,$07,$87,$00,$00,$7F,$FF,$88,
    $74,$FF,$FF,$FF,$00,$0F,$F8,$00,$00,$5D,$DD,$D8,$8F,$FF,$FF,$FF,$FF,$FF,
    $70,$F7,$00,$5D,$DD,$DD,$8F,$FF,$FF,$FF,$F8,$7F,$88,$F7,$00,$58,$8D,$DD,
    $8F,$FF,$FF,$FF,$F7,$08,$FF,$F7,$00,$58,$8D,$DD,$8F,$FF,$FF,$FF,$FF,$FF,
    $70,$F7,$00,$7F,$F8,$88,$77,$FF,$FF,$FF,$77,$7F,$F8,$70,$00,$7F,$F8,$77,
    $50,$88,$8F,$FF,$00,$08,$F8,$00,$00,$7F,$F7,$00,$00,$00,$08,$FF,$00,$00,
    $00,$00,$00,$07,$F7,$00,$00,$02,$8F,$87,$00,$00,$00,$00,$00,$00,$F8,$00,
    $00,$07,$FF,$70,$00,$00,$00,$00,$00,$00,$8F,$F0,$00,$07,$F0,$00,$00,$00,
    $00,$00,$00,$00,$27,$70,$00,$00,$78,$70,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$08,$70,$00,$00,$00,$00,$00,$00,$00,$27,$55,$55,$55,$77,$00,$00,
    $00,$00,$00,$00,$8F,$F8,$88,$88,$FF,$70,$00,$00,$00,$08,$88,$FF,$FD,$DD,
    $D8,$FF,$F8,$87,$00,$00,$08,$F8,$88,$8D,$DD,$D8,$F8,$88,$F7,$00,$00,$0F,
    $70,$05,$8D,$DD,$D8,$D0,$00,$F7,$00,$00,$00,$00,$05,$8D,$DD,$DD,$80,$00,
    $00,$00,$00,$00,$00,$04,$78,$88,$88,$70,$00,$00,$00,$00,$00,$00,$00,$0F,
    $FF,$F7,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$FF,$80,$00,$00,$00,$00,
    $07,$77,$07,$FF,$FF,$FF,$F0,$07,$70,$00,$00,$0F,$FF,$07,$FF,$FF,$FF,$80,
    $7F,$F7,$00,$07,$80,$7F,$8F,$FF,$FF,$FF,$F8,$FF,$07,$80,$07,$70,$28,$FF,
    $FF,$FF,$FF,$FF,$87,$07,$70,$00,$00,$00,$8F,$FF,$FF,$FF,$FF,$70,$00,$00,
    $00,$00,$00,$00,$08,$FF,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$87,$F7,
    $00,$00,$00,$00,$00,$00,$00,$00,$0F,$70,$F7,$00,$00,$00,$00,$00,$00,$00,
    $07,$FF,$FF,$FF,$80,$00,$00,$00,$00,$00,$00,$07,$F7,$8F,$78,$F0,$00,$00,
    $00,$00,$00,$00,$07,$F0,$7F,$07,$80,$00,$00,$00,$00,$00,$00,$00,$08,$FF,
    $F7,$00,$00,$00,$00,$00,$00,$00,$00,$07,$77,$72,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$07,$70,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$70,$00,$0F,$F8,$00,$00,
    $00,$00,$00,$02,$7F,$70,$00,$07,$88,$00,$00,$00,$00,$00,$07,$FF,$70,$00,
    $00,$88,$00,$00,$00,$00,$00,$FF,$80,$00,$00,$00,$7F,$F7,$00,$77,$70,$00,
    $FF,$F7,$77,$04,$55,$8F,$F7,$00,$8F,$F0,$02,$FF,$FF,$F8,$07,$88,$8F,$F7,
    $78,$07,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$DD,$85,$7F,$78,$F7,$8F,$FF,$FF,$FF,
    $F8,$DD,$DD,$85,$7F,$FF,$F0,$7F,$FF,$FF,$FF,$F8,$DD,$DD,$85,$8F,$07,$FF,
    $FF,$FF,$FF,$FF,$F8,$DD,$DD,$85,$07,$78,$F7,$77,$FF,$FF,$FF,$77,$8D,$8F,
    $87,$00,$8F,$80,$00,$FF,$FF,$F8,$05,$DD,$8F,$F7,$00,$00,$00,$00,$FF,$80,
    $00,$00,$00,$7F,$F7,$00,$00,$00,$00,$78,$F8,$20,$00,$00,$7F,$70,$00,$00,
    $00,$00,$07,$FF,$70,$00,$00,$88,$00,$00,$00,$00,$00,$00,$0F,$70,$00,$0F,
    $F8,$00,$00,$00,$00,$00,$07,$87,$00,$00,$07,$77,$00,$00,$00,$00,$00,$07,
    $80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$FF,$FF,$70,$00,$00,$00,$00,$00,$00,$00,$77,
    $78,$87,$77,$00,$00,$00,$00,$00,$00,$00,$8F,$08,$80,$88,$00,$00,$00,$00,
    $00,$00,$00,$7F,$FF,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$07,$F7,$7F,$70,
    $00,$00,$00,$00,$00,$00,$00,$00,$F7,$7F,$70,$00,$00,$00,$00,$00,$00,$00,
    $00,$FF,$FF,$70,$00,$00,$00,$00,$00,$00,$08,$88,$FF,$FF,$88,$82,$00,$00,
    $00,$00,$00,$7F,$FF,$FF,$FF,$FF,$F7,$00,$00,$00,$8F,$07,$FF,$FF,$FF,$FF,
    $FF,$FF,$80,$8F,$00,$07,$8F,$F7,$8F,$FF,$FF,$F8,$28,$F8,$70,$00,$00,$88,
    $70,$7F,$FF,$FF,$F8,$07,$88,$20,$00,$00,$00,$00,$7F,$FF,$FF,$F8,$00,$00,
    $00,$00,$00,$00,$00,$07,$FF,$FF,$70,$00,$00,$00,$00,$00,$00,$00,$05,$8F,
    $8F,$70,$00,$00,$00,$00,$00,$00,$00,$58,$DD,$DD,$87,$00,$00,$00,$00,$00,
    $87,$00,$58,$DD,$DD,$87,$00,$08,$70,$00,$00,$F8,$77,$78,$DD,$DD,$88,$77,
    $7F,$70,$00,$00,$FF,$FF,$FF,$DD,$DD,$FF,$FF,$FF,$70,$00,$00,$00,$2F,$FF,
    $88,$DD,$8F,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$02,$F7,$00,$00,$00,$00,$00,$0F,$F8,$00,$00,$88,$00,
    $00,$00,$00,$00,$00,$0F,$87,$00,$00,$8F,$70,$00,$00,$00,$00,$00,$2F,$70,
    $00,$00,$8F,$F7,$00,$00,$00,$00,$07,$FF,$70,$00,$00,$00,$FF,$80,$00,$00,
    $00,$08,$FF,$75,$50,$07,$77,$FF,$80,$00,$77,$70,$07,$FF,$88,$85,$7F,$FF,
    $FF,$80,$07,$FF,$80,$07,$DD,$DD,$88,$FF,$FF,$FF,$FF,$FF,$F2,$0F,$07,$DD,
    $DD,$8F,$FF,$FF,$FF,$FF,$87,$F8,$7F,$07,$DD,$DD,$8F,$FF,$FF,$FF,$FF,$70,
    $FF,$FF,$07,$DD,$DD,$8F,$FF,$FF,$FF,$FF,$FF,$F2,$2F,$07,$FF,$88,$87,$7F,
    $FF,$FF,$87,$77,$F8,$77,$07,$FF,$87,$75,$0F,$FF,$FF,$80,$00,$FF,$80,$08,
    $FF,$70,$00,$00,$00,$FF,$80,$00,$00,$00,$02,$7F,$70,$00,$00,$78,$F8,$70,
    $00,$00,$00,$00,$0F,$70,$00,$00,$8F,$F0,$00,$00,$00,$00,$00,$0F,$F8,$00,
    $00,$88,$00,$00,$00,$00,$00,$00,$07,$77,$00,$00,$27,$70,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$F7,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$08,$88,$77,$77,$88,$80,$00,$00,$00,$00,$72,
    $7F,$FF,$DD,$DD,$FF,$F7,$77,$00,$00,$07,$FF,$FF,$FF,$DD,$DD,$FF,$FF,$FF,
    $00,$00,$07,$F7,$00,$88,$DD,$DD,$8D,$00,$7F,$00,$00,$00,$80,$00,$D8,$DD,
    $DD,$85,$00,$08,$00,$00,$00,$00,$00,$78,$88,$88,$87,$00,$00,$00,$00,$00,
    $00,$00,$05,$FF,$FF,$50,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$70,$00,
    $00,$00,$00,$00,$00,$00,$8F,$FF,$FF,$F8,$00,$00,$00,$00,$00,$FF,$70,$8F,
    $FF,$FF,$F8,$08,$F8,$00,$00,$27,$8F,$87,$8F,$FF,$FF,$F8,$7F,$F8,$70,$00,
    $88,$08,$FF,$FF,$FF,$FF,$FF,$FF,$70,$88,$00,$00,$00,$7F,$FF,$FF,$FF,$FF,
    $F7,$00,$00,$00,$00,$00,$07,$78,$FF,$FF,$87,$70,$00,$00,$00,$00,$00,$00,
    $07,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$02,$F7,$7F,$00,$00,$00,$00,
    $00,$00,$00,$00,$27,$F7,$7F,$72,$00,$00,$00,$00,$00,$00,$00,$8F,$FF,$FF,
    $F8,$00,$00,$00,$00,$00,$00,$00,$88,$08,$80,$88,$00,$00,$00,$EE,$E0,$00,
    $00,$77,$78,$87,$77,$00,$00,$00,$00,$E0,$00,$00,$07,$FF,$FF,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$88,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $70,$00,$07,$88,$70,$00,$00,$00,$00,$00,$07,$F0,$00,$07,$FF,$70,$00,$00,
    $00,$00,$00,$8F,$F0,$00,$00,$0F,$70,$00,$00,$00,$00,$28,$F8,$00,$00,$00,
    $08,$F7,$00,$00,$00,$00,$7F,$F8,$00,$00,$55,$4F,$FF,$00,$7F,$F7,$00,$7F,
    $FF,$FF,$70,$78,$8F,$FF,$07,$77,$8F,$88,$8F,$FF,$FF,$88,$DD,$DD,$88,$08,
    $80,$8F,$8F,$FF,$FF,$FF,$FF,$DD,$DD,$87,$08,$FF,$F7,$08,$FF,$FF,$FF,$FF,
    $DD,$DD,$DD,$08,$82,$8F,$8F,$FF,$FF,$FF,$FF,$8D,$DD,$DD,$07,$70,$8F,$88,
    $8F,$FF,$FF,$F8,$DD,$88,$88,$00,$7F,$F7,$00,$7F,$FF,$FF,$70,$DD,$8F,$FF,
    $00,$00,$20,$00,$7F,$F8,$02,$00,$00,$08,$FF,$00,$00,$00,$00,$78,$F8,$00,
    $00,$00,$0F,$F8,$00,$00,$00,$00,$00,$8F,$F0,$00,$00,$08,$70,$00,$00,$00,
    $00,$00,$07,$F0,$00,$07,$8F,$70,$00,$00,$00,$00,$00,$07,$80,$00,$07,$88,
    $70,$00,$00,$00,$00,$00,$F8,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$77,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$7F,$FF,$F0,$00,$00,$00,$00,$00,$00,$00,$08,$70,$F7,$08,$70,$00,
    $00,$00,$00,$00,$00,$0F,$87,$F7,$7F,$70,$00,$00,$00,$00,$00,$00,$0F,$FF,
    $FF,$FF,$70,$00,$00,$00,$00,$00,$00,$00,$7F,$07,$F2,$00,$00,$00,$00,$00,
    $00,$00,$00,$7F,$78,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F0,$00,
    $00,$00,$00,$00,$00,$07,$F8,$FF,$FF,$F8,$88,$00,$00,$00,$07,$00,$78,$FF,
    $FF,$FF,$FF,$FF,$70,$07,$00,$0F,$70,$FF,$FF,$FF,$FF,$FF,$FF,$F7,$0F,$70,
    $00,$7F,$F7,$0F,$FF,$FF,$FF,$70,$FF,$80,$00,$00,$78,$87,$0F,$FF,$FF,$FF,
    $70,$78,$70,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$70,$00,$00,$00,$00,$00,$00,
    $00,$7F,$FF,$F4,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$88,$85,$00,$00,$00,
    $00,$00,$00,$00,$58,$DD,$DD,$DD,$50,$00,$00,$00,$00,$78,$00,$07,$DD,$DD,
    $DD,$50,$07,$80,$00,$00,$7F,$77,$78,$8D,$DD,$88,$77,$78,$F0,$00,$00,$7F,
    $FF,$FF,$8D,$DD,$8F,$FF,$FF,$80,$00,$00,$00,$07,$FF,$F8,$DD,$8F,$FF,$00,
    $00,$00,$00,$00,$02,$77,$75,$55,$77,$77,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$77,$55,$55,$77,$70,$00,$00,$00,
    $00,$00,$7F,$F8,$88,$88,$FF,$80,$00,$00,$00,$07,$FF,$FF,$F8,$DD,$DD,$FF,
    $FF,$F8,$00,$00,$07,$F7,$77,$88,$DD,$DD,$88,$77,$88,$00,$00,$07,$80,$00,
    $88,$DD,$DD,$85,$00,$78,$00,$00,$00,$00,$00,$88,$DD,$DD,$85,$00,$00,$00,
    $00,$00,$00,$00,$58,$F8,$88,$50,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$FF,
    $00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,$FF,$F7,$00,$00,$00,$00,$07,$77,
    $00,$FF,$FF,$FF,$F7,$07,$77,$00,$00,$07,$FF,$70,$FF,$FF,$FF,$F7,$0F,$F8,
    $00,$00,$F7,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$70,$F7,$00,$70,$07,$8F,$FF,$FF,
    $FF,$FF,$F7,$00,$70,$00,$00,$00,$7F,$FF,$FF,$FF,$8F,$80,$00,$00,$00,$00,
    $00,$00,$07,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$00,$07,$F7,$88,$00,$00,
    $00,$00,$00,$00,$00,$00,$08,$F0,$8F,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $FF,$FF,$F7,$00,$00,$00,$00,$00,$00,$00,$F7,$7F,$77,$F7,$00,$00,$00,$00,
    $00,$00,$00,$87,$0F,$70,$87,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$F8,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$77,$77,$00,$00,$00,$00,$E0,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$E0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,
    $00,$00,$00,$00,$00,$00,$00,$00,$87,$7F,$77,$80,$00,$00,$00,$00,$00,$00,
    $00,$F7,$7F,$77,$F7,$00,$00,$00,$00,$00,$00,$02,$FF,$FF,$FF,$F2,$00,$00,
    $00,$00,$00,$00,$00,$28,$80,$88,$20,$00,$00,$00,$00,$00,$00,$00,$08,$F0,
    $88,$00,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$00,$00,$00,$00,$00,$00,
    $00,$78,$8F,$FF,$FF,$88,$70,$00,$00,$00,$20,$00,$8F,$FF,$FF,$FF,$FF,$80,
    $00,$20,$00,$F7,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$00,$F2,$00,$07,$FF,$77,$FF,
    $FF,$FF,$F7,$7F,$F8,$00,$00,$07,$88,$00,$FF,$FF,$FF,$F2,$08,$87,$00,$00,
    $00,$00,$00,$FF,$FF,$FF,$F7,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$40,
    $00,$00,$00,$00,$00,$00,$00,$08,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$05,
    $8D,$DD,$D8,$84,$00,$00,$00,$00,$07,$80,$05,$8D,$DD,$D8,$80,$00,$78,$00,
    $00,$08,$F7,$77,$8D,$DD,$D8,$87,$77,$88,$00,$00,$08,$FF,$FF,$F8,$DD,$D8,
    $FF,$FF,$F8,$00,$00,$00,$00,$8F,$F8,$8D,$D8,$FF,$80,$00,$00,$00,$00,$00,
    $00,$00,$02,$F0,$00,$00,$00,$00,$00,$07,$77,$00,$00,$77,$70,$00,$00,$00,
    $00,$00,$7F,$F8,$00,$00,$88,$00,$00,$00,$00,$00,$00,$2F,$70,$00,$00,$8F,
    $F0,$00,$00,$00,$00,$07,$7F,$20,$00,$00,$78,$F7,$70,$00,$00,$00,$08,$FF,
    $50,$00,$00,$07,$FF,$80,$00,$00,$00,$08,$FF,$87,$70,$0F,$FF,$FF,$80,$07,
    $FF,$80,$08,$F8,$D8,$87,$8F,$FF,$FF,$87,$78,$F7,$77,$07,$8D,$DD,$8F,$FF,
    $FF,$FF,$FF,$FF,$F0,$7F,$0D,$DD,$DD,$DF,$FF,$FF,$FF,$FF,$07,$FF,$FF,$0D,
    $8D,$DD,$DF,$FF,$FF,$FF,$FF,$78,$F7,$8F,$07,$88,$88,$8F,$FF,$FF,$FF,$FF,
    $FF,$F0,$7F,$08,$FF,$88,$80,$5F,$FF,$FF,$80,$07,$FF,$80,$08,$FF,$75,$50,
    $07,$77,$FF,$80,$00,$77,$70,$08,$FF,$50,$00,$00,$07,$FF,$70,$00,$00,$00,
    $00,$7F,$00,$00,$00,$8F,$F2,$00,$00,$00,$00,$00,$7F,$87,$00,$00,$8F,$70,
    $00,$00,$00,$00,$00,$0F,$F8,$00,$00,$88,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$70,$00,$00,$00,
    $00,$00,$00,$02,$88,$77,$57,$78,$88,$00,$00,$00,$00,$00,$07,$FF,$F8,$88,
    $8F,$FF,$70,$00,$00,$00,$7F,$FF,$FF,$FD,$DD,$DF,$FF,$FF,$F0,$00,$00,$7F,
    $72,$78,$8D,$DD,$D8,$72,$07,$F0,$00,$00,$78,$00,$07,$8D,$DD,$D8,$50,$07,
    $80,$00,$00,$00,$00,$08,$8D,$DD,$D8,$50,$00,$00,$00,$00,$00,$00,$00,$7F,
    $FF,$F0,$00,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F7,$00,$00,$00,$00,$00,
    $00,$00,$0F,$FF,$FF,$FF,$70,$00,$00,$00,$00,$78,$87,$08,$FF,$FF,$FF,$70,
    $88,$80,$00,$00,$78,$F8,$7F,$FF,$FF,$FF,$87,$FF,$87,$00,$0F,$80,$8F,$FF,
    $FF,$FF,$FF,$FF,$F7,$0F,$70,$00,$00,$07,$FF,$FF,$FF,$FF,$FF,$70,$00,$00,
    $00,$00,$07,$88,$8F,$FF,$F8,$88,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F0,
    $00,$00,$00,$00,$00,$00,$00,$00,$7F,$07,$F0,$00,$00,$00,$00,$00,$00,$00,
    $07,$7F,$77,$F7,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$FF,$FF,$70,$00,$00,
    $00,$00,$00,$00,$0F,$80,$F8,$0F,$70,$00,$00,$00,$00,$00,$00,$07,$77,$F8,
    $77,$70,$00,$00,$00,$00,$00,$00,$00,$7F,$FF,$F0,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$77,$70,$00,$07,$77,$00,$00,$00,$00,$00,$00,$00,$0F,$70,
    $00,$0F,$FF,$00,$00,$00,$00,$00,$00,$07,$FF,$70,$00,$00,$7F,$00,$00,$00,
    $00,$00,$00,$78,$F7,$00,$00,$00,$7F,$82,$00,$00,$00,$00,$00,$FF,$F0,$00,
    $00,$00,$7F,$F7,$00,$00,$FF,$F0,$00,$FF,$FF,$FF,$05,$88,$FF,$F7,$00,$78,
    $78,$F8,$78,$FF,$FF,$FF,$78,$88,$88,$87,$00,$7F,$07,$FF,$FF,$FF,$FF,$FF,
    $F8,$8D,$DD,$D5,$00,$7F,$FF,$F0,$7F,$FF,$FF,$FF,$F8,$DD,$DD,$D5,$00,$7F,
    $78,$F8,$8F,$FF,$FF,$FF,$F8,$DD,$DD,$85,$00,$78,$07,$FF,$88,$FF,$FF,$FF,
    $88,$8D,$D8,$85,$00,$00,$FF,$F0,$00,$FF,$FF,$FF,$07,$88,$FF,$F7,$00,$00,
    $77,$70,$00,$FF,$F7,$77,$05,$55,$8F,$F7,$00,$00,$00,$00,$00,$8F,$F0,$00,
    $00,$00,$7F,$87,$00,$00,$00,$00,$00,$07,$FF,$70,$00,$00,$7F,$00,$00,$00,
    $00,$00,$00,$00,$7F,$70,$00,$08,$FF,$00,$00,$00,$00,$00,$00,$00,$08,$70,
    $00,$08,$88,$00,$00,$00,$00,$00,$00,$07,$F0,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$20,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$88,$88,$20,$00,$00,$00,$00,$00,$00,$00,
    $07,$8F,$F8,$70,$00,$00,$00,$00,$00,$00,$00,$7F,$07,$80,$8F,$00,$00,$00,
    $00,$00,$00,$00,$7F,$8F,$F8,$FF,$00,$00,$00,$00,$00,$00,$00,$78,$F8,$8F,
    $87,$00,$00,$00,$00,$00,$00,$00,$00,$F7,$0F,$70,$00,$00,$00,$00,$00,$00,
    $00,$00,$F8,$8F,$70,$00,$00,$00,$00,$00,$00,$07,$77,$FF,$FF,$77,$70,$00,
    $00,$00,$00,$00,$0F,$FF,$FF,$FF,$FF,$F7,$00,$00,$00,$78,$07,$FF,$FF,$FF,
    $FF,$FF,$FF,$80,$78,$00,$78,$78,$F7,$8F,$FF,$FF,$FF,$7F,$F7,$77,$00,$00,
    $FF,$80,$7F,$FF,$FF,$F8,$07,$FF,$70,$00,$00,$00,$00,$8F,$FF,$FF,$FF,$00,
    $00,$00,$00,$00,$00,$00,$78,$FF,$FF,$87,$00,$00,$00,$00,$00,$00,$00,$00,
    $FF,$FF,$70,$00,$00,$00,$00,$00,$00,$00,$7D,$8D,$DD,$D7,$00,$00,$00,$00,
    $00,$70,$00,$7D,$DD,$DD,$D7,$00,$07,$00,$00,$00,$F7,$00,$78,$8D,$DD,$D7,
    $00,$0F,$70,$00,$00,$FF,$FF,$FF,$8D,$DD,$8F,$FF,$FF,$70,$00,$00,$77,$7F,
    $FF,$8D,$D8,$FF,$F8,$77,$00,$00,$00,$00,$0F,$FF,$8D,$D8,$FF,$F7,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$0E,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,$EE,
    $E0,$00,$00,$00,$00,$00,$08,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$88,$88,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$DD,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,
    $DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,
    $DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$88,$88,$88,
    $DD,$DD,$88,$88,$88,$8F,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$88,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$8F,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$88,$88,$88,
    $DD,$DD,$88,$88,$88,$8F,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$F8,$DD,$DD,$8F,$FF,$F8,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,
    $DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$F8,$DD,$88,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,
    $DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$F8,$DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$88,$88,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$88,$88,$88,$88,
    $8F,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$70,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$27,$55,$77,$77,$77,$D7,$77,$75,$55,$08,$FF,$F8,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$00,$00,$57,$77,$D7,$7D,$77,
    $75,$00,$07,$8F,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$70,$07,
    $88,$50,$00,$77,$77,$77,$58,$87,$00,$0F,$F8,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$F8,$77,$85,$55,$00,$77,$77,$77,$77,$05,$55,$77,$78,$FF,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$88,$88,$77,$74,$00,$07,$77,$77,$77,$77,
    $70,$00,$77,$78,$88,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$08,$50,$00,
    $77,$77,$77,$77,$77,$77,$77,$70,$00,$58,$00,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$70,$05,$70,$00,$07,$77,$77,$77,$77,$77,$77,$77,$77,$70,$00,$77,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$70,$07,$70,$00,$77,$77,$77,$77,$77,$77,$77,
    $77,$77,$77,$00,$57,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$70,$85,$00,$70,$77,
    $77,$77,$00,$00,$00,$07,$77,$77,$77,$77,$00,$00,$0F,$FF,$FF,$FF,$FF,$FF,
    $FF,$70,$85,$07,$77,$77,$77,$77,$07,$77,$77,$07,$77,$77,$77,$77,$77,$00,
    $0F,$FF,$FF,$FF,$FF,$FF,$FF,$75,$74,$07,$77,$77,$77,$55,$58,$88,$88,$55,
    $00,$77,$77,$77,$77,$00,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$F7,$00,$77,$77,$77,
    $77,$58,$8F,$FF,$FF,$88,$70,$77,$77,$77,$77,$00,$00,$00,$00,$00,$00,$07,
    $F0,$78,$77,$77,$77,$77,$57,$8F,$FF,$FF,$FF,$FF,$F7,$00,$77,$77,$77,$00,
    $00,$00,$00,$00,$00,$07,$F0,$58,$77,$77,$77,$77,$58,$FF,$FF,$FF,$FF,$FF,
    $F8,$40,$77,$77,$77,$00,$00,$00,$00,$00,$00,$07,$F0,$58,$77,$77,$77,$77,
    $57,$FF,$FF,$FF,$FF,$FF,$F8,$50,$77,$77,$77,$00,$00,$00,$00,$00,$00,$07,
    $F0,$57,$77,$77,$77,$77,$58,$8F,$FF,$FF,$FF,$FF,$F8,$50,$77,$77,$77,$00,
    $00,$00,$00,$00,$00,$07,$70,$78,$77,$77,$77,$70,$07,$8F,$FF,$FF,$FF,$FF,
    $87,$00,$77,$77,$77,$00,$00,$00,$00,$00,$00,$00,$00,$77,$00,$77,$77,$77,
    $00,$58,$7F,$FF,$FF,$88,$70,$00,$77,$77,$77,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$75,$07,$77,$77,$77,$00,$07,$88,$88,$00,$07,$07,$77,$77,$77,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$85,$07,$77,$77,$77,$77,$05,$55,$55,$00,
    $07,$77,$77,$77,$77,$00,$00,$00,$00,$00,$00,$00,$00,$00,$85,$00,$77,$77,
    $77,$77,$77,$00,$00,$77,$77,$77,$77,$77,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$07,$70,$07,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$55,$00,$77,$77,$77,$77,$77,$77,$77,
    $77,$77,$00,$05,$57,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$50,$77,
    $77,$77,$77,$77,$77,$77,$77,$77,$00,$58,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$08,$88,$85,$00,$77,$77,$77,$77,$77,$77,$00,$88,$88,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$55,$55,$55,$00,$77,$77,$77,$77,
    $77,$55,$55,$55,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,
    $88,$50,$00,$00,$00,$00,$58,$87,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$57,$77,$77,$77,$87,$70,$00,$00,$00,$00,$00,
    $77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$88,$88,$88,$88,$88,
    $87,$77,$77,$77,$77,$00,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$77,$77,
    $00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$00,$00,$00,$00,$00,$00,$00,$F7,
    $0F,$70,$F7,$00,$00,$00,$00,$00,$00,$F8,$7F,$87,$F7,$00,$00,$00,$00,$00,
    $00,$8F,$FF,$FF,$F7,$00,$00,$00,$00,$00,$00,$07,$F0,$7F,$00,$00,$00,$00,
    $00,$00,$00,$07,$F7,$8F,$00,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$00,$00,
    $00,$00,$00,$00,$7F,$FF,$FF,$FF,$FF,$F0,$00,$00,$77,$07,$8F,$FF,$FF,$FF,
    $FF,$F8,$00,$77,$87,$0F,$F8,$FF,$FF,$FF,$FF,$8F,$70,$F7,$07,$FF,$70,$FF,
    $FF,$FF,$F7,$0F,$FF,$00,$00,$77,$00,$FF,$FF,$FF,$F7,$07,$77,$00,$00,$00,
    $00,$8F,$FF,$FF,$F7,$00,$00,$00,$00,$00,$00,$07,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$00,$58,$88,$88,$75,$00,$00,$00,$00,$00,$00,$88,$DD,$DD,$85,$00,
    $00,$00,$07,$F0,$00,$D8,$DD,$DD,$85,$00,$7F,$00,$07,$F8,$88,$F8,$DD,$DD,
    $F8,$88,$FF,$00,$07,$88,$FF,$FF,$DD,$DD,$FF,$F8,$88,$00,$00,$00,$7F,$F8,
    $88,$88,$FF,$F0,$00,$00,$00,$00,$07,$55,$55,$55,$77,$20,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$77,$77,$77,$77,$87,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$87,
    $77,$77,$77,$77,$70,$00,$00,$00,$00,$05,$55,$DD,$DD,$DD,$DD,$DD,$F8,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$FD,
    $DD,$DD,$DD,$DD,$D5,$55,$00,$00,$00,$0D,$DD,$DD,$DD,$DD,$DD,$DD,$D7,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$8D,
    $DD,$DD,$DD,$DD,$DD,$D8,$50,$00,$77,$7D,$DD,$DD,$DD,$DD,$DD,$DD,$DD,$D0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$78,$8D,
    $8D,$DD,$DD,$DD,$DD,$DD,$D7,$70,$77,$7D,$DD,$D8,$88,$88,$88,$88,$DD,$D0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7D,$7D,
    $88,$88,$88,$88,$DD,$DD,$D7,$70,$00,$00,$00,$08,$FF,$FF,$FF,$88,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,
    $88,$FF,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$08,$FF,$FF,$FF,$FF,$88,$80,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$88,$8F,
    $FF,$FF,$FF,$F8,$00,$00,$00,$00,$00,$00,$00,$07,$8F,$FF,$FF,$FF,$88,$80,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$88,$8F,
    $FF,$FF,$FF,$87,$00,$00,$00,$00,$00,$00,$00,$00,$0F,$FF,$FF,$FF,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0F,
    $FF,$FF,$FF,$70,$00,$00,$00,$00,$00,$00,$00,$00,$00,$8F,$FF,$80,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $8F,$FF,$80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$8F,$FF,$82,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $8F,$FF,$82,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6E,$EE,$EE,$E8,$60,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0E,
    $EE,$EE,$E8,$60,$00,$00,$00,$00,$00,$00,$00,$07,$7E,$EE,$EE,$E8,$87,$80,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$77,$8E,
    $EE,$EE,$E8,$87,$00,$00,$00,$00,$00,$00,$00,$0E,$8E,$EE,$EE,$EE,$E8,$E6,
    $62,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$06,$66,$E8,$EE,
    $EE,$EE,$EE,$E7,$00,$00,$00,$00,$00,$00,$00,$06,$8E,$EE,$EE,$EE,$EE,$EE,
    $8F,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$8E,$EE,$EE,
    $EE,$EE,$EE,$E7,$00,$00,$00,$00,$00,$00,$00,$08,$8E,$EE,$EE,$EE,$EE,$E8,
    $88,$8D,$D0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$7D,$D8,$8E,$EE,$EE,
    $EE,$EE,$EE,$87,$00,$00,$00,$00,$00,$00,$00,$06,$8E,$EE,$EE,$EE,$EE,$E6,
    $88,$8D,$D5,$50,$57,$77,$77,$77,$77,$77,$77,$77,$77,$70,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$07,$77,$77,$77,$77,$75,$45,$8D,$88,$86,$EE,$EE,
    $EE,$EE,$EE,$E7,$00,$00,$00,$00,$00,$00,$00,$00,$2E,$EE,$EE,$EE,$EE,$E0,
    $2F,$8D,$DD,$D8,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$F8,$DD,$D7,$8F,$70,$8E,$EE,
    $EE,$EE,$E8,$60,$00,$00,$00,$00,$00,$00,$00,$00,$08,$EE,$EE,$EE,$EE,$E0,
    $04,$05,$DD,$D8,$50,$0F,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$00,$58,$8D,$D5,$50,$00,$8E,$EE,
    $EE,$EE,$E8,$60,$00,$00,$00,$00,$00,$00,$00,$06,$6E,$EE,$E8,$EE,$E8,$60,
    $00,$00,$77,$77,$00,$07,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,
    $77,$77,$77,$77,$77,$78,$87,$88,$88,$87,$00,$07,$77,$70,$00,$00,$7E,$8E,
    $EE,$EE,$E8,$62,$00,$00,$00,$00,$00,$00,$00,$07,$8E,$E8,$EE,$E8,$E7,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$06,$8E,
    $E8,$8E,$E8,$88,$00,$00,$00,$00,$00,$00,$00,$07,$88,$88,$8D,$DD,$87,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$8D,
    $8D,$DD,$DD,$87,$00,$00,$00,$00,$00,$00,$00,$0D,$88,$88,$8D,$DD,$D7,$50,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$8D,
    $DD,$DD,$DD,$D7,$00,$00,$00,$00,$00,$00,$00,$07,$8D,$DD,$DD,$DD,$DD,$D0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$8D,$DD,
    $DD,$DD,$DD,$D7,$00,$00,$00,$00,$00,$00,$00,$00,$5D,$DD,$DD,$DD,$DD,$D0,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$8D,$DD,
    $DD,$DD,$DD,$50,$00,$00,$00,$00,$00,$00,$00,$00,$4D,$DD,$DD,$DD,$DD,$D5,
    $50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$DD,$DD,
    $DD,$DD,$D8,$50,$00,$00,$00,$00,$00,$00,$00,$00,$4D,$DD,$DD,$DD,$DD,$D8,
    $70,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$7D,$DD,$DD,
    $DD,$DD,$DD,$50,$00,$00,$00,$00,$00,$00,$00,$05,$DD,$DD,$80,$58,$DD,$D8,
    $50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5D,$DD,$D8,
    $55,$8D,$DD,$D7,$00,$00,$00,$00,$00,$00,$00,$5D,$8D,$DD,$50,$05,$DD,$DD,
    $D5,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$7D,$DD,$D5,
    $50,$5D,$DD,$D8,$50,$00,$00,$00,$00,$00,$05,$8D,$DD,$D7,$00,$00,$7D,$DD,
    $D8,$50,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$5D,$DD,$D8,$D0,
    $00,$05,$8D,$DD,$D5,$00,$00,$00,$00,$00,$78,$8D,$DD,$D7,$00,$00,$7D,$DD,
    $D8,$87,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$05,$7D,$DD,$DD,$D0,
    $00,$05,$DD,$DD,$D8,$70,$00,$00,$77,$77,$88,$88,$88,$88,$77,$77,$88,$88,
    $88,$88,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,
    $77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$77,$78,$88,$88,$88,$87,
    $77,$78,$88,$88,$88,$87,$77,$77,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF);


{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL (demande 199)                                                 }
{ ==================================================================== }

Var
  SndBuf : Array[0..59999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  SndCount : Array[0..NSnd - 1] Of LongInt;    { sons demandes (essais) }
  NSndBuf, SoundOn, FireOn, MdmFn, NoiseR, LpPrev, SndTick, SndDrop, CrackR, CrackT : LongInt;
  SAcc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  SAccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays, LiveFresh : LongInt;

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
  SAccLen := SndRate * Ms Div 1000;
  If SAccLen > AccMax Then SAccLen := AccMax;
  For K := 0 To SAccLen - 1 Do SAcc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 note percussive (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif (crepitement), 4 bruit filtre percussif (choc sourd) }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100;
  For K := 0 To Len - 1 Do
  Begin
    I := St + K;
    If I >= SAccLen Then Break;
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
    If Kind >= 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
      If Kind >= 3 Then
      Begin
        { filtre passe-bas (moyenne glissante) : bruit plus doux }
        LpPrev := (LpPrev * 3 + V * 2) Div 4;
        V := LpPrev;
      End;
    End
    Else V := Tri(Ph, Vol);
    SAcc[I] := SAcc[I] + V * Env Div 255;
  End;
End;

{ l'accumulateur devient le son N (8 bits non signes) }
Procedure AccBake(N : LongInt);
Var K, V : LongInt;
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
  If NSndBuf + SAccLen > SizeOf(SndBuf) Then Exit;
  For K := 0 To SAccLen - 1 Do
  Begin
    V := SAcc[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    SndBuf[NSndBuf + K] := 128 + V;
  End;
  SndLen[N] := SAccLen;
  NSndBuf := NSndBuf + SAccLen;
End;

Procedure MakeSounds;
Const
  BounceHz : Array[0..2] Of LongInt = (196, 294, 440);   { sol, re, la : plus aigu a chaque rebond }
Var K, F : LongInt;
Begin
  NSndBuf := 0; NoiseR := 199; LpPrev := 0;
  { rebonds sur la toile : choc sourd de la toile tendue et "boing" qui monte }
  For K := 0 To 2 Do
  Begin
    F := BounceHz[K];
    AccClear(200);
    AccTone(0, 45, 0, 0, 45, 4);
    AccTone(0, 190, F, 2 * F, 72, 0);
    AccTone(0, 120, 2 * F, 3 * F, 18, 0);
    AccBake(SN_BOUNCE + K);
  End;
  { bebe dans l'ambulance : deux notes claires (sol, do) et leur octave }
  AccClear(330);
  AccTone(0, 140, 784, 784, 60, 0);
  AccTone(0, 100, 1568, 1568, 18, 0);
  AccTone(110, 210, 1047, 1047, 65, 0);
  AccTone(110, 150, 2093, 2093, 18, 0);
  AccBake(SN_SAVED);
  { bebe manque : un sifflement qui tombe, puis un choc mou }
  AccClear(470);
  AccTone(0, 280, 900, 240, 45, 1);
  AccTone(270, 160, 0, 0, 110, 4);
  AccTone(270, 190, 95, 55, 70, 0);
  AccBake(SN_MISS);
  { pas d'un pompier : petit bruit sourd }
  AccClear(55);
  AccTone(0, 45, 0, 0, 55, 4);
  AccTone(0, 50, 120, 80, 40, 0);
  AccBake(SN_STEP);
  { feu : trois petits craquements (joues tres bas) }
  AccClear(130);
  AccTone(0, 9, 0, 0, 90, 2);
  AccTone(38, 6, 0, 0, 60, 2);
  AccTone(84, 11, 0, 0, 75, 2);
  AccTone(84, 40, 0, 0, 30, 4);
  AccBake(SN_FIRE);
  { vague finie : sirene courte (deux tons, comme une ambulance) }
  AccClear(720);
  For K := 0 To 3 Do
    If K Mod 2 = 0 Then AccTone(K * 175, 175, 932, 932, 55, 1)
    Else AccTone(K * 175, 175, 698, 698, 55, 1);
  AccBake(SN_WAVE);
  { vie perdue : deux notes qui descendent }
  AccClear(560);
  AccTone(0, 210, 392, 392, 62, 1);
  AccTone(220, 330, 311, 311, 62, 1);
  AccBake(SN_LIFE);
  { partie finie : quatre notes qui descendent, la derniere tenue }
  AccClear(1300);
  AccTone(0, 210, 466, 466, 65, 1);
  AccTone(220, 210, 392, 392, 65, 1);
  AccTone(440, 210, 311, 311, 65, 1);
  AccTone(660, 620, 233, 233, 70, 1);
  AccTone(660, 620, 117, 117, 30, 1);
  AccBake(SN_OVER);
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
  LiveNow := LiveTicks * TimerMs * SndRate Div 1000;
End;

{ place le son N dans le melange, DelayMs apres maintenant, au volume
  Vol (256 : plein) ; SndFlush le fait entendre. Les sons ordinaires
  (rebonds, ambulance, pas, feu) sont limites a SndMaxTick par tic ; ceux
  du bebe manque, de la vie perdue, de la fin et de la vague passent
  toujours }
Procedure SndAt(N, DelayMs, Vol : LongInt);
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  Inc(SndCount[N]);
  If (N <> SN_MISS) And (N <> SN_LIFE) And (N <> SN_OVER) And (N <> SN_WAVE) Then
  Begin
    If SndTick >= SndMaxTick Then
    Begin
      Inc(SndDrop);
      Exit;
    End;
    Inc(SndTick);
  End;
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

{ apres une touche : tout de suite si rien ne jouait, sinon au tic
  suivant (50 ms au plus) }
Procedure SndKick;
Begin
  If (LivePend <> 0) And (LiveFresh <> 0) Then SndFlush;
End;

{ sons coupes ou absents : le bip d'avant pour un bebe manque }
Function Mute : Boolean;
Begin
  Mute := (TestMode = 0) And ((SoundOn = 0) Or (MdmFn = 0));
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la (demande 199)     }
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
  Inc(NRumble);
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
{ Image en memoire (indices de palette, lignes de bas en haut)          }
{ ==================================================================== }

Procedure SetPal(I, R, G, B : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, B); WrB(A + 1, G); WrB(A + 2, R);
End;

{ 0 a 15 : les 16 couleurs du prototype (le magenta devient rouge brique) ;
  16 a 31 : les memes pour les flammes (orange et jaune) ; 32 a 39 : ciel ;
  40 a 45 : chaussee et etoiles }
Procedure InitBmi;
Const
  Ega : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $961E14, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $EB3C28, $FFFF55, $FFFFFF);
Var I, C : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 15 Do
  Begin
    C := Ega[I];
    SetPal(I, (C Shr 16) And 255, (C Shr 8) And 255, C And 255);
    SetPal(16 + I, (C Shr 16) And 255, (C Shr 8) And 255, C And 255);
  End;
  SetPal(16 + 13, 255, 170, 0); SetPal(16 + 5, 230, 70, 0); SetPal(16 + 8, 190, 40, 0);
  SetPal(16 + 7, 255, 225, 80); SetPal(16 + 15, 255, 250, 200);
  For I := 0 To 7 Do SetPal(32 + I, 8 + I * 5, 12 + I * 2, 40 + I * 4);
  SetPal(40, 64, 64, 72); SetPal(41, 210, 210, 200); SetPal(42, 120, 120, 128); SetPal(43, 90, 90, 100);
  SetPal(44, 235, 235, 255); SetPal(45, 120, 120, 170);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

{ image K du prototype en (X, Y) ; Add : decalage de palette ; Mirror : retournee }
Procedure DrawSpr(K, X, Y, Add : LongInt; Mirror : Boolean);
Var I, J, P, B, W, C, Xp : LongInt;
Begin
  P := SprOff[K]; W := SprW[K];
  For J := 0 To SprH[K] - 1 Do
    For I := 0 To W Div 2 - 1 Do
    Begin
      B := SprD[P];
      Inc(P);
      If B <> 0 Then
      Begin
        C := B Shr 4;
        If Mirror Then Xp := X + W - 1 - I * 2 Else Xp := X + I * 2;
        If C <> 0 Then Pix(Xp, Y + J, C + Add);
        C := B And 15;
        If Mirror Then Xp := X + W - 2 - I * 2 Else Xp := X + I * 2 + 1;
        If C <> 0 Then Pix(Xp, Y + J, C + Add);
      End;
    End;
End;

{ fond : ciel etoile, chaussee, immeuble, ambulance }
Procedure MakeBg;
Var X, Y, K, S : LongInt;
Begin
  For Y := 0 To 295 Do
  Begin
    K := 32 + (Y * 8) Div 296;
    For X := 0 To BW - 1 Do Fb[(BH - 1 - Y) * BW + X] := K;
  End;
  S := 12345;
  For K := 0 To 69 Do
  Begin
    S := (S * 1103515245 + 12345) And $7FFFFFFF;
    X := 50 + (S Shr 8) Mod 420;
    S := (S * 1103515245 + 12345) And $7FFFFFFF;
    Y := 30 + (S Shr 8) Mod 150;
    If K Mod 3 = 0 Then Pix(X, Y, 44) Else Pix(X, Y, 45);
  End;
  For X := 0 To BW - 1 Do
  Begin
    Pix(X, 295, 7);
    Pix(X, 296, 42); Pix(X, 297, 42);
    For Y := 298 To BH - 1 Do Pix(X, Y, 40);
    Pix(X, BH - 1, 43);
    If (X Mod 32) < 18 Then
    Begin
      Pix(X, 304, 41); Pix(X, 305, 41);
    End;
  End;
  DrawSpr(1, SprX[1], SprY[1], 0, False);
  DrawSpr(28, SprX[28], SprY[28], 0, False);
  Move(Fb, Bg, SizeOf(Fb));
End;

Function FireX(P : LongInt) : LongInt;
Begin
  Case P Of
    0 : FireX := 45;
    1 : FireX := 180;
  Else
    FireX := 313;
  End;
End;

Function LifeX(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : LifeX := 127;
    1 : LifeX := 152;
  Else
    LifeX := 179;
  End;
End;

Var
  MissPos : LongInt;

Procedure Render;
Var K : LongInt;
Begin
  Move(Bg, Fb, SizeOf(Fb));
  DrawSpr(0, 0, 0, 16, Flip <> 0);
  For K := 0 To Lives - 1 Do DrawSpr(29, LifeX(K), 0, 0, False);
  For K := 0 To NSlot - 1 Do
    If (BabyI[K] >= 1) And (BabyI[K] <= 26) Then DrawSpr(BabyI[K] + 1, SprX[BabyI[K] + 1], SprY[BabyI[K] + 1], 0, False);
  If MissPos > 0 Then DrawSpr(MissPos + 1, SprX[MissPos + 1], SprY[MissPos + 1], 0, False);
  DrawSpr(30, FireX(FirePlace), 260, 0, False);
End;

{ --- rectangles a recopier a l'ecran --- }
Procedure AddDirty(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If NDirty >= MaxDirty Then
  Begin
    NDirty := 1;
    DX1[0] := 0; DY1[0] := 0; DX2[0] := BW - 1; DY2[0] := BH - 1;
    Exit;
  End;
  DX1[NDirty] := X1; DY1[NDirty] := Y1; DX2[NDirty] := X2; DY2[NDirty] := Y2;
  Inc(NDirty);
End;

Procedure DirtySpr(K, X, Y : LongInt);
Begin
  AddDirty(X, Y, X + SprW[K] - 1, Y + SprH[K] - 1);
End;

Procedure DirtyBaby(P : LongInt);
Begin
  If (P >= 1) And (P <= 26) Then DirtySpr(P + 1, SprX[P + 1], SprY[P + 1]);
End;

Procedure DirtyAll;
Begin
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
{ Dessin de la fenetre (Y vers le bas)                                  }
{ ==================================================================== }

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawCounters;
Var S : String;
Begin
  FBar(PnX + 2, 62, PnX + PW - 3, 96, CLR_WHITE);
  S := IStr(Score);
  BigText(PnX + PW - 8 - Length(S) * 16, 63, S, CLR_DARKRED, CLR_WHITE);
  FBar(PnX, 104, PnX + PW - 1, 176, CLR_PALEGRAY);
  OutTxt(PnX, 104, 'Vague : ' + IStr(Wave), CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, 122, 'B' + Chr(130) + 'b' + Chr(130) + 's : ' + IStr(NSlot - WaveLeft) + ' / ' + IStr(NSlot),
         CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, 140, 'Vies : ' + IStr(Lives), CLR_BLACK, CLR_PALEGRAY);
  If Best > 0 Then OutTxt(PnX, 158, 'Record : ' + IStr(Best), CLR_DARKGREEN, CLR_PALEGRAY);
End;

Procedure DrawPanel;
Begin
  BigText(PnX + (PW - 4 * 16) Div 2, 6, 'BABY', CLR_DARKRED, CLR_PALEGRAY);
  OutTxt(PnX, 40, 'Pointage', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, 58, PnX + PW - 1, 100, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, 59, PnX + PW - 2, 99, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, 60, PnX + PW - 3, 98, CLR_WHITE);
  DrawCounters;
  Button(PnX, 184, PW, 28, 'Nouvelle partie');
  Button(PnX, 218, PW, 28, 'Pause');
  OutTxt(PnX, 256, Chr(27) + ' ' + Chr(26) + ' : pompiers', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 272, '1 2 3 : place', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 288, 'P : pause', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, 304, 'D : d' + Chr(130) + 'mo', CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  { demonstration : la barre d'etat la rappelle }
  If Demo <> 0 Then OutTxt(8, CH - 19, 'D' + Chr(130) + 'monstration : les pompiers jouent seuls. Clic ou touche : ' +
                           'arr' + Chr(136) + 'ter.', CLR_DARKBLUE, CLR_PALEGRAY)
  Else OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

{ message au milieu de la scene (pause, bebe perdu, vague, fin) }
Procedure DrawBanner;
Var W, X, Y : LongInt;
Begin
  If State = 0 Then Exit;
  W := Length(Banner1) * 16;
  If Length(Banner2) * 8 > W Then W := Length(Banner2) * 8;
  W := W + 40;
  X := OX + (BW - W) Div 2; Y := OY + 96;
  FBar(X, Y, X + W - 1, Y + 75, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + 75, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + 74, CLR_PALEGRAY, CLR_DARKGRAY);
  FBar(X + 2, Y + 2, X + W - 3, Y + 20, CLR_DARKBLUE);
  OutTxt(X + (W - 4 * 8) Div 2, Y + 3, 'Baby', CLR_WHITE, CLR_DARKBLUE);
  If State = 2 Then BigText(X + (W - Length(Banner1) * 16) Div 2, Y + 24, Banner1, CLR_DARKRED, CLR_PALEGRAY)
  Else BigText(X + (W - Length(Banner1) * 16) Div 2, Y + 24, Banner1, CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(X + (W - Length(Banner2) * 8) Div 2, Y + 56, Banner2, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  Render;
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

{ recopie les rectangles changes, puis les compteurs et la barre d'etat }
Procedure FlushScr(Counters : Boolean);
Var K : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If NDirty > 0 Then
  Begin
    Render;
    For K := 0 To NDirty - 1 Do BlitRect(Hps, DX1[K], DY1[K], DX2[K], DY2[K]);
    NDirty := 0;
  End;
  DrawBanner;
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
Begin
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_FIRE, FireOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  SetMark(CM_PAD1, PadIdx = 0); SetMark(CM_PAD2, PadIdx = 1);
  SetMark(CM_PAD3, PadIdx = 2); SetMark(CM_PAD4, PadIdx = 3);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Baby - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Baby'));
End;

Function TickMs : LongInt;
Var T : LongInt;
Begin
  T := 150 - (Wave - 1) * 8;
  If T < 80 Then T := 80;
  TickMs := T;
End;

Function SpawnRange : LongInt;
Var T : LongInt;
Begin
  T := 1200 - (Wave - 1) * 100;
  If T < 250 Then T := 250;
  SpawnRange := T;
End;

Procedure ClearBabies;
Var K : LongInt;
Begin
  For K := 0 To NSlot - 1 Do BabyI[K] := 0;
  Wait := 0;
  DemoKey := -1; DemoMiss := 0;
End;

Procedure ShowBanner(St : LongInt; S1, S2 : String);
Begin
  State := St; Banner1 := S1; Banner2 := S2;
  { demonstration : le message se ferme seul }
  If Demo <> 0 Then Banner2 := 'D' + Chr(130) + 'monstration';
  DemoWait := 0;
  Redraw;
End;

Procedure NewGame;
Begin
  Score := 0; Wave := 1; WaveLeft := NSlot; Lives := 3; Saved := 0; FirePlace := 0; MissPos := 0; Acc := 0;
  ClearBabies;
  Msg := 'Placez la toile des pompiers sous chaque b' + Chr(130) + 'b' + Chr(130) + ' : ' + Chr(27) + ' ' + Chr(26) +
         ', 1 2 3 ou la souris.';
  ShowBanner(1, 'Vague 1', 'Espace ou clic : commencer');
End;

Procedure Resume;
Begin
  If State = 2 Then
  Begin
    NewGame;
    Exit;
  End;
  If State = 0 Then Exit;
  State := 0; MissPos := 0; Acc := 0;
  Msg := 'Vague ' + IStr(Wave) + ' : sauvez les b' + Chr(130) + 'b' + Chr(130) + 's !';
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

{ les pompiers vont a la position P (0 a 2) : un pas par position
  franchie }
Procedure MoveFire(P : LongInt);
Var D, K : LongInt;
Begin
  If (P < 0) Or (P > 2) Or (P = FirePlace) Then Exit;
  D := Abs(P - FirePlace);
  DirtySpr(30, FireX(FirePlace), 260);
  FirePlace := P;
  DirtySpr(30, FireX(FirePlace), 260);
  NSteps := NSteps + D;
  For K := 0 To D - 1 Do SndAt(SN_STEP, K * 70, 150);
  SndKick;
  If State = 0 Then FlushScr(False);
End;

Procedure LoseBaby(P : LongInt);
Begin
  { sans les sons : le bip d'avant }
  If Mute Then Dummy := WinAlarm(HWND_DESKTOP, 1);
  SndAt(SN_MISS, 0, 256);
  Dec(Lives);
  ClearBabies;
  MissPos := P;
  If Lives <= 0 Then
  Begin
    Lives := 0;
    If Score > Best Then Best := Score;
    SndAt(SN_OVER, 430, 256); LastEnd := SN_OVER;
    PadRumble(255, 255, 16);
    Msg := 'Partie termin' + Chr(130) + 'e : ' + IStr(Score) + ' points, ' + IStr(Saved) + ' b' + Chr(130) + 'b' +
           Chr(130) + 's sauv' + Chr(130) + 's (vague ' + IStr(Wave) + ').';
    ShowBanner(2, 'Vous avez perdu !', 'Espace ou F2 : nouvelle partie');
  End
  Else
  Begin
    SndAt(SN_LIFE, 430, 256); LastEnd := SN_LIFE;
    PadRumble(160, 220, 8);
    Msg := 'Vous avez perdu un b' + Chr(130) + 'b' + Chr(130) + ' ! Il reste ' + IStr(Lives) + ' vie(s).';
    ShowBanner(1, 'B' + Chr(130) + 'b' + Chr(130) + ' perdu !', 'Espace ou clic : continuer');
  End;
  SndKick;
End;

{ demonstration : les pompiers vont sous le bebe le plus proche de son
  rebond, d'une position par tic ; a chaque rebond, ils se trompent de
  cote une fois sur 100 environ (vague, en %, au plus 6 %) }
Procedure DemoMove;
Var K, P, B, Need, Dist, BestD, BK, BB, Err : LongInt;
Begin
  BestD := 99; Need := FirePlace; BK := -1; BB := 0;
  For K := 0 To NSlot - 1 Do
  Begin
    P := BabyI[K];
    If (P >= 1) And (P <= 22) Then
    Begin
      If P <= 8 Then
      Begin
        Dist := 8 - P; B := 0;
      End
      Else If P <= 16 Then
      Begin
        Dist := 16 - P; B := 1;
      End
      Else
      Begin
        Dist := 22 - P; B := 2;
      End;
      If Dist < BestD Then
      Begin
        BestD := Dist; Need := B; BK := K; BB := B;
      End;
    End;
  End;
  If (BK >= 0) And (BestD <= 2) Then
  Begin
    { l'erreur se decide une fois par rebond }
    If BK * 4 + BB <> DemoKey Then
    Begin
      DemoKey := BK * 4 + BB;
      Err := Wave;
      If Err > 6 Then Err := 6;
      DemoMiss := 0;
      If (DemoNoErr = 0) And (Rnd(100) < Err) Then
      Begin
        DemoMiss := 1;
        Inc(NDemoErr);
      End;
    End;
    If DemoMiss <> 0 Then
    Begin
      { erreur : ils partent du mauvais cote }
      If Need <> 1 Then Need := 1
      Else If FirePlace = 2 Then Need := 2
      Else Need := 0;
    End;
  End;
  If Need > FirePlace Then MoveFire(FirePlace + 1)
  Else If Need < FirePlace Then MoveFire(FirePlace - 1);
End;

{ un pas du prototype : chaque bebe avance d'une position }
Procedure GameStep;
Var J, I, P : LongInt; Already : Boolean;
Begin
  Inc(GSteps);
  For J := NSlot - 1 DownTo 0 Do
    If (BabyI[J] <> 0) And (BabyI[J] <> B_SAVED) Then
    Begin
      P := BabyI[J];
      If ((P = 8) And (FirePlace <> 0)) Or ((P = 16) And (FirePlace <> 1)) Or ((P = 22) And (FirePlace <> 2)) Then
      Begin
        LoseBaby(P);
        Exit;
      End;
      { rebond sur la toile : plus aigu a chaque rebond }
      If P = 8 Then SndAt(SN_BOUNCE, 0, 256)
      Else If P = 16 Then SndAt(SN_BOUNCE + 1, 0, 256)
      Else If P = 22 Then SndAt(SN_BOUNCE + 2, 0, 256);
      DirtyBaby(P);
      Inc(BabyI[J]);
      DirtyBaby(BabyI[J]);
      If BabyI[J] > 26 Then
      Begin
        BabyI[J] := B_SAVED;
        Score := Score + 25; Inc(Saved);
        SndAt(SN_SAVED, 0, 230);
        Dec(WaveLeft);
        If WaveLeft = 0 Then
        Begin
          Inc(Wave); WaveLeft := NSlot;
          ClearBabies;
          SndAt(SN_WAVE, 280, 256);
          Msg := 'Vague r' + Chr(130) + 'ussie ! ' + IStr(Score) + ' points.';
          ShowBanner(1, 'Vague r' + Chr(130) + 'ussie !', 'Espace ou clic : vague ' + IStr(Wave));
          Exit;
        End;
      End;
    End;
  { un nouveau bebe saute (pas deux a la fois a la fenetre) ; l'attente
    est decomptee une fois par pas (demande 199 : avant, seulement pour
    les places encore libres de la vague, et les derniers bebes d'une
    vague se faisaient attendre plus d'une minute) }
  If Wait > 0 Then Dec(Wait)
  Else
  Begin
    Already := False; J := -1;
    For I := 0 To NSlot - 1 Do
    Begin
      If BabyI[I] = 1 Then Already := True;
      { un bebe en 7, 9 ou 15 rebondirait en meme temps que le nouveau, a
        une autre place : perte inevitable, le saut attend un pas }
      If (BabyI[I] = 7) Or (BabyI[I] = 9) Or (BabyI[I] = 15) Then Already := True;
      If BabyI[I] = 0 Then J := I;
    End;
    If (J >= 0) And Not Already Then
    Begin
      BabyI[J] := 1;
      DirtyBaby(1);
      Wait := Rnd(SpawnRange) Div NSlot;
    End;
  End;
End;

Procedure TimerTick;
Var Chg : Boolean; S0 : LongInt;
Begin
  If State <> 0 Then Exit;
  Inc(Ticks);
  If Ticks Mod 6 = 0 Then
  Begin
    Flip := 1 - Flip;
    DirtySpr(0, 0, 0);
  End;
  Acc := Acc + TimerMs;
  Chg := False;
  S0 := Score;
  While (Acc >= TickMs) And (State = 0) Do
  Begin
    Acc := Acc - TickMs;
    GameStep;
    Chg := True;
  End;
  If State <> 0 Then Exit;
  FlushScr(Chg And (Score <> S0));
End;

{ ==================================================================== }
{ Reglages : BABY.INI, a cote de BABY.EXE (sinon C:\)                   }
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
  IniPath := S + 'BABY.INI';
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
  IniPut('[Baby]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Feu=' + IStr(FireOn));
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
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'FEU' Then FireOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then
  Begin
    If V < 1 Then V := 1;
    If V > 4 Then V := 4;
    PadIdx := V - 1;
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

{ Partie -> Demonstration (D, /AUTO) : les pompiers jouent seuls }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; DemoWait := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
  Resume;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  une nouvelle partie attend le joueur }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ a chaque tic de la demonstration : les pompiers bougent ; un message se
  ferme apres 2 s ; la partie finie, la suivante commence 4 s plus tard }
Procedure DemoTick;
Begin
  If State = 0 Then
  Begin
    DemoMove;
    Exit;
  End;
  Inc(DemoWait);
  If (State = 1) And (DemoWait >= DemoWaitMsg) Then Resume
  Else If (State = 2) And (DemoWait >= DemoWaitGame) Then
  Begin
    NewGame;
    Resume;
  End;
End;

{ feu : un crepitement doux de temps en temps (0,5 a 1,7 s) }
Procedure FireCrackle;
Begin
  If (State <> 0) Or (FireOn = 0) Or (SoundOn = 0) Then Exit;
  Dec(CrackT);
  If CrackT > 0 Then Exit;
  CrackR := (CrackR * 1103515245 + 12345) And $7FFFFFFF;
  SndAt(SN_FIRE, 0, 56 + (CrackR Shr 8) Mod 24);
  CrackT := 10 + (CrackR Shr 12) Mod 24;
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
  LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (d' + Chr(130) + 'placer les pompiers d''une position, ' +
       'd''un bout ' + Chr(133) + ' l''autre), A B C ou 1 2 3 (position 1, 2 ou 3), P ou Pause (pause), Espace ' +
       '(reprendre), F2 (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10));
  LAdd('Souris : cliquez au-dessus d''une position pour y envoyer les pompiers ; un clic reprend apr' + Chr(138) +
       's un message.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche ' + Chr(133) +
       ' gauche et ' + Chr(133) + ' droite (une position par appui, r' + Chr(130) + 'p' + Chr(130) + 'tition apr' +
       Chr(138) + 's 0,3 s), LB A RB ou X A B (position 1, 2 ou 3), ');
  LAdd('Y (pause), Start (nouvelle partie), Affichage (d' + Chr(130) + 'monstration) ; apr' + Chr(138) + 's un ' +
       'message, A reprend. Vibration quand un b' + Chr(130) + 'b' + Chr(130) + ' est manqu' + Chr(130) + '.' +
       Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : les pompiers jouent seuls, avec quelques erreurs ; une autre ' +
       'partie suit la fin. Un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Baby - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons,
    Crepitement du feu et Quitter) ; Pause ne fait que l'arreter }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_FIRE) And
     (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If Id = CM_PAUSE Then Exit;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_PAUSE : TogglePause;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_FIRE :
      Begin
        FireOn := 1 - FireOn;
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
        FlushScr(True);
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
        FlushScr(True);
      End;
    CM_PADINFO : PadStatus;
    CM_KEYS :
      Begin
        If (State = 0) And (Demo = 0) Then TogglePause;
        ShowKeys;
      End;
    CM_RULES :
      Begin
        If (State = 0) And (Demo = 0) Then TogglePause;
        LClr;
        LAdd('L''immeuble br' + Chr(150) + 'le et des b' + Chr(130) + 'b' + Chr(130) + 's sautent par la fen' +
             Chr(136) + 'tre ! Les deux pompiers tiennent une toile : placez-la sous chaque b' + Chr(130) + 'b' +
             Chr(130) + ' pour le faire rebondir, trois fois, jusqu''' + Chr(133) + ' l''ambulance. ');
        LAdd('Un b' + Chr(130) + 'b' + Chr(130) + ' sauv' + Chr(130) + ' rapporte 25 points. Apr' + Chr(138) +
             's 26 b' + Chr(130) + 'b' + Chr(130) + 's, la vague suivante arrive, plus vite. Un b' + Chr(130) +
             'b' + Chr(130) + ' manqu' + Chr(130) + ' co' + Chr(150) + 'te une vie : la partie se termine ' +
             Chr(133) + ' la troisi' + Chr(138) + 'me.' + Chr(10) + Chr(10));
        LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (d' + Chr(130) + 'placer les pompiers), A B C ou ' +
             '1 2 3 (position 1, 2 ou 3), P (pause), Espace (reprendre), F2 (nouvelle partie), D (d' + Chr(130) +
             'monstration). Souris : cliquez au-dessus d''une position.' + Chr(10));
        LAdd('Manette : croix ou stick (gauche, droite), LB A RB (positions). D' + Chr(130) + 'tails : Aide, ' +
             'Commandes.' + Chr(10) + Chr(10) + 'Sons : rebonds, ambulance, b' + Chr(130) + 'b' + Chr(130) +
             ' manqu' + Chr(130) + ', pas des pompiers, feu, sir' + Chr(138) + 'ne de fin de vague (menu Partie).');
        Dummy := LMsgBox('Baby - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT :
      Begin
        If (State = 0) And (Demo = 0) Then TogglePause;
        Dummy := Ask('Baby pour OS/2-0 (Presentation Manager), port' + Chr(130) + ' du prototype BABY.PAS de 7iles ' +
                     '(2024, Turbo Pascal et BGI) avec ses images ; sons, manette de jeu et d' + Chr(130) +
                     'monstration.' + Chr(10) +
                     'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                     'A propos de Baby', MB_OK Or MB_INFORMATION);
      End;
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ gauche (1) ou droite (2) : une position, sans passer d'un bout a
  l'autre }
Procedure PadStep(Dir : LongInt);
Begin
  If (Dir = 1) And (FirePlace > 0) Then MoveFire(FirePlace - 1)
  Else If (Dir = 2) And (FirePlace < 2) Then MoveFire(FirePlace + 1);
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY) ->
  pompiers, pause, partie ; appele a chaque tic par PadPoll (et par les
  essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (LX < -PadStick) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (LX > PadStick) Then Dir := Dir Or 2;
  If Dir = 3 Then Dir := 0;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir <> 0) And (Dir <> PadRepD)) Then
    Begin
      StopDemo;
      PadRepT := PadRep1;
    End;
    PadRepD := Dir;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_NEW);
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    StartDemo;
    Exit;
  End;
  If (Nw And GB_Y) <> 0 Then
  Begin
    TogglePause;
    Exit;
  End;
  If State <> 0 Then
  Begin
    { message (debut de vague, bebe perdu, fin) : A, B, X, LB, RB reprennent }
    If (Nw And (GB_A Or GB_B Or GB_X Or GB_LB Or GB_RB)) <> 0 Then Resume;
    PadRepD := Dir; PadRepT := PadRep1;
    Exit;
  End;
  If (Nw And (GB_LB Or GB_X)) <> 0 Then MoveFire(0)
  Else If (Nw And GB_A) <> 0 Then MoveFire(1)
  Else If (Nw And (GB_RB Or GB_B)) <> 0 Then MoveFire(2);
  { gauche, droite : un pas a l'appui, puis repetition }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    PadStep(Dir);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      PadStep(Dir);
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
    FlushScr(True);
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (50 ms) : manette, demonstration, jeu, feu, sons
  (rien pendant une boite de message) }
Procedure Tick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  SndTick := 0;
  If Modal = 0 Then
  Begin
    PadPoll;
    If Demo <> 0 Then DemoTick;
    TimerTick;
    FireCrackle;
  End;
  { sons : au plus un depart de MDM par tic }
  If LivePend <> 0 Then SndFlush;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  { un clic arrete la demonstration }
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
    X := X - OX;
    If X < 166 Then MoveFire(0) Else If X < 300 Then MoveFire(1) Else MoveFire(2);
    Exit;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 184) And (Y < 212) Then Command(CM_NEW)
    Else If (Y >= 218) And (Y < 246) Then Command(CM_PAUSE);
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
    If (Vk = VK_SPACE) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin Resume; Exit; End;
    If Vk = VK_LEFT Then
    Begin
      If FirePlace = 0 Then MoveFire(2) Else MoveFire(FirePlace - 1);
      Exit;
    End;
    If Vk = VK_RIGHT Then
    Begin
      If FirePlace = 2 Then MoveFire(0) Else MoveFire(FirePlace + 1);
      Exit;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'A', '1' : MoveFire(0);
      'B', '2' : MoveFire(1);
      'C', '3' : MoveFire(2);
      'P' : TogglePause;
      'N' : NewGame;
      'D' : Command(CM_DEMO);
      ' ' : Resume;
    Else
      KeyChar := False;
    End;
    Exit;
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

{ frequence moyenne (Hz) du son N entre A et B ms (passages par zero) }
Function SndFreq(N, A, B : LongInt) : LongInt;
Var K, I1, I2, C, Prev, V : LongInt;
Begin
  I1 := A * SndRate Div 1000; I2 := B * SndRate Div 1000;
  If I2 > SndLen[N] Then I2 := SndLen[N];
  C := 0; Prev := 0;
  For K := I1 To I2 - 1 Do
  Begin
    V := SndBuf[SndOfs[N] + K] - 128;
    If V <> 0 Then
    Begin
      If (Prev <> 0) And ((V > 0) <> (Prev > 0)) Then Inc(C);
      Prev := V;
    End;
  End;
  If I2 > I1 Then SndFreq := C * SndRate Div (2 * (I2 - I1)) Else SndFreq := 0;
End;

{ melange vide (rien ne joue) }
Procedure LiveReset;
Var K : LongInt;
Begin
  For K := 0 To LiveMax - 1 Do Live[K] := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveLen := 0; LivePeak := 0; LiveFresh := 0; SndTick := 0;
End;

Function KeyV(Vk : LongInt) : Boolean;
Begin
  KeyV := KeyChar(KC_VIRTUALKEY, Vk Shl 16);
End;

Function KeyC(C : Char) : Boolean;
Begin
  KeyC := KeyChar(KC_CHAR, Ord(C));
End;

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

Procedure Press(B : LongInt);
Begin
  PadApply(B, -1, 0, 0);
  PadApply(0, -1, 0, 0);
End;

Procedure RunTicks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

{ partie en cours, sans bebe ni nouveau bebe }
Procedure Quiet;
Begin
  NewGame; Resume;
  ClearBabies; Wait := 1000000;
End;

Procedure RunTests;
Var K, A, B, C, F0, F1, F2, T, G0, G1, MaxMv, MaxSt, Games, OverAt, Gap, MinGap, MaxGap, Pl0, Sv0, Bn0, Ms0, St0,
    Fr0, Ov0, Wv0, R0, PrevSt, Sp : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('BABY /TEST : Baby (sons, manette, demonstration)');
  Frame := 0; Client := 0; CW := CWant; CH := CHWant; Demo := 0; Modal := 0; SoundOn := 1; FireOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; rebonds de plus en plus aigus ;
    feu discret ; melange et limite par tic }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; durees (ms) rebond ' + IStr(SndLen[SN_BOUNCE] * 1000 Div SndRate) +
         ', ambulance ' + IStr(SndLen[SN_SAVED] * 1000 Div SndRate) + ', manque ' +
         IStr(SndLen[SN_MISS] * 1000 Div SndRate) + ', pas ' + IStr(SndLen[SN_STEP] * 1000 Div SndRate) + ', feu ' +
         IStr(SndLen[SN_FIRE] * 1000 Div SndRate) + ', sirene ' + IStr(SndLen[SN_WAVE] * 1000 Div SndRate) +
         ', vie ' + IStr(SndLen[SN_LIFE] * 1000 Div SndRate) + ', fin ' + IStr(SndLen[SN_OVER] * 1000 Div SndRate));
  F0 := SndFreq(SN_BOUNCE, 50, 150); F1 := SndFreq(SN_BOUNCE + 1, 50, 150); F2 := SndFreq(SN_BOUNCE + 2, 50, 150);
  ComLog('  rebonds : ' + IStr(F0) + ', ' + IStr(F1) + ', ' + IStr(F2) + ' Hz (de 50 a 150 ms)');
  If (F0 < 150) Or (F1 <= F0 + 50) Or (F2 <= F1 + 50) Then Bad('rebonds pas de plus en plus aigus');
  LiveReset; SndAt(SN_FIRE, 0, 79); SndFlush; A := LivePeak;
  LiveReset; SndAt(SN_BOUNCE, 0, 256); SndFlush; B := LivePeak;
  ComLog('  cretes : feu ' + IStr(A) + ' (au plus fort), rebond ' + IStr(B));
  If (A > 40) Or (A * 2 > B) Then Bad('feu trop fort');
  LiveReset; SndAt(SN_WAVE, 0, 256); SndFlush;
  LiveTicks := 4; SndAt(SN_SAVED, 0, 256); SndFlush;
  A := SndLen[SN_WAVE] - 4 * TimerMs * SndRate Div 1000;
  If LiveLen < A Then Bad('fin de la sirene perdue sous l''ambulance (' + IStr(LiveLen) + ' < ' + IStr(A) + ')');
  LiveReset; SndDrop := 0;
  For K := 1 To 6 Do SndAt(SN_STEP, 0, 150);
  SndAt(SN_MISS, 0, 256);
  If SndDrop <> 6 - SndMaxTick Then Bad('limite par tic : ' + IStr(SndDrop) + ' sons ecartes au lieu de ' +
                                       IStr(6 - SndMaxTick));
  If LiveEnd < SndLen[SN_MISS] Then Bad('le son du bebe manque a ete ecarte');
  SndTick := 0; SndAt(SN_STEP, 0, 150);
  If SndDrop <> 6 - SndMaxTick Then Bad('limite non remise a zero au tic suivant');
  Verdict('sons (10 sons, rebonds plus aigus, feu discret, melange, au plus ' + IStr(SndMaxTick) + ' sons par tic)');

  { TEST2 : partie au clavier, rebonds, ambulance, bebe manque, fin,
    vague, attente entre deux bebes }
  NewGame;
  If State <> 1 Then Bad('nouvelle partie sans message');
  Dummy := Ord(KeyV(VK_SPACE));
  If State <> 0 Then Bad('Espace ne commence pas');
  ClearBabies; Wait := 1000000;
  St0 := SndCount[SN_STEP];
  Dummy := Ord(KeyV(VK_RIGHT));
  If FirePlace <> 1 Then Bad('fleche droite');
  Dummy := Ord(KeyC('3'));
  If FirePlace <> 2 Then Bad('touche 3');
  If SndCount[SN_STEP] - St0 <> 2 Then Bad('pas des pompiers : ' + IStr(SndCount[SN_STEP] - St0) + ' au lieu de 2');
  Dummy := Ord(KeyV(VK_RIGHT));
  If FirePlace <> 0 Then Bad('fleche droite depuis la position 3 (comme le prototype : position 1)');
  Dummy := Ord(KeyC('b'));
  If FirePlace <> 1 Then Bad('touche b');
  Dummy := Ord(KeyC('A'));
  If FirePlace <> 0 Then Bad('touche A');
  Dummy := Ord(KeyC('2')); Dummy := Ord(KeyV(VK_LEFT));
  If FirePlace <> 0 Then Bad('touche 2 puis fleche gauche');
  Dummy := Ord(KeyC('p'));
  If State <> 1 Then Bad('P : pas de pause');
  Dummy := Ord(KeyC(' '));
  If State <> 0 Then Bad('Espace : pas de reprise');
  { un bebe de la fenetre a l'ambulance }
  ClearBabies; Wait := 1000000; BabyI[0] := 7;
  Bn0 := SndCount[SN_BOUNCE] + SndCount[SN_BOUNCE + 1] + SndCount[SN_BOUNCE + 2];
  A := SndCount[SN_BOUNCE]; B := SndCount[SN_BOUNCE + 1]; C := SndCount[SN_BOUNCE + 2]; Sv0 := SndCount[SN_SAVED];
  K := 0;
  While (BabyI[0] <> B_SAVED) And (K < 40) And (State = 0) Do
  Begin
    If BabyI[0] <= 8 Then MoveFire(0) Else If BabyI[0] <= 16 Then MoveFire(1) Else MoveFire(2);
    SndTick := 0;
    GameStep;
    Inc(K);
  End;
  If BabyI[0] <> B_SAVED Then Bad('bebe pas sauve');
  If (SndCount[SN_BOUNCE] <> A + 1) Or (SndCount[SN_BOUNCE + 1] <> B + 1) Or (SndCount[SN_BOUNCE + 2] <> C + 1) Then
    Bad('les trois sons de rebond');
  If SndCount[SN_SAVED] <> Sv0 + 1 Then Bad('son de l''ambulance');
  If (Score <> 25) Or (Saved <> 1) Or (Lives <> 3) Then Bad('pointage : ' + IStr(Score) + ' points');
  ComLog('  un bebe sauve en ' + IStr(K) + ' pas : 3 rebonds (sol, re, la) et l''ambulance');
  { trois bebes manques : vies, fin de partie }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 1; R0 := NRumble; Ms0 := SndCount[SN_MISS];
  ClearBabies; Wait := 1000000; BabyI[0] := 8; MoveFire(1); GameStep;
  If (Lives <> 2) Or (State <> 1) Or (MissPos <> 8) Or (LastEnd <> SN_LIFE) Then Bad('premier bebe manque');
  If NRumble <> R0 + 1 Then Bad('pas de vibration pour le bebe manque');
  Resume; ClearBabies; Wait := 1000000; BabyI[3] := 16; MoveFire(0); GameStep;
  If (Lives <> 1) Or (State <> 1) Then Bad('deuxieme bebe manque');
  Resume; ClearBabies; Wait := 1000000; BabyI[5] := 22; MoveFire(1); GameStep;
  If (Lives <> 0) Or (State <> 2) Or (LastEnd <> SN_OVER) Then Bad('fin de partie');
  If SndCount[SN_MISS] <> Ms0 + 3 Then Bad('sons des bebes manques');
  If Best < 25 Then Bad('record');
  Dummy := Ord(KeyV(VK_SPACE));
  If (State <> 1) Or (Lives <> 3) Or (Score <> 0) Then Bad('Espace apres la fin : pas de nouvelle partie');
  { derniere place de la vague : sirene, vague 2 }
  Wv0 := SndCount[SN_WAVE];
  Quiet; WaveLeft := 1; BabyI[0] := 26; GameStep;
  If (Wave <> 2) Or (State <> 1) Or (SndCount[SN_WAVE] <> Wv0 + 1) Then Bad('vague finie');
  { attente entre deux bebes, a la fin d'une vague (une place libre) }
  Quiet;
  For K := 1 To NSlot - 1 Do BabyI[K] := B_SAVED;
  WaveLeft := NSlot; Wait := 0; Sp := 0;
  For K := 1 To 2600 Do
  Begin
    If BabyI[0] = 1 Then Inc(Sp);
    BabyI[0] := 0;
    GameStep;
  End;
  If BabyI[0] = 1 Then Inc(Sp);
  If Sp > 0 Then ComLog('  derniere place libre : ' + IStr(Sp) + ' bebes en 2600 pas, un toutes les ' +
                        IStr(2600 * 150 Div Sp) + ' ms (vague 1)')
  Else ComLog('  derniere place libre : aucun bebe en 2600 pas');
  If Sp < 60 Then Bad('bebes trop rares a la fin d''une vague');
  { pas de saut quand un bebe en 7, 9 ou 15 rebondirait en meme temps }
  Quiet; MoveFire(0); BabyI[0] := 8; Wait := 0; GameStep;
  A := 0;
  For K := 0 To NSlot - 1 Do If BabyI[K] = 1 Then Inc(A);
  If (BabyI[0] <> 9) Or (A <> 0) Then Bad('un bebe saute alors qu''un autre est en 9');
  GameStep;
  For K := 0 To NSlot - 1 Do If BabyI[K] = 1 Then Inc(A);
  If (BabyI[0] <> 10) Or (A <> 1) Then Bad('le bebe suivant ne saute pas apres');
  Verdict('partie au clavier (fleches, A B C, 1 2 3, P, Espace, rebonds, ambulance, vies, fin, vague, sauts)');

  { TEST3 : manette (etats fabriques) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 1; PadPrev := 0; PadRepD := 0; PadRepT := 0;
  Quiet;
  Pad(GB_RIGHT, -1, 0, 0);
  If FirePlace <> 1 Then Bad('croix droite');
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If FirePlace <> 1 Then Bad('repetition trop tot');
  Pad(GB_RIGHT, -1, 0, 0);
  If FirePlace <> 2 Then Bad('repetition apres 300 ms');
  For K := 1 To PadRep2 * 3 Do Pad(GB_RIGHT, -1, 0, 0);
  If FirePlace <> 2 Then Bad('la croix passe d''un bout a l''autre');
  Pad(0, -1, 0, 0); Pad(0, 6, 0, 0);
  If FirePlace <> 1 Then Bad('chapeau a gauche');
  Pad(0, -1, 0, 0); Pad(0, -1, -10000, 0);
  If FirePlace <> 1 Then Bad('stick dans la zone morte');
  Pad(0, -1, -20000, 0);
  If FirePlace <> 0 Then Bad('stick a gauche');
  Pad(0, -1, 0, 0); Pad(0, -1, 0, 30000); Pad(0, 0, 0, 0); Pad(0, -1, 0, 0);
  If FirePlace <> 0 Then Bad('haut deplace les pompiers');
  Press(GB_RB);
  If FirePlace <> 2 Then Bad('RB');
  Press(GB_LB);
  If FirePlace <> 0 Then Bad('LB');
  Press(GB_A);
  If FirePlace <> 1 Then Bad('A');
  Press(GB_B);
  If FirePlace <> 2 Then Bad('B');
  Press(GB_X);
  If FirePlace <> 0 Then Bad('X');
  Press(GB_Y);
  If State <> 1 Then Bad('Y : pas de pause');
  Press(GB_LB);
  If (State <> 0) Or (FirePlace <> 0) Then Bad('LB apres la pause : reprise sans deplacement');
  Press(GB_Y); Press(GB_Y);
  If State <> 0 Then Bad('Y : pas de reprise');
  R0 := NRumble; BabyI[0] := 8; MoveFire(1); GameStep;
  If NRumble <> R0 + 1 Then Bad('vibration du bebe manque');
  Press(GB_A);
  If State <> 0 Then Bad('A apres un bebe perdu');
  Score := 50; Press(GB_MENU);
  If (State <> 1) Or (Score <> 0) Then Bad('Start : pas de nouvelle partie');
  Press(GB_A);
  If State <> 0 Then Bad('A ne commence pas');
  Press(GB_VIEW);
  If (Demo <> 1) Or (State <> 0) Then Bad('Affichage : pas de demonstration');
  R0 := NRumble; ClearBabies; BabyI[0] := 8; FirePlace := 1; GameStep;
  If NRumble <> R0 Then Bad('vibration pendant la demonstration');
  PadOk := 0; Resume; RunTicks(2);
  Press(GB_A);
  If (Demo <> 0) Or (State <> 1) Then Bad('A n''arrete pas la demonstration');
  StartDemo; RunTicks(2); Pad(0, -1, -20000, 0);
  If Demo <> 0 Then Bad('le stick n''arrete pas la demonstration');
  Pad(0, -1, 0, 0);
  Verdict('manette (croix, chapeau, stick et zone morte, repetition, LB A RB, X A B, Y, Start, Affichage, vibration)');

  { TEST4 : demonstration au rythme de la minuterie : deux parties
    completes, la suivante 4 s apres la fin, arret }
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  LiveReset; SndDrop := 0; NSteps := 0; NDemoErr := 0;
  StartDemo;
  T := 0; Games := 0; MaxMv := 0; MaxSt := 0; MinGap := 99999; MaxGap := 0; OverAt := -1; PrevSt := State;
  G0 := GSteps; Pl0 := 0;
  While (Games < 2) And (T < 72000) Do
  Begin
    A := FirePlace; G1 := GSteps;
    Tick;
    Inc(T);
    If Abs(FirePlace - A) > MaxMv Then MaxMv := Abs(FirePlace - A);
    If GSteps - G1 > MaxSt Then MaxSt := GSteps - G1;
    If State = 0 Then Inc(Pl0);
    If (State = 2) And (PrevSt <> 2) Then OverAt := T;
    If (State = 0) And (PrevSt = 2) And (OverAt >= 0) Then
    Begin
      Gap := T - OverAt;
      If Gap < MinGap Then MinGap := Gap;
      If Gap > MaxGap Then MaxGap := Gap;
      Inc(Games);
    End;
    PrevSt := State;
  End;
  ComLog('  ' + IStr(Games) + ' parties en ' + IStr(T * TimerMs Div 1000) + ' s simulees ; ' +
         IStr(SndCount[SN_SAVED]) + ' bebes sauves, ' + IStr(SndCount[SN_MISS]) + ' manques, ' +
         IStr(SndCount[SN_BOUNCE] + SndCount[SN_BOUNCE + 1] + SndCount[SN_BOUNCE + 2]) + ' rebonds, ' +
         IStr(SndCount[SN_WAVE]) + ' vagues finies, ' + IStr(NDemoErr) + ' erreurs voulues');
  ComLog('  ' + IStr(NSteps) + ' pas des pompiers, ' + IStr(SndCount[SN_FIRE]) + ' crepitements, ' +
         IStr(GSteps - G0) + ' pas du jeu en ' + IStr(Pl0) + ' tics de jeu, ' + IStr(SndDrop) + ' sons ecartes ; ' +
         'partie suivante apres ' + IStr(MinGap) + ' a ' + IStr(MaxGap) + ' tics');
  If Games < 2 Then Bad('deux parties de demonstration non finies');
  If MaxMv > 1 Then Bad('pompiers de plus d''une position par tic');
  If MaxSt > 1 Then Bad('plus d''un pas du jeu par tic');
  If (GSteps - G0) * 80 > Pl0 * TimerMs Then Bad('pas du jeu trop rapides');
  If (Games >= 2) And ((MinGap < DemoWaitGame) Or (MaxGap > DemoWaitGame + 2)) Then Bad('partie suivante pas 4 s apres');
  If SndCount[SN_SAVED] < 10 Then Bad('trop peu de bebes sauves');
  If (SndCount[SN_STEP] = 0) Or (SndCount[SN_FIRE] = 0) Or (SndCount[SN_OVER] < 2) Then Bad('sons de la demonstration');
  Dummy := Ord(KeyC('x'));
  If (Demo <> 0) Or (State <> 1) Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; RunTicks(3); A := FirePlace;
  Click(OX + 400, CH - 1 - (OY + 100));
  If (Demo <> 0) Or (State <> 1) Then Bad('un clic n''a pas arrete la demonstration (ou a commence la partie)');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_FIRE); Command(CM_FIRE);
  If (Demo <> 1) Or (FireOn <> 1) Then Bad('Crepitement du feu pendant la demonstration');
  Command(CM_PAUSE);
  If (Demo <> 0) Or (State <> 1) Then Bad('Pause n''a pas arrete la demonstration');
  StartDemo; Command(CM_NEW);
  If Demo <> 0 Then Bad('Nouvelle partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_DEMO);
  If Demo <> 0 Then Bad('Demonstration (coche) n''a pas arrete la demonstration');
  { premiere vague sans erreur : sa duree }
  DemoNoErr := 1; StartDemo; Lives := 99; T := 0; A := SndCount[SN_MISS];
  While (Wave = 1) And (T < 20000) Do
  Begin
    Tick;
    Inc(T);
  End;
  DemoNoErr := 0; StopDemo;
  ComLog('  premiere vague sans erreur : ' + IStr(T * TimerMs Div 1000) + ' s (' + IStr(SndCount[SN_MISS] - A) +
         ' bebes manques)');
  If T > 4000 Then Bad('premiere vague trop longue');
  If SndCount[SN_MISS] - A > 1 Then Bad('bebes manques sans erreur voulue');
  Verdict('demonstration (2 parties completes au rythme reel, une position par tic, partie suivante apres 4 s, arret)');

  { TEST5 : reglages (BABY.INI), sons coupes, crepitement du feu }
  IniLine('Son=0'); IniLine('Feu=0'); IniLine('Manette=0'); IniLine('Vibrations=0'); IniLine('NumManette=3');
  If (SoundOn <> 0) Or (FireOn <> 0) Or (PadUse <> 0) Or (PadVib <> 0) Or (PadIdx <> 2) Then Bad('lecture des reglages');
  IniLine('NumManette=9'); IniLine('son=1'); IniLine('Feu=x');
  If (PadIdx <> 3) Or (SoundOn <> 1) Or (FireOn <> 0) Then Bad('reglage invalide accepte (ou minuscules refusees)');
  SoundOn := 0; LiveReset; SndAt(SN_SAVED, 0, 256);
  If LivePend <> 0 Then Bad('un son est place alors que Sons est coupe');
  SoundOn := 1; PadIdx := 0; PadUse := 1; PadVib := 1;
  Quiet; Fr0 := SndCount[SN_FIRE];
  RunTicks(100);
  If SndCount[SN_FIRE] <> Fr0 Then Bad('crepitement alors qu''il est coupe');
  Command(CM_FIRE);
  RunTicks(100);
  If (FireOn <> 1) Or (SndCount[SN_FIRE] - Fr0 < 2) Then Bad('crepitement : ' + IStr(SndCount[SN_FIRE] - Fr0) +
                                                             ' en 5 s');
  Ov0 := SndCount[SN_LIFE];
  Command(CM_SOUND);
  If SoundOn <> 0 Then Bad('Partie -> Sons');
  LiveReset; ClearBabies; BabyI[0] := 8; FirePlace := 1; GameStep;
  If (LivePend <> 0) Or (SndCount[SN_LIFE] <> Ov0 + 1) Then Bad('bebe manque sans les sons');
  Command(CM_SOUND);
  Verdict('reglages (BABY.INI), Sons et Crepitement du feu');

  ComLog('BABY /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, H0, H1, H2, H3, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis, AutoStart : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  CrackR := Seed + 77; CrackT := 10;
  Demo := 0; DemoWait := 0; DemoKey := -1; DemoMiss := 0; DemoNoErr := 0; Modal := 0; TestMode := 0; AutoStart := 0;
  LastEnd := -1; NSteps := 0; GSteps := 0; NRumble := 0; NDemoErr := 0;
  Best := 0; Flip := 0; Ticks := 0; NDirty := 0; State := 1; Lives := 3; Wave := 1;
  Frame := 0; Client := 0;
  SoundOn := 1; FireOn := 1; MdmFn := 0; SndTick := 0; SndDrop := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0; LiveLen := 0; LivePeak := 0;
  LivePlays := 0; LiveFresh := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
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
    If S = '/AUTO' Then AutoStart := 1;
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
    { manette deja branchee }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  InitBmi;
  MakeBg;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('BABY'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('BABY'), Z2('Baby'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_TEXT, 0, CM_FIRE, '~Cr' + Chr(130) + 'pitement du feu');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'M~anette');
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Baby');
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
  If AutoStart <> 0 Then StartDemo Else NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
