{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BILLARD - billard americain a 8 boules pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program BILLARD;

{$R-,S-,I-}

{ Compilation : OS2PC BILLARD.PAS   (produit BILLARD.EXE)

  Portage vers OS/2-0 du prototype BILLARD.PAS du depot 7iles (Turbo
  Pascal et BGI, visee aux fleches, ecran de titre) : fenetre de
  Presentation Manager avec menus, visee a la souris, table dessinee dans
  une image en memoire (GpiDrawBits : pas de scintillement), panneau des
  joueurs, barre d'etat et apparence d'OS/2.

  Jeu de la boule 8 : apres la casse, le premier joueur qui empoche une
  boule prend les pleines (1 a 7) ou les rayees (9 a 15) ; l'autre a les
  autres. On rejoue tant qu'on empoche une de ses boules sans faute. Il
  faut empocher toutes ses boules puis la 8 ; empocher la 8 trop tot (ou
  avec une faute) fait perdre. Fautes : boule blanche empochee, aucune
  boule touchee, premiere boule touchee qui n'est pas des siennes ; le tour
  passe a l'adversaire et la blanche revient sur son point si elle a ete
  empochee.

  Souris : la queue suit le pointeur ; maintenir le bouton 1 pour doser
  la puissance (la jauge monte puis redescend), le relacher pour tirer.
  Une ligne de visee montre la premiere boule touchee. Clavier : fleches
  (gauche et droite : 1 degre, haut et bas : 5 degres), Espace (puissance,
  comme le prototype), Entree (tirer), F2 (nouvelle partie), F1 (regles).
  Modes : contre l'ordinateur (il vise la boule la mieux placee vers une
  poche, Facile ou Normal) ou deux joueurs (comme le prototype).
  Parametres : /SEED:n (hasard reproductible) ; /AUTO (l'ordinateur joue
  les deux joueurs : demonstration et essais). Manette, sons, D
  (demonstration) : voir plus bas (demande 193).

  Jeu en ligne (Partie -> Jouer en ligne...) : GAMENET.DLL (chargee
  seulement a ce moment) ouvre la boite du Serveur de jeux (GAMESRV) pour
  une partie a deux. La graine commune du salon (GnInfo[5]) sert au
  triangle : les deux postes ont la meme table. La place 0 casse (joueur
  1), la place 1 est le joueur 2. Chacun joue a son tour ; la physique
  est entierement en entiers, donc les deux postes calculent le meme
  coup. Paquets : 'A' x y (visee en cours, 4 + 4 octets, au plus 5 par
  seconde : l'adversaire voit la queue bouger) ; 'S' x y p (le tir :
  direction et puissance) ; 'P' tour, groupes, casse, puis 16 boules
  (presente, X, Y) : positions finales envoyees par le tireur apres
  chaque coup, appliquees par l'autre poste a la fin de son animation
  (resynchronisation). Les trames ne sont lues qu'entre deux coups ; un
  tir hors de son tour, une direction ou une puissance hors limites, une
  boule hors de la table arretent la partie. 'O' : abandon. Fin : chaque
  poste envoie son resultat (GnResult) puis ferme la connexion ; depart
  de l'adversaire : victoire par forfait ; connexion perdue : message et
  la partie s'arrete. Pas d'ordinateur en ligne ; "Nouvelle partie"
  demande d'abandonner la partie en cours (perdue).

  Parametres (demande 193) : /AUTO demarre en mode Demonstration ;
  /NOSOUND (sans les sons) ; /TEST (essais sans fenetre, resultat sur le
  port serie COM1).

  Sons (demande 193). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello et le Poker : sans elle, ou sans carte son (MDMPLAY rend 5053,
  et le jeu cesse alors de l'appeler), le jeu reste muet et rien
  n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : notes en onde triangulaire et bruit
  (percussif ou filtre), additionnes dans un accumulateur puis ramenes
  sur 8 bits. Choc de la queue (un "toc" de bois, plus fort selon la
  puissance du tir), choc de deux boules (un clic de resine, deux timbres
  voisins, plus fort selon la vitesse relative des boules), bande (un
  bruit sourd, selon la vitesse qui frappe la bande), boule empochee
  (chute et roulement dans la poche), faute (deux notes graves),
  victoire (arpege et accord) ou defaite contre l'ordinateur (arpege
  descendant), et les boules rassemblees dans le triangle a chaque
  nouvelle partie. Melange : les chocs sont places dans une ligne de
  temps (Live), au sous-pas de la physique ou ils arrivent (7 ms), au
  plus quatre chocs de boules et trois de bandes par tic ; MDM ne jouant
  qu'un son a la fois, le melange est rejoue a partir de maintenant avec
  la fin des sons deja partis (au plus un depart tous les deux tics de
  30 ms ; les deux tampons de sortie servent a tour de role). Partie ->
  Sons coupe ou remet les sons.

  Manette de jeu (demande 193, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees
  par nom ; sans elle, le menu Manette est grise (sauf "Etat de la
  manette..."). GpPoll est appele a chaque tic (30 ms). Viser : la croix
  (ou le chapeau) gauche et droite tourne la queue de 0,5 degre par tic,
  puis de 2 degres apres 0,4 s ; le stick gauche la tourne d'autant plus
  vite qu'il est incline (zone morte au centre) ; LB et RB : un petit
  cran ; B maintenu : visee fine (quatre fois plus lente). Force : haut et
  bas (croix ou stick), de 1 a 30, avec repetition ; la jauge Puissance
  la montre. A : tirer avec cette force. X : ligne de visee ; Start (Menu)
  : nouvelle partie ; Affichage (View) : demonstration. Vibration au tir
  (selon la force) et sur une faute (option Vibrations).

  Demonstration (demande 193, Partie -> Demonstration, ou D ; /AUTO) :
  l'ordinateur joue les deux joueurs avec la physique du jeu : a chaque
  coup il choisit une boule empochable vers une poche (methode de la
  boule fantome de CpuPlan, chemins libres, coupe la moins fine) ou, a
  defaut, un coup de securite ; il vise 0,9 s (queue et ligne de visee
  visibles) avant de tirer, avec les sons ; la partie finie, la suivante
  commence 4 s plus tard. Le titre devient "Billard - Demonstration" et
  la barre d'etat le rappelle. Un clic, une touche, un bouton (la croix
  ou le stick) de la manette, ou une commande du menu Partie l'arrete :
  une nouvelle partie commence dans le mode choisi. Pas de demonstration
  pendant une partie en ligne.
  Ordinateur corrige (demande 193) : la puissance de ses coups est
  calculee par PowFor avec le frottement de Step (la blanche doit
  atteindre la boule et celle-ci la poche) ; les coups hors de portee
  (la force 30 fait parcourir a peu pres une longueur de table) sont
  ecartes. Si aucune de ses boules n'est a portee, il joue un petit coup
  (une fois sur deux) au lieu d'envoyer la blanche de l'autre cote ; en
  demonstration, apres douze fautes de suite, une autre partie commence.

  Reglages : BILLARD.INI, a cote de BILLARD.EXE (mode, niveau, ligne de
  visee, sons, manette, vibrations, numero de la manette, force de la
  manette), lu au demarrage et ecrit a chaque changement ; sur le CD-ROM
  (lecture seule), l'ecriture echoue sans bruit. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_QUIT = 104; CM_VSCPU = 111; CM_TWO = 112; CM_ONLINE = 113; CM_EASY = 121; CM_NORMAL = 122; CM_GUIDE = 131;
  CM_RULES = 301; CM_ABOUT = 302;
  { demande 193 : demonstration, sons, manette, commandes }
  CM_DEMO = 105; CM_SOUND = 106; CM_KEYS = 303;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuils) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000; PadDead = 6000;
  PadRep1 = 10; PadRep2 = 3;     { repetition de la force : 300 ms, puis 90 ms (tics de 30 ms) }
  PadAccel = 13;                 { la croix tourne plus vite apres 0,4 s }
  { minuterie : 30 ms ; demonstration : visee de 0,9 s, partie suivante apres 4 s }
  TickMs = 30; DemoWaitShot = 45; DemoPlanAt = 30; DemoWaitGame = 130;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_CUE = 0; SN_HIT = 1; SN_HIT2 = 2; SN_BAND = 3; SN_POCKET = 4; SN_FOUL = 5; SN_WIN = 6; SN_LOSE = 7; NSnd = 8;
  AccMax = 22000; LiveMax = 44100;
  { image de la table (pixels, Y vers le bas) : multiple de 4 en largeur }
  BW = 584; BH = 320;
  OX = 8; OY = 8;                   { position de l'image dans la zone client }
  CL = 22; CT = 22; CR = 561; CB = 297;  { tapis (bandes comprises) }
  Rb = 8;                           { rayon d'une boule }
  Sh = 64;                          { unites de position : 1/64 de pixel }
  NB = 16;
  MaxPow = 30;
  CWant = 600; CHWant = 424;
  { couleurs de l'image }
  P_BLACK = 0; P_WHITE = 1; P_CLOTH = 2; P_CLOTHD = 3; P_WOOD = 4; P_WOODD = 5; P_WOODL = 6;
  P_YEL = 7; P_BLU = 8; P_RED = 9; P_PUR = 10; P_ORA = 11; P_GRN = 12; P_MAR = 13; P_GRAY = 14;
  P_IVORY = 15; P_TAN = 16; P_TIP = 17; P_GUIDE = 18; P_CUSH = 19;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Bg : Array[0..BW * BH - 1] Of Byte;   { image (lignes de bas en haut) ; fond fixe }
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  BX, BY, VX, VY, BAct : Array[0..NB - 1] Of LongInt;
  PkX, PkY, PkR : Array[0..5] Of LongInt;
  AimX, AimY, Power, PowDir, Charging, Moving, Turn, Mode, Level, Over, Seed, AutoAll, Guide : LongInt;
  Group : Array[1..2] Of LongInt;   { 0 a determiner, 1 pleines, 2 rayees }
  Potted : Array[0..NB - 1] Of LongInt;
  NPot, FirstHit, Scratch, Break1, Wait, CpuAim, Winner : LongInt;
  OwnBefore, FullNext : LongInt;
  InDlg, NetWas, MyP, ShotMine, NetWaitP, LastAX, LastAY, AimTick : LongInt;
  { demande 193 : essais, sons des chocs, compteurs }
  TestMode, SubK, HitsTick, BandsTick, LastEnd, NHitEv, NBandEv, NPotEv, NShots, NFoulEv : LongInt;
  FoulRow, NStuck : LongInt;     { fautes de suite ; demonstrations enlisees (essais) }
  LX, LY : Array[0..NB - 1] Of LongInt;   { positions affichees (pixels ; LX = -100 : absente) }
  Msg, LMsg : String;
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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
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
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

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
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL                                                               }
{ ==================================================================== }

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
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays, LiveFresh : LongInt;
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
  percussif, 3 souffle (bruit filtre qui monte puis descend), 4 bruit
  filtre percussif (claquement d'une carte) }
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
    Else If Kind = 3 Then
    Begin
      { souffle : enveloppe en cloche }
      If K < Len Div 2 Then Env := K * 510 Div Len Else Env := (Len - K) * 510 Div Len;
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

{ un choc de boules : clic de resine (partiel principal F, un partiel
  aigu, un petit bruit) }
Procedure HitTone(F : LongInt);
Begin
  AccTone(0, 4, 0, 0, 45, 2);
  AccTone(0, 32, F, F - 120, 100, 0);
  AccTone(0, 16, F * 8 Div 5, F * 8 Div 5, 40, 0);
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0; NoiseR := 5171; LpPrev := 0;
  { queue : "toc" de bois (bruit bref, note qui tombe, petit partiel) }
  AccClear(60);
  AccTone(0, 10, 0, 0, 70, 2);
  AccTone(0, 45, 950, 700, 95, 0);
  AccTone(0, 15, 2100, 2000, 30, 0);
  AccBake(SN_CUE);
  { choc de deux boules : deux timbres voisins }
  AccClear(40);
  HitTone(2400);
  AccBake(SN_HIT);
  AccClear(40);
  HitTone(2150);
  AccBake(SN_HIT2);
  { bande : bruit filtre et note grave et breve }
  AccClear(80);
  AccTone(0, 50, 0, 0, 95, 4);
  AccTone(0, 75, 190, 140, 85, 0);
  AccBake(SN_BAND);
  { boule empochee : chute, puis roulement dans la poche }
  AccClear(340);
  AccTone(0, 40, 0, 0, 80, 4);
  AccTone(0, 95, 260, 150, 95, 0);
  For K := 0 To 4 Do
  Begin
    AccTone(95 + K * 50 - K * K * 3, 22, 0, 0, 45 - K * 6, 4);
    AccTone(95 + K * 50 - K * K * 3, 22, 820 - K * 60, 760 - K * 60, 45 - K * 7, 0);
  End;
  AccBake(SN_POCKET);
  { faute : deux notes graves }
  AccClear(400);
  AccTone(0, 170, 220, 220, 70, 1);
  AccTone(185, 210, 165, 165, 70, 1);
  AccBake(SN_FOUL);
  { victoire : sol do mi sol, puis accord de do tenu }
  AccClear(1200);
  AccTone(0, 110, 392, 392, 70, 1);
  AccTone(110, 110, 523, 523, 70, 1);
  AccTone(220, 110, 659, 659, 70, 1);
  AccTone(330, 160, 784, 784, 70, 1);
  AccTone(500, 680, 1047, 1047, 45, 1);
  AccTone(500, 680, 784, 784, 28, 1);
  AccTone(500, 680, 523, 523, 28, 1);
  AccBake(SN_WIN);
  { defaite : arpege descendant, plus lent }
  AccClear(1250);
  AccTone(0, 210, 466, 466, 65, 1);
  AccTone(220, 210, 392, 392, 65, 1);
  AccTone(440, 210, 311, 311, 65, 1);
  AccTone(660, 560, 233, 233, 70, 1);
  AccBake(SN_LOSE);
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

{ un son tout de suite }
Procedure PlaySnd(N : LongInt);
Begin
  SndAt(N, 0, 256);
  SndFlush;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadDir, PadPow, PadPowD, PadPowT : LongInt;
  PadRotT, PadSx : LongInt;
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

{ vibration de T tics (30 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux GAMESRV, protocole GNP/1) }
{ ==================================================================== }

Const
  NET_DATA = $A0; NET_PEERLEFT = $93;

Type
  TNetB = Array[0..1023] Of Byte;

Var
  NetMod, NfLobby, NfSend, NfNext, NfInfo, NfResult, NfClose, NfPeer : LongInt;
  Online, NetH, NetSlot : LongInt;
  OppName : String;
  NetBuf : TNetB;
  NetInf : Array[0..8] Of LongInt;

{ appel d'une fonction de GAMENET.DLL par son adresse (quatre parametres
  empiles, ESP remis en place apres l'appel) }
Function NetCall(Fn, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If Fn <> 0 Then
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
      mov eax,Fn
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

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" : le jeu hors
  ligne ne charge pas la pile TCP/IP }
Procedure NetLoad;
Var Fail : Array[0..63] Of Byte;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  NfLobby := NetProc('GNLOBBY'); NfSend := NetProc('GNSEND'); NfNext := NetProc('GNNEXT');
  NfInfo := NetProc('GNINFO'); NfResult := NetProc('GNRESULT'); NfClose := NetProc('GNCLOSE');
  NfPeer := NetProc('GNPEERNAME');
  If (NfLobby = 0) Or (NfSend = 0) Or (NfNext = 0) Or (NfInfo = 0) Or (NfClose = 0) Then NetMod := 0;
End;

{ paquet de jeu (NetBuf, N octets) a l'adversaire }
Procedure NetPut(N : LongInt);
Begin
  If (Online = 0) Or (NetH = 0) Then Exit;
  Dummy := NetCall(NfSend, NetH, 255, LongInt(@NetBuf), N);
End;

Procedure NetPut32(Ofs, V : LongInt);
Begin
  NetBuf[Ofs] := V And 255; NetBuf[Ofs + 1] := (V Shr 8) And 255;
  NetBuf[Ofs + 2] := (V Shr 16) And 255; NetBuf[Ofs + 3] := (V Shr 24) And 255;
End;

Function NetGet32(Var B : TNetB; Ofs : LongInt) : LongInt;
Begin
  NetGet32 := B[Ofs] Or (B[Ofs + 1] Shl 8) Or (B[Ofs + 2] Shl 16) Or (B[Ofs + 3] Shl 24);
End;

{ fin de la partie en ligne : resultat au serveur (Outcome 0 perdu, 1
  gagne, 2 nul ; -1 aucun), puis la connexion est fermee }
Procedure NetClose(Outcome, Score : LongInt);
Begin
  If Online = 0 Then Exit;
  If (Outcome >= 0) And (NfResult <> 0) Then Dummy := NetCall(NfResult, NetH, Score, Outcome, 0);
  Dummy := NetCall(NfClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ boite "Jouer en ligne" de GAMENET.DLL ; True quand l'adversaire est la
  (NetSlot : ma place, 0 commence ; NetInf[5] : graine commune) }
Function NetOpen(Id, Title : String) : Boolean;
Var H, K : LongInt; B : Array[0..63] Of Byte;
Begin
  NetOpen := False;
  If Online <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) +
                           'seau TCP/IP (composant R' + Chr(130) + 'seau de l''installation).'),
                           Z2('Jouer en ligne'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Exit;
  End;
  Inc(InDlg);
  H := NetCall(NfLobby, Frame, Z(Id), Z2(Title), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If H <= 0 Then Exit;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := NetCall(NfInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  OppName := 'Adversaire';
  If NfPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If NetCall(NfPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
    Begin
      OppName := '';
      K := 0;
      While (K < 24) And (B[K] <> 0) Do
      Begin
        OppName := OppName + Chr(B[K]);
        Inc(K);
      End;
      If OppName = '' Then OppName := 'Adversaire';
    End;
  End;
  NetOpen := True;
End;

{ trame suivante (jamais d'attente) : 0 rien, -1 connexion perdue, sinon
  son type ; N : taille des donnees }
Function NetNext(Var B : TNetB; Var N : LongInt) : LongInt;
Var T : LongInt; Inf : Array[0..1] Of LongInt;
Begin
  NetNext := 0; N := 0;
  If (Online = 0) Or (NetH = 0) Then Exit;
  Inf[0] := 0; Inf[1] := -1;
  T := NetCall(NfNext, NetH, LongInt(@B), 1024, LongInt(@Inf));
  If T < 0 Then
  Begin
    Dummy := NetCall(NfClose, NetH, 0, 0, 0);
    NetH := 0; Online := 0;
    NetNext := -1;
    Exit;
  End;
  N := Inf[0];
  NetNext := T;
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

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function ISqrt(N : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  X := N;
  Y := (X + 1) Div 2;
  While Y < X Do
  Begin
    X := Y;
    Y := (X + N Div X) Div 2;
  End;
  ISqrt := X;
End;

{ ==================================================================== }
{ Image de la table                                                     }
{ ==================================================================== }

Procedure InitBmi;
Const
  Pal : Array[0..19] Of LongInt = (
    $000000, $FFFFFF, $00804A, $006A3C, $7A3E14, $4A2208, $A8642C, $F2C810,
    $1840C8, $E02424, $7424A8, $F07818, $28A048, $801C1C, $606060, $F0E8C8,
    $D8B070, $3050A0, $C8F0D0, $00703F);
Var I, A : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 19 Do
  Begin
    A := LongInt(@Bmi) + 16 + I * 4;
    WrB(A, Pal[I] And 255);
    WrB(A + 1, (Pal[I] Shr 8) And 255);
    WrB(A + 2, (Pal[I] Shr 16) And 255);
  End;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Span(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
  If (Y < 0) Or (Y >= BH) Then Exit;
  If X1 < 0 Then X1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If X2 < X1 Then Exit;
  A := (BH - 1 - Y) * BW;
  For X := X1 To X2 Do Fb[A + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do Span(X1, X2, Y, C);
End;

Procedure DiscB(X, Y, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    Span(X - W, X + W, Y + Dy, C);
  End;
End;

Procedure CircleB(X, Y, R, C : LongInt);
Var Dy, W, Pw : LongInt;
Begin
  Pw := 0;
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    Pix(X - W, Y + Dy, C); Pix(X + W, Y + Dy, C);
    If (Dy = -R) Or (Dy = R) Then Span(X - W, X + W, Y + Dy, C);
  End;
End;

Procedure LineB(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    Pix(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Exit;
    E2 := 2 * E;
    If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  End;
End;

{ chiffres de 3 x 5 pour les numeros des boules }
Const
  Dig : Array[0..9] Of LongInt = ($7B6F, $2C97, $73E7, $73CF, $5BC9, $79CF, $79EF, $7249, $7BEF, $7BCF);

Procedure Digit(X, Y, D, C : LongInt);
Var R, K : LongInt;
Begin
  For R := 0 To 4 Do
    For K := 0 To 2 Do
      If (Dig[D] And (1 Shl (14 - R * 3 - K))) <> 0 Then Pix(X + K, Y + R, C);
End;

Function BallColor(N : LongInt) : LongInt;
Begin
  Case N Mod 8 Of
    1 : BallColor := P_YEL;
    2 : BallColor := P_BLU;
    3 : BallColor := P_RED;
    4 : BallColor := P_PUR;
    5 : BallColor := P_ORA;
    6 : BallColor := P_GRN;
    7 : BallColor := P_MAR;
  Else
    BallColor := P_BLACK;
  End;
End;

{ boule N centree en (X, Y) (pixels) }
Procedure DrawBall(X, Y, N : LongInt);
Var Dy, W, C : LongInt;
Begin
  DiscB(X + 1, Y + 2, Rb, P_CLOTHD);       { ombre }
  DiscB(X, Y, Rb, P_BLACK);
  C := BallColor(N);
  If N = 0 Then DiscB(X, Y, Rb - 1, P_WHITE)
  Else If N <= 8 Then DiscB(X, Y, Rb - 1, C)
  Else
  Begin
    { rayee : blanche avec une bande de couleur }
    DiscB(X, Y, Rb - 1, P_WHITE);
    For Dy := -4 To 4 Do
    Begin
      W := 0;
      While (W + 1) * (W + 1) + Dy * Dy <= (Rb - 1) * (Rb - 1) + Rb - 1 Do Inc(W);
      Span(X - W, X + W, Y + Dy, C);
    End;
  End;
  If N > 0 Then
  Begin
    DiscB(X, Y, 3, P_WHITE);
    If N >= 10 Then
    Begin
      Digit(X - 3, Y - 2, 1, P_BLACK); Digit(X + 1, Y - 2, N - 10, P_BLACK);
    End
    Else Digit(X - 1, Y - 2, N, P_BLACK);
  End;
  Pix(X - 3, Y - 4, P_WHITE); Pix(X - 4, Y - 3, P_WHITE); Pix(X - 3, Y - 3, P_WHITE);
End;

{ fond fixe : bois, bandes, tapis, mouches, poches }
Procedure BuildBg;
Var K, X, Y : LongInt;
Begin
  Rect(0, 0, BW - 1, BH - 1, P_WOOD);
  Rect(0, 0, BW - 1, 1, P_WOODD); Rect(0, BH - 2, BW - 1, BH - 1, P_WOODD);
  Rect(0, 0, 1, BH - 1, P_WOODD); Rect(BW - 2, 0, BW - 1, BH - 1, P_WOODD);
  Rect(3, 3, BW - 4, 4, P_WOODL); Rect(3, 3, 4, BH - 4, P_WOODL);
  { bandes (un peu plus foncees que le tapis) }
  Rect(CL - 6, CT - 6, CR + 6, CB + 6, P_CUSH);
  Rect(CL, CT, CR, CB, P_CLOTH);
  { ligne de casse et points }
  X := CL + (CR - CL) Div 4;
  For Y := CT + 2 To CB - 2 Do If Y Mod 3 <> 0 Then Pix(X, Y, P_CLOTHD);
  DiscB(X, (CT + CB) Div 2, 1, P_CLOTHD);
  DiscB(CL + 3 * (CR - CL) Div 4, (CT + CB) Div 2, 1, P_CLOTHD);
  { mouches sur le bois }
  For K := 1 To 7 Do
    If K <> 4 Then
    Begin
      X := CL + K * (CR - CL) Div 8;
      DiscB(X, 9, 1, P_IVORY); DiscB(X, BH - 10, 1, P_IVORY);
    End;
  For K := 1 To 3 Do
  Begin
    Y := CT + K * (CB - CT) Div 4;
    DiscB(9, Y, 1, P_IVORY); DiscB(BW - 10, Y, 1, P_IVORY);
  End;
  { poches }
  For K := 0 To 5 Do
  Begin
    DiscB(PkX[K], PkY[K], 13, P_WOODD);
    DiscB(PkX[K], PkY[K], 11, P_BLACK);
  End;
  Move(Fb, Bg, SizeOf(Fb));
End;

{ ==================================================================== }
{ Physique (positions et vitesses en 1/64 de pixel, 4 sous-pas par top) }
{ ==================================================================== }

Procedure InitPockets;
Begin
  PkX[0] := CL - 2; PkY[0] := CT - 2;
  PkX[1] := (CL + CR) Div 2; PkY[1] := CT - 5;
  PkX[2] := CR + 2; PkY[2] := CT - 2;
  PkX[3] := CL - 2; PkY[3] := CB + 2;
  PkX[4] := (CL + CR) Div 2; PkY[4] := CB + 5;
  PkX[5] := CR + 2; PkY[5] := CB + 2;
  PkR[0] := 20; PkR[2] := 20; PkR[3] := 20; PkR[5] := 20;
  PkR[1] := 17; PkR[4] := 17;
End;

Function IsOwn(P, N : LongInt) : Boolean;
Begin
  If Group[P] = 1 Then IsOwn := (N >= 1) And (N <= 7)
  Else If Group[P] = 2 Then IsOwn := (N >= 9) And (N <= 15)
  Else IsOwn := (N >= 1) And (N <= 15) And (N <> 8);
End;

Function OwnLeft(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  If Group[P] = 0 Then
  Begin
    OwnLeft := 7;
    Exit;
  End;
  For K := 1 To 15 Do If (BAct[K] <> 0) And (K <> 8) And IsOwn(P, K) Then Inc(N);
  OwnLeft := N;
End;

{ remet la blanche sur son point (decalee si la place est prise) }
Procedure SpotCue;
Var X, Y, K : LongInt; Free : Boolean;
Begin
  X := CL + (CR - CL) Div 4; Y := (CT + CB) Div 2;
  Repeat
    Free := True;
    For K := 1 To NB - 1 Do
      If BAct[K] <> 0 Then
        If (Abs(BX[K] Div Sh - X) < 2 * Rb + 1) And (Abs(BY[K] Div Sh - Y) < 2 * Rb + 1) Then Free := False;
    If Not Free Then X := X - 3;
  Until Free Or (X < CL + Rb);
  BX[0] := X * Sh; BY[0] := Y * Sh; VX[0] := 0; VY[0] := 0; BAct[0] := 1;
End;

Procedure Rack;
Var Slot, Pool : Array[0..14] Of LongInt; R, C, K, N, I, J, T, Fx, Fy, Ss : LongInt;
Begin
  { triangle : la 8 au milieu, une pleine et une rayee aux coins arriere }
  N := 0;
  For K := 1 To 15 Do
    If (K <> 8) And (K <> 1) And (K <> 9) Then
    Begin
      Pool[N] := K; Inc(N);
    End;
  For I := N - 1 DownTo 1 Do
  Begin
    J := Rnd(I + 1);
    T := Pool[I]; Pool[I] := Pool[J]; Pool[J] := T;
  End;
  K := 0;
  For I := 0 To 14 Do
  Begin
    If I = 4 Then Slot[I] := 8
    Else If I = 10 Then Slot[I] := 1
    Else If I = 14 Then Slot[I] := 9
    Else
    Begin
      Slot[I] := Pool[K]; Inc(K);
    End;
  End;
  Fx := (CL + 3 * (CR - CL) Div 4) * Sh; Fy := ((CT + CB) Div 2) * Sh;
  Ss := (2 * Rb + 1) * Sh;
  I := 0;
  For R := 0 To 4 Do
    For C := 0 To R Do
    Begin
      K := Slot[I];
      BX[K] := Fx + R * Ss * 866 Div 1000;
      BY[K] := Fy + (2 * C - R) * Ss Div 2;
      VX[K] := 0; VY[K] := 0; BAct[K] := 1;
      Inc(I);
    End;
  SpotCue;
End;

Procedure Collide(I, J : LongInt);
Var Dx, Dy, D2, D, Nx, Ny, Rel, Ov, Mn : LongInt;
Begin
  Mn := 2 * Rb * Sh;
  Dx := BX[J] - BX[I]; Dy := BY[J] - BY[I];
  If (Abs(Dx) >= Mn) Or (Abs(Dy) >= Mn) Then Exit;
  D2 := Dx * Dx + Dy * Dy;
  If D2 >= Mn * Mn Then Exit;
  D := ISqrt(D2);
  If D < 1 Then
  Begin
    D := 1; Dx := 1;
  End;
  Nx := Dx * 1024 Div D; Ny := Dy * 1024 Div D;
  { separer les boules }
  Ov := (Mn - D) Div 2 + 1;
  BX[I] := BX[I] - Ov * Nx Div 1024; BY[I] := BY[I] - Ov * Ny Div 1024;
  BX[J] := BX[J] + Ov * Nx Div 1024; BY[J] := BY[J] + Ov * Ny Div 1024;
  Rel := ((VX[I] - VX[J]) * Nx + (VY[I] - VY[J]) * Ny) Div 1024;
  If Rel <= 0 Then Exit;
  { son du choc, selon la vitesse relative (au plus quatre par tic) }
  If Rel >= 12 Then
  Begin
    Inc(NHitEv);
    If HitsTick < 4 Then
    Begin
      Inc(HitsTick);
      SndAt(SN_HIT + ((I + J) And 1), SubK * 7, 40 + Rel * 216 Div 400);
    End;
  End;
  Rel := Rel * 96 Div 100;
  VX[I] := VX[I] - Rel * Nx Div 1024; VY[I] := VY[I] - Rel * Ny Div 1024;
  VX[J] := VX[J] + Rel * Nx Div 1024; VY[J] := VY[J] + Rel * Ny Div 1024;
  If (FirstHit < 0) And ((I = 0) Or (J = 0)) Then
  Begin
    If I = 0 Then FirstHit := J Else FirstHit := I;
  End;
End;

{ son d'une boule qui frappe une bande a la vitesse V (au plus trois par
  tic) }
Procedure Band(V : LongInt);
Begin
  V := Abs(V);
  If V < 10 Then Exit;
  Inc(NBandEv);
  If BandsTick >= 3 Then Exit;
  Inc(BandsTick);
  SndAt(SN_BAND, SubK * 7, 50 + V * 206 Div 300);
End;

{ un sous-pas ; resultat : nombre de boules en mouvement }
Function Step : LongInt;
Var K, J, S, Ns, N, Lo, Hi, Dx, Dy, P : LongInt;
Begin
  N := 0;
  For K := 0 To NB - 1 Do
    If BAct[K] <> 0 Then
    Begin
      If (VX[K] <> 0) Or (VY[K] <> 0) Then
      Begin
        BX[K] := BX[K] + VX[K]; BY[K] := BY[K] + VY[K];
        { frottement du tapis }
        S := ISqrt(VX[K] * VX[K] + VY[K] * VY[K]);
        Ns := S - S Div 100 - 3;
        If Ns <= 0 Then
        Begin
          VX[K] := 0; VY[K] := 0;
        End
        Else
        Begin
          VX[K] := VX[K] * Ns Div S; VY[K] := VY[K] * Ns Div S;
          Inc(N);
        End;
        { bandes }
        Lo := (CL + Rb) * Sh; Hi := (CR - Rb) * Sh;
        If BX[K] < Lo Then Begin BX[K] := 2 * Lo - BX[K]; Band(VX[K]); VX[K] := -VX[K] * 80 Div 100; End;
        If BX[K] > Hi Then Begin BX[K] := 2 * Hi - BX[K]; Band(VX[K]); VX[K] := -VX[K] * 80 Div 100; End;
        Lo := (CT + Rb) * Sh; Hi := (CB - Rb) * Sh;
        If BY[K] < Lo Then Begin BY[K] := 2 * Lo - BY[K]; Band(VY[K]); VY[K] := -VY[K] * 80 Div 100; End;
        If BY[K] > Hi Then Begin BY[K] := 2 * Hi - BY[K]; Band(VY[K]); VY[K] := -VY[K] * 80 Div 100; End;
        { poches }
        For P := 0 To 5 Do
        Begin
          Dx := BX[K] Div Sh - PkX[P]; Dy := BY[K] Div Sh - PkY[P];
          If Dx * Dx + Dy * Dy < PkR[P] * PkR[P] Then
          Begin
            BAct[K] := 0; VX[K] := 0; VY[K] := 0;
            Inc(NPotEv);
            SndAt(SN_POCKET, SubK * 7, 256);
            If K = 0 Then Scratch := 1
            Else
            Begin
              Potted[NPot] := K; Inc(NPot);
            End;
          End;
        End;
      End;
    End;
  For K := 0 To NB - 2 Do
    If BAct[K] <> 0 Then
      For J := K + 1 To NB - 1 Do
        If BAct[J] <> 0 Then Collide(K, J);
  Step := N;
End;

{ ==================================================================== }
{ Visee                                                                 }
{ ==================================================================== }

Procedure Normalize(Var X, Y : LongInt);
Var L : LongInt;
Begin
  L := ISqrt(X * X + Y * Y);
  If L = 0 Then
  Begin
    X := 1024; Y := 0;
    Exit;
  End;
  X := X * 1024 Div L; Y := Y * 1024 Div L;
End;

{ tourne la visee (C, S : cosinus et sinus * 1024) }
Procedure Rotate(C, S : LongInt);
Var X, Y : LongInt;
Begin
  X := (AimX * C - AimY * S) Div 1024;
  Y := (AimX * S + AimY * C) Div 1024;
  AimX := X; AimY := Y;
  Normalize(AimX, AimY);
End;

{ distance (pixels) que la blanche parcourt avant de toucher une boule
  (Hit = son numero) ou une bande (Hit = -1) }
Function RayHit(Var Hit : LongInt) : LongInt;
Var K, Wx, Wy, Pr, Pp, T, Best, Cx, Cy, Mn : LongInt;
Begin
  Cx := BX[0] Div Sh; Cy := BY[0] Div Sh;
  Best := 2000; Hit := -1;
  If AimX > 0 Then Best := ((CR - Rb) - Cx) * 1024 Div AimX
  Else If AimX < 0 Then Best := ((CL + Rb) - Cx) * 1024 Div AimX;
  If AimY > 0 Then T := ((CB - Rb) - Cy) * 1024 Div AimY
  Else If AimY < 0 Then T := ((CT + Rb) - Cy) * 1024 Div AimY
  Else T := 2000;
  If T < Best Then Best := T;
  Mn := 2 * Rb;
  For K := 1 To NB - 1 Do
    If BAct[K] <> 0 Then
    Begin
      Wx := BX[K] Div Sh - Cx; Wy := BY[K] Div Sh - Cy;
      Pr := (Wx * AimX + Wy * AimY) Div 1024;
      If Pr > 0 Then
      Begin
        Pp := Wx * Wx + Wy * Wy - Pr * Pr;
        If Pp < Mn * Mn Then
        Begin
          T := Pr - ISqrt(Mn * Mn - Pp);
          If T < Best Then
          Begin
            Best := T; Hit := K;
          End;
        End;
      End;
    End;
  If Best < 0 Then Best := 0;
  RayHit := Best;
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
{ Dessin                                                                }
{ ==================================================================== }

Function AnyMoving : Boolean;
Var K : LongInt;
Begin
  AnyMoving := False;
  For K := 0 To NB - 1 Do
    If (BAct[K] <> 0) And ((VX[K] <> 0) Or (VY[K] <> 0)) Then AnyMoving := True;
End;

Function Aiming : Boolean;
Begin
  Aiming := (Over = 0) And (Moving = 0) And (BAct[0] <> 0);
End;

Function IsCpu(P : LongInt) : Boolean;
Begin
  IsCpu := (AutoAll <> 0) Or ((Mode = 0) And (P = 2));
End;

{ attente de l'ordinateur avant de tirer (tics) et moment ou il vise :
  plus long en demonstration (la visee se voit 0,9 s) }
Function CpuWaitStart : LongInt;
Begin
  If AutoAll <> 0 Then CpuWaitStart := DemoWaitShot Else CpuWaitStart := 12;
End;

Function PlanAt : LongInt;
Begin
  If AutoAll <> 0 Then PlanAt := DemoPlanAt Else PlanAt := 8;
End;

{ prefixe des messages pendant la demonstration }
Function DemoTag : String;
Begin
  If AutoAll <> 0 Then DemoTag := 'D' + Chr(130) + 'monstration : ' Else DemoTag := '';
End;

{ queue, ligne de visee et boule fantome }
Procedure DrawCue;
Var Cx, Cy, D, K, X1, Y1, X2, Y2, Px, Py, Hit, Gx, Gy, Back : LongInt;
Begin
  Cx := BX[0] Div Sh; Cy := BY[0] Div Sh;
  If (Guide <> 0) And Not (IsCpu(Turn) And (CpuAim = 0)) Then
  Begin
    D := RayHit(Hit);
    K := Rb + 4;
    While K < D Do
    Begin
      Pix(Cx + AimX * K Div 1024, Cy + AimY * K Div 1024, P_GUIDE);
      K := K + 5;
    End;
    Gx := Cx + AimX * D Div 1024; Gy := Cy + AimY * D Div 1024;
    If Hit >= 0 Then CircleB(Gx, Gy, Rb, P_GUIDE);
  End;
  { queue : derriere la blanche, reculee selon la puissance }
  Back := Rb + 3 + Power * 2;
  Px := -AimY; Py := AimX;   { perpendiculaire }
  X1 := Cx - AimX * Back Div 1024; Y1 := Cy - AimY * Back Div 1024;
  X2 := Cx - AimX * (Back + 170) Div 1024; Y2 := Cy - AimY * (Back + 170) Div 1024;
  For K := -1 To 1 Do
    LineB(X1 + Px * K Div 1024, Y1 + Py * K Div 1024, X2 + Px * K Div 1024, Y2 + Py * K Div 1024, P_TAN);
  LineB(X1 + Px * 2 Div 1024 - AimX * 60 Div 1024, Y1 + Py * 2 Div 1024 - AimY * 60 Div 1024,
        X2 + Px * 2 Div 1024, Y2 + Py * 2 Div 1024, P_WOODD);
  LineB(X1 - Px * 2 Div 1024 - AimX * 60 Div 1024, Y1 - Py * 2 Div 1024 - AimY * 60 Div 1024,
        X2 - Px * 2 Div 1024, Y2 - Py * 2 Div 1024, P_WOODD);
  For K := -1 To 1 Do
    LineB(X1 + Px * K Div 1024, Y1 + Py * K Div 1024, X1 + Px * K Div 1024 - AimX * 4 Div 1024,
          Y1 + Py * K Div 1024 - AimY * 4 Div 1024, P_TIP);
End;

Procedure Render;
Var K : LongInt;
Begin
  Move(Bg, Fb, SizeOf(Fb));
  For K := NB - 1 DownTo 0 Do
    If BAct[K] <> 0 Then DrawBall(BX[K] Div Sh, BY[K] Div Sh, K);
  If Aiming Then DrawCue;
End;

{ ne redessine que le rectangle ou des boules ont bouge (pendant le
  roulement) ; resultat : False s'il faut tout redessiner }
Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure RememberBalls;
Var K : LongInt;
Begin
  For K := 0 To NB - 1 Do
    If BAct[K] <> 0 Then
    Begin
      LX[K] := BX[K] Div Sh; LY[K] := BY[K] Div Sh;
    End
    Else LX[K] := -100;
End;

Procedure ShowMoving(H : LongInt);
Var K, X, Y, X1, Y1, X2, Y2, A : LongInt;
Begin
  X1 := BW; Y1 := BH; X2 := -1; Y2 := -1;
  For K := 0 To NB - 1 Do
  Begin
    If BAct[K] <> 0 Then
    Begin
      X := BX[K] Div Sh; Y := BY[K] Div Sh;
    End
    Else
    Begin
      X := -100; Y := -100;
    End;
    If (X <> LX[K]) Or (Y <> LY[K]) Then
    Begin
      If X >= 0 Then
      Begin
        If X - Rb - 1 < X1 Then X1 := X - Rb - 1;
        If X + Rb + 3 > X2 Then X2 := X + Rb + 3;
        If Y - Rb - 1 < Y1 Then Y1 := Y - Rb - 1;
        If Y + Rb + 3 > Y2 Then Y2 := Y + Rb + 3;
      End;
      If LX[K] >= 0 Then
      Begin
        If LX[K] - Rb - 1 < X1 Then X1 := LX[K] - Rb - 1;
        If LX[K] + Rb + 3 > X2 Then X2 := LX[K] + Rb + 3;
        If LY[K] - Rb - 1 < Y1 Then Y1 := LY[K] - Rb - 1;
        If LY[K] + Rb + 3 > Y2 Then Y2 := LY[K] + Rb + 3;
      End;
    End;
  End;
  If X2 < 0 Then Exit;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  { fond du rectangle, puis les boules qui le touchent }
  For Y := Y1 To Y2 Do
  Begin
    A := (BH - 1 - Y) * BW + X1;
    Move(Bg[A], Fb[A], X2 - X1 + 1);
  End;
  For K := NB - 1 DownTo 0 Do
    If BAct[K] <> 0 Then
    Begin
      X := BX[K] Div Sh; Y := BY[K] Div Sh;
      If (X + Rb + 3 >= X1) And (X - Rb - 1 <= X2) And (Y + Rb + 3 >= Y1) And (Y - Rb - 1 <= Y2) Then
        DrawBall(X, Y, K);
    End;
  RememberBalls;
  BlitRect(H, X1, Y1, X2, Y2);
End;

Procedure Blit(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - BH; P[2] := OX + BW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Function GroupName(P : LongInt) : String;
Begin
  Case Group[P] Of
    1 : GroupName := 'pleines (1-7)';
    2 : GroupName := 'ray' + Chr(130) + 'es (9-15)';
  Else
    GroupName := Chr(133) + ' d' + Chr(130) + 'terminer';
  End;
End;

Function PlayerName(P : LongInt) : String;
Begin
  If AutoAll <> 0 Then PlayerName := 'Ordinateur ' + IStr(P)
  Else If (Mode = 2) And (P = MyP) Then PlayerName := 'Vous'
  Else If Mode = 2 Then PlayerName := Copy(OppName, 1, 20)
  Else If (Mode = 0) And (P = 2) Then PlayerName := 'Ordinateur'
  Else If Mode = 0 Then PlayerName := 'Vous'
  Else PlayerName := 'Joueur ' + IStr(P);
End;

Procedure PlayerBox(X, P : LongInt);
Var K, N, Bx0 : LongInt;
Begin
  FBar(X, 336, X + 199, 393, CLR_WHITE);
  Edge(X, 336, X + 199, 393, CLR_DARKGRAY, CLR_WHITE);
  If (Turn = P) And (Over = 0) Then
  Begin
    Edge(X + 1, 337, X + 198, 392, CLR_BLUE, CLR_BLUE);
    Edge(X + 2, 338, X + 197, 391, CLR_BLUE, CLR_BLUE);
  End;
  OutTxt(X + 8, 340, PlayerName(P), CLR_BLACK, CLR_WHITE);
  OutTxt(X + 8, 356, GroupName(P), CLR_DARKBLUE, CLR_WHITE);
  { boules qui restent a empocher }
  N := 0; Bx0 := X + 12;
  If Group[P] <> 0 Then
    For K := 1 To 15 Do
      If (K <> 8) And IsOwn(P, K) And (BAct[K] <> 0) Then
      Begin
        Disc(Bx0 + N * 14, 382, 5, CLR_BLACK);
        If K < 8 Then Disc(Bx0 + N * 14, 382, 4, CLR_YELLOW) Else Disc(Bx0 + N * 14, 382, 4, CLR_WHITE);
        If K > 8 Then FBar(Bx0 + N * 14 - 3, 381, Bx0 + N * 14 + 3, 383, CLR_RED);
        Inc(N);
      End;
  If (Group[P] <> 0) And (N = 0) Then OutTxt(X + 8, 374, 'puis la 8 !', CLR_RED, CLR_WHITE);
End;

Procedure PowerBar;
Var W : LongInt;
Begin
  OutTxt(216, 340, 'Puissance', CLR_BLACK, CLR_PALEGRAY);
  Edge(216, 360, 383, 377, CLR_DARKGRAY, CLR_WHITE);
  FBar(217, 361, 382, 376, CLR_WHITE);
  W := 165 * Power Div MaxPow;
  If W > 0 Then
  Begin
    If Power > 22 Then FBar(217, 361, 216 + W, 376, CLR_RED)
    Else If Power > 12 Then FBar(217, 361, 216 + W, 376, CLR_YELLOW)
    Else FBar(217, 361, 216 + W, 376, CLR_GREEN);
  End;
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  If (AutoAll <> 0) And (Msg = '') Then OutTxt(8, CH - 19, 'D' + Chr(130) + 'monstration', CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(8, CH - 19, DemoTag + Msg, CLR_BLACK, CLR_PALEGRAY);
  LMsg := Msg;
End;

Procedure DrawInfo;
Begin
  PlayerBox(8, 1);
  PlayerBox(392, 2);
  FBar(208, 336, 391, 393, CLR_PALEGRAY);
  PowerBar;
  DrawStatus;
End;

{ montre la table (et le panneau si All) sans effacer la fenetre }
Procedure Show(All : Boolean);
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If (Moving <> 0) And (FullNext = 0) And Not All Then ShowMoving(Hps)
  Else
  Begin
    Render;
    RememberBalls;
    Blit(Hps);
    FullNext := 0;
  End;
  If All Then DrawInfo
  Else
  Begin
    FBar(208, 336, 391, 393, CLR_PALEGRAY);
    PowerBar;
    If Msg <> LMsg Then DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Render;
  RememberBalls;
  Blit(Hps);
  DrawInfo;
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
Begin
  SetMark(CM_VSCPU, Mode = 0); SetMark(CM_TWO, Mode = 1);
  SetMark(CM_EASY, Level = 0); SetMark(CM_NORMAL, Level = 1);
  SetMark(CM_GUIDE, Guide <> 0);
  SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  SetMark(CM_PAD1, PadIdx = 0); SetMark(CM_PAD2, PadIdx = 1);
  SetMark(CM_PAD3, PadIdx = 2); SetMark(CM_PAD4, PadIdx = 3);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then Dummy := WinSetWindowText(Frame, Z('Billard - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Billard'));
End;

Procedure TurnMsg;
Begin
  If IsCpu(Turn) Then Msg := PlayerName(Turn) + ' vise...'
  Else If (Mode = 2) And (Online = 0) Then Msg := 'Partie en ligne termin' + Chr(130) + 'e.'
  Else If (Mode = 2) And (Turn = MyP) Then Msg := 'En ligne contre ' + OppName + ' : ' + Chr(133) +
    ' vous de jouer.'
  Else If Mode = 2 Then Msg := 'En ligne contre ' + OppName + ' : au tour de ' + OppName + '.'
  Else If Mode = 0 Then Msg := 'A vous : visez avec la souris, maintenez le bouton pour la puissance, rel' + Chr(131) +
    'chez.'
  Else Msg := 'Au tour de ' + PlayerName(Turn) + ' (' + GroupName(Turn) + ').';
End;

Procedure NewGame;
Var K : LongInt;
Begin
  For K := 0 To NB - 1 Do BAct[K] := 0;
  Rack;
  Group[1] := 0; Group[2] := 0;
  Turn := 1; Over := 0; Moving := 0; Charging := 0; Power := 0; Break1 := 1; Winner := 0; FoulRow := 0;
  AimX := 1024; AimY := 0; CpuAim := 0;
  Wait := 0;
  If IsCpu(Turn) Then Wait := CpuWaitStart - 2;
  { les boules rassemblees dans le triangle }
  For K := 0 To 5 Do SndAt(SN_HIT + (K And 1), K * 45, 110 - K * 12);
  SndFlush;
  TurnMsg;
  If Not IsCpu(Turn) Then Msg := 'Casse : ' + Msg;
  Redraw;
End;

Procedure Shoot;
Begin
  If Not Aiming Then Exit;
  If Power < 1 Then Power := 1;
  VX[0] := AimX * Power * 22 Div 1024;
  VY[0] := AimY * Power * 22 Div 1024;
  NPot := 0; FirstHit := -1; Scratch := 0;
  OwnBefore := OwnLeft(Turn);
  { choc de la queue, plus fort selon la puissance ; vibration (joueur) }
  Inc(NShots);
  SndAt(SN_CUE, 0, 70 + Power * 186 Div MaxPow);
  SndFlush;
  If Not IsCpu(Turn) Then PadRumble(60 + Power * 190 Div MaxPow, 0, 4);
  Moving := 1; Charging := 0; CpuAim := 0; FullNext := 1;
  Msg := '';
  ShotMine := 0;
  If (Online <> 0) And (Turn = MyP) Then
  Begin
    { mon tir : direction et puissance a l'adversaire ('S') }
    ShotMine := 1;
    NetBuf[0] := Ord('S');
    NetPut32(1, AimX); NetPut32(5, AimY); NetBuf[9] := Power;
    NetPut(10);
  End;
End;

{ positions finales apres mon coup ('P') : l'autre poste se recale }
Procedure NetSendPos;
Var K : LongInt;
Begin
  If (Online = 0) Or (ShotMine = 0) Then Exit;
  ShotMine := 0;
  NetBuf[0] := Ord('P'); NetBuf[1] := Turn; NetBuf[2] := Group[1]; NetBuf[3] := Group[2]; NetBuf[4] := Break1;
  For K := 0 To NB - 1 Do
  Begin
    NetBuf[5 + K * 9] := BAct[K];
    NetPut32(6 + K * 9, BX[K]); NetPut32(10 + K * 9, BY[K]);
  End;
  NetPut(5 + NB * 9);
End;

Procedure GameOver(W : LongInt; Why : String);
Begin
  Over := 1; Winner := W; Wait := 0;
  { victoire ; defaite contre l'ordinateur (ou en ligne) }
  If ((Mode = 0) And (AutoAll = 0) And (W = 2)) Or ((Mode = 2) And (W <> MyP)) Then LastEnd := SN_LOSE
  Else LastEnd := SN_WIN;
  SndAt(LastEnd, 250, 256);
  SndFlush;
  Msg := Why + ' ' + PlayerName(W) + ' gagne la partie.  F2 : nouvelle partie.';
  If Mode = 2 Then
  Begin
    { partie en ligne : resultat au serveur, pas de nouvelle partie ici }
    If W = MyP Then NetClose(1, 1) Else NetClose(0, 0);
    Dummy := WinStopTimer(Hab, Client, 2);
    If W = MyP Then Msg := Why + ' Vous gagnez la partie en ligne !'
    Else Msg := Why + ' ' + OppName + ' gagne la partie en ligne.';
    Show(True);
    Dummy := Ask(Msg, 'Billard en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  Show(True);
  If (AutoAll = 0) And (TestMode = 0) Then
    If Ask(Why + Chr(10) + PlayerName(W) + ' gagne la partie.' + Chr(10) + Chr(10) + 'Une nouvelle partie ?',
           'Billard', MB_YESNO Or MB_QUERY) = MBID_YES Then NewGame;
End;

{ fin d'un coup : fautes, attribution des groupes, joueur suivant }
Procedure EndShot;
Var K, B, Opp, Own : LongInt; Foul, Keep, Eight : Boolean; Why : String;
Begin
  Moving := 0;
  Opp := 3 - Turn;
  Foul := False; Why := '';
  Eight := False;
  For K := 0 To NPot - 1 Do If Potted[K] = 8 Then Eight := True;
  If Scratch <> 0 Then
  Begin
    Foul := True; Why := 'Faute : la blanche est empoch' + Chr(130) + 'e.';
  End
  Else If FirstHit < 0 Then
  Begin
    Foul := True; Why := 'Faute : aucune boule touch' + Chr(130) + 'e.';
  End
  Else If (Break1 = 0) And (Group[Turn] <> 0) And Not IsOwn(Turn, FirstHit) And
          Not ((FirstHit = 8) And (OwnBefore = 0)) Then
  Begin
    Foul := True; Why := 'Faute : la premi' + Chr(138) + 're boule touch' + Chr(130) + 'e n''est pas des v' +
      Chr(147) + 'tres.';
  End;
  If Eight Then
  Begin
    If (Group[Turn] <> 0) And (OwnBefore = 0) And Not Foul Then
      GameOver(Turn, 'La 8 est empoch' + Chr(130) + 'e !')
    Else
      GameOver(Opp, 'La 8 est empoch' + Chr(130) + 'e trop t' + Chr(147) + 't ou avec une faute.');
    Exit;
  End;
  { faute : deux notes graves, vibration si le tireur est le joueur }
  If Foul Then Inc(FoulRow) Else FoulRow := 0;
  If Foul Then
  Begin
    Inc(NFoulEv);
    SndAt(SN_FOUL, 120, 230);
    If Not IsCpu(Turn) Then PadRumble(0, 160, 6);
  End;
  { table ouverte : la premiere boule empochee donne le groupe }
  If (Group[Turn] = 0) And (Break1 = 0) And Not Foul Then
    For K := NPot - 1 DownTo 0 Do
    Begin
      B := Potted[K];
      If B < 8 Then Begin Group[Turn] := 1; Group[Opp] := 2; End
      Else If B > 8 Then Begin Group[Turn] := 2; Group[Opp] := 1; End;
    End;
  Own := 0;
  For K := 0 To NPot - 1 Do If IsOwn(Turn, Potted[K]) Then Inc(Own);
  If Break1 <> 0 Then Own := NPot;
  Break1 := 0;
  Keep := (Not Foul) And (Own > 0);
  If Scratch <> 0 Then SpotCue;
  If NPot > 0 Then
  Begin
    If NPot = 1 Then Msg := 'Boule ' + IStr(Potted[0]) + ' empoch' + Chr(130) + 'e. '
    Else Msg := IStr(NPot) + ' boules empoch' + Chr(130) + 'es. ';
  End
  Else Msg := '';
  If Foul Then Msg := Why + ' '
  Else If Group[Turn] <> 0 Then
    If (NPot > 0) And (Own = 0) Then Msg := Msg + '(pas des v' + Chr(147) + 'tres) ';
  If Not Keep Then Turn := Opp;
  If (Mode = 2) And (Turn = MyP) Then Msg := Msg + 'A vous de jouer.'
  Else If Keep Then Msg := Msg + PlayerName(Turn) + ' rejoue.'
  Else Msg := Msg + 'Au tour de ' + PlayerName(Turn) + '.';
  Power := 0;
  If IsCpu(Turn) Then Wait := CpuWaitStart Else Wait := 0;
  If Mode = 2 Then NetSendPos;
  { demonstration : douze fautes de suite (boules hors de portee des deux
    cotes), on passe a une autre partie }
  If (AutoAll <> 0) And (Over = 0) And (FoulRow >= 12) Then
  Begin
    Inc(NStuck);
    NewGame;
    Msg := 'Partie enlis' + Chr(130) + 'e : nouvelle partie. ' + Msg;
  End;
  Show(True);
End;

{ ==================================================================== }
{ Ordinateur                                                            }
{ ==================================================================== }

{ un segment (A -> B, pixels) est-il libre de boules (sauf E1, E2) ? }
Function PathFree(Ax, Ay, Bx0, By0, E1, E2 : LongInt) : Boolean;
Var K, Dx, Dy, L, Wx, Wy, Pr, Pp, Mn : LongInt;
Begin
  PathFree := True;
  Dx := Bx0 - Ax; Dy := By0 - Ay;
  L := ISqrt(Dx * Dx + Dy * Dy);
  If L = 0 Then Exit;
  Mn := 2 * Rb + 1;
  For K := 0 To NB - 1 Do
    If (BAct[K] <> 0) And (K <> E1) And (K <> E2) Then
    Begin
      Wx := BX[K] Div Sh - Ax; Wy := BY[K] Div Sh - Ay;
      Pr := (Wx * Dx + Wy * Dy) Div L;
      If (Pr > 0) And (Pr < L) Then
      Begin
        Pp := Wx * Wx + Wy * Wy - Pr * Pr;
        If Pp < Mn * Mn Then PathFree := False;
      End;
    End;
End;

{ choisit la visee et la puissance de l'ordinateur }
{ vitesse d'une boule lancee a V apres D pixels (meme frottement que Step ;
  0 si elle s'arrete avant) }
Function SpeedAfter(V, D : LongInt) : LongInt;
Var Dd : LongInt;
Begin
  Dd := D * Sh;
  While (Dd > 0) And (V > 0) Do
  Begin
    Dd := Dd - V;
    V := V - V Div 100 - 3;
  End;
  If V < 0 Then V := 0;
  SpeedAfter := V;
End;

{ demande 193 : puissance qui suffit (avec une marge) pour que la blanche
  parcoure Lc pixels puis que la boule visee, frappee avec la coupe Cs
  (cosinus * 1024), parcoure encore Lt pixels (Lt = 0 : la blanche seule
  doit aller a Lc) ; MaxPow + 1 si meme la force 30 ne suffit pas. Avant,
  la formule de CpuPlan sous-estimait les coups longs et ne savait pas
  qu'un coup etait hors de portee : la blanche s'arretait souvent avant
  la boule (faute), et deux ordinateurs pouvaient se renvoyer ces fautes
  sans fin. }
Function PowFor(Lc, Lt, Cs : LongInt) : LongInt;
Var P, V : LongInt;
Begin
  P := 1;
  Repeat
    V := SpeedAfter(P * 22, Lc);
    If (V > 0) And (Lt > 0) Then V := SpeedAfter(V * Cs Div 1024 * 96 Div 100, Lt);
    If V > 0 Then
    Begin
      P := P + 2 + P Div 6;
      If P > MaxPow Then P := MaxPow;
      PowFor := P;
      Exit;
    End;
    Inc(P);
  Until P > MaxPow;
  PowFor := MaxPow + 1;
End;

Procedure CpuPlan;
Var K, P, Tx, Ty, Ux, Uy, Gx, Gy, Cx, Cy, Dx, Dy, Lc, Lt, Cs, Sc, Best, BAx, BAy, BPw, E, Tgt, Pw : LongInt;
Begin
  Cx := BX[0] Div Sh; Cy := BY[0] Div Sh;
  Best := -1000000; BAx := 1024; BAy := 0; BPw := 12; Pw := 0;
  If Break1 <> 0 Then
  Begin
    { casse : plein dans la boule de tete, fort }
    Dx := BX[1] Div Sh; Dy := 0;
    For K := 1 To 15 Do If (BAct[K] <> 0) And (BX[K] Div Sh < Dx + 100) Then
      If BX[K] < BX[1] Then Dx := BX[K] Div Sh;
    BAx := (CL + 3 * (CR - CL) Div 4) - Cx; BAy := ((CT + CB) Div 2) - Cy;
    Normalize(BAx, BAy);
    BPw := MaxPow;
  End
  Else
  Begin
    For K := 1 To 15 Do
      If BAct[K] <> 0 Then
      Begin
        If K = 8 Then Tgt := Ord(OwnLeft(Turn) = 0) Else If Group[Turn] = 0 Then Tgt := 1
        Else Tgt := Ord(IsOwn(Turn, K));
        If Tgt <> 0 Then
          For P := 0 To 5 Do
          Begin
            Tx := BX[K] Div Sh; Ty := BY[K] Div Sh;
            Ux := PkX[P] - Tx; Uy := PkY[P] - Ty;
            Lt := ISqrt(Ux * Ux + Uy * Uy);
            Normalize(Ux, Uy);
            Gx := Tx - Ux * 2 * Rb Div 1024; Gy := Ty - Uy * 2 * Rb Div 1024;
            Dx := Gx - Cx; Dy := Gy - Cy;
            Lc := ISqrt(Dx * Dx + Dy * Dy);
            If Lc > 4 Then
            Begin
              Cs := (Dx * Ux + Dy * Uy) Div Lc;      { cosinus de la coupe * 1024 }
              If (Cs > 300) And PathFree(Cx, Cy, Gx, Gy, 0, K) And PathFree(Tx, Ty, PkX[P], PkY[P], K, 0) Then
              Begin
                Sc := Cs - (Lc + Lt) Div 2;
                { seulement les coups a portee (demande 193) }
                If Sc > Best Then Pw := PowFor(Lc, Lt + 12, Cs);
                If (Sc > Best) And (Pw <= MaxPow) Then
                Begin
                  Best := Sc; BAx := Dx; BAy := Dy;
                  BPw := Pw;
                End;
              End;
            End;
          End;
      End;
    If Best = -1000000 Then
    Begin
      { aucun coup franc : toucher une de ses boules (coup de securite) }
      For K := 1 To 15 Do
        If (BAct[K] <> 0) And (IsOwn(Turn, K) Or ((K = 8) And (OwnLeft(Turn) = 0))) Then
        Begin
          Dx := BX[K] Div Sh - Cx; Dy := BY[K] Div Sh - Cy;
          Lc := ISqrt(Dx * Dx + Dy * Dy);
          If -Lc > Best Then
          Begin
            Best := -Lc; BAx := Dx; BAy := Dy; BPw := PowFor(Lc + 40, 0, 1024);
          End;
        End;
      { ses boules sont hors de portee : la blanche reste ou elle est (petit
        coup), l'adversaire jouera d'ici ; pas deux fois de suite }
      If (BPw > MaxPow) And (FoulRow < 2) Then BPw := 3;
    End;
    Normalize(BAx, BAy);
  End;
  { imprecision selon le niveau }
  If Level = 0 Then E := 40 Else E := 10;
  E := Rnd(2 * E + 1) - E;
  AimX := BAx - BAy * E Div 1024; AimY := BAy + BAx * E Div 1024;
  Normalize(AimX, AimY);
  If BPw > MaxPow Then BPw := MaxPow;
  If BPw < 6 Then BPw := 6;
  Power := BPw;
End;

Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';

Procedure TimerTick;
Var K : LongInt;
Begin
  If Over <> 0 Then
  Begin
    If AutoAll <> 0 Then
    Begin
      { demonstration : la partie suivante 4 s plus tard }
      Inc(Wait);
      If Wait > DemoWaitGame Then NewGame;
    End;
    Exit;
  End;
  If Moving <> 0 Then
  Begin
    For K := 1 To 4 Do
    Begin
      SubK := K - 1;
      Dummy := Step;
    End;
    If Not AnyMoving Then EndShot Else Show(False);
    Exit;
  End;
  If Charging <> 0 Then
  Begin
    Power := Power + PowDir;
    If Power >= MaxPow Then Begin Power := MaxPow; PowDir := -1; End;
    If Power <= 1 Then Begin Power := 1; PowDir := 1; End;
    Show(False);
    Exit;
  End;
  If IsCpu(Turn) Then
  Begin
    If Wait > 0 Then Dec(Wait);
    If Wait = PlanAt Then
    Begin
      CpuPlan;
      CpuAim := 1;
      Msg := PlayerName(Turn) + ' vise...';
      Show(False);
    End
    Else If Wait = 0 Then Shoot;
  End;
End;

{ --- jeu en ligne --- }

Procedure NetStart;
Begin
  If Not NetOpen('BILLARD', 'Billard') Then
  Begin
    If Online = 0 Then Msg := 'Partie en ligne annul' + Chr(130) + 'e.';
    Show(True);
    Exit;
  End;
  NetWas := 1; AutoAll := 0; Mode := 2;
  MyP := NetSlot + 1; NetWaitP := 0; ShotMine := 0; LastAX := 0; LastAY := 0; AimTick := 0;
  Seed := NetInf[5] And $7FFFFFFF;     { meme triangle sur les deux postes }
  SetMarks;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 2, 100);
End;

{ fin forcee : abandon ou depart de l'adversaire, connexion perdue, paquet
  incoherent }
Procedure NetStop(Why : String; Oc : LongInt);
Begin
  If Oc >= 0 Then NetClose(Oc, 0);
  Online := 0; NetH := 0;
  Dummy := WinStopTimer(Hab, Client, 2);
  Over := 1; Charging := 0;
  Msg := Why;
  Show(True);
  Dummy := Ask(Why, 'Billard en ligne', MB_OK Or MB_INFORMATION);
End;

Function NetBad(Why : String) : Boolean;
Begin
  NetStop('Paquet incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' (' + Why + ') : partie arr' +
          Chr(136) + 't' + Chr(130) + 'e.', 2);
  NetBad := True;
End;

{ positions finales du tireur ('P') : verifiees puis appliquees }
Procedure NetPos(Var B : TNetB; N : LongInt);
Var K, X, Y : LongInt;
Begin
  If (N < 5 + NB * 9) Or (B[1] < 1) Or (B[1] > 2) Or (B[2] > 2) Or (B[3] > 2) Or (B[4] > 1) Then
  Begin
    Dummy := NetBad('positions');
    Exit;
  End;
  For K := 0 To NB - 1 Do
  Begin
    X := NetGet32(B, 6 + K * 9); Y := NetGet32(B, 10 + K * 9);
    If (B[5 + K * 9] > 1) Or ((B[5 + K * 9] = 1) And ((X < CL * Sh) Or (X > CR * Sh) Or (Y < CT * Sh) Or
       (Y > CB * Sh))) Then
    Begin
      Dummy := NetBad('boule hors de la table');
      Exit;
    End;
  End;
  For K := 0 To NB - 1 Do
  Begin
    BAct[K] := B[5 + K * 9];
    BX[K] := NetGet32(B, 6 + K * 9); BY[K] := NetGet32(B, 10 + K * 9);
    VX[K] := 0; VY[K] := 0;
  End;
  Turn := B[1]; Group[1] := B[2]; Group[2] := B[3]; Break1 := B[4];
  NetWaitP := 0;
  If BAct[0] = 0 Then SpotCue;
  If Turn = MyP Then
  Begin
    If Pos('A vous de jouer', Msg) = 0 Then Msg := Msg + ' A vous de jouer.';
  End;
  Show(True);
End;

{ trames recues : 16 au plus par tic de 100 ms, jamais pendant un coup }
Procedure NetPoll;
Var T, K, N, X, Y : LongInt; B : TNetB;
Begin
  If (Online = 0) Or (InDlg > 0) Then Exit;
  { ma visee en cours ('A'), au plus 5 fois par seconde }
  Inc(AimTick);
  If (AimTick >= 2) And Aiming And (Turn = MyP) And (NetWaitP = 0) And ((AimX <> LastAX) Or (AimY <> LastAY)) Then
  Begin
    AimTick := 0;
    LastAX := AimX; LastAY := AimY;
    NetBuf[0] := Ord('A'); NetPut32(1, AimX); NetPut32(5, AimY);
    NetPut(9);
  End;
  For K := 1 To 16 Do
  Begin
    If (Online = 0) Or (Moving <> 0) Then Exit;
    T := NetNext(B, N);
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetStop('Connexion au serveur de jeux perdue : la partie s''arr' + Chr(136) + 'te.', -1);
      Exit;
    End;
    If (T = NET_DATA) And (N >= 1) Then
    Begin
      If (B[0] = Ord('A')) And (N >= 9) Then
      Begin
        X := NetGet32(B, 1); Y := NetGet32(B, 5);
        If Aiming And (Turn <> MyP) And (Abs(X) <= 1100) And (Abs(Y) <= 1100) And ((X <> 0) Or (Y <> 0)) Then
        Begin
          AimX := X; AimY := Y;
          Show(False);
        End;
      End
      Else If B[0] = Ord('S') Then
      Begin
        X := NetGet32(B, 1); Y := NetGet32(B, 5);
        If (N < 10) Or Not Aiming Or (Turn = MyP) Or (NetWaitP <> 0) Then Begin Dummy := NetBad('tir hors de son tour'); Exit; End;
        If (Abs(X) > 1100) Or (Abs(Y) > 1100) Or ((X = 0) And (Y = 0)) Or (B[9] < 1) Or (B[9] > MaxPow) Then
        Begin
          Dummy := NetBad('tir');
          Exit;
        End;
        AimX := X; AimY := Y; Power := B[9];
        Shoot;
        NetWaitP := 1;              { on attendra ses positions finales ('P') }
        Show(True);
        Exit;
      End
      Else If B[0] = Ord('P') Then NetPos(B, N)
      Else If B[0] = Ord('O') Then
      Begin
        NetStop(OppName + ' abandonne : vous gagnez la partie en ligne !', 1);
        Exit;
      End;
    End
    Else If (T = NET_PEERLEFT) And (Over = 0) Then
    Begin
      NetStop(OppName + ' a quitt' + Chr(130) + ' la partie : vous gagnez par forfait.', 1);
      Exit;
    End;
  End;
End;

{ une partie en ligne en cours : demander d'abandonner (partie perdue) }
Function LeaveOnline : Boolean;
Begin
  LeaveOnline := True;
  If (Online = 0) Or (Over <> 0) Then Exit;
  If Ask('Une partie en ligne contre ' + OppName + ' est en cours. L''abandonner (partie perdue) ?',
         'Billard en ligne', MB_YESNO Or MB_QUERY) = MBID_YES Then
  Begin
    NetBuf[0] := Ord('O');
    NetPut(1);
    NetClose(0, 0);
    Dummy := WinStopTimer(Hab, Client, 2);
  End
  Else LeaveOnline := False;
End;

Procedure SetMode(M : LongInt);
Begin
  Mode := M;
  SetMarks;
  NewGame;
End;

{ ==================================================================== }
{ Reglages : BILLARD.INI, a cote de BILLARD.EXE (sinon C:\)             }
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
  IniPath := S + 'BILLARD.INI';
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
Var H, Act, M : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  IniLen := 0;
  M := Mode;
  If M = 2 Then M := 0;
  IniPut('[Billard]');
  IniPut('Mode=' + IStr(M));
  IniPut('Niveau=' + IStr(Level));
  IniPut('Visee=' + IStr(Guide));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  IniPut('Force=' + IStr(PadPow));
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
  Else If Key = 'NIVEAU' Then Level := Ord(V <> 0)
  Else If Key = 'VISEE' Then Guide := Ord(V <> 0)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then
  Begin
    If V < 1 Then V := 1;
    If V > 4 Then V := 4;
    PadIdx := V - 1;
  End
  Else If Key = 'FORCE' Then
  Begin
    If (V >= 1) And (V <= MaxPow) Then PadPow := V;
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

{ Partie -> Demonstration : l'ordinateur joue les deux joueurs (pas
  pendant une partie en ligne) }
Procedure StartDemo;
Begin
  If AutoAll <> 0 Then Exit;
  If Online <> 0 Then
  Begin
    Msg := 'Pas de d' + Chr(130) + 'monstration pendant une partie en ligne.';
    Show(True);
    Exit;
  End;
  If Mode = 2 Then Mode := 0;
  If Charging <> 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  AutoAll := 1; Charging := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie dans le mode choisi }
Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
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
  PadConn := 0; PadPrev := 0; PadDir := 0; PadPowD := 0; PadPowT := 0; PadRotT := 0; PadSx := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : la queue suit le pointeur ; maintenir le bouton 1 dose la puissance (la jauge monte puis ' +
       'redescend), le rel' + Chr(131) + 'cher tire.' + Chr(10) + Chr(10));
  LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (viser, 1 degr' + Chr(130) + '), haut et bas (5 degr' +
       Chr(130) + 's), Espace (puissance), Entr' + Chr(130) + 'e (tirer), F2 (nouvelle partie), D (d' + Chr(130) +
       'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix gauche et droite ou stick gauche (tourner la ' +
       'queue ; le stick d''autant plus vite qu''il est inclin' + Chr(130) + '), LB et RB (petit cran), B maintenu ' +
       '(vis' + Chr(130) + 'e fine), ');
  LAdd('haut et bas (force, de 1 ' + Chr(133) + ' 30), A (tirer), X (ligne de vis' + Chr(130) + 'e), Start ' +
       '(nouvelle partie), Affichage (d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue les deux joueurs ; une autre partie suit ' +
       'la fin. Un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Billard - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons) }
  If (AutoAll <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  If (NetWas <> 0) And ((Id = CM_NEW) Or (Id = CM_VSCPU) Or (Id = CM_TWO) Or (Id = CM_ONLINE)) Then
  Begin
    If Not LeaveOnline Then Exit;
    NetWas := 0;
    If Mode = 2 Then Mode := 0;
    SetMarks;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_ONLINE : NetStart;
    CM_VSCPU : Begin SetMode(0); SaveIni; End;
    CM_TWO : Begin SetMode(1); SaveIni; End;
    CM_EASY : Begin Level := 0; SetMarks; SaveIni; End;
    CM_NORMAL : Begin Level := 1; SetMarks; SaveIni; End;
    CM_GUIDE : Begin Guide := 1 - Guide; SetMarks; SaveIni; Show(False); End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then Msg := 'Manette de jeu activ' + Chr(130) + 'e.'
        Else Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
        SetMarks;
        SaveIni;
        Show(True);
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
        Show(True);
      End;
    CM_PADINFO : PadStatus;
    CM_KEYS : ShowKeys;
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Jeu de la boule 8. Apr' + Chr(138) + 's la casse, le premier qui empoche une boule ' +
           'prend les pleines (1 ' + Chr(133) + ' 7) ou les ray' + Chr(130) + 'es (9 ' + Chr(133) +
           ' 15). On rejoue tant qu''on empoche une de ses boules sans faute. Empochez toutes ');
      LAdd('' + 'vos boules, puis la 8 ; empocher la 8 trop t' + Chr(147) + 't ou avec une faute fait ' +
           'perdre. Fautes : blanche empoch' + Chr(130) + 'e (elle revient sur son point), ' +
           'aucune boule touch' + Chr(130) + 'e, premi' + Chr(138) + 're boule touch' + Chr(130) +
           'e qui n''est pas des v' + Chr(147));
      LAdd('' + 'tres : le tour passe.' + Chr(10) + Chr(10) +
           'Souris : la queue suit le pointeur ; maintenez le bouton pour doser la puissance, ' + 'rel' +
           Chr(131) + 'chez pour tirer. Clavier : fl' + Chr(138) + 'ches (viser), ' + 'Espace (puissance), Entr' +
           Chr(130));
      LAdd('' + 'e (tirer), F2 (nouvelle partie), D (d' + Chr(130) + 'monstration).' + Chr(10));
      LAdd('Manette : croix ou stick (viser), haut et bas (force), A (tirer). D' + Chr(130) + 'tails : Aide, ' +
           'Commandes.' + Chr(10) + Chr(10) + 'Sons : queue, chocs des boules, bandes, poches, faute et fin de ' +
           'partie (menu Partie, Sons).');
      Dummy := LMsgBox('Billard - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : Dummy := Ask('Billard pour OS/2-0 (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'BILLARD.PAS de 7iles : billard am' + Chr(130) + 'ricain ' + Chr(133) + ' 8 boules, ' +
                            'contre l''ordinateur ou ' + Chr(133) + ' deux ; sons, manette de jeu et ' +
                            'd' + Chr(130) + 'monstration.' + Chr(10) + 'Programme ' + Chr(130) +
                            'crit en Pascal et compil' + Chr(130) + ' par OS2PC.', 'A propos du Billard',
                            MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Function Human : Boolean;
Begin
  Human := Aiming And Not IsCpu(Turn);
  If (Mode = 2) And ((Online = 0) Or (Turn <> MyP) Or (NetWaitP <> 0)) Then Human := False;
End;

Procedure AimAt(Mx, My : LongInt);
Var X, Y, Dx, Dy : LongInt;
Begin
  X := Mx; Y := CH - 1 - My;
  Dx := X - OX - BX[0] Div Sh; Dy := Y - OY - BY[0] Div Sh;
  If Abs(Dx) + Abs(Dy) < 3 Then Exit;
  AimX := Dx; AimY := Dy;
  Normalize(AimX, AimY);
End;

{ bouton 1 de la souris : arrete la demonstration, sinon dosage de la
  puissance (relache : tir) }
Procedure MouseDown(Mx, My : LongInt);
Begin
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If Human Then
  Begin
    AimAt(Mx, My);
    Charging := 1; Power := 0; PowDir := 1;
    If Client <> 0 Then Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Show(False);
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ force de la manette : D = 4 plus fort, 8 moins fort }
Procedure PowStep(D : LongInt);
Begin
  If (D And 4) <> 0 Then
  Begin
    If PadPow < MaxPow Then Inc(PadPow);
  End
  Else If PadPow > 1 Then Dec(PadPow);
  Power := PadPow;
End;

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> visee, force, tir ; appele a chaque tic par PadPoll
  (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir, Nd, V, S, R, Sx : LongInt; Changed : Boolean;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (LY > PadStick) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (LY < -PadStick) Then Dir := Dir Or 8;
  Nd := Dir And Not PadDir;
  PadDir := Dir;
  { stick incline franchement (pour arreter la demonstration) }
  If Abs(LX) > PadStick Then Sx := 1 Else Sx := 0;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If AutoAll <> 0 Then
  Begin
    If (Nw <> 0) Or (Nd <> 0) Or ((Sx <> 0) And (PadSx = 0)) Then
    Begin
      StopDemo;
      PadPowD := Dir And 12; PadPowT := PadRep1;
    End;
    PadSx := Sx;
    Exit;
  End;
  PadSx := Sx;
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
  If (Nw And GB_X) <> 0 Then Command(CM_GUIDE);
  If Not Human Then
  Begin
    PadRotT := 0; PadPowD := Dir And 12;
    Exit;
  End;
  Changed := False;
  { la jauge montre la force de la manette (sauf pendant un dosage a la
    souris) }
  If (Charging = 0) And (Power <> PadPow) Then
  Begin
    Power := PadPow;
    Changed := True;
  End;
  { rotation : croix (0,5 degre par tic, 2 degres apres 0,4 s), stick
    (selon l'inclinaison), LB et RB (un cran) ; B maintenu : visee fine }
  R := 0;
  If (Dir And 3) <> 0 Then
  Begin
    Inc(PadRotT);
    If PadRotT > PadAccel Then S := 36 Else S := 9;
    If (Dir And 1) <> 0 Then R := -S Else R := S;
  End
  Else PadRotT := 0;
  If Abs(LX) > PadDead Then
  Begin
    S := (Abs(LX) - PadDead) * 40 Div (32767 - PadDead) + 1;
    If LX < 0 Then R := R - S Else R := R + S;
  End;
  If (Nw And GB_LB) <> 0 Then R := R - 4;
  If (Nw And GB_RB) <> 0 Then R := R + 4;
  If ((B And GB_B) <> 0) And (R <> 0) Then
  Begin
    If R > 0 Then R := (R + 3) Div 4 Else R := -((3 - R) Div 4);
  End;
  If R <> 0 Then
  Begin
    Rotate(1024, R);
    Changed := True;
  End;
  { force : haut, bas (a l'appui, puis repetition) }
  V := Dir And 12;
  If V = 0 Then PadPowD := 0
  Else If V <> PadPowD Then
  Begin
    PadPowD := V; PadPowT := PadRep1;
    PowStep(V);
    Changed := True;
  End
  Else
  Begin
    Dec(PadPowT);
    If PadPowT <= 0 Then
    Begin
      PadPowT := PadRep2;
      PowStep(V);
      Changed := True;
    End;
  End;
  If (Nw And GB_A) <> 0 Then
  Begin
    { tir a la force reglee }
    Power := PadPow;
    Shoot;
    Show(False);
    Exit;
  End;
  If Changed Then
  Begin
    Power := PadPow;
    Show(False);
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
    PadConn := Cn; PadDir := 0; PadPowD := 0; PadRotT := 0; PadSx := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Show(True);
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (30 ms) : sons, manette, jeu (seulement quand la
  fenetre a le focus, sauf en demonstration et en ligne, comme avant) }
Procedure Tick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  HitsTick := 0; BandsTick := 0;
  If InDlg = 0 Then PadPoll;
  If (TestMode <> 0) Or (AutoAll <> 0) Or (Mode = 2) Then TimerTick
  Else If WinQueryFocus(HWND_DESKTOP) = Client Then TimerTick;
  { sons : au plus un depart de MDM tous les deux tics, tout de suite si
    rien ne jouait }
  If (LivePend <> 0) And ((LiveTicks >= 2) Or (LiveFresh <> 0)) Then SndFlush;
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
  If AutoAll <> 0 Then
  Begin
    If (Fl And KC_ALT) <> 0 Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Human Then
    Begin
      If Vk = VK_LEFT Then Begin Rotate(1024, -18); Show(False); Exit; End;
      If Vk = VK_RIGHT Then Begin Rotate(1024, 18); Show(False); Exit; End;
      If Vk = VK_UP Then Begin Rotate(1020, -89); Show(False); Exit; End;
      If Vk = VK_DOWN Then Begin Rotate(1020, 89); Show(False); Exit; End;
      If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin Shoot; Exit; End;
      If Vk = VK_SPACE Then
      Begin
        Inc(Power);
        If Power > MaxPow Then Power := 1;
        Show(False);
        Exit;
      End;
    End;
  End;
  { D : demonstration }
  If ((Fl And KC_CHAR) <> 0) And ((Fl And (KC_ALT Or KC_CTRL)) = 0) And ((Ch = 68) Or (Ch = 100)) Then
  Begin
    StartDemo;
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
    WM_TIMER :
      If Lo16(Mp1) = 2 Then NetPoll
      Else If Lo16(Mp1) = 1 Then Tick;
    WM_MOUSEMOVE :
      Begin
        If Human Then
        Begin
          AimAt(S16(Mp1), S16(Mp1 Shr 16));
          If Charging = 0 Then Show(False);
        End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseDown(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If Charging <> 0 Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          Shoot;
        End;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : If LeaveOnline Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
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

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

Procedure Press(B : LongInt);
Begin
  PadApply(B, -1, 0, 0);
  PadApply(0, -1, 0, 0);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

{ jusqu'a l'arret des boules (au plus N tics) ; rend le nombre de tics }
Function RunShot(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (Moving <> 0) And (K < N) Do
  Begin
    Tick;
    Inc(K);
  End;
  RunShot := K;
End;

{ angle tourne depuis (Ox, Oy) : sinus * 1024 (positif : sens horaire a
  l'ecran) }
Function Turned(Ox, Oy : LongInt) : LongInt;
Begin
  Turned := (Ox * AimY - Oy * AimX) Div 1024;
End;

{ table vide sauf la blanche en (X, Y) pixels }
Procedure Clear1(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NB - 1 Do
  Begin
    BAct[K] := 0; VX[K] := 0; VY[K] := 0;
  End;
  BAct[0] := 1; BX[0] := X * Sh; BY[0] := Y * Sh;
End;

Procedure RunTests;
Var K, A, E, P1, P2, Ox, Oy, T, G, Games, Shots, Gap, LastStop, Mv0, Ov0, Pot0, Foul0, Over0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('BILLARD /TEST : Billard (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; AutoAll := 0; SoundOn := 1; Mode := 1; Level := 1; Guide := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; volume selon la force ; melange }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes queue ' + IStr(SndPeak(SN_CUE)) + ', boules ' +
         IStr(SndPeak(SN_HIT)) + '/' + IStr(SndPeak(SN_HIT2)) + ', bande ' + IStr(SndPeak(SN_BAND)) + ', poche ' +
         IStr(SndPeak(SN_POCKET)) + ', faute ' + IStr(SndPeak(SN_FOUL)) + ', victoire ' + IStr(SndPeak(SN_WIN)) +
         ', defaite ' + IStr(SndPeak(SN_LOSE)));
  LiveReset; SndAt(SN_CUE, 0, 70 + 5 * 186 Div MaxPow); SndFlush; P1 := LivePeak;
  LiveReset; SndAt(SN_CUE, 0, 70 + MaxPow * 186 Div MaxPow); SndFlush; P2 := LivePeak;
  If P2 < P1 + 15 Then Bad('queue : force 5 crete ' + IStr(P1) + ', force 30 crete ' + IStr(P2));
  ComLog('  queue : crete ' + IStr(P1) + ' (force 5), ' + IStr(P2) + ' (force 30)');
  LiveReset; SndAt(SN_HIT, 0, 40 + 20 * 216 Div 400); SndFlush; P1 := LivePeak;
  LiveReset; SndAt(SN_HIT, 0, 40 + 400 * 216 Div 400); SndFlush; P2 := LivePeak;
  If P2 < P1 + 15 Then Bad('choc : lent crete ' + IStr(P1) + ', rapide crete ' + IStr(P2));
  { la fin de la poche reste quand un choc arrive 90 ms plus tard }
  LiveReset; SndAt(SN_POCKET, 0, 256); SndFlush;
  LiveTicks := 3; SndAt(SN_HIT, 0, 200); SndFlush;
  E := SndLen[SN_POCKET] - 3 * TickMs * SndRate Div 1000;
  If Abs(LiveLen - E) > 2 Then Bad('fin du son precedent perdue : ' + IStr(LiveLen) + ' au lieu de ' + IStr(E));
  E := MixEnergy(45, 250);
  LiveReset; SndAt(SN_HIT, 0, 200); SndFlush;
  If (E < 1) Or (E <= MixEnergy(45, 250)) Then Bad('fin de la poche muette apres le choc (' + IStr(E) + ')');
  { au plus un depart tous les deux tics (sauf si rien ne jouait) }
  Over := 1; LiveReset; A := LivePlays;
  SndAt(SN_BAND, 0, 200); Tick;
  If LivePlays <> A + 1 Then Bad('premier son pas joue tout de suite');
  SndAt(SN_HIT, 0, 200); Tick;
  If LivePlays <> A + 1 Then Bad('deux departs en 30 ms');
  Tick;
  If LivePlays <> A + 2 Then Bad('son en attente pas joue au tic suivant');
  Verdict('sons (' + IStr(NSnd) + ' sons, volume selon la force et la vitesse, melange)');

  { TEST2 : physique et sons : casse, boule empochee, bande, faute }
  Mode := 1; AutoAll := 0; NewGame;
  NHitEv := 0; NBandEv := 0; NPotEv := 0; NShots := 0; NFoulEv := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  AimX := 1024; AimY := 0; Power := MaxPow;
  Shoot;
  T := RunShot(5000);
  ComLog('  casse : ' + IStr(T) + ' tics, ' + IStr(NHitEv) + ' chocs de boules (' + IStr(SndCount[SN_HIT] +
         SndCount[SN_HIT2]) + ' sons), ' + IStr(NBandEv) + ' bandes (' + IStr(SndCount[SN_BAND]) + ' sons), ' +
         IStr(NPotEv) + ' empochees');
  If Moving <> 0 Then Bad('la casse ne s''arrete pas');
  If (NShots <> 1) Or (SndCount[SN_CUE] <> 1) Then Bad('choc de la queue');
  If NHitEv < 8 Then Bad('trop peu de chocs a la casse : ' + IStr(NHitEv));
  If SndCount[SN_HIT] + SndCount[SN_HIT2] < 4 Then Bad('chocs sans son');
  If SndCount[SN_HIT] + SndCount[SN_HIT2] > NHitEv Then Bad('plus de sons que de chocs');
  { une boule vers la poche du coin haut gauche }
  NewGame; Break1 := 0; Over := 0;
  Clear1(CL + 100, CT + 100);
  BAct[1] := 1; BX[1] := (CL + 45) * Sh; BY[1] := (CT + 45) * Sh;
  AimX := -724; AimY := -724; Power := 14;
  Pot0 := SndCount[SN_POCKET];
  Shoot;
  T := RunShot(5000);
  If (BAct[1] <> 0) Or (SndCount[SN_POCKET] <> Pot0 + 1) Then Bad('boule 1 pas empochee (ou sans son)');
  If Group[1] <> 1 Then Bad('groupe apres la boule empochee : ' + IStr(Group[1]));
  If BAct[0] = 0 Then Bad('la blanche a suivi dans la poche');
  { la blanche seule vers une bande : son de bande, faute (aucune boule) }
  NewGame; Break1 := 0; Over := 0;
  Clear1((CL + CR) Div 2, (CT + CB) Div 2);
  BAct[3] := 1; BX[3] := (CL + 30) * Sh; BY[3] := (CT + 30) * Sh;
  AimX := 1024; AimY := 0; Power := MaxPow;
  A := NBandEv; Foul0 := SndCount[SN_FOUL];
  Shoot;
  T := RunShot(5000);
  If NBandEv <= A Then Bad('aucune bande');
  If SndCount[SN_BAND] < 1 Then Bad('bande sans son');
  If SndCount[SN_FOUL] <> Foul0 + 1 Then Bad('faute sans son');
  If Turn <> 2 Then Bad('la faute n''a pas passe le tour');
  Verdict('physique et sons (casse, poche, bande, faute)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadDir := 0; PadSx := 0;
  PadPowD := 0; PadRotT := 0; PadPow := 15;
  Mode := 1; AutoAll := 0; NewGame;
  Ox := AimX; Oy := AimY;
  Pad(0, -1, 32767, 0);
  A := Turned(Ox, Oy);
  If (A < 30) Or (A > 50) Then Bad('stick a fond : ' + IStr(A));
  Pad(0, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Pad(0, -1, 5000, 0); Pad(0, -1, -5000, 2000);
  If (AimX <> Ox) Or (AimY <> Oy) Then Bad('zone morte du stick');
  Pad(0, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Pad(GB_RIGHT, -1, 0, 0);
  A := Turned(Ox, Oy);
  If (A < 6) Or (A > 12) Then Bad('croix droite, premier tic : ' + IStr(A));
  For K := 1 To PadAccel Do Pad(GB_RIGHT, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Pad(GB_RIGHT, -1, 0, 0);
  A := Turned(Ox, Oy);
  If (A < 30) Or (A > 42) Then Bad('croix droite apres 0,4 s : ' + IStr(A));
  Pad(0, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Pad(GB_LEFT, -1, 0, 0);
  A := Turned(Ox, Oy);
  If (A > -6) Or (A < -12) Then Bad('croix gauche : ' + IStr(A));
  Pad(0, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Pad(GB_RIGHT Or GB_B, -1, 0, 0);
  A := Turned(Ox, Oy);
  If (A < 1) Or (A > 4) Then Bad('B : visee fine : ' + IStr(A));
  Pad(0, -1, 0, 0);
  Ox := AimX; Oy := AimY;
  Press(GB_LB);
  A := Turned(Ox, Oy);
  If (A > -2) Or (A < -6) Then Bad('LB : ' + IStr(A));
  Pad(GB_UP, -1, 0, 0);
  If (PadPow <> 16) Or (Power <> 16) Then Bad('croix haut : force ' + IStr(PadPow));
  For K := 1 To PadRep1 - 1 Do Pad(GB_UP, -1, 0, 0);
  If PadPow <> 16 Then Bad('repetition trop tot : ' + IStr(PadPow));
  Pad(GB_UP, -1, 0, 0);
  If PadPow <> 17 Then Bad('premiere repetition : ' + IStr(PadPow));
  For K := 1 To PadRep2 Do Pad(GB_UP, -1, 0, 0);
  If PadPow <> 18 Then Bad('repetition : ' + IStr(PadPow));
  Pad(0, -1, 0, 0);
  Press(GB_DOWN);
  If PadPow <> 17 Then Bad('croix bas : ' + IStr(PadPow));
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If PadPow <> 16 Then Bad('stick bas : ' + IStr(PadPow));
  Pad(0, 0, 0, 0); Pad(0, -1, 0, 0);
  If PadPow <> 17 Then Bad('chapeau haut : ' + IStr(PadPow));
  PadPow := MaxPow;
  Press(GB_UP);
  If PadPow <> MaxPow Then Bad('force au-dela de 30');
  PadPow := 12; A := NShots;
  Press(GB_A);
  E := ISqrt(VX[0] * VX[0] + VY[0] * VY[0]);
  If (Moving = 0) Or (NShots <> A + 1) Or (Abs(E - 12 * 22) > 3) Then Bad('A : tir a la force 12 (' + IStr(E) + ')');
  Press(GB_A);
  If NShots <> A + 1 Then Bad('A pendant que les boules roulent');
  T := RunShot(5000);
  G := Guide;
  Press(GB_X);
  If Guide = G Then Bad('X : ligne de visee');
  Guide := 1;
  Press(GB_MENU);
  If (Break1 <> 1) Or (Over <> 0) Or (NShots <> A + 1) Then Bad('Start : nouvelle partie');
  Press(GB_VIEW);
  If AutoAll <> 1 Then Bad('Affichage : demonstration');
  A := NShots;
  Press(GB_A);
  If (AutoAll <> 0) Or (NShots <> A) Then Bad('A n''a pas arrete la demonstration (ou a tire)');
  Press(GB_VIEW);
  Pad(0, -1, 30000, 0); Pad(0, -1, 0, 0);
  If AutoAll <> 0 Then Bad('le stick n''a pas arrete la demonstration');
  Press(GB_VIEW);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If AutoAll <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (stick et zone morte, croix et acceleration, B, LB, force, A, X, Start, Affichage)');

  { TEST4 : demonstration (minuterie simulee, deux parties completes) }
  PadOk := 0; PadUse := 0; PadConn := 0; Seed := 1234; Level := 1;
  StartDemo;
  NShots := 0; NFoulEv := 0; NPotEv := 0; NStuck := 0;
  T := 0; Games := 0; Shots := 0; Gap := 100000; LastStop := -1; Mv0 := Moving; Over0 := Over;
  While (Games < 2) And (T < 60000) Do
  Begin
    A := NShots;
    Tick; Inc(T);
    If NShots <> A Then
    Begin
      { un tir : ecart depuis l'arret des boules (ou le debut de la partie) }
      If (LastStop >= 0) And (T - LastStop < Gap) Then Gap := T - LastStop;
      Inc(Shots);
    End;
    If (Mv0 <> 0) And (Moving = 0) Then LastStop := T;
    If (Over0 = 0) And (Over <> 0) Then
    Begin
      Inc(Games);
      ComLog('  partie ' + IStr(Games) + ' : ' + PlayerName(Winner) + ' gagne apres ' + IStr(Shots) + ' coups, ' +
             IStr(T) + ' tics ; son de fin ' + IStr(LastEnd));
      If LastEnd <> SN_WIN Then Bad('son de fin de la demonstration');
      Shots := 0;
      E := 0;
      While (Over <> 0) And (E < DemoWaitGame + 10) Do
      Begin
        Tick; Inc(E); Inc(T);
      End;
      If (E < DemoWaitGame) Or (Over <> 0) Then Bad('partie suivante apres ' + IStr(E) + ' tics');
      LastStop := T;
    End;
    Mv0 := Moving; Over0 := Over;
  End;
  ComLog('  demonstration : ' + IStr(Games) + ' parties, ' + IStr(NShots) + ' tirs, ' + IStr(NPotEv) +
         ' boules empochees, ' + IStr(NFoulEv) + ' fautes, ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) +
         ' s), plus court ecart avant un tir ' + IStr(Gap) + ' tics');
  If NStuck > 0 Then ComLog('  parties enlisees (douze fautes de suite) : ' + IStr(NStuck));
  If Games < 2 Then Bad('deux parties de demonstration non finies');
  If Gap < DemoWaitShot - 2 Then Bad('tirs trop rapproches : ' + IStr(Gap) + ' tics');
  If SndCount[SN_CUE] < NShots Then Bad('tirs sans son');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If AutoAll <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  MouseDown(100, 100);
  If (AutoAll <> 0) Or (Charging <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a vise)');
  StartDemo; Command(CM_SOUND);
  If (AutoAll <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND);
  Command(CM_EASY);
  If (AutoAll <> 0) Or (Level <> 0) Then Bad('le menu Partie n''a pas arrete la demonstration (ou n''a pas suivi)');
  Level := 1;
  Online := 1; StartDemo; Online := 0;
  If AutoAll <> 0 Then Bad('demonstration pendant une partie en ligne');
  Verdict('demonstration (2 parties completes, visee de 0,9 s, partie suivante apres 4 s, arret)');

  { TEST5 : reglages (BILLARD.INI) et sons de fin de partie }
  IniLine('Mode=0'); IniLine('Niveau=0'); IniLine('Visee=0'); IniLine('Son=0'); IniLine('Manette=0');
  IniLine('NumManette=2'); IniLine('Force=22');
  If (Mode <> 0) Or (Level <> 0) Or (Guide <> 0) Or (SoundOn <> 0) Or (PadUse <> 0) Or (PadIdx <> 1) Or
     (PadPow <> 22) Then Bad('lecture des reglages');
  IniLine('Force=99'); IniLine('Son=x'); IniLine('mode=1');
  If (PadPow <> 22) Or (SoundOn <> 0) Or (Mode <> 1) Then Bad('reglage invalide accepte (ou minuscules refusees)');
  SoundOn := 1; Level := 1; Guide := 1; PadIdx := 0;
  Mode := 0; AutoAll := 0; NewGame;
  GameOver(2, 'Essai.');
  If LastEnd <> SN_LOSE Then Bad('defaite contre l''ordinateur');
  NewGame;
  GameOver(1, 'Essai.');
  If LastEnd <> SN_WIN Then Bad('victoire');
  If LiveLen < SndLen[SN_WIN] Then Bad('air de victoire absent du melange');
  Mode := 1; NewGame;
  GameOver(2, 'Essai.');
  If LastEnd <> SN_WIN Then Bad('victoire du joueur 2 (deux joueurs)');
  Verdict('reglages (BILLARD.INI) et sons de fin de partie');

  ComLog('BILLARD /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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
  Fl, H0, H1, H2, H3, ScrW, ScrH, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LMsg := ''; AutoAll := 0; Mode := 0; Level := 1; Guide := 1; Over := 1; Moving := 0;
  Frame := 0; Client := 0;
  InDlg := 0; Online := 0; NetH := 0; NetMod := 0; NetWas := 0; MyP := 1; ShotMine := 0; NetWaitP := 0;
  TestMode := 0; SubK := 0; HitsTick := 0; BandsTick := 0; LastEnd := -1;
  NHitEv := 0; NBandEv := 0; NPotEv := 0; NShots := 0; NFoulEv := 0;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0;
  LiveLen := 0; LivePeak := 0; LivePlays := 0; LiveFresh := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadDir := 0; PadPow := 15; PadPowD := 0; PadPowT := 0; PadRotT := 0; PadSx := 0;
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
  InitPockets;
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
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('BILLARD'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  InitBmi;
  BuildBg;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('BILLARD'), Z2('Billard'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, MIA_CHECKED, CM_VSCPU, '~Contre l''ordinateur');
  MItem(MIS_TEXT, 0, CM_TWO, '~Deux joueurs');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, MIA_CHECKED, CM_NORMAL, 'N~ormal');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, MIA_CHECKED, CM_GUIDE, '~Ligne de vis' + Chr(130) + 'e');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 14);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos du Billard');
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
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
