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
  savon chacun dans une arene ; chaque coup en creve une ; au bout de
  3 minutes, le kart qui a le plus de bulles gagne), et Course en reseau
  (voir plus bas).

  Course en reseau (demande 231)
  ------------------------------
  Partie -> Jouer en reseau (ou "En reseau" au titre) : de 2 a 8 joueurs
  par le Serveur de jeux (GAMESRV, TCP 7700) et GAMENET.DLL. Une boite
  grise choisit le pilote et, pour l'hote, le circuit, le nombre de tours
  (1 a 9), la cylindree, le nombre de places du salon et si les places
  vides sont prises par des pilotes de l'ordinateur ; puis la boite
  "Jouer en ligne" de GAMENET (GnLobbyEx : serveur, compte, liste des
  salons ouverts, Partie rapide, Nouveau salon, Rejoindre). Le salon
  porte le nom du circuit ("Prairie du Robinet I 3t 100cc").
  Salle d'attente (SC_NETWAIT) : places, pilotes, "pret", puis depart
  synchronise par l'hote (compte a rebours de 3 s).
  Autorite : le poste de l'hote simule toute la course (meme code que la
  course libre : karts, IA, objets, blocs, collisions, tours, places) ;
  le serveur ne fait que relayer. Les invites envoient une commande par
  pas (avec les 3 precedentes : une perte se rattrape) ; l'hote les
  applique dans l'ordre et envoie a chacun, tous les 2 pas (3 au-dela de
  4 invites), l'etat de la course : son kart complet, les autres karts,
  blocs et pieces, bruitages, objets lances. L'invite prevoit son propre
  kart (KartStep sans objet lance) et le recale sur l'etat recu en
  rejouant ses commandes pas encore appliquees ; les autres karts sont
  interpoles entre deux etats. Classement final commun (celui de l'hote),
  resultat envoye au serveur (GnResult : gagne si meilleur des joueurs).
  Un joueur qui part : l'ordinateur prend son kart ; l'hote qui part :
  la course s'arrete chez les autres (message). Pas de pause en reseau ;
  T : message aux joueurs (GnChat) ; Echap : quitter. Detail des paquets
  dans la partie PM (NetStart, HostSendS, GuestGotS).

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

  Parametres : /SEED:n /NOSOUND /DEMO /VITE:n /CIRCUIT:n /NOINI /AUTO
  (course en reseau : l'ordinateur conduit le kart du joueur, essais) /TEST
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
  BattleLen = 6000;                          { bataille : 3 minutes (pas de 30 ms) }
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
    StX, StY, StN, RevD, RevN : LongInt;                     { IA : kart qui n'avance plus }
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
  GpRetry : LongInt;                       { 1 : course a refaire, 2 : coupe perdue }
  GpTot : Array[0..NPil - 1] Of LongInt;
  Order : Array[0..MaxK - 1] Of LongInt; { karts tries par place }
  RLaps : LongInt;                       { tours de la course (5 ; en reseau : choix de l'hote) }
  { course en reseau (Serveur de jeux) : NetRole 0 seul, 1 hote (il simule
    toute la course), 2 invite (il affiche l'etat recu de l'hote) }
  NetRole, NetFinT, NoEnt, NetRef, AutoDrv : LongInt;
  KHum : Array[0..MaxK - 1] Of LongInt;   { 1 : kart d'un joueur humain }
  KName : Array[0..MaxK - 1] Of String[16];
  ObK0 : Array[0..MaxObj - 1] Of Byte;   { sorte d'origine des objets fixes }
  { bruitages a transmettre (hote) : sorte (64 + n : vibration), kart }
  NetEvN : LongInt;
  NetEvS, NetEvW : Array[0..15] Of LongInt;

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
Procedure NetEvAdd(N, Who : LongInt);
Begin
  If NetEvN < 16 Then
  Begin
    NetEvS[NetEvN] := N; NetEvW[NetEvN] := Who;
    Inc(NetEvN);
  End;
End;

Procedure Snd(N, Who : LongInt);
Begin
  If (SimMode = 0) And (Who <> MaxK) Then
  Begin
    SndHook(N, Who);
    { hote en reseau : les autres postes entendront aussi ce bruitage }
    If NetRole = 1 Then NetEvAdd(N, Who);
  End;
End;

Procedure Rumble(N, Who : LongInt);
Begin
  If (SimMode = 0) And (Who = R.Me) Then RumbleHook(N);
  If (SimMode = 0) And (NetRole = 1) And (Who >= 0) And (Who < MaxK) And (Who <> R.Me) Then
    If KHum[Who] <> 0 Then NetEvAdd(64 + N, Who);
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
  If NoEnt <> 0 Then Exit;                   { invite : prevision de son kart, sans objet lance }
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
      { arene : retour au dernier endroit sur, dos au trou }
      X := SafeX; Y := SafeY;
      A := (A + 512) And 1023;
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
            If (GhostTaken[J] = 0) And (K[I].Z < 6 * QU) Then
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
        If (D2 < 36) And (K[I].Z = 0) Then KartHit(I, 1, False);
      OB_MOLE :
        If (D2 < 81) And (K[I].Z < 4 * QU) Then
        Begin
          If K[I].Star > 0 Then
          Begin
            If I <> MaxK Then
            Begin
              Ob[J].T := -60;
              Snd(SND_BUMP, I);
            End;
          End
          Else If Ob[J].T >= 0 Then KartHit(I, 1, False);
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
              { choc franc : la vitesse tombe ; sinon le kart glisse le long }
              If AbsI(K[I].V) > 150 Then K[I].V := K[I].V Div 2;
              D := Atan2I(Dx, Dy);
              If AbsI(ADiff(K[I].MA, (D + 256) And 1023)) < AbsI(ADiff(K[I].MA, (D - 256) And 1023)) Then
                K[I].MA := (D + 256) And 1023
              Else K[I].MA := (D - 256) And 1023;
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
            { bataille : un kart tombe pendant qu'il tournait sur lui-meme
              avec sa derniere bulle crevee est elimine en revenant }
            If (R.Mode = GM_BATTLE) And (Bubbles <= 0) Then St := KS_OUT;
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
    { a l'arret, le kart tourne quand meme un peu si on accelere ou recule }
    If ((Ip And (IB_ACC Or IB_BRAKE)) <> 0) And (F < 320) Then F := 320;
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

{ IA coincee : presque arretee, ou immobile contre un obstacle depuis
  une seconde (la vitesse seule ne suffit pas : un kart qui pousse un
  arbre garde de la vitesse sans avancer) }
Function AiStuck(I, Lim : LongInt) : Boolean;
Begin
  AiStuck := False;
  With K[I] Do
  Begin
    If (St <> KS_RUN) Or (R.St <> RS_RUN) Or (AiRev <> 0) Then
    Begin
      StuckT := 0; StN := 0; StX := X; StY := Y;
      Exit;
    End;
    If V < 60 Then Inc(StuckT) Else StuckT := 0;
    Inc(StN);
    If StN >= 34 Then
    Begin
      If AbsI(X - StX) + AbsI(Y - StY) < 4 * QU Then StuckT := Lim + 1;
      StN := 0; StX := X; StY := Y;
    End;
    If StuckT > Lim Then
    Begin
      StuckT := 0; StN := 0; StX := X; StY := Y;
      AiStuck := True;
    End;
  End;
End;

{ degager un kart coince : marche arriere en braquant, puis (s'il est
  encore coince) marche avant en braquant du meme cote, et ainsi de
  suite ; le nez tourne toujours dans le sens RevD }
Procedure AiUnstick(I, Lim, Len, D : LongInt; Var B : LongInt);
Begin
  With K[I] Do
  Begin
    If AiStuck(I, Lim) Then
    Begin
      Inc(RevN);
      If D >= 0 Then RevD := 1 Else RevD := -1;
      If Odd(RevN) Then AiRev := Len Else AiRev := -Len;
    End;
    If AiRev > 0 Then
    Begin
      Dec(AiRev);
      If RevD > 0 Then B := IB_BRAKE Or IB_L Else B := IB_BRAKE Or IB_R;
    End
    Else If AiRev < 0 Then
    Begin
      Inc(AiRev);
      If RevD > 0 Then B := IB_ACC Or IB_R Else B := IB_ACC Or IB_L;
    End;
  End;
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
  AiUnstick(I, 45, 28, D, B);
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
    { obstacle devant : cote libre, sinon garder le sens du virage deja
      commence (sans quoi le kart hesite et va tout droit dans le trou) }
    If (Cl = 0) And (Cr <> 0) Then B := B Or IB_L
    Else If (Cr = 0) And (Cl <> 0) Then B := B Or IB_R
    Else If (K[I].PrevInp And IB_L) <> 0 Then B := B Or IB_L
    Else If (K[I].PrevInp And IB_R) <> 0 Then B := B Or IB_R
    Else If Df < 0 Then B := B Or IB_L
    Else B := B Or IB_R;
    If Cc > 1 Then
    Begin
      B := B And Not IB_ACC;
      If K[I].V > 250 Then B := B Or IB_BRAKE;
    End
    Else If K[I].V > 450 Then B := B And Not IB_ACC;
  End
  Else If Df > 8 Then B := B Or IB_R
  Else If Df < -8 Then B := B Or IB_L;
  If (B And (IB_L Or IB_R)) = 0 Then
  Begin
    If Cl <> 0 Then B := B Or IB_R Else If Cr <> 0 Then B := B Or IB_L;
  End;
  AiUnstick(I, 40, 30, Df, B);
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

{ ecart (de -6 a +24 points) au point de la ligne centrale le plus proche
  du kart I autour de son dernier point, 1000 s'il est a plus de la
  demi-largeur + 24 texels }
Function LocalSeg(I : LongInt) : LongInt;
Var J, S, Dx, Dy, D2, Best, BJ, Lim : LongInt;
Begin
  Best := MaxLongInt; BJ := 1000;
  For J := -6 To 24 Do
  Begin
    S := (K[I].LastSeg + J + NSeg) Mod NSeg;
    Dx := (K[I].X - SX[S]) Div QU; Dy := (K[I].Y - SY[S]) Div QU;
    If (AbsI(Dx) > 2000) Or (AbsI(Dy) > 2000) Then Continue;
    D2 := Dx * Dx + Dy * Dy;
    If D2 < Best Then
    Begin
      Best := D2; BJ := J;
    End;
  End;
  Lim := TrW Div 2 + 24;
  If Best > Lim * Lim Then BJ := 1000;
  LocalSeg := BJ;
End;

Procedure Progress(I : LongInt);
Var S, D, L : LongInt;
Begin
  With K[I] Do
  Begin
    If (St = KS_FALL) Or (St = KS_LIFT) Then Exit;
    S := SegOfXY(X, Y);
    If S >= 0 Then D := SegDiff(S, LastSeg) Else D := 1000;
    { la case donne un point trop loin (une autre partie du circuit passe
      tout pres, ou on est hors de la zone connue) : point le plus proche
      parmi ceux qui entourent le dernier point connu }
    If AbsI(D) > 24 Then
    Begin
      D := LocalSeg(I);
      If D <> 1000 Then S := (LastSeg + D + NSeg) Mod NSeg;
    End;
    If AbsI(D) <= 24 Then
    Begin
      Prog := Prog + D; LastSeg := S; Lost := 0;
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
      If (L > RLaps) And (Fin = 0) Then
      Begin
        Inc(R.FinN);
        Fin := R.FinN; FinT := R.T;
        If I = R.Me Then
        Begin
          Snd(SND_FINISH, I);
          Rumble(RB_WIN, I);
        End;
      End
      Else If (I = R.Me) And (L = RLaps) Then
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

{ kart I a la place Slot de la grille de depart }
Procedure PlaceKart(I, Slot : LongInt);
Begin
  With K[I] Do
  Begin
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
  End;
End;

{ met les karts sur la grille et commence la course }
Procedure RaceStart(Mode, Trk, CC, Pil : LongInt);
Var I, J, Slot, P, T : LongInt; Used : Array[0..NPil - 1] Of LongInt; Slots : Array[0..MaxK - 1] Of LongInt;
Begin
  FillChar(R, SizeOf(R), 0);
  R.Mode := Mode; R.Trk := Trk; R.CC := CC;
  R.Seed := 12345 + Trk * 7919 + GpRace * 131 + Pil * 17;
  RLaps := NLaps; NetFinT := 0;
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
      PlaceKart(I, Slots[I]);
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
  { elastique des adversaires (en reseau : par rapport au premier des
    joueurs) }
  F := K[R.Me].Prog;
  If NetRole <> 0 Then
    For I := 0 To N - 1 Do
      If (KHum[I] <> 0) And (K[I].Prog > F) Then F := K[I].Prog;
  NetRef := F;
  For I := 0 To N - 1 Do
    If (K[I].Ai <> 0) And (I <> R.Me) And (IsArena = 0) Then
    Begin
      J := K[I].Prog - NetRef;
      F := K[I].Skill;
      If J > 40 Then F := F - MinI(10, (J - 40) Div 10)
      Else If J < -30 Then F := F + MinI(12, (-J - 30) Div 8);
      K[I].AiF := F;
    End;
  If (R.St = RS_RUN) And (IsArena = 0) And (NetRole = 0) And (K[R.Me].Fin > 0) Then
  Begin
    R.St := RS_END; R.EndT := 0;
  End;
  { en reseau : la course finit quand tous les joueurs sont arrives, ou
    30 secondes apres l'arrivee du premier }
  If (R.St = RS_RUN) And (IsArena = 0) And (NetRole <> 0) Then
  Begin
    J := 0; F := 0;
    For I := 0 To N - 1 Do
      If KHum[I] <> 0 Then
      Begin
        If K[I].Fin > 0 Then Inc(F) Else Inc(J);
      End;
    If F > 0 Then Inc(NetFinT);
    If ((F > 0) And (J = 0)) Or (NetFinT > 1000) Or ((F + J = 0) And (K[R.Me].Fin > 0)) Then
    Begin
      R.St := RS_END; R.EndT := 0;
    End;
  End;
  { bataille : au bout de 3 minutes, le kart qui a le plus de bulles gagne }
  If (R.St = RS_RUN) And (IsArena <> 0) And (R.T - 150 >= BattleLen) Then
  Begin
    R.St := RS_END; R.EndT := 0;
    If K[R.Me].Place = 1 Then Snd(SND_WIN, -1) Else Snd(SND_LOSE, -1);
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
  MiniMap : Array[0..95 * 96 + 95] Of Byte;    { plan du circuit }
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
  TexSet(M_ROAD, TC(2), Mix(TC(2), TC(3), 1, 2), Mix(TC(2), $FFFFFF, 1, 6), TC(3));
  TexSet(M_ROAD2, TC(2), Mix(TC(2), TC(3), 1, 2), Mix(TC(2), $FFFFFF, 1, 6), Mix(TC(3), 0, 1, 4));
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
  TexSet(M_OFF, TC(4), Mix(TC(4), TC(5), 1, 2), Mix(TC(4), $FFFFFF, 1, 5), TC(5));
  TexSet(M_FAR, Mix(TC(4), TC(5), 1, 3), Mix(TC(4), TC(5), 2, 3), TC(4), TC(5));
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
      PanRect(Cx - 30, Hor - 56, Cx + 30, Hor - 1, P_PAN + 30);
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
      MiniMap[Y * 96 + X] := C;
    End;
End;

{ ---- dessins en lettres (meme palette que Lorenzo) ---- }

Const
  { dessins (lettres de la palette de Lorenzo ; chiffres : couleurs de l'ambiance, voir ThemeArt) }
  A_MOLE0 = 0;
  A_MOLE1 = 1;
  A_BIRD0 = 2;
  A_BIRD1 = 3;
  A_CLOUD0 = 4;
  A_CLOUD1 = 5;
  A_STAR0 = 6;
  A_COIN0 = 7;
  A_COIN1 = 8;
  A_BOLT0 = 9;
  A_BOLT1 = 10;
  A_PUFF = 11;
  A_RAT0 = 12;
  A_WREN0 = 13;
  A_WREN1 = 14;
  A_BOX0 = 15;
  A_BOX1 = 16;
  A_NUT = 17;
  A_OIL = 18;
  A_PIPE = 19;
  A_TREE = 20;
  A_PINE = 21;
  A_BUSH = 22;
  A_ROCK = 23;
  A_SNOWM = 24;
  A_TORCH0 = 25;
  A_TORCH1 = 26;
  A_CRYST = 27;
  A_PALM = 28;
  A_LAMP = 29;
  A_SIGN = 30;
  A_PUMPST = 31;
  A_PUMP = 32;
  A_SPRING = 33;
  A_ZAP = 34;
  A_COINS = 35;
  A_BUBBLE = 36;
  A_BOOM = 37;
  A_SPARK = 38;
  A_FLAG = 39;
  A_WRENR = 40;
  NArt = 41;
  ArtS : Array[0..40] Of LongInt = (0, 14, 28, 40, 52, 68, 84, 100, 110, 120, 128, 136, 144, 154, 164, 174, 190, 206,
    216, 223, 241, 263, 283, 292, 301, 319, 339, 359, 372, 390, 410, 426, 443, 459, 472, 486, 498, 506, 521, 524,
    536);
  ArtW : Array[0..40] Of LongInt = (16, 16, 18, 18, 24, 24, 16, 8, 8, 8, 8, 12, 16, 10, 10, 16, 16, 10, 18, 14, 18,
    18, 18, 16, 12, 8, 8, 12, 20, 8, 24, 24, 16, 14, 12, 12, 8, 16, 3, 12, 10);
  ArtH : Array[0..40] Of LongInt = (14, 14, 12, 12, 16, 16, 16, 10, 10, 8, 8, 8, 10, 10, 10, 16, 16, 10, 7, 18, 22,
    20, 9, 9, 18, 20, 20, 13, 18, 20, 16, 17, 16, 13, 14, 12, 8, 15, 3, 12, 10);
  ArtR : Array[0..545] Of String[24] = (
    '.....kkkkkk.....', '....kYYYYYYk....', '...kYYYwwYYYk...', '...kDDDDDDDDk...', '..kaaaaaaaaaak..',
    '.kaaakaaaakaaak.', '.kaakwkaakwkaak.', 'kaaaaaappaaaaaak', 'kaaaaapppppaaaak', 'kAaaaaappaaaaaAk',
    'kAAaaaaaaaaaaAAk', '.kAAAAAAAAAAAAk.', 'kwkwk......kwkwk', '.kkk........kkk.', '.....kkkkkk.....',
    '....kYYYYYYk....', '...kYYYwwYYYk...', '...kDDDDDDDDk...', '..kaaaaaaaaaak..', '.kaaakaaaakaaak.',
    '.kaakwkaakwkaak.', 'kaaaaaappaaaaaak', 'kaaaaapppppaaaak', 'kAaaaaappaaaaaAk', 'kAAaaaaaaaaaaAAk',
    '.kAAAAAAAAAAAAk.', '..kwkwk..kwkwk..', '...kkk....kkk...', 'kk..............kk', 'kBkk..........kkBk',
    '.kBBkk......kkBBk.', '..kBBBkk..kkBBBk..', '...kBBBBkkBBBBk...', '..kkBBBBBBBBBBk...', '.kwkBBBBBBBBBBBk..',
    'fkwwBBBBBBBBBBBBkk', '.kkwwwBBBBBBBkkBBk', '...kkkkBBBBkk..kk.', '.......kkkk.......', '..................',
    '..................', '..................', '..................', '..................', '....kkkkkkkkkk....',
    '..kkBBBBBBBBBBk...', '.kwkBBBBBBBBBBBk..', 'fkwwBBBBBBBBBBBBkk', '.kkwwwBBBBBBBkkBBk', '...kBBBkkkkBBBk.k.',
    '..kBBkk....kkBBk..', '.kkk..........kkk.', '........kkkkk...........', '......kkQQQQQkk..kkkk...',
    '....kkQQQQQQQQQkkQQQQk..', '...kQQQQQQQQQQQQQQQQQQk.', '..kQQQQQQQQQQQQQQQQQQQQk', '.kQQQkkkQQQQQQkkkQQQQQQk',
    'kQQQQkwkkQQQQkkwkQQQQQQk', 'kQQQQkkkkQQQQkkkkQQQQQk.', 'kQQQQQQQQQQQQQQQQQQQQQk.', 'kQQQQQQQkkkkkkQQQQQQQQk.',
    '.kQQQQQkQQQQQQkQQQQQQk..', '..kkQQQQQQQQQQQQQQkkk...', '....kkkkQQQQQQkkkk......', '........kkkkkk..........',
    '........................', '........................', '........kkkkk...........', '......kkQQQQQkk..kkkk...',
    '....kkQQQQQQQQQkkQQQQk..', '...kQQQQQQQQQQQQQQQQQQk.', '..kQQQQQQQQQQQQQQQQQQQQk', '.kQQQkkkkQQQQkkkkQQQQQQk',
    'kQQQQkwkkQQQQkwkkQQQQQQk', 'kQQQQQkkQQQQQQkkQQQQQQk.', 'kQQQQQQQQQQQQQQQQQQQQQk.', 'kQQQQQQQQkkkkQQQQQQQQQk.',
    '.kQQQQQQkQQQQkQQQQQQQk..', '..kkQQQQQQQQQQQQQQkkk...', '....kkkkQQYQQQkkkk......', '........kkYkkk..........',
    '.........Y..............', '........................', '.......kk.......', '......kYYk......',
    '......kYYk......', '.....kYwwYk.....', 'kkkkkkYwwYkkkkkk', 'kYYYYYYwwYYYYYYk', '.kYYYYwwwwYYYYk.',
    '..kYYwwwwwwYYk..', '...kYYwwwwYYk...', '...kYYYwwYYYk...', '..kYYYYYYYYYYk..', '..kYYYkkkkYYYk..',
    '.kYYYk....kYYYk.', '.kYYk......kYYk.', 'kYkk........kkYk', 'kk............kk', '..kkkk..', '.kdYYdk.',
    'kdYwYDdk', 'kdYwdDdk', 'kdYwdDdk', 'kdYwdDdk', 'kdYYdDdk', 'kdYddDdk', '.kdDDdk.', '..kkkk..', '...kk...',
    '..kdYk..', '..kYwk..', '..kYdk..', '..kYdk..', '..kYdk..', '..kYdk..', '..kYdk..', '..kdDk..', '...kk...',
    '..kkkk..', '.kfffFk.', 'kffrrfFk', 'kfrKKrfk', 'kfrKKrfk', 'kffrrffk', '.kRffRk.', '..kkkk..', '..kkkk..',
    '.kFfffk.', 'kFfrrffk', 'kfrKKrfk', 'kfrKKrfk', 'kffrrfFk', '.kRffRk.', '..kkkk..', '...kk..kk...',
    '..kwwkkwwk..', '.kwwwwwlwwk.', 'kwwlwwwwwwwk', 'kwwwwwwwlwk.', '.kwwlwwwwwk.', '..kkwwwwkk..', '....kkkk....',
    '..........kk....', '.........kTTk...', 'pp......kTpTkk..', '.kp.kkkkTTTTTkk.', '..kkTTTTTTTTwkTk',
    '..kTTTTTTTTTTTTk', '..kTmTTTTTmTTkpk', '...kmmmmmmmmmk..', '...kk.kk.kk.kk..', '................', '.kkk......',
    'klllk.....', 'kl.wlk....', 'klwllk....', '.kllmlk...', '...kmmlk..', '....kmmlk.', '.....kmmlk', '......kmMk',
    '.......kk.', '......kkk.', '.....kwllk', '....kl.llk', '....kllwlk', '...klmllk.', '..klmmk...', '.klmmk....',
    'klmmk.....', 'kMmk......', '.kk.......', '.kkkkkkkkkkkkkk.', 'kYYYYYYYYYYYYYYk', 'kYddddddddddddDk',
    'kYdkdddddddddkDk', 'kYddddkkkkddddDk', 'kYdddkwwwwkdddDk', 'kYddkwkkkkwkddDk', 'kYddkwkddkwkddDk',
    'kYddkwkddkwkddDk', 'kYddkwkkkkwkddDk', 'kYdddkwwwwkdddDk', 'kYddddkkkkddddDk', 'kYdkdddddddddkDk',
    'kYddddddddddddDk', 'kDDDDDDDDDDDDDDk', '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.', 'kYYYYYYYYYYYYYYk',
    'kYddddddddddddDk', 'kYdkdddddddddkDk', 'kYdddddkkdddddDk', 'kYddddkwwkddddDk', 'kYddddkwwkddddDk',
    'kYddddkwwkddddDk', 'kYddddkwwkddddDk', 'kYddddkwwkddddDk', 'kYddddkwwkddddDk', 'kYdddddkkdddddDk',
    'kYdkdddddddddkDk', 'kYddddddddddddDk', 'kDDDDDDDDDDDDDDk', '.kkkkkkkkkkkkkk.', '...kkkk...', '..klllgk..',
    '.kllgggmk.', 'klgkkkkgmk', 'klgk..kgmk', 'klgk..kgmk', 'kmgkkkkgMk', '.kmgggmMk.', '..kmMMMk..', '...kkkk...',
    '....kkkkkkkkk.....', '..kkBBBBBBBBBkk...', '.kBBB8BBBBBBBBBkk.', 'kBBBBB88BBBBBBBBBk', 'kBBBBBBBBBB8BBBBBk',
    '.kkBBBBBBBBBBBBkk.', '...kkkkkkkkkkkk...', 'kkkkkkkkkkkkkk', 'klllgggggmmmMk', 'kllggggggmmmMk',
    'klllgggggmmmMk', 'kkkkkkkkkkkkkk', '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.',
    '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.', '.kllggggmmmMk.',
    '.kllggggmmmMk.', '.kllggggmmmMk.', '.kkkkkkkkkkkk.', '......kkkkk.......', '....kk00000kk.....',
    '...k000000000k....', '..k00000000110k...', '.k0000000001110k..', '.k0000000000110k..', 'k000000000000110k.',
    'k0000000000001110k', 'k0000000000000110k', 'k1000000000001111k', 'k1100000000011111k', '.k11100000111111k.',
    '.k11111111111111k.', '..k111111111111k..', '...kk11111111kk...', '.....kkk22kkk.....', '.......k22k.......',
    '.......k22k.......', '.......k22k.......', '.......k22k.......', '......k2222k......', '.....kkkkkkkk.....',
    '........kk........', '.......k00k.......', '......k0001k......', '.....k000011k.....', '......k0011k......',
    '.....k0000111k....', '....k000001111k...', '.....kk00111kk....', '....k00000011k....', '...k0000000111k...',
    '..k000000001111k..', '...kk000001111kk..', '..k0000000001111k.', '.k00000000001111k.', 'kk000000000011111k',
    '.kkkkkkk22kkkkkkk.', '.......k22k.......', '.......k22k.......', '......k2222k......', '......kkkkkk......',
    '....kkkk..kkkk....', '..kk0000kk0000kk..', '.k00000000000010k.', 'k0000000000000110k', 'k0000000000001110k',
    'k1000000000011111k', 'k1110000001111111k', '.k111111111111111k', '..kkkkkkkkkkkkkkk.', '.....kkkkkk.....',
    '...kkWWlWWWkk...', '..kWlWWWWWWWPk..', '.kWWWWWWWWWPPPk.', 'kWWWWWWWWWWPPPPk', 'kPWWWWWWWWPPPPPk',
    'kPPPWWWWWPPPPPMk', '.kPPPPPPPPPPPMk.', '..kkkkkkkkkkkk..', '....kkkk....', '...kBBBBk...', '...kBBBBk...',
    '..kkkkkkkk..', '...kwwwwk...', '..kwkwwkwk..', '..kwwwwfwk..', '..kwwwwwwk..', '...kwrrwk...', '.kkwwwwwwkk.',
    '.kwwwkwwww9k', 'kwwwwwwwww9k', 'kwwwwkwww99k', 'kwwwwwwww99k', 'k9wwwkwww99k', '.k99wwww99k.', '..kk9999kk..',
    '....kkkk....', '...kk...', '..k34k..', '.k3443k.', '.k3443k.', 'k334433k', 'k344443k', '.k3443k.', 'kkkkkkkk',
    'kmMMMMmk', '.kmMMmk.', '..kMMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..',
    '..kmMk..', '.kmMMmk.', '.kkkkkk.', '....kk..', '...k34k.', '..k3443k', '.k3443k.', '.k34443k', 'k344443k',
    '.k3443k.', 'kkkkkkkk', 'kmMMMMmk', '.kmMMmk.', '..kMMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..',
    '..kmMk..', '..kmMk..', '..kmMk..', '.kmMMmk.', '.kkkkkk.', '.....kk.....', '....k55k....', '....k556k...',
    '...k5556k...', '..kk5556kk..', '.k5k5566k6k.', '.k55k566k66k', 'k555k566k66k', 'k555k566k66k', 'k5556566566k',
    'k5556666666k', '.k556666666k', '..kkkkkkkkk.', '....kkk....kkk......', '..kk000k..k000kk....',
    '.k00000k.k000000k...', 'k0000k00k0000k000k..', 'k00kk.k0000kk.kk00k.', '.kk...k000000k..kkk.',
    '.....k00k22k00k.....', '....k0kk.k2kkk0k....', '....kk...k2k..kk....', '.........k22k.......',
    '..........k2k.......', '..........k22k......', '...........k2k......', '...........k22k.....',
    '...........k22k.....', '...........k22k.....', '..........k2222k....', '..........kkkkkk....', '.kkkkkk.',
    'km7777mk', 'k777777k', 'km7777mk', '.kkkkkk.', '..kMMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..',
    '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '..kmMk..', '.kmmMMk.',
    'kkkkkkkk', 'kkkkkkkkkkkkkkkkkkkkkkkk', 'kccccccccccccccccccccccC', 'kcwwkwwwkwwkwkkwkwwwkwcC',
    'kcwkkwkwkwkwkwkwkkwkkwcC', 'kcwkkwkwkwwkkwwwkkwkkwcC', 'kcwkkwkwkwkwkwkwkwkkkwcC', 'kcwwkwwwkwkwkwkwkwwwkwcC',
    'kccccccccccccccccccccccC', 'kkkkkkkkkkkkkkkkkkkkkkkk', '..kmk..............kmk..', '..kmk..............kmk..',
    '..kmk..............kmk..', '..kmk..............kmk..', '..kmk..............kmk..', '..kmk..............kmk..',
    '.kkkkk............kkkkk.', '.........kkkk...........', '.........kmmk...........', '.........kmmk...........',
    '......kkkkkkkkkkk.......', '.....kRrrrrrrrrrrk......', '....kRrrrrrrrrrrrrk.....', '...kRrrrrrrrrrrrrrrk....',
    '..kkkkkkkkkkkkkkkkkkk...', '...kXXXXXXXXXXXXXXXk....', '...kXkkkXXXXXXkkkXXk....', '...kXkikXXXXXXkikXXk....',
    '...kXkkkXXXXXXkkkXXkkkkk', '...kXXXXXXkkkXXXXXXkgggg', '...kXXXXXXkekXXXXXXkkkkk', '...kXXXXXXkekXXXXXXk..km',
    '...kXXXXXXkekXXXXXXk..km', '..kkkkkkkkkkkkkkkkkkk.km', '.kkkkkkkk.......', '.kmmmmmmk.......',
    '.kkkkkkkk.......', '....kmk.........', '....kmk.........', '..kkkkkkk.......', '..klllllgk......',
    '..klllllgk......', '..klllllgk..kk..', '..klllllgkkkck..', '..klllllgcccck..', '..klllllgkkkk...',
    '..klllllgk......', '..klllllgk......', '.kkkkkkkkkk.....', '.kmmmmmmmmk.....', '...kkkkkkkk...',
    '..kllllllllk..', '...kkkkkkkk...', '....kmmmmk....', '...kllkkllk...', '....kmmmmk....', '...kllkkllk...',
    '....kmmmmk....', '...kllkkllk...', '....kmmmmk....', '..kkkkkkkkkk..', '.kRrrrrrrrrrk.', '.kkkkkkkkkkkk.',
    '.......kkkk.', '......kyyyk.', '.....kyyyk..', '....kyyyk...', '...kyyyk....', '..kyyyykkkk.', '.kyyyyyyyyk.',
    '.kkkkyyyyk..', '....kyyyk...', '...kyyyk....', '..kyyyk.....', '..kyyk......', '.kyyk.......', '.kkk........',
    '..kkkk......', '.kdYYdk.....', 'kdYwYDdk....', 'kdYwdDdkkk..', 'kdYwdDkdYYk.', 'kdYwdkdYwYDk', 'kdYYdkdYwdDk',
    '.kdDdkdYwdDk', '..kkkkdYwdDk', '.....kdYYdDk', '......kdDDk.', '.......kkk..', '..kkkk..', '.kiiwwk.',
    'kiiiiwwk', 'kiiiiiwk', 'kiiiiiik', 'kiiiiiik', '.kiiiik.', '..kkkk..', '....kk....kk....', '...kfk..kkfk....',
    '..kffkkkfffk.kk.', '..kfffffffffkfk.', '.kkffyyyyyfffk..', 'kfffyyywwyyyffk.', '.kffyywwwwyyfk..',
    '..kfyywwwwwyffkk', '.kffyywwwwyyfffk', 'kfffyyywwyyyfk..', '.kkffyyyyyyffk..', '...kffffyfffffk.',
    '..kfkkffffkkfk..', '..kk..kfk..kk...', '.......k........', '.k.', 'kwk', '.k.', 'kkkkkkkkkkkk', 'kwwkkwwkkwwk',
    'kwwkkwwkkwwk', 'kkkwwkkwwkkk', 'kkkwwkkwwkkk', 'kwwkkwwkkwwk', 'kwwkkwwkkwwk', 'kkkkkkkkkkkk', 'km..........',
    'km..........', 'km..........', 'km..........', '.kkk......', 'krrrk.....', 'kr.wrk....', 'krwrrk....',
    '.krrRrk...', '...kRRrk..', '....kRRrk.', '.....kRRrk', '......kRRk', '.......kk.');

{ ---- karts en volumes : chaque pilote est modele en petits cubes, puis
  dessine une fois pour toutes sous 16 angles (vue un peu plongeante) ---- }

Const
  VXN = 14; VYN = 20; VZN = 20;             { grille du modele : largeur, longueur, hauteur }
  KSW = 52; KSH = 54; KOX = 26; KOY = 44;   { image d'un kart, point du sol sous le centre }
  NSprMax = NArt + NPil * 16 + 4;
  SPixMax = 400000;

Var
  Vox : Array[0..VXN * VYN * VZN - 1] Of Byte;
  SPix : Array[0..SPixMax - 1] Of Byte;
  SprS, SprW, SprH, SprOY : Array[0..NSprMax - 1] Of LongInt;
  NSpr, SPixN : LongInt;
  ZB : Array[0..KSW * KSH - 1] Of LongInt;
  DarkC : Array[0..255] Of Byte;            { couleur assombrie (faces de cote) }
  SprReady : LongInt;

Procedure VSet(X, Y, Z : LongInt; C : Char);
Begin
  If (X >= 0) And (X < VXN) And (Y >= 0) And (Y < VYN) And (Z >= 0) And (Z < VZN) Then
    If C = '.' Then Vox[(Z * VYN + Y) * VXN + X] := 0
    Else Vox[(Z * VYN + Y) * VXN + X] := CMap[Ord(C)];
End;

Function VGet(X, Y, Z : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < VXN) And (Y >= 0) And (Y < VYN) And (Z >= 0) And (Z < VZN) Then
    VGet := Vox[(Z * VYN + Y) * VXN + X]
  Else VGet := 0;
End;

Procedure VBox(X1, Y1, Z1, X2, Y2, Z2 : LongInt; C : Char);
Var X, Y, Z : LongInt;
Begin
  For Z := Z1 To Z2 Do
    For Y := Y1 To Y2 Do
      For X := X1 To X2 Do VSet(X, Y, Z, C);
End;

{ boule (centre et rayon en demi-cubes) }
Procedure VBall(Cx2, Cy2, Cz2, R2 : LongInt; C : Char);
Var X, Y, Z, Dx, Dy, Dz : LongInt;
Begin
  For Z := 0 To VZN - 1 Do
    For Y := 0 To VYN - 1 Do
      For X := 0 To VXN - 1 Do
      Begin
        Dx := X * 2 + 1 - Cx2; Dy := Y * 2 + 1 - Cy2; Dz := Z * 2 + 1 - Cz2;
        If Dx * Dx + Dy * Dy + Dz * Dz <= R2 * R2 Then VSet(X, Y, Z, C);
      End;
End;

{ modele du kart et du pilote P }
Procedure BuildModel(P : LongInt);
Var Bd, Sh, St, Sk, Sh2 : Char;
    Hz : LongInt;
Begin
  FillChar(Vox, SizeOf(Vox), 0);
  Bd := PilBody[P + 1]; Sh := PilShade[P + 1]; St := PilSeat[P + 1];
  { roues }
  VBox(0, 1, 0, 2, 5, 3, 'B'); VBox(11, 1, 0, 13, 5, 3, 'B');
  VBox(0, 14, 0, 2, 17, 2, 'B'); VBox(11, 14, 0, 13, 17, 2, 'B');
  VBox(0, 3, 1, 0, 3, 2, 'g'); VBox(13, 3, 1, 13, 3, 2, 'g');
  VBox(0, 15, 1, 0, 16, 1, 'g'); VBox(13, 15, 1, 13, 16, 1, 'g');
  { caisse }
  VBox(3, 1, 1, 10, 18, 2, Bd);
  VBox(2, 6, 1, 11, 12, 3, Sh);
  VBox(2, 6, 3, 11, 12, 3, Bd);
  VBox(4, 14, 1, 9, 19, 3, Bd);
  VBox(5, 17, 3, 8, 19, 3, Sh);
  VBox(4, 19, 1, 9, 19, 1, 'k');
  VBox(2, 0, 1, 11, 0, 2, 'M');
  { moteur et pots }
  VBox(4, 1, 3, 9, 3, 5, 'm');
  VBox(5, 0, 4, 5, 1, 4, 'l'); VBox(8, 0, 4, 8, 1, 4, 'l');
  { siege et volant }
  VBox(4, 4, 3, 9, 6, 4, St);
  VBox(4, 4, 5, 9, 4, 9, St);
  VBox(6, 12, 4, 7, 13, 5, 'k');
  VBox(5, 13, 6, 8, 13, 7, 'k');
  { pilote : corps et bras }
  Sk := 's'; Sh2 := 'g';
  Case P Of
    1 : Begin Sk := 'z'; Sh2 := 'B'; End;
    2 : Begin Sk := 'a'; Sh2 := 'Y'; End;
    3 : Begin Sk := 'x'; Sh2 := 'n'; End;
    4 : Begin Sk := 'z'; Sh2 := 'u'; End;
    5 : Begin Sk := 'T'; Sh2 := 'v'; End;
    6 : Begin Sk := 's'; Sh2 := 'r'; End;
    7 : Begin Sk := 'w'; Sh2 := 'i'; End;
  End;
  VBox(4, 6, 4, 9, 10, 9, Sh2);
  If P = 0 Then
  Begin
    { Lorenzo : salopette ocre sur le chandail gris }
    VBox(4, 6, 4, 9, 10, 6, 'o');
    VBox(5, 10, 6, 5, 10, 9, 'o'); VBox(8, 10, 6, 8, 10, 9, 'o');
    VBox(5, 10, 8, 5, 10, 8, 'y'); VBox(8, 10, 8, 8, 10, 8, 'y');
  End;
  If P = 1 Then VBox(5, 10, 6, 8, 10, 9, 'r');   { gilet rouge du Grand Caiman }
  VBox(3, 8, 7, 3, 12, 8, Sh2); VBox(10, 8, 7, 10, 12, 8, Sh2);
  VBox(3, 13, 7, 3, 13, 7, Sk); VBox(10, 13, 7, 10, 13, 7, Sk);
  { tete }
  Hz := 25;
  Case P Of
    0 : Begin
          VBall(14, 18, Hz, 7, 's');
          VBox(3, 6, 13, 10, 12, 15, 'c');           { casquette sarcelle }
          VBox(4, 11, 13, 9, 14, 13, 'C');           { visiere }
          VBox(3, 6, 10, 3, 9, 12, 'h'); VBox(10, 6, 10, 10, 9, 12, 'h'); VBox(4, 6, 10, 9, 6, 12, 'h');
          VBox(6, 12, 11, 7, 12, 11, 'S');           { nez }
          VSet(5, 12, 12, 'k'); VSet(8, 12, 12, 'k');
        End;
    1 : Begin
          VBall(14, 18, Hz, 7, 'z');
          VBox(5, 12, 9, 8, 15, 11, 'z');             { museau }
          VBox(5, 15, 10, 8, 15, 10, 'w');
          VBox(4, 7, 14, 9, 11, 18, 'B');             { haut-de-forme }
          VBox(3, 6, 14, 10, 12, 14, 'B');
          VBox(4, 7, 15, 9, 11, 15, 'R');
          VSet(5, 12, 12, 'y'); VSet(8, 12, 12, 'y');
        End;
    2 : Begin
          VBall(14, 18, Hz, 7, 'a');
          VBox(6, 12, 10, 7, 13, 11, 'p');            { nez rose de taupe }
          VSet(5, 12, 12, 'k'); VSet(8, 12, 12, 'k');
          VBox(4, 7, 14, 9, 11, 14, 'A');
        End;
    3 : Begin
          VBall(14, 20, Hz - 2, 6, 'x');
          VBall(14, 10, 15, 8, 'J');                  { carapace }
          VBox(4, 5, 9, 9, 6, 12, 'Y');
          VSet(5, 12, 12, 'k'); VSet(8, 12, 12, 'k');
        End;
    4 : Begin
          VBall(14, 18, Hz, 7, 'z');
          VBox(5, 12, 9, 8, 17, 11, 'z');             { long museau }
          VBox(5, 17, 10, 8, 17, 10, 'w');
          VBox(4, 11, 13, 5, 12, 14, 'w'); VBox(8, 11, 13, 9, 12, 14, 'w');
          VSet(4, 12, 14, 'k'); VSet(9, 12, 14, 'k');
        End;
    5 : Begin
          VBall(14, 18, Hz, 6, 'T');
          VBox(6, 12, 10, 7, 14, 11, 'T'); VSet(6, 14, 11, 'p'); VSet(7, 14, 11, 'p');
          VBall(5, 18, 30, 4, 'p'); VBall(23, 18, 30, 4, 'p');   { oreilles }
          VSet(5, 12, 12, 'k'); VSet(8, 12, 12, 'k');
        End;
    6 : Begin
          VBall(14, 18, Hz, 7, 's');
          VBox(3, 6, 13, 10, 11, 15, 'm');            { casque }
          VBox(4, 11, 12, 9, 12, 13, 'i');            { lunettes }
          VBox(6, 12, 10, 7, 12, 10, 'S');
        End;
    7 : Begin
          VBall(14, 18, Hz + 1, 9, 'w');              { Cumulo : un nuage }
          VBall(8, 16, Hz + 4, 5, 'W'); VBall(20, 16, Hz + 4, 5, 'W');
          VBall(14, 14, Hz + 6, 5, 'w');
          VSet(5, 13, 12, 'k'); VSet(8, 13, 12, 'k'); VBox(6, 13, 10, 7, 13, 10, 'U');
        End;
  End;
End;

{ couleur assombrie la plus proche dans les lettres }
Procedure InitDark;
Var I, J, Best, BD, D, C, Rr, Gg, Bb : LongInt;
Begin
  For I := 0 To 255 Do DarkC[I] := I;
  For I := C_SPR To C_SPR + 51 Do
  Begin
    C := Mix(Pal[I], 0, 28, 100);
    Best := I; BD := $7FFFFFFF;
    For J := C_SPR To C_SPR + 51 Do
    Begin
      Rr := ((Pal[J] Shr 16) And 255) - ((C Shr 16) And 255);
      Gg := ((Pal[J] Shr 8) And 255) - ((C Shr 8) And 255);
      Bb := (Pal[J] And 255) - (C And 255);
      D := Rr * Rr * 3 + Gg * Gg * 4 + Bb * Bb * 2;
      If D < BD Then
      Begin
        BD := D; Best := J;
      End;
    End;
    DarkC[I] := Best;
  End;
End;

{ dessine le modele vu sous l'angle A (0..15) dans l'image Id }
Procedure RenderModel(Id, A : LongInt);
Var X, Y, Z, C, Cs, Sn, Sx, Sy, Dp, Px, Py, I, B, Lx, Ly, Vx, Vd : LongInt;
    Ex, Ez : LongInt;
Begin
  B := SPixN;
  SprS[Id] := B; SprW[Id] := KSW; SprH[Id] := KSH; SprOY[Id] := KSH - KOY;
  For I := 0 To KSW * KSH - 1 Do
  Begin
    SPix[B + I] := C_TRANS; ZB[I] := $7FFFFFFF;
  End;
  Cs := CosA(A * 64); Sn := SinA(A * 64);
  Ex := 3797; Ez := 1534;                    { cos et sin de 22 degres (x 4096) }
  For Z := 0 To VZN - 1 Do
    For Y := 0 To VYN - 1 Do
      For X := 0 To VXN - 1 Do
      Begin
        C := Vox[(Z * VYN + Y) * VXN + X];
        If C = 0 Then Continue;
        { cube cache de tous les cotes : rien a dessiner }
        If (VGet(X - 1, Y, Z) <> 0) And (VGet(X + 1, Y, Z) <> 0) And (VGet(X, Y - 1, Z) <> 0) And
           (VGet(X, Y + 1, Z) <> 0) And (VGet(X, Y, Z + 1) <> 0) And (VGet(X, Y, Z - 1) <> 0) Then Continue;
        If VGet(X, Y, Z + 1) <> 0 Then C := DarkC[C];
        Lx := X * 2 + 1 - VXN; Ly := Y * 2 + 1 - VYN;            { demi-cubes }
        Vx := (Lx * Cs + Ly * Sn) Div 4096;
        Vd := (-Lx * Sn + Ly * Cs) Div 4096;
        Sx := KOX + Vx;
        Sy := KOY - ((Z * 2 + 1) * Ex + Vd * Ez) Div 4096;
        Dp := Vd * Ex - (Z * 2) * Ez;
        For Py := Sy - 1 To Sy + 1 Do
          For Px := Sx - 1 To Sx + 1 Do
            If (Px >= 0) And (Px < KSW) And (Py >= 0) And (Py < KSH) Then
              If Dp < ZB[Py * KSW + Px] Then
              Begin
                ZB[Py * KSW + Px] := Dp;
                SPix[B + Py * KSW + Px] := C;
              End;
      End;
  { contour noir }
  For Py := 0 To KSH - 1 Do
    For Px := 0 To KSW - 1 Do
      If SPix[B + Py * KSW + Px] = C_TRANS Then
      Begin
        C := 0;
        If (Px > 0) And (SPix[B + Py * KSW + Px - 1] <> C_TRANS) And (SPix[B + Py * KSW + Px - 1] <> CMap[Ord('k')]) Then C := 1;
        If (Px < KSW - 1) And (SPix[B + Py * KSW + Px + 1] <> C_TRANS) And (SPix[B + Py * KSW + Px + 1] <> CMap[Ord('k')]) Then C := 1;
        If (Py > 0) And (SPix[B + (Py - 1) * KSW + Px] <> C_TRANS) And (SPix[B + (Py - 1) * KSW + Px] <> CMap[Ord('k')]) Then C := 1;
        If (Py < KSH - 1) And (SPix[B + (Py + 1) * KSW + Px] <> C_TRANS) And (SPix[B + (Py + 1) * KSW + Px] <> CMap[Ord('k')]) Then C := 1;
        If C = 1 Then ZB[Py * KSW + Px] := -1;
      End;
  For I := 0 To KSW * KSH - 1 Do
    If ZB[I] = -1 Then SPix[B + I] := CMap[Ord('k')];
  SPixN := SPixN + KSW * KSH;
End;

{ toutes les images : dessins en lettres, puis karts }
Procedure BuildSprites;
Var I, X, Y, P, A, C : LongInt;
    S : String[24];
Begin
  If SprReady <> 0 Then Exit;
  SprReady := 1;
  InitDark;
  SPixN := 0;
  For I := 0 To NArt - 1 Do
  Begin
    SprS[I] := SPixN; SprW[I] := ArtW[I]; SprH[I] := ArtH[I]; SprOY[I] := 0;
    For Y := 0 To ArtH[I] - 1 Do
    Begin
      S := ArtR[ArtS[I] + Y];
      For X := 0 To ArtW[I] - 1 Do
      Begin
        C := C_TRANS;
        If X < Length(S) Then
          If CMap[Ord(S[X + 1])] >= 0 Then C := CMap[Ord(S[X + 1])];
        SPix[SPixN] := C;
        Inc(SPixN);
      End;
    End;
  End;
  For P := 0 To NPil - 1 Do
  Begin
    BuildModel(P);
    For A := 0 To 15 Do RenderModel(NArt + P * 16 + A, A);
  End;
  NSpr := NArt + NPil * 16;
End;

{ ==================================================================== }
{ Dessin de la scene : sol en perspective (mode 7), decor, images       }
{ ==================================================================== }

Const
  CamBack = 52;                              { camera : texels derriere le kart }
  CamHt0 = 22;                               { hauteur de la camera (texels) }
  MaxDraw = 260;

Type
  TDraw = Record
    D, Id, X, Y, S, Md : LongInt;
  End;

Var
  CamX, CamY, CamA, CamHt, CamDX, CamDY, CamRX, CamRY, CamOn : LongInt;
  ColMap : Array[0..BW - 1] Of LongInt;
  SkyC : Array[0..Hor - 1] Of Byte;
  Dr : Array[0..MaxDraw - 1] Of TDraw;
  NDr : LongInt;
  ViewW, ViewX : LongInt;                    { largeur et debut de la vue (ecran partage) }

Function Ro(Y : LongInt) : LongInt;
Begin
  Ro := (BH - 1 - Y) * BW;
End;

Procedure FPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure FRect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y1 < 0 Then Y1 := 0;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X1 > X2) Or (Y1 > Y2) Then Exit;
  For Y := Y1 To Y2 Do FillChar(Fb[(BH - 1 - Y) * BW + X1], X2 - X1 + 1, C);
End;

{ rectangle assombri (fond des indications) }
Procedure FShade(X1, Y1, X2, Y2 : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y1 < 0 Then Y1 := 0;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do
      If ((X + Y) And 1) = 0 Then Fb[B + X] := C_SHAD;
  End;
End;

Procedure FFrame(X1, Y1, X2, Y2, C : LongInt);
Begin
  FRect(X1, Y1, X2, Y1, C); FRect(X1, Y2, X2, Y2, C);
  FRect(X1, Y1, X1, Y2, C); FRect(X2, Y1, X2, Y2, C);
End;

Procedure FDisc(Cx, Cy, Rr, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -Rr To Rr Do
    For X := -Rr To Rr Do
      If X * X + Y * Y <= Rr * Rr + Rr Then FPix(Cx + X, Cy + Y, C);
End;

{ texte (police 8 x 16 ; Sc : 1, 2 ou 3) }
Procedure DText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, Rw, Kk, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For Rw := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + Rw];
      If B <> 0 Then
        For Kk := 0 To 7 Do
          If (B And ($80 Shr Kk)) <> 0 Then
          Begin
            If Sc = 1 Then FPix(X + (I - 1) * 8 + Kk, Y + Rw, C)
            Else FRect(X + ((I - 1) * 8 + Kk) * Sc, Y + Rw * Sc, X + ((I - 1) * 8 + Kk) * Sc + Sc - 1,
                       Y + Rw * Sc + Sc - 1, C);
          End;
    End;
End;

Procedure DTextSh(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DText(X + Sc, Y + Sc, S, C_BLACK, Sc);
  DText(X, Y, S, C, Sc);
End;

{ texte centre sur X }
Procedure DTextC(X, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  DTextSh(X - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

{ image Id : centre X, bas Y, S points pour 256 points du dessin ;
  Md : 0 normal, 1 transparent (trame), 2 eclat blanc, 3 gris, 4 couleurs de l'etoile }
Procedure DrawSpr(Id, Cx, By, S, Md : LongInt);
Var W, H, DW, DH, X0, Y0, X, Y, XS, XE, YS, YE, Bs, B, C, Fx, Fs, Fy, Fys, Ph : LongInt;
Begin
  If (Id < 0) Or (Id >= NSpr) Then Exit;
  W := SprW[Id]; H := SprH[Id];
  DW := W * S Div 256; DH := H * S Div 256;
  If (DW < 1) Or (DH < 1) Or (DW > 1400) Then Exit;
  By := By + SprOY[Id] * S Div 256;
  X0 := Cx - DW Div 2; Y0 := By - DH;
  XS := MaxI(X0, ViewX); XE := MinI(X0 + DW - 1, ViewX + ViewW - 1);
  YS := MaxI(Y0, 0); YE := MinI(By - 1, BH - 1);
  If (XS > XE) Or (YS > YE) Then Exit;
  Fs := (W * 65536) Div DW; Fys := (H * 65536) Div DH;
  Fy := (YS - Y0) * Fys;
  Ph := R.Frame;
  For Y := YS To YE Do
  Begin
    Bs := SprS[Id] + (Fy Shr 16) * W;
    B := (BH - 1 - Y) * BW;
    Fx := (XS - X0) * Fs;
    For X := XS To XE Do
    Begin
      C := SPix[Bs + (Fx Shr 16)];
      If C <> C_TRANS Then
        Case Md Of
          0 : Fb[B + X] := C;
          1 : If ((X + Y) And 1) = 0 Then Fb[B + X] := C;
          2 : Fb[B + X] := C_WHITE;
          3 : Fb[B + X] := C_GRAYK + ((Pal[C] Shr 4) And 15);
          4 : If ((X Div 2 + Y Div 2 + Ph) Mod 3) = 0 Then Fb[B + X] := C_FX + 1 + ((Ph Div 2) Mod 7)
              Else Fb[B + X] := C;
        End;
      Fx := Fx + Fs;
    End;
    Fy := Fy + Fys;
  End;
End;

{ camera derriere le kart K }
Procedure CamFollow(I : LongInt; Snap : Boolean);
Var T, D : LongInt;
Begin
  T := K[I].A;
  If K[I].St = KS_SPIN Then T := K[I].MA;
  If Snap Or (CamOn = 0) Then CamA := T
  Else
  Begin
    D := ADiff(T, CamA);
    CamA := (CamA + D Div 4 + Sgn(D)) And 1023;
  End;
  CamOn := 1;
  CamDX := SinA(CamA); CamDY := -CosA(CamA);
  CamRX := CosA(CamA); CamRY := SinA(CamA);
  CamX := K[I].X - CamDX * CamBack Div 16;
  CamY := K[I].Y - CamDY * CamBack Div 16;
  CamHt := CamHt0 + MaxI(K[I].Z, 0) Div (2 * QU);
  If IsArena <> 0 Then CamHt := CamHt + 6;
End;

Procedure InitView;
Var X : LongInt;
Begin
  For X := 0 To BW - 1 Do ColMap[X] := (X - BW Div 2) * 398 Div BW;
  ViewW := BW; ViewX := 0;
End;

{ ciel et decor de fond }
Procedure DrawSky;
Var X, Y, C0, B, P, C, I : LongInt;
Begin
  For Y := 0 To Hor - 1 Do SkyC[Y] := P_SKY + Y * 31 Div (Hor - 1);
  C0 := CamA * 2;
  For Y := 0 To Hor - 1 Do
  Begin
    B := (BH - 1 - Y) * BW;
    P := Y * PanW;
    For X := ViewX To ViewX + ViewW - 1 Do
    Begin
      C := Pan[P + ((C0 + ColMap[X]) And (PanW - 1))];
      If C = C_TRANS Then C := SkyC[Y];
      Fb[B + X] := C;
    End;
  End;
  { eclairs de l'orage }
  If (TrTheme = TH_STORM) And ((R.T Mod 400) < 6) And ((R.T Mod 400) <> 2) Then
    For Y := 0 To Hor Div 2 Do
    Begin
      B := (BH - 1 - Y) * BW;
      For X := ViewX To ViewX + ViewW - 1 Do
        If Fb[B + X] < P_PAN Then Fb[B + X] := C_FX + 8;
    End;
  I := 0;
End;

{ sol en perspective : une rangee a la fois, deux points de large }
Procedure DrawFloor;
Var Y, X, D4, B, U, V, DU, DV, T, Tx, Ty, C, OutT, Far, XE : LongInt;
Begin
  If R.Trk = 15 Then OutT := M_DEEP Else OutT := M_FAR;
  If IsArena <> 0 Then
    Case TrTheme Of
      TH_SEWER, TH_CASTLE : OutT := M_WALL;
      TH_SNOW : OutT := M_OFF;
    End;
  XE := ViewX + ViewW - 2;
  For Y := Hor + 1 To BH - 1 Do
  Begin
    D4 := CamHt * FocalF * 16 Div (Y - Hor);
    Far := Ord(D4 > 360 * 16);
    { point du milieu, pas par point (x 65536 texels) }
    DU := CamRX * D4 Div FocalF; DV := CamRY * D4 Div FocalF;
    U := (CamX Shl 8) + CamDX * D4 - DU * (BW Div 2 - ViewX);
    V := (CamY Shl 8) + CamDY * D4 - DV * (BW Div 2 - ViewX);
    DU := DU * 2; DV := DV * 2;
    B := (BH - 1 - Y) * BW;
    X := ViewX;
    While X <= XE Do
    Begin
      If ((U Or V) And $FC000000) = 0 Then
      Begin
        Tx := U Shr 16; Ty := V Shr 16;
        T := Map[(Ty Shr 2) * 256 + (Tx Shr 2)];
        If Far <> 0 Then C := P_TEX + T * 4
        Else C := Tex[T * 256 + (Ty And 15) * 16 + (Tx And 15)];
      End
      Else If Far <> 0 Then C := P_TEX + OutT * 4
      Else C := Tex[OutT * 256 + ((V Shr 16) And 15) * 16 + ((U Shr 16) And 15)];
      Fb[B + X] := C; Fb[B + X + 1] := C;
      U := U + DU; V := V + DV;
      X := X + 2;
    End;
  End;
End;

{ projette un point du monde ; Res : faux si derriere la camera }
Function Proj(WX, WY, WZ : LongInt; Var Sx, Sy, Z4 : LongInt) : Boolean;
Var Dx, Dy, L4 : LongInt;
Begin
  Proj := False;
  Dx := (WX - CamX) Div 16; Dy := (WY - CamY) Div 16;
  If (AbsI(Dx) > 30000) Or (AbsI(Dy) > 30000) Then Exit;
  Z4 := (Dx * CamDX + Dy * CamDY) Div 4096;
  If Z4 < 18 * 16 Then Exit;
  L4 := (Dx * CamRX + Dy * CamRY) Div 4096;
  Sx := BW Div 2 + L4 * FocalF Div Z4;
  If (Sx < ViewX - 300) Or (Sx > ViewX + ViewW + 300) Then Exit;
  Sy := Hor + (CamHt * 16 - WZ Div 16) * FocalF Div Z4;
  Proj := True;
End;

{ ajoute une image a dessiner ; P : taille d'un point du dessin (1/16 texel) }
Procedure AddDraw(WX, WY, WZ, Id, P, Md : LongInt);
Var Sx, Sy, Z4 : LongInt;
Begin
  If NDr >= MaxDraw Then Exit;
  If Not Proj(WX, WY, WZ, Sx, Sy, Z4) Then Exit;
  If Z4 > 900 * 16 Then Exit;
  { ce qui est entre la camera et le kart suivi (52 texels devant elle)
    n'est pas dessine : sinon un bloc ou un kart juste derriere cacherait
    toute la vue }
  If Z4 < 34 * 16 Then Exit;
  Dr[NDr].D := Z4; Dr[NDr].Id := Id; Dr[NDr].X := Sx; Dr[NDr].Y := Sy;
  Dr[NDr].S := FocalF * P * 256 Div Z4; Dr[NDr].Md := Md;
  Inc(NDr);
End;

{ ombre au sol }
Procedure DrawShadow(WX, WY, Rw : LongInt);
Var Sx, Sy, Z4, W, H, X, Y, B : LongInt;
Begin
  If Not Proj(WX, WY, 0, Sx, Sy, Z4) Then Exit;
  W := Rw * FocalF * 16 Div Z4; H := MaxI(1, W * CamHt * 16 Div Z4);
  If H > W Then H := W;
  For Y := -H To H Do
  Begin
    If (Sy + Y <= Hor) Or (Sy + Y >= BH) Then Continue;
    B := (BH - 1 - (Sy + Y)) * BW;
    For X := -W To W Do
      If (X * X * H * H + Y * Y * W * W <= W * W * H * H) And (Sx + X >= ViewX) And (Sx + X < ViewX + ViewW) Then
        If ((Sx + X + Sy + Y) And 1) = 0 Then Fb[B + Sx + X] := C_SHAD;
  End;
End;

{ image du kart I vue de la camera }
Function KartFrame(I : LongInt) : LongInt;
Var Va, Rel : LongInt;
Begin
  Va := Atan2I(K[I].X - CamX, K[I].Y - CamY);
  Rel := K[I].A;
  If K[I].St = KS_SPIN Then Rel := (K[I].A + K[I].T * 48) And 1023;
  If K[I].Drift <> 0 Then Rel := (Rel + K[I].Drift * 40) And 1023;
  Rel := ADiff(Rel, Va) And 1023;
  KartFrame := NArt + K[I].Pil * 16 + ((Rel + 32) Shr 6) And 15;
End;

Procedure CollectSprites;
Var I, Id, Md, P, Z : LongInt;
Begin
  NDr := 0;
  For I := 0 To NOb - 1 Do
    With Ob[I] Do
    Begin
      Case K Of
        OB_BOX : If T = 0 Then AddDraw(X, Y, (3 + SinA(R.T * 12 + I * 50) * 2 Div 4096) * QU,
                                       A_BOX0 + Ord(((R.T Div 8) And 3) = 0), 10, 0);
        OB_COIN : If (R.Mode <> GM_TT) Or (GhostTaken[I] = 0) Or True Then
                    AddDraw(X, Y, 2 * QU, A_COIN0 + ((R.T Div 6) And 1), 12, 0);
        OB_PIPE : AddDraw(X, Y, 0, A_PIPE, 14, 0);
        OB_MOLE : If T >= 0 Then AddDraw(X, Y, 0, A_MOLE0 + ((R.T Div 5) And 1), 12, 0)
                  Else AddDraw(X, Y, 0, A_PUFF, 12, 0);
        OB_TREE : If TrTheme = TH_SNOW Then AddDraw(X, Y, 0, A_PINE, 24, 0) Else AddDraw(X, Y, 0, A_TREE, 24, 0);
        OB_BUSH : AddDraw(X, Y, 0, A_BUSH, 16, 0);
        OB_OILP : AddDraw(X, Y, 0, A_OIL, 14, 0);
        OB_ROCK : AddDraw(X, Y, 0, A_ROCK, 18, 0);
        OB_SNOWM : AddDraw(X, Y, 0, A_SNOWM, 18, 0);
        OB_TORCH : AddDraw(X, Y, 0, A_TORCH0 + ((R.T Div 4) And 1), 18, 0);
        OB_CRYST : AddDraw(X, Y, 0, A_CRYST, 22, 0);
        OB_PALM : AddDraw(X, Y, 0, A_PALM, 26, 0);
        OB_LAMP : AddDraw(X, Y, 0, A_LAMP, 20, 0);
        OB_SIGN : AddDraw(X, Y, 0, A_SIGN, 30, 0);
        OB_PUMPST : AddDraw(X, Y, 0, A_PUMPST, 36, 0);
      End;
    End;
  For I := 0 To MaxEnt - 1 Do
    With En[I] Do
    Begin
      Case K Of
        EK_NUT : AddDraw(X, Y, Z + QU, A_NUT, 10, 0);
        EK_WRENCH : AddDraw(X, Y, Z + QU, A_WREN0 + ((T Div 3) And 1), 12, 0);
        EK_BOLT : AddDraw(X, Y, Z + QU, A_BOLT0 + ((T Div 3) And 1), 16, 0);
        EK_OIL : AddDraw(X, Y, 0, A_OIL, 12, 0);
        EK_COINFX : AddDraw(X, Y, Z + (20 - T) * QU Div 2, A_COIN0 + ((T Div 3) And 1), 10, 0);
        EK_PUFF : AddDraw(X, Y, Z + (14 - T) * QU Div 3, A_PUFF, 12 + (14 - T), 0);
        EK_SPARK : AddDraw(X, Y, Z + 2 * QU, A_SPARK, 12, 0);
        EK_BOOM : AddDraw(X, Y, Z, A_BOOM, 30 + (24 - T) * 2, 0);
        EK_POP : AddDraw(X, Y, Z + 8 * QU, A_BUBBLE, 16 + (16 - T) * 2, 1);
      End;
    End;
  For I := 0 To MaxK Do
  Begin
    If I = MaxK Then
    Begin
      If (R.Mode <> GM_TT) Or (GhOn = 0) Then Continue;
    End
    Else If I >= R.NK Then Continue;
    If K[I].St = KS_OUT Then Continue;
    Id := KartFrame(I);
    Md := 0;
    If (I = MaxK) Or (K[I].Ghost > 0) Then Md := 1;
    If K[I].Star > 0 Then Md := 4;
    If (K[I].Invul > 0) And ((R.T And 2) <> 0) And (Md = 0) Then Md := 2;
    P := 5;
    If K[I].Small > 0 Then P := 3;
    Z := K[I].Z;
    AddDraw(K[I].X, K[I].Y, Z, Id, P, Md);
    If K[I].St = KS_LIFT Then AddDraw(K[I].X, K[I].Y, Z + 18 * QU, A_BIRD0 + ((R.T Div 4) And 1), 14, 0);
    { bulles de la bataille }
    If (R.Mode = GM_BATTLE) And (K[I].Bubbles > 0) And (I <> R.Me) Then
      AddDraw(K[I].X, K[I].Y, Z + 15 * QU, A_BUBBLE, 6 + K[I].Bubbles * 2, 0);
    { etincelles du derapage }
    If (K[I].Drift <> 0) And (K[I].Charge >= 55) And ((R.T And 1) = 0) Then
      AddDraw(K[I].X - SinA(K[I].A) * 6 Div 16, K[I].Y + CosA(K[I].A) * 6 Div 16, QU, A_SPARK, 14, 0);
  End;
End;

Procedure SortDraw;
Var I, J : LongInt;
    T : TDraw;
Begin
  For I := 1 To NDr - 1 Do
  Begin
    T := Dr[I];
    J := I - 1;
    While (J >= 0) And (Dr[J].D < T.D) Do
    Begin
      Dr[J + 1] := Dr[J];
      Dec(J);
    End;
    Dr[J + 1] := T;
  End;
End;

Procedure DrawScene;
Var I : LongInt;
Begin
  DrawSky;
  DrawFloor;
  CollectSprites;
  SortDraw;
  For I := 0 To R.NK - 1 Do
    If (K[I].St <> KS_OUT) And (K[I].St <> KS_FALL) Then DrawShadow(K[I].X, K[I].Y, 6);
  For I := 0 To NDr - 1 Do
    DrawSpr(Dr[I].Id, Dr[I].X, Dr[I].Y, Dr[I].S, Dr[I].Md);
End;

{ ==================================================================== }
{ Indications de la course (tour, temps, objet, place, plan)            }
{ ==================================================================== }

Var
  Msg : String[40];
  MsgT, MsgC : LongInt;
  ShowFps, Fps : LongInt;

Procedure SayMsg(S : String; C, T : LongInt);
Begin
  Msg := S; MsgC := C; MsgT := T;
End;

{ temps de course (pas de 30 ms) -> 1'23"45 }
Function TimeStr(T : LongInt) : String;
Var Ms : LongInt;
Begin
  If T < 0 Then T := 0;
  Ms := T * 30;
  TimeStr := IStr(Ms Div 60000) + '''' + ZStr((Ms Div 1000) Mod 60, 2) + '"' + ZStr((Ms Div 10) Mod 100, 2);
End;

Function PlaceStr(P : LongInt) : String;
Begin
  If P = 1 Then PlaceStr := '1er' Else PlaceStr := IStr(P) + 'e';
End;

{ dessin de l'objet It a l'ecran (case des objets) }
Function ItemArt(It : LongInt) : LongInt;
Begin
  Case It Of
    IT_OIL : ItemArt := A_OIL;
    IT_NUT : ItemArt := A_NUT;
    IT_WRENCH : ItemArt := A_WRENR;
    IT_BOLT : ItemArt := A_BOLT0;
    IT_PUMP : ItemArt := A_PUMP;
    IT_SPRING : ItemArt := A_SPRING;
    IT_STAR : ItemArt := A_STAR0;
    IT_ZAP : ItemArt := A_ZAP;
    IT_RAT : ItemArt := A_RAT0;
    IT_COINS : ItemArt := A_COINS;
  Else
    ItemArt := -1;
  End;
End;

{ case de l'objet du kart I en (X, Y) }
Procedure DrawItemBox(I, X, Y : LongInt);
Var It, A, N : LongInt;
Begin
  FShade(X, Y, X + 51, Y + 51);
  FFrame(X, Y, X + 51, Y + 51, C_WHITE);
  FFrame(X + 1, Y + 1, X + 50, Y + 50, C_HUDD);
  It := K[I].Item; N := 1;
  If K[I].Roul > 0 Then It := 1 + (R.T Div 2) Mod (NItem - 1);
  If (K[I].Item = IT_PUMP) And (K[I].ICnt > 1) Then N := K[I].ICnt;
  A := ItemArt(It);
  If A >= 0 Then
    DrawSpr(A, X + 26, Y + 26 + SprH[A] * 640 Div 256 Div 2, 640 * 16 Div MaxI(SprW[A], SprH[A]) * 16 Div 64, 0);
  If N > 1 Then DTextSh(X + 40, Y + 34, IStr(N), C_HUDY, 1);
End;

{ plan du circuit et positions }
Procedure DrawMinimap(X0, Y0 : LongInt);
Var X, Y, C, I, Ofs, Sz, Px, Py, B : LongInt;
Begin
  If IsArena <> 0 Then
  Begin
    Ofs := 32 * TexC * QU; Sz := 192 * TexC * QU;
  End
  Else
  Begin
    Ofs := 0; Sz := 256 * TexC * QU;
  End;
  For Y := 0 To 95 Do
  Begin
    If (Y0 + Y < 0) Or (Y0 + Y >= BH) Then Continue;
    B := (BH - 1 - (Y0 + Y)) * BW + X0;
    For X := 0 To 95 Do
    Begin
      C := MiniMap[Y * 96 + X];
      If C <> C_TRANS Then Fb[B + X] := C;
    End;
  End;
  For I := R.NK - 1 DownTo 0 Do
  Begin
    If K[I].St = KS_OUT Then Continue;
    Px := X0 + (K[I].X - Ofs) Div (Sz Div 96);
    Py := Y0 + (K[I].Y - Ofs) Div (Sz Div 96);
    C := CMap[Ord(PilBody[K[I].Pil + 1])];
    If I = R.Me Then
    Begin
      FRect(Px - 3, Py - 3, Px + 3, Py + 3, C_BLACK);
      If (R.T And 4) = 0 Then FRect(Px - 2, Py - 2, Px + 2, Py + 2, C_WHITE)
      Else FRect(Px - 2, Py - 2, Px + 2, Py + 2, C);
    End
    Else
    Begin
      FRect(Px - 2, Py - 2, Px + 2, Py + 2, C_BLACK);
      FRect(Px - 1, Py - 1, Px + 1, Py + 1, C);
    End;
  End;
  If (R.Mode = GM_TT) And (GhOn <> 0) Then
  Begin
    Px := X0 + (K[MaxK].X - Ofs) Div (Sz Div 96);
    Py := Y0 + (K[MaxK].Y - Ofs) Div (Sz Div 96);
    FRect(Px - 1, Py - 1, Px + 1, Py + 1, C_LGRAY);
  End;
End;

{ feux du depart }
Procedure DrawLights;
Var I, N, X, C : LongInt;
Begin
  N := R.T Div 40;                          { 0..3 feux allumes }
  If R.St <> RS_COUNT Then
  Begin
    If R.T > 150 + 60 Then Exit;
    N := 4;
  End;
  X := BW Div 2 - 66;
  FRect(X - 6, 30, X + 138, 74, C_BLACK);
  FFrame(X - 6, 30, X + 138, 74, C_DGRAY);
  For I := 0 To 3 Do
  Begin
    C := C_DGRAY;
    If (N = 4) Then C := C_GREEN
    Else If I < N Then C := C_RED;
    FDisc(X + 16 + I * 34, 52, 13, C);
  End;
  If N = 4 Then DTextC(BW Div 2, 84, 'PARTEZ !', C_HUDY, 3);
End;

Procedure DrawHud;
Var I, M, X, Y, C, T : LongInt;
    S : String;
Begin
  M := R.Me;
  { tour et temps }
  FShade(6, 6, 170, 76);
  If IsArena = 0 Then
  Begin
    T := MinI(MaxI(K[M].Lap, 1), RLaps);
    DTextSh(14, 10, 'TOUR', C_HUDD, 1);
    DTextSh(54, 4, IStr(T) + '/' + IStr(RLaps), C_HUDT, 2);
  End
  Else
  Begin
    DTextSh(14, 10, 'BULLES', C_HUDD, 1);
    For I := 0 To 2 Do
      If I < K[M].Bubbles Then DrawSpr(A_BUBBLE, 84 + I * 22, 30, 512, 0);
  End;
  If K[M].Fin > 0 Then T := K[M].FinT - 150 Else T := R.T - 150;
  If R.St = RS_COUNT Then T := 0;
  { bataille : temps qui reste }
  If IsArena <> 0 Then T := MaxI(0, BattleLen - T);
  DTextSh(14, 36, TimeStr(T), C_HUDT, 1);
  { pieces }
  DrawSpr(A_COIN0, 22, 72, 384, 0);
  If K[M].Coins >= 10 Then C := C_HUDY Else C := C_HUDT;
  DTextSh(36, 56, 'x ' + IStr(K[M].Coins), C, 1);
  If R.Mode = GM_TT Then
  Begin
    If GhOn <> 0 Then DTextSh(90, 56, 'Fant'#147'me', C_LGRAY, 1);
  End;
  { objet }
  If R.Mode <> GM_TT Then DrawItemBox(M, BW - 62, 8)
  Else
  Begin
    { contre-la-montre : les pompes qui restent }
    DrawItemBox(M, BW - 62, 8);
  End;
  { place }
  If R.Mode <> GM_TT Then
  Begin
    If IsArena = 0 Then
    Begin
      S := PlaceStr(K[M].Place);
      Case K[M].Place Of
        1 : C := C_HUDY;
        2 : C := C_LGRAY;
        3 : C := C_ORANGE;
      Else
        C := C_HUDT;
      End;
      DTextSh(BW - 16 - Length(S) * 24, BH - 56, S, C, 3);
    End;
  End;
  { tours precedents (contre-la-montre) }
  If (R.Mode = GM_TT) And (K[M].BestLap > 0) Then
    DTextSh(BW - 196, BH - 26, 'Meilleur tour ' + TimeStr(K[M].BestLap), C_HUDT, 1);
  { plan }
  DrawMinimap(8, BH - 104);
  { feux }
  If R.T < 150 + 60 Then DrawLights;
  { mauvais sens }
  If (K[M].Wrong > 30) And ((R.T And 8) <> 0) Then DTextC(BW Div 2, 120, 'MAUVAIS SENS', C_RED, 2);
  { messages }
  If MsgT > 0 Then
  Begin
    Dec(MsgT);
    DTextC(BW Div 2, 150, Msg, MsgC, 2);
  End;
  If (R.FinalLap = 1) And (K[M].Lap = RLaps) And (R.T - K[M].LapT0 < 100) And ((R.T And 4) = 0) Then
    DTextC(BW Div 2, 120, 'DERNIER TOUR !', C_HUDY, 3);
  { mini-turbo en charge }
  If (K[M].Drift <> 0) And (K[M].Charge > 0) Then
  Begin
    X := BW Div 2 - 40; Y := BH - 18;
    FRect(X, Y, X + 80, Y + 6, C_BLACK);
    C := C_SARC;
    If K[M].Charge >= 110 Then C := C_ORANGE
    Else If K[M].Charge >= 55 Then C := C_BLUE;
    FRect(X + 1, Y + 1, X + 1 + MinI(78, K[M].Charge * 78 Div 110), Y + 5, C);
  End;
  { arrivee }
  If (R.St = RS_END) Then
  Begin
    If IsArena <> 0 Then
    Begin
      If K[M].St = KS_OUT Then DTextC(BW Div 2, 130, 'PERDU !', C_RED, 3)
      Else DTextC(BW Div 2, 130, 'GAGN'#144' !', C_HUDY, 3);
    End
    Else If K[M].Fin > 0 Then
    Begin
      DTextC(BW Div 2, 120, 'ARRIV'#144'E', C_HUDT, 3);
      If R.Mode <> GM_TT Then DTextC(BW Div 2, 172, PlaceStr(K[M].Fin), C_HUDY, 3);
    End;
  End;
  If ShowFps <> 0 Then DTextSh(BW - 140, BH - 22, IStr(Fps) + ' images/s', C_HUDT, 1);
End;

{ ==================================================================== }
{ Deroulement : ecrans (titre, choix, course, resultats), demonstration }
{ ==================================================================== }

Const
  SC_TITLE = 1; SC_CC = 2; SC_PILOT = 3; SC_CUP = 4; SC_TRACK = 5; SC_INTRO = 6; SC_RACE = 7; SC_RESULT = 8;
  SC_STAND = 9; SC_PODIUM = 10; SC_NETWAIT = 11;
  { touches des menus de l'image }
  MK_UP = 1; MK_DOWN = 2; MK_LEFT = 3; MK_RIGHT = 4; MK_OK = 5; MK_BACK = 6; MK_PAUSE = 7;
  NTitle = 7;
  TitleItem : Array[0..NTitle - 1] Of String[20] = ('Grand Prix', 'Contre la montre', 'Course libre', 'Bataille',
    'En r'#130'seau', 'D'#130'monstration', 'Quitter');

Var
  Scr, ScrT, Sel, Paused, PauseSel, DemoOn, DemoN, PlayMode, PInp, TestMode, QuitReq, Dirty : LongInt;
  TitleSel, CCSelM, PilSelM, CupSelM, TrkSelM, ArSelM : LongInt;
  RecTime, RecLap, RecPil : Array[0..NTr - 1] Of LongInt;
  CupBest : Array[0..11] Of LongInt;              { 4 coupes x 3 cylindrees : 0, 1 bronze, 2 argent, 3 or }
  LastPts : Array[0..NPil - 1] Of LongInt;
  NewRec, NewLapRec, Trophy, DemoSeed : LongInt;
  Bg : Array[0..BW * BH - 1] Of Byte;            { fond des ecrans de choix }
  BgOk : LongInt;

Procedure SaveIniHook; Forward;
Procedure SaveGhostHook(Trk : LongInt); Forward;
Procedure LoadGhostHook(Trk, Pil : LongInt); Forward;
Procedure MusicHook(N : LongInt); Forward;
Procedure NetStepHook(Ph : LongInt); Forward;

{ salle d'attente de la course en reseau (remplie par la partie PM) et
  messages des joueurs }
Var
  NwN, NwTrk, NwLaps, NwCC, NwFill, NwHost, NwMe, NwKnown : LongInt;
  NwName : Array[0..MaxK - 1] Of String[16];
  NwPil, NwOn, NwOk : Array[0..MaxK - 1] Of LongInt;
  NwMsg : String;
  { reglages de la boite Jouer en reseau (gardes dans LORENZOK.INI) }
  NsPil, NsTrk, NsLaps, NsCC, NsMax, NsFill : LongInt;
  ChatL : Array[0..3] Of String[64];
  ChatC, ChatT : Array[0..3] Of LongInt;
  ChatOn : LongInt;
  ChatTxt : String[60];

Procedure AddChat(S : String; C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 2 Do
  Begin
    ChatL[I] := ChatL[I + 1]; ChatC[I] := ChatC[I + 1]; ChatT[I] := ChatT[I + 1];
  End;
  ChatL[3] := Copy(S, 1, 64); ChatC[3] := C; ChatT[3] := 330;
End;

{ hasard de l'affichage et de la demonstration (distinct de celui de la course) }
Function DRnd(N : LongInt) : LongInt;
Begin
  DemoSeed := (DemoSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then DRnd := 0 Else DRnd := (DemoSeed Shr 8) Mod N;
End;

{ ---- dessin des ecrans ---- }

{ fond : le circuit vu de la ligne de depart, garde dans Bg }
Procedure MakeBg(Trk : LongInt);
Var I : LongInt;
Begin
  GpRace := 0;
  RaceStart(GM_DEMO, Trk, 2, PilSelM);
  BuildTex; BuildPan; BuildMini;
  CamOn := 0;
  CamFollow(0, True);
  R.Frame := 0;
  DrawSky; DrawFloor; CollectSprites; SortDraw;
  For I := 0 To NDr - 1 Do DrawSpr(Dr[I].Id, Dr[I].X, Dr[I].Y, Dr[I].S, Dr[I].Md);
  Move(Fb, Bg, SizeOf(Fb));
  BgOk := 1;
End;

Procedure PutBg;
Begin
  If BgOk = 0 Then MakeBg(0);
  Move(Bg, Fb, SizeOf(Fb));
End;

{ panneau gris a l'OS/2 (relief) }
Procedure Panel(X1, Y1, X2, Y2 : LongInt);
Begin
  FShade(X1, Y1, X2, Y2);
  FFrame(X1, Y1, X2, Y2, C_WHITE);
  FFrame(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_HUDD);
End;

{ grand titre en lettres de la palette de Lorenzo }
Procedure Logo(Y : LongInt);
Begin
  DText(BW Div 2 - 7 * 16 - 40 + 4, Y + 4, 'LORENZO', C_BLACK, 4);
  DText(BW Div 2 - 7 * 16 - 40, Y, 'LORENZO', C_SPR + 28, 4);         { sarcelle (c) }
  DTextSh(BW Div 2 - 4 * 16 + 60, Y + 52, 'KART', C_SPR + 40, 4);     { ocre (o) }
  DTextC(BW Div 2, Y + 122, 'le Grand Prix de la Pompe', C_HUDY, 1);
End;

Procedure DrawKartIcon(P, A, Cx, By, S : LongInt);
Begin
  DrawSpr(NArt + P * 16 + (A And 15), Cx, By, S, 0);
End;

Procedure MenuLine(X, Y : LongInt; S : String; On : Boolean);
Begin
  If On Then
  Begin
    FRect(X - 6, Y - 2, X + 250, Y + 17, C_PANEL);
    FFrame(X - 6, Y - 2, X + 250, Y + 17, C_HUDY);
    DTextSh(X, Y, S, C_HUDY, 1);
  End
  Else DTextSh(X, Y, S, C_HUDT, 1);
End;

Procedure DrawTitle;
Var I : LongInt;
Begin
  PutBg;
  Logo(14);
  Panel(BW Div 2 - 140, 160, BW Div 2 + 140, 172 + NTitle * 24);
  For I := 0 To NTitle - 1 Do MenuLine(BW Div 2 - 120, 170 + I * 24, TitleItem[I], I = TitleSel);
  DrawKartIcon(0, (ScrT Div 6) And 15, BW Div 2 - 190, 330, 512);
  DrawKartIcon(1, (ScrT Div 6 + 8) And 15, BW Div 2 + 190, 330, 512);
  DTextC(BW Div 2, BH - 22, 'Fl'#138'ches et Entr'#130'e : choisir   '#144'chap : revenir', C_HUDD, 1);
End;

Procedure DrawCC;
Var I : LongInt;
Begin
  PutBg;
  DTextC(BW Div 2, 30, 'Cylindr'#130'e', C_HUDY, 3);
  Panel(BW Div 2 - 140, 110, BW Div 2 + 140, 200);
  For I := 0 To 2 Do MenuLine(BW Div 2 - 120, 122 + I * 24, CCName[I] + '  (' + IStr(CCPct[I]) + ' %)', I = CCSelM);
  DTextC(BW Div 2, 230, 'Plus la cylindr'#130'e est grande, plus les karts', C_HUDT, 1);
  DTextC(BW Div 2, 248, 'vont vite et plus les adversaires sont forts.', C_HUDT, 1);
End;

{ barre de caracteristique }
Procedure StatBar(X, Y : LongInt; S : String; V : LongInt);
Var I : LongInt;
Begin
  DTextSh(X, Y, S, C_HUDT, 1);
  For I := 0 To 9 Do
    If I < V Then FRect(X + 110 + I * 12, Y + 3, X + 119 + I * 12, Y + 12, C_HUDY)
    Else FRect(X + 110 + I * 12, Y + 3, X + 119 + I * 12, Y + 12, C_DGRAY);
End;

Procedure DrawPilot;
Var I, X, Y, P : LongInt;
Begin
  PutBg;
  DTextC(BW Div 2, 8, 'Choix du pilote', C_HUDY, 2);
  For I := 0 To NPil - 1 Do
  Begin
    X := 24 + (I Mod 4) * 136; Y := 48 + (I Div 4) * 110;
    If I = PilSelM Then
    Begin
      FRect(X, Y, X + 124, Y + 100, C_PANEL);
      FFrame(X, Y, X + 124, Y + 100, C_HUDY);
      DrawKartIcon(I, ScrT Div 4, X + 62, Y + 84, 384);
    End
    Else
    Begin
      FShade(X, Y, X + 124, Y + 100);
      FFrame(X, Y, X + 124, Y + 100, C_HUDD);
      DrawKartIcon(I, 6, X + 62, Y + 84, 320);
    End;
    DTextC(X + 62, Y + 84, PilName[I], C_HUDT, 1);
  End;
  P := PilSelM;
  Panel(24, 274, BW - 24, BH - 6);
  DTextSh(36, 280, PilName[P] + ' : ' + PilWho[P], C_HUDY, 1);
  StatBar(36, 300, 'Vitesse', (PilVmax[P] - 740) Div 10);
  StatBar(36, 318, 'Acc'#130'l'#130'ration', (PilAcc[P] - 10) Div 2 + 1);
  StatBar(36, 336, 'Poids', PilWt[P] + 1);
  StatBar(300, 300, 'Maniabilit'#130, (PilHand[P] - 8) * 3 Div 2);
  StatBar(300, 318, 'Adh'#130'rence', (PilGrip[P] - 86) Div 3);
End;

Function Stars(N : LongInt) : String;
Begin
  Case N Of
    1 : Stars := ' (bronze)';
    2 : Stars := ' (argent)';
    3 : Stars := ' (or)';
  Else
    Stars := '';
  End;
End;

Procedure DrawCup;
Var I, J, X, Y : LongInt;
Begin
  PutBg;
  DTextC(BW Div 2, 8, 'Grand Prix ' + CCName[CCSelM], C_HUDY, 2);
  For I := 0 To 3 Do
  Begin
    X := 24 + (I Mod 2) * 272; Y := 50 + (I Div 2) * 156;
    If I = CupSelM Then
    Begin
      FRect(X, Y, X + 256, Y + 144, C_PANEL);
      FFrame(X, Y, X + 256, Y + 144, C_HUDY);
    End
    Else Panel(X, Y, X + 256, Y + 144);
    DTextSh(X + 10, Y + 8, CupName[I], C_HUDY, 1);
    DTextSh(X + 10, Y + 26, Copy(Stars(CupBest[I * 3 + CCSelM]), 2, 20), C_ORANGE, 1);
    For J := 0 To 3 Do DTextSh(X + 18, Y + 52 + J * 20, IStr(J + 1) + '. ' + TrkName[I * 4 + J], C_HUDT, 1);
  End;
End;

Procedure DrawTrack;
Var I, X, Y, N : LongInt;
    S : String;
Begin
  PutBg;
  If PlayMode = GM_BATTLE Then
  Begin
    DTextC(BW Div 2, 20, 'Bataille : choix de l''ar'#138'ne', C_HUDY, 2);
    Panel(BW Div 2 - 150, 80, BW Div 2 + 150, 92 + NAr * 24);
    For I := 0 To NAr - 1 Do MenuLine(BW Div 2 - 130, 90 + I * 24, ArName[I], I = ArSelM);
    DTextC(BW Div 2, 220, 'Chaque kart porte trois bulles ; un objet qui touche', C_HUDT, 1);
    DTextC(BW Div 2, 238, 'en cr'#138've une. Le dernier kart avec des bulles gagne.', C_HUDT, 1);
    Exit;
  End;
  If PlayMode = GM_TT Then S := 'Contre la montre' Else S := 'Course libre ' + CCName[CCSelM];
  DTextC(BW Div 2, 6, S, C_HUDY, 2);
  Panel(8, 40, BW - 8, BH - 8);
  N := 0;
  For I := 0 To NTr - 1 Do
  Begin
    X := 20 + (I Div 8) * 280; Y := 50 + (I Mod 8) * 38;
    S := TrkName[I];
    If I = TrkSelM Then
    Begin
      FRect(X - 4, Y - 2, X + 266, Y + 33, C_PANEL);
      FFrame(X - 4, Y - 2, X + 266, Y + 33, C_HUDY);
      DTextSh(X, Y, S, C_HUDY, 1);
    End
    Else DTextSh(X, Y, S, C_HUDT, 1);
    If RecTime[I] > 0 Then
      DTextSh(X + 16, Y + 16, 'Record ' + TimeStr(RecTime[I]) + ' ' + PilName[RecPil[I]], C_HUDD, 1)
    Else DTextSh(X + 16, Y + 16, CupName[I Div 4], C_HUDD, 1);
  End;
  If N <> 0 Then Exit;
End;

{ carte de presentation avant le depart }
Procedure DrawIntro;
Var S : String; I, J : LongInt;
Begin
  Panel(60, 110, BW - 60, 220);
  If PlayMode = GM_GP Then S := CupName[CupSelM] + ' - course ' + IStr(GpRace + 1) + '/4'
  Else If PlayMode = GM_TT Then S := 'Contre la montre'
  Else If PlayMode = GM_BATTLE Then S := 'Bataille'
  Else S := 'Course libre';
  If NetRole <> 0 Then
  Begin
    J := 0;
    For I := 0 To R.NK - 1 Do If KHum[I] <> 0 Then Inc(J);
    S := 'Course en r'#130'seau : ' + IStr(J) + ' joueurs, ' + IStr(R.NK) + ' karts';
  End;
  DTextC(BW Div 2, 120, S, C_HUDD, 1);
  If R.Trk < NTr Then S := TrkName[R.Trk] Else S := ArName[R.Trk - NTr];
  DTextC(BW Div 2, 144, S, C_HUDY, 2);
  If R.Trk < NTr Then
  Begin
    S := IStr(RLaps) + ' tours, ' + CCName[R.CC];
    If RLaps = 1 Then S := '1 tour, ' + CCName[R.CC];
    If (PlayMode = GM_TT) And (RecTime[R.Trk] > 0) Then S := S + ' - record ' + TimeStr(RecTime[R.Trk]);
    DTextC(BW Div 2, 186, S, C_HUDT, 1);
  End;
End;

{ resultats de la course }
Procedure DrawResult;
Var I, J, Y, C : LongInt;
    S : String;
Begin
  Panel(70, 24, BW - 70, BH - 24);
  If R.Trk < NTr Then S := TrkName[R.Trk] Else S := ArName[R.Trk - NTr];
  DTextC(BW Div 2, 32, S, C_HUDY, 1);
  If R.Mode = GM_TT Then
  Begin
    DTextC(BW Div 2, 70, 'Temps : ' + TimeStr(K[0].FinT - 150), C_HUDT, 2);
    DTextC(BW Div 2, 110, 'Meilleur tour : ' + TimeStr(K[0].BestLap), C_HUDT, 1);
    If NewRec <> 0 Then DTextC(BW Div 2, 150, 'NOUVEAU RECORD !', C_HUDY, 2)
    Else If RecTime[R.Trk] > 0 Then DTextC(BW Div 2, 150, 'Record : ' + TimeStr(RecTime[R.Trk]), C_HUDD, 1);
    If NewRec <> 0 Then DTextC(BW Div 2, 190, 'Le fant'#147'me est enregistr'#130'.', C_HUDT, 1);
    DTextC(BW Div 2, BH - 50, 'Entr'#130'e : continuer', C_HUDD, 1);
    Exit;
  End;
  For I := 0 To R.NK - 1 Do
  Begin
    J := Order[I];
    Y := 60 + I * 30;
    If J = R.Me Then
    Begin
      FRect(80, Y - 4, BW - 80, Y + 22, C_PANEL);
      C := C_HUDY;
    End
    Else C := C_HUDT;
    DrawKartIcon(K[J].Pil, 6, 112, Y + 26, 192);
    DTextSh(140, Y, PlaceStr(I + 1), C, 1);
    { en reseau : le nom du joueur (sinon celui du pilote) }
    If (NetRole <> 0) And (KHum[J] <> 0) And (KName[J] <> '') Then DTextSh(190, Y, Copy(KName[J], 1, 15), C, 1)
    Else DTextSh(190, Y, PilName[K[J].Pil], C, 1);
    If R.Mode = GM_BATTLE Then
    Begin
      If K[J].St <> KS_OUT Then S := IStr(K[J].Bubbles) + ' bulle(s)' Else S := #130'limin'#130;
    End
    Else If K[J].Fin > 0 Then S := TimeStr(K[J].FinT - 150)
    Else S := '--';
    DTextSh(320, Y, S, C, 1);
    If R.Mode = GM_GP Then DTextSh(430, Y, '+' + IStr(LastPts[K[J].Pil]), C_HUDY, 1);
  End;
  If (R.Mode = GM_GP) And (GpRetry = 1) Then
    DTextC(BW Div 2, BH - 72, 'Hors des 4 premiers : course '#133' refaire (' + IStr(GpTries) + ' essai(s))', C_RED, 1)
  Else If (R.Mode = GM_GP) And (GpRetry = 2) Then
    DTextC(BW Div 2, BH - 72, 'Hors des 4 premiers, plus d''essai : la coupe est perdue', C_RED, 1);
  DTextC(BW Div 2, BH - 48, 'Entr'#130'e : continuer', C_HUDD, 1);
End;

{ classement du Grand Prix }
Procedure DrawStand;
Var I, J, Y, C, P : LongInt;
    Ord2 : Array[0..NPil - 1] Of LongInt;
Begin
  For I := 0 To NPil - 1 Do Ord2[I] := I;
  For I := 1 To NPil - 1 Do
  Begin
    P := Ord2[I]; J := I - 1;
    While (J >= 0) And (GpTot[Ord2[J]] < GpTot[P]) Do
    Begin
      Ord2[J + 1] := Ord2[J]; Dec(J);
    End;
    Ord2[J + 1] := P;
  End;
  Panel(70, 24, BW - 70, BH - 24);
  DTextC(BW Div 2, 32, CupName[CupSelM] + ' - classement apr'#138's ' + IStr(GpRace + 1) + ' course(s)', C_HUDY, 1);
  For I := 0 To NPil - 1 Do
  Begin
    P := Ord2[I];
    Y := 60 + I * 30;
    If P = PilSelM Then
    Begin
      FRect(80, Y - 4, BW - 80, Y + 22, C_PANEL);
      C := C_HUDY;
    End
    Else C := C_HUDT;
    DrawKartIcon(P, 6, 112, Y + 26, 192);
    DTextSh(140, Y, PlaceStr(I + 1), C, 1);
    DTextSh(190, Y, PilName[P], C, 1);
    DTextSh(360, Y, IStr(GpTot[P]) + ' points', C, 1);
  End;
  DTextC(BW Div 2, BH - 48, 'Entr'#130'e : continuer', C_HUDD, 1);
End;

{ podium de fin de coupe }
Procedure DrawPodium;
Var I, J, P, Best, X, H : LongInt;
    Top : Array[0..2] Of LongInt;
    Used : Array[0..NPil - 1] Of LongInt;
Begin
  PutBg;
  For I := 0 To NPil - 1 Do Used[I] := 0;
  For I := 0 To 2 Do
  Begin
    Best := -1;
    For J := 0 To NPil - 1 Do
      If (Used[J] = 0) And ((Best < 0) Or (GpTot[J] > GpTot[Best])) Then Best := J;
    Top[I] := Best; Used[Best] := 1;
  End;
  DTextC(BW Div 2, 12, CupName[CupSelM], C_HUDY, 2);
  For I := 0 To 2 Do
  Begin
    Case I Of
      0 : Begin X := BW Div 2; H := 90; End;
      1 : Begin X := BW Div 2 - 150; H := 60; End;
    Else
      Begin X := BW Div 2 + 150; H := 40; End;
    End;
    FRect(X - 60, BH - 40 - H, X + 60, BH - 40, C_LGRAY);
    FFrame(X - 60, BH - 40 - H, X + 60, BH - 40, C_WHITE);
    DTextC(X, BH - 30 - H Div 2 - 18, IStr(I + 1), C_HUDY, 2);
    P := Top[I];
    DrawKartIcon(P, (ScrT Div 5 + I * 4) And 15, X, BH - 40 - H, 512);
    DTextC(X, BH - 34, PilName[P], C_HUDT, 1);
  End;
  If Trophy > 0 Then
    DTextC(BW Div 2, 60, 'Coupe gagn'#130'e' + Stars(Trophy) + ' !', C_HUDY, 2)
  Else DTextC(BW Div 2, 60, 'Pas de coupe cette fois-ci...', C_HUDT, 2);
End;

{ salle d'attente de la course en reseau : places du salon, pilotes,
  circuit choisi par l'hote, compte a rebours }
Procedure DrawNetWait;
Var I, Y, C, N : LongInt; S : String;
Begin
  PutBg;
  DTextC(BW Div 2, 6, 'Course en r'#130'seau', C_HUDY, 2);
  Panel(24, 40, BW - 24, BH - 30);
  If NwKnown <> 0 Then
  Begin
    DTextSh(40, 50, 'Circuit : ' + TrkName[NwTrk], C_HUDT, 1);
    If NwLaps = 1 Then S := '1 tour' Else S := IStr(NwLaps) + ' tours';
    DTextSh(40, 68, S + ', ' + CCName[NwCC], C_HUDT, 1);
  End
  Else DTextSh(40, 50, 'Circuit, tours et cylindr'#130'e : ceux de l''h'#147'te', C_HUDT, 1);
  N := 0;
  For I := 0 To NwN - 1 Do
  Begin
    Y := 92 + I * 23;
    If I = NwMe Then
    Begin
      FRect(34, Y - 3, BW - 34, Y + 19, C_PANEL);
      C := C_HUDY;
    End
    Else C := C_HUDT;
    DTextSh(44, Y, IStr(I + 1) + '.', C, 1);
    If NwOn[I] <> 0 Then
    Begin
      Inc(N);
      DrawKartIcon(NwPil[I], (ScrT Div 6 + I * 3) And 15, 88, Y + 20, 150);
      DTextSh(124, Y, Copy(NwName[I], 1, 16), C, 1);
      DTextSh(268, Y, PilName[NwPil[I]], C, 1);
      If I = NwHost Then S := 'h'#147'te'
      Else If NwOk[I] <> 0 Then S := 'pr'#136't'
      Else S := 'en attente...';
      DTextSh(404, Y, S, C_HUDD, 1);
    End
    Else DTextSh(124, Y, '(place libre)', C_HUDD, 1);
  End;
  Y := 92 + NwN * 23 + 4;
  If NwFill <> 0 Then
  Begin
    If MaxK - N > 0 Then DTextSh(44, Y, '+ ' + IStr(MaxK - N) + ' pilote(s) de l''ordinateur', C_HUDD, 1);
  End
  Else DTextSh(44, Y, 'Sans pilote de l''ordinateur', C_HUDD, 1);
  DTextC(BW Div 2, BH - 58, NwMsg, C_HUDY, 1);
  DTextC(BW Div 2, BH - 22, #144'chap : quitter   T : message aux joueurs', C_HUDD, 1);
End;

{ messages des joueurs (en haut a gauche, sous le tableau de bord) et
  ligne de saisie }
Procedure DrawChat;
Var I, X, Y, YMax : LongInt;
Begin
  X := 10; Y := 84; YMax := BH - 64;
  { salle d'attente : sous la liste des places }
  If Scr = SC_NETWAIT Then
  Begin
    X := 44; Y := 92 + NwN * 23 + 26; YMax := BH - 76;
  End;
  For I := 0 To 3 Do
    If (ChatT[I] > 0) And (ChatL[I] <> '') And (Y <= YMax) Then
    Begin
      DTextSh(X, Y, ChatL[I], ChatC[I], 1);
      Y := Y + 16;
    End;
  If ChatOn <> 0 Then
  Begin
    FShade(6, BH - 46, BW - 6, BH - 26);
    DTextSh(10, BH - 44, 'Message : ' + ChatTxt + '_', C_HUDY, 1);
  End;
End;

Procedure DrawPause;
Begin
  Panel(BW Div 2 - 120, 110, BW Div 2 + 120, 230);
  DTextC(BW Div 2, 120, 'PAUSE', C_HUDY, 2);
  MenuLine(BW Div 2 - 90, 160, 'Continuer', PauseSel = 0);
  MenuLine(BW Div 2 - 90, 182, 'Recommencer', PauseSel = 1);
  MenuLine(BW Div 2 - 90, 204, 'Abandonner', PauseSel = 2);
End;

{ image complete de l'ecran courant }
Procedure AppDraw;
Begin
  Case Scr Of
    SC_TITLE : DrawTitle;
    SC_CC : DrawCC;
    SC_PILOT : DrawPilot;
    SC_CUP : DrawCup;
    SC_TRACK : DrawTrack;
    SC_PODIUM : DrawPodium;
    SC_NETWAIT : DrawNetWait;
    SC_INTRO, SC_RACE, SC_RESULT, SC_STAND :
      Begin
        CamFollow(R.Me, Scr = SC_INTRO);
        DrawScene;
        If Scr = SC_INTRO Then DrawIntro
        Else
        Begin
          DrawHud;
          If Scr = SC_RESULT Then DrawResult
          Else If Scr = SC_STAND Then DrawStand;
        End;
        If (DemoOn <> 0) And ((ScrT And 32) = 0) Then DTextC(BW Div 2, BH - 60, 'D'#144'MONSTRATION', C_HUDY, 2);
        If Paused <> 0 Then DrawPause;
      End;
  End;
  If NetRole <> 0 Then DrawChat;
End;

{ ---- passage d'un ecran a l'autre ---- }

Procedure GoScr(S : LongInt);
Begin
  Scr := S; ScrT := 0; Dirty := 1;
  If (S = SC_TITLE) Or (S = SC_CC) Or (S = SC_PILOT) Or (S = SC_CUP) Or (S = SC_TRACK) Then MusicHook(-1)
  Else If S = SC_PODIUM Then MusicHook(-2);
End;

Procedure GoTitle;
Begin
  DemoOn := 0; Paused := 0;
  If BgOk = 0 Then MakeBg(0);
  GoScr(SC_TITLE);
End;

{ commence une course de l'ecran courant }
Procedure StartRace(Mode, Trk : LongInt);
Var I : LongInt;
Begin
  If (Mode = GM_TT) Then LoadGhostHook(Trk, PilSelM) Else GhOn := 0;
  If Mode = GM_DEMO Then RaceStart(GM_DEMO, Trk, 2, DRnd(NPil))
  Else RaceStart(Mode, Trk, CCSelM, PilSelM);
  If (DemoOn <> 0) And (Mode = GM_BATTLE) Then K[0].Ai := 1;
  BuildTex; BuildPan; BuildMini;
  CamOn := 0;
  MsgT := 0; Paused := 0; NewRec := 0; NewLapRec := 0; BgOk := 0;
  For I := 0 To NPil - 1 Do LastPts[I] := 0;
  If DemoOn <> 0 Then GoScr(SC_RACE) Else GoScr(SC_INTRO);
  MusicHook(TrTheme);
End;

Procedure StartDemo;
Var T : LongInt;
Begin
  DemoOn := 1; Inc(DemoN);
  T := DRnd(NTr + 3);
  If T >= NTr Then StartRace(GM_BATTLE, NTr + DRnd(NAr)) Else StartRace(GM_DEMO, T);
  DemoOn := 1;
  GoScr(SC_RACE);
End;

{ fin de course : points, records, ecran suivant }
Procedure EndRace;
Var I, P, T : LongInt;
Begin
  Case R.Mode Of
    GM_GP :
      Begin
        { au-dela de la 4e place, la course est a refaire (3 essais par
          coupe), sans points ; au dernier essai, la coupe est perdue }
        GpRetry := 0;
        If K[R.Me].Place > 4 Then
        Begin
          If GpTries > 1 Then
          Begin
            Dec(GpTries); GpRetry := 1;
          End
          Else GpRetry := 2;
        End;
        For I := 0 To R.NK - 1 Do
        Begin
          P := K[Order[I]].Pil;
          If GpRetry = 1 Then LastPts[P] := 0
          Else
          Begin
            LastPts[P] := GpPts[I];
            GpTot[P] := GpTot[P] + GpPts[I];
          End;
        End;
      End;
    GM_TT :
      If K[0].Fin > 0 Then
      Begin
        T := K[0].FinT - 150;
        If (RecTime[R.Trk] = 0) Or (T < RecTime[R.Trk]) Then
        Begin
          RecTime[R.Trk] := T; RecPil[R.Trk] := K[0].Pil; NewRec := 1;
          RecFlush;
          SaveGhostHook(R.Trk);
        End;
        If (RecLap[R.Trk] = 0) Or ((K[0].BestLap > 0) And (K[0].BestLap < RecLap[R.Trk])) Then
        Begin
          RecLap[R.Trk] := K[0].BestLap; NewLapRec := 1;
        End;
        SaveIniHook;
      End;
  End;
  GoScr(SC_RESULT);
End;

Procedure EndCup;
Var I, Pl : LongInt;
Begin
  Pl := 1;
  For I := 0 To NPil - 1 Do
    If (I <> PilSelM) And (GpTot[I] > GpTot[PilSelM]) Then Inc(Pl);
  If Pl <= 3 Then Trophy := 4 - Pl Else Trophy := 0;
  If GpRetry = 2 Then Trophy := 0;
  If Trophy > CupBest[CupSelM * 3 + CCSelM] Then
  Begin
    CupBest[CupSelM * 3 + CCSelM] := Trophy;
    SaveIniHook;
  End;
  GoScr(SC_PODIUM);
End;

Procedure StartCup;
Var I : LongInt;
Begin
  For I := 0 To NPil - 1 Do GpTot[I] := 0;
  GpRace := 0; GpTries := 3; GpRetry := 0;
  PlayMode := GM_GP;
  StartRace(GM_GP, CupSelM * 4);
End;

{ choix au titre }
Procedure TitlePick;
Begin
  Case TitleSel Of
    0 : Begin PlayMode := GM_GP; GoScr(SC_CC); End;
    1 : Begin PlayMode := GM_TT; GoScr(SC_PILOT); End;
    2 : Begin PlayMode := GM_VS; GoScr(SC_CC); End;
    3 : Begin PlayMode := GM_BATTLE; GoScr(SC_PILOT); End;
    4 : NetStepHook(5);                    { course en reseau (partie PM) }
    5 : StartDemo;
    6 : QuitReq := 1;
  End;
End;

Function Wrap(V, N : LongInt) : LongInt;
Begin
  While V < 0 Do V := V + N;
  Wrap := V Mod N;
End;

{ touche des menus de l'image (clavier ou manette) }
Procedure AppKey(Kk : LongInt);
Begin
  Dirty := 1;
  If DemoOn <> 0 Then
  Begin
    GoTitle;
    Exit;
  End;
  If Scr = SC_NETWAIT Then Exit;
  If ((Scr = SC_RACE) Or (Scr = SC_INTRO)) And (NetRole <> 0) Then
  Begin
    { en reseau, pas de pause : l'hote peut partir tout de suite }
    If (Scr = SC_INTRO) And (Kk = MK_OK) And (NetRole = 1) Then GoScr(SC_RACE);
    Exit;
  End;
  If (Scr = SC_RACE) Or (Scr = SC_INTRO) Then
  Begin
    If Paused = 0 Then
    Begin
      If (Kk = MK_PAUSE) Or (Kk = MK_BACK) Then
      Begin
        Paused := 1; PauseSel := 0;
      End
      Else If (Scr = SC_INTRO) And (Kk = MK_OK) Then GoScr(SC_RACE);
      Exit;
    End;
    Case Kk Of
      MK_UP : PauseSel := Wrap(PauseSel - 1, 3);
      MK_DOWN : PauseSel := Wrap(PauseSel + 1, 3);
      MK_PAUSE, MK_BACK : Paused := 0;
      MK_OK :
        Begin
          Paused := 0;
          If PauseSel = 1 Then StartRace(PlayMode, R.Trk)
          Else If PauseSel = 2 Then GoTitle;
        End;
    End;
    Exit;
  End;
  Case Scr Of
    SC_TITLE :
      Case Kk Of
        MK_UP : TitleSel := Wrap(TitleSel - 1, NTitle);
        MK_DOWN : TitleSel := Wrap(TitleSel + 1, NTitle);
        MK_OK : TitlePick;
        MK_BACK : TitleSel := NTitle - 1;
      End;
    SC_CC :
      Case Kk Of
        MK_UP : CCSelM := Wrap(CCSelM - 1, 3);
        MK_DOWN : CCSelM := Wrap(CCSelM + 1, 3);
        MK_OK : GoScr(SC_PILOT);
        MK_BACK : GoScr(SC_TITLE);
      End;
    SC_PILOT :
      Case Kk Of
        MK_LEFT : PilSelM := Wrap(PilSelM - 1, NPil);
        MK_RIGHT : PilSelM := Wrap(PilSelM + 1, NPil);
        MK_UP, MK_DOWN : PilSelM := Wrap(PilSelM + 4, NPil);
        MK_OK : If PlayMode = GM_GP Then GoScr(SC_CUP) Else GoScr(SC_TRACK);
        MK_BACK : If (PlayMode = GM_GP) Or (PlayMode = GM_VS) Then GoScr(SC_CC) Else GoScr(SC_TITLE);
      End;
    SC_CUP :
      Case Kk Of
        MK_LEFT, MK_RIGHT : CupSelM := CupSelM Xor 1;
        MK_UP, MK_DOWN : CupSelM := CupSelM Xor 2;
        MK_OK : StartCup;
        MK_BACK : GoScr(SC_PILOT);
      End;
    SC_TRACK :
      If PlayMode = GM_BATTLE Then
        Case Kk Of
          MK_UP : ArSelM := Wrap(ArSelM - 1, NAr);
          MK_DOWN : ArSelM := Wrap(ArSelM + 1, NAr);
          MK_OK : StartRace(GM_BATTLE, NTr + ArSelM);
          MK_BACK : GoScr(SC_PILOT);
        End
      Else
        Case Kk Of
          MK_UP : TrkSelM := Wrap(TrkSelM - 1, NTr);
          MK_DOWN : TrkSelM := Wrap(TrkSelM + 1, NTr);
          MK_LEFT, MK_RIGHT : TrkSelM := Wrap(TrkSelM + 8, NTr);
          MK_OK : StartRace(PlayMode, TrkSelM);
          MK_BACK : GoScr(SC_PILOT);
        End;
    SC_RESULT :
      If (Kk = MK_OK) And (ScrT > 20) And (NetRole <> 0) Then
      Begin
        { fin de la course en reseau : la connexion est fermee }
        NetStepHook(4);
        BgOk := 0;
        GoTitle;
      End
      Else If (Kk = MK_OK) And (ScrT > 20) Then
      Begin
        If (R.Mode = GM_GP) And (GpRetry = 1) Then StartRace(GM_GP, CupSelM * 4 + GpRace)
        Else If R.Mode = GM_GP Then GoScr(SC_STAND)
        Else If (R.Mode = GM_TT) Or (R.Mode = GM_VS) Or (R.Mode = GM_BATTLE) Then
        Begin
          BgOk := 0; MakeBg(R.Trk Mod NTr);
          GoScr(SC_TRACK);
        End
        Else GoTitle;
      End;
    SC_STAND :
      If (Kk = MK_OK) And (ScrT > 20) Then
      Begin
        If (GpRace < 3) And (GpRetry = 0) Then
        Begin
          Inc(GpRace);
          StartRace(GM_GP, CupSelM * 4 + GpRace);
        End
        Else EndCup;
      End;
    SC_PODIUM :
      If (Kk = MK_OK) And (ScrT > 30) Then
      Begin
        BgOk := 0;
        GoTitle;
      End;
  End;
End;

{ un pas de 30 ms }
Procedure AppStep;
Var I : LongInt;
Begin
  Inc(ScrT);
  For I := 0 To 3 Do If ChatT[I] > 0 Then Dec(ChatT[I]);
  Case Scr Of
    SC_TITLE :
      Begin
        If (ScrT And 3) = 0 Then Dirty := 1;
        If ScrT > 700 Then StartDemo;
      End;
    SC_PILOT, SC_PODIUM, SC_NETWAIT : If (ScrT And 3) = 0 Then Dirty := 1;
    SC_INTRO :
      If (Paused = 0) Or (NetRole <> 0) Then
      Begin
        Dirty := 1;
        { invite : la course commence avec le premier etat de l'hote }
        If (ScrT > 100) And (NetRole <> 2) Then GoScr(SC_RACE);
      End;
    SC_RACE :
      If (Paused = 0) Or (NetRole <> 0) Then
      Begin
        Dirty := 1;
        If DemoOn = 0 Then K[R.Me].Inp := PInp;
        { /AUTO (essais de la course en reseau) : l'ordinateur conduit le
          kart du joueur }
        If (AutoDrv <> 0) And (NetRole <> 0) And (R.St = RS_RUN) And (K[R.Me].Fin = 0) Then
          K[R.Me].Inp := AiInput(R.Me);
        If NetRole = 2 Then NetStepHook(2)
        Else
        Begin
          If NetRole = 1 Then NetStepHook(0);
          RaceStep;
          Inc(R.Frame);
          If NetRole = 1 Then NetStepHook(1);
        End;
        If R.Out <> 0 Then
        Begin
          If DemoOn <> 0 Then
          Begin
            GoScr(SC_RESULT);
          End
          Else EndRace;
          If NetRole <> 0 Then NetStepHook(3);
        End;
      End;
    SC_RESULT, SC_STAND :
      Begin
        { les karts continuent de rouler derriere les resultats }
        If NetRole = 2 Then NetStepHook(2);
        If ((ScrT And 1) = 0) And (NetRole <> 2) Then
        Begin
          RaceStep;
          Inc(R.Frame);
          If NetRole = 1 Then NetStepHook(1);
          Dirty := 1;
        End;
        If (DemoOn <> 0) And (ScrT > 160) Then StartDemo;
      End;
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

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

Var
  TNb, TOk : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Info : String);
Begin
  Inc(TNb);
  If Ok Then
  Begin
    Inc(TOk);
    Log('LORENZOK : ' + Name + ' OK ' + Info);
  End
  Else Log('LORENZOK : ' + Name + ' ECHEC ' + Info);
End;

{ course d'un seul kart (sans le compte a rebours), kart 0 a l'arret }
Procedure TSetup(Mode, Trk : LongInt);
Var I : LongInt;
Begin
  GhOn := 0; GpRace := 0;
  RaceStart(Mode, Trk, 2, 0);
  R.St := RS_RUN; R.T := 160;
  For I := 0 To MaxK Do
  Begin
    K[I].Ai := 0; K[I].Inp := 0; K[I].PrevInp := 0; K[I].Item := IT_NONE; K[I].ICnt := 0;
  End;
End;

{ kart I sur le point S de la ligne centrale, decale de Off texels }
Procedure TPlace(I, S, Off, V : LongInt);
Var X, Y : LongInt;
Begin
  S := ((S Mod NSeg) + NSeg) Mod NSeg;
  SegPt(S, Off, X, Y);
  K[I].X := X; K[I].Y := Y; K[I].A := SA[S]; K[I].MA := SA[S]; K[I].V := V; K[I].Z := 0; K[I].VZ := 0;
  K[I].LastSeg := S; K[I].Seg := S; K[I].Prog := S; K[I].Lap := 1; K[I].LapT0 := R.T;
  K[I].St := KS_RUN; K[I].SafeX := X; K[I].SafeY := Y; K[I].Drift := 0; K[I].Boost := 0;
End;

Procedure TRun(N, Ip : LongInt);
Var J : LongInt;
Begin
  For J := 1 To N Do
  Begin
    K[0].Inp := Ip;
    RaceStep;
  End;
End;

{ premier point de la ligne centrale ou la case vaut T }
Function TFindSeg(T : LongInt) : LongInt;
Var S : LongInt;
Begin
  TFindSeg := -1;
  For S := 0 To NSeg - 1 Do
    If TileXY(SX[S], SY[S]) = T Then
    Begin
      TFindSeg := S;
      Exit;
    End;
End;

Function OnRoad(I : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := TileXY(K[I].X, K[I].Y);
  OnRoad := T In [M_ROAD, M_ROAD2, M_EDGE, M_EDGE2, M_BOOST, M_JUMP, M_START, M_ICE, M_MUD, M_LINE];
End;

Procedure RunTests;
Var I, J, S, V0, V1, N, MaxZ, Steps, Fin0, T0, Tot, P : LongInt;
    Ok, Seen : Boolean;
    Cnt : Array[0..NItem - 1] Of LongInt;
Begin
  SimMode := 1; TNb := 0; TOk := 0;
  InitTrig; InitAtan;
  Log('LORENZOK /TEST : debut');
  { 1. circuits : construction et course complete des 8 karts (IA) }
  For I := 0 To NTr - 1 Do
  Begin
    GhOn := 0; GpRace := 0;
    RaceStart(GM_DEMO, I, 2, I Mod NPil);
    Ok := (TrErr = 0) And (NSeg > 100) And (NSeg < MaxSeg);
    For J := 0 To R.NK - 1 Do
      If TileXY(K[J].X, K[J].Y) In [M_DEEP, M_WALL, M_FAR] Then Ok := False;
    { la course continue apres l'arrivee du kart 0 : tous doivent finir }
    Steps := 0; N := 0;
    While (N < R.NK) And (Steps < 40000) Do
    Begin
      RaceStep;
      Inc(Steps);
      N := 0;
      For J := 0 To R.NK - 1 Do
        If K[J].Fin > 0 Then Inc(N);
    End;
    TCheck('circuit ' + IStr(I + 1), Ok And (K[0].Fin > 0) And (N = R.NK),
           TrkName[I] + ', ' + IStr(NSeg) + ' points, ' + IStr(N) + ' karts arrives, ' + IStr(Steps) + ' pas');
  End;
  { 2. arenes : la bataille se termine }
  For I := 0 To NAr - 1 Do
  Begin
    GhOn := 0;
    RaceStart(GM_BATTLE, NTr + I, 2, 0);
    K[0].Ai := 1;
    Steps := 0;
    While (R.St <> RS_END) And (Steps < 40000) Do
    Begin
      RaceStep;
      Inc(Steps);
    End;
    N := 0;
    For J := 0 To R.NK - 1 Do
      If K[J].St <> KS_OUT Then Inc(N);
    { fin : un seul kart avec des bulles, ou le sien elimine, ou les 3 minutes }
    TCheck('arene ' + IStr(I + 1), (R.St = RS_END) And ((N <= 1) Or (K[R.Me].St = KS_OUT) Or
           (R.T - 150 >= BattleLen)) And (Steps < BattleLen + 400),
           IStr(N) + ' kart(s) en jeu apres ' + IStr(Steps) + ' pas');
  End;
  { 3. acceleration jusqu'a la vitesse de pointe, puis freinage }
  TSetup(GM_TT, 0);
  TPlace(0, 8, 0, 0);
  TRun(110, IB_ACC);
  V0 := K[0].V; V1 := KVmax(0);
  TCheck('acceleration', (V0 >= V1 * 9 Div 10) And (V0 <= V1 + 2) And OnRoad(0),
         'vitesse ' + IStr(V0) + ' sur ' + IStr(V1));
  TRun(40, IB_BRAKE);
  TCheck('freinage', K[0].V <= 60, 'vitesse ' + IStr(K[0].V));
  { 4. pieces : +6 de pointe par piece }
  K[0].Coins := 0; V0 := KVmax(0); K[0].Coins := 10; V1 := KVmax(0);
  TCheck('pieces', V1 = V0 + 60, IStr(V0) + ' -> ' + IStr(V1));
  K[0].Coins := 0;
  { 5. hors-piste : la vitesse tombe }
  TSetup(GM_TT, 0);
  TPlace(0, 8, TrW Div 2 + 14, 800);
  S := TileXY(K[0].X, K[0].Y);
  TRun(60, IB_ACC);
  TCheck('hors-piste', (S = M_OFF) Or (S = M_OFF2), 'case ' + IStr(S) + ', vitesse ' + IStr(K[0].V) +
         ' (pointe ' + IStr(KVmax(0)) + ')');
  TCheck('ralenti', K[0].V <= KVmax(0) * 55 Div 100, 'vitesse ' + IStr(K[0].V));
  { 6. derapage et mini-turbo }
  TSetup(GM_TT, 0);
  TPlace(0, 4, 0, 0);
  TRun(50, IB_ACC);
  TRun(1, IB_ACC Or IB_HOP Or IB_R);
  Seen := False; N := 0;
  For J := 1 To 70 Do
  Begin
    TRun(1, IB_ACC Or IB_HOP Or IB_R);
    If K[0].Drift <> 0 Then Seen := True;
    N := MaxI(N, K[0].Charge);
  End;
  TRun(1, IB_ACC);
  TCheck('derapage', Seen And (N >= 55), 'charge ' + IStr(N));
  TCheck('mini-turbo', (K[0].Boost > 0) And (K[0].MiniT > 0), 'turbo ' + IStr(K[0].Boost) + ', niveau ' + IStr(K[0].MiniT));
  { 7. tremplin : le kart s'envole et retombe sur la piste }
  TSetup(GM_TT, 2);
  S := TFindSeg(M_JUMP);
  If S >= 0 Then
  Begin
    TPlace(0, S - 6, 0, KVmax(0));
    MaxZ := 0; J := 0;
    While (J < 80) And ((MaxZ = 0) Or (K[0].Z > 0)) Do
    Begin
      TRun(1, IB_ACC);
      MaxZ := MaxI(MaxZ, K[0].Z);
      Inc(J);
    End;
    TRun(2, IB_ACC);
  End;
  TCheck('tremplin', (S >= 0) And (MaxZ > 8 * QU) And (K[0].Z = 0) And (K[0].St = KS_RUN) And (TileXY(K[0].X, K[0].Y) <> M_DEEP),
         'point ' + IStr(S) + ', hauteur ' + IStr(MaxZ Div QU) + ' texels, etat ' + IStr(K[0].St) + ' case ' + IStr(TileXY(K[0].X, K[0].Y)) + ' z ' + IStr(K[0].Z));
  { 8. chute dans le vide : le Martinet ramene le kart sur la piste }
  TSetup(GM_TT, 15);
  TPlace(0, 30, TrW Div 2 + 30, 300);
  S := TileXY(K[0].X, K[0].Y);
  Seen := False;
  For J := 1 To 260 Do
  Begin
    TRun(1, 0);
    If K[0].St = KS_FALL Then Seen := True;
  End;
  TCheck('chute', (S = M_DEEP) And Seen And (K[0].St = KS_RUN) And OnRoad(0),
         'case ' + IStr(S) + ', etat ' + IStr(K[0].St) + ', remis sur la case ' + IStr(TileXY(K[0].X, K[0].Y)));
  { 9. mauvais sens }
  TSetup(GM_TT, 0);
  TPlace(0, 20, 0, 0);
  K[0].A := (K[0].A + 512) And 1023; K[0].MA := K[0].A;
  TRun(60, IB_ACC);
  TCheck('mauvais sens', K[0].Wrong > 30, 'compteur ' + IStr(K[0].Wrong));
  { 10. bloc d'objet : la roulette donne un objet }
  TSetup(GM_VS, 0);
  For I := 1 To R.NK - 1 Do TPlace(I, NSeg Div 2 + I * 3, 0, 0);
  J := -1;
  For I := 0 To NOb - 1 Do
    If (J < 0) And (Ob[I].K = OB_BOX) Then J := I;
  If J >= 0 Then
  Begin
    K[0].X := Ob[J].X; K[0].Y := Ob[J].Y; K[0].V := 0;
    KartObjects(0);
    V0 := K[0].Roul;
    TRun(50, 0);
  End;
  TCheck('bloc', (J >= 0) And (V0 > 0) And (K[0].Item <> IT_NONE) And (Ob[J].T > 0),
         'roulette ' + IStr(V0) + ', objet ' + IStr(K[0].Item));
  { 11. tirage selon la place }
  For I := 0 To NItem - 1 Do Cnt[I] := 0;
  K[0].Place := 1;
  For J := 1 To 3000 Do Inc(Cnt[DrawItem(0)]);
  Ok := (Cnt[IT_BOLT] = 0) And (Cnt[IT_STAR] = 0) And (Cnt[IT_ZAP] = 0) And (Cnt[IT_OIL] > 0);
  For I := 0 To NItem - 1 Do Cnt[I] := 0;
  K[0].Place := 8;
  For J := 1 To 3000 Do Inc(Cnt[DrawItem(0)]);
  TCheck('tirage', Ok And (Cnt[IT_BOLT] > 0) And (Cnt[IT_STAR] > 0) And (Cnt[IT_ZAP] > 0),
         'dernier : ' + IStr(Cnt[IT_BOLT]) + ' boulons, ' + IStr(Cnt[IT_STAR]) + ' etoiles sur 3000');
  { 12. flaque de cambouis : tete-a-queue }
  TSetup(GM_VS, 0);
  For I := 1 To R.NK - 1 Do TPlace(I, NSeg Div 2 + I * 3, 0, 0);
  TPlace(0, 10, 0, 500);
  NewEnt(EK_OIL, K[0].X + SinA(K[0].A) * 12 Div 16, K[0].Y - CosA(K[0].A) * 12 Div 16, 0, 0, 3, J);
  If J >= 0 Then En[J].T := 3000;
  Seen := False;
  For J := 1 To 20 Do
  Begin
    TRun(1, IB_ACC);
    If K[0].St = KS_SPIN Then Seen := True;
  End;
  TCheck('cambouis', Seen, 'etat ' + IStr(K[0].St));
  { 13. ecrou lance vers un kart arrete devant }
  TSetup(GM_VS, 0);
  For I := 2 To R.NK - 1 Do TPlace(I, NSeg Div 2 + I * 3, 0, 0);
  TPlace(0, 6, 0, 0);
  TPlace(1, 13, 0, 0);
  K[0].Item := IT_NUT; K[0].ICnt := 1;
  TRun(1, IB_ITEM);
  Seen := False;
  For J := 1 To 40 Do
  Begin
    TRun(1, 0);
    If K[1].St = KS_SPIN Then Seen := True;
  End;
  TCheck('ecrou', Seen And (K[0].Item = IT_NONE), 'cible ' + IStr(K[1].St) + ', objet ' + IStr(K[0].Item));
  { 14. depart canon et moteur noye }
  GhOn := 0;
  RaceStart(GM_TT, 0, 2, 0);
  K[0].Ai := 0;
  While R.St = RS_COUNT Do
  Begin
    If R.T >= 98 Then K[0].Inp := IB_ACC Else K[0].Inp := 0;
    RaceStep;
  End;
  V0 := K[0].Boost;
  RaceStart(GM_TT, 0, 2, 0);
  K[0].Ai := 0;
  While R.St = RS_COUNT Do
  Begin
    If R.T >= 20 Then K[0].Inp := IB_ACC Else K[0].Inp := 0;
    RaceStep;
  End;
  TCheck('depart', (V0 = 36) And (K[0].Stall = 40), 'turbo ' + IStr(V0) + ', noye ' + IStr(K[0].Stall));
  { 15. elastique des adversaires }
  TSetup(GM_VS, 0);
  For I := 1 To R.NK - 1 Do
  Begin
    K[I].Ai := 1; K[I].Skill := 100;
  End;
  K[1].Prog := K[0].Prog + 120; K[2].Prog := K[0].Prog - 120;
  RaceStep;
  TCheck('elastique', (K[1].AiF < 100) And (K[2].AiF > 100), 'devant ' + IStr(K[1].AiF) + ', derriere ' + IStr(K[2].AiF));
  { 16. Grand Prix : points d'une course }
  GhOn := 0; GpRace := 0;
  For I := 0 To NPil - 1 Do GpTot[I] := 0;
  RaceStart(GM_GP, 0, 2, 0);
  K[0].Ai := 1;
  Steps := 0;
  While (R.Out = 0) And (Steps < 40000) Do
  Begin
    RaceStep;
    Inc(Steps);
  End;
  Tot := 0;
  For I := 0 To R.NK - 1 Do
  Begin
    P := K[Order[I]].Pil;
    GpTot[P] := GpTot[P] + GpPts[I];
  End;
  For I := 0 To NPil - 1 Do Tot := Tot + GpTot[I];
  P := 0;
  For I := 0 To R.NK - 1 Do
    If K[Order[I]].Place <> I + 1 Then P := 1;
  TCheck('points', (Tot = 19) And (P = 0) And (GpTot[K[Order[0]].Pil] = 9), IStr(Tot) + ' points distribues');
  { 17. fantome : la course enregistree est rejouee a l'identique }
  GhOn := 0; GpRace := 0;
  RaceStart(GM_TT, 2, 2, 0);
  Steps := 0;
  While (K[0].Fin = 0) And (Steps < 30000) Do
  Begin
    K[0].Inp := AiInput(0);
    RaceStep;
    Inc(Steps);
  End;
  Fin0 := K[0].FinT; V0 := K[0].Coins;
  RecFlush;
  Move(RecBuf, GhBuf, RecLen); GhLen := RecLen; GhOn := 1; GhPil := 0;
  RaceStart(GM_TT, 2, 2, 5);
  T0 := 0;
  While (K[MaxK].Fin = 0) And (T0 < Steps + 100) Do
  Begin
    K[0].Inp := 0;
    RaceStep;
    Inc(T0);
  End;
  TCheck('fantome', (Fin0 > 0) And (K[MaxK].FinT = Fin0) And (K[MaxK].Coins = V0),
         'arrivee ' + IStr(Fin0) + ' / ' + IStr(K[MaxK].FinT) + ', ' + IStr(GhLen) + ' octets');
  GhOn := 0;
  { 18. pompe turbo }
  TSetup(GM_TT, 0);
  TPlace(0, 8, 0, 400);
  K[0].Item := IT_PUMP; K[0].ICnt := 2;
  TRun(1, IB_ITEM);
  TCheck('pompe', (K[0].Boost > 0) And (K[0].Item = IT_PUMP) And (K[0].ICnt = 1), 'turbo ' + IStr(K[0].Boost));
  { 20. Grand Prix : 6e place -> course a refaire sans points ; au 3e
        echec, la coupe est perdue }
  TSetup(GM_GP, 0);
  For I := 0 To NPil - 1 Do GpTot[I] := 0;
  GpTries := 3;
  For I := 0 To R.NK - 1 Do
  Begin
    Order[I] := (I + 3) Mod R.NK; K[Order[I]].Place := I + 1;
  End;
  EndRace;
  S := GpTries; V0 := GpRetry; T0 := 0;
  For I := 0 To NPil - 1 Do T0 := T0 + GpTot[I];
  EndRace;
  EndRace;
  TCheck('essais du Grand Prix', (S = 2) And (V0 = 1) And (T0 = 0) And (GpRetry = 2) And (Scr = SC_RESULT),
         'place ' + IStr(K[R.Me].Place) + ', essais ' + IStr(S) + ' puis ' + IStr(GpTries) + ', fin ' + IStr(GpRetry));
  GpRetry := 0;
  { 19. bataille sans coup : finie au bout des 3 minutes }
  TSetup(GM_BATTLE, NTr + 1);
  N := 0;
  While (R.St = RS_RUN) And (N < BattleLen + 400) Do
  Begin
    TRun(1, 0);
    Inc(N);
  End;
  TCheck('bataille 3 min', (R.St = RS_END) And (R.T - 150 >= BattleLen) And (R.T - 150 < BattleLen + 5),
         IStr(R.T - 150) + ' pas, ' + IStr(K[0].Bubbles) + ' bulles');
  Log('LORENZOK /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TNb - TOk) + ' ECHEC');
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
  VK_NEWLINE = $08; VK_BACKSPACE = $05; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { commandes des menus }
  CM_GP = 101; CM_TT = 102; CM_VS = 103; CM_BATTLE = 104; CM_PAUSE = 105; CM_QUITRACE = 106; CM_DEMO = 107;
  CM_RECORDS = 108; CM_TITLE = 109; CM_QUIT = 110; CM_NET = 111; CM_CHAT = 112;
  CM_SOUND = 201; CM_MUSIC = 202; CM_CC1 = 211; CM_CC2 = 212; CM_CC3 = 213; CM_FPS = 221;
  CM_RULES = 301; CM_KEYS = 302; CM_CAST = 303; CM_ABOUT = 304;
  CM_PADUSE = 401; CM_PADVIB = 402;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;
  { fenetre : image de 576 x 376 et barre d'etat }
  OX = 8; OY = 6; StatH = 22;
  CWant = 592; CHWant = 410;

Type
  PByte = ^Byte;

Var
  StepMs : LongInt;                        { pas de la simulation : 30 ms (/VITE:n) }
  CircArg : LongInt;                       { /CIRCUIT:n }
  InDlg, MenuOn : LongInt;
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { ecran en couleurs vraies : l'image est convertie en 24 bits par point
    avant GpiDrawBits (PMGPI la recopie alors rangee par rangee, au lieu
    de convertir et de decouper chaque point d'une image de 256 couleurs :
    environ huit fois plus rapide sous QEMU) }
  Out24, Buf24, ScrBpp : LongInt;
  Bmi24 : Array[0..15] Of Byte;
  Lut24 : Array[0..255] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  StMsg, LastMsg : String;
  SoundOn, MusicOn, Tick, StepAcc, LastMs, NoIni, E0Ok, TypeOn, TypeOld, FirstHold, RepHold : LongInt;
  FpsN, FpsT0 : LongInt;
  DrawAcc, BlitAcc, DrawMs, BlitMs : LongInt;  { temps du dessin et de la copie (ms par image) }
  KeyHold : Array[0..5] Of LongInt;      { clavier sans relachement : fleches tenues (repetition) }
  IniPath : String;
  IniBuf : Array[0..4095] Of Byte;
  IniLen : LongInt;
  FailBuf : Array[0..63] Of Byte;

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
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KrnKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';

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
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF); WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
End;

Procedure PutZ(A : LongInt; S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do WrB(A + I - 1, Ord(S[I]));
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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

{ appel d'une fonction d'une DLL par son adresse : quatre parametres
  sont toujours empiles (une fonction qui en prend moins ignore les
  derniers) et ESP est remis en place apres l'appel }
Function DllCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var Rv : LongInt;
Begin
  Rv := -1;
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
      mov Rv,eax
    end;
  DllCall := Rv;
End;

{ meme chose avec cinq parametres (MDMSTREAM, MDMPLAY) }
Function DllCall5(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var Rv : LongInt;
Begin
  Rv := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P5
      push eax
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
      mov Rv,eax
    end;
  DllCall5 := Rv;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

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
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[I]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx : LongInt;
  PadConn, PadPrev, PadIn, RumbleT, RumbleBig, PadMsgT, PadRep, PadDir : LongInt;
  PadMsg : String;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

Procedure PadLoad;
Var Rv : LongInt;
Begin
  PadOk := 0; PadErr := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnRumble := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnInfo := ProcOf(GpMod, 'GpInfo'); FnRumble := ProcOf(GpMod, 'GpRumble');
  If (FnOpen = 0) Or (FnClose = 0) Or (FnPoll = 0) Then
  Begin
    PadErr := -1000;
    Exit;
  End;
  Rv := DllCall(FnOpen, 0, 0, 0, 0);
  If Rv < 0 Then
  Begin
    PadErr := Rv;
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
  If (PadOk <> 0) And (RumbleT > 0) And (FnRumble <> 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T tics ; rien pendant la demonstration et /TEST }
Procedure PadRumble(L, Rr, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (FnRumble = 0) Then Exit;
  If (DemoOn <> 0) Or (TestMode <> 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, Rr, 0);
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

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, I : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For I := 0 To 15 Do Inf[I] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  I := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (I < 8) Or (I > 16) Then Exit;
  FontH := I;
  For I := 0 To 256 * FontH - 1 Do Font[I] := RdB(P + I);
End;

{ ==================================================================== }
{ Sons : bruitages, moteur et musique fabriques par le programme,       }
{ melanges dans le flux de MDM.DLL (11 025 Hz joues a 44 100 Hz)        }
{ ==================================================================== }

Const
  SndRate = 11025;
  OutRate = 44100;
  RingS = 8192;                  { anneau : 8192 echantillons (0,74 s) }
  RingBytes = RingS * 16;        { 4 trames stereo 16 bits par echantillon }
  NVoice = 4;
  { musiques : 0 prairie, 1 plage, 2 chateau, 3 neige et nuit, 4 titre, 5 podium }
  NTune = 6;
  TuneLead : Array[0..NTune - 1] Of String[160] = (
    'm2q2t2q2r2v2t2r2q2o2m2o2l2o2t4m2q2t2v2t2r2q2o2m2l2j2l2m4-4',
    'r3v1t2r2q3o1m4r3v1t2v2t6-2v3t1r2o2q3r1q2m2o2q2r2m2r6-2',
    'j2j1m1q2j2o2m2l2h2j2j1m1q2t2r2q2o4q2r2t2q2o2m2l2o2m2l2j2h2j4-4',
    'o4r2q2o4m4j4m2o2q8o4r2t2v4t4r2q2o2m2o8',
    'm3m1q2t2v4t2q2r2t2v2y2v4t2q2m2o2q2r2t2q2o2m6-2',
    'm1q1t1y3v1y6-2y1y1y1A6');
  TuneBass : Array[0..NTune - 1] Of String[100] = (
    'a4h4f4m4e4l4h4l4a4h4f4m4h4l4a4h4',
    'f4m4c4j4f4m4f4m4j4f4c4h4a4h4f4m4',
    'j2j2j2j2f2f2f2f2h2h2h2h2e2e2e2e2j2j2j2j2f2f2f2f2c2c2e2e2j2j2j2j2',
    'c8k8h8j8c8k8h8c8',
    'a4h4f4h4e4h4j4h4a4h4f4h4h4l4a4h4',
    'a2h2m4h2m4-2h1h1h1m6');
  TuneUnit : Array[0..NTune - 1] Of LongInt = (115, 125, 105, 150, 120, 110);

Var
  MdmMod, FnStream, FnFeed, FnStop, FnPlay : LongInt;
  StreamOn, Fed, SndErr, LastS, SndT0, NzSeed : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;
  SndBuf : Array[0..99999] Of ShortInt;
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf : LongInt;
  VPos, VEnd, VVol : Array[0..NVoice - 1] Of LongInt;
  Play8 : Array[0..19999] Of Byte;              { MDMPLAY (sans flux) : un bruitage a la fois }
  EngPh, EngF, DrPh, Tune, TPosL, TPosB, TLeftL, TLeftB, TFl, TFb, TPhL, TPhB, TEnd : LongInt;

Procedure MdmLoad;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0; FnPlay := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED');
  FnStop := ProcOf(MdmMod, 'MDMSTOP'); FnPlay := ProcOf(MdmMod, 'MDMPLAY');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
  End;
End;

Function Noise : LongInt;
Begin
  NzSeed := (NzSeed * 1103515245 + 12345) And $7FFFFFFF;
  Noise := ((NzSeed Shr 16) And 255) - 128;
End;

Procedure SndBegin(N : LongInt);
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
End;

{ note carree (F1 -> F2 Hz), Ms millisecondes, ajoutee au son N }
Procedure AddTone(N, F1, F2, Ms, Vol, Duty : LongInt);
Var I, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  Ph := 0;
  For I := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * I Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If I < 30 Then Env := I * 255 Div 30 Else Env := 255 * (Len - I) Div (Len - 30 + 1);
    If Env > 255 Then Env := 255;
    If Ph < Duty Then V := Vol Else V := -Vol;
    SndBuf[NSndBuf + I] := V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure AddRest(N, Ms : LongInt);
Var I, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  For I := 0 To Len - 1 Do SndBuf[NSndBuf + I] := 0;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ bruit (Hold : echantillons tenus, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var I, Len, V, Env, Cnt : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  V := 0; Cnt := 0;
  For I := 0 To Len - 1 Do
  Begin
    If Cnt <= 0 Then
    Begin
      V := Noise * Vol Div 128;
      Cnt := Hold + I * Hold Div Len;
    End;
    Dec(Cnt);
    Env := 255 * (Len - I) Div Len;
    SndBuf[NSndBuf + I] := V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ frequence d'une note : 'a'..'z' = demi-tons a partir de do 4 (262 Hz),
  'A'..'Z' a la suite }
Function NoteF(C : Char) : LongInt;
Var M, F, I : LongInt;
Begin
  If C >= 'a' Then M := Ord(C) - 97 Else M := Ord(C) - 65 + 26;
  F := 2620;
  For I := 1 To M Do F := F * 1059 Div 1000;
  NoteF := F Div 10;
End;

{ suite de notes : paires (note, duree en unites de Un ms), '-' silence }
Procedure AddTune(N : LongInt; S : String; Un, Vol : LongInt);
Var I, D : LongInt;
Begin
  I := 1;
  While I < Length(S) Do
  Begin
    D := (Ord(S[I + 1]) - 48) * Un;
    If S[I] = '-' Then AddRest(N, D)
    Else AddTone(N, NoteF(S[I]), NoteF(S[I]), D, Vol, 24576);
    I := I + 2;
  End;
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0; NzSeed := 777;
  SndBegin(SND_BOX); AddTone(SND_BOX, 600, 1200, 60, 22, 16384); AddTone(SND_BOX, 1200, 1600, 60, 18, 16384);
  SndBegin(SND_ROUL); AddTone(SND_ROUL, 1500, 1500, 18, 10, 32768);
  SndBegin(SND_GOT); AddTune(SND_GOT, 'q1t1y2', 45, 20);
  SndBegin(SND_THROW); AddTone(SND_THROW, 1400, 600, 90, 20, 32768);
  SndBegin(SND_HIT); AddNoise(SND_HIT, 120, 90, 4); AddTone(SND_HIT, 700, 200, 260, 22, 24576);
  SndBegin(SND_BOOST); AddNoise(SND_BOOST, 60, 40, 2); AddTone(SND_BOOST, 200, 900, 300, 22, 16384);
  SndBegin(SND_COIN); AddTone(SND_COIN, 1175, 1175, 45, 22, 16384); AddTone(SND_COIN, 1760, 1760, 120, 22, 16384);
  SndBegin(SND_HOP); AddTone(SND_HOP, 300, 500, 60, 16, 32768);
  SndBegin(SND_LAND); AddNoise(SND_LAND, 70, 50, 8);
  SndBegin(SND_MINI); AddNoise(SND_MINI, 40, 30, 1); AddTone(SND_MINI, 500, 1500, 160, 20, 16384);
  SndBegin(SND_BEEP); AddTone(SND_BEEP, 880, 880, 220, 26, 32768);
  SndBegin(SND_GO); AddTone(SND_GO, 1760, 1760, 500, 26, 32768);
  SndBegin(SND_LAP); AddTune(SND_LAP, 'm1q1t2', 70, 20);
  SndBegin(SND_FINAL); AddTune(SND_FINAL, 'm1q1t1y1v1y1A4', 70, 22);
  SndBegin(SND_FINISH); AddTune(SND_FINISH, 'h1m1q1t2q1t4', 90, 24);
  SndBegin(SND_ZAP); AddNoise(SND_ZAP, 500, 100, 30); AddTone(SND_ZAP, 2000, 100, 300, 20, 32768);
  SndBegin(SND_FALL); AddTone(SND_FALL, 1000, 150, 600, 22, 24576);
  SndBegin(SND_BIRD); AddTune(SND_BIRD, 'y1-1y1-1A2', 50, 16);
  SndBegin(SND_WALL); AddNoise(SND_WALL, 80, 70, 12);
  SndBegin(SND_BUMP); AddNoise(SND_BUMP, 60, 60, 6);
  SndBegin(SND_POP); AddTone(SND_POP, 1800, 300, 90, 26, 32768);
  SndBegin(SND_WIN); AddTune(SND_WIN, 'm2q2t2y4t2y6', 90, 24);
  SndBegin(SND_LOSE); AddTune(SND_LOSE, 'o3l3h3m2k2j2h6', 100, 22);
  SndBegin(SND_OIL); AddNoise(SND_OIL, 300, 50, 20);
  SndBegin(SND_STAR); AddTune(SND_STAR, 'h1l1o1t1h1l1o1t1', 45, 20);
  SndBegin(SND_SPRING); AddTone(SND_SPRING, 200, 1400, 260, 22, 16384);
  SndBegin(SND_RAT); AddTone(SND_RAT, 2400, 2000, 60, 14, 16384); AddTone(SND_RAT, 2600, 2200, 60, 14, 16384);
  SndBegin(SND_MENU); AddTone(SND_MENU, 1200, 1200, 25, 14, 32768);
  SndBegin(SND_OK); AddTone(SND_OK, 900, 1800, 90, 18, 16384);
  SndBegin(SND_STALL); AddNoise(SND_STALL, 400, 60, 40);
End;

{ musique de l'ambiance T (voir NTune) }
Function TuneOf(Th : LongInt) : LongInt;
Begin
  Case Th Of
    TH_SUN, TH_AUTUMN, TH_STORM : TuneOf := 0;
    TH_SEA : TuneOf := 1;
    TH_CASTLE, TH_SEWER, TH_CAVE : TuneOf := 2;
  Else
    TuneOf := 3;
  End;
End;

Procedure TuneStart(T : LongInt);
Begin
  Tune := T; TPosL := 1; TPosB := 1; TLeftL := 0; TLeftB := 0; TFl := 0; TFb := 0; TEnd := 0;
End;

{ un echantillon de musique }
Function TuneSample : LongInt;
Var S, Un : LongInt;
    St : String[160];
Begin
  TuneSample := 0;
  If (Tune < 0) Or (MusicOn = 0) Or (TEnd <> 0) Then Exit;
  Un := TuneUnit[Tune] * SndRate Div 1000;
  If (R.FinalLap <> 0) And (Scr = SC_RACE) Then Un := Un * 85 Div 100;
  If TLeftL <= 0 Then
  Begin
    St := TuneLead[Tune];
    If TPosL >= Length(St) Then
    Begin
      If Tune = 5 Then
      Begin
        TEnd := 1;
        Exit;
      End;
      TPosL := 1; TPosB := 1; TLeftB := 0;
    End;
    If St[TPosL] = '-' Then TFl := 0 Else TFl := NoteF(St[TPosL]);
    TLeftL := (Ord(St[TPosL + 1]) - 48) * Un;
    TPosL := TPosL + 2;
  End;
  If TLeftB <= 0 Then
  Begin
    St := TuneBass[Tune];
    If TPosB >= Length(St) Then TPosB := 1;
    If St[TPosB] = '-' Then TFb := 0 Else TFb := NoteF(St[TPosB]) Div 4;
    TLeftB := (Ord(St[TPosB + 1]) - 48) * Un;
    TPosB := TPosB + 2;
  End;
  Dec(TLeftL); Dec(TLeftB);
  S := 0;
  If (TFl > 0) And (TLeftL > 200) Then
  Begin
    TPhL := (TPhL + TFl * 65536 Div SndRate) And $FFFF;
    If TPhL < 16384 Then S := S + 9 Else S := S - 3;
  End;
  If TFb > 0 Then
  Begin
    TPhB := (TPhB + TFb * 65536 Div SndRate) And $FFFF;
    { triangle }
    If TPhB < 32768 Then S := S + (TPhB Div 2048) - 8 Else S := S + 24 - (TPhB Div 2048);
  End;
  TuneSample := S;
End;

{ fabrique N echantillons a partir de la position Fed de l'anneau }
Procedure Synth(N : LongInt);
Var I, J, P, F, F0, S, E, Ph, Vol, Dr, Run : LongInt;
Begin
  If N <= 0 Then Exit;
  { moteur du kart suivi par la camera (aussi pendant la demonstration) }
  Run := Ord(((Scr = SC_RACE) Or (Scr = SC_INTRO)) And (Paused = 0) And (SoundOn <> 0));
  F := 0; Vol := 0; Dr := 0;
  If Run <> 0 Then
  Begin
    F := 38 + AbsI(K[R.Me].V) * 120 Div 900;
    If (K[R.Me].Inp And IB_ACC) <> 0 Then F := F + 8;
    If K[R.Me].Boost > 0 Then F := F + 30;
    Vol := 7;
    If (K[R.Me].Drift <> 0) And (K[R.Me].Z = 0) Then Dr := 5;
    If K[R.Me].St <> KS_RUN Then Dr := 0;
  End;
  F0 := EngF;
  If F0 = 0 Then F0 := F;
  EngF := F;
  For I := 0 To N - 1 Do
  Begin
    S := TuneSample;
    If Vol > 0 Then
    Begin
      EngPh := (EngPh + (F0 + (F - F0) * I Div N) * 65536 Div SndRate) And $FFFF;
      E := (32768 - EngPh) Div 2048;           { dent de scie -16..16 }
      S := S + E * Vol Div 12 + Noise * Vol Div 512;
    End;
    If Dr > 0 Then
    Begin
      DrPh := (DrPh + (1300 + Noise * 2) * 65536 Div SndRate) And $FFFF;
      If DrPh < 32768 Then S := S + Dr Else S := S - Dr;
    End;
    For J := 0 To NVoice - 1 Do
      If VPos[J] < VEnd[J] Then
      Begin
        S := S + SndBuf[VPos[J]] * VVol[J] Div 4;
        Inc(VPos[J]);
      End;
    S := Clamp(S, -127, 127) * 200;
    P := LongInt(@Ring) + ((Fed + I) Mod RingS) * 16;
    For Ph := 1 To 4 Do
    Begin
      E := LastS + (S - LastS) * Ph Div 4;
      WrW(P, E And $FFFF); WrW(P + 2, E And $FFFF);
      P := P + 4;
    End;
    LastS := S;
  End;
End;

Procedure SndPump;
Var Played, Target, N, Lim, Now : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  Played := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  If Played < 0 Then
  Begin
    StreamOn := 0;
    Exit;
  End;
  Played := Played Div 16;
  Now := KTicks;
  Target := (Now - SndT0) * (SndRate Div 25) Div 40 + 2400;
  If Target < Played + 1600 Then
  Begin
    Target := Played + 1600;
    SndT0 := Now - (Target - 2400) * 40 Div (SndRate Div 25);
  End;
  Lim := Played + RingS - 256;
  If Target > Lim Then
  Begin
    Target := Lim;
    SndT0 := Now - (Target - 2400) * 40 Div (SndRate Div 25);
  End;
  N := Target - Fed;
  If N > 2000 Then N := 2000;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  End;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0);
  StreamOn := 0;
End;

Procedure SndStart;
Begin
  If StreamOn <> 0 Then Exit;
  Fed := 0;
  If ((SoundOn = 0) And (MusicOn = 0)) Or (TestMode <> 0) Or (FnStream = 0) Then Exit;
  FillChar(Ring, RingBytes, 0); LastS := 0;
  Synth(1600);
  Fed := 1600;
  SndT0 := KTicks;
  SndErr := DllCall5(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2);
  If SndErr = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall(FnFeed, Fed * 16, 0, 0, 0);
  End;
End;

{ bruitage N : dans le flux (une voix libre), sinon MDMPLAY seul }
Procedure PlaySnd(N, Vol : LongInt);
Var J, Best, I : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (N < 0) Or (N >= NSnd) Then Exit;
  If SndLen[N] = 0 Then Exit;
  If StreamOn <> 0 Then
  Begin
    Best := 0;
    For J := 0 To NVoice - 1 Do
      If VPos[J] >= VEnd[J] Then Best := J
      Else If (VPos[Best] < VEnd[Best]) And (VEnd[J] - VPos[J] < VEnd[Best] - VPos[Best]) Then Best := J;
    VPos[Best] := SndOfs[N]; VEnd[Best] := SndOfs[N] + SndLen[N]; VVol[Best] := Vol;
  End
  Else If FnPlay <> 0 Then
  Begin
    For I := 0 To MinI(SndLen[N], SizeOf(Play8)) - 1 Do Play8[I] := 128 + SndBuf[SndOfs[N] + I] * Vol Div 4;
    Dummy := DllCall5(FnPlay, LongInt(@Play8), MinI(SndLen[N], SizeOf(Play8)), SndRate, 8, 1);
  End;
End;

Procedure SndHook(N, Who : LongInt);
Var D : LongInt;
Begin
  { demonstration : les memes bruitages, un peu moins forts }
  If (Who = R.Me) Or (Who = -1) Then PlaySnd(N, 4 - Ord(DemoOn <> 0))
  Else If (Who >= 0) And (Who < MaxK) Then
  Begin
    D := (AbsI(K[Who].X - K[R.Me].X) + AbsI(K[Who].Y - K[R.Me].Y)) Div QU;
    If D < 60 Then PlaySnd(N, 3) Else If D < 140 Then PlaySnd(N, 1);
  End
  Else If Who = -2 Then PlaySnd(N, 1);
End;

Procedure RumbleHook(N : LongInt);
Begin
  Case N Of
    RB_HIT : PadRumble(45000, 55000, 10, 1);
    RB_WALL : PadRumble(30000, 10000, 4, 0);
    RB_BOOST : PadRumble(0, 30000, 8, 0);
    RB_FALL : PadRumble(50000, 50000, 14, 1);
    RB_BUMP : PadRumble(20000, 20000, 4, 0);
    RB_WIN : PadRumble(30000, 30000, 12, 1);
  End;
End;

Procedure MusicHook(N : LongInt);
Begin
  Case N Of
    -1 : If Tune <> 4 Then TuneStart(4);
    -2 : TuneStart(5);
    -3 : Tune := -1;
  Else
    TuneStart(TuneOf(N));
  End;
End;

{ ==================================================================== }
{ Options et records : LORENZOK.INI ; fantomes : LORENZOK.F01 a F16,    }
{ a cote de LORENZOK.EXE                                                }
{ ==================================================================== }

Function ExeDir : String;
Var S : String; I : LongInt;
Begin
  S := ParamStr(0);
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
  If I > 0 Then ExeDir := Copy(S, 1, I) Else ExeDir := 'C:\';
End;

Procedure IniPut(S : String);
Var I : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
    If IniLen < SizeOf(IniBuf) Then
    Begin
      IniBuf[IniLen] := Ord(S[I]);
      Inc(IniLen);
    End;
End;

Procedure SaveIniHook;
Var H, Act, I : LongInt; S : String;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  IniLen := 0;
  IniPut('[Lorenzo Kart]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Musique=' + IStr(MusicOn));
  IniPut('Cylindree=' + IStr(CCSelM));
  IniPut('Pilote=' + IStr(PilSelM));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('Images=' + IStr(ShowFps));
  IniPut('ReseauPilote=' + IStr(NsPil));
  IniPut('ReseauCircuit=' + IStr(NsTrk));
  IniPut('ReseauTours=' + IStr(NsLaps));
  IniPut('ReseauCylindree=' + IStr(NsCC));
  IniPut('ReseauJoueurs=' + IStr(NsMax));
  IniPut('ReseauOrdinateur=' + IStr(NsFill));
  For I := 0 To NTr - 1 Do
    If RecTime[I] > 0 Then IniPut('Record' + ZStr(I + 1, 2) + '=' + IStr(RecTime[I]) + ',' + IStr(RecLap[I]) + ',' +
                                  IStr(RecPil[I]));
  S := '';
  For I := 0 To 11 Do S := S + Chr(48 + CupBest[I]);
  IniPut('Coupes=' + S);
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

{ nombre suivant d'une liste "a,b,c" }
Function NextNum(Var S : String) : LongInt;
Var Q, V, Er : LongInt;
Begin
  Q := Pos(',', S);
  If Q = 0 Then Q := Length(S) + 1;
  Val(Copy(S, 1, Q - 1), V, Er);
  If Er <> 0 Then V := 0;
  S := Copy(S, Q + 1, 200);
  NextNum := V;
End;

Procedure IniLine(S : String);
Var Key, V1 : String; P, V, Er, I : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For I := 1 To Length(Key) Do Key[I] := UpCase(Key[I]);
  V1 := Copy(S, P + 1, 80);
  If (Copy(Key, 1, 6) = 'RECORD') And (Length(Key) = 8) Then
  Begin
    Val(Copy(Key, 7, 2), I, Er);
    If (Er <> 0) Or (I < 1) Or (I > NTr) Then Exit;
    RecTime[I - 1] := MaxI(0, NextNum(V1)); RecLap[I - 1] := MaxI(0, NextNum(V1));
    RecPil[I - 1] := Clamp(NextNum(V1), 0, NPil - 1);
    Exit;
  End;
  If Key = 'COUPES' Then
  Begin
    For I := 0 To 11 Do
      If I < Length(V1) Then CupBest[I] := Clamp(Ord(V1[I + 1]) - 48, 0, 3);
    Exit;
  End;
  Val(V1, V, Er);
  If Er <> 0 Then Exit;
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MUSIQUE' Then MusicOn := Ord(V <> 0)
  Else If Key = 'CYLINDREE' Then CCSelM := Clamp(V, 0, 2)
  Else If Key = 'PILOTE' Then PilSelM := Clamp(V, 0, NPil - 1)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'IMAGES' Then ShowFps := Ord(V <> 0)
  Else If Key = 'RESEAUPILOTE' Then NsPil := Clamp(V, 0, NPil - 1)
  Else If Key = 'RESEAUCIRCUIT' Then NsTrk := Clamp(V, 0, NTr - 1)
  Else If Key = 'RESEAUTOURS' Then NsLaps := Clamp(V, 1, 9)
  Else If Key = 'RESEAUCYLINDREE' Then NsCC := Clamp(V, 0, 2)
  Else If Key = 'RESEAUJOUEURS' Then NsMax := Clamp(V, 2, MaxK)
  Else If Key = 'RESEAUORDINATEUR' Then NsFill := Ord(V <> 0);
End;

Procedure LoadIni;
Var H, Act, I : LongInt; S : String;
Begin
  H := 0; Act := 0; IniLen := 0;
  If NoIni <> 0 Then Exit;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  S := '';
  For I := 0 To IniLen Do
    If (I = IniLen) Or (IniBuf[I] = 13) Or (IniBuf[I] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 120 Then S := S + Chr(IniBuf[I]);
End;

Function GhostName(Trk : LongInt) : String;
Begin
  GhostName := ExeDir + 'LORENZOK.F' + ZStr(Trk + 1, 2);
End;

{ fantome : 'LKF1', pilote, temps, longueur, entrees (paires code, nombre) }
Procedure SaveGhostHook(Trk : LongInt);
Var H, Act : LongInt; Hd : Array[0..15] Of Byte;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Or (RecLen <= 0) Then Exit;
  Hd[0] := Ord('L'); Hd[1] := Ord('K'); Hd[2] := Ord('F'); Hd[3] := Ord('1');
  WrL(LongInt(@Hd) + 4, K[0].Pil); WrL(LongInt(@Hd) + 8, RecTime[Trk]); WrL(LongInt(@Hd) + 12, RecLen);
  H := 0; Act := 0;
  If DosOpen(Z(GhostName(Trk)), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@Hd), 16, LongInt(@Act));
  Dummy := DosWrite(H, LongInt(@RecBuf), RecLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure LoadGhostHook(Trk, Pil : LongInt);
Var H, Act, N : LongInt; Hd : Array[0..15] Of Byte;
Begin
  GhOn := 0; GhLen := 0;
  H := 0; Act := 0;
  If DosOpen(Z(GhostName(Trk)), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  N := 0;
  If (DosRead(H, LongInt(@Hd), 16, LongInt(@N)) = 0) And (N = 16) And (Hd[0] = Ord('L')) And (Hd[3] = Ord('1')) Then
  Begin
    GhPil := Clamp(RdL(LongInt(@Hd) + 4), 0, NPil - 1);
    GhTime := RdL(LongInt(@Hd) + 8);
    N := Clamp(RdL(LongInt(@Hd) + 12), 0, GhMax);
    Act := 0;
    If (DosRead(H, LongInt(@GhBuf), N, LongInt(@Act)) = 0) And (Act = N) And (N > 0) Then
    Begin
      GhLen := N; GhOn := 1;
    End;
  End;
  Dummy := DosClose(H);
End;

{ ==================================================================== }
{ Fenetre : recopie de l'image, barre d'etat                            }
{ ==================================================================== }

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  FillChar(Bmi24, SizeOf(Bmi24), 0);
  WrL(LongInt(@Bmi24), 16);
  WrL(LongInt(@Bmi24) + 4, BW);
  WrL(LongInt(@Bmi24) + 8, BH);
  WrW(LongInt(@Bmi24) + 12, 1);
  WrW(LongInt(@Bmi24) + 14, 24);
  PalDirty := 1;
End;

{ profondeur de l'ecran : 24 bits par point des 15 bits par point }
Procedure InitOut;
Var Hdc : LongInt;
Begin
  Out24 := 0; Buf24 := 0; ScrBpp := 4;
  Hdc := WinOpenWindowDC(Client);
  If Hdc <> 0 Then
    If DevQueryCaps(Hdc, 16, 1, LongInt(@ScrBpp)) = 0 Then ScrBpp := 4;
  If ScrBpp >= 15 Then
    If DosAllocMem(LongInt(@Buf24), BW * BH * 3 + 16, $13) = 0 Then Out24 := 1 Else Buf24 := 0;
End;

{ les 16 couleurs de base de PM sont converties par PMGPI vers celles du
  VGA dans une image de 24 bits : une couleur de la palette qui tombe
  exactement sur l'une d'elles est decalee d'un cran de bleu }
Function NoPmColor(C : LongInt) : LongInt;
Begin
  C := C And $FFFFFF;
  Case C Of
    $FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000, $808080, $000080, $800000, $800080,
    $008000, $008080, $808000, $CCCCCC : C := C Xor 1;
  End;
  NoPmColor := C;
End;

{ palette de l'image (BGR) }
Procedure PalToBmi;
Var I, C : LongInt;
Begin
  If PalDirty = 0 Then Exit;
  For I := 0 To 255 Do
  Begin
    C := Pal[I];
    Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := (C Shr 8) And 255; Bmi[18 + I * 4] := (C Shr 16) And 255;
    Bmi[19 + I * 4] := 0;
  End;
  PalDirty := 0;
End;

Procedure BlitAll(H : LongInt);
Var P : Array[0..7] Of LongInt;
    I, A : LongInt;
    PL : ^LongInt;
Begin
  If (Out24 <> 0) And (PalDirty <> 0) Then
    For I := 0 To 255 Do Lut24[I] := NoPmColor(Pal[I]);
  PalToBmi;
  P[0] := OX; P[1] := CH - OY - BH; P[2] := OX + BW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := BW; P[7] := BH;
  If Out24 <> 0 Then
  Begin
    { BW * 3 est un multiple de 4 : pas de bourrage en bout de rangee ;
      chaque point ecrit 4 octets, le suivant recouvre le quatrieme }
    A := Buf24;
    For I := 0 To BW * BH - 1 Do
    Begin
      PL := Pointer(A);
      PL^ := Lut24[Fb[I]];
      A := A + 3;
    End;
    Dummy := GpiDrawBits(H, Buf24, LongInt(@Bmi24), 4, LongInt(@P), $CC, 0);
  End
  Else Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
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
  If PadMsgT > 0 Then StMsg := PadMsg
  Else If DemoOn <> 0 Then StMsg := 'D'#130'monstration : une touche ram'#138'ne au titre.'
  Else If Paused <> 0 Then StMsg := 'Pause : '#144'chap pour reprendre, Entr'#130'e pour choisir.'
  Else If (NetRole <> 0) And (ChatOn <> 0) Then StMsg := 'Message aux joueurs : Entr'#130'e l''envoie, '#144'chap l''annule.'
  Else If (NetRole <> 0) And (Scr <> SC_RESULT) Then
  Begin
    If NetRole = 1 Then StMsg := 'R'#130'seau (h'#147'te)' Else StMsg := 'R'#130'seau';
    StMsg := StMsg + ' - T : message aux joueurs   '#144'chap : quitter la course';
  End
  Else If NetRole <> 0 Then StMsg := 'Entr'#130'e : fin de la course en r'#130'seau.'
  Else
    Case Scr Of
      SC_TITLE : StMsg := 'Fl'#138'ches et Entr'#130'e : mode de jeu   D : d'#130'monstration   F1 : r'#138'gles';
      SC_CC, SC_PILOT, SC_CUP, SC_TRACK : StMsg := 'Fl'#138'ches : choisir   Entr'#130'e : valider   '#144'chap : revenir';
      SC_INTRO : StMsg := 'Entr'#130'e : partir tout de suite.';
      SC_RACE :
        If PadReady Then StMsg := 'A acc'#130'l'#130'rer, B freiner, RB d'#130'raper, X objet, Menu pause'
        Else StMsg := 'Haut acc'#130'l'#130'rer, Bas freiner, Espace d'#130'raper, Ctrl objet, '#144'chap pause';
      SC_RESULT, SC_STAND, SC_PODIUM : StMsg := 'Entr'#130'e : continuer.';
    Else
      StMsg := '';
    End;
  If (ShowFps <> 0) And (Scr = SC_RACE) Then
    StMsg := IStr(Fps) + ' images par seconde ; dessin : ' + IStr(DrawMs) + ' ms, copie : ' + IStr(BlitMs) +
             ' ms (' + IStr(ScrBpp) + ' bits)';
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - StatH, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - StatH + 1, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - StatH + 3, StMsg, CLR_BLACK, CLR_PALEGRAY);
  LastMsg := StMsg;
End;

{ rendu de l'ecran courant et recopie (hors de WM_PAINT) }
Procedure Frame1;
Var T0, T1 : LongInt;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If Dirty <> 0 Then
  Begin
    T0 := KTicks;
    AppDraw;
    T1 := KTicks;
    Dirty := 0;
    Inc(FpsN);
    Hps := WinGetPS(Client);
    If Hps = 0 Then Exit;
    BlitAll(Hps);
    DrawAcc := DrawAcc + T1 - T0; BlitAcc := BlitAcc + KTicks - T1;
  End
  Else
  Begin
    Hps := WinGetPS(Client);
    If Hps = 0 Then Exit;
  End;
  SetMsg;
  If StMsg <> LastMsg Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  FBar(0, 0, OX - 3, CH - 1, CLR_PALEGRAY);
  FBar(OX + BW + 2, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  FBar(0, 0, CW - 1, OY - 3, CLR_PALEGRAY);
  FBar(0, OY + BH + 2, CW - 1, CH - StatH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  BlitAll(Hps);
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
Var I : LongInt;
Begin
  SetMark(CM_DEMO, DemoOn <> 0); SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0);
  SetMark(CM_PAUSE, Paused <> 0); SetMark(CM_FPS, ShowFps <> 0);
  For I := 0 To 2 Do SetMark(CM_CC1 + I, CCSelM = I);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For I := 0 To 3 Do SetMark(CM_PAD1 + I, PadIdx = I);
End;

{ cadence de repetition du clavier : rapide pendant la course (si le
  noyau ne dit pas quand les fleches sont relachees), rendue ensuite }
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

Function KD(Sc : LongInt) : Boolean;
Begin
  KD := KrnKbdCtl(10, Sc) = 1;
End;

{ entrees du joueur : touches tenues (KrnKbdCtl 10 ; fleches = E0h + code),
  ou repetition du clavier si le noyau ne connait pas les fleches }
Function PlayerIn : LongInt;
Var B, I : LongInt;
Begin
  B := 0;
  If (E0Ok <> 0) Then
  Begin
    If KD($C8) Or KD($48) Then B := B Or IB_ACC;
    If KD($D0) Or KD($50) Then B := B Or IB_BRAKE;
    If KD($CB) Or KD($4B) Then B := B Or IB_L;
    If KD($CD) Or KD($4D) Then B := B Or IB_R;
  End
  Else
  Begin
    If KeyHold[0] > 0 Then B := B Or IB_ACC;
    If KeyHold[1] > 0 Then B := B Or IB_BRAKE;
    If KeyHold[2] > 0 Then B := B Or IB_L;
    If KeyHold[3] > 0 Then B := B Or IB_R;
    For I := 0 To 3 Do
      If KeyHold[I] > 0 Then Dec(KeyHold[I]);
  End;
  { touches sans E0h : toujours connues }
  If KD($2D) Then B := B Or IB_ACC;                       { X }
  If KD($2C) Then B := B Or IB_BRAKE;                     { W (Z en QWERTY) }
  If KD($39) Or KD($2A) Or KD($36) Then B := B Or IB_HOP; { Espace, Maj }
  If KD($1D) Or KD($9D) Then B := B Or IB_ITEM;           { Ctrl }
  B := B Or PadIn;
  If (B And (IB_L Or IB_R)) = (IB_L Or IB_R) Then B := B And Not (IB_L Or IB_R);
  PlayerIn := B;
End;

Function GpZStr(Ofs : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := ''; I := 0;
  While (I < 63) And (GpInf[Ofs + I] <> 0) Do
  Begin
    S := S + Chr(GpInf[Ofs + I]);
    Inc(I);
  End;
  GpZStr := S;
End;

Procedure PadStatus;
Var Rv, N, Cn : LongInt;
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
  Rv := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (Rv = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := DllCall(FnCount, 0, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis'#130'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch'#130'e et pr'#136'te.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' branch'#130'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (DllCall(FnInfo, PadIdx, LongInt(@GpInf), 0, 0) = 0) Then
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
  PadConn := 0; PadPrev := 0; PadIn := 0; PadRep := 0; PadDir := 0;
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Lorenzo Kart : huit pilotes de l''univers de Lorenzo font la course sur 16 circuits (4 coupes de 4 ' +
       'circuits) et se battent dans 4 ar'#138'nes.' + Chr(10) + Chr(10));
  LAdd('Grand Prix : 4 courses de 5 tours ; places 1 a 4 : 9, 6, 3 et 1 points. Les trois premiers du ' +
       'classement montent sur le podium (coupe d''or, d''argent, de bronze). 50, 100 ou 150 cc.' + Chr(10) + Chr(10));
  LAdd('Contre la montre : seul, avec 3 pompes turbo ; le meilleur temps est enregistr'#130' et son fant'#147'me ' +
       'court avec vous la fois suivante. Course libre : une course contre les 7 autres. Bataille : 3 bulles ' +
       'par kart ; chaque objet re'#135'u en cr'#138've une ; le dernier kart avec des bulles gagne.' + Chr(10) + Chr(10));
  LAdd('Au d'#130'part, acc'#130'l'#130'rez quand le 2e feu s''allume : d'#130'part canon (trop t'#147't : moteur noy'#130'). ' +
       'Les pi'#138'ces (10 au plus) augmentent la vitesse de pointe ; un choc en fait perdre. Les blocs dor'#130's ' +
       'donnent un objet, d''autant meilleur qu''on est loin derri'#138're.' + Chr(10) + Chr(10));
  LAdd('D'#130'rapage : sautez (Espace) en tournant et gardez Espace : les '#130'tincelles bleues puis orange ' +
       'donnent un mini-turbo au l'#131'cher. Herbe et sable ralentissent ; tomber dans l''eau, la lave ou le ' +
       'vide co'#150'te du temps : le Martinet ram'#138'ne le kart.' + Chr(10) + Chr(10));
  LAdd('En r'#130'seau (Partie -> Jouer en r'#130'seau) : de 2 '#133' 8 joueurs par le Serveur de jeux ; l''h'#147'te ' +
       'choisit le circuit, les tours et la cylindr'#130'e, et son poste fait la course pour tous. Un joueur qui ' +
       'part est remplac'#130' par l''ordinateur. T : message aux joueurs ; '#144'chap : quitter.');
  Dummy := LMsgBox('Lorenzo Kart - R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Clavier :' + Chr(10) + '  Haut (ou X) : acc'#130'l'#130'rer' + Chr(10) + '  Bas (ou W) : freiner, reculer' +
       Chr(10) + '  Gauche, Droite : tourner' + Chr(10) + '  Espace (ou Maj) : sauter ; tenu en tournant : d'#130'raper' +
       Chr(10) + '  Ctrl : lancer l''objet (aussi : arr'#136'ter la roulette)' + Chr(10));
  LAdd('  '#144'chap ou P : pause ; D : d'#130'monstration ; F1 : r'#138'gles' + Chr(10) +
       '  En r'#130'seau : T message aux joueurs, '#144'chap quitter la course' + Chr(10) +
       '  Menus de l''image : fl'#138'ches, Entr'#130'e, '#144'chap' + Chr(10) + Chr(10));
  LAdd('Manette (menu Manette) : stick ou croix : tourner ; A ou g'#131'chette droite : acc'#130'l'#130'rer ; ' +
       'B ou g'#131'chette gauche : freiner ; RB ou LB : sauter, d'#130'raper ; X ou Y : objet ; Menu : pause ; ' +
       'Affichage : retour. Vibrations aux chocs, chutes et turbos.');
  Dummy := LMsgBox('Lorenzo Kart - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowCast;
Var I : LongInt;
Begin
  LClr;
  LAdd('Pilotes :' + Chr(10));
  For I := 0 To NPil - 1 Do LAdd('  ' + PilName[I] + ' : ' + PilWho[I] + Chr(10));
  LAdd(Chr(10) + 'Objets :' + Chr(10) + '  Flaque de cambouis : pos'#130'e derri'#138're, fait d'#130'raper' + Chr(10) +
       '  '#144'crou : lanc'#130' droit, rebondit sur les murs' + Chr(10) +
       '  Cl'#130' '#133' molette : poursuit le kart devant' + Chr(10));
  LAdd('  Boulon br'#150'lant : vole vers le premier et explose' + Chr(10) + '  Pompe turbo : acc'#130'l'#130'ration' +
       Chr(10) + '  Ressort : grand saut par-dessus tout' + Chr(10) + '  '#144'toile : invincible et plus rapide' +
       Chr(10) + '  '#144'clair de Cumulo : r'#130'tr'#130'cit tous les autres' + Chr(10));
  LAdd('  Rat voleur : rend invisible et vole l''objet du premier' + Chr(10) + '  Pi'#138'ces : deux pi'#138'ces de plus');
  Dummy := LMsgBox('Lorenzo Kart - Pilotes et objets', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRecords;
Var I : LongInt; S : String;
Begin
  LClr;
  LAdd('Contre la montre (temps total, meilleur tour) :' + Chr(10));
  For I := 0 To NTr - 1 Do
  Begin
    If RecTime[I] > 0 Then S := TimeStr(RecTime[I]) + ', ' + TimeStr(RecLap[I]) + ' (' + PilName[RecPil[I]] + ')'
    Else S := '-';
    LAdd('  ' + TrkName[I] + ' : ' + S + Chr(10));
  End;
  LAdd(Chr(10) + 'Coupes (50 / 100 / 150 cc) :' + Chr(10));
  For I := 0 To 3 Do
    LAdd('  ' + CupName[I] + ' :' + Stars(CupBest[I * 3]) + ' /' + Stars(CupBest[I * 3 + 1]) + ' /' +
         Stars(CupBest[I * 3 + 2]) + Chr(10));
  Dummy := LMsgBox('Lorenzo Kart - Records', MB_OK Or MB_INFORMATION);
End;

Procedure MenuGo(Mode : LongInt);
Begin
  DemoOn := 0; Paused := 0;
  If BgOk = 0 Then MakeBg(0);
  PlayMode := Mode;
  If (Mode = GM_GP) Or (Mode = GM_VS) Then GoScr(SC_CC) Else GoScr(SC_PILOT);
End;

{ ==================================================================== }
{ Course en reseau : Serveur de jeux (GAMENET.DLL, GAMESRV, TCP 7700)    }
{ ==================================================================== }
{ Partie -> Jouer en reseau... ouvre d'abord la boite grise des reglages
  (pilote ; circuit, tours et cylindree de l'hote ; nombre de joueurs ;
  places vides prises par l'ordinateur), puis la boite "Jouer en ligne"
  de GAMENET.DLL (serveur, port, joueur, liste des salons du serveur,
  Partie rapide, Nouveau salon, Rejoindre). Le salon cree porte le nom
  du circuit et du nombre de tours.

  Qui fait autorite : le poste de l'hote du salon (place de l'hote) fait
  toute la simulation (karts, IA, blocs, objets lances, collisions,
  tours, places, arrivee), comme dans ZeroSpace, Hockey et Immopolis ; le
  Serveur de jeux ne fait que relayer les paquets (il ne lit pas les
  donnees du jeu). Les autres postes envoient leurs commandes et
  affichent l'etat recu de l'hote.

  Paquets (donnees des trames DATA de GNP/1, 1023 octets au plus) :
    'H' invite -> hote : version, pilote choisi (toutes les 0,5 s jusqu'a 'C')
    'W' hote -> tous   : version, circuit, tours, cylindree, ordinateur,
                         places, compte a rebours, puis pilote et pret de
                         chaque place (salle d'attente, toutes les 0,5 s)
    'C' hote -> tous   : version, circuit, tours, cylindree, karts, graine,
                         puis pour chaque kart : pilote, place du salon
                         (255 : ordinateur), place sur la grille (depart)
    'I' invite -> hote : numero de la commande, puis les 4 dernieres
                         commandes (redondance) : une par pas de 30 ms
    'S' hote -> chaque invite (tous les 2 pas, 3 au-dela de 4 invites) :
                         temps, etat de la course, numero de la derniere
                         commande appliquee, le kart complet du joueur,
                         puis les autres karts (position, angle, vitesse,
                         etats, objet, tour, place, arrivee), les blocs et
                         pieces presents, les bruitages, les objets lances
  L'hote applique les commandes d'un invite dans l'ordre (file de 16) :
  une par pas. L'invite prevoit son propre kart (meme KartStep, sans
  objet lance) et, a chaque etat recu, repart du kart de l'hote en
  rejouant ses commandes pas encore appliquees (petit ecart lisse a
  l'affichage) ; les autres karts sont interpoles entre deux etats.
  Un joueur qui part : l'ordinateur prend son kart. L'hote qui part :
  la course s'arrete chez les autres. }

Const
  NET_DENIED = $83; NET_BYE = $8F; NET_PEERLEFT = $93; NET_DATA = $A0; NET_CHAT = $A3;
  NetVer = 1;
  NetGame = 'LORENZOK';
  WM_CONTROL = $0030;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; CBS_DROPDOWNLIST = 4;
  SS_TEXT = 1; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  VK_TAB = $06; VK_BACKTAB = $07;
  idNPil = 501; idNTrk = 502; idNLaps = 503; idNCC = 504; idNMax = 505; idNFill = 506; idNOk = 510; idNCancel = 511;
  NdW = 456; NdH = 316;

Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';

Var
  NetMod, FnLobby, FnLobbyEx, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer, FnChat : LongInt;
  NetCBuf : Array[0..63] Of Byte;            { paquet 'C' (renvoye a un invite qui ne l'a pas eu) }
  NetCLen : LongInt;
  NetH, NetOn, NetMe, NetHostSl, NetSlots, NetE, NetResSent, NetSeed, NetTick, NetPos : LongInt;
  NetBuf, RxB : Array[0..1023] Of Byte;
  NetInf : Array[0..8] Of LongInt;
  { salle d'attente }
  NwT, NwStartT, NwGotC : LongInt;
  { places du salon <-> karts }
  SlotK : Array[0..MaxK - 1] Of LongInt;
  KSlot : Array[0..MaxK - 1] Of LongInt;
  { hote : file des commandes de chaque kart d'un invite }
  InQ, InQS : Array[0..MaxK - 1, 0..15] Of LongInt;
  InHead, InCnt, InLast, InAck, InCur : Array[0..MaxK - 1] Of LongInt;
  { invite : commandes envoyees, etats recus (4 derniers), prevision }
  GSeq, GGotS, GGotRec, GPred, GDisp, GOffX, GOffY, GOldLap : LongInt;
  GHist : Array[0..63] Of LongInt;
  SnT : Array[0..3] Of LongInt;
  SnX, SnY, SnZ, SnA, SnMA : Array[0..3, 0..MaxK - 1] Of LongInt;
  SnN, SnLast : LongInt;
  EnVX, EnVY : Array[0..MaxEnt - 1] Of LongInt;
  NetRec : TKart;
  { boite des reglages }
  NdFr, NdCl, NdDone, NdRes, NNdCtl : LongInt;
  NdCtl : Array[0..11] Of LongInt;

Procedure NetLoad;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  FnLobby := ProcOf(NetMod, 'GNLOBBY'); FnLobbyEx := ProcOf(NetMod, 'GNLOBBYEX');
  FnSend := ProcOf(NetMod, 'GNSEND'); FnNext := ProcOf(NetMod, 'GNNEXT');
  FnNInfo := ProcOf(NetMod, 'GNINFO'); FnResult := ProcOf(NetMod, 'GNRESULT'); FnNClose := ProcOf(NetMod, 'GNCLOSE');
  FnPeer := ProcOf(NetMod, 'GNPEERNAME'); FnChat := ProcOf(NetMod, 'GNCHAT');
  If (FnLobby = 0) Or (FnSend = 0) Or (FnNext = 0) Or (FnNInfo = 0) Or (FnNClose = 0) Then NetMod := 0;
End;

{ ---- ecriture et lecture des paquets ---- }
Procedure NWb(V : LongInt);
Begin
  If NetPos < 1023 Then
  Begin
    NetBuf[NetPos] := V And 255;
    Inc(NetPos);
  End;
End;

Procedure NWw(V : LongInt);
Begin
  NWb(V); NWb(V Shr 8);
End;

Procedure NWl(V : LongInt);
Begin
  NWw(V And $FFFF); NWw((V Shr 16) And $FFFF);
End;

Function NRb(Var P : LongInt) : LongInt;
Begin
  NRb := RxB[P];
  If P < 1023 Then Inc(P);
End;

Function NRw(Var P : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := NRb(P);
  NRw := A Or (NRb(P) Shl 8);
End;

Function NRsw(Var P : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := NRw(P);
  If V >= 32768 Then V := V - 65536;
  NRsw := V;
End;

Function NRl(Var P : LongInt) : LongInt;
Var A, B : LongInt;
Begin
  A := NRw(P); B := NRw(P);
  NRl := A Or (B Shl 16);
End;

Function NRsb(Var P : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := NRb(P);
  If V >= 128 Then V := V - 256;
  NRsb := V;
End;

Function B255(V : LongInt) : LongInt;
Begin
  B255 := Clamp(V, 0, 255);
End;

Procedure NetSendTo(Dst : LongInt);
Begin
  If (NetOn = 0) Or (NetH = 0) Or (NetPos <= 0) Then Exit;
  Dummy := DllCall(FnSend, NetH, Dst, LongInt(@NetBuf), NetPos);
End;

Function GetZS(P : LongInt; Max : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := ''; I := 0;
  While (I < Max) And (RdB(P + I) <> 0) Do
  Begin
    S := S + Chr(RdB(P + I));
    Inc(I);
  End;
  GetZS := S;
End;

{ couleur d'un joueur (messages) }
Function SlotCol(S : LongInt) : LongInt;
Begin
  Case S Mod 4 Of
    0 : SlotCol := C_HUDY;
    1 : SlotCol := C_LGRAY;
    2 : SlotCol := C_ORANGE;
  Else
    SlotCol := C_GREEN;
  End;
End;

{ ---- boite grise : reglages de la course en reseau ---- }

Function NdItem(Id : LongInt) : LongInt;
Begin
  NdItem := WinWindowFromID(NdCl, Id);
End;

Function NdMake(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C, G : LongInt;
Begin
  C := WinCreateWindow(NdCl, Cls, Z(T), WS_VISIBLE Or Style, X, NdH - YTop - H, W, H, NdCl, HWND_TOP, Id, 0, 0);
  If (NNdCtl < 12) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    NdCtl[NNdCtl] := C;
    Inc(NNdCtl);
  End;
  If (Cls = WC_STATIC) Or ((Cls = WC_BUTTON) And ((Style And BS_AUTOCHECKBOX) <> 0)) Then
  Begin
    G := CLR_PALEGRAY;
    Dummy := WinSetPresParam(C, 4, 4, LongInt(@G));
  End;
  NdMake := C;
End;

Procedure NdLbl(T : String; X, Y, W : LongInt);
Begin
  Dummy := NdMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0);
End;

Function NdCombo(Id, X, Y, W : LongInt) : LongInt;
Begin
  NdCombo := NdMake(WC_COMBOBOX, '', WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, X, Y, W, 22, Id);
End;

Procedure NdAdd(Id : LongInt; S : String);
Begin
  Dummy := WinSendMsg(NdItem(Id), LM_INSERTITEM, $FFFF, Z(S));
End;

Function NdSel(Id, Def : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := WinSendMsg(NdItem(Id), LM_QUERYSELECTION, -1, 0);
  If V < 0 Then V := Def;
  NdSel := V;
End;

Procedure NdOk;
Begin
  NsPil := Clamp(NdSel(idNPil, NsPil), 0, NPil - 1);
  NsTrk := Clamp(NdSel(idNTrk, NsTrk), 0, NTr - 1);
  NsLaps := Clamp(NdSel(idNLaps, NsLaps - 1) + 1, 1, 9);
  NsCC := Clamp(NdSel(idNCC, NsCC), 0, 2);
  NsMax := Clamp(NdSel(idNMax, NsMax - 2) + 2, 2, MaxK);
  NsFill := Ord(WinSendMsg(NdItem(idNFill), BM_QUERYCHECK, 0, 0) <> 0);
  NdRes := 1; NdDone := 1;
End;

Procedure NdKey(Fs, Vk : LongInt);
Var F, I, K0 : LongInt;
Begin
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) = 0 Then Exit;
  If (Vk = VK_TAB) Or (Vk = VK_BACKTAB) Then
  Begin
    If NNdCtl = 0 Then Exit;
    F := WinQueryFocus(HWND_DESKTOP);
    K0 := -1;
    For I := 0 To NNdCtl - 1 Do If NdCtl[I] = F Then K0 := I;
    If K0 < 0 Then K0 := 0
    Else If (Vk = VK_BACKTAB) Or ((Fs And KC_SHIFT) <> 0) Then K0 := (K0 - 1 + NNdCtl) Mod NNdCtl
    Else K0 := (K0 + 1) Mod NNdCtl;
    Dummy := WinSetFocus(HWND_DESKTOP, NdCtl[K0]);
  End
  Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then Dummy := WinPostMsg(NdCl, WM_COMMAND, idNOk, 0)
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(NdCl, WM_COMMAND, idNCancel, 0);
End;

Function NetDlgProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Ps : LongInt;
Begin
  NetDlgProc := 0;
  Case Msg0 Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Ps);
      End;
    WM_CHAR : NdKey(Lo16(Mp1), Hi16(Mp2));
    WM_COMMAND :
      Case Lo16(Mp1) Of
        idNOk : NdOk;
        idNCancel : Begin NdRes := 0; NdDone := 1; End;
      End;
    WM_CLOSE : Begin NdRes := 0; NdDone := 1; End;
  Else
    NetDlgProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ boite modale (minuterie du jeu arretee) : True si le joueur continue }
Function NetSetupDlg : Boolean;
Var Fl, I, X0, Y0 : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt; S : String;
Begin
  NetSetupDlg := False;
  If NdFr <> 0 Then Exit;
  Dummy := WinRegisterClass(Hab, Z('LORENZOKNET'), LongInt(@NetDlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  NdCl := 0; NNdCtl := 0; NdDone := 0; NdRes := 0;
  NdFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LORENZOKNET'), Z2('Lorenzo Kart - Jouer en r'#130'seau'), 0, 0, 0,
                             LongInt(@NdCl));
  If (NdFr = 0) Or (NdCl = 0) Then
  Begin
    If NdFr <> 0 Then Dummy := WinDestroyWindow(NdFr);
    NdFr := 0;
    Exit;
  End;
  Dummy := NdMake(WC_STATIC, 'Course de karts en r'#130'seau par le Serveur de jeux (GAMESRV) : de 2 '#133' 8 joueurs.',
                  SS_TEXT Or DT_WORDBREAK, 12, 8, 432, 34, 0);
  NdLbl('Votre pilote :', 12, 48, 150); Dummy := NdCombo(idNPil, 166, 48, 278);
  For I := 0 To NPil - 1 Do NdAdd(idNPil, PilName[I] + ' (' + PilWho[I] + ')');
  Dummy := NdMake(WC_STATIC, 'Si vous cr'#130'ez le salon (h'#147'te) :', SS_TEXT Or DT_VCENTER, 12, 80, 432, 22, 0);
  NdLbl('Circuit :', 28, 106, 134); Dummy := NdCombo(idNTrk, 166, 106, 278);
  For I := 0 To NTr - 1 Do NdAdd(idNTrk, IStr(I + 1) + '. ' + TrkName[I]);
  NdLbl('Tours :', 28, 134, 134); Dummy := NdCombo(idNLaps, 166, 134, 80);
  For I := 1 To 9 Do NdAdd(idNLaps, IStr(I));
  NdLbl('Cylindr'#130'e :', 260, 134, 92); Dummy := NdCombo(idNCC, 356, 134, 88);
  For I := 0 To 2 Do NdAdd(idNCC, CCName[I]);
  NdLbl('Joueurs :', 28, 162, 134); Dummy := NdCombo(idNMax, 166, 162, 80);
  For I := 2 To MaxK Do NdAdd(idNMax, IStr(I));
  Dummy := NdMake(WC_BUTTON, 'Places vides : pilotes de l''ordinateur', BS_AUTOCHECKBOX Or WS_TABSTOP, 28, 190, 416, 22,
                  idNFill);
  Dummy := NdMake(WC_STATIC, 'Si vous rejoignez un salon, ce sont les r'#138'glages de son h'#147'te. Ensuite : serveur, ' +
                  'joueur et salon dans la bo'#140'te Jouer en ligne.', SS_TEXT Or DT_WORDBREAK, 12, 218, 432, 52, 0);
  Dummy := NdMake(WC_BUTTON, 'Continuer...', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, 278, 120, 28, idNOk);
  Dummy := NdMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 140, 278, 90, 28, idNCancel);
  Dummy := WinSendMsg(NdItem(idNPil), LM_SELECTITEM, Clamp(NsPil, 0, NPil - 1), 1);
  Dummy := WinSendMsg(NdItem(idNTrk), LM_SELECTITEM, Clamp(NsTrk, 0, NTr - 1), 1);
  Dummy := WinSendMsg(NdItem(idNLaps), LM_SELECTITEM, Clamp(NsLaps, 1, 9) - 1, 1);
  Dummy := WinSendMsg(NdItem(idNCC), LM_SELECTITEM, Clamp(NsCC, 0, 2), 1);
  Dummy := WinSendMsg(NdItem(idNMax), LM_SELECTITEM, Clamp(NsMax, 2, MaxK) - 2, 1);
  If NsFill <> 0 Then Dummy := WinSendMsg(NdItem(idNFill), BM_SETCHECK, 1, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := NdW; Rc[3] := NdH;
  Dummy := WinCalcFrameRect(NdFr, LongInt(@Rc), 0);
  X0 := (WinQuerySysValue(HWND_DESKTOP, 20) - (Rc[2] - Rc[0])) Div 2; If X0 < 0 Then X0 := 0;
  Y0 := (WinQuerySysValue(HWND_DESKTOP, 21) - (Rc[3] - Rc[1])) Div 2; If Y0 < 0 Then Y0 := 0;
  Dummy := WinSetWindowPos(NdFr, HWND_TOP, X0, Y0, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, NdItem(idNPil));
  While NdDone = 0 Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      NdRes := 0;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(NdFr);
  NdFr := 0; NdCl := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  S := '';
  NetSetupDlg := NdRes <> 0;
End;

{ ---- debut, fin ---- }

{ nom du joueur d'une place du salon (GnPeerName) }
Function PeerName(Sl : LongInt) : String;
Var B : Array[0..63] Of Byte;
Begin
  PeerName := '';
  If (FnPeer = 0) Or (NetH = 0) Then Exit;
  FillChar(B, SizeOf(B), 0);
  If DllCall(FnPeer, NetH, Sl, LongInt(@B), 40) > 0 Then PeerName := Copy(GetZS(LongInt(@B), 40), 1, 16);
End;

Procedure NetClose;
Begin
  If (NetOn <> 0) And (NetH <> 0) Then Dummy := DllCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; NetOn := 0;
End;

{ quitter la course en reseau (retour au titre par l'appelant) }
Procedure NetLeave;
Var I : LongInt;
Begin
  NetClose;
  NetRole := 0; ChatOn := 0;
  For I := 0 To MaxK - 1 Do
  Begin
    KHum[I] := 0; KName[I] := '';
  End;
  For I := 0 To 3 Do ChatT[I] := 0;
End;

{ resultat au serveur : pointage = places gagnees, gagne si meilleur des
  joueurs humains (abandon : perdu) }
Var NetAband : LongInt;

Procedure NetSendResult;
Var I, Best, Sc, Oc : LongInt;
Begin
  If (NetOn = 0) Or (NetResSent <> 0) Or (FnResult = 0) Then Exit;
  NetResSent := 1;
  Best := 99;
  For I := 0 To R.NK - 1 Do
    If (KHum[I] <> 0) And (K[I].Place < Best) Then Best := K[I].Place;
  Sc := (R.NK + 1 - K[R.Me].Place) * 10;
  If (K[R.Me].Place <= Best) And (NetAband = 0) Then Oc := 1 Else Oc := 0;
  { abandon : ni victoire ni points (le serveur departage au pointage) }
  If NetAband <> 0 Then Sc := 0;
  Dummy := DllCall(FnResult, NetH, Sc, Oc, 0);
End;

{ la connexion est perdue ou l'hote est parti }
Procedure NetLost(S : String);
Var I : LongInt;
Begin
  If NetRole = 1 Then
  Begin
    { l'hote garde sa course : les joueurs distants deviennent des pilotes
      de l'ordinateur }
    NetClose;
    For I := 0 To R.NK - 1 Do
      If (KHum[I] <> 0) And (I <> R.Me) Then
      Begin
        K[I].Ai := 1; K[I].AiF := K[I].Skill; KHum[I] := 0;
      End;
    If (Scr = SC_RACE) Or (Scr = SC_INTRO) Then
    Begin
      NetRole := 0;
      SayMsg('Connexion perdue', C_RED, 90);
      Exit;
    End;
  End;
  If Scr = SC_RESULT Then
  Begin
    NetClose;
    Exit;
  End;
  NetLeave;
  BgOk := 0;
  GoTitle;
  Dirty := 1;
  Frame1;
  Dummy := Ask(S, 'Lorenzo Kart - course en r'#130'seau', MB_OK Or MB_INFORMATION);
End;

{ ---- salle d'attente ---- }

Procedure NetSendW;
Var I, C : LongInt;
Begin
  NetPos := 0;
  NWb(Ord('W')); NWb(NetVer); NWb(NwTrk); NWb(NwLaps); NWb(NwCC); NWb(NwFill); NWb(NwN);
  If NwStartT > 0 Then C := B255((NwStartT - NwT + 32) Div 33) Else C := 255;
  NWb(C);
  For I := 0 To NwN - 1 Do
  Begin
    NWb(NwPil[I]); NWb(NwOk[I]); NWb(NwOn[I]);
  End;
  NetSendTo(255);
End;

{ hote : le depart. Karts : les joueurs dans l'ordre des places, puis
  l'ordinateur ; grille : l'ordinateur devant, les joueurs derriere }
Procedure NetHostGo;
Var I, J, N, H, P, T, Ai0 : LongInt; Used, Grid : Array[0..MaxK - 1] Of LongInt;
Begin
  H := 0;
  For I := 0 To MaxK - 1 Do
  Begin
    SlotK[I] := -1; KSlot[I] := -1;
  End;
  For I := 0 To NwN - 1 Do
    If NwOn[I] <> 0 Then
    Begin
      SlotK[I] := H; KSlot[H] := I;
      Inc(H);
    End;
  If NwFill <> 0 Then N := MaxK Else N := MaxI(2, H);
  If N < H Then N := H;
  PlayMode := GM_VS;
  RaceStart(GM_VS, NwTrk, NwCC, NwPil[NetMe]);
  R.NK := N;
  R.Seed := (NetSeed And $7FFFFFFF) Or 1;
  RLaps := NwLaps; NetFinT := 0;
  { pilotes : chaque joueur garde le sien s'il est libre }
  For I := 0 To NPil - 1 Do Used[I] := 0;
  For I := 0 To H - 1 Do
  Begin
    P := Clamp(NwPil[KSlot[I]], 0, NPil - 1);
    J := 0;
    While (Used[P] <> 0) And (J < NPil) Do
    Begin
      P := (P + 1) Mod NPil; Inc(J);
    End;
    K[I].Pil := P; Used[P] := 1;
  End;
  P := 0;
  For I := H To N - 1 Do
  Begin
    While (P < NPil - 1) And (Used[P] <> 0) Do Inc(P);
    K[I].Pil := P; Used[P] := 1;
  End;
  { grille }
  Ai0 := N - H;
  For I := 0 To N - 1 Do
    If I < H Then Grid[I] := Ai0 + I Else Grid[I] := I - H;
  For I := H - 1 DownTo 1 Do
  Begin
    J := GRnd(I + 1);
    T := Grid[I]; Grid[I] := Grid[J]; Grid[J] := T;
  End;
  For I := N - 1 DownTo H + 1 Do
  Begin
    J := H + GRnd(I - H + 1);
    T := Grid[I]; Grid[I] := Grid[J]; Grid[J] := T;
  End;
  For I := 0 To MaxK - 1 Do
  Begin
    KHum[I] := 0; KName[I] := '';
  End;
  For I := 0 To N - 1 Do
  Begin
    PlaceKart(I, Grid[I]);
    If I < H Then
    Begin
      KHum[I] := 1; K[I].Ai := 0; KName[I] := NwName[KSlot[I]];
    End
    Else K[I].Ai := 1;
    InCnt[I] := 0; InHead[I] := 0; InLast[I] := 0; InAck[I] := 0; InCur[I] := 0;
  End;
  R.Me := SlotK[NetMe];
  If R.Me < 0 Then R.Me := 0;
  Places;
  For I := 0 To NOb - 1 Do ObK0[I] := Ob[I].K;
  { 'C' a tous }
  NetPos := 0;
  NWb(Ord('C')); NWb(NetVer); NWb(NwTrk); NWb(NwLaps); NWb(NwCC); NWb(N); NWl(R.Seed);
  For I := 0 To N - 1 Do
  Begin
    NWb(K[I].Pil);
    If I < H Then NWb(KSlot[I]) Else NWb(255);
    NWb(Grid[I]);
  End;
  NetSendTo(255);
  NetCLen := NetPos;
  Move(NetBuf, NetCBuf, NetPos);
  If H - 1 > 3 Then NetE := 3 Else NetE := 2;
  NetTick := 0; NetEvN := 0; NetResSent := 0;
  BuildTex; BuildPan; BuildMini;
  CamOn := 0; MsgT := 0; Paused := 0; NewRec := 0; NewLapRec := 0; BgOk := 0;
  For I := 0 To NPil - 1 Do LastPts[I] := 0;
  GoScr(SC_INTRO);
  MusicHook(TrTheme);
End;

{ invite : le depart decrit par l'hote }
Procedure NetGuestGo(N0 : LongInt);
Var P, I, N, Sl, G : LongInt;
Begin
  P := 1;
  If NRb(P) <> NetVer Then
  Begin
    NetLost('L''h'#147'te utilise une autre version de Lorenzo Kart.');
    Exit;
  End;
  FillChar(R, SizeOf(R), 0);
  R.Mode := GM_VS; PlayMode := GM_VS;
  R.Trk := Clamp(NRb(P), 0, NTr - 1); RLaps := Clamp(NRb(P), 1, 9); R.CC := Clamp(NRb(P), 0, 2);
  N := Clamp(NRb(P), 2, MaxK); R.Seed := NRl(P);
  NwTrk := R.Trk; NwLaps := RLaps; NwCC := R.CC; NwKnown := 1;
  NetFinT := 0;
  BuildTrack;
  FillChar(En, SizeOf(En), 0);
  FillChar(K, SizeOf(K), 0);
  R.NK := N;
  For I := 0 To MaxK - 1 Do
  Begin
    SlotK[I] := -1; KSlot[I] := -1; KHum[I] := 0; KName[I] := '';
  End;
  For I := 0 To N - 1 Do
  Begin
    K[I].Pil := Clamp(NRb(P), 0, NPil - 1);
    Sl := NRb(P); G := Clamp(NRb(P), 0, MaxK - 1);
    PlaceKart(I, G);
    K[I].Bubbles := 3;
    If Sl < MaxK Then
    Begin
      KHum[I] := 1; KSlot[I] := Sl; SlotK[Sl] := I; K[I].Ai := 0;
      KName[I] := NwName[Sl];
    End
    Else K[I].Ai := 1;
  End;
  R.Me := SlotK[NetMe];
  If R.Me < 0 Then R.Me := 0;
  R.St := RS_COUNT; R.T := 0;
  Places;
  For I := 0 To NOb - 1 Do ObK0[I] := Ob[I].K;
  NwGotC := 1;
  GSeq := 0; GGotS := 0; GGotRec := 0; GPred := 0; GDisp := 0; GOffX := 0; GOffY := 0; SnN := 0; SnLast := 0;
  GOldLap := 0; NetResSent := 0;
  For I := 0 To 63 Do GHist[I] := 0;
  BuildTex; BuildPan; BuildMini;
  CamOn := 0; MsgT := 0; Paused := 0; NewRec := 0; NewLapRec := 0; BgOk := 0;
  For I := 0 To NPil - 1 Do LastPts[I] := 0;
  GoScr(SC_INTRO);
  MusicHook(TrTheme);
End;

{ un pas de la salle d'attente }
Procedure NetWaitStep;
Var I, All : LongInt;
Begin
  Inc(NwT);
  If NetRole = 1 Then
  Begin
    All := 1;
    For I := 0 To NwN - 1 Do
      If (NwOn[I] <> 0) And (NwOk[I] = 0) Then All := 0;
    If (NwStartT = 0) And ((All <> 0) Or (NwT > 330)) Then NwStartT := NwT + 100;
    If NwStartT > 0 Then NwMsg := 'D'#130'part dans ' + IStr((NwStartT - NwT + 32) Div 33) + ' s...'
    Else NwMsg := 'En attente des pilotes...';
    If (NwT Mod 15) = 1 Then NetSendW;
    If (NwStartT > 0) And (NwT >= NwStartT) Then NetHostGo;
  End
  Else If NwGotC = 0 Then
  Begin
    If (NwT Mod 15) = 1 Then
    Begin
      NetPos := 0;
      NWb(Ord('H')); NWb(NetVer); NWb(NsPil);
      NetSendTo(NetHostSl);
    End;
  End;
End;

{ apres la boite Jouer en ligne : la salle d'attente }
Procedure NetBegin(H : LongInt);
Var I : LongInt;
Begin
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := DllCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; NetOn := 1;
  NetMe := NetInf[2]; NetHostSl := NetInf[7]; NetSlots := NetInf[4]; NetSeed := NetInf[5];
  If (NetSlots < 2) Or (NetSlots > MaxK) Then NetSlots := MaxK;
  If (NetMe < 0) Or (NetMe >= NetSlots) Then NetMe := 0;
  If (NetHostSl < 0) Or (NetHostSl >= NetSlots) Then NetHostSl := 0;
  If NetMe = NetHostSl Then NetRole := 1 Else NetRole := 2;
  NwN := NetSlots; NwMe := NetMe; NwHost := NetHostSl;
  For I := 0 To MaxK - 1 Do
  Begin
    NwName[I] := ''; NwOn[I] := 0; NwOk[I] := 0; NwPil[I] := I Mod NPil;
  End;
  For I := 0 To NwN - 1 Do
  Begin
    NwName[I] := PeerName(I);
    NwOn[I] := Ord(NwName[I] <> '');
  End;
  NwOn[NetMe] := 1;
  If NwName[NetMe] = '' Then NwName[NetMe] := 'Moi';
  NwPil[NetMe] := NsPil; NwOk[NetMe] := 1;
  If NetRole = 1 Then
  Begin
    NwTrk := NsTrk; NwLaps := NsLaps; NwCC := NsCC; NwFill := NsFill; NwKnown := 1;
  End
  Else
  Begin
    NwTrk := 0; NwLaps := 5; NwCC := 1; NwFill := 1; NwKnown := 0;
  End;
  NwT := 0; NwStartT := 0; NwGotC := 0; NwMsg := '';
  ChatOn := 0;
  For I := 0 To 3 Do
  Begin
    ChatL[I] := ''; ChatT[I] := 0;
  End;
  DemoOn := 0; Paused := 0;
  If NetRole = 1 Then AddChat('Vous '#136'tes l''h'#147'te de la course.', C_HUDY)
  Else AddChat('Vous avez rejoint le salon : l''h'#147'te choisit le circuit.', C_HUDY);
  If BgOk = 0 Then MakeBg(NsTrk);
  GoScr(SC_NETWAIT);
  MusicHook(-1);
End;

{ Partie -> Jouer en reseau... }
Procedure NetStart;
Var H : LongInt; S : String;
Begin
  If NetRole <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := Ask('La course en r'#130'seau demande GAMENET.DLL et le r'#130'seau TCP/IP (composant R'#130'seau de ' +
                 'l''installation).', 'Jouer en r'#130'seau', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  PadQuiet;
  TypeSet(False);
  Inc(InDlg);
  If Not NetSetupDlg Then
  Begin
    Dec(InDlg);
    Exit;
  End;
  SaveIniHook;
  S := Copy(TrkName[NsTrk], 1, 20) + ' ' + IStr(NsLaps) + 't ' + IStr(50 * (NsCC + 1)) + 'cc';
  PutZ(LongInt(@TxtBuf), S);
  If FnLobbyEx <> 0 Then H := DllCall5(FnLobbyEx, Frame, Z(NetGame), Z2('Lorenzo Kart'), NsMax, LongInt(@TxtBuf))
  Else H := DllCall(FnLobby, Frame, Z(NetGame), Z2('Lorenzo Kart'), NsMax);
  Dec(InDlg);
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  LastMs := KTicks; StepAcc := 0;
  If H <= 0 Then Exit;
  NetBegin(H);
End;

{ ---- hote : commandes recues, etat envoye ---- }

Procedure HostGotI(Fr, N : LongInt);
Var I, P, Sq, J, S, Q : LongInt; V : Array[0..3] Of LongInt;
Begin
  If (Fr < 0) Or (Fr >= MaxK) Or (N < 9) Then Exit;
  I := SlotK[Fr];
  If (I < 0) Or (I >= R.NK) Or (KHum[I] = 0) Then Exit;
  P := 1;
  Sq := NRl(P);
  For J := 0 To 3 Do V[J] := NRb(P) And 63;
  For J := 3 DownTo 0 Do
  Begin
    S := Sq - J;
    If (S > InLast[I]) And (InCnt[I] < 16) Then
    Begin
      Q := (InHead[I] + InCnt[I]) And 15;
      InQ[I, Q] := V[J]; InQS[I, Q] := S;
      Inc(InCnt[I]);
      InLast[I] := S;
    End;
  End;
End;

{ avant un pas de l'hote : une commande de chaque invite }
Procedure HostInputs;
Var I : LongInt;
Begin
  For I := 0 To R.NK - 1 Do
    If (KHum[I] <> 0) And (I <> R.Me) Then
    Begin
      { trop de retard : on rattrape (garder les 2 dernieres) }
      While InCnt[I] > 6 Do
      Begin
        InHead[I] := (InHead[I] + 1) And 15; Dec(InCnt[I]);
      End;
      If InCnt[I] > 0 Then
      Begin
        InCur[I] := InQ[I, InHead[I]]; InAck[I] := InQS[I, InHead[I]];
        InHead[I] := (InHead[I] + 1) And 15; Dec(InCnt[I]);
      End;
      K[I].Inp := InCur[I];
    End;
End;

{ etat de la course pour le joueur de la place Sl }
Procedure HostSendS(Sl : LongInt);
Var I, J, Kd, C, NP, B : LongInt;
Begin
  Kd := SlotK[Sl];
  If (Kd < 0) Or (Kd >= R.NK) Then Exit;
  NetPos := 0;
  NWb(Ord('S')); NWl(R.T); NWb(R.St); NWb(Ord(R.Out <> 0)); NWb(B255(R.EndT)); NWb(B255(R.ZapT)); NWb(R.NK);
  NWb(Kd); NWl(InAck[Kd]);
  Move(K[Kd], NetBuf[NetPos], SizeOf(TKart));
  NetPos := NetPos + SizeOf(TKart);
  For I := 0 To R.NK - 1 Do
    If I <> Kd Then
      With K[I] Do
      Begin
        NWl(X); NWl(Y); NWw(Z); NWw(A); NWw(MA); NWw(V); NWb(St); NWb(B255(T)); NWb(Drift And 255); NWb(B255(Charge));
        NWb(B255(Star)); NWb(B255(Small)); NWb(B255(Ghost)); NWb(B255(Invul)); NWb(B255(Boost)); NWb(Coins); NWb(Item);
        NWb(B255(Roul)); NWb(ICnt); NWb(B255(Lap)); NWb(Place); NWb(Fin); NWl(FinT); NWb(B255(Wrong)); NWb(Inp); NWb(Ai);
        NWb(Bubbles);
      End;
  { blocs, pieces, taupiots presents }
  NWb(NOb);
  For J := 0 To (NOb + 7) Div 8 - 1 Do
  Begin
    B := 0;
    For I := J * 8 To J * 8 + 7 Do
      If I < NOb Then
        Case Ob[I].K Of
          OB_BOX : If Ob[I].T = 0 Then B := B Or (1 Shl (I - J * 8));
          OB_MOLE : If Ob[I].T >= 0 Then B := B Or (1 Shl (I - J * 8));
          OB_NONE : ;
        Else
          B := B Or (1 Shl (I - J * 8));
        End;
    NWb(B);
  End;
  { bruitages }
  NWb(NetEvN);
  For I := 0 To NetEvN - 1 Do
  Begin
    NWb(NetEvS[I]);
    If NetEvW[I] < 0 Then NWb(255) Else NWb(NetEvW[I]);
  End;
  { objets lances et effets : d'abord les projectiles }
  NP := NetPos; NWb(0); C := 0;
  For J := 0 To 1 Do
    For I := 0 To MaxEnt - 1 Do
      If (En[I].K <> EK_NONE) And (NetPos + 17 <= 1016) Then
        If (J = 0) = ((En[I].K = EK_NUT) Or (En[I].K = EK_WRENCH) Or (En[I].K = EK_BOLT) Or (En[I].K = EK_OIL)) Then
          With En[I] Do
          Begin
            NWb(K); NWl(X); NWl(Y); NWw(Z); NWw(VX); NWw(VY); NWw(Clamp(T, 0, 65535));
            Inc(C);
          End;
  NetBuf[NP] := C;
  NetSendTo(Sl);
End;

{ apres un pas de l'hote : l'etat part aux invites tous les NetE pas (et
  a chaque pas une fois la course finie) }
Procedure HostSend;
Var I : LongInt;
Begin
  Inc(NetTick);
  If ((NetTick Mod NetE) = 0) Or (R.Out <> 0) Then
  Begin
    For I := 0 To R.NK - 1 Do
      If (KHum[I] <> 0) And (I <> R.Me) And (KSlot[I] >= 0) Then HostSendS(KSlot[I]);
    NetEvN := 0;
  End;
End;

{ ---- invite : etat recu, pas ---- }

Function OwnSndOk(N : LongInt) : Boolean;
Begin
  { les bruitages de son kart que la prevision ne produit pas }
  OwnSndOk := (N = SND_HIT) Or (N = SND_POP) Or (N = SND_BUMP) Or (N = SND_WIN) Or (N = SND_LOSE);
End;

Procedure GuestGotS(N : LongInt);
Var P, I, J, Kd, Ack, Sl, Nk, Ne, Ns, B, Ox, Oy, S, W, Lp : LongInt;
Begin
  If NwGotC = 0 Then Exit;
  P := 1;
  R.T := NRl(P); R.St := NRb(P); R.Out := NRb(P) And 1; R.EndT := NRb(P); R.ZapT := NRb(P);
  Nk := NRb(P);
  If Nk <> R.NK Then Exit;
  Kd := NRb(P); Ack := NRl(P);
  If Kd <> R.Me Then Exit;
  Sl := (SnLast + 1) And 3;
  If SnN = 0 Then Sl := 0;
  SnT[Sl] := R.T;
  { mon kart (complet) }
  Move(RxB[P], NetRec, SizeOf(TKart));
  P := P + SizeOf(TKart);
  Lp := K[R.Me].Lap;
  Ox := K[R.Me].X; Oy := K[R.Me].Y;
  If GPred <> 0 Then
  Begin
    K[R.Me] := NetRec;
    K[R.Me].Ai := 0;
    If (GSeq - Ack >= 0) And (GSeq - Ack < 40) Then
    Begin
      SimMode := 1; NoEnt := 1;
      For S := Ack + 1 To GSeq Do
      Begin
        K[R.Me].Inp := GHist[S And 63];
        KartStep(R.Me);
      End;
      SimMode := 0; NoEnt := 0;
    End;
    { petit ecart : lisse a l'affichage }
    If (AbsI(Ox - K[R.Me].X) + AbsI(Oy - K[R.Me].Y) < 40 * QU) And (K[R.Me].St = KS_RUN) Then
    Begin
      GOffX := GOffX + Ox - K[R.Me].X; GOffY := GOffY + Oy - K[R.Me].Y;
    End
    Else
    Begin
      GOffX := 0; GOffY := 0;
    End;
  End
  Else
  Begin
    K[R.Me] := NetRec;
    GOffX := 0; GOffY := 0;
  End;
  GGotRec := 1;
  SnX[Sl, R.Me] := NetRec.X; SnY[Sl, R.Me] := NetRec.Y; SnZ[Sl, R.Me] := NetRec.Z;
  SnA[Sl, R.Me] := NetRec.A; SnMA[Sl, R.Me] := NetRec.MA;
  { les autres karts }
  For I := 0 To R.NK - 1 Do
    If I <> Kd Then
    Begin
      SnX[Sl, I] := NRl(P); SnY[Sl, I] := NRl(P); SnZ[Sl, I] := NRsw(P); SnA[Sl, I] := NRw(P) And 1023;
      SnMA[Sl, I] := NRw(P) And 1023;
      With K[I] Do
      Begin
        V := NRsw(P); St := NRb(P); T := NRb(P); Drift := NRsb(P); Charge := NRb(P); Star := NRb(P); Small := NRb(P);
        Ghost := NRb(P); Invul := NRb(P); Boost := NRb(P); Coins := NRb(P); Item := NRb(P); Roul := NRb(P);
        ICnt := NRb(P); Lap := NRb(P); Place := NRb(P); Fin := NRb(P); FinT := NRl(P); Wrong := NRb(P); Inp := NRb(P);
        Ai := NRb(P); Bubbles := NRb(P);
        If SnN = 0 Then
        Begin
          X := SnX[Sl, I]; Y := SnY[Sl, I]; Z := SnZ[Sl, I]; A := SnA[Sl, I]; MA := SnMA[Sl, I];
        End;
      End;
    End;
  If SnN < 4 Then Inc(SnN);
  SnLast := Sl;
  If GGotS = 0 Then GDisp := R.T - NetE;
  GGotS := 1;
  { blocs et pieces }
  J := NRb(P);
  For I := 0 To ((J + 7) Div 8) * 8 - 1 Do
  Begin
    If (I Mod 8) = 0 Then B := NRb(P);
    If (I < NOb) And (I < J) Then
      Case ObK0[I] Of
        OB_BOX : If (B And (1 Shl (I Mod 8))) <> 0 Then Ob[I].T := 0 Else If Ob[I].T = 0 Then Ob[I].T := 90;
        OB_MOLE : If (B And (1 Shl (I Mod 8))) <> 0 Then Begin If Ob[I].T < 0 Then Ob[I].T := 0; End
                  Else If Ob[I].T >= 0 Then Ob[I].T := -60;
      Else
        If (B And (1 Shl (I Mod 8))) <> 0 Then Ob[I].K := ObK0[I] Else Ob[I].K := OB_NONE;
      End;
  End;
  { bruitages et vibrations }
  Ns := NRb(P);
  For I := 0 To Ns - 1 Do
  Begin
    S := NRb(P); W := NRb(P);
    If W = 255 Then W := -1;
    If S >= 64 Then
    Begin
      If (W = R.Me) And ((S - 64 = RB_HIT) Or (S - 64 = RB_BUMP)) Then RumbleHook(S - 64);
    End
    Else If (W <> R.Me) Or (GPred = 0) Or OwnSndOk(S) Then SndHook(S, W);
  End;
  { objets lances }
  FillChar(En, SizeOf(En), 0);
  Ne := NRb(P);
  For I := 0 To Ne - 1 Do
    If I < MaxEnt Then
      With En[I] Do
      Begin
        K := NRb(P); X := NRl(P); Y := NRl(P); Z := NRsw(P); VX := NRsw(P); VY := NRsw(P); T := NRw(P);
        Tgt := -1; Own := -1;
      End;
  { tours de mon kart : annonces }
  If K[R.Me].Lap > Lp Then
  Begin
    If (K[R.Me].Lap > RLaps) And (K[R.Me].Fin > 0) Then
    Begin
      SndHook(SND_FINISH, R.Me); RumbleHook(RB_WIN);
    End
    Else If K[R.Me].Lap = RLaps Then
    Begin
      R.FinalLap := 1;
      SndHook(SND_FINAL, R.Me);
    End
    Else If (K[R.Me].Lap > 1) And (Lp > 0) Then SndHook(SND_LAP, R.Me);
  End;
  { classement }
  For I := 0 To R.NK - 1 Do
    If (K[I].Place >= 1) And (K[I].Place <= R.NK) Then Order[K[I].Place - 1] := I;
  GPred := Ord((R.St = RS_RUN) And (K[R.Me].Fin = 0) And (K[R.Me].St <> KS_OUT));
  If Scr = SC_INTRO Then GoScr(SC_RACE);
  Dirty := 1;
End;

{ position du kart I au temps D : entre les deux etats qui l'entourent }
Procedure InterpKart(I, D : LongInt);
Var J, Ia, Ib, Ta, Tb, F, Dx : LongInt;
Begin
  Ia := -1; Ib := -1; Ta := -MaxLongInt; Tb := MaxLongInt;
  For J := 0 To SnN - 1 Do
  Begin
    If (SnT[J] <= D) And (SnT[J] > Ta) Then
    Begin
      Ta := SnT[J]; Ia := J;
    End;
    If (SnT[J] >= D) And (SnT[J] < Tb) Then
    Begin
      Tb := SnT[J]; Ib := J;
    End;
  End;
  If Ia < 0 Then Ia := Ib;
  If Ib < 0 Then Ib := Ia;
  If Ia < 0 Then Exit;
  With K[I] Do
  Begin
    Dx := AbsI(SnX[Ib, I] - SnX[Ia, I]) + AbsI(SnY[Ib, I] - SnY[Ia, I]);
    If (Ia = Ib) Or (SnT[Ib] <= SnT[Ia]) Or (Dx > 64 * QU) Then
    Begin
      If (Dx > 64 * QU) And (D - SnT[Ia] < SnT[Ib] - D) Then Ib := Ia;
      X := SnX[Ib, I]; Y := SnY[Ib, I]; Z := SnZ[Ib, I]; A := SnA[Ib, I]; MA := SnMA[Ib, I];
      Exit;
    End;
    F := (D - SnT[Ia]) * 256 Div (SnT[Ib] - SnT[Ia]);
    X := SnX[Ia, I] + (SnX[Ib, I] - SnX[Ia, I]) * F Div 256;
    Y := SnY[Ia, I] + (SnY[Ib, I] - SnY[Ia, I]) * F Div 256;
    Z := SnZ[Ia, I] + (SnZ[Ib, I] - SnZ[Ia, I]) * F Div 256;
    A := (SnA[Ia, I] + ADiff(SnA[Ib, I], SnA[Ia, I]) * F Div 256) And 1023;
    MA := (SnMA[Ia, I] + ADiff(SnMA[Ib, I], SnMA[Ia, I]) * F Div 256) And 1023;
  End;
End;

{ un pas de l'invite : sa commande a l'hote, la prevision de son kart,
  l'interpolation des autres }
Procedure GuestStep;
Var I, J, L, Wh, Off : LongInt;
Begin
  Inc(GSeq);
  GHist[GSeq And 63] := K[R.Me].Inp And 63;
  NetPos := 0;
  NWb(Ord('I')); NWl(GSeq);
  For J := 0 To 3 Do NWb(GHist[(GSeq - J) And 63]);
  NetSendTo(NetHostSl);
  If GGotS = 0 Then Exit;
  Inc(R.T);
  { taupiots (meme mouvement que chez l'hote) }
  Wh := TrW Div 2;
  For I := 0 To NOb - 1 Do
    If Ob[I].K = OB_MOLE Then
    Begin
      If Ob[I].T < 0 Then Inc(Ob[I].T);
      Off := SinA(R.T * 5 + I * 97) * (Wh - 10) Div 4096;
      SegPt(Ob[I].A, Off, Ob[I].X, Ob[I].Y);
    End;
  { les autres karts, un peu en retard sur le dernier etat }
  Inc(GDisp);
  L := SnT[SnLast];
  If GDisp > L Then GDisp := L;
  If GDisp < L - 4 * NetE Then GDisp := L - NetE;
  For I := 0 To R.NK - 1 Do
    If (I <> R.Me) Or (GPred = 0) Then InterpKart(I, GDisp);
  { mon kart : prevision }
  If GPred <> 0 Then
  Begin
    NoEnt := 1;
    KartStep(R.Me);
    NoEnt := 0;
  End;
  GOffX := GOffX * 3 Div 4; GOffY := GOffY * 3 Div 4;
  { objets lances : ils continuent sur leur lancee }
  For I := 0 To MaxEnt - 1 Do
    With En[I] Do
      If K <> EK_NONE Then
      Begin
        If (K = EK_NUT) Or (K = EK_WRENCH) Then
        Begin
          X := X + VX; Y := Y + VY;
        End;
        If T > 1 Then Dec(T);
      End;
End;

{ ---- reception ---- }

Procedure NetPoll;
Var T, Ki, N, Fr, I, P : LongInt; Inf : Array[0..1] Of LongInt; S : String;
Begin
  For Ki := 1 To 60 Do
  Begin
    If (NetOn = 0) Or (NetH = 0) Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := DllCall(FnNext, NetH, LongInt(@RxB), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If (T < 0) Or (T = NET_BYE) Or (T = NET_DENIED) Then
    Begin
      NetLost('La connexion au Serveur de jeux est perdue.');
      Exit;
    End;
    N := Inf[0]; Fr := Inf[1];
    If N > 1024 Then N := 1024;
    If (T = NET_DATA) And (N >= 1) Then
    Begin
      Case Chr(RxB[0]) Of
        'H' :
          If (NetRole = 1) And (N >= 3) And (Fr >= 0) And (Fr < MaxK) Then
          Begin
            If Scr = SC_NETWAIT Then
            Begin
              NwPil[Fr] := Clamp(RxB[2], 0, NPil - 1); NwOk[Fr] := 1; NwOn[Fr] := 1;
              If NwName[Fr] = '' Then NwName[Fr] := PeerName(Fr);
            End
            Else If NetCLen > 0 Then
            Begin
              { course commencee : cet invite n'a pas recu le depart }
              Move(NetCBuf, NetBuf, NetCLen); NetPos := NetCLen;
              NetSendTo(Fr);
            End;
          End;
        'W' :
          If (NetRole = 2) And (N >= 8) And (RxB[1] = NetVer) And (Scr = SC_NETWAIT) Then
          Begin
            NwTrk := Clamp(RxB[2], 0, NTr - 1); NwLaps := Clamp(RxB[3], 1, 9); NwCC := Clamp(RxB[4], 0, 2);
            NwFill := RxB[5]; NwKnown := 1;
            P := 8;
            For I := 0 To Clamp(RxB[6], 0, MaxK) - 1 Do
              If P + 2 < N Then
              Begin
                NwPil[I] := Clamp(RxB[P], 0, NPil - 1); NwOk[I] := RxB[P + 1]; NwOn[I] := RxB[P + 2];
                If (NwOn[I] <> 0) And (NwName[I] = '') Then NwName[I] := PeerName(I);
                P := P + 3;
              End;
            If RxB[7] = 255 Then NwMsg := 'En attente des pilotes...'
            Else NwMsg := 'D'#130'part dans ' + IStr(RxB[7]) + ' s...';
          End;
        'C' : If (NetRole = 2) And (NwGotC = 0) And (N >= 9) Then NetGuestGo(N);
        'I' : If NetRole = 1 Then HostGotI(Fr, N);
        'S' : If NetRole = 2 Then GuestGotS(N);
      End;
    End
    Else If (T = NET_CHAT) And (N >= 1) Then
    Begin
      S := '';
      For I := 1 To RxB[0] Do If I < N Then S := S + Chr(RxB[I]);
      If (Fr >= 0) And (Fr < MaxK) Then AddChat(NwName[Fr] + '> ' + S, SlotCol(Fr))
      Else AddChat('Serveur> ' + S, C_LGRAY);
      SndHook(SND_MENU, -1);
      Dirty := 1;
    End
    Else If (T = NET_PEERLEFT) And (N >= 1) Then
    Begin
      Fr := RxB[0];
      If (Fr >= 0) And (Fr < MaxK) Then
      Begin
        If (NetRole = 2) And (Fr = NetHostSl) Then
        Begin
          NetLost('L''h'#147'te a quitt'#130' la course en r'#130'seau.');
          Exit;
        End;
        NwOn[Fr] := 0; NwOk[Fr] := 0;
        I := SlotK[Fr];
        If (Scr <> SC_NETWAIT) And (I >= 0) And (I < R.NK) Then
        Begin
          AddChat(NwName[Fr] + ' est parti : l''ordinateur pilote son kart.', C_LGRAY);
          KHum[I] := 0;
          If NetRole = 1 Then
          Begin
            K[I].Ai := 1; K[I].AiF := K[I].Skill;
          End;
        End
        Else AddChat(NwName[Fr] + ' a quitt'#130' le salon.', C_LGRAY);
        Dirty := 1;
      End;
    End;
  End;
End;

{ crochet du deroulement (partie commune) : 0 avant un pas de l'hote,
  1 apres, 2 pas de l'invite, 3 arrivee (resultat), 4 quitter }
Procedure NetStepHook(Ph : LongInt);
Begin
  Case Ph Of
    0 : HostInputs;
    1 : HostSend;
    2 : GuestStep;
    3 : NetSendResult;
    4 : NetLeave;
    5 : NetStart;
  End;
End;

{ message aux joueurs (touche T, Entree l'envoie) }
Procedure SendChat;
Var S : String;
Begin
  S := ChatTxt;
  ChatOn := 0; ChatTxt := '';
  If S = '' Then Exit;
  If (NetOn <> 0) And (FnChat <> 0) Then Dummy := DllCall(FnChat, NetH, Z(S), 0, 0);
End;

{ quitter (Echap en reseau) }
Procedure NetAskLeave;
Begin
  If Ask('Quitter la course en r'#130'seau ?', 'Lorenzo Kart', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If (Scr = SC_RACE) And (NetRole <> 0) Then
  Begin
    NetAband := 1;
    NetSendResult;
    NetAband := 0;
  End;
  NetLeave;
  BgOk := 0;
  GoTitle;
End;

Procedure Command(Id : LongInt);
Begin
  { en reseau : les autres parties attendent la fin de la course }
  If (NetRole <> 0) And ((Id = CM_GP) Or (Id = CM_TT) Or (Id = CM_VS) Or (Id = CM_BATTLE) Or (Id = CM_DEMO) Or
                         (Id = CM_PAUSE) Or (Id = CM_NET)) Then
  Begin
    Dummy := Ask('Une course en r'#130'seau est en cours : Partie -> Abandonner la course pour la quitter.',
                 'Lorenzo Kart', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (NetRole <> 0) And ((Id = CM_QUITRACE) Or (Id = CM_TITLE)) Then
  Begin
    NetAskLeave;
    Dirty := 1;
    Frame1;
    Exit;
  End;
  Case Id Of
    CM_NET : NetStart;
    CM_CHAT :
      If NetRole <> 0 Then
      Begin
        ChatOn := 1; ChatTxt := '';
      End
      Else Dummy := Ask('Les messages aux joueurs servent pendant une course en r'#130'seau (Partie -> Jouer en ' +
                        'r'#130'seau...).', 'Lorenzo Kart', MB_OK Or MB_INFORMATION);
    CM_GP : MenuGo(GM_GP);
    CM_TT : MenuGo(GM_TT);
    CM_VS : MenuGo(GM_VS);
    CM_BATTLE : MenuGo(GM_BATTLE);
    CM_PAUSE : If (Scr = SC_RACE) Or (Scr = SC_INTRO) Then AppKey(MK_PAUSE);
    CM_QUITRACE, CM_TITLE :
      Begin
        BgOk := 0;
        GoTitle;
      End;
    CM_DEMO : If DemoOn <> 0 Then GoTitle Else StartDemo;
    CM_RECORDS : ShowRecords;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SaveIniHook;
      End;
    CM_MUSIC :
      Begin
        MusicOn := 1 - MusicOn;
        SaveIniHook;
      End;
    CM_CC1, CM_CC2, CM_CC3 :
      Begin
        CCSelM := Id - CM_CC1;
        SaveIniHook;
      End;
    CM_FPS :
      Begin
        ShowFps := 1 - ShowFps;
        SaveIniHook;
      End;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_CAST : ShowCast;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Lorenzo Kart, le Grand Prix de la Pompe' + Chr(10) + 'pour OS2-Zero (Presentation Manager)' + Chr(10) +
             Chr(10));
        LAdd('Course de karts en pseudo-3D : 8 pilotes, 16 circuits, 4 ar'#138'nes, Grand Prix, contre-la-montre ' +
             'avec fant'#147'me, course libre et bataille. Pilotes, circuits, objets, dessins, bruitages et musiques ' +
             'originaux, dans l''univers de Lorenzo.' + Chr(10) + Chr(10));
        LAdd('Programme '#130'crit en Pascal (un seul fichier) et compil'#130' par OS2PC.' + Chr(10) +
             'www.gladir.com/os2-0');
        Dummy := LMsgBox('A propos de Lorenzo Kart', MB_OK Or MB_INFORMATION);
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then PadSay('Manette de jeu activ'#130'e.') Else PadSay('Manette de jeu d'#130'sactiv'#130'e.');
        SaveIniHook;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
        SaveIniHook;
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
  If (StreamOn = 0) And ((SoundOn <> 0) Or (MusicOn <> 0)) Then SndStart;
  SetMarks;
  Dirty := 1;
  Frame1;
End;

{ touche tenue sans relachement connu : la repetition la prolonge }
Procedure Hold(I : LongInt);
Begin
  If KeyHold[I] > 0 Then KeyHold[I] := MaxI(KeyHold[I], RepHold) Else KeyHold[I] := FirstHold;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
    Racing : Boolean;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Racing := (Scr = SC_RACE) And (Paused = 0) And (DemoOn = 0);
  { saisie d'un message aux joueurs (course en reseau) }
  If (ChatOn <> 0) And (NetRole <> 0) Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then SendChat
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
    Begin
      ChatOn := 0; ChatTxt := '';
    End
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_BACKSPACE) Then
    Begin
      If Length(ChatTxt) > 0 Then ChatTxt := Copy(ChatTxt, 1, Length(ChatTxt) - 1);
    End
    Else If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Length(ChatTxt) < 50) Then ChatTxt := ChatTxt + Chr(Ch)
    Else If (Fl And KC_VIRTUALKEY) <> 0 Then
    Begin
      If (Vk = VK_F1) Or ((Fl And KC_ALT) <> 0) Then KeyChar := False;
    End;
    Dirty := 1;
    Exit;
  End;
  If NetRole <> 0 Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) And
       ((Scr = SC_NETWAIT) Or (Scr = SC_RACE) Or (Scr = SC_INTRO)) Then
    Begin
      NetAskLeave;
      Dirty := 1;
      Exit;
    End;
    If ((Fl And KC_CHAR) <> 0) And ((Fl And (KC_ALT Or KC_CTRL)) = 0) And (UpCase(Chr(Ch)) = 'T') Then
    Begin
      ChatOn := 1; ChatTxt := ''; Dirty := 1;
      Exit;
    End;
    If ((Fl And KC_CHAR) <> 0) And ((UpCase(Chr(Ch)) = 'P') Or (UpCase(Chr(Ch)) = 'D')) Then Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then
    Begin
      Command(CM_RULES);
      Exit;
    End;
    If (Fl And KC_ALT) <> 0 Then
    Begin
      KeyChar := False;
      Exit;
    End;
    If Racing Then
    Begin
      { le noyau sait-il quand une fleche est relachee ? }
      If (Vk = VK_UP) And (KrnKbdCtl(10, $C8) = 1) Then E0Ok := 1;
      Case Vk Of
        VK_UP : Hold(0);
        VK_DOWN : Hold(1);
        VK_LEFT : Hold(2);
        VK_RIGHT : Hold(3);
        VK_ESC, VK_PAUSE : AppKey(MK_PAUSE);
        VK_SPACE, VK_ENTER, VK_NEWLINE : ;
      Else
        KeyChar := False;
      End;
      Exit;
    End;
    Case Vk Of
      VK_UP : AppKey(MK_UP);
      VK_DOWN : AppKey(MK_DOWN);
      VK_LEFT : AppKey(MK_LEFT);
      VK_RIGHT : AppKey(MK_RIGHT);
      VK_ENTER, VK_NEWLINE, VK_SPACE : AppKey(MK_OK);
      VK_ESC, VK_BACKSPACE : AppKey(MK_BACK);
      VK_PAUSE : AppKey(MK_PAUSE);
    Else
      If DemoOn <> 0 Then AppKey(MK_BACK) Else KeyChar := False;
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
      'P' : AppKey(MK_PAUSE);
      'D' : If (Scr = SC_TITLE) Or (DemoOn <> 0) Then Command(CM_DEMO);
      ' ' : If Not Racing Then AppKey(MK_OK);
      'X', 'W' : If Not Racing Then KeyChar := False;
    Else
      If DemoOn <> 0 Then AppKey(MK_BACK) Else KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ manette : lue a chaque tic }
Procedure PadPoll;
Var Rv, B, Nw, X, Y, Cn, D : LongInt;
Begin
  If PadMsgT > 0 Then Dec(PadMsgT);
  PadIn := 0;
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then
    Begin
      Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
      RumbleBig := 0;
    End;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  Rv := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (Rv = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then PadSay('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e.')
    Else
    Begin
      PadSay('Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.');
      RumbleT := 0;
      If (Scr = SC_RACE) And (Paused = 0) And (DemoOn = 0) Then AppKey(MK_PAUSE);
    End;
    Exit;
  End;
  If PadConn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  X := GpSt[2]; Y := GpSt[3];
  If (Scr = SC_RACE) And (Paused = 0) And (DemoOn = 0) Then
  Begin
    If (Nw And GB_MENU) <> 0 Then
    Begin
      AppKey(MK_PAUSE);
      Exit;
    End;
    If (X > GP_DZ) Or ((B And GB_RIGHT) <> 0) Then PadIn := PadIn Or IB_R;
    If (X < -GP_DZ) Or ((B And GB_LEFT) <> 0) Then PadIn := PadIn Or IB_L;
    If ((B And GB_A) <> 0) Or (GpSt[7] > 40) Then PadIn := PadIn Or IB_ACC;
    If ((B And GB_B) <> 0) Or (GpSt[6] > 40) Then PadIn := PadIn Or IB_BRAKE;
    If (B And (GB_RB Or GB_LB)) <> 0 Then PadIn := PadIn Or IB_HOP;
    If (B And (GB_X Or GB_Y)) <> 0 Then PadIn := PadIn Or IB_ITEM;
    Exit;
  End;
  { menus de l'image : boutons a l'appui, direction avec repetition }
  If (Nw And GB_A) <> 0 Then AppKey(MK_OK)
  Else If (Nw And (GB_B Or GB_VIEW)) <> 0 Then AppKey(MK_BACK)
  Else If (Nw And GB_MENU) <> 0 Then AppKey(MK_PAUSE);
  D := 0;
  If (Y > GP_DZ * 2) Or ((B And GB_UP) <> 0) Then D := MK_UP
  Else If (Y < -GP_DZ * 2) Or ((B And GB_DOWN) <> 0) Then D := MK_DOWN
  Else If (X < -GP_DZ * 2) Or ((B And GB_LEFT) <> 0) Then D := MK_LEFT
  Else If (X > GP_DZ * 2) Or ((B And GB_RIGHT) <> 0) Then D := MK_RIGHT;
  If D = 0 Then PadDir := 0
  Else If D <> PadDir Then
  Begin
    PadDir := D; PadRep := 12;
    AppKey(D);
  End
  Else
  Begin
    Dec(PadRep);
    If PadRep <= 0 Then
    Begin
      PadRep := 5;
      AppKey(D);
    End;
  End;
End;

{ un tic de la minuterie }
Procedure TimerTick;
Var Act, N, I, Tk, Busy : LongInt;
Begin
  Busy := Ord((InDlg > 0) Or (MenuOn > 0));
  { en reseau, la course continue derriere un menu ou une boite (sans
    dessin) : l'hote simule pour tous, l'invite suit l'hote }
  If (Busy <> 0) And ((NetRole = 0) Or (NdFr <> 0)) Then Exit;
  Act := Ord(WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  If NetRole <> 0 Then
  Begin
    If Busy <> 0 Then Act := 0;
    If (Busy = 0) And (Act <> 0) Then TypeSet((Scr = SC_RACE) And (E0Ok = 0)) Else If Busy = 0 Then TypeSet(False);
    NetPoll;
    Tk := KTicks;
    StepAcc := StepAcc + MinI(Tk - LastMs, 3 * StepMs);
    LastMs := Tk;
    N := StepAcc Div StepMs;
    If N > 3 Then N := 3;
    StepAcc := StepAcc - N * StepMs;
    If StepAcc < -StepMs Then StepAcc := -StepMs;
    If Act <> 0 Then
    Begin
      Inc(Tick);
      PadPoll;
    End;
    For I := 1 To N Do
    Begin
      If NetRole = 0 Then Break;
      If (Act <> 0) And (ChatOn = 0) Then PInp := PlayerIn Else PInp := 0;
      If Scr = SC_NETWAIT Then NetWaitStep;
      AppStep;
      If NetRole <> 0 Then NetPoll;
    End;
    SndPump;
    If Busy = 0 Then
    Begin
      If (NetRole = 2) And (GPred <> 0) Then
      Begin
        K[R.Me].X := K[R.Me].X + GOffX; K[R.Me].Y := K[R.Me].Y + GOffY;
        Frame1;
        K[R.Me].X := K[R.Me].X - GOffX; K[R.Me].Y := K[R.Me].Y - GOffY;
      End
      Else Frame1;
    End;
    Exit;
  End;
  TypeSet((Act <> 0) And (Scr = SC_RACE) And (DemoOn = 0) And (E0Ok = 0));
  If QuitReq <> 0 Then
  Begin
    QuitReq := 0;
    Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    Exit;
  End;
  If (Act = 0) And (DemoOn = 0) Then
  Begin
    If ((Scr = SC_RACE) Or (Scr = SC_INTRO)) And (Paused = 0) Then
    Begin
      Paused := 1; PauseSel := 0; Dirty := 1;
      SetMarks;
      Frame1;
    End;
    SndPump;
    Exit;
  End;
  Inc(Tick);
  PadPoll;
  { pas fixe de 30 ms : un ou deux pas de plus rattrapent un dessin lent }
  Tk := KTicks;
  StepAcc := StepAcc + MinI(Tk - LastMs, 3 * StepMs);
  LastMs := Tk;
  N := StepAcc Div StepMs;
  If N > 3 Then N := 3;
  StepAcc := StepAcc - N * StepMs;
  If StepAcc < -StepMs Then StepAcc := -StepMs;
  For I := 1 To N Do
  Begin
    If (Act <> 0) And (DemoOn = 0) Then PInp := PlayerIn Else PInp := 0;
    AppStep;
  End;
  If Tk - FpsT0 >= 1000 Then
  Begin
    Fps := FpsN * 1000 Div MaxI(1, Tk - FpsT0);
    DrawMs := DrawAcc Div MaxI(1, FpsN); BlitMs := BlitAcc Div MaxI(1, FpsN);
    FpsN := 0; FpsT0 := Tk; DrawAcc := 0; BlitAcc := 0;
  End;
  SndPump;
  Frame1;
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
          WM_MENUEND a la fermeture : le menu est ferme pour de bon }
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
Var I : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For I := 1 To Length(S) Do MB(Ord(S[I]));
    MB(0);
  End;
End;

Var
  Flg, H0, H1, H2, H3, H4, Dis, Sw, Sh, Fw, Fh, M, Ii, Er, X, Y, Bx : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  InDlg := 0; MenuOn := 0; Tick := 0; SimMode := 0; StepMs := 30; CircArg := 0;
  NetRole := 0; NoEnt := 0; NetEvN := 0; AutoDrv := 0; ChatOn := 0; ChatTxt := ''; RLaps := NLaps; NetFinT := 0;
  NetMod := 0; NetOn := 0; NetH := 0; NdFr := 0; NetCLen := 0; GPred := 0; NetAband := 0;
  NsPil := 0; NsTrk := 0; NsLaps := 3; NsCC := 1; NsMax := 4; NsFill := 1;
  For Ii := 0 To MaxK - 1 Do
  Begin
    KHum[Ii] := 0; KName[Ii] := '';
  End;
  For Ii := 0 To 3 Do
  Begin
    ChatL[Ii] := ''; ChatT[Ii] := 0; ChatC[Ii] := 0;
  End;
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0;
  PadConn := 0; PadPrev := 0; PadIn := 0; RumbleT := 0; RumbleBig := 0; PadMsgT := 0; PadMsg := '';
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  DemoSeed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  StMsg := ''; LastMsg := '';
  Client := 0; Frame := 0; SoundOn := 1; MusicOn := 1; TestMode := 0; NoIni := 0; DemoOn := 0; Paused := 0;
  Scr := 0; ScrT := 0; QuitReq := 0; Dirty := 1; BgOk := 0; ShowFps := 0; Fps := 0; FpsN := 0; FpsT0 := 0;
  DrawAcc := 0; BlitAcc := 0; DrawMs := 0; BlitMs := 0;
  CW := CWant; CH := CHWant; E0Ok := 0; TypeOn := 0; FirstHold := 19; RepHold := 5;
  For Ii := 0 To 5 Do KeyHold[Ii] := 0;
  TitleSel := 0; CCSelM := 1; PilSelM := 0; CupSelM := 0; TrkSelM := 0; ArSelM := 0; PlayMode := GM_GP;
  For Ii := 0 To NTr - 1 Do
  Begin
    RecTime[Ii] := 0; RecLap[Ii] := 0; RecPil[Ii] := 0;
  End;
  For Ii := 0 To 11 Do CupBest[Ii] := 0;
  StreamOn := 0; Tune := -1; EngF := 0;
  For Ii := 0 To NVoice - 1 Do
  Begin
    VPos[Ii] := 0; VEnd[Ii] := 0;
  End;
  InitTrig; InitAtan;
  IniPath := ExeDir + 'LORENZOK.INI';
  For Ii := 1 To ParamCount Do
  Begin
    S := ParamStr(Ii);
    For Er := 1 To Length(S) Do S[Er] := UpCase(S[Er]);
    If S = '/NOINI' Then NoIni := 1;
  End;
  LoadIni;
  For Ii := 1 To ParamCount Do
  Begin
    S := ParamStr(Ii);
    For Er := 1 To Length(S) Do S[Er] := UpCase(S[Er]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), DemoSeed, Er);
    If S = '/DEMO' Then DemoOn := 1;
    If S = '/NOSOUND' Then
    Begin
      SoundOn := 0; MusicOn := 0;
    End;
    If S = '/TEST' Then TestMode := 1;
    If S = '/AUTO' Then AutoDrv := 1;
    { /VITE:1 lent (40 ms par pas), 2 normal (30 ms), 3 rapide (22 ms) }
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/VITE:') Then
    Begin
      Val(Copy(S, 7, 20), M, Er);
      If (Er = 0) And (M = 1) Then StepMs := 40
      Else If (Er = 0) And (M = 3) Then StepMs := 22;
    End;
    { /CIRCUIT:n : course libre (ou demonstration avec /DEMO) sur le
      circuit n (1 a 16) ou dans l'arene n - 16 (17 a 20) }
    If (Length(S) > 9) And (Copy(S, 1, 9) = '/CIRCUIT:') Then
    Begin
      Val(Copy(S, 10, 20), M, Er);
      If (Er = 0) And (M >= 1) And (M <= NTr + NAr) Then CircArg := M;
    End;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  InitBmi;
  Out24 := 0; Buf24 := 0; ScrBpp := 4;
  InitView;
  BuildSprites;
  MdmLoad;
  MakeSounds;
  Dummy := WinRegisterClass(Hab, Z('LORENZOK'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('LORENZOK'), Z2('Lorenzo Kart'), 0, 0, 0,
                              LongInt(@Client));
  InitOut;
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_GP, '~Grand Prix...');
  MItem(MIS_TEXT, 0, CM_TT, '~Contre la montre...');
  MItem(MIS_TEXT, 0, CM_VS, 'Course ~libre...');
  MItem(MIS_TEXT, 0, CM_BATTLE, '~Bataille...');
  MItem(MIS_TEXT, 0, CM_NET, 'Jouer en ~r'#130'seau...');
  MItem(MIS_TEXT, 0, CM_CHAT, '~Message aux joueurs' + Chr(9) + 'T');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PAUSE, 'Pa~use' + Chr(9) + #144'chap');
  MItem(MIS_TEXT, 0, CM_QUITRACE, '~Abandonner la course');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_RECORDS, '~Records...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 14);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son (bruitages et moteur)');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_CC1, '~50 cc');
  MItem(MIS_TEXT, 0, CM_CC2, '~100 cc');
  MItem(MIS_TEXT, 0, CM_CC3, '15~0 cc');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_FPS, 'Afficher les ~images par seconde');
  MenuClose(H3, 8);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'Ma~nette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For Ii := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + Ii, 'Manette ~' + IStr(Ii + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_CAST, '~Pilotes et objets');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Lorenzo Kart');
  MenuClose(H2, 5);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1]; Bx := -Rc[0];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  If Y < 0 Then Y := 0;
  If CircArg > 0 Then
  Begin
    MakeBg(0);
    If CircArg > NTr Then PlayMode := GM_BATTLE Else PlayMode := GM_VS;
    If DemoOn <> 0 Then
    Begin
      If CircArg > NTr Then StartRace(GM_BATTLE, CircArg - 1) Else StartRace(GM_DEMO, CircArg - 1);
      DemoOn := 1;
      GoScr(SC_RACE);
    End
    Else StartRace(PlayMode, CircArg - 1);
  End
  Else If DemoOn <> 0 Then
  Begin
    MakeBg(0);
    StartDemo;
  End
  Else GoTitle;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SndStart;
  LastMs := KTicks; StepAcc := 0; FpsT0 := LastMs;
  Dummy := WinStartTimer(Hab, Client, 1, StepMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TypeSet(False);
  NetClose;
  SndStop;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
{$ENDIF}

{$IFNDEF OS2PC}
{ ==================================================================== }
{ Outil de mise au point sous Linux (Free Pascal)                       }
{   LORK TEST              : les essais                                  }
{   LORK IMAGE n p f.ppm   : image de la course n apres p pas            }
{   LORK ECRAN e f.ppm     : ecran e (1 titre, 3 pilotes, 4 coupes...)   }
{   LORK CARTE n f.ppm     : carte du circuit n                          }
{ ==================================================================== }

Procedure SndHook(N, Who : LongInt);
Begin
End;

Procedure RumbleHook(N : LongInt);
Begin
End;

Procedure SaveIniHook;
Begin
End;

Procedure SaveGhostHook(Trk : LongInt);
Begin
End;

Procedure LoadGhostHook(Trk, Pil : LongInt);
Begin
  GhOn := 0;
End;

Procedure MusicHook(N : LongInt);
Begin
End;

Procedure NetStepHook(Ph : LongInt);
Begin
End;

{ police : celle du BIOS video de QEMU (SeaBIOS), si elle est la }
Procedure LoadHostFont;
Var F : File; I : LongInt;
Begin
  FontH := 0;
  Assign(F, '/usr/share/seabios/vgabios-stdvga.bin');
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Seek(F, 30288 - 65 * 16);
  BlockRead(F, Font, 4096, I);
  Close(F);
  FontH := 16;
End;

Procedure FbPPM(Fn : String);
Var F : File; X, Y, C : LongInt; Buf : Array[0..3 * BW - 1] Of Byte; S : String;
Begin
  Assign(F, Fn); Rewrite(F, 1);
  S := 'P6 ' + IStr(BW) + ' ' + IStr(BH) + ' 255' + #10;
  BlockWrite(F, S[1], Length(S));
  For Y := 0 To BH - 1 Do
  Begin
    For X := 0 To BW - 1 Do
    Begin
      C := Pal[Fb[(BH - 1 - Y) * BW + X]];
      Buf[X * 3] := C Shr 16; Buf[X * 3 + 1] := (C Shr 8) And 255; Buf[X * 3 + 2] := C And 255;
    End;
    BlockWrite(F, Buf, 3 * BW);
  End;
  Close(F);
End;

Procedure MapPPM(Fn : String);
Var F : File; X, Y, C : LongInt; Buf : Array[0..3 * 256 - 1] Of Byte; S : String;
Begin
  Assign(F, Fn); Rewrite(F, 1);
  S := 'P6 256 256 255' + #10;
  BlockWrite(F, S[1], Length(S));
  For Y := 0 To 255 Do
  Begin
    For X := 0 To 255 Do
    Begin
      C := Pal[P_TEX + Map[Y * 256 + X] * 4];
      Buf[X * 3] := C Shr 16; Buf[X * 3 + 1] := (C Shr 8) And 255; Buf[X * 3 + 2] := C And 255;
    End;
    BlockWrite(F, Buf, 768);
  End;
  Close(F);
End;

Var
  P1 : String;
  A1, A2, Er, I : LongInt;

BEGIN
  P1 := ParamStr(1);
  For I := 1 To Length(P1) Do P1[I] := UpCase(P1[I]);
  InitTrig; InitAtan;
  DemoSeed := 4242;
  If P1 = 'TEST' Then RunTests
  Else If (P1 = 'IMAGE') Or (P1 = 'CARTE') Or (P1 = 'ECRAN') Then
  Begin
    Val(ParamStr(2), A1, Er);
    Val(ParamStr(3), A2, Er);
    LoadHostFont; InitPal; InitView; BuildSprites;
    SimMode := 1;
    If P1 = 'ECRAN' Then
    Begin
      MakeBg(0);
      PlayMode := A2; CCSelM := 2;
      Scr := A1; ScrT := 40;
      If (Scr = SC_RESULT) Or (Scr = SC_STAND) Or (Scr = SC_INTRO) Then
      Begin
        PlayMode := GM_GP;
        StartRace(GM_GP, 0);
        K[0].Ai := 1;
        While (R.Out = 0) Do RaceStep;
        For I := 0 To NPil - 1 Do GpTot[I] := 0;
        EndRace;
        Scr := A1;
      End;
      If Scr = SC_PODIUM Then
      Begin
        For I := 0 To NPil - 1 Do GpTot[I] := 36 - I * 4;
        Trophy := 3;
      End;
      AppDraw;
      FbPPM(ParamStr(4));
    End
    Else
    Begin
      GpRace := 0;
      If A1 < NTr Then RaceStart(GM_DEMO, A1, 2, 0) Else RaceStart(GM_BATTLE, A1, 2, 0);
      K[0].Ai := 1;
      BuildTex; BuildPan; BuildMini;
      If P1 = 'CARTE' Then MapPPM(ParamStr(3))
      Else
      Begin
        For I := 1 To A2 Do RaceStep;
        CamOn := 0;
        CamFollow(R.Me, True);
        R.Frame := A2;
        DrawScene; DrawHud;
        FbPPM(ParamStr(4));
      End;
    End;
  End
  Else
  Begin
    WriteLn('LORK TEST | IMAGE n pas f.ppm | ECRAN e mode f.ppm | CARTE n f.ppm');
  End;
END.
{$ENDIF}
