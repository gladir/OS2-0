{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LORENZO - Lorenzo, jeu de plateformes a defilement
                horizontal (8 mondes de 4 niveaux) pour le Presentation
                Manager d'OS2-Zero.
}

{ LORENZO est un jeu de plateformes a defilement horizontal, du genre
  "plombier qui court et saute" : Lorenzo, plombier en chandail gris,
  salopette ocre et casquette sarcelle, doit traverser 8 mondes de 4
  niveaux pour rapporter les 8 pieces de la Grande Pompe que le Grand
  Caiman a volees.

  Propriete intellectuelle
  ------------------------
  Les regles et les mecaniques sont celles du genre (sauter sur les
  ennemis, blocs a surprise, tuyaux ou l'on entre, mat d'arrivee, chateau
  et pont qui s'effondre), mais tout le reste est original : les 32
  niveaux sont decrits par des "recettes" ecrites pour ce jeu (tableau
  Recipe), les dessins sont des tableaux de lettres faits a la main
  (ArtR), les sons sont composes ici (MakeSounds), et les noms sont
  propres a Lorenzo. Aucune carte, aucune image et aucun son d'un autre
  jeu n'est repris. Le petit Lorenzo reprend le dessin du personnage de
  PLOMBIER.PAS (jeu du meme auteur), avec ses propres couleurs.

  Personnages et objets
  ---------------------
  Ennemis : Taupiot (taupe casquee qui marche), Crocodile (se roule en
  boule d'ecailles qu'on pousse), Cistude (tortue des marais a carapace
  jaune), Martinet (oiseau qui plonge), Rat (court vite, se cache dans
  les tuyaux), Dionee grise (plante carnivore des tuyaux), Anguille
  (niveaux aquatiques), Mecano (automate a ressort qui lance des cles
  rouges), Cumulo (nuage d'orage qui jette des Boulons brulants), barres
  d'etincelles des chateaux, et deux chefs : le Grand Caiman et la Machine
  a vapeur. Objets : pieces, Champignon dore (Lorenzo grandit), Cle a
  molette (Lorenzo devient mecanicien et lance des cles), Etoile
  (invincible un moment), Champignon de vie bleu (+1 vie), Cle de
  plombier (1000 points ; 5 cles = 1 vie) et le rare Champignon empoisonne
  violet a pois verts (il fait perdre une vie, quel que soit l'etat de
  Lorenzo). Au bout du niveau, un mat surmonte d'une cle doree porte un
  fanion sarcelle, puis Lorenzo entre dans une station de pompage ; au
  chateau, la vanne rouge fait s'effondrer le pont du chef.

  Souterrain du monde 1-1 (demande 314)
  ------------------------------------
  Bas sur le premier tuyau du 1-1 (recette "P2&") fait descendre Lorenzo
  dans un grand souterrain : 18 colonnes sur 44 rangees, soit 4 ecrans de
  haut (BuildDeep, G.InRoom = 2). Il est range dans Fg et Bk, dont les
  rangees vont maintenant jusqu'a 43, dans les colonnes qui suivent la
  fin du niveau ; dans le niveau, les rangees 11 a 43 restent vides, si
  bien que la simulation et les demonstrations ne changent pas. Onze
  poutrelles en zigzag (on descend par les passages, on remonte en
  sautant a travers les poutrelles), 189 pieces posees, des blocs (pieces
  multiples, vie, champignon dore, etoile, cles de plombier), un tresor
  au fond et le tuyau de sortie, qui ramene Lorenzo au deuxieme tuyau
  ("P3<", ST_PIPEUP). Aucun ennemi, aucun trou, aucune lave, et le TEMPS
  est arrete tant que Lorenzo est en bas. Decor de la grotte (TH_CAVE) ;
  la camera suit Lorenzo en hauteur (G.CamY) et l'affichage defile
  verticalement comme horizontalement (un Move de l'image et
  WinScrollWindow, seule la bande decouverte est dessinee : VScroll).
  Les pieces prises ne reviennent pas tant que Lorenzo garde sa vie (on
  ne peut d'ailleurs pas revenir au premier tuyau : la camera n'avance
  que vers la droite) ; apres une vie perdue, le niveau et son souterrain
  sont reconstruits.

  Niveaux : chaque monde a trois niveaux exterieurs, souterrains ou
  aquatiques, puis un chateau sur la lave avec son chef. Les ambiances
  varient d'un niveau a l'autre : plein soleil (le 1-1), orage (pluie et
  eclairs qui illuminent le ciel), egouts, sous la mer, crepuscule, nuit
  etoilee, grotte, automne (feuilles), neige et chateau.

  Fonctionnement
  --------------
  - La simulation (SimStep) avance a pas fixe, un pas par tic de la
    minuterie (30 ms en vitesse normale, 40 en lente, 24 en rapide), en
    nombres entiers (1 point du dessin = 256 unites, une case = 4096) ;
    les vitesses, la gravite et les sauts suivent les valeurs du genre.
    Le meme code tourne sous Free Pascal (outil de recherche) et dans le
    programme PM, ce qui rend les demonstrations exactes.
  - Un niveau est construit au depart (BuildLevel) a partir de sa recette :
    sol, trous, escaliers, rangees de blocs, tuyaux (certains menent a une
    salle secrete), blocs caches, ennemis, objets, mat et chateau.
  - L'image du jeu (576 x 376 points, 256 couleurs) est dessinee en memoire
    puis agrandie par GpiDrawBits ; la camera n'avance que vers la droite.
    Le decor est un atlas de cases precalcule pour le theme ; quand la
    camera avance, l'image est decalee (Move) et l'ecran defile par
    WinScrollWindow, puis seules les bandes changees sont recopiees.
  - Clavier : PM ne signale pas les touches relachees ; une touche est
    tenue tant que la repetition du clavier arrive (KeyHold). Manette :
    GAMEPAD.DLL, si elle est presente (menu Manette).
  - Demonstration : pour chaque niveau, une suite d'entrees trouvee par
    une recherche en faisceau (LORENZO CHERCHE, sous Free Pascal) est
    enregistree dans le source (DemoStr) ; "/DEMO /TOUT" enchaine les
    32 niveaux et ecrit le resultat sur COM1.

  Parametres : /SEED:n /NOSOUND /DEMO /TOUT /VITE:n /NIVEAU:m-n /COL:n
  /ECRAN:n /NOINI /TEST (essais sur COM1, derniere ligne
  "LORENZO /TEST : n essais, n OK, 0 ECHEC"). Les meilleurs scores et
  les options sont dans LORENZO.INI. /BENCH : mesure du dessin (COM1).

  Sous Linux (essais) : fpc -Mtp -O2 -oLOR LORENZO.PAS, puis
  LOR VERIFIE (rejoue les demonstrations), LOR CARTE n (plan d'un niveau),
  LOR CHERCHE fichier [premier [dernier]] (recherche les demonstrations).

  Optimisations d'OS2PC (demande 315)
  -----------------------------------
  La directive $OPTIMIZATION REGVAR,PEEPHOLE : OS2PC garde dans ESI, EDI et EBX les
  variables locales les plus utilisees (75 routines) ; Register sur 59
  petites routines appelees souvent (MinI, MaxI, Clamp, FDiv, TileAt,
  KindAt, FPix, SX, SY, MoveEX, MoveEY, StepEnt, DrawEnt...) : leurs
  parametres passent par EAX, EDX et ECX. Trois dessins refaits : Art1
  (personnages) ecrit ses points directement dans l'image avec deux
  tables faites au demarrage (ArtPx : lettre de chaque point, ColTab :
  couleur de chaque lettre pour les quatre jeux de couleurs) au lieu de
  Pos et de quatre appels de FPix par point ; DText ecrit chaque ligne de
  lettre directement ; DrawCell remplit une case vide d'un FillChar.
  LORENZO /BENCH (sans fenetre, resultats sur COM1) rejoue trois fois les
  demonstrations des niveaux 1-1, 2-1, 2-2, 3-4 et la descente du
  souterrain en dessinant chaque image, avec l'empreinte de l'image, puis
  la simulation seule. Dans QEMU (-icount shift=1, mediane de 3 tours) :
  dessin et simulation de 4595 images 6350 -> 3350 ms (1381 -> 729 us
  par image), simulation seule 930 -> 610 ms ; empreintes, demonstrations
  et 46 essais de /TEST identiques.
}

Program LORENZO;

{$R-,S-,I-}
{$IFDEF OS2PC}
{ demande 315 : variables en registres (ESI, EDI, EBX) et lucarne d'OS2PC }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{$IFNDEF OS2PC}
Type
  TByteArr = Array[0..100000000] Of Byte;
  PByteArr = ^TByteArr;
{$ENDIF}

Const
  { ---- le monde ---- }
  NR = 11;                                   { rangees de tuiles }
  DeepH = 44;                                { rangees du souterrain profond (4 ecrans) }
  DeepExitR = 40;                            { rangee du tuyau de sortie du souterrain }
  MaxCol = 256;                              { colonnes au plus (niveau + salle secrete) }
  PU = 256;                                  { unites par point de dessin }
  TS = 4096;                                 { tuile : 16 points de dessin }
  ViewC = 18;                                { colonnes visibles }
  NLev = 32;
  { ---- physique, en unites par pas de 30 ms (genre du jeu d'origine) ---- }
  AccWalk = 29; AccRun = 59; Fric = 52; SupFric = 369; MinSpd = 86;
  MaxWalk = 786; MaxRun = 1106; GravN = 295; GravJ = 111; JumpF = 1966; JumpAdd = 233;
  MaxFall = 1843; HeadF = 246; BounceV = 1454;
  UwStroke = 725; UwGrav = 33; UwMaxFall = 369; UwMaxWalk = 442; UwMaxSwim = 614;
  EnSpd = 246; ShellSpd = 1475; ItemSpd = 442; RatSpd = 553; StarJumpV = 1597;
  WrSpd = 1843; WrBounce = 820;
  { tailles de Lorenzo (points de dessin) }
  LWs = 10; LHs = 14; LWb = 12; LHb = 27;
  { ---- entrees (bits) ---- }
  IB_R = 1; IB_L = 2; IB_RUN = 4; IB_JUMP = 8; IB_DOWN = 16;
  { ---- tuiles du premier plan ---- }
  T_NONE = 0; T_GTOP = 1; T_GFILL = 2; T_BRICK = 3; T_QBLK = 4; T_USED = 5; T_HARD = 6;
  T_PTL = 7; T_PTR = 8; T_PBL = 9; T_PBR = 10; T_HIDDEN = 11; T_BRIDGE = 12; T_CLOUD = 13;
  T_TREEL = 14; T_TREEM = 15; T_TREER = 16; T_COIN = 17; T_LAVAT = 18; T_LAVA = 19; T_STONE = 20;
  T_CORAL = 21; T_LEVER = 22; T_POLE = 23; T_POLETOP = 24; T_CEIL = 25; T_GIRDER = 26;
  NTile = 27;
  { genres de tuiles }
  TK_SOLID = 1; TK_SEMI = 2; TK_HIDDEN = 3; TK_COIN = 4; TK_LAVA = 5; TK_POLE = 6; TK_LEVER = 7;
  { ---- contenus des blocs ---- }
  IT_COIN = 1; IT_GROW = 2; IT_STAR = 3; IT_LIFE = 4; IT_POISON = 5; IT_KEY = 6; IT_MULTI = 7;
  { ---- personnages et objets ---- }
  MaxE = 48;
  EK_MOLE = 1; EK_CROC = 2; EK_TURT = 3; EK_BIRD = 4; EK_RAT = 5; EK_PLANT = 6; EK_EEL = 7;
  EK_MECA = 8; EK_CLOUDE = 9; EK_BOLT = 10; EK_BOSS = 11; EK_BOSS2 = 12;
  EK_WRENCH = 20; EK_SPANNER = 21; EK_BUBBLE = 22; EK_STEAM = 23;
  EK_GROW = 30; EK_POWER = 31; EK_STAR = 32; EK_LIFE = 33; EK_POISON = 34; EK_KEY = 35;
  EK_COINPOP = 36; EK_DEBRIS = 37; EK_SCORE = 38; EK_PUFF = 39;
  EK_PLATH = 40; EK_PLATV = 41; EK_FIREBAR = 42;
  { etats des personnages }
  S_FREE = 0; S_WALK = 1; S_FLAT = 2; S_SHOT = 3; S_SHELL = 4; S_SLIDE = 5; S_RISE = 6; S_MOVE = 7;
  S_IDLE = 8; S_HIDE = 9; S_UP = 10; S_OUT = 11; S_DOWN = 12; S_FALL = 13;
  { ---- etats du niveau ---- }
  ST_PLAY = 1; ST_DIE = 2; ST_FLAG = 3; ST_WALKIN = 4; ST_TALLY = 5; ST_BRIDGE = 6; ST_PIPEDN = 7;
  ST_PIPEUP = 8; ST_END = 9;
  OUT_NONE = 0; OUT_DONE = 1; OUT_DEAD = 2;
  { ---- genres et themes des niveaux ---- }
  K_OVER = 0; K_UNDER = 1; K_WATER = 2; K_CASTLE = 3;
  TH_SUN = 0; TH_STORM = 1; TH_SEWER = 2; TH_SEA = 3; TH_CASTLE = 4; TH_NIGHT = 5; TH_DUSK = 6;
  TH_SNOW = 7; TH_AUTUMN = 8; TH_CAVE = 9;
  { bruitages }
  SND_JUMP = 0; SND_JUMPB = 1; SND_STOMP = 2; SND_COIN = 3; SND_BUMP = 4; SND_BREAK = 5; SND_SPROUT = 6;
  SND_POWER = 7; SND_HURT = 8; SND_DIE = 9; SND_LIFE = 10; SND_KICK = 11; SND_THROW = 12; SND_PIPE = 13;
  SND_FLAG = 14; SND_TICK = 15; SND_OVER = 16; SND_CLEAR = 17; SND_THUNDER = 18; SND_KEY = 19;
  SND_POISON = 20; SND_BOSSHIT = 21; SND_BRIDGE = 22; SND_SWIM = 23; SND_HURRY = 24; SND_BOSSFALL = 25;
  SND_WORLD = 26; SND_PAUSE = 27; SND_FIREBAR = 28;
  NSnd = 29;
  { vibrations de la manette }
  RB_DIE = 1; RB_HURT = 2; RB_STOMP = 3; RB_BREAK = 4; RB_POWER = 5; RB_CLEAR = 6; RB_THUNDER = 7;
  { points }
  StompPts : Array[0..9] Of LongInt = (100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000);
  ShellPts : Array[0..6] Of LongInt = (500, 800, 1000, 2000, 4000, 5000, 8000);
  { quart de sinusoide (x 256) }
  SinQ : Array[0..64] Of LongInt = (0, 6, 13, 19, 25, 31, 38, 44, 50, 56, 62, 68, 74, 80, 86, 92, 98, 104,
    109, 115, 121, 126, 132, 137, 142, 147, 152, 157, 162, 167, 172, 177, 181, 185, 190, 194, 198, 202, 206,
    209, 213, 216, 220, 223, 226, 229, 231, 234, 237, 239, 241, 243, 245, 247, 248, 250, 251, 252, 253, 254,
    255, 255, 256, 256, 256);

Type
  { etat de la partie pendant un niveau (sauve tel quel par la recherche
    des demonstrations : rien que des entiers) }
  TG = Record
    St, T, Stage, Time, TimeT, Score, Coins, Keys, Lives, Out : LongInt;
    LX, LY, LVX, LVY, LW, LH, Size, Dir, Gnd, Jumping, Duck, Inv, Star, Combo, Anim, RunF, ThrowT : LongInt;
    Hidden, In0, PrevIn, CamX, InRoom, CheckOn, OnPlat, PrevBot, PreVY, FlagY, Pit, Hurry : LongInt;
    BmC, BmR, BmT, BmTile, BridgeC, Seed, Steps, Kills, Grown, Poisoned, KeysGot, Stomps : LongInt;
    PipeC, Skid, BossDone, WrN, CoinsLv, CamY : LongInt;
  End;
  TEnt = Record
    K, St, X, Y, W, H, VX, VY, Dir, T, A, Gnd, Hp, Aux, Aux2, Sp, Imm, X0, Y0, DX, DY : LongInt;
  End;

Var
  G : TG;
  E : Array[0..MaxE - 1] Of TEnt;
  Fg, Bk : Array[0..DeepH * MaxCol - 1] Of Byte;  { rangees 0..10 : niveau ; 0..43 : souterrain }
  { contenus des blocs du niveau }
  ItN : LongInt;
  ItC, ItR, ItK, ItLeft : Array[0..95] Of LongInt;
  { personnages a faire apparaitre }
  SpN : LongInt;
  SpC, SpR, SpK, SpA : Array[0..159] Of LongInt;
  SpDone : Array[0..159] Of Byte;
  { niveau construit }
  LvW, LvKind, LvTh, LvTime, LvBoss, LvGr, CheckC, PoleC, DoorC, LeverC, BridgeL, BridgeR, BridgeY : LongInt;
  RoomC0, SecC, RetC, ExitC, LvErr, LvDeep : LongInt;
  TKind : Array[0..63] Of Byte;
  { tuiles changees (redessinees par l'affichage) }
  TqN : LongInt;
  TqC, TqR : Array[0..63] Of LongInt;
  SimMode : LongInt;                         { 1 : simulation sans affichage ni son }

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function ZStr(V, N : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  While Length(S) < N Do S := '0' + S;
  ZStr := S;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Sgn(A : LongInt) : LongInt; Register;
Begin
  If A > 0 Then Sgn := 1 Else If A < 0 Then Sgn := -1 Else Sgn := 0;
End;

Function Clamp(V, A, B : LongInt) : LongInt; Register;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

{ hasard du jeu (graine fixe par niveau : les demonstrations rejouent
  exactement la meme partie) }
Function GRnd(N : LongInt) : LongInt; Register;
Begin
  G.Seed := (G.Seed * 1103515245 + 12345) And $7FFFFFFF;
  GRnd := (G.Seed Shr 8) Mod N;
End;

{ sinus d'un angle 0..255 (x 256) }
Function SinA(A : LongInt) : LongInt; Register;
Begin
  A := A And 255;
  If A < 64 Then SinA := SinQ[A]
  Else If A < 128 Then SinA := SinQ[128 - A]
  Else If A < 192 Then SinA := -SinQ[A - 128]
  Else SinA := -SinQ[256 - A];
End;

Function CosA(A : LongInt) : LongInt; Register;
Begin
  CosA := SinA(A + 64);
End;

{ division arrondie vers le bas (coordonnees negatives) }
Function FDiv(A, B : LongInt) : LongInt; Register;
Begin
  If A >= 0 Then FDiv := A Div B Else FDiv := -((-A + B - 1) Div B);
End;

{ ==================================================================== }
{ Crochets vers l'affichage et le son                                   }
{ ==================================================================== }

Procedure SndHook(N : LongInt); Forward;
Procedure RumbleHook(N : LongInt); Forward;

Procedure Snd(N : LongInt); Register;
Begin
  If SimMode = 0 Then SndHook(N);
End;

Procedure Rumble(N : LongInt); Register;
Begin
  If SimMode = 0 Then RumbleHook(N);
End;

{ tuile changee : l'affichage la redessine }
Procedure TileChg(C, R : LongInt); Register;
Begin
  If SimMode <> 0 Then Exit;
  If TqN < 64 Then
  Begin
    TqC[TqN] := C; TqR[TqN] := R;
    Inc(TqN);
  End;
End;

{ ==================================================================== }
{ Tuiles                                                                }
{ ==================================================================== }

Procedure InitTKind;
Var I : LongInt;
Begin
  For I := 0 To 63 Do TKind[I] := 0;
  TKind[T_GTOP] := TK_SOLID; TKind[T_GFILL] := TK_SOLID; TKind[T_BRICK] := TK_SOLID;
  TKind[T_QBLK] := TK_SOLID; TKind[T_USED] := TK_SOLID; TKind[T_HARD] := TK_SOLID;
  TKind[T_PTL] := TK_SOLID; TKind[T_PTR] := TK_SOLID; TKind[T_PBL] := TK_SOLID; TKind[T_PBR] := TK_SOLID;
  TKind[T_HIDDEN] := TK_HIDDEN; TKind[T_BRIDGE] := TK_SOLID; TKind[T_CLOUD] := TK_SEMI;
  TKind[T_TREEL] := TK_SEMI; TKind[T_TREEM] := TK_SEMI; TKind[T_TREER] := TK_SEMI;
  TKind[T_COIN] := TK_COIN; TKind[T_LAVAT] := TK_LAVA; TKind[T_LAVA] := TK_LAVA;
  TKind[T_STONE] := TK_SOLID; TKind[T_CORAL] := TK_SOLID; TKind[T_LEVER] := TK_LEVER;
  TKind[T_POLE] := TK_POLE; TKind[T_POLETOP] := TK_POLE; TKind[T_CEIL] := TK_SOLID;
  TKind[T_GIRDER] := TK_SEMI;
End;

Function TileAt(C, R : LongInt) : LongInt; Register;
Begin
  If (C < 0) Or (C >= MaxCol) Then TileAt := T_HARD
  Else If (R < 0) Or (R >= DeepH) Then TileAt := T_NONE
  Else TileAt := Fg[R * MaxCol + C];
End;

{ rangees du lieu ou se trouve Lorenzo (le souterrain profond en a 44 ;
  dans un niveau, les rangees 11 a 43 des colonnes du niveau sont vides) }
Function RowsNow : LongInt;
Begin
  If G.InRoom = 2 Then RowsNow := DeepH Else RowsNow := NR;
End;

Procedure SetTile(C, R, T : LongInt); Register;
Begin
  If (C < 0) Or (C >= MaxCol) Or (R < 0) Or (R >= DeepH) Then Exit;
  Fg[R * MaxCol + C] := T;
  TileChg(C, R);
End;

Function KindAt(C, R : LongInt) : LongInt; Register;
Begin
  KindAt := TKind[TileAt(C, R)];
End;

{ bord droit infranchissable du niveau (ou de la salle secrete) }
Function RightLim : LongInt;
Begin
  If G.InRoom <> 0 Then RightLim := (RoomC0 + ViewC) * TS Else RightLim := LvW * TS;
End;

{ boite (U, bornes comprises) qui touche une tuile pleine }
Function SolidBox(X1, Y1, X2, Y2 : LongInt) : Boolean;
Var C, R : LongInt; B : Boolean;
Begin
  B := False;
  If Y1 < 0 Then Y1 := 0;
  If Y2 >= 0 Then
    For R := Y1 Div TS To Y2 Div TS Do
      For C := FDiv(X1, TS) To FDiv(X2, TS) Do
        If KindAt(C, R) = TK_SOLID Then B := True;
  SolidBox := B;
End;

{ ==================================================================== }
{ Personnages : outils                                                  }
{ ==================================================================== }

Function FreeEnt : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To MaxE - 1 Do
    If (R < 0) And (E[I].K = 0) Then R := I;
  FreeEnt := R;
End;

Procedure ClearEnt(I : LongInt); Register;
Begin
  FillChar(E[I], SizeOf(TEnt), 0);
End;

Function NewEnt(K, X, Y, W, H : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := FreeEnt;
  If I >= 0 Then
  Begin
    ClearEnt(I);
    E[I].K := K; E[I].X := X; E[I].Y := Y; E[I].W := W; E[I].H := H;
    E[I].St := S_WALK; E[I].Dir := -1; E[I].Sp := -1;
  End;
  NewEnt := I;
End;

Function CountK(K : LongInt) : LongInt; Register;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MaxE - 1 Do
    If E[I].K = K Then Inc(N);
  CountK := N;
End;

Function IsEnemy(K : LongInt) : Boolean; Register;
Begin
  IsEnemy := (K >= EK_MOLE) And (K <= EK_BOSS2);
End;

Function Overlap(I : LongInt; X1, Y1, X2, Y2 : LongInt) : Boolean;
Begin
  Overlap := (E[I].X < X2) And (E[I].X + E[I].W > X1) And (E[I].Y < Y2) And (E[I].Y + E[I].H > Y1);
End;

{ points (et chiffres qui montent) }
Procedure Popup(V, X, Y : LongInt);
Var I : LongInt;
Begin
  I := NewEnt(EK_SCORE, X, Y, 4 * PU, 4 * PU);
  If I >= 0 Then
  Begin
    E[I].Aux := V; E[I].St := S_IDLE;
  End;
End;

Procedure AddLife;
Begin
  Inc(G.Lives);
  Snd(SND_LIFE);
End;

Procedure AddPts(P, X, Y : LongInt);
Begin
  If P < 0 Then
  Begin
    AddLife;
    Popup(-1, X, Y);
  End
  Else
  Begin
    G.Score := G.Score + P;
    If (X >= 0) And (P > 0) Then Popup(P, X, Y);
  End;
End;

Procedure GetCoin;
Begin
  Inc(G.Coins); Inc(G.CoinsLv);
  G.Score := G.Score + 200;
  If G.Coins >= 100 Then
  Begin
    G.Coins := 0;
    AddLife;
  End;
  Snd(SND_COIN);
End;

Procedure GetKey(X, Y : LongInt);
Begin
  Inc(G.Keys); Inc(G.KeysGot);
  AddPts(1000, X, Y);
  Snd(SND_KEY);
  If G.Keys >= 5 Then
  Begin
    G.Keys := 0;
    AddLife;
    Popup(-1, X, Y - TS);
  End;
End;

{ ==================================================================== }
{ Deplacements dans les tuiles                                          }
{ ==================================================================== }

{ horizontal : Hit = 1 si un mur arrete le personnage }
Procedure MoveEX(I : LongInt; Var Hit : LongInt); Register;
Var C, R, X, Y1, Y2 : LongInt;
Begin
  Hit := 0;
  X := E[I].X + E[I].VX;
  Y1 := MaxI(E[I].Y, 0); Y2 := E[I].Y + E[I].H - 1;
  If E[I].VX > 0 Then
  Begin
    C := (X + E[I].W - 1) Div TS;
    If Y2 >= 0 Then
      For R := Y1 Div TS To Y2 Div TS Do
        If (Hit = 0) And (KindAt(C, R) = TK_SOLID) Then
        Begin
          X := C * TS - E[I].W;
          Hit := 1;
        End;
  End
  Else If E[I].VX < 0 Then
  Begin
    If X < 0 Then
    Begin
      X := 0;
      Hit := 1;
    End
    Else
    Begin
      C := X Div TS;
      If Y2 >= 0 Then
        For R := Y1 Div TS To Y2 Div TS Do
          If (Hit = 0) And (KindAt(C, R) = TK_SOLID) Then
          Begin
            X := (C + 1) * TS;
            Hit := 1;
          End;
    End;
  End;
  E[I].X := X;
End;

{ vertical : sol (plein ou traversable par-dessous) et plafond }
Procedure MoveEY(I : LongInt); Register;
Var C, R, Y, Y0, K : LongInt; Hit : Boolean;
Begin
  Y0 := E[I].Y;
  Y := Y0 + E[I].VY;
  E[I].Gnd := 0;
  If E[I].VY > 0 Then
  Begin
    If Y + E[I].H - 1 >= 0 Then
    Begin
      R := (Y + E[I].H - 1) Div TS;
      Hit := False;
      For C := FDiv(E[I].X, TS) To FDiv(E[I].X + E[I].W - 1, TS) Do
      Begin
        K := KindAt(C, R);
        If (K = TK_SOLID) Or ((K = TK_SEMI) And (Y0 + E[I].H - 1 < R * TS)) Then Hit := True;
      End;
      If Hit Then
      Begin
        Y := R * TS - E[I].H;
        E[I].VY := 0;
        E[I].Gnd := 1;
      End;
    End;
  End
  Else If (E[I].VY < 0) And (Y >= 0) Then
  Begin
    R := Y Div TS;
    Hit := False;
    For C := FDiv(E[I].X, TS) To FDiv(E[I].X + E[I].W - 1, TS) Do
      If KindAt(C, R) = TK_SOLID Then Hit := True;
    If Hit Then
    Begin
      Y := (R + 1) * TS;
      E[I].VY := 0;
    End;
  End;
  E[I].Y := Y;
End;

{ sol devant le personnage (pour faire demi-tour au bord du vide) }
Function GroundAhead(I : LongInt) : Boolean; Register;
Var C, R, K : LongInt;
Begin
  If E[I].VX > 0 Then C := (E[I].X + E[I].W + PU * 2) Div TS Else C := FDiv(E[I].X - PU * 2, TS);
  R := (E[I].Y + E[I].H + PU) Div TS;
  K := KindAt(C, R);
  GroundAhead := (K = TK_SOLID) Or (K = TK_SEMI);
End;

{ ==================================================================== }
{ Les 32 niveaux (8 mondes de 4 niveaux)                                }
{ ==================================================================== }

{ Recette d'un niveau : elements separes par des espaces, lus de gauche a
  droite ; un curseur avance de colonne en colonne.
    Fn  : n colonnes de sol           Gn  : trou (lave au chateau)
    Ln  : rangee du dessus du sol     Pn  : tuyau de hauteur n (! dionee,
                                            $ vers la salle secrete,
                                            & vers le souterrain profond,
                                            < sortie de la salle)
    Sn, Dn : escalier montant, descendant ; Qn : pilier de n blocs
    Tn,r : cime d'arbre (n tuiles, rangee r) ; Wn,r : nuages ; Bn,r : passerelle
    [r:motif] : blocs a partir du curseur, rangee r (b brique, q bloc a
          surprise, m champignon dore ou cle a molette, S etoile, s brique a
          etoile, c brique a pieces, u bloc cache a vie, h bloc cache, l bloc a
          vie, p champignon empoisonne, P brique empoisonnee, k et K cle de
          plombier, H bloc cache a cle, # bloc dur, o piece, = nuage, % corail,
          U bloc vide, g passerelle, - rien)
    *Xn@r:a : personnage X a la colonne curseur + n (rangee r, parametre a) :
          t Taupiot, c Crocodile, u Cistude, w Martinet, r Rat, d Dionee,
          a Anguille, m Mecano, n Cumulo, h et v plateformes, f barre d'etincelles
    | : point de controle ; >n : avance sans sol ; ! : mat et chateau ;
    X : pont du chateau, monstre et levier }

Const
  LvK : Array[0..31] Of LongInt = (
    K_OVER, K_UNDER, K_OVER, K_CASTLE,  K_OVER, K_WATER, K_OVER, K_CASTLE,
    K_OVER, K_UNDER, K_OVER, K_CASTLE,  K_OVER, K_UNDER, K_WATER, K_CASTLE,
    K_OVER, K_OVER, K_OVER, K_CASTLE,   K_OVER, K_WATER, K_OVER, K_CASTLE,
    K_OVER, K_UNDER, K_OVER, K_CASTLE,  K_OVER, K_OVER, K_OVER, K_CASTLE);
  LvT : Array[0..31] Of LongInt = (
    TH_SUN, TH_SEWER, TH_DUSK, TH_CASTLE,     TH_STORM, TH_SEA, TH_SUN, TH_CASTLE,
    TH_NIGHT, TH_CAVE, TH_STORM, TH_CASTLE,   TH_AUTUMN, TH_SEWER, TH_SEA, TH_CASTLE,
    TH_SNOW, TH_DUSK, TH_NIGHT, TH_CASTLE,    TH_STORM, TH_SEA, TH_AUTUMN, TH_CASTLE,
    TH_SNOW, TH_CAVE, TH_STORM, TH_CASTLE,    TH_DUSK, TH_NIGHT, TH_STORM, TH_CASTLE);
  LvTm : Array[0..31] Of LongInt = (
    300, 300, 300, 300,  300, 300, 300, 300,  300, 300, 300, 300,  300, 300, 300, 300,
    300, 300, 300, 300,  300, 300, 300, 300,  300, 300, 300, 300,  300, 300, 300, 300);
  LvB : Array[0..31] Of LongInt = (
    0, 0, 0, 1,  0, 0, 0, 2,  0, 0, 0, 1,  0, 0, 0, 2,
    0, 0, 0, 1,  0, 0, 0, 2,  0, 0, 0, 1,  0, 0, 0, 1);
  Recipe : Array[0..127] Of String = (
    { 1-1 plein soleil }
    'F10 [5:q] F4 [5:bmbqb] [1:--K] F5 *t2 F6 P2& F4 *t2 F3 P3< F5 *t1 *t3 F4 P4 F6 [5:u] F2',
    'G2 F9 *c4 [5:bbqbb] F6 | [1:qqq] F4 *t1 *t3 F6 G3 F2 [5:qbq] F4 *u4 F6 [5:-S] [1:bbb] F5 F3',
    '*t3 *t5 F8 S3 F2 D3 F3 S4 G2 D4 F5 *t2 P2 F3 [5:bbqb] F6 S6 F2 !',
    '',
    { 1-2 egout }
    'F8 [5:qqqq] F6 *r2 F4 [6:bbbbb] F5 *t2 F4 Q2 F2 Q3 *r1 F2 Q4 F3 [4:c] F4 P2 *r2 F6 P3! F6 [5:bbm] [2:bbbbbbbb] F8',
    '*r2 *r5 F6 G3 B3,7 >3 G3 F4 | P3$ F5 [5:o-o-o] [4:-bKb] F6 *c3 F5 [5:Pb] F4 *r2 *r4 F6 P2! F4 G2 F6',
    'P2< F4 [5:bbbbbb] [4:-q--q] F6 *t1 *t3 F4 S3 F1 G3 F1 D3 F4 *r3 F6 F2 !',
    '',
    { 1-3 coucher de soleil, cimes d'arbres }
    'F8 T4,7 G6 T5,5 >5 G2 T3,8 *t1 >3 G3 [3:ooo] T6,6 *t2 >6 G2 T3,4 >3 G2 [2:m] T4,7 >4 G3',
    'T5,8 *u2 >5 G1 *h1@6:4 >8 G1 T4,6 >4 | G2 T6,8 [4:oooo] *t3 >6 G2 T3,6 >3 G2 *w2@4 T5,5 >5 G2',
    '*h1@7:5 >9 G1 T4,8 [4:kq] >4 G2 T3,6 >3 G2 T6,7 *u3 >6 G1 F4 S4 F2 !',
    '',
    { 1-4 chateau }
    'L8 F8 G2 F3 [5:-U] *f1@5 F4 G3 F2 [5:--U] *f2@5 F5 G2 F2 G2 F3 | [5:bmb] F6 [4:---U] *f3@4:-1 F6 G3 F3 G3 F6',
    '[6:--U] *f2@6 F5 X',
    '', '',
    { 2-1 orage }
    'F10 *c6 [5:qbq] F5 *c4 F5 P3 F4 G3 F3 *u2 [5:bbmbb] F6 [1:-K] *t3 F5 P2! F4 *c2 *c4 F6 G2 F2 G2 F6 [5:q] [2:q] F3 |',
    '*m4 F8 [5:bbb] F4 S3 F3 *u2 F4 G4 F4 [5:-S-] F5 *c1 *c3 *c5 F8 P4 F3 P3 F3 G3 F2 [5:bub] F4 *t2 F5 S5 F2 !',
    '', '',
    { 2-2 sous la mer }
    'F12 [8:%] [7:%] F1 F5 *a6@4 F6 [6:ooo] F4 [7:%%] [8:%%] F6 *a4@6 F4 [3:%%%] F6 *a3@2 [9:%] F5 | [5:oooo] F6 [8:%%%] [7:-%] F6',
    '*a2@5 *a6@3 F8 [2:%%] [3:%%] F4 [6:%%%%] F6 *a4@7 F6 [5:q] F3 *a3@4 F5 [8:%] [7:%] [6:%] F4 F6 *a2@3 *a5@6 F8 [4:%%%] F6 F4 !',
    '', '',
    { 2-3 plein soleil, passerelles }
    'F8 [5:q] F4 G2 B6,7 >6 G1 F3 *t1 *w2@3 F4 G2 B5,6 *t2 >5 G3 *v1@5:3 >4 G2 F4 [5:bmb] F4 | *c2 F4 G1',
    'B8,7 *u4 >8 G2 *h1@7:4 >8 G1 F3 [4:k] F3 G2 B4,6 >4 G2 B4,7 *w1@4 >4 G2 F6 *t2 *t4 F4 S4 F2 !',
    '', '',
    { 2-4 chateau }
    'L8 F6 G2 F2 G3 F3 [4:bmb] F5 [5:-U] *f1@5 F4 G2 F2 [5:--U] *f2@5:-1 F5 G3 F2 G3 F4 | [5:UUUU] *f1@5 F6 G4 F3',
    '[4:--U] *f2@4 F5 X',
    '', '',
    { 3-1 nuit etoilee }
    'F10 [5:qmq] F6 *t2 F4 *n2:70 F6 P2 F6 *t2 *t4 F4 G2 F6 [5:bqbpb] [1:---K] F6 *t3 F6 P3 F4 *c2 F6 |',
    'F6 G3 F6 [5:-K-] F4 *c3 *c5 F6 S3 G2 D3 F8 [5:bSb] [2:-q-] F6 *t1 *t3 F6 P2 F4 G3 F6 *u3 F6 P4! F4',
    '*r2 *r4 F8 [5:bhb] F4 G2 F2 G2 F6 S6 F2 !',
    '',
    { 3-2 caverne }
    'F8 [5:qq] F5 *r3 F6 [6:bbbbbb] F4 *c2 F4 Q3 F2 *r2 F4 G2 F3 [4:bbmbb] F6 *r2 *r4 F6 P3$ F4 G3 B3,6 >3 G3 F6 |',
    '[5:c] *t3 F6 *c2 *c5 F8 Q2 F1 Q3 F1 Q4 F3 [5:-k] F4 P2< F6 *r1 *r3 F6 G2 F2 G2 F4 [5:bbb] F6 S4 F1 D4 F4',
    '[4:bPb] *u3 F6 P3! F4 G3 F4 *r2 *r5 F8 [5:qlq] F4 S5 F2 !',
    '',
    { 3-3 orage dans les arbres }
    'F8 T4,7 G6 W3,5 >3 G3 T5,8 *u2 >5 G2 *w1@4 T4,6 >4 G2 W4,4 [2:oooo] >4 G2 T3,7 >3 G3 | *h1@7:4 >8 G2 T5,6 *t2 >5',
    'G2 W3,5 >3 G2 T6,8 *c3 >6 G2 *v1@5:3 >4 G2 T4,6 [3:k] >4 G3 T5,8 *u3 >5 G2 T4,7 *w2@3 >4 G2 W3,5 [3:ooo] >3',
    'G2 T6,6 *c2 *c4 >6 G3 T3,8 >3 G2 F4 S4 F2 !',
    '',
    { 3-4 chateau }
    'L8 F6 G3 F2 [5:-U] *f1@5 F4 G2 F2 G2 F2 [4:m] F4 [4:--U] *f2@4 F5 G3 F3 | [6:-U] *f1@6:-1 F4 G4 F2 [5:-U] *f1@5 F4',
    'G2 F3 *c2 F6 *h1@8:3 G7 F3 [5:--U] *f2@5 F5 *r2 F4 G3 F3 X',
    '', '',
    { 4-1 automne }
    'F10 [5:q] F4 *m3 F6 [5:bmb] F5 *t2 F4 P3 F4 G3 F4 *c2 F5 [5:qkq] F5 *m3 F6 | P2! F4 *t2 *t4 F6 G2 F2 G3 F6 S3 F2 [5:bbb] F4',
    '*c2 *c4 F6 *m4 F8 P4 F4 G4 F4 [5:qqKqq] F6 *r2 *t5 F8 P2! F4 G3 F3 [5:bPb] F5 *m3 F6 S5 F2 !',
    '', '',
    { 4-2 egout }
    'F8 [5:qm] F4 P2! F4 *r2 F4 P3! F4 *r2 F3 P4! F4 [5:bbb] F4 G3 B3,6 >3 G3 F4 *r2 *r4 F6 | P3$ F5 [4:bcb] F5 *c2 F5',
    'P2! F3 P3< F5 *r2 F4 G2 F2 G3 F3 [5:bKb] F6 *r3 F6 [5:bpbb] F4 *c2 *c4 F6 Q3 F2 Q4 F4 *r2 *r5 F6 P3! F4',
    'G4 F4 [5:-S-] F4 *t2 *t4 F6 S3 F2 !',
    '',
    { 4-3 sous la mer }
    'F10 *a5@3 [7:%%] [8:%%] F6 *a4@5 F6 [4:%%%%] F6 *a2@2 *a5@7 F6 [6:oooo] F6 [8:%] [7:%] [6:%] F4 | *a3@4 F6 [3:%%%] F4',
    '*a2@6 *a5@2 F6 [5:-k-] [7:%%%] [8:%%%] F6 *a3@3 F8 [5:%%%] F6 G3 F6 *a2@4 *a6@7 F6 [2:%%] [3:%%] [8:%%] F6 *a4@5 F6',
    '[6:o-o-o] F6 [7:%%%%] F6 *a3@3 F8 !',
    '',
    { 4-4 chateau }
    'L8 F6 G2 F2 G2 F2 [5:-U] *f1@5 F4 G3 F3 [6:-U] *f1@6:-1 F4 G2 F2 G2 F2 | [4:bmb] F5 [5:--U] *f2@5 F5 G4 F3 G2 F3',
    '*r2 F4 *h1@8:3 G7 F2 [5:-U] *f1@5 F4 *c2 F5 G3 F3 X',
    '', '',
    { 5-1 neige }
    'F10 [5:qmq] F6 *u3 F6 P2 F4 *t2 F5 G3 F4 *n2:50 F6 [5:bkb] F4 *t3 F6 G2 F3 G2 F6 | P3 F4 *u2 *u4 F6 S3 F2',
    'D3 F6 *t2 *t4 F6 G4 F4 [5:-S-] F6 *c2 F6 [5:bpb] [1:-K] F4 P3! F4 G3 F4 *u3 *u5 F8 Q3 F2 Q4 F4 *r2 *r4 F6',
    'S5 F2 !',
    '',
    { 5-2 coucher de soleil }
    'F10 *m4 F6 [5:qbm] F5 G3 *h1@7:4 >8 G1 F4 *m2 F6 [5:qqq] [1:-k] F4 *c2 *c4 F8 P3 F4 G3 F3 | G2 B5,6 >5 G2',
    '*v1@4:4 >4 G2 F4 [5:bPbb] *m3 F6 *t2 *t4 F6 G4 F4 S3 F2 D3 F4 [5:-l-] *u2 F6 *m3 F6 P2! F4 G3 F4 S5 F2 !',
    '', '',
    { 5-3 nuit dans les arbres }
    'F8 T4,7 G6 T4,5 >4 G2 *w1@3 T5,7 *u2 >5 G3 W3,5 >3 G2 | T4,8 >4 G2 *h1@6:4 >8 G2 T5,6 [3:k] *t2 >5 G2',
    'T3,8 >3 G3 W4,5 [3:oooo] >4 G2 *w2@3 T6,7 *c2 *c4 >6 G2 *v1@4:3 >4 G2 T4,5 [2:p] >4 G2 T5,8 *u3 >5 G2 F4 S4 F2 !',
    '', '',
    { 5-4 chateau }
    'L8 F6 G3 F2 [5:-U] *f1@5:-1 F4 G2 F2 [5:-U] *f1@5 F4 G3 F3 | [4:bmb] F5 G2 F2 G2 F2 [5:--U] *f2@5 F5 G3 F3',
    '*c2 F4 *h1@8:3 G7 F2 [6:-U] *f1@6 F4 G2 F2 G2 F2 *r2 F5 X',
    '', '',
    { 6-1 orage }
    'F10 *c5 [5:qmq] F6 *u3 F6 G3 F3 *c2 F5 P3 F4 *m3 F6 | G2 F2 G3 F5 [5:bKb] F5 *c2 *c4 F6 S4 G2 D4 F4 *n2:60 F6',
    '[5:bpbqb] F6 *t2 *t4 F6 P2! F4 G4 F4 *c3 F6 [5:-S-] F4 *m3 F6 S3 G3 D3 F6 *r2 *r4 F6 S6 F2 !',
    '', '',
    { 6-2 sous la mer }
    'F10 *a4@4 [7:%%] F6 *a3@6 [4:%%%] F6 *a2@2 *a5@7 F6 | [6:oooo] F6 *a3@3 [8:%%] [7:%%] F6 *a4@5 F6 [5:k] F6',
    'G3 F6 *a2@3 *a5@6 F6 [3:%%%] [8:%%%] F6 *a3@5 F8 G4 F6 [6:%%] [7:%%] *a2@2 *a6@4 F8 [4:o-o-o] F6 *a3@6 F6 !',
    '', '',
    { 6-3 automne dans les arbres }
    'F8 T4,7 G6 T5,6 *t2 >5 G2 *h1@7:4 >8 G2 T4,5 >4 | G2 W3,6 >3 G2 T5,8 *c2 >5 G2 *v1@4:4 >4 G2 T4,6 [3:k] >4 G2',
    'T6,7 *m3 >6 G3 T3,5 >3 G2 *w1@3 T5,8 *u2 >5 G2 *h1@6:4 >8 G2 T4,6 [3:p] >4 G2 T5,7 *c3 >5 G2 F4 S4 F2 !',
    '', '',
    { 6-4 chateau }
    'L8 F6 G2 F2 [5:-U] *f1@5 F4 G3 F3 [6:-U] *f1@6:-1 F4 | G2 F2 G2 F2 [4:bmb] F5 [5:--U] *f2@5 F5 G3 F3',
    '*m3 F6 *h1@8:3 G7 F2 [6:-U] *f1@6 F4 [5:-U] *f2@5:-1 F4 G4 F3 *c2 F5 X',
    '', '',
    { 7-1 neige }
    'F10 [5:qmq] F6 *t3 *t5 F6 G3 F4 *u2 F5 P3 F4 *n2:60 F6 | G2 F3 G2 F6 [5:bkb] F5 *u2 *u4 F6 S5 F2 D5 F6',
    '[5:bPbqb] *c3 F6 *t2 *t4 F6 P4! F4 G4 F4 *r2 *r4 F6 S3 G3 D3 F6 [5:-S-] *u3 F6 *m3 F6 S6 F2 !',
    '', '',
    { 7-2 caverne }
    'F8 [5:qm] F5 *r2 *r4 F6 Q3 F2 G3 F3 *c2 F5 | P3$ F4 [5:bbb] F4 *r2 F4 G2 F2 P2< F6 [5:k] *r3 F6 Q4 F2 Q5 F3',
    '*c2 *c4 F6 [4:bpbb] F4 G3 B3,6 >3 G3 F4 *r2 *r4 *r6 F8 [5:-l-] F4 P3! F4 G4 F4 *t2 *t4 F6 S5 F2 !',
    '', '',
    { 7-3 orage dans les arbres }
    'F8 T4,7 G6 W3,5 >3 G2 T5,7 *u2 >5 G2 *w1@3 | *h1@7:4 >8 G2 T4,6 [3:k] >4 G2 W3,5 >3 G2 T5,8 *c2 >5 G3',
    '*v1@4:4 >4 G2 W3,6 [4:ooo] >3 G2 *w2@3 T6,7 *u2 *u4 >6 G3 T3,5 >3 G2 *h1@6:4 >8 G2 T5,8 [4:p] *c3 >5 G2 F4 S4 F2 !',
    '', '',
    { 7-4 chateau }
    'L8 F6 G3 F2 [5:-U] *f1@5 F4 G3 F2 [5:-U] *f1@5:-1 F4 | [4:bmb] F5 G3 F2 G3 F3 [5:--U] *f2@5 F5 *c2 F4',
    '*h1@8:3 G7 F2 [6:-U] *f1@6:-1 F4 G2 F2 G3 F2 [5:-U] *f2@5 F4 *r2 F5 X',
    '', '',
    { 8-1 coucher de soleil }
    'F10 *m4 [5:qmq] F6 *c3 F6 G3 F4 P3! F4 *m3 F6 | G3 F3 [5:bkb] F5 *c2 *u4 F6 S5 G2 D5 F4 *n2:60 F6',
    '[5:bpb] *m3 F6 G4 F4 *c2 *c4 F6 P4! F4 G3 F3 *r2 *r4 F6 [5:-S-] F6 *m2 *m5 F8 S6 F2 !',
    '', '',
    { 8-2 nuit etoilee }
    'F10 [5:qmq] F6 *n2:50 F6 G3 F4 *t2 *t4 F6 | P3! F4 G3 F3 [5:bkb] F5 *c2 F6 S6 F2 D6 F6 *u2 *u4 F6',
    '[5:bbpbb] F4 G4 F4 *m3 F6 P2! F4 P4! F4 *c2 *c4 F6 G3 F3 [5:-l-] *r2 *r4 F6 *n2:40 F6 S6 F2 !',
    '', '',
    { 8-3 orage }
    'F10 *c4 [5:qmq] F6 *m3 F6 G3 F3 *u2 F5 | G2 B4,6 >4 G2 F4 [5:k] *m2 F6 *c2 *c4 F6 G4 F4 *n2:70 F6',
    '[5:bPbqb] *m3 F6 P3! F4 G3 F3 *c2 *c4 *u6 F8 S4 G3 D4 F6 *m2 *m5 F8 [5:-S-] F6 *r2 *r4 F6 S6 F2 !',
    '', '',
    { 8-4 chateau final }
    'L8 F6 G3 F2 [5:-U] *f1@5 F4 G3 F2 [5:-U] *f1@5:-1 F4 G2 F2 | [4:bmb] F5 G3 F3 [5:--U] *f2@5 F5 G4 F3',
    '*c2 F4 *h1@8:3 G7 F2 [6:-U] *f1@6:-1 F4 *m3 F5 G3 F2 [5:-U] *f2@5 F4 *h1@8:3 G7 F3 *r2 F5 X',
    '', '');

{ ==================================================================== }
{ Lorenzo : taille, blessure, mort                                      }
{ ==================================================================== }

Procedure SetSize(S : LongInt);
Var NW, NH : LongInt;
Begin
  If S > 0 Then
  Begin
    NW := LWb * PU;
    If G.Duck <> 0 Then NH := LHs * PU Else NH := LHb * PU;
  End
  Else
  Begin
    NW := LWs * PU; NH := LHs * PU;
    G.Duck := 0;
  End;
  G.LY := G.LY + G.LH - NH;
  G.LX := G.LX + (G.LW - NW) Div 2;
  G.LW := NW; G.LH := NH;
  G.Size := S;
End;

Procedure LorDie(Pit : LongInt);
Begin
  If (G.St <> ST_PLAY) And (G.St <> ST_PIPEUP) Then Exit;
  G.St := ST_DIE; G.T := 0; G.Pit := Pit;
  G.LVX := 0; G.LVY := 0; G.Star := 0; G.Inv := 0;
  Snd(SND_DIE);
  Rumble(RB_DIE);
End;

Procedure LorHurt;
Begin
  If (G.Inv > 0) Or (G.Star > 0) Or (G.St <> ST_PLAY) Then Exit;
  If G.Size > 0 Then
  Begin
    G.Duck := 0;
    SetSize(0);
    G.Inv := 66;
    Snd(SND_HURT);
    Rumble(RB_HURT);
  End
  Else LorDie(0);
End;

{ ==================================================================== }
{ Blocs et objets                                                       }
{ ==================================================================== }

Function ItemAt(C, R : LongInt) : LongInt; Register;
Var I, J : LongInt;
Begin
  J := -1;
  For I := 0 To ItN - 1 Do
    If (ItC[I] = C) And (ItR[I] = R) Then J := I;
  ItemAt := J;
End;

Procedure KillEnt(I, How : LongInt);
Begin
  If How = 0 Then
  Begin
    E[I].St := S_FLAT; E[I].T := 0; E[I].VX := 0; E[I].VY := 0;
  End
  Else
  Begin
    E[I].St := S_SHOT; E[I].T := 0; E[I].VY := -1100;
    If E[I].VX >= 0 Then E[I].VX := 150 Else E[I].VX := -150;
  End;
  Inc(G.Kills);
End;

{ objet qui sort d'un bloc }
Procedure SpawnItem(K, C, R : LongInt);
Var I, EK : LongInt;
Begin
  If K = IT_COIN Then
  Begin
    I := NewEnt(EK_COINPOP, C * TS + 4 * PU, R * TS - 14 * PU, 8 * PU, 14 * PU);
    If I >= 0 Then
    Begin
      E[I].VY := -1250; E[I].St := S_IDLE;
    End;
    GetCoin;
    Exit;
  End;
  Case K Of
    IT_GROW : If G.Size = 0 Then EK := EK_GROW Else EK := EK_POWER;
    IT_STAR : EK := EK_STAR;
    IT_LIFE : EK := EK_LIFE;
    IT_POISON : EK := EK_POISON;
    IT_KEY : EK := EK_KEY;
  Else
    EK := EK_GROW;
  End;
  I := NewEnt(EK, C * TS + PU, R * TS, 14 * PU, 15 * PU);
  If I >= 0 Then
  Begin
    E[I].St := S_RISE; E[I].Y0 := R * TS; E[I].T := 0; E[I].Dir := 1;
  End;
  Snd(SND_SPROUT);
End;

Procedure Debris(C, R : LongInt);
Var K, I : LongInt;
Begin
  For K := 0 To 3 Do
  Begin
    I := NewEnt(EK_DEBRIS, C * TS + (K Mod 2) * 8 * PU, R * TS + (K Div 2) * 8 * PU, 8 * PU, 8 * PU);
    If I >= 0 Then
    Begin
      E[I].St := S_IDLE;
      If (K Mod 2) = 0 Then E[I].VX := -260 Else E[I].VX := 260;
      If K < 2 Then E[I].VY := -1700 Else E[I].VY := -1100;
    End;
  End;
End;

Procedure StartBump(C, R : LongInt);
Begin
  If (G.BmT > 0) And ((G.BmC <> C) Or (G.BmR <> R)) Then TileChg(G.BmC, G.BmR);
  G.BmC := C; G.BmR := R; G.BmT := 8; G.BmTile := TileAt(C, R);
  TileChg(C, R);
End;

{ coup de tete de Lorenzo dans le bloc (C, R) }
Procedure BlockHit(C, R : LongInt);
Var T, J, K, I, Bumped : LongInt;
Begin
  T := TileAt(C, R);
  J := ItemAt(C, R);
  Bumped := 0;
  If (T = T_QBLK) Or (T = T_HIDDEN) Then
  Begin
    If (J >= 0) And (ItLeft[J] > 0) Then K := ItK[J] Else K := IT_COIN;
    If K = IT_MULTI Then
    Begin
      SpawnItem(IT_COIN, C, R);
      Dec(ItLeft[J]);
      If ItLeft[J] <= 0 Then SetTile(C, R, T_USED) Else SetTile(C, R, T_QBLK);
    End
    Else
    Begin
      SpawnItem(K, C, R);
      If J >= 0 Then ItLeft[J] := 0;
      SetTile(C, R, T_USED);
    End;
    StartBump(C, R);
    Bumped := 1;
  End
  Else If T = T_BRICK Then
  Begin
    If (J >= 0) And (ItLeft[J] > 0) Then
    Begin
      K := ItK[J];
      If K = IT_MULTI Then
      Begin
        SpawnItem(IT_COIN, C, R);
        Dec(ItLeft[J]);
        If ItLeft[J] <= 0 Then SetTile(C, R, T_USED);
      End
      Else
      Begin
        SpawnItem(K, C, R);
        ItLeft[J] := 0;
        SetTile(C, R, T_USED);
      End;
      StartBump(C, R);
      Bumped := 1;
    End
    Else If G.Size > 0 Then
    Begin
      SetTile(C, R, T_NONE);
      Debris(C, R);
      G.Score := G.Score + 50;
      Snd(SND_BREAK);
      Rumble(RB_BREAK);
      Bumped := 1;
    End
    Else
    Begin
      StartBump(C, R);
      Snd(SND_BUMP);
      Bumped := 1;
    End;
  End
  Else Snd(SND_BUMP);
  If Bumped = 0 Then Exit;
  { ce qui est pose sur le bloc saute }
  For I := 0 To MaxE - 1 Do
    If (E[I].K <> 0) And Overlap(I, C * TS, R * TS - 4 * PU, (C + 1) * TS, R * TS + PU) Then
    Begin
      If IsEnemy(E[I].K) And (E[I].K <> EK_PLANT) And (E[I].K < EK_BOSS) And (E[I].St <> S_SHOT) And
         (E[I].St <> S_FLAT) Then
      Begin
        KillEnt(I, 1);
        AddPts(100, E[I].X, E[I].Y);
        Snd(SND_KICK);
      End
      Else If ((E[I].K = EK_GROW) Or (E[I].K = EK_LIFE) Or (E[I].K = EK_POISON) Or (E[I].K = EK_STAR)) And
              (E[I].St = S_MOVE) Then
      Begin
        E[I].VY := -1100;
        If E[I].X + E[I].W Div 2 < C * TS + TS Div 2 Then E[I].VX := -ItemSpd Else E[I].VX := ItemSpd;
      End;
    End;
  If TileAt(C, R - 1) = T_COIN Then
  Begin
    SetTile(C, R - 1, T_NONE);
    SpawnItem(IT_COIN, C, R - 1);
  End;
End;

{ ==================================================================== }
{ Personnages                                                           }
{ ==================================================================== }

Function LorCX : LongInt;
Begin
  LorCX := G.LX + G.LW Div 2;
End;

Function OnScreen(I : LongInt) : Boolean; Register;
Begin
  OnScreen := (E[I].X + E[I].W > G.CamX) And (E[I].X < G.CamX + ViewC * TS);
End;

Procedure Gravity(I, Gr, Mx : LongInt); Register;
Begin
  E[I].VY := E[I].VY + Gr;
  If E[I].VY > Mx Then E[I].VY := Mx;
End;

Procedure Reverse(I : LongInt); Register;
Begin
  E[I].VX := -E[I].VX;
  If E[I].VX > 0 Then E[I].Dir := 1 Else If E[I].VX < 0 Then E[I].Dir := -1;
End;

{ hauteur des formes : carapace (boule d'ecailles) }
Function ShellH(K : LongInt) : LongInt; Register;
Begin
  If K = EK_CROC Then ShellH := 12 * PU Else ShellH := 10 * PU;
End;

Function WalkH(K : LongInt) : LongInt; Register;
Begin
  If K = EK_CROC Then WalkH := 14 * PU Else WalkH := 12 * PU;
End;

Procedure ToShell(I : LongInt);
Var NH : LongInt;
Begin
  NH := ShellH(E[I].K);
  E[I].Y := E[I].Y + E[I].H - NH; E[I].H := NH;
  E[I].St := S_SHELL; E[I].VX := 0; E[I].T := 0; E[I].Aux2 := 0;
End;

Procedure Kick(I, D : LongInt);
Begin
  E[I].St := S_SLIDE; E[I].VX := D * ShellSpd; E[I].Imm := 8; E[I].Aux2 := 0; E[I].T := 0;
  Snd(SND_KICK);
End;

Procedure ThrowSpanner(I : LongInt);
Var J, D, Dx : LongInt;
Begin
  If CountK(EK_SPANNER) >= 4 Then Exit;
  J := NewEnt(EK_SPANNER, E[I].X + E[I].W Div 2 - 5 * PU, E[I].Y, 10 * PU, 10 * PU);
  If J < 0 Then Exit;
  Dx := LorCX - E[J].X;
  D := Sgn(Dx);
  If D = 0 Then D := -1;
  E[J].VX := D * Clamp(Abs(Dx) Div 40, 180, 520);
  E[J].VY := -1500; E[J].St := S_IDLE; E[J].Dir := D;
End;

Procedure StepBoss(I : LongInt);
Var D, J, Hi : LongInt;
Begin
  If E[I].St = S_FALL Then
  Begin
    Gravity(I, GravN, MaxFall);
    E[I].Y := E[I].Y + E[I].VY;
    If E[I].Y > (RowsNow + 2) * TS Then ClearEnt(I);
    Exit;
  End;
  If E[I].St = S_SHOT Then
  Begin
    Gravity(I, GravN, MaxFall);
    E[I].Y := E[I].Y + E[I].VY;
    If E[I].Y > (RowsNow + 2) * TS Then ClearEnt(I);
    Exit;
  End;
  Inc(E[I].T); Inc(E[I].A);
  { face a Lorenzo ; va et vient sur le pont }
  If LorCX < E[I].X + E[I].W Div 2 Then E[I].Dir := -1 Else E[I].Dir := 1;
  If E[I].VX = 0 Then E[I].VX := -110;
  If (E[I].X < E[I].X0 - 3 * TS) And (E[I].VX < 0) Then E[I].VX := 110;
  If (E[I].X > E[I].X0 + TS) And (E[I].VX > 0) Then E[I].VX := -110;
  If (E[I].T Mod 47 = 0) And (GRnd(3) = 0) Then E[I].VX := -E[I].VX;
  E[I].X := E[I].X + E[I].VX;
  { saut (pesanteur faible : on passe dessous) }
  E[I].VY := E[I].VY + 40;
  If E[I].VY > 1200 Then E[I].VY := 1200;
  MoveEY(I);
  If (E[I].Gnd <> 0) And (E[I].T Mod 150 = 75) Then E[I].VY := -860;
  { crachats : un haut, un bas }
  If E[I].T Mod E[I].Aux = 0 Then
  Begin
    Inc(E[I].Aux2);
    Hi := E[I].Aux2 Mod 2;
    If E[I].K = EK_BOSS Then J := NewEnt(EK_BUBBLE, E[I].X - 8 * PU, 0, 16 * PU, 8 * PU)
    Else J := NewEnt(EK_STEAM, E[I].X - 8 * PU, 0, 16 * PU, 10 * PU);
    If J >= 0 Then
    Begin
      If Hi = 0 Then E[J].Y := BridgeY * TS - 12 * PU Else E[J].Y := BridgeY * TS - 26 * PU;
      D := E[I].Dir;
      If D > 0 Then E[J].X := E[I].X + E[I].W - 8 * PU;
      E[J].VX := D * 560; E[J].Dir := D; E[J].St := S_IDLE;
      Snd(SND_THROW);
    End;
  End;
End;

Procedure StepEnt(I : LongInt); Register;
Var Hit, D, J, T : LongInt;
Begin
  Case E[I].K Of
    EK_MOLE, EK_CROC, EK_TURT, EK_RAT, EK_BOLT, EK_MECA :
      Case E[I].St Of
        S_WALK :
          Begin
            Gravity(I, GravN, MaxFall);
            If E[I].K = EK_MECA Then
            Begin
              If (E[I].X > E[I].X0 + TS) And (E[I].VX > 0) Then E[I].VX := -E[I].VX;
              If (E[I].X < E[I].X0 - TS) And (E[I].VX < 0) Then E[I].VX := -E[I].VX;
            End;
            MoveEX(I, Hit);
            If Hit <> 0 Then Reverse(I);
            MoveEY(I);
            If (E[I].Gnd <> 0) And ((E[I].K = EK_TURT) Or (E[I].K = EK_RAT) Or (E[I].K = EK_MECA)) And
               Not GroundAhead(I) Then Reverse(I);
            If (E[I].K = EK_RAT) And (E[I].Gnd <> 0) And (GRnd(70) = 0) Then E[I].VY := -900;
            If (E[I].K = EK_BOLT) And (E[I].Gnd <> 0) And (E[I].T Mod 40 = 0) Then
            Begin
              D := Sgn(LorCX - (E[I].X + E[I].W Div 2));
              If D <> 0 Then E[I].VX := D * 150;
            End;
            If E[I].K = EK_MECA Then
            Begin
              If LorCX < E[I].X Then E[I].Dir := -1 Else E[I].Dir := 1;
              If OnScreen(I) And (E[I].T Mod 64 = 20) Then ThrowSpanner(I);
              If OnScreen(I) And (E[I].T Mod 64 = 36) And (GRnd(2) = 0) Then ThrowSpanner(I);
              If (E[I].Gnd <> 0) And (GRnd(140) = 0) Then E[I].VY := -1500;
            End
            Else If E[I].VX > 0 Then E[I].Dir := 1 Else If E[I].VX < 0 Then E[I].Dir := -1;
            Inc(E[I].T); Inc(E[I].A);
            If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
          End;
        S_FLAT :
          Begin
            Inc(E[I].T);
            If E[I].T > 20 Then ClearEnt(I);
          End;
        S_SHOT :
          Begin
            Gravity(I, GravN, MaxFall);
            E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
            If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
          End;
        S_SHELL :
          Begin
            Gravity(I, GravN, MaxFall);
            MoveEY(I);
            Inc(E[I].T);
            If E[I].T > 240 Then
            Begin
              { la boule d'ecailles se rouvre }
              E[I].Y := E[I].Y + E[I].H - WalkH(E[I].K); E[I].H := WalkH(E[I].K);
              E[I].St := S_WALK;
              If LorCX < E[I].X Then E[I].VX := -EnSpd Else E[I].VX := EnSpd;
              E[I].T := 0;
            End;
            If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
          End;
        S_SLIDE :
          Begin
            Gravity(I, GravN, MaxFall);
            MoveEX(I, Hit);
            If Hit <> 0 Then
            Begin
              Reverse(I);
              If OnScreen(I) Then Snd(SND_BUMP);
            End;
            MoveEY(I);
            If E[I].Imm > 0 Then Dec(E[I].Imm);
            Inc(E[I].A);
            If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
          End;
      End;
    EK_BIRD :
      If E[I].St = S_SHOT Then
      Begin
        Gravity(I, GravN, MaxFall);
        E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
        If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
      End
      Else
      Begin
        Inc(E[I].T); Inc(E[I].A);
        E[I].X := E[I].X + E[I].VX;
        E[I].Y := E[I].Y0 + SinA(E[I].T * 2) * (TS + TS Div 2) Div 256;
        E[I].Dir := Sgn(E[I].VX);
      End;
    EK_EEL :
      If E[I].St = S_SHOT Then
      Begin
        Gravity(I, 40, 400);
        E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
        If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
      End
      Else
      Begin
        Inc(E[I].T); Inc(E[I].A);
        E[I].X := E[I].X + E[I].VX;
        E[I].Y := E[I].Y0 + SinA(E[I].T * 3) * (TS * 3 Div 4) Div 256;
        E[I].Dir := Sgn(E[I].VX);
      End;
    EK_PLANT :
      Begin
        Inc(E[I].T);
        Case E[I].St Of
          S_HIDE :
            If (E[I].T > 70) And (Abs(LorCX - (E[I].X + E[I].W Div 2)) > TS * 3 Div 2) Then
            Begin
              E[I].St := S_UP; E[I].T := 0;
            End;
          S_UP :
            Begin
              E[I].Y := E[I].Y - PU;
              If E[I].Y <= E[I].Y0 - E[I].H Then
              Begin
                E[I].Y := E[I].Y0 - E[I].H; E[I].St := S_OUT; E[I].T := 0;
              End;
            End;
          S_OUT :
            If E[I].T > 50 Then
            Begin
              E[I].St := S_DOWN; E[I].T := 0;
            End;
          S_DOWN :
            Begin
              E[I].Y := E[I].Y + PU;
              If E[I].Y >= E[I].Y0 Then
              Begin
                E[I].Y := E[I].Y0; E[I].St := S_HIDE; E[I].T := 0;
              End;
            End;
          S_SHOT : ClearEnt(I);
        End;
        Inc(E[I].A);
      End;
    EK_CLOUDE :
      If E[I].St = S_SHOT Then
      Begin
        Gravity(I, GravN, MaxFall);
        E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
        If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
      End
      Else
      Begin
        Inc(E[I].T); Inc(E[I].A);
        If (E[I].Aux > 0) And (G.LX > E[I].Aux * TS) Then
        Begin
          { s'en va vers le haut a gauche }
          E[I].VX := -400;
          E[I].Y := E[I].Y - 80;
          E[I].X := E[I].X + E[I].VX;
          If E[I].Y < -2 * TS Then ClearEnt(I);
        End
        Else
        Begin
          D := LorCX + G.LVX * 8 - (E[I].X + E[I].W Div 2);
          T := Clamp(D Div 6, -1400, 1400);
          If E[I].VX < T Then E[I].VX := MinI(E[I].VX + 60, T) Else E[I].VX := MaxI(E[I].VX - 60, T);
          E[I].X := E[I].X + E[I].VX;
          If E[I].X < G.CamX - TS Then E[I].X := G.CamX - TS;
          E[I].Dir := Sgn(LorCX - E[I].X);
          If (E[I].T Mod 110 = 60) And (CountK(EK_BOLT) < 3) And OnScreen(I) Then
          Begin
            J := NewEnt(EK_BOLT, E[I].X + 5 * PU, E[I].Y + 6 * PU, 12 * PU, 12 * PU);
            If J >= 0 Then
            Begin
              E[J].VY := -700; E[J].VX := 0; E[J].St := S_WALK; E[J].T := 1;
            End;
          End;
        End;
      End;
    EK_BOSS, EK_BOSS2 : StepBoss(I);
    EK_WRENCH :
      Begin
        Gravity(I, GravN, MaxFall);
        MoveEX(I, Hit);
        If Hit <> 0 Then
        Begin
          E[I].K := EK_PUFF; E[I].T := 0;
          Exit;
        End;
        MoveEY(I);
        If E[I].Gnd <> 0 Then E[I].VY := -WrBounce;
        Inc(E[I].A);
        If (Not OnScreen(I)) Or (E[I].Y > RowsNow * TS) Then ClearEnt(I);
      End;
    EK_SPANNER :
      Begin
        Gravity(I, 150, 1600);
        E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
        Inc(E[I].A);
        If (E[I].Y > RowsNow * TS + TS) Or (E[I].X < G.CamX - 2 * TS) Then ClearEnt(I);
      End;
    EK_BUBBLE, EK_STEAM :
      Begin
        E[I].X := E[I].X + E[I].VX;
        Inc(E[I].A); Inc(E[I].T);
        If (E[I].X < G.CamX - 2 * TS) Or (E[I].X > G.CamX + (ViewC + 2) * TS) Then ClearEnt(I);
      End;
    EK_GROW, EK_LIFE, EK_POISON, EK_STAR, EK_POWER, EK_KEY :
      Case E[I].St Of
        S_RISE :
          Begin
            E[I].Y := E[I].Y - PU;
            Inc(E[I].T);
            If E[I].T >= 15 Then
            Begin
              If (E[I].K = EK_POWER) Or (E[I].K = EK_KEY) Then E[I].St := S_IDLE
              Else
              Begin
                E[I].St := S_MOVE;
                E[I].VX := ItemSpd;
                If E[I].K = EK_STAR Then E[I].VY := -StarJumpV;
              End;
            End;
          End;
        S_MOVE :
          Begin
            If LvKind = K_WATER Then Gravity(I, 60, 500) Else Gravity(I, GravN, MaxFall);
            MoveEX(I, Hit);
            If Hit <> 0 Then E[I].VX := -E[I].VX;
            MoveEY(I);
            If (E[I].K = EK_STAR) And (E[I].Gnd <> 0) Then E[I].VY := -StarJumpV;
            Inc(E[I].A);
            If E[I].Y > RowsNow * TS + 2 * TS Then ClearEnt(I);
          End;
        S_IDLE : Inc(E[I].A);
      End;
    EK_COINPOP :
      Begin
        E[I].VY := E[I].VY + 120;
        E[I].Y := E[I].Y + E[I].VY;
        Inc(E[I].T); Inc(E[I].A);
        If E[I].T >= 22 Then
        Begin
          E[I].K := EK_SCORE; E[I].Aux := 200; E[I].T := 0;
        End;
      End;
    EK_DEBRIS :
      Begin
        Gravity(I, GravN, MaxFall);
        E[I].X := E[I].X + E[I].VX; E[I].Y := E[I].Y + E[I].VY;
        Inc(E[I].A);
        If E[I].Y > RowsNow * TS + TS Then ClearEnt(I);
      End;
    EK_SCORE :
      Begin
        E[I].Y := E[I].Y - 100;
        Inc(E[I].T);
        If E[I].T > 30 Then ClearEnt(I);
      End;
    EK_PUFF :
      Begin
        Inc(E[I].T);
        If E[I].T > 8 Then ClearEnt(I);
      End;
    EK_PLATH :
      Begin
        E[I].DX := E[I].VX;
        E[I].X := E[I].X + E[I].VX;
        If (E[I].X <= E[I].X0) And (E[I].VX < 0) Then E[I].VX := -E[I].VX;
        If (E[I].X >= E[I].X0 + E[I].Aux * TS) And (E[I].VX > 0) Then E[I].VX := -E[I].VX;
        E[I].DY := 0;
      End;
    EK_PLATV :
      Begin
        E[I].DY := E[I].VY;
        E[I].Y := E[I].Y + E[I].VY;
        If (E[I].Y <= E[I].Y0) And (E[I].VY < 0) Then E[I].VY := -E[I].VY;
        If (E[I].Y >= E[I].Y0 + E[I].Aux * TS) And (E[I].VY > 0) Then E[I].VY := -E[I].VY;
        E[I].DX := 0;
      End;
    EK_FIREBAR :
      Begin
        E[I].A := (E[I].A + E[I].Aux) And 1023;
        Inc(E[I].T);
      End;
  End;
End;

{ ==================================================================== }
{ Rencontres : Lorenzo, carapaces, cles lancees                         }
{ ==================================================================== }

Function Stompable(K : LongInt) : Boolean; Register;
Begin
  Stompable := (K = EK_MOLE) Or (K = EK_CROC) Or (K = EK_TURT) Or (K = EK_BIRD) Or (K = EK_RAT) Or
               (K = EK_MECA) Or (K = EK_CLOUDE);
End;

Function StompValue(K : LongInt) : LongInt; Register;
Begin
  If G.Combo >= 10 Then StompValue := -1 Else StompValue := StompPts[G.Combo];
  If (K = EK_MECA) And (G.Combo < 5) Then StompValue := 1000;
End;

Function ShotValue(K : LongInt) : LongInt; Register;
Begin
  Case K Of
    EK_MOLE, EK_RAT : ShotValue := 100;
    EK_MECA : ShotValue := 1000;
    EK_BOSS, EK_BOSS2 : ShotValue := 5000;
  Else
    ShotValue := 200;
  End;
End;

Procedure LorBounce(I : LongInt);
Begin
  G.LY := E[I].Y - G.LH;
  G.LVY := -BounceV;
  If (G.In0 And IB_JUMP) <> 0 Then G.Jumping := 1 Else G.Jumping := 0;
  G.Gnd := 0;
End;

Procedure FirebarHit(I : LongInt);
Var K, Px, Py, R : LongInt;
Begin
  For K := 0 To E[I].Aux2 - 1 Do
  Begin
    R := K * 8 * PU;
    Px := E[I].X0 + CosA(E[I].A Div 4) * (R Div 256);
    Py := E[I].Y0 + SinA(E[I].A Div 4) * (R Div 256);
    If (Px + 3 * PU > G.LX) And (Px - 3 * PU < G.LX + G.LW) And (Py + 3 * PU > G.LY) And (Py - 3 * PU < G.LY + G.LH) Then
      LorHurt;
  End;
End;

Procedure Contacts;
Var I, X1, Y1, X2, Y2, K, P, D : LongInt; Stomp : Boolean;
Begin
  X1 := G.LX + PU; X2 := G.LX + G.LW - PU; Y1 := G.LY + 2 * PU; Y2 := G.LY + G.LH;
  For I := 0 To MaxE - 1 Do
  Begin
    K := E[I].K;
    If (K <> 0) And (G.St = ST_PLAY) Then
    Begin
      If K = EK_FIREBAR Then FirebarHit(I)
      Else If Overlap(I, X1, Y1, X2, Y2) Then
      Begin
        If Stompable(K) Then
        Begin
          If (E[I].St = S_FLAT) Or (E[I].St = S_SHOT) Then Continue;
          Stomp := (G.PreVY > 0) And (G.PrevBot <= E[I].Y + 6 * PU);
          If (G.Star > 0) And (E[I].St <> S_SHELL) Then
          Begin
            KillEnt(I, 1);
            AddPts(ShotValue(K), E[I].X, E[I].Y);
            Snd(SND_KICK);
          End
          Else If E[I].St = S_SHELL Then
          Begin
            If LorCX < E[I].X + E[I].W Div 2 Then D := 1 Else D := -1;
            Kick(I, D);
            AddPts(400, E[I].X, E[I].Y);
            If Stomp Then LorBounce(I);
          End
          Else If (E[I].St = S_SLIDE) And Stomp Then
          Begin
            E[I].St := S_SHELL; E[I].VX := 0; E[I].T := 0;
            AddPts(100, E[I].X, E[I].Y);
            Snd(SND_STOMP);
            LorBounce(I);
          End
          Else If E[I].St = S_SLIDE Then
          Begin
            If E[I].Imm = 0 Then LorHurt;
          End
          Else If Stomp Then
          Begin
            P := StompValue(K);
            AddPts(P, E[I].X, E[I].Y);
            If G.Combo < 10 Then Inc(G.Combo);
            Inc(G.Stomps);
            Case K Of
              EK_MOLE, EK_RAT : KillEnt(I, 0);
              EK_CROC, EK_TURT : ToShell(I);
            Else
              KillEnt(I, 1);
            End;
            Snd(SND_STOMP);
            Rumble(RB_STOMP);
            LorBounce(I);
          End
          Else LorHurt;
        End
        Else If (K = EK_PLANT) Or (K = EK_EEL) Or (K = EK_BOLT) Or (K = EK_SPANNER) Or (K = EK_BUBBLE) Or
                (K = EK_STEAM) Or (K = EK_BOSS) Or (K = EK_BOSS2) Then
        Begin
          If (E[I].St = S_SHOT) Or (E[I].St = S_FALL) Then Continue;
          If K = EK_PLANT Then
          Begin
            If (E[I].St = S_HIDE) Or (Y1 >= E[I].Y0) Then Continue;
          End;
          If (G.Star > 0) And ((K = EK_PLANT) Or (K = EK_EEL) Or (K = EK_BOLT)) Then
          Begin
            KillEnt(I, 1);
            AddPts(ShotValue(K), E[I].X, E[I].Y);
            Snd(SND_KICK);
          End
          Else LorHurt;
        End
        Else If K = EK_GROW Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          If G.Size = 0 Then SetSize(1);
          Inc(G.Grown);
          AddPts(1000, G.LX, G.LY);
          Snd(SND_POWER);
          Rumble(RB_POWER);
        End
        Else If K = EK_POWER Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          If G.Size = 0 Then SetSize(1);
          G.Size := 2;
          Inc(G.Grown);
          AddPts(1000, G.LX, G.LY);
          Snd(SND_POWER);
          Rumble(RB_POWER);
        End
        Else If K = EK_STAR Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          G.Star := 400;
          AddPts(1000, G.LX, G.LY);
          Snd(SND_POWER);
        End
        Else If K = EK_LIFE Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          AddPts(-1, G.LX, G.LY);
        End
        Else If K = EK_POISON Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          Inc(G.Poisoned);
          Snd(SND_POISON);
          G.Inv := 0; G.Star := 0;
          LorDie(0);
        End
        Else If K = EK_KEY Then
        Begin
          If E[I].St = S_RISE Then Continue;
          ClearEnt(I);
          GetKey(G.LX, G.LY);
        End;
      End;
    End;
  End;
End;

{ carapaces qui glissent, cles lancees par Lorenzo, ennemis qui se croisent }
Procedure Hits;
Var I, J, P : LongInt;
Begin
  For I := 0 To MaxE - 1 Do
  Begin
    If ((E[I].K = EK_CROC) Or (E[I].K = EK_TURT)) And (E[I].St = S_SLIDE) Then
    Begin
      For J := 0 To MaxE - 1 Do
        If (J <> I) And IsEnemy(E[J].K) And (E[J].K < EK_BOSS) And (E[J].St <> S_SHOT) And (E[J].St <> S_FLAT) And
           (E[J].St <> S_HIDE) And Overlap(J, E[I].X, E[I].Y, E[I].X + E[I].W, E[I].Y + E[I].H) Then
        Begin
          KillEnt(J, 1);
          If E[I].Aux2 > 6 Then P := -1 Else P := ShellPts[E[I].Aux2];
          AddPts(P, E[J].X, E[J].Y);
          If E[I].Aux2 < 7 Then Inc(E[I].Aux2);
          Snd(SND_KICK);
          If E[J].St = S_SLIDE Then KillEnt(I, 1);
        End;
    End
    Else If E[I].K = EK_WRENCH Then
    Begin
      For J := 0 To MaxE - 1 Do
        If (E[I].K = EK_WRENCH) And IsEnemy(E[J].K) And (E[J].St <> S_SHOT) And (E[J].St <> S_FLAT) And
           (E[J].St <> S_HIDE) And (E[J].St <> S_FALL) And Overlap(J, E[I].X, E[I].Y, E[I].X + E[I].W, E[I].Y + E[I].H) Then
        Begin
          If (E[J].K = EK_BOSS) Or (E[J].K = EK_BOSS2) Then
          Begin
            Dec(E[J].Hp);
            Snd(SND_BOSSHIT);
            If E[J].Hp <= 0 Then
            Begin
              E[J].St := S_SHOT; E[J].VY := -900;
              AddPts(5000, E[J].X, E[J].Y);
              G.BossDone := 1;
            End;
          End
          Else
          Begin
            KillEnt(J, 1);
            AddPts(ShotValue(E[J].K), E[J].X, E[J].Y);
            Snd(SND_KICK);
          End;
          E[I].K := EK_PUFF; E[I].T := 0;
        End;
    End
    Else If (E[I].St = S_WALK) And ((E[I].K = EK_MOLE) Or (E[I].K = EK_CROC) Or (E[I].K = EK_TURT) Or
            (E[I].K = EK_RAT)) Then
    Begin
      For J := I + 1 To MaxE - 1 Do
        If (E[J].St = S_WALK) And ((E[J].K = EK_MOLE) Or (E[J].K = EK_CROC) Or (E[J].K = EK_TURT) Or
           (E[J].K = EK_RAT)) And Overlap(J, E[I].X, E[I].Y, E[I].X + E[I].W, E[I].Y + E[I].H) Then
        Begin
          If (E[I].X < E[J].X) Then
          Begin
            If E[I].VX > 0 Then Reverse(I);
            If E[J].VX < 0 Then Reverse(J);
          End
          Else
          Begin
            If E[I].VX < 0 Then Reverse(I);
            If E[J].VX > 0 Then Reverse(J);
          End;
        End;
    End;
  End;
End;

{ ==================================================================== }
{ Apparition des personnages (quand la camera arrive a leur colonne)    }
{ ==================================================================== }

{ dessus du sol a la colonne C (premiere tuile pleine en descendant depuis R0) }
Function FloorRow(C, R0 : LongInt) : LongInt; Register;
Var R, F, K, A : LongInt;
Begin
  { premiere rangee pleine sous de l'air (un plafond est saute) }
  F := -1; A := 0;
  If R0 < 0 Then R0 := 0;
  For R := R0 To RowsNow - 1 Do
  Begin
    K := KindAt(C, R);
    If (K = TK_SOLID) Or (K = TK_SEMI) Then
    Begin
      If (A <> 0) And (F < 0) Then F := R;
    End
    Else A := 1;
  End;
  FloorRow := F;
End;

{ rangee du bord d'un tuyau ou Lorenzo entre ou d'ou il sort (dans le
  souterrain profond, des poutrelles sont au-dessus du tuyau de sortie) }
Function PipeTopRow(C : LongInt) : LongInt; Register;
Begin
  If G.InRoom = 2 Then PipeTopRow := DeepExitR Else PipeTopRow := FloorRow(C, 0);
End;

Procedure SpawnFrom(J : LongInt);
Var K, C, R, I, W, H, Fr : LongInt;
Begin
  K := SpK[J]; C := SpC[J]; R := SpR[J];
  Case K Of
    EK_MOLE : Begin W := 14; H := 14; End;
    EK_CROC : Begin W := 15; H := 14; End;
    EK_TURT : Begin W := 15; H := 12; End;
    EK_BIRD : Begin W := 14; H := 12; End;
    EK_RAT : Begin W := 14; H := 10; End;
    EK_PLANT : Begin W := 12; H := 22; End;
    EK_EEL : Begin W := 22; H := 8; End;
    EK_MECA : Begin W := 14; H := 22; End;
    EK_CLOUDE : Begin W := 22; H := 14; End;
    EK_BOSS, EK_BOSS2 : Begin W := 30; H := 30; End;
    EK_PLATH, EK_PLATV : Begin W := 48; H := 8; End;
  Else
    Begin W := 14; H := 14; End;
  End;
  I := NewEnt(K, C * TS + (TS - W * PU) Div 2, 0, W * PU, H * PU);
  If I < 0 Then Exit;
  E[I].Sp := J;
  E[I].VX := -EnSpd;
  If R < 0 Then
  Begin
    Fr := FloorRow(C, 0);
    If Fr < 0 Then E[I].Y := 0 Else E[I].Y := Fr * TS - E[I].H;
  End
  Else E[I].Y := R * TS + TS - E[I].H;
  E[I].X0 := E[I].X; E[I].Y0 := E[I].Y;
  Case K Of
    EK_RAT : E[I].VX := -RatSpd;
    EK_BIRD :
      Begin
        E[I].VX := -98; E[I].Y0 := R * TS; E[I].Y := E[I].Y0;
      End;
    EK_EEL :
      Begin
        E[I].VX := -150; E[I].Y0 := R * TS + 4 * PU; E[I].Y := E[I].Y0;
      End;
    EK_PLANT :
      Begin
        E[I].X := C * TS + TS - E[I].W Div 2;
        E[I].Y0 := R * TS; E[I].Y := E[I].Y0; E[I].St := S_HIDE; E[I].T := 40; E[I].VX := 0;
      End;
    EK_MECA : E[I].VX := -98;
    EK_CLOUDE :
      Begin
        E[I].Y := TS - E[I].H Div 2; E[I].VX := 0; E[I].Aux := SpA[J];
        E[I].X := MaxI(E[I].X, G.CamX + (ViewC - 2) * TS);
      End;
    EK_BOSS, EK_BOSS2 :
      Begin
        E[I].Hp := 5; E[I].VX := -110; E[I].Y := BridgeY * TS - E[I].H; E[I].X0 := E[I].X;
        If G.Stage >= NLev - 1 Then E[I].Aux := 55 Else E[I].Aux := 75;
        E[I].T := 20;
      End;
    EK_PLATH :
      Begin
        E[I].X := C * TS; E[I].X0 := E[I].X; E[I].Y := R * TS; E[I].Y0 := E[I].Y; E[I].VX := 197;
        E[I].Aux := SpA[J]; E[I].St := S_IDLE;
      End;
    EK_PLATV :
      Begin
        E[I].X := C * TS; E[I].X0 := E[I].X; E[I].Y := R * TS; E[I].Y0 := E[I].Y; E[I].VY := 160; E[I].VX := 0;
        E[I].Aux := SpA[J]; E[I].St := S_IDLE;
      End;
    EK_FIREBAR :
      Begin
        E[I].X0 := C * TS + TS Div 2; E[I].Y0 := R * TS + TS Div 2;
        E[I].X := E[I].X0 - 3 * TS; E[I].Y := E[I].Y0 - 3 * TS; E[I].W := 6 * TS; E[I].H := 6 * TS;
        If SpA[J] < 0 Then E[I].Aux := -6 Else E[I].Aux := 6;
        E[I].Aux2 := 6; E[I].A := 0; E[I].St := S_IDLE; E[I].VX := 0;
      End;
  End;
End;

Procedure Spawns;
Var J, Lim : LongInt;
Begin
  If G.InRoom <> 0 Then Exit;
  Lim := G.CamX Div TS + ViewC + 1;
  For J := 0 To SpN - 1 Do
    If (SpDone[J] = 0) And (SpC[J] <= Lim) Then
    Begin
      SpDone[J] := 1;
      If SpC[J] >= G.CamX Div TS - 2 Then SpawnFrom(J);
    End;
End;

{ personnages laisses loin derriere : retires }
Procedure Despawn;
Var I : LongInt;
Begin
  For I := 0 To MaxE - 1 Do
    If (E[I].K <> 0) And (E[I].K <> EK_BOSS) And (E[I].K <> EK_BOSS2) And (E[I].K <> EK_SCORE) Then
      If (E[I].X + E[I].W < G.CamX - 3 * TS) Or (E[I].X > G.CamX + (ViewC + 6) * TS) Then ClearEnt(I);
End;

{ ==================================================================== }
{ Lorenzo                                                               }
{ ==================================================================== }

Function HeadHit(C, R : LongInt) : Boolean; Register;
Var K : LongInt;
Begin
  K := KindAt(C, R);
  HeadHit := (K = TK_SOLID) Or (K = TK_HIDDEN);
End;

Procedure LorMoveX;
Var C, R, R1, R2 : LongInt;
Begin
  G.LX := G.LX + G.LVX;
  R1 := MaxI(G.LY, 0) Div TS; R2 := G.LY + G.LH - 1;
  If R2 >= 0 Then
  Begin
    R2 := R2 Div TS;
    If G.LVX > 0 Then
    Begin
      C := (G.LX + G.LW - 1) Div TS;
      For R := R1 To R2 Do
        If KindAt(C, R) = TK_SOLID Then
        Begin
          G.LX := C * TS - G.LW; G.LVX := 0;
        End;
    End
    Else If G.LVX < 0 Then
    Begin
      C := FDiv(G.LX, TS);
      For R := R1 To R2 Do
        If KindAt(C, R) = TK_SOLID Then
        Begin
          G.LX := (C + 1) * TS; G.LVX := 0;
        End;
    End;
  End;
  If G.LX < G.CamX Then
  Begin
    G.LX := G.CamX;
    If G.LVX < 0 Then G.LVX := 0;
  End;
  If G.LX + G.LW > RightLim Then
  Begin
    G.LX := RightLim - G.LW;
    If G.LVX > 0 Then G.LVX := 0;
  End;
End;

Procedure LorMoveY;
Var C, R, K, I, C1, C2, HC, Bot : LongInt; Land, H1, H2 : Boolean;
Begin
  G.LY := G.LY + G.LVY;
  G.Gnd := 0;
  If G.LVY >= 0 Then
  Begin
    Bot := G.LY + G.LH - 1;
    If Bot >= 0 Then
    Begin
      R := Bot Div TS;
      Land := False;
      For C := FDiv(G.LX, TS) To FDiv(G.LX + G.LW - 1, TS) Do
      Begin
        K := KindAt(C, R);
        If (K = TK_SOLID) Or ((K = TK_SEMI) And (G.PrevBot <= R * TS)) Then Land := True;
      End;
      If Land Then
      Begin
        G.LY := R * TS - G.LH; G.LVY := 0; G.Gnd := 1;
      End;
    End;
    { plateformes mobiles }
    If G.Gnd = 0 Then
      For I := 0 To MaxE - 1 Do
        If ((E[I].K = EK_PLATH) Or (E[I].K = EK_PLATV)) And (G.PrevBot <= E[I].Y + MaxI(E[I].DY, 0)) And
           (G.LY + G.LH >= E[I].Y) And (G.LX + G.LW > E[I].X) And (G.LX < E[I].X + E[I].W) Then
        Begin
          G.LY := E[I].Y - G.LH; G.LVY := 0; G.Gnd := 1; G.OnPlat := I;
        End;
  End
  Else If G.LY >= 0 Then
  Begin
    R := G.LY Div TS;
    C1 := FDiv(G.LX, TS); C2 := FDiv(G.LX + G.LW - 1, TS);
    H1 := HeadHit(C1, R);
    H2 := (C2 <> C1) And HeadHit(C2, R);
    If H1 Or H2 Then
    Begin
      HC := -1;
      If H1 And H2 Then HC := FDiv(LorCX, TS)
      Else If H1 Then
      Begin
        If (C2 <> C1) And ((C1 + 1) * TS - G.LX <= 5 * PU) And (KindAt(C1, R) <> TK_HIDDEN) Then
          G.LX := (C1 + 1) * TS
        Else HC := C1;
      End
      Else
      Begin
        If (G.LX + G.LW - C2 * TS <= 5 * PU) And (KindAt(C2, R) <> TK_HIDDEN) Then G.LX := C2 * TS - G.LW
        Else HC := C2;
      End;
      If HC >= 0 Then
      Begin
        G.LY := (R + 1) * TS;
        G.LVY := HeadF;
        G.Jumping := 0;
        BlockHit(HC, R);
      End;
    End;
  End;
End;

{ drapeau attrape : points selon la hauteur }
Procedure GrabFlag;
Var I, H, P : LongInt;
Begin
  G.St := ST_FLAG; G.T := 0; G.LVX := 0; G.LVY := 0; G.Duck := 0;
  If G.Size > 0 Then G.LH := LHb * PU;
  G.LX := PoleC * TS + TS Div 2 - G.LW;
  H := (LvGr - 1) * TS - (G.LY + G.LH);
  If H > 7 * TS Then P := 5000 Else If H > 5 * TS Then P := 2000 Else If H > 3 * TS Then P := 800
  Else If H > TS Then P := 400 Else P := 100;
  AddPts(P, G.LX + G.LW, G.LY);
  G.FlagY := TS + TS Div 4;
  For I := 0 To MaxE - 1 Do
    If IsEnemy(E[I].K) Or (E[I].K = EK_SPANNER) Or (E[I].K = EK_BUBBLE) Then ClearEnt(I);
  Snd(SND_FLAG);
  Rumble(RB_CLEAR);
End;

Procedure PullLever;
Var I : LongInt;
Begin
  G.St := ST_BRIDGE; G.T := 0; G.LVX := 0; G.LVY := 0;
  G.BridgeC := BridgeR;
  For I := 0 To MaxE - 1 Do
    If (E[I].K = EK_BUBBLE) Or (E[I].K = EK_STEAM) Or (E[I].K = EK_FIREBAR) Then ClearEnt(I);
  Snd(SND_BRIDGE);
  Rumble(RB_CLEAR);
End;

{ tuiles touchees : pieces, lave, mat, levier }
Procedure LorTiles;
Var C, R, K : LongInt;
Begin
  For R := MaxI(G.LY, 0) Div TS To MinI(G.LY + G.LH - 1, RowsNow * TS - 1) Div TS Do
    For C := FDiv(G.LX, TS) To FDiv(G.LX + G.LW - 1, TS) Do
    Begin
      If (G.St <> ST_PLAY) Or (G.LY + G.LH - 1 < 0) Then Exit;
      K := KindAt(C, R);
      If K = TK_COIN Then
      Begin
        SetTile(C, R, T_NONE);
        GetCoin;
      End
      Else If K = TK_LAVA Then
      Begin
        If G.LY + G.LH > R * TS + 6 * PU Then LorDie(0);
      End
      Else If K = TK_POLE Then
      Begin
        If (G.LX + G.LW > C * TS + 6 * PU) And (G.LX < C * TS + 10 * PU) Then GrabFlag;
      End
      Else If K = TK_LEVER Then PullLever;
    End;
End;

Procedure LorThrow;
Var I : LongInt;
Begin
  If CountK(EK_WRENCH) >= 2 Then Exit;
  If G.Dir >= 0 Then I := NewEnt(EK_WRENCH, G.LX + G.LW, G.LY + 6 * PU, 8 * PU, 8 * PU)
  Else I := NewEnt(EK_WRENCH, G.LX - 8 * PU, G.LY + 6 * PU, 8 * PU, 8 * PU);
  If I < 0 Then Exit;
  E[I].VX := G.Dir * WrSpd;
  If E[I].VX = 0 Then E[I].VX := WrSpd;
  E[I].VY := 400; E[I].Dir := Sgn(E[I].VX); E[I].St := S_IDLE;
  G.ThrowT := 6;
  Snd(SND_THROW);
End;

Function OnPipe(C : LongInt) : Boolean; Register;
Var R, X : LongInt;
Begin
  OnPipe := False;
  If C < 0 Then Exit;
  R := (G.LY + G.LH) Div TS;
  X := G.LX + G.LW Div 2;
  If ((G.LY + G.LH) Mod TS = 0) And (TileAt(C, R) = T_PTL) And (X >= C * TS + 4 * PU) And
     (X <= C * TS + 2 * TS - 4 * PU) Then OnPipe := True;
End;

Procedure StepLor;
Var D, Acc, Top, Water, JHeld, JPress, RPress, Down, Run : LongInt;
Begin
  If (G.In0 And IB_R) <> 0 Then D := 1 Else D := 0;
  If (G.In0 And IB_L) <> 0 Then D := D - 1;
  If (G.In0 And IB_RUN) <> 0 Then Run := 1 Else Run := 0;
  If (G.In0 And IB_JUMP) <> 0 Then JHeld := 1 Else JHeld := 0;
  If (JHeld <> 0) And ((G.PrevIn And IB_JUMP) = 0) Then JPress := 1 Else JPress := 0;
  If (Run <> 0) And ((G.PrevIn And IB_RUN) = 0) Then RPress := 1 Else RPress := 0;
  If (G.In0 And IB_DOWN) <> 0 Then Down := 1 Else Down := 0;
  If LvKind = K_WATER Then Water := 1 Else Water := 0;
  { plateforme mobile : Lorenzo suit son deplacement }
  If (G.OnPlat >= 0) And ((E[G.OnPlat].K = EK_PLATH) Or (E[G.OnPlat].K = EK_PLATV)) Then
  Begin
    G.LX := G.LX + E[G.OnPlat].DX;
    G.LY := E[G.OnPlat].Y - G.LH;
  End;
  G.OnPlat := -1;
  { tuyau : Bas sur un tuyau qui mene ailleurs }
  If (Down <> 0) And (G.Gnd <> 0) Then
  Begin
    If ((G.InRoom = 0) And OnPipe(SecC)) Or ((G.InRoom <> 0) And OnPipe(ExitC)) Then
    Begin
      G.St := ST_PIPEDN; G.T := 0; G.LVX := 0; G.LVY := 0; G.Duck := 0;
      If G.Size > 0 Then
      Begin
        G.LY := G.LY + G.LH - LHb * PU; G.LH := LHb * PU;
      End;
      If G.InRoom = 0 Then G.PipeC := SecC Else G.PipeC := ExitC;
      Snd(SND_PIPE);
      Exit;
    End;
  End;
  { accroupi (grand Lorenzo) }
  If (G.Size > 0) And (G.Gnd <> 0) And (Down <> 0) And (Water = 0) Then
  Begin
    If G.Duck = 0 Then
    Begin
      G.Duck := 1;
      G.LY := G.LY + G.LH - LHs * PU; G.LH := LHs * PU;
    End;
  End
  Else If (G.Duck <> 0) And ((Down = 0) Or (G.Gnd = 0)) Then
  Begin
    If Not SolidBox(G.LX, G.LY - (LHb - LHs) * PU, G.LX + G.LW - 1, G.LY - 1) Then
    Begin
      G.Duck := 0;
      G.LY := G.LY - (LHb - LHs) * PU; G.LH := LHb * PU;
    End;
  End;
  { horizontal }
  If (D <> 0) And Not ((G.Duck <> 0) And (G.Gnd <> 0)) Then
  Begin
    If Run <> 0 Then
    Begin
      Acc := AccRun; Top := MaxRun;
    End
    Else
    Begin
      Acc := AccWalk; Top := MaxWalk;
    End;
    If Water <> 0 Then
    Begin
      If G.Gnd <> 0 Then Top := UwMaxWalk Else Top := UwMaxSwim;
    End;
    If G.Gnd <> 0 Then
    Begin
      If G.LVX * D < 0 Then
      Begin
        G.LVX := G.LVX + D * (Fric + Acc);
        G.Skid := 1;
      End
      Else If G.LVX * D <= Top Then
      Begin
        G.LVX := G.LVX + D * Acc;
        If G.LVX * D > Top Then G.LVX := D * Top;
        G.Skid := 0;
      End
      Else
      Begin
        { plus vite que permis (Course relachee) : ralentit }
        G.LVX := G.LVX - D * Fric;
        If G.LVX * D < Top Then G.LVX := D * Top;
        G.Skid := 0;
      End;
    End
    Else
    Begin
      If G.LVX * D < 0 Then Acc := Acc * 4 Div 5;
      If Water <> 0 Then
      Begin
        If G.LVX * D < Top Then
        Begin
          G.LVX := G.LVX + D * Acc;
          If G.LVX * D > Top Then G.LVX := D * Top;
        End;
      End
      Else If G.LVX * D < MaxWalk Then
      Begin
        G.LVX := G.LVX + D * Acc;
        If G.LVX * D > MaxWalk Then G.LVX := D * MaxWalk;
      End
      Else If (Run <> 0) And (G.LVX * D < MaxRun) Then
      Begin
        G.LVX := G.LVX + D * Acc;
        If G.LVX * D > MaxRun Then G.LVX := D * MaxRun;
      End;
    End;
    If (G.Gnd <> 0) Or (Water <> 0) Then G.Dir := D;
  End
  Else
  Begin
    G.Skid := 0;
    If G.Gnd <> 0 Then
    Begin
      If G.LVX > 0 Then
      Begin
        If G.LVX > MaxRun Then G.LVX := G.LVX - SupFric Else G.LVX := G.LVX - Fric;
        If G.LVX < MinSpd Then G.LVX := 0;
      End
      Else If G.LVX < 0 Then
      Begin
        If G.LVX < -MaxRun Then G.LVX := G.LVX + SupFric Else G.LVX := G.LVX + Fric;
        If G.LVX > -MinSpd Then G.LVX := 0;
      End;
    End;
  End;
  If G.Dir = 0 Then G.Dir := 1;
  { saut ou brasse }
  If JPress <> 0 Then
  Begin
    If Water <> 0 Then
    Begin
      G.LVY := -UwStroke; G.Jumping := 1;
      Snd(SND_SWIM);
    End
    Else If G.Gnd <> 0 Then
    Begin
      G.LVY := -(JumpF + Abs(G.LVX) * JumpAdd Div MaxRun);
      If G.LVY < -(JumpF + JumpAdd) Then G.LVY := -(JumpF + JumpAdd);
      G.Jumping := 1; G.Gnd := 0;
      If G.Size > 0 Then Snd(SND_JUMPB) Else Snd(SND_JUMP);
    End;
  End;
  If (JHeld = 0) Or (G.LVY >= 0) Then G.Jumping := 0;
  If Water <> 0 Then
  Begin
    G.LVY := G.LVY + UwGrav;
    If G.LVY > UwMaxFall Then G.LVY := UwMaxFall;
  End
  Else
  Begin
    If G.Jumping <> 0 Then G.LVY := G.LVY + GravJ Else G.LVY := G.LVY + GravN;
    If G.LVY > MaxFall Then G.LVY := MaxFall;
  End;
  { cle lancee (Lorenzo mecanicien) }
  If (RPress <> 0) And (G.Size = 2) And (G.Duck = 0) Then LorThrow;
  { deplacement }
  G.PrevBot := G.LY + G.LH; G.PreVY := G.LVY;
  LorMoveX;
  LorMoveY;
  If (Water <> 0) And (G.LY < TS Div 2) Then
  Begin
    G.LY := TS Div 2;
    If G.LVY < 0 Then G.LVY := 0;
  End;
  If G.Gnd <> 0 Then G.Combo := 0;
  LorTiles;
  If G.St <> ST_PLAY Then Exit;
  If (CheckC > 0) And (G.LX > CheckC * TS) And (G.InRoom = 0) Then G.CheckOn := 1;
  If G.LY > RowsNow * TS + TS Then LorDie(1);
  If G.Inv > 0 Then Dec(G.Inv);
  If G.Star > 0 Then Dec(G.Star);
  If G.ThrowT > 0 Then Dec(G.ThrowT);
  If G.Gnd <> 0 Then G.RunF := G.RunF + Abs(G.LVX) + 120;
End;

{ ==================================================================== }
{ Camera et pas de jeu                                                  }
{ ==================================================================== }

Procedure Camera;
Var T, Mx : LongInt;
Begin
  If G.InRoom = 2 Then
  Begin
    { souterrain profond : la camera suit Lorenzo en hauteur (Lorenzo
      reste entre la 4e et la 7e rangee de l'ecran) }
    G.CamX := RoomC0 * TS;
    T := G.CamY;
    If G.LY - T < 4 * TS Then T := G.LY - 4 * TS;
    If G.LY + G.LH - T > 7 * TS Then T := G.LY + G.LH - 7 * TS;
    T := FDiv(T, 128) * 128;
    If T > (DeepH - NR) * TS Then T := (DeepH - NR) * TS;
    If T < 0 Then T := 0;
    G.CamY := T;
    Exit;
  End;
  If G.InRoom <> 0 Then
  Begin
    G.CamX := RoomC0 * TS;
    Exit;
  End;
  T := G.LX - 7 * TS;
  T := FDiv(T, 1024) * 1024;
  If T > G.CamX Then G.CamX := T;
  Mx := (LvW - ViewC) * TS;
  If G.CamX > Mx Then G.CamX := Mx;
  If G.CamX < 0 Then G.CamX := 0;
End;

{ position de depart (debut du niveau ou point de controle) }
Procedure PlaceLor(C : LongInt);
Var Fr : LongInt;
Begin
  G.LX := C * TS + (TS - G.LW) Div 2;
  Fr := FloorRow(C, 1);
  If LvKind = K_WATER Then G.LY := 4 * TS
  Else If Fr < 0 Then G.LY := 2 * TS
  Else G.LY := Fr * TS - G.LH;
  G.LVX := 0; G.LVY := 0; G.Gnd := 0;
End;

Procedure LeavePipe;
Var I, Fr : LongInt;
Begin
  For I := 0 To MaxE - 1 Do
    If (E[I].K <> EK_PLATH) And (E[I].K <> EK_PLATV) Then ClearEnt(I);
  G.CamY := 0;
  If (G.InRoom = 0) And (LvDeep <> 0) Then
  Begin
    { vers le souterrain profond : Lorenzo sort du tuyau suspendu au
      plafond (colonnes 13 et 14) et tombe sur la premiere poutrelle }
    G.InRoom := 2;
    G.CamX := RoomC0 * TS;
    G.LX := (RoomC0 + 14) * TS - G.LW Div 2; G.LY := 3 * TS;
    G.LVX := 0; G.LVY := 0; G.Gnd := 0; G.St := ST_PLAY;
    Exit;
  End;
  If G.InRoom = 0 Then
  Begin
    { vers la salle secrete : Lorenzo tombe du plafond }
    G.InRoom := 1;
    G.CamX := RoomC0 * TS;
    G.LX := (RoomC0 + 2) * TS + PU; G.LY := TS;
    G.LVX := 0; G.LVY := 0; G.St := ST_PLAY;
    Exit;
  End;
  { retour dans le niveau : Lorenzo sort du tuyau RetC }
  G.InRoom := 0;
  G.CamX := FDiv((RetC - 4) * TS, 1024) * 1024;
  If G.CamX > (LvW - ViewC) * TS Then G.CamX := (LvW - ViewC) * TS;
  If G.CamX < 0 Then G.CamX := 0;
  For I := 0 To SpN - 1 Do
    If SpC[I] < RetC - 2 Then SpDone[I] := 1;
  Fr := FloorRow(RetC, 0);
  G.LX := RetC * TS + TS - G.LW Div 2;
  G.LY := Fr * TS;
  G.PipeC := RetC;
  G.St := ST_PIPEUP; G.T := 0;
  Snd(SND_PIPE);
End;

Procedure StepWorld;
Var I : LongInt;
Begin
  Spawns;
  { plateformes d'abord (Lorenzo suit leur deplacement) }
  For I := 0 To MaxE - 1 Do
    If (E[I].K = EK_PLATH) Or (E[I].K = EK_PLATV) Then StepEnt(I);
  StepLor;
  Camera;
  For I := 0 To MaxE - 1 Do
    If (E[I].K <> 0) And (E[I].K <> EK_PLATH) And (E[I].K <> EK_PLATV) Then StepEnt(I);
  Hits;
  Contacts;
  Despawn;
End;

Procedure SimStep;
Var I, Fr : LongInt;
Begin
  Inc(G.Steps);
  If G.BmT > 0 Then
  Begin
    Dec(G.BmT);
    If G.BmT = 0 Then TileChg(G.BmC, G.BmR);
  End;
  Case G.St Of
    ST_PLAY :
      Begin
        StepWorld;
        { le temps est arrete dans le souterrain profond (aucun danger) }
        If (G.St = ST_PLAY) And (G.InRoom <> 2) Then
        Begin
          Inc(G.TimeT);
          If G.TimeT >= 12 Then
          Begin
            G.TimeT := 0;
            Dec(G.Time);
            If G.Time = 100 Then Snd(SND_HURRY);
            If G.Time <= 0 Then
            Begin
              G.Time := 0;
              LorDie(0);
            End;
          End;
        End;
        Inc(G.Anim);
      End;
    ST_DIE :
      Begin
        Inc(G.T);
        If G.Pit = 0 Then
        Begin
          If G.T = 24 Then G.LVY := -1800;
          If G.T > 24 Then
          Begin
            G.LVY := G.LVY + GravN;
            If G.LVY > MaxFall Then G.LVY := MaxFall;
            G.LY := G.LY + G.LVY;
          End;
        End;
        If G.T > 110 Then
        Begin
          G.Out := OUT_DEAD; G.St := ST_END;
        End;
      End;
    ST_FLAG :
      Begin
        Inc(G.T);
        If G.LY + G.LH < (LvGr - 1) * TS Then G.LY := MinI(G.LY + 5 * PU, (LvGr - 1) * TS - G.LH);
        If G.FlagY < (LvGr - 2) * TS Then G.FlagY := MinI(G.FlagY + 5 * PU, (LvGr - 2) * TS);
        If (G.T > 12) And (G.LY + G.LH >= (LvGr - 1) * TS) And (G.FlagY >= (LvGr - 2) * TS) Then
        Begin
          G.St := ST_WALKIN; G.T := 0; G.Dir := 1;
          G.LX := PoleC * TS + TS Div 2;
        End;
        Inc(G.Anim);
      End;
    ST_WALKIN :
      Begin
        Inc(G.T);
        G.LVX := MaxWalk Div 2;
        G.LVY := G.LVY + GravN;
        If G.LVY > MaxFall Then G.LVY := MaxFall;
        G.PrevBot := G.LY + G.LH;
        LorMoveX; LorMoveY;
        G.RunF := G.RunF + Abs(G.LVX) + 120;
        If G.LX + G.LW Div 2 >= DoorC * TS + TS Div 2 Then
        Begin
          G.Hidden := 1; G.St := ST_TALLY; G.T := 0; G.LVX := 0;
        End;
        Inc(G.Anim);
      End;
    ST_TALLY :
      Begin
        If G.Time > 0 Then
        Begin
          G.Time := G.Time - 2;
          G.Score := G.Score + 100;
          If G.Time < 0 Then
          Begin
            G.Score := G.Score - 50;
            G.Time := 0;
          End;
          If G.Steps Mod 3 = 0 Then Snd(SND_TICK);
        End
        Else
        Begin
          Inc(G.T);
          If G.T = 2 Then Snd(SND_CLEAR);
          If G.T > 50 Then
          Begin
            G.Out := OUT_DONE; G.St := ST_END;
          End;
        End;
      End;
    ST_BRIDGE :
      Begin
        Inc(G.T);
        If (G.T Mod 3 = 0) And (G.BridgeC >= BridgeL) Then
        Begin
          SetTile(G.BridgeC, BridgeY, T_NONE);
          Dec(G.BridgeC);
        End;
        For I := 0 To MaxE - 1 Do
          If ((E[I].K = EK_BOSS) Or (E[I].K = EK_BOSS2)) And (E[I].St <> S_FALL) And (E[I].St <> S_SHOT) Then
          Begin
            If (G.BridgeC + 1) * TS <= E[I].X + E[I].W Div 2 Then
            Begin
              E[I].St := S_FALL; E[I].VY := 0;
              Snd(SND_BOSSFALL);
            End;
          End;
        For I := 0 To MaxE - 1 Do
          If (E[I].K = EK_BOSS) Or (E[I].K = EK_BOSS2) Or (E[I].K = EK_DEBRIS) Or (E[I].K = EK_SCORE) Then StepEnt(I);
        If (G.BridgeC < BridgeL) And (G.T > (BridgeR - BridgeL) * 3 + 70) Then
        Begin
          G.St := ST_TALLY; G.T := 0;
        End;
        Inc(G.Anim);
      End;
    ST_PIPEDN :
      Begin
        Inc(G.T);
        G.LY := G.LY + PU;
        If G.T >= 32 Then LeavePipe;
      End;
    ST_PIPEUP :
      Begin
        Inc(G.T);
        G.LY := G.LY - PU;
        Fr := FloorRow(G.PipeC, 0);
        If G.LY + G.LH <= Fr * TS Then
        Begin
          G.LY := Fr * TS - G.LH; G.St := ST_PLAY; G.Gnd := 1;
        End;
      End;
  End;
  G.PrevIn := G.In0;
End;

{ ==================================================================== }
{ Construction des niveaux a partir de leur recette                     }
{ ==================================================================== }

Const
  { decor (plan du fond) : grands objets decoupes en tuiles }
  D_HILL = 1;        { colline 5 x 3 : 1..15 }
  D_HILLS = 16;      { petite colline 3 x 2 : 16..21 }
  D_BUSH = 22;       { buisson 3 x 1 : 22..24 }
  D_CLOUD = 25;      { nuage 3 x 2 : 25..30 }
  D_TRUNK = 31; D_FENCE = 32; D_STAR = 33; D_STAR2 = 34;
  D_CASTLE = 35;     { petit chateau 5 x 5 : 35..59 }
  D_CWALL = 60; D_WINDOW = 61; D_TORCH = 62; D_CHAIN = 63;
  D_PIPEH = 64; D_PIPEV = 65; D_PIPEJ = 66;
  D_WEED = 67;       { algue 1 x 2 : 67..68 }
  D_STALAC = 69; D_CRYSTAL = 70;
  D_PINE = 71;       { sapin enneige 1 x 3 : 71..73 }
  D_TREE = 74;       { arbre d'automne 2 x 3 : 74..79 }
  D_MOON = 80;       { lune 2 x 2 : 80..83 }
  D_LAMP = 84;       { reverbere 1 x 3 : 84..86 }
  D_SNOWMAN = 87;    { bonhomme de neige 1 x 2 : 87..88 }
  D_GRATE = 89; D_ROCKBG = 90; D_BUBBLES = 91;
  NDec = 92;

Var
  BSeed, BCur : LongInt;
  BTok : String;

Function BRnd(N : LongInt) : LongInt; Register;
Begin
  BSeed := (BSeed * 1103515245 + 12345) And $7FFFFFFF;
  BRnd := (BSeed Shr 8) Mod N;
End;

Procedure PutFg(C, R, T : LongInt); Register;
Begin
  If (C >= 0) And (C < MaxCol) And (R >= 0) And (R < DeepH) Then Fg[R * MaxCol + C] := T;
End;

Procedure PutBk(C, R, T : LongInt); Register;
Begin
  If (C >= 0) And (C < MaxCol) And (R >= 0) And (R < DeepH) Then Bk[R * MaxCol + C] := T;
End;

Function GetFg(C, R : LongInt) : LongInt; Register;
Begin
  If (C >= 0) And (C < MaxCol) And (R >= 0) And (R < DeepH) Then GetFg := Fg[R * MaxCol + C] Else GetFg := 0;
End;

Function GetBk(C, R : LongInt) : LongInt; Register;
Begin
  If (C >= 0) And (C < MaxCol) And (R >= 0) And (R < DeepH) Then GetBk := Bk[R * MaxCol + C] Else GetBk := 0;
End;

Procedure AddItem(C, R, K, N : LongInt);
Begin
  If ItN >= 96 Then Exit;
  ItC[ItN] := C; ItR[ItN] := R; ItK[ItN] := K; ItLeft[ItN] := N;
  Inc(ItN);
End;

Procedure AddSpawn(C, R, K, A : LongInt);
Begin
  If SpN >= 160 Then Exit;
  SpC[SpN] := C; SpR[SpN] := R; SpK[SpN] := K; SpA[SpN] := A; SpDone[SpN] := 0;
  Inc(SpN);
End;

{ colonne de sol (de la rangee LvGr jusqu'en bas) }
Procedure Ground(C : LongInt);
Var R : LongInt;
Begin
  For R := LvGr To NR - 1 Do
    If R = LvGr Then PutFg(C, R, T_GTOP) Else PutFg(C, R, T_GFILL);
End;

Procedure LavaCol(C : LongInt);
Begin
  PutFg(C, NR - 2, T_LAVAT); PutFg(C, NR - 1, T_LAVA);
End;

Procedure Pipe(C, H : LongInt; Flag : Char);
Var R, Top : LongInt;
Begin
  Ground(C); Ground(C + 1);
  Top := LvGr - H;
  PutFg(C, Top, T_PTL); PutFg(C + 1, Top, T_PTR);
  For R := Top + 1 To LvGr - 1 Do
  Begin
    PutFg(C, R, T_PBL); PutFg(C + 1, R, T_PBR);
  End;
  Case Flag Of
    '!' : AddSpawn(C, Top, EK_PLANT, 0);
    '$' : SecC := C;
    '&' :
      Begin
        SecC := C; LvDeep := 1;
      End;
    '<' : RetC := C;
  End;
End;

{ motif de blocs : rangee R, a partir de la colonne C }
Procedure Pattern(R, C : LongInt; S : String);
Var I, X : LongInt; Ch : Char;
Begin
  For I := 1 To Length(S) Do
  Begin
    X := C + I - 1;
    Ch := S[I];
    Case Ch Of
      'b' : PutFg(X, R, T_BRICK);
      'c' : Begin PutFg(X, R, T_BRICK); AddItem(X, R, IT_MULTI, 10); End;
      'q' : PutFg(X, R, T_QBLK);
      'm' : Begin PutFg(X, R, T_QBLK); AddItem(X, R, IT_GROW, 1); End;
      'S' : Begin PutFg(X, R, T_QBLK); AddItem(X, R, IT_STAR, 1); End;
      's' : Begin PutFg(X, R, T_BRICK); AddItem(X, R, IT_STAR, 1); End;
      'n' : Begin PutFg(X, R, T_BRICK); AddItem(X, R, IT_GROW, 1); End;
      'u' : Begin PutFg(X, R, T_HIDDEN); AddItem(X, R, IT_LIFE, 1); End;
      'h' : PutFg(X, R, T_HIDDEN);
      'l' : Begin PutFg(X, R, T_QBLK); AddItem(X, R, IT_LIFE, 1); End;
      'p' : Begin PutFg(X, R, T_QBLK); AddItem(X, R, IT_POISON, 1); End;
      'P' : Begin PutFg(X, R, T_BRICK); AddItem(X, R, IT_POISON, 1); End;
      'k' : Begin PutFg(X, R, T_QBLK); AddItem(X, R, IT_KEY, 1); End;
      'K' : Begin PutFg(X, R, T_BRICK); AddItem(X, R, IT_KEY, 1); End;
      'H' : Begin PutFg(X, R, T_HIDDEN); AddItem(X, R, IT_KEY, 1); End;
      '#' : PutFg(X, R, T_HARD);
      'o' : PutFg(X, R, T_COIN);
      '=' : PutFg(X, R, T_CLOUD);
      '%' : PutFg(X, R, T_CORAL);
      'U' : PutFg(X, R, T_USED);
      'g' : PutFg(X, R, T_GIRDER);
      'w' : PutFg(X, R, T_BRIDGE);
      'x' : PutFg(X, R, T_STONE);
      'G' : PutFg(X, R, T_GFILL);
      'T' : PutFg(X, R, T_GTOP);
    End;
  End;
End;

{ nombre en tete de BTok a partir de la position P }
Function TokNum(Var P : LongInt) : LongInt;
Var V, Neg : LongInt;
Begin
  V := 0; Neg := 0;
  If (P <= Length(BTok)) And (BTok[P] = '-') Then
  Begin
    Neg := 1; Inc(P);
  End;
  While (P <= Length(BTok)) And (BTok[P] >= '0') And (BTok[P] <= '9') Do
  Begin
    V := V * 10 + Ord(BTok[P]) - 48;
    Inc(P);
  End;
  If Neg <> 0 Then V := -V;
  TokNum := V;
End;

Function EnemyOf(Ch : Char) : LongInt;
Begin
  Case Ch Of
    't' : EnemyOf := EK_MOLE;
    'c' : EnemyOf := EK_CROC;
    'u' : EnemyOf := EK_TURT;
    'w' : EnemyOf := EK_BIRD;
    'r' : EnemyOf := EK_RAT;
    'd' : EnemyOf := EK_PLANT;
    'a' : EnemyOf := EK_EEL;
    'm' : EnemyOf := EK_MECA;
    'n' : EnemyOf := EK_CLOUDE;
    'h' : EnemyOf := EK_PLATH;
    'v' : EnemyOf := EK_PLATV;
    'f' : EnemyOf := EK_FIREBAR;
  Else
    EnemyOf := 0;
  End;
End;

{ fin d'un niveau en plein air : mat, drapeau, petit chateau }
Procedure FinishFlag;
Var C, R, K : LongInt;
Begin
  For K := 0 To 2 Do Ground(BCur + K);
  PoleC := BCur + 2;
  For K := 3 To 16 Do Ground(BCur + K);
  PutFg(PoleC, LvGr - 1, T_HARD);
  For R := 1 To LvGr - 2 Do PutFg(PoleC, R, T_POLE);
  PutFg(PoleC, 0, T_POLETOP);
  { petit chateau (decor) }
  For R := 0 To 4 Do
    For C := 0 To 4 Do PutBk(PoleC + 5 + C, LvGr - 5 + R, D_CASTLE + R * 5 + C);
  DoorC := PoleC + 7;
  LvW := PoleC + 15;
  BCur := LvW;
End;

{ fin d'un chateau : pont au-dessus de la lave, monstre, levier }
Procedure FinishCastle;
Var C, K : LongInt;
Begin
  For K := 0 To 1 Do Ground(BCur + K);
  BCur := BCur + 2;
  BridgeL := BCur; BridgeR := BCur + 12; BridgeY := LvGr;
  For C := BridgeL To BridgeR Do
  Begin
    PutFg(C, NR - 1, T_LAVAT);
    PutFg(C, BridgeY, T_BRIDGE);
  End;
  PutBk(BridgeR, BridgeY - 1, D_CHAIN);
  If LvBoss = 2 Then AddSpawn(BridgeL + 8, BridgeY - 1, EK_BOSS2, 0) Else AddSpawn(BridgeL + 8, BridgeY - 1, EK_BOSS, 0);
  BCur := BridgeR + 1;
  For K := 0 To 7 Do Ground(BCur + K);
  LeverC := BCur;
  PutFg(LeverC, LvGr - 1, T_LEVER);
  For K := 0 To LvGr - 1 Do PutFg(BCur + 7, K, T_STONE);
  LvW := BCur + 8;
  BCur := LvW;
End;

{ salle secrete (pieces), apres la fin du niveau }
Procedure BuildRoom;
Var C, R : LongInt;
Begin
  RoomC0 := LvW + 1;
  For C := RoomC0 To RoomC0 + ViewC - 1 Do
  Begin
    PutFg(C, 0, T_CEIL);
    PutFg(C, 9, T_GTOP); PutFg(C, 10, T_GFILL);
  End;
  For R := 0 To NR - 1 Do
  Begin
    PutFg(RoomC0, R, T_CEIL); PutFg(RoomC0 + ViewC - 1, R, T_CEIL);
  End;
  For C := RoomC0 + 3 To RoomC0 + 11 Do
  Begin
    PutFg(C, 4, T_COIN); PutFg(C, 6, T_COIN);
    If (C Mod 2) = 0 Then PutFg(C, 8, T_COIN);
  End;
  For C := RoomC0 + 3 To RoomC0 + 11 Do PutFg(C, 7, T_BRICK);
  ExitC := RoomC0 + 14;
  PutFg(ExitC, 7, T_PTL); PutFg(ExitC + 1, 7, T_PTR);
  PutFg(ExitC, 8, T_PBL); PutFg(ExitC + 1, 8, T_PBR);
End;

{ souterrain profond du monde 1-1 (premier tuyau -> deuxieme tuyau) :
  18 colonnes sur 44 rangees (4 ecrans de haut), apres la fin du niveau.
  Onze poutrelles en zigzag (rangees 6, 9, ..., 36 ; une sur deux laisse
  un passage a gauche, l'autre a droite) ; on descend par les passages et
  on remonte en sautant a travers les poutrelles (traversables par
  dessous). Pieces au-dessus de chaque poutrelle, blocs dans les
  poutrelles (coup de tete depuis la poutrelle du dessous), tresor de
  pieces au fond, tuyau de sortie en bas a droite. Aucun ennemi, aucun
  trou, aucune lave ; le temps y est arrete. }
Procedure BuildDeep;
Var C, R, J, X, X1, X2, R0 : LongInt;
Begin
  RoomC0 := LvW + 1;
  { murs et plafond de roche, sol }
  For R := 0 To DeepH - 1 Do
  Begin
    PutFg(RoomC0, R, T_STONE); PutFg(RoomC0 + ViewC - 1, R, T_STONE);
  End;
  For C := RoomC0 To RoomC0 + ViewC - 1 Do PutFg(C, 0, T_STONE);
  For C := RoomC0 + 1 To RoomC0 + ViewC - 2 Do
  Begin
    PutFg(C, DeepH - 2, T_GTOP); PutFg(C, DeepH - 1, T_GFILL);
  End;
  { tuyau d'arrivee suspendu au plafond }
  PutFg(RoomC0 + 13, 1, T_PBL); PutFg(RoomC0 + 14, 1, T_PBR);
  PutFg(RoomC0 + 13, 2, T_PTL); PutFg(RoomC0 + 14, 2, T_PTR);
  { poutrelles et pieces }
  For J := 0 To 10 Do
  Begin
    R0 := 6 + J * 3;
    If (J Mod 2) = 0 Then
    Begin
      X1 := 5; X2 := 16;
    End
    Else
    Begin
      X1 := 1; X2 := 12;
    End;
    For X := X1 To X2 Do PutFg(RoomC0 + X, R0, T_GIRDER);
    For X := X1 + 1 To X2 - 1 Do
    Begin
      PutFg(RoomC0 + X, R0 - 1, T_COIN);
      If ((X + J) Mod 2) = 0 Then PutFg(RoomC0 + X, R0 - 2, T_COIN);
    End;
    { cristaux aux deux bouts de la poutrelle }
    PutBk(RoomC0 + X1, R0 - 1, D_CRYSTAL); PutBk(RoomC0 + X2, R0 - 1, D_CRYSTAL);
  End;
  { marche pour remonter du sol, tresor du fond }
  For X := 6 To 9 Do PutFg(RoomC0 + X, DeepH - 5, T_GIRDER);
  For X := 1 To 12 Do
  Begin
    PutFg(RoomC0 + X, DeepH - 4, T_COIN); PutFg(RoomC0 + X, DeepH - 3, T_COIN);
  End;
  { blocs : champignon dore, pieces multiples, vie, cles de plombier, etoile }
  Pattern(9, RoomC0 + 8, 'm');
  Pattern(12, RoomC0 + 10, 'c');
  Pattern(15, RoomC0 + 6, 'qqq');
  Pattern(18, RoomC0 + 9, 'l');
  Pattern(21, RoomC0 + 7, 'k');
  Pattern(24, RoomC0 + 11, 'S');
  Pattern(27, RoomC0 + 6, 'cq');
  Pattern(30, RoomC0 + 10, 'K');
  Pattern(33, RoomC0 + 8, 'qqq');
  Pattern(36, RoomC0 + 6, 'c-k');
  Pattern(DeepH - 6, RoomC0 + 12, 'u');
  { tuyau de sortie }
  ExitC := RoomC0 + 14;
  PutFg(ExitC, DeepExitR, T_PTL); PutFg(ExitC + 1, DeepExitR, T_PTR);
  PutFg(ExitC, DeepExitR + 1, T_PBL); PutFg(ExitC + 1, DeepExitR + 1, T_PBR);
  { decor : stalactites sous le plafond et sous les poutrelles, roches du fond }
  BSeed := 4242;
  For X := 1 To ViewC - 2 Do
  Begin
    If (GetFg(RoomC0 + X, 1) = 0) And (BRnd(3) = 0) Then PutBk(RoomC0 + X, 1, D_STALAC);
    For R := 3 To DeepH - 3 Do
      If (GetFg(RoomC0 + X, R) = 0) And (GetBk(RoomC0 + X, R) = 0) Then
      Begin
        If (GetFg(RoomC0 + X, R - 1) = T_GIRDER) And (BRnd(4) = 0) Then PutBk(RoomC0 + X, R, D_STALAC)
        Else If BRnd(9) = 0 Then PutBk(RoomC0 + X, R, D_ROCKBG);
      End;
  End;
  PutBk(RoomC0 + 13, DeepH - 3, D_CRYSTAL); PutBk(RoomC0 + 16, DeepH - 3, D_CRYSTAL);
End;

{ un element de la recette }
Procedure DoToken;
Var Ch : Char; P, N, R, K, C, A, Off : LongInt; S : String;
Begin
  If BTok = '' Then Exit;
  Ch := BTok[1];
  P := 2;
  Case Ch Of
    'F' :
      Begin
        N := TokNum(P);
        For K := 0 To N - 1 Do Ground(BCur + K);
        BCur := BCur + N;
      End;
    'G' :
      Begin
        N := TokNum(P);
        If LvKind = K_CASTLE Then
          For K := 0 To N - 1 Do LavaCol(BCur + K);
        BCur := BCur + N;
      End;
    'L' : LvGr := Clamp(TokNum(P), 3, 10);
    'P' :
      Begin
        N := TokNum(P);
        If P <= Length(BTok) Then Pipe(BCur, N, BTok[P]) Else Pipe(BCur, N, ' ');
        BCur := BCur + 2;
      End;
    'S', 'D' :
      Begin
        N := TokNum(P);
        For K := 1 To N Do
        Begin
          Ground(BCur);
          If Ch = 'S' Then A := K Else A := N + 1 - K;
          For R := LvGr - A To LvGr - 1 Do PutFg(BCur, R, T_HARD);
          Inc(BCur);
        End;
      End;
    'Q' :
      Begin
        N := TokNum(P);
        Ground(BCur);
        For R := LvGr - N To LvGr - 1 Do PutFg(BCur, R, T_HARD);
        Inc(BCur);
      End;
    'T', 'W', 'B' :
      Begin
        N := TokNum(P);
        If (P <= Length(BTok)) And (BTok[P] = ',') Then Inc(P);
        R := TokNum(P);
        For K := 0 To N - 1 Do
        Begin
          If Ch = 'W' Then PutFg(BCur + K, R, T_CLOUD)
          Else If Ch = 'B' Then PutFg(BCur + K, R, T_GIRDER)
          Else If K = 0 Then PutFg(BCur + K, R, T_TREEL)
          Else If K = N - 1 Then PutFg(BCur + K, R, T_TREER)
          Else PutFg(BCur + K, R, T_TREEM);
        End;
        If Ch = 'T' Then
          For K := R + 1 To NR - 1 Do
            If GetFg(BCur + N Div 2, K) = 0 Then PutBk(BCur + N Div 2, K, D_TRUNK);
      End;
    '[' :
      Begin
        R := TokNum(P);
        If (P <= Length(BTok)) And (BTok[P] = ':') Then Inc(P);
        S := Copy(BTok, P, 255);
        If (S <> '') And (S[Length(S)] = ']') Then S := Copy(S, 1, Length(S) - 1);
        Pattern(R, BCur, S);
      End;
    '*' :
      Begin
        If Length(BTok) < 2 Then Exit;
        K := EnemyOf(BTok[2]);
        P := 3;
        Off := TokNum(P);
        R := -1; A := 0;
        If (P <= Length(BTok)) And (BTok[P] = '@') Then
        Begin
          Inc(P);
          R := TokNum(P);
        End;
        If (P <= Length(BTok)) And (BTok[P] = ':') Then
        Begin
          Inc(P);
          A := TokNum(P);
        End;
        If K = EK_CLOUDE Then A := BCur + Off + A;
        If K <> 0 Then AddSpawn(BCur + Off, R, K, A) Else LvErr := 1;
      End;
    '|' : CheckC := BCur;
    '!' : FinishFlag;
    'X' : FinishCastle;
    '>' :
      Begin
        N := TokNum(P);
        BCur := BCur + N;
      End;
  Else
    LvErr := 1;
  End;
  If BCur > MaxCol - ViewC - 4 Then
  Begin
    LvErr := 2;
    BCur := MaxCol - ViewC - 4;
  End;
End;

Procedure ParseRecipe(S : String);
Var I : LongInt;
Begin
  BTok := '';
  For I := 1 To Length(S) + 1 Do
    If (I > Length(S)) Or (S[I] = ' ') Then
    Begin
      DoToken;
      BTok := '';
    End
    Else BTok := BTok + S[I];
End;

{ ---- decor automatique selon le theme ---- }

Function FreeRect(C, R, W, H : LongInt) : Boolean;
Var X, Y : LongInt; B : Boolean;
Begin
  B := True;
  For X := C To C + W - 1 Do
    For Y := R To R + H - 1 Do
      If (Y < 0) Or (Y >= NR) Or (X < 0) Or (X >= LvW) Or (GetFg(X, Y) <> 0) Or (GetBk(X, Y) <> 0) Then B := False;
  FreeRect := B;
End;

{ sol a la colonne C, a la rangee R (dessus) }
Function GroundTop(C : LongInt) : LongInt;
Var R, F : LongInt;
Begin
  F := -1;
  For R := NR - 1 DownTo 1 Do
    If (GetFg(C, R) = T_GTOP) And (GetFg(C, R - 1) = 0) Then F := R;
  GroundTop := F;
End;

Procedure Stamp(C, R, W, H, Base : LongInt);
Var X, Y : LongInt;
Begin
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do PutBk(C + X, R + Y, Base + Y * W + X);
End;

{ objet pose sur le sol (si toutes ses colonnes ont le meme sol libre) }
Function OnGround(C, W, H : LongInt; Var R : LongInt) : Boolean;
Var X, T : LongInt; B : Boolean;
Begin
  R := GroundTop(C);
  B := R > H;
  For X := C To C + W - 1 Do
  Begin
    T := GroundTop(X);
    If T <> R Then B := False;
  End;
  If B Then B := FreeRect(C, R - H, W, H);
  OnGround := B;
End;

Procedure AutoDecor;
Var C, R, N, W, H, Base, Lim : LongInt;
Begin
  BSeed := G.Stage * 7919 + 17;
  Lim := LvW;
  If RoomC0 > 0 Then Lim := LvW;
  Case LvKind Of
    K_OVER, K_WATER :
      Begin
        { nuages ou etoiles dans le ciel }
        If LvKind = K_OVER Then
        Begin
          C := 3 + BRnd(5);
          While C < Lim - 4 Do
          Begin
            R := 1 + BRnd(3);
            If LvTh = TH_STORM Then R := BRnd(2);
            If FreeRect(C, R, 3, 2) Then Stamp(C, R, 3, 2, D_CLOUD);
            If LvTh = TH_STORM Then C := C + 5 + BRnd(5) Else C := C + 8 + BRnd(9);
          End;
          If LvTh = TH_NIGHT Then
          Begin
            If FreeRect(10, 1, 2, 2) Then Stamp(10, 1, 2, 2, D_MOON);
            For C := 0 To Lim - 1 Do
              For R := 0 To 5 Do
                If (BRnd(9) = 0) And FreeRect(C, R, 1, 1) Then
                Begin
                  If BRnd(3) = 0 Then PutBk(C, R, D_STAR2) Else PutBk(C, R, D_STAR);
                End;
          End;
        End;
        { collines, buissons, arbres... sur le sol }
        C := 1 + BRnd(4);
        While C < Lim - 6 Do
        Begin
          N := BRnd(6);
          If LvKind = K_WATER Then
          Begin
            If OnGround(C, 1, 2, R) Then Stamp(C, R - 2, 1, 2, D_WEED);
            C := C + 2 + BRnd(5);
          End
          Else
          Begin
            W := 0; H := 0; Base := 0;
            Case LvTh Of
              TH_SNOW :
                Case N Of
                  0, 1 : Begin W := 1; H := 3; Base := D_PINE; End;
                  2 : Begin W := 1; H := 2; Base := D_SNOWMAN; End;
                  3 : Begin W := 5; H := 3; Base := D_HILL; End;
                Else
                  Begin W := 3; H := 2; Base := D_HILLS; End;
                End;
              TH_AUTUMN :
                Case N Of
                  0, 1, 2 : Begin W := 2; H := 3; Base := D_TREE; End;
                  3 : Begin W := 3; H := 1; Base := D_BUSH; End;
                Else
                  Begin W := 5; H := 3; Base := D_HILL; End;
                End;
              TH_NIGHT :
                Case N Of
                  0, 1 : Begin W := 1; H := 3; Base := D_LAMP; End;
                  2 : Begin W := 3; H := 1; Base := D_BUSH; End;
                Else
                  Begin W := 3; H := 2; Base := D_HILLS; End;
                End;
            Else
              Case N Of
                0, 1 : Begin W := 5; H := 3; Base := D_HILL; End;
                2, 3 : Begin W := 3; H := 1; Base := D_BUSH; End;
                4 : Begin W := 3; H := 2; Base := D_HILLS; End;
              Else
                Begin W := 1; H := 1; Base := D_FENCE; End;
              End;
            End;
            If (W > 0) And OnGround(C, W, H, R) Then
            Begin
              Stamp(C, R - H, W, H, Base);
              If Base = D_FENCE Then
              Begin
                If OnGround(C + 1, 1, 1, R) Then PutBk(C + 1, R - 1, D_FENCE);
                If OnGround(C + 2, 1, 1, R) Then PutBk(C + 2, R - 1, D_FENCE);
              End;
              C := C + W + 2 + BRnd(6);
            End
            Else C := C + 1;
          End;
        End;
      End;
    K_UNDER :
      Begin
        C := 2;
        While C < Lim - 2 Do
        Begin
          N := BRnd(5);
          If LvTh = TH_SEWER Then
          Begin
            If (N < 2) And FreeRect(C, 2, 6, 1) Then
            Begin
              For W := 0 To 5 Do PutBk(C + W, 2, D_PIPEH);
              PutBk(C + 6, 2, D_PIPEJ);
              R := 3;
              While (R < NR) And (GetFg(C + 6, R) = 0) Do
              Begin
                PutBk(C + 6, R, D_PIPEV);
                Inc(R);
              End;
              C := C + 9 + BRnd(4);
            End
            Else If (N = 2) And OnGround(C, 1, 1, R) Then
            Begin
              PutBk(C, R - 1, D_GRATE);
              C := C + 3;
            End
            Else C := C + 2;
          End
          Else
          Begin
            If (N < 2) And (GetFg(C, 0) <> 0) And FreeRect(C, 1, 1, 1) Then PutBk(C, 1, D_STALAC)
            Else If (N = 2) And OnGround(C, 1, 1, R) Then PutBk(C, R - 1, D_CRYSTAL)
            Else If (N = 3) And FreeRect(C, 4, 1, 1) Then PutBk(C, 3 + BRnd(3), D_ROCKBG);
            C := C + 1 + BRnd(3);
          End;
        End;
      End;
    K_CASTLE :
      Begin
        For C := 0 To LvW - 1 Do
          For R := 2 To NR - 1 Do
            If (GetFg(C, R) = 0) And (R < LvGr) Then PutBk(C, R, D_CWALL);
        C := 4;
        While C < LvW - 4 Do
        Begin
          If GetBk(C, 4) = D_CWALL Then
          Begin
            If BRnd(2) = 0 Then PutBk(C, 4, D_WINDOW) Else PutBk(C, 5, D_TORCH);
          End;
          C := C + 6 + BRnd(5);
        End;
      End;
  End;
End;

{ construit le niveau G.Stage (0..31) }
Procedure BuildLevel;
Var I, C : LongInt;
Begin
  FillChar(Fg, SizeOf(Fg), 0);
  FillChar(Bk, SizeOf(Bk), 0);
  ItN := 0; SpN := 0; LvErr := 0;
  CheckC := 0; PoleC := -1; DoorC := -1; LeverC := -1; BridgeL := -1; BridgeR := -1; BridgeY := 9;
  RoomC0 := 0; SecC := -1; RetC := -1; ExitC := -1; LvDeep := 0;
  LvKind := LvK[G.Stage]; LvTh := LvT[G.Stage]; LvTime := LvTm[G.Stage]; LvBoss := LvB[G.Stage];
  LvGr := 9; BCur := 0; LvW := 0;
  For I := 0 To 3 Do ParseRecipe(Recipe[G.Stage * 4 + I]);
  If LvW = 0 Then LvW := BCur;
  If LvW < ViewC + 2 Then LvW := ViewC + 2;
  { plafonds }
  If LvKind = K_UNDER Then
  Begin
    For C := 0 To LvW - 1 Do
      If (PoleC < 0) Or (C < PoleC - 3) Then
        If GetFg(C, 0) = 0 Then PutFg(C, 0, T_CEIL);
  End
  Else If LvKind = K_CASTLE Then
  Begin
    For C := 0 To LvW - 1 Do
    Begin
      PutFg(C, 0, T_STONE);
      If GetFg(C, 1) = 0 Then PutFg(C, 1, T_STONE);
    End;
  End;
  If (SecC >= 0) And (LvDeep <> 0) Then BuildDeep
  Else If SecC >= 0 Then BuildRoom;
  If (SecC >= 0) And (RetC < 0) Then LvErr := 3;
  AutoDecor;
End;
{ DEBUT DES ENREGISTREMENTS }
{ suites d'entrees trouvees par LORENZO CHERCHE (Free Pascal) : ne pas modifier a la main }
Const
  NDemoStr = 69;
  DemoStr : Array[0..68] Of String = (
    '=S03=;93=30353=387931353=3038313=393879313839353=393=3830353=3138313=757=3839353039303=793=393=30383=71353=317=393=353=3',
    '93=393135?938;135K=3935393=353=39;830313=;87539353=753038393830353=39387975?=393=39303135713538353',
    '=G0353=35303=35303=313=39357=383=35;=383=38357=3836353=;03538323=;93835303835;=38357=387=303=307=787178303=3879;139353=3',
    '0383531353=3175313=393=75;=78703938303=303139303=3930383530357=39363=3:303930357:3=;935303=797=303=3039753=;538353',
    '=G03=383978313=35?=313=353=713=303=383=3139313=7035303=313531;038353=393=303=7839353=3970353938313=39353=31303=353=31393',
    '=353=783038;53=703=39783975393=353=38;5397530363=783=3936353=3038353',
    '=G03=39383931753=35303936353=79717039353=303139383=;5G=393538;53=393=38313530353=353139353=387138703=393=3539357',
    '=S0353=3175323=383=383039357=393=38393>3=383=3:3=39723=39383=3039317039383=3538353=713=357=;03=3538353=393=3931353=;8303',
    '5383031357=353=357=3038713=3931353>313=383>3=32303=31353132313=38;=3538353=;931353>3=363=797830753',
    '5;03531C0353=35393130713035713031307=353830;57135303=383=3930313531C53135393=353031753=353135317035;93035313031757=38353',
    '8353035307530393039717938703531353031;071353139303130313031307=31307531353035;0353135303539;530353039313835;=383=3930353',
    '13075303170713038353=3071357031303135303130383=3539k53',
    '=S0353=383=3139357=383=39317=383=3538313=7530353=353=?83=353=357=?83=3931753=783=39303975?93=713=393830753=3139303=;87=3',
    '53=39353=39763=323=383=35303=353',
    '=;9353=393839707835C=39703=353935?=3930393839353=3978713=?:3>3139303=307=39757=307835?=;83138357',
    '=S0353=7839303539313=7038353=3938;53039387=38;135;=3530353=353135323=3978793=397=383538357=3839;571353=78393>3=3:3=70363',
    '53=39;039353135313=383038;=753=313938753=7039357=38353938353=703=3930363>3=753=3039;5383=353=3839783935;13=30393835323=7',
    '87935383=75303=353',
    '=G03=3038393530353=3938393831353=3138313579353=383=3938397835793=3039763=70313=39357=793=38303875C=31753=38303831387=357',
    '=3139357=38353=393=3830383=303931757=;93831307=357=38393=353=383=;13=35393538353=303839363=38703839353=38393=383=307=397',
    '8303935;=383978303=71353',
    '=79353=3531353=39353=323=353=3539303139303=75713=35;=3130313930353=3839313=30383=703=3035303=353=797135307139357=3635363',
    '53=393=30353=70313=303938353=393835397130353=3931303=7135323=?130383139353=3871353=3839753',
    '=79353=353938353=3:3=39303135313=3139;23=793132313=78313=C03=31793=32397=7130313=353=3039723=303830383=703=38393=383=317',
    '53=39313931353=75383539357=383935313538353',
    '=S0353=3938313=30313=3938353=38393=31393=7>35303=317=323=78;035;=3938793=303975;=7875?=383=3135703=3839787035;=353831303',
    '=397830383>36383>3=35;13=353=383=3831783135;=;079313=713935313=387078303:30353=797=;6383=793839757',
    '=O03=3978353039353=783=383079363=;5363=;53=397=?03=38793=793130383=323031303=393031353=78393=353=7835;=38397038353=307=3',
    '83935;=78393=35383932353=357=39703179353=39313=3938393835313=363536793=353>353=79703830313=783938393130353=78303:38313=3',
    '87=393079353',
    '5;0353=3538353130313035317075;0353135307530383=3830793=31307531783038753075303530357135303=3035393835?135307571353035307',
    '53835707530353035387530383135317531303531303135303135;13830313531753135783931303130713570313035393830;530313531393571353',
    '0353071303=3035?0353035317=71393=31303570;8393530?13031353135703930;530353130393=39313539353',
    '=79353=353938353=383=31357=3531393=G03=383=383=;57=3036383935383>353=35313=39353=3038703=79307=3135;=3839703139353=75397',
    '53=79353031303=393=31?53',
    '=S0353=713539353=3938313531353=393179303=38313=39353=713=39353=39753=79753=38313=38303835303=383=703539313=3039317=38393',
    '8797=397=303=397=31383=353=3538793=75?=31757=397=31323=393=3831383=3839353=313031383539363=793=387>35303536353=39353>353',
    '=383930353931353',
    '=G03=;8303830353=713=;93=303935;=3938393=3531397=70353=3139383531323=383=303531303=39303139313=?531353=;83075O=783930;53',
    '=38313638353=39;870357=353=38397=78713=;9353938357=3>393=383>3536383=?138357',
    '=G03=383978313=357=30393531353=70723=3571;03=79353835;=3839383038753=3978313031303=393=3930383136303=31757=353930353=31?',
    '9;83038303=;930323=7831353',
    '=;9353=393130753=363=393=393=31303=38317=C03=38;13031353=39;839;=303=783=79;=;03=78393130393=353=78353130753=353835?=383',
    '=353138353',
    '=S0353=793879;53=313=35323=793839703=39313835387=793538353=783039353135;=38303831353=3871353=30393=313835C=797=3935;=397',
    '=307=3139313=70383935;=7938353031353=383=303139353=39;8793=79363=703538313:3>3:31357=39;8313539353',
    '5;03531C971303135313035313530753831753170313578303931;0;531;53130313=313075317035303170353=783130313031783>393=393130353',
    '031783=7935303530;53075713=7971357935313=3835;03570353830313839357035307130?135703935;13539703135303130;5307530313071393',
    '03571357075303935713031353=353',
    '=G03=38397830353=383=3830313835?=393039353=383=35713031393=30723=783=387035;=393839353039753=383930753931307=393=3830353',
    '=;03=39787931787=397139353=383=31353=7139353',
    '=;9353=39383139353=797=G03=;8303=3935;=39303=353=35387=357=3538317=30353031357=75303831357=39303=39303=38303=30313=70753',
    '8353=393=38;9353',
    '=S0353=713539353=393839303=30313=?93=36353=39757=3031353=79303139313=7875?=39387=39783=313:38303=3039;=35363=79383031303',
    '53=;03530313=393=793=393832307=397=3>353>353=383=363=323=39383=31393:3831?93=32383=7879353>3=;53031353',
    '=G03=303138313=357=38C=39357=383=38;1353139357=C53=393=30;=30353931323=;830353=71;9;03835?=75C17=353=313830393=383935383',
    '53=3>3=313935313=31383039353=38?03936393=7938393530353',
    '=G03=383978313=353=35397=313=;57831357=393:35303=353=3935;=38713=353=30313=353=313835313=3538317=30353=3539353=393=31393',
    '5313=703=393875383=39757=3871353=3839753',
    '=79353=353938353=3:3=393830;57=3035;=793039753=313=31353=38393=35303=353=3139;=323=783=383931303=353=393875383=397=30353',
    '=383=3578313=;57138353',
    '=C03=383=397=35313831357=713039313=79303139363=39713935303=38357139357=353=38393>383=303=797831383>3=353=383=39383035383',
    '139353=357=30353830393:313639353=3>79323639353=3>39357=3138397871383=307=31323=39313531353:39383931303=39713=79753',
    '=C03=383=31357=353238317=323=79383=313531?:7=35313938353=38353075?=303531353=38;=303=;5?8793135303=35303538393=3938753>3',
    '57=313039753:3=3>3=3>363130383=7>3936313=35383975383531303=39;=3538303=353=38393=7135303=78397=79753',
    '=C03=383=31353=383139353038397=3538357=3571353=393538353=30397831353=38303879387130353=303139757=3935393135?236393>307=3',
    '57635;=397078393=303=393>383:353>3=753035;93=393=30353:3=783530313=35;=30393139353=39;6323=;938357',
    '=79353=353938353=3:3=393830;5;=303839303=353=753=3130753=3:31;6353=313=753=383=38303135S=38353139323=783=3839323=39313:7',
    '=357=3538703=383=7531357=387=383931353');
  DemoFirst : Array[0..31] Of LongInt = (0, 2, 4, 6, 7, 9, 12, 14, 15, 18, 21, 23, 25, 27, 30, 33, 
    35, 38, 40, 42, 44, 46, 49, 51, 53, 55, 57, 59, 61, 63, 65, 67);
  DemoCount : Array[0..31] Of LongInt = (2, 2, 2, 1, 2, 3, 2, 1, 3, 3, 2, 2, 2, 3, 3, 2, 
    3, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2);
  DemoSize : Array[0..31] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
{ FIN DES ENREGISTREMENTS }

{ ==================================================================== }
{ Debut d'un niveau, etat sauve, demonstration enregistree              }
{ ==================================================================== }

{ (re)commence le niveau G.Stage ; points, pieces, cles, vies et taille
  de Lorenzo sont gardes }
Procedure StartLevel;
Var Sc, Co, Ke, Li, Sz, Ck, Stg, Col : LongInt;
Begin
  Sc := G.Score; Co := G.Coins; Ke := G.Keys; Li := G.Lives; Sz := G.Size; Ck := G.CheckOn; Stg := G.Stage;
  FillChar(G, SizeOf(G), 0);
  FillChar(E, SizeOf(E), 0);
  G.Score := Sc; G.Coins := Co; G.Keys := Ke; G.Lives := Li; G.Size := Sz; G.CheckOn := Ck; G.Stage := Stg;
  BuildLevel;
  G.Seed := 12345 + Stg * 977;
  G.Time := LvTime; G.St := ST_PLAY; G.OnPlat := -1; G.Dir := 1; G.Out := OUT_NONE;
  If G.Size > 0 Then
  Begin
    G.LW := LWb * PU; G.LH := LHb * PU;
  End
  Else
  Begin
    G.LW := LWs * PU; G.LH := LHs * PU;
  End;
  If (G.CheckOn <> 0) And (CheckC > 0) Then Col := CheckC Else Col := 2;
  PlaceLor(Col);
  G.CamX := MaxI(0, FDiv((Col - 3) * TS, 1024) * 1024);
  If G.CamX > (LvW - ViewC) * TS Then G.CamX := (LvW - ViewC) * TS;
  For Col := 0 To SpN - 1 Do
    If SpC[Col] < G.CamX Div TS - 1 Then SpDone[Col] := 1;
  TqN := 0;
End;

{$IFNDEF OS2PC}
{ ---- etat complet du jeu (pour la recherche des demonstrations) ---- }

Function SnapSize : LongInt;
Begin
  SnapSize := SizeOf(G) + SizeOf(E) + SizeOf(Fg) + SizeOf(ItLeft) + SizeOf(SpDone);
End;

Procedure SaveSnap(P : Pointer);
Var A : LongInt;
Begin
  A := 0;
  Move(G, PByteArr(P)^[A], SizeOf(G)); A := A + SizeOf(G);
  Move(E, PByteArr(P)^[A], SizeOf(E)); A := A + SizeOf(E);
  Move(Fg, PByteArr(P)^[A], SizeOf(Fg)); A := A + SizeOf(Fg);
  Move(ItLeft, PByteArr(P)^[A], SizeOf(ItLeft)); A := A + SizeOf(ItLeft);
  Move(SpDone, PByteArr(P)^[A], SizeOf(SpDone));
End;

Procedure LoadSnap(P : Pointer);
Var A : LongInt;
Begin
  A := 0;
  Move(PByteArr(P)^[A], G, SizeOf(G)); A := A + SizeOf(G);
  Move(PByteArr(P)^[A], E, SizeOf(E)); A := A + SizeOf(E);
  Move(PByteArr(P)^[A], Fg, SizeOf(Fg)); A := A + SizeOf(Fg);
  Move(PByteArr(P)^[A], ItLeft, SizeOf(ItLeft)); A := A + SizeOf(ItLeft);
  Move(PByteArr(P)^[A], SpDone, SizeOf(SpDone));
End;
{$ENDIF}

{ ---- lecture d'un enregistrement : paires (entree, repetitions) ----
  chaque caractere vaut son code moins 48 ; repetitions 1..75 }

Var
  DmS, DmP, DmLeft, DmCode, DmEnd : LongInt;

Procedure DemoStart(L : LongInt);
Begin
  DmS := DemoFirst[L]; DmEnd := DemoFirst[L] + DemoCount[L];
  DmP := 1; DmLeft := 0; DmCode := 0;
End;

Function DemoNext : LongInt;
Begin
  If DmLeft <= 0 Then
  Begin
    While (DmS < DmEnd) And (DmP > Length(DemoStr[DmS])) Do
    Begin
      Inc(DmS); DmP := 1;
    End;
    If DmS >= DmEnd Then
    Begin
      DemoNext := 0;
      Exit;
    End;
    DmCode := Ord(DemoStr[DmS][DmP]) - 48;
    DmLeft := Ord(DemoStr[DmS][DmP + 1]) - 47;
    DmP := DmP + 2;
  End;
  Dec(DmLeft);
  DemoNext := DmCode;
End;

{ ligne sur COM1 (OS2PC) ou sur la sortie (Free Pascal) }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    {$IFDEF OS2PC}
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
    {$ELSE}
    Write(Chr(C));
    {$ENDIF}
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Var
  TNb, TOk : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Info : String);
Begin
  Inc(TNb);
  If Ok Then
  Begin
    Inc(TOk);
    Log('LORENZO : ' + Name + ' OK ' + Info);
  End
  Else Log('LORENZO : ' + Name + ' ECHEC ' + Info);
End;

{ niveau L sans personnages, Lorenzo a la colonne C }
Procedure TLevel(L, C, Sz : LongInt);
Var J : LongInt;
Begin
  FillChar(G, SizeOf(G), 0);
  G.Stage := L; G.Lives := 3; G.Size := Sz;
  StartLevel;
  For J := 0 To SpN - 1 Do SpDone[J] := 1;
  FillChar(E, SizeOf(E), 0);
  PlaceLor(C);
  G.CamX := MaxI(0, FDiv((C - 3) * TS, 1024) * 1024);
  G.In0 := 0; SimStep; SimStep;
End;

Procedure TRun(N, Inp : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    G.In0 := Inp;
    SimStep;
  End;
End;

Function TEnemy(K, C, W, H : LongInt) : LongInt;
Var I, Fr : LongInt;
Begin
  Fr := FloorRow(C, 0);
  I := NewEnt(K, C * TS + (TS - W * PU) Div 2, Fr * TS - H * PU, W * PU, H * PU);
  If I >= 0 Then
  Begin
    E[I].VX := 0; E[I].Sp := -1; E[I].Gnd := 1;
  End;
  TEnemy := I;
End;

{ pilote du souterrain profond (essais et /BENCH) : suit les passages
  des poutrelles jusqu'au sol, puis saute sur le tuyau de sortie et y
  entre ; Rf : rangee de la derniere poutrelle touchee }
Function DeepIn(Steps : LongInt; Var Rf : LongInt) : LongInt;
Var Inp, X : LongInt;
Begin
  If G.Gnd <> 0 Then Rf := (G.LY + G.LH) Div TS;
  Inp := 0;
  If (G.Gnd <> 0) And OnPipe(ExitC) Then Inp := IB_DOWN
  Else If Rf <= 36 Then
  Begin
    { poutrelles : passage a gauche (paires) ou a droite (impaires) }
    If (((Rf - 6) Div 3) Mod 2) = 0 Then Inp := IB_L Else Inp := IB_R;
  End
  Else If Rf = DeepH - 5 Then Inp := IB_R
  Else
  Begin
    { au sol : vers le tuyau de sortie, en sautant dessus }
    X := (ExitC + 1) * TS;
    If LorCX < X - 2 * PU Then Inp := IB_R Else If LorCX > X + 2 * PU Then Inp := IB_L;
    If (G.Gnd <> 0) And (LorCX > X - 3 * TS) And ((Steps Mod 2) = 0) Then Inp := Inp Or IB_JUMP;
    If (G.Gnd = 0) And (G.LVY < 0) Then Inp := Inp Or IB_JUMP;
  End;
  DeepIn := Inp;
End;

Procedure RunTests;
Var Y0, MinY, K, I, J, S0, L, Steps, A, B : LongInt; Ok : Boolean;
    N, Lv, Fl, Sp, Bl, C, R, Rf, T0, Dead, En, MaxCam, P1, P2 : LongInt;
Begin
  SimMode := 1; TNb := 0; TOk := 0;
  InitTKind;
  Log('LORENZO /TEST : debut');
  { 1. saut : hauteur et retour au sol }
  TLevel(0, 4, 0);
  Y0 := G.LY; MinY := Y0;
  For K := 1 To 40 Do
  Begin
    G.In0 := IB_JUMP; SimStep;
    If G.LY < MinY Then MinY := G.LY;
  End;
  TRun(30, 0);
  TCheck('saut', (Y0 - MinY >= 7 * TS Div 2) And (Y0 - MinY <= 5 * TS) And (G.Gnd <> 0) And (G.LY = Y0),
         'hauteur ' + IStr((Y0 - MinY) * 100 Div TS) + ' centiemes de case');
  { 2. course : vitesse limitee }
  TLevel(0, 4, 0);
  TRun(50, IB_R Or IB_RUN);
  TCheck('course', G.LVX = MaxRun, 'vitesse ' + IStr(G.LVX));
  { 3. mur : le tuyau de la colonne 25 arrete Lorenzo }
  TLevel(0, 21, 0);
  TRun(80, IB_R);
  TCheck('mur', (G.LX + G.LW = 25 * TS) And (G.Gnd <> 0), 'bord droit ' + IStr((G.LX + G.LW) * 100 Div TS));
  { 4. chute dans un trou (colonnes 55 et 56 du 1-1) }
  TLevel(0, 53, 0);
  TRun(30, IB_R);
  TRun(200, 0);
  TCheck('chute', (G.Out = OUT_DEAD) And (G.Pit <> 0), 'sortie ' + IStr(G.Out));
  { 5. Taupiot ecrase }
  TLevel(0, 30, 0);
  I := TEnemy(EK_MOLE, 30, 14, 14);
  G.LY := G.LY - 2 * TS; G.LX := E[I].X + 2 * PU;
  S0 := G.Score;
  TRun(20, 0);
  TCheck('taupiot', (E[I].K = EK_MOLE) And (E[I].St = S_FLAT) And (G.Score = S0 + 100), 'points ' +
         IStr(G.Score - S0));
  { 6. crocodile en boule, boule poussee, boule qui renverse un Taupiot }
  TLevel(0, 30, 0);
  I := TEnemy(EK_CROC, 30, 15, 14);
  G.LY := G.LY - 2 * TS; G.LX := E[I].X + 2 * PU;
  K := 0;
  While (E[I].St = S_WALK) And (K < 40) Do
  Begin
    G.In0 := 0; SimStep; Inc(K);
  End;
  A := E[I].St;
  G.LX := E[I].X - G.LW - 2 * TS; G.LY := FloorRow(G.LX Div TS, 0) * TS - G.LH; G.LVY := 0; G.LVX := 0;
  TRun(20, 0);
  J := TEnemy(EK_MOLE, 33, 14, 14);
  K := 0;
  While (E[I].St = S_SHELL) And (K < 80) Do
  Begin
    G.In0 := IB_R; SimStep; Inc(K);
  End;
  B := E[I].St;
  K := Abs(E[I].VX);
  TRun(60, 0);
  TCheck('boule', (A = S_SHELL) And (B = S_SLIDE) And (K = ShellSpd) And (E[J].St = S_SHOT), 'etats ' + IStr(A) +
         ' ' + IStr(B) + ' vitesse ' + IStr(K) + ' taupiot ' + IStr(E[J].St));
  { 7. etats de Lorenzo : grand, mecanicien (lance une cle), touche }
  TLevel(0, 4, 0);
  SetSize(1);
  A := Ord((G.Size = 1) And (G.LH = LHb * PU));
  I := NewEnt(EK_POWER, G.LX, G.LY, 14 * PU, 15 * PU);
  E[I].St := S_MOVE;
  TRun(2, 0);
  B := G.Size;
  TRun(2, IB_RUN);
  K := CountK(EK_WRENCH);
  TRun(10, 0);
  LorHurt;
  TCheck('etats', (A = 1) And (B = 2) And (K = 1) And (G.Size = 0) And (G.Inv > 0) And (G.St = ST_PLAY),
         'taille ' + IStr(B) + ' cles lancees ' + IStr(K));
  { 8. champignon empoisonne : une vie perdue, meme grand et a l'etoile }
  TLevel(0, 4, 2);
  G.Star := 200;
  I := NewEnt(EK_POISON, G.LX, G.LY + G.LH - 15 * PU, 14 * PU, 15 * PU);
  E[I].St := S_MOVE;
  TRun(2, 0);
  A := G.St;
  TRun(150, 0);
  TCheck('poison', (A = ST_DIE) And (G.Out = OUT_DEAD), 'etat ' + IStr(A));
  { 9. cles de plombier : 1000 points, cinq cles = une vie }
  TLevel(0, 4, 0);
  S0 := G.Score; L := G.Lives;
  For K := 1 To 5 Do GetKey(G.LX, G.LY);
  TCheck('cles', (G.Score = S0 + 5000) And (G.Lives = L + 1) And (G.Keys = 0), 'vies ' + IStr(G.Lives));
  { 10. pieces : cent pieces = une vie }
  TLevel(0, 4, 0);
  G.Coins := 99; L := G.Lives; S0 := G.Score;
  GetCoin;
  TCheck('pieces', (G.Coins = 0) And (G.Lives = L + 1) And (G.Score = S0 + 200), 'vies ' + IStr(G.Lives));
  { 11. coup de tete dans le bloc a surprise de la colonne 10 }
  TLevel(0, 10, 0);
  G.LY := 9 * TS - G.LH; G.LVY := 0;
  TRun(3, 0);
  A := G.Coins; B := CountK(EK_GROW) + CountK(EK_POWER) + CountK(EK_STAR) + CountK(EK_LIFE);
  TRun(25, IB_JUMP);
  K := G.Coins - A + CountK(EK_GROW) + CountK(EK_POWER) + CountK(EK_STAR) + CountK(EK_LIFE) - B;
  TCheck('bloc', (K = 1) And (TileAt(10, 5) = T_USED), 'objets sortis ' + IStr(K) + ' pieces ' + IStr(G.Coins - A));
  { 12. tuyau de la salle secrete (1-2) : aller et retour }
  TLevel(1, 4, 0);
  PlaceLor(SecC);
  G.CamX := FDiv((SecC - 4) * TS, 1024) * 1024;
  TRun(5, 0);
  TRun(90, IB_DOWN);
  A := G.InRoom; B := Ord(G.LX >= RoomC0 * TS);
  TRun(40, 0);
  PlaceLor(ExitC);
  TRun(5, 0);
  TRun(90, IB_DOWN);
  TRun(60, 0);
  TCheck('tuyau', (A = 1) And (B = 1) And (G.InRoom = 0) And (Abs(G.LX Div TS - RetC) <= 2) And (G.St = ST_PLAY),
         'salle ' + IStr(A) + ' retour colonne ' + IStr(G.LX Div TS) + ' (' + IStr(RetC) + ')');
  { 13. souterrain du monde 1-1 : Bas sur le premier tuyau y mene ; 44
    rangees, des pieces, aucun ennemi, aucun trou, aucune lave }
  TLevel(0, 4, 0);
  P1 := -1; P2 := -1;
  For C := 0 To LvW - 1 Do
    For R := 0 To NR - 1 Do
      If TileAt(C, R) = T_PTL Then
      Begin
        If P1 < 0 Then P1 := C Else If P2 < 0 Then P2 := C;
      End;
  A := Ord((LvDeep <> 0) And (SecC = P1) And (RetC = P2) And (LvErr = 0));
  N := 0; Lv := 0; Fl := 0; Sp := 0; Bl := 0;
  For C := RoomC0 To RoomC0 + ViewC - 1 Do
    For R := 0 To DeepH - 1 Do
    Begin
      If TileAt(C, R) = T_COIN Then Inc(N);
      If KindAt(C, R) = TK_LAVA Then Inc(Lv);
    End;
  For C := RoomC0 + 1 To RoomC0 + ViewC - 2 Do
    If KindAt(C, DeepH - 2) = TK_SOLID Then Inc(Fl);
  For J := 0 To SpN - 1 Do
    If SpC[J] >= RoomC0 Then Inc(Sp);
  For J := 0 To ItN - 1 Do
    If ItC[J] >= RoomC0 Then Inc(Bl);
  PlaceLor(SecC);
  G.CamX := FDiv((SecC - 4) * TS, 1024) * 1024;
  TRun(5, 0);
  TRun(40, IB_DOWN);
  B := Ord((G.InRoom = 2) And (G.St = ST_PLAY) And (G.LX >= RoomC0 * TS) And (G.CamY = 0));
  TRun(30, 0);
  K := 0;
  For I := 0 To MaxE - 1 Do
    If IsEnemy(E[I].K) Then Inc(K);
  TCheck('souterrain', (A = 1) And (B = 1) And (N >= 150) And (Lv = 0) And (Fl = ViewC - 2) And (Sp = 0) And
         (K = 0) And (G.Gnd <> 0) And (G.LY + G.LH = 6 * TS),
         'tuyaux ' + IStr(P1) + ' -> ' + IStr(P2) + ', ' + IStr(N) + ' pieces, ' + IStr(Bl) + ' blocs a objets, ' +
         IStr(K + Sp) + ' ennemi, ' + IStr(Lv) + ' lave, sol ' + IStr(Fl) + '/' + IStr(ViewC - 2));
  { 14. descente jusqu'au tuyau du bas (camera verticale, temps arrete,
    aucune vie perdue) et retour par le deuxieme tuyau }
  T0 := G.Time; L := G.Lives; S0 := G.CoinsLv; Rf := 6; Dead := 0; En := 0; Steps := 0; MaxCam := 0;
  While (G.InRoom = 2) And (Steps < 6000) Do
  Begin
    G.In0 := DeepIn(Steps, Rf);
    SimStep;
    Inc(Steps);
    For I := 0 To MaxE - 1 Do
      If IsEnemy(E[I].K) Then Inc(En);
    If G.St = ST_DIE Then Dead := 1;
    If G.CamY > MaxCam Then MaxCam := G.CamY;
  End;
  A := Ord((G.InRoom = 0) And (G.St = ST_PIPEUP) And (G.PipeC = RetC));
  T0 := T0 - G.Time;
  TRun(60, 0);
  TCheck('sortie', (A = 1) And (Steps < 6000) And (Dead = 0) And (En = 0) And (T0 = 0) And (G.Lives >= L) And
         (G.St = ST_PLAY) And (G.LX Div TS = RetC) And (G.LY + G.LH = FloorRow(RetC, 0) * TS) And
         (MaxCam = (DeepH - NR) * TS) And (G.CoinsLv - S0 >= 100),
         IStr(G.CoinsLv - S0) + ' pieces en ' + IStr(Steps) + ' pas, temps ecoule ' + IStr(T0) + ', vies ' + IStr(G.Lives) + ', ressort colonne ' + IStr(G.LX Div TS) + ' (' + IStr(RetC) + ')');
  { 15. les 32 niveaux se construisent et la demonstration les finit }
  For L := 0 To NLev - 1 Do
  Begin
    FillChar(G, SizeOf(G), 0);
    G.Stage := L; G.Lives := 3; G.Size := DemoSize[L];
    StartLevel;
    DemoStart(L);
    Steps := 0;
    While (G.Out = OUT_NONE) And (Steps < 20000) Do
    Begin
      G.In0 := DemoNext;
      SimStep;
      Inc(Steps);
    End;
    TCheck('niveau ' + IStr(L Div 4 + 1) + '-' + IStr(L Mod 4 + 1), (LvErr = 0) And (G.Out = OUT_DONE),
           IStr(LvW) + ' colonnes, demonstration ' + IStr(Steps) + ' pas');
  End;
  Log('LORENZO /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TNb - TOk) + ' ECHEC');
End;


{$IFDEF OS2PC}
{ ==================================================================== }
{ Presentation Manager : fenetre, image, sons, manette (OS2PC)          }
{ ==================================================================== }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { commandes des menus }
  CM_NEW = 101; CM_PAUSE = 102; CM_DEMO = 103; CM_SCORES = 104; CM_QUIT = 105;
  CM_SOUND = 201; CM_SPD1 = 211; CM_SPD2 = 212; CM_SPD3 = 213; CM_WORLD1 = 221;  { 221..228 }
  CM_RULES = 301; CM_KEYS = 302; CM_CAST = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80; GB_UP = $800; GB_DOWN = $1000;
  GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;
  { image : 576 x 376 points (bandeau de 24 points, 11 rangees de 32) }
  BW = 576; BH = 376; PY0 = 24; OX = 8; OY = 6; StatH = 22;
  CWant = 592; CHWant = 410;
  MaxDirty = 64; MaxSpr = 96;
  { ecrans }
  SC_TITLE = 1; SC_INTRO = 2; SC_PLAY = 3; SC_OVER = 4; SC_WIN = 5;
  { couleurs fixes de l'image }
  C_INK = 24; C_WHITE = 25; C_BLACK = 26; C_HUD = 27; C_HUDT = 28; C_HUDY = 29; C_HUDD = 30; C_SHADOW = 31;
  C_SPR = 128;                                  { 128.. : lettres des dessins }
  C_LMECA = 192; C_LSTAR1 = 203; C_LSTAR2 = 214; { variantes des couleurs de Lorenzo }
  C_TRANS = 255;

Type
  PByte = ^Byte;

Var
  InDlg, MenuOn : LongInt;
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Bg : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  CMap : Array[0..127] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Msg, LastMsg : String;
  { options et etat du programme }
  SoundOn, SpeedOpt, StartWorld, TestMode, DemoOn, DemoAll, DemoFast, ShotStep, Scr, ScrT, Paused : LongInt;
  OptLevel, OptCol, Tick, CSeed, StepAcc, LastMs, NoIni : LongInt;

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
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinScrollWindow(H, Dx, Dy, PScroll, PClip, Hrgn, PUpd, Fs : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function KrnKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt; External 'MDM' Name 'MDMPLAY';

Procedure WrB(A, V : LongInt); Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt; Register;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrW(A, V : LongInt); Register;
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  WrW(A, V And $FFFF); WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt; Register;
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

Function Lo16(V : LongInt) : LongInt; Register;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt; Register;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

{ hasard de l'affichage (pluie, eclairs) : distinct du hasard du jeu }
Function CRnd(N : LongInt) : LongInt; Register;
Begin
  CSeed := (CSeed * 1103515245 + 12345) And $7FFFFFFF;
  CRnd := (CSeed Shr 8) Mod N;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la (comme Plombier)  }
{ ==================================================================== }

Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadIn, PadAsk, RumbleT, RumbleBig, PadMsgT : LongInt;
  PadMsg : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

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

Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
End;

Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T tics ; rien pendant la demonstration et /TEST }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
  If (DemoOn <> 0) Or (TestMode <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Procedure PadSay(S : String);
Begin
  PadMsg := S; PadMsgT := 100;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ journal : port serie COM1 (/TEST, /DEMO /TOUT) }
{ messages de plus de 255 caracteres }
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
Const
  { dessins des personnages : 1 caractere = 1 point de dessin (2 x 2 points) }
  A_LS0 = 0;
  A_LS1 = 1;
  A_LS2 = 2;
  A_LS3 = 3;
  A_LS4 = 4;
  A_LB0 = 5;
  A_LB1 = 6;
  A_LB2 = 7;
  A_LB3 = 8;
  A_LB4 = 9;
  A_MOLE0 = 10;
  A_MOLE1 = 11;
  A_MOLEF = 12;
  A_CROC0 = 13;
  A_CROC1 = 14;
  A_CBALL0 = 15;
  A_CBALL1 = 16;
  A_TURT0 = 17;
  A_TURT1 = 18;
  A_TSHELL = 19;
  A_BIRD0 = 20;
  A_BIRD1 = 21;
  A_RAT0 = 22;
  A_RAT1 = 23;
  A_PLANT0 = 24;
  A_PLANT1 = 25;
  A_EEL0 = 26;
  A_EEL1 = 27;
  A_MECA0 = 28;
  A_MECA1 = 29;
  A_CLOUD0 = 30;
  A_CLOUD1 = 31;
  A_BOLT0 = 32;
  A_BOLT1 = 33;
  A_SPAN0 = 34;
  A_SPAN1 = 35;
  A_WREN0 = 36;
  A_WREN1 = 37;
  A_BUBL0 = 38;
  A_STEAM0 = 39;
  A_BOSS0 = 40;
  A_BOSS1 = 41;
  A_BOSSB0 = 42;
  A_BOSSB1 = 43;
  A_GROW = 44;
  A_LIFE = 45;
  A_POISON = 46;
  A_POWER = 47;
  A_STAR0 = 48;
  A_STAR1 = 49;
  A_KEY = 50;
  A_COIN0 = 51;
  A_COIN1 = 52;
  A_DEBRIS = 53;
  A_PUFF = 54;
  A_FLAG = 55;
  A_FIRE = 56;
  A_HUDCOIN = 57;
  A_HUDKEY = 58;
  A_HUDLOR = 59;
  A_BUBS = 60;
  A_DROP = 61;
  A_FLAKE = 62;
  A_LEAF = 63;
  NArt = 64;
  ArtS : Array[0..63] Of LongInt = (
    0, 16, 32, 48, 64, 80, 110, 140, 170, 200, 218, 232, 246, 252, 266, 280, 294, 308, 321, 334, 343, 355,
    367, 377, 387, 411, 435, 443, 451, 475, 499, 515, 531, 539, 547, 557, 567, 577, 587, 597, 605, 637, 669,
    701, 733, 749, 765, 781, 797, 813, 829, 845, 855, 865, 871, 879, 893, 901, 908, 915, 922, 926, 932, 935);
  ArtW : Array[0..63] Of LongInt = (
    13, 13, 13, 13, 13, 15, 15, 14, 16, 15, 16, 16, 16, 20, 20, 16, 16, 18, 18, 18, 18, 18, 16, 16, 16, 16,
    24, 24, 16, 16, 24, 24, 8, 8, 10, 10, 10, 10, 10, 16, 32, 32, 32, 32, 16, 16, 16, 16, 16, 16, 16, 8, 8,
    6, 12, 16, 8, 6, 9, 9, 4, 1, 3, 4);
  ArtH : Array[0..63] Of LongInt = (
    16, 16, 16, 16, 16, 30, 30, 30, 30, 18, 14, 14, 6, 14, 14, 14, 14, 13, 13, 9, 12, 12, 10, 10, 24, 24, 8,
    8, 24, 24, 16, 16, 8, 8, 10, 10, 10, 10, 10, 8, 32, 32, 32, 32, 16, 16, 16, 16, 16, 16, 16, 10, 10, 6, 8,
    14, 8, 7, 7, 7, 4, 6, 3, 3);
  ArtR : Array[0..937] Of String[32] = (
    '....kkkkk....',
    '...kcccccck..',
    '..kcccccccck.',
    '..kCCCCCCCCCk',
    '..khhsssssk..',
    '..khssswksk..',
    '..khsssssssk.',
    '...ksSSSSsk..',
    '..kkgsssskk..',
    '.kggggggggk..',
    'kggoggggoggk.',
    'kgsooooooosk.',
    'kssoyooyossk.',
    '.kkooooooook.',
    '..kOOOkkOOOk.',
    '.kbbbbkkbbbbk',
    '....kkkkk....',
    '...kcccccck..',
    '..kcccccccck.',
    '..kCCCCCCCCCk',
    '..khhsssssk..',
    '..khssswksk..',
    '..khsssssssk.',
    '...ksSSSSsk..',
    '..kkgsssskk..',
    '.kggggggggk..',
    'kgggoggoggsk.',
    'kgsoooooooss.',
    '.ksoyooyook..',
    '..kooooOOOk..',
    '.kbOOkk.kOOk.',
    '.kbbbk...kbbk',
    '....kkkkk....',
    '...kcccccck..',
    '..kcccccccck.',
    '..kCCCCCCCCCk',
    '..khhsssssk..',
    '..khssswksk..',
    '..khsssssssk.',
    '...ksSSSSsk..',
    '..kkgsssskk..',
    '..kgggggggk..',
    '.kssoggogggk.',
    '.kssoooooogk.',
    '..koyooyoosk.',
    '..kOOOooook..',
    '.kOOk..kOObk.',
    'kbbk...kbbbk.',
    '....kkkkk..ks',
    '...kcccccckgs',
    '..kccccccckg.',
    '..kCCCCCCCCgk',
    '..khhssssskg.',
    '..khssswkskg.',
    '..khssssssgk.',
    '...ksSSSSsgk.',
    '..kkgssssgk..',
    '.kggggggggk..',
    'ksgoggggok...',
    'kssooooook...',
    '.kooyooyook..',
    '.kOOOooOOOk..',
    'kbbOk.kOObbk.',
    'kbbk...kkbbk.',
    '....kkkkk....',
    '...kcccccck..',
    '..kcccccccck.',
    '..kCCCCCCCCCk',
    '..khhsssssk..',
    '..khswkswksk.',
    '..khsssssssk.',
    '...ksSkkSsk..',
    's.kkgsssskk.s',
    'skggggggggkks',
    'kggoggggoggk.',
    '.kgooooooogk.',
    '..koyooyook..',
    '..kooooooook.',
    '..kOOOkkOOOk.',
    '.kbbbbkkbbbbk',
    '....kkkkkk.....',
    '...kcccccck....',
    '..kccccccccck..',
    '..kcccccccccck.',
    '..kCCCCCCCCCCk.',
    '..khhhsssssk...',
    '..khhsssswsk...',
    '..khsssssksk...',
    '..khssssssssk..',
    '...ksssSSSSk...',
    '....kSSSSSk....',
    '...kkgsssgkk...',
    '..kgggggggggk..',
    '.kgggggggggggk.',
    '.kggoggggoggGk.',
    '.kgsoggggogsGk.',
    '.kssoooooooskk.',
    '.kssooyooyook..',
    '..kkoooooooOk..',
    '...koooooooOk..',
    '...kooOOOooOk..',
    '...kooOkkOooOk.',
    '...kooOk.kooOk.',
    '...kOOOk.kOOOk.',
    '...kOOk..kOOk..',
    '...kOOk..kOOk..',
    '..kbbbk..kbbbk.',
    '.kbbbbk..kbbbk.',
    '.kbbbbk..kbbbbk',
    '..kkkk....kkkk.',
    '....kkkkkk.....',
    '...kcccccck....',
    '..kccccccccck..',
    '..kcccccccccck.',
    '..kCCCCCCCCCCk.',
    '..khhhsssssk...',
    '..khhsssswsk...',
    '..khsssssksk...',
    '..khssssssssk..',
    '...ksssSSSSk...',
    '....kSSSSSk....',
    '...kkgsssgkk...',
    '..kgggggggggk..',
    '.kggggggggggk..',
    'kgggoggggoggsk.',
    'kgsooggggogssk.',
    '.ksoooooooosk..',
    '..kooyooyook...',
    '..koooooooOk...',
    '..kooooooooOk..',
    '..kooOOkkoooOk.',
    '.kooOk..kkooOk.',
    '.kOOOk...kOOk..',
    'kOOk......kOOk.',
    'kOOk......kOOk.',
    'kbbk......kbbk.',
    'kbbbk....kbbbk.',
    'kbbbbk...kbbbbk',
    '.kkkk.....kkkk.',
    '...............',
    '....kkkkkk....',
    '...kcccccck...',
    '..kccccccccck.',
    '..kcccccccccck',
    '..kCCCCCCCCCCk',
    '..khhhsssssk..',
    '..khhsssswsk..',
    '..khsssssksk..',
    '..khssssssssk.',
    '...ksssSSSSk..',
    '....kSSSSSk...',
    '...kkgsssgkk..',
    '..kgggggggggk.',
    '..kggggggggk..',
    '..kgoggggogk..',
    '..ksoggggosk..',
    '..kssoooossk..',
    '..kkoyooyok...',
    '...kooooooOk..',
    '...kooooooOk..',
    '...kooOOooOk..',
    '....kOOkOOk...',
    '....kOOkOOk...',
    '....kOOkOOk...',
    '....kOOkOOk...',
    '....kbbkbbk...',
    '...kbbbbbbbk..',
    '...kbbbbbbbbk.',
    '....kkkkkkkk..',
    '..............',
    '....kkkkkk..ks..',
    '...kcccccck.kss.',
    '..kccccccccckgk.',
    '..kcccccccccckgk',
    '..kCCCCCCCCCCgk.',
    '..khhhssssskgk..',
    '..khhsssswskgk..',
    '..khsssssksgk...',
    '..khsssssssgk...',
    '...ksssSSSgk....',
    '....kSSSSgk.....',
    '...kkgssgggk....',
    '..kgggggggggk...',
    '.kgggggggggk....',
    'kssoggggogk.....',
    'kssoggggok......',
    '.kkoooooook.....',
    '..kooyooyook....',
    '..koooooooOk....',
    '..kooooooooOk...',
    '..kooOOOkkooOk..',
    '.kooOOk...kooOk.',
    '.kOOOk....kOOk..',
    'kOOOk......kbbk.',
    'kOOk.......kbbk.',
    'kbbk.......kbbbk',
    'kbbbk.......kkk.',
    'kbbbbk..........',
    '.kkkk...........',
    '................',
    '....kkkkkk.....',
    '...kcccccck....',
    '..kccccccccck..',
    '..kcccccccccck.',
    '..kCCCCCCCCCCk.',
    '..khhhsssssk...',
    '..khhsssswsk...',
    '..khssssssssk..',
    '..kkgSSSSSgkk..',
    '.kggggggggggk..',
    'kgsoggggggoggk.',
    'kssoooooooosk..',
    '.kooyooyoooOk..',
    '.kooooooooooOk.',
    'kOOOOkkkkOOOOk.',
    'kbbbbk..kbbbbk.',
    'kbbbbbk.kbbbbbk',
    '.kkkkk...kkkkk.',
    '.....kkkkkk.....',
    '....kYYYYYYk....',
    '...kYYYwwYYYk...',
    '...kDDDDDDDDk...',
    '..kaaaaaaaaaak..',
    '.kaaakaaaakaaak.',
    '.kaakwkaakwkaak.',
    'kaaaaaappaaaaaak',
    'kaaaaapppppaaaak',
    'kAaaaaappaaaaaAk',
    'kAAaaaaaaaaaaAAk',
    '.kAAAAAAAAAAAAk.',
    'kwkwk......kwkwk',
    '.kkk........kkk.',
    '.....kkkkkk.....',
    '....kYYYYYYk....',
    '...kYYYwwYYYk...',
    '...kDDDDDDDDk...',
    '..kaaaaaaaaaak..',
    '.kaaakaaaakaaak.',
    '.kaakwkaakwkaak.',
    'kaaaaaappaaaaaak',
    'kaaaaapppppaaaak',
    'kAaaaaappaaaaaAk',
    'kAAaaaaaaaaaaAAk',
    '.kAAAAAAAAAAAAk.',
    '..kwkwk..kwkwk..',
    '...kkk....kkk...',
    '....kkkkkkkk....',
    '..kkYYYwwYYYkk..',
    '.kaaDDDDDDDDaak.',
    'kaakkaaaakkaaaak',
    'kAAaaappppaaaAAk',
    '.kkkkkkkkkkkkkk.',
    '........kkk.k.k.....',
    '......kkzzzkzkzk....',
    '.kkkkkzzwkzzzzzzk...',
    'kzzzzzzzkkzzzzzzzk..',
    'kzZzZzzzzzzzzZzzzzk.',
    'kwkwkwkwzzzzZzzZzzzk',
    'kqqqqqqqqzzzzzzzzzzk',
    '.kwkwkwkqqqqzzzzZzzk',
    '..kkkkkkkqqqqqqzzzk.',
    '........kzzkqqqzzk..',
    '.......kzzkkzzkzzzkk',
    '.......kZZk.kZZkkZZk',
    '......kZZk..kZZk.kk.',
    '......kkk...kkk.....',
    '........kkk.k.k.....',
    '......kkzzzkzkzk....',
    '.kkkkkzzwkzzzzzzk...',
    'kzzzzzzzkkzzzzzzzk..',
    'kzZzZzzzzzzzzZzzzzk.',
    'kwkwkwkwzzzzZzzZzzzk',
    'kqqqqqqqqzzzzzzzzzzk',
    '.kwkwkwkqqqqzzzzZzzk',
    '..kkkkkkkqqqqqqzzzk.',
    '........kzzkqqqzzkkk',
    '........kzzkzzkzzZZk',
    '........kZZkZZkZZkk.',
    '.......kZZkkZZk.kk..',
    '.......kkk..kkk.....',
    '.....kkkkkk.....',
    '...kkzkzzkzkk...',
    '..kzZzzZzzZzzk..',
    '.kzzzzzzzzzzZzk.',
    '.kZzzZzzZzzzzzk.',
    'kzzzzzzzzzZzzzzk',
    'kzZzzzzZzzzzzZzk',
    'kzzzzZzzzzzZzzzk',
    'kzzZzzzzZzzzzzzk',
    '.kzzzzzzzzzzZzk.',
    '.kZzzZzzZzzzzzk.',
    '..kzzzzzzzzZzk..',
    '...kkzZzzzzkk...',
    '.....kkkkkk.....',
    '.....kkkkkk.....',
    '...kkzkzzkzkk...',
    '..kzZzzZzzZzzk..',
    '.kzzzwkzzwkzZzk.',
    '.kZzzkkzzkkzzzk.',
    'kzzzzzzzzzZzzzzk',
    'kzZzzzzZzzzzzZzk',
    'kzzzzZzzzzzZzzzk',
    'kzzZzzzzZzzzzzzk',
    '.kzzzzzzzzzzZzk.',
    '.kZzzZzzZzzzzzk.',
    '..kzzzzzzzzZzk..',
    '...kkzZzzzzkk...',
    '.....kkkkkk.....',
    '......kkkkkkk.....',
    '....kkjjjjjjjkk...',
    '...kjjYjjjjYjjjk..',
    '..kjjjjjjYjjjjjjk.',
    '..kjYjjjjjjjjYjjk.',
    '.kjjjjjYjjjYjjjjjk',
    'kkkkkkkkkkkkkkkkkk',
    'kjYjk.kJJk..kJJk..',
    'kwkjk.kJJk..kJJk..',
    'kjjjjk.kk....kk...',
    '.kkkk.............',
    '..................',
    '..................',
    '......kkkkkkk.....',
    '....kkjjjjjjjkk...',
    '...kjjYjjjjYjjjk..',
    '..kjjjjjjYjjjjjjk.',
    '..kjYjjjjjjjjYjjk.',
    '.kjjjjjYjjjYjjjjjk',
    'kkkkkkkkkkkkkkkkkk',
    'kjYjk..kJJk.kJJk..',
    'kwkjk..kJJk.kJJk..',
    'kjjjjk..kk...kk...',
    '.kkkk.............',
    '..................',
    '..................',
    '......kkkkkkk.....',
    '....kkjjjjjjjkk...',
    '...kjjYjjjjYjjjk..',
    '..kjjjjjjYjjjjjjk.',
    '..kjYjjjjjjjjYjjk.',
    '.kjjjjjYjjjYjjjjjk',
    'kkkkkkkkkkkkkkkkkk',
    '.kJJJJJJJJJJJJJJk.',
    '..kkkkkkkkkkkkkk..',
    'kk..............kk',
    'kBkk..........kkBk',
    '.kBBkk......kkBBk.',
    '..kBBBkk..kkBBBk..',
    '...kBBBBkkBBBBk...',
    '..kkBBBBBBBBBBk...',
    '.kwkBBBBBBBBBBBk..',
    'fkwwBBBBBBBBBBBBkk',
    '.kkwwwBBBBBBBkkBBk',
    '...kkkkBBBBkk..kk.',
    '.......kkkk.......',
    '..................',
    '..................',
    '..................',
    '..................',
    '..................',
    '....kkkkkkkkkk....',
    '..kkBBBBBBBBBBk...',
    '.kwkBBBBBBBBBBBk..',
    'fkwwBBBBBBBBBBBBkk',
    '.kkwwwBBBBBBBkkBBk',
    '...kBBBkkkkBBBk.k.',
    '..kBBkk....kkBBk..',
    '.kkk..........kkk.',
    '..........kk....',
    '.........kTTk...',
    'pp......kTpTkk..',
    '.kp.kkkkTTTTTkk.',
    '..kkTTTTTTTTwkTk',
    '..kTTTTTTTTTTTTk',
    '..kTmTTTTTmTTkpk',
    '...kmmmmmmmmmk..',
    '...kk.kk.kk.kk..',
    '................',
    '..........kk....',
    'p........kTTk...',
    '.p......kTpTkk..',
    '..pkkkkkTTTTTkk.',
    '..kkTTTTTTTTwkTk',
    '..kTTTTTTTTTTTTk',
    '..kTmTTTTTmTTkpk',
    '...kmmmmmmmmmk..',
    '..kk...kkkk.....',
    '................',
    '..k.k.k..k.k.k..',
    '.kPkPkPkkPkPkPk.',
    'kPPPPPPkkPPPPPPk',
    'kPlPPPRkkRPPPlPk',
    'kPPPPRRkkRRPPPPk',
    'kPlPRRwkkwRRPlPk',
    'kPPPRRRkkRRRPPPk',
    'kPlPPRRkkRRPPlPk',
    'kPPPPPRkkRPPPPPk',
    '.kPPPPPkkPPPPPk.',
    '..kkkkkkkkkkkk..',
    '.......kNk......',
    '.......kNk......',
    '..kkk..kNk......',
    '.knnnk.kNk.kkk..',
    'knnnnnkkNkknnnk.',
    '.kknnnnkNknnnnnk',
    '...kknnNNnnnkk..',
    '.....kkNNkkk....',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '................',
    '................',
    '....kkkkkkkk....',
    '...kPPPPPPPPk...',
    '..kPlPkPPkPlPk..',
    '..kPPkPkkPkPPk..',
    '..kPlPkPPkPlPk..',
    '...kPPPPPPPPk...',
    '....kkkkkkkk....',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '..kkk..kNk......',
    '.knnnk.kNk.kkk..',
    'knnnnnkkNkknnnk.',
    '.kknnnnkNknnnnnk',
    '...kknnNNnnnkk..',
    '.....kkNNkkk....',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '.......kNk......',
    '..kkk...........kkkk....',
    '.kLLLkk.......kkLLLLkk..',
    'kLLLLLLkk...kkLLLLLwkLk.',
    'kLiLkLLLLkkkLLLLLLLkkLLk',
    '.kkk.kLLLLLLLLLiLLLLLLLk',
    '......kkLLLLLiLLkkkkkkk.',
    '........kkkkkkkk........',
    '........................',
    '........................',
    '.kkk......kkkkkk........',
    'kLLLkk..kkLLLLLLkk.kkk..',
    'kLiLLLkkLLLLiLLLLkkLwkk.',
    '.kkLLLLLLLiLLkkLLLLLkkLk',
    '...kkLLLLLLkk..kkLLLLLLk',
    '.....kkkkkk......kkkkkk.',
    '........................',
    '......kkkk......',
    '.....kYYYYk.....',
    '......kkkk......',
    '....kkkkkkkk....',
    '...kmmmmmmmmk...',
    '...kmrrmmrrmk...',
    '...kmrrmmrrmk...',
    '...kmmmmmmmmk...',
    '...kmMkMkMkmk...',
    '...kkkkkkkkkk..k',
    '..klllllllllkkMk',
    '.kllulllllulkMMk',
    '.klllulllullkk.k',
    '.kllllluulllk...',
    '.klllllllllMk...',
    '.kllllllllMMk...',
    '..kMMMMMMMMk....',
    '...kmmk.kmmk....',
    '...kmmk.kmmk....',
    '...kmmk.kmmk....',
    '..kMMMk.kMMMk...',
    '.kMMMMk.kMMMMk..',
    '.kkkkkk.kkkkkk..',
    '................',
    '......kkkk......',
    '.....kYYYYk.....',
    '......kkkk......',
    '....kkkkkkkk....',
    '...kmmmmmmmmk...',
    '...kmrrmmrrmk...',
    '...kmrrmmrrmk...',
    '...kmmmmmmmmk...',
    '...kmMkMkMkmk...',
    '...kkkkkkkkkk.kk',
    '..klllllllllkkMk',
    '.kllulllllulkMk.',
    '.klllulllullkk..',
    '.kllllluulllk...',
    '.klllllllllMk...',
    '.kllllllllMMk...',
    '..kMMMMMMMMk....',
    '..kmmk...kmmk...',
    '.kmmk.....kmmk..',
    '.kmmk.....kmmk..',
    'kMMMk.....kMMMk.',
    'kMMMMk....kMMMMk',
    'kkkkkk....kkkkkk',
    '................',
    '........kkkkk...........',
    '......kkQQQQQkk..kkkk...',
    '....kkQQQQQQQQQkkQQQQk..',
    '...kQQQQQQQQQQQQQQQQQQk.',
    '..kQQQQQQQQQQQQQQQQQQQQk',
    '.kQQQkkkQQQQQQkkkQQQQQQk',
    'kQQQQkwkkQQQQkkwkQQQQQQk',
    'kQQQQkkkkQQQQkkkkQQQQQk.',
    'kQQQQQQQQQQQQQQQQQQQQQk.',
    'kQQQQQQQkkkkkkQQQQQQQQk.',
    '.kQQQQQkQQQQQQkQQQQQQk..',
    '..kkQQQQQQQQQQQQQQkkk...',
    '....kkkkQQQQQQkkkk......',
    '........kkkkkk..........',
    '........................',
    '........................',
    '........kkkkk...........',
    '......kkQQQQQkk..kkkk...',
    '....kkQQQQQQQQQkkQQQQk..',
    '...kQQQQQQQQQQQQQQQQQQk.',
    '..kQQQQQQQQQQQQQQQQQQQQk',
    '.kQQQkkkkQQQQkkkkQQQQQQk',
    'kQQQQkwkkQQQQkwkkQQQQQQk',
    'kQQQQQkkQQQQQQkkQQQQQQk.',
    'kQQQQQQQQQQQQQQQQQQQQQk.',
    'kQQQQQQQQkkkkQQQQQQQQQk.',
    '.kQQQQQQkQQQQkQQQQQQQk..',
    '..kkQQQQQQQQQQQQQQkkk...',
    '....kkkkQQYQQQkkkk......',
    '........kkYkkk..........',
    '.........Y..............',
    '........................',
    '..kkkk..',
    '.kfffFk.',
    'kffrrfFk',
    'kfrKKrfk',
    'kfrKKrfk',
    'kffrrffk',
    '.kRffRk.',
    '..kkkk..',
    '..kkkk..',
    '.kFfffk.',
    'kFfrrffk',
    'kfrKKrfk',
    'kfrKKrfk',
    'kffrrfFk',
    '.kRffRk.',
    '..kkkk..',
    '.kk.......',
    'krrk......',
    'kr.rk.....',
    '.krrrk....',
    '..krrrk...',
    '...krrrk..',
    '....krrrk.',
    '.....krr.k',
    '......krrk',
    '.......kk.',
    '.......kk.',
    '......krrk',
    '.....krr.k',
    '....krrrk.',
    '...krrrk..',
    '..krrrk...',
    '.krrrk....',
    'kr.rk.....',
    'krrk......',
    '.kk.......',
    '.kkk......',
    'klllk.....',
    'kl.wlk....',
    'klwllk....',
    '.kllmlk...',
    '...kmmlk..',
    '....kmmlk.',
    '.....kmmlk',
    '......kmMk',
    '.......kk.',
    '......kkk.',
    '.....kwllk',
    '....kl.llk',
    '....kllwlk',
    '...klmllk.',
    '..klmmk...',
    '.klmmk....',
    'klmmk.....',
    'kMmk......',
    '.kk.......',
    '...kkkk...',
    '..kffffk..',
    '.kfFwffrk.',
    'kffwfffrrk',
    'kfffffrrrk',
    'kffffrrrRk',
    'kfffrrrRRk',
    '.kfrrrRRk.',
    '..kRRRRk..',
    '...kkkk...',
    '....kkk..kkk....',
    '..kkwwwkkwwwkk..',
    '.kwwwwwwwlwwwwk.',
    'kwwlwwwwwwwwlwwk',
    'kwwwwwlwwwwwwwwk',
    '.kwwwwwwwwlwwwk.',
    '..kkwwwkkwwwkk..',
    '....kkk..kkk....',
    '..........kkkkkkkkk.............',
    '..........kBBBBBBBk.............',
    '..........kBBBBBBBk.............',
    '..........kRRRRRRRk.............',
    '.......kkkkBBBBBBBkkkk..........',
    '........kkkkkkkkkkkkk...........',
    '.....kkkzzzzzzzzzzzzzk..........',
    '...kkzzzzzwwkzzzzzzzzzk.........',
    '.kkzzzzzzzwkkzzzzZzzzzzk........',
    'kzzzzzzzzzzzzzzzzzzzzzzk........',
    'kZzzZzzZzzzzzzzzzzzzzzzk........',
    'kwkwkwkwkwzzzzzzZzzzzzzk........',
    'kqqqqqqqqqqzzzzzzzzzzzk.........',
    '.kwkwkwkwkqqqqzzzzzzzk..........',
    '..kkkkkkkkkkqqqzzzzzk.kk........',
    '..........krrqqqzzzzkkzzk.......',
    '.........krrrrqqqqzzzzzzk.......',
    '........krrrrrrqqqqzzzzk........',
    '.......krrrrrrrqqqqzzzk.........',
    '......kRrrrrrrrrqqqqzzk.........',
    '......kRRrrrrrrrqqqqzzzk........',
    '......kRRrrrrrrrrqqqzzzzk.......',
    '......kRRRrrrrrrrqqqzzzzzk......',
    '.......kRRrrrrrrrrqqzzzzzzkk....',
    '.......kRRRrrrrrrrrkzzzzzzzzk...',
    '........kRRRRrrrrrkzzkkzzzzzzk..',
    '.........kkkRRRRRkzzzk.kkzzzzzk.',
    '...........kzzzkkkzzzk...kkzzzzk',
    '..........kzzzk..kzzzk.....kkzzk',
    '.........kZZZk...kZZZk.......kkk',
    '........kwkwkk..kwkwkk..........',
    '........kkkkk...kkkkk...........',
    '..........kkkkkkkkk.............',
    '..........kBBBBBBBk.............',
    '..........kBBBBBBBk.............',
    '..........kRRRRRRRk.............',
    '.......kkkkBBBBBBBkkkk..........',
    '........kkkkkkkkkkkkk...........',
    '.....kkkzzzzzzzzzzzzzk..........',
    '...kkzzzzzwwkzzzzzzzzzk.........',
    '.kkzzzzzzzwkkzzzzZzzzzzk........',
    'kzzzzzzzzzzzzzzzzzzzzzzk........',
    'kZzzZzzZzzzzzzzzzzzzzzzk........',
    'kwkwkwkwkwzzzzzzZzzzzzzk........',
    '.kkkkkkkkkkzzzzzzzzzzzk.........',
    '..kRRRRRRRkzzzzzzzzzzk..........',
    '.kwkwkwkwkqqqqqzzzzzk.kk........',
    'kqqqqqqqqqqqqqqzzzzzkkzzk.......',
    '.kkkkkkkkkrrrqqqqzzzzzzzk.......',
    '........krrrrrrqqqqzzzzk........',
    '.......krrrrrrrqqqqzzzk.........',
    '......kRrrrrrrrrqqqqzzk.........',
    '......kRRrrrrrrrqqqqzzzk........',
    '......kRRrrrrrrrrqqqzzzzk.......',
    '......kRRRrrrrrrrqqqzzzzzk......',
    '.......kRRrrrrrrrrqqzzzzzzkk....',
    '.......kRRRrrrrrrrrkzzzzzzzzk...',
    '........kRRRRrrrrrkzzkkzzzzzzk..',
    '.........kkkRRRRRkzzzk.kkzzzzzk.',
    '...........kzzzkkkzzzk...kkzzzzk',
    '..........kzzzk..kzzzk.....kkzzk',
    '.........kZZZk...kZZZk.......kkk',
    '........kwkwkk..kwkwkk..........',
    '........kkkkk...kkkkk...........',
    '...........kkkkk................',
    '..........kMMMMMk...............',
    '...........kMMMk................',
    '...........kMMMk.......kkk......',
    '...........kMMMk......kwlwk.....',
    '......kkkkkkMMMkkkkk..kwlwk.....',
    '....kkeeeeeeeeeeeeeekkkkkk......',
    '...keeEEeeeeeeeeeeEEeek.........',
    '..keekkkkeeeeeekkkkkeeek........',
    '..kekwwwkkeeeekkwwwkkeek........',
    '..kekwkwwkeeeekwwkwkkeek........',
    '..keekkkkeeeeeekkkkkeeekkkkk....',
    '..keeeeeeeekkeeeeeeeeeekmmmmk...',
    '..kEeeeeeeekkeeeeeeeeEekmllmk...',
    '..kEEeeekkkkkkkkeeeeEEekmmmmk...',
    '..kEEeekrRrRrRrRkeeeEEekkkkk....',
    '..kEEEekRrRrRrRrkeeEEEek........',
    '..kdddddkkkkkkkkddddddddk.......',
    '..kDDDDDDDDDDDDDDDDDDDDDk.......',
    '..kEEeeeeeeeeeeeeeeeeEEEk.......',
    '..kEEEeeeeeeeeeeeeeeeEEEk.......',
    '...kEEEEEEEEEEEEEEEEEEEk........',
    '....kkkkkkkkkkkkkkkkkkk.........',
    '....kMMk.kmmmmk..kMMk...........',
    '...kMMMMkkmllmk.kMMMMk..........',
    '..kMlllMMkmmmk.kMlllMMk.........',
    '..kMlKlMMk.kk..kMlKlMMk.........',
    '..kMlllMMk.....kMlllMMk.........',
    '...kMMMMk.......kMMMMk..........',
    '....kkkk.........kkkk...........',
    '................................',
    '................................',
    '..........kkkk..kkk.............',
    '.........kwwwwkkwwwk............',
    '..........kkwwwwwkk.............',
    '...........kMMMk.......kkk......',
    '...........kMMMk......kwlwk.....',
    '......kkkkkkMMMkkkkk..kwlwk.....',
    '....kkeeeeeeeeeeeeeekkkkkk......',
    '...keeEEeeeeeeeeeeEEeek.........',
    '..keekkkkeeeeeekkkkkeeek........',
    '..kekwwwkkeeeekkwwwkkeek........',
    '..kekwKwwkeeeekwwKwkkeek........',
    '..keekkkkeeeeeekkkkkeeekkkkk....',
    '..keeeeeeeekkeeeeeeeeeekmmmmk...',
    '..kEeeeeeeekkeeeeeeeeEekmllmk...',
    '..kEEeekkkkkkkkkkeeeEEekmmmmk...',
    '..kEEeekrRrRrRrRrkeeEEekkkkk....',
    '..kEEEekkkkkkkkkkeeEEEek........',
    '..kdddddddddddddddddddddk.......',
    '..kDDDDDDDDDDDDDDDDDDDDDk.......',
    '..kEEeeeeeeeeeeeeeeeeEEEk.......',
    '..kEEEeeeeeeeeeeeeeeeEEEk.......',
    '...kEEEEEEEEEEEEEEEEEEEk........',
    '....kkkkkkkkkkkkkkkkkkk.........',
    '.....kMMk.kmmmmk..kMMk..........',
    '....kMMMMkkmllmk.kMMMMk.........',
    '...kMlllMMkmmmk.kMlllMMk........',
    '...kMlKlMMk.kk..kMlKlMMk........',
    '...kMlllMMk.....kMlllMMk........',
    '....kMMMMk.......kMMMMk.........',
    '.....kkkk.........kkkk..........',
    '................................',
    '................................',
    '.....kkkkkk.....',
    '...kkddddddkk...',
    '..kddwwddddddk..',
    '.kddwwwwddYYddk.',
    '.kdddwwddYYYYdk.',
    'kddddddddYYYYddk',
    'kdYYdddddddddddk',
    'kdYYYddwwdddDddk',
    'kDDdddwwwwddDDDk',
    '.kkkkkkkkkkkkkk.',
    '....kttttttk....',
    '...kttkttkttk...',
    '...kttkttkttk...',
    '...ktttttttSk...',
    '....kSSSSSSk....',
    '.....kkkkkk.....',
    '.....kkkkkk.....',
    '...kkuuuuuukk...',
    '..kuuwwuuuuuuk..',
    '.kuuwwwwuuiiuuk.',
    '.kuuuwwuuiiiiuk.',
    'kuuuuuuuuiiiiuuk',
    'kuiiuuuuuuuuuuuk',
    'kuiiiuuwwuuuUuuk',
    'kUUuuuwwwwuuUUUk',
    '.kkkkkkkkkkkkkk.',
    '....kttttttk....',
    '...kttkttkttk...',
    '...kttkttkttk...',
    '...ktttttttSk...',
    '....kSSSSSSk....',
    '.....kkkkkk.....',
    '.....kkkkkk.....',
    '...kkvvvvvvkk...',
    '..kvvxxvvvvvvk..',
    '.kvvxxxxvvxxvvk.',
    '.kvvvxxvvxxxxvk.',
    'kvvvvvvvvxxxxvvk',
    'kvxxvvvvvvvvvvvk',
    'kvxxxvvxxvvvVvvk',
    'kVVvvvxxxxvvVVVk',
    '.kkkkkkkkkkkkkk.',
    '....kttttttk....',
    '...kttRttRttk...',
    '...ktttRRtttk...',
    '...kttRttRtSk...',
    '....kSSSSSSk....',
    '.....kkkkkk.....',
    '...kkk..........',
    '..kllmk.........',
    '.klk.lmk........',
    '.klk..kk........',
    '.kllk.kk........',
    '..kllkllk.......',
    '...kllllmk......',
    '....kkmlmmk.....',
    '.......kmlmk....',
    '........kmlmk...',
    '.........kmlmk..',
    '..........kmlmk.',
    '...........kmmMk',
    '............kMMk',
    '.............kk.',
    '................',
    '.......kk.......',
    '......kYYk......',
    '......kYYk......',
    '.....kYwwYk.....',
    'kkkkkkYwwYkkkkkk',
    'kYYYYYYwwYYYYYYk',
    '.kYYYYwwwwYYYYk.',
    '..kYYwwwwwwYYk..',
    '...kYYwwwwYYk...',
    '...kYYYwwYYYk...',
    '..kYYYYYYYYYYk..',
    '..kYYYkkkkYYYk..',
    '.kYYYk....kYYYk.',
    '.kYYk......kYYk.',
    'kYkk........kkYk',
    'kk............kk',
    '.......kk.......',
    '......kddk......',
    '......kddk......',
    '.....kdYYdk.....',
    'kkkkkkdYYdkkkkkk',
    'kddddddYYddddddk',
    '.kddddYYYYddddk.',
    '..kddYYYYYYddk..',
    '...kddYYYYddk...',
    '...kdddYYdddk...',
    '..kddddddddddk..',
    '..kdddkkkkdddk..',
    '.kdddk....kdddk.',
    '.kddk......kddk.',
    'kdkk........kkdk',
    'kk............kk',
    '..kkkk..........',
    '.kddddk.........',
    'kddkkddk........',
    'kdk..kdk........',
    'kdk..kdk........',
    'kddkkddk........',
    '.kdddddkkkkkkk..',
    '..kkkddddddddk..',
    '.....kDDkdkdkk..',
    '.....kk.kdkdk...',
    '.........kk.k...',
    '................',
    '................',
    '................',
    '................',
    '................',
    '..kkkk..',
    '.kdYYdk.',
    'kdYwYDdk',
    'kdYwdDdk',
    'kdYwdDdk',
    'kdYwdDdk',
    'kdYYdDdk',
    'kdYddDdk',
    '.kdDDdk.',
    '..kkkk..',
    '...kk...',
    '..kdYk..',
    '..kYwk..',
    '..kYdk..',
    '..kYdk..',
    '..kYdk..',
    '..kYdk..',
    '..kYdk..',
    '..kdDk..',
    '...kk...',
    '.kkkk.',
    'kffrrk',
    'kfrrRk',
    'kfrRRk',
    '.kkkk.',
    '......',
    '...kk..kk...',
    '..kwwkkwwk..',
    '.kwwwwwlwwk.',
    'kwwlwwwwwwwk',
    'kwwwwwwwlwk.',
    '.kwwlwwwwwk.',
    '..kkwwwwkk..',
    '....kkkk....',
    'kkkkkkkkkkkkkkk.',
    'kcccccccccccck..',
    'kcccwwccccck....',
    'kccwkwcccck.....',
    'kcccwwwccck.....',
    'kcccccwwck......',
    'kccccccwk.......',
    'kcccccck........',
    'kccccck.........',
    'kcccck..........',
    'kccck...........',
    'kcck............',
    'kck.............',
    'kk..............',
    '..kkkk..',
    '.kfYYfk.',
    'kfYwwYfk',
    'kfYwwYfk',
    'kffYYffk',
    '.kRffRk.',
    '..kkkk..',
    '........',
    '.kkkk.',
    'kdYYdk',
    'kYwdDk',
    'kYwdDk',
    'kYddDk',
    'kdYYdk',
    '.kkkk.',
    '.kkk.....',
    'kdkdk....',
    'kdkdkkkk.',
    'kdddddddk',
    '.kkkdkdk.',
    '....k.k..',
    '.........',
    '..kkkkk..',
    '.kcccccck',
    'kCCCCCCCk',
    '.khssswk.',
    '.khsssssk',
    '..kSSSSk.',
    '...kkkk..',
    '.kk.',
    'kwik',
    'kiik',
    '.kk.',
    'W',
    'W',
    'W',
    'W',
    'W',
    'W',
    '.w.',
    'www',
    '.w.',
    '.ff.',
    'fffR',
    '.fR.');
  { lettres des dessins -> couleurs (rouge, vert, bleu) }
  PalLet : String[52] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  PalRGB : Array[0..51] Of LongInt = (
    5522488, 2764356, 1074280, 10251792, 5911576, 16757820, 7238268, 13114960, 2788502, 7236154, 0, 6969524,
    5659752, 2256940, 10247704, 8293524, 6186104, 9967130, 12878944, 9343644, 1981580, 5907576, 11847900,
    16774344, 16767036, 3041826, 9206382, 6305818, 2007206, 15119400, 9329202, 16091686, 11580604, 4598294,
    7920880, 3813410, 1314844, 13817566, 9475746, 5027912, 14718000, 16095924, 15787660, 15217194, 15775888,
    15124630, 3963100, 10111688, 16777215, 10282566, 16441952, 7255100);

{ ==================================================================== }
{ Couleurs et tuiles (dessinees par le programme selon le theme)        }
{ ==================================================================== }

Const
  { couleurs des tuiles (0..127) }
  P_SKY = 0;                                  { 0..23 : ciel (haut -> bas) }
  P_GR = 32;                                  { 32..39 : sol (dessus clair, moyen, fonce ; terre...) }
  P_BR = 40;                                  { 40..43 : briques ; 44..47 : bloc dur }
  P_QB = 48;                                  { 48..53 : bloc a surprise }
  P_US = 54;                                  { 54..56 : bloc vide }
  P_PI = 57;                                  { 57..63 : tuyau gris (clair -> fonce) }
  P_ST = 64;                                  { 64..67 : pierre }
  P_CO = 68;                                  { 68..71 : corail, eau }
  P_LA = 72;                                  { 72..75 : lave }
  P_FO = 76;                                  { 76..79 : feuillage, tronc }
  P_CL = 80;                                  { 80..83 : nuages }
  P_HI = 84;                                  { 84..87 : collines, buissons }
  P_WD = 88;                                  { 88..91 : bois, poutrelles }
  P_MI = 92;                                  { 92..95 : etoiles, lune, fenetres, flammes }
  P_CR = 96;                                  { 96..99 : cristaux, grille }
  P_PB = 100;                                 { 100..103 : tuyaux du fond }
  P_PS = 104;                                 { 104..111 : station de pompage (fin du niveau) }
  P_SK2 = 112;                                { 112..127 : ciel de l'eclair }
  NAtl = 27 + 92;
  { couleurs des themes : ciel haut, milieu, bas ; herbe claire, foncee ;
    terre claire, foncee ; brique claire, foncee, joint ; feuillage clair,
    fonce ; colline claire, foncee ; nuage clair, ombre }
  ThC : Array[0..159] Of LongInt = (
    $4C9CEC, $86C2F6, $C4E6FF, $7CD84C, $3A9A30, $CC8C4C, $8A5428, $CC6A34, $8A3A1C, $4A200E, $5CC850, $2E7A2C,
    $92DA7C, $4CA04A, $FFFFFF, $C6DCF2,
    $232A40, $46506A, $7A8498, $4E8E4A, $2A5A30, $7A6450, $4A3A2E, $8A5A46, $5A3428, $2A1610, $3E7A4A, $22482C,
    $4E7A58, $2E4E3A, $A0A8BA, $5E667A,
    $0C171C, $122428, $1C3236, $5E8070, $34504A, $44564E, $262E2C, $3E7672, $244644, $0E1C1C, $3E8A5A, $1E4A30,
    $3A5A56, $22383A, $8AA0A0, $4A5A5A,
    $1E62B4, $16468A, $0C2A5E, $E8D49A, $B49A5E, $A08A5A, $6E5A38, $D27A64, $8E4434, $4A2018, $3EA060, $1E6040,
    $2E6E8E, $1A4466, $9AC8F0, $5A8AC0,
    $0E0A12, $1A1018, $2E161A, $A49EAA, $64606E, $787482, $46424E, $8A8292, $54505E, $221E28, $5A5464, $34303C,
    $3C3644, $221E28, $8A8292, $54505E,
    $080C2A, $1E1E4C, $3E2E62, $3C7A5A, $1E4A3A, $5A4A62, $382E40, $6A5A9A, $3E3466, $1C1838, $2E6A5A, $1A3E36,
    $3A5A6E, $22384A, $767AA6, $40447A,
    $5A3C8C, $D86A8A, $FFB45A, $A2B44E, $5E7A30, $B4704A, $7A4428, $C85A46, $8A3428, $461810, $D2A442, $8A6A20,
    $B47A8A, $7A4A6A, $FFD6B8, $E0A08A,
    $8CACD6, $B8CCE6, $E8F0F8, $FFFFFF, $C4D6EA, $8A7A8A, $5A4E5E, $9A6A5A, $6A4438, $3A2218, $E8F2FC, $7AA0BC,
    $F2F8FF, $B4C8E0, $FFFFFF, $C8D2E0,
    $6EAEE6, $A8CCE8, $F2DCB2, $D2A040, $8A6420, $9A5E34, $643A1E, $B45A2E, $7A361A, $3A1A0C, $EE7C2A, $A8401A,
    $DAA654, $9A6A2E, $FFF8EA, $E6D2B4,
    $120C1C, $1E1628, $2E2238, $7E628E, $4A3A5A, $4E3E5E, $2E2438, $6A4E7A, $3E2E4A, $1A1222, $4AA08C, $26604E,
    $5A4A6E, $362A44, $9A8AB4, $5A4E70);

Var
  Atl : Array[0..NAtl * 1024 - 1] Of Byte;     { tuiles 32 x 32 (deja doublees) }
  TA : Array[0..255] Of Byte;                  { tuile en cours (16 x 16) }
  SkyIdx : Array[0..351] Of Byte;              { couleur du ciel de chaque ligne }
  ThDrawn, ThCur : LongInt;
  PalSky : Array[0..23] Of LongInt;            { ciel normal (l'eclair le change) }

Procedure SetPal(I, C : LongInt); Register;
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, Gr, B : LongInt;
Begin
  If D <= 0 Then D := 1;
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  Gr := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (Gr Shl 8) Or B;
End;

{ couleurs des lettres des dessins (fixes) }
Var
  { dessin des personnages (demande 315) : lettre de chaque point des
    dessins (ArtR) et couleur de chaque lettre pour les quatre jeux de
    couleurs (0 normal, 1 mecanicien, 2 et 3 etoile ; -1 : transparent) }
  ArtPx : Array[0..938 * 32 - 1] Of Byte;
  ColTab : Array[0..4 * 128 - 1] Of LongInt;

Procedure InitSprPal;
Var I, K, Col, B : LongInt;
Begin
  For I := 0 To 127 Do CMap[I] := -1;
  For I := 1 To Length(PalLet) Do
  Begin
    SetPal(C_SPR + I - 1, PalRGB[I - 1]);
    CMap[Ord(PalLet[I])] := C_SPR + I - 1;
  End;
  { Lorenzo mecanicien : chandail blanc, salopette bleu acier, casquette
    rouge ; Lorenzo a l'etoile : deux jeux de couleurs vives }
  For K := 0 To 10 Do
  Begin
    SetPal(C_LMECA + K, PalRGB[Pos(Copy('sSgGoOcCbhy', K + 1, 1), PalLet) - 1]);
    SetPal(C_LSTAR1 + K, PalRGB[Pos(Copy('sSgGoOcCbhy', K + 1, 1), PalLet) - 1]);
    SetPal(C_LSTAR2 + K, PalRGB[Pos(Copy('sSgGoOcCbhy', K + 1, 1), PalLet) - 1]);
  End;
  SetPal(C_LMECA + 2, $F4F4F4); SetPal(C_LMECA + 3, $B4B8C8); SetPal(C_LMECA + 4, $4A7AC8);
  SetPal(C_LMECA + 5, $2A4A8A); SetPal(C_LMECA + 6, $D8382E); SetPal(C_LMECA + 7, $8A1E18);
  SetPal(C_LSTAR1 + 2, $FFF07A); SetPal(C_LSTAR1 + 3, $E0B020); SetPal(C_LSTAR1 + 4, $F05AA0);
  SetPal(C_LSTAR1 + 5, $A02A6A); SetPal(C_LSTAR1 + 6, $FFFFFF); SetPal(C_LSTAR1 + 7, $B4B4B4);
  SetPal(C_LSTAR2 + 2, $7AF0FF); SetPal(C_LSTAR2 + 3, $20A0C0); SetPal(C_LSTAR2 + 4, $9AF05A);
  SetPal(C_LSTAR2 + 5, $4A9A2A); SetPal(C_LSTAR2 + 6, $FFD23C); SetPal(C_LSTAR2 + 7, $B48A10);
  For K := 0 To 3 Do
    For I := 0 To 127 Do
    Begin
      Col := CMap[I];
      If (K <> 0) And (Col >= 0) Then
      Begin
        B := Pos(Chr(I), 'sSgGoOcCbhy');
        If B > 0 Then
        Begin
          If K = 1 Then Col := C_LMECA + B - 1 Else If K = 2 Then Col := C_LSTAR1 + B - 1
          Else Col := C_LSTAR2 + B - 1;
        End;
      End;
      ColTab[K * 128 + I] := Col;
    End;
  For I := 0 To 937 Do
    For K := 0 To 31 Do
      If K < Length(ArtR[I]) Then ArtPx[I * 32 + K] := Ord(ArtR[I][K + 1]) And 127 Else ArtPx[I * 32 + K] := 0;
End;

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_INK, $14101C); SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000);
  SetPal(C_HUD, $1A1E34); SetPal(C_HUDT, $F2F2F6); SetPal(C_HUDY, $FFD84A); SetPal(C_HUDD, $8C94B8);
  SetPal(C_SHADOW, $07060C);
  InitSprPal;
  ThDrawn := -1;
End;

{ ---- tuile en cours : 16 x 16 points de dessin ---- }

Procedure TClr;
Begin
  FillChar(TA, SizeOf(TA), C_TRANS);
End;

Procedure TP(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < 16) And (Y >= 0) And (Y < 16) Then TA[Y * 16 + X] := C;
End;

Procedure TF(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do TP(X, Y, C);
End;

{ petit hasard fixe (motifs de la terre, de la pierre) }
Function Hash(X, Y, S : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  H := (X * 73856093) Xor (Y * 19349663) Xor (S * 83492791);
  H := (H Xor (H Shr 13)) * 1274126177;
  Hash := (H Shr 16) And 255;
End;

{ range la tuile en cours (doublee) dans l'atlas, case N }
Procedure TStore(N : LongInt);
Var X, Y, C, B : LongInt;
Begin
  B := N * 1024;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      C := TA[Y * 16 + X];
      Atl[B + Y * 64 + X * 2] := C; Atl[B + Y * 64 + X * 2 + 1] := C;
      Atl[B + Y * 64 + 32 + X * 2] := C; Atl[B + Y * 64 + 32 + X * 2 + 1] := C;
    End;
End;

{ terre : couleur de fond et cailloux }
Procedure Soil(Y0 : LongInt);
Var X, Y, H : LongInt;
Begin
  For Y := Y0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X, Y, 7);
      If H < 20 Then TP(X, Y, P_GR + 3)
      Else If H < 44 Then TP(X, Y, P_GR + 4)
      Else If H < 52 Then TP(X, Y, P_GR + 7)
      Else TP(X, Y, P_GR + 5);
    End;
  { quelques cailloux }
  TF(3, Y0 + 3, 4, Y0 + 4, P_GR + 6); TP(3, Y0 + 3, P_GR + 3);
  If Y0 + 9 <= 15 Then
  Begin
    TF(10, Y0 + 8, 12, Y0 + 9, P_GR + 6); TP(10, Y0 + 8, P_GR + 3);
  End;
End;

Procedure DrawGTop;
Var X, H : LongInt;
Begin
  Soil(4);
  For X := 0 To 15 Do
  Begin
    TP(X, 0, P_GR); TP(X, 1, P_GR);
    If ((X + 1) Mod 3) = 0 Then TP(X, 1, P_GR + 1);
    TP(X, 2, P_GR + 1);
    H := Hash(X, 3, 3);
    If H < 120 Then TP(X, 3, P_GR + 1) Else TP(X, 3, P_GR + 2);
    If (X Mod 4) = 1 Then TP(X, 4, P_GR + 2);
  End;
  If ThCur = TH_SNOW Then
    For X := 0 To 15 Do
      If (X Mod 5) = 2 Then TP(X, 4, P_GR + 1);
End;

Procedure DrawBrick(Base : LongInt);
Var X, Y, Off : LongInt;
Begin
  TF(0, 0, 15, 15, Base + 1);
  For Y := 0 To 3 Do
  Begin
    TF(0, Y * 4 + 3, 15, Y * 4 + 3, Base + 3);
    If (Y Mod 2) = 0 Then Off := 2 Else Off := 6;
    For X := 0 To 15 Do
      If ((X + 16 - Off) Mod 8) = 0 Then TF(X, Y * 4, X, Y * 4 + 2, Base + 3);
    For X := 0 To 15 Do
      If ((X + 16 - Off) Mod 8) <> 0 Then
      Begin
        TP(X, Y * 4, Base);
        If ((X + 16 - Off) Mod 8) = 7 Then TF(X, Y * 4, X, Y * 4 + 2, Base + 2);
      End;
  End;
End;

Procedure DrawHard;
Var I : LongInt;
Begin
  TF(0, 0, 15, 15, P_BR + 5);
  For I := 0 To 15 Do
  Begin
    TP(I, 0, P_BR + 4); TP(0, I, P_BR + 4); TP(I, 1, P_BR + 4); TP(1, I, P_BR + 4);
    TP(I, 15, P_BR + 7); TP(15, I, P_BR + 7); TP(I, 14, P_BR + 6); TP(14, I, P_BR + 6);
  End;
  TF(4, 4, 11, 11, P_BR + 6); TF(5, 5, 11, 11, P_BR + 5); TF(5, 5, 10, 5, P_BR + 4);
End;

{ bloc a surprise : caisse doree rivetee avec un ecrou au milieu }
Procedure DrawQ(Used : Boolean);
Var I, B : LongInt;
Begin
  If Used Then B := P_US Else B := P_QB;
  TF(0, 0, 15, 15, C_INK);
  TF(1, 1, 14, 14, B + 1);
  For I := 1 To 14 Do
  Begin
    TP(I, 1, B); TP(1, I, B);
    TP(I, 14, B + 2); TP(14, I, B + 2);
  End;
  If Used Then
  Begin
    TF(6, 6, 9, 9, B + 2);
    TP(3, 3, B + 2); TP(12, 3, B + 2); TP(3, 12, B + 2); TP(12, 12, B + 2);
    Exit;
  End;
  { rivets }
  TP(3, 3, P_QB + 3); TP(12, 3, P_QB + 3); TP(3, 12, P_QB + 3); TP(12, 12, P_QB + 3);
  { ecrou hexagonal }
  TF(6, 4, 9, 4, C_INK); TF(5, 5, 10, 5, C_INK);
  TF(4, 6, 11, 9, C_INK); TF(5, 10, 10, 10, C_INK); TF(6, 11, 9, 11, C_INK);
  TF(6, 5, 9, 5, P_QB + 4); TF(5, 6, 10, 9, P_QB + 4); TF(6, 10, 9, 10, P_QB + 5);
  TF(9, 6, 10, 9, P_QB + 5);
  TF(7, 7, 8, 8, C_INK);
End;

{ tuyau gris : la bride du haut et le corps (deux tuiles de large) }
Function PipeShade(X : LongInt) : LongInt; Register;
Begin
  If X < 2 Then PipeShade := 4
  Else If X < 5 Then PipeShade := 1
  Else If X < 9 Then PipeShade := 0
  Else If X < 14 Then PipeShade := 1
  Else If X < 20 Then PipeShade := 2
  Else If X < 25 Then PipeShade := 3
  Else If X < 29 Then PipeShade := 4
  Else PipeShade := 5;
End;

Procedure DrawPipe(Part : LongInt);
Var X, Y, GX, Top : LongInt;
Begin
  TClr;
  Top := Ord((Part = T_PTL) Or (Part = T_PTR));
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If (Part = T_PTL) Or (Part = T_PBL) Then GX := X Else GX := X + 16;
      If Top <> 0 Then
      Begin
        If (Y = 0) Or (Y = 13) Or (GX = 0) Or (GX = 31) Then TP(X, Y, C_INK)
        Else If Y < 13 Then TP(X, Y, P_PI + PipeShade(GX))
        Else If (GX >= 2) And (GX <= 29) Then
        Begin
          If (GX = 2) Or (GX = 29) Then TP(X, Y, C_INK) Else TP(X, Y, P_PI + 6);
        End;
      End
      Else If (GX >= 2) And (GX <= 29) Then
      Begin
        If (GX = 2) Or (GX = 29) Then TP(X, Y, C_INK) Else TP(X, Y, P_PI + PipeShade(GX));
      End;
    End;
  If Top <> 0 Then
  Begin
    { boulons de la bride }
    For X := 0 To 15 Do
    Begin
      If (Part = T_PTL) Then GX := X Else GX := X + 16;
      If (GX = 4) Or (GX = 15) Or (GX = 26) Then
      Begin
        TF(X, 5, X + 1, 6, P_PI + 5); TP(X, 5, P_PI);
      End;
    End;
    For X := 0 To 15 Do TP(X, 1, P_PI);
    For X := 0 To 15 Do TP(X, 12, P_PI + 5);
  End;
End;

Procedure DrawStone;
Var X, Y, H : LongInt;
Begin
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X, Y, 11);
      If H < 40 Then TP(X, Y, P_ST) Else If H < 70 Then TP(X, Y, P_ST + 2) Else TP(X, Y, P_ST + 1);
    End;
  TF(0, 7, 15, 7, P_ST + 3); TF(0, 15, 15, 15, P_ST + 3);
  TF(7, 0, 7, 6, P_ST + 3); TF(15, 0, 15, 6, P_ST + 3);
  TF(3, 8, 3, 14, P_ST + 3); TF(11, 8, 11, 14, P_ST + 3);
  TF(0, 0, 6, 0, P_ST); TF(8, 0, 14, 0, P_ST); TF(0, 8, 2, 8, P_ST); TF(4, 8, 10, 8, P_ST); TF(12, 8, 15, 8, P_ST);
End;

Procedure DrawCoinT;
Begin
  TClr;
  TF(6, 2, 9, 2, C_INK); TF(5, 3, 10, 12, C_INK); TF(6, 13, 9, 13, C_INK);
  TF(6, 3, 9, 12, C_SPR + Pos('d', PalLet) - 1);
  TF(7, 4, 7, 10, C_SPR + Pos('Y', PalLet) - 1);
  TF(8, 4, 8, 11, C_SPR + Pos('D', PalLet) - 1);
  TP(7, 4, C_WHITE);
End;

Procedure DrawLava(Top : Boolean);
Var X, Y, H : LongInt;
Begin
  TClr;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If Top And (Y < 4) Then
      Begin
        If Y >= 2 + ((X Div 2) Mod 3) - 1 Then TP(X, Y, P_LA) ;
      End
      Else
      Begin
        H := Hash(X, Y, 5);
        If H < 30 Then TP(X, Y, P_LA) Else If H < 120 Then TP(X, Y, P_LA + 1) Else If H < 230 Then TP(X, Y, P_LA + 2)
        Else TP(X, Y, P_LA + 3);
      End;
    End;
End;

Procedure DrawCoral;
Begin
  TClr;
  TF(7, 4, 8, 15, P_CO + 1); TF(3, 6, 4, 11, P_CO + 1); TF(4, 10, 7, 11, P_CO + 1);
  TF(11, 2, 12, 9, P_CO + 1); TF(8, 8, 11, 9, P_CO + 1);
  TF(3, 5, 4, 5, P_CO); TF(11, 1, 12, 1, P_CO); TF(7, 3, 8, 3, P_CO);
  TF(13, 5, 14, 6, P_CO + 2); TF(1, 8, 2, 8, P_CO + 2);
  TF(6, 14, 9, 15, P_CO + 2);
End;

{ vanne (fin du chateau) : volant rouge sur un poteau }
Procedure DrawLever;
Var I : LongInt;
Begin
  TClr;
  TF(7, 7, 8, 15, P_PI + 3); TF(6, 14, 9, 15, P_PI + 5);
  For I := 0 To 7 Do
  Begin
    TP(4 + I, 1, C_SPR + Pos('r', PalLet) - 1); TP(4 + I, 8, C_SPR + Pos('R', PalLet) - 1);
    TP(3, 2 + I Mod 6, C_SPR + Pos('r', PalLet) - 1); TP(12, 2 + I Mod 6, C_SPR + Pos('R', PalLet) - 1);
  End;
  TF(7, 2, 8, 7, C_SPR + Pos('r', PalLet) - 1); TF(4, 4, 11, 5, C_SPR + Pos('r', PalLet) - 1);
  TF(7, 4, 8, 5, C_SPR + Pos('Y', PalLet) - 1);
End;

Procedure DrawPole(Top : Boolean);
Var I : LongInt;
Begin
  TClr;
  If Top Then
  Begin
    { tete de cle a molette doree }
    TF(5, 0, 10, 0, C_INK); TF(4, 1, 11, 7, C_INK); TF(5, 8, 10, 8, C_INK);
    TF(5, 1, 10, 7, C_SPR + Pos('d', PalLet) - 1);
    TF(7, 0, 8, 3, C_TRANS);
    TF(5, 1, 5, 6, C_SPR + Pos('Y', PalLet) - 1);
    TF(10, 2, 10, 7, C_SPR + Pos('D', PalLet) - 1);
    TF(7, 9, 8, 15, P_PI + 1); TP(6, 9, C_INK); TP(9, 9, C_INK);
    For I := 9 To 15 Do
    Begin
      TP(6, I, C_INK); TP(9, I, C_INK);
    End;
  End
  Else
    For I := 0 To 15 Do
    Begin
      TP(6, I, C_INK); TP(7, I, P_PI); TP(8, I, P_PI + 2); TP(9, I, C_INK);
    End;
End;

Procedure DrawGirder;
Var X : LongInt;
Begin
  TClr;
  TF(0, 0, 15, 0, C_INK); TF(0, 1, 15, 2, P_WD); TF(0, 3, 15, 5, P_WD + 1); TF(0, 6, 15, 6, C_INK);
  For X := 0 To 15 Do
    If (X Mod 4) = 1 Then TP(X, 4, P_WD + 2);
  TF(0, 7, 15, 7, P_WD + 2);
End;

Procedure DrawBridge;
Var X : LongInt;
Begin
  TClr;
  TF(0, 0, 15, 0, C_INK); TF(0, 1, 15, 4, P_WD + 1); TF(0, 1, 15, 1, P_WD); TF(0, 5, 15, 5, C_INK);
  For X := 0 To 15 Do
    If (X Mod 8) = 3 Then
    Begin
      TP(X, 3, P_WD + 3); TF(X, 6, X, 8, P_PI + 3);
    End;
End;

Procedure DrawCloudT;
Var X, Y, D : LongInt;
Begin
  TClr;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      D := Abs(X - 7) + Abs(Y - 7) * 2;
      If (Y >= 3) And (Y <= 12) And (D < 13) Then
      Begin
        If Y > 9 Then TP(X, Y, P_CL + 1) Else TP(X, Y, P_CL);
      End;
    End;
  TF(0, 6, 15, 10, P_CL); TF(0, 10, 15, 11, P_CL + 1);
  TF(0, 12, 15, 12, P_CL + 3);
End;

Procedure DrawTreeTop(Part : LongInt);
Var X, Y, X1, X2 : LongInt;
Begin
  TClr;
  X1 := 0; X2 := 15;
  If Part = T_TREEL Then X1 := 1;
  If Part = T_TREER Then X2 := 14;
  For Y := 0 To 15 Do
    For X := X1 To X2 Do
    Begin
      If (Part = T_TREEL) And (Y < 3) And (X < 3 - Y + 1) Then Continue;
      If (Part = T_TREER) And (Y < 3) And (X > 12 + Y - 1) Then Continue;
      If Y = 0 Then TP(X, Y, C_INK)
      Else If Y < 4 Then TP(X, Y, P_FO)
      Else If Y < 12 Then
      Begin
        If Hash(X, Y, 9) < 70 Then TP(X, Y, P_FO + 2) Else TP(X, Y, P_FO + 1);
      End
      Else If ((X + Y) Mod 4) < 2 Then TP(X, Y, P_FO + 2);
    End;
  If Part = T_TREEL Then TF(0, 3, 0, 11, C_INK);
  If Part = T_TREER Then TF(15, 3, 15, 11, C_INK);
End;

{ ---- decor du fond : objets de plusieurs tuiles, dessines d'un bloc ---- }

{ point (X, Y) d'un objet de decor (coordonnees de l'objet entier, en
  points de dessin) ; rend une couleur ou C_TRANS }
Function DecPix(Base, X, Y : LongInt) : LongInt; Register;
Var C, D, DX, DY, H, R : LongInt;
Begin
  C := C_TRANS;
  Case Base Of
    D_HILL, D_HILLS :
      Begin
        { colline : demi-ellipse rayee (champs) }
        If Base = D_HILL Then
        Begin
          DX := X - 40; DY := 48 - Y; R := 40; H := 44;
        End
        Else
        Begin
          DX := X - 24; DY := 32 - Y; R := 24; H := 28;
        End;
        D := DX * DX * H * H + DY * DY * R * R;
        If D <= R * R * H * H Then
        Begin
          If D > (R - 2) * (R - 2) * (H - 2) * (H - 2) Then C := C_INK
          Else If ((Y + Abs(DX) Div 3) Mod 10) < 2 Then C := P_HI + 1
          Else If DX > R Div 3 Then C := P_HI + 1
          Else C := P_HI;
          If (C = P_HI) And (DX < -R Div 3) And (DY > H Div 2) And (((X + Y) Mod 7) = 0) Then C := P_HI + 2;
        End;
      End;
    D_BUSH :
      Begin
        For D := 0 To 2 Do
        Begin
          DX := X - (8 + D * 16); DY := Y - 10;
          If DX * DX + DY * DY * 2 <= 90 Then
          Begin
            If DX * DX + DY * DY * 2 > 70 Then C := C_INK
            Else If (DY < -2) And (DX < 0) Then C := P_HI
            Else C := P_HI + 3;
          End;
        End;
        If (Y >= 12) And (Y < 16) And (C = C_TRANS) And (X > 4) And (X < 44) Then C := P_HI + 3;
      End;
    D_CLOUD :
      Begin
        For D := 0 To 2 Do
        Begin
          If D = 1 Then
          Begin
            DX := X - 24; DY := Y - 12; R := 100;
          End
          Else
          Begin
            DX := X - (10 + D * 14); DY := Y - 19; R := 64;
          End;
          If DX * DX + DY * DY <= R Then
          Begin
            If (DX * DX + DY * DY > R - 18) And (C = C_TRANS) Then C := C_INK
            Else If DY > 3 Then C := P_CL + 1 Else C := P_CL;
          End;
        End;
        If (Y >= 19) And (Y <= 26) And (X >= 6) And (X <= 41) Then
        Begin
          If Y = 26 Then C := C_INK Else C := P_CL + 1;
        End;
      End;
    D_TRUNK :
      If (X >= 6) And (X <= 9) Then
      Begin
        If (X = 6) Or (X = 9) Then C := C_INK Else C := P_FO + 3;
      End;
    D_FENCE :
      Begin
        If ((X = 3) Or (X = 12)) And (Y >= 4) Then C := P_WD + 1;
        If ((Y = 7) Or (Y = 12)) Then C := P_WD;
        If ((X = 4) Or (X = 13)) And (Y >= 4) Then C := P_WD + 2;
        If (Y = 3) And ((X = 3) Or (X = 4) Or (X = 12) Or (X = 13)) Then C := P_WD;
      End;
    D_STAR : If (X = 8) And (Y = 8) Then C := P_MI;
    D_STAR2 : If ((X = 8) And (Y >= 7) And (Y <= 9)) Or ((Y = 8) And (X >= 7) And (X <= 9)) Then C := P_MI;
    D_CASTLE :
      Begin
        { station de pompage : facade de brique, toit, cheminee, tuyaux }
        If (Y >= 30) And (X >= 6) And (X <= 73) Then
        Begin
          If (X = 6) Or (X = 73) Or (Y = 79) Then C := C_INK
          Else If (Y Mod 6) = 5 Then C := P_PS + 3
          Else If ((X + (Y Div 6) * 4) Mod 9) = 0 Then C := P_PS + 3
          Else C := P_PS + 1;
          { porte voutee }
          DX := X - 40; DY := Y - 60;
          If (X >= 32) And (X <= 47) And (Y >= 56) Then C := C_BLACK;
          If (DY < 0) And (DX * DX + DY * DY <= 64) Then C := C_BLACK;
          { fenetres rondes }
          DX := X - 20; DY := Y - 44;
          If DX * DX + DY * DY <= 30 Then C := P_MI + 2;
          DX := X - 60;
          If DX * DX + DY * DY <= 30 Then C := P_MI + 2;
          { tuyau gris le long du mur }
          If (Y >= 50) And (Y <= 54) And (((X >= 7) And (X <= 26)) Or ((X >= 53) And (X <= 72))) Then
            C := P_PI + 1 + Ord(Y > 52);
          If ((X = 26) Or (X = 53)) And (Y > 54) Then C := P_PI + 2;
        End
        Else If (Y >= 18) And (Y < 30) Then
        Begin
          { toit }
          DX := Abs(X - 40);
          If DX <= 38 - (29 - Y) * 2 Then
          Begin
            If DX >= 37 - (29 - Y) * 2 Then C := C_INK
            Else If (Y Mod 3) = 0 Then C := P_PS + 5 Else C := P_PS + 4;
          End;
        End;
        { cheminee et fumee }
        If (X >= 56) And (X <= 63) And (Y >= 4) And (Y < 26) Then
        Begin
          If (X = 56) Or (X = 63) Or (Y = 4) Then C := C_INK Else C := P_PS + 2;
        End;
        If (Y < 4) And (X >= 58) And (X <= 61) Then C := P_PS + 6;
        { fanion sarcelle au-dessus de la porte }
        If (X >= 36) And (X <= 44) And (Y >= 24) And (Y <= 28) Then C := C_SPR + Pos('c', PalLet) - 1;
        If (X = 40) And (Y >= 24) And (Y <= 28) Then C := C_WHITE;
      End;
    D_CWALL :
      Begin
        If ((Y Mod 8) = 7) Or (((X + (Y Div 8) * 8) Mod 16) = 0) Then C := P_ST + 3 Else C := P_SK2 + 15;
        C := C;
      End;
    D_WINDOW :
      Begin
        If (X >= 4) And (X <= 11) And (Y >= 3) Then C := C_INK;
        If (X >= 5) And (X <= 10) And (Y >= 4) And (Y <= 14) Then C := P_MI + 2;
        If (X = 7) Or (Y = 9) Then If (X >= 5) And (X <= 10) And (Y >= 4) And (Y <= 14) Then C := C_INK;
        If (Y < 3) Or ((Y = 3) And ((X < 5) Or (X > 10))) Then C := C_TRANS;
      End;
    D_TORCH :
      Begin
        If (X >= 7) And (X <= 8) And (Y >= 8) And (Y <= 15) Then C := P_WD + 2;
        If (Y = 8) And (X >= 5) And (X <= 10) Then C := P_PI + 3;
        DX := X - 7; DY := Y - 4;
        If DX * DX + DY * DY * 2 <= 10 Then C := P_MI + 3;
        If DX * DX + DY * DY * 2 <= 3 Then C := P_LA;
      End;
    D_CHAIN :
      If ((X + Y) Mod 6 < 2) And (Abs(X - Y) < 3) Then C := P_PI + 3;
    D_PIPEH :
      If (Y >= 4) And (Y <= 11) Then
      Begin
        If (Y = 4) Or (Y = 11) Then C := C_INK Else C := P_PB + (Abs(Y - 6) Div 2);
        If (X = 15) And (Y > 4) And (Y < 11) Then C := P_PB + 3;
      End;
    D_PIPEV :
      If (X >= 4) And (X <= 11) Then
      Begin
        If (X = 4) Or (X = 11) Then C := C_INK Else C := P_PB + (Abs(X - 6) Div 2);
      End;
    D_PIPEJ :
      If ((Y >= 4) And (Y <= 11)) Or ((X >= 4) And (X <= 11) And (Y > 4)) Then
      Begin
        If (X > 11) And (Y >= 4) And (Y <= 11) Then C := C_TRANS
        Else C := P_PB + 1;
        If (X >= 3) And (X <= 12) And (Y >= 3) And (Y <= 6) Then C := P_PB + 2;
      End;
    D_WEED :
      Begin
        DX := X - 8 - (SinA(Y * 12) * 3) Div 256;
        If (DX >= -1) And (DX <= 1) Then C := C_SPR + Pos('n', PalLet) - 1;
        If DX = 2 Then C := C_SPR + Pos('N', PalLet) - 1;
        DX := X - 4 - (SinA(Y * 12 + 80) * 2) Div 256;
        If (Y > 10) And (DX >= 0) And (DX <= 1) Then C := C_SPR + Pos('N', PalLet) - 1;
      End;
    D_STALAC :
      Begin
        DX := Abs(X - 8);
        If (Y < 14) And (DX * 14 <= (14 - Y) * 5) Then
        Begin
          If X > 8 Then C := P_GR + 4 Else C := P_GR + 3;
        End;
      End;
    D_CRYSTAL :
      Begin
        DX := Abs(X - 6); DY := 15 - Y;
        If (DY < 12) And (DX * 12 <= (12 - DY) * 3) Then C := P_CR + Ord(X > 6);
        DX := Abs(X - 11);
        If (DY < 8) And (DX * 8 <= (8 - DY) * 3) Then C := P_CR + 2 + Ord(X > 11);
      End;
    D_PINE :
      Begin
        { sapin enneige 16 x 48 }
        If (Y >= 40) And (X >= 7) And (X <= 8) Then C := P_FO + 3;
        For D := 0 To 2 Do
        Begin
          DY := Y - (4 + D * 12);
          If (DY >= 0) And (DY < 14) And (Abs(X - 8) * 2 <= DY + 2) Then
          Begin
            If DY < 3 Then C := C_WHITE Else If X < 8 Then C := C_SPR + Pos('N', PalLet) - 1
            Else C := C_SPR + Pos('Z', PalLet) - 1;
          End;
        End;
        If (Y < 4) And (X = 8) Then C := C_WHITE;
      End;
    D_TREE :
      Begin
        { arbre d'automne 32 x 48 }
        If (Y >= 28) And (X >= 14) And (X <= 17) Then C := P_FO + 3;
        DX := X - 16; DY := Y - 15;
        D := DX * DX + DY * DY;
        If D <= 196 Then
        Begin
          If D > 170 Then C := C_INK
          Else If Hash(X, Y, 4) < 60 Then C := P_FO + 2
          Else If (DX + DY < -6) Then C := P_FO
          Else C := P_FO + 1;
        End;
      End;
    D_MOON :
      Begin
        DX := X - 16; DY := Y - 16;
        If DX * DX + DY * DY <= 144 Then
        Begin
          C := P_MI + 1;
          If (DX - 6) * (DX - 6) + (DY + 3) * (DY + 3) <= 100 Then C := C_TRANS;
        End;
      End;
    D_LAMP :
      Begin
        If (X >= 7) And (X <= 8) And (Y >= 10) Then C := C_INK;
        If (Y >= 44) And (X >= 5) And (X <= 10) Then C := C_INK;
        DX := X - 7; DY := Y - 6;
        If (Abs(DX) <= 4) And (DY >= -3) And (DY <= 3) Then C := P_MI + 2;
        If (DY = -4) And (Abs(DX) <= 3) Then C := C_INK;
      End;
    D_SNOWMAN :
      Begin
        DX := X - 8; DY := Y - 22;
        If DX * DX + DY * DY <= 49 Then C := C_WHITE;
        DY := Y - 11;
        If DX * DX + DY * DY <= 25 Then C := C_WHITE;
        If (Y = 10) And ((X = 6) Or (X = 10)) Then C := C_INK;
        If (Y = 12) And (X >= 9) And (X <= 12) Then C := C_SPR + Pos('f', PalLet) - 1;
        If (Y >= 3) And (Y <= 6) And (X >= 5) And (X <= 11) Then C := C_SPR + Pos('U', PalLet) - 1;
        If (Y = 7) And (X >= 3) And (X <= 13) Then C := C_SPR + Pos('U', PalLet) - 1;
      End;
    D_GRATE :
      Begin
        If (Y >= 8) And (X >= 1) And (X <= 14) Then
        Begin
          If (Y = 8) Or (X = 1) Or (X = 14) Or ((X Mod 3) = 1) Then C := P_PB + 3 Else C := C_BLACK;
        End;
      End;
    D_ROCKBG :
      Begin
        DX := X - 8; DY := Y - 9;
        If DX * DX + DY * DY * 2 <= 40 Then
        Begin
          If DY < -1 Then C := P_GR + 6 Else C := P_GR + 7;
        End;
      End;
    D_BUBBLES :
      Begin
        DX := X - 5; DY := Y - 11;
        If DX * DX + DY * DY = 5 Then C := P_CL + 1;
        DX := X - 10; DY := Y - 4;
        If DX * DX + DY * DY = 4 Then C := P_CL + 1;
      End;
  End;
  DecPix := C;
End;

{ objet de decor d'un code : base, largeur, hauteur (en tuiles) }
Procedure DecDim(D : LongInt; Var Base, W, H : LongInt);
Begin
  Base := D; W := 1; H := 1;
  If (D >= D_HILL) And (D < D_HILLS) Then Begin Base := D_HILL; W := 5; H := 3; End
  Else If (D >= D_HILLS) And (D < D_BUSH) Then Begin Base := D_HILLS; W := 3; H := 2; End
  Else If (D >= D_BUSH) And (D < D_CLOUD) Then Begin Base := D_BUSH; W := 3; H := 1; End
  Else If (D >= D_CLOUD) And (D < D_TRUNK) Then Begin Base := D_CLOUD; W := 3; H := 2; End
  Else If (D >= D_CASTLE) And (D < D_CWALL) Then Begin Base := D_CASTLE; W := 5; H := 5; End
  Else If (D >= D_WEED) And (D < D_STALAC) Then Begin Base := D_WEED; W := 1; H := 2; End
  Else If (D >= D_PINE) And (D < D_TREE) Then Begin Base := D_PINE; W := 1; H := 3; End
  Else If (D >= D_TREE) And (D < D_MOON) Then Begin Base := D_TREE; W := 2; H := 3; End
  Else If (D >= D_MOON) And (D < D_LAMP) Then Begin Base := D_MOON; W := 2; H := 2; End
  Else If (D >= D_LAMP) And (D < D_SNOWMAN) Then Begin Base := D_LAMP; W := 1; H := 3; End
  Else If (D >= D_SNOWMAN) And (D < D_GRATE) Then Begin Base := D_SNOWMAN; W := 1; H := 2; End;
End;

Procedure DrawDecor(D : LongInt);
Var Base, W, H, P, X, Y : LongInt;
Begin
  TClr;
  DecDim(D, Base, W, H);
  P := D - Base;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do TP(X, Y, DecPix(Base, (P Mod W) * 16 + X, (P Div W) * 16 + Y));
End;

{ ---- couleurs d'un theme et tuiles ---- }

Procedure ThemePal(T : LongInt);
Var I, B, C1, C2, C3 : LongInt;
Begin
  B := T * 16;
  C1 := ThC[B]; C2 := ThC[B + 1]; C3 := ThC[B + 2];
  For I := 0 To 23 Do
  Begin
    If I < 12 Then PalSky[I] := Mix(C1, C2, I, 11) Else PalSky[I] := Mix(C2, C3, I - 12, 11);
    SetPal(P_SKY + I, PalSky[I]);
    SetPal(P_SK2 + (I Mod 16), Mix(PalSky[I], $FFFFFF, 3, 4));
  End;
  SetPal(P_SK2 + 15, Mix(C1, $000000, 1, 3));
  { sol }
  SetPal(P_GR, Mix(ThC[B + 3], $FFFFFF, 1, 5)); SetPal(P_GR + 1, ThC[B + 3]); SetPal(P_GR + 2, ThC[B + 4]);
  SetPal(P_GR + 3, Mix(ThC[B + 5], $FFFFFF, 1, 6)); SetPal(P_GR + 4, Mix(ThC[B + 5], ThC[B + 6], 1, 2));
  SetPal(P_GR + 5, ThC[B + 5]); SetPal(P_GR + 6, Mix(ThC[B + 5], $C0C0C0, 1, 2));
  SetPal(P_GR + 7, ThC[B + 6]);
  { briques et bloc dur }
  SetPal(P_BR, Mix(ThC[B + 7], $FFFFFF, 1, 4)); SetPal(P_BR + 1, ThC[B + 7]); SetPal(P_BR + 2, ThC[B + 8]);
  SetPal(P_BR + 3, ThC[B + 9]);
  SetPal(P_BR + 4, Mix(ThC[B + 7], $FFFFFF, 2, 5)); SetPal(P_BR + 5, Mix(ThC[B + 7], ThC[B + 8], 1, 2));
  SetPal(P_BR + 6, ThC[B + 8]); SetPal(P_BR + 7, ThC[B + 9]);
  { bloc a surprise (ambre), bloc vide }
  SetPal(P_QB, $FFE28A); SetPal(P_QB + 1, $F0B030); SetPal(P_QB + 2, $A86A10); SetPal(P_QB + 3, $5A3008);
  SetPal(P_QB + 4, $E8E8EE); SetPal(P_QB + 5, $8A8E9A);
  SetPal(P_US, $B48A6A); SetPal(P_US + 1, $8A6248); SetPal(P_US + 2, $543626);
  { tuyau gris }
  For I := 0 To 6 Do SetPal(P_PI + I, Mix($E6EAF0, $3A3E48, I, 6));
  { pierre }
  SetPal(P_ST, $C6C0B4); SetPal(P_ST + 1, $98928A); SetPal(P_ST + 2, $726C66); SetPal(P_ST + 3, $3A3634);
  { corail, eau }
  SetPal(P_CO, $FFB0A0); SetPal(P_CO + 1, $F06A5A); SetPal(P_CO + 2, $A83A3A); SetPal(P_CO + 3, $0E2A5E);
  { lave }
  SetPal(P_LA, $FFF06A); SetPal(P_LA + 1, $FFA028); SetPal(P_LA + 2, $E84A14); SetPal(P_LA + 3, $96200E);
  { feuillage }
  SetPal(P_FO, Mix(ThC[B + 10], $FFFFFF, 1, 4)); SetPal(P_FO + 1, ThC[B + 10]); SetPal(P_FO + 2, ThC[B + 11]);
  SetPal(P_FO + 3, $6A4426);
  { nuages }
  SetPal(P_CL, ThC[B + 14]); SetPal(P_CL + 1, ThC[B + 15]); SetPal(P_CL + 2, Mix(ThC[B + 15], $000000, 1, 3));
  SetPal(P_CL + 3, Mix(ThC[B + 15], $000000, 2, 3));
  { collines }
  SetPal(P_HI, ThC[B + 12]); SetPal(P_HI + 1, ThC[B + 13]); SetPal(P_HI + 2, Mix(ThC[B + 12], $FFFFFF, 1, 3));
  SetPal(P_HI + 3, Mix(ThC[B + 11], ThC[B + 13], 1, 2));
  { bois, poutrelles (rouge minium) }
  SetPal(P_WD, $F08A5A); SetPal(P_WD + 1, $C8502E); SetPal(P_WD + 2, $7A2A18); SetPal(P_WD + 3, $3A140C);
  If (T = TH_SUN) Or (T = TH_AUTUMN) Or (T = TH_DUSK) Or (T = TH_SNOW) Then
  Begin
    SetPal(P_WD, $E6C08A); SetPal(P_WD + 1, $B48650); SetPal(P_WD + 2, $7A5430);
  End;
  { etoiles, lune, fenetres, flammes }
  SetPal(P_MI, $FFF6C8); SetPal(P_MI + 1, $FFF0AA); SetPal(P_MI + 2, $FFD86A); SetPal(P_MI + 3, $FF8A28);
  { cristaux, tuyaux du fond }
  SetPal(P_CR, $8AF0FF); SetPal(P_CR + 1, $3AA0C8); SetPal(P_CR + 2, $E8A0FF); SetPal(P_CR + 3, $9A4AC8);
  For I := 0 To 3 Do SetPal(P_PB + I, Mix(Mix(ThC[B + 1], $8A9098, 1, 2), $000000, I, 5));
  { station de pompage }
  SetPal(P_PS, $E89A6A); SetPal(P_PS + 1, $B8583A); SetPal(P_PS + 2, $8A8E98); SetPal(P_PS + 3, $6A2A1A);
  SetPal(P_PS + 4, $4A6A8A); SetPal(P_PS + 5, $2E4660); SetPal(P_PS + 6, $D8DCE4); SetPal(P_PS + 7, $FFFFFF);
End;

{ toutes les tuiles du theme T }
Procedure BuildAtlas(T : LongInt);
Var I : LongInt;
Begin
  ThCur := T;
  ThemePal(T);
  For I := 0 To NTile - 1 Do
  Begin
    TClr;
    Case I Of
      T_GTOP : DrawGTop;
      T_GFILL : Soil(0);
      T_BRICK : DrawBrick(P_BR);
      T_CEIL : If LvKind = K_CASTLE Then DrawStone Else DrawBrick(P_BR);
      T_QBLK : DrawQ(False);
      T_USED : DrawQ(True);
      T_HARD : DrawHard;
      T_PTL, T_PTR, T_PBL, T_PBR : DrawPipe(I);
      T_BRIDGE : DrawBridge;
      T_CLOUD : DrawCloudT;
      T_TREEL, T_TREEM, T_TREER : DrawTreeTop(I);
      T_COIN : DrawCoinT;
      T_LAVAT : DrawLava(True);
      T_LAVA : DrawLava(False);
      T_STONE : DrawStone;
      T_CORAL : DrawCoral;
      T_LEVER : DrawLever;
      T_POLE : DrawPole(False);
      T_POLETOP : DrawPole(True);
      T_GIRDER : DrawGirder;
    End;
    TStore(I);
  End;
  For I := 1 To NDec - 1 Do
  Begin
    DrawDecor(I);
    TStore(27 + I);
  End;
  { ciel : 24 couleurs sur les 352 lignes ; sous l'eau et sous terre, le
    bas est plus sombre }
  For I := 0 To 351 Do SkyIdx[I] := P_SKY + I * 24 Div 352;
  ThDrawn := T;
End;

{ ==================================================================== }
{ Affichage : decor qui defile, personnages, bandeau                    }
{ ==================================================================== }

{ L'image Fb (576 x 376, 8 bits) est rangee de bas en haut, comme une
  image de GpiDrawBits ; Bg est le meme decor sans les personnages. La
  zone de jeu (lignes 24 a 375) occupe les 352 premieres lignes de la
  memoire : le defilement est un seul Move. Une colonne de 8 points
  decouverte est dessinee a chaque pas de la camera, l'ecran est decale
  par WinScrollWindow et seuls les rectangles changes sont recopies. }

Var
  DrawnCam, FullReq, ScrollD, LastFlash : LongInt;
  DrawnCamY, ScrollDY, CellT, CellB : LongInt;   { camera verticale (souterrain profond), bande dessinee }
  DirN : LongInt;
  DX1, DY1, DX2, DY2 : Array[0..MaxDirty - 1] Of LongInt;
  PrN, CuN : LongInt;
  PrX1, PrY1, PrX2, PrY2, CuX1, CuY1, CuX2, CuY2 : Array[0..MaxSpr - 1] Of LongInt;
  ClipT, ClipB : LongInt;
  HudSig : String;
  BumpHole, BumpHC, BumpHR : LongInt;
  { meteo : gouttes, flocons, feuilles (coordonnees de l'ecran) }
  WxN : LongInt;
  WxX, WxY, WxV : Array[0..23] Of LongInt;
  FlashT, FlashWait, FlashX : LongInt;

{ ---- rectangles a recopier ---- }

Procedure Dirty(X1, Y1, X2, Y2 : LongInt);
Var I, J : LongInt; Merged : Boolean;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Repeat
    Merged := False;
    I := 0;
    While I < DirN Do
    Begin
      If (X1 <= DX2[I] + 6) And (X2 >= DX1[I] - 6) And (Y1 <= DY2[I] + 6) And (Y2 >= DY1[I] - 6) Then
      Begin
        X1 := MinI(X1, DX1[I]); Y1 := MinI(Y1, DY1[I]); X2 := MaxI(X2, DX2[I]); Y2 := MaxI(Y2, DY2[I]);
        For J := I To DirN - 2 Do
        Begin
          DX1[J] := DX1[J + 1]; DY1[J] := DY1[J + 1]; DX2[J] := DX2[J + 1]; DY2[J] := DY2[J + 1];
        End;
        Dec(DirN);
        Merged := True;
      End
      Else Inc(I);
    End;
  Until Not Merged;
  If DirN >= MaxDirty Then
  Begin
    X1 := MinI(X1, DX1[0]); Y1 := MinI(Y1, DY1[0]); X2 := MaxI(X2, DX2[0]); Y2 := MaxI(Y2, DY2[0]);
    DirN := 0;
  End;
  DX1[DirN] := X1; DY1[DirN] := Y1; DX2[DirN] := X2; DY2[DirN] := Y2;
  Inc(DirN);
End;

Procedure DirtyAll;
Begin
  DirN := 0;
  Dirty(0, 0, BW - 1, BH - 1);
End;

{ ---- trace dans l'image ---- }

Procedure FPix(X, Y, C : LongInt); Register;
Begin
  If (X >= 0) And (X < BW) And (Y >= ClipT) And (Y <= ClipB) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure FRect(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < ClipT Then Y1 := ClipT;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > ClipB Then Y2 := ClipB;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb[B + X1], X2 - X1 + 1, C);
  End;
End;

{ texte (police 8 x 16 ; Sc : 1, 2 ou 3) }
Procedure DText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B, PX, PY, Bs : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
      Begin
        If Sc = 1 Then
        Begin
          { demande 315 : une ligne de la lettre ecrite directement (memes
            bornes que FPix) }
          PY := Y + R;
          If (PY >= ClipT) And (PY <= ClipB) Then
          Begin
            Bs := (BH - 1 - PY) * BW;
            PX := X + (I - 1) * 8;
            For K := 0 To 7 Do
              If ((B And ($80 Shr K)) <> 0) And (PX + K >= 0) And (PX + K < BW) Then Fb[Bs + PX + K] := C;
          End;
        End
        Else
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then
              FRect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1,
                    Y + R * Sc + Sc - 1, C);
      End;
    End;
End;

Procedure DTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DText(X + Sc, Y + Sc, S, C_INK, Sc);
  DText(X, Y, S, C, Sc);
End;

{ texte centre sur l'image }
Procedure CText(Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DTextSh((BW - Length(S) * 8 * Sc) Div 2, Y, S, C, Sc);
End;

{ dessin Id, coin haut gauche (X, Y) en points de l'ecran ; HF : miroir,
  VF : a l'envers ; LV : couleurs de Lorenzo (0 normal, 1 mecanicien,
  2 et 3 etoile) }
Procedure Art1(Id, X, Y, HF, VF, LV : LongInt);
Var W, H, R, C, Col, Row, PX, PY, A, B0, B1, T : LongInt;
Begin
  { demande 315 : points ecrits directement dans Fb (deux lignes, deux
    colonnes par point du dessin), lettres et couleurs lues dans ArtPx et
    ColTab ; memes points et memes bornes que les quatre appels de FPix
    d'avant }
  W := ArtW[Id]; H := ArtH[Id];
  T := LV * 128;
  For R := 0 To H - 1 Do
  Begin
    PY := Y + R * 2;
    If (PY + 1 >= ClipT) And (PY <= ClipB) Then
    Begin
      If VF <> 0 Then Row := H - 1 - R Else Row := R;
      A := (ArtS[Id] + Row) * 32;
      If PY >= ClipT Then B0 := (BH - 1 - PY) * BW Else B0 := -1;
      If PY + 1 <= ClipB Then B1 := (BH - 2 - PY) * BW Else B1 := -1;
      For C := 0 To W - 1 Do
      Begin
        If HF <> 0 Then Col := ColTab[T + ArtPx[A + W - 1 - C]] Else Col := ColTab[T + ArtPx[A + C]];
        If Col >= 0 Then
        Begin
          PX := X + C * 2;
          If (PX >= -1) And (PX < BW) Then
          Begin
            If PX >= 0 Then
            Begin
              If B0 >= 0 Then Fb[B0 + PX] := Col;
              If B1 >= 0 Then Fb[B1 + PX] := Col;
            End;
            If PX + 1 < BW Then
            Begin
              If B0 >= 0 Then Fb[B0 + PX + 1] := Col;
              If B1 >= 0 Then Fb[B1 + PX + 1] := Col;
            End;
          End;
        End;
      End;
    End;
  End;
End;

{ rectangle d'un personnage dessine (efface a l'image suivante) }
Procedure SprRect(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < ClipT Then Y1 := ClipT;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > ClipB Then Y2 := ClipB;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Dirty(X1, Y1, X2, Y2);
  If CuN >= MaxSpr Then Exit;
  CuX1[CuN] := X1; CuY1[CuN] := Y1; CuX2[CuN] := X2; CuY2[CuN] := Y2;
  Inc(CuN);
End;

{ dessin centre en Cx, pieds en Fy (points de l'ecran) }
Procedure ArtAt(Id, Cx, Fy, HF, VF, LV : LongInt);
Var W, H, X, Y : LongInt;
Begin
  W := ArtW[Id] * 2; H := ArtH[Id] * 2;
  X := Cx - W Div 2; Y := Fy - H;
  If (X + W < 0) Or (X >= BW) Or (Y + H < ClipT) Or (Y > ClipB) Then Exit;
  Art1(Id, X, Y, HF, VF, LV);
  SprRect(X, Y, X + W - 1, Y + H - 1);
End;

{ recopie d'une zone du decor dans l'image }
Procedure CopyBg(X1, Y1, X2, Y2 : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < PY0 Then Y1 := PY0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW + X1;
    Move(Bg[B], Fb[B], X2 - X1 + 1);
  End;
  Dirty(X1, Y1, X2, Y2);
End;

{ ---- decor : une case (C, R) du niveau, points X1..X2 de l'ecran ---- }

Procedure DrawCell(C, R, X1, X2 : LongInt);
Var SX, SY, X, Y, Y1, Y2, T, D, B, CB, CF, V, Hole, Sk, AF, AB : LongInt;
Begin
  SX := C * 32 - DrawnCam;
  SY := PY0 + R * 32 - DrawnCamY;
  If X1 < SX Then X1 := SX;
  If X2 > SX + 31 Then X2 := SX + 31;
  If X1 < 0 Then X1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If X2 < X1 Then Exit;
  { lignes de la case dans la bande a dessiner (CellT..CellB) }
  Y1 := 0; Y2 := 31;
  If SY < CellT Then Y1 := CellT - SY;
  If SY + 31 > CellB Then Y2 := CellB - SY;
  If Y2 < Y1 Then Exit;
  T := TileAt(C, R);
  If (C < 0) Or (C >= MaxCol) Then T := 0;
  If (T = T_HIDDEN) Then T := 0;
  If (BumpHole <> 0) And (C = BumpHC) And (R = BumpHR) Then T := 0;
  D := GetBk(C, R);
  If T > 0 Then CF := T * 1024 Else CF := -1;
  If D > 0 Then CB := (27 + D) * 1024 Else CB := -1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - (SY + Y)) * BW;
    { fond : ciel du niveau, ou degrade sur les 44 rangees du souterrain }
    If G.InRoom = 2 Then Sk := P_SKY + (R * 32 + Y) * 24 Div (DeepH * 32)
    Else Sk := SkyIdx[MinI(R * 32 + Y, 351)];
    { demande 315 : case vide remplie d'un coup, adresses de la ligne
      calculees une fois }
    If (CF < 0) And (CB < 0) Then FillChar(Bg[B + X1], X2 - X1 + 1, Sk)
    Else
    Begin
      AF := CF + Y * 32 - SX; AB := CB + Y * 32 - SX;
      For X := X1 To X2 Do
      Begin
        If CF >= 0 Then V := Atl[AF + X] Else V := C_TRANS;
        If (V = C_TRANS) And (CB >= 0) Then V := Atl[AB + X];
        If V = C_TRANS Then V := Sk;
        Bg[B + X] := V;
      End;
    End;
  End;
  Hole := 0;
  Hole := Hole;
End;

{ colonnes de l'ecran X1..X2 du decor (Bg) }
Procedure DrawStrip(X1, X2 : LongInt);
Var C, R, C1, C2, R1, R2 : LongInt;
Begin
  C1 := (DrawnCam + X1) Div 32; C2 := (DrawnCam + X2) Div 32;
  R1 := DrawnCamY Div 32; R2 := (DrawnCamY + 351) Div 32;
  For C := C1 To C2 Do
    For R := R1 To R2 Do DrawCell(C, R, X1, X2);
End;

{ lignes de l'ecran Y1..Y2 du decor (defilement vertical) }
Procedure DrawBand(Y1, Y2 : LongInt);
Var C, R, C1, C2, R1, R2 : LongInt;
Begin
  CellT := Y1; CellB := Y2;
  C1 := DrawnCam Div 32; C2 := (DrawnCam + BW - 1) Div 32;
  R1 := (Y1 - PY0 + DrawnCamY) Div 32; R2 := (Y2 - PY0 + DrawnCamY) Div 32;
  For C := C1 To C2 Do
    For R := R1 To R2 Do DrawCell(C, R, 0, BW - 1);
  CellT := PY0; CellB := BH - 1;
End;

{ ---- bandeau : points, pieces, cles, monde, temps, vies ---- }

Procedure DrawHud;
Var S : String;
Begin
  ClipT := 0; ClipB := PY0 - 1;
  FRect(0, 0, BW - 1, PY0 - 1, C_HUD);
  FRect(0, PY0 - 1, BW - 1, PY0 - 1, C_INK);
  DText(10, 4, 'LORENZO', C_HUDD, 1);
  DText(74, 4, ZStr(G.Score, 7), C_HUDT, 1);
  Art1(A_HUDCOIN, 148, 5, 0, 0, 0);
  DText(164, 4, 'x' + ZStr(G.Coins, 2), C_HUDT, 1);
  Art1(A_HUDKEY, 206, 5, 0, 0, 0);
  DText(226, 4, 'x' + IStr(G.Keys) + '/5', C_HUDT, 1);
  S := 'MONDE ' + IStr(G.Stage Div 4 + 1) + '-' + IStr(G.Stage Mod 4 + 1);
  DText(290, 4, S, C_HUDY, 1);
  If G.Time <= 100 Then DText(398, 4, 'TEMPS ' + ZStr(G.Time, 3), C_HUDY, 1)
  Else DText(398, 4, 'TEMPS ' + ZStr(G.Time, 3), C_HUDT, 1);
  Art1(A_HUDLOR, 510, 5, 0, 0, 0);
  DText(530, 4, 'x' + IStr(G.Lives), C_HUDT, 1);
  ClipT := PY0; ClipB := BH - 1;
  Dirty(0, 0, BW - 1, PY0 - 1);
End;

Function HudKey : String;
Begin
  HudKey := IStr(G.Score) + '/' + IStr(G.Coins) + '/' + IStr(G.Keys) + '/' + IStr(G.Stage) + '/' + IStr(G.Time) +
            '/' + IStr(G.Lives);
End;

{ ---- personnages ---- }

Function SX(X : LongInt) : LongInt; Register;
Begin
  SX := X Div 128 - DrawnCam;
End;

Function SY(Y : LongInt) : LongInt; Register;
Begin
  SY := PY0 + FDiv(Y, 128) - DrawnCamY;
End;

Procedure DrawEnt(I : LongInt); Register;
Var K, A, HF, VF, Cx, Fy, N, D, X, Y, J, Ang : LongInt;
Begin
  K := E[I].K;
  Cx := SX(E[I].X + E[I].W Div 2);
  Fy := SY(E[I].Y + E[I].H);
  If (Cx < -80) Or (Cx > BW + 80) Then Exit;
  A := -1; HF := 0; VF := 0;
  N := (G.Anim Div 6) Mod 2;
  If E[I].St = S_SHOT Then VF := 1;
  Case K Of
    EK_MOLE :
      If E[I].St = S_FLAT Then A := A_MOLEF Else A := A_MOLE0 + N;
    EK_CROC :
      Begin
        If (E[I].St = S_SHELL) Or (E[I].St = S_SLIDE) Then
        Begin
          A := A_CBALL0;
          If (E[I].St = S_SHELL) And (E[I].T > 180) And ((G.Anim Div 4) Mod 2 = 0) Then A := A_CBALL1;
          If E[I].St = S_SLIDE Then HF := (G.Anim Div 2) Mod 2;
        End
        Else
        Begin
          A := A_CROC0 + N;
          If E[I].VX > 0 Then HF := 1;
        End;
      End;
    EK_TURT :
      Begin
        If (E[I].St = S_SHELL) Or (E[I].St = S_SLIDE) Then A := A_TSHELL
        Else
        Begin
          A := A_TURT0 + N;
          If E[I].VX > 0 Then HF := 1;
        End;
      End;
    EK_BIRD :
      Begin
        A := A_BIRD0 + (G.Anim Div 5) Mod 2;
        If E[I].VX > 0 Then HF := 1;
      End;
    EK_RAT :
      Begin
        A := A_RAT0 + (G.Anim Div 3) Mod 2;
        If E[I].VX < 0 Then HF := 1;
      End;
    EK_PLANT :
      Begin
        If E[I].St = S_HIDE Then Exit;
        A := A_PLANT0 + (G.Anim Div 10) Mod 2;
        ClipB := MinI(BH - 1, SY(E[I].Y0) - 1);
      End;
    EK_EEL :
      Begin
        A := A_EEL0 + (G.Anim Div 6) Mod 2;
        If E[I].VX < 0 Then HF := 1;
      End;
    EK_MECA :
      Begin
        A := A_MECA0 + N;
        If LorCX < E[I].X Then HF := 1;
      End;
    EK_CLOUDE : A := A_CLOUD0 + (G.Anim Div 12) Mod 2;
    EK_BOLT : A := A_BOLT0 + (G.Anim Div 3) Mod 2;
    EK_BOSS :
      Begin
        If E[I].T < 12 Then A := A_BOSS1 Else A := A_BOSS0;
        If LorCX > E[I].X + E[I].W Div 2 Then HF := 1;
      End;
    EK_BOSS2 :
      Begin
        If E[I].T < 12 Then A := A_BOSSB1 Else A := A_BOSSB0;
        If LorCX > E[I].X + E[I].W Div 2 Then HF := 1;
      End;
    EK_WRENCH : A := A_WREN0 + (G.Anim Div 2) Mod 2;
    EK_SPANNER : A := A_SPAN0 + (G.Anim Div 3) Mod 2;
    EK_BUBBLE : A := A_BUBL0;
    EK_STEAM :
      Begin
        A := A_STEAM0;
        HF := (G.Anim Div 3) Mod 2;
      End;
    EK_GROW, EK_POWER, EK_STAR, EK_LIFE, EK_POISON, EK_KEY :
      Begin
        Case K Of
          EK_GROW : A := A_GROW;
          EK_POWER : A := A_POWER;
          EK_STAR : A := A_STAR0 + (G.Anim Div 3) Mod 2;
          EK_LIFE : A := A_LIFE;
          EK_POISON : A := A_POISON;
        Else
          A := A_KEY;
        End;
        If E[I].St = S_RISE Then ClipB := MinI(BH - 1, SY(E[I].Y0) - 1);
      End;
    EK_COINPOP : A := A_COIN0 + (G.Anim Div 3) Mod 2;
    EK_DEBRIS : A := A_DEBRIS;
    EK_PUFF : A := A_PUFF;
    EK_SCORE :
      Begin
        If E[I].Aux < 0 Then Exit;
        Exit;
      End;
    EK_PLATH, EK_PLATV :
      Begin
        X := SX(E[I].X); Y := SY(E[I].Y);
        FRect(X, Y, X + 95, Y + 15, C_INK);
        FRect(X + 2, Y + 2, X + 93, Y + 5, C_SPR + Pos('l', PalLet) - 1);
        FRect(X + 2, Y + 6, X + 93, Y + 13, C_SPR + Pos('m', PalLet) - 1);
        For J := 0 To 5 Do FRect(X + 8 + J * 16, Y + 8, X + 9 + J * 16, Y + 9, C_SPR + Pos('M', PalLet) - 1);
        SprRect(X, Y, X + 95, Y + 15);
        Exit;
      End;
    EK_FIREBAR :
      Begin
        Ang := E[I].A Div 4;
        For J := 0 To E[I].Aux2 - 1 Do
        Begin
          X := E[I].X0 + CosA(Ang) * J * 8 * PU Div 256;
          Y := E[I].Y0 + SinA(Ang) * J * 8 * PU Div 256;
          ArtAt(A_FIRE, SX(X), SY(Y) + 7, (G.Anim Div 3) Mod 2, 0, 0);
        End;
        Exit;
      End;
  End;
  If A < 0 Then Exit;
  ArtAt(A, Cx, Fy, HF, VF, 0);
  ClipB := BH - 1;
End;

{ points qui montent : petits chiffres de la police }
Procedure DrawScore(I : LongInt); Register;
Var S : String; X, Y : LongInt;
Begin
  If E[I].Aux < 0 Then S := '+1 VIE' Else S := IStr(E[I].Aux);
  X := SX(E[I].X) - Length(S) * 4 + 4; Y := SY(E[I].Y) - 8;
  If (X > BW) Or (X + Length(S) * 8 < 0) Then Exit;
  DText(X + 1, Y + 1, S, C_INK, 1);
  If E[I].Aux < 0 Then DText(X, Y, S, C_SPR + Pos('x', PalLet) - 1, 1) Else DText(X, Y, S, C_WHITE, 1);
  SprRect(X, Y, X + Length(S) * 8, Y + 16);
End;

Procedure DrawLor;
Var A, HF, LV, Cx, Fy, Big : LongInt;
Begin
  If G.Hidden <> 0 Then Exit;
  If (G.Inv > 0) And ((G.Inv Div 2) Mod 2 = 1) And (G.St = ST_PLAY) Then Exit;
  Cx := SX(G.LX + G.LW Div 2);
  Fy := SY(G.LY + G.LH);
  Big := Ord(G.Size > 0);
  If G.St = ST_DIE Then
  Begin
    ArtAt(A_LS4, Cx, Fy, 0, 0, 0);
    Exit;
  End;
  If G.Dir < 0 Then HF := 1 Else HF := 0;
  If G.Size = 2 Then LV := 1 Else LV := 0;
  If G.Star > 0 Then LV := 2 + (G.Anim Div 2) Mod 2;
  If (G.St = ST_PIPEDN) Or (G.St = ST_PIPEUP) Then
  Begin
    { dans le tuyau : seule la partie au-dessus du bord se voit }
    ClipB := MinI(BH - 1, SY(PipeTopRow(G.PipeC) * TS) - 1);
  End;
  If Big <> 0 Then
  Begin
    If G.Duck <> 0 Then A := A_LB4
    Else If (G.Gnd = 0) And (G.St = ST_PLAY) Then A := A_LB3
    Else If G.St = ST_FLAG Then A := A_LB3
    Else If (G.LVX <> 0) Or (G.St = ST_WALKIN) Then A := A_LB0 + (G.RunF Div 3000) Mod 3
    Else A := A_LB0;
  End
  Else
  Begin
    If (G.Gnd = 0) And (G.St = ST_PLAY) Then A := A_LS3
    Else If G.St = ST_FLAG Then A := A_LS3
    Else If (G.LVX <> 0) Or (G.St = ST_WALKIN) Then A := A_LS0 + (G.RunF Div 2600) Mod 3
    Else A := A_LS0;
  End;
  If (G.Skid <> 0) And (G.Gnd <> 0) Then HF := 1 - HF;
  ArtAt(A, Cx, Fy, HF, 0, LV);
  ClipB := BH - 1;
End;

{ drapeau du mat (fanion sarcelle a cle blanche) }
Procedure DrawFlag;
Var Y : LongInt;
Begin
  If PoleC < 0 Then Exit;
  Y := G.FlagY;
  If Y = 0 Then Y := TS + TS Div 4;
  ArtAt(A_FLAG, SX(PoleC * TS + TS Div 2) - 16, SY(Y) + 28, 1, 0, 0);
End;

{ bloc qui saute sous le coup de tete }
Procedure DrawBump;
Var T, Off, X, Y, Yy, B, Xx, V : LongInt;
Begin
  If G.BmT <= 0 Then Exit;
  T := TileAt(G.BmC, G.BmR);
  If T = 0 Then Exit;
  If T = T_HIDDEN Then T := T_USED;
  Off := (4 - Abs(G.BmT - 4)) * 4;
  X := G.BmC * 32 - DrawnCam; Y := PY0 + G.BmR * 32 - Off - DrawnCamY;
  For Yy := 0 To 31 Do
    If (Y + Yy >= ClipT) And (Y + Yy <= ClipB) Then
    Begin
      B := (BH - 1 - (Y + Yy)) * BW;
      For Xx := 0 To 31 Do
        If (X + Xx >= 0) And (X + Xx < BW) Then
        Begin
          V := Atl[T * 1024 + Yy * 32 + Xx];
          If V <> C_TRANS Then Fb[B + X + Xx] := V;
        End;
    End;
  SprRect(X, Y, X + 31, Y + 31);
End;

{ meteo : pluie (orage), neige, feuilles d'automne, bulles sous l'eau }
Procedure WxInit;
Var I : LongInt;
Begin
  WxN := 0;
  Case LvTh Of
    TH_STORM : WxN := 16;
    TH_SNOW : WxN := 14;
    TH_AUTUMN : WxN := 7;
    TH_SEA : WxN := 6;
  End;
  For I := 0 To WxN - 1 Do
  Begin
    WxX[I] := CRnd(BW); WxY[I] := PY0 + CRnd(352); WxV[I] := CRnd(64);
  End;
  FlashT := 200 + CRnd(250); FlashWait := 0;
End;

Procedure DrawWeather;
Var I, A : LongInt;
Begin
  If G.InRoom = 2 Then Exit;
  For I := 0 To WxN - 1 Do
  Begin
    Case LvTh Of
      TH_STORM :
        Begin
          WxY[I] := WxY[I] + 18; WxX[I] := WxX[I] - 4;
          A := A_DROP;
        End;
      TH_SNOW :
        Begin
          WxY[I] := WxY[I] + 2 + (I Mod 2);
          WxX[I] := WxX[I] + SinA(WxV[I] + G.Anim * 3) Div 128;
          A := A_FLAKE;
        End;
      TH_AUTUMN :
        Begin
          WxY[I] := WxY[I] + 2;
          WxX[I] := WxX[I] - 2 + SinA(WxV[I] + G.Anim * 4) Div 100;
          A := A_LEAF;
        End;
    Else
      Begin
        WxY[I] := WxY[I] - 2;
        WxX[I] := WxX[I] + SinA(WxV[I] + G.Anim * 6) Div 200;
        A := A_BUBS;
      End;
    End;
    If (WxY[I] > BH) Or (WxY[I] < PY0 - 10) Or (WxX[I] < -10) Or (WxX[I] > BW + 10) Then
    Begin
      WxX[I] := CRnd(BW + 120);
      If LvTh = TH_SEA Then WxY[I] := BH - CRnd(40) Else WxY[I] := PY0 - CRnd(30);
    End;
    ArtAt(A, WxX[I], WxY[I], 0, 0, 0);
  End;
End;

{ ---- image complete ou mise a jour ---- }

Procedure SetFlashPal(On : Boolean);
Var I : LongInt;
Begin
  For I := 0 To 23 Do
    If On Then SetPal(P_SKY + I, Mix(PalSky[I], $F4F0FF, 3, 4)) Else SetPal(P_SKY + I, PalSky[I]);
End;

{ eclair : un trait brise dessine dans le ciel de Fb }
Procedure BoltPix(X, Y, C : LongInt); Register;
Var B : LongInt;
Begin
  If (Y >= PY0) And (Y < BH) And (X >= 0) And (X < BW) Then
  Begin
    B := (BH - 1 - Y) * BW + X;
    If (Fb[B] < 24) Or (Fb[B] = C_HUDY) Then Fb[B] := C;
  End;
End;

Var
  BoltBX : LongInt;

{ un trait brise continu : coeur blanc, bords jaunes ; une branche }
Procedure BoltLine(X, Y, N : LongInt);
Var I, K, X2, Xs : LongInt;
Begin
  For I := 1 To N Do
  Begin
    X2 := X + CRnd(13) - 6;
    For K := 0 To 7 Do
    Begin
      Xs := X + (X2 - X) * K Div 8;
      BoltPix(Xs - 1, Y + K, C_HUDY);
      BoltPix(Xs + 2, Y + K, C_HUDY);
      BoltPix(Xs, Y + K, C_WHITE);
      BoltPix(Xs + 1, Y + K, C_WHITE);
    End;
    X := X2; Y := Y + 8;
    If I = 6 Then BoltBX := X;
  End;
End;

Procedure DrawBolt;
Var S : LongInt;
Begin
  S := CSeed;
  CSeed := FlashX * 7 + 13;
  BoltLine(FlashX, PY0, 24);
  BoltLine(BoltBX, PY0 + 48, 9);
  CSeed := S;
End;

{ defilement vertical de DY points (souterrain profond) : decor et image
  decales d'un seul Move, seule la bande decouverte est dessinee }
Procedure VScroll(DY : LongInt);
Var I, N, Y1, Y2 : LongInt;
Begin
  N := 352 - Abs(DY);
  If DY > 0 Then
  Begin
    Move(Bg[0], Bg[DY * BW], N * BW);
    Move(Fb[0], Fb[DY * BW], N * BW);
    Y1 := BH - DY; Y2 := BH - 1;
  End
  Else
  Begin
    Move(Bg[-DY * BW], Bg[0], N * BW);
    Move(Fb[-DY * BW], Fb[0], N * BW);
    Y1 := PY0; Y2 := PY0 - DY - 1;
  End;
  DrawnCamY := DrawnCamY + DY;
  DrawBand(Y1, Y2);
  For I := Y1 To Y2 Do Move(Bg[(BH - 1 - I) * BW], Fb[(BH - 1 - I) * BW], BW);
  ScrollDY := DY;
  For I := 0 To PrN - 1 Do
  Begin
    PrY1[I] := PrY1[I] - DY; PrY2[I] := PrY2[I] - DY;
  End;
  Dirty(0, Y1, BW - 1, Y2);
End;

Procedure RenderPlay(Full : Boolean);
Var I, D, Cam, J, Th, CamYp, DYp, Yt : LongInt; S : String;
Begin
  ClipT := PY0; ClipB := BH - 1;
  CellT := PY0; CellB := BH - 1;
  Cam := G.CamX Div 128;
  CamYp := G.CamY Div 128;
  { le souterrain profond a le decor de la grotte }
  Th := LvTh;
  If G.InRoom = 2 Then Th := TH_CAVE;
  If Th <> ThDrawn Then
  Begin
    BuildAtlas(Th);
    Full := True;
  End;
  D := Cam - DrawnCam;
  DYp := CamYp - DrawnCamY;
  If (D < 0) Or (D > 256) Then Full := True;
  If (DYp <> 0) And ((D <> 0) Or (Abs(DYp) >= 352)) Then Full := True;
  If FullReq <> 0 Then Full := True;
  ScrollD := 0; ScrollDY := 0;
  { bloc qui saute : sa case est dessinee vide le temps du saut }
  If (G.BmT > 0) And ((BumpHole = 0) Or (BumpHC <> G.BmC) Or (BumpHR <> G.BmR)) Then
  Begin
    If BumpHole <> 0 Then
    Begin
      BumpHole := 0;
      TileChg(BumpHC, BumpHR);
    End;
    BumpHole := 1; BumpHC := G.BmC; BumpHR := G.BmR;
    TileChg(BumpHC, BumpHR);
  End
  Else If (G.BmT <= 0) And (BumpHole <> 0) Then
  Begin
    BumpHole := 0;
    TileChg(BumpHC, BumpHR);
  End;
  If Full Then
  Begin
    DrawnCam := Cam; DrawnCamY := CamYp;
    DrawStrip(0, BW - 1);
    Move(Bg[0], Fb[0], 352 * BW);
    DirtyAll;
    PrN := 0; TqN := 0; FullReq := 0;
    HudSig := '';
  End
  Else
  Begin
    If D > 0 Then
    Begin
      { defilement : decor et image decales de D points }
      Move(Bg[D], Bg[0], 352 * BW - D);
      Move(Fb[D], Fb[0], 352 * BW - D);
      DrawnCam := Cam;
      DrawStrip(BW - D, BW - 1);
      For I := PY0 To BH - 1 Do Move(Bg[(BH - 1 - I) * BW + BW - D], Fb[(BH - 1 - I) * BW + BW - D], D);
      ScrollD := D;
      For I := 0 To PrN - 1 Do
      Begin
        PrX1[I] := PrX1[I] - D; PrX2[I] := PrX2[I] - D;
      End;
      { les rectangles du defilement se recopient apres le decalage de l'ecran }
      Dirty(BW - D, PY0, BW - 1, BH - 1);
    End
    Else If DYp <> 0 Then VScroll(DYp);
    { cases changees }
    For J := 0 To TqN - 1 Do
    Begin
      I := TqC[J] * 32 - DrawnCam;
      Yt := PY0 + TqR[J] * 32 - DrawnCamY;
      If (I > -32) And (I < BW) And (Yt > PY0 - 32) And (Yt < BH) Then
      Begin
        DrawCell(TqC[J], TqR[J], I, I + 31);
        CopyBg(I, Yt, I + 31, Yt + 31);
      End;
    End;
    TqN := 0;
    For I := 0 To PrN - 1 Do CopyBg(PrX1[I], PrY1[I], PrX2[I], PrY2[I]);
  End;
  { personnages }
  CuN := 0;
  DrawFlag;
  For I := 0 To MaxE - 1 Do
    If (E[I].K <> 0) And (E[I].K <> EK_SCORE) And (E[I].K <> EK_FIREBAR) Then DrawEnt(I);
  DrawBump;
  DrawLor;
  For I := 0 To MaxE - 1 Do
    If E[I].K = EK_FIREBAR Then DrawEnt(I);
  For I := 0 To MaxE - 1 Do
    If E[I].K = EK_SCORE Then DrawScore(I);
  DrawWeather;
  For I := 0 To CuN - 1 Do
  Begin
    PrX1[I] := CuX1[I]; PrY1[I] := CuY1[I]; PrX2[I] := CuX2[I]; PrY2[I] := CuY2[I];
  End;
  PrN := CuN;
  { eclair : ciel eclaire et trait blanc ; toute l'image est recopiee }
  If FlashWait > 0 Then
  Begin
    Dec(FlashWait);
    If FlashWait = 0 Then
    Begin
      SetFlashPal(False);
      FullReq := 1;
    End
    Else
    Begin
      DrawBolt;
      DirtyAll;
    End;
  End;
  { bandeau }
  S := HudKey;
  If S <> HudSig Then
  Begin
    DrawHud;
    HudSig := S;
  End;
  { pause (2 : image arretee par /ECRAN:n, sans cadre) }
  If Paused = 1 Then
  Begin
    FRect(BW Div 2 - 90, PY0 + 140, BW Div 2 + 90, PY0 + 196, C_INK);
    FRect(BW Div 2 - 87, PY0 + 143, BW Div 2 + 87, PY0 + 193, C_HUD);
    CText(PY0 + 152, 'PAUSE', C_HUDY, 2);
    Dirty(BW Div 2 - 90, PY0 + 140, BW Div 2 + 90, PY0 + 196);
  End;
End;

{ debut d'un eclair (themes d'orage) }
Procedure Lightning;
Begin
  If (LvTh <> TH_STORM) Or (FlashWait > 0) Then Exit;
  Dec(FlashT);
  If FlashT > 0 Then Exit;
  FlashT := 220 + CRnd(300);
  FlashWait := 4;
  FlashX := 60 + CRnd(BW - 120);
  SetFlashPal(True);
  Snd(SND_THUNDER);
  Rumble(RB_THUNDER);
End;

{ ==================================================================== }
{ Bruitages (crees par le programme, 11 025 Hz, 8 bits)                 }
{ ==================================================================== }

Const
  SndRate = 11025;

Var
  SndBuf : Array[0..119999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd : LongInt;

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0; SndPri[N] := SndPrio;
End;

{ note carree (F1 -> F2 Hz), Ms millisecondes, ajoutee au son N }
Procedure AddTone(N, F1, F2, Ms, Vol, Duty : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    If Env > 255 Then Env := 255;
    If Ph < Duty Then V := Vol Else V := -Vol;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ silence }
Procedure AddRest(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ bruit (Hold : echantillons tenus, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, S, Cnt : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  S := 12345 + N * 77; V := 0; Cnt := 0;
  For K := 0 To Len - 1 Do
  Begin
    If Cnt <= 0 Then
    Begin
      S := (S * 1103515245 + 12345) And $7FFFFFFF;
      V := ((S Shr 16) Mod (2 * Vol + 1)) - Vol;
      Cnt := Hold + K * Hold Div Len;
    End;
    Dec(Cnt);
    Env := 255 * (Len - K) Div Len;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ suite de notes : chaine de paires (note, duree) ; notes 'a'..'z' =
  demi-tons a partir de do 4 (262 Hz), '-' : silence ; duree en
  unites de Un ms (chiffre 1..9) }
Procedure AddTune(N : LongInt; S : String; Un, Vol : LongInt);
Var I, F, D, K, M : LongInt;
Begin
  I := 1;
  While I < Length(S) Do
  Begin
    D := (Ord(S[I + 1]) - 48) * Un;
    If S[I] = '-' Then AddRest(N, D)
    Else
    Begin
      F := 262;
      If S[I] >= 'a' Then M := Ord(S[I]) - 97 Else M := Ord(S[I]) - 65 + 26;
      For K := 1 To M Do F := F * 1059 Div 1000;
      AddTone(N, F, F, D, Vol, 24576);
    End;
    I := I + 2;
  End;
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
  If (SoundOn = 0) Or (TestMode <> 0) Or (N < 0) Or (N >= NSnd) Then Exit;
  If SndLen[N] = 0 Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; SndBegin(SND_JUMP); AddTone(SND_JUMP, 330, 880, 120, 20, 16384);
  SndBegin(SND_JUMPB); AddTone(SND_JUMPB, 220, 660, 140, 22, 16384);
  SndBegin(SND_SWIM); AddTone(SND_SWIM, 500, 700, 60, 16, 32768);
  SndPrio := 1; SndBegin(SND_STOMP); AddTone(SND_STOMP, 520, 180, 90, 30, 32768);
  SndBegin(SND_BUMP); AddNoise(SND_BUMP, 60, 50, 10);
  SndBegin(SND_COIN); AddTone(SND_COIN, 1175, 1175, 50, 24, 16384); AddTone(SND_COIN, 1760, 1760, 140, 24, 16384);
  SndBegin(SND_KICK); AddTone(SND_KICK, 300, 1200, 70, 28, 32768);
  SndBegin(SND_THROW); AddTone(SND_THROW, 1400, 700, 70, 20, 32768);
  SndBegin(SND_TICK); AddTone(SND_TICK, 1600, 1600, 25, 14, 32768);
  SndBegin(SND_FIREBAR); AddNoise(SND_FIREBAR, 40, 20, 3);
  SndPrio := 2; SndBegin(SND_BREAK); AddNoise(SND_BREAK, 160, 70, 6);
  SndBegin(SND_SPROUT); AddTone(SND_SPROUT, 200, 600, 220, 22, 24576);
  SndBegin(SND_PIPE); AddTone(SND_PIPE, 160, 120, 90, 26, 32768); AddRest(SND_PIPE, 40);
  AddTone(SND_PIPE, 160, 120, 90, 26, 32768);
  SndBegin(SND_KEY); AddTune(SND_KEY, 'r1v1y1D3', 60, 22);
  SndBegin(SND_BOSSHIT); AddTone(SND_BOSSHIT, 900, 200, 160, 30, 32768);
  SndBegin(SND_HURT); AddTone(SND_HURT, 800, 300, 240, 26, 24576);
  SndPrio := 3; SndBegin(SND_POWER); AddTune(SND_POWER, 'h1l1o1t1h1l1o1t1', 45, 22);
  SndBegin(SND_LIFE); AddTune(SND_LIFE, 'm1q1t1y1v1A2', 70, 22);
  SndBegin(SND_THUNDER); AddNoise(SND_THUNDER, 900, 90, 40);
  SndBegin(SND_POISON); AddTune(SND_POISON, 'm2l2k2j2i4', 60, 24);
  SndBegin(SND_BRIDGE); AddNoise(SND_BRIDGE, 500, 60, 14);
  SndBegin(SND_BOSSFALL); AddTone(SND_BOSSFALL, 600, 60, 900, 30, 32768);
  SndBegin(SND_HURRY); AddTune(SND_HURRY, 'p1t1p1t1p1t1-2p1t1p1t1p1t1', 60, 18);
  SndBegin(SND_PAUSE); AddTune(SND_PAUSE, 't1m1t1y2', 50, 18);
  SndBegin(SND_FLAG); AddTone(SND_FLAG, 1200, 300, 600, 22, 24576);
  SndPrio := 4; SndBegin(SND_DIE); AddTune(SND_DIE, 'p2-1o2n2m2l2k4h4', 70, 26);
  SndBegin(SND_CLEAR); AddTune(SND_CLEAR, 'h2l2o2t3o1t6', 80, 24);
  SndBegin(SND_WORLD); AddTune(SND_WORLD, 'h1j1l1m2o1-1o1q1o4', 90, 20);
  SndPrio := 5; SndBegin(SND_OVER); AddTune(SND_OVER, 'o3l3h3m2k2j2h6', 110, 24);
  SndPrio := 0;
End;

Procedure SndHook(N : LongInt);
Begin
  PlaySnd(N);
End;

Procedure RumbleHook(N : LongInt);
Begin
  Case N Of
    RB_DIE : PadRumble(65535, 65535, 14, 1);
    RB_HURT : PadRumble(40000, 50000, 8, 1);
    RB_STOMP : PadRumble(20000, 0, 3, 0);
    RB_BREAK : PadRumble(30000, 10000, 4, 0);
    RB_POWER : PadRumble(0, 30000, 6, 0);
    RB_CLEAR : PadRumble(30000, 30000, 10, 1);
    RB_THUNDER : PadRumble(50000, 20000, 12, 1);
  End;
End;

{ ==================================================================== }
{ Ecrans : titre, monde, fin de partie, victoire                        }
{ ==================================================================== }

Const
  ThName : Array[0..9] Of String[24] = ('Plein soleil', 'Orage', #144'gouts', 'Sous la mer', 'Ch'#131'teau',
    'Nuit '#130'toil'#130'e', 'Coucher de soleil', 'Neige', 'Automne', 'Caverne');

Var
  HsS, HsW, HsD : Array[0..4] Of LongInt;
  IniPath : String;
  IniBuf : Array[0..2047] Of Byte;
  IniLen : LongInt;
  DemoLog, DemoDone, DemoSteps : LongInt;

{ tuile de l'atlas (case N) dessinee sur l'image en (X, Y) }
Procedure PutTile(N, X, Y : LongInt);
Var Xx, Yy, V, B : LongInt;
Begin
  For Yy := 0 To 31 Do
    If (Y + Yy >= 0) And (Y + Yy < BH) Then
    Begin
      B := (BH - 1 - (Y + Yy)) * BW;
      For Xx := 0 To 31 Do
        If (X + Xx >= 0) And (X + Xx < BW) Then
        Begin
          V := Atl[N * 1024 + Yy * 32 + Xx];
          If V <> C_TRANS Then Fb[B + X + Xx] := V;
        End;
    End;
End;

Procedure SkyFill;
Var Y, B : LongInt;
Begin
  For Y := 0 To BH - 1 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb[B], BW, P_SKY + Y * 24 Div BH);
  End;
End;

Procedure DrawTitle;
Var I, C : LongInt;
Begin
  LvKind := K_OVER; LvTh := TH_SUN;
  If ThDrawn <> TH_SUN Then BuildAtlas(TH_SUN);
  ClipT := 0; ClipB := BH - 1;
  SkyFill;
  { decor : nuages, collines, tuyau, blocs, sol }
  For I := 0 To 5 Do PutTile(27 + D_CLOUD + I, 40 + (I Mod 3) * 32, 120 + (I Div 3) * 32);
  For I := 0 To 5 Do PutTile(27 + D_CLOUD + I, 420 + (I Mod 3) * 32, 96 + (I Div 3) * 32);
  For I := 0 To 14 Do PutTile(27 + D_HILL + I, 16 + (I Mod 5) * 32, 216 + (I Div 5) * 32);
  For I := 0 To 2 Do PutTile(27 + D_BUSH + I, 380 + I * 32, 280);
  For C := 0 To 17 Do
  Begin
    PutTile(T_GTOP, C * 32, 312); PutTile(T_GFILL, C * 32, 344);
  End;
  PutTile(T_PTL, 480, 248); PutTile(T_PTR, 512, 248); PutTile(T_PBL, 480, 280); PutTile(T_PBR, 512, 280);
  PutTile(T_BRICK, 224, 184); PutTile(T_QBLK, 256, 184); PutTile(T_BRICK, 288, 184); PutTile(T_QBLK, 320, 184);
  { titre }
  CText(12, 'LORENZO', C_SPR + Pos('d', PalLet) - 1, 4);
  CText(82, 'et la Grande Pompe', C_WHITE, 2);
  { personnages }
  Art1(A_LB3, 250, 124, 0, 0, 0);
  Art1(A_CROC0, 330, 284, 0, 0, 0);
  Art1(A_MOLE0, 176, 284, 0, 0, 0);
  Art1(A_RAT0, 100, 292, 0, 0, 0);
  Art1(A_KEY, 266, 158, 0, 0, 0);
  Art1(A_PLANT0, 484, 204, 0, 0, 0);
  { textes }
  FRect(120, 318, 456, 373, C_INK);
  FRect(122, 320, 454, 371, C_HUD);
  CText(322, 'Entr'#130'e ou Espace : jouer', C_HUDT, 1);
  CText(338, 'D : d'#130'monstration   F1 : r'#138'gles', C_HUDD, 1);
  CText(354, 'Monde de d'#130'part : ' + IStr(StartWorld) + '   Record : ' + IStr(HsS[0]), C_HUDY, 1);
  DirtyAll;
End;

Procedure DrawIntro;
Var S : String;
Begin
  ClipT := 0; ClipB := BH - 1;
  FillChar(Fb, SizeOf(Fb), C_BLACK);
  S := 'MONDE ' + IStr(G.Stage Div 4 + 1) + '-' + IStr(G.Stage Mod 4 + 1);
  CText(96, S, C_WHITE, 3);
  CText(160, ThName[LvT[G.Stage]], C_HUDY, 2);
  Art1(A_LS0, 236, 214, 0, 0, Ord(G.Size = 2));
  DText(276, 222, 'x ' + IStr(G.Lives), C_WHITE, 2);
  Art1(A_HUDCOIN, 180, 282, 0, 0, 0);
  DText(196, 280, 'x' + ZStr(G.Coins, 2), C_HUDT, 1);
  Art1(A_HUDKEY, 300, 282, 0, 0, 0);
  DText(318, 280, 'x' + IStr(G.Keys) + '/5', C_HUDT, 1);
  CText(312, 'Points : ' + IStr(G.Score), C_HUDD, 1);
  If LvT[G.Stage] = TH_STORM Then CText(340, 'Gare aux '#130'clairs : l''orage gronde.', C_HUDD, 1);
  If LvK[G.Stage] = K_CASTLE Then CText(340, 'Le ch'#131'teau garde une pi'#138'ce de la Grande Pompe.', C_HUDD, 1);
  If DemoOn <> 0 Then CText(20, 'D'#130'monstration', C_HUDY, 1);
  DirtyAll;
End;

Procedure DrawOver;
Begin
  ClipT := 0; ClipB := BH - 1;
  FillChar(Fb, SizeOf(Fb), C_BLACK);
  CText(120, 'PARTIE TERMIN'#144'E', C_WHITE, 3);
  CText(190, 'Points : ' + IStr(G.Score), C_HUDY, 2);
  CText(236, 'Monde atteint : ' + IStr(G.Stage Div 4 + 1) + '-' + IStr(G.Stage Mod 4 + 1), C_HUDT, 1);
  CText(260, 'Record : ' + IStr(HsS[0]), C_HUDD, 1);
  CText(320, 'Entr'#130'e : retour au titre', C_HUDD, 1);
  DirtyAll;
End;

Procedure DrawWin;
Var I : LongInt;
Begin
  LvKind := K_OVER; LvTh := TH_DUSK;
  If ThDrawn <> TH_DUSK Then BuildAtlas(TH_DUSK);
  ClipT := 0; ClipB := BH - 1;
  SkyFill;
  For I := 0 To 24 Do PutTile(27 + D_CASTLE + I, 352 + (I Mod 5) * 32, 152 + (I Div 5) * 32);
  For I := 0 To 17 Do
  Begin
    PutTile(T_GTOP, I * 32, 312); PutTile(T_GFILL, I * 32, 344);
  End;
  Art1(A_LB0, 250, 252, 0, 0, 0);
  For I := 0 To 7 Do Art1(A_KEY, 40 + I * 36, 200, 0, 0, 0);
  CText(20, 'BRAVO LORENZO !', C_WHITE, 3);
  CText(80, 'Les huit pi'#138'ces de la Grande Pompe sont rendues :', C_WHITE, 1);
  CText(100, 'l''eau coule de nouveau dans toute la vall'#130'e.', C_WHITE, 1);
  CText(130, 'Points : ' + IStr(G.Score), C_HUDY, 2);
  DirtyAll;
End;

{ ==================================================================== }
{ Meilleurs scores et options : LORENZO.INI, a cote de LORENZO.EXE     }
{ ==================================================================== }

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'LORENZO.INI';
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
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  IniLen := 0;
  IniPut('[Lorenzo]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Vitesse=' + IStr(SpeedOpt));
  IniPut('Monde=' + IStr(StartWorld));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  For K := 0 To 4 Do
    If HsS[K] > 0 Then IniPut('Score' + IStr(K + 1) + '=' + IStr(HsS[K]) + ',' + IStr(HsW[K]) + ',' + IStr(HsD[K]));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key, V1 : String; P, V, Er, K, Q, A, B : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  V1 := Copy(S, P + 1, 60);
  If (Copy(Key, 1, 5) = 'SCORE') And (Length(Key) = 6) Then
  Begin
    K := Ord(Key[6]) - 49;
    If (K < 0) Or (K > 4) Then Exit;
    Q := Pos(',', V1);
    If Q = 0 Then Exit;
    Val(Copy(V1, 1, Q - 1), V, Er);
    If Er <> 0 Then Exit;
    V1 := Copy(V1, Q + 1, 60);
    Q := Pos(',', V1);
    If Q = 0 Then Exit;
    Val(Copy(V1, 1, Q - 1), A, Er);
    If Er <> 0 Then Exit;
    Val(Copy(V1, Q + 1, 20), B, Er);
    If Er <> 0 Then Exit;
    HsS[K] := MaxI(V, 0); HsW[K] := Clamp(A, 0, 31); HsD[K] := B;
    Exit;
  End;
  Val(V1, V, Er);
  If Er <> 0 Then Exit;
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'VITESSE' Then SpeedOpt := Clamp(V, 0, 2)
  Else If Key = 'MONDE' Then StartWorld := Clamp(V, 1, 8)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0);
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
    Else If Length(S) < 80 Then S := S + Chr(IniBuf[K]);
End;

{ partie finie : place dans les meilleurs scores }
Procedure AddHigh;
Var K, J : LongInt; T : Array[0..15] Of Byte;
Begin
  If (DemoOn <> 0) Or (G.Score <= 0) Then Exit;
  K := 0;
  While (K < 5) And (HsS[K] >= G.Score) Do Inc(K);
  If K >= 5 Then Exit;
  For J := 4 DownTo K + 1 Do
  Begin
    HsS[J] := HsS[J - 1]; HsW[J] := HsW[J - 1]; HsD[J] := HsD[J - 1];
  End;
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  HsS[K] := G.Score; HsW[K] := MinI(G.Stage, 31);
  HsD[K] := (T[6] + T[7] * 256) * 10000 + T[5] * 100 + T[4];
  SaveIni;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

Var
  KeyHold : Array[0..1] Of LongInt;
  JumpHold, DownHold, Latch, LatchT, RunPrev, FirstHold, RepHold, TypeOld, TypeOn : LongInt;

Procedure ClearKeys;
Begin
  KeyHold[0] := 0; KeyHold[1] := 0; JumpHold := 0; DownHold := 0; Latch := 0; LatchT := 0;
End;

Procedure GoTitle;
Begin
  Scr := SC_TITLE; ScrT := 0; Paused := 0;
  DemoOn := 0;
  DrawTitle;
End;

Procedure GoIntro;
Begin
  Scr := SC_INTRO; ScrT := 0; Paused := 0;
  DrawIntro;
  If DemoFast = 0 Then Snd(SND_WORLD);
End;

Procedure StartPlay;
Var J : LongInt;
Begin
  If DemoOn <> 0 Then
  Begin
    G.Size := DemoSize[G.Stage]; G.CheckOn := 0;
    DemoStart(G.Stage);
  End;
  SimMode := 0;
  StartLevel;
  If (OptCol > 0) And (OptCol < LvW - 2) Then
  Begin
    PlaceLor(OptCol);
    G.CamX := MaxI(0, FDiv((OptCol - 3) * TS, 1024) * 1024);
    For J := 0 To SpN - 1 Do
      If SpC[J] < G.CamX Div TS - 1 Then SpDone[J] := 1;
    OptCol := 0;
  End;
  Scr := SC_PLAY; ScrT := 0; DemoSteps := 0;
  FullReq := 1; BumpHole := 0;
  WxInit;
  ClearKeys;
End;

Procedure NewGame;
Begin
  FillChar(G, SizeOf(G), 0);
  G.Lives := 3;
  If OptLevel >= 0 Then
  Begin
    G.Stage := OptLevel;
    OptLevel := -1;
  End
  Else If DemoOn <> 0 Then G.Stage := 0
  Else G.Stage := (StartWorld - 1) * 4;
  GoIntro;
End;

Procedure StartDemo;
Begin
  DemoOn := 1; DemoDone := 0;
  NewGame;
End;

Procedure StopDemo;
Begin
  If DemoOn = 0 Then Exit;
  DemoOn := 0; DemoAll := 0; DemoFast := 0;
  GoTitle;
End;

{ fin d'un niveau (gagne ou perdu) }
Procedure LevelOut;
Begin
  If G.Out = OUT_DONE Then
  Begin
    If DemoLog <> 0 Then
      Log('LORENZO /DEMO : niveau ' + IStr(G.Stage Div 4 + 1) + '-' + IStr(G.Stage Mod 4 + 1) + ' termine en ' +
          IStr(DemoSteps) + ' pas, ' + IStr(G.Score) + ' points');
    Inc(DemoDone);
    Inc(G.Stage);
    G.CheckOn := 0;
    If G.Stage >= NLev Then
    Begin
      If DemoLog <> 0 Then Log('LORENZO /DEMO /TOUT : ' + IStr(DemoDone) + ' niveaux sur 32 termines, ' +
                               IStr(G.Score) + ' points');
      AddHigh;
      Scr := SC_WIN; ScrT := 0;
      DrawWin;
      Snd(SND_CLEAR);
      Exit;
    End;
    GoIntro;
  End
  Else
  Begin
    If DemoLog <> 0 Then
      Log('LORENZO /DEMO : niveau ' + IStr(G.Stage Div 4 + 1) + '-' + IStr(G.Stage Mod 4 + 1) + ' ECHEC (vie perdue)');
    Dec(G.Lives);
    G.Size := 0;
    If G.Lives <= 0 Then
    Begin
      AddHigh;
      Scr := SC_OVER; ScrT := 0;
      DrawOver;
      Snd(SND_OVER);
    End
    Else GoIntro;
  End;
End;

{ entrees du joueur pour le pas suivant }
Function PlayerIn : LongInt;
Var B, St, Run : LongInt;
Begin
  B := 0;
  St := KrnKbdCtl(0, 0);
  If (St And $000F) <> 0 Then Run := 1 Else Run := 0;
  { Ctrl ou un saut pendant qu'une fleche est tenue : la direction est
    gardee (le clavier ne repete plus la fleche) }
  If (Run <> 0) And (RunPrev = 0) Then
  Begin
    If KeyHold[1] > 0 Then Latch := 1 Else If KeyHold[0] > 0 Then Latch := -1;
  End;
  RunPrev := Run;
  If Latch <> 0 Then
  Begin
    If (G.Gnd <> 0) And (Run = 0) And (JumpHold = 0) Then Inc(LatchT) Else LatchT := 0;
    If LatchT > 18 Then Latch := 0;
  End;
  If (KeyHold[1] > 0) Or (Latch = 1) Then B := B Or IB_R;
  If (KeyHold[0] > 0) Or (Latch = -1) Then B := B Or IB_L;
  If (B And 3) = 3 Then B := B And Not 3;
  If Run <> 0 Then B := B Or IB_RUN;
  If JumpHold > 0 Then B := B Or IB_JUMP;
  If DownHold > 0 Then B := B Or IB_DOWN;
  B := B Or PadIn;
  If (B And 3) = 3 Then B := B And Not IB_L;
  If KeyHold[0] > 0 Then Dec(KeyHold[0]);
  If KeyHold[1] > 0 Then Dec(KeyHold[1]);
  If JumpHold > 0 Then Dec(JumpHold);
  If DownHold > 0 Then Dec(DownHold);
  PlayerIn := B;
End;

{ un pas du jeu (ecran de jeu) }
Procedure GameStep;
Begin
  If DemoOn <> 0 Then G.In0 := DemoNext Else G.In0 := PlayerIn;
  SimStep;
  Inc(DemoSteps);
  If (ShotStep > 0) And (DemoSteps = ShotStep) Then
  Begin
    Paused := 2;
    ShotStep := 0;
  End;
  If G.Out <> OUT_NONE Then LevelOut;
End;

{ ==================================================================== }
{ Fenetre : recopie de l'image                                          }
{ ==================================================================== }

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure Flush(H : LongInt);
Var I, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If (ScrollD > 0) Or (ScrollDY <> 0) Then
  Begin
    Rc[0] := OX; Rc[1] := CH - OY - BH; Rc[2] := OX + BW; Rc[3] := CH - OY - PY0;
    R := WinScrollWindow(Client, -ScrollD, ScrollDY, LongInt(@Rc), 0, 0, 0, 0);
    ScrollD := 0; ScrollDY := 0;
    If R <> 2 Then
    Begin
      DirN := 0;
      Dirty(0, PY0, BW - 1, BH - 1);
      Dirty(0, 0, BW - 1, PY0 - 1);
    End;
  End;
  For I := 0 To DirN - 1 Do BlitRect(H, DX1[I], DY1[I], DX2[I], DY2[I]);
  DirN := 0;
End;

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

Procedure OutTxt(X, Y : LongInt; S : String; Fg0, Bg0 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg0, Bg0, 0);
End;

Procedure SetMsg;
Begin
  If PadMsgT > 0 Then Msg := PadMsg
  Else If DemoOn <> 0 Then
    Msg := 'D'#130'monstration : Lorenzo joue seul (une touche : retour au titre).'
  Else If Paused <> 0 Then Msg := 'Pause : Entr'#130'e ou P pour reprendre.'
  Else If Scr = SC_TITLE Then Msg := 'Entr'#130'e : nouvelle partie   D : d'#130'monstration   F1 : r'#138'gles'
  Else If (Scr = SC_OVER) Or (Scr = SC_WIN) Then Msg := 'Entr'#130'e : retour au titre   F2 : nouvelle partie'
  Else If PadReady Then
    Msg := 'Manette : stick : avancer  A : sauter  B ou X : courir, lancer  Menu : pause'
  Else Msg := 'Fl'#138'ches : avancer  Espace : sauter  Ctrl : courir, lancer  Entr'#130'e : pause';
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - StatH, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - StatH + 1, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - StatH + 3, Msg, CLR_BLACK, CLR_PALEGRAY);
  LastMsg := Msg;
End;

{ rendu de l'ecran courant et recopie (hors de WM_PAINT) }
Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If Scr = SC_PLAY Then RenderPlay(False);
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  Flush(Hps);
  SetMsg;
  If Msg <> LastMsg Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Rc : Array[0..3] Of LongInt; X1, Y1, X2, Y2 : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  FBar(0, 0, OX - 3, CH - 1, CLR_PALEGRAY);
  FBar(OX + BW + 2, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  FBar(0, 0, CW - 1, OY - 3, CLR_PALEGRAY);
  FBar(0, OY + BH + 2, CW - 1, CH - StatH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  { partie de l'image a refaire (coordonnees de PM : y vers le haut) }
  X1 := Rc[0] - OX; X2 := Rc[2] - 1 - OX;
  Y1 := CH - Rc[3] - OY; Y2 := CH - 1 - Rc[1] - OY;
  If (Rc[2] <= Rc[0]) Or (Rc[3] <= Rc[1]) Then
  Begin
    X1 := 0; Y1 := 0; X2 := BW - 1; Y2 := BH - 1;
  End;
  BlitRect(Hps, X1, Y1, X2, Y2);
  SetMsg;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Menus, clavier, manette                                               }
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
  SetMark(CM_DEMO, DemoOn <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_PAUSE, Paused <> 0);
  For K := 0 To 2 Do SetMark(CM_SPD1 + K, SpeedOpt = K);
  For K := 0 To 7 Do SetMark(CM_WORLD1 + K, StartWorld = K + 1);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function TimerMs : LongInt;
Begin
  Case SpeedOpt Of
    0 : TimerMs := 40;
    2 : TimerMs := 24;
  Else
    TimerMs := 30;
  End;
End;

{ cadence de repetition du clavier : rapide pendant le jeu, rendue ensuite }
Procedure TypeSet(On : Boolean);
Var V : LongInt;
Begin
  If On And (TypeOn = 0) Then
  Begin
    TypeOld := KrnKbdCtl(9, -1);
    Dummy := KrnKbdCtl(9, 0);
    V := KrnKbdCtl(9, -1);
    TypeOn := 1;
    If V = 0 Then
    Begin
      FirstHold := 10; RepHold := 3;
    End
    Else
    Begin
      FirstHold := 19; RepHold := 5;
    End;
  End
  Else If (Not On) And (TypeOn <> 0) Then
  Begin
    Dummy := KrnKbdCtl(9, TypeOld);
    TypeOn := 0;
  End;
End;

Procedure TogglePause;
Begin
  If Scr <> SC_PLAY Then Exit;
  If Paused <> 0 Then Paused := 0 Else Paused := 1;
  If Paused = 0 Then FullReq := 1;
  Snd(SND_PAUSE);
  SetMarks;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Le Grand Ca'#139'man a vol'#130' les huit pi'#138'ces de la Grande Pompe. Lorenzo, plombier, traverse ' +
       '8 mondes de 4 niveaux ; chaque ch'#131'teau rend une pi'#138'ce.' + Chr(10) + Chr(10));
  LAdd('Allez vers la droite jusqu''au m'#131't (plus on l''attrape haut, plus il rapporte). Au ch'#131'teau, ' +
       'la vanne derri'#138're le pont fait tomber le gardien dans la lave.' + Chr(10) + Chr(10));
  LAdd('Sautez sur les ennemis. Le crocodile et la cistude se replient : poussez la boule, elle renverse ' +
       'tout. Un coup de t'#136'te ouvre les blocs dor'#130's et casse les briques (grand Lorenzo).' + Chr(10) + Chr(10));
  LAdd('Champignon dor'#130' : Lorenzo grandit. Cl'#130' ' + Chr(133) + ' molette : il lance des cl'#130's (Ctrl). ' +
       #144'toile : invincible. Champignon bleu ou 100 pi'#138'ces : une vie. Cl'#130' de plombier : 1000 points, ' +
       '5 cl'#130's : une vie.' + Chr(10) + Chr(10));
  LAdd('Tuyaux : Bas sur certains tuyaux fait entrer Lorenzo. Au monde 1-1, le premier tuyau m'#138'ne ' + Chr(133) +
       ' un grand souterrain (4 '#130'crans de profondeur) plein de pi'#138'ces, sans aucun danger et sans ' +
       'compte ' + Chr(133) + ' rebours ; le tuyau du fond ram'#138'ne au deuxi'#138'me tuyau.' + Chr(10) + Chr(10));
  LAdd('Attention : le champignon empoisonn'#130' (violet ' + Chr(133) + ' pois verts) co'#150'te une vie, ' +
       'quel que soit l'''#130'tat de Lorenzo.');
  Dummy := LMsgBox('Lorenzo - R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier :' + Chr(10) + '  Fl'#138'ches gauche, droite : avancer (la fl'#138'che oppos'#130'e ou Bas arr'#136'te)' +
       Chr(10) + '  Espace ou Haut : sauter (tenir pour sauter plus haut)' + Chr(10));
  LAdd('  Ctrl ou Alt (ou Maj) : courir ; Lorenzo m'#130'canicien lance une cl'#130 + Chr(10) +
       '  Bas : se baisser, entrer dans un tuyau' + Chr(10) + '  Entr'#130'e ou P : pause ; F2 : nouvelle partie ; ' +
       'D : d'#130'monstration ; F1 : r'#138'gles' + Chr(10) + Chr(10));
  LAdd('Le clavier ne dit pas quand une touche est l'#131'ch'#130'e : Lorenzo garde sa direction pendant un saut ' +
       'ou une course, puis s''arr'#136'te un peu apr'#138's. La manette donne un contr'#147'le exact.' + Chr(10) +
       Chr(10));
  LAdd('Manette (menu Manette) : stick ou croix : avancer, se baisser ; A : sauter ; B ou X : courir et ' +
       'lancer ; Menu : pause ; Affichage : nouvelle partie.');
  Dummy := LMsgBox('Lorenzo - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowCast;
Begin
  LClr;
  LAdd('Ennemis :' + Chr(10) + '  Taupiot : taupe au casque de mineur ; un saut l'''#130'crase.' + Chr(10) +
       '  Crocodile : se roule en boule d'''#130'cailles qu''on peut pousser.' + Chr(10) +
       '  Cistude : tortue des marais, fait demi-tour au bord du vide.' + Chr(10));
  LAdd('  Rat : rapide, sautille.' + Chr(10) + '  Martinet : vole en ondulant.' + Chr(10) +
       '  Dion'#130'e grise : sort des tuyaux.' + Chr(10) + '  Anguille : nage sous la mer.' + Chr(10) +
       '  M'#130'cano : automate qui lance des cl'#130's rouges.' + Chr(10));
  LAdd('  Cumulo : nuage d''orage qui l'#131'che des boulons br'#150'lants.' + Chr(10) +
       '  Grand Ca'#139'man et Machine ' + Chr(133) + ' vapeur : gardiens des ch'#131'teaux ; ' +
       'barres d'''#130'tincelles.' + Chr(10) + Chr(10));
  LAdd('Objets : champignon dor'#130', cl'#130' ' + Chr(133) + ' molette, '#130'toile, champignon de vie (bleu), ' +
       'champignon empoisonn'#130' (violet ' + Chr(133) + ' pois verts), cl'#130' de plombier, pi'#138'ces.');
  Dummy := LMsgBox('Lorenzo - Personnages et objets', MB_OK Or MB_INFORMATION);
End;

Procedure ShowScores;
Var K : LongInt; S : String;
Begin
  LClr;
  For K := 0 To 4 Do
  Begin
    If HsS[K] > 0 Then
    Begin
      S := IStr(K + 1) + '. ' + IStr(HsS[K]) + ' points, monde ' + IStr(HsW[K] Div 4 + 1) + '-' +
           IStr(HsW[K] Mod 4 + 1);
      If HsD[K] > 0 Then S := S + ', le ' + ZStr(HsD[K] Mod 100, 2) + '/' + ZStr((HsD[K] Div 100) Mod 100, 2) +
                              '/' + IStr(HsD[K] Div 10000);
      LAdd(S + Chr(10));
    End
    Else LAdd(IStr(K + 1) + '. -' + Chr(10));
  End;
  Dummy := LMsgBox('Lorenzo - Meilleurs scores', MB_OK Or MB_INFORMATION);
End;

{ Manette -> Etat de la manette... }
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

Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au clavier.');
    Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais il lui manque des fonctions.')
    Else LAdd('GAMEPAD.DLL est charg'#130'e, mais GpOpen a '#130'chou'#130' (code ' + IStr(PadErr) +
              ') : pas de contr'#147'leur USB utilisable.');
    Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis'#130'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch'#130'e et pr'#136'te.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' branch'#130'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N) + '.');
  Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadAsk := 0; PadPrev := 0; PadIn := 0;
End;

Procedure Command(Id : LongInt);
Begin
  If (Id >= CM_WORLD1) And (Id <= CM_WORLD1 + 7) Then
  Begin
    StartWorld := Id - CM_WORLD1 + 1;
    SaveIni;
    If Scr = SC_TITLE Then DrawTitle;
  End;
  Case Id Of
    CM_NEW :
      Begin
        DemoOn := 0; DemoAll := 0; DemoFast := 0;
        NewGame;
      End;
    CM_PAUSE : TogglePause;
    CM_DEMO :
      If DemoOn <> 0 Then StopDemo Else StartDemo;
    CM_SCORES : ShowScores;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SaveIni;
      End;
    CM_SPD1, CM_SPD2, CM_SPD3 :
      Begin
        SpeedOpt := Id - CM_SPD1;
        Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
        SaveIni;
      End;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_CAST : ShowCast;
    CM_ABOUT : Dummy := Ask('Lorenzo pour OS2-Zero (Presentation Manager) : jeu de plateformes ' + Chr(133) +
                            ' d'#130'filement, 8 mondes de 4 niveaux.' + Chr(10) + 'Niveaux, dessins, noms et ' +
                            'bruitages originaux ; Lorenzo vient du Plombier. Programme '#130'crit en Pascal et ' +
                            'compil'#130' par OS2PC.', 'A propos de Lorenzo', MB_OK Or MB_INFORMATION);
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then PadSay('Manette de jeu activ'#130'e.') Else PadSay('Manette de jeu d'#130'sactiv'#130'e.');
        SaveIni;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
        SaveIni;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        PadSay('Manette ' + IStr(PadIdx + 1) + ' choisie.');
      End;
    CM_PADINFO : PadStatus;
  End;
  SetMarks;
  Frame1;
End;

{ touche du clavier }
Procedure Arrow(K : LongInt);
Begin
  If KeyHold[K] > 0 Then KeyHold[K] := MaxI(KeyHold[K], RepHold) Else KeyHold[K] := FirstHold;
  KeyHold[1 - K] := 0;
  Latch := 0;
End;

Procedure JumpKey;
Begin
  If JumpHold > 0 Then JumpHold := MaxI(JumpHold, RepHold)
  Else
  Begin
    JumpHold := FirstHold + 2;
    If KeyHold[1] > 0 Then Latch := 1 Else If KeyHold[0] > 0 Then Latch := -1;
    LatchT := 0;
  End;
End;

{ touche qui fait commencer (titre, fin de partie) ou quitter la demonstration }
Function AnyStart : Boolean;
Begin
  AnyStart := True;
  If DemoOn <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If Scr = SC_TITLE Then
  Begin
    NewGame;
    Exit;
  End;
  If (Scr = SC_OVER) Or (Scr = SC_WIN) Then
  Begin
    If ScrT > 20 Then GoTitle;
    Exit;
  End;
  AnyStart := False;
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
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then
    Begin
      Command(CM_RULES);
      Exit;
    End;
    If Vk = VK_F2 Then
    Begin
      Command(CM_NEW);
      Exit;
    End;
    If (Fl And KC_ALT) <> 0 Then
      If (Vk <> VK_LEFT) And (Vk <> VK_RIGHT) And (Vk <> VK_UP) And (Vk <> VK_DOWN) And (Vk <> VK_SPACE) Then
      Begin
        KeyChar := False;
        Exit;
      End;
    If (Scr <> SC_PLAY) Or (DemoOn <> 0) Then
    Begin
      If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_SPACE) Or (DemoOn <> 0) Then
      Begin
        If AnyStart Then Exit;
      End;
      If Scr <> SC_PLAY Then Exit;
    End;
    Case Vk Of
      VK_LEFT : Arrow(0);
      VK_RIGHT : Arrow(1);
      VK_UP, VK_SPACE : JumpKey;
      VK_DOWN :
        Begin
          If DownHold > 0 Then DownHold := MaxI(DownHold, RepHold) Else DownHold := FirstHold;
          Latch := 0; KeyHold[0] := 0; KeyHold[1] := 0;
        End;
      VK_PAUSE, VK_ENTER, VK_NEWLINE : TogglePause;
      VK_ESC : If Paused = 0 Then TogglePause;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    If (Fl And (KC_ALT Or KC_CTRL)) <> 0 Then
    Begin
      KeyChar := False;
      Exit;
    End;
    Case UpCase(Chr(Ch)) Of
      'P' : TogglePause;
      'D' : If (Scr = SC_TITLE) Or (DemoOn <> 0) Then Command(CM_DEMO);
      ' ' : If Not AnyStart Then JumpKey;
    Else
      If DemoOn <> 0 Then StopDemo Else KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ manette : lue a chaque tic }
Procedure PadPoll;
Var R, B, Nw, X, Y, Cn : LongInt;
Begin
  If PadMsgT > 0 Then Dec(PadMsgT);
  PadIn := 0;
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
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then PadSay('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e.')
    Else
    Begin
      PadSay('Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.');
      RumbleT := 0;
      If (Scr = SC_PLAY) And (Paused = 0) And (DemoOn = 0) Then TogglePause;
    End;
    Exit;
  End;
  If PadConn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  { boutons a l'appui }
  If (Nw And (GB_A Or GB_MENU Or GB_VIEW Or GB_B)) <> 0 Then
  Begin
    If DemoOn <> 0 Then
    Begin
      StopDemo;
      Exit;
    End;
    If (Scr = SC_TITLE) And ((Nw And (GB_A Or GB_MENU)) <> 0) Then
    Begin
      NewGame;
      Exit;
    End;
    If ((Scr = SC_OVER) Or (Scr = SC_WIN)) And ((Nw And GB_A) <> 0) Then
    Begin
      If ScrT > 20 Then GoTitle;
      Exit;
    End;
  End;
  If Scr <> SC_PLAY Then Exit;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    TogglePause;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    If Ask('Abandonner la partie et en commencer une nouvelle ?', 'Lorenzo', MB_YESNO Or MB_QUERY) = MBID_YES Then
      Command(CM_NEW);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then TogglePause;
    Exit;
  End;
  { tenue : direction, saut, course }
  X := GpSt[2]; Y := GpSt[3];
  If (X > GP_DZ) Or ((B And GB_RIGHT) <> 0) Then PadIn := PadIn Or IB_R;
  If (X < -GP_DZ) Or ((B And GB_LEFT) <> 0) Then PadIn := PadIn Or IB_L;
  If (Y < -GP_DZ * 2) Or ((B And GB_DOWN) <> 0) Then PadIn := PadIn Or IB_DOWN;
  If (B And GB_A) <> 0 Then PadIn := PadIn Or IB_JUMP;
  If (B And (GB_B Or GB_X)) <> 0 Then PadIn := PadIn Or IB_RUN;
  If PadIn <> 0 Then Latch := 0;
End;

{ un tic de la minuterie }
Procedure TimerTick;
Var Act, N, K : LongInt;
Begin
  If (InDlg > 0) Or (MenuOn > 0) Then Exit;
  Act := Ord(WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  TypeSet((Act <> 0) And (Scr = SC_PLAY) And (DemoOn = 0));
  If (Act = 0) And (DemoOn = 0) Then
  Begin
    If (Scr = SC_PLAY) And (Paused = 0) Then
    Begin
      Paused := 1;
      SetMarks;
      Frame1;
    End;
    Exit;
  End;
  Inc(Tick);
  If (Scr <> SC_PLAY) Or (Paused <> 0) Then
  Begin
    LastMs := KTicks; StepAcc := 0;
  End;
  PadPoll;
  Inc(ScrT);
  Case Scr Of
    SC_TITLE :
      If ScrT > 600 Then StartDemo;
    SC_INTRO :
      If (ScrT > 75) Or ((DemoFast > 1) And (ScrT > 8)) Then StartPlay;
    SC_PLAY :
      If Paused = 0 Then
      Begin
        { pas fixe : si la minuterie prend du retard (dessin lent), un ou
          deux pas de plus rattrapent le temps perdu }
        K := KTicks;
        StepAcc := StepAcc + MinI(K - LastMs, 3 * TimerMs);
        LastMs := K;
        N := StepAcc Div TimerMs;
        If N < 1 Then N := 1;
        If N > 3 Then N := 3;
        StepAcc := StepAcc - N * TimerMs;
        If StepAcc < -TimerMs Then StepAcc := -TimerMs;
        If DemoFast > 1 Then N := DemoFast;
        For K := 1 To N Do
          If (Scr = SC_PLAY) And (Paused = 0) Then GameStep;
        If Scr = SC_PLAY Then Lightning;
      End;
    SC_OVER :
      If ScrT > 250 Then GoTitle;
    SC_WIN :
      If ScrT > 330 Then
      Begin
        If DemoAll <> 0 Then
        Begin
          Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
          Exit;
        End;
        GoTitle;
      End;
  End;
  Frame1;
End;

{ ---- /BENCH : temps de la simulation et du dessin de l'image (sans
  fenetre ni son ; resultats sur COM1). Trois tours ; dans chaque tour,
  les demonstrations de quatre niveaux (1-1, 2-1 sous l'orage, 2-2 sous la
  mer, 3-4 au chateau), puis la descente du souterrain du 1-1 (defilement
  vertical). L'empreinte de l'image (Fb, une image sur 32) doit etre la
  meme d'une version du programme a l'autre. ---- }

Const
  BenchLv : Array[0..3] Of LongInt = (0, 4, 5, 11);

Var
  BenchH, BenchHT : LongInt;

Procedure BenchHash;
Var I, H, T : LongInt;
Begin
  T := KTicks;
  H := BenchH;
  For I := 0 To BW * BH - 1 Do H := H * 31 + Fb[I];
  BenchH := H;
  BenchHT := BenchHT + KTicks - T;
End;

Procedure BenchFrame(N : LongInt);
Begin
  RenderPlay(False);
  Lightning;
  DirN := 0; ScrollD := 0; ScrollDY := 0;
  If (N Mod 32) = 0 Then BenchHash;
End;

Procedure BenchStart(L : LongInt);
Begin
  FillChar(G, SizeOf(G), 0);
  G.Stage := L; G.Lives := 3; G.Size := DemoSize[L];
  StartLevel;
  FullReq := 1; BumpHole := 0; PrN := 0; CuN := 0; DirN := 0; DrawnCam := 0; DrawnCamY := 0;
  WxInit;
End;

Procedure RunBench;
Var Tour, J, L, N, T, Tot, Rf, Fr : LongInt; S, P : String;
Begin
  SimMode := 0;
  LoadFont;
  InitBmi;
  Log('LORENZO /BENCH : debut');
  For Tour := 1 To 3 Do
  Begin
    CSeed := 12345; Tot := 0; Fr := 0;
    S := 'LORENZO /BENCH : tour ' + IStr(Tour) + ' :';
    For J := 0 To 4 Do
    Begin
      BenchH := 0; BenchHT := 0; N := 0;
      If J < 4 Then
      Begin
        L := BenchLv[J];
        BenchStart(L);
        DemoStart(L);
        T := KTicks;
        While (G.Out = OUT_NONE) And (N < 3000) Do
        Begin
          G.In0 := DemoNext;
          SimStep;
          Inc(N);
          BenchFrame(N);
        End;
      End
      Else
      Begin
        { souterrain : Bas sur le premier tuyau, descente, sortie }
        BenchStart(0);
        For L := 0 To SpN - 1 Do SpDone[L] := 1;
        PlaceLor(SecC);
        G.CamX := FDiv((SecC - 4) * TS, 1024) * 1024;
        Rf := 6;
        T := KTicks;
        While (N < 3000) And ((G.InRoom = 2) Or (N < 50) Or (G.St <> ST_PLAY)) Do
        Begin
          If (N < 5) Or (G.InRoom = 2) Then G.In0 := DeepIn(N, Rf) Else G.In0 := IB_DOWN;
          If N < 5 Then G.In0 := 0;
          SimStep;
          Inc(N);
          BenchFrame(N);
        End;
      End;
      T := KTicks - T - BenchHT;
      Tot := Tot + T; Fr := Fr + N;
      If J < 4 Then P := IStr(BenchLv[J] Div 4 + 1) + '-' + IStr(BenchLv[J] Mod 4 + 1) Else P := 'souterrain';
      P := P + ' ' + IStr(T) + ' ms/' + IStr(N);
      S := S + ' ' + P;
      Log('LORENZO /BENCH : tour ' + IStr(Tour) + ', ' + P + ' images, empreinte ' + IStr(BenchH));
    End;
    Log(S);
    Log('LORENZO /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms pour ' + IStr(Fr) + ' images, ' +
        IStr(Tot * 1000 Div Fr) + ' us par image');
    { la simulation seule (les memes demonstrations, sans image), dix fois }
    SimMode := 1; N := 0;
    T := KTicks;
    For J := 1 To 10 Do
      For L := 0 To 3 Do
      Begin
        BenchStart(BenchLv[L]);
        DemoStart(BenchLv[L]);
        While G.Out = OUT_NONE Do
        Begin
          G.In0 := DemoNext;
          SimStep;
          Inc(N);
        End;
      End;
    T := KTicks - T;
    SimMode := 0;
    Log('LORENZO /BENCH : tour ' + IStr(Tour) + ' : simulation seule ' + IStr(T) + ' ms pour ' + IStr(N) +
        ' pas, points ' + IStr(G.Score));
  End;
  Log('LORENZO /BENCH : fin');
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      If Lo16(Mp1) = 1 Then TimerTick;
    WM_INITMENU :
      Begin
        Inc(MenuOn);
        If MenuOn = 1 Then SetMarks;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_MENUEND :
      Begin
        { PMWIN envoie un WM_INITMENU par sous-menu ouvert mais un seul
          WM_MENUEND a la fermeture : le menu est ferme pour de bon (le
          compteur ne revenait jamais a 0 et le jeu restait fige apres
          Echap, demande 216) }
        MenuOn := 0;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        MenuOn := 0;
        Command(Lo16(Mp1));
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus et programme principal                                          }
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

Var
  Flg, H0, H1, H2, H3, H4, H5, Dis, Sw, Sh, Fw, Fh, M, K, Er, X, Y, Bx : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  InDlg := 0; MenuOn := 0; Tick := 0; SimMode := 0;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadPend := 0; PadIn := 0; PadAsk := 0;
  RumbleT := 0; RumbleBig := 0; PadMsgT := 0; PadMsg := '';
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  CSeed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '';
  Client := 0; Frame := 0; SoundOn := 1; SndCur := 0; SndEnd := 0; SpeedOpt := 1; StartWorld := 1;
  TestMode := 0; DemoOn := 0; DemoAll := 0; DemoFast := 0; DemoLog := 0; ShotStep := 0; OptLevel := -1; OptCol := 0;
  NoIni := 0; Paused := 0; Scr := 0; ScrT := 0;
  CW := CWant; CH := CHWant; FullReq := 1; PrN := 0; CuN := 0; DirN := 0; DrawnCam := 0; ScrollD := 0;
  DrawnCamY := 0; ScrollDY := 0; CellT := PY0; CellB := BH - 1;
  ClipT := 0; ClipB := BH - 1; HudSig := ''; BumpHole := 0; WxN := 0; FlashWait := 0; FlashT := 300;
  TypeOn := 0; FirstHold := 19; RepHold := 5; RunPrev := 0;
  For K := 0 To 4 Do
  Begin
    HsS[K] := 0; HsW[K] := 0; HsD[K] := 0;
  End;
  FillChar(G, SizeOf(G), 0);
  InitTKind;
  IniPathSet;
  LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For Er := 1 To Length(S) Do S[Er] := UpCase(S[Er]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), CSeed, Er);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/NIVEAU:') Then
    Begin
      X := Ord(S[9]) - 48;
      If Length(S) >= 11 Then Y := Ord(S[11]) - 48 Else Y := 1;
      If (X >= 1) And (X <= 8) And (Y >= 1) And (Y <= 4) Then OptLevel := (X - 1) * 4 + Y - 1;
    End;
    If (Length(S) > 5) And (Copy(S, 1, 5) = '/COL:') Then Val(Copy(S, 6, 20), OptCol, Er);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ECRAN:') Then Val(Copy(S, 8, 20), ShotStep, Er);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/VITE:') Then
    Begin
      Val(Copy(S, 7, 20), DemoFast, Er);
      DemoFast := Clamp(DemoFast, 1, 8);
    End;
    If S = '/DEMO' Then DemoOn := 1;
    If S = '/TOUT' Then DemoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/NOINI' Then NoIni := 1;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 2 Then
  Begin
    RunBench;
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  If DemoAll <> 0 Then
  Begin
    DemoOn := 1; DemoLog := 1;
  End;
  If (DemoOn <> 0) And (ParamCount > 0) Then DemoLog := 1;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitBmi;
  MakeSounds;
  Dummy := WinRegisterClass(Hab, Z('LORENZO'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('LORENZO'), Z2('Lorenzo'), 0, 0, 0,
                              LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'Entr'#130'e');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SCORES, '~Meilleurs scores...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Vitesse ~lente');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Vitesse ~normale');
  MItem(MIS_TEXT, 0, CM_SPD3, 'Vitesse ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 220, '~Monde de d'#130'part');
  H5 := MenuOpen;
  For K := 0 To 7 Do MItem(MIS_TEXT, 0, CM_WORLD1 + K, 'Monde ~' + IStr(K + 1));
  MenuClose(H5, 8);
  MenuClose(H3, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'Ma~nette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_CAST, '~Personnages et objets');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Lorenzo');
  MenuClose(H2, 5);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1]; Bx := -Rc[0];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  { l'image commence sur une colonne multiple de 8 : le defilement de
    l'ecran deplace alors des octets entiers }
  X := X - ((X + Bx + OX) Mod 8);
  If X < 0 Then X := X + 8;
  If Y < 0 Then Y := Sh - Fh;
  If Y < 0 Then Y := 0;
  SetMarks;
  If DemoOn <> 0 Then StartDemo
  Else If OptLevel >= 0 Then NewGame
  Else GoTitle;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TypeSet(False);
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
{$ENDIF}

{$IFNDEF OS2PC}
{ ==================================================================== }
{ Outil hote (Free Pascal) : recherche des demonstrations               }
{ ==================================================================== }
{ fpc -Mtp -O2 LORENZO.PAS : LORENZO CHERCHE fichier -> enregistrements
  (recherche en faisceau sur la simulation a pas fixe) ;
  LORENZO VERIFIE -> rejoue les enregistrements du source. }

Procedure SndHook(N : LongInt);
Begin
End;

Procedure RumbleHook(N : LongInt);
Begin
End;

Const
  MacroN = 4;
  NAct = 10;
  BeamW = 220;
  MaxDepth = 1400;
  ActCode : Array[0..NAct - 1] Of LongInt = (5, 13, 1, 9, 0, 8, 2, 10, 6, 14);

Var
  SZ : LongInt;
  CurB, NxtB : PByteArr;
  CurN, NxtN : LongInt;
  CandScore, CandKey, CandPar, CandAct, Order : Array[0..BeamW * NAct - 1] Of LongInt;
  PathPar, PathAct : Array[0..MaxDepth, 0..BeamW - 1] Of LongInt;
  Inputs : Array[0..30000] Of LongInt;
  NIn : LongInt;
  OutF : Text;
  AllS : Array[0..3999] Of String;
  NAll : LongInt;
  DFirst, DCount, DSize : Array[0..31] Of LongInt;

Function Reached : Boolean;
Begin
  Reached := (G.St = ST_FLAG) Or (G.St = ST_WALKIN) Or (G.St = ST_TALLY) Or (G.St = ST_BRIDGE) Or
             ((G.St = ST_END) And (G.Out = OUT_DONE));
End;

Function KeyOf : LongInt;
Begin
  KeyOf := ((G.LX Div 1024) * 31 + (G.LY Div 2048)) * 17 + (G.LVX + 2000) Div 400 + (G.LVY + 3000) Div 700 * 7 +
           G.Size * 100003 + G.Gnd * 7919;
End;

Function Score : LongInt;
Begin
  Score := G.LX + G.Size * 3 * TS - G.Inv * 20;
End;

Procedure QSort(L, R : LongInt);
Var I, J, P, T : LongInt;
Begin
  I := L; J := R; P := CandScore[Order[(L + R) Div 2]];
  Repeat
    While CandScore[Order[I]] > P Do Inc(I);
    While CandScore[Order[J]] < P Do Dec(J);
    If I <= J Then
    Begin
      T := Order[I]; Order[I] := Order[J]; Order[J] := T;
      Inc(I); Dec(J);
    End;
  Until I > J;
  If L < J Then QSort(L, J);
  If I < R Then QSort(I, R);
End;

{ cherche une suite d'entrees qui finit le niveau G.Stage (etat deja
  initialise) ; rend Vrai et remplit Inputs }
Function Search : Boolean;
Var D, I, A, S, N, K, J, BestD, BestI, BestA, Lim : LongInt; Ok, Dup : Boolean;
  Tmp : PByteArr; Keys : Array[0..BeamW - 1] Of LongInt;
  CandB : PByteArr;
Begin
  Search := False;
  GetMem(CandB, SZ * BeamW * NAct);
  CurN := 1;
  SaveSnap(@CurB^[0]);
  BestD := -1; BestI := 0; BestA := 0;
  Lim := MinI(MaxDepth, (LvTime * 12) Div MacroN);
  D := 0;
  While (D < Lim) And (BestD < 0) And (CurN > 0) Do
  Begin
    N := 0;
    For I := 0 To CurN - 1 Do
      For A := 0 To NAct - 1 Do
        If BestD < 0 Then
        Begin
          LoadSnap(@CurB^[I * SZ]);
          For S := 1 To MacroN Do
            If G.St = ST_PLAY Then
            Begin
              G.In0 := ActCode[A];
              SimStep;
            End;
          If Reached Then
          Begin
            BestD := D; BestI := I; BestA := A;
          End
          Else If (G.St = ST_PLAY) Or (G.St = ST_PIPEUP) Then
          Begin
            CandScore[N] := Score; CandKey[N] := KeyOf; CandPar[N] := I; CandAct[N] := A;
            SaveSnap(@CandB^[N * SZ]);
            Order[N] := N;
            Inc(N);
          End;
        End;
    If BestD >= 0 Then Break;
    If N = 0 Then Break;
    QSort(0, N - 1);
    NxtN := 0;
    For K := 0 To N - 1 Do
      If NxtN < BeamW Then
      Begin
        J := Order[K];
        Dup := False;
        For I := 0 To NxtN - 1 Do
          If Keys[I] = CandKey[J] Then Dup := True;
        If Not Dup Then
        Begin
          Keys[NxtN] := CandKey[J];
          Move(CandB^[J * SZ], NxtB^[NxtN * SZ], SZ);
          PathPar[D, NxtN] := CandPar[J]; PathAct[D, NxtN] := CandAct[J];
          Inc(NxtN);
        End;
      End;
    Tmp := CurB; CurB := NxtB; NxtB := Tmp;
    CurN := NxtN;
    Inc(D);
  End;
  FreeMem(CandB, SZ * BeamW * NAct);
  If BestD < 0 Then
  Begin
    If CurN > 0 Then LoadSnap(@CurB^[0]);
    WriteLn('  echec : profondeur ', D, ' meilleur x ', G.LX / TS : 0 : 2, ' y ', G.LY / TS : 0 : 2, ' faisceau ', CurN);
    If (ParamStr(5) = 'T') And (D > 0) Then
    Begin
      K := D - 1; I := 0;
      While K >= 0 Do
      Begin
        For S := 0 To MacroN - 1 Do Inputs[K * MacroN + S] := ActCode[PathAct[K, I]];
        I := PathPar[K, I];
        Dec(K);
      End;
      J := G.Stage; A := G.Size;
      FillChar(G, SizeOf(G), 0); G.Stage := J; G.Size := A; G.Lives := 3;
      StartLevel;
      For K := 0 To D * MacroN - 1 Do
      Begin
        G.In0 := Inputs[K];
        SimStep;
        If K Mod 4 = 3 Then WriteLn(K : 5, ' in=', G.In0 : 2, ' St=', G.St, ' X=', G.LX / TS : 6 : 2, ' Y=', G.LY / TS : 6 : 2,
          ' VX=', G.LVX, ' VY=', G.LVY, ' Gnd=', G.Gnd, ' sz=', G.Size);
      End;
    End;
    Exit;
  End;
  { chemin : actions de la racine jusqu'au noeud gagnant }
  NIn := (BestD + 1) * MacroN;
  K := BestD;
  A := BestA; I := BestI;
  While K >= 0 Do
  Begin
    For S := 0 To MacroN - 1 Do Inputs[K * MacroN + S] := ActCode[A];
    If K > 0 Then
    Begin
      A := PathAct[K - 1, I]; I := PathPar[K - 1, I];
    End;
    Dec(K);
  End;
  Search := True;
End;

{ rejoue Inputs depuis le debut du niveau ; rend Vrai si le niveau est fini }
Function Replay(Sz0 : LongInt) : Boolean;
Var K : LongInt;
Begin
  G.Stage := G.Stage; G.Size := Sz0; G.CheckOn := 0;
  StartLevel;
  K := 0;
  While (G.Out = OUT_NONE) And (K < 20000) Do
  Begin
    If K < NIn Then G.In0 := Inputs[K] Else G.In0 := 0;
    SimStep;
    Inc(K);
  End;
  Replay := G.Out = OUT_DONE;
End;

Procedure Encode(L : LongInt);
Var K, C, N : LongInt; S : String;
Begin
  DFirst[L] := NAll; S := '';
  K := 0;
  While K < NIn Do
  Begin
    C := Inputs[K]; N := 1;
    While (K + N < NIn) And (Inputs[K + N] = C) And (N < 75) Do Inc(N);
    S := S + Chr(48 + C) + Chr(47 + N);
    If Length(S) >= 120 Then
    Begin
      AllS[NAll] := S; Inc(NAll); S := '';
    End;
    K := K + N;
  End;
  If S <> '' Then
  Begin
    AllS[NAll] := S; Inc(NAll);
  End;
  DCount[L] := NAll - DFirst[L];
End;

Procedure WriteArr(Name : String; Var A : Array Of LongInt);
Var K : LongInt;
Begin
  Write(OutF, '  ', Name, ' : Array[0..31] Of LongInt = (');
  For K := 0 To 31 Do
  Begin
    Write(OutF, A[K]);
    If K < 31 Then Write(OutF, ', ');
    If K = 15 Then Write(OutF, #13#10'    ');
  End;
  WriteLn(OutF, ');');
End;

Procedure WriteDemo(Fn : String);
Var K, J : LongInt; S : String;
Begin
  Assign(OutF, Fn);
  Rewrite(OutF);
  WriteLn(OutF, '{ DEBUT DES ENREGISTREMENTS }');
  WriteLn(OutF, '{ suites d''entrees trouvees par LORENZO CHERCHE (Free Pascal) : ne pas modifier a la main }');
  WriteLn(OutF, 'Const');
  WriteLn(OutF, '  NDemoStr = ', NAll, ';');
  WriteLn(OutF, '  DemoStr : Array[0..', NAll - 1, '] Of String = (');
  For K := 0 To NAll - 1 Do
  Begin
    S := '';
    For J := 1 To Length(AllS[K]) Do
      If AllS[K][J] = '''' Then S := S + '''''' Else S := S + AllS[K][J];
    Write(OutF, '    ''', S, '''');
    If K < NAll - 1 Then WriteLn(OutF, ',') Else WriteLn(OutF, ');');
  End;
  WriteArr('DemoFirst', DFirst);
  WriteArr('DemoCount', DCount);
  WriteArr('DemoSize', DSize);
  WriteLn(OutF, '{ FIN DES ENREGISTREMENTS }');
  Close(OutF);
End;

Procedure DoSearch(Fn : String; L0, L1 : LongInt);
Var L, LSz, K : LongInt; Ok : Boolean;
Begin
  SZ := SnapSize;
  GetMem(CurB, SZ * BeamW); GetMem(NxtB, SZ * BeamW);
  NAll := 0; LSz := 0;
  For L := 0 To 31 Do
  Begin
    DFirst[L] := 0; DCount[L] := 0; DSize[L] := 0;
  End;
  For L := L0 To L1 Do
  Begin
    FillChar(G, SizeOf(G), 0);
    G.Stage := L; G.Size := LSz; G.Lives := 3;
    StartLevel;
    If LvErr <> 0 Then WriteLn('niveau ', L div 4 + 1, '-', L mod 4 + 1, ' : erreur de recette ', LvErr);
    Write('niveau ', L Div 4 + 1, '-', L Mod 4 + 1, ' (', LvW, ' colonnes, taille ', LSz, ') : ');
    Ok := Search;
    If Ok Then
    Begin
      Ok := Replay(LSz);
      If Ok Then
      Begin
        DSize[L] := LSz;
        Encode(L);
        WriteLn('trouve, ', NIn, ' pas, rejoue OK, taille finale ', G.Size, ', points ', G.Score);
        LSz := G.Size;
      End
      Else WriteLn('trouve mais le rejeu echoue !');
    End;
    If Not Ok Then
    Begin
      DSize[L] := LSz;
      DFirst[L] := NAll; DCount[L] := 0;
    End;
  End;
  WriteDemo(Fn);
End;

{ rejoue les enregistrements du source (comme /TEST dans OS2-Zero) }
Procedure DoVerify;
Var L, K, Ok, Steps : LongInt;
Begin
  Ok := 0;
  For L := 0 To 31 Do
  Begin
    FillChar(G, SizeOf(G), 0);
    G.Stage := L; G.Size := DemoSize[L]; G.Lives := 3;
    StartLevel;
    DemoStart(L);
    Steps := 0;
    While (G.Out = OUT_NONE) And (Steps < 20000) Do
    Begin
      G.In0 := DemoNext;
      SimStep;
      Inc(Steps);
    End;
    Write('niveau ', L Div 4 + 1, '-', L Mod 4 + 1, ' : ');
    If G.Out = OUT_DONE Then
    Begin
      Inc(Ok);
      WriteLn('termine en ', Steps, ' pas (', G.Score, ' points)');
    End
    Else WriteLn('ECHEC (sortie ', G.Out, ', x ', G.LX Div TS, ')');
  End;
  WriteLn(Ok, ' niveaux sur 32 termines par la demonstration.');
End;



{ personnages visibles pendant la demonstration d'un niveau (choix des
  captures avec /ECRAN:n) : un pas sur 20 }
Procedure DoView(L : LongInt);
Var K, I, Steps : LongInt; S : String;
Begin
  FillChar(G, SizeOf(G), 0);
  G.Stage := L; G.Size := DemoSize[L]; G.Lives := 3;
  StartLevel;
  DemoStart(L);
  Steps := 0;
  While (G.Out = OUT_NONE) And (Steps < 20000) Do
  Begin
    G.In0 := DemoNext;
    SimStep;
    Inc(Steps);
    If Steps Mod 20 = 0 Then
    Begin
      S := '';
      For I := 0 To MaxE - 1 Do
        If (E[I].K <> 0) And (E[I].K < EK_COINPOP) And (E[I].X + E[I].W > G.CamX) And (E[I].X < G.CamX + 576 * 128) Then
          S := S + ' ' + IStr(E[I].K);
      WriteLn(Steps : 5, ' col ', G.LX Div TS : 4, ' taille ', G.Size, ' :', S);
    End;
  End;
End;

{ carte d'un niveau en caracteres (mise au point des recettes) }
Procedure DoMap(L : LongInt);
Const TC : String[27] = '.#=BQUHpPpP?-~<o>$^LSC/|!_g';
Var R, C, C0, I, T : LongInt; S : String;
Begin
  FillChar(G, SizeOf(G), 0);
  G.Stage := L; G.Lives := 3;
  StartLevel;
  WriteLn('niveau ', L Div 4 + 1, '-', L Mod 4 + 1, ' LvW=', LvW, ' genre=', LvKind, ' theme=', LvTh, ' err=', LvErr,
    ' pole=', PoleC, ' porte=', DoorC, ' salle=', RoomC0, ' sec=', SecC, ' ret=', RetC, ' sortie=', ExitC,
    ' pont=', BridgeL, '-', BridgeR, ' items=', ItN, ' spawns=', SpN);
  C0 := 0;
  While C0 < MaxI(LvW, RoomC0 + 18) Do
  Begin
    S := '';
    For C := C0 To MinI(C0 + 119, MaxCol - 1) Do
      If C Mod 10 = 0 Then S := S + Chr(48 + (C Div 10) Mod 10) Else S := S + ' ';
    WriteLn('   ', S);
    For R := 0 To NR - 1 Do
    Begin
      S := '';
      For C := C0 To MinI(C0 + 119, MaxCol - 1) Do
      Begin
        T := Fg[R * MaxCol + C];
        If T < 27 Then S := S + TC[T + 1] Else S := S + '*';
        For I := 0 To SpN - 1 Do
          If (SpC[I] = C) And (SpR[I] = R) Then S[Length(S)] := Chr(96 + SpK[I]);
      End;
      WriteLn(R : 2, ' ', S);
    End;
    S := '';
    For C := C0 To MinI(C0 + 119, MaxCol - 1) Do
    Begin
      S := S + ' ';
      For I := 0 To SpN - 1 Do
        If (SpC[I] = C) And (SpR[I] < 0) Then S[Length(S)] := Chr(96 + SpK[I]);
    End;
    WriteLn(' E ', S);
    C0 := C0 + 120;
  End;
  { souterrain profond : 44 rangees }
  If LvDeep <> 0 Then
  Begin
    WriteLn('souterrain profond : colonnes ', RoomC0, '-', RoomC0 + ViewC - 1, ', 44 rangees');
    For R := 0 To DeepH - 1 Do
    Begin
      S := '';
      For C := RoomC0 To RoomC0 + ViewC - 1 Do
      Begin
        T := Fg[R * MaxCol + C];
        If T < 27 Then S := S + TC[T + 1] Else S := S + '*';
      End;
      WriteLn(R : 2, ' ', S);
    End;
  End;
End;

{ trace : entree fixe pendant n pas }
Procedure DoTrace(L, Inp, N : LongInt);
Var K : LongInt;
Begin
  FillChar(G, SizeOf(G), 0);
  G.Stage := L; G.Lives := 3;
  StartLevel;
  For K := 1 To N Do
  Begin
    If K > 2 Then G.In0 := Inp Else G.In0 := 0;
    SimStep;
    WriteLn(K : 4, ' St=', G.St, ' X=', G.LX / TS : 7 : 2, ' Y=', G.LY / TS : 6 : 2, ' VX=', G.LVX, ' VY=', G.LVY,
      ' Gnd=', G.Gnd, ' cam=', G.CamX / TS : 6 : 2, ' sz=', G.Size, ' T=', G.Time);
  End;
End;

Var
  P1, P2 : String;
  V1, V2 : LongInt;
  L0, L1, Er : LongInt;

Begin
  SimMode := 1;
  InitTKind;
  P1 := ParamStr(1);
  If P1 = 'CHERCHE' Then
  Begin
    L0 := 0; L1 := 31;
    If ParamCount >= 3 Then
    Begin
      Val(ParamStr(3), L0, Er); L1 := L0;
    End;
    If ParamCount >= 4 Then Val(ParamStr(4), L1, Er);
    DoSearch(ParamStr(2), L0, L1);
  End
  Else If P1 = 'CARTE' Then
  Begin
    Val(ParamStr(2), L0, Er); DoMap(L0);
  End
  Else If P1 = 'TRACE' Then
  Begin
    Val(ParamStr(2), L0, Er); Val(ParamStr(3), V1, Er); Val(ParamStr(4), V2, Er); DoTrace(L0, V1, V2);
  End
  Else If P1 = 'VERIFIE' Then DoVerify
  Else If P1 = 'ESSAIS' Then RunTests
  Else If P1 = 'VUE' Then
  Begin
    Val(ParamStr(2), V1, Er);
    DoView(V1);
  End
  Else WriteLn('LORENZO CHERCHE fichier [premier [dernier]] | LORENZO VERIFIE');
End.
{$ENDIF}
