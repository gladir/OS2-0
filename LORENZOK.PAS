{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LORENZOK - Lorenzo Kart, le Grand Prix de la Pompe : jeu
                de course de karts en pseudo-3D (sol projete en
                perspective) pour le Presentation Manager d'OS2-Zero.
}

{ LORENZOK est un jeu de course de karts dans le genre des jeux de karts
  des annees 1990 : huit pilotes du monde de Lorenzo (LORENZO.PAS) se
  disputent la Grande Pompe sur seize circuits et quatre arenes.

  Propriete intellectuelle
  ------------------------
  Les regles et les mecaniques sont celles du genre (Grand Prix de coupes
  de quatre circuits avec des points par place, cylindrees 50, 100 et
  150 cc, contre-la-montre avec fantome, course libre, bataille, depart
  aux feux, cinq tours, pieces qui augmentent la vitesse, blocs a
  surprise qui donnent un objet au hasard selon la place, derapage et
  mini-turbo, sauts, remise en piste), mais tout le reste est original :
  le nom du jeu, les pilotes (ceux de Lorenzo), les objets (ecrou, cle a
  molette, boulon brulant, flaque de cambouis, pompe turbo, ressort,
  etoile, eclair de Cumulo, rat voleur), les seize circuits et les quatre
  arenes (traces ecrits pour ce jeu, tableau Trk), les dessins (tableaux
  de lettres faits a la main, karts et pilotes modeles en volumes par le
  programme), les sons et la musique (composes ici). Aucun nom, aucune
  image, aucun circuit et aucune musique d'un autre jeu n'est repris.

  Pilotes (vitesse, acceleration, poids, maniabilite)
  ---------------------------------------------------
  Lorenzo (le plombier : chandail gris, salopette ocre, casquette
  sarcelle ; equilibre), le Grand Caiman (haut-de-forme ; lourd et
  rapide), Taupiot (taupe au casque de mineur ; leger, vif), Cistude
  (tortue des marais ; maniable), Crocodile (lourd), le Rat (leger, tres
  vif), Mecano (automate a ressort ; vitesse) et Cumulo (nuage d'orage ;
  leger, adherent).

  Objets (blocs a surprise dores, tires au hasard selon la place)
  ---------------------------------------------------------------
  - Ecrou : part tout droit et ricoche sur les murs.
  - Cle a molette : file vers le kart qui precede.
  - Boulon brulant : suit la piste jusqu'au premier et eclate.
  - Flaque de cambouis : posee derriere le kart, fait tourner en toupie.
  - Pompe turbo : acceleration soudaine.
  - Ressort : grand saut (au-dessus des objets et des trous).
  - Etoile : invincible et plus rapide un moment.
  - Eclair de Cumulo : tous les autres karts rapetissent.
  - Rat voleur : invisible un moment, et vole l'objet d'un adversaire.
  - Pieces : deux pieces de plus.
  Chaque piece ramassee (10 au plus) augmente un peu la vitesse de
  pointe ; un choc en fait perdre. Une chute (eau, lave, vide) est suivie
  d'une remise en piste par le Martinet, qui se paie deux pieces.

  Modes
  -----
  Grand Prix (4 coupes de 4 circuits : 9, 6, 3 et 1 points aux quatre
  premiers ; il faut finir dans les quatre premiers, sinon on recommence
  le circuit, 3 essais), Contre-la-montre (seul, 3 pompes turbo, fantome
  du meilleur temps garde dans LORENZOK.Fnn), Course libre (un circuit au
  choix contre les 7 autres pilotes) et Bataille (4 karts, 3 bulles de
  savon chacun dans une arene ; chaque coup en creve une).

  Fonctionnement
  --------------
  - La simulation avance a pas fixe (30 ms en vitesse normale), en
    nombres entiers (1 texel du sol = 256 unites, angle : 1024 par tour) ;
    le meme code tourne sous Free Pascal (essais) et dans le programme
    PM, si bien que le fantome rejoue exactement le meilleur temps.
  - Un circuit est decrit par une ligne centrale (points de controle
    lisses en spline de Catmull-Rom) et des elements (blocs, pieces,
    turbos, tremplins, trous, tuyaux, taupiots, boue, glace) ; au depart,
    BuildTrack trace la carte de 256 x 256 cases (4 texels chacune), la
    distance a la ligne centrale et le numero du point le plus proche
    (tours, places, IA). Les arenes sont des cartes en lettres.
  - Rendu (RenderRace) : ciel en degrade et decor de fond qui tourne avec
    la camera, sol plan texture projete en perspective (une ligne
    d'ecran = une distance), puis les karts, objets et decors mis a
    l'echelle et tries par profondeur, et le tableau de bord (tour,
    chrono, objet, place, pieces, plan du circuit). Les karts sont
    modeles en volumes (BuildKart) et rendus une fois en 16 angles par
    empilement de tranches. L'image (576 x 376, 256 couleurs) est faite
    en memoire et recopiee par GpiDrawBits.
  - IA : chaque adversaire vise un point de la trajectoire ideale, avec
    sa voie propre, derape dans les virages serres, evite les obstacles,
    utilise ses objets et suit un elastique selon l'ecart avec le joueur.
  - Demonstration : l'ordinateur pilote aussi le kart du joueur ; sans
    fin, de circuit en circuit (menu Partie, touche D, /DEMO).
  - Son : un flux de MDM.DLL (MDMSTREAM), fabrique a 11 025 Hz : moteur,
    crissement du derapage, musique a deux voix (un air par ambiance,
    plus rapide au dernier tour) et bruitages composes ici (MakeSounds).
  - Manette : GAMEPAD.DLL si elle est presente (menu Manette), avec les
    vibrations.

  Parametres : /SEED:n /NOSOUND /DEMO /VITE:n /CIRCUIT:n /NOINI /TEST
  (essais sur COM1, derniere ligne "LORENZOK /TEST : n essais, n OK,
  0 ECHEC"). Options, records et coupes gagnees dans LORENZOK.INI.

  Sous Linux (essais) : fpc -Mtp -O2 -oLORK LORENZOK.PAS, puis
  LORK TEST (memes essais), LORK IMAGE n fichier.ppm (une image du
  circuit n), LORK CARTE n fichier.ppm (plan du circuit n).
}

Program LORENZOK;

{$R-,S-,I-}

Const
  { ---- le monde ---- }
  MapN = 256;                                { carte : 256 x 256 cases }
  TexC = 4;                                  { texels par case }
  QU = 256;                                  { unites par texel }
  MaxSeg = 640;                              { points de la ligne centrale }
  MaxK = 8;                                  { karts }
  NLaps = 5;
  NTr = 16;                                  { circuits }
  NAr = 4;                                   { arenes }
  NPil = 8;
  MaxEnt = 64;                               { objets en mouvement }
  MaxObj = 160;                              { blocs, pieces, decors, obstacles }
  { ---- cases de la carte ---- }
  M_ROAD = 0; M_ROAD2 = 1; M_EDGE = 2; M_EDGE2 = 3; M_OFF = 4; M_OFF2 = 5; M_DEEP = 6; M_WALL = 7;
  M_BOOST = 8; M_JUMP = 9; M_START = 10; M_MUD = 11; M_ICE = 12; M_SHORE = 13; M_FAR = 14; M_LINE = 15;
  NTile = 16;
  { genres de bords et de hors-piste }
  OF_GRASS = 0; OF_SAND = 1; OF_SNOW = 2; OF_DIRT = 3; OF_DEEP = 4;
  ED_CURB = 0; ED_WALL = 1;
  { ambiances (comme Lorenzo) }
  TH_SUN = 0; TH_STORM = 1; TH_SEWER = 2; TH_SEA = 3; TH_CASTLE = 4; TH_NIGHT = 5; TH_DUSK = 6;
  TH_SNOW = 7; TH_AUTUMN = 8; TH_CAVE = 9;
  NTheme = 10;
  { ---- entrees (bits) ---- }
  IB_ACC = 1; IB_BRAKE = 2; IB_L = 4; IB_R = 8; IB_HOP = 16; IB_ITEM = 32;
  { ---- objets ---- }
  IT_NONE = 0; IT_OIL = 1; IT_NUT = 2; IT_WRENCH = 3; IT_BOLT = 4; IT_PUMP = 5; IT_SPRING = 6;
  IT_STAR = 7; IT_ZAP = 8; IT_RAT = 9; IT_COINS = 10;
  NItem = 11;
  { objets en mouvement }
  EK_NONE = 0; EK_NUT = 1; EK_WRENCH = 2; EK_BOLT = 3; EK_OIL = 4; EK_COINFX = 5; EK_PUFF = 6;
  EK_SPARK = 7; EK_BOOM = 8; EK_POP = 9;
  { objets fixes }
  OB_NONE = 0; OB_BOX = 1; OB_COIN = 2; OB_PIPE = 3; OB_MOLE = 4; OB_TREE = 5; OB_BUSH = 6; OB_OILP = 7;
  OB_ROCK = 8; OB_SNOWM = 9; OB_TORCH = 10; OB_CRYST = 11; OB_PALM = 12; OB_LAMP = 13; OB_SIGN = 14;
  OB_PUMPST = 15;
  { etats des karts }
  KS_RUN = 0; KS_SPIN = 1; KS_FALL = 2; KS_LIFT = 3; KS_DONE = 4; KS_OUT = 5;
  { modes de jeu }
  GM_GP = 0; GM_TT = 1; GM_VS = 2; GM_BATTLE = 3; GM_DEMO = 4;
  { etats de la course }
  RS_COUNT = 0; RS_RUN = 1; RS_END = 2;
  { bruitages }
  SND_BOX = 0; SND_ROUL = 1; SND_GOT = 2; SND_THROW = 3; SND_HIT = 4; SND_BOOST = 5; SND_COIN = 6;
  SND_HOP = 7; SND_LAND = 8; SND_MINI = 9; SND_BEEP = 10; SND_GO = 11; SND_LAP = 12; SND_FINAL = 13;
  SND_FINISH = 14; SND_ZAP = 15; SND_FALL = 16; SND_BIRD = 17; SND_WALL = 18; SND_BUMP = 19; SND_POP = 20;
  SND_WIN = 21; SND_LOSE = 22; SND_OIL = 23; SND_STAR = 24; SND_SPRING = 25; SND_RAT = 26; SND_MENU = 27;
  SND_OK = 28; SND_STALL = 29;
  NSnd = 30;
  { vibrations }
  RB_HIT = 1; RB_WALL = 2; RB_BOOST = 3; RB_FALL = 4; RB_BUMP = 5; RB_WIN = 6;
  { points du Grand Prix }
  GpPts : Array[0..7] Of LongInt = (9, 6, 3, 1, 0, 0, 0, 0);

Type
  TKart = Record
    X, Y, Z, VZ, A, MA, V, St, T, Pil, Ai : LongInt;       { position (1/256 texel), angle, vitesse }
    Item, Roul, RoulT, Coins, Boost, Star, Small, Ghost, SpinA, Hop, Drift, DriftT, DriftD : LongInt;
    Seg, LastSeg, Prog, Lap, Place, Fin, FinT, LapT0, BestLap, Lost, Wrong, Air, Bubbles : LongInt;
    Inp, PrevInp, Lane, LaneT, AiItemT, StuckT, Squish, Invul, MiniT, HitT, Steer, Stall, Surf : LongInt;
    SafeX, SafeY, ICnt, FirstAcc, Skill, AiF, AiRev, Look, Charge, Land : LongInt;
  End;
  TEnt = Record
    K, X, Y, Z, VX, VY, VZ, Own, T, Tgt, Seg, N : LongInt;
  End;
  TObj = Record
    K, X, Y, T, A, B : LongInt;
  End;
  { etat d'une course (rien que des entiers : le fantome et les essais
    le rejouent tel quel) }
  TRace = Record
    Mode, Trk, CC, St, T, Seed, NK, Me, FinN, Laps, Lead, Frame : LongInt;
    ZapT, LastLapSnd, Winner, Out, Steps, EndT, Flash, FinalLap, BoxN : LongInt;
  End;

Var
  R : TRace;
  K : Array[0..MaxK] Of TKart;          { MaxK : le fantome du contre-la-montre }
  En : Array[0..MaxEnt - 1] Of TEnt;
  Ob : Array[0..MaxObj - 1] Of TObj;
  NOb : LongInt;
  { carte }
  Map : Array[0..MapN * MapN - 1] Of Byte;
  Dist : Array[0..MapN * MapN - 1] Of Byte;     { distance a la ligne centrale (texels) }
  NearS : Array[0..MapN * MapN - 1] Of Word;    { point le plus proche }
  { ligne centrale (texels x 256), direction, trajectoire ideale }
  NSeg : LongInt;
  SX, SY, SA, SLine, SCurv, SVrec : Array[0..MaxSeg - 1] Of LongInt;
  TrW, TrTheme, TrOff, TrEdge, TrIce, TrLen, TrErr, IsArena : LongInt;
  StartX, StartY, StartA : Array[0..MaxK - 1] Of LongInt;
  SimMode : LongInt;                     { 1 : sans affichage ni son }
  PilSel, CCSel, CupSel, TrkSel, ArSel, GpRace, GpTries : LongInt;
  GpTot : Array[0..NPil - 1] Of LongInt;
  Order : Array[0..MaxK - 1] Of LongInt; { karts tries par place }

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

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function Sgn(A : LongInt) : LongInt;
Begin
  If A > 0 Then Sgn := 1 Else If A < 0 Then Sgn := -1 Else Sgn := 0;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function AbsI(A : LongInt) : LongInt;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

{ hasard de la course (graine fixe : le fantome et les essais rejouent
  exactement la meme course) }
