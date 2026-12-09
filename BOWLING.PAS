{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2011 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BOWLING - jeu de quilles (bowling a 10 quilles) pour le
                Presentation Manager d'OS2-Zero, d'apres le prototype
                BOWLING.PAS du depot 7iles (dossier Jeux du bureau).
}

{ Compilation : OS2PC BOWLING.PAS   (produit BOWLING.EXE)

  Porte du prototype BOWLING.PAS du depot 7iles (Turbo Pascal, mode texte
  40 colonnes) : de 1 a 4 quilleurs donnent leur nom ; la boule monte et
  descend au bout de l'allee et une touche la lance au bon moment ; les
  quilles sont dix caracteres en triangle ; la feuille montre les dix
  carreaux de chaque quilleur dans sa couleur (vert, cyan, rouge,
  magenta). Le jeu garde cet esprit (de 1 a 4 quilleurs nommes, leurs
  couleurs, une jauge qui oscille et qu'on arrete au bon moment) dans une
  fenetre de Presentation Manager a l'apparence d'OS/2 Warp 3 : menus
  deroulants, boite de dialogue des quilleurs, panneau, feuille de
  pointage, barre d'etat.

  Menus : Partie (Nouvelle partie... F2 : boite des quilleurs, nombre de
  1 a 4, nom de chacun et qui lance la boule : Humain, ou l'ordinateur
  Debutant, Moyen, Expert ou Champion ; Rejouer F3 avec les memes
  quilleurs ; Pause ; Statistiques de jeu (GAMESTAT.EXE) ; Quitter),
  Options (Ligne de visee, Camera qui suit la boule, Machine rapide, Son,
  Demonstration), Manette, Aide (Regles du jeu F1, Calcul du pointage,
  Commandes, A propos). La fenetre (624 x 436) tient dans un ecran de
  640 x 480 : l'allee et le panneau sont une image en memoire (palette de
  190 teintes, lisible aussi en 16 couleurs) copiee par GpiDrawBits ; la
  feuille de pointage et la barre d'etat sont dessinees par PM.

  Ce qui est corrige par rapport au prototype :
  - le pointage : la premiere boule d'un carreau ordinaire etait comptee
    deux fois (T_ := T_ + J, puis encore T_ := T_ + J dans l'etat 1), et
    l'automate des primes (etats 0 a 4) ne suivait pas les vraies regles
    des abats et des reserves ;
  - l'abat (X) ne s'affichait jamais : la variable PS n'etait jamais mise
    a vrai, si bien qu'un abat s'inscrivait comme une reserve (/) ;
  - le dixieme carreau (ExtraBalls) dependait de cet automate faux et ne
    donnait pas toujours les boules de prime ;
  - la quille touchee de face restait dans la memoire de l'ecran (Screen)
    et pouvait etre comptee une seconde fois a la deuxieme boule ;
  - seules les quilles en diagonale devant la boule tombaient (aucune
    quille ne pouvait en faire tomber une autre derriere elle) ;
  - "Voulez-vous encore jouer" reprenait la partie sans remettre les
    pointages a zero ; Echap pendant le lancer ne terminait pas la partie.
  Le prototype jouait aux quilles a 10 quilles (pas aux petites quilles a
  5 quilles) : il n'y a donc pas de variante a garder.

  Ce qui s'ajoute (vraies regles du bowling a 10 quilles) : dix carreaux ;
  abat (X : les dix quilles a la premiere boule, prime des deux boules
  suivantes), reserve (/ : les dix quilles en deux boules, prime de la
  boule suivante) ; dixieme carreau a trois boules apres un abat ou une
  reserve ; feuille de pointage comme une vraie feuille (marques des
  boules dans les petites cases, cumul sous chaque carreau, cumul en
  cours a cote du nom) ; "split" (fourchette) signale en rouge ; partie
  parfaite = 300.

  L'allee est vue en perspective par une camera placee derriere le
  quilleur, qui suit la boule jusqu'aux quilles (menu Options) : planches
  d'erable, fleches de visee, ligne de faute, dalots (gouttieres) de chaque
  cote, plaques laterales (kickbacks), fosse, rideau de la machine (avec le
  nom OS2-Zero), allees voisines. Les quilles sont dessinees en 3 D (profil
  reglementaire, deux bandes rouges au cou) a n'importe quelle inclinaison.
  La boule (couleur du quilleur, trois trous qui tournent quand elle roule)
  a son ombre.

  Physique (simple mais credible, en pouces et en secondes, pas fixe de
  1/240 s, sans hasard : un meme lancer donne toujours le meme resultat) :
  - la boule (16 lb, rayon 4,25 po) glisse sur l'huile jusqu'a 23 pieds
    puis prend l'effet (acceleration laterale proportionnelle a l'effet) ;
    si son centre passe le bord de l'allee, elle tombe dans le dalot ;
  - chaque quille (3,5 lb) est une capsule vue de dessus : debout (un
    cercle de 2,38 po), en train de basculer (un segment qui s'allonge
    vers la ou penche la quille) ou couchee (un segment de 15 po qui glisse
    et tourne sur elle-meme) ;
  - les chocs (boule-quille, quille-quille, quille couchee-quille) sont
    des impulsions avec restitution ; le choc pousse la base de la quille
    et la fait pencher selon la hauteur du contact ; une quille penchee
    au-dela de son angle critique (environ 10 degres) tombe (pendule
    inverse), sinon elle oscille et se rassoit ;
  - une quille qui tombe peut en renverser une autre (effet domino), une
    quille projetee rebondit sur les plaques laterales (le "messager" qui
    abat la 7 ou la 10), tombe dans le dalot ou dans la fosse ;
  - une quille compte comme abattue si elle n'est plus debout sur l'aire
    des quilles. Les quilles encore debout (meme deplacees) restent pour
    la deuxieme boule, comme le fait la machine.

  Machine (balai) : apres chaque boule, le rateau descend devant les
  quilles, la table souleve les quilles debout, le rateau balaie les
  quilles abattues dans la fosse, puis la table repose les quilles
  debout ; apres un abat ou en fin de carreau, tout est balaye et la table
  descend un nouveau jeu de dix quilles (Espace ou un clic : passer).

  Le lancer : fleches gauche et droite (ou clic dans le bas de l'allee) :
  position de depart ; fleches haut et bas (ou clic sur la jauge Effet) :
  effet, de 5 vers la gauche a 5 vers la droite ; Espace, Entree ou un
  clic : la jauge de direction se met a osciller, on l'arrete ; puis la
  jauge de puissance (vitesse de 13 a 20 mi/h), on l'arrete et la boule
  part. Echap revient au placement. La ligne de visee (menu Options) montre
  la direction sans l'effet.

  L'ordinateur (quatre niveaux d'adresse : Debutant, Moyen, Expert,
  Champion) choisit sa position et son effet selon son niveau, vise la
  poche 1-3 ou la quille cle de la reserve (les quilles restantes), calcule
  l'angle par integration de la trajectoire et essaie quelques lignes
  voisines avec la vraie physique (sans les afficher, un essai par tic de
  la minuterie) ; puis son geste est imprecis selon son niveau (angle,
  puissance, effet) et il manoeuvre les memes jauges que vous.

  Panneau : quilleur au lancer, carreau et boule, diagramme des quilles
  debout (comme les ecrans des salles de quilles), jauges, record.
  GAMERS.DLL (chargee par DosLoadModule ; le jeu s'en passe) :
  GmGameStart au debut d'une partie avec au moins un quilleur humain,
  GmGameEnd a la fin (pointage du meilleur humain ; gagne s'il a le plus
  haut pointage contre l'ordinateur, ou seul s'il fait 150 et plus ;
  abandon si on quitte), GmAward : trophee d'or pour 200 et plus (ou la
  partie parfaite), d'argent pour 150, de bronze pour 100 ; GmBestScore :
  record affiche. Manette de jeu (GAMEPAD.DLL, menu Manette) : croix ou
  stick gauche : position (gauche, droite) et effet (haut, bas) ; A :
  comme Espace ; B : comme Echap ; Menu : pause ; Affichage : nouvelle
  partie. Sons (MDM.DLL) : roulement de la boule, choc des quilles,
  dalot, machine, abat, reserve, fin de partie (menu Options, Son).

  Le jeu se met en pause pendant les menus, les boites de message et
  quand la fenetre n'est plus active ; P ou Pause : pause.
  Parametres : /SEED:n (hasard de l'ordinateur) ; /AUTO (demonstration :
  l'ordinateur joue pour tous) ; /NOSOUND ; /TEST (essais sans fenetre,
  resultats sur le port serie COM1 : pointage, marques, deroulement des
  carreaux, splits, physique, ordinateur, puis fin du programme).

  Le calcul en virgule flottante masque les exceptions du x87 au demarrage
  (comme FpuQuiet du noyau) et les valeurs sont bornees avant chaque
  conversion en entier. }

Program BOWLING;

