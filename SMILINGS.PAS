{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SMILINGS - Les Smilings, jeu de sauvetage pour Presentation
  Manager (25 niveaux), d'apres SMILINGS.PAS du depot 7iles.
}

{ LES SMILINGS
  ============

  Origine : le jeu SMILINGS.PAS du depot 7iles (Turbo Pascal, unite Graph,
  10 niveaux). Il est repris ici pour Presentation Manager, en un seul
  fichier, avec une presentation entierement redessinee, 25 niveaux et
  une solution enregistree pour chacun.

  Le jeu
  ------
  Les Smilings sortent d'une trappe en bois et marchent droit devant eux.
  Ils font demi-tour devant un mur (plus de 6 points de haut), descendent
  les marches de 3 points au plus, tombent dans le vide et meurent d'une
  chute de plus de 80 points. Le joueur choisit une competence dans le
  panneau puis clique sur un Smiling ; il doit en conduire un nombre fixe
  (l'objectif, en %) jusqu'a la sortie avant la fin du temps.

  Les huit competences et leurs regles :
  - Grimpeur : escalade les parois (pour toujours) ; un surplomb le fait
    lacher prise ;
  - Parachutiste : ouvre un parachute apres 20 points de chute ; avec le
    grimpeur, c'est un athlete (ces deux-la s'ajoutent aux autres) ;
  - Bombe : compte de 5 a 1 au-dessus de la tete (125 pas), puis le
    Smiling s'arrete ("oh non"), explose et creuse un cratere de 14 points
    (l'acier et les poutres restent) ;
  - Bloqueur : bras ecartes, fait faire demi-tour a ceux qui arrivent ; il
    ne repart que si le sol disparait sous lui ; on ne lui donne plus que
    la bombe ;
  - Constructeur : pose 12 marches de 12 x 2 points (4 points en avant,
    2 vers le haut chacune), puis hausse les epaules ; on peut le relancer
    pendant ce temps (ou des la 9e marche) ;
  - Tunnelier : creuse droit devant ; l'acier, les poutres et les fleches
    de sens contraire l'arretent ("ting") ; il s'arrete aussi quand il n'y
    a plus rien a creuser ;
  - Mineur : creuse en diagonale vers le bas (2 en avant, 1 vers le bas) ;
  - Creuseur : creuse droit vers le bas.
  Un Smiling ne fait qu'un travail a la fois : un nouveau travail remplace
  l'ancien. Le debit de sortie se regle de 1 a 99 mais ne descend jamais
  sous celui du depart. L'evacuation generale arrete les sorties et donne
  une bombe a chaque Smiling, un par pas. La pause et l'accelere (x 4)
  sont toujours possibles.

  Dangers : eau, acide et lave (noyade ou brulure), pics d'acier,
  ecrabouilleur (frappe un Smiling puis se rearme en 2 s), buses a
  flammes (actives un tiers du temps), murs a fleches (on ne les creuse
  que dans leur sens). Echelles de la mine : un marcheur au pied d'une
  echelle y monte tout seul.

  Les 25 niveaux (5 groupes : Facile, Astucieux, Difficile, Expert,
  Infernal) : les 10 niveaux d'origine redessines (1, 3, 4, 7, 9, 10, 12,
  14, 16 et 24 : meme idee, meme solution) et 15 nouveaux. Chaque niveau
  est une procedure LevNN qui construit le terrain (blocs aux bords
  irreguliers, rampes, stalactites, textures par matiere), les liquides,
  les pieges, la trappe, la sortie et le decor (torches, engrenages,
  gouttes, tuyaux, chaines, echafaudages, cristaux).

  Simulation
  ----------
  25 pas par seconde (40 ms). Le monde a 256 points de haut et jusqu'a
  1600 de large ; TerCol garde la couleur de base de chaque point du
  terrain (0 : vide), PalMat donne la matiere d'une couleur. La simulation
  n'utilise que des entiers : elle donne le meme resultat sous OS2PC et
  sous Free Pascal (banc d'essai). Les solutions (table SolT) sont des
  ordres "donner telle competence au Smiling n quand x >= v" (ou au pas
  v, ou dans tel etat) ; /TEST et la demonstration les rejouent.

  Affichage
  ---------
  Palette de 256 couleurs : interface (1..15), fond de la caverne (32
  teintes par theme), 12 matieres de 12 teintes, liquides (cycles de
  couleurs), Smilings, flammes et portail (cycles). Le terrain est eclaire
  (bords hauts clairs, bas sombres) dans l'image Scene, recomposee la ou
  il change. A chaque image, la vue de 624 x 256 points est recopiee de
  Scene puis on y dessine le decor anime (engrenages qui tournent,
  torches, gouttes, trappe, pieges), les Smilings (poses dessinees point
  par point : 8 images de marche, chute, parachute, escalade, bloqueur,
  constructeur, tunnelier, mineur, creuseur, echelle, noyade, brulure,
  ecrasement, sortie), les particules et le reticule. Le panneau gris
  d'OS/2 porte les 13 boutons (debit, 8 competences, pause, accelere,
  evacuation), les compteurs (SORTIS, SAUVES, OBJECTIF, TEMPS) et la
  minicarte. Les deux images vont a l'ecran par GpiDrawBits.

  Les icones des boutons (IconPose, 38 x 52 points dessines sans
  agrandissement) montrent d'abord l'outil ou l'effet de la competence
  sur la moitie de l'image : paroi de briques et fleche vers le haut
  (grimpeur), grand parachute (parachutiste), grosse bombe a la meche
  allumee (bombe), panneau STOP et fleches de demi-tour (bloqueur),
  escalier de briques (constructeur), tunnel et fleche horizontale
  (tunnelier), grosse pioche et fleche en diagonale (mineur), pelle,
  trou et fleche vers le bas (creuseur) ; un petit Smiling s'en sert a
  cote. Les formes de l'outil recoivent un contour noir (IOutline). Le
  bouton survole est nomme, avec ce qu'il fait, dans la barre d'etat.

  Commandes
  ---------
  Souris : clic sur un Smiling (le reticule devient un cadre), bords de
  la vue pour defiler, clic sur la minicarte. Clavier : F1..F8 ou 1..8
  competences, P pause, F accelere, + et - debit, fleches defilement,
  Ctrl+N ou N deux fois evacuation, R recommencer, F9 ou Echap choix du
  niveau, H regles. Manette (GAMEPAD.DLL) : stick = reticule, A =
  donner, LB/RB = competence, croix = defilement et debit, B pause, X
  accelere, Y (deux fois) evacuation.

  Sons par MDM.DLL (synthetises au demarrage), statistiques par
  GAMERS.DLL, progression dans SMILINGS.INI (a cote de l'executable).

  Parametres : /LEVEL:n (niveau de depart), /SEED:n, /NOSOUND, /AUTO
  (demonstration des 25 solutions), /TEST (essais des regles et des 25
  solutions, resultats sur COM1, puis fin du programme).
}

Program SMILINGS;

{$R-,S-,I-}

Const
  GameName = 'Les Smilings';
  { monde : hauteur fixe, largeur selon le niveau }
  WH = 256; MaxW = 1600; MaxWP = MaxW * WH;
  MaxSm = 100;
  NLEV = 25;
  STEPMS = 40;                    { un pas de simulation : 40 ms (25 par seconde) }
  FALLMAX = 80;                   { chute mortelle au-dela de 80 points }
  STEPUP = 6;                     { marche franchie sans grimper }
  BOMBT = 125;                    { compte a rebours de la bombe : 5 s }

  { etats d'un Smiling }
  ST_NONE = 0; ST_WALK = 1; ST_FALL = 2; ST_FLOAT = 3; ST_CLIMB = 4; ST_HOIST = 5; ST_BLOCK = 6; ST_BUILD = 7;
  ST_SHRUG = 8; ST_BASH = 9; ST_MINE = 10; ST_DIG = 11; ST_LADDER = 12; ST_OHNO = 13; ST_DROWN = 14; ST_BURN = 15;
  ST_SPLAT = 16; ST_EXIT = 17; ST_SAVED = 18; ST_DEAD = 19;

  { competences }
  SK_CLIMB = 0; SK_FLOAT = 1; SK_BOMB = 2; SK_BLOCK = 3; SK_BUILD = 4; SK_BASH = 5; SK_MINE = 6; SK_DIG = 7;
  SK_RATE = 8; SK_NUKE = 9;
  NSK = 8;
  SkName : Array[0..7] Of String[14] = (
    'Grimpeur', 'Parachutiste', 'Bombe', 'Bloqueur', 'Constructeur', 'Tunnelier', 'Mineur', 'Creuseur');
  { ce que fait chaque competence (barre d'etat, bouton survole) }
  SkDesc : Array[0..7] Of String[44] = (
    'escalade les parois verticales',
    'ouvre un parachute dans les chutes',
    'explose apr'#138's 5 s et creuse un crat'#138're',
    'bras '#130'cart'#130's, fait faire demi-tour',
    'pose un escalier de 12 marches',
    'creuse un tunnel droit devant lui',
    'creuse '#133' la pioche en diagonale',
    'creuse un trou droit vers le bas');

  { matieres du terrain (rampes de 12 teintes dans la palette) }
  M_DIRT = 0; M_ROCK = 1; M_BRICK = 2; M_STEEL = 3; M_WOOD = 4; M_CRYST = 5; M_MOSS = 6; M_BUILT = 7;
  M_GOLD = 8; M_ONER = 9; M_GIRDER = 10; M_ONEL = 11;
  NMAT = 12; NSH = 12; PMAT = 48;  { premiere couleur des matieres }
  { liquides }
  LQ_WATER = 0; LQ_ACID = 1; LQ_LAVA = 2;
  PLIQ = 192;                     { eau 192..199, acide 200..207, lave 208..215 }
  PBG = 16;                       { fond de la caverne : 32 teintes, 16..47 }

  { couleurs de l'interface et des personnages }
  C_BLACK = 1; C_WHITE = 2; C_GRAY = 3; C_DGRAY = 4; C_LGRAY = 5; C_TITLE = 6; C_TEXT = 7; C_DIM = 8;
  C_SEL = 9; C_YEL = 10; C_GREEN = 11; C_RED = 12; C_MAPBG = 13; C_PAPER = 14; C_CYAN = 15;
  SY0 = 216; SY1 = 217; SY2 = 218; SY3 = 219; S_OUT = 220; S_EYEW = 221; S_PUPIL = 222; S_MOUTH = 223;
  S_SHOE = 224; S_SHOE2 = 225; S_HAT = 226; S_HAT2 = 227; S_IRON = 228; S_IRON2 = 229; S_HANDLE = 230;
  S_CHUTE = 231; S_CHUTE2 = 232; S_PINK = 233; S_LAMP = 234;
  C_FLAME = 235;                  { 235..238 : flammes (cycle) }
  C_PORTAL = 239;                 { 239..242 : portail de sortie (cycle) }
  C_SPARK = 243; C_ASH = 244; C_SMOKE = 245; W_FOAM = 246; A_FOAM = 247; L_FOAM = 248; C_GLOW = 249;
  C_DKBLUE = 250; C_BLUEL = 251; C_ORANGE = 252; C_GREENL = 253; C_DKRED = 254; C_SHADOW = 255;

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Dummy, Seed, VSeed, TestMode, AutoAll, SoundOn, Fast : LongInt;
  { terrain (0 : vide, sinon couleur de base d'une matiere), fond, image composee }
  TerCol, Bg, Scene : Array[0..MaxWP - 1] Of Byte;
  PalMat : Array[0..255] Of LongInt;   { matiere d'une couleur du terrain, -1 sinon }
  { niveau courant }
  LvNum, LvW, LvTheme, LvTotal, LvNeed, LvRate, LvTime : LongInt;
  LvName, LvHint : String;
  LvStock : Array[0..7] Of LongInt;
  NEnt, NExit, NLiq, NLad, NSpk, NTrap : LongInt;
  EntX, EntY, EntD : Array[0..3] Of LongInt;
  ExX, ExY : Array[0..3] Of LongInt;
  LqX1, LqX2, LqY, LqK : Array[0..7] Of LongInt;
  LdX, LdTop, LdBot, LdOut, LdEdge : Array[0..7] Of LongInt;
  SpX1, SpX2, SpY : Array[0..7] Of LongInt;
  TrK, TrX, TrY, TrT, TrPh : Array[0..7] Of LongInt;
  { decor anime }
  NTorch, NGear, NDrip, NFan : LongInt;
  TcX, TcY : Array[0..23] Of LongInt;
  GeX, GeY, GeR, GeD : Array[0..15] Of LongInt;
  DrX, DrY, DrT : Array[0..15] Of LongInt;
  { Smilings }
  SX, SY, SD, SS, SA, SF, SW, SN, SClimb, SFloat, SBomb, SL : Array[1..MaxSm] Of LongInt;
  { ordre en attente de chaque Smiling (competence + 1, 0 : aucun) }
  SP : Array[1..MaxSm] Of LongInt;
  { partie }
  Stock : Array[0..7] Of LongInt;
  Step, Released, Saved, Lost, Rate, RelT, TimeLeft, Nuking, NukeIdx, EndT, Finished : LongInt;
  DirtX1, DirtY1, DirtX2, DirtY2, Render : LongInt;
  { evenements pour les sons (remis a zero par l'affichage) }
  EvTrap, EvPop, EvSplat, EvSkill, EvSaved, EvDrown, EvOhNo, EvTink, EvDeny, EvTing, EvBurn, EvCrush, EvLetGo : LongInt;

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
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

{ hasard des effets visuels seulement (la simulation n'en depend pas) }
Function VRnd(N : LongInt) : LongInt;
Begin
  VSeed := (VSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then VRnd := 0 Else VRnd := (VSeed Shr 8) Mod N;
End;

{ hachage d'un point (meme resultat sous OS2PC et Free Pascal : les
  decalages ne portent que sur des valeurs positives) }
Function Hash(X, Y, K : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := (X * 374761393 + Y * 668265263 + K * 1274126177) And $7FFFFFFF;
  H := ((H Xor (H Shr 13)) * 1103515245) And $7FFFFFFF;
  H := H Xor (H Shr 16);
  Hash := H And $7FFF;
End;

{ bruit de valeur lisse (0..255) sur une grille de pas S }
Function VNoise(X, Y, S, K : LongInt) : LongInt;
Var Gx, Gy, Fx, Fy, A, B, C, D, Ab, Cd : LongInt;
Begin
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Gx := X Div S; Gy := Y Div S;
  Fx := (X Mod S) * 256 Div S; Fy := (Y Mod S) * 256 Div S;
  { adoucissement 3t^2 - 2t^3 }
  Fx := Fx * Fx * (768 - 2 * Fx) Div 65536;
  Fy := Fy * Fy * (768 - 2 * Fy) Div 65536;
  A := Hash(Gx, Gy, K) And 255; B := Hash(Gx + 1, Gy, K) And 255;
  C := Hash(Gx, Gy + 1, K) And 255; D := Hash(Gx + 1, Gy + 1, K) And 255;
  Ab := A + (B - A) * Fx Div 256;
  Cd := C + (D - C) * Fx Div 256;
  VNoise := Ab + (Cd - Ab) * Fy Div 256;
End;

{ bruit fractal (0..255 environ) }
Function FNoise(X, Y, S, K : LongInt) : LongInt;
Begin
  FNoise := (VNoise(X, Y, S, K) * 4 + VNoise(X, Y, S Div 2 + 1, K + 7) * 2 + VNoise(X, Y, S Div 4 + 1, K + 13) * 1) Div 7;
End;

{ ==================================================================== }
{ Terrain                                                               }
{ ==================================================================== }

Function MatCol(M, Sh : LongInt) : LongInt;
Begin
  MatCol := PMAT + M * NSH + Clamp(Sh, 0, NSH - 1);
End;

Function Solid(X, Y : LongInt) : Boolean;
Begin
  If (X < 0) Or (X >= LvW) Then Solid := True
  Else If (Y < 0) Or (Y >= WH) Then Solid := False
  Else Solid := TerCol[Y * LvW + X] <> 0;
End;

Function MatAt(X, Y : LongInt) : LongInt;
Begin
  MatAt := -1;
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  MatAt := PalMat[TerCol[Y * LvW + X]];
End;

{ point indestructible pour un outil qui creuse dans la direction D
  (D = 0 : creuseur ou bombe, sans sens) }
Function Hard(X, Y, D : LongInt) : Boolean;
Var M : LongInt;
Begin
  M := MatAt(X, Y);
  Hard := (M = M_STEEL) Or (M = M_GIRDER) Or ((M = M_ONER) And (D < 0)) Or ((M = M_ONEL) And (D > 0));
End;

Procedure Dirty(X, Y : LongInt);
Begin
  If X < DirtX1 Then DirtX1 := X;
  If X > DirtX2 Then DirtX2 := X;
  If Y < DirtY1 Then DirtY1 := Y;
  If Y > DirtY2 Then DirtY2 := Y;
End;

Procedure NoDirt;
Begin
  DirtX1 := 99999; DirtY1 := 99999; DirtX2 := -1; DirtY2 := -1;
End;

{ retirer un point (sauf l'acier ; D : sens de l'outil) }
Procedure DigPix(X, Y, D : LongInt);
Var P : LongInt;
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  P := Y * LvW + X;
  If TerCol[P] = 0 Then Exit;
  If Hard(X, Y, D) Then Exit;
  TerCol[P] := 0;
  Dirty(X, Y);
End;

Procedure PutTer(X, Y, C : LongInt);
Var P : LongInt;
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  P := Y * LvW + X;
  If TerCol[P] <> 0 Then Exit;
  TerCol[P] := C;
  Dirty(X, Y);
End;

{ cratere d'une explosion }
Procedure Crater(Cx, Cy, R : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then DigPix(Cx + X, Cy + Y, 0);
End;

{ ==================================================================== }
{ Textures des matieres                                                 }
{ ==================================================================== }

{ cellules de Voronoi : distance au germe le plus proche (F1) et au
  second (F2), identifiant de la cellule }
Var
  VorF1, VorF2, VorId, VorCx, VorCy : LongInt;

Procedure Voronoi(X, Y, S, K : LongInt);
Var Gx, Gy, I, J, Px, Py, D, H : LongInt;
Begin
  Gx := X Div S; Gy := Y Div S;
  VorF1 := 999999; VorF2 := 999999; VorId := 0;
  For J := Gy - 1 To Gy + 1 Do
    For I := Gx - 1 To Gx + 1 Do
    Begin
      H := Hash(I + 50, J + 50, K);
      Px := I * S + (H And 63) * S Div 64;
      Py := J * S + ((H Shr 6) And 63) * S Div 64;
      D := (X - Px) * (X - Px) + (Y - Py) * (Y - Py);
      If D < VorF1 Then
      Begin
        VorF2 := VorF1; VorF1 := D; VorId := H; VorCx := Px; VorCy := Py;
      End
      Else If D < VorF2 Then VorF2 := D;
    End;
End;

{ couleur d'un point d'une matiere : X, Y absolus, Lx, Ly dans la forme,
  Hh : hauteur de la forme (poutres) }
Function TexCol(M, X, Y, Lx, Ly, Hh : LongInt) : LongInt;
Var S, N, G, Px, Py, R, C, A, B : LongInt;
Begin
  If Fast <> 0 Then
  Begin
    TexCol := MatCol(M, 5);
    Exit;
  End;
  S := 5;
  Case M Of
    M_DIRT, M_MOSS, M_GOLD :
      Begin
        N := FNoise(X, Y, 24, 11);
        S := 4 + N * 3 Div 256;
        If ((Y + VNoise(X, 0, 32, 3) Div 12) Mod 23) < 2 Then Dec(S);
        G := Hash(X, Y, 5) Mod 100;
        If G < 9 Then S := S - 2 Else If G < 20 Then Dec(S) Else If G > 95 Then S := S + 2;
        { cailloux }
        Px := X Div 9; Py := Y Div 7;
        R := Hash(Px, Py, 77);
        If (R Mod 5) = 0 Then
        Begin
          A := X - (Px * 9 + 2 + R Mod 5); B := Y - (Py * 7 + 2 + (R Shr 4) Mod 3);
          If (A * A * 4 + B * B * 9) <= 18 Then
          Begin
            C := 6 - A Div 2 - B;
            If M = M_GOLD Then TexCol := MatCol(M_GOLD, C + 2) Else TexCol := MatCol(M_ROCK, C);
            Exit;
          End;
        End;
        If M = M_GOLD Then
          If (Hash(X Div 3, Y Div 3, 31) Mod 9) = 0 Then
          Begin
            TexCol := MatCol(M_GOLD, 6 + Hash(X, Y, 8) Mod 5);
            Exit;
          End;
        If M = M_GOLD Then M := M_DIRT;
      End;
    M_ROCK :
      Begin
        Voronoi(X, Y, 15, 21);
        A := ISqrt(VorF2) - ISqrt(VorF1);
        If A < 2 Then S := 1 + A
        Else
        Begin
          S := 4 + VorId Mod 3;
          S := S + Clamp(((VorCy - Y) + (VorCx - X)) Div 6, -1, 2);
          G := Hash(X, Y, 6) Mod 100;
          If G < 7 Then Dec(S) Else If G > 96 Then Inc(S);
        End;
      End;
    M_BRICK :
      Begin
        R := Ly Div 7; Py := Ly Mod 7;
        Px := (Lx + (R Mod 2) * 8) Mod 16; C := (Lx + (R Mod 2) * 8) Div 16;
        If (Py = 6) Or (Px = 15) Then
        Begin
          G := 3;
          If Hash(X, Y, 2) Mod 4 = 0 Then G := 2;
          TexCol := MatCol(M_ROCK, G);
          Exit;
        End;
        S := 5 + (Hash(C, R, 9) Mod 3) - 1;
        If Py = 0 Then S := S + 2;
        If Py = 5 Then Dec(S);
        If Px = 0 Then Inc(S);
        If Px = 14 Then Dec(S);
        If Hash(X, Y, 4) Mod 13 = 0 Then Dec(S);
      End;
    M_STEEL :
      Begin
        Px := Lx Mod 16; Py := Ly Mod 16;
        S := 5 + ((Px + Py + 8) Div 12) Mod 2;
        If (Hash(X Div 2, Y, 3) Mod 7) = 0 Then Inc(S);
        If (Px = 0) Or (Py = 0) Then S := 9;
        If (Px = 15) Or (Py = 15) Then S := 2;
        If ((Px = 3) Or (Px = 12)) And ((Py = 3) Or (Py = 12)) Then S := 11;
        If ((Px = 4) Or (Px = 13)) And ((Py = 4) Or (Py = 13)) Then S := 1;
        If (((Px = 4) Or (Px = 13)) And ((Py = 3) Or (Py = 12))) Or (((Px = 3) Or (Px = 12)) And ((Py = 4) Or (Py = 13))) Then S := 7;
      End;
    M_GIRDER :
      Begin
        If Ly = 0 Then S := 10
        Else If Ly = 1 Then S := 8
        Else If Ly = Hh - 1 Then S := 1
        Else If Ly = Hh - 2 Then S := 3
        Else
        Begin
          S := 4;
          If (((Lx + Ly) Mod 14) = 0) Or (((Lx - Ly + 140) Mod 14) = 0) Then S := 7;
          If (((Lx + Ly) Mod 14) = 1) Or (((Lx - Ly + 140) Mod 14) = 1) Then S := 2;
        End;
        If ((Lx Mod 10) = 5) And ((Ly = 1) Or (Ly = Hh - 2)) Then S := 11;
      End;
    M_WOOD :
      Begin
        Py := Ly Mod 6; R := Ly Div 6;
        G := VNoise(Lx + R * 37, Ly * 5, 10, 21);
        S := 4 + G * 3 Div 256;
        If ((Lx + Hash(R, 1, 3) Mod 30) Mod 30) = 0 Then S := 2;
        If Py = 0 Then S := S + 2;
        If Py = 5 Then S := 1;
        If (((Lx + Hash(R, 2, 3) Mod 20) Mod 24) = 3) And (Py = 2) Then S := 10;
      End;
    M_CRYST :
      Begin
        A := (X + Y) Div 10; B := (X - Y + 2000) Div 10;
        S := 4 + Hash(A, B, 17) Mod 5;
        If (((X + Y) Mod 10) = 0) Or (((X - Y + 2000) Mod 10) = 0) Then S := 9;
        If Hash(X, Y, 3) Mod 61 = 0 Then S := 11;
      End;
    M_BUILT :
      Begin
        S := 6;
        If Hash(X, Y, 12) Mod 7 = 0 Then S := 5;
      End;
    M_ONER, M_ONEL :
      Begin
        N := FNoise(X, Y, 16, 41);
        S := 3 + N * 3 Div 256;
        Px := Lx Mod 12; Py := Ly Mod 12;
        If M = M_ONEL Then Px := 11 - Px;
        A := AbsI(Py - 6);
        If (Px >= 2) And (Px <= 8) And (A = 8 - Px) Then S := 10
        Else If (Px >= 2) And (Px <= 9) And (A = 9 - Px) Then S := 7;
      End;
  End;
  TexCol := MatCol(M, S);
End;

{ ==================================================================== }
{ Formes du terrain (construction des niveaux)                          }
{ ==================================================================== }

Function Organic(M : LongInt) : Boolean;
Begin
  Organic := (M = M_DIRT) Or (M = M_ROCK) Or (M = M_MOSS) Or (M = M_GOLD) Or (M = M_CRYST);
End;

Procedure SetT(X, Y, C : LongInt);
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  TerCol[Y * LvW + X] := C;
End;

{ bloc : rectangle (Rd = 0) ou bloc aux bords arrondis et irreguliers }
Procedure TBlock(X1, Y1, X2, Y2, M, Rd : LongInt);
Var X, Y, Dx, Dy, D, Nz, E : LongInt;
Begin
  E := 0;
  If Rd > 0 Then E := 3;
  For Y := Y1 - E To Y2 + E Do
    For X := X1 - E To X2 + E Do
    Begin
      If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Continue;
      If Rd > 0 Then
      Begin
        Dx := MaxI(X1 + Rd - X, X - (X2 - Rd)); If Dx < 0 Then Dx := 0;
        Dy := MaxI(Y1 + Rd - Y, Y - (Y2 - Rd)); If Dy < 0 Then Dy := 0;
        D := ISqrt((Dx * Dx + Dy * Dy) * 16);
        Nz := (VNoise(X, Y, 13, 91) - 128) * 3 Div 128;
        If D > (Rd + Nz) * 4 Then Continue;
      End
      Else If (X < X1) Or (X > X2) Or (Y < Y1) Or (Y > Y2) Then Continue;
      SetT(X, Y, TexCol(M, X, Y, X - X1, Y - Y1, Y2 - Y1 + 1));
    End;
End;

{ ellipse irreguliere }
Procedure TBlob(Cx, Cy, Rx, Ry, M : LongInt);
Var X, Y, D, Nz : LongInt;
Begin
  For Y := Cy - Ry - 3 To Cy + Ry + 3 Do
    For X := Cx - Rx - 3 To Cx + Rx + 3 Do
    Begin
      D := ((X - Cx) * (X - Cx) * 1024) Div (Rx * Rx) + ((Y - Cy) * (Y - Cy) * 1024) Div (Ry * Ry);
      Nz := (VNoise(X, Y, 8, 93) - 128) * 3;
      If D <= 1024 + Nz Then SetT(X, Y, TexCol(M, X, Y, X - Cx + Rx, Y - Cy + Ry, 2 * Ry));
    End;
End;

{ creuser (au moment de la construction : retire aussi l'acier) }
Procedure TCarve(X1, Y1, X2, Y2, Rd : LongInt);
Var X, Y, Dx, Dy, D, Nz : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      If Rd > 0 Then
      Begin
        Dx := MaxI(X1 + Rd - X, X - (X2 - Rd)); If Dx < 0 Then Dx := 0;
        Dy := MaxI(Y1 + Rd - Y, Y - (Y2 - Rd)); If Dy < 0 Then Dy := 0;
        D := ISqrt((Dx * Dx + Dy * Dy) * 16);
        Nz := (VNoise(X, Y, 7, 95) - 128) * 2 Div 128;
        If D > (Rd + Nz) * 4 Then Continue;
      End;
      SetT(X, Y, 0);
    End;
End;

Procedure TCarveBlob(Cx, Cy, Rx, Ry : LongInt);
Var X, Y, D, Nz : LongInt;
Begin
  For Y := Cy - Ry - 3 To Cy + Ry + 3 Do
    For X := Cx - Rx - 3 To Cx + Rx + 3 Do
    Begin
      D := ((X - Cx) * (X - Cx) * 1024) Div (Rx * Rx) + ((Y - Cy) * (Y - Cy) * 1024) Div (Ry * Ry);
      Nz := (VNoise(X, Y, 8, 97) - 128) * 2;
      If D <= 1024 + Nz Then SetT(X, Y, 0);
    End;
End;

{ pente : de (X1, Y2) a (X2, Y1) si D > 0 (monte vers la droite), sinon
  descend ; remplie jusqu'a Y2 }
Procedure TRamp(X1, Y1, X2, Y2, M, D : LongInt);
Var X, Y, T : LongInt;
Begin
  For X := X1 To X2 Do
  Begin
    If D > 0 Then T := Y2 - (X - X1) * (Y2 - Y1) Div MaxI(1, X2 - X1)
    Else T := Y1 + (X - X1) * (Y2 - Y1) Div MaxI(1, X2 - X1);
    For Y := T To Y2 Do SetT(X, Y, TexCol(M, X, Y, X - X1, Y - Y1, Y2 - Y1 + 1));
  End;
End;

{ stalactite (D = 1, vers le bas depuis Y) ou stalagmite (D = -1) }
Procedure TSpike(X, Y, L, W, M, D : LongInt);
Var K, Hw, I, Nz : LongInt;
Begin
  For K := 0 To L - 1 Do
  Begin
    Nz := (VNoise(X, Y + K, 5, 99) - 128) Div 100;
    Hw := (W * (L - K)) Div L + Nz;
    For I := -Hw To Hw Do SetT(X + I, Y + K * D, TexCol(M, X + I, Y + K * D, I + W, K, L));
  End;
End;

{ ==================================================================== }
{ Composition de l'image : terrain eclaire, liquides, fond              }
{ ==================================================================== }

Function Empty(X, Y : LongInt) : Boolean;
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Empty := False
  Else Empty := TerCol[Y * LvW + X] = 0;
End;

Function LitCol(X, Y : LongInt) : LongInt;
Var C, S, M : LongInt;
Begin
  C := TerCol[Y * LvW + X];
  M := PalMat[C];
  If M < 0 Then
  Begin
    LitCol := C;
    Exit;
  End;
  S := (C - PMAT) Mod NSH;
  If Empty(X, Y - 1) Then S := S + 3 Else If Empty(X, Y - 2) Then S := S + 1;
  If Empty(X, Y + 1) Then S := S - 4 Else If Empty(X, Y + 2) Then S := S - 1;
  If Empty(X - 1, Y) Then S := S + 1;
  If Empty(X + 1, Y) Then S := S - 2;
  LitCol := MatCol(M, S);
End;

Function LiqAt(X, Y : LongInt) : LongInt;
Var J : LongInt;
Begin
  LiqAt := -1;
  For J := 0 To NLiq - 1 Do
    If (X >= LqX1[J]) And (X <= LqX2[J]) And (Y >= LqY[J]) Then
    Begin
      LiqAt := J;
      Exit;
    End;
End;

Function LiqCol(J, X, Y : LongInt) : LongInt;
Var K, D : LongInt;
Begin
  K := LqK[J];
  D := Y - LqY[J];
  If D = 0 Then
  Begin
    Case K Of
      LQ_WATER : LiqCol := W_FOAM;
      LQ_ACID : LiqCol := A_FOAM;
    Else
      LiqCol := L_FOAM;
    End;
    Exit;
  End;
  LiqCol := PLIQ + K * 8 + ((X Div 5 + Y Div 3 + ((Y Div 7) Mod 2) * 3 + Hash(X Div 5, Y Div 3, K) Mod 2) Mod 8);
End;

Procedure Compose(X1, Y1, X2, Y2 : LongInt);
Var X, Y, P, J : LongInt;
Begin
  X1 := MaxI(0, X1); Y1 := MaxI(0, Y1); X2 := MinI(LvW - 1, X2); Y2 := MinI(WH - 1, Y2);
  For Y := Y1 To Y2 Do
  Begin
    P := Y * LvW + X1;
    For X := X1 To X2 Do
    Begin
      If TerCol[P] <> 0 Then Scene[P] := LitCol(X, Y)
      Else
      Begin
        J := -1;
        If NLiq > 0 Then J := LiqAt(X, Y);
        If J >= 0 Then Scene[P] := LiqCol(J, X, Y) Else Scene[P] := Bg[P];
      End;
      Inc(P);
    End;
  End;
End;

{ ==================================================================== }
{ Fond de la caverne et decor                                           }
{ ==================================================================== }

Procedure BPix(X, Y, C : LongInt);
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  Bg[Y * LvW + X] := C;
End;

Function BGet(X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then BGet := PBG
  Else BGet := Bg[Y * LvW + X];
End;

{ eclaircir / assombrir le fond (teintes de la rampe du fond seulement) }
Procedure BShade(X, Y, D : LongInt);
Var C : LongInt;
Begin
  If (X < 0) Or (X >= LvW) Or (Y < 0) Or (Y >= WH) Then Exit;
  C := Bg[Y * LvW + X];
  If (C >= PBG) And (C < PBG + 32) Then Bg[Y * LvW + X] := PBG + Clamp(C - PBG + D, 0, 31);
End;

Procedure BRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do BPix(X, Y, C);
End;

Procedure BLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    BPix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do BPix(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

Procedure BDisc(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then BPix(Cx + X, Cy + Y, C);
End;

{ fond : paroi lointaine (dalles de roche, fissures), assombrie en haut }
Procedure MakeBg;
Var X, Y, P, V, A, N, K, H, L, W, Hw, I : LongInt;
Begin
  For Y := 0 To WH - 1 Do
  Begin
    P := Y * LvW;
    For X := 0 To LvW - 1 Do
    Begin
      N := FNoise(X, Y, 64, 1);
      V := 7 + N * 9 Div 256;
      Voronoi(X, Y * 3 Div 2, 34, 23);
      A := ISqrt(VorF2) - ISqrt(VorF1);
      If A < 2 Then V := V - 4 + A
      Else V := V + Clamp(((VorCy - Y * 3 Div 2) + (VorCx - X)) Div 10, -1, 2) + (VorId Mod 3) - 1;
      If (Hash(X, Y, 44) Mod 23) = 0 Then Dec(V);
      { lumiere : plus sombre au plafond et au fond }
      If Y < 70 Then V := V - (70 - Y) Div 10;
      If Y > 200 Then V := V - (Y - 200) Div 14;
      Bg[P] := PBG + Clamp(V, 0, 31);
      Inc(P);
    End;
  End;
  { stalactites lointaines }
  X := Hash(LvNum, 1, 3) Mod 40;
  While X < LvW Do
  Begin
    H := Hash(X, LvNum, 9);
    L := 18 + H Mod 60; W := 4 + (H Shr 7) Mod 7;
    For K := 0 To L - 1 Do
    Begin
      Hw := W * (L - K) Div L;
      For I := -Hw To Hw Do
      Begin
        V := -5;
        If I < -Hw + 2 Then V := -2;
        If I > Hw - 2 Then V := -7;
        BShade(X + I, K, V);
      End;
    End;
    X := X + 30 + Hash(X, 7, LvNum) Mod 70;
  End;
  { stalagmites lointaines }
  X := Hash(LvNum, 2, 3) Mod 50;
  While X < LvW Do
  Begin
    H := Hash(X, LvNum, 19);
    L := 14 + H Mod 40; W := 5 + (H Shr 7) Mod 8;
    For K := 0 To L - 1 Do
    Begin
      Hw := W * (L - K) Div L;
      For I := -Hw To Hw Do
      Begin
        V := -4;
        If I < -Hw + 2 Then V := -1;
        If I > Hw - 2 Then V := -6;
        BShade(X + I, WH - 1 - K, V);
      End;
    End;
    X := X + 40 + Hash(X, 8, LvNum) Mod 90;
  End;
End;

{ halo de lumiere autour d'une torche ou d'un cristal }
Procedure BLight(Cx, Cy, R, Pw : LongInt);
Var X, Y, D : LongInt;
Begin
  For Y := Cy - R To Cy + R Do
    For X := Cx - R To Cx + R Do
    Begin
      D := ISqrt((X - Cx) * (X - Cx) + (Y - Cy) * (Y - Cy));
      If D < R Then BShade(X, Y, Pw * (R - D) Div R);
    End;
End;

{ tuyau horizontal ou vertical (decor) }
Procedure DPipe(X1, Y1, X2, Y2, T : LongInt);
Var K, I, S : LongInt;
Begin
  If Y1 = Y2 Then
  Begin
    For K := X1 To X2 Do
      For I := 0 To T - 1 Do
      Begin
        S := 1 + (I * 2 * 5) Div T;
        If I > T Div 2 Then S := 1 + ((T - I) * 2 * 4) Div T;
        If ((K - X1) Mod 48) < 4 Then S := S + 1;
        BPix(K, Y1 + I, MatCol(M_STEEL, Clamp(S - 1, 0, 6)));
      End;
    K := X1;
    While K <= X2 Do
    Begin
      BRect(K, Y1 - 2, K + 3, Y1 + T + 1, MatCol(M_STEEL, 4));
      BRect(K, Y1 - 2, K, Y1 + T + 1, MatCol(M_STEEL, 6));
      BRect(K + 3, Y1 - 2, K + 3, Y1 + T + 1, MatCol(M_STEEL, 1));
      K := K + 48;
    End;
  End
  Else
  Begin
    For K := Y1 To Y2 Do
      For I := 0 To T - 1 Do
      Begin
        S := 1 + (I * 2 * 5) Div T;
        If I > T Div 2 Then S := 1 + ((T - I) * 2 * 4) Div T;
        BPix(X1 + I, K, MatCol(M_STEEL, Clamp(S - 1, 0, 6)));
      End;
    K := Y1 + 20;
    While K <= Y2 Do
    Begin
      BRect(X1 - 2, K, X1 + T + 1, K + 3, MatCol(M_STEEL, 4));
      BRect(X1 - 2, K, X1 + T + 1, K, MatCol(M_STEEL, 6));
      K := K + 48;
    End;
  End;
End;

{ chaine pendante }
Procedure DChain(X, Y1, Y2 : LongInt);
Var Y, K : LongInt;
Begin
  Y := Y1; K := 0;
  While Y < Y2 Do
  Begin
    If (K Mod 2) = 0 Then
    Begin
      BPix(X - 1, Y, MatCol(M_STEEL, 5)); BPix(X + 1, Y, MatCol(M_STEEL, 3));
      BPix(X - 1, Y + 1, MatCol(M_STEEL, 5)); BPix(X + 1, Y + 1, MatCol(M_STEEL, 3));
      BPix(X - 1, Y + 2, MatCol(M_STEEL, 4)); BPix(X + 1, Y + 2, MatCol(M_STEEL, 2));
      BPix(X, Y - 1, MatCol(M_STEEL, 6)); BPix(X, Y + 3, MatCol(M_STEEL, 2));
    End
    Else
    Begin
      BPix(X, Y, MatCol(M_STEEL, 6)); BPix(X, Y + 1, MatCol(M_STEEL, 4)); BPix(X, Y + 2, MatCol(M_STEEL, 3));
    End;
    Y := Y + 3; Inc(K);
  End;
  BDisc(X, Y2 + 2, 2, MatCol(M_STEEL, 4));
  BPix(X - 1, Y2 + 1, MatCol(M_STEEL, 6));
End;

{ echelle de decor }
Procedure DLadder(X, Y1, Y2 : LongInt);
Var Y : LongInt;
Begin
  BRect(X - 6, Y1, X - 5, Y2, MatCol(M_WOOD, 3)); BRect(X - 6, Y1, X - 6, Y2, MatCol(M_WOOD, 5));
  BRect(X + 5, Y1, X + 6, Y2, MatCol(M_WOOD, 3)); BRect(X + 5, Y1, X + 5, Y2, MatCol(M_WOOD, 5));
  Y := Y1 + 3;
  While Y < Y2 Do
  Begin
    BRect(X - 4, Y, X + 4, Y, MatCol(M_WOOD, 5));
    BRect(X - 4, Y + 1, X + 4, Y + 1, MatCol(M_WOOD, 2));
    Y := Y + 6;
  End;
End;

{ corde pendante }
Procedure DRope(X, Y1, Y2 : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    If (Y Mod 3) = 0 Then BPix(X, Y, MatCol(M_WOOD, 6)) Else BPix(X, Y, MatCol(M_WOOD, 4));
    If (Y Mod 3) = 1 Then BPix(X + 1, Y, MatCol(M_WOOD, 2));
  End;
  BRect(X - 1, Y2 + 1, X + 1, Y2 + 3, MatCol(M_WOOD, 4));
End;

{ echafaudage de poutres rivetees (decor, derriere le terrain) }
Procedure DScaffold(X1, Y1, X2, Y2 : LongInt);
Var X, Y, K, N : LongInt;
Begin
  X := X1;
  While X <= X2 Do
  Begin
    BRect(X, Y1, X + 3, Y2, MatCol(M_GIRDER, 3));
    BRect(X, Y1, X, Y2, MatCol(M_GIRDER, 5));
    BRect(X + 3, Y1, X + 3, Y2, MatCol(M_GIRDER, 1));
    X := X + 40;
  End;
  Y := Y1;
  While Y <= Y2 Do
  Begin
    BRect(X1, Y, X2 + 3, Y + 3, MatCol(M_GIRDER, 3));
    BRect(X1, Y, X2 + 3, Y, MatCol(M_GIRDER, 5));
    BRect(X1, Y + 3, X2 + 3, Y + 3, MatCol(M_GIRDER, 1));
    K := X1 + 4;
    While K < X2 Do
    Begin
      BPix(K, Y + 1, MatCol(M_GIRDER, 6));
      K := K + 8;
    End;
    Y := Y + 36;
  End;
  { croisillons }
  X := X1;
  While X + 40 <= X2 Do
  Begin
    Y := Y1;
    While Y + 36 <= Y2 + 1 Do
    Begin
      N := 40;
      For K := 0 To N Do
      Begin
        BPix(X + K, Y + K * 36 Div N, MatCol(M_GIRDER, 2));
        BPix(X + K, Y + 36 - K * 36 Div N, MatCol(M_GIRDER, 2));
      End;
      Y := Y + 36;
    End;
    X := X + 40;
  End;
End;

{ cristaux luisants (decor) }
Procedure DCrystals(X, Y, N : LongInt);
Var K, H, L, W, J, I : LongInt;
Begin
  BLight(X, Y - 6, 30, 5);
  For K := 0 To N - 1 Do
  Begin
    H := Hash(X, K, 51);
    L := 8 + H Mod 14; W := 2 + (H Shr 5) Mod 2;
    J := (K - N Div 2) * 5;
    For I := 0 To L - 1 Do
    Begin
      BPix(X + J + I * (J Div 5) Div 6, Y - I, MatCol(M_CRYST, 8 + (I Mod 3)));
      If W > 2 Then BPix(X + J + 1 + I * (J Div 5) Div 6, Y - I, MatCol(M_CRYST, 5));
      BPix(X + J - 1 + I * (J Div 5) Div 6, Y - I, MatCol(M_CRYST, 10));
    End;
  End;
End;

{ panneau en bois sur un piquet (decor) }
Procedure DPost(X, Y : LongInt);
Begin
  BRect(X - 1, Y - 18, X + 1, Y, MatCol(M_WOOD, 3));
  BRect(X - 1, Y - 18, X - 1, Y, MatCol(M_WOOD, 5));
End;

{ champignons luminescents au sol (decor) }
Procedure DShrooms(X, Y : LongInt);
Var K, H, Hx, Hh : LongInt;
Begin
  BLight(X, Y - 4, 18, 3);
  For K := 0 To 2 Do
  Begin
    H := Hash(X, K, 61);
    Hx := X + (K - 1) * 6 + H Mod 3; Hh := 3 + H Mod 4;
    BRect(Hx, Y - Hh, Hx, Y, MatCol(M_ROCK, 9));
    BRect(Hx - 2, Y - Hh - 1, Hx + 2, Y - Hh - 1, C_GREENL);
    BRect(Hx - 1, Y - Hh - 2, Hx + 1, Y - Hh - 2, C_GREENL);
    BPix(Hx - 1, Y - Hh - 1, C_WHITE);
  End;
End;

Procedure InitPalMat;
Var K : LongInt;
Begin
  For K := 0 To 255 Do PalMat[K] := -1;
  For K := PMAT To PMAT + NMAT * NSH - 1 Do PalMat[K] := (K - PMAT) Div NSH;
End;

{ ==================================================================== }
{ Petite police 3 x 5 (panneaux, compte a rebours)                      }
{ ==================================================================== }

Const
  { chiffres 0..9, puis A..Z (15 bits, ligne du haut en premier) }
  Fnt35 : Array[0..35] Of LongInt = (
    $7B6F, $2C97, $73E7, $73CF, $5BC9, $79CF, $79EF, $7249, $7BEF, $7BCF,
    $2BED, $6BAE, $3923, $6B6E, $79A7, $79A4, $396B, $5BED, $7497, $126A,
    $5BAD, $4927, $5FED, $6B6D, $2B6A, $6BA4, $2B73, $6BAD, $388E, $7492,
    $5B6F, $5B6A, $5BFD, $5AAD, $5A92, $72A7);

Function Glyph(Ch : Char) : LongInt;
Begin
  Glyph := -1;
  If (Ch >= '0') And (Ch <= '9') Then Glyph := Fnt35[Ord(Ch) - 48]
  Else If (Ch >= 'A') And (Ch <= 'Z') Then Glyph := Fnt35[Ord(Ch) - 55]
  Else If Ch In [#130, #136, #137, #138, #144] Then Glyph := Fnt35[14]
  Else If Ch In [#131, #132, #133] Then Glyph := Fnt35[10]
  Else If Ch In [#139, #140] Then Glyph := Fnt35[18]
  Else If Ch In [#150, #151] Then Glyph := Fnt35[30]
  Else If Ch = #147 Then Glyph := Fnt35[24]
  Else If Ch = #135 Then Glyph := Fnt35[12]
  Else If Ch = '''' Then Glyph := $2400
  Else If Ch = '-' Then Glyph := $01C0
  Else If Ch = '.' Then Glyph := $0002;
End;

{ texte 3 x 5 dans le fond (panneaux) }
Procedure BText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    B := Glyph(S[I]);
    If B < 0 Then Continue;
    For R := 0 To 4 Do
      For K := 0 To 2 Do
        If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then BPix(X + (I - 1) * 4 + K, Y + R, C);
  End;
End;

{ ==================================================================== }
{ Objets des niveaux                                                    }
{ ==================================================================== }

{ noms des 25 niveaux (ecran titre et choix d'un niveau) }
Const
  LevNm : Array[1..NLEV] Of String[30] = (
    'Le premier mur',
    'La paroi',
    'Un pont au-dessus du vide',
    'La grande descente',
    'Creuser vers la sortie',
    'Halte-l'#133' !',
    'Sous la colline',
    'Les murs de briques',
    'Le dernier sourire',
    'L'''#130'chelle de la mine',
    'Les fl'#138'ches',
    'Les deux rivi'#138'res de lave',
    'Le puits d''acide',
    'Au fond du volcan',
    'La montagne perc'#130'e',
    'Le passage enseveli',
    'La cath'#130'drale de cristal',
    'Les flammes',
    'Le labyrinthe',
    'L'''#130'crabouilleur',
    'La tour',
    'L''usine engloutie',
    'Les profondeurs',
    'La travers'#130'e des Smilings',
    'Le coeur du volcan');

Procedure LvReset(W : LongInt);
Var K : LongInt;
Begin
  LvW := W;
  FillChar(TerCol, LvW * WH, 0);
  NEnt := 0; NExit := 0; NLiq := 0; NLad := 0; NSpk := 0; NTrap := 0;
  NTorch := 0; NGear := 0; NDrip := 0; NFan := 0;
  LvTotal := 20; LvNeed := 10; LvRate := 50; LvTime := 300; LvTheme := 0; LvHint := '';
  For K := 0 To 7 Do LvStock[K] := 0;
  If Fast = 0 Then MakeBg;
End;

{ trappe d'entree : les Smilings apparaissent les pieds en (X, Y) }
Procedure AddEnt(X, Y, D : LongInt);
Var K, Ty : LongInt;
Begin
  If NEnt >= 4 Then Exit;
  EntX[NEnt] := X; EntY[NEnt] := Y; EntD[NEnt] := D;
  Inc(NEnt);
  { chaines qui tiennent la trappe jusqu'au plafond }
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      Ty := Y - 33;
      While (Ty > 0) And Not Solid(X + K * 14, Ty) Do Dec(Ty);
      If Ty < Y - 36 Then DChain(X + K * 14, Ty, Y - 36);
    End;
End;

{ sortie : arche de pierre et portail lumineux, sol en Y + 1 }
Procedure AddExit(X, Y : LongInt);
Var I, J, Dx, Dy, D, C, R : LongInt;
Begin
  If NExit >= 4 Then Exit;
  ExX[NExit] := X; ExY[NExit] := Y;
  Inc(NExit);
  { seuil de pierre plat sous l'arche }
  TBlock(X - 24, Y + 1, X + 23, Y + 6, M_ROCK, 0);
  BLight(X, Y - 20, 60, 6);
  { arche : blocs de pierre }
  For J := Y - 46 To Y Do
    For I := X - 22 To X + 21 Do
    Begin
      Dx := AbsI(I - X); Dy := J - (Y - 26);
      { ouverture : 12 de chaque cote, voute en haut }
      If Dy >= 0 Then D := Dx Else D := ISqrt(Dx * Dx + Dy * Dy);
      If (Dy < 0) And (ISqrt(Dx * Dx + Dy * Dy) > 21) Then Continue;
      If D <= 11 Then
      Begin
        { portail : anneaux de lumiere (couleurs animees) }
        If Dy >= 0 Then R := Dx + (J - (Y - 26)) Div 6 Else R := D;
        BPix(I, J, C_PORTAL + ((R Div 3) Mod 4));
        Continue;
      End;
      { pierres de l'arche }
      C := 6;
      If Dy < 0 Then
      Begin
        If ((Dx * 16 Div (Dx - Dy + 1)) Mod 4) = 0 Then C := 3;
      End
      Else If ((J - Y) Mod 9) = 0 Then C := 3;
      If D = 12 Then C := 2;
      If (Dy < 0) And (D >= 20) Then C := 9;
      If (Dy >= 0) And (Dx >= 20) Then C := 4;
      If (Hash(I, J, 71) Mod 11) = 0 Then Dec(C);
      BPix(I, J, MatCol(M_ROCK, C));
    End;
  { panneau SORTIE }
  BRect(X - 15, Y - 60, X + 14, Y - 50, MatCol(M_WOOD, 4));
  BRect(X - 15, Y - 60, X + 14, Y - 60, MatCol(M_WOOD, 7));
  BRect(X - 15, Y - 50, X + 14, Y - 50, MatCol(M_WOOD, 1));
  BRect(X - 12, Y - 49, X - 12, Y - 46, MatCol(M_WOOD, 2));
  BRect(X + 11, Y - 49, X + 11, Y - 46, MatCol(M_WOOD, 2));
  BText(X - 12, Y - 58, 'SORTIE', C_YEL);
End;

Procedure AddLiq(X1, X2, Y, K : LongInt);
Begin
  If NLiq >= 8 Then Exit;
  LqX1[NLiq] := X1; LqX2[NLiq] := X2; LqY[NLiq] := Y; LqK[NLiq] := K;
  Inc(NLiq);
  If K = LQ_LAVA Then BLight((X1 + X2) Div 2, Y, MaxI(40, (X2 - X1) Div 2 + 20), 6)
  Else If K = LQ_ACID Then BLight((X1 + X2) Div 2, Y, MaxI(30, (X2 - X1) Div 2 + 10), 3);
End;

{ echelle : Edge = bord du palier du haut, Top = pieds sur le palier,
  Bot = pieds en bas, Out = sens de sortie en haut }
Procedure AddLadder(Edge, Top, Bot, Out : LongInt);
Begin
  If NLad >= 8 Then Exit;
  LdEdge[NLad] := Edge; LdTop[NLad] := Top; LdBot[NLad] := Bot; LdOut[NLad] := Out;
  LdX[NLad] := Edge - Out * 7;
  DLadder(LdX[NLad], Top - 12, Bot);
  Inc(NLad);
End;

{ pics d'acier sur le sol (pieds en Y) }
Procedure AddSpikes(X1, X2, Y : LongInt);
Var X, K, H : LongInt;
Begin
  If NSpk >= 8 Then Exit;
  SpX1[NSpk] := X1; SpX2[NSpk] := X2; SpY[NSpk] := Y;
  Inc(NSpk);
  X := X1 - 2;
  While X <= X2 + 2 Do
  Begin
    H := 6 + Hash(X, Y, 3) Mod 3;
    For K := 0 To H - 1 Do
    Begin
      BPix(X, Y - K, MatCol(M_STEEL, 9 - K Div 2));
      If K < H - 2 Then
      Begin
        BPix(X - 1, Y - K, MatCol(M_STEEL, 7));
        BPix(X + 1, Y - K, MatCol(M_STEEL, 3));
      End;
    End;
    BPix(X, Y - H, MatCol(M_STEEL, 11));
    X := X + 4;
  End;
End;

{ piege : K = 0 ecrabouilleur, K = 1 jet de flammes ; pieds en Y }
Procedure AddTrap(K, X, Y : LongInt);
Var Ty : LongInt;
Begin
  If NTrap >= 8 Then Exit;
  TrK[NTrap] := K; TrX[NTrap] := X; TrY[NTrap] := Y; TrT[NTrap] := 0; TrPh[NTrap] := NTrap * 37;
  Inc(NTrap);
  If K = 0 Then
  Begin
    { potence de l'ecrabouilleur }
    Ty := Y - 60;
    While (Ty > 0) And Not Solid(X, Ty) Do Dec(Ty);
    BRect(X - 1, Ty, X + 1, Y - 44, MatCol(M_STEEL, 4));
    BRect(X - 1, Ty, X - 1, Y - 44, MatCol(M_STEEL, 7));
  End
  Else
  Begin
    { buse dans le sol }
    BRect(X - 5, Y - 3, X + 5, Y, MatCol(M_STEEL, 3));
    BRect(X - 5, Y - 3, X + 5, Y - 3, MatCol(M_STEEL, 8));
    BRect(X - 2, Y - 3, X + 2, Y - 2, C_SHADOW);
    BLight(X, Y - 10, 30, 3);
  End;
End;

Procedure AddTorch(X, Y : LongInt);
Begin
  If NTorch >= 24 Then Exit;
  TcX[NTorch] := X; TcY[NTorch] := Y;
  Inc(NTorch);
  BLight(X, Y - 8, 58, 8);
  { support }
  BRect(X - 1, Y - 1, X + 1, Y + 6, MatCol(M_WOOD, 3));
  BRect(X - 3, Y - 2, X + 3, Y - 1, MatCol(M_STEEL, 5));
  BRect(X - 2, Y + 7, X + 2, Y + 7, MatCol(M_STEEL, 3));
End;

Procedure AddGear(X, Y, R, D : LongInt);
Begin
  If NGear >= 16 Then Exit;
  GeX[NGear] := X; GeY[NGear] := Y; GeR[NGear] := R; GeD[NGear] := D;
  Inc(NGear);
  { axe }
  BDisc(X, Y, 2, MatCol(M_STEEL, 2));
End;

Procedure AddDrip(X, Y : LongInt);
Begin
  If NDrip >= 16 Then Exit;
  DrX[NDrip] := X; DrY[NDrip] := Y; DrT[NDrip] := Hash(X, Y, 1) Mod 60;
  Inc(NDrip);
End;

{ plafond rocheux irregulier, avec stalactites (terrain) }
Procedure Ceiling(X1, X2, H, M : LongInt);
Var X, L : LongInt;
Begin
  TBlock(X1 - 8, -8, X2 + 8, H, M, 8);
  X := X1 + 10 + Hash(X1, H, 3) Mod 30;
  While X < X2 - 10 Do
  Begin
    L := 10 + Hash(X, H, 5) Mod 26;
    TSpike(X, H, L, 3 + Hash(X, H, 7) Mod 4, M, 1);
    X := X + 34 + Hash(X, H, 9) Mod 60;
  End;
End;

{ sol : terre sur un lit de roche }
Procedure Ground(X1, X2, Top, M : LongInt);
Begin
  TBlock(X1, Top, X2, WH + 10, M, 5);
End;

{ ==================================================================== }
{ Les 25 niveaux                                                        }
{ ==================================================================== }

{ 1 (original 1) : un mur au milieu de la galerie }
Procedure Lev01;
Begin
  LvReset(960); LvName := LevNm[1]; LvTheme := 0;
  LvTotal := 16; LvNeed := 12; LvRate := 50; LvTime := 240;
  LvStock[SK_CLIMB] := 4; LvStock[SK_BASH] := 2; LvStock[SK_BUILD] := 2;
  LvHint := 'Un tunnelier ouvre le mur pour tout le monde ; un grimpeur passe par-dessus.';
  Ceiling(0, 959, 18, M_ROCK);
  Ground(-10, 970, 196, M_DIRT);
  TBlock(0, 246, 959, 255, M_STEEL, 0);
  TBlock(470, 126, 528, 200, M_DIRT, 10);
  TBlob(500, 160, 14, 16, M_ROCK);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(946, 0, 970, 255, M_ROCK, 4);
  AddEnt(130, 160, 1);
  AddExit(860, 195);
  AddTorch(300, 120); AddTorch(640, 110); AddTorch(780, 130);
  DChain(400, 20, 90); DChain(560, 24, 70);
  AddGear(230, 90, 16, 1); AddGear(256, 112, 10, -1);
  DPipe(600, 60, 940, 60, 6);
  AddDrip(380, 30); AddDrip(700, 26);
End;

{ 2 (nouveau) : la paroi, il faut grimper }
Procedure Lev02;
Begin
  LvReset(900); LvName := LevNm[2]; LvTheme := 1;
  LvTotal := 10; LvNeed := 8; LvRate := 40; LvTime := 240;
  LvStock[SK_CLIMB] := 10;
  LvHint := 'Donnez le grimpeur '#133' chacun : la paroi est trop haute pour marcher.';
  Ceiling(0, 899, 16, M_ROCK);
  Ground(-10, 430, 200, M_DIRT);
  TBlock(420, 128, 570, 255, M_ROCK, 8);
  Ground(560, 910, 190, M_DIRT);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(886, 0, 910, 255, M_ROCK, 4);
  AddEnt(110, 168, 1);
  AddExit(790, 189);
  AddTorch(330, 130); AddTorch(680, 120);
  DScaffold(440, 40, 560, 112);
  DLadder(600, 60, 180);
  AddGear(760, 70, 18, 1);
  AddDrip(250, 26);
End;

{ 3 (original 2) : un pont au-dessus de l'eau }
Procedure Lev03;
Begin
  LvReset(1000); LvName := LevNm[3]; LvTheme := 0;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 240;
  LvStock[SK_FLOAT] := 2; LvStock[SK_BOMB] := 1; LvStock[SK_BLOCK] := 2; LvStock[SK_BUILD] := 3;
  LvHint := 'Constructeur au bord du vide ; un bloqueur retient les autres pendant les travaux.';
  Ceiling(0, 999, 20, M_ROCK);
  TBlock(-10, 190, 470, 266, M_DIRT, 0);
  TBlock(-10, 196, 466, 266, M_DIRT, 6);
  TBlock(512, 190, 1010, 266, M_DIRT, 0);
  TBlock(516, 196, 1010, 266, M_DIRT, 6);
  TBlock(440, 244, 540, 255, M_ROCK, 4);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  AddLiq(470, 511, 228, LQ_WATER);
  AddEnt(100, 160, 1);
  AddExit(900, 189);
  AddTorch(420, 140); AddTorch(560, 140); AddTorch(780, 120);
  DPipe(300, 70, 700, 70, 6); DChain(490, 22, 120);
  AddDrip(491, 30); AddDrip(240, 40);
  AddGear(860, 80, 20, -1);
End;

{ 4 (original 3) : la grande descente }
Procedure Lev04;
Begin
  LvReset(1000); LvName := LevNm[4]; LvTheme := 2;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 240;
  LvStock[SK_FLOAT] := 20; LvStock[SK_BUILD] := 2;
  LvHint := 'Un parachutiste ne craint aucune chute.';
  Ceiling(0, 999, 14, M_ROCK);
  TBlock(10, 62, 270, 80, M_ROCK, 6);
  TBlock(330, 150, 580, 168, M_CRYST, 6);
  Ground(-10, 1010, 236, M_DIRT);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  AddEnt(80, 40, 1);
  AddExit(880, 235);
  AddTorch(200, 40); AddTorch(700, 180);
  DCrystals(450, 236, 5); DCrystals(760, 236, 4); DCrystals(120, 236, 6);
  DChain(300, 16, 120); DChain(620, 16, 90);
  AddDrip(520, 24);
End;

{ 5 (nouveau) : creuser vers la sortie }
Procedure Lev05;
Begin
  LvReset(900); LvName := LevNm[5]; LvTheme := 1;
  LvTotal := 15; LvNeed := 13; LvRate := 50; LvTime := 240;
  LvStock[SK_DIG] := 2;
  LvHint := 'Le creuseur descend tout droit ; l''acier l''arrete.';
  Ceiling(0, 899, 16, M_ROCK);
  TBlock(-10, 166, 910, 200, M_DIRT, 6);
  TBlock(190, 176, 262, 190, M_STEEL, 0);
  Ground(-10, 910, 236, M_ROCK);
  TBlock(-10, 0, 24, 255, M_ROCK, 4);
  TBlock(876, 0, 910, 255, M_ROCK, 4);
  AddEnt(120, 136, 1);
  AddExit(700, 235);
  AddTorch(330, 120); AddTorch(560, 220); AddTorch(780, 220);
  DScaffold(300, 60, 500, 150);
  AddGear(620, 80, 14, 1);
  AddDrip(450, 30);
End;

{ 6 (nouveau) : halte-la, un bloqueur fait demi-tourner les autres }
Procedure Lev06;
Begin
  LvReset(820); LvName := LevNm[6]; LvTheme := 4;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 240;
  LvStock[SK_BLOCK] := 2;
  LvHint := 'La sortie est derri'#138're vous : un bloqueur renvoie les autres. '#144'vacuez ensuite.';
  Ceiling(0, 819, 18, M_ROCK);
  Ground(-10, 530, 196, M_DIRT);
  TBlock(520, 230, 660, 266, M_ROCK, 4);
  Ground(650, 830, 196, M_DIRT);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(650, 60, 830, 255, M_ROCK, 8);
  AddLiq(531, 649, 210, LQ_ACID);
  AddEnt(330, 160, 1);
  AddExit(110, 195);
  AddTorch(250, 140); AddTorch(450, 140);
  DPipe(500, 50, 800, 50, 8); DPipe(590, 58, 590, 200, 6);
  AddDrip(600, 40);
  AddGear(200, 70, 14, 1);
End;

{ 7 (original 4) : sous la colline }
Procedure Lev07;
Begin
  LvReset(1100); LvName := LevNm[7]; LvTheme := 0;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_CLIMB] := 5; LvStock[SK_FLOAT] := 5; LvStock[SK_BUILD] := 2; LvStock[SK_MINE] := 2;
  LvStock[SK_DIG] := 2;
  LvHint := 'Mineur en diagonale sous la colline ; l''acier ne se creuse pas.';
  Ceiling(0, 1099, 12, M_ROCK);
  TBlock(40, 90, 600, 250, M_DIRT, 18);
  TBlob(300, 190, 60, 30, M_ROCK);
  TBlock(120, 150, 330, 160, M_STEEL, 0);
  TBlock(70, 62, 86, 100, M_ROCK, 5);
  TBlock(550, 62, 566, 100, M_ROCK, 5);
  Ground(-10, 1110, 232, M_DIRT);
  TBlock(760, 206, 776, 232, M_STEEL, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(150, 60, 1);
  AddExit(960, 231);
  AddTorch(680, 150); AddTorch(880, 160);
  DScaffold(640, 120, 720, 200);
  AddGear(820, 80, 22, 1); AddGear(851, 106, 12, -1);
  DChain(500, 14, 60);
  AddDrip(720, 20);
End;

{ 8 (nouveau) : murs de briques et bombes }
Procedure Lev08;
Begin
  LvReset(1000); LvName := LevNm[8]; LvTheme := 1;
  LvTotal := 20; LvNeed := 16; LvRate := 45; LvTime := 300;
  LvStock[SK_BOMB] := 4; LvStock[SK_BLOCK] := 1;
  LvHint := 'Une bombe ouvre un crat'#138're ; r'#130'glez le compte '#133' rebours pr'#138's du mur.';
  Ceiling(0, 999, 18, M_ROCK);
  Ground(-10, 1010, 200, M_DIRT);
  TBlock(380, 110, 391, 202, M_BRICK, 0);
  TBlock(370, 96, 401, 110, M_STEEL, 0);
  TBlock(640, 110, 651, 202, M_BRICK, 0);
  TBlock(630, 96, 661, 110, M_STEEL, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  AddEnt(100, 165, 1);
  AddExit(900, 199);
  AddTorch(300, 130); AddTorch(520, 130); AddTorch(780, 130);
  DChain(385, 20, 92); DChain(645, 20, 92);
  AddGear(520, 60, 18, -1);
  AddDrip(860, 26);
End;

{ 9 (original 5) : le dernier sourire }
Procedure Lev09;
Begin
  LvReset(1000); LvName := LevNm[9]; LvTheme := 3;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_FLOAT] := 20; LvStock[SK_BLOCK] := 2; LvStock[SK_BASH] := 2;
  LvHint := 'Parachutes pour tous, un bloqueur sur la corniche, un tunnelier dans le mur.';
  Ceiling(0, 999, 16, M_ROCK);
  TBlock(300, 70, 640, 86, M_ROCK, 5);
  Ground(-10, 1010, 230, M_DIRT);
  TBlock(500, 150, 530, 232, M_DIRT, 6);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(976, 0, 1010, 255, M_ROCK, 4);
  AddEnt(470, 48, 1);
  AddExit(80, 229);
  AddTorch(260, 160); AddTorch(700, 150);
  AddDrip(400, 100);
  AddGear(820, 70, 20, 1);
  DChain(320, 18, 60); DChain(620, 18, 60);
End;

{ 10 (original 6) : l'echelle de la mine }
Procedure Lev10;
Begin
  LvReset(900); LvName := LevNm[10]; LvTheme := 1;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 240;
  LvStock[SK_FLOAT] := 8; LvStock[SK_BASH] := 3;
  LvHint := 'L'''#130'chelle monte toute seule ; un tunnelier ouvre la bosse du haut.';
  Ceiling(0, 899, 28, M_ROCK);
  TBlock(-10, 220, 300, 266, M_DIRT, 0);
  TBlock(290, 120, 910, 150, M_ROCK, 0);
  TBlock(520, 80, 546, 124, M_DIRT, 8);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(886, 0, 910, 255, M_ROCK, 4);
  AddLadder(290, 119, 219, 1);
  AddEnt(60, 190, 1);
  AddExit(820, 119);
  AddTorch(200, 170); AddTorch(400, 80); AddTorch(700, 80);
  DScaffold(330, 156, 500, 240);
  AddGear(620, 190, 24, 1); AddGear(654, 214, 12, -1);
  AddDrip(150, 40);
End;

{ 11 (nouveau) : les murs a sens unique }
Procedure Lev11;
Begin
  LvReset(1000); LvName := LevNm[11]; LvTheme := 2;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 240;
  LvStock[SK_BASH] := 2; LvStock[SK_DIG] := 2; LvStock[SK_CLIMB] := 2;
  LvHint := 'Les fl'#138'ches montrent le seul sens o'#151' l''on peut creuser.';
  Ceiling(0, 999, 14, M_ROCK);
  TBlock(-10, 170, 600, 192, M_DIRT, 0);
  TBlock(-10, 186, 520, 266, M_DIRT, 5);
  TBlock(560, 170, 1010, 192, M_DIRT, 0);
  Ground(520, 1010, 232, M_DIRT);
  TBlock(300, 104, 336, 169, M_ONER, 0);
  TBlock(640, 96, 676, 191, M_ONEL, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  TBlock(514, 192, 530, 232, M_ROCK, 3);
  AddEnt(100, 140, 1);
  AddExit(880, 231);
  AddTorch(220, 120); AddTorch(460, 120); AddTorch(800, 200);
  DCrystals(160, 169, 5); DCrystals(760, 169, 4); DCrystals(940, 231, 3);
  AddGear(560, 70, 18, 1); AddGear(589, 92, 10, -1);
  AddDrip(420, 30);
End;

{ 12 (original 7) : les deux rivieres de lave }
Procedure Lev12;
Begin
  LvReset(1100); LvName := LevNm[12]; LvTheme := 3;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_BUILD] := 4; LvStock[SK_BLOCK] := 2; LvStock[SK_BOMB] := 2; LvStock[SK_CLIMB] := 6;
  LvHint := 'Deux ponts ; un bloqueur retient la foule, une bombe le lib'#138're ensuite.';
  Ceiling(0, 1099, 16, M_ROCK);
  TBlock(-10, 200, 380, 266, M_DIRT, 4);
  TBlock(426, 200, 700, 266, M_ROCK, 4);
  TBlock(746, 200, 1110, 266, M_DIRT, 4);
  AddLiq(381, 425, 226, LQ_LAVA);
  AddLiq(701, 745, 226, LQ_LAVA);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(100, 170, 1);
  AddExit(980, 199);
  AddTorch(260, 140); AddTorch(560, 150); AddTorch(860, 140);
  DChain(403, 18, 120); DChain(723, 18, 110);
  AddGear(180, 80, 20, 1);
  DPipe(500, 90, 1080, 90, 6);
End;

{ 13 (nouveau) : un double pont au-dessus de l'acide }
Procedure Lev13;
Begin
  LvReset(1000); LvName := LevNm[13]; LvTheme := 4;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_BUILD] := 3; LvStock[SK_BLOCK] := 1; LvStock[SK_BOMB] := 1; LvStock[SK_FLOAT] := 4;
  LvHint := 'Le puits est trop large pour un seul pont : relancez le constructeur quand il s''arr'#136'te.';
  Ceiling(0, 999, 16, M_ROCK);
  TBlock(-10, 200, 400, 266, M_DIRT, 4);
  TBlock(488, 176, 1010, 266, M_ROCK, 0);
  AddLiq(401, 487, 220, LQ_ACID);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  AddEnt(120, 170, 1);
  AddExit(880, 175);
  AddTorch(300, 140); AddTorch(640, 120);
  DPipe(380, 60, 540, 60, 8); DPipe(540, 60, 540, 175, 8);
  AddDrip(450, 30); AddDrip(470, 40);
  AddGear(760, 70, 22, 1); AddGear(793, 96, 12, -1);
End;

{ 14 (original 8) : au fond du volcan }
Procedure Lev14;
Begin
  LvReset(1100); LvName := LevNm[14]; LvTheme := 3;
  LvTotal := 24; LvNeed := 20; LvRate := 50; LvTime := 300;
  LvStock[SK_FLOAT] := 24; LvStock[SK_CLIMB] := 24; LvStock[SK_BUILD] := 2;
  LvHint := 'Parachutes pour deux grandes chutes, l'''#130'chelle, puis un escalier sur l''acier.';
  Ceiling(0, 1099, 8, M_ROCK);
  TBlock(20, 52, 250, 66, M_ROCK, 5);
  TBlock(20, 140, 560, 154, M_ROCK, 5);
  Ground(540, 1110, 236, M_DIRT);
  TBlock(-10, 248, 545, 266, M_ROCK, 0);
  AddLiq(14, 539, 240, LQ_LAVA);
  TBlock(700, 110, 1110, 126, M_ROCK, 0);
  TBlock(900, 92, 914, 109, M_STEEL, 0);
  AddLadder(700, 109, 235, 1);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(90, 30, 1);
  AddExit(1010, 109);
  AddTorch(300, 110); AddTorch(620, 196); AddTorch(820, 80);
  AddGear(420, 60, 24, 1); AddGear(455, 88, 12, -1);
  DChain(600, 10, 90);
End;

{ 15 (nouveau) : la montagne percee }
Procedure Lev15;
Begin
  LvReset(1100); LvName := LevNm[15]; LvTheme := 0;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_MINE] := 3; LvStock[SK_BASH] := 2; LvStock[SK_FLOAT] := 2; LvStock[SK_DIG] := 1;
  LvHint := 'Le mineur bute sur l''acier : un tunnelier longe la dalle, puis on reprend la descente.';
  Ceiling(0, 1099, 10, M_ROCK);
  TBlock(-10, 60, 800, 266, M_DIRT, 0);
  TBlock(300, 128, 560, 136, M_STEEL, 0);
  TBlock(780, 30, 796, 59, M_STEEL, 0);
  TBlob(200, 200, 60, 30, M_ROCK);
  Ground(790, 1110, 232, M_DIRT);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(70, 30, 1);
  AddExit(980, 231);
  AddTorch(860, 180); AddTorch(480, 40);
  DShrooms(330, 59); DShrooms(600, 59);
  AddGear(950, 80, 22, 1);
  AddDrip(880, 30);
End;

{ 16 (original 9) : le passage enseveli }
Procedure Lev16;
Begin
  LvReset(1100); LvName := LevNm[16]; LvTheme := 1;
  LvTotal := 24; LvNeed := 20; LvRate := 50; LvTime := 300;
  LvStock[SK_CLIMB] := 2; LvStock[SK_FLOAT] := 24; LvStock[SK_MINE] := 3; LvStock[SK_BUILD] := 3;
  LvStock[SK_BLOCK] := 1; LvStock[SK_BOMB] := 1;
  LvHint := 'Creusez sous l''enceinte d''acier, franchissez la lave, puis montez l'''#130'chelle.';
  Ceiling(0, 1099, 12, M_ROCK);
  TBlock(40, 80, 300, 190, M_DIRT, 0);
  TBlock(40, 40, 54, 79, M_STEEL, 0);
  TBlock(282, 36, 300, 79, M_STEEL, 0);
  TBlock(40, 170, 110, 190, M_STEEL, 0);
  Ground(-10, 420, 226, M_DIRT);
  TBlock(481, 226, 1110, 266, M_DIRT, 4);
  AddLiq(421, 480, 238, LQ_LAVA);
  TBlock(400, 246, 500, 266, M_ROCK, 0);
  TBlock(700, 120, 1110, 136, M_ROCK, 0);
  AddLadder(700, 119, 225, 1);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(120, 56, 1);
  AddExit(960, 119);
  AddTorch(360, 150); AddTorch(600, 170); AddTorch(860, 80);
  DScaffold(520, 140, 640, 225);
  AddGear(380, 60, 18, -1);
End;

{ 17 (nouveau) : la cathedrale de cristal }
Procedure Lev17;
Begin
  LvReset(1200); LvName := LevNm[17]; LvTheme := 2;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_MINE] := 2; LvStock[SK_BUILD] := 4; LvStock[SK_BASH] := 1; LvStock[SK_DIG] := 1;
  LvHint := 'Un mineur traverse le cristal ; deux escaliers m'#138'nent au balcon de la sortie.';
  Ceiling(0, 1199, 14, M_CRYST);
  TBlock(-10, 90, 300, 120, M_ROCK, 4);
  TBlock(300, 64, 620, 190, M_CRYST, 6);
  Ground(-10, 1210, 230, M_DIRT);
  TBlock(896, 183, 1210, 266, M_ROCK, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1186, 0, 1210, 255, M_ROCK, 4);
  AddEnt(80, 60, 1);
  AddExit(1040, 182);
  DCrystals(700, 229, 6); DCrystals(1120, 182, 4); DCrystals(200, 89, 3);
  AddTorch(760, 160); AddTorch(980, 120);
  AddGear(700, 80, 20, 1);
  AddDrip(820, 30);
End;

{ 18 (nouveau) : les flammes }
Procedure Lev18;
Begin
  LvReset(1200); LvName := LevNm[18]; LvTheme := 3;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_MINE] := 2; LvStock[SK_DIG] := 1; LvStock[SK_BLOCK] := 1; LvStock[SK_FLOAT] := 2;
  LvHint := 'Les buses crachent le feu par intervalles : passez par-dessous et reprenez l'''#130'chelle.';
  Ceiling(0, 1199, 12, M_ROCK);
  TBlock(-10, 150, 680, 180, M_DIRT, 0);
  TBlock(720, 150, 1210, 180, M_DIRT, 0);
  TBlock(-10, 180, 300, 266, M_DIRT, 0);
  Ground(300, 1210, 232, M_ROCK);
  AddTrap(1, 520, 149); AddTrap(1, 580, 149); AddTrap(1, 640, 149);
  AddLadder(720, 149, 231, 1);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1186, 0, 1210, 255, M_ROCK, 4);
  AddEnt(110, 120, 1);
  AddExit(1000, 149);
  AddTorch(260, 110); AddTorch(880, 110); AddTorch(500, 210);
  AddGear(380, 70, 20, 1); AddGear(412, 94, 12, -1);
  DPipe(440, 120, 700, 120, 6);
End;

{ 19 (nouveau) : le labyrinthe }
Procedure Lev19;
Begin
  LvReset(1300); LvName := LevNm[19]; LvTheme := 1;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 300;
  LvStock[SK_DIG] := 2; LvStock[SK_BASH] := 1; LvStock[SK_CLIMB] := 2; LvStock[SK_BUILD] := 2;
  LvStock[SK_MINE] := 1;
  LvHint := 'Trois '#130'tages : descendez au bon endroit, la lave attend '#133' gauche.';
  Ceiling(0, 1299, 12, M_ROCK);
  TBlock(-10, 70, 600, 90, M_DIRT, 0);
  TBlock(600, 30, 616, 90, M_STEEL, 0);
  TBlock(300, 150, 1000, 170, M_DIRT, 0);
  TBlock(700, 100, 730, 149, M_ONEL, 0);
  TBlock(1000, 90, 1016, 170, M_STEEL, 0);
  Ground(-10, 1310, 230, M_ROCK);
  TBlock(400, 170, 416, 229, M_STEEL, 0);
  TCarve(14, 175, 399, 248, 0);
  AddLiq(14, 399, 236, LQ_LAVA);
  TBlock(900, 160, 930, 229, M_ONER, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1286, 0, 1310, 255, M_ROCK, 4);
  AddEnt(80, 40, 1);
  AddExit(1150, 229);
  AddTorch(200, 40); AddTorch(500, 120); AddTorch(1100, 190);
  DLadder(1050, 40, 220);
  AddGear(820, 60, 20, 1);
End;

{ 20 (nouveau) : l'ecrabouilleur }
Procedure Lev20;
Begin
  LvReset(1100); LvName := LevNm[20]; LvTheme := 1;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 300;
  LvStock[SK_BUILD] := 3; LvStock[SK_MINE] := 2; LvStock[SK_BLOCK] := 1; LvStock[SK_BOMB] := 1;
  LvHint := 'L'''#130'crabouilleur frappe tout ce qui passe dessous : passez par-dessus, puis par-dessous.';
  Ceiling(0, 1099, 12, M_ROCK);
  TBlock(-10, 200, 729, 236, M_DIRT, 0);
  Ground(-10, 1110, 246, M_ROCK);
  AddTrap(0, 400, 199); AddTrap(0, 720, 199);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1086, 0, 1110, 255, M_ROCK, 4);
  AddEnt(100, 170, 1);
  AddExit(950, 245);
  AddTorch(250, 150); AddTorch(560, 150); AddTorch(860, 190);
  DScaffold(820, 150, 1000, 244);
  AddGear(560, 60, 22, 1); AddGear(593, 86, 12, -1);
End;

{ 21 (nouveau) : la tour }
Procedure Lev21;
Begin
  LvReset(1000); LvName := LevNm[21]; LvTheme := 0;
  LvTotal := 20; LvNeed := 16; LvRate := 50; LvTime := 300;
  LvStock[SK_CLIMB] := 20; LvStock[SK_FLOAT] := 20; LvStock[SK_BUILD] := 2;
  LvStock[SK_BLOCK] := 1; LvStock[SK_BOMB] := 1;
  LvHint := 'Des athl'#138'tes pour la tour ; un pont au sommet '#130'vite les pics au pied.';
  Ceiling(0, 999, 10, M_ROCK);
  Ground(-10, 1010, 220, M_DIRT);
  TBlock(500, 140, 620, 222, M_STEEL, 0);
  TBlock(500, 90, 620, 139, M_ROCK, 0);
  AddSpikes(624, 650, 219);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(986, 0, 1010, 255, M_ROCK, 4);
  AddEnt(150, 190, 1);
  AddExit(880, 219);
  AddTorch(300, 160); AddTorch(760, 160);
  DScaffold(380, 100, 480, 218);
  AddGear(800, 60, 20, 1); AddGear(831, 86, 12, -1);
End;

{ 22 (nouveau) : l'usine engloutie }
Procedure Lev22;
Begin
  LvReset(1300); LvName := LevNm[22]; LvTheme := 5;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_BASH] := 1; LvStock[SK_DIG] := 1; LvStock[SK_BUILD] := 3; LvStock[SK_BLOCK] := 1;
  LvStock[SK_BOMB] := 1;
  LvHint := 'Les poutres d''acier r'#130'sistent '#133' tout ; le bois et la brique c'#138'dent.';
  Ceiling(0, 1299, 12, M_ROCK);
  TBlock(-10, 80, 420, 88, M_GIRDER, 0);
  TBlock(300, 40, 330, 79, M_BRICK, 0);
  TBlock(400, 150, 760, 160, M_WOOD, 0);
  TBlock(400, 128, 407, 149, M_GIRDER, 0);
  TBlock(760, 100, 776, 176, M_GIRDER, 0);
  TBlock(400, 200, 1000, 208, M_GIRDER, 0);
  TBlock(400, 170, 410, 199, M_GIRDER, 0);
  TBlock(1048, 200, 1310, 266, M_ROCK, 0);
  TBlock(-10, 236, 1310, 266, M_ROCK, 0);
  AddLiq(14, 1047, 228, LQ_WATER);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1286, 0, 1310, 255, M_ROCK, 4);
  AddEnt(90, 50, 1);
  AddExit(1180, 199);
  DPost(400, 160); DPost(500, 208); DPost(700, 208); DPost(900, 208);
  AddTorch(200, 40); AddTorch(1100, 150);
  AddGear(600, 60, 24, 1); AddGear(637, 88, 12, -1); AddGear(950, 120, 20, 1);
  DPipe(800, 60, 1280, 60, 8);
End;

{ 23 (nouveau) : les profondeurs }
Procedure Lev23;
Begin
  LvReset(1200); LvName := LevNm[23]; LvTheme := 5;
  LvTotal := 20; LvNeed := 17; LvRate := 50; LvTime := 300;
  LvStock[SK_FLOAT] := 20; LvStock[SK_BASH] := 1; LvStock[SK_BUILD] := 3; LvStock[SK_DIG] := 1;
  LvStock[SK_BLOCK] := 1; LvStock[SK_BOMB] := 1;
  LvHint := 'Une longue chute, un mur, un bassin, puis un mur d''acier qu''on contourne par-dessous.';
  Ceiling(0, 1199, 12, M_ROCK);
  TBlock(-10, 60, 240, 76, M_ROCK, 4);
  TBlock(200, 200, 560, 266, M_DIRT, 4);
  TBlock(400, 100, 440, 199, M_ROCK, 4);
  TBlock(620, 200, 900, 224, M_DIRT, 0);
  TBlock(700, 150, 716, 224, M_STEEL, 0);
  TBlock(620, 246, 1210, 266, M_ROCK, 0);
  TBlock(601, 200, 624, 266, M_ROCK, 0);
  AddLiq(561, 600, 222, LQ_WATER);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1186, 0, 1210, 255, M_ROCK, 4);
  TBlock(-10, 120, 200, 266, M_ROCK, 4);
  AddEnt(80, 40, 1);
  AddExit(1000, 245);
  AddTorch(320, 150); AddTorch(800, 170); AddTorch(1080, 200);
  AddGear(1000, 100, 22, 1);
  DPipe(560, 120, 1180, 120, 6);
  AddDrip(600, 30); AddDrip(950, 40);
End;

{ 24 (original 10) : la traversee des Smilings }
Procedure Lev24;
Begin
  LvReset(1200); LvName := LevNm[24]; LvTheme := 3;
  LvTotal := 28; LvNeed := 24; LvRate := 50; LvTime := 360;
  LvStock[SK_CLIMB] := 4; LvStock[SK_FLOAT] := 28; LvStock[SK_BUILD] := 6; LvStock[SK_BOMB] := 2;
  LvStock[SK_BLOCK] := 4; LvStock[SK_BASH] := 2; LvStock[SK_DIG] := 2;
  LvHint := 'Deux ponts, une longue chute, de l''acier et une derni'#138're '#130'chelle.';
  Ceiling(0, 1199, 10, M_ROCK);
  TBlock(-10, 70, 260, 90, M_ROCK, 4);
  TBlock(321, 70, 540, 90, M_ROCK, 4);
  TBlock(500, 210, 820, 266, M_DIRT, 4);
  TBlock(640, 186, 654, 209, M_STEEL, 0);
  TBlock(760, 120, 900, 140, M_ROCK, 0);
  TBlock(960, 120, 1210, 266, M_ROCK, 4);
  TBlock(-10, 240, 1210, 266, M_ROCK, 0);
  AddLiq(14, 499, 232, LQ_LAVA);
  AddLiq(821, 959, 232, LQ_LAVA);
  AddLadder(760, 119, 209, 1);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1186, 0, 1210, 255, M_ROCK, 4);
  AddEnt(80, 40, 1);
  AddExit(1080, 119);
  AddTorch(200, 40); AddTorch(450, 40); AddTorch(700, 150); AddTorch(1020, 80);
  DChain(290, 10, 140); DChain(930, 10, 100);
  AddGear(600, 120, 20, 1);
End;

{ 25 (nouveau) : le coeur du volcan }
Procedure Lev25;
Begin
  LvReset(1600); LvName := LevNm[25]; LvTheme := 3;
  LvTotal := 30; LvNeed := 24; LvRate := 50; LvTime := 420;
  LvStock[SK_CLIMB] := 2; LvStock[SK_FLOAT] := 2; LvStock[SK_BOMB] := 1; LvStock[SK_BLOCK] := 1;
  LvStock[SK_BUILD] := 6; LvStock[SK_BASH] := 1; LvStock[SK_MINE] := 1; LvStock[SK_DIG] := 1;
  LvHint := 'Toutes les comp'#130'tences, dans le bon ordre : le volcan ne pardonne rien.';
  Ceiling(0, 1599, 8, M_ROCK);
  TBlock(-10, 110, 300, 128, M_ROCK, 4);
  TBlock(380, 110, 700, 150, M_DIRT, 4);
  TBlock(420, 196, 900, 212, M_ROCK, 0);
  TBlock(600, 150, 630, 195, M_ONER, 0);
  TBlock(880, 236, 1610, 266, M_DIRT, 4);
  TBlock(1100, 206, 1116, 235, M_STEEL, 0);
  TBlock(-10, 246, 1610, 266, M_ROCK, 0);
  AddLiq(14, 879, 238, LQ_LAVA);
  AddTrap(1, 520, 109); AddTrap(0, 720, 195);
  TBlock(-10, 0, 14, 255, M_ROCK, 4);
  TBlock(1586, 0, 1610, 255, M_ROCK, 4);
  AddEnt(90, 80, 1);
  AddExit(1400, 235);
  AddTorch(250, 70); AddTorch(800, 160); AddTorch(1250, 180);
  AddGear(1000, 100, 26, 1); AddGear(1040, 130, 14, -1);
  DChain(340, 8, 170); DPipe(1150, 70, 1580, 70, 8);
  AddDrip(500, 30); AddDrip(1300, 30);
End;

{ ==================================================================== }
{ Simulation : les regles des Smilings                                  }
{ ==================================================================== }

Procedure Sparks(X, Y, N, K : LongInt); Forward;

Function Alive(I : LongInt) : Boolean;
Begin
  Alive := (SS[I] >= ST_WALK) And (SS[I] <= ST_EXIT);
End;

{ etats ou le Smiling est debout sur le sol et peut recevoir un travail }
Function Grounded(I : LongInt) : Boolean;
Var S : LongInt;
Begin
  S := SS[I];
  Grounded := (S = ST_WALK) Or (S = ST_SHRUG) Or (S = ST_BUILD) Or (S = ST_BASH) Or (S = ST_MINE) Or (S = ST_DIG);
End;

Function AliveCount : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To Released Do
    If Alive(I) Then Inc(N);
  AliveCount := N;
End;

{ intervalle entre deux sorties (en pas) pour un debit de 1 a 99 }
Function RelInterval(R : LongInt) : LongInt;
Begin
  RelInterval := MaxI(4, ((53 - R Div 2) * 25) Div 17);
End;

{ un ordre encore en attente est rendu au stock (Smiling perdu avant
  d'avoir pu l'employer) }
Procedure Refund(I : LongInt);
Begin
  If SP[I] > 0 Then Inc(Stock[SP[I] - 1]);
  SP[I] := 0;
End;

Procedure Kill(I, St : LongInt);
Begin
  Refund(I);
  SS[I] := St; SW[I] := 0; SA[I] := 0; SBomb[I] := 0;
  Case St Of
    ST_DROWN : Inc(EvDrown);
    ST_BURN : Inc(EvBurn);
    ST_SPLAT : Inc(EvSplat);
  End;
End;

Procedure Explode(I : LongInt);
Begin
  Crater(SX[I], SY[I] - 6, 14);
  Sparks(SX[I], SY[I] - 6, 40, 0);
  Refund(I);
  SS[I] := ST_DEAD; SBomb[I] := 0;
  Inc(Lost);
  Inc(EvPop);
End;

{ un bloqueur devant ce Smiling ? }
Function BlockerAhead(I : LongInt) : Boolean;
Var J, Dx : LongInt;
Begin
  BlockerAhead := False;
  For J := 1 To Released Do
    If (J <> I) And (SS[J] = ST_BLOCK) Then
    Begin
      Dx := SX[J] - SX[I];
      If (AbsI(SY[J] - SY[I]) <= 10) And (Dx * SD[I] > 0) And (AbsI(Dx) <= 6) Then
      Begin
        BlockerAhead := True;
        Exit;
      End;
    End;
End;

Procedure StartFall(I : LongInt);
Begin
  SS[I] := ST_FALL; SF[I] := 0; SW[I] := 0;
End;

{ reposer au sol apres un deplacement horizontal : descend de 3 points
  au plus, sinon chute }
Procedure Settle(I : LongInt);
Var D : LongInt;
Begin
  If Solid(SX[I], SY[I] + 1) Then Exit;
  D := 1;
  While (D <= 3) And Not Solid(SX[I], SY[I] + 1 + D) Do Inc(D);
  If D <= 3 Then SY[I] := SY[I] + D Else StartFall(I);
End;

Procedure DoWalk(I : LongInt);
Var Nx, S, J : LongInt;
Begin
  If BlockerAhead(I) Then
  Begin
    SD[I] := -SD[I];
    Exit;
  End;
  { echelle des Smilings : un marcheur au pied d'une echelle y monte }
  For J := 0 To NLad - 1 Do
    If (AbsI(SX[I] - LdX[J]) <= 2) And (AbsI(SY[I] - LdBot[J]) <= 3) Then
    Begin
      SX[I] := LdX[J]; SS[I] := ST_LADDER; SL[I] := J; SW[I] := 0;
      Exit;
    End;
  Nx := SX[I] + SD[I];
  If Solid(Nx, SY[I]) Then
  Begin
    S := 1;
    While (S <= STEPUP) And Solid(Nx, SY[I] - S) Do Inc(S);
    If S <= STEPUP Then
    Begin
      SX[I] := Nx; SY[I] := SY[I] - S;
    End
    Else If (SClimb[I] <> 0) And (Nx >= 0) And (Nx < LvW) Then
    Begin
      SS[I] := ST_CLIMB; SW[I] := 0;
    End
    Else SD[I] := -SD[I];
  End
  Else
  Begin
    SX[I] := Nx;
    Settle(I);
  End;
End;

Procedure DoFall(I : LongInt);
Var K : LongInt;
Begin
  For K := 1 To 3 Do
  Begin
    If Solid(SX[I], SY[I] + 1) Then
    Begin
      If SF[I] > FALLMAX Then Kill(I, ST_SPLAT)
      Else
      Begin
        SS[I] := ST_WALK; SW[I] := 0;
      End;
      Exit;
    End;
    SY[I] := SY[I] + 1; SF[I] := SF[I] + 1;
  End;
  If (SFloat[I] <> 0) And (SF[I] >= 20) Then
  Begin
    SS[I] := ST_FLOAT; SW[I] := 0;
  End;
End;

Procedure DoFloat(I : LongInt);
Var K, N : LongInt;
Begin
  Inc(SW[I]);
  N := 1 + (SW[I] Mod 2);
  If SW[I] < 6 Then N := 2;
  For K := 1 To N Do
  Begin
    If Solid(SX[I], SY[I] + 1) Then
    Begin
      SS[I] := ST_WALK; SW[I] := 0; SF[I] := 0;
      Exit;
    End;
    SY[I] := SY[I] + 1;
  End;
End;

Procedure DoClimb(I : LongInt);
Var D, K, Q : LongInt;
Begin
  Inc(SW[I]);
  D := SD[I];
  If Solid(SX[I], SY[I] - 14) Then
  Begin
    { bosse de la paroi (jusqu'a 4 points) : il s'en ecarte ; sinon surplomb }
    Q := 0;
    For K := 1 To 4 Do
      If (Q = 0) And Not Solid(SX[I] - K * D, SY[I] - 14) And
         Not Solid(SX[I] - K * D, SY[I] - 7) And Not Solid(SX[I] - K * D, SY[I]) Then Q := K;
    If Q = 0 Then
    Begin
      { surplomb : le grimpeur lache prise et tombe en arriere }
      SD[I] := -D;
      StartFall(I);
      Inc(EvLetGo);
      Exit;
    End;
    SX[I] := SX[I] - Q * D;
  End;
  If (SW[I] Mod 4) = 3 Then Exit;
  SY[I] := SY[I] - 1;
  { la paroi recule : il la suit (jusqu'a 4 points), sinon il est en haut }
  Q := 0;
  For K := 4 DownTo 1 Do
    If Solid(SX[I] + K * D, SY[I]) Then Q := K;
  If Q = 0 Then
  Begin
    SS[I] := ST_HOIST; SW[I] := 0;
  End
  Else SX[I] := SX[I] + (Q - 1) * D;
End;

Procedure DoHoist(I : LongInt);
Begin
  Inc(SW[I]);
  If SW[I] >= 8 Then
  Begin
    SX[I] := SX[I] + SD[I];
    If Not Solid(SX[I], SY[I] + 1) And Solid(SX[I] + SD[I], SY[I] + 1) Then SX[I] := SX[I] + SD[I];
    SS[I] := ST_WALK; SW[I] := 0;
    Settle(I);
  End;
End;

{ Constructeur : une marche de 12 x 2 points tous les 16 pas, puis il
  monte de 2 points et avance de 4 ; 12 marches, puis il hausse les
  epaules. Sa tete arrete l'escalier : terrain a 3 points devant lui,
  entre 15 et 6 points au-dessus de ses pieds (un escalier deja construit
  sous ou devant lui, plus bas, ne l'arrete pas : on peut prolonger un
  escalier en donnant un constructeur a un Smiling qui le monte). Un
  constructeur donne a un constructeur au travail attend la fin de ses
  12 marches et l'escalier continue sans arret. }
Procedure DoBuild(I : LongInt);
Var Ph, K, Y, C : LongInt; Hit : Boolean;
Begin
  If BlockerAhead(I) Then
  Begin
    If SP[I] = SK_BUILD + 1 Then Refund(I);
    SD[I] := -SD[I]; SS[I] := ST_WALK;
    Exit;
  End;
  Inc(SW[I]);
  Ph := SW[I] Mod 16;
  If Ph = 2 Then
  Begin
    { une marche de 12 x 2 points devant les pieds }
    For K := 0 To 11 Do
    Begin
      C := 6;
      If (K = 0) Or (K = 11) Then C := 4;
      PutTer(SX[I] + SD[I] * K, SY[I] - 1, MatCol(M_BUILT, C + 2));
      PutTer(SX[I] + SD[I] * K, SY[I], MatCol(M_BUILT, C - 1));
    End;
    Inc(SN[I]);
    If SN[I] >= 10 Then Inc(EvTink);
  End
  Else If Ph = 9 Then
  Begin
    Hit := False;
    For Y := SY[I] - 15 To SY[I] - 6 Do
      If Solid(SX[I] + SD[I] * 3, Y) Then Hit := True;
    If (SX[I] + SD[I] * 4 < 0) Or (SX[I] + SD[I] * 4 >= LvW) Then Hit := True;
    If Hit Then
    Begin
      If SP[I] = SK_BUILD + 1 Then Refund(I);
      SD[I] := -SD[I]; SS[I] := ST_WALK; SW[I] := 0;
      Exit;
    End;
    SY[I] := SY[I] - 2; SX[I] := SX[I] + SD[I];
  End
  Else If (Ph = 11) Or (Ph = 13) Or (Ph = 15) Then SX[I] := SX[I] + SD[I]
  Else If Ph = 0 Then
    If SN[I] >= 12 Then
    Begin
      If SP[I] = SK_BUILD + 1 Then
      Begin
        { constructeur en attente : l'escalier continue }
        SP[I] := 0; SN[I] := 0;
      End
      Else
      Begin
        SS[I] := ST_SHRUG; SW[I] := 0;
      End;
    End;
End;

Procedure DoShrug(I : LongInt);
Begin
  Inc(SW[I]);
  If SW[I] >= 14 Then
  Begin
    SS[I] := ST_WALK; SW[I] := 0;
  End;
End;

Procedure DoBash(I : LongInt);
Var C, Cx, Y, Top, K : LongInt; Hit, Any : Boolean;
Begin
  If BlockerAhead(I) Then
  Begin
    SD[I] := -SD[I]; SS[I] := ST_WALK;
    Exit;
  End;
  Inc(SW[I]);
  If (SW[I] Mod 2) = 0 Then
  Begin
    Hit := False;
    For C := 1 To 8 Do
    Begin
      Cx := SX[I] + SD[I] * C;
      Top := SY[I] - 11;
      If C = 8 Then Top := SY[I] - 8 Else If C = 7 Then Top := SY[I] - 10;
      For Y := Top To SY[I] Do
        If Hard(Cx, Y, SD[I]) Then Hit := True;
    End;
    If Hit Then
    Begin
      SD[I] := -SD[I]; SS[I] := ST_WALK; SW[I] := 0;
      Inc(EvTing);
      Exit;
    End;
    For C := 1 To 8 Do
    Begin
      Cx := SX[I] + SD[I] * C;
      Top := SY[I] - 11;
      If C = 8 Then Top := SY[I] - 8 Else If C = 7 Then Top := SY[I] - 10;
      For Y := Top To SY[I] Do DigPix(Cx, Y, SD[I]);
    End;
    If (SW[I] Mod 4) = 0 Then
      If Not Solid(SX[I] + SD[I], SY[I]) Then
      Begin
        SX[I] := SX[I] + SD[I];
        Settle(I);
        If SS[I] <> ST_BASH Then Exit;
      End;
  End;
  If (SW[I] Mod 16) = 0 Then
  Begin
    Any := False;
    For K := 1 To 16 Do
      For Y := SY[I] - 10 To SY[I] - 2 Do
        If Solid(SX[I] + SD[I] * K, Y) Then Any := True;
    If Not Any Then
    Begin
      SS[I] := ST_WALK; SW[I] := 0;
    End;
  End;
  If Not Solid(SX[I], SY[I] + 1) Then Settle(I);
End;

Procedure DoMine(I : LongInt);
Var C, Cx, Y : LongInt; Hit : Boolean;
Begin
  If BlockerAhead(I) Then
  Begin
    SD[I] := -SD[I]; SS[I] := ST_WALK;
    Exit;
  End;
  Inc(SW[I]);
  If (SW[I] Mod 6) = 3 Then
  Begin
    Hit := False;
    For C := 0 To 10 Do
    Begin
      Cx := SX[I] + SD[I] * C;
      For Y := SY[I] - 12 + C Div 2 To SY[I] + C Div 2 Do
        If Hard(Cx, Y, SD[I]) Then Hit := True;
    End;
    If Hit Then
    Begin
      SD[I] := -SD[I]; SS[I] := ST_WALK; SW[I] := 0;
      Inc(EvTing);
      Exit;
    End;
    For C := 0 To 10 Do
    Begin
      Cx := SX[I] + SD[I] * C;
      For Y := SY[I] - 12 + C Div 2 To SY[I] + C Div 2 Do DigPix(Cx, Y, SD[I]);
    End;
  End
  Else If (SW[I] Mod 6) = 0 Then
  Begin
    SX[I] := SX[I] + 2 * SD[I]; SY[I] := SY[I] + 1;
    If Not Solid(SX[I], SY[I] + 1) Then StartFall(I);
  End;
End;

Procedure DoDig(I : LongInt);
Var X, Y : LongInt; Any, Hit : Boolean;
Begin
  Inc(SW[I]);
  If (SW[I] Mod 6) <> 0 Then Exit;
  Hit := False; Any := False;
  For Y := SY[I] + 1 To SY[I] + 2 Do
    For X := SX[I] - 5 To SX[I] + 5 Do
    Begin
      If Hard(X, Y, 0) Then Hit := True;
      If (AbsI(X - SX[I]) <= 3) And Solid(X, Y) Then Any := True;
    End;
  If Hit Then
  Begin
    SS[I] := ST_WALK; SW[I] := 0;
    Inc(EvTing);
    Exit;
  End;
  If Not Any Then
  Begin
    StartFall(I);
    Exit;
  End;
  For Y := SY[I] + 1 To SY[I] + 2 Do
    For X := SX[I] - 5 To SX[I] + 5 Do DigPix(X, Y, 0);
  SY[I] := SY[I] + 2;
End;

Procedure DoLadder(I : LongInt);
Var J : LongInt;
Begin
  J := SL[I];
  Inc(SW[I]);
  SY[I] := SY[I] - 1;
  If SY[I] <= LdTop[J] Then
  Begin
    SY[I] := LdTop[J];
    SD[I] := LdOut[J];
    SX[I] := LdEdge[J] + LdOut[J] * 2;
    SS[I] := ST_WALK; SW[I] := 0;
  End;
End;

{ dangers, pieges et sortie }
Procedure Hazards(I : LongInt);
Var J, S : LongInt;
Begin
  S := SS[I];
  If SY[I] >= WH + 8 Then
  Begin
    SS[I] := ST_DEAD; Inc(Lost);
    Exit;
  End;
  For J := 0 To NLiq - 1 Do
    If (SX[I] >= LqX1[J]) And (SX[I] <= LqX2[J]) And (SY[I] >= LqY[J] + 1) Then
    Begin
      If LqK[J] = LQ_LAVA Then Kill(I, ST_BURN) Else Kill(I, ST_DROWN);
      Exit;
    End;
  If (S = ST_CLIMB) Or (S = ST_HOIST) Or (S = ST_LADDER) Or (S = ST_OHNO) Then Exit;
  For J := 0 To NSpk - 1 Do
    If (SX[I] >= SpX1[J]) And (SX[I] <= SpX2[J]) And (SY[I] >= SpY[J] - 7) And (SY[I] <= SpY[J]) Then
    Begin
      Kill(I, ST_SPLAT);
      Exit;
    End;
  For J := 0 To NTrap - 1 Do
    If (AbsI(SX[I] - TrX[J]) <= 5) And (SY[I] <= TrY[J]) And (SY[I] >= TrY[J] - 18) Then
    Begin
      If TrK[J] = 0 Then
      Begin
        { ecrabouilleur : un Smiling a la fois, puis il se rearme }
        If TrT[J] = 0 Then
        Begin
          TrT[J] := 50;
          Refund(I);
          SS[I] := ST_DEAD; Inc(Lost);
          Inc(EvCrush);
          Exit;
        End;
      End
      Else If ((Step + TrPh[J]) Mod 100) < 34 Then
      Begin
        Kill(I, ST_BURN);
        Exit;
      End;
    End;
  If S = ST_BLOCK Then Exit;
  For J := 0 To NExit - 1 Do
    If (AbsI(SX[I] - ExX[J]) <= 3) And (SY[I] >= ExY[J] - 6) And (SY[I] <= ExY[J] + 2) Then
    Begin
      SS[I] := ST_EXIT; SW[I] := 0; SA[I] := 0; SBomb[I] := 0; SX[I] := ExX[J];
      { un ordre encore en attente est rendu au stock }
      If SP[I] > 0 Then
      Begin
        Inc(Stock[SP[I] - 1]); SP[I] := 0;
      End;
      Exit;
    End;
End;

{ ---- ordres en attente ----
  Le joueur peut donner un travail en avance, sans viser le moment exact :
  - un Tunnelier donne loin de tout mur attend d'arriver devant un mur
    (plus haut qu'une marche) et commence alors a creuser ;
  - un travail (bloqueur, constructeur, tunnelier, mineur, creuseur)
    donne a un Smiling qui tombe, plane, grimpe ou monte a l'echelle
    commence des qu'il marche de nouveau ;
  - un constructeur donne a un constructeur au travail prolonge son
    escalier : il enchaine 12 nouvelles marches sans s'arreter.
  La competence est retiree du stock au clic ; elle est rendue si le
  Smiling sort par la porte ou meurt sans l'avoir employee, si un autre
  travail la remplace, ou si l'escalier est arrete avant de continuer. Un chiffre jaune encadre au-dessus de sa tete rappelle
  l'ordre (numero de la competence, comme les touches 1 a 8). Les
  solutions de la demonstration n'emploient pas les ordres en attente. }

{ terrain devant le Smiling, a R points au plus, entre la hauteur de sa
  tete et Lo points au-dessus de ses pieds }
Function WallNear(I, R, Lo : LongInt) : Boolean;
Var C, Y : LongInt;
Begin
  WallNear := False;
  For C := 1 To R Do
    For Y := SY[I] - 10 To SY[I] - Lo Do
      If Solid(SX[I] + SD[I] * C, Y) Then
      Begin
        WallNear := True;
        Exit;
      End;
End;

{ l'ordre en attente peut-il commencer maintenant ? }
Procedure StartQueued(I : LongInt);
Var K : LongInt;
Begin
  K := SP[I] - 1;
  If (K = SK_BASH) And Not WallNear(I, 3, STEPUP + 1) Then Exit;
  SP[I] := 0;
  Case K Of
    SK_BLOCK : SS[I] := ST_BLOCK;
    SK_BUILD : SS[I] := ST_BUILD;
    SK_BASH : SS[I] := ST_BASH;
    SK_MINE : SS[I] := ST_MINE;
    SK_DIG : SS[I] := ST_DIG;
  End;
  SW[I] := 0; SN[I] := 0; SA[I] := 0;
End;

Procedure UpdateSm(I : LongInt);
Var S : LongInt;
Begin
  S := SS[I];
  Inc(SA[I]);
  If (SBomb[I] > 0) And (S <> ST_OHNO) Then
  Begin
    Dec(SBomb[I]);
    If SBomb[I] = 0 Then
    Begin
      If Grounded(I) Or (S = ST_BLOCK) Then
      Begin
        SS[I] := ST_OHNO; SW[I] := 0;
        Inc(EvOhNo);
      End
      Else
      Begin
        Explode(I);
        Exit;
      End;
    End;
  End;
  If (SP[I] > 0) And (SS[I] = ST_WALK) Then StartQueued(I);
  Case SS[I] Of
    ST_WALK : DoWalk(I);
    ST_FALL : DoFall(I);
    ST_FLOAT : DoFloat(I);
    ST_CLIMB : DoClimb(I);
    ST_HOIST : DoHoist(I);
    ST_BLOCK : If Not Solid(SX[I], SY[I] + 1) Then StartFall(I);
    ST_BUILD : DoBuild(I);
    ST_SHRUG : DoShrug(I);
    ST_BASH : DoBash(I);
    ST_MINE : DoMine(I);
    ST_DIG : DoDig(I);
    ST_LADDER : DoLadder(I);
    ST_OHNO :
      Begin
        Inc(SW[I]);
        If Not Solid(SX[I], SY[I] + 1) Then SY[I] := SY[I] + 1;
        If SW[I] >= 16 Then
        Begin
          Explode(I);
          Exit;
        End;
      End;
    ST_DROWN, ST_BURN, ST_SPLAT :
      Begin
        Inc(SW[I]);
        If SW[I] >= 20 Then
        Begin
          SS[I] := ST_DEAD; Inc(Lost);
        End;
        Exit;
      End;
    ST_EXIT :
      Begin
        Inc(SW[I]);
        If SW[I] >= 14 Then
        Begin
          SS[I] := ST_SAVED; Inc(Saved);
          Inc(EvSaved);
        End;
        Exit;
      End;
  End;
  If Alive(I) And (SS[I] <> ST_EXIT) And (SS[I] < ST_DROWN) Then Hazards(I);
End;

{ ---- competences ---- }

Function CanAssign(I, K : LongInt) : Boolean;
Var S : LongInt;
Begin
  CanAssign := False;
  If (I < 1) Or (I > Released) Then Exit;
  S := SS[I];
  If (S < ST_WALK) Or (S > ST_LADDER) Then Exit;
  Case K Of
    SK_CLIMB : CanAssign := SClimb[I] = 0;
    SK_FLOAT : CanAssign := SFloat[I] = 0;
    SK_BOMB : CanAssign := SBomb[I] = 0;
    SK_BLOCK : CanAssign := Grounded(I);
    SK_BUILD : CanAssign := Grounded(I) And ((S <> ST_BUILD) Or (SN[I] >= 9));
    SK_BASH : CanAssign := Grounded(I) And (S <> ST_BASH);
    SK_MINE : CanAssign := Grounded(I) And (S <> ST_MINE);
    SK_DIG : CanAssign := Grounded(I) And (S <> ST_DIG);
  End;
End;

Function Assign(I, K : LongInt) : Boolean;
Begin
  Assign := False;
  If (K < 0) Or (K >= NSK) Then Exit;
  If (Stock[K] <= 0) Or Not CanAssign(I, K) Then Exit;
  Dec(Stock[K]);
  { un travail donne tout de suite remplace l'ordre en attente }
  If (K >= SK_BLOCK) And (SP[I] > 0) Then
  Begin
    Inc(Stock[SP[I] - 1]); SP[I] := 0;
  End;
  Case K Of
    SK_CLIMB : SClimb[I] := 1;
    SK_FLOAT : SFloat[I] := 1;
    SK_BOMB : SBomb[I] := BOMBT;
    SK_BLOCK : SS[I] := ST_BLOCK;
    SK_BUILD : SS[I] := ST_BUILD;
    SK_BASH : SS[I] := ST_BASH;
    SK_MINE : SS[I] := ST_MINE;
    SK_DIG : SS[I] := ST_DIG;
  End;
  If K >= SK_BLOCK Then
  Begin
    SW[I] := 0; SN[I] := 0; SA[I] := 0;
  End;
  Inc(EvSkill);
  Assign := True;
End;

{ ce travail doit-il attendre (voir les ordres en attente) ? }
Function CanQueue(I, K : LongInt) : Boolean;
Var S : LongInt;
Begin
  CanQueue := False;
  If (I < 1) Or (I > Released) Or (K < SK_BLOCK) Or (K > SK_DIG) Then Exit;
  If (Stock[K] <= 0) Or (SP[I] = K + 1) Then Exit;
  S := SS[I];
  If (S = ST_FALL) Or (S = ST_FLOAT) Or (S = ST_CLIMB) Or (S = ST_HOIST) Or (S = ST_LADDER) Then
    CanQueue := True
  Else If (K = SK_BUILD) And (S = ST_BUILD) Then
    CanQueue := True
  Else If (K = SK_BASH) And Grounded(I) And (S <> ST_BASH) And Not WallNear(I, 14, 2) Then
    CanQueue := True;
End;

Procedure Queue(I, K : LongInt);
Begin
  If SP[I] > 0 Then Inc(Stock[SP[I] - 1]);
  Dec(Stock[K]);
  SP[I] := K + 1;
  Inc(EvSkill);
End;

{ evacuation generale }
Procedure Nuke;
Begin
  If Nuking <> 0 Then Exit;
  Nuking := 1; NukeIdx := 1;
  Lost := Lost + (LvTotal - Released);
End;

Procedure SetRate(R : LongInt);
Begin
  Rate := Clamp(R, LvRate, 99);
End;

{ ---- un pas de la partie ---- }

Procedure SimStep;
Var I : LongInt;
Begin
  If Finished <> 0 Then Exit;
  Inc(Step);
  If (Step Mod 25) = 0 Then
    If TimeLeft > 0 Then Dec(TimeLeft);
  If Step = 2 Then Inc(EvTrap);
  { trappes : ouvertes en 1 s ; premiere sortie 1,4 s apres le debut }
  If (Nuking = 0) And (Released < LvTotal) And (Step >= 35) Then
  Begin
    Dec(RelT);
    If RelT <= 0 Then
    Begin
      Inc(Released);
      I := Released;
      SX[I] := EntX[(I - 1) Mod NEnt]; SY[I] := EntY[(I - 1) Mod NEnt]; SD[I] := EntD[(I - 1) Mod NEnt];
      SS[I] := ST_FALL; SF[I] := 0; SA[I] := 0; SW[I] := 0; SN[I] := 0;
      SClimb[I] := 0; SFloat[I] := 0; SBomb[I] := 0; SL[I] := 0; SP[I] := 0;
      RelT := RelInterval(Rate);
    End;
  End;
  For I := 0 To NTrap - 1 Do
    If TrT[I] > 0 Then Dec(TrT[I]);
  For I := 1 To Released Do
    If Alive(I) Then UpdateSm(I);
  { evacuation : une bombe de plus a chaque pas }
  If Nuking <> 0 Then
  Begin
    While (NukeIdx <= Released) And Not (Alive(NukeIdx) And (SBomb[NukeIdx] = 0) And (SS[NukeIdx] <> ST_EXIT)
          And (SS[NukeIdx] < ST_OHNO)) Do Inc(NukeIdx);
    If NukeIdx <= Released Then
    Begin
      SBomb[NukeIdx] := BOMBT;
      Inc(NukeIdx);
    End;
  End;
  { fin : plus personne, ou temps ecoule }
  If TimeLeft <= 0 Then Finished := 1
  Else If ((Released >= LvTotal) Or (Nuking <> 0)) And (AliveCount = 0) Then
  Begin
    Inc(EndT);
    If EndT > 25 Then Finished := 1;
  End;
End;

Procedure StartLevel;
Var I : LongInt;
Begin
  Step := 0; Released := 0; Saved := 0; Lost := 0; Nuking := 0; NukeIdx := 1; EndT := 0; Finished := 0;
  Rate := LvRate; RelT := 1; TimeLeft := LvTime;
  For I := 0 To 7 Do Stock[I] := LvStock[I];
  For I := 1 To MaxSm Do SS[I] := ST_NONE;
  For I := 0 To NTrap - 1 Do TrT[I] := 0;
  EvTrap := 0; EvPop := 0; EvSplat := 0; EvSkill := 0; EvSaved := 0; EvDrown := 0; EvOhNo := 0; EvTink := 0;
  EvDeny := 0; EvTing := 0; EvBurn := 0; EvCrush := 0; EvLetGo := 0;
End;

{ ==================================================================== }
{ Solutions enregistrees (rejouees par /TEST et /AUTO)                   }
{ ==================================================================== }

{ chaque entree : niveau, Smiling (ordre de sortie), condition, valeur,
  competence. Conditions : 0 au pas Valeur ou apres, 1 quand X >= V,
  2 quand X <= V, 3 quand Y >= V, 4 quand Y <= V, 5 quand l'etat = V.
  Les entrees d'un meme Smiling se suivent dans l'ordre. Competence 8 :
  debit (le Smiling donne le debit voulu), 9 : evacuation generale.
  Smiling 0 : le premier marcheur qui franchit la limite (condition 1
  ou 2), quel qu'il soit ; avec la condition 0 (bombe), le premier
  bloqueur. }
Const
  C_TIME = 0; C_XGE = 1; C_XLE = 2; C_YGE = 3; C_YLE = 4; C_ST = 5;
  NSOL = 262;
  SolT : Array[0..NSOL * 5 - 1] Of LongInt = (
    { niveau 1 }
    1, 1, 1, 452, 5,
    { niveau 2 }
    2, 1, 0, 0, 0, 2, 2, 0, 0, 0, 2, 3, 0, 0, 0, 2, 4, 0, 0, 0,
    2, 5, 0, 0, 0, 2, 6, 0, 0, 0, 2, 7, 0, 0, 0, 2, 8, 0, 0, 0,
    2, 9, 0, 0, 0, 2, 10, 0, 0, 0,
    { niveau 3 }
    3, 1, 1, 460, 4, 3, 2, 1, 400, 3, 3, 2, 0, 700, 2,
    { niveau 4 }
    4, 1, 0, 0, 1, 4, 2, 0, 0, 1, 4, 3, 0, 0, 1, 4, 4, 0, 0, 1,
    4, 5, 0, 0, 1, 4, 6, 0, 0, 1, 4, 7, 0, 0, 1, 4, 8, 0, 0, 1,
    4, 9, 0, 0, 1, 4, 10, 0, 0, 1, 4, 11, 0, 0, 1, 4, 12, 0, 0, 1,
    4, 13, 0, 0, 1, 4, 14, 0, 0, 1, 4, 15, 0, 0, 1, 4, 16, 0, 0, 1,
    4, 17, 0, 0, 1, 4, 18, 0, 0, 1, 4, 19, 0, 0, 1, 4, 20, 0, 0, 1,
    { niveau 5 }
    5, 1, 1, 400, 7,
    { niveau 6 }
    6, 1, 1, 470, 3, 6, 0, 0, 1300, 9,
    { niveau 7 }
    7, 1, 1, 360, 6, 7, 1, 1, 704, 4, 7, 0, 0, 3600, 9,
    { niveau 8 }
    8, 1, 1, 253, 2, 8, 2, 1, 513, 2,
    { niveau 9 }
    9, 1, 0, 0, 1, 9, 2, 0, 0, 1, 9, 3, 0, 0, 1, 9, 4, 0, 0, 1,
    9, 5, 0, 0, 1, 9, 6, 0, 0, 1, 9, 7, 0, 0, 1, 9, 8, 0, 0, 1,
    9, 9, 0, 0, 1, 9, 10, 0, 0, 1, 9, 11, 0, 0, 1, 9, 12, 0, 0, 1,
    9, 13, 0, 0, 1, 9, 14, 0, 0, 1, 9, 15, 0, 0, 1, 9, 16, 0, 0, 1,
    9, 17, 0, 0, 1, 9, 18, 0, 0, 1, 9, 19, 0, 0, 1, 9, 20, 0, 0, 1,
    9, 1, 2, 545, 5, 9, 2, 1, 560, 3, 9, 0, 0, 2600, 9,
    { niveau 10 }
    10, 1, 1, 508, 5,
    { niveau 11 }
    11, 1, 1, 290, 5, 11, 1, 1, 600, 7,
    { niveau 12 }
    12, 1, 1, 370, 4, 12, 2, 1, 300, 3, 12, 1, 1, 690, 4, 12, 2, 0, 1600, 2,
    { niveau 13 }
    13, 1, 1, 392, 4, 13, 1, 5, 8, 4, 13, 2, 1, 330, 3, 13, 2, 0, 1600, 2,
    { niveau 14 }
    14, 1, 0, 0, 1, 14, 2, 0, 0, 1, 14, 3, 0, 0, 1, 14, 4, 0, 0, 1,
    14, 5, 0, 0, 1, 14, 6, 0, 0, 1, 14, 7, 0, 0, 1, 14, 8, 0, 0, 1,
    14, 9, 0, 0, 1, 14, 10, 0, 0, 1, 14, 11, 0, 0, 1, 14, 12, 0, 0, 1,
    14, 13, 0, 0, 1, 14, 14, 0, 0, 1, 14, 15, 0, 0, 1, 14, 16, 0, 0, 1,
    14, 17, 0, 0, 1, 14, 18, 0, 0, 1, 14, 19, 0, 0, 1, 14, 20, 0, 0, 1,
    14, 21, 0, 0, 1, 14, 22, 0, 0, 1, 14, 23, 0, 0, 1, 14, 24, 0, 0, 1,
    14, 1, 1, 860, 4,
    { niveau 15 }
    15, 1, 1, 160, 6, 15, 1, 1, 262, 5, 15, 1, 1, 570, 6,
    { niveau 16 }
    16, 1, 0, 0, 1, 16, 2, 0, 0, 1, 16, 3, 0, 0, 1, 16, 4, 0, 0, 1,
    16, 5, 0, 0, 1, 16, 6, 0, 0, 1, 16, 7, 0, 0, 1, 16, 8, 0, 0, 1,
    16, 9, 0, 0, 1, 16, 10, 0, 0, 1, 16, 11, 0, 0, 1, 16, 12, 0, 0, 1,
    16, 13, 0, 0, 1, 16, 14, 0, 0, 1, 16, 15, 0, 0, 1, 16, 16, 0, 0, 1,
    16, 17, 0, 0, 1, 16, 18, 0, 0, 1, 16, 19, 0, 0, 1, 16, 20, 0, 0, 1,
    16, 21, 0, 0, 1, 16, 22, 0, 0, 1, 16, 23, 0, 0, 1, 16, 24, 0, 0, 1,
    16, 1, 1, 180, 6, 16, 1, 1, 410, 4, 16, 1, 5, 8, 4, 16, 2, 1, 360, 3,
    16, 2, 0, 2000, 2,
    { niveau 17 }
    17, 1, 1, 290, 6, 17, 1, 1, 800, 4, 17, 1, 5, 8, 4,
    { niveau 18 }
    18, 1, 1, 400, 6,
    { niveau 19 }
    19, 1, 1, 520, 7, 19, 1, 1, 660, 7, 19, 1, 1, 890, 5,
    { niveau 20 }
    20, 1, 1, 330, 4, 20, 1, 5, 8, 4, 20, 1, 1, 650, 6, 20, 2, 1, 300, 3,
    20, 2, 0, 2000, 2,
    { niveau 21 }
    21, 1, 0, 0, 0, 21, 2, 0, 0, 0, 21, 3, 0, 0, 0, 21, 4, 0, 0, 0,
    21, 5, 0, 0, 0, 21, 6, 0, 0, 0, 21, 7, 0, 0, 0, 21, 8, 0, 0, 0,
    21, 9, 0, 0, 0, 21, 10, 0, 0, 0, 21, 11, 0, 0, 0, 21, 12, 0, 0, 0,
    21, 13, 0, 0, 0, 21, 14, 0, 0, 0, 21, 15, 0, 0, 0, 21, 16, 0, 0, 0,
    21, 17, 0, 0, 0, 21, 18, 0, 0, 0, 21, 19, 0, 0, 0, 21, 20, 0, 0, 0,
    21, 1, 0, 0, 1, 21, 2, 0, 0, 1, 21, 3, 0, 0, 1, 21, 4, 0, 0, 1,
    21, 5, 0, 0, 1, 21, 6, 0, 0, 1, 21, 7, 0, 0, 1, 21, 8, 0, 0, 1,
    21, 9, 0, 0, 1, 21, 10, 0, 0, 1, 21, 11, 0, 0, 1, 21, 12, 0, 0, 1,
    21, 13, 0, 0, 1, 21, 14, 0, 0, 1, 21, 15, 0, 0, 1, 21, 16, 0, 0, 1,
    21, 17, 0, 0, 1, 21, 18, 0, 0, 1, 21, 19, 0, 0, 1, 21, 20, 0, 0, 1,
    21, 1, 1, 606, 4, 21, 2, 1, 560, 3, 21, 2, 0, 2000, 2,
    { niveau 22 }
    22, 1, 1, 290, 5, 22, 1, 1, 700, 7, 22, 1, 1, 992, 4, 22, 0, 1, 640, 3,
    22, 0, 0, 2400, 2,
    { niveau 23 }
    23, 1, 0, 0, 1, 23, 2, 0, 0, 1, 23, 3, 0, 0, 1, 23, 4, 0, 0, 1,
    23, 5, 0, 0, 1, 23, 6, 0, 0, 1, 23, 7, 0, 0, 1, 23, 8, 0, 0, 1,
    23, 9, 0, 0, 1, 23, 10, 0, 0, 1, 23, 11, 0, 0, 1, 23, 12, 0, 0, 1,
    23, 13, 0, 0, 1, 23, 14, 0, 0, 1, 23, 15, 0, 0, 1, 23, 16, 0, 0, 1,
    23, 17, 0, 0, 1, 23, 18, 0, 0, 1, 23, 19, 0, 0, 1, 23, 20, 0, 0, 1,
    23, 1, 1, 390, 5, 23, 1, 1, 550, 4, 23, 1, 1, 680, 7, 23, 0, 1, 300, 3,
    23, 0, 0, 2000, 2,
    { niveau 24 }
    24, 1, 0, 0, 1, 24, 2, 0, 0, 1, 24, 3, 0, 0, 1, 24, 4, 0, 0, 1,
    24, 5, 0, 0, 1, 24, 6, 0, 0, 1, 24, 7, 0, 0, 1, 24, 8, 0, 0, 1,
    24, 9, 0, 0, 1, 24, 10, 0, 0, 1, 24, 11, 0, 0, 1, 24, 12, 0, 0, 1,
    24, 13, 0, 0, 1, 24, 14, 0, 0, 1, 24, 15, 0, 0, 1, 24, 16, 0, 0, 1,
    24, 17, 0, 0, 1, 24, 18, 0, 0, 1, 24, 19, 0, 0, 1, 24, 20, 0, 0, 1,
    24, 21, 0, 0, 1, 24, 22, 0, 0, 1, 24, 23, 0, 0, 1, 24, 24, 0, 0, 1,
    24, 25, 0, 0, 1, 24, 26, 0, 0, 1, 24, 27, 0, 0, 1, 24, 28, 0, 0, 1,
    24, 1, 1, 250, 4, 24, 1, 5, 8, 4, 24, 1, 1, 596, 4, 24, 1, 1, 890, 4,
    24, 1, 5, 8, 4, 24, 2, 1, 200, 3, 24, 2, 0, 3000, 2,
    { niveau 25 }
    25, 1, 1, 290, 4, 25, 1, 5, 8, 4, 25, 1, 1, 430, 6, 25, 1, 1, 590, 5,
    25, 1, 1, 650, 4, 25, 1, 5, 8, 4, 25, 1, 1, 1050, 4, 25, 2, 1, 200, 3,
    25, 2, 0, 3000, 2);

Var
  SolDone : Array[0..NSOL - 1] Of LongInt;
  SolLast, SolNext, SolNextK, SolClickT : LongInt;

Procedure SolReset;
Var K : LongInt;
Begin
  For K := 0 To NSOL - 1 Do SolDone[K] := 0;
  SolLast := 0; SolNext := 0; SolNextK := 0; SolClickT := 0;
End;

{ le Smiling I a-t-il encore des ordres a recevoir ? }
Function SolPending(I : LongInt) : Boolean;
Var E : LongInt;
Begin
  SolPending := False;
  For E := 0 To NSOL - 1 Do
    If (SolT[E * 5] = LvNum) And (SolT[E * 5 + 1] = I) And (SolDone[E] = 0) And (SolT[E * 5 + 4] < SK_RATE) Then
      SolPending := True;
End;

Function SolCond(E, I : LongInt) : Boolean;
Var V : LongInt;
Begin
  V := SolT[E * 5 + 3];
  Case SolT[E * 5 + 2] Of
    C_TIME : SolCond := Step >= V;
    C_XGE : SolCond := SX[I] >= V;
    C_XLE : SolCond := SX[I] <= V;
    C_YGE : SolCond := SY[I] >= V;
    C_YLE : SolCond := SY[I] <= V;
    C_ST : SolCond := SS[I] = V;
  Else
    SolCond := False;
  End;
End;

{ un pas de la solution du niveau courant (avant SimStep) ; SolNext :
  prochain Smiling vise (pour le curseur de la demonstration) }
Procedure SolTick;
Var E, J, I, K : LongInt; Blocked : Boolean;
Begin
  SolNext := 0;
  For E := 0 To NSOL - 1 Do
  Begin
    If (SolT[E * 5] <> LvNum) Or (SolDone[E] <> 0) Then Continue;
    I := SolT[E * 5 + 1]; K := SolT[E * 5 + 4];
    If K = SK_RATE Then
    Begin
      If Step >= SolT[E * 5 + 3] Then
      Begin
        SetRate(I);
        SolDone[E] := 1;
      End;
      Continue;
    End;
    If K = SK_NUKE Then
    Begin
      If Step >= SolT[E * 5 + 3] Then
      Begin
        Nuke;
        SolDone[E] := 1;
      End;
      Continue;
    End;
    If I = 0 Then
    Begin
      { le premier marcheur qui franchit la limite }
      For J := 1 To Released Do
        If (SolDone[E] = 0) And (((SolT[E * 5 + 2] = C_TIME) And (SS[J] = ST_BLOCK) And SolCond(E, J)) Or
           ((SS[J] = ST_WALK) And SolCond(E, J) And (SolT[E * 5 + 2] <> C_TIME) And
            (AbsI(SX[J] - SolT[E * 5 + 3]) <= 8) And Not SolPending(J))) And CanAssign(J, K) And (Stock[K] > 0) Then
          If Assign(J, K) Then
          Begin
            SolDone[E] := 1;
            SolLast := J; SolClickT := 8;
          End;
      Continue;
    End;
    Blocked := False;
    For J := 0 To E - 1 Do
      If (SolT[J * 5] = LvNum) And (SolT[J * 5 + 1] = I) And (SolDone[J] = 0) And (SolT[J * 5 + 4] < SK_RATE) Then
        Blocked := True;
    If Blocked Or (I > Released) Then Continue;
    If Not Alive(I) Then
    Begin
      SolDone[E] := 1;
      Continue;
    End;
    If (SolNext = 0) And (SolT[E * 5 + 2] <> C_TIME) Then
    Begin
      SolNext := I; SolNextK := K;
    End;
    If SolCond(E, I) And CanAssign(I, K) And (Stock[K] > 0) Then
    Begin
      If Assign(I, K) Then
      Begin
        SolDone[E] := 1;
        SolLast := I; SolClickT := 8;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Construction d'un niveau                                              }
{ ==================================================================== }

Procedure BuildLevel(N : LongInt);
Begin
  LvNum := N;
  Case N Of
    1 : Lev01; 2 : Lev02; 3 : Lev03; 4 : Lev04; 5 : Lev05;
    6 : Lev06; 7 : Lev07; 8 : Lev08; 9 : Lev09; 10 : Lev10;
    11 : Lev11; 12 : Lev12; 13 : Lev13; 14 : Lev14; 15 : Lev15; 16 : Lev16; 17 : Lev17; 18 : Lev18; 19 : Lev19; 20 : Lev20; 21 : Lev21; 22 : Lev22; 23 : Lev23; 24 : Lev24; 25 : Lev25;
  End;
  NoDirt;
  If Fast = 0 Then Compose(0, 0, LvW - 1, WH - 1);
  StartLevel;
  SolReset;
End;

{ rejouer la solution d'un niveau sans fenetre ; rend les sauves }
Function RunSolution(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  BuildLevel(N);
  K := 0;
  While (Finished = 0) And (K < 25 * 60 * 12) Do
  Begin
    SolTick;
    SimStep;
    Inc(K);
  End;
  RunSolution := Saved;
End;

{ ==================================================================== }
{ Affichage : palette, images en memoire, Smilings, decor, panneau      }
{ ==================================================================== }

Const
  { zone cliente : vue du monde, panneau, barre d'etat }
  CWant = 632; CHWant = 402;
  VX = 4; VY = 4; VW = 624; VH = 256;
  PX = 4; PY = 264; PW = 624; PH = 112;
  { icone d'un bouton : dessinee point pour point (sans agrandissement) }
  IW = 38; IH = 52;
  { panneau : 13 boutons de largeurs differentes (debit 28, competences
    42, pause / rapide / tous 30 points), puis la minicarte }
  NBTN = 13; BTX = 2; BTY = 22; BTH = 86;
  MMX = 500; MMY = 22; MMW = 122; MMH = 86;
  B_RMIN = 0; B_RPLUS = 1; B_SK = 2; B_PAUSE = 10; B_FAST = 11; B_NUKE = 12;
  { modes de l'ecran }
  GM_TITLE = 0; GM_BRIEF = 1; GM_PLAY = 2; GM_RESULT = 3;
  MaxPt = 600;
  GrpName : Array[0..4] Of String[12] = ('Facile', 'Astucieux', 'Difficile', 'Expert', 'Infernal');
  { marche : 8 images (pieds, balancement des bras, corps) }
  WFoot : Array[0..7] Of LongInt = (-3, -2, 0, 2, 3, 2, 0, -2);
  WBob : Array[0..7] Of LongInt = (1, 0, 0, 1, 1, 0, 0, 1);
  { volets de la trappe : 5 positions }
  FlapX : Array[0..4] Of LongInt = (15, 14, 11, 6, 1);
  FlapY : Array[0..4] Of LongInt = (0, 5, 10, 14, 15);

Var
  Fb : Array[0..VW * VH - 1] Of Byte;
  Pb : Array[0..PW * PH - 1] Of Byte;
  Ib : Array[0..IW * IH - 1] Of Byte;
  Mm : Array[0..MMW * MMH - 1] Of Byte;
  Pal, PalBase : Array[0..255] Of LongInt;
  BmiV, BmiP : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Tg, TgW, TgH, TgOX, TgOY, ClipY : LongInt;
  Mode, ScrX, Frm, Sel, Turbo, Paused, MouIn, MouX, MouY, Hover, HoverN, MapDirty : LongInt;
  NukeArm, CurLv, MaxLv, Won, TitleT, ResT, ResOk, ResPct : LongInt;
  BtnDown, PanelDirty, HovBtn : LongInt;
  Best : Array[1..NLEV] Of LongInt;
  PtX, PtY, PtVX, PtVY, PtC, PtT, PtK : Array[0..MaxPt - 1] Of LongInt;
  NPt : LongInt;
  DemoX, DemoY : LongInt;

{ ---- outils de couleur ---- }

Function RGB(R, G, B : LongInt) : LongInt;
Begin
  RGB := (Clamp(R, 0, 255) Shl 16) Or (Clamp(G, 0, 255) Shl 8) Or Clamp(B, 0, 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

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
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure HdrInit(A, W, H : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do WrB(A + K, 0);
  WrL(A, 16); WrL(A + 4, W); WrL(A + 8, H);
  WrW(A + 12, 1); WrW(A + 14, 8);
End;

Procedure PalToBmi;
Var K, A1, A2 : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    A1 := LongInt(@BmiV) + 16 + K * 4; A2 := LongInt(@BmiP) + 16 + K * 4;
    WrB(A1, Pal[K] And 255); WrB(A1 + 1, (Pal[K] Shr 8) And 255); WrB(A1 + 2, (Pal[K] Shr 16) And 255);
    WrB(A2, Pal[K] And 255); WrB(A2 + 1, (Pal[K] Shr 8) And 255); WrB(A2 + 2, (Pal[K] Shr 16) And 255);
  End;
End;

{ rampe de 12 teintes d'une matiere (5 : couleur de base) }
Procedure MatRamp(M, C : LongInt);
Var K, Dk : LongInt;
Begin
  Dk := Mix(RGB(((C Shr 16) And 255) * 18 Div 100, ((C Shr 8) And 255) * 18 Div 100, (C And 255) * 18 Div 100),
            $0A0C1C, 35, 100);
  For K := 0 To 5 Do PalBase[PMAT + M * NSH + K] := Mix(Dk, C, K + 1, 6);
  For K := 6 To 11 Do PalBase[PMAT + M * NSH + K] := Mix(C, $FFF6E4, (K - 5) * 11, 100);
End;

Procedure LiqRamp(K, C1, C2 : LongInt);
Var J : LongInt;
Begin
  For J := 0 To 7 Do
    If J <= 4 Then PalBase[PLIQ + K * 8 + J] := Mix(C1, C2, J, 4)
    Else PalBase[PLIQ + K * 8 + J] := Mix(C1, C2, 8 - J, 4);
End;

{ palette d'un theme (0 terre, 1 mine, 2 cristal, 3 volcan, 4 acide, 5 abysses) }
Procedure InitPalette(Th : LongInt);
Var K, Lo, Hi, Dirt, Rock, Cry : LongInt;
Begin
  For K := 0 To 255 Do PalBase[K] := 0;
  PalBase[C_BLACK] := $000000; PalBase[C_WHITE] := $FFFFFF; PalBase[C_GRAY] := $CCCCCC; PalBase[C_DGRAY] := $808080;
  PalBase[C_LGRAY] := $E6E6E6; PalBase[C_TITLE] := $1C3C8C; PalBase[C_TEXT] := $101010; PalBase[C_DIM] := $8C8C8C;
  PalBase[C_SEL] := $2850C8; PalBase[C_YEL] := $F8D838; PalBase[C_GREEN] := $30C040; PalBase[C_RED] := $E03030;
  PalBase[C_MAPBG] := $10141C; PalBase[C_PAPER] := $F0E4C0; PalBase[C_CYAN] := $50D0F0;
  Case Th Of
    1 : Begin Lo := $07080C; Hi := $50525E; Dirt := $7C5E40; Rock := $787884; Cry := $7AA8F0; End;
    2 : Begin Lo := $060818; Hi := $3E4C86; Dirt := $6A5A7E; Rock := $5E6A90; Cry := $9C84F4; End;
    3 : Begin Lo := $100404; Hi := $6E3018; Dirt := $6E3E2C; Rock := $5E4A4A; Cry := $F07850; End;
    4 : Begin Lo := $040C08; Hi := $2E5A44; Dirt := $5E6A3A; Rock := $5A6A5E; Cry := $80F0A0; End;
    5 : Begin Lo := $020814; Hi := $1E4A6E; Dirt := $4E5A64; Rock := $4C5C72; Cry := $70D0F0; End;
  Else
    Begin Lo := $0C0A10; Hi := $5A4636; Dirt := $8C5C34; Rock := $7C7A84; Cry := $7AA8F0; End;
  End;
  For K := 0 To 31 Do PalBase[PBG + K] := Mix(Lo, Hi, K * K, 31 * 31);
  MatRamp(M_DIRT, Dirt); MatRamp(M_ROCK, Rock); MatRamp(M_BRICK, $A84A2E); MatRamp(M_STEEL, $98A2B0);
  MatRamp(M_WOOD, $A06C36); MatRamp(M_CRYST, Cry); MatRamp(M_MOSS, $4E9A34); MatRamp(M_BUILT, $D2A862);
  MatRamp(M_GOLD, $E0B42E); MatRamp(M_ONER, $3CA05C); MatRamp(M_GIRDER, $B8602A); MatRamp(M_ONEL, $3C8CA8);
  LiqRamp(LQ_WATER, $1A3470, $4A86D0); LiqRamp(LQ_ACID, $1A6020, $5AD84C); LiqRamp(LQ_LAVA, $8A1A08, $FFA028);
  PalBase[W_FOAM] := $B0D8F8; PalBase[A_FOAM] := $C0F890; PalBase[L_FOAM] := $FFE070;
  PalBase[SY0] := $B86A10; PalBase[SY1] := $E4A424; PalBase[SY2] := $F8D444; PalBase[SY3] := $FFF4A8;
  PalBase[S_OUT] := $3A2008; PalBase[S_EYEW] := $FFFFFF; PalBase[S_PUPIL] := $101010; PalBase[S_MOUTH] := $8A1C10;
  PalBase[S_SHOE] := $C83030; PalBase[S_SHOE2] := $6A1010; PalBase[S_HAT] := $3060D8; PalBase[S_HAT2] := $182E78;
  PalBase[S_IRON] := $B0B8C4; PalBase[S_IRON2] := $5A6070; PalBase[S_HANDLE] := $8A5A2A; PalBase[S_CHUTE] := $F05050;
  PalBase[S_CHUTE2] := $FFF8F0; PalBase[S_PINK] := $F49890; PalBase[S_LAMP] := $FFF080;
  PalBase[C_FLAME] := $FFF4B0; PalBase[C_FLAME + 1] := $FFC040; PalBase[C_FLAME + 2] := $F07018;
  PalBase[C_FLAME + 3] := $B82C08;
  PalBase[C_PORTAL] := $70E8FF; PalBase[C_PORTAL + 1] := $40A0F0; PalBase[C_PORTAL + 2] := $7060F0;
  PalBase[C_PORTAL + 3] := $C0A8FF;
  PalBase[C_SPARK] := $FFFFC8; PalBase[C_ASH] := $2C2826; PalBase[C_SMOKE] := $7C7874; PalBase[C_GLOW] := $FFE8A0;
  PalBase[C_DKBLUE] := $102448; PalBase[C_BLUEL] := $98C8F4; PalBase[C_ORANGE] := $F08A1C; PalBase[C_GREENL] := $90F090;
  PalBase[C_DKRED] := $801010; PalBase[C_SHADOW] := $000000;
  For K := 0 To 255 Do Pal[K] := PalBase[K];
  PalToBmi;
End;

{ animation des couleurs : liquides, flammes, portail }
Procedure CyclePal;
Var K, J, S : LongInt;
Begin
  For K := 0 To 2 Do
  Begin
    S := Frm Div (3 + K);
    For J := 0 To 7 Do Pal[PLIQ + K * 8 + J] := PalBase[PLIQ + K * 8 + ((J + S) And 7)];
  End;
  For J := 0 To 3 Do Pal[C_FLAME + J] := PalBase[C_FLAME + ((J + Frm Div 2 + Hash(Frm Div 2, J, 5) Mod 2) And 3)];
  For J := 0 To 3 Do Pal[C_PORTAL + J] := PalBase[C_PORTAL + ((J + Frm Div 3) And 3)];
  PalToBmi;
End;

{ ---- dessin dans la cible courante (vue, panneau, icone) ---- }

Procedure SetTarget(T, Ox, Oy : LongInt);
Begin
  Tg := T; TgOX := Ox; TgOY := Oy; ClipY := 9999;
  Case T Of
    0 : Begin TgW := VW; TgH := VH; End;
    1 : Begin TgW := PW; TgH := PH; End;
  Else
    Begin TgW := IW; TgH := IH; End;
  End;
End;

Procedure TPix(X, Y, C : LongInt);
Begin
  If Y >= ClipY Then Exit;
  X := X - TgOX; Y := Y - TgOY;
  If (X < 0) Or (Y < 0) Or (X >= TgW) Or (Y >= TgH) Then Exit;
  Case Tg Of
    0 : Fb[(VH - 1 - Y) * VW + X] := C;
    1 : Pb[(PH - 1 - Y) * PW + X] := C;
  Else
    Ib[Y * IW + X] := C;
  End;
End;

Function TGet(X, Y : LongInt) : LongInt;
Begin
  X := X - TgOX; Y := Y - TgOY;
  TGet := 0;
  If (X < 0) Or (Y < 0) Or (X >= TgW) Or (Y >= TgH) Then Exit;
  Case Tg Of
    0 : TGet := Fb[(VH - 1 - Y) * VW + X];
    1 : TGet := Pb[(PH - 1 - Y) * PW + X];
  Else
    TGet := Ib[Y * IW + X];
  End;
End;

Procedure TRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do TPix(X, Y, C);
End;

Procedure TLine(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    TPix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do TPix(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

{ assombrir (voile des boites sur la vue) }
Procedure TDim(X1, Y1, X2, Y2 : LongInt);
Var X, Y, C : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      C := TGet(X, Y);
      If (C >= PBG) And (C < PBG + 32) Then C := PBG + (C - PBG) Div 3
      Else If (C >= PMAT) And (C < PMAT + NMAT * NSH) Then C := C - (C - PMAT) Mod NSH Div 2 - 3
      Else C := PBG + 2;
      If C < PBG Then C := PBG;
      TPix(X, Y, C);
    End;
End;

{ relief d'OS/2 : clair en haut a gauche, sombre en bas a droite }
Procedure TBevel(X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var Lt, Dk : LongInt;
Begin
  If Up Then
  Begin
    Lt := C_WHITE; Dk := C_DGRAY;
  End
  Else
  Begin
    Lt := C_DGRAY; Dk := C_WHITE;
  End;
  TRect(X1, Y1, X2, Y1, Lt); TRect(X1, Y1, X1, Y2, Lt);
  TRect(X1, Y2, X2, Y2, Dk); TRect(X2, Y1, X2, Y2, Dk);
End;

{ texte 8 x 16 (police du VGA) }
Procedure TText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Ch : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    Ch := Ord(S[I]);
    If FontH > 0 Then
    Begin
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ch * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then TPix(X + (I - 1) * 8 + K, Y + R + (16 - FontH) Div 2, C);
      End;
    End
    Else
    Begin
      B := Glyph(UpCase(S[I]));
      If B >= 0 Then
        For R := 0 To 4 Do
          For K := 0 To 2 Do
            If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then TRect(X + (I - 1) * 8 + K * 2, Y + 3 + R * 2,
                                                                   X + (I - 1) * 8 + K * 2 + 1, Y + 4 + R * 2, C);
    End;
  End;
End;

Procedure TTextSh(X, Y : LongInt; S : String; C : LongInt);
Begin
  TText(X + 1, Y + 1, S, C_SHADOW);
  TText(X, Y, S, C);
End;

Procedure TTextC(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TTextSh(Cx - Length(S) * 4, Y, S, C);
End;

{ petite police 3 x 5 }
Procedure TSmall(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    B := Glyph(UpCase(S[I]));
    If B < 0 Then Continue;
    For R := 0 To 4 Do
      For K := 0 To 2 Do
        If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then TPix(X + (I - 1) * 4 + K, Y + R, C);
  End;
End;

{ grand texte (police 8 x 16 agrandie) : degrade de la rampe M, contour }
Procedure TBig(X, Y : LongInt; S : String; Sc, M : LongInt);
Var I, R, K, B, Ch, Px, Py, A, Bb : LongInt;
Begin
  If FontH = 0 Then
  Begin
    TTextSh(X, Y, S, MatCol(M, 8));
    Exit;
  End;
  For A := 0 To 1 Do
    For I := 1 To Length(S) Do
    Begin
      Ch := Ord(S[I]);
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ch * FontH + R];
        If B = 0 Then Continue;
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            Px := X + ((I - 1) * 8 + K) * Sc; Py := Y + R * Sc;
            If A = 0 Then
            Begin
              { contour et ombre }
              TRect(Px - 1, Py - 1, Px + Sc, Py + Sc, S_OUT);
              TRect(Px + 2, Py + 2, Px + Sc + 1, Py + Sc + 1, C_SHADOW);
            End
            Else
              For Bb := 0 To Sc - 1 Do
                TRect(Px, Py + Bb, Px + Sc - 1, Py + Bb, MatCol(M, 11 - (R * Sc + Bb) * 8 Div (FontH * Sc)));
          End;
      End;
    End;
End;

{ ==================================================================== }
{ Particules (eclats, terre, eclaboussures, etincelles)                 }
{ ==================================================================== }

Procedure AddPt(X, Y, Vx, Vy, C, T, K : LongInt);
Var J : LongInt;
Begin
  If NPt >= MaxPt Then J := VRnd(MaxPt) Else
  Begin
    J := NPt;
    Inc(NPt);
  End;
  PtX[J] := X * 16; PtY[J] := Y * 16; PtVX[J] := Vx; PtVY[J] := Vy; PtC[J] := C; PtT[J] := T; PtK[J] := K;
End;

{ K : 0 explosion, 1 terre, 2 eclaboussure, 3 etincelles de sortie,
  4 etincelles d'acier, 5 bulles, 6 fumee, 7 eclaboussure jaune }
Procedure Sparks(X, Y, N, K : LongInt);
Var I, C, A : LongInt;
Begin
  If (TestMode <> 0) Or (Fast <> 0) Then Exit;
  For I := 1 To N Do
  Begin
    Case K Of
      0 :
        Begin
          A := VRnd(6);
          Case A Of
            0 : C := SY2;
            1 : C := SY1;
            2 : C := C_FLAME + VRnd(3);
            3 : C := S_HAT;
            4 : C := MatCol(M_DIRT, 3 + VRnd(4));
          Else
            C := C_SPARK;
          End;
          AddPt(X, Y, VRnd(81) - 40, -VRnd(70) - 10, C, 20 + VRnd(30), 0);
        End;
      1 : AddPt(X, Y, VRnd(31) - 15, -VRnd(30) - 6, MatCol(M_DIRT, 2 + VRnd(5)), 12 + VRnd(10), 0);
      2 : AddPt(X, Y, VRnd(31) - 15, -VRnd(36) - 10, W_FOAM, 10 + VRnd(10), 0);
      3 : AddPt(X + VRnd(11) - 5, Y - VRnd(8), VRnd(11) - 5, -VRnd(12) - 4, C_PORTAL + VRnd(4), 14 + VRnd(10), 1);
      4 : AddPt(X, Y, VRnd(41) - 20, -VRnd(30) - 5, C_SPARK, 6 + VRnd(6), 0);
      5 : AddPt(X + VRnd(7) - 3, Y, VRnd(5) - 2, -6 - VRnd(6), C_BLUEL, 10 + VRnd(10), 1);
      6 : AddPt(X + VRnd(9) - 4, Y, VRnd(9) - 4, -8 - VRnd(8), C_SMOKE, 16 + VRnd(16), 1);
    Else
      AddPt(X, Y, VRnd(41) - 20, -VRnd(30) - 8, SY2, 12 + VRnd(10), 0);
    End;
  End;
End;

Procedure PartStep;
Var J, X, Y : LongInt;
Begin
  J := 0;
  While J < NPt Do
  Begin
    Dec(PtT[J]);
    If PtT[J] <= 0 Then
    Begin
      Dec(NPt);
      PtX[J] := PtX[NPt]; PtY[J] := PtY[NPt]; PtVX[J] := PtVX[NPt]; PtVY[J] := PtVY[NPt];
      PtC[J] := PtC[NPt]; PtT[J] := PtT[NPt]; PtK[J] := PtK[NPt];
      Continue;
    End;
    If PtK[J] = 0 Then PtVY[J] := PtVY[J] + 5;
    PtX[J] := PtX[J] + PtVX[J]; PtY[J] := PtY[J] + PtVY[J];
    X := PtX[J] Div 16; Y := PtY[J] Div 16;
    If (PtK[J] = 0) And Solid(X, Y) And (PtVY[J] > 0) Then
    Begin
      PtY[J] := PtY[J] - PtVY[J];
      PtVY[J] := -PtVY[J] Div 3; PtVX[J] := PtVX[J] Div 2;
    End;
    Inc(J);
  End;
End;

Procedure DrawParts;
Var J, X, Y : LongInt;
Begin
  For J := 0 To NPt - 1 Do
  Begin
    X := PtX[J] Div 16; Y := PtY[J] Div 16;
    TPix(X, Y, PtC[J]);
    If (PtK[J] = 0) And (PtT[J] > 14) Then TPix(X + 1, Y, PtC[J]);
  End;
End;

{ ==================================================================== }
{ Les Smilings                                                          }
{ ==================================================================== }

{ corps rond, eclaire en haut a gauche ; Face : 0 sourire, 1 surpris,
  2 severe, 3 inquiet, 4 joie, 5 effort, 6 assomme, 7 de dos }
Procedure SBody(Cx, Cy, R, D, Face : LongInt; Dark : Boolean);
Var X, Y, Q, C, L, E1, E2, Ey, Pd : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      Q := X * X + Y * Y;
      If Q > R * R + R Then Continue;
      If Q > (R - 1) * (R - 1) + (R - 1) Then C := S_OUT
      Else
      Begin
        L := X + Y;
        If L <= -R Then C := SY3 Else If L <= 0 Then C := SY2 Else If L <= R Then C := SY1 Else C := SY0;
        If Dark Then C := SY0;
      End;
      { casquette }
      If (Y <= -R + 2) And (C <> S_OUT) Then
      Begin
        If Y = -R + 2 Then C := S_HAT2 Else C := S_HAT;
        If (Y = -R + 1) And (X * D < 0) And (X * D > -3) Then C := C_LGRAY;
      End;
      TPix(Cx + X, Cy + Y, C);
    End;
  { visiere }
  If (Face <> 7) And (R >= 4) Then TLine(Cx + D * (R - 2), Cy - R + 2, Cx + D * (R + 2), Cy - R + 2, S_HAT2);
  If (R < 4) Or (Face = 7) Then Exit;
  If D = 0 Then Pd := 0 Else Pd := D;
  E1 := Cx - 3 + Pd; E2 := Cx + 1 + Pd; Ey := Cy - 1;
  Case Face Of
    6 :
      Begin
        TPix(E1, Ey, S_OUT); TPix(E1 + 1, Ey + 1, S_OUT); TPix(E1 + 1, Ey, S_OUT); TPix(E1, Ey + 1, S_OUT);
        TPix(E2, Ey, S_OUT); TPix(E2 + 1, Ey + 1, S_OUT); TPix(E2 + 1, Ey, S_OUT); TPix(E2, Ey + 1, S_OUT);
        TLine(Cx - 2 + Pd, Cy + 3, Cx + 2 + Pd, Cy + 3, S_OUT);
      End;
    5 :
      Begin
        TPix(E1, Ey, S_OUT); TPix(E1 + 1, Ey, S_OUT); TPix(E2, Ey, S_OUT); TPix(E2 + 1, Ey, S_OUT);
        TLine(Cx - 1 + Pd, Cy + 3, Cx + 1 + Pd, Cy + 3, S_MOUTH);
      End;
  Else
    Begin
      TRect(E1, Ey, E1 + 1, Ey + 1, S_EYEW); TRect(E2, Ey, E2 + 1, Ey + 1, S_EYEW);
      If D > 0 Then
      Begin
        TPix(E1 + 1, Ey + 1, S_PUPIL); TPix(E2 + 1, Ey + 1, S_PUPIL);
      End
      Else If D < 0 Then
      Begin
        TPix(E1, Ey + 1, S_PUPIL); TPix(E2, Ey + 1, S_PUPIL);
      End
      Else
      Begin
        TPix(E1 + 1, Ey + 1, S_PUPIL); TPix(E2, Ey + 1, S_PUPIL);
      End;
      Case Face Of
        1 : TRect(Cx - 1 + Pd, Cy + 2, Cx + Pd, Cy + 3, S_MOUTH);
        2 : TLine(Cx - 2 + Pd, Cy + 3, Cx + 2 + Pd, Cy + 3, S_OUT);
        3 :
          Begin
            TRect(Cx - 1 + Pd, Cy + 2, Cx + 1 + Pd, Cy + 3, S_MOUTH);
            TPix(E1 - 1, Ey - 1, S_OUT); TPix(E2 + 2, Ey - 1, S_OUT);
          End;
        4 :
          Begin
            TLine(Cx - 3 + Pd, Cy + 1, Cx + 3 + Pd, Cy + 1, S_MOUTH);
            TLine(Cx - 2 + Pd, Cy + 2, Cx + 2 + Pd, Cy + 2, S_MOUTH);
            TLine(Cx - 1 + Pd, Cy + 3, Cx + 1 + Pd, Cy + 3, S_PINK);
          End;
      Else
        Begin
          TPix(Cx - 2 + Pd, Cy + 2, S_MOUTH); TPix(Cx + 2 + Pd, Cy + 2, S_MOUTH);
          TLine(Cx - 1 + Pd, Cy + 3, Cx + 1 + Pd, Cy + 3, S_MOUTH);
        End;
      End;
    End;
  End;
End;

Procedure SShoe(X, Y, D : LongInt);
Begin
  TLine(X - 1, Y - 1, X + 1, Y - 1, S_SHOE);
  TLine(X - 1, Y, X + 1 + D, Y, S_SHOE2);
  If D <> 0 Then TPix(X + D + D, Y, S_SHOE2);
End;

Procedure SArm(X1, Y1, X2, Y2 : LongInt);
Begin
  TLine(X1, Y1, X2, Y2, SY0);
  TPix(X2, Y2, SY2);
  TPix(X2, Y2 + 1, S_OUT);
End;

Procedure SLeg(X1, Y1, X2, Y2 : LongInt);
Begin
  TLine(X1, Y1, X2, Y2, S_OUT);
End;

{ parachute (ouverture : 0..6) }
Procedure SChute(X, Y, Op, Sw : LongInt);
Var Rx, Ry, I, J, C, Cy : LongInt;
Begin
  Rx := 3 + Op; Ry := 2 + Op Div 2;
  Cy := Y - 24;
  For J := -Ry To 0 Do
    For I := -Rx To Rx Do
      If I * I * Ry * Ry + J * J * Rx * Rx <= Rx * Rx * Ry * Ry Then
      Begin
        If ((I + Rx) Div 3) Mod 2 = 0 Then C := S_CHUTE Else C := S_CHUTE2;
        If I * I * Ry * Ry + J * J * Rx * Rx > (Rx - 1) * (Rx - 1) * Ry * Ry Then C := S_OUT;
        If J = 0 Then C := S_OUT;
        TPix(X + I + Sw, Cy + J, C);
      End;
  TLine(X - Rx + Sw, Cy, X - 3, Y - 12, C_LGRAY);
  TLine(X + Rx + Sw, Cy, X + 3, Y - 12, C_LGRAY);
End;

{ pioche (angle 0..5) tenue en (Hx, Hy) }
Procedure SPick(Hx, Hy, D, A : LongInt);
Var Ex, Ey : LongInt;
Begin
  Case A Of
    0 : Begin Ex := Hx - D * 4; Ey := Hy - 8; End;
    1 : Begin Ex := Hx; Ey := Hy - 9; End;
    2 : Begin Ex := Hx + D * 5; Ey := Hy - 7; End;
    3 : Begin Ex := Hx + D * 8; Ey := Hy + 2; End;
    4 : Begin Ex := Hx + D * 6; Ey := Hy + 5; End;
  Else
    Begin Ex := Hx - D * 2; Ey := Hy - 8; End;
  End;
  TLine(Hx, Hy, Ex, Ey, S_HANDLE);
  { fer perpendiculaire au manche }
  TLine(Ex - (Ey - Hy) Div 4, Ey + (Ex - Hx) Div 4, Ex + (Ey - Hy) Div 4, Ey - (Ex - Hx) Div 4, S_IRON);
  TPix(Ex, Ey, S_IRON2);
End;

{ un Smiling, pieds en (X, Y) }
Procedure DrawSmil(X, Y, D, S, A, W, Cl, Fl : LongInt);
Var F, Cx, Cy, Fa, Fb_, L, K : LongInt;
Begin
  F := (A Div 2) And 7;
  Cx := X; Cy := Y - 8;
  Case S Of
    ST_WALK :
      Begin
        Cy := Cy + WBob[F];
        Fa := WFoot[F]; Fb_ := -Fa;
        SLeg(Cx - D, Cy + 4, X + Fb_ * D, Y - 1);
        SShoe(X + Fb_ * D, Y - Ord((F >= 5)), D);
        SBody(Cx, Cy, 5, D, 0, False);
        SArm(Cx + D * 3, Cy + 2, Cx + D * (3 + Fb_ Div 2) - D, Cy + 5);
        SLeg(Cx + D, Cy + 4, X + Fa * D, Y - 1);
        SShoe(X + Fa * D, Y - Ord((F >= 1) And (F <= 3)), D);
      End;
    ST_FALL, ST_LADDER :
      Begin
        If S = ST_LADDER Then
        Begin
          L := (W Div 3) And 1;
          SShoe(X - 2, Y - L, 0); SShoe(X + 2, Y - 1 + L, 0);
          SLeg(X - 2, Cy + 4, X - 2, Y - 1); SLeg(X + 2, Cy + 4, X + 2, Y - 1);
          SBody(Cx, Cy, 5, 0, 7, False);
          SArm(Cx - 4, Cy, Cx - 5, Cy - 6 + L * 3);
          SArm(Cx + 4, Cy, Cx + 5, Cy - 3 - L * 3);
        End
        Else
        Begin
          L := (A Div 2) And 1;
          SLeg(X - 2, Cy + 4, X - 2, Y - 1); SLeg(X + 2, Cy + 4, X + 2, Y - 1);
          SShoe(X - 2, Y - L, 0); SShoe(X + 2, Y - 1 + L, 0);
          SBody(Cx, Cy, 5, D, 1, False);
          SArm(Cx - 4, Cy, Cx - 6, Cy - 5 - L);
          SArm(Cx + 4, Cy, Cx + 6, Cy - 6 + L);
        End;
      End;
    ST_FLOAT :
      Begin
        L := 0;
        If W >= 6 Then L := ((A Div 6) Mod 3) - 1;
        SChute(X, Y, MinI(6, W), L);
        SLeg(X - 1, Cy + 4, X - 1, Y - 1); SLeg(X + 1, Cy + 4, X + 1, Y - 1);
        SShoe(X - 1, Y, 0); SShoe(X + 1, Y, 0);
        SBody(Cx, Cy, 5, D, 0, False);
        SArm(Cx - 4, Cy, X - 3, Y - 13);
        SArm(Cx + 4, Cy, X + 3, Y - 13);
      End;
    ST_CLIMB, ST_HOIST :
      Begin
        If S = ST_HOIST Then
        Begin
          Cy := Y - 2 - MinI(W, 8) * 6 Div 8;
          Cx := X - D * 2 + D * MinI(W, 8) Div 3;
        End
        Else
        Begin
          Cx := X - D;
          Cy := Y - 8 - ((A Div 4) And 1);
        End;
        L := (A Div 4) And 1;
        SShoe(X + D, Y - 1 - L * 2, D);
        SBody(Cx, Cy, 5, D, 0, False);
        SArm(Cx + D * 3, Cy - 1, X + D * 3, Cy - 5 + L * 2);
        If S = ST_HOIST Then SArm(Cx + D * 3, Cy, X + D * 4, Y)
        Else SArm(Cx + D * 3, Cy + 2, X + D * 3, Cy - 1 - L * 2);
      End;
    ST_BLOCK :
      Begin
        L := (A Div 10) And 1;
        SLeg(X - 2, Cy + 4, X - 3, Y - 1); SLeg(X + 2, Cy + 4, X + 3, Y - 1);
        SShoe(X - 3, Y, -1); SShoe(X + 3, Y, 1);
        SBody(Cx, Cy, 5, 0, 2, False);
        SArm(Cx - 5, Cy + 1, Cx - 9, Cy - 1 - L);
        SArm(Cx + 5, Cy + 1, Cx + 9, Cy - 1 - L);
        TPix(Cx - 9, Cy - 2 - L, C_RED); TPix(Cx + 9, Cy - 2 - L, C_RED);
      End;
    ST_BUILD, ST_SHRUG :
      Begin
        If S = ST_BUILD Then
        Begin
          L := W And 15;
          Cy := Y - 7;
          SShoe(X - D * 3, Y, D);
          SLeg(X - D * 2, Cy + 4, X - D * 3, Y - 1);
          SBody(Cx, Cy, 5, D, 5, False);
          SLeg(X + D * 2, Cy + 4, X + D * 3, Y - 2);
          SShoe(X + D * 3, Y - 1, D);
          If L < 4 Then
          Begin
            SArm(Cx + D * 3, Cy + 2, Cx + D * 7, Y - 2);
            TRect(MinI(Cx + D * 6, Cx + D * 9), Y - 3, MaxI(Cx + D * 6, Cx + D * 9), Y - 2, MatCol(M_BUILT, 8));
          End
          Else If L < 9 Then SArm(Cx + D * 3, Cy + 2, Cx + D * 6, Cy + 4 - (L And 1) * 3)
          Else
          Begin
            SArm(Cx + D * 3, Cy + 2, Cx - D * 2, Cy + 5);
            TRect(Cx - D * 4 - 1, Cy + 5, Cx - D * 4 + 1, Cy + 6, MatCol(M_BUILT, 7));
          End;
        End
        Else
        Begin
          L := MinI(W, 13);
          If L > 6 Then L := 13 - L;
          SLeg(X - 1, Cy + 4, X - 2, Y - 1); SLeg(X + 1, Cy + 4, X + 2, Y - 1);
          SShoe(X - 2, Y, D); SShoe(X + 2, Y, D);
          SBody(Cx, Cy - L Div 3, 5, D, 3, False);
          SArm(Cx - 4, Cy + 1, Cx - 6, Cy - L);
          SArm(Cx + 4, Cy + 1, Cx + 6, Cy - L);
        End;
      End;
    ST_BASH :
      Begin
        L := (W Div 2) And 3;
        SLeg(X - D, Cy + 4, X - D * 3, Y - 1); SShoe(X - D * 3, Y, D);
        SBody(Cx, Cy, 5, D, 5, False);
        SLeg(X + D, Cy + 4, X + D * 2, Y - 1); SShoe(X + D * 2, Y, D);
        If L < 2 Then
        Begin
          SArm(Cx + D * 3, Cy + 1, Cx + D * 9, Cy);
          TPix(Cx + D * 11, Cy - 2, C_WHITE); TPix(Cx + D * 11, Cy + 2, C_WHITE);
        End
        Else SArm(Cx + D * 3, Cy + 1, Cx + D * 5, Cy + 3);
        If L >= 2 Then SArm(Cx + D * 3, Cy + 3, Cx + D * 9, Cy + 3) Else SArm(Cx + D * 2, Cy + 3, Cx + D * 4, Cy + 5);
      End;
    ST_MINE :
      Begin
        L := W Mod 6;
        SLeg(X - D, Cy + 4, X - D * 3, Y - 1); SShoe(X - D * 3, Y, D);
        SBody(Cx, Cy, 5, D, 5, False);
        SLeg(X + D, Cy + 4, X + D * 2, Y - 1); SShoe(X + D * 2, Y, D);
        SPick(Cx + D * 4, Cy + 1, D, L);
        SArm(Cx + D * 2, Cy + 2, Cx + D * 4, Cy + 1);
      End;
    ST_DIG :
      Begin
        L := (W Div 3) And 1;
        Cy := Cy + L;
        SLeg(X - 2, Cy + 4, X - 3, Y - 1); SLeg(X + 2, Cy + 4, X + 3, Y - 1);
        SShoe(X - 3, Y, -1); SShoe(X + 3, Y, 1);
        SBody(Cx, Cy, 5, D, 5, False);
        TLine(Cx + D, Cy - 4 + L * 2, Cx + D, Y - 1, S_HANDLE);
        TRect(Cx + D - 1, Y - 2 + L, Cx + D + 1, Y + L, S_IRON);
        SArm(Cx - 4, Cy + 1, Cx + D - 1, Cy + 2 + L);
        SArm(Cx + 4, Cy + 1, Cx + D + 1, Cy + L);
      End;
    ST_OHNO :
      Begin
        L := W And 1;
        SLeg(X - 2, Cy + 4, X - 2, Y - 1); SLeg(X + 2, Cy + 4, X + 2, Y - 1);
        SShoe(X - 2, Y, 0); SShoe(X + 2, Y, 0);
        SBody(Cx + L, Cy, 5, 0, 3, False);
        SArm(Cx - 4 + L, Cy + 3, Cx - 4 + L, Cy - 2);
        SArm(Cx + 4 + L, Cy + 3, Cx + 4 + L, Cy - 2);
        TSmall(X - 14, Y - 26, 'OH NON', C_WHITE);
      End;
    ST_DROWN :
      Begin
        Cy := Cy + W Div 2;
        L := (A Div 3) And 1;
        SBody(Cx, Cy, 5, D, 1, False);
        SArm(Cx - 4, Cy, Cx - 6, Cy - 6 - L);
        SArm(Cx + 4, Cy, Cx + 6, Cy - 7 + L);
      End;
    ST_BURN :
      Begin
        L := 5 - W Div 5;
        If L < 2 Then L := 2;
        SBody(Cx, Y - L - 2, L, D, 6, True);
        For K := 0 To 5 Do
          TPix(Cx - 3 + Hash(K, W, 3) Mod 7, Y - L * 2 - 2 - Hash(K, W, 5) Mod 6, C_FLAME + Hash(K, W, 7) Mod 4);
      End;
    ST_SPLAT :
      Begin
        L := MinI(W, 6);
        For K := -4 - L Div 2 To 4 + L Div 2 Do
        Begin
          TPix(X + K, Y, SY1);
          If AbsI(K) < 4 Then TPix(X + K, Y - 1, SY2);
        End;
        TPix(X - 4 - L Div 2, Y, S_OUT); TPix(X + 4 + L Div 2, Y, S_OUT);
        If L < 3 Then TPix(X, Y - 2, SY3);
      End;
    ST_EXIT :
      Begin
        L := 5 - W * 5 Div 14;
        If L < 1 Then L := 1;
        Cy := Y - 4 - L - W Div 2;
        SBody(Cx, Cy, L, 0, 4, False);
        If L >= 3 Then
        Begin
          SArm(Cx - L + 1, Cy, Cx - L - 2, Cy - 5);
          SArm(Cx + L - 1, Cy, Cx + L + 2, Cy - 5);
          SShoe(X - 2, Y - W Div 2, 0); SShoe(X + 2, Y - W Div 2, 0);
        End;
      End;
  End;
  { athlete : petits signes sur la casquette }
  If (Cl <> 0) And (S <> ST_EXIT) And (S <> ST_SPLAT) And (S <> ST_BURN) Then TPix(Cx - D * 2, Cy - 6, C_GREENL);
  If (Fl <> 0) And (S <> ST_EXIT) And (S <> ST_SPLAT) And (S <> ST_BURN) And (S <> ST_FLOAT) Then
    TPix(Cx, Cy - 6, S_CHUTE);
End;

Procedure DrawSmiling(I : LongInt);
Var S, N, J : LongInt;
Begin
  S := SS[I];
  If (S = ST_NONE) Or (S = ST_SAVED) Or (S = ST_DEAD) Then Exit;
  If (SX[I] < ScrX - 20) Or (SX[I] > ScrX + VW + 20) Then Exit;
  ClipY := 9999;
  If S = ST_DROWN Then
  Begin
    J := LiqAt(SX[I], SY[I]);
    If J >= 0 Then ClipY := LqY[J];
  End;
  DrawSmil(SX[I], SY[I], SD[I], S, SA[I], SW[I], SClimb[I], SFloat[I]);
  ClipY := 9999;
  { compte a rebours de la bombe }
  If (SBomb[I] > 0) And (S <> ST_OHNO) Then
  Begin
    N := SBomb[I] Div 25 + 1;
    TTextSh(SX[I] - 3, SY[I] - 32, IStr(N), C_WHITE);
  End;
  { ordre en attente : numero de la competence, jaune et encadre }
  If (SP[I] > 0) And (S < ST_OHNO) Then
  Begin
    N := SY[I] - 32;
    If SBomb[I] > 0 Then N := N - 18;
    TLine(SX[I] - 6, N + 1, SX[I] + 6, N + 1, C_YEL); TLine(SX[I] - 6, N + 16, SX[I] + 6, N + 16, C_YEL);
    TLine(SX[I] - 6, N + 1, SX[I] - 6, N + 16, C_YEL); TLine(SX[I] + 6, N + 1, SX[I] + 6, N + 16, C_YEL);
    TTextSh(SX[I] - 3, N, IStr(SP[I]), C_YEL);
  End;
End;

{ ---- icones des boutons ----
  Chaque icone (IW x IH = 38 x 52 points, sans agrandissement) montre
  d'abord l'OUTIL ou l'EFFET de la competence, sur la moitie de l'image
  environ (mur et fleche, parachute, bombe allumee, panneau stop,
  escalier de briques, tunnel et fleche, grosse pioche et fleche en
  diagonale, pelle et trou), puis un petit Smiling qui s'en sert. Les
  formes de l'outil recoivent un contour noir (IOutline) avant qu'on
  pose le Smiling, qui a deja le sien. }

{ disque plein }
Procedure IDisc(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then TPix(Cx + X, Cy + Y, C);
End;

{ trait epais (disques de rayon R le long du segment) }
Procedure IStroke(X1, Y1, X2, Y2, R, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  For K := 0 To N Do IDisc(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, R, C);
End;

{ triangle plein }
Procedure ITri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var X, Y, D1, D2, D3, A0, A1, B0, B1 : LongInt;
Begin
  A0 := MinI(X1, MinI(X2, X3)); A1 := MaxI(X1, MaxI(X2, X3));
  B0 := MinI(Y1, MinI(Y2, Y3)); B1 := MaxI(Y1, MaxI(Y2, Y3));
  For Y := B0 To B1 Do
    For X := A0 To A1 Do
    Begin
      D1 := (X2 - X1) * (Y - Y1) - (Y2 - Y1) * (X - X1);
      D2 := (X3 - X2) * (Y - Y2) - (Y3 - Y2) * (X - X2);
      D3 := (X1 - X3) * (Y - Y3) - (Y1 - Y3) * (X - X3);
      If ((D1 >= 0) And (D2 >= 0) And (D3 >= 0)) Or ((D1 <= 0) And (D2 <= 0) And (D3 <= 0)) Then TPix(X, Y, C);
    End;
End;

{ contour : tout point vide voisin (4 directions) d'un point colore qui
  n'est pas deja sombre devient C (dans l'image de l'icone Ib) }
Function ILit(X, Y, C : LongInt) : Boolean;
Var V : LongInt;
Begin
  ILit := False;
  If (X < 0) Or (Y < 0) Or (X >= IW) Or (Y >= IH) Then Exit;
  V := Ib[Y * IW + X];
  ILit := (V <> 0) And (V <> 255) And (V <> C) And (V <> S_OUT);
End;

Procedure IOutline(C : LongInt);
Var X, Y : LongInt;
Begin
  { marquage provisoire (255) puis couleur }
  For Y := 0 To IH - 1 Do
    For X := 0 To IW - 1 Do
      If Ib[Y * IW + X] = 0 Then
        If ILit(X - 1, Y, C) Or ILit(X + 1, Y, C) Or ILit(X, Y - 1, C) Or ILit(X, Y + 1, C) Then
          Ib[Y * IW + X] := 255;
  For Y := 0 To IW * IH - 1 Do
    If Ib[Y] = 255 Then Ib[Y] := C;
End;

{ terre granuleuse (couleurs fixes, quel que soit le theme du niveau) }
Procedure IDirt(X1, Y1, X2, Y2 : LongInt);
Var X, Y, H : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      H := Hash(X, Y, 91) Mod 9;
      If Y = Y1 Then TPix(X, Y, MatCol(M_MOSS, 7))
      Else If Y = Y1 + 1 Then TPix(X, Y, MatCol(M_MOSS, 4))
      Else If H = 0 Then TPix(X, Y, MatCol(M_WOOD, 8))
      Else If H < 3 Then TPix(X, Y, MatCol(M_WOOD, 2))
      Else TPix(X, Y, MatCol(M_WOOD, 4));
    End;
End;

{ fleche pleine : trait de demi-largeur R de (X1, Y1) a la base de la
  pointe, pointe triangulaire de longueur L et de demi-largeur Hw qui
  finit en (X2, Y2) }
Procedure IArrow(X1, Y1, X2, Y2, R, L, Hw, C : LongInt);
Var Dx, Dy, N, Bx, By, Px, Py : LongInt;
Begin
  Dx := X2 - X1; Dy := Y2 - Y1;
  N := ISqrt(Dx * Dx + Dy * Dy);
  If N = 0 Then Exit;
  Bx := X2 - Dx * L Div N; By := Y2 - Dy * L Div N;
  Px := -Dy * Hw Div N; Py := Dx * Hw Div N;
  IStroke(X1, Y1, Bx, By, R, C);
  ITri(Bx + Px, By + Py, Bx - Px, By - Py, X2, Y2, C);
End;

{ un Smiling debout, pieds en (X, Y), bras leves (mains en Hx1 / Hx2, Hy) }
Procedure IStand(X, Y, D, Face, Hx1, Hx2, Hy : LongInt);
Var Cy : LongInt;
Begin
  Cy := Y - 8;
  SLeg(X - 2, Cy + 4, X - 2, Y - 1); SLeg(X + 2, Cy + 4, X + 2, Y - 1);
  SShoe(X - 2, Y, 0); SShoe(X + 2, Y, 0);
  SBody(X, Cy, 5, D, Face, False);
  SArm(X - 4, Cy + 1, Hx1, Hy);
  SArm(X + 4, Cy + 1, Hx2, Hy);
End;

{ icone d'un bouton dans l'image Ib : K = 0..7 competences, 8 debit -,
  9 debit +, 10 pause, 11 rapide, 12 tous ; A : image de l'animation }
Procedure IconPose(K, A : LongInt);
Var X, Y, J, L, C, R : LongInt;
Begin
  FillChar(Ib, SizeOf(Ib), 0);
  SetTarget(2, 0, 0);
  Case K Of
    SK_CLIMB :
      Begin
        { paroi de briques a droite, sol, grande fleche verte vers le haut }
        TRect(21, 0, 37, 51, MatCol(M_BRICK, 5));
        For Y := 0 To 51 Do
          For X := 21 To 37 Do
            If Y Mod 6 = 5 Then TPix(X, Y, MatCol(M_BRICK, 2))
            Else If (X - 21 + (Y Div 6) Mod 2 * 4) Mod 8 = 7 Then TPix(X, Y, MatCol(M_BRICK, 2))
            Else If Y Mod 6 = 0 Then TPix(X, Y, MatCol(M_BRICK, 8));
        TRect(21, 0, 22, 51, MatCol(M_BRICK, 9));
        IDirt(0, 47, 20, 51);
        IArrow(6, 43, 6, 2, 2, 11, 6, C_GREEN);
        TLine(5, 14, 5, 42, C_GREENL); TLine(2, 12, 6, 4, C_GREENL);
        IOutline(C_TEXT);
        TRect(21, 0, 21, 51, MatCol(M_BRICK, 10));
        DrawSmil(18, 34, 1, ST_CLIMB, A, 0, 0, 0);
      End;
    SK_FLOAT :
      Begin
        { grand parachute rouge et blanc, suspentes, Smiling suspendu }
        For Y := -14 To 0 Do
          For X := -18 To 18 Do
            If X * X * 196 + Y * Y * 324 <= 324 * 196 Then
            Begin
              If ((X + 18) * 5 Div 37) Mod 2 = 0 Then C := S_CHUTE Else C := S_CHUTE2;
              If (Y <= -12 + AbsI(X) Div 3) And (C = S_CHUTE2) And (X < 0) Then C := C_WHITE;
              If Y >= -1 Then C := C_DKRED;
              TPix(19 + X, 17 + Y, C);
            End;
        IOutline(C_TEXT);
        L := 0;
        If (A Div 8) Mod 2 = 1 Then L := 1;
        TLine(2, 18, 16 + L, 36, C_DGRAY); TLine(11, 18, 16 + L, 36, C_DGRAY);
        TLine(27, 18, 22 + L, 36, C_DGRAY); TLine(36, 18, 22 + L, 36, C_DGRAY);
        IStand(19 + L, 50, 1, 0, 16 + L, 22 + L, 37);
      End;
    SK_BOMB :
      Begin
        { grosse bombe noire, meche allumee, etincelle ; Smiling inquiet }
        IDisc(14, 33, 12, C_BLACK);
        IDisc(10, 28, 4, C_DGRAY);
        IDisc(9, 27, 2, C_GRAY);
        TPix(8, 26, C_WHITE); TPix(9, 26, C_WHITE);
        TRect(10, 18, 18, 22, C_DGRAY);
        TRect(10, 18, 18, 18, C_GRAY);
        IStroke(14, 17, 16, 12, 0, MatCol(M_BUILT, 8));
        IStroke(16, 12, 20, 9, 0, MatCol(M_BUILT, 8));
        IStroke(20, 9, 24, 8, 0, MatCol(M_BUILT, 8));
        IStroke(15, 17, 17, 12, 0, MatCol(M_BUILT, 4));
        IDisc(27, 7, 2, C_YEL);
        IOutline(C_TEXT);
        { etincelle : rayons qui changent avec l'animation }
        L := 4 + (A Div 2) Mod 3;
        For J := 0 To 7 Do
        Begin
          Case J Of
            0 : Begin X := 0; Y := -1; End;
            1 : Begin X := 1; Y := -1; End;
            2 : Begin X := 1; Y := 0; End;
            3 : Begin X := 1; Y := 1; End;
            4 : Begin X := 0; Y := 1; End;
            5 : Begin X := -1; Y := 1; End;
            6 : Begin X := -1; Y := 0; End;
          Else
            Begin X := -1; Y := -1; End;
          End;
          If J Mod 2 = 0 Then R := L Else R := L - 2;
          If (J + A Div 2) Mod 2 = 0 Then C := C_RED Else C := C_ORANGE;
          TLine(27 + X * 3, 7 + Y * 3, 27 + X * (R + 2), 7 + Y * (R + 2), C);
        End;
        IDisc(27, 7, 1, C_WHITE);
        TText(10, 26, '5', C_YEL);
        IStand(31, 50, 0, 3, 27, 35, 37);
      End;
    SK_BLOCK :
      Begin
        { panneau STOP rouge, fleches de demi-tour, Smiling bras ecartes }
        For Y := -11 To 11 Do
          For X := -11 To 11 Do
            If AbsI(X) + AbsI(Y) <= 16 Then
            Begin
              If AbsI(X) + AbsI(Y) >= 14 Then C := C_WHITE
              Else If (AbsI(X) >= 10) Or (AbsI(Y) >= 10) Then C := C_WHITE
              Else C := C_RED;
              TPix(19 + X, 12 + Y, C);
            End;
        TRect(18, 24, 20, 36, S_IRON2);
        TLine(18, 24, 18, 36, S_IRON);
        IArrow(8, 44, 0, 44, 1, 5, 5, C_GREEN);
        IArrow(30, 44, 37, 44, 1, 5, 5, C_GREEN);
        IOutline(C_TEXT);
        TSmall(12, 10, 'STOP', C_WHITE);
        DrawSmil(19, 50, 1, ST_BLOCK, A, 0, 0, 0);
      End;
    SK_BUILD :
      Begin
        { escalier de briques qui monte vers la droite }
        IDirt(0, 47, 37, 51);
        For J := 0 To 4 Do
        Begin
          Y := 42 - J * 5;
          TRect(13 + J * 5, Y, 37, Y + 4, MatCol(M_BRICK, 5));
          TRect(13 + J * 5, Y, 37, Y, MatCol(M_BRICK, 9));
          TRect(13 + J * 5, Y + 4, 37, Y + 4, MatCol(M_BRICK, 2));
          TRect(13 + J * 5, Y, 13 + J * 5, Y + 4, MatCol(M_BRICK, 8));
          X := 13 + J * 5 + 4 + (J Mod 2) * 3;
          While X < 37 Do
          Begin
            TRect(X, Y + 1, X, Y + 3, MatCol(M_BRICK, 2));
            X := X + 7;
          End;
        End;
        IOutline(C_TEXT);
        DrawSmil(6, 46, 1, ST_BUILD, A, (A Div 3) And 3, 0, 0);
      End;
    SK_BASH :
      Begin
        { bloc de terre perce d'un tunnel horizontal, fleche vers la droite }
        IDirt(0, 47, 15, 51);
        IDirt(16, 10, 37, 51);
        TPix(16, 10, 0); TPix(17, 10, 0); TPix(16, 11, 0);
        For Y := 29 To 46 Do
          For X := 16 To 37 Do
            If (X <= 31) Or ((X - 31) * (X - 31) * 4 + (Y - 37) * (Y - 37) <= 81 * 1) Then
              TPix(X, Y, C_MAPBG);
        IOutline(C_TEXT);
        IArrow(22, 37, 35, 37, 1, 6, 6, C_YEL);
        For J := 0 To 3 Do
          TPix(18 + Hash(J, A Div 3, 7) Mod 5, 30 + Hash(J, A Div 3, 9) Mod 14, MatCol(M_WOOD, 7));
        DrawSmil(12, 46, 1, ST_BASH, A, A Div 2, 0, 0);
      End;
    SK_MINE :
      Begin
        { grosse pioche, fleche en diagonale vers le bas }
        IDirt(0, 48, 37, 51);
        IStroke(10, 38, 24, 10, 1, S_HANDLE);
        IStroke(24, 9, 15, 4, 1, S_IRON);
        IStroke(15, 4, 11, 6, 0, S_IRON);
        IStroke(24, 9, 34, 14, 1, S_IRON);
        IStroke(34, 14, 36, 19, 0, S_IRON);
        TLine(24, 8, 15, 3, C_WHITE); TLine(25, 8, 34, 13, C_WHITE);
        TRect(22, 8, 26, 12, S_IRON2);
        IArrow(19, 25, 34, 44, 1, 8, 6, C_GREEN);
        IOutline(C_TEXT);
        L := (A Div 4) And 1;
        SLeg(7, 43, 5, 46); SShoe(5, 47, 1);
        SBody(8, 39, 5, 1, 5, False);
        SLeg(9, 43, 10, 46); SShoe(10, 47, 1);
        SArm(10, 41, 12, 35 + L);
        SArm(6, 41, 11, 38);
      End;
    SK_DIG :
      Begin
        { terre, trou vertical avec fleche vers le bas, grande pelle }
        IDirt(0, 28, 37, 51);
        TRect(6, 28, 19, 51, C_MAPBG);
        TRect(5, 28, 5, 51, MatCol(M_WOOD, 1)); TRect(20, 28, 20, 51, MatCol(M_WOOD, 7));
        { pelle plantee a droite }
        TRect(30, 5, 31, 26, S_HANDLE);
        TRect(27, 3, 34, 5, S_HANDLE);
        For Y := 24 To 39 Do
        Begin
          L := 5;
          If Y > 34 Then L := 5 - (Y - 34);
          TRect(30 - L, Y, 31 + L, Y, S_IRON);
        End;
        TRect(25, 24, 26, 33, C_WHITE);
        TRect(25, 24, 36, 24, S_IRON2);
        IOutline(C_TEXT);
        IArrow(12, 37, 12, 50, 2, 6, 6, C_YEL);
        DrawSmil(12, 34, 1, ST_DIG, A, A Div 2, 0, 0);
      End;
    8, 9 :
      Begin
        { debit : trappe en bois, signe - ou + }
        TRect(4, 4, 21, 9, MatCol(M_WOOD, 5));
        TRect(4, 4, 21, 4, MatCol(M_WOOD, 9));
        TRect(4, 9, 21, 9, MatCol(M_WOOD, 2));
        TLine(12, 5, 12, 8, MatCol(M_WOOD, 2));
        TRect(4, 24, 21, 28, C_SEL);
        If K = 9 Then TRect(10, 18, 15, 34, C_SEL);
        IOutline(C_TEXT);
        DrawSmil(13, 18, 1, ST_FALL, A, 0, 0, 0);
        TRect(4, 24, 21, 28, C_SEL);
        If K = 9 Then TRect(10, 18, 15, 34, C_SEL);
        TRect(5, 25, 20, 25, C_BLUEL);
        If K = 9 Then TRect(11, 19, 11, 33, C_BLUEL);
      End;
    10 :
      Begin
        TRect(5, 12, 10, 38, C_SEL); TRect(16, 12, 21, 38, C_SEL);
        IOutline(C_TEXT);
        TRect(6, 13, 6, 37, C_BLUEL); TRect(17, 13, 17, 37, C_BLUEL);
      End;
    11 :
      Begin
        ITri(3, 12, 3, 38, 14, 25, C_SEL);
        ITri(13, 12, 13, 38, 24, 25, C_SEL);
        IOutline(C_TEXT);
        TLine(4, 14, 4, 36, C_BLUEL); TLine(14, 14, 14, 36, C_BLUEL);
      End;
    12 :
      Begin
        { evacuation generale : champignon de l'explosion }
        For Y := -7 To 7 Do
          For X := -11 To 11 Do
            If X * X * 49 + Y * Y * 121 <= 49 * 121 Then
            Begin
              If X + Y * 2 < -8 Then C := C_YEL Else If X + Y * 2 < 4 Then C := C_ORANGE Else C := C_RED;
              TPix(13 + X, 14 + Y, C);
            End;
        TRect(10, 20, 16, 35, C_ORANGE);
        TRect(10, 20, 11, 35, C_YEL);
        TRect(15, 20, 16, 35, C_RED);
        For Y := -4 To 4 Do
          For X := -12 To 12 Do
            If X * X * 16 + Y * Y * 144 <= 16 * 144 Then
            Begin
              If Y < 0 Then C := C_ORANGE Else C := C_DKRED;
              TPix(13 + X, 38 + Y, C);
            End;
        IOutline(C_TEXT);
        For J := 0 To 4 Do
          TPix(3 + Hash(J, A Div 2, 3) Mod 21, 2 + Hash(J, A Div 2, 5) Mod 5, C_YEL);
      End;
  End;
End;

{ recopie de l'icone (1 point pour 1 point) dans la cible courante }
Procedure IconBlit(X, Y : LongInt);
Var I, J, C : LongInt;
Begin
  For J := 0 To IH - 1 Do
    For I := 0 To IW - 1 Do
    Begin
      C := Ib[J * IW + I];
      If C <> 0 Then TPix(X + I, Y + J, C);
    End;
End;

{ ==================================================================== }
{ Decor anime                                                           }
{ ==================================================================== }

{ angle (1024 pas) du vecteur (Dx, Dy), 0 vers le haut, 256 vers la droite }
Function Angle(Dx, Dy : LongInt) : LongInt;
Var Ax, Az, A, T : LongInt;
Begin
  Ax := AbsI(Dx); Az := AbsI(Dy);
  If (Ax = 0) And (Az = 0) Then
  Begin
    Angle := 0;
    Exit;
  End;
  If Ax <= Az Then T := (Ax * 256) Div Az Else T := (Az * 256) Div Ax;
  A := T Div 2 + (89 * T * (256 - T)) Div 131072;
  If Ax > Az Then A := 256 - A;
  If (Dx >= 0) And (Dy <= 0) Then Angle := A And 1023
  Else If (Dx >= 0) And (Dy > 0) Then Angle := (512 - A) And 1023
  Else If (Dx < 0) And (Dy > 0) Then Angle := (512 + A) And 1023
  Else Angle := (1024 - A) And 1023;
End;

Procedure DrawGear(Cx, Cy, R, D : LongInt);
Var X, Y, Q, A, N, C, S, Rot, In_ : LongInt;
Begin
  If (Cx + R + 4 < ScrX) Or (Cx - R - 4 > ScrX + VW) Then Exit;
  N := MaxI(6, R Div 3);
  Rot := (Frm * D * 1024 Div (N * 24)) And 1023;
  For Y := -R - 3 To R + 3 Do
    For X := -R - 3 To R + 3 Do
    Begin
      Q := X * X + Y * Y;
      If Q > (R + 3) * (R + 3) Then Continue;
      A := (Angle(X, Y) - Rot) And 1023;
      In_ := 0;
      If Q > R * R Then
      Begin
        If ((A * N * 2) Div 1024) Mod 2 = 0 Then In_ := 2;
      End
      Else If Q > (R - 4) * (R - 4) Then In_ := 1
      Else If Q <= 25 Then In_ := 3
      Else If ((A + 16) Mod 256) < 34 Then In_ := 1;
      If In_ = 0 Then Continue;
      S := 6 + (-X - Y) * 3 Div MaxI(R, 1);
      If In_ = 2 Then Dec(S);
      If (In_ = 1) And (Q > (R - 1) * (R - 1)) Then S := S - 2;
      If In_ = 3 Then
      Begin
        S := 8;
        If Q <= 4 Then S := 2;
      End;
      C := MatCol(M_STEEL, S);
      TPix(Cx + X, Cy + Y, C);
    End;
End;

Procedure DrawTorch(X, Y : LongInt);
Var K, W, J, F : LongInt;
Begin
  If (X < ScrX - 10) Or (X > ScrX + VW + 10) Then Exit;
  F := Frm Div 2;
  For K := 0 To 10 Do
  Begin
    W := (11 - K) * 3 Div 11 + Ord(Hash(F, K, X) Mod 3 = 0) - Ord(K > 8);
    J := (Hash(F, K + 20, X) Mod 3) - 1;
    If K < 3 Then J := 0;
    TLine(X - W + J * (K Div 4), Y - 3 - K, X + W + J * (K Div 4), Y - 3 - K, C_FLAME + MinI(3, (10 - K) Div 3));
    If K < 6 Then TPix(X + J, Y - 3 - K, C_FLAME);
  End;
  If Hash(F, X, 9) Mod 7 = 0 Then TPix(X + (Hash(F, 3, X) Mod 5) - 2, Y - 16 - Hash(F, 4, X) Mod 5, C_SPARK);
End;

Procedure DrawDrip(J : LongInt);
Var T, Y, Y0 : LongInt;
Begin
  If (DrX[J] < ScrX) Or (DrX[J] > ScrX + VW) Then Exit;
  T := (Frm + DrT[J]) Mod 110;
  Y0 := DrY[J];
  While (Y0 < WH) And Solid(DrX[J], Y0) Do Inc(Y0);
  If T < 30 Then
  Begin
    { la goutte grossit au plafond }
    TPix(DrX[J], Y0, C_BLUEL);
    If T > 15 Then TPix(DrX[J], Y0 + 1, C_BLUEL);
    Exit;
  End;
  T := T - 30;
  Y := Y0 + T * T Div 12;
  If (Y < WH) And Not Solid(DrX[J], Y) And (LiqAt(DrX[J], Y) < 0) Then
  Begin
    TPix(DrX[J], Y, C_BLUEL); TPix(DrX[J], Y - 1, C_BLUEL); TPix(DrX[J], Y - 2, W_FOAM);
  End
  Else If (T Mod 110) < 80 Then
  Begin
    { eclaboussure au sol }
    Y := Y0;
    While (Y < WH) And Not Solid(DrX[J], Y + 1) And (LiqAt(DrX[J], Y + 1) < 0) Do Inc(Y);
    If (T * T Div 12) - (Y - Y0) < 12 Then
    Begin
      TPix(DrX[J] - 2, Y - 1, W_FOAM); TPix(DrX[J] + 2, Y - 1, W_FOAM);
      TPix(DrX[J] - 1, Y - 2, C_BLUEL); TPix(DrX[J] + 1, Y - 2, C_BLUEL);
    End;
  End;
End;

{ trappe d'entree en bois (volets ouverts en une seconde) }
Procedure DrawHatch(X, Y : LongInt);
Var K, Op, Ty, Hx : LongInt;
Begin
  Ty := Y - 36;
  For K := 0 To 15 Do
  Begin
    TLine(X - 18, Ty + K, X + 17, Ty + K, MatCol(M_WOOD, 3 + ((K Div 4) Mod 2) * 2 + Ord(K Mod 4 = 0) * 3));
    If K Mod 4 = 3 Then TLine(X - 18, Ty + K, X + 17, Ty + K, MatCol(M_WOOD, 1));
  End;
  TRect(X - 18, Ty, X - 18, Ty + 15, MatCol(M_WOOD, 1)); TRect(X + 17, Ty, X + 17, Ty + 15, MatCol(M_WOOD, 0));
  TRect(X - 20, Ty - 2, X + 19, Ty - 1, MatCol(M_STEEL, 4));
  TRect(X - 20, Ty - 2, X + 19, Ty - 2, MatCol(M_STEEL, 8));
  TRect(X - 12, Ty, X - 11, Ty + 15, MatCol(M_STEEL, 5)); TRect(X + 10, Ty, X + 11, Ty + 15, MatCol(M_STEEL, 5));
  TPix(X - 12, Ty + 2, MatCol(M_STEEL, 9)); TPix(X + 10, Ty + 2, MatCol(M_STEEL, 9));
  TPix(X - 12, Ty + 12, MatCol(M_STEEL, 9)); TPix(X + 10, Ty + 12, MatCol(M_STEEL, 9));
  { ouverture sombre et volets }
  Op := MinI(4, MaxI(0, (Step - 2) * 4 Div 22));
  If Mode <> GM_PLAY Then Op := 0;
  If Op > 0 Then TRect(X - 15, Ty + 14, X + 14, Ty + 16, C_SHADOW);
  Hx := X - 16;
  TLine(Hx, Ty + 16, Hx + FlapX[Op], Ty + 16 + FlapY[Op], MatCol(M_WOOD, 6));
  TLine(Hx + 1, Ty + 16, Hx + 1 + FlapX[Op], Ty + 16 + FlapY[Op], MatCol(M_WOOD, 4));
  Hx := X + 15;
  TLine(Hx, Ty + 16, Hx - FlapX[Op], Ty + 16 + FlapY[Op], MatCol(M_WOOD, 6));
  TLine(Hx - 1, Ty + 16, Hx - 1 - FlapX[Op], Ty + 16 + FlapY[Op], MatCol(M_WOOD, 3));
End;

Procedure DrawTrap(J : LongInt);
Var X, Y, Hb, K, Ph, H, W : LongInt;
Begin
  X := TrX[J]; Y := TrY[J];
  If (X < ScrX - 20) Or (X > ScrX + VW + 20) Then Exit;
  If TrK[J] = 0 Then
  Begin
    { ecrabouilleur : bloc d'acier dente au bout d'une tige }
    If TrT[J] > 44 Then Hb := Y
    Else If TrT[J] > 0 Then Hb := Y - (44 - TrT[J]) * 30 Div 44
    Else Hb := Y - 30;
    TRect(X - 1, Y - 44, X + 1, Hb - 10, MatCol(M_STEEL, 6));
    TRect(X - 1, Y - 44, X - 1, Hb - 10, MatCol(M_STEEL, 9));
    For K := 0 To 9 Do TLine(X - 7, Hb - 10 + K, X + 7, Hb - 10 + K, MatCol(M_STEEL, 8 - K Div 2));
    TRect(X - 7, Hb - 10, X - 7, Hb - 1, MatCol(M_STEEL, 9)); TRect(X + 7, Hb - 10, X + 7, Hb - 1, MatCol(M_STEEL, 2));
    For K := 0 To 4 Do TPix(X - 6 + K * 3, Hb, MatCol(M_STEEL, 3));
    TPix(X - 4, Hb - 7, MatCol(M_STEEL, 11)); TPix(X + 4, Hb - 7, MatCol(M_STEEL, 11));
    If TrT[J] > 44 Then
      For K := 0 To 3 Do TPix(X - 9 + K * 6, Y - 2 - (K And 1), C_SPARK);
  End
  Else
  Begin
    { buse a flammes : active 34 pas sur 100 }
    Ph := (Step + TrPh[J]) Mod 100;
    If Ph < 34 Then
    Begin
      H := 18 - AbsI(17 - Ph) Div 6;
      For K := 0 To H Do
      Begin
        W := (H - K) * 4 Div H + Ord(Hash(Frm, K, X) Mod 2 = 0);
        TLine(X - W + (Hash(Frm Div 2, K, 1) Mod 3) - 1, Y - 4 - K, X + W, Y - 4 - K,
              C_FLAME + MinI(3, (H - K) * 4 Div (H + 1)));
      End;
      TPix(X + (Hash(Frm, 3, X) Mod 7) - 3, Y - 6 - H - Hash(Frm, 5, X) Mod 6, C_SPARK);
    End
    Else If Ph >= 88 Then
    Begin
      TPix(X, Y - 4, C_CYAN);
      If Frm And 1 = 0 Then TPix(X, Y - 5, C_BLUEL);
    End;
  End;
End;

{ ==================================================================== }
{ La vue du monde                                                       }
{ ==================================================================== }

Procedure ClampScroll;
Begin
  ScrX := Clamp(ScrX, 0, MaxI(0, LvW - VW));
End;

{ le Smiling sous le curseur (ceux qui peuvent recevoir la competence
  choisie d'abord) ; HoverN : nombre de Smilings sous le curseur }
Procedure FindHover;
Var I, Wx, Wy, Bd, D, Ok, BOk : LongInt;
Begin
  Hover := 0; HoverN := 0;
  If (MouIn = 0) Or (Mode <> GM_PLAY) Then Exit;
  Wx := MouX + ScrX; Wy := MouY;
  Bd := 9999; BOk := 0;
  For I := 1 To Released Do
    If Alive(I) And (SS[I] <> ST_EXIT) And (SS[I] < ST_OHNO) Then
      { zone de clic un peu plus large que le Smiling (il marche pendant
        qu'on vise) }
      If (AbsI(SX[I] - Wx) <= 9) And (Wy >= SY[I] - 20) And (Wy <= SY[I] + 5) Then
      Begin
        Inc(HoverN);
        D := AbsI(SX[I] - Wx) + AbsI(SY[I] - 7 - Wy);
        If (CanAssign(I, Sel) Or CanQueue(I, Sel)) And (Stock[Sel] > 0) Then Ok := 1 Else Ok := 0;
        If (Ok > BOk) Or ((Ok = BOk) And (D < Bd)) Then
        Begin
          Bd := D; Hover := I; BOk := Ok;
        End;
      End;
End;

Procedure DrawCursor;
Var X, Y, I, C : LongInt;
Begin
  If MouIn = 0 Then Exit;
  X := MouX + ScrX; Y := MouY;
  If (Hover > 0) And (Mode = GM_PLAY) Then
  Begin
    I := Hover;
    C := C_WHITE;
    If Not ((CanAssign(I, Sel) Or CanQueue(I, Sel)) And (Stock[Sel] > 0)) Then C := C_YEL;
    { cadre autour du Smiling }
    TLine(SX[I] - 8, SY[I] - 18, SX[I] - 5, SY[I] - 18, C); TLine(SX[I] - 8, SY[I] - 18, SX[I] - 8, SY[I] - 15, C);
    TLine(SX[I] + 5, SY[I] - 18, SX[I] + 8, SY[I] - 18, C); TLine(SX[I] + 8, SY[I] - 18, SX[I] + 8, SY[I] - 15, C);
    TLine(SX[I] - 8, SY[I] + 2, SX[I] - 5, SY[I] + 2, C); TLine(SX[I] - 8, SY[I] - 1, SX[I] - 8, SY[I] + 2, C);
    TLine(SX[I] + 5, SY[I] + 2, SX[I] + 8, SY[I] + 2, C); TLine(SX[I] + 8, SY[I] - 1, SX[I] + 8, SY[I] + 2, C);
    TPix(X, Y, C);
    Exit;
  End;
  { reticule }
  TLine(X - 7, Y + 1, X - 3, Y + 1, C_SHADOW); TLine(X + 3, Y + 1, X + 7, Y + 1, C_SHADOW);
  TLine(X + 1, Y - 7, X + 1, Y - 3, C_SHADOW); TLine(X + 1, Y + 3, X + 1, Y + 7, C_SHADOW);
  TLine(X - 7, Y, X - 3, Y, C_WHITE); TLine(X + 3, Y, X + 7, Y, C_WHITE);
  TLine(X, Y - 7, X, Y - 3, C_WHITE); TLine(X, Y + 3, X, Y + 7, C_WHITE);
  TPix(X, Y, C_WHITE);
End;

Procedure DrawWorld;
Var Y, J, I, P, Q : LongInt;
Begin
  If DirtX2 >= DirtX1 Then
  Begin
    Compose(DirtX1 - 3, DirtY1 - 3, DirtX2 + 3, DirtY2 + 3);
    NoDirt;
    MapDirty := 1;
  End;
  ClampScroll;
  For Y := 0 To VH - 1 Do
  Begin
    P := Y * LvW + ScrX; Q := (VH - 1 - Y) * VW;
    Move(Scene[P], Fb[Q], MinI(VW, LvW - ScrX));
  End;
  SetTarget(0, ScrX, 0);
  For J := 0 To NGear - 1 Do DrawGear(GeX[J], GeY[J], GeR[J], GeD[J]);
  For J := 0 To NTorch - 1 Do DrawTorch(TcX[J], TcY[J]);
  For J := 0 To NDrip - 1 Do DrawDrip(J);
  For J := 0 To NTrap - 1 Do DrawTrap(J);
  For J := 0 To NEnt - 1 Do DrawHatch(EntX[J], EntY[J]);
End;

Procedure DrawActors;
Var I : LongInt;
Begin
  SetTarget(0, ScrX, 0);
  For I := 1 To Released Do
    If (SS[I] = ST_BLOCK) Or (SS[I] >= ST_DROWN) Then DrawSmiling(I);
  For I := 1 To Released Do
    If (SS[I] <> ST_BLOCK) And (SS[I] < ST_DROWN) Then DrawSmiling(I);
  DrawParts;
End;

{ effets visuels a chaque pas (independants de la simulation) }
Procedure FxStep;
Var I, J, X : LongInt;
Begin
  PartStep;
  For I := 1 To Released Do
  Begin
    Case SS[I] Of
      ST_BASH : If (SW[I] Mod 4) = 1 Then Sparks(SX[I] + SD[I] * 9, SY[I] - 4 - VRnd(8), 1, 1);
      ST_MINE : If (SW[I] Mod 6) = 3 Then Sparks(SX[I] + SD[I] * 8, SY[I] - 1, 3, 1);
      ST_DIG : If (SW[I] Mod 6) = 0 Then Sparks(SX[I], SY[I] - 1, 3, 1);
      ST_DROWN : If (SW[I] Mod 4) = 0 Then Sparks(SX[I], SY[I] - 4, 1, 5);
      ST_BURN : If (SW[I] Mod 3) = 0 Then Sparks(SX[I], SY[I] - 8, 1, 6);
      ST_SPLAT : If SW[I] = 1 Then Sparks(SX[I], SY[I] - 2, 10, 7);
      ST_EXIT : If (SW[I] Mod 3) = 0 Then Sparks(SX[I], SY[I] - 8, 2, 3);
    End;
  End;
  { scintillement des portails }
  If (Frm Mod 6) = 0 Then
    For J := 0 To NExit - 1 Do Sparks(ExX[J], ExY[J] - 6, 1, 3);
  { bulles de lave et d'acide }
  For J := 0 To NLiq - 1 Do
    If (LqK[J] <> LQ_WATER) And (VRnd(5) = 0) Then
    Begin
      X := LqX1[J] + VRnd(MaxI(1, LqX2[J] - LqX1[J] + 1));
      AddPt(X, LqY[J], 0, -4 - VRnd(4), PLIQ + LqK[J] * 8 + 4, 4 + VRnd(4), 1);
    End;
End;

{ ==================================================================== }
{ Minicarte                                                             }
{ ==================================================================== }

Procedure MakeMap;
Var X, Y, Wx, Wy, C, M, J : LongInt;
Begin
  For Y := 0 To MMH - 1 Do
    For X := 0 To MMW - 1 Do
    Begin
      Wx := X * LvW Div MMW; Wy := Y * WH Div MMH;
      C := TerCol[Wy * LvW + Wx];
      If C <> 0 Then
      Begin
        M := PalMat[C];
        If M >= 0 Then C := MatCol(M, 6) Else C := MatCol(M_DIRT, 6);
      End
      Else
      Begin
        J := LiqAt(Wx, Wy);
        If J >= 0 Then C := PLIQ + LqK[J] * 8 + 3 Else C := C_MAPBG;
      End;
      Mm[Y * MMW + X] := C;
    End;
  MapDirty := 0;
End;

Procedure DrawMap(Ox, Oy : LongInt);
Var X, Y, I, Mx, My, A, B : LongInt;
Begin
  If MapDirty <> 0 Then MakeMap;
  For Y := 0 To MMH - 1 Do
    For X := 0 To MMW - 1 Do TPix(Ox + X, Oy + Y, Mm[Y * MMW + X]);
  For I := 0 To NExit - 1 Do TRect(Ox + ExX[I] * MMW Div LvW - 1, Oy + (ExY[I] - 8) * MMH Div WH - 1,
                                  Ox + ExX[I] * MMW Div LvW + 1, Oy + (ExY[I] - 8) * MMH Div WH + 1, C_CYAN);
  For I := 0 To NEnt - 1 Do TRect(Ox + EntX[I] * MMW Div LvW - 1, Oy + (EntY[I] - 28) * MMH Div WH,
                                 Ox + EntX[I] * MMW Div LvW + 1, Oy + (EntY[I] - 28) * MMH Div WH + 1,
                                 MatCol(M_WOOD, 7));
  For I := 1 To Released Do
    If Alive(I) Then
    Begin
      Mx := Ox + SX[I] * MMW Div LvW; My := Oy + (SY[I] - 6) * MMH Div WH;
      TPix(Mx, My, C_YEL);
      If I = Hover Then TPix(Mx, My - 1, C_WHITE);
    End;
  { cadre de la vue }
  A := Ox + ScrX * MMW Div LvW; B := Ox + MinI(LvW, ScrX + VW) * MMW Div LvW - 1;
  TLine(A, Oy, B, Oy, C_WHITE); TLine(A, Oy + MMH - 1, B, Oy + MMH - 1, C_WHITE);
  TLine(A, Oy, A, Oy + MMH - 1, C_WHITE); TLine(B, Oy, B, Oy + MMH - 1, C_WHITE);
End;

{ ==================================================================== }
{ Panneau du bas                                                        }
{ ==================================================================== }

Function Pct(N, T : LongInt) : LongInt;
Begin
  If T <= 0 Then Pct := 0 Else Pct := N * 100 Div T;
End;

Function TimeStr(T : LongInt) : String;
Begin
  If T < 0 Then T := 0;
  TimeStr := IStr(T Div 60) + ':' + Two(T Mod 60);
End;

{ compteur : petite etiquette, grande valeur }
Procedure Counter(X : LongInt; Lb, V : String; C : LongInt);
Begin
  TSmall(X, 8, Lb, C_TEXT);
  TText(X + Length(Lb) * 4 + 4, 2, V, C);
End;

{ position et largeur des boutons du panneau }
Function BtnX(B : LongInt) : LongInt;
Begin
  If B < B_SK Then BtnX := BTX + B * 29
  Else If B < B_PAUSE Then BtnX := BTX + 58 + (B - B_SK) * 43
  Else BtnX := BTX + 58 + 8 * 43 + (B - B_PAUSE) * 31;
End;

Function BtnW(B : LongInt) : LongInt;
Begin
  If B < B_SK Then BtnW := 28
  Else If B < B_PAUSE Then BtnW := 42
  Else BtnW := 30;
End;

{ bouton sous le point (X, Y) du panneau, -1 sinon }
Function BtnAt(X, Y : LongInt) : LongInt;
Var B : LongInt;
Begin
  BtnAt := -1;
  If (Y < BTY) Or (Y >= BTY + BTH) Then Exit;
  For B := 0 To NBTN - 1 Do
    If (X >= BtnX(B)) And (X < BtnX(B) + BtnW(B)) Then BtnAt := B;
End;

Procedure DrawButton(B : LongInt);
Var X, Y, N, C, W : LongInt; Pressed, Sel_ : Boolean; S : String;
Begin
  X := BtnX(B); Y := BTY; W := BtnW(B);
  Sel_ := (B >= B_SK) And (B < B_SK + 8) And (B - B_SK = Sel);
  Pressed := Sel_ Or ((B = B_PAUSE) And (Paused <> 0)) Or ((B = B_FAST) And (Turbo <> 0)) Or
             ((B = B_NUKE) And (Nuking <> 0)) Or (BtnDown = B);
  If Sel_ Then TRect(X, Y, X + W - 1, Y + BTH - 1, C_LGRAY) Else TRect(X, Y, X + W - 1, Y + BTH - 1, C_GRAY);
  TBevel(X, Y, X + W - 1, Y + BTH - 1, Not Pressed);
  TBevel(X + 1, Y + 1, X + W - 2, Y + BTH - 2, Not Pressed);
  { afficheur du nombre }
  TRect(X + 4, Y + 4, X + W - 5, Y + 21, C_MAPBG);
  TBevel(X + 3, Y + 3, X + W - 4, Y + 22, False);
  S := '';
  C := C_GREENL;
  Case B Of
    B_RMIN : S := IStr(LvRate);
    B_RPLUS : S := IStr(Rate);
    B_PAUSE, B_FAST, B_NUKE : S := '';
  Else
    Begin
      N := Stock[B - B_SK];
      S := IStr(N);
      If N = 0 Then C := C_DIM;
    End;
  End;
  If S <> '' Then TText(X + W Div 2 - Length(S) * 4, Y + 5, S, C);
  { dessin du bouton : l'outil ou l'effet, puis un petit Smiling }
  Case B Of
    B_RMIN, B_RPLUS :
      Begin
        IconPose(8 + B, Frm * Ord(BtnDown = B) + 6);
        SetTarget(1, 0, 0);
        IconBlit(X + 1, Y + 25);
        TSmall(X + 5, Y + 74, 'DEBIT', C_TEXT);
      End;
    B_PAUSE, B_FAST, B_NUKE :
      Begin
        IconPose(B, Frm + 6);
        SetTarget(1, 0, 0);
        IconBlit(X + 2, Y + 25);
        Case B Of
          B_PAUSE : TSmall(X + 5, Y + 74, 'PAUSE', C_TEXT);
          B_FAST : TSmall(X + 3, Y + 74, 'RAPIDE', C_TEXT);
        Else
          TSmall(X + 7, Y + 74, 'TOUS', C_RED);
        End;
      End;
  Else
    Begin
      IconPose(B - B_SK, Frm * Ord(Sel_) + 6);
      SetTarget(1, 0, 0);
      IconBlit(X + 2, Y + 23);
      TSmall(X + 17, Y + 77, 'F' + IStr(B - B_SK + 1), C_DGRAY);
    End;
  End;
  If Sel_ Then
  Begin
    TRect(X - 1, Y - 1, X + W, Y - 1, C_YEL); TRect(X - 1, Y + BTH, X + W, Y + BTH, C_YEL);
    TRect(X - 1, Y - 1, X - 1, Y + BTH, C_YEL); TRect(X + W, Y - 1, X + W, Y + BTH, C_YEL);
  End;
End;

Procedure DrawPanel;
Var B, X, N : LongInt; S : String;
Begin
  SetTarget(1, 0, 0);
  TRect(0, 0, PW - 1, PH - 1, C_GRAY);
  TBevel(0, 0, PW - 1, PH - 1, True);
  If (Mode = GM_TITLE) Then
  Begin
    TText(8, 2, 'Les huit comp'#130'tences des Smilings', C_TITLE);
    For B := 0 To 7 Do
    Begin
      X := 8 + B * 77;
      TRect(X, 22, X + 72, 107, C_LGRAY);
      TBevel(X, 22, X + 72, 107, True);
      IconPose(B, Frm + B * 3);
      SetTarget(1, 0, 0);
      IconBlit(X + 17, 24);
      S := SkName[B];
      TSmall(X + 36 - Length(S) * 2, 78, S, C_TEXT);
      TSmall(X + 30, 90, 'F' + IStr(B + 1), C_DGRAY);
    End;
    PanelDirty := 0;
    Exit;
  End;
  { compteurs }
  S := IStr(CurLv) + ' : ' + LvName;
  If Length(S) > 34 Then S := Copy(S, 1, 33) + '.';
  TText(6, 2, S, C_TITLE);
  X := 290;
  If AliveCount > 0 Then Counter(X, 'SORTIS', IStr(AliveCount), C_TEXT) Else Counter(X, 'SORTIS', '0', C_TEXT);
  If Pct(Saved, LvTotal) >= Pct(LvNeed, LvTotal) Then N := C_GREEN Else N := C_RED;
  Counter(X + 74, 'SAUVES', IStr(Pct(Saved, LvTotal)) + '%', N);
  Counter(X + 150, 'OBJECTIF', IStr(Pct(LvNeed, LvTotal)) + '%', C_TEXT);
  If TimeLeft < 30 Then N := C_RED Else N := C_TEXT;
  Counter(X + 242, 'TEMPS', TimeStr(TimeLeft), N);
  For B := 0 To NBTN - 1 Do DrawButton(B);
  SetTarget(1, 0, 0);
  TRect(MMX - 2, MMY - 2, MMX + MMW + 1, MMY + MMH + 1, C_GRAY);
  TBevel(MMX - 2, MMY - 2, MMX + MMW + 1, MMY + MMH + 1, False);
  DrawMap(MMX, MMY);
  PanelDirty := 0;
End;

{ ==================================================================== }
{ Ecrans : titre et choix du niveau, presentation, resultat             }
{ ==================================================================== }

Function LevelOpen(N : LongInt) : Boolean;
Begin
  LevelOpen := N <= MaxLv;
End;

{ case du niveau N dans la grille du titre }
Procedure TileRect(N : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var G, C : LongInt;
Begin
  G := (N - 1) Div 5; C := (N - 1) Mod 5;
  X1 := 100 + C * 104; Y1 := 70 + G * 31;
  X2 := X1 + 100; Y2 := Y1 + 28;
End;

Function TileAt(X, Y : LongInt) : LongInt;
Var N, X1, Y1, X2, Y2 : LongInt;
Begin
  TileAt := 0;
  For N := 1 To NLEV Do
  Begin
    TileRect(N, X1, Y1, X2, Y2);
    If (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2) Then TileAt := N;
  End;
End;

Var
  TitleName : Array[1..NLEV] Of String[30];

Procedure DrawTitle;
Var N, X1, Y1, X2, Y2, C, K, X, H : LongInt; S : String;
Begin
  SetTarget(0, 0, 0);
  For K := 0 To VW * VH - 1 Do Fb[K] := Scene[(VH - 1 - K Div VW) * LvW + K Mod VW + ScrX];
  TDim(0, 0, VW - 1, VH - 1);
  SetTarget(0, 0, 0);
  TBig(VW Div 2 - 12 * 3 * 4 - 2, 2, 'LES SMILINGS', 3, M_GOLD);
  TTextC(VW Div 2, 51, 'Sauvez les Smilings : guidez-les jusqu'''#133' la sortie !', C_PAPER);
  For K := 0 To 4 Do
  Begin
    TileRect(K * 5 + 1, X1, Y1, X2, Y2);
    TTextSh(10, Y1 + 6, GrpName[K], C_YEL);
  End;
  For N := 1 To NLEV Do
  Begin
    TileRect(N, X1, Y1, X2, Y2);
    If LevelOpen(N) Then C := C_GRAY Else C := C_DGRAY;
    If N = CurLv Then C := C_LGRAY;
    TRect(X1, Y1, X2, Y2, C);
    TBevel(X1, Y1, X2, Y2, N <> CurLv);
    If N = CurLv Then
    Begin
      TLine(X1 - 1, Y1 - 1, X2 + 1, Y1 - 1, C_YEL); TLine(X1 - 1, Y2 + 1, X2 + 1, Y2 + 1, C_YEL);
      TLine(X1 - 1, Y1 - 1, X1 - 1, Y2 + 1, C_YEL); TLine(X2 + 1, Y1 - 1, X2 + 1, Y2 + 1, C_YEL);
    End;
    S := IStr(N);
    If LevelOpen(N) Then H := C_TITLE Else H := C_GRAY;
    TText(X1 + 4, Y1 + 2, S, H);
    S := TitleName[N];
    If Length(S) > 23 Then S := Copy(S, 1, 22) + '.';
    If LevelOpen(N) Then TSmall(X1 + 4, Y1 + 20, S, C_TEXT) Else TSmall(X1 + 4, Y1 + 20, 'VERROUILLE', C_GRAY);
    If Best[N] >= 0 Then
    Begin
      S := IStr(Best[N]) + '%';
      TText(X2 - 4 - Length(S) * 8, Y1 + 2, S, C_GREEN);
    End;
  End;
  TTextC(VW Div 2, VH - 31, 'Cliquez sur un niveau, ou Entr'#130'e pour jouer le niveau marqu'#130'.', C_PAPER);
  { quelques Smilings qui se promenent }
  For K := 0 To 4 Do
  Begin
    X := (TitleT * 1 + K * 130) Mod (VW + 40) - 20;
    DrawSmil(X, VH - 10, 1, ST_WALK, TitleT + K * 3, 0, 0, 0);
  End;
  DrawCursor;
End;

Procedure DrawBrief;
Var X1, Y1, X2, Y2, K, X, Y, Lw, Sh : LongInt; S, T : String;
Begin
  SetTarget(0, 0, 0);
  { apercu du niveau entier, reduit }
  For Y := 0 To VH - 1 Do
    For X := 0 To VW - 1 Do
    Begin
      Fb[(VH - 1 - Y) * VW + X] := Scene[(Y * WH Div VH) * LvW + X * LvW Div VW];
    End;
  TDim(0, 0, VW - 1, VH - 1);
  SetTarget(0, 0, 0);
  X1 := 92; Y1 := 26; X2 := VW - 93; Y2 := VH - 27;
  TRect(X1, Y1, X2, Y2, C_GRAY);
  TBevel(X1, Y1, X2, Y2, True);
  TBevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, True);
  TRect(X1 + 3, Y1 + 3, X2 - 3, Y1 + 20, C_TITLE);
  S := 'Niveau ' + IStr(CurLv) + ' - ' + GrpName[(CurLv - 1) Div 5];
  TText(X1 + 8, Y1 + 4, S, C_WHITE);
  TTextC((X1 + X2) Div 2, Y1 + 28, LvName, C_YEL);
  Y := Y1 + 52;
  TText(X1 + 12, Y, IStr(LvTotal) + ' Smilings, il faut en sauver ' + IStr(LvNeed) + ' (' + IStr(Pct(LvNeed, LvTotal)) + ' %)',
        C_TEXT);
  TText(X1 + 12, Y + 18, 'D'#130'bit de sortie : ' + IStr(LvRate) + '     Temps : ' + TimeStr(LvTime), C_TEXT);
  { conseil coupe en lignes }
  S := LvHint; Y := Y + 42; Lw := (X2 - X1 - 24) Div 8;
  While (S <> '') And (Y < Y2 - 40) Do
  Begin
    If Length(S) <= Lw Then
    Begin
      T := S; S := '';
    End
    Else
    Begin
      K := Lw;
      While (K > 1) And (S[K] <> ' ') Do Dec(K);
      T := Copy(S, 1, K - 1); Delete(S, 1, K);
    End;
    TText(X1 + 12, Y, T, C_TITLE);
    Y := Y + 17;
  End;
  If Best[CurLv] >= 0 Then TText(X1 + 12, Y2 - 40, 'Meilleur r'#130'sultat : ' + IStr(Best[CurLv]) + ' %', C_GREEN);
  TTextC((X1 + X2) Div 2, Y2 - 20, 'Cliquez ou appuyez sur Entr'#130'e pour commencer', C_DGRAY);
  Sh := 0;
  If Sh = 0 Then DrawCursor;
End;

Procedure DrawResult;
Var X1, Y1, X2, Y2 : LongInt; S : String;
Begin
  SetTarget(0, 0, 0);
  X1 := 108; Y1 := 34; X2 := VW - 109; Y2 := VH - 35;
  TDim(X1 - 8, Y1 - 8, X2 + 8, Y2 + 8);
  TRect(X1, Y1, X2, Y2, C_GRAY);
  TBevel(X1, Y1, X2, Y2, True);
  TBevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, True);
  TRect(X1 + 3, Y1 + 3, X2 - 3, Y1 + 20, C_TITLE);
  TText(X1 + 8, Y1 + 4, 'Fin du niveau ' + IStr(CurLv), C_WHITE);
  If ResOk <> 0 Then
  Begin
    If ResPct >= 100 Then S := 'Parfait : tous sauv'#130's !' Else S := 'Bravo, niveau r'#130'ussi !';
    TBig((X1 + X2) Div 2 - Length(S) * 8, Y1 + 28, S, 2, M_MOSS);
  End
  Else
  Begin
    S := 'Dommage...';
    TBig((X1 + X2) Div 2 - Length(S) * 8, Y1 + 28, S, 2, M_BRICK);
  End;
  TTextC((X1 + X2) Div 2, Y1 + 72, 'Sauv'#130's : ' + IStr(ResPct) + ' %   (objectif ' + IStr(Pct(LvNeed, LvTotal)) + ' %)', C_TEXT);
  TTextC((X1 + X2) Div 2, Y1 + 90, IStr(Saved) + ' Smilings sur ' + IStr(LvTotal), C_TEXT);
  If Best[CurLv] >= 0 Then TTextC((X1 + X2) Div 2, Y1 + 108, 'Record : ' + IStr(Best[CurLv]) + ' %', C_TITLE);
  If (ResOk <> 0) And (CurLv < NLEV) Then S := 'Entr'#130'e : niveau suivant   R : rejouer'
  Else If ResOk <> 0 Then S := 'Les 25 niveaux sont r'#130'ussis : bravo !'
  Else S := 'Entr'#130'e ou R : recommencer';
  TTextC((X1 + X2) Div 2, Y2 - 38, S, C_TEXT);
  TTextC((X1 + X2) Div 2, Y2 - 20, #144'chap : choisir un niveau', C_DGRAY);
End;

{ image complete de la vue selon le mode }
Procedure RenderView;
Begin
  Inc(Frm);
  CyclePal;
  Case Mode Of
    GM_TITLE : DrawTitle;
    GM_BRIEF : DrawBrief;
  Else
    Begin
      FindHover;
      DrawWorld;
      DrawActors;
      If Mode = GM_RESULT Then DrawResult
      Else
      Begin
        If Paused <> 0 Then
        Begin
          SetTarget(0, 0, 0);
          TBig(VW Div 2 - 5 * 8 * 2, 20, 'PAUSE', 2, M_STEEL);
        End;
        SetTarget(0, ScrX, 0);
        DrawCursor;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Presentation Manager : fenetre, menus, clavier, souris, manette       }
{ ==================================================================== }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_ERASEBACKGROUND = $004F; WM_MOUSEMOVE = $0070;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = 8; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F8 = $27; VK_F9 = $28;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 7000;
  { commandes des menus }
  CM_NEW = 101; CM_CHOOSE = 102; CM_RESTART = 103; CM_PAUSE = 104; CM_DEMO = 105; CM_QUIT = 106;
  CM_FAST = 201; CM_RPLUS = 202; CM_RMIN = 203; CM_NUKE = 204; CM_NEXT = 205;
  CM_SOUND = 301; CM_EDGE = 302; CM_PADUSE = 303; CM_PADVIB = 304; CM_PADINFO = 305;
  CM_RULES = 401; CM_SKILLS = 402; CM_KEYS = 403; CM_ABOUT = 404;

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
Function WinShowPointer(HD, Show : LongInt) : LongInt; External 'PMWIN';
Function WinQueryPointerPos(HD, P : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, CW, CH, Hps : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, PtrHid, EdgeOn, NeedPanel, LastPanelMs : LongInt;
  StatS, Msg : String;
  MsgT, RepT, AutoLv, AutoWait, PadCur, KeyScroll, LvStartMs, Reported : LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;

{ ---- outils ---- }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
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
  If V >= 32768 Then V := V - 65536;
  S16 := V;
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

Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

{ port serie COM1 (/TEST) }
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

{ appel d'une fonction d'une DLL par son adresse (quatre parametres) }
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
{ GAMERS.DLL (statistiques du joueur) et GAMEPAD.DLL (manette)          }
{ ==================================================================== }

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, GmId : LongInt;
  GpMod, FnOpen, FnClose, FnPoll, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadConn, PadPrev, RumbleT, PadRep : LongInt;
  GpSt : Array[0..15] Of LongInt;

Procedure GmLoad;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; GmId := -1;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward');
End;

Procedure PadLoad;
Begin
  PadOk := 0; GpMod := 0; FnOpen := 0; FnClose := 0; FnPoll := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then Exit;
  If DllCall(FnOpen, 0, 0, 0, 0) < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) And (FnRumble <> 0) Then Dummy := DllCall(FnRumble, 0, 0, 0, 0);
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Or (FnRumble = 0) Then Exit;
  Dummy := DllCall(FnRumble, 0, L, R, 0);
  RumbleT := T;
End;

{ ==================================================================== }
{ Sons (MDM.DLL) : synthese au demarrage                                }
{ ==================================================================== }

Const
  SndRate = 11025;
  SN_TRAP = 0; SN_POP = 1; SN_SPLAT = 2; SN_SKILL = 3; SN_SAVED = 4; SN_DROWN = 5; SN_OHNO = 6; SN_TINK = 7;
  SN_DENY = 8; SN_TING = 9; SN_BURN = 10; SN_CRUSH = 11; SN_START = 12; SN_WIN = 13; SN_LOSE = 14; SN_NUKE = 15;
  SN_LETGO = 16;
  NSND = 17;

Var
  SndBuf : Array[0..79999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSND - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  MdmFn := ProcOf(H, 'MDMPLAY');
End;

Function MdmPlay(PData, Bytes, Rt, Bits, Ch : LongInt) : LongInt;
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
      mov eax,Rt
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

Procedure SndStart(N : LongInt);
Begin
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
End;

{ ton (onde carree adoucie) glissant de F1 a F2 Hz }
Procedure AddTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndStart(N);
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
    If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ bruit (Hold : echantillons gardes, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndStart(N);
  R := 4321 + N; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure AddSilence(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndStart(N);
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To NSND - 1 Do SndLen[K] := 0;
  SndPrio := 3; AddNoise(SN_TRAP, 90, 40, 6); AddTone(SN_TRAP, 220, 140, 120, 45); AddNoise(SN_TRAP, 60, 90, 3);
  SndPrio := 5; AddNoise(SN_POP, 60, 110, 1); AddNoise(SN_POP, 240, 90, 5); AddTone(SN_POP, 120, 50, 160, 50);
  SndPrio := 4; AddNoise(SN_SPLAT, 70, 100, 4); AddTone(SN_SPLAT, 160, 60, 90, 50);
  SndPrio := 1; AddTone(SN_SKILL, 1400, 1700, 28, 40); AddTone(SN_SKILL, 2100, 2100, 30, 30);
  SndPrio := 2; AddTone(SN_SAVED, 700, 1300, 90, 45); AddTone(SN_SAVED, 1300, 1900, 110, 40);
  SndPrio := 3; AddTone(SN_DROWN, 900, 400, 70, 35); AddTone(SN_DROWN, 700, 300, 70, 35); AddNoise(SN_DROWN, 120, 40, 2);
  SndPrio := 3; AddTone(SN_OHNO, 760, 740, 140, 45); AddTone(SN_OHNO, 520, 480, 220, 45);
  SndPrio := 1; AddTone(SN_TINK, 2600, 2400, 35, 35);
  SndPrio := 1; AddTone(SN_DENY, 190, 170, 110, 45);
  SndPrio := 2; AddTone(SN_TING, 3100, 2900, 120, 40); AddTone(SN_TING, 2900, 2800, 90, 20);
  SndPrio := 3; AddNoise(SN_BURN, 260, 70, 1); AddTone(SN_BURN, 300, 150, 90, 25);
  SndPrio := 4; AddTone(SN_CRUSH, 900, 700, 30, 40); AddNoise(SN_CRUSH, 160, 120, 3); AddTone(SN_CRUSH, 90, 50, 120, 55);
  SndPrio := 5; AddTone(SN_START, 523, 523, 100, 45); AddTone(SN_START, 659, 659, 100, 45);
  AddTone(SN_START, 784, 784, 100, 45); AddTone(SN_START, 1047, 1047, 220, 50);
  SndPrio := 6; AddTone(SN_WIN, 784, 784, 110, 50); AddTone(SN_WIN, 988, 988, 110, 50); AddTone(SN_WIN, 1175, 1175, 110, 50);
  AddSilence(SN_WIN, 40); AddTone(SN_WIN, 1568, 1568, 320, 55);
  SndPrio := 6; AddTone(SN_LOSE, 523, 494, 200, 45); AddTone(SN_LOSE, 440, 415, 200, 45); AddTone(SN_LOSE, 349, 300, 420, 50);
  SndPrio := 6; AddTone(SN_NUKE, 500, 1200, 300, 45); AddTone(SN_NUKE, 1200, 500, 300, 45);
  SndPrio := 2; AddTone(SN_LETGO, 900, 500, 140, 30);
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (AutoAll <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ les evenements de la simulation deviennent des sons }
Procedure EventSounds;
Begin
  If EvPop > 0 Then
  Begin
    PlaySnd(SN_POP);
    PadRumble(30000, 50000, 8);
  End
  Else If EvCrush > 0 Then PlaySnd(SN_CRUSH)
  Else If EvSplat > 0 Then PlaySnd(SN_SPLAT)
  Else If EvBurn > 0 Then PlaySnd(SN_BURN)
  Else If EvDrown > 0 Then PlaySnd(SN_DROWN)
  Else If EvOhNo > 0 Then PlaySnd(SN_OHNO)
  Else If EvTrap > 0 Then PlaySnd(SN_TRAP)
  Else If EvTing > 0 Then PlaySnd(SN_TING)
  Else If EvSaved > 0 Then PlaySnd(SN_SAVED)
  Else If EvLetGo > 0 Then PlaySnd(SN_LETGO)
  Else If EvSkill > 0 Then PlaySnd(SN_SKILL)
  Else If EvTink > 0 Then PlaySnd(SN_TINK)
  Else If EvDeny > 0 Then PlaySnd(SN_DENY);
  EvTrap := 0; EvPop := 0; EvSplat := 0; EvSkill := 0; EvSaved := 0; EvDrown := 0; EvOhNo := 0; EvTink := 0;
  EvDeny := 0; EvTing := 0; EvBurn := 0; EvCrush := 0; EvLetGo := 0;
End;

{ ==================================================================== }
{ Progression : SMILINGS.INI, a cote de SMILINGS.EXE (sinon C:\)        }
{ ==================================================================== }

{ Le fichier est lu et ecrit par DosOpen / DosRead / DosWrite : sur le
  CD-ROM (lecture seule) l'ecriture echoue sans bruit et la lecture d'un
  fichier absent rend une erreur franche. }

Var
  IniPath : String;
  IniBuf : Array[0..2047] Of Byte;
  IniLen : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'SMILINGS.INI';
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
Var H, Act, K : LongInt;
Begin
  If (TestMode <> 0) Or (AutoAll <> 0) Then Exit;
  IniLen := 0;
  IniPut('[Smilings]');
  IniPut('Niveau=' + IStr(CurLv));
  IniPut('Ouvert=' + IStr(MaxLv));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Bords=' + IStr(EdgeOn));
  IniPut('Manette=' + IStr(PadUse));
  For K := 1 To NLEV Do
    If Best[K] >= 0 Then IniPut('N' + IStr(K) + '=' + IStr(Best[K]));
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
  If Key = 'NIVEAU' Then CurLv := Clamp(V, 1, NLEV)
  Else If Key = 'OUVERT' Then MaxLv := Clamp(V, 1, NLEV)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'BORDS' Then EdgeOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If (Key[1] = 'N') And (Length(Key) <= 3) Then
  Begin
    Val(Copy(Key, 2, 2), K, E);
    If (E = 0) And (K >= 1) And (K <= NLEV) Then Best[K] := Clamp(V, 0, 100);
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
  If CurLv > MaxLv Then MaxLv := CurLv;
End;

{ ==================================================================== }
{ Deroulement d'une partie                                              }
{ ==================================================================== }

Procedure SetMsg(S : String);
Begin
  Msg := S; MsgT := 90;
End;

Procedure GmFinish(Res : LongInt);
Begin
  If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then
  Begin
    Dummy := DllCall(FnGmEnd, GmId, Saved * 100 + CurLv, Res, (NowMs - LvStartMs) Div 1000 Mod 86400);
    If (Res = 1) And (Saved = LvTotal) And (FnGmAward <> 0) Then
      Dummy := DllCall(FnGmAward, GmId, 1, Z('Tous les Smilings sauv'#130's au niveau ' + IStr(CurLv)), Saved);
  End;
  Reported := 1;
End;

{ construire le niveau N (decor complet) et le presenter }
Procedure LoadLevel(N : LongInt);
Begin
  CurLv := Clamp(N, 1, NLEV);
  Fast := 0;
  BuildLevel(CurLv);
  InitPalette(LvTheme);
  NPt := 0; MapDirty := 1; Paused := 0; Turbo := 0; NukeArm := 0; Hover := 0;
  ScrX := EntX[0] - VW Div 2;
  ClampScroll;
  PanelDirty := 1;
End;

Procedure ShowBrief(N : LongInt);
Begin
  LoadLevel(N);
  Mode := GM_BRIEF;
End;

Procedure StartPlay;
Begin
  Mode := GM_PLAY;
  LvStartMs := NowMs; Reported := 1;
  If (TestMode = 0) And (AutoAll = 0) And (FnGmStart <> 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End;
  PlaySnd(SN_START);
  SetMsg('Niveau ' + IStr(CurLv) + ' : ' + LvName);
  PanelDirty := 1;
End;

Procedure Restart;
Begin
  If (Mode = GM_PLAY) And (Reported = 0) Then GmFinish(0);
  LoadLevel(CurLv);
  StartPlay;
End;

Procedure GoTitle;
Begin
  If (Mode = GM_PLAY) And (Reported = 0) Then GmFinish(2);
  If CurLv > MaxLv Then CurLv := MaxLv;
  If LvNum = 0 Then LoadLevel(CurLv);
  Mode := GM_TITLE; Paused := 0; Turbo := 0;
  PanelDirty := 1;
End;

Procedure EndLevel;
Begin
  ResPct := Pct(Saved, LvTotal);
  If Saved >= LvNeed Then ResOk := 1 Else ResOk := 0;
  If AutoAll = 0 Then
  Begin
    If ResPct > Best[CurLv] Then
    Begin
      If (ResOk <> 0) Or (Best[CurLv] < 0) Then Best[CurLv] := ResPct;
    End;
    If (ResOk <> 0) And (CurLv < NLEV) And (MaxLv <= CurLv) Then MaxLv := CurLv + 1;
    GmFinish(ResOk);
    SaveIni;
    If ResOk <> 0 Then PlaySnd(SN_WIN) Else PlaySnd(SN_LOSE);
  End;
  Mode := GM_RESULT; ResT := 0;
  Paused := 0; Turbo := 0;
  PanelDirty := 1;
End;

Procedure NextLevel;
Begin
  If (ResOk <> 0) And (CurLv < NLEV) Then ShowBrief(CurLv + 1) Else ShowBrief(CurLv);
End;

Procedure DoNuke;
Begin
  If (Mode <> GM_PLAY) Or (Nuking <> 0) Then Exit;
  Nuke;
  PlaySnd(SN_NUKE);
  SetMsg(#144'vacuation g'#130'n'#130'rale !');
  PanelDirty := 1;
End;

{ deux appuis rapproches pour l'evacuation }
Procedure NukeKey;
Begin
  If NukeArm > 0 Then DoNuke
  Else
  Begin
    NukeArm := 30;
    SetMsg('Encore une fois pour l'''#130'vacuation g'#130'n'#130'rale (tous les Smilings explosent).');
  End;
End;

Procedure ChangeRate(D : LongInt);
Begin
  If Mode <> GM_PLAY Then Exit;
  SetRate(Rate + D);
  PanelDirty := 1;
End;

Procedure SelSkill(K : LongInt);
Begin
  If (K < 0) Or (K > 7) Then Exit;
  Sel := K;
  PanelDirty := 1;
  SetMsg(SkName[K] + ' : ' + IStr(Stock[K]) + ' disponible(s)');
End;

{ clic dans la vue : donner la competence choisie au Smiling vise }
Procedure ViewClick;
Begin
  If Mode = GM_TITLE Then Exit;
  FindHover;
  If Hover = 0 Then Exit;
  If (Stock[Sel] > 0) And CanQueue(Hover, Sel) Then
  Begin
    Queue(Hover, Sel);
    PanelDirty := 1;
    PadRumble(8000, 8000, 2);
    If Sel = SK_BASH Then
      SetMsg('Tunnelier en attente : il creusera au prochain mur.')
    Else If SS[Hover] = ST_BUILD Then
      SetMsg('Constructeur en attente : l''escalier continuera apr'#138's la 12e marche.')
    Else
      SetMsg(SkName[Sel] + ' en attente : il commencera en reprenant pied.');
  End
  Else If (Stock[Sel] > 0) And CanAssign(Hover, Sel) Then
  Begin
    If Assign(Hover, Sel) Then
    Begin
      PanelDirty := 1;
      PadRumble(8000, 8000, 2);
    End;
  End
  Else Inc(EvDeny);
End;

{ ==================================================================== }
{ Demonstration (/AUTO et menu) : les solutions enregistrees            }
{ ==================================================================== }

Procedure DemoLevel(N : LongInt);
Begin
  AutoLv := N;
  LoadLevel(N);
  Mode := GM_PLAY;
  AutoWait := 0;
  DemoX := ScrX + VW Div 2; DemoY := 120;
End;

Procedure StopDemo;
Begin
  If AutoAll = 0 Then Exit;
  AutoAll := 0;
  MouIn := 0;
  GoTitle;
  SetMsg('D'#130'monstration arr'#136't'#130'e.');
End;

Procedure StartDemo;
Begin
  AutoAll := 1;
  DemoLevel(CurLv);
End;

{ un pas de la demonstration : la solution choisit, le curseur suit }
Procedure DemoStep;
Var I, Tx, Ty, K, N, Sx2 : LongInt;
Begin
  If SolNext > 0 Then Sel := SolNextK;
  If Sel > 7 Then Sel := 0;
  SolTick;
  I := SolNext;
  If I = 0 Then I := SolLast;
  If (I > 0) And (I <= Released) And (SS[I] >= ST_OHNO) Then I := 0;
  If ((I = 0) Or (I > Released)) And (Released > 0) Then
  Begin
    { aucun ordre a suivre : la camera suit le gros de la troupe }
    N := 0; Sx2 := 0;
    For K := 1 To Released Do
      If (SS[K] > ST_NONE) And (SS[K] < ST_OHNO) Then
      Begin
        Inc(N); Sx2 := Sx2 + SX[K];
      End;
    If N > 0 Then
    Begin
      ScrX := ScrX + (Sx2 Div N - VW Div 2 - ScrX) Div 16;
      ClampScroll;
    End;
  End;
  If (I > 0) And (I <= Released) Then
  Begin
    Tx := SX[I]; Ty := SY[I] - 7;
    ScrX := ScrX + (Tx - VW Div 2 - ScrX) Div 12;
    ClampScroll;
  End
  Else
  Begin
    Tx := ScrX + VW Div 2; Ty := 120;
  End;
  DemoX := DemoX + (Tx - DemoX) Div 4; DemoY := DemoY + (Ty - DemoY) Div 4;
  MouIn := 1; MouX := Clamp(DemoX - ScrX, 0, VW - 1); MouY := Clamp(DemoY, 0, VH - 1);
  If SolClickT > 0 Then Dec(SolClickT);
End;

{ ==================================================================== }
{ Affichage dans la fenetre                                             }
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

Procedure BlitBuf(H, X, Y, W, Hh, A, Bm : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := X; P[1] := CH - Y - Hh; P[2] := X + W; P[3] := CH - Y;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := Hh;
  Dummy := GpiDrawBits(H, A, Bm, 4, LongInt(@P), $CC, 0);
End;

Function StateName(I : LongInt) : String;
Var S : String;
Begin
  Case SS[I] Of
    ST_WALK : S := 'Marcheur';
    ST_FALL : S := 'En chute';
    ST_FLOAT : S := 'Parachutiste';
    ST_CLIMB, ST_HOIST : S := 'Grimpeur';
    ST_BLOCK : S := 'Bloqueur';
    ST_BUILD : S := 'Constructeur (marche ' + IStr(SN[I] + 1) + '/12)';
    ST_SHRUG : S := 'Constructeur sans briques';
    ST_BASH : S := 'Tunnelier';
    ST_MINE : S := 'Mineur';
    ST_DIG : S := 'Creuseur';
    ST_LADDER : S := 'Sur l'''#130'chelle';
  Else
    S := 'Smiling';
  End;
  If (SClimb[I] <> 0) And (SFloat[I] <> 0) Then S := S + ', athl'#138'te'
  Else If SClimb[I] <> 0 Then S := S + ', grimpeur'
  Else If SFloat[I] <> 0 Then S := S + ', parachute';
  If SBomb[I] > 0 Then S := S + ', bombe dans ' + IStr(SBomb[I] Div 25 + 1) + ' s';
  If SP[I] > 0 Then S := S + ', en attente : ' + SkName[SP[I] - 1];
  StateName := S;
End;

Function StatusText : String;
Var S : String;
Begin
  If AutoAll <> 0 Then
  Begin
    StatusText := 'D'#130'monstration : niveau ' + IStr(CurLv) + ', ' + LvName + ' (une touche pour jouer)';
    Exit;
  End;
  If MsgT > 0 Then
  Begin
    StatusText := Msg;
    Exit;
  End;
  Case Mode Of
    GM_TITLE :
      Begin
        S := 'Niveau ' + IStr(CurLv) + ' : ' + TitleName[CurLv];
        If Best[CurLv] >= 0 Then S := S + ' (record ' + IStr(Best[CurLv]) + ' %)';
      End;
    GM_BRIEF : S := 'Niveau ' + IStr(CurLv) + ' : ' + LvName + ' - Entr'#130'e pour commencer';
    GM_RESULT : S := 'Niveau ' + IStr(CurLv) + ' termin'#130' : ' + IStr(ResPct) + ' % sauv'#130's';
  Else
    Begin
      If Paused <> 0 Then S := 'Pause (P pour reprendre) - ' Else If Turbo <> 0 Then S := 'Acc'#130'l'#130'r'#130' - ' Else S := '';
      If Hover > 0 Then
      Begin
        S := S + StateName(Hover);
        If HoverN > 1 Then S := S + ' (' + IStr(HoverN) + ' sous le curseur)';
      End
      Else If (HovBtn >= B_SK) And (HovBtn < B_SK + NSK) Then
        S := S + 'F' + IStr(HovBtn - B_SK + 1) + ' ' + SkName[HovBtn - B_SK] + ' : ' + SkDesc[HovBtn - B_SK] +
             ' (' + IStr(Stock[HovBtn - B_SK]) + ')'
      Else If HovBtn = B_RMIN Then S := S + 'D'#130'bit - : moins de sorties (minimum du niveau : ' + IStr(LvRate) + ')'
      Else If HovBtn = B_RPLUS Then S := S + 'D'#130'bit + : sorties plus rapproch'#130'es (d'#130'bit ' + IStr(Rate) + ')'
      Else If HovBtn = B_PAUSE Then S := S + 'Pause (P) : arr'#136'te ou reprend la partie'
      Else If HovBtn = B_FAST Then S := S + 'Rapide (F) : le temps passe 4 fois plus vite'
      Else If HovBtn = B_NUKE Then S := S + 'Tous (Ctrl+N) : '#130'vacuation g'#130'n'#130'rale, tous explosent (2 clics)'
      Else S := S + SkName[Sel] + ' (' + IStr(Stock[Sel]) + ') - niveau ' + IStr(CurLv) + ' : ' + LvName;
    End;
  End;
  StatusText := S;
End;

Procedure DrawStatus;
Var S : String;
Begin
  S := StatusText;
  FBar(0, CH - 24, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(4, CH - 23, CW - 5, CH - 3, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(10, CH - 21, Copy(S, 1, (CW - 20) Div 8), CLR_BLACK, CLR_PALEGRAY);
  StatS := S;
End;

Procedure BlitView(H : LongInt);
Begin
  BlitBuf(H, VX, VY, VW, VH, LongInt(@Fb), LongInt(@BmiV));
End;

Procedure BlitPanel(H : LongInt);
Begin
  BlitBuf(H, PX, PY, PW, PH, LongInt(@Pb), LongInt(@BmiP));
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(VX - 2, VY - 2, VX + VW + 1, VY + VH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(VX - 1, VY - 1, VX + VW, VY + VH, CLR_BLACK, CLR_PALEGRAY);
  RenderView;
  DrawPanel;
  BlitView(Hps);
  BlitPanel(Hps);
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ pointeur de PM cache au-dessus de la vue (le reticule le remplace) }
Procedure ShowPtr(On : Boolean);
Begin
  If On And (PtrHid <> 0) Then
  Begin
    Dummy := WinShowPointer(HWND_DESKTOP, 1);
    PtrHid := 0;
  End
  Else If Not On And (PtrHid = 0) Then
  Begin
    Dummy := WinShowPointer(HWND_DESKTOP, 0);
    PtrHid := 1;
  End;
End;

Procedure TrackPointer(Active : Boolean);
Var P : Array[0..1] Of LongInt; X, Y : LongInt; Inside : Boolean;
Begin
  P[0] := 0; P[1] := 0;
  Dummy := WinQueryPointerPos(HWND_DESKTOP, LongInt(@P));
  Dummy := WinMapWindowPoints(HWND_DESKTOP, Client, LongInt(@P), 1);
  X := P[0] - VX; Y := CH - 1 - P[1] - VY;
  Inside := Active And (X >= 0) And (X < VW) And (Y >= 0) And (Y < VH);
  { bouton du panneau survole (nomme dans la barre d'etat) }
  HovBtn := -1;
  If Active And (Mode <> GM_TITLE) And (P[0] >= PX) And (P[0] < PX + PW) Then
    If (CH - 1 - P[1] >= PY) And (CH - 1 - P[1] < PY + PH) Then HovBtn := BtnAt(P[0] - PX, CH - 1 - P[1] - PY);
  If AutoAll <> 0 Then
  Begin
    ShowPtr(True);
    Exit;
  End;
  If Inside Then
  Begin
    If (PadCur = 0) Or (X <> MouX) Or (Y <> MouY) Then
    Begin
      If (MouIn = 0) Or (X <> MouX) Or (Y <> MouY) Then PadCur := 0;
      MouX := X; MouY := Y; MouIn := 1;
    End;
    ShowPtr(False);
  End
  Else
  Begin
    If PadCur = 0 Then MouIn := 0;
    ShowPtr(True);
  End;
End;

Procedure PadPoll; Forward;

Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt; Act : Boolean;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  Act := (MenuUp = 0) And ((Cap = 0) Or (Cap = Client)) And (WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  TrackPointer(Act);
  If Not Act Then
  Begin
    WasActive := 0;
    LastMs := NowMs;
    PadQuiet;
    BtnDown := -1;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := NowMs;
    Redraw;
    Exit;
  End;
  PadPoll;
  Now := NowMs;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := STEPMS;
  AccMs := AccMs + K;
  Steps := AccMs Div STEPMS;
  AccMs := AccMs Mod STEPMS;
  If Steps > 4 Then Steps := 4;
  If MsgT > 0 Then Dec(MsgT);
  If NukeArm > 0 Then Dec(NukeArm);
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then PadQuiet;
  End;
  Inc(TitleT);
  { boutons du debit tenus : repetition }
  If (BtnDown = B_RMIN) Or (BtnDown = B_RPLUS) Then
  Begin
    Inc(RepT);
    If (RepT > 10) And (RepT Mod 2 = 0) Then
    Begin
      If BtnDown = B_RMIN Then ChangeRate(-1) Else ChangeRate(1);
    End;
  End;
  If Mode = GM_PLAY Then
  Begin
    { defilement par les bords }
    If (EdgeOn <> 0) And (MouIn <> 0) And (AutoAll = 0) Then
    Begin
      If MouX < 8 Then ScrX := ScrX - 8;
      If MouX > VW - 9 Then ScrX := ScrX + 8;
      ClampScroll;
    End;
    If KeyScroll <> 0 Then
    Begin
      ScrX := ScrX + KeyScroll;
      ClampScroll;
      KeyScroll := 0;
    End;
    If (Paused <> 0) Then Steps := 0;
    If Turbo <> 0 Then Steps := Steps * 4;
    For N := 1 To Steps Do
    Begin
      If AutoAll <> 0 Then DemoStep;
      SimStep;
      FxStep;
      If Finished <> 0 Then Break;
    End;
    If Steps > 0 Then PanelDirty := 1;
    EventSounds;
    If Finished <> 0 Then
    Begin
      If AutoAll <> 0 Then
      Begin
        Inc(AutoWait);
        If AutoWait > 40 Then
        Begin
          If AutoLv >= NLEV Then DemoLevel(1) Else DemoLevel(AutoLv + 1);
        End;
      End
      Else EndLevel;
    End;
  End;
  RenderView;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitView(Hps);
  If (PanelDirty <> 0) And (Now - LastPanelMs >= 100) Or (Mode = GM_TITLE) And ((TitleT And 3) = 0) Then
  Begin
    DrawPanel;
    BlitPanel(Hps);
    LastPanelMs := Now;
  End;
  If (TitleT And 3) = 0 Then
    If StatusText <> StatS Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Menus                                                                 }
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
Begin
  If Frame = 0 Then Exit;
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_EDGE, EdgeOn <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_FAST, Turbo <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
End;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MWd(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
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
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var Dis : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1001, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie (niveau 1)');
  MItem(MIS_TEXT, 0, CM_CHOOSE, '~Choisir un niveau...' + #9 + 'F9');
  MItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer le niveau' + #9 + 'R');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Niveau');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_FAST, '~Acc'#130'l'#130'r'#130 + #9 + 'F');
  MItem(MIS_TEXT, 0, CM_RPLUS, 'D'#130'bit ~plus rapide' + #9 + '+');
  MItem(MIS_TEXT, 0, CM_RMIN, 'D'#130'bit plus ~lent' + #9 + '-');
  MSep;
  MItem(MIS_TEXT, 0, CM_NUKE, #144'~vacuation g'#130'n'#130'rale' + #9 + 'Ctrl+N');
  MSep;
  MItem(MIS_TEXT, 0, CM_NEXT, 'Niveau ~suivant' + #9 + 'Entr'#130'e');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1003, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_TEXT, 0, CM_EDGE, '~D'#130'filement par les bords de la vue');
  MSep;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations de la manette');
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1004, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + #9 + 'H');
  MItem(MIS_TEXT, 0, CM_SKILLS, '~Comp'#130'tences');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches et manette');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos des Smilings');
  MenuClose;
  MenuClose;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  ShowPtr(True);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Les Smilings sortent de la trappe et marchent droit devant eux : demi-tour devant un mur, ');
  LAdd('chute dans le vide. Conduisez-en assez jusqu'''#133' la sortie avant la fin du temps.'#13#10#13#10);
  LAdd('Choisissez une comp'#130'tence dans le panneau, puis cliquez sur un Smiling ; chaque niveau ');
  LAdd('en donne un nombre limit'#130'.'#13#10#13#10);
  LAdd('Inutile de viser le moment exact : un Tunnelier donn'#130' loin d''un mur attend le prochain ');
  LAdd('mur, et un travail donn'#130' '#133' un Smiling qui tombe ou grimpe commence quand il reprend ');
  LAdd('pied (chiffre jaune au-dessus de sa t'#136'te). Une comp'#130'tence non employ'#130'e est rendue');
  LAdd(' '#133' la sortie.'#13#10#13#10);
  LAdd('Une chute de plus de 80 points tue, sauf en parachute. Un seul travail '#133' la fois, mais ');
  LAdd('grimpeur et parachutiste s''ajoutent. Le constructeur pose 12 marches ; le bloqueur ne repart ');
  LAdd('que si le sol dispara'#140't ; la bombe compte 5 secondes. L''acier r'#130'siste '#133' tout, les ');
  LAdd('fl'#138'ches ne se creusent que dans leur sens. Eau, acide, lave, pics, flammes et ');
  LAdd(#130'crabouilleur sont mortels.'#13#10#13#10);
  LAdd('L'''#130'vacuation g'#130'n'#130'rale (Ctrl+N) fait exploser tout le monde. Un niveau r'#130'ussi ');
  LAdd('ouvre le suivant (SMILINGS.INI).');
  Dummy := LMsgBox('R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowSkills;
Begin
  LClr;
  LAdd('Chaque bouton montre l''outil de la comp'#130'tence ; le chiffre est le nombre restant.'#13#10#13#10);
  LAdd('1 Grimpeur (mur, fl'#138'che vers le haut) : escalade les murs.'#13#10);
  LAdd('2 Parachutiste (parachute) : survit aux longues chutes.'#13#10);
  LAdd('3 Bombe (bombe allum'#130'e) : explose en 5 s, fait un crat'#138're.'#13#10);
  LAdd('4 Bloqueur (STOP) : bras '#130'cart'#130's, fait faire demi-tour.'#13#10);
  LAdd('5 Constructeur (escalier de briques) : pose 12 marches.'#13#10);
  LAdd('6 Tunnelier (tunnel, fl'#138'che) : creuse '#133' l''horizontale.'#13#10);
  LAdd('7 Mineur (pioche, fl'#138'che oblique) : creuse en diagonale.'#13#10);
  LAdd('8 Creuseur (pelle et trou) : creuse droit vers le bas.'#13#10);
  LAdd('Grimpeur et parachutiste sont acquis pour toujours ; l''acier r'#130'siste '#133' la bombe et ');
  LAdd('aux trois creuseurs.'#13#10#13#10);
  LAdd('Panneau : D'#144'BIT - et + (cadence des sorties), Pause, Rapide (vitesse x 4), Tous ');
  LAdd('('#130'vacuation g'#130'n'#130'rale, deux clics). Un clic sur la minicarte d'#130'place la vue. ');
  LAdd('Le bouton survol'#130' est nomm'#130' dans la barre d'''#130'tat.');
  Dummy := LMsgBox('Comp'#130'tences', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquez sur un Smiling pour lui donner la comp'#130'tence choisie (le r'#130'ticule ');
  LAdd('devient un cadre). Les bords de la vue la font d'#130'filer.'#13#10#13#10);
  LAdd('F1 '#133' F8 ou 1 '#133' 8 : comp'#130'tence      P ou Pause : pause'#13#10);
  LAdd('F : acc'#130'l'#130'r'#130'      + et - : d'#130'bit      Fl'#138'ches : d'#130'filer'#13#10);
  LAdd('Ctrl+N, ou N deux fois : '#130'vacuation g'#130'n'#130'rale   H : r'#138'gles'#13#10);
  LAdd('R : recommencer      F9 ou '#144'chap : choisir un niveau'#13#10#13#10);
  LAdd('Manette : le stick d'#130'place le r'#130'ticule, A donne la comp'#130'tence, LB et RB en changent, ');
  LAdd('la croix fait d'#130'filer (gauche, droite) et r'#138'gle le d'#130'bit (haut, bas) ; B ou Menu : pause, ');
  LAdd('X : acc'#130'l'#130'r'#130', Y deux fois : '#130'vacuation, Vue : recommencer.'#13#10#13#10);
  LAdd('Param'#138'tres : /LEVEL:n, /SEED:n, /NOSOUND, /AUTO (d'#130'monstration), ');
  LAdd('/TEST (essais, r'#130'sultats sur COM1).');
  Dummy := LMsgBox('Touches et manette', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Les Smilings pour OS2-Zero'#13#10#13#10);
  LAdd('Jeu de sauvetage : 25 niveaux en cinq groupes (Facile, Astucieux, Difficile, Expert, ');
  LAdd('Infernal), dont les 10 niveaux du jeu d''origine redessin'#130's. Chaque niveau a une solution ');
  LAdd('enregistr'#130'e que la d'#130'monstration rejoue.'#13#10#13#10);
  LAdd('D''apr'#138's SMILINGS.PAS du d'#130'p'#147't 7iles de Sylvain Maltais (Turbo Pascal), adapt'#130' '#133' ');
  LAdd('Presentation Manager.'#13#10'https://www.gladir.com/os2-0');
  Dummy := LMsgBox('A propos des Smilings', MB_OK Or MB_INFORMATION);
End;

Procedure PadInfo;
Begin
  LClr;
  If PadOk = 0 Then LAdd('Aucune manette : GAMEPAD.DLL est absente ou ne trouve pas de manette.')
  Else If PadConn <> 0 Then LAdd('Manette branch'#130'e et pr'#136'te.')
  Else LAdd('GAMEPAD.DLL est charg'#130'e, mais la manette 1 n''est pas branch'#130'e.');
  Dummy := LMsgBox('Manette', MB_OK Or MB_INFORMATION);
End;

Procedure Command(C : LongInt);
Begin
  If (AutoAll <> 0) And (C <> CM_DEMO) And (C <> CM_QUIT) And (C < CM_SOUND) Then StopDemo;
  Case C Of
    CM_NEW :
      Begin
        If (Mode = GM_PLAY) And (Reported = 0) Then GmFinish(2);
        ShowBrief(1);
      End;
    CM_CHOOSE : GoTitle;
    CM_RESTART : If (Mode = GM_PLAY) Or (Mode = GM_RESULT) Then Restart Else If Mode = GM_BRIEF Then StartPlay;
    CM_PAUSE : If Mode = GM_PLAY Then Paused := 1 - Paused;
    CM_DEMO : If AutoAll <> 0 Then StopDemo Else StartDemo;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_FAST : If Mode = GM_PLAY Then Turbo := 1 - Turbo;
    CM_RPLUS : ChangeRate(5);
    CM_RMIN : ChangeRate(-5);
    CM_NUKE : DoNuke;
    CM_NEXT :
      Case Mode Of
        GM_TITLE : ShowBrief(CurLv);
        GM_BRIEF : StartPlay;
        GM_RESULT : NextLevel;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SaveIni;
      End;
    CM_EDGE :
      Begin
        EdgeOn := 1 - EdgeOn;
        SaveIni;
      End;
    CM_PADUSE : If PadOk <> 0 Then PadUse := 1 - PadUse;
    CM_PADVIB : PadVib := 1 - PadVib;
    CM_PADINFO : PadInfo;
    CM_RULES : ShowRules;
    CM_SKILLS : ShowSkills;
    CM_KEYS : ShowKeys;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
  PanelDirty := 1;
  Redraw;
End;

{ ==================================================================== }
{ Clavier, souris, manette                                              }
{ ==================================================================== }

Procedure TitleMove(D : LongInt);
Begin
  CurLv := Clamp(CurLv + D, 1, MaxLv);
  PanelDirty := 1;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2); Sc := (Mp1 Shr 24) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 14) Or (UpCase(Chr(Ch)) = 'N') Or (Sc = $31) Then DoNuke Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Vk >= VK_F1) And (Vk <= VK_F8) Then
    Begin
      SelSkill(Vk - VK_F1);
      Exit;
    End;
    Case Vk Of
      VK_F9 : Begin Command(CM_CHOOSE); Exit; End;
      VK_PAUSE : Begin Command(CM_PAUSE); Exit; End;
      VK_ESC :
        Begin
          If Mode = GM_TITLE Then KeyChar := False Else Command(CM_CHOOSE);
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          Command(CM_NEXT);
          Exit;
        End;
      VK_LEFT :
        Begin
          If Mode = GM_TITLE Then TitleMove(-1) Else KeyScroll := -24;
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Mode = GM_TITLE Then TitleMove(1) Else KeyScroll := 24;
          Exit;
        End;
      VK_UP : If Mode = GM_TITLE Then Begin TitleMove(-5); Exit; End;
      VK_DOWN : If Mode = GM_TITLE Then Begin TitleMove(5); Exit; End;
      VK_HOME : Begin ScrX := 0; Exit; End;
      VK_END : Begin ScrX := LvW; ClampScroll; Exit; End;
      VK_SPACE :
        Begin
          If Mode <> GM_PLAY Then Command(CM_NEXT) Else Command(CM_PAUSE);
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      '1'..'8' : SelSkill(Ch - Ord('1'));
      'P' : Command(CM_PAUSE);
      'F' : Command(CM_FAST);
      '+', '=' : ChangeRate(1);
      '-', '_' : ChangeRate(-1);
      'N' : If Mode = GM_PLAY Then NukeKey;
      'R' : Command(CM_RESTART);
      'H', '?' : Command(CM_RULES);
      ' ' : If Mode <> GM_PLAY Then Command(CM_NEXT) Else Command(CM_PAUSE);
      #13 : Command(CM_NEXT);
      #27 : If Mode <> GM_TITLE Then Command(CM_CHOOSE);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Procedure PanelClick(X, Y : LongInt);
Var B : LongInt;
Begin
  If (X >= MMX) And (X < MMX + MMW) And (Y >= MMY) And (Y < MMY + MMH) Then
  Begin
    ScrX := (X - MMX) * LvW Div MMW - VW Div 2;
    ClampScroll;
    Exit;
  End;
  B := BtnAt(X, Y);
  If B < 0 Then Exit;
  If Mode = GM_TITLE Then Exit;
  Case B Of
    B_RMIN : Begin ChangeRate(-1); BtnDown := B; RepT := 0; End;
    B_RPLUS : Begin ChangeRate(1); BtnDown := B; RepT := 0; End;
    B_PAUSE : Command(CM_PAUSE);
    B_FAST : Command(CM_FAST);
    B_NUKE : If Mode = GM_PLAY Then NukeKey;
  Else
    SelSkill(B - B_SK);
  End;
  PanelDirty := 1;
End;

Procedure MouseDown(Mp1 : LongInt);
Var X, Y, N : LongInt;
Begin
  X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If (X >= VX) And (X < VX + VW) And (Y >= VY) And (Y < VY + VH) Then
  Begin
    MouX := X - VX; MouY := Y - VY; MouIn := 1; PadCur := 0;
    Case Mode Of
      GM_TITLE :
        Begin
          N := TileAt(MouX, MouY);
          If (N > 0) And LevelOpen(N) Then ShowBrief(N);
        End;
      GM_BRIEF : StartPlay;
      GM_RESULT : NextLevel;
    Else
      ViewClick;
    End;
  End
  Else If (X >= PX) And (X < PX + PW) And (Y >= PY) And (Y < PY + PH) Then PanelClick(X - PX, Y - PY);
  PanelDirty := 1;
End;

{ ---- manette ---- }

Procedure PadPoll;
Var R, B, Nw, X, Y, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, 0, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then SetMsg('Manette branch'#130'e.')
    Else
    Begin
      SetMsg('Manette d'#130'branch'#130'e : pause.');
      If Mode = GM_PLAY Then Paused := 1;
    End;
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  If AutoAll <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_B Or GB_MENU)) <> 0 Then StopDemo;
    Exit;
  End;
  { reticule au stick }
  X := GpSt[2]; Y := GpSt[3];
  If (AbsI(X) > GP_DZ) Or (AbsI(Y) > GP_DZ) Then
  Begin
    If PadCur = 0 Then
    Begin
      If MouIn = 0 Then
      Begin
        MouX := VW Div 2; MouY := VH Div 2;
      End;
      PadCur := 1;
    End;
    MouIn := 1;
    If AbsI(X) > GP_DZ Then MouX := Clamp(MouX + X Div 3000, 0, VW - 1);
    If AbsI(Y) > GP_DZ Then MouY := Clamp(MouY - Y Div 3000, 0, VH - 1);
  End;
  If (Nw And GB_MENU) <> 0 Then Command(CM_PAUSE);
  If (Nw And GB_VIEW) <> 0 Then Command(CM_RESTART);
  If (Nw And GB_LB) <> 0 Then SelSkill((Sel + 7) Mod 8);
  If (Nw And GB_RB) <> 0 Then SelSkill((Sel + 1) Mod 8);
  If (Nw And GB_B) <> 0 Then Command(CM_PAUSE);
  If (Nw And GB_X) <> 0 Then Command(CM_FAST);
  If (Nw And GB_Y) <> 0 Then If Mode = GM_PLAY Then NukeKey;
  If Mode = GM_TITLE Then
  Begin
    If (Nw And GB_LEFT) <> 0 Then TitleMove(-1);
    If (Nw And GB_RIGHT) <> 0 Then TitleMove(1);
    If (Nw And GB_UP) <> 0 Then TitleMove(-5);
    If (Nw And GB_DOWN) <> 0 Then TitleMove(5);
    If (Nw And GB_A) <> 0 Then Command(CM_NEXT);
    Exit;
  End;
  If (Nw And GB_A) <> 0 Then
  Begin
    If Mode = GM_PLAY Then ViewClick Else Command(CM_NEXT);
  End;
  If (B And GB_LEFT) <> 0 Then KeyScroll := -8;
  If (B And GB_RIGHT) <> 0 Then KeyScroll := 8;
  If (B And (GB_UP Or GB_DOWN)) <> 0 Then
  Begin
    Inc(PadRep);
    If (PadRep Mod 3) = 1 Then
    Begin
      If (B And GB_UP) <> 0 Then ChangeRate(1) Else ChangeRate(-1);
    End;
  End
  Else PadRep := 0;
End;

Procedure CloseGame;
Begin
  If (Mode = GM_PLAY) And (Reported = 0) Then GmFinish(2);
  ShowPtr(True);
  SaveIni;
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
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseDown(Mp1);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If BtnDown >= 0 Then PanelDirty := 1;
        BtnDown := -1;
        MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_BUTTON2DOWN :
      Begin
        If AutoAll <> 0 Then StopDemo
        Else If Mode = GM_PLAY Then Command(CM_PAUSE);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        MenuUp := 1;
        ShowPtr(True);
      End;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        CloseGame;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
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

{ niveau d'essai : sol plat en Y = 200, murs aux deux bouts }
Procedure TLevel(W : LongInt);
Var K : LongInt;
Begin
  Fast := 1;
  LvReset(W);
  LvNum := 0; LvName := 'essai';
  TBlock(-10, 200, W + 10, 255, M_DIRT, 0);
  TBlock(-10, 0, 14, 255, M_ROCK, 0);
  TBlock(W - 15, 0, W + 10, 255, M_ROCK, 0);
  NEnt := 1; EntX[0] := 100; EntY[0] := 199; EntD[0] := 1;
  LvTotal := 0; LvNeed := 0; LvTime := 600; LvRate := 50;
  StartLevel;
  For K := 0 To 7 Do Stock[K] := 99;
  NoDirt;
End;

Function TAdd(X, Y, D : LongInt) : LongInt;
Var I : LongInt;
Begin
  Inc(Released);
  I := Released;
  SX[I] := X; SY[I] := Y; SD[I] := D; SS[I] := ST_WALK;
  SF[I] := 0; SA[I] := 0; SW[I] := 0; SN[I] := 0; SClimb[I] := 0; SFloat[I] := 0; SBomb[I] := 0; SL[I] := 0;
  SP[I] := 0;
  LvTotal := Released;
  TAdd := I;
End;

Procedure Run(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do SimStep;
End;

Procedure RunTests;
Var I, J, K, L, N, R, T0, T1, Ok : LongInt; B : Boolean;
Begin
  TOk := 0; TBad := 0;
  Log('');
  Log('LES SMILINGS /TEST : regles du jeu');
  InitPalMat;
  { 1 demi-tour devant un mur, marche de 6 points }
  TLevel(600);
  TBlock(300, 150, 320, 199, M_ROCK, 0);
  I := TAdd(250, 199, 1);
  Run(80);
  Verdict((SD[I] = -1) And (SX[I] < 300) And (SS[I] = ST_WALK), 'demi-tour devant un mur (x = ' + IStr(SX[I]) + ')');
  TLevel(600);
  TBlock(300, 194, 400, 199, M_ROCK, 0);
  I := TAdd(250, 199, 1);
  Run(100);
  Verdict((SX[I] > 330) And (SY[I] = 193), 'marche de 6 points franchie (y = ' + IStr(SY[I]) + ')');
  TLevel(600);
  TBlock(300, 192, 400, 199, M_ROCK, 0);
  I := TAdd(250, 199, 1);
  Run(100);
  Verdict(SX[I] < 300, 'marche de 8 points : demi-tour');
  { 2 chutes }
  TLevel(600);
  TBlock(-10, 120, 200, 130, M_ROCK, 0);
  TBlock(300, 99, 500, 110, M_ROCK, 0);
  I := TAdd(180, 119, 1);
  J := TAdd(480, 98, 1);
  Run(120);
  Verdict(Alive(I) And (SY[I] = 199), 'chute de 80 points : sans mal');
  Verdict(Not Alive(J), 'chute de 101 points : mortelle');
  TLevel(600);
  TBlock(300, 40, 500, 50, M_ROCK, 0);
  I := TAdd(480, 39, 1);
  B := Assign(I, SK_FLOAT);
  Run(200);
  Verdict(B And Alive(I) And (SY[I] = 199), 'parachutiste : chute de 160 points sans mal');
  { 3 grimpeur, athlete }
  TLevel(600);
  TBlock(300, 140, 320, 199, M_ROCK, 0);
  I := TAdd(250, 199, 1);
  B := Assign(I, SK_CLIMB);
  Run(250);
  Verdict(B And (SX[I] > 320) And Alive(I), 'grimpeur : paroi de 60 points franchie (x = ' + IStr(SX[I]) + ')');
  Verdict(Not CanAssign(I, SK_CLIMB) And CanAssign(I, SK_FLOAT), 'athl'#138'te : grimpeur une fois, parachute en plus');
  { 4 bloqueur }
  TLevel(600);
  I := TAdd(300, 199, 1);
  J := TAdd(250, 199, 1);
  B := Assign(I, SK_BLOCK);
  Run(60);
  Verdict(B And (SD[J] = -1) And (SX[J] < 300), 'bloqueur : les autres font demi-tour');
  Verdict(Not CanAssign(I, SK_BASH), 'bloqueur : pas d''autre travail');
  For K := 290 To 310 Do
    For L := 200 To 230 Do DigPix(K, L, 0);
  Run(3);
  Verdict(SS[I] = ST_FALL, 'bloqueur : repart quand le sol dispara'#140't');
  { 5 constructeur }
  TLevel(800);
  I := TAdd(200, 199, 1);
  B := Assign(I, SK_BUILD);
  N := 0;
  For K := 1 To 400 Do
  Begin
    SimStep;
    If SS[I] = ST_SHRUG Then N := 1;
    If (N = 1) And (SS[I] = ST_SHRUG) Then Break;
  End;
  Verdict(B And (SN[I] = 12) And (SS[I] = ST_SHRUG), 'constructeur : 12 marches puis il s''arr'#136'te');
  Verdict(CanAssign(I, SK_BUILD), 'constructeur : relance possible pendant l''arr'#136't');
  Verdict(SY[I] = 199 - 24, 'constructeur : escalier de 24 points (y = ' + IStr(SY[I]) + ')');
  { 6 tunnelier, acier, sens unique }
  TLevel(800);
  TBlock(300, 150, 340, 199, M_DIRT, 0);
  TBlock(500, 150, 520, 199, M_STEEL, 0);
  I := TAdd(290, 199, 1);
  B := Assign(I, SK_BASH);
  EvTing := 0;
  { jusqu'a 16 points de l'acier, en marchant vers lui }
  K := 0;
  While ((SX[I] < 484) Or (SD[I] <> 1)) And (K < 1000) Do
  Begin
    SimStep;
    Inc(K);
  End;
  Verdict(B And (SX[I] > 340), 'tunnelier : mur de terre perc'#130);
  B := Assign(I, SK_BASH);
  Run(300);
  Verdict(B And (SX[I] < 500) And (EvTing > 0), 'tunnelier : arr'#136't'#130' par l''acier');
  TLevel(800);
  TBlock(300, 150, 340, 199, M_ONEL, 0);
  I := TAdd(290, 199, 1);
  B := Assign(I, SK_BASH);
  Run(300);
  Verdict(SX[I] < 300, 'fl'#138'ches vers la gauche : pas de tunnel vers la droite');
  TLevel(800);
  TBlock(300, 150, 340, 199, M_ONER, 0);
  I := TAdd(290, 199, 1);
  B := Assign(I, SK_BASH);
  Run(400);
  Verdict(SX[I] > 340, 'fl'#138'ches vers la droite : tunnel vers la droite');
  { 6b ordres en attente : tunnelier donne loin du mur, travail en chute }
  TLevel(800);
  TBlock(300, 150, 340, 199, M_DIRT, 0);
  I := TAdd(150, 199, 1);
  N := Stock[SK_BASH];
  Verdict(CanQueue(I, SK_BASH), 'tunnelier loin du mur : ordre en attente');
  Queue(I, SK_BASH);
  Run(40);
  Verdict((SS[I] = ST_WALK) And (SP[I] = SK_BASH + 1) And (Stock[SK_BASH] = N - 1),
          'ordre en attente : il marche encore (x = ' + IStr(SX[I]) + ')');
  K := 0;
  While (SX[I] < 345) And (K < 1500) Do
  Begin
    SimStep;
    Inc(K);
  End;
  Verdict((SX[I] >= 345) And (SP[I] = 0), 'ordre en attente : mur de terre perc'#130' en arrivant (' + IStr(K) + ' pas)');
  TLevel(800);
  TBlock(300, 150, 340, 199, M_DIRT, 0);
  I := TAdd(294, 199, 1);
  Verdict(Not CanQueue(I, SK_BASH) And CanAssign(I, SK_BASH), 'tunnelier pr'#138's du mur : tout de suite');
  TLevel(800);
  I := TAdd(150, 199, 1);
  N := Stock[SK_BASH];
  Queue(I, SK_BASH);
  B := Assign(I, SK_DIG);
  Verdict(B And (SP[I] = 0) And (Stock[SK_BASH] = N) And (SS[I] = ST_DIG), 'travail imm'#130'diat : ordre en attente rendu');
  TLevel(800);
  I := TAdd(400, 150, 1);
  SS[I] := ST_FALL;
  Verdict(Not CanAssign(I, SK_DIG) And CanQueue(I, SK_DIG), 'creuseur donn'#130' en chute : en attente');
  Queue(I, SK_DIG);
  Run(120);
  Verdict((SY[I] > 205) And (SP[I] = 0), 'creuseur en attente : creuse en reprenant pied (y = ' + IStr(SY[I]) + ')');
  { 6c constructeurs : escalier prolonge, escalier sur escalier, ordre
    rendu quand le Smiling meurt }
  TLevel(800);
  I := TAdd(200, 199, 1);
  B := Assign(I, SK_BUILD);
  Run(40);
  N := Stock[SK_BUILD];
  Verdict(B And Not CanAssign(I, SK_BUILD) And CanQueue(I, SK_BUILD), 'constructeur au travail : constructeur en attente');
  Queue(I, SK_BUILD);
  K := 0;
  While (SS[I] = ST_BUILD) And (K < 2000) Do
  Begin
    SimStep;
    Inc(K);
  End;
  Verdict((SY[I] <= 199 - 44) And (SP[I] = 0) And (Stock[SK_BUILD] = N - 1),
          'constructeur en attente : 24 marches sans arr'#136't (y = ' + IStr(SY[I]) + ')');
  TLevel(800);
  I := TAdd(200, 199, 1);
  B := Assign(I, SK_BUILD);
  Run(260);
  J := TAdd(120, 199, 1);
  K := 0;
  While (SY[J] > 187) And (K < 2000) Do
  Begin
    SimStep;
    Inc(K);
  End;
  T0 := SY[J];
  B := B And Assign(J, SK_BUILD);
  K := 0;
  While ((SS[J] = ST_BUILD) Or (SS[J] = ST_SHRUG)) And (K < 2000) Do
  Begin
    SimStep;
    Inc(K);
  End;
  Verdict(B And (T0 <= 187) And (SY[J] <= T0 - 20), 'escalier prolong'#130' par un Smiling qui le monte (y ' + IStr(T0) + ' -> ' + IStr(SY[J]) + ')');
  TLevel(800);
  I := TAdd(400, 150, 1);
  SS[I] := ST_FALL;
  N := Stock[SK_DIG];
  Queue(I, SK_DIG);
  Kill(I, ST_SPLAT);
  Verdict((Stock[SK_DIG] = N) And (SP[I] = 0), 'ordre en attente rendu quand le Smiling meurt');
  { 7 mineur et creuseur contre l'acier }
  TLevel(800);
  TBlock(-10, 220, 810, 230, M_STEEL, 0);
  I := TAdd(300, 199, 1);
  J := TAdd(500, 199, 1);
  B := Assign(I, SK_MINE) And Assign(J, SK_DIG);
  Run(400);
  Verdict(B And (SY[I] < 220) And (SS[I] = ST_WALK), 'mineur : arr'#136't'#130' par l''acier (y = ' + IStr(SY[I]) + ')');
  Verdict((SY[J] = 219) And (SS[J] = ST_WALK), 'creuseur : arr'#136't'#130' par l''acier (y = ' + IStr(SY[J]) + ')');
  { 8 bombe }
  TLevel(600);
  I := TAdd(300, 199, 1);
  J := TAdd(200, 199, 1);
  B := Assign(J, SK_BLOCK) And Assign(I, SK_BOMB);
  Run(BOMBT - 1);
  R := Ord(Alive(I));
  Run(40);
  Verdict(B And (R = 1) And Not Alive(I), 'bombe : explose apr'#138's 5 secondes');
  B := Not Solid(SX[I], 202);
  Verdict(B, 'bombe : crat'#138're dans le sol');
  { 9 evacuation et debit }
  TLevel(800);
  LvTotal := 10; LvRate := 50;
  StartLevel;
  Run(150);
  N := Released;
  Nuke;
  Run(400);
  Verdict((Released = N) And (Lost = 10) And (Finished <> 0), #130'vacuation : sorties arr'#136't'#130'es, ' + IStr(N) +
          ' Smilings explos'#130's, 10 perdus');
  SetRate(10);
  Verdict(Rate = 50, 'd'#130'bit : jamais sous celui du d'#130'part');
  Verdict(RelInterval(99) < RelInterval(50), 'd'#130'bit : plus rapide quand il monte');
  { 10 sortie, liquides, echelle, ecrabouilleur }
  TLevel(800);
  AddExit(400, 199);
  I := TAdd(300, 199, 1);
  Run(140);
  Verdict(SS[I] = ST_SAVED, 'sortie : le Smiling est sauv'#130);
  TLevel(800);
  TCarve(300, 200, 360, 254, 0);
  AddLiq(300, 360, 220, LQ_WATER);
  TCarve(500, 200, 560, 254, 0);
  AddLiq(500, 560, 220, LQ_LAVA);
  I := TAdd(250, 199, 1);
  J := TAdd(450, 199, 1);
  Run(120);
  Verdict(Not Alive(I) And Not Alive(J), 'eau et lave : mortelles');
  TLevel(800);
  TBlock(400, 120, 810, 199, M_ROCK, 0);
  AddLadder(400, 119, 199, 1);
  I := TAdd(300, 199, 1);
  Run(250);
  Verdict(SY[I] = 119, #130'chelle : le Smiling monte tout seul');
  TLevel(800);
  AddTrap(0, 400, 199);
  I := TAdd(300, 199, 1);
  J := TAdd(290, 199, 1);
  EvCrush := 0;
  Run(200);
  Verdict(Not Alive(I) And Alive(J) And (EvCrush = 1), #130'crabouilleur : un Smiling, puis il se r'#130'arme');
  { 11 les 25 solutions }
  Log('');
  Log('LES SMILINGS /TEST : solutions des 25 niveaux');
  Ok := 0;
  For L := 1 To NLEV Do
  Begin
    Fast := 1;
    R := RunSolution(L);
    If R >= LvNeed Then Inc(Ok);
    Verdict(R >= LvNeed, 'niveau ' + IStr(L) + ' ' + LvName + ' : ' + IStr(R) + '/' + IStr(LvTotal) + ' sauv'#130's (objectif ' +
            IStr(LvNeed) + '), ' + IStr(Step Div 25) + ' s');
  End;
  Verdict(Ok = NLEV, IStr(Ok) + ' niveaux sur ' + IStr(NLEV) + ' r'#130'ussis par leur solution');
  { 12 affichage complet d'un niveau }
  Fast := 0;
  T0 := NowMs;
  BuildLevel(25);
  InitPalette(LvTheme);
  T1 := NowMs;
  Verdict(LvW = 1600, 'construction du niveau 25 avec son d'#130'cor : ' + IStr(T1 - T0) + ' ms');
  Mode := GM_PLAY; CurLv := 25;
  TestMode := 0;
  T0 := NowMs;
  For K := 1 To 1500 Do
  Begin
    SolTick;
    SimStep;
    FxStep;
    If K Mod 50 = 0 Then
    Begin
      ScrX := SX[1] - VW Div 2;
      MouIn := 1; MouX := 300; MouY := 120;
      RenderView;
      DrawPanel;
    End;
  End;
  T1 := NowMs;
  TestMode := 1;
  Verdict(Released > 0, 'affichage de 30 images du niveau 25 : ' + IStr(T1 - T0) + ' ms');
  Mode := GM_TITLE;
  RenderView;
  DrawPanel;
  Mode := GM_BRIEF;
  RenderView;
  Verdict(True, #130'cran titre et pr'#130'sentation dessin'#130's');
  Log('LES SMILINGS /TEST : ' + IStr(TOk + TBad) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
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

{ noms des 25 niveaux pour l'ecran titre (table LevNm : aucun niveau
  n'est construit, le demarrage reste immediat) }
Procedure LoadNames;
Var N : LongInt;
Begin
  For N := 1 To NLEV Do TitleName[N] := LevNm[N];
End;

Var
  Flg, ScW, ScH, FrW, FrH, M, K, E, X, Y, StartLv : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  VSeed := Seed;
  Client := 0; Frame := 0; Frm := 0; Fast := 0; Render := 1;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; AutoAll := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant;
  MdmFn := 0; FontH := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; Reported := 1;
  PadOk := 0; GpMod := 0; PadUse := 1; PadVib := 1; PadConn := 0; PadPrev := 0; RumbleT := 0; PadRep := 0; PadCur := 0;
  PtrHid := 0; EdgeOn := 1; MsgT := 0; Msg := ''; StatS := '-'; NPt := 0; BtnDown := -1; HovBtn := -1; KeyScroll := 0;
  Mode := GM_TITLE; Sel := SK_BUILD; Paused := 0; Turbo := 0; MouIn := 0; ScrX := 0; TitleT := 0;
  CurLv := 1; MaxLv := 1; StartLv := 0; LastPanelMs := 0;
  For K := 1 To NLEV Do Best[K] := -1;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then
    Begin
      Val(Copy(S, 7, 20), Seed, E);
      VSeed := Seed;
    End;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/LEVEL:') Then
    Begin
      Val(Copy(S, 8, 20), StartLv, E);
      If E <> 0 Then StartLv := 0;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  InitPalMat;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    InitPalette(0);
    For K := 1 To NLEV Do TitleName[K] := '';
    RunTests;
    Halt(0);
  End;
  IniPathSet;
  LoadIni;
  If (StartLv >= 1) And (StartLv <= NLEV) Then
  Begin
    CurLv := StartLv;
    If MaxLv < CurLv Then MaxLv := CurLv;
  End;
  GmLoad;
  If PadUse <> 0 Then PadLoad;
  If PadOk = 0 Then PadUse := 0;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  HdrInit(LongInt(@BmiV), VW, VH); HdrInit(LongInt(@BmiP), PW, PH);
  LoadNames;
  If (AutoAll <> 0) And (StartLv > 0) Then DemoLevel(CurLv)
  Else If AutoAll <> 0 Then DemoLevel(1)
  Else If StartLv > 0 Then ShowBrief(CurLv)
  Else GoTitle;
  Dummy := WinRegisterClass(Hab, Z('SMILINGS'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('SMILINGS'), Z2(GameName), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  ScW := WinQuerySysValue(HWND_DESKTOP, 20); ScH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScW - FrW) Div 2; Y := (ScH - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScH - FrH;
  SetMarks;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  ShowPtr(True);
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
