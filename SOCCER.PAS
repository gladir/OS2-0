{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SOCCER - Soccer (football) pour le Presentation Manager
                d'OS2-Zero (dossier Jeux du bureau).
}

Program SOCCER;

{$R-,S-,I-}

{ Compilation : OS2PC SOCCER.PAS   (produit SOCCER.EXE)

  Match de soccer a onze contre onze, vu de dessus, dans une fenetre de
  Presentation Manager avec les menus et l'apparence d'OS/2 :
    - terrain de 105 x 68 m a l'echelle (8 points par metre) : pelouse
      tondue en bandes, lignes de touche et de but, ligne mediane, rond
      central de 9,15 m, surfaces de reparation (16,5 m) et de but
      (5,5 m), points de penalty (11 m), arcs, quarts de cercle des
      coins, buts de 7,32 m avec leurs filets, panneaux publicitaires ;
      la camera suit le ballon (defilement dans les deux sens) ;
    - vingt-deux joueurs dessines et animes (course, tacle glisse,
      chute, gardiens aux gants), ballon avec ombre et hauteur (lobs,
      centres, tirs, rebonds, poteaux et barre transversale) ;
    - a droite : tableau d'affichage, chronometre, radar du terrain et
      statistiques (possession, tirs, tirs cadres, corners, fautes,
      hors-jeu, cartons) ; barre d'etat (decisions de l'arbitre).
  Regles du jeu (Lois du jeu) : coup d'envoi, rentree de touche, coup de
  pied de but, corner, coup franc direct (faute) et indirect (hors-jeu),
  penalty (faute dans la surface), hors-jeu (au depart de la passe :
  dans le camp adverse, devant le ballon et l'avant-dernier adversaire),
  cartons jaune et rouge (deux jaunes : expulsion, le joueur quitte le
  terrain), deux mi-temps avec changement de cote ; en Coupe, une
  egalite donne deux prolongations puis la seance de tirs au but (cinq
  tirs chacun, puis mort subite).
  Equipes : huit selections nationales (couleurs de maillot, de short et
  de bas, maillot de gardien, maillot de remplacement en cas de couleurs
  trop proches) ; tactiques 4-4-2, 4-3-3, 5-3-2, 3-5-2 et jeu offensif,
  equilibre ou defensif ; trois niveaux de difficulte ; duree d'une
  mi-temps de 2 a 10 minutes (le chronometre affiche le temps du match).
  L'ordinateur joue l'adversaire (et vos coequipiers) : placement selon
  la tactique et le ballon, pressing, couverture, appels en profondeur
  qui respectent le hors-jeu, passes vers le coequipier le plus libre,
  centres depuis les ailes, tirs, gardiens qui se placent, plongent,
  captent ou repoussent, puis relancent.

  Commandes : fleches (deplacer le joueur controle, marque d'un triangle
  jaune ; c'est le plus proche du ballon, ou celui qui l'a) ; Espace
  (passe vers le coequipier dans la direction du joueur ; sans le ballon :
  tacle glisse) ; X (passe aerienne ou centre) ; Entree (tir ; une fleche
  gauche ou droite tenue vise ce cote du but) ; Tab (changer de joueur) ;
  P (pause) ; F1 (regles) ; F2 (nouveau match) ; F3 (statistiques).
  Coups de pied arretes de votre equipe : les fleches orientent, puis
  Espace, X ou Entree. Penalty contre vous : une fleche tenue au moment du
  tir fait plonger le gardien de ce cote.
  Le Presentation Manager n'envoie pas le relachement des touches : une
  fleche reste tenue tant que la repetition du clavier arrive (14 pas de
  40 ms pour la premiere frappe, puis 6).
  Parametres : /SEED:n ; /AUTO (l'ordinateur joue les deux equipes) ;
  /COUPE (commencer une Coupe ; avec /AUTO : demonstration d'un match de
  Coupe) ; /DUREE:n (minutes par mi-temps) ; /NOSOUND ; /TEST (matchs
  simules sans fenetre, resultats sur le port serie COM1).

  Manette de jeu (menu Manette) : GAMEPAD.DLL est chargee au demarrage
  par DosLoadModule et ses fonctions sont cherchees par nom
  (DosQueryProcAddr : GpOpen, GpClose, GpCount, GpPoll, GpInfo, GpRumble,
  GpHostCount), puis appelees par GpCall (adresse dans un registre, comme
  MdmPlay plus bas et le Casse-Brique). Sans la DLL, ou sans manette
  branchee, le jeu se joue comme avant au clavier (le menu Manette est
  alors grise, sauf "Etat de la manette...") ; avec la DLL, la fenetre a
  une ligne de plus sous les statistiques pour l'etat de la manette.
  GpOpen est appele une fois, GpPoll a chaque tic de la minuterie
  (WM_TIMER, 40 ms) quand le match avance (fenetre active, pas de menu
  ouvert) et GpClose en sortant. Commandes : stick gauche (analogique :
  zone morte, vitesse du joueur selon l'inclinaison et la sensibilite,
  direction libre) ou croix (8 directions, pleine vitesse) : deplacer le
  joueur controle, orienter un coup de pied arrete, choisir le cote du
  tir ou du plongeon du gardien (comme les fleches) ; A : passe au sol,
  sans le ballon tacle glisse, le gardien relance (comme Espace) ; X :
  passe aerienne ou centre (comme X) ; B : tir, d'autant plus fort qu'il
  est tenu longtemps (de 50 a 100 %, parti tout seul a 100 % au bout de
  0,8 s ; comme Entree, qui tire a 80 %) ; Y ou LB : changer de joueur
  (comme Tab) ; Menu (Start) : pause ; Affichage (View/Back) : nouveau
  match, confirme dans le jeu par A (B ou Menu : non) si un match est en
  cours. Le jeu n'a pas de sprint : RB et les gachettes ne servent pas.
  Vibrations : un but marque (longue et forte), un but encaisse (plus
  courte), un tacle reussi par votre joueur (breve), un tacle ou une
  faute subis (secousse). Une manette debranchee pendant le match le met
  en pause avec un message ; rebranchee, Menu, A ou P reprend. Reglages
  (en memoire) : utiliser la manette, vibrations, sensibilite lente,
  normale ou rapide, manette 1 a 4. Pendant une boite de message
  (Modal), la minuterie ne fait rien et les vibrations sont coupees.

  Jeu en ligne (Partie -> Jouer en ligne...) : GAMENET.DLL, chargee
  seulement a ce moment, ouvre la boite du Serveur de jeux (GAMESRV) pour
  un match amical a deux. La place 0 est l'hote : son poste calcule tout
  le match (equipe 0, la sienne) ; la place 1 est l'invite (equipe 1) :
  son poste ne calcule rien, il envoie ses commandes et dessine l'etat
  recu. Paquets : 'H' equipe, tactique, style (les deux postes, au
  debut ; l'hote attend celui de l'invite 5 s au plus) ; 'M' (hote) :
  equipes, tactiques, styles, duree, niveau, peau et cheveux des 22
  joueurs ; 'I' (invite, environ 12 par seconde et a chaque action) :
  fleches tenues, Espace, X, tir (et sa force), Tab, stick de la
  manette ; 'S' (hote, toutes les 80 ms) : etat, periode, chronometre,
  score, statistiques, ballon, arbitre, 22 joueurs (position, vitesse,
  direction, pas, action), joueur controle de l'invite, dernier son ;
  'T' (hote, quand ils changent) : bandeau et barre d'etat. Sur l'hote,
  les deux equipes sont humaines : la commande de l'invite est rangee a
  part (Ctx*) et echangee avec celle de l'hote (NetCtx) le temps de son
  pas (HumanStep, coups de pied arretes, plongeon au penalty). Pas de
  pause, de Coupe ni de demonstration en ligne ; Nouveau match, Quitter
  ou un autre reglage demandent d'abandonner (match perdu). Le match
  continue meme si la fenetre n'est pas active (il n'est alors pas
  dessine). Fin : chacun envoie son resultat (GnResult : buts, 0/1/2) puis
  ferme ; depart de l'adversaire : victoire par forfait ; connexion
  perdue : message et le match s'arrete ; une trame incoherente (taille,
  etat, joueur, position hors du terrain) arrete aussi le match. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_INITMENU = $0033; WM_MENUEND = $0035;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEW = 101; CM_PAUSE = 102; CM_FRIENDLY = 103; CM_CUP = 104; CM_DEMO = 105; CM_QUIT = 106; CM_ONLINE = 107;
  CM_TEAM = 120; CM_OPP = 130;
  CM_FORM = 140; CM_STYLE = 145;
  CM_DUR = 150; CM_LEVEL = 160; CM_OFFSIDE = 170; CM_SOUND = 171;
  CM_RULES = 301; CM_STATS = 302; CM_ABOUT = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_SENS1 = 411; CM_SENS2 = 412; CM_SENS3 = 413;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;
  SndRate = 11025;
  { fenetre : vue du terrain a gauche, panneau a droite }
  VW = 432; VH = 352; OX = 8; OY = 8;
  PnX = 450; PW = 176;
  CWant = 632; CHWant = 390;
  RW = 72; RH = 109;            { radar : un point par metre }
  { terrain (monde) : 8 points par metre, marges autour }
  PX0 = 40; PY0 = 52; PPW = 544; PPL = 840;
  WW = 624; WH = 944;
  { unites : 1/256 de point ; 1 m = 2048 }
  F = 256; MF = 2048;
  NP = 22;
  { couleurs de l'image }
  C_BLACK = 0; C_WHITE = 1; C_G1 = 2; C_G2 = 3; C_G3 = 4; C_G4 = 5; C_SURR = 6; C_SURR2 = 7; C_LINE = 8;
  C_NET = 9; C_NETBK = 10; C_SHADOW = 11; C_SKIN1 = 12; C_SKIN2 = 13; C_SKIN3 = 14; C_HAIR1 = 15;
  C_HAIR2 = 16; C_HAIR3 = 17; C_BALLB = 18; C_YELLOW = 19; C_RED = 20; C_HUD = 21; C_HUDT = 22;
  C_BOARD1 = 23; C_BOARD2 = 24; C_BOARD3 = 25; C_BOARD4 = 26; C_GLOVE = 27; C_GRAY = 28; C_TRACK = 29;
  C_REF = 30;
  { couleurs des equipes (fixees au debut du match) : 32 + 8 * equipe }
  C_T = 32;                     { +0 maillot, +1 rayure, +2 short, +3 bas, +4 gardien, +5 ombre du maillot }
  NPal = 48;
  { etats }
  S_PLAY = 0; S_STOP = 1; S_SET = 2; S_OVER = 3;
  { coups de pied arretes }
  R_KICKOFF = 0; R_THROW = 1; R_CORNER = 2; R_GOALKICK = 3; R_FREE = 4; R_INDIRECT = 5; R_PENALTY = 6;
  { actions des joueurs }
  A_NONE = 0; A_SLIDE = 1; A_FALL = 2; A_JOY = 3; A_DIVE = 4;
  { equipes : nom, abreviation, maillot, rayures, short, bas, gardien, maillot exterieur, short exterieur,
    note }
  NTeams = 8;
  TName : Array[0..7] Of String[12] = ('Canada', 'France', 'Br'#130'sil', 'Italie', 'Allemagne', 'Argentine',
                                        'Angleterre', 'Espagne');
  TAbbr : Array[0..7] Of String[3] = ('CAN', 'FRA', 'BRE', 'ITA', 'ALL', 'ARG', 'ANG', 'ESP');
  TShirt : Array[0..7] Of LongInt = ($D21E2D, $1E3C96, $F5D21E, $2A6FD0, $F2F2F2, $F2F2F2, $F2F2F2, $C8141E);
  TStripe : Array[0..7] Of LongInt = ($D21E2D, $1E3C96, $F5D21E, $2A6FD0, $F2F2F2, $6CB4E6, $F2F2F2, $C8141E);
  TShorts : Array[0..7] Of LongInt = ($F2F2F2, $F2F2F2, $1E50B4, $F2F2F2, $1E1E1E, $1A2440, $142050, $1A2A6C);
  TSocks : Array[0..7] Of LongInt = ($D21E2D, $D02030, $F2F2F2, $2A6FD0, $F2F2F2, $F2F2F2, $F2F2F2, $1A2A6C);
  TKeeper : Array[0..7] Of LongInt = ($282828, $30A050, $808890, $F08C1E, $A0D040, $7040A0, $E0E040, $30C8C8);
  TAway : Array[0..7] Of LongInt = ($F2F2F2, $F2F2F2, $2050C8, $F2F2F2, $1E5A32, $1A2A6C, $C82828, $F2F2F2);
  TAwaySh : Array[0..7] Of LongInt = ($D21E2D, $1E3C96, $F2F2F2, $2A6FD0, $F2F2F2, $1A2440, $F2F2F2, $C8141E);
  TRate : Array[0..7] Of LongInt = (82, 87, 90, 86, 88, 89, 85, 88);
  { formations : position de base (x de -1000 a 1000 dans le sens de l'attaque, y de 0 = son but a
    1000 = but adverse) ; index 0 : gardien }
  NForm = 4;
  FormName : Array[0..3] Of String[6] = ('4-4-2', '4-3-3', '5-3-2', '3-5-2');
  FormDef : Array[0..3] Of LongInt = (4, 4, 5, 3);
  FormMid : Array[0..3] Of LongInt = (4, 3, 3, 5);
  FormX : Array[0..43] Of LongInt = (
    0, -700, -250, 250, 700, -700, -220, 220, 700, -170, 170,
    0, -700, -250, 250, 700, -420, 0, 420, -650, 0, 650,
    0, -780, -400, 0, 400, 780, -450, 0, 450, -170, 170,
    0, -450, 0, 450, -780, -350, 0, 350, 780, -170, 170);
  FormY : Array[0..43] Of LongInt = (
    25, 200, 165, 165, 200, 410, 380, 380, 410, 590, 610,
    25, 200, 165, 165, 200, 380, 350, 380, 610, 650, 610,
    25, 240, 175, 150, 175, 240, 390, 360, 390, 600, 610,
    25, 175, 150, 175, 430, 370, 340, 370, 430, 610, 620);
  ShirtNo : Array[0..10] Of LongInt = (1, 2, 4, 5, 3, 7, 6, 8, 11, 9, 10);
  { directions : 0 haut, puis sens horaire (x1000) }
  DXv : Array[0..7] Of LongInt = (0, 707, 1000, 707, 0, -707, -1000, -707);
  DYv : Array[0..7] Of LongInt = (-1000, -707, 0, 707, 1000, 707, 0, -707);
  { couleurs de base }
  Pal : Array[0..31] Of LongInt = (
    $000000, $FFFFFF, $3E9A3A, $46A642, $2F8A30, $378F33, $2A7428, $256A24,
    $F4F4F0, $E6E6E6, $5A6A5A, $1C4A1C, $F0C8A0, $C89060, $8C5A36, $1E1A16,
    $6E4628, $E0C060, $101010, $FFE628, $E02020, $14281E, $FFFFFF, $1E3C96,
    $C81E1E, $F0C81E, $1E8C46, $F8F8F8, $9A9A9A, $3C6E3C, $202020, $000000);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..VW * VH - 1] Of Byte;
  Pitch : Array[0..WW * WH - 1] Of Byte;
  Rb : Array[0..RW * RH - 1] Of Byte;
  Bmi, RBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..299] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { joueurs }
  Px, Py, Vx, Vy, Dir, Phase, Role, Num, HomeX, HomeY, Spd, Act, ActT, Sent, Yel, DecT, Skin, Hair : Array[0..NP - 1] Of LongInt;
  OffFlag : Array[0..NP - 1] Of LongInt;
  { ballon (unites 1/256 de point ; hauteur Bz dans la meme unite) }
  Bx, By, Bz, Bvx, Bvy, Bvz, Own, LastT, LastP, NoCatchP, NoCatchT, KickTeam, KickKind, LooseT : LongInt;
  { equipes }
  TeamId, Side, Form, Style, Score, Shots, OnTarget, Corners, Fouls, Yellows, Reds, Offsides, PossT, Away : Array[0..1] Of LongInt;
  Chaser, Cover, OffLine, GKHold : Array[0..1] Of LongInt;
  PenScore, PenTaken : Array[0..1] Of LongInt;
  PenRes : Array[0..1, 0..19] Of LongInt;
  { match }
  State, Period, PerTick, PerLen, HalfMin, Level, Cup, OffsideOn, AutoAll, Seed, SoundOn, Paused : LongInt;
  RType, RTeam, RX, RY, Taker, SetT, StopT, AimDir, PenDive, PenShot, ShootOutT, NextKick : LongInt;
  Ctl, ShootPow, Charging, SpaceDown, XDown, KickOffTeam, FirstKick, Tick, Celebrate : LongInt;
  KeyT : Array[0..3] Of LongInt;
  CamX, CamY : LongInt;
  Banner, Banner2, Msg : String;
  BannerT, BannerC : LongInt;
  PanelDirty, TestMode : LongInt;
  GoalMin : Array[0..31] Of LongInt;
  GoalNum, GoalTeam : Array[0..31] Of LongInt;
  NGoals : LongInt;
  { essais }
  TKick, TThrow, TCorner, TGoalKick, TFree, TPen, TOffside, TStuck, TPost : LongInt;
  { sons }
  SndBuf : Array[0..60000] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd : LongInt;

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