{$R-,S-,I-}

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035; WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  BS_PUSHBUTTON = 0; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143; BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_PALEGRAY = 15;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { commandes }
  CM_NEW = 101; CM_AGAIN = 102; CM_PAUSE = 103; CM_STATS = 104; CM_QUIT = 105;
  CM_AIM = 201; CM_CAM = 202; CM_FAST = 203; CM_SOUND = 204; CM_DEMO = 205;
  CM_RULES = 301; CM_KEYS = 302; CM_SCORING = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 12000;

  { fenetre : image (vue + panneau), feuille de pointage, barre d'etat }
  BW = 612; BH = 252; VW = 440; VH = 252; OX = 6; OY = 6;
  PnX = 446; PnW = 166;
  ShX = 6; ShY = 264; ShNameW = 92; ShFrW = 50; ShTenW = 70; ShHdr = 16; ShRow = 32;
  CWant = 624; CHWant = 436;

  { camera : focale (points), hauteur (pouces), ligne d'horizon, centre }
  CamF = 520.0; CamH = 54.0; HorY = 38.0; CamCx = 220.0; CamZ0 = -150.0; CamZ1 = 550.0;

  { allee (pouces) : x vers la droite du quilleur, z de la ligne de faute
    vers les quilles, y vers le haut }
  LaneHW = 20.75; GutX = 30.0; HeadZ = 720.0; RowDz = 10.392; PitZ = 754.2; BackZ = 790.0; KickZ = 700.0;
  MaskZ = 700.0; TabZ = 715.0; SwZ0 = 713.0; SwZ1 = 762.0;
  BallR = 4.25; PinR = 2.38; PinLen = 15.0; PinCom = 5.7;
  MassB = 16.0; MassP = 3.5; Grav = 386.0; PDt = 0.0041666667;
  KTip = 55.0; ThC = 0.17; HookA = 5.5; AngMax = 1.8;
  { emplacements des quilles 1 a 10 (x en dixiemes de pouce, rangee) }
  SpotX : Array[1..10] Of LongInt = (0, -60, 60, -120, 0, 120, -180, -60, 60, 180);
  SpotRow : Array[1..10] Of LongInt = (0, 1, 1, 2, 2, 2, 3, 3, 3, 3);
  { profil de la quille : rayon (centiemes de pouce) tous les 0,5 po de la base au sommet }
  PinRad : Array[0..30] Of LongInt = (102, 132, 155, 175, 192, 206, 218, 227, 234, 238, 237, 233, 225, 212, 195,
                                      174, 150, 127, 108, 97, 92, 93, 99, 108, 117, 124, 127, 125, 113, 88, 40);

  { quilleurs : 0 humain, 1 a 4 ordinateur }
  LvName : Array[0..4] Of String[10] = ('Humain', 'D'#130'butant', 'Moyen', 'Expert', 'Champion');
  { ordinateur, par niveau : erreur d'angle (centiemes de degre), puissance et
    son erreur (%), effet et son erreur, position (po), essais de lignes }
  AiAngE : Array[0..4] Of LongInt = (20, 160, 75, 28, 5);
  AiPowT : Array[0..4] Of LongInt = (70, 45, 60, 70, 72);
  AiPowE : Array[0..4] Of LongInt = (6, 25, 12, 6, 2);
  AiSpinT : Array[0..4] Of LongInt = (3, 0, 2, 3, 4);
  AiSpinE : Array[0..4] Of LongInt = (0, 1, 1, 0, 0);
  AiX0T : Array[0..4] Of LongInt = (9, 2, 6, 9, 10);
  AiNCT : Array[0..4] Of LongInt = (5, 1, 3, 5, 9);
  AiBadT : Array[0..4] Of LongInt = (2, 16, 7, 2, 0);

  { phases du jeu }
  PH_IDLE = 0; PH_AIM = 1; PH_DIR = 2; PH_POW = 3; PH_THINK = 4; PH_AIMOVE = 5; PH_ROLL = 6; PH_RESULT = 7;
  PH_SETTER = 8; PH_CAMBACK = 9; PH_OVER = 10;

Type
  PByte = ^Byte;
  TPin = Record
    X, Z, VX, VZ, TX, TZ, WX, WZ, Phi, Psi, Y, VY : Double;
    St, Rest, Up0, Pad : LongInt;
  End;
  TBall = Record
    X, Z, VX, VZ, Y, VY, Roll, Spin : Double;
    St, Pad : LongInt;
  End;
  TFr = Array[1..10] Of LongInt;

Var
  Seed, TestMode, AutoAll, Dummy : LongInt;
  { quilles : St 0 disparue, 1 debout (ou qui bascule), 2 couchee sur l'aire, 3 dans le dalot, 4 dans la fosse }
  Pn, SvPn : Array[1..10] Of TPin;
  { boule : St 0 en main, 1 sur l'allee, 2 dans le dalot, 3 dans la fosse, 4 disparue }
  Bl, SvBl : TBall;
  EvHit, EvGutter, EvFall : LongInt;
  SimT, HitT : Double;
  { partie }
  NPl, CurP, CurF, CurB, GameOn : LongInt;
  PlName : Array[0..3] Of String[12];
  PlKind, PlSpin : Array[0..3] Of LongInt;
  PlX0 : Array[0..3] Of Double;
  Rolls, Splits : Array[0..3, 0..23] Of LongInt;
  NR, Streak : Array[0..3] Of LongInt;
  RackFull : LongInt;
  { ordinateur }
  AiLv, AiSpin, AiCand, AiNCand, AiBestK, AiBestI : LongInt;
  AiX0, AiSp, AiPow, AiXt, AiZt, AiBestA, AiAng, AiPw : Double;
  AiAngs : Array[0..8] Of Double;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure Log(S : String); Forward;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function AbsF(V : Double) : Double;
Begin
  If V < 0 Then AbsF := -V Else AbsF := V;
End;

Function ClampF(V, A, B : Double) : Double;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  ClampF := V;
End;

{ partie entiere bornee (aucune conversion hors des LongInt) }
Function TrI(V : Double) : LongInt;
Begin
  If V > 1.0E9 Then V := 1.0E9;
  If V < -1.0E9 Then V := -1.0E9;
  TrI := Trunc(V);
End;

Function RnI(V : Double) : LongInt;
Begin
  If V > 1.0E9 Then V := 1.0E9;
  If V < -1.0E9 Then V := -1.0E9;
  RnI := Round(V);
End;

Function SqrtF(V : Double) : Double;
Begin
  If V <= 0 Then SqrtF := 0 Else SqrtF := Sqrt(V);
End;

Function ATan2(Y, X : Double) : Double;
Begin
  If X > 0 Then ATan2 := ArcTan(Y / X)
  Else If X < 0 Then
  Begin
    If Y >= 0 Then ATan2 := ArcTan(Y / X) + Pi Else ATan2 := ArcTan(Y / X) - Pi;
  End
  Else If Y > 0 Then ATan2 := Pi / 2
  Else If Y < 0 Then ATan2 := -Pi / 2
  Else ATan2 := 0;
End;

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

Function RndF : Double;
Begin
  RndF := Rnd(1000000) / 1000000.0;
End;

{ ==================================================================== }
{ Pointage                                                              }
{ ==================================================================== }

{ cumuls des carreaux du quilleur P (Cum[f] = -1 : pas encore connu) et
  indice de la premiere boule de chaque carreau (FSt[f] = -1 : pas joue) }
Procedure CalcFrames(P : LongInt; Var Cum, FSt : TFr);
Var F, I, T, N, Ok : LongInt;
Begin
  For F := 1 To 10 Do
  Begin
    Cum[F] := -1; FSt[F] := -1;
  End;
  I := 0; T := 0; N := NR[P]; Ok := 1;
  For F := 1 To 10 Do
  Begin
    If I >= N Then Exit;
    FSt[F] := I;
    If F < 10 Then
    Begin
      If Rolls[P, I] = 10 Then
      Begin
        If (Ok <> 0) And (I + 2 < N) Then
        Begin
          T := T + 10 + Rolls[P, I + 1] + Rolls[P, I + 2];
          Cum[F] := T;
        End
        Else Ok := 0;
        I := I + 1;
      End
      Else
      Begin
        If I + 1 >= N Then Exit;
        If Rolls[P, I] + Rolls[P, I + 1] = 10 Then
        Begin
          If (Ok <> 0) And (I + 2 < N) Then
          Begin
            T := T + 10 + Rolls[P, I + 2];
            Cum[F] := T;
          End
          Else Ok := 0;
        End
        Else If Ok <> 0 Then
        Begin
          T := T + Rolls[P, I] + Rolls[P, I + 1];
          Cum[F] := T;
        End;
        I := I + 2;
      End;
    End
    Else If (I + 1 < N) And (Ok <> 0) Then
    Begin
      { dixieme carreau : trois boules apres un abat ou une reserve }
      If (Rolls[P, I] = 10) Or (Rolls[P, I] + Rolls[P, I + 1] = 10) Then
      Begin
        If I + 2 < N Then
        Begin
          T := T + Rolls[P, I] + Rolls[P, I + 1] + Rolls[P, I + 2];
          Cum[F] := T;
        End;
      End
      Else
      Begin
        T := T + Rolls[P, I] + Rolls[P, I + 1];
        Cum[F] := T;
      End;
    End;
  End;
End;

{ pointage connu (dernier cumul calcule) }
Function TotalOf(P : LongInt) : LongInt;
Var Cum, FSt : TFr; F, T : LongInt;
Begin
  CalcFrames(P, Cum, FSt);
  T := 0;
  For F := 1 To 10 Do If Cum[F] >= 0 Then T := Cum[F];
  TotalOf := T;
End;

Function Digit(V : LongInt) : String;
Begin
  If V <= 0 Then Digit := '-' Else Digit := Chr(48 + V);
End;

{ marques des boules du carreau F (M0 : premiere case, M1 : petite case,
  M2 : troisieme case du dixieme) }
Procedure FrameMarks(P, F : LongInt; Var M0, M1, M2 : String);
Var Cum, FSt : TFr; S, N, A, B, C : LongInt;
Begin
  M0 := ''; M1 := ''; M2 := '';
  CalcFrames(P, Cum, FSt);
  S := FSt[F];
  If S < 0 Then Exit;
  N := NR[P];
  A := Rolls[P, S];
  If F < 10 Then
  Begin
    If A = 10 Then
    Begin
      M1 := 'X';
      Exit;
    End;
    M0 := Digit(A);
    If S + 1 < N Then
    Begin
      B := Rolls[P, S + 1];
      If A + B = 10 Then M1 := '/' Else M1 := Digit(B);
    End;
    Exit;
  End;
  If A = 10 Then M0 := 'X' Else M0 := Digit(A);
  If S + 1 >= N Then Exit;
  B := Rolls[P, S + 1];
  If A = 10 Then
  Begin
    If B = 10 Then M1 := 'X' Else M1 := Digit(B);
  End
  Else If A + B = 10 Then M1 := '/'
  Else M1 := Digit(B);
  If S + 2 >= N Then Exit;
  C := Rolls[P, S + 2];
  If (A = 10) And (B < 10) Then
  Begin
    If B + C = 10 Then M2 := '/' Else M2 := Digit(C);
  End
  Else If C = 10 Then M2 := 'X'
  Else M2 := Digit(C);
End;

{ apres la boule B du carreau F (First : quilles de la premiere boule du
  carreau, K : de cette boule) : 0 meme carreau avec les quilles restantes,
  1 meme carreau avec un nouveau jeu de quilles, 2 carreau termine }
Function NextBall(F, B, First, K : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 2;
  If F < 10 Then
  Begin
    If (B = 1) And (K < 10) Then R := 0;
  End
  Else
    Case B Of
      1 : If K = 10 Then R := 1 Else R := 0;
      2 :
        If First = 10 Then
        Begin
          If K = 10 Then R := 1 Else R := 0;
        End
        Else If First + K = 10 Then R := 1;
    End;
  NextBall := R;
End;

{ remise a zero de la partie (les quilleurs restent) }
Procedure ResetScores;
Var P, K : LongInt;
Begin
  For P := 0 To 3 Do
  Begin
    NR[P] := 0; Streak[P] := 0;
    For K := 0 To 23 Do
    Begin
      Rolls[P, K] := 0; Splits[P, K] := 0;
    End;
  End;
  CurP := 0; CurF := 1; CurB := 1; GameOn := 1;
End;

{ enregistre une boule de K quilles ; Kind : 1 relever les quilles debout,
  2 nouveau jeu de dix quilles ; rend 1 quand la partie est finie }
Function AfterThrow(K : LongInt; Var Kind : LongInt) : LongInt;
Var R, First : LongInt;
Begin
  AfterThrow := 0;
  If CurB = 1 Then First := K Else First := Rolls[CurP, NR[CurP] - (CurB - 1)];
  If NR[CurP] < 23 Then
  Begin
    Rolls[CurP, NR[CurP]] := K;
    Inc(NR[CurP]);
  End;
  R := NextBall(CurF, CurB, First, K);
  If R = 2 Then
  Begin
    Kind := 2;
    Inc(CurP); CurB := 1;
    If CurP >= NPl Then
    Begin
      CurP := 0;
      Inc(CurF);
    End;
    If CurF > 10 Then
    Begin
      GameOn := 0;
      AfterThrow := 1;
    End;
  End
  Else
  Begin
    Inc(CurB);
    If R = 1 Then Kind := 2 Else Kind := 1;
  End;
End;

{ split : la quille 1 est tombee et les quilles debout forment au moins
  deux groupes separes (Mask : bit k-1 = quille k debout) ; deux quilles
  voisines, ou l'une cachee juste derriere l'autre (2-8, 3-9 : le
  "dormeur"), sont dans le meme groupe }
Function IsSplit(Mask : LongInt) : Boolean;
Var Seen, Todo, K, J, N, Grp : LongInt; Dx, Dz : Double;
Begin
  IsSplit := False;
  If (Mask And 1) <> 0 Then Exit;
  N := 0;
  For K := 1 To 10 Do If (Mask And (1 Shl (K - 1))) <> 0 Then Inc(N);
  If N < 2 Then Exit;
  Seen := 0; Grp := 0;
  For K := 1 To 10 Do
    If ((Mask And (1 Shl (K - 1))) <> 0) And ((Seen And (1 Shl (K - 1))) = 0) Then
    Begin
      Inc(Grp);
      Seen := Seen Or (1 Shl (K - 1));
      Todo := 1 Shl (K - 1);
      While Todo <> 0 Do
      Begin
        J := 1;
        While (Todo And (1 Shl (J - 1))) = 0 Do Inc(J);
        Todo := Todo And Not (1 Shl (J - 1));
        For N := 1 To 10 Do
          If ((Mask And (1 Shl (N - 1))) <> 0) And ((Seen And (1 Shl (N - 1))) = 0) Then
          Begin
            Dx := (SpotX[N] - SpotX[J]) / 10.0; Dz := (SpotRow[N] - SpotRow[J]) * RowDz;
            If (Dx * Dx + Dz * Dz < 12.5 * 12.5) Or ((SpotX[N] = SpotX[J]) And (Abs(SpotRow[N] - SpotRow[J]) = 2)) Then
            Begin
              Seen := Seen Or (1 Shl (N - 1));
              Todo := Todo Or (1 Shl (N - 1));
            End;
          End;
      End;
    End;
  IsSplit := Grp >= 2;
End;

{ ==================================================================== }
{ Physique                                                              }
{ ==================================================================== }

Procedure RackPins;
Var K : LongInt;
Begin
  FillChar(Pn, SizeOf(Pn), 0);
  For K := 1 To 10 Do
  Begin
    Pn[K].X := SpotX[K] / 10.0;
    Pn[K].Z := HeadZ + SpotRow[K] * RowDz;
    Pn[K].St := 1; Pn[K].Rest := 1; Pn[K].Up0 := 1;
  End;
  RackFull := 1;
End;

{ quille encore debout sur l'aire des quilles }
Function IsUp(K : LongInt) : Boolean;
Begin
  IsUp := (Pn[K].St = 1) And (Pn[K].Z >= HeadZ - 4) And (Pn[K].Z <= PitZ) And (AbsF(Pn[K].X) <= LaneHW + 0.8);
End;

Function UpMask : LongInt;
Var K, M : LongInt;
Begin
  M := 0;
  For K := 1 To 10 Do If IsUp(K) Then M := M Or (1 Shl (K - 1));
  UpMask := M;
End;

Function UpCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To 10 Do If IsUp(K) Then Inc(N);
  UpCount := N;
End;

{ quilles abattues par la boule : debout au lancer et plus debout maintenant }
Function CountDown : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To 10 Do If (Pn[K].Up0 <> 0) And Not IsUp(K) Then Inc(N);
  CountDown := N;
End;

Function PowSpeed(P : Double) : Double;
Begin
  PowSpeed := 230 + 130 * ClampF(P, 0, 1);
End;

Procedure Throw(X0, AngD, Sp, Spin : Double);
Var A : Double; K : LongInt;
Begin
  A := AngD * Pi / 180;
  Bl.X := X0; Bl.Z := 0; Bl.VX := Sp * Sin(A); Bl.VZ := Sp * Cos(A); Bl.Y := BallR; Bl.VY := 0;
  Bl.Roll := 0; Bl.Spin := Spin; Bl.St := 1;
  RackFull := 1;
  For K := 1 To 10 Do
  Begin
    If IsUp(K) Then Pn[K].Up0 := 1 Else Pn[K].Up0 := 0;
    If (Pn[K].Up0 = 0) Or (AbsF(Pn[K].X - SpotX[K] / 10.0) > 0.01) Then RackFull := 0;
  End;
  SimT := 0; HitT := -1; EvHit := 0; EvGutter := 0; EvFall := 0;
End;

{ effet : nul sur l'huile (23 premiers pieds), complet a partir de 37 pieds }
Function HookRamp(Z : Double) : Double;
Begin
  If Z < 280 Then HookRamp := 0
  Else If Z > 440 Then HookRamp := 1
  Else HookRamp := (Z - 280) / 160;
End;

Procedure BallStep(Dt : Double);
Var Sp : Double;
Begin
  Case Bl.St Of
    1 :
      Begin
        Bl.VX := Bl.VX - Bl.Spin * HookA * HookRamp(Bl.Z) * Dt;
        Bl.X := Bl.X + Bl.VX * Dt; Bl.Z := Bl.Z + Bl.VZ * Dt;
        If Bl.VZ < 60 Then Bl.VZ := 60;
        If ((Bl.X > LaneHW) Or (Bl.X < -LaneHW)) And (Bl.Z < PitZ) Then
        Begin
          Bl.St := 2;
          If HitT < 0 Then EvGutter := 1;
          If Bl.X > 0 Then Bl.X := LaneHW + 4.4 Else Bl.X := -LaneHW - 4.4;
          Bl.VX := 0; Bl.Y := 2.6;
        End;
        If Bl.Z >= PitZ Then Bl.St := 3;
      End;
    2 :
      Begin
        Bl.Z := Bl.Z + Bl.VZ * Dt;
        If Bl.Z >= PitZ Then Bl.St := 3;
      End;
    3 :
      Begin
        Bl.VY := Bl.VY - Grav * Dt; Bl.Y := Bl.Y + Bl.VY * Dt;
        Bl.X := Bl.X + Bl.VX * Dt; Bl.Z := Bl.Z + Bl.VZ * Dt;
        If Bl.Z > BackZ - BallR Then
        Begin
          Bl.Z := BackZ - BallR; Bl.VZ := -0.15 * Bl.VZ; Bl.VX := Bl.VX * 0.5;
        End;
        If Bl.Y < -12 Then Bl.St := 4;
      End;
  End;
  If (Bl.St >= 1) And (Bl.St <= 3) Then
  Begin
    Sp := SqrtF(Bl.VX * Bl.VX + Bl.VZ * Bl.VZ);
    Bl.Roll := Bl.Roll + Sp * Dt / BallR;
    If Bl.Roll > 1000 Then Bl.Roll := Bl.Roll - 2 * Pi * 150;
  End;
End;

{ frottement : la vitesse diminue de A }
Procedure Slide(K : LongInt; A : Double);
Var Sp : Double;
Begin
  Sp := SqrtF(Pn[K].VX * Pn[K].VX + Pn[K].VZ * Pn[K].VZ);
  If Sp <= A Then
  Begin
    Pn[K].VX := 0; Pn[K].VZ := 0;
  End
  Else
  Begin
    Pn[K].VX := Pn[K].VX * (Sp - A) / Sp; Pn[K].VZ := Pn[K].VZ * (Sp - A) / Sp;
  End;
End;

Procedure ToGutter(K : LongInt; Cx : Double);
Begin
  Pn[K].St := 3; Pn[K].Rest := 0;
  If Cx > 0 Then Pn[K].X := LaneHW + 4.6 Else Pn[K].X := -LaneHW - 4.6;
  If Pn[K].VZ >= 0 Then Pn[K].Phi := Pi / 2 Else Pn[K].Phi := -Pi / 2;
  Pn[K].VX := 0; Pn[K].Psi := 0; Pn[K].Y := 0; Pn[K].VY := 0;
  Inc(EvFall);
End;

Procedure ToPit(K : LongInt);
Begin
  Pn[K].St := 4; Pn[K].Rest := 0;
  If Pn[K].VY > 0 Then Pn[K].VY := 0;
  Inc(EvFall);
End;

Procedure PinStep(K : LongInt; Dt : Double);
Var Th, Ux, Uz, Ac, Wr, Wtx, Wtz, F, Ox, Oz, Th2, Cx, Cz, Co, Si, Ex, Ez : Double; E : LongInt;
Begin
  If Pn[K].St = 0 Then Exit;
  { petit saut (quille frappee fort) }
  If (Pn[K].St <= 3) And ((Pn[K].Y > 0) Or (Pn[K].VY <> 0)) Then
  Begin
    Pn[K].VY := Pn[K].VY - Grav * Dt;
    Pn[K].Y := Pn[K].Y + Pn[K].VY * Dt;
    If Pn[K].Y <= 0 Then
    Begin
      Pn[K].Y := 0;
      If Pn[K].VY < -30 Then Pn[K].VY := -0.3 * Pn[K].VY Else Pn[K].VY := 0;
    End;
  End;
  Case Pn[K].St Of
    1 :
      Begin
        If Pn[K].Rest <> 0 Then Exit;
        Slide(K, 90 * Dt);
        If (Pn[K].Z < 450) And (Pn[K].VZ < 0) Then Pn[K].VZ := 0;
        Pn[K].X := Pn[K].X + Pn[K].VX * Dt; Pn[K].Z := Pn[K].Z + Pn[K].VZ * Dt;
        Th := SqrtF(Pn[K].TX * Pn[K].TX + Pn[K].TZ * Pn[K].TZ);
        Ux := 0; Uz := 0;
        If Th > 1.0E-5 Then
        Begin
          Ux := Pn[K].TX / Th; Uz := Pn[K].TZ / Th;
        End
        Else
        Begin
          Wr := SqrtF(Pn[K].WX * Pn[K].WX + Pn[K].WZ * Pn[K].WZ);
          If Wr > 1.0E-5 Then
          Begin
            Ux := Pn[K].WX / Wr; Uz := Pn[K].WZ / Wr;
          End;
        End;
        If (Ux <> 0) Or (Uz <> 0) Then
        Begin
          { pendule inverse : la quille repose sur le bord de sa base }
          Ac := KTip * Sin(Th - ThC);
          Wr := Pn[K].WX * Ux + Pn[K].WZ * Uz;
          Wtx := Pn[K].WX - Wr * Ux; Wtz := Pn[K].WZ - Wr * Uz;
          F := 1 - 8 * Dt;
          Wtx := Wtx * F; Wtz := Wtz * F;
          Wr := Wr + Ac * Dt;
          Pn[K].WX := Wr * Ux + Wtx; Pn[K].WZ := Wr * Uz + Wtz;
          Ox := Pn[K].TX; Oz := Pn[K].TZ;
          Pn[K].TX := Pn[K].TX + Pn[K].WX * Dt; Pn[K].TZ := Pn[K].TZ + Pn[K].WZ * Dt;
          { passage a la verticale : elle retombe sur l'autre bord (perte d'energie) }
          If (Th > 1.0E-5) And (Pn[K].TX * Ox + Pn[K].TZ * Oz < 0) Then
          Begin
            Pn[K].WX := Pn[K].WX * 0.55; Pn[K].WZ := Pn[K].WZ * 0.55;
          End;
          Th2 := SqrtF(Pn[K].TX * Pn[K].TX + Pn[K].TZ * Pn[K].TZ);
          If Th2 >= Pi / 2 - 0.05 Then
          Begin
            { elle tombe et se couche }
            Pn[K].St := 2; Pn[K].Rest := 0;
            Pn[K].Phi := ATan2(Pn[K].TZ, Pn[K].TX);
            Pn[K].Psi := ClampF((Wtz * Ux - Wtx * Uz) * 0.6, -6, 6);
            Pn[K].VX := Pn[K].VX * 0.75; Pn[K].VZ := Pn[K].VZ * 0.75;
            If Pn[K].VY = 0 Then Pn[K].VY := 22;
            Inc(EvFall);
          End
          Else If (Th2 < 0.006) And (AbsF(Pn[K].WX) + AbsF(Pn[K].WZ) < 0.15) And
                  (AbsF(Pn[K].VX) + AbsF(Pn[K].VZ) < 1.0) Then
          Begin
            Pn[K].TX := 0; Pn[K].TZ := 0; Pn[K].WX := 0; Pn[K].WZ := 0; Pn[K].VX := 0; Pn[K].VZ := 0;
            If Pn[K].Y = 0 Then Pn[K].Rest := 1;
          End;
        End
        Else If (AbsF(Pn[K].VX) + AbsF(Pn[K].VZ) < 1.0) And (Pn[K].Y = 0) Then
        Begin
          Pn[K].VX := 0; Pn[K].VZ := 0; Pn[K].Rest := 1;
        End;
        If Pn[K].St = 1 Then
        Begin
          If (AbsF(Pn[K].X) > LaneHW + 0.8) And (Pn[K].Z < PitZ) Then ToGutter(K, Pn[K].X)
          Else If Pn[K].Z > PitZ + 0.5 Then ToPit(K);
        End;
      End;
    2 :
      Begin
        If Pn[K].Rest <> 0 Then Exit;
        Slide(K, 80 * Dt);
        If (Pn[K].Z < 450) And (Pn[K].VZ < 0) Then Pn[K].VZ := 0;
        If AbsF(Pn[K].Psi) < 5 * Dt Then Pn[K].Psi := 0
        Else If Pn[K].Psi > 0 Then Pn[K].Psi := Pn[K].Psi - 5 * Dt
        Else Pn[K].Psi := Pn[K].Psi + 5 * Dt;
        { rotation autour du centre de gravite }
        Co := Cos(Pn[K].Phi); Si := Sin(Pn[K].Phi);
        Cx := Pn[K].X + PinCom * Co + Pn[K].VX * Dt; Cz := Pn[K].Z + PinCom * Si + Pn[K].VZ * Dt;
        Pn[K].Phi := Pn[K].Phi + Pn[K].Psi * Dt;
        If Pn[K].Phi > Pi Then Pn[K].Phi := Pn[K].Phi - 2 * Pi;
        If Pn[K].Phi < -Pi Then Pn[K].Phi := Pn[K].Phi + 2 * Pi;
        Co := Cos(Pn[K].Phi); Si := Sin(Pn[K].Phi);
        Pn[K].X := Cx - PinCom * Co; Pn[K].Z := Cz - PinCom * Si;
        { plaques laterales et rideau du fond : rebond des deux bouts }
        For E := 0 To 1 Do
        Begin
          Ex := Pn[K].X + E * PinLen * Co; Ez := Pn[K].Z + E * PinLen * Si;
          If (Ez > KickZ) And (AbsF(Ex) > GutX - 1.2) Then
          Begin
            If Ex > 0 Then
            Begin
              Pn[K].X := Pn[K].X - (Ex - (GutX - 1.2));
              If Pn[K].VX > 0 Then Pn[K].VX := -0.45 * Pn[K].VX;
            End
            Else
            Begin
              Pn[K].X := Pn[K].X - (Ex + (GutX - 1.2));
              If Pn[K].VX < 0 Then Pn[K].VX := -0.45 * Pn[K].VX;
            End;
            Pn[K].Psi := Pn[K].Psi * 0.7;
          End;
          If Ez > BackZ - 1.5 Then
          Begin
            Pn[K].Z := Pn[K].Z - (Ez - (BackZ - 1.5));
            If Pn[K].VZ > 0 Then Pn[K].VZ := -0.2 * Pn[K].VZ;
          End;
        End;
        Cx := Pn[K].X + PinCom * Co; Cz := Pn[K].Z + PinCom * Si;
        If (AbsF(Pn[K].VX) + AbsF(Pn[K].VZ) < 1.5) And (AbsF(Pn[K].Psi) < 0.3) And (Pn[K].Y = 0) Then
        Begin
          Pn[K].VX := 0; Pn[K].VZ := 0; Pn[K].Psi := 0; Pn[K].Rest := 1;
        End;
        If (AbsF(Cx) > LaneHW + 1.0) And (Cz < PitZ - 2) Then ToGutter(K, Cx)
        Else If Cz > PitZ + 1.0 Then ToPit(K);
      End;
    3 :
      Begin
        Pn[K].Z := Pn[K].Z + Pn[K].VZ * Dt;
        If (AbsF(Pn[K].VZ) < 200 * Dt) Or (Pn[K].Z < 450) Then Pn[K].VZ := 0
        Else If Pn[K].VZ > 0 Then Pn[K].VZ := Pn[K].VZ - 200 * Dt
        Else Pn[K].VZ := Pn[K].VZ + 200 * Dt;
        If Pn[K].Z + PinCom > PitZ Then ToPit(K);
      End;
    4 :
      Begin
        Pn[K].VY := Pn[K].VY - Grav * Dt; Pn[K].Y := Pn[K].Y + Pn[K].VY * Dt;
        Pn[K].X := Pn[K].X + Pn[K].VX * Dt * 0.5; Pn[K].Z := Pn[K].Z + Pn[K].VZ * Dt * 0.5;
        If Pn[K].Z > BackZ - 4 Then
        Begin
          Pn[K].Z := BackZ - 4;
          Pn[K].VZ := -0.2 * Pn[K].VZ;
        End;
        If Pn[K].Y < -16 Then Pn[K].St := 0;
      End;
  End;
End;

{ capsule d'un corps (0 : la boule ; 1 a 10 : les quilles) : segment A-E,
  rayon R ; Ca : cosinus de l'inclinaison (hauteur des points de l'axe) }
Procedure Geom(I : LongInt; Var Ax, Az, Ex, Ez, R, Ca : Double);
Var Th, L : Double;
Begin
  If I = 0 Then
  Begin
    Ax := Bl.X; Az := Bl.Z; Ex := Ax; Ez := Az; R := BallR; Ca := 1;
    Exit;
  End;
  Ax := Pn[I].X; Az := Pn[I].Z;
  If Pn[I].St = 2 Then
  Begin
    Ex := Ax + PinLen * Cos(Pn[I].Phi); Ez := Az + PinLen * Sin(Pn[I].Phi); R := 2.0; Ca := 0;
    Exit;
  End;
  Th := SqrtF(Pn[I].TX * Pn[I].TX + Pn[I].TZ * Pn[I].TZ);
  If Th < 0.02 Then
  Begin
    Ex := Ax; Ez := Az; R := PinR; Ca := 1;
  End
  Else
  Begin
    L := PinLen * Sin(Th);
    Ex := Ax + Pn[I].TX / Th * L; Ez := Az + Pn[I].TZ / Th * L; R := 2.1; Ca := Cos(Th);
  End;
End;

{ boite englobante (centre, rayon) pour eliminer vite les paires eloignees }
Procedure Bound(I : LongInt; Var Cx, Cz, Rr : Double);
Var Ax, Az, Ex, Ez, R, Ca : Double;
Begin
  Geom(I, Ax, Az, Ex, Ez, R, Ca);
  Cx := (Ax + Ex) / 2; Cz := (Az + Ez) / 2;
  Rr := SqrtF((Ex - Ax) * (Ex - Ax) + (Ez - Az) * (Ez - Az)) / 2 + R + 0.5;
End;

{ hauteur du point de contact (parametre T sur l'axe) }
Function HcOf(I : LongInt; T, Ca : Double) : Double;
Begin
  If I = 0 Then HcOf := 4.5
  Else If Pn[I].St = 2 Then HcOf := 2.2
  Else If Ca > 0.9998 Then HcOf := 4.5
  Else HcOf := ClampF(PinLen * T * Ca, 1.5, 12);
End;

{ vitesse du point de contact C (parametre T) du corps I }
Procedure VelAt(I : LongInt; T, Ca, Cx, Cz : Double; Var Vx, Vz : Double);
Var H, Mx, Mz : Double;
Begin
  If I = 0 Then
  Begin
    Vx := Bl.VX; Vz := Bl.VZ;
    Exit;
  End;
  If Pn[I].St = 2 Then
  Begin
    Mx := Pn[I].X + PinCom * Cos(Pn[I].Phi); Mz := Pn[I].Z + PinCom * Sin(Pn[I].Phi);
    Vx := Pn[I].VX - Pn[I].Psi * (Cz - Mz); Vz := Pn[I].VZ + Pn[I].Psi * (Cx - Mx);
    Exit;
  End;
  H := HcOf(I, T, Ca);
  Vx := Pn[I].VX + Pn[I].WX * H * 0.5; Vz := Pn[I].VZ + Pn[I].WZ * H * 0.5;
End;

Function MassOf(I : LongInt) : Double;
Begin
  If I = 0 Then MassOf := MassB Else MassOf := MassP;
End;

{ impulsion (Jx, Jz) recue au point C, a la hauteur Hc }
Procedure Impulse(I : LongInt; Jx, Jz, Cx, Cz, Hc : Double);
Var Dvx, Dvz, Dv, Mx, Mz, Hop : Double;
Begin
  If I = 0 Then
  Begin
    Bl.VX := Bl.VX + Jx / MassB; Bl.VZ := Bl.VZ + Jz / MassB;
    Exit;
  End;
  Dvx := Jx / MassP; Dvz := Jz / MassP;
  Pn[I].Rest := 0;
  If Pn[I].St = 2 Then
  Begin
    Mx := Pn[I].X + PinCom * Cos(Pn[I].Phi); Mz := Pn[I].Z + PinCom * Sin(Pn[I].Phi);
    Pn[I].VX := Pn[I].VX + Dvx; Pn[I].VZ := Pn[I].VZ + Dvz;
    Pn[I].Psi := ClampF(Pn[I].Psi + ((Cx - Mx) * Jz - (Cz - Mz) * Jx) / (MassP * 20), -25, 25);
    Exit;
  End;
  Hc := ClampF(Hc, 1.5, 12);
  Pn[I].VX := Pn[I].VX + Dvx; Pn[I].VZ := Pn[I].VZ + Dvz;
  Pn[I].WX := Pn[I].WX + Dvx * Hc / 80; Pn[I].WZ := Pn[I].WZ + Dvz * Hc / 80;
  Dv := SqrtF(Dvx * Dvx + Dvz * Dvz);
  If Dv > 160 Then
  Begin
    Hop := ClampF((Dv - 160) * 0.25, 0, 70);
    If Pn[I].VY < Hop Then Pn[I].VY := Hop;
  End;
End;

Procedure MoveBody(I : LongInt; Dx, Dz : Double);
Begin
  If I = 0 Then
  Begin
    Bl.X := Bl.X + Dx; Bl.Z := Bl.Z + Dz;
  End
  Else
  Begin
    Pn[I].X := Pn[I].X + Dx; Pn[I].Z := Pn[I].Z + Dz; Pn[I].Rest := 0;
  End;
End;

{ points les plus proches de deux segments P1-Q1 et P2-Q2 (parametres S, T) }
Procedure SegSeg(P1x, P1z, Q1x, Q1z, P2x, P2z, Q2x, Q2z : Double; Var S, T : Double);
Var D1x, D1z, D2x, D2z, Rx, Rz, A, E, F, C, B, Dn : Double;
Begin
  D1x := Q1x - P1x; D1z := Q1z - P1z; D2x := Q2x - P2x; D2z := Q2z - P2z;
  Rx := P1x - P2x; Rz := P1z - P2z;
  A := D1x * D1x + D1z * D1z; E := D2x * D2x + D2z * D2z; F := D2x * Rx + D2z * Rz;
  S := 0; T := 0;
  If (A <= 1.0E-9) And (E <= 1.0E-9) Then Exit;
  If A <= 1.0E-9 Then
  Begin
    T := ClampF(F / E, 0, 1);
    Exit;
  End;
  C := D1x * Rx + D1z * Rz;
  If E <= 1.0E-9 Then
  Begin
    S := ClampF(-C / A, 0, 1);
    Exit;
  End;
  B := D1x * D2x + D1z * D2z;
  Dn := A * E - B * B;
  If Dn > 1.0E-9 Then S := ClampF((B * F - C * E) / Dn, 0, 1) Else S := 0;
  T := (B * S + F) / E;
  If T < 0 Then
  Begin
    T := 0; S := ClampF(-C / A, 0, 1);
  End
  Else If T > 1 Then
  Begin
    T := 1; S := ClampF((B - C) / A, 0, 1);
  End;
End;

Procedure Collide(I, J : LongInt);
Var A1x, A1z, E1x, E1z, R1, C1a, A2x, A2z, E2x, E2z, R2, C2a, S, T, C1x, C1z, C2x, C2z : Double;
    Dx, Dz, D2, D, Nx, Nz, V1x, V1z, V2x, V2z, Vn, Ov, M1, M2, W1, W2, Jm, Er : Double;
Begin
  Geom(I, A1x, A1z, E1x, E1z, R1, C1a);
  Geom(J, A2x, A2z, E2x, E2z, R2, C2a);
  SegSeg(A1x, A1z, E1x, E1z, A2x, A2z, E2x, E2z, S, T);
  C1x := A1x + (E1x - A1x) * S; C1z := A1z + (E1z - A1z) * S;
  C2x := A2x + (E2x - A2x) * T; C2z := A2z + (E2z - A2z) * T;
  Dx := C2x - C1x; Dz := C2z - C1z;
  D2 := Dx * Dx + Dz * Dz;
  If D2 >= (R1 + R2) * (R1 + R2) Then Exit;
  D := SqrtF(D2);
  If D < 1.0E-6 Then
  Begin
    Nx := 0; Nz := 1;
  End
  Else
  Begin
    Nx := Dx / D; Nz := Dz / D;
  End;
  M1 := MassOf(I); M2 := MassOf(J);
  VelAt(I, S, C1a, C1x, C1z, V1x, V1z);
  VelAt(J, T, C2a, C2x, C2z, V2x, V2z);
  Vn := (V2x - V1x) * Nx + (V2z - V1z) * Nz;
  If Vn < 0 Then
  Begin
    If ((I > 0) And (Pn[I].St = 2)) Or ((J > 0) And (Pn[J].St = 2)) Then Er := 0.4
    Else If (I = 0) Or (J = 0) Then Er := 0.75
    Else Er := 0.7;
    Jm := -(1 + Er) * Vn / (1 / M1 + 1 / M2);
    Impulse(I, -Jm * Nx, -Jm * Nz, C1x, C1z, HcOf(J, T, C2a));
    Impulse(J, Jm * Nx, Jm * Nz, C2x, C2z, HcOf(I, S, C1a));
    If ((I = 0) Or (J = 0)) And (HitT < 0) Then
    Begin
      HitT := SimT; EvHit := 1;
    End;
  End;
  { les corps ne doivent pas s'interpenetrer }
  Ov := R1 + R2 - D;
  If Ov > 0.01 Then
  Begin
    W1 := (1 / M1) / (1 / M1 + 1 / M2); W2 := 1 - W1;
    MoveBody(I, -Nx * Ov * W1 * 0.8, -Nz * Ov * W1 * 0.8);
    MoveBody(J, Nx * Ov * W2 * 0.8, Nz * Ov * W2 * 0.8);
  End;
End;

Function Resting(I : LongInt) : Boolean;
Begin
  If I = 0 Then Resting := False Else Resting := Pn[I].Rest <> 0;
End;

Procedure PhysStep;
Var I, J, N : LongInt;
    Ids : Array[0..10] Of LongInt;
    Cx, Cz, Rr : Array[0..10] Of Double;
Begin
  BallStep(PDt);
  For I := 1 To 10 Do If Pn[I].St <> 0 Then PinStep(I, PDt);
  N := 0;
  If (Bl.St = 1) And (Bl.Z > HeadZ - 16) Then
  Begin
    Ids[N] := 0;
    Bound(0, Cx[N], Cz[N], Rr[N]);
    Inc(N);
  End;
  For I := 1 To 10 Do
    If (Pn[I].St = 1) Or (Pn[I].St = 2) Then
    Begin
      Ids[N] := I;
      Bound(I, Cx[N], Cz[N], Rr[N]);
      Inc(N);
    End;
  For I := 0 To N - 2 Do
    For J := I + 1 To N - 1 Do
      If Not (Resting(Ids[I]) And Resting(Ids[J])) Then
        If (Cx[I] - Cx[J]) * (Cx[I] - Cx[J]) + (Cz[I] - Cz[J]) * (Cz[I] - Cz[J]) < (Rr[I] + Rr[J]) * (Rr[I] + Rr[J]) Then
          Collide(Ids[I], Ids[J]);
  SimT := SimT + PDt;
End;

{ tout est immobile (la boule est dans la fosse) }
Function AtRest : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := (Bl.St = 0) Or (Bl.St >= 4);
  For K := 1 To 10 Do
    Case Pn[K].St Of
      1, 2 : If Pn[K].Rest = 0 Then R := False;
      3 : If Pn[K].VZ <> 0 Then R := False;
      4 : R := False;
    End;
  AtRest := R;
End;

{ lancer simule jusqu'au repos (MaxT secondes au plus) ; rend les quilles abattues }
Function RunSim(MaxT : Double) : LongInt;
Begin
  While SimT < MaxT Do
  Begin
    PhysStep;
    If AtRest Then Break;
  End;
  RunSim := CountDown;
End;

{ ==================================================================== }
{ Ordinateur                                                            }
{ ==================================================================== }

{ position x de la boule quand elle atteint Zt (sans les quilles) ; 99 : dalot }
Function BallXAt(X0, AngD, Sp, Spin, Zt : Double) : Double;
Var X, Z, Vx, Vz, A, Dt : Double; N : LongInt;
Begin
  A := AngD * Pi / 180; Dt := 1 / 120.0;
  X := X0; Z := 0; Vx := Sp * Sin(A); Vz := Sp * Cos(A);
  N := 0;
  While (Z < Zt) And (N < 2000) Do
  Begin
    Vx := Vx - Spin * HookA * HookRamp(Z) * Dt;
    X := X + Vx * Dt; Z := Z + Vz * Dt;
    If X > LaneHW Then
    Begin
      BallXAt := 99;
      Exit;
    End;
    If X < -LaneHW Then
    Begin
      BallXAt := -99;
      Exit;
    End;
    Inc(N);
  End;
  BallXAt := X;
End;

{ angle (degres) pour que la boule passe en Xt a la profondeur Zt }
Function SolveAng(X0, Sp, Spin, Xt, Zt : Double) : Double;
Var Lo, Hi, Md : Double; N : LongInt;
Begin
  Lo := -3; Hi := 3;
  For N := 1 To 26 Do
  Begin
    Md := (Lo + Hi) / 2;
    If BallXAt(X0, Md, Sp, Spin, Zt) < Xt Then Lo := Md Else Hi := Md;
  End;
  SolveAng := (Lo + Hi) / 2;
End;

{ lancer essaye en silence : quilles abattues ; l'etat est rendu tel quel }
Function SimThrow(X0, AngD, Sp, Spin : Double) : LongInt;
Var Sv : Array[0..5] Of LongInt; St, Ht : Double; Rf : LongInt;
Begin
  Move(Pn, SvPn, SizeOf(Pn));
  SvBl := Bl;
  Sv[0] := EvHit; Sv[1] := EvGutter; Sv[2] := EvFall; St := SimT; Ht := HitT; Rf := RackFull;
  Throw(X0, AngD, Sp, Spin);
  SimThrow := RunSim(9.0);
  Move(SvPn, Pn, SizeOf(Pn));
  Bl := SvBl;
  EvHit := Sv[0]; EvGutter := Sv[1]; EvFall := Sv[2]; SimT := St; HitT := Ht; RackFull := Rf;
End;

{ niveau effectif du quilleur P (en demonstration, l'humain joue en Expert) }
Function LevelOf(P : LongInt) : LongInt;
Begin
  If PlKind[P] = 0 Then LevelOf := 3 Else LevelOf := PlKind[P];
End;

{ preparation du lancer de l'ordinateur : style, cible, lignes a essayer }
Procedure AiPlan(P : LongInt);
Var K, N, Key, Cnt : LongInt; Kx, Kz, Sx, Off : Double;
Begin
  AiLv := LevelOf(P);
  AiSpin := AiSpinT[AiLv]; AiX0 := AiX0T[AiLv]; AiPow := AiPowT[AiLv] / 100.0;
  N := UpCount;
  If N = 10 Then
  Begin
    { la poche 1-3 }
    If AiSpin > 0 Then AiXt := 2.6 Else AiXt := 1.8;
    AiZt := HeadZ - 6;
  End
  Else
  Begin
    { reserve : la quille cle (la plus proche), un peu vers les autres }
    Key := 0; Kx := 0; Kz := 9999; Sx := 0; Cnt := 0;
    For K := 1 To 10 Do
      If IsUp(K) Then
      Begin
        Sx := Sx + Pn[K].X; Inc(Cnt);
        If (Pn[K].Z < Kz - 0.5) Or ((AbsF(Pn[K].Z - Kz) <= 0.5) And (AbsF(Pn[K].X) < AbsF(Kx))) Then
        Begin
          Key := K; Kx := Pn[K].X; Kz := Pn[K].Z;
        End;
      End;
    If Cnt = 0 Then
    Begin
      Kx := 0; Kz := HeadZ; Cnt := 1;
    End;
    Sx := Sx / Cnt;
    AiXt := Kx + ClampF((Sx - Kx) * 0.4, -2.5, 2.5);
    AiZt := Kz - 6;
    { quilles de coin : on traverse l'allee }
    If Kx > 8 Then
    Begin
      AiX0 := -8; AiSpin := 0;
    End
    Else If Kx < -8 Then
    Begin
      AiX0 := 9; AiSpin := MinI(AiSpin, 2);
    End;
    If Key = 0 Then AiXt := 0;
  End;
  AiSp := PowSpeed(AiPow);
  AiNCand := AiNCT[AiLv];
  For K := 0 To AiNCand - 1 Do
  Begin
    Off := (K - (AiNCand - 1) / 2) * 1.1;
    AiAngs[K] := SolveAng(AiX0, AiSp, AiSpin, AiXt + Off, AiZt);
  End;
  AiCand := 0; AiBestK := -1; AiBestI := 0; AiBestA := AiAngs[0];
End;

{ essai d'une ligne (rend True quand tout est essaye) }
Function AiEvalOne : Boolean;
Var K : LongInt;
Begin
  If AiCand < AiNCand Then
  Begin
    If AiNCand = 1 Then K := 0 Else K := SimThrow(AiX0, AiAngs[AiCand], AiSp, AiSpin);
    If (K > AiBestK) Or ((K = AiBestK) And (AbsF(AiCand - (AiNCand - 1) / 2) < AbsF(AiBestI - (AiNCand - 1) / 2))) Then
    Begin
      AiBestK := K; AiBestI := AiCand; AiBestA := AiAngs[AiCand];
    End;
    Inc(AiCand);
  End;
  AiEvalOne := AiCand >= AiNCand;
End;

{ geste final, imprecis selon le niveau }
Procedure AiFinish;
Var E : Double; S : LongInt;
Begin
  E := AiAngE[AiLv] / 100.0;
  { de temps en temps, un lancer rate (plus souvent pour un debutant) }
  If Rnd(100) < AiBadT[AiLv] Then E := E * 3;
  AiAng := ClampF(AiBestA + (RndF + RndF - 1) * E, -AngMax, AngMax);
  AiPw := ClampF(AiPow + (RndF + RndF - 1) * AiPowE[AiLv] / 100.0, 0.02, 1);
  S := AiSpinE[AiLv];
  AiSpin := AiSpin + Rnd(2 * S + 1) - S;
  If AiSpin > 5 Then AiSpin := 5;
  If AiSpin < -5 Then AiSpin := -5;
End;

{ lancer complet de l'ordinateur, sans affichage (essais et demonstration) }
Function AiThrowNow(P : LongInt) : LongInt;
Begin
  AiPlan(P);
  While Not AiEvalOne Do;
  AiFinish;
  Throw(AiX0, AiAng, PowSpeed(AiPw), AiSpin);
  AiThrowNow := RunSim(9.0);
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Verdict(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('  OK      ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('  ECHEC   ' + S);
  End;
End;

{ boules d'une feuille ecrite comme sur papier : X, /, -, chiffres }
Procedure SetRolls(P : LongInt; S : String);
Var I, V, Prev, InFr, F : LongInt;
Begin
  NR[P] := 0; Prev := 0; InFr := 0; F := 1;
  For I := 1 To Length(S) Do
  Begin
    V := -1;
    Case S[I] Of
      'X' : V := 10;
      '/' : V := 10 - Prev;
      '-' : V := 0;
      '0'..'9' : V := Ord(S[I]) - 48;
    End;
    If V >= 0 Then
    Begin
      Rolls[P, NR[P]] := V;
      Inc(NR[P]);
      Prev := V;
    End;
  End;
  InFr := F;
End;

Function CumStr(P : LongInt) : String;
Var Cum, FSt : TFr; F : LongInt; S : String;
Begin
  CalcFrames(P, Cum, FSt);
  S := '';
  For F := 1 To 10 Do S := S + IStr(Cum[F]) + ' ';
  CumStr := S;
End;

Function MarkStr(P, F : LongInt) : String;
Var M0, M1, M2 : String;
Begin
  FrameMarks(P, F, M0, M1, M2);
  MarkStr := '[' + M0 + '|' + M1 + '|' + M2 + ']';
End;

{ partie jouee carreau par carreau avec la meme boule V (deroulement seul) }
Function FlowCount(NP, V : LongInt; Var Racks : LongInt) : LongInt;
Var N, Kind, Left, K : LongInt;
Begin
  NPl := NP;
  ResetScores;
  N := 0; Racks := 1; Left := 10;
  While (GameOn <> 0) And (N < 200) Do
  Begin
    K := MinI(V, Left);
    If (CurB > 1) And (Left < 10) And (Left - K = 0) Then K := Left;
    Kind := 0;
    Dummy := AfterThrow(K, Kind);
    Inc(N);
    If Kind = 2 Then
    Begin
      Left := 10;
      Inc(Racks);
    End
    Else Left := Left - K;
  End;
  FlowCount := N;
End;

Function MaskStr(M : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 1 To 10 Do If (M And (1 Shl (K - 1))) <> 0 Then S := S + IStr(K) + ' ';
  If S = '' Then S := 'aucune';
  MaskStr := S;
End;

Function SanePins : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := True;
  For K := 1 To 10 Do
    If (Pn[K].St < 0) Or (Pn[K].St > 4) Or (AbsF(Pn[K].X) > 300) Or (Pn[K].Z < -100) Or (Pn[K].Z > 900) Or
       Not ((Pn[K].X >= -1000) And (Pn[K].X <= 1000)) Then R := False;
  SanePins := R;
End;

Procedure RunTests;
Var K, N, R, M, Best, Strikes, Lv, G, Sc, Racks, Kind, Mn, Mx : LongInt; A, X, Sp : Double;
    Cum, FSt : TFr; Avg : Array[0..4] Of LongInt; S, M0, M1, M2 : String;
Begin
  TOk := 0; TBad := 0;
  Log('BOWLING /TEST : essais du jeu de quilles');
  Log('Pointage :');
  NPl := 1;
  SetRolls(0, 'XXXXXXXXXXXX');
  Verdict(TotalOf(0) = 300, 'partie parfaite (12 abats) = ' + IStr(TotalOf(0)));
  SetRolls(0, '5/5/5/5/5/5/5/5/5/5/5');
  Verdict(TotalOf(0) = 150, 'toutes reserves 5/ (et 5) = ' + IStr(TotalOf(0)));
  SetRolls(0, '9-9-9-9-9-9-9-9-9-9-');
  Verdict(TotalOf(0) = 90, 'dix carreaux 9- = ' + IStr(TotalOf(0)));
  SetRolls(0, '--------------------');
  Verdict(TotalOf(0) = 0, 'partie au dalot = ' + IStr(TotalOf(0)));
  SetRolls(0, 'X7/9-X-88/-6XXX81');
  S := CumStr(0);
  Verdict(S = '20 39 48 66 74 84 90 120 148 167 ', 'feuille classique X 7/ 9- X -8 8/ -6 X X X81 : ' + S);
  SetRolls(0, '------------------XXX');
  Verdict(TotalOf(0) = 30, 'dixieme carreau XXX = ' + IStr(TotalOf(0)));
  SetRolls(0, '------------------5/X');
  Verdict(TotalOf(0) = 20, 'dixieme carreau 5/X = ' + IStr(TotalOf(0)));
  SetRolls(0, '------------------X9-');
  Verdict(TotalOf(0) = 19, 'dixieme carreau X9- = ' + IStr(TotalOf(0)));
  SetRolls(0, 'X3');
  CalcFrames(0, Cum, FSt);
  Verdict(Cum[1] = -1, 'abat en attente de ses deux boules de prime (cumul inconnu)');
  SetRolls(0, 'X34');
  CalcFrames(0, Cum, FSt);
  Verdict((Cum[1] = 17) And (Cum[2] = 24), 'abat puis 3 et 4 : 17 et 24 (' + IStr(Cum[1]) + ', ' + IStr(Cum[2]) + ')');
  SetRolls(0, '7/');
  CalcFrames(0, Cum, FSt);
  Verdict(Cum[1] = -1, 'reserve en attente de sa boule de prime');
  Log('Marques :');
  SetRolls(0, '------------------X9/');
  Verdict(MarkStr(0, 10) = '[X|9|/]', 'dixieme X 9 / : ' + MarkStr(0, 10));
  SetRolls(0, '------------------9/X');
  Verdict(MarkStr(0, 10) = '[9|/|X]', 'dixieme 9 / X : ' + MarkStr(0, 10));
  SetRolls(0, '------------------XXX');
  Verdict(MarkStr(0, 10) = '[X|X|X]', 'dixieme X X X : ' + MarkStr(0, 10));
  SetRolls(0, '------------------X-/');
  Verdict(MarkStr(0, 10) = '[X|-|/]', 'dixieme X - / : ' + MarkStr(0, 10));
  SetRolls(0, '-/X');
  Verdict((MarkStr(0, 1) = '[-|/|]') And (MarkStr(0, 2) = '[|X|]'), 'carreaux - / puis X : ' + MarkStr(0, 1) +
          MarkStr(0, 2));
  Log('Deroulement :');
  N := FlowCount(1, 10, Racks);
  Verdict(N = 12, 'partie parfaite : ' + IStr(N) + ' boules');
  N := FlowCount(1, 5, Racks);
  Verdict(N = 21, 'toutes reserves : ' + IStr(N) + ' boules, ' + IStr(Racks) + ' jeux de quilles');
  N := FlowCount(2, 10, Racks);
  Verdict((N = 24) And (TotalOf(0) = 300) And (TotalOf(1) = 300), 'deux quilleurs parfaits : ' + IStr(N) +
          ' boules, ' + IStr(TotalOf(0)) + ' et ' + IStr(TotalOf(1)));
  NPl := 1; ResetScores;
  For K := 1 To 18 Do Dummy := AfterThrow(0, Kind);
  Dummy := AfterThrow(10, Kind); M := Kind;
  Dummy := AfterThrow(9, Kind); N := Kind;
  R := AfterThrow(1, Kind);
  Verdict((M = 2) And (N = 1) And (R = 1) And (TotalOf(0) = 20), 'dixieme : abat -> nouveau jeu, 9 -> quilles ' +
          'restantes, 3e boule et fin (' + IStr(M) + IStr(N) + IStr(R) + ', ' + IStr(TotalOf(0)) + ')');
  Log('Splits :');
  Verdict(IsSplit((1 Shl 6) Or (1 Shl 9)), '7-10 est un split');
  Verdict(IsSplit((1 Shl 1) Or (1 Shl 6)), '2-7 est un split');
  Verdict(Not IsSplit((1 Shl 3) Or (1 Shl 4)), '4-5 n''est pas un split');
  Verdict(Not IsSplit(1 Or (1 Shl 6) Or (1 Shl 9)), 'quille 1 debout : pas de split');
  Verdict(IsSplit((1 Shl 4) Or (1 Shl 6)), '5-7 est un split');
  Verdict(Not IsSplit((1 Shl 2) Or (1 Shl 8) Or (1 Shl 9)), '3-9-10 n''est pas un split (dormeur)');
  Verdict(IsSplit((1 Shl 2) Or (1 Shl 9)), '3-10 est un split');
  Log('Physique :');
  RackPins;
  Throw(0, 3.0, 300, 0);
  N := RunSim(9.0);
  Verdict((N = 0) And (EvGutter = 1), 'boule au dalot : ' + IStr(N) + ' quille');
  RackPins;
  Throw(0, 0, 330, 0);
  N := RunSim(9.0);
  Verdict((N >= 5) And SanePins, 'boule droite sur la 1 : ' + IStr(N) + ' quilles, debout : ' + MaskStr(UpMask) +
          ' (' + IStr(Trunc(SimT * 100)) + ' cs)');
  Strikes := 0; Best := 0; S := '';
  Sp := PowSpeed(0.7);
  X := 0.0;
  While X <= 5.01 Do
  Begin
    RackPins;
    A := SolveAng(9, Sp, 3, X, HeadZ - 6);
    Throw(9, A, Sp, 3);
    N := RunSim(9.0);
    If N = 10 Then Inc(Strikes);
    If N > Best Then Best := N;
    S := S + IStr(N) + ' ';
    X := X + 0.25;
  End;
  Log('      poche (effet 3) x=0..5 : ' + S);
  Verdict(Strikes >= 1, 'abats dans la poche 1-3 avec effet : ' + IStr(Strikes) + ' lignes sur 21');
  RackPins;
  For K := 1 To 9 Do Pn[K].St := 0;
  A := SolveAng(-8, Sp, 0, 18, HeadZ + 3 * RowDz - 6);
  Throw(-8, A, Sp, 0);
  N := RunSim(9.0);
  Verdict(N = 1, 'reserve de la quille 10 en traversant : ' + IStr(N));
  RackPins;
  For K := 1 To 10 Do If K <> 7 Then Pn[K].St := 0;
  A := SolveAng(9, Sp, 2, -18, HeadZ + 3 * RowDz - 6);
  Throw(9, A, Sp, 2);
  N := RunSim(9.0);
  Verdict(N = 1, 'reserve de la quille 7 avec effet : ' + IStr(N));
  Log('Ordinateur :');
  For Lv := 1 To 4 Do
  Begin
    Avg[Lv] := 0; Mn := 999; Mx := -1;
    S := '';
    For G := 1 To 2 Do
    Begin
      Seed := 1000 * Lv + G;
      NPl := 1; PlKind[0] := Lv;
      ResetScores;
      RackPins;
      N := 0;
      While (GameOn <> 0) And (N < 30) Do
      Begin
        K := AiThrowNow(0);
        If Not SanePins Then K := -100;
        R := AfterThrow(K, Kind);
        If Kind = 2 Then RackPins;
        Inc(N);
      End;
      Sc := TotalOf(0);
      S := S + IStr(Sc) + ' ';
      Avg[Lv] := Avg[Lv] + Sc;
      Mn := MinI(Mn, Sc); Mx := MaxI(Mx, Sc);
    End;
    Avg[Lv] := Avg[Lv] Div 2;
    Verdict((Mn >= 0) And (Mx <= 300), LvName[Lv] + ' : parties ' + S + '(moyenne ' + IStr(Avg[Lv]) + ')');
  End;
  Verdict(Avg[4] > Avg[1], 'le Champion fait mieux que le Debutant (' + IStr(Avg[4]) + ' contre ' + IStr(Avg[1]) + ')');
  Log('BOWLING /TEST : ' + IStr(TOk) + ' bons, ' + IStr(TBad) + ' echecs.');
End;

{ ==== Fin du noyau du jeu (regles, physique, ordinateur, essais) ==== }

{ ==================================================================== }
{ Presentation Manager, DLL, journal                                    }
{ ==================================================================== }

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
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

Const
  { couleurs de l'image : 12 matieres de 8 teintes (0 pres, 5 loin, 6 et 7 ombre) }
  M_LANEA = 0; M_LANEB = 1; M_APPRA = 2; M_APPRB = 3; M_GUT0 = 4; M_GUT1 = 5; M_CAP = 6; M_DECKA = 7;
  M_DECKB = 8; M_PIT = 9; M_MARK = 10; M_KICK = 11;
  C_CEIL = 96; C_WALL = 104; C_MASK = 105; C_MSTR = 113; C_MTXT = 114;
  C_PINO = 115; C_PINW = 116; C_PINH = 117; C_PINR = 118; C_PINRH = 119; C_PINM = 120;
  C_SW = 121; C_TAB = 125; C_BALL = 128; C_HOLE = 160;
  C_GRAY = 161; C_WHITE = 162; C_DKGRAY = 163; C_BLACK = 164; C_BLUE = 165; C_RED = 166; C_GREEN = 167;
  C_YEL = 168; C_GAUGE = 169; C_AIM = 185; C_GOLD = 186; C_SHAD = 187; C_LTGRAY = 188; C_PANEL = 189;
  NPal = 190;
  { sons }
  SN_ROLL = 0; SN_CRASH = 1; SN_CLACK = 2; SN_GUTTER = 3; SN_SETTER = 4; SN_STRIKE = 5; SN_SPARE = 6;
  SN_CLICK = 7; SN_OVER = 8; SN_SPLIT = 9;
  SndRate = 11025;
  GameName = 'Quilles';
  { couleurs des quilleurs (comme le prototype : vert, cyan, rouge, magenta) }
  PlRGB : Array[0..3] Of LongInt = ($1E9E3C, $1E8EB4, $C42020, $A42AB4);
  CLR_BLUE = 1; CLR_YELLOW = 6; CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14;
  PlClr : Array[0..3] Of LongInt = (CLR_DARKGREEN, CLR_DARKCYAN, CLR_DARKRED, CLR_DARKPINK);
  DirPeriod = 3.2; PowPeriod = 1.6;

Var
  Hab, Hmq, Frame, Client, CW, CH, Hps : LongInt;
  Fb, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Dark : Array[0..255] Of Byte;
  XMat : Array[0..511] Of Byte;
  SphT : Array[0..33 * 33 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  Msg, LastMsg, Banner, Banner2 : String;
  BannerC, BannerMs : LongInt;
  { deroulement }
  ModalEnd, Phase, PhMs, Modal, MenuUp, MenuStale, WasActive, Paused, NeedRender, LastMs : LongInt;
  PhysAcc, GaugeT, CamZ, CamFrom, BackCamZ : Double;
  SoundOn, AimHelp, CamFollow, FastSet, ClipBot : LongInt;
  AimX0, Needle, Power : Double;
  AimSpin, DispP, DispF, DispB, SetKind, SetRacked, OverPending, RollSnd, ResultK : LongInt;
  SetT, SwY, SwZ, TabY : Double;
  Keep : Array[1..10] Of LongInt;
  LastSheet, Best, GmId, Reported, GameStartMs, DemoGames : LongInt;
  { sons }
  SndBuf : Array[0..79999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndCur, SndEnd, MdmFn : LongInt;
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer : LongInt;
  PlayerNm : String;
  { GAMEPAD.DLL }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadRep : LongInt;
  GpSt : Array[0..15] Of LongInt;
  GpInf : Array[0..511] Of Byte;
  FailBuf : Array[0..127] Of Byte;
  ArgBuf : Array[0..511] Of Byte;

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

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While Length(S) < 200 Do
  Begin
    C := RdB(A + Length(S));
    If C = 0 Then Break;
    S := S + Chr(C);
  End;
  GetZ := S;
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

{ exceptions du x87 masquees (comme FpuQuiet du noyau) }
Procedure FpuInit;
Var Cw : LongInt;
Begin
  Cw := 0;
  asm
    fnstcw Cw
    mov eax,Cw
    or eax,3Fh
    mov Cw,eax
    fldcw Cw
  end;
End;

Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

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

Procedure PadQuiet; Forward;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := NowMs; ModalEnd := LastMs;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := NowMs; ModalEnd := LastMs;
End;

{ appel d'une fonction d'une DLL par son adresse : quatre parametres sont
  toujours empiles et ESP est remis en place apres l'appel }
Function DllCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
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
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  DllCall := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ ==================================================================== }
{ GAMERS.DLL, GAMEPAD.DLL, MDM.DLL                                      }
{ ==================================================================== }

Procedure GmLoad;
Var B : Array[0..63] Of Byte;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; FnGmPlayer := 0; GmId := -1;
  PlayerNm := '';
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward'); FnGmBest := ProcOf(GmMod, 'GmBestScore');
  FnGmPlayer := ProcOf(GmMod, 'GmPlayer');
  If FnGmPlayer <> 0 Then
  Begin
    B[0] := 0;
    Dummy := DllCall(FnGmPlayer, LongInt(@B), 40, 0, 0);
    PlayerNm := GetZ(LongInt(@B));
  End;
End;

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If (R < 0) Or (R > 300) Then R := 0;
  GmBest := R;
End;

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnInfo := ProcOf(GpMod, 'GpInfo'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnOpen, 0, 0, 0, 0);
  If R < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  MdmFn := ProcOf(H, 'MDMPLAY');
End;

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

{ ==================================================================== }
{ Sons                                                                  }
{ ==================================================================== }

Procedure SndBegin(N, Pri : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0; SndPri[N] := Pri;
End;

Procedure SndEndOf(N : LongInt);
Begin
  SndLen[N] := NSndBuf - SndOfs[N];
End;

Procedure PutS(K, V : LongInt);
Begin
  If V > 127 Then V := 127;
  If V < -127 Then V := -127;
  SndBuf[K] := 128 + V;
End;

{ ton (onde carree adoucie) de F1 a F2 Hz, ajoute a la suite }
Procedure AddTone(F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    PutS(NSndBuf + K, V * Env Div 255);
  End;
  NSndBuf := NSndBuf + Len;
End;

{ bruit (Hold : echantillons tenus, plus grand = plus grave) ; Dec : decroissance rapide }
Procedure AddNoise(Ms, Vol, Hold, Dec : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  R := 12345 + NSndBuf; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < 60 Then Env := K * 255 Div 60 Else Env := 255 * (Len - K) Div (Len - 60 + 1);
    If Dec <> 0 Then Env := Env * Env Div 255 * Env Div 255;
    PutS(NSndBuf + K, V * Vol Div 128 * Env Div 255);
  End;
  NSndBuf := NSndBuf + Len;
End;

{ petit "clac" (bois contre bois) melange au son deja ecrit, a Ofs echantillons du debut du son N }
Procedure MixClack(N, Ofs, F, Ms, Vol : LongInt);
Var K, Len, Ph, V, Env, P : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    P := SndOfs[N] + Ofs + K;
    If P >= NSndBuf Then Exit;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    Env := 255 * (Len - K) Div Len;
    If Ph < 32768 Then V := Vol Else V := -Vol;
    PutS(P, SndBuf[P] - 128 + V * Env Div 255);
  End;
End;

Procedure MakeSounds;
Var K, R : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  { roulement : grondement grave qui monte un peu }
  SndBegin(SN_ROLL, 0); AddNoise(2300, 34, 9, 0); SndEndOf(SN_ROLL);
  { choc des quilles : bruit qui decroit et clacs de bois }
  SndBegin(SN_CRASH, 3); AddNoise(950, 110, 1, 1); SndEndOf(SN_CRASH);
  R := 777;
  For K := 0 To 13 Do
  Begin
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    MixClack(SN_CRASH, (K * K * 37 + (R Shr 20) Mod 300) Mod 8500, 900 + (R Shr 16) Mod 900, 22, 60 - K * 3);
  End;
  SndBegin(SN_CLACK, 2); AddNoise(240, 70, 1, 1); SndEndOf(SN_CLACK);
  MixClack(SN_CLACK, 0, 1300, 25, 70); MixClack(SN_CLACK, 900, 1050, 20, 45);
  SndBegin(SN_GUTTER, 2); AddTone(110, 70, 260, 45); SndEndOf(SN_GUTTER);
  SndBegin(SN_SETTER, 1); AddTone(55, 60, 280, 22); AddNoise(300, 26, 4, 0); SndEndOf(SN_SETTER);
  SndBegin(SN_STRIKE, 4); AddTone(523, 523, 110, 42); AddTone(659, 659, 110, 42); AddTone(784, 784, 110, 42);
  AddTone(1047, 1047, 330, 46); SndEndOf(SN_STRIKE);
  SndBegin(SN_SPARE, 4); AddTone(784, 784, 120, 40); AddTone(1047, 1047, 220, 42); SndEndOf(SN_SPARE);
  SndBegin(SN_CLICK, 0); AddTone(1500, 1500, 18, 30); SndEndOf(SN_CLICK);
  SndBegin(SN_OVER, 5); AddTone(523, 523, 150, 40); AddTone(392, 392, 150, 40); AddTone(523, 523, 150, 40);
  AddTone(659, 659, 150, 40); AddTone(784, 784, 450, 44); SndEndOf(SN_OVER);
  SndBegin(SN_SPLIT, 4); AddTone(600, 300, 380, 40); SndEndOf(SN_SPLIT);
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Image en memoire : palette, primitives                                }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ matiere : 6 teintes selon la distance puis 2 teintes d'ombre }
Procedure Ramp(M, C : LongInt);
Const F : Array[0..7] Of LongInt = (100, 92, 84, 76, 68, 60, 48, 38);
Var K : LongInt;
Begin
  For K := 0 To 7 Do SetPal(M * 8 + K, Mix(0, C, F[K], 100));
End;

Procedure InitPal;
Var I, K, Lv : LongInt; X, Nx, Ny, Nz, L : Double;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  Ramp(M_LANEA, $E4BC80); Ramp(M_LANEB, $D8AC6E); Ramp(M_APPRA, $D2AE7E); Ramp(M_APPRB, $C6A070);
  Ramp(M_GUT0, $6A6A72); Ramp(M_GUT1, $44444C); Ramp(M_CAP, $302624); Ramp(M_DECKA, $ECD098);
  Ramp(M_DECKB, $E2C48A); Ramp(M_PIT, $121214); Ramp(M_MARK, $4A2A14); Ramp(M_KICK, $3E3442);
  For K := 0 To 7 Do SetPal(C_CEIL + K, Mix($0A0A10, $2C2C3C, K, 7));
  SetPal(C_WALL, $08080C);
  For K := 0 To 7 Do SetPal(C_MASK + K, Mix($2C52A6, $101C46, K, 7));
  SetPal(C_MSTR, $D02C2C); SetPal(C_MTXT, $F4ECC8);
  SetPal(C_PINO, $5C5C60); SetPal(C_PINW, $F6F6F2); SetPal(C_PINH, $FFFFFF); SetPal(C_PINR, $B01818);
  SetPal(C_PINRH, $F05050); SetPal(C_PINM, $C8C8CC);
  SetPal(C_SW, $D4D4DC); SetPal(C_SW + 1, $A4A4AE); SetPal(C_SW + 2, $74747E); SetPal(C_SW + 3, $3C3C44);
  SetPal(C_TAB, $5A5A64); SetPal(C_TAB + 1, $3A3A42); SetPal(C_TAB + 2, $80808A);
  For I := 0 To 3 Do
  Begin
    For K := 0 To 6 Do SetPal(C_BALL + I * 8 + K, Mix(0, PlRGB[I], 18 + K * 14, 100));
    SetPal(C_BALL + I * 8 + 6, Mix(PlRGB[I], $FFFFFF, 18, 100));
    SetPal(C_BALL + I * 8 + 7, Mix(PlRGB[I], $FFFFFF, 70, 100));
  End;
  SetPal(C_HOLE, $0C0C0C);
  SetPal(C_GRAY, $CCCCCC); SetPal(C_WHITE, $FFFFFF); SetPal(C_DKGRAY, $808080); SetPal(C_BLACK, $000000);
  SetPal(C_BLUE, $000080); SetPal(C_RED, $C00000); SetPal(C_GREEN, $008000); SetPal(C_YEL, $FFE040);
  For K := 0 To 15 Do
    If K < 8 Then SetPal(C_GAUGE + K, Mix($20B030, $F0E030, K, 7))
    Else SetPal(C_GAUGE + K, Mix($F0E030, $E02020, K - 8, 7));
  SetPal(C_AIM, $FFF4A0); SetPal(C_GOLD, $FFD040); SetPal(C_SHAD, $000000); SetPal(C_LTGRAY, $E4E4E4);
  SetPal(C_PANEL, $B4B4B4);
  { ombre portee : deux teintes plus sombres de la meme matiere }
  For I := 0 To 255 Do Dark[I] := I;
  For I := 0 To 95 Do
  Begin
    Lv := (I And 7) + 3;
    If Lv > 7 Then Lv := 7;
    Dark[I] := (I And $F8) + Lv;
  End;
  { motif transversal de l'allee (periode 64 po, 1/8 po) }
  For I := 0 To 511 Do
  Begin
    X := I / 8.0 - 32 + 1 / 16.0;
    If AbsF(X) <= LaneHW Then XMat[I] := TrI((X + LaneHW) / 1.0641) And 1
    Else If AbsF(X) <= GutX Then
    Begin
      If (AbsF(X) - LaneHW < 1.6) Or (AbsF(X) - LaneHW > 7.6) Then XMat[I] := 2 Else XMat[I] := 3;
    End
    Else XMat[I] := 4;
  End;
  { boule : teinte selon l'eclairage (en haut a gauche) }
  For I := 0 To 32 Do
    For K := 0 To 32 Do
    Begin
      Nx := (K - 16) / 16.0; Ny := (I - 16) / 16.0;
      L := 1 - Nx * Nx - Ny * Ny;
      If L < 0 Then SphT[I * 33 + K] := 0
      Else
      Begin
        Nz := SqrtF(L);
        L := -0.45 * Nx - 0.55 * Ny + 0.70 * Nz;
        If L < 0 Then L := 0;
        Lv := 1 + TrI(L * 5.6);
        If Lv > 6 Then Lv := 6;
        If Nz < 0.22 Then Lv := MinI(Lv, 1);
        If L > 0.95 Then Lv := 7;
        SphT[I * 33 + K] := Lv;
      End;
    End;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure PRect(X1, Y1, X2, Y2, C : LongInt);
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

{ trait horizontal dans la vue (coupe a la vue et a ClipBot) }
Procedure HSpan(X1, X2, Y, C : LongInt);
Var B, X : LongInt;
Begin
  If (Y < 0) Or (Y >= ClipBot) Then Exit;
  If X1 < 0 Then X1 := 0;
  If X2 > VW - 1 Then X2 := VW - 1;
  If X1 > X2 Then Exit;
  B := (BH - 1 - Y) * BW;
  For X := X1 To X2 Do Fb[B + X] := C;
End;

Procedure DarkSpan(X1, X2, Y : LongInt);
Var B, X : LongInt;
Begin
  If (Y < 0) Or (Y >= VH) Then Exit;
  If X1 < 0 Then X1 := 0;
  If X2 > VW - 1 Then X2 := VW - 1;
  B := (BH - 1 - Y) * BW;
  For X := X1 To X2 Do Fb[B + X] := Dark[Fb[B + X]];
End;

Procedure VRect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do HSpan(X1, X2, Y, C);
End;

{ disque plein, centre et rayon reels }
Procedure DiscF(Cx, Cy, R : Double; C : LongInt);
Var Y, Y1, Y2 : LongInt; Dy, W2, W : Double;
Begin
  If R < 0.6 Then
  Begin
    HSpan(TrI(Cx), TrI(Cx), TrI(Cy), C);
    Exit;
  End;
  If (Cx + R < 0) Or (Cx - R > VW) Or (Cy + R < 0) Or (Cy - R > VH) Then Exit;
  Y1 := TrI(Cy - R); Y2 := TrI(Cy + R);
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y + 0.5 - Cy;
    W2 := R * R - Dy * Dy;
    If W2 > 0 Then
    Begin
      W := Sqrt(W2);
      HSpan(RnI(Cx - W), RnI(Cx + W) - 1, Y, C);
    End;
  End;
End;

{ ombre portee au sol : ellipse assombrie autour du point (Wx, 0, Wz) }
Procedure GroundShadow(Wx, Wz, Rad : Double);
Var D, Cx, Cy, Rx, Ry, Dy, F : Double; Y : LongInt;
Begin
  D := Wz - CamZ;
  If D < 30 Then Exit;
  Cx := CamCx + Wx * CamF / D; Cy := HorY + CamH * CamF / D;
  Rx := Rad * CamF / D; Ry := Rad * CamF * CamH / (D * D);
  If Ry < 0.6 Then Ry := 0.6;
  For Y := TrI(Cy - Ry) To TrI(Cy + Ry) Do
  Begin
    Dy := (Y + 0.5 - Cy) / Ry;
    F := 1 - Dy * Dy;
    If F > 0 Then DarkSpan(RnI(Cx - Rx * Sqrt(F)), RnI(Cx + Rx * Sqrt(F)) - 1, Y);
  End;
End;

{ texte (police 8 x FontH du VGA) dans l'image ; Sc : 1 ou 2 }
Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
            Else PRect(X + (I - 1) * 16 + K * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 + 1, Y + R * 2 + 1, C);
          End;
    End;
End;

Procedure FbTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(X + Sc, Y + Sc, S, C_SHAD, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ texte agrandi a la hauteur Hp (points), centre en Cx, dans la vue }
Procedure FbTextS(Cx, Y, Hp : LongInt; S : String; C : LongInt);
Var I, Ty, Tx, Wc, X0, B, Bit : LongInt;
Begin
  If (FontH = 0) Or (Hp < 6) Then Exit;
  Wc := Hp Div 2;
  X0 := Cx - Length(S) * Wc Div 2;
  For I := 1 To Length(S) Do
    For Ty := 0 To Hp - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + Ty * FontH Div Hp];
      If B <> 0 Then
        For Tx := 0 To Wc - 1 Do
        Begin
          Bit := Tx * 8 Div Wc;
          If (B And ($80 Shr Bit)) <> 0 Then HSpan(X0 + (I - 1) * Wc + Tx, X0 + (I - 1) * Wc + Tx, Y + Ty, C);
        End;
    End;
End;

{ ==================================================================== }
{ Rendu de l'allee en perspective                                       }
{ ==================================================================== }

Function ProjX(X, D : Double) : Double;
Begin
  ProjX := CamCx + X * CamF / D;
End;

Function ProjY(Y, D : Double) : Double;
Begin
  ProjY := HorY + (CamH - Y) * CamF / D;
End;

Function LevelOfD(D : Double) : LongInt;
Var L : LongInt;
Begin
  L := TrI((D - 140) / 130);
  If L < 0 Then L := 0;
  If L > 5 Then L := 5;
  LevelOfD := L;
End;

{ sol, mur du fond, plaques laterales : dans Back, pour la position CamZ }
Procedure RenderGround;
Const
  ArrB : Array[0..6] Of LongInt = (5, 10, 15, 20, 25, 30, 35);
  DotB : Array[0..9] Of LongInt = (3, 5, 8, 11, 14, 26, 29, 32, 35, 37);
Var Y, C, B, Lv, Zone, K, Xf, St, Y1, Y2, S, Yw : LongInt;
    D, Zw, Xa, Hw, Tz, U, X, Zp : Double;
    Rc : Array[0..7] Of LongInt;
Begin
  Yw := TrI(HorY + CamF * (CamH - 48) / (BackZ - CamZ));
  For Y := 0 To VH - 1 Do
  Begin
    B := (BH - 1 - Y) * BW;
    D := 99999;
    If Y + 0.5 > HorY Then D := CamF * CamH / (Y + 0.5 - HorY);
    Zw := CamZ + D;
    If Zw > BackZ Then
    Begin
      { mur du fond et plafond }
      If Y >= Yw Then C := C_WALL Else C := C_CEIL + MinI(7, MaxI(0, 7 - (Yw - Y) Div 6));
      For K := 0 To VW - 1 Do Fb[B + K] := C;
      Continue;
    End;
    Lv := LevelOfD(D);
    If Zw < 0 Then Zone := 0
    Else If Zw < HeadZ - 4 Then Zone := 1
    Else If Zw < PitZ Then Zone := 2
    Else Zone := 3;
    Case Zone Of
      0 :
        Begin
          Rc[0] := M_APPRA; Rc[1] := M_APPRB; Rc[2] := M_APPRA; Rc[3] := M_APPRB; Rc[4] := M_APPRB;
        End;
      1 :
        Begin
          Rc[0] := M_LANEA; Rc[1] := M_LANEB; Rc[2] := M_GUT0; Rc[3] := M_GUT1; Rc[4] := M_CAP;
        End;
      2 :
        Begin
          Rc[0] := M_DECKA; Rc[1] := M_DECKB; Rc[2] := M_GUT0; Rc[3] := M_GUT1; Rc[4] := M_CAP;
        End;
    Else
      Begin
        Rc[0] := M_PIT; Rc[1] := M_PIT; Rc[2] := M_PIT; Rc[3] := M_PIT; Rc[4] := M_CAP;
      End;
    End;
    { ligne de faute }
    If AbsF(Zw) < 1.0 Then
    Begin
      Rc[0] := M_MARK; Rc[1] := M_MARK; Rc[2] := M_MARK; Rc[3] := M_MARK;
    End;
    For K := 0 To 4 Do Rc[K] := Rc[K] * 8 + Lv;
    Xf := RnI((-CamCx * D / CamF + 32 + 2560) * 2048 + D / CamF * 1024);
    St := RnI(D / CamF * 2048);
    For K := 0 To VW - 1 Do
    Begin
      Fb[B + K] := Rc[XMat[(Xf Shr 8) And 511]];
      Xf := Xf + St;
    End;
    { fleches de visee (12 a 15 pieds) et points (7 pieds) }
    If (Zone = 1) And (Zw > 130) And (Zw < 185) Then
      For K := 0 To 6 Do
      Begin
        Tz := 180 - AbsF(ArrB[K] - 20) * 2.4;
        If (Zw <= Tz) And (Zw >= Tz - 10) Then
        Begin
          Xa := -LaneHW + (ArrB[K] - 0.5) * 1.0641;
          Hw := 0.6 * (Tz - Zw) / 10 + 0.08;
          HSpan(TrI(ProjX(Xa - Hw, D)), TrI(ProjX(Xa + Hw, D)), Y, M_MARK * 8 + Lv);
        End;
      End;
    If (Zone = 1) And (AbsF(Zw - 84) < 0.7) Then
      For K := 0 To 9 Do
      Begin
        Xa := -LaneHW + (DotB[K] - 0.5) * 1.0641;
        HSpan(TrI(ProjX(Xa - 0.4, D)), TrI(ProjX(Xa + 0.4, D)), Y, M_MARK * 8 + Lv);
      End;
    { reperes des quilles sur l'aire }
    If Zone = 2 Then
      For K := 1 To 10 Do
      Begin
        Zp := HeadZ + SpotRow[K] * RowDz;
        If AbsF(Zw - Zp) < 0.55 Then
        Begin
          Xa := SpotX[K] / 10.0;
          HSpan(TrI(ProjX(Xa - 0.55, D)), TrI(ProjX(Xa + 0.55, D)), Y, M_MARK * 8 + Lv);
        End;
      End;
  End;
  { plaques laterales (kickbacks) : plans verticaux x = +-30 po, de 700 a 790 po }
  For S := -1 To 1 Do
    If S <> 0 Then
      For K := 0 To VW - 1 Do
      Begin
        U := (K + 0.5 - CamCx) / CamF;
        If U * S > 0.0005 Then
        Begin
          D := S * GutX / U;
          Zw := CamZ + D;
          If (Zw >= KickZ) And (Zw <= BackZ) Then
          Begin
            Y1 := TrI(ProjY(42, D)); Y2 := TrI(ProjY(0, D));
            If Y1 < 0 Then Y1 := 0;
            If Y2 > VH - 1 Then Y2 := VH - 1;
            Lv := LevelOfD(D);
            For Y := Y1 To Y2 Do
            Begin
              If Y = Y1 Then C := M_GUT0 * 8 + Lv Else C := M_KICK * 8 + Lv;
              Fb[(BH - 1 - Y) * BW + K] := C;
            End;
          End;
        End;
      End;
  X := 0;
End;

{ une quille (3 D : disques le long de l'axe, profil reglementaire) }
Procedure DrawPin(K : LongInt);
Var Th, Ux, Uz, Sa, Ca, Ax, Ay, Az, Bx, By, Bz, H, D, R, Ox : Double;
    SX, SY, SR : Array[0..30] Of Double;
    I, I0, Di, Pass, Stp, N, C, Cl : LongInt;
Begin
  If (Pn[K].St = 2) Or (Pn[K].St = 3) Then
  Begin
    Th := Pi / 2; Ux := Cos(Pn[K].Phi); Uz := Sin(Pn[K].Phi);
  End
  Else
  Begin
    Th := SqrtF(Pn[K].TX * Pn[K].TX + Pn[K].TZ * Pn[K].TZ);
    If Th > 1.0E-5 Then
    Begin
      Ux := Pn[K].TX / Th; Uz := Pn[K].TZ / Th;
    End
    Else
    Begin
      Ux := 0; Uz := 1;
    End;
    If Th > Pi / 2 Then Th := Pi / 2;
  End;
  Sa := Sin(Th); Ca := Cos(Th);
  Ax := Ux * Sa; Ay := Ca; Az := Uz * Sa;
  Bx := Pn[K].X; Bz := Pn[K].Z; By := Pn[K].Y + 1.9 * Sa;
  If Pn[K].St = 3 Then By := By - 2.4;
  D := Bz - CamZ;
  If D < 40 Then Exit;
  Stp := 1;
  If PinLen * CamF / D < 22 Then Stp := 2;
  If PinLen * CamF / D < 11 Then Stp := 3;
  { ombre au sol }
  If (Pn[K].St <= 2) And (Pn[K].Y < 2) Then
  Begin
    If Pn[K].St = 2 Then
    Begin
      GroundShadow(Bx + Ux * 3, Bz + Uz * 3, 2.4);
      GroundShadow(Bx + Ux * 9, Bz + Uz * 9, 1.8);
    End
    Else GroundShadow(Bx + Ax * 5, Bz + Az * 5, 3.0);
  End;
  N := 0; I := 0;
  While I <= 30 Do
  Begin
    H := I * 0.5;
    D := Bz + Az * H - CamZ;
    If D < 20 Then D := 20;
    SX[I] := ProjX(Bx + Ax * H, D); SY[I] := ProjY(By + Ay * H, D);
    SR[I] := PinRad[I] / 100.0 * CamF / D;
    I := I + Stp;
  End;
  If Az > 0.02 Then
  Begin
    I0 := (30 Div Stp) * Stp; Di := -Stp;
  End
  Else
  Begin
    I0 := 0; Di := Stp;
  End;
  For Pass := 0 To 3 Do
  Begin
    I := I0;
    While (I >= 0) And (I <= 30) Do
    Begin
      R := SR[I];
      { bandes rouges du cou }
      If (I = 19) Or (I = 21) Or ((Stp > 1) And (I >= 19) And (I <= 21)) Then Cl := 1 Else Cl := 0;
      Case Pass Of
        0 : DiscF(SX[I], SY[I], R + 0.6, C_PINO);
        1 : If Cl <> 0 Then DiscF(SX[I], SY[I], R, C_PINR) Else DiscF(SX[I], SY[I], R, C_PINM);
        2 :
          Begin
            Ox := R * 0.22;
            If Cl <> 0 Then DiscF(SX[I] - Ox, SY[I], R * 0.72, C_PINRH) Else DiscF(SX[I] - Ox, SY[I], R * 0.72, C_PINW);
          End;
        3 : If R >= 2 Then DiscF(SX[I] - R * 0.45, SY[I], R * 0.26, C_PINH);
      End;
      I := I + Di;
    End;
  End;
  C := N;
End;

Function BallColor : LongInt;
Begin
  BallColor := C_BALL + (DispP And 3) * 8;
End;

Procedure DrawBall;
Var D, Cx, Cy, R, A, Hx, Hy, Hz, Py, Pz : Double;
    Ri, Cxi, Cyi, Dy, Dx, W, Si, Sj, B, K : LongInt;
Begin
  If (Bl.St = 4) Then Exit;
  D := Bl.Z - CamZ;
  If D < 40 Then Exit;
  If (Bl.St <= 1) And (Bl.Y >= BallR - 0.1) Then GroundShadow(Bl.X + 0.8, Bl.Z + 1.5, 5.0);
  Cx := ProjX(Bl.X, D); Cy := ProjY(Bl.Y, D); R := BallR * CamF / D;
  Ri := RnI(R); Cxi := RnI(Cx); Cyi := RnI(Cy);
  If Ri < 1 Then Ri := 1;
  B := BallColor;
  For Dy := -Ri To Ri Do
  Begin
    W := TrI(SqrtF(Ri * Ri - Dy * Dy + 0.0) + 0.3);
    Sj := 16 + Dy * 16 Div Ri;
    If Sj < 0 Then Sj := 0;
    If Sj > 32 Then Sj := 32;
    For Dx := -W To W Do
    Begin
      Si := 16 + Dx * 16 Div Ri;
      If Si < 0 Then Si := 0;
      If Si > 32 Then Si := 32;
      HSpan(Cxi + Dx, Cxi + Dx, Cyi + Dy, B + SphT[Sj * 33 + Si]);
    End;
  End;
  { trois trous qui tournent avec la boule }
  If R >= 3 Then
    For K := 0 To 2 Do
    Begin
      Case K Of
        0 : Hx := -0.16;
        1 : Hx := 0.16;
      Else
        Hx := 0;
      End;
      A := Bl.Roll + K Div 2 * 0.42;
      Hz := SqrtF(1 - Hx * Hx);
      Py := -Hz * Cos(A + 0.3); Pz := Hz * Sin(A + 0.3);
      If Pz > 0.2 Then DiscF(Cx + Hx * R, Cy + Py * R, R * 0.13 * SqrtF(Pz) + 0.3, C_HOLE);
      Hy := Py;
    End;
End;

{ rateau du balai (plaque verticale en travers de l'allee) }
Procedure DrawSweep;
Var D, X1, X2, Y1, Y2 : Double; Y, Yt, Yb, C, K, Xr : LongInt;
Begin
  D := SwZ - CamZ;
  If D < 40 Then Exit;
  X1 := ProjX(-GutX + 0.5, D); X2 := ProjX(GutX - 0.5, D);
  Y1 := ProjY(SwY + 7, D); Y2 := ProjY(SwY, D);
  Yt := TrI(Y1); Yb := TrI(Y2);
  For Y := Yt To Yb Do
  Begin
    If Y = Yt Then C := C_SW
    Else If Y = Yb Then C := C_SW + 3
    Else If Y - Yt < (Yb - Yt) Div 3 Then C := C_SW + 1
    Else C := C_SW + 2;
    HSpan(TrI(X1), TrI(X2), Y, C);
  End;
  { nervures }
  For K := -3 To 3 Do
  Begin
    Xr := TrI(ProjX(K * 8.0, D));
    For Y := Yt + 1 To Yb - 1 Do HSpan(Xr, Xr, Y, C_SW + 3);
  End;
  { bras du balai }
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      Xr := TrI(ProjX(K * (GutX - 1), D));
      For Y := TrI(ProjY(60, D)) To Yt Do HSpan(Xr - 1, Xr, Y, C_SW + 2);
    End;
End;

{ table de la machine (face avant) }
Procedure DrawTable;
Var D : Double; Y, Yt, Yb : LongInt;
Begin
  D := TabZ - CamZ;
  If D < 40 Then Exit;
  Yt := TrI(ProjY(TabY + 5, D)); Yb := TrI(ProjY(TabY, D));
  For Y := Yt To Yb Do
  Begin
    If Y = Yb Then VRect(TrI(ProjX(-27, D)), Y, TrI(ProjX(27, D)), Y, C_TAB + 1)
    Else If Y = Yt Then VRect(TrI(ProjX(-27, D)), Y, TrI(ProjX(27, D)), Y, C_TAB + 2)
    Else VRect(TrI(ProjX(-27, D)), Y, TrI(ProjX(27, D)), Y, C_TAB);
  End;
End;

{ rideau de la machine (masking unit) : bandeau au-dessus des quilles }
Procedure DrawMasking;
Var D, Fr : Double; Y, Yt, Yb, Ys1, Ys2, K, Xr, H : LongInt;
Begin
  D := MaskZ - CamZ;
  If D < 40 Then Exit;
  Yt := TrI(ProjY(110, D)); Yb := TrI(ProjY(30, D));
  If Yb < 0 Then Exit;
  Ys1 := TrI(ProjY(38, D)); Ys2 := TrI(ProjY(34, D));
  For Y := MaxI(0, Yt) To MinI(VH - 1, Yb) Do
  Begin
    Fr := (Y - Yt) / (Yb - Yt + 1);
    If (Y >= Ys1) And (Y <= Ys2) Then HSpan(0, VW - 1, Y, C_MSTR)
    Else If Y = Yb Then HSpan(0, VW - 1, Y, C_MASK + 7)
    Else HSpan(0, VW - 1, Y, C_MASK + MinI(6, TrI(Fr * 7)));
  End;
  { separations entre les allees }
  For K := -4 To 4 Do
  Begin
    Xr := TrI(ProjX(K * 64.0 + 32, D));
    For Y := MaxI(0, Yt) To Yb Do HSpan(Xr, Xr, Y, C_MASK + 7);
  End;
  { nom sur le rideau de notre allee }
  H := TrI(13 * CamF / D);
  FbTextS(TrI(CamCx) + 1, TrI(ProjY(76, D)) + 1, H, 'OS2-Zero', C_MASK + 7);
  FbTextS(TrI(CamCx), TrI(ProjY(76, D)), H, 'OS2-Zero', C_MTXT);
  H := TrI(6 * CamF / D);
  If H >= 6 Then
  Begin
    FbTextS(TrI(ProjX(-64, D)), TrI(ProjY(70, D)), H, '11', C_MTXT);
    FbTextS(TrI(CamCx), TrI(ProjY(56, D)), H, '12', C_MTXT);
    FbTextS(TrI(ProjX(64, D)), TrI(ProjY(70, D)), H, '13', C_MTXT);
  End;
End;

{ ligne de visee : la direction sans l'effet }
Procedure DrawAim;
Var Z0, X, D, A : Double; Sx, Sy, S : LongInt;
Begin
  A := Needle * AngMax * Pi / 180;
  Z0 := 24;
  While Z0 < HeadZ - 8 Do
  Begin
    X := AimX0 + Sin(A) / Cos(A) * Z0;
    If AbsF(X) > LaneHW Then Exit;
    D := Z0 - CamZ;
    Sx := TrI(ProjX(X, D)); Sy := TrI(ProjY(0, D));
    S := TrI(1.1 * CamF / D);
    If S < 1 Then S := 1;
    VRect(Sx - S Div 2, Sy - S Div 2, Sx + (S - 1) Div 2, Sy + (S - 1) Div 2, C_AIM);
    Z0 := Z0 + 24;
  End;
End;

Procedure DrawObjects;
Var Ord_, Dep : Array[0..15] Of Double;
    Id : Array[0..15] Of LongInt;
    N, I, J, T : LongInt; Tz, Pe : Double;
Begin
  N := 0;
  For I := 1 To 10 Do
    If Pn[I].St <> 0 Then
    Begin
      Id[N] := I;
      If Pn[I].St = 2 Then Dep[N] := Pn[I].Z + PinCom * Sin(Pn[I].Phi) Else Dep[N] := Pn[I].Z;
      Inc(N);
    End;
  Id[N] := 11; Dep[N] := SwZ; Inc(N);
  Id[N] := 12; Dep[N] := TabZ; Inc(N);
  Id[N] := 13; Dep[N] := MaskZ; Inc(N);
  If (Bl.St <> 4) And (Phase <> PH_SETTER) Then
  Begin
    Id[N] := 0; Dep[N] := Bl.Z; Inc(N);
  End;
  { du plus loin au plus proche }
  For I := 1 To N - 1 Do
  Begin
    J := I;
    While (J > 0) And (Dep[J - 1] < Dep[J]) Do
    Begin
      T := Id[J]; Id[J] := Id[J - 1]; Id[J - 1] := T;
      Tz := Dep[J]; Dep[J] := Dep[J - 1]; Dep[J - 1] := Tz;
      Dec(J);
    End;
  End;
  Pe := ProjY(0, PitZ - CamZ);
  For I := 0 To N - 1 Do
  Begin
    ClipBot := VH;
    Case Id[I] Of
      0 :
        Begin
          If Bl.St = 3 Then ClipBot := TrI(Pe);
          DrawBall;
        End;
      11 : DrawSweep;
      12 : DrawTable;
      13 : DrawMasking;
    Else
      Begin
        If Pn[Id[I]].St = 4 Then ClipBot := TrI(Pe);
        DrawPin(Id[I]);
      End;
    End;
  End;
  ClipBot := VH;
  Ord_[0] := 0;
End;

{ ==================================================================== }
{ Panneau (dans l'image)                                                }
{ ==================================================================== }

Procedure Bevel(X1, Y1, X2, Y2 : LongInt; Sunk : Boolean);
Var Lt, Dk : LongInt;
Begin
  If Sunk Then
  Begin
    Lt := C_DKGRAY; Dk := C_WHITE;
  End
  Else
  Begin
    Lt := C_WHITE; Dk := C_DKGRAY;
  End;
  PRect(X1, Y1, X2, Y1, Lt); PRect(X1, Y1, X1, Y2, Lt);
  PRect(X1, Y2, X2, Y2, Dk); PRect(X2, Y1, X2, Y2, Dk);
End;

Function PanelP : LongInt;
Begin
  PanelP := DispP;
End;

Procedure PanelDisc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    PRect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Function SpinText(S : LongInt) : String;
Begin
  If S = 0 Then SpinText := 'aucun'
  Else If S > 0 Then SpinText := '<- ' + IStr(S)
  Else SpinText := IStr(-S) + ' ->';
End;

Procedure DrawPanel;
Var X, Y, K, Px, Py, C, W, L, P : LongInt; S : String; Act : Boolean;
Begin
  X := PnX;
  PRect(X, 0, BW - 1, BH - 1, C_GRAY);
  Bevel(X, 0, BW - 1, BH - 1, False);
  { titre }
  FbText(X + (PnW - 7 * 16) Div 2 + 1, 4 + 1, 'Quilles', C_DKGRAY, 2);
  FbText(X + (PnW - 7 * 16) Div 2, 4, 'Quilles', C_BLUE, 2);
  P := PanelP;
  { quilleur }
  Bevel(X + 4, 40, BW - 5, 76, True);
  PRect(X + 5, 41, BW - 6, 75, C_LTGRAY);
  If (P >= 0) And (P < NPl) Then
  Begin
    PanelDisc(X + 14, 50, 6, C_BALL + P * 8 + 4);
    PanelDisc(X + 12, 48, 2, C_BALL + P * 8 + 7);
    FbText(X + 24, 42, PlName[P], C_BLACK, 1);
    If PlKind[P] > 0 Then S := 'ordi. ' + LvName[PlKind[P]]
    Else If AutoAll <> 0 Then S := 'd'#130'monstration'
    Else S := 'carreau ' + IStr(DispF);
    If PlKind[P] > 0 Then S := 'C' + IStr(DispF) + ' ' + S;
    If Length(S) > 19 Then S := Copy(S, 1, 19);
    FbText(X + 8, 58, S + '  b' + IStr(DispB), C_DKGRAY, 1);
  End;
  { diagramme des quilles debout }
  Bevel(X + 4, 80, BW - 5, 146, True);
  PRect(X + 5, 81, BW - 6, 145, C_PANEL);
  For K := 1 To 10 Do
  Begin
    Px := X + PnW Div 2 + SpotX[K] * 13 Div 100;
    Py := 92 + (3 - SpotRow[K]) * 17;
    If IsUp(K) Then
    Begin
      PanelDisc(Px, Py, 7, C_BLACK);
      PanelDisc(Px, Py, 6, C_WHITE);
      PanelDisc(Px, Py, 2, C_RED);
    End
    Else
    Begin
      PanelDisc(Px, Py, 5, C_DKGRAY);
      PanelDisc(Px, Py, 4, C_PANEL);
    End;
  End;
  { jauges }
  W := PnW - 16;
  Act := (Phase = PH_AIM) Or (Phase = PH_AIMOVE);
  If Act Then C := C_BLUE Else C := C_BLACK;
  FbText(X + 8, 150, 'Effet', C, 1);
  S := SpinText(AimSpin);
  FbText(BW - 8 - Length(S) * 8, 150, S, C, 1);
  Bevel(X + 8, 166, X + 8 + W, 174, True);
  PRect(X + 9, 167, X + 7 + W, 173, C_WHITE);
  PRect(X + 8 + W Div 2, 167, X + 8 + W Div 2, 173, C_DKGRAY);
  L := AimSpin * (W Div 2 - 2) Div 5;
  If L > 0 Then PRect(X + 8 + W Div 2 - L, 168, X + 8 + W Div 2 - 1, 172, C_BLUE)
  Else If L < 0 Then PRect(X + 9 + W Div 2, 168, X + 8 + W Div 2 - L, 172, C_BLUE);
  If Phase = PH_DIR Then C := C_BLUE Else C := C_BLACK;
  FbText(X + 8, 178, 'Direction', C, 1);
  Bevel(X + 8, 194, X + 8 + W, 202, True);
  PRect(X + 9, 195, X + 7 + W, 201, C_WHITE);
  For K := 0 To 8 Do PRect(X + 8 + K * W Div 8, 199, X + 8 + K * W Div 8, 201, C_DKGRAY);
  Px := X + 8 + W Div 2 + TrI(Needle * (W Div 2 - 2));
  PRect(Px - 1, 192, Px + 1, 203, C_RED);
  If Phase = PH_POW Then C := C_BLUE Else C := C_BLACK;
  FbText(X + 8, 206, 'Puissance', C, 1);
  S := IStr(TrI(Power * 100 + 0.5)) + ' %';
  FbText(BW - 8 - Length(S) * 8, 206, S, C, 1);
  Bevel(X + 8, 222, X + 8 + W, 230, True);
  PRect(X + 9, 223, X + 7 + W, 229, C_WHITE);
  L := TrI(Power * (W - 2));
  For K := 0 To L - 1 Do PRect(X + 9 + K, 224, X + 9 + K, 228, C_GAUGE + K * 16 Div (W - 1));
  { record }
  S := 'Record : ' + IStr(Best);
  FbText(X + (PnW - Length(S) * 8) Div 2, 234, S, C_BLUE, 1);
End;

Procedure DrawBanner;
Var W, X, Y, H : LongInt;
Begin
  If Banner = '' Then Exit;
  W := MaxI(Length(Banner) * 16, Length(Banner2) * 8) + 32;
  If W > VW - 8 Then W := VW - 8;
  H := 50;
  If Banner2 <> '' Then H := 68;
  X := (VW - W) Div 2;
  If CamZ > 300 Then Y := 34 Else Y := 104;
  VRect(X + 3, Y + 3, X + W + 2, Y + H + 2, C_SHAD);
  VRect(X, Y, X + W - 1, Y + H - 1, C_MASK + 6);
  VRect(X, Y, X + W - 1, Y + 1, C_GOLD); VRect(X, Y + H - 2, X + W - 1, Y + H - 1, C_GOLD);
  VRect(X, Y, X + 1, Y + H - 1, C_GOLD); VRect(X + W - 2, Y, X + W - 1, Y + H - 1, C_GOLD);
  FbTextSh(X + (W - Length(Banner) * 16) Div 2, Y + 9, Banner, BannerC, 2);
  If Banner2 <> '' Then FbTextSh(X + (W - Length(Banner2) * 8) Div 2, Y + 46, Banner2, C_WHITE, 1);
End;

Procedure Render;
Begin
  If CamZ <> BackCamZ Then
  Begin
    RenderGround;
    Move(Fb, Back, SizeOf(Fb));
    BackCamZ := CamZ;
  End
  Else Move(Back, Fb, SizeOf(Fb));
  ClipBot := VH;
  If (AimHelp <> 0) And ((Phase = PH_AIM) Or (Phase = PH_DIR) Or (Phase = PH_POW) Or (Phase = PH_AIMOVE)) Then
    DrawAim;
  DrawObjects;
  DrawBanner;
  If Paused <> 0 Then
  Begin
    VRect(VW Div 2 - 60, VH - 44, VW Div 2 + 60, VH - 14, C_MASK + 6);
    FbTextSh(VW Div 2 - 40, VH - 37, 'PAUSE', C_YEL, 2);
  End;
  DrawPanel;
End;

{ ==================================================================== }
{ Fenetre : feuille de pointage, barre d'etat                           }
{ ==================================================================== }

Var
  SheetDirty, Lift, AmT : LongInt;
  AmX, AmS : Double;
  PrevHit, PrevGut : LongInt;
  LastKind : LongInt;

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

Procedure BlitAll(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - BH; P[2] := OX + BW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Function FrX(F : LongInt) : LongInt;
Begin
  FrX := ShX + ShNameW + (F - 1) * ShFrW;
End;

Function FrW(F : LongInt) : LongInt;
Begin
  If F = 10 Then FrW := ShTenW Else FrW := ShFrW;
End;

{ une marque de boule centree dans la case X..X+W-1 ; rouge si split }
Procedure Mark(X, W, Y : LongInt; M : String; P, Idx, Bg : LongInt);
Var Fg : LongInt;
Begin
  If M = '' Then Exit;
  Fg := CLR_BLACK;
  If (Idx >= 0) And (Idx <= 23) Then
    If (Splits[P, Idx] <> 0) And (M <> 'X') And (M <> '/') Then Fg := CLR_RED;
  OutTxt(X + (W - 8) Div 2, Y, M, Fg, Bg);
End;

Function ShortKind(P : LongInt) : String;
Begin
  If PlKind[P] = 0 Then ShortKind := ''
  Else ShortKind := Copy(LvName[PlKind[P]], 1, 5) + '.';
End;

Procedure DrawSheet;
Var P, F, X, Y, W, S, Bg, Wd, K, Yb : LongInt; Cum, FSt : TFr; M0, M1, M2, T : String;
Begin
  W := ShNameW + 9 * ShFrW + ShTenW;
  FBar(ShX - 2, ShY - 2, ShX + W + 1, CH - 25, CLR_PALEGRAY);
  If NPl <= 0 Then Exit;
  Yb := ShY + ShHdr + NPl * ShRow;
  { en-tete }
  Y := ShY;
  FBar(ShX, Y, ShX + W - 1, Y + ShHdr - 1, CLR_PALEGRAY);
  OutTxt(ShX + 4, Y, 'Quilleur', CLR_DARKBLUE, CLR_PALEGRAY);
  For F := 1 To 10 Do
  Begin
    T := IStr(F);
    OutTxt(FrX(F) + (FrW(F) - Length(T) * 8) Div 2, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
  End;
  For P := 0 To NPl - 1 Do
  Begin
    Y := ShY + ShHdr + P * ShRow;
    CalcFrames(P, Cum, FSt);
    { nom, niveau, cumul en cours }
    If (P = CurP) And (GameOn <> 0) Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
    FBar(ShX, Y, ShX + ShNameW - 1, Y + ShRow - 1, Bg);
    OutTxt(ShX + 4, Y + 1, Copy(PlName[P], 1, 10), PlClr[P], Bg);
    OutTxt(ShX + 4, Y + 16, ShortKind(P), CLR_DARKGRAY, Bg);
    T := IStr(TotalOf(P));
    OutTxt(ShX + ShNameW - 5 - Length(T) * 8, Y + 16, T, CLR_BLACK, Bg);
    For F := 1 To 10 Do
    Begin
      X := FrX(F); Wd := FrW(F);
      If (P = CurP) And (F = CurF) And (GameOn <> 0) Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
      FBar(X, Y, X + Wd - 1, Y + ShRow - 1, Bg);
      FrameMarks(P, F, M0, M1, M2);
      S := FSt[F];
      If F < 10 Then
      Begin
        Mark(X, Wd - 20, Y, M0, P, S, Bg);
        If M1 = 'X' Then Mark(X + Wd - 20, 20, Y, M1, P, -1, Bg)
        Else Mark(X + Wd - 20, 20, Y, M1, P, S + 1, Bg);
      End
      Else
      Begin
        Mark(X + Wd - 66, 22, Y, M0, P, S, Bg);
        Mark(X + Wd - 44, 22, Y, M1, P, S + 1, Bg);
        Mark(X + Wd - 22, 22, Y, M2, P, S + 2, Bg);
      End;
      If Cum[F] >= 0 Then
      Begin
        T := IStr(Cum[F]);
        OutTxt(X + (Wd - Length(T) * 8) Div 2, Y + 16, T, CLR_BLACK, Bg);
      End;
      { petites cases }
      If F < 10 Then
      Begin
        FBar(X + Wd - 20, Y, X + Wd - 20, Y + 15, CLR_DARKGRAY);
        FBar(X + Wd - 20, Y + 15, X + Wd - 1, Y + 15, CLR_DARKGRAY);
      End
      Else
        For K := 0 To 2 Do
        Begin
          FBar(X + Wd - 66 + K * 22, Y, X + Wd - 66 + K * 22, Y + 15, CLR_DARKGRAY);
          FBar(X + Wd - 66 + K * 22, Y + 15, X + Wd - 1, Y + 15, CLR_DARKGRAY);
        End;
    End;
    FBar(ShX, Y, ShX + W - 1, Y, CLR_BLACK);
  End;
  { grille }
  FBar(ShX + ShNameW, ShY, ShX + ShNameW, Yb, CLR_BLACK);
  For F := 2 To 10 Do FBar(FrX(F), ShY, FrX(F), Yb, CLR_BLACK);
  Edge(ShX - 1, ShY - 1, ShX + W, Yb, CLR_BLACK, CLR_BLACK);
  Edge(ShX - 2, ShY - 2, ShX + W + 1, Yb + 1, CLR_DARKGRAY, CLR_WHITE);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  Render;
  BlitAll(Hps);
  NeedRender := 0;
  DrawSheet;
  SheetDirty := 0;
  DrawStatus;
  LastMsg := Msg;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ mise a jour de ce qui a change (appelee a chaque tic) }
Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If (NeedRender = 0) And (SheetDirty = 0) And (Msg = LastMsg) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If NeedRender <> 0 Then
  Begin
    Render;
    BlitAll(Hps);
    NeedRender := 0;
  End;
  If SheetDirty <> 0 Then
  Begin
    DrawSheet;
    SheetDirty := 0;
  End;
  If Msg <> LastMsg Then
  Begin
    DrawStatus;
    LastMsg := Msg;
  End;
  Dummy := WinReleasePS(Hps);
End;

Procedure SetMsg(S : String);
Begin
  Msg := S;
End;

{ ==================================================================== }
{ Deroulement de la partie                                              }
{ ==================================================================== }

Function MedalName(M : LongInt) : String;
Begin
  Case M Of
    1 : MedalName := 'or';
    2 : MedalName := 'argent';
  Else
    MedalName := 'bronze';
  End;
End;

Function AnyHuman : Boolean;
Var P : LongInt; R : Boolean;
Begin
  R := False;
  For P := 0 To NPl - 1 Do If PlKind[P] = 0 Then R := True;
  AnyHuman := R;
End;

{ meilleur pointage d'un quilleur humain (-1 : aucun) }
Function BestHuman : LongInt;
Var P, B : LongInt;
Begin
  B := -1;
  For P := 0 To NPl - 1 Do If PlKind[P] = 0 Then B := MaxI(B, TotalOf(P));
  BestHuman := B;
End;

Function Played : Boolean;
Var P : LongInt; R : Boolean;
Begin
  R := False;
  For P := 0 To NPl - 1 Do If NR[P] > 0 Then R := True;
  Played := R;
End;

Function GameRunning : Boolean;
Begin
  GameRunning := (GameOn <> 0) And Played And (AutoAll = 0);
End;

{ fin de partie pour GAMERS.DLL : 1 gagnee, 0 perdue, 2 abandonnee }
Procedure Report(Res : LongInt);
Var Sec, Sc : LongInt;
Begin
  If (Reported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Then Exit;
  Reported := 1;
  Sc := MaxI(0, BestHuman);
  Sec := (NowMs - GameStartMs) Div 1000;
  If (Sec < 0) Or (Sec > 86400) Then Sec := 0;
  Dummy := DllCall(FnGmEnd, GmId, Sc, Res, Sec);
End;

Procedure PlaceBall;
Begin
  FillChar(Bl, SizeOf(Bl), 0);
  Bl.X := AimX0; Bl.Z := -8; Bl.Y := BallR; Bl.St := 0;
End;

Procedure AimMsg;
Begin
  SetMsg(PlName[CurP] + ', carreau ' + IStr(CurF) + ', boule ' + IStr(CurB) + ' : ' + #26 + #27 + ' position, ' +
         #24 + #25 + ' effet, Espace : lancer.');
End;

Procedure StartTurn;
Var S : String;
Begin
  DispP := CurP; DispF := CurF; DispB := CurB;
  CamZ := CamZ0;
  Banner := ''; Banner2 := '';
  AimX0 := PlX0[CurP]; AimSpin := PlSpin[CurP]; Needle := 0; Power := 0; GaugeT := 0;
  PlaceBall;
  PhMs := 0;
  S := PlName[CurP] + ', carreau ' + IStr(CurF) + ', boule ' + IStr(CurB);
  If (PlKind[CurP] = 0) And (AutoAll = 0) Then
  Begin
    Phase := PH_AIM;
    AimMsg;
  End
  Else
  Begin
    Phase := PH_THINK;
    AiPlan(CurP);
    If PlKind[CurP] > 0 Then SetMsg(S + ' : l''ordinateur (' + LvName[PlKind[CurP]] + ') r' + #130 + 'fl' + #130 + 'chit...')
    Else SetMsg(S + ' : d' + #130 + 'monstration (une touche : jouer).');
  End;
  NeedRender := 1; SheetDirty := 1;
End;

Procedure StartGame;
Begin
  ResetScores;
  RackPins;
  GmId := -1; Reported := 0; GameStartMs := NowMs;
  Paused := 0; OverPending := 0;
  StartTurn;
  Redraw;
End;

{ lancer (humain ou ordinateur) }
Procedure Launch(X0, AngD, Pw : Double; Spin : LongInt);
Begin
  If (GmId < 0) And (Reported = 0) And (AutoAll = 0) And (PlKind[CurP] = 0) And (FnGmStart <> 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    GameStartMs := NowMs;
  End;
  PlX0[CurP] := X0; PlSpin[CurP] := Spin;
  Throw(X0, AngD, PowSpeed(Pw), Spin);
  PrevHit := 0; PrevGut := 0;
  PhysAcc := 0;
  Phase := PH_ROLL; PhMs := 0;
  PlaySnd(SN_ROLL);
  SetMsg(PlName[CurP] + ' lance (' + IStr(TrI(PowSpeed(Pw) * 0.0568 + 0.5)) + ' mi/h, effet ' + SpinText(Spin) +
         ')... Espace : voir le r' + #130 + 'sultat.');
  NeedRender := 1;
End;

Function PinList(M : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 1 To 10 Do
    If (M And (1 Shl (K - 1))) <> 0 Then
    Begin
      If S <> '' Then S := S + '-';
      S := S + IStr(K);
    End;
  PinList := S;
End;

{ fin du roulement : compte, marque, bandeau }
Procedure EndRoll;
Var K, Mask, Kind, Fresh, P, Over : LongInt; Spare, Split : Boolean;
Begin
  P := CurP;
  K := CountDown;
  Mask := UpMask;
  Fresh := RackFull;
  Spare := (Fresh = 0) And (Mask = 0);
  Split := (Fresh <> 0) And (K < 10) And IsSplit(Mask);
  If Split And (NR[P] <= 23) Then Splits[P, NR[P]] := 1;
  Banner2 := '';
  BannerC := C_WHITE;
  If (Fresh <> 0) And (K = 10) Then
  Begin
    Inc(Streak[P]);
    Case Streak[P] Of
      1 : Banner := 'ABAT !';
      2 : Banner := 'DOUBLE !';
      3 : Banner := 'DINDE !';
    Else
      Banner := IStr(Streak[P]) + ' ABATS DE SUITE !';
    End;
    Banner2 := 'Abat : ' + PlName[P];
    BannerC := C_GOLD;
    PlaySnd(SN_STRIKE);
    PadRumble(32000, 32000, 12);
  End
  Else
  Begin
    Streak[P] := 0;
    If Spare Then
    Begin
      Banner := 'R' + #144 + 'SERVE !';
      Banner2 := 'R' + #130 + 'serve : ' + PlName[P];
      BannerC := C_YEL;
      PlaySnd(SN_SPARE);
      PadRumble(20000, 20000, 8);
    End
    Else If Split Then
    Begin
      Banner := 'SPLIT ' + PinList(Mask);
      Banner2 := IStr(K) + ' quilles : fourchette ' + PinList(Mask);
      BannerC := C_GAUGE + 15;
      PlaySnd(SN_SPLIT);
    End
    Else If (K = 0) And (EvGutter <> 0) Then
    Begin
      Banner := 'DALOT';
      Banner2 := 'La boule est tomb' + #130 + 'e dans le dalot.';
      BannerC := C_LTGRAY;
    End
    Else If K = 0 Then Banner := 'AUCUNE QUILLE'
    Else If K = 1 Then Banner := '1 QUILLE'
    Else Banner := IStr(K) + ' QUILLES';
    If (Banner2 = '') And (Mask <> 0) And (K > 0) Then Banner2 := 'Restent : ' + PinList(Mask);
  End;
  Kind := 0;
  Over := AfterThrow(K, Kind);
  If (Over <> 0) And (TotalOf(P) = 300) Then
  Begin
    Banner := 'PARTIE PARFAITE !';
    Banner2 := PlName[P] + ' : 300 points';
    BannerC := C_GOLD;
  End;
  BannerMs := 0;
  SetKind := Kind; OverPending := Over;
  Phase := PH_RESULT; PhMs := 0;
  SetMsg(PlName[P] + ' : ' + IStr(K) + ' quille(s). Total : ' + IStr(TotalOf(P)) + '.');
  SheetDirty := 1; NeedRender := 1;
End;

Procedure GameOver;
Var P, B, N, Hb, Medal, AllHuman : LongInt; S, R : String;
Begin
  Phase := PH_OVER; PhMs := 0;
  B := -1; N := 0;
  For P := 0 To NPl - 1 Do B := MaxI(B, TotalOf(P));
  S := '';
  For P := 0 To NPl - 1 Do
    If TotalOf(P) = B Then
    Begin
      If S <> '' Then S := S + ', ';
      S := S + PlName[P];
      Inc(N);
    End;
  If B = 300 Then Banner := 'PARTIE PARFAITE !' Else Banner := 'PARTIE TERMIN' + #144 + 'E';
  BannerC := C_GOLD;
  If NPl = 1 Then Banner2 := PlName[0] + ' : ' + IStr(B) + ' points'
  Else If N > 1 Then Banner2 := Copy('Egalit' + #130 + ' : ' + S, 1, 50) + ' (' + IStr(B) + ')'
  Else Banner2 := Copy(S, 1, 30) + ' gagne avec ' + IStr(B) + ' points';
  Hb := BestHuman;
  If (AutoAll = 0) And (Hb >= 0) Then
  Begin
    If Hb > Best Then Best := Hb;
    Medal := 0;
    If Hb >= 200 Then Medal := 1
    Else If Hb >= 150 Then Medal := 2
    Else If Hb >= 100 Then Medal := 3;
    If (Medal > 0) And (GmId >= 0) And (Reported = 0) And (FnGmAward <> 0) Then
    Begin
      If Hb = 300 Then R := 'Partie parfaite (300)'
      Else R := 'Partie de ' + IStr(Hb) + ' (' + IStr(NPl) + ' quilleur(s))';
      Dummy := DllCall(FnGmAward, GmId, Medal, Z(R), Hb);
    End;
    { gagnee : le meilleur humain a le plus haut pointage contre l'ordinateur,
      ou 150 et plus entre humains seulement }
    AllHuman := 1;
    For P := 0 To NPl - 1 Do If PlKind[P] > 0 Then AllHuman := 0;
    If AllHuman <> 0 Then
    Begin
      If Hb >= 150 Then Report(1) Else Report(0);
    End
    Else If Hb >= B Then Report(1)
    Else Report(0);
    S := 'Partie termin' + #130 + 'e : ' + IStr(Hb) + ' points';
    If Medal > 0 Then S := S + ', troph' + #130 + 'e d''' + MedalName(Medal);
    SetMsg(S + '. F2 : nouvelle partie, F3 : rejouer.');
  End
  Else SetMsg('Partie termin' + #130 + 'e. F2 : nouvelle partie, F3 : rejouer.');
  If GmMod <> 0 Then Best := MaxI(Best, GmBest);
  PlaySnd(SN_OVER);
  PadRumble(25000, 25000, 20);
  SheetDirty := 1; NeedRender := 1;
End;

{ ---- machine (balai et table) ---- }

Function Lerp(A, B, T : Double) : Double;
Begin
  If T < 0 Then T := 0;
  If T > 1 Then T := 1;
  Lerp := A + (B - A) * T;
End;

Procedure LiftPins(H : Double);
Var K : LongInt;
Begin
  For K := 1 To 10 Do
    If (Pn[K].St = 1) And (Pn[K].Up0 = 2) Then Pn[K].Y := H;
End;

{ les quilles debout sont prises par la table (Up0 = 2) }
Procedure GrabPins;
Var K : LongInt;
Begin
  For K := 1 To 10 Do
    If Pn[K].St <> 0 Then
    Begin
      If IsUp(K) Then
      Begin
        Pn[K].Up0 := 2;
        Pn[K].TX := 0; Pn[K].TZ := 0; Pn[K].WX := 0; Pn[K].WZ := 0; Pn[K].VX := 0; Pn[K].VZ := 0;
        Pn[K].VY := 0; Pn[K].Rest := 1;
      End
      Else Pn[K].Up0 := 0;
      If Pn[K].St = 4 Then Pn[K].St := 0;
    End;
End;

{ le rateau pousse le bois mort vers la fosse }
Procedure SweepPush;
Var K : LongInt; F : Double;
Begin
  For K := 1 To 10 Do
    If (Pn[K].St <> 0) And (Pn[K].Up0 <> 2) Then
    Begin
      If Pn[K].St = 3 Then Pn[K].St := 0
      Else
      Begin
        F := Pn[K].Z;
        If Pn[K].St = 2 Then F := F + PinCom * Sin(Pn[K].Phi) + 3;
        If F < SwZ + 3 Then Pn[K].Z := Pn[K].Z + (SwZ + 3 - F);
        If Pn[K].Z > PitZ + 2 Then Pn[K].St := 0;
      End;
    End;
End;

Procedure SetterDone;
Var K : LongInt;
Begin
  SwY := 62; SwZ := SwZ0; TabY := 62;
  If SetKind = 2 Then RackPins
  Else
    For K := 1 To 10 Do
      If Pn[K].Up0 = 2 Then
      Begin
        Pn[K].Y := 0; Pn[K].Up0 := 1;
      End
      Else Pn[K].St := 0;
  Bl.St := 4;
  Phase := PH_CAMBACK; PhMs := 0; CamFrom := CamZ;
  NeedRender := 1;
End;

Procedure StartSetter;
Var K : LongInt;
Begin
  Phase := PH_SETTER; PhMs := 0; SetT := 0; SetRacked := 0;
  SwY := 62; SwZ := SwZ0; TabY := 62;
  Bl.St := 4;
  GrabPins;
  If SetKind = 2 Then
    For K := 1 To 10 Do Pn[K].Up0 := 0;
  PlaySnd(SN_SETTER);
  NeedRender := 1;
End;

{ animation de la machine : T en secondes }
Procedure SetterStep(T : Double);
Var K : LongInt; U : Double;
Begin
  SetT := T;
  If SetKind = 1 Then
  Begin
    { relever les quilles debout, balayer, reposer }
    SwY := Lerp(62, 0, T / 0.4); SwZ := SwZ0; TabY := 62;
    If T > 0.4 Then TabY := Lerp(62, 15, (T - 0.4) / 0.4);
    If T > 0.8 Then
    Begin
      U := Lerp(0, 14, (T - 0.8) / 0.3);
      TabY := 15 + U; LiftPins(U);
    End;
    If T > 1.1 Then
    Begin
      SwZ := Lerp(SwZ0, SwZ1, (T - 1.1) / 0.6);
      SweepPush;
    End;
    If T > 1.7 Then SwZ := Lerp(SwZ1, SwZ0, (T - 1.7) / 0.4);
    If T > 2.1 Then
    Begin
      U := Lerp(14, 0, (T - 2.1) / 0.3);
      TabY := 15 + U; LiftPins(U);
    End;
    If T > 2.4 Then
    Begin
      TabY := Lerp(15, 62, (T - 2.4) / 0.3);
      SwY := Lerp(0, 62, (T - 2.4) / 0.3);
    End;
    If T >= 2.7 Then SetterDone;
  End
  Else
  Begin
    { tout balayer et descendre un nouveau jeu de dix quilles }
    SwY := Lerp(62, 0, T / 0.4); SwZ := SwZ0; TabY := 62;
    If T > 0.4 Then
    Begin
      SwZ := Lerp(SwZ0, SwZ1, (T - 0.4) / 0.6);
      SweepPush;
    End;
    If T > 1.0 Then SwZ := Lerp(SwZ1, SwZ0, (T - 1.0) / 0.4);
    If T > 1.4 Then
    Begin
      If SetRacked = 0 Then
      Begin
        RackPins;
        For K := 1 To 10 Do Pn[K].Up0 := 2;
        SetRacked := 1;
      End;
      U := Lerp(47, 0, (T - 1.4) / 0.5);
      TabY := 15 + U; LiftPins(U);
    End;
    If T > 1.9 Then
    Begin
      TabY := Lerp(15, 62, (T - 1.9) / 0.25);
      SwY := Lerp(0, 62, (T - 1.9) / 0.25);
    End;
    If T >= 2.15 Then SetterDone;
  End;
  NeedRender := 1;
End;

Procedure SkipSetter;
Begin
  If SetKind = 1 Then
  Begin
    GrabPins;
    SwZ := SwZ1; SweepPush;
  End;
  SetterDone;
  CamZ := CamZ0;
End;

Function TriW(U : Double) : Double;
Begin
  U := U - TrI(U);
  If U < 0.25 Then TriW := 4 * U
  Else If U < 0.75 Then TriW := 2 - 4 * U
  Else TriW := 4 * U - 4;
End;

Function Saw(U : Double) : Double;
Begin
  U := U - TrI(U);
  If U < 0.5 Then Saw := 2 * U Else Saw := 2 - 2 * U;
End;

Function SpeedF : Double;
Begin
  If FastSet <> 0 Then SpeedF := 2.0 Else SpeedF := 1.0;
End;

{ une boule humaine : Espace, Entree ou un clic }
Procedure Action;
Begin
  Case Phase Of
    PH_AIM :
      Begin
        Phase := PH_DIR; GaugeT := 0; Needle := 0;
        PlaySnd(SN_CLICK);
        SetMsg('Direction : Espace pour arr' + #136 + 'ter l''aiguille (' + #144 + 'chap : revenir).');
      End;
    PH_DIR :
      Begin
        Phase := PH_POW; GaugeT := 0; Power := 0;
        PlaySnd(SN_CLICK);
        SetMsg('Puissance : Espace pour lancer la boule (' + #144 + 'chap : revenir).');
      End;
    PH_POW : Launch(AimX0, Needle * AngMax, Power, AimSpin);
    PH_ROLL :
      If SimT > 0.3 Then
      Begin
        Dummy := RunSim(9.0);
        EndRoll;
      End;
    PH_RESULT : PhMs := 999999;
    PH_SETTER : SkipSetter;
    PH_OVER : If PhMs > 800 Then StartGame;
  End;
  NeedRender := 1;
End;

Procedure Back_;
Begin
  If (Phase = PH_DIR) Or (Phase = PH_POW) Then
  Begin
    Phase := PH_AIM; Needle := 0; Power := 0;
    AimMsg;
    NeedRender := 1;
  End;
End;

Procedure MoveAim(D : Double);
Begin
  If Phase <> PH_AIM Then Exit;
  AimX0 := ClampF(AimX0 + D, -(LaneHW - BallR - 0.25), LaneHW - BallR - 0.25);
  PlaceBall;
  NeedRender := 1;
End;

Procedure SetSpin(S : LongInt);
Begin
  If Phase <> PH_AIM Then Exit;
  If S > 5 Then S := 5;
  If S < -5 Then S := -5;
  AimSpin := S;
  NeedRender := 1;
End;

{ avance du jeu de Ms millisecondes }
Procedure Advance(Ms : LongInt);
Var N, K : LongInt; Dt, T : Double;
Begin
  Dt := Ms / 1000.0;
  PhMs := PhMs + Ms;
  Case Phase Of
    PH_DIR :
      Begin
        GaugeT := GaugeT + Dt;
        Needle := TriW(GaugeT / DirPeriod);
        NeedRender := 1;
      End;
    PH_POW :
      Begin
        GaugeT := GaugeT + Dt;
        Power := Saw(GaugeT / PowPeriod);
        NeedRender := 1;
      End;
    PH_THINK :
      Begin
        If AiEvalOne And (PhMs >= 500) Then
        Begin
          AiFinish;
          AmX := AimX0; AmS := AimSpin;
          Phase := PH_AIMOVE; PhMs := 0;
        End;
      End;
    PH_AIMOVE :
      Begin
        T := PhMs / 1000.0 * SpeedF;
        AimX0 := Lerp(AmX, AiX0, T / 0.6);
        AimSpin := RnI(Lerp(AmS, AiSpin, T / 0.6));
        PlaceBall;
        If T > 0.6 Then Needle := Lerp(0, AiAng / AngMax, (T - 0.6) / 0.6);
        If T > 1.2 Then Power := Lerp(0, AiPw, (T - 1.2) / 0.5);
        If T >= 1.9 Then
        Begin
          AimX0 := AiX0; AimSpin := AiSpin; Needle := AiAng / AngMax; Power := AiPw;
          Launch(AiX0, AiAng, AiPw, AiSpin);
        End;
        NeedRender := 1;
      End;
    PH_ROLL :
      Begin
        PhysAcc := PhysAcc + Dt;
        N := 0;
        While (PhysAcc >= PDt) And (N < 48) Do
        Begin
          PhysStep;
          PhysAcc := PhysAcc - PDt;
          Inc(N);
        End;
        If PhysAcc > PDt Then PhysAcc := 0;
        If (EvHit <> 0) And (PrevHit = 0) Then
        Begin
          PrevHit := 1;
          If CountDown >= 5 Then PlaySnd(SN_CRASH) Else PlaySnd(SN_CLACK);
          PadRumble(16000, 16000, 5);
        End;
        If (EvGutter <> 0) And (PrevGut = 0) Then
        Begin
          PrevGut := 1;
          PlaySnd(SN_GUTTER);
        End;
        If (CamFollow <> 0) And (Bl.St >= 1) And (Bl.St <= 2) Then
          CamZ := RnI(ClampF(Bl.Z - 150, CamZ0, CamZ1));
        If AtRest Or (SimT >= 9.0) Then EndRoll;
        NeedRender := 1;
      End;
    PH_RESULT :
      If PhMs >= TrI(1500 / SpeedF) Then
      Begin
        If OverPending <> 0 Then
        Begin
          Phase := PH_CAMBACK; PhMs := 0; CamFrom := CamZ;
        End
        Else StartSetter;
      End;
    PH_SETTER : SetterStep(PhMs / 1000.0 * SpeedF);
    PH_CAMBACK :
      Begin
        T := PhMs / 600.0;
        If CamFrom <= CamZ0 Then T := 1;
        CamZ := RnI(Lerp(CamFrom, CamZ0, T));
        NeedRender := 1;
        If T >= 1 Then
        Begin
          CamZ := CamZ0;
          If OverPending <> 0 Then
          Begin
            OverPending := 0;
            GameOver;
          End
          Else StartTurn;
        End;
      End;
    PH_OVER :
      If (AutoAll <> 0) And (PhMs > 6000) Then StartGame;
  End;
  K := 0;
End;

{ ==================================================================== }
{ Boites d'aide                                                         }
{ ==================================================================== }

Procedure ShowRules;
Begin
  LClr;
  LAdd('Bowling ' + #133 + ' 10 quilles, de 1 ' + #133 + ' 4 quilleurs (humains ou ordinateur).' + #13#10#13#10);
  LAdd('Dix carreaux ; ' + #133 + ' chaque carreau, deux boules pour abattre les dix quilles. Les quilles ');
  LAdd('debout restent pour la deuxi' + #138 + 'me boule ; la machine balaie les autres.' + #13#10#13#10);
  LAdd('Abat (X) : dix quilles ' + #133 + ' la premi' + #138 + 're boule ; vaut 10 plus les deux boules suivantes.' + #13#10);
  LAdd('R' + #130 + 'serve (/) : dix quilles en deux boules ; vaut 10 plus la boule suivante.' + #13#10);
  LAdd('Dixi' + #138 + 'me carreau : un abat ou une r' + #130 + 'serve donne une troisi' + #138 + 'me boule.' + #13#10);
  LAdd('Split (en rouge) : la quille 1 est tomb' + #130 + 'e et les quilles restantes sont s' + #130 + 'par' + #130 + 'es.' + #13#10#13#10);
  LAdd('La boule glisse sur l''huile puis prend son effet vers 23 pieds. Pour les abats, visez la poche ');
  LAdd('(entre les quilles 1 et 3) avec un peu d''effet vers la gauche.' + #13#10#13#10);
  LAdd('Partie parfaite : douze abats, 300 points. Troph' + #130 + 'es : or ' + #133 + ' 200, argent ' + #133 + ' 150, ');
  LAdd('bronze ' + #133 + ' 100.');
  Dummy := LMsgBox('R' + #138 + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowScoring;
Begin
  LClr;
  LAdd('Calcul du pointage' + #13#10#13#10);
  LAdd('Chaque carreau montre les boules dans ses petites cases (X : abat, / : r' + #130 + 'serve, ');
  LAdd('- : aucune quille) et, dessous, le cumul de la partie. Le cumul d''un abat ou d''une r' + #130 + 'serve ');
  LAdd('n''est connu qu''apr' + #138 + 's les boules de prime.' + #13#10#13#10);
  LAdd('Exemples :' + #13#10);
  LAdd('  X | 3 4         ->  17, 24' + #13#10);
  LAdd('  7 / | 5 2       ->  15, 22' + #13#10);
  LAdd('  X | X | X       ->  30 au premier carreau' + #13#10);
  LAdd('  douze abats     ->  300 (partie parfaite)' + #13#10);
  LAdd('  5 / partout, 5  ->  150' + #13#10);
  LAdd('  9 - partout     ->  90' + #13#10#13#10);
  LAdd('A c' + #147 + 't' + #130 + ' du nom : le niveau (pour l''ordinateur) et le pointage connu.');
  Dummy := LMsgBox('Calcul du pointage', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl' + #138 + 'ches gauche et droite : position de d' + #130 + 'part (ou un clic dans le bas de l''all' + #130 + 'e).' + #13#10);
  LAdd('Fl' + #138 + 'ches haut et bas : effet, de 5 vers la gauche ' + #133 + ' 5 vers la droite (ou un clic sur la jauge Effet).' + #13#10);
  LAdd('Espace, Entr' + #130 + 'e ou un clic : d' + #130 + 'marrer puis arr' + #136 + 'ter la jauge de direction, puis ');
  LAdd('celle de puissance : la boule part.' + #13#10);
  LAdd(#144 + 'chap : revenir au placement. Pendant le roulement, Espace : r' + #130 + 'sultat imm' + #130 + 'diat ; ');
  LAdd('pendant la machine, Espace : passer.' + #13#10);
  LAdd('P ou Pause : pause. F1 : r' + #138 + 'gles. F2 : nouvelle partie. F3 : rejouer avec les m' + #136 + 'mes quilleurs.' + #13#10#13#10);
  LAdd('Manette (menu Manette) : croix ou stick gauche : position et effet ; A : comme Espace ; ');
  LAdd('B : comme ' + #144 + 'chap ; Menu : pause ; Affichage : rejouer.');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Quilles pour OS2-Zero' + #13#10#13#10);
  LAdd('Bowling ' + #133 + ' 10 quilles en perspective : physique des quilles, effet de la boule, machine, ');
  LAdd('feuille de pointage, de 1 ' + #133 + ' 4 quilleurs et quatre niveaux pour l''ordinateur.' + #13#10#13#10);
  LAdd('D''apr' + #138 + 's le prototype BOWLING.PAS du d' + #130 + 'p' + #147 + 't 7iles.' + #13#10);
  LAdd('Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := LMsgBox('A propos de Quilles', MB_OK Or MB_INFORMATION);
End;

Procedure RunStats;
Var Res : Array[0..1] Of LongInt; P : String; Rc : LongInt;
Begin
  P := 'C:\GAMESTAT.EXE';
  PutZ(LongInt(@ArgBuf), P);
  WrB(LongInt(@ArgBuf) + Length(P) + 1, 0);
  WrB(LongInt(@ArgBuf) + Length(P) + 2, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z2(P));
  If Rc <> 0 Then Dummy := Ask('Statistiques de jeu (GAMESTAT.EXE) introuvable.', GameName, MB_OK Or MB_WARNING);
  WasActive := 0;
End;

Procedure PadStatus;
Var R, N, K : LongInt; S : String;
Begin
  LClr;
  If GpMod = 0 Then LAdd('GAMEPAD.DLL est introuvable : le jeu se joue au clavier et ' + #133 + ' la souris.')
  Else If PadOk = 0 Then LAdd('GAMEPAD.DLL est charg' + #130 + 'e, mais aucun contr' + #147 + 'leur USB n''est utilisable.')
  Else
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
    N := DllCall(FnCount, 0, 0, 0, 0);
    LAdd('Manette choisie : ' + IStr(PadIdx + 1) + #13#10);
    If (R = 0) And (GpSt[0] = 1) Then LAdd('Connexion : branch' + #130 + 'e.' + #13#10)
    Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + '.' + #13#10);
    If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
    Begin
      S := '';
      K := 192;
      While (K < 255) And (GpInf[K] <> 0) Do
      Begin
        S := S + Chr(GpInf[K]);
        Inc(K);
      End;
      LAdd('Nom : ' + S + #13#10);
    End;
    LAdd('Manettes connues : ' + IStr(N) + '.');
  End;
  Dummy := LMsgBox(#144 + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Boite de dialogue des quilleurs                                       }
{ ==================================================================== }

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH, DlgN : LongInt;
  DlgDone : Boolean;
  HCnt : Array[1..4] Of LongInt;
  HName, HNum : Array[0..3] Of LongInt;
  HKind : Array[0..3, 0..4] Of LongInt;
  DKind : Array[0..3] Of LongInt;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var K : LongInt;
Begin
  For K := 0 To 259 Do TxtBuf[K] := 0;
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh : LongInt;
Begin
  DlgDone := False; DlgRes := 2; DlgW := W; DlgH := H;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('BowDlg'), Z(Title), 0, 0, 0, LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP, MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP, Id, 0, 0);
End;

Function DLabel(T : String; X, Y, W : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0);
  Gray(H);
  DLabel := H;
End;

Function DRadio(T : String; X, Y, W, Id : LongInt; First : Boolean) : LongInt;
Var H, St : LongInt;
Begin
  St := BS_AUTORADIOBUTTON;
  If First Then St := St Or WS_GROUP Or WS_TABSTOP;
  H := DMake(WC_BUTTON, T, St, X, Y, W, 22, Id);
  Gray(H);
  DRadio := H;
End;

Procedure DButtons(OkText : String);
Begin
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
End;

{ lignes actives selon le nombre de quilleurs }
Procedure DlgRows(N : LongInt);
Var I, K, En : LongInt;
Begin
  DlgN := N;
  For I := 0 To 3 Do
  Begin
    If I < N Then En := 1 Else En := 0;
    Dummy := WinEnableWindow(HName[I], En);
    Dummy := WinEnableWindow(HNum[I], En);
    For K := 0 To 4 Do Dummy := WinEnableWindow(HKind[I, K], En);
  End;
End;

Function DefName(I : LongInt) : String;
Begin
  Case I Of
    0 : If PlayerNm <> '' Then DefName := Copy(PlayerNm, 1, 12) Else DefName := 'Joueur 1';
    1 : DefName := 'Ordinateur';
    2 : DefName := 'Robot';
  Else
    DefName := 'Automate';
  End;
End;

Procedure DlgOk;
Var I, K : LongInt; S : String;
Begin
  NPl := DlgN;
  For I := 0 To 3 Do
  Begin
    S := CtlText(HName[I]);
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    If S = '' Then S := 'Quilleur ' + IStr(I + 1);
    PlName[I] := Copy(S, 1, 12);
    PlKind[I] := DKind[I];
  End;
  DlgRes := 1; DlgDone := True;
End;

Function DlgProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Id : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Rc[1] := 46; Rc[3] := 47; Rc[0] := 8; Rc[2] := Rc[2] - 8;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[1] := 45; Rc[3] := 46;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1);
        { les boutons radio sont tenus ici (un groupe par ligne) }
        If (Id >= 111) And (Id <= 114) And (Hi16(Mp1) = BN_CLICKED) Then
        Begin
          For Fl := 1 To 4 Do Dummy := WinSendMsg(HCnt[Fl], BM_SETCHECK, Ord(Fl = Id - 110), 0);
          DlgRows(Id - 110);
        End;
        If (Id >= 130) And (Id <= 149) And (Hi16(Mp1) = BN_CLICKED) Then
        Begin
          Fl := (Id - 130) Div 5;
          DKind[Fl] := (Id - 130) Mod 5;
          For Vk := 0 To 4 Do Dummy := WinSendMsg(HKind[Fl, Vk], BM_SETCHECK, Ord(Vk = DKind[Fl]), 0);
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : DlgOk;
        2 :
          Begin
            DlgRes := 2; DlgDone := True;
          End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2)
        Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then DlgOk
        Else If Vk = VK_ESC Then
        Begin
          DlgRes := 2; DlgDone := True;
        End
        Else DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

Const
  KindX : Array[0..4] Of LongInt = (164, 244, 340, 418, 496);
  KindW : Array[0..4] Of LongInt = (76, 92, 74, 74, 92);

{ rend True si l'utilisateur a choisi OK (NPl, PlName et PlKind sont remplis) }
Function PlayersDialog : Boolean;
Var I, K, Y : LongInt; Q : Boolean;
Begin
  PlayersDialog := False;
  If Not DlgCreate('Quilleurs', 596, 268) Then Exit;
  Modal := 1;
  PadQuiet;
  Dummy := DLabel('Nombre de quilleurs :', 12, 10, 170);
  For I := 1 To 4 Do HCnt[I] := DRadio(IStr(I), 190 + (I - 1) * 50, 10, 44, 110 + I, I = 1);
  Dummy := DLabel('Nom', 40, 44, 100);
  Dummy := DLabel('Qui lance la boule', 164, 44, 300);
  For I := 0 To 3 Do
  Begin
    Y := 72 + I * 34;
    HNum[I] := DLabel(IStr(I + 1) + '.', 12, Y, 24);
    HName[I] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or WS_GROUP, 40, Y, 112, 22, 120 + I);
    Dummy := WinSendMsg(HName[I], EM_SETTEXTLIMIT, 12, 0);
    If PlName[I] <> '' Then Dummy := WinSetWindowText(HName[I], Z(PlName[I]))
    Else Dummy := WinSetWindowText(HName[I], Z(DefName(I)));
    For K := 0 To 4 Do
      HKind[I, K] := DRadio(LvName[K], KindX[K], Y, KindW[K], 130 + I * 5 + K, K = 0);
    DKind[I] := PlKind[I];
    Dummy := WinSendMsg(HKind[I, PlKind[I]], BM_SETCHECK, 1, 0);
  End;
  DButtons('Jouer');
  Dummy := WinSendMsg(HCnt[MaxI(1, MinI(4, NPl))], BM_SETCHECK, 1, 0);
  DlgRows(MaxI(1, MinI(4, NPl)));
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  Dummy := WinSetFocus(HWND_DESKTOP, HName[0]);
  Dummy := WinSendMsg(HName[0], EM_SETSEL, 255 Shl 16, 0);
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Modal := 0;
  LastMs := NowMs; ModalEnd := LastMs;
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
  PlayersDialog := DlgRes = 1;
End;

{ ==================================================================== }
{ Commandes, clavier, souris, manette                                   }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  SetMark(CM_AIM, AimHelp <> 0); SetMark(CM_CAM, CamFollow <> 0); SetMark(CM_FAST, FastSet <> 0);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Procedure NewGameDlg;
Begin
  If GameRunning Then
    If Ask('Abandonner la partie en cours ?', GameName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If PlayersDialog Then
  Begin
    If GameRunning Then Report(2);
    AutoAll := 0;
    SetMarks;
    StartGame;
  End;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW : NewGameDlg;
    CM_AGAIN :
      Begin
        If GameRunning Then
        Begin
          If Ask('Abandonner la partie en cours et recommencer ?', GameName, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
          Report(2);
        End;
        StartGame;
      End;
    CM_PAUSE :
      If Phase <> PH_OVER Then
      Begin
        Paused := 1 - Paused;
        LastMs := NowMs;
        If Paused <> 0 Then
        Begin
          PadQuiet;
          SetMsg('Pause : P ou Pause pour reprendre.');
        End
        Else SetMsg('Reprise de la partie.');
        SetMarks;
        NeedRender := 1;
      End;
    CM_STATS : RunStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_AIM :
      Begin
        AimHelp := 1 - AimHelp;
        NeedRender := 1;
      End;
    CM_CAM :
      Begin
        CamFollow := 1 - CamFollow;
        If (CamFollow = 0) And (Phase = PH_ROLL) Then CamZ := CamZ0;
        NeedRender := 1;
      End;
    CM_FAST : FastSet := 1 - FastSet;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        If (AutoAll = 0) And GameRunning Then
        Begin
          If Ask('Abandonner la partie en cours pour la d' + #130 + 'monstration ?', GameName,
                 MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
          Report(2);
        End;
        AutoAll := 1 - AutoAll;
        StartGame;
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadQuiet;
        PadUse := 1 - PadUse;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
      End;
    CM_PAD1, CM_PAD1 + 1, CM_PAD1 + 2, CM_PAD1 + 3 :
      Begin
        PadQuiet;
        PadIdx := Id - CM_PAD1;
        PadConn := 0; PadPrev := 0;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : ShowRules;
    CM_SCORING : ShowScoring;
    CM_KEYS : ShowKeys;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
  Redraw;
End;

{ une touche arrete la demonstration }
Function StopDemo : Boolean;
Begin
  StopDemo := False;
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
  SetMarks;
  StartGame;
  StopDemo := True;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And (KC_CTRL Or KC_ALT)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_AGAIN); Exit; End;
      VK_PAUSE : Begin Command(CM_PAUSE); Exit; End;
    End;
    If StopDemo Then Exit;
    If Paused <> 0 Then
    Begin
      If (Vk = VK_SPACE) Or (Vk = VK_ESC) Then Command(CM_PAUSE);
      Exit;
    End;
    Case Vk Of
      VK_LEFT : Begin MoveAim(-1.0); Exit; End;
      VK_RIGHT : Begin MoveAim(1.0); Exit; End;
      VK_UP : Begin SetSpin(AimSpin + 1); Exit; End;
      VK_DOWN : Begin SetSpin(AimSpin - 1); Exit; End;
      VK_SPACE, VK_ENTER, VK_NEWLINE :
        Begin
          { la touche qui vient de fermer une boite ne lance pas la boule }
          If (NowMs - ModalEnd < 0) Or (NowMs - ModalEnd > 300) Then Action;
          Exit;
        End;
      VK_ESC : Begin Back_; Exit; End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    If StopDemo Then Exit;
    Case Chr(Ch) Of
      'p', 'P' : Command(CM_PAUSE);
      ' ' : If Paused = 0 Then Action;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ clic (coordonnees de la zone client, Y vers le bas) }
Procedure Click(X, Y : LongInt);
Var Bx, By, W : LongInt;
Begin
  If StopDemo Then Exit;
  If Paused <> 0 Then
  Begin
    Command(CM_PAUSE);
    Exit;
  End;
  Bx := X - OX; By := Y - OY;
  If (Bx < 0) Or (By < 0) Or (Bx >= BW) Or (By >= BH) Then Exit;
  If Phase = PH_AIM Then
  Begin
    { jauge de l'effet }
    W := PnW - 16;
    If (Bx >= PnX + 4) And (Bx <= PnX + 12 + W) And (By >= 146) And (By <= 177) Then
    Begin
      SetSpin(RnI((PnX + 8 + W Div 2 - Bx) * 5.0 / (W Div 2 - 2)));
      Exit;
    End;
    { bas de l'allee : position }
    If (Bx < VW) And (By >= VH - 70) Then
    Begin
      MoveAim(((Bx + 0.5 - CamCx) * (-8 - CamZ) / CamF) - AimX0);
      Exit;
    End;
    If Bx >= VW Then Exit;
  End;
  Action;
End;

Procedure PadPoll;
Var R, B, Nw, X, Y, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then SetMsg('Manette ' + IStr(PadIdx + 1) + ' branch' + #130 + 'e.')
    Else
    Begin
      SetMsg('Manette d' + #130 + 'branch' + #130 + 'e : pause.');
      If (Phase <> PH_OVER) And (AutoAll = 0) Then Paused := 1;
    End;
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  If AutoAll <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_B Or GB_MENU Or GB_VIEW)) <> 0 Then Dummy := StopDemo;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_PAUSE);
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    Command(CM_AGAIN);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  X := GpSt[2]; Y := GpSt[3];
  If ((B And GB_RIGHT) <> 0) Or (X > GP_DZ) Then MoveAim(0.25)
  Else If ((B And GB_LEFT) <> 0) Or (X < -GP_DZ) Then MoveAim(-0.25);
  { effet : une marche par appui (ou toutes les 6 tics en tenant le stick) }
  If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Or ((B And GB_DOWN) <> 0) Or (Y < -GP_DZ) Then
  Begin
    If (PadRep = 0) Or (PadRep > 6) Then
    Begin
      If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Then SetSpin(AimSpin + 1) Else SetSpin(AimSpin - 1);
      If PadRep > 6 Then PadRep := 1;
    End;
    Inc(PadRep);
  End
  Else PadRep := 0;
  If (Nw And GB_A) <> 0 Then Action;
  If (Nw And GB_B) <> 0 Then Back_;
End;

Procedure TimerTick;
Var K, Now, Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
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
    LastMs := NowMs;
    PadQuiet;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    { retour dans la fenetre (apres une autre application) : le clavier
      revient a l'allee }
    WasActive := 1;
    LastMs := NowMs;
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
    Redraw;
    Exit;
  End;
  PadPoll;
  Now := NowMs;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  If K > 120 Then K := 120;
  If Paused = 0 Then Advance(K);
  Frame1;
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
        If Modal = 0 Then Click(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        Frame1;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      Begin
        If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
        Frame1;
      End;
    WM_CLOSE :
      Begin
        If GameRunning Then Report(2);
        PadQuiet;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB_(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MWd(V : LongInt);
Begin
  MB_(V And 255); MB_((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MWd(0); MWd(0); MWd(0);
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
  MWd(Style_); MWd(Attr); MWd(Id);
  If (Style_ And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB_(Ord(S[K]));
    MB_(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var Dis, K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...' + #9 + 'F2');
  MItem(MIS_TEXT, 0, CM_AGAIN, '~Rejouer (m' + #136 + 'mes quilleurs)' + #9 + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques de jeu...');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_AIM, '~Ligne de vis' + #130 + 'e');
  MItem(MIS_TEXT, 0, CM_CAM, '~Cam' + #130 + 'ra qui suit la boule');
  MItem(MIS_TEXT, 0, CM_FAST, '~Machine rapide');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MSep;
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + #130 + 'm~onstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, #144 + 'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_SCORING, '~Calcul du pointage');
  MItem(MIS_TEXT, 0, CM_KEYS, 'C~ommandes');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Quilles');
  MenuClose;
  MenuClose;
End;

{ police 8 x 16 du VGA (VIOCALLS) }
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
  Flg, Sw, Sh, FrW_, FrH_, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FpuInit;
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '#'; Banner := ''; Banner2 := ''; BannerC := C_WHITE; Client := 0; Frame := 0;
  AutoAll := 0; TestMode := 0; SoundOn := 1; AimHelp := 1; CamFollow := 1; FastSet := 0;
  Modal := 0; ModalEnd := 0; MenuUp := 0; MenuStale := 0; WasActive := 1; Paused := 0; NeedRender := 1; SheetDirty := 1;
  CW := CWant; CH := CHWant; CamZ := CamZ0; BackCamZ := -99999; ClipBot := VH;
  SwY := 62; SwZ := SwZ0; TabY := 62; SndCur := 0; SndEnd := 0; Best := 0; GmId := -1; Reported := 1;
  PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0; PadRep := 0; PadOk := 0;
  MdmFn := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmMod := 0; GpMod := 0;
  For K := 0 To 3 Do
  Begin
    PlName[K] := ''; PlKind[K] := 0; PlSpin[K] := 0; PlX0[K] := 0;
  End;
  PlKind[1] := 2; PlKind[2] := 3; PlKind[3] := 1;
  PlSpin[0] := 2; PlX0[0] := 6;
  NPl := 2;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  GmLoad;
  PadLoad;
  MdmInit;
  MakeSounds;
  For K := 0 To 3 Do PlName[K] := DefName(K);
  Best := GmBest;
  Dummy := WinRegisterClass(Hab, Z('BOWLING'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('BowDlg'), LongInt(@DlgProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('BOWLING'), Z2(GameName), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW_ := Rc[2] - Rc[0]; FrH_ := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  X := (Sw - FrW_) Div 2; Y := (Sh - FrH_) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH_;
  StartGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW_, FrH_, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  LastMs := NowMs;
  If AutoAll = 0 Then Dummy := WinPostMsg(Client, WM_COMMAND, CM_NEW, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  PadQuiet;
  If (PadOk <> 0) And (FnClose <> 0) Then Dummy := DllCall(FnClose, 0, 0, 0, 0);
  Dummy := WinDestroyWindow(Frame);
END.
