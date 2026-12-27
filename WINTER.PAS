{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WINTER - Les jeux d'hiver, competition de sports d'hiver
  pour Presentation Manager (1 a 8 joueurs, 12 epreuves, ceremonies,
  podiums, medailles et records).
}

{ LES JEUX D'HIVER
  ================

  Un jeu de sports d'hiver a plusieurs epreuves, dans le genre des jeux
  de sport des ordinateurs familiaux des annees 1980, mais entierement
  dessine pour OS2-Zero (palette de 256 couleurs, image en memoire
  recopiee par GpiDrawBits). La competition suit le deroulement de vrais
  Jeux d'hiver : ceremonie d'ouverture (defile des delegations, porteur
  du flambeau qui gravit l'escalier et allume la vasque), epreuves,
  podium apres chaque epreuve (drapeaux qui montent, hymne du
  vainqueur), tableau des medailles par pays, records du monde, puis
  ceremonie de cloture.

  Les epreuves (disciplines reelles, regles simplifiees)
  ------------------------------------------------------
   1 Patinage de vitesse 500 m   alternance Gauche/Droite en rythme ;
                                 deux pistes vues de profil dans les
                                 lignes droites, vue de l'anneau avec
                                 gros plans des patineurs dans les
                                 virages ; contre l'ordinateur ou un
                                 autre joueur (Q/A et D).
   2 Patinage de vitesse 1500 m  idem, avec l'endurance a menager.
   3 Saut a ski (grand tremplin) elan (Espace), impulsion au bout de la
                                 table (Espace), vol en V a equilibrer
                                 (Gauche/Droite), telemark (Bas) ;
                                 distance + notes de huit juges (la
                                 plus haute et la plus basse ecartees,
                                 codes en bleu, notes en rouge).
   4 Biathlon                    ski de fond vu de profil, un ecran par
                                 decor (stade, foret, pont, rochers,
                                 village, montee...) et deux troncons
                                 vus de dos avec la carte (Gauche/Droite
                                 en rythme, Bas pour la descente),
                                 tableau VITESSE/TEMPS/POULS ; deux
                                 stands : couche vu de profil avec la
                                 loupe, debout a la premiere personne
                                 dans l'allee ; mire qui tremble avec le
                                 pouls, rechargement, penalites.
   5 Bobsleigh (bob a deux)      poussee au depart (Gauche/Droite),
                                 saut dans le bob (Espace), pilotage dans
                                 le tube de glace (Gauche/Droite), risque
                                 de chavirer, temps intermediaires.
   6 Luge                        idem, depart a la pagaie.
   7 Patinage artistique         programme libre d'une minute en
                                 musique : sauts (Espace, tours en
                                 l'air, reception Bas), pirouettes (Bas),
                                 arabesques (Haut) ; notes technique et
                                 artistique (sur 6,0).
   8 Ski acrobatique (sauts)     deux sauts : salto (Gauche), vrille
                                 (Droite), ecart (Haut), groupe (Bas) ;
                                 notes des juges x coefficient.
   9 Slalom geant                portes rouges et bleues (Gauche/Droite
                                 pour virer, Bas pour la position de
                                 recherche de vitesse), chrono, chutes,
                                 penalite de 5 s par porte manquee.
  10 Combine nordique            un saut puis une course de fond (depart
                                 decale selon les points du saut).
  11 Curling                     match de deux equipes (4 manches de 4
                                 pierres) vu de dessus : visee au balai du
                                 capitaine (Haut/Bas), effet (Gauche/
                                 Droite), jauge de poids (Espace, Espace
                                 pour lacher), balayage (Espace martele) ;
                                 courbe en fin de course, chocs entre
                                 pierres, pointage reglementaire, marteau.
  12 Snowboard, half-pipe        deux manches de six figures dans le
                                 half-pipe vu dans l'axe : pomper (Bas),
                                 rotations (Gauche/Droite), salto arriere
                                 (Haut), saisie (Espace) ; chute si la
                                 reception est mal orientee ; notes de
                                 huit juges, la meilleure manche compte.

  Commandes : fleches, Espace, Entree, Echap ; souris dans les ecrans ;
  manette (GAMEPAD.DLL) ; deuxieme joueur au clavier au patinage de
  vitesse : Q (ou A) et D. Sons et musiques synthetises au demarrage et
  joues par MDM.DLL ; statistiques par GAMERS.DLL ; records et options
  dans WINTER.INI a cote de WINTER.EXE (DosOpen / DosRead / DosWrite).

  Parametres : /SEED:n, /NOSOUND, /AUTO (demarre en mode Demonstration :
  l'ordinateur joue toutes les epreuves), /EVENT:n (ouvre directement l'epreuve n), /TEST (sans
  fenetre : essais de la physique et des regles, sortie sur COM1),
  /BENCH (sans fenetre : mesure de la vitesse sur COM1 ; /BENCH:n : n pas
  par epreuve, 150 par defaut ; graine 12345 sauf /SEED:n) : ceremonie
  puis chacune des 12 epreuves jouee par l'ordinateur, temps de la
  simulation et du dessin, empreinte (somme des points de chaque image)
  qui doit rester la meme d'une version a l'autre.

  Optimisations (demande 278)
  La directive $OPTIMIZATION REGVAR,PEEPHOLE : variables des boucles dans
  ESI, EDI et EBX. 50 petites routines portent la directive Register
  (parametres dans EAX, EDX, ECX) : MinI, MaxI, AbsI, Clamp, ISin, ICos,
  IAtan, ISqrt, Hash, VNoise, Rmp, PSet, PGet, Ofs, Glyph, FlagAt,
  UJack, SL, SR, Lerp, JpGround, JpSX, JpSY, GsSX, GsSY, CuTot...
  Algorithmes, sans changer l'image : ISqrt lit une table de 64 Ko pour
  N < 65536 ; SprDraw avance la colonne source par quotient et reste au
  lieu d'une division par point ; Capsule (membres des personnages)
  limite son rectangle au decoupage, fait avancer le produit scalaire
  par addition et ecrit le point sur place ; RectF ne demande pas a HL
  les lignes hors du decoupage ; TText dessine rangee par rangee ; les
  copies de l'ecran (SprCapture, KeyBoxGrab) passent par Move. Mesure
  (/BENCH, QEMU -icount shift=1, mediane de 3) : dessin 29,9 -> 18,6 s,
  total 34,1 -> 22,3 s, empreintes identiques dans les 13 parties.

  Mode Demonstration (demande 313)
  Partie -> Demonstration (avant : Options -> Demonstration ; coche
  pendant la demonstration) ou /AUTO : l'ordinateur joue des competitions
  completes en boucle, sous les yeux du spectateur. Huit athletes de
  l'ordinateur, de niveaux tres differents (de 36 a 95 environ : de bons
  et de moins bons concurrents) ; a chaque epreuve un autre athlete joue
  sous nos yeux (camera, sons, musique de l'epreuve comme en vrai), les
  autres sont simules ; resultats (3,6 s), classement (4,4 s), podium
  avec les drapeaux et l'hymne (8,4 s), puis l'epreuve suivante. Les trois
  longues courses (1500 m, biathlon, combine nordique) passent en
  accelere (deux pas par pas, "DEMONSTRATION x2"). Le premier tour
  commence par la ceremonie d'ouverture (36 s) ; apres les douze
  epreuves : tableau des medailles (6 s), ceremonie de cloture (15 s),
  puis un nouveau tour avec une autre graine (autres pays, autres
  athletes), qui commence directement par une autre epreuve. Un tour dure
  une vingtaine de minutes. Le cadre "DEMONSTRATION" en bas a droite de
  l'image et le titre de la fenetre ("Les jeux d'hiver - Demonstration")
  le rappellent. Toute touche (sauf Alt et F10, laissees aux menus), un
  clic, un bouton, la croix ou le stick de la manette, ou une commande du
  menu (sauf Son, Musique, niveau de l'ordinateur, manette et aide) rend
  la main. Rien n'est perdu : avant la demonstration, la competition en
  cours du joueur (concurrents, resultats, medailles, epreuve courante,
  reglages, graine, partie GAMERS.DLL) est mise de cote (DemoXfer) et
  revient a la fin : au debut de l'epreuve en cours si une tentative
  etait commencee, au classement si l'epreuve etait finie, au tableau
  des medailles si la competition l'etait ; sinon l'ecran d'inscription
  ou l'ecran titre. La demonstration ne bat aucun record du monde, n'ecrit
  pas WINTER.INI (une option changee pendant la demonstration y est
  ecrite a la fin) et n'appelle jamais GAMERS.DLL. /TEST : 16 essais de la
  demonstration (depart par le menu, niveaux, rappel a l'ecran, trois
  epreuves enchainees, records, WINTER.INI et GAMERS.DLL intacts, fin par
  une touche, un clic, Nouvelle competition, tour complet puis tour
  suivant).
}

Program WINTER;

{$R-,S-,I-}
{ optimiseur d'OS2PC (demande 278) : variables des boucles dans les
  registres ESI, EDI, EBX, optimisations a lucarne ; les petites routines
  appelees sans arret portent la directive Register }
{$OPTIMIZATION REGVAR,PEEPHOLE}

Const
  GameName = 'Les jeux d''hiver';
  SCRW = 632; SCRH = 400;            { image complete (zone cliente) }
  SCENEH = 316;                      { hauteur de la scene, panneau dessous }
  STEPMS = 40;                       { un pas de simulation : 40 ms }

  { couleurs de l'interface }
  C_BLACK = 1; C_WHITE = 2; C_GRAY = 3; C_DGRAY = 4; C_LGRAY = 5; C_TITLE = 6; C_TEXT = 7; C_DIM = 8;
  C_SEL = 9; C_YEL = 10; C_GREEN = 11; C_RED = 12; C_LCD = 13; C_LCDON = 14; C_CYAN = 15;
  { rampes de teintes : R(h, k), k = 0 (sombre) .. 7 (clair), 5 = teinte de base }
  PH0 = 16;
  H_GRAY = 0; H_RED = 1; H_BLUE = 2; H_YEL = 3; H_GREEN = 4; H_ORANGE = 5; H_PURPLE = 6; H_CYAN = 7;
  H_BROWN = 8; H_SKIN = 9; H_NAVY = 10; H_PINK = 11; H_PINE = 12; H_ROCK = 13; H_GOLD = 14; H_SILVER = 15;
  P_SKY = 144;                       { 32 teintes du ciel (selon la scene) }
  P_SNOW = 176;                      { 16 teintes de neige (ombre bleutee -> blanc) }
  P_ICE = 192;                       { 16 teintes de glace }
  P_FAR = 208;                       { 8 teintes des montagnes lointaines }
  P_FLAME = 216;                     { 8 teintes de flamme (cycle) }
  P_CROWD = 224;                     { 8 couleurs de foule (cycle) }
  P_WATER = 232;                     { 4 teintes d'eau (cycle) }
  P_FW = 236;                        { 8 couleurs de feux d'artifice }
  C_SHADOW = 244; C_OUT = 245; C_HAIRB = 246; C_HAIRK = 247; C_HAIRR = 248; C_GOLDM = 249; C_SILVM = 250;
  C_BRONZ = 251; C_BRONZ2 = 252; C_NIGHT = 253; C_LCDOFF = 254; C_KEY = 255;

  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Dummy, Seed, VSeed, TestMode, AutoAll, SoundOn, MusicOn : LongInt;
  Fb : Array[0..SCRW * SCRH - 1] Of Byte;          { image affichee }
  Bg : Array[0..SCRW * SCRH - 1] Of Byte;          { fond fixe de l'ecran courant }
  Pal, PalBase : Array[0..255] Of LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DarkT, LiteT, ReflT, FogT : Array[0..255] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  ClX1, ClY1, ClX2, ClY2 : LongInt;               { rectangle de decoupe }
  DMode, ReflY, Frm : LongInt;                     { mode de dessin : 0 normal, 1 reflet, 2 ombre }
  SinT : Array[0..1023] Of LongInt;                { sinus x 1024 (1024 = un tour) }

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

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function AbsI(A : LongInt) : LongInt; Register;
Begin
  If A < 0 Then AbsI := -A Else AbsI := A;
End;

Function Clamp(V, A, B : LongInt) : LongInt; Register;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function Sgn(V : LongInt) : LongInt; Register;
Begin
  If V > 0 Then Sgn := 1 Else If V < 0 Then Sgn := -1 Else Sgn := 0;
End;

{ racine carree entiere (arrondie par defaut) ; de 0 a 65535 elle est lue
  dans une table (demande 278 : les disques et les ellipses en demandent
  une par ligne), au-dela calculee par la methode de Newton }
Var
  RacT : Array[0..65535] Of Byte;     { pas SqrT : ce serait Sqrt }

Procedure InitSqrt;
Var N, R : LongInt;
Begin
  R := 0;
  For N := 0 To 65535 Do
  Begin
    While (R + 1) * (R + 1) <= N Do Inc(R);
    RacT[N] := R;
  End;
End;

Function ISqrt(N : LongInt) : LongInt; Register;
Var X, Y : LongInt;
Begin
  If N <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  If N < 65536 Then
  Begin
    ISqrt := RacT[N];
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

{ sinus et cosinus : angle sur 1024 (un tour), resultat x 1024 }
Function ISin(A : LongInt) : LongInt; Register;
Begin
  ISin := SinT[A And 1023];
End;

Function ICos(A : LongInt) : LongInt; Register;
Begin
  ICos := SinT[(A + 256) And 1023];
End;

Procedure InitSin;
Var K : LongInt; R : Real;
Begin
  For K := 0 To 1023 Do
  Begin
    R := Sin(K * 6.283185307 / 1024.0) * 1024.0;
    If R >= 0 Then SinT[K] := Trunc(R + 0.5) Else SinT[K] := -Trunc(-R + 0.5);
  End;
End;

{ angle (sur 1024) du vecteur (Dx, Dy) }
Function IAtan(Dx, Dy : LongInt) : LongInt; Register;
Var A, Ax, Ay, R : LongInt;
Begin
  If (Dx = 0) And (Dy = 0) Then
  Begin
    IAtan := 0;
    Exit;
  End;
  Ax := AbsI(Dx); Ay := AbsI(Dy);
  { approximation de atan sur l'octant (0..128) }
  If Ax >= Ay Then
  Begin
    R := Ay * 1024 Div Ax;
    A := R * 128 Div 1024 + R * (1024 - R) Div 1024 * 28 Div 1024;
  End
  Else
  Begin
    R := Ax * 1024 Div Ay;
    A := 256 - (R * 128 Div 1024 + R * (1024 - R) Div 1024 * 28 Div 1024);
  End;
  If Dx < 0 Then A := 512 - A;
  If Dy < 0 Then A := 1024 - A;
  IAtan := A And 1023;
End;

{ hasard reproductible (VSeed : jeu ; Seed : decor) }
Function VRnd(N : LongInt) : LongInt; Register;
Begin
  VSeed := (VSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then VRnd := 0 Else VRnd := ((VSeed Shr 8) And $FFFFF) Mod N;
End;

Function Hash(X, Y, K : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  H := X * 374761393 + Y * 668265263 + K * 1274126177;
  H := (H Xor (H Shr 13)) * 1103515245;
  H := H Xor (H Shr 16);
  Hash := H And $7FFFFFFF;
End;

{ bruit de valeur lisse (0..1023) }
Function VNoise(X, S, K : LongInt) : LongInt; Register;
Var I, F, A, B : LongInt;
Begin
  If X < 0 Then I := -((-X - 1) Div S) - 1 Else I := X Div S;
  F := X - I * S;
  A := Hash(I, 0, K) And 1023; B := Hash(I + 1, 0, K) And 1023;
  F := F * 1024 Div S;
  F := F * F Div 1024 * (3072 - 2 * F) Div 1024;
  VNoise := A + (B - A) * F Div 1024;
End;

Function VNoise2(X, Y, S, K : LongInt) : LongInt;
Var Ix, Iy, Fx, Fy, A, B, C, D, U, V : LongInt;
Begin
  If X < 0 Then Ix := -((-X - 1) Div S) - 1 Else Ix := X Div S;
  If Y < 0 Then Iy := -((-Y - 1) Div S) - 1 Else Iy := Y Div S;
  Fx := (X - Ix * S) * 1024 Div S; Fy := (Y - Iy * S) * 1024 Div S;
  A := Hash(Ix, Iy, K) And 1023; B := Hash(Ix + 1, Iy, K) And 1023;
  C := Hash(Ix, Iy + 1, K) And 1023; D := Hash(Ix + 1, Iy + 1, K) And 1023;
  Fx := Fx * Fx Div 1024 * (3072 - 2 * Fx) Div 1024;
  Fy := Fy * Fy Div 1024 * (3072 - 2 * Fy) Div 1024;
  U := A + (B - A) * Fx Div 1024;
  V := C + (D - C) * Fx Div 1024;
  VNoise2 := U + (V - U) * Fy Div 1024;
End;

{ ==================================================================== }
{ Palette                                                               }
{ ==================================================================== }

Function RGB(R, G, B : LongInt) : LongInt; Register;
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

Function Rmp(H, K : LongInt) : LongInt; Register;
Begin
  Rmp := PH0 + H * 8 + K;
End;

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
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt; Register;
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
Var K, A1 : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    A1 := LongInt(@Bmi) + 16 + K * 4;
    WrB(A1, Pal[K] And 255); WrB(A1 + 1, (Pal[K] Shr 8) And 255); WrB(A1 + 2, (Pal[K] Shr 16) And 255);
    WrB(A1 + 3, 0);
  End;
End;

Procedure HueRamp(H, C : LongInt);
Var K, Dk : LongInt;
Begin
  Dk := RGB(((C Shr 16) And 255) * 16 Div 100, ((C Shr 8) And 255) * 16 Div 100, (C And 255) * 18 Div 100 + 8);
  For K := 0 To 4 Do PalBase[PH0 + H * 8 + K] := Mix(Dk, C, K + 1, 5);
  PalBase[PH0 + H * 8 + 5] := C;
  PalBase[PH0 + H * 8 + 6] := Mix(C, $FFFFFF, 30, 100);
  PalBase[PH0 + H * 8 + 7] := Mix(C, $FFFFFF, 62, 100);
End;

{ ciel : 32 teintes du haut (C1) vers l'horizon (C2) }
Procedure SetSky(C1, C2 : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 31 Do PalBase[P_SKY + K] := Mix(C1, C2, K, 31);
End;

Procedure SetFar(C1, C2 : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 7 Do PalBase[P_FAR + K] := Mix(C1, C2, K, 7);
End;

Function Dist2(C1, C2 : LongInt) : LongInt; Register;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) - ((C2 Shr 16) And 255);
  G := ((C1 Shr 8) And 255) - ((C2 Shr 8) And 255);
  B := (C1 And 255) - (C2 And 255);
  Dist2 := R * R * 3 + G * G * 4 + B * B * 2;
End;

Function Nearest(C : LongInt) : LongInt; Register;
Var K, Bk, Bd, D : LongInt;
Begin
  Bk := 1; Bd := $7FFFFFFF;
  For K := 1 To 215 Do
  Begin
    D := Dist2(C, PalBase[K]);
    If D < Bd Then
    Begin
      Bd := D; Bk := K;
    End;
  End;
  Nearest := Bk;
End;

{ tables d'assombrissement, d'eclaircissement, de reflet et de brume }
Procedure MakeTables;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    DarkT[K] := Nearest(Mix(PalBase[K], $102040, 45, 100));
    LiteT[K] := Nearest(Mix(PalBase[K], $FFFFFF, 40, 100));
    ReflT[K] := Nearest(Mix(PalBase[K], PalBase[P_ICE + 11], 62, 100));
    FogT[K] := Nearest(Mix(PalBase[K], PalBase[P_SKY + 28], 50, 100));
  End;
End;

Procedure InitPalette;
Var K : LongInt;
Begin
  For K := 0 To 255 Do PalBase[K] := 0;
  PalBase[C_BLACK] := $000000; PalBase[C_WHITE] := $FFFFFF; PalBase[C_GRAY] := $CCCCCC; PalBase[C_DGRAY] := $808080;
  PalBase[C_LGRAY] := $E6E6E6; PalBase[C_TITLE] := $00007C; PalBase[C_TEXT] := $101010; PalBase[C_DIM] := $8C8C8C;
  PalBase[C_SEL] := $2850C8; PalBase[C_YEL] := $F8D838; PalBase[C_GREEN] := $30C040; PalBase[C_RED] := $E03030;
  PalBase[C_LCD] := $142218; PalBase[C_LCDON] := $70FF70; PalBase[C_CYAN] := $50D0F0;
  HueRamp(H_GRAY, $8A8A8A); HueRamp(H_RED, $D82028); HueRamp(H_BLUE, $2858D8); HueRamp(H_YEL, $F8D020);
  HueRamp(H_GREEN, $28A040); HueRamp(H_ORANGE, $F07818); HueRamp(H_PURPLE, $8838B8); HueRamp(H_CYAN, $20B0C8);
  HueRamp(H_BROWN, $8C5A30); HueRamp(H_SKIN, $F0B890); HueRamp(H_NAVY, $1C2C78); HueRamp(H_PINK, $F06890);
  HueRamp(H_PINE, $1E5A3A); HueRamp(H_ROCK, $6C7488); HueRamp(H_GOLD, $E8B020); HueRamp(H_SILVER, $A8B4C4);
  SetSky($2050B0, $B8D8F8);
  For K := 0 To 15 Do PalBase[P_SNOW + K] := Mix($6878A8, $FFFFFF, K * K + K * 2, 255);
  For K := 0 To 15 Do PalBase[P_ICE + K] := Mix($3070B0, $F4FCFF, K, 15);
  SetFar($5068A0, $C8D8F0);
  PalBase[P_FLAME] := $FFFFD0; PalBase[P_FLAME + 1] := $FFF080; PalBase[P_FLAME + 2] := $FFC838;
  PalBase[P_FLAME + 3] := $FF9820; PalBase[P_FLAME + 4] := $F06818; PalBase[P_FLAME + 5] := $D83C10;
  PalBase[P_FLAME + 6] := $A02008; PalBase[P_FLAME + 7] := $601004;
  PalBase[P_CROWD] := $E83030; PalBase[P_CROWD + 1] := $F8E040; PalBase[P_CROWD + 2] := $3870E8;
  PalBase[P_CROWD + 3] := $F8F8F8; PalBase[P_CROWD + 4] := $40C058; PalBase[P_CROWD + 5] := $F09030;
  PalBase[P_CROWD + 6] := $C050D0; PalBase[P_CROWD + 7] := $F0B890;
  PalBase[P_WATER] := $1878A8; PalBase[P_WATER + 1] := $2898C0; PalBase[P_WATER + 2] := $48B8D8;
  PalBase[P_WATER + 3] := $88D8F0;
  PalBase[P_FW] := $FF4040; PalBase[P_FW + 1] := $FFE040; PalBase[P_FW + 2] := $40FF60; PalBase[P_FW + 3] := $60A0FF;
  PalBase[P_FW + 4] := $FF60F0; PalBase[P_FW + 5] := $FFFFFF; PalBase[P_FW + 6] := $FF9020; PalBase[P_FW + 7] := $60FFFF;
  PalBase[C_SHADOW] := $000000; PalBase[C_OUT] := $181820; PalBase[C_HAIRB] := $D8B060; PalBase[C_HAIRK] := $3A2818;
  PalBase[C_HAIRR] := $A84820; PalBase[C_GOLDM] := $FFE070; PalBase[C_SILVM] := $F0F4FF; PalBase[C_BRONZ] := $C07838;
  PalBase[C_BRONZ2] := $F0B070; PalBase[C_NIGHT] := $0A0E28; PalBase[C_LCDOFF] := $24382A; PalBase[C_KEY] := $FF00FF;
End;

Procedure ApplyPal;
Var K : LongInt;
Begin
  MakeTables;
  For K := 0 To 255 Do Pal[K] := PalBase[K];
  PalToBmi;
End;

{ animation des couleurs : flammes, foule, eau, feux d'artifice }
Procedure CyclePal;
Var J : LongInt;
Begin
  For J := 0 To 5 Do Pal[P_FLAME + J] := PalBase[P_FLAME + ((J + Frm Div 2 + Hash(Frm Div 2, J, 5) Mod 2) Mod 6)];
  For J := 0 To 7 Do
    If ((Frm Div 6 + J) Mod 5) = 0 Then Pal[P_CROWD + J] := PalBase[P_CROWD + ((J + 3) And 7)]
    Else Pal[P_CROWD + J] := PalBase[P_CROWD + J];
  For J := 0 To 3 Do Pal[P_WATER + J] := PalBase[P_WATER + ((J + Frm Div 4) And 3)];
  PalToBmi;
End;

{ ==================================================================== }
{ Dessin dans l'image (Fb : rangee du bas en premier)                   }
{ ==================================================================== }

Procedure ClipAll;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := SCRW - 1; ClY2 := SCRH - 1;
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1); ClX2 := MinI(SCRW - 1, X2); ClY2 := MinI(SCRH - 1, Y2);
End;

Function Ofs(X, Y : LongInt) : LongInt; Register;
Begin
  Ofs := (SCRH - 1 - Y) * SCRW + X;
End;

Procedure PSet(X, Y, C : LongInt); Register;
Var I : LongInt;
Begin
  If DMode = 1 Then
  Begin
    Y := 2 * ReflY - Y;
    C := ReflT[C];
  End;
  If (X < ClX1) Or (X > ClX2) Or (Y < ClY1) Or (Y > ClY2) Then Exit;
  I := (SCRH - 1 - Y) * SCRW + X;
  If DMode = 2 Then Fb[I] := DarkT[Fb[I]] Else Fb[I] := C;
End;

Function PGet(X, Y : LongInt) : LongInt; Register;
Begin
  If (X < 0) Or (X >= SCRW) Or (Y < 0) Or (Y >= SCRH) Then PGet := 0
  Else PGet := Fb[(SCRH - 1 - Y) * SCRW + X];
End;

{ trait horizontal (rapide) }
Procedure HL(X1, X2, Y, C : LongInt);
Var I, K : LongInt;
Begin
  If DMode = 1 Then
  Begin
    Y := 2 * ReflY - Y;
    C := ReflT[C];
  End;
  If (Y < ClY1) Or (Y > ClY2) Then Exit;
  If X1 > X2 Then
  Begin
    K := X1; X1 := X2; X2 := K;
  End;
  If X1 < ClX1 Then X1 := ClX1;
  If X2 > ClX2 Then X2 := ClX2;
  If X1 > X2 Then Exit;
  I := (SCRH - 1 - Y) * SCRW;
  If DMode = 2 Then
  Begin
    For K := X1 To X2 Do Fb[I + K] := DarkT[Fb[I + K]];
  End
  Else FillChar(Fb[I + X1], X2 - X1 + 1, C);
End;

{ trait horizontal assombri (ombres, voiles) }
Procedure HDark(X1, X2, Y : LongInt); Register;
Var M : LongInt;
Begin
  M := DMode; DMode := 2;
  HL(X1, X2, Y, 0);
  DMode := M;
End;

Procedure RectF(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  { hors du mode reflet, les lignes hors du decoupage ne sont pas
    demandees a HL (demande 278) }
  If DMode <> 1 Then
  Begin
    If Y1 < ClY1 Then Y1 := ClY1;
    If Y2 > ClY2 Then Y2 := ClY2;
  End;
  For Y := Y1 To Y2 Do HL(X1, X2, Y, C);
End;

Procedure RectDark(X1, Y1, X2, Y2 : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do HDark(X1, X2, Y);
End;

Procedure RectO(X1, Y1, X2, Y2, C : LongInt);
Begin
  HL(X1, X2, Y1, C); HL(X1, X2, Y2, C);
  RectF(X1, Y1, X1, Y2, C); RectF(X2, Y1, X2, Y2, C);
End;

Procedure VL(X, Y1, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If Y1 > Y2 Then
  Begin
    Y := Y1; Y1 := Y2; Y2 := Y;
  End;
  For Y := Y1 To Y2 Do PSet(X, Y, C);
End;

Procedure LineC(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    PSet(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do PSet(X1 + ((X2 - X1) * K * 2 + N) Div (2 * N), Y1 + ((Y2 - Y1) * K * 2 + N) Div (2 * N), C);
End;

Procedure ThickLine(X1, Y1, X2, Y2, W, C : LongInt);
Var N, K, X, Y : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  For K := 0 To N Do
  Begin
    X := X1 + (X2 - X1) * K Div N; Y := Y1 + (Y2 - Y1) * K Div N;
    RectF(X - W Div 2, Y - W Div 2, X - W Div 2 + W - 1, Y - W Div 2 + W - 1, C);
  End;
End;

{ degrade vertical tramee entre les teintes C1 et C2 d'une rampe continue }
Procedure VGrad(X1, Y1, X2, Y2, C1, C2 : LongInt);
Var X, Y, H, T, N, I, Base, Xa, Xb : LongInt;
Begin
  H := Y2 - Y1;
  If H <= 0 Then H := 1;
  N := C2 - C1;
  Xa := MaxI(X1, ClX1); Xb := MinI(X2, ClX2);
  If Xa > Xb Then Exit;
  For Y := MaxI(Y1, ClY1) To MinI(Y2, ClY2) Do
  Begin
    T := (Y - Y1) * N * 16 Div H;
    Base := (SCRH - 1 - Y) * SCRW;
    If AbsI(N) = 0 Then FillChar(Fb[Base + Xa], Xb - Xa + 1, C1)
    Else
      For X := Xa To Xb Do
      Begin
        If N > 0 Then I := C1 + (T + Bayer[(Y And 3) * 4 + (X And 3)]) Div 16
        Else I := C1 - (-T + Bayer[(Y And 3) * 4 + (X And 3)]) Div 16;
        Fb[Base + X] := I;
      End;
  End;
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Y, W : LongInt;
Begin
  If R <= 0 Then
  Begin
    PSet(Cx, Cy, C);
    Exit;
  End;
  For Y := -R To R Do
  Begin
    W := ISqrt(R * R - Y * Y + R);
    HL(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

Procedure Ellipse(Cx, Cy, Rx, Ry, C : LongInt);
Var Y, W : LongInt;
Begin
  If (Rx <= 0) Or (Ry <= 0) Then
  Begin
    HL(Cx - Rx, Cx + Rx, Cy, C);
    Exit;
  End;
  For Y := -Ry To Ry Do
  Begin
    W := Rx * ISqrt((Ry * Ry - Y * Y) * 256 + Ry * 16) Div (Ry * 16);
    HL(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

Procedure EllDark(Cx, Cy, Rx, Ry : LongInt);
Var M : LongInt;
Begin
  M := DMode; DMode := 2;
  Ellipse(Cx, Cy, Rx, Ry, 0);
  DMode := M;
End;

Procedure Circle(Cx, Cy, R, C : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 63 Do PSet(Cx + R * ICos(K * 16) Div 1024, Cy + R * ISin(K * 16) Div 1024, C);
  If R > 10 Then
    For K := 0 To 127 Do PSet(Cx + R * ICos(K * 8 + 4) Div 1024, Cy + R * ISin(K * 8 + 4) Div 1024, C);
End;

{ segment epais aux bouts arrondis (membres des athletes) }
Procedure Capsule(X1, Y1, X2, Y2, R, C : LongInt);
Var X, Y, Xa, Xb, Ya, Yb, Dx, Dy, L2, T, Px, Py, R2, Ex, Ey, Dot, Row : LongInt;
Begin
  Xa := MinI(X1, X2) - R; Xb := MaxI(X1, X2) + R;
  Ya := MinI(Y1, Y2) - R; Yb := MaxI(Y1, Y2) + R;
  Dx := X2 - X1; Dy := Y2 - Y1;
  L2 := Dx * Dx + Dy * Dy;
  R2 := R * R + R;
  { demande 278 : hors du mode reflet, le rectangle est limite au
    decoupage et le point est ecrit sur place ; le produit scalaire avance
    de Dx a chaque colonne ; memes calculs, memes points que PSet }
  If DMode <> 1 Then
  Begin
    Ya := MaxI(Ya, ClY1); Yb := MinI(Yb, ClY2);
    Xa := MaxI(Xa, ClX1); Xb := MinI(Xb, ClX2);
  End;
  For Y := Ya To Yb Do
  Begin
    Py := Y - Y1;
    Dot := (Xa - X1) * Dx + Py * Dy - Dx;
    Row := (SCRH - 1 - Y) * SCRW;
    For X := Xa To Xb Do
    Begin
      Px := X - X1;
      Dot := Dot + Dx;
      If L2 = 0 Then T := 0
      Else
      Begin
        T := Dot * 256 Div L2;
        If T < 0 Then T := 0;
        If T > 256 Then T := 256;
      End;
      Ex := Px - Dx * T Div 256; Ey := Py - Dy * T Div 256;
      If Ex * Ex + Ey * Ey <= R2 Then
      Begin
        If DMode = 0 Then Fb[Row + X] := C
        Else If DMode = 2 Then Fb[Row + X] := DarkT[Fb[Row + X]]
        Else PSet(X, Y, C);
      End;
    End;
  End;
End;

{ triangle plein }
Procedure TriF(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var T, Y, Xa, Xb : LongInt;
Begin
  If Y2 < Y1 Then
  Begin
    T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T;
  End;
  If Y3 < Y1 Then
  Begin
    T := X1; X1 := X3; X3 := T; T := Y1; Y1 := Y3; Y3 := T;
  End;
  If Y3 < Y2 Then
  Begin
    T := X2; X2 := X3; X3 := T; T := Y2; Y2 := Y3; Y3 := T;
  End;
  If Y3 = Y1 Then
  Begin
    HL(MinI(X1, MinI(X2, X3)), MaxI(X1, MaxI(X2, X3)), Y1, C);
    Exit;
  End;
  For Y := MaxI(Y1, ClY1 - 1) To MinI(Y3, ClY2 + 1) Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then
    Begin
      If Y2 = Y1 Then Xb := X2 Else Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1);
    End
    Else
    Begin
      If Y3 = Y2 Then Xb := X3 Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    End;
    HL(Xa, Xb, Y, C);
  End;
End;

Procedure QuadF(X1, Y1, X2, Y2, X3, Y3, X4, Y4, C : LongInt);
Begin
  TriF(X1, Y1, X2, Y2, X3, Y3, C);
  TriF(X1, Y1, X3, Y3, X4, Y4, C);
End;

{ polygone quelconque (au plus 24 sommets, regle pair-impair) }
Var
  PolX, PolY : Array[0..23] Of LongInt;
  PolN : LongInt;

Procedure PolyF(C : LongInt);
Var Y, I, J, K, N, T, Ya, Yb : LongInt; Xs : Array[0..23] Of LongInt;
Begin
  If PolN < 3 Then Exit;
  Ya := PolY[0]; Yb := PolY[0];
  For I := 1 To PolN - 1 Do
  Begin
    Ya := MinI(Ya, PolY[I]); Yb := MaxI(Yb, PolY[I]);
  End;
  Ya := MaxI(Ya, ClY1); Yb := MinI(Yb, ClY2);
  For Y := Ya To Yb Do
  Begin
    N := 0;
    J := PolN - 1;
    For I := 0 To PolN - 1 Do
    Begin
      If ((PolY[I] <= Y) And (PolY[J] > Y)) Or ((PolY[J] <= Y) And (PolY[I] > Y)) Then
      Begin
        Xs[N] := PolX[I] + (Y - PolY[I]) * (PolX[J] - PolX[I]) Div (PolY[J] - PolY[I]);
        Inc(N);
      End;
      J := I;
    End;
    For I := 1 To N - 1 Do
    Begin
      T := Xs[I]; K := I - 1;
      While (K >= 0) And (Xs[K] > T) Do
      Begin
        Xs[K + 1] := Xs[K];
        Dec(K);
      End;
      Xs[K + 1] := T;
    End;
    I := 0;
    While I + 1 < N Do
    Begin
      HL(Xs[I], Xs[I + 1], Y, C);
      I := I + 2;
    End;
  End;
End;

Procedure PolyAdd(X, Y : LongInt);
Begin
  If PolN < 24 Then
  Begin
    PolX[PolN] := X; PolY[PolN] := Y;
    Inc(PolN);
  End;
End;

{ ---- texte (police 8 x 16 du VGA, sinon petite police) ---- }

Const
  { petite police 3 x 5 de secours (chiffres, lettres) }
  Glyphs : Array[0..39] Of LongInt = (
    $7B6F, $2C97, $73E7, $73CF, $5BC9, $79CF, $79EF, $7249, $7BEF, $7BCF,    { 0..9 }
    $2BED, $6BAE, $7927, $6B6E, $79A7, $79A4, $796F, $5BED, $7497, $126B,    { A..J }
    $5BAD, $4927, $5FED, $7B6D, $7B6F, $7BE4, $7B79, $7BAD, $79CF, $7492,    { K..T }
    $5B6F, $5B6A, $5BFD, $5AAD, $5AD2, $72A7, $0002, $0410, $0004, $0000);   { U..Z . : - espace }

Function Glyph(Ch : Char) : LongInt; Register;
Begin
  Case Ch Of
    '0'..'9' : Glyph := Glyphs[Ord(Ch) - 48];
    'A'..'Z' : Glyph := Glyphs[Ord(Ch) - 55];
    '.', ',' : Glyph := Glyphs[36];
    ':' : Glyph := Glyphs[37];
    '-' : Glyph := Glyphs[38];
  Else
    Glyph := -1;
  End;
End;

Procedure TText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Ch, Yr, Row, Px : LongInt;
Begin
  If (FontH > 0) And (DMode <> 1) Then
  Begin
    { demande 278 : hors du mode reflet, une rangee de la police a la fois,
      ligne de l'image et decoupage vertical calcules une fois ; memes
      points que PSet (chaque point n'est ecrit qu'une fois) }
    For R := 0 To FontH - 1 Do
    Begin
      Yr := Y + R + (16 - FontH) Div 2;
      If (Yr < ClY1) Or (Yr > ClY2) Then Continue;
      Row := (SCRH - 1 - Yr) * SCRW;
      For I := 1 To Length(S) Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then
            Begin
              Px := X + (I - 1) * 8 + K;
              If (Px >= ClX1) And (Px <= ClX2) Then
              Begin
                If DMode = 2 Then Fb[Row + Px] := DarkT[Fb[Row + Px]] Else Fb[Row + Px] := C;
              End;
            End;
      End;
    End;
    Exit;
  End;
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
            If (B And ($80 Shr K)) <> 0 Then PSet(X + (I - 1) * 8 + K, Y + R + (16 - FontH) Div 2, C);
      End;
    End
    Else
    Begin
      B := Glyph(UpCase(S[I]));
      If B >= 0 Then
        For R := 0 To 4 Do
          For K := 0 To 2 Do
            If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then RectF(X + (I - 1) * 8 + K * 2, Y + 3 + R * 2,
                                                                  X + (I - 1) * 8 + K * 2 + 1, Y + 4 + R * 2, C);
    End;
  End;
End;

Procedure TTextSh(X, Y : LongInt; S : String; C : LongInt);
Begin
  TText(X + 1, Y + 1, S, C_BLACK);
  TText(X, Y, S, C);
End;

Procedure TTextC(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TText(Cx - Length(S) * 4, Y, S, C);
End;

Procedure TTextCS(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TTextSh(Cx - Length(S) * 4, Y, S, C);
End;

Procedure TTextR(Xr, Y : LongInt; S : String; C : LongInt);
Begin
  TText(Xr - Length(S) * 8, Y, S, C);
End;

{ texte gras (deux passes) }
Procedure TBold(X, Y : LongInt; S : String; C : LongInt);
Begin
  TText(X, Y, S, C);
  TText(X + 1, Y, S, C);
End;

{ demi-hauteur (8 x 8 : une rangee sur deux) }
Procedure TSmall(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Ch : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    Ch := Ord(S[I]);
    If FontH > 0 Then
    Begin
      For R := 0 To 7 Do
      Begin
        B := Font[Ch * FontH + MinI(FontH - 1, R * FontH Div 8 + 1)] Or Font[Ch * FontH + MinI(FontH - 1, R * FontH Div 8)];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then PSet(X + (I - 1) * 7 + K, Y + R, C);
      End;
    End
    Else
    Begin
      B := Glyph(UpCase(S[I]));
      If B >= 0 Then
        For R := 0 To 4 Do
          For K := 0 To 2 Do
            If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then PSet(X + (I - 1) * 7 + K * 2, Y + 1 + R, C);
    End;
  End;
End;

Procedure TSmallC(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TSmall(Cx - Length(S) * 7 Div 2, Y, S, C);
End;

{ texte agrandi (facteur Sc) avec contour, degrade de C1 a C2 }
Procedure TBig(X, Y : LongInt; S : String; Sc, C1, C2, Co : LongInt);
Var I, R, K, B, Ch, Px, Py, A, Bb, N : LongInt;
Begin
  If FontH = 0 Then
  Begin
    TTextSh(X, Y, S, C2);
    Exit;
  End;
  N := FontH * Sc;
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
              RectF(Px - 1, Py - 1, Px + Sc, Py + Sc, Co);
              RectF(Px + 2, Py + 2, Px + Sc + 1, Py + Sc + 1, C_SHADOW);
            End
            Else
              For Bb := 0 To Sc - 1 Do HL(Px, Px + Sc - 1, Py + Bb, C1 + (C2 - C1) * (R * Sc + Bb) Div N);
          End;
      End;
    End;
End;

{ ---- relief d'OS/2 ---- }

Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HL(X1, X2, Y1, Lt); RectF(X1, Y1, X1, Y2, Lt);
  HL(X1, X2, Y2, Dk); RectF(X2, Y1, X2, Y2, Dk);
End;

Procedure PanelUp(X1, Y1, X2, Y2 : LongInt);
Begin
  RectF(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_WHITE, C_DGRAY);
End;

Procedure PanelIn(X1, Y1, X2, Y2, C : LongInt);
Begin
  RectF(X1, Y1, X2, Y2, C);
  Bevel(X1, Y1, X2, Y2, C_DGRAY, C_WHITE);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BLACK, C_LGRAY);
End;

{ boite de dialogue d'OS/2 dessinee : ombre, cadre, barre de titre }
Procedure DlgBox(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  RectDark(X1 + 5, Y1 + 5, X2 + 5, Y2 + 5);
  RectF(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_LGRAY, C_BLACK);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_WHITE, C_DGRAY);
  RectF(X1 + 3, Y1 + 3, X2 - 3, Y1 + 20, C_TITLE);
  RectF(X1 + 5, Y1 + 5, X1 + 20, Y1 + 18, C_GRAY);
  Bevel(X1 + 5, Y1 + 5, X1 + 20, Y1 + 18, C_WHITE, C_DGRAY);
  RectF(X1 + 8, Y1 + 11, X1 + 17, Y1 + 12, C_TEXT);
  TTextC((X1 + X2) Div 2 + 8, Y1 + 4, T, C_WHITE);
End;

{ bouton d'OS/2 (Def : bouton par defaut, cadre epais) }
Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; Def, Down : Boolean);
Begin
  If Def Then RectO(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_BLACK);
  RectF(X1, Y1, X2, Y2, C_GRAY);
  If Down Then Bevel(X1, Y1, X2, Y2, C_DGRAY, C_WHITE) Else
  Begin
    Bevel(X1, Y1, X2, Y2, C_WHITE, C_BLACK);
    Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_LGRAY, C_DGRAY);
  End;
  TTextC((X1 + X2) Div 2 + Ord(Down), (Y1 + Y2) Div 2 - 7 + Ord(Down), S, C_TEXT);
End;

{ afficheur numerique (cristaux liquides verts) }
Procedure Lcd(X1, Y1, X2, Y2 : LongInt; S : String);
Begin
  PanelIn(X1, Y1, X2, Y2, C_LCD);
  TText(X2 - 6 - Length(S) * 8 + 1, (Y1 + Y2) Div 2 - 7, S, C_LCDOFF);
  TText(X2 - 6 - Length(S) * 8, (Y1 + Y2) Div 2 - 8, S, C_LCDON);
End;

{ copie du fond dans l'image }
Procedure BgToFb;
Begin
  Move(Bg, Fb, SizeOf(Fb));
End;

Procedure FbToBg;
Begin
  Move(Fb, Bg, SizeOf(Fb));
End;

{ voile sombre sur un rectangle }
Procedure Veil(X1, Y1, X2, Y2 : LongInt);
Begin
  RectDark(X1, Y1, X2, Y2);
End;

{ ==================================================================== }
{ Pays : codes, noms, drapeaux, couleurs des combinaisons, athletes     }
{ ==================================================================== }

Const
  NCTRY = 25;
  F_VTRI = 0; F_HTRI = 1; F_HBI = 2; F_NORD = 3; F_CAN = 4; F_USA = 5; F_JPN = 6; F_SUI = 7; F_GBR = 8;
  F_KOR = 9; F_CHN = 10; F_CZE = 11; F_ESP = 12; F_AUS = 13; F_BRA = 14;
  CCode : Array[0..NCTRY - 1] Of String[3] = (
    'FRA', 'CAN', 'USA', 'GBR', 'GER', 'AUT', 'SUI', 'ITA', 'NOR', 'SWE', 'FIN',
    'JPN', 'KOR', 'CHN', 'NED', 'CZE', 'POL', 'ESP', 'BEL', 'IRL', 'UKR', 'DEN', 'AUS', 'BRA', 'RUS');
  CName : Array[0..NCTRY - 1] Of String[16] = (
    'France', 'Canada', #144'tats-Unis', 'Royaume-Uni', 'Allemagne', 'Autriche', 'Suisse', 'Italie',
    'Norv'#138'ge', 'Su'#138'de', 'Finlande', 'Japon', 'Cor'#130'e du Sud', 'Chine', 'Pays-Bas', 'Tch'#130'quie',
    'Pologne', 'Espagne', 'Belgique', 'Irlande', 'Ukraine', 'Danemark', 'Australie', 'Br'#130'sil', 'Russie');
  { type de drapeau et trois couleurs (codes de FlagCol) }
  CFlag : Array[0..NCTRY - 1] Of LongInt = (
    F_VTRI, F_CAN, F_USA, F_GBR, F_HTRI, F_HTRI, F_SUI, F_VTRI, F_NORD, F_NORD, F_NORD,
    F_JPN, F_KOR, F_CHN, F_HTRI, F_CZE, F_HBI, F_ESP, F_VTRI, F_VTRI, F_HBI, F_NORD, F_AUS, F_BRA, F_HTRI);
  { codes de couleur : 0 blanc 1 rouge 2 bleu 3 bleu marine 4 jaune 5 vert 6 noir 7 orange 8 bleu clair 9 or }
  CFc1 : Array[0..NCTRY - 1] Of LongInt = (3, 1, 3, 3, 6, 1, 1, 5, 1, 2, 0, 0, 0, 1, 1, 0, 0, 1, 6, 5, 2, 1, 3, 5, 0);
  CFc2 : Array[0..NCTRY - 1] Of LongInt = (0, 0, 1, 1, 1, 0, 0, 0, 0, 4, 2, 1, 1, 4, 0, 1, 1, 4, 4, 0, 4, 0, 1, 4, 2);
  CFc3 : Array[0..NCTRY - 1] Of LongInt = (1, 1, 0, 0, 9, 1, 0, 1, 3, 4, 2, 1, 2, 4, 2, 2, 1, 1, 1, 7, 4, 0, 0, 3, 1);
  { combinaison : teinte principale et secondaire }
  CSuit1 : Array[0..NCTRY - 1] Of LongInt = (
    H_BLUE, H_RED, H_NAVY, H_NAVY, H_GRAY, H_RED, H_RED, H_BLUE, H_RED, H_YEL, H_SILVER,
    H_SILVER, H_BLUE, H_RED, H_ORANGE, H_RED, H_SILVER, H_RED, H_YEL, H_GREEN, H_BLUE, H_RED, H_GREEN, H_YEL, H_RED);
  CSuit2 : Array[0..NCTRY - 1] Of LongInt = (
    H_SILVER, H_SILVER, H_RED, H_RED, H_GOLD, H_SILVER, H_SILVER, H_SILVER, H_NAVY, H_BLUE, H_BLUE,
    H_RED, H_RED, H_YEL, H_SILVER, H_BLUE, H_RED, H_YEL, H_GRAY, H_SILVER, H_YEL, H_SILVER, H_GOLD, H_GREEN, H_BLUE);
  { noms des athletes de l'ordinateur (inventes) }
  CAth : Array[0..NCTRY * 3 - 1] Of String[12] = (
    'Durand', 'Lefebvre', 'Girard', 'Tremblay', 'Gagnon', 'Bouchard', 'Carter', 'Miller', 'Bennett',
    'Hughes', 'Fletcher', 'Ashby', 'Weber', 'Brandt', 'Kessler', 'Gruber', 'Steiner', 'Huber',
    'Favre', 'Keller', 'Imboden', 'Rossi', 'Colombo', 'Bianchi', 'Hansen', 'Berg', 'Solberg',
    'Lindqvist', 'Nilsson', 'Ekdahl', 'Virtanen', 'Laine', 'Korhonen', 'Sato', 'Kimura', 'Takeda',
    'Kim', 'Park', 'Choi', 'Wang', 'Zhou', 'Li', 'De Vries', 'Bakker', 'Visser',
    'Novak', 'Dvorak', 'Svoboda', 'Nowak', 'Kowalski', 'Zielinski', 'Garcia', 'Navarro', 'Ortega',
    'Peeters', 'Maes', 'Janssens', 'Murphy', 'Byrne', 'Kelly', 'Bondar', 'Melnyk', 'Kovalenko',
    'Jensen', 'Larsen', 'Holm', 'Wilson', 'Cooper', 'Mitchell', 'Silva', 'Souza', 'Costa', 'Ivanov', 'Orlov', 'Petrov');

Function FlagCol(K : LongInt) : LongInt; Register;
Begin
  Case K Of
    0 : FlagCol := C_WHITE;
    1 : FlagCol := Rmp(H_RED, 5);
    2 : FlagCol := Rmp(H_BLUE, 5);
    3 : FlagCol := Rmp(H_NAVY, 5);
    4 : FlagCol := Rmp(H_YEL, 5);
    5 : FlagCol := Rmp(H_GREEN, 5);
    6 : FlagCol := C_BLACK;
    7 : FlagCol := Rmp(H_ORANGE, 5);
    8 : FlagCol := Rmp(H_BLUE, 6);
  Else
    FlagCol := Rmp(H_GOLD, 5);
  End;
End;

{ Union Jack (U, V sur 0..1023) }
Function UJack(U, V : LongInt) : LongInt; Register;
Var Du, Dv, C : LongInt;
Begin
  C := Rmp(H_NAVY, 5);
  Du := AbsI(U - 512); Dv := AbsI(V - 512) * 2;
  If AbsI(Du - Dv) < 110 Then C := C_WHITE;
  If (AbsI(Du - Dv) < 45) And (((U < 512) = (V < 512)) Xor (Du > Dv)) Then C := Rmp(H_RED, 5)
  Else If AbsI(Du - Dv) < 30 Then C := Rmp(H_RED, 5);
  If (Du < 120) Or (AbsI(V - 512) < 130) Then C := C_WHITE;
  If (Du < 70) Or (AbsI(V - 512) < 80) Then C := Rmp(H_RED, 5);
  UJack := C;
End;

{ etoile a cinq branches approchee : point (U, V) dans l'etoile de centre (Cx, Cy), rayon R }
Function InStar(U, V, Cx, Cy, R : LongInt) : Boolean;
Var Dx, Dy, D, A, Rr : LongInt;
Begin
  Dx := U - Cx; Dy := V - Cy;
  D := ISqrt(Dx * Dx + Dy * Dy);
  If D > R Then
  Begin
    InStar := False;
    Exit;
  End;
  A := IAtan(Dx, -Dy);
  A := (A + 1024 - 0) Mod 205;
  If A > 102 Then A := 205 - A;
  Rr := R * 4 Div 10 + (R * 6 Div 10) * (102 - A) Div 102;
  InStar := D <= Rr;
End;

{ couleur du drapeau du pays N au point (U, V), U et V sur 0..1023 }
Function FlagAt(N, U, V : LongInt) : LongInt; Register;
Var C1, C2, C3, Du, Dv, R : LongInt;
Begin
  C1 := FlagCol(CFc1[N]); C2 := FlagCol(CFc2[N]); C3 := FlagCol(CFc3[N]);
  Case CFlag[N] Of
    F_VTRI : If U < 341 Then FlagAt := C1 Else If U < 683 Then FlagAt := C2 Else FlagAt := C3;
    F_HTRI : If V < 341 Then FlagAt := C1 Else If V < 683 Then FlagAt := C2 Else FlagAt := C3;
    F_HBI : If V < 512 Then FlagAt := C1 Else FlagAt := C2;
    F_NORD :
      Begin
        FlagAt := C1;
        If (AbsI(U - 380) < 100) Or (AbsI(V - 512) < 140) Then FlagAt := C2;
        If (C3 <> C2) And ((AbsI(U - 380) < 50) Or (AbsI(V - 512) < 70)) Then FlagAt := C3;
      End;
    F_CAN :
      Begin
        If (U < 256) Or (U >= 768) Then FlagAt := C1 Else FlagAt := C2;
        { feuille d'erable stylisee }
        Du := AbsI(U - 512); Dv := V - 512;
        If (Du < 30) And (Dv > 0) And (Dv < 300) Then FlagAt := C1;
        If (Dv > -330) And (Dv < 230) And (Du * 1024 Div 210 < 1024 - AbsI(Dv + 50) * 1024 Div 300 + (Hash(Dv Div 60, 0, 3) And 255) - 128) Then
          FlagAt := C1;
        If (Dv > -120) And (Dv < 80) And (Du < 230 - AbsI(Dv + 20)) Then FlagAt := C1;
      End;
    F_USA :
      Begin
        If ((V * 13 Div 1024) And 1) = 0 Then FlagAt := C2 Else FlagAt := C3;
        If (U < 410) And (V < 552) Then
        Begin
          FlagAt := C1;
          If ((U Mod 68) < 24) And ((V Mod 92) < 30) And (((U Div 68 + V Div 92) And 1) = 0) Then FlagAt := C_WHITE;
        End;
      End;
    F_JPN :
      Begin
        Du := (U - 512) * 3 Div 2; Dv := V - 512;
        If Du * Du + Dv * Dv < 300 * 300 Then FlagAt := C2 Else FlagAt := C1;
      End;
    F_SUI :
      Begin
        FlagAt := C1;
        If ((AbsI(U - 512) < 70) And (AbsI(V - 512) < 270)) Or ((AbsI(U - 512) < 200) And (AbsI(V - 512) < 95)) Then
          FlagAt := C2;
      End;
    F_GBR : FlagAt := UJack(U, V);
    F_KOR :
      Begin
        FlagAt := C1;
        Du := (U - 512) * 3 Div 2; Dv := V - 512;
        R := Du * Du + Dv * Dv;
        If R < 270 * 270 Then
        Begin
          If Dv + (Du Div 4) < 0 Then FlagAt := C2 Else FlagAt := C3;
        End
        Else If ((U < 250) Or (U > 774)) And ((V < 280) Or (V > 744)) And (((V Div 40) Mod 2) = 0) And
                (AbsI(AbsI(U - 512) - 380) < 70) Then FlagAt := C_BLACK;
      End;
    F_CHN :
      Begin
        FlagAt := C1;
        If InStar(U, V, 170, 260, 150) Or InStar(U, V, 340, 100, 50) Or InStar(U, V, 410, 200, 50) Or
           InStar(U, V, 410, 330, 50) Or InStar(U, V, 340, 430, 50) Then FlagAt := C2;
      End;
    F_CZE :
      Begin
        If V < 512 Then FlagAt := C1 Else FlagAt := C2;
        If U * 2 < 1024 - AbsI(V - 512) * 2 Then FlagAt := C3;
      End;
    F_ESP :
      Begin
        If (V < 256) Or (V >= 768) Then FlagAt := C1 Else FlagAt := C2;
        { armoiries simplifiees pres de la hampe }
        If (U > 230) And (U < 400) And (V > 330) And (V < 700) Then
        Begin
          FlagAt := Rmp(H_RED, 4);
          If (U < 315) And (V < 515) Then FlagAt := Rmp(H_RED, 3);
          If (U >= 315) And (V < 515) Then FlagAt := C_WHITE;
          If (U < 315) And (V >= 515) Then FlagAt := Rmp(H_YEL, 6);
          If (AbsI(U - 315) < 12) Or (AbsI(V - 515) < 12) Then FlagAt := Rmp(H_GOLD, 3);
        End;
        If (U > 250) And (U < 380) And (V > 270) And (V <= 330) Then FlagAt := Rmp(H_GOLD, 4);
        If ((AbsI(U - 200) < 22) Or (AbsI(U - 430) < 22)) And (V > 330) And (V < 720) Then FlagAt := C_WHITE;
      End;
    F_AUS :
      Begin
        FlagAt := C1;
        If (U < 512) And (V < 512) Then FlagAt := UJack(U * 2, V * 2);
        If InStar(U, V, 256, 770, 110) Then FlagAt := C_WHITE;
        If InStar(U, V, 770, 200, 55) Or InStar(U, V, 640, 470, 55) Or InStar(U, V, 900, 400, 55) Or
           InStar(U, V, 770, 830, 60) Or InStar(U, V, 830, 560, 30) Then FlagAt := C_WHITE;
      End;
    F_BRA :
      Begin
        FlagAt := C1;
        If AbsI(U - 512) * 10 Div 8 + AbsI(V - 512) * 10 Div 7 < 440 * 10 Div 8 Then FlagAt := C2;
        Du := (U - 512) * 3 Div 2; Dv := V - 512;
        R := Du * Du + Dv * Dv;
        If R < 230 * 230 Then
        Begin
          FlagAt := C3;
          If AbsI(Dv + Du Div 5 + 20) < 22 Then FlagAt := C_WHITE
          Else If (Dv > 0) And ((Hash(U Div 40, V Div 40, 7) And 7) = 0) And ((U Mod 40) < 12) And ((V Mod 40) < 12) Then
            FlagAt := C_WHITE;
        End;
      End;
  Else
    FlagAt := C1;
  End;
End;

{ drapeau au rectangle (X, Y, W, H) ; Wv : amplitude de l'ondulation }
Procedure DrawFlag(N, X, Y, W, H, Wv, Ph : LongInt);
Var I, J, Off, Sl, C, Sh : LongInt;
Begin
  If (N < 0) Or (N >= NCTRY) Or (W < 2) Or (H < 2) Then Exit;
  For I := 0 To W - 1 Do
  Begin
    Off := 0; Sl := 0;
    If Wv <> 0 Then
    Begin
      Off := Wv * ISin(Ph + I * 40) * I Div (W * 1024);
      Sl := ICos(Ph + I * 40);
    End;
    For J := 0 To H - 1 Do
    Begin
      C := FlagAt(N, I * 1024 Div W, J * 1024 Div H);
      Sh := 0;
      If Wv <> 0 Then
      Begin
        If Sl > 600 Then C := LiteT[C] Else If Sl < -600 Then C := DarkT[C];
      End;
      PSet(X + I, Y + J + Off, C);
    End;
  End;
  If Wv = 0 Then RectO(X - 1, Y - 1, X + W, Y + H, C_OUT);
End;

{ mat avec drapeau qui flotte }
Procedure FlagPole(X, Ybot, Hp, N, W, H, Ph : LongInt);
Begin
  RectF(X, Ybot - Hp, X + 1, Ybot, Rmp(H_SILVER, 6));
  PSet(X + 1, Ybot - Hp, Rmp(H_SILVER, 3));
  RectF(X, Ybot - Hp - 2, X + 1, Ybot - Hp - 1, Rmp(H_GOLD, 6));
  DrawFlag(N, X + 2, Ybot - Hp, W, H, 3, Ph);
End;

{ ==================================================================== }
{ Decor : sapins, chalets, montagnes, nuages, foule, panneaux           }
{ ==================================================================== }

{ sapin enneige : pied a (X, Yb), hauteur H ; Sn : neige (0..3) }
Procedure Pine(X, Yb, H, Sn, K : LongInt);
Var L, Nl, Ly, Lw, Lh, Y, W, I, Dk, Md, Lt, Hh, Tw : LongInt;
Begin
  If H < 6 Then
  Begin
    TriF(X, Yb - H, X - H Div 3, Yb, X + H Div 3, Yb, Rmp(H_PINE, 3));
    If Sn > 0 Then PSet(X, Yb - H, P_SNOW + 13);
    Exit;
  End;
  Dk := Rmp(H_PINE, 2); Md := Rmp(H_PINE, 4); Lt := Rmp(H_PINE, 6);
  Tw := MaxI(1, H Div 14);
  RectF(X - Tw, Yb - H Div 6, X + Tw, Yb, Rmp(H_BROWN, 3));
  Nl := 3 + H Div 30;
  If Nl > 6 Then Nl := 6;
  For L := 0 To Nl - 1 Do
  Begin
    Ly := Yb - H Div 8 - (H * 7 Div 8) * L Div Nl;              { base de l'etage }
    Lh := (H * 7 Div 8) * 2 Div (Nl + 1);                      { hauteur de l'etage }
    Lw := (H Div 3) * (Nl - L + 1) Div (Nl + 1) + 1;           { demi-largeur }
    For Y := 0 To Lh Do
    Begin
      W := Lw * Y Div MaxI(1, Lh);
      Hh := Ly - Lh + Y;
      { cote ombre a gauche, eclaire a droite, bord dentele }
      I := (Hash(X + L, Y, K) And 3) - 1;
      HL(X - W - I, X - W Div 3, Hh, Dk);
      HL(X - W Div 3 + 1, X + W Div 3, Hh, Md);
      HL(X + W Div 3 + 1, X + W + I, Hh, Lt);
      { neige sur les branches }
      If (Sn > 0) And (Y > Lh - 2 - Sn) Then
      Begin
        If (Hash(X, Hh, K + 7) And 3) <> 0 Then HL(X - W + 1, X + W - 1 - (Hash(Hh, X, K) And 1), Hh, P_SNOW + 12 + (Y And 1) * 3);
      End
      Else If (Sn > 1) And (Y < Lh Div 2) And (W > 2) Then
      Begin
        If ((Hash(X, Hh, K + 3) And 7) = 0) Then PSet(X + W Div 2, Hh, P_SNOW + 15);
        If ((Hash(X, Hh, K + 5) And 7) = 0) Then PSet(X - W Div 2, Hh, P_SNOW + 11);
      End;
    End;
  End;
  If Sn > 0 Then
  Begin
    PSet(X, Yb - H, P_SNOW + 15);
    HL(X - 1, X + 1, Yb - H + 1, P_SNOW + 14);
  End;
End;

{ chalet de bois : pied a (X, Yb), largeur W ; toit rouge ou brun, neige }
Procedure Chalet(X, Yb, W, Roof : LongInt);
Var H, Y, Rw, K, Wd, Rc : LongInt;
Begin
  H := W * 2 Div 3;
  Wd := Rmp(H_BROWN, 4);
  RectF(X - W Div 2, Yb - H, X + W Div 2, Yb, Wd);
  For Y := Yb - H To Yb Do
    If (Y Mod 3) = 0 Then HL(X - W Div 2, X + W Div 2, Y, Rmp(H_BROWN, 3));
  HL(X + W Div 4, X + W Div 2, Yb - H, Rmp(H_BROWN, 2));
  { fenetres eclairees et volets }
  For K := 0 To 1 Do
  Begin
    RectF(X - W Div 3 + K * (W Div 2), Yb - H * 2 Div 3, X - W Div 3 + K * (W Div 2) + W Div 6, Yb - H Div 3, Rmp(H_YEL, 6));
    RectO(X - W Div 3 + K * (W Div 2), Yb - H * 2 Div 3, X - W Div 3 + K * (W Div 2) + W Div 6, Yb - H Div 3, Rmp(H_BROWN, 1));
  End;
  RectF(X - 1, Yb - H Div 3, X + W Div 8, Yb, Rmp(H_BROWN, 2));
  { toit en pente avec neige }
  Rw := W Div 2 + W Div 6;
  If Roof = 0 Then Rc := Rmp(H_RED, 3) Else Rc := Rmp(H_BROWN, 2);
  TriF(X - Rw, Yb - H, X + Rw, Yb - H, X, Yb - H - W Div 2, Rc);
  TriF(X - Rw, Yb - H - 1, X, Yb - H - W Div 2 - 1, X - Rw + W Div 5, Yb - H - 1, P_SNOW + 15);
  TriF(X + Rw, Yb - H - 1, X, Yb - H - W Div 2 - 1, X + Rw - W Div 5, Yb - H - 1, P_SNOW + 12);
  HL(X - Rw, X + Rw, Yb - H, P_SNOW + 13);
  { cheminee }
  RectF(X + W Div 5, Yb - H - W Div 2, X + W Div 5 + MaxI(2, W Div 10), Yb - H - W Div 4, Rmp(H_ROCK, 3));
  HL(X + W Div 5, X + W Div 5 + MaxI(2, W Div 10), Yb - H - W Div 2, P_SNOW + 15);
End;

{ eglise avec clocher }
Procedure Church(X, Yb, W : LongInt);
Var H, Tw, Th : LongInt;
Begin
  H := W Div 2;
  RectF(X - W Div 2, Yb - H, X + W Div 3, Yb, P_SNOW + 13);
  RectF(X - W Div 2, Yb - H, X - W Div 2 + 1, Yb, P_SNOW + 9);
  TriF(X - W Div 2 - 2, Yb - H, X + W Div 3 + 2, Yb - H, X - W Div 12, Yb - H - W Div 3, Rmp(H_RED, 3));
  HL(X - W Div 2 - 2, X + W Div 3 + 2, Yb - H, P_SNOW + 15);
  Tw := MaxI(3, W Div 5); Th := W * 3 Div 2;
  RectF(X + W Div 3, Yb - Th, X + W Div 3 + Tw, Yb, P_SNOW + 14);
  RectF(X + W Div 3, Yb - Th, X + W Div 3, Yb, P_SNOW + 10);
  RectF(X + W Div 3 + 1, Yb - Th + 4, X + W Div 3 + Tw - 1, Yb - Th + 6, Rmp(H_BROWN, 1));
  Disc(X + W Div 3 + Tw Div 2, Yb - Th + 10, MaxI(1, Tw Div 3), Rmp(H_GOLD, 5));
  TriF(X + W Div 3 - 1, Yb - Th, X + W Div 3 + Tw + 1, Yb - Th, X + W Div 3 + Tw Div 2, Yb - Th - W Div 2, Rmp(H_GREEN, 2));
  VL(X + W Div 3 + Tw Div 2, Yb - Th - W Div 2 - 4, Yb - Th - W Div 2, Rmp(H_GOLD, 5));
  HL(X + W Div 3 + Tw Div 2 - 1, X + W Div 3 + Tw Div 2 + 1, Yb - Th - W Div 2 - 3, Rmp(H_GOLD, 5));
  RectF(X - W Div 3, Yb - H * 2 Div 3, X - W Div 3 + 2, Yb - H Div 4, Rmp(H_YEL, 5));
  RectF(X, Yb - H * 2 Div 3, X + 2, Yb - H Div 4, Rmp(H_YEL, 5));
End;

{ chaine de montagnes entre X1 et X2 : base Yb, hauteur Hm, enneigement ; Per : periode (0 : aucune) }
{ RidgeF : hauteur en 1/16 de point (pour une pente continue) }
Function RidgeF(X, Hm, K, Per : LongInt) : LongInt;
Var A, B, C, Xx : LongInt;
Begin
  Xx := X;
  If Per > 0 Then
  Begin
    Xx := X Mod Per;
    If Xx < 0 Then Xx := Xx + Per;
  End;
  A := VNoise(Xx, 256, K); B := VNoise(Xx, 64, K + 1); C := VNoise(Xx, 16, K + 2);
  If Per > 0 Then
  Begin
    { raccord des bords de la bande }
    If Xx > Per - 256 Then A := A + (VNoise(Xx - Per, 256, K) - A) * (Xx - (Per - 256)) Div 256;
    If Xx > Per - 64 Then B := B + (VNoise(Xx - Per, 64, K + 1) - B) * (Xx - (Per - 64)) Div 64;
    If Xx > Per - 16 Then C := C + (VNoise(Xx - Per, 16, K + 2) - C) * (Xx - (Per - 16)) Div 16;
  End;
  RidgeF := Hm * (A * 6 + B * 3 + C) Div 640;
End;

Function Ridge(X, Hm, K, Per : LongInt) : LongInt;
Begin
  Ridge := RidgeF(X, Hm, K, Per) Div 16;
End;

{ montagnes dans la ramp lointaine (Far : 1) ou proche (rocher/neige) ; eclairage venant de la gauche }
Procedure Mountains(X1, X2, Yb, Hm, K, Per, Far : LongInt);
Var X, Y, T, Sl, C, Snow, D, L, Bt, Gul : LongInt;
Begin
  For X := MaxI(X1, ClX1) To MinI(X2, ClX2) Do
  Begin
    T := Yb - Ridge(X, Hm, K, Per);
    { pente en 1/16 : > 0 la crete monte vers la gauche (versant eclaire) }
    Sl := RidgeF(X - 3, Hm, K, Per) - RidgeF(X + 3, Hm, K, Per);
    Snow := T + Hm Div 3 + VNoise(X, 24, K + 5) * Hm Div 3072 + VNoise(X, 6, K + 7) * 4 Div 1024;
    For Y := MaxI(T, ClY1) To MinI(Yb, ClY2) Do
    Begin
      D := (Y - T);
      Bt := Bayer[(Y And 3) * 4 + (X And 3)];
      { ravines : bruit 2D etire verticalement }
      Gul := VNoise2(X, Y Div 3, 9, K + 11);
      L := Sl * 2 + (Gul - 512) Div 6 - D * 4;
      If Far <> 0 Then
      Begin
        If Y < Snow Then
        Begin
          C := P_FAR + 4 + (L + 40 + Bt * 6) Div 48;
          If C > P_FAR + 7 Then C := P_FAR + 7;
          If C < P_FAR + 4 Then C := P_FAR + 4;
        End
        Else
        Begin
          C := P_FAR + 1 + (L + 64 + Bt * 6) Div 64 - (Y - Snow) * 2 Div MaxI(1, Yb - Snow + 1);
          If C > P_FAR + 4 Then C := P_FAR + 4;
          If C < P_FAR Then C := P_FAR;
        End;
      End
      Else
      Begin
        If Y < Snow Then
        Begin
          C := P_SNOW + 11 + (L + Bt * 5) Div 24;
          If C > P_SNOW + 15 Then C := P_SNOW + 15;
          If C < P_SNOW + 6 Then C := P_SNOW + 6;
        End
        Else If Gul > 700 Then C := P_SNOW + 9 + Ord(Sl > 0) * 3
        Else
        Begin
          C := 3 + (L + 32 + Bt * 6) Div 48 - MinI(2, (Y - Snow) * 3 Div MaxI(1, Yb - Snow + 1));
          C := Rmp(H_ROCK, Clamp(C, 0, 7));
        End;
      End;
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
  End;
End;

{ foret lointaine : bande sombre dentelee (sapins serres) entre Yt et Yb }
Procedure ForestBand(X1, X2, Yt, Yb, K, Snowy : LongInt);
Var X, H, Y, C : LongInt;
Begin
  For X := MaxI(X1, ClX1) To MinI(X2, ClX2) Do
  Begin
    H := (Hash(X Div 3, 0, K) And 7) + VNoise(X, 40, K) * (Yb - Yt) Div 2048;
    If (X Mod 3) = 1 Then H := H + 2;
    For Y := MaxI(Yt + (Yb - Yt) Div 2 - H, ClY1) To MinI(Yb, ClY2) Do
    Begin
      C := Rmp(H_PINE, 1 + Ord(((X + Y) Mod 3) = 0));
      If (Snowy <> 0) And ((Hash(X, Y, K) And 7) = 0) Then C := P_SNOW + 9;
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
  End;
End;

{ nuage doux }
Procedure Cloud(Cx, Cy, W, K : LongInt);
Var I, R, X, Y, Dx, Dy, C : LongInt;
Begin
  For I := 0 To 6 Do
  Begin
    X := Cx + (I - 3) * W Div 8 + (Hash(I, 0, K) And 7) - 3;
    Y := Cy - (Hash(I, 1, K) And 3) - (3 - AbsI(I - 3)) * W Div 24;
    R := W Div 7 + (Hash(I, 2, K) And 3);
    For Dy := -R To R Div 2 Do
      For Dx := -R To R Do
        If Dx * Dx + Dy * Dy <= R * R Then
        Begin
          If Dy < -R Div 3 Then C := C_WHITE Else C := P_SNOW + 13 - Ord(Dy > 0) * 2;
          If Bayer[((Y + Dy) And 3) * 4 + ((X + Dx) And 3)] < 3 + (Dx * Dx + Dy * Dy) * 12 Div (R * R + 1) - 8 Then Continue;
          PSet(X + Dx, Y + Dy, C);
        End;
  End;
End;

{ foule dans des gradins : rangees de spectateurs (petits personnages) }
Procedure Crowd(X1, Y1, X2, Y2, Sz, K : LongInt);
Var X, Y, R, C, Hc, Rw, Sk, Arm : LongInt;
Begin
  If Sz < 2 Then Sz := 2;
  Rw := Sz * 2 + 1;
  { fond des gradins (sombre) : la foule se detache sans scintiller }
  RectF(X1, Y1, X2, Y2, Rmp(H_NAVY, 1));
  Y := Y2;
  R := 0;
  While Y - Rw >= Y1 - Sz Do
  Begin
    { marche du gradin }
    HL(X1, X2, Y, Rmp(H_GRAY, 2));
    HL(X1, X2, Y - 1, Rmp(H_GRAY, 4));
    X := X1 + (R And 1) * Sz Div 2;
    While X <= X2 Do
    Begin
      C := Hash(X, Y, K);
      If (C And 31) <> 0 Then
      Begin
        Case (C Shr 5) Mod 10 Of
          0 : Hc := P_CROWD + ((C Shr 9) And 7);
          1 : Hc := Rmp(H_GRAY, 3 + ((C Shr 9) And 1));
          2 : Hc := Rmp(H_RED, 3 + ((C Shr 9) And 1));
          3 : Hc := Rmp(H_BLUE, 3 + ((C Shr 9) And 1));
          4 : Hc := Rmp(H_YEL, 4);
          5 : Hc := Rmp(H_GREEN, 3);
          6 : Hc := Rmp(H_NAVY, 4);
          7 : Hc := Rmp(H_BROWN, 4);
          8 : Hc := Rmp(H_PURPLE, 3);
        Else
          Hc := Rmp(H_GRAY, 6);
        End;
        { corps, tete, bonnet ou bras leves }
        RectF(X, Y - 1 - Sz, X + Sz - 1, Y - 2, Hc);
        Sk := Rmp(H_SKIN, 4 + ((C Shr 12) And 1));
        RectF(X + Sz Div 4, Y - 2 - Sz - Sz Div 2, X + Sz - 1 - Sz Div 4, Y - 2 - Sz, Sk);
        If ((C Shr 13) And 3) = 0 Then HL(X + Sz Div 4, X + Sz - 1 - Sz Div 4, Y - 2 - Sz - Sz Div 2, P_CROWD + ((C Shr 15) And 7));
        Arm := (C Shr 17) And 7;
        If Arm = 0 Then
        Begin
          VL(X - 1, Y - 2 - Sz * 2, Y - 2 - Sz, P_CROWD + ((C Shr 20) And 7));
          VL(X + Sz, Y - 2 - Sz * 2, Y - 2 - Sz, P_CROWD + ((C Shr 20) And 7));
        End
        Else If Arm = 1 Then RectF(X + Sz, Y - 2 - Sz * 2, X + Sz + 1, Y - 2 - Sz - 2, P_CROWD + ((C Shr 20) And 7));
      End;
      X := X + Sz + 1;
    End;
    Y := Y - Rw;
    Inc(R);
  End;
End;

{ panneau publicitaire (marques inventees) }
Const
  NADS = 8;
  AdTxt : Array[0..NADS - 1] Of String[15] = (
    'NEIGEX', 'GLACIA', 'CHOCOLAT ALPIN', 'SKIMAX', 'LAITERIE DU COL', 'OS2-ZERO', 'BOREAL TV', 'FROMAGES ALPINS');
  AdBg : Array[0..NADS - 1] Of LongInt = (H_BLUE, H_RED, H_BROWN, H_YEL, H_GREEN, H_NAVY, H_PURPLE, H_ORANGE);

Procedure AdBoard(X1, Y1, X2, Y2, N : LongInt);
Var Fc, S : LongInt; T : String;
Begin
  N := N Mod NADS;
  RectF(X1, Y1, X2, Y2, Rmp(AdBg[N], 4));
  HL(X1, X2, Y1, Rmp(AdBg[N], 6)); HL(X1, X2, Y2, Rmp(AdBg[N], 2));
  If AdBg[N] = H_YEL Then Fc := Rmp(H_NAVY, 4) Else Fc := C_WHITE;
  T := AdTxt[N];
  If Y2 - Y1 >= 14 Then
  Begin
    S := (X2 - X1 - Length(T) * 8) Div 2;
    If S < 0 Then S := 0;
    TText(X1 + S, (Y1 + Y2) Div 2 - 7, T, Fc);
  End
  Else
  Begin
    S := (X2 - X1 - Length(T) * 7) Div 2;
    If S < 0 Then S := 0;
    TSmall(X1 + S, (Y1 + Y2) Div 2 - 3, T, Fc);
  End;
End;

{ cloture de bois ou filet de securite }
Procedure Fence(X1, X2, Yb, H, C : LongInt);
Var X : LongInt;
Begin
  HL(X1, X2, Yb - H, C);
  HL(X1, X2, Yb - H Div 2, C);
  X := X1;
  While X <= X2 Do
  Begin
    VL(X, Yb - H - 1, Yb, DarkT[C]);
    X := X + 8;
  End;
End;

{ ==================================================================== }
{ Atlas de sprites (fond transparent = 0) et dessin a l'echelle         }
{ ==================================================================== }

Const
  NSPR = 16;
  SP_PINE = 0; SP_PINE2 = 1; SP_PINE3 = 2; SP_CHALET = 3; SP_POLE = 4; SP_FANS = 5; SP_ROCK = 6; SP_SIGN = 7;
  SP_ARCH = 8; SP_LAMP = 9; SP_FLAGR = 10; SP_FLAGB = 11; SP_CABIN = 12; SP_BUSH = 13; SP_FANS2 = 14; SP_TARGET = 15;
  SPRMAX = 110000;

Var
  SprB : Array[0..SPRMAX - 1] Of Byte;
  SprO, SprW, SprH : Array[0..NSPR - 1] Of LongInt;
  SprTop : LongInt;

{ capture d'un rectangle de Fb (la couleur 0 reste transparente) }
Procedure SprCapture(N, X, Y, W, H : LongInt);
Var I, J : LongInt;
Begin
  If SprTop + W * H > SPRMAX Then Exit;
  SprO[N] := SprTop; SprW[N] := W; SprH[N] := H;
  For J := 0 To H - 1 Do Move(Fb[(SCRH - 1 - (Y + J)) * SCRW + X], SprB[SprTop + J * W], W);
  SprTop := SprTop + W * H;
End;

{ sprite N a l'echelle Sc/256, pied au milieu en (Cx, Yb) ; Fog : brume (0..2) }
Procedure SprDraw(N, Cx, Yb, Sc, Fog : LongInt);
Var W, H, X1, Y1, X, Y, Sx, Sy, Dw, Dh, C, Base, Xa, Xb, Ya, Yb2, Row, Q, Rm, Rx : LongInt;
Begin
  If (N < 0) Or (N >= NSPR) Or (Sc <= 0) Then Exit;
  W := SprW[N]; H := SprH[N];
  If W = 0 Then Exit;
  Dw := W * Sc Div 256; Dh := H * Sc Div 256;
  If (Dw < 1) Or (Dh < 1) Then Exit;
  X1 := Cx - Dw Div 2; Y1 := Yb - Dh;
  Xa := MaxI(X1, ClX1); Xb := MinI(X1 + Dw - 1, ClX2);
  Ya := MaxI(Y1, ClY1); Yb2 := MinI(Yb - 1, ClY2);
  If (Xa > Xb) Or (Ya > Yb2) Then Exit;
  { demande 278 : la colonne source (X - X1) * W Div Dw avance par un
    quotient et un reste (meme valeur, sans division par point) }
  Q := W Div Dw; Rm := W Mod Dw;
  For Y := Ya To Yb2 Do
  Begin
    Sy := (Y - Y1) * H Div Dh;
    Row := SprO[N] + Sy * W;
    Base := (SCRH - 1 - Y) * SCRW;
    Sx := (Xa - X1) * W Div Dw; Rx := (Xa - X1) * W Mod Dw;
    For X := Xa To Xb Do
    Begin
      C := SprB[Row + Sx];
      Sx := Sx + Q; Rx := Rx + Rm;
      If Rx >= Dw Then
      Begin
        Rx := Rx - Dw; Inc(Sx);
      End;
      If C <> 0 Then
      Begin
        If Fog = 1 Then C := FogT[C] Else If Fog >= 2 Then C := FogT[FogT[C]];
        Fb[Base + X] := C;
      End;
    End;
  End;
End;

{ ---- flocons de neige et feux d'artifice ---- }

Const
  NFLK = 120; NFW = 260;

Var
  FkX, FkY, FkV, FkS : Array[0..NFLK - 1] Of LongInt;
  FwX, FwY, FwVx, FwVy, FwC, FwT : Array[0..NFW - 1] Of LongInt;
  NFwOn : LongInt;

Procedure FlakesInit;
Var K : LongInt;
Begin
  For K := 0 To NFLK - 1 Do
  Begin
    FkX[K] := VRnd(SCRW * 16); FkY[K] := VRnd(SCRH * 16);
    FkV[K] := 6 + VRnd(14); FkS[K] := VRnd(3);
  End;
End;

Procedure FlakesStep(Ymax : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NFLK - 1 Do
  Begin
    FkY[K] := FkY[K] + FkV[K];
    FkX[K] := FkX[K] + ISin(Frm * 9 + K * 77) Div 200;
    If FkY[K] Div 16 > Ymax Then
    Begin
      FkY[K] := -VRnd(80); FkX[K] := VRnd(SCRW * 16);
    End;
    If FkX[K] < 0 Then FkX[K] := FkX[K] + SCRW * 16;
    If FkX[K] >= SCRW * 16 Then FkX[K] := FkX[K] - SCRW * 16;
  End;
End;

Procedure FlakesDraw;
Var K, X, Y : LongInt;
Begin
  For K := 0 To NFLK - 1 Do
  Begin
    X := FkX[K] Div 16; Y := FkY[K] Div 16;
    If FkS[K] = 2 Then
    Begin
      PSet(X, Y, C_WHITE); PSet(X + 1, Y, P_SNOW + 13); PSet(X, Y + 1, P_SNOW + 13); PSet(X - 1, Y, P_SNOW + 11);
      PSet(X, Y - 1, P_SNOW + 11);
    End
    Else If FkS[K] = 1 Then
    Begin
      PSet(X, Y, C_WHITE); PSet(X + 1, Y, P_SNOW + 12);
    End
    Else PSet(X, Y, P_SNOW + 12);
  End;
End;

{ fusee qui eclate en (X, Y) }
Procedure FwBurst(X, Y, C, N : LongInt);
Var K, J, A, V : LongInt;
Begin
  J := 0;
  For K := 0 To NFW - 1 Do
    If (FwT[K] <= 0) And (J < N) Then
    Begin
      A := J * 1024 Div N + VRnd(20);
      V := 40 + VRnd(30);
      FwX[K] := X * 16; FwY[K] := Y * 16;
      FwVx[K] := V * ICos(A) Div 1024; FwVy[K] := V * ISin(A) Div 1024;
      FwC[K] := C; FwT[K] := 30 + VRnd(16);
      Inc(J);
    End;
End;

Procedure FwStep;
Var K : LongInt;
Begin
  NFwOn := 0;
  For K := 0 To NFW - 1 Do
    If FwT[K] > 0 Then
    Begin
      Dec(FwT[K]);
      FwX[K] := FwX[K] + FwVx[K]; FwY[K] := FwY[K] + FwVy[K];
      FwVy[K] := FwVy[K] + 2;
      FwVx[K] := FwVx[K] * 15 Div 16; FwVy[K] := FwVy[K] * 15 Div 16;
      Inc(NFwOn);
    End;
End;

Procedure FwDraw;
Var K, X, Y, C : LongInt;
Begin
  For K := 0 To NFW - 1 Do
    If FwT[K] > 0 Then
    Begin
      X := FwX[K] Div 16; Y := FwY[K] Div 16;
      If FwT[K] < 8 Then C := DarkT[P_FW + FwC[K]] Else C := P_FW + FwC[K];
      PSet(X, Y, C);
      If FwT[K] > 14 Then
      Begin
        PSet(X - FwVx[K] Div 16, Y - FwVy[K] Div 16, DarkT[C]);
        PSet(X + 1, Y, C);
      End;
    End;
End;

Procedure FwClear;
Var K : LongInt;
Begin
  For K := 0 To NFW - 1 Do FwT[K] := 0;
  NFwOn := 0;
End;

{ ==================================================================== }
{ Athletes dessines (membres epais ombres, contour) : profil, face,     }
{ dos, portrait, bob, luge                                              }
{ ==================================================================== }

{ Le profil est decrit par des angles absolus (1024 = un tour) :
  membres : 0 = vers le bas, positif = vers l'avant (sens de la course) ;
  tronc : 0 = vertical, positif = penche en avant. La hanche est en
  (QX, QY), QDir = 1 regarde a droite, -1 a gauche ; QSc : echelle / 256. }

Var
  QX, QY, QDir, QSc, QTorso, QHeadA : LongInt;
  QThigh, QShin, QFoot, QUarm, QFarm : Array[0..1] Of LongInt;
  QSki, QPole, QRifle, QHelm, QGog, QSkirt, QBack, QNum : LongInt;
  QS1, QS2, QHelmH, QSkinK, QHair : LongInt;
  QPoleA : Array[0..1] Of LongInt;
  { articulations calculees }
  JKx, JKy, JAx, JAy, JEx, JEy, JHx, JHy : Array[0..1] Of LongInt;
  JNx, JNy, JSx, JSy, JHdX, JHdY : LongInt;

Function SL(L : LongInt) : LongInt; Register;
Begin
  SL := L * QSc Div 256;
End;

Function SR(R : LongInt) : LongInt; Register;
Begin
  R := R * QSc Div 256;
  If R < 1 Then R := 1;
  SR := R;
End;

Procedure PDown(X, Y, A, L : LongInt; Var Ox, Oy : LongInt);
Begin
  Ox := X + QDir * L * ISin(A) Div 1024;
  Oy := Y + L * ICos(A) Div 1024;
End;

Procedure PUp(X, Y, A, L : LongInt; Var Ox, Oy : LongInt);
Begin
  Ox := X + QDir * L * ISin(A) Div 1024;
  Oy := Y - L * ICos(A) Div 1024;
End;

{ membre : contour, remplissage, reflet de lumiere }
Procedure Limb(X1, Y1, X2, Y2, R, H, K : LongInt);
Begin
  Capsule(X1, Y1, X2, Y2, R + 1, C_OUT);
  Capsule(X1, Y1, X2, Y2, R, Rmp(H, K));
  If R >= 2 Then LineC(X1 - 1, Y1 - R + 1, X2 - 1, Y2 - R + 1, Rmp(H, MinI(7, K + 2)))
  Else If R = 1 Then LineC(X1, Y1 - 1, X2, Y2 - 1, Rmp(H, MinI(7, K + 1)));
End;

Procedure PoseReset;
Var K : LongInt;
Begin
  QDir := 1; QSc := 256; QTorso := 20; QHeadA := 0;
  For K := 0 To 1 Do
  Begin
    QThigh[K] := 0; QShin[K] := 0; QFoot[K] := 0; QUarm[K] := 0; QFarm[K] := 0; QPoleA[K] := 0;
  End;
  QSki := 0; QPole := 0; QRifle := 0; QHelm := 1; QGog := 1; QSkirt := 0; QBack := 0; QNum := 0;
  QS1 := H_BLUE; QS2 := H_SILVER; QHelmH := H_BLUE; QSkinK := 5; QHair := C_HAIRK;
End;

Procedure Joints;
Var K : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    PDown(QX, QY, QThigh[K], SL(10), JKx[K], JKy[K]);
    PDown(JKx[K], JKy[K], QShin[K], SL(10), JAx[K], JAy[K]);
  End;
  PUp(QX, QY, QTorso, SL(14), JNx, JNy);
  PUp(QX, QY, QTorso, SL(12), JSx, JSy);
  PUp(JNx, JNy, QTorso + QHeadA, SL(5), JHdX, JHdY);
  For K := 0 To 1 Do
  Begin
    PDown(JSx, JSy, QUarm[K], SL(8), JEx[K], JEy[K]);
    PDown(JEx[K], JEy[K], QFarm[K], SL(7), JHx[K], JHy[K]);
  End;
End;

{ ski, patin ou chaussure sous la cheville K }
Procedure Footwear(K, Shade : LongInt);
Var Fx, Fy, Bx, By, Tx, Ty, L, A, C : LongInt;
Begin
  A := QFoot[K];
  { chaussure }
  PDown(JAx[K], JAy[K], 256 + A, SL(4), Fx, Fy);
  Capsule(JAx[K], JAy[K], Fx, Fy, SR(2), C_OUT);
  Capsule(JAx[K], JAy[K], Fx, Fy, SR(1), Rmp(QS2, 2 + Shade));
  If QSki = 1 Then
  Begin
    { ski : long, pointe relevee }
    L := SL(19);
    PDown(JAx[K], JAy[K] + SR(2), 256 + A, L, Fx, Fy);
    PDown(JAx[K], JAy[K] + SR(2), 256 + A + 512, SL(13), Bx, By);
    If K = 0 Then C := Rmp(H_RED, 5) Else C := Rmp(H_RED, 3);
    ThickLine(Bx, By, Fx, Fy, SR(2), C_OUT);
    LineC(Bx, By, Fx, Fy, C);
    PDown(Fx, Fy, 256 + A - 160, SL(3), Tx, Ty);
    LineC(Fx, Fy, Tx, Ty, C);
    LineC(Bx, By - 1, Fx, Fy - 1, Rmp(H_YEL, 6));
  End
  Else If QSki = 2 Then
  Begin
    { patin : lame d'acier }
    PDown(JAx[K], JAy[K] + SR(3), 256 + A, SL(6), Fx, Fy);
    PDown(JAx[K], JAy[K] + SR(3), 256 + A + 512, SL(3), Bx, By);
    LineC(Bx, By, Fx, Fy, Rmp(H_SILVER, 7 - Shade));
    LineC(JAx[K], JAy[K] + 1, JAx[K], By, Rmp(H_SILVER, 4));
  End;
End;

{ tete complete (dessinee apres le corps) }
Procedure DrawHead;
Var R, Hc, Gx, K : LongInt;
Begin
  R := SR(5);
  Hc := Rmp(QHelmH, 5);
  Disc(JHdX, JHdY, R + 1, C_OUT);
  Disc(JHdX, JHdY, R, Rmp(H_SKIN, QSkinK));
  If QBack <> 0 Then
  Begin
    If QHelm = 0 Then Disc(JHdX, JHdY - 1, R, QHair);
  End
  Else
  Begin
    PSet(JHdX + QDir * (R + 1), JHdY + 1, Rmp(H_SKIN, QSkinK - 1));
    PSet(JHdX + QDir * (R + 1), JHdY, Rmp(H_SKIN, QSkinK));
    PSet(JHdX + QDir * (R * 2 Div 3), JHdY - 1, C_OUT);
    PSet(JHdX + QDir * (R * 2 Div 3) - QDir, JHdY + R Div 2 + 1, Rmp(H_RED, 3));
  End;
  If QHelm = 1 Then
  Begin
    For K := -R - 1 To 0 Do
    Begin
      Gx := ISqrt((R + 1) * (R + 1) - K * K);
      If QDir > 0 Then HL(JHdX - Gx, JHdX + Gx * 3 Div 4, JHdY + K - 1, Hc)
      Else HL(JHdX - Gx * 3 Div 4, JHdX + Gx, JHdY + K - 1, Hc);
    End;
    HL(JHdX - QDir * R, JHdX - QDir * (R Div 3), JHdY + R Div 2, Hc);
    RectF(MinI(JHdX - QDir * R, JHdX - QDir * (R - 2)), JHdY - 1, MaxI(JHdX - QDir * R, JHdX - QDir * (R - 2)), JHdY + R Div 2, Hc);
    PSet(JHdX - QDir * (R Div 3), JHdY - R, Rmp(QHelmH, 7));
    PSet(JHdX - QDir * (R Div 3) + 1, JHdY - R, Rmp(QHelmH, 7));
  End
  Else If QHelm = 2 Then
  Begin
    { bonnet a pompon }
    For K := -R - 1 To -1 Do
    Begin
      Gx := ISqrt((R + 1) * (R + 1) - K * K);
      HL(JHdX - Gx, JHdX + Gx, JHdY + K, Hc);
    End;
    HL(JHdX - R - 1, JHdX + R + 1, JHdY - 1, Rmp(QS2, 6));
    Disc(JHdX - QDir * 2, JHdY - R - 2, SR(2), Rmp(QS2, 6));
  End
  Else If QBack = 0 Then
  Begin
    For K := -R - 1 To -2 Do
    Begin
      Gx := ISqrt((R + 1) * (R + 1) - K * K);
      If QDir > 0 Then HL(JHdX - Gx, JHdX + Gx Div 2, JHdY + K, QHair)
      Else HL(JHdX - Gx Div 2, JHdX + Gx, JHdY + K, QHair);
    End;
    RectF(MinI(JHdX - QDir * R, JHdX - QDir * (R - 2)), JHdY - 2, MaxI(JHdX - QDir * R, JHdX - QDir * (R - 2)), JHdY + 2, QHair);
  End;
  If (QGog <> 0) And (QBack = 0) Then
  Begin
    Gx := JHdX + QDir * (R Div 2);
    HL(MinI(Gx, Gx + QDir * (R Div 2 + 1)), MaxI(Gx, Gx + QDir * (R Div 2 + 1)), JHdY - 1, Rmp(H_ORANGE, 6));
    HL(MinI(Gx, Gx + QDir * (R Div 2 + 1)), MaxI(Gx, Gx + QDir * (R Div 2 + 1)), JHdY - 2, Rmp(H_YEL, 7));
    HL(JHdX - QDir * R, Gx, JHdY - 2, C_OUT);
  End;
End;

{ carabine (dans le dos ou epaulee) }
Procedure Rifle;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If QRifle = 1 Then
  Begin
    PUp(QX, QY, QTorso - 120, SL(4), X1, Y1);
    PUp(QX, QY, QTorso + 90, SL(18), X2, Y2);
    X1 := X1 - QDir * SL(4); X2 := X2 - QDir * SL(5);
    ThickLine(X1, Y1, X2, Y2, SR(2), C_OUT);
    LineC(X1, Y1, X2, Y2, Rmp(H_BROWN, 3));
    LineC(X1 + QDir * SL(5) Div 2, Y1 - SL(4) Div 2, X2, Y2, Rmp(H_GRAY, 2));
  End
  Else If QRifle = 2 Then
  Begin
    { epaulee : de l'epaule vers l'avant, legerement montante }
    X1 := JSx - QDir * SL(2); Y1 := JSy + SL(1);
    X2 := JSx + QDir * SL(20); Y2 := JSy - SL(1);
    ThickLine(X1, Y1, X2, Y2, SR(3), C_OUT);
    ThickLine(X1, Y1, X1 + QDir * SL(8), Y1 + SL(2), SR(3), Rmp(H_BROWN, 4));
    LineC(X1 + QDir * SL(6), Y1, X2, Y2, Rmp(H_GRAY, 2));
    LineC(X1 + QDir * SL(6), Y1 - 1, X2, Y2 - 1, Rmp(H_GRAY, 4));
    RectF(MinI(X1 + QDir * SL(9), X1 + QDir * SL(12)), Y1 - SL(3), MaxI(X1 + QDir * SL(9), X1 + QDir * SL(12)), Y1 - SL(2), C_OUT);
  End;
End;

Procedure Pole(K : LongInt);
Var X2, Y2 : LongInt;
Begin
  If QPole = 0 Then Exit;
  PDown(JHx[K], JHy[K], QPoleA[K], SL(26), X2, Y2);
  LineC(JHx[K], JHy[K] - SL(2), X2, Y2, Rmp(H_GRAY, 1 + K * 2));
  HL(X2 - SR(2), X2 + SR(2), Y2 - SR(2), C_OUT);
End;

{ athlete de profil complet }
Procedure DrawSide;
Var Tr, K, Bx, By : LongInt;
Begin
  Joints;
  Tr := SR(4);
  { bras et jambe du fond (plus sombres) }
  Pole(1);
  If QRifle = 1 Then Rifle;
  Limb(JSx, JSy, JEx[1], JEy[1], SR(2), QS1, 3);
  Limb(JEx[1], JEy[1], JHx[1], JHy[1], SR(2), QS1, 3);
  Disc(JHx[1], JHy[1], SR(2), Rmp(QS2, 3));
  Footwear(1, 1);
  Limb(QX, QY, JKx[1], JKy[1], SR(3), QS1, 3);
  Limb(JKx[1], JKy[1], JAx[1], JAy[1], SR(2), QS1, 3);
  { tronc }
  Capsule(QX, QY, JNx, JNy, Tr + 1, C_OUT);
  Capsule(QX, QY, JNx, JNy, Tr, Rmp(QS1, 5));
  { bande de couleur secondaire le long du tronc }
  PUp(QX, QY, QTorso, SL(6), Bx, By);
  Capsule(Bx - QDir * SL(1), By, JNx - QDir * SL(1), JNy, MaxI(1, Tr - 2), Rmp(QS2, 5));
  LineC(QX - QDir * (Tr - 1), QY - 1, JNx - QDir * (Tr - 1), JNy, Rmp(QS1, 7));
  If QSkirt <> 0 Then
  Begin
    TriF(QX - SL(6), QY + SL(5), QX + SL(6), QY + SL(5), QX, QY - SL(3), Rmp(QS1, 6));
    HL(QX - SL(6), QX + SL(6), QY + SL(5), Rmp(QS2, 6));
  End;
  If QNum > 0 Then
  Begin
    RectF(Bx - SL(2), By - SL(2), Bx + SL(2), By + SL(2), C_WHITE);
  End;
  { jambe et bras du devant }
  Footwear(0, 0);
  Limb(QX, QY, JKx[0], JKy[0], SR(3), QS1, 5);
  Limb(JKx[0], JKy[0], JAx[0], JAy[0], SR(2), QS1, 5);
  Disc(JKx[0], JKy[0], MaxI(1, SR(2) - 1), Rmp(QS2, 5));
  DrawHead;
  If QRifle = 2 Then Rifle;
  Limb(JSx, JSy, JEx[0], JEy[0], SR(2), QS1, 6);
  Limb(JEx[0], JEy[0], JHx[0], JHy[0], SR(2), QS1, 6);
  Disc(JHx[0], JHy[0], SR(2), Rmp(QS2, 4));
  Pole(0);
End;

{ ---- vue de face ou de dos ----
  QX, QY : milieu des hanches ; QBack : 1 de dos ; QTorso : penche en
  avant (raccourcit le tronc) ; QThigh/QShin : ecart des jambes (positif
  vers l'exterieur, 0 = droit) ; QUarm/QFarm : bras (positif vers
  l'exterieur) ; QFoot : ski ou patin (angle du ski vu de face). }

Var
  FrHx, FrHy, FrKx, FrKy, FrAx, FrAy, FrEx, FrEy, FrWx, FrWy : Array[0..1] Of LongInt;
  FrNx, FrNy, FrSy, FrHdX, FrHdY : LongInt;

Procedure DrawFront;
Var K, S, Tl, Hw, Sw, R, Tr, X, Y, Gx, C, Dx : LongInt;
Begin
  Tl := SL(15) * ICos(QTorso) Div 1024;
  If Tl < SL(5) Then Tl := SL(5);
  Hw := SL(4); Sw := SL(6);
  FrNx := QX + SL(QHeadA) Div 4; FrNy := QY - Tl;
  FrSy := FrNy + SL(2);
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := -1 Else S := 1;
    FrHx[K] := QX + S * Hw; FrHy[K] := QY;
    FrKx[K] := FrHx[K] + S * SL(10) * ISin(QThigh[K]) Div 1024; FrKy[K] := QY + SL(10) * ICos(QThigh[K]) Div 1024;
    FrAx[K] := FrKx[K] + S * SL(10) * ISin(QShin[K]) Div 1024; FrAy[K] := FrKy[K] + SL(10) * ICos(QShin[K]) Div 1024;
    FrEx[K] := FrNx + S * Sw + S * SL(8) * ISin(QUarm[K]) Div 1024; FrEy[K] := FrSy + SL(8) * ICos(QUarm[K]) Div 1024;
    FrWx[K] := FrEx[K] + S * SL(7) * ISin(QFarm[K]) Div 1024; FrWy[K] := FrEy[K] + SL(7) * ICos(QFarm[K]) Div 1024;
  End;
  R := SR(5);
  FrHdX := FrNx; FrHdY := FrNy - R + SL(1);
  If (QTorso > 150) And (QBack = 0) Then FrHdY := FrNy - R Div 2;
  Tr := SR(5);
  { batons (derriere) }
  If QPole <> 0 Then
    For K := 0 To 1 Do
    Begin
      If K = 0 Then S := -1 Else S := 1;
      X := FrWx[K] + S * SL(4) * ISin(QPoleA[K]) Div 1024;
      Y := FrWy[K] + SL(24) * ICos(QPoleA[K]) Div 1024;
      LineC(FrWx[K], FrWy[K], X, Y, Rmp(H_GRAY, 2));
      HL(X - SR(2), X + SR(2), Y - SR(2), C_OUT);
    End;
  { skis ou patins }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := -1 Else S := 1;
    If QSki = 1 Then
    Begin
      { ski vu de dos : fuit vers le haut (QFoot : ecart en V) }
      Dx := S * SL(QFoot[K]) Div 8;
      ThickLine(FrAx[K] - Dx Div 3, FrAy[K] + SL(4), FrAx[K] + Dx, FrAy[K] - SL(6), SR(3), C_OUT);
      ThickLine(FrAx[K] - Dx Div 3, FrAy[K] + SL(4), FrAx[K] + Dx, FrAy[K] - SL(6), SR(2), Rmp(H_RED, 5));
      LineC(FrAx[K] - Dx Div 3, FrAy[K] + SL(4), FrAx[K] - Dx Div 3, FrAy[K] + SL(5), Rmp(H_YEL, 6));
    End
    Else If QSki = 2 Then
    Begin
      LineC(FrAx[K] - SR(1), FrAy[K] + SL(3), FrAx[K] + SR(1), FrAy[K] + SL(3), Rmp(H_SILVER, 7));
      VL(FrAx[K], FrAy[K] + SL(2), FrAy[K] + SL(3), Rmp(H_SILVER, 5));
    End;
  End;
  { carabine dans le dos (vue de dos : par-dessus) }
  { jambes }
  For K := 0 To 1 Do
  Begin
    Limb(FrHx[K], FrHy[K], FrKx[K], FrKy[K], SR(3), QS1, 4 + K);
    Limb(FrKx[K], FrKy[K], FrAx[K], FrAy[K], SR(2), QS1, 4 + K);
    Capsule(FrAx[K], FrAy[K], FrAx[K], FrAy[K] + SL(2), SR(2), C_OUT);
    Capsule(FrAx[K], FrAy[K], FrAx[K], FrAy[K] + SL(2), MaxI(1, SR(2) - 1), Rmp(QS2, 2));
  End;
  { bras arriere-plan si de face ; tronc }
  If QBack <> 0 Then
    For K := 0 To 1 Do
    Begin
      Limb(FrNx + (2 * K - 1) * Sw, FrSy, FrEx[K], FrEy[K], SR(2), QS1, 4);
      Limb(FrEx[K], FrEy[K], FrWx[K], FrWy[K], SR(2), QS1, 4);
      Disc(FrWx[K], FrWy[K], SR(2), Rmp(QS2, 3));
    End;
  If QSkirt <> 0 Then
  Begin
    TriF(QX - SL(9), QY + SL(6), QX + SL(9), QY + SL(6), QX, QY - SL(6), C_OUT);
    TriF(QX - SL(8), QY + SL(5), QX + SL(8), QY + SL(5), QX, QY - SL(5), Rmp(QS1, 6));
    HL(QX - SL(8), QX + SL(8), QY + SL(5), Rmp(QS2, 6));
  End;
  For Y := FrNy - 1 To QY + 1 Do
  Begin
    Gx := Hw + 1 + (Sw - Hw) * (QY - Y) Div MaxI(1, QY - FrNy);
    If Y = FrNy - 1 Then Gx := Gx - 1;
    HL(FrNx + (QX - FrNx) * (Y - FrNy) Div MaxI(1, QY - FrNy) - Gx - 1, FrNx + (QX - FrNx) * (Y - FrNy) Div MaxI(1, QY - FrNy) + Gx + 1, Y, C_OUT);
  End;
  For Y := FrNy To QY Do
  Begin
    Gx := Hw + (Sw - Hw) * (QY - Y) Div MaxI(1, QY - FrNy);
    X := FrNx + (QX - FrNx) * (Y - FrNy) Div MaxI(1, QY - FrNy);
    HL(X - Gx, X + Gx, Y, Rmp(QS1, 5));
    HL(X - Gx, X - Gx + 1, Y, Rmp(QS1, 3));
    HL(X + Gx - 1, X + Gx, Y, Rmp(QS1, 6));
    { bandes secondaires }
    If QBack = 0 Then HL(X - Gx Div 3, X + Gx Div 3, Y, Rmp(QS2, 5))
    Else HL(X - Gx, X - Gx + MaxI(1, Gx Div 3), Y, Rmp(QS2, 5));
  End;
  { dossard }
  If QNum > 0 Then
  Begin
    X := (FrNx + QX) Div 2; Y := (FrNy + QY) Div 2;
    RectF(X - SL(3), Y - SL(2), X + SL(3), Y + SL(3), C_WHITE);
    If QSc >= 400 Then TSmall(X - 6, Y - 3, IStr(QNum Mod 100), C_TEXT)
    Else HL(X - SL(2), X + SL(2), Y, C_TEXT);
  End;
  If (QRifle = 1) And (QBack <> 0) Then
  Begin
    ThickLine(FrNx - SL(7), FrNy - SL(4), FrNx + SL(6), QY - SL(1), SR(3), C_OUT);
    ThickLine(FrNx - SL(7), FrNy - SL(4), FrNx + SL(6), QY - SL(1), SR(2), Rmp(H_BROWN, 3));
    LineC(FrNx - SL(7), FrNy - SL(4), FrNx - SL(1), FrNy + SL(4), Rmp(H_GRAY, 2));
  End;
  { tete }
  Disc(FrHdX, FrHdY, R + 1, C_OUT);
  Disc(FrHdX, FrHdY, R, Rmp(H_SKIN, QSkinK));
  C := Rmp(QHelmH, 5);
  If QHelm >= 1 Then
  Begin
    For Y := -R - 1 To R Div 3 Do
    Begin
      Gx := ISqrt((R + 1) * (R + 1) - Y * Y);
      If (QBack <> 0) Or (Y < -R Div 3) Then HL(FrHdX - Gx, FrHdX + Gx, FrHdY + Y, C)
      Else
      Begin
        HL(FrHdX - Gx, FrHdX - Gx + 1, FrHdY + Y, C);
        HL(FrHdX + Gx - 1, FrHdX + Gx, FrHdY + Y, C);
      End;
    End;
    HL(FrHdX - R Div 2, FrHdX, FrHdY - R, Rmp(QHelmH, 7));
    If QHelm = 2 Then Disc(FrHdX, FrHdY - R - 2, SR(2), Rmp(QS2, 6));
  End
  Else
  Begin
    For Y := -R - 1 To -R Div 3 Do
    Begin
      Gx := ISqrt((R + 1) * (R + 1) - Y * Y);
      HL(FrHdX - Gx, FrHdX + Gx, FrHdY + Y, QHair);
    End;
    If QBack <> 0 Then Disc(FrHdX, FrHdY, R, QHair);
  End;
  If QBack = 0 Then
  Begin
    If QGog <> 0 Then
    Begin
      HL(FrHdX - R + 1, FrHdX + R - 1, FrHdY - 1, Rmp(H_ORANGE, 6));
      HL(FrHdX - R + 1, FrHdX + R - 1, FrHdY - 2, Rmp(H_YEL, 7));
      HL(FrHdX - R, FrHdX + R, FrHdY - 3, C_OUT);
    End
    Else
    Begin
      PSet(FrHdX - R Div 3 - 1, FrHdY - 1, C_OUT); PSet(FrHdX + R Div 3 + 1, FrHdY - 1, C_OUT);
    End;
    HL(FrHdX - 1, FrHdX + 1, FrHdY + R Div 2 + 1, Rmp(H_RED, 3));
  End;
  { bras de face }
  If QBack = 0 Then
    For K := 0 To 1 Do
    Begin
      Limb(FrNx + (2 * K - 1) * Sw, FrSy, FrEx[K], FrEy[K], SR(2), QS1, 5);
      Limb(FrEx[K], FrEy[K], FrWx[K], FrWy[K], SR(2), QS1, 5);
      Disc(FrWx[K], FrWy[K], SR(2), Rmp(H_SKIN, QSkinK));
    End;
End;

{ ---- portrait dessine d'un athlete (W x H) ---- }
Procedure Portrait(X, Y, W, H, Ctry, Seed_, Male : LongInt);
Var Cx, Cy, Fw, Fh, K, Gx, Sk, Hc, Yy, S1, S2, Ex : LongInt;
Begin
  S1 := CSuit1[Ctry]; S2 := CSuit2[Ctry];
  VGrad(X, Y, X + W - 1, Y + H - 1, P_SKY + 6, P_SKY + 28);
  { epaules en combinaison }
  Cx := X + W Div 2;
  For Yy := Y + H * 3 Div 4 To Y + H - 1 Do
  Begin
    Gx := W Div 4 + (Yy - (Y + H * 3 Div 4)) * 2;
    HL(Cx - Gx, Cx + Gx, Yy, Rmp(S1, 5));
    HL(Cx - Gx, Cx - Gx + 2, Yy, Rmp(S1, 3));
    HL(Cx - 3, Cx + 3, Yy, Rmp(S2, 5));
  End;
  Sk := 4 + (Hash(Seed_, 1, 9) Mod 3);
  If Sk > 6 Then Sk := 6;
  { cou }
  RectF(Cx - W Div 9, Y + H * 3 Div 5, Cx + W Div 9, Y + H * 3 Div 4 + 2, Rmp(H_SKIN, Sk - 1));
  { visage }
  Fw := W * 5 Div 16; Fh := H * 5 Div 16;
  Cy := Y + H * 2 Div 5 + 2;
  Ellipse(Cx, Cy, Fw + 1, Fh + 1, C_OUT);
  Ellipse(Cx, Cy, Fw, Fh, Rmp(H_SKIN, Sk));
  { ombre a gauche, joues }
  For K := -Fh To Fh Do
  Begin
    Gx := Fw * ISqrt((Fh * Fh - K * K) * 256) Div (Fh * 16 + 1);
    HL(Cx - Gx, Cx - Gx + MaxI(1, Fw Div 4), Cy + K, Rmp(H_SKIN, Sk - 1));
  End;
  { oreilles }
  Ellipse(Cx - Fw - 1, Cy + 1, 2, 4, Rmp(H_SKIN, Sk - 1));
  Ellipse(Cx + Fw + 1, Cy + 1, 2, 4, Rmp(H_SKIN, Sk));
  { cheveux }
  Case Hash(Seed_, 2, 9) Mod 4 Of
    0 : Hc := C_HAIRB;
    1 : Hc := C_HAIRK;
    2 : Hc := C_HAIRR;
  Else
    Hc := Rmp(H_BROWN, 3);
  End;
  For K := -Fh - 2 To -Fh Div 3 Do
  Begin
    Gx := (Fw + 2) * ISqrt(MaxI(0, ((Fh + 2) * (Fh + 2) - K * K) * 256)) Div ((Fh + 2) * 16 + 1);
    HL(Cx - Gx, Cx + Gx, Cy + K, Hc);
  End;
  If Male = 0 Then
  Begin
    RectF(Cx - Fw - 2, Cy - Fh Div 3, Cx - Fw + 1, Cy + Fh, Hc);
    RectF(Cx + Fw - 1, Cy - Fh Div 3, Cx + Fw + 2, Cy + Fh, Hc);
  End;
  { bonnet aux couleurs du pays }
  If (Hash(Seed_, 3, 9) And 1) = 0 Then
  Begin
    For K := -Fh - 4 To -Fh Div 2 Do
    Begin
      Gx := (Fw + 3) * ISqrt(MaxI(0, ((Fh + 4) * (Fh + 4) - K * K) * 256)) Div ((Fh + 4) * 16 + 1);
      HL(Cx - Gx, Cx + Gx, Cy + K, Rmp(S1, 5));
    End;
    HL(Cx - Fw - 2, Cx + Fw + 2, Cy - Fh Div 2, Rmp(S2, 5));
    HL(Cx - Fw - 2, Cx + Fw + 2, Cy - Fh Div 2 - 1, Rmp(S2, 6));
    Disc(Cx, Cy - Fh - 5, 3, Rmp(S2, 6));
  End;
  { yeux, sourcils, nez, bouche }
  Ex := Fw * 2 Div 5;
  HL(Cx - Ex - 2, Cx - Ex + 2, Cy - 1, C_WHITE); HL(Cx + Ex - 2, Cx + Ex + 2, Cy - 1, C_WHITE);
  RectF(Cx - Ex, Cy - 2, Cx - Ex + 1, Cy, Rmp(H_BLUE, 2 + Hash(Seed_, 4, 9) Mod 3));
  RectF(Cx + Ex, Cy - 2, Cx + Ex + 1, Cy, Rmp(H_BLUE, 2 + Hash(Seed_, 4, 9) Mod 3));
  HL(Cx - Ex - 2, Cx - Ex + 2, Cy - 4, DarkT[Hc]); HL(Cx + Ex - 2, Cx + Ex + 2, Cy - 4, DarkT[Hc]);
  VL(Cx, Cy, Cy + Fh Div 3, Rmp(H_SKIN, Sk - 2));
  PSet(Cx + 1, Cy + Fh Div 3, Rmp(H_SKIN, Sk - 2));
  HL(Cx - Fw Div 3, Cx + Fw Div 3, Cy + Fh * 2 Div 3, Rmp(H_RED, 3));
  HL(Cx - Fw Div 3 + 1, Cx + Fw Div 3 - 1, Cy + Fh * 2 Div 3 + 1, Rmp(H_SKIN, Sk - 1));
  RectO(X, Y, X + W - 1, Y + H - 1, C_OUT);
End;

{ ---- bobsleigh vu de dos (Tilt : inclinaison, -256..256) ---- }

Var
  RotC, RotS, RotX, RotY : LongInt;

Procedure RotSet(Cx, Cy, A : LongInt);
Begin
  RotX := Cx; RotY := Cy; RotC := ICos(A); RotS := ISin(A);
End;

Procedure RotPt(X, Y : LongInt; Var Ox, Oy : LongInt);
Begin
  Ox := RotX + (X * RotC - Y * RotS) Div 1024;
  Oy := RotY + (X * RotS + Y * RotC) Div 1024;
End;

Procedure RotPoly(C : LongInt);
Var K, X, Y : LongInt;
Begin
  For K := 0 To PolN - 1 Do
  Begin
    RotPt(PolX[K], PolY[K], X, Y);
    PolX[K] := X; PolY[K] := Y;
  End;
  PolyF(C);
End;

Procedure RotDisc(X, Y, R, C : LongInt);
Var Ox, Oy : LongInt;
Begin
  RotPt(X, Y, Ox, Oy);
  Disc(Ox, Oy, R, C);
End;

Procedure RotRect(X1, Y1, X2, Y2, C : LongInt);
Begin
  PolN := 0;
  PolyAdd(X1, Y1); PolyAdd(X2, Y1); PolyAdd(X2, Y2); PolyAdd(X1, Y2);
  RotPoly(C);
End;

{ S : demi-largeur ; Crew : equipiers visibles ; Lu : 1 = luge }
Procedure BobBack(Cx, Cy, S, Tilt, Ctry, Crew, Lu : LongInt);
Var H1, H2, K, Y, W, C : LongInt;
Begin
  H1 := CSuit1[Ctry]; H2 := CSuit2[Ctry];
  RotSet(Cx, Cy, Tilt);
  { ombre portee }
  If Lu = 0 Then
  Begin
    { patins }
    RotRect(-S + S Div 6, S * 2 Div 5, -S + S Div 3, S * 3 Div 5, C_OUT);
    RotRect(S - S Div 3, S * 2 Div 5, S - S Div 6, S * 3 Div 5, C_OUT);
    RotRect(-S + S Div 5, S * 3 Div 5 - 2, -S + S * 3 Div 10, S * 3 Div 5, Rmp(H_SILVER, 7));
    RotRect(S - S * 3 Div 10, S * 3 Div 5 - 2, S - S Div 5, S * 3 Div 5, Rmp(H_SILVER, 7));
    { equipiers (casques) au-dessus de la coque }
    If Crew > 0 Then
    Begin
      RotDisc(0, -S * 7 Div 10, S * 2 Div 5 + 1, C_OUT);
      RotDisc(0, -S * 7 Div 10, S * 2 Div 5, Rmp(H2, 5));
      RotDisc(-S Div 8, -S * 7 Div 10 - S Div 6, S Div 6, Rmp(H2, 7));
      RotRect(-S Div 2, -S * 2 Div 5, S Div 2, -S Div 5, Rmp(H1, 2));
    End;
    { coque arrondie }
    PolN := 0;
    PolyAdd(-S, -S Div 3); PolyAdd(-S * 9 Div 10, -S * 6 Div 10); PolyAdd(-S Div 2, -S * 3 Div 4);
    PolyAdd(S Div 2, -S * 3 Div 4); PolyAdd(S * 9 Div 10, -S * 6 Div 10); PolyAdd(S, -S Div 3);
    PolyAdd(S * 95 Div 100, S Div 4); PolyAdd(S * 7 Div 10, S * 9 Div 20); PolyAdd(-S * 7 Div 10, S * 9 Div 20);
    PolyAdd(-S * 95 Div 100, S Div 4);
    RotPoly(C_OUT);
    For K := 0 To 4 Do
    Begin
      W := S - 2 - K * S Div 8;
      PolN := 0;
      PolyAdd(-W, -S Div 3 + K); PolyAdd(-W * 9 Div 10, -S * 6 Div 10 + K); PolyAdd(-W Div 2, -S * 3 Div 4 + 1 + K);
      PolyAdd(W Div 2, -S * 3 Div 4 + 1 + K); PolyAdd(W * 9 Div 10, -S * 6 Div 10 + K); PolyAdd(W, -S Div 3 + K);
      PolyAdd(W * 95 Div 100, S Div 4 - K); PolyAdd(W * 7 Div 10, S * 9 Div 20 - 1 - K); PolyAdd(-W * 7 Div 10, S * 9 Div 20 - 1 - K);
      PolyAdd(-W * 95 Div 100, S Div 4 - K);
      RotPoly(Rmp(H1, 3 + K));
    End;
    { ouverture du cockpit et bande, numero }
    RotRect(-S Div 2, -S * 3 Div 4 + 2, S Div 2, -S Div 2, Rmp(H1, 1));
    RotRect(-S * 9 Div 10, -S Div 12, S * 9 Div 10, S Div 12, Rmp(H2, 5));
    RotRect(-S Div 6, -S Div 4, S Div 6, S Div 5, C_WHITE);
    RotRect(-S Div 10, -S Div 6, S Div 10, S Div 8, Rmp(H1, 2));
    { pare-chocs arriere }
    RotRect(-S Div 3, S * 9 Div 20 - 2, S Div 3, S * 9 Div 20 + 2, Rmp(H_GRAY, 2));
    RotDisc(-S * 2 Div 3, -S Div 3, MaxI(1, S Div 10), Rmp(H1, 7));
  End
  Else
  Begin
    { luge : lugeur allonge, pieds en avant (vu de dos : casque devant nous) }
    RotRect(-S * 3 Div 4, S Div 4, -S Div 2, S Div 2, C_OUT);
    RotRect(S Div 2, S Div 4, S * 3 Div 4, S Div 2, C_OUT);
    RotRect(-S * 7 Div 10, S Div 2 - 2, -S * 11 Div 20, S Div 2, Rmp(H_SILVER, 7));
    RotRect(S * 11 Div 20, S Div 2 - 2, S * 7 Div 10, S Div 2, Rmp(H_SILVER, 7));
    { jambes vers le fond }
    RotRect(-S Div 4, -S, S Div 4, -S Div 3, C_OUT);
    RotRect(-S Div 4 + 1, -S + 1, S Div 4 - 1, -S Div 3, Rmp(H1, 4));
    RotRect(-S Div 3, -S - S Div 6, S Div 3, -S + 1, Rmp(H2, 3));
    { corps et epaules }
    RotRect(-S Div 2, -S Div 3, S Div 2, S Div 5, C_OUT);
    RotRect(-S Div 2 + 1, -S Div 3 + 1, S Div 2 - 1, S Div 5, Rmp(H1, 5));
    RotRect(-S Div 2 + 1, -S Div 3 + 1, S Div 2 - 1, -S Div 4, Rmp(H1, 7));
    RotRect(-S Div 8, -S Div 3, S Div 8, S Div 5, Rmp(H2, 5));
    { bras le long du corps }
    RotRect(-S * 3 Div 5, -S Div 4, -S Div 2, S Div 5, Rmp(H1, 3));
    RotRect(S Div 2, -S Div 4, S * 3 Div 5, S Div 5, Rmp(H1, 3));
    { casque }
    RotDisc(0, S Div 3, S * 2 Div 5 + 1, C_OUT);
    RotDisc(0, S Div 3, S * 2 Div 5, Rmp(H2, 5));
    RotDisc(-S Div 8, S Div 5, S Div 6, Rmp(H2, 7));
  End;
End;

{ ==================================================================== }
{ DLL : appels par adresse, PM de base (pour les sons et la manette)    }
{ ==================================================================== }

Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

Var
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  FailBuf : Array[0..127] Of Byte;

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
{ Sons et musiques (MDM.DLL) : synthese                                 }
{ ==================================================================== }

Const
  SndRate = 11025;
  SN_GUN = 0; SN_SHOT = 1; SN_HIT = 2; SN_MISS = 3; SN_CHEER = 4; SN_APPL = 5; SN_FALL = 6; SN_SWISH = 7;
  SN_SKATE = 8; SN_BEEP = 9; SN_BEEP2 = 10; SN_WIND = 11; SN_LAND = 12; SN_RUMBLE = 13; SN_CLICK = 14;
  SN_RELOAD = 15; SN_WIN = 16; SN_LOSE = 17; SN_RECORD = 18; SN_BELL = 19; SN_GATE = 20; SN_OOH = 21;
  SN_THUMP = 22; SN_DENY = 23; SN_CLACK = 24; SN_SWEEP = 25;
  NSND = 26;
  MUSMAX = 520000;
  MU_NONE = 0; MU_TITLE = 1; MU_CEREM = 2; MU_HYMN = 3; MU_SKATE = 4; MU_CLOSE = 5; MU_MEDAL = 6;

Var
  SndBuf : Array[0..199999] Of Byte;
  MusBuf : Array[0..MUSMAX - 1] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSND - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn, MusLen, MusKind, MusEnd, MusArg : LongInt;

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

{ ton glissant de F1 a F2 Hz (onde carree adoucie ou triangle) }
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

{ bruit (Hold : echantillons gardes, plus grand = plus grave) ; Sw : houle (0 aucune) }
Procedure AddNoise(N, Ms, Vol, Hold, Sw : LongInt);
Var K, Len, V, Env, R, H, A : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndStart(N);
  R := 4321 + N * 77 + NSndBuf; V := 0; H := 0;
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
    If Sw > 0 Then
    Begin
      A := 160 + ISin(K * 1024 Div (SndRate Div Sw + 1)) * 95 Div 1024;
      Env := Env * A Div 255;
    End;
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ applaudissements : petits claquements de bruit en grand nombre }
Procedure AddClaps(N, Ms, Vol : LongInt);
Var K, Len, R, T, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndStart(N);
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  R := 999;
  For T := 0 To Ms * 3 Do
  Begin
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    K := (R Shr 8) Mod MaxI(1, Len - 200);
    For V := 0 To 90 Do
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      Env := Vol * (90 - V) Div 90;
      If (K < Len * 3 Div 4) Or ((R And 3) <> 0) Then
        SndBuf[NSndBuf + K + V] := Clamp(SndBuf[NSndBuf + K + V] + (((R Shr 16) And 255) - 128) * Env Div 256, 0, 255);
    End;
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
  SndPrio := 6; AddNoise(SN_GUN, 40, 127, 1, 0); AddNoise(SN_GUN, 260, 100, 3, 0);
  SndPrio := 5; AddNoise(SN_SHOT, 25, 127, 1, 0); AddNoise(SN_SHOT, 140, 80, 2, 0); AddTone(SN_SHOT, 300, 90, 60, 30);
  SndPrio := 5; AddTone(SN_HIT, 1800, 1700, 60, 45); AddTone(SN_HIT, 1700, 1650, 160, 25);
  SndPrio := 4; AddNoise(SN_MISS, 90, 50, 6, 0);
  SndPrio := 3; AddNoise(SN_CHEER, 1600, 70, 2, 3); AddNoise(SN_CHEER, 600, 45, 2, 0);
  SndPrio := 3; AddClaps(SN_APPL, 1800, 110);
  SndPrio := 6; AddNoise(SN_FALL, 120, 120, 5, 0); AddTone(SN_FALL, 180, 70, 160, 50); AddTone(SN_FALL, 700, 300, 260, 30);
  SndPrio := 1; AddNoise(SN_SWISH, 260, 50, 1, 4);
  SndPrio := 1; AddNoise(SN_SKATE, 120, 40, 1, 0);
  SndPrio := 4; AddTone(SN_BEEP, 880, 880, 140, 45);
  SndPrio := 5; AddTone(SN_BEEP2, 1760, 1760, 400, 50);
  SndPrio := 1; AddNoise(SN_WIND, 900, 40, 3, 2);
  SndPrio := 4; AddNoise(SN_LAND, 140, 100, 4, 0); AddTone(SN_LAND, 120, 60, 100, 40);
  SndPrio := 1; AddNoise(SN_RUMBLE, 700, 55, 7, 3);
  SndPrio := 2; AddTone(SN_CLICK, 1400, 1300, 25, 35);
  SndPrio := 4; AddTone(SN_RELOAD, 900, 800, 30, 40); AddSilence(SN_RELOAD, 60); AddTone(SN_RELOAD, 1300, 1200, 35, 45);
  SndPrio := 7; AddTone(SN_WIN, 523, 523, 120, 45); AddTone(SN_WIN, 659, 659, 120, 45); AddTone(SN_WIN, 784, 784, 120, 45);
  AddSilence(SN_WIN, 30); AddTone(SN_WIN, 1047, 1047, 380, 50);
  SndPrio := 7; AddTone(SN_LOSE, 392, 370, 220, 45); AddTone(SN_LOSE, 330, 311, 220, 45); AddTone(SN_LOSE, 262, 220, 460, 45);
  SndPrio := 8; AddTone(SN_RECORD, 784, 784, 100, 50); AddTone(SN_RECORD, 784, 784, 100, 50); AddTone(SN_RECORD, 784, 784, 100, 50);
  AddTone(SN_RECORD, 1047, 1047, 300, 55); AddTone(SN_RECORD, 988, 988, 120, 50); AddTone(SN_RECORD, 1175, 1175, 120, 50);
  AddTone(SN_RECORD, 1568, 1568, 500, 55);
  SndPrio := 5; AddTone(SN_BELL, 1320, 1300, 500, 45); AddTone(SN_BELL, 1300, 1280, 400, 25);
  SndPrio := 3; AddTone(SN_GATE, 600, 400, 40, 45); AddNoise(SN_GATE, 40, 60, 2, 0);
  SndPrio := 5; AddTone(SN_OOH, 440, 330, 600, 30); AddNoise(SN_OOH, 400, 30, 3, 0);
  SndPrio := 3; AddNoise(SN_THUMP, 70, 110, 6, 0); AddTone(SN_THUMP, 90, 50, 80, 50);
  SndPrio := 2; AddTone(SN_DENY, 200, 180, 120, 45);
  SndPrio := 6; AddNoise(SN_CLACK, 18, 127, 1, 0); AddTone(SN_CLACK, 2300, 1900, 40, 50); AddNoise(SN_CLACK, 60, 50, 1, 0);
  SndPrio := 1; AddNoise(SN_SWEEP, 90, 40, 1, 0); AddSilence(SN_SWEEP, 20); AddNoise(SN_SWEEP, 70, 30, 1, 0);
End;

Var
  Headless : LongInt;            { simulation sans affichage (resultats de l'ordinateur) }

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (Headless <> 0) Or (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (MusKind <> MU_NONE) And (T < MusEnd) And (T >= MusEnd - 600000) Then Exit;   { la musique a la priorite }
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ---- musique : melodies notees, deux ou trois voix ----
  Une partition est une chaine de jetons : note (C D E F G A B, puis #
  facultatif), octave (2..6), duree (w ronde, h blanche, q noire,
  e croche, s double, t noire pointee, d blanche pointee) ; R = silence.
  Exemple : 'C5q E5e G5e C6h R q'. }

Const
  SemiF : Array[0..11] Of LongInt = (26163, 27718, 29366, 31113, 32963, 34923, 36999, 39200, 41530, 44000, 46616, 49388);

Function NoteFreq(N : LongInt) : LongInt;
Var O, S : LongInt;
Begin
  { N : numero MIDI ; frequence x 100 }
  O := N Div 12 - 5; S := N Mod 12;
  If O >= 0 Then NoteFreq := SemiF[S] Shl O Else NoteFreq := SemiF[S] Shr (-O);
End;

{ rend la note suivante de la partition S a partir de P (numero MIDI, -1 silence) et sa duree en doubles croches }
Function NextNote(Var S : String; Var P : LongInt; Var Dur : LongInt) : LongInt;
Var C : Char; N, O : LongInt;
Begin
  NextNote := -2;
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  If P > Length(S) Then Exit;
  C := UpCase(S[P]); Inc(P);
  N := -1;
  Case C Of
    'C' : N := 0; 'D' : N := 2; 'E' : N := 4; 'F' : N := 5; 'G' : N := 7; 'A' : N := 9; 'B' : N := 11;
  End;
  If (P <= Length(S)) And (S[P] = '#') Then
  Begin
    Inc(N);
    Inc(P);
  End;
  If (P <= Length(S)) And (S[P] = 'b') Then
  Begin
    Dec(N);
    Inc(P);
  End;
  O := 4;
  If (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Then
  Begin
    O := Ord(S[P]) - 48;
    Inc(P);
  End;
  Dur := 4;
  If P <= Length(S) Then
  Begin
    Case S[P] Of
      'w' : Dur := 16; 'h' : Dur := 8; 'q' : Dur := 4; 'e' : Dur := 2; 's' : Dur := 1; 't' : Dur := 6; 'd' : Dur := 12;
    End;
    Inc(P);
  End;
  If C = 'R' Then NextNote := -1 Else NextNote := (O + 1) * 12 + N;
End;

{ ajoute une voix au tampon de musique (a partir de l'echantillon 0) ;
  Wave : 0 carre 25 %, 1 triangle, 2 carre 50 %, 3 cloche (decroissance) }
Procedure MusVoice(S : String; Tr, UnitMs, Wave, Vol, Start : LongInt);
Var P, N, Dur, Len, K, Ph, F, V, Env, Pos, Am, Sm, Rel : LongInt;
Begin
  P := 1; Pos := Start;
  While True Do
  Begin
    N := NextNote(S, P, Dur);
    If N = -2 Then Break;
    Len := SndRate * UnitMs * Dur Div 1000;
    If Pos + Len >= MUSMAX Then Break;
    If N >= 0 Then
    Begin
      F := NoteFreq(N + Tr);
      Ph := 0;
      Rel := MinI(Len Div 3, 600);
      For K := 0 To Len - 1 Do
      Begin
        Ph := (Ph + F * 655 Div SndRate) And $FFFF;
        Case Wave Of
          0 : If Ph < 16384 Then V := Vol Else V := -Vol Div 3;
          1 : If Ph < 32768 Then V := -Vol + Vol * Ph Div 16384 Else V := Vol - Vol * (Ph - 32768) Div 16384;
          2 : If Ph < 32768 Then V := Vol Else V := -Vol;
        Else
          If Ph < 32768 Then V := -Vol + Vol * Ph Div 16384 Else V := Vol - Vol * (Ph - 32768) Div 16384;
        End;
        If K < 60 Then Env := K * 255 Div 60
        Else If Wave = 3 Then Env := 255 * (Len - K) Div Len
        Else If K > Len - Rel Then Env := 200 * (Len - K) Div Rel
        Else Env := 255 - (K * 55 Div Len);
        Am := V * Env Div 255;
        Sm := MusBuf[Pos + K] + Am;
        MusBuf[Pos + K] := Clamp(Sm, 0, 255);
      End;
    End;
    Pos := Pos + Len;
  End;
  If Pos > MusLen Then MusLen := Pos;
End;

Procedure MusClear(Ms : LongInt);
Var K, L : LongInt;
Begin
  L := MinI(MUSMAX, SndRate * Ms Div 1000);
  For K := 0 To L - 1 Do MusBuf[K] := 128;
  MusLen := 0;
End;

{ roulement de tambour (bruit grave) sous la musique }
Procedure MusDrum(UnitMs, Every, Count, Vol, Start : LongInt);
Var K, J, Pos, L, R, V : LongInt;
Begin
  R := 77;
  For K := 0 To Count - 1 Do
  Begin
    Pos := Start + K * SndRate * UnitMs * Every Div 1000;
    L := SndRate Div 14;
    If Pos + L >= MUSMAX Then Break;
    For J := 0 To L - 1 Do
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := (((R Shr 16) And 255) - 128) * Vol Div 128 * (L - J) Div L;
      MusBuf[Pos + J] := Clamp(MusBuf[Pos + J] + V, 0, 255);
    End;
  End;
End;

Const
  { theme du titre : marche alpine (original) }
  MuT1 = 'G4e C5e E5e G5e E5q C5e E5e G5q A5e G5e E5q C5q D5e E5e F5e D5e G5h R q G4e B4e D5e G5e F5q D5e F5e A5q ';
  MuT2 = 'G5e F5e D5q B4q C5e D5e E5e C5e G4h R q ';
  MuT1B = 'C3q G3q C3q G3q C3q G3q F3q C4q G2q D3q G2q D3q G2q D3q C3q G3q C3q G3q C3q G3q F3q A3q G3q B3q C3q G3q C3h R q';
  { fanfare de la ceremonie (originale, majestueuse) }
  MuC1 = 'C5q G4e C5e E5h D5e C5e D5e E5e G4h C5q E5e G5e C6h B5e A5e G5e E5e D5h E5t F5e G5q E5q C5e D5e E5e D5e C5w ';
  MuC1B = 'C3h G2h F2h G2h C3h E3h F3h G3h C3q E3q F3q G3q A2h G2h C3w ';
  MuC1H = 'E4h E4h C4h B3h E4h G4h A4h B4h G4q C5q A4q B4q F4h F4h E4w ';
  { valse du patinage artistique (originale, 3/4) }
  MuW1 = 'E5h G5q C6h B5q A5h G5q E5h R q F5h A5q D6h C6q B5h A5q G5d ';
  MuW2 = 'G5h E5q G5h E5q F5q E5q D5q C5h R q D5h F5q A5h G5q F5q E5q D5q C5d ';
  MuW3 = 'A5h C6q E6h D6q C6h B5q A5h R q G5h B5q D6h C6q B5q A5q G5q A5d ';
  MuWB1 = 'C3q G3q G3q C3q G3q G3q F3q A3q A3q C3q G3q G3q D3q A3q A3q G2q D3q D3q G2q B3q B3q C3q G3q G3q ';
  MuWB2 = 'A2q E3q E3q A2q E3q E3q F2q C3q C3q G2q D3q D3q F2q A3q A3q E3q G3q G3q D3q F3q F3q G2q B3q B3q ';
  { hymnes du vainqueur : quatre melodies originales }
  MuH0 = 'C5q C5e D5e E5q C5q G5h E5q R e E5e F5q E5q D5q C5q D5h G4h C5q D5e E5e F5q A5q G5q E5q D5q C5q C5w ';
  MuH1 = 'G4q C5t D5e E5q E5q D5e C5e D5q E5q C5h G5q E5t F5e G5q A5q G5e F5e E5q D5q C5h ';
  MuH2 = 'E5q E5q F5q G5q G5q F5q E5q D5q C5q C5q D5q E5q E5t D5e D5h C5q D5e E5e G5q E5q C5h ';
  MuH3 = 'D5q G5q G5e A5e B5q G5q E5q A5h F#5q D5q A5q A5e B5e C6q A5q G5q E5q D5q B4q G5w ';
  MuHB = 'C3h G2h A2h E2h F2h C3h G2h G2h C3h F2h G2h C3h ';
  { cloture : theme lent }
  MuX1 = 'E5h D5q C5q D5h G4h A4q B4q C5q E5q D5w C5h B4q A4q B4h E4h F4q G4q A4q B4q C5w ';
  MuXB = 'C3w G2w A2w G2w F2w E2w D2w C3w ';
  { remise des medailles : courte fanfare }
  MuM1 = 'G4e G4e G4e C5h E5e G5h E5e C5q D5e E5e C5w ';

Procedure BuildMusic(Kind, Arg : LongInt);
Var U, Tr : LongInt;
Begin
  MusClear(MUSMAX * 1000 Div SndRate - 10);
  Case Kind Of
    MU_TITLE :
      Begin
        U := 115;
        MusVoice(MuT1 + MuT2, 0, U, 0, 34, 0);
        MusVoice(MuT1B, 0, U, 1, 36, 0);
        MusDrum(U, 4, 30, 20, 0);
      End;
    MU_CEREM :
      Begin
        U := 150;
        MusVoice(MuC1, 0, U, 2, 26, 0);
        MusVoice(MuC1H, 0, U, 1, 22, 0);
        MusVoice(MuC1B, 0, U, 1, 34, 0);
        MusDrum(U, 8, 16, 26, 0);
      End;
    MU_HYMN :
      Begin
        U := 140;
        Tr := (Arg * 5) Mod 7 - 3;
        Case Arg Mod 4 Of
          0 : MusVoice(MuH0, Tr, U, 2, 30, 0);
          1 : MusVoice(MuH1, Tr, U, 2, 30, 0);
          2 : MusVoice(MuH2, Tr, U, 2, 30, 0);
        Else
          MusVoice(MuH3, Tr - 2, U, 2, 30, 0);
        End;
        MusVoice(MuHB + MuHB, Tr, U, 1, 30, 0);
      End;
    MU_SKATE :
      Begin
        U := 108;
        MusVoice(MuW1 + MuW2 + MuW3 + MuW1 + MuW2, 0, U, 3, 40, 0);
        MusVoice(MuWB1 + MuWB2 + MuWB1 + MuWB1 + MuWB2, 0, U, 1, 26, 0);
        MusVoice(MuW3 + MuW1 + MuW2 + MuW3, -12, U, 3, 22, SndRate * U * 12 * 12 Div 1000);
      End;
    MU_CLOSE :
      Begin
        U := 170;
        MusVoice(MuX1, 0, U, 3, 40, 0);
        MusVoice(MuXB, 0, U, 1, 32, 0);
      End;
    MU_MEDAL :
      Begin
        U := 120;
        MusVoice(MuM1, 0, U, 2, 32, 0);
        MusVoice('C3h G2h C3h G2h C3w', 0, U, 1, 30, 0);
      End;
  End;
  If MusLen < 100 Then MusLen := 100;
End;

Procedure MusicStop;
Begin
  If (MusKind <> MU_NONE) And (MdmFn <> 0) And (TestMode = 0) And (NowMs < MusEnd) Then
  Begin
    MusBuf[0] := 128;
    Dummy := MdmPlay(LongInt(@MusBuf), 64, SndRate, 8, 1);
  End;
  MusKind := MU_NONE;
  MusEnd := 0;
End;

Procedure PlayMusic(Kind, Arg : LongInt);
Begin
  MusKind := MU_NONE;
  If (MusicOn = 0) Or (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Then Exit;
  BuildMusic(Kind, Arg);
  MusKind := Kind; MusArg := Arg;
  MusEnd := NowMs + MusLen * 1000 Div SndRate;
  SndEnd := 0;
  Dummy := MdmPlay(LongInt(@MusBuf), MusLen, SndRate, 8, 1);
End;

{ la musique est-elle finie ? }
Function MusicDone : Boolean;
Var T : LongInt;
Begin
  T := NowMs;
  MusicDone := (MusKind = MU_NONE) Or (T >= MusEnd) Or (T < MusEnd - 600000);
End;

{ ==================================================================== }
{ GAMERS.DLL (statistiques) et GAMEPAD.DLL (manette)                    }
{ ==================================================================== }

Const
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId, Reported : LongInt;
  GpMod, FnOpen, FnClose, FnPoll, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadConn, PadPrev, RumbleT : LongInt;
  GpSt : Array[0..15] Of LongInt;
  PlayerNm : String;
  { demande 313 : appels a GAMERS.DLL (debut, trophee, fin de competition)
    comptes dans GmCnt ; en essai (/TEST, TestGm = 1) ils sont seulement
    comptes, sans DLL }
  GmCnt, TestGm : LongInt;

Function GmCall(Fn, A, B, C, D : LongInt) : LongInt;
Begin
  Inc(GmCnt);
  If TestGm <> 0 Then GmCall := 7 Else GmCall := DllCall(Fn, A, B, C, D);
End;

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
    If Length(PlayerNm) > 14 Then PlayerNm := Copy(PlayerNm, 1, 14);
  End;
End;

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If R < 0 Then R := 0;
  GmBest := R;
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
{ Competition : epreuves, concurrents, resultats, medailles, records    }
{ ==================================================================== }

Const
  NEV = 12;
  E_SP500 = 0; E_SP1500 = 1; E_JUMP = 2; E_BIATH = 3; E_BOB = 4; E_LUGE = 5; E_FIG = 6; E_AER = 7; E_GS = 8;
  E_NC = 9; E_CURL = 10; E_SNOW = 11;
  EvName : Array[0..NEV - 1] Of String[28] = (
    'Patinage de vitesse 500 m', 'Patinage de vitesse 1500 m', 'Saut '#133' ski, grand tremplin', 'Biathlon',
    'Bobsleigh '#133' deux', 'Luge simple', 'Patinage artistique', 'Ski acrobatique, sauts', 'Slalom g'#130'ant',
    'Combin'#130' nordique', 'Curling', 'Snowboard, half-pipe');
  EvShort : Array[0..NEV - 1] Of String[14] = (
    'Vitesse 500 m', 'Vitesse 1500 m', 'Saut '#133' ski', 'Biathlon', 'Bobsleigh', 'Luge', 'Artistique',
    'Acrobatique', 'Slalom g'#130'ant', 'Combin'#130, 'Curling', 'Half-pipe');
  { 1 : le plus petit gagne (temps) ; 0 : le plus grand (points) }
  EvLow : Array[0..NEV - 1] Of LongInt = (1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0);
  { records du monde de depart (centiemes de seconde, ou points x 10 ; curling : la plus large
    victoire, 10000 x points de partie + 100 x (50 + ecart) + points marques) }
  RecDef : Array[0..NEV - 1] Of LongInt = (3790, 11000, 1460, 18500, 6150, 5360, 108, 2950, 7050, 15200, 25808, 930);
  RecDefN : Array[0..NEV - 1] Of String[12] = (
    'Visser', 'Kimura', 'Solberg', 'Steiner', 'Brandt', 'Weber', 'Korhonen', 'Gagnon', 'Imboden', 'Berg', 'Lindqvist',
    'Takeda');
  RecDefC : Array[0..NEV - 1] Of LongInt = (14, 11, 8, 5, 4, 4, 10, 1, 6, 8, 9, 11);
  RecDefD : Array[0..NEV - 1] Of LongInt = (20220212, 20180219, 20220214, 20180218, 20220215, 20180210, 20220217, 20140214, 20180222, 20220216,
    20220219, 20180213);
  MAXC = 16;
  M_ALL = 0; M_SOME = 1; M_ONE = 2; M_TRAIN = 3;

Var
  NHum, NCpu, NComp, CmpMode, Diff : LongInt;
  CmName : Array[0..MAXC - 1] Of String[16];
  CmCtry, CmHum, CmSkill, CmSeed, CmMale : Array[0..MAXC - 1] Of LongInt;
  EvSel : Array[0..NEV - 1] Of LongInt;
  Res, ResX, ResY, ResOk, ResDone : Array[0..NEV * MAXC - 1] Of LongInt;
  MedG, MedS, MedB : Array[0..NCTRY - 1] Of LongInt;
  CmG, CmS, CmB : Array[0..MAXC - 1] Of LongInt;
  RecVal, RecCtry, RecNew, RecDate : Array[0..NEV - 1] Of LongInt;
  Today : LongInt;
  RecName : Array[0..NEV - 1] Of String[16];
  Rank : Array[0..MAXC - 1] Of LongInt;      { concurrents classes (indices) }
  NRank : LongInt;
  { joueurs inscrits (ecran d'inscription) }
  PlName : Array[0..7] Of String[16];
  PlCtry : Array[0..7] Of LongInt;

Function DateStr(D : LongInt) : String;
Begin
  DateStr := Two(D Mod 100) + '/' + Two((D Div 100) Mod 100) + '/' + IStr(D Div 10000);
End;

Function TimeStr(Cs : LongInt) : String;
Var M, S : LongInt;
Begin
  If Cs < 0 Then Cs := 0;
  M := Cs Div 6000; S := (Cs Div 100) Mod 60;
  TimeStr := IStr(M) + ':' + Two(S) + '.' + Two(Cs Mod 100);
End;

Function Dec1(V : LongInt) : String;
Begin
  If V < 0 Then Dec1 := '-' + IStr(-V Div 10) + ',' + IStr(-V Mod 10)
  Else Dec1 := IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

Function Dec2(V : LongInt) : String;
Begin
  Dec2 := IStr(V Div 100) + ',' + Two(V Mod 100);
End;

{ resultat lisible }
Function ValStr(E, V : LongInt) : String;
Var A, B : LongInt;
Begin
  If E = E_CURL Then
  Begin
    { curling : points de partie, ecart et points marques }
    A := V Mod 100; B := A - ((V Div 100) Mod 100 - 50);
    If V Div 10000 >= 2 Then ValStr := 'Victoire ' + IStr(A) + '-' + IStr(B)
    Else If V Div 10000 = 1 Then ValStr := 'Nul ' + IStr(A) + '-' + IStr(B)
    Else ValStr := 'D'#130'faite ' + IStr(A) + '-' + IStr(B);
  End
  Else If EvLow[E] <> 0 Then ValStr := TimeStr(V)
  Else If E = E_FIG Then ValStr := Dec1(V) + ' / 12,0'
  Else ValStr := Dec1(V) + ' pts';
End;

{ A meilleur que B ? }
Function Better(E, A, B : LongInt) : Boolean;
Begin
  If EvLow[E] <> 0 Then Better := A < B Else Better := A > B;
End;

Procedure ResetRecords;
Var E : LongInt;
Begin
  For E := 0 To NEV - 1 Do
  Begin
    RecVal[E] := RecDef[E]; RecName[E] := RecDefN[E]; RecCtry[E] := RecDefC[E]; RecNew[E] := 0;
    RecDate[E] := RecDefD[E];
  End;
End;

{ classement de l'epreuve E (les non-classes a la fin) }
Procedure RankEvent(E : LongInt);
Var I, J, T, A, B : LongInt; Sw : Boolean;
Begin
  NRank := 0;
  For I := 0 To NComp - 1 Do
    If ResDone[E * MAXC + I] <> 0 Then
    Begin
      Rank[NRank] := I;
      Inc(NRank);
    End;
  For I := 0 To NRank - 2 Do
    For J := 0 To NRank - 2 - I Do
    Begin
      A := Rank[J]; B := Rank[J + 1];
      Sw := False;
      If (ResOk[E * MAXC + A] = 0) And (ResOk[E * MAXC + B] <> 0) Then Sw := True
      Else If (ResOk[E * MAXC + A] <> 0) And (ResOk[E * MAXC + B] <> 0) And Better(E, Res[E * MAXC + B], Res[E * MAXC + A]) Then
        Sw := True;
      If Sw Then
      Begin
        T := Rank[J]; Rank[J] := Rank[J + 1]; Rank[J + 1] := T;
      End;
    End;
End;

{ medailles de l'epreuve E (apres RankEvent) }
Procedure AwardMedals(E : LongInt);
Var K, C : LongInt;
Begin
  For K := 0 To MinI(2, NRank - 1) Do
  Begin
    C := Rank[K];
    If ResOk[E * MAXC + C] = 0 Then Continue;
    Case K Of
      0 : Begin Inc(MedG[CmCtry[C]]); Inc(CmG[C]); End;
      1 : Begin Inc(MedS[CmCtry[C]]); Inc(CmS[C]); End;
    Else
      Begin Inc(MedB[CmCtry[C]]); Inc(CmB[C]); End;
    End;
  End;
End;

{ ordre du tableau des medailles : or, puis argent, puis bronze }
Var
  MtOrd : Array[0..NCTRY - 1] Of LongInt;
  MtN : LongInt;

Procedure MedalOrder;
Var I, J, T, A, B : LongInt;
Begin
  MtN := 0;
  For I := 0 To NCTRY - 1 Do
    If MedG[I] + MedS[I] + MedB[I] > 0 Then
    Begin
      MtOrd[MtN] := I;
      Inc(MtN);
    End;
  For I := 0 To MtN - 2 Do
    For J := 0 To MtN - 2 - I Do
    Begin
      A := MtOrd[J]; B := MtOrd[J + 1];
      If (MedG[B] > MedG[A]) Or ((MedG[B] = MedG[A]) And ((MedS[B] > MedS[A]) Or
         ((MedS[B] = MedS[A]) And (MedB[B] > MedB[A])))) Then
      Begin
        T := MtOrd[J]; MtOrd[J] := MtOrd[J + 1]; MtOrd[J + 1] := T;
      End;
    End;
End;

{ ==================================================================== }
{ WINTER.INI : options et records (a cote de WINTER.EXE)                }
{ ==================================================================== }

Var
  IniPath : String;
  IniBuf : Array[0..4095] Of Byte;
  IniLen, IniSaved : LongInt;
  IniNW : LongInt;            { demande 313 : nombre d'ecritures de WINTER.INI (essais) }

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'WINTER.INI';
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

Function SaveIniTo(P : String) : Boolean;
Var H, Act, K : LongInt;
Begin
  H := 0; Act := 0;
  SaveIniTo := False;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  K := 0;
  If DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@K)) = 0 Then SaveIniTo := K = IniLen;
  Dummy := DosClose(H);
End;

Procedure SaveIni;
Var E, K : LongInt;
Begin
  IniSaved := 0;
  If AutoAll <> 0 Then Exit;
  Inc(IniNW);
  IniLen := 0;
  IniPut('[Les jeux d''hiver]');
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Musique=' + IStr(MusicOn));
  IniPut('Difficulte=' + IStr(Diff));
  IniPut('Manette=' + IStr(PadUse));
  For K := 0 To 7 Do
  Begin
    IniPut('Joueur' + IStr(K + 1) + '=' + PlName[K]);
    IniPut('Pays' + IStr(K + 1) + '=' + CCode[PlCtry[K]]);
  End;
  IniPut('[Records]');
  For E := 0 To NEV - 1 Do
    IniPut('R' + IStr(E + 1) + '=' + IStr(RecVal[E]) + ',' + CCode[RecCtry[E]] + ',' + IStr(RecDate[E]) + ',' + RecName[E]);
  If SaveIniTo(IniPath) Then IniSaved := 1;
End;

Function CtryOf(S : String) : LongInt;
Var K : LongInt;
Begin
  CtryOf := -1;
  For K := 0 To NCTRY - 1 Do
    If CCode[K] = S Then CtryOf := K;
End;

Procedure IniLine(S : String);
Var Key, Vs, Nm : String; P, V, E, K, C, D : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  Vs := Copy(S, P + 1, 80);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  If (Length(Key) = 7) And (Copy(Key, 1, 6) = 'JOUEUR') Then
  Begin
    K := Ord(Key[7]) - 49;
    If (K >= 0) And (K <= 7) And (Vs <> '') Then PlName[K] := Copy(Vs, 1, 14);
    Exit;
  End;
  If (Length(Key) = 5) And (Copy(Key, 1, 4) = 'PAYS') Then
  Begin
    K := Ord(Key[5]) - 49;
    C := CtryOf(Copy(Vs, 1, 3));
    If (K >= 0) And (K <= 7) And (C >= 0) Then PlCtry[K] := C;
    Exit;
  End;
  If (Key[1] = 'R') And (Length(Key) <= 3) Then
  Begin
    Val(Copy(Key, 2, 2), E, K);
    If (K <> 0) Or (E < 1) Or (E > NEV) Then Exit;
    P := Pos(',', Vs);
    If P < 2 Then Exit;
    Val(Copy(Vs, 1, P - 1), V, K);
    If K <> 0 Then Exit;
    C := CtryOf(Copy(Vs, P + 1, 3));
    Val(Copy(Vs, P + 5, 8), D, K);
    If K <> 0 Then D := 20260101;
    Nm := Copy(Vs, P + 14, 14);
    If (C < 0) Or (Nm = '') Or (V <= 0) Then Exit;
    RecVal[E - 1] := V; RecCtry[E - 1] := C; RecName[E - 1] := Nm; RecDate[E - 1] := D;
    Exit;
  End;
  Val(Vs, V, E);
  If E <> 0 Then Exit;
  If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MUSIQUE' Then MusicOn := Ord(V <> 0)
  Else If Key = 'DIFFICULTE' Then Diff := Clamp(V, 0, 2)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0);
End;

Function LoadIni : Boolean;
Var H, Act, K : LongInt; S : String;
Begin
  LoadIni := False;
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen <= 0) Or (IniLen > SizeOf(IniBuf)) Then
  Begin
    IniLen := 0;
    Exit;
  End;
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 90 Then S := S + Chr(IniBuf[K]);
  LoadIni := True;
End;

{ ==================================================================== }
{ Cadre commun des epreuves : etats, entrees, panneau, pictogrammes     }
{ ==================================================================== }

Const
  GM_TITLE = 0; GM_CEREM = 1; GM_REG = 2; GM_CTRY = 3; GM_INTRO = 4; GM_PLAY = 5; GM_STAND = 6; GM_PODIUM = 7;
  GM_MEDALS = 8; GM_RECORDS = 9; GM_CLOSE = 10; GM_FINAL = 11;
  { fenetre des vues des epreuves }
  PNY = 316;                       { haut du panneau du bas }

Var
  Mode, ModeT, Paused, Running : LongInt;
  CurE, CurC, CurC2, Demo, EvDone, EvVal, EvValX, EvValY, EvOk, EvT, EvPhase, EvPhT : LongInt;
  { entrees de l'acteur courant pour un pas (frappes) }
  IL, IR, IU, ID, IF_, IE : LongInt;
  { joueur 2 (patinage de vitesse) }
  IL2, IR2, IF2 : LongInt;
  { frappes en attente (clavier, manette) }
  KL, KR, KU, KD, KF, KE, KL2, KR2, KF2 : LongInt;
  MsgS : String;
  MsgT : LongInt;
  BigS : String;
  BigT, BigC : LongInt;
  EvStepN : LongInt;              { pas depuis le debut de la tentative }

Procedure SetMsg(S : String);
Begin
  MsgS := S;
  MsgT := 75;
End;

Procedure SetBig(S : String; C, T : LongInt);
Begin
  BigS := S; BigC := C; BigT := T;
End;

Procedure ClearKeys;
Begin
  KL := 0; KR := 0; KU := 0; KD := 0; KF := 0; KE := 0; KL2 := 0; KR2 := 0; KF2 := 0;
End;

{ prend les frappes en attente pour le pas courant }
Procedure TakeKeys;
Begin
  IL := KL; IR := KR; IU := KU; ID := KD; IF_ := KF; IE := KE; IL2 := KL2; IR2 := KR2; IF2 := KF2;
  ClearKeys;
End;

Procedure NoInput;
Begin
  IL := 0; IR := 0; IU := 0; ID := 0; IF_ := 0; IE := 0;
End;

{ ---- pictogrammes des epreuves (silhouette blanche sur fond bleu) ---- }
Procedure Picto(E, X, Y, S : LongInt);
Var C, Cx, Cy, K : LongInt;
Begin
  VGrad(X, Y, X + S - 1, Y + S - 1, Rmp(H_BLUE, 3), Rmp(H_BLUE, 5));
  RectO(X, Y, X + S - 1, Y + S - 1, C_OUT);
  C := C_WHITE;
  Cx := X + S Div 2; Cy := Y + S Div 2;
  Case E Of
    E_SP500, E_SP1500 :
      Begin
        Disc(Cx + S Div 5, Cy - S Div 4, S Div 12 + 1, C);
        ThickLine(Cx + S Div 7, Cy - S Div 6, Cx - S Div 6, Cy - S Div 12, S Div 10 + 1, C);
        ThickLine(Cx - S Div 8, Cy - S Div 10, Cx - S Div 8, Cy + S Div 6, S Div 10 + 1, C);
        ThickLine(Cx - S Div 8, Cy + S Div 6, Cx + S Div 6, Cy + S Div 4, S Div 12 + 1, C);
        ThickLine(Cx - S Div 8, Cy - S Div 12, Cx - S Div 3, Cy + S Div 5, S Div 12 + 1, C);
        HL(Cx - S Div 3, Cx + S Div 3, Cy + S Div 3, C);
      End;
    E_JUMP, E_NC :
      Begin
        Disc(Cx + S Div 4, Cy - S Div 4, S Div 12 + 1, C);
        ThickLine(Cx + S Div 5, Cy - S Div 6, Cx - S Div 5, Cy + S Div 10, S Div 10 + 1, C);
        ThickLine(Cx - S Div 3, Cy - S Div 10, Cx + S Div 3, Cy + S Div 6, 2, C);
        ThickLine(Cx - S Div 3, Cy + S Div 12, Cx + S Div 3, Cy + S Div 4, 2, C);
        If E = E_NC Then ThickLine(Cx - S Div 3, Cy + S Div 3, Cx + S Div 3, Cy + S Div 3, 2, Rmp(H_YEL, 6));
      End;
    E_BIATH :
      Begin
        Disc(Cx, Cy - S Div 3, S Div 12 + 1, C);
        ThickLine(Cx, Cy - S Div 4, Cx - S Div 12, Cy + S Div 10, S Div 10 + 1, C);
        ThickLine(Cx - S Div 12, Cy + S Div 10, Cx - S Div 4, Cy + S Div 3, S Div 12 + 1, C);
        ThickLine(Cx - S Div 12, Cy + S Div 10, Cx + S Div 6, Cy + S Div 3, S Div 12 + 1, C);
        ThickLine(Cx - S Div 6, Cy - S Div 3, Cx + S Div 6, Cy, 2, C);
        HL(Cx - S Div 3, Cx + S Div 3, Cy + S Div 3 + 2, C);
      End;
    E_BOB, E_LUGE :
      Begin
        PolN := 0;
        PolyAdd(Cx - S Div 3, Cy); PolyAdd(Cx + S Div 4, Cy - S Div 8); PolyAdd(Cx + S Div 3, Cy + S Div 10);
        PolyAdd(Cx - S Div 3, Cy + S Div 6);
        PolyF(C);
        Disc(Cx - S Div 8, Cy - S Div 6, S Div 12 + 1, C);
        If E = E_BOB Then Disc(Cx + S Div 10, Cy - S Div 5, S Div 12 + 1, C);
        HL(Cx - S Div 3, Cx + S Div 3, Cy + S Div 4, C);
      End;
    E_FIG :
      Begin
        Disc(Cx, Cy - S Div 3, S Div 12 + 1, C);
        ThickLine(Cx, Cy - S Div 4, Cx, Cy + S Div 12, S Div 10 + 1, C);
        ThickLine(Cx - S Div 3, Cy - S Div 5, Cx + S Div 3, Cy - S Div 5, 2, C);
        ThickLine(Cx, Cy + S Div 12, Cx - S Div 12, Cy + S Div 3, S Div 12 + 1, C);
        ThickLine(Cx, Cy + S Div 12, Cx + S Div 3, Cy, S Div 12 + 1, C);
      End;
    E_AER :
      Begin
        Disc(Cx - S Div 10, Cy + S Div 8, S Div 12 + 1, C);
        ThickLine(Cx - S Div 10, Cy + S Div 12, Cx + S Div 10, Cy - S Div 6, S Div 10 + 1, C);
        ThickLine(Cx - S Div 5, Cy - S Div 3, Cx + S Div 3, Cy - S Div 6, 2, C);
        Circle(Cx, Cy, S Div 3, C);
      End;
    E_GS :
      Begin
        Disc(Cx + S Div 8, Cy - S Div 4, S Div 12 + 1, C);
        ThickLine(Cx + S Div 10, Cy - S Div 6, Cx - S Div 10, Cy + S Div 10, S Div 10 + 1, C);
        ThickLine(Cx - S Div 3, Cy + S Div 8, Cx + S Div 4, Cy + S Div 3, 2, C);
        VL(Cx + S Div 3, Cy - S Div 3, Cy + S Div 6, Rmp(H_RED, 6));
        RectF(Cx + S Div 3 - 5, Cy - S Div 3, Cx + S Div 3, Cy - S Div 3 + 4, Rmp(H_RED, 6));
      End;
    E_CURL :
      Begin
        { pierre (corps et poignee) et balai }
        Ellipse(Cx - S Div 10, Cy + S Div 5, S Div 4 + 1, S Div 8 + 1, C);
        RectF(Cx - S Div 10 - S Div 4, Cy + S Div 7, Cx - S Div 10 + S Div 4, Cy + S Div 5, C);
        Ellipse(Cx - S Div 10, Cy + S Div 7, S Div 4, S Div 9 + 1, Rmp(H_BLUE, 4));
        ThickLine(Cx - S Div 10, Cy + S Div 9, Cx + S Div 10, Cy + S Div 30, 2, C);
        ThickLine(Cx + S Div 3, Cy - S Div 3, Cx + S Div 8, Cy + S Div 4, 2, C);
        RectF(Cx + S Div 12, Cy + S Div 4, Cx + S Div 4, Cy + S Div 4 + 3, C);
      End;
    E_SNOW :
      Begin
        { planchiste en l'air au-dessus du rebord }
        Disc(Cx + S Div 12, Cy - S Div 3, S Div 12 + 1, C);
        ThickLine(Cx + S Div 14, Cy - S Div 4, Cx, Cy + S Div 12, S Div 10 + 1, C);
        ThickLine(Cx - S Div 3, Cy - S Div 5, Cx + S Div 3, Cy - S Div 8, 2, C);
        ThickLine(Cx, Cy + S Div 12, Cx - S Div 8, Cy + S Div 5, 2, C);
        ThickLine(Cx, Cy + S Div 12, Cx + S Div 8, Cy + S Div 6, 2, C);
        ThickLine(Cx - S Div 4, Cy + S Div 4, Cx + S Div 4, Cy + S Div 6, 3, C);
        For K := 0 To S Div 3 Do PSet(X + 2 + K, Y + S - 3 - K * K * 3 Div (S + 1), C);
      End;
  End;
End;

{ medaille dessinee (K : 0 or, 1 argent, 2 bronze) }
Procedure Medal(X, Y, R, K : LongInt);
Var C1, C2 : LongInt;
Begin
  Case K Of
    0 : Begin C1 := Rmp(H_GOLD, 4); C2 := C_GOLDM; End;
    1 : Begin C1 := Rmp(H_SILVER, 3); C2 := C_SILVM; End;
  Else
    Begin C1 := C_BRONZ; C2 := C_BRONZ2; End;
  End;
  TriF(X - R, Y - R * 2, X, Y, X - R Div 2, Y - R * 2, Rmp(H_BLUE, 4));
  TriF(X + R, Y - R * 2, X, Y, X + R Div 2, Y - R * 2, Rmp(H_RED, 4));
  Disc(X, Y, R + 1, C_OUT);
  Disc(X, Y, R, C1);
  Disc(X - R Div 4, Y - R Div 4, R * 2 Div 3, C2);
  Disc(X, Y, R Div 2, C1);
  PSet(X - R Div 3, Y - R Div 2, C_WHITE);
End;

{ ---- panneau du bas des epreuves (gris d'OS/2) ----
  gauche : pictogramme, nom de l'epreuve, medailles du pays, record ;
  milieu : drapeau, portrait, nom ; droite : afficheurs (laisses a l'epreuve) }
Procedure StdPanel(E, C : LongInt; Wide : Boolean);
Var K, X, Ct : LongInt;
Begin
  ClipAll;
  RectF(0, PNY, SCRW - 1, SCRH - 1, C_GRAY);
  Bevel(0, PNY, SCRW - 1, SCRH - 1, C_WHITE, C_DGRAY);
  PanelUp(4, PNY + 4, 262, SCRH - 5);
  Picto(E, 9, PNY + 9, 44);
  TBold(60, PNY + 8, EvShort[E], C_TITLE);
  If (C >= 0) And (C < NComp) Then
  Begin
    Ct := CmCtry[C];
    X := 62;
    For K := 0 To MinI(4, MedG[Ct] - 1) Do
    Begin
      Medal(X, PNY + 36, 5, 0);
      X := X + 12;
    End;
    For K := 0 To MinI(3, MedS[Ct] - 1) Do
    Begin
      Medal(X, PNY + 36, 5, 1);
      X := X + 12;
    End;
    For K := 0 To MinI(3, MedB[Ct] - 1) Do
    Begin
      Medal(X, PNY + 36, 5, 2);
      X := X + 12;
    End;
    If MedG[Ct] + MedS[Ct] + MedB[Ct] = 0 Then TSmall(60, PNY + 32, 'Aucune m'#130'daille', C_DIM);
  End;
  TSmall(10, PNY + 58, 'Record : ' + ValStr(E, RecVal[E]), C_TEXT);
  TSmall(10, PNY + 68, RecName[E] + ' (' + CCode[RecCtry[E]] + ')', C_DGRAY);
  If (C >= 0) And (C < NComp) And Wide Then
  Begin
    PanelUp(266, PNY + 4, 432, SCRH - 5);
    DrawFlag(CmCtry[C], 272, PNY + 10, 36, 24, 0, 0);
    TBold(272, PNY + 38, CCode[CmCtry[C]], C_TEXT);
    TSmall(272, PNY + 58, Copy(CmName[C], 1, 13), C_TEXT);
    If CmHum[C] = 0 Then TSmall(272, PNY + 68, 'ordinateur', C_DGRAY)
    Else TSmall(272, PNY + 68, 'joueur ' + IStr(C + 1), C_DGRAY);
    Portrait(364, PNY + 8, 62, 72, CmCtry[C], CmSeed[C], CmMale[C]);
  End;
End;

{ libelle + jauge horizontale }
Procedure Gauge(X, Y, W, V, Mx, C : LongInt);
Var L : LongInt;
Begin
  PanelIn(X, Y, X + W, Y + 9, C_LCD);
  L := Clamp(V, 0, Mx) * (W - 4) Div MaxI(1, Mx);
  If L > 0 Then
  Begin
    RectF(X + 2, Y + 2, X + 1 + L, Y + 7, C);
    HL(X + 2, X + 1 + L, Y + 2, LiteT[C]);
  End;
End;

{ grand message au centre de la scene }
Procedure DrawBig;
Var W : LongInt;
Begin
  If (BigT <= 0) Or (BigS = '') Then Exit;
  W := Length(BigS) * 24;
  TBig(SCRW Div 2 - W Div 2, 110, BigS, 3, LiteT[BigC], BigC, C_OUT);
End;

Procedure DrawMsg;
Begin
  If (MsgT > 0) And (MsgS <> '') Then
  Begin
    RectDark(SCRW Div 2 - Length(MsgS) * 4 - 8, 8, SCRW Div 2 + Length(MsgS) * 4 + 8, 28);
    TTextCS(SCRW Div 2, 10, MsgS, C_YEL);
  End;
End;

{ atlas : sapins et objets du decor (dessines puis captures) }
Procedure MakeSprites;
Begin
  SprTop := 0;
  InitPalette;
  ApplyPal;
  ClipAll;
  RectF(0, 0, 200, 120, 0);
  Pine(24, 99, 96, 3, 1);
  SprCapture(SP_PINE, 0, 0, 48, 100);
  RectF(0, 0, 200, 120, 0);
  Pine(20, 79, 78, 2, 2);
  SprCapture(SP_PINE2, 0, 0, 40, 80);
  RectF(0, 0, 200, 120, 0);
  Pine(16, 69, 66, 1, 3);
  SprCapture(SP_PINE3, 0, 0, 32, 70);
  RectF(0, 0, 200, 120, 0);
  Chalet(32, 59, 40, 0);
  SprCapture(SP_CHALET, 0, 0, 64, 60);
  RectF(0, 0, 200, 120, 0);
  { poteau et corde }
  RectF(2, 0, 4, 39, Rmp(H_BROWN, 2)); RectF(2, 0, 4, 2, P_SNOW + 15);
  SprCapture(SP_POLE, 0, 0, 8, 40);
  RectF(0, 0, 200, 120, 0);
  Crowd(0, 6, 63, 39, 3, 5);
  SprCapture(SP_FANS, 0, 0, 64, 40);
  RectF(0, 0, 200, 120, 0);
  Ellipse(20, 16, 18, 12, Rmp(H_ROCK, 3)); Ellipse(16, 12, 12, 8, Rmp(H_ROCK, 5));
  Ellipse(18, 7, 14, 5, P_SNOW + 14);
  SprCapture(SP_ROCK, 0, 0, 40, 28);
  RectF(0, 0, 200, 120, 0);
  RectF(4, 0, 59, 22, Rmp(H_RED, 4)); RectO(4, 0, 59, 22, C_WHITE);
  VL(8, 22, 47, Rmp(H_GRAY, 2)); VL(55, 22, 47, Rmp(H_GRAY, 2));
  TSmall(10, 8, 'START', C_WHITE);
  SprCapture(SP_SIGN, 0, 0, 64, 48);
  RectF(0, 0, 200, 120, 0);
  { arche : banniere au-dessus de la piste }
  RectF(0, 0, 3, 59, Rmp(H_GRAY, 3)); RectF(124, 0, 127, 59, Rmp(H_GRAY, 3));
  RectF(0, 0, 127, 13, Rmp(H_BLUE, 4)); HL(0, 127, 0, Rmp(H_BLUE, 6)); HL(0, 127, 13, Rmp(H_BLUE, 2));
  SprCapture(SP_ARCH, 0, 0, 128, 60);
  RectF(0, 0, 200, 120, 0);
  RectF(3, 6, 4, 49, Rmp(H_GRAY, 2)); RectF(0, 0, 7, 5, Rmp(H_GRAY, 1)); RectF(1, 1, 6, 4, Rmp(H_YEL, 7));
  SprCapture(SP_LAMP, 0, 0, 8, 50);
  RectF(0, 0, 200, 120, 0);
  VL(1, 0, 39, Rmp(H_RED, 3)); RectF(2, 0, 15, 12, Rmp(H_RED, 5)); RectF(2, 0, 15, 2, Rmp(H_RED, 6));
  SprCapture(SP_FLAGR, 0, 0, 16, 40);
  RectF(0, 0, 200, 120, 0);
  VL(1, 0, 39, Rmp(H_BLUE, 3)); RectF(2, 0, 15, 12, Rmp(H_BLUE, 5)); RectF(2, 0, 15, 2, Rmp(H_BLUE, 6));
  SprCapture(SP_FLAGB, 0, 0, 16, 40);
  RectF(0, 0, 200, 120, 0);
  RectF(0, 10, 47, 39, Rmp(H_BROWN, 4)); TriF(-4, 10, 51, 10, 24, 0, Rmp(H_RED, 3)); HL(-4, 51, 10, P_SNOW + 15);
  RectF(6, 18, 18, 28, Rmp(H_YEL, 6)); RectF(28, 18, 40, 28, Rmp(H_YEL, 6));
  SprCapture(SP_CABIN, 0, 0, 48, 40);
  RectF(0, 0, 200, 120, 0);
  Ellipse(12, 10, 11, 8, Rmp(H_PINE, 3)); Ellipse(12, 6, 9, 4, P_SNOW + 14);
  SprCapture(SP_BUSH, 0, 0, 24, 18);
  RectF(0, 0, 200, 120, 0);
  Crowd(0, 4, 63, 39, 4, 9);
  RectF(0, 34, 63, 39, Rmp(H_BLUE, 4));
  SprCapture(SP_FANS2, 0, 0, 64, 40);
  RectF(0, 0, 200, 120, 0);
End;

{ ==================================================================== }
{ Outils communs des epreuves : rythme des poussees, gros plans         }
{ tournes, ciel et montagnes, tableau des juges, afficheurs             }
{ ==================================================================== }

Var
  EvVal2, EvOk2 : LongInt;          { second concurrent (patinage par paires) }
  RkLast, RkT, RkQ : Array[0..3] Of LongInt;
  Scr : Array[0..65535] Of Byte;    { tampon des gros plans tournes }
  EvBgK : LongInt;                  { fond actuellement construit dans Bg }

{ ---- rythme : une poussee de la jambe Leg (1 gauche, 2 droite) ----
  Ideal : intervalle ideal en pas ; rend la qualite (0..100) }
Function Stroke(Ix, Leg, Ideal : LongInt) : LongInt; Register;
Var Dt, Q : LongInt;
Begin
  Dt := RkT[Ix];
  If Ideal < 3 Then Ideal := 3;
  If Leg = RkLast[Ix] Then Q := 0
  Else If Dt * 10 < Ideal * 6 Then Q := 30
  Else If Dt * 10 < Ideal * 9 Then Q := 30 + (Dt * 10 - Ideal * 6) * 70 Div (Ideal * 3)
  Else If Dt * 10 <= Ideal * 11 Then Q := 100
  Else
  Begin
    Q := 100 - (Dt * 10 - Ideal * 11) * 6 Div Ideal;
    If Q < 60 Then Q := 60;
  End;
  If RkLast[Ix] = 0 Then Q := 70;
  RkLast[Ix] := Leg; RkT[Ix] := 0; RkQ[Ix] := Q;
  Stroke := Q;
End;

{ jauge de rythme : curseur = temps depuis la poussee, zone verte = ideal }
Procedure RhythmGauge(X, Y, W, Ix, Ideal : LongInt);
Var Z1, Z2, P : LongInt;
Begin
  PanelIn(X, Y, X + W, Y + 9, C_LCD);
  If Ideal < 3 Then Ideal := 3;
  Z1 := X + 2 + (W - 4) * 9 Div 16; Z2 := X + 2 + (W - 4) * 11 Div 16;
  RectF(Z1, Y + 2, Z2, Y + 7, Rmp(H_GREEN, 4));
  RectF(X + 2 + (W - 4) * 6 Div 16, Y + 2, Z1 - 1, Y + 7, Rmp(H_YEL, 3));
  P := RkT[Ix] * 10 * (W - 4) Div (Ideal * 16);
  If P > W - 5 Then P := W - 5;
  VL(X + 2 + P, Y + 1, Y + 8, C_WHITE);
  VL(X + 3 + P, Y + 1, Y + 8, C_WHITE);
End;

{ ---- gros plan tourne : on dessine sur la couleur cle C_KEY dans le
  cadre, on le copie, on redessine le fond, puis on recopie tourne ---- }
Procedure KeyBoxBegin(X1, Y1, X2, Y2 : LongInt);
Begin
  RectF(X1, Y1, X2, Y2, C_KEY);
End;

Procedure KeyBoxGrab(X1, Y1, X2, Y2 : LongInt);
Var X, Y, W, I : LongInt;
Begin
  W := X2 - X1 + 1;
  If W * (Y2 - Y1 + 1) > 65536 Then Exit;
  I := 0;
  For Y := Y1 To Y2 Do
  Begin
    Move(Fb[(SCRH - 1 - Y) * SCRW + X1], Scr[I], W);      { une ligne (demande 278) }
    I := I + W;
  End;
End;

{ recopie tournee de l'angle A autour de (Cx, Cy) (coordonnees ecran) }
Procedure KeyBoxPut(X1, Y1, X2, Y2, Cx, Cy, A : LongInt);
Var X, Y, W, H, Sx, Sy, Cs, Sn, Dx, Dy, C : LongInt;
Begin
  W := X2 - X1 + 1; H := Y2 - Y1 + 1;
  Cs := ICos(A); Sn := ISin(A);
  For Y := MaxI(Y1, ClY1) To MinI(Y2, ClY2) Do
    For X := MaxI(X1, ClX1) To MinI(X2, ClX2) Do
    Begin
      Dx := X - Cx; Dy := Y - Cy;
      Sx := Cx + (Dx * Cs + Dy * Sn) Div 1024 - X1;
      Sy := Cy + (-Dx * Sn + Dy * Cs) Div 1024 - Y1;
      If (Sx >= 0) And (Sx < W) And (Sy >= 0) And (Sy < H) Then
      Begin
        C := Scr[Sy * W + Sx];
        If C <> C_KEY Then Fb[(SCRH - 1 - Y) * SCRW + X] := C;
      End;
    End;
End;

{ ---- ciel et montagnes d'une scene (dans Fb, en general puis copie dans Bg) ---- }
Procedure SkyScene(Y1, Y2, Hor, K : LongInt);
Begin
  VGrad(0, Y1, SCRW - 1, Hor, P_SKY, P_SKY + 31);
End;

{ couleurs du ciel : jour clair, couvert ou fin d'apres-midi }
Procedure SkyDay(Kind : LongInt);
Begin
  Case Kind Of
    0 : Begin SetSky(RGB(40, 92, 196), RGB(196, 222, 250)); SetFar(RGB(70, 96, 150), RGB(236, 242, 255)); End;
    1 : Begin SetSky(RGB(110, 130, 170), RGB(222, 228, 240)); SetFar(RGB(96, 104, 136), RGB(230, 234, 246)); End;
    2 : Begin SetSky(RGB(30, 50, 130), RGB(250, 196, 150)); SetFar(RGB(80, 70, 120), RGB(250, 226, 220)); End;
    3 : Begin SetSky(RGB(8, 10, 40), RGB(40, 50, 110)); SetFar(RGB(30, 34, 70), RGB(120, 130, 170)); End;
  End;
  ApplyPal;
End;

{ fond standard : ciel, montagnes lointaines et proches, bande de foret }
Procedure Landscape(Hor, K, Snowy : LongInt);
Begin
  SkyScene(0, 0, Hor, K);
  Cloud(90 + (K * 37) Mod 200, Hor Div 4, 110, K);
  Cloud(420 + (K * 53) Mod 120, Hor Div 3, 90, K + 1);
  Mountains(0, SCRW - 1, Hor, Hor * 3 Div 4, K, 0, 1);
  Mountains(0, SCRW - 1, Hor + 6, Hor Div 2, K + 3, 0, 0);
  ForestBand(0, SCRW - 1, Hor - 4, Hor + 14, K, Snowy);
End;

{ ---- tableau des juges (8 juges) : codes pays sur bleu, notes sur rouge ---- }
Var
  JgN : LongInt;                       { nombre de juges }
  JgCtry, JgNote, JgOut : Array[0..7] Of LongInt;

Procedure JudgesPick(Ex : LongInt);
Var K, C, J : LongInt; Ok : Boolean;
Begin
  JgN := 8;
  For K := 0 To 7 Do
  Begin
    Repeat
      C := VRnd(NCTRY);
      Ok := C <> Ex;
      For J := 0 To K - 1 Do
        If JgCtry[J] = C Then Ok := False;
    Until Ok;
    JgCtry[K] := C;
    JgOut[K] := 0;
  End;
End;

{ notes (sur 20, x 10) autour de Base (x 10) ; on ecarte la plus haute et la plus basse }
Function JudgesScore(Base, Spread : LongInt) : LongInt;
Var K, Hi, Lo, S : LongInt;
Begin
  For K := 0 To JgN - 1 Do
  Begin
    JgNote[K] := Base + VRnd(Spread * 2 + 1) - Spread;
    JgNote[K] := (JgNote[K] + 2) Div 5 * 5;      { demi-points }
    JgNote[K] := Clamp(JgNote[K], 0, 200);
    JgOut[K] := 0;
  End;
  Hi := 0; Lo := 0;
  For K := 1 To JgN - 1 Do
  Begin
    If JgNote[K] > JgNote[Hi] Then Hi := K;
    If JgNote[K] < JgNote[Lo] Then Lo := K;
  End;
  If Hi = Lo Then Lo := (Hi + 1) Mod JgN;
  JgOut[Hi] := 1; JgOut[Lo] := 1;
  S := 0;
  For K := 0 To JgN - 1 Do
    If JgOut[K] = 0 Then S := S + JgNote[K];
  JudgesScore := S;          { somme de six notes x 10 (max 1200) }
End;

{ affiche les NShow premieres notes (les ecartees sont barrees) }
Procedure JudgesDraw(X, Y, NShow : LongInt; Total : String; Dist : String);
Var K, Bx, W : LongInt;
Begin
  W := 8 * 58 + 6;
  If Total <> '' Then W := W + 96;
  RectDark(X - 4, Y - 4, X + W, Y + 44);
  RectO(X - 4, Y - 4, X + W, Y + 44, C_OUT);
  For K := 0 To JgN - 1 Do
  Begin
    Bx := X + K * 58;
    RectF(Bx, Y, Bx + 54, Y + 17, Rmp(H_NAVY, 4));
    HL(Bx, Bx + 54, Y, Rmp(H_NAVY, 6));
    TTextC(Bx + 27, Y + 1, CCode[JgCtry[K]], C_WHITE);
    RectF(Bx, Y + 20, Bx + 54, Y + 39, Rmp(H_RED, 3));
    HL(Bx, Bx + 54, Y + 20, Rmp(H_RED, 5));
    If K < NShow Then
    Begin
      TTextC(Bx + 27, Y + 22, Dec1(JgNote[K]), C_YEL);
      If (JgOut[K] <> 0) And (NShow >= JgN) Then
      Begin
        LineC(Bx + 6, Y + 36, Bx + 48, Y + 24, C_WHITE);
        LineC(Bx + 6, Y + 37, Bx + 48, Y + 25, C_WHITE);
      End;
    End;
  End;
  If Total <> '' Then
  Begin
    Bx := X + JgN * 58;
    RectF(Bx, Y, Bx + 92, Y + 17, Rmp(H_GREEN, 3));
    TTextC(Bx + 46, Y + 1, 'TOTAL', C_WHITE);
    RectF(Bx, Y + 20, Bx + 92, Y + 39, C_BLACK);
    RectO(Bx, Y + 20, Bx + 92, Y + 39, Rmp(H_GRAY, 4));
    TTextC(Bx + 46, Y + 22, Total, C_YEL);
  End;
  If Dist <> '' Then TTextSh(X, Y + 46, Dist, C_YEL);
End;

{ afficheur a cristaux avec libelle }
Procedure LcdBox(X, Y, W : LongInt; L, S : String);
Begin
  TSmall(X, Y, L, C_TEXT);
  Lcd(X, Y + 9, X + W, Y + 27, S);
End;

{ coeur qui bat au rythme du pouls }
Procedure Heart(Cx, Cy, Pulse : LongInt);
Var R, P : LongInt;
Begin
  P := (Frm * Pulse * 4 Div 100) Mod 100;
  R := 5;
  If P < 18 Then R := 7;
  Disc(Cx - R Div 2, Cy - 1, R Div 2 + 1, Rmp(H_RED, 5));
  Disc(Cx + R Div 2, Cy - 1, R Div 2 + 1, Rmp(H_RED, 5));
  TriF(Cx - R - 1, Cy, Cx + R + 1, Cy, Cx, Cy + R + 2, Rmp(H_RED, 5));
  PSet(Cx - R Div 2, Cy - 2, Rmp(H_RED, 7));
End;

{ ombre douce sous un athlete }
Procedure Shadow(Cx, Cy, Rx, Ry : LongInt);
Begin
  EllDark(Cx, Cy, Rx, Ry);
End;

{ couleurs de la tenue d'un concurrent }
Procedure SuitOf(C : LongInt);
Var Ct : LongInt;
Begin
  If (C < 0) Or (C >= NComp) Then Ct := 0 Else Ct := CmCtry[C];
  QS1 := CSuit1[Ct]; QS2 := CSuit2[Ct]; QHelmH := CSuit1[Ct];
  QSkinK := 5;
  If (C >= 0) And (C < NComp) Then
  Begin
    If (CmSeed[C] And 3) = 0 Then QSkinK := 3;
    Case (CmSeed[C] Shr 2) And 3 Of
      0 : QHair := C_HAIRB;
      1 : QHair := C_HAIRR;
    Else
      QHair := C_HAIRK;
    End;
  End;
End;

{ interpolation douce : A -> B selon P (0..1024) }
Function Lerp(A, B, P : LongInt) : LongInt; Register;
Begin
  Lerp := A + (B - A) * P Div 1024;
End;

{ applaudissements : bras de la foule qui bougent (pixels clairs aleatoires) }
Procedure CrowdWave(X1, Y1, X2, Y2, N : LongInt);
Var K, X, Y : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    X := X1 + Hash(K, Frm Div 3, 77) Mod (X2 - X1 + 1);
    Y := Y1 + Hash(K, Frm Div 3, 78) Mod (Y2 - Y1 + 1);
    VL(X, Y, Y + 2, P_CROWD + (K And 7));
  End;
End;

{ ==================================================================== }
{ Epreuves 1 et 2 : patinage de vitesse (500 m, 1500 m)                 }
{ ==================================================================== }

{ Deux patineurs par course. Physique en cm et cm/s, un pas = 40 ms.
  Une poussee (Gauche puis Droite en alternance) ajoute
  Q x (80 + 0,24 v) / 100 a la vitesse, Q = qualite du rythme (Stroke) ;
  le frottement retire 8 + v^2 / 90000 a chaque pas. L'intervalle
  ideal entre deux poussees grandit avec la vitesse (6 + v / 150 pas).
  Au 1500 m chaque poussee coute de l'endurance (3 + v^2 / 200000 sur
  1000, recuperation 0,5 par pas) ; sous 300 la poussee perd jusqu'a
  35 %. Anneau de 400 m : lignes droites et virages de 100 m ; dans les
  lignes droites, vue de profil des deux couloirs ; dans les virages,
  vue de l'anneau avec deux gros plans de face. }

Const
  SK_PXM = 8;                      { points par metre (vue de profil) }
  SK_TH = 156;                     { hauteur d'une bande }
  OV_CX = 316; OV_CY = 148; OV_LS = 150;

Var
  SkN : LongInt;
  SkC, SkD, SkV, SkE, SkFin, SkTime, SkFalse, SkDQ, SkStum, SkLeg, SkHum, SkAi, SkGo : Array[0..1] Of LongInt;
  SpDist, SpView, SpRdy, SpGunT : LongInt;
  SkTile : Array[0..SCRW * SK_TH - 1] Of Byte;
  SkTileOk : LongInt;

Function SpIdeal(I : LongInt) : LongInt; Register;
Begin
  SpIdeal := 6 + SkV[I] Div 150;
End;

Procedure SpBuild(E : LongInt);
Begin
  If E = E_SP500 Then SpDist := 50000 Else SpDist := 150000;
End;

Procedure SpInit;
Var I : LongInt;
Begin
  SpBuild(CurE);
  SkC[0] := CurC; SkC[1] := CurC2;
  If (CurC2 >= 0) And (CurC2 <> CurC) Then SkN := 2 Else SkN := 1;
  For I := 0 To 1 Do
  Begin
    SkD[I] := 0; SkV[I] := 0; SkE[I] := 1000; SkFin[I] := 0; SkTime[I] := 0; SkFalse[I] := 0; SkDQ[I] := 0;
    SkStum[I] := 0; SkLeg[I] := 0; SkGo[I] := 0;
    RkLast[I] := 0; RkT[I] := 0; RkQ[I] := 0;
    SkHum[I] := 0;
    If (I < SkN) And (Demo = 0) And (SkC[I] >= 0) And (CmHum[SkC[I]] <> 0) Then SkHum[I] := 1;
    SkAi[I] := 0;
  End;
  SpView := 0; SpRdy := 30 + VRnd(40); SpGunT := 0;
  EvPhase := 0; EvPhT := 0;
  EvVal2 := 0; EvOk2 := 0;
  SetMsg('A vos marques...');
End;

{ poussee de la jambe Leg pour le patineur I }
Procedure SpPush(I, Leg : LongInt);
Var Q, G, Ef, V : LongInt;
Begin
  If (SkFin[I] <> 0) Or (SkDQ[I] <> 0) Or (SkStum[I] > 0) Then Exit;
  Q := Stroke(I, Leg, SpIdeal(I));
  V := SkV[I];
  If Q = 0 Then
  Begin
    { deux fois la meme jambe : faux pas }
    SkStum[I] := 12;
    SkV[I] := V * 85 Div 100;
    If SkHum[I] <> 0 Then SetMsg('Faux pas !');
    Exit;
  End;
  Ef := 100;
  If CurE = E_SP1500 Then
  Begin
    If SkE[I] < 300 Then Ef := 65 + SkE[I] * 35 Div 300;
    SkE[I] := SkE[I] - 3 - V * V Div 200000;
    If SkE[I] < 0 Then SkE[I] := 0;
  End;
  G := Q * (80 + 24 * V Div 100 + MaxI(0, 900 - V) Div 5) Div 100 * Ef Div 100;
  SkV[I] := V + G;
  SkLeg[I] := Leg;
  If (SkHum[I] <> 0) And (Q >= 100) And ((Frm And 1) = 0) Then PlaySnd(SN_SKATE);
End;

{ l'ordinateur choisit le moment de sa prochaine poussee }
Procedure SpAiPlan(I : LongInt);
Var S, Sp, F : LongInt;
Begin
  If (SkC[I] >= 0) And (CmHum[SkC[I]] = 0) Then S := CmSkill[SkC[I]] Else S := 85;
  Sp := (100 - S) * 40 Div 55;
  If Sp < 2 Then Sp := 2;
  F := 96 + VRnd(Sp);
  If (CurE = E_SP1500) And (SkE[I] < 380) And (SkD[I] < SpDist - 25000) Then F := F + 12;
  If VRnd(100) < (100 - S) Div 12 Then F := F + 30;
  SkAi[I] := SpIdeal(I) * F Div 100;
  If SkAi[I] < 4 Then SkAi[I] := 4;
End;

Procedure SpStep;
Var I, L, Over, Fin : LongInt;
Begin
  For I := 0 To 1 Do Inc(RkT[I]);
  Case EvPhase Of
    0 :
      Begin
        { depart : a vos marques, prets, coup de pistolet }
        Inc(EvPhT);
        If EvPhT = 25 Then SetMsg('Pr'#136'ts...');
        For I := 0 To SkN - 1 Do
          If (SkHum[I] <> 0) And (SkDQ[I] = 0) Then
          Begin
            If I = 0 Then L := IL + IR Else L := IL2 + IR2;
            If (L > 0) And (EvPhT > 4) Then
            Begin
              Inc(SkFalse[I]);
              PlaySnd(SN_GUN);
              If SkFalse[I] >= 2 Then
              Begin
                SkDQ[I] := 1;
                SetBig('DISQUALIFI'#144, C_RED, 60);
              End
              Else SetBig('FAUX D'#144'PART', C_YEL, 50);
              EvPhT := 0;
              SetMsg('A vos marques...');
            End;
          End;
        If EvPhT >= 25 + SpRdy Then
        Begin
          PlaySnd(SN_GUN);
          SetBig('PARTEZ !', C_GREEN, 25);
          EvPhase := 1; EvT := 0;
          For I := 0 To 1 Do
          Begin
            SkAi[I] := 4 + VRnd(5);
            RkLast[I] := 0; RkT[I] := 0;
          End;
        End;
      End;
    1, 2 :
      Begin
        Inc(EvT);
        Fin := 1;
        For I := 0 To SkN - 1 Do
        Begin
          If SkDQ[I] <> 0 Then
          Begin
            SkV[I] := SkV[I] * 9 Div 10;
            SkD[I] := SkD[I] + SkV[I] * 4 Div 100;
            Continue;
          End;
          If SkFin[I] = 0 Then
          Begin
            If SkHum[I] <> 0 Then
            Begin
              If I = 0 Then
              Begin
                If IL > 0 Then SpPush(I, 1);
                If IR > 0 Then SpPush(I, 2);
              End
              Else
              Begin
                If IL2 > 0 Then SpPush(I, 1);
                If IR2 > 0 Then SpPush(I, 2);
              End;
            End
            Else
            Begin
              Dec(SkAi[I]);
              If SkAi[I] <= 0 Then
              Begin
                If SkLeg[I] = 1 Then SpPush(I, 2) Else SpPush(I, 1);
                SpAiPlan(I);
              End;
            End;
          End;
          If SkStum[I] > 0 Then Dec(SkStum[I]);
          If CurE = E_SP1500 Then SkE[I] := MinI(1000, SkE[I] + 1 - (EvT And 1));
          SkV[I] := SkV[I] - 8 - SkV[I] * SkV[I] Div 120000;
          If SkFin[I] <> 0 Then SkV[I] := SkV[I] - 10;
          If SkV[I] < 0 Then SkV[I] := 0;
          SkD[I] := SkD[I] + SkV[I] * 4 Div 100;
          If (SkFin[I] = 0) And (SkD[I] >= SpDist) Then
          Begin
            SkFin[I] := 1;
            Over := SkD[I] - SpDist;
            SkTime[I] := EvT * 4 - Over * 100 Div MaxI(1, SkV[I]);
            If SkHum[I] <> 0 Then PlaySnd(SN_CHEER);
          End;
          If SkFin[I] = 0 Then Fin := 0;
        End;
        If (EvPhase = 1) And (Fin <> 0) Then
        Begin
          EvPhase := 2; EvPhT := 0;
          SetBig('ARRIV'#144'E', C_YEL, 50);
        End;
        If EvPhase = 2 Then
        Begin
          Inc(EvPhT);
          If EvPhT > 45 Then
          Begin
            EvVal := SkTime[0]; EvOk := 1 - SkDQ[0];
            EvVal2 := SkTime[1]; EvOk2 := 1 - SkDQ[1];
            EvDone := 1;
          End;
        End;
        If EvT > 15000 Then
        Begin
          EvVal := 0; EvOk := 0; EvVal2 := 0; EvOk2 := 0; EvDone := 1;
        End;
      End;
  End;
  { vue : ligne droite ou virage (selon le patineur du bas) }
  If EvPhase >= 1 Then
  Begin
    I := (SkD[0] Div 10000) And 1;
    If (I = 1) And (SkD[0] < SpDist) Then SpView := 1 Else SpView := 0;
  End;
End;

{ ---- dessin ---- }

{ bande de profil (periodique sur SCRW points) : gradins, publicites, glace }
Procedure SpMakeTile;
Var X, Y, K, C : LongInt;
Begin
  ClipAll;
  RectF(0, 0, SCRW - 1, SK_TH - 1, Rmp(H_NAVY, 2));
  { toit et projecteurs }
  RectF(0, 0, SCRW - 1, 5, Rmp(H_GRAY, 1));
  For K := 0 To 7 Do
  Begin
    X := K * 79 + 30;
    RectF(X - 6, 4, X + 6, 8, Rmp(H_GRAY, 3));
    HL(X - 5, X + 5, 7, C_WHITE);
  End;
  Crowd(0, 12, SCRW - 1, 52, 4, 31);
  For K := 0 To 15 Do VL(K * 40 + 12, 10, 52, Rmp(H_GRAY, 2));
  RectF(0, 53, SCRW - 1, 56, Rmp(H_GRAY, 5));
  HL(0, SCRW - 1, 53, C_WHITE);
  { panneaux publicitaires }
  For K := 0 To 3 Do AdBoard(K * 158, 58, K * 158 + 156, 73, K + 2 * (K And 1));
  For K := 0 To 3 Do VL(K * 158 + 157, 58, 73, C_OUT);
  { matelas de protection }
  RectF(0, 74, SCRW - 1, 81, Rmp(H_BLUE, 4));
  HL(0, SCRW - 1, 74, Rmp(H_BLUE, 6));
  HL(0, SCRW - 1, 81, Rmp(H_BLUE, 2));
  For K := 0 To 31 Do VL(K * 20, 75, 80, Rmp(H_BLUE, 3));
  { glace : degrade, reflet des panneaux }
  For Y := 82 To SK_TH - 1 Do
  Begin
    C := P_ICE + 15 - (Y - 82) * 5 Div (SK_TH - 82);
    HL(0, SCRW - 1, Y, C);
  End;
  For Y := 82 To 97 Do
    For X := 0 To SCRW - 1 Do
      If ((X + Y) And 1) = 0 Then
        Fb[(SCRH - 1 - Y) * SCRW + X] := ReflT[Fb[(SCRH - 1 - (163 - Y)) * SCRW + X]];
  { lignes de couloir }
  HL(0, SCRW - 1, 100, Rmp(H_BLUE, 5));
  HL(0, SCRW - 1, 150, Rmp(H_RED, 4));
  { traces de lames }
  For K := 0 To 70 Do
  Begin
    X := Hash(K, 1, 9) Mod SCRW; Y := 104 + Hash(K, 2, 9) Mod 44;
    C := 30 + Hash(K, 3, 9) Mod 60;
    LineC(X, Y, X + C, Y + (Hash(K, 4, 9) Mod 3) - 1, P_ICE + 12);
  End;
  { blocs de caoutchouc du couloir }
  For K := 0 To 7 Do
  Begin
    X := K * 79 + 20;
    RectF(X, 146, X + 5, 151, C_OUT);
    HL(X, X + 5, 146, Rmp(H_GRAY, 4));
  End;
  For Y := 0 To SK_TH - 1 Do
    For X := 0 To SCRW - 1 Do SkTile[Y * SCRW + X] := Fb[(SCRH - 1 - Y) * SCRW + X];
  SkTileOk := 1;
End;

{ recopie la bande decalee de Ofs points a la hauteur Y0 }
Procedure SpTile(Y0, Ofs : LongInt);
Var Y, A, N : LongInt;
Begin
  Ofs := Ofs Mod SCRW;
  If Ofs < 0 Then Ofs := Ofs + SCRW;
  N := SCRW - Ofs;
  For Y := 0 To SK_TH - 1 Do
  Begin
    A := (SCRH - 1 - (Y0 + Y)) * SCRW;
    Move(SkTile[Y * SCRW + Ofs], Fb[A], N);
    If Ofs > 0 Then Move(SkTile[Y * SCRW], Fb[A + N], Ofs);
  End;
End;

{ pose de profil d'un patineur }
Procedure SpPoseSide(I, X, Y, Sc : LongInt);
Var P, Id, A, B, Push, Sup, Sw : LongInt;
Begin
  PoseReset;
  SuitOf(SkC[I]);
  QX := X; QY := Y; QSc := Sc; QDir := 1;
  QSki := 2; QHelm := 1; QGog := 1; QS2 := QS1;
  QHelmH := QS1;
  Id := SpIdeal(I);
  P := MinI(1024, RkT[I] * 1024 Div MaxI(1, Id));
  If (EvPhase = 0) Or (SkV[I] < 30) And (SkFin[I] = 0) And (EvPhase < 2) Then
  Begin
    { position de depart : jambes flechies, bras en avant }
    QTorso := 170; QHeadA := -140;
    QThigh[0] := 120; QShin[0] := -20; QThigh[1] := -30; QShin[1] := -90; QFoot[1] := -30;
    QUarm[0] := 160; QFarm[0] := 200; QUarm[1] := -120; QFarm[1] := -60;
    QY := Y + SL(4);
    DrawSide;
    Exit;
  End;
  If SkFin[I] <> 0 Then
  Begin
    { apres l'arrivee : on se redresse, glisse, bras leve }
    QTorso := 60; QHeadA := -40;
    QThigh[0] := 30; QShin[0] := -10; QThigh[1] := -10; QShin[1] := -20;
    QUarm[0] := 480; QFarm[0] := 470; QUarm[1] := -60; QFarm[1] := -30;
    DrawSide;
    Exit;
  End;
  QTorso := 190; QHeadA := -150;
  If SkStum[I] > 0 Then
  Begin
    QTorso := 120 + SkStum[I] * 8; QUarm[0] := 260; QUarm[1] := 200; QFarm[0] := 300; QFarm[1] := 260;
  End;
  { jambe de poussee : extension en arriere puis retour }
  If P < 420 Then A := P * 1024 Div 420 Else A := 1024 - (P - 420) * 1024 Div 604;
  A := (1024 - ICos(A * 512 Div 1024)) Div 2;
  If SkLeg[I] = 2 Then
  Begin
    Push := 0; Sup := 1;
  End
  Else
  Begin
    Push := 1; Sup := 0;
  End;
  QThigh[Push] := Lerp(95, -50, A); QShin[Push] := Lerp(-25, -110, A); QFoot[Push] := Lerp(0, -30, A);
  QThigh[Sup] := 100; QShin[Sup] := -15; QFoot[Sup] := 0;
  QY := Y + SL(2) - SL(2) * A Div 1024;
  { bras : un dans le dos, l'autre balance (sprint) }
  QUarm[1] := -190; QFarm[1] := 300;
  If (CurE = E_SP500) Or (SkD[I] > SpDist - 20000) Then
  Begin
    Sw := ISin(P * 512 Div 1024);
    If Push = 0 Then Sw := -Sw;
    QUarm[0] := 60 * Sw Div 1024 + 80; QFarm[0] := QUarm[0] + 60;
    If Push = 0 Then
    Begin
      QUarm[0] := -60 - 120 * ISin(P * 512 Div 1024) Div 1024; QFarm[0] := QUarm[0] - 20;
    End;
  End
  Else
  Begin
    QUarm[0] := -190; QFarm[0] := 300;
  End;
  B := 0;
  DrawSide;
  If B <> 0 Then;
End;

{ pose de face (gros plan dans les virages) }
Procedure SpPoseFront(I, X, Y, Sc : LongInt);
Var P, A, Push : LongInt;
Begin
  PoseReset;
  SuitOf(SkC[I]);
  QX := X; QY := Y; QSc := Sc; QBack := 0;
  QSki := 2; QHelm := 1; QGog := 1; QS2 := QS1;
  QTorso := 200; QHeadA := 0;
  P := MinI(1024, RkT[I] * 1024 Div MaxI(1, SpIdeal(I)));
  If P < 420 Then A := P * 1024 Div 420 Else A := 1024 - (P - 420) * 1024 Div 604;
  A := (1024 - ICos(A * 512 Div 1024)) Div 2;
  If SkLeg[I] = 2 Then Push := 1 Else Push := 0;
  QThigh[Push] := Lerp(10, 90, A); QShin[Push] := Lerp(0, 110, A);
  QThigh[1 - Push] := 20; QShin[1 - Push] := -30;
  QUarm[Push] := Lerp(20, 110, A); QFarm[Push] := Lerp(40, 70, A);
  QUarm[1 - Push] := -40; QFarm[1 - Push] := -80;
  DrawFront;
End;

{ position sur l'anneau (vue de dessus) a la distance D (cm), couloir L }
Procedure OvalPos(D, L : LongInt; Var X, Y : LongInt);
Var S, R, A : LongInt;
Begin
  S := (D Div 10) Mod 4000;            { decimetres sur le tour }
  If L = 0 Then R := 90 Else R := 106;
  If S < 1000 Then
  Begin
    X := OV_CX - OV_LS + S * (2 * OV_LS) Div 1000; Y := OV_CY + R;
  End
  Else If S < 2000 Then
  Begin
    A := 256 - (S - 1000) * 512 Div 1000;
    X := OV_CX + OV_LS + R * ICos(A) Div 1024; Y := OV_CY + R * ISin(A) Div 1024;
  End
  Else If S < 3000 Then
  Begin
    X := OV_CX + OV_LS - (S - 2000) * (2 * OV_LS) Div 1000; Y := OV_CY - R;
  End
  Else
  Begin
    A := 768 - (S - 3000) * 512 Div 1000;
    X := OV_CX - OV_LS + R * ICos(A) Div 1024; Y := OV_CY + R * ISin(A) Div 1024;
  End;
End;

{ fond de la vue de l'anneau (dans Bg) }
Procedure SpMakeOval;
Var X, Y, D, Dx, R, C, K, Px, Py : LongInt;
Begin
  ClipAll;
  RectF(0, 0, SCRW - 1, PNY - 1, Rmp(H_NAVY, 2));
  { gradins tout autour }
  Crowd(0, 2, SCRW - 1, 30, 3, 41);
  Crowd(0, 270, SCRW - 1, PNY - 2, 3, 43);
  Crowd(0, 30, 70, 270, 3, 45);
  Crowd(562, 30, SCRW - 1, 270, 3, 47);
  For Y := 30 To 270 Do
    For X := 70 To 562 Do
    Begin
      Dx := 0;
      If X < OV_CX - OV_LS Then Dx := OV_CX - OV_LS - X Else If X > OV_CX + OV_LS Then Dx := X - (OV_CX + OV_LS);
      R := ISqrt(Dx * Dx + (Y - OV_CY) * (Y - OV_CY));
      If R <= 124 Then
      Begin
        If R > 118 Then C := Rmp(H_BLUE, 4)
        Else If R > 116 Then C := C_WHITE
        Else
        Begin
          C := P_ICE + 13 + ((X + Y * 3) Div 7 + Hash(X Div 3, Y Div 3, 5) Mod 3) Mod 3;
          If (R = 98) Or (R = 114) Or (R = 82) Then C := Rmp(H_BLUE, 5);
          If R < 82 Then C := P_ICE + 15 - Ord(Bayer[(Y And 3) * 4 + (X And 3)] < 3);
        End;
        Fb[(SCRH - 1 - Y) * SCRW + X] := C;
      End
      Else If R <= 132 Then Fb[(SCRH - 1 - Y) * SCRW + X] := Rmp(H_GRAY, 2 + Ord(R < 128));
    End;
  { ligne de depart / d'arrivee, blocs }
  For D := 0 To 39 Do
  Begin
    OvalPos(D * 1000, 0, Px, Py);
    PSet(Px, Py - 8, C_OUT);
    OvalPos(D * 1000, 1, Px, Py);
    PSet(Px, Py + 8, C_OUT);
  End;
  For K := 0 To 1 Do
  Begin
    X := OV_CX - OV_LS + K * 2 * OV_LS;
    VL(X, OV_CY + 82, OV_CY + 116, Rmp(H_RED, 4));
    VL(X, OV_CY - 116, OV_CY - 82, Rmp(H_RED, 4));
  End;
  TSmallC(OV_CX, OV_CY + 60, 'LES JEUX D''HIVER', Rmp(H_BLUE, 4));
  { projecteurs }
  For K := 0 To 3 Do
  Begin
    X := 60 + K * 170;
    Disc(X, 18, 5, Rmp(H_YEL, 7));
    Circle(X, 18, 6, Rmp(H_GRAY, 2));
  End;
  FbToBg;
End;

{ un gros plan de face (vue de l'anneau) }
Procedure SpCloseUp(I, X1, Y1 : LongInt);
Var X2, Y2, Y, Cx, Cy, K : LongInt;
Begin
  X2 := X1 + 129; Y2 := Y1 + 119;
  KeyBoxBegin(X1, Y1, X2, Y2);
  SetClip(X1, Y1, X2, Y2);
  SpPoseFront(I, X1 + 65, Y1 + 72, 380);
  KeyBoxGrab(X1, Y1, X2, Y2);
  { fond : foule floue, bandeau, glace }
  For Y := Y1 To Y2 Do
  Begin
    If Y < Y1 + 46 Then HL(X1, X2, Y, P_CROWD + ((Y Div 3 + Frm Div 8) And 7))
    Else If Y < Y1 + 56 Then HL(X1, X2, Y, Rmp(H_BLUE, 4))
    Else HL(X1, X2, Y, P_ICE + 15 - (Y2 - Y) * 4 Div 64);
  End;
  For Y := Y1 To Y1 + 44 Do
    For K := 0 To 15 Do PSet(X1 + (Hash(K, Y, 3) + Frm) Mod 130, Y, Rmp(H_SKIN, 4));
  TSmallC((X1 + X2) Div 2, Y1 + 48, AdTxt[(I * 3 + 1) Mod NADS], C_WHITE);
  { lignes du couloir qui convergent }
  LineC(X1, Y2, X1 + 50, Y1 + 56, Rmp(H_BLUE, 5));
  LineC(X2, Y2, X2 - 50, Y1 + 56, Rmp(H_RED, 4));
  Ellipse(X1 + 65, Y1 + 112, 26, 4, P_ICE + 9);
  Cx := X1 + 65; Cy := Y1 + 112;
  KeyBoxPut(X1, Y1, X2, Y2, Cx, Cy, -70);
  ClipAll;
  RectO(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_OUT);
  RectO(X1 - 2, Y1 - 2, X2 + 2, Y2 + 2, C_WHITE);
  If (SkC[I] >= 0) And (SkC[I] < NComp) Then
  Begin
    RectF(X1, Y2 - 13, X2, Y2, Rmp(H_NAVY, 3));
    DrawFlag(CmCtry[SkC[I]], X1 + 3, Y2 - 11, 15, 10, 0, 0);
    TSmall(X1 + 22, Y2 - 10, Copy(CmName[SkC[I]], 1, 14), C_WHITE);
  End;
End;

Procedure SpPanel;
Var I, Y, C, Tm : LongInt; S : String;
Begin
  StdPanel(CurE, -1, False);
  PanelUp(266, PNY + 4, SCRW - 5, SCRH - 5);
  For I := 0 To 1 Do
  Begin
    If I = 0 Then Y := PNY + 46 Else Y := PNY + 8;
    If I >= SkN Then Continue;
    C := SkC[I];
    If (C >= 0) And (C < NComp) Then
    Begin
      DrawFlag(CmCtry[C], 272, Y + 2, 26, 17, 0, 0);
      TBold(304, Y, CCode[CmCtry[C]], C_TEXT);
      TSmall(304, Y + 17, Copy(CmName[C], 1, 12), C_DGRAY);
    End;
    If SkFin[I] <> 0 Then Tm := SkTime[I] Else If EvPhase >= 1 Then Tm := EvT * 4 Else Tm := 0;
    If SkDQ[I] <> 0 Then S := '  DISQ.' Else S := TimeStr(Tm);
    Lcd(394, Y, 488, Y + 18, S);
    TSmall(394, Y + 23, IStr(MinI(SkD[I], SpDist) Div 100) + ' m  ' + IStr(SkV[I] * 36 Div 1000) + ' km/h', C_TEXT);
    If SkHum[I] <> 0 Then RhythmGauge(496, Y + 1, 124, I, SpIdeal(I))
    Else TSmall(500, Y + 3, 'ordinateur', C_DGRAY);
    If CurE = E_SP1500 Then
    Begin
      TSmall(496, Y + 23, 'Forces', C_TEXT);
      Gauge(540, Y + 21, 80, SkE[I], 1000, Rmp(H_ORANGE, 5));
    End
    Else If SkHum[I] <> 0 Then
    Begin
      If I = 0 Then TSmall(496, Y + 23, 'Gauche / Droite', C_DGRAY) Else TSmall(496, Y + 23, 'Q (A) / D', C_DGRAY);
    End;
  End;
End;

Procedure SpDraw;
Var I, Y0, Ofs, Fx, Px, Py, X, Sx, Lead, K : LongInt;
Begin
  ClipAll;
  If SkTileOk = 0 Then
  Begin
    SpMakeTile;
    EvBgK := 0;
  End;
  If SpView = 0 Then
  Begin
    For I := 0 To 1 Do
    Begin
      If I = 0 Then Y0 := SK_TH + 4 Else Y0 := 0;
      Sx := 240;
      If I < SkN Then Ofs := SkD[I] * SK_PXM Div 100 Else Ofs := SkD[0] * SK_PXM Div 100;
      SpTile(Y0, Ofs);
      SetClip(0, Y0, SCRW - 1, Y0 + SK_TH - 1);
      { ligne d'arrivee (damier) et marques des 100 m }
      Fx := Sx + (SpDist - SkD[MinI(I, SkN - 1)]) * SK_PXM Div 100;
      If (Fx > -20) And (Fx < SCRW + 20) Then
      Begin
        For K := 0 To 11 Do
        Begin
          RectF(Fx - 4 + (K And 1) * 4, Y0 + 100 + K * 4, Fx - 1 + (K And 1) * 4, Y0 + 103 + K * 4, C_OUT);
          RectF(Fx - (K And 1) * 4, Y0 + 100 + K * 4, Fx + 3 - (K And 1) * 4, Y0 + 103 + K * 4, C_WHITE);
        End;
        RectF(Fx - 2, Y0 + 30, Fx + 2, Y0 + 99, Rmp(H_GRAY, 5));
        RectF(Fx - 30, Y0 + 26, Fx + 30, Y0 + 40, Rmp(H_RED, 4));
        TSmallC(Fx, Y0 + 30, 'ARRIVEE', C_WHITE);
      End;
      For K := 1 To SpDist Div 10000 Do
      Begin
        X := Sx + (K * 10000 - SkD[MinI(I, SkN - 1)]) * SK_PXM Div 100;
        If (X > -40) And (X < SCRW + 40) And (K * 10000 < SpDist) Then
        Begin
          RectF(X - 14, Y0 + 102, X + 14, Y0 + 111, C_WHITE);
          RectO(X - 14, Y0 + 102, X + 14, Y0 + 111, Rmp(H_BLUE, 4));
          TSmallC(X, Y0 + 104, IStr(K * 100), Rmp(H_BLUE, 4));
        End;
      End;
      If I < SkN Then
      Begin
        { reflet sur la glace, ombre, patineur }
        SetClip(0, Y0 + 82, SCRW - 1, Y0 + SK_TH - 1);
        DMode := 1; ReflY := Y0 + 131;
        SpPoseSide(I, Sx, Y0 + 106, 560);
        DMode := 0;
        SetClip(0, Y0, SCRW - 1, Y0 + SK_TH - 1);
        Shadow(Sx + 6, Y0 + 132, 36, 4);
        SpPoseSide(I, Sx, Y0 + 106, 560);
        { ecart avec l'autre patineur }
        If SkN = 2 Then
        Begin
          Lead := SkD[I] - SkD[1 - I];
          If (EvPhase = 1) And (SkFin[I] = 0) Then
          Begin
            If Lead >= 0 Then TSmall(8, Y0 + 86, '+' + IStr(Lead Div 100) + ',' + IStr((Lead Mod 100) Div 10) + ' m', Rmp(H_GREEN, 3))
            Else TSmall(8, Y0 + 86, '-' + IStr(-Lead Div 100) + ',' + IStr((-Lead Mod 100) Div 10) + ' m', Rmp(H_RED, 3));
          End;
        End;
      End;
      ClipAll;
    End;
    RectF(0, SK_TH, SCRW - 1, SK_TH + 3, C_OUT);
    HL(0, SCRW - 1, SK_TH + 1, Rmp(H_GRAY, 4));
  End
  Else
  Begin
    If EvBgK <> 11 Then
    Begin
      SpMakeOval;
      EvBgK := 11;
    End;
    BgToFb;
    For I := 0 To SkN - 1 Do
    Begin
      OvalPos(SkD[I], I, Px, Py);
      SuitOf(SkC[I]);
      Disc(Px, Py, 5, C_OUT);
      Disc(Px, Py, 4, Rmp(QS1, 5));
      PSet(Px - 1, Py - 2, Rmp(QS1, 7));
    End;
    { meneur fictif (pacer) : rythme du record }
    If EvPhase = 1 Then
    Begin
      OvalPos(MinI(SpDist, EvT * 4 * (SpDist Div 100) Div MaxI(1, RecVal[CurE])), 0, Px, Py);
      Disc(Px, Py, 3, C_WHITE);
      Circle(Px, Py, 4, Rmp(H_GRAY, 2));
    End;
    SpCloseUp(0, 180, 92);
    If SkN > 1 Then SpCloseUp(1, 322, 92);
    TSmall(10, PNY - 10, 'Point blanc : rythme du record', C_WHITE);
  End;
  ClipAll;
  SpPanel;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuve 3 : saut a ski, grand tremplin (K 120)                        }
{ ==================================================================== }

{ Le profil du tremplin est calcule en metres : piste d'elan de 95 m
  (35 degres, puis courbe jusqu'a la table a 11 degres), table en (0, 0),
  piste de reception (bosse, 36 degres, puis replat). En vol :
  portance et trainee proportionnelles au carre de la vitesse,
  portance reduite quand l'assiette (B) s'eloigne du centre :
  f = 1 - 0,6 B^2. L'impulsion ajoute jusqu'a 4 m/s vers le haut selon
  le moment de l'appui (ideal : dans le dernier metre et demi de la
  table). Distance mesuree le long de la piste ; points :
  60 + 1,8 par metre au-dela de K ; style : huit juges (sur 20), la note
  la plus haute et la plus basse ecartees, somme des six autres / 2. }

Const
  JP_PX = 45;                      { points par 10 m }
  JP_NH = 440;                     { profil : un point par 0,5 m }
  JP_NI = 192;

Var
  JpHY, JpHA : Array[0..JP_NH] Of LongInt;      { cm sous la table, cm le long de la piste }
  JpIX, JpIY : Array[0..JP_NI] Of LongInt;      { piste d'elan (cm) }
  JpOk : LongInt;
  JX, JY, JVX, JVY, JS, JV, JB, JBv, JWind, JErr : Real;
  JpQ, JpDist, JpPts, JpStyle, JpLand, JpEnd, JpNote, JpShow, JpCamX, JpCamY, JpTele, JpAiT, JpSpray : LongInt;
  JpFlT, JpAng : LongInt;

Function JpAngle(X : Real) : Real;
Begin
  If X < 0 Then JpAngle := 10
  Else If X < 12 Then JpAngle := 10 + 20 * X / 12
  Else If X < 32 Then JpAngle := 30 + 6 * (X - 12) / 20
  Else If X < 112 Then JpAngle := 36
  Else If X < 165 Then JpAngle := 36 * (1 - (X - 112) / 53)
  Else JpAngle := 0;
End;

Procedure JpBuild;
Var I : LongInt; X, Y, A, Ar, S : Real;
Begin
  If JpOk <> 0 Then Exit;
  Y := 300; A := 0;
  JpHY[0] := 300; JpHA[0] := 0;
  For I := 1 To JP_NH Do
  Begin
    X := I * 0.5 - 0.25;
    Ar := JpAngle(X) * 3.14159265 / 180;
    Y := Y + 50 * Sin(Ar) / Cos(Ar);
    A := A + 50 / Cos(Ar);
    JpHY[I] := Trunc(Y); JpHA[I] := Trunc(A);
  End;
  { piste d'elan, de la table vers le haut }
  X := 0; Y := 0;
  JpIX[0] := 0; JpIY[0] := 0;
  For I := 1 To JP_NI Do
  Begin
    S := I * 0.5;
    If S < 20 Then A := 11 + 24 * S / 20 Else A := 35;
    Ar := A * 3.14159265 / 180;
    X := X - 50 * Cos(Ar); Y := Y - 50 * Sin(Ar);
    JpIX[I] := Trunc(X); JpIY[I] := Trunc(Y);
  End;
  JpOk := 1;
End;

{ hauteur du sol (cm, vers le bas) a l'abscisse X (cm) }
Function JpGround(X : LongInt) : LongInt; Register;
Var I, F : LongInt;
Begin
  If X < 0 Then
  Begin
    { terrain sous la piste d'elan }
    JpGround := 300 + X * 55 Div 100;
    Exit;
  End;
  I := X Div 50;
  If I >= JP_NH Then
  Begin
    JpGround := JpHY[JP_NH];
    Exit;
  End;
  F := X Mod 50;
  JpGround := JpHY[I] + (JpHY[I + 1] - JpHY[I]) * F Div 50;
End;

Function JpArc(X : LongInt) : LongInt; Register;
Var I : LongInt;
Begin
  I := X Div 50;
  If I < 0 Then I := 0;
  If I > JP_NH Then I := JP_NH;
  JpArc := JpHA[I];
End;

{ position sur la piste d'elan a S (m) avant la table }
Procedure JpInPos(S : Real; Var X, Y : LongInt);
Var I, F : LongInt;
Begin
  I := Trunc(S * 2);
  If I < 0 Then I := 0;
  If I >= JP_NI Then I := JP_NI - 1;
  F := Trunc((S * 2 - I) * 100);
  X := JpIX[I] + (JpIX[I + 1] - JpIX[I]) * F Div 100;
  Y := JpIY[I] + (JpIY[I + 1] - JpIY[I]) * F Div 100;
End;

Procedure JpInit;
Begin
  JpBuild;
  JS := 95; JV := 0; JX := 0; JY := 0; JVX := 0; JVY := 0; JB := 0; JBv := 0; JErr := 0;
  JWind := (VRnd(41) - 20) / 10;
  JpQ := -1; JpDist := 0; JpPts := 0; JpStyle := 0; JpLand := 0; JpEnd := 0; JpNote := 0; JpShow := 0;
  JpTele := 0; JpAiT := 20 + VRnd(20); JpSpray := 0; JpFlT := 0;
  JpCamX := -95 * JP_PX Div 10 - 200; JpCamY := -60 * JP_PX Div 10;
  EvPhase := 0; EvPhT := 0;
  JudgesPick(-1);
  If (CurC >= 0) And (CurC < NComp) Then JudgesPick(CmCtry[CurC]);
  If (Demo = 0) And (Headless = 0) Then SetMsg('Espace : s'''#130'lancer');
End;

Function JpAiSk : LongInt;
Begin
  If EvAi Then JpAiSk := AiSkill Else JpAiSk := 0;
End;

{ fin du saut : notes et points }
Procedure JpScore;
Var Base, D : LongInt;
Begin
  D := JpArc(Trunc(JX * 100));
  D := (D + 25) Div 50 * 50;                   { au demi-metre }
  JpDist := D;
  Base := 190;
  If JpQ < 70 Then Base := Base - (70 - JpQ) * 3 Div 10;
  Base := Base - Trunc(JErr * 40);
  Case JpLand Of
    1 : ;                                       { telemark }
    2 : Base := Base - 25;                      { deux pieds }
    3 : Base := Base - 15;                      { trop tot }
    4 : Base := 85;                             { chute }
  End;
  If Base < 40 Then Base := 40;
  JpStyle := JudgesScore(Base, 6) Div 2;        { x 10, sur 600 }
  JpPts := 600 + (D - 12000) * 18 Div 100 + JpStyle;
  If JpPts < 0 Then JpPts := 0;
End;

Procedure JpStep;
Var A, V, Ux, Uy, F, L, Dr, Ax, Ay, H, Sk : Real; G, Xc, Yc : LongInt;
Begin
  Inc(EvPhT);
  Sk := JpAiSk;
  Case EvPhase Of
    0 :
      Begin
        { sur la barre de depart }
        If EvAi Then
        Begin
          If EvPhT > JpAiT Then IF_ := 1;
        End;
        If (IF_ > 0) And (EvPhT > 5) Then
        Begin
          EvPhase := 1; EvPhT := 0;
          JV := 0.5;
          PlaySnd(SN_SWISH);
        End;
      End;
    1 :
      Begin
        { piste d'elan }
        If JS < 20 Then A := 11 + 24 * JS / 20 Else A := 35;
        A := A * 3.14159265 / 180;
        JV := JV + (9.81 * Sin(A) - 0.35 - 0.0045 * JV * JV) * 0.04;
        JS := JS - JV * 0.04;
        If EvAi Then
        Begin
          { l'ordinateur appuie pres du bout de la table, avec une erreur selon son niveau }
          If (JpQ < 0) And (JS < 1.4 + (100 - Sk) / 100 * (VRnd(90) - 25) / 5) Then IF_ := 1;
        End;
        If (IF_ > 0) And (JpQ < 0) Then
        Begin
          If JS > 6 Then JpQ := 15
          Else If JS > 1.5 Then JpQ := 100 - Trunc((JS - 1.5) / 4.5 * 80)
          Else JpQ := 100;
          If (Headless = 0) And (Demo = 0) Then
          Begin
            If JpQ >= 90 Then SetMsg('Impulsion parfaite !')
            Else If JpQ < 50 Then SetMsg('Trop t'#147't !');
          End;
        End;
        If JS <= 0 Then
        Begin
          If JpQ < 0 Then
          Begin
            JpQ := 10;
            If (Headless = 0) And (Demo = 0) Then SetMsg('Trop tard !');
          End;
          JX := 0; JY := 0;
          JVX := JV * Cos(11 * 3.14159265 / 180);
          JVY := JV * Sin(11 * 3.14159265 / 180) - 4.0 * JpQ / 100;
          JB := 0; JBv := (VRnd(21) - 10) / 1000;
          EvPhase := 2; EvPhT := 0;
          PlaySnd(SN_WIND);
        End;
      End;
    2 :
      Begin
        { vol }
        Inc(JpFlT);
        V := Sqrt(JVX * JVX + JVY * JVY);
        If V < 1 Then V := 1;
        Ux := JVX / V; Uy := JVY / V;
        F := 1 - 0.6 * JB * JB;
        If F < 0.2 Then F := 0.2;
        L := 0.0031 * F * V * V * (1 + JWind * 0.02);
        Dr := 0.0013 * (1 + 0.5 * JB * JB) * V * V;
        Ax := -Dr * Ux + L * Uy;
        Ay := 9.81 - Dr * Uy - L * Ux;
        JVX := JVX + Ax * 0.04; JVY := JVY + Ay * 0.04;
        JX := JX + JVX * 0.04; JY := JY + JVY * 0.04;
        { assiette instable }
        JBv := JBv * 0.96 + JB * 0.010 + (VRnd(9) - 4) / 1000;
        If EvAi Then
        Begin
          If JB > 0.10 + (100 - Sk) / 250 Then IL := 1;
          If JB < -0.10 - (100 - Sk) / 250 Then IR := 1;
        End;
        If IL > 0 Then JBv := JBv - 0.030;
        If IR > 0 Then JBv := JBv + 0.030;
        JB := JB + JBv;
        If JB > 1.2 Then JB := 1.2;
        If JB < -1.2 Then JB := -1.2;
        JErr := JErr + Abs(JB) / 110;
        If JErr > 2 Then JErr := 2;
        G := JpGround(Trunc(JX * 100));
        H := (G - JY * 100) / 100;
        { reception : Bas juste avant le contact }
        If EvAi And (JpTele = 0) And (H < 1.2 + (100 - Sk) / 40) Then ID := 1;
        If (ID > 0) And (JpTele = 0) Then
        Begin
          If H > 4 Then JpTele := 2 Else JpTele := 1;
        End;
        If H <= 0 Then
        Begin
          JY := G / 100;
          If Abs(JB) > 0.85 Then JpLand := 4
          Else If JpTele = 1 Then JpLand := 1
          Else If JpTele = 2 Then JpLand := 3
          Else JpLand := 2;
          JpScore;
          If JpLand = 4 Then
          Begin
            PlaySnd(SN_FALL);
            If (Headless = 0) Then SetBig('CHUTE', C_RED, 50);
          End
          Else
          Begin
            PlaySnd(SN_LAND);
            If (Headless = 0) And (JpLand = 1) Then SetMsg('T'#130'l'#130'mark !');
          End;
          JpSpray := 12;
          EvPhase := 3; EvPhT := 0;
          JV := Sqrt(JVX * JVX + JVY * JVY) * 0.75;
        End;
      End;
    3 :
      Begin
        { piste de degagement : on glisse le long du profil }
        JV := JV - 0.04 * (1.5 + JV * 0.06) + 0.04 * 9.81 * Sin(JpAngle(JX) * 3.14159265 / 180) * 0.8;
        If JX > 160 Then JV := JV - 0.04 * (4 + JV * 0.15);
        If JV < 0 Then JV := 0;
        A := JpAngle(JX) * 3.14159265 / 180;
        JX := JX + JV * Cos(A) * 0.04;
        JY := JpGround(Trunc(JX * 100)) / 100;
        If JpSpray > 0 Then Dec(JpSpray);
        If (EvPhT = 30) And (JpLand <> 4) Then PlaySnd(SN_CHEER);
        If (JV < 0.3) Or (EvPhT > 150) Or (Headless <> 0) Then
        Begin
          EvPhase := 4; EvPhT := 0;
        End;
      End;
    4 :
      Begin
        { notes des juges, une a une }
        If Headless <> 0 Then EvPhT := 200;
        If (EvPhT Mod 10 = 0) And (JpShow < JgN) Then
        Begin
          Inc(JpShow);
          PlaySnd(SN_BEEP);
        End;
        If (JpShow >= JgN) And (JpNote = 0) And (EvPhT > JgN * 10 + 8) Then
        Begin
          JpNote := 1;
          PlaySnd(SN_BEEP2);
        End;
        If EvPhT > JgN * 10 + 50 Then
        Begin
          JpEnd := 1;
          If CurE = E_JUMP Then
          Begin
            EvVal := JpPts; EvValX := JpDist; EvOk := 1;
            EvDone := 1;
          End;
        End;
      End;
  End;
  If Xc = Yc Then;
End;

{ ---- dessin ---- }

Function JpSX(X : LongInt) : LongInt; Register;     { X en cm -> ecran }
Begin
  JpSX := X * JP_PX Div 1000 - JpCamX;
End;

Function JpSY(Y : LongInt) : LongInt; Register;
Begin
  JpSY := Y * JP_PX Div 1000 - JpCamY;
End;

Procedure JpMakeBg;
Var Y : LongInt;
Begin
  SkyDay(0);
  ClipAll;
  VGrad(0, 0, SCRW - 1, 230, P_SKY, P_SKY + 31);
  Cloud(120, 50, 130, 3); Cloud(470, 80, 100, 4); Cloud(300, 30, 80, 5);
  Mountains(0, SCRW - 1, 250, 150, 21, 0, 1);
  Mountains(0, SCRW - 1, 280, 110, 24, 0, 0);
  ForestBand(0, SCRW - 1, 270, 300, 7, 1);
  For Y := 300 To SCRH - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 12);
  FbToBg;
End;

{ fond decale verticalement (parallaxe) }
Procedure JpBgCopy(Off : LongInt);
Var Y, Sy : LongInt;
Begin
  For Y := 0 To PNY - 1 Do
  Begin
    Sy := Y + Off;
    If Sy < 0 Then Sy := 0;
    If Sy > SCRH - 1 Then Sy := SCRH - 1;
    Move(Bg[(SCRH - 1 - Sy) * SCRW], Fb[(SCRH - 1 - Y) * SCRW], SCRW);
  End;
End;

{ pose du sauteur selon la phase }
Procedure JpPose(Sx, Sy : LongInt);
Var Va, T, K : LongInt;
Begin
  PoseReset;
  SuitOf(CurC);
  QX := Sx; QY := Sy; QDir := 1; QSc := 230; QSki := 1; QHelm := 1; QGog := 1;
  QHelmH := QS2;
  Case EvPhase Of
    0 :
      Begin
        { assis sur la barre }
        QTorso := 40; QThigh[0] := 230; QThigh[1] := 220; QShin[0] := 30; QShin[1] := 20;
        QFoot[0] := 120; QFoot[1] := 120;
        QUarm[0] := 120; QFarm[0] := 220; QUarm[1] := 100; QFarm[1] := 200;
      End;
    1 :
      Begin
        { position de recherche de vitesse (pose a plat, tournee de la pente T :
          angles vers le bas - T, angles vers le haut + T) }
        If JS < 20 Then T := Trunc((11 + 24 * JS / 20) * 1024 / 360) Else T := 100;
        QTorso := 228 + T; QHeadA := -150;
        QThigh[0] := 225 - T; QThigh[1] := 218 - T; QShin[0] := -45 - T; QShin[1] := -50 - T;
        QFoot[0] := -T; QFoot[1] := -T;
        QUarm[0] := -215 - T; QFarm[0] := -230 - T; QUarm[1] := -205 - T; QFarm[1] := -220 - T;
        QY := Sy - 3;
        If (JpQ >= 0) And (JS < 3) Then
        Begin
          { impulsion : on se deplie }
          QTorso := 150 + T; QThigh[0] := 90 - T; QThigh[1] := 85 - T; QShin[0] := -20 - T; QShin[1] := -25 - T;
          QY := Sy - 8;
        End;
      End;
    2 :
      Begin
        { style en V : corps presque parallele aux skis }
        Va := IAtan(Trunc(JVX * 100), Trunc(JVY * 100));
        If Va > 512 Then Va := Va - 1024;
        T := Trunc(JB * 70);
        QTorso := 256 + Va - 45 + T; QHeadA := -60;
        QThigh[0] := -QTorso; QThigh[1] := -QTorso - 6; QShin[0] := -QTorso; QShin[1] := -QTorso - 8;
        QFoot[0] := 35 - Va + T Div 2; QFoot[1] := 60 - Va + T Div 2;
        QUarm[0] := -QTorso + 25; QFarm[0] := -QTorso + 35;
        QUarm[1] := -QTorso + 45; QFarm[1] := -QTorso + 55;
        If JpTele <> 0 Then
        Begin
          QTorso := 60; QThigh[0] := 90; QShin[0] := -10; QThigh[1] := -40; QShin[1] := -150;
          QFoot[0] := -Va Div 2; QFoot[1] := -Va Div 2;
          QUarm[0] := 200; QFarm[0] := 230; QUarm[1] := -200; QFarm[1] := -230;
        End;
      End;
    3, 4 :
      Begin
        T := Trunc(JpAngle(JX) * 1024 / 360);
        If JpLand = 4 Then
        Begin
          { chute : roule dans la neige }
          K := EvPhT * 60;
          If EvPhT > 25 Then K := 1500 + EvPhT * 2;
          QTorso := 300 + K; QThigh[0] := K - 200; QThigh[1] := K - 180; QShin[0] := K - 160; QShin[1] := K - 120;
          QUarm[0] := K + 100; QUarm[1] := K + 300; QFarm[0] := K + 150; QFarm[1] := K + 350;
          QFoot[0] := K; QFoot[1] := K + 60;
          QY := Sy - 4;
          If EvPhT > 25 Then
          Begin
            QTorso := 240; QThigh[0] := -250; QThigh[1] := -240; QShin[0] := -260; QShin[1] := -250;
            QUarm[0] := 200; QUarm[1] := 220; QFarm[0] := 260; QFarm[1] := 300; QFoot[0] := -T; QFoot[1] := 40 - T;
            QY := Sy - 4;
          End;
        End
        Else If (EvPhase = 3) And (EvPhT < 20) And (JpLand = 1) Then
        Begin
          QTorso := 40 + T; QThigh[0] := 90 - T; QShin[0] := -10 - T; QThigh[1] := -40 - T; QShin[1] := -150 - T;
          QFoot[0] := -T; QFoot[1] := -T;
          QUarm[0] := 200; QFarm[0] := 230; QUarm[1] := -200; QFarm[1] := -230;
        End
        Else
        Begin
          { glisse, puis leve les bras }
          QTorso := 20 + T Div 2; QThigh[0] := 40 - T; QThigh[1] := 30 - T; QShin[0] := -20 - T; QShin[1] := -25 - T;
          QFoot[0] := -T; QFoot[1] := -T;
          If (EvPhase = 4) Or (EvPhT > 30) Then
          Begin
            QUarm[0] := 470 + ISin(Frm * 40) Div 30; QFarm[0] := 480; QUarm[1] := 440; QFarm[1] := 460;
          End
          Else
          Begin
            QUarm[0] := 60; QFarm[0] := 80; QUarm[1] := 40; QFarm[1] := 70;
          End;
        End;
      End;
  End;
  DrawSide;
End;

{ structure de la piste d'elan (charpente metallique) }
Procedure JpInrun;
Var I, X1, Y1, X2, Y2, Gy, K : LongInt;
Begin
  { poteaux de la charpente }
  I := 8;
  While I < JP_NI Do
  Begin
    X1 := JpSX(JpIX[I]); Y1 := JpSY(JpIY[I]);
    Gy := JpSY(JpGround(JpIX[I]));
    If (X1 > -10) And (X1 < SCRW + 10) And (Gy > Y1) Then
    Begin
      VL(X1, Y1 + 3, Gy, Rmp(H_GRAY, 2));
      VL(X1 + 1, Y1 + 3, Gy, Rmp(H_GRAY, 4));
      If I + 16 < JP_NI Then
      Begin
        X2 := JpSX(JpIX[I + 16]);
        LineC(X1, Gy - (Gy - Y1) Div 2, X2, JpSY(JpIY[I + 16]) + 4, Rmp(H_GRAY, 3));
      End;
    End;
    I := I + 16;
  End;
  { la piste : bande epaisse avec rails de glace }
  For I := 0 To JP_NI - 1 Do
  Begin
    X1 := JpSX(JpIX[I]); Y1 := JpSY(JpIY[I]);
    X2 := JpSX(JpIX[I + 1]); Y2 := JpSY(JpIY[I + 1]);
    If (MaxI(X1, X2) < -5) Or (MinI(X1, X2) > SCRW + 5) Then Continue;
    For K := 0 To 5 Do LineC(X1, Y1 + K, X2, Y2 + K, Rmp(H_BROWN, 3 + Ord(K < 2)));
    LineC(X1, Y1, X2, Y2, C_WHITE);
    LineC(X1, Y1 - 1, X2, Y2 - 1, P_ICE + 10);
    LineC(X1, Y1 - 3, X2, Y2 - 3, Rmp(H_GRAY, 5));
  End;
  { tour de depart et barre }
  X1 := JpSX(JpIX[JP_NI - 2]); Y1 := JpSY(JpIY[JP_NI - 2]);
  RectF(X1 - 30, Y1 - 40, X1 + 2, Y1 + 2, Rmp(H_GRAY, 3));
  RectF(X1 - 34, Y1 - 46, X1 + 6, Y1 - 40, Rmp(H_RED, 4));
  RectF(X1 - 24, Y1 - 34, X1 - 14, Y1 - 24, Rmp(H_CYAN, 6));
  VL(X1 + 4, Y1 - 60, Y1 - 46, Rmp(H_GRAY, 2));
  DrawFlag(0, X1 + 5, Y1 - 60, 16, 10, 2, Frm);
End;

Procedure JpWorld;
Var X, Wx, Gy, Ft, Y, C, K, Sx, Sy, D, Tx, Hy : LongInt;
Begin
  { foret derriere la piste de reception (colonnes) }
  For X := 0 To SCRW - 1 Do
  Begin
    Wx := (X + JpCamX) * 1000 Div JP_PX;
    Gy := JpSY(JpGround(Wx));
    Ft := Gy - 26 - VNoise(Wx Div 10, 30, 4) * 30 Div 1024 - (Hash(Wx Div 60, 0, 5) And 7);
    If Wx > 17500 Then Ft := Gy - 6;
    For Y := MaxI(Ft, 0) To MinI(Gy - 1, PNY - 1) Do
    Begin
      If Y - Ft < 3 Then C := Rmp(H_PINE, 4) Else C := Rmp(H_PINE, 2 + Ord(Bayer[(Y And 3) * 4 + (X And 3)] > 9));
      If ((Hash(Wx Div 25, Y, 3) And 15) = 0) Then C := P_SNOW + 12;
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
  End;
  { sapins isoles devant la foret }
  For K := -40 To 50 Do
  Begin
    Wx := K * 470 + (Hash(K, 0, 9) Mod 300);
    Sx := JpSX(Wx);
    If (Sx < -30) Or (Sx > SCRW + 30) Then Continue;
    Sy := JpSY(JpGround(Wx)) - 2;
    SprDraw(SP_PINE + (K And 1), Sx, Sy, 150 + (Hash(K, 1, 9) And 63), 0);
  End;
  { tour des juges a cote de la piste }
  Wx := 9200;
  Sx := JpSX(Wx); Sy := JpSY(JpGround(Wx)) - 10;
  If (Sx > -80) And (Sx < SCRW + 80) Then
  Begin
    RectF(Sx - 4, Sy - 70, Sx + 34, Sy, Rmp(H_GRAY, 5));
    RectF(Sx - 8, Sy - 76, Sx + 38, Sy - 70, Rmp(H_RED, 3));
    For K := 0 To 3 Do
    Begin
      RectF(Sx - 1, Sy - 66 + K * 15, Sx + 31, Sy - 58 + K * 15, Rmp(H_CYAN, 6));
      For D := 0 To 3 Do Disc(Sx + 3 + D * 8, Sy - 61 + K * 15, 2, Rmp(H_NAVY, 3));
    End;
    TSmallC(Sx + 15, Sy - 75, 'JUGES', C_WHITE);
  End;
  { la piste de reception }
  For X := 0 To SCRW - 1 Do
  Begin
    Wx := (X + JpCamX) * 1000 Div JP_PX;
    Gy := JpSY(JpGround(Wx));
    If Gy >= PNY Then Continue;
    For Y := MaxI(Gy, 0) To PNY - 1 Do
    Begin
      D := Y - Gy;
      If D < 2 Then C := C_WHITE
      Else If D < 6 Then C := P_SNOW + 14
      Else C := P_SNOW + 13 - MinI(5, D Div 14) + Ord(Bayer[(Y And 3) * 4 + (X And 3)] > 11);
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
    { sillons des skis }
    If (Wx > 0) And (Gy + 3 < PNY) And (Gy + 3 >= 0) Then Fb[(SCRH - 1 - (Gy + 3)) * SCRW + X] := P_SNOW + 9;
  End;
  { lignes de distance (tous les 10 m), point K en rouge }
  For K := 6 To 15 Do
  Begin
    { abscisse de l'arc K x 10 m }
    Tx := 0;
    While (Tx < JP_NH) And (JpHA[Tx] < K * 1000) Do Inc(Tx);
    Wx := Tx * 50;
    Sx := JpSX(Wx); Hy := JpSY(JpHY[Tx]);
    If (Sx < -20) Or (Sx > SCRW + 20) Then Continue;
    If K = 12 Then C := Rmp(H_RED, 4) Else If K = 14 Then C := Rmp(H_GREEN, 4) Else C := Rmp(H_BLUE, 4);
    For D := 0 To 3 Do HL(Sx - 8, Sx + 8, Hy + 4 + D * 3, C);
    RectF(Sx - 12, Hy - 18, Sx + 12, Hy - 8, C);
    TSmallC(Sx, Hy - 16, IStr(K * 10), C_WHITE);
    If K = 12 Then TSmallC(Sx, Hy + 18, 'K', Rmp(H_RED, 4));
  End;
  { degagement : publicites, foule, drapeaux }
  Wx := 17000;
  Gy := JpSY(JpHY[JP_NH]);
  Sx := JpSX(Wx);
  If Sx < SCRW Then
  Begin
    For K := 0 To 6 Do
    Begin
      X := Sx + 40 + K * 70;
      SprDraw(SP_FANS + (K And 1) * 9, X, Gy - 14, 256, 0);
    End;
    For K := 0 To 8 Do AdBoard(Sx + K * 60, Gy - 14, Sx + K * 60 + 58, Gy - 4, K);
    For K := 0 To 4 Do
      If (CurC >= 0) And (CurC < NComp) Then FlagPole(Sx + 30 + K * 90, Gy - 40, 30, (CmCtry[CurC] + K * 3) Mod NCTRY, 18, 12, Frm + K * 9);
  End;
  JpInrun;
End;

Procedure JpPanel;
Var V : LongInt;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  If EvPhase = 1 Then V := Trunc(JV * 36) Else If EvPhase = 2 Then V := Trunc(Sqrt(JVX * JVX + JVY * JVY) * 36)
  Else V := Trunc(JV * 36);
  LcdBox(442, PNY + 6, 84, 'VITESSE km/h', IStr(V Div 10) + ',' + IStr(V Mod 10));
  If EvPhase >= 2 Then
  Begin
    If EvPhase = 2 Then LcdBox(534, PNY + 6, 88, 'DISTANCE', Dec1(JpArc(Trunc(JX * 100)) Div 10) + ' m')
    Else LcdBox(534, PNY + 6, 88, 'DISTANCE', Dec1(JpDist Div 10) + ' m');
  End
  Else LcdBox(534, PNY + 6, 88, 'DISTANCE', '---');
  If JpNote <> 0 Then LcdBox(442, PNY + 40, 180, 'POINTS', Dec1(JpPts))
  Else
  Begin
    TSmall(442, PNY + 42, 'Vent : ' + Dec1(Trunc(JWind * 10)) + ' m/s', C_TEXT);
    If JWind >= 0 Then TSmall(442, PNY + 52, '(de face : porte)', C_DGRAY) Else TSmall(442, PNY + 52, '(de dos)', C_DGRAY);
    { manche a air }
    VL(600, PNY + 40, PNY + 74, Rmp(H_GRAY, 2));
    V := Trunc(JWind * 4);
    TriF(600, PNY + 40, 600, PNY + 50, 600 - 20 - V, PNY + 45 + 2, Rmp(H_ORANGE, 5));
  End;
End;

Procedure JpDraw;
Var Tx, Ty, Wx, Wy, K, Sx, Sy, Cx, Cy : LongInt;
Begin
  ClipAll;
  If EvBgK <> 12 Then
  Begin
    JpMakeBg;
    EvBgK := 12;
  End;
  { camera : suit le sauteur }
  If EvPhase <= 1 Then JpInPos(JS, Wx, Wy)
  Else
  Begin
    Wx := Trunc(JX * 100); Wy := Trunc(JY * 100);
  End;
  Tx := Wx * JP_PX Div 1000 - 250; Ty := Wy * JP_PX Div 1000 - 150;
  If EvPhase >= 3 Then
  Begin
    Tx := Wx * JP_PX Div 1000 - 300; Ty := Wy * JP_PX Div 1000 - 235;
  End;
  If EvStepN <= 1 Then
  Begin
    JpCamX := Tx; JpCamY := Ty;
  End;
  JpCamX := JpCamX + (Tx - JpCamX) Div 3;
  JpCamY := JpCamY + (Ty - JpCamY) Div 3;
  K := JpCamY Div 6 + 60;
  JpBgCopy(Clamp(K, 0, 84));
  SetClip(0, 0, SCRW - 1, PNY - 1);
  JpWorld;
  { le sauteur, son ombre en vol }
  Sx := JpSX(Wx); Sy := JpSY(Wy);
  If EvPhase = 2 Then
  Begin
    Cy := JpSY(JpGround(Wx));
    If Cy < PNY Then Shadow(Sx, Cy + 1, 12, 2);
  End;
  If EvPhase <= 1 Then JpPose(Sx, Sy - 10) Else JpPose(Sx, Sy - 9);
  If JpSpray > 0 Then
    For K := 0 To 25 Do
    Begin
      Cx := Sx - Hash(K, EvPhT, 3) Mod 30;
      Cy := Sy - Hash(K, EvPhT, 4) Mod (JpSpray * 2 + 2);
      PSet(Cx, Cy, C_WHITE);
    End;
  ClipAll;
  { balance pendant le vol }
  If (EvPhase = 2) And (JpTele = 0) Then
  Begin
    RectDark(SCRW Div 2 - 84, 40, SCRW Div 2 + 84, 64);
    TSmallC(SCRW Div 2, 42, 'ASSIETTE (Gauche / Droite)', C_WHITE);
    RectF(SCRW Div 2 - 70, 52, SCRW Div 2 + 70, 60, C_LCD);
    RectF(SCRW Div 2 - 14, 52, SCRW Div 2 + 14, 60, Rmp(H_GREEN, 3));
    K := Clamp(Trunc(JB * 70), -70, 70);
    RectF(SCRW Div 2 + K - 2, 50, SCRW Div 2 + K + 2, 62, C_YEL);
  End;
  If EvPhase = 4 Then
  Begin
    If JpNote <> 0 Then JudgesDraw(16, 8, JpShow, Dec1(JpPts), 'Distance : ' + Dec1(JpDist Div 10) + ' m   Style : ' + Dec1(JpStyle))
    Else JudgesDraw(16, 8, JpShow, '', 'Distance : ' + Dec1(JpDist Div 10) + ' m');
  End;
  If (EvPhase = 0) And (EvAi = False) And ((Frm Div 12) Mod 2 = 0) Then TTextCS(SCRW Div 2, 120, 'ESPACE : partir', C_YEL);
  JpPanel;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuves 4 et 10 : biathlon et combine nordique                       }
{ ==================================================================== }

{ Le parcours est une suite d'ecrans de 80 m, chacun avec son decor :
  stade, foret, montee raide, pont sur la riviere, descente, village,
  rochers, lac gele, stand de tir ; deux troncons sont vus de dos
  (piste en perspective entre les sapins, carte du parcours a gauche).
  Physique (cm/s, pas de 40 ms) : poussee = Q x (700 - 0,65 v) / 100,
  frottement 4 + v^2 / 30000 (2 + v^2 / 90000 en position de descente,
  touche Bas), pente : la gravite est amplifiee (x 6) pour que montees
  et descentes se sentent. Pouls (en dixiemes) : +5 par poussee (+3,5
  de plus en montee), retour vers 70 au repos ; au-dessus de 180 la
  poussee perd 30 %. Tir : la mire derive avec le pouls et la
  respiration ; 20 balles en tout (10 au plus au premier stand) ;
  20 s de penalite par cible restee debout ; l'ordinateur tire de 5 a 9
  balles par stand selon son niveau. Combine nordique : le saut
  donne le retard au depart (1 s par point sous 150 points). }

Const
  BI_SCRL = 8000;                 { longueur d'un ecran : 80 m }
  T_STADE = 0; T_FORET = 1; T_MONTEE = 2; T_PONT = 3; T_DESC = 4; T_VILLAGE = 5; T_ROCHERS = 6; T_LAC = 7;
  T_STAND = 8; T_DOS = 9; T_ARRIVEE = 10;
  BI_MAXS = 20;
  BiCourseB : Array[0..15] Of LongInt = (T_STADE, T_FORET, T_MONTEE, T_PONT, T_DESC, T_DOS, T_VILLAGE, T_STAND,
    T_ROCHERS, T_MONTEE, T_DOS, T_DESC, T_LAC, T_STAND, T_FORET, T_ARRIVEE);
  BiCourseN : Array[0..13] Of LongInt = (T_STADE, T_FORET, T_MONTEE, T_PONT, T_DESC, T_DOS, T_VILLAGE,
    T_ROCHERS, T_MONTEE, T_DOS, T_DESC, T_LAC, T_FORET, T_ARRIVEE);
  BiGradeT : Array[0..10] Of LongInt = (0, 0, 9, 0, -11, 0, 2, 4, 0, 0, 0);
  BiTypeName : Array[0..10] Of String[16] = ('Stade', 'For'#136't', 'Mont'#130'e', 'Pont', 'Descente',
    'For'#136't', 'Village', 'Rochers', 'Lac gel'#130, 'Stand de tir', 'Arriv'#130'e');

Var
  BiN, BiCur : LongInt;
  BiT, BiGr, BiY0 : Array[0..BI_MAXS - 1] Of LongInt;
  BiD, BiV, BiPulse, BiTuck, BiLeg, BiStand, BiNStand, BiBul, BiHits, BiMiss, BiPen, BiLeft, BiShotT, BiReload : LongInt;
  BiAx, BiAy, BiStBul, BiAiT, BiAiTx, BiFin, BiTm, BiHand, BiJump, BiCamFlip, BiFlash, BiP10, BiAiB0 : LongInt;
  BiTgt : Array[0..4] Of LongInt;
  BiMapX, BiMapY : Array[0..63] Of LongInt;
  BiMapN : LongInt;

Function BiIdeal : LongInt;
Begin
  BiIdeal := 7 + BiV Div 120;
End;

Procedure BiBuild(E : LongInt);
Var K, Y : LongInt;
Begin
  If E = E_NC Then BiN := 14 Else BiN := 16;
  Y := 0;
  For K := 0 To BiN - 1 Do
  Begin
    If E = E_NC Then BiT[K] := BiCourseN[K] Else BiT[K] := BiCourseB[K];
    BiGr[K] := BiGradeT[BiT[K]];
    If K Mod 2 = 1 Then
      If BiT[K] = T_DOS Then BiGr[K] := 3;
    BiY0[K] := Y;
    Y := Y + BiGr[K] * 80;
  End;
  { carte : boucle dessinee dans un cadre de 180 x 290 }
  BiMapN := 32;
  For K := 0 To BiMapN - 1 Do
  Begin
    BiMapX[K] := 92 + (60 + (Hash(K, 0, 61) And 15)) * ICos(K * 32 + 256) Div 1024 + 20 * ISin(K * 96) Div 1024;
    BiMapY[K] := 150 + (115 + (Hash(K, 1, 61) And 15)) * ISin(K * 32 + 256) Div 1024;
  End;
End;

{ ---- debut de la course de fond (apres le saut au combine) ---- }
Procedure BiStartXC;
Var K : LongInt;
Begin
  BiD := 0; BiV := 0; BiPulse := 72; BiP10 := 720; BiTuck := 0; BiLeg := 0; BiStand := -1; BiNStand := 0; BiBul := 20;
  BiHits := 0; BiMiss := 0; BiPen := 0; BiLeft := 0; BiShotT := 0; BiReload := 0; BiStBul := 0;
  BiAiT := 0; BiFin := 0; BiTm := 0; BiCur := -1; BiFlash := 0;
  For K := 0 To 4 Do BiTgt[K] := 1;
  RkLast[0] := 0; RkT[0] := 0;
  EvPhase := 1; EvPhT := 0;
  EvBgK := 0;
End;

Procedure BiInit;
Begin
  BiBuild(CurE);
  BiHand := 0; BiJump := 0;
  If CurE = E_NC Then
  Begin
    { le combine commence par le saut }
    JpInit;
    BiJump := 1;
    EvPhase := 0;
    BiD := 0; BiV := 0; BiPulse := 72; BiFin := 0; BiTm := 0; BiBul := 0; BiHits := 0; BiMiss := 0; BiPen := 0;
    Exit;
  End;
  BiStartXC;
  If (Demo = 0) And (Headless = 0) Then SetMsg('Gauche / Droite en alternance pour avancer');
End;

Function BiScreen : LongInt;
Begin
  BiScreen := MinI(BiN - 1, BiD Div BI_SCRL);
End;

{ entre au stand de tir }
Procedure BiEnterStand;
Var K : LongInt;
Begin
  Inc(BiNStand);
  BiStand := BiNStand;
  For K := 0 To 4 Do BiTgt[K] := 1;
  If BiNStand = 1 Then BiStBul := MinI(10, BiBul) Else BiStBul := BiBul;
  BiAx := -90 + VRnd(30); BiAy := 40 + VRnd(30);
  BiReload := 25; BiShotT := 0; BiAiTx := 0; BiAiT := 30 + VRnd(20);
  BiAiB0 := BiStBul;
  BiV := 0;
  EvPhase := 2; EvPhT := 0;
  If (Demo = 0) And (Headless = 0) Then SetMsg('Fl'#138'ches : viser ; Espace : tirer ; Entr'#130'e : partir');
End;

Procedure BiLeaveStand;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 4 Do
    If BiTgt[K] <> 0 Then Inc(N);
  BiLeft := BiLeft + N;
  BiPen := BiPen + N * 2000;
  If (N > 0) And (Headless = 0) Then SetBig('+' + IStr(N * 20) + ' s', C_RED, 40)
  Else If Headless = 0 Then SetBig('5 / 5 !', C_GREEN, 40);
  BiStand := -1;
  EvPhase := 1; EvPhT := 0;
  BiD := BiD + 600;
  EvBgK := 0;
  If N = 0 Then PlaySnd(SN_CHEER);
End;

{ derive de la mire : pouls et respiration }
Procedure BiSway(Var Sx, Sy : LongInt);
Var A : LongInt;
Begin
  A := 3 + (BiPulse - 60) * 30 Div 100;
  If A < 3 Then A := 3;
  Sx := A * ISin(EvPhT * 23) Div 1024 + A * ISin(EvPhT * 61 + 300) Div 2048;
  Sy := A * ICos(EvPhT * 17) Div 1024 + A * ISin(EvPhT * BiPulse Div 6) Div 3072 + 5 * ISin(EvPhT * 9) Div 1024;
End;

Procedure BiFire;
Var Sx, Sy, K, Tx, Hit : LongInt;
Begin
  If (BiReload > 0) Or (BiStBul <= 0) Then Exit;
  Dec(BiStBul); Dec(BiBul);
  PlaySnd(SN_SHOT);
  BiSway(Sx, Sy);
  Sx := BiAx + Sx; Sy := BiAy + Sy;
  Hit := -1;
  For K := 0 To 4 Do
  Begin
    Tx := -200 + K * 100;
    If (BiTgt[K] <> 0) And ((Sx - Tx) * (Sx - Tx) + Sy * Sy <= 28 * 28) Then Hit := K;
  End;
  If Hit >= 0 Then
  Begin
    BiTgt[Hit] := 0;
    Inc(BiHits);
    PlaySnd(SN_HIT);
  End
  Else
  Begin
    Inc(BiMiss);
    If Headless = 0 Then SetMsg('Manqu'#130' !');
  End;
  BiFlash := 3;
  BiReload := 26;
  BiAy := BiAy - 18;                      { recul }
End;

Procedure BiFinish;
Begin
  BiFin := 1;
  EvPhase := 3; EvPhT := 0;
  BiTm := EvT * 4 + BiPen + BiHand * 100;
  PlaySnd(SN_CHEER);
  If Headless = 0 Then SetBig('ARRIV'#144'E', C_YEL, 60);
End;

Procedure BiStep;
Var Q, G, Gr, Sk, K, Sx, Sy, Tx, N, Sc : LongInt;
Begin
  Inc(EvPhT);
  Inc(RkT[0]);
  If BiFlash > 0 Then Dec(BiFlash);
  If EvAi Then Sk := AiSkill Else Sk := 0;
  { combine : d'abord le saut }
  If BiJump <> 0 Then
  Begin
    JpStep;
    If JpEnd <> 0 Then
    Begin
      BiJump := 0;
      BiHand := MaxI(0, (1500 - JpPts) Div 10);
      EvValX := JpPts;
      BiStartXC;
      EvT := 0;
      If Headless = 0 Then SetBig('Retard : ' + IStr(BiHand) + ' s', C_YEL, 60);
      MsgT := 0;
    End;
    Exit;
  End;
  Case EvPhase Of
    1 :
      Begin
        Inc(EvT);
        Sc := BiScreen;
        Gr := BiGr[Sc];
        If EvAi Then
        Begin
          { l'ordinateur : cadence selon son niveau, position de descente }
          BiTuck := Ord(Gr < -4);
          Dec(BiAiT);
          If (BiAiT <= 0) And (BiTuck = 0) Then
          Begin
            If BiLeg = 1 Then IR := 1 Else IL := 1;
            N := 95 + VRnd(MaxI(2, (100 - Sk) * 40 Div 55));
            If BiPulse > 172 - (100 - Sk) Div 4 Then N := N + 25;
            BiAiT := BiIdeal * N Div 100;
          End;
        End
        Else
        Begin
          If ID > 0 Then BiTuck := 1;
          If (IL > 0) Or (IR > 0) Or (IU > 0) Then BiTuck := 0;
        End;
        If BiTuck = 0 Then
        Begin
          If IL > 0 Then K := 1 Else If IR > 0 Then K := 2 Else K := 0;
          If K > 0 Then
          Begin
            Q := Stroke(0, K, BiIdeal);
            If Q = 0 Then BiV := BiV * 85 Div 100
            Else
            Begin
              G := Q * (700 - 65 * BiV Div 100) Div 100;
              If G < 40 Then G := 40;
              If BiPulse > 180 Then G := G * 7 Div 10;
              BiV := BiV + G;
              BiLeg := K;
              BiP10 := BiP10 + 50 + Ord(Gr > 4) * 35;
            End;
          End;
          BiV := BiV - 4 - BiV * BiV Div 30000;
          BiP10 := BiP10 - (BiP10 - 700) Div 220;
        End
        Else
        Begin
          BiV := BiV - 2 - BiV * BiV Div 90000;
          BiP10 := BiP10 - (BiP10 - 650) Div 70 - 1;
        End;
        { pente (accentuee pour le jeu) }
        BiV := BiV - Gr * 981 * 24 Div 10000;
        If BiP10 > 1950 Then BiP10 := 1950;
        If BiP10 < 600 Then BiP10 := 600;
        BiPulse := BiP10 Div 10;
        If BiV < 0 Then BiV := 0;
        If BiV > 1700 Then BiV := 1700;
        BiD := BiD + BiV * 4 Div 100;
        { stand de tir : au milieu de l'ecran du stand }
        Sc := BiScreen;
        If (BiT[Sc] = T_STAND) And (BiD Mod BI_SCRL > BI_SCRL Div 2) And (BiStand < 0) And
           (BiNStand < 2) And ((BiNStand = 0) Or (Sc > 8)) Then BiEnterStand
        Else If BiD >= BiN * BI_SCRL - BI_SCRL Div 2 Then BiFinish;
        If EvT > 20000 Then
        Begin
          EvOk := 0; EvVal := 0; EvDone := 1;
        End;
      End;
    2 :
      Begin
        { au stand }
        Inc(EvT);
        BiP10 := BiP10 - (BiP10 - 640) Div 45 - 1;
        If BiP10 < 600 Then BiP10 := 600;
        BiPulse := BiP10 Div 10;
        If BiReload > 0 Then
        Begin
          Dec(BiReload);
          If BiReload = 12 Then PlaySnd(SN_RELOAD);
        End;
        If BiAy < -60 Then BiAy := -60;
        If EvAi Then
        Begin
          { vise la premiere cible debout et attend que le pouls baisse }
          N := -1;
          For K := 4 DownTo 0 Do
            If BiTgt[K] <> 0 Then N := K;
          If N >= 0 Then
          Begin
            Tx := -200 + N * 100 + BiAiTx;
            If BiAx < Tx - 6 Then IR := 1 Else If BiAx > Tx + 6 Then IL := 1;
            If BiAy < -6 Then ID := 1 Else If BiAy > 6 Then IU := 1;
            Dec(BiAiT);
            If (BiAiT <= 0) And (BiReload = 0) And (AbsI(BiAx - Tx) < 10) And (AbsI(BiAy) < 10) Then
            Begin
              { erreur de visee selon le niveau }
              BiSway(Sx, Sy);
              If (AbsI(Sx) + AbsI(Sy) < 20 + Sk Div 4) Or (VRnd(100) < 20) Then
              Begin
                BiAx := BiAx + (VRnd(100 - Sk + 1) - (100 - Sk) Div 2) * 22 Div 10;
                BiAy := BiAy + (VRnd(100 - Sk + 1) - (100 - Sk) Div 2) Div 2;
                IF_ := 1;
                BiAiT := 20 + VRnd(30) + (100 - Sk) Div 3;
                BiAiTx := VRnd(9) - 4;
              End;
            End;
          End;
          { l'ordinateur ne s'acharne pas : 5 a 9 balles par stand selon son niveau }
          If (N < 0) Or (BiStBul <= 0) Or (BiAiB0 - BiStBul >= 5 + MaxI(0, Sk - 30) Div 15) And (BiReload < 10) Then IE := 1;
        End;
        { deplacement de la mire (avec inertie legere) }
        If IL > 0 Then BiAx := BiAx - 6 * IL;
        If IR > 0 Then BiAx := BiAx + 6 * IR;
        If IU > 0 Then BiAy := BiAy - 6 * IU;
        If ID > 0 Then BiAy := BiAy + 6 * ID;
        BiAx := Clamp(BiAx, -260, 260); BiAy := Clamp(BiAy, -80, 80);
        If BiAy < 0 Then BiAy := BiAy + 1;
        If IF_ > 0 Then BiFire;
        N := 0;
        For K := 0 To 4 Do N := N + BiTgt[K];
        If (IE > 0) Or (N = 0) And (BiReload < 10) Or (BiStBul <= 0) And (BiReload = 0) Then BiLeaveStand;
      End;
    3 :
      Begin
        BiV := BiV * 95 Div 100;
        BiD := BiD + BiV * 4 Div 100;
        If (EvPhT > 50) Or (Headless <> 0) Then
        Begin
          EvVal := BiTm; EvValY := BiLeft; EvOk := 1;
          EvDone := 1;
        End;
      End;
  End;
End;

{ ==================================================================== }
{ Dessin du biathlon                                                     }
{ ==================================================================== }

Function BiGroundY(Sc, X : LongInt) : LongInt; Register;
Var Yb : LongInt;
Begin
  If BiGr[Sc] > 0 Then Yb := 268 Else If BiGr[Sc] < 0 Then Yb := 200 Else Yb := 240;
  If BiT[Sc] = T_PONT Then Yb := 210;
  BiGroundY := Yb - BiGr[Sc] * X Div 100;
End;

{ sol enneige sous la ligne de la piste, avec piste damee }
Procedure BiGround(Sc : LongInt);
Var X, Y, Gy, C, D : LongInt;
Begin
  For X := 0 To SCRW - 1 Do
  Begin
    If (BiT[Sc] = T_PONT) And (X > 110) And (X < 522) Then Continue;
    Gy := BiGroundY(Sc, X);
    For Y := Gy To PNY - 1 Do
    Begin
      D := Y - Gy;
      If D < 2 Then C := P_SNOW + 15
      Else If D < 12 Then
      Begin
        { piste damee : velours }
        C := P_SNOW + 13 + Ord(((X + D * 2) Mod 6) < 3);
        If (D = 5) Or (D = 9) Then C := P_SNOW + 10;
      End
      Else C := P_SNOW + 12 - MinI(5, (D - 12) Div 10) + Ord(Bayer[(Y And 3) * 4 + (X And 3)] > 10);
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
  End;
End;

Procedure BiPinesBehind(Sc, N, K, Hmin, Hrand, Fog : LongInt);
Var I, X, H : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    X := Hash(I, Sc, K) Mod (SCRW + 40) - 20;
    H := Hmin + Hash(I, Sc, K + 1) Mod Hrand;
    SprDraw(SP_PINE + (I Mod 3), X, BiGroundY(Sc, MaxI(0, MinI(SCRW - 1, X))) - 4 - Hash(I, 0, K) Mod 30, H, Fog);
  End;
End;

{ decor d'un ecran de profil (dans Bg) }
Procedure BiMakeScreen(Sc : LongInt);
Var T, X, Y, K, Gy, C, Bx : LongInt;
Begin
  T := BiT[Sc];
  If T = T_ROCHERS Then SkyDay(1) Else SkyDay(0);
  ClipAll;
  VGrad(0, 0, SCRW - 1, 200, P_SKY, P_SKY + 31);
  Cloud(100 + Sc * 47 Mod 300, 40, 120, Sc); Cloud(480 - Sc * 23 Mod 200, 70, 90, Sc + 5);
  Mountains(0, SCRW - 1, 190, 120, 30 + Sc, 0, 1);
  Case T Of
    T_STADE, T_ARRIVEE :
      Begin
        Mountains(0, SCRW - 1, 205, 70, 50 + Sc, 0, 0);
        ForestBand(0, SCRW - 1, 180, 205, Sc, 1);
        RectF(0, 205, SCRW - 1, PNY - 1, P_SNOW + 12);
        { tribune couverte }
        RectF(40, 120, 600, 128, Rmp(H_RED, 3));
        For K := 0 To 7 Do RectF(50 + K * 78, 128, 53 + K * 78, 200, Rmp(H_GRAY, 3));
        Crowd(44, 132, 596, 196, 4, 70 + Sc);
        For K := 0 To 6 Do AdBoard(10 + K * 88, 200, 94 + K * 88, 212, K + Sc);
        { horloge et drapeaux }
        RectF(560, 60, 620, 96, C_OUT);
        RectF(562, 62, 618, 94, C_LCD);
        TSmallC(590, 66, 'TEMPS', C_LCDON);
        For K := 0 To 5 Do FlagPole(30 + K * 22, 120, 40, (Sc * 7 + K * 4) Mod NCTRY, 14, 9, K * 13);
      End;
    T_FORET :
      Begin
        ForestBand(0, SCRW - 1, 150, 200, Sc, 1);
        RectF(0, 200, SCRW - 1, PNY - 1, P_SNOW + 12);
        BiPinesBehind(Sc, 14, 3, 120, 90, 1);
        BiPinesBehind(Sc, 10, 7, 200, 120, 0);
      End;
    T_MONTEE :
      Begin
        Mountains(0, SCRW - 1, 210, 90, 60 + Sc, 0, 0);
        RectF(0, 210, SCRW - 1, PNY - 1, P_SNOW + 12);
        For K := 0 To 5 Do
        Begin
          X := 40 + K * 110 + Hash(K, Sc, 1) Mod 40;
          SprDraw(SP_ROCK, X, BiGroundY(Sc, Clamp(X, 0, SCRW - 1)) - 6, 300 + Hash(K, 0, 2) Mod 200, 0);
        End;
        BiPinesBehind(Sc, 8, 11, 150, 120, 0);
        { spectateurs le long de la montee }
        For K := 0 To 3 Do
        Begin
          X := 100 + K * 140;
          Crowd(X, BiGroundY(Sc, X) - 30, X + 50, BiGroundY(Sc, X) - 6, 3, K + Sc);
        End;
      End;
    T_PONT :
      Begin
        { vallee, riviere turquoise sous un pont de bois }
        Mountains(0, SCRW - 1, 215, 80, 70 + Sc, 0, 0);
        ForestBand(0, SCRW - 1, 195, 220, Sc + 3, 1);
        For Y := 220 To PNY - 1 Do
          For X := 0 To SCRW - 1 Do
          Begin
            { berges en V puis l'eau }
            Bx := AbsI(X - 316);
            If Y > 300 - Bx Div 3 + (Hash(X Div 6, 0, 4) And 3) Then
            Begin
              If Y >= 286 Then C := P_WATER + ((X Div 5 + Y) And 3)
              Else C := P_SNOW + 13 - (Y - 220) Div 20;
            End
            Else C := P_SNOW + 13 - (Y - 220) Div 30;
            If (Y >= 286) And (Bx < 180) Then C := P_WATER + ((X Div 5 + Y + Hash(X Div 9, Y, 1)) And 3);
            Fb[(SCRH - 1 - Y) * SCRW + X] := C;
          End;
        For K := 0 To 6 Do SprDraw(SP_ROCK, 160 + K * 50 + Hash(K, 3, 3) Mod 30, 300 + Hash(K, 4, 3) Mod 12, 160 + Hash(K, 5, 3) Mod 120, 0);
        BiPinesBehind(Sc, 6, 13, 140, 80, 1);
      End;
    T_DESC :
      Begin
        Mountains(0, SCRW - 1, 200, 60, 80 + Sc, 0, 0);
        ForestBand(0, SCRW - 1, 170, 205, Sc + 9, 1);
        RectF(0, 205, SCRW - 1, PNY - 1, P_SNOW + 12);
        BiPinesBehind(Sc, 12, 17, 130, 110, 0);
      End;
    T_VILLAGE :
      Begin
        Mountains(0, SCRW - 1, 200, 70, 90 + Sc, 0, 0);
        RectF(0, 200, SCRW - 1, PNY - 1, P_SNOW + 12);
        For K := 0 To 8 Do Chalet(30 + K * 72 + Hash(K, 0, 5) Mod 20, 214 + Hash(K, 1, 5) Mod 10, 30 + Hash(K, 2, 5) Mod 14, K And 1);
        Church(380, 214, 44);
        For K := 0 To 6 Do Pine(60 + K * 90, 222, 40 + Hash(K, 7, 1) Mod 20, 2, K);
      End;
    T_ROCHERS :
      Begin
        Mountains(0, SCRW - 1, 230, 150, 100 + Sc, 0, 0);
        RectF(0, 230, SCRW - 1, PNY - 1, P_SNOW + 12);
        { cascade gelee }
        For Y := 120 To 236 Do
          For X := 420 To 450 + (Y - 120) Div 6 Do
            If ((X * 7 + Y * 3) Mod 11) < 7 Then PSet(X, Y, P_ICE + 9 + Hash(X, Y Div 4, 3) Mod 6);
        For K := 0 To 8 Do SprDraw(SP_ROCK, 30 + K * 70, 236 + Hash(K, 6, 3) Mod 8, 250 + Hash(K, 7, 3) Mod 250, 0);
        BiPinesBehind(Sc, 5, 19, 120, 100, 0);
      End;
    T_LAC :
      Begin
        Mountains(0, SCRW - 1, 200, 70, 110 + Sc, 0, 0);
        ForestBand(0, SCRW - 1, 185, 205, Sc + 1, 1);
        For K := 0 To 5 Do Chalet(60 + K * 100, 206, 18, K And 1);
        For Y := 206 To PNY - 1 Do HL(0, SCRW - 1, Y, P_ICE + 12 + Ord((Y Mod 7) = 0) * 2);
        For K := 0 To 30 Do LineC(Hash(K, 1, 7) Mod SCRW, 210 + Hash(K, 2, 7) Mod 30, Hash(K, 1, 7) Mod SCRW + 40, 212 + Hash(K, 2, 7) Mod 30, P_ICE + 15);
      End;
    T_STAND :
      Begin
        Mountains(0, SCRW - 1, 205, 70, 120 + Sc, 0, 0);
        ForestBand(0, SCRW - 1, 180, 205, Sc + 4, 1);
        RectF(0, 205, SCRW - 1, PNY - 1, P_SNOW + 12);
        { cibles au fond et couloirs de tir }
        For K := 0 To 9 Do
        Begin
          RectF(420 + K * 20, 186, 436 + K * 20, 196, C_WHITE);
          For C := 0 To 4 Do PSet(422 + K * 20 + C * 3, 191, C_OUT);
          VL(428 + K * 20, 196, 204, Rmp(H_GRAY, 2));
        End;
        For K := 0 To 9 Do
        Begin
          RectF(40 + K * 34, 226, 66 + K * 34, 230, Rmp(H_GREEN, 3));
          TSmallC(53 + K * 34, 216, IStr(K + 1), Rmp(H_NAVY, 4));
        End;
        SprDraw(SP_SIGN, 300, 216, 256, 0);
        For K := 0 To 3 Do AdBoard(10 + K * 150, 196, 150 + K * 150, 206, K + 3);
      End;
  End;
  BiGround(Sc);
  { elements devant ou sur la piste }
  Case T Of
    T_STADE :
      Begin
        SprDraw(SP_ARCH, 140, BiGroundY(Sc, 140) + 1, 300, 0);
        TSmallC(140, BiGroundY(Sc, 140) - 69, 'D'#144'PART', C_WHITE);
      End;
    T_ARRIVEE :
      Begin
        SprDraw(SP_ARCH, 300, BiGroundY(Sc, 300) + 1, 300, 0);
        RectF(256, BiGroundY(Sc, 300) - 72, 344, BiGroundY(Sc, 300) - 60, Rmp(H_RED, 4));
        TSmallC(300, BiGroundY(Sc, 300) - 70, 'ARRIV'#144'E', C_WHITE);
        For K := 0 To 7 Do
        Begin
          RectF(298, BiGroundY(Sc, 300) + K * 2, 301, BiGroundY(Sc, 300) + K * 2 + 1, C_OUT * Ord((K And 1) = 0) + C_WHITE * Ord((K And 1) = 1));
        End;
      End;
    T_PONT :
      Begin
        { tablier, poteaux, cordes }
        Gy := BiGroundY(Sc, 0);
        RectF(110, Gy, 522, Gy + 8, Rmp(H_BROWN, 4));
        HL(110, 522, Gy, Rmp(H_BROWN, 6));
        For X := 110 To 522 Do
          If X Mod 9 = 0 Then VL(X, Gy + 1, Gy + 8, Rmp(H_BROWN, 2));
        For K := 0 To 4 Do
        Begin
          X := 120 + K * 98;
          RectF(X, Gy + 8, X + 5, 300, Rmp(H_BROWN, 3));
          RectF(X - 1, Gy - 22, X + 2, Gy, Rmp(H_BROWN, 5));
        End;
        For K := 0 To 3 Do
        Begin
          X := 120 + K * 98;
          For Y := 0 To 97 Do PSet(X + 1 + Y, Gy - 20 + ISin(Y * 512 Div 98) * 6 Div 1024, Rmp(H_BROWN, 2));
          For Y := 0 To 97 Do PSet(X + 1 + Y, Gy - 10 + ISin(Y * 512 Div 98) * 4 Div 1024, Rmp(H_BROWN, 2));
        End;
        RectF(0, Gy, 110, PNY - 1, P_SNOW + 13);
        RectF(522, Gy, SCRW - 1, PNY - 1, P_SNOW + 13);
        For Y := Gy To PNY - 1 Do
        Begin
          PSet(110 + (Y - Gy) Div 3, Y, P_SNOW + 9);
          PSet(522 - (Y - Gy) Div 3, Y, P_SNOW + 9);
        End;
        BiGround(Sc);
        For K := 0 To 6 Do SprDraw(SP_ROCK, 170 + K * 45 + Hash(K, 3, 3) Mod 20, 300 + Hash(K, 4, 3) Mod 10, 120 + Hash(K, 5, 3) Mod 100, 0);
        RectF(110, Gy, 522, Gy + 8, Rmp(H_BROWN, 4));
        HL(110, 522, Gy, Rmp(H_BROWN, 6));
        HL(110, 522, Gy - 1, P_SNOW + 15);
        For X := 110 To 522 Do
          If X Mod 9 = 0 Then VL(X, Gy + 1, Gy + 8, Rmp(H_BROWN, 2));
        For K := 0 To 4 Do
        Begin
          X := 120 + K * 98;
          RectF(X, Gy + 9, X + 5, 300, Rmp(H_BROWN, 3));
          RectF(X - 1, Gy - 22, X + 2, Gy, Rmp(H_BROWN, 5));
        End;
        For K := 0 To 3 Do
        Begin
          X := 120 + K * 98;
          For Y := 0 To 97 Do PSet(X + 1 + Y, Gy - 20 + ISin(Y * 512 Div 98) * 6 Div 1024, Rmp(H_BROWN, 2));
          For Y := 0 To 97 Do PSet(X + 1 + Y, Gy - 10 + ISin(Y * 512 Div 98) * 4 Div 1024, Rmp(H_BROWN, 2));
        End;
      End;
    T_FORET, T_DESC :
      Begin
        For K := 0 To 3 Do
        Begin
          X := Hash(K, Sc, 23) Mod SCRW;
          SprDraw(SP_PINE + (K Mod 2), X, PNY + 20, 330 + Hash(K, 1, 23) Mod 120, 0);
        End;
        If T = T_DESC Then
          For K := 0 To 5 Do
          Begin
            X := 20 + K * 110;
            Gy := BiGroundY(Sc, X) + 16;
            RectF(X, Gy - 10, X + 60, Gy - 4, Rmp(H_ORANGE, 5));
            For C := 0 To 6 Do VL(X + C * 10, Gy - 12, Gy, Rmp(H_GRAY, 3));
          End;
      End;
    T_VILLAGE, T_MONTEE, T_LAC :
      Fence(0, SCRW - 1, PNY - 4, 12, Rmp(H_BROWN, 4));
  End;
  FbToBg;
End;

{ ---- carte du parcours (vue de dos : panneau de gauche) ---- }
Procedure BiMap(X0, Y0, W, H : LongInt; Full : Boolean);
Var K, X, Y, X2, Y2, I, P, Tot : LongInt;
Begin
  RectF(X0, Y0, X0 + W - 1, Y0 + H - 1, P_SNOW + 13);
  { foret dense }
  For K := 0 To W * H Div 40 Do
  Begin
    X := X0 + Hash(K, 1, 33) Mod W; Y := Y0 + Hash(K, 2, 33) Mod H;
    If Full Then
    Begin
      TriF(X, Y - 4, X - 3, Y + 2, X + 3, Y + 2, Rmp(H_PINE, 2 + Hash(K, 3, 33) Mod 3));
      PSet(X, Y - 4, P_SNOW + 15);
    End
    Else PSet(X, Y, Rmp(H_PINE, 3));
  End;
  { trace du parcours }
  For I := 0 To BiMapN - 1 Do
  Begin
    X := X0 + BiMapX[I] * W Div 184; Y := Y0 + BiMapY[I] * H Div 300;
    X2 := X0 + BiMapX[(I + 1) Mod BiMapN] * W Div 184; Y2 := Y0 + BiMapY[(I + 1) Mod BiMapN] * H Div 300;
    ThickLine(X, Y, X2, Y2, 3, P_SNOW + 15);
    LineC(X, Y, X2, Y2, Rmp(H_BLUE, 4));
  End;
  { stade, stands, position }
  X := X0 + BiMapX[0] * W Div 184; Y := Y0 + BiMapY[0] * H Div 300;
  If Full Then
  Begin
    RectF(X - 9, Y - 8, X + 9, Y, Rmp(H_BROWN, 4));
    TriF(X - 11, Y - 8, X + 11, Y - 8, X, Y - 15, Rmp(H_RED, 4));
  End;
  Tot := BiN * BI_SCRL;
  If CurE = E_BIATH Then
    For K := 1 To 2 Do
    Begin
      P := (7 + (K - 1) * 6) * BI_SCRL * BiMapN Div Tot;
      X := X0 + BiMapX[P Mod BiMapN] * W Div 184; Y := Y0 + BiMapY[P Mod BiMapN] * H Div 300;
      Disc(X, Y, 5, C_OUT); Disc(X, Y, 4, Rmp(H_YEL, 6));
      If Full Then TSmall(X + 7, Y - 3, 'Tir ' + IStr(K), C_OUT);
    End;
  P := BiD * BiMapN * 16 Div Tot;
  I := (P Div 16) Mod BiMapN;
  X := X0 + (BiMapX[I] + (BiMapX[(I + 1) Mod BiMapN] - BiMapX[I]) * (P Mod 16) Div 16) * W Div 184;
  Y := Y0 + (BiMapY[I] + (BiMapY[(I + 1) Mod BiMapN] - BiMapY[I]) * (P Mod 16) Div 16) * H Div 300;
  Disc(X, Y, 4, C_OUT);
  Disc(X, Y, 3, Rmp(H_RED, 5 + (Frm Div 6) Mod 2));
  RectO(X0, Y0, X0 + W - 1, Y0 + H - 1, C_OUT);
End;

{ pose du fondeur de profil (pas de patineur, batons) }
Procedure BiPoseSide(X, Y, Sc : LongInt);
Var P, A, Push, Sup, T : LongInt;
Begin
  PoseReset;
  SuitOf(CurC);
  QX := X; QY := Y; QSc := Sc; QDir := 1; QSki := 1; QPole := 1; QHelm := 2; QGog := 0;
  If CurE = E_BIATH Then QRifle := 1;
  QHelmH := QS2;
  T := -BiGr[BiScreen] * 6;
  P := MinI(1024, RkT[0] * 1024 Div MaxI(1, BiIdeal));
  If BiV < 20 Then P := 1024;
  If BiTuck <> 0 Then
  Begin
    { position de descente }
    QTorso := 200 - T; QHeadA := -150;
    QThigh[0] := 210 + T; QThigh[1] := 205 + T; QShin[0] := -40 + T; QShin[1] := -45 + T;
    QFoot[0] := T; QFoot[1] := T;
    QUarm[0] := 130; QFarm[0] := 250; QUarm[1] := 120; QFarm[1] := 240;
    QPoleA[0] := -200; QPoleA[1] := -205;
    QY := Y + SL(3);
    DrawSide;
    Exit;
  End;
  If P < 450 Then A := P * 1024 Div 450 Else A := 1024 - (P - 450) * 1024 Div 574;
  A := (1024 - ICos(A * 512 Div 1024)) Div 2;
  If BiLeg = 2 Then
  Begin
    Push := 0; Sup := 1;
  End
  Else
  Begin
    Push := 1; Sup := 0;
  End;
  QTorso := 70 + A Div 20 - T Div 2; QHeadA := -50;
  QThigh[Push] := Lerp(40, -45, A) + T; QShin[Push] := Lerp(-10, -60, A) + T;
  QThigh[Sup] := 55 + T; QShin[Sup] := -15 + T;
  QFoot[0] := T; QFoot[1] := T;
  { double poussee des batons }
  QUarm[0] := Lerp(140, -120, A); QFarm[0] := Lerp(200, -140, A);
  QUarm[1] := QUarm[0] - 10; QFarm[1] := QFarm[0] - 10;
  QPoleA[0] := Lerp(-30, -230, A); QPoleA[1] := QPoleA[0] - 8;
  QY := Y - SL(1) * A Div 1024;
  DrawSide;
End;

{ vue de dos en perspective (troncon T_DOS) }
Procedure BiBackView;
Var Hor, Cx, I, K, Z, S, X, Y, W, Lat, Sx, Sy, Sc, Dz, Base, P, A, Fo : LongInt;
Begin
  Hor := 118;
  { fond (ciel, montagnes) deja dans Bg ; piste en perspective }
  Base := BiD Mod BI_SCRL;
  For Y := Hor + 1 To PNY - 1 Do
  Begin
    Z := 60000 Div (Y - Hor);                { profondeur en cm }
    Cx := 418 + (ISin((BiD + Z) Div 12) * 30 Div 1024) * Z Div 3000 - (ISin(BiD Div 12) * 30 Div 1024);
    W := 380 * 100 Div MaxI(1, Z Div 10) ;
    If W > 400 Then W := 400;
    S := (BiD + Z) Div 60;
    For X := 204 To SCRW - 1 Do
    Begin
      Dz := AbsI(X - Cx);
      If Dz < W Then
      Begin
        If (Dz > W * 2 Div 10) And (Dz < W * 3 Div 10) Or (Dz > W * 7 Div 10) And (Dz < W * 8 Div 10) Then
          Fb[(SCRH - 1 - Y) * SCRW + X] := P_SNOW + 10
        Else Fb[(SCRH - 1 - Y) * SCRW + X] := P_SNOW + 13 + Ord((S And 3) = 0) * 2 - Ord(Y < Hor + 12);
      End
      Else Fb[(SCRH - 1 - Y) * SCRW + X] := P_SNOW + 11 - Ord(Y < Hor + 20) + Ord(Bayer[(Y And 3) * 4 + (X And 3)] > 12);
    End;
  End;
  { sapins des deux cotes, du loin vers le pres }
  SetClip(204, 0, SCRW - 1, PNY - 1);
  For I := 60 DownTo 0 Do
    For K := 0 To 1 Do
    Begin
      Z := ((BiD Div 250) + I + 1) * 250 - BiD;     { cm devant }
      If Z < 150 Then Continue;
      P := (BiD Div 250) + I + 1;
      Lat := 300 + Hash(P, K, 41) Mod 900;
      If K = 0 Then Lat := -Lat;
      Cx := 418 + (ISin((BiD + Z) Div 12) * 30 Div 1024) * Z Div 3000 - (ISin(BiD Div 12) * 30 Div 1024);
      Sx := Cx + Lat * 380 Div MaxI(1, Z);
      Sy := Hor + 60000 Div Z;
      Sc := 256 * 900 Div Z;
      If Sc > 1400 Then Sc := 1400;
      If Z > 9000 Then Fo := 2 Else If Z > 5000 Then Fo := 1 Else Fo := 0;
      If (Hash(P, K, 42) And 7) < 6 Then SprDraw(SP_PINE + Hash(P, K, 43) Mod 3, Sx, Sy, Sc, Fo)
      Else If (Hash(P, K, 42) And 7) = 6 Then SprDraw(SP_BUSH, Sx, Sy, Sc * 2, Fo)
      Else SprDraw(SP_FANS, Sx, Sy, Sc Div 2, Fo);
    End;
  { le fondeur de dos, carabine sur le dos }
  PoseReset;
  SuitOf(CurC);
  QX := 418; QY := 252; QSc := 420; QBack := 1; QSki := 1; QPole := 1; QHelm := 2;
  QHelmH := QS2;
  P := MinI(1024, RkT[0] * 1024 Div MaxI(1, BiIdeal));
  If P < 450 Then A := P * 1024 Div 450 Else A := 1024 - (P - 450) * 1024 Div 574;
  A := (1024 - ICos(A * 512 Div 1024)) Div 2;
  QTorso := 90;
  If BiTuck <> 0 Then
  Begin
    QTorso := 230; QY := 262; QUarm[0] := 30; QUarm[1] := 30; QFarm[0] := 10; QFarm[1] := 10;
    QThigh[0] := 10; QThigh[1] := 10; QShin[0] := -10; QShin[1] := -10;
  End
  Else
  Begin
    If BiLeg = 1 Then
    Begin
      QThigh[0] := Lerp(5, 40, A); QShin[0] := Lerp(0, 30, A); QThigh[1] := 5; QShin[1] := 0;
    End
    Else
    Begin
      QThigh[1] := Lerp(5, 40, A); QShin[1] := Lerp(0, 30, A); QThigh[0] := 5; QShin[0] := 0;
    End;
    QUarm[0] := Lerp(20, 60, A); QUarm[1] := QUarm[0]; QFarm[0] := Lerp(10, 40, A); QFarm[1] := QFarm[0];
    QPoleA[0] := Lerp(10, 60, A); QPoleA[1] := QPoleA[0];
  End;
  Shadow(418, 300, 40, 6);
  DrawFront;
  If CurE = E_BIATH Then
  Begin
    { carabine dans le dos }
    ThickLine(FrNx - 26, FrNy + 30, FrNx + 22, FrNy - 18, 3, C_OUT);
    LineC(FrNx - 26, FrNy + 30, FrNx + 22, FrNy - 18, Rmp(H_BROWN, 3));
    LineC(FrNx - 4, FrNy + 8, FrNx + 22, FrNy - 18, Rmp(H_GRAY, 2));
  End;
  ClipAll;
  { carte a gauche }
  RectF(0, 0, 203, PNY - 1, C_GRAY);
  Bevel(0, 0, 203, PNY - 1, C_WHITE, C_DGRAY);
  TBold(10, 4, 'Parcours', C_TITLE);
  BiMap(8, 24, 188, 284, True);
  RectF(203, 0, 204, PNY - 1, C_OUT);
End;

{ ---- stand de tir 1 : vue de profil + loupe ; stand 2 : vue subjective ---- }
Procedure BiLoupe(Cx, Cy, R : LongInt);
Var X, Y, Px, Py, K, Tx, Sx, Sy, C, D : LongInt;
Begin
  BiSway(Sx, Sy);
  Px := BiAx + Sx; Py := BiAy + Sy;
  { cercle : vue grossie autour de la mire (zoom x 1) }
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D := X * X + Y * Y;
      If D > R * R Then Continue;
      { coordonnees sur la plaque }
      Tx := Px + X; C := C_WHITE;
      If AbsI(Py + Y) > 60 Then C := P_SNOW + 12
      Else If AbsI(Py + Y) > 42 Then C := Rmp(H_GRAY, 5);
      If (C = C_WHITE) And ((Tx < -260) Or (Tx > 260)) Then C := P_SNOW + 12;
      For K := 0 To 4 Do
        If (Tx + 200 - K * 100) * (Tx + 200 - K * 100) + (Py + Y) * (Py + Y) <= 28 * 28 Then
        Begin
          If BiTgt[K] <> 0 Then C := C_OUT Else C := C_WHITE;
          If (BiTgt[K] = 0) And ((Tx + 200 - K * 100) * (Tx + 200 - K * 100) + (Py + Y) * (Py + Y) > 22 * 22) Then C := C_OUT;
        End;
      If D > (R - 3) * (R - 3) Then C := C_OUT;
      PSet(Cx + X, Cy + Y, C);
    End;
  { reticule rouge }
  HL(Cx - R + 6, Cx - 6, Cy, Rmp(H_RED, 5)); HL(Cx + 6, Cx + R - 6, Cy, Rmp(H_RED, 5));
  VL(Cx, Cy - R + 6, Cy - 6, Rmp(H_RED, 5)); VL(Cx, Cy + 6, Cy + R - 6, Rmp(H_RED, 5));
  Circle(Cx, Cy, 6, Rmp(H_RED, 5));
  Circle(Cx, Cy, R + 1, Rmp(H_GRAY, 4));
  Circle(Cx, Cy, R + 2, Rmp(H_GRAY, 2));
End;

{ plaque de 5 cibles (petite, au loin) }
Procedure BiPlate(Cx, Cy, S : LongInt);
Var K, X : LongInt;
Begin
  RectF(Cx - S * 27 Div 10, Cy - S * 6 Div 10, Cx + S * 27 Div 10, Cy + S * 6 Div 10, C_WHITE);
  RectO(Cx - S * 27 Div 10, Cy - S * 6 Div 10, Cx + S * 27 Div 10, Cy + S * 6 Div 10, Rmp(H_GRAY, 3));
  For K := 0 To 4 Do
  Begin
    X := Cx + (K - 2) * S;
    If BiTgt[K] <> 0 Then Disc(X, Cy, S * 3 Div 10, C_OUT)
    Else
    Begin
      Disc(X, Cy, S * 3 Div 10, C_OUT); Disc(X, Cy, S * 3 Div 10 - 1, C_WHITE);
    End;
  End;
  RectF(Cx - S Div 4, Cy + S * 6 Div 10, Cx + S Div 4, Cy + S * 12 Div 10, Rmp(H_GRAY, 2));
End;

Procedure BiStandView;
Var X, Y, K, Sx, Sy, Gy, R : LongInt;
Begin
  If BiStand = 1 Then
  Begin
    { gros plan de profil du tireur : barriere, sapins, cibles au loin }
    SetClip(0, 0, SCRW - 1, PNY - 1);
    QX := 0;
    PoseReset;
    SuitOf(CurC);
    QX := 210; QY := 196; QSc := 760; QDir := 1; QHelm := 2; QGog := 0; QRifle := 2; QSki := 1;
    QHelmH := QS2;
    QTorso := 10; QHeadA := 40;
    QThigh[0] := 20; QShin[0] := 0; QThigh[1] := -20; QShin[1] := 0;
    QUarm[0] := 150; QFarm[0] := 230; QUarm[1] := 60; QFarm[1] := 220;
    QY := QY + (BiPulse - 60) Div 40 * ISin(Frm * BiPulse Div 8) Div 1024;
    If BiReload > 14 Then QHeadA := 0;
    DrawSide;
    If BiFlash > 0 Then
    Begin
      Disc(JSx + SL(22), JSy - SL(1), 8, Rmp(H_YEL, 7));
      Disc(JSx + SL(22), JSy - SL(1), 4, C_WHITE);
    End;
    BiPlate(560, 160, 10);
    BiLoupe(540, 74, 62);
  End
  Else
  Begin
    { vue subjective : allee de neige entre les forets, panneaux rouges }
    BiSway(Sx, Sy);
    X := 316 - (BiAx + Sx) * 3 Div 2; Y := 150 - (BiAy + Sy) * 3 Div 2;
    BiPlate(316, 150, 16);
    { mire ronde }
    R := 46;
    Circle(X, Y, R, C_OUT); Circle(X, Y, R + 1, C_OUT); Circle(X, Y, R + 2, Rmp(H_GRAY, 3));
    HL(X - R, X - 10, Y, C_OUT); HL(X + 10, X + R, Y, C_OUT);
    VL(X, Y - R, Y - 10, C_OUT); VL(X, Y + 10, Y + R, C_OUT);
    Circle(X, Y, 3, Rmp(H_RED, 5));
    If BiFlash > 0 Then RectF(0, PNY - 30, SCRW - 1, PNY - 1, Rmp(H_YEL, 7));
    BiLoupe(560, 70, 56);
  End;
  { cartouches restantes }
  For K := 0 To BiStBul - 1 Do
  Begin
    RectF(12 + K * 9, PNY - 22, 16 + K * 9, PNY - 10, Rmp(H_GOLD, 5));
    RectF(12 + K * 9, PNY - 25, 16 + K * 9, PNY - 22, Rmp(H_BROWN, 3));
  End;
  TSmall(12, PNY - 34, 'Balles au stand', C_WHITE);
  If BiReload > 0 Then TSmallC(316, PNY - 14, 'rechargement...', C_YEL);
  ClipAll;
End;

Procedure BiMakeStand;
Var X, Y, K, C : LongInt;
Begin
  SkyDay(0);
  ClipAll;
  If BiStand = 1 Then
  Begin
    VGrad(0, 0, SCRW - 1, 170, P_SKY, P_SKY + 31);
    Mountains(0, SCRW - 1, 150, 90, 140, 0, 1);
    ForestBand(0, SCRW - 1, 130, 170, 5, 1);
    For Y := 170 To PNY - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 13 - (Y - 170) Div 40);
    For K := 0 To 8 Do SprDraw(SP_PINE + K Mod 3, 380 + K * 30, 172, 120 + Hash(K, 1, 1) Mod 60, 1);
    { tapis et barriere de bois }
    RectF(0, 280, SCRW - 1, 290, Rmp(H_GREEN, 3));
    HL(0, SCRW - 1, 280, Rmp(H_GREEN, 5));
    For K := 0 To 15 Do RectF(K * 44, 226, K * 44 + 5, 290, Rmp(H_BROWN, 3));
    RectF(0, 230, SCRW - 1, 236, Rmp(H_BROWN, 5));
    RectF(0, 254, SCRW - 1, 259, Rmp(H_BROWN, 4));
    HL(0, SCRW - 1, 229, P_SNOW + 15);
    SprDraw(SP_PINE, 40, 230, 400, 0);
    SprDraw(SP_PINE2, 600, 240, 380, 0);
  End
  Else
  Begin
    VGrad(0, 0, SCRW - 1, 130, P_SKY, P_SKY + 31);
    Mountains(0, SCRW - 1, 120, 60, 150, 0, 1);
    { allee : deux forets qui convergent }
    For Y := 120 To PNY - 1 Do
      For X := 0 To SCRW - 1 Do
      Begin
        K := (Y - 120) * 2 + 10;
        If AbsI(X - 316) < K Then C := P_SNOW + 13 + Ord(((Y + AbsI(X - 316) Div 9) Mod 9) = 0) - Ord(Y < 140)
        Else
        Begin
          C := Rmp(H_PINE, 1 + Ord(Bayer[(Y And 3) * 4 + (X And 3)] > 7) + Ord(Y > 260));
          If (Hash(X Div 2, Y Div 2, 3) And 15) = 0 Then C := P_SNOW + 11;
        End;
        Fb[(SCRH - 1 - Y) * SCRW + X] := C;
      End;
    For K := 0 To 6 Do
    Begin
      SprDraw(SP_PINE + K Mod 3, 316 - 20 - K * K * 7 - K * 12, 130 + K * 26, 90 + K * 50, Ord(K < 2));
      SprDraw(SP_PINE + (K + 1) Mod 3, 316 + 20 + K * K * 7 + K * 12, 130 + K * 26, 90 + K * 50, Ord(K < 2));
    End;
    { panneaux rouges a pictogrammes }
    For K := 0 To 1 Do
    Begin
      X := 120 + K * 392;
      RectF(X - 3, 200, X + 3, 290, Rmp(H_GRAY, 3));
      RectF(X - 34, 170, X + 34, 214, Rmp(H_RED, 4));
      RectO(X - 34, 170, X + 34, 214, C_WHITE);
      Disc(X, 192, 14, C_WHITE); Disc(X, 192, 11, Rmp(H_RED, 4));
      RectF(X - 9, 190, X + 9, 194, C_WHITE);
    End;
    TSmallC(120, 218, 'DANGER', C_WHITE);
    TSmallC(512, 218, 'TIR', C_WHITE);
  End;
  FbToBg;
End;

Procedure BiPanel;
Var Tm, X : LongInt;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  If BiFin <> 0 Then Tm := BiTm Else Tm := EvT * 4 + BiPen + BiHand * 100;
  LcdBox(440, PNY + 5, 56, 'VITESSE', IStr(BiV * 36 Div 1000));
  LcdBox(500, PNY + 5, 86, 'TEMPS', TimeStr(Tm));
  TSmall(592, PNY + 5, 'POULS', C_TEXT);
  Heart(600, PNY + 22, BiPulse);
  TSmall(608, PNY + 18, IStr(BiPulse), C_TEXT);
  If CurE = E_BIATH Then
  Begin
    LcdBox(440, PNY + 41, 56, 'TOUCH'#144'S', IStr(BiHits));
    LcdBox(500, PNY + 41, 56, 'MANQU'#144'S', IStr(BiMiss));
    LcdBox(560, PNY + 41, 62, 'BALLES', IStr(BiBul));
  End
  Else
  Begin
    LcdBox(440, PNY + 41, 80, 'RETARD', IStr(BiHand) + ' s');
    LcdBox(524, PNY + 41, 98, 'SAUT', Dec1(EvValX));
  End;
  If X = 0 Then;
End;

Procedure BiDraw;
Var Sc, X, Y, K : LongInt;
Begin
  ClipAll;
  If BiJump <> 0 Then
  Begin
    JpDraw;
    TTextCS(SCRW Div 2, PNY - 18, 'Combin'#130' nordique : le saut', C_WHITE);
    Exit;
  End;
  If EvPhase = 2 Then
  Begin
    If EvBgK <> 200 + BiStand Then
    Begin
      BiMakeStand;
      EvBgK := 200 + BiStand;
    End;
    BgToFb;
    BiStandView;
    BiPanel;
    DrawBig;
    DrawMsg;
    Exit;
  End;
  Sc := BiScreen;
  If BiT[Sc] = T_DOS Then
  Begin
    If EvBgK <> 300 Then
    Begin
      SkyDay(0);
      VGrad(0, 0, SCRW - 1, 118, P_SKY, P_SKY + 31);
      Mountains(204, SCRW - 1, 112, 70, 160, 0, 1);
      ForestBand(204, SCRW - 1, 100, 118, 3, 1);
      FbToBg;
      EvBgK := 300;
    End;
    BgToFb;
    BiBackView;
  End
  Else
  Begin
    If EvBgK <> 100 + Sc Then
    Begin
      BiMakeScreen(Sc);
      EvBgK := 100 + Sc;
    End;
    BgToFb;
    X := (BiD - Sc * BI_SCRL) * SCRW Div BI_SCRL;
    Y := BiGroundY(Sc, Clamp(X, 0, SCRW - 1));
    SetClip(0, 0, SCRW - 1, PNY - 1);
    Shadow(X + 4, Y + 2, 22, 3);
    BiPoseSide(X, Y - 25, 300);
    ClipAll;
    { mini-carte et nom du troncon }
    RectDark(6, 6, 104, 76);
    RectDark(72, 8, 104, 48);
    BiMap(10, 10, 60, 62, False);
    TSmall(74, 12, BiTypeName[BiT[Sc]], C_WHITE);
    TSmall(74, 24, IStr(BiD Div 100) + ' m', C_WHITE);
    TSmall(74, 36, '/' + IStr((BiN * BI_SCRL - BI_SCRL Div 2) Div 100), C_DIM);
  End;
  { jauge de rythme }
  If (Not EvAi) And (EvPhase = 1) Then
  Begin
    RectDark(SCRW - 150, 6, SCRW - 6, 34);
    TSmall(SCRW - 146, 8, 'Rythme', C_WHITE);
    RhythmGauge(SCRW - 146, 20, 136, 0, BiIdeal);
    If BiTuck <> 0 Then TSmall(SCRW - 96, 8, 'DESCENTE', C_YEL);
  End;
  BiPanel;
  DrawBig;
  DrawMsg;
  If K = 0 Then;
End;

{ ==================================================================== }
{ Epreuves 5 et 6 : bobsleigh a deux et luge simple                     }
{ ==================================================================== }

{ La piste est une suite de troncons (longueur, angle du virage, pente).
  Vitesse (m/s) : a = 9,81 x pente - 0,15 - 0,00058 v^2 - frottement de
  la mauvaise ligne. Dans un virage, le bob monte sur le mur : sa
  position laterale p (-1 mur gauche .. +1 mur droit) est attiree vers
  1,3 x p_ideal, ou p_ideal = 0,02 v^2 x courbure (rad/m) ; le pilote la
  corrige (Gauche / Droite). L'ecart a la ligne ideale freine ; au-dela
  du rebord (|p| > 1,05) le bob chavire. Depart : poussee (alternance
  Gauche / Droite) sur 50 m puis Espace pour sauter dans le bob (luge :
  10 m a la pagaie). Vue de derriere dans le tube de glace (tranches en
  perspective dessinees du loin vers le pres), carte a gauche. }

Const
  BO_NSEG = 21;
  BoLen : Array[0..BO_NSEG - 1] Of LongInt = (50, 60, 70, 40, 90, 50, 60, 40, 80, 110, 50, 60, 60, 60, 90, 70, 60, 80, 50, 40, 90);
  BoTurn : Array[0..BO_NSEG - 1] Of LongInt = (0, 0, 60, 0, -150, 0, 90, -90, 0, 200, 0, -70, 70, -70, 0, 120, 0, -100, 0, 0, 0);
  BoGrade : Array[0..BO_NSEG - 1] Of LongInt = (2, 10, 11, 10, 12, 9, 12, 12, 8, 11, 10, 12, 12, 12, 6, 10, 8, 9, 4, 3, -9);
  BO_NS = 84;                       { tranches de la vue }
  BO_F = 300; BO_HC = 16;           { focale (points), hauteur de l'oeil (dm) }

Var
  BoStart, BoEnd, BoFinish : LongInt;    { m }
  BoSegS : Array[0..BO_NSEG] Of LongInt;
  BoS, BoV, BoP, BoPv, BoPeq : Real;
  BoPush, BoIn, BoCap, BoCapT, BoFin, BoTm, BoInter, BoAiT, BoScrape, BoTurnNo : LongInt;
  BoInt : Array[0..2] Of LongInt;
  BoZ : Array[0..BO_NS] Of Real;
  BoMapX, BoMapY : Array[0..400] Of LongInt;
  BoMapN, BoMapOk : LongInt;
  BoSx, BoSy : Array[0..8, 0..1] Of LongInt;

Function BoSeg(S : Real) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < BO_NSEG - 1) And (S >= BoSegS[K + 1]) Do Inc(K);
  BoSeg := K;
End;

{ courbure (rad/m) au point S (virage positif : a droite) }
Function BoCurv(S : Real) : Real;
Var K : LongInt;
Begin
  K := BoSeg(S);
  BoCurv := BoTurn[K] * 3.14159265 / 180 / BoLen[K];
End;

Procedure BoBuild(E : LongInt);
Var K, I, N : LongInt; H, X, Y, Mx1, Mx2, My1, My2 : Real;
Begin
  BoSegS[0] := 0;
  For K := 0 To BO_NSEG - 1 Do BoSegS[K + 1] := BoSegS[K] + BoLen[K];
  If E = E_LUGE Then
  Begin
    BoStart := 160; BoEnd := BoSegS[BO_NSEG - 1];
  End
  Else
  Begin
    BoStart := 0; BoEnd := BoSegS[BO_NSEG - 1];
  End;
  For K := 0 To BO_NS Do BoZ[K] := 2.6 * Exp(K * Ln(130 / 2.6) / BO_NS);
  If BoMapOk = 0 Then
  Begin
    { trace de la carte : integration du cap, mise a l'echelle dans 180 x 280 }
    H := 0; X := 0; Y := 0; N := 0;
    Mx1 := 0; Mx2 := 0; My1 := 0; My2 := 0;
    I := 0;
    While (I <= BoSegS[BO_NSEG]) And (N <= 400) Do
    Begin
      If I Mod 4 = 0 Then
      Begin
        BoMapX[N] := Trunc(X * 10); BoMapY[N] := Trunc(Y * 10);
        If X < Mx1 Then Mx1 := X;
        If X > Mx2 Then Mx2 := X;
        If Y < My1 Then My1 := Y;
        If Y > My2 Then My2 := Y;
        Inc(N);
      End;
      H := H + BoCurv(I) * 1.6;
      X := X + Sin(H); Y := Y + Cos(H);
      Inc(I);
    End;
    BoMapN := N;
    For K := 0 To N - 1 Do
    Begin
      BoMapX[K] := 12 + Trunc((BoMapX[K] / 10 - Mx1) * 172 / (Mx2 - Mx1 + 1));
      BoMapY[K] := 40 + Trunc((BoMapY[K] / 10 - My1) * 250 / (My2 - My1 + 1));
    End;
    BoMapOk := 1;
  End;
End;

Procedure BoInit;
Begin
  BoBuild(CurE);
  BoS := BoStart; BoV := 0; BoP := 0; BoPv := 0; BoPeq := 0;
  BoPush := 0; BoIn := 0; BoCap := 0; BoCapT := 0; BoFin := 0; BoTm := 0; BoInter := 0; BoScrape := 0;
  BoInt[0] := 0; BoInt[1] := 0; BoInt[2] := 0;
  BoAiT := 6;
  RkLast[0] := 0; RkT[0] := 0;
  EvPhase := 0; EvPhT := 0; EvT := 0;
  If (Demo = 0) And (Headless = 0) Then
  Begin
    If CurE = E_BOB Then SetMsg('Gauche / Droite : pousser le bob, Espace : sauter dedans')
    Else SetMsg('Gauche / Droite : pagayer, Espace : s''allonger');
  End;
End;

Procedure BoStep;
Var Q, G, Sk, K : LongInt; A, C, Er, Gr, Pz : Real;
Begin
  Inc(EvPhT);
  Inc(RkT[0]);
  If EvAi Then Sk := AiSkill Else Sk := 0;
  Case EvPhase Of
    0 :
      Begin
        { depart : poussee }
        If EvAi Then
        Begin
          Dec(BoAiT);
          If BoAiT <= 0 Then
          Begin
            If RkLast[0] = 1 Then IR := 1 Else IL := 1;
            BoAiT := (7 + Trunc(BoV)) * (97 + VRnd(MaxI(2, (100 - Sk) * 40 Div 55))) Div 100;
          End;
          If (BoS - BoStart > 38 + (100 - Sk) Div 10) And (CurE = E_BOB) Then IF_ := 1;
          If (BoS - BoStart > 8) And (CurE = E_LUGE) Then IF_ := 1;
        End;
        If IL > 0 Then K := 1 Else If IR > 0 Then K := 2 Else K := 0;
        If K > 0 Then
        Begin
          Q := Stroke(0, K, 7 + Trunc(BoV));
          If CurE = E_BOB Then BoV := BoV + Q / 100 * (0.95 - BoV * 0.075)
          Else BoV := BoV + Q / 100 * (1.1 - BoV * 0.11);
          If BoV < 0 Then BoV := 0;
          If EvT = 0 Then EvT := 1;
          Inc(BoPush);
        End;
        If EvT > 0 Then Inc(EvT);
        BoV := BoV - 0.02;
        If BoV < 0 Then BoV := 0;
        BoS := BoS + BoV * 0.04;
        If ((IF_ > 0) And (BoS - BoStart > 4)) Or (BoS - BoStart > 50) And (CurE = E_BOB) Or
           (BoS - BoStart > 12) And (CurE = E_LUGE) Then
        Begin
          If (CurE = E_BOB) And (BoS - BoStart > 50) And (IF_ = 0) Then
          Begin
            BoV := BoV - 1.5;
            If Headless = 0 Then SetMsg('Saut tardif !');
          End;
          BoIn := 1;
          EvPhase := 1; EvPhT := 0;
          PlaySnd(SN_THUMP);
          If EvT = 0 Then EvT := 1;
        End;
      End;
    1 :
      Begin
        { descente dans le tube }
        Inc(EvT);
        K := BoSeg(BoS);
        Gr := BoGrade[K] / 100;
        C := (BoCurv(BoS - 6) + BoCurv(BoS) * 2 + BoCurv(BoS + 6)) / 4;
        BoPeq := -0.02 * BoV * BoV * C * 1.6;
        If BoPeq > 0.95 Then BoPeq := 0.95;
        If BoPeq < -0.95 Then BoPeq := -0.95;
        { bosses et derive vers l'exterieur }
        A := (BoPeq * 1.25 - BoP) * 0.06 + (VRnd(21) - 10) / 3000;
        If EvAi Then
        Begin
          Pz := BoPeq + (100 - Sk) / 900 * (VRnd(21) - 10);
          If BoP > Pz + 0.06 + (100 - Sk) / 500 Then IL := 1
          Else If BoP < Pz - 0.06 - (100 - Sk) / 500 Then IR := 1;
        End;
        BoPv := BoPv * 0.74 + A;
        If IL > 0 Then BoPv := BoPv - 0.028;
        If IR > 0 Then BoPv := BoPv + 0.028;
        BoP := BoP + BoPv;
        Er := Abs(BoP - BoPeq);
        BoV := BoV + (9.81 * Gr - 0.15 - 0.00058 * BoV * BoV - Er * 1.4) * 0.04;
        If Abs(BoP) > 0.9 Then BoV := BoV - 0.02;
        If BoV < 2 Then BoV := 2;
        If Er > 0.35 Then BoScrape := 4 Else If BoScrape > 0 Then Dec(BoScrape);
        BoS := BoS + BoV * 0.04;
        { temps intermediaires }
        For K := 0 To 2 Do
          If (BoInt[K] = 0) And (BoS >= BoStart + (BoEnd - BoStart) * (K + 1) Div 4) Then
          Begin
            BoInt[K] := EvT * 4;
            If (Headless = 0) And (Not EvAi) Then SetMsg('Interm'#130'diaire ' + IStr(K + 1) + ' : ' + TimeStr(BoInt[K]));
          End;
        If Abs(BoP) > 1.05 Then Inc(BoCapT) Else BoCapT := 0;
        If BoCapT > 4 Then
        Begin
          { chavire }
          BoCap := 1; EvPhase := 3; EvPhT := 0;
          PlaySnd(SN_FALL);
          If Headless = 0 Then SetBig('CHAVIR'#144' !', C_RED, 60);
        End
        Else If BoS >= BoEnd Then
        Begin
          BoFin := 1;
          BoTm := EvT * 4 - Trunc((BoS - BoEnd) / BoV * 100);
          EvPhase := 2; EvPhT := 0;
          PlaySnd(SN_CHEER);
          If Headless = 0 Then SetBig('ARRIV'#144'E', C_YEL, 50);
        End;
      End;
    2 :
      Begin
        { freinage }
        BoV := BoV * 0.95;
        BoS := BoS + BoV * 0.04;
        BoP := BoP * 0.9;
        If (EvPhT > 45) Or (Headless <> 0) Then
        Begin
          EvVal := BoTm; EvOk := 1; EvDone := 1;
        End;
      End;
    3 :
      Begin
        { le bob glisse sur le flanc }
        BoV := BoV * 0.97;
        BoS := BoS + BoV * 0.04;
        If BoP > 0 Then BoP := BoP + 0.03 Else BoP := BoP - 0.03;
        If (EvPhT > 70) Or (Headless <> 0) Then
        Begin
          EvVal := 0; EvOk := 0; EvDone := 1;
        End;
      End;
  End;
  If (EvT > 6000) And (EvDone = 0) Then
  Begin
    EvVal := 0; EvOk := 0; EvDone := 1;
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure BoMap(Full : Boolean);
Var K, X, Y, I, P, N : LongInt;
Begin
  RectF(0, 0, 199, PNY - 1, P_SNOW + 12);
  { foret enneigee dense }
  For K := 0 To 1300 Do
  Begin
    X := 4 + Hash(K, 1, 71) Mod 192; Y := 26 + Hash(K, 2, 71) Mod 284;
    TriF(X, Y - 5, X - 3, Y + 2, X + 3, Y + 2, Rmp(H_PINE, 2 + Hash(K, 3, 71) Mod 3));
    PSet(X, Y - 5, P_SNOW + 15);
    PSet(X - 1, Y - 2, P_SNOW + 14);
  End;
  { piste : bande blanche bordee de bleu }
  For I := 0 To BoMapN - 2 Do
    ThickLine(BoMapX[I], BoMapY[I], BoMapX[I + 1], BoMapY[I + 1], 5, Rmp(H_BLUE, 3));
  For I := 0 To BoMapN - 2 Do
    ThickLine(BoMapX[I], BoMapY[I], BoMapX[I + 1], BoMapY[I + 1], 3, P_SNOW + 15);
  { numeros des virages }
  N := 0;
  For K := 0 To BO_NSEG - 1 Do
    If BoTurn[K] <> 0 Then
    Begin
      Inc(N);
      I := MinI(BoMapN - 1, (BoSegS[K] + BoLen[K] Div 2) Div 4);
      X := BoMapX[I] + 10; Y := BoMapY[I] - 4;
      If X > 186 Then X := BoMapX[I] - 18;
      RectF(X - 1, Y - 1, X + 6 + 7 * Ord(N > 9), Y + 6, C_WHITE);
      TSmall(X, Y, IStr(N), Rmp(H_NAVY, 3));
    End;
  { chalets du depart et de l'arrivee }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then I := BoStart Div 4 Else I := MinI(BoMapN - 1, BoEnd Div 4);
    X := BoMapX[I]; Y := BoMapY[I];
    RectF(X - 8, Y - 14, X + 8, Y - 6, Rmp(H_BROWN, 4));
    TriF(X - 10, Y - 14, X + 10, Y - 14, X, Y - 20, Rmp(H_RED, 4));
    HL(X - 10, X + 10, Y - 14, P_SNOW + 15);
  End;
  RectF(0, 0, 199, 22, C_GRAY);
  Bevel(0, 0, 199, 22, C_WHITE, C_DGRAY);
  If CurE = E_BOB Then TBold(8, 3, 'Piste de bob', C_TITLE) Else TBold(8, 3, 'Piste de luge', C_TITLE);
  RectO(0, 0, 199, PNY - 1, C_OUT);
  If Full Then;
End;

{ tranche K : coordonnees ecran du profil du tube (9 angles) }
Procedure BoSlice(K : LongInt; Xc, Z : Real);
Var J, Cx : LongInt; A, R, H : Real;
Begin
  Cx := 418;
  For J := 0 To 8 Do
  Begin
    A := (J - 4) * 3.14159265 / 8;
    R := 2.0;
    H := R * (1 - Cos(A));
    If (J = 0) Or (J = 8) Then H := H + 0.25;
    BoSx[J, K] := Cx + Trunc((Xc + R * Sin(A) * 1.08) * BO_F / Z);
    BoSy[J, K] := 96 + Trunc((BO_HC / 10 - H) * BO_F / Z);
  End;
End;

Procedure BoTube;
Var I, J, C, St, Sx, Sy, Sc, Fo, Lat, Kk, Pk, Ci : LongInt; Hd, Xc, Z, Z0, Dz, Ss, Cv, Pe : Real;
  Xcs : Array[0..BO_NS] Of Real;
Begin
  { decalage lateral du centre de la piste a chaque profondeur }
  Hd := 0; Xc := 0; Z0 := 0;
  For I := 0 To BO_NS Do
  Begin
    Z := BoZ[I];
    Dz := Z - Z0;
    Hd := Hd + BoCurv(BoS + Z0 + Dz / 2) * Dz;
    If Hd > 1.2 Then Hd := 1.2;
    If Hd < -1.2 Then Hd := -1.2;
    Xc := Xc + Sin(Hd) * Dz;
    Xcs[I] := Xc - Clamp(Trunc(BoP * 100), -110, 110) / 100 * 1.2;
    Z0 := Z;
  End;
  SetClip(204, 0, SCRW - 1, PNY - 1);
  For I := BO_NS - 1 DownTo 0 Do
  Begin
    BoSlice(0, Xcs[I], BoZ[I]);
    BoSlice(1, Xcs[I + 1], BoZ[I + 1]);
    Ss := BoS + BoZ[I];
    St := Trunc(Ss / 4) And 1;
    For J := 0 To 7 Do
    Begin
      Pk := AbsI(J * 2 - 7);              { 1 au fond, 7 au rebord }
      C := P_ICE + 15 - Pk Div 2 - St;
      If (J = 0) Or (J = 7) Then C := P_ICE + 10 - St;
      If I > 60 Then C := FogT[C];
      QuadF(BoSx[J, 0], BoSy[J, 0], BoSx[J + 1, 0], BoSy[J + 1, 0], BoSx[J + 1, 1], BoSy[J + 1, 1], BoSx[J, 1], BoSy[J, 1], C);
    End;
    { rebords bleus }
    C := Rmp(H_BLUE, 4);
    If I > 60 Then C := FogT[C];
    LineC(BoSx[0, 0], BoSy[0, 0], BoSx[0, 1], BoSy[0, 1], C);
    LineC(BoSx[8, 0], BoSy[8, 0], BoSx[8, 1], BoSy[8, 1], C);
    If I < 30 Then
    Begin
      LineC(BoSx[0, 0], BoSy[0, 0] + 1, BoSx[0, 1], BoSy[0, 1] + 1, C);
      LineC(BoSx[8, 0], BoSy[8, 0] + 1, BoSx[8, 1], BoSy[8, 1] + 1, C);
    End;
    { ligne ideale (pointilles) }
    If (I Mod 3 = 0) And (I < 50) And (EvPhase = 1) Then
    Begin
      Cv := BoCurv(Ss);
      Pe := -0.02 * BoV * BoV * Cv * 1.6;
      If Pe > 0.95 Then Pe := 0.95;
      If Pe < -0.95 Then Pe := -0.95;
      J := 4 + Trunc(Pe * 4);
      J := Clamp(J, 0, 7);
      Sx := (BoSx[J, 0] + BoSx[J + 1, 0]) Div 2; Sy := (BoSy[J, 0] + BoSy[J + 1, 0]) Div 2;
      If I < 20 Then RectF(Sx - 1, Sy - 1, Sx + 1, Sy, Rmp(H_RED, 5)) Else PSet(Sx, Sy, Rmp(H_RED, 5));
    End;
    { publicites peintes sur le mur }
    If (Trunc(Ss) Mod 60 < 2) And (I < 40) And (I > 4) Then
    Begin
      Ci := (Trunc(Ss) Div 60) Mod NADS;
      RectF(BoSx[7, 0] - 2, BoSy[7, 0], BoSx[7, 0] + 2, BoSy[6, 0], Rmp(AdBg[Ci], 4));
      RectF(BoSx[1, 0] - 2, BoSy[1, 0], BoSx[1, 0] + 2, BoSy[2, 0], Rmp(AdBg[Ci], 4));
    End;
    { sapins hors du tube }
    Kk := Trunc(Ss / 6);
    If (Trunc((Ss - BoZ[I + 1] + BoZ[I]) / 6) <> Kk) Or (I = 0) Then
      For Lat := 0 To 1 Do
      Begin
        Z := BoZ[I];
        Fo := 0;
        If I > 66 Then Fo := 2 Else If I > 48 Then Fo := 1;
        Cv := 3.2 + (Hash(Kk, Lat, 7) Mod 60) / 10;
        If Lat = 0 Then Cv := -Cv;
        Sx := 418 + Trunc((Xcs[I] + Cv) * BO_F / Z);
        Sy := 96 + Trunc((BO_HC / 10 - 2.1) * BO_F / Z);
        Sc := Trunc(256 * 4.0 / Z);
        If Sc > 900 Then Continue;
        If (Hash(Kk, Lat, 9) And 7) = 0 Then SprDraw(SP_FANS, Sx, Sy, Sc Div 2, Fo)
        Else SprDraw(SP_PINE + Hash(Kk, Lat, 8) Mod 3, Sx, Sy, Sc, Fo);
      End;
  End;
  { la ligne d'arrivee }
  If (BoEnd - BoS > 2.6) And (BoEnd - BoS < 130) Then
  Begin
    I := 0;
    While (I < BO_NS) And (BoZ[I] < BoEnd - BoS) Do Inc(I);
    BoSlice(0, Xcs[I], BoZ[I]);
    For J := 1 To 7 Do LineC(BoSx[J - 1, 0], BoSy[J - 1, 0], BoSx[J, 0], BoSy[J, 0], Rmp(H_RED, 4));
    Sx := (BoSx[0, 0] + BoSx[8, 0]) Div 2;
    RectF(BoSx[0, 0], BoSy[0, 0] - (BoSy[4, 0] - BoSy[0, 0]) - 6, BoSx[8, 0], BoSy[0, 0] - (BoSy[4, 0] - BoSy[0, 0]), Rmp(H_RED, 4));
  End;
  ClipAll;
End;

{ portique de depart et pousseurs vus de dos }
Procedure BoStartView;
Var X, Y, K, A, P, Sh : LongInt;
Begin
  SetClip(204, 0, SCRW - 1, PNY - 1);
  { portique bleu et jaune }
  Sh := Trunc((BoS - BoStart) * 40);
  If Sh < 260 Then
  Begin
    RectF(214 - Sh Div 2, 60 - Sh Div 4, 236 - Sh Div 2, 300, Rmp(H_BLUE, 4));
    RectF(600 + Sh Div 2, 60 - Sh Div 4, 622 + Sh Div 2, 300, Rmp(H_BLUE, 4));
    RectF(214 - Sh Div 2, 50 - Sh Div 4, 622 + Sh Div 2, 78 - Sh Div 4, Rmp(H_BLUE, 4));
    RectF(214 - Sh Div 2, 56 - Sh Div 4, 622 + Sh Div 2, 70 - Sh Div 4, Rmp(H_YEL, 6));
    TTextC(418, 56 - Sh Div 4, 'D'#144'PART  -  LES JEUX D''HIVER', Rmp(H_NAVY, 3));
    HL(214 - Sh Div 2, 622 + Sh Div 2, 50 - Sh Div 4, Rmp(H_BLUE, 6));
  End;
  P := MinI(1024, RkT[0] * 1024 Div MaxI(1, 7 + Trunc(BoV)));
  A := (1024 - ICos(P * 1024 Div 1024)) Div 2;
  If CurE = E_BOB Then
  Begin
    BobBack(418, 222, 56, 0, CmCtry[MaxI(0, CurC)], 0, 0);
    { deux pousseurs penches sur les poignees (au premier plan) }
    For K := 0 To 1 Do
    Begin
      PoseReset;
      SuitOf(CurC);
      QBack := 1; QHelm := 1; QSc := 600;
      QX := 360 + K * 116; QY := 262 + (Ord(K = 1) * 2 - 1) * (A Div 200);
      QTorso := 215;
      If (K = 0) Xor (RkLast[0] = 1) Then
      Begin
        QThigh[0] := 10; QShin[0] := -40; QThigh[1] := 5; QShin[1] := 10;
        QY := QY - 4;
      End
      Else
      Begin
        QThigh[1] := 10; QShin[1] := -40; QThigh[0] := 5; QShin[0] := 10;
      End;
      If K = 0 Then
      Begin
        QUarm[0] := 300; QFarm[0] := 420; QUarm[1] := 470; QFarm[1] := 500;
      End
      Else
      Begin
        QUarm[1] := 300; QFarm[1] := 420; QUarm[0] := 470; QFarm[0] := 500;
      End;
      DrawFront;
    End;
  End
  Else
  Begin
    { lugeur assis qui pagaie sur la glace }
    BobBack(418, 262, 50, 0, CmCtry[MaxI(0, CurC)], 0, 1);
    PoseReset;
    SuitOf(CurC);
    QBack := 1; QHelm := 1; QSc := 300;
    QX := 418; QY := 252; QTorso := 60 + A Div 12;
    QThigh[0] := 250; QThigh[1] := 250; QShin[0] := 250; QShin[1] := 250;
    QUarm[0] := 40 + A Div 10; QUarm[1] := 40 + A Div 10; QFarm[0] := 60 + A Div 8; QFarm[1] := 60 + A Div 8;
    DrawFront;
  End;
  ClipAll;
End;

Procedure BoMakeBg;
Var Y : LongInt;
Begin
  SkyDay(0);
  ClipAll;
  VGrad(204, 0, SCRW - 1, 96, P_SKY, P_SKY + 31);
  Cloud(300, 26, 90, 7); Cloud(540, 40, 70, 8);
  Mountains(204, SCRW - 1, 92, 60, 171, 0, 1);
  ForestBand(204, SCRW - 1, 80, 98, 11, 1);
  For Y := 97 To PNY - 1 Do HL(204, SCRW - 1, Y, P_SNOW + 11 + MinI(4, (Y - 96) Div 40));
  BoMap(True);
  FbToBg;
End;

Procedure BoPanel;
Var Tm, K : LongInt;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  If BoFin <> 0 Then Tm := BoTm Else Tm := EvT * 4;
  LcdBox(442, PNY + 5, 96, 'TEMPS', TimeStr(Tm));
  LcdBox(544, PNY + 5, 78, 'km/h', IStr(Trunc(BoV * 3.6)));
  For K := 0 To 2 Do
  Begin
    TSmall(442 + K * 62, PNY + 44, 'Int. ' + IStr(K + 1), C_TEXT);
    If BoInt[K] > 0 Then TSmall(442 + K * 62, PNY + 56, TimeStr(BoInt[K]), C_TITLE)
    Else TSmall(442 + K * 62, PNY + 56, '--', C_DGRAY);
  End;
  TSmall(442, PNY + 68, IStr(MaxI(0, Trunc(BoEnd - BoS))) + ' m restants', C_DGRAY);
End;

Procedure BoDraw;
Var I, X, Y, Sx, Sy, R, Tl, Sh, Cr : LongInt; A : Real;
Begin
  ClipAll;
  If EvBgK <> 13 Then
  Begin
    BoMakeBg;
    EvBgK := 13;
  End;
  BgToFb;
  { decalage du ciel avec le virage }
  BoTube;
  If EvPhase = 0 Then BoStartView
  Else
  Begin
    { le bob sur le profil du tube, incline selon la position }
    A := BoP * 3.14159265 / 2 * 0.95;
    R := 200;
    Sx := 418 + Trunc(Sin(A) * R * 0.92);
    Sy := 262 - Trunc((1 - Cos(A)) * R * 0.85);
    Tl := Trunc(A * 1024 / 6.2832);
    If EvPhase = 3 Then Tl := Tl + Sgn(Trunc(BoP * 100)) * MinI(400, EvPhT * 14);
    Cr := 2;
    SetClip(204, 0, SCRW - 1, PNY - 1);
    If CurE = E_BOB Then BobBack(Sx, Sy, 64, Tl, CmCtry[MaxI(0, CurC)], Cr, 0)
    Else BobBack(Sx, Sy, 46, Tl, CmCtry[MaxI(0, CurC)], 1, 1);
    { gerbes de glace quand le bob frotte }
    If BoScrape > 0 Then
      For I := 0 To 30 Do
        PSet(Sx + Hash(I, Frm, 1) Mod 90 - 45, Sy + 10 + Hash(I, Frm, 2) Mod 30, C_WHITE);
    { lignes de vitesse }
    If BoV > 25 Then
      For I := 0 To Trunc(BoV) - 25 Do
      Begin
        X := 210 + Hash(I, Frm, 5) Mod 416; Y := 100 + Hash(I, Frm, 6) Mod 200;
        LineC(X, Y, X + (X - 418) Div 8, Y + (Y - 96) Div 8, P_ICE + 15);
      End;
    ClipAll;
  End;
  { position sur la carte }
  I := MinI(BoMapN - 1, Trunc(BoS) Div 4);
  Disc(BoMapX[I], BoMapY[I], 5, C_OUT);
  Disc(BoMapX[I], BoMapY[I], 4, Rmp(H_RED, 5 + (Frm Div 5) Mod 2));
  RectF(200, 0, 203, PNY - 1, C_OUT);
  BoPanel;
  DrawBig;
  DrawMsg;
  If Sh = 0 Then;
End;

{ ==================================================================== }
{ Epreuve 7 : patinage artistique (programme libre d'une minute)        }
{ ==================================================================== }

{ La patinoire est vue de face, en perspective : position (U, Z) en
  metres (U lateral, Z profondeur de 12 a 40 m), cap Hd sur 1024.
  Gauche / Droite tournent, Haut donne de l'elan (a pleine vitesse :
  arabesque), Espace saute (Espace en l'air : un tour de plus, jusqu'a
  trois ; le temps de vol grandit avec la vitesse), Bas juste avant de
  retomber : reception propre ; Bas au sol : pirouette. Notes (sur 6,0)
  de huit juges : technique = 2,0 + 0,8 x valeur des elements (saut
  simple 0,3, double 0,6, triple 1,0 ; pirouette 0,4 ; arabesque 0,3 ;
  un meme element au-dela de deux fois ne vaut que la moitie) - 0,4 par
  chute ; artistique = 3,5 + occupation de la glace + variete + vitesse
  - chutes et chocs contre la bande. }

Const
  FS_TIME = 1500;                  { 60 s }
  FS_HOR = 40; FS_HF = 3510; FS_F = 420;          { camera a 8,4 m, la glace remplit le bas de l'ecran }
  FS_NTR = 160;
  FS_NEL = 5;
  FsElName : Array[0..FS_NEL - 1] Of String[14] = ('saut simple', 'saut double', 'saut triple', 'pirouette', 'arabesque');
  FsElVal : Array[0..FS_NEL - 1] Of LongInt = (3, 6, 10, 4, 3);

Var
  FsU, FsZ, FsV : Real;
  FsHd, FsAir, FsAirT, FsRot, FsRotWant, FsLand, FsSpin, FsArab, FsFall, FsFallN, FsHit, FsLeft : LongInt;
  FsTech, FsArt, FsNote, FsShow, FsAiT, FsAiStep, FsSpeedSum : LongInt;
  FsElN : Array[0..FS_NEL - 1] Of LongInt;
  FsCell : Array[0..23] Of LongInt;
  FsTrU, FsTrZ : Array[0..FS_NTR - 1] Of LongInt;
  FsTrN, FsTrP : LongInt;
  FsLastEl : String[24];
  FsTechJ, FsArtJ : Array[0..7] Of LongInt;

Procedure FsBuild;
Begin
End;

Procedure FsInit;
Var K : LongInt;
Begin
  FsU := 0; FsZ := 30; FsV := 0; FsHd := 512;
  FsAir := 0; FsAirT := 0; FsRot := 0; FsRotWant := 0; FsLand := 0; FsSpin := 0; FsArab := 0; FsFall := 0;
  FsFallN := 0; FsHit := 0; FsLeft := FS_TIME; FsTech := 0; FsArt := 0; FsNote := 0; FsShow := 0;
  FsAiT := 20; FsAiStep := 0; FsSpeedSum := 0;
  For K := 0 To FS_NEL - 1 Do FsElN[K] := 0;
  For K := 0 To 23 Do FsCell[K] := 0;
  FsTrN := 0; FsTrP := 0;
  FsLastEl := '';
  EvPhase := 0; EvPhT := 0;
  JudgesPick(-1);
  If (CurC >= 0) And (CurC < NComp) Then JudgesPick(CmCtry[CurC]);
End;

Procedure FsAddEl(K, Q : LongInt);
Begin
  Inc(FsElN[K]);
  If FsElN[K] > 2 Then Q := Q Div 2;
  FsTech := FsTech + FsElVal[K] * Q Div 100;
  FsLastEl := FsElName[K];
  If Q < 100 Then FsLastEl := FsLastEl + ' (h'#130'sitant)';
End;

{ notes finales des juges }
Procedure FsScore;
Var T, A, K, Cov, Var_, Hi, Lo, S : LongInt;
Begin
  T := 20 + FsTech * 4 Div 5 - FsFallN * 4;
  Cov := 0;
  For K := 0 To 23 Do Cov := Cov + Ord(FsCell[K] <> 0);
  Var_ := 0;
  For K := 0 To FS_NEL - 1 Do Var_ := Var_ + Ord(FsElN[K] > 0);
  A := 35 + Cov * 15 Div 24 + Var_ * 6 Div FS_NEL - FsFallN * 2 - FsHit;
  If FsSpeedSum Div FS_TIME > 400 Then A := A + 4;
  If FsTech < 6 Then A := A - 6;
  T := Clamp(T, 10, 60); A := Clamp(A, 10, 60);
  { huit juges, la note la plus haute et la plus basse ecartees }
  For K := 0 To 7 Do
  Begin
    FsTechJ[K] := Clamp(T + VRnd(3) - 1, 0, 60);
    FsArtJ[K] := Clamp(A + VRnd(3) - 1, 0, 60);
  End;
  Hi := 0; Lo := 0; S := 0;
  For K := 0 To 7 Do
  Begin
    S := S + FsTechJ[K] + FsArtJ[K];
    If FsTechJ[K] + FsArtJ[K] > FsTechJ[Hi] + FsArtJ[Hi] Then Hi := K;
    If FsTechJ[K] + FsArtJ[K] < FsTechJ[Lo] + FsArtJ[Lo] Then Lo := K;
  End;
  If Hi = Lo Then Lo := (Hi + 1) Mod 8;
  S := S - FsTechJ[Hi] - FsArtJ[Hi] - FsTechJ[Lo] - FsArtJ[Lo];
  For K := 0 To 7 Do JgOut[K] := Ord((K = Hi) Or (K = Lo));
  { moyenne des six juges : technique + artistique, x 10 (sur 120) }
  EvVal := (S + 3) Div 6;
  FsTech := 0; FsArt := 0;
  For K := 0 To 7 Do
    If JgOut[K] = 0 Then
    Begin
      FsTech := FsTech + FsTechJ[K]; FsArt := FsArt + FsArtJ[K];
    End;
  FsTech := (FsTech + 3) Div 6; FsArt := (FsArt + 3) Div 6;
End;

{ l'ordinateur suit une choregraphie : tour de la glace, sauts, pirouettes }
Procedure FsAi;
Var Sk, Tu, Tz, Dh, A : LongInt;
Begin
  Sk := AiSkill;
  Dec(FsAiT);
  { cible : un point sur une boucle en huit autour de la glace }
  Tu := 10 * ISin(FsAiStep * 3) Div 1024;
  Tz := 25 + 10 * ISin(FsAiStep * 6) Div 1024;
  A := IAtan(Trunc((FsZ - Tz) * 100), Trunc((Tu - FsU) * 100));
  Dh := ((A - FsHd + 1536) Mod 1024) - 512;
  If FsAir = 0 Then
  Begin
    If Dh > 40 Then IR := 1 Else If Dh < -40 Then IL := 1;
    If (FsV < 6.5) And (FsSpin = 0) And (EvPhT Mod 6 = 0) Then IU := 1;
  End;
  If (Abs(FsU - Tu) < 3) And (Abs(FsZ - Tz) < 3) Then FsAiStep := FsAiStep + 12;
  FsAiStep := FsAiStep + 1;
  If FsAiT <= 0 Then
  Begin
    Case VRnd(5) Of
      0, 1, 2 : If FsV > 4.5 Then
        Begin
          IF_ := 1;
          FsRotWant := 1 + VRnd(1 + Sk Div 35);
          If FsRotWant > 3 Then FsRotWant := 3;
        End;
      3 : If (FsV < 6) And (VRnd(100) < 30 + Sk * 7 Div 10) Then ID := 1;
      4 : IU := 1;
    End;
    FsAiT := 60 + VRnd(60);
  End;
  If FsAir > 0 Then
  Begin
    If (FsRot < FsRotWant) And (FsAir Mod 4 = 0) Then IF_ := 1;
    { reception : Bas au bon moment (selon le niveau) }
    If (FsAirT - FsAir = 3) And (VRnd(100) < 20 + Sk * 8 Div 10) Then ID := 1;
  End;
End;

Procedure FsStep;
Var K, C, A : LongInt; Du, Dz : Real;
Begin
  Inc(EvPhT);
  Case EvPhase Of
    0 :
      Begin
        { salut au public, puis la musique }
        If (EvPhT = 1) And (Headless = 0) Then SetMsg('Programme libre : une minute');
        If EvPhT > 40 Then
        Begin
          EvPhase := 1; EvPhT := 0;
          If Headless = 0 Then PlayMusic(MU_SKATE, 0);
        End;
      End;
    1 :
      Begin
        Dec(FsLeft);
        If EvAi Then FsAi;
        FsSpeedSum := FsSpeedSum + Trunc(FsV * 100);
        If FsFall > 0 Then
        Begin
          Dec(FsFall);
          FsV := FsV * 0.9;
        End
        Else If FsAir > 0 Then
        Begin
          { en l'air }
          Inc(FsAir);
          If (IF_ > 0) And (FsRot < 3) And (FsAir < FsAirT - 4) Then Inc(FsRot);
          If (ID > 0) And (FsAirT - FsAir <= 5) Then FsLand := 1;
          If (ID > 0) And (FsAirT - FsAir > 5) Then FsLand := -1;
          If FsAir >= FsAirT Then
          Begin
            FsAir := 0;
            If (FsLand = 1) Or (FsRot <= 1) And (FsLand = 0) Then
            Begin
              If FsLand = 1 Then FsAddEl(MinI(2, FsRot - 1), 100) Else FsAddEl(0, 50);
              PlaySnd(SN_LAND);
              If FsLand = 1 Then PlaySnd(SN_APPL);
            End
            Else
            Begin
              FsFall := 30; Inc(FsFallN);
              FsLastEl := 'chute';
              PlaySnd(SN_OOH);
            End;
          End;
        End
        Else If FsSpin > 0 Then
        Begin
          Dec(FsSpin);
          FsV := FsV * 0.9;
          If FsSpin = 0 Then
          Begin
            FsAddEl(3, 100);
            PlaySnd(SN_APPL);
          End;
        End
        Else
        Begin
          If IL > 0 Then FsHd := (FsHd + 1024 - 40 * IL) And 1023;
          If IR > 0 Then FsHd := (FsHd + 40 * IR) And 1023;
          If IU > 0 Then
          Begin
            If FsV >= 7.5 Then
            Begin
              If FsArab = 0 Then FsArab := 50;
            End
            Else FsV := FsV + 0.8;
          End;
          If (IF_ > 0) And (FsV > 3) Then
          Begin
            FsAir := 1; FsAirT := 12 + Trunc(FsV * 1.6); FsRot := 1; FsLand := 0;
            PlaySnd(SN_SWISH);
          End
          Else If (ID > 0) And (FsV < 7) And (FsArab = 0) Then FsSpin := 50;
          If FsArab > 0 Then
          Begin
            Dec(FsArab);
            If FsArab = 0 Then FsAddEl(4, 100);
          End;
        End;
        If FsV > 9 Then FsV := 9;
        FsV := FsV * 0.994;
        Du := FsV * ISin(FsHd) / 1024 * 0.04; Dz := -FsV * ICos(FsHd) / 1024 * 0.04;
        FsU := FsU + Du; FsZ := FsZ + Dz;
        { bandes : on rebondit }
        If (FsU < -13.5) Or (FsU > 13.5) Then
        Begin
          FsHd := (1024 - FsHd) And 1023; FsV := FsV * 0.5; Inc(FsHit);
          If FsU < -13.5 Then FsU := -13.5 Else FsU := 13.5;
          PlaySnd(SN_THUMP);
        End;
        If (FsZ < 13) Or (FsZ > 39) Then
        Begin
          FsHd := (512 - FsHd + 1024) And 1023; FsV := FsV * 0.5; Inc(FsHit);
          If FsZ < 13 Then FsZ := 13 Else FsZ := 39;
          PlaySnd(SN_THUMP);
        End;
        { glace occupee (grille 6 x 4) }
        K := Clamp(Trunc((FsU + 14) / 28 * 6), 0, 5) + Clamp(Trunc((FsZ - 12) / 28 * 4), 0, 3) * 6;
        FsCell[K] := 1;
        { traces de lames }
        If (FsAir = 0) And (FsV > 0.5) And (EvPhT Mod 3 = 0) Then
        Begin
          FsTrU[FsTrP] := Trunc(FsU * 100); FsTrZ[FsTrP] := Trunc(FsZ * 100);
          FsTrP := (FsTrP + 1) Mod FS_NTR;
          If FsTrN < FS_NTR Then Inc(FsTrN);
        End;
        If (FsLeft <= 0) And (FsAir = 0) Then
        Begin
          EvPhase := 2; EvPhT := 0;
          FsScore;
          MusicStop;
          PlaySnd(SN_CHEER);
        End;
      End;
    2 :
      Begin
        { salut final, puis les notes une a une }
        FsV := FsV * 0.9;
        If Headless <> 0 Then EvPhT := 400;
        If (EvPhT > 40) And (EvPhT Mod 8 = 0) And (FsShow < 16) Then
        Begin
          Inc(FsShow);
          PlaySnd(SN_BEEP);
        End;
        If EvPhT > 40 + 16 * 8 + 60 Then
        Begin
          EvOk := 1; EvValX := FsTech; EvValY := FsArt;
          EvDone := 1;
        End;
      End;
  End;
  If C = A Then;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Function FsSX(U, Z : Real) : LongInt;
Begin
  FsSX := 316 + Trunc(U * FS_F / Z);
End;

Function FsSY(Z : Real) : LongInt;
Begin
  FsSY := FS_HOR + Trunc(FS_HF / Z);
End;

Procedure FsMakeBg;
Var X, Y, K, Z, C, Xl, Xr, N : LongInt; R : Real;
Begin
  SkyDay(3);
  ClipAll;
  { salle : voute sombre, projecteurs, gradins }
  For Y := 0 To 128 Do HL(0, SCRW - 1, Y, C_NIGHT);
  For K := 0 To 30 Do PSet(Hash(K, 1, 3) Mod SCRW, Hash(K, 2, 3) Mod 20, Rmp(H_GRAY, 3));
  Crowd(0, 22, SCRW - 1, 104, 4, 91);
  { faisceaux des projecteurs (tramage clair) }
  For K := 0 To 4 Do
  Begin
    X := 40 + K * 138;
    Disc(X, 10, 6, Rmp(H_YEL, 7));
    Circle(X, 10, 7, Rmp(H_GRAY, 2));
    For Y := 12 To 128 Do
      For Xl := -((Y - 12) Div 5) To (Y - 12) Div 5 Do
        If Bayer[(Y And 3) * 4 + ((X + Xl) And 3)] < 4 Then
          If (X + Xl >= 0) And (X + Xl < SCRW) Then
            Fb[(SCRH - 1 - Y) * SCRW + X + Xl] := LiteT[Fb[(SCRH - 1 - Y) * SCRW + X + Xl]];
  End;
  { bandeau bleu avec les drapeaux des pays }
  RectF(0, 104, SCRW - 1, 116, Rmp(H_BLUE, 4));
  HL(0, SCRW - 1, 104, Rmp(H_BLUE, 6));
  For K := 0 To 22 Do DrawFlag((K * 7) Mod NCTRY, 6 + K * 27, 106, 18, 9, 0, 0);
  { bande de la patinoire : publicites }
  For K := 0 To 5 Do AdBoard(K * 106, 117, K * 106 + 104, 127, K + 1);
  HL(0, SCRW - 1, 128, C_WHITE);
  { glace en perspective }
  For Y := 129 To PNY - 1 Do
  Begin
    R := FS_HF / (Y - FS_HOR);
    Xl := 316 - Trunc(14 * FS_F / R); Xr := 316 + Trunc(14 * FS_F / R);
    For X := 0 To SCRW - 1 Do
    Begin
      If (X < Xl - 3) Or (X > Xr + 3) Then C := Rmp(H_NAVY, 2)
      Else If (X < Xl) Or (X > Xr) Then C := C_WHITE
      Else
      Begin
        { degrade : glace bleutee au fond, presque blanche devant }
        N := 10 * 16 + (Y - 129) * 80 Div (PNY - 129);
        C := P_ICE + MinI(15, N Div 16 + Ord(Bayer[(Y And 3) * 4 + (X And 3)] < N Mod 16));
        If (X - Xl < 1) Or (Xr - X < 1) Then C := Rmp(H_BLUE, 5);
      End;
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
  End;
  { reflet des publicites et des drapeaux sur la glace }
  For Y := 129 To 150 Do
    For X := 0 To SCRW - 1 Do
      If ((X + Y) And 1) = 0 Then
        If Fb[(SCRH - 1 - Y) * SCRW + X] >= P_ICE Then
          Fb[(SCRH - 1 - Y) * SCRW + X] := ReflT[Fb[(SCRH - 1 - (256 - Y)) * SCRW + X]];
  { reflets des projecteurs : colonnes claires qui s'estompent }
  For K := 0 To 4 Do
  Begin
    X := 40 + K * 138;
    For Y := 130 To 230 Do
      For Xl := -5 To 5 Do
        If (X + Xl >= 0) And (X + Xl < SCRW) Then
          If Bayer[(Y And 3) * 4 + ((X + Xl) And 3)] * 7 + AbsI(Xl) * 9 < 112 - (Y - 130) Then
            Fb[(SCRH - 1 - Y) * SCRW + X + Xl] := LiteT[Fb[(SCRH - 1 - Y) * SCRW + X + Xl]];
  End;
  { cercle central et lignes discretes }
  For K := 0 To 127 Do
  Begin
    X := FsSX(4.5 * ICos(K * 8) / 1024, 26 + 4.5 * ISin(K * 8) / 1024);
    Y := FsSY(26 + 4.5 * ISin(K * 8) / 1024);
    PSet(X, Y, Rmp(H_BLUE, 6));
  End;
  For K := 13 To 39 Do PSet(316, FsSY(K), Rmp(H_RED, 6));
  FbToBg;
  If N = Z Then;
End;

{ pose de la patineuse selon l'element en cours }
Procedure FsPose(X, Y, Sc : LongInt);
Var Side, Back, Fr, K, P : LongInt;
Begin
  PoseReset;
  SuitOf(CurC);
  QX := X; QY := Y; QSc := Sc; QSki := 2; QHelm := 0; QGog := 0;
  If (CurC >= 0) And (CurC < NComp) Then QSkirt := Ord(CmMale[CurC] = 0);
  QS2 := H_SKIN;
  If QSkirt = 0 Then QS2 := QS1;
  { orientation : de face, de dos ou de profil selon le cap }
  K := FsHd;
  If FsSpin > 0 Then K := (FsSpin * 120) And 1023;
  If FsAir > 0 Then K := (FsHd + FsAir * 1024 * FsRot Div MaxI(1, FsAirT)) And 1023;
  Side := AbsI(ISin(K));
  If Side > 700 Then Fr := 0 Else Fr := 1;
  Back := Ord(ICos(K) < 0);
  If FsFall > 0 Then
  Begin
    { assise sur la glace }
    QDir := 1; QTorso := -30; QThigh[0] := 250; QThigh[1] := 230; QShin[0] := 240; QShin[1] := 220;
    QUarm[0] := -100; QFarm[0] := -60; QUarm[1] := -120; QFarm[1] := -80;
    QY := Y + SL(8);
    DrawSide;
    Exit;
  End;
  If Fr = 0 Then
  Begin
    If ISin(K) > 0 Then QDir := 1 Else QDir := -1;
    QTorso := 20; QHeadA := -10;
    If FsArab > 0 Then
    Begin
      QTorso := 230; QHeadA := -200;
      QThigh[0] := 0; QShin[0] := 0; QThigh[1] := -250; QShin[1] := -260;
      QUarm[0] := 250; QFarm[0] := 260; QUarm[1] := -250; QFarm[1] := -260;
    End
    Else If FsAir > 0 Then
    Begin
      QThigh[0] := 10; QShin[0] := 0; QThigh[1] := 20; QShin[1] := -20;
      QUarm[0] := 20; QFarm[0] := 400; QUarm[1] := 30; QFarm[1] := 420;
    End
    Else
    Begin
      P := (EvPhT * 20) And 1023;
      QThigh[0] := 30; QShin[0] := -10;
      QThigh[1] := -40 - ISin(P) Div 40; QShin[1] := -70;
      QUarm[0] := 200; QFarm[0] := 230; QUarm[1] := -180; QFarm[1] := -200;
    End;
    DrawSide;
  End
  Else
  Begin
    QBack := Back;
    QTorso := 10;
    If FsAir > 0 Then
    Begin
      QUarm[0] := -20; QFarm[0] := -60; QUarm[1] := -20; QFarm[1] := -60;
      QThigh[0] := -5; QThigh[1] := 5; QShin[0] := -5; QShin[1] := 5;
    End
    Else If FsSpin > 0 Then
    Begin
      QUarm[0] := 10; QFarm[0] := -80; QUarm[1] := 10; QFarm[1] := -80;
      QThigh[0] := 0; QThigh[1] := 120; QShin[1] := -60;
    End
    Else
    Begin
      QUarm[0] := 220; QFarm[0] := 240; QUarm[1] := 200; QFarm[1] := 230;
      QThigh[0] := 5; QThigh[1] := 30; QShin[1] := 20;
    End;
    DrawFront;
  End;
End;

Procedure FsPanel;
Var K : LongInt;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  LcdBox(442, PNY + 5, 72, 'TEMPS', IStr(MaxI(0, FsLeft) Div 25) + ' s');
  LcdBox(520, PNY + 5, 102, 'TECHNIQUE', Dec1(Clamp(20 + FsTech * 4 Div 5 - FsFallN * 4, 10, 60)));
  TSmall(442, PNY + 44, 'Dernier '#130'l'#130'ment :', C_TEXT);
  TSmall(442, PNY + 56, FsLastEl, C_TITLE);
  For K := 0 To FS_NEL - 1 Do
    If FsElN[K] > 0 Then Disc(446 + K * 12, PNY + 72, 4, Rmp(H_GREEN, 4)) Else Circle(446 + K * 12, PNY + 72, 4, C_DGRAY);
End;

Procedure FsDraw;
Var I, J, X, Y, X2, Y2, Sc, H, P, K : LongInt; Z : Real;
Begin
  ClipAll;
  If EvBgK <> 14 Then
  Begin
    FsMakeBg;
    EvBgK := 14;
  End;
  BgToFb;
  CrowdWave(0, 24, SCRW - 1, 100, 30);
  { traces de lames }
  For I := 1 To FsTrN - 1 Do
  Begin
    J := (FsTrP - I + FS_NTR) Mod FS_NTR;
    P := (J + FS_NTR - 1) Mod FS_NTR;
    If I >= FsTrN - 1 Then Break;
    X := FsSX(FsTrU[J] / 100, FsTrZ[J] / 100); Y := FsSY(FsTrZ[J] / 100);
    X2 := FsSX(FsTrU[P] / 100, FsTrZ[P] / 100); Y2 := FsSY(FsTrZ[P] / 100);
    If AbsI(X - X2) + AbsI(Y - Y2) < 40 Then LineC(X, Y, X2, Y2, P_ICE + 12 + Ord(I > 80));
  End;
  { projecteur qui suit la patineuse }
  X := FsSX(FsU, FsZ); Y := FsSY(FsZ);
  Sc := Trunc(256 * 34 / FsZ);
  For J := -Sc Div 8 To Sc Div 8 Do
    For I := -Sc Div 3 To Sc Div 3 Do
      If I * I * 9 Div MaxI(1, Sc * Sc Div 64) + J * J * 64 Div MaxI(1, Sc * Sc Div 64) < 9 Then
        If (Y + J > 128) And (Y + J < PNY) And (X + I >= 0) And (X + I < SCRW) And (Bayer[((Y + J) And 3) * 4 + ((X + I) And 3)] < 9) Then
          Fb[(SCRH - 1 - (Y + J)) * SCRW + X + I] := LiteT[Fb[(SCRH - 1 - (Y + J)) * SCRW + X + I]];
  { hauteur du saut }
  H := 0;
  If FsAir > 0 Then H := Trunc(ISin(FsAir * 512 Div MaxI(1, FsAirT)) * Sc / 1024 * 0.07);
  { ombre (detachee pendant les sauts) et reflet }
  Shadow(X, Y, Sc Div 12 + 3, Sc Div 60 + 1);
  SetClip(0, 129, SCRW - 1, PNY - 1);
  DMode := 1; ReflY := Y;
  FsPose(X, Y - H - Sc * 21 Div 256, Sc);
  DMode := 0;
  SetClip(0, 0, SCRW - 1, PNY - 1);
  FsPose(X, Y - H - Sc * 21 Div 256, Sc);
  ClipAll;
  If EvPhase = 0 Then TTextCS(SCRW Div 2, 180, 'Le programme va commencer...', C_YEL);
  If EvPhase = 2 Then
  Begin
    { notes : technique puis artistique, huit juges }
    RectDark(10, 140, SCRW - 10, 236);
    TTextSh(18, 144, 'Technique', C_WHITE);
    TTextSh(18, 190, 'Artistique', C_WHITE);
    For K := 0 To 7 Do
    Begin
      X := 110 + K * 62;
      RectF(X, 144, X + 56, 158, Rmp(H_NAVY, 4));
      TSmallC(X + 28, 148, CCode[JgCtry[K]], C_WHITE);
      RectF(X, 160, X + 56, 182, Rmp(H_RED, 3));
      If K < FsShow Then TTextC(X + 28, 163, Dec1(FsTechJ[K]), C_YEL);
      RectF(X, 190, X + 56, 204, Rmp(H_NAVY, 4));
      TSmallC(X + 28, 194, CCode[JgCtry[K]], C_WHITE);
      RectF(X, 206, X + 56, 228, Rmp(H_RED, 3));
      If K + 8 < FsShow Then TTextC(X + 28, 209, Dec1(FsArtJ[K]), C_YEL);
      If (FsShow >= 16) And (JgOut[K] <> 0) Then
      Begin
        LineC(X + 4, 180, X + 52, 162, C_WHITE);
        LineC(X + 4, 226, X + 52, 208, C_WHITE);
      End;
    End;
    If FsShow >= 16 Then
    Begin
      RectDark(SCRW Div 2 - 150, 244, SCRW Div 2 + 150, 270);
      TTextCS(SCRW Div 2, 249, 'Total : ' + Dec1(FsTech) + ' + ' + Dec1(FsArt) + ' = ' + Dec1(EvVal), C_YEL);
    End;
  End;
  FsPanel;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuve 8 : ski acrobatique, sauts (deux sauts)                       }
{ ==================================================================== }

{ Le tremplin envoie le skieur a 15 m/s sous 68 degres (8 points par
  metre : environ 10 m de haut, 3 s de vol). En l'air : Gauche = salto
  arriere (20 pas), Droite = vrille (18 pas, comptee seulement pendant
  un salto, une au plus par salto), Haut = ecart, Bas = groupe. Il
  faut toucher la neige droit (corps a moins de 90 degres de la
  verticale) et toutes figures terminees, sinon c'est la chute.
  Coefficient : salto 1,25, vrille 0,5, ecart et groupe 0,25 (au moins
  0,5). Huit juges notent sur 10 (saut, forme, reception) ; la plus
  haute et la plus basse sont ecartees ; points = moyenne x 3 x
  coefficient ; les deux sauts s'additionnent. }

Const
  AE_PX = 8;
  AE_LX = 285; AE_LY = 222;       { levre du tremplin }

Var
  AeX, AeY, AeVx, AeVy, AeS, AeV : Real;
  AeJump, AeAng, AeSalto, AeSaltoQ, AeTw, AeTwQ, AePose, AePoseT, AeNSal, AeNTw, AeNEc, AeNGr, AeTwIn : LongInt;
  AeLand, AeFallT, AeDD, AePts1, AePts2, AeShow, AeNote, AeAiPlan, AeAiTw, AeQual, AeLate : LongInt;

Procedure AeBuild;
Begin
End;

Procedure AeNew;
Begin
  AeS := 0; AeV := 0; AeX := 0; AeY := 0; AeVx := 0; AeVy := 0;
  AeAng := 0; AeSalto := 0; AeSaltoQ := 0; AeTw := 0; AeTwQ := 0; AePose := 0; AePoseT := 0;
  AeNSal := 0; AeNTw := 0; AeNEc := 0; AeNGr := 0; AeTwIn := 0; AeLand := 0; AeFallT := 0; AeDD := 0;
  AeShow := 0; AeNote := 0; AeLate := 0;
  AeAiPlan := 1; AeAiTw := 0;
  EvPhase := 0; EvPhT := 0;
  JudgesPick(-1);
  If (CurC >= 0) And (CurC < NComp) Then JudgesPick(CmCtry[CurC]);
End;

Procedure AeInit;
Begin
  AeJump := 0; AePts1 := 0; AePts2 := 0;
  AeNew;
End;

{ sol de la piste de reception (y ecran) a l'abscisse X (ecran) }
Function AeGround(X : LongInt) : LongInt; Register;
Begin
  If X < 300 Then AeGround := 330
  Else If X < 380 Then AeGround := 200
  Else If X < 520 Then AeGround := 200 + (X - 380) * 3 Div 4
  Else AeGround := 305;
End;

{ position sur la piste d'elan (S de 0 a 1 : du haut jusqu'a la levre) }
Procedure AeInPos(S : Real; Var X, Y : LongInt);
Begin
  If S < 0.8 Then
  Begin
    X := 40 + Trunc(S / 0.8 * 210); Y := 60 + Trunc(S / 0.8 * 180);
  End
  Else
  Begin
    X := 250 + Trunc((S - 0.8) / 0.2 * 35);
    Y := 240 - Trunc((S - 0.8) / 0.2 * (S - 0.8) / 0.2 * 18);
  End;
End;

Procedure AeFinishJump;
Var Air, Form, Land, Base, K : LongInt;
Begin
  AeDD := AeNSal * 125 + AeNTw * 50 + AeNEc * 25 + AeNGr * 25;
  If AeDD < 50 Then AeDD := 50;
  If AeLand = 1 Then
  Begin
    Air := 80 + AeNSal * 5;
    Form := 70 + AeQual Div 5 - AeLate * 10;
    Land := 60 + AeQual * 4 Div 10;
  End
  Else
  Begin
    Air := 60; Form := 40; Land := 5;
  End;
  Base := (Air * 20 + Form * 50 + Land * 30) Div 100;
  If Base > 100 Then Base := 100;
  K := JudgesScore(Base, 5);                     { somme des six (x 10, sur 600) }
  K := K * 3 * AeDD Div 600;                     { moyenne x 3 x coefficient (x 10) }
  If AeJump = 0 Then AePts1 := K Else AePts2 := K;
End;

Procedure AeStep;
Var Sk, G, K : LongInt; A : Real;
Begin
  Inc(EvPhT);
  If EvAi Then Sk := AiSkill Else Sk := 0;
  Case EvPhase Of
    0 :
      Begin
        If EvAi And (EvPhT > 25) Then IF_ := 1;
        If (IF_ > 0) And (EvPhT > 5) Then
        Begin
          EvPhase := 1; EvPhT := 0; AeV := 0.004;
          { plan de l'ordinateur : nombre de saltos selon son niveau }
          AeAiPlan := 1 + Ord(Sk > 55) + Ord(Sk > 78) - Ord(VRnd(100) > Sk + 20);
          If AeAiPlan < 1 Then AeAiPlan := 1;
          AeAiTw := Ord(Sk > 65) + Ord(Sk > 85);
          PlaySnd(SN_SWISH);
        End;
      End;
    1 :
      Begin
        AeV := AeV + 0.0009;
        AeS := AeS + AeV;
        If AeS >= 1 Then
        Begin
          AeX := 0; AeY := 0;
          AeVx := 16 * 0.375; AeVy := -16 * 0.927;
          EvPhase := 2; EvPhT := 0;
          PlaySnd(SN_WIND);
        End;
      End;
    2 :
      Begin
        { figures demandees }
        If EvAi Then
        Begin
          If (AeSalto = 0) And (AeNSal < AeAiPlan) And (EvPhT > 2) Then IL := 1;
          If (AeSalto >= 2) And (AeSalto <= 3) And (AeTw = 0) And (AeTwIn < 1) And (AeNSal < AeAiTw + Ord(AeAiTw > 1)) Then IR := 1;
          If (AeAiPlan = 1) And (AeNSal = 1) And (AeSalto = 0) And (AeNGr = 0) And (EvPhT < 40) Then ID := 1;
        End;
        If IL > 0 Then
        Begin
          If AeSalto = 0 Then AeSalto := 1 Else Inc(AeSaltoQ);
        End;
        If IR > 0 Then
        Begin
          If AeTw = 0 Then AeTw := 1 Else Inc(AeTwQ);
        End;
        If (IU > 0) And (AePoseT = 0) Then
        Begin
          AePose := 1; AePoseT := 1;
        End;
        If (ID > 0) And (AePoseT = 0) Then
        Begin
          AePose := 2; AePoseT := 1;
        End;
        { salto : un tour en 22 pas (plus vite groupe) }
        If AeSalto > 0 Then
        Begin
          Inc(AeSalto);
          AeAng := AeAng - 1024 Div 20;
          If AeSalto > 20 Then
          Begin
            Inc(AeNSal);
            AeTwIn := 0;
            AeAng := -AeNSal * 1024;
            If AeSaltoQ > 0 Then
            Begin
              Dec(AeSaltoQ); AeSalto := 1;
            End
            Else AeSalto := 0;
          End;
        End;
        If AeTw > 0 Then
        Begin
          Inc(AeTw);
          If AeTw > 18 Then
          Begin
            If (AeSalto > 0) And (AeTwIn < 1) Then
            Begin
              Inc(AeNTw); Inc(AeTwIn);
            End;
            If AeTwQ > 0 Then
            Begin
              Dec(AeTwQ); AeTw := 1;
            End
            Else AeTw := 0;
          End;
        End;
        If AePoseT > 0 Then
        Begin
          Inc(AePoseT);
          If AePoseT > 10 Then
          Begin
            If (AePose = 1) And (AeNEc = 0) And (AeSalto = 0) Then Inc(AeNEc);
            If (AePose = 2) And (AeNGr = 0) And (AeSalto = 0) Then Inc(AeNGr);
            AePoseT := 0; AePose := 0;
          End;
        End;
        AeVy := AeVy + 9.81 * 0.04;
        AeX := AeX + AeVx * 0.04; AeY := AeY + AeVy * 0.04;
        G := AeGround(AE_LX + Trunc(AeX * AE_PX));
        If (AeVy > 0) And (AE_LY + Trunc(AeY * AE_PX) >= G) Then
        Begin
          { reception : droit et figures finies ? }
          K := ((AeAng Mod 1024) + 1024) Mod 1024;
          If K > 512 Then K := K - 1024;
          K := AbsI(K);
          If AeSalto > 0 Then AeLate := 1;
          If (K < 256) And (AeSalto = 0) And (AeTw = 0) And (AePoseT = 0) Then
          Begin
            AeLand := 1; AeQual := 100 - K * 100 Div 256;
            PlaySnd(SN_LAND);
          End
          Else
          Begin
            AeLand := 2;
            PlaySnd(SN_FALL);
            If Headless = 0 Then SetBig('CHUTE', C_RED, 50);
          End;
          AeFinishJump;
          EvPhase := 3; EvPhT := 0;
          AeVx := AeVx * 0.8;
        End;
      End;
    3 :
      Begin
        AeX := AeX + AeVx * 0.04;
        If AE_LX + AeX * AE_PX > 600 Then AeVx := 0;
        AeVx := AeVx * 0.97;
        AeY := (AeGround(AE_LX + Trunc(AeX * AE_PX)) - AE_LY) / AE_PX;
        If (EvPhT = 20) And (AeLand = 1) Then PlaySnd(SN_CHEER);
        If (EvPhT > 45) Or (Headless <> 0) Then
        Begin
          EvPhase := 4; EvPhT := 0;
        End;
      End;
    4 :
      Begin
        If Headless <> 0 Then EvPhT := 300;
        If (EvPhT Mod 8 = 0) And (AeShow < JgN) Then
        Begin
          Inc(AeShow);
          PlaySnd(SN_BEEP);
        End;
        If (AeShow >= JgN) And (AeNote = 0) And (EvPhT > JgN * 8 + 6) Then
        Begin
          AeNote := 1;
          PlaySnd(SN_BEEP2);
        End;
        If EvPhT > JgN * 8 + 55 Then
        Begin
          If AeJump = 0 Then
          Begin
            AeJump := 1;
            AeNew;
            If (Headless = 0) And (Demo = 0) Then SetMsg('Deuxi'#138'me saut : Espace');
          End
          Else
          Begin
            EvVal := AePts1 + AePts2; EvValX := AePts1; EvValY := AePts2; EvOk := 1;
            EvDone := 1;
          End;
        End;
      End;
  End;
  If A = 0 Then;
End;

{ ---- dessin ---- }

Procedure AeMakeBg;
Var X, Y, K, G, C : LongInt;
Begin
  SkyDay(2);
  ClipAll;
  VGrad(0, 0, SCRW - 1, 220, P_SKY, P_SKY + 31);
  Cloud(470, 50, 110, 21); Cloud(160, 30, 80, 22);
  Mountains(0, SCRW - 1, 210, 140, 181, 0, 1);
  Mountains(0, SCRW - 1, 240, 90, 184, 0, 0);
  ForestBand(0, SCRW - 1, 220, 250, 15, 1);
  For Y := 250 To PNY - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 12 - (Y - 250) Div 30);
  { gradins de l'aire d'arrivee }
  Crowd(420, 236, SCRW - 1, 290, 4, 101);
  RectF(420, 290, SCRW - 1, 294, Rmp(H_GRAY, 4));
  { piste d'elan : rampe enneigee sur pilotis }
  For K := 0 To 210 Do
  Begin
    X := 40 + K; Y := 60 + K * 180 Div 210;
    VL(X, Y, Y + 5, P_SNOW + 14);
    PSet(X, Y - 1, C_WHITE);
    If K Mod 30 = 0 Then
    Begin
      VL(X, Y + 6, 330, Rmp(H_BROWN, 3));
      VL(X + 1, Y + 6, 330, Rmp(H_BROWN, 4));
    End;
  End;
  For K := 0 To 6 Do Pine(20 + K * 34, 330, 60 + Hash(K, 1, 3) Mod 40, 2, K);
  { tremplin }
  For K := 0 To 35 Do
  Begin
    X := 250 + K; Y := 240 - K * K * 18 Div (35 * 35);
    VL(X, Y, 250, Rmp(H_BLUE, 4 + Ord(K > 30)));
    PSet(X, Y, C_WHITE);
  End;
  { table et piste de reception }
  For X := 300 To SCRW - 1 Do
  Begin
    G := AeGround(X);
    For Y := G To PNY - 1 Do
    Begin
      C := P_SNOW + 14 - MinI(4, (Y - G) Div 16);
      If Y - G < 2 Then C := C_WHITE;
      Fb[(SCRH - 1 - Y) * SCRW + X] := C;
    End;
    { lignes de couleur sur la pente }
    If (X > 380) And (X < 520) And (X Mod 28 < 2) Then VL(X, G, G + 3, Rmp(H_BLUE, 4));
  End;
  RectF(296, 200, 300, PNY - 1, P_SNOW + 9);
  For K := 0 To 2 Do FlagPole(320 + K * 22, 200, 30, (K * 5 + 2) Mod NCTRY, 14, 9, K * 20);
  RectF(390, 150, 500, 164, Rmp(H_NAVY, 4));
  TSmallC(445, 154, 'LES JEUX D''HIVER', C_WHITE);
  VL(390, 164, 205, Rmp(H_GRAY, 2)); VL(500, 164, 290, Rmp(H_GRAY, 2));
  For K := 0 To 4 Do AdBoard(420 + K * 42, 294, 460 + K * 42, 304, K + 2);
  FbToBg;
End;

Procedure AePoseDraw(X, Y : LongInt);
Var Tw, Box, Sc : LongInt;
Begin
  Sc := 230;
  PoseReset;
  SuitOf(CurC);
  QX := X; QY := Y; QSc := Sc; QDir := 1; QSki := 1; QHelm := 1; QGog := 1; QHelmH := QS2;
  Tw := 0;
  If AeTw > 0 Then Tw := (AeTw * 4 Div 18) Mod 4;
  If EvPhase = 2 Then
  Begin
    If AeSalto > 0 Then
    Begin
      QTorso := 0; QThigh[0] := 0; QThigh[1] := 0; QShin[0] := 0; QShin[1] := 0;
      QUarm[0] := 120; QFarm[0] := 150; QUarm[1] := -100; QFarm[1] := -120;
    End
    Else
    Begin
      QTorso := 0; QThigh[0] := 10; QThigh[1] := -5; QShin[0] := 0; QShin[1] := -5;
      QUarm[0] := 200; QFarm[0] := 240; QUarm[1] := -150; QFarm[1] := -200;
    End;
    If AePose = 1 Then
    Begin
      QThigh[0] := 170; QShin[0] := 170; QThigh[1] := -170; QShin[1] := -170;
      QUarm[0] := 300; QUarm[1] := -300; QFarm[0] := 300; QFarm[1] := -300;
    End
    Else If AePose = 2 Then
    Begin
      QTorso := 80; QThigh[0] := 300; QThigh[1] := 290; QShin[0] := -40; QShin[1] := -50;
      QUarm[0] := 220; QFarm[0] := 120; QUarm[1] := 210; QFarm[1] := 110;
    End;
    If (Tw = 1) Or (Tw = 3) Then
    Begin
      QBack := Ord(Tw = 3);
      QThigh[0] := 0; QThigh[1] := 0; QShin[0] := 0; QShin[1] := 0;
      QUarm[0] := 30; QUarm[1] := 30; QFarm[0] := 40; QFarm[1] := 40;
      DrawFront;
    End
    Else
    Begin
      If Tw = 2 Then QDir := -1;
      DrawSide;
    End;
  End
  Else If (EvPhase >= 3) And (AeLand = 2) Then
  Begin
    { chute dans la pente }
    QTorso := 250; QThigh[0] := -230; QThigh[1] := -250; QShin[0] := -250; QShin[1] := -240;
    QUarm[0] := 200; QUarm[1] := 260; QFarm[0] := 230; QFarm[1] := 300; QFoot[0] := 60; QFoot[1] := 120;
    QY := Y + SL(14);
    DrawSide;
  End
  Else If EvPhase >= 3 Then
  Begin
    QTorso := 30; QThigh[0] := 60; QThigh[1] := 55; QShin[0] := -20; QShin[1] := -25;
    If EvPhT > 15 Then
    Begin
      QUarm[0] := 470; QFarm[0] := 480; QUarm[1] := 440; QFarm[1] := 460;
    End
    Else
    Begin
      QUarm[0] := 120; QFarm[0] := 150; QUarm[1] := 100; QFarm[1] := 130;
    End;
    DrawSide;
  End
  Else
  Begin
    { elan : position de recherche de vitesse }
    QTorso := 160; QHeadA := -80; QThigh[0] := 160; QThigh[1] := 150; QShin[0] := -60; QShin[1] := -70;
    QUarm[0] := 100; QFarm[0] := 160; QUarm[1] := 90; QFarm[1] := 150;
    If EvPhase = 0 Then
    Begin
      QTorso := 20; QThigh[0] := 20; QThigh[1] := 10; QShin[0] := -10; QShin[1] := -10;
      QUarm[0] := 40; QFarm[0] := 60; QUarm[1] := 20; QFarm[1] := 40; QPole := 0;
    End;
    DrawSide;
  End;
  If Box = 0 Then;
End;

Procedure AePanel;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  LcdBox(442, PNY + 5, 86, 'SAUT 1', Dec1(AePts1));
  If AeJump > 0 Then LcdBox(534, PNY + 5, 88, 'SAUT 2', Dec1(AePts2)) Else LcdBox(534, PNY + 5, 88, 'SAUT 2', '---');
  TSmall(442, PNY + 42, 'Saltos : ' + IStr(AeNSal) + '  Vrilles : ' + IStr(AeNTw), C_TEXT);
  TSmall(442, PNY + 54, 'Coefficient : ' + Dec2(AeNSal * 125 + AeNTw * 50 + AeNEc * 25 + AeNGr * 25), C_TEXT);
  TSmall(442, PNY + 66, 'Saut ' + IStr(AeJump + 1) + ' sur 2', C_DGRAY);
End;

Procedure AeDraw;
Var X, Y, Cx, Cy, A, G : LongInt;
Begin
  ClipAll;
  If EvBgK <> 15 Then
  Begin
    AeMakeBg;
    EvBgK := 15;
  End;
  BgToFb;
  CrowdWave(420, 238, SCRW - 1, 288, 20);
  If EvPhase <= 1 Then
  Begin
    AeInPos(AeS, X, Y);
    AePoseDraw(X, Y - 20);
  End
  Else
  Begin
    X := AE_LX + Trunc(AeX * AE_PX); Y := AE_LY + Trunc(AeY * AE_PX);
    G := AeGround(X);
    If EvPhase = 2 Then
    Begin
      If G > Y Then Shadow(X, G, 10, 2);
      { figure tournee autour du bassin (salto) }
      Cx := X; Cy := Y - 20;
      KeyBoxBegin(Cx - 50, Cy - 50, Cx + 50, Cy + 50);
      SetClip(Cx - 50, Cy - 50, Cx + 50, Cy + 50);
      AePoseDraw(Cx, Cy);
      KeyBoxGrab(Cx - 50, Cy - 50, Cx + 50, Cy + 50);
      { on remet le fond }
      For A := Cy - 50 To Cy + 50 Do
        If (A >= 0) And (A < SCRH) Then
          Move(Bg[(SCRH - 1 - A) * SCRW + MaxI(0, Cx - 50)], Fb[(SCRH - 1 - A) * SCRW + MaxI(0, Cx - 50)], MinI(101, SCRW - MaxI(0, Cx - 50)));
      ClipAll;
      SetClip(0, 0, SCRW - 1, PNY - 1);
      KeyBoxPut(Cx - 50, Cy - 50, Cx + 50, Cy + 50, Cx, Cy, AeAng And 1023);
      ClipAll;
    End
    Else AePoseDraw(X, Y - 20);
  End;
  If EvPhase = 4 Then
  Begin
    If AeNote <> 0 Then
    Begin
      If AeJump = 0 Then JudgesDraw(16, 8, AeShow, Dec1(AePts1), 'Coefficient ' + Dec2(AeDD))
      Else JudgesDraw(16, 8, AeShow, Dec1(AePts2), 'Coefficient ' + Dec2(AeDD) + '   Total : ' + Dec1(AePts1 + AePts2));
    End
    Else JudgesDraw(16, 8, AeShow, '', '');
  End;
  If (EvPhase = 0) And (Not EvAi) And ((Frm Div 12) Mod 2 = 0) Then TTextCS(SCRW Div 2, 100, 'ESPACE : partir', C_YEL);
  AePanel;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuve 9 : slalom geant                                              }
{ ==================================================================== }

{ Vue de dessus en trois quarts, la pente descend vers le bas de
  l'ecran (6 points par metre). Le skieur a un cap A (0 = tout droit
  dans la pente, Gauche / Droite par crans de 11 degres) ; acceleration
  = 9,81 x 0,26 x cos A - 0,0016 v^2, chaque virage freine (derapage) ;
  Bas : position de recherche de vitesse (moins de trainee, virages
  plus larges). Portes rouges et bleues tous les 30 m (8 m de large) :
  porte manquee = 5 s de penalite ; filets et arbres : chute (3 s). }

Const
  GS_PX = 6;
  GS_NG = 42;                      { portes }
  GS_LEN = 1300;                   { m }
  GS_W = 24;                       { demi-largeur de la piste (m) }

Var
  GsGx, GsGy : Array[0..GS_NG - 1] Of LongInt;    { cm }
  GsX, GsY, GsV : Real;
  GsA, GsNext, GsMiss, GsPen, GsFall, GsFin, GsTm, GsTuck, GsAiT, GsSpray, GsHitP : LongInt;
  GsTrX, GsTrY : Array[0..199] Of LongInt;
  GsTrN, GsTrP : LongInt;
  GsTile : Array[0..SCRW * 128 - 1] Of Byte;
  GsTileOk : LongInt;

Function GsCenter(Y : LongInt) : LongInt; Register;     { centre de la piste (cm) a la distance Y (cm) }
Begin
  GsCenter := 900 * ISin(Y Div 900) Div 1024 + 500 * ISin(Y Div 370 + 200) Div 1024;
End;

Procedure GsBuild;
Var K, S : LongInt;
Begin
  For K := 0 To GS_NG - 1 Do
  Begin
    GsGy[K] := 3000 + K * 3000;
    If K Mod 2 = 0 Then S := 1 Else S := -1;
    GsGx[K] := GsCenter(GsGy[K]) + S * (500 + Hash(K, 0, 51) Mod 500);
  End;
End;

Procedure GsInit;
Begin
  GsBuild;
  GsX := GsCenter(0) / 100; GsY := 0; GsV := 0;
  GsA := 0; GsNext := 0; GsMiss := 0; GsPen := 0; GsFall := 0; GsFin := 0; GsTm := 0; GsTuck := 0;
  GsAiT := 0; GsSpray := 0; GsHitP := 0; GsTrN := 0; GsTrP := 0;
  EvPhase := 0; EvPhT := 0; EvT := 0;
  If (Demo = 0) And (Headless = 0) Then SetMsg('Espace : partir ; Gauche / Droite : tourner ; Bas : schuss');
End;

Procedure GsStep;
Var Sk, K, Gx, Want, Dx, Ox : LongInt; Ar, Acc, Dy : Real;
Begin
  Inc(EvPhT);
  If EvAi Then Sk := AiSkill Else Sk := 0;
  Case EvPhase Of
    0 :
      Begin
        If EvAi And (EvPhT > 20) Then IF_ := 1;
        If (IF_ > 0) And (EvPhT > 3) Then
        Begin
          EvPhase := 1; EvPhT := 0; GsV := 3;
          PlaySnd(SN_BEEP2);
        End;
      End;
    1 :
      Begin
        Inc(EvT);
        If GsFall > 0 Then
        Begin
          Dec(GsFall);
          GsV := GsV * 0.85;
          If GsFall = 0 Then
          Begin
            GsA := 0; GsV := 2;
          End;
        End
        Else
        Begin
          If EvAi Then
          Begin
            { vise un point a l'interieur de la porte suivante }
            If GsNext < GS_NG Then
            Begin
              Gx := GsGx[GsNext];
              If GsNext Mod 2 = 0 Then Gx := Gx - 250 Else Gx := Gx + 250;
              Dy := (GsGy[GsNext] - GsY * 100);
              If Dy < 300 Then Dy := 300;
              Want := Trunc(ArcTan((Gx - GsX * 100) / Dy) * 180 / 3.14159265 / 11);
              Want := Clamp(Want, -6, 6);
            End
            Else Want := 0;
            Dec(GsAiT);
            If GsAiT <= 0 Then
            Begin
              If GsA < Want Then IR := 1 Else If GsA > Want Then IL := 1;
              GsAiT := 1 + (100 - Sk) Div 12 + VRnd(2);
            End;
            GsTuck := Ord((Abs(Want) <= 1) And (Sk > 60));
          End
          Else
          Begin
            If ID > 0 Then GsTuck := 1;
            If (IL > 0) Or (IR > 0) Or (IU > 0) Then GsTuck := 0;
          End;
          If IL > 0 Then
          Begin
            Dec(GsA); GsV := GsV * (0.985 - GsTuck * 0.02); GsSpray := 6;
          End;
          If IR > 0 Then
          Begin
            Inc(GsA); GsV := GsV * (0.985 - GsTuck * 0.02); GsSpray := 6;
          End;
          GsA := Clamp(GsA, -7, 7);
          Ar := GsA * 11 * 3.14159265 / 180;
          Acc := 9.81 * 0.26 * Cos(Ar) - 0.0016 * GsV * GsV * (1 - GsTuck * 0.4) - 0.3;
          GsV := GsV + Acc * 0.04;
          If GsV < 0.5 Then GsV := 0.5;
          If GsSpray > 0 Then Dec(GsSpray);
        End;
        Ox := Trunc(GsX * 100);
        GsX := GsX + GsV * Sin(GsA * 11 * 3.14159265 / 180) * 0.04;
        GsY := GsY + GsV * Cos(GsA * 11 * 3.14159265 / 180) * 0.04;
        { portes }
        If (GsNext < GS_NG) And (GsY * 100 >= GsGy[GsNext]) Then
        Begin
          Dx := Trunc(GsX * 100) - GsGx[GsNext];
          If (GsNext Mod 2 = 0) And (Dx >= -800) And (Dx <= 0) Or (GsNext Mod 2 = 1) And (Dx <= 800) And (Dx >= 0) Then
          Begin
            If (AbsI(Dx) < 60) Or (AbsI(Dx) > 740) Then
            Begin
              GsV := GsV * 0.92; GsHitP := 6;
              PlaySnd(SN_GATE);
            End;
          End
          Else
          Begin
            Inc(GsMiss); GsPen := GsPen + 500;
            If Headless = 0 Then SetMsg('Porte manqu'#130'e : + 5 s');
            PlaySnd(SN_DENY);
          End;
          Inc(GsNext);
        End;
        { bords de la piste : filets et arbres }
        If (GsFall = 0) And (Abs(GsX * 100 - GsCenter(Trunc(GsY * 100))) > GS_W * 100) Then
        Begin
          GsFall := 40; GsPen := GsPen + 300;
          If GsX * 100 > GsCenter(Trunc(GsY * 100)) Then GsX := (GsCenter(Trunc(GsY * 100)) + GS_W * 100 - 200) / 100
          Else GsX := (GsCenter(Trunc(GsY * 100)) - GS_W * 100 + 200) / 100;
          PlaySnd(SN_FALL);
          If Headless = 0 Then SetBig('CHUTE', C_RED, 40);
        End;
        { traces }
        If EvT Mod 2 = 0 Then
        Begin
          GsTrX[GsTrP] := Trunc(GsX * 100); GsTrY[GsTrP] := Trunc(GsY * 100);
          GsTrP := (GsTrP + 1) Mod 200;
          If GsTrN < 200 Then Inc(GsTrN);
        End;
        If GsY >= GS_LEN Then
        Begin
          GsFin := 1;
          GsTm := EvT * 4 + GsPen;
          EvPhase := 2; EvPhT := 0;
          PlaySnd(SN_CHEER);
          If Headless = 0 Then SetBig('ARRIV'#144'E', C_YEL, 50);
        End;
        If EvT > 8000 Then
        Begin
          EvOk := 0; EvVal := 0; EvDone := 1;
        End;
      End;
    2 :
      Begin
        GsV := GsV * 0.93;
        GsY := GsY + GsV * 0.04;
        If (EvPhT > 45) Or (Headless <> 0) Then
        Begin
          EvVal := GsTm; EvValX := GsMiss; EvOk := 1; EvDone := 1;
        End;
      End;
  End;
  If Ox = 0 Then;
End;

{ ---- dessin ---- }

Procedure GsMakeTile;
Var X, Y, C : LongInt;
Begin
  For Y := 0 To 127 Do
    For X := 0 To SCRW - 1 Do
    Begin
      C := P_SNOW + 14 + Ord(Bayer[(Y And 3) * 4 + (X And 3)] < 5) - Ord((Hash(X Div 3, Y Div 2, 61) And 31) = 0) * 2;
      If ((X * 3 + Y * 7) Mod 97) = 0 Then C := P_SNOW + 11;
      GsTile[Y * SCRW + X] := C;
    End;
  GsTileOk := 1;
End;

Function GsSX(Xcm, Ycm : LongInt) : LongInt; Register;
Begin
  GsSX := 316 + (Xcm - Trunc(GsX * 100)) * GS_PX Div 100 + (Trunc(GsX * 100) - GsCenter(Trunc(GsY * 100))) * GS_PX Div 300;
End;

Function GsSY(Ycm : LongInt) : LongInt; Register;
Begin
  GsSY := 92 + (Ycm - Trunc(GsY * 100)) * GS_PX Div 100;
End;

Procedure GsDraw;
Var X, Y, K, Wy, Cx, Sx, Sy, Sx2, Sy2, Ed, A, I, J, C, Fy : LongInt;
Begin
  ClipAll;
  If GsTileOk = 0 Then GsMakeTile;
  If EvBgK <> 16 Then
  Begin
    SkyDay(0);
    EvBgK := 16;
  End;
  { neige qui defile }
  Fy := Trunc(GsY * GS_PX);
  For Y := 0 To PNY - 1 Do
    Move(GsTile[((Y + Fy) And 127) * SCRW], Fb[(SCRH - 1 - Y) * SCRW], SCRW);
  { bords de la piste : neige profonde, filets orange, sapins }
  For Y := 0 To PNY - 1 Do
  Begin
    Wy := Trunc(GsY * 100) + (Y - 92) * 100 Div GS_PX;
    Cx := GsCenter(Wy);
    Sx := GsSX(Cx - GS_W * 100, Wy); Sx2 := GsSX(Cx + GS_W * 100, Wy);
    If Sx > 0 Then HL(0, Sx - 1, Y, P_SNOW + 11 + Ord(((Y + Fy) Div 3 + 0) Mod 5 = 0));
    If Sx2 < SCRW - 1 Then HL(Sx2 + 1, SCRW - 1, Y, P_SNOW + 11 + Ord(((Y + Fy) Div 3) Mod 5 = 0));
    PSet(Sx, Y, Rmp(H_ORANGE, 5)); PSet(Sx - 1, Y, Rmp(H_ORANGE, 4));
    PSet(Sx2, Y, Rmp(H_ORANGE, 5)); PSet(Sx2 + 1, Y, Rmp(H_ORANGE, 4));
    If ((Wy Div 100) Mod 4 = 0) Then
    Begin
      VL(Sx - 1, Y - 6, Y, Rmp(H_GRAY, 2));
      VL(Sx2 + 1, Y - 6, Y, Rmp(H_GRAY, 2));
    End;
  End;
  { traces de ski }
  For I := 1 To GsTrN - 2 Do
  Begin
    J := (GsTrP - I + 200) Mod 200;
    K := (J + 199) Mod 200;
    LineC(GsSX(GsTrX[J], GsTrY[J]) - 2, GsSY(GsTrY[J]), GsSX(GsTrX[K], GsTrY[K]) - 2, GsSY(GsTrY[K]), P_SNOW + 10);
    LineC(GsSX(GsTrX[J], GsTrY[J]) + 2, GsSY(GsTrY[J]), GsSX(GsTrX[K], GsTrY[K]) + 2, GsSY(GsTrY[K]), P_SNOW + 10);
  End;
  { sapins et spectateurs en dehors, du haut vers le bas }
  SetClip(0, 0, SCRW - 1, PNY - 1);
  For K := Trunc(GsY) Div 5 - 4 To Trunc(GsY) Div 5 + 12 Do
  Begin
    Wy := K * 500;
    Sy := GsSY(Wy);
    For I := 0 To 2 Do
    Begin
      Cx := GsCenter(Wy);
      Ed := GS_W * 100 + 400 + Hash(K, I, 3) Mod 2500;
      Sx := GsSX(Cx - Ed, Wy); Sx2 := GsSX(Cx + Ed + 300, Wy);
      SprDraw(SP_PINE + Hash(K, I, 4) Mod 3, Sx, Sy, 170 + Hash(K, I, 5) Mod 90, 0);
      SprDraw(SP_PINE + Hash(K, I, 6) Mod 3, Sx2, Sy, 170 + Hash(K, I, 7) Mod 90, 0);
    End;
    If (K Mod 7) = 3 Then SprDraw(SP_FANS, GsSX(GsCenter(Wy) + GS_W * 100 + 500, Wy), Sy, 200, 0);
  End;
  { portes }
  For K := MaxI(0, GsNext - 2) To MinI(GS_NG - 1, GsNext + 3) Do
  Begin
    Sy := GsSY(GsGy[K]);
    If (Sy < -50) Or (Sy > PNY + 50) Then Continue;
    If K Mod 2 = 0 Then
    Begin
      Sx := GsSX(GsGx[K] - 800, GsGy[K]); Sx2 := GsSX(GsGx[K], GsGy[K]); C := SP_FLAGR;
    End
    Else
    Begin
      Sx := GsSX(GsGx[K], GsGy[K]); Sx2 := GsSX(GsGx[K] + 800, GsGy[K]); C := SP_FLAGB;
    End;
    Shadow(Sx + 4, Sy, 5, 2); Shadow(Sx2 + 4, Sy, 5, 2);
    SprDraw(C, Sx + 6, Sy, 300, 0);
    SprDraw(C, Sx2 + 6, Sy, 300, 0);
    If K = GsNext Then
    Begin
      RectF(Sx, Sy + 2, Sx2, Sy + 2, P_SNOW + 9);
    End;
  End;
  { arrivee }
  Sy := GsSY(GS_LEN * 100);
  If (Sy > -40) And (Sy < PNY + 40) Then
  Begin
    Cx := GsCenter(GS_LEN * 100);
    Sx := GsSX(Cx - GS_W * 100, GS_LEN * 100); Sx2 := GsSX(Cx + GS_W * 100, GS_LEN * 100);
    For X := Sx To Sx2 Do
      If ((X - Sx) Div 6) Mod 2 = 0 Then RectF(X, Sy - 2, X, Sy + 2, Rmp(H_RED, 4));
    RectF(Sx, Sy - 46, Sx2, Sy - 34, Rmp(H_RED, 4));
    TTextC((Sx + Sx2) Div 2, Sy - 47, 'ARRIV'#144'E', C_WHITE);
    VL(Sx, Sy - 46, Sy, Rmp(H_GRAY, 2)); VL(Sx2, Sy - 46, Sy, Rmp(H_GRAY, 2));
    Crowd(Sx - 120, Sy + 6, Sx2 + 120, Sy + 40, 4, 121);
  End;
  { le skieur vu de dos (de trois quarts), skis orientes selon le cap }
  X := GsSX(Trunc(GsX * 100), Trunc(GsY * 100)); Y := GsSY(Trunc(GsY * 100));
  A := GsA * 11 * 1024 Div 360;
  Shadow(X + 3, Y + 2, 10, 3);
  For K := -1 To 1 Do
    If K <> 0 Then
    Begin
      Sx := X + K * 4 + ISin(A) * 14 Div 1024; Sy := Y + ICos(A) * 14 Div 1024;
      Sx2 := X + K * 4 - ISin(A) * 10 Div 1024; Sy2 := Y - ICos(A) * 10 Div 1024;
      ThickLine(Sx2, Sy2, Sx, Sy, 2, C_OUT);
      LineC(Sx2, Sy2, Sx, Sy, Rmp(H_RED, 5));
    End;
  PoseReset;
  SuitOf(CurC);
  QX := X; QY := Y - 14; QSc := 300; QBack := 1; QHelm := 1; QPole := 1; QHelmH := QS2;
  If GsFall > 0 Then
  Begin
    QTorso := 200; QY := Y - 4; QThigh[0] := 200; QThigh[1] := 220; QShin[0] := 100; QShin[1] := 120;
    QUarm[0] := 200; QUarm[1] := 200;
  End
  Else If GsTuck <> 0 Then
  Begin
    QTorso := 220; QY := Y - 10; QUarm[0] := -20; QUarm[1] := -20; QFarm[0] := -60; QFarm[1] := -60;
  End
  Else
  Begin
    QTorso := 60;
    { inclinaison dans le virage : genoux vers l'interieur }
    QThigh[0] := -GsA * 6; QThigh[1] := GsA * 6; QShin[0] := -GsA * 8; QShin[1] := GsA * 8;
    QUarm[0] := 40; QUarm[1] := 40; QFarm[0] := 20; QFarm[1] := 20;
    QPoleA[0] := 30; QPoleA[1] := 30;
    QHeadA := GsA * 6;
  End;
  DrawFront;
  If GsSpray > 0 Then
    For K := 0 To 20 Do
      PSet(X - Sgn(GsA) * (8 + Hash(K, Frm, 1) Mod 18), Y - Hash(K, Frm, 2) Mod 14, C_WHITE);
  ClipAll;
  { panneau }
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  If GsFin <> 0 Then LcdBox(442, PNY + 5, 96, 'TEMPS', TimeStr(GsTm))
  Else LcdBox(442, PNY + 5, 96, 'TEMPS', TimeStr(EvT * 4 + GsPen));
  LcdBox(544, PNY + 5, 78, 'km/h', IStr(Trunc(GsV * 3.6)));
  TSmall(442, PNY + 44, 'Portes : ' + IStr(GsNext) + ' / ' + IStr(GS_NG), C_TEXT);
  TSmall(442, PNY + 56, 'Manqu'#130'es : ' + IStr(GsMiss) + '  (+' + IStr(GsPen Div 100) + ' s)', C_TEXT);
  TSmall(442, PNY + 68, IStr(MaxI(0, GS_LEN - Trunc(GsY))) + ' m', C_DGRAY);
  If (EvPhase = 0) And (Not EvAi) And ((Frm Div 12) Mod 2 = 0) Then TTextCS(SCRW Div 2, 150, 'ESPACE : partir', C_YEL);
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuve 11 : curling                                                  }
{ ==================================================================== }

{ Un match entre deux equipes (deux pays) : 4 manches de 4 pierres par
  equipe (8 lancers par manche), et jusqu'a 3 manches supplementaires
  en cas d'egalite. Le joueur dirige son equipe contre une equipe de
  l'ordinateur, ou contre un autre joueur (a tour de role au clavier).

  Vue de dessus, piste couchee : la pierre part de la gauche (appui a
  0 m) vers la maison de droite ; 56 points par metre, une camera suit
  la pierre ; carte de toute la piste en haut a gauche, tableau des
  manches en haut a droite. Mesures reglementaires (en m depuis
  l'appui) : ligne du T 3,66 et 38,41 ; lignes de cochon 10,06 et 32,01 ;
  lignes de fond 1,83 et 40,24 ; maison de 1,83 m de rayon (cercles
  bleu, blanc, rouge et bouton blanc), piste de 4,75 m de large, pierre
  de granit de 0,145 m de rayon.

  Lancer : Haut / Bas deplacent le balai du capitaine (la visee, a la
  ligne du T d'en face), Gauche / Droite choisissent l'effet
  (antihoraire / horaire). Espace : le lanceur glisse depuis l'appui et
  la jauge de poids P monte (0 a 100) ; Espace a nouveau : la pierre est
  lachee (au-dela de P = 100, la ligne de cochon est franchie : pierre
  retiree). Le poids vise un point d'arret a 30 + 0,2 P metres :
  v0 = racine(2 a (arret - point de lacher)).
  Physique (pas de 0,02 s de jeu, 4 pas par image) : frottement
  a = 0,6 m/s2 le long de la vitesse ; courbe perpendiculaire
  0,1 x effet / (v + 0,8) m/s2, donc surtout en fin de course (environ
  1,2 m sur un placement, quelques dizaines de cm sur une sortie) ;
  effet horaire : la pierre tourne vers la droite de sa course.
  Balayage (Espace a marteler, intensite S de 0 a 1) : a x (1 - 0,12 S)
  et courbe x (1 - 0,4 S) : la pierre va plus loin et plus droit.
  Chocs elastiques entre pierres de meme masse (restitution 0,92, la
  pierre frappee perd son effet) ; une pierre qui touche une ligne de
  cote ou depasse entierement la ligne de fond est sortie ; la pierre
  lancee qui ne franchit pas entierement la ligne de cochon d'en face
  (sans avoir touche de pierre) est retiree.
  Pointage : seule l'equipe dont la pierre est la plus proche du bouton
  marque, un point par pierre de la maison plus proche que la meilleure
  pierre adverse ; le marteau (dernier lancer) va a l'equipe qui n'a
  pas marque (il reste a son detenteur apres une manche blanche).
  Resultat (classement) : points de partie (victoire 2, nul 1, defaite
  0), puis ecart, puis points marques :
  V = 10000 pp + 100 (50 + ecart) + points.
  Ordinateur : il essaie une douzaine de coups (placements au bouton et
  sur les cotes, gardes centrales ou de coin, sorties des pierres
  adverses), simule chacun avec la vraie physique (visee exacte, puis
  un peu a cote selon son niveau) et garde le meilleur ; son execution
  a une erreur de visee et de poids qui depend de son niveau, et il
  balaie quand sa pierre risque de s'arreter trop court. }

Const
  CU_NS = 8;                       { pierres par manche }
  CU_PX = 56;                      { points par metre }
  CU_CY = 158;                     { ligne centrale a l'ecran }
  CU_I1 = 25; CU_I2 = 290;         { glace a l'ecran (y) }
  CU_TW = 128;                     { largeur de la tuile de glace }

Var
  CuX, CuY, CuVx, CuVy, CuW, CuA : Array[0..CU_NS - 1] Of Real;
  CuIn, CuTm, CuHit : Array[0..CU_NS - 1] Of LongInt;      { CuIn : 0 a lancer, 1 en jeu, 2 sortie }
  CbX, CbY, CbVx, CbVy, CbW : Array[0..CU_NS - 1] Of Real;
  CbIn, CbHit, CbTm : Array[0..CU_NS - 1] Of LongInt;
  CuSc0, CuSc1 : Array[0..7] Of LongInt;                   { points de chaque manche }
  CuC, CuCtry, CuSk, CuHue : Array[0..1] Of LongInt;
  CuN, CuEnd, CuHam, CuSpin, CuWt, CuClack, CuHog, CuEndTm, CuEndPts, CuFast, CuPlanS, CuPlanT, CuSwpT : LongInt;
  CuAim, CuSwp, CuCam, CuSlX, CuThrX, CuThrV, CuPlanW, CuPlanA, CuPlanX, CuPlanY : Real;
  CuCandW, CuCandA, CuCandX, CuCandY : Array[0..23] Of Real;
  CuCandS, CuCandT : Array[0..23] Of LongInt;
  CuNCand : LongInt;
  CuTile : Array[0..CU_TW * (CU_I2 - CU_I1 + 1) - 1] Of Byte;
  CuTileOk : LongInt;

Function CuR(V : Real) : LongInt;
Begin
  If V >= 0 Then CuR := Trunc(V + 0.5) Else CuR := -Trunc(0.5 - V);
End;

Function CuRnd : Real;               { approximativement normale (0, 1) }
Begin
  CuRnd := (VRnd(1000) + VRnd(1000) + VRnd(1000) - 1500) / 500;
End;

{ equipe qui lance la pierre K de la manche (le marteau lance en dernier) }
Function CuTeamOf(K : LongInt) : LongInt; Register;
Begin
  If (K And 1) = 0 Then CuTeamOf := 1 - CuHam Else CuTeamOf := CuHam;
End;

Function CuHumT(T : LongInt) : Boolean; Register;
Begin
  CuHumT := (Demo = 0) And (CuC[T] >= 0) And (CuC[T] < NComp) And (CmHum[CuC[T]] <> 0);
End;

{ point de lacher pendant la glissade (poids 0..100) }
Function CuRelX(W : Real) : Real;
Begin
  CuRelX := 0.9 + 0.087 * W;
End;

{ met en jeu la pierre K : lachee en Xr, poids W, balai en Aim (y a la ligne du T d'en face) }
Procedure CuLaunch(K : LongInt; Xr, W, Aim : Real; Spin : LongInt);
Var D, V, Dx, L : Real;
Begin
  D := 30 + 0.2 * W - Xr;
  If D < 1 Then D := 1;
  V := Sqrt(1.2 * D);
  Dx := 38.41 - Xr;
  L := Sqrt(Dx * Dx + Aim * Aim);
  CuX[K] := Xr; CuY[K] := 0; CuVx[K] := V * Dx / L; CuVy[K] := V * Aim / L;
  CuW[K] := Spin; CuIn[K] := 1; CuHit[K] := 0; CuTm[K] := CuTeamOf(K); CuA[K] := 0;
End;

{ un pas de la physique (Dt s) ; S : balayage de la pierre Kd ; rend True si une pierre bouge }
Function CuPhys(Dt, S : Real; Kd : LongInt) : Boolean;
Var I, J : LongInt; V, Nv, Ux, Uy, L, A, Dx, Dy, D, Nx, Ny, Rel, Jm, Sw : Real; Mv : Boolean;
Begin
  Mv := False;
  For I := 0 To CU_NS - 1 Do
  Begin
    If CuIn[I] <> 1 Then Continue;
    If (CuVx[I] = 0) And (CuVy[I] = 0) Then Continue;
    V := Sqrt(CuVx[I] * CuVx[I] + CuVy[I] * CuVy[I]);
    If I = Kd Then Sw := S Else Sw := 0;
    A := 0.6 * (1 - 0.12 * Sw);
    Nv := V - A * Dt;
    If Nv <= 0.004 Then
    Begin
      CuVx[I] := 0; CuVy[I] := 0;
      Continue;
    End;
    Ux := CuVx[I] / V; Uy := CuVy[I] / V;
    { courbe : vers la droite de la course pour un effet horaire (W > 0) }
    L := 0.1 * CuW[I] * (1 - 0.4 * Sw) / (V + 0.8) * Dt;
    CuVx[I] := Ux * Nv + Uy * L; CuVy[I] := Uy * Nv - Ux * L;
    CuX[I] := CuX[I] + CuVx[I] * Dt; CuY[I] := CuY[I] + CuVy[I] * Dt;
    CuA[I] := CuA[I] - CuW[I] * Dt * 2.2;
    Mv := True;
  End;
  { chocs entre pierres }
  For I := 0 To CU_NS - 2 Do
  Begin
    If CuIn[I] <> 1 Then Continue;
    For J := I + 1 To CU_NS - 1 Do
    Begin
      If CuIn[J] <> 1 Then Continue;
      If (CuVx[I] = 0) And (CuVy[I] = 0) And (CuVx[J] = 0) And (CuVy[J] = 0) Then Continue;
      Dx := CuX[J] - CuX[I]; Dy := CuY[J] - CuY[I];
      If (Dx >= 0.29) Or (Dx <= -0.29) Or (Dy >= 0.29) Or (Dy <= -0.29) Then Continue;
      D := Dx * Dx + Dy * Dy;
      If D >= 0.0841 Then Continue;
      D := Sqrt(D);
      If D < 0.0001 Then D := 0.0001;
      Nx := Dx / D; Ny := Dy / D;
      Rel := (CuVx[I] - CuVx[J]) * Nx + (CuVy[I] - CuVy[J]) * Ny;
      If Rel > 0 Then
      Begin
        Jm := 0.96 * Rel;                    { (1 + e) / 2 x vitesse relative, e = 0,92 }
        CuVx[I] := CuVx[I] - Jm * Nx; CuVy[I] := CuVy[I] - Jm * Ny;
        CuVx[J] := CuVx[J] + Jm * Nx; CuVy[J] := CuVy[J] + Jm * Ny;
        CuW[J] := 0;
        CuHit[I] := 1; CuHit[J] := 1;
        Inc(CuClack);
        Mv := True;
      End;
      D := (0.29 - D) / 2 + 0.0005;
      CuX[I] := CuX[I] - Nx * D; CuY[I] := CuY[I] - Ny * D;
      CuX[J] := CuX[J] + Nx * D; CuY[J] := CuY[J] + Ny * D;
    End;
  End;
  { pierres sorties : ligne de cote touchee, ligne de fond depassee }
  For I := 0 To CU_NS - 1 Do
    If CuIn[I] = 1 Then
      If (CuY[I] + 0.145 >= 2.375) Or (CuY[I] - 0.145 <= -2.375) Or (CuX[I] - 0.145 > 40.24) Then
      Begin
        CuIn[I] := 2; CuVx[I] := 0; CuVy[I] := 0;
      End;
  CuPhys := Mv;
End;

{ la pierre lancee K s'est arretee : retiree si elle n'a pas franchi la ligne de cochon }
Procedure CuSettle(K : LongInt);
Begin
  CuHog := 0;
  If (K >= 0) And (K < CU_NS) And (CuIn[K] = 1) And (CuHit[K] = 0) And (CuX[K] - 0.145 <= 32.01) Then
  Begin
    CuIn[K] := 2; CuHog := 1;
  End;
End;

{ toute la course de la pierre K, sans affichage : avant 31 m, aucune
  pierre ne peut etre touchee (grands pas) }
Procedure CuRunAll(K : LongInt; S : Real);
Var N : LongInt;
Begin
  N := 0;
  While (CuIn[K] = 1) And (CuX[K] < 31.0) And ((CuVx[K] <> 0) Or (CuVy[K] <> 0)) And (N < 400) Do
  Begin
    Dummy := Ord(CuPhys(0.08, S, K));
    Inc(N);
  End;
  N := 0;
  While CuPhys(0.02, S, K) And (N < 4000) Do Inc(N);
  CuSettle(K);
End;

Function CuDist(I : LongInt) : Real;
Var Dx : Real;
Begin
  Dx := CuX[I] - 38.41;
  CuDist := Sqrt(Dx * Dx + CuY[I] * CuY[I]);
End;

{ pointage : equipe qui marque (-1 : manche blanche) et nombre de points }
Procedure CuCount(Var Tm, Pts : LongInt);
Var I : LongInt; B0, B1, D, Bo : Real;
Begin
  B0 := 99; B1 := 99;
  For I := 0 To CU_NS - 1 Do
    If CuIn[I] = 1 Then
    Begin
      D := CuDist(I);
      If D <= 1.975 Then
      Begin
        If (CuTm[I] = 0) And (D < B0) Then B0 := D;
        If (CuTm[I] = 1) And (D < B1) Then B1 := D;
      End;
    End;
  Pts := 0; Tm := -1;
  If (B0 > 90) And (B1 > 90) Then Exit;
  If B0 < B1 Then
  Begin
    Tm := 0; Bo := B1;
  End
  Else
  Begin
    Tm := 1; Bo := B0;
  End;
  For I := 0 To CU_NS - 1 Do
    If (CuIn[I] = 1) And (CuTm[I] = Tm) Then
    Begin
      D := CuDist(I);
      If (D <= 1.975) And (D < Bo) Then Inc(Pts);
    End;
End;

{ la pierre I compte-t-elle (pour l'affichage du pointage) ? }
Function CuCounts(I, Tm : LongInt) : Boolean;
Var J : LongInt; D, Bo : Real;
Begin
  CuCounts := False;
  If (Tm < 0) Or (CuIn[I] <> 1) Or (CuTm[I] <> Tm) Then Exit;
  D := CuDist(I);
  If D > 1.975 Then Exit;
  Bo := 99;
  For J := 0 To CU_NS - 1 Do
    If (CuIn[J] = 1) And (CuTm[J] <> Tm) And (CuDist(J) <= 1.975) And (CuDist(J) < Bo) Then Bo := CuDist(J);
  CuCounts := D < Bo;
End;

Procedure CuSave;
Var I : LongInt;
Begin
  For I := 0 To CU_NS - 1 Do
  Begin
    CbX[I] := CuX[I]; CbY[I] := CuY[I]; CbVx[I] := CuVx[I]; CbVy[I] := CuVy[I]; CbW[I] := CuW[I];
    CbIn[I] := CuIn[I]; CbHit[I] := CuHit[I]; CbTm[I] := CuTm[I];
  End;
End;

Procedure CuRestore;
Var I : LongInt;
Begin
  For I := 0 To CU_NS - 1 Do
  Begin
    CuX[I] := CbX[I]; CuY[I] := CbY[I]; CuVx[I] := CbVx[I]; CuVy[I] := CbVy[I]; CuW[I] := CbW[I];
    CuIn[I] := CbIn[I]; CuHit[I] := CbHit[I]; CuTm[I] := CbTm[I];
  End;
End;

{ valeur de la position pour l'equipe Tm apres la pierre K }
Function CuEval(Tm, K : LongInt) : Real;
Var T, P, I, Own, Opp, Gd : LongInt; E, D : Real;
Begin
  CuCount(T, P);
  If T = Tm Then E := P Else If T >= 0 Then E := -P Else E := 0;
  If K < CU_NS - 1 Then
  Begin
    Own := 0; Opp := 0; Gd := 0;
    For I := 0 To CU_NS - 1 Do
      If CuIn[I] = 1 Then
      Begin
        D := CuDist(I);
        If D <= 1.975 Then
        Begin
          If CuTm[I] = Tm Then Inc(Own) Else Inc(Opp);
        End
        Else If (CuX[I] < 36.6) And (CuY[I] < 1.3) And (CuY[I] > -1.3) And (CuTm[I] = Tm) Then Inc(Gd);
      End;
    E := E * 0.8 + 0.25 * (Own - Opp);
    If K < 5 Then E := E + 0.15 * Gd;
  End;
  CuEval := E;
End;

{ deviation laterale d'une pierre seule visee droit (poids W, effet Spin) a l'abscisse Xt }
Function CuDrift(Xr, W : Real; Spin : LongInt; Xt : Real) : Real;
Var X, Y, Vx, Vy, V, Nv, L, Ux, Uy, D : Real; N : LongInt;
Begin
  D := 30 + 0.2 * W - Xr;
  If D < 1 Then D := 1;
  V := Sqrt(1.2 * D);
  X := Xr; Y := 0; Vx := V; Vy := 0; N := 0;
  While (X < Xt) And (N < 3000) Do
  Begin
    V := Sqrt(Vx * Vx + Vy * Vy);
    Nv := V - 0.6 * 0.04;
    If Nv <= 0.004 Then Break;
    Ux := Vx / V; Uy := Vy / V;
    L := 0.1 * Spin / (V + 0.8) * 0.04;
    Vx := Ux * Nv + Uy * L; Vy := Uy * Nv - Ux * L;
    X := X + Vx * 0.04; Y := Y + Vy * 0.04;
    Inc(N);
  End;
  CuDrift := Y;
End;

{ coup candidat : Kind 0 placement, 1 garde, 2 sortie de la pierre en (Tx, Ty) }
Procedure CuAddCand(Tx, Ty : Real; Spin, Kind : LongInt);
Var W, Xr, Dr : Real;
Begin
  If CuNCand > 23 Then Exit;
  If Kind = 2 Then W := 90 Else W := (Tx - 30) / 0.2;
  If W < 1 Then W := 1;
  If W > 99 Then W := 99;
  Xr := CuRelX(W);
  If Kind = 2 Then Dr := CuDrift(Xr, W, Spin, Tx - 0.2) Else Dr := CuDrift(Xr, W, Spin, 99);
  CuCandW[CuNCand] := W;
  CuCandA[CuNCand] := (Ty - Dr) * (38.41 - Xr) / (Tx - Xr);
  CuCandS[CuNCand] := Spin; CuCandT[CuNCand] := Kind;
  CuCandX[CuNCand] := Tx; CuCandY[CuNCand] := Ty;
  Inc(CuNCand);
End;

{ l'ordinateur choisit le coup de la pierre K (CuPlan*) }
Procedure CuPlan(K : LongInt);
Var Tm, Sk, I, J, C, Ns, Best, Second, Nt : LongInt; E, Be, Se, Sa, Off : Real;
    Td : Array[0..7] Of Real; Ti : Array[0..7] Of LongInt;
Begin
  Tm := CuTeamOf(K);
  Sk := CuSk[Tm];
  Sa := 0.03 + (100 - Sk) * 0.0045;
  CuNCand := 0;
  CuAddCand(38.41, 0, 1, 0); CuAddCand(38.41, 0, -1, 0);
  CuAddCand(38.1, 0.55, -1, 0); CuAddCand(38.1, -0.55, 1, 0);
  CuAddCand(38.9, 0.2, -1, 0);
  If K < 6 Then
  Begin
    CuAddCand(35.0, 0, 1, 1); CuAddCand(35.3, 0.75, -1, 1); CuAddCand(35.3, -0.75, 1, 1);
  End;
  { sorties : les pierres adverses les plus proches du bouton }
  Nt := 0;
  For I := 0 To CU_NS - 1 Do
    If (CuIn[I] = 1) And (CuTm[I] <> Tm) And (CuX[I] > 33.0) And (Nt < 8) Then
    Begin
      Td[Nt] := CuDist(I); Ti[Nt] := I;
      Inc(Nt);
    End;
  For I := 0 To Nt - 2 Do
    For J := 0 To Nt - 2 - I Do
      If Td[J + 1] < Td[J] Then
      Begin
        E := Td[J]; Td[J] := Td[J + 1]; Td[J + 1] := E;
        C := Ti[J]; Ti[J] := Ti[J + 1]; Ti[J + 1] := C;
      End;
  For I := 0 To MinI(3, Nt - 1) Do
  Begin
    If CuY[Ti[I]] > 0 Then C := -1 Else C := 1;
    CuAddCand(CuX[Ti[I]], CuY[Ti[I]], C, 2);
  End;
  { essais : visee exacte, puis a cote (selon le niveau) }
  If Headless <> 0 Then Ns := 1 Else Ns := 2;
  CuSave;
  Best := 0; Second := 0; Be := -99; Se := -99;
  For C := 0 To CuNCand - 1 Do
  Begin
    E := 0;
    For J := 0 To Ns - 1 Do
    Begin
      If J = 0 Then Off := 0 Else If (C And 1) = 0 Then Off := Sa Else Off := -Sa;
      CuRestore;
      CuLaunch(K, CuRelX(CuCandW[C]), CuCandW[C], CuCandA[C] + Off, CuCandS[C]);
      CuRunAll(K, 0);
      E := E + CuEval(Tm, K);
    End;
    E := E / Ns + VRnd(100) / 2000;
    If E > Be Then
    Begin
      Second := Best; Se := Be;
      Best := C; Be := E;
    End
    Else If E > Se Then
    Begin
      Second := C; Se := E;
    End;
  End;
  CuRestore;
  C := Best;
  If (CuNCand > 1) And (VRnd(200) < 100 - Sk) Then C := Second;
  CuPlanW := CuCandW[C] + CuRnd * (0.6 + (100 - Sk) * 0.08);
  If CuPlanW < 0 Then CuPlanW := 0;
  If CuPlanW > 99.5 Then CuPlanW := 99.5;
  CuPlanA := CuCandA[C] + CuRnd * Sa;
  CuPlanS := CuCandS[C]; CuPlanT := CuCandT[C];
  CuPlanX := CuCandX[C]; CuPlanY := CuCandY[C];
  If Se = Be Then;
End;

{ nouvelle manche }
Procedure CuNewEnd;
Var I : LongInt;
Begin
  For I := 0 To CU_NS - 1 Do
  Begin
    CuIn[I] := 0; CuHit[I] := 0; CuVx[I] := 0; CuVy[I] := 0; CuW[I] := 0; CuX[I] := 0; CuY[I] := 0; CuA[I] := 0;
    CuTm[I] := CuTeamOf(I);
  End;
  CuN := 0;
End;

Procedure CuTeam(T, C, Opp : LongInt);
Begin
  CuC[T] := C;
  If (C >= 0) And (C < NComp) Then
  Begin
    CuCtry[T] := CmCtry[C];
    If CmHum[C] <> 0 Then CuSk[T] := 80 Else CuSk[T] := CmSkill[C];
  End
  Else
  Begin
    { equipe d'entrainement (pas d'adversaire inscrit) }
    CuCtry[T] := (Opp + 7) Mod NCTRY;
    Case Diff Of
      0 : CuSk[T] := 50;
      1 : CuSk[T] := 66;
    Else
      CuSk[T] := 82;
    End;
  End;
End;

Function CuName(T : LongInt) : String;
Begin
  If (CuC[T] >= 0) And (CuC[T] < NComp) Then CuName := CmName[CuC[T]] Else CuName := CAth[CuCtry[T] * 3 + 1];
End;

Procedure CuInit;
Var I : LongInt;
Begin
  CuTeam(0, CurC, 0);
  If (CurC2 >= 0) And (CurC2 <> CurC) Then CuTeam(1, CurC2, CuCtry[0]) Else CuTeam(1, -1, CuCtry[0]);
  { poignees : couleur de la tenue du pays (jaune ou rouge si les deux se ressemblent) }
  CuHue[0] := CSuit1[CuCtry[0]]; CuHue[1] := CSuit1[CuCtry[1]];
  If (CuHue[0] = H_SILVER) Or (CuHue[0] = H_GRAY) Then CuHue[0] := H_RED;
  If (CuHue[1] = H_SILVER) Or (CuHue[1] = H_GRAY) Or (CuHue[1] = CuHue[0]) Or
     ((CuHue[0] = H_NAVY) And (CuHue[1] = H_BLUE)) Or ((CuHue[0] = H_BLUE) And (CuHue[1] = H_NAVY)) Then
  Begin
    If CuHue[0] = H_YEL Then CuHue[1] := H_RED Else CuHue[1] := H_YEL;
  End;
  For I := 0 To 7 Do
  Begin
    CuSc0[I] := 0; CuSc1[I] := 0;
  End;
  CuEnd := 0;
  CuHam := VRnd(2);
  CuNewEnd;
  CuAim := 0; CuSpin := 1; CuWt := 0; CuSwp := 0; CuCam := 30.9; CuSlX := 0.9; CuThrX := 0; CuThrV := 0;
  CuClack := 0; CuHog := 0; CuFast := 0; CuSwpT := 0; CuEndTm := -1; CuEndPts := 0;
  EvPhase := 0; EvPhT := 0;
  EvVal2 := 0; EvOk2 := 0;
End;

Function CuTot(T : LongInt) : LongInt; Register;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To 7 Do
    If T = 0 Then S := S + CuSc0[K] Else S := S + CuSc1[K];
  CuTot := S;
End;

{ resultat de l'equipe T (pour le classement) }
Function CuResult(T : LongInt) : LongInt; Register;
Var A, B, Pp : LongInt;
Begin
  A := CuTot(T); B := CuTot(1 - T);
  If A > B Then Pp := 2 Else If A = B Then Pp := 1 Else Pp := 0;
  CuResult := Pp * 10000 + Clamp(50 + A - B, 1, 99) * 100 + MinI(99, A);
End;

{ fin de la pierre en cours : suivante, ou pointage de la manche }
Procedure CuNextStone;
Begin
  Inc(CuN);
  CuAim := 0; CuWt := 0; CuSwp := 0; CuFast := 0;
  If CuN >= CU_NS Then
  Begin
    CuCount(CuEndTm, CuEndPts);
    If CuEndTm = 0 Then CuSc0[CuEnd] := CuEndPts Else If CuEndTm = 1 Then CuSc1[CuEnd] := CuEndPts;
    EvPhase := 4; EvPhT := 0;
    If Headless = 0 Then
    Begin
      If CuEndTm < 0 Then SetBig('MANCHE BLANCHE', C_YEL, 60)
      Else SetBig(CCode[CuCtry[CuEndTm]] + ' +' + IStr(CuEndPts), C_GREEN, 60);
      If CuEndTm >= 0 Then PlaySnd(SN_APPL) Else PlaySnd(SN_OOH);
    End;
  End
  Else
  Begin
    EvPhase := 0; EvPhT := 0;
  End;
End;

{ manche suivante, ou fin du match }
Procedure CuNextEnd;
Begin
  If CuEndTm >= 0 Then CuHam := 1 - CuEndTm;
  Inc(CuEnd);
  If (CuEnd >= 4) And ((CuTot(0) <> CuTot(1)) Or (CuEnd >= 7)) Then
  Begin
    EvPhase := 5; EvPhT := 0;
    If Headless = 0 Then
    Begin
      If CuTot(0) = CuTot(1) Then SetBig('MATCH NUL', C_YEL, 90)
      Else If CuTot(0) > CuTot(1) Then SetBig('VICTOIRE ' + CCode[CuCtry[0]], C_GREEN, 90)
      Else SetBig('VICTOIRE ' + CCode[CuCtry[1]], C_GREEN, 90);
      PlaySnd(SN_CHEER);
    End;
    Exit;
  End;
  If (CuEnd >= 4) And (Headless = 0) Then SetMsg('Manche suppl'#130'mentaire !');
  CuNewEnd;
  EvPhase := 0; EvPhT := 0;
End;

Procedure CuFinish;
Begin
  EvVal := CuResult(0); EvValX := CuCtry[1] + 1; EvValY := CuTot(1); EvOk := 1;
  EvVal2 := CuResult(1); EvOk2 := 1;
  EvDone := 1;
End;

Procedure CuStep;
Var K, T, Sub, N : LongInt; Hum : Boolean; Pred : Real;
Begin
  Inc(EvPhT);
  K := CuN;
  T := CuTeamOf(K);
  Hum := CuHumT(T);
  Case EvPhase Of
    0 :
      Begin
        { visee }
        If Headless <> 0 Then
        Begin
          CuPlan(K);
          CuLaunch(K, CuRelX(CuPlanW), CuPlanW, CuPlanA, CuPlanS);
          CuRunAll(K, 0);
          CuNextStone;
          Exit;
        End;
        If EvPhT = 1 Then
        Begin
          CuCam := 30.9;
          If Hum Then
          Begin
            CuAim := 0;
            If (CuC[0] >= 0) And (CuC[1] >= 0) And CuHumT(0) And CuHumT(1) Then
              SetMsg('Joueur ' + IStr(CuC[T] + 1) + ' (' + CCode[CuCtry[T]] + ') : '#133' vous !')
            Else SetMsg('Haut/Bas : viser   Gauche/Droite : effet   Espace : lancer');
          End
          Else CuPlan(K);
        End;
        If Hum Then
        Begin
          If IU > 0 Then CuAim := CuAim + 0.05 * IU;
          If ID > 0 Then CuAim := CuAim - 0.05 * ID;
          If CuAim > 2.2 Then CuAim := 2.2;
          If CuAim < -2.2 Then CuAim := -2.2;
          If IL > 0 Then CuSpin := -1;
          If IR > 0 Then CuSpin := 1;
          If (IF_ > 0) And (EvPhT > 3) Then
          Begin
            EvPhase := 1; EvPhT := 0; CuWt := 0; CuSlX := CuRelX(0); CuCam := -0.9;
            PlaySnd(SN_SWISH);
          End;
        End
        Else
        Begin
          { le capitaine deplace son balai, le lanceur choisit l'effet }
          CuSpin := CuPlanS;
          If CuAim < CuPlanA - 0.04 Then CuAim := CuAim + 0.04
          Else If CuAim > CuPlanA + 0.04 Then CuAim := CuAim - 0.04
          Else CuAim := CuPlanA;
          If EvPhT > 34 - 20 * Ord(AutoAll <> 0) Then
          Begin
            CuAim := CuPlanA;
            EvPhase := 1; EvPhT := 0; CuWt := 0; CuSlX := CuRelX(0); CuCam := -0.9;
            PlaySnd(SN_SWISH);
          End;
        End;
      End;
    1 :
      Begin
        { glissade : la jauge de poids monte ; Espace (ou l'ordinateur) lache la pierre }
        CuWt := CuWt + 11;
        If AutoAll <> 0 Then CuWt := CuWt + 11;
        CuSlX := CuRelX(MinI(1000, CuWt) / 10);
        If ((Hum And (IF_ > 0)) Or ((Not Hum) And (CuWt >= CuPlanW * 10))) And (CuWt <= 1000) Then
        Begin
          If Not Hum Then CuWt := CuR(CuPlanW * 10);
          CuLaunch(K, CuRelX(CuWt / 10), CuWt / 10, CuAim, CuSpin);
          CuThrX := CuX[K] - 0.35; CuThrV := CuVx[K] * 0.55;
          EvPhase := 2; EvPhT := 0; CuSwp := 0; CuClack := 0; CuSwpT := 0;
          PlaySnd(SN_RUMBLE);
        End
        Else If CuWt > 1000 Then
        Begin
          { la ligne de cochon est franchie avec la pierre en main }
          CuIn[K] := 2; CuTm[K] := T; CuHog := 1;
          SetMsg('Pierre l'#131'ch'#130'e trop tard (ligne de cochon) : retir'#130'e');
          PlaySnd(SN_DENY);
          EvPhase := 3; EvPhT := 0;
        End;
      End;
    2 :
      Begin
        { glissement, balayage, chocs }
        If Hum Then
        Begin
          If IF_ > 0 Then
          Begin
            CuSwp := CuSwp + 0.22 * IF_;
            CuSwpT := 8;
            If (Frm And 3) = 0 Then PlaySnd(SN_SWEEP);
          End;
          If IE > 0 Then CuFast := 1;
        End
        Else If (CuPlanT <> 2) And (CuIn[K] = 1) And (CuVx[K] > 0) Then
        Begin
          { l'ordinateur balaie si la pierre s'arretera trop court }
          Pred := CuX[K] + (CuVx[K] * CuVx[K] + CuVy[K] * CuVy[K]) / 1.2;
          If Pred < CuPlanX - 0.12 Then
          Begin
            CuSwp := CuSwp + 0.10 + CuSk[T] / 700;
            CuSwpT := 8;
            If (Frm And 7) = 0 Then PlaySnd(SN_SWEEP);
          End;
        End;
        If CuSwp > 1 Then CuSwp := 1;
        Sub := 4;
        If (CuFast <> 0) Or (AutoAll <> 0) Then Sub := 10
        Else If (Not Hum) And (Not CuHumT(1 - T)) Then Sub := 6;
        N := 0;
        For K := 1 To Sub Do
          If CuPhys(0.02, CuSwp, CuN) Then Inc(N);
        K := CuN;
        CuSwp := CuSwp - 0.035;
        If CuSwp < 0 Then CuSwp := 0;
        If CuSwpT > 0 Then Dec(CuSwpT);
        If CuClack > 0 Then
        Begin
          PlaySnd(SN_CLACK);
          CuClack := 0;
        End;
        { le lanceur finit sa glissade }
        CuThrX := CuThrX + CuThrV * 0.08;
        CuThrV := CuThrV - 0.3;
        If CuThrV < 0 Then CuThrV := 0;
        { camera : suit la pierre lancee }
        If CuIn[K] = 1 Then
        Begin
          Pred := CuX[K] - 4.2;
          If Pred > 30.9 Then Pred := 30.9;
          If Pred < -0.9 Then Pred := -0.9;
          If Pred > CuCam Then CuCam := CuCam + (Pred - CuCam) * 0.35;
        End
        Else If CuCam < 30.9 Then CuCam := CuCam + (30.9 - CuCam) * 0.2;
        If (N = 0) And (EvPhT > 2) Then
        Begin
          CuSettle(K);
          If CuHog <> 0 Then
          Begin
            SetMsg('La pierre n''a pas franchi la ligne de cochon : retir'#130'e');
            PlaySnd(SN_DENY);
          End
          Else If CuIn[K] = 2 Then SetMsg('Pierre sortie du jeu');
          EvPhase := 3; EvPhT := 0;
        End;
        If EvPhT > 3000 Then
        Begin
          For K := 0 To CU_NS - 1 Do
          Begin
            CuVx[K] := 0; CuVy[K] := 0;
          End;
        End;
      End;
    3 :
      Begin
        { court arret apres la pierre }
        CuSwp := 0;
        If CuCam < 30.9 Then CuCam := CuCam + (30.9 - CuCam) * 0.2;
        If (EvPhT > 22) Or ((AutoAll <> 0) And (EvPhT > 8)) Then CuNextStone;
      End;
    4 :
      Begin
        { pointage de la manche }
        CuCam := 30.9;
        If Headless <> 0 Then CuNextEnd
        Else If (EvPhT > 95) Or ((AutoAll <> 0) And (EvPhT > 40)) Or ((EvPhT > 20) And Hum And ((IF_ > 0) Or (IE > 0))) Then
          CuNextEnd;
      End;
    5 :
      If (Headless <> 0) Or (EvPhT > 80) Then CuFinish;
  End;
End;

{ ---- dessin ---- }

Function CuSX(X : Real) : LongInt;
Begin
  CuSX := CuR((X - CuCam) * CU_PX);
End;

Function CuSY(Y : Real) : LongInt;
Begin
  CuSY := CU_CY - CuR(Y * CU_PX);
End;

{ tuile de glace : glace claire, grains (le "pebble"), bords plus bleus }
Procedure CuMakeTile;
Var X, Y, C, H, E : LongInt;
Begin
  For Y := 0 To CU_I2 - CU_I1 Do
  Begin
    E := MinI(Y, CU_I2 - CU_I1 - Y);
    For X := 0 To CU_TW - 1 Do
    Begin
      C := P_ICE + 14;
      If E < 10 Then C := P_ICE + 12 + E Div 5;
      H := Hash(X, Y, 911) And 63;
      If H < 3 Then C := P_ICE + 15
      Else If H = 3 Then C := P_ICE + 12
      Else If (H = 4) And (C > P_ICE + 12) Then C := C - 1;
      If Bayer[(Y And 3) * 4 + (X And 3)] < 2 Then C := MaxI(P_ICE + 11, C - Ord(Hash(X Div 8, Y Div 6, 912) And 1 = 0));
      CuTile[Y * CU_TW + X] := C;
    End;
  End;
  CuTileOk := 1;
End;

{ maison : cercles peints sous la glace }
Procedure CuHouse(Xw : Real);
Var Cx, K, Px, Py, R, C : LongInt;
Begin
  Cx := CuSX(Xw);
  If (Cx < -110) Or (Cx > SCRW + 110) Then Exit;
  R := CuR(1.83 * CU_PX);
  Disc(Cx, CU_CY, R, Rmp(H_BLUE, 5));
  Circle(Cx, CU_CY, R, Rmp(H_BLUE, 4));
  Disc(Cx, CU_CY, CuR(1.22 * CU_PX), P_ICE + 15);
  Disc(Cx, CU_CY, CuR(0.61 * CU_PX), Rmp(H_RED, 5));
  Circle(Cx, CU_CY, CuR(0.61 * CU_PX), Rmp(H_RED, 4));
  Disc(Cx, CU_CY, CuR(0.15 * CU_PX), P_ICE + 15);
  { grains de glace par-dessus la peinture }
  For K := 0 To 599 Do
  Begin
    Px := Hash(K, 1, 931) Mod (R * 2 + 1) - R; Py := Hash(K, 2, 931) Mod (R * 2 + 1) - R;
    If Px * Px + Py * Py < R * R Then
    Begin
      C := PGet(Cx + Px, CU_CY + Py);
      If (K And 3) = 0 Then PSet(Cx + Px, CU_CY + Py, DarkT[C]) Else PSet(Cx + Px, CU_CY + Py, LiteT[C]);
    End;
  End;
End;

{ pierre de granit vue de dessus : poignee aux couleurs de l'equipe }
Procedure CuStone(Sx, Sy, T : LongInt; A : Real; Hi : Boolean);
Var Ca, Sa, Hx, Hy, H, K : LongInt;
Begin
  EllDark(Sx + 2, Sy + 3, 9, 8);
  Disc(Sx, Sy, 9, C_OUT);
  Disc(Sx, Sy, 8, Rmp(H_GRAY, 3));
  Disc(Sx - 1, Sy - 1, 7, Rmp(H_GRAY, 5));
  Circle(Sx, Sy, 6, Rmp(H_GRAY, 3));
  Disc(Sx - 1, Sy - 1, 5, Rmp(H_GRAY, 6));
  For K := 0 To 9 Do PSet(Sx - 5 + Hash(K, T, 3) Mod 10, Sy - 5 + Hash(K, T, 4) Mod 10, Rmp(H_GRAY, 2 + (K And 1) * 5));
  { poignee : tourne avec la pierre }
  H := CuHue[T];
  Ca := CuR(Cos(A) * 6); Sa := CuR(Sin(A) * 6);
  Hx := Sx + Ca; Hy := Sy - Sa;
  ThickLine(Sx - Ca Div 3, Sy + Sa Div 3, Hx, Hy, 3, C_OUT);
  ThickLine(Sx - Ca Div 3, Sy + Sa Div 3, Hx, Hy, 2, Rmp(H, 5));
  LineC(Sx - Ca Div 3, Sy + Sa Div 3 - 1, Hx, Hy - 1, Rmp(H, 7));
  Disc(Sx, Sy, 2, Rmp(H, 4));
  If Hi Then Circle(Sx, Sy, 12, C_WHITE);
End;

{ un joueur vu de dessus : epaules, tete, bras vers (Bx, By), balai }
Procedure CuPlayer(X, Y, T, Bx, By, Pose : LongInt);
Var C1, C2, Hx, Hy : LongInt;
Begin
  If (T < 0) Or (T > 1) Then T := 0;
  C1 := CSuit1[CuCtry[T]]; C2 := CSuit2[CuCtry[T]];
  EllDark(X + 3, Y + 4, 13, 9);
  { manche du balai et brosse }
  ThickLine(X, Y, Bx, By, 2, C_OUT);
  LineC(X, Y, Bx, By, Rmp(H_BROWN, 5));
  RectF(Bx - 3, By - 7, Bx + 3, By + 7, C_OUT);
  RectF(Bx - 2, By - 6, Bx + 2, By + 6, Rmp(C2, 4));
  VL(Bx - 2, By - 6, By + 6, Rmp(C2, 6));
  If Pose = 1 Then
  Begin
    { lanceur en glissade : jambe d'appui en arriere }
    Capsule(X - 22, Y + 5, X - 8, Y + 3, 3, C_OUT);
    Capsule(X - 22, Y + 5, X - 8, Y + 3, 2, Rmp(H_NAVY, 3));
  End;
  { corps (epaules) }
  Ellipse(X, Y, 8, 11, C_OUT);
  Ellipse(X, Y, 7, 10, Rmp(C1, 5));
  Ellipse(X - 1, Y - 2, 4, 6, Rmp(C1, 6));
  HL(X - 2, X + 2, Y, Rmp(C2, 5)); HL(X - 2, X + 2, Y + 1, Rmp(C2, 5));
  { bras vers le balai }
  Hx := (X + Bx) Div 2; Hy := (Y + By) Div 2;
  ThickLine(X, Y - 6, Hx, Hy, 2, Rmp(C1, 4));
  ThickLine(X, Y + 6, Hx, Hy, 2, Rmp(C1, 3));
  Disc(Hx, Hy, 2, Rmp(H_SKIN, 4));
  { tete (bonnet) }
  Disc(X + 2, Y, 5, C_OUT);
  Disc(X + 2, Y, 4, Rmp(C2, 5));
  Disc(X + 1, Y - 1, 2, Rmp(C2, 7));
End;

{ lanceur glissant derriere la pierre (X, Y : la pierre) }
Procedure CuThrower(X, Y, T : LongInt; Hold : Boolean);
Var C1, C2 : LongInt;
Begin
  C1 := CSuit1[CuCtry[T]]; C2 := CSuit2[CuCtry[T]];
  EllDark(X - 20, Y + 5, 22, 8);
  { jambe tendue en arriere, pied qui glisse }
  Capsule(X - 44, Y + 7, X - 24, Y + 4, 4, C_OUT);
  Capsule(X - 44, Y + 7, X - 24, Y + 4, 3, Rmp(H_NAVY, 3));
  Capsule(X - 30, Y - 6, X - 22, Y - 5, 4, C_OUT);
  Capsule(X - 30, Y - 6, X - 22, Y - 5, 3, Rmp(H_NAVY, 4));
  { balai tenu de cote pour l'equilibre }
  ThickLine(X - 22, Y + 8, X - 12, Y + 24, 2, C_OUT);
  LineC(X - 22, Y + 8, X - 12, Y + 24, Rmp(H_BROWN, 5));
  RectF(X - 16, Y + 21, X - 6, Y + 27, C_OUT); RectF(X - 15, Y + 22, X - 7, Y + 26, Rmp(C2, 4));
  { corps penche vers la pierre }
  Ellipse(X - 21, Y, 12, 9, C_OUT);
  Ellipse(X - 21, Y, 11, 8, Rmp(C1, 5));
  Ellipse(X - 23, Y - 2, 6, 4, Rmp(C1, 6));
  HL(X - 29, X - 13, Y + 1, Rmp(C2, 5));
  { bras tendu vers la poignee }
  If Hold Then
  Begin
    ThickLine(X - 14, Y - 3, X - 3, Y, 2, C_OUT);
    LineC(X - 14, Y - 3, X - 3, Y, Rmp(C1, 4));
    Disc(X - 3, Y, 2, Rmp(H_SKIN, 4));
  End
  Else
  Begin
    ThickLine(X - 14, Y - 3, X - 6, Y - 8, 2, C_OUT);
    LineC(X - 14, Y - 3, X - 6, Y - 8, Rmp(C1, 4));
  End;
  Disc(X - 10, Y, 5, C_OUT);
  Disc(X - 10, Y, 4, Rmp(C2, 5));
  Disc(X - 11, Y - 1, 2, Rmp(C2, 7));
End;

{ carte de toute la piste (en haut a gauche) }
Procedure CuMap;
Var X1, Y1, K, X, Y : LongInt;
Begin
  X1 := 6; Y1 := 2;
  RectF(X1 - 2, Y1 - 1, X1 + 202, Y1 + 18, C_OUT);
  RectF(X1, Y1, X1 + 200, Y1 + 16, P_ICE + 14);
  For K := 0 To 1 Do
  Begin
    If K = 0 Then X := X1 + CuR((3.66 + 0.6) * 4.6) Else X := X1 + CuR((38.41 + 0.6) * 4.6);
    Ellipse(X, Y1 + 8, 8, 6, Rmp(H_BLUE, 5));
    Ellipse(X, Y1 + 8, 5, 4, P_ICE + 15);
    Ellipse(X, Y1 + 8, 3, 2, Rmp(H_RED, 5));
  End;
  VL(X1 + CuR(10.66 * 4.6), Y1, Y1 + 16, Rmp(H_RED, 4));
  VL(X1 + CuR(32.61 * 4.6), Y1, Y1 + 16, Rmp(H_RED, 4));
  For K := 0 To CU_NS - 1 Do
    If CuIn[K] = 1 Then
    Begin
      X := X1 + CuR((CuX[K] + 0.6) * 4.6); Y := Y1 + 8 - CuR(CuY[K] * 3.3);
      RectF(X - 1, Y - 1, X + 1, Y + 1, C_OUT);
      PSet(X, Y, Rmp(CuHue[CuTm[K]], 6));
    End;
  X := X1 + CuR((CuCam + 0.6) * 4.6);
  RectO(MaxI(X1, X), Y1, MinI(X1 + 200, X + CuR(SCRW / CU_PX * 4.6)), Y1 + 16, C_YEL);
End;

{ tableau des manches (en haut a droite) }
Procedure CuBoard;
Var X1, T, K, X, Y, N, V : LongInt;
Begin
  N := MaxI(4, CuEnd + 1);
  If EvPhase = 5 Then N := MaxI(4, CuEnd);
  If N > 7 Then N := 7;
  X1 := SCRW - 64 - N * 16 - 6;
  RectF(X1 - 2, 1, SCRW - 4, 22, C_OUT);
  RectF(X1 - 1, 2, SCRW - 5, 21, Rmp(H_NAVY, 2));
  For T := 0 To 1 Do
  Begin
    Y := 3 + T * 10;
    DrawFlag(CuCtry[T], X1 + 1, Y, 12, 8, 0, 0);
    TSmall(X1 + 15, Y, CCode[CuCtry[T]], C_WHITE);
    If CuHam = T Then Disc(X1 + 39, Y + 4, 2, Rmp(H_YEL, 6));
    For K := 0 To N - 1 Do
    Begin
      X := X1 + 46 + K * 16;
      If T = 0 Then V := CuSc0[K] Else V := CuSc1[K];
      If K < CuEnd Then TSmall(X, Y, IStr(V), Rmp(H_YEL, 6))
      Else If (K = CuEnd) And (EvPhase = 4) Then TSmall(X, Y, IStr(V), Rmp(H_YEL, 6))
      Else TSmall(X, Y, '-', Rmp(H_NAVY, 5));
    End;
    TSmall(SCRW - 20, Y, IStr(CuTot(T)), C_WHITE);
  End;
  VL(SCRW - 24, 2, 21, Rmp(H_NAVY, 4));
End;

Procedure CuPanel;
Var T, K, X, Y, Z1, Z2, Z3, P, N : LongInt; S : String;
Begin
  T := CuTeamOf(MinI(CuN, CU_NS - 1));
  StdPanel(CurE, CuC[T], (CuC[T] >= 0));
  If CuC[T] < 0 Then
  Begin
    PanelUp(266, PNY + 4, 432, SCRH - 5);
    DrawFlag(CuCtry[T], 272, PNY + 10, 36, 24, 0, 0);
    TBold(272, PNY + 38, CCode[CuCtry[T]], C_TEXT);
    TSmall(272, PNY + 58, CuName(T), C_TEXT);
    TSmall(272, PNY + 68, 'ordinateur', C_DGRAY);
  End;
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  { jauge de poids avec ses zones : garde, maison, sortie }
  TSmall(442, PNY + 7, 'POIDS', C_TEXT);
  X := 486; Y := PNY + 6;
  PanelIn(X, Y, X + 134, Y + 10, C_LCD);
  Z1 := X + 2 + 130 * 11 Div 100; Z2 := X + 2 + 130 * 36 Div 100; Z3 := X + 2 + 130 * 54 Div 100;
  RectF(Z1, Y + 7, Z2 - 1, Y + 8, Rmp(H_YEL, 5));
  RectF(Z2, Y + 7, Z3 - 1, Y + 8, Rmp(H_GREEN, 5));
  RectF(Z3 + 30, Y + 7, X + 132, Y + 8, Rmp(H_RED, 5));
  P := MinI(1000, CuWt) * 130 Div 1000;
  If (EvPhase >= 1) And (P > 0) Then RectF(X + 2, Y + 2, X + 2 + P, Y + 5, C_LCDON);
  TSmall(X + 10, Y + 12, 'garde', C_DGRAY);
  TSmall(X + 52, Y + 12, 'maison', C_DGRAY);
  TSmall(X + 98, Y + 12, 'sortie', C_DGRAY);
  { effet }
  If CuSpin > 0 Then S := 'horaire' Else S := 'antihoraire';
  TSmall(442, PNY + 34, 'EFFET : ' + S, C_TEXT);
  X := 612; Y := PNY + 37;
  Circle(X, Y, 5, C_TITLE);
  If CuSpin > 0 Then TriF(X + 3, Y - 7, X + 8, Y - 4, X + 3, Y - 2, C_TITLE)
  Else TriF(X - 3, Y - 7, X - 8, Y - 4, X - 3, Y - 2, C_TITLE);
  { balayage }
  TSmall(442, PNY + 48, 'BALAYAGE', C_TEXT);
  Gauge(510, PNY + 47, 110, CuR(CuSwp * 100), 100, Rmp(H_CYAN, 5));
  { pierres qui restent a lancer }
  For T := 0 To 1 Do
  Begin
    Y := PNY + 64 + T * 0;
    X := 442 + T * 92;
    TSmall(X, Y, CCode[CuCtry[T]], C_TEXT);
    N := 0;
    For K := 0 To CU_NS - 1 Do
      If (CuTeamOf(K) = T) And (K >= CuN) Then
      Begin
        If (K = CuN) And (EvPhase >= 1) And (EvPhase < 4) Then Continue;
        Disc(X + 30 + N * 12, Y + 4, 4, C_OUT);
        Disc(X + 30 + N * 12, Y + 4, 3, Rmp(H_GRAY, 5));
        HL(X + 28 + N * 12, X + 32 + N * 12, Y + 4, Rmp(CuHue[T], 5));
        Inc(N);
      End;
  End;
End;

Procedure CuDraw;
Var X, Y, K, Ofs, Row, N, Tx, Sx, Sy, Sx2, T, Ph : LongInt; Cnt : Boolean;
Begin
  ClipAll;
  If CuTileOk = 0 Then CuMakeTile;
  If EvBgK <> 30 Then
  Begin
    InitPalette;
    ApplyPal;
    EvBgK := 30;
  End;
  { gradins sombres en haut, bandes publicitaires en bas }
  VGrad(0, 0, SCRW - 1, CU_I1 - 1, Rmp(H_NAVY, 1), Rmp(H_NAVY, 3));
  RectF(0, CU_I2 + 1, SCRW - 1, PNY - 1, Rmp(H_NAVY, 2));
  { glace : tuile qui defile avec la camera }
  Ofs := CuR(CuCam * CU_PX);
  For Y := CU_I1 To CU_I2 Do
  Begin
    Row := (Y - CU_I1) * CU_TW;
    X := 0;
    While X < SCRW Do
    Begin
      Tx := (X + Ofs) And (CU_TW - 1);
      N := MinI(CU_TW - Tx, SCRW - X);
      Move(CuTile[Row + Tx], Fb[(SCRH - 1 - Y) * SCRW + X], N);
      X := X + N;
    End;
  End;
  SetClip(0, CU_I1, SCRW - 1, CU_I2);
  { bouts de la piste }
  Sx := CuSX(-0.6);
  If Sx > 0 Then RectF(0, CU_I1, Sx - 1, CU_I2, Rmp(H_NAVY, 1));
  Sx := CuSX(42.67);
  If Sx < SCRW Then RectF(Sx + 1, CU_I1, SCRW - 1, CU_I2, Rmp(H_NAVY, 1));
  { maisons, lignes }
  CuHouse(3.66); CuHouse(38.41);
  HL(CuSX(1.83), CuSX(40.24), CU_CY, Rmp(H_NAVY, 3));
  VL(CuSX(3.66), CU_I1, CU_I2, Rmp(H_NAVY, 3));
  VL(CuSX(38.41), CU_I1, CU_I2, Rmp(H_NAVY, 3));
  VL(CuSX(1.83), CU_I1, CU_I2, Rmp(H_NAVY, 2));
  VL(CuSX(40.24), CU_I1, CU_I2, Rmp(H_NAVY, 2));
  For K := -1 To 1 Do
  Begin
    VL(CuSX(10.06) + K, CU_I1, CU_I2, Rmp(H_RED, 4));
    VL(CuSX(32.01) + K, CU_I1, CU_I2, Rmp(H_RED, 4));
  End;
  { appuis (blocs de caoutchouc) }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Sx := CuSX(0) Else Sx := CuSX(42.07);
    RectF(Sx - 3, CU_CY - 14, Sx + 3, CU_CY - 5, C_OUT); RectF(Sx - 3, CU_CY + 5, Sx + 3, CU_CY + 14, C_OUT);
    RectF(Sx - 2, CU_CY - 13, Sx + 2, CU_CY - 6, Rmp(H_GRAY, 2)); RectF(Sx - 2, CU_CY + 6, Sx + 2, CU_CY + 13, Rmp(H_GRAY, 2));
  End;
  { bandes de cote (bois bleu) }
  ClipAll;
  RectF(0, CU_I1 - 4, SCRW - 1, CU_I1 - 1, Rmp(H_BLUE, 3)); HL(0, SCRW - 1, CU_I1 - 4, Rmp(H_BLUE, 6));
  RectF(0, CU_I2 + 1, SCRW - 1, CU_I2 + 4, Rmp(H_BLUE, 3)); HL(0, SCRW - 1, CU_I2 + 4, Rmp(H_BLUE, 1));
  { panneaux publicitaires qui defilent avec la piste }
  For K := -1 To 8 Do
  Begin
    Sx := CuSX(K * 6.0 - 0.5);
    If (Sx > -130) And (Sx < SCRW) Then AdBoard(Sx, CU_I2 + 7, Sx + 118, PNY - 3, K + 3);
  End;
  SetClip(0, CU_I1, SCRW - 1, CU_I2);
  { pierres en jeu }
  If EvPhase = 4 Then T := CuEndTm Else T := -2;
  For K := 0 To CU_NS - 1 Do
    If CuIn[K] = 1 Then
    Begin
      Cnt := (T >= 0) And CuCounts(K, T);
      CuStone(CuSX(CuX[K]), CuSY(CuY[K]), CuTm[K], CuA[K], Cnt);
    End;
  { capitaine et balai (visee) }
  If EvPhase <= 1 Then
  Begin
    Sx := CuSX(38.41); Sy := CuSY(CuAim);
    CuPlayer(CuSX(39.45), Sy - 14, CuTeamOf(CuN), Sx, Sy, 0);
    If EvPhase = 0 Then
    Begin
      { ligne de visee depuis l'appui }
      For K := 0 To 40 Do
      Begin
        X := CuSX(38.41 - K * 0.25);
        Y := CuSY(CuAim * (1 - K * 0.25 / (38.41 - 0.9)));
        If (K And 1) = 0 Then PSet(X, Y, Rmp(H_YEL, 4));
      End;
    End;
  End;
  { lanceur et pierre en main }
  If EvPhase = 1 Then
  Begin
    Sx := CuSX(CuSlX); Sy := CU_CY;
    CuThrower(Sx, Sy, CuTeamOf(CuN), True);
    CuStone(Sx, Sy, CuTeamOf(CuN), 0, False);
  End
  Else If (EvPhase = 0) And (CuCam < 2) Then
  Begin
    CuThrower(CuSX(0.9), CU_CY, CuTeamOf(CuN), True);
    CuStone(CuSX(0.9), CU_CY, CuTeamOf(CuN), 0, False);
  End
  Else If (EvPhase = 2) And (CuSX(CuThrX) > -40) Then CuThrower(CuSX(CuThrX + 0.4), CU_CY, CuTeamOf(CuN), False);
  { balayeurs autour de la pierre lancee }
  If (EvPhase = 2) And (CuIn[CuN] = 1) And ((CuVx[CuN] <> 0) Or (CuVy[CuN] <> 0)) Then
  Begin
    Sx := CuSX(CuX[CuN]); Sy := CuSY(CuY[CuN]);
    T := CuTeamOf(CuN);
    If CuSwpT > 0 Then Ph := ISin(Frm * 160) * 7 Div 1024 Else Ph := 0;
    CuPlayer(Sx + 30, Sy - 30, T, Sx + 22 + Ph, Sy - 6, 0);
    CuPlayer(Sx + 34, Sy + 30, T, Sx + 26 - Ph, Sy + 6, 0);
  End;
  ClipAll;
  CuMap;
  CuBoard;
  If (EvPhase = 4) And (CuEndTm >= 0) Then
  Begin
    TTextCS(CuSX(38.41), CU_I1 + 6, CCode[CuCtry[CuEndTm]] + ' marque ' + IStr(CuEndPts), C_YEL);
  End;
  CuPanel;
  If (EvPhase = 0) And CuHumT(CuTeamOf(CuN)) And ((Frm Div 12) Mod 2 = 0) Then
    TTextCS(SCRW Div 2 - 60, CU_I2 - 22, 'ESPACE : lancer', C_YEL);
  If (EvPhase = 1) And CuHumT(CuTeamOf(CuN)) Then TTextCS(SCRW Div 2, CU_I2 - 22, 'ESPACE : l'#131'cher la pierre !', C_YEL);
  If (EvPhase = 2) And CuHumT(CuTeamOf(CuN)) And (EvPhT < 90) Then TTextCS(SCRW Div 2, CU_I2 - 22, 'ESPACE (martel'#130') : balayer', C_YEL);
  Sx2 := 0;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Epreuve 12 : snowboard, half-pipe                                     }
{ ==================================================================== }

{ Vue en perspective dans l'axe du half-pipe (on regarde la piste qui
  descend), le planchiste traverse la piste de gauche a droite et passe
  au-dessus des rebords : il est vu de cote, en travers de sa planche
  (fixations, jambes flechies, bras ecartes, casque et lunettes, tenue
  aux couleurs du pays). Projection : point (x, h, d) -> X = 316 +
  30 x f, Y = 76 + (236 - 30 h) f, f = 1 / (1 + d / 10) ; le coureur est
  a d = 3 m, la camera le suit le long de la piste (9 m/s) : reperes
  bleus tous les 15 m, drapeaux, spectateurs, sillons et traces dans
  la neige.
  Profil (en m) : fond plat de 6 m, courbes de 5 m de rayon (quart de
  cercle), 0,4 m de paroi verticale : rebord a 5,4 m de haut, a 8 m de
  l'axe. Sur la neige, le coureur avance selon l'abscisse curviligne S
  (vitesse V) : V' = -g sin(a) - (0,15 + 0,0015 V2) ; la pente de la
  piste aide un peu dans le fond (0,8 m/s2 sous 11 m/s). Bas en
  descendant une paroi : pomper (+1,5 m/s dans le bas de la courbe,
  +1,2 m/s plus haut ; un appui trop tot, en haut de la paroi, pompe a
  mi-paroi ; une fois par paroi). Au rebord, la vitesse devient
  verticale : saut (hauteur v2 / 2g), petite derive vers l'interieur,
  reception sur la courbe (la vitesse est projetee sur la pente).
  Figures en l'air : Gauche / Droite = demi-tour de rotation (180
  degres en 9 pas), Haut = salto arriere (20 pas), Espace = saisie de
  la planche (12 pas). Reception : rotation sur un multiple de 180
  degres (a 20 degres pres), salto fini (a 54 degres pres), saisie
  lachee ; sinon chute. Les noms des figures sont composes (rotation
  360, 540, 720, cote dos ou cote face ; salto arriere, double ; vrille ;
  saisie).
  Six figures par manche (la manche s'arrete aussi apres 300 pas sans
  sortir du tube), deux manches, la meilleure compte. Note de
  base N = 0,42 S (au-dela de S = 180 : 75,6 + 0,2 (S - 180), 99 au
  plus) x (1 - 0,12 x chutes), S = somme des
  figures reussies (7 x difficulte + 5 x hauteur en m, difficulte =
  1 + 0,45 par demi-tour + 1,6 par salto + 0,4 saisie, moitie pour une
  figure repetee) ; huit juges notent sur 100 autour de N (la plus
  haute et la plus basse ecartees) ; la manche vaut la moyenne des six.
  Ordinateur : il pompe au bon endroit selon son niveau et choisit ses
  figures d'apres le temps de vol (marge selon le niveau, parfois une
  rotation de trop) et, s'il est bon, evite de repeter une figure. }

Const
  SB_LIP = 11.254;                 { abscisse curviligne du rebord }
  SB_NHIT = 6;
  SB_DR = 3;                       { profondeur du coureur (m) }
  SB_NP = 33;                      { points du profil dessine }
  SB_NSEC = 110;                   { tranches de la piste dessinee }
  SB_HY = 76;                      { horizon (ligne de l'ecran) }

Var
  SbS, SbV, SbAx, SbAh, SbAvx, SbAvh, SbZ, SbPeak : Real;
  SbAir, SbFall, SbHits, SbRun, SbPumped, SbFace, SbEndT, SbAirT, SbAiH, SbAiF, SbAiG, SbAiPump, SbSpray, SbSnowT, SbPumpArm : LongInt;
  SbSpinT, SbSpinA, SbFlipT, SbFlipA, SbGrab, SbGrabTot, SbLastSg, SbShow, SbNote, SbBestV, SbBoardOff : LongInt;
  SbPts : Array[0..1] Of LongInt;
  SbHn, SbHf, SbHg, SbHh, SbHok, SbHd : Array[0..SB_NHIT - 1] Of LongInt;
  SbBestN : String;
  SbTrS, SbTrZ : Array[0..159] Of Real;
  SbTrOk : Array[0..159] Of LongInt;
  SbTrN, SbTrP : LongInt;
  SbPx, SbPh : Array[0..SB_NP - 1] Of Real;
  SbPc : Array[0..SB_NP - 1] Of LongInt;

{ profil du half-pipe : position (X, H) et pente Th (rad) a l'abscisse S }
Procedure SbProf(S : Real; Var X, H, Th : Real);
Var A, Sg : Real;
Begin
  If S < 0 Then Sg := -1 Else Sg := 1;
  A := Abs(S);
  If A <= 3 Then
  Begin
    X := S; H := 0; Th := 0;
  End
  Else If A <= 3 + 7.854 Then
  Begin
    Th := (A - 3) / 5;
    X := Sg * (3 + 5 * Sin(Th)); H := 5 * (1 - Cos(Th));
  End
  Else
  Begin
    Th := 1.5708;
    X := Sg * 8; H := 5 + (A - 10.854);
  End;
End;

{ hauteur de la neige a l'abscisse horizontale X (plate-forme au-dela du rebord) }
Function SbHAt(X : Real) : Real;
Var A : Real;
Begin
  A := Abs(X);
  If A <= 3 Then SbHAt := 0
  Else If A < 8 Then SbHAt := 5 - Sqrt(25 - (A - 3) * (A - 3))
  Else SbHAt := 5.4;
End;

Function SbAsin(U : Real) : Real;
Begin
  If U >= 0.9999 Then SbAsin := 1.5708
  Else If U <= -0.9999 Then SbAsin := -1.5708
  Else SbAsin := ArcTan(U / Sqrt(1 - U * U));
End;

{ nom de la figure (demi-tours, saltos, saisie, sens) }
Function SbTrickName(H, F, G, Dir : LongInt) : String;
Var S : String;
Begin
  S := '';
  If F = 1 Then S := 'Salto arri'#138're' Else If F >= 2 Then S := 'Double salto arri'#138're';
  If H > 0 Then
  Begin
    If S = '' Then S := 'Rotation ' + IStr(H * 180) Else S := S + ' vrill'#130' ' + IStr(H * 180);
    If Dir < 0 Then S := S + ' c'#147't'#130' dos' Else S := S + ' c'#147't'#130' face';
  End;
  If G <> 0 Then
  Begin
    If S = '' Then S := 'Saisie de la planche'
    Else If (F > 0) And (H = 0) Then S := S + ' saisi'
    Else S := S + ' saisie';
  End;
  If S = '' Then S := 'Saut droit';
  SbTrickName := S;
End;

{ difficulte d'une figure (x 100) }
Function SbDD(H, F, G : LongInt) : LongInt;
Begin
  SbDD := 100 + H * 45 + F * 160 + G * 40;
End;

{ note de base de la manche (x 10, sur 1000) }
Function SbBase : LongInt;
Var K, J, Falls, Rep : LongInt; S, B : Real;
Begin
  S := 0; Falls := 0;
  For K := 0 To SbHits - 1 Do
  Begin
    If SbHok[K] = 0 Then
    Begin
      Inc(Falls);
      Continue;
    End;
    Rep := 0;
    For J := 0 To K - 1 Do
      If (SbHok[J] <> 0) And (SbHn[J] = SbHn[K]) And (SbHf[J] = SbHf[K]) And (SbHg[J] = SbHg[K]) Then Rep := 1;
    B := 7 * SbDD(SbHn[K], SbHf[K], SbHg[K]) / 100 + 5 * SbHh[K] / 10;
    If Rep <> 0 Then B := B / 2;
    S := S + B;
  End;
  If S > 180 Then B := 75.6 + 0.2 * (S - 180) Else B := 0.42 * S;
  If B > 99 Then B := 99;
  B := B * (1 - 0.12 * Falls);
  If B < 3 Then B := 3;
  SbBase := Trunc(B * 10);
End;

{ huit juges : notes sur 100 (x 10) autour de Base, la plus haute et la plus basse ecartees ;
  rend la moyenne des six autres (x 10) }
Function SbJudges(Base, Spread : LongInt) : LongInt;
Var K, Hi, Lo, S : LongInt;
Begin
  For K := 0 To JgN - 1 Do
  Begin
    JgNote[K] := Base + VRnd(Spread * 2 + 1) - Spread;
    JgNote[K] := (JgNote[K] + 2) Div 5 * 5;
    JgNote[K] := Clamp(JgNote[K], 0, 1000);
    JgOut[K] := 0;
  End;
  Hi := 0; Lo := 0;
  For K := 1 To JgN - 1 Do
  Begin
    If JgNote[K] > JgNote[Hi] Then Hi := K;
    If JgNote[K] < JgNote[Lo] Then Lo := K;
  End;
  If Hi = Lo Then Lo := (Hi + 1) Mod JgN;
  JgOut[Hi] := 1; JgOut[Lo] := 1;
  S := 0;
  For K := 0 To JgN - 1 Do
    If JgOut[K] = 0 Then S := S + JgNote[K];
  SbJudges := (S + 3) Div 6;
End;

{ resume de la derniere manche pour le journal de /TEST : hauteur, demi-tours, salto, saisie }
Function SbDiag : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To SbHits - 1 Do
  Begin
    S := S + Dec1(SbHh[K]) + 'm ' + IStr(SbHn[K] * 180);
    If SbHf[K] <> 0 Then S := S + 'S';
    If SbHg[K] <> 0 Then S := S + 'G';
    If SbHok[K] = 0 Then S := S + 'X';
    If K < SbHits - 1 Then S := S + ', ';
  End;
  SbDiag := S;
End;

Procedure SbNewRun;
Begin
  SbS := -SB_LIP; SbV := 0; SbAir := 0; SbFall := 0; SbHits := 0; SbPumped := 1; SbFace := 0; SbEndT := 0; SbSnowT := 0; SbPumpArm := 0;
  SbAx := 0; SbAh := 0; SbAvx := 0; SbAvh := 0; SbPeak := 0; SbAirT := 0;
  SbSpinT := 0; SbSpinA := 0; SbFlipT := 0; SbFlipA := 0; SbGrab := 0; SbGrabTot := 0; SbLastSg := -1;
  SbShow := 0; SbNote := 0; SbSpray := 0; SbTrN := 0; SbTrP := 0; SbBestN := ''; SbBestV := 0;
  EvPhase := 0; EvPhT := 0;
  JudgesPick(-1);
  If (CurC >= 0) And (CurC < NComp) Then JudgesPick(CmCtry[CurC]);
End;

Procedure SbInit;
Begin
  SbRun := 0; SbPts[0] := 0; SbPts[1] := 0; SbZ := 0;
  SbNewRun;
  If (Demo = 0) And (Headless = 0) Then SetMsg('Espace : s'''#130'lancer dans le half-pipe');
End;

{ fin d'une figure (reception reussie ou chute) }
Procedure SbLand(Ok : Boolean);
Var H, F, G, K : LongInt;
Begin
  H := AbsI((SbSpinA + 90 * Sgn(SbSpinA)) Div 180);
  F := (SbFlipA + 180) Div 360;
  If SbGrabTot >= 6 Then G := 1 Else G := 0;
  If SbHits < SB_NHIT Then
  Begin
    K := SbHits;
    SbHn[K] := H; SbHf[K] := F; SbHg[K] := G; SbHh[K] := Trunc(SbPeak * 10); SbHok[K] := Ord(Ok);
    SbHd[K] := Sgn(SbSpinT);
    Inc(SbHits);
    If Ok And ((SbBestN = '') Or (SbDD(H, F, G) * 10 + SbHh[K] > SbBestV)) Then
    Begin
      SbBestN := SbTrickName(H, F, G, SbHd[K]);
      SbBestV := SbDD(H, F, G) * 10 + SbHh[K];
    End;
    If Headless = 0 Then
    Begin
      If Ok Then SetMsg(SbTrickName(H, F, G, SbHd[K]) + '  (' + Dec1(SbHh[K]) + ' m)')
      Else SetMsg(SbTrickName(H, F, G, SbHd[K]) + ' : chute !');
    End;
  End;
  { la planche est-elle a l'envers (rotation impaire) ? }
  If Ok And ((H And 1) <> 0) Then SbFace := 2 - SbFace;
  SbSpinT := 0; SbSpinA := 0; SbFlipT := 0; SbFlipA := 0; SbGrab := 0; SbGrabTot := 0;
End;

Procedure SbStep;
Var Sk, Sub, K, J : LongInt; X, H, Th, Sg, Acc, Fr, Hs, A : Real; Ok : Boolean;
Begin
  Inc(EvPhT);
  If EvAi Then Sk := AiSkill Else Sk := 0;
  Case EvPhase Of
    0 :
      Begin
        If EvAi And (EvPhT > 20 - 12 * Ord(AutoAll <> 0)) Then IF_ := 1;
        If (IF_ > 0) And (EvPhT > 3) Then
        Begin
          EvPhase := 1; EvPhT := 0; SbV := 5.5; SbPumped := 0;
          PlaySnd(SN_SWISH);
          SbAiPump := 0;
        End;
      End;
    1, 2 :
      Begin
        SbZ := SbZ + 0.36;
        If SbAir = 0 Then
        Begin
          { ---- sur la neige ---- }
          { plus assez de vitesse pour sortir du tube : fin de la manche }
          Inc(SbSnowT);
          If (EvPhase = 1) And (SbFall = 0) And (SbSnowT > 300) Then
          Begin
            EvPhase := 2; EvPhT := 0;
            If Headless = 0 Then SetMsg('Plus assez de vitesse : fin de la manche');
          End;
          If EvAi And (SbFall = 0) And (EvPhase = 1) Then
          Begin
            { l'ordinateur pompe dans le bas de la courbe }
            If (SbPumped = 0) And (SbS * SbV < 0) Then
            Begin
              If SbAiPump = 0 Then SbAiPump := 15 + VRnd(20) * (100 - Sk) Div 50 + VRnd(10);
              If Abs(SbS) < 3 + SbAiPump / 10 Then ID := 1;
            End;
          End;
          { trop tot (haut de la paroi) : le pompage est arme et se fait a mi-paroi }
          If (ID > 0) And (SbPumped = 0) And (SbS * SbV < 0) And (Abs(SbS) >= 8) And (Abs(SbS) < 10.85) And (SbFall = 0) And (EvPhase = 1) Then
            SbPumpArm := 1;
          If (SbPumpArm <> 0) And (Abs(SbS) < 8) Then
          Begin
            SbPumpArm := 0;
            ID := 1;
          End;
          If (ID > 0) And (SbPumped = 0) And (SbS * SbV < 0) And (Abs(SbS) > 3) And (Abs(SbS) < 8) And (SbFall = 0) And (EvPhase = 1) Then
          Begin
            If Abs(SbS) < 5.5 Then A := 1.5 Else A := 1.2;
            If SbS > 0 Then SbV := SbV - A Else SbV := SbV + A;
            SbPumped := 1; SbSpray := 6;
            If (Headless = 0) And (Not EvAi) Then PlaySnd(SN_SWISH);
          End;
          For Sub := 1 To 2 Do
          Begin
            SbProf(SbS, X, H, Th);
            If SbS < 0 Then Sg := -1 Else Sg := 1;
            Acc := -9.81 * Sin(Th) * Sg;
            Fr := 0.15 + 0.0015 * SbV * SbV;
            If SbFall > 0 Then Fr := 2.5;
            If EvPhase = 2 Then Fr := 3.0;
            If Abs(SbV) > 14.2 Then Fr := Fr + 2;
            If SbV > 0 Then Acc := Acc - Fr Else If SbV < 0 Then Acc := Acc + Fr;
            If (Abs(SbS) <= 3) And (Abs(SbV) < 11) And (SbFall = 0) And (EvPhase = 1) Then
            Begin
              If SbV >= 0 Then Acc := Acc + 0.8 Else Acc := Acc - 0.8;
            End;
            SbV := SbV + Acc * 0.02;
            If (EvPhase = 2) And (Abs(SbS) <= 3) And (Abs(SbV) < 0.3) Then SbV := 0;
            SbS := SbS + SbV * 0.02;
            If SbS * SbV > 0 Then SbPumped := 0;
            If SbS * SbV > 0 Then SbAiPump := 0;
            If SbS * SbV > 0 Then SbPumpArm := 0;
            { envol au rebord }
            If (Abs(SbS) >= SB_LIP) And (SbS * SbV > 0) Then
            Begin
              If (EvPhase = 2) Or (SbFall > 0) Then
              Begin
                SbS := Sg * (SB_LIP - 0.01); SbV := -SbV * 0.3;
              End
              Else
              Begin
                SbAir := 1; SbAirT := 0; SbSnowT := 0;
                SbAx := Sg * 8; SbAh := 5.4; SbAvh := Abs(SbV); SbAvx := -Sg * 0.15; SbPeak := 0;
                SbLastSg := CuR(Sg);
                SbSpinT := 0; SbSpinA := 0; SbFlipT := 0; SbFlipA := 0; SbGrab := 0; SbGrabTot := 0;
                If EvAi Then
                Begin
                  { plan de l'ordinateur d'apres le temps de vol }
                  K := Trunc(2 * SbAvh / 9.81 / 0.04) - 3 - (100 - Sk) Div 20;
                  SbAiF := 0;
                  If (Sk > 70) And (K >= 24) And (VRnd(100) < Sk - 40) Then SbAiF := 1;
                  SbAiH := MinI(K Div 9, 1 + Sk Div 22);
                  If SbAiH < 0 Then SbAiH := 0;
                  If VRnd(250) < 100 - Sk Then Inc(SbAiH);
                  If (SbAiF = 1) And (SbAiH > 2) Then SbAiH := 2;
                  SbAiG := Ord((Sk > 35) And (VRnd(100) < 50 + Sk Div 3) And (K > 16));
                  { un bon athlete evite de refaire la meme figure }
                  For J := 0 To SbHits - 1 Do
                    If (SbHok[J] <> 0) And (SbHn[J] = SbAiH) And (SbHf[J] = SbAiF) And (SbHg[J] = SbAiG) And (VRnd(100) < Sk) Then
                    Begin
                      If (SbAiG = 0) And (K > 16) Then SbAiG := 1
                      Else If SbAiH > 1 Then Dec(SbAiH)
                      Else SbAiG := 1 - SbAiG;
                    End;
                End;
                Break;
              End;
            End;
          End;
          If SbFall > 0 Then
          Begin
            Dec(SbFall);
            If (SbFall = 0) And (EvPhase = 1) Then
            Begin
              { il se releve et repart }
              If Abs(SbV) < 7 Then
              Begin
                If SbS > 0 Then SbV := -9 Else SbV := 9;
              End;
              If SbHits >= SB_NHIT Then
              Begin
                EvPhase := 2; EvPhT := 0;
              End;
            End;
          End;
          { traces dans la neige }
          SbTrS[SbTrP] := SbS; SbTrZ[SbTrP] := SbZ; SbTrOk[SbTrP] := Ord(SbFall = 0);
          SbTrP := (SbTrP + 1) Mod 160;
          If SbTrN < 160 Then Inc(SbTrN);
        End
        Else
        Begin
          { ---- en l'air ---- }
          Inc(SbAirT);
          If EvAi Then
          Begin
            If SbAirT = 1 Then
            Begin
              If (SbHits And 1) = 0 Then IR := SbAiH Else IL := SbAiH;
            End;
            If (SbAirT = 2) And (SbAiF > 0) Then IU := SbAiF;
            If (SbAirT = 3) And (SbAiG > 0) Then IF_ := 1;
          End;
          If (IL > 0) And (SbSpinT <= 0) Then SbSpinT := SbSpinT - 180 * IL;
          If (IR > 0) And (SbSpinT >= 0) Then SbSpinT := SbSpinT + 180 * IR;
          If IU > 0 Then SbFlipT := SbFlipT + 360 * IU;
          If (IF_ > 0) And (SbGrab = 0) Then SbGrab := 12;
          If SbSpinA < SbSpinT Then SbSpinA := MinI(SbSpinT, SbSpinA + 20)
          Else If SbSpinA > SbSpinT Then SbSpinA := MaxI(SbSpinT, SbSpinA - 20);
          If SbFlipA < SbFlipT Then SbFlipA := MinI(SbFlipT, SbFlipA + 18);
          If SbGrab > 0 Then
          Begin
            Dec(SbGrab);
            Inc(SbGrabTot);
          End;
          SbAvh := SbAvh - 9.81 * 0.04;
          SbAh := SbAh + SbAvh * 0.04; SbAx := SbAx + SbAvx * 0.04;
          If SbAh - 5.4 > SbPeak Then SbPeak := SbAh - 5.4;
          If SbAvh < 0 Then
          Begin
            Hs := SbHAt(SbAx);
            If ((Abs(SbAx) < 8) And (SbAh <= Hs)) Or ((Abs(SbAx) >= 8) And (SbAh <= 5.4)) Then
            Begin
              { reception : bien orientee ? }
              K := ((SbSpinA Mod 180) + 180) Mod 180;
              Ok := ((K <= 20) Or (K >= 160)) And (((SbFlipA Mod 360) <= 54) Or ((SbFlipA Mod 360) >= 306)) And (SbGrab = 0);
              If Abs(SbAx) >= 8 Then Ok := False;
              If Abs(SbAx) >= 8 Then SbAx := SbLastSg * 7.9;
              Th := SbAsin((Abs(SbAx) - 3) / 5);
              If Th < 0 Then Th := 0;
              If SbAx < 0 Then Sg := -1 Else Sg := 1;
              SbS := Sg * (3 + 5 * Th);
              SbV := SbAvx * Cos(Th) + SbAvh * Sg * Sin(Th);
              SbAir := 0; SbPumped := 0; SbAiPump := 0;
              If Ok Then
              Begin
                PlaySnd(SN_LAND);
                SbSpray := 8;
              End
              Else
              Begin
                SbFall := 45; SbV := SbV * 0.5;
                PlaySnd(SN_FALL);
                If Headless = 0 Then SetBig('CHUTE', C_RED, 40);
              End;
              SbLand(Ok);
              If Ok And (SbHits >= SB_NHIT) Then
              Begin
                EvPhase := 2; EvPhT := 0;
              End;
            End;
          End;
        End;
        If SbSpray > 0 Then Dec(SbSpray);
        If (EvPhase = 1) And (EvPhT > 2500) Then
        Begin
          EvPhase := 2; EvPhT := 0;
        End;
        If (EvPhase = 2) And (SbAir = 0) And (SbFall = 0) And ((EvPhT > 60) Or (Headless <> 0) And (EvPhT > 2)) Then
        Begin
          EvPhase := 3; EvPhT := 0; SbShow := 0; SbNote := 0;
          SbPts[SbRun] := SbJudges(SbBase, 25);
          If SbHits = 0 Then SbPts[SbRun] := 0;
          PlaySnd(SN_CHEER);
        End;
      End;
    3 :
      Begin
        If Headless <> 0 Then EvPhT := 300;
        If (EvPhT Mod 8 = 0) And (SbShow < JgN) Then
        Begin
          Inc(SbShow);
          PlaySnd(SN_BEEP);
        End;
        If (SbShow >= JgN) And (SbNote = 0) And (EvPhT > JgN * 8 + 6) Then
        Begin
          SbNote := 1;
          PlaySnd(SN_BEEP2);
        End;
        If EvPhT > JgN * 8 + 60 - 30 * Ord(AutoAll <> 0) Then
        Begin
          If SbRun = 0 Then
          Begin
            SbRun := 1;
            SbNewRun;
            If (Headless = 0) And (Demo = 0) Then SetMsg('Deuxi'#138'me manche : Espace');
          End
          Else
          Begin
            EvVal := MaxI(SbPts[0], SbPts[1]); EvValX := SbPts[0]; EvValY := SbPts[1]; EvOk := Ord(EvVal > 0);
            EvDone := 1;
          End;
        End;
      End;
  End;
End;

{ ---- dessin ---- }

Procedure SbP(X, H, D : Real; Var Sx, Sy : LongInt);
Var F : Real;
Begin
  If D < -9 Then D := -9;
  F := 1 / (1 + D / 10);
  Sx := 316 + CuR(X * 30 * F);
  Sy := SB_HY + CuR((236 - H * 30) * F);
End;

{ profil dessine : plate-forme, rebord, paroi, courbe, fond (gauche -> droite) }
Procedure SbMakeProfile;
Var K, N, J : LongInt; Th, Dx, Dh, L, B : Real;
Begin
  N := 0;
  SbPx[N] := -26; SbPh[N] := 5.4; Inc(N);
  SbPx[N] := -12; SbPh[N] := 5.4; Inc(N);
  SbPx[N] := -8; SbPh[N] := 5.4; Inc(N);
  For K := 0 To 12 Do
  Begin
    Th := 1.5708 * (12 - K) / 12;
    SbPx[N] := -(3 + 5 * Sin(Th)); SbPh[N] := 5 * (1 - Cos(Th)); Inc(N);
  End;
  SbPx[N] := 0; SbPh[N] := 0; Inc(N);
  For K := 0 To 12 Do
  Begin
    Th := 1.5708 * K / 12;
    SbPx[N] := 3 + 5 * Sin(Th); SbPh[N] := 5 * (1 - Cos(Th)); Inc(N);
  End;
  SbPx[N] := 8; SbPh[N] := 5.4; Inc(N);
  SbPx[N] := 12; SbPh[N] := 5.4; Inc(N);
  SbPx[N] := 26; SbPh[N] := 5.4; Inc(N);
  { eclairage de chaque segment (soleil en haut a droite) }
  For J := 0 To N - 2 Do
  Begin
    Dx := SbPx[J + 1] - SbPx[J]; Dh := SbPh[J + 1] - SbPh[J];
    L := Sqrt(Dx * Dx + Dh * Dh);
    If L < 0.001 Then L := 0.001;
    B := (-Dh / L) * 0.55 + (Dx / L) * 0.83;
    SbPc[J] := P_SNOW + 7 + Clamp(CuR((B + 0.6) / 1.45 * 8), 0, 8);
  End;
  For J := N - 1 To SB_NP - 1 Do SbPc[J] := P_SNOW + 14;
End;

Procedure SbMakeBg;
Var K, J, X1, Y1, X2, Y2, X3, Y3, X4, Y4, C, Sg, I, X, Y : LongInt; D0, D1, D, F, Xx : Real;
Begin
  SkyDay(0);
  ClipAll;
  VGrad(0, 0, SCRW - 1, SB_HY + 6, P_SKY, P_SKY + 31);
  Cloud(120, 24, 90, 31); Cloud(480, 36, 110, 32);
  Mountains(0, SCRW - 1, SB_HY + 2, 50, 133, 0, 1);
  RectF(0, SB_HY, SCRW - 1, PNY - 1, P_SNOW + 13);
  SbMakeProfile;
  { la piste, des tranches lointaines aux plus proches }
  For K := SB_NSEC - 1 DownTo 0 Do
  Begin
    D1 := (K + 1) / SB_NSEC; D1 := -2.2 + 170 * D1 * D1;
    D0 := K / SB_NSEC; D0 := -2.2 + 170 * D0 * D0;
    For J := 0 To SB_NP - 2 Do
    Begin
      SbP(SbPx[J], SbPh[J], D1, X1, Y1); SbP(SbPx[J + 1], SbPh[J + 1], D1, X2, Y2);
      SbP(SbPx[J + 1], SbPh[J + 1], D0, X3, Y3); SbP(SbPx[J], SbPh[J], D0, X4, Y4);
      C := SbPc[J];
      If D0 > 70 Then C := FogT[C] Else If (D0 > 40) And ((K And 1) = 0) Then C := FogT[C];
      QuadF(X1, Y1, X2, Y2, X3, Y3, X4, Y4, C);
    End;
  End;
  { sillons de damage le long de la piste }
  For J := 1 To SB_NP - 2 Do
  Begin
    If Abs(SbPx[J]) > 12.5 Then Continue;
    SbP(SbPx[J], SbPh[J], -2.2, X1, Y1); SbP(SbPx[J], SbPh[J], 160, X2, Y2);
    C := MaxI(P_SNOW + 6, SbPc[J] - 1);
    LineC(X1, Y1, X2, Y2, C);
  End;
  { rebords : arete nette }
  For Sg := -1 To 1 Do
  Begin
    If Sg = 0 Then Continue;
    SbP(Sg * 8, 5.4, -2.2, X1, Y1); SbP(Sg * 8, 5.4, 160, X2, Y2);
    LineC(X1, Y1, X2, Y2, P_SNOW + 15);
    SbP(Sg * 8, 5.0, -2.2, X1, Y1); SbP(Sg * 8, 5.0, 160, X2, Y2);
    LineC(X1, Y1, X2, Y2, P_SNOW + 9);
  End;
  { grain de la neige }
  For K := 0 To 9999 Do
  Begin
    X := Hash(K, 1, 717) Mod SCRW; Y := SB_HY + 2 + Hash(K, 2, 717) Mod (PNY - SB_HY - 2);
    C := PGet(X, Y);
    If (C >= P_SNOW + 2) And (C <= P_SNOW + 14) Then
    Begin
      If (K And 1) = 0 Then PSet(X, Y, C + 1) Else PSet(X, Y, C - 1);
    End;
  End;
  { filets de securite et spectateurs sur les plates-formes }
  For Sg := -1 To 1 Do
  Begin
    If Sg = 0 Then Continue;
    SbP(Sg * 10, 6.3, -2.2, X1, Y1); SbP(Sg * 10, 6.3, 160, X2, Y2);
    LineC(X1, Y1, X2, Y2, Rmp(H_ORANGE, 5));
    SbP(Sg * 10, 5.4, -2.2, X3, Y3); SbP(Sg * 10, 5.4, 160, X4, Y4);
    LineC(X3, Y3, X4, Y4, Rmp(H_ORANGE, 3));
    For K := 60 DownTo 0 Do
    Begin
      D := 3 + K * 1.6;
      For I := 0 To 5 Do
      Begin
        Xx := Sg * (11.2 + I * 0.75 + (Hash(K, I, 5) Mod 30) / 100);
        F := 1 / (1 + D / 10);
        SbP(Xx, 5.4, D, X, Y);
        C := Hash(K, I + Sg * 7, 77);
        J := MaxI(1, CuR(0.22 * 30 * F));
        RectF(X - J, Y - CuR(1.4 * 30 * F), X + J, Y, P_CROWD + (C And 7));
        Disc(X, Y - CuR(1.6 * 30 * F), MaxI(1, CuR(0.13 * 30 * F)), Rmp(H_SKIN, 4 + ((C Shr 4) And 1)));
        If (C And 48) = 0 Then RectF(X - J, Y - CuR(1.75 * 30 * F), X + J, Y - CuR(1.6 * 30 * F), P_CROWD + ((C Shr 6) And 7));
      End;
    End;
  End;
  FbToBg;
End;

{ planche vue de cote (dans sa longueur) sous les pieds, a la hauteur By }
Procedure SbBoardSide(Cx, By, Hl : LongInt);
Var C1, C2 : LongInt;
Begin
  C1 := Rmp(QS2, 4); C2 := Rmp(QS1, 6);
  ThickLine(Cx - Hl, By, Cx + Hl, By, SR(2) + 1, C_OUT);
  ThickLine(Cx - Hl - SL(3), By - SL(3), Cx - Hl, By, SR(2) + 1, C_OUT);
  ThickLine(Cx + Hl, By, Cx + Hl + SL(3), By - SL(3), SR(2) + 1, C_OUT);
  ThickLine(Cx - Hl, By, Cx + Hl, By, SR(2), C1);
  LineC(Cx - Hl - SL(3), By - SL(3), Cx - Hl, By, C1);
  LineC(Cx + Hl, By, Cx + Hl + SL(3), By - SL(3), C1);
  HL(Cx - Hl + 2, Cx + Hl - 2, By - 1, C2);
  HL(Cx - Hl + 2, Cx + Hl - 2, By + SR(2), Rmp(H_GRAY, 5));
End;

{ le planchiste debout, hanches en (Hx, Hy) ; View : 0 face, 1 et 3 profil, 2 dos ;
  Pose : 0 glisse, 1 en l'air, 2 saisie, 3 chute }
Procedure SbRider(Hx, Hy, View, Pose : LongInt);
Var Ay, By, K, Hl : LongInt;
Begin
  PoseReset;
  SuitOf(CurC);
  QX := Hx; QY := Hy; QSc := 300; QHelm := 1; QGog := 1; QHelmH := QS2; QSki := 0;
  Hl := SL(21);
  If (View = 0) Or (View = 2) Then
  Begin
    QBack := Ord(View = 2);
    QTorso := 40;
    QThigh[0] := 110; QThigh[1] := 110; QShin[0] := -40; QShin[1] := -40;
    QUarm[0] := 300; QUarm[1] := 300; QFarm[0] := 250; QFarm[1] := 250;
    If Pose = 1 Then
    Begin
      QThigh[0] := 150; QThigh[1] := 150; QShin[0] := -90; QShin[1] := -90;
      QUarm[0] := 330; QUarm[1] := 330; QFarm[0] := 330; QFarm[1] := 330;
    End
    Else If Pose = 2 Then
    Begin
      QTorso := 120;
      QThigh[0] := 190; QThigh[1] := 190; QShin[0] := -150; QShin[1] := -150;
      QUarm[0] := 90; QFarm[0] := -30; QUarm[1] := 420; QFarm[1] := 440;
    End
    Else If Pose = 3 Then
    Begin
      QUarm[0] := 400; QUarm[1] := 160; QFarm[0] := 470; QFarm[1] := 100;
    End;
    Ay := Hy + SL(10) * ICos(QThigh[0]) Div 1024 + SL(10) * ICos(QShin[0]) Div 1024;
    By := Ay + SL(3);
    SbBoardOff := By - Hy;
    SbBoardSide(Hx, By, Hl);
    DrawFront;
    { fixations : sangles sur les chaussures }
    For K := 0 To 1 Do
    Begin
      RectF(FrAx[K] - SR(3), FrAy[K] + SL(1), FrAx[K] + SR(3), FrAy[K] + SL(2), C_OUT);
      HL(FrAx[K] - SR(3) + 1, FrAx[K] + SR(3) - 1, FrAy[K] + SL(1), Rmp(QS1, 6));
      RectF(FrAx[K] - SR(3), FrAy[K] + SL(2), FrAx[K] - SR(3) + 1, By - 1, C_OUT);
    End;
  End
  Else
  Begin
    { de profil : la planche est vue par le bout }
    If View = 1 Then QDir := 1 Else QDir := -1;
    QTorso := 60;
    QThigh[0] := 90; QThigh[1] := 70; QShin[0] := -80; QShin[1] := -70;
    QUarm[0] := 220; QFarm[0] := 260; QUarm[1] := -200; QFarm[1] := -240;
    If Pose = 2 Then
    Begin
      QTorso := 160; QThigh[0] := 230; QThigh[1] := 220; QShin[0] := -150; QShin[1] := -140;
      QUarm[0] := 60; QFarm[0] := 0;
    End;
    Joints;
    By := MaxI(JAy[0], JAy[1]) + SL(3);
    SbBoardOff := By - Hy;
    Ellipse(Hx + QDir * SL(1), By, SL(6), SR(2) + 1, C_OUT);
    Ellipse(Hx + QDir * SL(1), By, SL(6) - 1, SR(2), Rmp(QS2, 4));
    HL(Hx + QDir * SL(1) - SL(6) + 2, Hx + QDir * SL(1) + SL(6) - 2, By - 1, Rmp(QS1, 6));
    DrawSide;
  End;
End;

{ recopie tournee du gros plan (Scr, 101 x 101, centre 50, 50) au centre (Cx, Cy) }
Procedure SbBoxPut(Cx, Cy, A : LongInt);
Var X, Y, Sx, Sy, Cs, Sn, Dx, Dy, C : LongInt;
Begin
  Cs := ICos(A); Sn := ISin(A);
  For Y := MaxI(Cy - 50, ClY1) To MinI(Cy + 50, ClY2) Do
    For X := MaxI(Cx - 50, ClX1) To MinI(Cx + 50, ClX2) Do
    Begin
      Dx := X - Cx; Dy := Y - Cy;
      Sx := 50 + (Dx * Cs + Dy * Sn) Div 1024;
      Sy := 50 + (-Dx * Sn + Dy * Cs) Div 1024;
      If (Sx >= 0) And (Sx <= 100) And (Sy >= 0) And (Sy <= 100) Then
      Begin
        C := Scr[Sy * 101 + Sx];
        If C <> C_KEY Then Fb[(SCRH - 1 - Y) * SCRW + X] := C;
      End;
    End;
End;

Procedure SbPanel;
Var Spd : LongInt;
Begin
  StdPanel(CurE, CurC, True);
  PanelUp(436, PNY + 4, SCRW - 5, SCRH - 5);
  If (SbRun > 0) Or (EvPhase = 3) And (SbNote <> 0) Then LcdBox(442, PNY + 5, 86, 'MANCHE 1', Dec1(SbPts[0]))
  Else LcdBox(442, PNY + 5, 86, 'MANCHE 1', '---');
  If (SbRun = 1) And (EvPhase = 3) And (SbNote <> 0) Then LcdBox(534, PNY + 5, 88, 'MANCHE 2', Dec1(SbPts[1]))
  Else LcdBox(534, PNY + 5, 88, 'MANCHE 2', '---');
  If SbAir <> 0 Then Spd := CuR(Sqrt(SbAvh * SbAvh + SbAvx * SbAvx) * 3.6) Else Spd := CuR(Abs(SbV) * 3.6);
  TSmall(442, PNY + 42, 'Figures : ' + IStr(SbHits) + ' / ' + IStr(SB_NHIT) + '   ' + IStr(Spd) + ' km/h', C_TEXT);
  If (SbAir <> 0) And (SbAh > 5.4) Then TSmall(442, PNY + 54, 'Hauteur : ' + Dec1(CuR((SbAh - 5.4) * 10)) + ' m', C_TEXT)
  Else If SbHits > 0 Then TSmall(442, PNY + 54, 'Derni'#138're : ' + Dec1(SbHh[SbHits - 1]) + ' m', C_TEXT);
  TSmall(442, PNY + 66, 'Manche ' + IStr(SbRun + 1) + ' sur 2', C_DGRAY);
End;

Procedure SbDraw;
Var K, J, X, Y, X2, Y2, A, Sx, Sy, Hh, View, Pose, Zm, Sg, I, C, W : LongInt; X0, H0, Th, D, D2, F, Xs, Hs : Real;
Begin
  ClipAll;
  If EvBgK <> 31 Then
  Begin
    SbMakeBg;
    EvBgK := 31;
  End;
  { 1. le planchiste dessine debout dans un cadre (couleur cle), puis capture }
  If SbAir <> 0 Then
  Begin
    If SbGrab > 0 Then Pose := 2 Else Pose := 1;
  End
  Else If SbFall > 0 Then Pose := 3
  Else Pose := 0;
  View := ((((SbFace * 90 + SbSpinA) Mod 360) + 360 + 45) Mod 360) Div 90;
  RectF(0, 0, 100, 100, C_KEY);
  SetClip(0, 0, 100, 100);
  SbRider(50, 50, View, Pose);
  ClipAll;
  KeyBoxGrab(0, 0, 100, 100);
  { 2. la scene }
  BgToFb;
  SetClip(0, 0, SCRW - 1, PNY - 1);
  { reperes bleus en travers de la piste et drapeaux (tous les 15 m) }
  Zm := Trunc(SbZ / 15);
  For K := Zm + 7 DownTo Zm Do
  Begin
    D := K * 15 - SbZ + SB_DR;
    If (D < -1.5) Or (D > 110) Then Continue;
    For J := 2 To SB_NP - 4 Do
    Begin
      SbP(SbPx[J], SbPh[J], D, X, Y); SbP(SbPx[J + 1], SbPh[J + 1], D, X2, Y2);
      LineC(X, Y, X2, Y2, Rmp(H_BLUE, 5));
      If D < 12 Then LineC(X, Y + 1, X2, Y2 + 1, Rmp(H_BLUE, 4));
    End;
    F := 1 / (1 + D / 10);
    For Sg := -1 To 1 Do
    Begin
      If Sg = 0 Then Continue;
      SbP(Sg * 9, 5.4, D, X, Y);
      Hh := CuR(2.2 * 30 * F);
      VL(X, Y - Hh, Y, Rmp(H_GRAY, 2));
      W := MaxI(3, CuR(1.0 * 30 * F));
      If Sg < 0 Then DrawFlag((K * 7) Mod NCTRY, X - W, Y - Hh, W, MaxI(2, W * 2 Div 3), 0, 0)
      Else DrawFlag((K * 7) Mod NCTRY, X + 1, Y - Hh, W, MaxI(2, W * 2 Div 3), 0, 0);
    End;
  End;
  { traces de la planche dans la neige }
  For I := 1 To SbTrN - 2 Do
  Begin
    J := (SbTrP - I + 160) Mod 160;
    K := (J + 159) Mod 160;
    If (SbTrOk[J] = 0) Or (SbTrOk[K] = 0) Then Continue;
    D := SbTrZ[J] - SbZ + SB_DR; D2 := SbTrZ[K] - SbZ + SB_DR;
    If (D < -1.8) Or (D2 < -1.8) Then Continue;
    SbProf(SbTrS[J], X0, H0, Th); SbP(X0, H0, D, X, Y);
    SbProf(SbTrS[K], X0, H0, Th); SbP(X0, H0, D2, X2, Y2);
    If Abs(X - X2) > 40 Then Continue;
    LineC(X, Y, X2, Y2, P_SNOW + 8);
    If D < 3 Then LineC(X, Y - 1, X2, Y2 - 1, P_SNOW + 10);
  End;
  { ombre et position du planchiste }
  If SbAir <> 0 Then
  Begin
    Xs := SbAx; Hs := SbAh;
    If Abs(SbAx) < 8 Then H0 := SbHAt(SbAx) Else H0 := 5.4;
    SbP(SbAx, H0, SB_DR, X, Y);
    Shadow(X, Y, 9, 2);
    { angle : presque celui de la paroi, plus le salto }
    A := -SbLastSg * 205 - SbLastSg * (SbFlipA * 1024 Div 360);
  End
  Else
  Begin
    SbProf(SbS, Xs, Hs, Th);
    If SbS < 0 Then Sg := -1 Else Sg := 1;
    A := -Sg * CuR(Th * 1024 / 6.28318);
    If SbFall > 0 Then A := A + Sg * 256;
    If EvPhase = 0 Then
    Begin
      { avant le depart : debout sur la plate-forme, au bord du rebord }
      Xs := -8.6; Hs := 5.4; A := 0;
    End;
    SbP(Xs, Hs, SB_DR, X, Y);
    Shadow(X + 2, Y + 1, 12, 3);
  End;
  SbP(Xs, Hs, SB_DR, Sx, Sy);
  { la planche est a SbBoardOff points sous les hanches dans le cadre }
  Hh := SbBoardOff;
  X := Sx + Hh * ISin(A And 1023) Div 1024;
  Y := Sy - Hh * ICos(A And 1023) Div 1024;
  SbBoxPut(X, Y, A And 1023);
  { neige projetee }
  If SbSpray > 0 Then
    For K := 0 To 24 Do
    Begin
      C := Hash(K, Frm, 5);
      PSet(Sx - 14 + C Mod 28, Sy - (C Shr 8) Mod (10 + SbSpray), C_WHITE);
    End;
  ClipAll;
  If EvPhase = 3 Then
  Begin
    If SbNote <> 0 Then
    Begin
      If SbRun = 0 Then JudgesDraw(16, 8, SbShow, Dec1(SbPts[0]), 'Meilleure figure : ' + SbBestN)
      Else JudgesDraw(16, 8, SbShow, Dec1(SbPts[1]), 'Manche 1 : ' + Dec1(SbPts[0]) + '   Meilleure figure : ' + SbBestN);
    End
    Else JudgesDraw(16, 8, SbShow, '', '');
  End;
  If (EvPhase = 0) And (Not EvAi) And ((Frm Div 12) Mod 2 = 0) Then TTextCS(SCRW Div 2, 100, 'ESPACE : partir', C_YEL);
  SbPanel;
  DrawBig;
  DrawMsg;
End;

{ ==================================================================== }
{ Aiguillage des epreuves                                               }
{ ==================================================================== }

{ construit les donnees de l'epreuve (piste, tremplin...) }
Procedure EvBuild(E : LongInt);
Begin
  Case E Of
    E_SP500, E_SP1500 : SpBuild(E);
    E_JUMP : JpBuild;
    E_BIATH, E_NC : BiBuild(E);
    E_BOB, E_LUGE : BoBuild(E);
    E_FIG : FsBuild;
    E_AER : AeBuild;
    E_GS : GsBuild;
    E_CURL, E_SNOW : ;
  End;
End;

{ debut d'une tentative du concurrent C (C2 : second patineur) }
Procedure EvInit(C, C2 : LongInt);
Begin
  EvDone := 0; EvVal := 0; EvValX := 0; EvValY := 0; EvOk := 1; EvT := 0; EvPhase := 0; EvPhT := 0; EvStepN := 0;
  BigT := 0; MsgT := 0;
  CurC := C; CurC2 := C2;
  Case CurE Of
    E_SP500, E_SP1500 : SpInit;
    E_JUMP : JpInit;
    E_BIATH, E_NC : BiInit;
    E_BOB, E_LUGE : BoInit;
    E_FIG : FsInit;
    E_AER : AeInit;
    E_GS : GsInit;
    E_CURL : CuInit;
    E_SNOW : SbInit;
  End;
End;

Function EvAi : Boolean;
Begin
  EvAi := (Demo <> 0) Or (CurC < 0) Or (CmHum[CurC] = 0);
End;

Function AiSkill : LongInt;
Begin
  If (CurC < 0) Or (CmHum[CurC] <> 0) Then AiSkill := 85 Else AiSkill := CmSkill[CurC];
End;

Procedure EvStep;
Begin
  Inc(EvStepN);
  If BigT > 0 Then Dec(BigT);
  If MsgT > 0 Then Dec(MsgT);
  Case CurE Of
    E_SP500, E_SP1500 : SpStep;
    E_JUMP : JpStep;
    E_BIATH, E_NC : BiStep;
    E_BOB, E_LUGE : BoStep;
    E_FIG : FsStep;
    E_AER : AeStep;
    E_GS : GsStep;
    E_CURL : CuStep;
    E_SNOW : SbStep;
  End;
End;

Procedure EvDraw;
Begin
  Case CurE Of
    E_SP500, E_SP1500 : SpDraw;
    E_JUMP : JpDraw;
    E_BIATH, E_NC : BiDraw;
    E_BOB, E_LUGE : BoDraw;
    E_FIG : FsDraw;
    E_AER : AeDraw;
    E_GS : GsDraw;
    E_CURL : CuDraw;
    E_SNOW : SbDraw;
  End;
End;

{ resultat d'un concurrent de l'ordinateur, sans affichage }
Procedure EvSim(C : LongInt);
Var N, D : LongInt;
Begin
  D := Demo;
  Demo := 1;
  Headless := 1;
  EvInit(C, -1);
  N := 0;
  While (EvDone = 0) And (N < 30000) Do
  Begin
    NoInput;
    EvStep;
    Inc(N);
  End;
  If EvDone = 0 Then EvOk := 0;
  Headless := 0;
  Demo := D;
End;

{ curling : match entre deux equipes de l'ordinateur, sans affichage }
Procedure EvSimPair(A, B : LongInt);
Var N, D : LongInt;
Begin
  D := Demo;
  Demo := 1;
  Headless := 1;
  EvInit(A, B);
  N := 0;
  While (EvDone = 0) And (N < 30000) Do
  Begin
    NoInput;
    EvStep;
    Inc(N);
  End;
  If EvDone = 0 Then
  Begin
    EvOk := 0; EvOk2 := 0;
  End;
  Headless := 0;
  Demo := D;
End;

{ lignes d'aide de l'epreuve (ecran de presentation) }
Function EvHelp(E, K : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case E Of
    E_SP500, E_SP1500 :
      Case K Of
        0 : S := 'Gauche et Droite en alternance : une pouss'#130'e par jambe.';
        1 : S := 'Appuyez quand le curseur de la jauge entre dans la zone verte.';
        2 : S := 'Trop t'#147't : pouss'#130'e faible ; deux fois la m'#136'me jambe : faux pas.';
        3 : S := 'D'#130'part au coup de pistolet (deux faux d'#130'parts : disqualifi'#130').';
        4 : If E = E_SP1500 Then S := '1500 m : m'#130'nagez votre endurance (jauge Forces).'
            Else S := 'Joueur du haut (deux joueurs) : Q (ou A) et D.';
      End;
    E_JUMP :
      Case K Of
        0 : S := 'Espace : s'''#130'lancer sur la piste d'''#130'lan.';
        1 : S := 'Espace au bout de la table : l''impulsion (au bon moment !).';
        2 : S := 'En vol : Gauche / Droite pour garder l''assiette (niveau au centre).';
        3 : S := 'Bas juste avant de toucher la neige : r'#130'ception en t'#130'l'#130'mark.';
        4 : S := 'Points : distance (K 120 = 60 pts) + notes de style des juges.';
      End;
    E_BIATH :
      Case K Of
        0 : S := 'Gauche et Droite en alternance, au rythme : la jauge VITESSE monte.';
        1 : S := 'En descente : Bas (position de recherche de vitesse), le pouls baisse.';
        2 : S := 'Au stand : fl'#138'ches pour viser, Espace pour tirer ; la mire tremble';
        3 : S := 'avec le pouls. Entr'#130'e : quitter le stand (20 s par cible debout).';
        4 : S := '20 balles pour deux stands de cinq cibles.';
      End;
    E_BOB, E_LUGE :
      Case K Of
        0 : If E = E_BOB Then S := 'D'#130'part : Gauche et Droite en alternance pour pousser le bob,'
            Else S := 'D'#130'part : Gauche et Droite en alternance pour pagayer,';
        1 : S := 'puis Espace pour sauter dedans avant la ligne.';
        2 : S := 'Dans les virages, le bob monte sur le mur : Gauche / Droite pour';
        3 : S := 'rester pr'#138's de la ligne id'#130'ale (pointill'#130's). Trop haut : il chavire !';
        4 : S := 'Temps interm'#130'diaires et vitesse en km/h.';
      End;
    E_FIG :
      Case K Of
        0 : S := 'Programme libre d''une minute en musique.';
        1 : S := 'Gauche / Droite : tourner ; Haut : '#130'lan (prendre de la vitesse).';
        2 : S := 'Espace : sauter, Espace en l''air : un tour de plus (jusqu'''#224' 3).';
        3 : S := 'Bas juste avant de retomber : r'#130'ception propre. Bas au sol : pirouette.';
        4 : S := 'Notes technique et artistique sur 6,0 (vari'#130't'#130', toute la patinoire).';
      End;
    E_AER :
      Case K Of
        0 : S := 'Deux sauts. Espace : partir ; le tremplin vous envoie tr'#138's haut.';
        1 : S := 'En l''air : Gauche salto, Droite vrille, Haut '#130'cart, Bas group'#130'.';
        2 : S := 'Chaque figure termin'#130'e vaut des points (coefficient de difficult'#130').';
        3 : S := 'Il faut '#136'tre droit, figure finie, en touchant la neige !';
        4 : S := 'Notes : saut (20 %), forme (50 %), r'#130'ception (30 %).';
      End;
    E_GS :
      Case K Of
        0 : S := 'Gauche / Droite : tourner les skis (chaque appui change l''angle).';
        1 : S := 'Bas : recherche de vitesse ; Haut : freiner (chasse-neige).';
        2 : S := 'Passez entre les deux piquets de chaque porte (rouge, puis bleue).';
        3 : S := 'Porte manqu'#130'e : 5 secondes de p'#130'nalit'#130'. Sapins et filets : chute !';
        4 : S := 'Temps interm'#130'diaires sur le parcours.';
      End;
    E_NC :
      Case K Of
        0 : S := 'Premi'#138're partie : un saut (m'#136'mes commandes que le saut '#224' ski).';
        1 : S := 'Seconde partie : course de fond, sans tir (Gauche / Droite en rythme,';
        2 : S := 'Bas en descente).';
        3 : S := 'Chaque point de retard au saut co'#251'te 4 secondes au d'#130'part.';
        4 : S := 'Le classement se fait au temps final.';
      End;
    E_CURL :
      Case K Of
        0 : S := 'Haut / Bas : viser (balai du capitaine) ; Gauche / Droite : effet.';
        1 : S := 'Espace : '#130'lan, puis Espace pour l'#131'cher la pierre (jauge de poids).';
        2 : S := 'L'#131'chez avant la ligne de cochon ; la pierre doit franchir l''autre.';
        3 : S := 'En glissade, martelez Espace pour balayer (plus loin, plus droit).';
        4 : S := '4 manches de 4 pierres : marquent les pierres plus pr'#138's du bouton.';
      End;
    E_SNOW :
      Case K Of
        0 : S := 'Espace : partir. Bas en descendant une paroi : pomper (vitesse).';
        1 : S := 'En l''air : Gauche / Droite rotation (180'#248' par appui), Haut salto';
        2 : S := 'arri'#138're, Espace saisie de la planche.';
        3 : S := 'Figure finie et planche bien orient'#130'e '#133' la r'#130'ception, sinon chute !';
        4 : S := 'Deux manches de six figures, huit juges ; la meilleure manche compte.';
      End;
  End;
  EvHelp := S;
End;

{ ==================================================================== }
{ Ecran titre : paysage alpin, titre dans un bandeau, neige qui tombe   }
{ ==================================================================== }

Const
  NTMENU = 6;
  TMenu : Array[0..NTMENU - 1] Of String[24] = (
    'Nouvelle comp'#130'tition', 'Entra'#140'nement', 'C'#130'r'#130'monie d''ouverture', 'Tableau des records',
    'Les '#130'preuves', 'Quitter');

Var
  TSel, BgKind : LongInt;

{ grand titre dans un bandeau arrondi avec reflet }
Procedure TitleBanner(Cy : LongInt);
Var X1, X2, Y1, Y2, Y, W, R, D, K, X, Tw : LongInt; S : String;
Begin
  S := 'Les jeux d''hiver';
  Tw := Length(S) * 32;
  X1 := SCRW Div 2 - Tw Div 2 - 26; X2 := SCRW Div 2 + Tw Div 2 + 26;
  Y1 := Cy - 40; Y2 := Cy + 40;
  R := 34;
  { ombre portee }
  For Y := Y1 + 6 To Y2 + 6 Do
  Begin
    D := 0;
    If Y - 6 < Y1 + R Then D := R - ISqrt(R * R - (Y1 + R - (Y - 6)) * (Y1 + R - (Y - 6)));
    If Y - 6 > Y2 - R Then D := R - ISqrt(MaxI(0, R * R - ((Y - 6) - (Y2 - R)) * ((Y - 6) - (Y2 - R))));
    HDark(X1 + D + 6, X2 - D + 6, Y);
  End;
  For Y := Y1 To Y2 Do
  Begin
    D := 0;
    If Y < Y1 + R Then D := R - ISqrt(R * R - (Y1 + R - Y) * (Y1 + R - Y));
    If Y > Y2 - R Then D := R - ISqrt(MaxI(0, R * R - (Y - (Y2 - R)) * (Y - (Y2 - R))));
    HL(X1 + D - 3, X2 - D + 3, Y, Rmp(H_GOLD, 3));
    HL(X1 + D - 1, X2 - D + 1, Y, Rmp(H_GOLD, 6));
    { fond bleu nuit en degrade, reflet clair sur la moitie haute }
    K := (Y - Y1) * 5 Div (Y2 - Y1);
    For X := X1 + D + 1 To X2 - D - 1 Do
    Begin
      If (Y < Cy - 4) And (Y > Y1 + 4) Then
        PSet(X, Y, Rmp(H_NAVY, 4 + Ord(Bayer[(Y And 3) * 4 + (X And 3)] < (Cy - Y) * 16 Div 40)))
      Else PSet(X, Y, Rmp(H_NAVY, 3 - Ord(K > 3) + Ord(Bayer[(Y And 3) * 4 + (X And 3)] < 4)));
    End;
  End;
  { reflet : bande claire courbe }
  For Y := Y1 + 6 To Y1 + 18 Do
  Begin
    W := (X2 - X1) Div 2 - 30 - (Y - Y1 - 12) * (Y - Y1 - 12) Div 2;
    For X := SCRW Div 2 - W To SCRW Div 2 + W Do
      If Bayer[(Y And 3) * 4 + (X And 3)] < 9 - (Y - Y1 - 6) * 9 Div 12 Then PSet(X, Y, Rmp(H_BLUE, 6));
  End;
  { lettres glacees }
  TBig(SCRW Div 2 - Tw Div 2, Cy - 31, S, 4, P_ICE + 15, P_ICE + 3, C_OUT);
  { calotte de neige sur le haut des lettres }
  For X := SCRW Div 2 - Tw Div 2 To SCRW Div 2 + Tw Div 2 Do
    For Y := Cy - 34 To Cy + 30 Do
      If (PGet(X, Y) >= P_ICE) And (PGet(X, Y) < P_ICE + 16) And (PGet(X, Y - 1) = C_OUT) And
         ((PGet(X, Y - 2) <> C_OUT) Or (PGet(X, Y - 3) <> C_OUT)) Then
      Begin
        PSet(X, Y - 1, C_WHITE);
        PSet(X, Y, P_SNOW + 15);
        If (Hash(X, Y, 3) And 3) = 0 Then PSet(X, Y - 2, C_WHITE);
      End;
  { etoiles de givre }
  For K := 0 To 5 Do
  Begin
    X := X1 + 20 + Hash(K, 0, 11) Mod (X2 - X1 - 40);
    Y := Y1 + 8 + Hash(K, 1, 11) Mod 60;
    PSet(X, Y, C_WHITE); PSet(X - 1, Y, P_ICE + 12); PSet(X + 1, Y, P_ICE + 12);
    PSet(X, Y - 1, P_ICE + 12); PSet(X, Y + 1, P_ICE + 12);
  End;
  TTextC(SCRW Div 2, Y2 + 6, 'OS2-Zero  -  comp'#130'tition de sports d''hiver', Rmp(H_NAVY, 6));
End;

Procedure MakeTitleBg;
Var X, Y, K, H : LongInt;
Begin
  SetSky($3A78D8, $D8ECFC);
  SetFar($4A6AB8, $DCE8F8);
  ApplyPal;
  ClipAll;
  VGrad(0, 0, SCRW - 1, 230, P_SKY, P_SKY + 31);
  Cloud(90, 150, 120, 1); Cloud(470, 140, 150, 2); Cloud(300, 175, 90, 3);
  { hautes montagnes bleues enneigees }
  Mountains(0, SCRW - 1, 260, 150, 21, 0, 1);
  Mountains(0, SCRW - 1, 280, 110, 33, 0, 0);
  ForestBand(0, SCRW - 1, 250, 290, 5, 1);
  { vallee enneigee }
  For Y := 284 To SCRH - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 13 - (Y - 284) Div 40);
  For Y := 284 To SCRH - 1 Do
    For X := 0 To SCRW - 1 Do
      If (Hash(X, Y, 1) And 31) = 0 Then PSet(X, Y, P_SNOW + 10);
  { village : chalets aux toits rouges, eglise et clocher }
  For K := 0 To 9 Do
  Begin
    X := 180 + K * 30 + (Hash(K, 0, 4) Mod 14);
    Y := 296 + (Hash(K, 1, 4) Mod 10) + AbsI(K - 5) * 2;
    Chalet(X, Y, 16 + (Hash(K, 2, 4) Mod 8), Ord((K Mod 3) = 2));
  End;
  Church(345, 300, 26);
  For K := 0 To 18 Do Pine(130 + K * 22 + Hash(K, 3, 4) Mod 9, 300 + Hash(K, 4, 4) Mod 14, 14 + Hash(K, 5, 4) Mod 10, 2, K);
  { pente du premier plan a gauche et a droite }
  For Y := 250 To SCRH - 1 Do
  Begin
    H := 250 + (SCRH - Y) * 0;
    X := (Y - 250) * 140 Div 150;
    HL(0, 150 - X Div 2 + (VNoise(Y, 30, 9) - 512) Div 40, Y, P_SNOW + 14 + Ord(Y > 330));
    HL(SCRW - 170 + X Div 3 - 30 + (VNoise(Y, 25, 8) - 512) Div 50, SCRW - 1, Y, P_SNOW + 12 + Ord(Y > 300) * 2);
  End;
  For Y := 330 To SCRH - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 15 - Ord(((Y * 7) Mod 23) = 0));
  { traces de ski dans la neige }
  For K := 0 To 120 Do
  Begin
    PSet(40 + K * 4, 360 + ISin(K * 18) Div 90, P_SNOW + 9);
    PSet(43 + K * 4, 362 + ISin(K * 18) Div 90, P_SNOW + 9);
  End;
  { chalet de bois sur la pente a droite, grand sapin a gauche }
  Chalet(560, 318, 70, 1);
  Pine(70, 392, 170, 3, 77);
  Pine(150, 352, 70, 3, 78);
  Pine(610, 370, 90, 3, 79);
  TitleBanner(64);
  FbToBg;
  BgKind := 1; EvBgK := 0;
End;

Procedure DrawTitle;
Var K, Y, X1, X2 : LongInt;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  { fumee des cheminees }
  For K := 0 To 5 Do
  Begin
    Y := (Frm * 2 + K * 13) Mod 60;
    Disc(586 + ISin(Frm * 8 + K * 90) Div 400 + Y Div 6, 262 - Y, 2 + Y Div 15, P_SNOW + 13 - Y Div 10);
  End;
  FlakesDraw;
  { menu dans une boite grise d'OS/2 }
  X1 := 404; X2 := 620;
  PanelUp(X1, 124, X2, 124 + NTMENU * 20 + 10);
  For K := 0 To NTMENU - 1 Do
  Begin
    Y := 130 + K * 20;
    If K = TSel Then
    Begin
      RectF(X1 + 6, Y - 1, X2 - 6, Y + 16, C_SEL);
      TTextC((X1 + X2) Div 2, Y, TMenu[K], C_WHITE);
    End
    Else TTextC((X1 + X2) Div 2, Y, TMenu[K], C_TEXT);
  End;
  If (Frm Div 12) Mod 2 = 0 Then TTextCS(SCRW Div 2, 380, 'Fl'#138'ches et Entr'#130'e, ou la souris', C_WHITE);
End;

{ ==================================================================== }
{ Ceremonies d'ouverture et de cloture                                  }
{ ==================================================================== }

Const
  { escalier vers la vasque : marches de (StX0, StY0) a (StX1, StY1) }
  StX0 = 438; StY0 = 352; StX1 = 560; StY1 = 196; NSTEP = 16;
  VasX = 584; VasY = 176;
  NDOVE = 14;

Var
  CerLit, CerNight, CerT0 : LongInt;
  DvX, DvY, DvV : Array[0..NDOVE - 1] Of LongInt;
  CerFlags : Array[0..9] Of LongInt;
  NCerFlags : LongInt;

{ stade : gradins pleins, projecteurs, montagnes, piste et escalier }
Procedure MakeStadiumBg(Night : LongInt);
Var X, Y, K, C, Tx, Ty : LongInt;
Begin
  If Night <> 0 Then
  Begin
    SetSky($020414, $2A2860);
    SetFar($1A2048, $606C98);
  End
  Else
  Begin
    SetSky($1A2A70, $F0A070);
    SetFar($3A4A88, $D8C8D8);
  End;
  ApplyPal;
  ClipAll;
  VGrad(0, 0, SCRW - 1, 150, P_SKY, P_SKY + 31);
  { etoiles }
  For K := 0 To 90 Do
  Begin
    X := Hash(K, 0, 41) Mod SCRW; Y := Hash(K, 1, 41) Mod (90 - 50 * Ord(Night = 0));
    PSet(X, Y, P_SNOW + 10 + (K And 5));
  End;
  Mountains(0, SCRW - 1, 150, 90, 61, 0, 1);
  Mountains(0, SCRW - 1, 160, 60, 67, 0, 1);
  { tribune du fond : toit, gradins, foule }
  RectF(0, 150, SCRW - 1, 156, Rmp(H_GRAY, 2));
  HL(0, SCRW - 1, 150, Rmp(H_SILVER, 6));
  Crowd(0, 158, SCRW - 1, 228, 3, 17);
  HL(0, SCRW - 1, 229, Rmp(H_GRAY, 1));
  { bandeau de panneaux publicitaires }
  For K := 0 To 6 Do AdBoard(K * 92, 230, K * 92 + 90, 239, K + 2);
  { tours d'eclairage }
  For K := 0 To 1 Do
  Begin
    Tx := 40 + K * 380; Ty := 96;
    RectF(Tx + 18, Ty + 24, Tx + 21, 150, Rmp(H_GRAY, 2));
    RectF(Tx, Ty, Tx + 40, Ty + 24, Rmp(H_GRAY, 1));
    For Y := 0 To 2 Do
      For X := 0 To 4 Do Disc(Tx + 4 + X * 8, Ty + 4 + Y * 8, 2, Rmp(H_YEL, 7));
  End;
  { sol de l'arene : neige damee, en perspective }
  For Y := 240 To SCRH - 1 Do
  Begin
    C := P_SNOW + 9 + (Y - 240) * 6 Div 160;
    HL(0, SCRW - 1, Y, C);
  End;
  For K := -8 To 8 Do LineC(SCRW Div 2 + K * 30, 240, SCRW Div 2 + K * 110, SCRH - 1, P_SNOW + 8);
  For Y := 0 To 4 Do HL(0, SCRW - 1, 250 + Y * Y * 6, P_SNOW + 8);
  { anneau de la piste des delegations }
  For Y := 0 To 2 Do HL(0, SCRW - 1, 330 + Y, Rmp(H_BLUE, 4));
  { grand escalier vers la vasque }
  For K := 0 To NSTEP - 1 Do
  Begin
    X := StX0 + (StX1 - StX0) * K Div NSTEP;
    Y := StY0 + (StY1 - StY0) * K Div NSTEP;
    RectF(X - 8, Y, SCRW - 1, Y + (StY0 - StY1) Div NSTEP, Rmp(H_SILVER, 5 - (K And 1)));
    HL(X - 8, SCRW - 1, Y, C_WHITE);
    VL(X - 8, Y, Y + (StY0 - StY1) Div NSTEP, Rmp(H_SILVER, 3));
  End;
  RectF(StX0 - 8, StY0, SCRW - 1, SCRH - 1, Rmp(H_SILVER, 3));
  { tapis rouge sur les marches }
  For K := 0 To NSTEP - 1 Do
  Begin
    X := StX0 + (StX1 - StX0) * K Div NSTEP;
    Y := StY0 + (StY1 - StY0) * K Div NSTEP;
    RectF(X - 4, Y, X + 14, Y + (StY0 - StY1) Div NSTEP - 1, Rmp(H_RED, 4));
    HL(X - 4, X + 14, Y, Rmp(H_RED, 6));
  End;
  { plate-forme, colonne et vasque (coupe) }
  RectF(StX1 - 4, StY1 - 4, SCRW - 1, StY1, Rmp(H_SILVER, 6));
  RectF(VasX - 6, VasY + 2, VasX + 6, StY1 - 4, Rmp(H_GOLD, 3));
  RectF(VasX - 6, VasY + 2, VasX - 4, StY1 - 4, Rmp(H_GOLD, 5));
  RectF(VasX - 12, StY1 - 8, VasX + 12, StY1 - 4, Rmp(H_GOLD, 4));
  For Y := 0 To 12 Do HL(VasX - 22 + Y * Y Div 10, VasX + 22 - Y * Y Div 10, VasY - 10 + Y, Rmp(H_GOLD, 6 - Y Div 4));
  HL(VasX - 23, VasX + 23, VasY - 11, Rmp(H_GOLD, 7));
  HL(VasX - 22, VasX + 22, VasY - 10, C_OUT);
  { mats des drapeaux le long du fond de l'arene }
  For K := 0 To NCerFlags - 1 Do
  Begin
    X := 24 + K * 40;
    RectF(X, 200, X + 1, 262, Rmp(H_SILVER, 6));
  End;
  FbToBg;
End;

Procedure CeremInit;
Var K, C : LongInt;
Begin
  CerLit := 0; CerNight := 0; CerT0 := 0;
  NCerFlags := 10;
  For K := 0 To 9 Do
  Begin
    If (InComp <> 0) And (K < NComp) Then C := CmCtry[K] Else C := (K * 7 + 3) Mod NCTRY;
    CerFlags[K] := C;
  End;
  For K := 0 To NDOVE - 1 Do
  Begin
    DvX[K] := (VasX - 60 + VRnd(120)) * 16; DvY[K] := (VasY + 10 + VRnd(30)) * 16; DvV[K] := 10 + VRnd(14);
  End;
  FwClear;
  MakeStadiumBg(0);
  BgKind := 2; EvBgK := 0;
  MusicStop;
  PlayMusic(MU_CEREM, 0);
End;

Procedure CeremEnd;
Begin
  FwClear;
  MusicStop;
  BgKind := 0;
End;

{ position du porteur du flambeau au temps T }
Procedure TorchPos(T : LongInt; Var X, Y, Climb : LongInt);
Var K : LongInt;
Begin
  Climb := 0;
  If T < 250 Then
  Begin
    X := -20; Y := 350;
  End
  Else If T < 400 Then
  Begin
    X := -20 + (StX0 + 20) * (T - 250) Div 150; Y := 350;
  End
  Else If T < 520 Then
  Begin
    K := (T - 400) * NSTEP * 16 Div 120;
    X := StX0 + 4 + (StX1 - StX0) * K Div (NSTEP * 16);
    Y := StY0 + (StY1 - StY0) * (K Div 16) Div NSTEP;
    Climb := 1;
  End
  Else
  Begin
    X := StX1 + 4; Y := StY1;
    Climb := 2;
  End;
End;

Procedure WalkPose(Ph, Run : LongInt);
Var A : LongInt;
Begin
  A := ISin(Ph) * (90 + Run * 60) Div 1024;
  QThigh[0] := A; QThigh[1] := -A;
  QShin[0] := A - 30 - Run * 40 * Ord(A < 0); QShin[1] := -A - 30 - Run * 40 * Ord(A > 0);
  QUarm[0] := -A Div 2; QUarm[1] := A Div 2;
  QFarm[0] := -A Div 2 + 60 + Run * 120; QFarm[1] := A Div 2 + 60 + Run * 120;
  QTorso := 10 + Run * 50;
End;

{ une flamme (vasque ou flambeau) }
Procedure Flame(X, Y, S : LongInt);
Var K, A, Fx, Fy, R : LongInt;
Begin
  For K := 0 To 14 Do
  Begin
    A := (Frm * 3 + K * 37) Mod 40;
    Fx := X + ISin(K * 160 + Frm * 20) * S Div 4096 * (40 - A) Div 40;
    Fy := Y - A * S Div 40;
    R := MaxI(1, S * (40 - A) Div 220);
    Disc(Fx, Fy, R, P_FLAME + MinI(5, A Div 7));
  End;
  Disc(X, Y - S Div 10, MaxI(1, S Div 9), P_FLAME);
End;

Procedure DrawDove(X, Y, Ph : LongInt);
Var W : LongInt;
Begin
  W := ISin(Ph) Div 256;
  Ellipse(X, Y, 3, 1, C_WHITE);
  PSet(X + 3, Y - 1, C_WHITE);
  LineC(X - 1, Y, X - 5, Y - 2 - W, C_WHITE);
  LineC(X + 1, Y, X + 3, Y - 3 - W, P_SNOW + 12);
End;

Procedure CeremStep;
Var K : LongInt;
Begin
  If (ModeT = 520) And (CerLit = 0) Then
  Begin
    CerLit := 1;
    PlaySnd(SN_CHEER);
  End;
  If CerLit <> 0 Then
  Begin
    If (ModeT Mod 18 = 0) Then FwBurst(60 + VRnd(SCRW - 120), 30 + VRnd(80), VRnd(8), 30 + VRnd(20));
    For K := 0 To NDOVE - 1 Do
      If ModeT > 530 + K * 4 Then
      Begin
        DvY[K] := DvY[K] - DvV[K];
        DvX[K] := DvX[K] - DvV[K] Div 2 - (K Mod 3) * 4;
      End;
  End;
  FwStep;
  If (ModeT > 1100) And (InComp <> 0) And (ShowRet = 0) And (AutoAll = 0) Then FlowNext;
End;

Procedure CeremDraw;
Var K, D, X, Y, Cl, G, N, Ph : LongInt;
Begin
  If BgKind <> 2 Then
  Begin
    MakeStadiumBg(CerNight);
    BgKind := 2; EvBgK := 0;
  End;
  BgToFb;
  ClipAll;
  { drapeaux qui flottent }
  For K := 0 To NCerFlags - 1 Do DrawFlag(CerFlags[K], 26 + K * 40, 201, 26, 17, 3, Frm * 50 + K * 200);
  { defile des delegations : porte-drapeau puis athletes }
  For D := 0 To 7 Do
  Begin
    G := ModeT * 3 - D * 110;
    If (G < -60) Or (G > SCRW + 400) Then Continue;
    If (InComp <> 0) And (D < NComp) Then N := CmCtry[D] Else N := (D * 7 + 3) Mod NCTRY;
    For K := 0 To 3 Do
    Begin
      X := G - K * 18; Y := 318 - (K And 1) * 4;
      If (X < -20) Or (X > 440) Then Continue;
      PoseReset;
      QX := X; QY := Y; QSc := 150; QDir := 1; QS1 := CSuit1[N]; QS2 := CSuit2[N]; QHelmH := CSuit2[N]; QHelm := 2;
      QGog := 0;
      WalkPose(ModeT * 40 + K * 300, 0);
      If K = 0 Then
      Begin
        QUarm[0] := -200; QFarm[0] := -420;
        DrawSide;
        VL(JHx[0], JHy[0] - 26, JHy[0] + 2, Rmp(H_BROWN, 5));
        DrawFlag(N, JHx[0] + 1, JHy[0] - 26, 18, 12, 2, Frm * 60 + D * 99);
      End
      Else DrawSide;
    End;
  End;
  { porteur du flambeau }
  TorchPos(ModeT, X, Y, Cl);
  If (X > -15) And (CerLit = 0) Or (Cl = 2) Then
  Begin
    PoseReset;
    QX := X; QY := Y - 21 * 170 Div 256; QSc := 170; QDir := 1; QS1 := H_SILVER; QS2 := H_RED; QHelm := 0; QGog := 0;
    QHair := C_HAIRK;
    If Cl = 2 Then
    Begin
      QThigh[0] := 0; QThigh[1] := 0; QShin[0] := 0; QShin[1] := 0; QTorso := 0;
      QUarm[0] := -350; QFarm[0] := -480; QUarm[1] := 20; QFarm[1] := 60;
    End
    Else WalkPose(ModeT * 70, 1);
    If Cl = 0 Then QUarm[0] := -260;
    If Cl = 0 Then QFarm[0] := -420;
    DrawSide;
    VL(JHx[0] + 1, JHy[0] - 8, JHy[0] + 1, Rmp(H_GOLD, 5));
    If CerLit = 0 Then Flame(JHx[0] + 1, JHy[0] - 8, 16);
  End;
  { vasque allumee : grande flamme }
  If CerLit <> 0 Then
  Begin
    K := MinI(60, (ModeT - 520) * 2 + 10);
    Flame(VasX, VasY - 10, K);
    Flame(VasX - 9, VasY - 10, K * 2 Div 3);
    Flame(VasX + 9, VasY - 10, K * 2 Div 3);
    For K := 0 To NDOVE - 1 Do
      If ModeT > 530 + K * 4 Then DrawDove(DvX[K] Div 16, DvY[K] Div 16, Frm * 160 + K * 300);
  End;
  FwDraw;
  { titres }
  If ModeT < 250 Then Ph := 0 Else If ModeT < 520 Then Ph := 1 Else Ph := 2;
  RectDark(0, 0, SCRW - 1, 22);
  Case Ph Of
    0 : TTextCS(SCRW Div 2, 3, 'C'#130'r'#130'monie d''ouverture : d'#130'fil'#130' des d'#130'l'#130'gations', C_WHITE);
    1 : TTextCS(SCRW Div 2, 3, 'Le flambeau entre dans le stade...', C_YEL);
  Else
    TTextCS(SCRW Div 2, 3, 'La vasque est allum'#130'e : les Jeux d''hiver sont ouverts !', Rmp(H_GOLD, 7));
  End;
  TSmall(SCRW - 150, 386, 'Entr'#130'e : continuer', C_WHITE);
End;

{ ---- cloture : nuit, feux d'artifice, la flamme s'eteint ---- }

Procedure CloseInit;
Begin
  CerNight := 1; CerLit := 1;
  NCerFlags := 10;
  FwClear;
  MakeStadiumBg(1);
  BgKind := 2; EvBgK := 0;
  MusicStop;
  PlayMusic(MU_CLOSE, 0);
  MedalOrder;
End;

Procedure CloseStep;
Begin
  If (ModeT Mod 9 = 0) Then FwBurst(40 + VRnd(SCRW - 80), 20 + VRnd(100), VRnd(8), 36 + VRnd(20));
  If (ModeT Mod 50 = 25) Then PlaySnd(SN_THUMP);
  FwStep;
End;

Procedure CloseDraw;
Var K, S, C : LongInt;
Begin
  If BgKind <> 2 Then
  Begin
    MakeStadiumBg(1);
    BgKind := 2; EvBgK := 0;
  End;
  BgToFb;
  ClipAll;
  For K := 0 To NCerFlags - 1 Do DrawFlag(CerFlags[K], 26 + K * 40, 201, 26, 17, 3, Frm * 50 + K * 200);
  { la flamme baisse puis s'eteint }
  S := 60 - ModeT Div 6;
  If S > 4 Then
  Begin
    Flame(VasX, VasY - 10, S);
    Flame(VasX - 9, VasY - 10, S * 2 Div 3);
    Flame(VasX + 9, VasY - 10, S * 2 Div 3);
  End
  Else
    For K := 0 To 5 Do Disc(VasX + ISin(Frm * 10 + K * 100) Div 300, VasY - 14 - ((Frm + K * 9) Mod 40), 2 + K Div 2, P_SNOW + 6);
  FwDraw;
  RectDark(0, 0, SCRW - 1, 22);
  TTextCS(SCRW Div 2, 3, 'C'#130'r'#130'monie de cl'#147'ture', C_WHITE);
  PanelUp(120, 262, 512, 380);
  TTextC(316, 270, 'Merci et au revoir !', C_TITLE);
  TTextC(316, 288, 'Rendez-vous aux prochains Jeux d''hiver', C_TEXT);
  If MtN > 0 Then
  Begin
    C := MtOrd[0];
    DrawFlag(C, 140, 318, 48, 32, 0, 0);
    TText(200, 314, 'Premier pays au tableau :', C_TEXT);
    TBold(200, 332, CName[C] + ' (' + CCode[C] + ')', C_TITLE);
    Medal(452, 344, 7, 0); TText(462, 336, IStr(MedG[C]), C_TEXT);
    Medal(486, 344, 7, 1); TText(496, 336, IStr(MedS[C]), C_TEXT);
  End
  Else TTextC(316, 330, 'Aucune m'#130'daille n''a '#130't'#130' remise.', C_DGRAY);
  TSmall(SCRW - 150, 386, 'Entr'#130'e : continuer', C_WHITE);
End;

{ ==================================================================== }
{ Ecrans : presentation d'une epreuve, resultat, classement, podium,    }
{ tableau des medailles, records du monde                               }
{ ==================================================================== }

Procedure DrawIntro;
Var K, Y, N : LongInt; S : String;
Begin
  EvDraw;
  ClipAll;
  DlgBox(56, 36, SCRW - 57, 352, EvName[CurE]);
  Picto(CurE, 70, 64, 48);
  If CmpMode = M_TRAIN Then S := 'Entra'#140'nement'
  Else S := #144'preuve ' + IStr(EvPos + 1) + ' sur ' + IStr(EvCount);
  TBold(128, 64, S, C_TITLE);
  TSmall(128, 84, 'Record du monde : ' + ValStr(CurE, RecVal[CurE]), C_TEXT);
  TSmall(128, 96, RecName[CurE] + ' (' + CName[RecCtry[CurE]] + '), ' + DateStr(RecDate[CurE]), C_DGRAY);
  DrawFlag(RecCtry[CurE], SCRW - 110, 66, 36, 24, 0, 0);
  PanelIn(66, 118, SCRW - 67, 216, C_WHITE);
  TText(74, 122, 'Commandes', C_TITLE);
  For K := 0 To 4 Do TSmall(74, 142 + K * 14, EvHelp(CurE, K), C_TEXT);
  TText(70, 224, 'Concurrents :', C_TITLE);
  N := 0;
  For K := 0 To NComp - 1 Do
  Begin
    If N >= 12 Then Break;
    Y := 244 + (N Mod 6) * 14;
    DrawFlag(CmCtry[K], 72 + (N Div 6) * 250, Y + 1, 14, 9, 0, 0);
    If CmHum[K] <> 0 Then S := CmName[K] + ' (joueur)' Else S := CmName[K];
    TSmall(92 + (N Div 6) * 250, Y + 2, CCode[CmCtry[K]] + ' ' + S, C_TEXT);
    Inc(N);
  End;
  If NComp > 12 Then TSmall(330, 330, '... et ' + IStr(NComp - 12) + ' autres', C_DGRAY);
  Button(SCRW - 330, 318, SCRW - 206, 342, 'D'#130'part', True, False);
  Button(SCRW - 196, 318, SCRW - 72, 342, 'D'#130'mo (D)', False, False);
End;

Procedure DrawResultBox;
Var C, X1, Y1, X2, Y2 : LongInt; S : String;
Begin
  C := CurC;
  If (C < 0) Or (C >= NComp) Then Exit;
  X1 := 150; Y1 := 92; X2 := SCRW - 151; Y2 := 262;
  DlgBox(X1, Y1, X2, Y2, 'R'#130'sultat');
  DrawFlag(CmCtry[C], X1 + 16, Y1 + 32, 48, 32, 0, 0);
  TBold(X1 + 76, Y1 + 30, CmName[C], C_TITLE);
  TText(X1 + 76, Y1 + 48, CName[CmCtry[C]] + ' (' + CCode[CmCtry[C]] + ')', C_TEXT);
  If EvOk <> 0 Then
  Begin
    Lcd(X1 + 16, Y1 + 76, X2 - 16, Y1 + 104, ValStr(CurE, EvVal));
    If ResRank > 0 Then S := 'Rang provisoire : ' + IStr(ResRank) + ' sur ' + IStr(NRank) Else S := '';
    TText(X1 + 16, Y1 + 112, S, C_TEXT);
  End
  Else
  Begin
    Lcd(X1 + 16, Y1 + 76, X2 - 16, Y1 + 104, 'NON CLASSE');
    TText(X1 + 16, Y1 + 112, 'Abandon, chute ou disqualification.', C_RED);
  End;
  If ResRec <> 0 Then
  Begin
    If (Frm Div 6) Mod 2 = 0 Then TBold(X1 + 16, Y1 + 132, 'NOUVEAU RECORD DU MONDE !', C_RED)
    Else TBold(X1 + 16, Y1 + 132, 'NOUVEAU RECORD DU MONDE !', Rmp(H_GOLD, 3));
  End
  Else TSmall(X1 + 16, Y1 + 136, 'Record : ' + ValStr(CurE, RecVal[CurE]) + '  ' + RecName[CurE], C_DGRAY);
  TSmall(X2 - 130, Y2 - 14, 'Entr'#130'e : suite', C_DGRAY);
End;

{ classement de l'epreuve StandE }
Procedure DrawStandings;
Var K, C, Y, E : LongInt; S : String;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  E := StandE;
  RankEvent(E);
  DlgBox(30, 10, SCRW - 31, SCRH - 11, 'Classement : ' + EvName[E]);
  Picto(E, 42, 38, 30);
  TText(80, 40, 'Rang  Pays  Athl'#138'te', C_DGRAY);
  TText(440, 40, 'R'#130'sultat', C_DGRAY);
  PanelIn(40, 58, SCRW - 41, 356, C_WHITE);
  For K := 0 To MinI(NRank - 1, 15) Do
  Begin
    C := Rank[K];
    Y := 62 + K * 18;
    If CmHum[C] <> 0 Then RectF(42, Y - 1, SCRW - 43, Y + 16, Rmp(H_CYAN, 7));
    If (K < 3) And (ResOk[E * MAXC + C] <> 0) And (CmpMode <> M_TRAIN) Then Medal(62, Y + 9, 5, K)
    Else TText(52, Y, IStr(K + 1), C_TEXT);
    TText(80, Y, IStr(K + 1) + '.', C_TEXT);
    DrawFlag(CmCtry[C], 108, Y + 2, 20, 13, 0, 0);
    TText(134, Y, CCode[CmCtry[C]], C_TEXT);
    S := CmName[C];
    If CmHum[C] <> 0 Then S := S + ' *';
    TText(174, Y, S, C_TEXT);
    If ResOk[E * MAXC + C] <> 0 Then
    Begin
      TText(440, Y, ValStr(E, Res[E * MAXC + C]), C_TEXT);
      If (E = E_JUMP) Or (E = E_NC) Then TSmall(330, Y + 4, Dec1(ResX[E * MAXC + C]) + ' m', C_DGRAY);
      If E = E_BIATH Then TSmall(330, Y + 4, IStr(ResX[E * MAXC + C]) + ' p'#130'n.', C_DGRAY);
      If E = E_FIG Then TSmall(330, Y + 4, Dec1(ResX[E * MAXC + C]) + ' + ' + Dec1(ResY[E * MAXC + C]), C_DGRAY);
      If (E = E_CURL) And (ResX[E * MAXC + C] > 0) And (ResX[E * MAXC + C] <= NCTRY) Then
        TSmall(330, Y + 4, 'contre ' + CCode[ResX[E * MAXC + C] - 1], C_DGRAY);
      If E = E_SNOW Then TSmall(330, Y + 4, Dec1(ResX[E * MAXC + C]) + ' / ' + Dec1(ResY[E * MAXC + C]), C_DGRAY);
    End
    Else TText(440, Y, 'non class'#130, C_RED);
  End;
  If NRank = 0 Then TTextC(SCRW Div 2, 180, 'Aucun r'#130'sultat pour l''instant.', C_DGRAY);
  If RecNew[E] <> 0 Then TBold(48, 362, 'Record du monde battu : ' + RecName[E] + ' !', C_RED)
  Else TSmall(48, 366, 'Record du monde : ' + ValStr(E, RecVal[E]) + ' (' + RecName[E] + ')', C_DGRAY);
  TSmall(SCRW - 170, 366, 'Entr'#130'e : suite', C_DGRAY);
End;

{ ---- podium ---- }

Procedure MakePodiumBg;
Var X, Y, K : LongInt;
Begin
  SetSky($2860C8, $C8E0F8);
  SetFar($4868B0, $D8E4F4);
  ApplyPal;
  ClipAll;
  VGrad(0, 0, SCRW - 1, 120, P_SKY, P_SKY + 31);
  Cloud(120, 40, 100, 7); Cloud(500, 60, 120, 8);
  Mountains(0, SCRW - 1, 120, 80, 81, 0, 1);
  Mountains(0, SCRW - 1, 130, 50, 85, 0, 0);
  Crowd(0, 132, SCRW - 1, 214, 3, 23);
  For K := 0 To 6 Do AdBoard(K * 92, 216, K * 92 + 90, 226, K + 4);
  For Y := 227 To SCRH - 1 Do HL(0, SCRW - 1, Y, P_SNOW + 10 + (Y - 227) * 5 Div 170);
  For K := 0 To 40 Do
  Begin
    X := Hash(K, 3, 5) Mod SCRW; Y := 240 + Hash(K, 4, 5) Mod 70;
    HL(X, X + 6, Y, P_SNOW + 9);
  End;
  { trois mats (le plus haut au milieu) }
  For K := 0 To 2 Do
  Begin
    X := 216 + K * 100;
    If K = 1 Then Y := 40 Else Y := 64;
    RectF(X, Y, X + 2, 226, Rmp(H_SILVER, 6));
    PSet(X + 1, Y - 1, Rmp(H_GOLD, 6));
    Disc(X + 1, Y - 2, 2, Rmp(H_GOLD, 6));
  End;
  { podium : 2e a gauche, 1er au centre, 3e a droite }
  RectF(196, 300, 286, 360, Rmp(H_SILVER, 5)); RectF(286, 270, 376, 360, Rmp(H_SILVER, 6));
  RectF(376, 316, 466, 360, Rmp(H_SILVER, 4));
  HL(196, 286, 300, C_WHITE); HL(286, 376, 270, C_WHITE); HL(376, 466, 316, C_WHITE);
  VL(196, 300, 360, C_WHITE); VL(466, 316, 360, Rmp(H_SILVER, 2));
  TBig(232, 314, '2', 2, Rmp(H_SILVER, 7), Rmp(H_SILVER, 3), C_OUT);
  TBig(322, 290, '1', 2, Rmp(H_GOLD, 7), Rmp(H_GOLD, 3), C_OUT);
  TBig(412, 326, '3', 2, C_BRONZ2, C_BRONZ, C_OUT);
  RectF(180, 360, 482, 366, Rmp(H_GRAY, 2));
  FbToBg;
  BgKind := 3; EvBgK := 0;
End;

Procedure PodiumStep;
Begin
  Inc(PodT);
  If (PodT Mod 30 = 0) And (PodT < 250) Then FwBurst(80 + VRnd(470), 30 + VRnd(60), VRnd(8), 24);
  FwStep;
End;

Procedure PodiumDraw;
Var K, C, X, Y, Fy, Top, Px, Kk : LongInt;
Begin
  If BgKind <> 3 Then MakePodiumBg;
  BgToFb;
  ClipAll;
  RankEvent(CurE);
  { drapeaux qui montent pendant l'hymne }
  For K := 0 To 2 Do
  Begin
    If K >= NRank Then Continue;
    Case K Of
      0 : Begin Px := 316; Top := 42; End;
      1 : Begin Px := 216; Top := 66; End;
    Else
      Begin Px := 416; Top := 66; End;
    End;
    C := Rank[K];
    Fy := 200 - (200 - Top) * MinI(PodT, 200) Div 200;
    DrawFlag(CmCtry[C], Px + 3, Fy, 36, 24, 3, Frm * 50 + K * 300);
  End;
  { athletes sur le podium }
  For K := 0 To 2 Do
  Begin
    If K >= NRank Then Continue;
    C := Rank[K];
    Case K Of
      0 : Begin X := 331; Y := 270; End;
      1 : Begin X := 241; Y := 300; End;
    Else
      Begin X := 421; Y := 316; End;
    End;
    PoseReset;
    QSc := 330; QX := X; QY := Y - 22 * 330 Div 256; QBack := 0; QHelm := 0; QGog := 0;
    QS1 := CSuit1[CmCtry[C]]; QS2 := CSuit2[CmCtry[C]];
    If (Hash(C, 5, 1) And 1) = 0 Then QHair := C_HAIRB Else QHair := C_HAIRK;
    QThigh[0] := 20; QThigh[1] := 20; QShin[0] := 0; QShin[1] := 0; QTorso := 0;
    Kk := ISin(Frm * 30 + K * 200) Div 20;
    If K = 0 Then
    Begin
      QUarm[0] := 420 + Kk; QFarm[0] := 470 + Kk; QUarm[1] := 420 - Kk; QFarm[1] := 470 - Kk;
    End
    Else
    Begin
      QUarm[0] := 300 + Kk; QFarm[0] := 420; QUarm[1] := 40; QFarm[1] := 30;
    End;
    DrawFront;
    { medaille au cou }
    LineC(FrNx - 4, FrNy + 1, FrNx, FrNy + 9, Rmp(H_BLUE, 5));
    LineC(FrNx + 4, FrNy + 1, FrNx, FrNy + 9, Rmp(H_RED, 5));
    If ResOk[CurE * MAXC + C] <> 0 Then Medal(FrNx, FrNy + 12, 4, K);
  End;
  FwDraw;
  { flashs des photographes }
  For K := 0 To 3 Do
    If (Hash(Frm Div 3, K, 9) And 15) = 0 Then
    Begin
      X := Hash(Frm, K, 3) Mod SCRW; Y := 140 + Hash(Frm, K, 4) Mod 70;
      Disc(X, Y, 2, C_WHITE); PSet(X - 4, Y, C_WHITE); PSet(X + 4, Y, C_WHITE);
    End;
  { bandeau du bas }
  RectF(0, 368, SCRW - 1, SCRH - 1, C_GRAY);
  Bevel(0, 368, SCRW - 1, SCRH - 1, C_WHITE, C_DGRAY);
  For K := 0 To MinI(2, NRank - 1) Do
  Begin
    C := Rank[K];
    X := 8 + K * 208;
    Medal(X + 10, 386, 7, K);
    DrawFlag(CmCtry[C], X + 24, 376, 24, 16, 0, 0);
    TSmall(X + 54, 374, Copy(CmName[C], 1, 12) + ' ' + CCode[CmCtry[C]], C_TEXT);
    If ResOk[CurE * MAXC + C] <> 0 Then TSmall(X + 54, 386, ValStr(CurE, Res[CurE * MAXC + C]), C_DGRAY);
  End;
  RectDark(0, 0, SCRW - 1, 20);
  TTextCS(SCRW Div 2, 2, 'Podium : ' + EvName[CurE], C_WHITE);
End;

{ ---- tableau des medailles ---- }
Procedure DrawMedals;
Var K, C, Y, T : LongInt;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  MedalOrder;
  DlgBox(40, 10, SCRW - 41, SCRH - 11, 'Tableau des m'#130'dailles');
  TText(56, 40, 'Rang  Pays', C_DGRAY);
  Medal(392, 50, 7, 0); Medal(452, 50, 7, 1); Medal(512, 50, 7, 2);
  TText(552, 40, 'Total', C_DGRAY);
  PanelIn(48, 62, SCRW - 49, 352, C_WHITE);
  For K := 0 To MinI(MtN - 1, 14) Do
  Begin
    C := MtOrd[K];
    Y := 66 + K * 19;
    If (K And 1) = 0 Then RectF(50, Y - 1, SCRW - 51, Y + 16, C_LGRAY);
    TText(60, Y, IStr(K + 1) + '.', C_TEXT);
    DrawFlag(C, 92, Y + 1, 24, 15, 0, 0);
    TText(124, Y, CCode[C] + '  ' + CName[C], C_TEXT);
    TTextC(392, Y, IStr(MedG[C]), C_TEXT);
    TTextC(452, Y, IStr(MedS[C]), C_TEXT);
    TTextC(512, Y, IStr(MedB[C]), C_TEXT);
    T := MedG[C] + MedS[C] + MedB[C];
    TTextC(570, Y, IStr(T), C_TITLE);
  End;
  If MtN = 0 Then TTextC(SCRW Div 2, 180, 'Aucune m'#130'daille n''a encore '#130't'#130' remise.', C_DGRAY);
  TSmall(56, 362, 'Class'#130' par m'#130'dailles d''or, puis d''argent, puis de bronze.', C_DGRAY);
  TSmall(SCRW - 170, 376, 'Entr'#130'e : suite', C_DGRAY);
End;

{ ---- records du monde ---- }
Procedure DrawRecords;
Var K, Y, X : LongInt;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  DlgBox(20, 10, SCRW - 21, SCRH - 11, 'Records du monde');
  { frise a damier rouge, blanc, bleu }
  For X := 0 To 71 Do
  Begin
    If (X And 1) = 0 Then RectF(32 + X * 8, 34, 39 + X * 8, 39, Rmp(H_RED, 4)) Else RectF(32 + X * 8, 34, 39 + X * 8, 39, C_WHITE);
  End;
  RectF(32, 40, 607, 42, Rmp(H_NAVY, 5));
  TText(36, 48, #144'preuve', C_DGRAY);
  TText(282, 48, 'D'#130'tenteur', C_DGRAY);
  TText(472, 48, 'Performance', C_DGRAY);
  PanelIn(28, 66, SCRW - 29, 338, C_WHITE);
  For K := 0 To NEV - 1 Do
  Begin
    Y := 69 + K * 22;
    If (K And 1) = 0 Then RectF(30, Y - 1, SCRW - 31, Y + 20, C_LGRAY);
    Picto(K, 34, Y, 19);
    TText(60, Y + 1, EvName[K], C_TEXT);
    DrawFlag(RecCtry[K], 282, Y + 3, 20, 14, 0, 0);
    TText(308, Y - 2, RecName[K], C_TEXT);
    TSmall(308, Y + 12, CCode[RecCtry[K]] + '  ' + DateStr(RecDate[K]), C_DGRAY);
    TTextR(SCRW - 40, Y + 1, ValStr(K, RecVal[K]), C_TITLE);
    If (RecNew[K] <> 0) And ((Frm Div 8) Mod 2 = 0) Then TSmall(440, Y + 12, 'NOUVEAU !', C_RED);
  End;
  Button(36, 346, 236, 372, 'Effacer les records (E)', False, False);
  Button(SCRW - 150, 346, SCRW - 36, 372, 'OK', True, False);
  TSmall(250, 356, 'Enregistr'#130's dans WINTER.INI', C_DGRAY);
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
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  VK_ALT = $0B; VK_ALTGRAF = $0C; VK_F10 = $29;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CWant = SCRW; CHWant = SCRH;
  { commandes des menus }
  CM_NEW = 101; CM_TRAIN = 102; CM_NEXT = 103; CM_ABORT = 104; CM_QUIT = 105; CM_CEREM = 106; CM_TITLE = 107;
  CM_MEDALS = 201; CM_RECORDS = 202; CM_STAND = 203; CM_PAUSE = 204;
  CM_SOUND = 301; CM_MUSIC = 302; CM_DEMO = 303; CM_D0 = 304; CM_D1 = 305; CM_D2 = 306; CM_PADUSE = 307;
  CM_PADVIB = 308; CM_PADINFO = 309; CM_RESETREC = 310;
  CM_EVENTS = 401; CM_KEYS = 402; CM_ABOUT = 403; CM_RULES = 404;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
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
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Hab, Hmq, Frame, Client, CW, CH, Hps : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs, NeedDraw, FpsN, FpsT, Fps : LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;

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
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0); SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_D0, Diff = 0); SetMark(CM_D1, Diff = 1); SetMark(CM_D2, Diff = 2);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0); SetMark(CM_PAUSE, Paused <> 0);
End;

{ titre de la fenetre : rappelle le mode Demonstration (demande 313) }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If AutoAll <> 0 Then Dummy := WinSetWindowText(Frame, Z2(GameName + ' - D'#130'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z2(GameName));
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

Procedure MSubBegin;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MWd(0); MWd(0); MWd(0);
End;

Procedure MSubEnd;
Var H : LongInt;
Begin
  Dec(MDepth);
  H := MStk[MDepth];
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
End;

Procedure MAdd(Style_, Attr, Id : LongInt; S : String);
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
  MAdd(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var Dis : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MSubBegin;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 1001, '~Partie');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_NEW, '~Nouvelle comp'#130'tition...' + #9 + 'Ctrl+N');
  MAdd(MIS_TEXT, 0, CM_TRAIN, '~Entra'#140'nement...');
  MAdd(MIS_TEXT, 0, CM_CEREM, '~C'#130'r'#130'monie d''ouverture');
  MAdd(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration');
  MSep;
  MAdd(MIS_TEXT, 0, CM_NEXT, #144'preuve ~suivante' + #9 + 'Entr'#130'e');
  MAdd(MIS_TEXT, 0, CM_PAUSE, '~Pause' + #9 + 'P');
  MAdd(MIS_TEXT, 0, CM_ABORT, '~Abandonner l'''#130'preuve' + #9 + #144'chap');
  MAdd(MIS_TEXT, 0, CM_TITLE, #144'cran ~titre');
  MSep;
  MAdd(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Affichage');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_MEDALS, '~Tableau des m'#130'dailles' + #9 + 'F5');
  MAdd(MIS_TEXT, 0, CM_RECORDS, '~Records du monde' + #9 + 'F6');
  MAdd(MIS_TEXT, 0, CM_STAND, '~Classement de l'''#130'preuve' + #9 + 'F7');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 1003, '~Options');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_SOUND, '~Son');
  MAdd(MIS_TEXT, 0, CM_MUSIC, '~Musique');
  MSep;
  MAdd(MIS_TEXT, 0, CM_D0, 'Ordinateur : ~d'#130'butant');
  MAdd(MIS_TEXT, 0, CM_D1, 'Ordinateur : ~confirm'#130);
  MAdd(MIS_TEXT, 0, CM_D2, 'Ordinateur : c~hampion');
  MSep;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MAdd(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MAdd(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations de la manette');
  MAdd(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MSep;
  MAdd(MIS_TEXT, 0, CM_RESETREC, '~Remettre les records '#133' z'#130'ro...');
  MSubEnd;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 0, 1004, 'A~ide');
  MSubBegin;
  MAdd(MIS_TEXT, 0, CM_EVENTS, '~Les '#130'preuves' + #9 + 'F1');
  MAdd(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MAdd(MIS_TEXT, 0, CM_RULES, 'D'#130'roulement de la ~comp'#130'tition');
  MSep;
  MAdd(MIS_TEXT, 0, CM_ABOUT, '~A propos des Jeux d''hiver...');
  MSubEnd;
  MSubEnd;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := NowMs;
  ClearKeys;
End;

Procedure ShowEvents;
Begin
  LClr;
  LAdd('Patinage de vitesse (500 m, 1500 m) : Gauche et Droite en alternance, au rythme de la foul'#130'e ');
  LAdd('(la jauge montre le bon moment). Deux joueurs : Q (ou A) et D pour le joueur du haut.'#13#10);
  LAdd('Saut '#133' ski : Espace pour s'''#130'lancer, Espace au bout de la table, Gauche/Droite pour garder ');
  LAdd('l''assiette en vol, Bas pour le t'#130'l'#130'mark. Distance + notes des juges.'#13#10);
  LAdd('Biathlon : Gauche/Droite en rythme, Bas en descente ; au stand, fl'#138'ches pour viser, Espace pour tirer.'#13#10);
  LAdd('Bobsleigh et luge : Gauche/Droite pour pousser, Espace pour sauter dedans, puis Gauche/Droite pour ');
  LAdd('rester sur la bonne ligne dans les virages.'#13#10);
  LAdd('Patinage artistique : Gauche/Droite tourner, Haut '#130'lan, Espace saut (encore Espace : un tour de plus), ');
  LAdd('Bas r'#130'ception ou pirouette.'#13#10);
  LAdd('Ski acrobatique : en l''air, Gauche salto, Droite vrille, Haut '#130'cart, Bas group'#130' ; '#136'tre droit '#133' la r'#130'ception.'#13#10);
  LAdd('Slalom g'#130'ant : Gauche/Droite tourner, Bas recherche de vitesse, Haut freiner ; passer entre les piquets.'#13#10);
  LAdd('Combin'#130' nordique : un saut puis une course de fond, d'#130'part d'#130'cal'#130' selon les points.'#13#10);
  LAdd('Curling : match de 4 manches de 4 pierres. Haut/Bas viser (balai du capitaine), Gauche/Droite effet, ');
  LAdd('Espace '#130'lan puis Espace l'#131'cher selon la jauge de poids, Espace martel'#130' pour balayer. Seule l'''#130'quipe ');
  LAdd('la plus proche du bouton marque.'#13#10);
  LAdd('Snowboard, half-pipe : Bas pour pomper ; en l''air Gauche/Droite rotation, Haut salto arri'#138're, ');
  LAdd('Espace saisie ; r'#130'ception bien orient'#130'e. Six figures, notes de huit juges.');
  Dummy := LMsgBox('Les '#130'preuves', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl'#138'ches : commandes de l'''#130'preuve ; Espace : action ; Entr'#130'e : continuer ; ');
  LAdd(#144'chap : abandonner l'''#130'preuve ou revenir ; P : pause ; F1 : aide.'#13#10);
  LAdd('F5 : tableau des m'#130'dailles ; F6 : records ; F7 : classement.'#13#10#13#10);
  LAdd('Deuxi'#138'me joueur au patinage de vitesse : Q (ou A) et D.'#13#10#13#10);
  LAdd('Manette (GAMEPAD.DLL) : croix = fl'#138'ches, A = Espace, B = Bas, X = Gauche, Y = Haut, Menu = pause, ');
  LAdd('Vue = Entr'#130'e.'#13#10#13#10);
  LAdd('Souris : clic dans les menus de l'''#130'cran, les boutons et les listes.'#13#10#13#10);
  LAdd('D'#130'monstration (Partie -> D'#130'monstration) : l''ordinateur encha'#140'ne les '#130'preuves ; ');
  LAdd('une touche, un clic ou la manette rend la main (la comp'#130'tition en cours reprend).');
  Dummy := LMsgBox('Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Une comp'#130'tition suit le d'#130'roulement de vrais Jeux d''hiver : c'#130'r'#130'monie d''ouverture, ');
  LAdd('puis les '#130'preuves choisies.'#13#10#13#10);
  LAdd('Chaque joueur tente sa chance '#224' son tour ; les athl'#138'tes de l''ordinateur compl'#138'tent le ');
  LAdd('plateau. Apr'#138's chaque '#130'preuve : classement, podium (or, argent, bronze), hymne du vainqueur.'#13#10#13#10);
  LAdd('Le tableau des m'#130'dailles classe les pays (or, puis argent, puis bronze). Un record du monde battu ');
  LAdd('est enregistr'#130' dans WINTER.INI. La comp'#130'tition se termine par la c'#130'r'#130'monie de cl'#147'ture.'#13#10#13#10);
  LAdd('Entra'#140'nement : une '#130'preuve, sans m'#130'dailles, autant de fois que l''on veut.'#13#10#13#10);
  LAdd('D'#130'monstration : l''ordinateur joue des comp'#130'titions en boucle, sans toucher aux records ');
  LAdd('ni aux statistiques ; la comp'#130'tition du joueur est mise de c'#147't'#130' puis reprise.');
  Dummy := LMsgBox('D'#130'roulement de la comp'#130'tition', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Les jeux d''hiver'#13#10'pour OS2-Zero'#13#10#13#10);
  LAdd('12 '#130'preuves, de 1 '#224' 8 joueurs, 25 pays, c'#130'r'#130'monies, podiums, m'#130'dailles et records.'#13#10#13#10);
  LAdd('Tout est dessin'#130' et synth'#130'tis'#130' par le programme (Pascal, OS2PC).'#13#10);
  LAdd('Records : ' + IniPath);
  Dummy := LMsgBox('A propos des Jeux d''hiver', MB_OK Or MB_INFORMATION);
End;

Procedure PadInfo;
Begin
  LClr;
  If GpMod = 0 Then LAdd('GAMEPAD.DLL n''est pas disponible : le jeu se joue au clavier et '#133' la souris.')
  Else If PadOk = 0 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais aucune manette n''a '#130't'#130' ouverte.')
  Else If PadConn <> 0 Then LAdd('Manette 1 branch'#130'e.')
  Else LAdd('GAMEPAD.DLL est charg'#130'e, mais la manette 1 n''est pas branch'#130'e.');
  Dummy := LMsgBox('Manette', MB_OK Or MB_INFORMATION);
End;


Procedure AskResetRecords;
Begin
  LClr;
  LAdd('Effacer les records du monde enregistr'#130's et remettre les records de d'#130'part ?');
  If LMsgBox('Records du monde', MB_YESNO Or MB_QUERY) = MBID_YES Then
  Begin
    ResetRecords;
    SaveIni;
  End;
End;

{ ==================================================================== }
{ Deroulement : inscription, choix du pays, competition, ecrans         }
{ ==================================================================== }

Const
  RF_MODE = 0; RF_NPL = 1; RF_NCPU = 2; RF_PL = 3; RF_EV = 11; RF_START = 23; RF_CANCEL = 24; NRF = 25;

Procedure GoTitleScreen; Forward;
Procedure StartCompetition; Forward;

Var
  RegF, RegTrain, CtSel, CtTop, CtFor, CtPrev, CtT : LongInt;
  EvList : Array[0..NEV - 1] Of LongInt;
  EvCount, EvPos, InComp, AttN, AttPos, ResT, ShowRet, StandE, PodT, CloseT, LastE : LongInt;
  AttA, AttB : Array[0..15] Of LongInt;
  InResult, ResRank, ResRec, AutoT, Started : LongInt;
  { demande 313 : mode Demonstration (Partie -> Demonstration). DmCycle :
    numero du tour (0 hors demonstration et pour /BENCH) ; DmSaved : l'etat
    du joueur est garde dans DmBuf ; DmIniPend : une option changee pendant
    la demonstration sera ecrite dans WINTER.INI a la fin }
  DmCycle, DmSaved, DmIniPend, DmEvents : LongInt;
  OneEv : LongInt;

{ ---- concurrents ---- }

Function CtryUsed(C, N : LongInt) : Boolean;
Var K : LongInt;
Begin
  CtryUsed := False;
  For K := 0 To N - 1 Do
    If CmCtry[K] = C Then CtryUsed := True;
End;

Procedure BuildCompetitors;
Var K, C, Base, T : LongInt;
Begin
  NComp := 0;
  For K := 0 To NHum - 1 Do
  Begin
    CmName[NComp] := PlName[K]; CmCtry[NComp] := PlCtry[K]; CmHum[NComp] := 1; CmSkill[NComp] := 80;
    CmSeed[NComp] := Hash(K, Length(PlName[K]), Ord(PlName[K][1])); CmMale[NComp] := (K + 1) And 1;
    Inc(NComp);
  End;
  Case Diff Of
    0 : Base := 45;
    1 : Base := 66;
  Else
    Base := 84;
  End;
  For K := 0 To NCpu - 1 Do
  Begin
    If NComp >= MAXC Then Break;
    T := 0;
    Repeat
      C := VRnd(NCTRY);
      Inc(T);
    Until (Not CtryUsed(C, NComp)) Or (T > 60);
    CmCtry[NComp] := C; CmHum[NComp] := 0;
    CmName[NComp] := CAth[C * 3 + VRnd(3)];
    CmSkill[NComp] := Clamp(Base + VRnd(17) - 8 + K Mod 3, 20, 99);
    CmSeed[NComp] := VRnd(100000); CmMale[NComp] := VRnd(2);
    Inc(NComp);
  End;
End;

Procedure ClearResults;
Var K : LongInt;
Begin
  For K := 0 To NEV * MAXC - 1 Do
  Begin
    Res[K] := 0; ResX[K] := 0; ResY[K] := 0; ResOk[K] := 0; ResDone[K] := 0;
  End;
  For K := 0 To NCTRY - 1 Do
  Begin
    MedG[K] := 0; MedS[K] := 0; MedB[K] := 0;
  End;
  For K := 0 To MAXC - 1 Do
  Begin
    CmG[K] := 0; CmS[K] := 0; CmB[K] := 0;
  End;
  For K := 0 To NEV - 1 Do RecNew[K] := 0;
End;

{ ---- ecran d'inscription ---- }

Procedure RegDefaults;
Var K : LongInt;
Begin
  For K := 0 To NEV - 1 Do EvSel[K] := 1;
End;

Function EvCountSel : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NEV - 1 Do N := N + Ord(EvSel[K] <> 0);
  EvCountSel := N;
End;

Procedure RegFixSel;
Var K, F : LongInt;
Begin
  If (CmpMode = M_ONE) Or (CmpMode = M_TRAIN) Then
  Begin
    F := -1;
    For K := 0 To NEV - 1 Do
      If (EvSel[K] <> 0) And (F < 0) Then F := K;
    If F < 0 Then F := 0;
    For K := 0 To NEV - 1 Do EvSel[K] := Ord(K = F);
  End
  Else If CmpMode = M_ALL Then
    For K := 0 To NEV - 1 Do EvSel[K] := 1
  Else If EvCountSel = 0 Then EvSel[0] := 1;
End;

Function RegRowY(F : LongInt) : LongInt;
Begin
  If F < RF_PL Then RegRowY := 58 + F * 20
  Else If F < RF_EV Then RegRowY := 132 + (F - RF_PL) * 20
  Else RegRowY := 58 + (F - RF_EV) * 20;
End;

Procedure DrawReg;
Const ModeS : Array[0..3] Of String[22] = ('Toutes les '#130'preuves', 'Quelques '#130'preuves', 'Une '#130'preuve', 'Entra'#140'nement');
Var K, Y, F, X, C : LongInt; S : String;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  DlgBox(8, 8, SCRW - 9, SCRH - 9, 'Inscription des joueurs');
  { colonne gauche : mode, nombres, joueurs }
  For F := RF_MODE To RF_NCPU Do
  Begin
    Y := RegRowY(F);
    If RegF = F Then RectF(16, Y - 2, 334, Y + 15, C_SEL);
    If RegF = F Then C := C_WHITE Else C := C_TEXT;
    Case F Of
      RF_MODE : Begin TText(20, Y, 'Formule :', C); S := ModeS[CmpMode]; End;
      RF_NPL : Begin TText(20, Y, 'Joueurs :', C); S := IStr(NHum); End;
    Else
      Begin TText(20, Y, 'Adversaires :', C); S := IStr(NCpu) + ' (ordinateur)'; End;
    End;
    PanelIn(130, Y - 2, 330, Y + 15, C_WHITE);
    TText(136, Y, #17' ' + S, C_TEXT);
    TText(318, Y, #16, C_TEXT);
  End;
  TText(20, 116, 'N'#248'  Nom                Pays', C_DGRAY);
  For K := 0 To 7 Do
  Begin
    F := RF_PL + K;
    Y := RegRowY(F);
    If K >= NHum Then C := C_DIM Else C := C_TEXT;
    If RegF = F Then RectF(16, Y - 2, 334, Y + 15, C_SEL);
    If RegF = F Then C := C_WHITE;
    TText(20, Y, IStr(K + 1), C);
    PanelIn(40, Y - 2, 186, Y + 15, C_WHITE);
    If K < NHum Then
    Begin
      S := PlName[K];
      If (RegF = F) And ((Frm Div 8) Mod 2 = 0) Then S := S + '_';
      TText(44, Y, S, C_TEXT);
      DrawFlag(PlCtry[K], 194, Y, 22, 14, 0, 0);
      TText(222, Y, CCode[PlCtry[K]], C);
      TSmall(256, Y + 4, Copy(CName[PlCtry[K]], 1, 11), C);
    End;
  End;
  TSmall(20, 300, 'Nom : tapez au clavier.  Pays : Gauche/Droite, ou Entr'#130'e', C_DGRAY);
  TSmall(20, 310, 'pour la grille des drapeaux.', C_DGRAY);
  { colonne droite : epreuves }
  TText(352, 36, #144'preuves', C_TITLE);
  For K := 0 To NEV - 1 Do
  Begin
    F := RF_EV + K;
    Y := RegRowY(F);
    If RegF = F Then RectF(348, Y - 2, SCRW - 18, Y + 15, C_SEL);
    If RegF = F Then C := C_WHITE Else C := C_TEXT;
    If CmpMode = M_ALL Then C := C_DIM;
    PanelIn(352, Y, 364, Y + 12, C_WHITE);
    If EvSel[K] <> 0 Then
    Begin
      If (CmpMode = M_ONE) Or (CmpMode = M_TRAIN) Then Disc(358, Y + 6, 3, C_TEXT)
      Else
      Begin
        LineC(354, Y + 6, 357, Y + 9, C_TEXT); LineC(357, Y + 9, 362, Y + 2, C_TEXT);
        LineC(354, Y + 7, 357, Y + 10, C_TEXT); LineC(357, Y + 10, 362, Y + 3, C_TEXT);
      End;
    End;
    Picto(K, 370, Y - 2, 16);
    TText(390, Y, EvName[K], C);
  End;
  X := 352;
  Y := 318;
  TSmall(X, Y, IStr(EvCountSel) + ' '#130'preuve(s), ' + IStr(NHum + NCpu) + ' concurrents', C_DGRAY);
  Button(372, 340, 482, 366, 'Commencer', RegF = RF_START, False);
  Button(500, 340, 610, 366, 'Annuler', RegF = RF_CANCEL, False);
  If RegF = RF_START Then RectO(368, 336, 486, 370, C_SEL);
  If RegF = RF_CANCEL Then RectO(496, 336, 614, 370, C_SEL);
End;

{ ---- choix du pays : grille de grands drapeaux ---- }

Procedure DrawCtry;
Var K, R, Cc, X, Y, N : LongInt;
Begin
  If BgKind <> 1 Then MakeTitleBg;
  BgToFb;
  ClipAll;
  DlgBox(8, 8, SCRW - 9, SCRH - 9, 'Choisissez votre pays');
  TBold(20, 32, CCode[CtSel], C_RED);
  TText(64, 32, CName[CtSel] + '  (joueur ' + IStr(CtFor + 1) + ')', C_TEXT);
  PanelIn(16, 52, SCRW - 17, 344, Rmp(H_CYAN, 6));
  SetClip(18, 54, SCRW - 19, 342);
  For R := 0 To 2 Do
    For Cc := 0 To 2 Do
    Begin
      N := (CtTop + R) * 3 + Cc;
      If N >= NCTRY Then Continue;
      X := 36 + Cc * 196; Y := 60 + R * 94;
      If N = CtSel Then
      Begin
        RectF(X - 6, Y - 4, X + 156 + 6, Y + 66, C_OUT);
        RectF(X - 3, Y - 1, X + 156 + 3, Y + 63, Rmp(H_CYAN, 7));
        DrawFlag(N, X, Y + 2, 156, 58, 4, Frm * 40);
      End
      Else
      Begin
        RectDark(X + 3, Y + 3, X + 158, Y + 62);
        DrawFlag(N, X, Y, 156, 58, 0, 0);
      End;
      RectF(X - 16, Y + 68, X + 172, Y + 86, C_OUT);
      TTextC(X + 78, Y + 69, CName[N], Rmp(H_YEL, 6));
    End;
  ClipAll;
  { barre de defilement }
  PanelIn(SCRW - 30, 54, SCRW - 19, 342, C_LGRAY);
  K := (NCTRY + 2) Div 3 - 3;
  If K < 1 Then K := 1;
  RectF(SCRW - 28, 56 + CtTop * 250 Div K, SCRW - 21, 56 + CtTop * 250 Div K + 30, C_GRAY);
  Bevel(SCRW - 28, 56 + CtTop * 250 Div K, SCRW - 21, 56 + CtTop * 250 Div K + 30, C_WHITE, C_DGRAY);
  TSmall(20, 352, 'Fl'#138'ches : choisir    Entr'#130'e : valider    '#144'chap : annuler', C_DGRAY);
  Button(372, 348, 482, 374, 'OK', True, False);
  Button(500, 348, 610, 374, 'Annuler', False, False);
End;

Procedure CtryMove(D : LongInt);
Begin
  CtSel := Clamp(CtSel + D, 0, NCTRY - 1);
  If CtSel Div 3 < CtTop Then CtTop := CtSel Div 3;
  If CtSel Div 3 > CtTop + 2 Then CtTop := CtSel Div 3 - 2;
  PlaySnd(SN_CLICK);
  CtT := 12;
End;

Procedure CtryOk;
Begin
  PlCtry[CtFor] := CtSel;
  Mode := GM_REG;
  MusicStop;
  PlayMusic(MU_HYMN, CtSel);
End;

Procedure RegChange(D : LongInt);
Var K : LongInt;
Begin
  Case RegF Of
    RF_MODE :
      Begin
        CmpMode := (CmpMode + 4 + D) Mod 4;
        RegFixSel;
      End;
    RF_NPL : NHum := Clamp(NHum + D, 1, 8);
    RF_NCPU : NCpu := Clamp(NCpu + D, 0, MAXC - NHum);
  Else
    If (RegF >= RF_PL) And (RegF < RF_PL + 8) Then
    Begin
      K := RegF - RF_PL;
      If K < NHum Then PlCtry[K] := (PlCtry[K] + NCTRY + D) Mod NCTRY;
    End
    Else If (RegF >= RF_EV) And (RegF < RF_EV + NEV) Then
    Begin
      If D <> 0 Then RegF := Clamp(RegF + D, RF_EV, RF_CANCEL);
    End
    Else If RegF >= RF_START Then RegF := Clamp(RegF + D, RF_START, RF_CANCEL);
  End;
  If NCpu > MAXC - NHum Then NCpu := MAXC - NHum;
  PlaySnd(SN_CLICK);
End;

Procedure RegToggle(K : LongInt);
Begin
  If CmpMode = M_ALL Then Exit;
  If (CmpMode = M_ONE) Or (CmpMode = M_TRAIN) Then
  Begin
    FillChar(EvSel, SizeOf(EvSel), 0);
    EvSel[K] := 1;
  End
  Else
  Begin
    EvSel[K] := 1 - EvSel[K];
    If EvCountSel = 0 Then EvSel[K] := 1;
  End;
  PlaySnd(SN_CLICK);
End;

Procedure RegActivate;
Var K : LongInt;
Begin
  If (RegF >= RF_PL) And (RegF < RF_PL + 8) Then
  Begin
    K := RegF - RF_PL;
    If K >= NHum Then Exit;
    CtFor := K; CtSel := PlCtry[K]; CtTop := MaxI(0, MinI(CtSel Div 3 - 1, (NCTRY + 2) Div 3 - 3));
    Mode := GM_CTRY;
  End
  Else If (RegF >= RF_EV) And (RegF < RF_EV + NEV) Then RegToggle(RegF - RF_EV)
  Else If RegF = RF_CANCEL Then GoTitleScreen
  Else If RegF = RF_START Then StartCompetition
  Else RegChange(1);
End;

Procedure RegKey(Vk, Ch : LongInt);
Var K : LongInt;
Begin
  Case Vk Of
    VK_UP :
      Begin
        If RegF = RF_EV Then RegF := RF_NCPU
        Else If RegF > 0 Then Dec(RegF);
        If (RegF >= RF_PL + NHum) And (RegF < RF_EV) Then RegF := RF_PL + NHum - 1;
        Exit;
      End;
    VK_DOWN, VK_TAB :
      Begin
        If RegF < RF_CANCEL Then Inc(RegF);
        If (RegF >= RF_PL + NHum) And (RegF < RF_EV) Then RegF := RF_EV;
        Exit;
      End;
    VK_BACKTAB :
      Begin
        If RegF > 0 Then Dec(RegF);
        Exit;
      End;
    VK_LEFT : Begin RegChange(-1); Exit; End;
    VK_RIGHT : Begin RegChange(1); Exit; End;
    VK_ENTER, VK_NEWLINE : Begin RegActivate; Exit; End;
    VK_ESC : Begin GoTitleScreen; Exit; End;
    VK_BACKSPACE :
      If (RegF >= RF_PL) And (RegF < RF_PL + NHum) Then
      Begin
        K := RegF - RF_PL;
        If Length(PlName[K]) > 0 Then PlName[K] := Copy(PlName[K], 1, Length(PlName[K]) - 1);
        Exit;
      End;
  End;
  If (Ch >= 32) And (Ch < 255) Then
  Begin
    If (RegF >= RF_PL) And (RegF < RF_PL + NHum) Then
    Begin
      K := RegF - RF_PL;
      If Length(PlName[K]) < 14 Then PlName[K] := PlName[K] + Chr(Ch);
    End
    Else If Ch = 32 Then RegActivate;
  End;
End;

Procedure RegClick(X, Y : LongInt);
Var F, K : LongInt;
Begin
  If (Y >= 340) And (Y <= 366) Then
  Begin
    If (X >= 372) And (X <= 482) Then
    Begin
      RegF := RF_START;
      StartCompetition;
    End;
    If (X >= 500) And (X <= 610) Then GoTitleScreen;
    Exit;
  End;
  For F := 0 To NRF - 1 Do
  Begin
    If F >= RF_START Then Break;
    If (Y < RegRowY(F) - 2) Or (Y > RegRowY(F) + 15) Then Continue;
    If (F < RF_EV) And (X >= 16) And (X <= 334) Then
    Begin
      If (F >= RF_PL) And (F - RF_PL >= NHum) Then Exit;
      RegF := F;
      If F < RF_PL Then
      Begin
        If X >= 300 Then RegChange(1) Else If X >= 130 Then RegChange(-1);
      End
      Else If X >= 190 Then RegActivate;
      Exit;
    End;
    If (F >= RF_EV) And (X >= 348) Then
    Begin
      RegF := F;
      RegToggle(F - RF_EV);
      Exit;
    End;
  End;
  K := 0;
End;

{ ---- competition : epreuves successives ---- }

Procedure GmFinishComp;
Var K, P, Won : LongInt;
Begin
  If (GmId < 0) Or (Reported <> 0) Or (FnGmEnd = 0) Then Exit;
  P := 0; Won := 0;
  For K := 0 To NComp - 1 Do
    If CmHum[K] <> 0 Then
    Begin
      P := P + CmG[K] * 300 + CmS[K] * 200 + CmB[K] * 100;
      If CmG[K] + CmS[K] + CmB[K] > 0 Then Won := 1;
    End;
  Dummy := GmCall(FnGmEnd, GmId, P, Won, 0);
  Reported := 1;
End;

{ premiere tentative de l'epreuve courante : CPU calcules, liste des essais }
Procedure PrepareEvent;
Var K, N, Hn : LongInt;
Begin
  CurE := EvList[EvPos];
  VSeed := Seed + CurE * 7919 + EvPos * 31;
  EvBuild(CurE);
  { tentatives : les joueurs humains (et en demonstration le premier) }
  AttN := 0; AttPos := 0;
  Hn := 0;
  For K := 0 To NComp - 1 Do
    If CmHum[K] <> 0 Then Inc(Hn);
  If (CurE = E_SP500) Or (CurE = E_SP1500) Or (CurE = E_CURL) Then
  Begin
    { patinage : courses par paires (joueur contre joueur, sinon contre l'ordinateur) ;
      curling : matchs entre deux equipes, de la meme facon }
    K := 0;
    While K < NComp Do
    Begin
      If CmHum[K] <> 0 Then
      Begin
        AttA[AttN] := K; AttB[AttN] := -1;
        N := K + 1;
        While (N < NComp) And (CmHum[N] = 0) Do Inc(N);
        If (N < NComp) And (CmHum[N] <> 0) Then
        Begin
          AttB[AttN] := N;
          K := N;
        End;
        Inc(AttN);
      End;
      Inc(K);
    End;
    { adversaire de l'ordinateur pour les paires incompletes }
    N := 0;
    For K := 0 To AttN - 1 Do
      If AttB[K] < 0 Then
      Begin
        While (N < NComp) And (CmHum[N] <> 0) Do Inc(N);
        If N < NComp Then
        Begin
          AttB[K] := N;
          Inc(N);
        End;
      End;
  End
  Else
    For K := 0 To NComp - 1 Do
      If CmHum[K] <> 0 Then
      Begin
        AttA[AttN] := K; AttB[AttN] := -1;
        Inc(AttN);
      End;
  If AttN = 0 Then
  Begin
    { demonstration : un concurrent joue sous nos yeux (le premier ; dans le
      mode Demonstration, demande 313, un autre a chaque epreuve, bon ou
      moins bon) }
    K := 0;
    If (DmCycle > 0) And (NComp > 0) Then K := (EvPos * 3 + DmCycle) Mod NComp;
    AttA[0] := K; AttB[0] := -1;
    If ((CurE = E_SP500) Or (CurE = E_SP1500) Or (CurE = E_CURL)) And (NComp > 1) Then AttB[0] := (K + 1) Mod NComp;
    AttN := 1;
  End;
  For K := 0 To NComp - 1 Do ResDone[CurE * MAXC + K] := 0;
End;

{ resultats des athletes de l'ordinateur qui ne jouent pas sous nos yeux }
Procedure SimulateCpu;
Var K, A, P : LongInt; Shown : Boolean;
Begin
  If CurE = E_CURL Then
  Begin
    { curling : matchs entre les equipes de l'ordinateur qui n'ont pas joue sous nos yeux }
    P := -1;
    For K := 0 To NComp - 1 Do
    Begin
      If CmHum[K] <> 0 Then Continue;
      Shown := False;
      For A := 0 To AttN - 1 Do
        If (AttA[A] = K) Or (AttB[A] = K) Then Shown := True;
      If Shown Then Continue;
      If P < 0 Then
      Begin
        P := K;
        Continue;
      End;
      EvSimPair(P, K);
      Res[CurE * MAXC + P] := EvVal; ResX[CurE * MAXC + P] := CmCtry[K] + 1; ResY[CurE * MAXC + P] := EvValY;
      ResOk[CurE * MAXC + P] := EvOk; ResDone[CurE * MAXC + P] := 1;
      Res[CurE * MAXC + K] := EvVal2; ResX[CurE * MAXC + K] := CmCtry[P] + 1; ResY[CurE * MAXC + K] := 0;
      ResOk[CurE * MAXC + K] := EvOk2; ResDone[CurE * MAXC + K] := 1;
      P := -1;
    End;
    If P >= 0 Then
    Begin
      { nombre impair : match contre une equipe d'entrainement }
      EvSim(P);
      Res[CurE * MAXC + P] := EvVal; ResX[CurE * MAXC + P] := EvValX; ResY[CurE * MAXC + P] := EvValY;
      ResOk[CurE * MAXC + P] := EvOk; ResDone[CurE * MAXC + P] := 1;
    End;
    Exit;
  End;
  For K := 0 To NComp - 1 Do
  Begin
    If CmHum[K] <> 0 Then Continue;
    Shown := False;
    For A := 0 To AttN - 1 Do
      If (AttA[A] = K) Or (AttB[A] = K) Then Shown := True;
    If Shown Then Continue;
    EvSim(K);
    Res[CurE * MAXC + K] := EvVal; ResX[CurE * MAXC + K] := EvValX; ResY[CurE * MAXC + K] := EvValY;
    ResOk[CurE * MAXC + K] := EvOk; ResDone[CurE * MAXC + K] := 1;
  End;
End;

Procedure StartAttempt;
Begin
  Demo := 0;
  If (AutoAll <> 0) Or (CmHum[AttA[AttPos]] = 0) Then Demo := 1;
  VSeed := Seed + CurE * 104729 + AttPos * 7 + Frm;
  EvInit(AttA[AttPos], AttB[AttPos]);
  Mode := GM_PLAY; ModeT := 0; InResult := 0; Paused := 0;
  BgKind := 0;
  ClearKeys;
End;

{ enregistre le resultat du concurrent C ; rend 1 si record du monde }
Function StoreResult(C, V, Vx, Vy, Ok : LongInt) : LongInt;
Begin
  StoreResult := 0;
  If (C < 0) Or (C >= NComp) Then Exit;
  Res[CurE * MAXC + C] := V; ResX[CurE * MAXC + C] := Vx; ResY[CurE * MAXC + C] := Vy;
  ResOk[CurE * MAXC + C] := Ok; ResDone[CurE * MAXC + C] := 1;
  If V <= 0 Then Ok := 0;
  ResOk[CurE * MAXC + C] := Ok;
  If (Ok <> 0) And (AutoAll = 0) And Better(CurE, V, RecVal[CurE]) Then
  Begin
    RecVal[CurE] := V; RecName[CurE] := CmName[C]; RecCtry[CurE] := CmCtry[C]; RecNew[CurE] := 1;
    RecDate[CurE] := Today;
    SaveIni;
    StoreResult := 1;
  End;
End;

{ rang provisoire du concurrent C }
Function ProvRank(C : LongInt) : LongInt;
Var K : LongInt;
Begin
  RankEvent(CurE);
  ProvRank := 0;
  For K := 0 To NRank - 1 Do
    If Rank[K] = C Then ProvRank := K + 1;
End;

{ ---- mode Demonstration (demande 313) : etat du joueur ---- }
{ Avant la demonstration, tout ce qui decrit la competition du joueur (et
  ses reglages : nombre de joueurs, formule, epreuves choisies, graine) est
  copie dans DmBuf ; a la fin, tout est remis en place. La demonstration
  ne touche ni aux joueurs inscrits (PlName, PlCtry), ni aux records du
  monde (StoreResult et SaveIni ne font rien tant que AutoAll vaut 1), ni
  a GAMERS.DLL (aucun appel : GmId vaut -1 pendant la demonstration). }
Const
  DMBUFSZ = 8192;
Var
  DmBuf : Array[0..DMBUFSZ - 1] Of Byte;
  DmLen, DmDir : LongInt;

Procedure DmCopy(A, N : LongInt);
Begin
  If DmLen + N > DMBUFSZ Then Exit;
  If DmDir = 0 Then Move(PByte(A)^, DmBuf[DmLen], N) Else Move(DmBuf[DmLen], PByte(A)^, N);
  DmLen := DmLen + N;
End;

{ D = 0 : copie l'etat dans DmBuf ; D = 1 : le remet en place }
Procedure DemoXfer(D : LongInt);
Begin
  DmDir := D; DmLen := 0;
  DmCopy(LongInt(@NHum), 4); DmCopy(LongInt(@NCpu), 4); DmCopy(LongInt(@NComp), 4);
  DmCopy(LongInt(@CmpMode), 4); DmCopy(LongInt(@Seed), 4); DmCopy(LongInt(@EvCount), 4);
  DmCopy(LongInt(@EvPos), 4); DmCopy(LongInt(@InComp), 4); DmCopy(LongInt(@ShowRet), 4);
  DmCopy(LongInt(@StandE), 4); DmCopy(LongInt(@CurE), 4); DmCopy(LongInt(@GmId), 4);
  DmCopy(LongInt(@Reported), 4); DmCopy(LongInt(@Started), 4); DmCopy(LongInt(@Mode), 4);
  DmCopy(LongInt(@RegF), 4); DmCopy(LongInt(@TSel), 4);
  DmCopy(LongInt(@CmName), SizeOf(CmName)); DmCopy(LongInt(@CmCtry), SizeOf(CmCtry));
  DmCopy(LongInt(@CmHum), SizeOf(CmHum)); DmCopy(LongInt(@CmSkill), SizeOf(CmSkill));
  DmCopy(LongInt(@CmSeed), SizeOf(CmSeed)); DmCopy(LongInt(@CmMale), SizeOf(CmMale));
  DmCopy(LongInt(@EvSel), SizeOf(EvSel)); DmCopy(LongInt(@EvList), SizeOf(EvList));
  DmCopy(LongInt(@Res), SizeOf(Res)); DmCopy(LongInt(@ResX), SizeOf(ResX));
  DmCopy(LongInt(@ResY), SizeOf(ResY)); DmCopy(LongInt(@ResOk), SizeOf(ResOk));
  DmCopy(LongInt(@ResDone), SizeOf(ResDone));
  DmCopy(LongInt(@MedG), SizeOf(MedG)); DmCopy(LongInt(@MedS), SizeOf(MedS)); DmCopy(LongInt(@MedB), SizeOf(MedB));
  DmCopy(LongInt(@CmG), SizeOf(CmG)); DmCopy(LongInt(@CmS), SizeOf(CmS)); DmCopy(LongInt(@CmB), SizeOf(CmB));
  DmCopy(LongInt(@RecNew), SizeOf(RecNew));
End;

{ fin de la demonstration : l'etat du joueur revient (sans changer d'ecran) }
Procedure DemoRestoreData;
Begin
  If DmSaved <> 0 Then DemoXfer(1);
  DmSaved := 0; AutoAll := 0; DmCycle := 0;
  Demo := 0; Paused := 0; InResult := 0;
  If InComp <> 0 Then
  Begin
    RankEvent(CurE);
    MedalOrder;
  End;
End;

Procedure GoTitleScreen;
Begin
  If AutoAll <> 0 Then DemoRestoreData;
  Mode := GM_TITLE; ModeT := 0; InComp := 0; AutoAll := 0; Demo := 0;
  BgKind := 0;
  MusicStop;
  PlayMusic(MU_TITLE, 0);
  SetMarks;
End;

Procedure ShowIntro;
Begin
  PrepareEvent;
  Mode := GM_INTRO; ModeT := 0;
  BgKind := 0;
  MusicStop;
  { apercu : la tentative du premier est preparee pour dessiner le decor }
  Demo := 1;
  EvInit(AttA[0], AttB[0]);
  Demo := 0;
End;

Procedure NextEventOrEnd;
Begin
  Inc(EvPos);
  If EvPos >= EvCount Then
  Begin
    If CmpMode = M_TRAIN Then
    Begin
      EvPos := 0;
      ShowIntro;
      Exit;
    End;
    GmFinishComp;
    Mode := GM_MEDALS; ModeT := 0; ShowRet := 1;
    BgKind := 0;
    MusicStop;
    PlaySnd(SN_APPL);
    Exit;
  End;
  ShowIntro;
End;

Procedure GoPodium;
Begin
  Mode := GM_PODIUM; ModeT := 0; PodT := 0;
  BgKind := 0;
  MusicStop;
  RankEvent(CurE);
  If NRank > 0 Then PlayMusic(MU_HYMN, CmCtry[Rank[0]]);
End;

{ toutes les tentatives sont faites : classement, medailles }
Procedure EndEvent;
Var K, C : LongInt;
Begin
  SimulateCpu;
  RankEvent(CurE);
  If CmpMode <> M_TRAIN Then
  Begin
    AwardMedals(CurE);
    { trophees GAMERS pour les joueurs }
    For K := 0 To MinI(2, NRank - 1) Do
    Begin
      C := Rank[K];
      If (CmHum[C] <> 0) And (ResOk[CurE * MAXC + C] <> 0) And (GmId >= 0) And (FnGmAward <> 0) And (AutoAll = 0) Then
        Dummy := GmCall(FnGmAward, GmId, K + 1, Z(EvName[CurE]), 300 - K * 100);
    End;
  End;
  StandE := CurE;
  Mode := GM_STAND; ModeT := 0; ShowRet := 0;
  BgKind := 0;
  If DmCycle > 0 Then Inc(DmEvents);
End;

{ fin d'une tentative (appele par l'epreuve) }
Procedure AttemptOver;
Begin
  ResRec := StoreResult(CurC, EvVal, EvValX, EvValY, EvOk);
  { patinage : le second patineur de la paire }
  If ((CurE = E_SP500) Or (CurE = E_SP1500)) And (CurC2 >= 0) And (CurC2 <> CurC) Then
    If StoreResult(CurC2, EvVal2, 0, 0, EvOk2) <> 0 Then ResRec := 1;
  { curling : l'equipe adverse du match }
  If (CurE = E_CURL) And (CurC2 >= 0) And (CurC2 <> CurC) And (CurC >= 0) And (CurC < NComp) Then
    If StoreResult(CurC2, EvVal2, CmCtry[CurC] + 1, 0, EvOk2) <> 0 Then ResRec := 1;
  ResRank := ProvRank(CurC);
  InResult := 1; ResT := 0;
  If ResRec <> 0 Then PlaySnd(SN_RECORD)
  Else If (EvOk <> 0) And (ResRank = 1) Then PlaySnd(SN_APPL);
End;

Procedure NextAttempt;
Begin
  InResult := 0;
  Inc(AttPos);
  If AttPos < AttN Then StartAttempt Else EndEvent;
End;

Procedure StartCompetition;
Var K : LongInt;
Begin
  RegFixSel;
  BuildCompetitors;
  ClearResults;
  EvCount := 0;
  For K := 0 To NEV - 1 Do
    If EvSel[K] <> 0 Then
    Begin
      EvList[EvCount] := K;
      Inc(EvCount);
    End;
  If EvCount = 0 Then
  Begin
    EvList[0] := 0;
    EvCount := 1;
  End;
  EvPos := 0; InComp := 1; ShowRet := 0;
  Reported := 1; GmId := -1;
  If (FnGmStart <> 0) And (AutoAll = 0) And (CmpMode <> M_TRAIN) Then
  Begin
    GmId := GmCall(FnGmStart, Z(GameName), 0, 0, 0);
    If GmId >= 0 Then Reported := 0;
  End;
  SaveIni;
  If CmpMode = M_TRAIN Then ShowIntro
  Else
  Begin
    Mode := GM_CEREM; ModeT := 0; Started := 1;
    CeremInit;
  End;
End;

{ demonstration : l'ordinateur joue toute une competition (un tour du
  mode Demonstration, demande 313). Chaque tour a une autre graine (autres
  pays, autres athletes), des niveaux tres differents (de bons et de moins
  bons concurrents), et commence par une autre epreuve ; le premier tour
  commence par la ceremonie d'ouverture, les suivants directement par la
  premiere epreuve. }
Const
  DmSkill : Array[0..7] Of LongInt = (91, 54, 86, 40, 88, 66, 83, 47);

Procedure StartDemoComp;
Var K, T : LongInt;
Begin
  AutoAll := 1;
  Inc(DmCycle);
  Seed := (Seed * 1103515245 + 12345 + NowMs + DmCycle * 7919) And $7FFFFFFF;
  VSeed := Seed;
  NHum := 0; NCpu := 8; CmpMode := M_ALL;
  For K := 0 To NEV - 1 Do EvSel[K] := 1;
  StartCompetition;
  For K := 0 To NComp - 1 Do CmSkill[K] := Clamp(DmSkill[(K + DmCycle) Mod 8] + VRnd(9) - 4, 20, 99);
  T := ((DmCycle - 1) * 5) Mod NEV;
  For K := 0 To EvCount - 1 Do EvList[K] := (K + T) Mod NEV;
  If DmCycle > 1 Then
  Begin
    CeremEnd;
    ShowIntro;
  End;
  SetMarks;
End;

{ Partie -> Demonstration (ou /AUTO) : l'etat du joueur est garde, puis
  l'ordinateur enchaine les epreuves en boucle }
Procedure StartDemo;
Begin
  If AutoAll <> 0 Then Exit;
  DemoXfer(0);
  DmSaved := 1; DmCycle := 0; DmIniPend := 0;
  Paused := 0; InResult := 0;
  MusicStop;
  StartDemoComp;
  SetTitle;
  SetMsg('D'#130'monstration : une touche, un clic ou la manette rend la main');
  NeedDraw := 1;
End;

{ une touche, un clic, un bouton de la manette ou une commande : fin de la
  demonstration ; le joueur retrouve sa competition (au debut de l'epreuve
  en cours si une tentative etait commencee, sinon a l'ecran ou il etait),
  son ecran d'inscription, ou l'ecran titre }
Procedure StopDemo;
Var M : LongInt;
Begin
  If AutoAll = 0 Then Exit;
  MusicStop;
  FwClear;
  BgKind := 0;
  DemoRestoreData;
  M := Mode;
  If ShowRet >= 100 Then M := ShowRet - 100;
  ModeT := 0;
  If (M = GM_REG) Or (M = GM_CTRY) Then
  Begin
    { ecran d'inscription }
    Mode := GM_REG; ShowRet := 0;
    SetMsg('Fin de la d'#130'monstration');
  End
  Else If InComp = 0 Then
  Begin
    GoTitleScreen;
    SetMsg('Fin de la d'#130'monstration');
  End
  Else If (M = GM_MEDALS) Or (M = GM_CLOSE) Then
  Begin
    { competition finie : son tableau des medailles }
    Mode := GM_MEDALS; ShowRet := 1;
    SetMsg('Fin de la d'#130'monstration : votre comp'#130'tition est termin'#130'e');
  End
  Else If (M = GM_STAND) Or (M = GM_PODIUM) Then
  Begin
    { epreuve finie : son classement, puis le podium et la suite }
    Mode := GM_STAND; ShowRet := 0; StandE := CurE;
    SetMsg('Fin de la d'#130'monstration : votre comp'#130'tition reprend');
  End
  Else
  Begin
    ShowRet := 0;
    ShowIntro;
    SetMsg('Fin de la d'#130'monstration : votre comp'#130'tition reprend');
  End;
  If DmIniPend <> 0 Then SaveIni;
  DmIniPend := 0;
  SetMarks;
  SetTitle;
  ClearKeys;
  NeedDraw := 1;
End;

{ ==================================================================== }
{ Points d'entree du deroulement (PM)                                   }
{ ==================================================================== }

Procedure FlowNew(Train : LongInt);
Begin
  AutoAll := 0;
  MusicStop;
  If Train <> 0 Then CmpMode := M_TRAIN Else If CmpMode = M_TRAIN Then CmpMode := M_ALL;
  RegFixSel;
  Mode := GM_REG; RegF := RF_START; ModeT := 0;
  BgKind := 0;
  SetMarks;
End;

Procedure FlowCeremony;
Begin
  If Mode = GM_PLAY Then Exit;
  ShowRet := 1;
  Mode := GM_CEREM; ModeT := 0;
  CeremInit;
End;

Procedure FlowTitle;
Begin
  GoTitleScreen;
End;

Procedure FlowAbort;
Begin
  If Mode = GM_PLAY Then
  Begin
    If InResult <> 0 Then
    Begin
      NextAttempt;
      Exit;
    End;
    { abandon : non classe }
    EvVal := 0; EvOk := 0; EvDone := 1;
    MusicStop;
    AttemptOver;
  End
  Else If (Mode = GM_REG) Or (Mode = GM_RECORDS) And (InComp = 0) Then GoTitleScreen;
End;

Procedure FlowDemo;
Begin
  If AutoAll <> 0 Then StopDemo Else StartDemo;
End;

Procedure FlowShow(M : LongInt);
Begin
  If Mode = GM_PLAY Then Exit;
  If (M = GM_STAND) And (InComp = 0) Then Exit;
  If Mode = M Then Exit;
  ShowRet := Mode + 100;
  If M = GM_STAND Then StandE := CurE;
  Mode := M; ModeT := 0;
  BgKind := 0;
End;

{ revenir de l'ecran affiche (records, medailles) }
Procedure ShowBack;
Begin
  If ShowRet >= 100 Then
  Begin
    Mode := ShowRet - 100;
    ShowRet := 0;
    BgKind := 0;
    If Mode = GM_INTRO Then ShowIntro;
  End
  Else GoTitleScreen;
End;

Procedure FlowNext;
Begin
  Case Mode Of
    GM_TITLE :
      Case TSel Of
        0 : FlowNew(0);
        1 : FlowNew(1);
        2 : FlowCeremony;
        3 : FlowShow(GM_RECORDS);
        4 : ShowEvents;
        5 : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
      End;
    GM_CEREM :
      Begin
        CeremEnd;
        If (InComp <> 0) And (ShowRet = 0) Then ShowIntro Else GoTitleScreen;
      End;
    GM_INTRO : StartAttempt;
    GM_PLAY :
      If InResult <> 0 Then NextAttempt;
    GM_STAND :
      If ShowRet >= 100 Then ShowBack
      Else If CmpMode = M_TRAIN Then NextEventOrEnd
      Else GoPodium;
    GM_PODIUM : NextEventOrEnd;
    GM_MEDALS :
      If ShowRet >= 100 Then ShowBack
      Else
      Begin
        Mode := GM_CLOSE; ModeT := 0;
        CloseInit;
      End;
    GM_RECORDS : ShowBack;
    GM_CLOSE :
      Begin
        If AutoAll <> 0 Then StartDemoComp Else GoTitleScreen;
      End;
  End;
  SetMarks;
End;

{ touche : rend False si non traitee (PM la passe au menu) }
Function FlowKey(Vk, Ch : LongInt) : Boolean;
Var C : Char;
Begin
  FlowKey := True;
  C := Chr(Ch);
  Case Mode Of
    GM_TITLE :
      Case Vk Of
        VK_UP : TSel := (TSel + NTMENU - 1) Mod NTMENU;
        VK_DOWN : TSel := (TSel + 1) Mod NTMENU;
        VK_ENTER, VK_NEWLINE, VK_SPACE : FlowNext;
        VK_ESC : FlowKey := False;
      Else
        FlowKey := False;
      End;
    GM_REG : RegKey(Vk, Ch);
    GM_CTRY :
      Case Vk Of
        VK_LEFT : CtryMove(-1);
        VK_RIGHT : CtryMove(1);
        VK_UP : CtryMove(-3);
        VK_DOWN : CtryMove(3);
        VK_PAGEUP : CtryMove(-9);
        VK_PAGEDOWN : CtryMove(9);
        VK_ENTER, VK_NEWLINE, VK_SPACE : CtryOk;
        VK_ESC : Mode := GM_REG;
      End;
    GM_PLAY :
      Begin
        If (Vk = VK_ESC) Then
        Begin
          FlowAbort;
          Exit;
        End;
        If InResult <> 0 Then
        Begin
          If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_SPACE) Then NextAttempt;
          Exit;
        End;
        Case Vk Of
          VK_LEFT : Inc(KL);
          VK_RIGHT : Inc(KR);
          VK_UP : Inc(KU);
          VK_DOWN : Inc(KD);
          VK_SPACE : Inc(KF);
          VK_ENTER, VK_NEWLINE : Inc(KE);
        Else
          Case UpCase(C) Of
            'Q', 'A' : Inc(KL2);
            'D' : Inc(KR2);
            'S', 'Z', 'W' : Inc(KF2);
            'P' : Paused := 1 - Paused;
          Else
            FlowKey := False;
          End;
        End;
      End;
  Else
    Begin
      If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_SPACE) Then FlowNext
      Else If Vk = VK_ESC Then
      Begin
        If (Mode = GM_CEREM) Or (Mode = GM_CLOSE) Then FlowNext
        Else If (Mode = GM_RECORDS) Or (Mode = GM_MEDALS) And (ShowRet >= 100) Then ShowBack
        Else If Mode = GM_INTRO Then GoTitleScreen
        Else FlowNext;
      End
      Else If (Mode = GM_RECORDS) And (UpCase(C) = 'E') Then AskResetRecords
      Else If (Mode = GM_INTRO) And (UpCase(C) = 'D') Then
      Begin
        StartAttempt;
        Demo := 1;
      End
      Else FlowKey := False;
    End;
  End;
End;

Procedure FlowClick(X, Y : LongInt);
Var K, R, Cc, N : LongInt;
Begin
  Case Mode Of
    GM_TITLE :
      If (X >= 404) And (X <= 620) And (Y >= 128) And (Y < 128 + NTMENU * 20) Then
      Begin
        TSel := (Y - 128) Div 20;
        FlowNext;
      End;
    GM_REG : RegClick(X, Y);
    GM_CTRY :
      Begin
        If (Y >= 348) And (Y <= 374) Then
        Begin
          If (X >= 372) And (X <= 482) Then CtryOk;
          If (X >= 500) And (X <= 610) Then Mode := GM_REG;
          Exit;
        End;
        For R := 0 To 2 Do
          For Cc := 0 To 2 Do
          Begin
            N := (CtTop + R) * 3 + Cc;
            If (N < NCTRY) And (X >= 36 + Cc * 196) And (X <= 36 + Cc * 196 + 156) And (Y >= 60 + R * 94) And
               (Y <= 60 + R * 94 + 86) Then
            Begin
              If N = CtSel Then CtryOk Else CtryMove(N - CtSel);
              Exit;
            End;
          End;
        If X >= SCRW - 32 Then
        Begin
          If Y < 200 Then CtryMove(-3) Else CtryMove(3);
        End;
      End;
    GM_PLAY :
      If InResult <> 0 Then NextAttempt;
    GM_RECORDS :
      If (Y >= 346) And (Y <= 372) And (X >= 36) And (X <= 236) Then AskResetRecords
      Else If (Y >= 346) And (Y <= 372) And (X >= SCRW - 150) Then FlowNext;
    GM_INTRO :
      If (Y >= 318) And (Y <= 342) And (X >= SCRW - 196) And (X <= SCRW - 72) Then
      Begin
        StartAttempt;
        Demo := 1;
      End
      Else FlowNext;
  Else
    FlowNext;
  End;
  K := 0;
End;

{ un pas de simulation (40 ms) }
Procedure FlowStep;
Begin
  Inc(Frm);
  Inc(ModeT);
  CyclePal;
  If MsgT > 0 Then Dec(MsgT);
  Case Mode Of
    GM_TITLE :
      Begin
        FlakesStep(SCRH);
        If MusicDone And (ModeT Mod 1500 = 0) Then PlayMusic(MU_TITLE, 0);
      End;
    GM_REG, GM_CTRY : FlakesStep(SCRH);
    GM_CEREM : CeremStep;
    GM_CLOSE : CloseStep;
    GM_PODIUM : PodiumStep;
    GM_PLAY :
      Begin
        If InResult = 0 Then
        Begin
          If EvAi Then NoInput Else TakeKeys;
          EvStep;
          If EvDone <> 0 Then AttemptOver;
        End
        Else
        Begin
          Inc(ResT);
          If (AutoAll <> 0) And (ResT > 90) Then NextAttempt;
          { l'epreuve continue d'animer son decor }
          NoInput;
          EvStep;
        End;
      End;
  End;
  If AutoAll <> 0 Then
  Begin
    Case Mode Of
      GM_INTRO : If ModeT > 75 Then FlowNext;
      GM_STAND : If ModeT > 110 Then FlowNext;
      GM_PODIUM : If ModeT > 210 Then FlowNext;     { les drapeaux sont en haut a 200 }
      GM_MEDALS : If ModeT > 150 Then FlowNext;
      GM_CEREM : If ModeT > 900 Then FlowNext;
      GM_CLOSE : If ModeT > 375 Then FlowNext;
      GM_TITLE : StartDemoComp;
    End;
  End;
End;

{ mode Demonstration (demande 313) : les trois longues courses (1500 m,
  biathlon, combine nordique) passent en accelere, deux pas par pas }
Function DemoFast : Boolean;
Begin
  DemoFast := (AutoAll <> 0) And (DmCycle > 0) And (Mode = GM_PLAY) And (InResult = 0) And
              ((CurE = E_SP1500) Or (CurE = E_BIATH) Or (CurE = E_NC));
End;

{ un pas de la minuterie : un pas de simulation (deux en accelere) }
Procedure FlowTick;
Begin
  If DemoFast Then FlowStep;
  FlowStep;
End;

Procedure FlowDraw;
Begin
  ClipAll;
  DMode := 0;
  Case Mode Of
    GM_TITLE : DrawTitle;
    GM_REG : DrawReg;
    GM_CTRY : DrawCtry;
    GM_CEREM : CeremDraw;
    GM_CLOSE : CloseDraw;
    GM_INTRO : DrawIntro;
    GM_PLAY :
      Begin
        EvDraw;
        ClipAll;
        If InResult <> 0 Then DrawResultBox;
        If Paused <> 0 Then
        Begin
          RectDark(SCRW Div 2 - 70, 140, SCRW Div 2 + 70, 170);
          TTextCS(SCRW Div 2, 147, 'PAUSE (P)', C_YEL);
        End;
      End;
    GM_STAND : DrawStandings;
    GM_PODIUM : PodiumDraw;
    GM_MEDALS : DrawMedals;
    GM_RECORDS : DrawRecords;
  End;
  ClipAll;
  { mode Demonstration (demande 313) : rappel en bas a droite de la scene }
  If (AutoAll <> 0) And (DmCycle > 0) Then
  Begin
    RectDark(SCRW - 156, 290, SCRW - 6, 310);
    RectO(SCRW - 157, 289, SCRW - 5, 311, C_YEL);
    If DemoFast Then TTextCS(SCRW - 81, 292, 'D'#144'MONSTRATION x2', C_YEL)
    Else TTextCS(SCRW - 81, 292, 'D'#144'MONSTRATION', C_YEL);
  End;
  DrawMsg;
End;
Procedure Blit(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := CH - SCRH; P[2] := SCRW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := SCRW; P[7] := SCRH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FlowDraw;
  Blit(Hps);
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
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
  If AutoAll <> 0 Then Act := Act Or (MenuUp = 0);
  If Not Act Then
  Begin
    WasActive := 0;
    LastMs := NowMs;
    PadQuiet;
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
  If Steps > 3 Then Steps := 3;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then PadQuiet;
  End;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do FlowTick;
  If (Steps = 0) And (NeedDraw = 0) Then Exit;
  NeedDraw := 0;
  FlowDraw;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  Blit(Hps);
  Dummy := WinReleasePS(Hps);
  Inc(FpsN);
  If (Now - FpsT >= 2000) Or (Now < FpsT) Then
  Begin
    Fps := FpsN * 1000 Div MaxI(1, Now - FpsT);
    FpsN := 0; FpsT := Now;
  End;
End;

Procedure Command(C : LongInt);
Begin
  { mode Demonstration (demande 313) : une commande l'arrete (sauf les sons,
    le niveau, la manette et l'aide) ; Partie -> Demonstration aussi }
  If AutoAll <> 0 Then
    Case C Of
      CM_SOUND, CM_MUSIC, CM_D0, CM_D1, CM_D2, CM_PADUSE, CM_PADVIB, CM_PADINFO, CM_EVENTS, CM_KEYS, CM_RULES,
      CM_ABOUT : DmIniPend := 1;
    Else
      Begin
        StopDemo;
        If (C = CM_DEMO) Or (C = CM_PAUSE) Or (C = CM_NEXT) Or (C = CM_ABORT) Then
        Begin
          SetMarks;
          NeedDraw := 1;
          Exit;
        End;
      End;
    End;
  Case C Of
    CM_NEW : FlowNew(0);
    CM_TRAIN : FlowNew(1);
    CM_CEREM : FlowCeremony;
    CM_NEXT : FlowNext;
    CM_ABORT : FlowAbort;
    CM_TITLE : FlowTitle;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_PAUSE : If Mode = GM_PLAY Then Paused := 1 - Paused;
    CM_MEDALS : FlowShow(GM_MEDALS);
    CM_RECORDS : FlowShow(GM_RECORDS);
    CM_STAND : FlowShow(GM_STAND);
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        If SoundOn = 0 Then MusicStop;
        SaveIni;
      End;
    CM_MUSIC :
      Begin
        MusicOn := 1 - MusicOn;
        If MusicOn = 0 Then MusicStop;
        SaveIni;
      End;
    CM_DEMO : StartDemo;
    CM_D0, CM_D1, CM_D2 :
      Begin
        Diff := C - CM_D0;
        SaveIni;
      End;
    CM_PADUSE : If PadOk <> 0 Then PadUse := 1 - PadUse;
    CM_PADVIB : PadVib := 1 - PadVib;
    CM_PADINFO : PadInfo;
    CM_RESETREC : AskResetRecords;
    CM_EVENTS : ShowEvents;
    CM_KEYS : ShowKeys;
    CM_RULES : ShowRules;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
  NeedDraw := 1;
End;

{ ==================================================================== }
{ Clavier, souris, manette                                              }
{ ==================================================================== }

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
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 14) Or (UpCase(Chr(Ch)) = 'N') Then Command(CM_NEW) Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then Vk := 0;
  { mode Demonstration (demande 313) : toute touche rend la main (Alt et
    F10 restent aux menus) }
  If AutoAll <> 0 Then
  Begin
    If (Vk = VK_ALT) Or (Vk = VK_ALTGRAF) Or (Vk = VK_F10) Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And KC_CHAR) = 0 Then Ch := 0;
  Case Vk Of
    VK_F1 : Begin ShowEvents; Exit; End;
    VK_F1 + 4 : Begin Command(CM_MEDALS); Exit; End;
    VK_F1 + 5 : Begin Command(CM_RECORDS); Exit; End;
    VK_F1 + 6 : Begin Command(CM_STAND); Exit; End;
    VK_PAUSE : Begin Command(CM_PAUSE); Exit; End;
  End;
  If Not FlowKey(Vk, Ch) Then KeyChar := False;
  NeedDraw := 1;
End;

Procedure MouseDown(Mp1 : LongInt);
Var X, Y : LongInt;
Begin
  X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  FlowClick(X, Y);
  NeedDraw := 1;
End;

Procedure PadPoll;
Var R, B, Nw, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall(FnPoll, 0, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn = 0 Then
    Begin
      If Mode = GM_PLAY Then Paused := 1;
      SetMsg('Manette d'#130'branch'#130'e : pause.');
    End
    Else SetMsg('Manette branch'#130'e.');
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  { le stick vaut la croix }
  If GpSt[2] < -GP_DZ Then B := B Or GB_LEFT;
  If GpSt[2] > GP_DZ Then B := B Or GB_RIGHT;
  If GpSt[3] > GP_DZ Then B := B Or GB_UP;
  If GpSt[3] < -GP_DZ Then B := B Or GB_DOWN;
  Nw := B And Not PadPrev;
  PadPrev := B;
  If Nw = 0 Then Exit;
  { mode Demonstration (demande 313) : un bouton, la croix ou le stick rend la main }
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then Command(CM_PAUSE);
  If (Nw And GB_LEFT) <> 0 Then Dummy := Ord(FlowKey(VK_LEFT, 0));
  If (Nw And GB_RIGHT) <> 0 Then Dummy := Ord(FlowKey(VK_RIGHT, 0));
  If (Nw And GB_UP) <> 0 Then Dummy := Ord(FlowKey(VK_UP, 0));
  If (Nw And GB_DOWN) <> 0 Then Dummy := Ord(FlowKey(VK_DOWN, 0));
  If (Nw And GB_A) <> 0 Then Dummy := Ord(FlowKey(VK_SPACE, 32));
  If (Nw And GB_B) <> 0 Then Dummy := Ord(FlowKey(VK_DOWN, 0));
  If (Nw And GB_X) <> 0 Then Dummy := Ord(FlowKey(VK_LEFT, 0));
  If (Nw And GB_Y) <> 0 Then Dummy := Ord(FlowKey(VK_UP, 0));
  If (Nw And GB_VIEW) <> 0 Then Dummy := Ord(FlowKey(VK_ENTER, 13));
End;

Procedure CloseGame;
Begin
  If AutoAll <> 0 Then DemoRestoreData;   { demande 313 : la competition du joueur }
  MusicStop;
  If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then Dummy := GmCall(FnGmEnd, GmId, 0, 2, 0);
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
    WM_BUTTON2DOWN :
      Begin
        If Mode = GM_PLAY Then Command(CM_PAUSE);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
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
{ Essais (/TEST) : physique et regles de chaque epreuve, classement,    }
{ medailles, records (WINTER.INI) ; resultats sur COM1                  }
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

{ concurrents d'essai : 8 athletes de l'ordinateur, niveaux 40 a 96 }
Procedure TestField;
Var K : LongInt;
Begin
  NComp := 8;
  For K := 0 To 7 Do
  Begin
    CmName[K] := CAth[K * 9 Mod (NCTRY * 3)];
    CmCtry[K] := (K * 3) Mod NCTRY; CmHum[K] := 0; CmSkill[K] := 40 + K * 8; CmSeed[K] := K * 77; CmMale[K] := K And 1;
  End;
  ClearResults;
End;

{ un essai des resultats de l'ordinateur pour l'epreuve E }
Procedure TestEvent(E : LongInt);
Var K, NOk, Best, Worst, Steps, T0, Wn, Ws, Ln, Ls : LongInt; S : String;
Begin
  CurE := E;
  VSeed := Seed + E * 7919;
  EvBuild(E);
  Log('');
  Log('Epreuve ' + IStr(E + 1) + ' : ' + EvName[E] + '  (record ' + ValStr(E, RecVal[E]) + ')');
  NOk := 0;
  T0 := NowMs;
  For K := 0 To NComp - 1 Do
  Begin
    EvSim(K);
    Steps := EvStepN;
    Res[E * MAXC + K] := EvVal; ResOk[E * MAXC + K] := EvOk; ResDone[E * MAXC + K] := 1;
    ResX[E * MAXC + K] := EvValX; ResY[E * MAXC + K] := EvValY;
    If EvOk <> 0 Then
    Begin
      Inc(NOk);
      S := ValStr(E, EvVal);
    End
    Else S := 'non classe';
    Case E Of
      E_JUMP : S := S + '  (' + Dec1(EvValX Div 10) + ' m)';
      E_BIATH : S := S + '  (' + IStr(EvValY) + ' cible(s) debout)';
      E_FIG : S := S + '  (tech. ' + Dec1(EvValX) + ', art. ' + Dec1(EvValY) + ')';
      E_AER : S := S + '  (' + Dec1(EvValX) + ' + ' + Dec1(EvValY) + ')';
      E_GS : S := S + '  (' + IStr(EvValX) + ' porte(s) manquee(s))';
      E_NC : S := S + '  (saut ' + Dec1(EvValX) + ' pts)';
      E_SNOW : S := S + '  (' + Dec1(EvValX) + ' / ' + Dec1(EvValY) + ' ; ' + SbDiag + ')';
    End;
    Log('    niveau ' + IStr(CmSkill[K]) + ' : ' + S + '   [' + IStr(Steps) + ' pas]');
  End;
  Log('    calcul : ' + IStr(NowMs - T0) + ' ms');
  RankEvent(E);
  Verdict(NOk >= 5, IStr(NOk) + ' concurrents classes sur 8');
  If NRank > 0 Then
  Begin
    Best := Rank[0]; Worst := Rank[NRank - 1];
    If E = E_CURL Then
    Begin
      { curling : un match contre une equipe d'entrainement (niveau 66) est
        plus incertain ; on compare le niveau moyen des gagnants et des perdants }
      Wn := 0; Ws := 0; Ln := 0; Ls := 0;
      For K := 0 To NComp - 1 Do
        If Res[E * MAXC + K] Div 10000 = 2 Then
        Begin
          Inc(Wn); Ws := Ws + CmSkill[K];
        End
        Else If Res[E * MAXC + K] Div 10000 = 0 Then
        Begin
          Inc(Ln); Ls := Ls + CmSkill[K];
        End;
      Verdict((Wn > 0) And ((Ln = 0) Or (Ws * Ln > Ls * Wn)),
        'niveau moyen des vainqueurs ' + IStr(Ws Div MaxI(1, Wn)) + ' (' + IStr(Wn) + '), des battus ' + IStr(Ls Div MaxI(1, Ln)) + ' (' + IStr(Ln) + ')');
    End
    Else
      Verdict(CmSkill[Best] >= 72, 'le vainqueur est un bon athlete (niveau ' + IStr(CmSkill[Best]) + ')');
    If (ResOk[E * MAXC + Best] <> 0) Then
      Log('    record du monde ' + ValStr(E, RecVal[E]) + ' / meilleur de l''essai ' + ValStr(E, Res[E * MAXC + Best]));
  End;
  If Worst = Best Then;
End;

{ regles particulieres }
Procedure TestRules;
Var K, Q1, Q2, Q3, N : LongInt; Ok : Boolean;
Begin
  Log('');
  Log('Regles');
  { rythme : meme jambe deux fois = faux pas ; bon intervalle = 100 }
  RkLast[2] := 0; RkT[2] := 0;
  Q1 := Stroke(2, 1, 10);
  RkT[2] := 10; Q2 := Stroke(2, 2, 10);
  RkT[2] := 10; Q3 := Stroke(2, 2, 10);
  Verdict((Q2 = 100) And (Q3 = 0), 'rythme : poussee au bon moment = ' + IStr(Q2) + ', meme jambe = ' + IStr(Q3));
  RkT[2] := 3; Q2 := Stroke(2, 1, 10);
  Verdict(Q2 < 50, 'rythme : poussee trop tot = ' + IStr(Q2));
  { patinage : deux faux departs = disqualification }
  TestField;
  CmHum[0] := 1;
  CurE := E_SP500; EvBuild(CurE);
  Demo := 0; Headless := 1;
  EvInit(0, 1);
  For K := 1 To 300 Do
  Begin
    NoInput; IL2 := 0; IR2 := 0;
    If (EvPhase = 0) And (EvPhT = 10) Then IL := 1;
    EvStep;
    If SkDQ[0] <> 0 Then Break;
  End;
  Verdict(SkDQ[0] <> 0, 'patinage : deux faux departs -> disqualifie (' + IStr(SkFalse[0]) + ' faux departs)');
  Headless := 0; CmHum[0] := 0;
  { saut : points de distance (K 120 = 60 points) }
  CurE := E_JUMP; EvBuild(CurE);
  JpBuild;
  K := 0;
  While (K < JP_NH) And (JpHA[K] < 12000) Do Inc(K);
  JX := K * 0.5; JpQ := 100; JErr := 0; JpLand := 1;
  JudgesPick(0);
  JpScore;
  Verdict((JpDist >= 11950) And (JpDist <= 12050) And (JpPts - JpStyle >= 595) And (JpPts - JpStyle <= 605),
    'saut : ' + Dec1(JpDist Div 10) + ' m -> distance ' + Dec1(JpPts - JpStyle) + ' + style ' + Dec1(JpStyle));
  N := 0;
  For K := 0 To 7 Do N := N + JgOut[K];
  Verdict(N = 2, 'saut : 8 juges, 2 notes ecartees');
  JpLand := 4; JpScore;
  Verdict(JpStyle < 300, 'saut : une chute coute des points de style (' + Dec1(JpStyle) + ')');
  { biathlon : cibles restees debout = 20 s chacune }
  CurE := E_BIATH; EvBuild(CurE);
  Headless := 1; Demo := 1;
  EvInit(0, -1);
  BiEnterStand;
  BiLeaveStand;
  Verdict((BiPen = 10000) And (BiLeft = 5), 'biathlon : 5 cibles debout -> ' + IStr(BiPen Div 100) + ' s de penalite');
  BiEnterStand;
  BiTgt[0] := 0; BiTgt[1] := 0; BiTgt[2] := 0;
  BiLeaveStand;
  Verdict(BiPen = 14000, 'biathlon : 2 cibles debout au second stand -> total ' + IStr(BiPen Div 100) + ' s');
  { bob : au-dela du rebord, il chavire }
  CurE := E_BOB; EvBuild(CurE);
  EvInit(0, -1);
  EvPhase := 1; BoS := 300; BoV := 30; BoP := 1.2; BoPv := 0.05;
  For K := 1 To 10 Do
  Begin
    NoInput;
    BoP := 1.2; BoPv := 0.05;
    EvStep;
  End;
  Verdict(BoCap <> 0, 'bob : position au-dela du rebord -> chavire');
  { slalom : porte manquee = 5 s }
  CurE := E_GS; EvBuild(CurE);
  EvInit(0, -1);
  EvPhase := 1;
  GsY := (GsGy[0] - 50) / 100; GsX := (GsGx[0] + 1500) / 100; GsV := 10; GsA := 0;
  For K := 1 To 5 Do
  Begin
    NoInput;
    EvStep;
  End;
  Verdict((GsMiss = 1) And (GsPen = 500), 'slalom : porte manquee -> + ' + IStr(GsPen Div 100) + ' s');
  { ski acrobatique : reception a l'envers = chute }
  CurE := E_AER; EvBuild(CurE);
  EvInit(0, -1);
  EvPhase := 2; AeX := 16; AeY := 40; AeVx := 5; AeVy := 10; AeAng := -512; AeSalto := 0; AeTw := 0; AePoseT := 0;
  NoInput; EvStep;
  Verdict(AeLand = 2, 'acrobatique : reception a l''envers -> chute');
  { patinage artistique : sans element, note technique faible }
  CurE := E_FIG; EvBuild(CurE);
  EvInit(0, -1);
  FsScore;
  Verdict(FsTech <= 33, 'artistique : aucun element -> technique ' + Dec1(FsTech));
  Headless := 0; Demo := 0;
End;

{ curling : pose une pierre arretee }
Procedure CuPut(I, Tm : LongInt; X, Y : Real);
Begin
  CuIn[I] := 1; CuTm[I] := Tm; CuX[I] := X; CuY[I] := Y; CuVx[I] := 0; CuVy[I] := 0; CuW[I] := 0; CuHit[I] := 0;
End;

Procedure CuClear;
Var I : LongInt;
Begin
  For I := 0 To CU_NS - 1 Do
  Begin
    CuIn[I] := 0; CuVx[I] := 0; CuVy[I] := 0; CuHit[I] := 0; CuW[I] := 0;
  End;
End;

{ curling et snowboard : regles particulieres }
{ nombre a deux decimales, avec son signe }
Function SDec2(V : LongInt) : String;
Begin
  If V < 0 Then SDec2 := '-' + Dec2(-V) Else SDec2 := Dec2(V);
End;

Procedure TestWinter2;
Var K, T, P, N, H0 : LongInt; Y1, Y2, X1, X2, V0 : Real; Ok : Boolean; S : String;
Begin
  Log('');
  Log('Curling et snowboard');
  TestField;
  CurE := E_CURL; EvBuild(CurE);
  Demo := 1; Headless := 1;
  EvInit(0, 1);
  { pointage }
  CuClear;
  CuPut(0, 0, 38.61, 0); CuPut(1, 0, 38.41, 0.5); CuPut(2, 1, 38.01, 0.05);
  CuCount(T, P);
  Verdict((T = 0) And (P = 1), 'curling : pierre la plus proche, une seule devant l''adverse -> 1 point (' + IStr(T) + ', ' + IStr(P) + ')');
  CuClear;
  CuPut(0, 0, 38.51, 0); CuPut(1, 0, 38.41, -0.3); CuPut(2, 0, 37.3, 0.4); CuPut(3, 1, 36.9, -0.4);
  CuPut(4, 1, 34.5, 0);
  CuCount(T, P);
  Verdict((T = 0) And (P = 3), 'curling : trois pierres devant la meilleure adverse -> 3 points (' + IStr(P) + ')');
  CuClear;
  CuPut(0, 1, 38.71, 0.1); CuPut(1, 0, 40.0, 2.0); CuPut(2, 0, 35.0, 0);
  CuCount(T, P);
  Verdict((T = 1) And (P = 1), 'curling : pierres hors de la maison ignorees -> l''autre equipe marque 1');
  CuClear;
  CuPut(0, 0, 35.0, 0.3); CuPut(1, 1, 34.6, -0.5);
  CuCount(T, P);
  Verdict((T < 0) And (P = 0), 'curling : aucune pierre dans la maison -> manche blanche');
  CuClear;
  CuPut(0, 0, 38.41 + 1.95, 0);
  CuCount(T, P);
  Verdict((T = 0) And (P = 1), 'curling : pierre qui mord le cercle exterieur (1,95 m) -> compte');
  { marteau : a l'equipe qui n'a pas marque, garde sur une manche blanche }
  CuHam := 0; CuEnd := 0; CuEndTm := 0; CuEndPts := 2; CuNextEnd;
  K := CuHam;
  CuEndTm := -1; CuNextEnd;
  Verdict((K = 1) And (CuHam = 1), 'curling : marteau a l''equipe qui n''a pas marque, garde apres une manche blanche');
  { choc de deux pierres : la lancee s'arrete presque, la frappee part }
  CuClear;
  CuPut(0, 0, 36.0, 0); CuPut(1, 1, 36.5, 0);
  CuVx[0] := 2.0;
  N := 0;
  While (CuHit[1] = 0) And (N < 200) Do
  Begin
    Dummy := Ord(CuPhys(0.02, 0, -1));
    Inc(N);
  End;
  Verdict((CuVx[1] > 1.75) And (CuVx[0] < 0.2) And (CuVx[0] + CuVx[1] > 1.85) And (CuVx[0] + CuVx[1] < 1.99),
    'curling : choc de face -> lancee ' + Dec2(CuR(CuVx[0] * 100)) + ' m/s, frappee ' + Dec2(CuR(CuVx[1] * 100)) + ' m/s');
  N := 0;
  While CuPhys(0.02, 0, -1) And (N < 5000) Do Inc(N);
  Verdict((CuX[1] > 38.6) And (CuX[0] < 36.9), 'curling : la pierre frappee glisse a ' + Dec2(CuR(CuX[1] * 100)) + ' m');
  { courbe selon l'effet }
  CuClear; CuHam := 0;
  CuLaunch(0, CuRelX(40), 40, 0, 1); CuRunAll(0, 0); Y1 := CuY[0]; X1 := CuX[0];
  CuClear;
  CuLaunch(0, CuRelX(40), 40, 0, -1); CuRunAll(0, 0); Y2 := CuY[0];
  Verdict((Y1 < -0.5) And (Y1 > -2.0) And (Abs(Y1 + Y2) < 0.02),
    'curling : effet horaire -> ' + SDec2(CuR(Y1 * 100)) + ' m, antihoraire -> +' + SDec2(CuR(Y2 * 100)) + ' m');
  Verdict((X1 > 37.5) And (X1 < 38.5), 'curling : poids 40 -> arret a ' + Dec2(CuR(X1 * 100)) + ' m (vise 38,00)');
  CuClear;
  CuLaunch(0, CuRelX(40), 40, 0, 1); CuRunAll(0, 1); X2 := CuX[0];
  Verdict((X2 > X1 + 1.5) And (Abs(CuY[0]) < Abs(Y1)), 'curling : balayage -> ' + Dec2(CuR(X2 * 100)) + ' m, courbe ' + SDec2(CuR(CuY[0] * 100)) + ' m');
  CuClear;
  CuLaunch(0, CuRelX(3), 3, 0, 1); CuRunAll(0, 0);
  Verdict((CuIn[0] = 2) And (CuHog = 1), 'curling : pierre trop courte (ligne de cochon) -> retiree');
  { resultat }
  CuSc0[0] := 3; CuSc1[0] := 0; CuSc0[1] := 0; CuSc1[1] := 1; CuSc0[2] := 2; CuSc1[2] := 0; CuSc0[3] := 0; CuSc1[3] := 2;
  For K := 4 To 7 Do
  Begin
    CuSc0[K] := 0; CuSc1[K] := 0;
  End;
  S := ValStr(E_CURL, CuResult(0)) + ' / ' + ValStr(E_CURL, CuResult(1));
  Verdict((S = 'Victoire 5-3 / D'#130'faite 3-5') And (CuResult(0) > CuResult(1)), 'curling : resultat ' + S);
  { snowboard }
  CurE := E_SNOW; EvBuild(CurE);
  EvInit(0, -1);
  S := SbTrickName(2, 0, 1, -1);
  Verdict(S = 'Rotation 360 c'#147't'#130' dos saisie', 'snowboard : nom de figure "' + S + '"');
  For K := 0 To 2 Do
  Begin
    SbNewRun;
    EvPhase := 1; SbAir := 1; SbLastSg := 1; SbAx := 7.9; SbAh := 5.41; SbAvh := -1; SbAvx := -0.15; SbPeak := 3.5; SbAirT := 10;
    SbFlipA := 0; SbFlipT := 0; SbGrab := 0; SbGrabTot := 0;
    Case K Of
      0 : Begin SbSpinT := 360; SbSpinA := 360; End;
      1 : Begin SbSpinT := 270; SbSpinA := 270; End;
    Else
      Begin SbSpinT := 0; SbSpinA := 0; SbFlipT := 360; SbFlipA := 180; SbAvh := -0.5; End;
    End;
    N := 0;
    While (SbAir <> 0) And (N < 80) Do
    Begin
      NoInput;
      SbFlipT := SbFlipA;
      EvStep;
      Inc(N);
    End;
    Case K Of
      0 : Verdict((SbHits = 1) And (SbHok[0] = 1) And (SbFall = 0) And (SbHn[0] = 2), 'snowboard : rotation 360 finie -> reception (' + IStr(N) + ' pas)');
      1 : Verdict((SbHits = 1) And (SbHok[0] = 0) And (SbFall > 0), 'snowboard : planche de travers (270 degres) -> chute');
    Else
      Verdict((SbHits = 1) And (SbHok[0] = 0) And (SbFall > 0), 'snowboard : salto inacheve -> chute');
    End;
  End;
  { un joueur qui pompe : au bas de chaque paroi, a mi-paroi, ou en appuyant sans cesse }
  CmHum[0] := 1; Demo := 0;
  For K := 0 To 2 Do
  Begin
    EvInit(0, -1);
    N := 0;
    While (EvPhase < 2) And (N < 4000) Do
    Begin
      NoInput;
      If (EvPhase = 0) And (EvPhT = 5) Then IF_ := 1;
      If (SbAir = 0) And (SbS * SbV < 0) Then
        Case K Of
          0 : If Abs(SbS) < 5.0 Then ID := 1;
          1 : If Abs(SbS) < 7.5 Then ID := 1;
        Else ID := 1;
        End;
      EvStep;
      Inc(N);
    End;
    Case K Of
      0 : S := 'au bas de la paroi';
      1 : S := 'a mi-paroi';
    Else S := 'sans cesse';
    End;
    Log('    pompage ' + S + ' : ' + SbDiag + '  [' + IStr(N) + ' pas]');
    If K = 0 Then X1 := SbPeak;
    Verdict((SbHits = SB_NHIT) And (SbHh[SB_NHIT - 1] >= 20), 'snowboard : pompage ' + S + ' -> ' + IStr(SbHits) + ' figures, derniere a ' + Dec1(SbHh[MaxI(0, SbHits - 1)]) + ' m');
  End;
  Demo := 1;
  { notes des juges }
  SbNewRun;
  SbHits := 6;
  For K := 0 To 5 Do
  Begin
    SbHn[K] := 2 + K Mod 3; SbHf[K] := Ord(K = 4); SbHg[K] := K And 1; SbHh[K] := 30 + K * 2; SbHok[K] := 1;
  End;
  H0 := SbBase;
  P := SbJudges(H0, 25);
  N := 0;
  For K := 0 To 7 Do N := N + JgOut[K];
  Verdict((JgN = 8) And (N = 2) And (P >= H0 - 25) And (P <= H0 + 25) And (H0 > 500) And (H0 < 950),
    'snowboard : 8 juges, 2 notes ecartees ; base ' + Dec1(H0) + ' -> ' + Dec1(P) + ' pts');
  SbHok[2] := 0; SbHok[3] := 0;
  K := SbBase;
  Verdict(K < H0 - 100, 'snowboard : deux chutes -> base ' + Dec1(K) + ' (au lieu de ' + Dec1(H0) + ')');
  Headless := 0; Demo := 0;
  If V0 = 0 Then;
  If Ok Then;
End;

{ demande 313 : le mode Demonstration. Une competition de joueur (deux
  joueurs, troisieme epreuve, une medaille d'or) est en cours ; Partie ->
  Demonstration la met de cote, l'ordinateur enchaine les epreuves (ceremonie,
  tentative montree, resultats, classement, podium), sans battre de record,
  sans ecrire WINTER.INI ni appeler GAMERS.DLL (appels comptes, TestGm) ;
  une touche, un clic ou une commande rend la main et la competition du
  joueur revient ; depuis l'ecran titre, un tour complet puis le suivant
  (autre graine, autre premiere epreuve, sans ceremonie). }
Procedure DemoRun(N, MaxSt : LongInt; Var St, Pod : LongInt);
Var Pm, Ev0, T0, Target : LongInt;
Begin
  Target := DmEvents + N;
  St := 0; Pod := 0; Pm := Mode; Ev0 := DmEvents; T0 := 0;
  While (DmEvents < Target) And (St < MaxSt) And (AutoAll <> 0) Do
  Begin
    FlowTick;
    Inc(St); Inc(T0);
    If (Mode = GM_PODIUM) And (Pm <> GM_PODIUM) Then Inc(Pod);
    If DmEvents <> Ev0 Then
    Begin
      Log('    ' + EvShort[CurE] + ' : ' + IStr(T0) + ' pas, montre : ' + CmName[AttA[0]] + ' (niveau ' +
          IStr(CmSkill[AttA[0]]) + ') ' + ValStr(CurE, Res[CurE * MAXC + AttA[0]]) + ', rang ' + IStr(ProvRank(AttA[0])));
      Ev0 := DmEvents; T0 := 0;
    End;
    Pm := Mode;
  End;
End;

Procedure TestDemo;
Var K, E, St, Pod, N0, Seed0, Seed1, E0, Mn, Mx, D0, Beat : LongInt; Ok : Boolean;
    RvSave, RvWeak : Array[0..NEV - 1] Of LongInt;
Begin
  Log('');
  Log('Mode Demonstration (demande 313)');
  LoadFont;
  FlakesInit;
  MakeSprites;
  Headless := 0; Demo := 0; AutoAll := 0; DmCycle := 0; DmEvents := 0; Paused := 0;
  TestGm := 1; FnGmStart := 1; FnGmEnd := 1; FnGmAward := 1; GmCnt := 0; GmId := -1;
  { la competition du joueur }
  NHum := 2; NCpu := 4; CmpMode := M_ALL;
  PlName[0] := 'Alice'; PlName[1] := 'Bruno';
  For K := 0 To NEV - 1 Do EvSel[K] := 1;
  StartCompetition;
  Verdict((GmId = 7) And (GmCnt = 1) And (NComp = 6), 'competition du joueur : 2 joueurs, 4 athletes, GAMERS.DLL au debut');
  EvPos := 2; CurE := EvList[2];
  CmG[0] := 1; MedG[CmCtry[0]] := 1; Res[CurE * MAXC] := 1234; ResDone[CurE * MAXC] := 1;
  Mode := GM_STAND; ShowRet := 0; StandE := CurE;
  Seed0 := Seed;
  { records faciles a battre : la demonstration ne doit pas les changer }
  For E := 0 To NEV - 1 Do
  Begin
    RvSave[E] := RecVal[E];
    If EvLow[E] <> 0 Then RecVal[E] := 99999999 Else RecVal[E] := 1;
    RvWeak[E] := RecVal[E];
  End;
  N0 := IniNW; GmCnt := 0;
  Command(CM_DEMO);
  Verdict((AutoAll = 1) And (DmSaved = 1) And (DmCycle = 1) And (NHum = 0) And (NComp = 8) And (GmId = -1) And (Mode = GM_CEREM),
    'Partie -> Demonstration : ceremonie d''ouverture, 8 athletes de l''ordinateur');
  Mn := 99; Mx := 0;
  For K := 0 To NComp - 1 Do
  Begin
    Mn := MinI(Mn, CmSkill[K]); Mx := MaxI(Mx, CmSkill[K]);
  End;
  Verdict(Mx - Mn >= 30, 'de bons et de moins bons concurrents : niveaux de ' + IStr(Mn) + ' a ' + IStr(Mx));
  FlowDraw;
  Verdict(Fb[Ofs(SCRW - 157, 300)] = C_YEL, 'rappel DEMONSTRATION dessine en bas a droite');
  DemoRun(3, 150000, St, Pod);
  Verdict((DmEvents >= 3) And (Pod >= 2), IStr(DmEvents) + ' epreuves enchainees (' + IStr(Pod) + ' podiums) en ' + IStr(St) +
    ' pas (' + IStr(St * STEPMS Div 1000) + ' s)');
  Beat := 0;
  For K := 0 To EvPos Do
    For E := 0 To NComp - 1 Do
      If (ResOk[EvList[K] * MAXC + E] <> 0) And (ResDone[EvList[K] * MAXC + E] <> 0) Then Inc(Beat);
  Ok := True;
  For E := 0 To NEV - 1 Do
    If (RecVal[E] <> RvWeak[E]) Or (RecNew[E] <> 0) Then Ok := False;
  Verdict(Ok And (Beat > 0), 'records du monde intacts (' + IStr(Beat) + ' resultats valables meilleurs que le record)');
  Verdict(IniNW = N0, 'WINTER.INI n''est pas ecrit par la demonstration');
  Verdict(GmCnt = 0, 'GAMERS.DLL n''est pas appele par la demonstration');
  For E := 0 To NEV - 1 Do RecVal[E] := RvSave[E];
  { une touche rend la main }
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  Verdict((AutoAll = 0) And (DmSaved = 0) And (NHum = 2) And (NCpu = 4) And (NComp = 6) And (CmName[0] = 'Alice') And (CmG[0] = 1) And
    (MedG[CmCtry[0]] = 1) And (Res[CurE * MAXC] = 1234) And (EvPos = 2) And (CurE = EvList[2]) And (Mode = GM_STAND) And
    (GmId = 7) And (Reported = 0) And (Seed = Seed0), 'une touche rend la main : competition du joueur retrouvee (epreuve 3, classement)');
  { un clic pendant une tentative du joueur : l'epreuve reprend a son debut }
  ShowIntro;
  StartAttempt;
  Command(CM_DEMO);
  For K := 1 To 400 Do FlowStep;
  MouseDown(0);
  Verdict((AutoAll = 0) And (Mode = GM_INTRO) And (EvPos = 2) And (CurE = EvList[2]) And (CmHum[0] = 1) And (CmG[0] = 1),
    'un clic rend la main : tentative commencee, l''epreuve ' + EvShort[CurE] + ' reprend a son debut');
  { une commande du menu }
  Command(CM_DEMO);
  Command(CM_NEW);
  Verdict((AutoAll = 0) And (Mode = GM_REG) And (NHum = 2) And (NCpu = 4), 'Nouvelle competition arrete la demonstration (inscription : 2 joueurs, 4 athletes)');
  Command(CM_DEMO);
  Command(CM_DEMO);
  Verdict((AutoAll = 0) And (Mode = GM_REG), 'Partie -> Demonstration une seconde fois : retour a l''inscription');
  { depuis l'ecran titre : un tour complet, puis le suivant }
  GoTitleScreen;
  D0 := Diff; N0 := IniNW; DmEvents := 0;
  Command(CM_DEMO);
  Seed1 := Seed; E0 := EvList[0];
  Command(CM_D0 + (D0 + 1) Mod 3);
  Verdict((AutoAll = 1) And (DmIniPend = 1), 'Options -> niveau pendant la demonstration : elle continue');
  DemoRun(NEV, 400000, St, Pod);
  Verdict((DmEvents >= NEV) And (Pod >= NEV - 1), 'tour complet : ' + IStr(NEV) + ' epreuves, ' + IStr(Pod) + ' podiums en ' + IStr(St) +
    ' pas (' + IStr(St * STEPMS Div 60000) + ' min)');
  St := 0;
  While (DmCycle < 2) And (St < 20000) And (AutoAll <> 0) Do
  Begin
    FlowTick;
    Inc(St);
  End;
  Verdict((DmCycle = 2) And (Mode = GM_INTRO) And (Seed <> Seed1) And (EvList[0] <> E0) And (NComp = 8),
    'boucle : medailles et cloture en ' + IStr(St) + ' pas, puis tour 2 (autre graine, commence par ' + EvShort[EvList[0]] + ')');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ESC Shl 16));
  Verdict((AutoAll = 0) And (Mode = GM_TITLE) And (InComp = 0) And (IniNW = N0 + 1) And (Diff = (D0 + 1) Mod 3),
    'Echap rend la main : ecran titre ; le niveau choisi est ecrit dans WINTER.INI a la fin');
  Diff := D0;
  SaveIni;
  TestGm := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; GmId := -1; Reported := 1;
  PlName[0] := 'Joueur 1'; PlName[1] := 'Joueur 2';
  ClearResults;
End;

Procedure RunTests;
Var E, K, Sv, C, D, Sv2, Sv3 : LongInt; Ok : Boolean; SvN : String;
Begin
  TOk := 0; TBad := 0;
  Log('');
  Log('LES JEUX D''HIVER /TEST (graine ' + IStr(Seed) + ')');
  Log('Fichier des records : ' + IniPath);
  TestField;
  For E := 0 To NEV - 1 Do TestEvent(E);
  TestRules;
  TestWinter2;
  { podium et medailles : resultats de toutes les epreuves }
  Log('');
  Log('Classement et medailles');
  TestField;
  For E := 0 To NEV - 1 Do
  Begin
    CurE := E;
    VSeed := Seed + E * 31;
    EvBuild(E);
    For K := 0 To NComp - 1 Do
    Begin
      EvSim(K);
      Res[E * MAXC + K] := EvVal; ResOk[E * MAXC + K] := EvOk; ResDone[E * MAXC + K] := 1;
    End;
    RankEvent(E);
    AwardMedals(E);
    Log('  ' + EvShort[E] + ' : 1. ' + CCode[CmCtry[Rank[0]]] + ' ' + ValStr(E, Res[E * MAXC + Rank[0]]) +
        '  2. ' + CCode[CmCtry[Rank[1]]] + '  3. ' + CCode[CmCtry[Rank[2]]]);
  End;
  MedalOrder;
  D := 0;
  For K := 0 To NCTRY - 1 Do D := D + MedG[K] + MedS[K] + MedB[K];
  Verdict(D >= NEV * 3 - 3, IStr(D) + ' medailles distribuees pour ' + IStr(NEV) + ' epreuves');
  For K := 0 To MinI(4, MtN - 1) Do
    Log('    ' + IStr(K + 1) + '. ' + CName[MtOrd[K]] + ' : ' + IStr(MedG[MtOrd[K]]) + ' or, ' + IStr(MedS[MtOrd[K]]) + ' argent, ' +
        IStr(MedB[MtOrd[K]]) + ' bronze');
  Ok := True;
  For K := 1 To MtN - 1 Do
    If MedG[MtOrd[K]] > MedG[MtOrd[K - 1]] Then Ok := False;
  Verdict(Ok, 'tableau des medailles trie par l''or');
  { records : ecriture puis relecture de WINTER.INI }
  Log('');
  Log('Records du monde (WINTER.INI)');
  Sv := RecVal[E_GS]; SvN := RecName[E_GS]; C := RecCtry[E_GS]; D := RecDate[E_GS];
  RecVal[E_GS] := 6543; RecName[E_GS] := 'Essai'; RecCtry[E_GS] := 7; RecDate[E_GS] := 20261212;
  SaveIni;
  ResetRecords;
  Ok := LoadIni;
  Verdict(Ok And (RecVal[E_GS] = 6543) And (RecName[E_GS] = 'Essai') And (RecCtry[E_GS] = 7) And (RecDate[E_GS] = 20261212),
    'record ecrit puis relu : ' + ValStr(E_GS, RecVal[E_GS]) + ' ' + RecName[E_GS] + ' ' + CCode[RecCtry[E_GS]] + ' ' + DateStr(RecDate[E_GS]));
  RecVal[E_GS] := Sv; RecName[E_GS] := SvN; RecCtry[E_GS] := C; RecDate[E_GS] := D;
  { records des epreuves 11 et 12 (cles R11 et R12) }
  Sv2 := RecVal[E_CURL]; Sv3 := RecVal[E_SNOW];
  RecVal[E_CURL] := 25810; RecVal[E_SNOW] := 962;
  SaveIni;
  ResetRecords;
  Ok := LoadIni;
  Verdict(Ok And (RecVal[E_CURL] = 25810) And (RecVal[E_SNOW] = 962),
    'records R11 et R12 relus : ' + ValStr(E_CURL, RecVal[E_CURL]) + ' ; ' + ValStr(E_SNOW, RecVal[E_SNOW]));
  RecVal[E_CURL] := Sv2; RecVal[E_SNOW] := Sv3;
  SaveIni;
  TestDemo;
  Log('');
  Log('LES JEUX D''HIVER /TEST : ' + IStr(TOk + TBad) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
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


{ ==================================================================== }
{ Mesure (/BENCH) : resultats sur COM1                                  }
{ ==================================================================== }
{ Sans fenetre ni attente : l'ordinateur joue (graine fixe) ; on fait N
  pas de la ceremonie d'ouverture, puis N pas de chacune des douze
  epreuves (la tentative d'un athlete de l'ordinateur, suivie des
  resultats, du classement et du podium si le temps le permet). Chaque
  pas est suivi du dessin complet de l'image (FlowDraw). Le programme
  ecrit le temps de simulation et de dessin de chaque partie et une
  empreinte des images : deux versions du programme doivent donner les
  memes empreintes. }

Function FbSum : LongInt;
Var I, S : LongInt; P : PLong;
Begin
  S := 0;
  P := @Fb;
  For I := 0 To SizeOf(Fb) Div 4 - 1 Do
  Begin
    S := S * 31 + P^;
    P := Pointer(LongInt(P) + 4);
  End;
  FbSum := S;
End;

Function HexL(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  HexL := S;
End;

Var
  BnStep, BnDraw, BnSumAll : LongInt;

Procedure BnRun(N : LongInt; Nm : String);
Var K, T, TS, TD, Sum : LongInt;
Begin
  TS := 0; TD := 0; Sum := 0;
  For K := 1 To N Do
  Begin
    T := NowMs;
    FlowStep;
    TS := TS + NowMs - T;
    T := NowMs;
    FlowDraw;
    TD := TD + NowMs - T;
    Sum := Sum * 7 + FbSum;
  End;
  BnStep := BnStep + TS; BnDraw := BnDraw + TD;
  BnSumAll := BnSumAll * 13 + Sum;
  Log('BENCH ' + Nm + ' : simulation ' + IStr(TS) + ' ms, dessin ' + IStr(TD) + ' ms, empreinte ' + HexL(Sum));
End;

Procedure RunBench(N : LongInt);
Var K, T, TAll : LongInt;
Begin
  TAll := NowMs;
  Log('LES JEUX D''HIVER /BENCH (graine ' + IStr(Seed) + ', ' + IStr(N) + ' pas par partie)');
  LoadFont;
  T := NowMs;
  FlakesInit;
  MakeSprites;
  Log('BENCH preparation : ' + IStr(NowMs - T) + ' ms');
  BnStep := 0; BnDraw := 0; BnSumAll := 0;
  AutoAll := 1; NHum := 0; NCpu := 8; CmpMode := M_ALL;
  For K := 0 To NEV - 1 Do EvSel[K] := 1;
  BuildCompetitors;
  ClearResults;
  EvCount := NEV;
  For K := 0 To NEV - 1 Do EvList[K] := K;
  EvPos := 0; InComp := 1; ShowRet := 0;
  Mode := GM_CEREM; ModeT := 0; Started := 1;
  CeremInit;
  BnRun(N, 'ceremonie');
  For K := 0 To NEV - 1 Do
  Begin
    EvPos := K;
    PrepareEvent;
    StartAttempt;
    BnRun(N, EvShort[K]);
  End;
  Log('BENCH total : simulation ' + IStr(BnStep) + ' ms, dessin ' + IStr(BnDraw) + ' ms, empreinte ' + HexL(BnSumAll));
  Log('LES JEUX D''HIVER /BENCH : total ' + IStr(NowMs - TAll) + ' ms');
End;

Var
  Flg, ScW, ScH, FrW, FrH, M, K, E, X, Y, StartEv, BenchN : LongInt;
  SeedArg : Boolean;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Today := (Dt[6] + Dt[7] * 256) * 10000 + Dt[5] * 100 + Dt[4];
  If Today < 20000101 Then Today := 20261212;
  Client := 0; Frame := 0; Frm := 0; DMode := 0; ClipAll;
  SoundOn := 1; MusicOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; AutoAll := 0;
  DmCycle := 0; DmSaved := 0; DmIniPend := 0; DmEvents := 0; GmCnt := 0; TestGm := 0; IniNW := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; MusKind := MU_NONE; MusEnd := 0;
  MdmFn := 0; FontH := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; Reported := 1;
  PadOk := 0; GpMod := 0; PadUse := 1; PadVib := 1; PadConn := 0; PadPrev := 0; RumbleT := 0;
  Mode := GM_TITLE; Paused := 0; TSel := 0; BgKind := 0; StartEv := -1; BenchN := 0; SeedArg := False; Diff := 1; InComp := 0; ShowRet := 0;
  NHum := 1; NCpu := 7; CmpMode := M_ALL; Demo := 0; MsgT := 0; BigT := 0; NeedDraw := 1; FpsT := 0; FpsN := 0; Fps := 0;
  SprTop := 0; Headless := 0; SkTileOk := 0; EvBgK := 0; GsTileOk := 0; BoMapOk := 0; JpOk := 0; CuTileOk := 0;
  For K := 0 To 7 Do
  Begin
    PlName[K] := 'Joueur ' + IStr(K + 1);
    PlCtry[K] := (K * 5) Mod NCTRY;
  End;
  RegDefaults;
  ResetRecords;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then
    Begin
      Val(Copy(S, 7, 20), Seed, E);
      SeedArg := True;
    End;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/EVENT:') Then
    Begin
      Val(Copy(S, 8, 20), StartEv, E);
      If (E <> 0) Or (StartEv < 1) Or (StartEv > NEV) Then StartEv := -1 Else StartEv := StartEv - 1;
    End;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then BenchN := 150;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/BENCH:') Then
    Begin
      Val(Copy(S, 8, 20), BenchN, E);
      If (E <> 0) Or (BenchN < 1) Then BenchN := 150;
    End;
  End;
  If (BenchN > 0) And Not SeedArg Then Seed := 12345;
  VSeed := Seed;
  InitSin;
  InitSqrt;
  InitPalette;
  ApplyPal;
  IniPathSet;
  If LoadIni Then;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  If BenchN > 0 Then
  Begin
    SoundOn := 0; MusicOn := 0;
    RunBench(BenchN);
    Halt(0);
  End;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  If PlayerNm <> '' Then;
  GmLoad;
  If (PlayerNm <> '') And (PlName[0] = 'Joueur 1') Then PlName[0] := PlayerNm;
  If PadUse <> 0 Then PadLoad;
  If PadOk = 0 Then PadUse := 0;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  HdrInit(LongInt(@Bmi), SCRW, SCRH);
  FlakesInit;
  MakeSprites;
  If AutoAll <> 0 Then
  Begin
    AutoAll := 0;
    StartDemo;
  End
  Else If StartEv >= 0 Then
  Begin
    CmpMode := M_ONE; NHum := 1; NCpu := 5;
    For K := 0 To NEV - 1 Do EvSel[K] := Ord(K = StartEv);
    BuildCompetitors; ClearResults;
    EvList[0] := StartEv; EvCount := 1; EvPos := 0; InComp := 1;
    ShowIntro;
  End
  Else GoTitleScreen;
  Dummy := WinRegisterClass(Hab, Z('WINTER'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('WINTER'), Z2(GameName), 0, 0, 0, LongInt(@Client));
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
  SetTitle;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  MusicStop;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
