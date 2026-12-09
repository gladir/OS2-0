{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FERME - Histoire de petite ferme, jeu de ferme en 3D
                pour le Presentation Manager d'OS2-Zero.
}

{ Histoire de petite ferme
  ------------------------

  Le joueur reprend une petite ferme a Clairvallon. La partie se gagne quand
  la ferme vaut 25 000 $ ; une suite d'objectifs (affiches en haut de la vue)
  guide la progression : arracher les herbes, labourer, semer, arroser,
  recolter, vendre au kiosque, construire les usines, acheter des parcelles,
  embaucher, pecher...

  Monde
    Une carte de 96 x 96 cases (TS = 256 unites par case) : la ferme et ses
    champs (21 parcelles de 8 x 8 : une au depart, a defricher, les autres a
    acheter, dont des forets), le kiosque a legumes au bord de la route, la
    rangee des usines (moulin, cuisine, boulangerie, machine a mais souffle,
    conserverie), le village (graineterie, banque, auberge, mairie, maisons)
    et le lac avec son ponton et sa chaloupe. Chaque case a un sol (TGr), un
    objet (TOb : herbe, pierre, arbre, souche, cloture, batiment...), une
    culture (TCrop, TCp : avance de la pousse, TWet : arrosee).

  Rendu 3D (logiciel, en entiers, sans virgule flottante)
    Camera aux trois quarts qui suit le fermier, tourne (Pg.Prec/Pg.Suiv) et
    zoome (+/-). Les modeles sont faits de primitives (boites, cylindres,
    tours, spheres, feuilles, brins) projetees en triangles et remplies avec
    un tampon de profondeur, un ombrage par face ou de Gouraud et un reflet.
    La palette a 32 matieres de 7 teintes ; l'heure du jour et la pluie
    changent la lumiere. Les arbres lointains sont simplifies. Le rendu est
    fait en basse resolution puis agrandi, avec un contour noir de dessin
    anime, et l'image est copiee par GpiDrawBits (aucun scintillement).

  Cultures
    Ble, carottes, tomates, laitue, concombres, echalotes, mais, brocoli,
    choux, aubergines, poivrons, fraises, citrouilles et pommes (pommiers).
    Chaque culture a ses stades (graine, pousse, plant, en fleur, mure) et un
    modele detaille ; les produits recoltes ont une icone de 32 x 32 points
    ombree (sac, grange, etal, bulles des clients, boutique) et leur caisse
    sur le dos du fermier ou a l'etal.

  Economie
    Argent, experience et niveaux (ce qui se debloque), graineterie
    (graines, outils, batiments, parcelles), ameliorations du sac, de
    l'arrosoir, de la hache, de la pioche, des bottes et de l'etal, usines
    a minuterie (recettes : farine, pain, sauce, soupe, tarte, mais souffle,
    confiture, cornichons, jus...), clients du kiosque (file, bulle de ce
    qu'ils veulent, client presse a l'etoile qui paie 50 % de plus),
    commandes des villageois, banque (pret a 3 % par jour, epargne a 1 %),
    ouvriers (recolteur, arroseur, porteur), auberge qui achete les plats et
    les poissons. Enregistrement dans FERME.SAV.

  Commandes
    Fleches, ZQSD ou WASD : marcher ; Espace : agir (l'outil choisi, ou le
    plus utile en mode Main) ; Tab : outil suivant ; 1 a 7 : outils ; G, H :
    graine suivante, precedente ; B : boutique ; I : inventaire ; O :
    objectifs ; P : pause ; C : camera par defaut ; souris :
    clic sur une case (le fermier y va et agit), sur un batiment ou un
    villageois ; bouton 2 : arreter ; manette (GAMEPAD.DLL) en option.

  Parametres
    /SEED:n    graine du hasard
    /AUTO      demonstration : le fermier joue seul
    /NOSOUND   sans les sons
    /TEST      essais automatiques (resultats sur COM1), puis fin

  GAMERS.DLL (records), GAMEPAD.DLL (manette) et MDM.DLL (sons) sont
  facultatives : chargees par DosLoadModule, le jeu fonctionne sans elles.
}

Program FERME;

{$R-,S-,I-}

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_ERASEBACKGROUND = $004F; WM_MOUSEMOVE = $0070;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F9 = $28;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

  { fenetre : vue 3D, panneau de droite, barre d'outils, barre d'etat }
  CWant = 632; CHWant = 402;
  OX = 4; OY = 4; VW = 448; VH = 320;
  PX0 = 460; PW = 168; PH = 320;
  TBX = 4; TBY = 330; TBW = 624; TBH = 44;
  MaxRW = 448; MaxRH = 320; MaxRP = MaxRW * MaxRH;

  { carte }
  MW = 96; MH = 96; MN = MW * MH;
  TS = 256;                       { une case = 256 unites du monde }

  { sols }
  G_GRASS = 0; G_WILD = 1; G_PATH = 2; G_SOIL = 3; G_WATER = 4; G_SAND = 5; G_PLANK = 6; G_COBBLE = 7;
  G_FLOOR = 8; G_DEEP = 9;
  { objets poses sur une case }
  O_NONE = 0; O_WEED = 1; O_ROCK = 2; O_BIGROCK = 3; O_STUMP = 4; O_TREE = 5; O_PINE = 6; O_APPLE = 7;
  O_BUSH = 8; O_FENCE = 9; O_FLOWER = 10; O_BLD = 11; O_SIGN = 12; O_WELL = 13; O_GATE = 14; O_LAMP = 15;
  O_CRATE = 16; O_BORDER = 17; O_REED = 18; O_BENCH = 19; O_FOUNT = 20; O_POST = 21; O_SAPLING = 22;

  { materiaux : rampes de 7 teintes (0 sombre ... 5 clair, 6 reflet) }
  NSH = 7;
  M_GRASS = 0; M_WILD = 1; M_DIRT = 2; M_SOIL = 3; M_WATER = 4; M_SAND = 5; M_WOOD = 6; M_BARK = 7;
  M_FOLI = 8; M_ROCK = 9; M_ROOF = 10; M_WALL = 11; M_SLATE = 12; M_SKIN = 13; M_STRAW = 14; M_RED = 15;
  M_DENIM = 16; M_SUIT = 17; M_WHITE = 18; M_LEAF = 19; M_LEAFD = 20; M_LEAFB = 21; M_PALE = 22;
  M_TOMATO = 23; M_ORANGE = 24; M_YELLOW = 25; M_PURPLE = 26; M_COPPER = 27; M_LEATHER = 28; M_METAL = 29;
  M_TEAL = 30; M_PINK = 31;
  NMAT = 32;
  { couleurs de l'interface (apres les rampes) }
  C_BLACK = 224; C_WHITE = 225; C_GRAY = 226; C_DGRAY = 227; C_LGRAY = 228; C_TITLE = 229; C_CREAM = 230;
  C_TEXT = 231; C_RED = 232; C_GREEN = 233; C_GOLD = 234; C_GOLD2 = 235; C_OUT = 236; C_SHADOW = 237;
  C_SKY = 238; C_SEL = 239; C_XP = 240; C_WBAR = 241; C_ORANGE = 242; C_BROWN = 243; C_PAPER = 244;
  C_DIM = 245; C_GREENDK = 246; C_RAIN = 247; C_SMOKE = 248; C_BLUEL = 249; C_PAPER2 = 250; C_MAPBG = 251;
  C_TITLE2 = 252; C_PINKUI = 253; C_VIOLET = 254; C_KEY = 255;

  { objets de l'inventaire }
  NCROP = 14;
  I_BLE = 0; I_CAROTTE = 1; I_TOMATE = 2; I_LAITUE = 3; I_CONCOMBRE = 4; I_ECHALOTE = 5; I_MAIS = 6;
  I_FRAISE = 7; I_CHOU = 8; I_BROCOLI = 9; I_POIVRON = 10; I_AUBERGINE = 11; I_CITROUILLE = 12; I_POMME = 13;
  I_FARINE = 14; I_PAIN = 15; I_SAUCE = 16; I_SOUPE = 17; I_SALADE = 18; I_CAROFOUR = 19; I_TARTE = 20;
  I_POPCORN = 21; I_CONFITURE = 22; I_CORNICHON = 23; I_JUS = 24; I_RATATOUILLE = 25;
  I_POISSON = 26; I_BOIS = 27; I_PIERRE = 28;
  NITEM = 29;
  { icones supplementaires (apres les objets) }
  IC_AUTO = 29; IC_HACHE = 30; IC_PIOCHE = 31; IC_HOUE = 32; IC_GRAINE = 33; IC_ARROSOIR = 34; IC_FAUCILLE = 35;
  IC_PIECE = 36; IC_ETOILE = 37; IC_SAC = 38; IC_CADENAS = 39; IC_OUVRIER = 40; IC_BANQUE = 41; IC_MAISON = 42;
  IC_CANNE = 43; IC_PARCELLE = 44;
  NICON = 45;
  ISZ = 32;                       { icones de 32 x 32 points }

  { outils }
  T_AUTO = 0; T_HACHE = 1; T_PIOCHE = 2; T_HOUE = 3; T_GRAINE = 4; T_ARROSOIR = 5; T_FAUCILLE = 6;
  NTOOL = 7;

  ItemName : Array[0..NITEM - 1] Of String[24] = (
    'Bl'#130, 'Carotte', 'Tomate', 'Laitue', 'Concombre', #144'chalote', 'Ma'#139's', 'Fraise', 'Chou',
    'Brocoli', 'Poivron', 'Aubergine', 'Citrouille', 'Pomme', 'Farine', 'Pain', 'Sauce tomate',
    'Soupe au chou', 'Salade compos'#130'e', 'Carottes au four', 'Tarte '#133' la citrouille',
    'Ma'#139's souffl'#130, 'Confiture de fraises', 'Cornichons', 'Jus de pomme', 'Ratatouille',
    'Poisson', 'Bois', 'Pierre');
  ItemPlur : Array[0..NITEM - 1] Of String[24] = (
    'bl'#130, 'carottes', 'tomates', 'laitues', 'concombres', #130'chalotes', 'ma'#139's', 'fraises', 'choux',
    'brocolis', 'poivrons', 'aubergines', 'citrouilles', 'pommes', 'sacs de farine', 'pains',
    'sauces tomate', 'soupes au chou', 'salades', 'plats de carottes', 'tartes', 'ma'#139's souffl'#130's',
    'pots de confiture', 'bocaux de cornichons', 'jus de pomme', 'ratatouilles', 'poissons', 'b'#150'ches',
    'pierres');
  { prix de vente de base au kiosque ($) }
  ItemPrice : Array[0..NITEM - 1] Of LongInt = (
    5, 8, 12, 9, 14, 11, 16, 15, 18, 20, 22, 24, 32, 10,
    22, 60, 55, 70, 60, 62, 98, 45, 88, 66, 48, 115, 26, 4, 6);
  { cultures : prix de la graine, temps de pousse (s), XP, niveau requis }
  SeedPrice : Array[0..NCROP - 1] Of LongInt = (2, 3, 5, 3, 6, 4, 7, 6, 8, 9, 10, 11, 14, 60);
  GrowSec : Array[0..NCROP - 1] Of LongInt = (36, 45, 66, 40, 75, 54, 84, 70, 96, 104, 112, 120, 150, 170);
  CropXP : Array[0..NCROP - 1] Of LongInt = (2, 3, 4, 3, 5, 4, 6, 5, 7, 7, 8, 8, 11, 6);
  CropLv : Array[0..NCROP - 1] Of LongInt = (1, 1, 2, 1, 3, 4, 3, 2, 4, 5, 5, 6, 6, 7);
  CropYield : Array[0..NCROP - 1] Of LongInt = (2, 2, 3, 1, 2, 2, 2, 3, 1, 1, 2, 2, 1, 4);

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  ArgBuf : Array[0..511] Of Byte;
  Seed, TestMode, AutoAll, SoundOn, Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs : LongInt;
  SinT : Array[0..1023] Of LongInt;

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec espaces entre les milliers : 12 500 }
Function NStr(V : LongInt) : String;
Var S, R : String; N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V); R := '';
  N := 0;
  While Length(S) > 0 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[Length(S)] + R;
    Delete(S, Length(S), 1);
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  NStr := R;
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ hachage d'une case (decor stable, sans changer le hasard du jeu) }
Function Hash(X, Y, K : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := (X * 73856093) Xor (Y * 19349663) Xor (K * 83492791);
  H := (H Xor (H Shr 13)) * 1274126177;
  H := H Xor (H Shr 16);
  Hash := H And $7FFF;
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

{ sinus sur 1024 pas par tour, resultat sur 16384 (approximation de
  Bhaskara, a 0,2 % pres : aucune virgule flottante) }
Procedure InitSin;
Var K, T, Num : LongInt;
Begin
  For K := 0 To 511 Do
  Begin
    T := K;
    Num := T * (512 - T);
    SinT[K] := (Num * 16384) Div ((1310720 - 4 * Num) Div 16);
    SinT[K + 512] := -SinT[K];
  End;
  SinT[0] := 0; SinT[256] := 16384; SinT[512] := 0; SinT[768] := -16384;
End;

Function ISin(A : LongInt) : LongInt;
Begin
  ISin := SinT[A And 1023];
End;

Function ICos(A : LongInt) : LongInt;
Begin
  ICos := SinT[(A + 256) And 1023];
End;

{ angle (1024 pas) du vecteur (Dx, Dz) ; 0 = nord (-z), 256 = est (+x) }
Function Angle(Dx, Dz : LongInt) : LongInt;
Var Ax, Az, A, T : LongInt;
Begin
  Ax := AbsI(Dx); Az := AbsI(Dz);
  If (Ax = 0) And (Az = 0) Then
  Begin
    Angle := 0;
    Exit;
  End;
  { octant : atan(t) ~ (pi/4) t + 0,273 t (1 - t), a 0,004 radian pres }
  If Ax <= Az Then T := (Ax * 256) Div Az Else T := (Az * 256) Div Ax;
  A := T Div 2 + (89 * T * (256 - T)) Div 131072;
  If Ax > Az Then A := 256 - A;
  { A : angle depuis le nord vers l'est, de 0 a 256 dans le quadrant }
  If (Dx >= 0) And (Dz <= 0) Then Angle := A And 1023
  Else If (Dx >= 0) And (Dz > 0) Then Angle := (512 - A) And 1023
  Else If (Dx < 0) And (Dz > 0) Then Angle := (512 + A) And 1023
  Else Angle := (1024 - A) And 1023;
End;

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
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
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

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

Procedure PadQuiet; Forward;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
End;

{ appel d'une fonction d'une DLL par son adresse : quatre parametres
  sont toujours empiles et ESP est remis en place apres l'appel }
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
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Const
  GameName = 'Histoire de petite ferme';

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId : LongInt;
  PlayerNm : String;
  { GAMEPAD.DLL }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
  GpSt : Array[0..15] Of LongInt;
  GpInf : Array[0..511] Of Byte;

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
  If R < 0 Then R := 0;
  GmBest := R;
End;

{ ==================================================================== }
{ Manette de jeu (GAMEPAD.DLL)                                          }
{ ==================================================================== }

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

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Const
  SndRate = 11025;
  SN_CHOP = 0; SN_FALL = 1; SN_PULL = 2; SN_ROCK = 3; SN_PLOW = 4; SN_SEED = 5; SN_WATER = 6; SN_HARV = 7;
  SN_COIN = 8; SN_LEVEL = 9; SN_ERR = 10; SN_SPLASH = 11; SN_BITE = 12; SN_DONE = 13; SN_QUEST = 14;
  SN_START = 15; SN_STEP = 16; SN_BUY = 17;
  NSND = 18;

Var
  SndBuf : Array[0..59999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSND - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;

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

{ ton (onde carree adoucie) de F1 a F2 Hz, ajoute a la suite du son N }
Procedure AddTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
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

{ bruit (Hold : nombre d'echantillons gardes, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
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
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To NSND - 1 Do SndLen[K] := 0;
  SndPrio := 2; AddNoise(SN_CHOP, 45, 90, 2); AddTone(SN_CHOP, 300, 180, 40, 40);
  SndPrio := 4; AddNoise(SN_FALL, 120, 60, 5); AddNoise(SN_FALL, 260, 95, 9); AddTone(SN_FALL, 90, 50, 200, 60);
  SndPrio := 1; AddNoise(SN_PULL, 70, 50, 1); AddTone(SN_PULL, 500, 900, 40, 30);
  SndPrio := 2; AddTone(SN_ROCK, 1800, 1500, 35, 50); AddNoise(SN_ROCK, 50, 70, 1); AddTone(SN_ROCK, 1500, 1300, 40, 30);
  SndPrio := 1; AddNoise(SN_PLOW, 110, 60, 4);
  SndPrio := 1; AddTone(SN_SEED, 900, 1300, 35, 35); AddTone(SN_SEED, 1300, 1500, 30, 25);
  SndPrio := 1; AddNoise(SN_WATER, 180, 40, 1);
  SndPrio := 2; AddTone(SN_HARV, 400, 900, 50, 50); AddTone(SN_HARV, 900, 1200, 60, 40);
  SndPrio := 3; AddTone(SN_COIN, 1568, 1568, 60, 50); AddTone(SN_COIN, 2093, 2093, 150, 50);
  SndPrio := 5; AddTone(SN_LEVEL, 523, 523, 110, 55); AddTone(SN_LEVEL, 659, 659, 110, 55);
  AddTone(SN_LEVEL, 784, 784, 110, 55); AddTone(SN_LEVEL, 1047, 1047, 300, 60);
  SndPrio := 2; AddTone(SN_ERR, 180, 160, 140, 50);
  SndPrio := 2; AddNoise(SN_SPLASH, 160, 70, 2); AddTone(SN_SPLASH, 400, 200, 60, 25);
  SndPrio := 4; AddTone(SN_BITE, 1200, 1200, 50, 50); AddSilence(SN_BITE, 40); AddTone(SN_BITE, 1200, 1200, 50, 50);
  AddSilence(SN_BITE, 40); AddTone(SN_BITE, 1400, 1400, 70, 50);
  SndPrio := 3; AddTone(SN_DONE, 1319, 1319, 80, 45); AddTone(SN_DONE, 1760, 1760, 180, 45);
  SndPrio := 5; AddTone(SN_QUEST, 784, 784, 90, 50); AddTone(SN_QUEST, 988, 988, 90, 50);
  AddTone(SN_QUEST, 1175, 1175, 90, 50); AddTone(SN_QUEST, 1568, 1568, 260, 55);
  SndPrio := 4; AddTone(SN_START, 392, 392, 90, 50); AddTone(SN_START, 523, 523, 90, 50);
  AddTone(SN_START, 659, 659, 90, 50); AddTone(SN_START, 784, 784, 200, 55);
  SndPrio := 0; AddNoise(SN_STEP, 25, 25, 3);
  SndPrio := 3; AddTone(SN_BUY, 1047, 1047, 60, 45); AddTone(SN_BUY, 1319, 1319, 100, 45);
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

{ ==================================================================== }
{ Palette : rampes de teintes de chaque materiau                        }
{ ==================================================================== }

Const
  { couleur de base de chaque materiau (RVB) }
  MatRGB : Array[0..NMAT - 1] Of LongInt = (
    $5CB83C,  { herbe vive }
    $8AA246,  { friche }
    $C89A62,  { chemin de terre }
    $7A4E2C,  { terre labouree }
    $3E8EDC,  { eau }
    $EAD49A,  { sable }
    $C8945A,  { bois clair }
    $6E4628,  { ecorce }
    $3E9A34,  { feuillage }
    $9A9CA4,  { roche }
    $D2423A,  { toit rouge }
    $F2E6CC,  { mur creme }
    $5A6C9A,  { ardoise }
    $F2C49A,  { peau }
    $F0CC5A,  { paille, ble }
    $C8283A,  { chemise rouge }
    $3A64B4,  { jean }
    $3A3C48,  { complet sombre }
    $F4F4F0,  { blanc }
    $48B040,  { feuille de culture }
    $1E6A2A,  { vert fonce (concombre, citrouille) }
    $3E8C82,  { vert bleute (brocoli, chou) }
    $B4DC78,  { vert pale (laitue, tiges) }
    $EE2A1E,  { tomate }
    $F4821A,  { orange (carotte, citrouille) }
    $FAD232,  { jaune (mais, fleurs) }
    $5A2A6E,  { aubergine }
    $C47A5A,  { cuivre (echalote) }
    $7C4A26,  { cuir }
    $8EA0B0,  { metal }
    $2AA0A0,  { sarcelle }
    $F07AA6); { rose }
  { reflet speculaire plus ou moins fort }
  MatGloss : Array[0..NMAT - 1] Of LongInt = (
    0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 0, 0, 1, 0, 1, 2, 1, 1, 3, 2, 2, 3, 2, 2, 3, 1, 1);

Var
  Pal, PalBase : Array[0..255] Of LongInt;
  Bmi, BmiP, BmiT : Array[0..16 + 256 * 4 - 1] Of Byte;
  DarkT : Array[0..255] Of Byte;
  MapCol : Array[0..NMAT - 1] Of Byte;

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

Function Scale(C, N, D : LongInt) : LongInt;
Begin
  Scale := RGB(((C Shr 16) And 255) * N Div D, ((C Shr 8) And 255) * N Div D, (C And 255) * N Div D);
End;

Procedure HdrInit(A, W, H : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do WrB(A + K, 0);
  WrL(A, 16); WrL(A + 4, W); WrL(A + 8, H);
  WrW(A + 12, 1); WrW(A + 14, 8);
End;

Procedure PalToBmi;
Var K, A1, A2, A3 : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    A1 := LongInt(@Bmi) + 16 + K * 4; A2 := LongInt(@BmiP) + 16 + K * 4; A3 := LongInt(@BmiT) + 16 + K * 4;
    WrB(A1, Pal[K] And 255); WrB(A1 + 1, (Pal[K] Shr 8) And 255); WrB(A1 + 2, (Pal[K] Shr 16) And 255);
    WrB(A2, PalBase[K] And 255); WrB(A2 + 1, (PalBase[K] Shr 8) And 255); WrB(A2 + 2, (PalBase[K] Shr 16) And 255);
    WrB(A3, PalBase[K] And 255); WrB(A3 + 1, (PalBase[K] Shr 8) And 255); WrB(A3 + 2, (PalBase[K] Shr 16) And 255);
  End;
End;

{ rampe d'un materiau : ombre bleutee -> couleur -> eclaircie -> reflet }
Procedure MakeRamp(M, C : LongInt);
Var Dk, K : LongInt;
Begin
  Dk := Mix(Scale(C, 30, 100), $14183C, 25, 100);
  For K := 0 To 4 Do PalBase[M * NSH + K] := Mix(Dk, C, K + 1, 5);
  PalBase[M * NSH] := Mix(Dk, C, 1, 8);
  PalBase[M * NSH + 1] := Mix(Dk, C, 3, 8);
  PalBase[M * NSH + 2] := Mix(Dk, C, 5, 8);
  PalBase[M * NSH + 3] := Mix(Dk, C, 7, 8);
  PalBase[M * NSH + 4] := C;
  PalBase[M * NSH + 5] := Mix(C, $FFFFF0, 22, 100);
  PalBase[M * NSH + 6] := Mix(C, $FFFFFF, 30 + 15 * MatGloss[M], 100);
End;

Procedure InitPal;
Var K, S : LongInt;
Begin
  For K := 0 To 255 Do PalBase[K] := 0;
  HdrInit(LongInt(@Bmi), VW, VH); HdrInit(LongInt(@BmiP), PW, PH); HdrInit(LongInt(@BmiT), TBW, TBH);
  For K := 0 To NMAT - 1 Do MakeRamp(K, MatRGB[K]);
  PalBase[C_BLACK] := $000000; PalBase[C_WHITE] := $FFFFFF; PalBase[C_GRAY] := $CCCCCC;
  PalBase[C_DGRAY] := $808080; PalBase[C_LGRAY] := $E6E6E6; PalBase[C_TITLE] := $00007C;
  PalBase[C_CREAM] := $FFFCE8; PalBase[C_TEXT] := $101010; PalBase[C_RED] := $D01818; PalBase[C_GREEN] := $1C9A2C;
  PalBase[C_GOLD] := $F6C428; PalBase[C_GOLD2] := $B07C10; PalBase[C_OUT] := $1E1A26; PalBase[C_SHADOW] := $000000;
  PalBase[C_SKY] := $9CD0F4; PalBase[C_SEL] := $00007C; PalBase[C_XP] := $6A5ADC; PalBase[C_WBAR] := $3C8CE6;
  PalBase[C_ORANGE] := $F08A1C; PalBase[C_BROWN] := $8A5A2A; PalBase[C_PAPER] := $EEDCB0; PalBase[C_DIM] := $8C8C8C;
  PalBase[C_GREENDK] := $1E5A1E; PalBase[C_RAIN] := $C8DCF0; PalBase[C_SMOKE] := $DCDCDC; PalBase[C_BLUEL] := $A8C8F0;
  PalBase[C_PAPER2] := $C8B080; PalBase[C_MAPBG] := $2A3A2A; PalBase[C_TITLE2] := $4060B0; PalBase[C_PINKUI] := $F4B4C8;
  PalBase[C_VIOLET] := $8040A0; PalBase[C_KEY] := $FF00FF;
  { assombrissement (ombres portees) : deux teintes de moins }
  For K := 0 To 255 Do DarkT[K] := K;
  For K := 0 To NMAT * NSH - 1 Do
  Begin
    S := K Mod NSH;
    If S >= 6 Then DarkT[K] := K - 3 Else If S >= 2 Then DarkT[K] := K - 2 Else DarkT[K] := K - S;
  End;
  For K := 0 To NMAT - 1 Do MapCol[K] := K * NSH + 4;
  For K := 0 To 255 Do Pal[K] := PalBase[K];
  PalToBmi;
End;

{ lumiere du jour sur la vue 3D : Lv de 0 (midi) ; teinte du soir, nuit }
Var
  LightR, LightG, LightB, LightCur : LongInt;

Procedure DayLight(R, G, B : LongInt);
Var K, C : LongInt;
Begin
  If R * 65536 + G * 256 + B = LightCur Then Exit;
  LightCur := R * 65536 + G * 256 + B;
  LightR := R; LightG := G; LightB := B;
  For K := 0 To 255 Do
  Begin
    C := PalBase[K];
    If (K < NMAT * NSH) Or (K = C_SKY) Or (K = C_RAIN) Or (K = C_SMOKE) Or (K = C_OUT) Then
      Pal[K] := RGB(((C Shr 16) And 255) * R Div 256, ((C Shr 8) And 255) * G Div 256, (C And 255) * B Div 256)
    Else Pal[K] := C;
  End;
  PalToBmi;
End;

{ ==================================================================== }
{ Moteur 3D logiciel                                                    }
{ ==================================================================== }

Const
  NEARZ = 48;
  MaxV = 1024;
  FF_DBL = 1; FF_GOUR = 2; FF_FIXED = 4; FF_SHADOW = 8; FF_GROUND = 16; FF_NOCULL = 32;

Var
  { images : rendu (RB), profondeur (ZB : 1/z), objet (IB), vue finale (Fb) }
  RS, RW, RH, RN, Detail, Outline : LongInt;
  RB, IB : Array[0..MaxRP - 1] Of Byte;
  ZB : Array[0..MaxRP - 1] Of LongInt;
  Fb : Array[0..VW * VH - 1] Of Byte;
  EL, ER, ZL, ZR, SL, SR : Array[0..MaxRH] Of LongInt;
  { camera }
  CamTx, CamTy, CamTz, CamA, CamS, CamC, PSn, PCs, CamD, Foc16, CX16, CY16, CamWx, CamWy, CamWz : LongInt;
  LX, LY, LZ, HX, HY, HZ : LongInt;
  { transformation du modele : origine, rotation, echelle (sur 256) }
  MOx, MOy, MOz, MRa, MRc, MRs, MSc : LongInt;
  { sous-repere d'une piece (lathe, feuille) : origine locale, lacet, tangage }
  POx, POy, POz, PYc, PYs, PPc, PPs : LongInt;
  { sommets }
  NV : LongInt;
  WX, WY, WZ, VX, VY, VZ, SX, SY, SZ, VS : Array[0..MaxV - 1] Of LongInt;
  FI : Array[0..31] Of LongInt;
  Q2X, Q2Y, Q2Z, Q2S : Array[0..47] Of LongInt;
  PXa, PYa, PZa, PSa : Array[0..47] Of LongInt;
  CurId, FixShade, NFaces, NPix : LongInt;

{ ---- camera ---- }

Procedure SetRes(S : LongInt);
Begin
  RS := S;
  RW := VW Div S; RH := VH Div S; RN := RW * RH;
  Foc16 := (RW * 7 Div 8) * 16;
  CX16 := RW * 8;
  CY16 := RH * 16 * 54 Div 100;
End;

{ camera : cible (Tx, Ty, Tz), lacet A (1024 pas), tangage P, distance D }
Procedure SetCamera(Tx, Ty, Tz, A, P, D : LongInt);
Var L, Vx, Vy, Vz : LongInt;
Begin
  CamTx := Tx; CamTy := Ty; CamTz := Tz; CamA := A And 1023; CamD := D;
  CamS := ISin(CamA); CamC := ICos(CamA);
  PSn := ISin(P); PCs := ICos(P);
  { position de la camera dans le monde }
  L := D * (PCs Div 4) Div 4096;
  CamWx := Tx - L * CamS Div 16384;
  CamWz := Tz + L * CamC Div 16384;
  CamWy := Ty + D * (PSn Div 4) Div 4096;
  { lumiere du soleil (du sud-ouest, en hauteur), vecteur sur 64 }
  LX := -26; LY := 52; LZ := 28;
  { demi-vecteur lumiere + regard }
  Vx := -(CamS Div 256) * (PCs Div 256) Div 64; Vy := PSn Div 256; Vz := (CamC Div 256) * (PCs Div 256) Div 64;
  HX := LX + Vx; HY := LY + Vy; HZ := LZ + Vz;
  L := ISqrt(HX * HX + HY * HY + HZ * HZ);
  If L > 0 Then
  Begin
    HX := HX * 64 Div L; HY := HY * 64 Div L; HZ := HZ * 64 Div L;
  End;
End;

Procedure ModelAt(X, Y, Z, A, Sc : LongInt);
Begin
  MOx := X; MOy := Y; MOz := Z; MRa := A And 1023; MSc := Sc;
  MRc := ICos(MRa); MRs := ISin(MRa);
End;

Procedure NewId;
Begin
  Inc(CurId);
  If CurId > 255 Then CurId := 2;
End;

{ un sommet du modele (coordonnees locales) : monde, vue, projection }
Function AddV(Lx, Ly, Lz : LongInt) : LongInt;
Var I, Wx_, Wz_, Dx, Dy, Dz, Rx, Rz, Vz_ : LongInt;
Begin
  I := NV;
  If I >= MaxV Then I := MaxV - 1 Else Inc(NV);
  If MSc <> 256 Then
  Begin
    Lx := Lx * MSc Div 256; Ly := Ly * MSc Div 256; Lz := Lz * MSc Div 256;
  End;
  If MRa = 0 Then
  Begin
    Wx_ := MOx + Lx; Wz_ := MOz + Lz;
  End
  Else
  Begin
    Wx_ := MOx + (Lx * MRc - Lz * MRs) Div 16384;
    Wz_ := MOz + (Lx * MRs + Lz * MRc) Div 16384;
  End;
  WX[I] := Wx_; WY[I] := MOy + Ly; WZ[I] := Wz_;
  Dx := Wx_ - CamTx; Dy := MOy + Ly - CamTy; Dz := Wz_ - CamTz;
  Rx := (Dx * CamC + Dz * CamS) Div 16384;
  Rz := (Dz * CamC - Dx * CamS) Div 16384;
  VX[I] := Rx;
  VY[I] := (Dy * PCs - Rz * PSn) Div 16384;
  Vz_ := CamD - (Dy * PSn + Rz * PCs) Div 16384;
  VZ[I] := Vz_;
  If Vz_ >= NEARZ Then
  Begin
    Rx := CX16 + Rx * Foc16 Div Vz_;
    If Rx > 256000 Then Rx := 256000;
    If Rx < -256000 Then Rx := -256000;
    SX[I] := Rx;
    Rz := CY16 - VY[I] * Foc16 Div Vz_;
    If Rz > 256000 Then Rz := 256000;
    If Rz < -256000 Then Rz := -256000;
    SY[I] := Rz;
    SZ[I] := 268435456 Div Vz_;
  End;
  VS[I] := 1024;
  AddV := I;
End;

{ profondeur (vue) d'un point du monde ; projection d'un point (pour les
  textes et les bulles) }
Function ViewZ(X, Y, Z : LongInt) : LongInt;
Var Dx, Dy, Dz, Rz : LongInt;
Begin
  Dx := X - CamTx; Dy := Y - CamTy; Dz := Z - CamTz;
  Rz := (Dz * CamC - Dx * CamS) Div 16384;
  ViewZ := CamD - (Dy * PSn + Rz * PCs) Div 16384;
End;

Function Project(X, Y, Z : LongInt; Var Px, Py : LongInt) : Boolean;
Var Dx, Dy, Dz, Rx, Rz, Vy, Vz : LongInt;
Begin
  Dx := X - CamTx; Dy := Y - CamTy; Dz := Z - CamTz;
  Rx := (Dx * CamC + Dz * CamS) Div 16384;
  Rz := (Dz * CamC - Dx * CamS) Div 16384;
  Vy := (Dy * PCs - Rz * PSn) Div 16384;
  Vz := CamD - (Dy * PSn + Rz * PCs) Div 16384;
  If Vz < NEARZ Then
  Begin
    Project := False;
    Px := -9999; Py := -9999;
    Exit;
  End;
  Px := (CX16 + Rx * Foc16 Div Vz) Div 16;
  Py := (CY16 - Vy * Foc16 Div Vz) Div 16;
  Project := True;
End;

{ taille a l'ecran (points du rendu) d'une longueur L a la distance Vz }
Function PixSize(L, Vz : LongInt) : LongInt;
Begin
  If Vz < NEARZ Then Vz := NEARZ;
  PixSize := L * (Foc16 Div 16) Div Vz;
End;

{ ---- ombrage ---- }

{ teinte (sur 256) d'une normale (sur 64) : demi-Lambert + reflet }
Function ShadeOf(Nx, Ny, Nz, Gl : LongInt) : LongInt;
Var Dl, Sf, Dh : LongInt;
Begin
  Dl := Nx * LX + Ny * LY + Nz * LZ;
  If Dl > 4096 Then Dl := 4096;
  If Dl < -4096 Then Dl := -4096;
  Sf := (4096 + Dl) * 5 Div 32;
  If Dl < -1200 Then Sf := Sf - 60;
  If Gl > 0 Then
  Begin
    Dh := Nx * HX + Ny * HY + Nz * HZ;
    If Dh > 3500 Then Sf := Sf + (Dh - 3500) * Gl * 3 Div 2;
  End;
  If Sf < 0 Then Sf := 0;
  If Sf > 1536 Then Sf := 1536;
  ShadeOf := Sf;
End;

{ normale (sur 64) d'un triangle de sommets du monde, tournee vers la camera }
Procedure FaceNormal(A, B, C : LongInt; Var Nx, Ny, Nz : LongInt);
Var Ax, Ay, Az, Bx, By, Bz, M, L : LongInt;
Begin
  Ax := WX[B] - WX[A]; Ay := WY[B] - WY[A]; Az := WZ[B] - WZ[A];
  Bx := WX[C] - WX[A]; By := WY[C] - WY[A]; Bz := WZ[C] - WZ[A];
  M := MaxI(MaxI(AbsI(Ax), AbsI(Ay)), MaxI(AbsI(Az), MaxI(AbsI(Bx), MaxI(AbsI(By), AbsI(Bz)))));
  While M >= 90 Do
  Begin
    Ax := Ax Div 2; Ay := Ay Div 2; Az := Az Div 2; Bx := Bx Div 2; By := By Div 2; Bz := Bz Div 2;
    M := M Div 2;
  End;
  Nx := Ay * Bz - Az * By; Ny := Az * Bx - Ax * Bz; Nz := Ax * By - Ay * Bx;
  L := ISqrt(Nx * Nx + Ny * Ny + Nz * Nz);
  If L = 0 Then
  Begin
    Nx := 0; Ny := 64; Nz := 0;
    Exit;
  End;
  Nx := Nx * 64 Div L; Ny := Ny * 64 Div L; Nz := Nz * 64 Div L;
  If Nx * ((CamWx - WX[A]) Div 16) + Ny * ((CamWy - WY[A]) Div 16) + Nz * ((CamWz - WZ[A]) Div 16) < 0 Then
  Begin
    Nx := -Nx; Ny := -Ny; Nz := -Nz;
  End;
End;

{ normale du modele (sur 64) -> monde }
Procedure RotN(Var Nx, Nz : LongInt);
Var T : LongInt;
Begin
  If MRa = 0 Then Exit;
  T := (Nx * MRc - Nz * MRs) Div 16384;
  Nz := (Nx * MRs + Nz * MRc) Div 16384;
  Nx := T;
End;

{ ---- trace d'un polygone convexe (points du rendu en 1/16) ---- }

Function RowOf(Y : LongInt) : LongInt;
Begin
  { plus petite ligne J telle que J * 16 + 8 >= Y }
  RowOf := (Y - 8 + 15 + 1048576) Div 16 - 65536;
End;

Procedure Raster(N, Col, Mode : LongInt);
Var K, J, J0, J1, Ja, Jb, Ymin, Ymax, X0, Y0, Z0, X1, Y1, Z1, S0, S1, Dy, Xs, Zs, Ss, Xf, Zf, Sf, T, Xp : LongInt;
    I0, I1, W, Dz, Zc, P, Pe, Ds, Sc, Base, Gour, Id, C : LongInt;
Begin
  Ymin := PYa[0]; Ymax := PYa[0];
  For K := 1 To N - 1 Do
  Begin
    If PYa[K] < Ymin Then Ymin := PYa[K];
    If PYa[K] > Ymax Then Ymax := PYa[K];
  End;
  J0 := RowOf(Ymin); J1 := RowOf(Ymax) - 1;
  If J0 < 0 Then J0 := 0;
  If J1 > RH - 1 Then J1 := RH - 1;
  If J0 > J1 Then Exit;
  Gour := Mode And FF_GOUR;
  For J := J0 To J1 Do
  Begin
    EL[J] := 999999999; ER[J] := -999999999;
  End;
  For K := 0 To N - 1 Do
  Begin
    X0 := PXa[K]; Y0 := PYa[K]; Z0 := PZa[K]; S0 := PSa[K];
    If K = N - 1 Then T := 0 Else T := K + 1;
    X1 := PXa[T]; Y1 := PYa[T]; Z1 := PZa[T]; S1 := PSa[T];
    If Y0 = Y1 Then Continue;
    If Y0 > Y1 Then
    Begin
      T := X0; X0 := X1; X1 := T; T := Y0; Y0 := Y1; Y1 := T;
      T := Z0; Z0 := Z1; Z1 := T; T := S0; S0 := S1; S1 := T;
    End;
    Ja := RowOf(Y0); Jb := RowOf(Y1) - 1;
    If Ja < J0 Then Ja := J0;
    If Jb > J1 Then Jb := J1;
    If Ja > Jb Then Continue;
    Dy := Y1 - Y0;
    Xs := (X1 - X0) * 256 Div Dy;
    Zs := (Z1 - Z0) * 16 Div Dy;
    Ss := (S1 - S0) * 16 Div Dy;
    T := Ja * 16 + 8 - Y0;
    Xf := X0 * 256 + Xs * T;
    Zf := Z0 + Zs * T Div 16;
    Sf := S0 + Ss * T Div 16;
    Xs := Xs * 16;
    For J := Ja To Jb Do
    Begin
      Xp := Xf Div 256;
      If Xp < EL[J] Then
      Begin
        EL[J] := Xp; ZL[J] := Zf; SL[J] := Sf;
      End;
      If Xp > ER[J] Then
      Begin
        ER[J] := Xp; ZR[J] := Zf; SR[J] := Sf;
      End;
      Xf := Xf + Xs; Zf := Zf + Zs; Sf := Sf + Ss;
    End;
  End;
  Id := CurId;
  If (Mode And FF_GROUND) <> 0 Then Id := 0;
  For J := J0 To J1 Do
  Begin
    If EL[J] > ER[J] Then Continue;
    I0 := (EL[J] - 8 + 15 + 1048576) Div 16 - 65536;
    I1 := (ER[J] - 8 + 15 + 1048576) Div 16 - 65537;
    W := ER[J] - EL[J];
    If W > 0 Then
    Begin
      Dz := (ZR[J] - ZL[J]) * 16 Div W;
      Ds := (SR[J] - SL[J]) * 16 Div W;
    End
    Else
    Begin
      Dz := 0; Ds := 0;
    End;
    If I0 < 0 Then I0 := 0;
    If I1 > RW - 1 Then I1 := RW - 1;
    If I0 > I1 Then Continue;
    T := (I0 * 16 + 8 - EL[J]) Div 16;
    Zc := ZL[J] + Dz * T;
    Base := J * RW;
    P := Base + I0; Pe := Base + I1;
    Inc(NPix, I1 - I0 + 1);
    If (Mode And FF_SHADOW) <> 0 Then
    Begin
      While P <= Pe Do
      Begin
        If (IB[P] = 0) And (Zc >= ZB[P] - (ZB[P] Div 32)) Then
        Begin
          RB[P] := DarkT[RB[P]];
          IB[P] := 1;
        End;
        Zc := Zc + Dz;
        Inc(P);
      End;
    End
    Else If Gour <> 0 Then
    Begin
      Sc := SL[J] + Ds * T;
      While P <= Pe Do
      Begin
        If Zc > ZB[P] Then
        Begin
          ZB[P] := Zc;
          C := Sc Div 256;
          If C < 0 Then C := 0;
          If C > 6 Then C := 6;
          RB[P] := Col + C;
          IB[P] := Id;
        End;
        Zc := Zc + Dz; Sc := Sc + Ds;
        Inc(P);
      End;
    End
    Else
    Begin
      While P <= Pe Do
      Begin
        If Zc > ZB[P] Then
        Begin
          ZB[P] := Zc;
          RB[P] := Col;
          IB[P] := Id;
        End;
        Zc := Zc + Dz;
        Inc(P);
      End;
    End;
  End;
End;

{ ---- une face (indices FI[0..N-1]) ---- }

Procedure Face(N, Mat, Flags : LongInt);
Var K, M, Nin, A, B, T, Area, Nx, Ny, Nz, Sh, Col, Dx1, Dy1, Dx2, Dy2 : LongInt;
Begin
  Nin := 0;
  For K := 0 To N - 1 Do
    If VZ[FI[K]] >= NEARZ Then Inc(Nin);
  If Nin = 0 Then Exit;
  If Nin = N Then
  Begin
    For K := 0 To N - 1 Do
    Begin
      A := FI[K];
      PXa[K] := SX[A]; PYa[K] := SY[A]; PZa[K] := SZ[A]; PSa[K] := VS[A];
    End;
    M := N;
  End
  Else
  Begin
    { decoupage par le plan proche }
    M := 0;
    For K := 0 To N - 1 Do
    Begin
      A := FI[K];
      If K = N - 1 Then B := FI[0] Else B := FI[K + 1];
      If VZ[A] >= NEARZ Then
      Begin
        Q2X[M] := VX[A]; Q2Y[M] := VY[A]; Q2Z[M] := VZ[A]; Q2S[M] := VS[A];
        Inc(M);
      End;
      If (VZ[A] >= NEARZ) <> (VZ[B] >= NEARZ) Then
      Begin
        T := (NEARZ - VZ[A]) * 4096 Div (VZ[B] - VZ[A]);
        Q2X[M] := VX[A] + (VX[B] - VX[A]) * T Div 4096;
        Q2Y[M] := VY[A] + (VY[B] - VY[A]) * T Div 4096;
        Q2Z[M] := NEARZ;
        Q2S[M] := VS[A] + (VS[B] - VS[A]) * T Div 4096;
        Inc(M);
      End;
    End;
    If M < 3 Then Exit;
    For K := 0 To M - 1 Do
    Begin
      T := CX16 + Q2X[K] * Foc16 Div Q2Z[K];
      PXa[K] := Clamp(T, -256000, 256000);
      T := CY16 - Q2Y[K] * Foc16 Div Q2Z[K];
      PYa[K] := Clamp(T, -256000, 256000);
      PZa[K] := 268435456 Div Q2Z[K];
      PSa[K] := Q2S[K];
    End;
  End;
  { face vue de dos ? (aire signee a l'ecran) }
  Dx1 := PXa[1] - PXa[0]; Dy1 := PYa[1] - PYa[0];
  Dx2 := PXa[M - 1] - PXa[0]; Dy2 := PYa[M - 1] - PYa[0];
  While (AbsI(Dx1) > 30000) Or (AbsI(Dy1) > 30000) Or (AbsI(Dx2) > 30000) Or (AbsI(Dy2) > 30000) Do
  Begin
    Dx1 := Dx1 Div 4; Dy1 := Dy1 Div 4; Dx2 := Dx2 Div 4; Dy2 := Dy2 Div 4;
  End;
  Area := Dy1 * Dx2 - Dx1 * Dy2;
  If (Area <= 0) And ((Flags And (FF_DBL Or FF_NOCULL)) = 0) Then Exit;
  If (Area = 0) And (M = 3) Then Exit;
  Inc(NFaces);
  If (Flags And FF_SHADOW) <> 0 Then
  Begin
    Raster(M, 0, FF_SHADOW);
    Exit;
  End;
  If (Flags And FF_GOUR) <> 0 Then
  Begin
    Raster(M, Mat * NSH, FF_GOUR Or (Flags And FF_GROUND));
    Exit;
  End;
  If (Flags And FF_FIXED) <> 0 Then Sh := FixShade
  Else
  Begin
    FaceNormal(FI[0], FI[1], FI[2], Nx, Ny, Nz);
    Sh := (ShadeOf(Nx, Ny, Nz, MatGloss[Mat]) + 128) Div 256;
  End;
  If Sh > 6 Then Sh := 6;
  If Sh < 0 Then Sh := 0;
  Col := Mat * NSH + Sh;
  Raster(M, Col, Flags And FF_GROUND);
End;

Procedure Face3(A, B, C, Mat, Fl : LongInt);
Begin
  FI[0] := A; FI[1] := B; FI[2] := C;
  Face(3, Mat, Fl);
End;

Procedure Face4(A, B, C, D, Mat, Fl : LongInt);
Begin
  FI[0] := A; FI[1] := B; FI[2] := C; FI[3] := D;
  Face(4, Mat, Fl);
End;

{ ==================================================================== }
{ Primitives (coordonnees locales du modele)                            }
{ ==================================================================== }

{ boite alignee : dessus MT, cotes MS ; Bot : avec le dessous }
Procedure PBox(X0, Y0, Z0, X1, Y1, Z1, MT, MS : LongInt);
Var V0, V1, V2, V3, V4, V5, V6, V7 : LongInt;
Begin
  NV := 0;
  V0 := AddV(X0, Y0, Z0); V1 := AddV(X1, Y0, Z0); V2 := AddV(X1, Y0, Z1); V3 := AddV(X0, Y0, Z1);
  V4 := AddV(X0, Y1, Z0); V5 := AddV(X1, Y1, Z0); V6 := AddV(X1, Y1, Z1); V7 := AddV(X0, Y1, Z1);
  Face4(V4, V7, V6, V5, MT, 0);
  Face4(V3, V2, V6, V7, MS, 0);
  Face4(V1, V0, V4, V5, MS, 0);
  Face4(V2, V1, V5, V6, MS, 0);
  Face4(V0, V3, V7, V4, MS, 0);
  If Y0 > 4 Then Face4(V0, V1, V2, V3, MS, 0);
End;

{ boite dont le dessus est decale (penchee) de (Dx, Dz) }
Procedure PBoxTilt(X0, Y0, Z0, X1, Y1, Z1, Dx, Dz, MT, MS : LongInt);
Var V0, V1, V2, V3, V4, V5, V6, V7 : LongInt;
Begin
  NV := 0;
  V0 := AddV(X0, Y0, Z0); V1 := AddV(X1, Y0, Z0); V2 := AddV(X1, Y0, Z1); V3 := AddV(X0, Y0, Z1);
  V4 := AddV(X0 + Dx, Y1, Z0 + Dz); V5 := AddV(X1 + Dx, Y1, Z0 + Dz); V6 := AddV(X1 + Dx, Y1, Z1 + Dz);
  V7 := AddV(X0 + Dx, Y1, Z1 + Dz);
  Face4(V4, V7, V6, V5, MT, 0);
  Face4(V3, V2, V6, V7, MS, 0);
  Face4(V1, V0, V4, V5, MS, 0);
  Face4(V2, V1, V5, V6, MS, 0);
  Face4(V0, V3, V7, V4, MS, 0);
  Face4(V0, V1, V2, V3, MS, 0);
End;

{ prisme ou tronc de cone a N cotes, axe vertical en (Cx, Cz) }
Procedure PCyl(Cx, Cz, Y0, Y1, R0, R1, N, MS, MT : LongInt);
Var K, A, B0, T0 : LongInt;
Begin
  NV := 0;
  If N > 24 Then N := 24;
  For K := 0 To N - 1 Do
  Begin
    A := K * 1024 Div N;
    Dummy := AddV(Cx + R0 * ISin(A) Div 16384, Y0, Cz + R0 * ICos(A) Div 16384);
  End;
  If R1 > 0 Then
    For K := 0 To N - 1 Do
    Begin
      A := K * 1024 Div N;
      Dummy := AddV(Cx + R1 * ISin(A) Div 16384, Y1, Cz + R1 * ICos(A) Div 16384);
    End
  Else Dummy := AddV(Cx, Y1, Cz);
  B0 := 0; T0 := N;
  For K := 0 To N - 1 Do
  Begin
    A := K + 1;
    If A = N Then A := 0;
    If R1 > 0 Then Face4(B0 + K, B0 + A, T0 + A, T0 + K, MS, 0)
    Else Face3(B0 + K, B0 + A, T0, MS, 0);
  End;
  If (R1 > 0) And (MT >= 0) Then
  Begin
    For K := 0 To N - 1 Do FI[K] := T0 + K;
    Face(N, MT, 0);
  End;
  If (R0 > 0) And (Y0 > 4) And (MT >= 0) Then
  Begin
    For K := 0 To N - 1 Do FI[K] := B0 + N - 1 - K;
    Face(N, MT, 0);
  End;
End;

{ ---- sous-repere d'une piece : origine (Ox, Oy, Oz), lacet Ya, tangage Pa
  (l'axe Y local penche de Pa vers l'avant, puis tourne de Ya) ---- }

Procedure PartAt(Ox, Oy, Oz, Ya, Pa : LongInt);
Begin
  POx := Ox; POy := Oy; POz := Oz;
  PYc := ICos(Ya); PYs := ISin(Ya); PPc := ICos(Pa); PPs := ISin(Pa);
End;

Procedure PartRot(Var X, Y, Z : LongInt);
Var Y2, Z2, X3, Z3 : LongInt;
Begin
  { tangage autour de X : l'axe Y va vers -Z (vers l'avant) }
  Y2 := (Y * PPc + Z * PPs) Div 16384;
  Z2 := (Z * PPc - Y * PPs) Div 16384;
  { lacet autour de Y }
  X3 := (X * PYc - Z2 * PYs) Div 16384;
  Z3 := (X * PYs + Z2 * PYc) Div 16384;
  X := X3; Y := Y2; Z := Z3;
End;

Function AddP(X, Y, Z : LongInt) : LongInt;
Begin
  PartRot(X, Y, Z);
  AddP := AddV(POx + X, POy + Y, POz + Z);
End;

{ ---- surface de revolution (fruits, legumes, troncs) ----
  profil de NP points (rayon, hauteur) du haut vers le bas ; N facettes ;
  Rib : cotes (pour cent) ; Mat2 : bandes sur les facettes impaires (-1 :
  aucune) ; ombrage doux (teinte calculee a chaque sommet) }

Var
  PrR, PrY : Array[0..15] Of LongInt;
  NPr : LongInt;

Procedure ProfClear;
Begin
  NPr := 0;
End;

Procedure Prof(R, Y : LongInt);
Begin
  If NPr < 16 Then
  Begin
    PrR[NPr] := R; PrY[NPr] := Y;
    Inc(NPr);
  End;
End;

Procedure Lathe(N, Mat, Mat2, Rib, Gl : LongInt);
Var J, K, A, R, Idx, Nr, Ny, L, Dr, Dy, Nx, Nz, Ny2, Sx_, J1, Step, Rows, Vz0, Big, Px, Py, Pz, M : LongInt;
    RowI : Array[0..15] Of LongInt;
    Pole : Array[0..15] Of LongInt;
Begin
  NV := 0;
  { niveau de detail selon la taille a l'ecran }
  Big := 0;
  For J := 0 To NPr - 1 Do
  Begin
    Big := MaxI(Big, PrR[J]);
    Big := MaxI(Big, AbsI(PrY[J]) Div 2);
  End;
  Px := 0; Py := (PrY[0] + PrY[NPr - 1]) Div 2; Pz := 0;
  PartRot(Px, Py, Pz);
  If MSc <> 256 Then
  Begin
    Big := Big * MSc Div 256;
    Px := Px * MSc Div 256; Py := Py * MSc Div 256; Pz := Pz * MSc Div 256;
  End;
  Vz0 := ViewZ(MOx + POx + Px, MOy + POy + Py, MOz + POz + Pz);
  If Vz0 < NEARZ Then Exit;
  Sx_ := PixSize(Big, Vz0);
  If Sx_ < 1 Then Exit;
  Step := 1;
  If Sx_ < 3 Then
  Begin
    N := MinI(N, 4); Step := 2;
  End
  Else If Sx_ < 6 Then N := MinI(N, 6)
  Else If Sx_ < 12 Then N := MinI(N, 8);
  If (Rib > 0) And Odd(N) Then Inc(N);
  If N > 16 Then N := 16;
  { lignes du profil gardees }
  Rows := 0;
  J := 0;
  While J < NPr Do
  Begin
    RowI[Rows] := J; Inc(Rows);
    If (J < NPr - 1) And (J + Step > NPr - 1) Then J := NPr - 1 Else J := J + Step;
  End;
  { sommets }
  For J := 0 To Rows - 1 Do
  Begin
    Idx := RowI[J];
    { normale du profil (dans le plan rayon, hauteur) }
    If Idx = 0 Then J1 := 0 Else J1 := Idx - 1;
    If Idx = NPr - 1 Then K := NPr - 1 Else K := Idx + 1;
    Dr := PrR[K] - PrR[J1]; Dy := PrY[K] - PrY[J1];
    Nr := -Dy; Ny := Dr;
    If Nr < 0 Then
    Begin
      Nr := -Nr; Ny := -Ny;
    End;
    L := ISqrt(Nr * Nr + Ny * Ny);
    If L = 0 Then
    Begin
      Nr := 0; Ny := 64;
    End
    Else
    Begin
      Nr := Nr * 64 Div L; Ny := Ny * 64 Div L;
    End;
    If (PrR[Idx] = 0) Then
    Begin
      If Idx = 0 Then Ny := 64 Else Ny := -64;
      Nr := 0;
    End;
    If PrR[Idx] = 0 Then
    Begin
      Px := 0; Py := PrY[Idx]; Pz := 0;
      PartRot(Px, Py, Pz);
      Pole[J] := AddV(POx + Px, POy + Py, POz + Pz);
      Nx := 0; Ny2 := Ny; Nz := 0;
      PartRot(Nx, Ny2, Nz);
      RotN(Nx, Nz);
      VS[Pole[J]] := ShadeOf(Nx, Ny2, Nz, Gl);
    End
    Else
    Begin
      Pole[J] := -1;
      For K := 0 To N - 1 Do
      Begin
        A := K * 1024 Div N;
        R := PrR[Idx];
        If (Rib > 0) And Odd(K) Then R := R * (100 - Rib) Div 100;
        Px := R * ISin(A) Div 16384; Py := PrY[Idx]; Pz := R * ICos(A) Div 16384;
        PartRot(Px, Py, Pz);
        M := AddV(POx + Px, POy + Py, POz + Pz);
        Nx := Nr * ISin(A) Div 16384; Ny2 := Ny; Nz := Nr * ICos(A) Div 16384;
        PartRot(Nx, Ny2, Nz);
        RotN(Nx, Nz);
        VS[M] := ShadeOf(Nx, Ny2, Nz, Gl);
      End;
    End;
  End;
  { faces }
  Idx := 0;
  For J := 0 To Rows - 2 Do
  Begin
    { premier sommet de la ligne J et de la ligne J + 1 }
    If Pole[J] >= 0 Then A := -1 Else A := Idx;
    If Pole[J] >= 0 Then L := Idx + 1 Else L := Idx + N;
    For K := 0 To N - 1 Do
    Begin
      If K = N - 1 Then J1 := 0 Else J1 := K + 1;
      If (Mat2 >= 0) And Odd(K) Then M := Mat2 Else M := Mat;
      If Pole[J] >= 0 Then
      Begin
        If Pole[J + 1] < 0 Then Face3(Pole[J], L + K, L + J1, M, FF_GOUR);
      End
      Else If Pole[J + 1] >= 0 Then Face3(A + K, Pole[J + 1], A + J1, M, FF_GOUR)
      Else Face4(A + K, L + K, L + J1, A + J1, M, FF_GOUR);
    End;
    If Pole[J] >= 0 Then Idx := Idx + 1 Else Idx := Idx + N;
  End;
End;

{ sphere (ellipsoide) de rayons Rx, Ry, Rz centree en (Cx, Cy, Cz) }
Procedure PSphere(Cx, Cy, Cz, R, Ry, N, Mat, Mat2, Gl : LongInt);
Var J, A : LongInt;
Begin
  ProfClear;
  For J := 0 To 6 Do
  Begin
    A := J * 512 Div 6;
    Prof(R * ISin(A) Div 16384, Ry * ICos(A) Div 16384);
  End;
  PrR[0] := 0; PrR[6] := 0;
  PartAt(Cx, Cy, Cz, 0, 0);
  Lathe(N, Mat, Mat2, 0, Gl);
End;

{ feuille plate (losange arrondi) : base en (X, Y, Z), direction Ya, inclinaison Pa
  (0 : verticale, 256 : couchee), longueur L, largeur W ; deux faces }
Procedure Leaf(X, Y, Z, Ya, Pa, L, W, Mat, Mat2 : LongInt);
Var V0, V1, V2, V3, V4, V5, V6 : LongInt;
Begin
  NV := 0;
  PartAt(X, Y, Z, Ya, Pa);
  V0 := AddP(0, 0, 0);
  V1 := AddP(-W Div 2, L * 3 Div 10, -W Div 8);
  V2 := AddP(-W * 4 Div 10, L * 7 Div 10, -W Div 10);
  V3 := AddP(0, L, W Div 6);
  V4 := AddP(W * 4 Div 10, L * 7 Div 10, -W Div 10);
  V5 := AddP(W Div 2, L * 3 Div 10, -W Div 8);
  V6 := AddP(0, L Div 2, W Div 12);
  Face4(V0, V1, V2, V6, Mat, FF_DBL);
  Face4(V0, V6, V4, V5, Mat2, FF_DBL);
  Face3(V6, V2, V3, Mat, FF_DBL);
  Face3(V6, V3, V4, Mat2, FF_DBL);
End;

{ brin (ruban long et etroit, legerement courbe) }
Procedure Blade(X, Y, Z, Ya, Pa, L, W, Mat : LongInt);
Var V0, V1, V2, V3, V4 : LongInt;
Begin
  NV := 0;
  PartAt(X, Y, Z, Ya, Pa);
  V0 := AddP(-W Div 2, 0, 0); V1 := AddP(W Div 2, 0, 0);
  V2 := AddP(W Div 3, L * 6 Div 10, -L Div 10);
  V3 := AddP(-W Div 3, L * 6 Div 10, -L Div 10);
  V4 := AddP(0, L, -L Div 3);
  Face4(V0, V1, V2, V3, Mat, FF_DBL);
  Face3(V3, V2, V4, Mat, FF_DBL);
End;

{ tige fine (prisme a 4 cotes) entre deux points }
Procedure Stick(X0, Y0, Z0, X1, Y1, Z1, R, Mat : LongInt);
Var A, B, C, D, E, F, G, H, Dx, Dz : LongInt;
Begin
  NV := 0;
  Dx := R; Dz := R;
  A := AddV(X0 - Dx, Y0, Z0); B := AddV(X0, Y0, Z0 + Dz); C := AddV(X0 + Dx, Y0, Z0); D := AddV(X0, Y0, Z0 - Dz);
  E := AddV(X1 - Dx, Y1, Z1); F := AddV(X1, Y1, Z1 + Dz); G := AddV(X1 + Dx, Y1, Z1); H := AddV(X1, Y1, Z1 - Dz);
  Face4(A, B, F, E, Mat, 0);
  Face4(B, C, G, F, Mat, 0);
  Face4(C, D, H, G, Mat, 0);
  Face4(D, A, E, H, Mat, 0);
  Face4(E, F, G, H, Mat, 0);
End;

{ quadrilatere quelconque (deux faces) }
Procedure Quad(X0, Y0, Z0, X1, Y1, Z1, X2, Y2, Z2, X3, Y3, Z3, Mat : LongInt);
Var A, B, C, D : LongInt;
Begin
  NV := 0;
  A := AddV(X0, Y0, Z0); B := AddV(X1, Y1, Z1); C := AddV(X2, Y2, Z2); D := AddV(X3, Y3, Z3);
  Face4(A, B, C, D, Mat, FF_DBL);
End;

{ ombre portee : disque aplati au sol (rayon R, Rz) }
Procedure Shadow(X, Z, R, Rz : LongInt);
Var K, A, Sv, Sa, Sb, Sc : LongInt;
Begin
  If R < 8 Then Exit;
  NV := 0;
  Sv := MSc; Sa := MRa; Sb := MRc; Sc := MRs;
  MSc := 256; MRa := 0;
  For K := 0 To 7 Do
  Begin
    A := K * 128;
    Dummy := AddV(X - MOx + R * ISin(A) Div 16384, 3 - MOy, Z - MOz + Rz * ICos(A) Div 16384);
  End;
  For K := 0 To 7 Do FI[K] := K;
  Face(8, 0, FF_SHADOW Or FF_NOCULL);
  MSc := Sv; MRa := Sa; MRc := Sb; MRs := Sc;
End;

{ ==================================================================== }
{ Dessin 2D dans les images en memoire                                  }
{ ==================================================================== }

Var
  Pb : Array[0..PW * PH - 1] Of Byte;
  Tb : Array[0..TBW * TBH - 1] Of Byte;
  Icons : Array[0..NICON * ISZ * ISZ - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  TgtA, TgtW, TgtH, TgtFlip, ClX1, ClY1, ClX2, ClY2 : LongInt;

{ cible : adresse, largeur, hauteur ; Flip : image de PM (lignes du bas
  vers le haut) }
Procedure Target(A, W, H, Flip : LongInt);
Begin
  TgtA := A; TgtW := W; TgtH := H; TgtFlip := Flip;
  ClX1 := 0; ClY1 := 0; ClX2 := W - 1; ClY2 := H - 1;
End;

Procedure ToView;
Begin
  Target(LongInt(@Fb), VW, VH, 1);
End;

Procedure ToPanel;
Begin
  Target(LongInt(@Pb), PW, PH, 1);
End;

Procedure ToBar;
Begin
  Target(LongInt(@Tb), TBW, TBH, 1);
End;

Procedure ToIcon(K : LongInt);
Begin
  Target(LongInt(@Icons) + K * ISZ * ISZ, ISZ, ISZ, 0);
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1); ClX2 := MinI(TgtW - 1, X2); ClY2 := MinI(TgtH - 1, Y2);
End;

Function RowA(Y : LongInt) : LongInt;
Begin
  If TgtFlip <> 0 Then RowA := TgtA + (TgtH - 1 - Y) * TgtW Else RowA := TgtA + Y * TgtW;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then WrB(RowA(Y) + X, C);
End;

Function GetPix(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then GetPix := RdB(RowA(Y) + X) Else GetPix := -1;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt; Q : PByte;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := RowA(Y);
    Q := Pointer(B + X1);
    FillChar(Q^, X2 - X1 + 1, C);
  End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

{ relief a l'OS/2 : clair en haut a gauche, sombre en bas a droite }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  Rect(X1, Y2, X2, Y2, Dk); Rect(X2, Y1, X2, Y2, Dk);
End;

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then
  Begin
    Pix(X1, Y1, C);
    Exit;
  End;
  For K := 0 To N Do Pix(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, C);
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

{ rectangle aux coins arrondis }
Procedure RRect(X1, Y1, X2, Y2, R, C : LongInt);
Var Dy, W, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    W := 0;
    If Y < Y1 + R Then
    Begin
      Dy := Y1 + R - Y;
      W := R - ISqrt(R * R - Dy * Dy);
    End
    Else If Y > Y2 - R Then
    Begin
      Dy := Y - (Y2 - R);
      W := R - ISqrt(R * R - Dy * Dy);
    End;
    Rect(X1 + W, Y, X2 - W, Y, C);
  End;
End;

{ texte (police 8 x 16 de VIOCALLS) }
Procedure Text(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

{ texte gras (double frappe) }
Procedure TextB(X, Y : LongInt; S : String; C : LongInt);
Begin
  Text(X, Y, S, C);
  Text(X + 1, Y, S, C);
End;

Procedure TextSh(X, Y : LongInt; S : String; C, Sh : LongInt);
Begin
  Text(X + 1, Y + 1, S, Sh);
  Text(X, Y, S, C);
End;

{ texte entoure (lisible sur la vue 3D) }
Procedure TextOut(X, Y : LongInt; S : String; C, O : LongInt);
Begin
  Text(X - 1, Y, S, O); Text(X + 1, Y, S, O); Text(X, Y - 1, S, O); Text(X, Y + 1, S, O);
  Text(X, Y, S, C);
End;

{ petits chiffres 3 x 5 (compteurs sur les icones) }
Const
  Dig35 : Array[0..11] Of LongInt = (
    $7B6F, $2C97, $73E7, $73CF, $5BC9, $79CF, $79EF, $7249, $7BEF, $7BCF, $0B80, $12A4);

Procedure Digit(X, Y, D, C : LongInt);
Var R, K, B : LongInt;
Begin
  B := Dig35[D];
  For R := 0 To 4 Do
    For K := 0 To 2 Do
      If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then Pix(X + K, Y + R, C);
End;

Procedure Small(X, Y : LongInt; S : String; C, O : LongInt);
Var I, D, Dx, Dy : LongInt;
Begin
  If O >= 0 Then
  For Dy := -1 To 1 Do
    For Dx := -1 To 1 Do
      If (Dx <> 0) Or (Dy <> 0) Then
        For I := 1 To Length(S) Do
        Begin
          If S[I] = 'x' Then D := 10 Else If S[I] = '/' Then D := 11 Else D := Ord(S[I]) - 48;
          If (D >= 0) And (D <= 11) Then Digit(X + (I - 1) * 4 + Dx, Y + Dy, D, O);
        End;
  For I := 1 To Length(S) Do
  Begin
    If S[I] = 'x' Then D := 10 Else If S[I] = '/' Then D := 11 Else D := Ord(S[I]) - 48;
    If (D >= 0) And (D <= 11) Then Digit(X + (I - 1) * 4, Y, D, C);
  End;
End;

{ icone K (32 x 32, couleur 0 = transparent) en (X, Y), a l'echelle Sc/2 }
Procedure PutIcon(K, X, Y : LongInt);
Var I, J, C, B : LongInt;
Begin
  If (K < 0) Or (K >= NICON) Then Exit;
  B := K * ISZ * ISZ;
  For J := 0 To ISZ - 1 Do
    For I := 0 To ISZ - 1 Do
    Begin
      C := Icons[B + J * ISZ + I];
      If C <> 0 Then Pix(X + I, Y + J, C);
    End;
End;

{ icone reduite de moitie (16 x 16) }
Procedure PutIconS(K, X, Y : LongInt);
Var I, J, C, B : LongInt;
Begin
  If (K < 0) Or (K >= NICON) Then Exit;
  B := K * ISZ * ISZ;
  For J := 0 To ISZ Div 2 - 1 Do
    For I := 0 To ISZ Div 2 - 1 Do
    Begin
      C := Icons[B + (J * 2 + 1) * ISZ + I * 2 + 1];
      If C = 0 Then C := Icons[B + J * 2 * ISZ + I * 2];
      If C <> 0 Then Pix(X + I, Y + J, C);
    End;
End;

{ icone grisee (verrouillee) }
Procedure PutIconG(K, X, Y : LongInt);
Var I, J, C, B : LongInt;
Begin
  If (K < 0) Or (K >= NICON) Then Exit;
  B := K * ISZ * ISZ;
  For J := 0 To ISZ - 1 Do
    For I := 0 To ISZ - 1 Do
    Begin
      C := Icons[B + J * ISZ + I];
      If C <> 0 Then
      Begin
        If (C < NMAT * NSH) And ((C Mod NSH) >= 3) Then C := C_DIM Else C := C_DGRAY;
        Pix(X + I, Y + J, C);
      End;
    End;
End;

{ ==================================================================== }
{ Rendu : agrandissement, contours de dessin anime                      }
{ ==================================================================== }

{ contours : un point d'un objet voisin d'un point plus lointain d'un
  autre objet (ou du sol) assombrit ce dernier }
Procedure Outlines;
Var X, Y, P, Q, A, B, Da, Db : LongInt;
Begin
  For Y := 0 To RH - 2 Do
  Begin
    P := Y * RW;
    For X := 0 To RW - 2 Do
    Begin
      A := IB[P];
      { voisin de droite }
      Q := P + 1;
      B := IB[Q];
      If (A <> B) And ((A > 1) Or (B > 1)) Then
      Begin
        Da := ZB[P]; Db := ZB[Q];
        If Da > Db + Db Div 64 Then
        Begin
          If A > 1 Then RB[Q] := C_OUT;
        End
        Else If Db > Da + Da Div 64 Then
        Begin
          If B > 1 Then RB[P] := C_OUT;
        End;
      End;
      { voisin du dessous }
      Q := P + RW;
      B := IB[Q];
      If (A <> B) And ((A > 1) Or (B > 1)) Then
      Begin
        Da := ZB[P]; Db := ZB[Q];
        If Da > Db + Db Div 64 Then
        Begin
          If A > 1 Then RB[Q] := C_OUT;
        End
        Else If Db > Da + Da Div 64 Then
        Begin
          If B > 1 Then RB[P] := C_OUT;
        End;
      End;
      Inc(P);
    End;
  End;
End;

{ RB (RW x RH, de haut en bas) -> Fb (VW x VH, image de PM) }
Procedure Upscale;
Var Y, X, S, D, C, D2 : LongInt;
Begin
  If RS = 1 Then
  Begin
    For Y := 0 To VH - 1 Do Move(RB[Y * RW], Fb[(VH - 1 - Y) * VW], VW);
    Exit;
  End;
  For Y := 0 To RH - 1 Do
  Begin
    S := Y * RW;
    D := (VH - 1 - Y * 2) * VW;
    For X := 0 To RW - 1 Do
    Begin
      C := RB[S + X];
      D2 := D + X * 2;
      Fb[D2] := C; Fb[D2 + 1] := C;
    End;
    Move(Fb[D], Fb[D - VW], VW);
  End;
End;

{ ==================================================================== }
{ Icones 32 x 32 : petits portraits ombres (legumes, produits, outils)  }
{ ==================================================================== }

{ lumiere des icones : du haut a gauche, vers l'avant }
Const
  ILx = -110; ILy = -140; ILz = 180;

Var
  IHx, IHy, IHz : LongInt;
  IProfT, IProfR : Array[0..9] Of LongInt;
  NIProf : LongInt;

{ teinte d'un point d'une surface de normale (Nx, Ny, Nz) sur 256 }
Function IShade(Nx, Ny, Nz, Mat, Gl : LongInt) : LongInt;
Var B, S, H : LongInt;
Begin
  B := (Nx * ILx + Ny * ILy + Nz * ILz) Div 256;
  S := (256 + B) * 6 Div 512;
  If S > 5 Then S := 5;
  If S < 0 Then S := 0;
  If Gl > 0 Then
  Begin
    H := (Nx * IHx + Ny * IHy + Nz * IHz) Div 256;
    If H > 250 - Gl * 6 Then S := 6;
  End;
  IShade := Mat * NSH + S;
End;

Procedure IconInit;
Var L : LongInt;
Begin
  IHx := ILx; IHy := ILy; IHz := ILz + 256;
  L := ISqrt(IHx * IHx + IHy * IHy + IHz * IHz);
  IHx := IHx * 256 Div L; IHy := IHy * 256 Div L; IHz := IHz * 256 Div L;
End;

{ boule (ellipse) ombree ; centre et rayons en demi-points }
Procedure IBall(Cx, Cy, Rx, Ry, Mat, Gl : LongInt);
Var X, Y, Dx, Dy, Nx, Ny, Nz, D : LongInt;
Begin
  For Y := (Cy - Ry) Div 2 - 1 To (Cy + Ry) Div 2 + 1 Do
    For X := (Cx - Rx) Div 2 - 1 To (Cx + Rx) Div 2 + 1 Do
    Begin
      Dx := X * 2 + 1 - Cx; Dy := Y * 2 + 1 - Cy;
      Nx := Dx * 256 Div Rx; Ny := Dy * 256 Div Ry;
      D := Nx * Nx + Ny * Ny;
      If D <= 65536 Then
      Begin
        Nz := ISqrt(65536 - D);
        Pix(X, Y, IShade(Nx, Ny, Nz, Mat, Gl));
      End;
    End;
End;

{ profil d'un fuseau : rayon (sur 256 du rayon maximal) a la position T (0..256) }
Procedure IProf(T, R : LongInt);
Begin
  If NIProf < 10 Then
  Begin
    IProfT[NIProf] := T; IProfR[NIProf] := R;
    Inc(NIProf);
  End;
End;

Function IProfAt(T : LongInt) : LongInt;
Var K : LongInt;
Begin
  If T <= IProfT[0] Then
  Begin
    IProfAt := IProfR[0];
    Exit;
  End;
  For K := 1 To NIProf - 1 Do
    If T <= IProfT[K] Then
    Begin
      IProfAt := IProfR[K - 1] + (IProfR[K] - IProfR[K - 1]) * (T - IProfT[K - 1]) Div MaxI(1, IProfT[K] - IProfT[K - 1]);
      Exit;
    End;
  IProfAt := IProfR[NIProf - 1];
End;

{ fuseau ombre de (X0, Y0) a (X1, Y1) (demi-points), rayon maximal R (demi-points),
  profil IProf ; Strp : bandes en long (0 : aucune, sinon leur nombre) de
  teinte Mat2 ; Ring : anneaux en travers (carotte) }
Procedure ISpindle(X0, Y0, X1, Y1, R, Mat, Mat2, Gl, Strp, Ring : LongInt);
Var X, Y, Ax, Ay, L, U, V, T, Rr, Nv, Nz, Nx, Ny, Mx, Mn, My, Mm, M, C, Px, Py : LongInt;
Begin
  Ax := X1 - X0; Ay := Y1 - Y0;
  L := ISqrt(Ax * Ax + Ay * Ay);
  If L = 0 Then Exit;
  Mx := MinI(X0, X1) - R; Mn := MaxI(X0, X1) + R; My := MinI(Y0, Y1) - R; Mm := MaxI(Y0, Y1) + R;
  For Y := My Div 2 - 1 To Mm Div 2 + 1 Do
    For X := Mx Div 2 - 1 To Mn Div 2 + 1 Do
    Begin
      Px := X * 2 + 1 - X0; Py := Y * 2 + 1 - Y0;
      U := (Px * Ax + Py * Ay) Div L;
      V := (Py * Ax - Px * Ay) Div L;
      If (U < 0) Or (U > L) Then Continue;
      T := U * 256 Div L;
      Rr := R * IProfAt(T) Div 256;
      If (Rr <= 0) Or (AbsI(V) > Rr) Then Continue;
      Nv := V * 256 Div Rr;
      Nz := ISqrt(MaxI(0, 65536 - Nv * Nv));
      { normale : perpendiculaire a l'axe (-Ay, Ax) / L }
      Nx := -Ay * Nv Div L; Ny := Ax * Nv Div L;
      M := Mat;
      If (Strp > 0) And (Mat2 >= 0) Then
        If ((Nv + 256) * Strp Div 128) Mod 2 = 1 Then M := Mat2;
      C := IShade(Nx, Ny, Nz, M, Gl);
      If (Ring > 0) And ((T * Ring Div 256) <> ((T + 256 Div (Ring * 3)) * Ring Div 256)) And (AbsI(Nv) < 230) Then
        If (C Mod NSH) > 0 Then C := C - 1;
      Pix(X, Y, C);
    End;
End;

{ feuille : fuseau plat (ombre en travers faible) avec nervure }
Procedure ILeaf(X0, Y0, X1, Y1, W, Mat : LongInt);
Begin
  NIProf := 0; IProf(0, 40); IProf(60, 230); IProf(130, 256); IProf(220, 140); IProf(256, 0);
  ISpindle(X0, Y0, X1, Y1, W, Mat, -1, 0, 0, 0);
  Line(X0 Div 2, Y0 Div 2, (X0 + (X1 - X0) * 85 Div 100) Div 2, (Y0 + (Y1 - Y0) * 85 Div 100) Div 2, Mat * NSH + 5);
End;

{ polygone plein (points entiers), couleur C }
Var
  IPx, IPy : Array[0..15] Of LongInt;
  NIP : LongInt;

Procedure IPt(X, Y : LongInt);
Begin
  If NIP < 16 Then
  Begin
    IPx[NIP] := X; IPy[NIP] := Y;
    Inc(NIP);
  End;
End;

Procedure IFill(C : LongInt);
Var X, Y, K, J, X0, Y0, X1, Y1, N, Xs : LongInt; Xc : Array[0..15] Of LongInt;
Begin
  For Y := 0 To TgtH - 1 Do
  Begin
    N := 0;
    For K := 0 To NIP - 1 Do
    Begin
      J := (K + 1) Mod NIP;
      X0 := IPx[K] * 2; Y0 := IPy[K] * 2; X1 := IPx[J] * 2; Y1 := IPy[J] * 2;
      If ((Y0 <= Y * 2 + 1) And (Y1 > Y * 2 + 1)) Or ((Y1 <= Y * 2 + 1) And (Y0 > Y * 2 + 1)) Then
      Begin
        Xc[N] := X0 + (X1 - X0) * (Y * 2 + 1 - Y0) Div (Y1 - Y0);
        Inc(N);
      End;
    End;
    For K := 0 To N - 2 Do
      For J := K + 1 To N - 1 Do
        If Xc[J] < Xc[K] Then
        Begin
          Xs := Xc[J]; Xc[J] := Xc[K]; Xc[K] := Xs;
        End;
    K := 0;
    While K + 1 < N Do
    Begin
      For X := (Xc[K] + 1) Div 2 To (Xc[K + 1] - 1) Div 2 Do Pix(X, Y, C);
      K := K + 2;
    End;
  End;
  NIP := 0;
End;

{ ligne epaisse (rayon R en points) }
Procedure IThick(X0, Y0, X1, Y1, R, C : LongInt);
Var N, K, X, Y : LongInt;
Begin
  N := MaxI(AbsI(X1 - X0), AbsI(Y1 - Y0));
  If N = 0 Then N := 1;
  For K := 0 To N Do
  Begin
    X := X0 + (X1 - X0) * K Div N; Y := Y0 + (Y1 - Y0) * K Div N;
    If R <= 0 Then Pix(X, Y, C) Else Disc(X, Y, R, C);
  End;
End;

{ contour sombre autour de l'icone (points transparents voisins) }
Procedure IOutline;
Var X, Y, C : LongInt; Tmp : Array[0..ISZ * ISZ - 1] Of Byte;
Begin
  For Y := 0 To ISZ - 1 Do
    For X := 0 To ISZ - 1 Do Tmp[Y * ISZ + X] := GetPix(X, Y);
  For Y := 0 To ISZ - 1 Do
    For X := 0 To ISZ - 1 Do
      If Tmp[Y * ISZ + X] = 0 Then
      Begin
        C := 0;
        If (X > 0) And (Tmp[Y * ISZ + X - 1] <> 0) Then C := 1;
        If (X < ISZ - 1) And (Tmp[Y * ISZ + X + 1] <> 0) Then C := 1;
        If (Y > 0) And (Tmp[(Y - 1) * ISZ + X] <> 0) Then C := 1;
        If (Y < ISZ - 1) And (Tmp[(Y + 1) * ISZ + X] <> 0) Then C := 1;
        If C <> 0 Then Pix(X, Y, C_OUT);
      End;
End;

Function Sh(M, S : LongInt) : LongInt;
Begin
  Sh := M * NSH + S;
End;

{ ---- legumes et fruits ---- }

Procedure IcWheat;
Var K, X, Y, J : LongInt;
Begin
  For K := 0 To 2 Do
  Begin
    X := 10 + K * 6;
    IThick(16, 30, X, 12, 0, Sh(M_STRAW, 2));
    IThick(17, 30, X + 1, 12, 0, Sh(M_STRAW, 3));
    For J := 0 To 4 Do
    Begin
      Y := 3 + J * 2;
      IBall(X * 2 - 2, Y * 2 + 2, 3, 4, M_STRAW, 1);
      IBall(X * 2 + 3, Y * 2 + 3, 3, 4, M_STRAW, 1);
      Pix(X - 3, Y, Sh(M_STRAW, 5)); Pix(X + 3, Y, Sh(M_STRAW, 5));
    End;
    Line(X, 1, X, 3, Sh(M_STRAW, 4));
  End;
  { lien de la gerbe }
  Rect(12, 22, 20, 23, Sh(M_WOOD, 1));
End;

Procedure IcCarrot;
Var K : LongInt;
Begin
  { fanes plumeuses }
  For K := 0 To 4 Do
  Begin
    IThick(10, 10, 2 + K * 3, 1 + (K Mod 2) * 2, 0, Sh(M_LEAF, 2 + K Mod 3));
    Pix(2 + K * 3, 1 + (K Mod 2) * 2, Sh(M_LEAF, 5));
    Pix(4 + K * 3, 3 + (K Mod 2), Sh(M_LEAF, 4)); Pix(1 + K * 3, 3 + (K Mod 3), Sh(M_LEAF, 3));
  End;
  ILeaf(20, 20, 6, 4, 5, M_LEAF);
  ILeaf(20, 20, 16, 2, 5, M_LEAFD);
  { racine conique orange a stries }
  NIProf := 0; IProf(0, 230); IProf(30, 256); IProf(130, 190); IProf(220, 70); IProf(256, 10);
  ISpindle(20, 20, 56, 58, 13, M_ORANGE, -1, 1, 0, 9);
  Pix(27, 29, Sh(M_ORANGE, 0)); Pix(24, 23, Sh(M_ORANGE, 1));
End;

Procedure IcTomato;
Var K, A : LongInt;
Begin
  IBall(32, 36, 25, 22, M_TOMATO, 3);
  { cotes legeres }
  Line(13, 12, 11, 24, Sh(M_TOMATO, 2)); Line(19, 12, 21, 24, Sh(M_TOMATO, 3));
  { collerette verte en etoile }
  For K := 0 To 4 Do
  Begin
    A := K * 1024 Div 5 + 40;
    IThick(16, 9, 16 + 7 * ISin(A) Div 16384, 9 + 3 * ICos(A) Div 16384, 0, Sh(M_LEAF, 2 + K Mod 3));
  End;
  Disc(16, 9, 1, Sh(M_LEAFD, 3));
  IThick(16, 8, 17, 4, 0, Sh(M_LEAFD, 4));
  { reflet }
  Rect(9, 13, 10, 14, Sh(M_WHITE, 5)); Pix(11, 13, Sh(M_WHITE, 4));
End;

Procedure IcLettuce;
Var K : LongInt;
Begin
  For K := 0 To 5 Do ILeaf(32, 50, 4 + K * 11, 12 + (K Mod 2) * 6, 13, M_LEAF);
  IBall(32, 40, 22, 18, M_PALE, 0);
  For K := 0 To 4 Do ILeaf(32, 52, 14 + K * 9, 24 + (K Mod 2) * 4, 8, M_PALE);
  { bords ondules }
  For K := 0 To 7 Do Pix(6 + K * 3, 14 + (K Mod 2), Sh(M_PALE, 5));
  IBall(32, 44, 9, 7, M_PALE, 1);
End;

Procedure IcCucumber;
Var K : LongInt;
Begin
  NIProf := 0; IProf(0, 60); IProf(25, 220); IProf(128, 256); IProf(230, 220); IProf(256, 70);
  ISpindle(6, 46, 58, 14, 11, M_LEAFD, M_LEAF, 1, 3, 0);
  { petites bosses }
  For K := 0 To 6 Do
  Begin
    Pix(7 + K * 3, 21 - K * 2 + (K Mod 2) * 3, Sh(M_PALE, 4));
    Pix(9 + K * 3, 23 - K * 2, Sh(M_LEAFD, 0));
  End;
  { queue et fleur sechee }
  IThick(29, 7, 31, 4, 0, Sh(M_LEAFD, 3));
  Disc(3, 24, 1, Sh(M_YELLOW, 4));
End;

Procedure IcShallot;
Var K : LongInt;
Begin
  { tiges vertes creuses }
  IThick(15, 12, 13, 1, 1, Sh(M_LEAF, 3)); IThick(17, 12, 20, 1, 1, Sh(M_LEAF, 4));
  Line(13, 2, 13, 9, Sh(M_LEAF, 5)); Line(19, 2, 18, 9, Sh(M_LEAF, 5));
  { bulbe allonge cuivre/rose a pelure }
  NIProf := 0; IProf(0, 40); IProf(40, 140); IProf(150, 256); IProf(220, 220); IProf(256, 60);
  ISpindle(32, 20, 32, 58, 16, M_COPPER, M_PINK, 2, 0, 0);
  For K := 0 To 2 Do Line(12 + K * 4, 14 + K, 12 + K * 3, 26, Sh(M_COPPER, 2));
  Line(19, 15, 21, 25, Sh(M_PINK, 5));
  { racines }
  For K := 0 To 3 Do Line(16, 29, 13 + K * 2, 31, Sh(M_SAND, 3));
End;

Procedure IcCorn;
Var X, Y : LongInt;
Begin
  { spathes vertes }
  NIP := 0; IPt(8, 30); IPt(5, 14); IPt(10, 3); IPt(14, 20); IFill(Sh(M_LEAF, 3));
  NIP := 0; IPt(24, 30); IPt(27, 13); IPt(23, 5); IPt(19, 20); IFill(Sh(M_LEAF, 2));
  { epi : grains en rangees }
  NIProf := 0; IProf(0, 120); IProf(40, 230); IProf(150, 256); IProf(240, 220); IProf(256, 150);
  ISpindle(32, 8, 32, 58, 13, M_YELLOW, -1, 2, 0, 0);
  For Y := 6 To 27 Do
    For X := 10 To 22 Do
      If (GetPix(X, Y) >= M_YELLOW * NSH) And (GetPix(X, Y) < M_YELLOW * NSH + NSH) Then
        If (Y Mod 3 = 0) Or (((X + (Y Div 3)) Mod 3) = 0) Then Pix(X, Y, GetPix(X, Y) - 2);
  { spathe avant }
  NIP := 0; IPt(9, 31); IPt(12, 18); IPt(16, 31); IFill(Sh(M_LEAF, 4));
  Line(11, 21, 12, 30, Sh(M_LEAF, 5));
  NIP := 0; IPt(23, 31); IPt(21, 20); IPt(17, 31); IFill(Sh(M_LEAFD, 3));
  { barbe brune }
  Line(16, 4, 13, 0, Sh(M_LEATHER, 3)); Line(16, 4, 17, 0, Sh(M_COPPER, 3)); Line(16, 4, 20, 1, Sh(M_LEATHER, 4));
End;

Procedure IcStrawberry;
Var K, X, Y : LongInt;
Begin
  NIProf := 0; IProf(0, 200); IProf(50, 256); IProf(140, 210); IProf(220, 90); IProf(256, 10);
  ISpindle(32, 14, 32, 60, 22, M_TOMATO, -1, 3, 0, 0);
  { akenes (graines jaunes) }
  For Y := 0 To 5 Do
    For X := 0 To 4 Do
      If (GetPix(7 + X * 4 + (Y Mod 2) * 2, 10 + Y * 3) Div NSH) = M_TOMATO Then
        Pix(7 + X * 4 + (Y Mod 2) * 2, 10 + Y * 3, Sh(M_YELLOW, 4));
  { calice vert }
  For K := 0 To 5 Do ILeaf(32, 14, 6 + K * 10, 8 + (K Mod 2) * 6, 5, M_LEAF);
  IThick(16, 6, 17, 1, 0, Sh(M_LEAFD, 3));
  Rect(10, 12, 11, 13, Sh(M_WHITE, 5));
End;

Procedure IcCabbage;
Begin
  ILeaf(32, 54, 2, 20, 16, M_LEAFB);
  ILeaf(32, 54, 62, 20, 16, M_LEAFB);
  IBall(32, 34, 25, 24, M_PALE, 1);
  { nervures }
  Line(16, 28, 9, 12, Sh(M_PALE, 5)); Line(16, 28, 22, 10, Sh(M_PALE, 5)); Line(16, 28, 15, 8, Sh(M_LEAFB, 5));
  ILeaf(32, 60, 10, 30, 14, M_LEAFB);
  ILeaf(32, 60, 54, 30, 14, M_LEAFB);
End;

Procedure IcBroccoli;
Var K, X, Y : LongInt;
Const
  FX : Array[0..13] Of LongInt = (10, 20, 30, 40, 50, 54, 15, 25, 35, 45, 20, 32, 44, 32);
  FY : Array[0..13] Of LongInt = (22, 16, 14, 16, 22, 30, 28, 24, 22, 26, 8, 6, 10, 30);
Begin
  { grandes feuilles bleutees }
  ILeaf(32, 50, 2, 30, 11, M_LEAFB); ILeaf(32, 50, 62, 30, 11, M_LEAFB);
  { tige epaisse vert pale }
  NIProf := 0; IProf(0, 256); IProf(256, 200);
  ISpindle(32, 32, 32, 62, 9, M_PALE, -1, 0, 0, 0);
  Line(14, 18, 10, 13, Sh(M_PALE, 3)); Line(17, 18, 21, 12, Sh(M_PALE, 3));
  { bouquets granuleux (petites boules) }
  For K := 0 To 13 Do IBall(FX[K], FY[K], 9, 8, M_LEAFB, 0);
  For Y := 1 To 17 Do
    For X := 2 To 29 Do
      If ((GetPix(X, Y) Div NSH) = M_LEAFB) And ((X * 7 + Y * 13) Mod 9 = 0) Then Pix(X, Y, Sh(M_PALE, 3));
End;

Procedure IcPepper;
Begin
  { trois lobes rouges brillants }
  IBall(20, 38, 13, 22, M_TOMATO, 3);
  IBall(44, 38, 13, 22, M_TOMATO, 3);
  IBall(32, 40, 14, 23, M_TOMATO, 3);
  Line(12, 12, 12, 26, Sh(M_TOMATO, 1)); Line(20, 12, 20, 27, Sh(M_TOMATO, 2));
  Rect(13, 13, 13, 18, Sh(M_WHITE, 5));
  { pedoncule vert }
  IBall(32, 16, 10, 5, M_LEAF, 1);
  IThick(16, 7, 18, 2, 1, Sh(M_LEAFD, 4));
End;

Procedure IcEggplant;
Var K : LongInt;
Begin
  NIProf := 0; IProf(0, 70); IProf(60, 120); IProf(160, 230); IProf(220, 256); IProf(256, 100);
  ISpindle(38, 12, 24, 60, 15, M_PURPLE, -1, 3, 0, 0);
  Rect(10, 15, 11, 20, Sh(M_WHITE, 4));
  { calice vert a pointes }
  For K := 0 To 4 Do ILeaf(38, 12, 20 + K * 9, 26 - (K Mod 2) * 4, 5, M_LEAF);
  IThick(19, 6, 22, 1, 1, Sh(M_LEAFD, 4));
End;

Procedure IcPumpkin;
Var K, X : LongInt;
Begin
  IBall(32, 38, 30, 21, M_ORANGE, 1);
  For K := -2 To 2 Do
  Begin
    X := 16 + K * 5;
    Line(X, 11, X + K, 28, Sh(M_ORANGE, 2));
    Line(X + 1, 12, X + 1 + K, 27, Sh(M_ORANGE, 5));
  End;
  { pedoncule brun-vert }
  IThick(16, 10, 18, 4, 1, Sh(M_LEATHER, 3));
  Pix(19, 4, Sh(M_LEAFD, 3));
  ILeaf(36, 10, 58, 4, 6, M_LEAFD);
End;

Procedure IcApple;
Begin
  IBall(32, 38, 26, 23, M_RED, 3);
  { joue jaunatre }
  IBall(42, 44, 9, 9, M_ORANGE, 1);
  IBall(32, 38, 26, 23, M_RED, 3);
  Rect(9, 13, 10, 15, Sh(M_WHITE, 5));
  Pix(16, 9, Sh(M_RED, 0)); Pix(15, 9, Sh(M_RED, 1));
  IThick(16, 9, 17, 3, 0, Sh(M_LEATHER, 2));
  ILeaf(36, 8, 56, 4, 7, M_LEAF);
End;

{ ---- produits ---- }

{ bocal en verre : couvercle de couleur Lid, contenu Mat }
Procedure IJar(Mat, Lid : LongInt);
Begin
  NIProf := 0; IProf(0, 200); IProf(20, 256); IProf(230, 256); IProf(256, 220);
  ISpindle(32, 14, 32, 62, 22, M_WHITE, -1, 2, 0, 0);
  NIProf := 0; IProf(0, 220); IProf(30, 240); IProf(230, 240); IProf(256, 200);
  ISpindle(32, 22, 32, 60, 19, Mat, -1, 2, 0, 0);
  Rect(8, 12, 8, 26, Sh(M_WHITE, 6));
  Rect(7, 3, 24, 7, Sh(Lid, 4)); Rect(7, 3, 24, 3, Sh(Lid, 5)); Rect(7, 7, 24, 7, Sh(Lid, 2));
  Rect(10, 17, 21, 23, C_PAPER); Frame2(10, 17, 21, 23, C_PAPER2);
End;

Procedure IcFlour;
Begin
  NIProf := 0; IProf(0, 140); IProf(40, 230); IProf(200, 256); IProf(256, 240);
  ISpindle(32, 10, 32, 62, 22, M_WHITE, -1, 0, 0, 0);
  Rect(12, 3, 20, 5, Sh(M_WHITE, 3));
  Rect(13, 6, 19, 6, Sh(M_WOOD, 2));
  { epi de ble sur le sac }
  Line(16, 25, 16, 14, Sh(M_STRAW, 2));
  Pix(15, 15, Sh(M_STRAW, 3)); Pix(17, 16, Sh(M_STRAW, 3)); Pix(15, 18, Sh(M_STRAW, 3)); Pix(17, 19, Sh(M_STRAW, 3));
  Pix(15, 21, Sh(M_STRAW, 3)); Pix(17, 22, Sh(M_STRAW, 3));
End;

Procedure IcBread;
Var K : LongInt;
Begin
  NIProf := 0; IProf(0, 90); IProf(40, 230); IProf(128, 256); IProf(216, 230); IProf(256, 90);
  ISpindle(4, 44, 60, 22, 13, M_STRAW, -1, 1, 0, 0);
  For K := 0 To 3 Do Line(8 + K * 6, 21 - K * 2, 12 + K * 6, 17 - K * 2, Sh(M_WALL, 5));
  For K := 0 To 3 Do Line(9 + K * 6, 22 - K * 2, 13 + K * 6, 18 - K * 2, Sh(M_LEATHER, 4));
End;

Procedure IcSauce;
Begin
  IJar(M_TOMATO, M_RED);
  Disc(16, 20, 2, Sh(M_TOMATO, 4)); Pix(17, 18, Sh(M_LEAF, 4));
End;

Procedure IcSoup;
Begin
  IBall(32, 34, 28, 12, M_LEAF, 0);
  Disc(10, 16, 1, Sh(M_PALE, 5)); Disc(19, 17, 1, Sh(M_PALE, 5)); Disc(14, 18, 1, Sh(M_COPPER, 5));
  NIP := 0; IPt(2, 17); IPt(30, 17); IPt(26, 27); IPt(22, 30); IPt(10, 30); IPt(6, 27); IFill(Sh(M_WHITE, 4));
  Line(2, 17, 30, 17, Sh(M_WHITE, 5)); Line(6, 23, 26, 23, Sh(M_DENIM, 4));
  { vapeur }
  Line(11, 12, 9, 4, Sh(M_WHITE, 3)); Line(17, 12, 19, 3, Sh(M_WHITE, 3)); Line(22, 11, 21, 5, Sh(M_WHITE, 2));
End;

Procedure IcSalad;
Begin
  ILeaf(32, 34, 6, 10, 10, M_LEAF); ILeaf(32, 34, 58, 12, 10, M_LEAF); ILeaf(32, 34, 30, 4, 10, M_PALE);
  IBall(20, 24, 7, 6, M_TOMATO, 3); IBall(42, 22, 7, 6, M_TOMATO, 3);
  IBall(32, 28, 7, 6, M_PALE, 0); Disc(16, 14, 1, Sh(M_LEAFD, 3));
  NIP := 0; IPt(2, 17); IPt(30, 17); IPt(26, 27); IPt(22, 30); IPt(10, 30); IPt(6, 27); IFill(Sh(M_WOOD, 4));
  Line(2, 17, 30, 17, Sh(M_WOOD, 5)); Line(6, 22, 26, 22, Sh(M_WOOD, 2));
End;

Procedure IcRoastCarrot;
Var K : LongInt;
Begin
  IBall(32, 40, 30, 14, M_WHITE, 1);
  IBall(32, 40, 24, 10, M_SLATE, 0);
  For K := 0 To 3 Do
  Begin
    NIProf := 0; IProf(0, 256); IProf(200, 200); IProf(256, 60);
    ISpindle(14 + K * 8, 32 + (K Mod 2) * 4, 24 + K * 8, 50 - (K Mod 2) * 2, 4, M_ORANGE, -1, 1, 0, 0);
  End;
  Pix(11, 20, Sh(M_LEATHER, 2)); Pix(19, 19, Sh(M_LEATHER, 2)); Pix(15, 22, Sh(M_LEAF, 4)); Pix(21, 22, Sh(M_LEAF, 4));
End;

Procedure IcPie;
Var K : LongInt;
Begin
  IBall(32, 38, 30, 16, M_STRAW, 1);
  IBall(32, 36, 24, 11, M_ORANGE, 1);
  For K := 0 To 7 Do Pix(4 + K * 3, 19 + (K Mod 2), Sh(M_STRAW, 5));
  { part coupee }
  NIP := 0; IPt(16, 18); IPt(28, 14); IPt(29, 20); IFill(Sh(M_ORANGE, 2));
  Disc(14, 15, 1, Sh(M_WHITE, 5));
End;

Procedure IcPopcorn;
Var K, X : LongInt;
Begin
  For K := 0 To 8 Do IBall(14 + (K Mod 5) * 9, 12 + (K Div 5) * 8 + (K Mod 2) * 3, 6, 6, M_WHITE, 0);
  For K := 0 To 3 Do Pix(8 + K * 5, 7 + (K Mod 2) * 2, Sh(M_YELLOW, 4));
  NIP := 0; IPt(5, 12); IPt(27, 12); IPt(24, 31); IPt(8, 31); IFill(Sh(M_WHITE, 4));
  For X := 0 To 3 Do
  Begin
    NIP := 0; IPt(6 + X * 6, 12); IPt(9 + X * 6, 12); IPt(9 + X * 5, 31); IPt(9 + X * 5 - 2, 31); IFill(Sh(M_TOMATO, 3));
  End;
End;

Procedure IcJam;
Var X, Y : LongInt;
Begin
  IJar(M_RED, M_WHITE);
  { tissu a carreaux rouges }
  For Y := 0 To 5 Do
    For X := 0 To 19 Do
      If ((X Div 3) + (Y Div 2)) Mod 2 = 0 Then Pix(6 + X, 2 + Y, Sh(M_TOMATO, 4));
  Disc(16, 20, 2, Sh(M_TOMATO, 4));
End;

Procedure IcPickles;
Begin
  IJar(M_PALE, M_LEAFD);
  NIProf := 0; IProf(0, 120); IProf(128, 256); IProf(256, 120);
  ISpindle(18, 34, 22, 56, 5, M_LEAF, -1, 1, 0, 0);
  ISpindle(36, 32, 42, 56, 5, M_LEAFD, -1, 1, 0, 0);
  ISpindle(28, 30, 28, 52, 5, M_LEAF, -1, 1, 0, 0);
End;

Procedure IcJuice;
Begin
  NIProf := 0; IProf(0, 80); IProf(60, 90); IProf(100, 220); IProf(140, 256); IProf(256, 256);
  ISpindle(32, 4, 32, 62, 16, M_YELLOW, -1, 3, 0, 0);
  Rect(13, 1, 18, 3, Sh(M_RED, 3));
  Rect(10, 17, 21, 26, C_PAPER); Frame2(10, 17, 21, 26, C_PAPER2);
  IBall(32, 44, 6, 6, M_RED, 2);
  Pix(16, 19, Sh(M_LEAF, 4));
End;

Procedure IcRatatouille;
Begin
  { cocotte }
  IBall(32, 40, 30, 18, M_ORANGE, 1);
  IBall(32, 28, 26, 9, M_SLATE, 0);
  IBall(20, 28, 7, 5, M_TOMATO, 2); IBall(32, 27, 7, 5, M_PURPLE, 2); IBall(44, 28, 7, 5, M_YELLOW, 2);
  IBall(26, 30, 6, 4, M_LEAFD, 1); IBall(38, 31, 6, 4, M_TOMATO, 2);
  Rect(0, 17, 2, 19, Sh(M_ORANGE, 2)); Rect(29, 17, 31, 19, Sh(M_ORANGE, 2));
End;

Procedure IcFish;
Var K : LongInt;
Begin
  NIP := 0; IPt(2, 8); IPt(9, 16); IPt(2, 24); IFill(Sh(M_TEAL, 3));
  NIProf := 0; IProf(0, 60); IProf(60, 220); IProf(140, 256); IProf(256, 30);
  ISpindle(60, 32, 14, 32, 13, M_METAL, M_TEAL, 2, 0, 0);
  For K := 0 To 4 Do Line(12 + K * 3, 13, 13 + K * 3, 19, Sh(M_TEAL, 2));
  NIP := 0; IPt(14, 10); IPt(20, 6); IPt(22, 11); IFill(Sh(M_TEAL, 2));
  Disc(25, 15, 1, C_WHITE); Pix(25, 15, C_BLACK);
  Line(21, 13, 22, 19, Sh(M_METAL, 1));
End;

Procedure IcWood;
Var K, X, Y : LongInt;
Begin
  For K := 0 To 2 Do
  Begin
    X := 8 + K * 16 - (K Div 2) * 8; Y := 44 - (K Div 2) * 22;
    If K = 2 Then X := 24;
    NIProf := 0; IProf(0, 256); IProf(256, 256);
    ISpindle(X, Y, X + 30, Y - 10, 10, M_BARK, -1, 0, 0, 0);
    IBall(X, Y, 10, 10, M_WOOD, 0);
    Disc(X Div 2, Y Div 2, 2, Sh(M_WOOD, 2)); Pix(X Div 2, Y Div 2, Sh(M_WOOD, 5));
  End;
End;

Procedure IcStone;
Begin
  IBall(20, 44, 18, 14, M_ROCK, 1);
  IBall(44, 46, 16, 12, M_ROCK, 1);
  IBall(32, 26, 18, 15, M_ROCK, 1);
  Pix(12, 12, Sh(M_ROCK, 1)); Pix(20, 21, Sh(M_ROCK, 2)); Pix(9, 23, Sh(M_ROCK, 1));
End;

{ ---- outils et divers ---- }

Procedure IcHand;
Begin
  IBall(32, 40, 20, 20, M_STRAW, 0);
  IBall(14, 26, 7, 14, M_STRAW, 0);
  NIProf := 0; IProf(0, 220); IProf(256, 256);
  ISpindle(24, 22, 22, 6, 5, M_STRAW, -1, 0, 0, 0);
  ISpindle(32, 20, 33, 3, 5, M_STRAW, -1, 0, 0, 0);
  ISpindle(40, 22, 43, 6, 5, M_STRAW, -1, 0, 0, 0);
  ISpindle(47, 26, 52, 12, 4, M_STRAW, -1, 0, 0, 0);
  Rect(9, 27, 23, 30, Sh(M_DENIM, 3));
End;

Procedure IcAxe;
Begin
  IThick(7, 29, 22, 6, 1, Sh(M_WOOD, 3));
  Line(7, 28, 21, 6, Sh(M_WOOD, 5));
  NIP := 0; IPt(16, 3); IPt(28, 1); IPt(30, 13); IPt(21, 11); IFill(Sh(M_METAL, 4));
  Line(28, 1, 30, 13, Sh(M_METAL, 6)); Line(16, 3, 21, 11, Sh(M_METAL, 2));
End;

Procedure IcPick;
Begin
  IThick(8, 29, 18, 7, 1, Sh(M_WOOD, 3));
  NIP := 0; IPt(3, 8); IPt(16, 3); IPt(30, 9); IPt(17, 7); IFill(Sh(M_METAL, 4));
  Line(3, 8, 16, 3, Sh(M_METAL, 6));
End;

Procedure IcHoe;
Begin
  IThick(5, 29, 22, 7, 1, Sh(M_WOOD, 3));
  Line(5, 28, 21, 7, Sh(M_WOOD, 5));
  NIP := 0; IPt(19, 6); IPt(24, 4); IPt(30, 13); IPt(26, 15); IFill(Sh(M_METAL, 4));
  Line(24, 4, 30, 13, Sh(M_METAL, 6));
End;

Procedure IcSeeds;
Begin
  NIP := 0; IPt(6, 4); IPt(26, 4); IPt(27, 29); IPt(5, 29); IFill(C_PAPER);
  Line(6, 4, 26, 4, C_WHITE); Line(5, 29, 27, 29, C_PAPER2); Line(26, 4, 27, 29, C_PAPER2);
  Rect(6, 6, 26, 8, Sh(M_LEAF, 3));
  { pousse dessinee }
  Line(16, 25, 16, 16, Sh(M_LEAF, 2));
  ILeaf(32, 34, 20, 24, 5, M_LEAF); ILeaf(32, 32, 46, 22, 5, M_LEAF);
  Disc(10, 25, 1, Sh(M_WOOD, 2)); Disc(22, 26, 1, Sh(M_WOOD, 2));
End;

Procedure IcCan;
Begin
  { arrosoir vert }
  NIProf := 0; IProf(0, 230); IProf(256, 256);
  ISpindle(30, 20, 30, 58, 18, M_LEAF, -1, 2, 0, 0);
  IThick(23, 18, 30, 8, 1, Sh(M_LEAF, 3));
  Disc(30, 7, 2, Sh(M_METAL, 4));
  Pix(31, 6, Sh(M_WATER, 5)); Pix(31, 9, Sh(M_WATER, 5));
  IThick(10, 10, 20, 10, 1, Sh(M_LEAFD, 3));
  IThick(10, 10, 9, 16, 1, Sh(M_LEAFD, 3));
End;

Procedure IcSickle;
Var K, A, X, Y : LongInt;
Begin
  For K := 0 To 40 Do
  Begin
    A := 600 + K * 12;
    X := 18 + 12 * ISin(A) Div 16384; Y := 14 - 12 * ICos(A) Div 16384;
    Pix(X, Y, Sh(M_METAL, 5)); Pix(X + 1, Y, Sh(M_METAL, 3)); Pix(X, Y + 1, Sh(M_METAL, 4));
  End;
  IThick(9, 22, 4, 30, 1, Sh(M_WOOD, 3));
End;

Procedure IcCoin;
Begin
  IBall(32, 32, 26, 26, M_YELLOW, 3);
  Disc(16, 16, 9, Sh(M_YELLOW, 3));
  TextB(12, 8, '$', Sh(M_ORANGE, 1));
  Pix(9, 9, Sh(M_WHITE, 5));
End;

Procedure IcStar;
Var K, A, R : LongInt;
Begin
  NIP := 0;
  For K := 0 To 9 Do
  Begin
    A := K * 1024 Div 10;
    If Odd(K) Then R := 6 Else R := 14;
    IPt(16 + R * ISin(A) Div 16384, 17 - R * ICos(A) Div 16384);
  End;
  IFill(Sh(M_YELLOW, 4));
  Line(16, 4, 16, 16, Sh(M_YELLOW, 6)); Line(9, 13, 16, 16, Sh(M_YELLOW, 5));
End;

Procedure IcBag;
Begin
  IBall(32, 38, 26, 24, M_LEATHER, 1);
  Rect(8, 9, 24, 13, Sh(M_LEATHER, 2));
  IThick(10, 9, 16, 3, 1, Sh(M_LEATHER, 2)); IThick(22, 9, 16, 3, 1, Sh(M_LEATHER, 2));
  Rect(13, 18, 19, 22, Sh(M_YELLOW, 4));
End;

Procedure IcLock;
Begin
  IThick(10, 14, 10, 8, 1, Sh(M_METAL, 3)); IThick(22, 14, 22, 8, 1, Sh(M_METAL, 3));
  IThick(10, 7, 22, 7, 1, Sh(M_METAL, 4));
  NIProf := 0; IProf(0, 256); IProf(256, 256);
  IBall(32, 42, 24, 18, M_YELLOW, 2);
  Rect(15, 19, 17, 24, Sh(M_LEATHER, 0));
End;

Procedure IcWorker;
Begin
  IBall(32, 54, 24, 14, M_ORANGE, 0);
  IBall(32, 30, 16, 17, M_SKIN, 0);
  { casquette }
  IBall(32, 18, 18, 10, M_ORANGE, 1);
  Rect(15, 12, 27, 13, Sh(M_ORANGE, 2));
  Pix(13, 15, C_BLACK); Pix(19, 15, C_BLACK);
  Line(14, 19, 18, 19, Sh(M_SKIN, 1));
End;

Procedure IcBank;
Var K : LongInt;
Begin
  NIP := 0; IPt(2, 11); IPt(16, 2); IPt(30, 11); IFill(Sh(M_ROCK, 4));
  Rect(3, 11, 29, 13, Sh(M_ROCK, 5));
  For K := 0 To 3 Do Rect(5 + K * 7, 14, 7 + K * 7, 25, Sh(M_WALL, 4 - K Mod 2));
  Rect(2, 26, 30, 29, Sh(M_ROCK, 3));
  Disc(16, 7, 2, Sh(M_YELLOW, 5));
End;

Procedure IcHouse;
Begin
  Rect(6, 14, 26, 29, Sh(M_WALL, 4));
  NIP := 0; IPt(2, 15); IPt(16, 3); IPt(30, 15); IFill(Sh(M_ROOF, 4));
  Line(2, 15, 16, 3, Sh(M_ROOF, 6));
  Rect(13, 20, 18, 29, Sh(M_WOOD, 2));
  Rect(8, 18, 11, 21, Sh(M_WATER, 5)); Rect(21, 18, 24, 21, Sh(M_WATER, 5));
End;

Procedure IcRod;
Var K : LongInt;
Begin
  IThick(4, 30, 26, 3, 0, Sh(M_WOOD, 2));
  Line(5, 30, 27, 3, Sh(M_WOOD, 4));
  For K := 0 To 20 Do Pix(26 + K Div 10, 3 + K, Sh(M_WHITE, 3));
  Disc(5, 26, 2, Sh(M_METAL, 3));
  Disc(27, 25, 2, Sh(M_TOMATO, 4));
End;

Procedure IcParcel;
Var K : LongInt;
Begin
  { lopin de terre laboure avec un piquet }
  NIP := 0; IPt(1, 22); IPt(16, 14); IPt(31, 22); IPt(16, 30); IFill(Sh(M_SOIL, 3));
  For K := 0 To 3 Do Line(4 + K * 4, 21 + K * 2, 16 + K * 4, 15 + K * 2, Sh(M_SOIL, 5));
  IThick(22, 20, 22, 4, 0, Sh(M_WOOD, 2));
  Rect(10, 3, 23, 10, Sh(M_WOOD, 4)); Frame2(10, 3, 23, 10, Sh(M_WOOD, 1));
  Rect(13, 6, 20, 7, Sh(M_RED, 3));
End;

Procedure MakeIcons;
Var K : LongInt;
Begin
  IconInit;
  FillChar(Icons, SizeOf(Icons), 0);
  For K := 0 To NICON - 1 Do
  Begin
    ToIcon(K);
    Case K Of
      I_BLE : IcWheat;
      I_CAROTTE : IcCarrot;
      I_TOMATE : IcTomato;
      I_LAITUE : IcLettuce;
      I_CONCOMBRE : IcCucumber;
      I_ECHALOTE : IcShallot;
      I_MAIS : IcCorn;
      I_FRAISE : IcStrawberry;
      I_CHOU : IcCabbage;
      I_BROCOLI : IcBroccoli;
      I_POIVRON : IcPepper;
      I_AUBERGINE : IcEggplant;
      I_CITROUILLE : IcPumpkin;
      I_POMME : IcApple;
      I_FARINE : IcFlour;
      I_PAIN : IcBread;
      I_SAUCE : IcSauce;
      I_SOUPE : IcSoup;
      I_SALADE : IcSalad;
      I_CAROFOUR : IcRoastCarrot;
      I_TARTE : IcPie;
      I_POPCORN : IcPopcorn;
      I_CONFITURE : IcJam;
      I_CORNICHON : IcPickles;
      I_JUS : IcJuice;
      I_RATATOUILLE : IcRatatouille;
      I_POISSON : IcFish;
      I_BOIS : IcWood;
      I_PIERRE : IcStone;
      IC_AUTO : IcHand;
      IC_HACHE : IcAxe;
      IC_PIOCHE : IcPick;
      IC_HOUE : IcHoe;
      IC_GRAINE : IcSeeds;
      IC_ARROSOIR : IcCan;
      IC_FAUCILLE : IcSickle;
      IC_PIECE : IcCoin;
      IC_ETOILE : IcStar;
      IC_SAC : IcBag;
      IC_CADENAS : IcLock;
      IC_OUVRIER : IcWorker;
      IC_BANQUE : IcBank;
      IC_MAISON : IcHouse;
      IC_CANNE : IcRod;
      IC_PARCELLE : IcParcel;
    End;
    IOutline;
  End;
End;

{ ==================================================================== }
{ Modeles 3D : cultures, arbres, decor                                  }
{ ==================================================================== }

Const
  { petit modele d'un objet (caisses, kiosque, dos du fermier) :
    forme 0 rond, 1 long, 2 pain, 3 bocal, 4 sac, 5 buche, 6 poisson }
  ItemShape : Array[0..NITEM - 1] Of LongInt = (
    4, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 4, 2, 3, 3, 3, 3, 2, 3, 3, 3, 3, 3, 6, 5, 0);
  ItemMat : Array[0..NITEM - 1] Of LongInt = (
    M_STRAW, M_ORANGE, M_TOMATO, M_PALE, M_LEAFD, M_COPPER, M_YELLOW, M_TOMATO, M_PALE, M_LEAFB, M_TOMATO,
    M_PURPLE, M_ORANGE, M_RED, M_WHITE, M_STRAW, M_TOMATO, M_LEAF, M_LEAF, M_ORANGE, M_ORANGE, M_YELLOW,
    M_RED, M_LEAF, M_YELLOW, M_ORANGE, M_METAL, M_BARK, M_ROCK);
  ItemMat2 : Array[0..NITEM - 1] Of LongInt = (
    M_STRAW, M_LEAF, M_LEAF, M_LEAF, M_LEAF, M_PINK, M_LEAF, M_LEAF, M_LEAFB, M_PALE, M_LEAF,
    M_LEAF, M_LEATHER, M_LEAF, M_WHITE, M_LEATHER, M_RED, M_WHITE, M_WHITE, M_WHITE, M_STRAW, M_RED,
    M_WHITE, M_LEAFD, M_RED, M_ORANGE, M_TEAL, M_WOOD, M_ROCK);

{ un fruit ou legume entier (pour les caisses et les recoltes) en (X, Y, Z) local,
  taille S (sur 256) }
Procedure ProduceMini(It, X, Y, Z, S, Ya : LongInt);
Var R, M, M2 : LongInt;
Begin
  R := 22 * S Div 256;
  M := ItemMat[It]; M2 := ItemMat2[It];
  Case ItemShape[It] Of
    0 :
      Begin
        PSphere(X, Y + R, Z, R + R Div 4, R, 8, M, -1, MatGloss[M]);
        If (It = I_CITROUILLE) Then PCyl(X, Z, Y + R * 2 - 4, Y + R * 2 + 6, 4, 3, 4, M_LEATHER, M_LEATHER)
        Else If (It <> I_PIERRE) And (It <> I_CHOU) And (It <> I_LAITUE) And (It <> I_BROCOLI) Then
          PCyl(X, Z, Y + R * 2 - 3, Y + R * 2 + 2, R Div 2, 2, 5, M2, M2);
      End;
    1 :
      Begin
        ProfClear; Prof(0, 40 * S Div 256); Prof(R * 7 Div 10, 30 * S Div 256); Prof(R * 8 Div 10, 0);
        Prof(R * 6 Div 10, -30 * S Div 256); Prof(0, -40 * S Div 256);
        If It = I_CAROTTE Then
        Begin
          ProfClear; Prof(0, 44 * S Div 256); Prof(R * 7 Div 10, 36 * S Div 256); Prof(R * 5 Div 10, 0);
          Prof(R * 2 Div 10, -36 * S Div 256); Prof(0, -44 * S Div 256);
        End;
        PartAt(X, Y + R * 6 Div 10, Z, Ya, 256);
        If It = I_CONCOMBRE Then Lathe(8, M, M_LEAF, 0, 1) Else Lathe(6, M, -1, 0, MatGloss[M]);
      End;
    2 :
      Begin
        ProfClear; Prof(0, 40 * S Div 256); Prof(R * 7 Div 10, 28 * S Div 256); Prof(R * 7 Div 10, -28 * S Div 256);
        Prof(0, -40 * S Div 256);
        PartAt(X, Y + R * 6 Div 10, Z, Ya, 256);
        Lathe(6, M, -1, 0, 0);
      End;
    3 :
      Begin
        PCyl(X, Z, Y, Y + R * 2, R * 7 Div 10, R * 7 Div 10, 6, M, M);
        PCyl(X, Z, Y + R * 2, Y + R * 2 + 6, R * 7 Div 10 + 1, R * 7 Div 10 + 1, 6, M2, M2);
      End;
    4 :
      Begin
        ProfClear; Prof(0, R * 2); Prof(R * 6 Div 10, R * 18 Div 10); Prof(R, R); Prof(R, 3); Prof(0, 0);
        PartAt(X, Y, Z, 0, 0);
        Lathe(6, M, -1, 0, 0);
      End;
    5 :
      Begin
        PartAt(X, Y + R Div 2, Z, Ya, 256);
        ProfClear; Prof(0, 36 * S Div 256); Prof(R Div 2, 36 * S Div 256); Prof(R Div 2, -36 * S Div 256);
        Prof(0, -36 * S Div 256);
        Lathe(6, M, -1, 0, 0);
      End;
    6 :
      Begin
        PartAt(X, Y + R Div 2, Z, Ya, 256);
        ProfClear; Prof(0, 40 * S Div 256); Prof(R Div 2, 16 * S Div 256); Prof(R Div 3, -24 * S Div 256);
        Prof(0, -36 * S Div 256);
        Lathe(6, M, -1, 0, 3);
      End;
  End;
End;

{ caisse de bois (cotes X0..X1, Y0.., Z0..Z1 locaux) remplie de l'objet It }
Procedure Crate(Cx, Y0, Cz, W, It, Ya : LongInt);
Var H : LongInt;
Begin
  H := W * 6 Div 10;
  PBox(Cx - W Div 2, Y0, Cz - W * 4 Div 10, Cx + W Div 2, Y0 + H, Cz + W * 4 Div 10, M_WOOD, M_WOOD);
  PBox(Cx - W Div 2 - 2, Y0 + H * 4 Div 10, Cz - W * 4 Div 10 - 2, Cx + W Div 2 + 2, Y0 + H * 6 Div 10,
       Cz + W * 4 Div 10 + 2, M_BARK, M_BARK);
  If It >= 0 Then
  Begin
    ProduceMini(It, Cx - W Div 5, Y0 + H - 6, Cz, W * 4, Ya);
    ProduceMini(It, Cx + W Div 5, Y0 + H - 8, Cz + 4, W * 4, Ya + 200);
    If W > 40 Then ProduceMini(It, Cx, Y0 + H - 2, Cz - W Div 6, W * 4, Ya + 100);
  End;
End;

{ ---- cultures : etape 0 pousse, 1 jeune, 2 fleurs, 3 mure ---- }

Procedure Seedling(G : LongInt);
Var S : LongInt;
Begin
  S := 30 + G * 30 Div 256;
  Stick(0, 0, 0, 0, S Div 2, 0, 2, M_PALE);
  Leaf(0, S Div 2, 0, 256, 170, S, S * 6 Div 10, M_LEAF, M_LEAFD);
  Leaf(0, S Div 2, 0, 768, 170, S, S * 6 Div 10, M_LEAF, M_LEAFD);
End;

Procedure CropWheat(St, G, H : LongInt);
Var I, J, X, Z, Hh, M, K : LongInt;
Begin
  If St = 3 Then M := M_STRAW Else M := M_LEAF;
  Hh := 70 + St * 45 + G * 40 Div 256;
  K := 0;
  For J := 0 To 2 Do
    For I := 0 To 2 Do
    Begin
      X := (I - 1) * 60 + ((H Shr (K * 2)) And 15) - 8;
      Z := (J - 1) * 60 + ((H Shr (K + 3)) And 15) - 8;
      Inc(K);
      If St = 0 Then
      Begin
        Blade(X, 0, Z, K * 113, 30, 50 + G * 30 Div 256, 8, M_LEAF);
        Continue;
      End;
      Stick(X, 0, Z, X + (K Mod 3) * 4 - 4, Hh, Z, 3, M);
      Blade(X, 0, Z, K * 200, 60, Hh * 6 Div 10, 10, M_LEAF);
      If St >= 2 Then
      Begin
        ProfClear; Prof(0, 26); Prof(8, 16); Prof(9, 0); Prof(7, -14); Prof(0, -22);
        PartAt(X + (K Mod 3) * 4 - 4, Hh + 18, Z, K * 90, 30 + (K Mod 2) * 30);
        If St = 3 Then Lathe(5, M_STRAW, -1, 30, 1) Else Lathe(5, M_LEAF, -1, 30, 0);
        If St = 3 Then Stick(X + (K Mod 3) * 4 - 4, Hh + 34, Z, X + (K Mod 3) * 4, Hh + 58, Z - 6, 1, M_STRAW);
      End;
    End;
End;

Procedure CropCarrot(St, G, H : LongInt);
Var K, N, L : LongInt;
Begin
  N := 5 + St * 2;
  L := 50 + St * 35 + G * 30 Div 256;
  For K := 0 To N - 1 Do
  Begin
    Blade(0, 0, 0, K * 1024 Div N + (H And 63), 60 + (K Mod 3) * 25, L, 7, M_LEAF);
    If St >= 1 Then
      Leaf(((K * 1024 Div N) Mod 3) * 4, L * 6 Div 10, 0, K * 1024 Div N + 60, 160, L Div 2, 22, M_LEAF, M_LEAFD);
  End;
  If St >= 2 Then
  Begin
    { collet orange de la racine hors du sol }
    PCyl(0, 0, -6, 8 + St * 3, 10 + St * 4, 8 + St * 3, 7, M_ORANGE, M_ORANGE);
  End;
End;

Procedure CropTomato(St, G, H : LongInt);
Var K, Hh, A, X, Z, Y, M : LongInt;
Begin
  Hh := 80 + St * 45 + G * 40 Div 256;
  { tuteur }
  If St >= 1 Then PBox(-4, 0, -4, 4, Hh + 30, 4, M_WOOD, M_WOOD);
  Stick(0, 0, 0, 6, Hh, 4, 3, M_LEAFD);
  { feuillage }
  For K := 0 To 2 + St * 2 Do
  Begin
    A := K * 300 + (H And 127);
    Leaf(0, 20 + K * (Hh - 20) Div (3 + St * 2), 0, A, 130 + (K Mod 2) * 30, 50 + St * 6, 34, M_LEAF, M_LEAFD);
  End;
  If St = 2 Then
    For K := 0 To 3 Do
    Begin
      A := K * 256 + 100;
      PSphere(26 * ISin(A) Div 16384, Hh * 6 Div 10 + K * 12, 26 * ICos(A) Div 16384, 7, 6, 5, M_YELLOW, -1, 1);
    End;
  If St = 3 Then
  Begin
    { grappes de tomates rouges avec collerette verte }
    For K := 0 To 4 Do
    Begin
      A := K * 205 + (H And 63);
      X := 30 * ISin(A) Div 16384; Z := 30 * ICos(A) Div 16384;
      Y := 34 + (K Mod 3) * 34;
      If (K = 4) Then M := M_ORANGE Else M := M_TOMATO;
      PSphere(X, Y, Z, 25, 21, 10, M, -1, 3);
      PCyl(X, Z, Y + 19, Y + 23, 10, 3, 5, M_LEAF, -1);
    End;
  End;
End;

Procedure CropLettuce(St, G, H : LongInt);
Var K, N, L, W : LongInt;
Begin
  N := 5 + St;
  L := 40 + St * 18 + G * 16 Div 256; W := 34 + St * 10;
  For K := 0 To N - 1 Do Leaf(0, 0, 0, K * 1024 Div N + (H And 31), 170, L, W, M_LEAF, M_PALE);
  If St >= 1 Then
    For K := 0 To N - 2 Do Leaf(0, 4, 0, K * 1024 Div (N - 1) + 70, 90, L * 8 Div 10, W * 8 Div 10, M_PALE, M_LEAF);
  If St >= 2 Then PSphere(0, 18 + St * 6, 0, 22 + St * 6, 18 + St * 5, 8, M_PALE, M_LEAF, 1);
End;

Procedure CropCucumber(St, G, H : LongInt);
Var K, A, X, Z : LongInt;
Begin
  { vigne rampante a larges feuilles }
  For K := 0 To 2 + St Do
  Begin
    A := K * 260 + (H And 127);
    X := (40 + K * 8) * ISin(A) Div 16384; Z := (40 + K * 8) * ICos(A) Div 16384;
    Stick(0, 4, 0, X, 6, Z, 2, M_LEAFD);
    Leaf(X, 6, Z, A + 512, 200, 46 + St * 10, 52 + St * 10, M_LEAFD, M_LEAF);
  End;
  If St >= 2 Then
    For K := 0 To 2 Do
    Begin
      A := K * 340 + 200;
      PSphere(50 * ISin(A) Div 16384, 34, 50 * ICos(A) Div 16384, 8, 6, 5, M_YELLOW, -1, 1);
    End;
  If St = 3 Then
    For K := 0 To 1 Do
    Begin
      A := K * 512 + (H And 255);
      ProfClear; Prof(0, 52); Prof(11, 40); Prof(15, 10); Prof(15, -20); Prof(11, -44); Prof(0, -54);
      PartAt(30 * ISin(A + 256) Div 16384, 16, 30 * ICos(A + 256) Div 16384, A, 256);
      Lathe(8, M_LEAFD, M_LEAF, 0, 1);
    End;
End;

Procedure CropShallot(St, G, H : LongInt);
Var K, X, Z, L, R : LongInt;
Begin
  L := 50 + St * 30 + G * 20 Div 256;
  For K := 0 To 2 Do
  Begin
    X := (K - 1) * 30; Z := (K Mod 2) * 20 - 10;
    If St >= 1 Then
    Begin
      R := 10 + St * 4;
      ProfClear; Prof(0, R * 3); Prof(R Div 2, R * 2); Prof(R, R); Prof(R * 9 Div 10, 0); Prof(0, -R Div 2);
      PartAt(X, 0, Z, 0, 0);
      Lathe(6, M_COPPER, M_PINK, 10, 2);
    End;
    Stick(X, 10, Z, X - 10 + K * 10, L, Z + 6, 3, M_LEAF);
    Stick(X, 10, Z, X + 8 - K * 6, L - 10, Z - 10, 3, M_LEAF);
    If St = 3 Then Stick(X - 10 + K * 10, L, Z + 6, X - 14 + K * 12, L + 14, Z + 8, 2, M_STRAW);
  End;
End;

Procedure CropCorn(St, G, H : LongInt);
Var K, Hh, A : LongInt;
Begin
  Hh := 90 + St * 70 + G * 60 Div 256;
  Stick(0, 0, 0, 0, Hh, 0, 6, M_LEAF);
  For K := 0 To 1 + St Do
  Begin
    A := K * 512 + K * 60 + (H And 63);
    Blade(0, 20 + K * Hh Div (3 + St), 0, A, 110, 70 + St * 15, 14, M_LEAF);
  End;
  If St >= 2 Then
    For K := 0 To 4 Do Blade(0, Hh, 0, K * 205, 30 + K * 8, 34, 4, M_STRAW);
  If St = 3 Then
  Begin
    { epi : spathes vertes, grains jaunes, barbe brune }
    A := (H And 255) + 300;
    ProfClear; Prof(0, 40); Prof(9, 30); Prof(13, 0); Prof(11, -30); Prof(4, -38);
    PartAt(12 * ISin(A) Div 16384, Hh * 55 Div 100, 12 * ICos(A) Div 16384, A, 60);
    Lathe(6, M_LEAF, -1, 0, 0);
    PSphere(20 * ISin(A) Div 16384, Hh * 55 Div 100 + 36, 20 * ICos(A) Div 16384, 9, 12, 6, M_YELLOW, -1, 2);
    Stick(22 * ISin(A) Div 16384, Hh * 55 Div 100 + 46, 22 * ICos(A) Div 16384, 28 * ISin(A) Div 16384,
          Hh * 55 Div 100 + 58, 28 * ICos(A) Div 16384, 2, M_LEATHER);
  End;
End;

Procedure CropStrawberry(St, G, H : LongInt);
Var K, A, X, Z : LongInt;
Begin
  For K := 0 To 3 + St Do
  Begin
    A := K * 1024 Div (4 + St) + (H And 63);
    Stick(0, 0, 0, 22 * ISin(A) Div 16384, 26, 22 * ICos(A) Div 16384, 2, M_LEAFD);
    Leaf(22 * ISin(A) Div 16384, 26, 22 * ICos(A) Div 16384, A, 190, 26 + St * 4, 24, M_LEAF, M_LEAFD);
  End;
  If St = 2 Then
    For K := 0 To 2 Do
    Begin
      A := K * 340 + 120;
      PSphere(34 * ISin(A) Div 16384, 30, 34 * ICos(A) Div 16384, 8, 4, 5, M_WHITE, -1, 0);
      PSphere(34 * ISin(A) Div 16384, 34, 34 * ICos(A) Div 16384, 3, 2, 4, M_YELLOW, -1, 0);
    End;
  If St = 3 Then
    For K := 0 To 3 Do
    Begin
      A := K * 256 + 128 + (H And 63);
      X := 46 * ISin(A) Div 16384; Z := 46 * ICos(A) Div 16384;
      ProfClear; Prof(0, 14); Prof(12, 10); Prof(13, 0); Prof(8, -12); Prof(0, -18);
      PartAt(X, 14, Z, A, 60);
      Lathe(7, M_TOMATO, -1, 0, 3);
      PCyl(X, Z, 26, 30, 9, 2, 5, M_LEAF, -1);
    End;
End;

Procedure CropCabbage(St, G, H : LongInt);
Var K, N, L, W, R : LongInt;
Begin
  N := 5 + St;
  L := 46 + St * 18 + G * 16 Div 256; W := 46 + St * 12;
  For K := 0 To N - 1 Do Leaf(0, 0, 0, K * 1024 Div N + (H And 63), 190, L, W, M_LEAFB, M_LEAF);
  If St >= 1 Then
  Begin
    R := 18 + St * 13 + G * 10 Div 256;
    PSphere(0, R - 4, 0, R, R * 9 Div 10, 10, M_PALE, -1, 1);
    For K := 0 To 2 Do Leaf(0, 4, 0, K * 341 + 50, 60, R + 18, R + 10, M_LEAFB, M_PALE);
  End;
End;

Procedure CropBroccoli(St, G, H : LongInt);
Var K, Hh, A, R : LongInt;
Begin
  Hh := 40 + St * 25;
  For K := 0 To 3 + St Do
  Begin
    A := K * 1024 Div (4 + St) + (H And 63);
    Leaf(0, 6, 0, A, 120, 60 + St * 14, 40 + St * 6, M_LEAFB, M_LEAF);
  End;
  If St >= 2 Then
  Begin
    PCyl(0, 0, 0, Hh, 12, 10, 6, M_PALE, M_PALE);
    R := 10 + St * 3;
    For K := 0 To 5 Do
    Begin
      A := K * 1024 Div 6;
      PSphere(R * 13 Div 10 * ISin(A) Div 16384, Hh + 8, R * 13 Div 10 * ICos(A) Div 16384, R, R * 8 Div 10, 6,
              M_LEAFB, -1, 0);
    End;
    PSphere(0, Hh + 16, 0, R + 2, R, 6, M_LEAFB, -1, 0);
  End;
End;

Procedure CropPepper(St, G, H : LongInt);
Var K, Hh, A, M : LongInt;
Begin
  Hh := 60 + St * 30;
  Stick(0, 0, 0, 0, Hh, 0, 4, M_LEAFD);
  For K := 0 To 3 + St * 2 Do
  Begin
    A := K * 280 + (H And 127);
    Leaf(0, 16 + K * Hh Div (5 + St * 2), 0, A, 140, 40 + St * 4, 26, M_LEAF, M_LEAFD);
  End;
  If St = 2 Then
    For K := 0 To 2 Do PSphere(20 * ISin(K * 341) Div 16384, Hh - 6, 20 * ICos(K * 341) Div 16384, 6, 5, 5, M_WHITE, -1, 0);
  If St = 3 Then
    For K := 0 To 2 Do
    Begin
      A := K * 341 + 90;
      If K = 2 Then M := M_YELLOW Else M := M_TOMATO;
      ProfClear; Prof(0, 20); Prof(16, 18); Prof(19, 4); Prof(17, -16); Prof(9, -24); Prof(0, -20);
      PartAt(32 * ISin(A) Div 16384, 40 + K * 14, 32 * ICos(A) Div 16384, 0, 0);
      Lathe(8, M, -1, 14, 3);
      PCyl(32 * ISin(A) Div 16384, 32 * ICos(A) Div 16384, 40 + K * 14 + 18, 40 + K * 14 + 30, 4, 3, 4, M_LEAF, M_LEAF);
    End;
End;

Procedure CropEggplant(St, G, H : LongInt);
Var K, Hh, A, X, Z : LongInt;
Begin
  Hh := 70 + St * 30;
  Stick(0, 0, 0, 0, Hh, 0, 4, M_PURPLE);
  For K := 0 To 3 + St * 2 Do
  Begin
    A := K * 300 + (H And 127);
    Leaf(0, 14 + K * Hh Div (5 + St * 2), 0, A, 130, 52 + St * 6, 34, M_LEAFD, M_LEAF);
  End;
  If St = 2 Then
    For K := 0 To 1 Do PSphere(22 * ISin(K * 512) Div 16384, Hh - 10, 22 * ICos(K * 512) Div 16384, 7, 5, 5, M_PINK, -1, 0);
  If St = 3 Then
    For K := 0 To 1 Do
    Begin
      A := K * 512 + 150;
      X := 34 * ISin(A) Div 16384; Z := 34 * ICos(A) Div 16384;
      ProfClear; Prof(0, 8); Prof(9, 4); Prof(13, -14); Prof(19, -40); Prof(17, -56); Prof(0, -64);
      PartAt(X, 76, Z, A, 40);
      Lathe(8, M_PURPLE, -1, 0, 3);
      PartAt(X, 76, Z, A, 40);
      ProfClear; Prof(0, 12); Prof(4, 6); Prof(12, -2); Prof(13, -8); Prof(0, -6);
      Lathe(5, M_LEAF, -1, 30, 0);
    End;
End;

Procedure CropPumpkin(St, G, H : LongInt);
Var K, A, X, Z, R : LongInt;
Begin
  For K := 0 To 2 + St Do
  Begin
    A := K * 280 + (H And 127);
    X := (50 + K * 6) * ISin(A) Div 16384; Z := (50 + K * 6) * ICos(A) Div 16384;
    Stick(0, 4, 0, X, 6, Z, 2, M_LEAFD);
    Leaf(X, 6, Z, A + 512, 210, 50 + St * 10, 60 + St * 10, M_LEAFD, M_LEAF);
  End;
  If St = 2 Then
  Begin
    PSphere(-30, 28, 20, 10, 8, 6, M_YELLOW, -1, 1);
    PSphere(30, 18, -20, 18, 14, 8, M_LEAF, M_LEAFD, 1);
  End;
  If St = 3 Then
  Begin
    R := 58 + G * 10 Div 256;
    ProfClear;
    For K := 0 To 6 Do Prof(R * ISin(K * 512 Div 6) Div 16384, R * 75 Div 100 * ICos(K * 512 Div 6) Div 16384);
    PrR[0] := 6; PrR[6] := 6;
    PartAt(10, R * 75 Div 100 - 2, 6, 0, 0);
    Lathe(12, M_ORANGE, -1, 10, 2);
    PCyl(10, 6, R * 150 Div 100 - 8, R * 150 Div 100 + 10, 6, 4, 5, M_LEATHER, M_LEATHER);
  End;
End;

{ arbre fruitier (pommier) : taille Sz (sur 256) ; Fr : 0 sans fruits,
  1 fleurs, 2 pommes vertes, 3 pommes rouges }
Procedure AppleTree(Sz, Fr, H : LongInt);
Var K, A, Hh, R, X, Z, Y : LongInt;
Begin
  Hh := 120 * Sz Div 256 + 20;
  R := 90 * Sz Div 256 + 20;
  PCyl(0, 0, 0, Hh, 14 * Sz Div 256 + 4, 10 * Sz Div 256 + 3, 6, M_BARK, M_BARK);
  PSphere(0, Hh + R * 6 Div 10, 0, R, R * 8 Div 10, 10, M_FOLI, -1, 0);
  PSphere(R Div 2, Hh + R Div 3, R Div 4, R * 6 Div 10, R Div 2, 8, M_FOLI, -1, 0);
  PSphere(-R Div 2, Hh + R Div 3, -R Div 5, R * 6 Div 10, R Div 2, 8, M_FOLI, -1, 0);
  If Fr > 0 Then
    For K := 0 To 6 Do
    Begin
      A := K * 146 + (H And 63);
      X := R * 9 Div 10 * ISin(A) Div 16384; Z := R * 9 Div 10 * ICos(A) Div 16384;
      Y := Hh + R * 4 Div 10 + (K Mod 3) * R Div 4;
      Case Fr Of
        1 : PSphere(X, Y, Z, 8, 7, 4, M_PINK, -1, 0);
        2 : PSphere(X, Y - 10, Z, 13, 12, 6, M_LEAF, -1, 2);
      Else
        PSphere(X, Y - 10, Z, 16, 15, 8, M_RED, -1, 3);
      End;
    End;
End;

{ une culture : type T (0..12), etape St, croissance G (0..255 dans l'etape) }
Procedure DrawCrop(T, St, G, H : LongInt);
Begin
  If (St = 0) And (T <> 0) And (T <> I_POMME) Then
  Begin
    Seedling(G);
    Exit;
  End;
  Case T Of
    I_BLE : CropWheat(St, G, H);
    I_CAROTTE : CropCarrot(St, G, H);
    I_TOMATE : CropTomato(St, G, H);
    I_LAITUE : CropLettuce(St, G, H);
    I_CONCOMBRE : CropCucumber(St, G, H);
    I_ECHALOTE : CropShallot(St, G, H);
    I_MAIS : CropCorn(St, G, H);
    I_FRAISE : CropStrawberry(St, G, H);
    I_CHOU : CropCabbage(St, G, H);
    I_BROCOLI : CropBroccoli(St, G, H);
    I_POIVRON : CropPepper(St, G, H);
    I_AUBERGINE : CropEggplant(St, G, H);
    I_CITROUILLE : CropPumpkin(St, G, H);
    I_POMME : AppleTree(60 + St * 60 + G * 50 Div 256, St, H);
  End;
End;

{ ---- arbres, rochers, decor ---- }

Var
  TreeLo : LongInt;   { 1 : arbre simplifie (loin de la camera ou detail bas) }

{ sphere simplifiee (3 bandes) pour les arbres lointains }
Procedure PSphereLo(Cx, Cy, Cz, R, Ry, N, Mat : LongInt);
Begin
  ProfClear;
  Prof(0, Ry); Prof(R * 7 Div 8, Ry Div 2); Prof(R * 7 Div 8, -Ry Div 2); Prof(0, -Ry);
  PartAt(Cx, Cy, Cz, 0, 0);
  Lathe(N, Mat, -1, 0, 0);
End;

{ arbre rond ; Fall : angle de chute (0 debout, 256 couche), direction Fd }
Procedure RoundTree(V, Fall, Fd : LongInt);
Var Hh, R, Sx_, Cx, Cy, Cz, K, Dx, Dz, Lv, Yy : LongInt;
Begin
  Hh := 150 + (V And 3) * 20;
  R := 110 + (V Shr 2 And 3) * 12;
  ProfClear; Prof(0, Hh); Prof(16, Hh); Prof(20, Hh Div 2); Prof(26, 10); Prof(34, 0); Prof(0, 0);
  PartAt(0, 0, 0, Fd, Fall);
  If TreeLo <> 0 Then
  Begin
    Lathe(4, M_BARK, -1, 0, 0);
    PartAt(0, 0, 0, Fd, Fall);
    Cx := 0; Cy := Hh + R * 6 Div 10; Cz := 0;
    PartRot(Cx, Cy, Cz);
    PSphereLo(Cx, Cy, Cz, R * 12 Div 10, R, 7, M_FOLI);
    Exit;
  End;
  Lathe(6, M_BARK, -1, 0, 0);
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Begin Lv := Hh + R * 7 Div 10; Sx_ := 0; Yy := 0; End;
      1 : Begin Lv := Hh + R * 3 Div 10; Sx_ := R * 6 Div 10; Yy := 300; End;
    Else
      Begin Lv := Hh + R * 3 Div 10; Sx_ := R * 6 Div 10; Yy := 800; End;
    End;
    { centre du feuillage, penche avec l'arbre }
    Dx := Sx_ * ISin(Yy + V * 37) Div 16384; Dz := Sx_ * ICos(Yy + V * 37) Div 16384;
    Cx := Dx; Cy := Lv; Cz := Dz;
    PartAt(0, 0, 0, Fd, Fall);
    PartRot(Cx, Cy, Cz);
    If K = 0 Then PSphere(Cx, Cy, Cz, R, R * 85 Div 100, 10, M_FOLI, -1, 0)
    Else PSphere(Cx, Cy, Cz, R * 7 Div 10, R * 6 Div 10, 8, M_FOLI, -1, 0);
  End;
End;

Procedure Pine(V : LongInt);
Var Hh, K, R : LongInt;
Begin
  Hh := 260 + (V And 3) * 30;
  If TreeLo <> 0 Then
  Begin
    PCyl(0, 0, 0, 60, 16, 12, 4, M_BARK, -1);
    PCyl(0, 0, 50, Hh + 40, 110, 0, 6, M_LEAFD, M_LEAFD);
    Exit;
  End;
  PCyl(0, 0, 0, 60, 16, 12, 6, M_BARK, -1);
  For K := 0 To 2 Do
  Begin
    R := 110 - K * 28;
    PCyl(0, 0, 50 + K * (Hh - 60) Div 3, 50 + K * (Hh - 60) Div 3 + 130 - K * 20, R, 0, 8, M_LEAFD, M_LEAFD);
  End;
End;

Procedure Stump;
Begin
  PCyl(0, 0, 0, 40, 34, 30, 8, M_BARK, M_WOOD);
  PCyl(0, 0, 40, 42, 20, 18, 8, M_WOOD, M_STRAW);
  PBoxTilt(20, 0, -6, 52, 12, 6, -14, 0, M_BARK, M_BARK);
  PBoxTilt(-50, 0, -6, -18, 12, 6, 14, 0, M_BARK, M_BARK);
  PBoxTilt(-6, 0, 18, 6, 12, 48, 0, -14, M_BARK, M_BARK);
End;

Procedure Rock(V, Big : LongInt);
Var R : LongInt;
Begin
  If Big <> 0 Then R := 80 Else R := 40;
  R := R + (V And 7) * 3;
  ProfClear; Prof(0, R * 7 Div 10); Prof(R * 7 Div 10, R * 6 Div 10); Prof(R, R Div 4); Prof(R * 9 Div 10, 0);
  Prof(0, 0);
  PartAt((V And 7) - 4, 0, 0, V * 41, 0);
  Lathe(7, M_ROCK, -1, 16, 1);
  If Big <> 0 Then
  Begin
    PartAt(R * 7 Div 10, 0, R Div 3, V * 13, 0);
    ProfClear; Prof(0, R Div 2); Prof(R Div 2, R * 4 Div 10); Prof(R * 6 Div 10, 0); Prof(0, 0);
    Lathe(6, M_ROCK, -1, 20, 1);
  End;
End;

Procedure Weed(V : LongInt);
Var K, N : LongInt;
Begin
  N := 5 + (V And 3);
  For K := 0 To N - 1 Do
    Blade(((V Shr K) And 31) - 16, 0, ((V Shr (K + 2)) And 31) - 16, K * 1024 Div N + V, 40 + (K Mod 3) * 20,
          36 + ((V Shr K) And 15) * 2, 10, M_WILD + (K And 1) * (M_LEAFD - M_WILD));
  If (V And 8) <> 0 Then PSphere(10, 40, -6, 6, 5, 5, M_YELLOW, -1, 0);
End;

Procedure Bush(V : LongInt);
Begin
  PSphere(0, 44, 0, 60, 46, 8, M_FOLI, -1, 0);
  PSphere(40, 30, 24, 40, 30, 6, M_FOLI, -1, 0);
  If (V And 1) <> 0 Then
  Begin
    PSphere(-30, 60, -30, 6, 6, 4, M_TOMATO, -1, 2);
    PSphere(20, 70, -40, 6, 6, 4, M_TOMATO, -1, 2);
    PSphere(-10, 80, 30, 6, 6, 4, M_TOMATO, -1, 2);
  End;
End;

Procedure Flowers(V : LongInt);
Var K, X, Z, M : LongInt;
Begin
  For K := 0 To 4 Do
  Begin
    X := ((V Shr K) And 127) - 64; Z := ((V Shr (K + 4)) And 127) - 64;
    Stick(X, 0, Z, X, 30, Z, 2, M_LEAF);
    Case (K + V) Mod 3 Of
      0 : M := M_PINK;
      1 : M := M_YELLOW;
    Else
      M := M_WHITE;
    End;
    PSphere(X, 34, Z, 10, 6, 5, M, -1, 0);
    PSphere(X, 38, Z, 4, 3, 4, M_YELLOW, -1, 0);
  End;
End;

Procedure Reed(V : LongInt);
Var K, X, Z : LongInt;
Begin
  For K := 0 To 3 Do
  Begin
    X := ((V Shr K) And 63) - 32; Z := ((V Shr (K + 3)) And 63) - 32;
    Stick(X, -20, Z, X + 4, 90, Z, 2, M_LEAF);
    PCyl(X + 4, Z, 70, 96, 5, 5, 4, M_LEATHER, M_LEATHER);
    Blade(X, 0, Z, K * 256, 30, 70, 8, M_LEAF);
  End;
End;

{ cloture : Mask bit 0 vers l'est (+x), bit 1 vers le sud (+z) }
Procedure Fence(Mask : LongInt);
Begin
  PBox(-8, 0, -8, 8, 70, 8, M_WOOD, M_WOOD);
  If (Mask And 1) <> 0 Then
  Begin
    PBox(0, 40, -4, 256, 50, 4, M_WOOD, M_WOOD);
    PBox(0, 18, -4, 256, 28, 4, M_WOOD, M_WOOD);
  End;
  If (Mask And 2) <> 0 Then
  Begin
    PBox(-4, 40, 0, 4, 50, 256, M_WOOD, M_WOOD);
    PBox(-4, 18, 0, 4, 28, 256, M_WOOD, M_WOOD);
  End;
End;

Procedure SignPost;
Begin
  PBox(-6, 0, -6, 6, 90, 6, M_WOOD, M_WOOD);
  PBox(-50, 70, -4, 50, 120, 4, M_WOOD, M_WOOD);
  PBox(-44, 76, -6, 44, 114, -4, M_WALL, M_WALL);
End;

Procedure Well;
Begin
  PCyl(0, 0, 0, 60, 70, 70, 10, M_ROCK, M_WATER);
  PBox(-70, 0, -6, -58, 150, 6, M_WOOD, M_WOOD);
  PBox(58, 0, -6, 70, 150, 6, M_WOOD, M_WOOD);
  PBox(-90, 150, -60, 0, 158, 60, M_ROOF, M_ROOF);
  PBox(0, 150, -60, 90, 158, 60, M_ROOF, M_ROOF);
  PBox(-60, 120, -3, 60, 126, 3, M_WOOD, M_WOOD);
  PCyl(0, 0, 70, 96, 14, 16, 6, M_METAL, M_METAL);
End;

Procedure Gate(Open : LongInt);
Begin
  PBox(-120, 0, -10, -100, 110, 10, M_WOOD, M_WOOD);
  PBox(100, 0, -10, 120, 110, 10, M_WOOD, M_WOOD);
  If Open = 0 Then
  Begin
    PBox(-100, 70, -6, -50, 86, 6, M_RED, M_RED);
    PBox(-50, 70, -6, 0, 86, 6, M_WHITE, M_WHITE);
    PBox(0, 70, -6, 50, 86, 6, M_RED, M_RED);
    PBox(50, 70, -6, 100, 86, 6, M_WHITE, M_WHITE);
  End;
End;

Procedure Lamp;
Begin
  PBox(-5, 0, -5, 5, 170, 5, M_SUIT, M_SUIT);
  PBox(-16, 170, -16, 16, 200, 16, M_YELLOW, M_YELLOW);
  PCyl(0, 0, 200, 220, 22, 0, 4, M_SUIT, M_SUIT);
End;

Procedure Bench;
Begin
  PBox(-90, 34, -24, 90, 42, 24, M_WOOD, M_WOOD);
  PBox(-90, 42, 18, 90, 80, 24, M_WOOD, M_WOOD);
  PBox(-80, 0, -20, -70, 34, 20, M_SUIT, M_SUIT);
  PBox(70, 0, -20, 80, 34, 20, M_SUIT, M_SUIT);
End;

Procedure Fountain(T : LongInt);
Begin
  PCyl(0, 0, 0, 40, 200, 200, 12, M_ROCK, M_WATER);
  PCyl(0, 0, 40, 120, 26, 20, 8, M_ROCK, M_ROCK);
  PCyl(0, 0, 120, 130, 70, 70, 10, M_ROCK, M_WATER);
  PSphere(0, 150 + (T And 7) * 2, 0, 18, 22, 6, M_WATER, -1, 3);
End;

Procedure Post;
Begin
  PCyl(0, 0, -40, 40, 12, 12, 6, M_BARK, M_WOOD);
End;

{ ==================================================================== }
{ Le monde : carte, parcelles, batiments, recettes                      }
{ ==================================================================== }

Const
  { batiments }
  B_HOUSE = 1; B_BARN = 2; B_KIOSK = 3; B_MILL = 4; B_KITCHEN = 5; B_BAKERY = 6; B_POPCORN = 7; B_CANNERY = 8;
  B_BANK = 9; B_SHOP = 10; B_INN = 11; B_HALL = 12; B_VHOUSE = 13; B_HUT = 14; B_WORKS = 15;
  MaxB = 24;
  BldName : Array[1..15] Of String[28] = (
    'Maison du fermier', 'Grange', 'Kiosque '#133' l'#130'gumes', 'Moulin', 'Cuisine', 'Boulangerie',
    'Machine '#133' ma'#139's souffl'#130, 'Conserverie', 'Banque de Clairvallon', 'Graineterie',
    'Auberge du Pr'#130' Fleuri', 'Mairie', 'Maison', 'Cabane du p'#136'cheur', 'Bureau d''embauche');
  { usines : niveau requis, prix, bois et pierres }
  FacLv : Array[B_MILL..B_CANNERY] Of LongInt = (2, 3, 4, 5, 6);
  FacCost : Array[B_MILL..B_CANNERY] Of LongInt = (300, 600, 1000, 1400, 2000);
  FacWood : Array[B_MILL..B_CANNERY] Of LongInt = (10, 15, 20, 15, 25);
  FacStone : Array[B_MILL..B_CANNERY] Of LongInt = (5, 8, 15, 10, 15);

  { recettes : batiment, entrees (objet, quantite) x 3, produit, duree (s), niveau }
  NREC = 13;
  RecBld : Array[0..NREC - 1] Of LongInt = (
    B_MILL, B_KITCHEN, B_KITCHEN, B_KITCHEN, B_BAKERY, B_BAKERY, B_BAKERY, B_POPCORN, B_CANNERY, B_CANNERY,
    B_CANNERY, B_CANNERY, B_KITCHEN);
  RecIn1 : Array[0..NREC - 1] Of LongInt = (
    I_BLE, I_TOMATE, I_CHOU, I_LAITUE, I_FARINE, I_CAROTTE, I_CITROUILLE, I_MAIS, I_FRAISE, I_CONCOMBRE,
    I_POMME, I_AUBERGINE, I_BROCOLI);
  RecQ1 : Array[0..NREC - 1] Of LongInt = (3, 3, 2, 1, 2, 3, 1, 2, 4, 3, 3, 1, 2);
  RecIn2 : Array[0..NREC - 1] Of LongInt = (-1, -1, I_ECHALOTE, I_TOMATE, -1, I_ECHALOTE, I_FARINE, -1, -1, -1,
    -1, I_POIVRON, I_ECHALOTE);
  RecQ2 : Array[0..NREC - 1] Of LongInt = (0, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1);
  RecIn3 : Array[0..NREC - 1] Of LongInt = (-1, -1, -1, I_CONCOMBRE, -1, -1, -1, -1, -1, -1, -1, I_TOMATE, -1);
  RecQ3 : Array[0..NREC - 1] Of LongInt = (0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0);
  RecOut : Array[0..NREC - 1] Of LongInt = (
    I_FARINE, I_SAUCE, I_SOUPE, I_SALADE, I_PAIN, I_CAROFOUR, I_TARTE, I_POPCORN, I_CONFITURE, I_CORNICHON,
    I_JUS, I_RATATOUILLE, I_SOUPE);
  RecSec : Array[0..NREC - 1] Of LongInt = (20, 30, 40, 25, 40, 35, 55, 18, 40, 35, 30, 60, 40);

  { parcelles : 12 de la ferme, 8 de la foret, le verger }
  NPAR = 21;
  ParX : Array[0..NPAR - 1] Of LongInt = (20, 28, 36, 44, 20, 28, 36, 44, 20, 28, 36, 44, 20, 28, 36, 44, 20, 28,
    36, 44, 52);
  ParZ : Array[0..NPAR - 1] Of LongInt = (38, 38, 38, 38, 46, 46, 46, 46, 54, 54, 54, 54, 12, 12, 12, 12, 20, 20,
    20, 20, 56);
  ParLv : Array[0..NPAR - 1] Of LongInt = (1, 1, 2, 3, 2, 3, 4, 5, 4, 5, 6, 7, 3, 3, 4, 5, 2, 2, 3, 4, 4);
  ParCost : Array[0..NPAR - 1] Of LongInt = (0, 150, 400, 900, 300, 700, 1200, 1800, 1100, 1600, 2400, 3200,
    600, 700, 1000, 1500, 250, 300, 500, 900, 1300);

  { villageois qui passent des commandes }
  NPCN = 6;
  NpcName : Array[0..NPCN - 1] Of String[24] = (
    'M. Aur'#138'le L'#130'cu', 'Mme P'#130'tunia', 'Rosa', 'M. le maire Bastien', 'Gaston', 'Lili');
  NpcJob : Array[0..NPCN - 1] Of String[24] = (
    'banquier', 'grainet'#138're', 'aubergiste', 'maire', 'p'#136'cheur', 'petite voisine');

Var
  { cases }
  TGr, TOb, TOv, TPar, TBl, TCrop, TWet, TFl : Array[0..MN - 1] Of Byte;
  TCp : Array[0..MN - 1] Of LongInt;
  { parcelles }
  ParOwn : Array[0..NPAR - 1] Of LongInt;
  { batiments }
  NB : LongInt;
  BK, BX, BZ, BW, BH, BDir, BBuilt, BDoorX, BDoorZ, BOutN, BJobN, BJobT, BAnim : Array[0..MaxB - 1] Of LongInt;
  BJob : Array[0..MaxB - 1, 0..2] Of LongInt;
  BOut : Array[0..MaxB - 1, 0..5] Of LongInt;

Function TI(X, Z : LongInt) : LongInt;
Begin
  TI := Z * MW + X;
End;

Function InMap(X, Z : LongInt) : Boolean;
Begin
  InMap := (X >= 0) And (Z >= 0) And (X < MW) And (Z < MH);
End;

Procedure SetGr(X, Z, G : LongInt);
Begin
  If InMap(X, Z) Then TGr[TI(X, Z)] := G;
End;

Procedure SetOb(X, Z, O, V : LongInt);
Begin
  If InMap(X, Z) Then
  Begin
    TOb[TI(X, Z)] := O; TOv[TI(X, Z)] := V;
  End;
End;

Function BldAt(X, Z : LongInt) : LongInt;
Begin
  If Not InMap(X, Z) Then BldAt := -1 Else BldAt := TBl[TI(X, Z)] - 1;
End;

{ un batiment : tuiles (X, Z) a (X + W - 1, Z + H - 1), porte du cote Dir
  (0 nord, 1 est, 2 sud, 3 ouest) }
Function AddBld(K, X, Z, W, H, Dir : LongInt) : LongInt;
Var I, J, B : LongInt;
Begin
  B := NB; Inc(NB);
  BK[B] := K; BX[B] := X; BZ[B] := Z; BW[B] := W; BH[B] := H; BDir[B] := Dir; BBuilt[B] := 1;
  BOutN[B] := 0; BJobN[B] := 0; BJobT[B] := 0; BAnim[B] := 0;
  For J := Z To Z + H - 1 Do
    For I := X To X + W - 1 Do
    Begin
      TBl[TI(I, J)] := B + 1;
      TOb[TI(I, J)] := O_BLD;
      TGr[TI(I, J)] := G_FLOOR;
    End;
  { case devant la porte }
  Case Dir Of
    0 : Begin BDoorX[B] := X + W Div 2; BDoorZ[B] := Z - 1; End;
    1 : Begin BDoorX[B] := X + W; BDoorZ[B] := Z + H Div 2; End;
    2 : Begin BDoorX[B] := X + W Div 2; BDoorZ[B] := Z + H; End;
  Else
    Begin BDoorX[B] := X - 1; BDoorZ[B] := Z + H Div 2; End;
  End;
  AddBld := B;
End;

Function FindBld(K : LongInt) : LongInt;
Var B : LongInt;
Begin
  FindBld := -1;
  For B := 0 To NB - 1 Do
    If BK[B] = K Then
    Begin
      FindBld := B;
      Exit;
    End;
End;

Function ParAt(X, Z : LongInt) : LongInt;
Begin
  If Not InMap(X, Z) Then ParAt := 255 Else ParAt := TPar[TI(X, Z)];
End;

Function Owned(X, Z : LongInt) : Boolean;
Var P : LongInt;
Begin
  P := ParAt(X, Z);
  Owned := (P < NPAR) And (ParOwn[P] <> 0);
End;

Procedure Path(X1, Z1, X2, Z2 : LongInt);
Var X, Z : LongInt;
Begin
  For Z := MinI(Z1, Z2) To MaxI(Z1, Z2) Do
    For X := MinI(X1, X2) To MaxI(X1, X2) Do
      If InMap(X, Z) And (TGr[TI(X, Z)] <> G_WATER) And (TOb[TI(X, Z)] <> O_BLD) Then
      Begin
        TGr[TI(X, Z)] := G_PATH;
        If TOb[TI(X, Z)] <> O_GATE Then TOb[TI(X, Z)] := O_NONE;
      End;
End;

{ remplit une zone d'objets au hasard (densite sur 100) }
Procedure Scatter(X1, Z1, X2, Z2, O, Dens : LongInt);
Var X, Z : LongInt;
Begin
  For Z := Z1 To Z2 Do
    For X := X1 To X2 Do
      If InMap(X, Z) And (TOb[TI(X, Z)] = O_NONE) And (TGr[TI(X, Z)] <= G_WILD) And (Rnd(100) < Dens) Then
      Begin
        TOb[TI(X, Z)] := O; TOv[TI(X, Z)] := Rnd(31);
      End;
End;

Procedure BuildMap;
Var X, Z, K, Dx, Dz, D, B, Sd : LongInt;
Begin
  Sd := Seed;
  Seed := 20260;
  FillChar(TGr, SizeOf(TGr), G_GRASS); FillChar(TOb, SizeOf(TOb), O_NONE); FillChar(TOv, SizeOf(TOv), 0);
  FillChar(TPar, SizeOf(TPar), 255); FillChar(TBl, SizeOf(TBl), 0); FillChar(TCrop, SizeOf(TCrop), 0);
  FillChar(TWet, SizeOf(TWet), 0); FillChar(TFl, SizeOf(TFl), 0); FillChar(TCp, SizeOf(TCp), 0);
  NB := 0;
  { lac au sud-ouest (ellipse), plage }
  For Z := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
    Begin
      Dx := (X - 16) * 100 Div 13; Dz := (Z - 76) * 100 Div 11;
      D := Dx * Dx + Dz * Dz + (Hash(X, Z, 7) Mod 900);
      If D < 10000 Then TGr[TI(X, Z)] := G_WATER
      Else If D < 15500 Then TGr[TI(X, Z)] := G_SAND;
    End;
  { friche (herbe sauvage) sur les parcelles de la ferme non achetees }
  For K := 0 To NPAR - 1 Do
    For Z := ParZ[K] To ParZ[K] + 7 Do
      For X := ParX[K] To ParX[K] + 7 Do
      Begin
        TPar[TI(X, Z)] := K;
        If K < 12 Then TGr[TI(X, Z)] := G_WILD;
      End;
  { bordure de foret infranchissable }
  For Z := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
      If (X < 3) Or (Z < 3) Or (X > MW - 4) Or (Z > MH - 4) Then
        If TGr[TI(X, Z)] <> G_WATER Then
        Begin
          TOb[TI(X, Z)] := O_BORDER; TOv[TI(X, Z)] := Hash(X, Z, 3) And 255;
        End;
  { forets : celle des parcelles (a defricher) et la foret sauvage }
  For K := 12 To 19 Do Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_TREE, 55);
  For K := 12 To 19 Do Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_PINE, 30);
  For K := 12 To 19 Do Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_BUSH, 15);
  Scatter(3, 3, 19, 30, O_PINE, 45); Scatter(3, 3, 19, 30, O_TREE, 40);
  Scatter(52, 3, 66, 24, O_TREE, 45); Scatter(52, 3, 66, 24, O_PINE, 35);
  Scatter(20, 3, 51, 11, O_PINE, 40); Scatter(20, 3, 51, 11, O_TREE, 40);
  Scatter(67, 3, 92, 22, O_TREE, 35); Scatter(67, 3, 92, 22, O_PINE, 25);
  Scatter(3, 86, 92, 92, O_TREE, 40);
  Scatter(56, 62, 92, 92, O_TREE, 12); Scatter(30, 62, 56, 92, O_TREE, 10);
  Scatter(3, 30, 17, 58, O_TREE, 20);
  { routes }
  Path(18, 34, 90, 35);
  Path(18, 26, 19, 64);
  Path(22, 33, 23, 33);
  Path(60, 35, 61, 62);
  Path(66, 26, 67, 58);
  Path(68, 36, 86, 37);
  Path(68, 44, 86, 44);
  { place du village (paves) }
  For Z := 37 To 43 Do
    For X := 70 To 80 Do
    Begin
      TGr[TI(X, Z)] := G_COBBLE; TOb[TI(X, Z)] := O_NONE;
    End;
  { batiments de la ferme }
  Dummy := AddBld(B_HOUSE, 20, 29, 4, 3, 2);
  Dummy := AddBld(B_BARN, 25, 28, 4, 4, 2);
  B := AddBld(B_KIOSK, 52, 32, 3, 2, 2);
  Dummy := AddBld(B_MILL, 30, 29, 3, 3, 2);
  Dummy := AddBld(B_KITCHEN, 34, 29, 3, 3, 2);
  Dummy := AddBld(B_BAKERY, 38, 29, 3, 3, 2);
  Dummy := AddBld(B_POPCORN, 42, 29, 3, 3, 2);
  Dummy := AddBld(B_CANNERY, 46, 29, 3, 3, 2);
  For K := 0 To NB - 1 Do
    If (BK[K] >= B_MILL) And (BK[K] <= B_CANNERY) Then BBuilt[K] := 0;
  SetOb(24, 33, O_WELL, 0);
  { village }
  Dummy := AddBld(B_BANK, 82, 38, 4, 4, 3);
  Dummy := AddBld(B_SHOP, 70, 31, 4, 3, 2);
  Dummy := AddBld(B_INN, 75, 30, 5, 4, 2);
  Dummy := AddBld(B_HALL, 71, 46, 5, 3, 0);
  Dummy := AddBld(B_WORKS, 63, 30, 3, 3, 1);
  Dummy := AddBld(B_VHOUSE, 82, 30, 3, 3, 2);
  Dummy := AddBld(B_VHOUSE, 82, 46, 3, 3, 0);
  Dummy := AddBld(B_VHOUSE, 77, 46, 3, 3, 0);
  Dummy := AddBld(B_VHOUSE, 87, 39, 3, 3, 3);
  Dummy := AddBld(B_VHOUSE, 63, 48, 3, 3, 1);
  SetOb(75, 40, O_FOUNT, 0);
  SetOb(72, 42, O_BENCH, 0); SetOb(78, 38, O_BENCH, 0);
  SetOb(70, 37, O_LAMP, 0); SetOb(80, 37, O_LAMP, 0); SetOb(70, 43, O_LAMP, 0); SetOb(80, 43, O_LAMP, 0);
  { lac : ponton et cabane du pecheur }
  For Z := 63 To 68 Do
  Begin
    TGr[TI(18, Z)] := G_PLANK; TGr[TI(19, Z)] := G_PLANK; TOb[TI(18, Z)] := O_NONE; TOb[TI(19, Z)] := O_NONE;
  End;
  Dummy := AddBld(B_HUT, 22, 60, 3, 3, 3);
  For Z := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
      If (TGr[TI(X, Z)] = G_SAND) And (TOb[TI(X, Z)] = O_NONE) And (Hash(X, Z, 11) Mod 9 = 0) Then
        SetOb(X, Z, O_REED, Hash(X, Z, 12) And 255);
  { barriere du lac (niveau 3) et de la foret (niveau 2) }
  SetOb(18, 57, O_GATE, 3); SetOb(19, 57, O_GATE, 3);
  { friche : herbes, pierres, souches, buissons }
  For K := 0 To 11 Do
  Begin
    Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_WEED, 30);
    Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_ROCK, 8);
    Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_STUMP, 4);
    If K > 0 Then
    Begin
      Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_BIGROCK, 3);
      Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_BUSH, 4);
      Scatter(ParX[K], ParZ[K], ParX[K] + 7, ParZ[K] + 7, O_TREE, 3);
    End;
  End;
  { verger : pommiers deja plantes }
  For Z := 0 To 2 Do
    For X := 0 To 2 Do
    Begin
      K := TI(53 + X * 3, 57 + Z * 3);
      TOb[K] := O_NONE; TCrop[K] := I_POMME + 1; TCp[K] := 600000 + Hash(X, Z, 5) * 4;
    End;
  { fleurs et buissons du decor }
  Scatter(56, 40, 64, 60, O_FLOWER, 6); Scatter(66, 50, 92, 62, O_FLOWER, 5); Scatter(20, 62, 50, 75, O_FLOWER, 4);
  Scatter(56, 40, 64, 60, O_BUSH, 4); Scatter(30, 62, 56, 92, O_BUSH, 4);
  { clotures autour de la ferme de depart }
  For X := 20 To 27 Do
    If TOb[TI(X, 37)] = O_NONE Then SetOb(X, 37, O_FENCE, 1);
  { panneaux }
  SetOb(50, 33, O_SIGN, 1); SetOb(68, 33, O_SIGN, 2); SetOb(20, 59, O_SIGN, 3); SetOb(17, 27, O_SIGN, 4);
  { la premiere parcelle est un peu defrichee }
  For Z := 38 To 40 Do
    For X := 20 To 23 Do
    Begin
      K := TI(X, Z);
      If (Z = 38) And (X < 22) Then
      Begin
        TGr[K] := G_SOIL; TOb[K] := O_NONE;
      End;
    End;
  Seed := Sd;
End;

{ ==================================================================== }
{ La partie : etat, inventaire, actions                                 }
{ ==================================================================== }

Const
  STEPMS = 40;
  PRAD = 52;                       { rayon du fermier (collisions) }
  MaxE = 20; MaxPath = 200; MaxFt = 16; MaxFall = 6;
  E_NPC = 1; E_CUST = 2; E_WORK = 3;
  { roles des ouvriers }
  W_HARV = 0; W_WATER = 1; W_CARRY = 2;
  WorkName : Array[0..2] Of String[16] = ('R'#130'colteur', 'Arroseur', 'Porteur');
  { places des villageois (cases) et direction }
  NpcX : Array[0..NPCN - 1] Of LongInt = (80, 72, 77, 73, 21, 68);
  NpcZ : Array[0..NPCN - 1] Of LongInt = (40, 35, 35, 45, 63, 41);
  NpcA : Array[0..NPCN - 1] Of LongInt = (768, 512, 512, 0, 768, 256);
  NOBJ = 22;

Var
  { partie }
  Money, XP, Level, Day, DayMs, Weather, Diff, SpeedOpt, Paused, GameOver, GameMs, Frm, Tick : LongInt;
  Bag, Barn, Shelf : Array[0..NITEM - 1] Of LongInt;
  Seeds : Array[0..NCROP - 1] Of LongInt;
  BagLv, AxeLv, PickLv, CanLv, BootLv, ShelfLv, Water, Tool, SeedSel : LongInt;
  Loan, Savings, Repute : LongInt;
  { fermier }
  PX, PZ, PA, PAn, PMove, PActT, PActK, PStep, InBoat, FishSt, FishT, BoatX, BoatZ, BoatA, RowAn : LongInt;
  WalkN, WalkP, WalkTx, WalkTz, WalkAct, WalkBld : LongInt;
  WalkPath : Array[0..MaxPath - 1] Of LongInt;
  KeyT : Array[0..5] Of LongInt;
  { personnages }
  EOn, EK, ENpc, EX, EZ, EA, EAn, ESt, ET, ELook, EWant, EWQ, EPrem, EPat, ECarry, ECq, ERole, EBub, EBubT, EPl, EPp,
    EGx, EGz, ESlot, EMov : Array[0..MaxE - 1] Of LongInt;
  EPath : Array[0..MaxE - 1, 0..MaxPath - 1] Of LongInt;
  NWork, CustT, NServed, NAngry : LongInt;
  { textes flottants, arbres qui tombent }
  FtOn, FtX, FtY, FtZ, FtT, FtC, FtI : Array[0..MaxFt - 1] Of LongInt;
  FtS : Array[0..MaxFt - 1] Of String[24];
  FlOn, FlX, FlZ, FlT, FlD, FlV : Array[0..MaxFall - 1] Of LongInt;
  { commandes des villageois }
  OrdOn, OrdIt1, OrdQ1, OrdIt2, OrdQ2, OrdMoney, OrdXP, OrdWait : Array[0..NPCN - 1] Of LongInt;
  { objectifs et compteurs }
  ObjIdx, CWeed, CRock, CTree, CPlow, CSow, CWaterN, CHarv, CSold, CMade, CDeliv, CBoat, CFish, CParcel, CHired,
    CBuilt, CSauce, CFlour, CUpgr, CStump : LongInt;
  Msg, LastMsg, Hint : String;
  MsgT : LongInt;
  { chemins (recherche en largeur) }
  BfsPrev : Array[0..MN - 1] Of LongInt;
  BfsQ : Array[0..MN - 1] Of LongInt;
  BfsMark : Array[0..MN - 1] Of LongInt;
  BfsGen : LongInt;
  Reported, Medal, Best, PanelDirty, BarDirty : LongInt;

Procedure SetMsg(S : String);
Begin
  Msg := S; MsgT := 150;
End;

Function Plur(N, It : LongInt) : String;
Begin
  If N > 1 Then Plur := IStr(N) + ' ' + ItemPlur[It] Else Plur := IStr(N) + ' ' + ItemName[It];
End;

{ ---- textes flottants ---- }

Procedure Float(X, Z, Y : LongInt; S : String; C, Ic : LongInt);
Var K, B : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  B := 0;
  For K := 0 To MaxFt - 1 Do
    If FtOn[K] = 0 Then
    Begin
      B := K;
      Break;
    End
    Else If FtT[K] > FtT[B] Then B := K;
  FtOn[B] := 1; FtX[B] := X; FtZ[B] := Z; FtY[B] := Y; FtT[B] := 0; FtS[B] := S; FtC[B] := C; FtI[B] := Ic;
End;

{ ---- argent, experience, niveaux ---- }

Function XPFor(L : LongInt) : LongInt;
Begin
  XPFor := 50 * (L - 1) * L;
End;

Procedure LevelUp; Forward;

Procedure AddXP(N : LongInt);
Begin
  XP := XP + N;
  PanelDirty := 1;
  While (Level < 20) And (XP >= XPFor(Level + 1)) Do
  Begin
    Inc(Level);
    LevelUp;
  End;
End;

Procedure AddMoney(N : LongInt);
Begin
  Money := Money + N;
  PanelDirty := 1;
End;

Function SpeedPct : LongInt;
Begin
  Case SpeedOpt Of
    0 : SpeedPct := 60;
    1 : SpeedPct := 100;
  Else
    SpeedPct := 180;
  End;
End;

{ ---- inventaire ---- }

Function BagCap : LongInt;
Begin
  Case BagLv Of
    1 : BagCap := 10;
    2 : BagCap := 16;
    3 : BagCap := 24;
  Else
    BagCap := 36;
  End;
End;

Function CanCap : LongInt;
Begin
  Case CanLv Of
    1 : CanCap := 6;
    2 : CanCap := 12;
  Else
    CanCap := 24;
  End;
End;

Function ShelfCap : LongInt;
Begin
  ShelfCap := 20 + ShelfLv * 15;
End;

Function BagCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NITEM - 1 Do N := N + Bag[K];
  BagCount := N;
End;

Function ShelfCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NITEM - 1 Do N := N + Shelf[K];
  ShelfCount := N;
End;

Function BagAdd(It, N : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := MinI(N, BagCap - BagCount);
  If R < 0 Then R := 0;
  Bag[It] := Bag[It] + R;
  BagAdd := R;
  BarDirty := 1; PanelDirty := 1;
End;

{ objets que l'on connait (pour les clients et les commandes) }
Function ItemKnown(It : LongInt) : Boolean;
Var K : LongInt;
Begin
  If It < NCROP Then ItemKnown := CropLv[It] <= Level
  Else If (It = I_POISSON) Then ItemKnown := Level >= 3
  Else If It >= I_POISSON Then ItemKnown := False
  Else
  Begin
    ItemKnown := False;
    For K := 0 To NREC - 1 Do
      If (RecOut[K] = It) And (FindBld(RecBld[K]) >= 0) And (BBuilt[FindBld(RecBld[K])] <> 0) Then ItemKnown := True;
  End;
End;

Function SellPrice(It : LongInt) : LongInt;
Begin
  Case Diff Of
    0 : SellPrice := ItemPrice[It] * 12 Div 10;
    1 : SellPrice := ItemPrice[It];
  Else
    SellPrice := ItemPrice[It] * 9 Div 10;
  End;
End;

{ valeur de la ferme (pointage) : argent, epargne, stocks, parcelles, batiments, outils - pret }
Function FarmValue : LongInt;
Var K, V : LongInt;
Begin
  V := Money + Savings - Loan;
  For K := 0 To NITEM - 1 Do V := V + (Bag[K] + Barn[K] + Shelf[K]) * ItemPrice[K];
  For K := 0 To NPAR - 1 Do
    If ParOwn[K] <> 0 Then V := V + ParCost[K] + 100;
  For K := 0 To NB - 1 Do
    If (BK[K] >= B_MILL) And (BK[K] <= B_CANNERY) And (BBuilt[K] <> 0) Then V := V + FacCost[BK[K]];
  V := V + (AxeLv + PickLv + CanLv + BagLv + BootLv + ShelfLv - 6) * 250 + NWork * 150;
  FarmValue := V;
End;

{ ---- passage sur les cases ---- }

Function GateOpen(K : LongInt) : Boolean;
Begin
  GateOpen := Level >= TOv[K];
End;

Function Walkable(X, Z : LongInt) : Boolean;
Var K, O, G : LongInt;
Begin
  Walkable := False;
  If Not InMap(X, Z) Then Exit;
  K := TI(X, Z);
  G := TGr[K]; O := TOb[K];
  If (G = G_WATER) Or (G = G_DEEP) Then Exit;
  If (O = O_NONE) Or (O = O_WEED) Or (O = O_FLOWER) Or (O = O_REED) Then Walkable := True
  Else If O = O_GATE Then Walkable := GateOpen(K);
  If (TCrop[K] = I_POMME + 1) And (TCp[K] >= 256000) Then Walkable := False;
End;

Function Sailable(X, Z : LongInt) : Boolean;
Begin
  Sailable := InMap(X, Z) And (TGr[TI(X, Z)] = G_WATER);
End;

{ le point (X, Z) du monde, au rayon R, est-il libre ? }
Function FreeAt(X, Z, R : LongInt) : Boolean;
Var A, B, C, D : LongInt;
Begin
  A := (X - R) Div TS; B := (X + R) Div TS; C := (Z - R) Div TS; D := (Z + R) Div TS;
  If InBoat <> 0 Then
    FreeAt := Sailable(A, C) And Sailable(B, C) And Sailable(A, D) And Sailable(B, D)
  Else
    FreeAt := Walkable(A, C) And Walkable(B, C) And Walkable(A, D) And Walkable(B, D);
End;

{ recherche en largeur de (Sx, Sz) vers une case voisine de la cible
  (Adj) ou la cible elle-meme ; resultat dans Pth (de la fin au debut) }
Function FindPath(Sx, Sz, Tx, Tz, Adj : LongInt; Var Pth : Array Of LongInt) : LongInt;
Var Head, Tail, C, N, D, X, Z, Nx, Nz, Goal, L, Lim : LongInt;
Begin
  FindPath := -1;
  If Not InMap(Sx, Sz) Or Not InMap(Tx, Tz) Then Exit;
  Inc(BfsGen);
  Head := 0; Tail := 0;
  C := TI(Sx, Sz);
  BfsQ[Tail] := C; Inc(Tail); BfsMark[C] := BfsGen; BfsPrev[C] := -1;
  Goal := -1;
  Lim := 0;
  While (Head < Tail) And (Goal < 0) Do
  Begin
    C := BfsQ[Head]; Inc(Head);
    X := C Mod MW; Z := C Div MW;
    If ((Adj = 0) And (X = Tx) And (Z = Tz)) Or ((Adj <> 0) And (AbsI(X - Tx) + AbsI(Z - Tz) = 1)) Then
    Begin
      Goal := C;
      Break;
    End;
    For D := 0 To 3 Do
    Begin
      Case D Of
        0 : Begin Nx := X + 1; Nz := Z; End;
        1 : Begin Nx := X - 1; Nz := Z; End;
        2 : Begin Nx := X; Nz := Z + 1; End;
      Else
        Begin Nx := X; Nz := Z - 1; End;
      End;
      If Not InMap(Nx, Nz) Then Continue;
      N := TI(Nx, Nz);
      If BfsMark[N] = BfsGen Then Continue;
      If (Adj = 0) And (Nx = Tx) And (Nz = Tz) Then
      Begin
      End
      Else If Not Walkable(Nx, Nz) Then Continue;
      BfsMark[N] := BfsGen; BfsPrev[N] := C;
      BfsQ[Tail] := N; Inc(Tail);
    End;
  End;
  If Goal < 0 Then Exit;
  L := 0;
  C := Goal;
  While (C >= 0) And (L < MaxPath) Do
  Begin
    Pth[L] := C; Inc(L);
    C := BfsPrev[C];
  End;
  If L >= MaxPath Then Exit;
  FindPath := L;
End;

{ ---- case devant le fermier ---- }

Procedure FrontTile(Var Tx, Tz : LongInt);
Var X, Z : LongInt;
Begin
  X := PX + 190 * ISin(PA) Div 16384; Z := PZ - 190 * ICos(PA) Div 16384;
  Tx := X Div TS; Tz := Z Div TS;
  If (Tx = PX Div TS) And (Tz = PZ Div TS) Then
  Begin
    X := PX + 260 * ISin(PA) Div 16384; Z := PZ - 260 * ICos(PA) Div 16384;
    Tx := X Div TS; Tz := Z Div TS;
  End;
End;

{ ---- etapes des cultures ---- }

Function CropStage(K : LongInt) : LongInt;
Begin
  CropStage := MinI(3, TCp[K] Div 256000);
End;

Function CropRipe(K : LongInt) : Boolean;
Begin
  CropRipe := (TCrop[K] > 0) And (TCp[K] >= 768000);
End;

{ ---- les villageois et leurs commandes ---- }

Procedure NewOrder(N : LongInt);
Var K, It, Q, V, Tries : LongInt;
Begin
  OrdOn[N] := 1; OrdIt2[N] := -1; OrdQ2[N] := 0;
  Tries := 0;
  Repeat
    It := Rnd(NITEM - 3);
    Inc(Tries);
  Until ItemKnown(It) Or (Tries > 200);
  If Not ItemKnown(It) Then It := I_BLE;
  If It < NCROP Then Q := 3 + Rnd(4) + Level Div 3 Else Q := 1 + Rnd(3);
  OrdIt1[N] := It; OrdQ1[N] := Q;
  V := ItemPrice[It] * Q;
  If (Level >= 3) And (Rnd(2) = 0) Then
  Begin
    Tries := 0;
    Repeat
      K := Rnd(NITEM - 3);
      Inc(Tries);
    Until (ItemKnown(K) And (K <> It)) Or (Tries > 200);
    If ItemKnown(K) And (K <> It) Then
    Begin
      OrdIt2[N] := K;
      If K < NCROP Then OrdQ2[N] := 2 + Rnd(3) Else OrdQ2[N] := 1 + Rnd(2);
      V := V + ItemPrice[K] * OrdQ2[N];
    End;
  End;
  OrdMoney[N] := V * 17 Div 10 + 10;
  OrdXP[N] := V Div 4 + 10;
End;

{ ---- objets poses : couper, casser, arracher ---- }

Procedure TreeFall(X, Z, Dir, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxFall - 1 Do
    If FlOn[K] = 0 Then
    Begin
      FlOn[K] := 1; FlX[K] := X; FlZ[K] := Z; FlT[K] := 0; FlD[K] := Dir; FlV[K] := V;
      Exit;
    End;
End;

Function AxeHits : LongInt;
Begin
  AxeHits := 4 - AxeLv;
End;

Function PickHits : LongInt;
Begin
  PickHits := 4 - PickLv;
End;

Procedure CheckObjectives; Forward;
Procedure OpenBld(B : LongInt); Forward;
Procedure TalkTo(E : LongInt); Forward;
Procedure BoardBoat; Forward;
Procedure LeaveBoat; Forward;

{ l'action de l'outil T sur la case (Tx, Tz) ; Doit : faire (sinon : dire
  seulement si c'est possible) ; rend le nom de l'action dans Hint }
Function ToolAct(T, Tx, Tz : LongInt; Doit : Boolean) : Boolean;
Var K, O, G, C, N, Wx, Wz, H : LongInt; Own : Boolean;
Begin
  ToolAct := False;
  If Not InMap(Tx, Tz) Then Exit;
  K := TI(Tx, Tz);
  O := TOb[K]; G := TGr[K]; C := TCrop[K];
  Own := Owned(Tx, Tz);
  Wx := Tx * TS + 128; Wz := Tz * TS + 128;
  { arracher les herbes (main) }
  If (O = O_WEED) And ((T = T_AUTO) Or (T = T_HOUE) Or (T = T_FAUCILLE)) Then
  Begin
    If Not Own Then Exit;
    ToolAct := True; Hint := 'Arracher les herbes';
    If Not Doit Then Exit;
    TOb[K] := O_NONE;
    Inc(CWeed); AddXP(1);
    Float(Wx, Wz, 60, '+1 XP', C_XP, -1);
    PlaySnd(SN_PULL);
    PActK := 1; PActT := 8;
    Exit;
  End;
  { pierres, souches (pioche) }
  If ((O = O_ROCK) Or (O = O_BIGROCK) Or (O = O_STUMP)) And ((T = T_AUTO) Or (T = T_PIOCHE) Or
     ((T = T_HACHE) And (O = O_STUMP))) Then
  Begin
    If Not Own Then Exit;
    ToolAct := True;
    If O = O_STUMP Then Hint := 'Arracher la souche' Else Hint := 'Casser la pierre';
    If Not Doit Then Exit;
    PActK := 2; PActT := 8;
    H := TOv[K] Shr 5;
    Inc(H);
    If O = O_BIGROCK Then N := PickHits + 2 Else N := PickHits;
    If H < N Then
    Begin
      TOv[K] := (TOv[K] And 31) Or (H Shl 5);
      If O = O_STUMP Then PlaySnd(SN_CHOP) Else PlaySnd(SN_ROCK);
      Exit;
    End;
    TOb[K] := O_NONE; TOv[K] := 0;
    If O = O_STUMP Then
    Begin
      N := BagAdd(I_BOIS, 2);
      Inc(CStump); AddXP(2);
      Float(Wx, Wz, 70, '+2 bois', C_WHITE, I_BOIS);
      PlaySnd(SN_PULL);
    End
    Else
    Begin
      If O = O_BIGROCK Then N := 4 Else N := 1 + Rnd(2);
      N := BagAdd(I_PIERRE, N);
      Inc(CRock); AddXP(2);
      Float(Wx, Wz, 70, '+' + IStr(N) + ' pierre', C_WHITE, I_PIERRE);
      PlaySnd(SN_ROCK);
    End;
    Exit;
  End;
  { arbres, buissons (hache) }
  If ((O = O_TREE) Or (O = O_PINE) Or (O = O_BUSH)) And ((T = T_AUTO) Or (T = T_HACHE)) Then
  Begin
    If Not Own Then
    Begin
      If Doit Then SetMsg('Cette for'#136't ne vous appartient pas : achetez la parcelle (menu Ferme -> Parcelles).');
      Exit;
    End;
    ToolAct := True; Hint := 'Couper l''arbre';
    If O = O_BUSH Then Hint := 'Couper le buisson';
    If Not Doit Then Exit;
    PActK := 3; PActT := 9;
    PlaySnd(SN_CHOP);
    H := (TOv[K] Shr 5) + 1;
    If (O <> O_BUSH) And (H < AxeHits) Then
    Begin
      TOv[K] := (TOv[K] And 31) Or (H Shl 5);
      Exit;
    End;
    If O = O_BUSH Then
    Begin
      TOb[K] := O_NONE;
      N := BagAdd(I_BOIS, 1);
      AddXP(1);
      Float(Wx, Wz, 60, '+1 bois', C_WHITE, I_BOIS);
      Exit;
    End;
    TreeFall(Wx, Wz, PA, TOv[K] And 31);
    If O = O_PINE Then TOv[K] := 200 Else TOv[K] := TOv[K] And 31;
    TOb[K] := O_STUMP; TOv[K] := 0;
    N := BagAdd(I_BOIS, 3 + Rnd(2));
    Inc(CTree); AddXP(4);
    Float(Wx, Wz, 120, '+' + IStr(N) + ' bois', C_WHITE, I_BOIS);
    PlaySnd(SN_FALL);
    Exit;
  End;
  { remplir l'arrosoir (puits, eau) }
  If ((O = O_WELL) Or (G = G_WATER)) And ((T = T_AUTO) Or (T = T_ARROSOIR)) And (InBoat = 0) Then
  Begin
    If Water >= CanCap Then Exit;
    ToolAct := True; Hint := 'Remplir l''arrosoir';
    If Not Doit Then Exit;
    Water := CanCap; PanelDirty := 1;
    PActK := 5; PActT := 8;
    PlaySnd(SN_WATER);
    Float(Wx, Wz, 60, 'Arrosoir plein', C_WBAR, IC_ARROSOIR);
    Exit;
  End;
  { cultures : recolter, arroser }
  If C > 0 Then
  Begin
    If CropRipe(K) And ((T = T_AUTO) Or (T = T_FAUCILLE)) Then
    Begin
      ToolAct := True; Hint := 'R'#130'colter (' + ItemName[C - 1] + ')';
      If Not Doit Then Exit;
      N := CropYield[C - 1];
      If BagCount + N > BagCap Then
      Begin
        SetMsg('Votre sac est plein (' + IStr(BagCount) + '/' + IStr(BagCap) + ') : d'#130'posez la r'#130'colte ' +
               #133' la grange ou au kiosque.');
        PlaySnd(SN_ERR);
        Exit;
      End;
      N := BagAdd(C - 1, N);
      If C - 1 = I_POMME Then TCp[K] := 512000 Else
      Begin
        TCrop[K] := 0; TCp[K] := 0;
      End;
      TWet[K] := 0;
      Inc(CHarv); AddXP(CropXP[C - 1]);
      Float(Wx, Wz, 80, '+' + IStr(N) + ' ' + ItemName[C - 1], C_WHITE, C - 1);
      PlaySnd(SN_HARV);
      PActK := 4; PActT := 8;
      Exit;
    End;
    If (Not CropRipe(K)) And (TWet[K] = 0) And ((T = T_AUTO) Or (T = T_ARROSOIR)) Then
    Begin
      ToolAct := True; Hint := 'Arroser';
      If Not Doit Then Exit;
      If Water <= 0 Then
      Begin
        SetMsg('L''arrosoir est vide : remplissez-le au puits ou au bord du lac.');
        PlaySnd(SN_ERR);
        Exit;
      End;
      Dec(Water); TWet[K] := 1; PanelDirty := 1;
      Inc(CWaterN); AddXP(1);
      PlaySnd(SN_WATER);
      PActK := 5; PActT := 8;
      Exit;
    End;
    Exit;
  End;
  { labourer }
  If ((G = G_GRASS) Or (G = G_WILD)) And (O = O_NONE) And ((T = T_AUTO) Or (T = T_HOUE)) Then
  Begin
    If Not Own Then Exit;
    ToolAct := True; Hint := 'Labourer';
    If Not Doit Then Exit;
    TGr[K] := G_SOIL; TWet[K] := 0;
    Inc(CPlow); AddXP(1);
    PlaySnd(SN_PLOW);
    PActK := 6; PActT := 8;
    Exit;
  End;
  { semer }
  If (G = G_SOIL) And (O = O_NONE) And (C = 0) And ((T = T_AUTO) Or (T = T_GRAINE)) Then
  Begin
    If Not Own Then Exit;
    If (Seeds[SeedSel] <= 0) Or (CropLv[SeedSel] > Level) Then
    Begin
      N := -1;
      For H := 0 To NCROP - 1 Do
        If (N < 0) And (Seeds[H] > 0) And (CropLv[H] <= Level) Then N := H;
      If N < 0 Then
      Begin
        If (T = T_GRAINE) And Doit Then
        Begin
          SetMsg('Plus de graines : achetez-en '#133' la graineterie (menu Ferme -> Boutique).');
          PlaySnd(SN_ERR);
        End;
        Exit;
      End;
      If Doit Then SeedSel := N;
    End;
    ToolAct := True; Hint := 'Semer (' + ItemName[SeedSel] + ')';
    If Not Doit Then Exit;
    Dec(Seeds[SeedSel]);
    TCrop[K] := SeedSel + 1; TCp[K] := 0; TWet[K] := 0;
    If Weather = 1 Then TWet[K] := 1;
    Inc(CSow); AddXP(1);
    PlaySnd(SN_SEED);
    PActK := 7; PActT := 8;
    BarDirty := 1;
    Exit;
  End;
End;

{ choix automatique : premier outil qui convient }
Function AnyAct(Tx, Tz : LongInt; Doit : Boolean) : Boolean;
Begin
  AnyAct := ToolAct(Tool, Tx, Tz, Doit);
End;

{ le personnage le plus proche devant le fermier }
Function NpcInFront : LongInt;
Var K, Dx, Dz, D, Bd, B, Fx, Fz : LongInt;
Begin
  B := -1; Bd := 999999;
  Fx := PX + 150 * ISin(PA) Div 16384; Fz := PZ - 150 * ICos(PA) Div 16384;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And ((EK[K] = E_NPC) Or (EK[K] = E_WORK)) Then
    Begin
      Dx := EX[K] - Fx; Dz := EZ[K] - Fz;
      D := AbsI(Dx) + AbsI(Dz);
      If (D < 230) And (D < Bd) Then
      Begin
        Bd := D; B := K;
      End;
    End;
  NpcInFront := B;
End;

{ ce que fait Espace maintenant (texte de l'aide en bas de la vue) }
Function ActionHint : String;
Var Tx, Tz, B, E : LongInt;
Begin
  Hint := '';
  If InBoat <> 0 Then
  Begin
    If FishSt = 2 Then ActionHint := 'Espace : ferrer le poisson !'
    Else If FishSt = 1 Then ActionHint := 'Le bouchon flotte...'
    Else If (AbsI(PX Div TS - 18) <= 2) And (PZ Div TS >= 66) And (PZ Div TS <= 71) Then
      ActionHint := 'Espace : accoster au ponton'
    Else ActionHint := 'Espace : p'#136'cher';
    Exit;
  End;
  E := NpcInFront;
  If E >= 0 Then
  Begin
    If EK[E] = E_WORK Then ActionHint := 'Espace : parler '#133' l''ouvrier'
    Else ActionHint := 'Espace : parler '#133' ' + NpcName[ENpc[E]];
    Exit;
  End;
  FrontTile(Tx, Tz);
  B := BldAt(Tx, Tz);
  If B >= 0 Then
  Begin
    If (BK[B] >= B_MILL) And (BK[B] <= B_CANNERY) And (BBuilt[B] = 0) Then
      ActionHint := 'Espace : terrain '#133' b'#131'tir (' + BldName[BK[B]] + ')'
    Else ActionHint := 'Espace : ' + BldName[BK[B]];
    Exit;
  End;
  If (InMap(Tx, Tz) And (TGr[TI(Tx, Tz)] = G_PLANK) And (Tz >= 67)) Or ((Tx = BoatX Div TS) And (Tz = BoatZ Div TS)) Then
  Begin
    ActionHint := 'Espace : monter dans la chaloupe';
    Exit;
  End;
  If InMap(Tx, Tz) And (TOb[TI(Tx, Tz)] = O_GATE) And Not GateOpen(TI(Tx, Tz)) Then
  Begin
    ActionHint := 'Barri'#138're : niveau ' + IStr(TOv[TI(Tx, Tz)]) + ' requis';
    Exit;
  End;
  If AnyAct(Tx, Tz, False) Then ActionHint := 'Espace : ' + Hint
  Else ActionHint := '';
End;

{ Espace : agir }
Procedure DoAction;
Var Tx, Tz, B, E, K : LongInt;
Begin
  If (PActT > 0) Or (GameOver <> 0) Then Exit;
  If InBoat <> 0 Then
  Begin
    If FishSt = 2 Then
    Begin
      FishSt := 0;
      K := BagAdd(I_POISSON, 1);
      If K = 0 Then SetMsg('Le sac est plein : le poisson retourne '#133' l''eau.')
      Else
      Begin
        Inc(CFish); AddXP(3);
        Float(PX, PZ, 120, '+1 poisson', C_WHITE, I_POISSON);
        SetMsg('Un beau poisson ! Il se vend '#133' l''auberge ou au kiosque.');
        PlaySnd(SN_HARV);
      End;
      Exit;
    End;
    If FishSt = 1 Then
    Begin
      FishSt := 0;
      SetMsg('Trop t'#147't : le poisson n''a pas encore mordu.');
      Exit;
    End;
    If (AbsI(PX Div TS - 18) <= 2) And (PZ Div TS >= 66) And (PZ Div TS <= 71) Then
    Begin
      LeaveBoat;
      Exit;
    End;
    FishSt := 1; FishT := 40 + Rnd(80);
    PlaySnd(SN_SPLASH);
    SetMsg('Vous lancez la ligne... attendez que '#135'a morde, puis Espace.');
    Exit;
  End;
  E := NpcInFront;
  If E >= 0 Then
  Begin
    TalkTo(E);
    Exit;
  End;
  FrontTile(Tx, Tz);
  B := BldAt(Tx, Tz);
  If B >= 0 Then
  Begin
    OpenBld(B);
    Exit;
  End;
  If (InMap(Tx, Tz) And (TGr[TI(Tx, Tz)] = G_PLANK) And (Tz >= 67)) Or ((Tx = BoatX Div TS) And (Tz = BoatZ Div TS)) Then
  Begin
    BoardBoat;
    Exit;
  End;
  If InMap(Tx, Tz) And (TOb[TI(Tx, Tz)] = O_GATE) And Not GateOpen(TI(Tx, Tz)) Then
  Begin
    SetMsg('La barri'#138're du lac s''ouvre au niveau ' + IStr(TOv[TI(Tx, Tz)]) + '.');
    PlaySnd(SN_ERR);
    Exit;
  End;
  If Not AnyAct(Tx, Tz, True) Then
  Begin
    If InMap(Tx, Tz) And Not Owned(Tx, Tz) And (TPar[TI(Tx, Tz)] < NPAR) Then
      SetMsg('Cette parcelle n''est pas '#133' vous (' + NStr(ParCost[TPar[TI(Tx, Tz)]]) +
             ' $, niveau ' + IStr(ParLv[TPar[TI(Tx, Tz)]]) + ') : menu Ferme -> Parcelles.');
  End;
  CheckObjectives;
End;

{ ---- la chaloupe ---- }

Procedure BoardBoat;
Begin
  InBoat := 1; FishSt := 0;
  PX := BoatX; PZ := BoatZ; PA := 512;
  Inc(CBoat);
  SetMsg('Vous ramez sur le lac : fl'#138'ches pour naviguer, Espace pour p'#136'cher, Espace au ponton pour descendre.');
  PlaySnd(SN_SPLASH);
  CheckObjectives;
End;

Procedure LeaveBoat;
Begin
  InBoat := 0; FishSt := 0;
  BoatX := 18 * TS + 128; BoatZ := 69 * TS + 128; BoatA := 512;
  PX := 18 * TS + 128; PZ := 67 * TS + 128; PA := 0;
  SetMsg('Retour sur le ponton.');
End;

{ ---- deplacements du fermier ---- }

Procedure MovePlayer(Dx, Dz : LongInt);
Var Sp, Nx, Nz, L : LongInt;
Begin
  If (Dx = 0) And (Dz = 0) Then Exit;
  L := ISqrt(Dx * Dx + Dz * Dz);
  Sp := 18 + BootLv * 4;
  If InBoat <> 0 Then Sp := 14;
  Dx := Dx * Sp Div L; Dz := Dz * Sp Div L;
  PA := Angle(Dx, Dz);
  Nx := PX + Dx; Nz := PZ + Dz;
  If FreeAt(Nx, Nz, PRAD) Then
  Begin
    PX := Nx; PZ := Nz;
  End
  Else If FreeAt(Nx, PZ, PRAD) Then PX := Nx
  Else If FreeAt(PX, Nz, PRAD) Then PZ := Nz;
  PMove := 1;
  Inc(PAn, 2);
  If InBoat <> 0 Then
  Begin
    BoatX := PX; BoatZ := PZ; BoatA := PA; Inc(RowAn);
    FishSt := 0;
  End;
  If (PAn And 15) = 0 Then PlaySnd(SN_STEP);
End;

{ marche automatique (clic) : suit le chemin, puis agit }
Procedure WalkStep;
Var C, Tx, Tz, Dx, Dz : LongInt;
Begin
  If WalkN <= 0 Then Exit;
  If WalkP < 0 Then
  Begin
    WalkN := 0;
    { arrive : se tourner vers la cible et agir }
    Dx := WalkTx * TS + 128 - PX; Dz := WalkTz * TS + 128 - PZ;
    If (Dx <> 0) Or (Dz <> 0) Then PA := Angle(Dx, Dz);
    If WalkBld >= 0 Then
    Begin
      C := WalkBld; WalkBld := -1;
      Dx := (BX[C] * 2 + BW[C]) * TS Div 2 - PX; Dz := (BZ[C] * 2 + BH[C]) * TS Div 2 - PZ;
      PA := Angle(Dx, Dz);
      OpenBld(C);
    End
    Else If WalkAct <> 0 Then DoAction;
    Exit;
  End;
  C := WalkPath[WalkP];
  Tx := (C Mod MW) * TS + 128; Tz := (C Div MW) * TS + 128;
  Dx := Tx - PX; Dz := Tz - PZ;
  If AbsI(Dx) + AbsI(Dz) < 24 Then
  Begin
    Dec(WalkP);
    Exit;
  End;
  MovePlayer(Dx, Dz);
End;

Procedure WalkTo(Tx, Tz, Act : LongInt);
Var N, Adj : LongInt;
Begin
  If InBoat <> 0 Then Exit;
  If Walkable(Tx, Tz) And Not ((Act <> 0) And ((TOb[TI(Tx, Tz)] = O_WEED) Or (TCrop[TI(Tx, Tz)] <> 0) Or
     (TGr[TI(Tx, Tz)] = G_SOIL) Or Owned(Tx, Tz))) Then Adj := 0 Else Adj := 1;
  N := FindPath(PX Div TS, PZ Div TS, Tx, Tz, Adj, WalkPath);
  If N <= 0 Then
  Begin
    SetMsg('Impossible d''aller jusque-l'#133'.');
    WalkN := 0;
    Exit;
  End;
  WalkN := N; WalkP := N - 2; WalkTx := Tx; WalkTz := Tz; WalkAct := Act;
  If Adj = 0 Then WalkAct := 0;
End;

{ ---- personnages : apparition et deplacement ---- }

Function NewEnt(K : LongInt) : LongInt;
Var I : LongInt;
Begin
  NewEnt := -1;
  For I := 0 To MaxE - 1 Do
    If EOn[I] = 0 Then
    Begin
      EOn[I] := 1; EK[I] := K; ENpc[I] := -1; ESt[I] := 0; ET[I] := 0; EPl[I] := 0; EPp[I] := -1; EAn[I] := 0;
      ECarry[I] := -1; ECq[I] := 0; EBub[I] := 0; EBubT[I] := 0; ESlot[I] := -1; EMov[I] := 0; ELook[I] := Rnd(30000);
      NewEnt := I;
      Exit;
    End;
End;

{ chemin d'un personnage vers la case (Tx, Tz) }
Function EntGo(E, Tx, Tz, Adj : LongInt) : Boolean;
Var N : LongInt;
Begin
  N := FindPath(EX[E] Div TS, EZ[E] Div TS, Tx, Tz, Adj, EPath[E]);
  EntGo := N > 0;
  If N > 0 Then
  Begin
    EPl[E] := N; EPp[E] := N - 2; EGx[E] := Tx; EGz[E] := Tz;
  End
  Else
  Begin
    EPl[E] := 0; EPp[E] := -1;
  End;
End;

{ un pas le long du chemin ; rend vrai a l'arrivee }
Function EntStep(E, Sp : LongInt) : Boolean;
Var C, Tx, Tz, Dx, Dz, L : LongInt;
Begin
  EntStep := False;
  EMov[E] := 0;
  If EPp[E] < 0 Then
  Begin
    EntStep := True;
    Exit;
  End;
  C := EPath[E, EPp[E]];
  Tx := (C Mod MW) * TS + 128; Tz := (C Div MW) * TS + 128;
  Dx := Tx - EX[E]; Dz := Tz - EZ[E];
  L := AbsI(Dx) + AbsI(Dz);
  If L <= Sp Then
  Begin
    EX[E] := Tx; EZ[E] := Tz;
    Dec(EPp[E]);
    Exit;
  End;
  L := ISqrt(Dx * Dx + Dz * Dz);
  EX[E] := EX[E] + Dx * Sp Div L; EZ[E] := EZ[E] + Dz * Sp Div L;
  EA[E] := Angle(Dx, Dz);
  EMov[E] := 1;
  Inc(EAn[E], 2);
End;

Procedure SpawnNpcs;
Var K, E : LongInt;
Begin
  For K := 0 To NPCN - 1 Do
  Begin
    E := NewEnt(E_NPC);
    If E < 0 Then Exit;
    ENpc[E] := K;
    EX[E] := NpcX[K] * TS + 128; EZ[E] := NpcZ[K] * TS + 128; EA[E] := NpcA[K];
    ELook[E] := K * 977;
  End;
End;

{ position (monde) de la place N de la file devant le kiosque }
Procedure QueuePos(N : LongInt; Var X, Z : LongInt);
Var B : LongInt;
Begin
  B := FindBld(B_KIOSK);
  X := (BX[B] + 1) * TS + 128 + N * 240; Z := (BZ[B] + BH[B]) * TS + 120;
  If N > 0 Then Z := Z + 40;
End;

Function QueueUsed(N : LongInt) : Boolean;
Var K : LongInt;
Begin
  QueueUsed := False;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And (EK[K] = E_CUST) And (ESlot[K] = N) Then QueueUsed := True;
End;

Procedure SpawnCustomer;
Var E, K, It, Tries, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxE - 1 Do
    If (EOn[K] <> 0) And (EK[K] = E_CUST) Then Inc(N);
  If N >= 5 Then Exit;
  E := NewEnt(E_CUST);
  If E < 0 Then Exit;
  EX[E] := 90 * TS + 128; EZ[E] := 34 * TS + 128 + Rnd(200);
  { ce qu'il veut : souvent ce qui est a l'etal }
  It := -1;
  If (ShelfCount > 0) And (Rnd(100) < 75) Then
  Begin
    Tries := 0;
    Repeat
      K := Rnd(NITEM);
      Inc(Tries);
    Until (Shelf[K] > 0) Or (Tries > 300);
    If Shelf[K] > 0 Then It := K;
  End;
  If It < 0 Then
  Begin
    Tries := 0;
    Repeat
      It := Rnd(NITEM - 2);
      Inc(Tries);
    Until ItemKnown(It) Or (Tries > 300);
    If Not ItemKnown(It) Then It := I_BLE;
  End;
  EWant[E] := It;
  If It < NCROP Then EWQ[E] := 1 + Rnd(4) Else EWQ[E] := 1 + Rnd(2);
  If (It < NCROP) And (Shelf[It] > 0) Then EWQ[E] := MinI(EWQ[E], MaxI(1, Shelf[It]));
  EPrem[E] := 0;
  If Rnd(100) < 22 Then EPrem[E] := 1;
  ESt[E] := 0;
  EPat[E] := 700 - Diff * 150;
End;

Procedure LevelUp;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To NCROP - 1 Do
    If CropLv[K] = Level Then S := S + ItemName[K] + ' ';
  For K := B_MILL To B_CANNERY Do
    If FacLv[K] = Level Then S := S + BldName[K] + ' ';
  If Level = 3 Then S := S + 'Lac ';
  If S <> '' Then SetMsg('Niveau ' + IStr(Level) + ' ! Nouveau : ' + S)
  Else SetMsg('Niveau ' + IStr(Level) + ' ! Nouvelles parcelles '#133' acheter.');
  Float(PX, PZ, 220, 'NIVEAU ' + IStr(Level) + ' !', C_GOLD, IC_ETOILE);
  PlaySnd(SN_LEVEL);
  PadRumble(20000, 20000, 10);
  PanelDirty := 1;
End;

{ ---- objectifs de l'histoire ---- }

Const
  ObjText : Array[0..NOBJ - 1] Of String[60] = (
    'Arrachez 5 touffes d''herbes', 'Cassez 2 pierres', 'Labourez 4 cases', 'Semez 4 graines',
    'Arrosez 4 plants', 'R'#130'coltez 4 l'#130'gumes', 'Vendez au kiosque (3 clients)', 'Coupez 3 arbres',
    'Atteignez le niveau 2', 'Achetez une nouvelle parcelle', 'Construisez le moulin', 'Fabriquez 2 sacs de farine',
    'Livrez une commande '#133' un villageois', 'Atteignez le niveau 3', 'Prenez la chaloupe sur le lac',
    'P'#136'chez 2 poissons', 'Engagez un ouvrier', 'Construisez la cuisine', 'Faites une sauce tomate',
    'Am'#130'liorez un outil', 'Atteignez le niveau 6', 'Valeur de la ferme : 25 000 $');
  ObjGoal : Array[0..NOBJ - 1] Of LongInt = (5, 2, 4, 4, 4, 4, 3, 3, 2, 1, 1, 2, 1, 3, 1, 2, 1, 1, 1, 1, 6, 25000);
  ObjMoney : Array[0..NOBJ - 1] Of LongInt = (20, 20, 20, 25, 25, 40, 50, 40, 60, 80, 100, 100, 120, 120, 60, 80,
    120, 150, 150, 150, 300, 0);

Function ObjCount(N : LongInt) : LongInt;
Begin
  Case N Of
    0 : ObjCount := CWeed;
    1 : ObjCount := CRock;
    2 : ObjCount := CPlow;
    3 : ObjCount := CSow;
    4 : ObjCount := CWaterN;
    5 : ObjCount := CHarv;
    6 : ObjCount := CSold;
    7 : ObjCount := CTree;
    8 : ObjCount := Level;
    9 : ObjCount := CParcel;
    10 : If BBuilt[FindBld(B_MILL)] <> 0 Then ObjCount := 1 Else ObjCount := 0;
    11 : ObjCount := CFlour;
    12 : ObjCount := CDeliv;
    13 : ObjCount := Level;
    14 : ObjCount := CBoat;
    15 : ObjCount := CFish;
    16 : ObjCount := CHired;
    17 : If BBuilt[FindBld(B_KITCHEN)] <> 0 Then ObjCount := 1 Else ObjCount := 0;
    18 : ObjCount := CSauce;
    19 : ObjCount := CUpgr;
    20 : ObjCount := Level;
  Else
    ObjCount := FarmValue;
  End;
End;

Procedure Victory;
Var R : String; Days : LongInt;
Begin
  GameOver := 1;
  Days := Day;
  If Days <= 14 Then Medal := 1 Else If Days <= 24 Then Medal := 2 Else Medal := 3;
  If (Diff = 0) And (Medal < 3) Then Inc(Medal);
  If FarmValue > Best Then Best := FarmValue;
  If (GmId >= 0) And (AutoAll = 0) And (Reported = 0) Then
  Begin
    R := 'Histoire accomplie en ' + IStr(Days) + ' jours';
    Dummy := DllCall(FnGmAward, GmId, Medal, Z(R), FarmValue);
    Dummy := DllCall(FnGmEnd, GmId, FarmValue, 1, GameMs Div 1000);
    Reported := 1;
  End;
  PlaySnd(SN_QUEST);
  SetMsg('Histoire accomplie en ' + IStr(Days) + ' jours ! La partie continue : agrandissez encore la ferme.');
End;

Procedure CheckObjectives;
Begin
  While (ObjIdx < NOBJ) And (ObjCount(ObjIdx) >= ObjGoal[ObjIdx]) Do
  Begin
    If ObjMoney[ObjIdx] > 0 Then
    Begin
      AddMoney(ObjMoney[ObjIdx]);
      AddXP(ObjMoney[ObjIdx] Div 4);
    End;
    Float(PX, PZ, 240, 'Objectif atteint !', C_GOLD, IC_ETOILE);
    SetMsg('Objectif atteint : ' + ObjText[ObjIdx] + ' (+' + IStr(ObjMoney[ObjIdx]) + ' $).');
    PlaySnd(SN_QUEST);
    Inc(ObjIdx);
    PanelDirty := 1;
    If ObjIdx = NOBJ Then Victory;
  End;
End;

Function ObjLine : String;
Var N, G : LongInt;
Begin
  If ObjIdx >= NOBJ Then
  Begin
    ObjLine := 'Histoire accomplie ! Valeur de la ferme : ' + NStr(FarmValue) + ' $';
    Exit;
  End;
  N := ObjCount(ObjIdx); G := ObjGoal[ObjIdx];
  If G >= 1000 Then ObjLine := 'Objectif ' + IStr(ObjIdx + 1) + ' : ' + ObjText[ObjIdx] + ' (' + NStr(N) + ')'
  Else If (ObjIdx = 8) Or (ObjIdx = 13) Or (ObjIdx = 20) Then
    ObjLine := 'Objectif ' + IStr(ObjIdx + 1) + ' : ' + ObjText[ObjIdx]
  Else ObjLine := 'Objectif ' + IStr(ObjIdx + 1) + ' : ' + ObjText[ObjIdx] + ' (' + IStr(MinI(N, G)) + '/' + IStr(G) + ')';
End;

{ ---- usines ---- }

Function HasIn(R, M : LongInt) : Boolean;
Begin
  HasIn := (Bag[RecIn1[R]] >= RecQ1[R] * M) And ((RecIn2[R] < 0) Or (Bag[RecIn2[R]] >= RecQ2[R] * M)) And
           ((RecIn3[R] < 0) Or (Bag[RecIn3[R]] >= RecQ3[R] * M));
End;

Function StartJob(B, R : LongInt) : Boolean;
Begin
  StartJob := False;
  If (BJobN[B] >= 3) Or Not HasIn(R, 1) Then Exit;
  Bag[RecIn1[R]] := Bag[RecIn1[R]] - RecQ1[R];
  If RecIn2[R] >= 0 Then Bag[RecIn2[R]] := Bag[RecIn2[R]] - RecQ2[R];
  If RecIn3[R] >= 0 Then Bag[RecIn3[R]] := Bag[RecIn3[R]] - RecQ3[R];
  BJob[B, BJobN[B]] := R;
  If BJobN[B] = 0 Then BJobT[B] := RecSec[R] * 1000;
  Inc(BJobN[B]);
  BarDirty := 1; PanelDirty := 1;
  StartJob := True;
End;

Procedure StepFactories(Dt : LongInt);
Var B, K, R : LongInt;
Begin
  For B := 0 To NB - 1 Do
  Begin
    If BJobN[B] = 0 Then Continue;
    Inc(BAnim[B]);
    BJobT[B] := BJobT[B] - Dt;
    If BJobT[B] > 0 Then Continue;
    If BOutN[B] >= 6 Then
    Begin
      BJobT[B] := 0;
      Continue;
    End;
    R := BJob[B, 0];
    BOut[B, BOutN[B]] := RecOut[R]; Inc(BOutN[B]);
    Inc(CMade);
    If RecOut[R] = I_FARINE Then Inc(CFlour);
    If RecOut[R] = I_SAUCE Then Inc(CSauce);
    For K := 0 To 1 Do BJob[B, K] := BJob[B, K + 1];
    Dec(BJobN[B]);
    If BJobN[B] > 0 Then BJobT[B] := RecSec[BJob[B, 0]] * 1000;
    Float((BX[B] + BW[B] Div 2) * TS, (BZ[B] + BH[B] Div 2) * TS, 400, ItemName[RecOut[R]] + ' pr'#136't', C_GOLD, RecOut[R]);
    PlaySnd(SN_DONE);
    CheckObjectives;
  End;
End;

{ ---- la journee ---- }

Procedure NewDay;
Var K, W : LongInt;
Begin
  Inc(Day);
  { salaires, interets }
  W := NWork * 25;
  If W > 0 Then
  Begin
    AddMoney(-W);
    SetMsg('Jour ' + IStr(Day) + ' : salaires des ouvriers (' + IStr(W) + ' $).');
  End;
  If Loan > 0 Then Loan := Loan + MaxI(1, Loan * 3 Div 100);
  If Savings > 0 Then Savings := Savings + Savings Div 100;
  If Rnd(100) < 25 Then Weather := 1 Else Weather := 0;
  For K := 0 To NPCN - 1 Do
    If (OrdOn[K] = 0) And (OrdWait[K] <= 0) Then NewOrder(K);
  PanelDirty := 1;
End;

Function Hour : LongInt;
Begin
  Hour := DayMs Div 15000;
End;

Function Minute : LongInt;
Begin
  Minute := (DayMs Mod 15000) * 60 Div 15000;
End;

{ ---- clients ---- }

Procedure StepCustomers;
Var K, X, Z, N, P, S, Front : LongInt;
Begin
  { apparition }
  Inc(CustT);
  N := 230 - MinI(120, ShelfCount * 6) - MinI(60, Repute * 2);
  If (Hour >= 7) And (Hour < 20) And (CustT > N) Then
  Begin
    CustT := 0;
    SpawnCustomer;
  End;
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] = 0) Or (EK[K] <> E_CUST) Then Continue;
    If EBubT[K] > 0 Then Dec(EBubT[K]);
    Case ESt[K] Of
      0 :
        Begin
          { vers la file : premiere place libre }
          If ESlot[K] < 0 Then
          Begin
            For S := 0 To 3 Do
              If (ESlot[K] < 0) And Not QueueUsed(S) Then ESlot[K] := S;
            If ESlot[K] < 0 Then
            Begin
              ESt[K] := 3;
              Continue;
            End;
          End;
          QueuePos(ESlot[K], X, Z);
          N := AbsI(X - EX[K]) + AbsI(Z - EZ[K]);
          If N < 14 Then
          Begin
            ESt[K] := 1; ET[K] := 0; EA[K] := 0; EMov[K] := 0;
          End
          Else
          Begin
            P := ISqrt((X - EX[K]) * (X - EX[K]) + (Z - EZ[K]) * (Z - EZ[K]));
            EX[K] := EX[K] + (X - EX[K]) * MinI(12, P) Div MaxI(1, P);
            EZ[K] := EZ[K] + (Z - EZ[K]) * MinI(12, P) Div MaxI(1, P);
            EA[K] := Angle(X - EX[K], Z - EZ[K]); EMov[K] := 1; Inc(EAn[K], 2);
          End;
        End;
      1 :
        Begin
          { en file ; le premier achete s'il trouve ce qu'il veut }
          Inc(ET[K]);
          If (ESlot[K] > 0) And Not QueueUsed(ESlot[K] - 1) Then
          Begin
            Dec(ESlot[K]);
            ESt[K] := 0;
            Continue;
          End;
          If ESlot[K] <> 0 Then Continue;
          Front := 1;
          If (ET[K] > 30) And (Shelf[EWant[K]] >= EWQ[K]) Then
          Begin
            Shelf[EWant[K]] := Shelf[EWant[K]] - EWQ[K];
            N := SellPrice(EWant[K]) * EWQ[K];
            If EPrem[K] <> 0 Then N := N * 3 Div 2;
            AddMoney(N);
            AddXP(1 + EWQ[K] * MaxI(1, ItemPrice[EWant[K]] Div 20));
            Inc(NServed); Inc(CSold); Inc(Repute);
            X := EX[K]; Z := EZ[K];
            Float(X, Z, 230, '+' + IStr(N) + ' $', C_GOLD, IC_PIECE);
            PlaySnd(SN_COIN);
            EBub[K] := 2; EBubT[K] := 40;
            ESt[K] := 2; ESlot[K] := -1;
            Dummy := Ord(EntGo(K, 90, 34, 0));
            CheckObjectives;
            Continue;
          End;
          Dec(EPat[K]);
          If EPat[K] <= 0 Then
          Begin
            EBub[K] := 3; EBubT[K] := 50;
            Inc(NAngry);
            If Repute > 0 Then Dec(Repute);
            ESt[K] := 2; ESlot[K] := -1;
            Dummy := Ord(EntGo(K, 90, 34, 0));
          End;
          If Front = 0 Then Front := 1;
        End;
      2, 3 :
        Begin
          If ESt[K] = 3 Then
          Begin
            ESt[K] := 2;
            Dummy := Ord(EntGo(K, 90, 34, 0));
          End;
          If EntStep(K, 12) Then EOn[K] := 0;
        End;
    End;
  End;
End;

{ ---- ouvriers ---- }

Function NearestTile(E, Kind : LongInt; Var Tx, Tz : LongInt) : Boolean;
Var X, Z, K, D, Bd, Ex_, Ez_ : LongInt; Ok : Boolean;
Begin
  Bd := 999999; Ex_ := EX[E] Div TS; Ez_ := EZ[E] Div TS;
  For Z := 36 To 66 Do
    For X := 18 To 62 Do
    Begin
      K := TI(X, Z);
      If TCrop[K] = 0 Then Continue;
      If Not Owned(X, Z) Then Continue;
      If Kind = 0 Then Ok := CropRipe(K) Else Ok := (TWet[K] = 0) And Not CropRipe(K);
      If Not Ok Then Continue;
      D := AbsI(X - Ex_) + AbsI(Z - Ez_);
      If ((TFl[K] And 1) = 0) And (D < Bd) Then
      Begin
        Bd := D; Tx := X; Tz := Z;
      End;
    End;
  NearestTile := Bd < 999999;
End;

Procedure StepWorkers;
Var K, Tx, Tz, B, It, N, C, J : LongInt;
Begin
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] = 0) Or (EK[K] <> E_WORK) Then Continue;
    If ET[K] > 0 Then
    Begin
      Dec(ET[K]);
      EMov[K] := 0;
      Continue;
    End;
    Case ESt[K] Of
      0 :
        Begin
          { chercher du travail }
          ET[K] := 12;
          Case ERole[K] Of
            W_HARV :
              If (ECq[K] < 6) And NearestTile(K, 0, Tx, Tz) Then
              Begin
                If EntGo(K, Tx, Tz, 1) Then
                Begin
                  ESt[K] := 1; TFl[TI(Tx, Tz)] := TFl[TI(Tx, Tz)] Or 1;
                End;
              End
              Else If ECq[K] > 0 Then
              Begin
                B := FindBld(B_BARN);
                If EntGo(K, BDoorX[B], BDoorZ[B], 0) Then ESt[K] := 2;
              End;
            W_WATER :
              If NearestTile(K, 1, Tx, Tz) Then
              Begin
                If EntGo(K, Tx, Tz, 1) Then
                Begin
                  ESt[K] := 1; TFl[TI(Tx, Tz)] := TFl[TI(Tx, Tz)] Or 1;
                End;
              End;
            W_CARRY :
              If ECq[K] > 0 Then
              Begin
                B := FindBld(B_KIOSK);
                If EntGo(K, BDoorX[B] + 1, BDoorZ[B], 0) Then ESt[K] := 3;
              End
              Else If ShelfCount < ShelfCap - 4 Then
              Begin
                It := -1;
                For J := 0 To NITEM - 1 Do
                  If (Barn[J] > 0) And (J <> I_BOIS) And (J <> I_PIERRE) And ((It < 0) Or (Barn[J] > Barn[It])) Then It := J;
                If It >= 0 Then
                Begin
                  B := FindBld(B_BARN);
                  If EntGo(K, BDoorX[B], BDoorZ[B], 0) Then
                  Begin
                    ESt[K] := 4; ECarry[K] := It;
                  End;
                End;
              End;
          End;
        End;
      1 :
        If EntStep(K, 14) Then
        Begin
          Tx := EGx[K]; Tz := EGz[K]; C := TI(Tx, Tz);
          TFl[C] := TFl[C] And 254;
          EA[K] := Angle(Tx * TS + 128 - EX[K], Tz * TS + 128 - EZ[K]);
          If (ERole[K] = W_HARV) And CropRipe(C) Then
          Begin
            It := TCrop[C] - 1;
            If (ECarry[K] >= 0) And (ECarry[K] <> It) And (ECq[K] > 0) Then
            Begin
              { une seule sorte a la fois : d'abord deposer }
              B := FindBld(B_BARN);
              If EntGo(K, BDoorX[B], BDoorZ[B], 0) Then ESt[K] := 2 Else ESt[K] := 0;
              Continue;
            End;
            ECarry[K] := It; ECq[K] := ECq[K] + CropYield[It];
            If It = I_POMME Then TCp[C] := 512000 Else
            Begin
              TCrop[C] := 0; TCp[C] := 0;
            End;
            TWet[C] := 0;
            ET[K] := 15;
            PlaySnd(SN_HARV);
          End
          Else If (ERole[K] = W_WATER) And (TCrop[C] <> 0) And (TWet[C] = 0) Then
          Begin
            TWet[C] := 1; ET[K] := 15;
          End;
          ESt[K] := 0;
        End;
      2 :
        If EntStep(K, 14) Then
        Begin
          If (ECq[K] > 0) And (ECarry[K] >= 0) Then Barn[ECarry[K]] := Barn[ECarry[K]] + ECq[K];
          ECq[K] := 0; ECarry[K] := -1;
          ESt[K] := 0; ET[K] := 15;
          PanelDirty := 1;
        End;
      3 :
        If EntStep(K, 14) Then
        Begin
          N := MinI(ECq[K], ShelfCap - ShelfCount);
          If (N > 0) And (ECarry[K] >= 0) Then Shelf[ECarry[K]] := Shelf[ECarry[K]] + N;
          If (ECq[K] - N > 0) And (ECarry[K] >= 0) Then Barn[ECarry[K]] := Barn[ECarry[K]] + ECq[K] - N;
          ECq[K] := 0; ECarry[K] := -1;
          ESt[K] := 0; ET[K] := 15;
        End;
      4 :
        If EntStep(K, 14) Then
        Begin
          It := ECarry[K];
          If (It >= 0) And (Barn[It] > 0) Then
          Begin
            N := MinI(Barn[It], 6);
            Barn[It] := Barn[It] - N; ECq[K] := N;
          End
          Else ECarry[K] := -1;
          ESt[K] := 0; ET[K] := 10;
        End;
    End;
  End;
End;

Function HireWorker(Role : LongInt) : Boolean;
Var E, B : LongInt;
Begin
  HireWorker := False;
  If (NWork >= 3) Or (Money < 200) Then Exit;
  E := NewEnt(E_WORK);
  If E < 0 Then Exit;
  AddMoney(-200);
  Inc(NWork); Inc(CHired);
  B := FindBld(B_BARN);
  EX[E] := BDoorX[B] * TS + 128; EZ[E] := BDoorZ[B] * TS + 128;
  ERole[E] := Role;
  ELook[E] := NWork * 333;
  HireWorker := True;
  CheckObjectives;
End;

{ ---- un pas de la partie (40 ms) ---- }

Procedure GameStep;
Var K, Dt, Gr, Inc_, St0 : LongInt;
Begin
  Inc(Tick);
  Dt := STEPMS * SpeedPct Div 100;
  GameMs := GameMs + STEPMS;
  { horloge : 6 minutes par jour a vitesse normale, la nuit passe 3 fois plus vite }
  If (Hour >= 21) Or (Hour < 5) Then DayMs := DayMs + Dt * 3 Else DayMs := DayMs + Dt;
  If DayMs >= 360000 Then
  Begin
    DayMs := DayMs - 360000;
    NewDay;
  End;
  If MsgT > 0 Then Dec(MsgT);
  If PActT > 0 Then Dec(PActT);
  { cultures (une rangee sur quatre a chaque pas) }
  For K := (Tick And 3) * (MN Div 4) To (Tick And 3) * (MN Div 4) + MN Div 4 - 1 Do
  Begin
    If TCrop[K] = 0 Then Continue;
    If TCp[K] >= 768000 Then Continue;
    Gr := GrowSec[TCrop[K] - 1];
    If Diff = 2 Then Gr := Gr * 5 Div 4;
    If Diff = 0 Then Gr := Gr * 3 Div 4;
    Inc_ := 768 * Dt * 4 Div Gr;
    If (TWet[K] = 0) And (Weather = 0) Then Inc_ := Inc_ Div 4;
    St0 := TCp[K] Div 256000;
    TCp[K] := TCp[K] + Inc_;
    If TCp[K] Div 256000 <> St0 Then
      If Weather = 0 Then TWet[K] := 0;
  End;
  StepFactories(Dt);
  StepCustomers;
  StepWorkers;
  { arbres qui tombent, textes flottants }
  For K := 0 To MaxFall - 1 Do
    If FlOn[K] <> 0 Then
    Begin
      Inc(FlT[K]);
      If FlT[K] > 24 Then FlOn[K] := 0;
    End;
  For K := 0 To MaxFt - 1 Do
    If FtOn[K] <> 0 Then
    Begin
      Inc(FtT[K]);
      If FtT[K] > 45 Then FtOn[K] := 0;
    End;
  { peche }
  If FishSt = 1 Then
  Begin
    Dec(FishT);
    If FishT <= 0 Then
    Begin
      FishSt := 2; FishT := 30;
      PlaySnd(SN_BITE);
      PadRumble(30000, 10000, 6);
      SetMsg(''#128'a mord ! Espace, vite !');
    End;
  End
  Else If FishSt = 2 Then
  Begin
    Dec(FishT);
    If FishT <= 0 Then
    Begin
      FishSt := 0;
      SetMsg('Le poisson s''est d'#130'croch'#130'...');
    End;
  End;
  { commandes : delai avant la suivante }
  For K := 0 To NPCN - 1 Do
    If OrdOn[K] = 0 Then
    Begin
      Dec(OrdWait[K]);
      If OrdWait[K] <= 0 Then NewOrder(K);
    End;
  If (Tick Mod 25) = 0 Then CheckObjectives;
  If (Tick Mod 50) = 0 Then PanelDirty := 1;
End;

{ ==================================================================== }
{ Modeles 3D : batiments, personnages, chaloupe                         }
{ ==================================================================== }

{ un quadrilatere a deux faces donne par ses sommets locaux }
Procedure Q4(X0, Y0, Z0, X1, Y1, Z1, X2, Y2, Z2, X3, Y3, Z3, Mat : LongInt);
Begin
  Quad(X0, Y0, Z0, X1, Y1, Z1, X2, Y2, Z2, X3, Y3, Z3, Mat);
End;

Procedure Tri(X0, Y0, Z0, X1, Y1, Z1, X2, Y2, Z2, Mat : LongInt);
Var A, B, C : LongInt;
Begin
  NV := 0;
  A := AddV(X0, Y0, Z0); B := AddV(X1, Y1, Z1); C := AddV(X2, Y2, Z2);
  Face3(A, B, C, Mat, FF_DBL);
End;

{ toit a deux pans, faitage le long de X ; murs-pignons de la couleur Mw }
Procedure Gable(Wd, Dp, Y0, Rh, Ov, Mr, Mw : LongInt);
Var Hw, Hd, W2, D2 : LongInt;
Begin
  Hw := Wd Div 2 + Ov; Hd := Dp Div 2 + Ov; W2 := Wd Div 2; D2 := Dp Div 2;
  Q4(-Hw, Y0 - Ov Div 2, -Hd, Hw, Y0 - Ov Div 2, -Hd, Hw, Y0 + Rh, 0, -Hw, Y0 + Rh, 0, Mr);
  Q4(Hw, Y0 - Ov Div 2, Hd, -Hw, Y0 - Ov Div 2, Hd, -Hw, Y0 + Rh, 0, Hw, Y0 + Rh, 0, Mr);
  Tri(-W2, Y0, -D2, -W2, Y0, D2, -W2, Y0 + Rh * D2 Div Hd, 0, Mw);
  Tri(W2, Y0, D2, W2, Y0, -D2, W2, Y0 + Rh * D2 Div Hd, 0, Mw);
  { epaisseur du bord du toit }
  PBox(-Hw, Y0 - Ov Div 2 - 10, -Hd - 4, Hw, Y0 - Ov Div 2, -Hd + 6, Mr, Mr);
End;

{ fenetre sur la facade avant (Zf : plan du mur) }
Procedure Wnd(X, Y, Zf, W, H : LongInt);
Begin
  PBox(X - W Div 2 - 6, Y - 6, Zf - 5, X + W Div 2 + 6, Y + H + 6, Zf + 2, M_WHITE, M_WHITE);
  PBox(X - W Div 2, Y, Zf - 8, X + W Div 2, Y + H, Zf - 4, M_WATER, M_WATER);
  PBox(X - 2, Y, Zf - 10, X + 2, Y + H, Zf - 7, M_WHITE, M_WHITE);
  PBox(X - W Div 2 - 8, Y - 12, Zf - 14, X + W Div 2 + 8, Y - 6, Zf, M_WHITE, M_WHITE);
End;

{ fenetre sur un mur lateral (Xf : plan du mur, S : -1 gauche, 1 droite) }
Procedure WndX(Xf, Y, Z, W, H, S : LongInt);
Begin
  PBox(MinI(Xf, Xf + S * 5), Y - 6, Z - W Div 2 - 6, MaxI(Xf - S * 2, Xf + S * 5), Y + H + 6, Z + W Div 2 + 6,
       M_WHITE, M_WHITE);
  PBox(MinI(Xf + S * 4, Xf + S * 8), Y, Z - W Div 2, MaxI(Xf + S * 4, Xf + S * 8), Y + H, Z + W Div 2,
       M_WATER, M_WATER);
End;

Procedure Door(X, Zf, W, H, M : LongInt);
Begin
  PBox(X - W Div 2 - 8, 0, Zf - 4, X + W Div 2 + 8, H + 8, Zf + 2, M_WHITE, M_WHITE);
  PBox(X - W Div 2, 0, Zf - 8, X + W Div 2, H, Zf - 3, M, M);
  PSphere(X + W Div 3, H Div 2, Zf - 10, 4, 4, 4, M_YELLOW, -1, 3);
End;

Procedure Chimney(X, Z, Y0, H : LongInt; Smoke : Boolean; T : LongInt);
Var K, P : LongInt;
Begin
  PBox(X - 22, Y0, Z - 22, X + 22, Y0 + H, Z + 22, M_ROOF, M_WALL);
  PBox(X - 26, Y0 + H, Z - 26, X + 26, Y0 + H + 10, Z + 26, M_ROCK, M_ROCK);
  If Smoke Then
    For K := 0 To 2 Do
    Begin
      P := (T * 3 + K * 40) Mod 120;
      PSphere(X + P Div 4, Y0 + H + 20 + P, Z - P Div 6, 14 + P Div 6, 12 + P Div 8, 6, M_WHITE, -1, 0);
    End;
End;

{ maison simple : corps, toit, porte, fenetres }
Procedure HouseBody(Wd, Dp, Hw, Mwall, Mroof, Rh : LongInt);
Begin
  PBox(-Wd Div 2, 0, -Dp Div 2, Wd Div 2, Hw, Dp Div 2, Mwall, Mwall);
  Gable(Wd, Dp, Hw, Rh, 30, Mroof, Mwall);
End;

Procedure FlowerBox(X, Y, Zf, W : LongInt);
Var K : LongInt;
Begin
  PBox(X - W Div 2, Y, Zf - 20, X + W Div 2, Y + 14, Zf, M_WOOD, M_WOOD);
  For K := 0 To 3 Do
    PSphere(X - W Div 2 + 10 + K * (W - 20) Div 3, Y + 18, Zf - 10, 8, 7, 5, M_PINK + (K And 1) * (M_RED - M_PINK), -1, 0);
End;

{ caisses de l'etal : les objets les plus abondants de l'etal }
Procedure TopShelf(Var Best : Array Of LongInt; N : LongInt);
Var K, I, B : LongInt; Used : Array[0..NITEM - 1] Of Boolean;
Begin
  For K := 0 To NITEM - 1 Do Used[K] := False;
  For K := 0 To N - 1 Do
  Begin
    B := -1;
    For I := 0 To NITEM - 1 Do
      If (Not Used[I]) And (Shelf[I] > 0) And ((B < 0) Or (Shelf[I] > Shelf[B])) Then B := I;
    Best[K] := B;
    If B >= 0 Then Used[B] := True;
  End;
End;

Procedure Kiosk(Wd, Dp : LongInt);
Var K, X0, Sw, M, Hf, Hb : LongInt; Best : Array[0..7] Of LongInt;
Begin
  { plancher, comptoir, poteaux }
  PBox(-Wd Div 2, 0, -Dp Div 2, Wd Div 2, 12, Dp Div 2, M_WOOD, M_WOOD);
  PBox(-Wd Div 2 + 20, 12, -Dp Div 2 + 30, Wd Div 2 - 20, 96, -Dp Div 2 + 110, M_WOOD, M_WOOD);
  For K := 0 To 6 Do
    PBox(-Wd Div 2 + 24 + K * (Wd - 48) Div 7, 20, -Dp Div 2 + 26, -Wd Div 2 + 24 + K * (Wd - 48) Div 7 + 6, 90,
         -Dp Div 2 + 28, M_BARK, M_BARK);
  PBox(-Wd Div 2 + 40, 12, Dp Div 2 - 120, Wd Div 2 - 40, 140, Dp Div 2 - 40, M_WOOD, M_WOOD);
  Hf := 270; Hb := 310;
  PBox(-Wd Div 2 + 10, 0, -Dp Div 2 + 20, -Wd Div 2 + 26, 110, -Dp Div 2 + 36, M_WOOD, M_WOOD);
  PBox(Wd Div 2 - 26, 0, -Dp Div 2 + 20, Wd Div 2 - 10, 110, -Dp Div 2 + 36, M_WOOD, M_WOOD);
  PBox(-Wd Div 2 + 10, 0, -Dp Div 2 + 150, -Wd Div 2 + 26, Hf, -Dp Div 2 + 166, M_WOOD, M_WOOD);
  PBox(Wd Div 2 - 26, 0, -Dp Div 2 + 150, Wd Div 2 - 10, Hf, -Dp Div 2 + 166, M_WOOD, M_WOOD);
  PBox(-Wd Div 2 + 10, 0, Dp Div 2 - 36, -Wd Div 2 + 26, Hb, Dp Div 2 - 20, M_WOOD, M_WOOD);
  PBox(Wd Div 2 - 26, 0, Dp Div 2 - 36, Wd Div 2 - 10, Hb, Dp Div 2 - 20, M_WOOD, M_WOOD);
  { auvent raye rouge et blanc }
  Sw := (Wd + 40) Div 8;
  X0 := -(Wd + 40) Div 2;
  For K := 0 To 7 Do
  Begin
    If Odd(K) Then M := M_WHITE Else M := M_RED;
    Q4(X0 + K * Sw, Hf, -Dp Div 2 + 140, X0 + K * Sw + Sw, Hf, -Dp Div 2 + 140, X0 + K * Sw + Sw, Hb + 10, Dp Div 2,
       X0 + K * Sw, Hb + 10, Dp Div 2, M);
    Tri(X0 + K * Sw, Hf, -Dp Div 2 + 140, X0 + K * Sw + Sw, Hf, -Dp Div 2 + 140, X0 + K * Sw + Sw Div 2, Hf - 30,
        -Dp Div 2 + 138, M);
  End;
  { enseigne }
  PBox(-150, Hb + 10, Dp Div 2 - 10, 150, Hb + 70, Dp Div 2, M_WOOD, M_WOOD);
  PBox(-140, Hb + 18, Dp Div 2 - 14, 140, Hb + 62, Dp Div 2 - 9, M_LEAF, M_LEAF);
  { caisses : les produits de l'etal }
  TopShelf(Best, 8);
  For K := 0 To 4 Do
    If Best[K] >= 0 Then Crate(-Wd Div 2 + 90 + K * (Wd - 180) Div 4, 96, -Dp Div 2 + 70, 92, Best[K], K * 90)
    Else Crate(-Wd Div 2 + 90 + K * (Wd - 180) Div 4, 96, -Dp Div 2 + 70, 92, -1, 0);
  For K := 5 To 7 Do
    If Best[K] >= 0 Then Crate(-Wd Div 2 + 150 + (K - 5) * (Wd - 300) Div 2, 140, Dp Div 2 - 80, 92, Best[K], K * 70);
  { balance et cagette au sol }
  PCyl(Wd Div 2 - 60, -Dp Div 2 + 50, 96, 104, 26, 26, 8, M_METAL, M_METAL);
  PCyl(Wd Div 2 - 60, -Dp Div 2 + 50, 104, 130, 6, 6, 4, M_METAL, M_METAL);
  PCyl(Wd Div 2 - 60, -Dp Div 2 + 50, 130, 140, 30, 34, 8, M_METAL, M_METAL);
End;

Procedure Windmill(Wd, Dp, Ang : LongInt);
Var K, A, Hy, Hz, S, C, R0, R1, W, X0, Y0, X1, Y1, X2, Y2, X3, Y3 : LongInt;
Begin
  PCyl(0, 0, 0, 30, 230, 230, 12, M_ROCK, M_ROCK);
  PCyl(0, 0, 30, 380, 200, 150, 10, M_WALL, M_WALL);
  PCyl(0, 0, 380, 400, 170, 170, 10, M_WOOD, M_WOOD);
  PCyl(0, 0, 400, 540, 175, 0, 10, M_ROOF, -1);
  Door(0, -205, 80, 130, M_WOOD);
  PBox(-30, 220, -184, 30, 280, -176, M_WATER, M_WATER);
  PBox(-38, 212, -180, 38, 288, -172, M_WHITE, M_WHITE);
  { moyeu et ailes }
  Hy := 420; Hz := -200;
  PBox(-20, Hy - 20, Hz - 20, 20, Hy + 20, Hz + 60, M_WOOD, M_WOOD);
  For K := 0 To 3 Do
  Begin
    A := (Ang + K * 256) And 1023;
    S := ISin(A); C := ICos(A);
    R0 := 50; R1 := 340; W := 80;
    X0 := R0 * S Div 16384; Y0 := Hy + R0 * C Div 16384;
    X1 := R1 * S Div 16384; Y1 := Hy + R1 * C Div 16384;
    X2 := X1 + W * C Div 16384; Y2 := Y1 - W * S Div 16384;
    X3 := X0 + W * C Div 16384; Y3 := Y0 - W * S Div 16384;
    Stick(0, Hy, Hz - 26, (R1 + 20) * S Div 16384, Hy + (R1 + 20) * C Div 16384, Hz - 26, 5, M_BARK);
    Q4(X0, Y0, Hz - 30, X1, Y1, Hz - 30, X2, Y2, Hz - 30, X3, Y3, Hz - 30, M_WHITE);
  End;
  { sacs de farine }
  PSphere(150, 30, -200, 30, 30, 6, M_WHITE, -1, 0);
  PSphere(190, 26, -170, 26, 26, 6, M_WHITE, -1, 0);
End;

{ chantier : fondations, piquets, bois et pierres }
Procedure Foundation(Wd, Dp : LongInt);
Var K : LongInt;
Begin
  PBox(-Wd Div 2 + 20, 0, -Dp Div 2 + 20, Wd Div 2 - 20, 10, Dp Div 2 - 20, M_DIRT, M_DIRT);
  For K := 0 To 3 Do
    PBox(-Wd Div 2 + 20 + (K And 1) * (Wd - 56), 0, -Dp Div 2 + 20 + (K Shr 1) * (Dp - 56),
         -Wd Div 2 + 36 + (K And 1) * (Wd - 56), 90, -Dp Div 2 + 36 + (K Shr 1) * (Dp - 56), M_WOOD, M_WOOD);
  PBox(-Wd Div 2 + 26, 70, -Dp Div 2 + 26, Wd Div 2 - 26, 74, -Dp Div 2 + 29, M_WHITE, M_WHITE);
  PBox(-Wd Div 2 + 26, 70, Dp Div 2 - 29, Wd Div 2 - 26, 74, Dp Div 2 - 26, M_WHITE, M_WHITE);
  For K := 0 To 2 Do
    PBox(-100, 10 + K * 16, -60 + K * 4, 60, 26 + K * 16, -20 + K * 4, M_WOOD, M_BARK);
  Rock(3, 0);
  PartAt(0, 0, 0, 0, 0);
  PSphere(120, 20, 60, 30, 24, 6, M_ROCK, -1, 1);
  PSphere(150, 16, 20, 22, 18, 6, M_ROCK, -1, 1);
  { panneau }
  PBox(-6, 0, -Dp Div 2 + 4, 6, 110, -Dp Div 2 + 16, M_WOOD, M_WOOD);
  PBox(-60, 80, -Dp Div 2, 60, 140, -Dp Div 2 + 6, M_YELLOW, M_YELLOW);
End;

Procedure BarnModel(Wd, Dp : LongInt);
Var Zf : LongInt;
Begin
  PBox(-Wd Div 2, 0, -Dp Div 2, Wd Div 2, 300, Dp Div 2, M_RED, M_RED);
  Gable(Wd, Dp, 300, 250, 30, M_SLATE, M_RED);
  Zf := -Dp Div 2;
  { grande porte a croisillons blancs }
  PBox(-170, 0, Zf - 6, 170, 240, Zf + 2, M_RED, M_RED);
  PBox(-180, 0, Zf - 10, -166, 250, Zf - 4, M_WHITE, M_WHITE);
  PBox(166, 0, Zf - 10, 180, 250, Zf - 4, M_WHITE, M_WHITE);
  PBox(-180, 236, Zf - 10, 180, 250, Zf - 4, M_WHITE, M_WHITE);
  PBox(-4, 0, Zf - 10, 4, 240, Zf - 4, M_WHITE, M_WHITE);
  Stick(-162, 6, Zf - 9, -8, 232, Zf - 9, 5, M_WHITE);
  Stick(-8, 6, Zf - 9, -162, 232, Zf - 9, 5, M_WHITE);
  Stick(8, 6, Zf - 9, 162, 232, Zf - 9, 5, M_WHITE);
  Stick(162, 6, Zf - 9, 8, 232, Zf - 9, 5, M_WHITE);
  { lucarne du grenier, avec du foin }
  PBox(-60, 290, Zf - 10, 60, 390, Zf - 4, M_WHITE, M_WHITE);
  PBox(-48, 300, Zf - 12, 48, 380, Zf - 8, M_STRAW, M_STRAW);
  { bottes de foin }
  PBox(Wd Div 2 - 150, 0, Zf - 120, Wd Div 2 - 30, 60, Zf - 40, M_STRAW, M_STRAW);
  PBox(Wd Div 2 - 130, 60, Zf - 110, Wd Div 2 - 50, 110, Zf - 50, M_STRAW, M_STRAW);
  PBox(-Wd Div 2 + 30, 0, Zf - 110, -Wd Div 2 + 140, 56, Zf - 40, M_STRAW, M_STRAW);
End;

Procedure BankModel(Wd, Dp : LongInt);
Var K, Zf, X : LongInt;
Begin
  Zf := -Dp Div 2 + 80;
  PBox(-Wd Div 2, 0, Zf, Wd Div 2, 300, Dp Div 2, M_WHITE, M_WHITE);
  PBox(-Wd Div 2 - 10, 300, Zf - 90, Wd Div 2 + 10, 330, Dp Div 2 + 10, M_SLATE, M_WHITE);
  Gable(Wd, Dp - 80 + 180, 330, 110, 20, M_SLATE, M_WHITE);
  { marches et colonnes }
  PBox(-Wd Div 2 + 40, 0, Zf - 100, Wd Div 2 - 40, 16, Zf, M_ROCK, M_ROCK);
  PBox(-Wd Div 2 + 60, 16, Zf - 80, Wd Div 2 - 60, 30, Zf, M_ROCK, M_ROCK);
  For K := 0 To 3 Do
  Begin
    X := -Wd Div 2 + 120 + K * (Wd - 240) Div 3;
    PCyl(X, Zf - 50, 30, 290, 24, 22, 8, M_WHITE, M_WHITE);
    PBox(X - 30, 286, Zf - 80, X + 30, 300, Zf - 20, M_WHITE, M_WHITE);
  End;
  { fronton : triangle et ecusson dore }
  Tri(-Wd Div 2 - 10, 330, Zf - 92, Wd Div 2 + 10, 330, Zf - 92, 0, 440, Zf - 92, M_WHITE);
  PCyl(0, Zf - 96, 350, 352, 0, 0, 4, M_YELLOW, M_YELLOW);
  PBox(-50, 350, Zf - 98, 50, 400, Zf - 93, M_YELLOW, M_YELLOW);
  Door(0, Zf, 110, 190, M_SUIT);
  Wnd(-Wd Div 2 + 120, 140, Zf, 60, 90); Wnd(Wd Div 2 - 120, 140, Zf, 60, 90);
End;

Procedure ShopModel(Wd, Dp : LongInt);
Var K, Sw, X0, M, Zf : LongInt;
Begin
  HouseBody(Wd, Dp, 250, M_WALL, M_LEAFD, 190);
  Zf := -Dp Div 2;
  Door(0, Zf, 90, 170, M_LEAF);
  Wnd(-Wd Div 2 + 150, 80, Zf, 140, 110); Wnd(Wd Div 2 - 150, 80, Zf, 140, 110);
  { auvent vert et blanc }
  Sw := (Wd - 60) Div 8; X0 := -(Wd - 60) Div 2;
  For K := 0 To 7 Do
  Begin
    If Odd(K) Then M := M_WHITE Else M := M_LEAF;
    Q4(X0 + K * Sw, 200, Zf - 110, X0 + K * Sw + Sw, 200, Zf - 110, X0 + K * Sw + Sw, 240, Zf, X0 + K * Sw, 240, Zf, M);
  End;
  { sacs de graines et caisses devant la boutique }
  PSphere(-Wd Div 2 + 80, 36, Zf - 70, 34, 36, 6, M_STRAW, -1, 0);
  PSphere(-Wd Div 2 + 140, 32, Zf - 60, 30, 32, 6, M_PALE, -1, 0);
  Crate(Wd Div 2 - 100, 0, Zf - 70, 90, I_CITROUILLE, 0);
  Crate(Wd Div 2 - 200, 0, Zf - 70, 90, I_POMME, 100);
End;

Procedure Inn(Wd, Dp : LongInt);
Var Zf, K : LongInt;
Begin
  PBox(-Wd Div 2, 0, -Dp Div 2, Wd Div 2, 380, Dp Div 2, M_WALL, M_WALL);
  Gable(Wd, Dp, 380, 240, 34, M_ROOF, M_WALL);
  Zf := -Dp Div 2;
  { colombages }
  PBox(-Wd Div 2 - 4, 180, Zf - 6, Wd Div 2 + 4, 196, Zf + 2, M_BARK, M_BARK);
  For K := 0 To 4 Do
    PBox(-Wd Div 2 + K * Wd Div 4 - 8, 196, Zf - 6, -Wd Div 2 + K * Wd Div 4 + 8, 380, Zf + 2, M_BARK, M_BARK);
  Door(0, Zf, 100, 160, M_BARK);
  Wnd(-Wd Div 2 + 140, 60, Zf, 80, 80); Wnd(Wd Div 2 - 140, 60, Zf, 80, 80);
  Wnd(-Wd Div 2 + Wd Div 8 + 10, 240, Zf - 6, 70, 80); Wnd(-Wd Div 8 + 20, 240, Zf - 6, 70, 80);
  Wnd(Wd Div 8 - 20, 240, Zf - 6, 70, 80); Wnd(Wd Div 2 - Wd Div 8 - 10, 240, Zf - 6, 70, 80);
  FlowerBox(-Wd Div 2 + 140, 46, Zf - 8, 110); FlowerBox(Wd Div 2 - 140, 46, Zf - 8, 110);
  { enseigne pendue }
  PBox(110, 200, Zf - 120, 120, 210, Zf, M_BARK, M_BARK);
  PBox(70, 120, Zf - 118, 150, 196, Zf - 112, M_YELLOW, M_WOOD);
  PSphere(110, 158, Zf - 122, 18, 18, 6, M_TOMATO, -1, 2);
  Chimney(Wd Div 2 - 120, 80, 420, 170, True, Tick);
  { tables dehors }
  PCyl(-Wd Div 2 - 60, Zf + 80, 0, 70, 8, 8, 4, M_BARK, M_BARK);
  PCyl(-Wd Div 2 - 60, Zf + 80, 70, 78, 50, 50, 8, M_WOOD, M_WOOD);
End;

Procedure Hall(Wd, Dp : LongInt; T : LongInt);
Var Zf, F : LongInt;
Begin
  HouseBody(Wd, Dp, 300, M_SAND, M_SLATE, 200);
  Zf := -Dp Div 2;
  Door(0, Zf, 120, 200, M_SUIT);
  Wnd(-Wd Div 2 + 140, 120, Zf, 80, 120); Wnd(-Wd Div 4 - 30, 120, Zf, 80, 120);
  Wnd(Wd Div 4 + 30, 120, Zf, 80, 120); Wnd(Wd Div 2 - 140, 120, Zf, 80, 120);
  { clocheton et horloge }
  PBox(-70, 380, -70, 70, 560, 70, M_SAND, M_SAND);
  PCyl(0, 0, 560, 680, 100, 0, 4, M_SLATE, -1);
  PBox(-46, 440, -74, 46, 532, -70, M_WHITE, M_WHITE);
  Stick(0, 486, -76, 0, 524, -76, 3, M_SUIT);
  Stick(0, 486, -77, 28, 486, -77, 3, M_SUIT);
  { drapeau }
  PBox(Wd Div 2 - 40, 0, Zf - 40, Wd Div 2 - 32, 520, Zf - 32, M_METAL, M_METAL);
  F := ISin(T * 24 And 1023) * 12 Div 16384;
  Q4(Wd Div 2 - 32, 510, Zf - 36, Wd Div 2 + 18, 510, Zf - 36 + F, Wd Div 2 + 18, 440, Zf - 36 + F,
     Wd Div 2 - 32, 440, Zf - 36, M_DENIM);
  Q4(Wd Div 2 + 18, 510, Zf - 36 + F, Wd Div 2 + 68, 510, Zf - 36, Wd Div 2 + 68, 440, Zf - 36,
     Wd Div 2 + 18, 440, Zf - 36 + F, M_WHITE);
  Q4(Wd Div 2 + 68, 510, Zf - 36, Wd Div 2 + 118, 510, Zf - 36 - F, Wd Div 2 + 118, 440, Zf - 36 - F,
     Wd Div 2 + 68, 440, Zf - 36, M_RED);
End;

{ une usine (batie) selon sa sorte }
Procedure Factory(K, Wd, Dp, Busy, Anim : LongInt);
Var Zf : LongInt;
Begin
  Zf := -Dp Div 2;
  Case K Of
    B_KITCHEN :
      Begin
        HouseBody(Wd, Dp, 230, M_WALL, M_TEAL, 170);
        Door(-100, Zf, 80, 160, M_TEAL);
        Wnd(90, 90, Zf, 120, 90);
        PBox(30, 70, Zf - 30, 150, 80, Zf, M_TEAL, M_TEAL);
        Chimney(Wd Div 2 - 110, 40, 300, 140, Busy <> 0, Anim);
        PCyl(-Wd Div 2 - 50, Zf + 60, 0, 70, 34, 30, 8, M_METAL, M_METAL);
      End;
    B_BAKERY :
      Begin
        HouseBody(Wd - 120, Dp, 230, M_SAND, M_ROOF, 160);
        Door(-60, Zf, 80, 160, M_WOOD);
        Wnd(110, 90, Zf, 90, 80);
        { four a pain en briques }
        PSphere(Wd Div 2 - 60, 0, Zf + 120, 110, 130, 8, M_ROCK, -1, 1);
        PBox(Wd Div 2 - 100, 20, Zf + 20, Wd Div 2 - 20, 90, Zf + 30, M_ORANGE, M_SUIT);
        Chimney(Wd Div 2 - 60, Zf + 160, 100, 120, Busy <> 0, Anim);
        PBox(-Wd Div 2 + 20, 0, Zf - 80, -Wd Div 2 + 90, 60, Zf - 20, M_WOOD, M_BARK);
      End;
    B_POPCORN :
      Begin
        HouseBody(Wd - 80, Dp - 60, 220, M_YELLOW, M_RED, 150);
        Door(0, Zf + 30, 80, 160, M_RED);
        { grand cornet raye }
        PCyl(-Wd Div 2 + 120, Zf + 160, 300, 420, 60, 90, 8, M_RED, -1);
        PCyl(-Wd Div 2 + 120, Zf + 160, 300, 420, 62, 92, 8, M_WHITE, -1);
        PSphere(-Wd Div 2 + 120, 430, Zf + 160, 80, 40, 8, M_WHITE, -1, 0);
        PSphere(-Wd Div 2 + 100, 460, Zf + 140, 40, 30, 6, M_YELLOW, -1, 0);
        If Busy <> 0 Then PSphere(-Wd Div 2 + 140, 470 + (Anim * 7) Mod 60, Zf + 160, 16, 14, 5, M_WHITE, -1, 0);
      End;
    B_CANNERY :
      Begin
        HouseBody(Wd, Dp, 260, M_METAL, M_SLATE, 140);
        PBox(-120, 0, Zf - 6, 120, 200, Zf + 2, M_SLATE, M_SLATE);
        Wnd(-Wd Div 2 + 100, 120, Zf, 80, 70);
        { grand bocal }
        PCyl(Wd Div 2 - 120, Zf + 120, 260, 420, 70, 70, 10, M_WATER, -1);
        PCyl(Wd Div 2 - 120, Zf + 120, 420, 450, 76, 76, 10, M_RED, M_RED);
        PCyl(Wd Div 2 - 120, Zf + 120, 280, 360, 72, 72, 10, M_TOMATO, -1);
        Chimney(-Wd Div 2 + 100, 60, 300, 150, Busy <> 0, Anim);
      End;
  End;
End;

Procedure VillageHouse(Wd, Dp, V : LongInt);
Var Mw, Mr, Zf : LongInt;
Begin
  Case V Mod 4 Of
    0 : Begin Mw := M_WALL; Mr := M_ROOF; End;
    1 : Begin Mw := M_PINK; Mr := M_SLATE; End;
    2 : Begin Mw := M_SAND; Mr := M_ROOF; End;
  Else
    Begin Mw := M_PALE; Mr := M_TEAL; End;
  End;
  HouseBody(Wd, Dp, 230, Mw, Mr, 180);
  Zf := -Dp Div 2;
  Door(0, Zf, 80, 160, M_WOOD + (V Mod 3) * (M_LEAF - M_WOOD));
  Wnd(-Wd Div 2 + 100, 90, Zf, 70, 80); Wnd(Wd Div 2 - 100, 90, Zf, 70, 80);
  FlowerBox(-Wd Div 2 + 100, 66, Zf - 8, 80);
  Chimney(-Wd Div 4, 60, 290, 110, (V And 1) = 0, Tick + V * 17);
End;

Procedure FarmHouse(Wd, Dp : LongInt);
Var Zf : LongInt;
Begin
  HouseBody(Wd, Dp, 250, M_WALL, M_ROOF, 210);
  Zf := -Dp Div 2;
  Door(-80, Zf, 90, 170, M_LEAFD);
  Wnd(-Wd Div 2 + 120, 90, Zf, 90, 90); Wnd(140, 90, Zf, 90, 90); Wnd(Wd Div 2 - 110, 90, Zf, 90, 90);
  FlowerBox(-Wd Div 2 + 120, 66, Zf - 8, 100); FlowerBox(140, 66, Zf - 8, 100);
  WndX(Wd Div 2, 90, 0, 90, 90, 1); WndX(-Wd Div 2, 90, 0, 90, 90, -1);
  { porche }
  PBox(-200, 190, Zf - 120, 40, 200, Zf, M_ROOF, M_ROOF);
  PBox(-196, 0, Zf - 118, -184, 190, Zf - 106, M_WHITE, M_WHITE);
  PBox(24, 0, Zf - 118, 36, 190, Zf - 106, M_WHITE, M_WHITE);
  PBox(-200, 0, Zf - 120, 40, 8, Zf, M_WOOD, M_WOOD);
  Chimney(Wd Div 2 - 160, 60, 310, 160, True, Tick);
  { boite aux lettres }
  PBox(Wd Div 2 - 60, 0, Zf - 150, Wd Div 2 - 52, 80, Zf - 142, M_WOOD, M_WOOD);
  PBox(Wd Div 2 - 76, 80, Zf - 164, Wd Div 2 - 36, 110, Zf - 128, M_RED, M_RED);
End;

Procedure Hut(Wd, Dp : LongInt);
Var Zf : LongInt;
Begin
  PBox(-Wd Div 2 + 60, 0, -Dp Div 2 + 60, Wd Div 2 - 60, 200, Dp Div 2 - 60, M_WOOD, M_WOOD);
  Gable(Wd - 120, Dp - 120, 200, 150, 30, M_BARK, M_WOOD);
  Zf := -Dp Div 2 + 60;
  Door(0, Zf, 80, 150, M_BARK);
  { filet, tonneau, rames }
  Q4(-Wd Div 2 + 80, 40, Zf - 6, -Wd Div 2 + 200, 40, Zf - 6, -Wd Div 2 + 200, 170, Zf - 6, -Wd Div 2 + 80, 170,
     Zf - 6, M_SLATE);
  PCyl(Wd Div 2 - 60, Zf - 40, 0, 80, 34, 34, 8, M_BARK, M_WOOD);
  Stick(Wd Div 2 - 110, 0, Zf - 10, Wd Div 2 - 90, 200, Zf - 10, 4, M_WOOD);
End;

Procedure Works(Wd, Dp : LongInt);
Var Zf : LongInt;
Begin
  HouseBody(Wd, Dp, 230, M_PALE, M_TEAL, 160);
  Zf := -Dp Div 2;
  Door(0, Zf, 80, 160, M_TEAL);
  Wnd(-Wd Div 2 + 100, 90, Zf, 70, 80); Wnd(Wd Div 2 - 100, 90, Zf, 70, 80);
  PBox(-120, 200, Zf - 14, 120, 250, Zf - 6, M_ORANGE, M_ORANGE);
  { outils appuyes au mur }
  Stick(-Wd Div 2 + 40, 0, Zf - 14, -Wd Div 2 + 50, 180, Zf - 10, 4, M_WOOD);
  Stick(-Wd Div 2 + 70, 0, Zf - 14, -Wd Div 2 + 76, 170, Zf - 10, 4, M_WOOD);
End;

Procedure DrawBuilding(B : LongInt);
Var Wd, Dp, Cx, Cz, K : LongInt;
Begin
  K := BK[B];
  If Odd(BDir[B]) Then
  Begin
    Wd := BH[B] * TS - 40; Dp := BW[B] * TS - 40;
  End
  Else
  Begin
    Wd := BW[B] * TS - 40; Dp := BH[B] * TS - 40;
  End;
  Cx := BX[B] * TS + BW[B] * TS Div 2; Cz := BZ[B] * TS + BH[B] * TS Div 2;
  ModelAt(Cx, 0, Cz, BDir[B] * 256, 256);
  NewId;
  If (K >= B_MILL) And (K <= B_CANNERY) And (BBuilt[B] = 0) Then
  Begin
    Foundation(Wd, Dp);
    Exit;
  End;
  Case K Of
    B_HOUSE : FarmHouse(Wd, Dp);
    B_BARN : BarnModel(Wd, Dp);
    B_KIOSK : Kiosk(Wd, Dp);
    B_MILL : If BJobN[B] > 0 Then Windmill(Wd, Dp, BAnim[B] * 10) Else Windmill(Wd, Dp, Tick);
    B_KITCHEN, B_BAKERY, B_POPCORN, B_CANNERY : Factory(K, Wd, Dp, BJobN[B], BAnim[B]);
    B_BANK : BankModel(Wd, Dp);
    B_SHOP : ShopModel(Wd, Dp);
    B_INN : Inn(Wd, Dp);
    B_HALL : Hall(Wd, Dp, Tick);
    B_VHOUSE : VillageHouse(Wd, Dp, B);
    B_HUT : Hut(Wd, Dp);
    B_WORKS : Works(Wd, Dp);
  End;
End;

{ ---- personnages ---- }

Const
  H_NONE = 0; H_STRAW = 1; H_BOWLER = 2; H_TOP = 3; H_CAP = 4; H_BEANIE = 5; H_CHEF = 6; H_BUN = 7; H_TAILS = 8;
  X_TIE = 1; X_CASE = 2; X_APRON = 4; X_COLLAR = 8; X_BEARD = 16; X_SASH = 32; X_DRESS = 64; X_GLASS = 128;
  X_OVERALL = 256; X_BASKET = 512;

Var
  PsSkin, PsShirt, PsPants, PsHat, PsHatM, PsHair, PsExtra, PsApron, PsWalk, PsMove, PsPose, PsPoseT, PsCarry,
    PsCarryQ, PsSit, PsRow : LongInt;

Procedure PsReset;
Begin
  PsSkin := M_SKIN; PsShirt := M_RED; PsPants := M_DENIM; PsHat := 0; PsHatM := M_RED; PsHair := M_BARK;
  PsExtra := 0; PsApron := M_WHITE; PsWalk := 0; PsMove := 0; PsPose := 0; PsPoseT := 0; PsCarry := -1;
  PsCarryQ := 0; PsSit := 0; PsRow := 0;
End;

{ outil tenu en main : du poing (Hx, Hy, Hz) dans la direction (Dy, Dz) }
Procedure HandTool(Hx, Hy, Hz, Dy, Dz, Kind : LongInt);
Var Ex, Ey, Ez : LongInt;
Begin
  Ex := Hx; Ey := Hy + Dy * 70 Div 64; Ez := Hz + Dz * 70 Div 64;
  Case Kind Of
    2, 3, 6 :
      Begin
        Stick(Hx, Hy - Dy * 20 Div 64, Hz - Dz * 20 Div 64, Ex, Ey, Ez, 4, M_WOOD);
        If Kind = 3 Then PBox(Ex - 4, Ey - 14, Ez - 22, Ex + 4, Ey + 10, Ez + 4, M_METAL, M_METAL)
        Else If Kind = 2 Then PBox(Ex - 4, Ey - 6, Ez - 30, Ex + 4, Ey + 6, Ez + 30, M_METAL, M_METAL)
        Else PBox(Ex - 14, Ey - 4, Ez - 22, Ex + 14, Ey + 4, Ez + 2, M_METAL, M_METAL);
      End;
    4 :
      Begin
        Stick(Hx, Hy, Hz, Hx, Hy + Dy * 20 Div 64, Hz + Dz * 20 Div 64, 4, M_WOOD);
        Stick(Hx, Hy + Dy * 20 Div 64, Hz + Dz * 20 Div 64, Hx + 20, Ey, Ez, 3, M_METAL);
      End;
    5 :
      Begin
        PCyl(Hx, Hz - 20, Hy - 40, Hy - 4, 18, 16, 6, M_TEAL, M_TEAL);
        Stick(Hx, Hy - 30, Hz - 36, Hx, Hy - 44, Hz - 70, 3, M_TEAL);
        PSphere(Hx, Hy - 70, Hz - 74, 4, 6, 4, M_WATER, -1, 3);
        PSphere(Hx + 6, Hy - 100, Hz - 76, 3, 5, 4, M_WATER, -1, 3);
      End;
    7 :
      Begin
        PSphere(Hx, Hy - 6, Hz, 12, 12, 5, M_STRAW, -1, 0);
        PSphere(Hx + 4, Hy - 40, Hz - 6, 3, 3, 4, M_STRAW, -1, 0);
      End;
  End;
End;

{ un personnage (pieds a l'origine, face vers -Z, hauteur ~190) }
Procedure Person;
Var Sw, Sl, Y0, Th, Hy, Hz, Dy, Dz, N, K, Lx : LongInt;
Begin
  If PsMove <> 0 Then Sw := ISin((PsWalk * 48) And 1023) * 26 Div 16384 Else Sw := 0;
  Y0 := 0;
  If PsSit <> 0 Then
  Begin
    { assis (chaloupe) : jambes vers l'avant }
    Y0 := -40;
    PBox(-24, 30, -90, -4, 52, -10, PsPants, PsPants);
    PBox(4, 30, -90, 24, 52, -10, PsPants, PsPants);
    PBox(-26, 10, -104, -2, 40, -86, M_LEATHER, M_LEATHER);
    PBox(2, 10, -104, 26, 40, -86, M_LEATHER, M_LEATHER);
  End
  Else If (PsExtra And X_DRESS) <> 0 Then
  Begin
    PBox(-20, 0, -14 - Sw Div 2, -6, 30, 6 - Sw Div 2, PsSkin, PsSkin);
    PBox(6, 0, -14 + Sw Div 2, 20, 30, 6 + Sw Div 2, PsSkin, PsSkin);
    PBox(-22, 0, -16 - Sw Div 2, -4, 10, 8 - Sw Div 2, M_LEATHER, M_LEATHER);
    PBox(4, 0, -16 + Sw Div 2, 22, 10, 8 + Sw Div 2, M_LEATHER, M_LEATHER);
    PCyl(0, 0, 26, 104, 44, 24, 8, PsShirt, PsShirt);
  End
  Else
  Begin
    PBoxTilt(-24, 10, -11 - Sw, -3, 74, 11 - Sw, 0, Sw, PsPants, PsPants);
    PBoxTilt(3, 10, -11 + Sw, 24, 74, 11 + Sw, 0, -Sw, PsPants, PsPants);
    PBox(-25, 0, -18 - Sw, -2, 12, 10 - Sw, M_LEATHER, M_LEATHER);
    PBox(2, 0, -18 + Sw, 25, 12, 10 + Sw, M_LEATHER, M_LEATHER);
  End;
  { torse }
  PBox(-27, Y0 + 72, -15, 27, Y0 + 130, 15, PsShirt, PsShirt);
  If (PsExtra And X_OVERALL) <> 0 Then
  Begin
    PBox(-28, Y0 + 66, -16, 28, Y0 + 96, 16, PsPants, PsPants);
    PBox(-17, Y0 + 94, -18, 17, Y0 + 122, -14, PsPants, PsPants);
    PBox(-17, Y0 + 118, -17, -10, Y0 + 131, 16, PsPants, PsPants);
    PBox(10, Y0 + 118, -17, 17, Y0 + 131, 16, PsPants, PsPants);
    PSphere(-12, Y0 + 118, -19, 3, 3, 4, M_YELLOW, -1, 3);
    PSphere(12, Y0 + 118, -19, 3, 3, 4, M_YELLOW, -1, 3);
    PBox(-10, Y0 + 100, -20, 10, Y0 + 112, -18, PsPants, PsPants);
  End
  Else If (PsExtra And X_DRESS) = 0 Then PBox(-28, Y0 + 66, -16, 28, Y0 + 80, 16, PsPants, PsPants);
  If (PsExtra And X_COLLAR) <> 0 Then
  Begin
    PBox(-12, Y0 + 108, -17, 12, Y0 + 130, -15, M_WHITE, M_WHITE);
    PBox(-28, Y0 + 72, -17, -12, Y0 + 130, -15, PsShirt, PsShirt);
    PBox(12, Y0 + 72, -17, 28, Y0 + 130, -15, PsShirt, PsShirt);
  End;
  If (PsExtra And X_TIE) <> 0 Then PBox(-4, Y0 + 92, -19, 4, Y0 + 126, -16, M_RED, M_RED);
  If (PsExtra And X_APRON) <> 0 Then
  Begin
    PBox(-22, Y0 + 40, -19, 22, Y0 + 104, -16, PsApron, PsApron);
    PBox(-14, Y0 + 104, -18, 14, Y0 + 126, -16, PsApron, PsApron);
  End;
  If (PsExtra And X_SASH) <> 0 Then
  Begin
    PBox(-27, Y0 + 84, -18, -9, Y0 + 92, -16, M_DENIM, M_DENIM);
    PBox(-9, Y0 + 84, -18, 9, Y0 + 92, -16, M_WHITE, M_WHITE);
    PBox(9, Y0 + 84, -18, 27, Y0 + 92, -16, M_RED, M_RED);
  End;
  { bras }
  If PsSit <> 0 Then
  Begin
    Sl := ISin((PsRow * 40) And 1023) * 30 Div 16384;
    Stick(-30, Y0 + 124, 0, -40, Y0 + 92, -46 + Sl, 7, PsShirt);
    Stick(30, Y0 + 124, 0, 40, Y0 + 92, -46 + Sl, 7, PsShirt);
    PSphere(-40, Y0 + 90, -50 + Sl, 8, 8, 5, PsSkin, -1, 0);
    PSphere(40, Y0 + 90, -50 + Sl, 8, 8, 5, PsSkin, -1, 0);
  End
  Else
  Begin
    Stick(-31, Y0 + 124, 0, -37, Y0 + 78, Sw, 7, PsShirt);
    PSphere(-37, Y0 + 72, Sw, 8, 8, 5, PsSkin, -1, 0);
    If (PsExtra And X_CASE) <> 0 Then
    Begin
      PBox(-44, 22, -24 + Sw, -36, 62, 22 + Sw, M_LEATHER, M_LEATHER);
      PBox(-42, 62, -6 + Sw, -38, 70, 6 + Sw, M_LEATHER, M_LEATHER);
    End;
    If (PsExtra And X_BASKET) <> 0 Then
    Begin
      PCyl(-44, Sw, 40, 66, 18, 22, 6, M_STRAW, M_STRAW);
      PSphere(-44, 68, Sw, 10, 8, 5, M_TOMATO, -1, 2);
    End;
    If PsPose = 0 Then
    Begin
      Stick(31, Y0 + 124, 0, 37, Y0 + 78, -Sw, 7, PsShirt);
      PSphere(37, Y0 + 72, -Sw, 8, 8, 5, PsSkin, -1, 0);
    End
    Else
    Begin
      { bras d'action : angle depuis le bas (0) vers l'avant (256) et le haut (512) }
      If (PsPose = 5) Or (PsPose = 7) Then Th := 230
      Else If PsPose = 1 Then Th := 140 + PsPoseT * 10
      Else Th := 170 + PsPoseT * 40;
      Dy := -ICos(Th) * 64 Div 16384; Dz := -ISin(Th) * 64 Div 16384;
      Hy := Y0 + 124 + Dy * 52 Div 64; Hz := Dz * 52 Div 64;
      Stick(31, Y0 + 124, 0, 30, Hy, Hz, 7, PsShirt);
      PSphere(30, Hy, Hz, 8, 8, 5, PsSkin, -1, 0);
      HandTool(30, Hy, Hz, Dy, Dz, PsPose);
    End;
  End;
  { tete }
  PSphere(0, Y0 + 158, 0, 30, 30, 10, PsSkin, -1, 1);
  PSphere(0, Y0 + 152, -30, 7, 6, 5, PsSkin, -1, 1);
  PBox(-14, Y0 + 160, -29, -7, Y0 + 170, -25, M_SUIT, M_SUIT);
  PBox(7, Y0 + 160, -29, 14, Y0 + 170, -25, M_SUIT, M_SUIT);
  PSphere(-19, Y0 + 148, -22, 6, 4, 4, M_PINK, -1, 0);
  PSphere(19, Y0 + 148, -22, 6, 4, 4, M_PINK, -1, 0);
  If (PsExtra And X_GLASS) <> 0 Then PBox(-18, Y0 + 162, -32, 18, Y0 + 166, -30, M_SUIT, M_SUIT);
  If (PsExtra And X_BEARD) <> 0 Then PSphere(0, Y0 + 140, -14, 24, 18, 6, M_WHITE, -1, 0);
  If (PsHair >= 0) And (PsHat <> H_BEANIE) And (PsHat <> H_CAP) Then
    PSphere(0, Y0 + 166, 6, 31, 24, 8, PsHair, -1, 0);
  Case PsHat Of
    H_STRAW :
      Begin
        PCyl(0, 0, Y0 + 180, Y0 + 186, 60, 58, 12, M_STRAW, M_STRAW);
        PCyl(0, 0, Y0 + 186, Y0 + 214, 31, 26, 10, M_STRAW, M_STRAW);
        PCyl(0, 0, Y0 + 187, Y0 + 197, 32, 31, 10, M_RED, -1);
      End;
    H_BOWLER :
      Begin
        PCyl(0, 0, Y0 + 182, Y0 + 188, 40, 40, 10, M_SUIT, M_SUIT);
        PSphere(0, Y0 + 192, 0, 30, 26, 8, M_SUIT, -1, 2);
      End;
    H_TOP :
      Begin
        PCyl(0, 0, Y0 + 182, Y0 + 188, 42, 42, 10, M_SUIT, M_SUIT);
        PCyl(0, 0, Y0 + 188, Y0 + 246, 27, 29, 8, M_SUIT, M_SUIT);
        PCyl(0, 0, Y0 + 192, Y0 + 200, 28, 28, 8, M_RED, -1);
      End;
    H_CAP :
      Begin
        PSphere(0, Y0 + 176, 0, 32, 20, 8, PsHatM, -1, 0);
        PBox(-22, Y0 + 176, -56, 22, Y0 + 182, -20, PsHatM, PsHatM);
      End;
    H_BEANIE :
      Begin
        PSphere(0, Y0 + 174, 2, 33, 26, 8, PsHatM, -1, 0);
        PSphere(0, Y0 + 204, 2, 9, 9, 5, M_WHITE, -1, 0);
      End;
    H_CHEF : PCyl(0, 0, Y0 + 178, Y0 + 236, 30, 38, 8, M_WHITE, M_WHITE);
    H_BUN : PSphere(0, Y0 + 196, 16, 16, 15, 6, PsHair, -1, 0);
    H_TAILS :
      Begin
        PSphere(-36, Y0 + 150, 8, 12, 18, 5, PsHair, -1, 0);
        PSphere(36, Y0 + 150, 8, 12, 18, 5, PsHair, -1, 0);
      End;
  End;
  { caisses sur le dos }
  If (PsCarryQ > 0) And (PsCarry >= 0) Then
  Begin
    N := MinI(4, (PsCarryQ + 2) Div 3);
    For K := 0 To N - 1 Do
    Begin
      Lx := (K And 1) * 8 - 4;
      Crate(Lx, Y0 + 64 + K * 40, 46, 66, PsCarry, K * 150);
    End;
    PBox(-20, Y0 + 100, 15, -14, Y0 + 130, 22, M_LEATHER, M_LEATHER);
    PBox(14, Y0 + 100, 15, 20, Y0 + 130, 22, M_LEATHER, M_LEATHER);
  End;
End;

{ apparences : villageois (N >= 0), clients et ouvriers (graine de Look) }
Const
  ShirtT : Array[0..8] Of LongInt = (M_RED, M_TEAL, M_YELLOW, M_PINK, M_DENIM, M_LEAF, M_ORANGE, M_PURPLE, M_WHITE);
  PantsT : Array[0..4] Of LongInt = (M_DENIM, M_SUIT, M_BARK, M_LEATHER, M_SLATE);
  HairT : Array[0..5] Of LongInt = (M_BARK, M_STRAW, M_SUIT, M_ORANGE, M_WHITE, M_LEATHER);
  SkinT : Array[0..4] Of LongInt = (M_SKIN, M_SKIN, M_COPPER, M_SKIN, M_LEATHER);
  HatT : Array[0..7] Of LongInt = (H_NONE, H_NONE, H_BUN, H_CAP, H_BEANIE, H_TAILS, H_BOWLER, H_STRAW);

Procedure LookNpc(N : LongInt);
Begin
  PsReset;
  Case N Of
    0 :
      Begin
        PsShirt := M_SUIT; PsPants := M_SUIT; PsHat := H_BOWLER; PsExtra := X_TIE Or X_COLLAR Or X_CASE;
        PsHair := M_WHITE;
      End;
    1 :
      Begin
        PsShirt := M_PINK; PsPants := M_PINK; PsHat := H_BUN; PsHair := M_BARK; PsExtra := X_DRESS Or X_APRON;
        PsApron := M_LEAF;
      End;
    2 :
      Begin
        PsShirt := M_TEAL; PsPants := M_TEAL; PsHat := H_BUN; PsHair := M_ORANGE; PsExtra := X_DRESS Or X_APRON;
        PsApron := M_WHITE;
      End;
    3 :
      Begin
        PsShirt := M_SLATE; PsPants := M_SUIT; PsHat := H_TOP; PsExtra := X_SASH Or X_COLLAR Or X_GLASS;
        PsHair := M_WHITE;
      End;
    4 :
      Begin
        PsShirt := M_YELLOW; PsPants := M_DENIM; PsHat := H_BEANIE; PsHatM := M_RED; PsExtra := X_BEARD;
        PsSkin := M_SKIN;
      End;
  Else
    Begin
      PsShirt := M_PINK; PsPants := M_PINK; PsHat := H_TAILS; PsHair := M_STRAW; PsExtra := X_DRESS;
    End;
  End;
End;

Procedure LookPeople(L : LongInt);
Begin
  PsReset;
  PsShirt := ShirtT[L Mod 9]; PsPants := PantsT[(L Div 9) Mod 5]; PsHair := HairT[(L Div 45) Mod 6];
  PsSkin := SkinT[(L Div 270) Mod 5]; PsHat := HatT[(L Div 7) Mod 8];
  PsHatM := ShirtT[(L Div 3) Mod 9];
  If (PsHat = H_BUN) Or (PsHat = H_TAILS) Then
    If ((L Div 11) And 1) = 0 Then PsExtra := X_DRESS;
  If ((L Div 13) Mod 4) = 0 Then PsExtra := PsExtra Or X_GLASS;
  If ((L Div 17) Mod 3) = 0 Then PsExtra := PsExtra Or X_BASKET;
  If PsSkin = M_LEATHER Then PsHair := M_SUIT;
End;

Procedure LookFarmer;
Begin
  PsReset;
  PsShirt := M_RED; PsPants := M_DENIM; PsHat := H_STRAW; PsHair := M_BARK; PsExtra := X_OVERALL;
End;

Procedure LookWorker(L : LongInt);
Begin
  PsReset;
  PsShirt := M_ORANGE; PsPants := M_DENIM; PsHat := H_CAP; PsHatM := M_YELLOW; PsExtra := X_OVERALL;
  PsSkin := SkinT[L Mod 5];
End;

{ chaloupe (le long de Z, proue vers -Z) ; Row : phase des rames }
Procedure Rowboat(Row, Rowing : LongInt);
Var Ro, K, S : LongInt;
Begin
  PBox(-50, -14, -150, 50, -4, 150, M_WOOD, M_WOOD);
  PBoxTilt(-60, -14, -150, -50, 40, 150, -16, 0, M_WOOD, M_TEAL);
  PBoxTilt(50, -14, -150, 60, 40, 150, 16, 0, M_WOOD, M_TEAL);
  PBox(-66, -14, 150, 66, 40, 164, M_WOOD, M_TEAL);
  Q4(-60, -14, -150, -76, 40, -150, 0, 48, -230, 0, -10, -200, M_TEAL);
  Q4(60, -14, -150, 0, -10, -200, 0, 48, -230, 76, 40, -150, M_TEAL);
  PBox(-76, 38, -150, -60, 46, 164, M_WOOD, M_WOOD);
  PBox(60, 38, -150, 76, 46, 164, M_WOOD, M_WOOD);
  PBox(-50, 12, -20, 50, 22, 30, M_WOOD, M_WOOD);
  PBox(-50, 12, 100, 50, 22, 140, M_WOOD, M_WOOD);
  { rames }
  If Rowing <> 0 Then Ro := ISin((Row * 40) And 1023) * 60 Div 16384 Else Ro := 0;
  For K := 0 To 1 Do
  Begin
    S := K * 2 - 1;
    Stick(S * 68, 50, -40, S * 200, -26, 10 + Ro, 4, M_WOOD);
    PBox(MinI(S * 190, S * 250), -32, -10 + Ro, MaxI(S * 190, S * 250), -24, 30 + Ro, M_WOOD, M_WOOD);
  End;
End;

{ ==================================================================== }
{ La vue 3D : sol, objets, batiments, personnages, textes               }
{ ==================================================================== }

Const
  MaxVis = 3000;
  ZoomD : Array[0..4] Of LongInt = (1250, 1700, 2250, 2900, 3600);
  WATERY = -28;

Var
  CamYaw, CamYawT, CamPitch, ZoomI, CamDist, CamFx, CamFz, DetailOpt, ShowNames, NVis, ViewMs : LongInt;
  VisT : Array[0..MaxVis - 1] Of LongInt;
  UiK : LongInt;

Procedure DrawUi; Forward;

{ lumiere selon l'heure et le temps }
Procedure SetLight;
Var Mn, R, G, B, T : LongInt;
Begin
  Mn := DayMs Div 250;
  If (Mn < 300) Or (Mn >= 1290) Then
  Begin
    R := 105; G := 118; B := 185;
  End
  Else If Mn < 420 Then
  Begin
    T := Mn - 300;
    R := 105 + (256 - 105) * T Div 120; G := 118 + (240 - 118) * T Div 120; B := 185 + (225 - 185) * T Div 120;
  End
  Else If Mn < 1020 Then
  Begin
    R := 256; G := 256; B := 256;
  End
  Else If Mn < 1170 Then
  Begin
    T := Mn - 1020;
    R := 256; G := 256 - 66 * T Div 150; B := 256 - 106 * T Div 150;
  End
  Else
  Begin
    T := Mn - 1170;
    R := 256 - (256 - 105) * T Div 120; G := 190 - (190 - 118) * T Div 120; B := 150 + (185 - 150) * T Div 120;
  End;
  If Weather = 1 Then
  Begin
    R := R * 205 Div 256; G := G * 212 Div 256; B := B * 232 Div 256;
  End;
  DayLight(R, G, B);
End;

{ quadrilatere de sol (case) a la hauteur Y }
Procedure GQ(X0, Z0, X1, Z1, Y, M, S : LongInt);
Begin
  NV := 0;
  FI[0] := AddV(X0, Y, Z0); FI[1] := AddV(X0, Y, Z1); FI[2] := AddV(X1, Y, Z1); FI[3] := AddV(X1, Y, Z0);
  FixShade := S;
  Face(4, M, FF_FIXED Or FF_GROUND);
End;

{ berge verticale (de 0 a WATERY) }
Procedure GW(X0, Z0, X1, Z1, M, S : LongInt);
Begin
  NV := 0;
  FI[0] := AddV(X0, 0, Z0); FI[1] := AddV(X1, 0, Z1); FI[2] := AddV(X1, WATERY, Z1); FI[3] := AddV(X0, WATERY, Z0);
  FixShade := S;
  Face(4, M, FF_FIXED Or FF_GROUND Or FF_DBL);
End;

Function IsWet(X, Z : LongInt) : Boolean;
Var G : LongInt;
Begin
  If Not InMap(X, Z) Then
  Begin
    IsWet := False;
    Exit;
  End;
  G := TGr[TI(X, Z)];
  IsWet := (G = G_WATER) Or (G = G_DEEP) Or (G = G_PLANK);
End;

Procedure DrawGround(X, Z : LongInt);
Var K, G, X0, Z0, Ch, S, Za, Hi, Lo : LongInt;
Begin
  K := TI(X, Z); G := TGr[K];
  X0 := X * TS; Z0 := Z * TS; Ch := (X + Z) And 1;
  Case G Of
    G_GRASS :
      If Hash(X, Z, 21) Mod 11 = 0 Then GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_GRASS, 3 + Ch)
      Else GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_GRASS, 4 + Ch);
    G_WILD : GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_WILD, 3 + Ch);
    G_PATH : GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_DIRT, 4 + (Hash(X, Z, 2) And 1));
    G_SOIL :
      Begin
        { sillons : quatre billons clairs et creux sombres }
        If (TWet[K] <> 0) Or (Weather = 1) Then
        Begin
          Hi := 3; Lo := 1;
        End
        Else
        Begin
          Hi := 5; Lo := 3;
        End;
        For S := 0 To 3 Do
        Begin
          Za := Z0 + S * 64;
          GQ(X0, Za, X0 + TS, Za + 18, 0, M_SOIL, Hi - 1);
          GQ(X0, Za + 18, X0 + TS, Za + 44, 0, M_SOIL, Hi);
          GQ(X0, Za + 44, X0 + TS, Za + 64, 0, M_SOIL, Lo);
        End;
      End;
    G_WATER, G_DEEP, G_PLANK :
      Begin
        S := 4;
        If ((Hash(X, Z, 9) + Tick Div 5) Mod 9) = 0 Then S := 5
        Else If ((Hash(X, Z, 10) + Tick Div 7) Mod 13) = 0 Then S := 3;
        GQ(X0, Z0, X0 + TS, Z0 + TS, WATERY, M_WATER, S);
        If Not IsWet(X, Z - 1) Then GW(X0, Z0, X0 + TS, Z0, M_DIRT, 2);
        If Not IsWet(X, Z + 1) Then GW(X0 + TS, Z0 + TS, X0, Z0 + TS, M_DIRT, 3);
        If Not IsWet(X - 1, Z) Then GW(X0, Z0 + TS, X0, Z0, M_DIRT, 2);
        If Not IsWet(X + 1, Z) Then GW(X0 + TS, Z0, X0 + TS, Z0 + TS, M_DIRT, 3);
        If G = G_PLANK Then
        Begin
          For S := 0 To 3 Do
            GQ(X0 + 2, Z0 + S * 64 + 3, X0 + TS - 2, Z0 + S * 64 + 61, 12, M_WOOD, 4 + (S + Z) And 1);
          PBox(X0 + 6, -60, Z0 + 6, X0 + 26, 12, Z0 + 26, M_BARK, M_BARK);
          PBox(X0 + TS - 26, -60, Z0 + 6, X0 + TS - 6, 12, Z0 + 26, M_BARK, M_BARK);
        End;
      End;
    G_SAND : GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_SAND, 4 + (Hash(X, Z, 3) And 1));
    G_COBBLE :
      Begin
        GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_ROCK, 4 + Ch);
      End;
  Else
    GQ(X0, Z0, X0 + TS, Z0 + TS, 0, M_DIRT, 3);
  End;
End;

Procedure DrawTileObj(K : LongInt);
Var X, Z, Wx, Wz, O, V, H, T, St, G, M : LongInt;
Begin
  X := K Mod MW; Z := K Div MW;
  Wx := X * TS + 128; Wz := Z * TS + 128;
  O := TOb[K]; V := TOv[K];
  H := Hash(X, Z, 4);
  Case O Of
    O_NONE, O_BLD : ;
    O_WEED :
      If DetailOpt > 0 Then
      Begin
        ModelAt(Wx, 0, Wz, V * 37, 256); NewId; Weed(H And 4095);
      End
      Else
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; PSphere(0, 0, 0, 40, 30, 6, M_WILD, -1, 0);
      End;
    O_ROCK :
      Begin
        ModelAt(Wx, 0, Wz, V * 40, 256); Shadow(Wx + 24, Wz - 18, 54, 44); NewId; Rock(V, 0);
      End;
    O_BIGROCK :
      Begin
        ModelAt(Wx, 0, Wz, V * 40, 256); Shadow(Wx + 40, Wz - 30, 100, 80); NewId; Rock(V, 1);
      End;
    O_STUMP :
      Begin
        ModelAt(Wx, 0, Wz, V * 50, 256); Shadow(Wx + 20, Wz - 14, 44, 36); NewId; Stump;
      End;
    O_TREE, O_BORDER, O_PINE :
      Begin
        TreeLo := Ord((DetailOpt = 0) Or (ZoomI >= 3) Or (AbsI(Wx - CamFx) + AbsI(Wz - CamFz) > 6 * TS));
        If (O = O_PINE) Or ((O = O_BORDER) And ((H And 1) = 0)) Then
        Begin
          ModelAt(Wx, 0, Wz, H, 256); Shadow(Wx + 50, Wz - 40, 100, 80); NewId; Pine(V + H);
        End
        Else
        Begin
          ModelAt(Wx, 0, Wz, 0, 256); Shadow(Wx + 60, Wz - 46, 130, 100); NewId;
          G := (V Shr 5) * 10;
          If G > 0 Then G := G * ISin((Tick * 160) And 1023) Div 16384;
          RoundTree((V And 31) + H, G, 256);
        End;
      End;
    O_BUSH :
      Begin
        ModelAt(Wx, 0, Wz, H, 256); Shadow(Wx + 30, Wz - 20, 70, 56); NewId; Bush(V + H);
      End;
    O_FENCE :
      Begin
        M := 0;
        If InMap(X + 1, Z) And (TOb[K + 1] = O_FENCE) Then M := M Or 1;
        If InMap(X, Z + 1) And (TOb[K + MW] = O_FENCE) Then M := M Or 2;
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Fence(M);
      End;
    O_FLOWER :
      If DetailOpt > 0 Then
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Flowers(H);
      End;
    O_SIGN :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; SignPost;
      End;
    O_WELL :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); Shadow(Wx + 40, Wz - 30, 90, 80); NewId; Well;
      End;
    O_GATE :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId;
        If GateOpen(K) Then Gate(1) Else Gate(0);
      End;
    O_LAMP :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Lamp;
      End;
    O_BENCH :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Bench;
      End;
    O_FOUNT :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); Shadow(Wx + 40, Wz - 30, 210, 200); NewId; Fountain(Tick);
      End;
    O_REED :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Reed(H);
      End;
    O_POST :
      Begin
        ModelAt(Wx, 0, Wz, 0, 256); NewId; Post;
      End;
  End;
  { culture }
  T := TCrop[K];
  If T > 0 Then
  Begin
    St := MinI(3, TCp[K] Div 256000);
    If St = 3 Then G := 255 Else G := (TCp[K] Mod 256000) Div 1001;
    ModelAt(Wx, 0, Wz, (H And 63) - 32, 256);
    If T - 1 = I_POMME Then Shadow(Wx + 60, Wz - 40, 60 + St * 30, 50 + St * 24)
    Else If St > 0 Then Shadow(Wx + 16, Wz - 12, 30 + St * 22, 26 + St * 18);
    NewId;
    DrawCrop(T - 1, St, G, Hash(X, Z, 9));
  End;
  { parcelle a vendre : piquet et pancarte au coin }
  V := TPar[K];
  If (V < NPAR) And (O = O_NONE) And (T = 0) Then
    If (ParOwn[V] = 0) And (X = ParX[V]) And (Z = ParZ[V]) Then
    Begin
      ModelAt(Wx, 0, Wz, 0, 256); NewId;
      PBox(-6, 0, -6, 6, 100, 6, M_WOOD, M_WOOD);
      PBox(-44, 70, -8, 44, 124, -4, M_YELLOW, M_YELLOW);
      PBox(-36, 80, -10, 36, 84, -8, M_RED, M_RED);
    End;
End;

{ le batiment est-il dans le champ ? }
Function BldVisible(B : LongInt) : Boolean;
Var Cx, Cz, Px_, Py_, Vz, R : LongInt;
Begin
  Cx := BX[B] * TS + BW[B] * TS Div 2; Cz := BZ[B] * TS + BH[B] * TS Div 2;
  Vz := ViewZ(Cx, 150, Cz);
  BldVisible := False;
  If Vz < NEARZ + 100 Then Exit;
  If Not Project(Cx, 150, Cz, Px_, Py_) Then Exit;
  R := PixSize(MaxI(BW[B], BH[B]) * TS Div 2 + 400, Vz);
  BldVisible := (Px_ > -R) And (Px_ < RW + R) And (Py_ > -R) And (Py_ < RH + R);
End;

Function EntVisible(X, Z : LongInt) : Boolean;
Var Px_, Py_, Vz, R : LongInt;
Begin
  EntVisible := False;
  Vz := ViewZ(X, 100, Z);
  If Vz < NEARZ + 60 Then Exit;
  If Not Project(X, 100, Z, Px_, Py_) Then Exit;
  R := PixSize(300, Vz);
  EntVisible := (Px_ > -R) And (Px_ < RW + R) And (Py_ > -R) And (Py_ < RH + R);
End;

{ objet le plus abondant du sac (pour les caisses sur le dos) }
Function BagMain : LongInt;
Var K, B : LongInt;
Begin
  B := -1;
  For K := 0 To NITEM - 1 Do
    If (Bag[K] > 0) And ((B < 0) Or (Bag[K] > Bag[B])) Then B := K;
  BagMain := B;
End;

Procedure DrawPeople;
Var E, Sc, Dip : LongInt;
Begin
  { le fermier }
  LookFarmer;
  PsWalk := PAn; PsMove := PMove;
  If PActT > 0 Then
  Begin
    PsPose := PActK; PsPoseT := PActT;
  End;
  If BagCount > 0 Then
  Begin
    PsCarry := BagMain; PsCarryQ := BagCount;
  End;
  If InBoat <> 0 Then
  Begin
    ModelAt(BoatX, -22, BoatZ, BoatA, 256); NewId;
    Rowboat(RowAn, PMove);
    If FishSt > 0 Then
    Begin
      If FishSt = 2 Then Dip := -14 + (Tick And 1) * 8 Else Dip := ISin((Tick * 40) And 1023) * 3 Div 16384;
      Stick(40, 100, -30, 60, 210, -250, 3, M_WOOD);
      Stick(60, 210, -250, 60, 8 + Dip, -440, 1, M_WHITE);
      PSphere(60, Dip, -440, 10, 9, 6, M_RED, -1, 2);
      PSphere(60, Dip + 8, -440, 7, 6, 5, M_WHITE, -1, 2);
    End;
    PsSit := 1; PsRow := RowAn; PsCarryQ := 0; PsPose := 0;
    ModelAt(BoatX, -30, BoatZ, BoatA, 256); NewId;
    Person;
  End
  Else
  Begin
    ModelAt(PX, 0, PZ, PA, 256); Shadow(PX + 14, PZ - 10, 48, 42); NewId;
    Person;
    { la chaloupe au ponton }
    If EntVisible(BoatX, BoatZ) Then
    Begin
      ModelAt(BoatX, -22, BoatZ, BoatA, 256); NewId; Rowboat(0, 0);
    End;
  End;
  { villageois, clients, ouvriers }
  For E := 0 To MaxE - 1 Do
  Begin
    If EOn[E] = 0 Then Continue;
    If Not EntVisible(EX[E], EZ[E]) Then Continue;
    Sc := 256;
    Case EK[E] Of
      E_NPC :
        Begin
          LookNpc(ENpc[E]);
          If ENpc[E] = 5 Then Sc := 190;
        End;
      E_CUST :
        Begin
          LookPeople(ELook[E]);
          Sc := 234 + ELook[E] Mod 28;
        End;
    Else
      Begin
        LookWorker(ELook[E]);
        If ECq[E] > 0 Then
        Begin
          PsCarry := ECarry[E]; PsCarryQ := ECq[E];
        End;
        If (ET[E] > 0) And (EMov[E] = 0) And (ESt[E] = 0) Then
        Begin
          If ERole[E] = W_WATER Then PsPose := 5 Else PsPose := 4;
          PsPoseT := ET[E] Mod 8;
        End;
      End;
    End;
    PsWalk := EAn[E]; PsMove := EMov[E];
    ModelAt(EX[E], 0, EZ[E], EA[E], Sc); Shadow(EX[E] + 12, EZ[E] - 10, 46 * Sc Div 256, 40 * Sc Div 256); NewId;
    Person;
  End;
End;

Procedure Draw3D;
Var X, Z, Cx, Cz, R, Wx, Wz, Vz, Px_, Py_, Mg, Hg, K, B, F, Tx, Tz : LongInt;
Begin
  SetLight;
  If InBoat <> 0 Then
  Begin
    Tx := BoatX; Tz := BoatZ;
  End
  Else
  Begin
    Tx := PX; Tz := PZ;
  End;
  CamFx := CamFx + (Tx - CamFx) Div 3; CamFz := CamFz + (Tz - CamFz) Div 3;
  If AbsI(Tx - CamFx) > 2000 Then CamFx := Tx;
  If AbsI(Tz - CamFz) > 2000 Then CamFz := Tz;
  { rotation douce de la camera vers l'angle voulu }
  K := ((CamYawT - CamYaw + 512) And 1023) - 512;
  If AbsI(K) <= 12 Then CamYaw := CamYawT And 1023 Else CamYaw := (CamYaw + K Div 3) And 1023;
  CamDist := CamDist + (ZoomD[ZoomI] - CamDist) Div 3;
  SetCamera(CamFx, 40, CamFz, CamYaw, CamPitch, CamDist);
  FillChar(RB, RN, M_FOLI * NSH + 1);
  FillChar(ZB, RN * 4, 0);
  FillChar(IB, RN, 0);
  NFaces := 0; NPix := 0; CurId := 2;
  ModelAt(0, 0, 0, 0, 256);
  { sol et liste des cases visibles }
  NVis := 0;
  Cx := CamFx Div TS; Cz := CamFz Div TS; R := CamDist Div 170 + 4;
  For Z := Cz - R To Cz + R Do
    For X := Cx - R To Cx + R Do
    Begin
      If Not InMap(X, Z) Then Continue;
      Wx := X * TS + 128; Wz := Z * TS + 128;
      Vz := ViewZ(Wx, 0, Wz);
      If Vz < 200 Then Continue;
      Dummy := Ord(Project(Wx, 0, Wz, Px_, Py_));
      Mg := PixSize(TS, Vz); Hg := PixSize(560, Vz);
      If (Px_ < -Mg * 2) Or (Px_ > RW + Mg * 2) Or (Py_ < -Mg) Or (Py_ > RH + Hg) Then Continue;
      If Py_ < RH + Mg Then
      Begin
        ModelAt(0, 0, 0, 0, 256);
        DrawGround(X, Z);
      End;
      If NVis < MaxVis Then
      Begin
        VisT[NVis] := TI(X, Z); Inc(NVis);
      End;
    End;
  { objets et cultures }
  For K := 0 To NVis - 1 Do
    If (TOb[VisT[K]] <> O_NONE) Or (TCrop[VisT[K]] <> 0) Or (TPar[VisT[K]] < NPAR) Then DrawTileObj(VisT[K]);
  { batiments }
  For B := 0 To NB - 1 Do
    If BldVisible(B) Then DrawBuilding(B);
  { arbres qui tombent }
  For F := 0 To MaxFall - 1 Do
    If FlOn[F] <> 0 Then
    Begin
      K := FlT[F] * FlT[F] * 256 Div 400;
      If K > 250 Then K := 250;
      ModelAt(FlX[F], 0, FlZ[F], 0, 256); NewId;
      RoundTree(FlV[F], K, FlD[F]);
    End;
  DrawPeople;
  If Outline <> 0 Then Outlines;
  Upscale;
End;

{ ==================================================================== }
{ Textes et bulles par-dessus la vue                                    }
{ ==================================================================== }

{ position a l'ecran (points de la vue) d'un point du monde }
Function ScreenAt(X, Y, Z : LongInt; Var Sx_, Sy_ : LongInt) : Boolean;
Begin
  ScreenAt := Project(X, Y, Z, Sx_, Sy_);
  Sx_ := Sx_ * RS; Sy_ := Sy_ * RS;
End;

Procedure Bubble(X1, Y1, X2, Y2, Tx, C : LongInt);
Var K : LongInt;
Begin
  RRect(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, 5, C_OUT);
  RRect(X1, Y1, X2, Y2, 4, C);
  For K := 0 To 6 Do
  Begin
    Rect(Tx - 6 + K, Y2 + K, Tx + 6 - K * 2, Y2 + K, C);
    Pix(Tx - 7 + K, Y2 + K, C_OUT); Pix(Tx + 7 - K * 2, Y2 + K, C_OUT);
  End;
End;

Function Fit(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Fit := Copy(S, 1, N - 1) + '.' Else Fit := S;
End;

{ ligne de texte centree, entouree de noir }
Procedure CText(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  TextOut(Cx - Length(S) * 4, Y, S, C, C_BLACK);
End;

Procedure DrawOverlays;
Var K, Sx_, Sy_, W, X1, Y1, N, It, C, D, P : LongInt; S, S2 : String;
Begin
  ToView;
  { bulles des clients }
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] = 0) Or (EK[K] <> E_CUST) Then Continue;
    If Not ScreenAt(EX[K], 270, EZ[K], Sx_, Sy_) Then Continue;
    If (Sx_ < -40) Or (Sx_ > VW + 40) Or (Sy_ < 10) Or (Sy_ > VH) Then Continue;
    If (ESt[K] = 1) Or ((ESt[K] = 0) And (ESlot[K] >= 0) And (ESlot[K] <= 1)) Then
    Begin
      It := EWant[K];
      Bubble(Sx_ - 30, Sy_ - 48, Sx_ + 30, Sy_ - 8, Sx_, C_WHITE);
      PutIcon(It, Sx_ - 28, Sy_ - 45);
      Small(Sx_ + 6, Sy_ - 30, 'x' + IStr(EWQ[K]), C_TEXT, -1);
      If EPrem[K] <> 0 Then PutIconS(IC_ETOILE, Sx_ + 13, Sy_ - 47);
      { patience }
      If (ESt[K] = 1) And (ESlot[K] = 0) Then
      Begin
        P := EPat[K] * 56 Div MaxI(1, 700 - Diff * 150);
        If P > 56 Then P := 56;
        If P < 20 Then C := C_RED Else If P < 36 Then C := C_ORANGE Else C := C_GREEN;
        Rect(Sx_ - 28, Sy_ - 14, Sx_ + 28, Sy_ - 11, C_DGRAY);
        Rect(Sx_ - 28, Sy_ - 14, Sx_ - 28 + P, Sy_ - 11, C);
      End;
    End
    Else If (EBub[K] = 2) And (EBubT[K] > 0) Then
    Begin
      Bubble(Sx_ - 18, Sy_ - 40, Sx_ + 18, Sy_ - 8, Sx_, C_WHITE);
      PutIcon(IC_PIECE, Sx_ - 16, Sy_ - 40);
    End
    Else If (EBub[K] = 3) And (EBubT[K] > 0) Then
    Begin
      Bubble(Sx_ - 18, Sy_ - 36, Sx_ + 18, Sy_ - 8, Sx_, C_PINKUI);
      TextB(Sx_ - 12, Sy_ - 32, ':-(', C_RED);
    End;
  End;
  { villageois : commande en cours, nom }
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] = 0) Or (EK[K] = E_CUST) Then Continue;
    D := AbsI(EX[K] - PX) + AbsI(EZ[K] - PZ);
    If D > 12 * TS Then Continue;
    If Not ScreenAt(EX[K], 280, EZ[K], Sx_, Sy_) Then Continue;
    If (Sx_ < -40) Or (Sx_ > VW + 40) Or (Sy_ < 10) Or (Sy_ > VH) Then Continue;
    If EK[K] = E_NPC Then
    Begin
      N := ENpc[K];
      If (OrdOn[N] <> 0) And (N <> 0) And (N <> 1) Then
      Begin
        Bubble(Sx_ - 22, Sy_ - 44, Sx_ + 22, Sy_ - 8, Sx_, C_GOLD);
        PutIcon(OrdIt1[N], Sx_ - 20, Sy_ - 42);
        TextB(Sx_ + 10, Sy_ - 36, '!', C_RED);
      End;
      If (D < 5 * TS) Or (ShowNames <> 0) Then CText(Sx_, Sy_ + 4, NpcName[N], C_WHITE);
    End
    Else If (D < 5 * TS) Or (ShowNames <> 0) Then CText(Sx_, Sy_ + 4, 'Ouvrier (' + WorkName[ERole[K]] + ')', C_GOLD);
  End;
  { parcelles a vendre proches }
  For K := 0 To NPAR - 1 Do
  Begin
    If ParOwn[K] <> 0 Then Continue;
    D := AbsI(ParX[K] * TS - PX) + AbsI(ParZ[K] * TS - PZ);
    If D > 7 * TS Then Continue;
    If Not ScreenAt(ParX[K] * TS + 128, 150, ParZ[K] * TS + 128, Sx_, Sy_) Then Continue;
    If (Sx_ < 0) Or (Sx_ > VW) Or (Sy_ < 20) Or (Sy_ > VH - 30) Then Continue;
    S := #133' vendre : ' + NStr(ParCost[K]) + ' $';
    If ParLv[K] > Level Then S := S + ' (niv. ' + IStr(ParLv[K]) + ')';
    CText(Sx_, Sy_ - 20, S, C_GOLD);
  End;
  { textes flottants }
  For K := 0 To MaxFt - 1 Do
  Begin
    If FtOn[K] = 0 Then Continue;
    If Not ScreenAt(FtX[K], FtY[K] + 150 + FtT[K] * 5, FtZ[K], Sx_, Sy_) Then Continue;
    W := Length(FtS[K]) * 8;
    X1 := Sx_ - W Div 2; Y1 := Sy_ - 8;
    If FtI[K] >= 0 Then
    Begin
      PutIconS(FtI[K], X1 - 18, Y1);
    End;
    TextOut(X1, Y1, FtS[K], FtC[K], C_BLACK);
  End;
  { pluie }
  If Weather = 1 Then
    For K := 0 To 70 Do
    Begin
      X1 := (Hash(K, Tick, 31) Mod (VW + 40)) - 20; Y1 := Hash(K, Tick, 32) Mod VH;
      Line(X1, Y1, X1 - 4, Y1 + 10, C_RAIN);
    End;
  { objectif (en haut) }
  Rect(0, 0, VW - 1, 19, C_PAPER);
  Rect(0, 20, VW - 1, 20, C_PAPER2);
  PutIconS(IC_ETOILE, 3, 2);
  Text(23, 2, Fit(ObjLine, 52), C_TEXT);
  { message ou action possible (en bas) }
  If MsgT > 0 Then S := Msg Else S := ActionHint;
  If S <> '' Then
  Begin
    If Length(S) > 54 Then
    Begin
      N := 54;
      While (N > 20) And (S[N] <> ' ') Do Dec(N);
      S2 := Copy(S, N + 1, 255);
      S := Copy(S, 1, N - 1);
      CText(VW Div 2, VH - 38, S, C_WHITE);
      CText(VW Div 2, VH - 21, Fit(S2, 54), C_WHITE);
    End
    Else CText(VW Div 2, VH - 21, S, C_WHITE);
  End;
  If Paused <> 0 Then
  Begin
    Rect(VW Div 2 - 60, VH Div 2 - 16, VW Div 2 + 60, VH Div 2 + 14, C_GRAY);
    Bevel(VW Div 2 - 60, VH Div 2 - 16, VW Div 2 + 60, VH Div 2 + 14, C_WHITE, C_DGRAY);
    TextB(VW Div 2 - 20, VH Div 2 - 8, 'Pause', C_TEXT);
  End;
  If UiK <> 0 Then DrawUi;
End;

Procedure RenderView;
Var T0 : LongInt;
Begin
  T0 := NowMs;
  Draw3D;
  DrawOverlays;
  ViewMs := NowMs - T0;
End;

{ ==================================================================== }
{ Boites de dialogue dans la vue (boutique, banque, grange, kiosque...) }
{ ==================================================================== }

Const
  U_SHOP = 1; U_BANK = 2; U_BARN = 3; U_KIOSK = 4; U_FACT = 5; U_TALK = 6; U_WORK = 7; U_INV = 8; U_OBJ = 9;
  U_HOUSE = 10; U_INN = 11; U_HUT = 12;
  MaxRow = 40; MaxBtn = 4; MaxHit = 64;
  DX1 = 14; DY1 = 24; DX2 = 433; DY2 = 306; RowH = 34;
  ToolName : Array[0..NTOOL - 1] Of String[16] = (
    'Main (auto)', 'Hache', 'Pioche', 'Houe', 'Graines', 'Arrosoir', 'Faucille');
  NUP = 6;
  UpName : Array[0..NUP - 1] Of String[20] = ('Hache', 'Pioche', 'Arrosoir', 'Sac', 'Bottes', #144'tal du kiosque');
  UpMax : Array[0..NUP - 1] Of LongInt = (3, 3, 3, 4, 3, 4);
  UpBase : Array[0..NUP - 1] Of LongInt = (120, 120, 100, 150, 100, 130);
  UpIcon : Array[0..NUP - 1] Of LongInt = (IC_HACHE, IC_PIOCHE, IC_ARROSOIR, IC_SAC, IC_MAISON, IC_PIECE);

Var
  UiB, UiN, UiTab, UiTabN, UiSel, UiTop, RowN, BtnN, HitN : LongInt;
  UiTitle, UiInfo, UiInfo2 : String;
  UiTabS : Array[0..3] Of String[16];
  RowIc, RowQ, RowCmd : Array[0..MaxRow - 1] Of LongInt;
  RowOn : Array[0..MaxRow - 1] Of Boolean;
  RowT, RowD : Array[0..MaxRow - 1] Of String[54];
  RowR : Array[0..MaxRow - 1] Of String[20];
  BtnT : Array[0..MaxBtn - 1] Of String[24];
  BtnCmd : Array[0..MaxBtn - 1] Of LongInt;
  BtnOn : Array[0..MaxBtn - 1] Of Boolean;
  HitX1, HitY1, HitX2, HitY2, HitCmd : Array[0..MaxHit - 1] Of LongInt;

Function UpLv(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : UpLv := AxeLv;
    1 : UpLv := PickLv;
    2 : UpLv := CanLv;
    3 : UpLv := BagLv;
    4 : UpLv := BootLv;
  Else
    UpLv := ShelfLv;
  End;
End;

Function UpCost(K : LongInt) : LongInt;
Begin
  UpCost := UpBase[K] * UpLv(K) * UpLv(K);
End;

Function UpNeed(K : LongInt) : LongInt;
Begin
  UpNeed := UpLv(K) * 2;
End;

Function Have(It : LongInt) : LongInt;
Begin
  Have := Bag[It] + Barn[It];
End;

{ prend N objets (sac d'abord, puis grange) }
Procedure Take(It, N : LongInt);
Var A : LongInt;
Begin
  A := MinI(N, Bag[It]);
  Bag[It] := Bag[It] - A;
  Barn[It] := MaxI(0, Barn[It] - (N - A));
  BarDirty := 1; PanelDirty := 1;
End;

Procedure RowAdd(Ic, Q, Cmd : LongInt; T, R, D : String; On : Boolean);
Begin
  If RowN >= MaxRow Then Exit;
  RowIc[RowN] := Ic; RowQ[RowN] := Q; RowCmd[RowN] := Cmd; RowT[RowN] := T; RowR[RowN] := R; RowD[RowN] := D;
  RowOn[RowN] := On;
  Inc(RowN);
End;

Procedure BtnAdd(T : String; Cmd : LongInt; On : Boolean);
Begin
  If BtnN >= MaxBtn Then Exit;
  BtnT[BtnN] := T; BtnCmd[BtnN] := Cmd; BtnOn[BtnN] := On;
  Inc(BtnN);
End;

Function RecText(R : LongInt) : String;
Var S : String;
Begin
  S := IStr(RecQ1[R]) + ' ' + ItemName[RecIn1[R]];
  If RecIn2[R] >= 0 Then S := S + ' + ' + IStr(RecQ2[R]) + ' ' + ItemName[RecIn2[R]];
  If RecIn3[R] >= 0 Then S := S + ' + ' + IStr(RecQ3[R]) + ' ' + ItemName[RecIn3[R]];
  RecText := S + ' (' + IStr(RecSec[R]) + ' s)';
End;

Function ParName(P : LongInt) : String;
Begin
  If P < 12 Then ParName := 'Champ ' + IStr(P + 1)
  Else If P < 20 Then ParName := 'For'#136't ' + IStr(P - 11)
  Else ParName := 'Verger';
End;

{ ---- construction du contenu de chaque boite ---- }

Procedure BuildUi;
Var K, B, R, N : LongInt; S : String; Ok : Boolean;
Begin
  RowN := 0; BtnN := 0; UiInfo := ''; UiInfo2 := ''; UiTabN := 0;
  Case UiK Of
    U_SHOP :
      Begin
        UiTitle := 'Graineterie de Mme P'#130'tunia';
        UiTabN := 4;
        UiTabS[0] := 'Graines'; UiTabS[1] := 'Outils'; UiTabS[2] := 'B'#131'timents'; UiTabS[3] := 'Parcelles';
        UiInfo := 'Argent : ' + NStr(Money) + ' $   Bois : ' + IStr(Have(I_BOIS)) + '   Pierres : ' + IStr(Have(I_PIERRE));
        Case UiTab Of
          0 :
            Begin
              For K := 0 To NCROP - 1 Do
              Begin
                If CropLv[K] <= Level Then
                  S := 'Pousse en ' + IStr(GrowSec[K]) + ' s, se vend ' + IStr(ItemPrice[K]) + ' $'
                Else S := 'Niveau ' + IStr(CropLv[K]) + ' requis';
                If K = I_POMME Then
                  RowAdd(K, Seeds[K], 100 + K, 'Pommier (jeune plant)', IStr(SeedPrice[K]) + ' $', S, CropLv[K] <= Level)
                Else RowAdd(K, Seeds[K], 100 + K, 'Graines : ' + ItemName[K], IStr(SeedPrice[K]) + ' $', S, CropLv[K] <= Level);
              End;
              BtnAdd('~Acheter 1', -1, True); BtnAdd('Acheter ~10', -10, True);
            End;
          1 :
            Begin
              For K := 0 To NUP - 1 Do
              Begin
                If UpLv(K) >= UpMax[K] Then
                  RowAdd(UpIcon[K], 0, 200 + K, UpName[K] + ' (niveau maximal)', '', 'D'#130'j'#133' au mieux.', False)
                Else
                Begin
                  Case K Of
                    0 : S := 'Abat un arbre en ' + IStr(AxeHits - 1) + ' coup(s)';
                    1 : S := 'Casse une pierre en ' + IStr(PickHits - 1) + ' coup(s)';
                    2 : S := 'Contenance : ' + IStr(CanCap) + ' -> ' + IStr(CanCap * 2) + ' arrosages';
                    3 : S := 'Contenance : ' + IStr(BagCap) + ' -> ' + IStr(BagCap + 4 + BagLv * 2) + ' objets';
                    4 : S := 'Marche plus vite';
                  Else
                    S := 'Contenance : ' + IStr(ShelfCap) + ' -> ' + IStr(ShelfCap + 15);
                  End;
                  If UpNeed(K) > Level Then S := 'Niveau ' + IStr(UpNeed(K)) + ' requis';
                  RowAdd(UpIcon[K], 0, 200 + K, UpName[K] + ' : niveau ' + IStr(UpLv(K) + 1), NStr(UpCost(K)) + ' $', S,
                         UpNeed(K) <= Level);
                End;
              End;
              BtnAdd('~Acheter', -1, True);
            End;
          2 :
            Begin
              For K := B_MILL To B_CANNERY Do
              Begin
                B := FindBld(K);
                If BBuilt[B] <> 0 Then RowAdd(IC_MAISON, 0, 300 + K, BldName[K], '', 'D'#130'j'#133' construit.', False)
                Else
                Begin
                  S := IStr(FacWood[K]) + ' bois, ' + IStr(FacStone[K]) + ' pierres';
                  If FacLv[K] > Level Then S := 'Niveau ' + IStr(FacLv[K]) + ' requis ; ' + S;
                  RowAdd(IC_MAISON, 0, 300 + K, BldName[K], NStr(FacCost[K]) + ' $', S, FacLv[K] <= Level);
                End;
              End;
              BtnAdd('~Construire', -1, True);
            End;
        Else
          Begin
            For K := 0 To NPAR - 1 Do
              If ParOwn[K] = 0 Then
              Begin
                If ParLv[K] > Level Then S := 'Niveau ' + IStr(ParLv[K]) + ' requis'
                Else If K >= 12 Then S := 'Bois '#133' couper, terrain '#133' d'#130'fricher'
                Else S := 'Friche '#133' d'#130'fricher puis labourer';
                RowAdd(IC_PARCELLE, 0, 400 + K, ParName(K) + ' (8 x 8 cases)', NStr(ParCost[K]) + ' $', S,
                       ParLv[K] <= Level);
              End;
            If RowN = 0 Then UiInfo2 := 'Toutes les parcelles sont '#133' vous.';
            BtnAdd('~Acheter', -1, True);
          End;
        End;
      End;
    U_BANK :
      Begin
        UiTitle := BldName[B_BANK];
        UiInfo := 'Pr'#136't : ' + NStr(Loan) + ' $ (3 %/j)   '#144'pargne : ' + NStr(Savings) + ' $ (1 %/j)';
        UiInfo2 := 'Plafond du pr'#136't : ' + NStr(500 + 300 * Level) + ' $';
        RowAdd(IC_BANQUE, 0, 501, 'Emprunter 100 $', '', 'Le pr'#136't co'#147'te 3 % par jour.', Loan + 100 <= 500 + 300 * Level);
        RowAdd(IC_BANQUE, 0, 502, 'Emprunter 500 $', '', 'Pour b'#131'tir ou acheter une parcelle.', Loan + 500 <= 500 + 300 * Level);
        RowAdd(IC_PIECE, 0, 503, 'Rembourser 100 $', '', 'Rend une partie du pr'#136't.', (Loan > 0) And (Money > 0));
        RowAdd(IC_PIECE, 0, 504, 'Tout rembourser', NStr(Loan) + ' $', 'Solde le pr'#136't.', (Loan > 0) And (Money >= Loan));
        RowAdd(IC_PIECE, 0, 505, 'Placer 100 $', '', 'L'''#130'pargne rapporte 1 % par jour.', Money >= 100);
        RowAdd(IC_PIECE, 0, 506, 'Retirer 100 $', '', 'Reprend une partie de l'''#130'pargne.', Savings > 0);
        RowAdd(IC_PIECE, 0, 507, 'Tout retirer', NStr(Savings) + ' $', 'Reprend toute l'''#130'pargne.', Savings > 0);
        BtnAdd('~Valider', -1, True);
      End;
    U_BARN :
      Begin
        UiTitle := 'Grange';
        UiInfo := 'Sac : ' + IStr(BagCount) + '/' + IStr(BagCap) + '    Entr'#130'e : d'#130'poser cet objet';
        For K := 0 To NITEM - 1 Do
          If (Bag[K] > 0) Or (Barn[K] > 0) Then
            RowAdd(K, Barn[K], 600 + K, ItemName[K], 'sac ' + IStr(Bag[K]), 'Grange : ' + IStr(Barn[K]) + '   Sac : ' +
                   IStr(Bag[K]), True);
        If RowN = 0 Then UiInfo2 := 'La grange est vide.';
        BtnAdd('~Tout d'#130'poser', 690, BagCount > 0); BtnAdd('~Reprendre', 691, RowN > 0);
      End;
    U_KIOSK :
      Begin
        UiTitle := BldName[B_KIOSK];
        UiInfo := #144'tal : ' + IStr(ShelfCount) + '/' + IStr(ShelfCap) + '   Clients servis : ' + IStr(NServed) +
                  '   M'#130'contents : ' + IStr(NAngry);
        For K := 0 To NITEM - 1 Do
          If (Bag[K] > 0) Or (Shelf[K] > 0) Or ((Barn[K] > 0) And (K <> I_BOIS) And (K <> I_PIERRE)) Then
            RowAdd(K, Shelf[K], 700 + K, ItemName[K], IStr(SellPrice(K)) + ' $', #144'tal : ' + IStr(Shelf[K]) +
                   '   Sac : ' + IStr(Bag[K]) + '   Grange : ' + IStr(Barn[K]), Bag[K] + Barn[K] > 0);
        If RowN = 0 Then UiInfo2 := 'Rien '#133' vendre : r'#130'coltez d''abord !';
        BtnAdd('~Tout mettre', 790, BagCount > 0); BtnAdd('~Grange -> '#130'tal', 792, True);
        BtnAdd('~Reprendre', 791, ShelfCount > 0);
      End;
    U_FACT :
      Begin
        K := BK[UiB];
        UiTitle := BldName[K];
        If BBuilt[UiB] = 0 Then
        Begin
          UiInfo := 'Chantier : ' + NStr(FacCost[K]) + ' $, ' + IStr(FacWood[K]) + ' bois, ' + IStr(FacStone[K]) +
                    ' pierres, niveau ' + IStr(FacLv[K]);
          UiInfo2 := 'Vous avez ' + NStr(Money) + ' $, ' + IStr(Have(I_BOIS)) + ' bois, ' + IStr(Have(I_PIERRE)) + ' pierres.';
          For R := 0 To NREC - 1 Do
            If RecBld[R] = K Then RowAdd(RecOut[R], 0, 0, 'Fabriquera : ' + ItemName[RecOut[R]], '', RecText(R), False);
          Ok := (Money >= FacCost[K]) And (Have(I_BOIS) >= FacWood[K]) And (Have(I_PIERRE) >= FacStone[K]) And
                (Level >= FacLv[K]);
          BtnAdd('~Construire', 800, Ok);
        End
        Else
        Begin
          If BJobN[UiB] > 0 Then
            UiInfo := 'En cours : ' + ItemName[RecOut[BJob[UiB, 0]]] + ' (' + IStr(BJobT[UiB] Div 1000 + 1) + ' s), file ' +
                      IStr(BJobN[UiB]) + '/3'
          Else UiInfo := 'La machine attend des ingr'#130'dients (file 0/3).';
          If BOutN[UiB] > 0 Then
          Begin
            N := BOut[UiB, 0];
            RowAdd(N, BOutN[UiB], 899, 'Ramasser les produits (' + IStr(BOutN[UiB]) + ')', '', 'Ils vont dans le sac.', True);
          End;
          For R := 0 To NREC - 1 Do
            If RecBld[R] = K Then
              RowAdd(RecOut[R], Have(RecOut[R]), 810 + R, ItemName[RecOut[R]], IStr(ItemPrice[RecOut[R]]) + ' $',
                     RecText(R), HasIn(R, 1) And (BJobN[UiB] < 3));
          UiInfo2 := 'Les ingr'#130'dients sont pris dans le sac.';
          BtnAdd('~Fabriquer', -1, True); BtnAdd('~Ramasser', 899, BOutN[UiB] > 0);
        End;
      End;
    U_TALK :
      Begin
        N := UiN;
        UiTitle := NpcName[N] + ', ' + NpcJob[N];
        If OrdOn[N] = 0 Then
        Begin
          UiInfo := 'Merci pour tout ! Repassez me voir plus tard.';
          Case N Of
            2 : UiInfo2 := 'Rosa : L''auberge ach'#138'te vos plats et vos poissons.';
            3 : UiInfo2 := 'Le maire : La mairie affiche les objectifs du village.';
            4 : UiInfo2 := 'Gaston : La chaloupe est au bout du ponton (niveau 3).';
          Else
            UiInfo2 := 'Lili : Les clients adorent les produits bien frais !';
          End;
        End
        Else
        Begin
          UiInfo := 'J''aurais besoin de ceci, s''il vous pla'#140't :';
          UiInfo2 := 'R'#130'compense : ' + NStr(OrdMoney[N]) + ' $ et ' + IStr(OrdXP[N]) + ' XP';
          K := OrdIt1[N];
          RowAdd(K, OrdQ1[N], 0, Plur(OrdQ1[N], K), '', 'Vous en avez ' + IStr(Have(K)) + ' (sac et grange)',
                 Have(K) >= OrdQ1[N]);
          If OrdIt2[N] >= 0 Then
          Begin
            K := OrdIt2[N];
            RowAdd(K, OrdQ2[N], 0, Plur(OrdQ2[N], K), '', 'Vous en avez ' + IStr(Have(K)) + ' (sac et grange)',
                   Have(K) >= OrdQ2[N]);
          End;
          Ok := Have(OrdIt1[N]) >= OrdQ1[N];
          If (OrdIt2[N] >= 0) And (Have(OrdIt2[N]) < OrdQ2[N]) Then Ok := False;
          BtnAdd('~Livrer', 900, Ok);
        End;
      End;
    U_WORK :
      Begin
        UiTitle := BldName[B_WORKS];
        UiInfo := 'Ouvriers : ' + IStr(NWork) + '/3   Embauche 200 $, salaire 25 $ par jour';
        RowAdd(IC_OUVRIER, 0, 1000, 'Engager un r'#130'colteur', '200 $', 'R'#130'colte les champs m'#251'rs, porte '#133' la grange',
               (NWork < 3) And (Money >= 200) And (Level >= 2));
        RowAdd(IC_OUVRIER, 0, 1001, 'Engager un arroseur', '200 $', 'Arrose les plants qui ont soif',
               (NWork < 3) And (Money >= 200) And (Level >= 2));
        RowAdd(IC_OUVRIER, 0, 1002, 'Engager un porteur', '200 $', 'Porte les r'#130'coltes de la grange au kiosque',
               (NWork < 3) And (Money >= 200) And (Level >= 2));
        For K := 0 To MaxE - 1 Do
          If (EOn[K] <> 0) And (EK[K] = E_WORK) Then
            RowAdd(IC_OUVRIER, 0, 1010 + K, 'Renvoyer : ' + WorkName[ERole[K]], '', 'Il quittera la ferme.', True);
        If Level < 2 Then UiInfo2 := 'Le bureau embauche d'#138's le niveau 2.';
        BtnAdd('~Choisir', -1, True);
      End;
    U_INV :
      Begin
        UiTitle := 'Inventaire';
        UiInfo := 'Sac ' + IStr(BagCount) + '/' + IStr(BagCap) + '   Arrosoir ' + IStr(Water) + '/' + IStr(CanCap) +
                  '   Argent ' + NStr(Money) + ' $';
      End;
    U_OBJ :
      Begin
        UiTitle := 'Objectifs de l''histoire';
        UiInfo := 'Valeur de la ferme : ' + NStr(FarmValue) + ' $   Jour ' + IStr(Day);
        For K := 0 To NOBJ - 1 Do
        Begin
          If K < ObjIdx Then S := 'Atteint' Else If K = ObjIdx Then S := 'En cours : ' + IStr(MinI(ObjCount(K),
            ObjGoal[K])) + ' / ' + IStr(ObjGoal[K]) Else S := #133' venir';
          If ObjGoal[K] >= 1000 Then If K = ObjIdx Then S := 'En cours : ' + NStr(ObjCount(K)) + ' $';
          RowAdd(IC_ETOILE, 0, 0, IStr(K + 1) + '. ' + ObjText[K], '+' + IStr(ObjMoney[K]) + ' $', S, K <= ObjIdx);
        End;
      End;
    U_HOUSE :
      Begin
        UiTitle := BldName[B_HOUSE];
        UiInfo := 'Jour ' + IStr(Day) + ', ' + Two(Hour) + ':' + Two(Minute);
        RowAdd(IC_MAISON, 0, 1101, 'Dormir jusqu''au matin', '', 'Possible le soir (apr'#138's 18 h) ou la nuit',
               (Hour >= 18) Or (Hour < 6));
        RowAdd(IC_SAC, 0, 1103, 'Voir l''inventaire', '', 'Sac, graines, grange et '#130'tal', True);
        RowAdd(IC_ETOILE, 0, 1104, 'Voir les objectifs', '', 'L''histoire de la petite ferme', True);
        RowAdd(IC_MAISON, 0, 1102, 'Enregistrer la partie', '', 'Dans FERME.SAV (r'#130'pertoire courant)', True);
        BtnAdd('~Choisir', -1, True);
      End;
    U_INN, U_HUT :
      Begin
        If UiK = U_INN Then UiTitle := BldName[B_INN] Else UiTitle := BldName[B_HUT];
        UiInfo := 'On ach'#138'te ici vos plats et vos poissons (prix du march'#130').';
        For K := I_FARINE To I_POISSON Do
          If (Bag[K] > 0) And ((UiK = U_INN) Or (K = I_POISSON)) Then
            RowAdd(K, Bag[K], 1200 + K, 'Vendre : ' + Plur(Bag[K], K), NStr(ItemPrice[K] * Bag[K]) + ' $',
                   IStr(ItemPrice[K]) + ' $ pi'#138'ce', True);
        If RowN = 0 Then UiInfo2 := 'Vous n''avez rien '#133' vendre ici.';
        BtnAdd('~Vendre', -1, True);
      End;
  End;
  BtnAdd('~Fermer', 9999, True);
  If UiSel >= RowN Then UiSel := RowN - 1;
  If UiSel < 0 Then UiSel := 0;
End;

Procedure CloseUi;
Begin
  UiK := 0;
  PanelDirty := 1; BarDirty := 1;
End;

Procedure OpenUi(K : LongInt);
Begin
  UiK := K; UiSel := 0; UiTop := 0;
  If K <> U_SHOP Then UiTab := 0;
  PadQuiet;
  BuildUi;
  If K = U_OBJ Then
  Begin
    UiSel := MinI(ObjIdx, NOBJ - 1);
    UiTop := MaxI(0, UiSel - 2);
  End;
End;

Procedure OpenShop(Tab : LongInt);
Begin
  UiTab := Tab;
  OpenUi(U_SHOP);
End;

Procedure OpenBld(B : LongInt);
Begin
  UiB := B;
  Case BK[B] Of
    B_HOUSE : OpenUi(U_HOUSE);
    B_BARN : OpenUi(U_BARN);
    B_KIOSK : OpenUi(U_KIOSK);
    B_MILL, B_KITCHEN, B_BAKERY, B_POPCORN, B_CANNERY : OpenUi(U_FACT);
    B_BANK : OpenUi(U_BANK);
    B_SHOP : OpenShop(0);
    B_INN : OpenUi(U_INN);
    B_HALL : OpenUi(U_OBJ);
    B_HUT : OpenUi(U_HUT);
    B_WORKS : OpenUi(U_WORK);
  Else
    SetMsg('Une maison du village de Clairvallon. Ses habitants viennent au kiosque.');
  End;
End;

Procedure TalkTo(E : LongInt);
Var N : LongInt;
Begin
  If EK[E] = E_WORK Then
  Begin
    SetMsg('Ouvrier (' + WorkName[ERole[E]] + ') : Je m''occupe de tout, patron !');
    Exit;
  End;
  N := ENpc[E];
  EA[E] := Angle(PX - EX[E], PZ - EZ[E]);
  If N = 0 Then OpenUi(U_BANK)
  Else If N = 1 Then OpenShop(0)
  Else
  Begin
    UiN := N;
    OpenUi(U_TALK);
  End;
End;

{ ---- avance du temps (sommeil) ---- }

Procedure GrowAll(Ms : LongInt);
Var K, Gr, Inc_ : LongInt;
Begin
  For K := 0 To MN - 1 Do
  Begin
    If (TCrop[K] = 0) Or (TCp[K] >= 768000) Then Continue;
    Gr := GrowSec[TCrop[K] - 1];
    Inc_ := 768 * (Ms Div 1000) * 1000 Div Gr;
    If TWet[K] = 0 Then Inc_ := Inc_ Div 4;
    TCp[K] := MinI(768000, TCp[K] + Inc_);
    TWet[K] := 0;
  End;
End;

Procedure Sleep;
Var Ms : LongInt;
Begin
  If Hour >= 18 Then Ms := (360000 - DayMs) + 6 * 15000 Else Ms := 6 * 15000 - DayMs;
  If Ms <= 0 Then Exit;
  If Hour >= 18 Then
  Begin
    DayMs := 6 * 15000;
    NewDay;
  End
  Else DayMs := 6 * 15000;
  GrowAll(Ms Div 3);
  SetMsg('Bonne nuit... Jour ' + IStr(Day) + ', 6 h : les cultures ont pouss'#130' pendant la nuit.');
  PlaySnd(SN_START);
End;

Procedure SaveGame; Forward;

{ ---- commandes des boites ---- }

Procedure UiExec(C : LongInt);
Var K, N, B, A : LongInt;
Begin
  If C = 9999 Then
  Begin
    CloseUi;
    Exit;
  End;
  If (C = -1) Or (C = -10) Then
  Begin
    If (UiSel < 0) Or (UiSel >= RowN) Then Exit;
    If Not RowOn[UiSel] Then
    Begin
      PlaySnd(SN_ERR);
      Exit;
    End;
    If C = -10 Then
      For K := 1 To 10 Do UiExec(RowCmd[UiSel])
    Else UiExec(RowCmd[UiSel]);
    Exit;
  End;
  Case C Of
    100..113 :
      Begin
        K := C - 100;
        If CropLv[K] > Level Then Exit;
        If Money < SeedPrice[K] Then
        Begin
          SetMsg('Pas assez d''argent.');
          PlaySnd(SN_ERR);
          Exit;
        End;
        AddMoney(-SeedPrice[K]); Inc(Seeds[K]);
        SeedSel := K;
        PlaySnd(SN_BUY);
      End;
    200..205 :
      Begin
        K := C - 200;
        If (UpLv(K) >= UpMax[K]) Or (UpNeed(K) > Level) Then Exit;
        If Money < UpCost(K) Then
        Begin
          SetMsg('Pas assez d''argent pour cette am'#130'lioration.');
          PlaySnd(SN_ERR);
          Exit;
        End;
        AddMoney(-UpCost(K));
        Case K Of
          0 : Inc(AxeLv);
          1 : Inc(PickLv);
          2 : Begin Inc(CanLv); Water := CanCap; End;
          3 : Inc(BagLv);
          4 : Inc(BootLv);
        Else
          Inc(ShelfLv);
        End;
        Inc(CUpgr);
        SetMsg(UpName[K] + ' am'#130'lior'#130'(e) au niveau ' + IStr(UpLv(K)) + ' !');
        PlaySnd(SN_LEVEL);
        CheckObjectives;
      End;
    304..308 :
      Begin
        B := FindBld(C - 300);
        UiB := B;
        UiExec(800);
      End;
    400..420 :
      Begin
        K := C - 400;
        If (ParOwn[K] <> 0) Or (ParLv[K] > Level) Then Exit;
        If Money < ParCost[K] Then
        Begin
          SetMsg('Pas assez d''argent : la banque peut vous pr'#136'ter de quoi acheter.');
          PlaySnd(SN_ERR);
          Exit;
        End;
        AddMoney(-ParCost[K]);
        ParOwn[K] := 1; Inc(CParcel);
        AddXP(10);
        SetMsg(ParName(K) + ' achet'#130'(e) ! D'#130'frichez-le pour le cultiver.');
        PlaySnd(SN_QUEST);
        CheckObjectives;
      End;
    501 : If Loan + 100 <= 500 + 300 * Level Then Begin Loan := Loan + 100; AddMoney(100); PlaySnd(SN_COIN); End;
    502 : If Loan + 500 <= 500 + 300 * Level Then Begin Loan := Loan + 500; AddMoney(500); PlaySnd(SN_COIN); End;
    503 :
      Begin
        A := MinI(MinI(100, Loan), Money);
        Loan := Loan - A; AddMoney(-A); PlaySnd(SN_COIN);
      End;
    504 :
      If Money >= Loan Then
      Begin
        AddMoney(-Loan); Loan := 0; PlaySnd(SN_COIN);
        SetMsg('M. L'#130'cu : Pr'#136't sold'#130', bravo !');
      End;
    505 : If Money >= 100 Then Begin AddMoney(-100); Savings := Savings + 100; PlaySnd(SN_COIN); End;
    506 : Begin A := MinI(100, Savings); Savings := Savings - A; AddMoney(A); PlaySnd(SN_COIN); End;
    507 : Begin AddMoney(Savings); Savings := 0; PlaySnd(SN_COIN); End;
    600..628 :
      Begin
        K := C - 600;
        Barn[K] := Barn[K] + Bag[K]; Bag[K] := 0;
        PlaySnd(SN_PULL);
      End;
    690 :
      Begin
        For K := 0 To NITEM - 1 Do
        Begin
          Barn[K] := Barn[K] + Bag[K]; Bag[K] := 0;
        End;
        PlaySnd(SN_PULL);
      End;
    691 :
      If (UiSel >= 0) And (UiSel < RowN) Then
      Begin
        K := RowIc[UiSel];
        N := MinI(Barn[K], BagCap - BagCount);
        If N <= 0 Then
        Begin
          SetMsg('Le sac est plein.');
          PlaySnd(SN_ERR);
        End;
        If N > 0 Then
        Begin
          Barn[K] := Barn[K] - N; Bag[K] := Bag[K] + N;
        End;
      End;
    700..728 :
      Begin
        K := C - 700;
        N := MinI(Bag[K] + Barn[K], ShelfCap - ShelfCount);
        If N <= 0 Then
        Begin
          SetMsg(#144'tal plein (' + IStr(ShelfCap) + ') : agrandissez-le '#133' la graineterie.');
          PlaySnd(SN_ERR);
          Exit;
        End;
        A := MinI(N, Bag[K]);
        Bag[K] := Bag[K] - A; Barn[K] := Barn[K] - (N - A);
        Shelf[K] := Shelf[K] + N;
        PlaySnd(SN_PULL);
      End;
    790, 792 :
      Begin
        For K := 0 To NITEM - 1 Do
        Begin
          If (C = 792) And ((K = I_BOIS) Or (K = I_PIERRE)) Then Continue;
          If C = 790 Then N := MinI(Bag[K], ShelfCap - ShelfCount) Else N := MinI(Barn[K], ShelfCap - ShelfCount);
          If N <= 0 Then Continue;
          If C = 790 Then Bag[K] := Bag[K] - N Else Barn[K] := Barn[K] - N;
          Shelf[K] := Shelf[K] + N;
        End;
        If ShelfCount >= ShelfCap Then SetMsg(#144'tal plein (' + IStr(ShelfCap) + ' produits).');
        PlaySnd(SN_PULL);
      End;
    791 :
      Begin
        For K := 0 To NITEM - 1 Do
        Begin
          Barn[K] := Barn[K] + Shelf[K]; Shelf[K] := 0;
        End;
        SetMsg('L'''#130'tal est vid'#130' dans la grange.');
      End;
    800 :
      Begin
        K := BK[UiB];
        If (Money >= FacCost[K]) And (Have(I_BOIS) >= FacWood[K]) And (Have(I_PIERRE) >= FacStone[K]) And
           (Level >= FacLv[K]) And (BBuilt[UiB] = 0) Then
        Begin
          AddMoney(-FacCost[K]); Take(I_BOIS, FacWood[K]); Take(I_PIERRE, FacStone[K]);
          BBuilt[UiB] := 1; Inc(CBuilt);
          AddXP(30);
          SetMsg(BldName[K] + ' construit(e) !');
          PlaySnd(SN_QUEST);
          Float((BX[UiB] + 1) * TS, (BZ[UiB] + 1) * TS, 450, BldName[K] + ' !', C_GOLD, IC_MAISON);
          CheckObjectives;
          UiK := U_FACT;
        End
        Else
        Begin
          SetMsg('Il manque de l''argent, du bois, des pierres ou de l''exp'#130'rience.');
          PlaySnd(SN_ERR);
        End;
      End;
    810..822 :
      Begin
        If StartJob(UiB, C - 810) Then PlaySnd(SN_SEED)
        Else
        Begin
          SetMsg('Ingr'#130'dients manquants dans le sac (ou file pleine).');
          PlaySnd(SN_ERR);
        End;
      End;
    899 :
      Begin
        N := 0;
        While (BOutN[UiB] > 0) And (BagCount < BagCap) Do
        Begin
          K := BOut[UiB, 0];
          Inc(Bag[K]); Inc(N);
          For A := 0 To 4 Do BOut[UiB, A] := BOut[UiB, A + 1];
          Dec(BOutN[UiB]);
        End;
        If N > 0 Then PlaySnd(SN_HARV);
        If BOutN[UiB] > 0 Then SetMsg('Le sac est plein.');
        AddXP(N * 2);
      End;
    900 :
      Begin
        N := UiN;
        If (OrdOn[N] <> 0) And (Have(OrdIt1[N]) >= OrdQ1[N]) And ((OrdIt2[N] < 0) Or (Have(OrdIt2[N]) >= OrdQ2[N])) Then
        Begin
          Take(OrdIt1[N], OrdQ1[N]);
          If OrdIt2[N] >= 0 Then Take(OrdIt2[N], OrdQ2[N]);
          AddMoney(OrdMoney[N]); AddXP(OrdXP[N]);
          SetMsg(NpcName[N] + ' : Merci beaucoup ! (+' + NStr(OrdMoney[N]) + ' $)');
          OrdOn[N] := 0; OrdWait[N] := 900 + Rnd(1200);
          Inc(CDeliv); Inc(Repute, 3);
          PlaySnd(SN_QUEST);
          CheckObjectives;
        End;
      End;
    1000..1002 :
      If Level >= 2 Then
      Begin
        If HireWorker(C - 1000) Then
        Begin
          SetMsg('Un ' + WorkName[C - 1000] + ' rejoint la ferme.');
          PlaySnd(SN_QUEST);
        End
        Else PlaySnd(SN_ERR);
      End;
    1010..1029 :
      Begin
        K := C - 1010;
        If (EOn[K] <> 0) And (EK[K] = E_WORK) Then
        Begin
          If (ECq[K] > 0) And (ECarry[K] >= 0) Then Barn[ECarry[K]] := Barn[ECarry[K]] + ECq[K];
          EOn[K] := 0; Dec(NWork);
        End;
      End;
    1101 :
      Begin
        Sleep;
        CloseUi;
        Exit;
      End;
    1102 : SaveGame;
    1103 :
      Begin
        OpenUi(U_INV);
        Exit;
      End;
    1104 :
      Begin
        OpenUi(U_OBJ);
        Exit;
      End;
    1214..1240 :
      Begin
        K := C - 1200;
        N := Bag[K];
        If N > 0 Then
        Begin
          A := N * ItemPrice[K];
          If UiK = U_HUT Then A := A * 6 Div 5;
          Bag[K] := 0; AddMoney(A); AddXP(N * 2);
          Inc(CSold);
          Float(PX, PZ, 220, '+' + IStr(A) + ' $', C_GOLD, IC_PIECE);
          PlaySnd(SN_COIN);
          CheckObjectives;
        End;
      End;
  End;
  BarDirty := 1; PanelDirty := 1;
  If UiK <> 0 Then BuildUi;
End;

{ ---- dessin ---- }

Procedure AddHit(X1, Y1, X2, Y2, C : LongInt);
Begin
  If HitN >= MaxHit Then Exit;
  HitX1[HitN] := X1; HitY1[HitN] := Y1; HitX2[HitN] := X2; HitY2[HitN] := Y2; HitCmd[HitN] := C;
  Inc(HitN);
End;

{ texte avec mnemonique (~) souligne }
Procedure MText(X, Y : LongInt; S : String; C : LongInt);
Var K, P : LongInt; T : String;
Begin
  T := ''; P := -1;
  For K := 1 To Length(S) Do
    If S[K] = '~' Then P := Length(T) Else T := T + S[K];
  Text(X, Y, T, C);
  If P >= 0 Then Rect(X + P * 8, Y + 14, X + P * 8 + 6, Y + 14, C);
End;

Function MLen(S : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do
    If S[K] <> '~' Then Inc(N);
  MLen := N;
End;

Procedure PushButton(X1, Y1, X2, Y2 : LongInt; S : String; On, Def : Boolean);
Var C : LongInt;
Begin
  If Def Then Frame2(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_BLACK);
  Rect(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_WHITE, C_DGRAY);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_LGRAY, C_GRAY);
  If On Then C := C_TEXT Else C := C_DIM;
  MText((X1 + X2) Div 2 - MLen(S) * 4, (Y1 + Y2) Div 2 - 7, S, C);
End;

Function NRows : LongInt;
Begin
  If UiTabN > 0 Then NRows := 5 Else NRows := 6;
End;

Procedure DrawInventory(Y0 : LongInt);
Var K, N, X, Y, Sec : LongInt; S : String;
Begin
  For Sec := 0 To 3 Do
  Begin
    Case Sec Of
      0 : S := 'Sac';
      1 : S := 'Graines';
      2 : S := 'Grange';
    Else
      S := #144'tal du kiosque';
    End;
    Y := Y0 + Sec * 54;
    Text(DX1 + 8, Y, S, C_TEXT);
    Rect(DX1 + 8, Y + 17, DX2 - 8, Y + 52, C_WHITE);
    Bevel(DX1 + 7, Y + 16, DX2 - 7, Y + 53, C_DGRAY, C_WHITE);
    N := 0;
    For K := 0 To NITEM - 1 Do
    Begin
      Case Sec Of
        0 : If Bag[K] > 0 Then X := Bag[K] Else X := 0;
        1 : If K < NCROP Then X := Seeds[K] Else X := 0;
        2 : X := Barn[K];
      Else
        X := Shelf[K];
      End;
      If X <= 0 Then Continue;
      If N >= 11 Then Continue;
      PutIcon(K, DX1 + 12 + N * 37, Y + 19);
      Small(DX1 + 12 + N * 37 + 33 - Length(IStr(X)) * 4, Y + 46, IStr(X), C_WHITE, C_BLACK);
      Inc(N);
    End;
    If N = 0 Then Text(DX1 + 16, Y + 26, '(vide)', C_DIM);
  End;
End;

Procedure DrawUi;
Var X, Y, K, R, W, Yl, Nr, C, Bx, Tw : LongInt; S, I2 : String;
Begin
  HitN := 0; I2 := UiInfo2;
  SetClip(0, 0, VW - 1, VH - 1);
  { ombre, cadre, barre de titre }
  Rect(DX1 + 4, DY1 + 4, DX2 + 4, DY2 + 4, C_SHADOW);
  Rect(DX1, DY1, DX2, DY2, C_GRAY);
  Bevel(DX1, DY1, DX2, DY2, C_WHITE, C_BLACK);
  Bevel(DX1 + 1, DY1 + 1, DX2 - 1, DY2 - 1, C_LGRAY, C_DGRAY);
  Rect(DX1 + 3, DY1 + 3, DX2 - 3, DY1 + 20, C_TITLE);
  Text(DX1 + 26, DY1 + 4, Fit(UiTitle, 44), C_WHITE);
  { icone systeme et case de fermeture }
  Rect(DX1 + 5, DY1 + 5, DX1 + 20, DY1 + 18, C_GRAY);
  Bevel(DX1 + 5, DY1 + 5, DX1 + 20, DY1 + 18, C_WHITE, C_DGRAY);
  Rect(DX1 + 8, DY1 + 11, DX1 + 17, DY1 + 12, C_TEXT);
  Rect(DX2 - 20, DY1 + 5, DX2 - 5, DY1 + 18, C_GRAY);
  Bevel(DX2 - 20, DY1 + 5, DX2 - 5, DY1 + 18, C_WHITE, C_DGRAY);
  Line(DX2 - 16, DY1 + 8, DX2 - 9, DY1 + 15, C_TEXT); Line(DX2 - 9, DY1 + 8, DX2 - 16, DY1 + 15, C_TEXT);
  AddHit(DX2 - 20, DY1 + 5, DX2 - 5, DY1 + 18, 9999);
  Y := DY1 + 24;
  Text(DX1 + 8, Y, Fit(UiInfo, 51), C_TEXT);
  Y := Y + 18;
  { onglets du carnet }
  If UiTabN > 0 Then
  Begin
    Tw := (DX2 - DX1 - 16) Div UiTabN;
    For K := 0 To UiTabN - 1 Do
    Begin
      X := DX1 + 8 + K * Tw;
      If K = UiTab Then
      Begin
        Rect(X, Y, X + Tw - 3, Y + 19, C_LGRAY);
        Bevel(X, Y, X + Tw - 3, Y + 21, C_WHITE, C_DGRAY);
        TextB(X + (Tw - 3) Div 2 - Length(UiTabS[K]) * 4, Y + 2, UiTabS[K], C_TEXT);
      End
      Else
      Begin
        Rect(X, Y + 3, X + Tw - 3, Y + 19, C_GRAY);
        Bevel(X, Y + 3, X + Tw - 3, Y + 19, C_WHITE, C_DGRAY);
        Text(X + (Tw - 3) Div 2 - Length(UiTabS[K]) * 4, Y + 4, UiTabS[K], C_TEXT);
      End;
      AddHit(X, Y, X + Tw - 3, Y + 19, 3000 + K);
    End;
    Y := Y + 22;
  End;
  { liste (ou grille de l'inventaire) }
  Nr := NRows;
  Yl := Y;
  If UiK = U_INV Then DrawInventory(Y)
  Else
  Begin
    Rect(DX1 + 8, Yl, DX2 - 8, Yl + Nr * RowH + 3, C_WHITE);
    Bevel(DX1 + 7, Yl - 1, DX2 - 7, Yl + Nr * RowH + 4, C_DGRAY, C_WHITE);
    If UiSel < UiTop Then UiTop := UiSel;
    If UiSel >= UiTop + Nr Then UiTop := UiSel - Nr + 1;
    If UiTop > MaxI(0, RowN - Nr) Then UiTop := MaxI(0, RowN - Nr);
    For K := 0 To Nr - 1 Do
    Begin
      R := UiTop + K;
      If R >= RowN Then Break;
      Y := Yl + 2 + K * RowH;
      W := DX2 - 10;
      If RowN > Nr Then W := DX2 - 24;
      If R = UiSel Then
      Begin
        Rect(DX1 + 10, Y, W, Y + RowH - 1, C_SEL);
        C := C_WHITE;
      End
      Else If RowOn[R] Then C := C_TEXT Else C := C_DIM;
      If RowOn[R] Then PutIcon(RowIc[R], DX1 + 12, Y + 1) Else PutIconG(RowIc[R], DX1 + 12, Y + 1);
      If RowQ[R] > 0 Then
        Small(DX1 + 44 - Length(IStr(RowQ[R])) * 4, Y + RowH - 8, IStr(RowQ[R]), C_WHITE, C_BLACK);
      Text(DX1 + 50, Y + 1, Fit(RowT[R], (W - DX1 - 60 - Length(RowR[R]) * 8) Div 8), C);
      If RowR[R] <> '' Then
      Begin
        If (R = UiSel) Or Not RowOn[R] Then Text(W - 4 - Length(RowR[R]) * 8, Y + 1, RowR[R], C)
        Else Text(W - 4 - Length(RowR[R]) * 8, Y + 1, RowR[R], C_GREENDK);
      End;
      If R = UiSel Then Text(DX1 + 50, Y + 17, Fit(RowD[R], (W - DX1 - 56) Div 8), C_BLUEL)
      Else Text(DX1 + 50, Y + 17, Fit(RowD[R], (W - DX1 - 56) Div 8), C_DGRAY);
      AddHit(DX1 + 10, Y, W, Y + RowH - 1, 1000 + R);
    End;
    { barre de defilement }
    If RowN > Nr Then
    Begin
      X := DX2 - 22;
      Rect(X, Yl, X + 13, Yl + Nr * RowH + 3, C_LGRAY);
      Rect(X, Yl, X + 13, Yl + 13, C_GRAY); Bevel(X, Yl, X + 13, Yl + 13, C_WHITE, C_DGRAY);
      Rect(X, Yl + Nr * RowH - 10, X + 13, Yl + Nr * RowH + 3, C_GRAY);
      Bevel(X, Yl + Nr * RowH - 10, X + 13, Yl + Nr * RowH + 3, C_WHITE, C_DGRAY);
      For K := 0 To 3 Do
      Begin
        Rect(X + 6 - K, Yl + 4 + K, X + 7 + K, Yl + 4 + K, C_TEXT);
        Rect(X + 6 - K, Yl + Nr * RowH - 1 - K, X + 7 + K, Yl + Nr * RowH - 1 - K, C_TEXT);
      End;
      AddHit(X, Yl, X + 13, Yl + 13, 4001);
      AddHit(X, Yl + Nr * RowH - 10, X + 13, Yl + Nr * RowH + 3, 4002);
      W := (Nr * RowH - 28) * Nr Div RowN;
      Y := Yl + 14 + (Nr * RowH - 28 - W) * UiTop Div MaxI(1, RowN - Nr);
      Rect(X + 1, Y, X + 12, Y + W, C_GRAY); Bevel(X + 1, Y, X + 12, Y + W, C_WHITE, C_DGRAY);
    End;
    { ligne d'information : sous la liste s'il y a de la place, sinon entre les boutons }
    If (I2 <> '') And ((RowN < Nr) Or (UiTabN > 0)) Then
    Begin
      Text(DX1 + 8, Yl + MinI(RowN, Nr) * RowH + 7, Fit(I2, 51), C_TEXT);
      I2 := '';
    End;
  End;
  { boutons }
  Y := DY2 - 26;
  Bx := DX1 + 8;
  For K := 0 To BtnN - 1 Do
  Begin
    W := MaxI(72, MLen(BtnT[K]) * 8 + 16);
    If BtnCmd[K] = 9999 Then
    Begin
      { place libre entre les boutons : la ligne d'information }
      Tw := (DX2 - 8 - W - Bx - 8) Div 8;
      If (I2 <> '') And (Tw >= 8) Then
        Text(Bx + 4, Y + 3, Fit(I2, Tw), C_TEXT);
      I2 := '';
      Bx := DX2 - 8 - W;
    End;
    PushButton(Bx, Y, Bx + W, Y + 20, BtnT[K], BtnOn[K], K = 0);
    AddHit(Bx, Y, Bx + W, Y + 20, 2000 + K);
    Bx := Bx + W + 8;
  End;
End;

{ ---- clavier et souris dans une boite ---- }

Procedure UiKey(Vk, Ch : LongInt);
Var K, C : LongInt;
Begin
  Case Vk Of
    VK_ESC :
      Begin
        CloseUi;
        Exit;
      End;
    VK_UP : If UiSel > 0 Then Dec(UiSel);
    VK_DOWN : If UiSel < RowN - 1 Then Inc(UiSel);
    VK_PAGEUP : UiSel := MaxI(0, UiSel - NRows);
    VK_PAGEDOWN : UiSel := MaxI(0, MinI(RowN - 1, UiSel + NRows));
    VK_HOME : UiSel := 0;
    VK_END : UiSel := MaxI(0, RowN - 1);
    VK_LEFT, VK_BACKTAB :
      If UiTabN > 0 Then
      Begin
        UiTab := (UiTab + UiTabN - 1) Mod UiTabN; UiSel := 0; UiTop := 0;
        BuildUi;
      End;
    VK_RIGHT, VK_TAB :
      If UiTabN > 0 Then
      Begin
        UiTab := (UiTab + 1) Mod UiTabN; UiSel := 0; UiTop := 0;
        BuildUi;
      End;
    VK_ENTER, VK_NEWLINE, VK_SPACE :
      Begin
        If (RowN > 0) And (UiSel < RowN) And (RowCmd[UiSel] <> 0) Then UiExec(-1)
        Else If BtnN > 0 Then
        Begin
          If BtnOn[0] Then UiExec(BtnCmd[0]) Else PlaySnd(SN_ERR);
        End;
        Exit;
      End;
  End;
  If Ch > 0 Then
  Begin
    C := Ord(UpCase(Chr(Ch)));
    For K := 0 To BtnN - 1 Do
      If (Pos('~', BtnT[K]) > 0) And (Pos('~', BtnT[K]) < Length(BtnT[K])) Then
        If Ord(UpCase(BtnT[K][Pos('~', BtnT[K]) + 1])) = C Then
        Begin
          If BtnOn[K] Then UiExec(BtnCmd[K]) Else PlaySnd(SN_ERR);
          Exit;
        End;
  End;
End;

{ clic dans la vue (X, Y : points de la vue, de haut en bas) ; vrai si traite }
Function UiClick(X, Y : LongInt) : Boolean;
Var K, C : LongInt;
Begin
  UiClick := True;
  For K := HitN - 1 DownTo 0 Do
    If (X >= HitX1[K]) And (X <= HitX2[K]) And (Y >= HitY1[K]) And (Y <= HitY2[K]) Then
    Begin
      C := HitCmd[K];
      If C = 9999 Then CloseUi
      Else If (C >= 3000) And (C < 3010) Then
      Begin
        UiTab := C - 3000; UiSel := 0; UiTop := 0;
        BuildUi;
      End
      Else If C = 4001 Then UiTop := MaxI(0, UiTop - 1)
      Else If C = 4002 Then UiTop := MinI(MaxI(0, RowN - NRows), UiTop + 1)
      Else If (C >= 2000) And (C < 2010) Then
      Begin
        If BtnOn[C - 2000] Then UiExec(BtnCmd[C - 2000]) Else PlaySnd(SN_ERR);
      End
      Else If (C >= 1000) And (C < 1100) Then
      Begin
        If UiSel = C - 1000 Then
        Begin
          If RowOn[UiSel] And (RowCmd[UiSel] <> 0) Then UiExec(RowCmd[UiSel]) Else PlaySnd(SN_ERR);
        End
        Else UiSel := C - 1000;
      End;
      Exit;
    End;
  If (X < DX1) Or (X > DX2) Or (Y < DY1) Or (Y > DY2) Then UiClick := False;
End;

{ ==================================================================== }
{ Panneau de droite et barre d'outils                                  }
{ ==================================================================== }

Var
  MiniOk : LongInt;

Procedure GroupBox(Y1, Y2 : LongInt; S : String);
Begin
  Bevel(3, Y1 + 7, PW - 4, Y2, C_DGRAY, C_WHITE);
  Bevel(4, Y1 + 8, PW - 5, Y2 - 1, C_WHITE, C_DGRAY);
  Rect(9, Y1, 9 + Length(S) * 8 + 5, Y1 + 15, C_GRAY);
  Text(11, Y1, S, C_TITLE);
End;

Procedure Gauge(X1, Y1, X2, Y2, V, M, C : LongInt);
Var W : LongInt;
Begin
  Rect(X1, Y1, X2, Y2, C_WHITE);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_DGRAY, C_WHITE);
  If M <= 0 Then Exit;
  W := (X2 - X1) * MinI(V, M) Div M;
  If W > 0 Then Rect(X1, Y1, X1 + W, Y2, C);
End;

Function TileColor(X, Z : LongInt) : LongInt;
Var K, O, C : LongInt;
Begin
  K := TI(X, Z);
  O := TOb[K];
  If TBl[K] <> 0 Then
  Begin
    C := BK[TBl[K] - 1];
    If (C >= B_MILL) And (C <= B_CANNERY) And (BBuilt[TBl[K] - 1] = 0) Then TileColor := M_DIRT * NSH + 2
    Else If C = B_BARN Then TileColor := M_RED * NSH + 3
    Else If C = B_KIOSK Then TileColor := C_GOLD
    Else TileColor := M_ROOF * NSH + 2;
    Exit;
  End;
  If TCrop[K] <> 0 Then
  Begin
    If TCp[K] >= 768000 Then TileColor := ItemMat[TCrop[K] - 1] * NSH + 4 Else TileColor := M_LEAF * NSH + 3;
    Exit;
  End;
  Case O Of
    O_TREE, O_PINE, O_BORDER : TileColor := M_FOLI * NSH + 1;
    O_BUSH : TileColor := M_FOLI * NSH + 3;
    O_ROCK, O_BIGROCK : TileColor := M_ROCK * NSH + 3;
    O_STUMP : TileColor := M_BARK * NSH + 3;
    O_FENCE, O_GATE : TileColor := M_WOOD * NSH + 2;
  Else
    Case TGr[K] Of
      G_GRASS : If Owned(X, Z) Then TileColor := M_GRASS * NSH + 4 Else TileColor := M_GRASS * NSH + 3;
      G_WILD : If Owned(X, Z) Then TileColor := M_WILD * NSH + 4 Else TileColor := M_WILD * NSH + 2;
      G_PATH : TileColor := M_DIRT * NSH + 4;
      G_SOIL : TileColor := M_SOIL * NSH + 3;
      G_WATER, G_DEEP : TileColor := M_WATER * NSH + 3;
      G_SAND : TileColor := M_SAND * NSH + 4;
      G_PLANK : TileColor := M_WOOD * NSH + 4;
      G_COBBLE : TileColor := M_ROCK * NSH + 4;
    Else
      TileColor := M_DIRT * NSH + 3;
    End;
  End;
End;

Procedure RenderPanel;
Var Y, X, Z, Mx, Mz, K, C, Px_, Pz_, W : LongInt; S : String;
Begin
  ToPanel;
  Rect(0, 0, PW - 1, PH - 1, C_GRAY);
  { argent }
  GroupBox(0, 46, 'Argent');
  PutIcon(IC_PIECE, 8, 11);
  TextB(46, 14, NStr(Money) + ' $', C_TEXT);
  If Loan > 0 Then Text(46, 29, 'Pr'#136't ' + NStr(Loan), C_RED)
  Else If FarmValue < 100000 Then Text(46, 29, 'Valeur ' + NStr(FarmValue) + ' $', C_GREENDK)
  Else Text(46, 29, 'Valeur ' + NStr(FarmValue Div 1000) + ' k$', C_GREENDK);
  { niveau }
  GroupBox(48, 92, 'Niveau ' + IStr(Level));
  PutIconS(IC_ETOILE, 10, 62);
  K := XPFor(Level + 1) - XPFor(Level);
  Gauge(32, 64, PW - 12, 74, XP - XPFor(Level), K, C_XP);
  Small(32, 80, IStr(XP - XPFor(Level)) + '/' + IStr(K), C_TEXT, -1);
  Text(80, 76, 'XP', C_DGRAY);
  { jour, heure, temps }
  GroupBox(94, 132, 'Jour ' + IStr(Day));
  Text(12, 110, Two(Hour) + ':' + Two(Minute), C_TEXT);
  If Weather = 1 Then
  Begin
    Disc(PW - 34, 116, 9, C_SMOKE); Disc(PW - 24, 114, 8, C_SMOKE);
    Line(PW - 38, 124, PW - 40, 129, C_WBAR); Line(PW - 30, 124, PW - 32, 129, C_WBAR);
    Text(60, 110, 'Pluie', C_TITLE);
  End
  Else If (Hour >= 20) Or (Hour < 6) Then
  Begin
    Disc(PW - 28, 116, 8, C_GOLD); Disc(PW - 24, 113, 7, C_GRAY);
    Text(60, 110, 'Nuit', C_TITLE);
  End
  Else
  Begin
    Disc(PW - 28, 116, 8, C_GOLD);
    Text(60, 110, 'Soleil', C_TITLE);
  End;
  { outil, graine, arrosoir, sac }
  GroupBox(134, 206, 'Outil');
  PutIconS(IC_AUTO + Tool, 10, 150);
  Text(30, 150, ToolName[Tool], C_TEXT);
  PutIconS(SeedSel, 10, 168);
  If SeedSel = I_POMME Then S := 'Pommier' Else S := ItemName[SeedSel];
  Text(30, 168, Fit(S, 10) + ' ' + IStr(Seeds[SeedSel]), C_TEXT);
  PutIconS(IC_ARROSOIR, 10, 186);
  Gauge(30, 188, 92, 198, Water, CanCap, C_WBAR);
  PutIconS(IC_SAC, 96, 186);
  Gauge(116, 188, PW - 12, 198, BagCount, BagCap, C_ORANGE);
  { carte des environs : 2 points par case }
  GroupBox(208, PH - 2, 'Carte');
  Mx := PX Div TS - 37; Mz := PZ Div TS - 25;
  Mx := Clamp(Mx, 0, MW - 75); Mz := Clamp(Mz, 0, MH - 50);
  For Z := 0 To 49 Do
    For X := 0 To 74 Do
    Begin
      C := TileColor(Mx + X, Mz + Z);
      Rect(9 + X * 2, 220 + Z * 2, 10 + X * 2, 221 + Z * 2, C);
    End;
  For K := 0 To MaxE - 1 Do
    If EOn[K] <> 0 Then
    Begin
      Px_ := EX[K] Div TS - Mx; Pz_ := EZ[K] Div TS - Mz;
      If (Px_ >= 0) And (Px_ < 75) And (Pz_ >= 0) And (Pz_ < 50) Then
      Begin
        Case EK[K] Of
          E_NPC : C := C_GOLD;
          E_CUST : C := C_WHITE;
        Else
          C := C_ORANGE;
        End;
        Rect(8 + Px_ * 2, 219 + Pz_ * 2, 10 + Px_ * 2, 221 + Pz_ * 2, C);
      End;
    End;
  Px_ := PX Div TS - Mx; Pz_ := PZ Div TS - Mz;
  Rect(7 + Px_ * 2, 218 + Pz_ * 2, 12 + Px_ * 2, 223 + Pz_ * 2, C_BLACK);
  Rect(8 + Px_ * 2, 219 + Pz_ * 2, 11 + Px_ * 2, 222 + Pz_ * 2, C_RED);
  W := 0;
  If W > 0 Then MiniOk := 1;
End;

{ barre d'outils : 7 outils, la graine choisie, le contenu du sac }
Procedure RenderBar;
Var K, X, N, C : LongInt; S : String;
Begin
  ToBar;
  Rect(0, 0, TBW - 1, TBH - 1, C_GRAY);
  Bevel(0, 0, TBW - 1, TBH - 1, C_WHITE, C_DGRAY);
  For K := 0 To NTOOL - 1 Do
  Begin
    X := 4 + K * 44;
    If K = Tool Then
    Begin
      Rect(X, 3, X + 40, 40, C_LGRAY);
      Bevel(X, 3, X + 40, 40, C_DGRAY, C_WHITE);
      Frame2(X + 1, 4, X + 39, 39, C_SEL);
    End
    Else Bevel(X, 3, X + 40, 40, C_WHITE, C_DGRAY);
    PutIcon(IC_AUTO + K, X + 4, 6);
    Small(X + 3, 5, IStr(K + 1), C_WHITE, C_BLACK);
  End;
  { graine choisie }
  X := 4 + NTOOL * 44 + 6;
  Bevel(X, 3, X + 92, 40, C_DGRAY, C_WHITE);
  Rect(X + 1, 4, X + 91, 39, C_LGRAY);
  Text(X + 4, 13, '<', C_TEXT); Text(X + 82, 13, '>', C_TEXT);
  If Seeds[SeedSel] > 0 Then PutIcon(SeedSel, X + 14, 6) Else PutIconG(SeedSel, X + 14, 6);
  Small(X + 14, 34, 'x' + IStr(Seeds[SeedSel]), C_WHITE, C_BLACK);
  If SeedSel = I_POMME Then S := 'Pomm.' Else S := Copy(ItemName[SeedSel], 1, 5);
  Text(X + 46, 13, S, C_TEXT);
  { sac }
  X := X + 100;
  Text(X, 3, 'Sac ' + IStr(BagCount) + '/' + IStr(BagCap), C_TEXT);
  N := 0;
  For K := 0 To NITEM - 1 Do
    If (Bag[K] > 0) And (N < 10) Then
    Begin
      PutIconS(K, X + N * 19, 22);
      Small(X + N * 19 + 15 - Length(IStr(Bag[K])) * 4, 34, IStr(Bag[K]), C_WHITE, C_BLACK);
      Inc(N);
    End;
  If N = 0 Then Text(X, 22, '(vide)', C_DIM);
  C := 0;
  If C > 0 Then BarDirty := 0;
End;

{ clic dans la barre d'outils }
Procedure BarClick(X, Y : LongInt);
Var K, Bx, N : LongInt;
Begin
  For K := 0 To NTOOL - 1 Do
    If (X >= 4 + K * 44) And (X <= 44 + K * 44) Then
    Begin
      Tool := K;
      BarDirty := 1; PanelDirty := 1;
      Exit;
    End;
  Bx := 4 + NTOOL * 44 + 6;
  If (X >= Bx) And (X <= Bx + 92) Then
  Begin
    If X < Bx + 46 Then N := -1 Else N := 1;
    For K := 1 To NCROP Do
    Begin
      SeedSel := (SeedSel + N + NCROP) Mod NCROP;
      If (CropLv[SeedSel] <= Level) Then Break;
    End;
    BarDirty := 1; PanelDirty := 1;
  End;
End;

{ ==================================================================== }
{ Nouvelle partie, enregistrement, demonstration                        }
{ ==================================================================== }

Procedure NewGame;
Var K : LongInt;
Begin
  If (GmId >= 0) And (Reported = 0) And (AutoAll = 0) And (TestMode = 0) And (FnGmEnd <> 0) Then
    Dummy := DllCall(FnGmEnd, GmId, FarmValue, 2, GameMs Div 1000);
  BuildMap;
  FillChar(ParOwn, SizeOf(ParOwn), 0);
  ParOwn[0] := 1;
  FillChar(Bag, SizeOf(Bag), 0); FillChar(Barn, SizeOf(Barn), 0); FillChar(Shelf, SizeOf(Shelf), 0);
  FillChar(Seeds, SizeOf(Seeds), 0);
  Seeds[I_BLE] := 6; Seeds[I_CAROTTE] := 6; Seeds[I_LAITUE] := 4;
  Money := 150; XP := 0; Level := 1; Day := 1; DayMs := 7 * 15000; Weather := 0; GameMs := 0; Tick := 0;
  BagLv := 1; AxeLv := 1; PickLv := 1; CanLv := 1; BootLv := 1; ShelfLv := 1;
  Water := CanCap; Tool := T_AUTO; SeedSel := I_BLE;
  Loan := 0; Savings := 0; Repute := 0;
  PX := 22 * TS + 128; PZ := 33 * TS + 128; PA := 512; PAn := 0; PMove := 0; PActT := 0; PActK := 0;
  InBoat := 0; FishSt := 0; FishT := 0; RowAn := 0;
  BoatX := 18 * TS + 128; BoatZ := 69 * TS + 128; BoatA := 512;
  WalkN := 0; WalkBld := -1;
  For K := 0 To 5 Do KeyT[K] := 0;
  FillChar(EOn, SizeOf(EOn), 0);
  NWork := 0; CustT := 150; NServed := 0; NAngry := 0;
  FillChar(FtOn, SizeOf(FtOn), 0); FillChar(FlOn, SizeOf(FlOn), 0);
  For K := 0 To NPCN - 1 Do
  Begin
    OrdOn[K] := 0; OrdWait[K] := 150 + K * 220;
  End;
  ObjIdx := 0; CWeed := 0; CRock := 0; CTree := 0; CPlow := 0; CSow := 0; CWaterN := 0; CHarv := 0; CSold := 0;
  CMade := 0; CDeliv := 0; CBoat := 0; CFish := 0; CParcel := 0; CHired := 0; CBuilt := 0; CSauce := 0;
  CFlour := 0; CUpgr := 0; CStump := 0;
  GameOver := 0; Medal := 0; Paused := 0;
  SpawnNpcs;
  CamFx := PX; CamFz := PZ; CamYaw := 0; CamYawT := 0; ZoomI := 2; CamDist := ZoomD[ZoomI];
  UiK := 0;
  Msg := ''; MsgT := 0;
  SetMsg('Bienvenue '#133' Clairvallon ! Arrachez les herbes de votre champ (Espace), puis labourez et semez.');
  Reported := 1; GmId := -1;
  If (TestMode = 0) And (AutoAll = 0) And (FnGmStart <> 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End;
  PanelDirty := 1; BarDirty := 1;
  PlaySnd(SN_START);
End;

Const
  SAVMAGIC = $4D524546;
  SAVVER = 3;

Var
  SavF : File;
  SavOk : Boolean;
  SV : Array[0..127] Of LongInt;

Var
  SavI : LongInt;
  SavW : Boolean;

Procedure SavBlock(A, N : LongInt; W : Boolean);
Var P : PByte;
Begin
  If Not SavOk Then Exit;
  P := Pointer(A);
  If W Then BlockWrite(SavF, P^, N) Else BlockRead(SavF, P^, N);
  If IOResult <> 0 Then SavOk := False;
End;

Procedure SXv(Var V : LongInt);
Begin
  If SavW Then SV[SavI] := V Else V := SV[SavI];
  Inc(SavI);
End;

{ les valeurs simples de la partie, dans SV (W : vers SV, sinon depuis SV) }
Procedure SavScalars(W : Boolean);
Begin
  SavI := 0; SavW := W;
  SXv(Money); SXv(XP); SXv(Level); SXv(Day); SXv(DayMs); SXv(Weather); SXv(Diff); SXv(GameMs); SXv(BagLv);
  SXv(AxeLv); SXv(PickLv); SXv(CanLv); SXv(BootLv); SXv(ShelfLv); SXv(Water); SXv(Tool); SXv(SeedSel); SXv(Loan);
  SXv(Savings); SXv(Repute); SXv(PX); SXv(PZ); SXv(PA); SXv(BoatX); SXv(BoatZ); SXv(BoatA); SXv(NWork);
  SXv(NServed); SXv(NAngry); SXv(ObjIdx); SXv(CWeed); SXv(CRock); SXv(CTree); SXv(CPlow); SXv(CSow); SXv(CWaterN);
  SXv(CHarv); SXv(CSold); SXv(CMade); SXv(CDeliv); SXv(CBoat); SXv(CFish); SXv(CParcel); SXv(CHired); SXv(CBuilt);
  SXv(CSauce); SXv(CFlour); SXv(CUpgr); SXv(CStump); SXv(GameOver); SXv(Medal); SXv(Tick);
End;

Function SaveFile(Fn : String) : Boolean;
Begin
  SavScalars(True);
  SV[120] := SAVMAGIC; SV[121] := SAVVER;
  Assign(SavF, Fn);
  Rewrite(SavF, 1);
  SavOk := IOResult = 0;
  If Not SavOk Then
  Begin
    SaveFile := False;
    Exit;
  End;
  SavBlock(LongInt(@SV), SizeOf(SV), True);
  SavBlock(LongInt(@TGr), SizeOf(TGr), True); SavBlock(LongInt(@TOb), SizeOf(TOb), True); SavBlock(LongInt(@TOv), SizeOf(TOv), True);
  SavBlock(LongInt(@TCrop), SizeOf(TCrop), True); SavBlock(LongInt(@TWet), SizeOf(TWet), True); SavBlock(LongInt(@TCp), SizeOf(TCp), True);
  SavBlock(LongInt(@ParOwn), SizeOf(ParOwn), True);
  SavBlock(LongInt(@BBuilt), SizeOf(BBuilt), True); SavBlock(LongInt(@BJobN), SizeOf(BJobN), True); SavBlock(LongInt(@BJobT), SizeOf(BJobT), True);
  SavBlock(LongInt(@BJob), SizeOf(BJob), True); SavBlock(LongInt(@BOutN), SizeOf(BOutN), True); SavBlock(LongInt(@BOut), SizeOf(BOut), True);
  SavBlock(LongInt(@Bag), SizeOf(Bag), True); SavBlock(LongInt(@Barn), SizeOf(Barn), True); SavBlock(LongInt(@Shelf), SizeOf(Shelf), True);
  SavBlock(LongInt(@Seeds), SizeOf(Seeds), True);
  SavBlock(LongInt(@EOn), SizeOf(EOn), True); SavBlock(LongInt(@EK), SizeOf(EK), True); SavBlock(LongInt(@ENpc), SizeOf(ENpc), True);
  SavBlock(LongInt(@EX), SizeOf(EX), True); SavBlock(LongInt(@EZ), SizeOf(EZ), True); SavBlock(LongInt(@EA), SizeOf(EA), True);
  SavBlock(LongInt(@ELook), SizeOf(ELook), True); SavBlock(LongInt(@ERole), SizeOf(ERole), True); SavBlock(LongInt(@ECarry), SizeOf(ECarry), True);
  SavBlock(LongInt(@ECq), SizeOf(ECq), True);
  SavBlock(LongInt(@OrdOn), SizeOf(OrdOn), True); SavBlock(LongInt(@OrdIt1), SizeOf(OrdIt1), True); SavBlock(LongInt(@OrdQ1), SizeOf(OrdQ1), True);
  SavBlock(LongInt(@OrdIt2), SizeOf(OrdIt2), True); SavBlock(LongInt(@OrdQ2), SizeOf(OrdQ2), True);
  SavBlock(LongInt(@OrdMoney), SizeOf(OrdMoney), True); SavBlock(LongInt(@OrdXP), SizeOf(OrdXP), True);
  SavBlock(LongInt(@OrdWait), SizeOf(OrdWait), True);
  SavBlock(LongInt(@SV), 16, True);
  Close(SavF);
  If IOResult <> 0 Then SavOk := False;
  SaveFile := SavOk;
End;

Function LoadFile(Fn : String) : Boolean;
Var K : LongInt;
Begin
  LoadFile := False;
  Assign(SavF, Fn);
  Reset(SavF, 1);
  If IOResult <> 0 Then Exit;
  SavOk := True;
  SavBlock(LongInt(@SV), SizeOf(SV), False);
  If (Not SavOk) Or (SV[120] <> SAVMAGIC) Or (SV[121] <> SAVVER) Then
  Begin
    Close(SavF);
    K := IOResult;
    Exit;
  End;
  BuildMap;
  SavBlock(LongInt(@TGr), SizeOf(TGr), False); SavBlock(LongInt(@TOb), SizeOf(TOb), False); SavBlock(LongInt(@TOv), SizeOf(TOv), False);
  SavBlock(LongInt(@TCrop), SizeOf(TCrop), False); SavBlock(LongInt(@TWet), SizeOf(TWet), False); SavBlock(LongInt(@TCp), SizeOf(TCp), False);
  SavBlock(LongInt(@ParOwn), SizeOf(ParOwn), False);
  SavBlock(LongInt(@BBuilt), SizeOf(BBuilt), False); SavBlock(LongInt(@BJobN), SizeOf(BJobN), False);
  SavBlock(LongInt(@BJobT), SizeOf(BJobT), False);
  SavBlock(LongInt(@BJob), SizeOf(BJob), False); SavBlock(LongInt(@BOutN), SizeOf(BOutN), False); SavBlock(LongInt(@BOut), SizeOf(BOut), False);
  SavBlock(LongInt(@Bag), SizeOf(Bag), False); SavBlock(LongInt(@Barn), SizeOf(Barn), False); SavBlock(LongInt(@Shelf), SizeOf(Shelf), False);
  SavBlock(LongInt(@Seeds), SizeOf(Seeds), False);
  SavBlock(LongInt(@EOn), SizeOf(EOn), False); SavBlock(LongInt(@EK), SizeOf(EK), False); SavBlock(LongInt(@ENpc), SizeOf(ENpc), False);
  SavBlock(LongInt(@EX), SizeOf(EX), False); SavBlock(LongInt(@EZ), SizeOf(EZ), False); SavBlock(LongInt(@EA), SizeOf(EA), False);
  SavBlock(LongInt(@ELook), SizeOf(ELook), False); SavBlock(LongInt(@ERole), SizeOf(ERole), False);
  SavBlock(LongInt(@ECarry), SizeOf(ECarry), False);
  SavBlock(LongInt(@ECq), SizeOf(ECq), False);
  SavBlock(LongInt(@OrdOn), SizeOf(OrdOn), False); SavBlock(LongInt(@OrdIt1), SizeOf(OrdIt1), False);
  SavBlock(LongInt(@OrdQ1), SizeOf(OrdQ1), False);
  SavBlock(LongInt(@OrdIt2), SizeOf(OrdIt2), False); SavBlock(LongInt(@OrdQ2), SizeOf(OrdQ2), False);
  SavBlock(LongInt(@OrdMoney), SizeOf(OrdMoney), False); SavBlock(LongInt(@OrdXP), SizeOf(OrdXP), False);
  SavBlock(LongInt(@OrdWait), SizeOf(OrdWait), False);
  Close(SavF);
  K := IOResult;
  If Not SavOk Then Exit;
  SavScalars(False);
  { personnages : les clients repartent, les ouvriers reprennent leur travail }
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] <> 0) And (EK[K] = E_CUST) Then EOn[K] := 0;
    ESt[K] := 0; ET[K] := 0; EPp[K] := -1; EPl[K] := 0; EMov[K] := 0; ESlot[K] := -1; EBub[K] := 0; EAn[K] := 0;
  End;
  FillChar(TFl, SizeOf(TFl), 0);
  FillChar(FtOn, SizeOf(FtOn), 0); FillChar(FlOn, SizeOf(FlOn), 0);
  InBoat := 0; FishSt := 0; WalkN := 0; WalkBld := -1; PActT := 0;
  CamFx := PX; CamFz := PZ;
  PanelDirty := 1; BarDirty := 1;
  LoadFile := True;
End;

Procedure SaveGame;
Begin
  If SaveFile('FERME.SAV') Then
  Begin
    SetMsg('Partie enregistr'#130'e dans FERME.SAV (jour ' + IStr(Day) + ').');
    PlaySnd(SN_DONE);
  End
  Else
  Begin
    SetMsg('Impossible d''enregistrer FERME.SAV dans le r'#130'pertoire courant.');
    PlaySnd(SN_ERR);
  End;
End;

Procedure LoadGame;
Begin
  If LoadFile('FERME.SAV') Then
  Begin
    UiK := 0;
    SetMsg('Partie charg'#130'e : jour ' + IStr(Day) + ', ' + NStr(Money) + ' $.');
    PlaySnd(SN_DONE);
  End
  Else
  Begin
    SetMsg('Pas de partie enregistr'#130'e (FERME.SAV) ou fichier illisible.');
    PlaySnd(SN_ERR);
  End;
End;

{ ---- la demonstration (/AUTO) : le fermier se debrouille seul ---- }

Var
  AutoT, AutoFail : LongInt;

{ case la plus proche (dans les parcelles achetees) qui convient a Kind :
  0 recolte, 1 arrosage, 2 semis, 3 defrichage, 4 labour }
Function AutoFind(Kind : LongInt; Var Tx, Tz : LongInt) : Boolean;
Var X, Z, K, D, Bd, Px_, Pz_, NSoil : LongInt; Ok : Boolean;
Begin
  Bd := 999999; Px_ := PX Div TS; Pz_ := PZ Div TS;
  NSoil := 0;
  If Kind = 4 Then
    For K := 0 To MN - 1 Do
      If (TGr[K] = G_SOIL) Then Inc(NSoil);
  For Z := 36 To 66 Do
    For X := 18 To 62 Do
    Begin
      If Not Owned(X, Z) Then Continue;
      K := TI(X, Z);
      Case Kind Of
        0 : Ok := CropRipe(K);
        1 : Ok := (TCrop[K] <> 0) And (TWet[K] = 0) And Not CropRipe(K);
        2 : Ok := (TGr[K] = G_SOIL) And (TCrop[K] = 0) And (TOb[K] = O_NONE);
        3 : Ok := (TOb[K] = O_WEED) Or (TOb[K] = O_ROCK) Or (TOb[K] = O_STUMP) Or (TOb[K] = O_BUSH);
      Else
        Ok := ((TGr[K] = G_GRASS) Or (TGr[K] = G_WILD)) And (TOb[K] = O_NONE) And (NSoil < 10 + Level * 6) And
              (TPar[K] < 12);
      End;
      If Not Ok Then Continue;
      D := AbsI(X - Px_) + AbsI(Z - Pz_);
      If Kind >= 3 Then D := D + AbsI(Z - 38) * 2;
      If D < Bd Then
      Begin
        Bd := D; Tx := X; Tz := Z;
      End;
    End;
  AutoFind := Bd < 999999;
End;

Function AnySeed : Boolean;
Var K : LongInt;
Begin
  AnySeed := False;
  For K := 0 To NCROP - 2 Do
    If (Seeds[K] > 0) And (CropLv[K] <= Level) Then AnySeed := True;
End;

Procedure AutoGo(B : LongInt);
Begin
  WalkTo(BDoorX[B], BDoorZ[B], 0);
  If WalkN > 0 Then
  Begin
    WalkBld := B;
    WalkTx := BX[B] + BW[B] Div 2; WalkTz := BZ[B] + BH[B] Div 2;
  End;
End;

{ que faire dans la boite ouverte }
Procedure AutoUi;
Var K, N, B : LongInt;
Begin
  Case UiK Of
    U_KIOSK : UiExec(790);
    U_BARN : UiExec(690);
    U_SHOP :
      Begin
        { graines : les meilleures cultures debloquees }
        For K := NCROP - 2 DownTo 0 Do
          If (CropLv[K] <= Level) And (Money > 40) Then
          Begin
            N := 0;
            While (N < 6) And (Money >= SeedPrice[K] + 30) Do
            Begin
              UiExec(100 + K);
              Inc(N);
            End;
          End;
        { une parcelle de champ en plus }
        For K := 1 To 11 Do
          If (ParOwn[K] = 0) And (ParLv[K] <= Level) And (Money > ParCost[K] + 150) Then UiExec(400 + K);
      End;
  End;
  B := 0;
  CloseUi;
  If B > 0 Then CloseUi;
End;

Procedure AutoStep;
Var Tx, Tz, B : LongInt;
Begin
  If UiK <> 0 Then
  Begin
    AutoUi;
    Exit;
  End;
  If (WalkN > 0) Or (PActT > 0) Then Exit;
  Inc(AutoT);
  If AutoT < 4 Then Exit;
  AutoT := 0;
  Tool := T_AUTO;
  If InBoat <> 0 Then
  Begin
    LeaveBoat;
    Exit;
  End;
  { sac plein : au kiosque (ou a la grange si l'etal est plein) }
  If BagCount >= BagCap - 1 Then
  Begin
    If ShelfCount < ShelfCap - 2 Then AutoGo(FindBld(B_KIOSK)) Else AutoGo(FindBld(B_BARN));
    Exit;
  End;
  If AutoFind(0, Tx, Tz) Then
  Begin
    WalkTo(Tx, Tz, 1);
    Exit;
  End;
  If AutoFind(1, Tx, Tz) Then
  Begin
    If Water > 0 Then WalkTo(Tx, Tz, 1) Else WalkTo(24, 33, 1);
    Exit;
  End;
  If AnySeed And AutoFind(2, Tx, Tz) Then
  Begin
    WalkTo(Tx, Tz, 1);
    Exit;
  End;
  If (BagCount > 0) And (Bag[I_BOIS] + Bag[I_PIERRE] < BagCount) And (ShelfCount < ShelfCap - 2) Then
  Begin
    AutoGo(FindBld(B_KIOSK));
    Exit;
  End;
  If (Not AnySeed) And (Money >= 30) Then
  Begin
    AutoGo(FindBld(B_SHOP));
    Exit;
  End;
  If AutoFind(3, Tx, Tz) Then
  Begin
    WalkTo(Tx, Tz, 1);
    Exit;
  End;
  If AutoFind(4, Tx, Tz) Then
  Begin
    WalkTo(Tx, Tz, 1);
    Exit;
  End;
  { rien a faire : remplir l'arrosoir ou aller au kiosque }
  If Water < CanCap Then WalkTo(24, 33, 1)
  Else If BagCount > 0 Then AutoGo(FindBld(B_KIOSK));
  B := 0;
  If B > 0 Then AutoFail := B;
End;

{ un pas du fermier : touches tenues, marche automatique }
Procedure PlayerStep;
Var Ix, Iz, Dx, Dz, K : LongInt;
Begin
  PMove := 0;
  For K := 0 To 5 Do
    If KeyT[K] > 0 Then Dec(KeyT[K]);
  Ix := 0; Iz := 0;
  If KeyT[0] > 0 Then Dec(Ix);
  If KeyT[1] > 0 Then Inc(Ix);
  If KeyT[2] > 0 Then Inc(Iz);
  If KeyT[3] > 0 Then Dec(Iz);
  If (Ix <> 0) Or (Iz <> 0) Then
  Begin
    WalkN := 0; WalkBld := -1;
    { relatif a la camera : haut = vers le fond de l'ecran }
    Dx := Ix * ICos(CamYaw) + Iz * ISin(CamYaw);
    Dz := Ix * ISin(CamYaw) - Iz * ICos(CamYaw);
    MovePlayer(Dx Div 64, Dz Div 64);
  End
  Else WalkStep;
  If (PMove = 0) And (InBoat = 0) Then PAn := 0;
End;

{ ==================================================================== }
{ Fenetre de Presentation Manager                                       }
{ ==================================================================== }

Const
  CM_NEW = 101; CM_SAVE = 102; CM_LOAD = 103; CM_PAUSE = 104; CM_QUIT = 105;
  CM_SHOP = 201; CM_BANK = 202; CM_INV = 203; CM_OBJ = 204; CM_WORK = 205; CM_PARC = 206; CM_UPGR = 207;
  CM_BUILD = 208; CM_BARN = 209;
  CM_ROTL = 301; CM_ROTR = 302; CM_ZIN = 303; CM_ZOUT = 304; CM_CAM0 = 305; CM_DET0 = 306; CM_DET1 = 307;
  CM_DET2 = 308; CM_OUTL = 309; CM_NAMES = 310; CM_HIGH = 311; CM_LOW = 312;
  CM_SOUND = 401; CM_SPD0 = 402; CM_SPD1 = 403; CM_SPD2 = 404; CM_EASY = 405; CM_NORMAL = 406; CM_HARD = 407;
  CM_DEMO = 408;
  CM_PADUSE = 501; CM_PADVIB = 502; CM_PAD1 = 503; CM_PADINFO = 507;
  CM_RULES = 601; CM_KEYS = 602; CM_CROPS = 603; CM_ABOUT = 604;
  { PM n'envoie pas de relachement : une touche tenue se repete (typematique).
    Premier appui : 14 pas (couvre le delai de repetition, ~0,5 s) ;
    repetitions : 6 pas (couvrent l'intervalle entre deux repetitions). }
  KeyHold = 14; KeyRep = 6;

Var
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  NeedDraw, LastStat : LongInt;
  StatS : String;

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

Procedure BlitView(H : LongInt);
Begin
  BlitBuf(H, OX, OY, VW, VH, LongInt(@Fb), LongInt(@Bmi));
End;

Procedure BlitPanel(H : LongInt);
Begin
  BlitBuf(H, PX0, OY, PW, PH, LongInt(@Pb), LongInt(@BmiP));
End;

Procedure BlitBar(H : LongInt);
Begin
  BlitBuf(H, TBX, TBY, TBW, TBH, LongInt(@Tb), LongInt(@BmiT));
End;

Function StatusText : String;
Var S : String;
Begin
  If AutoAll <> 0 Then S := 'D'#130'monstration (une touche pour jouer)   '
  Else If Paused <> 0 Then S := 'Pause (P pour reprendre)   '
  Else S := '';
  S := S + 'Valeur de la ferme : ' + NStr(FarmValue) + ' $   Jour ' + IStr(Day);
  If Best > 0 Then S := S + '   Record : ' + NStr(Best) + ' $';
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

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + VW + 1, OY + VH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + VW, OY + VH, CLR_BLACK, CLR_PALEGRAY);
  Edge(PX0 - 2, OY - 2, PX0 + PW + 1, OY + PH + 1, CLR_DARKGRAY, CLR_WHITE);
  RenderView;
  RenderPanel;
  RenderBar;
  BlitView(Hps);
  BlitPanel(Hps);
  BlitBar(Hps);
  DrawStatus;
  PanelDirty := 0; BarDirty := 0;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure PadPoll; Forward;

Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt;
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
    For K := 0 To 5 Do KeyT[K] := 0;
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
  If (Paused <> 0) Or (UiK <> 0) Then Steps := 0;
  If (AutoAll <> 0) And (UiK <> 0) Then
  Begin
    AutoStep;
    NeedDraw := 1;
  End;
  For N := 1 To Steps Do
  Begin
    PlayerStep;
    GameStep;
    If AutoAll <> 0 Then AutoStep;
  End;
  If (Steps = 0) And (NeedDraw = 0) Then Exit;
  NeedDraw := 0;
  Inc(Frm);
  RenderView;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitView(Hps);
  If (PanelDirty <> 0) And ((Frm And 1) = 0) Then
  Begin
    RenderPanel;
    BlitPanel(Hps);
    PanelDirty := 0;
  End;
  If BarDirty <> 0 Then
  Begin
    RenderBar;
    BlitBar(Hps);
    BarDirty := 0;
  End;
  If (Frm And 7) = 0 Then
    If StatusText <> StatS Then DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

{ ---- menus ---- }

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
  If Frame = 0 Then Exit;
  SetMark(CM_EASY, Diff = 0); SetMark(CM_NORMAL, Diff = 1); SetMark(CM_HARD, Diff = 2);
  SetMark(CM_SPD0, SpeedOpt = 0); SetMark(CM_SPD1, SpeedOpt = 1); SetMark(CM_SPD2, SpeedOpt = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_DEMO, AutoAll <> 0); SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_DET0, DetailOpt = 0); SetMark(CM_DET1, DetailOpt = 1); SetMark(CM_DET2, DetailOpt = 2);
  SetMark(CM_OUTL, Outline <> 0); SetMark(CM_NAMES, ShowNames <> 0);
  SetMark(CM_HIGH, CamPitch >= 190); SetMark(CM_LOW, CamPitch < 190);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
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
Var Dis, K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1001, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + #9 + 'F2');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + #9 + 'F5');
  MItem(MIS_TEXT, 0, CM_LOAD, '~Charger' + #9 + 'F9');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Ferme');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SHOP, '~Boutique (graines)...' + #9 + 'B');
  MItem(MIS_TEXT, 0, CM_UPGR, '~Am'#130'liorer les outils...');
  MItem(MIS_TEXT, 0, CM_BUILD, '~Construire une usine...');
  MItem(MIS_TEXT, 0, CM_PARC, 'Acheter une ~parcelle...');
  MSep;
  MItem(MIS_TEXT, 0, CM_BANK, 'Ba~nque...');
  MItem(MIS_TEXT, 0, CM_WORK, '~Ouvriers...');
  MSep;
  MItem(MIS_TEXT, 0, CM_INV, '~Inventaire...' + #9 + 'I');
  MItem(MIS_TEXT, 0, CM_OBJ, 'Ob~jectifs...' + #9 + 'O');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1003, 'Affic~hage');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_ROTL, 'Tourner vers la ~gauche' + #9 + 'Pg.Pr'#130'c');
  MItem(MIS_TEXT, 0, CM_ROTR, 'Tourner vers la ~droite' + #9 + 'Pg.Suiv');
  MItem(MIS_TEXT, 0, CM_ZIN, '~Rapprocher' + #9 + '+');
  MItem(MIS_TEXT, 0, CM_ZOUT, '~'#144'loigner' + #9 + '-');
  MItem(MIS_TEXT, 0, CM_CAM0, '~Cam'#130'ra par d'#130'faut' + #9 + 'C');
  MSep;
  MItem(MIS_TEXT, 0, CM_HIGH, 'Vue ~plongeante');
  MItem(MIS_TEXT, 0, CM_LOW, 'Vue ~rasante');
  MSep;
  MItem(MIS_TEXT, 0, CM_DET2, 'D'#130'tails ~'#130'lev'#130's');
  MItem(MIS_TEXT, 0, CM_DET1, 'D'#130'tails ~normaux');
  MItem(MIS_TEXT, 0, CM_DET0, 'D'#130'tails ~bas (plus rapide)');
  MItem(MIS_TEXT, 0, CM_OUTL, 'C~ontours de dessin anim'#130);
  MItem(MIS_TEXT, 0, CM_NAMES, 'Noms des ~personnages');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1004, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MSep;
  MItem(MIS_TEXT, 0, CM_SPD0, 'Temps ~lent');
  MItem(MIS_TEXT, 0, CM_SPD1, 'Temps n~ormal');
  MItem(MIS_TEXT, 0, CM_SPD2, 'Temps ~rapide');
  MSep;
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, 0, CM_NORMAL, '~Normal');
  MItem(MIS_TEXT, 0, CM_HARD, '~Difficile');
  MSep;
  MItem(MIS_TEXT, 0, CM_DEMO, 'D'#130'mons~tration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1005, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MSep;
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, #144 + 'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1006, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MItem(MIS_TEXT, 0, CM_CROPS, '~Guide des cultures');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, #133' ~propos de Histoire de petite ferme');
  MenuClose;
  MenuClose;
End;

{ ---- aide ---- }

Procedure ShowRules;
Begin
  LClr;
  LAdd('Vous reprenez une petite ferme '#133' Clairvallon. Le but : en faire une belle exploitation ');
  LAdd('(valeur de 25 000 $) en suivant les objectifs affich'#130's en haut de la vue.'#13#10#13#10);
  LAdd('D'#130'frichez : arrachez les herbes, cassez les pierres, coupez les arbres (hache) et ');
  LAdd('arrachez les souches (pioche). Labourez (houe), semez les graines achet'#130'es '#133' la ');
  LAdd('graineterie, arrosez (un plant sec pousse quatre fois moins vite), puis r'#130'coltez.'#13#10#13#10);
  LAdd('Le sac a une contenance limit'#130'e : d'#130'posez la r'#130'colte '#133' la grange ou mettez-la ');
  LAdd(#133' l'''#130'tal du kiosque. Les clients font la queue, montrent ce qu''ils veulent et ');
  LAdd('paient (l'''#130'toile : client press'#130' qui paie 50 % de plus). Les usines (moulin, cuisine, ');
  LAdd('boulangerie...) transforment les r'#130'coltes en produits plus chers.'#13#10#13#10);
  LAdd('Les villageois passent commande (bulle dor'#130'e). La banque pr'#136'te (3 % par jour) et ');
  LAdd('r'#130'mun'#138're l'''#130'pargne (1 %). Des ouvriers peuvent r'#130'colter, arroser et porter. ');
  LAdd('Au niveau 3, la chaloupe du lac permet de p'#136'cher.');
  Dummy := LMsgBox('R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl'#138'ches, ZQSD ou WASD : marcher (ramer dans la chaloupe)'#13#10);
  LAdd('Espace : agir sur la case devant le fermier, parler, entrer'#13#10);
  LAdd('Tab : outil suivant ; 1 '#133' 7 : outil (main, hache, pioche, houe, graines, arrosoir, faucille)'#13#10);
  LAdd('G / H : graine suivante / pr'#130'c'#130'dente'#13#10);
  LAdd('Pg.Pr'#130'c / Pg.Suiv : tourner la cam'#130'ra ; + / - : zoom ; C : cam'#130'ra par d'#130'faut'#13#10);
  LAdd('I : inventaire ; O : objectifs ; B : boutique'#13#10);
  LAdd('P : pause ; F1 : r'#138'gles ; F2 : nouvelle partie ; F5 / F9 : enregistrer / charger'#13#10#13#10);
  LAdd('Souris : un clic sur une case y conduit le fermier, qui agit en arrivant ; un clic sur ');
  LAdd('un b'#131'timent ou un villageois l''ouvre ou lui parle. Clic droit : arr'#136'ter.'#13#10);
  LAdd('Dans une bo'#140'te : fl'#138'ches, Entr'#130'e, '#144'chap, Tab (onglets), lettre soulign'#130'e.'#13#10#13#10);
  LAdd('Manette : stick ou croix = marcher, A = agir, B = fermer, X = outil, Y = graine, ');
  LAdd('LB / RB = tourner, Menu = pause, Vue = inventaire.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

Procedure ShowCrops;
Var K : LongInt;
Begin
  LClr;
  LAdd('Culture : niveau, graine, pousse, prix de vente'#13#10#13#10);
  For K := 0 To NCROP - 1 Do
    LAdd(ItemName[K] + ' : niv. ' + IStr(CropLv[K]) + ', ' + IStr(SeedPrice[K]) + ' $, ' + IStr(GrowSec[K]) + ' s, ' +
         IStr(ItemPrice[K]) + ' $ x ' + IStr(CropYield[K]) + #13#10);
  LAdd(#13#10'Chaque plant passe par quatre '#130'tapes : pousse, feuillage, fleurs, fruits. Les pommiers ');
  LAdd('donnent des pommes plusieurs fois.');
  Dummy := LMsgBox('Guide des cultures', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Histoire de petite ferme'#13#10'pour OS2-Zero'#13#10#13#10);
  LAdd('Une ferme en 3D (moteur logiciel en Pascal, sans virgule flottante) : d'#130'frichage, ');
  LAdd('cultures, kiosque, usines, banque, ouvriers et p'#136'che sur le lac.'#13#10#13#10);
  LAdd('Sylvain Maltais'#13#10'www.gladir.com/os2-0');
  Dummy := LMsgBox(#133' propos de Histoire de petite ferme', MB_OK Or MB_INFORMATION);
End;

Procedure PadInfo;
Begin
  LClr;
  If PadOk = 0 Then LAdd('Aucune manette : GAMEPAD.DLL absente ou sans p'#130'riph'#130'rique.')
  Else If PadConn = 0 Then LAdd('Manette ' + IStr(PadIdx + 1) + ' : non branch'#130'e.')
  Else LAdd('Manette ' + IStr(PadIdx + 1) + ' : branch'#130'e.');
  Dummy := LMsgBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure ApplyDetail;
Begin
  If DetailOpt = 0 Then SetRes(2) Else SetRes(1);
End;

Procedure StopDemo;
Begin
  AutoAll := 0;
  SetMsg('D'#130'monstration termin'#130'e : '#133' vous de jouer !');
  If (GmId < 0) And (FnGmStart <> 0) And (TestMode = 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End;
  SetMarks;
End;

Procedure Command(C : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 5 Do KeyT[K] := 0;
  Case C Of
    CM_NEW :
      If (TestMode <> 0) Or (Ask('Commencer une nouvelle partie ? La partie en cours sera perdue si elle n''est pas ' +
         'enregistr'#130'e.', 'Nouvelle partie', MB_YESNO Or MB_QUERY) = MBID_YES) Then NewGame;
    CM_SAVE : SaveGame;
    CM_LOAD : LoadGame;
    CM_PAUSE : Paused := 1 - Paused;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_SHOP : OpenShop(0);
    CM_UPGR : OpenShop(1);
    CM_BUILD : OpenShop(2);
    CM_PARC : OpenShop(3);
    CM_BANK : OpenUi(U_BANK);
    CM_WORK : OpenUi(U_WORK);
    CM_INV : OpenUi(U_INV);
    CM_OBJ : OpenUi(U_OBJ);
    CM_ROTL : CamYawT := (CamYawT - 128) And 1023;
    CM_ROTR : CamYawT := (CamYawT + 128) And 1023;
    CM_ZIN : If ZoomI > 0 Then Dec(ZoomI);
    CM_ZOUT : If ZoomI < 4 Then Inc(ZoomI);
    CM_CAM0 :
      Begin
        CamYawT := 0; ZoomI := 2; CamPitch := 160;
      End;
    CM_HIGH : CamPitch := 200;
    CM_LOW : CamPitch := 160;
    CM_DET0, CM_DET1, CM_DET2 :
      Begin
        DetailOpt := C - CM_DET0;
        ApplyDetail;
      End;
    CM_OUTL : Outline := 1 - Outline;
    CM_NAMES : ShowNames := 1 - ShowNames;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_SPD0, CM_SPD1, CM_SPD2 : SpeedOpt := C - CM_SPD0;
    CM_EASY, CM_NORMAL, CM_HARD : Diff := C - CM_EASY;
    CM_DEMO :
      If AutoAll <> 0 Then StopDemo
      Else
      Begin
        AutoAll := 1;
        If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then
        Begin
          Dummy := DllCall(FnGmEnd, GmId, FarmValue, 2, GameMs Div 1000);
          Reported := 1; GmId := -1;
        End;
        SetMsg('D'#130'monstration : le fermier travaille seul.');
      End;
    CM_PADUSE : If PadOk <> 0 Then PadUse := 1 - PadUse;
    CM_PADVIB : PadVib := 1 - PadVib;
    CM_PAD1, CM_PAD1 + 1, CM_PAD1 + 2, CM_PAD1 + 3 :
      Begin
        PadIdx := C - CM_PAD1; PadConn := 0;
      End;
    CM_PADINFO : PadInfo;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_CROPS : ShowCrops;
    CM_ABOUT : ShowAbout;
  End;
  SetMarks;
  PanelDirty := 1; BarDirty := 1; NeedDraw := 1;
  LastMs := NowMs;
End;

{ ---- clavier ---- }

Procedure NextSeed(D : LongInt);
Var K : LongInt;
Begin
  For K := 1 To NCROP Do
  Begin
    SeedSel := (SeedSel + D + NCROP) Mod NCROP;
    If (CropLv[SeedSel] <= Level) And ((Seeds[SeedSel] > 0) Or (K = NCROP)) Then Break;
  End;
  BarDirty := 1; PanelDirty := 1;
  If SeedSel = I_POMME Then SetMsg('Graine : pommier (' + IStr(Seeds[SeedSel]) + ')')
  Else SetMsg('Graine : ' + ItemName[SeedSel] + ' (' + IStr(Seeds[SeedSel]) + ')');
  MsgT := 40;
End;

Procedure SetTool(T : LongInt);
Begin
  Tool := T;
  BarDirty := 1; PanelDirty := 1;
  SetMsg('Outil : ' + ToolName[T]);
  MsgT := 40;
End;

{ touche de direction : 0 gauche, 1 droite, 2 haut, 3 bas (scan : position physique) }
Function DirKey(Fl, Vk, Ch, Sc : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT : R := 0;
      VK_RIGHT : R := 1;
      VK_UP : R := 2;
      VK_DOWN : R := 3;
    End;
  If R < 0 Then
  Case Sc Of
    $1E, $4B : R := 0;   { A/Q, fleche gauche (aussi au relachement) }
    $20, $4D : R := 1;
    $11, $48 : R := 2;
    $1F, $50 : R := 3;
  End;
  If R < 0 Then
  If (Fl And KC_CHAR) <> 0 Then
    Case UpCase(Chr(Ch)) Of
      'Q', 'A' : R := 0;
      'D' : R := 1;
      'Z', 'W' : R := 2;
      'S' : R := 3;
    End;
  DirKey := R;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc, D : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2); Sc := (Mp1 Shr 24) And 255;
  D := DirKey(Fl, Vk, Ch, Sc);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    If D >= 0 Then KeyT[D] := 0;
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  NeedDraw := 1;
  If AutoAll <> 0 Then
    If ((Fl And KC_VIRTUALKEY) = 0) Or (Vk <> VK_F1) Then
    Begin
      StopDemo;
      If UiK <> 0 Then CloseUi;
      Exit;
    End;
  { boite ouverte : elle prend le clavier }
  If UiK <> 0 Then
  Begin
    If (Fl And KC_VIRTUALKEY) <> 0 Then UiKey(Vk, 0)
    Else If (Fl And KC_CHAR) <> 0 Then
    Begin
      If (Ch = 13) Then UiKey(VK_ENTER, 0)
      Else If Ch = 27 Then UiKey(VK_ESC, 0)
      Else If Ch = 32 Then UiKey(VK_SPACE, 0)
      Else UiKey(0, Ch);
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F5 : Begin Command(CM_SAVE); Exit; End;
      VK_F9 : Begin Command(CM_LOAD); Exit; End;
      VK_PAUSE, VK_ESC : Begin Command(CM_PAUSE); Exit; End;
      VK_PAGEUP : Begin Command(CM_ROTL); Exit; End;
      VK_PAGEDOWN : Begin Command(CM_ROTR); Exit; End;
      VK_TAB : Begin SetTool((Tool + 1) Mod NTOOL); Exit; End;
      VK_BACKTAB : Begin SetTool((Tool + NTOOL - 1) Mod NTOOL); Exit; End;
      VK_SPACE, VK_ENTER, VK_NEWLINE :
        Begin
          If Paused = 0 Then
          Begin
            WalkN := 0; WalkBld := -1;
            DoAction;
          End;
          Exit;
        End;
    End;
  End;
  If D >= 0 Then
  Begin
    If Paused <> 0 Then Exit;
    If KeyT[D] > 0 Then KeyT[D] := MaxI(KeyT[D], KeyRep) Else KeyT[D] := KeyHold;
    If D = 0 Then KeyT[1] := 0;
    If D = 1 Then KeyT[0] := 0;
    If D = 2 Then KeyT[3] := 0;
    If D = 3 Then KeyT[2] := 0;
    Exit;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' :
        If Paused = 0 Then
        Begin
          WalkN := 0; WalkBld := -1;
          DoAction;
        End;
      '1'..'7' : SetTool(Ch - Ord('1'));
      'G' : NextSeed(1);
      'H' : NextSeed(-1);
      'P' : Command(CM_PAUSE);
      'I' : Command(CM_INV);
      'O' : Command(CM_OBJ);
      'B' : Command(CM_SHOP);
      'C' : Command(CM_CAM0);
      '+', '=' : Command(CM_ZIN);
      '-', '_' : Command(CM_ZOUT);
      ',', '<' : Command(CM_ROTL);
      '.', '>' : Command(CM_ROTR);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ---- souris ---- }

{ case du sol la plus proche du point (X, Y) de la vue }
Function PickTile(X, Y : LongInt; Var Tx, Tz : LongInt) : Boolean;
Var K, C, Px_, Py_, D, Bd : LongInt;
Begin
  Bd := 999999;
  For K := 0 To NVis - 1 Do
  Begin
    C := VisT[K];
    If Not Project((C Mod MW) * TS + 128, 0, (C Div MW) * TS + 128, Px_, Py_) Then Continue;
    D := AbsI(Px_ * RS - X) + AbsI(Py_ * RS - Y);
    If D < Bd Then
    Begin
      Bd := D; Tx := C Mod MW; Tz := C Div MW;
    End;
  End;
  PickTile := Bd < 80;
End;

{ un personnage sous le pointeur ? }
Function PickEnt(X, Y : LongInt) : LongInt;
Var K, Px_, Py_, D, Bd : LongInt;
Begin
  PickEnt := -1; Bd := 22;
  For K := 0 To MaxE - 1 Do
  Begin
    If (EOn[K] = 0) Or (EK[K] = E_CUST) Then Continue;
    If Not Project(EX[K], 110, EZ[K], Px_, Py_) Then Continue;
    D := AbsI(Px_ * RS - X) + AbsI(Py_ * RS - Y) Div 2;
    If D < Bd Then
    Begin
      Bd := D; PickEnt := K;
    End;
  End;
End;

Procedure ViewClick(X, Y : LongInt);
Var Tx, Tz, E, B : LongInt;
Begin
  If UiK <> 0 Then
  Begin
    If Not UiClick(X, Y) Then CloseUi;
    Exit;
  End;
  If (Paused <> 0) Or (InBoat <> 0) Then Exit;
  E := PickEnt(X, Y);
  If E >= 0 Then
  Begin
    WalkTo(EX[E] Div TS, EZ[E] Div TS, 1);
    Exit;
  End;
  If Not PickTile(X, Y, Tx, Tz) Then Exit;
  B := BldAt(Tx, Tz);
  If B >= 0 Then
  Begin
    WalkTo(BDoorX[B], BDoorZ[B], 0);
    If WalkN > 0 Then
    Begin
      WalkBld := B;
      WalkTx := BX[B] + BW[B] Div 2; WalkTz := BZ[B] + BH[B] Div 2;
    End
    Else If (AbsI(PX Div TS - BDoorX[B]) + AbsI(PZ Div TS - BDoorZ[B]) <= 1) Then OpenBld(B);
    Exit;
  End;
  If (Tx = PX Div TS) And (Tz = PZ Div TS) Then Exit;
  WalkTo(Tx, Tz, 1);
End;

Procedure MouseDown(Mp1 : LongInt);
Var X, Y : LongInt;
Begin
  X := Lo16(Mp1); Y := CH - 1 - Hi16(Mp1);
  NeedDraw := 1;
  If AutoAll <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If (X >= OX) And (X < OX + VW) And (Y >= OY) And (Y < OY + VH) Then ViewClick(X - OX, Y - OY)
  Else If (X >= TBX) And (X < TBX + TBW) And (Y >= TBY) And (Y < TBY + TBH) Then BarClick(X - TBX, Y - TBY);
End;

{ ---- manette ---- }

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
    If Cn <> 0 Then SetMsg('Manette ' + IStr(PadIdx + 1) + ' branch'#130'e.')
    Else
    Begin
      SetMsg('Manette d'#130'branch'#130'e : pause.');
      If AutoAll = 0 Then Paused := 1;
    End;
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  If Nw <> 0 Then NeedDraw := 1;
  If AutoAll <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_B Or GB_MENU)) <> 0 Then StopDemo;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_PAUSE);
    Exit;
  End;
  If UiK <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then UiKey(VK_ENTER, 0);
    If (Nw And GB_B) <> 0 Then UiKey(VK_ESC, 0);
    If (Nw And (GB_UP Or GB_DOWN Or GB_LEFT Or GB_RIGHT Or GB_LB Or GB_RB)) <> 0 Then
    Begin
      If (Nw And GB_UP) <> 0 Then UiKey(VK_UP, 0);
      If (Nw And GB_DOWN) <> 0 Then UiKey(VK_DOWN, 0);
      If (Nw And (GB_LEFT Or GB_LB)) <> 0 Then UiKey(VK_LEFT, 0);
      If (Nw And (GB_RIGHT Or GB_RB)) <> 0 Then UiKey(VK_RIGHT, 0);
    End;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then Command(CM_PAUSE);
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then Command(CM_INV);
  If (Nw And GB_X) <> 0 Then SetTool((Tool + 1) Mod NTOOL);
  If (Nw And GB_Y) <> 0 Then NextSeed(1);
  If (Nw And GB_LB) <> 0 Then Command(CM_ROTL);
  If (Nw And GB_RB) <> 0 Then Command(CM_ROTR);
  If (Nw And GB_A) <> 0 Then
  Begin
    WalkN := 0;
    DoAction;
  End;
  If (Nw And GB_B) <> 0 Then WalkN := 0;
  X := GpSt[2]; Y := GpSt[3];
  If ((B And GB_LEFT) <> 0) Or (X < -GP_DZ) Then KeyT[0] := 3;
  If ((B And GB_RIGHT) <> 0) Or (X > GP_DZ) Then KeyT[1] := 3;
  If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Then KeyT[2] := 3;
  If ((B And GB_DOWN) <> 0) Or (Y < -GP_DZ) Then KeyT[3] := 3;
End;

Procedure CloseGame;
Begin
  If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then
  Begin
    Dummy := DllCall(FnGmEnd, GmId, FarmValue, 2, GameMs Div 1000);
    Reported := 1;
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
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseDown(Mp1);
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        WalkN := 0; WalkBld := -1;
        If UiK <> 0 Then CloseUi;
        NeedDraw := 1;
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

Procedure Steps(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    PlayerStep;
    GameStep;
    If AutoAll <> 0 Then AutoStep;
  End;
End;

{ une case libre de la parcelle de depart }
Procedure FreeTile(Var Tx, Tz : LongInt);
Var X, Z, K : LongInt;
Begin
  Tx := -1; Tz := -1;
  For Z := 39 To 45 Do
    For X := 20 To 27 Do
    Begin
      K := TI(X, Z);
      If (Tx < 0) And (TBl[K] = 0) And (TCrop[K] = 0) Then
      Begin
        Tx := X; Tz := Z;
      End;
    End;
End;

Procedure RunTests;
Var K, X, Z, N, M0, St, Seen, B, T0, T1, E, Ok, V0 : LongInt; S : String; Good : Boolean;
Begin
  TOk := 0; TBad := 0;
  Log('FERME /TEST : Histoire de petite ferme');
  InitSin; InitPal; MakeIcons;
  Seed := 4242;
  NewGame;
  { 1 le monde }
  Good := (NB >= 19) And (FindBld(B_KIOSK) >= 0) And (TGr[TI(16, 76)] = G_WATER) And (TGr[TI(18, 65)] = G_PLANK);
  Verdict(Good, 'carte 96 x 96 : ' + IStr(NB) + ' batiments, lac, ponton');
  N := 0;
  For K := 0 To MN - 1 Do
    If (TOb[K] = O_TREE) Or (TOb[K] = O_PINE) Then Inc(N);
  Verdict(N > 300, 'forets : ' + IStr(N) + ' arbres');
  { 2 herbes }
  FreeTile(X, Z);
  K := TI(X, Z);
  TOb[K] := O_WEED; TGr[K] := G_WILD;
  Good := ToolAct(T_AUTO, X, Z, True) And (TOb[K] = O_NONE) And (CWeed = 1);
  Verdict(Good, 'arracher les herbes (' + IStr(X) + ',' + IStr(Z) + ')');
  { 3 pierre }
  TOb[K] := O_ROCK; TOv[K] := 3; N := 0;
  While (TOb[K] = O_ROCK) And (N < 10) Do
  Begin
    Dummy := Ord(ToolAct(T_PIOCHE, X, Z, True)); Inc(N); PActT := 0;
  End;
  Verdict((TOb[K] = O_NONE) And (Bag[I_PIERRE] > 0), 'casser une pierre en ' + IStr(N) + ' coups (' +
          IStr(Bag[I_PIERRE]) + ' pierres)');
  { 4 arbre }
  TOb[K] := O_TREE; TOv[K] := 5; N := 0;
  While (TOb[K] = O_TREE) And (N < 10) Do
  Begin
    Dummy := Ord(ToolAct(T_HACHE, X, Z, True)); Inc(N);
  End;
  Verdict((TOb[K] = O_STUMP) And (Bag[I_BOIS] >= 3) And (FlOn[0] <> 0), 'abattre un arbre en ' + IStr(N) +
          ' coups : souche, ' + IStr(Bag[I_BOIS]) + ' bois, chute anim'#130'e');
  N := 0;
  While (TOb[K] = O_STUMP) And (N < 10) Do
  Begin
    Dummy := Ord(ToolAct(T_PIOCHE, X, Z, True)); Inc(N);
  End;
  Verdict(TOb[K] = O_NONE, 'arracher la souche (' + IStr(N) + ' coups)');
  { 5 labour, semis, arrosage }
  Good := ToolAct(T_HOUE, X, Z, True) And (TGr[K] = G_SOIL);
  Verdict(Good, 'labourer');
  N := Seeds[I_BLE]; SeedSel := I_BLE;
  Good := ToolAct(T_GRAINE, X, Z, True) And (TCrop[K] = I_BLE + 1) And (Seeds[I_BLE] = N - 1);
  Verdict(Good, 'semer du bl'#130);
  N := Water;
  Good := ToolAct(T_ARROSOIR, X, Z, True) And (TWet[K] = 1) And (Water = N - 1);
  Verdict(Good, 'arroser');
  { 6 croissance : quatre etapes }
  Seen := 1; St := 0; N := 0; Weather := 0;
  While (Not CropRipe(K)) And (N < 20000) Do
  Begin
    GameStep; Inc(N);
    If TWet[K] = 0 Then TWet[K] := 1;
    If CropStage(K) <> St Then
    Begin
      St := CropStage(K); Seen := Seen Or (1 Shl St);
    End;
  End;
  Verdict(CropRipe(K) And (Seen = 15), 'croissance : 4 '#130'tapes en ' + IStr(N * STEPMS Div 1000) + ' s de jeu');
  { 7 recolte }
  N := Bag[I_BLE];
  Good := ToolAct(T_FAUCILLE, X, Z, True) And (Bag[I_BLE] = N + CropYield[I_BLE]) And (TCrop[K] = 0);
  Verdict(Good, 'r'#130'colter (' + IStr(Bag[I_BLE]) + ' bl'#130')');
  { 8 grange }
  OpenUi(U_BARN); UiExec(690); CloseUi;
  Verdict((Barn[I_BLE] > 0) And (BagCount = 0), 'd'#130'poser '#133' la grange');
  { 9 kiosque : clients, file, vente }
  Shelf[I_TOMATE] := 12; Shelf[I_CAROTTE] := 12; Level := 2;
  M0 := Money; DayMs := 9 * 15000; N := 0; Seen := 0;
  While (NServed < 3) And (N < 12000) Do
  Begin
    GameStep; Inc(N);
    For E := 0 To MaxE - 1 Do
      If (EOn[E] <> 0) And (EK[E] = E_CUST) And (ESt[E] = 1) Then Seen := 1;
  End;
  Verdict((NServed >= 3) And (Money > M0) And (Seen = 1), 'kiosque : ' + IStr(NServed) + ' clients servis, +' +
          IStr(Money - M0) + ' $');
  { 10 usine : construire le moulin, farine }
  Money := Money + 2000; Bag[I_BOIS] := 20; Bag[I_PIERRE] := 10;
  UiB := FindBld(B_MILL); UiK := U_FACT; UiExec(800); UiK := 0;
  Verdict(BBuilt[UiB] <> 0, 'construire le moulin');
  FillChar(Bag, SizeOf(Bag), 0);
  Bag[I_BLE] := 6;
  Good := StartJob(UiB, 0) And StartJob(UiB, 0);
  N := 0;
  While (BOutN[UiB] < 2) And (N < 3000) Do
  Begin
    GameStep; Inc(N);
  End;
  B := UiB;
  UiK := U_FACT; UiExec(899); UiK := 0;
  Verdict(Good And (Bag[I_FARINE] = 2) And (BOutN[B] = 0), 'moudre 2 sacs de farine en ' + IStr(N * STEPMS Div 1000) + ' s');
  { 11 banque }
  M0 := Money;
  UiExec(502);
  Good := (Loan = 500) And (Money = M0 + 500);
  NewDay;
  Good := Good And (Loan = 515);
  UiExec(504);
  Good := Good And (Loan = 0);
  UiExec(505); NewDay;
  Verdict(Good And (Savings = 101), 'banque : pr'#136't, int'#130'r'#136'ts, remboursement, '#130'pargne');
  { 12 parcelle }
  Level := 3; Money := Money + 5000;
  UiExec(402);
  Verdict(ParOwn[2] <> 0, 'acheter une parcelle (' + ParName(2) + ')');
  { 13 chaloupe et peche }
  PX := 18 * TS + 128; PZ := 66 * TS + 128; PA := 512;
  FillChar(Bag, SizeOf(Bag), 0);
  BoardBoat;
  X := PX; Z := PZ;
  For N := 1 To 20 Do MovePlayer(0, 100);
  Good := (InBoat = 1) And (PZ > Z) And Sailable(PX Div TS, PZ Div TS);
  For N := 1 To 200 Do MovePlayer(-100, 0);
  Good := Good And Sailable(PX Div TS, PZ Div TS);
  Verdict(Good, 'chaloupe : on rame sur l''eau seulement');
  DoAction;
  Good := FishSt = 1;
  FishT := 1; GameStep;
  Good := Good And (FishSt = 2);
  N := Bag[I_POISSON];
  DoAction;
  Verdict(Good And (Bag[I_POISSON] = N + 1), 'p'#136'cher un poisson');
  LeaveBoat;
  Verdict((InBoat = 0) And (TGr[TI(PX Div TS, PZ Div TS)] = G_PLANK), 'retour au ponton');
  { 14 ouvrier }
  Money := Money + 500;
  Good := HireWorker(W_HARV);
  For K := 0 To 2 Do
  Begin
    X := 20 + K; Z := 46;
    TGr[TI(X, Z)] := G_SOIL; TOb[TI(X, Z)] := O_NONE; TCrop[TI(X, Z)] := I_CAROTTE + 1; TCp[TI(X, Z)] := 768000;
  End;
  ParOwn[4] := 1;
  N := 0; V0 := Barn[I_CAROTTE];
  While (Barn[I_CAROTTE] <= V0) And (N < 6000) Do
  Begin
    GameStep; Inc(N);
  End;
  Verdict(Good And (Barn[I_CAROTTE] > V0), 'ouvrier : r'#130'colte et porte '#133' la grange (' + IStr(Barn[I_CAROTTE] - V0) +
          ' carottes, ' + IStr(N * STEPMS Div 1000) + ' s)');
  { 15 commande d'un villageois }
  OrdOn[2] := 1; OrdIt1[2] := I_CAROTTE; OrdQ1[2] := 2; OrdIt2[2] := -1; OrdQ2[2] := 0; OrdMoney[2] := 77;
  OrdXP[2] := 5; Barn[I_CAROTTE] := Barn[I_CAROTTE] + 2;
  M0 := Money; UiN := 2;
  UiExec(900);
  Verdict((OrdOn[2] = 0) And (Money = M0 + 77) And (CDeliv = 1), 'livrer la commande de Rosa');
  { 16 niveaux, objectifs }
  N := Level;
  AddXP(3000);
  Verdict(Level > N, 'monter de niveau (' + IStr(N) + ' -> ' + IStr(Level) + ')');
  ObjIdx := 0; CWeed := 5; CRock := 2; CPlow := 4; CSow := 4; CWaterN := 4; CHarv := 2; M0 := Money;
  CheckObjectives;
  Verdict((ObjIdx = 5) And (Money > M0), 'objectifs : 5 atteints, r'#130'compense +' + IStr(Money - M0) + ' $, suivant : ' +
          ObjText[ObjIdx]);
  { 17 chemins }
  N := FindPath(22, 33, 53, 34, 0, WalkPath);
  Verdict(N > 30, 'chemin de la maison au kiosque : ' + IStr(N) + ' cases');
  PX := 22 * TS + 128; PZ := 33 * TS + 128; InBoat := 0;
  WalkTo(53, 34, 0);
  N := 0;
  While (WalkN > 0) And (N < 2000) Do
  Begin
    PlayerStep; Inc(N);
  End;
  Verdict((PX Div TS = 53) And (PZ Div TS = 34), 'marche automatique jusqu''au kiosque (' + IStr(N) + ' pas)');
  { 18 sommeil }
  DayMs := 20 * 15000; N := Day;
  Sleep;
  Verdict((Day = N + 1) And (Hour = 6), 'dormir jusqu''au matin');
  { 19 enregistrer, charger }
  M0 := Money; K := TI(30, 50); V0 := TGr[K];
  Good := SaveFile('FERME.SAV');
  Money := 1; TGr[K] := G_WATER;
  Good := Good And LoadFile('FERME.SAV');
  Verdict(Good And (Money = M0) And (TGr[K] = V0) And (BBuilt[FindBld(B_MILL)] <> 0), 'enregistrer puis charger FERME.SAV');
  { 20 dessin 3D }
  SetRes(1); Outline := 1; DetailOpt := 1;
  CamFx := PX; CamFz := PZ; CamPitch := 160; ZoomI := 2; CamDist := ZoomD[2];
  T0 := NowMs;
  Draw3D;
  T1 := NowMs;
  Verdict((NFaces > 300) And (NPix > 50000), 'rendu 3D : ' + IStr(NFaces) + ' faces, ' + IStr(NPix) + ' points, ' +
          IStr(T1 - T0) + ' ms');
  PX := 74 * TS; PZ := 40 * TS; CamFx := PX; CamFz := PZ; ZoomI := 4; CamDist := ZoomD[4];
  T0 := NowMs; Draw3D; T1 := NowMs;
  Verdict(NFaces > 300, 'rendu du village (zoom large) : ' + IStr(NFaces) + ' faces, ' + IStr(T1 - T0) + ' ms');
  PX := 30 * TS; PZ := 18 * TS; CamFx := PX; CamFz := PZ;
  T0 := NowMs; Draw3D; T1 := NowMs;
  Verdict(NFaces > 300, 'rendu de la for'#136't : ' + IStr(NFaces) + ' faces, ' + IStr(T1 - T0) + ' ms');
  { 21 demonstration }
  Seed := 777;
  NewGame;
  AutoAll := 1;
  Steps(9000);
  AutoAll := 0;
  Verdict((CWeed + CRock + CPlow > 5) And (CSow > 3) And (CHarv > 0), 'd'#130'monstration (6 min) : ' + IStr(CWeed) +
          ' herbes, ' + IStr(CPlow) + ' labours, ' + IStr(CSow) + ' semis, ' + IStr(CHarv) + ' r'#130'coltes, ' + IStr(CSold) +
          ' ventes, ' + NStr(Money) + ' $');
  Verdict(FarmValue > 0, 'valeur de la ferme : ' + NStr(FarmValue) + ' $');
  Log('FERME /TEST : ' + IStr(TOk + TBad) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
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
  Flg, ScW, ScH, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; StatS := '';
  Tick := 0; Client := 0; Frame := 0; Frm := 0;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Modal := 0; Paused := 0; AutoAll := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; SpeedOpt := 1; Best := 0; Diff := 1;
  MdmFn := 0; FontH := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0;
  FnGmBest := 0; FnGmPlayer := 0; Reported := 1; MsgT := 0; PanelDirty := 1; BarDirty := 1; NeedDraw := 1;
  PadOk := 0; GpMod := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
  DetailOpt := 1; Outline := 1; ShowNames := 0; CamPitch := 160; UiK := 0; BfsGen := 0; AutoT := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  SetRes(1);
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  InitSin;
  GmLoad;
  Best := GmBest;
  PadUse := 1;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  MakeSounds;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  MakeIcons;
  NewGame;
  Dummy := WinRegisterClass(Hab, Z('FERME'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('FERME'), Z2('Histoire de petite ferme'), 0, 0, 0,
                              LongInt(@Client));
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
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall(FnClose, 0, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