Function Two(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  If Length(S) < 2 Then S := '0' + S;
  Two := S;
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
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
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

{ distance (unites 1/256 de point) ; precision de 1/16 de point }
Function Dist(Dx, Dy : LongInt) : LongInt;
Begin
  Dx := Dx Div 16; Dy := Dy Div 16;
  Dist := ISqrt(Dx * Dx + Dy * Dy) * 16;
End;

{ direction (0..7) d'un vecteur }
Function DirOf(Dx, Dy : LongInt) : LongInt;
Var Ax, Ay : LongInt;
Begin
  Ax := Abs(Dx); Ay := Abs(Dy);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    DirOf := 0;
    Exit;
  End;
  If Ax * 1000 < Ay * 414 Then
  Begin
    If Dy < 0 Then DirOf := 0 Else DirOf := 4;
  End
  Else If Ay * 1000 < Ax * 414 Then
  Begin
    If Dx > 0 Then DirOf := 2 Else DirOf := 6;
  End
  Else If Dx > 0 Then
  Begin
    If Dy < 0 Then DirOf := 1 Else DirOf := 3;
  End
  Else If Dy > 0 Then DirOf := 5
  Else DirOf := 7;
End;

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
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadSens, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadSync, PadShot, RumbleT, RumbleBig, NoAsk : LongInt;
  PadDX, PadDY, PadSp : LongInt;       { direction (x1000) et vitesse (%) du stick ou de la croix ; 0 : rien }
  PadSub : String;                     { ligne sous PAUSE (manette debranchee) }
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
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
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
  InDlg : LongInt;
  { soccer en ligne : NetSoc 0 hors ligne, 1 hote (place 0, il calcule le match), 2 invite }
  NetSoc, NetPh, NetWait, NetEndT, NetSTick, NetISent, NetWas, NetGotH : LongInt;
  NetGTeam, NetGForm, NetGStyle, NetPadT, NetTab, NetLastI, NetLastP : LongInt;
  NetSndSeq, NetSndId, NetLastSeq, NetBanC : LongInt;
  NetBan, NetBan2, NetMsgS : String;
  NetStat : Array[0..63] Of Byte;
  { commandes des deux equipes humaines (hote) : la commande "courante" est
    dans Ctl, KeyT, SpaceDown... ; l'autre est rangee ici }
  CtxCtl, CtxSpace, CtxX, CtxCharg, CtxPow, CtxPDX, CtxPDY, CtxPSp : Array[0..1] Of LongInt;
  CtxKey : Array[0..1, 0..3] Of LongInt;
  NetSavT : Array[0..3] Of LongInt;
  NetAge, NetBusy, NetGoals, NetTN : LongInt;
  NetEndMsg : String;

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

{ mon equipe : 0 (hote ou hors ligne), 1 (invite) }
Function NetMe : LongInt;
Begin
  If NetSoc = 2 Then NetMe := 1 Else NetMe := 0;
End;

{ ligne d'etat du match en ligne quand le jeu n'a rien a dire }
Function NetIdle : String;
Begin
  NetIdle := 'En ligne contre ' + OppName + ' : vous jouez ' + TName[TeamId[NetMe]] +
             ' (fl' + Chr(138) + 'ches, Espace, X, Entr' + Chr(130) + 'e, Tab).';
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

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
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

{ ==================================================================== }
{ Bruitages (fabriques au demarrage, 8 bits, 11025 Hz, joues par MDM)   }
{ ==================================================================== }

{ son N : onde de F1 vers F2 (Hz), duree Ms, volume Vol ; Trill : battement (sifflet) }
Procedure MakeTone(N, F1, F2, Ms, Vol, Trill : LongInt);
Var K, Len, Fq, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    Fq := F1 + (F2 - F1) * K Div Len;
    If Trill > 0 Then
      If ((K * Trill Div SndRate) And 1) <> 0 Then Fq := Fq + Fq Div 12;
    Ph := (Ph + Fq * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

{ son N : bruit (frappe, foule) ; Hold : echantillons tenus (grave si grand) ; Swell : la foule monte }
Procedure MakeNoise(N, Ms, Vol, Hold, Swell : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  R := 12345 + N * 777; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If Swell <> 0 Then
    Begin
      If K < Len Div 3 Then Env := K * 255 Div (Len Div 3 + 1) Else Env := 255 * (Len - K) Div (Len - Len Div 3 + 1);
    End
    Else
    Begin
      If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
      Env := Env * Env Div 255;
    End;
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

{ MDM.DLL (composant Multimedia) est chargee a l'execution : sans elle, le jeu
  fonctionne sans son au lieu de refuser de demarrer }
Var
  MdmFn : LongInt;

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

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If NetSoc = 1 Then
  Begin
    NetSndSeq := (NetSndSeq + 1) And 255; NetSndId := N;
  End;
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Const
  SN_KICK = 0; SN_WHISTLE = 1; SN_LONGWH = 2; SN_GOAL = 3; SN_OOH = 4; SN_POST = 5; SN_HEAD = 6; SN_CATCH = 7;
  SN_SHOT = 8;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; MakeNoise(SN_KICK, 60, 90, 2, 0);              { passe }
  SndPrio := 2; MakeNoise(SN_SHOT, 90, 125, 2, 0);             { tir }
  SndPrio := 4; MakeTone(SN_WHISTLE, 2900, 2800, 260, 45, 28); { coup de sifflet }
  SndPrio := 5; MakeTone(SN_LONGWH, 2900, 2750, 900, 45, 24);  { mi-temps, fin }
  SndPrio := 6; MakeNoise(SN_GOAL, 2000, 70, 1, 1);            { la foule : but }
  SndPrio := 3; MakeNoise(SN_OOH, 800, 50, 3, 1);              { la foule : occasion manquee }
  SndPrio := 3; MakeTone(SN_POST, 900, 640, 160, 60, 0);       { poteau }
  SndPrio := 1; MakeNoise(SN_HEAD, 50, 70, 4, 0);              { tete }
  SndPrio := 2; MakeNoise(SN_CATCH, 70, 80, 6, 0);             { le gardien capte }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Geometrie du terrain (unites 1/256 de point, 1 m = 2048)              }
{ ==================================================================== }

Const
  X0 = PX0 * F; X1 = (PX0 + PPW) * F; Y0 = PY0 * F; Y1 = (PY0 + PPL) * F;
  CXf = (PX0 + PPW Div 2) * F; CYf = (PY0 + PPL Div 2) * F;
  HalfW = 34 * MF; PLen = 105 * MF;
  GoalHW = 7496;                { 3,66 m }
  BoxD = 33792; BoxHW = 41288;  { surface de reparation : 16,5 m, 40,32 m de large }
  GAD = 11264; GAHW = 18760;    { surface de but : 5,5 m, 18,32 m }
  PenD = 22528;                 { point de penalty : 11 m }
  CircR = 18739;                { rond central : 9,15 m }
  BarH = 4997;                  { barre : 2,44 m }
  NetD = 4096;                  { profondeur du filet : 2 m }
  PostR = 400;

Var
  CamL, CamT : LongInt;

{ ==================================================================== }
{ Image du terrain (monde de WW x WH points, ligne par ligne)            }
{ ==================================================================== }

Procedure PPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < WW) And (Y >= 0) And (Y < WH) Then Pitch[Y * WW + X] := C;
End;

Procedure PRect(X1_, Y1_, X2_, Y2_, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1_ To Y2_ Do
    For X := X1_ To X2_ Do PPix(X, Y, C);
End;

{ cercle de rayon R (points), traits de 2 points ; Part : 0 entier, 1 hors de la bande [Ya, Yb] }
Procedure PCircle(Cx, Cy, R, Ya, Yb, Part : LongInt);
Var X, Y, Rr, K : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    Rr := (R - K) * (R - K);
    For X := -(R - K) To R - K Do
    Begin
      Y := ISqrt(Rr - X * X);
      If (Part = 0) Or (Cy - Y < Ya) Or (Cy - Y > Yb) Then PPix(Cx + X, Cy - Y, C_LINE);
      If (Part = 0) Or (Cy + Y < Ya) Or (Cy + Y > Yb) Then PPix(Cx + X, Cy + Y, C_LINE);
    End;
    For Y := -(R - K) To R - K Do
    Begin
      X := ISqrt(Rr - Y * Y);
      If (Part = 0) Or (Cy + Y < Ya) Or (Cy + Y > Yb) Then
      Begin
        PPix(Cx + X, Cy + Y, C_LINE);
        PPix(Cx - X, Cy + Y, C_LINE);
      End;
    End;
  End;
End;

{ texte de la police VGA dans l'image du terrain }
Procedure PText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then PPix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

Procedure Boards(Y, Top : LongInt);
Var X, K, C : LongInt; S : String;
Begin
  K := 0;
  X := PX0 - 24;
  While X < PX0 + PPW + 24 Do
  Begin
    Case K Mod 4 Of
      0 : Begin C := C_BOARD1; S := 'OS2-ZERO'; End;
      1 : Begin C := C_BOARD2; S := 'PASCAL'; End;
      2 : Begin C := C_BOARD3; S := 'OS/2 WARP'; End;
    Else
      Begin C := C_BOARD4; S := 'GLADIR'; End;
    End;
    PRect(X, Y, X + 94, Y + 17, C);
    PRect(X, Y + 18, X + 94, Y + 19, C_BLACK);
    PText(X + (95 - Length(S) * 8) Div 2, Y + 1, S, C_WHITE);
    X := X + 96;
    Inc(K);
  End;
End;

Procedure GoalNet(Top : Boolean);
Var X, Y, Gx1, Gx2, Ya, Yb : LongInt;
Begin
  Gx1 := (CXf - GoalHW) Div F; Gx2 := (CXf + GoalHW) Div F;
  If Top Then
  Begin
    Ya := PY0 - NetD Div F; Yb := PY0 - 1;
  End
  Else
  Begin
    Ya := PY0 + PPL + 1; Yb := PY0 + PPL + NetD Div F;
  End;
  For Y := Ya To Yb Do
    For X := Gx1 To Gx2 Do
      If ((X - Gx1) Mod 3 = 0) Or ((Y - Ya) Mod 3 = 0) Then PPix(X, Y, C_NET) Else PPix(X, Y, C_NETBK);
  { cadre du filet }
  PRect(Gx1 - 1, Ya, Gx1, Yb, C_GRAY); PRect(Gx2, Ya, Gx2 + 1, Yb, C_GRAY);
  If Top Then PRect(Gx1 - 1, Ya, Gx2 + 1, Ya + 1, C_GRAY) Else PRect(Gx1 - 1, Yb - 1, Gx2 + 1, Yb, C_GRAY);
End;

Procedure RenderPitch;
Var X, Y, C, St, Cx, Cy, R, Ba, Bb, Bw, Ga, Gw, Ps : LongInt;
Begin
  { pourtour : herbe plus sombre }
  For Y := 0 To WH - 1 Do
    For X := 0 To WW - 1 Do
    Begin
      If Rnd(6) = 0 Then C := C_SURR2 Else C := C_SURR;
      Pitch[Y * WW + X] := C;
    End;
  { piste et panneaux derriere les buts, bandes le long des touches }
  Boards(4, 1);
  Boards(WH - 24, 0);
  For Y := PY0 - 8 To PY0 + PPL + 8 Do
  Begin
    If ((Y Div 64) And 1) = 0 Then C := C_BOARD1 Else C := C_BOARD3;
    PRect(PX0 - 30, Y, PX0 - 26, Y, C);
    PRect(PX0 + PPW + 26, Y, PX0 + PPW + 30, Y, C);
  End;
  { pelouse : bandes de 4 m tondues dans le sens de la longueur }
  For Y := PY0 - 6 To PY0 + PPL + 6 Do
    For X := PX0 - 6 To PX0 + PPW + 6 Do
    Begin
      St := ((X - PX0 + 64) Div 32) And 1;
      If St = 0 Then
      Begin
        If Rnd(5) = 0 Then C := C_G2 Else C := C_G1;
      End
      Else If Rnd(5) = 0 Then C := C_G4 Else C := C_G3;
      Pitch[Y * WW + X] := C;
    End;
  { lignes de touche et de but, mediane }
  PRect(PX0 - 1, PY0 - 1, PX0 + PPW, PY0, C_LINE);
  PRect(PX0 - 1, PY0 + PPL - 1, PX0 + PPW, PY0 + PPL, C_LINE);
  PRect(PX0 - 1, PY0 - 1, PX0, PY0 + PPL, C_LINE);
  PRect(PX0 + PPW - 1, PY0 - 1, PX0 + PPW, PY0 + PPL, C_LINE);
  Cy := PY0 + PPL Div 2; Cx := PX0 + PPW Div 2;
  PRect(PX0, Cy - 1, PX0 + PPW - 1, Cy, C_LINE);
  PCircle(Cx, Cy, CircR Div F, 0, 0, 0);
  PRect(Cx - 2, Cy - 2, Cx + 1, Cy + 1, C_LINE);
  { surfaces de reparation et de but, points de penalty, arcs }
  Bw := BoxHW Div F; Gw := GAHW Div F; Ba := BoxD Div F; Ga := GAD Div F; Ps := PenD Div F;
  R := CircR Div F;
  { haut }
  PRect(Cx - Bw, PY0 + Ba - 1, Cx + Bw, PY0 + Ba, C_LINE);
  PRect(Cx - Bw - 1, PY0, Cx - Bw, PY0 + Ba, C_LINE);
  PRect(Cx + Bw, PY0, Cx + Bw + 1, PY0 + Ba, C_LINE);
  PRect(Cx - Gw, PY0 + Ga - 1, Cx + Gw, PY0 + Ga, C_LINE);
  PRect(Cx - Gw - 1, PY0, Cx - Gw, PY0 + Ga, C_LINE);
  PRect(Cx + Gw, PY0, Cx + Gw + 1, PY0 + Ga, C_LINE);
  PRect(Cx - 1, PY0 + Ps - 1, Cx + 1, PY0 + Ps + 1, C_LINE);
  PCircle(Cx, PY0 + Ps, R, -1000, PY0 + Ba, 1);
  { bas }
  Bb := PY0 + PPL;
  PRect(Cx - Bw, Bb - Ba - 1, Cx + Bw, Bb - Ba, C_LINE);
  PRect(Cx - Bw - 1, Bb - Ba, Cx - Bw, Bb, C_LINE);
  PRect(Cx + Bw, Bb - Ba, Cx + Bw + 1, Bb, C_LINE);
  PRect(Cx - Gw, Bb - Ga - 1, Cx + Gw, Bb - Ga, C_LINE);
  PRect(Cx - Gw - 1, Bb - Ga, Cx - Gw, Bb, C_LINE);
  PRect(Cx + Gw, Bb - Ga, Cx + Gw + 1, Bb, C_LINE);
  PRect(Cx - 1, Bb - Ps - 1, Cx + 1, Bb - Ps + 1, C_LINE);
  PCircle(Cx, Bb - Ps, R, Bb - Ba, 100000, 1);
  { quarts de cercle des coins (1 m) }
  For X := 0 To 8 Do
  Begin
    Y := ISqrt(64 - X * X);
    PPix(PX0 + X, PY0 + Y, C_LINE); PPix(PX0 + Y, PY0 + X, C_LINE);
    PPix(PX0 + PPW - 1 - X, PY0 + Y, C_LINE); PPix(PX0 + PPW - 1 - Y, PY0 + X, C_LINE);
    PPix(PX0 + X, Bb - 1 - Y, C_LINE); PPix(PX0 + Y, Bb - 1 - X, C_LINE);
    PPix(PX0 + PPW - 1 - X, Bb - 1 - Y, C_LINE); PPix(PX0 + PPW - 1 - Y, Bb - 1 - X, C_LINE);
  End;
  { drapeaux de coin }
  PRect(PX0 - 2, PY0 - 7, PX0 - 1, PY0 - 1, C_YELLOW); PRect(PX0 + PPW, PY0 - 7, PX0 + PPW + 1, PY0 - 1, C_YELLOW);
  PRect(PX0 - 2, Bb, PX0 - 1, Bb + 6, C_YELLOW); PRect(PX0 + PPW, Bb, PX0 + PPW + 1, Bb + 6, C_YELLOW);
  GoalNet(True);
  GoalNet(False);
End;

{ ==================================================================== }
{ Dessin dans la vue (Fb : lignes de bas en haut)                       }
{ ==================================================================== }

Procedure VPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < VW) And (Y >= 0) And (Y < VH) Then Fb[(VH - 1 - Y) * VW + X] := C;
End;

Procedure VHLine(Xa, Xb, Y, C : LongInt);
Var X : LongInt;
Begin
  If (Y < 0) Or (Y >= VH) Then Exit;
  If Xa < 0 Then Xa := 0;
  If Xb > VW - 1 Then Xb := VW - 1;
  For X := Xa To Xb Do Fb[(VH - 1 - Y) * VW + X] := C;
End;

Procedure VRect(Xa, Ya, Xb, Yb, C : LongInt);
Var Y : LongInt;
Begin
  For Y := Ya To Yb Do VHLine(Xa, Xb, Y, C);
End;

Procedure VEll(Cx, Cy, Rx, Ry, C : LongInt);
Var Y, W : LongInt;
Begin
  If Ry <= 0 Then
  Begin
    VHLine(Cx - Rx, Cx + Rx, Cy, C);
    Exit;
  End;
  For Y := -Ry To Ry Do
  Begin
    W := Rx * ISqrt((Ry * Ry - Y * Y) * 100) Div (Ry * 10);
    VHLine(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

Procedure VLine(Xa, Ya, Xb, Yb, C : LongInt);
Var Dx, Dy, N, K : LongInt;
Begin
  Dx := Xb - Xa; Dy := Yb - Ya;
  N := MaxL(Abs(Dx), Abs(Dy));
  If N = 0 Then
  Begin
    VPix(Xa, Ya, C);
    Exit;
  End;
  For K := 0 To N Do VPix(Xa + Dx * K Div N, Ya + Dy * K Div N, C);
End;

Procedure VText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then VPix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

{ texte agrandi deux fois, avec ombre }
Procedure VBig(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K, Px_, Py_ : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Px_ := X + (I - 1) * 16 + K * 2; Py_ := Y + R * 2;
          VRect(Px_ + 2, Py_ + 2, Px_ + 3, Py_ + 3, C_BLACK);
        End;
    End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Px_ := X + (I - 1) * 16 + K * 2; Py_ := Y + R * 2;
          VRect(Px_, Py_, Px_ + 1, Py_ + 1, C);
        End;
    End;
End;

{ ==================================================================== }
{ Joueurs et ballon                                                     }
{ ==================================================================== }

Function TeamOf(P : LongInt) : LongInt;
Begin
  TeamOf := P Div 11;
End;

Function ShirtC(P : LongInt) : LongInt;
Begin
  If Role[P] = 0 Then ShirtC := C_T + 8 * TeamOf(P) + 4 Else ShirtC := C_T + 8 * TeamOf(P);
End;

{ joueur P, pieds en (Sx, Sy) dans la vue }
Procedure DrawPlayer(P, Sx, Sy : LongInt);
Var T, D, S, Ex, Ey, Sh, Stp, Sho, Sk, Sc, Hc, Hx, Hy, Lx, Rx, K : LongInt;
Begin
  T := TeamOf(P); D := Dir[P];
  Ex := DXv[D]; Ey := DYv[D];
  Sh := ShirtC(P);
  If Role[P] = 0 Then Stp := Sh Else Stp := C_T + 8 * T + 1;
  Sho := C_T + 8 * T + 2; Sk := C_T + 8 * T + 3;
  Case Skin[P] Of
    0 : Sc := C_SKIN1;
    1 : Sc := C_SKIN2;
  Else
    Sc := C_SKIN3;
  End;
  Case Hair[P] Of
    0 : Hc := C_HAIR1;
    1 : Hc := C_HAIR2;
  Else
    Hc := C_HAIR3;
  End;
  Case Act[P] Of
    A_SLIDE, A_DIVE :
      Begin
        { couche dans le sens de l'action }
        VEll(Sx + 1, Sy + 1, 7, 3, C_SHADOW);
        VLine(Sx, Sy - 3, Sx + Ex * 8 Div 1000, Sy - 3 + Ey * 8 Div 1000, Sk);
        VLine(Sx + 1, Sy - 3, Sx + 1 + Ex * 8 Div 1000, Sy - 3 + Ey * 8 Div 1000, Sk);
        VEll(Sx - Ex * 2 Div 1000, Sy - 4 - Ey * 2 Div 1000, 3, 3, Sh);
        VEll(Sx - Ex * 1 Div 1000, Sy - 4 - Ey * 1 Div 1000, 2, 2, Sho);
        VEll(Sx - Ex * 6 Div 1000, Sy - 5 - Ey * 6 Div 1000, 2, 2, Sc);
        VPix(Sx - Ex * 7 Div 1000, Sy - 6 - Ey * 7 Div 1000, Hc);
        If Act[P] = A_DIVE Then
        Begin
          VPix(Sx - Ex * 9 Div 1000 - 2, Sy - 6 - Ey * 9 Div 1000, C_GLOVE);
          VPix(Sx - Ex * 9 Div 1000 + 2, Sy - 6 - Ey * 9 Div 1000, C_GLOVE);
        End;
        Exit;
      End;
    A_FALL :
      Begin
        VEll(Sx, Sy, 8, 3, C_SHADOW);
        VHLine(Sx + 2, Sx + 8, Sy - 3, Sk);
        VHLine(Sx + 2, Sx + 8, Sy - 1, Sk);
        VRect(Sx - 1, Sy - 4, Sx + 2, Sy - 1, Sho);
        VEll(Sx - 4, Sy - 3, 3, 3, Sh);
        VEll(Sx - 8, Sy - 3, 2, 2, Sc);
        VPix(Sx - 9, Sy - 4, Hc);
        Exit;
      End;
  End;
  { course : jambes et bras en opposition }
  K := (Phase[P] Div 3) Mod 4;
  If (Abs(Vx[P]) + Abs(Vy[P]) < 40) And (Act[P] <> A_JOY) Then K := 0;
  Case K Of
    1 : S := 3;
    3 : S := -3;
  Else
    S := 0;
  End;
  { ombre }
  VEll(Sx + 2, Sy, 5, 2, C_SHADOW);
  { jambes (bas) et chaussures }
  Lx := Sx - 2; Rx := Sx + 1;
  VLine(Lx, Sy - 6, Lx + Ex * S Div 1000, Sy + Ey * S Div 1000, Sk);
  VLine(Rx, Sy - 6, Rx - Ex * S Div 1000, Sy - Ey * S Div 1000, Sk);
  VPix(Lx + Ex * S Div 1000, Sy + Ey * S Div 1000, C_BLACK);
  VPix(Rx - Ex * S Div 1000, Sy - Ey * S Div 1000, C_BLACK);
  { short }
  VRect(Sx - 3, Sy - 9, Sx + 2, Sy - 6, Sho);
  { maillot (rayures verticales eventuelles) }
  VEll(Sx, Sy - 12, 4, 3, Sh);
  If Stp <> Sh Then
  Begin
    VLine(Sx - 2, Sy - 14, Sx - 2, Sy - 10, Stp);
    VLine(Sx + 1, Sy - 15, Sx + 1, Sy - 9, Stp);
  End;
  { bras }
  If Act[P] = A_JOY Then
  Begin
    VLine(Sx - 4, Sy - 13, Sx - 6, Sy - 19, Sc);
    VLine(Sx + 4, Sy - 13, Sx + 6, Sy - 19, Sc);
  End
  Else
  Begin
    VLine(Sx - 5, Sy - 12, Sx - 5 - Ex * S Div 1000, Sy - 9 - Ey * S Div 1000, Sc);
    VLine(Sx + 4, Sy - 12, Sx + 4 + Ex * S Div 1000, Sy - 9 + Ey * S Div 1000, Sc);
    If Role[P] = 0 Then
    Begin
      VPix(Sx - 5 - Ex * S Div 1000, Sy - 9 - Ey * S Div 1000, C_GLOVE);
      VPix(Sx + 4 + Ex * S Div 1000, Sy - 9 + Ey * S Div 1000, C_GLOVE);
    End;
  End;
  { tete : cheveux du cote oppose au regard }
  Hx := Sx; Hy := Sy - 17;
  VEll(Hx, Hy, 2, 2, Sc);
  If D = 0 Then VEll(Hx, Hy, 2, 2, Hc)
  Else
  Begin
    VPix(Hx - Ex * 2 Div 1000, Hy - 1 - Ey * 2 Div 1000, Hc);
    VPix(Hx - Ex * 2 Div 1000 + 1, Hy - 1 - Ey * 2 Div 1000, Hc);
    VPix(Hx - 1, Hy - 2, Hc); VPix(Hx, Hy - 2, Hc); VPix(Hx + 1, Hy - 2, Hc);
  End;
End;

Procedure DrawBall;
Var Sx, Sy, H, K : LongInt;
Begin
  Sx := Bx Div F - CamL; Sy := By Div F - CamT; H := Bz Div F;
  VEll(Sx + 1 + H Div 4, Sy + 1, 2, 1, C_SHADOW);
  VEll(Sx, Sy - 2 - H, 2, 2, C_WHITE);
  K := ((Abs(Bx) + Abs(By)) Div (F * 3)) Mod 4;
  Case K Of
    0 : VPix(Sx - 1, Sy - 3 - H, C_BALLB);
    1 : VPix(Sx + 1, Sy - 3 - H, C_BALLB);
    2 : VPix(Sx + 1, Sy - 1 - H, C_BALLB);
  Else
    VPix(Sx - 1, Sy - 1 - H, C_BALLB);
  End;
  VPix(Sx, Sy - 2 - H, C_BALLB);
End;

{ poteaux et barres : par-dessus les joueurs }
Procedure DrawGoals;
Var Gx1, Gx2, Y, K : LongInt;
Begin
  Gx1 := (CXf - GoalHW) Div F - CamL; Gx2 := (CXf + GoalHW) Div F - CamL;
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Y := PY0 - CamT Else Y := PY0 + PPL - CamT;
    VRect(Gx1 - 1, Y - 3, Gx1 + 1, Y + 1, C_WHITE);
    VRect(Gx2 - 1, Y - 3, Gx2 + 1, Y + 1, C_WHITE);
    VRect(Gx1, Y - 3, Gx2, Y - 2, C_WHITE);
  End;
End;

{ ==================================================================== }
{ Match : reperes des equipes, placement                               }
{ ==================================================================== }

Const
  K_PASS = 0; K_LOB = 1; K_SHOT = 2; K_CLEAR = 3; K_THROW = 4; K_HEAD = 5;

Var
  TgX, TgY, TgS, SlideDone, Skip : Array[0..NP - 1] Of LongInt;
  PassTarget, KickP, PenKick : LongInt;
  { compteurs des essais (/TEST) : 0 passes, 1 passes aeriennes, 2 tirs, 3 degagements, 4 duels gagnes,
    5 tacles reussis, 6 interceptions, 7 passes recues, 8 arrets, 9 tetes }
  DbgN : Array[0..9] Of LongInt;
  SetKind, SOKicked, SOWait, LastShotT, PenSide, Human : LongInt;

{ y du joueur dans le repere de l'equipe T : 0 = son but, 1000 = but adverse }
Function FyOf(T, Y : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then FyOf := (Y1 - Y) Div (PLen Div 1000) Else FyOf := (Y - Y0) Div (PLen Div 1000);
End;

{ x dans le repere de l'equipe (-1000 gauche, 1000 droite, dans le sens de l'attaque) }
Function FxOf(T, X : LongInt) : LongInt;
Begin
  FxOf := Side[T] * ((X - CXf) Div (HalfW Div 1000));
End;

Function WX(T, Fx : LongInt) : LongInt;
Begin
  WX := CXf + Side[T] * (Fx * (HalfW Div 1000));
End;

Function WY(T, Fy : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then WY := Y1 - Fy * (PLen Div 1000) Else WY := Y0 + Fy * (PLen Div 1000);
End;

Function OppGoalY(T : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then OppGoalY := Y0 Else OppGoalY := Y1;
End;

Function OwnGoalY(T : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then OwnGoalY := Y1 Else OwnGoalY := Y0;
End;

Function Active(P : LongInt) : Boolean;
Begin
  Active := Sent[P] = 0;
End;

Function IsHuman(P : LongInt) : Boolean;
Begin
  IsHuman := (AutoAll = 0) And (TeamOf(P) = Human) And (P = Ctl);
  { en ligne : le joueur controle de l'autre equipe humaine }
  If (NetSoc = 1) And (AutoAll = 0) And (TeamOf(P) <> Human) And (P = CtxCtl[TeamOf(P)]) Then IsHuman := True;
End;

Function HumanTeam(T : LongInt) : Boolean;
Begin
  HumanTeam := (AutoAll = 0) And (T = Human);
  If NetSoc = 1 Then HumanTeam := (T = 0) Or (T = 1);
End;

{ joueur controle de l'equipe humaine T }
Function CtlOf(T : LongInt) : LongInt;
Begin
  If T = Human Then CtlOf := Ctl Else If NetSoc = 1 Then CtlOf := CtxCtl[T] Else CtlOf := -1;
End;

{ en ligne (hote) : la commande courante devient celle de l'equipe T }
Procedure NetCtx(T : LongInt);
Var K : LongInt;
Begin
  If (NetSoc <> 1) Or (T = Human) Or (T < 0) Or (T > 1) Then Exit;
  CtxCtl[Human] := Ctl; CtxSpace[Human] := SpaceDown; CtxX[Human] := XDown; CtxCharg[Human] := Charging;
  CtxPow[Human] := ShootPow; CtxPDX[Human] := PadDX; CtxPDY[Human] := PadDY; CtxPSp[Human] := PadSp;
  For K := 0 To 3 Do CtxKey[Human, K] := KeyT[K];
  Human := T;
  Ctl := CtxCtl[T]; SpaceDown := CtxSpace[T]; XDown := CtxX[T]; Charging := CtxCharg[T];
  ShootPow := CtxPow[T]; PadDX := CtxPDX[T]; PadDY := CtxPDY[T]; PadSp := CtxPSp[T];
  For K := 0 To 3 Do KeyT[K] := CtxKey[T, K];
End;

{ dans la surface de reparation que defend l'equipe T }
Function InBox(T, X, Y : LongInt) : Boolean;
Var Fy : LongInt;
Begin
  Fy := FyOf(T, Y);
  InBox := (Abs(X - CXf) <= BoxHW) And (Fy >= -20) And (Fy <= BoxD Div (PLen Div 1000));
End;

Function RateOf(T : LongInt) : LongInt;
Begin
  RateOf := TRate[TeamId[T]];
End;

{ bonus de duel et d'interception de l'equipe T pres de son but : le jeu defensif est mieux organise,
  le jeu offensif laisse des espaces }
Function DefBonus(T : LongInt) : LongInt;
Begin
  DefBonus := 0;
  If FyOf(T, By) > 450 Then Exit;
  Case Style[T] Of
    0 : DefBonus := -10;
    2 : DefBonus := 14;
  End;
End;

{ cible de placement du joueur P (tactique, ballon, possession) }
Procedure FormTarget(P : LongInt; Var Tx, Ty : LongInt);
Var T, Fx, Fy, Bf, Bfx, Shift, Lim : LongInt; Poss : Boolean;
Begin
  T := TeamOf(P);
  Bf := FyOf(T, By); Bfx := FxOf(T, Bx);
  Poss := ((Own >= 0) And (TeamOf(Own) = T)) Or ((State = S_SET) And (RTeam = T));
  Fy := HomeY[P];
  If Role[P] = 0 Then
  Begin
    Tx := WX(T, Bfx Div 12); Ty := WY(T, 18);
    Exit;
  End;
  Shift := (Bf - 320) * 55 Div 100;
  Fy := Fy + Shift;
  If Poss Then Fy := Fy + 60 Else Fy := Fy - 30;
  { style : l'offensif monte tout le bloc ; le defensif recule sa defense et son milieu,
    ses attaquants restent devant pour la contre-attaque }
  Case Style[T] Of
    0 : If Role[P] = 3 Then Fy := Fy + 20 Else Fy := Fy + 35;
    2 : If Role[P] = 1 Then Fy := Fy - 50 Else If Role[P] = 2 Then Fy := Fy - 30;
  End;
  If Role[P] = 1 Then Fy := Clamp(Fy, 60, 620)
  Else If Role[P] = 2 Then Fy := Clamp(Fy, 150, 850)
  Else Fy := Clamp(Fy, 250, 950);
  { hors-jeu : rester en deca de l'avant-dernier defenseur (sauf derriere le ballon) }
  If Poss Then
  Begin
    Lim := OffLine[T] - 15;
    If Lim < Bf Then Lim := Bf;
    If Fy > Lim Then Fy := Lim;
  End;
  { defense : bloc resserre vers le ballon }
  Fx := HomeX[P] * 85 Div 100 + Bfx * 30 Div 100;
  If Not Poss Then Fx := HomeX[P] * 70 Div 100 + Bfx * 38 Div 100;
  Fx := Clamp(Fx, -950, 950);
  Tx := WX(T, Fx); Ty := WY(T, Fy);
End;

Procedure SetupPlayers;
Var T, I, P, F0, Nd, Nm : LongInt;
Begin
  For T := 0 To 1 Do
  Begin
    F0 := Form[T] * 11;
    Nd := FormDef[Form[T]]; Nm := FormMid[Form[T]];
    For I := 0 To 10 Do
    Begin
      P := T * 11 + I;
      HomeX[P] := FormX[F0 + I]; HomeY[P] := FormY[F0 + I];
      If I = 0 Then Role[P] := 0
      Else If I <= Nd Then Role[P] := 1
      Else If I <= Nd + Nm Then Role[P] := 2
      Else Role[P] := 3;
    End;
  End;
End;

Procedure NewTeams;
Var T, I, P, Lv : LongInt;
Begin
  For T := 0 To 1 Do
    For I := 0 To 10 Do
    Begin
      P := T * 11 + I;
      Num[P] := ShirtNo[I];
      Sent[P] := 0; Yel[P] := 0; Act[P] := A_NONE; ActT[P] := 0; Vx[P] := 0; Vy[P] := 0;
      Spd[P] := 470 + RateOf(T) + Rnd(40);
      If HumanTeam(T) Then Lv := 100
      Else
        Case Level Of
          0 : Lv := 88;
          1 : Lv := 96;
        Else
          Lv := 104;
        End;
      Spd[P] := Spd[P] * Lv Div 100;
      Skin[P] := Rnd(3); Hair[P] := Rnd(3);
      DecT[P] := 0; OffFlag[P] := 0; Phase[P] := Rnd(12);
    End;
  SetupPlayers;
  For P := 0 To NP - 1 Do
    If Role[P] = 0 Then Spd[P] := Spd[P] * 92 Div 100;
End;

{ deuxieme defenseur le plus en arriere (repere de l'equipe T qui attaque) }
Procedure ComputeOffLines;
Var T, O, P, A, B, V : LongInt;
Begin
  For T := 0 To 1 Do
  Begin
    O := 1 - T;
    A := -9999; B := -9999;
    For P := O * 11 To O * 11 + 10 Do
      If Active(P) Then
      Begin
        V := FyOf(T, Py[P]);
        If V > A Then
        Begin
          B := A; A := V;
        End
        Else If V > B Then B := V;
      End;
    If B < 500 Then B := 500;
    OffLine[T] := B;
  End;
End;

{ ==================================================================== }
{ Ballon : frappes                                                      }
{ ==================================================================== }

Procedure MarkOffside(P : LongInt);
Var T, Q, Bf : LongInt;
Begin
  For Q := 0 To NP - 1 Do OffFlag[Q] := 0;
  If (OffsideOn = 0) Or (Period = 5) Then Exit;
  If (KickKind = K_THROW) Or (SetKind = R_CORNER) Or (SetKind = R_GOALKICK) Or (SetKind = R_THROW) Then Exit;
  T := TeamOf(P);
  ComputeOffLines;
  Bf := FyOf(T, By);
  For Q := T * 11 To T * 11 + 10 Do
    If (Q <> P) And Active(Q) Then
      If (FyOf(T, Py[Q]) > 500) And (FyOf(T, Py[Q]) > Bf + 5) And (FyOf(T, Py[Q]) > OffLine[T] + 5) Then
        OffFlag[Q] := 1;
End;

{ frappe du joueur P vers (Tx, Ty) ; Power de 0 a 100 (tirs) }
Procedure Kick(P, Tx, Ty, Kind, Power : LongInt);
Var T, Dx, Dy, D, E, Ux, Uy, V, Tt, Rate, Cx_, Hz : LongInt;
Begin
  T := TeamOf(P);
  Rate := RateOf(T);
  If Not HumanTeam(T) Then
    Case Level Of
      0 : Rate := Rate - 12;
      2 : Rate := Rate + 5;
    End;
  Dx := Tx - Bx; Dy := Ty - By;
  D := Dist(Dx, Dy);
  If D < 256 Then D := 256;
  { imprecision perpendiculaire (pour mille de la distance) }
  Case Kind Of
    K_SHOT :
      Begin
        E := (104 - Rate) * 3 + Power * 3 Div 2 + D Div 2048;
        { penalty : tir pose, a onze metres }
        If SetKind = R_PENALTY Then E := E Div 3;
      End;
    K_LOB, K_CLEAR : E := (104 - Rate) * 3 + 25;
    K_HEAD : E := 120;
  Else
    E := (104 - Rate) * 2 + 10;
  End;
  If E < 5 Then E := 5;
  E := Rnd(2 * E + 1) - E;
  Tx := Tx - Dy * E Div 1000; Ty := Ty + Dx * E Div 1000;
  Dx := Tx - Bx; Dy := Ty - By;
  D := Dist(Dx, Dy);
  If D < 256 Then D := 256;
  Ux := Dx * 100 Div (D Div 10); Uy := Dy * 100 Div (D Div 10);
  Case Kind Of
    K_PASS :
      Begin
        V := Clamp(D Div 12 + 400, 500, 2600);
        Bvz := 0;
      End;
    K_LOB, K_CLEAR, K_THROW :
      Begin
        Tt := 26 + D Div 4096;
        If Kind = K_THROW Then Tt := 18 + D Div 6000;
        If Tt > 55 Then Tt := 55;
        V := D Div Tt;
        Bvz := 16 * Tt;
        If Kind = K_CLEAR Then V := V * 11 Div 10;
      End;
    K_HEAD :
      Begin
        V := Clamp(D Div 14, 500, 1300);
        Bvz := 60;
      End;
  Else
    Begin
      V := 1700 + Power * 12;
      Hz := Power * 4 + Rnd(160) - 70;
      If Hz < 0 Then Hz := 0;
      Bvz := Hz;
    End;
  End;
  Bvx := Ux * V Div 1000; Bvy := Uy * V Div 1000;
  If Kind = K_THROW Then Bz := 1900 Else If Bz < 0 Then Bz := 0;
  Own := -1;
  LastT := T; LastP := P; NoCatchP := P; NoCatchT := 8; KickTeam := T; KickKind := Kind; LooseT := 0;
  For Cx_ := 0 To NP - 1 Do Skip[Cx_] := 0;
  PassTarget := -1; KickP := P;
  MarkOffside(P);
  PenKick := Ord(SetKind = R_PENALTY);
  SetKind := -1;
  Case Kind Of
    K_PASS : Inc(DbgN[0]);
    K_LOB : Inc(DbgN[1]);
    K_SHOT : Inc(DbgN[2]);
    K_CLEAR : Inc(DbgN[3]);
    K_HEAD : Inc(DbgN[9]);
  End;
  Dir[P] := DirOf(Dx, Dy);
  If Kind = K_SHOT Then
  Begin
    Inc(Shots[T]);
    LastShotT := Tick;
    { tir cadre : vise entre les poteaux, sous la barre }
    Cx_ := Tx;
    If (Abs(Cx_ - CXf) < GoalHW) And (Bvz < 520) Then Inc(OnTarget[T]);
    PlaySnd(SN_SHOT);
  End
  Else If Kind = K_HEAD Then PlaySnd(SN_HEAD)
  Else PlaySnd(SN_KICK);
  PanelDirty := 1;
End;

{ meilleur coequipier pour une passe ; Aim : direction voulue (-1 : libre) ; Far : passe longue }
Function BestMate(P, Aim, Far : LongInt; Var Lob : LongInt) : LongInt;
Var T, Q, O, K, Dq, Prog, Opn, Sc, Best, BestQ, Mx, My, Dm, Ux, Uy, Al : LongInt;
Begin
  T := TeamOf(P);
  Best := -100000; BestQ := -1; Lob := 0;
  For Q := T * 11 To T * 11 + 10 Do
  Begin
    If (Q = P) Or Not Active(Q) Or (Act[Q] = A_FALL) Then Continue;
    Dq := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
    If (Dq < 5 * MF) Or (Dq > 42 * MF) Then Continue;
    If (Role[Q] = 0) And (Aim < 0) Then Continue;
    Prog := FyOf(T, Py[Q]) - FyOf(T, Py[P]);
    { liberte : distance des adversaires a la ligne de passe et au receveur }
    Opn := 100000;
    For O := (1 - T) * 11 To (1 - T) * 11 + 10 Do
      If Active(O) Then
        For K := 1 To 4 Do
        Begin
          Mx := Px[P] + (Px[Q] - Px[P]) * K Div 4; My := Py[P] + (Py[Q] - Py[P]) * K Div 4;
          Dm := Dist(Px[O] - Mx, Py[O] - My);
          If Dm < Opn Then Opn := Dm;
        End;
    If (Opn < 1500) And (Aim < 0) Then Continue;
    Sc := Prog * 2 + MinL(Opn Div 12, 500) - Dq Div 300;
    If Role[Q] = 3 Then Sc := Sc + 40;
    If OffFlag[Q] <> 0 Then Sc := Sc - 400;
    If Far <> 0 Then Sc := Sc + Dq Div 300;
    If Aim >= 0 Then
    Begin
      Ux := (Px[Q] - Px[P]) Div (Dq Div 1000 + 1); Uy := (Py[Q] - Py[P]) Div (Dq Div 1000 + 1);
      Al := (Ux * DXv[Aim] + Uy * DYv[Aim]) Div 1000;
      If Al < 500 Then Continue;
      Sc := Sc Div 4 + Al;
    End;
    { le hors-jeu potentiel des attaquants }
    If (OffsideOn <> 0) And (FyOf(T, Py[Q]) > 500) And (FyOf(T, Py[Q]) > OffLine[T] + 5) And
       (FyOf(T, Py[Q]) > FyOf(T, By)) Then Sc := Sc - 500;
    If Sc > Best Then
    Begin
      Best := Sc; BestQ := Q;
      If ((Opn < 2 * MF) And (Dq > 16 * MF)) Or (Dq > 32 * MF) Then Lob := 1 Else Lob := 0;
    End;
  End;
  If (Aim < 0) And (Best < -120) Then BestQ := -1;
  BestMate := BestQ;
End;

{ passe vers Q en anticipant sa course }
Procedure PassTo(P, Q, Lob : LongInt);
Var Dq, Lead, Tx, Ty : LongInt;
Begin
  Dq := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
  Lead := Dq Div 1900;
  If Lob <> 0 Then Lead := 26 + Dq Div 4096;
  Tx := Px[Q] + Vx[Q] * Lead; Ty := Py[Q] + Vy[Q] * Lead;
  { la passe en profondeur devant un attaquant }
  If Role[Q] = 3 Then Ty := Ty + (OppGoalY(TeamOf(P)) - Ty) Div 12;
  If Lob <> 0 Then Kick(P, Tx, Ty, K_LOB, 0) Else Kick(P, Tx, Ty, K_PASS, 0);
  PassTarget := Q;
End;

{ tir vers le but adverse ; Side_ : -1 gauche, 1 droite (ecran), 0 coin le plus loin du gardien }
Procedure Shoot(P, Power, Side_ : LongInt);
Var T, Tx, Ty : LongInt;
Begin
  T := TeamOf(P);
  If Side_ < 0 Then Tx := CXf - GoalHW * 7 Div 10
  Else If Side_ > 0 Then Tx := CXf + GoalHW * 7 Div 10
  Else
  Begin
    { coin le plus eloigne du gardien }
    If Px[(1 - T) * 11] > CXf Then Tx := CXf - GoalHW * 6 Div 10 Else Tx := CXf + GoalHW * 6 Div 10;
    Tx := Tx + Rnd(GoalHW Div 3) - GoalHW Div 6;
  End;
  Ty := OppGoalY(T);
  Kick(P, Tx, Ty, K_SHOT, Power);
End;

{ ==================================================================== }
{ Arbitre : arrets de jeu                                               }
{ ==================================================================== }

Procedure Stop(Kind, T, X, Y, Ticks : LongInt; B1, B2 : String; C : LongInt);
Begin
  State := S_STOP; StopT := Ticks;
  RType := Kind; RTeam := T; RX := X; RY := Y;
  Banner := B1; Banner2 := B2; BannerC := C; BannerT := Ticks;
  Msg := B1;
  If B2 <> '' Then Msg := B1 + ' : ' + B2;
  Own := -1;
  PanelDirty := 1;
End;

Function PlayerTag(P : LongInt) : String;
Var S : String;
Begin
  S := 'N' + Chr(248) + ' ' + IStr(Num[P]) + ' (' + TName[TeamId[TeamOf(P)]] + ')';
  PlayerTag := S;
End;

Function PerLimit : LongInt;
Begin
  If Period >= 3 Then PerLimit := MaxL(PerLen Div 3, 25) Else PerLimit := MaxL(PerLen, 25);
End;

Function MinuteNow : LongInt;
Begin
  Case Period Of
    1 : MinuteNow := PerTick * 45 Div PerLimit + 1;
    2 : MinuteNow := 46 + PerTick * 45 Div PerLimit;
    3 : MinuteNow := 91 + PerTick * 15 Div PerLimit;
  Else
    MinuteNow := 106 + PerTick * 15 Div PerLimit;
  End;
End;

Procedure GoalScored(T : LongInt);
Var S, S2 : String; Sc : LongInt;
Begin
  If Period = 5 Then Exit;
  Inc(Score[T]);
  { buteur : le dernier joueur de l'equipe qui a frappe le ballon (un arret ou une deviation de
    l'adversaire ne change rien) ; contre son camp si c'est un adversaire qui l'a frappe }
  Sc := -1;
  If (KickTeam = T) And (KickP >= 0) Then Sc := KickP
  Else If (LastP >= 0) And (TeamOf(LastP) = T) Then Sc := LastP;
  If NGoals < 32 Then
  Begin
    GoalMin[NGoals] := MinuteNow; GoalTeam[NGoals] := T;
    If Sc >= 0 Then GoalNum[NGoals] := Num[Sc] Else GoalNum[NGoals] := 0;
    Inc(NGoals);
  End;
  If Sc >= 0 Then
  Begin
    S2 := PlayerTag(Sc);
    Act[Sc] := A_JOY; ActT[Sc] := 80; Celebrate := Sc;
  End
  Else
  Begin
    S2 := 'contre son camp';
    Celebrate := -1;
  End;
  S := TAbbr[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' + TAbbr[TeamId[1]];
  Stop(R_KICKOFF, 1 - T, CXf, CYf, 110, 'BUT !', S2, C_YELLOW);
  Msg := 'But pour ' + TName[TeamId[T]] + ' (' + IStr(MinuteNow) + Chr(39) + ', ' + S2 + ') : ' + S;
  PlaySnd(SN_GOAL);
  { manette : but marque (longue et forte), but encaisse (plus courte) }
  If HumanTeam(T) Then PadRumble(255, 220, 20, 1)
  Else If HumanTeam(1 - T) Then PadRumble(220, 90, 12, 1);
End;

Procedure Foul(Q, V : LongInt);
Var T, VT, Card, Kind : LongInt; S2 : String;
Begin
  T := TeamOf(Q); VT := TeamOf(V);
  Inc(Fouls[T]);
  { manette : faute subie (secousse) ou commise par votre joueur }
  If HumanTeam(VT) Then PadRumble(200, 120, 7, 0)
  Else If HumanTeam(T) And (Q = Ctl) Then PadRumble(120, 70, 4, 0);
  Act[V] := A_FALL; ActT[V] := 30;
  Card := 0;
  If Rnd(100) < 22 Then Card := 1;
  If (Card = 1) And (Yel[Q] >= 1) Then Card := 2;
  If (Card = 0) And (Rnd(100) < 2) Then Card := 2;
  S2 := 'faute de ' + PlayerTag(Q);
  If Card = 1 Then
  Begin
    Inc(Yel[Q]); Inc(Yellows[T]);
    S2 := 'carton jaune : ' + PlayerTag(Q);
  End
  Else If Card = 2 Then
  Begin
    Inc(Reds[T]);
    If Yel[Q] >= 1 Then S2 := 'deuxi' + Chr(138) + 'me jaune, carton rouge : ' + PlayerTag(Q)
    Else S2 := 'carton rouge : ' + PlayerTag(Q);
    Inc(Yel[Q]);
    Sent[Q] := 1;
    Px[Q] := X0 - 4 * MF; Py[Q] := CYf; Vx[Q] := 0; Vy[Q] := 0;
    If Own = Q Then Own := -1;
  End;
  If InBox(T, Px[V], Py[V]) Then
  Begin
    Inc(TPen);
    Stop(R_PENALTY, VT, CXf, OwnGoalY(T) + Side[T] * (-PenD), 70, 'PENALTY !', S2, C_RED);
  End
  Else
  Begin
    Inc(TFree);
    Kind := R_FREE;
    Stop(Kind, VT, Px[V], Py[V], 55, 'COUP FRANC', S2, C_YELLOW);
  End;
  If Card > 0 Then BannerC := C_YELLOW;
  If Card = 2 Then BannerC := C_RED;
  PlaySnd(SN_WHISTLE);
End;

Procedure CallOffside(Q : LongInt);
Var T : LongInt;
Begin
  T := TeamOf(Q);
  Inc(Offsides[T]); Inc(TOffside);
  Stop(R_INDIRECT, 1 - T, Px[Q], Py[Q], 50, 'HORS-JEU', PlayerTag(Q), C_YELLOW);
  PlaySnd(SN_WHISTLE);
End;

{ le joueur P touche le ballon (controle, tete, tacle) }
Function Touch(P : LongInt) : Boolean;
Var T, Q : LongInt;
Begin
  Touch := True;
  T := TeamOf(P);
  If (OffFlag[P] <> 0) And (T = KickTeam) And (OffsideOn <> 0) And (Period <> 5) Then
  Begin
    CallOffside(P);
    Touch := False;
    Exit;
  End;
  For Q := 0 To NP - 1 Do OffFlag[Q] := 0;
  LastT := T; LastP := P; LooseT := 0;
End;

{ ==================================================================== }
{ Ballon : mouvement, controle, sorties                                 }
{ ==================================================================== }

Procedure BallInNet(Top : Boolean);
Begin
  Bvx := Bvx Div 4; Bvy := 0; Bvz := 0;
  If Top Then By := Y0 - NetD + 600 Else By := Y1 + NetD - 600;
  If Bz > BarH - 300 Then Bz := BarH - 300;
End;

Procedure OutOfPlay;
Var T, Top, Att, Def, Cx_ : LongInt;
Begin
  { touche }
  If (Bx < X0 - 300) Or (Bx > X1 + 300) Then
  Begin
    If Bx < X0 Then Cx_ := X0 Else Cx_ := X1;
    Inc(TThrow);
    T := 1 - LastT;
    Stop(R_THROW, T, Cx_, Clamp(By, Y0 + MF, Y1 - MF), 40, 'TOUCHE', TName[TeamId[T]], C_WHITE);
    PlaySnd(SN_WHISTLE);
    Exit;
  End;
  If (By >= Y0 - 300) And (By <= Y1 + 300) Then Exit;
  If By < Y0 Then Top := 1 Else Top := 0;
  { equipe qui attaque ce but }
  If ((Top = 1) And (Side[0] > 0)) Or ((Top = 0) And (Side[0] < 0)) Then Att := 0 Else Att := 1;
  Def := 1 - Att;
  { poteaux et barre }
  If (Abs(Abs(Bx - CXf) - GoalHW) < PostR) And (Bz < BarH + 200) Then
  Begin
    Bvy := -Bvy * 55 Div 100; Bvx := Bvx + Rnd(400) - 200;
    If Top = 1 Then By := Y0 + 320 Else By := Y1 - 320;
    Inc(TPost);
    PlaySnd(SN_POST);
    Msg := 'Sur le poteau !';
    Exit;
  End;
  If (Abs(Bx - CXf) < GoalHW) And (Bz >= BarH - 150) And (Bz <= BarH + 300) Then
  Begin
    Bvy := -Bvy * 45 Div 100; Bvz := -Abs(Bvz) Div 2;
    If Top = 1 Then By := Y0 + 320 Else By := Y1 - 320;
    Inc(TPost);
    PlaySnd(SN_POST);
    Msg := 'Sur la barre transversale !';
    Exit;
  End;
  If (Abs(Bx - CXf) < GoalHW) And (Bz < BarH) Then
  Begin
    BallInNet(Top = 1);
    If Period = 5 Then
    Begin
      SOKicked := 2;
      Exit;
    End;
    GoalScored(Att);
    Exit;
  End;
  If Period = 5 Then
  Begin
    SOKicked := 3;
    Exit;
  End;
  If (LastShotT > 0) And (Tick - LastShotT < 60) Then PlaySnd(SN_OOH);
  If LastT = Def Then
  Begin
    Inc(Corners[Att]); Inc(TCorner);
    If Bx < CXf Then Cx_ := X0 + 200 Else Cx_ := X1 - 200;
    If Top = 1 Then Stop(R_CORNER, Att, Cx_, Y0 + 200, 45, 'CORNER', TName[TeamId[Att]], C_WHITE)
    Else Stop(R_CORNER, Att, Cx_, Y1 - 200, 45, 'CORNER', TName[TeamId[Att]], C_WHITE);
  End
  Else
  Begin
    Inc(TGoalKick);
    Stop(R_GOALKICK, Def, CXf, OwnGoalY(Def), 45, 'SORTIE DE BUT', TName[TeamId[Def]], C_WHITE);
  End;
  PlaySnd(SN_WHISTLE);
End;

Procedure BallStep;
Begin
  If Own >= 0 Then
  Begin
    If (Role[Own] = 0) And (GKHold[TeamOf(Own)] > 0) Then
    Begin
      Bx := Px[Own] + DXv[Dir[Own]] * 300 Div 1000; By := Py[Own] + DYv[Dir[Own]] * 300 Div 1000; Bz := 1800;
    End
    Else
    Begin
      Bx := Px[Own] + DXv[Dir[Own]] * 1100 Div 1000; By := Py[Own] + DYv[Dir[Own]] * 1100 Div 1000; Bz := 0;
    End;
    Bvx := Vx[Own]; Bvy := Vy[Own]; Bvz := 0;
    Exit;
  End;
  Bx := Bx + Bvx; By := By + Bvy; Bz := Bz + Bvz;
  If Bz > 0 Then
  Begin
    Bvz := Bvz - 32;
    Bvx := Bvx * 254 Div 256; Bvy := Bvy * 254 Div 256;
  End;
  If Bz <= 0 Then
  Begin
    Bz := 0;
    If Bvz < -120 Then
    Begin
      Bvz := -Bvz * 45 Div 100;
      Bvx := Bvx * 85 Div 100; Bvy := Bvy * 85 Div 100;
    End
    Else
    Begin
      Bvz := 0;
      Bvx := Bvx * 249 Div 256; Bvy := Bvy * 249 Div 256;
      If (Abs(Bvx) < 12) And (Abs(Bvy) < 12) Then
      Begin
        Bvx := 0; Bvy := 0;
      End;
    End;
  End;
  If NoCatchT > 0 Then Dec(NoCatchT);
  Inc(LooseT);
End;

{ arret du gardien G sur le tir : vrai s'il l'arrete }
Function SaveShot(G : LongInt) : Boolean;
Var T, Pr, Sp : LongInt;
Begin
  T := TeamOf(G);
  Sp := Dist(Bvx, Bvy);
  Pr := 62 + (RateOf(T) - 82) * 2 - (Sp - 2000) Div 40;
  If Act[G] = A_DIVE Then Pr := Pr + 10;
  { penalty : le gardien doit deviner le cote ; plonger du bon cote ne suffit pas toujours }
  If PenKick <> 0 Then Pr := Pr - 40;
  If Not HumanTeam(T) Then
    Case Level Of
      0 : Pr := Pr - 10;
      2 : Pr := Pr + 6;
    End;
  Pr := Clamp(Pr, 12, 92);
  SaveShot := Rnd(100) < Pr;
End;

{ qui touche le ballon libre ? }
Procedure Captures;
Var P, T, D, Best, BestD, Reach, Sp, Hz : LongInt; Gk : Boolean;
Begin
  If Own >= 0 Then Exit;
  Best := -1; BestD := 100000;
  Sp := Dist(Bvx, Bvy);
  For P := 0 To NP - 1 Do
  Begin
    If Not Active(P) Or (Act[P] = A_FALL) Then Continue;
    If (P = NoCatchP) And (NoCatchT > 0) Then Continue;
    If (Skip[P] <> 0) And (Sp > 900) Then Continue;
    T := TeamOf(P);
    Gk := (Role[P] = 0) And InBox(T, Bx, By);
    D := Dist(Bx - Px[P], By - Py[P]);
    If Gk Then
    Begin
      Reach := 2300;
      If Act[P] = A_DIVE Then Reach := 4000;
      If (Bz > 5400) Then Continue;
    End
    Else
    Begin
      Reach := 1600;
      If Bz > 4600 Then Continue;
    End;
    If (D < Reach) And (D < BestD) Then
    Begin
      Best := P; BestD := D;
    End;
  End;
  If Best < 0 Then Exit;
  P := Best; T := TeamOf(P);
  Gk := (Role[P] = 0) And InBox(T, Bx, By);
  { interception d'une passe rapide : une seule chance par adversaire }
  If (Not Gk) And (Sp > 900) And (T <> KickTeam) And (KickKind <> K_SHOT) Then
  Begin
    Hz := 45 + (RateOf(T) - RateOf(1 - T)) Div 2 - (Sp - 900) Div 40 + DefBonus(T);
    If Not HumanTeam(T) Then Hz := Hz + (Level - 1) * 8;
    If Rnd(100) >= Clamp(Hz, 10, 80) Then
    Begin
      Skip[P] := 1;
      Exit;
    End;
  End;
  { tir sur le gardien }
  If Gk And (Sp > 1300) And (KickKind = K_SHOT) And (LastT <> T) Then
  Begin
    If Not SaveShot(P) Then
    Begin
      NoCatchP := P; NoCatchT := 14;
      Exit;
    End;
    If (Sp < 2100) And (Rnd(100) < 60) Then
    Begin
      Own := P; GKHold[T] := 40 + Rnd(30);
      LastT := T; LastP := P; LooseT := 0;
      For Hz := 0 To NP - 1 Do OffFlag[Hz] := 0;
      Msg := 'Arr' + Chr(136) + 't du gardien ' + PlayerTag(P);
      Inc(DbgN[8]);
      PlaySnd(SN_CATCH);
      If Period = 5 Then SOKicked := 3;
    End
    Else
    Begin
      { parade : repousse sur le cote, souvent en corner }
      If Rnd(100) < 50 Then
      Begin
        If Bx > Px[P] Then Bvx := 900 + Rnd(500) Else Bvx := -900 - Rnd(500);
        Bvy := Bvy Div 3; Bvz := 200;
      End
      Else
      Begin
        Bvx := -Bvx Div 3 + Rnd(1400) - 700; Bvy := -Bvy * 3 Div 10; Bvz := 120;
      End;
      LastT := T; LastP := P; NoCatchP := P; NoCatchT := 10; KickKind := K_CLEAR;
      Msg := 'Parade du gardien ' + PlayerTag(P);
      PlaySnd(SN_CATCH);
      If Period = 5 Then SOKicked := 3;
    End;
    PanelDirty := 1;
    Exit;
  End;
  { tete }
  If (Not Gk) And (Bz > 2600) Then
  Begin
    If Not Touch(P) Then Exit;
    If FyOf(T, Py[P]) > 830 Then Kick(P, CXf + Rnd(GoalHW) - GoalHW Div 2, OppGoalY(T), K_HEAD, 0)
    Else Kick(P, Px[P] + Rnd(8 * MF) - 4 * MF, WY(T, MinL(FyOf(T, Py[P]) + 200, 980)), K_HEAD, 0);
    Exit;
  End;
  { ballon trop rapide : il peut rebondir sur le joueur }
  If (Not Gk) And (Sp > 2000) And (Rnd(100) < 45) Then
  Begin
    If Not Touch(P) Then Exit;
    Bvx := -Bvx Div 4 + Rnd(500) - 250; Bvy := -Bvy Div 4 + Rnd(500) - 250;
    NoCatchP := P; NoCatchT := 6;
    Exit;
  End;
  If (KickKind <> K_SHOT) And (T <> KickTeam) And (LooseT < 40) Then Inc(DbgN[6]);
  If (P = PassTarget) And (LooseT < 60) Then Inc(DbgN[7]);
  If Not Touch(P) Then Exit;
  Own := P;
  If Gk And (LastT <> T) Then GKHold[T] := 35 + Rnd(30)
  Else If Gk Then GKHold[T] := 0;
  Dir[P] := DirOf(Bx - Px[P], By - Py[P]);
  DecT[P] := 3 + Rnd(4);
  If Period = 5 Then SOKicked := 3;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Tacles                                                                }
{ ==================================================================== }

Procedure Tackle(P : LongInt);
Begin
  If (Act[P] <> A_NONE) Or (Role[P] = 0) Then Exit;
  Act[P] := A_SLIDE; ActT[P] := 11; SlideDone[P] := 0;
  If (Own >= 0) And (TeamOf(Own) <> TeamOf(P)) And Not IsHuman(P) Then Dir[P] := DirOf(Bx - Px[P], By - Py[P]);
  Vx[P] := DXv[Dir[P]] * Spd[P] * 16 Div 10000; Vy[P] := DYv[Dir[P]] * Spd[P] * 16 Div 10000;
End;

{ resultat du tacle glisse de P quand il arrive au ballon }
Procedure SlideHit(P : LongInt);
Var T, Q, Pr, Ang : LongInt; Behind : Boolean;
Begin
  If SlideDone[P] <> 0 Then Exit;
  T := TeamOf(P);
  If Dist(Bx - Px[P], By - Py[P]) > 1900 Then
  Begin
    { contact avec le porteur sans toucher le ballon }
    If (Own >= 0) And (TeamOf(Own) <> T) Then
      If Dist(Px[Own] - Px[P], Py[Own] - Py[P]) < 1200 Then
      Begin
        SlideDone[P] := 1;
        If Rnd(100) < 55 Then Foul(P, Own);
      End;
    Exit;
  End;
  SlideDone[P] := 1;
  If (Own >= 0) And (TeamOf(Own) <> T) Then
  Begin
    Q := Own;
    Ang := (DXv[Dir[P]] * DXv[Dir[Q]] + DYv[Dir[P]] * DYv[Dir[Q]]) Div 1000;
    Behind := Ang > 600;
    Pr := 52 + (RateOf(T) - RateOf(1 - T));
    If Behind Then Pr := Pr - 25;
    If Not HumanTeam(T) Then Pr := Pr + (Level - 1) * 8;
    If Rnd(100) < Pr Then
    Begin
      Own := -1;
      If Not Touch(P) Then Exit;
      Bvx := DXv[Dir[P]] * 700 Div 1000 + Rnd(400) - 200; Bvy := DYv[Dir[P]] * 700 Div 1000 + Rnd(400) - 200;
      NoCatchP := P; NoCatchT := 5;
      Msg := 'Tacle r' + Chr(130) + 'ussi : ' + PlayerTag(P);
      Inc(DbgN[5]);
      { manette : tacle reussi par votre joueur (breve), ou ballon perdu sur un tacle (secousse) }
      If HumanTeam(T) And (P = Ctl) Then PadRumble(90, 160, 4, 0)
      Else If HumanTeam(TeamOf(Q)) Then PadRumble(180, 110, 6, 0);
    End
    Else If Behind Or (Rnd(100) < 30) Then Foul(P, Q);
  End
  Else If Own < 0 Then
  Begin
    If Not Touch(P) Then Exit;
    Bvx := DXv[Dir[P]] * 600 Div 1000; Bvy := DYv[Dir[P]] * 600 Div 1000;
    NoCatchP := P; NoCatchT := 5;
  End;
End;

{ ==================================================================== }
{ Intelligence des joueurs                                              }
{ ==================================================================== }

{ ou aller chercher le ballon : point de chute d'un ballon aerien, ou point de rencontre au sol }
Procedure BallAim(P : LongInt; Var Ex, Ey : LongInt);
Var D, K, Tl : LongInt;
Begin
  If (Bz > 600) Or (Bvz > 0) Then
  Begin
    Tl := (Bvz + ISqrt(Bvz * Bvz + 64 * MaxL(Bz, 0))) Div 32;
    Ex := Bx + Bvx * Tl; Ey := By + Bvy * Tl;
    Exit;
  End;
  D := Dist(Bx - Px[P], By - Py[P]);
  K := MinL(D Div (Spd[P] + 1), 30);
  { le ballon ralentit : il parcourt environ v * k * (1 - k / 80) }
  Ex := Bx + Bvx * K * (80 - K) Div 80; Ey := By + Bvy * K * (80 - K) Div 80;
End;

Procedure ComputeChasers;
Var T, P, D, B1, B2, D1, D2, K, Ex, Ey : LongInt;
Begin
  For T := 0 To 1 Do
  Begin
    Chaser[T] := -1; Cover[T] := -1;
    If (Own >= 0) And (TeamOf(Own) = T) Then Continue;
    B1 := -1; B2 := -1; D1 := 1000000; D2 := 1000000;
    For P := T * 11 + 1 To T * 11 + 10 Do
    Begin
      If Not Active(P) Or (Act[P] = A_FALL) Then Continue;
      BallAim(P, Ex, Ey);
      D := Dist(Ex - Px[P], Ey - Py[P]);
      If (P = PassTarget) And (Own < 0) Then D := D Div 3;
      If D < D1 Then
      Begin
        B2 := B1; D2 := D1; B1 := P; D1 := D;
      End
      Else If D < D2 Then
      Begin
        B2 := P; D2 := D;
      End;
    End;
    If HumanTeam(T) And (CtlOf(T) >= 0) Then
    Begin
      If B1 = CtlOf(T) Then Cover[T] := B2 Else Cover[T] := B1;
    End
    Else
    Begin
      Chaser[T] := B1; Cover[T] := B2;
    End;
  End;
End;

Procedure SetTarget(P, X, Y, S : LongInt);
Begin
  TgX[P] := X; TgY[P] := Y; TgS[P] := S;
End;

{ le porteur controle par l'ordinateur }
Procedure OwnerAI(P : LongInt);
Var T, Gx, Gy, Dg, Pr, O, D, Q, Lob, Fy, Ax, Ay, Delay, Prog, Front : LongInt;
Begin
  T := TeamOf(P);
  Gx := CXf; Gy := OppGoalY(T);
  Dec(DecT[P]);
  If DecT[P] > 0 Then Exit;
  Case Level Of
    0 : Delay := 9;
    1 : Delay := 7;
  Else
    Delay := 5;
  End;
  If HumanTeam(T) Then Delay := 6;
  DecT[P] := Delay + Rnd(5);
  Dg := Dist(Gx - Px[P], Gy - Py[P]);
  Fy := FyOf(T, Py[P]);
  { adversaire le plus proche, et le plus proche devant }
  Pr := 100000; O := -1; Front := 100000;
  For Q := (1 - T) * 11 To (1 - T) * 11 + 10 Do
    If Active(Q) And (Act[Q] <> A_FALL) Then
    Begin
      D := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
      If D < Pr Then
      Begin
        Pr := D; O := Q;
      End;
      If (FyOf(T, Py[Q]) > Fy) And (D < Front) Then Front := D;
    End;
  { tir }
  If ((Dg < 18 * MF) And (Rnd(100) < 85)) Or
     ((Dg < 28 * MF) And (Abs(Px[P] - CXf) < 16 * MF) And ((Front > 2 * MF) Or (Rnd(100) < 40)) And
      (Rnd(100) < 35)) Then
  Begin
    Shoot(P, 55 + Rnd(40), 0);
    Exit;
  End;
  { centre depuis l'aile }
  If (Fy > 780) And (Abs(Px[P] - CXf) > 15 * MF) And ((Front < 6 * MF) Or (Rnd(100) < 35)) Then
  Begin
    Q := BestMate(P, -1, 0, Lob);
    If (Q >= 0) And (FyOf(T, Py[Q]) > 800) Then PassTo(P, Q, 1)
    Else Kick(P, CXf + Rnd(10 * MF) - 5 * MF, WY(T, 905), K_LOB, 0);
    Exit;
  End;
  Q := BestMate(P, -1, 0, Lob);
  Prog := -1000;
  If Q >= 0 Then Prog := FyOf(T, Py[Q]) - Fy;
  { serre de pres : passe, ou degagement devant son but }
  If (Pr < 2 * MF) Or (Front < 3 * MF) Then
  Begin
    If (Q >= 0) And (Rnd(100) < 65) Then
    Begin
      PassTo(P, Q, Lob);
      Exit;
    End;
    If (Fy < 250) And (Pr < 3 * MF) Then
    Begin
      Kick(P, Px[P] + Rnd(20 * MF) - 10 * MF, WY(T, 620), K_CLEAR, 0);
      Exit;
    End;
  End
  Else If Q >= 0 Then
  Begin
    { passe qui fait avancer le jeu, ou conservation chez les defenseurs }
    If (Prog > 150) And (Rnd(100) < 30) Then
    Begin
      PassTo(P, Q, Lob);
      Exit;
    End;
    If (Role[P] = 1) And (Rnd(100) < 25) Then
    Begin
      PassTo(P, Q, Lob);
      Exit;
    End;
  End;
  { dribble vers le but en evitant l'adversaire le plus proche devant }
  Ax := Gx; Ay := Gy;
  If (O >= 0) And (Pr < 8 * MF) And (FyOf(T, Py[O]) > Fy) Then
  Begin
    If Px[O] > Px[P] Then Ax := Px[P] - 8 * MF Else Ax := Px[P] + 8 * MF;
    Ay := WY(T, Fy + 70);
  End
  Else
  Begin
    { vers l'axe en approchant du but }
    Ax := Px[P] + (CXf - Px[P]) * MaxL(Fy - 500, 0) Div 1200;
    Ay := WY(T, MinL(Fy + 150, 1000));
  End;
  Ax := Clamp(Ax, X0 + 2 * MF, X1 - 2 * MF);
  SetTarget(P, Ax, Ay, 95);
End;

{ gardien }
Procedure KeeperAI(P : LongInt);
Var T, Gy, S, Tt, Xc, Tx, Ty, D, Q, Lob, Dg : LongInt;
Begin
  T := TeamOf(P); Gy := OwnGoalY(T); S := Side[T];
  If Own = P Then
  Begin
    If GKHold[T] > 0 Then
    Begin
      SetTarget(P, Px[P], Py[P], 0);
      Dec(GKHold[T]);
      If (GKHold[T] = 0) Or ((HumanTeam(T)) And (GKHold[T] < 25) And (SpaceDown = 2)) Then
      Begin
        GKHold[T] := 0;
        Q := BestMate(P, -1, 0, Lob);
        If (Q >= 0) And (Rnd(100) < 55) Then Kick(P, Px[Q], Py[Q], K_THROW, 0)
        Else Kick(P, CXf + Rnd(30 * MF) - 15 * MF, WY(T, 560 + Rnd(150)), K_CLEAR, 0);
      End;
      Exit;
    End;
    { au pied : relance rapide }
    Q := BestMate(P, -1, 0, Lob);
    If Q >= 0 Then PassTo(P, Q, Lob)
    Else Kick(P, CXf + Rnd(30 * MF) - 15 * MF, WY(T, 600), K_CLEAR, 0);
    Exit;
  End;
  { tir vers le but : interception, plongeon }
  If (State = S_PLAY) And (Own < 0) And (Bvy * S > 300) And (Dist(Bvx, Bvy) > 1000) Then
  Begin
    Tt := (Gy - By) Div Bvy;
    If (Tt >= 0) And (Tt < 35) Then
    Begin
      Xc := Bx + Bvx * Tt;
      If Abs(Xc - CXf) < GoalHW + 2 * MF Then
      Begin
        Tx := Clamp(Xc, CXf - GoalHW, CXf + GoalHW); Ty := Gy - S * 1200;
        SetTarget(P, Tx, Ty, 150);
        D := Dist(Bx - Px[P], By - Py[P]);
        If (Act[P] = A_NONE) And (Tt < 9) And (Abs(Xc - Px[P]) > 1500) And (D < 12 * MF) Then
        Begin
          Act[P] := A_DIVE; ActT[P] := 16;
          If Xc > Px[P] Then Dir[P] := 2 Else Dir[P] := 6;
          Vx[P] := DXv[Dir[P]] * Spd[P] * 22 Div 10000; Vy[P] := 0;
        End;
        Exit;
      End;
    End;
  End;
  { ballon libre dans la surface : sortir le chercher }
  If (State = S_PLAY) And (Own < 0) And InBox(T, Bx, By) And (Dist(Bvx, Bvy) < 900) Then
  Begin
    Dg := Dist(Bx - Px[P], By - Py[P]);
    If Dg < 14 * MF Then
    Begin
      SetTarget(P, Bx, By, 115);
      Exit;
    End;
  End;
  { placement sur la bissectrice, devant la ligne }
  D := Dist(Bx - CXf, By - Gy);
  If D < 1 Then D := 1;
  Tt := MinL(D * 14 Div 100, 3 * MF);
  Tx := CXf + (Bx - CXf) * Tt Div D; Ty := Gy + (By - Gy) * Tt Div D;
  If Abs(Ty - Gy) < 900 Then Ty := Gy - S * 900;
  Tx := Clamp(Tx, CXf - GoalHW - MF, CXf + GoalHW + MF);
  SetTarget(P, Tx, Ty, 100);
End;

Procedure TeamAI(T : LongInt);
Var P, Tx, Ty, D, Tk, S : LongInt; Poss : Boolean;
Begin
  Poss := (Own >= 0) And (TeamOf(Own) = T);
  Case Level Of
    0 : Tk := 4;
    1 : Tk := 7;
  Else
    Tk := 11;
  End;
  For P := T * 11 To T * 11 + 10 Do
  Begin
    If Not Active(P) Then Continue;
    If IsHuman(P) Then Continue;
    If Role[P] = 0 Then
    Begin
      KeeperAI(P);
      Continue;
    End;
    If Own = P Then
    Begin
      OwnerAI(P);
      Continue;
    End;
    If P = Chaser[T] Then
    Begin
      D := Dist(Bx - Px[P], By - Py[P]);
      BallAim(P, Tx, Ty);
      SetTarget(P, Tx, Ty, 100);
      { tacle sur le porteur adverse }
      If (Own >= 0) And (TeamOf(Own) <> T) And (D < 2600) And (Act[P] = A_NONE) Then
        If (Rnd(100) < Tk) And ((Not InBox(T, Bx, By)) Or (Rnd(4) = 0)) Then Tackle(P);
      Continue;
    End;
    If P = Cover[T] Then
    Begin
      Tx := Bx + (CXf - Bx) * 25 Div 100; Ty := By + (OwnGoalY(T) - By) * 25 Div 100;
      SetTarget(P, Tx, Ty, 90);
      Continue;
    End;
    FormTarget(P, Tx, Ty);
    D := Dist(Tx - Px[P], Ty - Py[P]);
    If D > 10 * MF Then SetTarget(P, Tx, Ty, 95) Else SetTarget(P, Tx, Ty, 70);
    { appel : l'attaquant le plus avance demande le ballon }
    If Poss And (Role[P] = 3) And (Rnd(100) < 2) Then SetTarget(P, Tx + Rnd(10 * MF) - 5 * MF, Ty, 100);
  End;
End;

{ ==================================================================== }
{ Deplacements                                                          }
{ ==================================================================== }

Procedure MovePlayers;
Var P, Q, Dx, Dy, D, Dvx, Dvy, Sp, Ac, Ux, Uy : LongInt;
Begin
  For P := 0 To NP - 1 Do
  Begin
    If Not Active(P) Then Continue;
    If ActT[P] > 0 Then
    Begin
      Dec(ActT[P]);
      If ActT[P] = 0 Then Act[P] := A_NONE;
    End;
    Case Act[P] Of
      A_FALL :
        Begin
          Vx[P] := 0; Vy[P] := 0;
          Continue;
        End;
      A_SLIDE, A_DIVE :
        Begin
          Px[P] := Px[P] + Vx[P]; Py[P] := Py[P] + Vy[P];
          Vx[P] := Vx[P] * 88 Div 100; Vy[P] := Vy[P] * 88 Div 100;
          If Act[P] = A_SLIDE Then SlideHit(P);
          Continue;
        End;
    End;
    Dx := TgX[P] - Px[P]; Dy := TgY[P] - Py[P];
    D := Dist(Dx, Dy);
    Sp := Spd[P] * TgS[P] Div 100;
    If Own = P Then Sp := Sp * 95 Div 100;
    If D < 3 * MF Then Sp := Sp * D Div (3 * MF);
    If D > 40 Then
    Begin
      Ux := Dx * 100 Div (D Div 10 + 1); Uy := Dy * 100 Div (D Div 10 + 1);
      Dvx := Ux * Sp Div 1000 - Vx[P]; Dvy := Uy * Sp Div 1000 - Vy[P];
    End
    Else
    Begin
      Dvx := -Vx[P]; Dvy := -Vy[P];
    End;
    Ac := Spd[P] Div 4 + 1;
    Vx[P] := Vx[P] + Clamp(Dvx, -Ac, Ac); Vy[P] := Vy[P] + Clamp(Dvy, -Ac, Ac);
    Px[P] := Px[P] + Vx[P]; Py[P] := Py[P] + Vy[P];
    Px[P] := Clamp(Px[P], X0 - 3 * MF, X1 + 3 * MF);
    Py[P] := Clamp(Py[P], Y0 - 3 * MF, Y1 + 3 * MF);
    If (Abs(Vx[P]) + Abs(Vy[P]) > 60) And Not (IsHuman(P) And (Own <> P)) Then
      Dir[P] := DirOf(Vx[P], Vy[P]);
    If (Own = P) And IsHuman(P) And (Abs(Vx[P]) + Abs(Vy[P]) > 60) Then Dir[P] := DirOf(Vx[P], Vy[P]);
    Phase[P] := Phase[P] + 1 + (Abs(Vx[P]) + Abs(Vy[P])) Div 300;
  End;
  { les joueurs ne se traversent pas }
  For P := 0 To NP - 2 Do
    If Active(P) Then
      For Q := P + 1 To NP - 1 Do
        If Active(Q) Then
        Begin
          Dx := Px[Q] - Px[P]; Dy := Py[Q] - Py[P];
          If (Abs(Dx) < 1100) And (Abs(Dy) < 1100) Then
          Begin
            If Dx = 0 Then Dx := 1;
            If Abs(Dx) >= Abs(Dy) Then
            Begin
              If Dx > 0 Then D := 60 Else D := -60;
              Px[P] := Px[P] - D; Px[Q] := Px[Q] + D;
            End
            Else
            Begin
              If Dy > 0 Then D := 60 Else D := -60;
              Py[P] := Py[P] - D; Py[Q] := Py[Q] + D;
            End;
          End;
        End;
End;

{ ==================================================================== }
{ Joueur humain                                                         }
{ ==================================================================== }

Procedure HumanSwitch(Force : Boolean);
Var P, D, Best, BestD, DC : LongInt;
Begin
  If AutoAll <> 0 Then
  Begin
    Ctl := -1;
    Exit;
  End;
  If (Own >= 0) And (TeamOf(Own) = Human) Then
  Begin
    If Role[Own] <> 0 Then Ctl := Own;
    Exit;
  End;
  Best := -1; BestD := 1000000;
  For P := Human * 11 + 1 To Human * 11 + 10 Do
  Begin
    If Not Active(P) Then Continue;
    If Force And (P = Ctl) Then Continue;
    D := Dist(Bx - Px[P], By - Py[P]);
    If D < BestD Then
    Begin
      Best := P; BestD := D;
    End;
  End;
  If Best < 0 Then Exit;
  If (Ctl < 0) Or Force Or Not Active(Ctl) Then
  Begin
    Ctl := Best;
    Exit;
  End;
  DC := Dist(Bx - Px[Ctl], By - Py[Ctl]);
  If (Best <> Ctl) And ((BestD + 5 * MF Div 2 < DC) Or (Act[Ctl] = A_FALL)) Then Ctl := Best;
End;

{ aucune fleche tenue : le stick ou la croix de la manette commande }
Function PadAnalog : Boolean;
Begin
  PadAnalog := (PadSp > 0) And (KeyT[0] = 0) And (KeyT[1] = 0) And (KeyT[2] = 0) And (KeyT[3] = 0);
End;

Function KeyDir : LongInt;
Var Kx, Ky : LongInt;
Begin
  Kx := 0; Ky := 0;
  If KeyT[0] > 0 Then Dec(Kx);
  If KeyT[1] > 0 Then Inc(Kx);
  If KeyT[2] > 0 Then Dec(Ky);
  If KeyT[3] > 0 Then Inc(Ky);
  If (Kx = 0) And (Ky = 0) Then
  Begin
    If PadSp > 0 Then KeyDir := DirOf(PadDX, PadDY) Else KeyDir := -1;
  End
  Else KeyDir := DirOf(Kx, Ky);
End;

{ cote vise (tir) ou du plongeon (penalty) : fleche gauche ou droite, ou
  stick/croix nettement incline de ce cote }
Function KeySide : LongInt;
Begin
  KeySide := 0;
  If KeyT[0] > 0 Then KeySide := -1;
  If KeyT[1] > 0 Then KeySide := 1;
  If PadAnalog Then
  Begin
    If PadDX < -380 Then KeySide := -1;
    If PadDX > 380 Then KeySide := 1;
  End;
End;

Procedure HumanPass(Lob : Boolean);
Var Q, L, Tx, Ty : LongInt;
Begin
  If Lob Then Q := BestMate(Ctl, Dir[Ctl], 1, L) Else Q := BestMate(Ctl, Dir[Ctl], 0, L);
  If Q >= 0 Then
  Begin
    If Lob Then L := 1;
    PassTo(Ctl, Q, L);
  End
  Else
  Begin
    If Lob Then
    Begin
      Tx := Px[Ctl] + DXv[Dir[Ctl]] * 25 * MF Div 1000; Ty := Py[Ctl] + DYv[Dir[Ctl]] * 25 * MF Div 1000;
      Kick(Ctl, Tx, Ty, K_LOB, 0);
    End
    Else
    Begin
      Tx := Px[Ctl] + DXv[Dir[Ctl]] * 12 * MF Div 1000; Ty := Py[Ctl] + DYv[Dir[Ctl]] * 12 * MF Div 1000;
      Kick(Ctl, Tx, Ty, K_PASS, 0);
    End;
  End;
End;

Procedure HumanStep;
Var D, Sp : LongInt;
Begin
  If (AutoAll <> 0) Or (Ctl < 0) Then Exit;
  HumanSwitch(False);
  If (Ctl < 0) Or Not Active(Ctl) Then Exit;
  If Act[Ctl] <> A_NONE Then Exit;
  D := KeyDir;
  If (D >= 0) And PadAnalog Then
  Begin
    { manette : direction libre, vitesse selon l'inclinaison du stick }
    Dir[Ctl] := D;
    SetTarget(Ctl, Px[Ctl] + PadDX * 8 * MF Div 1000, Py[Ctl] + PadDY * 8 * MF Div 1000, PadSp);
  End
  Else If D >= 0 Then
  Begin
    Dir[Ctl] := D;
    SetTarget(Ctl, Px[Ctl] + DXv[D] * 8 * MF Div 1000, Py[Ctl] + DYv[D] * 8 * MF Div 1000, 100);
  End
  Else SetTarget(Ctl, Px[Ctl], Py[Ctl], 0);
  If Own = Ctl Then
  Begin
    If SpaceDown = 2 Then
    Begin
      SpaceDown := 1;
      HumanPass(False);
    End
    Else If XDown = 2 Then
    Begin
      XDown := 1;
      HumanPass(True);
    End
    Else If Charging = 2 Then
    Begin
      Charging := 0;
      Sp := MinL(ShootPow * 4, 100);
      ShootPow := 0;
      Shoot(Ctl, Sp, KeySide);
    End;
  End
  Else
  Begin
    If SpaceDown = 2 Then
    Begin
      SpaceDown := 1;
      Tackle(Ctl);
    End;
    If XDown = 2 Then XDown := 1;
    If Charging = 2 Then Charging := 0;
  End;
End;

{ ==================================================================== }
{ Duels (le porteur perd le ballon au contact)                          }
{ ==================================================================== }

Var
  OwnT, LastOwn, Modal, CupRound, CupStatus, MyTeam, OppTeam, MyForm, MyStyle : LongInt;
  CupOpp : Array[0..2] Of LongInt;
  WallP, ChalCD : Array[0..NP - 1] Of LongInt;
  RefX, RefY, RefVx, RefVy, RefDir, RefPh : LongInt;
  EndPending, ShootRes, Winner, DemoT : LongInt;

Procedure Challenges;
Var Q, T, P, Pr : LongInt;
Begin
  For P := 0 To NP - 1 Do
    If ChalCD[P] > 0 Then Dec(ChalCD[P]);
  Q := Own;
  If (Q < 0) Or (GKHold[TeamOf(Q)] > 0) Then Exit;
  T := 1 - TeamOf(Q);
  For P := T * 11 To T * 11 + 10 Do
  Begin
    If Not Active(P) Or (Act[P] <> A_NONE) Or (ChalCD[P] > 0) Then Continue;
    If Dist(Bx - Px[P], By - Py[P]) > 1100 Then Continue;
    { un duel, puis le defenseur doit se replacer }
    ChalCD[P] := 30;
    Pr := 28 + (RateOf(T) - RateOf(1 - T)) Div 2 + DefBonus(T);
    If Not HumanTeam(T) Then Pr := Pr + (Level - 1) * 8;
    If HumanTeam(1 - T) And (Q = CtlOf(1 - T)) Then Pr := Pr - 6;
    If Role[P] = 0 Then Pr := Pr + 30;
    If Rnd(100) < Pr Then
    Begin
      { faute ; plus rare dans sa propre surface }
      If ((Not InBox(T, Bx, By)) And (Rnd(12) = 0)) Or (InBox(T, Bx, By) And (Rnd(40) = 0)) Then
      Begin
        Foul(P, Q);
        Exit;
      End;
      Own := -1;
      If Not Touch(P) Then Exit;
      Own := P; DecT[P] := 4 + Rnd(4);
      Inc(DbgN[4]);
      Dir[P] := DirOf(Bx - Px[P], By - Py[P]);
      NoCatchP := Q; NoCatchT := 12;
      ChalCD[Q] := 25;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Remises en jeu                                                        }
{ ==================================================================== }

Function KickoffTaker(T : LongInt) : LongInt;
Var P, R : LongInt;
Begin
  R := -1;
  For P := T * 11 + 10 DownTo T * 11 + 1 Do
    If Active(P) And (R < 0) Then R := P;
  For P := T * 11 + 1 To T * 11 + 10 Do
    If Active(P) And (Role[P] = 3) Then R := P;
  KickoffTaker := R;
End;

Function Partner(T, Tk : LongInt) : LongInt;
Var P, R : LongInt;
Begin
  R := -1;
  For P := T * 11 + 1 To T * 11 + 10 Do
    If Active(P) And (P <> Tk) And (Role[P] >= 2) Then R := P;
  Partner := R;
End;

{ position au coup d'envoi }
Procedure KickoffPos(P : LongInt; Var X, Y : LongInt);
Var T, Fy, Fx, Tk : LongInt;
Begin
  T := TeamOf(P);
  If Not Active(P) Then
  Begin
    X := Px[P]; Y := Py[P];
    Exit;
  End;
  If T = RTeam Then
  Begin
    Tk := KickoffTaker(T);
    If P = Tk Then
    Begin
      X := CXf - 300; Y := CYf + Side[T] * 1300;
      Exit;
    End;
    If P = Partner(T, Tk) Then
    Begin
      X := CXf + 5 * MF; Y := CYf + Side[T] * 900;
      Exit;
    End;
  End;
  Fx := HomeX[P]; Fy := HomeY[P] * 74 Div 100;
  If Role[P] = 0 Then Fy := 25;
  If Fy > 455 Then Fy := 455;
  If (T <> RTeam) And (Abs(Fx) < 300) And (Fy > 400) Then Fy := 400;
  X := WX(T, Fx); Y := WY(T, Fy);
End;

Function NearestOf(T, X, Y : LongInt; Gk : Boolean) : LongInt;
Var P, D, B, Bd, P0 : LongInt;
Begin
  B := -1; Bd := 100000000;
  If Gk Then P0 := T * 11 Else P0 := T * 11 + 1;
  For P := P0 To T * 11 + 10 Do
    If Active(P) Then
    Begin
      D := Dist(X - Px[P], Y - Py[P]);
      If D < Bd Then
      Begin
        Bd := D; B := P;
      End;
    End;
  NearestOf := B;
End;

{ tireur de la seance de tirs au but : attaquants, puis milieux, defenseurs, gardien }
Function ShootoutTaker(T, K : LongInt) : LongInt;
Var L : Array[0..10] Of LongInt; N, R, P : LongInt;
Begin
  N := 0;
  For R := 3 DownTo 0 Do
    For P := T * 11 + 10 DownTo T * 11 Do
      If Active(P) And (Role[P] = R) Then
      Begin
        L[N] := P;
        Inc(N);
      End;
  If N = 0 Then ShootoutTaker := T * 11 Else ShootoutTaker := L[K Mod N];
End;

Procedure SwapSides;
Begin
  Side[0] := -Side[0]; Side[1] := -Side[1];
End;

Procedure PlaceTaker(P, Ax, Ay : LongInt);
Var D : LongInt;
Begin
  D := Dist(Ax - Bx, Ay - By);
  If D < 1 Then D := 1;
  Px[P] := Bx - (Ax - Bx) * 1400 Div D; Py[P] := By - (Ay - By) * 1400 Div D;
  Vx[P] := 0; Vy[P] := 0; Act[P] := A_NONE; ActT[P] := 0;
  Dir[P] := DirOf(Ax - Bx, Ay - By);
End;

{ mur de N joueurs a 9,15 m sur la ligne du but }
Procedure MakeWall(T, N : LongInt);
Var K, P, Q, D, Bd, Gx, Gy, Dd, Wx_, Wy_, Ux, Uy : LongInt;
Begin
  Gx := CXf; Gy := OwnGoalY(T);
  Dd := Dist(Gx - Bx, Gy - By);
  If Dd < 1 Then Dd := 1;
  Ux := (Gx - Bx) * 1000 Div Dd; Uy := (Gy - By) * 1000 Div Dd;
  For K := 0 To N - 1 Do
  Begin
    Q := -1; Bd := 100000000;
    For P := T * 11 + 1 To T * 11 + 10 Do
      If Active(P) And (WallP[P] = 0) Then
      Begin
        D := Dist(Bx - Px[P], By - Py[P]);
        If D < Bd Then
        Begin
          Bd := D; Q := P;
        End;
      End;
    If Q < 0 Then Exit;
    WallP[Q] := 1;
    Wx_ := Bx + Ux * CircR Div 1000 + (-Uy) * (K * 2 - (N - 1)) * 1100 Div 2000;
    Wy_ := By + Uy * CircR Div 1000 + Ux * (K * 2 - (N - 1)) * 1100 Div 2000;
    Px[Q] := Wx_; Py[Q] := Wy_; Vx[Q] := 0; Vy[Q] := 0;
    Dir[Q] := DirOf(-Ux, -Uy);
  End;
End;

Procedure HumanHint;
Begin
  If NetSoc <> 0 Then Exit;        { en ligne : pas d'aide (le message irait aux deux postes) }
  If (RType = R_PENALTY) And HumanTeam(1 - RTeam) Then
    Msg := 'Penalty contre vous : tenez une fl' + Chr(138) + 'che (gauche ou droite) au moment du tir.';
  If (RType = R_PENALTY) And HumanTeam(1 - RTeam) And PadReady Then
    Msg := 'Penalty contre vous : stick ' + Chr(133) + ' gauche ou ' + Chr(133) + ' droite au moment du tir.';
  If Not HumanTeam(RTeam) Then Exit;
  If PadReady Then
  Begin
    { manette : memes coups de pied arretes, boutons de la manette }
    Case RType Of
      R_KICKOFF : Msg := 'Coup d''envoi : A pour la passe.';
      R_THROW : Msg := 'Touche : stick pour viser, A (courte) ou X (longue).';
      R_PENALTY : Msg := 'Penalty : stick (c' + Chr(147) + 't' + Chr(130) + ') et B pour tirer (tenu : plus fort).';
    Else
      Msg := 'Stick pour viser, A (passe), X (centre), B (tir, tenu : plus fort).';
    End;
    Exit;
  End;
  Case RType Of
    R_KICKOFF : Msg := 'Coup d''envoi : Espace pour la passe.';
    R_THROW : Msg := 'Touche : fl' + Chr(138) + 'ches pour viser, Espace (courte) ou X (longue).';
    R_PENALTY : Msg := 'Penalty : maintenez une fl' + Chr(138) + 'che (c' + Chr(147) + 't' + Chr(130) +
                       ') et Entr' + Chr(130) + 'e pour tirer.';
  Else
    Msg := 'Fl' + Chr(138) + 'ches pour viser, Espace (passe), X (centre), Entr' + Chr(130) + 'e (tir).';
  End;
End;

{ cote tenu par l'equipe humaine T (plongeon du gardien au penalty) }
Function KeySideOf(T : LongInt) : LongInt;
Var H0 : LongInt;
Begin
  H0 := Human;
  NetCtx(T);
  KeySideOf := KeySide;
  NetCtx(H0);
End;

Procedure SetupRestart;
Var P, T, D, X, Y, K, Gx, Gy, N, H0 : LongInt;
Begin
  State := S_SET; SetT := 0; Own := -1;
  Bvx := 0; Bvy := 0; Bvz := 0; Bz := 0;
  For P := 0 To NP - 1 Do
  Begin
    WallP[P] := 0; OffFlag[P] := 0;
    If (Act[P] <> A_NONE) And (Act[P] <> A_JOY) Then
    Begin
      Act[P] := A_NONE; ActT[P] := 0;
    End;
  End;
  GKHold[0] := 0; GKHold[1] := 0;
  T := RTeam;
  Gx := CXf; Gy := OppGoalY(T);
  Case RType Of
    R_KICKOFF :
      Begin
        For P := 0 To NP - 1 Do
          If Active(P) Then
          Begin
            KickoffPos(P, X, Y);
            Px[P] := X; Py[P] := Y; Vx[P] := 0; Vy[P] := 0;
            Act[P] := A_NONE; ActT[P] := 0;
            If Py[P] > CYf Then Dir[P] := 0 Else Dir[P] := 4;
          End;
        Bx := CXf; By := CYf;
        Taker := KickoffTaker(T);
        Dir[Taker] := DirOf(1, 0);
        If Px[Taker] > CXf Then AimDir := 6 Else AimDir := 2;
      End;
    R_GOALKICK :
      Begin
        If Bx < CXf Then Bx := CXf - GAHW * 6 Div 10 Else Bx := CXf + GAHW * 6 Div 10;
        By := OwnGoalY(T) - Side[T] * (GAD - 600);
        Taker := T * 11;
        PlaceTaker(Taker, Gx, Gy);
        AimDir := DirOf(0, Gy - By);
      End;
    R_PENALTY :
      Begin
        If Period = 5 Then
        Begin
          If Side[T] <> 1 Then SwapSides;
          Taker := ShootoutTaker(T, PenTaken[T]);
          SOKicked := 0; SOWait := 0;
        End
        Else Taker := KickoffTaker(T);
        Gy := OppGoalY(T);
        Bx := CXf; By := Gy + Side[T] * PenD;
        PlaceTaker(Taker, Gx, Gy);
        { gardien sur sa ligne, les autres hors de la surface }
        P := (1 - T) * 11;
        Px[P] := CXf; Py[P] := Gy + Side[T] * 500; Vx[P] := 0; Vy[P] := 0; Dir[P] := DirOf(0, Side[T]);
        K := 0;
        For P := 0 To NP - 1 Do
          If Active(P) And (P <> Taker) And (P <> (1 - T) * 11) Then
          Begin
            If Period = 5 Then
            Begin
              Px[P] := CXf + (K - 10) * 1400; Py[P] := CYf + (K Mod 2) * 1500;
              Dir[P] := 0;
            End
            Else If Role[P] = 0 Then
            Begin
              Px[P] := CXf; Py[P] := OwnGoalY(T) - Side[T] * MF;
            End
            Else
            Begin
              Px[P] := CXf + (K - 10) * 3200 Div 2; Py[P] := WY(T, 770 - (K Mod 3) * 25);
              Dir[P] := DirOf(0, -Side[T]);
            End;
            Vx[P] := 0; Vy[P] := 0;
            Inc(K);
          End;
        AimDir := DirOf(0, -Side[T]);
      End;
  Else
    Begin
      Bx := RX; By := RY;
      Taker := NearestOf(T, Bx, By, False);
      If RType = R_THROW Then
      Begin
        Px[Taker] := Bx; Py[Taker] := By;
        If Bx < CXf Then
        Begin
          Px[Taker] := Bx - 900; AimDir := 2;
        End
        Else
        Begin
          Px[Taker] := Bx + 900; AimDir := 6;
        End;
        Vx[Taker] := 0; Vy[Taker] := 0; Act[Taker] := A_NONE;
        Dir[Taker] := AimDir;
        Bz := 1900;
      End
      Else If RType = R_CORNER Then
      Begin
        PlaceTaker(Taker, CXf, Gy + Side[T] * PenD);
        AimDir := DirOf(CXf - Bx, Gy + Side[T] * PenD - By);
      End
      Else
      Begin
        PlaceTaker(Taker, Gx, Gy);
        AimDir := DirOf(Gx - Bx, Gy - By);
        { mur pres du but adverse }
        D := Dist(Gx - Bx, Gy - By);
        If D < 32 * MF Then
        Begin
          If D < 24 * MF Then N := 4 Else N := 3;
          MakeWall(1 - T, N);
        End;
      End;
    End;
  End;
  If Taker < 0 Then Taker := T * 11;
  Own := -1;
  H0 := Human;
  NetCtx(T);
  If HumanTeam(T) And (Role[Taker] <> 0) Then Ctl := Taker
  Else If HumanTeam(T) And (RType = R_GOALKICK) Then Ctl := Taker;
  If (Not HumanTeam(T)) And (AutoAll = 0) And (Ctl >= 0) And (Period <> 5) Then HumanSwitch(True);
  SpaceDown := 0; XDown := 0; Charging := 0; ShootPow := 0;
  If NetSoc = 1 Then
  Begin
    NetCtx(1 - T);
    SpaceDown := 0; XDown := 0; Charging := 0; ShootPow := 0;
  End;
  NetCtx(H0);
  Msg := Banner;
  If Banner2 <> '' Then Msg := Banner + ' : ' + Banner2;
  HumanHint;
  PanelDirty := 1;
End;

{ cible des joueurs pendant la preparation d'un coup de pied arrete }
Procedure SetTargets;
Var P, T, Tx, Ty, D, K, Gy, Fy : LongInt;
Begin
  K := 0;
  For P := 0 To NP - 1 Do
  Begin
    If Not Active(P) Then Continue;
    If (P = Taker) Or (WallP[P] <> 0) Or (RType = R_KICKOFF) Or (RType = R_PENALTY) Then
    Begin
      SetTarget(P, Px[P], Py[P], 0);
      Continue;
    End;
    T := TeamOf(P);
    If Role[P] = 0 Then
    Begin
      If T <> RTeam Then
      Begin
        Gy := OwnGoalY(T);
        D := Dist(Bx - CXf, By - Gy);
        If D < 1 Then D := 1;
        Tx := CXf + (Bx - CXf) * MinL(D Div 7, 2 * MF) Div D;
        Ty := Gy + (By - Gy) * MinL(D Div 7, 2 * MF) Div D;
        If Abs(Ty - Gy) < 700 Then Ty := Gy - Side[T] * 700;
        SetTarget(P, Tx, Ty, 80);
      End
      Else
      Begin
        FormTarget(P, Tx, Ty);
        SetTarget(P, Tx, Ty, 80);
      End;
      Continue;
    End;
    FormTarget(P, Tx, Ty);
    { attaquants dans la surface sur corner ou coup franc lointain }
    If (T = RTeam) And ((RType = R_CORNER) Or ((RType = R_FREE) And (FyOf(T, By) > 640))) And (Role[P] >= 2) Then
    Begin
      Inc(K);
      If (Role[P] = 3) Or (K <= 3) Then
      Begin
        Tx := CXf + ((P * 37) Mod 5 - 2) * 2600;
        Fy := 880 + ((P * 13) Mod 4) * 25;
        Ty := WY(T, Fy);
      End;
    End;
    { les defenseurs reviennent dans leur surface }
    If (T <> RTeam) And (RType = R_CORNER) And (Role[P] <= 2) Then
    Begin
      Tx := CXf + ((P * 29) Mod 7 - 3) * 2200;
      Ty := WY(T, 40 + ((P * 7) Mod 5) * 22);
    End;
    { adversaires a 9,15 m du ballon }
    If T <> RTeam Then
    Begin
      D := Dist(Tx - Bx, Ty - By);
      If (D < CircR + 600) And (RType <> R_THROW) Then
      Begin
        If D < 1 Then
        Begin
          Tx := Bx + 1; D := 1;
        End;
        Tx := Bx + (Tx - Bx) * (CircR + 700) Div D; Ty := By + (Ty - By) * (CircR + 700) Div D;
      End;
      { hors de la surface adverse sur un coup de pied de but }
      If (RType = R_GOALKICK) And InBox(RTeam, Tx, Ty) Then Ty := WY(RTeam, 190);
    End;
    SetTarget(P, Tx, Ty, 85);
  End;
End;

{ execution : How = 0 passe, 1 passe aerienne, 2 tir }
Procedure TakeSet(How, Power, SideK : LongInt);
Var T, P, Q, L, Tx, Ty, G, Dv, D : LongInt;
Begin
  T := RTeam; P := Taker;
  SetKind := RType;
  Inc(TKick);
  Banner := ''; BannerT := 0;
  Case RType Of
    R_THROW :
      Begin
        { lancer vers l'interieur du terrain }
        If (Bx < CXf) And (DXv[AimDir] < 0) Then AimDir := (8 - AimDir) Mod 8;
        If (Bx > CXf) And (DXv[AimDir] > 0) Then AimDir := (8 - AimDir) Mod 8;
        If DXv[AimDir] = 0 Then
        Begin
          If Bx < CXf Then AimDir := DirOf(1, DYv[AimDir]) Else AimDir := DirOf(-1, DYv[AimDir]);
        End;
        Dir[P] := AimDir;
        Q := BestMate(P, AimDir, Ord(How = 1), L);
        If (Q >= 0) And (Dist(Px[Q] - Bx, Py[Q] - By) < 24 * MF) Then
          Kick(P, Px[Q] + Vx[Q] * 6, Py[Q] + Vy[Q] * 6, K_THROW, 0)
        Else
        Begin
          If How = 1 Then D := 20 * MF Else D := 11 * MF;
          Kick(P, Bx + DXv[AimDir] * (D Div 1000), By + DYv[AimDir] * (D Div 1000), K_THROW, 0);
        End;
      End;
    R_PENALTY :
      Begin
        Shoot(P, Power, SideK);
        { plongeon du gardien }
        G := (1 - T) * 11;
        If HumanTeam(1 - T) Then Dv := KeySideOf(1 - T) Else
        Begin
          Dv := Rnd(10);
          If Dv < 4 Then Dv := -1 Else If Dv < 8 Then Dv := 1 Else Dv := 0;
        End;
        If Dv <> 0 Then
        Begin
          Act[G] := A_DIVE; ActT[G] := 18;
          If Dv > 0 Then Dir[G] := 2 Else Dir[G] := 6;
          Vx[G] := DXv[Dir[G]] * Spd[G] * 24 Div 10000; Vy[G] := 0;
        End;
      End;
  Else
    Begin
      Dir[P] := AimDir;
      If How = 2 Then Shoot(P, Power, SideK)
      Else
      Begin
        Q := BestMate(P, AimDir, Ord(How = 1), L);
        If How = 1 Then L := 1;
        If (Q >= 0) And Not ((RType = R_INDIRECT) And (Q = P)) Then PassTo(P, Q, L)
        Else
        Begin
          If How = 1 Then D := 28 * MF Else D := 14 * MF;
          Tx := Bx + DXv[AimDir] * (D Div 1000); Ty := By + DYv[AimDir] * (D Div 1000);
          If How = 1 Then Kick(P, Tx, Ty, K_LOB, 0) Else Kick(P, Tx, Ty, K_PASS, 0);
        End;
      End;
    End;
  End;
  State := S_PLAY;
  NoCatchP := P; NoCatchT := 10;
  If Period <> 5 Then Msg := '';
  PanelDirty := 1;
End;

{ l'ordinateur execute le coup de pied arrete }
Procedure AISet;
Var T, P, Q, L, Dg, K, Best, Bs, Sc : LongInt;
Begin
  T := RTeam; P := Taker;
  Dg := Dist(CXf - Bx, OppGoalY(T) - By);
  Case RType Of
    R_KICKOFF :
      Begin
        Q := Partner(T, P);
        If Q >= 0 Then
        Begin
          SetKind := RType;
          Inc(TKick);
          Banner := ''; BannerT := 0;
          Kick(P, Px[Q], Py[Q], K_PASS, 0);
          State := S_PLAY; NoCatchP := P; NoCatchT := 10; Msg := '';
        End
        Else TakeSet(0, 0, 0);
      End;
    R_THROW :
      Begin
        AimDir := DirOf(CXf - Bx, OppGoalY(T) - By);
        TakeSet(Rnd(2), 0, 0);
      End;
    R_CORNER :
      Begin
        If Rnd(100) < 20 Then
        Begin
          TakeSet(0, 0, 0);
          Exit;
        End;
        { centre vers l'attaquant le mieux place dans la surface }
        Best := -1; Bs := -100000;
        For K := T * 11 + 1 To T * 11 + 10 Do
          If Active(K) And (FyOf(T, Py[K]) > 820) And (Abs(Px[K] - CXf) < BoxHW) Then
          Begin
            Sc := Rnd(100) - Abs(Px[K] - CXf) Div 400;
            If Sc > Bs Then
            Begin
              Bs := Sc; Best := K;
            End;
          End;
        SetKind := RType;
        Inc(TKick);
        Banner := ''; BannerT := 0;
        If Best >= 0 Then Kick(P, Px[Best], Py[Best], K_LOB, 0)
        Else Kick(P, CXf + Rnd(8 * MF) - 4 * MF, WY(T, 900), K_LOB, 0);
        State := S_PLAY; NoCatchP := P; NoCatchT := 10; Msg := '';
      End;
    R_GOALKICK :
      Begin
        If Rnd(100) < 55 Then
        Begin
          SetKind := RType;
          Inc(TKick);
          Banner := ''; BannerT := 0;
          Kick(P, CXf + Rnd(36 * MF) - 18 * MF, WY(T, 540 + Rnd(160)), K_CLEAR, 0);
          State := S_PLAY; NoCatchP := P; NoCatchT := 10; Msg := '';
        End
        Else
        Begin
          AimDir := -1;
          Q := BestMate(P, -1, 0, L);
          If Q >= 0 Then AimDir := DirOf(Px[Q] - Bx, Py[Q] - By) Else AimDir := DirOf(0, -Side[T]);
          TakeSet(0, 0, 0);
        End;
      End;
    R_FREE :
      If (Dg < 30 * MF) And (Rnd(100) < 70) Then TakeSet(2, 55 + Rnd(40), 0)
      Else If FyOf(T, By) > 640 Then
      Begin
        AimDir := DirOf(CXf - Bx, OppGoalY(T) + Side[T] * PenD - By);
        TakeSet(1, 0, 0);
      End
      Else
      Begin
        Q := BestMate(P, -1, 0, L);
        If Q >= 0 Then AimDir := DirOf(Px[Q] - Bx, Py[Q] - By);
        TakeSet(L, 0, 0);
      End;
    R_INDIRECT :
      Begin
        Q := BestMate(P, -1, 0, L);
        If Q >= 0 Then AimDir := DirOf(Px[Q] - Bx, Py[Q] - By);
        TakeSet(L, 0, 0);
      End;
    R_PENALTY :
      Begin
        K := Rnd(10);
        If K < 4 Then K := -1 Else If K < 8 Then K := 1 Else K := 0;
        TakeSet(2, 45 + Rnd(40), K);
      End;
  End;
End;

Procedure SetStep;
Var D, Wait : LongInt; Hum : Boolean;
Begin
  Inc(SetT);
  SetTargets;
  MovePlayers;
  { le tireur reste derriere le ballon }
  Vx[Taker] := 0; Vy[Taker] := 0;
  Hum := HumanTeam(RTeam) And ((Role[Taker] <> 0) Or (RType = R_GOALKICK)) And (AutoAll = 0);
  If Hum Then
  Begin
    Ctl := Taker;
    D := KeyDir;
    If (D >= 0) And (RType <> R_PENALTY) And ((Tick And 3) = 0) Then
    Begin
      AimDir := D;
      Dir[Taker] := D;
    End;
    If SetT < 12 Then
    Begin
      SpaceDown := 0; XDown := 0;
      If Charging = 2 Then Charging := 0;
      Exit;
    End;
    If SpaceDown = 2 Then
    Begin
      SpaceDown := 1;
      If RType = R_PENALTY Then TakeSet(2, 30, KeySide) Else TakeSet(0, 0, 0);
    End
    Else If XDown = 2 Then
    Begin
      XDown := 1;
      If RType = R_PENALTY Then TakeSet(2, 60, KeySide) Else TakeSet(1, 0, 0);
    End
    Else If Charging = 2 Then
    Begin
      Charging := 0;
      D := MinL(ShootPow * 4, 100);
      ShootPow := 0;
      If (RType = R_THROW) Or (RType = R_KICKOFF) Then TakeSet(1, 0, 0) Else TakeSet(2, D, KeySide);
    End;
    Exit;
  End;
  Case RType Of
    R_KICKOFF : Wait := 30;
    R_THROW : Wait := 26;
    R_PENALTY : Wait := 55;
  Else
    Wait := 40;
  End;
  If AutoAll <> 0 Then Wait := Wait * 2 Div 3;
  If SetT >= Wait Then AISet;
End;

{ ==================================================================== }
{ Periodes, fin du match, tirs au but                                   }
{ ==================================================================== }

Function ScoreStr : String;
Var S : String;
Begin
  S := TAbbr[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' + TAbbr[TeamId[1]];
  If Period = 5 Then S := S + ' (t.a.b. ' + IStr(PenScore[0]) + '-' + IStr(PenScore[1]) + ')';
  ScoreStr := S;
End;

Function RoundName(R : LongInt) : String;
Begin
  Case R Of
    0 : RoundName := 'Quart de finale';
    1 : RoundName := 'Demi-finale';
  Else
    RoundName := 'Finale';
  End;
End;

Procedure FullTime;
Var S : String;
Begin
  State := S_OVER; Own := -1;
  If Period = 5 Then
  Begin
    If PenScore[0] > PenScore[1] Then Winner := 0 Else Winner := 1;
  End
  Else If Score[0] > Score[1] Then Winner := 0
  Else If Score[1] > Score[0] Then Winner := 1
  Else Winner := -1;
  Banner := 'FIN DU MATCH'; Banner2 := ScoreStr; BannerC := C_WHITE; BannerT := 1000000;
  If Winner < 0 Then S := 'Match nul'
  Else S := 'Victoire de ' + TName[TeamId[Winner]];
  Msg := 'Fin du match : ' + ScoreStr + '. ' + S + '.';
  If (Cup <> 0) And (AutoAll = 0) Then
  Begin
    If Winner = 0 Then
    Begin
      If CupRound >= 2 Then
      Begin
        CupStatus := 3;
        Banner := 'VAINQUEUR !'; BannerC := C_YELLOW;
        Msg := TName[TeamId[0]] + ' remporte la Coupe (' + ScoreStr + ') ! F2 : nouvelle Coupe.';
      End
      Else
      Begin
        CupStatus := 1;
        Msg := 'Qualifi' + Chr(130) + ' pour la ' + RoundName(CupRound + 1) + ' (' + ScoreStr +
               '). F2 : match suivant.';
      End;
    End
    Else
    Begin
      CupStatus := 2;
      Banner2 := 'Elimin' + Chr(130) + ' en ' + RoundName(CupRound);
      Msg := TName[TeamId[0]] + ' est ' + Chr(130) + 'limin' + Chr(130) + ' (' + ScoreStr + '). F2 : nouvelle Coupe.';
    End;
  End;
  If Winner >= 0 Then
  Begin
    Celebrate := -1;
  End;
  DemoT := 0;
  PlaySnd(SN_LONGWH);
  PanelDirty := 1;
End;

Procedure StartShootout;
Var K : LongInt;
Begin
  Period := 5; PerTick := 0;
  PenScore[0] := 0; PenScore[1] := 0; PenTaken[0] := 0; PenTaken[1] := 0;
  For K := 0 To 19 Do
  Begin
    PenRes[0, K] := -1; PenRes[1, K] := -1;
  End;
  NextKick := Rnd(2);
  Stop(R_PENALTY, NextKick, CXf, CYf, 90, 'TIRS AU BUT', TName[TeamId[NextKick]] + ' commence', C_YELLOW);
End;

Procedure EndPeriod;
Begin
  PlaySnd(SN_LONGWH);
  Own := -1;
  Case Period Of
    1 :
      Begin
        Period := 2; PerTick := 0; SwapSides;
        Stop(R_KICKOFF, 1 - KickOffTeam, CXf, CYf, 100, 'MI-TEMPS', ScoreStr, C_WHITE);
      End;
    2 :
      If (Cup <> 0) And (Score[0] = Score[1]) Then
      Begin
        Period := 3; PerTick := 0; SwapSides;
        Stop(R_KICKOFF, KickOffTeam, CXf, CYf, 100, 'PROLONGATION', ScoreStr, C_YELLOW);
      End
      Else FullTime;
    3 :
      Begin
        Period := 4; PerTick := 0; SwapSides;
        Stop(R_KICKOFF, 1 - KickOffTeam, CXf, CYf, 80, 'CHANGEMENT', 'Deuxi' + Chr(138) + 'me prolongation',
             C_WHITE);
      End;
  Else
    If Score[0] = Score[1] Then StartShootout Else FullTime;
  End;
  PanelDirty := 1;
End;

{ resultat d'un tir au but }
Procedure ShootStep;
Var T, A, B, Ta, Tb : LongInt; Over : Boolean; S1 : String;
Begin
  Inc(SOWait);
  If (SOKicked = 0) And (SOWait < 110) And Not ((SOWait > 40) And (Bvx = 0) And (Bvy = 0)) Then Exit;
  T := RTeam;
  If SOKicked = 2 Then
  Begin
    PenRes[T, PenTaken[T] Mod 20] := 1;
    Inc(PenScore[T]);
    S1 := 'BUT !';
    PlaySnd(SN_GOAL);
  End
  Else
  Begin
    PenRes[T, PenTaken[T] Mod 20] := 0;
    If (Own = (1 - T) * 11) Or (LastT = 1 - T) Then S1 := 'PARADE !' Else S1 := 'RAT' + Chr(144) + ' !';
    PlaySnd(SN_OOH);
  End;
  Inc(PenTaken[T]);
  Own := -1;
  A := PenScore[0]; B := PenScore[1]; Ta := PenTaken[0]; Tb := PenTaken[1];
  Over := False;
  If (Ta <= 5) And (Tb <= 5) And Not ((Ta = 5) And (Tb = 5)) Then
  Begin
    If (A + (5 - Ta) < B) Or (B + (5 - Tb) < A) Then Over := True;
  End
  Else If (Ta = Tb) And (A <> B) Then Over := True;
  If Over Then
  Begin
    Stop(R_PENALTY, T, CXf, CYf, 60, S1, 'T.a.b. ' + IStr(A) + '-' + IStr(B), C_YELLOW);
    EndPending := 2;
    Exit;
  End;
  NextKick := 1 - T;
  Stop(R_PENALTY, NextKick, CXf, CYf, 60, S1, 'T.a.b. ' + IStr(A) + '-' + IStr(B), C_YELLOW);
End;

{ ==================================================================== }
{ Arbitre                                                               }
{ ==================================================================== }

Procedure RefStep;
Var Tx, Ty, Dx, Dy, D, Sp : LongInt;
Begin
  If Bx > CXf Then Tx := Bx - 9 * MF Else Tx := Bx + 9 * MF;
  If Side[0] > 0 Then Ty := By + 5 * MF Else Ty := By - 5 * MF;
  Tx := Clamp(Tx, X0 + 3 * MF, X1 - 3 * MF); Ty := Clamp(Ty, Y0 + 4 * MF, Y1 - 4 * MF);
  Dx := Tx - RefX; Dy := Ty - RefY;
  D := Dist(Dx, Dy);
  Sp := 420;
  If D < 4 * MF Then Sp := Sp * D Div (4 * MF);
  If D > 60 Then
  Begin
    RefVx := Dx * Sp Div D; RefVy := Dy * Sp Div D;
  End
  Else
  Begin
    RefVx := 0; RefVy := 0;
  End;
  RefX := RefX + RefVx; RefY := RefY + RefVy;
  If Abs(RefVx) + Abs(RefVy) > 40 Then
  Begin
    RefDir := DirOf(RefVx, RefVy);
    RefPh := RefPh + 1 + (Abs(RefVx) + Abs(RefVy)) Div 300;
  End
  Else RefDir := DirOf(Bx - RefX, By - RefY);
End;

{ ==================================================================== }
{ Un pas du match (40 ms)                                               }
{ ==================================================================== }

Procedure StopStep;
Var P, Tx, Ty, Cx_, Cy_ : LongInt;
Begin
  Dec(StopT);
  For P := 0 To NP - 1 Do
  Begin
    If Not Active(P) Then Continue;
    If (P = Celebrate) And (Act[P] = A_JOY) Then
    Begin
      If Px[P] < CXf Then Cx_ := X0 + MF Else Cx_ := X1 - MF;
      If Py[P] < CYf Then Cy_ := Y0 + MF Else Cy_ := Y1 - MF;
      SetTarget(P, Cx_, Cy_, 95);
      Continue;
    End;
    If (Celebrate >= 0) And (TeamOf(P) = TeamOf(Celebrate)) And (StopT > 50) And (Role[P] >= 2) Then
    Begin
      SetTarget(P, Px[Celebrate], Py[Celebrate], 90);
      Continue;
    End;
    If (RType = R_KICKOFF) And (Period < 5) Then KickoffPos(P, Tx, Ty)
    Else FormTarget(P, Tx, Ty);
    SetTarget(P, Tx, Ty, 55);
  End;
  MovePlayers;
  If Own < 0 Then BallStep;
  Bx := Clamp(Bx, X0 - 10 * MF, X1 + 10 * MF); By := Clamp(By, Y0 - 5 * MF, Y1 + 5 * MF);
  If StopT <= 0 Then
  Begin
    If EndPending = 2 Then
    Begin
      EndPending := 0;
      FullTime;
      Exit;
    End;
    Celebrate := -1;
    For P := 0 To NP - 1 Do
      If Act[P] = A_JOY Then
      Begin
        Act[P] := A_NONE; ActT[P] := 0;
      End;
    SetupRestart;
  End;
End;

Procedure OverStep;
Var P, Tx, Ty : LongInt;
Begin
  For P := 0 To NP - 1 Do
    If Active(P) Then
    Begin
      FormTarget(P, Tx, Ty);
      If (Winner >= 0) And (TeamOf(P) = Winner) And ((Tick + P * 7) Mod 90 = 0) Then
      Begin
        Act[P] := A_JOY; ActT[P] := 40;
      End;
      SetTarget(P, Tx, Ty, 40);
    End;
  MovePlayers;
  If Own < 0 Then BallStep;
End;

Procedure PlayStep;
Var P : LongInt;
Begin
  If Period = 5 Then
  Begin
    ComputeChasers;
    For P := 0 To NP - 1 Do SetTarget(P, Px[P], Py[P], 0);
    KeeperAI((1 - RTeam) * 11);
    MovePlayers;
    BallStep;
    Captures;
    If State = S_PLAY Then OutOfPlay;
    If State = S_PLAY Then ShootStep;
    Exit;
  End;
  Inc(PerTick);
  ComputeOffLines;
  ComputeChasers;
  HumanStep;
  TeamAI(0);
  If NetSoc = 1 Then
  Begin
    { en ligne (hote) : le pas de l'invite (equipe 1) avec sa commande }
    NetCtx(1);
    HumanStep;
    TeamAI(1);
    NetCtx(0);
  End
  Else TeamAI(1);
  If State <> S_PLAY Then Exit;
  Challenges;
  If State <> S_PLAY Then Exit;
  MovePlayers;
  If State <> S_PLAY Then Exit;
  BallStep;
  Captures;
  If State = S_PLAY Then OutOfPlay;
  If State <> S_PLAY Then Exit;
  { possession }
  If Own >= 0 Then Inc(PossT[TeamOf(Own)]) Else If (LastT >= 0) And (LastT <= 1) Then Inc(PossT[LastT]);
  { blocages (essais) }
  If Own <> LastOwn Then
  Begin
    LastOwn := Own; OwnT := 0;
  End
  Else Inc(OwnT);
  If (Own < 0) And (LooseT > 500) Then
  Begin
    Inc(TStuck); LooseT := 0;
  End;
  If (Own >= 0) And (OwnT > 900) And Not IsHuman(Own) Then
  Begin
    Inc(TStuck); OwnT := 0;
    Kick(Own, CXf, OppGoalY(TeamOf(Own)), K_CLEAR, 0);
  End;
  If PerTick >= PerLimit Then EndPeriod;
End;

Procedure GameStep;
Begin
  Inc(Tick);
  If BannerT > 0 Then Dec(BannerT);
  Case State Of
    S_PLAY : PlayStep;
    S_STOP : StopStep;
    S_SET :
      Begin
        If (Period < 5) And (PerTick >= PerLimit) And (RType <> R_PENALTY) Then EndPeriod
        Else
        Begin
          NetCtx(RTeam);
          SetStep;
          NetCtx(0);
        End;
        { le chronometre part au coup d'envoi }
        If (Period < 5) And (State = S_SET) And (RType <> R_KICKOFF) Then Inc(PerTick);
      End;
    S_OVER : OverStep;
  End;
  RefStep;
End;

{ ==================================================================== }
{ Couleurs des equipes                                                  }
{ ==================================================================== }

Function ColDist(A, B : LongInt) : LongInt;
Begin
  ColDist := Abs((A Shr 16) And 255 - (B Shr 16) And 255) + Abs((A Shr 8) And 255 - (B Shr 8) And 255) +
             Abs(A And 255 - B And 255);
End;

Procedure SetPalAll(I, C : LongInt); Forward;

Function Shade(C, N : LongInt) : LongInt;
Begin
  Shade := ((((C Shr 16) And 255) * N Div 100) Shl 16) Or ((((C Shr 8) And 255) * N Div 100) Shl 8) Or
           ((C And 255) * N Div 100);
End;

Procedure TeamColours;
Var T, Id, Sh, St, Sho, So, Gk : LongInt;
Begin
  Away[0] := 0; Away[1] := 0;
  If (ColDist(TShirt[TeamId[0]], TShirt[TeamId[1]]) < 200) Or
     (ColDist(TShorts[TeamId[0]], TShorts[TeamId[1]]) + ColDist(TShirt[TeamId[0]], TShirt[TeamId[1]]) < 260) Then
    Away[1] := 1;
  For T := 0 To 1 Do
  Begin
    Id := TeamId[T];
    If Away[T] <> 0 Then
    Begin
      Sh := TAway[Id]; St := TAway[Id]; Sho := TAwaySh[Id]; So := TAway[Id];
    End
    Else
    Begin
      Sh := TShirt[Id]; St := TStripe[Id]; Sho := TShorts[Id]; So := TSocks[Id];
    End;
    Gk := TKeeper[Id];
    If (T = 1) And (ColDist(Gk, TKeeper[TeamId[0]]) < 120) Then Gk := $E0E0E0 - (Gk And $808080);
    SetPalAll(C_T + 8 * T, Sh);
    SetPalAll(C_T + 8 * T + 1, St);
    SetPalAll(C_T + 8 * T + 2, Sho);
    SetPalAll(C_T + 8 * T + 3, So);
    SetPalAll(C_T + 8 * T + 4, Gk);
    SetPalAll(C_T + 8 * T + 5, Shade(Sh, 60));
  End;
End;

{ ==================================================================== }
{ Nouveau match                                                         }
{ ==================================================================== }

Procedure NewMatch;
Var T, P, K : LongInt;
Begin
  If Cup <> 0 Then OppTeam := CupOpp[CupRound];
  If OppTeam = MyTeam Then OppTeam := (MyTeam + 1) Mod NTeams;
  TeamId[0] := MyTeam; TeamId[1] := OppTeam;
  Form[0] := MyForm; Style[0] := MyStyle;
  Form[1] := Rnd(NForm);
  If TRate[OppTeam] >= TRate[MyTeam] + 3 Then Style[1] := 0
  Else If TRate[OppTeam] + 6 <= TRate[MyTeam] Then Style[1] := 2
  Else Style[1] := 1;
  If NetSoc = 1 Then
  Begin
    { en ligne : tactique et style choisis par l'invite }
    Form[1] := NetGForm; Style[1] := NetGStyle;
  End;
  If AutoAll <> 0 Then
  Begin
    Form[0] := Rnd(NForm); Style[0] := Rnd(3);
  End;
  Side[0] := 1; Side[1] := -1;
  For T := 0 To 1 Do
  Begin
    Score[T] := 0; Shots[T] := 0; OnTarget[T] := 0; Corners[T] := 0; Fouls[T] := 0; Yellows[T] := 0;
    Reds[T] := 0; Offsides[T] := 0; PossT[T] := 0; GKHold[T] := 0; PenScore[T] := 0; PenTaken[T] := 0;
    For K := 0 To 19 Do PenRes[T, K] := -1;
  End;
  NGoals := 0; Period := 1; PerTick := 0; PerLen := HalfMin * 60 * 25;
  Tick := 0; Celebrate := -1; EndPending := 0; Winner := -1; Paused := 0;
  LastT := 0; LastP := -1; KickTeam := 0; KickKind := K_PASS; SetKind := -1; LastShotT := 0;
  NewTeams;
  If TestMode = 0 Then TeamColours;
  Ctl := -1;
  KickOffTeam := Rnd(2);
  RTeam := KickOffTeam; RType := R_KICKOFF;
  For P := 0 To NP - 1 Do
  Begin
    KickoffPos(P, Px[P], Py[P]);
    Vx[P] := 0; Vy[P] := 0; TgX[P] := Px[P]; TgY[P] := Py[P]; TgS[P] := 0;
    If Py[P] > CYf Then Dir[P] := 0 Else Dir[P] := 4;
  End;
  Bx := CXf; By := CYf; Bz := 0; Bvx := 0; Bvy := 0; Bvz := 0; Own := -1;
  RefX := CXf - 8 * MF; RefY := CYf + 4 * MF; RefDir := 0; RefPh := 0;
  CamX := CXf Div F - VW Div 2; CamY := CYf Div F - VH Div 2;
  CamL := CamX; CamT := CamY;
  If AutoAll = 0 Then HumanSwitch(True);
  If NetSoc = 1 Then
  Begin
    CtxCtl[1] := -1; CtxSpace[1] := 0; CtxX[1] := 0; CtxCharg[1] := 0; CtxPow[1] := 0; CtxPSp[1] := 0;
    For K := 0 To 3 Do CtxKey[1, K] := 0;
    NetCtx(1);
    HumanSwitch(True);
    NetCtx(0);
  End;
  If Cup <> 0 Then
    Stop(R_KICKOFF, KickOffTeam, CXf, CYf, 75, RoundName(CupRound), TName[MyTeam] + ' - ' + TName[OppTeam], C_YELLOW)
  Else
    Stop(R_KICKOFF, KickOffTeam, CXf, CYf, 75, 'COUP D''ENVOI', TName[TeamId[0]] + ' - ' + TName[TeamId[1]], C_WHITE);
  CupStatus := 0;
  PlaySnd(SN_WHISTLE);
  PanelDirty := 1;
End;

Procedure StartCup;
Var K, J, V : LongInt; Ok : Boolean;
Begin
  CupRound := 0;
  For K := 0 To 2 Do
  Begin
    Repeat
      V := Rnd(NTeams);
      Ok := V <> MyTeam;
      For J := 0 To K - 1 Do
        If CupOpp[J] = V Then Ok := False;
    Until Ok;
    CupOpp[K] := V;
  End;
  { l'adversaire le plus fort en finale }
  For K := 0 To 1 Do
    For J := K + 1 To 2 Do
      If TRate[CupOpp[J]] < TRate[CupOpp[K]] Then
      Begin
        V := CupOpp[K]; CupOpp[K] := CupOpp[J]; CupOpp[J] := V;
      End;
  NewMatch;
End;

{ ==================================================================== }
{ Mode /TEST : matchs simules, resultats sur COM1                       }
{ ==================================================================== }

Procedure RunTests;
Var M, N, T0, Goals, Tot, Sp : LongInt;
Begin
  Log('SOCCER /TEST : debut');
  AutoAll := 1; HalfMin := 2; Level := 1; OffsideOn := 1;
  Tot := 0;
  For M := 0 To 5 Do
  Begin
    MyTeam := M Mod NTeams; OppTeam := (M * 3 + 1) Mod NTeams;
    MyForm := M Mod NForm; MyStyle := M Mod 3;
    If M >= 3 Then Cup := 1 Else Cup := 0;
    CupRound := 0; CupOpp[0] := OppTeam;
    TKick := 0; TThrow := 0; TCorner := 0; TGoalKick := 0; TFree := 0; TPen := 0; TOffside := 0;
    TStuck := 0; TPost := 0;
    For N := 0 To 9 Do DbgN[N] := 0;
    NewMatch;
    N := 0;
    While (State <> S_OVER) And (N < 60000) Do
    Begin
      GameStep;
      Inc(N);
    End;
    Goals := Score[0] + Score[1];
    Tot := Tot + Goals;
    Sp := PossT[0] + PossT[1];
    If Sp = 0 Then Sp := 1;
    Log('Match ' + IStr(M + 1) + ' : ' + TName[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' +
        TName[TeamId[1]] + '  periode ' + IStr(Period) + '  t.a.b. ' + IStr(PenScore[0]) + '-' + IStr(PenScore[1]) +
        '  pas ' + IStr(N));
    Log('  tirs ' + IStr(Shots[0]) + '/' + IStr(Shots[1]) + ' cadres ' + IStr(OnTarget[0]) + '/' + IStr(OnTarget[1]) +
        ' corners ' + IStr(Corners[0]) + '/' + IStr(Corners[1]) + ' fautes ' + IStr(Fouls[0]) + '/' + IStr(Fouls[1]) +
        ' hors-jeu ' + IStr(Offsides[0]) + '/' + IStr(Offsides[1]) + ' jaunes ' + IStr(Yellows[0] + Yellows[1]) +
        ' rouges ' + IStr(Reds[0] + Reds[1]) + ' possession ' + IStr(PossT[0] * 100 Div Sp) + '%');
    Log('  remises ' + IStr(TKick) + ' touches ' + IStr(TThrow) + ' corners ' + IStr(TCorner) + ' sorties ' +
        IStr(TGoalKick) + ' coups francs ' + IStr(TFree) + ' penaltys ' + IStr(TPen) + ' hors-jeu ' + IStr(TOffside) +
        ' poteaux ' + IStr(TPost) + ' blocages ' + IStr(TStuck));
    Log('  passes ' + IStr(DbgN[0]) + ' (recues ' + IStr(DbgN[7]) + ') aeriennes ' + IStr(DbgN[1]) + ' degagements ' +
        IStr(DbgN[3]) + ' tetes ' + IStr(DbgN[9]) + ' interceptions ' + IStr(DbgN[6]) + ' duels ' + IStr(DbgN[4]) +
        ' tacles ' + IStr(DbgN[5]) + ' arrets ' + IStr(DbgN[8]));
    If State <> S_OVER Then Log('  ERREUR : match non termine');
  End;
  Log('Buts : ' + IStr(Tot) + ' en 6 matchs');
  Log('SOCCER /TEST : fin');
End;

{ ==================================================================== }
{ Images en memoire : vue (Fb), radar (Rb), couleurs des equipes (Sw)   }
{ ==================================================================== }

Const
  SWW = 32; SWH = 12;
  CM_KEYS = 304;

Var
  Sw : Array[0..SWW * SWH - 1] Of Byte;
  SBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  OrdK, OrdI : Array[0..31] Of LongInt;
  LastPanel, RadarOn, SpaceT, XT, EnterT, LastMs, AccMs, MenuUp, MenuStale, WasActive, DemoCup : LongInt;

Procedure SetPalAll(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
  A := LongInt(@RBmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
  A := LongInt(@SBmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure BmiHead(A, W, H : LongInt);
Begin
  WrL(A, 16); WrL(A + 4, W); WrL(A + 8, H); WrW(A + 12, 1); WrW(A + 14, 8);
End;

Procedure InitBmi;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  FillChar(RBmi, SizeOf(RBmi), 0);
  FillChar(SBmi, SizeOf(SBmi), 0);
  BmiHead(LongInt(@Bmi), VW, VH);
  BmiHead(LongInt(@RBmi), RW, RH);
  BmiHead(LongInt(@SBmi), SWW, SWH);
  For I := 0 To 31 Do SetPalAll(I, Pal[I]);
  For I := 32 To NPal - 1 Do SetPalAll(I, $808080);
End;

{ ==================================================================== }
{ Dessin de la vue                                                      }
{ ==================================================================== }

Procedure UpdateCam;
Var Tx, Ty, Lx, Ly, D : LongInt;
Begin
  Lx := Clamp(Bvx * 10 Div F, -50, 50); Ly := Clamp(Bvy * 10 Div F, -50, 50);
  If Own >= 0 Then
  Begin
    Lx := Clamp(Vx[Own] * 20 Div F, -40, 40); Ly := Clamp(Vy[Own] * 20 Div F, -40, 40);
  End;
  Tx := Bx Div F + Lx - VW Div 2; Ty := By Div F - Bz Div (2 * F) + Ly - VH Div 2;
  D := Tx - CamX;
  If D <> 0 Then CamX := CamX + D Div 6 + Ord(D > 0) - Ord(D < 0);
  D := Ty - CamY;
  If D <> 0 Then CamY := CamY + D Div 6 + Ord(D > 0) - Ord(D < 0);
  CamX := Clamp(CamX, 0, WW - VW); CamY := Clamp(CamY, 0, WH - VH);
  CamL := CamX; CamT := CamY;
End;

{ arbitre (maillot noir) }
Procedure DrawRef(Sx, Sy : LongInt);
Var K, S, Ex, Ey : LongInt;
Begin
  Ex := DXv[RefDir]; Ey := DYv[RefDir];
  K := (RefPh Div 3) Mod 4;
  If Abs(RefVx) + Abs(RefVy) < 40 Then K := 0;
  Case K Of
    1 : S := 3;
    3 : S := -3;
  Else
    S := 0;
  End;
  VEll(Sx + 2, Sy, 5, 2, C_SHADOW);
  VLine(Sx - 2, Sy - 6, Sx - 2 + Ex * S Div 1000, Sy + Ey * S Div 1000, C_REF);
  VLine(Sx + 1, Sy - 6, Sx + 1 - Ex * S Div 1000, Sy - Ey * S Div 1000, C_REF);
  VRect(Sx - 3, Sy - 9, Sx + 2, Sy - 6, C_REF);
  VEll(Sx, Sy - 12, 4, 3, C_REF);
  VPix(Sx, Sy - 14, C_YELLOW);
  VLine(Sx - 5, Sy - 12, Sx - 5 - Ex * S Div 1000, Sy - 9 - Ey * S Div 1000, C_SKIN1);
  VLine(Sx + 4, Sy - 12, Sx + 4 + Ex * S Div 1000, Sy - 9 + Ey * S Div 1000, C_SKIN1);
  VEll(Sx, Sy - 17, 2, 2, C_SKIN1);
  VPix(Sx - 1, Sy - 19, C_HAIR1); VPix(Sx, Sy - 19, C_HAIR1); VPix(Sx + 1, Sy - 19, C_HAIR1);
End;

Function GameSec : LongInt;
Var S, L : LongInt;
Begin
  L := PerLimit;
  Case Period Of
    1 : S := MinL(PerTick * 2700 Div L, 2700);
    2 : S := 2700 + MinL(PerTick * 2700 Div L, 2700);
    3 : S := 5400 + MinL(PerTick * 900 Div L, 900);
    4 : S := 6300 + MinL(PerTick * 900 Div L, 900);
  Else
    S := 7200;
  End;
  GameSec := S;
End;

Procedure DrawHud;
Var S : String; W, K, T, X, C : LongInt;
Begin
  { tableau : equipes, score, chronometre }
  S := TAbbr[TeamId[0]] + ' ' + IStr(Score[0]) + '-' + IStr(Score[1]) + ' ' + TAbbr[TeamId[1]];
  W := Length(S) * 8;
  VRect(4, 4, 4 + W + 74, 23, C_HUD);
  VRect(4, 24, 4 + W + 74, 24, C_BLACK);
  VRect(7, 7, 11, 20, C_T);
  VRect(7, 14, 11, 20, C_T + 2);
  VText(15, 6, S, C_HUDT);
  VRect(18 + W, 7, 22 + W, 20, C_T + 8);
  VRect(18 + W, 14, 22 + W, 20, C_T + 10);
  If Period = 5 Then S := 'T.A.B.'
  Else
  Begin
    K := GameSec;
    S := Two(K Div 60) + ':' + Two(K Mod 60);
  End;
  VText(28 + W, 6, S, C_YELLOW);
  { seance de tirs au but }
  If Period = 5 Then
  Begin
    VRect(VW - 132, 4, VW - 5, 43, C_HUD);
    For T := 0 To 1 Do
    Begin
      VText(VW - 128, 5 + T * 19, TAbbr[TeamId[T]], C_HUDT);
      For K := 0 To MaxL(4, MaxL(PenTaken[0], PenTaken[1]) - 1) Do
      Begin
        If K > 9 Then Break;
        X := VW - 96 + K * 9;
        If PenRes[T, K] = 1 Then C := C_G2 Else If PenRes[T, K] = 0 Then C := C_RED Else C := C_GRAY;
        VEll(X, 13 + T * 19, 3, 3, C);
      End;
    End;
  End;
End;

Procedure DrawBanner;
Var W, X, Y : LongInt;
Begin
  If (Paused <> 0) And (PadAsk <> 0) Then
  Begin
    { question de la manette (Affichage) }
    W := 15 * 16; X := (VW - W) Div 2; Y := VH Div 2 - 46;
    VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
    VBig(X, Y, 'NOUVEAU MATCH ?', C_YELLOW);
    W := 39 * 8; X := (VW - W) Div 2;
    VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
    VText(X, Y + 46, 'A ou Affichage : oui    B ou Menu : non', C_HUDT);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    W := 5 * 16; X := (VW - W) Div 2; Y := VH Div 2 - 20;
    VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
    VBig(X, Y, 'PAUSE', C_YELLOW);
    If PadSub <> '' Then
    Begin
      { manette debranchee }
      W := Length(PadSub) * 8; X := (VW - W) Div 2;
      VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
      VText(X, Y + 46, PadSub, C_RED);
    End;
    Exit;
  End;
  If (BannerT <= 0) Or (Banner = '') Then Exit;
  W := Length(Banner) * 16; X := (VW - W) Div 2; Y := VH Div 2 - 46;
  VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
  VRect(X - 10, Y + 37, X + W + 10, Y + 37, C_BLACK);
  VBig(X, Y, Banner, BannerC);
  If Banner2 <> '' Then
  Begin
    W := Length(Banner2) * 8; X := (VW - W) Div 2;
    VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
    VText(X, Y + 46, Banner2, C_HUDT);
  End;
End;

Procedure RenderView;
Var Y, N, K, J, Kk, Ki, P, Sx, Sy, Ex, Ey, X : LongInt;
Begin
  For Y := 0 To VH - 1 Do Move(Pitch[(CamT + Y) * WW + CamL], Fb[(VH - 1 - Y) * VW], VW);
  { objets tries de haut en bas : joueurs (0..21), arbitre (22), ballon (23) }
  N := 0;
  For P := 0 To NP + 1 Do
  Begin
    If (P < NP) And Not Active(P) Then Continue;
    If P < NP Then Kk := Py[P] Else If P = NP Then Kk := RefY Else Kk := By + 100;
    K := N;
    While (K > 0) And (OrdK[K - 1] > Kk) Do
    Begin
      OrdK[K] := OrdK[K - 1]; OrdI[K] := OrdI[K - 1];
      Dec(K);
    End;
    OrdK[K] := Kk; OrdI[K] := P;
    Inc(N);
  End;
  For J := 0 To N - 1 Do
  Begin
    Ki := OrdI[J];
    If Ki < NP Then
    Begin
      Sx := Px[Ki] Div F - CamL; Sy := Py[Ki] Div F - CamT;
      If (Sx > -16) And (Sx < VW + 16) And (Sy > -6) And (Sy < VH + 26) Then DrawPlayer(Ki, Sx, Sy);
    End
    Else If Ki = NP Then
    Begin
      Sx := RefX Div F - CamL; Sy := RefY Div F - CamT;
      If (Sx > -16) And (Sx < VW + 16) And (Sy > -6) And (Sy < VH + 26) Then DrawRef(Sx, Sy);
    End
    Else DrawBall;
  End;
  DrawGoals;
  { joueur controle : triangle jaune au-dessus de la tete }
  If (AutoAll = 0) And (Ctl >= 0) And (State <> S_OVER) Then
    If Active(Ctl) Then
    Begin
      Sx := Px[Ctl] Div F - CamL; Sy := Py[Ctl] Div F - CamT - 23;
      VHLine(Sx - 4, Sx + 4, Sy - 1, C_BLACK);
      VHLine(Sx - 3, Sx + 3, Sy, C_YELLOW);
      VHLine(Sx - 2, Sx + 2, Sy + 1, C_YELLOW);
      VHLine(Sx - 1, Sx + 1, Sy + 2, C_YELLOW);
      VPix(Sx, Sy + 3, C_YELLOW);
    End;
  { coup de pied arrete de votre equipe : fleche de visee }
  If (State = S_SET) And HumanTeam(RTeam) And (RType <> R_KICKOFF) And (RType <> R_PENALTY) And (AutoAll = 0) Then
  Begin
    Sx := Bx Div F - CamL; Sy := By Div F - CamT - 2;
    Ex := DXv[AimDir]; Ey := DYv[AimDir];
    For K := 6 To 30 Do
      If (K Mod 6) < 4 Then VRect(Sx + Ex * K Div 1000, Sy + Ey * K Div 1000, Sx + Ex * K Div 1000 + 1,
                                  Sy + Ey * K Div 1000 + 1, C_YELLOW);
    X := Sx + Ex * 32 Div 1000; Y := Sy + Ey * 32 Div 1000;
    VLine(X, Y, X - Ex * 6 Div 1000 + Ey * 5 Div 1000, Y - Ey * 6 Div 1000 - Ex * 5 Div 1000, C_YELLOW);
    VLine(X, Y, X - Ex * 6 Div 1000 - Ey * 5 Div 1000, Y - Ey * 6 Div 1000 + Ex * 5 Div 1000, C_YELLOW);
  End;
  DrawHud;
  DrawBanner;
End;

{ radar : un point par metre }
Procedure RPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < RW) And (Y >= 0) And (Y < RH) Then Rb[(RH - 1 - Y) * RW + X] := C;
End;

Procedure RenderRadar;
Var X, Y, P, C, Rx, Ry, A, B : LongInt;
Begin
  For Y := 0 To RH - 1 Do
    For X := 0 To RW - 1 Do
    Begin
      If ((X + 2) Div 4) And 1 = 0 Then C := C_G1 Else C := C_G3;
      If (X < 2) Or (X > RW - 3) Or (Y < 2) Or (Y > RH - 3) Then C := C_SURR;
      Rb[(RH - 1 - Y) * RW + X] := C;
    End;
  For X := 2 To RW - 3 Do
  Begin
    RPix(X, 2, C_LINE); RPix(X, RH - 3, C_LINE); RPix(X, RH Div 2, C_LINE);
  End;
  For Y := 2 To RH - 3 Do
  Begin
    RPix(2, Y, C_LINE); RPix(RW - 3, Y, C_LINE);
  End;
  { surfaces de reparation et buts }
  A := RW Div 2 - 20; B := RW Div 2 + 20;
  For X := A To B Do
  Begin
    RPix(X, 18, C_LINE); RPix(X, RH - 19, C_LINE);
  End;
  For Y := 2 To 18 Do
  Begin
    RPix(A, Y, C_LINE); RPix(B, Y, C_LINE); RPix(A, RH - 1 - Y, C_LINE); RPix(B, RH - 1 - Y, C_LINE);
  End;
  For X := RW Div 2 - 3 To RW Div 2 + 3 Do
  Begin
    RPix(X, 0, C_WHITE); RPix(X, 1, C_WHITE); RPix(X, RH - 1, C_WHITE); RPix(X, RH - 2, C_WHITE);
  End;
  { champ de la camera }
  A := (CamL * F - X0) Div MF + 2; B := (CamT * F - Y0) Div MF + 2;
  Rx := VW * F Div MF; Ry := VH * F Div MF;
  For X := A To A + Rx Do
  Begin
    RPix(X, B, C_HUD); RPix(X, B + Ry, C_HUD);
  End;
  For Y := B To B + Ry Do
  Begin
    RPix(A, Y, C_HUD); RPix(A + Rx, Y, C_HUD);
  End;
  For P := 0 To NP - 1 Do
    If Active(P) Then
    Begin
      Rx := (Px[P] - X0) Div MF + 2; Ry := (Py[P] - Y0) Div MF + 2;
      C := ShirtC(P);
      If (P = Ctl) And (AutoAll = 0) Then C := C_YELLOW;
      RPix(Rx, Ry, C); RPix(Rx + 1, Ry, C); RPix(Rx, Ry + 1, C); RPix(Rx + 1, Ry + 1, C);
    End;
  Rx := (Bx - X0) Div MF + 2; Ry := (By - Y0) Div MF + 2;
  RPix(Rx, Ry, C_WHITE); RPix(Rx + 1, Ry, C_WHITE); RPix(Rx, Ry + 1, C_WHITE); RPix(Rx + 1, Ry + 1, C_WHITE);
  RPix(Rx - 1, Ry, C_BLACK); RPix(Rx + 2, Ry + 1, C_BLACK);
End;

Procedure RenderSwatches;
Var T, X, Y, C : LongInt;
Begin
  For T := 0 To 1 Do
    For Y := 0 To SWH - 1 Do
      For X := 0 To 15 Do
      Begin
        If Y >= 8 Then C := C_T + 8 * T + 2
        Else If (X Mod 4 = 2) And (Y > 0) Then C := C_T + 8 * T + 1
        Else C := C_T + 8 * T;
        If (X = 0) Or (X = 15) Or (Y = 0) Or (Y = SWH - 1) Then C := C_BLACK;
        Sw[(SWH - 1 - Y) * SWW + T * 16 + X] := C;
      End;
End;

{ ==================================================================== }
{ Presentation Manager : panneau, barre d'etat                          }
{ ==================================================================== }

Procedure FBar(X1_, Y1_, X2_, Y2_, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2_ < X1_) Or (Y2_ < Y1_) Then Exit;
  Rc[0] := X1_; Rc[1] := CH - 1 - Y2_; Rc[2] := X2_ + 1; Rc[3] := CH - Y1_;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1_, Y1_, X2_, Y2_, Lt, Dk : LongInt);
Begin
  FBar(X1_, Y1_, X2_, Y1_, Lt); FBar(X1_, Y1_, X1_, Y2_, Lt);
  FBar(X1_, Y2_, X2_, Y2_, Dk); FBar(X2_, Y1_, X2_, Y2_, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure OutC(Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  OutTxt(PnX + (PW - Length(S) * 8) Div 2, Y, S, Fg, Bg);
End;

Procedure OutR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  OutTxt(X - Length(S) * 8, Y, S, Fg, Bg);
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

Procedure BlitView(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - VH; P[2] := OX + VW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := VW; P[7] := VH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Const
  RY0 = 112;

Procedure BlitRadar(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := PnX; P[1] := CH - RY0 - RH; P[2] := PnX + RW; P[3] := CH - RY0;
  P[4] := 0; P[5] := 0; P[6] := RW; P[7] := RH;
  Dummy := GpiDrawBits(H, LongInt(@Rb), LongInt(@RBmi), 4, LongInt(@P), $CC, 0);
End;

Procedure BlitSwatch(H, T, X, Y : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := X; P[1] := CH - Y - SWH; P[2] := X + 16; P[3] := CH - Y;
  P[4] := T * 16; P[5] := 0; P[6] := T * 16 + 16; P[7] := SWH;
  Dummy := GpiDrawBits(H, LongInt(@Sw), LongInt(@SBmi), 4, LongInt(@P), $CC, 0);
End;

Function PeriodName : String;
Begin
  If State = S_OVER Then PeriodName := 'Termin' + Chr(130)
  Else
    Case Period Of
      1 : PeriodName := '1re mi-temps';
      2 : PeriodName := '2e mi-temps';
      3 : PeriodName := '1re prolongation';
      4 : PeriodName := '2e prolongation';
    Else
      PeriodName := 'Tirs au but';
    End;
End;

Function Pct(T : LongInt) : String;
Var S : LongInt;
Begin
  S := PossT[0] + PossT[1];
  If S = 0 Then Pct := '50%' Else
    If T = 0 Then Pct := IStr((PossT[0] * 100 + S Div 2) Div S) + '%'
    Else Pct := IStr(100 - (PossT[0] * 100 + S Div 2) Div S) + '%';
End;

Procedure StatRow(Y : LongInt; A, L, B : String);
Begin
  OutTxt(PnX + 4, Y, A, CLR_BLACK, CLR_WHITE);
  OutC(Y, L, CLR_DARKGRAY, CLR_WHITE);
  OutR(PnX + PW - 4, Y, B, CLR_BLACK, CLR_WHITE);
End;

Procedure DrawPanel;
Var S : String; C0, C1, Y : LongInt;
Begin
  BigText(PnX + (PW - 6 * 16) Div 2, 2, 'SOCCER', CLR_DARKGREEN, CLR_PALEGRAY);
  { tableau d'affichage }
  FBar(PnX, 38, PnX + PW - 1, 104, CLR_BLACK);
  Edge(PnX, 38, PnX + PW - 1, 104, CLR_DARKGRAY, CLR_WHITE);
  If NetSoc = 2 Then
  Begin
    C0 := CLR_WHITE; C1 := CLR_YELLOW;
  End
  Else If (AutoAll = 0) Then
  Begin
    C0 := CLR_YELLOW; C1 := CLR_WHITE;
  End
  Else
  Begin
    C0 := CLR_WHITE; C1 := CLR_WHITE;
  End;
  OutTxt(PnX + 6, 42, TAbbr[TeamId[0]], C0, CLR_BLACK);
  OutTxt(PnX + PW - 30, 42, TAbbr[TeamId[1]], C1, CLR_BLACK);
  BlitSwatch(Hps, 0, PnX + 10, 61);
  BlitSwatch(Hps, 1, PnX + PW - 26, 61);
  S := IStr(Score[0]) + '-' + IStr(Score[1]);
  BigText(PnX + (PW - Length(S) * 16) Div 2, 43, S, CLR_YELLOW, CLR_BLACK);
  S := PeriodName;
  If Period = 5 Then S := S + ' ' + IStr(PenScore[0]) + '-' + IStr(PenScore[1]);
  OutC(83, S, CLR_PALEGRAY, CLR_BLACK);
  { radar et informations }
  Edge(PnX - 1, RY0 - 1, PnX + RW, RY0 + RH, CLR_DARKGRAY, CLR_WHITE);
  If AutoAll <> 0 Then S := 'D' + Chr(130) + 'mo' Else If NetSoc <> 0 Then S := 'En ligne'
  Else If Cup <> 0 Then S := 'Coupe' Else S := 'Amical';
  OutTxt(PnX + 80, RY0, S, CLR_DARKBLUE, CLR_PALEGRAY);
  If (Cup <> 0) And (AutoAll = 0) Then
  Begin
    Case CupRound Of
      0 : S := 'Quarts';
      1 : S := 'Demi-finale';
    Else
      S := 'Finale';
    End;
    OutTxt(PnX + 80, RY0 + 16, S, CLR_DARKBLUE, CLR_PALEGRAY);
  End;
  OutTxt(PnX + 80, RY0 + 36, 'Tactique', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX + 80, RY0 + 52, FormName[Form[NetMe]], CLR_BLACK, CLR_PALEGRAY);
  Case Style[NetMe] Of
    0 : S := 'Offensive';
    1 : S := 'Equilibr' + Chr(130) + 'e';
  Else
    S := 'D' + Chr(130) + 'fensive';
  End;
  OutTxt(PnX + 80, RY0 + 68, S, CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX + 80, RY0 + 86, 'Niveau', CLR_DARKGRAY, CLR_PALEGRAY);
  Case Level Of
    0 : S := 'Facile';
    1 : S := 'Moyen';
  Else
    S := 'Difficile';
  End;
  OutTxt(PnX + 80, RY0 + 102, S, CLR_BLACK, CLR_PALEGRAY);
  { statistiques }
  Y := 234;
  FBar(PnX, Y - 2, PnX + PW - 1, Y + 8 * 16 + 1, CLR_WHITE);
  Edge(PnX, Y - 2, PnX + PW - 1, Y + 8 * 16 + 1, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(PnX + 4, Y, TAbbr[TeamId[0]], CLR_DARKBLUE, CLR_WHITE);
  OutC(Y, 'Statistiques', CLR_DARKBLUE, CLR_WHITE);
  OutR(PnX + PW - 4, Y, TAbbr[TeamId[1]], CLR_DARKBLUE, CLR_WHITE);
  StatRow(Y + 16, Pct(0), 'Possession', Pct(1));
  StatRow(Y + 32, IStr(Shots[0]), 'Tirs', IStr(Shots[1]));
  StatRow(Y + 48, IStr(OnTarget[0]), 'Cadr' + Chr(130) + 's', IStr(OnTarget[1]));
  StatRow(Y + 64, IStr(Corners[0]), 'Corners', IStr(Corners[1]));
  StatRow(Y + 80, IStr(Fouls[0]), 'Fautes', IStr(Fouls[1]));
  StatRow(Y + 96, IStr(Offsides[0]), 'Hors-jeu', IStr(Offsides[1]));
  StatRow(Y + 112, IStr(Yellows[0]) + '/' + IStr(Reds[0]), 'Cartons J/R', IStr(Yellows[1]) + '/' + IStr(Reds[1]));
  { etat de la manette (seulement avec GAMEPAD.DLL : la fenetre a une ligne de plus) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, 368, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, 368, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, 368, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  If (NetSoc <> 0) And (Msg = '') And (NetPh = 0) Then
    OutTxt(8, CH - 19, Copy(NetIdle, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY)
  Else If (NetSoc <> 0) And (NetPh <> 0) Then
    OutTxt(8, CH - 19, 'En ligne contre ' + OppName + ' : le match va commencer...', CLR_BLACK, CLR_PALEGRAY)
  Else
    OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + VW + 1, OY + VH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + VW, OY + VH, CLR_BLACK, CLR_PALEGRAY);
  RenderView;
  RenderRadar;
  RenderSwatches;
  BlitView(Hps);
  BlitRadar(Hps);
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
  PanelDirty := 0; LastPanel := Tick;
End;

Procedure PanelOnly;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  RenderSwatches;
  FBar(PnX, 0, CW - 1, RY0 - 2, CLR_PALEGRAY);
  FBar(PnX + RW + 1, RY0 - 1, CW - 1, CH - 23, CLR_PALEGRAY);
  FBar(PnX - 1, RY0 + RH + 1, PnX + RW + 1, CH - 23, CLR_PALEGRAY);
  DrawPanel;
  BlitRadar(Hps);
  DrawStatus;
  Dummy := WinReleasePS(Hps);
  PanelDirty := 0; LastPanel := Tick;
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ==================================================================== }
{ Minuterie : un pas du match puis une image                           }
{ ==================================================================== }

Procedure NewDemo;
Begin
  MyTeam := Rnd(NTeams);
  Repeat
    OppTeam := Rnd(NTeams);
  Until OppTeam <> MyTeam;
  { /AUTO /COUPE : demonstration d'un match de Coupe (prolongations, tirs au but) }
  Cup := DemoCup;
  CupRound := 0; CupOpp[0] := OppTeam;
  NewMatch;
End;

{ le match avance au temps reel (un pas = 40 ms) : si l'image est lente a
  produire, on fait jusqu'a cinq pas de rattrapage, l'affichage saute des images
  mais le chronometre garde sa cadence }
Procedure PadPoll; Forward;

{ image du match : vue, radar (une fois sur deux), panneau si besoin }
Procedure ShowFrame;
Begin
  UpdateCam;
  RenderView;
  RadarOn := 1 - RadarOn;
  If RadarOn <> 0 Then RenderRadar;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitView(Hps);
  If RadarOn <> 0 Then BlitRadar(Hps);
  Dummy := WinReleasePS(Hps);
  If ((PanelDirty <> 0) And (Tick - LastPanel >= 4)) Or (Tick - LastPanel >= 125) Or (Tick < LastPanel) Then
    PanelOnly;
End;

{ ==================================================================== }
{ Match en ligne : l'hote calcule, l'invite envoie ses commandes        }
{ ==================================================================== }

Procedure NPut16(Ofs, V : LongInt);
Begin
  NetBuf[Ofs] := V And 255; NetBuf[Ofs + 1] := (V Shr 8) And 255;
End;

Function NGet16(Var B : TNetB; Ofs : LongInt) : LongInt;
Begin
  NGet16 := S16(B[Ofs] Or (B[Ofs + 1] Shl 8));
End;


{ fin du match en ligne : resultat au serveur, retour hors ligne ; la
  boite de message est montree a la fin de NetTick }
Procedure NetEnd(Why : String; Oc : LongInt);
Var Me : LongInt;
Begin
  Me := NetMe;
  If NetSoc = 1 Then NetCtx(0);
  If Oc >= 0 Then NetClose(Oc, Score[Me]) Else NetClose(-1, 0);
  Online := 0; NetH := 0;
  NetSoc := 0; Human := 0; Ctl := -1;
  MyTeam := NetSavT[0]; OppTeam := NetSavT[1]; MyForm := NetSavT[2]; MyStyle := NetSavT[3];
  If State <> S_OVER Then
  Begin
    State := S_OVER; Own := -1;
    If Oc = 1 Then
    Begin
      Winner := Me;
      Banner := 'VICTOIRE'; Banner2 := 'par forfait'; BannerC := C_YELLOW; BannerT := 1000000;
    End
    Else
    Begin
      Winner := -1;
      Banner := 'MATCH ARRETE'; Banner2 := ''; BannerC := C_WHITE; BannerT := 1000000;
    End;
  End;
  Msg := Why;
  NetEndMsg := Why;
  PanelDirty := 1;
End;

Procedure NetBad(What : String);
Begin
  NetEnd('Trame incoh' + Chr(130) + 'rente (' + What + ') re' + Chr(135) + 'ue de ' + OppName +
         ' : le match s''arr' + Chr(136) + 'te.', -1);
End;

{ fin normale (coup de sifflet final) }
Procedure NetFinal;
Var Me, Oc : LongInt; S : String;
Begin
  Me := NetMe;
  If Winner = Me Then
  Begin
    Oc := 1; S := 'Vous gagnez !';
  End
  Else If Winner < 0 Then
  Begin
    Oc := 2; S := 'Match nul.';
  End
  Else
  Begin
    Oc := 0; S := 'Vous perdez.';
  End;
  NetEnd('Fin du match en ligne contre ' + OppName + ' : ' + ScoreStr + '. ' + S, Oc);
End;

{ hote : etat du match ('S', 352 octets) }
Procedure NetSendS;
Var P, K, O : LongInt;
Begin
  NetBuf[0] := Ord('S');
  NetBuf[1] := State; NetBuf[2] := Period; NetBuf[3] := RType; NetBuf[4] := RTeam;
  NetBuf[5] := (AimDir + 1) And 255;
  NetBuf[6] := Score[0] And 255; NetBuf[7] := Score[1] And 255;
  NetPut32(8, PerTick);
  NetBuf[12] := MinL(MaxL(BannerT, 0), 255);
  NetBuf[13] := NetSndSeq And 255; NetBuf[14] := NetSndId And 255;
  NetBuf[15] := (CtxCtl[1] + 1) And 255; NetBuf[16] := (Ctl + 1) And 255; NetBuf[17] := (Own + 1) And 255;
  NPut16(18, Bx Div 16); NPut16(20, By Div 16); NPut16(22, Bz Div 16);
  NPut16(24, Bvx); NPut16(26, Bvy); NPut16(28, Bvz);
  NPut16(30, RefX Div 16); NPut16(32, RefY Div 16); NPut16(34, RefVx); NPut16(36, RefVy);
  NetBuf[38] := RefDir And 7; NetBuf[39] := RefPh And 255;
  For K := 0 To 1 Do
  Begin
    NetBuf[40 + K] := Shots[K] And 255; NetBuf[42 + K] := OnTarget[K] And 255;
    NetBuf[44 + K] := Corners[K] And 255; NetBuf[46 + K] := Fouls[K] And 255;
    NetBuf[48 + K] := Yellows[K] And 255; NetBuf[50 + K] := Reds[K] And 255;
    NetBuf[52 + K] := Offsides[K] And 255;
    NetPut32(54 + K * 4, PossT[K]);
    NetBuf[63 + K] := PenScore[K] And 255; NetBuf[65 + K] := PenTaken[K] And 255;
    For O := 0 To 9 Do NetBuf[67 + K * 10 + O] := (PenRes[K, O] + 1) And 255;
  End;
  NetBuf[62] := (Winner + 1) And 255;
  For P := 0 To NP - 1 Do
  Begin
    O := 88 + P * 12;
    NPut16(O, Px[P] Div 16); NPut16(O + 2, Py[P] Div 16); NPut16(O + 4, Vx[P]); NPut16(O + 6, Vy[P]);
    NetBuf[O + 8] := Dir[P] And 7; NetBuf[O + 9] := Phase[P] And 255; NetBuf[O + 10] := Act[P] And 255;
    NetBuf[O + 11] := (Sent[P] And 1) Or ((Yel[P] And 3) Shl 1);
  End;
  NetPut(352);
End;

{ hote : bandeau, barre d'etat et buts ('T'), quand ils changent }
Procedure NetPutS(S : String);
Var J : LongInt;
Begin
  NetBuf[NetTN] := Length(S); Inc(NetTN);
  For J := 1 To Length(S) Do
  Begin
    NetBuf[NetTN] := Ord(S[J]); Inc(NetTN);
  End;
End;

Procedure NetSendT;
Var N, K, G : LongInt;
Begin
  If (Banner = NetBan) And (Banner2 = NetBan2) And (Msg = NetMsgS) And (BannerC = NetBanC) And (NGoals = NetGoals) Then
    Exit;
  NetBan := Banner; NetBan2 := Banner2; NetMsgS := Msg; NetBanC := BannerC; NetGoals := NGoals;
  NetBuf[0] := Ord('T'); NetBuf[1] := BannerC And 255;
  NetTN := 2;
  NetPutS(Banner); NetPutS(Banner2); NetPutS(Msg);
  N := NetTN;
  G := MinL(MaxL(NGoals, 0), 31);
  NetBuf[N] := G; Inc(N);
  For K := 0 To G - 1 Do
  Begin
    NetBuf[N] := GoalMin[K] And 255; NetBuf[N + 1] := GoalNum[K] And 255; NetBuf[N + 2] := GoalTeam[K] And 1;
    N := N + 3;
  End;
  NetPut(N);
End;

{ hote : debut du match (equipe, tactique et style de l'invite recus) }
Procedure NetBegin;
Var P : LongInt;
Begin
  If NetGotH = 0 Then
  Begin
    NetGTeam := (MyTeam + 1) Mod NTeams; NetGForm := 0; NetGStyle := 1;
  End;
  If NetGTeam = MyTeam Then NetGTeam := (MyTeam + 1) Mod NTeams;
  OppTeam := NetGTeam; Cup := 0; AutoAll := 0;
  NewMatch;
  NetPh := 0; NetEndT := 0; NetSTick := 0;
  NetBan := #1; NetGoals := -1;
  NetBuf[0] := Ord('M');
  NetBuf[1] := TeamId[0]; NetBuf[2] := TeamId[1]; NetBuf[3] := Form[0]; NetBuf[4] := Form[1];
  NetBuf[5] := Style[0]; NetBuf[6] := Style[1]; NetBuf[7] := HalfMin; NetBuf[8] := Level; NetBuf[9] := OffsideOn And 1;
  For P := 0 To NP - 1 Do
  Begin
    NetBuf[10 + P] := Skin[P]; NetBuf[32 + P] := Hair[P];
  End;
  NetPut(54);
  Redraw;
End;

{ invite : le match commence ('M') }
Procedure NetGotM(Var B : TNetB; N : LongInt);
Var P, K : LongInt;
Begin
  If (N <> 54) Or (B[1] >= NTeams) Or (B[2] >= NTeams) Or (B[3] >= NForm) Or (B[4] >= NForm) Or (B[5] > 2) Or
     (B[6] > 2) Or (B[8] > 2) Or (B[9] > 1) Or Not (B[7] In [2, 4, 6, 10]) Then
  Begin
    NetBad('d' + Chr(130) + 'but du match');
    Exit;
  End;
  For K := 10 To 53 Do
    If B[K] > 2 Then
    Begin
      NetBad('joueurs');
      Exit;
    End;
  MyTeam := B[1]; OppTeam := B[2]; MyForm := B[3]; MyStyle := B[5];
  HalfMin := B[7]; Level := B[8]; OffsideOn := B[9];
  Cup := 0; AutoAll := 0;
  NewMatch;
  Form[1] := B[4]; Style[1] := B[6];
  SetupPlayers;
  For P := 0 To NP - 1 Do
  Begin
    Skin[P] := B[10 + P]; Hair[P] := B[32 + P];
  End;
  MyTeam := NetSavT[0]; OppTeam := NetSavT[1]; MyForm := NetSavT[2]; MyStyle := NetSavT[3];
  NetPh := 0; NetAge := 0; NetLastSeq := -1; NetSTick := 0;
  Msg := '';
  Redraw;
End;

{ invite : etat du match ('S') }
Procedure NetGotS(Var B : TNetB; N : LongInt);
Var P, O, K, V, Ch : LongInt;
Begin
  If (N <> 352) Or (B[1] > 3) Or (B[2] < 1) Or (B[2] > 5) Or (B[3] > 6) Or (B[4] > 1) Or (B[5] > 8) Or
     (B[15] > NP) Or (B[16] > NP) Or (B[17] > NP) Or (B[38] > 7) Or (B[62] > 2) Then
  Begin
    NetBad('' + Chr(130) + 'tat');
    Exit;
  End;
  For P := 0 To NP - 1 Do
  Begin
    O := 88 + P * 12;
    If (NGet16(B, O) < -200) Or (NGet16(B, O) > WW * 16 + 200) Or (NGet16(B, O + 2) < -200) Or
       (NGet16(B, O + 2) > WH * 16 + 200) Or (B[O + 8] > 7) Or (B[O + 10] > 4) Then
    Begin
      NetBad('joueur');
      Exit;
    End;
  End;
  If (NGet16(B, 18) < -400) Or (NGet16(B, 18) > WW * 16 + 400) Or (NGet16(B, 20) < -400) Or
     (NGet16(B, 20) > WH * 16 + 400) Then
  Begin
    NetBad('ballon');
    Exit;
  End;
  Ch := 0;
  If (State <> B[1]) Or (Period <> B[2]) Or (Score[0] <> B[6]) Or (Score[1] <> B[7]) Then Ch := 1;
  State := B[1]; Period := B[2]; RType := B[3]; RTeam := B[4]; AimDir := B[5] - 1;
  Score[0] := B[6]; Score[1] := B[7];
  PerTick := NetGet32(B, 8);
  If (PerTick < 0) Or (PerTick > 1000000) Then PerTick := 0;
  BannerT := B[12];
  If B[12] = 255 Then BannerT := 1000000;
  If B[13] <> NetLastSeq Then
  Begin
    If (NetLastSeq >= 0) And (B[14] < 16) Then PlaySnd(B[14]);
    NetLastSeq := B[13];
  End;
  Ctl := B[15] - 1; Own := B[17] - 1;
  Bx := NGet16(B, 18) * 16; By := NGet16(B, 20) * 16; Bz := NGet16(B, 22) * 16;
  Bvx := NGet16(B, 24); Bvy := NGet16(B, 26); Bvz := NGet16(B, 28);
  RefX := NGet16(B, 30) * 16; RefY := NGet16(B, 32) * 16; RefVx := NGet16(B, 34); RefVy := NGet16(B, 36);
  RefDir := B[38]; RefPh := B[39];
  For K := 0 To 1 Do
  Begin
    V := B[40 + K] + B[42 + K] + B[44 + K] + B[46 + K] + B[48 + K] + B[50 + K] + B[52 + K];
    If V <> Shots[K] + OnTarget[K] + Corners[K] + Fouls[K] + Yellows[K] + Reds[K] + Offsides[K] Then Ch := 1;
    Shots[K] := B[40 + K]; OnTarget[K] := B[42 + K]; Corners[K] := B[44 + K]; Fouls[K] := B[46 + K];
    Yellows[K] := B[48 + K]; Reds[K] := B[50 + K]; Offsides[K] := B[52 + K];
    PossT[K] := NetGet32(B, 54 + K * 4);
    If (PenScore[K] <> B[63 + K]) Or (PenTaken[K] <> B[65 + K]) Then Ch := 1;
    PenScore[K] := B[63 + K]; PenTaken[K] := B[65 + K];
    For O := 0 To 9 Do PenRes[K, O] := B[67 + K * 10 + O] - 1;
  End;
  Winner := B[62] - 1;
  For P := 0 To NP - 1 Do
  Begin
    O := 88 + P * 12;
    Px[P] := NGet16(B, O) * 16; Py[P] := NGet16(B, O + 2) * 16; Vx[P] := NGet16(B, O + 4); Vy[P] := NGet16(B, O + 6);
    Dir[P] := B[O + 8]; Phase[P] := B[O + 9]; Act[P] := B[O + 10];
    Sent[P] := B[O + 11] And 1; Yel[P] := (B[O + 11] Shr 1) And 3;
  End;
  NetAge := 0;
  If Ch <> 0 Then PanelDirty := 1;
  If State = S_OVER Then NetFinal;
End;

{ invite : bandeau, barre d'etat, buts ('T') }
Procedure NetGotT(Var B : TNetB; N : LongInt);
Var I, K, L : LongInt; S : Array[0..2] Of String;
Begin
  If N < 6 Then Begin NetBad('texte'); Exit; End;
  I := 2;
  For K := 0 To 2 Do
  Begin
    L := B[I]; Inc(I);
    If I + L > N Then Begin NetBad('texte'); Exit; End;
    S[K] := '';
    While L > 0 Do
    Begin
      If (B[I] >= 32) Then S[K] := S[K] + Chr(B[I]);
      Inc(I); Dec(L);
    End;
  End;
  If I >= N Then Begin NetBad('buts'); Exit; End;
  L := B[I]; Inc(I);
  If (L > 31) Or (I + L * 3 > N) Then Begin NetBad('buts'); Exit; End;
  Banner := S[0]; Banner2 := S[1]; Msg := S[2]; BannerC := B[1] And 63;
  NGoals := L;
  For K := 0 To L - 1 Do
  Begin
    GoalMin[K] := B[I]; GoalNum[K] := B[I + 1]; GoalTeam[K] := B[I + 2] And 1;
    I := I + 3;
  End;
  PanelDirty := 1;
End;

{ hote : commandes de l'invite ('I') }
Procedure NetGotI(Var B : TNetB; N : LongInt);
Var K, F : LongInt;
Begin
  If N <> 12 Then Begin NetBad('commandes'); Exit; End;
  For K := 0 To 3 Do CtxKey[1, K] := MinL(B[1 + K], 20);
  F := B[5];
  If (F And 1) <> 0 Then CtxSpace[1] := 2;
  If (F And 2) <> 0 Then CtxX[1] := 2;
  If (F And 4) <> 0 Then
  Begin
    CtxCharg[1] := 2; CtxPow[1] := MinL(B[6], 25);
  End;
  CtxPDX[1] := Clamp(NGet16(B, 7), -1000, 1000); CtxPDY[1] := Clamp(NGet16(B, 9), -1000, 1000);
  CtxPSp[1] := MinL(B[11], 100);
  NetPadT := 12;
  If ((F And 8) <> 0) And (State = S_PLAY) Then
  Begin
    NetCtx(1);
    HumanSwitch(True);
    NetCtx(0);
  End;
End;

{ invite : mes commandes ('I') }
Procedure NetSendI(Force : Boolean);
Var K, F : LongInt;
Begin
  F := 0;
  If SpaceDown = 2 Then Begin F := F Or 1; SpaceDown := 1; End;
  If XDown = 2 Then Begin F := F Or 2; XDown := 1; End;
  If Charging = 2 Then Begin F := F Or 4; Charging := 0; End;
  If NetTab <> 0 Then Begin F := F Or 8; NetTab := 0; End;
  If (F = 0) And Not Force Then Exit;
  NetBuf[0] := Ord('I');
  For K := 0 To 3 Do NetBuf[1 + K] := MinL(MaxL(KeyT[K], 0), 255);
  NetBuf[5] := F; NetBuf[6] := MinL(MaxL(ShootPow, 0), 255);
  If (F And 4) <> 0 Then ShootPow := 0;
  NPut16(7, PadDX); NPut16(9, PadDY); NetBuf[11] := MinL(MaxL(PadSp, 0), 100);
  NetPut(12);
End;

{ trames recues (16 au plus par tic, jamais d'attente) }
Procedure NetRecv;
Var K, T, N : LongInt; B : TNetB;
Begin
  For K := 1 To 16 Do
  Begin
    If NetSoc = 0 Then Exit;
    T := NetNext(B, N);
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetEnd('Connexion au serveur de jeux perdue : le match s''arr' + Chr(136) + 'te.', -1);
      Exit;
    End;
    If T = NET_PEERLEFT Then
    Begin
      If (NetSoc = 1) And (NetPh = 0) And (State = S_OVER) Then Continue;
      NetEnd(OppName + ' a quitt' + Chr(130) + ' le match : vous gagnez par forfait.', 1);
      Exit;
    End;
    If (T <> NET_DATA) Or (N < 1) Then Continue;
    Case Chr(B[0]) Of
      'H' :
        If (NetSoc = 1) And (NetPh = 1) And (N >= 4) Then
        Begin
          If (B[1] < NTeams) Then NetGTeam := B[1] Else NetGTeam := (MyTeam + 1) Mod NTeams;
          If B[2] < NForm Then NetGForm := B[2] Else NetGForm := 0;
          If B[3] < 3 Then NetGStyle := B[3] Else NetGStyle := 1;
          NetGotH := 1;
        End;
      'M' : If (NetSoc = 2) And (NetPh = 1) Then NetGotM(B, N);
      'S' : If (NetSoc = 2) And (NetPh = 0) Then NetGotS(B, N);
      'T' : If (NetSoc = 2) And (NetPh = 0) Then NetGotT(B, N);
      'I' : If (NetSoc = 1) And (NetPh = 0) Then NetGotI(B, N);
      'O' :
        Begin
          NetEnd(OppName + ' abandonne : vous gagnez le match en ligne !', 1);
          Exit;
        End;
    End;
  End;
End;

{ un pas (40 ms) de l'hote }
Procedure NetHostStep;
Var K : LongInt;
Begin
  For K := 0 To 3 Do
    If CtxKey[1, K] > 0 Then Dec(CtxKey[1, K]);
  If NetPadT > 0 Then
  Begin
    Dec(NetPadT);
    If NetPadT = 0 Then CtxPSp[1] := 0;
  End;
  If NetPh = 1 Then
  Begin
    Inc(NetWait);
    If (NetGotH <> 0) Or (NetWait > 125) Then NetBegin;
    Exit;
  End;
  GameStep;
  { fin : l'etat final part encore 2 s, puis le resultat }
  If State = S_OVER Then Inc(NetEndT);
  Inc(NetSTick);
  If (NetSTick And 1) = 0 Then
  Begin
    NetSendT;
    NetSendS;
  End;
  If NetEndT >= 50 Then NetFinal;
End;

{ un pas de l'invite : rien n'est calcule, les objets avancent selon leur
  vitesse en attendant l'etat suivant }
Procedure NetGuestStep;
Var P : LongInt;
Begin
  If NetPh = 1 Then Exit;
  Inc(Tick);
  If (BannerT > 0) And (BannerT < 1000000) Then Dec(BannerT);
  If NetAge < 3 Then
  Begin
    For P := 0 To NP - 1 Do
    Begin
      Px[P] := Px[P] + Vx[P]; Py[P] := Py[P] + Vy[P];
    End;
    Bx := Bx + Bvx; By := By + Bvy;
    If Bz + Bvz > 0 Then Bz := Bz + Bvz;
    RefX := RefX + RefVx; RefY := RefY + RefVy;
  End;
  Inc(NetAge);
  Inc(NetSTick);
  NetSendI((NetSTick And 1) = 0);
End;

Procedure NetTick;
Var K, Now, Steps, N, Cap : LongInt; Show : Boolean; S : String;
Begin
  If NetBusy <> 0 Then Exit;
  NetBusy := 1;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  { le match continue meme si la fenetre n'est pas active ; il n'est alors pas dessine }
  Show := (Modal = 0) And (InDlg = 0) And (MenuUp = 0) And ((Cap = 0) Or (Cap = Client)) And
          (WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  If Not Show Then
  Begin
    WasActive := 0;
    PadSp := 0;
  End
  Else
  Begin
    If WasActive = 0 Then
    Begin
      WasActive := 1;
      Redraw;
    End;
    PadPoll;
  End;
  Paused := 0; PadAsk := 0;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 5 Then Steps := 5;
  NetRecv;
  For N := 1 To Steps Do
  Begin
    If NetSoc = 0 Then Break;
    For K := 0 To 3 Do
      If KeyT[K] > 0 Then Dec(KeyT[K]);
    If SpaceT > 0 Then Dec(SpaceT);
    If XT > 0 Then Dec(XT);
    If EnterT > 0 Then Dec(EnterT);
    If NetSoc = 1 Then NetHostStep Else NetGuestStep;
  End;
  If Show And ((Steps > 0) Or (NetEndMsg <> '')) Then ShowFrame;
  NetBusy := 0;
  If NetEndMsg <> '' Then
  Begin
    S := NetEndMsg;
    NetEndMsg := '';
    PanelOnly;
    Modal := 1;
    Dummy := Ask(S, 'Soccer en ligne', MB_OK Or MB_INFORMATION);
    Modal := 0;
    LastMs := SndNow; AccMs := 0; WasActive := 0;
    Redraw;
  End;
End;

{ Jouer en ligne... }
Procedure NetStart;
Var Ok : Boolean;
Begin
  If NetSoc <> 0 Then Exit;
  AutoAll := 0; Cup := 0; Paused := 0; PadAsk := 0;
  Modal := 1;
  Ok := NetOpen('SOCCER', 'Soccer');
  Modal := 0;
  LastMs := SndNow; AccMs := 0; WasActive := 0;
  If Not Ok Then
  Begin
    Redraw;
    Exit;
  End;
  NetSoc := 1 + NetSlot;
  NetSavT[0] := MyTeam; NetSavT[1] := OppTeam; NetSavT[2] := MyForm; NetSavT[3] := MyStyle;
  NetPh := 1; NetWait := 0; NetGotH := 0; NetLastSeq := -1; NetSndSeq := 0; NetTab := 0; NetSTick := 0;
  NetEndT := 0; NetPadT := 0; NetBusy := 0; NetEndMsg := ''; NetBan := #1; NetGoals := -1;
  Human := NetMe; Ctl := -1;
  SpaceDown := 0; XDown := 0; Charging := 0; ShootPow := 0;
  NetBuf[0] := Ord('H'); NetBuf[1] := MyTeam; NetBuf[2] := MyForm; NetBuf[3] := MyStyle;
  NetPut(4);
  State := S_OVER; Own := -1;
  Banner := 'EN LIGNE'; Banner2 := 'Contre ' + OppName; BannerC := C_YELLOW; BannerT := 1000000;
  Msg := '';
  PanelDirty := 1;
  Redraw;
End;

{ commande qui quitte le match en ligne : demander d'abandonner }
Function LeaveOnline : Boolean;
Var Me, A : LongInt;
Begin
  LeaveOnline := True;
  If NetSoc = 0 Then Exit;
  Inc(InDlg);
  A := Ask('Un match en ligne contre ' + OppName + ' est en cours. L''abandonner (match perdu) ?',
               'Soccer en ligne', MB_YESNO Or MB_QUERY);
  Dec(InDlg);
  If NetSoc = 0 Then Exit;
  If A <> MBID_YES Then
  Begin
    LeaveOnline := False;
    Exit;
  End;
  Me := NetMe;
  NetBuf[0] := Ord('O');
  NetPut(1);
  NetEnd('Match en ligne abandonn' + Chr(130) + '.', 0);
  NetEndMsg := '';
  LastMs := SndNow; AccMs := 0;
  Redraw;
End;

Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt;
Begin
  { en ligne : le match continue pendant une boite de message (il n'est pas dessine) }
  If (NetSoc <> 0) And (Client <> 0) Then
  Begin
    NetTick;
    Exit;
  End;
  If (Modal <> 0) Or (Client = 0) Then Exit;
  { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci : pendant qu'un menu est
    ouvert ou qu'une autre fenetre est active, le match est suspendu et rien n'est dessine hors de
    WM_PAINT ; tout est redessine au retour }
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Or (WinQueryActiveWindow(HWND_DESKTOP) <> Frame) Then
  Begin
    WasActive := 0;
    LastMs := SndNow;
    { manette : vibrations coupees, boutons relus au retour }
    PadQuiet;
    PadSync := 1; PadSp := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := SndNow;
    Redraw;
    Exit;
  End;
  { manette : lue a chaque tic quand le match avance }
  PadPoll;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 5 Then Steps := 5;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do
  Begin
    For K := 0 To 3 Do
      If KeyT[K] > 0 Then Dec(KeyT[K]);
    If SpaceT > 0 Then Dec(SpaceT);
    If XT > 0 Then Dec(XT);
    If EnterT > 0 Then Dec(EnterT);
    GameStep;
    If (AutoAll <> 0) And (State = S_OVER) Then
    Begin
      Inc(DemoT);
      If DemoT > 250 Then NewDemo;
    End;
  End;
  If (Steps = 0) And (Paused = 0) Then Exit;
  ShowFrame;
End;

{ ==================================================================== }
{ Commandes et menus                                                    }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure Marks;
Var K : LongInt;
Begin
  For K := 0 To NTeams - 1 Do
  Begin
    SetMark(CM_TEAM + K, K = MyTeam);
    SetMark(CM_OPP + K, K = OppTeam);
  End;
  For K := 0 To NForm - 1 Do SetMark(CM_FORM + K, K = MyForm);
  For K := 0 To 2 Do SetMark(CM_STYLE + K, K = MyStyle);
  SetMark(CM_DUR + 0, HalfMin = 2); SetMark(CM_DUR + 1, HalfMin = 4);
  SetMark(CM_DUR + 2, HalfMin = 6); SetMark(CM_DUR + 3, HalfMin = 10);
  For K := 0 To 2 Do SetMark(CM_LEVEL + K, K = Level);
  SetMark(CM_OFFSIDE, OffsideOn <> 0);
  SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_FRIENDLY, (Cup = 0) And (AutoAll = 0));
  SetMark(CM_CUP, (Cup <> 0) And (AutoAll = 0));
  SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 2 Do SetMark(CM_SENS1 + K, PadSens = K);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function ModalAsk(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  ModalAsk := Ask(Text, Cap, Fl);
  Modal := 0;
End;

Function ModalBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  ModalBox := LMsgBox(Cap, Fl);
  Modal := 0;
End;

{ match en cours : demander avant de l'abandonner }
Function MayRestart : Boolean;
Begin
  MayRestart := True;
  If (State = S_OVER) Or (AutoAll <> 0) Or (Tick < 50) Or (NoAsk <> 0) Then Exit;
  MayRestart := ModalAsk('Abandonner le match en cours et en commencer un nouveau ?', 'Soccer',
                         MB_YESNO Or MB_QUERY) = MBID_YES;
End;

Procedure CmdNew;
Begin
  If AutoAll <> 0 Then
  Begin
    NewDemo;
    Exit;
  End;
  If Cup <> 0 Then
  Begin
    If CupStatus = 1 Then
    Begin
      Inc(CupRound);
      NewMatch;
    End
    Else If (CupStatus >= 2) Or (State <> S_OVER) And MayRestart Then
    Begin
      If CupStatus >= 2 Then StartCup Else NewMatch;
    End
    Else If State = S_OVER Then StartCup;
    Exit;
  End;
  If MayRestart Then NewMatch;
End;

Procedure ShowStats;
Var K : LongInt; S : String;
Begin
  LClr;
  LAdd(TName[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' + TName[TeamId[1]]);
  If Period = 5 Then LAdd(' (tirs au but ' + IStr(PenScore[0]) + '-' + IStr(PenScore[1]) + ')');
  LAdd(Chr(10) + PeriodName + Chr(10) + Chr(10));
  If NGoals > 0 Then
  Begin
    LAdd('Buts :' + Chr(10));
    For K := 0 To NGoals - 1 Do
    Begin
      S := '  ' + IStr(GoalMin[K]) + Chr(39) + '  ' + TName[TeamId[GoalTeam[K]]];
      If GoalNum[K] > 0 Then S := S + ', n' + Chr(248) + ' ' + IStr(GoalNum[K]) Else S := S + ' (contre son camp)';
      LAdd(S + Chr(10));
    End;
    LAdd(Chr(10));
  End;
  LAdd('Possession : ' + Pct(0) + ' - ' + Pct(1) + Chr(10));
  LAdd('Tirs (cadr' + Chr(130) + 's) : ' + IStr(Shots[0]) + ' (' + IStr(OnTarget[0]) + ') - ' + IStr(Shots[1]) +
       ' (' + IStr(OnTarget[1]) + ')' + Chr(10));
  LAdd('Corners : ' + IStr(Corners[0]) + ' - ' + IStr(Corners[1]) + Chr(10));
  LAdd('Fautes : ' + IStr(Fouls[0]) + ' - ' + IStr(Fouls[1]) + Chr(10));
  LAdd('Hors-jeu : ' + IStr(Offsides[0]) + ' - ' + IStr(Offsides[1]) + Chr(10));
  LAdd('Cartons jaunes : ' + IStr(Yellows[0]) + ' - ' + IStr(Yellows[1]) + Chr(10));
  LAdd('Cartons rouges : ' + IStr(Reds[0]) + ' - ' + IStr(Reds[1]) + Chr(10));
  LAdd(Chr(10) + 'Tactiques : ' + FormName[Form[0]] + ' - ' + FormName[Form[1]]);
  Dummy := ModalBox('Statistiques du match', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Onze joueurs par ' + Chr(130) + 'quipe, deux mi-temps ; on change de c' + Chr(147) + 't' + Chr(130) +
       ' ' + Chr(133) + ' la pause. Il y a but quand le ballon franchit enti' + Chr(138) + 'rement la ligne ' +
       'entre les poteaux, sous la barre.' + Chr(10) + Chr(10));
  LAdd('Touche : relance ' + Chr(133) + ' la main par l''adversaire du dernier joueur ' + Chr(133) +
       ' toucher le ballon. Ligne de but : coup de pied de but, ou corner si un d' + Chr(130) +
       'fenseur l''a touch' + Chr(130) + ' en dernier.' + Chr(10) + Chr(10));
  LAdd('Faute : coup franc direct, penalty dans la surface. Jaune pour une faute grave ; deux jaunes ' +
       'ou un rouge : expulsion. Adversaires ' + Chr(133) + ' 9,15 m (mur).' + Chr(10) + Chr(10));
  LAdd('Hors-jeu (au d' + Chr(130) + 'part de la passe) : dans le camp adverse, devant le ballon et ' +
       'l''avant-dernier adversaire ; coup franc indirect s''il joue le ballon. Jamais sur touche, corner ' +
       'ou coup de pied de but.' + Chr(10) + Chr(10));
  LAdd('Coupe : quart, demie, finale ; ' + Chr(130) + 'galit' + Chr(130) + ' : deux prolongations, puis ' +
       'tirs au but (cinq chacun, puis mort subite).');
  Dummy := ModalBox('Soccer - R' + Chr(138) + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + Chr(138) + 'ches : d' + Chr(130) + 'placer le joueur contr' + Chr(147) + 'l' + Chr(130) +
       ' (triangle jaune ; le plus proche du ballon, ou celui qui l''a). Deux fl' + Chr(138) + 'ches : ' +
       'diagonale.' + Chr(10));
  LAdd('Espace : passe au sol vers le co' + Chr(130) + 'quipier dans la direction du joueur ; sans le ' +
       'ballon : tacle gliss' + Chr(130) + '.' + Chr(10));
  LAdd('X : passe a' + Chr(130) + 'rienne ou centre.' + Chr(10));
  LAdd('Entr' + Chr(130) + 'e : tir (une fl' + Chr(138) + 'che gauche ou droite tenue vise ce c' + Chr(147) +
       't' + Chr(130) + ' du but).' + Chr(10));
  LAdd('Tab : changer de joueur.   P : pause.   F1 : r' + Chr(138) + 'gles.   F2 : nouveau match.   F3 : ' +
       'statistiques.' + Chr(10) + Chr(10));
  LAdd('Coups de pied arr' + Chr(136) + 't' + Chr(130) + 's de votre ' + Chr(130) + 'quipe : les fl' + Chr(138) +
       'ches orientent la fl' + Chr(138) + 'che jaune, puis Espace (passe), X (centre) ou Entr' + Chr(130) +
       'e (tir). ');
  LAdd('Penalty contre vous : tenez une fl' + Chr(138) + 'che (gauche ou droite) au moment du tir pour faire ' +
       'plonger le gardien de ce c' + Chr(147) + 't' + Chr(130) + '.');
  LAdd(Chr(10) + Chr(10) + 'Manette (menu Manette) : stick gauche (vitesse selon l''inclinaison) ou ' +
       'croix : d' + Chr(130) + 'placer, viser ; A : passe ou tacle ; X : passe a' + Chr(130) + 'rienne ; B : ' +
       'tir (tenu : plus fort) ; ');
  LAdd('Y ou LB : changer de joueur ; Menu : pause ; Affichage : nouveau match. Vibrations : buts, ' +
       'tacles, fautes.');
  Dummy := ModalBox('Soccer - Commandes', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Manette : etat, question "Nouveau match ?"                            }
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
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au ' +
         'clavier.');
    Dummy := ModalBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    Dummy := ModalBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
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
  Dummy := ModalBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadPrev := 0; PadShot := 0; PadSp := 0; PadAsk := 0;
End;

{ match commence (une nouvelle partie demande alors confirmation, comme MayRestart) }
Function GameRunning : Boolean;
Begin
  GameRunning := Not ((State = S_OVER) Or (AutoAll <> 0) Or (Tick < 50));
End;

{ Affichage (View/Back) pendant un match : pause et question dans le jeu,
  pour y repondre avec la manette (A ou Affichage : oui ; B ou Menu : non) }
Procedure PadAskNew;
Begin
  If NetSoc <> 0 Then Exit;
  If Paused = 0 Then Paused := 1;
  PadAsk := 1;
  Msg := 'Abandonner le match en cours ? A : oui ; B ou Menu : non.';
  PanelDirty := 1;
  Marks;
End;

Procedure Command(Id : LongInt);
Var K, Old : LongInt;
Begin
  If NetSoc <> 0 Then
  Begin
    { en ligne : pas de pause ; un reglage qui change le match demande d'abandonner }
    If Id = CM_PAUSE Then
    Begin
      Msg := 'Pas de pause en ligne.';
      PanelDirty := 1;
      Exit;
    End;
    If (Id <> CM_RULES) And (Id <> CM_STATS) And (Id <> CM_ABOUT) And (Id <> CM_SOUND) And (Id <> CM_QUIT) And
       (Id <> CM_KEYS) And
       ((Id < CM_PADUSE) Or (Id > CM_PADINFO)) Then
      If Not LeaveOnline Then Exit;
  End;
  Case Id Of
    CM_ONLINE : NetStart;
    CM_NEW : CmdNew;
    CM_PAUSE :
      Begin
        Paused := 1 - Paused;
        If (Paused <> 0) And PadReady Then Msg := 'Pause (P, Menu ou A pour reprendre).'
        Else If Paused <> 0 Then Msg := 'Pause (P pour reprendre).' Else Msg := '';
        If Paused = 0 Then
        Begin
          PadAsk := 0; PadSub := '';
        End;
        PanelDirty := 1;
      End;
    CM_FRIENDLY, CM_CUP :
      If MayRestart Then
      Begin
        AutoAll := 0;
        If Id = CM_CUP Then
        Begin
          Cup := 1;
          StartCup;
        End
        Else
        Begin
          Cup := 0;
          NewMatch;
        End;
      End;
    CM_DEMO :
      If MayRestart Then
      Begin
        AutoAll := 1;
        NewDemo;
      End;
    CM_STATS : ShowStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_TEAM..CM_TEAM + 7 :
      Begin
        MyTeam := Id - CM_TEAM;
        If OppTeam = MyTeam Then OppTeam := (MyTeam + 1) Mod NTeams;
        Marks;
        If (AutoAll = 0) And MayRestart Then
        Begin
          If Cup <> 0 Then StartCup Else NewMatch;
        End;
      End;
    CM_OPP..CM_OPP + 7 :
      Begin
        OppTeam := Id - CM_OPP;
        If OppTeam = MyTeam Then MyTeam := (OppTeam + 1) Mod NTeams;
        Marks;
        If (AutoAll = 0) And (Cup = 0) And MayRestart Then NewMatch;
      End;
    CM_FORM..CM_FORM + 3 :
      Begin
        MyForm := Id - CM_FORM;
        If AutoAll = 0 Then
        Begin
          Form[0] := MyForm;
          SetupPlayers;
        End;
        PanelDirty := 1;
      End;
    CM_STYLE..CM_STYLE + 2 :
      Begin
        MyStyle := Id - CM_STYLE;
        If AutoAll = 0 Then Style[0] := MyStyle;
        PanelDirty := 1;
      End;
    CM_DUR..CM_DUR + 3 :
      Begin
        Old := PerLen;
        Case Id - CM_DUR Of
          0 : HalfMin := 2;
          1 : HalfMin := 4;
          2 : HalfMin := 6;
        Else
          HalfMin := 10;
        End;
        PerLen := HalfMin * 60 * 25;
        If Old > 0 Then PerTick := PerTick * PerLen Div Old;
      End;
    CM_LEVEL..CM_LEVEL + 2 :
      Begin
        Level := Id - CM_LEVEL;
        PanelDirty := 1;
      End;
    CM_OFFSIDE : OffsideOn := 1 - OffsideOn;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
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
        PanelDirty := 1;
      End;
    CM_PADVIB :
      Begin
        If PadVib <> 0 Then PadVib := 0 Else PadVib := 1;
        PadQuiet;
      End;
    CM_SENS1, CM_SENS2, CM_SENS3 : PadSens := Id - CM_SENS1;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
        PanelDirty := 1;
      End;
    CM_PADINFO : PadStatus;
    CM_ABOUT : Dummy := ModalAsk('Soccer pour OS2-Zero (Presentation Manager) : match de soccer ' + Chr(133) +
                                 ' onze contre onze vu de dessus, huit s' + Chr(130) + 'lections, matchs amicaux et ' +
                                 'Coupe avec prolongations et tirs au but.' + Chr(10) +
                                 'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                                 'A propos de Soccer', MB_OK Or MB_INFORMATION);
  End;
  Marks;
End;

{ touches : PM n'envoie pas le relachement ; une touche reste tenue tant que la repetition du clavier arrive }
Procedure Arrow(K : LongInt);
Var J : LongInt;
Begin
  If KeyT[K] > 0 Then KeyT[K] := 6 Else KeyT[K] := 14;
  KeyT[K Xor 1] := 0;
  { la direction perpendiculaire tenue est maintenue (diagonale) }
  For J := 0 To 3 Do
    If (J Shr 1 <> K Shr 1) And (KeyT[J] > 0) And (KeyT[J] < 6) Then KeyT[J] := 6;
End;

Procedure KeySpace;
Begin
  If SpaceT = 0 Then SpaceDown := 2;
  SpaceT := 8;
End;

Procedure KeyX;
Begin
  If XT = 0 Then XDown := 2;
  XT := 8;
End;

Procedure KeyEnter;
Begin
  If EnterT = 0 Then
  Begin
    Charging := 2; ShootPow := 20;
  End;
  EnterT := 8;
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
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_STATS); Exit; End;
      VK_PAUSE : Begin Command(CM_PAUSE); Exit; End;
      VK_LEFT : Begin Arrow(0); Exit; End;
      VK_RIGHT : Begin Arrow(1); Exit; End;
      VK_UP : Begin Arrow(2); Exit; End;
      VK_DOWN : Begin Arrow(3); Exit; End;
      VK_SPACE : Begin KeySpace; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
      VK_TAB :
        Begin
          If NetSoc = 2 Then NetTab := 1
          Else If (State = S_PLAY) And (AutoAll = 0) Then HumanSwitch(True);
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' : KeySpace;
      'X' : KeyX;
      'P' : Command(CM_PAUSE);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
{ ==================================================================== }

Procedure PadPoll;
Var R, B, Nw, Cn, X, Y, Mg, T, Lo, Kx, Ky, D : LongInt;
Begin
  PadSp := 0;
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
    PadConn := Cn; PadShot := 0;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadSub := '';
      If (GpSt[1] And GB_B) <> 0 Then PadShot := -1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
      If Paused <> 0 Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAsk := 0;
      If (State <> S_OVER) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    End;
    PanelDirty := 1;
  End;
  If PadConn = 0 Then
  Begin
    { debranchee pendant le match : pause avec un message }
    If State = S_OVER Then PadPend := 0;
    If PadPend <> 0 Then
    Begin
      PadPend := 0;
      Paused := 1;
      PadSub := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e - rebranchez-la';
      Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e : match en pause (Menu, A ou P : reprendre).';
      PanelDirty := 1;
      Marks;
    End;
    Exit;
  End;
  B := GpSt[1];
  If PadSync <> 0 Then
  Begin
    { retour d'un menu ou d'une autre fenetre : un bouton deja tenu ne compte pas }
    PadSync := 0; PadPrev := B;
    If (B And GB_B) <> 0 Then PadShot := -1 Else PadShot := 0;
  End;
  Nw := B And Not PadPrev;
  PadPrev := B;
  { question "Nouveau match ?" }
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0; Paused := 0; PadSub := ''; Msg := '';
      NoAsk := 1;
      CmdNew;
      NoAsk := 0;
      Marks;
    End
    Else If (Nw And (GB_B Or GB_X Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    If (B And GB_B) <> 0 Then PadShot := -1;
    Exit;
  End;
  { en pause : A ou Menu reprend, Affichage demande un nouveau match }
  If Paused <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then Command(CM_PAUSE)
    Else If (Nw And GB_VIEW) <> 0 Then PadAskNew;
    If (B And GB_B) <> 0 Then PadShot := -1 Else PadShot := 0;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_PAUSE);
    PadShot := 0;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then PadAskNew
    Else
    Begin
      CmdNew;
      Marks;
    End;
    Exit;
  End;
  { deplacement : croix (8 directions, pleine vitesse) ou stick gauche
    (direction libre, zone morte, vitesse selon l'inclinaison) }
  Kx := 0; Ky := 0;
  If (B And GB_LEFT) <> 0 Then Dec(Kx);
  If (B And GB_RIGHT) <> 0 Then Inc(Kx);
  If (B And GB_UP) <> 0 Then Dec(Ky);
  If (B And GB_DOWN) <> 0 Then Inc(Ky);
  If (Kx <> 0) Or (Ky <> 0) Then
  Begin
    D := DirOf(Kx, Ky);
    PadDX := DXv[D]; PadDY := DYv[D]; PadSp := 100;
  End
  Else
  Begin
    { calcul sur des quarts (pas de debordement de X * X + Y * Y) ; LY : haut > 0 }
    X := GpSt[2] Div 4; Y := -(GpSt[3] Div 4);
    Mg := ISqrt(X * X + Y * Y);
    Lo := GP_DZ Div 4;
    If Mg > Lo Then
    Begin
      PadDX := X * 1000 Div Mg; PadDY := Y * 1000 Div Mg;
      T := (Mg - Lo) * 100 Div (8191 - Lo);
      If T > 100 Then T := 100;
      Case PadSens Of
        0 : PadSp := 25 + 75 * T * T Div 10000;
        2 : PadSp := 50 + T;
      Else
        PadSp := 35 + 65 * T Div 100;
      End;
      If PadSp > 100 Then PadSp := 100;
    End;
  End;
  { boutons (a l'appui) : A comme Espace, X comme X, Y ou LB comme Tab }
  If (Nw And GB_A) <> 0 Then SpaceDown := 2;
  If (Nw And GB_X) <> 0 Then XDown := 2;
  If (Nw And (GB_Y Or GB_LB)) <> 0 Then
    If NetSoc = 2 Then NetTab := 1
    Else If (State = S_PLAY) And (AutoAll = 0) Then HumanSwitch(True);
  { B : tir dose, de 50 % (appui bref) a 100 % (tenu 0,8 s : il part seul) }
  If (B And GB_B) <> 0 Then
  Begin
    If PadShot >= 0 Then
    Begin
      Inc(PadShot);
      If PadShot >= 20 Then
      Begin
        Charging := 2; ShootPow := 25; PadShot := -1;
      End
      Else If ((PadShot And 3) = 1) And (AutoAll = 0) And
              (((State = S_PLAY) And (Ctl >= 0) And (Own = Ctl)) Or
               ((State = S_SET) And (RType <> R_THROW) And (RType <> R_KICKOFF))) Then
      Begin
        Msg := 'Tir : puissance ' + IStr(50 + PadShot * 5 Div 2) + ' % (B tenu : plus fort).';
        PanelDirty := 1;
      End;
    End;
  End
  Else
  Begin
    If PadShot > 0 Then
    Begin
      Charging := 2; ShootPow := (50 + PadShot * 5 Div 2) Div 4;
      If Copy(Msg, 1, 15) = 'Tir : puissance' Then
      Begin
        Msg := ''; PanelDirty := 1;
      End;
    End;
    PadShot := 0;
  End;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : If LeaveOnline Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Gabarit des menus                                                     }
{ ==================================================================== }

Var
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MItem(Style_, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If MDepth > 0 Then Inc(MCnt[MDepth - 1]);
  MW(Style_); MW(Attr); MW(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure MCheck(Id : LongInt; On : Boolean; S : String);
Begin
  If On Then MItem(MIS_TEXT, MIA_CHECKED, Id, S) Else MItem(MIS_TEXT, 0, Id, S);
End;

Procedure BuildMenu;
Var K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau match' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MSep;
  MCheck(CM_FRIENDLY, (Cup = 0) And (AutoAll = 0), 'Match ~amical');
  MCheck(CM_CUP, (Cup <> 0) And (AutoAll = 0), '~Coupe (quarts, demies, finale)');
  MCheck(CM_DEMO, AutoAll <> 0, '~D' + Chr(130) + 'monstration');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques du match' + Chr(9) + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 110, '~Votre ' + Chr(130) + 'quipe');
  MenuOpen;
  For K := 0 To NTeams - 1 Do MCheck(CM_TEAM + K, K = MyTeam, '~' + TName[K]);
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 111, '~Adversaire');
  MenuOpen;
  For K := 0 To NTeams - 1 Do MCheck(CM_OPP + K, K = OppTeam, '~' + TName[K]);
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 112, '~Tactique');
  MenuOpen;
  For K := 0 To NForm - 1 Do MCheck(CM_FORM + K, K = MyForm, '~' + FormName[K]);
  MSep;
  MCheck(CM_STYLE + 0, MyStyle = 0, 'Jeu ~offensif');
  MCheck(CM_STYLE + 1, MyStyle = 1, 'Jeu ~' + Chr(130) + 'quilibr' + Chr(130));
  MCheck(CM_STYLE + 2, MyStyle = 2, 'Jeu ~d' + Chr(130) + 'fensif');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MCheck(CM_DUR + 0, HalfMin = 2, 'Mi-temps de ~2 minutes');
  MCheck(CM_DUR + 1, HalfMin = 4, 'Mi-temps de ~4 minutes');
  MCheck(CM_DUR + 2, HalfMin = 6, 'Mi-temps de ~6 minutes');
  MCheck(CM_DUR + 3, HalfMin = 10, 'Mi-temps de 1~0 minutes');
  MSep;
  MCheck(CM_LEVEL + 0, Level = 0, 'Niveau ~facile');
  MCheck(CM_LEVEL + 1, Level = 1, 'Niveau ~moyen');
  MCheck(CM_LEVEL + 2, Level = 2, 'Niveau d~ifficile');
  MSep;
  MCheck(CM_OFFSIDE, OffsideOn <> 0, '~Hors-jeu');
  MCheck(CM_SOUND, SoundOn <> 0, '~Son');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then K := 0 Else K := MIA_DISABLED;
  MItem(MIS_TEXT, K, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, K, CM_PADVIB, '~Vibrations');
  MSep;
  MItem(MIS_TEXT, K, CM_SENS1, 'Sensibilit' + Chr(130) + ' ~lente');
  MItem(MIS_TEXT, K, CM_SENS2, 'Sensibilit' + Chr(130) + ' ~normale');
  MItem(MIS_TEXT, K, CM_SENS3, 'Sensibilit' + Chr(130) + ' ~rapide');
  MSep;
  MItem(MIS_TEXT, K, CM_PAD1, 'Manette ~1');
  MItem(MIS_TEXT, K, CM_PAD2, 'Manette ~2');
  MItem(MIS_TEXT, K, CM_PAD3, 'Manette ~3');
  MItem(MIS_TEXT, K, CM_PAD4, 'Manette ~4');
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes du clavier');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Soccer');
  MenuClose;
  MenuClose;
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
  Fl, Sw_, Sh_, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; Banner := ''; Banner2 := ''; AutoAll := 0; TestMode := 0; Client := 0; Modal := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; Paused := 0;
  MyTeam := 0; OppTeam := 1; MyForm := 0; MyStyle := 1; HalfMin := 4; Level := 1; OffsideOn := 1; Cup := 0;
  CupRound := 0; CupStatus := 0; Human := 0; Ctl := -1; FontH := 0; DemoCup := 0;
  InDlg := 0; Online := 0; NetH := 0; NetMod := 0; NetSoc := 0; NetWas := 0; NetSndSeq := 0; NetTab := 0;
  PadOk := 0; PadUse := 0; PadConn := 0; GpMod := 0; PadSp := 0; RumbleT := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/COUPE' Then DemoCup := 1;
    If Copy(S, 1, 7) = '/DUREE:' Then
    Begin
      Val(Copy(S, 8, 5), Fw, E);
      If (E = 0) And (Fw >= 1) And (Fw <= 45) Then HalfMin := Fw;
    End;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  PadUse := 1; PadVib := 1; PadSens := 1; PadIdx := 0; NoAsk := 0; PadSub := '';
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadSync := 0; PadShot := 0; PadSp := 0;
  PadDX := 0; PadDY := 0; RumbleT := 0; RumbleBig := 0;
  PadLoad;
  If PadOk = 0 Then PadUse := 0
  Else
  Begin
    { manette deja branchee : les messages du premier match la citent }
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
  InitBmi;
  RenderPitch;
  Dummy := WinRegisterClass(Hab, Z('SOCCER'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SOCCER'), Z2('Soccer'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  { avec GAMEPAD.DLL : une ligne de plus sous les statistiques (etat de la manette) }
  If GpMod <> 0 Then Rc[3] := CHWant + 18;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw_ := WinQuerySysValue(HWND_DESKTOP, 20); Sh_ := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw_ - Fw) Div 2; Y := (Sh_ - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh_ - Fh;
  If AutoAll <> 0 Then NewDemo
  Else If DemoCup <> 0 Then
  Begin
    Cup := 1;
    StartCup;
  End
  Else NewMatch;
  Marks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  LastMs := SndNow; AccMs := 0; MenuUp := 0; MenuStale := 0; WasActive := 1;
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