Function GRnd(N : LongInt) : LongInt;
Begin
  R.Seed := (R.Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then GRnd := 0 Else GRnd := (R.Seed Shr 8) Mod N;
End;

{ sinus et cosinus d'un angle 0..1023 (x 4096) }
Var
  SinT : Array[0..1023] Of LongInt;

Procedure InitTrig;
Var I : LongInt;
Begin
  For I := 0 To 1023 Do SinT[I] := Round(Sin(I * Pi / 512.0) * 4096.0);
End;

Function SinA(A : LongInt) : LongInt;
Begin
  SinA := SinT[A And 1023];
End;

Function CosA(A : LongInt) : LongInt;
Begin
  CosA := SinT[(A + 256) And 1023];
End;

{ ecart d'angle ramene a -512..511 }
Function ADiff(A, B : LongInt) : LongInt;
Begin
  A := (A - B) And 1023;
  If A >= 512 Then A := A - 1024;
  ADiff := A;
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

{ angle (0..1023) du vecteur (DX, DY) ; y vers le bas, angle 0 = vers
  le haut de la carte (y decroissant), 256 = vers la droite (table des
  arcs tangents : calcul en entiers, le meme partout) }
Var
  AtanT : Array[0..256] Of LongInt;

Procedure InitAtan;
Var I : LongInt;
Begin
  For I := 0 To 256 Do AtanT[I] := Round(ArcTan(I / 256.0) * 512.0 / Pi);
End;

Function Atan2I(DX, DY : LongInt) : LongInt;
Var AX, AY, B : LongInt;
Begin
  AX := AbsI(DX); AY := AbsI(DY);
  If (AX = 0) And (AY = 0) Then
  Begin
    Atan2I := 0;
    Exit;
  End;
  While (AX > 4000000) Or (AY > 4000000) Do
  Begin
    AX := AX Div 2; AY := AY Div 2;
  End;
  If AX <= AY Then B := AtanT[AX * 256 Div AY] Else B := 256 - AtanT[AY * 256 Div AX];
  If DX >= 0 Then
  Begin
    If DY <= 0 Then Atan2I := B And 1023 Else Atan2I := 512 - B;
  End
  Else
  Begin
    If DY > 0 Then Atan2I := 512 + B Else Atan2I := (1024 - B) And 1023;
  End;
End;

{ ==================================================================== }
{ Pilotes, objets, circuits et arenes                                   }
{ ==================================================================== }

Const
  { pilotes : nom, vitesse de pointe (1/256 texel par pas), acceleration
    (sur 1024), poids, maniabilite (angle par pas), adherence }
  PilName : Array[0..NPil - 1] Of String[12] = ('Lorenzo', 'Grand Ca'#139'man', 'Taupiot', 'Cistude', 'Crocodile',
    'Rat', 'M'#130'cano', 'Cumulo');
  PilVmax : Array[0..NPil - 1] Of LongInt = (800, 842, 770, 786, 834, 764, 822, 780);
  PilAcc : Array[0..NPil - 1] Of LongInt = (20, 14, 26, 21, 15, 27, 17, 22);
  PilWt : Array[0..NPil - 1] Of LongInt = (5, 8, 2, 4, 7, 1, 6, 3);
  PilHand : Array[0..NPil - 1] Of LongInt = (12, 10, 13, 15, 10, 14, 11, 13);
  PilGrip : Array[0..NPil - 1] Of LongInt = (100, 90, 104, 110, 94, 100, 96, 116);
  { couleurs du kart (lettres de la palette de Lorenzo) : caisse, ombre, siege }
  PilBody : String[8] = 'oBYnuvri';
  PilShade : String[8] = 'OKdNUVRI';
  PilSeat : String[8] = 'cddYqpmQ';
  PilWho : Array[0..NPil - 1] Of String[40] = ('le plombier, '#130'quilibr'#130, 'lourd et rapide',
    'l'#130'ger et vif', 'tr'#138's maniable', 'lourd, bonne pointe', 'tr'#138's l'#130'ger, d'#130'marre vite',
    'automate, bonne pointe', 'l'#130'ger, tr'#138's adh'#130'rent');
  { cylindrees : vitesse en % }
  CCName : Array[0..2] Of String[6] = ('50 cc', '100 cc', '150 cc');
  CCPct : Array[0..2] Of LongInt = (78, 89, 100);
  ItName : Array[0..NItem - 1] Of String[20] = ('', 'Flaque de cambouis', #144'crou', 'Cl'#130' '#133' molette',
    'Boulon br'#150'lant', 'Pompe turbo', 'Ressort', #144'toile', #144'clair de Cumulo', 'Rat voleur', 'Pi'#138'ces');
  { tirage des objets selon la place : 1er ; 2e-3e ; 4e-6e ; 7e-8e ; bataille }
  ItW : Array[0..49] Of LongInt = (
    30, 25, 5, 0, 5, 10, 0, 0, 5, 20,
    15, 20, 20, 0, 15, 10, 3, 0, 7, 10,
    8, 12, 25, 3, 22, 8, 8, 3, 8, 3,
    2, 5, 22, 8, 25, 5, 15, 10, 6, 2,
    20, 26, 20, 0, 10, 10, 8, 0, 6, 0);
  CupName : Array[0..3] Of String[24] = ('Coupe du Robinet', 'Coupe de la Vanne', 'Coupe du Tuyau',
    'Coupe de la Grande Pompe');
  { circuits : nom, ambiance, hors-piste, bord, glace, largeur (texels) }
  TrkName : Array[0..NTr - 1] Of String[30] = ('Prairie du Robinet I', #144'gouts de la Ville',
    'Plage des Cistudes I', 'Ch'#131'teau du Ca'#139'man I', 'Bois d''Automne', 'Lac gel'#130' des Taupiots I',
    'Prairie du Robinet II', 'Route de l''Orage', 'Grotte aux Cristaux', 'Plage des Cistudes II',
    'Marais au Cr'#130'puscule', 'Ch'#131'teau du Ca'#139'man II', 'Nuit '#130'toil'#130'e',
    'Lac gel'#130' des Taupiots II', 'Usine du M'#130'cano', 'Pont de la Grande Pompe');
  TrkTheme : Array[0..NTr - 1] Of LongInt = (TH_SUN, TH_SEWER, TH_SEA, TH_CASTLE, TH_AUTUMN, TH_SNOW, TH_SUN,
    TH_STORM, TH_CAVE, TH_SEA, TH_DUSK, TH_CASTLE, TH_NIGHT, TH_SNOW, TH_SEWER, TH_NIGHT);
  TrkOff : Array[0..NTr - 1] Of LongInt = (OF_GRASS, OF_DEEP, OF_SAND, OF_DEEP, OF_DIRT, OF_SNOW, OF_GRASS,
    OF_GRASS, OF_DIRT, OF_SAND, OF_DEEP, OF_DEEP, OF_GRASS, OF_SNOW, OF_DIRT, OF_DEEP);
  TrkEdge : Array[0..NTr - 1] Of LongInt = (ED_CURB, ED_CURB, ED_CURB, ED_WALL, ED_CURB, ED_CURB, ED_CURB,
    ED_CURB, ED_WALL, ED_CURB, ED_CURB, ED_WALL, ED_CURB, ED_CURB, ED_WALL, ED_CURB);
  TrkIce : Array[0..NTr - 1] Of LongInt = (0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0);
  TrkW : Array[0..NTr - 1] Of LongInt = (56, 52, 56, 48, 56, 56, 56, 56, 52, 56, 52, 48, 56, 56, 48, 44);
  { ligne centrale : points de controle (cases de 4 texels), en boucle ;
    le depart est au premier point, vers le deuxieme }
  TrkPts : Array[0..NTr - 1] Of String[200] = (
    '40,200 40,140 44,80 70,44 120,40 150,62 156,100 178,126 208,124 226,108 236,150 226,200 190,222 120,226 64,222',
    '60,210 40,170 40,110 60,80 100,80 110,110 100,150 120,170 160,160 170,120 150,90 150,50 190,36 220,60 220,140 ' +
    '210,200 170,224 110,226',
    '50,190 50,110 80,60 140,46 200,60 220,110 196,150 150,140 120,160 140,200 200,210 160,236 90,232',
    '40,210 40,140 70,140 70,60 40,60 40,30 140,30 140,90 110,90 110,130 170,130 170,40 220,40 220,220 140,220 ' +
    '140,180 90,180 90,214',
    '50,200 40,140 60,90 40,50 90,30 120,60 100,100 140,120 170,80 160,40 210,40 230,90 210,130 230,180 200,220 ' +
    '130,200 90,230',
    '40,180 40,80 90,40 170,40 220,80 220,180 170,220 140,180 110,160 80,200',
    '40,200 40,60 80,30 120,60 128,120 150,150 190,130 190,70 228,50 232,150 210,210 150,228 90,224',
    '40,220 30,150 50,100 30,50 80,30 110,70 140,30 190,30 220,60 190,100 220,140 230,200 180,230 130,200 90,236',
    '40,200 40,120 80,100 80,50 140,36 160,80 130,120 170,150 210,120 200,60 230,40 232,200 180,232 120,200 80,232',
    '40,140 60,70 120,40 180,50 220,90 200,140 230,190 190,230 130,210 100,170 70,210 40,200',
    '40,210 50,150 30,100 60,50 110,60 130,110 110,150 150,170 180,130 160,80 190,40 230,70 220,130 236,190 ' +
    '200,230 130,236 80,230',
    '40,220 40,40 120,40 120,100 80,100 80,140 160,140 160,40 220,40 220,100 190,100 190,140 220,140 220,220 ' +
    '160,220 160,190 100,190 100,220',
    '50,210 40,150 70,110 40,70 70,30 130,40 120,90 150,120 200,90 180,40 230,50 236,120 200,150 230,200 190,232 ' +
    '130,214 90,236',
    '40,200 40,60 80,30 130,60 120,110 160,130 200,100 190,40 230,40 236,160 200,220 140,200 100,232',
    '40,220 40,40 100,40 100,120 140,120 140,40 220,40 220,100 180,100 180,160 220,160 220,220 150,220 150,180 ' +
    '100,180 100,220',
    '40,210 30,130 60,60 120,30 190,40 230,90 200,130 140,110 100,140 130,180 200,170 230,210 170,236 100,236');
  { elements le long du circuit (p : % du tour, o : decalage lateral -9..9) :
    B p blocs a surprise ; C p o n pieces ; T p o turbo ; J p n tremplin
    suivi d'un trou de n points (8 texels) ; P p o tuyau ; W p o taupiot ;
    M p o boue ; O p o flaque d'huile ; I p n glace sur n % }
  TrkFeat : Array[0..NTr - 1] Of String[160] = (
    'B 12 B 45 B 78 C 20 0 5 C 55 4 4 T 33 -5 T 88 5 P 62 -4 P 66 4 C 92 -3 3',
    'B 10 B 40 B 70 W 25 0 W 55 0 M 32 3 M 62 -4 T 48 0 C 15 -5 4 C 80 5 4 J 86 7',
    'B 15 B 50 B 80 C 25 0 6 T 40 0 J 20 8 C 70 -5 4 O 30 4 P 90 0',
    'B 8 B 35 B 60 B 85 W 20 0 W 48 3 W 72 -3 T 55 0 C 40 0 4 J 66 7',
    'B 12 B 42 B 74 M 25 0 M 58 3 C 30 -4 5 T 66 0 P 50 -5 P 52 5 J 84 0 C 88 0 3',
    'B 15 B 45 B 75 C 20 0 5 C 60 3 5 T 35 0 W 52 0 P 82 -4 P 86 4',
    'B 10 B 38 B 64 B 88 O 22 3 O 50 -3 C 30 0 6 T 76 0 P 44 -4 P 47 4 P 70 0',
    'B 14 B 44 B 76 M 30 0 M 34 5 W 60 0 T 50 -4 J 41 7 C 20 0 4',
    'B 10 B 40 B 70 C 25 0 5 T 55 0 W 33 0 W 80 0 J 64 7',
    'B 12 B 46 B 80 J 23 8 C 55 0 5 T 70 4 O 30 -3 P 62 0',
    'B 12 B 40 B 72 C 20 3 5 M 30 0 T 60 0 J 89 8 W 50 0',
    'B 8 B 30 B 55 B 80 W 15 0 W 40 0 W 65 0 W 90 0 T 48 0 J 73 7 C 25 0 4',
    'B 12 B 44 B 76 C 22 0 5 T 34 0 T 66 0 P 50 0 O 85 3 C 92 0 3',
    'B 10 B 40 B 70 T 25 0 C 50 0 6 W 60 0 J 81 8 P 30 -4 I 10 6',
    'B 8 B 33 B 58 B 83 W 20 0 W 45 0 W 70 0 M 25 3 O 50 -3 T 62 0 C 90 0 4',
    'B 10 B 35 B 60 B 85 T 20 0 T 45 0 T 70 0 C 50 0 6 C 75 -4 4');
  ArName : Array[0..NAr - 1] Of String[24] = ('Ar'#138'ne de la Prairie', 'Ar'#138'ne du Ch'#131'teau',
    'Ar'#138'ne des '#144'gouts', 'Ar'#138'ne de Glace');
  ArTheme : Array[0..NAr - 1] Of LongInt = (TH_SUN, TH_CASTLE, TH_SEWER, TH_SNOW);
  { arenes : 24 x 24 lettres de 8 x 8 cases ; # mur, . sol, ~ trou (eau,
    lave), ? bloc a surprise, = turbo, o tuyau, m boue, 1..4 departs }
  ArMap : Array[0..95] Of String[24] = (
    '########################', '#1.........??.........2#', '#......................#',
    '#..##..............##..#', '#..##......oo......##..#', '#..........oo..........#',
    '#......................#', '#?....####....####....?#', '#?....#..........#....?#',
    '#.....#....==....#.....#', '#..........==..........#', '#.o.......#..#.......o.#',
    '#.o.......#..#.......o.#', '#..........==..........#', '#.....#....==....#.....#',
    '#?....#..........#....?#', '#?....####....####....?#', '#......................#',
    '#..........oo..........#', '#..##......oo......##..#', '#..##..............##..#',
    '#......................#', '#3.........??.........4#', '########################',
    '########################', '#1....~~~~....~~~~....2#', '#.....~~~~....~~~~.....#',
    '#......................#', '#..##......??......##..#', '#..##..............##..#',
    '#~~......######......~~#', '#~~......#....#......~~#', '#....?...#.==.#...?....#',
    '#........#....#........#', '#..##....##..##....##..#', '#..##..............##..#',
    '#..##..............##..#', '#..##....##..##....##..#', '#........#....#........#',
    '#....?...#.==.#...?....#', '#~~......#....#......~~#', '#~~......######......~~#',
    '#..##..............##..#', '#..##......??......##..#', '#......................#',
    '#.....~~~~....~~~~.....#', '#3....~~~~....~~~~....4#', '########################',
    '########################', '#1.........~~.........2#', '#..........~~..........#',
    '#...?......~~......?...#', '#..........~~..........#', '#..........~~..........#',
    '#....o.................#', '#.................o....#', '#..........~~..........#',
    '#...m......~~......m...#', '#..........~~..........#', '#~~~~~..~~~~~~~~..~~~~~#',
    '#~~~~~..~~~~~~~~..~~~~~#', '#..........~~..........#', '#...m......~~......m...#',
    '#..........~~..........#', '#....o.................#', '#.................o....#',
    '#..........~~..........#', '#..........~~..........#', '#...?......~~......?...#',
    '#..........~~..........#', '#3.........~~.........4#', '########################',
    '########################', '#1....................2#', '#.......o......o.......#',
    '#...?..............?...#', '#......................#', '#..o.....mm..mm.....o..#',
    '#........mm..mm........#', '#......................#', '#.....o....??....o.....#',
    '#......................#', '#...mm....====....mm...#', '#...mm............mm...#',
    '#...mm............mm...#', '#...mm....====....mm...#', '#......................#',
    '#.....o....??....o.....#', '#......................#', '#........mm..mm........#',
    '#..o.....mm..mm.....o..#', '#......................#', '#...?..............?...#',
    '#.......o......o.......#', '#3....................4#', '########################');

{ ==================================================================== }
{ Construction d'un circuit ou d'une arene                              }
{ ==================================================================== }

Var
  TkS : String;
  TkP : LongInt;

{ nombre suivant de la chaine TkS (a partir de TkP) }
Function TokNum : LongInt;
Var V, Neg : LongInt;
Begin
  While (TkP <= Length(TkS)) And Not (TkS[TkP] In ['0'..'9', '-']) Do Inc(TkP);
  Neg := 0; V := 0;
  If (TkP <= Length(TkS)) And (TkS[TkP] = '-') Then
  Begin
    Neg := 1;
    Inc(TkP);
  End;
  While (TkP <= Length(TkS)) And (TkS[TkP] In ['0'..'9']) Do
  Begin
    V := V * 10 + Ord(TkS[TkP]) - 48;
    Inc(TkP);
  End;
  If Neg <> 0 Then V := -V;
  TokNum := V;
End;

{ lettre suivante de la chaine TkS (element du circuit), #0 a la fin }
Function TokChr : Char;
Begin
  While (TkP <= Length(TkS)) And Not (TkS[TkP] In ['A'..'Z']) Do Inc(TkP);
  If TkP > Length(TkS) Then TokChr := #0
  Else
  Begin
    TokChr := TkS[TkP];
    Inc(TkP);
  End;
End;

{ petit hasard fixe (motifs, decors) }
Function Hash(X, Y, S : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := (X * 7385609) Xor (Y * 1934966) Xor (S * 8349279);
  H := (H Xor (H Shr 13)) * 12741;
  H := H Xor (H Shr 11);
  Hash := (H Shr 4) And $FFFF;
End;

Function MapAt(TX, TY : LongInt) : LongInt;
Begin
  If (TX < 0) Or (TY < 0) Or (TX >= MapN) Or (TY >= MapN) Then MapAt := M_FAR
  Else MapAt := Map[TY * MapN + TX];
End;

{ case sous un point (1/256 texel) }
Function TileXY(X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (Y < 0) Then TileXY := M_FAR
  Else TileXY := MapAt(X Div (TexC * QU), Y Div (TexC * QU));
End;

Function NewObj(Kd, X, Y : LongInt) : LongInt;
Begin
  NewObj := -1;
  If NOb >= MaxObj Then Exit;
  Ob[NOb].K := Kd; Ob[NOb].X := X; Ob[NOb].Y := Y; Ob[NOb].T := 0; Ob[NOb].A := 0; Ob[NOb].B := 0;
  NewObj := NOb;
  Inc(NOb);
End;

{ point de la ligne centrale I decale de Off texels vers la droite }
Procedure SegPt(I, Off : LongInt; Var X, Y : LongInt);
Var A : LongInt;
Begin
  I := ((I Mod NSeg) + NSeg) Mod NSeg;
  A := SA[I];
  X := SX[I] + CosA(A) * Off Div 16;
  Y := SY[I] + SinA(A) * Off Div 16;
End;

{ ligne centrale : spline de Catmull-Rom par les points de controle, puis
  points tous les 8 texels }
Procedure BuildCenter(T : LongInt);
Const Dn = 16;
Var
  PX, PY : Array[0..39] Of Double;
  DX, DY, DL : Array[0..639] Of Double;
  N, I, J, M, Q : LongInt;
  Tt, T2, T3, X, Y, L, Want, F : Double;
  P0, P1, P2, P3 : LongInt;
Begin
  TkS := TrkPts[T]; TkP := 1; N := 0;
  While (TkP <= Length(TkS)) And (N < 40) Do
  Begin
    PX[N] := TokNum * TexC; PY[N] := TokNum * TexC;
    Inc(N);
  End;
  If N < 3 Then
  Begin
    TrErr := 1;
    Exit;
  End;
  M := 0;
  For I := 0 To N - 1 Do
  Begin
    P0 := (I + N - 1) Mod N; P1 := I; P2 := (I + 1) Mod N; P3 := (I + 2) Mod N;
    For J := 0 To Dn - 1 Do
      If M < 640 Then
      Begin
        Tt := J / Dn; T2 := Tt * Tt; T3 := T2 * Tt;
        DX[M] := 0.5 * (2 * PX[P1] + (PX[P2] - PX[P0]) * Tt + (2 * PX[P0] - 5 * PX[P1] + 4 * PX[P2] - PX[P3]) * T2 +
                 (3 * PX[P1] - PX[P0] - 3 * PX[P2] + PX[P3]) * T3);
        DY[M] := 0.5 * (2 * PY[P1] + (PY[P2] - PY[P0]) * Tt + (2 * PY[P0] - 5 * PY[P1] + 4 * PY[P2] - PY[P3]) * T2 +
                 (3 * PY[P1] - PY[P0] - 3 * PY[P2] + PY[P3]) * T3);
        Inc(M);
      End;
  End;
  { longueurs cumulees }
  DL[0] := 0; L := 0;
  For I := 1 To M Do
  Begin
    X := DX[I Mod M] - DX[I - 1]; Y := DY[I Mod M] - DY[I - 1];
    If I < M Then DL[I] := DL[I - 1] + Sqrt(X * X + Y * Y)
    Else L := DL[I - 1] + Sqrt(X * X + Y * Y);
  End;
  NSeg := Round(L / 8.0);
  If NSeg > MaxSeg Then NSeg := MaxSeg;
  If NSeg < 40 Then
  Begin
    TrErr := 2;
    Exit;
  End;
  TrLen := Round(L);
  Q := 0;
  For I := 0 To NSeg - 1 Do
  Begin
    Want := I * L / NSeg;
    While (Q < M - 1) And (DL[Q + 1] <= Want) Do Inc(Q);
    If Q < M - 1 Then
    Begin
      F := (Want - DL[Q]) / (DL[Q + 1] - DL[Q] + 0.0001);
      X := DX[Q] + (DX[Q + 1] - DX[Q]) * F; Y := DY[Q] + (DY[Q + 1] - DY[Q]) * F;
    End
    Else
    Begin
      F := (Want - DL[Q]) / (L - DL[Q] + 0.0001);
      X := DX[Q] + (DX[0] - DX[Q]) * F; Y := DY[Q] + (DY[0] - DY[Q]) * F;
    End;
    SX[I] := Round(X * QU); SY[I] := Round(Y * QU);
  End;
  For I := 0 To NSeg - 1 Do
    SA[I] := Atan2I(SX[(I + 1) Mod NSeg] - SX[(I + NSeg - 1) Mod NSeg], SY[(I + 1) Mod NSeg] - SY[(I + NSeg - 1) Mod NSeg]);
  { courbure (angle sur 64 texels), trajectoire ideale (corde des virages),
    vitesse conseillee }
  For I := 0 To NSeg - 1 Do SCurv[I] := ADiff(SA[(I + 4) Mod NSeg], SA[(I + NSeg - 4) Mod NSeg]);
  For I := 0 To NSeg - 1 Do
  Begin
    Q := 0;
    For J := -4 To 10 Do Q := Q + SCurv[(I + J + NSeg) Mod NSeg];
    Q := Q * 3 Div 16;
    SLine[I] := Clamp(Q, -(TrW Div 2 - 12), TrW Div 2 - 12);
    Q := 0;
    For J := 0 To 8 Do Q := MaxI(Q, AbsI(SCurv[(I + J) Mod NSeg]));
    If Q < 8 Then SVrec[I] := 4000 Else SVrec[I] := 64 * 16 * 256 Div Q;
  End;
End;

{ trace : distance de chaque case a la ligne centrale (segments) }
Procedure RasterCenter;
Var I, J, TX, TY, X0, Y0, X1, Y1, BX, BY, Rr, CX, CY, D, Px, Py, L2, Tq, Ex, Ey, A0 : LongInt;
Begin
  FillChar(Dist, SizeOf(Dist), 255);
  FillChar(NearS, SizeOf(NearS), 0);
  Rr := (TrW Div 2 + 48) Div TexC + 2;
  For I := 0 To NSeg - 1 Do
  Begin
    { segment en 1/16 texel }
    X0 := SX[I] Div 16; Y0 := SY[I] Div 16;
    J := (I + 1) Mod NSeg;
    X1 := SX[J] Div 16; Y1 := SY[J] Div 16;
    Ex := X1 - X0; Ey := Y1 - Y0;
    L2 := Ex * Ex + Ey * Ey;
    If L2 = 0 Then L2 := 1;
    BX := SX[I] Div (QU * TexC); BY := SY[I] Div (QU * TexC);
    For TY := BY - Rr To BY + Rr Do
      If (TY >= 0) And (TY < MapN) Then
        For TX := BX - Rr To BX + Rr Do
          If (TX >= 0) And (TX < MapN) Then
          Begin
            CX := (TX * TexC + TexC Div 2) * 16; CY := (TY * TexC + TexC Div 2) * 16;
            Px := CX - X0; Py := CY - Y0;
            Tq := (Px * Ex + Py * Ey) Div (L2 Div 256 + 1);
            Tq := Clamp(Tq, 0, 256);
            Px := Px - Ex * Tq Div 256; Py := Py - Ey * Tq Div 256;
            D := ISqrt(Px * Px + Py * Py) Div 16;
            If D > 254 Then D := 254;
            A0 := TY * MapN + TX;
            If D < Dist[A0] Then
            Begin
              Dist[A0] := D;
              If Tq >= 128 Then NearS[A0] := J Else NearS[A0] := I;
            End;
          End;
  End;
End;

{ ecart en points (I - J ramene a -NSeg/2..NSeg/2) }
Function SegDiff(I, J : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := I - J;
  While D > NSeg Div 2 Do D := D - NSeg;
  While D < -(NSeg Div 2) Do D := D + NSeg;
  SegDiff := D;
End;

Procedure ClassifyTiles;
Var A0, D, Wh, T, TX, TY : LongInt;
Begin
  Wh := TrW Div 2;
  For TY := 0 To MapN - 1 Do
    For TX := 0 To MapN - 1 Do
    Begin
      A0 := TY * MapN + TX;
      D := Dist[A0];
      If D < Wh Then
      Begin
        If TrIce <> 0 Then T := M_ICE Else If (Hash(TX, TY, 5) And 7) = 0 Then T := M_ROAD2 Else T := M_ROAD;
      End
      Else If (D < Wh + 6) Or ((TrEdge = ED_WALL) And (D < Wh + 9)) Then
      Begin
        If TrEdge = ED_WALL Then T := M_WALL
        Else If ((NearS[A0] Div 2) And 1) = 0 Then T := M_EDGE Else T := M_EDGE2;
      End
      Else If TrEdge = ED_WALL Then
      Begin
        If TrOff = OF_DEEP Then T := M_DEEP Else T := M_FAR;
      End
      Else
        Case TrOff Of
          OF_DEEP : T := M_DEEP;
          OF_SAND : If D < Wh + 34 Then T := M_SHORE Else T := M_DEEP;
        Else
          If D >= 254 Then T := M_FAR
          Else If (Hash(TX, TY, 9) And 15) = 0 Then T := M_OFF2
          Else T := M_OFF;
        End;
      Map[A0] := T;
    End;
  { ligne de depart (damier) }
  For A0 := 0 To MapN * MapN - 1 Do
    If (Dist[A0] < Wh) And ((NearS[A0] = 0) Or (NearS[A0] = 1)) Then Map[A0] := M_START;
End;

{ cases de la route autour d'un point (rayon Rd texels) -> T }
Procedure PaintDisc(X, Y, Rd, T : LongInt);
Var TX, TY, BX, BY, Rt, A0, Dx, Dy : LongInt;
Begin
  BX := X Div (QU * TexC); BY := Y Div (QU * TexC); Rt := Rd Div TexC + 1;
  For TY := BY - Rt To BY + Rt Do
    For TX := BX - Rt To BX + Rt Do
      If (TX >= 0) And (TY >= 0) And (TX < MapN) And (TY < MapN) Then
      Begin
        A0 := TY * MapN + TX;
        Dx := (TX * TexC + 2) - X Div QU; Dy := (TY * TexC + 2) - Y Div QU;
        If (Dx * Dx + Dy * Dy <= Rd * Rd) And (Map[A0] In [M_ROAD, M_ROAD2, M_ICE]) Then Map[A0] := T;
      End;
End;

{ cases de la route (et du bord si Edge) dont le point est dans I0..I1 }
Procedure PaintRange(I0, I1, T : LongInt; Edge : Boolean);
Var A0, Wh, N, D : LongInt;
Begin
  Wh := TrW Div 2;
  If Edge Then Wh := Wh + 9;
  N := SegDiff(I1, I0);
  For A0 := 0 To MapN * MapN - 1 Do
    If Dist[A0] < Wh Then
    Begin
      D := SegDiff(NearS[A0], I0);
      If (D >= 0) And (D <= N) Then Map[A0] := T;
    End;
End;

Procedure Features;
Var C : Char; P, O, N, I, J, X, Y, Wh, Sp : LongInt;
Begin
  TkS := TrkFeat[R.Trk]; TkP := 1;
  Wh := TrW Div 2;
  Sp := NSeg Div 100;
  If Sp < 1 Then Sp := 1;
  Repeat
    C := TokChr;
    If C <> #0 Then
    Begin
      P := TokNum;
      I := P * NSeg Div 100;
      Case C Of
        'B' :
          For J := 0 To 3 Do
          Begin
            SegPt(I, (J * 2 - 3) * Wh * 2 Div 10, X, Y);
            N := NewObj(OB_BOX, X, Y);
          End;
        'C' :
          Begin
            O := TokNum; N := TokNum;
            For J := 0 To N - 1 Do
            Begin
              SegPt(I + J * Sp, O * Wh Div 10, X, Y);
              P := NewObj(OB_COIN, X, Y);
            End;
          End;
        'T' :
          Begin
            O := TokNum;
            SegPt(I, O * Wh Div 10, X, Y);
            PaintDisc(X, Y, 9, M_BOOST);
          End;
        'J' :
          Begin
            N := TokNum;
            PaintRange(I, I + 1, M_JUMP, False);
            If N > 0 Then PaintRange(I + 3, I + 2 + N, M_DEEP, True);
          End;
        'P' :
          Begin
            O := TokNum;
            SegPt(I, O * Wh Div 10, X, Y);
            N := NewObj(OB_PIPE, X, Y);
          End;
        'W' :
          Begin
            O := TokNum;
            SegPt(I, O * Wh Div 10, X, Y);
            N := NewObj(OB_MOLE, X, Y);
            If N >= 0 Then
            Begin
              Ob[N].A := I; Ob[N].B := O;
            End;
          End;
        'M' :
          Begin
            O := TokNum;
            SegPt(I, O * Wh Div 10, X, Y);
            PaintDisc(X, Y, 15, M_MUD);
          End;
        'O' :
          Begin
            O := TokNum;
            SegPt(I, O * Wh Div 10, X, Y);
            N := NewObj(OB_OILP, X, Y);
          End;
        'I' :
          Begin
            N := TokNum;
            PaintRange(I, I + N * Sp, M_ICE, False);
          End;
      End;
    End;
  Until C = #0;
End;

{ decors au bord du circuit, selon l'ambiance }
Procedure Decor;
Var N, I, Side, D, X, Y, T, Kd, Tries, J, Ok : LongInt;
Begin
  N := 0; Tries := 0;
  While (N < 44) And (Tries < 400) And (NOb < MaxObj - 4) Do
  Begin
    Inc(Tries);
    I := Hash(Tries, R.Trk, 1) Mod NSeg;
    If (Hash(Tries, R.Trk, 2) And 1) = 0 Then Side := 1 Else Side := -1;
    If TrEdge = ED_WALL Then D := TrW Div 2 + 10 + Hash(Tries, R.Trk, 3) Mod 6
    Else D := TrW Div 2 + 14 + Hash(Tries, R.Trk, 3) Mod 30;
    SegPt(I, Side * D, X, Y);
    T := TileXY(X, Y);
    If (T = M_DEEP) Or (T = M_ROAD) Or (T = M_ROAD2) Or (T = M_ICE) Or (T = M_EDGE) Or (T = M_EDGE2) Or
       (T = M_START) Or (T = M_BOOST) Or (T = M_JUMP) Or (T = M_MUD) Then Continue;
    If Dist[(Y Div (QU * TexC)) * MapN + X Div (QU * TexC)] < TrW Div 2 + 6 Then Continue;
    Ok := 1;
    For J := 0 To NOb - 1 Do
      If (AbsI(Ob[J].X - X) < 20 * QU) And (AbsI(Ob[J].Y - Y) < 20 * QU) Then Ok := 0;
    If Ok = 0 Then Continue;
    J := Hash(Tries, R.Trk, 4) Mod 4;
    Case TrTheme Of
      TH_SEA : If J < 2 Then Kd := OB_PALM Else If J = 2 Then Kd := OB_ROCK Else Kd := OB_BUSH;
      TH_SNOW : If J < 2 Then Kd := OB_TREE Else If J = 2 Then Kd := OB_SNOWM Else Kd := OB_ROCK;
      TH_CASTLE : If J < 3 Then Kd := OB_TORCH Else Kd := OB_ROCK;
      TH_CAVE : If J < 3 Then Kd := OB_CRYST Else Kd := OB_ROCK;
      TH_SEWER : If J < 2 Then Kd := OB_LAMP Else Kd := OB_PIPE;
      TH_NIGHT, TH_DUSK : If J < 2 Then Kd := OB_TREE Else If J = 2 Then Kd := OB_LAMP Else Kd := OB_BUSH;
    Else
      If J < 2 Then Kd := OB_TREE Else Kd := OB_BUSH;
    End;
    If (N = 0) And (TrTheme In [TH_SUN, TH_SEA, TH_STORM, TH_AUTUMN, TH_DUSK]) Then Kd := OB_PUMPST;
    J := NewObj(Kd, X, Y);
    Inc(N);
  End;
  { panneau au depart }
  SegPt(2, TrW Div 2 + 10, X, Y);
  If TileXY(X, Y) <> M_DEEP Then J := NewObj(OB_SIGN, X, Y);
End;

{ grille de depart : en quinconce derriere la ligne }
Procedure Grid;
Var I, J, X, Y : LongInt;
Begin
  For I := 0 To MaxK - 1 Do
  Begin
    J := NSeg - 3 - I * 2;
    If (I And 1) = 0 Then SegPt(J, -(TrW Div 5), X, Y) Else SegPt(J, TrW Div 5, X, Y);
    StartX[I] := X; StartY[I] := Y; StartA[I] := SA[(J + NSeg) Mod NSeg];
  End;
End;

Procedure BuildArena(T : LongInt);
Var CX, CY, TX, TY, Ch, Base, X, Y, N, Tf : LongInt; S : String[24];
Begin
  For TY := 0 To MapN * MapN - 1 Do
  Begin
    Map[TY] := M_FAR; Dist[TY] := 255; NearS[TY] := 0;
  End;
  If TrIce <> 0 Then Tf := M_ICE Else Tf := M_ROAD;
  Base := 32;
  NSeg := 1; SX[0] := 512 * QU; SY[0] := 512 * QU; SA[0] := 0;
  For CY := 0 To 23 Do
  Begin
    S := ArMap[T * 24 + CY];
    For CX := 0 To 23 Do
    Begin
      Ch := Ord(S[CX + 1]);
      For TY := 0 To 7 Do
        For TX := 0 To 7 Do
        Begin
          N := (Base + CY * 8 + TY) * MapN + Base + CX * 8 + TX;
          Case Chr(Ch) Of
            '#' : Map[N] := M_WALL;
            '~' : Map[N] := M_DEEP;
            '=' : Map[N] := M_BOOST;
            'm' : Map[N] := M_MUD;
          Else
            If (Hash(CX * 8 + TX, CY * 8 + TY, 7) And 7) = 0 Then Map[N] := M_ROAD2 Else Map[N] := Tf;
          End;
          If Map[N] <> M_WALL Then Dist[N] := 0;
        End;
      X := ((Base + CX * 8 + 4) * TexC) * QU; Y := ((Base + CY * 8 + 4) * TexC) * QU;
      Case Chr(Ch) Of
        '?' : N := NewObj(OB_BOX, X, Y);
        'o' : N := NewObj(OB_PIPE, X, Y);
        '1'..'4' :
          Begin
            N := Ch - Ord('1');
            StartX[N] := X; StartY[N] := Y;
            If CY < 12 Then StartA[N] := 512 Else StartA[N] := 0;
          End;
      End;
    End;
  End;
  For N := 4 To MaxK - 1 Do
  Begin
    StartX[N] := StartX[N - 4]; StartY[N] := StartY[N - 4]; StartA[N] := StartA[N - 4];
  End;
  { decors autour de l'arene : flammes du chateau, lampes, bonshommes de neige }
  For N := 0 To 15 Do
  Begin
    X := (Base * TexC - 16 + (N Mod 4) * (192 * TexC + 32) Div 3) * QU;
    If N < 4 Then Y := (Base * TexC - 16) * QU
    Else If N < 8 Then Y := ((Base + 192) * TexC + 16) * QU
    Else
    Begin
      Y := (Base * TexC + ((N Mod 4) + 1) * 192 * TexC Div 5) * QU;
      If N < 12 Then X := (Base * TexC - 16) * QU Else X := ((Base + 192) * TexC + 16) * QU;
    End;
    Case TrTheme Of
      TH_CASTLE : TX := OB_TORCH;
      TH_SEWER : TX := OB_LAMP;
      TH_SNOW : TX := OB_SNOWM;
    Else
      TX := OB_TREE;
    End;
    CX := NewObj(TX, X, Y);
  End;
End;

{ construit le circuit R.Trk (0..15) ou l'arene R.Trk - 16 }
Procedure BuildTrack;
Begin
  TrErr := 0; NOb := 0; IsArena := 0;
  If R.Trk >= NTr Then
  Begin
    IsArena := 1;
    TrTheme := ArTheme[R.Trk - NTr]; TrOff := OF_DEEP; TrEdge := ED_WALL; TrW := 64;
    TrIce := Ord(TrTheme = TH_SNOW); TrLen := 0;
    BuildArena(R.Trk - NTr);
    Exit;
  End;
  TrTheme := TrkTheme[R.Trk]; TrOff := TrkOff[R.Trk]; TrEdge := TrkEdge[R.Trk]; TrIce := TrkIce[R.Trk];
  TrW := TrkW[R.Trk];
  BuildCenter(R.Trk);
  If TrErr <> 0 Then Exit;
  RasterCenter;
  ClassifyTiles;
  Features;
  Decor;
  Grid;
End;

{ ==================================================================== }
{ Crochets vers le son et la manette                                    }
{ ==================================================================== }

Procedure SndHook(N, Who : LongInt); Forward;
Procedure RumbleHook(N : LongInt); Forward;

{ bruitage N cause par le kart Who (-1 : aucun) : seuls les sons proches
  du joueur s'entendent }
Procedure Snd(N, Who : LongInt);
Begin
  If SimMode = 0 Then SndHook(N, Who);
End;

Procedure Rumble(N, Who : LongInt);
Begin
  If (SimMode = 0) And (Who = R.Me) Then RumbleHook(N);
End;

{ ==================================================================== }
{ Simulation : karts                                                    }
{ ==================================================================== }

Const
  KRad = 5;                                  { rayon d'un kart (texels) }
  Grav = 26;                                 { pesanteur (1/256 texel par pas) }

Var
  GhostTaken : Array[0..MaxObj - 1] Of Byte;  { pieces prises par le fantome }

Function KVmax(I : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := PilVmax[K[I].Pil] * CCPct[R.CC] Div 100 + K[I].Coins * 6;
  If K[I].Ai <> 0 Then V := V * K[I].AiF Div 100;
  If K[I].Small > 0 Then V := V * 72 Div 100;
  KVmax := V;
End;

Procedure NewEnt(Kd, X, Y, VX, VY, Own : LongInt; Var Idx : LongInt);
Var I : LongInt;
Begin
  Idx := -1;
  For I := 0 To MaxEnt - 1 Do
    If En[I].K = EK_NONE Then
    Begin
      FillChar(En[I], SizeOf(TEnt), 0);
      En[I].K := Kd; En[I].X := X; En[I].Y := Y; En[I].VX := VX; En[I].VY := VY; En[I].Own := Own;
      En[I].Tgt := -1;
      Idx := I;
      Exit;
    End;
End;

Procedure Fx(Kd, X, Y, T : LongInt);
Var J : LongInt;
Begin
  If SimMode <> 0 Then Exit;
  NewEnt(Kd, X, Y, 0, 0, -1, J);
  If J >= 0 Then En[J].T := T;
End;

{ kart touche (objet, choc) ; Hard : boulon ou etoile }
Procedure KartHit(I, Lose : LongInt; Hard : Boolean);
Begin
  With K[I] Do
  Begin
    If (St <> KS_RUN) Or (Star > 0) Or (Ghost > 0) Or (Invul > 0) Then Exit;
    If (Z > 4 * QU) And Not Hard Then Exit;
    St := KS_SPIN; T := 42; SpinA := 44; V := V Div 2; Drift := 0; Boost := 0; Charge := 0; HitT := 42;
    If Hard Then T := 60;
    If Coins >= Lose Then Coins := Coins - Lose Else Coins := 0;
    If (R.Mode = GM_BATTLE) And (Bubbles > 0) Then
    Begin
      Dec(Bubbles);
      Fx(EK_POP, X, Y, 16);
      Snd(SND_POP, I);
    End;
  End;
  Fx(EK_COINFX, K[I].X, K[I].Y, 20);
  Snd(SND_HIT, I);
  Rumble(RB_HIT, I);
End;

{ point de remise en piste (circuit : ligne centrale un peu en arriere) }
Function SafeSeg(S : LongInt) : Boolean;
Var J, X, Y, T : LongInt; Ok : Boolean;
Begin
  Ok := True;
  For J := 0 To 12 Do
  Begin
    SegPt(S + J, 0, X, Y);
    T := TileXY(X, Y);
    If (T = M_DEEP) Or ((T = M_JUMP) And (J < 6)) Then Ok := False;
  End;
  SafeSeg := Ok;
End;

Procedure Respawn(I : LongInt);
Var S, N : LongInt;
Begin
  With K[I] Do
  Begin
    If IsArena <> 0 Then
    Begin
      X := SafeX; Y := SafeY;
    End
    Else
    Begin
      { un peu en arriere, et jamais juste avant un trou }
      S := (LastSeg + NSeg - 2) Mod NSeg;
      N := 0;
      While (N < 30) And Not SafeSeg(S) Do
      Begin
        S := (S + NSeg - 2) Mod NSeg;
        Inc(N);
      End;
      SegPt(S, 0, X, Y);
      A := SA[S];
      Prog := Prog + SegDiff(S, LastSeg);
      LastSeg := S;
    End;
    MA := A; V := 0; Z := 24 * QU; VZ := 0; Drift := 0; Boost := 0; Lost := 0;
  End;
End;

Procedure StartFall(I : LongInt);
Begin
  With K[I] Do
  Begin
    St := KS_FALL; T := 30; Drift := 0; Boost := 0; Charge := 0;
    If Coins >= 2 Then Coins := Coins - 2 Else Coins := 0;
  End;
  Snd(SND_FALL, I);
  Rumble(RB_FALL, I);
End;

{ utiliser l'objet tenu }
Procedure UseItem(I : LongInt);
Var J, N, Vt, Best, D, It : LongInt;
Begin
  It := K[I].Item;
  If It = IT_NONE Then Exit;
  If K[I].ICnt > 1 Then Dec(K[I].ICnt)
  Else
  Begin
    K[I].Item := IT_NONE; K[I].ICnt := 0;
  End;
  With K[I] Do
    Case It Of
      IT_OIL :
        Begin
          NewEnt(EK_OIL, X - SinA(A) * 13 Div 16, Y + CosA(A) * 13 Div 16, 0, 0, I, J);
          If J >= 0 Then En[J].T := 1800;
          Snd(SND_THROW, I);
        End;
      IT_NUT :
        Begin
          NewEnt(EK_NUT, X + SinA(A) * 12 Div 16, Y - CosA(A) * 12 Div 16, SinA(A) * 1300 Div 4096,
                 -CosA(A) * 1300 Div 4096, I, J);
          If J >= 0 Then En[J].T := 380;
          Snd(SND_THROW, I);
        End;
      IT_WRENCH :
        Begin
          NewEnt(EK_WRENCH, X + SinA(A) * 12 Div 16, Y - CosA(A) * 12 Div 16, SinA(A) * 1250 Div 4096,
                 -CosA(A) * 1250 Div 4096, I, J);
          If J >= 0 Then
          Begin
            En[J].T := 600; En[J].Seg := Seg;
            Best := -1;
            If IsArena <> 0 Then
            Begin
              D := MaxLongInt;
              For N := 0 To R.NK - 1 Do
                If (N <> I) And (K[N].St <> KS_OUT) And (AbsI(K[N].X - X) + AbsI(K[N].Y - Y) < D) Then
                Begin
                  D := AbsI(K[N].X - X) + AbsI(K[N].Y - Y);
                  Best := N;
                End;
            End
            Else
              For N := 0 To R.NK - 1 Do
                If (N <> I) And (K[N].Place = Place - 1) Then Best := N;
            En[J].Tgt := Best;
          End;
          Snd(SND_THROW, I);
        End;
      IT_BOLT :
        Begin
          NewEnt(EK_BOLT, X, Y, 0, 0, I, J);
          If J >= 0 Then
          Begin
            En[J].T := 900; En[J].Seg := Seg * 256; En[J].Z := 10 * QU;
            Best := -1;
            For N := 0 To R.NK - 1 Do
              If K[N].Place = 1 Then Best := N;
            En[J].Tgt := Best;
          End;
          Snd(SND_THROW, I);
        End;
      IT_PUMP :
        Begin
          Boost := 52;
          Vt := KVmax(I) * 130 Div 100;
          If V < Vt Then V := Vt;
          Snd(SND_BOOST, I);
          Rumble(RB_BOOST, I);
        End;
      IT_SPRING :
        Begin
          If Z = 0 Then VZ := 430 Else VZ := MaxI(VZ, 300);
          Drift := 0;
          Snd(SND_SPRING, I);
        End;
      IT_STAR :
        Begin
          Star := 270;
          Snd(SND_STAR, I);
        End;
      IT_ZAP :
        Begin
          For N := 0 To R.NK - 1 Do
            If (N <> I) And (K[N].Star = 0) And (K[N].Ghost = 0) And (K[N].St <> KS_OUT) Then
            Begin
              K[N].Small := 190; K[N].Item := IT_NONE; K[N].Roul := 0; K[N].ICnt := 0;
              If K[N].St = KS_RUN Then
              Begin
                K[N].St := KS_SPIN; K[N].T := 20; K[N].SpinA := 30; K[N].V := K[N].V Div 2; K[N].Drift := 0;
              End;
            End;
          R.ZapT := 14;
          Snd(SND_ZAP, I);
        End;
      IT_RAT :
        Begin
          Ghost := 190;
          Best := -1; D := 0;
          For N := 0 To R.NK - 1 Do
            If (N <> I) And (K[N].Item <> IT_NONE) And (K[N].Roul = 0) Then
              If (Best < 0) Or (K[N].Place < D) Then
              Begin
                Best := N; D := K[N].Place;
              End;
          If (Best >= 0) And (Item = IT_NONE) Then
          Begin
            Item := K[Best].Item; ICnt := K[Best].ICnt;
            K[Best].Item := IT_NONE; K[Best].ICnt := 0;
          End;
          Snd(SND_RAT, I);
        End;
      IT_COINS :
        Begin
          Coins := MinI(10, Coins + 2);
          Snd(SND_COIN, I);
        End;
    End;
End;

{ objet tire au bloc a surprise, selon la place }
Function DrawItem(I : LongInt) : LongInt;
Var G, Tot, J, P : LongInt;
Begin
  If R.Mode = GM_BATTLE Then G := 4
  Else If K[I].Place <= 1 Then G := 0
  Else If K[I].Place <= 3 Then G := 1
  Else If K[I].Place <= 6 Then G := 2
  Else G := 3;
  Tot := 0;
  For J := 0 To 9 Do Tot := Tot + ItW[G * 10 + J];
  P := GRnd(Tot);
  J := 0;
  While (J < 9) And (P >= ItW[G * 10 + J]) Do
  Begin
    P := P - ItW[G * 10 + J];
    Inc(J);
  End;
  DrawItem := J + 1;
End;

{ objets fixes touches par le kart I }
Procedure KartObjects(I : LongInt);
Var J, Dx, Dy, D2, Rr, D : LongInt;
Begin
  For J := 0 To NOb - 1 Do
  Begin
    If Ob[J].K = OB_NONE Then Continue;
    Dx := (K[I].X - Ob[J].X) Div QU; Dy := (K[I].Y - Ob[J].Y) Div QU;
    If (AbsI(Dx) > 14) Or (AbsI(Dy) > 14) Then Continue;
    D2 := Dx * Dx + Dy * Dy;
    Case Ob[J].K Of
      OB_COIN :
        If D2 < 64 Then
        Begin
          If I = MaxK Then
          Begin
            If GhostTaken[J] = 0 Then
            Begin
              GhostTaken[J] := 1;
              K[I].Coins := MinI(10, K[I].Coins + 1);
            End;
          End
          Else If K[I].Z < 6 * QU Then
          Begin
            Ob[J].K := OB_NONE;
            K[I].Coins := MinI(10, K[I].Coins + 1);
            Snd(SND_COIN, I);
          End;
        End;
      OB_BOX :
        If (D2 < 64) And (Ob[J].T = 0) And (I <> MaxK) And (K[I].Z < 8 * QU) Then
        Begin
          Ob[J].T := 90;
          If (K[I].Item = IT_NONE) And (K[I].Roul = 0) And (R.Mode <> GM_TT) Then
          Begin
            K[I].Roul := 34; K[I].RoulT := DrawItem(I);
            Snd(SND_BOX, I);
          End;
        End;
      OB_OILP :
        If (D2 < 36) And (K[I].Z = 0) And (I <> MaxK) Then KartHit(I, 1, False)
        Else If (D2 < 36) And (K[I].Z = 0) And (K[I].St = KS_RUN) Then
        Begin
          K[I].St := KS_SPIN; K[I].T := 42; K[I].SpinA := 44; K[I].V := K[I].V Div 2; K[I].Drift := 0;
        End;
      OB_MOLE :
        If (D2 < 81) And (K[I].Z < 4 * QU) Then
        Begin
          If K[I].Star > 0 Then
          Begin
            Ob[J].T := -60;
            If I <> MaxK Then Snd(SND_BUMP, I);
          End
          Else If Ob[J].T >= 0 Then
          Begin
            If I = MaxK Then
            Begin
              If K[I].St = KS_RUN Then
              Begin
                K[I].St := KS_SPIN; K[I].T := 42; K[I].SpinA := 44; K[I].V := K[I].V Div 2;
              End;
            End
            Else KartHit(I, 1, False);
          End;
        End;
      OB_PIPE, OB_TREE, OB_ROCK, OB_SNOWM, OB_TORCH, OB_CRYST, OB_PALM, OB_LAMP, OB_PUMPST, OB_SIGN :
        Begin
          If Ob[J].K = OB_PIPE Then Rr := 6 + KRad Else Rr := 4 + KRad;
          If (D2 < Rr * Rr) And (K[I].Z < 10 * QU) Then
          Begin
            D := ISqrt(D2);
            If D = 0 Then
            Begin
              Dx := 1; D := 1;
            End;
            K[I].X := Ob[J].X + Dx * Rr * QU Div D; K[I].Y := Ob[J].Y + Dy * Rr * QU Div D;
            { choc seulement si le kart allait vers l'obstacle }
            If (SinA(K[I].MA) * Dx - CosA(K[I].MA) * Dy) * Sgn(K[I].V) < 0 Then
            Begin
              If K[I].V > 300 Then
              Begin
                If I <> MaxK Then Snd(SND_BUMP, I);
                Rumble(RB_BUMP, I);
              End;
              K[I].V := K[I].V Div 2;
            End;
          End;
        End;
    End;
  End;
End;

Procedure KartStep(I : LongInt);
Var Ip, Pr, Vm, Tl, Acc, S, Tr, G, D, Nx, Ny, Hand, F, Air0 : LongInt; Wall : Boolean;
Begin
  With K[I] Do
  Begin
    If St = KS_OUT Then
    Begin
      V := V * 9 Div 10;
      Exit;
    End;
    Ip := Inp; Pr := PrevInp; PrevInp := Ip;
    If Boost > 0 Then Dec(Boost);
    If Star > 0 Then Dec(Star);
    If Small > 0 Then Dec(Small);
    If Ghost > 0 Then Dec(Ghost);
    If Invul > 0 Then Dec(Invul);
    If HitT > 0 Then Dec(HitT);
    If Roul > 0 Then
    Begin
      Dec(Roul);
      If ((Ip And IB_ITEM) <> 0) And ((Pr And IB_ITEM) = 0) And (Roul < 24) Then Roul := 0;
      If Roul = 0 Then
      Begin
        Item := RoulT; ICnt := 1;
        Snd(SND_GOT, I);
        Pr := Pr Or IB_ITEM;
      End
      Else If (Roul Mod 4) = 0 Then Snd(SND_ROUL, I);
    End;
    If Stall > 0 Then
    Begin
      Dec(Stall);
      V := 0;
      If (Stall Mod 8) = 0 Then Fx(EK_PUFF, X, Y, 14);
      Exit;
    End;
    Case St Of
      KS_SPIN :
        Begin
          Dec(T);
          A := (A + SpinA) And 1023;
          If SpinA > 12 Then SpinA := SpinA - 1;
          V := V * 92 Div 100;
          X := X + SinA(MA) * V Div 4096; Y := Y - CosA(MA) * V Div 4096;
          If TileXY(X, Y) = M_WALL Then
          Begin
            X := X - SinA(MA) * V Div 4096; Y := Y + CosA(MA) * V Div 4096;
            V := 0;
          End;
          If (Z = 0) And (TileXY(X, Y) = M_DEEP) Then
          Begin
            StartFall(I);
            Exit;
          End;
          If T <= 0 Then
          Begin
            St := KS_RUN; MA := A; Invul := 20;
            If (R.Mode = GM_BATTLE) And (Bubbles <= 0) Then St := KS_OUT;
          End;
          Exit;
        End;
      KS_FALL :
        Begin
          Dec(T);
          V := 0;
          If T <= 0 Then
          Begin
            Respawn(I);
            St := KS_LIFT; T := 45;
            Snd(SND_BIRD, I);
          End;
          Exit;
        End;
      KS_LIFT :
        Begin
          Dec(T);
          Z := T * 24 * QU Div 45;
          If T <= 0 Then
          Begin
            Z := 0; St := KS_RUN; Invul := 40; V := 0;
          End;
          Exit;
        End;
    End;
    { ---- en course (ou arrive : pilote automatique) ---- }
    Vm := KVmax(I);
    Air0 := Ord(Z > 0);
    Tl := TileXY(X, Y);
    Surf := Tl;
    G := PilGrip[Pil];
    If Z = 0 Then
      Case Tl Of
        M_OFF, M_OFF2, M_SHORE, M_FAR, M_MUD :
          If (Star = 0) And (Boost = 0) Then Vm := Vm * 48 Div 100;
        M_ICE : G := G * 42 Div 100;
        M_DEEP :
          Begin
            StartFall(I);
            Exit;
          End;
        M_BOOST :
          Begin
            If Boost < 20 Then
            Begin
              Snd(SND_BOOST, I);
              Rumble(RB_BOOST, I);
            End;
            Boost := 40;
          End;
        M_JUMP :
          If V > 60 Then
          Begin
            { tremplin : il relance aussi le kart (on passe le trou) }
            If V < Vm * 11 Div 10 Then V := Vm * 11 Div 10;
            VZ := V * 45 Div 100;
            Z := 1;
            Drift := 0;
            Snd(SND_HOP, I);
          End;
      End;
    If Boost > 0 Then Vm := Vm * 135 Div 100
    Else If Star > 0 Then Vm := Vm * 118 Div 100;
    { acceleration, frein, roue libre }
    Acc := PilAcc[Pil];
    If Ai <> 0 Then Acc := Acc * AiF Div 100;
    If Boost > 0 Then V := V + (Vm - V) Div 5
    Else If (Ip And IB_ACC) <> 0 Then
    Begin
      If V < Vm Then V := V + (Vm - V) * Acc Div 1024 + 2
      Else V := V - (V - Vm) Div 16 - 1;
      If V > Vm + 200 Then V := Vm + 200;
    End
    Else If (Ip And IB_BRAKE) <> 0 Then
    Begin
      If V > 0 Then V := V - 26 Else V := MaxI(V - 6, -220);
    End
    Else
    Begin
      If V > 0 Then V := V - V Div 48 - 1 Else If V < 0 Then V := V + 2;
      If V > Vm Then V := V - (V - Vm) Div 16;
    End;
    If (Z = 0) And (V > Vm) And (Boost = 0) Then V := V - (V - Vm) Div 12;
    { direction }
    S := 0;
    If (Ip And IB_R) <> 0 Then Inc(S);
    If (Ip And IB_L) <> 0 Then Dec(S);
    Steer := S;
    Hand := PilHand[Pil];
    F := Clamp(AbsI(V) * 1024 Div (Vm Div 3 + 1), 0, 1024);
    If Drift <> 0 Then
    Begin
      Tr := DriftD * Hand * 6 Div 10 + S * Hand * 7 Div 10;
      If S = DriftD Then Charge := Charge + 2 Else Charge := Charge + 1;
    End
    Else Tr := S * Hand;
    Tr := Tr * F Div 1024;
    If V < 0 Then Tr := -Tr;
    If Z > 0 Then Tr := Tr Div 2;
    A := (A + Tr) And 1023;
    { saut et derapage }
    If ((Ip And IB_HOP) <> 0) And ((Pr And IB_HOP) = 0) And (Z = 0) And (V > Vm Div 4) Then
    Begin
      VZ := 110; Z := 1; Hop := 1;
      Snd(SND_HOP, I);
    End;
    If Drift <> 0 Then
    Begin
      If ((Ip And IB_HOP) = 0) Or (V < Vm Div 3) Or (Air0 <> 0) Then
      Begin
        If Charge >= 110 Then
        Begin
          Boost := 34; MiniT := 2;
          Snd(SND_MINI, I);
        End
        Else If Charge >= 55 Then
        Begin
          Boost := 18; MiniT := 1;
          Snd(SND_MINI, I);
        End;
        Drift := 0; Charge := 0;
      End;
    End;
    { adherence : la direction du mouvement suit celle du kart }
    If Drift <> 0 Then G := G * 45 Div 100;
    If Z > 0 Then G := 6;
    D := ADiff(A, MA);
    MA := (MA + D * G Div 256) And 1023;
    If (AbsI(D) > 64) And (Z = 0) Then V := V - V * (AbsI(D) - 64) Div 4096;
    { deplacement }
    Nx := X + SinA(MA) * V Div 4096; Ny := Y - CosA(MA) * V Div 4096;
    Wall := False;
    If TileXY(Nx, Ny) = M_WALL Then
    Begin
      Wall := True;
      If TileXY(Nx, Y) <> M_WALL Then Ny := Y
      Else If TileXY(X, Ny) <> M_WALL Then Nx := X
      Else
      Begin
        Nx := X; Ny := Y;
      End;
    End;
    If Wall Then
    Begin
      If AbsI(V) > 250 Then
      Begin
        Snd(SND_WALL, I);
        Rumble(RB_WALL, I);
      End;
      V := V * 3 Div 4;
      If (Nx = X) And (Ny = Y) Then V := -V Div 3
      Else MA := Atan2I(Nx - X, Ny - Y);
      Drift := 0; Charge := 0;
    End;
    X := Nx; Y := Ny;
    If (X < 2 * QU) Or (Y < 2 * QU) Or (X > (MapN * TexC - 2) * QU) Or (Y > (MapN * TexC - 2) * QU) Then
    Begin
      X := Clamp(X, 2 * QU, (MapN * TexC - 2) * QU); Y := Clamp(Y, 2 * QU, (MapN * TexC - 2) * QU);
      V := 0;
    End;
    { hauteur }
    If (Z > 0) Or (VZ > 0) Then
    Begin
      Z := Z + VZ;
      VZ := VZ - Grav;
      If Z <= 0 Then
      Begin
        Z := 0; VZ := 0;
        If Hop <> 0 Then
        Begin
          Hop := 0;
          If ((Ip And IB_HOP) <> 0) And (S <> 0) And (V > Vm Div 3) Then
          Begin
            Drift := 1; DriftD := S; Charge := 0;
          End;
        End
        Else If Air0 <> 0 Then
        Begin
          Snd(SND_LAND, I);
          If TileXY(X, Y) = M_DEEP Then
          Begin
            StartFall(I);
            Exit;
          End;
        End;
      End;
    End;
    { endroit sur pour l'arene }
    If (Z = 0) And ((R.T And 15) = 0) And (TileXY(X, Y) <> M_DEEP) Then
      If (TileXY(X + 12 * QU, Y) <> M_DEEP) And (TileXY(X - 12 * QU, Y) <> M_DEEP) And
         (TileXY(X, Y + 12 * QU) <> M_DEEP) And (TileXY(X, Y - 12 * QU) <> M_DEEP) Then
      Begin
        SafeX := X; SafeY := Y;
      End;
    { objet }
    If ((Ip And IB_ITEM) <> 0) And ((Pr And IB_ITEM) = 0) And (Roul = 0) And (St = KS_RUN) Then UseItem(I);
  End;
  KartObjects(I);
End;

{ chocs entre karts }
Procedure KartBumps;
Var I, J, Dx, Dy, D2, D, Ov, Wi, Wj, Vx : LongInt;
Begin
  For I := 0 To R.NK - 2 Do
    For J := I + 1 To R.NK - 1 Do
    Begin
      If (K[I].St = KS_FALL) Or (K[I].St = KS_LIFT) Or (K[J].St = KS_FALL) Or (K[J].St = KS_LIFT) Then Continue;
      If (K[I].St = KS_OUT) Or (K[J].St = KS_OUT) Then Continue;
      If (K[I].Ghost > 0) Or (K[J].Ghost > 0) Then Continue;
      If AbsI(K[I].Z - K[J].Z) > 6 * QU Then Continue;
      Dx := (K[J].X - K[I].X) Div 16; Dy := (K[J].Y - K[I].Y) Div 16;
      If (AbsI(Dx) > 2 * KRad * 16) Or (AbsI(Dy) > 2 * KRad * 16) Then Continue;
      D2 := Dx * Dx + Dy * Dy;
      If D2 >= (2 * KRad * 16) * (2 * KRad * 16) Then Continue;
      D := ISqrt(D2);
      If D = 0 Then
      Begin
        Dx := 16; D := 16;
      End;
      Ov := 2 * KRad * 16 - D;
      Wi := PilWt[K[I].Pil] + 2; Wj := PilWt[K[J].Pil] + 2;
      If K[I].Small > 0 Then Wi := 1;
      If K[J].Small > 0 Then Wj := 1;
      { etoile : l'autre tourne ; petit contre normal : il est ecrase }
      If (K[I].Star > 0) And (K[J].Star = 0) Then KartHit(J, 1, True)
      Else If (K[J].Star > 0) And (K[I].Star = 0) Then KartHit(I, 1, True)
      Else If (K[I].Small > 0) And (K[J].Small = 0) Then KartHit(I, 1, False)
      Else If (K[J].Small > 0) And (K[I].Small = 0) Then KartHit(J, 1, False);
      K[I].X := K[I].X - Dx * Ov * Wj Div (D * (Wi + Wj)) * 16;
      K[I].Y := K[I].Y - Dy * Ov * Wj Div (D * (Wi + Wj)) * 16;
      K[J].X := K[J].X + Dx * Ov * Wi Div (D * (Wi + Wj)) * 16;
      K[J].Y := K[J].Y + Dy * Ov * Wi Div (D * (Wi + Wj)) * 16;
      If TileXY(K[I].X, K[I].Y) = M_WALL Then
      Begin
        K[I].X := K[I].X + Dx * Ov Div D * 16; K[I].Y := K[I].Y + Dy * Ov Div D * 16;
      End;
      If TileXY(K[J].X, K[J].Y) = M_WALL Then
      Begin
        K[J].X := K[J].X - Dx * Ov Div D * 16; K[J].Y := K[J].Y - Dy * Ov Div D * 16;
      End;
      Vx := AbsI(K[I].V - K[J].V);
      If Vx > 120 Then
      Begin
        Snd(SND_BUMP, I);
        Rumble(RB_BUMP, I);
        Rumble(RB_BUMP, J);
        { sans piece, un choc fait tourner (regle du genre) }
        If (K[I].V < K[J].V) And (K[I].Coins = 0) And (Vx > 360) Then KartHit(I, 0, False)
        Else If (K[J].V < K[I].V) And (K[J].Coins = 0) And (Vx > 360) Then KartHit(J, 0, False)
        Else If Vx > 300 Then
        Begin
          If (K[I].V < K[J].V) And (K[I].Coins > 0) Then Dec(K[I].Coins);
          If (K[J].V < K[I].V) And (K[J].Coins > 0) Then Dec(K[J].Coins);
        End;
      End;
      Vx := (K[I].V * Wi + K[J].V * Wj) Div (Wi + Wj);
      K[I].V := (K[I].V + Vx) Div 2; K[J].V := (K[J].V + Vx) Div 2;
    End;
End;

{ ==================================================================== }
{ Simulation : objets lances                                            }
{ ==================================================================== }

{ champs des karts lus depuis un bloc With En[I] (ou K est un champ) }
Function KK_X(J : LongInt) : LongInt;
Begin
  KK_X := K[J].X;
End;

Function KK_Y(J : LongInt) : LongInt;
Begin
  KK_Y := K[J].Y;
End;

Function KK_Z(J : LongInt) : LongInt;
Begin
  KK_Z := K[J].Z;
End;

Function KK_St(J : LongInt) : LongInt;
Begin
  KK_St := K[J].St;
End;

Function KK_Ghost(J : LongInt) : LongInt;
Begin
  KK_Ghost := K[J].Ghost;
End;

Procedure EntStep;
Var I, J, Nx, Ny, Tl, Dx, Dy, Da, A, Tg, D, Hit, Rr, Sx0, Sy0 : LongInt;
Begin
  For I := 0 To MaxEnt - 1 Do
    With En[I] Do
    Begin
      If K = EK_NONE Then Continue;
      Dec(T);
      If T <= 0 Then
      Begin
        K := EK_NONE;
        Continue;
      End;
      Inc(N);
      Case K Of
        EK_NUT :
          Begin
            Nx := X + VX; Ny := Y + VY;
            If TileXY(Nx, Ny) = M_WALL Then
            Begin
              If TileXY(Nx, Y) = M_WALL Then VX := -VX;
              If TileXY(X, Ny) = M_WALL Then VY := -VY;
              If (TileXY(Nx, Y) <> M_WALL) And (TileXY(X, Ny) <> M_WALL) Then
              Begin
                VX := -VX; VY := -VY;
              End;
              Inc(Tgt);
              If Tgt > 6 Then T := 1;
              Snd(SND_WALL, -2);
            End
            Else
            Begin
              X := Nx; Y := Ny;
            End;
            Tl := TileXY(X, Y);
            If (Tl = M_DEEP) Or (Tl = M_FAR) Then
            Begin
              Fx(EK_PUFF, X, Y, 14);
              K := EK_NONE;
            End;
          End;
        EK_WRENCH :
          Begin
            Tg := Tgt;
            A := Atan2I(VX, VY);
            If (Tg >= 0) And (Tg < MaxK) Then
            Begin
              D := AbsI(KK_X(Tg) - X) + AbsI(KK_Y(Tg) - Y);
              If (D < 220 * QU) Or (IsArena <> 0) Then Da := ADiff(Atan2I(KK_X(Tg) - X, KK_Y(Tg) - Y), A)
              Else
              Begin
                { loin de la cible : la cle suit la piste }
                Seg := NearS[(Y Div (QU * TexC)) * MapN + X Div (QU * TexC)];
                SegPt(Seg + 6, 0, Sx0, Sy0);
                Da := ADiff(Atan2I(Sx0 - X, Sy0 - Y), A);
              End;
              Da := Clamp(Da, -26, 26);
              A := (A + Da) And 1023;
              VX := SinA(A) * 1250 Div 4096; VY := -CosA(A) * 1250 Div 4096;
            End;
            X := X + VX; Y := Y + VY;
            Tl := TileXY(X, Y);
            If (Tl = M_WALL) Or (Tl = M_FAR) Then
            Begin
              Fx(EK_PUFF, X, Y, 14);
              Snd(SND_WALL, -2);
              K := EK_NONE;
            End;
          End;
        EK_BOLT :
          Begin
            Tg := Tgt;
            If (Tg >= 0) And (Tg < MaxK) And (IsArena = 0) Then
            Begin
              D := AbsI(KK_X(Tg) - X) + AbsI(KK_Y(Tg) - Y);
              If D < 48 * QU Then
              Begin
                X := X + (KK_X(Tg) - X) Div 4; Y := Y + (KK_Y(Tg) - Y) Div 4;
                If D < 10 * QU Then
                Begin
                  { eclate : tous les karts proches tournent }
                  For J := 0 To R.NK - 1 Do
                    If (AbsI(KK_X(J) - X) < 26 * QU) And (AbsI(KK_Y(J) - Y) < 26 * QU) Then KartHit(J, 2, True);
                  Fx(EK_BOOM, X, Y, 24);
                  Snd(SND_ZAP, Tg);
                  K := EK_NONE;
                End;
              End
              Else
              Begin
                Seg := Seg + 190;
                If Seg >= NSeg * 256 Then Seg := Seg - NSeg * 256;
                SegPt(Seg Div 256, 0, X, Y);
              End;
            End
            Else T := 1;
          End;
        EK_PUFF, EK_SPARK, EK_COINFX, EK_POP, EK_BOOM :
          Begin
            X := X + VX; Y := Y + VY;
          End;
      End;
      If K = EK_NONE Then Continue;
      { touches : karts }
      If (K = EK_NUT) Or (K = EK_WRENCH) Or (K = EK_OIL) Then
      Begin
        Hit := -1;
        If K = EK_OIL Then Rr := 6 Else Rr := 7;
        For J := 0 To R.NK - 1 Do
          If (Hit < 0) And ((J <> Own) Or (N > 24)) And (K <> EK_NONE) Then
          Begin
            Dx := (KK_X(J) - X) Div QU; Dy := (KK_Y(J) - Y) Div QU;
            If (AbsI(Dx) < Rr) And (AbsI(Dy) < Rr) And (Dx * Dx + Dy * Dy < Rr * Rr) Then
              If (KK_St(J) = KS_RUN) Or (KK_St(J) = KS_SPIN) Then Hit := J;
          End;
        If Hit >= 0 Then
          If (KK_Ghost(Hit) = 0) And ((KK_Z(Hit) < 4 * QU) Or (K <> EK_OIL)) Then
          Begin
            If KK_St(Hit) = KS_RUN Then KartHit(Hit, 1, False);
            If K = EK_OIL Then Snd(SND_OIL, Hit);
            K := EK_NONE;
          End;
        { deux objets se detruisent }
        If (K = EK_NUT) Or (K = EK_WRENCH) Then
          For J := 0 To MaxEnt - 1 Do
            If (J <> I) And (K <> EK_NONE) And (En[J].K In [EK_NUT, EK_WRENCH, EK_OIL]) Then
              If (AbsI(En[J].X - X) < 7 * QU) And (AbsI(En[J].Y - Y) < 7 * QU) Then
              Begin
                Fx(EK_PUFF, X, Y, 14);
                En[J].K := EK_NONE; K := EK_NONE;
              End;
      End;
    End;
End;

{ ==================================================================== }
{ Simulation : intelligence des adversaires                             }
{ ==================================================================== }

{ decalage lateral (texels, a droite +) d'un point par rapport au point
  I de la ligne centrale }
Function LatOf(I, X, Y : LongInt) : LongInt;
Begin
  I := ((I Mod NSeg) + NSeg) Mod NSeg;
  LatOf := ((X - SX[I]) Div 16 * CosA(SA[I]) + (Y - SY[I]) Div 16 * SinA(SA[I])) Div (4096 * 16);
End;

Function SegOfXY(X, Y : LongInt) : LongInt;
Var A0 : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= MapN * TexC * QU) Or (Y >= MapN * TexC * QU) Then
  Begin
    SegOfXY := -1;
    Exit;
  End;
  A0 := (Y Div (QU * TexC)) * MapN + X Div (QU * TexC);
  If Dist[A0] >= 254 Then SegOfXY := -1 Else SegOfXY := NearS[A0];
End;

{ decision d'utiliser l'objet (course et bataille) }
Function AiUse(I : LongInt) : Boolean;
Var J, Dx, Dy, D, U, Px, Py : LongInt;
Begin
  AiUse := False;
  If (K[I].Item = IT_NONE) Or (K[I].Roul > 0) Then Exit;
  Dec(K[I].AiItemT);
  If K[I].AiItemT > 0 Then Exit;
  U := 0;
  Case K[I].Item Of
    IT_OIL :
      Begin
        For J := 0 To R.NK - 1 Do
          If J <> I Then
          Begin
            Dx := K[J].X - K[I].X; Dy := K[J].Y - K[I].Y;
            D := (AbsI(Dx) + AbsI(Dy)) Div QU;
            If (D < 70) And (AbsI(ADiff(Atan2I(Dx, Dy), K[I].A)) > 380) Then U := 1;
          End;
        If K[I].AiItemT < -300 Then U := 1;
      End;
    IT_NUT, IT_WRENCH :
      Begin
        For J := 0 To R.NK - 1 Do
          If (J <> I) And (K[J].St <> KS_OUT) Then
          Begin
            Dx := K[J].X - K[I].X; Dy := K[J].Y - K[I].Y;
            D := (AbsI(Dx) + AbsI(Dy)) Div QU;
            If (D < 150) And (AbsI(ADiff(Atan2I(Dx, Dy), K[I].A)) < 26) Then U := 1;
          End;
        If (K[I].Item = IT_WRENCH) And (IsArena = 0) And (K[I].Place > 1) Then U := 1;
        If K[I].AiItemT < -360 Then U := 1;
      End;
    IT_PUMP, IT_STAR :
      If (IsArena <> 0) Or (AbsI(SCurv[(K[I].LastSeg + 8) Mod NSeg]) < 50) Or (K[I].AiItemT < -200) Then U := 1;
    IT_SPRING :
      Begin
        Px := K[I].X + SinA(K[I].A) * 40 Div 16; Py := K[I].Y - CosA(K[I].A) * 40 Div 16;
        If TileXY(Px, Py) = M_DEEP Then U := 1;
        If K[I].AiItemT < -500 Then U := 1;
      End;
  Else
    U := 1;
  End;
  If U <> 0 Then AiUse := True;
End;

Function AiRace(I : LongInt) : LongInt;
Var B, Look, Tg, Lat, Wh, Tx, Ty, Des, D, J, S, L, Cv, Vr, Bd : LongInt;
Begin
  B := IB_ACC;
  Wh := TrW Div 2;
  Look := 4 + MaxI(K[I].V, 0) Div 150;
  Tg := (K[I].LastSeg + Look) Mod NSeg;
  Dec(K[I].LaneT);
  If K[I].LaneT <= 0 Then
  Begin
    K[I].Lane := GRnd(Wh) - Wh Div 2;
    K[I].LaneT := 150 + GRnd(300);
  End;
  Lat := SLine[Tg] + K[I].Lane;
  { blocs a surprise quand la main est vide }
  If (K[I].Item = IT_NONE) And (K[I].Roul = 0) And (R.Mode <> GM_TT) Then
  Begin
    Bd := 99;
    For J := 0 To NOb - 1 Do
      If (Ob[J].K = OB_BOX) And (Ob[J].T = 0) Then
      Begin
        S := SegOfXY(Ob[J].X, Ob[J].Y);
        If S >= 0 Then
        Begin
          D := SegDiff(S, K[I].LastSeg);
          If (D >= 3) And (D <= 14) And (D < Bd) Then
          Begin
            L := LatOf(S, Ob[J].X, Ob[J].Y);
            If AbsI(L - Lat) < Wh Then
            Begin
              Bd := D; Lat := L;
            End;
          End;
        End;
      End;
  End;
  { eviter tuyaux, taupiots, flaques }
  For J := 0 To NOb - 1 Do
    If Ob[J].K In [OB_PIPE, OB_MOLE, OB_OILP] Then
    Begin
      S := SegOfXY(Ob[J].X, Ob[J].Y);
      If S >= 0 Then
      Begin
        D := SegDiff(S, K[I].LastSeg);
        If (D >= 1) And (D <= 12) Then
        Begin
          L := LatOf(S, Ob[J].X, Ob[J].Y);
          If AbsI(L - Lat) < 14 Then
            If Lat >= L Then Lat := L + 15 Else Lat := L - 15;
        End;
      End;
    End;
  For J := 0 To MaxEnt - 1 Do
    If (En[J].K = EK_OIL) Or ((En[J].K = EK_NUT) And (En[J].Own <> I)) Then
    Begin
      S := SegOfXY(En[J].X, En[J].Y);
      If S >= 0 Then
      Begin
        D := SegDiff(S, K[I].LastSeg);
        If (D >= 1) And (D <= 10) Then
        Begin
          L := LatOf(S, En[J].X, En[J].Y);
          If AbsI(L - Lat) < 12 Then
            If Lat >= L Then Lat := L + 13 Else Lat := L - 13;
        End;
      End;
    End;
  Lat := Clamp(Lat, -(Wh - 8), Wh - 8);
  SegPt(Tg, Lat, Tx, Ty);
  Des := Atan2I(Tx - K[I].X, Ty - K[I].Y);
  D := ADiff(Des, K[I].A);
  If D > 5 Then B := B Or IB_R Else If D < -5 Then B := B Or IB_L;
  { vitesse : lever le pied dans les epingles }
  Vr := SVrec[K[I].LastSeg] * (K[I].Skill + 8) Div 100;
  If (K[I].V > Vr) And (AbsI(D) > 24) And (K[I].Boost = 0) Then B := B And Not IB_ACC;
  { derapage dans les grands virages }
  Cv := SCurv[(K[I].LastSeg + Look) Mod NSeg];
  If K[I].Drift <> 0 Then
  Begin
    If AbsI(SCurv[(K[I].LastSeg + 3) Mod NSeg]) > 40 Then B := B Or IB_HOP;
  End
  Else If (AbsI(Cv) > 105) And (K[I].Z = 0) And (K[I].Hop = 0) And (K[I].V > KVmax(I) * 6 Div 10) And
          ((K[I].PrevInp And IB_HOP) = 0) And (K[I].Skill >= 95) Then
  Begin
    B := B Or IB_HOP;
    If Cv > 0 Then B := (B And Not IB_L) Or IB_R Else B := (B And Not IB_R) Or IB_L;
  End
  Else If K[I].Hop <> 0 Then B := B Or IB_HOP;
  { coince : marche arriere }
  If (K[I].V < 60) And (R.St = RS_RUN) And (K[I].St = KS_RUN) Then Inc(K[I].StuckT) Else K[I].StuckT := 0;
  If K[I].StuckT > 45 Then
  Begin
    K[I].AiRev := 28; K[I].StuckT := 0;
  End;
  If K[I].AiRev > 0 Then
  Begin
    Dec(K[I].AiRev);
    B := IB_BRAKE;
    If D > 0 Then B := B Or IB_L Else B := B Or IB_R;
  End;
  If AiUse(I) And ((K[I].PrevInp And IB_ITEM) = 0) Then B := B Or IB_ITEM;
  AiRace := B;
End;

{ bataille : aller vers un bloc (main vide) ou vers un adversaire }
Function AiBattle(I : LongInt) : LongInt;
Var B, J, D, Bd, Tx, Ty, Des, Df, Px, Py, Cl, Cc, Cr, Pa : LongInt;

  Function Blocked(Ang, Ln : LongInt) : Boolean;
  Var T : LongInt;
  Begin
    Px := K[I].X + SinA(Ang) * Ln Div 16; Py := K[I].Y - CosA(Ang) * Ln Div 16;
    T := TileXY(Px, Py);
    Blocked := (T = M_WALL) Or (T = M_DEEP) Or (T = M_FAR);
  End;

Begin
  B := IB_ACC;
  Bd := MaxLongInt; Tx := K[I].X; Ty := K[I].Y;
  If (K[I].Item = IT_NONE) And (K[I].Roul = 0) Then
  Begin
    For J := 0 To NOb - 1 Do
      If (Ob[J].K = OB_BOX) And (Ob[J].T = 0) Then
      Begin
        D := AbsI(Ob[J].X - K[I].X) + AbsI(Ob[J].Y - K[I].Y);
        If D < Bd Then
        Begin
          Bd := D; Tx := Ob[J].X; Ty := Ob[J].Y;
        End;
      End;
  End;
  If Bd = MaxLongInt Then
    For J := 0 To R.NK - 1 Do
      If (J <> I) And (K[J].St <> KS_OUT) Then
      Begin
        D := AbsI(K[J].X - K[I].X) + AbsI(K[J].Y - K[I].Y);
        If D < Bd Then
        Begin
          Bd := D; Tx := K[J].X; Ty := K[J].Y;
        End;
      End;
  Des := Atan2I(Tx - K[I].X, Ty - K[I].Y);
  Df := ADiff(Des, K[I].A);
  Pa := K[I].A;
  Cc := Ord(Blocked(Pa, 30)) + Ord(Blocked(Pa, 16));
  Cl := Ord(Blocked((Pa - 110) And 1023, 26));
  Cr := Ord(Blocked((Pa + 110) And 1023, 26));
  If Cc > 0 Then
  Begin
    If (Cl = 0) And ((Cr <> 0) Or (Df < 0)) Then B := B Or IB_L Else B := B Or IB_R;
    If Cc > 1 Then B := (B And Not IB_ACC);
  End
  Else If Df > 8 Then B := B Or IB_R
  Else If Df < -8 Then B := B Or IB_L;
  If (B And (IB_L Or IB_R)) = 0 Then
  Begin
    If Cl <> 0 Then B := B Or IB_R Else If Cr <> 0 Then B := B Or IB_L;
  End;
  If (K[I].V < 60) And (K[I].St = KS_RUN) And (R.St = RS_RUN) Then Inc(K[I].StuckT) Else K[I].StuckT := 0;
  If K[I].StuckT > 40 Then
  Begin
    K[I].AiRev := 30; K[I].StuckT := 0;
  End;
  If K[I].AiRev > 0 Then
  Begin
    Dec(K[I].AiRev);
    B := IB_BRAKE;
    If Df > 0 Then B := B Or IB_L Else B := B Or IB_R;
  End;
  If AiUse(I) And ((K[I].PrevInp And IB_ITEM) = 0) Then B := B Or IB_ITEM;
  AiBattle := B;
End;

Function AiInput(I : LongInt) : LongInt;
Begin
  If IsArena <> 0 Then AiInput := AiBattle(I) Else AiInput := AiRace(I);
End;

{ ==================================================================== }
{ Simulation : tours, places, deroulement de la course                  }
{ ==================================================================== }

Function FDiv(A, B : LongInt) : LongInt;
Begin
  If A >= 0 Then FDiv := A Div B Else FDiv := -((-A + B - 1) Div B);
End;

Procedure Progress(I : LongInt);
Var S, D, L : LongInt;
Begin
  With K[I] Do
  Begin
    If (St = KS_FALL) Or (St = KS_LIFT) Then Exit;
    S := SegOfXY(X, Y);
    If S >= 0 Then
    Begin
      D := SegDiff(S, LastSeg);
      If AbsI(D) <= 24 Then
      Begin
        Prog := Prog + D; LastSeg := S; Lost := 0;
      End
      Else Inc(Lost);
    End
    Else Inc(Lost);
    Seg := LastSeg;
    { mauvais sens }
    If (AbsI(ADiff(A, SA[LastSeg])) > 340) And (V > 80) And (St = KS_RUN) Then Inc(Wrong)
    Else If Wrong > 0 Then Wrong := 0;
    { perdu (raccourci, coince hors piste) : le Martinet le remet en piste }
    If (Lost > 150) And (St = KS_RUN) And (Z = 0) Then
    Begin
      St := KS_FALL; T := 1; Lost := 0;
    End;
    L := FDiv(Prog, NSeg) + 1;
    If L > Lap Then
    Begin
      If Lap >= 1 Then
      Begin
        D := R.T - LapT0;
        If (BestLap = 0) Or (D < BestLap) Then BestLap := D;
      End;
      LapT0 := R.T;
      Lap := L;
      If (L > NLaps) And (Fin = 0) Then
      Begin
        Inc(R.FinN);
        Fin := R.FinN; FinT := R.T;
        If I = R.Me Then
        Begin
          Snd(SND_FINISH, I);
          Rumble(RB_WIN, I);
        End;
      End
      Else If (I = R.Me) And (L = NLaps) Then
      Begin
        R.FinalLap := 1;
        Snd(SND_FINAL, I);
      End
      Else If (I = R.Me) And (L > 1) Then Snd(SND_LAP, I);
    End;
  End;
End;

Procedure Places;
Var I, J, T : LongInt; Key : Array[0..MaxK - 1] Of LongInt;
Begin
  For I := 0 To R.NK - 1 Do
  Begin
    Order[I] := I;
    If IsArena <> 0 Then
    Begin
      If K[I].St = KS_OUT Then Key[I] := K[I].FinT Else Key[I] := 1000000 + K[I].Bubbles * 1000 - I;
    End
    Else If K[I].Fin > 0 Then Key[I] := 100000000 - K[I].Fin
    Else Key[I] := K[I].Prog * 64 + 32 - I;
  End;
  For I := 1 To R.NK - 1 Do
  Begin
    T := Order[I]; J := I - 1;
    While (J >= 0) And (Key[Order[J]] < Key[T]) Do
    Begin
      Order[J + 1] := Order[J];
      Dec(J);
    End;
    Order[J + 1] := T;
  End;
  For I := 0 To R.NK - 1 Do K[Order[I]].Place := I + 1;
End;

{ ---- fantome du contre-la-montre : entrees en paires (entree, nombre) ---- }

Const
  GhMax = 24000;

Var
  RecBuf, GhBuf : Array[0..GhMax - 1] Of Byte;
  RecLen, GhLen, GhPos, GhLeft, GhCode, GhOn, GhPil, GhTime : LongInt;
  RecCode, RecCnt : LongInt;

Procedure RecStart;
Begin
  RecLen := 0; RecCode := -1; RecCnt := 0;
End;

Procedure RecFlush;
Begin
  If (RecCnt > 0) And (RecLen < GhMax - 2) Then
  Begin
    RecBuf[RecLen] := RecCode; RecBuf[RecLen + 1] := RecCnt;
    RecLen := RecLen + 2;
  End;
  RecCnt := 0;
End;

Procedure RecAdd(B : LongInt);
Begin
  If (B = RecCode) And (RecCnt < 255) Then Inc(RecCnt)
  Else
  Begin
    RecFlush;
    RecCode := B; RecCnt := 1;
  End;
End;

Procedure GhStart;
Begin
  GhPos := 0; GhLeft := 0; GhCode := 0;
End;

Function GhNext : LongInt;
Begin
  If GhLeft <= 0 Then
  Begin
    If GhPos + 1 >= GhLen Then
    Begin
      GhNext := 0;
      Exit;
    End;
    GhCode := GhBuf[GhPos]; GhLeft := GhBuf[GhPos + 1];
    GhPos := GhPos + 2;
  End;
  Dec(GhLeft);
  GhNext := GhCode;
End;

{ met les karts sur la grille et commence la course }
Procedure RaceStart(Mode, Trk, CC, Pil : LongInt);
Var I, J, Slot, P, T : LongInt; Used : Array[0..NPil - 1] Of LongInt; Slots : Array[0..MaxK - 1] Of LongInt;
Begin
  FillChar(R, SizeOf(R), 0);
  R.Mode := Mode; R.Trk := Trk; R.CC := CC;
  R.Seed := 12345 + Trk * 7919 + GpRace * 131 + Pil * 17;
  BuildTrack;
  FillChar(En, SizeOf(En), 0);
  FillChar(K, SizeOf(K), 0);
  FillChar(GhostTaken, SizeOf(GhostTaken), 0);
  Case Mode Of
    GM_TT : R.NK := 1;
    GM_BATTLE : R.NK := 4;
  Else
    R.NK := MaxK;
  End;
  R.Me := 0;
  { pilotes : le joueur, puis les autres dans l'ordre }
  For I := 0 To NPil - 1 Do Used[I] := 0;
  K[0].Pil := Pil; Used[Pil] := 1;
  J := 0;
  For I := 1 To R.NK - 1 Do
  Begin
    While Used[J] <> 0 Do Inc(J);
    K[I].Pil := J; Used[J] := 1;
  End;
  { grille : Grand Prix selon le classement (le joueur part dernier a la
    premiere course), sinon le joueur part dernier }
  For I := 0 To R.NK - 1 Do Slots[I] := I;
  If (Mode = GM_GP) And (GpRace > 0) Then
  Begin
    For I := 0 To R.NK - 1 Do Slots[I] := 0;
    For I := 0 To R.NK - 1 Do
    Begin
      P := 0;
      For J := 0 To R.NK - 1 Do
        If (GpTot[K[J].Pil] > GpTot[K[I].Pil]) Or ((GpTot[K[J].Pil] = GpTot[K[I].Pil]) And (J < I)) Then Inc(P);
      Slots[I] := P;
    End;
  End
  Else If (Mode = GM_GP) Or (Mode = GM_VS) Or (Mode = GM_DEMO) Then
  Begin
    { le joueur derriere, les autres melanges }
    Slots[0] := R.NK - 1;
    For I := 1 To R.NK - 1 Do Slots[I] := I - 1;
    For I := R.NK - 1 DownTo 2 Do
    Begin
      J := 1 + GRnd(I);
      T := Slots[I]; Slots[I] := Slots[J]; Slots[J] := T;
    End;
  End;
  For I := 0 To R.NK - 1 Do
    With K[I] Do
    Begin
      Slot := Slots[I];
      X := StartX[Slot]; Y := StartY[Slot]; A := StartA[Slot]; MA := A;
      SafeX := X; SafeY := Y;
      If IsArena = 0 Then
      Begin
        LastSeg := SegOfXY(X, Y);
        If LastSeg < 0 Then LastSeg := 0;
        Prog := SegDiff(LastSeg, 0);
        If Prog > 0 Then Prog := Prog - NSeg;
      End;
      Seg := LastSeg;
      Bubbles := 3;
      Ai := Ord((I <> R.Me) Or (Mode = GM_DEMO));
      Skill := 94 + R.CC * 3 + GRnd(5);
      If (Mode = GM_GP) And (I > 0) And (I <= 2) Then Skill := Skill + 3;
      If (Mode = GM_DEMO) And (I = R.Me) Then Skill := 103;
      AiF := Skill;
      Lane := GRnd(TrW Div 2) - TrW Div 4; LaneT := 100 + GRnd(200);
      AiItemT := 40;
    End;
  If Mode = GM_TT Then
  Begin
    K[0].Item := IT_PUMP; K[0].ICnt := 3;
    For I := 0 To NOb - 1 Do
      If Ob[I].K = OB_BOX Then Ob[I].K := OB_NONE;
    { fantome }
    If (GhOn <> 0) And (GhLen > 0) Then
    Begin
      K[MaxK] := K[0];
      K[MaxK].Pil := GhPil;
      GhStart;
    End;
    RecStart;
  End;
  R.St := RS_COUNT; R.T := 0;
  Places;
End;

{ objets fixes : taupiots qui traversent, blocs qui reviennent }
Procedure ObjStep;
Var I, Wh, Off : LongInt;
Begin
  Wh := TrW Div 2;
  For I := 0 To NOb - 1 Do
    Case Ob[I].K Of
      OB_BOX : If Ob[I].T > 0 Then Dec(Ob[I].T);
      OB_MOLE :
        Begin
          If Ob[I].T < 0 Then Inc(Ob[I].T);
          Off := SinA(R.T * 5 + I * 97) * (Wh - 10) Div 4096;
          SegPt(Ob[I].A, Off, Ob[I].X, Ob[I].Y);
        End;
    End;
End;

Procedure RaceStep;
Var I, N, J, F : LongInt;
Begin
  Inc(R.T);
  If R.ZapT > 0 Then Dec(R.ZapT);
  ObjStep;
  If R.Mode = GM_TT Then RecAdd(K[0].Inp);
  If (R.Mode = GM_TT) And (GhOn <> 0) And (GhLen > 0) Then K[MaxK].Inp := GhNext;
  N := R.NK;
  If R.St = RS_COUNT Then
  Begin
    For I := 0 To N - 1 Do
    Begin
      If K[I].Ai <> 0 Then
      Begin
        K[I].Inp := 0;
        If R.T >= 160 - K[I].Skill Div 2 + (I * 7) Mod 30 Then K[I].Inp := IB_ACC;
      End;
      If ((K[I].Inp And IB_ACC) <> 0) And (K[I].FirstAcc = 0) Then K[I].FirstAcc := R.T;
      K[I].PrevInp := K[I].Inp;
    End;
    If (R.Mode = GM_TT) And (GhOn <> 0) And (GhLen > 0) Then
    Begin
      If ((K[MaxK].Inp And IB_ACC) <> 0) And (K[MaxK].FirstAcc = 0) Then K[MaxK].FirstAcc := R.T;
      K[MaxK].PrevInp := K[MaxK].Inp;
    End;
    If (R.T = 30) Or (R.T = 70) Or (R.T = 110) Then Snd(SND_BEEP, -1);
    If R.T >= 150 Then
    Begin
      R.St := RS_RUN;
      Snd(SND_GO, -1);
      For F := 0 To MaxK Do
        If (F < N) Or ((F = MaxK) And (R.Mode = GM_TT) And (GhOn <> 0) And (GhLen > 0)) Then
          With K[F] Do
            If (Inp And IB_ACC) <> 0 Then
            Begin
              { depart canon : accelerer au deuxieme feu ; trop tot, le
                moteur est noye }
              If (FirstAcc >= 85) And (FirstAcc <= 118) Then
              Begin
                Boost := 36; MiniT := 3;
              End
              Else If FirstAcc < 55 Then
              Begin
                Stall := 40;
                If F = R.Me Then Snd(SND_STALL, F);
              End;
            End;
    End;
    Exit;
  End;
  { entrees }
  For I := 0 To N - 1 Do
    If (K[I].Ai <> 0) Or (K[I].Fin > 0) Or (R.St = RS_END) Then K[I].Inp := AiInput(I);
  For I := 0 To N - 1 Do
  Begin
    J := K[I].Item;
    KartStep(I);
    If (J = IT_NONE) And (K[I].Item <> IT_NONE) Then K[I].AiItemT := 20 + GRnd(90);
  End;
  If (R.Mode = GM_TT) And (GhOn <> 0) And (GhLen > 0) Then
  Begin
    KartStep(MaxK);
    If IsArena = 0 Then Progress(MaxK);
  End;
  KartBumps;
  EntStep;
  If IsArena = 0 Then
    For I := 0 To N - 1 Do Progress(I);
  { bataille : eliminations }
  If R.Mode = GM_BATTLE Then
  Begin
    J := 0;
    For I := 0 To N - 1 Do
    Begin
      If (K[I].St = KS_OUT) And (K[I].FinT = 0) Then K[I].FinT := R.T;
      If K[I].St <> KS_OUT Then Inc(J);
    End;
    If ((J <= 1) Or (K[R.Me].St = KS_OUT)) And (R.St = RS_RUN) Then
    Begin
      R.St := RS_END; R.EndT := 0;
      If K[R.Me].St <> KS_OUT Then Snd(SND_WIN, -1) Else Snd(SND_LOSE, -1);
    End;
  End;
  Places;
  { elastique des adversaires }
  For I := 0 To N - 1 Do
    If (K[I].Ai <> 0) And (I <> R.Me) And (IsArena = 0) Then
    Begin
      J := K[I].Prog - K[R.Me].Prog;
      F := K[I].Skill;
      If J > 40 Then F := F - MinI(10, (J - 40) Div 10)
      Else If J < -30 Then F := F + MinI(12, (-J - 30) Div 8);
      K[I].AiF := F;
    End;
  If (R.St = RS_RUN) And (IsArena = 0) And (K[R.Me].Fin > 0) Then
  Begin
    R.St := RS_END; R.EndT := 0;
  End;
  If (R.St = RS_RUN) And (R.T > 36000) Then
  Begin
    R.St := RS_END; R.EndT := 0;
  End;
  If R.St = RS_END Then
  Begin
    Inc(R.EndT);
    If R.EndT > 170 Then R.Out := 1;
  End;
End;

{ ==================================================================== }
{ Image : palette, textures du sol, decor de fond                       }
{ ==================================================================== }

Const
  BW = 576; BH = 376;                        { image du jeu }
  Hor = 118;                                 { ligne d'horizon }
  FocalF = 411;                              { focale : 70 degres sur 576 points }
  PanW = 2048;                               { decor de fond : 360 degres }
  C_TRANS = 255;
  { couleurs fixes }
  C_BLACK = 0; C_WHITE = 1; C_HUD = 2; C_HUDT = 3; C_HUDY = 4; C_HUDD = 5; C_SHAD = 6; C_RED = 7;
  C_GREEN = 8; C_SARC = 9; C_GRAY = 10; C_LGRAY = 11; C_ORANGE = 12; C_BLUE = 13; C_DGRAY = 14; C_PANEL = 15;
  P_SKY = 16;                                { 16..47 : ciel (haut -> bas) }
  P_PAN = 48;                                { 48..79 : decor de fond }
  P_TEX = 80;                                { 80..143 : 16 cases x 4 couleurs }
  C_SPR = 144;                               { 144..195 : lettres des dessins }
  C_THM = 196;                               { 196..205 : chiffres des dessins (ambiance) }
  C_FX = 206;                                { 206..221 : effets (etoile, eclairs, fumee) }
  C_GRAYK = 224;                             { 224..239 : gris (fantome, kart elimine) }
  { lettres des dessins -> couleurs (palette de Lorenzo) }
  PalLet : String[52] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  PalRGB : Array[0..51] Of LongInt = (
    $544438, $2A2E44, $106468, $9C6E10, $5A3418, $FFB43C, $6E727C, $C81E50, $2A8C96, $6E6A3A, $000000, $6A58B4,
    $565C68, $22702C, $9C5E18, $7E8C94, $5E6478, $98161A, $C48460, $8E929C, $1E3C8C, $5A2478, $B4C8DC, $FFF4C8,
    $FFD83C, $2E6A22, $8C7A6E, $60381A, $1EA0A6, $E6B428, $8E5A32, $F58A26, $B0B4BC, $462A16, $78DCF0, $3A3022,
    $14101C, $D2D6DE, $9096A2, $4CB848, $E09430, $F59AB4, $F0E68C, $E8322A, $F0B890, $E6C896, $3C78DC, $9A4AC8,
    $FFFFFF, $9CE646, $FAE260, $6EB43C);
  { ambiances : ciel haut, ciel bas ; route claire, foncee ; hors-piste
    clair, fonce ; eau ou lave claire, foncee ; mur clair, fonce ;
    feuillage clair, fonce ; decor lointain, proche ; nuage ; lumiere }
  ThC : Array[0..159] Of LongInt = (
    $4C9CEC, $C4E6FF, $8A8C94, $6E7078, $7CD84C, $3A9A30, $2E6EC8, $1A4A9A, $CC6A34, $8A3A1C, $5CC850, $2E7A2C,
    $7A9AC8, $92DA7C, $FFFFFF, $FFD83C,
    $232A40, $7A8498, $5A5C64, $44464E, $4E8E4A, $2A5A30, $2A4A6A, $1A2E44, $8A5A46, $5A3428, $3E7A4A, $22482C,
    $46506A, $2E4E3A, $A0A8BA, $FFF07A,
    $0C171C, $1C3236, $5E6460, $464A48, $44564E, $262E2C, $3E8A5A, $1E4A30, $3E7672, $244644, $3E8A5A, $1E4A30,
    $2A3A3A, $3A4A48, $8AA0A0, $E0C040,
    $3C8CE0, $BCE4FF, $C8C0B0, $A09888, $E8D49A, $C8B47A, $1E62B4, $16468A, $D27A64, $8E4434, $3EA060, $1E6040,
    $2E6E8E, $E8D49A, $FFFFFF, $FFFFFF,
    $0E0A12, $2E161A, $787482, $5A5664, $46424E, $34303C, $F06020, $B02810, $A49EAA, $64606E, $5A5464, $34303C,
    $3A2A30, $5A3A3A, $FF9030, $FFD040,
    $080C2A, $3E2E62, $4A4E6A, $363A52, $2E5A4A, $1A3E36, $0A0A1E, $04040C, $5A4A62, $382E40, $2E6A5A, $1A3E36,
    $1E1E4C, $22384A, $767AA6, $FFF4C8,
    $5A3C8C, $FFB45A, $6E5A6A, $564656, $A2B44E, $5E7A30, $3A3A7A, $22224A, $C85A46, $8A3428, $D2A442, $8A6A20,
    $B47A8A, $7A4A6A, $FFD6B8, $FFE070,
    $8CACD6, $E8F0F8, $BEE6F4, $96C8DC, $FFFFFF, $C4D6EA, $2A5A9A, $1A3A6A, $9A6A5A, $6A4438, $2E6A4A, $1A4A32,
    $C8D8F0, $FFFFFF, $FFFFFF, $7AA0BC,
    $6EAEE6, $F2DCB2, $9A6E44, $7A5434, $D2A040, $8A6420, $3A6A9A, $22446A, $B45A2E, $7A361A, $EE7C2A, $A8401A,
    $DAA654, $9A6A2E, $FFF8EA, $F04A1A,
    $120C1C, $2E2238, $5A4E66, $463C52, $3A2E44, $2A2034, $1A2A6A, $0E1640, $6A4E7A, $3E2E4A, $4AA08C, $26604E,
    $2E2238, $4A3A5A, $9A8AB4, $7AF0E0);

Var
  Fb : Array[0..BW * BH - 1] Of Byte;
  Pal : Array[0..255] Of LongInt;
  PalDirty : LongInt;
  CMap : Array[0..127] Of LongInt;             { lettre -> couleur }
  Tex : Array[0..NTile * 256 - 1] Of Byte;     { textures 16 x 16 du sol }
  Pan : Array[0..PanW * Hor - 1] Of Byte;      { decor de fond }
  PanTh, TexTh, TexTrk : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Mini : Array[0..95 * 96 + 95] Of Byte;       { plan du circuit }
  ThRGB : Array[0..15] Of LongInt;

Procedure SetPal(I, C : LongInt);
Begin
  If Pal[I] <> C Then
  Begin
    Pal[I] := C;
    PalDirty := 1;
  End;
End;

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var Rr, Gg, Bb : LongInt;
Begin
  If D <= 0 Then D := 1;
  Rr := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  Gg := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  Bb := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (Rr Shl 16) Or (Gg Shl 8) Or Bb;
End;

Procedure InitPal;
Var I : LongInt;
Begin
  For I := 0 To 255 Do Pal[I] := 0;
  SetPal(C_BLACK, $000000); SetPal(C_WHITE, $FFFFFF); SetPal(C_HUD, $1A1E34); SetPal(C_HUDT, $F2F2F6);
  SetPal(C_HUDY, $FFD84A); SetPal(C_HUDD, $8C94B8); SetPal(C_SHAD, $07060C); SetPal(C_RED, $E8322A);
  SetPal(C_GREEN, $4CB848); SetPal(C_SARC, $1EA0A6); SetPal(C_GRAY, $808080); SetPal(C_LGRAY, $C0C0C0);
  SetPal(C_ORANGE, $F58A26); SetPal(C_BLUE, $3C78DC); SetPal(C_DGRAY, $404040); SetPal(C_PANEL, $2A2E44);
  For I := 0 To 127 Do CMap[I] := -1;
  For I := 1 To 52 Do
  Begin
    SetPal(C_SPR + I - 1, PalRGB[I - 1]);
    CMap[Ord(PalLet[I])] := C_SPR + I - 1;
  End;
  For I := 0 To 9 Do CMap[48 + I] := C_THM + I;
  For I := 0 To 15 Do SetPal(C_GRAYK + I, Mix($202028, $E8E8F0, I, 15));
  SetPal(C_FX, $FFFFFF); SetPal(C_FX + 1, $FFF07A); SetPal(C_FX + 2, $F58A26); SetPal(C_FX + 3, $1EA0A6);
  SetPal(C_FX + 4, $78DCF0); SetPal(C_FX + 5, $E8322A); SetPal(C_FX + 6, $9A4AC8); SetPal(C_FX + 7, $4CB848);
  SetPal(C_FX + 8, $C8C8D0); SetPal(C_FX + 9, $8C8C98);
  SetPal(C_TRANS, $FF00FF);
  TexTh := -1; PanTh := -1;
End;

Function TC(N : LongInt) : LongInt;
Begin
  TC := ThRGB[N];
End;

{ couleur K (0..3) de la case T }
Function TI(T, K : LongInt) : LongInt;
Begin
  TI := P_TEX + T * 4 + K;
End;

Procedure TPut(T, X, Y, K : LongInt);
Begin
  Tex[T * 256 + (Y And 15) * 16 + (X And 15)] := TI(T, K);
End;

Procedure TexSet(T, C0, C1, C2, C3 : LongInt);
Begin
  SetPal(TI(T, 0), C0); SetPal(TI(T, 1), C1); SetPal(TI(T, 2), C2); SetPal(TI(T, 3), C3);
End;

{ textures du sol pour l'ambiance du circuit }
Procedure BuildTex;
Var T, X, Y, H, K, Th : LongInt;
Begin
  Th := TrTheme;
  If (TexTh = Th) And (TexTrk = R.Trk) Then Exit;
  TexTh := Th; TexTrk := R.Trk;
  For X := 0 To 15 Do ThRGB[X] := ThC[Th * 16 + X];
  If R.Trk = 15 Then
  Begin
    { Pont de la Grande Pompe : tuyau de cuivre sarcelle au-dessus du vide }
    ThRGB[2] := $3AA8A8; ThRGB[3] := $1E7478;
  End;
  { route }
  TexSet(M_ROAD, TC(2), TC(3), Mix(TC(2), $FFFFFF, 1, 5), Mix(TC(3), 0, 1, 4));
  TexSet(M_ROAD2, TC(2), TC(3), Mix(TC(2), $FFFFFF, 1, 5), Mix(TC(3), 0, 1, 3));
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X, Y, Th) And 15;
      If H < 9 Then K := 0 Else If H < 13 Then K := 1 Else If H < 14 Then K := 2 Else K := 3;
      If (Th = TH_CASTLE) Or (Th = TH_SEWER) Or (Th = TH_CAVE) Then
      Begin
        { dalles de pierre }
        If (Y And 7) = 0 Then K := 3
        Else If ((X + (Y Shr 3) * 4) And 7) = 0 Then K := 3;
      End
      Else If R.Trk = 15 Then
      Begin
        If (X And 7) = 0 Then K := 3 Else If (X And 7) = 1 Then K := 2 Else K := Ord(H > 11);
      End
      Else If Th = TH_SEA Then
      Begin
        { planches du ponton }
        If (Y And 3) = 3 Then K := 3 Else If H > 12 Then K := 1 Else K := 0;
      End;
      TPut(M_ROAD, X, Y, K);
      If ((X = Y) Or (X = 15 - Y) Or (X + 1 = Y)) And (H > 6) Then K := 3;
      TPut(M_ROAD2, X, Y, K);
    End;
  { bordures : sarcelle et ocre, comme Lorenzo (lumieres sur le pont) }
  If R.Trk = 15 Then
  Begin
    TexSet(M_EDGE, $FFE070, $F0B830, $FFFFFF, $C08010);
    TexSet(M_EDGE2, $F58A26, $C85A10, $FFD080, $8A3A10);
  End
  Else
  Begin
    TexSet(M_EDGE, $1EA0A6, $106468, $FFFFFF, $0A3A3E);
    TexSet(M_EDGE2, $F2F2F2, $C0C0C8, $FFFFFF, $E09430);
  End;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X, Y, 3) And 15;
      If H < 12 Then K := 0 Else K := 1;
      If (Y = 0) Or (Y = 15) Then K := 3;
      TPut(M_EDGE, X, Y, K);
      TPut(M_EDGE2, X, Y, K);
    End;
  { hors-piste }
  TexSet(M_OFF, TC(4), TC(5), Mix(TC(4), $FFFFFF, 1, 4), Mix(TC(5), 0, 1, 3));
  TexSet(M_FAR, Mix(TC(4), TC(5), 1, 2), TC(5), TC(4), Mix(TC(5), 0, 1, 3));
  If TrOff = OF_SAND Then
  Begin
    TexSet(M_OFF, $E8D49A, $C8B47A, $FFF0C0, $A08A5A);
    TexSet(M_FAR, $E8D49A, $C8B47A, $FFF0C0, $A08A5A);
  End
  Else If TrOff = OF_SNOW Then
  Begin
    TexSet(M_OFF, $FFFFFF, $D4E2F2, $FFFFFF, $A8BCD8);
    TexSet(M_FAR, $F0F6FF, $D4E2F2, $FFFFFF, $A8BCD8);
  End;
  Case Th Of
    TH_SUN, TH_STORM : TexSet(M_OFF2, TC(4), TC(5), $FFFFFF, $E8322A);
    TH_AUTUMN : TexSet(M_OFF2, TC(4), TC(5), $E8322A, $F58A26);
    TH_DUSK : TexSet(M_OFF2, TC(4), TC(5), $F59AB4, $FFE070);
    TH_NIGHT : TexSet(M_OFF2, TC(4), TC(5), $78DCF0, $FFF4C8);
  Else
    TexSet(M_OFF2, TC(4), TC(5), Mix(TC(4), $FFFFFF, 1, 3), Mix(TC(5), 0, 1, 3));
  End;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := Hash(X + 7, Y + 3, Th + 20) And 31;
      If H < 18 Then K := 0 Else If H < 27 Then K := 1 Else If H < 30 Then K := 2 Else K := 3;
      TPut(M_OFF, X, Y, K);
      TPut(M_FAR, X, Y, K);
      If ((X = 4) And (Y = 4)) Or ((X = 11) And (Y = 10)) Then K := 2
      Else If ((X = 5) And (Y = 4)) Or ((X = 4) And (Y = 5)) Or ((X = 3) And (Y = 4)) Or ((X = 4) And (Y = 3)) Or
              ((X = 12) And (Y = 10)) Or ((X = 10) And (Y = 10)) Or ((X = 11) And (Y = 9)) Or ((X = 11) And (Y = 11))
      Then K := 3;
      TPut(M_OFF2, X, Y, K);
    End;
  { eau, lave, vide }
  If R.Trk = 15 Then TexSet(M_DEEP, $04040C, $0A0A1E, $FFF4C8, $3E2E62)
  Else TexSet(M_DEEP, TC(6), TC(7), Mix(TC(6), $FFFFFF, 2, 5), Mix(TC(7), 0, 1, 3));
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If R.Trk = 15 Then
      Begin
        H := Hash(X, Y, 77) And 63;
        If H = 0 Then K := 2 Else If H < 6 Then K := 3 Else If H < 30 Then K := 1 Else K := 0;
      End
      Else
      Begin
        H := (X + SinA(Y * 64) * 2 Div 4096 + 16) And 15;
        If H < 6 Then K := 0 Else If H < 12 Then K := 1 Else If H < 14 Then K := 3 Else K := 2;
        If Th = TH_CASTLE Then
          If (Hash(X, Y, 11) And 15) = 0 Then K := 2;
      End;
      TPut(M_DEEP, X, Y, K);
    End;
  { mur : briques }
  TexSet(M_WALL, TC(8), TC(9), Mix(TC(8), $FFFFFF, 1, 3), Mix(TC(9), 0, 1, 2));
  If Th = TH_SEWER Then TexSet(M_WALL, $8A9294, $5A6264, $B0B8BA, $2A3234);
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      If (Y And 3) = 3 Then K := 3
      Else If ((X + ((Y Shr 2) And 1) * 4) And 7) = 7 Then K := 3
      Else If (Y And 3) = 0 Then K := 2
      Else If (Hash(X, Y, 13) And 7) = 0 Then K := 1
      Else K := 0;
      TPut(M_WALL, X, Y, K);
    End;
  { turbo : losanges dores ; tremplin : bandes jaunes et noires ; damier }
  TexSet(M_BOOST, $FFD83C, $F58A26, $FFFFFF, $E8322A);
  TexSet(M_JUMP, $FFD83C, $14101C, $FFF4C8, $9C6E10);
  TexSet(M_START, $FFFFFF, $14101C, $D0D0D8, $303038);
  TexSet(M_MUD, $6A4A2A, $4A3018, $8A6A40, $2A1A0C);
  TexSet(M_ICE, $BEE6F4, $96C8DC, $FFFFFF, $78AAC8);
  TexSet(M_SHORE, $C8B47A, $A8945A, $E8D49A, $FFFFFF);
  TexSet(M_LINE, $FFFFFF, $E0E0E0, $FFFFFF, $C0C0C0);
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      H := AbsI((X And 7) - 4) + AbsI((Y And 7) - 4);
      If H <= 1 Then K := 2 Else If H <= 2 Then K := 0 Else If H <= 3 Then K := 1 Else K := 3;
      TPut(M_BOOST, X, Y, K);
      If ((X + Y) And 7) < 4 Then K := 0 Else K := 1;
      TPut(M_JUMP, X, Y, K);
      If (((X Shr 2) + (Y Shr 2)) And 1) = 0 Then K := 0 Else K := 1;
      TPut(M_START, X, Y, K);
      H := Hash(X Div 3, Y Div 3, 31) And 7;
      If H < 3 Then K := 0 Else If H < 6 Then K := 1 Else If H = 6 Then K := 2 Else K := 3;
      TPut(M_MUD, X, Y, K);
      H := Hash(X, Y, 41) And 15;
      If (X + Y * 2) Mod 11 = 0 Then K := 2 Else If H < 10 Then K := 0 Else If H < 15 Then K := 1 Else K := 3;
      TPut(M_ICE, X, Y, K);
      H := Hash(X, Y, 51) And 15;
      If H < 9 Then K := 0 Else If H < 14 Then K := 1 Else K := 2;
      TPut(M_SHORE, X, Y, K);
      TPut(M_LINE, X, Y, 0);
    End;
  { chiffres des dessins : feuillage, tronc, flammes, cristaux, lampes }
  SetPal(C_THM, TC(10)); SetPal(C_THM + 1, TC(11)); SetPal(C_THM + 2, $6A4020);
  If Th = TH_SNOW Then
  Begin
    SetPal(C_THM, $2E6A4A); SetPal(C_THM + 1, $1A4A32);
  End;
  SetPal(C_THM + 3, $F58A26); SetPal(C_THM + 4, $FFE070); SetPal(C_THM + 5, $9AF0E8); SetPal(C_THM + 6, $3AA098);
  SetPal(C_THM + 7, $FFF4B0); SetPal(C_THM + 8, $6A58B4); SetPal(C_THM + 9, $B4C8E0);
  If Th = TH_CAVE Then
  Begin
    SetPal(C_THM + 5, $E0A0F8); SetPal(C_THM + 6, $8A4AC8);
  End;
End;

{ ---- decor de fond (360 degres) ---- }

Procedure PanPut(X, Y, C : LongInt);
Begin
  If (Y >= 0) And (Y < Hor) Then Pan[Y * PanW + (X And (PanW - 1))] := C;
End;

Procedure PanCol(X, Y0, Y1, C : LongInt);
Var Y : LongInt;
Begin
  For Y := MaxI(Y0, 0) To MinI(Y1, Hor - 1) Do Pan[Y * PanW + (X And (PanW - 1))] := C;
End;

{ hauteur periodique (somme de sinus) }
Function PanH(X, S, Amp : LongInt) : LongInt;
Begin
  PanH := (SinA(X Div 2 + S) * 3 + SinA(X + S * 3) * 2 + SinA(X * 3 + S * 7)) * Amp Div (6 * 4096);
End;

Procedure PanBlob(Cx, Cy, Rx, Ry, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -Ry To Ry Do
    For X := -Rx To Rx Do
      If X * X * Ry * Ry + Y * Y * Rx * Rx <= Rx * Rx * Ry * Ry Then PanPut(Cx + X, Cy + Y, C);
End;

Procedure PanRect(X1, Y1, X2, Y2, C : LongInt);
Var X : LongInt;
Begin
  For X := X1 To X2 Do PanCol(X, Y1, Y2, C);
End;

Procedure BuildPan;
Var X, Y, H, H2, I, Th, Cx, Cy, Cw : LongInt;
Begin
  Th := TrTheme;
  If PanTh = Th * 32 + Ord(R.Trk = 15) Then Exit;
  PanTh := Th * 32 + Ord(R.Trk = 15);
  FillChar(Pan, SizeOf(Pan), C_TRANS);
  { ciel : degrade (sur 32 couleurs) }
  For I := 0 To 31 Do SetPal(P_SKY + I, Mix(TC(0), TC(1), I, 31));
  { couleurs du decor : lointain (0..7), proche (8..15), nuages (16..19),
    feuillage (20..23), divers (24..31) }
  For I := 0 To 7 Do
  Begin
    SetPal(P_PAN + I, Mix(Mix(TC(12), TC(1), 1, 3), TC(12), I, 7));
    SetPal(P_PAN + 8 + I, Mix(TC(13), Mix(TC(13), 0, 1, 2), I, 7));
  End;
  For I := 0 To 3 Do
  Begin
    SetPal(P_PAN + 16 + I, Mix(TC(14), Mix(TC(14), TC(0), 1, 2), I, 3));
    SetPal(P_PAN + 20 + I, Mix(TC(10), TC(11), I, 3));
  End;
  SetPal(P_PAN + 24, TC(15)); SetPal(P_PAN + 25, $FFFFFF); SetPal(P_PAN + 26, TC(6)); SetPal(P_PAN + 27, TC(7));
  SetPal(P_PAN + 28, $C81E50); SetPal(P_PAN + 29, $14101C); SetPal(P_PAN + 30, TC(8)); SetPal(P_PAN + 31, TC(9));
  { etoiles et lune (nuit), nuages (jour) }
  If (Th = TH_NIGHT) Or (Th = TH_CASTLE) Or (Th = TH_CAVE) Or (Th = TH_SEWER) Then
  Begin
    If (Th = TH_NIGHT) Or (Th = TH_CASTLE) Then
    Begin
      For I := 0 To 220 Do PanPut(Hash(I, 1, Th) Mod PanW, Hash(I, 2, Th) Mod (Hor - 30), P_PAN + 24 + Ord((I Mod 5) = 0));
      PanBlob(300, 24, 10, 10, P_PAN + 24);
      PanBlob(304, 21, 8, 8, C_TRANS);
    End;
  End
  Else
    For I := 0 To 13 Do
    Begin
      Cx := Hash(I, 3, Th) Mod PanW; Cy := 12 + Hash(I, 4, Th) Mod 40; Cw := 14 + Hash(I, 5, Th) Mod 22;
      PanBlob(Cx, Cy, Cw, Cw Div 3, P_PAN + 17);
      PanBlob(Cx - Cw Div 3, Cy - 2, Cw Div 2, Cw Div 3, P_PAN + 16);
      PanBlob(Cx + Cw Div 3, Cy - 3, Cw Div 2, Cw Div 3 + 1, P_PAN + 16);
    End;
  { relief lointain }
  For X := 0 To PanW - 1 Do
  Begin
    Case Th Of
      TH_SEA : H := 6 + PanH(X, 11, 10);
      TH_SEWER, TH_CAVE : H := 64 + PanH(X, 5, 30);
      TH_CASTLE : H := 30 + PanH(X, 21, 24);
      TH_SNOW : H := 44 + PanH(X, 7, 34);
    Else
      H := 34 + PanH(X, 3, 26);
    End;
    If H < 2 Then H := 2;
    For Y := Hor - H To Hor - 1 Do
    Begin
      I := (Y - (Hor - H)) * 7 Div (H + 1);
      If (Th = TH_SNOW) And (Y - (Hor - H) < 8) Then PanPut(X, Y, P_PAN + 25) Else PanPut(X, Y, P_PAN + I);
    End;
    { relief proche }
    Case Th Of
      TH_SEA : H2 := 0;
      TH_SEWER : H2 := 30 + ((X Div 40) Mod 3) * 10;
      TH_CAVE : H2 := 20 + PanH(X, 13, 14);
    Else
      H2 := 14 + PanH(X, 17, 10);
    End;
    For Y := Hor - H2 To Hor - 1 Do PanPut(X, Y, P_PAN + 8 + (Y - (Hor - H2)) * 7 Div (H2 + 1));
  End;
  { elements propres a l'ambiance }
  Case Th Of
    TH_SEA :
      Begin
        For X := 0 To PanW - 1 Do
          For Y := Hor - 7 To Hor - 1 Do
            If ((X + Y * 5) Mod 23) = 0 Then PanPut(X, Y, P_PAN + 25) Else PanPut(X, Y, P_PAN + 26 + Ord(Y > Hor - 4));
        { iles a palmiers }
        For I := 0 To 5 Do
        Begin
          Cx := 150 + I * 330;
          PanBlob(Cx, Hor - 7, 34, 8, P_PAN + 12);
          PanCol(Cx, Hor - 30, Hor - 12, P_PAN + 31);
          PanBlob(Cx, Hor - 31, 10, 3, P_PAN + 21);
        End;
      End;
    TH_SEWER :
      For I := 0 To 31 Do
      Begin
        { tuyaux et vannes }
        Cx := I * 64 + 10;
        PanRect(Cx, 10, Cx + 6, Hor - 1, P_PAN + 30 + (I And 1));
        PanRect(Cx - 2, 40 + (I * 13) Mod 30, Cx + 30, 46 + (I * 13) Mod 30, P_PAN + 30);
        PanPut(Cx + 3, 30, P_PAN + 24);
      End;
    TH_CASTLE :
      For I := 0 To 7 Do
      Begin
        Cx := 60 + I * 256;
        PanRect(Cx, Hor - 70, Cx + 60, Hor - 1, P_PAN + 13);
        PanRect(Cx - 12, Hor - 90, Cx + 4, Hor - 1, P_PAN + 14);
        PanRect(Cx + 56, Hor - 90, Cx + 72, Hor - 1, P_PAN + 14);
        For X := 0 To 3 Do PanRect(Cx - 12 + X * 6, Hor - 95, Cx - 9 + X * 6, Hor - 90, P_PAN + 14);
        For X := 0 To 3 Do PanRect(Cx + 56 + X * 6, Hor - 95, Cx + 59 + X * 6, Hor - 90, P_PAN + 14);
        PanRect(Cx + 24, Hor - 40, Cx + 36, Hor - 20, P_PAN + 24);
        PanRect(Cx - 6, Hor - 80, Cx - 3, Hor - 74, P_PAN + 24);
        PanRect(Cx + 62, Hor - 80, Cx + 65, Hor - 74, P_PAN + 24);
      End;
    TH_CAVE :
      For X := 0 To PanW - 1 Do
      Begin
        { stalactites }
        H := 8 + PanH(X * 3, 29, 14) + Ord((X Mod 37) < 4) * 16;
        PanCol(X, 0, H, P_PAN + 8 + 3);
        If (Hash(X, 9, 9) And 63) = 0 Then PanBlob(X, Hor - 30 - (X Mod 20), 2, 6, P_PAN + 24);
      End;
    TH_SNOW :
      For I := 0 To 40 Do
      Begin
        Cx := Hash(I, 6, 6) Mod PanW;
        For Y := 0 To 14 Do PanRect(Cx - Y Div 2, Hor - 30 + Y, Cx + Y Div 2, Hor - 30 + Y, P_PAN + 21 + Ord(Y > 10));
      End;
  Else
    Begin
      { arbres sur les collines }
      For I := 0 To 60 Do
      Begin
        Cx := Hash(I, 7, Th) Mod PanW;
        Cy := Hor - 14 - PanH(Cx, 17, 10) + 2;
        PanCol(Cx, Cy, Cy + 6, P_PAN + 31);
        PanBlob(Cx, Cy - 2, 4, 5, P_PAN + 20 + (I And 1));
      End;
      { la Grande Pompe au loin (station de pompage de Lorenzo) }
      Cx := 1000;
      PanRect(Cx - 30, Hor - 56, Cx + 30, Hor - 20, P_PAN + 30);
      PanRect(Cx - 36, Hor - 62, Cx + 36, Hor - 56, P_PAN + 28);
      PanRect(Cx - 4, Hor - 90, Cx + 4, Hor - 62, P_PAN + 31);
      PanRect(Cx - 10, Hor - 96, Cx + 10, Hor - 90, P_PAN + 31);
      PanRect(Cx - 20, Hor - 46, Cx - 12, Hor - 38, P_PAN + 24);
      PanRect(Cx + 12, Hor - 46, Cx + 20, Hor - 38, P_PAN + 24);
    End;
  End;
End;

{ plan du circuit (96 x 96) }
Procedure BuildMini;
Var X, Y, T, C, Tx, Ty, Ofs, Sz : LongInt;
Begin
  If IsArena <> 0 Then
  Begin
    Ofs := 32; Sz := 192;
  End
  Else
  Begin
    Ofs := 0; Sz := 256;
  End;
  For Y := 0 To 95 Do
    For X := 0 To 95 Do
    Begin
      Tx := Ofs + X * Sz Div 96; Ty := Ofs + Y * Sz Div 96;
      T := MapAt(Tx, Ty);
      Case T Of
        M_ROAD, M_ROAD2, M_ICE, M_BOOST, M_MUD : C := C_LGRAY;
        M_START : C := C_WHITE;
        M_JUMP : C := C_HUDY;
        M_EDGE, M_EDGE2 : C := C_GRAY;
        M_WALL : C := C_DGRAY;
      Else
        C := C_TRANS;
      End;
      Mini[Y * 96 + X] := C;
    End;
End;
