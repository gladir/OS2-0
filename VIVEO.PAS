{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: VIVEO - simulateur de vie original : les Viveos vivent dans
                leur maison, travaillent, se font des amis et le joueur
                construit et amenage leur quartier (Presentation Manager
                d'OS2-Zero).
}

{ Viveo
  -----

  Viveo est un simulateur de vie original. Le joueur cree des personnages,
  les Viveos, les reunit en familles, leur choisit une maison dans le
  quartier, la construit et la meuble, puis les regarde vivre : ils ont
  faim, sommeil, envie de se divertir ou de bavarder, ils vont travailler
  en covoiturage, apprennent des competences, se lient d'amitie (ou se
  disputent) et paient leurs factures. Il n'y a pas de victoire : le jeu
  suit le cahier des regles de l'utilisateur (huit besoins, humeur,
  personnalite en cinq axes et 25 points, signes astrologiques,
  aspirations, competences, carrieres de dix echelons, relations de -100
  a +100, economie en Vivors (V$), construction sur une grille).

  Organisation du source (un seul fichier, en parties numerotees)
    Partie 1  : constantes de PM, types, outils (chaines, hasard)
    Partie 2  : appels systeme, COM1, memoire, GAMERS / GAMEPAD / MDM, sons
    Partie 3  : palette de 256 couleurs (rampes de 8 teintes), nuit
    Partie 4  : dessin 2D dans les images en memoire, police, OS/2
    Partie 5  : moteur isometrique (rotation de la camera, projection,
                tampon de profondeur, polygones textures, boites)
    Partie 6  : tables du jeu (besoins, personnalite, signes,
                aspirations, competences, carrieres, objets, actions,
                sols et revetements)
    Partie 7  : etat du quartier (terrains, maisons, familles, Viveos,
                relations, souvenirs)
    Partie 8  : le terrain : murs, pieces, beaute, acces, A*
    Partie 9  : le quartier livre avec le jeu (familles et maisons)
    Partie 10 : horloge, besoins, humeur, competences
    Partie 10b: aspirations : desirs, craintes, jauge, crise
    Partie 11 : les acteurs du terrain, la file d'actions, l'execution
    Partie 12 : intelligence artificielle (cycle de decision en six etapes)
    Partie 13 : travail, covoiturage, ecole, factures, facteur
    Partie 13c: cycle de la vie, amour, grossesse, genetique, ecole,
                carte chance, retraite, deces
    Partie 13d: phase 2b : services par telephone, evenements (incendie,
                pannes, fuite, cambriolage, maladie, prime, voisin,
                soucoupe, satellite), morts accidentelles, fantomes,
                factures impayees et huissier
    Partie 12 ter : sorties en ville (taxi, autobus de la ligne 7, metro)
    Partie 14 : dessin des objets
    Partie 15 : dessin des Viveos (squelette, poses, visages, portraits)
    Partie 16 : dessin de la maison, du terrain et du quartier
    Partie 17 : interface du mode Vie (panneau, onglets, file, bulles,
                menus d'actions)
    Partie 18 : modes Achat et Construction, vue de dessus
    Partie 19 : creation de Viveo et de famille
    Partie 20 : ecran titre, quartier, boites de dialogue
    Partie 21 : enregistrement (VIVEO.SAV) et reglages (VIVEO.INI)
    Partie 22 : minuterie, souris, clavier, menus, fenetre PM
    Partie 23 : essais (/TEST) sur COM1
    Programme principal

  Le monde
    Un terrain est une grille de 20 x 20 cases ; une case mesure 16 unites
    du monde. Les murs sont poses sur les aretes des cases (portes,
    fenetres, clotures), les sols et les papiers peints se choisissent par
    case et par face de mur. Les objets occupent une ou plusieurs cases,
    ont une orientation (quatre sens), une proprete, une usure et peuvent
    tomber en panne. Les pieces sont trouvees automatiquement (zones
    fermees par des murs) et nommees selon leurs objets.

  Le rendu
    Vue isometrique (losanges de 32 x 16 ou 48 x 24 points) avec quatre
    orientations de la camera. Tout est dessine par le programme dans une
    image de 256 couleurs : sols et murs textures, objets faits de boites
    et de cylindres ombres, Viveos articules (squelette dont les poses
    donnent la marche, s'asseoir, se coucher, manger, la douche, la
    discussion, la danse, la colere...). Un tampon de profondeur garde
    pour chaque point la distance a la camera : la maison est dessinee
    une fois dans une grande image de fond (refaite par morceaux quand un
    objet change) et les Viveos, dessines a chaque image, passent
    derriere les comptoirs et devant les murs sans tri. La nuit assombrit
    le dehors ; les pieces eclairees par une lampe restent claires.

  Le temps
    Horloge de 24 heures et semaine de 7 jours ; vitesse x1 : une minute
    virtuelle par seconde ; pause, x3, x10 (et plus vite en
    demonstration). Le temps est suspendu en modes Achat et Construction.

  L'intelligence des Viveos (Partie 12)
    Chaque Viveo suit le cycle de decision du cahier : mise a jour des
    besoins -> analyse de la situation -> recherche des actions possibles
    -> calcul des priorites (P = U + I + A - D - R : urgence, personnalite,
    aspiration, distance, risques) -> selection de la meilleure action ->
    deplacement et execution, puis on recommence. Les chemins sont
    trouves par A* (huit directions, portes, meubles contournes) ; les
    objets sont reserves (deux Viveos ne prennent pas la meme toilette).
    Aide -> Pensees du Viveo montre les actions classees et la decision.

  Le cycle de la vie (phase 2a)
    Chaque Viveo a quatre desirs et trois craintes tires de 40 desirs et
    18 craintes selon son aspiration, son age, sa personnalite et ses
    souvenirs ; un desir realise rapporte des points et remplit la jauge
    d'aspiration (Platine, Or, Vert, Rouge) ; douze heures au plus bas
    menent a une crise (abattement, puis on se reprend). Les ages : bebe
    3 jours, bambin 4, enfant 8, ado 15, adulte 29, aine 11 a 31 ; seule
    la famille jouee vieillit (option Vieillissement) ; l'anniversaire se
    fete avec un gateau (Souffler les bougies) ou a 20 h. Le bebe vit dans
    son berceau (nourrir, changer, bercer), le bambin apprend a marcher, a
    parler et le pot. Amour : attirance, amoureux, fiances (bague), maries
    sous l'arche, ancien conjoint, jalousie ; jamais entre parents proches
    ni avec un enfant. Grossesse de trois jours (carillon, ventre arrondi),
    naissance (jumeaux rares), genetique a deux alleles (yeux, cheveux,
    boucles ; dominance, trois chances sur quatre pour Bb x Bb), fenetre
    Heredite ; adoption au telephone. Arbre sur trois generations (liens
    deduits), souvenirs. Ecole : autobus jaune de 7 h a 7 h 30, retour
    vers 15 h, devoirs, bulletin le vendredi (A+ : bourse), travailleur
    social apres deux jours de negligence. Travail : uniformes, carte
    chance, retrogradation, renvoi, retraite et pension. Deces de
    vieillesse : fondu, deuil, tombe ou urne. Sauvegarde VIV2 (les
    parties VIV1 se relisent).

  Le quartier vivant (phase 2b)
    Personnages de service, appeles par le telephone (Appeler...) :
    livreur de pizza, femme de menage et jardinier (abonnements),
    reparateur, gardienne, pompiers, police ; d'autres viennent seuls :
    cambrioleur la nuit, huissier, Faucheuse (une grande robe sombre,
    tout public). Evenements : incendie (cuisine ratee ou objet
    inflammable pres de la cuisiniere : flammes animees, panique,
    detecteur de fumee qui appelle les pompiers, extincteur, objets
    brules a remplacer ; le feu ne traverse pas les murs ; sans
    refrigerateur, la famille affamee commande une pizza), panne de
    television, fuite d'eau (reparer :
    Mecanique et risque d'electrocution, ou le reparateur), cambriolage
    nocturne (l'alarme appelle la police, arrestation), maladie (hygiene ;
    repos ou hopital), prime, renvoi, visite d'un voisin, enlevement par
    une soucoupe (telescope la nuit ; retour le lendemain avec un
    souvenir), chute d'un satellite (tres rare). Chaque evenement laisse
    un souvenir et change desirs et craintes. Morts : faim, incendie,
    noyade (piscine sans echelle), electrocution, maladie, peur (rare),
    satellite (tres rare) ; fondu, Faucheuse, message sobre, jamais de
    corps ; les proches pleurent, l'arbre garde le defunt, tombe ou urne.
    La nuit, un fantome translucide de la couleur de sa mort peut
    revenir pres de sa tombe et effrayer ; Se recueillir l'apaise.
    Option Morts accidentelles (VIVEO.INI, non par defaut : la faim, le
    feu... restent alors sans issue fatale). Factures impayees : rappel au
    bout de trois jours, huissier au bout de sept (saisie d'objets
    jusqu'a couvrir la dette).
    Etage : un etage au-dessus du rez-de-chaussee, escalier droit pose en
    Construction (un par terrain), A* d'un etage a l'autre (les Viveos
    prennent l'escalier) ; Affichage -> Etage superieur (touche Origine)
    et Etage inferieur (touche Fin) ; au rez-de-chaussee l'etage est
    cache ; au quartier, le toit a deux pans repose sur l'etage (il
    disparait quand on regarde l'interieur). La maison Tremblay-Nguyen a
    un etage (deux chambres et une salle de bain).
    Terrains communautaires : cafe, parc, chapelle, hopital, musee,
    ecole, meubles et actions propres ; les familles non jouees y
    viennent. Sortie (Viveo -> Sortir en ville) en taxi, en autobus de la
    ligne 7 "Centre-ville" (abribus, quelques V$) ou en metro (bouche au
    logo M blanc dans un carre bleu) ; le temps continue pendant la
    sortie ; on rentre par Viveo -> Rentrer a la maison (ou l'arret).
    Depuis le quartier, Visiter mene la famille choisie sur un terrain
    communautaire. Sauvegarde VIV3 (VIV1 et VIV2 se relisent).

  Parametres
    /SEED:n    graine du hasard
    /NOSOUND   sans son
    /AUTO      demonstration : la famille Lavoie vit seule, acceleree
    /TEST      essais des regles sur COM1, puis fin
    /TEST2B    seulement les essais de la phase 2b
    /VIE       commence directement en mode Vie (famille Lavoie)
    /EVENEMENTS  demonstration : les evenements rares arrivent a coup
               sur (incendie en cuisinant, cambriolage la nuit, pannes...)
    /ECRAN:n   ouvre un ecran pour les essais et les captures (1 achat,
               2 construction, 3 creation, 4 quartier, 5 vue de dessus,
               6 finances, 7 pensees, 8 budget, 9 competences, 10 fiche,
               11 a 13 etapes de la creation, 14 relations, 15 arbre,
               16 photo d'une famille de quatre : homme, femme, enfant, aine ;
               phase 2a : 17 aspiration, 18 mariage, 19 berceau, 20
               anniversaire, 21 arbre de Lea, 22 souvenirs, 23 autobus,
               24 bulletin, 25 uniformes, 26 tombe, 27 heredite, 28 nuit,
               29 essayer d'avoir un bebe ;
               phase 2b : 30 incendie et pompiers, 31 etage, 32 escalier,
               33 cambriolage et police, 34 fantome, 35 soucoupe, 36
               satellite, 37 huissier, 38 cafe, 39 autobus de la ligne 7,
               40 Faucheuse, 41 quartier, 42 hopital, 43 musee, 44 outil
               Escalier, 45 personnages de service en rang)
}

Program Viveo;

{$R-,S-,I-}

{ ==================================================================== }
{ Partie 1 : constantes de PM, types, outils                            }
{ ==================================================================== }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_ERASEBACKGROUND = $004F; WM_MOUSEMOVE = $0070;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074;
  WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  MBID_YES = 6; MBID_NO = 7; MBID_OK = 1;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F7 = $26; VK_F8 = $27;

  { fenetre : 632 x 410 points de zone cliente (tient dans 640 x 480) }
  CWant = 632; CHWant = 410;
  MaxVW = 1280; MaxVH = 1024;
  PanH = 112;                    { panneau du bas (mode Vie, Achat, Construction) }

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TBA = Array[0..16000000] Of Byte;
  PBA = ^TBA;
  TWA = Array[0..8000000] Of Word;
  PWA = ^TWA;
  TLA = Array[0..4000000] Of LongInt;
  PLA = ^TLA;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  Seed, Seed0, TestMode, AutoMode, SoundOn, MusicOn, Modal, MenuUp, MenuStale : LongInt;
  SinT : Array[0..1023] Of LongInt;
  Pal : Array[0..255] Of LongInt;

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

{ nombre sur deux chiffres : 07 }
Function I2(V : LongInt) : String;
Begin
  If V < 10 Then I2 := '0' + IStr(V) Else I2 := IStr(V);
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

{ somme d'argent : 12 500 V$ }
Function VStr(V : LongInt) : String;
Begin
  VStr := NStr(V) + ' V$';
End;

Function SStr(V : LongInt) : String;
Begin
  If V >= 0 Then SStr := '+' + IStr(V) Else SStr := IStr(V);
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

{ hachage (decor stable, sans changer le hasard du jeu) }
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

{ sinus sur 1024 pas par tour, resultat sur 16384 }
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

{ ==================================================================== }
{ Partie 2 : appels systeme, COM1, memoire, DLL, sons                   }
{ ==================================================================== }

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
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

{ millisecondes depuis minuit (au centieme de seconde pres) }
Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Function MsSince(T0 : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := NowMs - T0;
  If D < 0 Then D := D + 86400000;
  MsSince := D;
End;

{ port serie COM1 (/TEST, /AUTO) }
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

{ memoire : grands blocs (DosAllocMem, hors de la fenetre du programme),
  remis a zero }
Function MemGet(N : LongInt) : Pointer;
Var A : LongInt; P : PBA;
Begin
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  If A <> 0 Then
  Begin
    P := Pointer(A);
    FillChar(P^[0], N, 0);
  End;
  MemGet := Pointer(A);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

Function Ask(Text_, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text_), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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

{ ---- GAMERS.DLL : statistiques du joueur ---- }

Const
  GameName = 'Viveo';

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId : LongInt;
  PlayerNm : String;
  { GAMEPAD.DLL (facultatif) }
  GpMod, FnOpen, FnClose, FnPoll, PadOk, PadUse : LongInt;
  GpSt : Array[0..15] Of LongInt;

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

Procedure GmStart;
Begin
  If (GmId < 0) And (FnGmStart <> 0) And (TestMode = 0) And (AutoMode = 0) Then
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
End;

Procedure GmAwardS(S : String);
Begin
  If (FnGmAward <> 0) And (GmId >= 0) And (TestMode = 0) And (AutoMode = 0) Then
    Dummy := DllCall(FnGmAward, GmId, Z(S), 0, 0);
End;

{ fin de la session de jeu : score = fortune de la famille jouee }
Procedure GmFinish(Score : LongInt);
Begin
  If (GmId >= 0) And (FnGmEnd <> 0) Then Dummy := DllCall(FnGmEnd, GmId, Score, 1, 0);
  GmId := -1;
End;

{ manette : chargee si presente (croix = defilement, A = clic) }
Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; GpMod := 0; FnOpen := 0; FnClose := 0; FnPoll := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnPoll := ProcOf(GpMod, 'GpPoll');
  If (FnOpen = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnOpen, 0, 0, 0, 0);
  If R < 0 Then Exit;
  PadOk := 1;
End;

Function PadRead : LongInt;
Var R, K : LongInt;
Begin
  PadRead := 0;
  For K := 0 To 15 Do GpSt[K] := 0;
  If (PadOk = 0) Or (PadUse = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnPoll, 0, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then PadRead := 1;
End;

{ ---- sons (MDM.DLL) : synthetises au demarrage ---- }

Const
  SndRate = 11025;
  SN_CLICK = 0; SN_BUY = 1; SN_BUILD = 2; SN_DEMO = 3; SN_ERR = 4; SN_WATER = 5; SN_FLUSH = 6;
  SN_EAT = 7; SN_SNORE = 8; SN_TV = 9; SN_HORN = 10; SN_MAIL = 11; SN_PROMO = 12; SN_SKILL = 13;
  SN_VOICEM = 14; SN_VOICEF = 15; SN_VOICEC = 16; SN_HAPPY = 17; SN_ANGRY = 18; SN_COIN = 19;
  SN_START = 20; SN_DOOR = 21; SN_CHIME = 22; SN_COOK = 23; SN_PHONE = 24; SN_PIANO = 25;
  SN_MUSV = 26; SN_MUSA = 27; SN_MUSC = 28; SN_MUSQ = 29; SN_MUST = 30; SN_DANCE = 31;
  NSND = 32;
  MelFreq : Array[0..11] Of LongInt = (131, 139, 147, 156, 165, 175, 185, 196, 208, 220, 233, 247);

Var
  SndBuf : PBA;
  SndBufSz : LongInt;
  SndOfs, SndLen, SndPri : Array[0..NSND - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn, MusT : LongInt;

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

Procedure SndStart(N : LongInt);
Begin
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
End;

{ ton de F1 a F2 Hz ; Tri <> 0 : onde triangulaire (plus douce) }
Procedure AddToneW(N, F1, F2, Ms, Vol, Tri : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If (SndBuf = Nil) Or (NSndBuf + Len > SndBufSz) Or (Len < 2) Then Exit;
  SndStart(N);
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Tri <> 0 Then
    Begin
      If Ph < 32768 Then V := -Vol + (Ph * 2 * Vol) Div 32768 Else V := Vol - ((Ph - 32768) * 2 * Vol) Div 32768;
    End
    Else
    Begin
      If Ph < 32768 Then V := Vol Else V := -Vol;
      If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    End;
    SndBuf^[NSndBuf + K] := 128 + V * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure AddTone(N, F1, F2, Ms, Vol : LongInt);
Begin
  AddToneW(N, F1, F2, Ms, Vol, 0);
End;

{ bruit (Hold : nombre d'echantillons gardes, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If (SndBuf = Nil) Or (NSndBuf + Len > SndBufSz) Or (Len < 2) Then Exit;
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
    SndBuf^[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

Procedure AddSilence(N, Ms : LongInt);
Var K, Len : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If (SndBuf = Nil) Or (NSndBuf + Len > SndBufSz) Then Exit;
  SndStart(N);
  For K := 0 To Len - 1 Do SndBuf^[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ melodie : une lettre par note (a = do3, m = do4, y = do5 ; un demi-ton
  par lettre) suivie d'une duree (1 a 9 fois Tp ms) ; '.' est un silence }
Procedure Mel(N : LongInt; S : String; Tp, Vol, Tri : LongInt);
Var K, Nt, F, D : LongInt;
Begin
  K := 1;
  While K < Length(S) Do
  Begin
    D := (Ord(S[K + 1]) - 48) * Tp;
    If S[K] = '.' Then AddSilence(N, D)
    Else
    Begin
      Nt := Ord(S[K]) - 97;
      F := MelFreq[Nt Mod 12];
      If Nt >= 12 Then F := F * 2;
      If Nt >= 24 Then F := F * 2;
      AddToneW(N, F, F, D - 12, Vol, Tri);
      AddSilence(N, 12);
    End;
    K := K + 2;
  End;
End;

{ babil : syllabes du charabia des Viveos (grave, aigu, enfant) }
Procedure Babble(N, Base, Spread, Syl : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Syl - 1 Do
  Begin
    AddToneW(N, Base + (K * 37) Mod Spread, Base - 20 + (K * 53) Mod Spread, 60 + (K Mod 3) * 25, 38, 1);
    AddSilence(N, 20 + (K Mod 2) * 35);
  End;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  SndBufSz := 700000;
  SndBuf := MemGet(SndBufSz);
  NSndBuf := 0;
  For K := 0 To NSND - 1 Do SndLen[K] := 0;
  SndPrio := 0; AddTone(SN_CLICK, 1200, 1100, 25, 30);
  SndPrio := 3; AddNoise(SN_BUY, 20, 60, 1); AddTone(SN_BUY, 1568, 1568, 60, 45); AddTone(SN_BUY, 2093, 2093, 160, 45);
  SndPrio := 3; AddNoise(SN_BUILD, 40, 80, 2); AddSilence(SN_BUILD, 70); AddNoise(SN_BUILD, 40, 80, 2);
  SndPrio := 3; AddNoise(SN_DEMO, 250, 80, 6); AddTone(SN_DEMO, 300, 120, 120, 40);
  SndPrio := 2; AddTone(SN_ERR, 180, 160, 140, 50);
  SndPrio := 1; AddNoise(SN_WATER, 600, 30, 1);
  SndPrio := 2; AddNoise(SN_FLUSH, 120, 50, 2); AddNoise(SN_FLUSH, 500, 40, 3); AddToneW(SN_FLUSH, 300, 900, 200, 25, 1);
  SndPrio := 1; For K := 0 To 2 Do Begin AddNoise(SN_EAT, 50, 35, 3); AddSilence(SN_EAT, 120); End;
  SndPrio := 1; AddToneW(SN_SNORE, 90, 70, 500, 35, 1); AddSilence(SN_SNORE, 200); AddNoise(SN_SNORE, 300, 20, 8);
  SndPrio := 1; Babble(SN_TV, 400, 200, 6);
  SndPrio := 4; AddTone(SN_HORN, 392, 392, 180, 50); AddSilence(SN_HORN, 80); AddTone(SN_HORN, 392, 392, 260, 50);
  SndPrio := 3; AddToneW(SN_MAIL, 880, 880, 80, 40, 1); AddToneW(SN_MAIL, 660, 660, 160, 40, 1);
  SndPrio := 5; Mel(SN_PROMO, 'm1q1t1y4.1t1y6', 90, 42, 0);
  SndPrio := 4; AddToneW(SN_SKILL, 1047, 1047, 80, 40, 1); AddToneW(SN_SKILL, 1319, 1319, 80, 40, 1);
  AddToneW(SN_SKILL, 1568, 1568, 180, 40, 1);
  SndPrio := 2; Babble(SN_VOICEM, 150, 70, 6);
  SndPrio := 2; Babble(SN_VOICEF, 290, 120, 6);
  SndPrio := 2; Babble(SN_VOICEC, 420, 160, 5);
  SndPrio := 3; Mel(SN_HAPPY, 'q1t1y3', 80, 36, 1);
  SndPrio := 3; For K := 0 To 3 Do Begin AddTone(SN_ANGRY, 120 + K * 15, 90, 90, 45); AddNoise(SN_ANGRY, 30, 30, 6); End;
  SndPrio := 3; AddTone(SN_COIN, 1568, 1568, 60, 50); AddTone(SN_COIN, 2093, 2093, 150, 50);
  SndPrio := 5; Mel(SN_START, 'm2q2t2y4w2y2t2v6', 100, 40, 1);
  SndPrio := 2; AddNoise(SN_DOOR, 60, 50, 4); AddTone(SN_DOOR, 220, 180, 60, 30);
  SndPrio := 3; Mel(SN_CHIME, 'y2t2q4', 110, 34, 1);
  SndPrio := 1; AddNoise(SN_COOK, 700, 25, 1);
  SndPrio := 3; For K := 0 To 3 Do Begin AddTone(SN_PHONE, 1400, 1400, 60, 35); AddTone(SN_PHONE, 1100, 1100, 60, 35); End;
  SndPrio := 2; Mel(SN_PIANO, 'm2q2t2q2o2r2v2r2m4', 130, 34, 1);
  { musiques d'ambiance originales et tres courtes : vie, achat,
    construction, quartier, ecran titre ; danse }
  SndPrio := 1;
  Mel(SN_MUSV, 'm2t2q2t2r2o2m4.2o2q2t2v2t2q4', 150, 24, 1);
  Mel(SN_MUSA, 'q1s1v1y2v1s1q2.1t1v1x1y2x1v1t2', 120, 22, 1);
  Mel(SN_MUSC, 'm1m1q1m1t2r2.1o1o1r1o1v2t2', 130, 22, 0);
  Mel(SN_MUSQ, 'a3h3m3o3m3h3f6.3a3f3j3m6', 140, 22, 1);
  SndPrio := 5; Mel(SN_MUST, 'm2q2t2y4v2t2q2r2t6.2q2t2y2a6', 110, 32, 1);
  SndPrio := 2; Mel(SN_DANCE, 'm1y1t1y1m1y1t1y1o1v1q1v1o1v1q1v1', 85, 30, 0);
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndBuf = Nil) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf^[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ musique d'ambiance : seulement si rien d'autre ne joue }
Procedure PlayMusic(N : LongInt);
Var T : LongInt;
Begin
  If MusicOn = 0 Then Exit;
  T := NowMs;
  If (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  PlaySnd(N);
End;

{ en-tete des images de PM (palette de 256 couleurs) }
Var
  BmiV : Array[0..16 + 256 * 4 - 1] Of Byte;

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
    A1 := LongInt(@BmiV) + 16 + K * 4;
    WrB(A1, Pal[K] And 255); WrB(A1 + 1, (Pal[K] Shr 8) And 255); WrB(A1 + 2, (Pal[K] Shr 16) And 255);
  End;
End;

{ ==================================================================== }
{ Partie 3 : palette (rampes de 8 teintes : ombre -> couleur -> reflet)  }
{ ==================================================================== }

Const
  NSH = 8;
  RAMP0 = 2;                     { 0 : transparent, 1 : ombre portee }
  R_BLACK = 0; R_GRAY = 1; R_WHITE = 2; R_GRASS = 3; R_FOLI = 4; R_WOOD = 5; R_WOODD = 6; R_BRICK = 7;
  R_SKIN1 = 8; R_SKIN2 = 9; R_SKIN3 = 10; R_SKIN4 = 11; R_GOLD = 12; R_RED = 13; R_BLUE = 14; R_GREEN = 15;
  R_PURPLE = 16; R_PINK = 17; R_CYAN = 18; R_ORANGE = 19; R_BEIGE = 20; R_SAGE = 21; R_ROAD = 22; R_WATER = 23;
  R_ROOF = 24; R_STEEL = 25; R_GLASS = 26; R_SAND = 27;
  NRAMP = 28;
  { couleurs de l'interface (apres les rampes : 226 a 255) }
  C_BLACK = 226; C_WHITE = 227; C_GRAY = 228; C_DGRAY = 229; C_LGRAY = 230; C_TITLE = 231; C_TEXT = 232;
  C_RED = 233; C_GREEN = 234; C_GOLD = 235; C_DIM = 236; C_PAPER = 237; C_BLUE = 238; C_BLUEL = 239;
  C_SEL = 240; C_YELLOW = 241; C_BUBBLE = 242; C_OUT = 243; C_MONEY = 244; C_BARG = 245; C_BARY = 246;
  C_BARR = 247; C_NOTE = 248; C_SHADOW = 249; C_CYAN = 250; C_ORANGE = 251; C_PINK = 252; C_TEAL = 253;
  C_DKBLUE = 254; C_LBLUE = 255;
  RampLo : Array[0..NRAMP - 1] Of LongInt = (
    $0E0E12, $3C3A36, $6A6C76, $1A3A0E, $0A280C, $5A3816, $22100A, $4A1A10,
    $8A5A4C, $70442A, $4A2A18, $201008, $5A3E06, $3E0606, $08103E, $062A0E,
    $200A30, $4A1028, $043434, $4A1A02, $5A4E3A, $34402C, $18181A, $06204A,
    $14161E, $3A4048, $3A5A78, $6A5A34);
  RampMid : Array[0..NRAMP - 1] Of LongInt = (
    $3A3A44, $9A968E, $D0D4DA, $5A9A30, $2E7A2A, $C08A4A, $6A3E22, $A84A30,
    $E8BCA2, $D49C72, $A87048, $6E4428, $DCB040, $C02424, $2C54B4, $2A9440,
    $7A3AA8, $E06898, $20A0A0, $E07020, $D8CCB0, $8EA07A, $4A4A50, $2A6AB0,
    $3E4456, $9AA4B0, $9AC8E8, $D8C48A);
  RampHi : Array[0..NRAMP - 1] Of LongInt = (
    $8A8A96, $E4E0D8, $FFFFFF, $B4E070, $8CCC5C, $F4D49C, $B47E52, $E89A78,
    $FCE8DC, $F8DAB8, $E2B48C, $B88A66, $FFF4B0, $FFA090, $A0C0FF, $A8F0A8,
    $D8B0F0, $FFD0E4, $A0F4F0, $FFCC90, $FFFAEC, $E0ECD0, $8A8A92, $A8DCFF,
    $8A92A8, $F0F6FF, $F0FAFF, $FFF4D0);
  UiRGB : Array[0..29] Of LongInt = (
    $000000, $FFFFFF, $CCCCCC, $808080, $E6E6E6, $00007C, $101010, $D01818, $1C9A2C, $F6C428,
    $4C4C4C, $FFFCE8, $2C64D8, $9CC0F4, $3060C0, $FFF060, $FAFAFA, $1C1E24, $18A030, $40C040,
    $E8D020, $E03020, $FFF8B0, $3A3E48, $40D0E0, $F09020, $F080B0, $008080, $0A2850, $D8E8FF);

Var
  { tables de couleurs : ombre, eclairci, selection (vert), refus (rouge),
    fantome (bleu) ; nuit : dehors et dedans (sans lampe) pour 8 niveaux }
  DarkT, LightT, SelT, BadT, GoodT, GhostT, GrayT : Array[0..255] Of Byte;
  NightO, NightI : Array[0..7, 0..255] Of Byte;
  IdentT : Array[0..255] Of Byte;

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

Function Col(R, S : LongInt) : LongInt;
Begin
  Col := RAMP0 + R * NSH + Clamp(S, 0, NSH - 1);
End;

{ couleur la plus proche de C dans la palette }
Function Nearest(C : LongInt) : LongInt;
Var K, D, Bd, B, R, G, Bl, Dr, Dg, Db : LongInt;
Begin
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; Bl := C And 255;
  Bd := MaxLongInt; B := C_BLACK;
  For K := RAMP0 To 255 Do
  Begin
    Dr := ((Pal[K] Shr 16) And 255) - R; Dg := ((Pal[K] Shr 8) And 255) - G; Db := (Pal[K] And 255) - Bl;
    D := Dr * Dr * 3 + Dg * Dg * 4 + Db * Db * 2;
    If D < Bd Then
    Begin
      Bd := D; B := K;
      If D = 0 Then Break;
    End;
  End;
  Nearest := B;
End;

{ table : chaque couleur melangee a T (N sur 100), puis la plus proche }
Procedure TintLut(Var L : Array Of Byte; T, N : LongInt);
Var K : LongInt;
Begin
  L[0] := 0; L[1] := 1;
  For K := RAMP0 To 255 Do L[K] := Nearest(Mix(Pal[K], T, N, 100));
End;

{ table de nuit d'une rampe : on descend dans la rampe (plus rapide et
  plus propre qu'une recherche) puis on bleuit legerement }
Procedure NightLut(Var L : Array Of Byte; Lv, Indoor : LongInt);
Var K, S, C, D : LongInt;
Begin
  For K := 0 To 255 Do L[K] := K;
  If Lv = 0 Then Exit;
  If Indoor <> 0 Then D := Lv Div 2 Else D := Lv;
  For K := RAMP0 To RAMP0 + NRAMP * NSH - 1 Do
  Begin
    S := (K - RAMP0) Mod NSH; C := K - S;
    L[K] := C + MaxI(0, S - D);
  End;
  For K := C_BLACK To 255 Do
    If (K <> C_WHITE) And (K <> C_YELLOW) Then L[K] := Nearest(Mix(Pal[K], $081030, Lv * 10, 100));
  { fenetres eclairees : le verre devient jaune la nuit }
  If (Indoor = 0) And (Lv >= 3) Then
    For S := 0 To NSH - 1 Do L[Col(R_GLASS, S)] := Col(R_GOLD, MinI(7, 4 + S Div 2));
End;

Procedure InitPal;
Var K, R, S, C, J : LongInt;
Begin
  For K := 0 To 255 Do Pal[K] := 0;
  Pal[1] := $202020;
  For R := 0 To NRAMP - 1 Do
  Begin
    Pal[Col(R, 0)] := Mix(RampLo[R], RampMid[R], 0, 4);
    Pal[Col(R, 1)] := Mix(RampLo[R], RampMid[R], 1, 4);
    Pal[Col(R, 2)] := Mix(RampLo[R], RampMid[R], 2, 4);
    Pal[Col(R, 3)] := Mix(RampLo[R], RampMid[R], 3, 4);
    Pal[Col(R, 4)] := RampMid[R];
    Pal[Col(R, 5)] := Mix(RampMid[R], RampHi[R], 1, 3);
    Pal[Col(R, 6)] := Mix(RampMid[R], RampHi[R], 2, 3);
    Pal[Col(R, 7)] := RampHi[R];
  End;
  For K := 0 To 29 Do Pal[C_BLACK + K] := UiRGB[K];
  For K := 0 To 255 Do
  Begin
    DarkT[K] := K; LightT[K] := K; IdentT[K] := K;
  End;
  For K := RAMP0 To RAMP0 + NRAMP * NSH - 1 Do
  Begin
    S := (K - RAMP0) Mod NSH; C := K - S;
    DarkT[K] := C + MaxI(0, S - 2);
    LightT[K] := C + MinI(NSH - 1, S + 1);
  End;
  For K := C_BLACK To 255 Do DarkT[K] := Nearest(Mix(Pal[K], 0, 40, 100));
  TintLut(SelT, $60FF60, 35);
  TintLut(BadT, $FF2010, 45);
  TintLut(GoodT, $FFF060, 30);
  TintLut(GhostT, $A0C8FF, 55);
  TintLut(GrayT, $A0A0A0, 70);
  For J := 0 To 7 Do
  Begin
    NightLut(NightO[J], J, 0);
    NightLut(NightI[J], J, 1);
  End;
End;

{ ==================================================================== }
{ Partie 4 : dessin 2D dans les images en memoire                       }
{ ==================================================================== }

Var
  Font : Array[0..4095] Of Byte;
  Font8 : Array[0..2047] Of Byte;  { petite police 8 x 8 (etiquettes) }
  FontH : LongInt;
  TgtP : PBA;
  TgtW, TgtH, TgtFlip, ClX1, ClY1, ClX2, ClY2 : LongInt;
  ShadeT : Array[0..6, 0..255] Of Byte;   { decalage de -3 a +3 dans une rampe }
  LutCur : Array[0..255] Of Byte;         { table appliquee au dessin courant }

{ cible : image, largeur, hauteur ; Flip : image de PM (lignes du bas
  vers le haut) }
Procedure Target(P : PBA; W, H, Flip : LongInt);
Begin
  TgtP := P; TgtW := W; TgtH := H; TgtFlip := Flip;
  ClX1 := 0; ClY1 := 0; ClX2 := W - 1; ClY2 := H - 1;
End;

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1); ClX2 := MinI(TgtW - 1, X2); ClY2 := MinI(TgtH - 1, Y2);
End;

Procedure NoClip;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := TgtW - 1; ClY2 := TgtH - 1;
End;

Function RowA(Y : LongInt) : LongInt;
Begin
  If TgtFlip <> 0 Then RowA := (TgtH - 1 - Y) * TgtW Else RowA := Y * TgtW;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then TgtP^[RowA(Y) + X] := C;
End;

Function GetPix(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then GetPix := TgtP^[RowA(Y) + X] Else GetPix := -1;
End;

Procedure PixT(X, Y : LongInt; Var L : Array Of Byte);
Var A : LongInt;
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then
  Begin
    A := RowA(Y) + X;
    TgtP^[A] := L[TgtP^[A]];
  End;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := RowA(Y);
    FillChar(TgtP^[B + X1], X2 - X1 + 1, C);
  End;
End;

Procedure RectT(X1, Y1, X2, Y2 : LongInt; Var L : Array Of Byte);
Var Y, B, X : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := RowA(Y);
    For X := X1 To X2 Do TgtP^[B + X] := L[TgtP^[B + X]];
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

Procedure ThickLine(X1, Y1, X2, Y2, W, C : LongInt);
Var N, K, X, Y, H : LongInt;
Begin
  If W <= 1 Then
  Begin
    Line(X1, Y1, X2, Y2, C);
    Exit;
  End;
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  H := W Div 2;
  For K := 0 To N Do
  Begin
    X := X1 + (X2 - X1) * K Div N; Y := Y1 + (Y2 - Y1) * K Div N;
    Rect(X - H, Y - H, X - H + W - 1, Y - H + W - 1, C);
  End;
End;

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  If R <= 0 Then
  Begin
    Pix(Cx, Cy, C);
    Exit;
  End;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure Oval(Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, W : LongInt;
Begin
  If Ry <= 0 Then
  Begin
    Rect(Cx - Rx, Cy, Cx + Rx, Cy, C);
    Exit;
  End;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure OvalT(Cx, Cy, Rx, Ry : LongInt; Var L : Array Of Byte);
Var Dy, W : LongInt;
Begin
  If Ry <= 0 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256) Div (Ry * 16);
    RectT(Cx - W, Cy + Dy, Cx + W, Cy + Dy, L);
  End;
End;

{ ellipse ombree : la lumiere vient d'en haut a gauche ; R : rampe }
Procedure Ball(Cx, Cy, Rx, Ry, R, Base : LongInt);
Var Dy, Dx, W, S, D : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    For Dx := -W To W Do
    Begin
      D := (Dx * 4 Div Rx) + (Dy * 4 Div Ry);
      S := Clamp(Base - D Div 2, 0, 7);
      Pix(Cx + Dx, Cy + Dy, Col(R, S));
    End;
  End;
End;

Procedure Ring(Cx, Cy, R, C : LongInt);
Var K, X, Y, Px, Py : LongInt;
Begin
  Px := Cx + R; Py := Cy;
  For K := 1 To 32 Do
  Begin
    X := Cx + R * ICos(K * 32) Div 16384; Y := Cy + R * ISin(K * 32) Div 16384;
    Line(Px, Py, X, Y, C);
    Px := X; Py := Y;
  End;
End;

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

Procedure Tri2(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var Y, Xa, Xb, T : LongInt;
Begin
  If Y2 < Y1 Then Begin T := Y1; Y1 := Y2; Y2 := T; T := X1; X1 := X2; X2 := T; End;
  If Y3 < Y1 Then Begin T := Y1; Y1 := Y3; Y3 := T; T := X1; X1 := X3; X3 := T; End;
  If Y3 < Y2 Then Begin T := Y2; Y2 := Y3; Y3 := T; T := X2; X2 := X3; X3 := T; End;
  If Y3 = Y1 Then
  Begin
    Rect(MinI(X1, MinI(X2, X3)), Y1, MaxI(X1, MaxI(X2, X3)), Y1, C);
    Exit;
  End;
  For Y := Y1 To Y3 Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then
    Begin
      If Y2 = Y1 Then Xb := X2 Else Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1);
    End
    Else
    Begin
      If Y3 = Y2 Then Xb := X2 Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    End;
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    Rect(Xa, Y, Xb, Y, C);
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

Procedure TextOut(X, Y : LongInt; S : String; C, O : LongInt);
Begin
  Text(X - 1, Y, S, O); Text(X + 1, Y, S, O); Text(X, Y - 1, S, O); Text(X, Y + 1, S, O);
  Text(X, Y, S, C);
End;

{ grand texte : la police agrandie N fois, avec un degrade vertical de
  la rampe R et un contour (titre du jeu) }
Procedure BigText(X, Y : LongInt; S : String; N, R, O : LongInt);
Var I, Rw, K, B, Px, Py, Pass : LongInt;
Begin
  If FontH = 0 Then Exit;
  For Pass := 0 To 1 Do
    For I := 1 To Length(S) Do
      For Rw := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + Rw];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then
            Begin
              Px := X + ((I - 1) * 8 + K) * N; Py := Y + Rw * N;
              If Pass = 0 Then Rect(Px - 2, Py - 2, Px + N + 1, Py + N + 1, O)
              Else Rect(Px, Py, Px + N - 1, Py + N - 1, Col(R, 7 - Rw * 6 Div FontH));
            End;
      End;
End;

Procedure MakeFont8;
Var K, R, A, B : LongInt;
Begin
  For K := 0 To 255 Do
    For R := 0 To 7 Do
    Begin
      If FontH >= 16 Then
      Begin
        A := Font[K * FontH + R * 2]; B := Font[K * FontH + R * 2 + 1];
        Font8[K * 8 + R] := A Or B;
      End
      Else If FontH > 0 Then Font8[K * 8 + R] := Font[K * FontH + (R * FontH) Div 8]
      Else Font8[K * 8 + R] := 0;
    End;
End;

Procedure Text8(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B : LongInt;
Begin
  For I := 1 To Length(S) Do
    For R := 0 To 7 Do
    Begin
      B := Font8[Ord(S[I]) * 8 + R];
      If B <> 0 Then
        For K := 0 To 6 Do
          If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 7 + K, Y + R, C);
    End;
End;

Procedure Text8Out(X, Y : LongInt; S : String; C, O : LongInt);
Begin
  Text8(X - 1, Y, S, O); Text8(X + 1, Y, S, O); Text8(X, Y - 1, S, O); Text8(X, Y + 1, S, O);
  Text8(X, Y, S, C);
End;

Function Fit(S : String; N : LongInt) : String;
Begin
  If N < 1 Then N := 1;
  If Length(S) > N Then
  Begin
    S := Copy(S, 1, MaxI(1, N - 1));
    While (Length(S) > 1) And ((S[Length(S)] = ' ') Or (S[Length(S)] = ',')) Do S := Copy(S, 1, Length(S) - 1);
    S := S + '.';
  End;
  Fit := S;
End;

Procedure CText(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  Text(Cx - Length(S) * 4, Y, S, C);
End;

Procedure RText(Xr, Y : LongInt; S : String; C : LongInt);
Begin
  Text(Xr - Length(S) * 8, Y, S, C);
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

{ bouton enfonce / releve a l'OS/2 (sans texte) }
Procedure ButtonFace(X1, Y1, X2, Y2 : LongInt; Down : Boolean);
Begin
  If Down Then
  Begin
    Rect(X1, Y1, X2, Y2, C_LGRAY);
    Bevel(X1, Y1, X2, Y2, C_DGRAY, C_WHITE);
    Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BLACK, C_LGRAY);
  End
  Else
  Begin
    Rect(X1, Y1, X2, Y2, C_GRAY);
    Bevel(X1, Y1, X2, Y2, C_WHITE, C_BLACK);
    Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_LGRAY, C_DGRAY);
  End;
End;

{ cadre creux / en relief (sans decalage de boite) }
Procedure SunkenA(X1, Y1, X2, Y2, C : LongInt);
Begin
  If C >= 0 Then Rect(X1, Y1, X2, Y2, C);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_DGRAY, C_WHITE);
End;

Procedure RaisedA(X1, Y1, X2, Y2, C : LongInt);
Begin
  If C >= 0 Then Rect(X1, Y1, X2, Y2, C);
  Bevel(X1, Y1, X2, Y2, C_WHITE, C_DGRAY);
End;

{ panneau gris d'OS/2 a double relief }
Procedure Panel(X1, Y1, X2, Y2 : LongInt);
Begin
  Rect(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_LGRAY, C_BLACK);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_WHITE, C_DGRAY);
End;

{ jauge horizontale }
Procedure Gauge(X1, Y1, X2, Y2, V, M, C : LongInt);
Var W : LongInt;
Begin
  Rect(X1, Y1, X2, Y2, C_WHITE);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_DGRAY, C_WHITE);
  If M <= 0 Then M := 1;
  W := (X2 - X1 + 1) * Clamp(V, 0, M) Div M;
  If W > 0 Then Rect(X1, Y1, X1 + W - 1, Y2, C);
End;

{ couleur d'une jauge de besoin : rouge, jaune, vert }
Function NeedCol(V : LongInt) : LongInt;
Begin
  If V < 25 Then NeedCol := C_BARR Else If V < 50 Then NeedCol := C_BARY Else NeedCol := C_BARG;
End;

{ jauge en relief avec degrade (besoins) }
Procedure NeedBar(X1, Y1, X2, Y2, V : LongInt);
Var W, C : LongInt;
Begin
  Rect(X1, Y1, X2, Y2, C_DGRAY);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, C_DGRAY, C_WHITE);
  W := (X2 - X1 + 1) * Clamp(V, 0, 100) Div 100;
  If W > 0 Then
  Begin
    C := NeedCol(V);
    Rect(X1, Y1, X1 + W - 1, Y2, C);
    Rect(X1, Y1, X1 + W - 1, Y1, C_WHITE);
    Rect(X1, Y2, X1 + W - 1, Y2, DarkT[C]);
  End;
End;

{ case a cocher et bouton radio a l'OS/2 }
Procedure CheckMark(X, Y : LongInt; On : Boolean);
Begin
  Rect(X, Y, X + 11, Y + 11, C_WHITE);
  Bevel(X - 1, Y - 1, X + 12, Y + 12, C_DGRAY, C_WHITE);
  If On Then
  Begin
    Line(X + 2, Y + 6, X + 4, Y + 9, C_BLACK); Line(X + 3, Y + 6, X + 5, Y + 9, C_BLACK);
    Line(X + 5, Y + 9, X + 9, Y + 2, C_BLACK); Line(X + 4, Y + 9, X + 8, Y + 2, C_BLACK);
  End;
End;

Procedure RadioMark(X, Y : LongInt; On : Boolean);
Begin
  Disc(X + 6, Y + 6, 6, C_DGRAY);
  Disc(X + 6, Y + 6, 5, C_WHITE);
  If On Then Disc(X + 6, Y + 6, 2, C_BLACK);
End;

{ fleches (boutons de defilement) : D 0 gauche, 1 droite, 2 haut, 3 bas }
Procedure Arrow(Cx, Cy, D, C : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 3 Do
    Case D Of
      0 : Rect(Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, C);
      1 : Rect(Cx + 2 - K, Cy - K, Cx + 2 - K, Cy + K, C);
      2 : Rect(Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, C);
      3 : Rect(Cx - K, Cy + 2 - K, Cx + K, Cy + 2 - K, C);
    End;
End;

Procedure ArrowButton(X1, Y1, X2, Y2, D : LongInt; On : Boolean);
Var C : LongInt;
Begin
  ButtonFace(X1, Y1, X2, Y2, False);
  If On Then C := C_BLACK Else C := C_DIM;
  Arrow((X1 + X2) Div 2, (Y1 + Y2) Div 2, D, C);
End;

{ ombre portee d'une boite flottante }
Procedure DropShadow(X1, Y1, X2, Y2 : LongInt);
Begin
  RectT(X1 + 5, Y2 + 1, X2 + 5, Y2 + 5, DarkT);
  RectT(X2 + 1, Y1 + 5, X2 + 5, Y2, DarkT);
End;

{ fenetre a l'OS/2 : ombre, bordure, barre de titre (bouton du menu
  systeme a gauche) }
Procedure WinFrame(X1, Y1, X2, Y2 : LongInt; Title : String);
Begin
  DropShadow(X1, Y1, X2, Y2);
  Rect(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_LGRAY, C_BLACK);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_WHITE, C_DGRAY);
  Rect(X1 + 4, Y1 + 4, X2 - 4, Y1 + 21, C_TITLE);
  ButtonFace(X1 + 5, Y1 + 5, X1 + 20, Y1 + 20, False);
  Rect(X1 + 9, Y1 + 12, X1 + 16, Y1 + 13, C_TEXT);
  CText((X1 + X2) Div 2, Y1 + 5, Fit(Title, (X2 - X1 - 50) Div 8), C_WHITE);
End;

{ onglet d'un carnet a reliure (Sel : onglet au premier plan) }
Procedure NoteTab(X1, Y1, X2, Y2 : LongInt; S : String; Sel : Boolean);
Begin
  If Sel Then
  Begin
    Rect(X1, Y1, X2, Y2 + 1, C_GRAY);
    Rect(X1, Y1, X2, Y1, C_WHITE); Rect(X1, Y1, X1, Y2, C_WHITE);
    Rect(X2, Y1 + 1, X2, Y2, C_BLACK); Rect(X2 - 1, Y1 + 1, X2 - 1, Y2, C_DGRAY);
    MText((X1 + X2) Div 2 - MLen(S) * 4, Y1 + 2, S, C_TEXT);
  End
  Else
  Begin
    Rect(X1 + 1, Y1 + 3, X2 - 1, Y2, C_LGRAY);
    Rect(X1 + 1, Y1 + 3, X2 - 1, Y1 + 3, C_WHITE); Rect(X1 + 1, Y1 + 3, X1 + 1, Y2, C_WHITE);
    Rect(X2 - 1, Y1 + 4, X2 - 1, Y2, C_DGRAY);
    Text8((X1 + X2) Div 2 - (MLen(S) * 7) Div 2, Y1 + 6, S, C_TEXT);
  End;
End;

{ reliure du carnet (spirale a gauche) }
Procedure Binding(X, Y1, Y2 : LongInt);
Var Y : LongInt;
Begin
  Y := Y1 + 4;
  While Y < Y2 - 6 Do
  Begin
    Rect(X, Y, X + 7, Y + 2, C_DGRAY);
    Rect(X, Y, X + 7, Y, C_WHITE);
    Disc(X + 8, Y + 1, 1, C_BLACK);
    Y := Y + 8;
  End;
End;

{ champ de saisie (Foc : curseur clignotant) }
Procedure EditField(X1, Y1, X2 : LongInt; S : String; Foc, Blink : Boolean);
Begin
  Rect(X1, Y1, X2, Y1 + 17, C_WHITE);
  Bevel(X1 - 1, Y1 - 1, X2 + 1, Y1 + 18, C_DGRAY, C_WHITE);
  Bevel(X1 - 2, Y1 - 2, X2 + 2, Y1 + 19, C_GRAY, C_LGRAY);
  Text(X1 + 3, Y1 + 1, Fit(S, (X2 - X1 - 8) Div 8), C_TEXT);
  If Foc Then
  Begin
    Frame2(X1, Y1, X2, Y1 + 17, C_SEL);
    If Blink Then Rect(X1 + 3 + MinI(Length(S), (X2 - X1 - 8) Div 8) * 8, Y1 + 2, X1 + 4 + MinI(Length(S), (X2 - X1 - 8) Div 8) * 8, Y1 + 15, C_TEXT);
  End;
End;

{ texte coupe en lignes de N caracteres ; rend le nombre de lignes }
Function WrapAt(X, Y, N, MaxL : LongInt; S : String; C, Lh : LongInt) : LongInt;
Var R, L : LongInt;
Begin
  L := 0;
  While (Length(S) > 0) And (L < MaxL) Do
  Begin
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    If Length(S) = 0 Then Break;
    R := MinI(Length(S), N);
    If R < Length(S) Then
    Begin
      While (R > 1) And (S[R + 1] <> ' ') And (S[R] <> ' ') Do Dec(R);
      If R <= 1 Then R := MinI(Length(S), N);
    End;
    Text(X, Y + L * Lh, Copy(S, 1, R), C);
    Delete(S, 1, R);
    Inc(L);
  End;
  WrapAt := L;
End;

Function WrapN(N : LongInt; S : String) : LongInt;
Var R, L : LongInt;
Begin
  L := 0;
  While Length(S) > 0 Do
  Begin
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    If Length(S) = 0 Then Break;
    R := MinI(Length(S), N);
    If R < Length(S) Then
    Begin
      While (R > 1) And (S[R + 1] <> ' ') And (S[R] <> ' ') Do Dec(R);
      If R <= 1 Then R := MinI(Length(S), N);
    End;
    Delete(S, 1, R);
    Inc(L);
  End;
  WrapN := L;
End;

Procedure InitShade;
Var K, J, S, C : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    For J := 0 To 6 Do ShadeT[J, K] := K;
    LutCur[K] := K;
  End;
  For K := RAMP0 To RAMP0 + NRAMP * NSH - 1 Do
  Begin
    S := (K - RAMP0) Mod NSH; C := K - S;
    For J := 0 To 6 Do ShadeT[J, K] := C + Clamp(S + J - 3, 0, NSH - 1);
  End;
End;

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
{ Partie 5 : moteur isometrique                                         }
{ ==================================================================== }
{ Coordonnees du monde en quarts d'unite (q) : une case = 16 unites =
  64 q. La camera tourne par quarts de tour autour du terrain : (x, y)
  devient (rx, ry) puis
      sx = OX + (rx - ry) * Sc / 1024
      sy = OY + (rx + ry) * Sc / 2048 - z * Sc * 5 / 4096
  (Sc : 256 ou 384 ; les hauteurs sont agrandies d'un quart).
  Profondeur d'un point : d = 2 * (rx + ry) + 1024 ; sur un point de
  l'ecran, la surface visible est celle dont rx + ry est le plus grand
  (elle est plus pres de la camera). Le tampon de profondeur (mots de 16
  bits) garde d sur 14 bits ; le bit 15 marque une surface d'interieur et
  le bit 14 une piece eclairee (pour la nuit).
  Les polygones convexes sont remplis ligne par ligne ; la profondeur et
  les coordonnees de texture sont des fonctions lineaires du point de
  l'ecran (projection parallele), calculees une fois par polygone. }

Const
  QT = 64;                       { une case en q }
  ZF_IN = $8000; ZF_LIT = $4000; ZMASK = $3FFF;
  { textures }
  TX_SOLID = 0; TX_GRASS = 1; TX_PARQUET = 2; TX_TILES = 3; TX_CHECK = 4; TX_CARPET = 5; TX_STONE = 6;
  TX_CONCRETE = 7; TX_ROAD = 8; TX_WATER = 9; TX_SAND = 10; TX_LINO = 11; TX_PAINT = 12; TX_STRIPES = 13;
  TX_PANEL = 14; TX_BRICK = 15; TX_WTILE = 16; TX_FLORAL = 17; TX_SIDING = 18; TX_STUCCO = 19;
  TX_WOODG = 20; TX_FABRIC = 21; TX_COVER = 22; TX_ROOF = 23; TX_HEDGE = 24; TX_DITHER = 25;

Var
  { canevas (tampon de profondeur) et cible }
  ZB : PWA;
  ZW, ZH, TOffX, TOffY : LongInt;
  { camera }
  CamRot, Sc, OX, OY, RotC : LongInt;
  { etat du dessin }
  ZTest, ZWrite, ZBits, ZBias : LongInt;
  TexId, TexRamp, TexCol, ShAdj : LongInt;
  { sommets du polygone courant (coordonnees tournees, en q) }
  RVX, RVY, RVZ, RVU, RVV : Array[0..7] Of LongInt;
  NV : LongInt;
  { resultat de la projection }
  PSx, PSy, PD : LongInt;
  { objet courant : origine (q), orientation, emprise (q) }
  ObX, ObY, ObR, ObLW, ObLH : LongInt;
  NPoly : LongInt;               { polygones dessines (mesure) }
  IdB : PBA;                     { numero de l'objet de chaque point (choix a la souris) }
  IdOn, CurId : LongInt;
  ZLift : LongInt;               { hauteur ajoutee a tout le dessin (etage, q) }
  UnLift : LongInt;              { hauteur du plan vise par la souris (q) }

{ rotation de la camera (points en q) }
Procedure RotQ(X, Y : LongInt; Var Rx, Ry : LongInt);
Begin
  Case CamRot And 3 Of
    0 : Begin Rx := X; Ry := Y; End;
    1 : Begin Rx := RotC - Y; Ry := X; End;
    2 : Begin Rx := RotC - X; Ry := RotC - Y; End;
  Else
    Begin Rx := Y; Ry := RotC - X; End;
  End;
End;

{ point tourne -> ecran (points du canevas) et profondeur }
Procedure ProjR(Rx, Ry, Zq : LongInt);
Begin
  PSx := OX + ((Rx - Ry) * Sc) Div 1024;
  PSy := OY + ((Rx + Ry) * Sc) Div 2048 - ((Zq + ZLift) * Sc * 5) Div 4096;
  PD := 2 * (Rx + Ry) + 1024;
End;

Procedure ProjW(X, Y, Zq : LongInt);
Var Rx, Ry : LongInt;
Begin
  RotQ(X, Y, Rx, Ry);
  ProjR(Rx, Ry, Zq);
End;

{ ecran -> sol (z = 0) : point du monde en q (inverse de la projection) }
Procedure UnProj(Sx, Sy : LongInt; Var X, Y : LongInt);
Var A, B, Rx, Ry : LongInt;
Begin
  If Sc <= 0 Then Sc := 256;
  Sy := Sy + (UnLift * Sc * 5) Div 4096;    { plan de l'etage regarde }
  A := ((Sx - OX) * 1024) Div Sc;          { rx - ry }
  B := ((Sy - OY) * 2048) Div Sc;          { rx + ry }
  Rx := (A + B) Div 2; Ry := (B - A) Div 2;
  Case CamRot And 3 Of
    0 : Begin X := Rx; Y := Ry; End;
    1 : Begin X := Ry; Y := RotC - Rx; End;
    2 : Begin X := RotC - Rx; Y := RotC - Ry; End;
  Else
    Begin X := RotC - Ry; Y := Rx; End;
  End;
End;

{ direction (0 +x, 1 +y, 2 -x, 3 -y) apres la rotation de la camera }
Function RotDir(D : LongInt) : LongInt;
Begin
  RotDir := (D + CamRot) And 3;
End;

{ ---- texture d'un point (U, V en q) ---- }
Function TexAt(U, V : LongInt) : LongInt;
Var H, A, B, C, R, S : LongInt;
Begin
  Case TexId Of
    TX_GRASS :
      Begin
        H := Hash(U Div 6, V Div 6, 7);
        S := 3 + (H And 1);
        If (H And 15) = 0 Then S := 2;
        If (H And 31) = 5 Then S := 5;
        TexAt := Col(R_GRASS, S);
      End;
    TX_PARQUET :
      Begin
        R := V Div 16; If V < 0 Then Dec(R);
        A := U + R * 37; If A < 0 Then A := A + 64000;
        B := A Div 72;
        If ((V And 15) = 0) Or ((A Mod 72) = 0) Then TexAt := Col(TexRamp, 2)
        Else
        Begin
          S := 4 + (Hash(R, B, 3) Mod 3) - 1;
          If (Hash(U Div 3, R, 9) And 7) = 0 Then Dec(S);
          TexAt := Col(TexRamp, S);
        End;
      End;
    TX_TILES :
      Begin
        If ((U And 31) = 0) Or ((V And 31) = 0) Then TexAt := Col(R_GRAY, 6)
        Else If ((U And 31) = 1) Or ((V And 31) = 1) Then TexAt := Col(TexRamp, 7)
        Else TexAt := Col(TexRamp, 5 + (Hash(U Div 32, V Div 32, 5) And 1));
      End;
    TX_CHECK :
      Begin
        A := (U Div 32 + V Div 32 + 1000) And 1;
        If ((U And 31) = 0) Or ((V And 31) = 0) Then TexAt := Col(R_GRAY, 4)
        Else If A = 0 Then TexAt := Col(R_WHITE, 6) Else TexAt := Col(R_BLACK, 3);
      End;
    TX_CARPET :
      Begin
        H := Hash(U Div 2, V Div 2, 11);
        S := 4; If (H And 7) = 0 Then S := 3; If (H And 15) = 1 Then S := 5;
        TexAt := Col(TexRamp, S);
      End;
    TX_STONE :
      Begin
        A := U + 4 * ((V Div 20) And 1) * 6; B := V;
        If ((A Mod 24) < 2) Or ((B Mod 20) < 2) Then TexAt := Col(R_GRAY, 2)
        Else TexAt := Col(R_GRAY, 4 + (Hash(A Div 24, B Div 20, 13) Mod 3) - 1);
      End;
    TX_CONCRETE :
      Begin
        If ((U And 63) = 0) Or ((V And 63) = 0) Then TexAt := Col(R_GRAY, 4)
        Else If (Hash(U, V, 17) And 15) = 0 Then TexAt := Col(R_GRAY, 5)
        Else TexAt := Col(R_GRAY, 6);
      End;
    TX_ROAD :
      Begin
        H := Hash(U Div 2, V Div 2, 19);
        S := 3; If (H And 7) = 0 Then S := 2; If (H And 15) = 1 Then S := 4;
        TexAt := Col(R_ROAD, S);
      End;
    TX_WATER :
      Begin
        A := ISin(U * 9 + V * 5) + ISin(V * 13 - U * 3);
        S := 4 + A Div 12000;
        TexAt := Col(R_WATER, S);
      End;
    TX_SAND : TexAt := Col(R_SAND, 5 + (Hash(U Div 2, V Div 2, 23) And 1));
    TX_LINO :
      Begin
        A := (U Div 64 + V Div 64 + 1000) And 1;
        If ((U And 63) = 0) Or ((V And 63) = 0) Then TexAt := Col(TexRamp, 3)
        Else TexAt := Col(TexRamp, 5 + A);
      End;
    TX_PAINT :
      If V < 6 Then TexAt := Col(R_WOOD, 6 - Ord(V < 2) * 2)
      Else TexAt := Col(TexRamp, 5);
    TX_STRIPES :
      If V < 6 Then TexAt := Col(R_WOOD, 6 - Ord(V < 2) * 2)
      Else If ((U Div 10) And 1) = 0 Then TexAt := Col(TexRamp, 5) Else TexAt := Col(TexRamp, 6);
    TX_PANEL :
      If V < 56 Then
      Begin
        If (U Mod 16) = 0 Then TexAt := Col(R_WOODD, 3)
        Else If V > 52 Then TexAt := Col(R_WOODD, 6)
        Else TexAt := Col(R_WOODD, 4 + (Hash(U Div 16, 1, 29) And 1));
      End
      Else TexAt := Col(TexRamp, 5);
    TX_BRICK :
      Begin
        R := V Div 10; A := U + (R And 1) * 12;
        If ((V Mod 10) = 0) Or ((A Mod 24) = 0) Then TexAt := Col(R_GRAY, 5)
        Else TexAt := Col(R_BRICK, 4 + (Hash(A Div 24, R, 31) Mod 3) - 1);
      End;
    TX_WTILE :
      If ((U Mod 20) = 0) Or ((V Mod 20) = 0) Then TexAt := Col(R_WHITE, 7)
      Else If V < 60 Then TexAt := Col(TexRamp, 5) Else TexAt := Col(TexRamp, 6);
    TX_FLORAL :
      Begin
        If V < 6 Then TexAt := Col(R_WOOD, 6 - Ord(V < 2) * 2)
        Else
        Begin
          A := U Mod 24; B := (V + (U Div 24 And 1) * 12) Mod 24;
          If (AbsI(A - 12) + AbsI(B - 12)) < 3 Then TexAt := Col(R_PINK, 5)
          Else If (AbsI(A - 12) + AbsI(B - 12)) = 3 Then TexAt := Col(R_SAGE, 4)
          Else TexAt := Col(TexRamp, 6);
        End;
      End;
    TX_SIDING :
      If (V Mod 12) < 2 Then TexAt := Col(TexRamp, 3)
      Else If (V Mod 12) = 2 Then TexAt := Col(TexRamp, 6)
      Else TexAt := Col(TexRamp, 5);
    TX_STUCCO : TexAt := Col(TexRamp, 5 + (Hash(U Div 2, V Div 2, 37) And 1) - Ord((Hash(U, V, 41) And 15) = 0));
    TX_WOODG :
      Begin
        A := V + ISin(U * 6) Div 4096;
        S := 4; If (A And 7) = 0 Then S := 3; If (A And 7) = 4 Then S := 5;
        TexAt := Col(TexRamp, S);
      End;
    TX_FABRIC : If ((U + V) And 3) = 0 Then TexAt := Col(TexRamp, 3) Else TexAt := Col(TexRamp, 4);
    TX_COVER :
      If ((U Div 10) And 1) = 0 Then TexAt := Col(TexRamp, 4) Else TexAt := Col(R_WHITE, 5);
    TX_ROOF :
      Begin
        R := V Div 12; A := U + (R And 1) * 8;
        If (V Mod 12) < 2 Then TexAt := Col(TexRamp, 2)
        Else If (A Mod 16) = 0 Then TexAt := Col(TexRamp, 3)
        Else TexAt := Col(TexRamp, 4 + (Hash(A Div 16, R, 43) And 1));
      End;
    TX_HEDGE :
      Begin
        H := Hash(U Div 4, V Div 4, 47);
        TexAt := Col(R_FOLI, 3 + (H Mod 3));
      End;
    TX_DITHER : If ((U Div 4 + V Div 4) And 1) = 0 Then TexAt := Col(TexRamp, 4) Else TexAt := Col(TexRamp, 6);
  Else
    TexAt := TexCol;
  End;
End;

{ ---- polygone convexe a profondeur (sommets RVX..RVV, NV) ---- }
Procedure ZPolyR;
Var
  Sx, Sy : Array[0..7] Of LongInt;   { ecran x 16 }
  Dv : Array[0..7] Of LongInt;
  K, J, I0, I1, I2, MinY, MaxY, MinX, MaxX, Y, Yc, Xa, Xb, X1, X2, X, Xl, Xr : LongInt;
  CX1, CX2, CY1, CY2, D, Dd, U, Du, V, Dvv, Zi, Ti, C, Cz, Base : LongInt;
  Det, Best, Ad, Bd, Cd, Au, Bu, Cu, Av, Bv, Cv, X0r, Y0r, Xr1, Yr1, Xr2, Yr2, Fx : Real;
  UseTex : Boolean;
Begin
  If NV < 3 Then Exit;
  For K := 0 To NV - 1 Do
  Begin
    Sx[K] := OX * 16 + ((RVX[K] - RVY[K]) * Sc) Div 64;
    Sy[K] := OY * 16 + ((RVX[K] + RVY[K]) * Sc) Div 128 - ((RVZ[K] + ZLift) * Sc * 5) Div 256;
    Dv[K] := 2 * (RVX[K] + RVY[K]) + 1024 + ZBias;
  End;
  MinY := Sy[0]; MaxY := Sy[0]; MinX := Sx[0]; MaxX := Sx[0];
  For K := 1 To NV - 1 Do
  Begin
    If Sy[K] < MinY Then MinY := Sy[K];
    If Sy[K] > MaxY Then MaxY := Sy[K];
    If Sx[K] < MinX Then MinX := Sx[K];
    If Sx[K] > MaxX Then MaxX := Sx[K];
  End;
  { limites : decoupe de la cible et canevas }
  CX1 := MaxI(ClX1 + TOffX, 0); CX2 := MinI(ClX2 + TOffX, ZW - 1);
  CY1 := MaxI(ClY1 + TOffY, 0); CY2 := MinI(ClY2 + TOffY, ZH - 1);
  If (MaxX Div 16 < CX1) Or (MinX Div 16 > CX2) Or (MaxY Div 16 < CY1) Or (MinY Div 16 > CY2) Then Exit;
  { trois sommets du plus grand triangle }
  I0 := 0; I1 := 1; I2 := 2; Best := 0;
  For K := 0 To NV - 3 Do
    For J := K + 1 To NV - 2 Do
    Begin
      Det := (Sx[J] - Sx[K]) * 1.0 * (Sy[J + 1] - Sy[K]) - (Sx[J + 1] - Sx[K]) * 1.0 * (Sy[J] - Sy[K]);
      If Abs(Det) > Abs(Best) Then
      Begin
        Best := Det; I0 := K; I1 := J; I2 := J + 1;
      End;
    End;
  If Abs(Best) < 64.0 Then Exit;       { polygone vu par la tranche }
  Inc(NPoly);
  X0r := Sx[I0] / 16; Y0r := Sy[I0] / 16;
  Xr1 := Sx[I1] / 16 - X0r; Yr1 := Sy[I1] / 16 - Y0r;
  Xr2 := Sx[I2] / 16 - X0r; Yr2 := Sy[I2] / 16 - Y0r;
  Det := Xr1 * Yr2 - Xr2 * Yr1;
  Ad := ((Dv[I1] - Dv[I0]) * Yr2 - (Dv[I2] - Dv[I0]) * Yr1) / Det;
  Bd := (Xr1 * (Dv[I2] - Dv[I0]) - Xr2 * (Dv[I1] - Dv[I0])) / Det;
  Cd := Dv[I0] - Ad * X0r - Bd * Y0r;
  UseTex := TexId <> TX_SOLID;
  Au := 0; Bu := 0; Cu := 0; Av := 0; Bv := 0; Cv := 0;
  If UseTex Then
  Begin
    Au := ((RVU[I1] - RVU[I0]) * Yr2 - (RVU[I2] - RVU[I0]) * Yr1) / Det;
    Bu := (Xr1 * (RVU[I2] - RVU[I0]) - Xr2 * (RVU[I1] - RVU[I0])) / Det;
    Cu := RVU[I0] - Au * X0r - Bu * Y0r;
    Av := ((RVV[I1] - RVV[I0]) * Yr2 - (RVV[I2] - RVV[I0]) * Yr1) / Det;
    Bv := (Xr1 * (RVV[I2] - RVV[I0]) - Xr2 * (RVV[I1] - RVV[I0])) / Det;
    Cv := RVV[I0] - Av * X0r - Bv * Y0r;
  End;
  Dd := Round(Ad * 256); Du := Round(Au * 256); Dvv := Round(Av * 256);
  C := ShadeT[Clamp(ShAdj + 3, 0, 6), TexCol];
  Y := MaxI((MinY + 8) Div 16, CY1);
  While (Y <= MaxY Div 16) And (Y <= CY2) Do
  Begin
    Yc := Y * 16 + 8;
    Xl := 999999; Xr := -999999;
    For K := 0 To NV - 1 Do
    Begin
      J := K + 1; If J = NV Then J := 0;
      If ((Sy[K] <= Yc) And (Sy[J] > Yc)) Or ((Sy[J] <= Yc) And (Sy[K] > Yc)) Then
      Begin
        X := Sx[K] + ((Sx[J] - Sx[K]) * (Yc - Sy[K])) Div (Sy[J] - Sy[K]);
        If X < Xl Then Xl := X;
        If X > Xr Then Xr := X;
      End;
    End;
    If Xl <= Xr Then
    Begin
      X1 := (Xl + 7) Div 16; X2 := (Xr - 8) Div 16;
      If Xl < 0 Then X1 := 0;
      If X1 < CX1 Then X1 := CX1;
      If X2 > CX2 Then X2 := CX2;
      If X1 <= X2 Then
      Begin
        Fx := X1 + 0.5;
        D := Round((Ad * Fx + Bd * (Y + 0.5) + Cd) * 256);
        If UseTex Then
        Begin
          U := Round((Au * Fx + Bu * (Y + 0.5) + Cu) * 256);
          V := Round((Av * Fx + Bv * (Y + 0.5) + Cv) * 256);
        End
        Else Begin U := 0; V := 0; End;
        Zi := Y * ZW + X1;
        Base := RowA(Y - TOffY) - TOffX;
        For X := X1 To X2 Do
        Begin
          Cz := D Div 256;
          If (ZTest = 0) Or (Cz >= (ZB^[Zi] And ZMASK)) Then
          Begin
            If UseTex Then Ti := ShadeT[Clamp(ShAdj + 3, 0, 6), TexAt(U Div 256, V Div 256)] Else Ti := C;
            TgtP^[Base + X] := LutCur[Ti];
            If ZWrite <> 0 Then
            Begin
              ZB^[Zi] := Clamp(Cz, 0, ZMASK) Or ZBits;
              If IdOn <> 0 Then IdB^[Zi] := CurId;
            End;
          End;
          D := D + Dd;
          If UseTex Then Begin U := U + Du; V := V + Dvv; End;
          Inc(Zi);
        End;
      End;
    End;
    Inc(Y);
  End;
End;

{ quadrilatere dans l'espace tourne }
Procedure ZQuadR(X1, Y1, Z1, X2, Y2, Z2, X3, Y3, Z3, X4, Y4, Z4 : LongInt);
Begin
  NV := 4;
  RVX[0] := X1; RVY[0] := Y1; RVZ[0] := Z1;
  RVX[1] := X2; RVY[1] := Y2; RVZ[1] := Z2;
  RVX[2] := X3; RVY[2] := Y3; RVZ[2] := Z3;
  RVX[3] := X4; RVY[3] := Y4; RVZ[3] := Z4;
  ZPolyR;
End;

{ boite alignee sur les axes de l'espace tourne : dessus, face +x (a
  droite, ombree) et face +y (a gauche) }
Procedure ZBoxR(X1, Y1, Z1, X2, Y2, Z2, TxTop, TxSide : LongInt);
Var T, Sv : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  Sv := ShAdj;
  { dessus }
  TexId := TxTop; ShAdj := Sv + 1;
  NV := 4;
  RVX[0] := X1; RVY[0] := Y1; RVZ[0] := Z2; RVU[0] := X1; RVV[0] := Y1;
  RVX[1] := X2; RVY[1] := Y1; RVZ[1] := Z2; RVU[1] := X2; RVV[1] := Y1;
  RVX[2] := X2; RVY[2] := Y2; RVZ[2] := Z2; RVU[2] := X2; RVV[2] := Y2;
  RVX[3] := X1; RVY[3] := Y2; RVZ[3] := Z2; RVU[3] := X1; RVV[3] := Y2;
  ZPolyR;
  If Z2 > Z1 Then
  Begin
    TexId := TxSide;
    { face +y (gauche) }
    ShAdj := Sv;
    RVX[0] := X1; RVY[0] := Y2; RVZ[0] := Z2; RVU[0] := X1; RVV[0] := Z2;
    RVX[1] := X2; RVY[1] := Y2; RVZ[1] := Z2; RVU[1] := X2; RVV[1] := Z2;
    RVX[2] := X2; RVY[2] := Y2; RVZ[2] := Z1; RVU[2] := X2; RVV[2] := Z1;
    RVX[3] := X1; RVY[3] := Y2; RVZ[3] := Z1; RVU[3] := X1; RVV[3] := Z1;
    ZPolyR;
    { face +x (droite) }
    ShAdj := Sv - 2;
    RVX[0] := X2; RVY[0] := Y1; RVZ[0] := Z2; RVU[0] := Y1; RVV[0] := Z2;
    RVX[1] := X2; RVY[1] := Y2; RVZ[1] := Z2; RVU[1] := Y2; RVV[1] := Z2;
    RVX[2] := X2; RVY[2] := Y2; RVZ[2] := Z1; RVU[2] := Y2; RVV[2] := Z1;
    RVX[3] := X2; RVY[3] := Y1; RVZ[3] := Z1; RVU[3] := Y1; RVV[3] := Z1;
    ZPolyR;
  End;
  ShAdj := Sv;
End;

{ boite dans le monde (q, non tournee) }
Procedure ZBoxW(X1, Y1, Z1, X2, Y2, Z2, TxTop, TxSide : LongInt);
Var Ax, Ay, Bx, By : LongInt;
Begin
  RotQ(X1, Y1, Ax, Ay); RotQ(X2, Y2, Bx, By);
  ZBoxR(Ax, Ay, Z1, Bx, By, Z2, TxTop, TxSide);
End;

{ ---- objets : coordonnees locales en unites (wu), avant rotation ---- }

Procedure ObjSet(Tx, Ty, R, W, H : LongInt);
Begin
  ObX := Tx * QT; ObY := Ty * QT; ObR := R And 3; ObLW := W * 16; ObLH := H * 16;
End;

{ local (wu) -> monde (q) }
Procedure LocW(Lx, Ly : LongInt; Var X, Y : LongInt);
Begin
  Case ObR Of
    0 : Begin X := ObX + Lx * 4; Y := ObY + Ly * 4; End;
    1 : Begin X := ObX + (ObLH - Ly) * 4; Y := ObY + Lx * 4; End;
    2 : Begin X := ObX + (ObLW - Lx) * 4; Y := ObY + (ObLH - Ly) * 4; End;
  Else
    Begin X := ObX + Ly * 4; Y := ObY + (ObLW - Lx) * 4; End;
  End;
End;

Procedure LocR(Lx, Ly : LongInt; Var Rx, Ry : LongInt);
Var X, Y : LongInt;
Begin
  LocW(Lx, Ly, X, Y);
  RotQ(X, Y, Rx, Ry);
End;

{ boite locale (wu), texture Tx et rampe Rp (Tx = TX_SOLID : couleur
  moyenne de la rampe) }
Procedure OBoxT(X1, Y1, Z1, X2, Y2, Z2, Tx, Rp : LongInt);
Var Ax, Ay, Bx, By : LongInt;
Begin
  LocR(X1, Y1, Ax, Ay); LocR(X2, Y2, Bx, By);
  TexRamp := Rp; TexCol := Col(Rp, 4);
  ZBoxR(Ax, Ay, Z1 * 4, Bx, By, Z2 * 4, Tx, Tx);
End;

Procedure OBox(X1, Y1, Z1, X2, Y2, Z2, Rp : LongInt);
Begin
  OBoxT(X1, Y1, Z1, X2, Y2, Z2, TX_SOLID, Rp);
End;

{ boite d'une couleur de rampe precise (teinte S) }
Procedure OBoxS(X1, Y1, Z1, X2, Y2, Z2, Rp, S : LongInt);
Var Ax, Ay, Bx, By : LongInt;
Begin
  LocR(X1, Y1, Ax, Ay); LocR(X2, Y2, Bx, By);
  TexRamp := Rp; TexCol := Col(Rp, S);
  ZBoxR(Ax, Ay, Z1 * 4, Bx, By, Z2 * 4, TX_SOLID, TX_SOLID);
End;

{ face visible ? direction locale (0 +x, 1 +y, 2 -x, 3 -y) }
Function FaceVis(Ld : LongInt) : Boolean;
Var D : LongInt;
Begin
  D := (Ld + ObR + CamRot) And 3;
  FaceVis := D <= 1;
End;

Function FaceShade(Ld : LongInt) : LongInt;
Begin
  If ((Ld + ObR + CamRot) And 3) = 0 Then FaceShade := -2 Else FaceShade := 0;
End;

{ rectangle vertical sur le plan local y = Ly (normale +y si Dir = 1,
  -y si Dir = 3), de x1 a x2 et de z1 a z2 ; couleur C (deja teintee) }
Procedure OPanY(X1, X2, Z1, Z2, Ly, Dir, C : LongInt);
Var Ax, Ay, Bx, By, Sb : LongInt;
Begin
  If Not FaceVis(Dir) Then Exit;
  LocR(X1, Ly, Ax, Ay); LocR(X2, Ly, Bx, By);
  Sb := ZBias; ZBias := ZBias + 3;
  TexId := TX_SOLID; TexCol := C; ShAdj := FaceShade(Dir);
  ZQuadR(Ax, Ay, Z2 * 4, Bx, By, Z2 * 4, Bx, By, Z1 * 4, Ax, Ay, Z1 * 4);
  ZBias := Sb; ShAdj := 0;
End;

{ rectangle vertical sur le plan local x = Lx (Dir 0 : +x, 2 : -x) }
Procedure OPanX(Y1, Y2, Z1, Z2, Lx, Dir, C : LongInt);
Var Ax, Ay, Bx, By, Sb : LongInt;
Begin
  If Not FaceVis(Dir) Then Exit;
  LocR(Lx, Y1, Ax, Ay); LocR(Lx, Y2, Bx, By);
  Sb := ZBias; ZBias := ZBias + 3;
  TexId := TX_SOLID; TexCol := C; ShAdj := FaceShade(Dir);
  ZQuadR(Ax, Ay, Z2 * 4, Bx, By, Z2 * 4, Bx, By, Z1 * 4, Ax, Ay, Z1 * 4);
  ZBias := Sb; ShAdj := 0;
End;

{ rectangle horizontal local a la hauteur Zh }
Procedure OTop(X1, Y1, X2, Y2, Zh, C : LongInt);
Var Ax, Ay, Bx, By, Cx, Cy, Dx, Dy, Sb : LongInt;
Begin
  LocR(X1, Y1, Ax, Ay); LocR(X2, Y1, Bx, By); LocR(X2, Y2, Cx, Cy); LocR(X1, Y2, Dx, Dy);
  Sb := ZBias; ZBias := ZBias + 3;
  TexId := TX_SOLID; TexCol := C; ShAdj := 0;
  ZQuadR(Ax, Ay, Zh * 4, Bx, By, Zh * 4, Cx, Cy, Zh * 4, Dx, Dy, Zh * 4);
  ZBias := Sb;
End;

{ ---- primitives a profondeur dans l'espace de l'ecran (canevas) ---- }

Procedure ZSpan(Y, X1, X2, D, C : LongInt);
Var X, Zi, Base : LongInt;
Begin
  If (Y < MaxI(ClY1 + TOffY, 0)) Or (Y > MinI(ClY2 + TOffY, ZH - 1)) Then Exit;
  X1 := MaxI(X1, MaxI(ClX1 + TOffX, 0)); X2 := MinI(X2, MinI(ClX2 + TOffX, ZW - 1));
  If X1 > X2 Then Exit;
  Zi := Y * ZW + X1;
  Base := RowA(Y - TOffY) - TOffX;
  C := LutCur[C];
  For X := X1 To X2 Do
  Begin
    If (ZTest = 0) Or (D >= (ZB^[Zi] And ZMASK)) Then
    Begin
      TgtP^[Base + X] := C;
      If ZWrite <> 0 Then
      Begin
        ZB^[Zi] := D Or ZBits;
        If IdOn <> 0 Then IdB^[Zi] := CurId;
      End;
    End;
    Inc(Zi);
  End;
End;

Procedure ZPixel(X, Y, D, C : LongInt);
Begin
  ZSpan(Y, X, X, D, C);
End;

{ disque plein (rayon en points) }
Procedure ZDisc(Cx, Cy, R, D, C : LongInt);
Var Dy, W : LongInt;
Begin
  If R <= 0 Then
  Begin
    ZSpan(Cy, Cx, Cx, D, C);
    Exit;
  End;
  For Dy := -R To R Do
  Begin
    W := ISqrt(R * R + R - Dy * Dy);
    ZSpan(Cy + Dy, Cx - W, Cx + W, D, C);
  End;
End;

{ ellipse pleine }
Procedure ZOval(Cx, Cy, Rx, Ry, D, C : LongInt);
Var Dy, W : LongInt;
Begin
  If Ry <= 0 Then
  Begin
    ZSpan(Cy, Cx - Rx, Cx + Rx, D, C);
    Exit;
  End;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    ZSpan(Cy + Dy, Cx - W, Cx + W, D, C);
  End;
End;

{ ellipse ombree (lumiere en haut a gauche), rampe R }
Procedure ZBall(Cx, Cy, Rx, Ry, D, R, Base : LongInt);
Var Dy, Dx, W, S, Dd : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    For Dx := -W To W Do
    Begin
      Dd := (Dx * 4 Div Rx) + (Dy * 4 Div Ry);
      S := Clamp(Base - Dd Div 2, 0, 7);
      ZSpan(Cy + Dy, Cx + Dx, Cx + Dx, D, Col(R, S));
    End;
  End;
End;

{ trait epais (W points) a profondeur interpolee }
Procedure ZThick(X1, Y1, X2, Y2, W, D1, D2, C : LongInt);
Var N, K, X, Y, H, D : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  H := W Div 2;
  For K := 0 To N Do
  Begin
    X := X1 + (X2 - X1) * K Div N; Y := Y1 + (Y2 - Y1) * K Div N;
    D := D1 + (D2 - D1) * K Div N;
    If W <= 1 Then ZSpan(Y, X, X, D, C)
    Else
    Begin
      ZSpan(Y - H, X - H, X - H + W - 1, D, C);
      If W > 2 Then ZSpan(Y - H + W - 1, X - H, X - H + W - 1, D, C);
      If W > 1 Then ZSpan(Y - H + 1, X - H, X - H + W - 1, D, C);
      If W > 3 Then ZSpan(Y - H + 2, X - H, X - H + W - 1, D, C);
      If W > 4 Then ZSpan(Y - H + 3, X - H, X - H + W - 1, D, C);
    End;
  End;
End;

{ membre arrondi : trait epais ombre (bord gauche clair, droit sombre) }
Procedure ZLimb(X1, Y1, X2, Y2, W, D1, D2, R, S : LongInt);
Begin
  ZThick(X1, Y1, X2, Y2, W, D1, D2, Col(R, S));
  If W >= 3 Then
  Begin
    ZThick(X1 - W Div 2 + 1, Y1, X2 - W Div 2 + 1, Y2, 1, D1 + 1, D2 + 1, Col(R, S + 1));
    ZThick(X1 + (W - 1) Div 2, Y1, X2 + (W - 1) Div 2, Y2, 1, D1 + 1, D2 + 1, Col(R, S - 2));
  End;
End;

{ triangle plein a profondeur constante (points du canevas) }
Procedure ZTri(X1, Y1, X2, Y2, X3, Y3, D, C : LongInt);
Var Y, Xa, Xb, T : LongInt;
Begin
  If Y2 < Y1 Then Begin T := Y1; Y1 := Y2; Y2 := T; T := X1; X1 := X2; X2 := T; End;
  If Y3 < Y1 Then Begin T := Y1; Y1 := Y3; Y3 := T; T := X1; X1 := X3; X3 := T; End;
  If Y3 < Y2 Then Begin T := Y2; Y2 := Y3; Y3 := T; T := X2; X2 := X3; X3 := T; End;
  If Y3 = Y1 Then
  Begin
    ZSpan(Y1, MinI(X1, MinI(X2, X3)), MaxI(X1, MaxI(X2, X3)), D, C);
    Exit;
  End;
  For Y := Y1 To Y3 Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then
    Begin
      If Y2 = Y1 Then Xb := X2 Else Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1);
    End
    Else
    Begin
      If Y3 = Y2 Then Xb := X2 Else Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2);
    End;
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    ZSpan(Y, Xa, Xb, D, C);
  End;
End;

Procedure ZQuadS(X1, Y1, X2, Y2, X3, Y3, X4, Y4, D, C : LongInt);
Begin
  ZTri(X1, Y1, X2, Y2, X3, Y3, D, C);
  ZTri(X1, Y1, X3, Y3, X4, Y4, D, C);
End;

{ rayon (wu) -> points a l'ecran }
Function RPx(R : LongInt) : LongInt;
Begin
  RPx := (R * Sc) Div 256;
End;

{ cylindre vertical local : centre (Cx, Cy) en wu, rayon R (wu),
  hauteurs Z1..Z2 (wu), rampe Rp, teinte S du dessus }
Procedure OCyl(Cx, Cy, R, Z1, Z2, Rp, S : LongInt);
Var Wx, Wy, Rx, Ry, Ax, Ay, Bx, By, Dc, Ex, Ey, X, H, Yt, Yb, T, Sh, Dd, Hq, K : LongInt;
Begin
  LocW(Cx, Cy, Wx, Wy);
  RotQ(Wx, Wy, Rx, Ry);
  ProjR(Rx, Ry, Z1 * 4); Ax := PSx; Ay := PSy; Dc := PD;
  ProjR(Rx, Ry, Z2 * 4); Bx := PSx; By := PSy;
  Ex := MaxI(1, (R * Sc * 181) Div 32768); Ey := MaxI(1, (R * Sc * 90) Div 32768);
  Dc := Dc + ZBias;
  { flanc }
  If Z2 > Z1 Then
    For X := -Ex To Ex Do
    Begin
      T := ISqrt(MaxI(0, Ex * Ex - X * X) * 256) Div 16;   { demi-ouverture en x (sur Ex) }
      H := Ey * T Div MaxI(1, Ex);
      Yt := By + H; Yb := Ay + H;
      Sh := S - 1 - (X * 3) Div MaxI(1, Ex);
      Dd := Dc + (R * 11 * T) Div MaxI(1, Ex);
      For K := Yt To Yb Do ZSpan(K, Ax + X, Ax + X, Dd, Col(Rp, Sh));
    End;
  { dessus : disque horizontal (profondeur selon y) }
  Hq := 4096 Div MaxI(1, Sc);
  For K := -Ey To Ey Do
  Begin
    H := Ex * ISqrt(Ey * Ey * 256 - K * K * 256 + Ey * 16) Div (Ey * 16);
    ZSpan(By + K, Bx - H, Bx + H, Dc + 2 + K * Hq, Col(Rp, S));
  End;
End;

{ disque horizontal local (assiette, tapis rond, plaque) }
Procedure ODisc(Cx, Cy, R, Zh, C : LongInt);
Var Wx, Wy, Rx, Ry, Ex, Ey, H, K, Hq, Dc : LongInt;
Begin
  LocW(Cx, Cy, Wx, Wy);
  RotQ(Wx, Wy, Rx, Ry);
  ProjR(Rx, Ry, Zh * 4); Dc := PD + ZBias + 3;
  Ex := MaxI(1, (R * Sc * 181) Div 32768); Ey := MaxI(1, (R * Sc * 90) Div 32768);
  Hq := 4096 Div MaxI(1, Sc);
  For K := -Ey To Ey Do
  Begin
    H := Ex * ISqrt(Ey * Ey * 256 - K * K * 256 + Ey * 16) Div (Ey * 16);
    ZSpan(PSy + K, PSx - H, PSx + H, Dc + K * Hq, C);
  End;
End;

{ boule ombree locale (feuillage, abat-jour, tete) }
Procedure OBall(Cx, Cy, Cz, R, Rp, S : LongInt);
Var Wx, Wy, Rx, Ry, E : LongInt;
Begin
  LocW(Cx, Cy, Wx, Wy);
  RotQ(Wx, Wy, Rx, Ry);
  ProjR(Rx, Ry, Cz * 4);
  E := MaxI(1, (R * Sc * 150) Div 32768);
  ZBall(PSx, PSy, E, E, PD + ZBias + R * 6, Rp, S);
End;

{ trait local (pieds de chaise, cadres) ; epaisseur W en wu }
Procedure OLine(X1, Y1, Z1, X2, Y2, Z2, W, C : LongInt);
Var Wx, Wy, Rx, Ry, Ax, Ay, Ad, Px : LongInt;
Begin
  LocW(X1, Y1, Wx, Wy); RotQ(Wx, Wy, Rx, Ry); ProjR(Rx, Ry, Z1 * 4);
  Ax := PSx; Ay := PSy; Ad := PD + ZBias + 2;
  LocW(X2, Y2, Wx, Wy); RotQ(Wx, Wy, Rx, Ry); ProjR(Rx, Ry, Z2 * 4);
  Px := MaxI(1, (W * Sc) Div 256);
  ZThick(Ax, Ay, PSx, PSy, Px, Ad, PD + ZBias + 2, C);
End;

{ ombre douce au sol sous un objet ou un Viveo (ellipse assombrie) }
Procedure GroundShadow(X, Y, R : LongInt);
Var Rx, Ry, Ex, Ey, K, H, Xx, Zi, Base, Yy : LongInt;
Begin
  RotQ(X, Y, Rx, Ry); ProjR(Rx, Ry, 0);
  Ex := MaxI(2, (R * Sc * 181) Div 32768); Ey := MaxI(1, (R * Sc * 90) Div 32768);
  For K := -Ey To Ey Do
  Begin
    Yy := PSy + K;
    If (Yy < MaxI(ClY1 + TOffY, 0)) Or (Yy > MinI(ClY2 + TOffY, ZH - 1)) Then Continue;
    H := Ex * ISqrt(Ey * Ey * 256 - K * K * 256 + Ey * 16) Div (Ey * 16);
    Base := RowA(Yy - TOffY) - TOffX;
    For Xx := MaxI(PSx - H, MaxI(ClX1 + TOffX, 0)) To MinI(PSx + H, MinI(ClX2 + TOffX, ZW - 1)) Do
    Begin
      Zi := Yy * ZW + Xx;
      If (ZB^[Zi] And ZMASK) <= PD + 40 + ZBias Then TgtP^[Base + Xx] := DarkT[TgtP^[Base + Xx]];
    End;
  End;
End;

{ ==================================================================== }
{ Partie 6 : tables du jeu                                              }
{ ==================================================================== }

Const
  { ---- besoins (0..100, gardes en centiemes) ---- }
  N_FAIM = 0; N_CONFORT = 1; N_VESSIE = 2; N_ENERGIE = 3; N_HYGIENE = 4; N_DIVERT = 5; N_SOCIAL = 6; N_ENVIR = 7;
  NNEED = 8;
  NeedName : Array[0..NNEED - 1] Of String[15] = ('Faim', 'Confort', 'Vessie', #144'nergie', 'Hygi'#138'ne',
    'Divertissement', 'Social', 'Environnement');
  { baisse par heure virtuelle (cahier) ; l'environnement suit la piece }
  NeedDecay : Array[0..NNEED - 1] Of LongInt = (6, 3, 8, 5, 4, 5, 3, 0);
  { poids dans l'humeur }
  NeedWeight : Array[0..NNEED - 1] Of LongInt = (3, 1, 3, 3, 2, 2, 2, 1);
  MoodName : Array[0..4] Of String[11] = ('Mis'#130'rable', 'Malheureux', 'Normal', 'Heureux', 'Excellent');

  { ---- personnalite : cinq axes de 0 a 10, 25 points ---- }
  P_SOIGNEUX = 0; P_EXTRA = 1; P_ACTIF = 2; P_JOUEUR = 3; P_GENTIL = 4;
  NPERS = 5;
  PersLo : Array[0..NPERS - 1] Of String[10] = ('N'#130'gligent', 'Timide', 'Paresseux', 'S'#130'rieux', 'Grincheux');
  PersHi : Array[0..NPERS - 1] Of String[10] = ('Soigneux', 'Extraverti', 'Actif', 'Joueur', 'Gentil');

  { ---- signes astrologiques (profils de 25 points) ---- }
  NSIGN = 12;
  SignName : Array[0..NSIGN - 1] Of String[11] = ('B'#130'lier', 'Taureau', 'G'#130'meaux', 'Cancer', 'Lion',
    'Vierge', 'Balance', 'Scorpion', 'Sagittaire', 'Capricorne', 'Verseau', 'Poissons');
  SignDesc : Array[0..NSIGN - 1] Of String[28] = ('dynamique et sociable', 'stable et confortable',
    'sociable et joueur', 'sensible et r'#130'serv'#130, 'extraverti et '#130'nergique', 'ordonn'#130' et s'#130'rieux',
    'sociable et '#130'quilibr'#130, 'intense et d'#130'termin'#130, 'actif et joueur', 's'#130'rieux et disciplin'#130,
    'ind'#130'pendant et sociable', 'sensible et imaginatif');
  SignPers : Array[0..NSIGN - 1, 0..NPERS - 1] Of LongInt = (
    (5, 8, 7, 3, 2), (7, 3, 2, 5, 8), (3, 8, 4, 8, 2), (6, 2, 3, 5, 9), (4, 10, 6, 3, 2), (9, 2, 6, 2, 6),
    (5, 7, 2, 5, 6), (6, 5, 8, 3, 3), (2, 6, 7, 8, 2), (8, 3, 7, 1, 6), (4, 6, 4, 7, 4), (3, 4, 3, 7, 8));

  { ---- aspirations ---- }
  A_FAMILLE = 0; A_FORTUNE = 1; A_SAVOIR = 2; A_POPULAR = 3; A_AMOUR = 4; A_GRANDIR = 5;
  NASP = 6;
  AspName : Array[0..NASP - 1] Of String[12] = ('Famille', 'Fortune', 'Connaissance', 'Popularit'#130, 'Amour',
    'Grandir');
  AspDesc : Array[0..NASP - 1] Of String[44] = ('fonder une famille et la voir grandir',
    'gagner beaucoup de Vivors et bien vivre', 'apprendre, comprendre et tout savoir',
    'avoir beaucoup d''amis et '#136'tre aim'#130, 'vivre de grandes histoires d''amour',
    'grandir, jouer et apprendre (enfants)');

  { ---- competences (0..10) ---- }
  SK_CUISINE = 0; SK_MECA = 1; SK_CHARISME = 2; SK_PHYSIQUE = 3; SK_LOGIQUE = 4; SK_CREATIV = 5; SK_NETTOY = 6;
  NSKILL = 7;
  SkillName : Array[0..NSKILL - 1] Of String[11] = ('Cuisine', 'M'#130'canique', 'Charisme', 'Physique', 'Logique',
    'Cr'#130'ativit'#130, 'Nettoyage');

  { ---- ages ---- }
  AG_BEBE = 0; AG_BAMBIN = 1; AG_ENFANT = 2; AG_ADO = 3; AG_ADULTE = 4; AG_AINE = 5;
  NAGE = 6;
  AgeName : Array[0..NAGE - 1] Of String[10] = ('B'#130'b'#130, 'Bambin', 'Enfant', 'Adolescent', 'Adulte', 'A'#140'n'#130);
  AgeDays : Array[0..NAGE - 1] Of LongInt = (3, 4, 8, 15, 29, 21);
  { taille relative (sur 100) et hauteur du corps en unites }
  AgeScale : Array[0..NAGE - 1] Of LongInt = (34, 48, 66, 90, 100, 96);

  { ---- relations ---- }
  RelName : Array[0..6] Of String[14] = ('Ennemi jur'#130, 'Ennemi', 'Antipathie', 'Connaissance', 'Camarade', 'Ami',
    'Meilleur ami');
  LoveName : Array[0..5] Of String[14] = ('', 'Attirance', 'Amoureux', 'Fianc'#130, 'Mari'#130, 'Ancien conjoint');
  LV_NONE = 0; LV_CRUSH = 1; LV_LOVE = 2; LV_ENGAGED = 3; LV_MARRIED = 4; LV_EX = 5;

  { ---- jours ---- }
  DayName : Array[0..6] Of String[8] = ('Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche');
  DayShort : Array[0..6] Of String[3] = ('Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim');

  { ---- carrieres (dix echelons) ---- }
  CA_AFFAIRES = 0; CA_CRIME = 1; CA_CUISINE = 2; CA_ORDRE = 3; CA_MEDECINE = 4; CA_MILITAIRE = 5;
  CA_POLITIQUE = 6; CA_SCIENCES = 7; CA_SPORT = 8; CA_FLEMMARD = 9; CA_INFO = 10; CA_ECOLE = 11;
  NCAR = 12;
  CarName : Array[0..NCAR - 1] Of String[20] = ('Affaires', 'Criminalit'#130, 'Cuisine', 'Forces de l''ordre',
    'M'#130'decine', 'Militaire', 'Politique', 'Sciences', 'Sport', 'Flemmard', 'Informatique', #144'cole');
  CarTitle : Array[0..NCAR * 10 - 1] Of String[38] = (
    'Commis de bureau', 'Assistant administratif', 'Agent commercial', 'Charg'#130' de client'#138'le',
    'Chef de rayon', 'Directeur des ventes', 'Directeur r'#130'gional', 'Vice-pr'#130'sident',
    'Pr'#130'sident-directeur g'#130'n'#130'ral', 'Magnat de la finance',
    'Guetteur', 'Pickpocket', 'Receleur', 'Cambrioleur', 'Faussaire', 'Escroc', 'Contrebandier',
    'Chef de bande', 'Parrain du quartier', 'Cerveau du crime',
    'Plongeur', 'Commis de cuisine', 'Cuisinier de cantine', 'Pizzaiolo', 'Cuisinier', 'Chef de partie',
    'Sous-chef', 'Chef cuisinier', 'Chef '#130'toil'#130, 'Grand chef international',
    'Agent de s'#130'curit'#130, 'Cadet de police', 'Patrouilleur', 'Agent de police', 'Sergent', 'Enqu'#136'teur',
    'Lieutenant', 'Capitaine', 'Commandant', 'Chef de la police',
    'Aide-soignant', 'Ambulancier', 'Infirmier', 'Interne', 'M'#130'decin r'#130'sident', 'M'#130'decin g'#130'n'#130'raliste',
    'Sp'#130'cialiste', 'Chirurgien', 'Chef de service', 'Directeur de l''h'#147'pital',
    'Recrue', 'Soldat', 'Caporal', 'Sergent-chef', 'Adjudant', 'Lieutenant', 'Capitaine', 'Colonel',
    'G'#130'n'#130'ral', 'Chef d'''#130'tat-major',
    'B'#130'n'#130'vole de campagne', 'Attach'#130' parlementaire', 'Conseiller municipal', 'Maire adjoint', 'Maire',
    'D'#130'put'#130, 'S'#130'nateur', 'Ministre', 'Premier ministre', 'Chef d'''#144'tat',
    'Aide de laboratoire', 'Technicien de laboratoire', 'Assistant de recherche', 'Chercheur', 'Biochimiste',
    'Physicien', 'Chef de projet', 'Directeur de recherche', 'Laur'#130'at d''un grand prix', 'G'#130'nie de la science',
    'Ramasseur de balles', 'Joueur amateur', 'Rempla'#135'ant', 'Joueur titulaire', 'Joueur vedette',
    'Capitaine d'''#130'quipe', 'Joueur international', 'Champion', 'Entra'#140'neur-vedette', 'L'#130'gende du sport',
    'Promeneur de chiens', 'Laveur de voitures', 'Vendeur de journaux', 'Vendeur de rue', 'Musicien de rue',
    'Animateur de soir'#130'es', 'Disc-jockey', 'Artiste branch'#130, 'Gourou du bien-'#136'tre', 'Rentier oisif',
    'Technicien informatique', 'Technicien de soutien', 'Programmeur junior', 'Programmeur',
    'Analyste-programmeur', 'Programmeur senior', 'Architecte logiciel', 'Chef technique',
    'Directeur informatique', 'Pr'#130'sident d''entreprise technologique',
    #144'colier', #144'colier', #144'colier', 'Coll'#130'gien', 'Coll'#130'gien', 'Lyc'#130'en', 'Lyc'#130'en', 'Lyc'#130'en',
    'Lyc'#130'en', 'Lyc'#130'en');
  { titres au feminin (meme ordre que CarTitle) }
  CarTitleF : Array[0..NCAR * 10 - 1] Of String[38] = (
    'Commis de bureau', 'Assistante administrative', 'Agente commerciale', 'Charg'#130'e de client'#138'le', 'Cheffe de rayon', 'Directrice des ventes', 'Directrice r'#130'gionale', 'Vice-pr'#130'sidente', 'Pr'#130'sidente-directrice g'#130'n'#130'rale', 'Magnate de la finance',
    'Guetteuse', 'Pickpocket', 'Receleuse', 'Cambrioleuse', 'Faussaire', 'Escroc', 'Contrebandi'#138're', 'Cheffe de bande', 'Marraine du quartier', 'Cerveau du crime',
    'Plongeuse', 'Commis de cuisine', 'Cuisini'#138're de cantine', 'Pizzaiola', 'Cuisini'#138're', 'Cheffe de partie', 'Sous-cheffe', 'Cheffe cuisini'#138're', 'Cheffe '#130'toil'#130'e', 'Grande cheffe internationale',
    'Agente de s'#130'curit'#130, 'Cadette de police', 'Patrouilleuse', 'Agente de police', 'Sergente', 'Enqu'#136'teuse', 'Lieutenante', 'Capitaine', 'Commandante', 'Cheffe de la police',
    'Aide-soignante', 'Ambulanci'#138're', 'Infirmi'#138're', 'Interne', 'M'#130'decin r'#130'sidente', 'M'#130'decin g'#130'n'#130'raliste', 'Sp'#130'cialiste', 'Chirurgienne', 'Cheffe de service', 'Directrice de l''h'#147'pital',
    'Recrue', 'Soldate', 'Caporale', 'Sergente-cheffe', 'Adjudante', 'Lieutenante', 'Capitaine', 'Colonelle', 'G'#130'n'#130'rale', 'Cheffe d'''#130'tat-major',
    'B'#130'n'#130'vole de campagne', 'Attach'#130'e parlementaire', 'Conseill'#138're municipale', 'Maire adjointe', 'Maire', 'D'#130'put'#130'e', 'S'#130'natrice', 'Ministre', 'Premi'#138're ministre', 'Cheffe d'''#144'tat',
    'Aide de laboratoire', 'Technicienne de laboratoire', 'Assistante de recherche', 'Chercheuse', 'Biochimiste', 'Physicienne', 'Cheffe de projet', 'Directrice de recherche', 'Laur'#130'ate d''un grand prix', 'G'#130'nie de la science',
    'Ramasseuse de balles', 'Joueuse amateur', 'Rempla'#135'ante', 'Joueuse titulaire', 'Joueuse vedette', 'Capitaine d'''#130'quipe', 'Joueuse internationale', 'Championne', 'Entra'#140'neuse-vedette', 'L'#130'gende du sport',
    'Promeneuse de chiens', 'Laveuse de voitures', 'Vendeuse de journaux', 'Vendeuse de rue', 'Musicienne de rue', 'Animatrice de soir'#130'es', 'Disc-jockey', 'Artiste branch'#130'e', 'Gourou du bien-'#136'tre', 'Renti'#138're oisive',
    'Technicienne informatique', 'Technicienne de soutien', 'Programmeuse junior', 'Programmeuse', 'Analyste-programmeuse', 'Programmeuse senior', 'Architecte logicielle', 'Cheffe technique', 'Directrice informatique', 'Pr'#130'sidente d''entreprise technologique',
    #144'coli'#138're', #144'coli'#138're', #144'coli'#138're', 'Coll'#130'gienne', 'Coll'#130'gienne', 'Lyc'#130'enne', 'Lyc'#130'enne', 'Lyc'#130'enne', 'Lyc'#130'enne', 'Lyc'#130'enne');
  { salaire de base par echelon (Informatique, V$ par jour) et facteur }
  SalBase : Array[0..9] Of LongInt = (120, 180, 250, 350, 450, 600, 800, 1000, 1500, 2500);
  CarFactor : Array[0..NCAR - 1] Of LongInt = (100, 95, 85, 95, 110, 90, 100, 105, 100, 70, 100, 0);
  CarStart : Array[0..NCAR - 1] Of LongInt = (9, 21, 16, 7, 8, 6, 9, 9, 10, 11, 9, 8);
  CarHours : Array[0..NCAR - 1] Of LongInt = (8, 6, 7, 8, 8, 8, 8, 7, 7, 6, 8, 7);
  { jours de travail : bit 0 lundi ... bit 6 dimanche }
  CarDays : Array[0..NCAR - 1] Of LongInt = ($1F, $1F, $7C, $1F, $1E, $1F, $1F, $1F, $3E, $2A, $1F, $1F);
  CarSk1 : Array[0..NCAR - 1] Of LongInt = (SK_CHARISME, SK_PHYSIQUE, SK_CUISINE, SK_PHYSIQUE, SK_LOGIQUE,
    SK_PHYSIQUE, SK_CHARISME, SK_LOGIQUE, SK_PHYSIQUE, SK_CREATIV, SK_LOGIQUE, SK_LOGIQUE);
  CarSk2 : Array[0..NCAR - 1] Of LongInt = (SK_LOGIQUE, SK_CREATIV, SK_CREATIV, SK_LOGIQUE, SK_MECA, SK_MECA,
    SK_CREATIV, SK_MECA, SK_CHARISME, SK_CHARISME, SK_MECA, SK_CREATIV);
  { conditions pour passer de l'echelon L a L + 1 }
  ReqSk1 : Array[0..9] Of LongInt = (0, 1, 2, 3, 4, 5, 6, 7, 8, 10);
  ReqSk2 : Array[0..9] Of LongInt = (0, 0, 1, 1, 2, 3, 4, 5, 6, 10);
  ReqFr : Array[0..9] Of LongInt = (0, 0, 0, 1, 1, 2, 2, 3, 3, 10);

  { ---- categories du catalogue ---- }
  CT_SEAT = 0; CT_BED = 1; CT_SURF = 2; CT_APPL = 3; CT_PLUMB = 4; CT_ELEC = 5; CT_HOBBY = 6; CT_DECO = 7;
  CT_LIGHT = 8; CT_OUT = 9; CT_MISC = 10; CT_NONE = 11;
  NCAT = 11;
  CatName : Array[0..NCAT - 1] Of String[18] = ('Assises', 'Lits', 'Surfaces', #144'lectrom'#130'nager', 'Plomberie',
    #144'lectronique', 'Loisirs et savoir', 'D'#130'coration', #144'clairage', 'Ext'#130'rieur', 'Divers');
  { pieces (catalogue par piece) }
  RM_CUIS = 1; RM_SDB = 2; RM_CHAM = 4; RM_SALON = 8; RM_BUREAU = 16; RM_EXT = 32; RM_DIV = 64;
  NROOMK = 7;
  RoomKName : Array[0..NROOMK - 1] Of String[13] = ('Cuisine', 'Salle de bain', 'Chambre', 'Salon', 'Bureau',
    'Ext'#130'rieur', 'Divers');

  { ---- drapeaux des objets ---- }
  OF_SEAT = 1; OF_BED = 2; OF_SURF = 4; OF_WALL = 8; OF_FLAT = 16; OF_OUT = 32; OF_LIGHT = 64; OF_TWO = 128;
  OF_IN = 256; OF_NOSELL = 512; OF_DYN = 1024; OF_BREAK = 2048; OF_DIRTY = 4096; OF_ONTOP = 8192;
  OF_OUTONLY = 16384;

  { ---- interactions ---- }
  IX_NONE = 0; IX_SIT = 1; IX_NAP = 2; IX_SLEEP = 3; IX_SNACK = 4; IX_COOK = 5; IX_EAT = 6; IX_TOILET = 7;
  IX_SHOWER = 8; IX_BATH = 9; IX_WASHH = 10; IX_DISHES = 11; IX_TV = 12; IX_PLAYPC = 13; IX_JOBPC = 14;
  IX_DANCE = 15; IX_READ = 16; IX_STCOOK = 17; IX_STMECA = 18; IX_STCLEAN = 19; IX_CHESS = 20; IX_PIANO = 21;
  IX_PAINT = 22; IX_STARS = 23; IX_WORKOUT = 24; IX_SPEECH = 25; IX_TRASH = 26; IX_CLEAN = 27; IX_REPAIR = 28;
  IX_BILLS = 29; IX_WORK = 30; IX_ADMIRE = 31; IX_PIZZA = 32; IX_PHONE = 33; IX_NEWS = 34; IX_SCHOOL = 35;
  IX_SELLART = 36; IX_GOTO = 37; IX_EATPIZ = 38; IX_IDLE = 39;
  { phase 2a : actions sur un objet (devoirs, gateau, lit double, arche,
    telephone, tombe) }
  IX_HOMEW = 40; IX_CAKE = 41; IX_TRYBABY = 42; IX_WEDDING = 43; IX_INVITE = 44; IX_ADOPT = 45; IX_MOURN = 46;
  IX_GREET = 47; IX_TALK = 48; IX_COMPL = 49; IX_JOKE = 50; IX_GIFT = 51; IX_KISS = 52; IX_COMFORT = 53;
  IX_INSULT = 54; IX_ARGUE = 55; IX_FIGHT = 56; IX_BETRAY = 57;
  { phase 2a : amour, soins des bebes et des bambins, visiteurs }
  IX_FLIRT = 58; IX_HOLD = 59; IX_PROPOSE = 60; IX_MOVEIN = 61; IX_BREAKUP = 62; IX_DIVORCE = 63;
  IX_FEED = 64; IX_CHANGE = 65; IX_ROCK = 66; IX_TWALK = 67; IX_TTALK = 68; IX_TPOTTY = 69; IX_GOODBYE = 70;
  { phase 2b : actions sur un objet (feu, piscine, terrains communautaires) }
  IX_EXTING = 71; IX_SWIM = 72; IX_MEDIT = 73; IX_HEAL = 74; IX_EXHIB = 75; IX_SWING = 76; IX_PICNIC = 77;
  IX_EATOUT = 78; IX_CALL = 79; IX_LEARN = 80; IX_GOHOME = 81;
  IX_OBJ2 = 71;                 { premiere action d'objet apres les actions sociales }
  NIX = 82;
  IX_SOC0 = 47;
  IX_SHIFT1 = 7;                { decalage des anciens numeros sociaux (fichiers VIV1) }
  IxName : Array[0..NIX - 1] Of String[30] = ('', 'S''asseoir', 'Faire une sieste', 'Dormir', 'Prendre une collation', 'Pr'#130'parer un repas',
    'Manger', 'Utiliser les toilettes', 'Prendre une douche', 'Prendre un bain', 'Se laver les mains', 'Faire la vaisselle',
    'Regarder la t'#130'l'#130'vision', 'Jouer '#133' l''ordinateur', 'Chercher un emploi', 'Danser', 'Lire pour le plaisir', #144'tudier la cuisine',
    #144'tudier la m'#130'canique', #144'tudier le nettoyage', 'Jouer aux '#130'checs', 'Jouer du piano', 'Peindre une toile', 'Observer les '#130'toiles',
    'S''entra'#140'ner', 'S''exercer au discours', 'Vider la poubelle', 'Nettoyer', 'R'#130'parer', 'Payer les factures',
    'Aller au travail', 'Admirer', 'Commander une pizza', 'Bavarder au t'#130'l'#130'phone', 'Lire les offres d''emploi', 'Aller '#133' l'''#130'cole',
    'Vendre la toile', 'Aller ici', 'Manger une part de pizza', 'Fl'#131'ner', 'Faire ses devoirs', 'Souffler les bougies',
    'Essayer d''avoir un b'#130'b'#130, 'Se marier', 'Inviter un ami', 'Adopter un enfant', 'Se recueillir', 'Saluer',
    'Discuter', 'Complimenter', 'Raconter une blague', 'Offrir un cadeau', 'Embrasser', 'R'#130'conforter',
    'Insulter', 'Se disputer', 'Se battre', 'Trahir', 'Flirter', 'Tenir la main',
    'Demander en mariage', 'Proposer d''emm'#130'nager', 'Rompre', 'Divorcer', 'Donner le biberon', 'Changer la couche',
    'Bercer', 'Apprendre '#133' marcher', 'Apprendre '#133' parler', 'Apprendre le pot', 'Dire au revoir',
    #144'teindre le feu', 'Nager', 'Se recueillir en silence', 'Se faire soigner', 'Regarder l''exposition',
    'Jouer sur la balan'#135'oire', 'Pique-niquer', 'Manger au caf'#130, 'Appeler...', 'Suivre la le'#135'on', 'Rentrer '#133' la maison');
  { besoin principal et gain (dixiemes de point par minute virtuelle) }
  IxNeed1 : Array[0..NIX - 1] Of LongInt = (-1, N_CONFORT, N_ENERGIE, N_ENERGIE, N_FAIM, -1, N_FAIM, N_VESSIE, N_HYGIENE, N_HYGIENE, N_HYGIENE, -1, N_DIVERT, N_DIVERT, -1, N_DIVERT, N_DIVERT, -1, -1, -1,
    N_DIVERT, N_DIVERT, N_DIVERT, N_DIVERT, -1, -1, -1, -1, -1, -1, -1, N_DIVERT, -1, N_SOCIAL, -1, -1, -1, -1, N_FAIM, -1,
    -1, -1, N_SOCIAL, N_SOCIAL, N_SOCIAL, -1, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL,
    N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL, N_SOCIAL,
    -1, N_DIVERT, N_CONFORT, N_ENERGIE, N_DIVERT, N_DIVERT, N_FAIM, N_FAIM, -1, N_DIVERT, -1);
  IxRate1 : Array[0..NIX - 1] Of LongInt = (0, 40, 17, 33, 30, 0, 40, 200, 120, 100, 50, 0, 50, 45, 0, 40, 25, 0, 0, 0,
    30, 35, 20, 35, 0, 0, 0, 0, 0, 0, 0, 10, 0, 30, 0, 0, 0, 0, 40, 0,
    0, 0, 30, 20, 10, 0, 5, 20, 30, 40, 40, 50, 60, 40, 10, 10, 10, 0, 30, 40,
    50, 30, 0, 0, 20, 10, 30, 20, 30, 20, 10,
    0, 40, 25, 20, 35, 60, 40, 50, 0, 15, 0);
  IxNeed2 : Array[0..NIX - 1] Of LongInt = (-1, -1, N_CONFORT, N_CONFORT, -1, -1, -1, N_CONFORT, -1, N_CONFORT, -1, -1, N_CONFORT, -1, -1, N_SOCIAL, -1, -1, -1, -1,
    N_SOCIAL, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, N_ENVIR, -1, N_DIVERT, -1, -1, -1, -1, -1, -1,
    -1, -1, N_DIVERT, N_DIVERT, -1, -1, -1, -1, N_DIVERT, -1, N_DIVERT, -1, -1, -1, -1, -1, -1, -1, N_DIVERT, N_CONFORT,
    -1, -1, -1, -1, -1, -1, N_DIVERT, N_DIVERT, -1, -1, -1,
    -1, N_HYGIENE, N_DIVERT, N_CONFORT, -1, N_SOCIAL, N_SOCIAL, N_SOCIAL, -1, -1, -1);
  IxRate2 : Array[0..NIX - 1] Of LongInt = (0, 0, 20, 30, 0, 0, 0, 10, 0, 30, 0, 0, 15, 0, 0, 10, 0, 0, 0, 0,
    15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 30, 0, 10, 0, 0, 0, 0, 0, 0,
    0, 0, 30, 20, 0, 0, 0, 0, 20, 0, 30, 0, 0, 0, 0, 0, 0, 0, 20, 10,
    0, 0, 0, 0, 0, 0, 10, 10, 0, 0, 0,
    0, 10, 15, 20, 0, 15, 20, 15, 0, 0, 0);
  IxSkill : Array[0..NIX - 1] Of LongInt = (-1, -1, -1, -1, -1, SK_CUISINE, -1, -1, -1, -1, -1, SK_NETTOY, -1, -1, -1, SK_PHYSIQUE, -1, SK_CUISINE, SK_MECA, SK_NETTOY,
    SK_LOGIQUE, SK_CREATIV, SK_CREATIV, SK_LOGIQUE, SK_PHYSIQUE, SK_CHARISME, -1, SK_NETTOY, SK_MECA, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    SK_LOGIQUE, -1, -1, -1, -1, -1, -1, -1, SK_CHARISME, SK_CHARISME, SK_CHARISME, -1, -1, -1, -1, -1, -1, -1, SK_CHARISME, -1,
    SK_CHARISME, -1, -1, -1, -1, -1, -1, -1, SK_CHARISME, -1, -1,
    -1, SK_PHYSIQUE, -1, -1, SK_LOGIQUE, SK_PHYSIQUE, -1, -1, -1, SK_LOGIQUE, -1);
  { duree normale (minutes virtuelles) }
  IxDur : Array[0..NIX - 1] Of LongInt = (0, 40, 120, 480, 6, 25, 18, 5, 10, 18, 3, 6, 60, 60, 20, 30, 40, 60, 60, 60,
    60, 50, 90, 60, 45, 40, 3, 12, 30, 2, 0, 5, 3, 25, 10, 0, 2, 0, 12, 10,
    45, 3, 30, 30, 5, 5, 20, 1, 15, 2, 3, 2, 2, 4, 2, 6, 4, 2, 3, 4,
    3, 2, 3, 3, 10, 6, 12, 20, 20, 20, 1,
    8, 45, 30, 60, 30, 30, 25, 20, 2, 40, 1);
  { animation }
  AN_STAND = 0; AN_WALK = 1; AN_SIT = 2; AN_LIE = 3; AN_EAT = 4; AN_SHOWER = 5; AN_TOILET = 6; AN_WATCH = 7;
  AN_TALK = 8; AN_DANCE = 9; AN_COOK = 10; AN_READ = 11; AN_PIANO = 12; AN_PAINT = 13; AN_LIFT = 14;
  AN_CLEAN = 15; AN_REPAIR = 16; AN_JOY = 17; AN_ANGRY = 18; AN_WAVE = 19; AN_KISS = 20; AN_PHONE = 21;
  AN_TELESC = 22; AN_TYPE = 23; AN_BATH = 24; AN_WASH = 25; AN_MIRROR = 26; AN_FIGHT = 27; AN_FAINT = 28;
  AN_GIFT = 29; AN_LAUGH = 30; AN_SAD = 31; AN_FRIDGE = 32; AN_CHESS = 33; AN_EATST = 34;
  IxAnim : Array[0..NIX - 1] Of LongInt = (AN_STAND, AN_SIT, AN_LIE, AN_LIE, AN_FRIDGE, AN_COOK, AN_EAT, AN_TOILET, AN_SHOWER, AN_BATH, AN_WASH, AN_WASH, AN_WATCH, AN_TYPE, AN_TYPE, AN_DANCE, AN_READ, AN_READ, AN_READ, AN_READ,
    AN_CHESS, AN_PIANO, AN_PAINT, AN_TELESC, AN_LIFT, AN_MIRROR, AN_CLEAN, AN_CLEAN, AN_REPAIR, AN_READ, AN_WALK, AN_STAND, AN_PHONE, AN_PHONE, AN_READ, AN_WALK, AN_JOY, AN_WALK, AN_EATST, AN_STAND,
    AN_READ, AN_JOY, AN_LIE, AN_STAND, AN_PHONE, AN_PHONE, AN_SAD, AN_WAVE, AN_TALK, AN_TALK, AN_LAUGH, AN_GIFT, AN_KISS, AN_TALK, AN_ANGRY, AN_ANGRY, AN_FIGHT, AN_TALK, AN_LAUGH, AN_KISS,
    AN_GIFT, AN_TALK, AN_ANGRY, AN_ANGRY, AN_GIFT, AN_CLEAN, AN_GIFT, AN_GIFT, AN_TALK, AN_TALK, AN_WAVE,
    AN_CLEAN, AN_BATH, AN_SIT, AN_LIE, AN_STAND, AN_DANCE, AN_EATST, AN_EATST, AN_PHONE, AN_READ, AN_WALK);
  { effet sur la relation quotidienne (interactions sociales) }
  IxRel : Array[0..NIX - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 3, 5, 8, 5, -5, -8, -20, -30, 4, 5,
    10, 3, -25, -40, 3, 2, 4, 3, 3, 2, 1,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  { gout de chaque personnalite : poids des axes (soigneux, extraverti,
    actif, joueur, gentil) ; un poids positif aime le cote haut }
  IxPers : Array[0..NIX - 1, 0..4] Of LongInt = ((0, 0, 0, 0, 0), (0, 0, -1, 0, 0), (0, 0, -2, 0, 0), (0, 0, 0, 0, 0), (0, 0, -1, 0, 0), (1, 0, 1, 0, 0),
    (0, 0, 0, 0, 0), (0, 0, 0, 0, 0), (2, 0, 0, 0, 0), (1, 0, -1, 0, 0), (2, 0, 0, 0, 0), (3, 0, 1, 0, 0),
    (0, 0, -2, 1, 0), (0, -1, -1, 2, 0), (0, 0, 1, -1, 0), (0, 2, 2, 2, 0), (1, -1, -1, -2, 0), (1, 0, 0, -2, 0),
    (0, 0, 0, -2, 0), (2, 0, 0, -1, 0), (0, 0, 0, -3, 0), (0, 0, 0, 1, 0), (0, -1, 0, 1, 0), (0, -1, 0, -2, 0),
    (0, 0, 3, 0, 0), (0, 2, 0, -1, 0), (3, 0, 1, 0, 0), (3, 0, 1, 0, 0), (1, 0, 1, -1, 0), (2, 0, 0, -1, 0),
    (0, 0, 0, 0, 0), (1, 0, -1, 0, 0), (0, 0, -2, 1, 0), (0, 3, 0, 0, 1), (0, 0, 0, -1, 0), (0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0), (0, 0, 0, 0, 0), (0, 0, -1, 0, 0), (0, 0, -1, 0, 0), (1, 0, 0, -1, 0), (0, 1, 0, 1, 0),
    (0, 1, 0, 1, 1), (0, 1, 0, 0, 1), (0, 3, 0, 0, 1), (0, 0, 0, 0, 2), (0, -1, 0, -1, 1), (0, 2, 0, 0, 1),
    (0, 3, 0, 0, 1), (0, 1, 0, 0, 2), (0, 1, 0, 3, 0), (0, 0, 0, 0, 2), (0, 1, 0, 1, 1), (0, 0, 0, 0, 3),
    (0, 0, 0, 0, -3), (0, 0, 0, 0, -3), (0, 0, 1, 0, -4), (0, 0, 0, 0, -4), (0, 2, 0, 2, 0), (0, 1, 0, 0, 2),
    (0, 1, 0, 0, 1), (0, 1, 0, 0, 1), (0, 0, 0, 0, -2), (0, 0, 0, 0, -3), (1, 0, 0, 0, 2), (2, 0, 0, -1, 1),
    (0, 0, 0, 0, 3), (0, 0, 1, 0, 2), (0, 2, 0, 0, 1), (1, 0, 0, 0, 1), (0, 0, 0, 0, 0),
    (0, 0, 1, 0, 1), (0, 0, 2, 1, 0), (1, -1, -1, -2, 1), (0, 0, 0, 0, 0), (1, -1, 0, -1, 0), (0, 1, 2, 3, 0),
    (0, 2, 0, 1, 1), (0, 2, 0, 0, 0), (0, 0, 0, 0, 0), (1, 0, 0, -2, 0), (0, 0, 0, 0, 0));
  { gout de chaque aspiration (famille, fortune, connaissance, popularite,
    amour, grandir) }
  IxAsp : Array[0..NIX - 1, 0..5] Of LongInt = ((0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (2, 0, 1, 0, 0, 0),
    (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (1, 0, 0, 0, 0, 0),
    (0, 0, -1, 0, 0, 1), (0, 0, 0, 0, 0, 2), (0, 4, 0, 0, 0, 0), (0, 0, 0, 2, 1, 1), (0, 0, 2, 0, 0, 1), (1, 1, 3, 0, 0, 0),
    (0, 1, 3, 0, 0, 0), (0, 1, 3, 0, 0, 0), (0, 0, 3, 0, 0, 1), (0, 0, 2, 1, 0, 1), (0, 2, 2, 0, 0, 1), (0, 0, 3, 0, 0, 1),
    (0, 1, 1, 1, 1, 0), (0, 1, 0, 3, 0, 0), (0, 0, 0, 0, 0, 0), (1, 0, 0, 0, 0, 0), (0, 1, 1, 0, 0, 0), (0, 1, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 3, 1, 0), (0, 4, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0),
    (0, 4, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0), (0, 0, 2, 0, 0, 3), (1, 0, 0, 1, 0, 2),
    (4, 0, 0, 0, 3, 0), (3, 0, 0, 1, 4, 0), (0, 0, 0, 3, 1, 1), (4, 0, 0, 0, 0, 0), (1, 0, 0, 0, 1, 0), (1, 0, 0, 2, 0, 0),
    (2, 0, 0, 2, 1, 1), (1, 0, 0, 2, 2, 0), (1, 0, 0, 3, 1, 2), (1, 0, 0, 2, 2, 0), (1, 0, 0, 0, 4, 0), (3, 0, 0, 1, 1, 0),
    (-2, 0, 0, -2, -2, 0), (-2, 0, 0, -2, -2, 0), (-3, 0, 0, -3, -3, 0), (-3, 0, 0, -3, -3, 0), (0, 0, 0, 2, 4, 0), (2, 0, 0, 0, 4, 0),
    (4, 0, 0, 0, 4, 0), (3, 0, 0, 0, 3, 0), (-3, 0, 0, -1, -3, 0), (-4, 0, 0, -1, -3, 0), (4, 0, 0, 0, 0, 0), (3, 0, 0, 0, 0, 0),
    (4, 0, 0, 0, 1, 0), (4, 0, 1, 0, 0, 0), (4, 0, 1, 0, 0, 0), (3, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0),
    (1, 0, 0, 0, 0, 0), (0, 0, 0, 1, 0, 2), (2, 0, 1, 0, 1, 0), (0, 0, 0, 0, 0, 0), (0, 0, 3, 0, 0, 1), (0, 0, 0, 0, 0, 3),
    (2, 0, 0, 1, 1, 1), (0, 1, 0, 2, 1, 0), (0, 0, 0, 0, 0, 0), (0, 0, 2, 0, 0, 3), (0, 0, 0, 0, 0, 0));

  { ---- objets ---- }
  OB_NONE = 0; OB_CHAIR = 1; OB_ARMCH = 2; OB_SOFA = 3; OB_BED1 = 4; OB_BED2 = 5; OB_CRIB = 6; OB_TABLE = 7;
  OB_COUNTER = 8; OB_DESK = 9; OB_COFFEE = 10; OB_NIGHT = 11; OB_FRIDGE = 12; OB_STOVE = 13; OB_TOILET = 14;
  OB_SHOWER = 15; OB_BATH = 16; OB_SINK = 17; OB_KSINK = 18; OB_TV = 19; OB_PC = 20; OB_STEREO = 21; OB_PHONE = 22;
  OB_BOOKS = 23; OB_CHESS = 24; OB_PIANO = 25; OB_EASEL = 26; OB_SCOPE = 27; OB_GYM = 28; OB_MIRROR = 29;
  OB_PLANT = 30; OB_PAINTING = 31; OB_RUG = 32; OB_LAMP = 33; OB_WLAMP = 34; OB_TREE = 35; OB_FLOWERS = 36;
  OB_TRASH = 37; OB_MAILBOX = 38; OB_BENCH = 39; OB_DRESSER = 40; OB_CLOCK = 41; OB_AQUA = 42; OB_HEDGE = 43;
  OB_PINE = 44; OB_PLATE = 45; OB_PUDDLE = 46; OB_NEWS = 47; OB_PIZZA = 48; OB_GRAVE = 49;
  OB_CAKE = 50; OB_ARCH = 51; OB_URN = 52;
  { phase 2b : escalier, evenements, piscine, terrains communautaires }
  OB_STAIRS = 53; OB_FIRE = 54; OB_SMOKE = 55; OB_ALARM = 56; OB_POOL = 57; OB_LADDER = 58; OB_ASH = 59;
  OB_SOUVENIR = 60; OB_SATDEB = 61; OB_PEW = 62; OB_ALTAR = 63; OB_HOSPBED = 64; OB_EXHIB = 65; OB_SCULPT = 66;
  OB_BOARD = 67; OB_SWING = 68; OB_PICNIC = 69; OB_CAFECTR = 70; OB_METRO = 71; OB_BUSSTOP = 72;
  NOBJ = 73;
  ObName : Array[0..NOBJ - 1] Of String[26] = ('', 'Chaise en pin', 'Fauteuil club', 'Canap'#130' Confort', 'Lit simple',
    'Lit double', 'Berceau', 'Table de cuisine', 'Comptoir', 'Bureau d'''#130'colier',
    'Table basse', 'Table de nuit', 'R'#130'frig'#130'rateur', 'Cuisini'#138're', 'Toilette',
    'Douche', 'Baignoire', 'Lavabo', #144'vier de cuisine', 'T'#130'l'#130'vision',
    'Ordinateur', 'Cha'#140'ne st'#130'r'#130'o', 'T'#130'l'#130'phone', 'Biblioth'#138'que', #144'chiquier',
    'Piano droit', 'Chevalet', 'T'#130'lescope', 'Appareil d''exercice', 'Miroir sur pied',
    'Plante verte', 'Tableau', 'Tapis '#133' motifs', 'Lampe sur pied', 'Applique murale',
    #144'rable', 'Massif de fleurs', 'Poubelle', 'Bo'#140'te aux lettres', 'Banc de jardin',
    'Commode', 'Horloge murale', 'Aquarium', 'Haie', 'Sapin',
    'Assiette sale', 'Flaque d''eau', 'Journal', 'Bo'#140'te de pizza', 'Pierre tombale',
    'G'#131'teau d''anniversaire', 'Arche de mariage', 'Urne fun'#130'raire',
    'Escalier droit', 'Feu', 'D'#130'tecteur de fum'#130'e', 'Alarme antivol', 'Piscine', #144'chelle de piscine',
    'D'#130'bris calcin'#130's', 'Souvenir de l''espace', 'Morceau de satellite', 'Banc d'''#130'glise', 'Autel fleuri',
    'Lit d''h'#147'pital', 'Vitrine d''exposition', 'Sculpture moderne', 'Tableau noir', 'Balan'#135'oire',
    'Table de pique-nique', 'Comptoir du caf'#130, 'Entr'#130'e de m'#130'tro', 'Abribus');
  ObPrice : Array[0..NOBJ - 1] Of LongInt = (0, 80, 250, 400, 300, 700, 200, 200, 140, 180, 120, 60, 600, 500, 250, 400, 800, 150, 250, 450,
    1200, 300, 50, 300, 250, 1500, 350, 600, 450, 120, 60, 200, 150, 120, 80, 250, 80, 50, 0, 150,
    250, 90, 400, 40, 200, 0, 0, 0, 0, 0, 60, 350, 0,
    900, 0, 50, 250, 2500, 120, 0, 400, 150, 300, 600, 900, 500, 800, 200, 350, 300, 700, 0, 0);
  ObCat : Array[0..NOBJ - 1] Of LongInt = (CT_NONE, CT_SEAT, CT_SEAT, CT_SEAT, CT_BED, CT_BED, CT_BED, CT_SURF, CT_SURF, CT_SURF, CT_SURF, CT_SURF, CT_APPL, CT_APPL, CT_PLUMB, CT_PLUMB, CT_PLUMB, CT_PLUMB, CT_PLUMB, CT_ELEC,
    CT_ELEC, CT_ELEC, CT_ELEC, CT_HOBBY, CT_HOBBY, CT_HOBBY, CT_HOBBY, CT_HOBBY, CT_HOBBY, CT_HOBBY, CT_DECO, CT_DECO, CT_DECO, CT_LIGHT, CT_LIGHT, CT_OUT, CT_OUT, CT_MISC, CT_NONE, CT_OUT,
    CT_SURF, CT_DECO, CT_DECO, CT_OUT, CT_OUT, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_MISC, CT_OUT, CT_NONE,
    CT_NONE, CT_NONE, CT_MISC, CT_MISC, CT_OUT, CT_OUT, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_NONE, CT_OUT, CT_OUT, CT_NONE, CT_NONE, CT_NONE);
  ObRoom : Array[0..NOBJ - 1] Of LongInt = (0, RM_CUIS + RM_SALON, RM_SALON + RM_BUREAU, RM_SALON, RM_CHAM, RM_CHAM, RM_CHAM, RM_CUIS, RM_CUIS, RM_BUREAU + RM_CHAM, RM_SALON, RM_CHAM, RM_CUIS, RM_CUIS, RM_SDB, RM_SDB, RM_SDB, RM_SDB, RM_CUIS, RM_SALON,
    RM_BUREAU, RM_SALON, RM_SALON + RM_BUREAU, RM_BUREAU + RM_SALON, RM_BUREAU, RM_SALON, RM_BUREAU, RM_EXT + RM_BUREAU, RM_DIV + RM_CHAM, RM_SDB + RM_CHAM, RM_DIV + RM_SALON, RM_DIV + RM_SALON, RM_SALON + RM_CHAM, RM_DIV + RM_SALON, RM_DIV, RM_EXT, RM_EXT, RM_CUIS + RM_DIV, 0, RM_EXT,
    RM_CHAM, RM_CUIS + RM_SALON, RM_SALON, RM_EXT, RM_EXT, 0, 0, 0, 0, 0, RM_CUIS + RM_DIV, RM_EXT, 0,
    0, 0, RM_CUIS + RM_DIV, RM_DIV, RM_EXT, RM_EXT, 0, 0, 0, 0, 0, 0, 0, 0, 0, RM_EXT, RM_EXT, 0, 0, 0);
  ObW : Array[0..NOBJ - 1] Of LongInt = (1, 1, 1, 2, 1, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1,
    1, 1, 1, 1, 2, 2, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 3, 1, 1, 1, 1, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2);
  ObH : Array[0..NOBJ - 1] Of LongInt = (1, 1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    3, 1, 1, 1, 3, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1);
  ObBeauty : Array[0..NOBJ - 1] Of LongInt = (0, 0, 1, 1, 0, 2, 1, 0, 0, 0, 1, 0, 0, 0, -1, 0, 1, 0, 0, 0,
    0, 0, 0, 1, 1, 3, 1, 1, 0, 1, 2, 3, 2, 1, 1, 3, 2, -1, 0, 1,
    1, 1, 3, 1, 2, -3, -3, -1, -1, 0, 1, 3, 0,
    1, -5, 0, 0, 3, 0, -4, 3, -1, 1, 2, 0, 3, 4, 0, 2, 1, 1, 0, 0);
  { qualite (sur 100) : multiplie les gains des besoins }
  ObQual : Array[0..NOBJ - 1] Of LongInt = (0, 60, 85, 100, 80, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100,
    100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 70,
    100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100,
    100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100, 100);
  ObFlags : Array[0..NOBJ - 1] Of LongInt = (0, OF_SEAT + OF_IN, OF_SEAT + OF_IN, OF_SEAT + OF_IN + OF_TWO, OF_BED + OF_IN, OF_BED + OF_IN + OF_TWO, OF_BED + OF_IN, OF_SURF, OF_SURF, OF_SURF, OF_SURF, OF_SURF, OF_BREAK, OF_BREAK + OF_DIRTY, OF_IN + OF_DIRTY + OF_BREAK, OF_IN + OF_DIRTY + OF_BREAK, OF_IN + OF_DIRTY, OF_DIRTY, OF_DIRTY + OF_SURF, OF_BREAK,
    OF_IN + OF_BREAK, OF_BREAK, 0, 0, OF_IN + OF_TWO, OF_IN, 0, OF_OUT, OF_IN, 0, 0, OF_WALL, OF_FLAT, OF_LIGHT, OF_WALL + OF_LIGHT, OF_OUT + OF_OUTONLY, OF_OUT + OF_OUTONLY, OF_OUT, OF_OUT + OF_OUTONLY + OF_NOSELL, OF_SEAT + OF_IN + OF_TWO + OF_OUT,
    OF_SURF, OF_WALL, 0, OF_OUT + OF_OUTONLY, OF_OUT + OF_OUTONLY, OF_DYN + OF_ONTOP, OF_DYN + OF_FLAT, OF_DYN + OF_FLAT + OF_OUT, OF_DYN + OF_ONTOP, OF_DYN + OF_OUT, OF_ONTOP, OF_OUT, OF_IN,
    0, OF_DYN, OF_WALL, OF_WALL, OF_OUT + OF_OUTONLY, OF_OUT + OF_OUTONLY, 0, 0, OF_OUT, OF_SEAT + OF_TWO, 0, OF_BED,
    0, 0, 0, OF_OUT, OF_OUT + OF_TWO, OF_TWO, OF_OUT, OF_OUT);
  { interactions offertes par l'objet }
  ObIx1 : Array[0..NOBJ - 1] Of LongInt = (0, IX_SIT, IX_SIT, IX_SIT, IX_SLEEP, IX_SLEEP, IX_NAP, 0, 0, IX_HOMEW, 0, 0, IX_SNACK, IX_COOK, IX_TOILET, IX_SHOWER, IX_BATH, IX_WASHH, IX_DISHES, IX_TV,
    IX_PLAYPC, IX_DANCE, IX_PHONE, IX_READ, IX_CHESS, IX_PIANO, IX_PAINT, IX_STARS, IX_WORKOUT, IX_SPEECH, IX_ADMIRE, IX_ADMIRE, 0, 0, 0, IX_ADMIRE, IX_ADMIRE, IX_TRASH, IX_BILLS, IX_SIT,
    0, 0, IX_ADMIRE, 0, 0, IX_DISHES, IX_CLEAN, IX_NEWS, IX_EATPIZ, IX_MOURN, IX_CAKE, IX_WEDDING, IX_MOURN,
    0, IX_EXTING, 0, 0, IX_SWIM, 0, IX_CLEAN, IX_ADMIRE, IX_ADMIRE, IX_MEDIT, IX_WEDDING, IX_HEAL, IX_EXHIB, IX_EXHIB,
    IX_LEARN, IX_SWING, IX_PICNIC, IX_EATOUT, IX_GOHOME, IX_GOHOME);
  ObIx2 : Array[0..NOBJ - 1] Of LongInt = (0, 0, 0, IX_NAP, IX_NAP, IX_NAP, 0, 0, 0, 0, 0, 0, IX_COOK, 0, IX_CLEAN, IX_CLEAN, IX_CLEAN, IX_CLEAN, IX_CLEAN, IX_REPAIR,
    IX_JOBPC, IX_REPAIR, IX_PIZZA, IX_STCOOK, 0, 0, IX_SELLART, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, IX_SIT, IX_MEDIT, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  ObIx3 : Array[0..NOBJ - 1] Of LongInt = (0, 0, 0, 0, 0, IX_TRYBABY, 0, 0, 0, 0, 0, 0, IX_REPAIR, IX_REPAIR, IX_REPAIR, IX_REPAIR, 0, 0, 0, 0,
    IX_REPAIR, 0, IX_INVITE, IX_STMECA, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  ObIx4 : Array[0..NOBJ - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    IX_HOMEW, 0, IX_ADOPT, IX_STCLEAN, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  ObDesc : Array[0..NOBJ - 1] Of String[48] = ('', 'Confort +3/min. Pour manger '#133' table.', 'Confort +4/min. Cuir patin'#130'.', 'Confort +5/min, sieste. Deux places.', #144'nergie +8 par demi-heure.',
    #144'nergie +10 par demi-heure. Deux places.', 'Pour les b'#130'b'#130's et les bambins.', 'Quatre couverts.', 'Plan de travail en stratifi'#130'.', 'Petit bureau en pin.',
    'Ch'#136'ne massif.', 'Avec tiroir.', 'Collations, repas. Nourriture.', 'Repas chauds. Attention au feu !', 'Vessie +20/min.',
    'Hygi'#138'ne +12/min.', 'Hygi'#138'ne +10/min, confort.', 'Se laver les mains.', 'Faire la vaisselle.', 'Divertissement +5/min.',
    'Jeux, recherche d''emploi.', 'Danser : divertissement, physique.', 'Pizza, bavarder avec les amis.', 'Lire, '#130'tudier cuisine, m'#130'canique...', 'Logique, divertissement (2 joueurs).',
    'Cr'#130'ativit'#130', divertissement.', 'Cr'#130'ativit'#130' ; les toiles se vendent.', 'Logique ; les nuits claires.', 'Physique (fatigant).', 'Charisme : s''exercer au discours.',
    'Beaut'#130' +2.', 'Beaut'#130' +3, '#133' admirer.', 'Beaut'#130' +2.', #144'claire la pi'#138'ce la nuit.', #144'claire la pi'#138'ce (mur).',
    'Beaut'#130' +3, '#133' l''ext'#130'rieur.', 'Beaut'#130' +2, '#133' l''ext'#130'rieur.', 'Ramasse les d'#130'chets.', 'Courrier et factures.', 'Assise d''ext'#130'rieur, deux places.',
    'Rangement en ch'#136'ne.', 'Donne l''heure. Beaut'#130' +1.', 'Poissons tropicaux. Beaut'#130' +3.', 'Petite haie taill'#130'e.', 'Beaut'#130' +2, '#133' l''ext'#130'rieur.',
    '', '', '', '', 'Se recueillir.',
    'Souffler les bougies : grandir.', 'Pour c'#130'l'#130'brer un mariage.', 'Se recueillir.',
    'Relie le rez-de-chauss'#130'e et l'''#130'tage.', 'Vite, un extincteur !', 'Appelle les pompiers en cas de feu.',
    'Sonne et appelle la police.', 'Nager : physique, divertissement.', 'Indispensable pour sortir de l''eau !',
    'Un objet br'#150'l'#130'. Nettoyer.', 'Rapport'#130' de l''espace. Beaut'#130' +3.', 'Tomb'#130' du ciel. Pi'#138'ce rare !',
    'Se recueillir, s''asseoir.', 'Pour se marier, se recueillir.', 'Se faire soigner (150 V$).',
    'Logique ou cr'#130'ativit'#130' +.', 'Logique ou cr'#130'ativit'#130' +.', 'Le'#135'on : logique.',
    'Pour les enfants : divertissement.', 'Faim et social, en plein air.', 'Manger un repas (25 V$).',
    'Rentrer '#133' la maison.', 'Rentrer '#133' la maison.');

  { ---- sols ---- }
  NFLOOR = 13;
  FL_GRASS = 0; FL_PAVE = 10; FL_CONCRETE = 11;
  FlName : Array[0..NFLOOR - 1] Of String[20] = ('Herbe', 'Parquet clair', 'Parquet fonc'#130, 'Carrelage blanc',
    'Carrelage bleu', 'Damier', 'Moquette bordeaux', 'Moquette bleue', 'Moquette beige', 'Lino vert',
    'Dalles de pierre', 'B'#130'ton', 'Terre cuite');
  FlTex : Array[0..NFLOOR - 1] Of LongInt = (TX_GRASS, TX_PARQUET, TX_PARQUET, TX_TILES, TX_TILES, TX_CHECK,
    TX_CARPET, TX_CARPET, TX_CARPET, TX_LINO, TX_STONE, TX_CONCRETE, TX_LINO);
  FlRamp : Array[0..NFLOOR - 1] Of LongInt = (R_GRASS, R_WOOD, R_WOODD, R_WHITE, R_GLASS, R_WHITE, R_RED, R_BLUE,
    R_BEIGE, R_SAGE, R_GRAY, R_GRAY, R_BRICK);
  FlPrice : Array[0..NFLOOR - 1] Of LongInt = (0, 12, 15, 10, 10, 12, 8, 8, 8, 5, 6, 3, 9);
  FlBeauty : Array[0..NFLOOR - 1] Of LongInt = (0, 2, 2, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1);

  { ---- revetements de murs ---- }
  NWALLP = 13;
  WP_SIDING = 10;
  WpName : Array[0..NWALLP - 1] Of String[20] = ('Peinture cr'#136'me', 'Peinture bleu p'#131'le', 'Peinture vert sauge',
    'Peinture rose', 'Peinture jaune', 'Rayures bleues', 'Lambris et cr'#136'me', 'Brique', 'Carrelage mural',
    'Papier fleuri', 'Bardage blanc', 'Bardage bleu', 'Cr'#130'pi beige');
  WpTex : Array[0..NWALLP - 1] Of LongInt = (TX_PAINT, TX_PAINT, TX_PAINT, TX_PAINT, TX_PAINT, TX_STRIPES, TX_PANEL,
    TX_BRICK, TX_WTILE, TX_FLORAL, TX_SIDING, TX_SIDING, TX_STUCCO);
  WpRamp : Array[0..NWALLP - 1] Of LongInt = (R_BEIGE, R_GLASS, R_SAGE, R_PINK, R_SAND, R_GLASS, R_BEIGE, R_BRICK,
    R_GLASS, R_BEIGE, R_WHITE, R_GLASS, R_SAND);
  WpPrice : Array[0..NWALLP - 1] Of LongInt = (4, 4, 4, 4, 4, 6, 9, 10, 8, 6, 5, 5, 5);

  { ---- murs (types d'aretes) ---- }
  WT_NONE = 0; WT_WALL = 1; WT_DOOR = 2; WT_WINDOW = 3; WT_FENCE = 4; WT_ARCH = 5;
  WtPrice : Array[0..5] Of LongInt = (0, 10, 150, 120, 15, 60);
  WtName : Array[0..5] Of String[10] = ('', 'Mur', 'Porte', 'Fen'#136'tre', 'Cl'#147'ture', 'Arche');

  { hauteurs (wu) }
  WALLH = 40; WALLLO = 7;

{ action sociale (entre deux Viveos) : les actions d'objet de la phase 2b
  ont des numeros plus grands que les actions sociales }
Function IsSoc(K : LongInt) : Boolean;
Begin
  IsSoc := (K >= IX_SOC0) And (K < IX_OBJ2);
End;

{ ==================================================================== }
{ Partie 7 : etat du quartier                                           }
{ ==================================================================== }
{ Un terrain : 20 x 20 cases (indice I = Y * LW + X) ; la rue est du cote
  des Y croissants. Les murs sont sur les aretes : WX[Y * EW + X] est
  l'arete horizontale de (X, Y) a (X + 1, Y) (bord nord de la case
  (X, Y)), WY[Y * EW + X] l'arete verticale de (X, Y) a (X, Y + 1) (bord
  ouest). Chaque arete a un type (mur, porte, fenetre, cloture, arche),
  un style et un revetement par cote (a : nord ou ouest, b : sud ou
  est). Les Viveos (personnes), les familles et les relations sont des
  tableaux globaux ; seule la famille jouee est simulee (les autres ne
  vieillissent pas). Les champs des phases 2 et 3 (desirs, craintes,
  souvenirs, genes, parents, notes scolaires) sont deja la. }

Const
  LW = 20; LH = 20; NTL = 400; EW = 21; EN = 441;
  MAXOBJ = 140;
  NLOT = 12;                  { 8 terrains de la phase 1 + 4 terrains communautaires (phase 2b) }
  MAXP = 48;
  MAXFAM = 12;
  NMEM = 12;
  LK_EMPTY = 0; LK_HOME = 1; LK_COMMU = 2;
  { souvenirs }
  ME_FRIEND = 1; ME_KISS = 2; ME_WED = 3; ME_BIRTH = 4; ME_PROMO = 5; ME_BDAY = 6; ME_FIRED = 7; ME_BURGLAR = 8;
  ME_FIRE = 9; ME_DIVORCE = 10; ME_DEATH = 11; ME_JOB = 12; ME_SKILL = 13; ME_MOVE = 14; ME_ENEMY = 15;
  ME_ENGAGE = 16; ME_ADOPT = 17; ME_APLUS = 18; ME_RETIRE = 19; ME_BREAK = 20; ME_CRISIS = 21; ME_GRAND = 22;
  ME_WALK = 23; ME_SOCIAL = 24; ME_BABYB = 25;
  ME_ALIEN = 26; ME_ILL = 27; ME_GHOST = 28; ME_SEIZE = 29; ME_OUTING = 30; ME_BONUS = 31;
  NMEMK = 32;
  MemName : Array[0..NMEMK - 1] Of String[24] = ('', 'Premier ami', 'Premier baiser', 'Mariage', 'Naissance', 'Promotion',
    'Anniversaire', 'Renvoi', 'Cambriolage', 'Incendie', 'Divorce', 'D'#130'c'#138's d''un proche', 'Premier emploi',
    'Comp'#130'tence au maximum', 'Emm'#130'nagement', 'Premier ennemi', 'Fian'#135'ailles', 'Adoption',
    'Bulletin A+', 'Retraite', 'Rupture', 'Crise d''aspiration', 'Petit-enfant', 'Premiers pas',
    'Enfant emmen'#130, 'Naissance d''un enfant',
    'Enl'#130'vement spatial', 'Maladie', 'Rencontre d''un fant'#147'me', 'Visite de l''huissier', 'Sortie en ville',
    'Prime au travail');
  { effet du souvenir (+1 heureux, -1 triste) }
  MemGood : Array[0..NMEMK - 1] Of LongInt = (0, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, 1, 1, 1, -1, 1, 1, 1, 1, -1,
    -1, 1, 1, -1, 1,
    1, -1, -1, -1, 1, 1);

Type
  TObj = Record
    T, X, Y, R : Byte;
    Dirt, Wear, St, Res : Byte;       { St : 1 en panne ; Res : acteur + 1 qui l'utilise }
    Res2, Spare : Byte;
    V, Day : SmallInt;                { V : avancement (toile), parts (pizza) }
  End;

  TLot = Record
    Kind, Roof, Spare1, Spare2 : Byte;
    Fam, NObj : SmallInt;
    Price : LongInt;
    Name : String[27];
    Adresse : String[31];
    Flo : Array[0..NTL - 1] Of Byte;
    WX, WY, WXs, WYs, WXa, WXb, WYa, WYb : Array[0..EN - 1] Of Byte;
    Obj : Array[0..MAXOBJ - 1] Of TObj;
  End;

  TPerson = Record
    Used, Alive, Sex, Stage : Byte;
    Skin, Hair, HairS, Eyes, Face, Top, TopS, Bot, BotS : Byte;
    Sign, Asp, Career, Level, Grade, Ghost, NMem, Spare : Byte;
    GEye, GHair, GSkin, GFace, Feat : Byte;   { Feat : traits fins du visage (germe) }
    Pers : Array[0..NPERS - 1] Of Byte;
    Skill : Array[0..NSKILL - 1] Of Byte;
    Wants : Array[0..3] Of Byte;
    Fears : Array[0..2] Of Byte;
    MemK : Array[0..NMEM - 1] Of Byte;
    Fam, Mother, Father, Spouse, Id, AgeD, Perf, Missed, JobDays, AspMeter : SmallInt;
    SkXp : Array[0..NSKILL - 1] Of SmallInt;
    Need : Array[0..NNEED - 1] Of SmallInt;
    MemO, MemD : Array[0..NMEM - 1] Of SmallInt;
    AspPts : LongInt;
    First : String[15];
    Last : String[19];
  End;

  TFam = Record
    Used, Played, Spare1, Spare2 : Byte;
    Lot, BillDays : SmallInt;
    Funds, Bills, Earned : LongInt;
    Name : String[23];
  End;
  { phase 2a : ce qui s'ajoute a chaque Viveo (garde a part pour que les
    parties enregistrees en VIV1 restent lisibles : bloc a la fin du
    fichier VIV2) }
  TPx = Record
    Life, Preg, Adopt, Walk, Talk, Potty, Homew, NegLv : Byte;
    Mourn, Crisis, Cause, PtJob, BDay, Hl, Twin, Fx : Byte;
    EyeA, EyeB, HairA, HairB, CurlA, CurlB, Bulletin, Spare1 : Byte;
    PregBy, PregD, Born, Died, NegMin, LowMin, HwDays, SchDays, Absent, CrisT, PtDays, DieMin : SmallInt;
    Pension, LastPt, UniTm, Spare3 : SmallInt;
  End;

Var
  Lot : Array[0..NLOT - 1] Of TLot;
  Per : Array[0..MAXP - 1] Of TPerson;
  Fam : Array[0..MAXFAM - 1] Of TFam;
  RelD, RelL : Array[0..MAXP - 1, 0..MAXP - 1] Of ShortInt;
  RelF : Array[0..MAXP - 1, 0..MAXP - 1] Of Byte;   { bit 0 : se connaissent ; bits 1-3 : amour ; bit 4 : baiser }
  { temps : jour absolu (0 = lundi de la premiere semaine), minute du jour,
    pas dans la minute }
  Day, Minute, SubStep, Speed, SpeedSave, NextId : LongInt;
  CurLot, CurFam : LongInt;           { terrain et famille en mode Vie (-1 : aucun) }
  NextBillDay : LongInt;
  PX : Array[0..MAXP - 1] Of TPx;
  AgingOn : LongInt;                  { option Vieillissement : oui / non }
  AccDeath : LongInt;                 { option Morts accidentelles : oui / non (phase 2b) }

{ ---- outils sur les Viveos ---- }

Function PName(P : LongInt) : String;
Begin
  If (P < 0) Or (P >= MAXP) Then PName := '?' Else PName := Per[P].First + ' ' + Per[P].Last;
End;

Function NeedV(P, N : LongInt) : LongInt;
Begin
  NeedV := Per[P].Need[N] Div 100;
End;

Procedure NeedAdd(P, N, D : LongInt);
Begin
  Per[P].Need[N] := Clamp(Per[P].Need[N] + D, 0, 10000);
End;

{ humeur : moyenne ponderee des besoins (0..100) }
Function Mood(P : LongInt) : LongInt;
Var K, S, W, Wt : LongInt;
Begin
  S := 0; W := 0;
  For K := 0 To NNEED - 1 Do
  Begin
    Wt := NeedWeight[K] * 10;
    { la personnalite change l'importance : soigneux tient a l'hygiene et a
      l'environnement, extraverti au social, joueur au divertissement }
    If K = N_HYGIENE Then Wt := Wt + (Per[P].Pers[P_SOIGNEUX] - 5) * 2;
    If K = N_ENVIR Then Wt := Wt + (Per[P].Pers[P_SOIGNEUX] - 5) * 2;
    If K = N_SOCIAL Then Wt := Wt + (Per[P].Pers[P_EXTRA] - 5) * 2;
    If K = N_DIVERT Then Wt := Wt + (Per[P].Pers[P_JOUEUR] - 5) * 2;
    If Wt < 2 Then Wt := 2;
    S := S + Per[P].Need[K] * Wt;
    W := W + Wt;
  End;
  If W = 0 Then W := 1;
  Mood := S Div W Div 100;
End;

Function MoodLevel(M : LongInt) : LongInt;
Begin
  If M >= 80 Then MoodLevel := 4 Else If M >= 60 Then MoodLevel := 3 Else If M >= 40 Then MoodLevel := 2
  Else If M >= 20 Then MoodLevel := 1 Else MoodLevel := 0;
End;

{ etat de la relation (cahier) }
Function RelState(V : LongInt) : LongInt;
Begin
  If V <= -75 Then RelState := 0 Else If V <= -50 Then RelState := 1 Else If V <= -10 Then RelState := 2
  Else If V <= 24 Then RelState := 3 Else If V <= 49 Then RelState := 4 Else If V <= 74 Then RelState := 5
  Else RelState := 6;
End;

Function LoveOf(A, B : LongInt) : LongInt;
Begin
  LoveOf := (RelF[A, B] Shr 1) And 7;
End;

Procedure SetLove(A, B, L : LongInt);
Begin
  RelF[A, B] := (RelF[A, B] And $F1) Or ((L And 7) Shl 1) Or 1;
  RelF[B, A] := (RelF[B, A] And $F1) Or ((L And 7) Shl 1) Or 1;
End;

Procedure Meet(A, B : LongInt);
Begin
  RelF[A, B] := RelF[A, B] Or 1; RelF[B, A] := RelF[B, A] Or 1;
End;

Function Knows(A, B : LongInt) : Boolean;
Begin
  Knows := (RelF[A, B] And 1) <> 0;
End;

{ lien de parente direct (interdits d'interactions romantiques) }
Function Kin(A, B : LongInt) : Boolean;
Begin
  Kin := (Per[A].Mother = B) Or (Per[A].Father = B) Or (Per[B].Mother = A) Or (Per[B].Father = A) Or
         ((Per[A].Mother >= 0) And (Per[A].Mother = Per[B].Mother)) Or
         ((Per[A].Father >= 0) And (Per[A].Father = Per[B].Father));
End;

{ nombre d'amis (relation de longue duree >= 50) des membres d'une famille }
Function FamFriends(F : LongInt) : LongInt;
Var A, B, N : LongInt; Ok : Boolean;
Begin
  N := 0;
  For B := 0 To MAXP - 1 Do
    If (Per[B].Used <> 0) And (Per[B].Alive <> 0) And (Per[B].Fam <> F) Then
    Begin
      Ok := False;
      For A := 0 To MAXP - 1 Do
        If (Per[A].Used <> 0) And (Per[A].Fam = F) And (RelL[A, B] >= 50) Then Ok := True;
      If Ok Then Inc(N);
    End;
  FamFriends := N;
End;

Procedure AddMemory(P, K, O : LongInt);
Var J : LongInt;
Begin
  If (P < 0) Or (P >= MAXP) Then Exit;
  If Per[P].NMem >= NMEM Then
  Begin
    For J := 0 To NMEM - 2 Do
    Begin
      Per[P].MemK[J] := Per[P].MemK[J + 1]; Per[P].MemO[J] := Per[P].MemO[J + 1]; Per[P].MemD[J] := Per[P].MemD[J + 1];
    End;
    Per[P].NMem := NMEM - 1;
  End;
  J := Per[P].NMem;
  Per[P].MemK[J] := K; Per[P].MemO[J] := O; Per[P].MemD[J] := Day;
  Inc(Per[P].NMem);
End;

Function HasMemory(P, K : LongInt) : Boolean;
Var J : LongInt;
Begin
  HasMemory := False;
  For J := 0 To Per[P].NMem - 1 Do
    If Per[P].MemK[J] = K Then HasMemory := True;
End;

{ ---- phase 2a : parente (liens deduits de Mother / Father) ---- }

Function PValid(P : LongInt) : Boolean;
Begin
  PValid := (P >= 0) And (P < MAXP);
  If (P >= 0) And (P < MAXP) Then PValid := Per[P].Used <> 0;
End;

{ A est-il un parent (biologique ou adoptif) de B ? }
Function IsParentOf(A, B : LongInt) : Boolean;
Begin
  IsParentOf := False;
  If Not PValid(A) Or Not PValid(B) Then Exit;
  IsParentOf := (Per[B].Mother = A) Or (Per[B].Father = A);
End;

{ nombre de parents communs (0 : aucun, 1 : demi, 2 : freres et soeurs) }
Function SharedParents(A, B : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If PValid(A) And PValid(B) And (A <> B) Then
  Begin
    If (Per[A].Mother >= 0) And ((Per[A].Mother = Per[B].Mother) Or (Per[A].Mother = Per[B].Father)) Then Inc(N);
    If (Per[A].Father >= 0) And ((Per[A].Father = Per[B].Father) Or (Per[A].Father = Per[B].Mother)) Then Inc(N);
  End;
  SharedParents := N;
End;

Function IsGrandOf(A, B : LongInt) : Boolean;
Begin
  IsGrandOf := False;
  If Not PValid(B) Then Exit;
  If IsParentOf(A, Per[B].Mother) Or IsParentOf(A, Per[B].Father) Then IsGrandOf := True;
End;

{ A est-il oncle ou tante de B (frere ou soeur d'un parent de B) ? }
Function IsUncleOf(A, B : LongInt) : Boolean;
Begin
  IsUncleOf := False;
  If Not PValid(B) Then Exit;
  If (Per[B].Mother >= 0) And (SharedParents(A, Per[B].Mother) > 0) Then IsUncleOf := True;
  If (Per[B].Father >= 0) And (SharedParents(A, Per[B].Father) > 0) Then IsUncleOf := True;
End;

Function IsCousin(A, B : LongInt) : Boolean;
Begin
  IsCousin := False;
  If Not PValid(A) Or Not PValid(B) Then Exit;
  If (Per[A].Mother >= 0) And IsUncleOf(Per[A].Mother, B) Then IsCousin := True;
  If (Per[A].Father >= 0) And IsUncleOf(Per[A].Father, B) Then IsCousin := True;
End;

{ parents proches : aucune interaction romantique (regle 18) }
Function KinClose(A, B : LongInt) : Boolean;
Begin
  KinClose := (A = B) Or IsParentOf(A, B) Or IsParentOf(B, A) Or (SharedParents(A, B) > 0) Or IsGrandOf(A, B) Or
    IsGrandOf(B, A) Or IsUncleOf(A, B) Or IsUncleOf(B, A) Or IsCousin(A, B);
End;

{ lien de B vu par F (arbre genealogique, au survol) }
Function RelLabel(F, B : LongInt) : String;
Var Fm : Boolean;
Begin
  RelLabel := '';
  If Not PValid(F) Or Not PValid(B) Then Exit;
  Fm := Per[B].Sex = 0;
  If F = B Then RelLabel := 'Soi-m'#136'me'
  Else If Per[F].Spouse = B Then Begin If Fm Then RelLabel := 'Conjointe' Else RelLabel := 'Conjoint'; End
  Else If IsParentOf(B, F) Then Begin If Fm Then RelLabel := 'M'#138're' Else RelLabel := 'P'#138're'; End
  Else If IsParentOf(F, B) Then Begin If Fm Then RelLabel := 'Fille' Else RelLabel := 'Fils'; End
  Else If SharedParents(F, B) = 2 Then Begin If Fm Then RelLabel := 'Soeur' Else RelLabel := 'Fr'#138're'; End
  Else If SharedParents(F, B) = 1 Then Begin If Fm Then RelLabel := 'Demi-soeur' Else RelLabel := 'Demi-fr'#138're'; End
  Else If IsGrandOf(B, F) Then Begin If Fm Then RelLabel := 'Grand-m'#138're' Else RelLabel := 'Grand-p'#138're'; End
  Else If IsGrandOf(F, B) Then Begin If Fm Then RelLabel := 'Petite-fille' Else RelLabel := 'Petit-fils'; End
  Else If IsUncleOf(B, F) Then Begin If Fm Then RelLabel := 'Tante' Else RelLabel := 'Oncle'; End
  Else If IsUncleOf(F, B) Then Begin If Fm Then RelLabel := 'Ni'#138'ce' Else RelLabel := 'Neveu'; End
  Else If IsCousin(F, B) Then Begin If Fm Then RelLabel := 'Cousine' Else RelLabel := 'Cousin'; End
  Else If (Per[F].Spouse >= 0) And IsParentOf(B, Per[F].Spouse) Then
  Begin
    If Fm Then RelLabel := 'Belle-m'#138're' Else RelLabel := 'Beau-p'#138're';
  End
  Else If LoveOf(F, B) = LV_EX Then RelLabel := 'Ancien conjoint';
End;

{ duree de l'age en cours (l'aine : duree tiree a la naissance) }
Function AgeLen(P : LongInt) : LongInt;
Begin
  If Per[P].Stage = AG_AINE Then AgeLen := Clamp(PX[P].Life, 11, 31) Else AgeLen := AgeDays[Per[P].Stage];
End;

{ ---- genetique (regle 17) : deux alleles par trait, dominance simplifiee ---- }
Const
  { rang de dominance des 12 couleurs d'yeux (le plus grand l'emporte) }
  EyeDom : Array[0..11] Of LongInt = (11, 8, 7, 2, 4, 12, 10, 9, 6, 5, 1, 3);
  { couleurs de cheveux : noirs > bruns > chatains > auburn > blonds > roux }
  HairDom : Array[0..7] Of LongInt = (7, 6, 3, 2, 1, 0, 5, 4);

Function EyeOfAlleles(A, B : LongInt) : LongInt;
Begin
  A := A Mod 12; B := B Mod 12;
  If EyeDom[A] >= EyeDom[B] Then EyeOfAlleles := A Else EyeOfAlleles := B;
End;

Function HairOfAlleles(A, B : LongInt) : LongInt;
Begin
  A := A Mod 8; B := B Mod 8;
  If HairDom[A] >= HairDom[B] Then HairOfAlleles := A Else HairOfAlleles := B;
End;

Function IsCurlyStyle(Hs : LongInt) : Boolean;
Begin
  IsCurlyStyle := (Hs = 4) Or (Hs = 12) Or (Hs = 7);
End;

{ genotype plausible d'apres l'apparence (Viveos du quartier, VIV1) }
Procedure InitGenes(P : LongInt);
Var E, H, K, B, T : LongInt;
Begin
  E := (Per[P].Eyes And 15) Mod 12;
  PX[P].EyeA := E;
  { second allele : une couleur qui ne domine pas la premiere }
  B := E;
  For K := 0 To 11 Do
  Begin
    T := Hash(P, Per[P].Id, 40 + K) Mod 12;
    If EyeDom[T] <= EyeDom[E] Then Begin B := T; Break; End;
  End;
  PX[P].EyeB := B;
  H := Per[P].Hair Mod 8;
  If (H = 4) Or (H = 5) Then H := 1 + Hash(P, Per[P].Id, 60) Mod 2 * 5;   { aine : bruns ou chatains }
  PX[P].HairA := H;
  B := H;
  For K := 0 To 7 Do
  Begin
    T := Hash(P, Per[P].Id, 70 + K) Mod 8;
    If (T <> 4) And (T <> 5) And (HairDom[T] <= HairDom[H]) Then Begin B := T; Break; End;
  End;
  PX[P].HairB := B;
  If IsCurlyStyle(Per[P].HairS) Then
  Begin
    PX[P].CurlA := 1; PX[P].CurlB := Hash(P, Per[P].Id, 80) And 1;
  End
  Else Begin PX[P].CurlA := 0; PX[P].CurlB := 0; End;
End;

{ valeurs de depart de la phase 2a pour un Viveo (nouveau, ou lu en VIV1) }
Procedure InitPx(P : LongInt);
Begin
  FillChar(PX[P], SizeOf(TPx), 0);
  PX[P].Life := 11 + Hash(P, Per[P].Id, 21) Mod 21;
  PX[P].Born := -1; PX[P].Died := -1; PX[P].PregBy := -1;
  If Per[P].Stage >= AG_ENFANT Then Begin PX[P].Walk := 100; PX[P].Talk := 100; PX[P].Potty := 100; End;
  PX[P].Bulletin := 255;
  InitGenes(P);
End;

{ salaire journalier }
Function Salary(C, L : LongInt) : LongInt;
Begin
  If (C < 0) Or (C >= NCAR) Or (C = CA_ECOLE) Then Salary := 0
  Else Salary := SalBase[Clamp(L, 0, 9)] * CarFactor[C] Div 100;
End;

{ titre d'un poste, au feminin pour une femme (Sx = 0) }
Function CarTitleOf(C, L, Sx : LongInt) : String;
Begin
  If (C < 0) Or (C >= NCAR) Then Begin CarTitleOf := ''; Exit; End;
  L := Clamp(L, 0, 9);
  If Sx = 0 Then CarTitleOf := CarTitleF[C * 10 + L] Else CarTitleOf := CarTitle[C * 10 + L];
End;

{ l'age d'une personne, accorde (Adolescente, A'#140'n'#130'e) }
Function AgeOf(P : LongInt) : String;
Begin
  AgeOf := AgeName[Per[P].Stage];
  If Per[P].Sex = 0 Then
    Case Per[P].Stage Of
      AG_ADO : AgeOf := 'Adolescente';
      AG_AINE : AgeOf := 'A'#140'n'#130'e';
    End;
End;

{ accord au feminin : 'e' pour une femme }
Function FemE(P : LongInt) : String;
Begin
  If Per[P].Sex = 0 Then FemE := 'e' Else FemE := '';
End;

Function JobTitle(P : LongInt) : String;
Var C : LongInt;
Begin
  C := Per[P].Career;
  If C >= NCAR Then
  Begin
    If Per[P].Stage = AG_AINE Then
    Begin
      If Per[P].Sex = 0 Then JobTitle := 'Retrait'#130'e' Else JobTitle := 'Retrait'#130;
    End
    Else JobTitle := 'Sans emploi';
  End
  Else JobTitle := CarTitleOf(C, Per[P].Level, Per[P].Sex);
End;

{ experience pour passer au niveau suivant }
Function SkNeed(L : LongInt) : LongInt;
Begin
  SkNeed := 600 + 300 * L;
End;

{ ==================================================================== }
{ Partie 8 : le terrain : murs, pieces, beaute, acces, A*               }
{ ==================================================================== }

Var
  OccT : Array[0..NTL - 1] Of SmallInt;      { objet bloquant de chaque case + 1 }
  TopT : Array[0..NTL - 1] Of SmallInt;      { objet pose dessus (assiette...) + 1 }
  RoomOf : Array[0..NTL - 1] Of Byte;        { 0 : dehors }
  NRoom : LongInt;
  RoomName : Array[0..63] Of String[16];
  RoomLit, RoomWin, RoomScore, RoomN : Array[0..63] Of LongInt;
  { A* }
  AsG, AsF, AsPar : Array[0..NTL - 1] Of LongInt;
  AsSt : Array[0..NTL - 1] Of Byte;
  AsHeap : Array[0..NTL] Of LongInt;
  AsHN, AsNodes : LongInt;
  DistM : Array[0..NTL - 1] Of LongInt;       { distances depuis un acteur }
  ActOcc : Array[0..NTL - 1] Of Byte;         { cases tenues par un acteur immobile }

{ ---- phase 2b : l'etage ----
  Chaque terrain peut avoir un etage (Up) : sol (0 = vide, pas de
  plancher), murs et objets propres. Le niveau actif (CurLv) est celui
  dont les donnees sont dans Lot[CurLot] et dans les tableaux ci-dessus
  (occupation, pieces) ; SwLevel echange les donnees des deux niveaux.
  Hors du pas de simulation, le niveau actif est le niveau regarde
  (ViewLv) : l'interface (achat, construction, souris) travaille ainsi
  sans rien savoir des etages. Chaque Viveo traite pendant le pas passe
  au niveau ou il se trouve (ALv). L'escalier droit (objet du rez-de-
  chaussee, 1 x 3 cases) relie la case devant sa marche du bas (niveau
  0) a la case du palier, derriere sa marche du haut (niveau 1). }
Const
  FLOORQ = WALLH * 4;                         { hauteur d'un etage (q) }
  UPB = 7000;                                 { avance de profondeur de l'etage }
  OCC_VOID = MAXOBJ;                          { case sans plancher (etage) }

Type
  TUp = Record
    Has, StOk, StX, StY, StR, Sp1, Sp2, Sp3 : Byte;
    NObj, Sp4 : SmallInt;
    Flo : Array[0..NTL - 1] Of Byte;
    WX, WY, WXs, WYs, WXa, WXb, WYa, WYb : Array[0..EN - 1] Of Byte;
    Obj : Array[0..MAXOBJ - 1] Of TObj;
  End;
  TLvS = Record
    OccT, TopT : Array[0..NTL - 1] Of SmallInt;
    RoomOf : Array[0..NTL - 1] Of Byte;
    NRoom : LongInt;
    RoomName : Array[0..63] Of String[16];
    RoomLit, RoomWin, RoomScore, RoomN : Array[0..63] Of LongInt;
  End;

Var
  Up : Array[0..NLOT - 1] Of TUp;
  LvS : Array[0..1] Of TLvS;
  CurLv, ViewLv : LongInt;

{ echange deux zones de memoire (adresses) }
Procedure SwapB(A, B, N : LongInt);
Var Tmp : Array[0..1023] Of Byte; K, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    M := N - K;
    If M > 1024 Then M := 1024;
    Move(Pointer(A + K)^, Tmp, M);
    Move(Pointer(B + K)^, Pointer(A + K)^, M);
    Move(Tmp, Pointer(B + K)^, M);
    K := K + M;
  End;
End;

Procedure SwapLot(L : LongInt);
Var N : LongInt;
Begin
  SwapB(LongInt(@Lot[L].Flo), LongInt(@Up[L].Flo), SizeOf(Up[L].Flo));
  SwapB(LongInt(@Lot[L].WX), LongInt(@Up[L].WX), SizeOf(Up[L].WX));
  SwapB(LongInt(@Lot[L].WY), LongInt(@Up[L].WY), SizeOf(Up[L].WY));
  SwapB(LongInt(@Lot[L].WXs), LongInt(@Up[L].WXs), SizeOf(Up[L].WXs));
  SwapB(LongInt(@Lot[L].WYs), LongInt(@Up[L].WYs), SizeOf(Up[L].WYs));
  SwapB(LongInt(@Lot[L].WXa), LongInt(@Up[L].WXa), SizeOf(Up[L].WXa));
  SwapB(LongInt(@Lot[L].WXb), LongInt(@Up[L].WXb), SizeOf(Up[L].WXb));
  SwapB(LongInt(@Lot[L].WYa), LongInt(@Up[L].WYa), SizeOf(Up[L].WYa));
  SwapB(LongInt(@Lot[L].WYb), LongInt(@Up[L].WYb), SizeOf(Up[L].WYb));
  SwapB(LongInt(@Lot[L].Obj), LongInt(@Up[L].Obj), SizeOf(Up[L].Obj));
  N := Lot[L].NObj; Lot[L].NObj := Up[L].NObj; Up[L].NObj := N;
End;

Procedure LvSave(Lv : LongInt);
Begin
  Move(OccT, LvS[Lv].OccT, SizeOf(OccT)); Move(TopT, LvS[Lv].TopT, SizeOf(TopT));
  Move(RoomOf, LvS[Lv].RoomOf, SizeOf(RoomOf)); LvS[Lv].NRoom := NRoom;
  Move(RoomName, LvS[Lv].RoomName, SizeOf(RoomName));
  Move(RoomLit, LvS[Lv].RoomLit, SizeOf(RoomLit)); Move(RoomWin, LvS[Lv].RoomWin, SizeOf(RoomWin));
  Move(RoomScore, LvS[Lv].RoomScore, SizeOf(RoomScore)); Move(RoomN, LvS[Lv].RoomN, SizeOf(RoomN));
End;

Procedure LvLoad(Lv : LongInt);
Begin
  Move(LvS[Lv].OccT, OccT, SizeOf(OccT)); Move(LvS[Lv].TopT, TopT, SizeOf(TopT));
  Move(LvS[Lv].RoomOf, RoomOf, SizeOf(RoomOf)); NRoom := LvS[Lv].NRoom;
  Move(LvS[Lv].RoomName, RoomName, SizeOf(RoomName));
  Move(LvS[Lv].RoomLit, RoomLit, SizeOf(RoomLit)); Move(LvS[Lv].RoomWin, RoomWin, SizeOf(RoomWin));
  Move(LvS[Lv].RoomScore, RoomScore, SizeOf(RoomScore)); Move(LvS[Lv].RoomN, RoomN, SizeOf(RoomN));
End;

{ rend actif le niveau Lv (0 : rez-de-chaussee, 1 : etage) du terrain joue }
Procedure SwLevel(Lv : LongInt);
Begin
  If (Lv < 0) Or (Lv > 1) Or (Lv = CurLv) Then Exit;
  If CurLot < 0 Then Begin CurLv := 0; Exit; End;
  LvSave(CurLv);
  SwapLot(CurLot);
  CurLv := Lv;
  LvLoad(Lv);
End;

Const
  DX8 : Array[0..7] Of LongInt = (1, 0, -1, 0, 1, -1, -1, 1);
  DY8 : Array[0..7] Of LongInt = (0, 1, 0, -1, 1, 1, -1, -1);

Function TileOk(X, Y : LongInt) : Boolean;
Begin
  TileOk := (X >= 0) And (Y >= 0) And (X < LW) And (Y < LH);
End;

Function GetWX(L, X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X >= LW) Or (Y < 0) Or (Y > LH) Then GetWX := 0 Else GetWX := Lot[L].WX[Y * EW + X];
End;

Function GetWY(L, X, Y : LongInt) : LongInt;
Begin
  If (X < 0) Or (X > LW) Or (Y < 0) Or (Y >= LH) Then GetWY := 0 Else GetWY := Lot[L].WY[Y * EW + X];
End;

{ une arete bloque-t-elle le passage ? }
Function WBlock(T : LongInt) : Boolean;
Begin
  WBlock := (T = WT_WALL) Or (T = WT_WINDOW) Or (T = WT_FENCE);
End;

{ une arete separe-t-elle deux pieces ? }
Function WSep(T : LongInt) : Boolean;
Begin
  WSep := (T = WT_WALL) Or (T = WT_WINDOW) Or (T = WT_DOOR);
End;

{ passage d'une case a sa voisine (orthogonale) sans franchir de mur }
Function EdgeFree(L, X, Y, D : LongInt) : Boolean;
Begin
  Case D Of
    0 : EdgeFree := Not WBlock(GetWY(L, X + 1, Y));
    1 : EdgeFree := Not WBlock(GetWX(L, X, Y + 1));
    2 : EdgeFree := Not WBlock(GetWY(L, X, Y));
  Else
    EdgeFree := Not WBlock(GetWX(L, X, Y));
  End;
End;

{ case de l'objet O (cases couvertes selon l'orientation) }
Procedure ObjDims(T, R : LongInt; Var W, H : LongInt);
Begin
  If (R And 1) = 0 Then Begin W := ObW[T]; H := ObH[T]; End Else Begin W := ObH[T]; H := ObW[T]; End;
End;

{ occupation des cases par les objets du terrain L }
Procedure BuildOcc(L : LongInt);
Var K, X, Y, W, H, T, F : LongInt;
Begin
  For K := 0 To NTL - 1 Do Begin OccT[K] := 0; TopT[K] := 0; End;
  For K := 0 To Lot[L].NObj - 1 Do
  Begin
    T := Lot[L].Obj[K].T;
    If T = 0 Then Continue;
    F := ObFlags[T];
    ObjDims(T, Lot[L].Obj[K].R, W, H);
    For Y := Lot[L].Obj[K].Y To Lot[L].Obj[K].Y + H - 1 Do
      For X := Lot[L].Obj[K].X To Lot[L].Obj[K].X + W - 1 Do
        If TileOk(X, Y) Then
        Begin
          If (F And OF_ONTOP) <> 0 Then TopT[Y * LW + X] := K + 1
          Else If (F And (OF_FLAT Or OF_WALL)) = 0 Then OccT[Y * LW + X] := K + 1;
        End;
  End;
  { l'escalier (objet du rez-de-chaussee) }
  If (L = CurLot) And (CurLv = 0) Then
  Begin
    Up[L].StOk := 0;
    For K := 0 To Lot[L].NObj - 1 Do
      If Lot[L].Obj[K].T = OB_STAIRS Then
      Begin
        Up[L].StOk := 1; Up[L].StX := Lot[L].Obj[K].X; Up[L].StY := Lot[L].Obj[K].Y; Up[L].StR := Lot[L].Obj[K].R;
      End;
  End;
  { etage : pas de plancher, pas de passage }
  If (L = CurLot) And (CurLv = 1) Then
  Begin
    Up[L].Has := 0;
    For K := 0 To NTL - 1 Do If Lot[L].Flo[K] = 0 Then OccT[K] := OCC_VOID Else Up[L].Has := 1;
  End;
End;

{ case libre pour marcher }
Function Walkable(X, Y : LongInt) : Boolean;
Begin
  Walkable := TileOk(X, Y) And (OccT[Y * LW + X] = 0);
End;

{ pas d'une case a une voisine (8 directions, sans couper les coins) }
Function StepOk(L, X, Y, D : LongInt) : Boolean;
Var Nx, Ny, Dxd, Dyd : LongInt;
Begin
  StepOk := False;
  Nx := X + DX8[D]; Ny := Y + DY8[D];
  If Not TileOk(Nx, Ny) Then Exit;
  If D < 4 Then
  Begin
    StepOk := EdgeFree(L, X, Y, D);
    Exit;
  End;
  { diagonale : les deux chemins orthogonaux doivent etre libres }
  If DX8[D] > 0 Then Dxd := 0 Else Dxd := 2;
  If DY8[D] > 0 Then Dyd := 1 Else Dyd := 3;
  If Not EdgeFree(L, X, Y, Dxd) Or Not Walkable(X + DX8[D], Y) Or Not EdgeFree(L, X + DX8[D], Y, Dyd) Then Exit;
  If Not EdgeFree(L, X, Y, Dyd) Or Not Walkable(X, Y + DY8[D]) Or Not EdgeFree(L, X, Y + DY8[D], Dxd) Then Exit;
  StepOk := True;
End;

{ ---- pieces : zones fermees par des murs, portes et fenetres ---- }

Procedure FindRooms(L : LongInt);
Var
  Stk : Array[0..NTL - 1] Of SmallInt;
  Reg : Array[0..NTL - 1] Of SmallInt;
  Outd : Array[0..NTL - 1] Of Byte;
  NR, Sp, K, I, X, Y, D, Nx, Ny, Ok, R, T, J, Bed, Bath, Kit, Liv, Off, Din, Tot : LongInt;
  Sep : Boolean;
Begin
  For K := 0 To NTL - 1 Do Reg[K] := -1;
  NR := 0;
  For K := 0 To NTL - 1 Do
    If Reg[K] < 0 Then
    Begin
      Sp := 0; Stk[0] := K; Reg[K] := NR; Sp := 1; Outd[NR] := 0;
      While Sp > 0 Do
      Begin
        Dec(Sp); I := Stk[Sp];
        X := I Mod LW; Y := I Div LW;
        If (X = 0) Or (Y = 0) Or (X = LW - 1) Or (Y = LH - 1) Then Outd[NR] := 1;
        For D := 0 To 3 Do
        Begin
          Nx := X + DX8[D]; Ny := Y + DY8[D];
          If Not TileOk(Nx, Ny) Then Continue;
          Case D Of
            0 : Sep := WSep(GetWY(L, X + 1, Y));
            1 : Sep := WSep(GetWX(L, X, Y + 1));
            2 : Sep := WSep(GetWY(L, X, Y));
          Else
            Sep := WSep(GetWX(L, X, Y));
          End;
          If (Not Sep) And (Reg[Ny * LW + Nx] < 0) Then
          Begin
            Reg[Ny * LW + Nx] := NR;
            Stk[Sp] := Ny * LW + Nx; Inc(Sp);
          End;
        End;
      End;
      Inc(NR);
    End;
  { numerotation : 0 dehors, puis les pieces }
  NRoom := 0;
  For K := 0 To NTL - 1 Do RoomOf[K] := 0;
  For R := 0 To NR - 1 Do
    If (Outd[R] = 0) And (NRoom < 63) Then
    Begin
      Inc(NRoom);
      For K := 0 To NTL - 1 Do
        If Reg[K] = R Then RoomOf[K] := NRoom;
    End;
  { nom, lumiere, fenetres et beaute de chaque piece }
  For R := 0 To NRoom Do
  Begin
    RoomLit[R] := 0; RoomWin[R] := 0; RoomScore[R] := 0; RoomN[R] := 0;
    If R = 0 Then RoomName[R] := 'Ext'#130'rieur' Else RoomName[R] := 'Pi'#138'ce';
  End;
  For K := 0 To NTL - 1 Do
  Begin
    R := RoomOf[K];
    Inc(RoomN[R]);
    RoomScore[R] := RoomScore[R] + FlBeauty[Lot[L].Flo[K]] * 2;
  End;
  { fenetres }
  For Y := 0 To LH Do
    For X := 0 To LW Do
    Begin
      If (X < LW) And (GetWX(L, X, Y) = WT_WINDOW) Then
      Begin
        If Y < LH Then Inc(RoomWin[RoomOf[Y * LW + X]]);
        If Y > 0 Then Inc(RoomWin[RoomOf[(Y - 1) * LW + X]]);
      End;
      If (Y < LH) And (GetWY(L, X, Y) = WT_WINDOW) Then
      Begin
        If X < LW Then Inc(RoomWin[RoomOf[Y * LW + X]]);
        If X > 0 Then Inc(RoomWin[RoomOf[Y * LW + X - 1]]);
      End;
    End;
  For R := 1 To NRoom Do
  Begin
    Bed := 0; Bath := 0; Kit := 0; Liv := 0; Off := 0; Din := 0;
    For J := 0 To Lot[L].NObj - 1 Do
    Begin
      T := Lot[L].Obj[J].T;
      If T = 0 Then Continue;
      I := Lot[L].Obj[J].Y * LW + Lot[L].Obj[J].X;
      If (I < 0) Or (I >= NTL) Or (RoomOf[I] <> R) Then Continue;
      Case T Of
        OB_BED1, OB_BED2, OB_CRIB : Inc(Bed);
        OB_TOILET, OB_SHOWER, OB_BATH : Inc(Bath);
        OB_STOVE, OB_FRIDGE, OB_KSINK : Inc(Kit);
        OB_SOFA, OB_TV, OB_ARMCH : Inc(Liv);
        OB_PC, OB_DESK, OB_BOOKS, OB_CHESS : Inc(Off);
        OB_TABLE : Inc(Din);
      End;
      If (ObFlags[T] And OF_LIGHT) <> 0 Then RoomLit[R] := 1;
    End;
    If Bath > 0 Then RoomName[R] := 'Salle de bain'
    Else If Kit > 0 Then RoomName[R] := 'Cuisine'
    Else If Bed > 0 Then RoomName[R] := 'Chambre'
    Else If Liv > 0 Then RoomName[R] := 'Salon'
    Else If Off > 0 Then RoomName[R] := 'Bureau'
    Else If Din > 0 Then RoomName[R] := 'Salle '#133' manger'
    Else If RoomN[R] <= 3 Then RoomName[R] := 'Couloir';
  End;
  { beaute : objets, sol, salete (calculee a nouveau par RoomBeauty) }
  Tot := 0;
  If Tot < 0 Then Tot := 0;
End;

{ beaute de la piece R (environ -100..+100) : objets, sol, fenetres,
  salete, assiettes et flaques ; une petite piece meublee est agreable }
Function RoomBeauty(L, R : LongInt) : LongInt;
Var J, T, I, S, N : LongInt;
Begin
  S := 0;
  For J := 0 To Lot[L].NObj - 1 Do
  Begin
    T := Lot[L].Obj[J].T;
    If T = 0 Then Continue;
    I := Lot[L].Obj[J].Y * LW + Lot[L].Obj[J].X;
    If (I < 0) Or (I >= NTL) Or (RoomOf[I] <> R) Then Continue;
    S := S + ObBeauty[T] * 8;
    If Lot[L].Obj[J].Dirt > 50 Then S := S - 6;
    If Lot[L].Obj[J].St <> 0 Then S := S - 4;
    If (T = OB_TRASH) And (Lot[L].Obj[J].V >= 8) Then S := S - 15;
  End;
  N := MaxI(1, RoomN[R]);
  If R = 0 Then
  Begin
    { dehors : herbe et arbres, toujours assez agreable }
    RoomBeauty := Clamp(20 + S Div 3, -100, 100);
    Exit;
  End;
  S := S * 12 Div MaxI(6, N);
  S := S + RoomScore[R] * 4 Div N + MinI(3, RoomWin[R]) * 6;
  RoomBeauty := Clamp(S, -100, 100);
End;

{ ---- A* : huit directions, cout 10 / 14, heuristique octile ---- }

Function Octile(Ax, Ay, Bx, By : LongInt) : LongInt;
Var Dx, Dy : LongInt;
Begin
  Dx := AbsI(Ax - Bx); Dy := AbsI(Ay - By);
  If Dx > Dy Then Octile := 14 * Dy + 10 * (Dx - Dy) Else Octile := 14 * Dx + 10 * (Dy - Dx);
End;

Procedure HeapPush(I : LongInt);
Var K, P, T : LongInt;
Begin
  K := AsHN; AsHeap[K] := I; Inc(AsHN);
  While K > 0 Do
  Begin
    P := (K - 1) Div 2;
    If AsF[AsHeap[P]] <= AsF[AsHeap[K]] Then Break;
    T := AsHeap[P]; AsHeap[P] := AsHeap[K]; AsHeap[K] := T;
    K := P;
  End;
End;

Function HeapPop : LongInt;
Var K, C, T : LongInt;
Begin
  HeapPop := AsHeap[0];
  Dec(AsHN);
  AsHeap[0] := AsHeap[AsHN];
  K := 0;
  While True Do
  Begin
    C := K * 2 + 1;
    If C >= AsHN Then Break;
    If (C + 1 < AsHN) And (AsF[AsHeap[C + 1]] < AsF[AsHeap[C]]) Then Inc(C);
    If AsF[AsHeap[K]] <= AsF[AsHeap[C]] Then Break;
    T := AsHeap[C]; AsHeap[C] := AsHeap[K]; AsHeap[K] := T;
    K := C;
  End;
End;

{ chemin de la case S a la case G (G peut etre occupee : c'est l'objet
  vise) ; AvoidAct : evite les cases tenues par d'autres acteurs.
  Rend la longueur (nombre de cases) et remplit Path (de S exclu a G). }
Function AStar(L, S, G : LongInt; AvoidAct : Boolean; Var Path : Array Of SmallInt; MaxLen : LongInt) : LongInt;
Var K, I, X, Y, D, Nx, Ny, Ni, Ng, Gx, Gy, N : LongInt;
    Tmp : Array[0..NTL - 1] Of SmallInt;
Begin
  AStar := -1;
  If (S < 0) Or (S >= NTL) Or (G < 0) Or (G >= NTL) Then Exit;
  If S = G Then
  Begin
    AStar := 0;
    Exit;
  End;
  For K := 0 To NTL - 1 Do Begin AsSt[K] := 0; AsG[K] := 999999; AsPar[K] := -1; End;
  Gx := G Mod LW; Gy := G Div LW;
  AsHN := 0; AsNodes := 0;
  AsG[S] := 0; AsF[S] := Octile(S Mod LW, S Div LW, Gx, Gy);
  HeapPush(S); AsSt[S] := 1;
  While AsHN > 0 Do
  Begin
    I := HeapPop;
    If AsSt[I] = 2 Then Continue;
    AsSt[I] := 2;
    Inc(AsNodes);
    If I = G Then Break;
    X := I Mod LW; Y := I Div LW;
    For D := 0 To 7 Do
    Begin
      Nx := X + DX8[D]; Ny := Y + DY8[D];
      If Not TileOk(Nx, Ny) Then Continue;
      Ni := Ny * LW + Nx;
      If AsSt[Ni] = 2 Then Continue;
      If (Ni <> G) And (OccT[Ni] <> 0) Then Continue;
      If AvoidAct And (Ni <> G) And (ActOcc[Ni] <> 0) Then Continue;
      If Not StepOk(L, X, Y, D) Then
      Begin
        { la case visee peut etre un objet : on y entre par une arete libre }
        If (Ni <> G) Or (D >= 4) Or Not EdgeFree(L, X, Y, D) Then Continue;
      End;
      If D < 4 Then Ng := AsG[I] + 10 Else Ng := AsG[I] + 14;
      If Ng < AsG[Ni] Then
      Begin
        AsG[Ni] := Ng; AsPar[Ni] := I;
        AsF[Ni] := Ng + Octile(Nx, Ny, Gx, Gy);
        HeapPush(Ni); AsSt[Ni] := 1;
      End;
    End;
  End;
  If AsPar[G] < 0 Then Exit;
  N := 0; I := G;
  While (I <> S) And (N < NTL) Do
  Begin
    Tmp[N] := I; Inc(N);
    I := AsPar[I];
  End;
  If N > MaxLen Then Exit;
  For K := 0 To N - 1 Do Path[K] := Tmp[N - 1 - K];
  AStar := N;
End;

{ distances (cout 10 / 14) depuis la case S vers toutes les cases
  atteignables (Dijkstra) : sert au cout D des actions }
Procedure DistFrom(L, S : LongInt);
Var K, I, X, Y, D, Nx, Ny, Ni, Ng : LongInt;
Begin
  For K := 0 To NTL - 1 Do Begin DistM[K] := 999999; AsSt[K] := 0; End;
  If (S < 0) Or (S >= NTL) Then Exit;
  AsHN := 0;
  DistM[S] := 0; AsF[S] := 0; HeapPush(S);
  While AsHN > 0 Do
  Begin
    I := HeapPop;
    If AsSt[I] = 2 Then Continue;
    AsSt[I] := 2;
    X := I Mod LW; Y := I Div LW;
    For D := 0 To 7 Do
    Begin
      Nx := X + DX8[D]; Ny := Y + DY8[D];
      If Not TileOk(Nx, Ny) Then Continue;
      Ni := Ny * LW + Nx;
      If (AsSt[Ni] = 2) Or (OccT[Ni] <> 0) Then Continue;
      If Not StepOk(L, X, Y, D) Then Continue;
      If D < 4 Then Ng := DistM[I] + 10 Else Ng := DistM[I] + 14;
      If Ng < DistM[Ni] Then
      Begin
        DistM[Ni] := Ng; AsF[Ni] := Ng;
        HeapPush(Ni);
      End;
    End;
  End;
End;

{ ---- acces aux objets ---- }

{ case devant l'objet (cote local +y), N-ieme case de la facade ;
  rend -1 si hors du terrain }
Function FrontTile(L, O, N : LongInt) : LongInt;
Var T, R, X, Y, W, H : LongInt;
Begin
  FrontTile := -1;
  T := Lot[L].Obj[O].T; R := Lot[L].Obj[O].R;
  X := Lot[L].Obj[O].X; Y := Lot[L].Obj[O].Y;
  ObjDims(T, R, W, H);
  Case R Of
    0 : Begin X := X + MinI(N, W - 1); Y := Y + H; End;
    1 : Begin X := X - 1; Y := Y + MinI(N, H - 1); End;
    2 : Begin X := X + MinI(N, W - 1); Y := Y - 1; End;
  Else
    Begin X := X + W; Y := Y + MinI(N, H - 1); End;
  End;
  If TileOk(X, Y) Then FrontTile := Y * LW + X;
End;

{ bouts de l'escalier du terrain L : B (case devant la marche du bas,
  niveau 0) et H (palier derriere la marche du haut, niveau 1) }
Function StairEnds(L : LongInt; Var B, H : LongInt) : Boolean;
Var X, Y, Bx, By, Hx, Hy : LongInt;
Begin
  StairEnds := False; B := -1; H := -1;
  If (L < 0) Or (Up[L].StOk = 0) Then Exit;
  X := Up[L].StX; Y := Up[L].StY;
  Case Up[L].StR And 3 Of
    0 : Begin Bx := X; By := Y + 3; Hx := X; Hy := Y - 1; End;
    1 : Begin Bx := X - 1; By := Y; Hx := X + 3; Hy := Y; End;
    2 : Begin Bx := X; By := Y - 1; Hx := X; Hy := Y + 3; End;
  Else
    Begin Bx := X + 3; By := Y; Hx := X - 1; Hy := Y; End;
  End;
  If Not TileOk(Bx, By) Or Not TileOk(Hx, Hy) Then Exit;
  B := By * LW + Bx; H := Hy * LW + Hx;
  StairEnds := True;
End;

{ cases de l'objet (N-ieme case occupee) }
Function ObjTile(L, O, N : LongInt) : LongInt;
Var T, R, W, H : LongInt;
Begin
  T := Lot[L].Obj[O].T; R := Lot[L].Obj[O].R;
  ObjDims(T, R, W, H);
  If W >= H Then ObjTile := Lot[L].Obj[O].Y * LW + Lot[L].Obj[O].X + MinI(N, W - 1)
  Else ObjTile := (Lot[L].Obj[O].Y + MinI(N, H - 1)) * LW + Lot[L].Obj[O].X;
End;

{ l'arete entre une case et sa voisine directe est-elle libre ? }
Function TilesLinked(L, A, B : LongInt) : Boolean;
Var Ax, Ay, Bx, By : LongInt;
Begin
  TilesLinked := False;
  Ax := A Mod LW; Ay := A Div LW; Bx := B Mod LW; By := B Div LW;
  If (Bx = Ax + 1) And (By = Ay) Then TilesLinked := EdgeFree(L, Ax, Ay, 0)
  Else If (Bx = Ax - 1) And (By = Ay) Then TilesLinked := EdgeFree(L, Ax, Ay, 2)
  Else If (Bx = Ax) And (By = Ay + 1) Then TilesLinked := EdgeFree(L, Ax, Ay, 1)
  Else If (Bx = Ax) And (By = Ay - 1) Then TilesLinked := EdgeFree(L, Ax, Ay, 3);
End;

{ ==================================================================== }
{ Partie 9 : le quartier livre avec le jeu                              }
{ ==================================================================== }
{ Huit terrains le long de la rue des Erables : trois maisons meublees
  et habitees (famille Lavoie, famille Tremblay-Nguyen, Olivier Gagnon,
  colocataire celibataire), une maison meublee a vendre, deux terrains
  vacants a construire et deux terrains communautaires (parc des
  Tilleuls, cafe du Coin). La famille Bouchard attend un logement. Les
  maisons sont construites ici par programme (murs, portes, fenetres,
  sols, revetements, objets). }

Const
  { position des terrains dans le quartier (cases du quartier) ; les
    terrains de la rangee du bas sont tournes d'un demi-tour }
  LotNX : Array[0..NLOT - 1] Of LongInt = (2, 24, 46, 68, 68, 46, 24, 2, 90, 112, 112, 90);
  LotNY : Array[0..NLOT - 1] Of LongInt = (2, 2, 2, 2, 30, 30, 30, 30, 2, 2, 30, 30);
  LotNR : Array[0..NLOT - 1] Of LongInt = (0, 0, 0, 0, 2, 2, 2, 2, 0, 0, 2, 2);
  NBW = 134; NBH = 52;             { taille du quartier (cases) }
  { couleurs de vetements, cheveux, peaux, yeux }
  NCLOTH = 13;
  ClothR : Array[0..NCLOTH - 1] Of LongInt = (R_RED, R_BLUE, R_GREEN, R_PURPLE, R_PINK, R_CYAN, R_ORANGE, R_GOLD,
    R_WHITE, R_BLACK, R_WOODD, R_GRAY, R_SAGE);
  ClothName : Array[0..NCLOTH - 1] Of String[8] = ('Rouge', 'Bleu', 'Vert', 'Violet', 'Rose', 'Turquoise', 'Orange',
    'Jaune', 'Blanc', 'Noir', 'Brun', 'Gris', 'Kaki');
  NHAIRC = 8;
  HairR : Array[0..NHAIRC - 1] Of LongInt = (R_BLACK, R_WOODD, R_GOLD, R_ORANGE, R_GRAY, R_WHITE, R_WOOD, R_RED);
  HairCName : Array[0..NHAIRC - 1] Of String[9] = ('Noirs', 'Bruns', 'Blonds', 'Roux', 'Gris', 'Blancs',
    'Ch'#131'tains', 'Auburn');
  NHAIRS = 20;
  HairSName : Array[0..NHAIRS - 1] Of String[16] = ('Courts', 'Longs', 'Chignon', 'Queue', 'Fris'#130's',
    'Ras'#130's', 'Raie c'#147't'#130, 'Ondul'#130's', 'Carr'#130, 'Tresses', 'Frange', 'D'#130'grad'#130,
    'Boucles', 'Carr'#130' long', 'Carr'#130' flou', 'Gar'#135'onne', 'Effil'#130'e', 'Chignon bas', 'En brosse',
    'Mi-longs');
  { coupes proposees a la creation : femmes (et filles), hommes (et garcons) }
  NHSF = 15; NHSM = 6;
  HsF : Array[0..NHSF - 1] Of LongInt = (1, 10, 11, 7, 12, 8, 13, 14, 15, 16, 3, 2, 17, 9, 4);
  HsM : Array[0..NHSM - 1] Of LongInt = (0, 6, 18, 19, 4, 5);
  NSKIN = 4;
  SkinR : Array[0..NSKIN - 1] Of LongInt = (R_SKIN1, R_SKIN2, R_SKIN3, R_SKIN4);
  SkinName : Array[0..NSKIN - 1] Of String[8] = ('Claire', 'Moyenne', 'Mate', 'Fonc'#130'e');
  { couleurs des yeux (les cinq premieres gardent leur sens d'avant) ;
    + 16 = heterochromie (l'oeil gauche prend une autre couleur) }
  NEYES = 12;
  EyeName : Array[0..NEYES - 1] Of String[12] = ('Bruns', 'Noisette', 'Verts', 'Bleus', 'Gris',
    'Marron fonc'#130, 'Marron clair', 'Ambre', 'Vert clair', 'Sarcelle', 'Bleu clair', 'Bleu fonc'#130);
  EyeRGB : Array[0..NEYES - 1] Of LongInt = ($603818, $86622C, $4E8040, $4A7CC0, $7C8A94,
    $3C2210, $946234, $B8842C, $86AC64, $3A8C8C, $8CB8E4, $2A4E8C);
  EyeCRGB : Array[0..NEYES - 1] Of LongInt = ($3A1E0A, $9A6420, $9A7A2E, $7A90AC, $9A9686,
    $281408, $6A3E16, $8A5014, $B09A40, $7A7A44, $A0B4C4, $4A5070);
  TopSName : Array[0..3] Of String[16] = ('T-shirt', 'Chemise', 'Robe', 'Veston');
  BotSName : Array[0..2] Of String[10] = ('Pantalon', 'Short', 'Jupe');
  { formes du visage (les trois premieres gardent leur sens d'avant) }
  NFACES = 8;
  FaceName : Array[0..NFACES - 1] Of String[14] = ('Ovale', 'Rond', 'Carr'#130, 'Rectangulaire', 'Coeur', 'Diamant',
    'Triangle inv.', 'Poire');

Function EyeCol(E : LongInt) : LongInt;
Begin
  EyeCol := Nearest(EyeRGB[(E And 15) Mod NEYES]);
End;

Var
  BL : LongInt;                    { terrain en construction }

Procedure LotReset(L, K : LongInt; Nm, Ad : String; Pr : LongInt);
Var I : LongInt;
Begin
  FillChar(Lot[L], SizeOf(TLot), 0);
  Lot[L].Kind := K; Lot[L].Fam := -1; Lot[L].Name := Nm; Lot[L].Adresse := Ad; Lot[L].Price := Pr;
  For I := 0 To EN - 1 Do
  Begin
    Lot[L].WXa[I] := WP_SIDING; Lot[L].WXb[I] := WP_SIDING; Lot[L].WYa[I] := WP_SIDING; Lot[L].WYb[I] := WP_SIDING;
  End;
  BL := L;
End;

Procedure BFloor(X1, Y1, X2, Y2, F : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If TileOk(X, Y) Then Lot[BL].Flo[Y * LW + X] := F;
End;

{ arete horizontale (bord nord de (X, Y)) et verticale (bord ouest) }
Procedure BWX(X, Y, T : LongInt);
Begin
  If (X >= 0) And (X < LW) And (Y >= 0) And (Y <= LH) Then Lot[BL].WX[Y * EW + X] := T;
End;

Procedure BWY(X, Y, T : LongInt);
Begin
  If (X >= 0) And (X <= LW) And (Y >= 0) And (Y < LH) Then Lot[BL].WY[Y * EW + X] := T;
End;

{ murs autour des cases X1..X2, Y1..Y2 }
Procedure BRect(X1, Y1, X2, Y2 : LongInt);
Var X, Y : LongInt;
Begin
  For X := X1 To X2 Do Begin BWX(X, Y1, WT_WALL); BWX(X, Y2 + 1, WT_WALL); End;
  For Y := Y1 To Y2 Do Begin BWY(X1, Y, WT_WALL); BWY(X2 + 1, Y, WT_WALL); End;
End;

Procedure BHWall(X1, X2, Y : LongInt);
Var X : LongInt;
Begin
  For X := X1 To X2 Do BWX(X, Y, WT_WALL);
End;

Procedure BVWall(X, Y1, Y2 : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 Do BWY(X, Y, WT_WALL);
End;

{ revetement des faces de murs tournees vers les cases du rectangle }
Procedure BPaint(X1, Y1, X2, Y2, P : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      Lot[BL].WXb[Y * EW + X] := P;            { bord nord : cote sud de l'arete }
      Lot[BL].WXa[(Y + 1) * EW + X] := P;      { bord sud : cote nord }
      Lot[BL].WYb[Y * EW + X] := P;            { bord ouest : cote est }
      Lot[BL].WYa[Y * EW + X + 1] := P;        { bord est : cote ouest }
    End;
End;

{ revetement exterieur : faces tournees vers le dehors }
Procedure BExterior(P : LongInt);
Var X, Y : LongInt;
Begin
  FindRooms(BL);
  For Y := 0 To LH Do
    For X := 0 To LW - 1 Do
    Begin
      If (Y < LH) And (RoomOf[Y * LW + X] = 0) Then Lot[BL].WXb[Y * EW + X] := P;
      If (Y > 0) And (RoomOf[(Y - 1) * LW + X] = 0) Then Lot[BL].WXa[Y * EW + X] := P;
    End;
  For Y := 0 To LH - 1 Do
    For X := 0 To LW Do
    Begin
      If (X < LW) And (RoomOf[Y * LW + X] = 0) Then Lot[BL].WYb[Y * EW + X] := P;
      If (X > 0) And (RoomOf[Y * LW + X - 1] = 0) Then Lot[BL].WYa[Y * EW + X] := P;
    End;
End;

Function BObj(T, X, Y, R : LongInt) : LongInt;
Var N : LongInt;
Begin
  BObj := -1;
  N := Lot[BL].NObj;
  If N >= MAXOBJ Then Exit;
  FillChar(Lot[BL].Obj[N], SizeOf(TObj), 0);
  Lot[BL].Obj[N].T := T; Lot[BL].Obj[N].X := X; Lot[BL].Obj[N].Y := Y; Lot[BL].Obj[N].R := R And 3;
  Lot[BL].Obj[N].Day := -30;
  Inc(Lot[BL].NObj);
  BObj := N;
End;

Procedure BTrees(A, B, C : LongInt);
Var K, X, Y, N : LongInt;
Begin
  N := 0;
  For K := 0 To 40 Do
  Begin
    If N >= A Then Break;
    X := Hash(BL, K, 1) Mod LW; Y := Hash(BL, K, 2) Mod 6;
    If (Hash(BL, K, 3) And 1) = 0 Then Y := Y Else X := (X Mod 3) + 17 * (Hash(BL, K, 4) And 1);
    If (X < 1) Or (X > 18) Then Continue;
    If Y > 4 Then Continue;
    If (B And 1) = 0 Then Dummy := BObj(OB_TREE, X, Y, 0) Else Dummy := BObj(OB_PINE, X, Y, 0);
    B := B Shr 1 Or ((B And 1) Shl 7);
    Inc(N);
  End;
  If C <> 0 Then ;
End;

{ ---- les Viveos ---- }

Function NewPerson(Fi, La : String; Sx, St, Sk, Hc, Hs, Ey, Tc, Ts, Bc, Bs, Sg, As_ : LongInt) : LongInt;
Var P, K : LongInt;
Begin
  NewPerson := -1;
  P := 0;
  While (P < MAXP) And (Per[P].Used <> 0) Do Inc(P);
  If P >= MAXP Then Exit;
  FillChar(Per[P], SizeOf(TPerson), 0);
  With Per[P] Do
  Begin
    Used := 1; Alive := 1; Sex := Sx; Stage := St;
    Skin := Sk; Hair := Hc; HairS := Hs; Eyes := Ey; Face := Hash(P, 3, 5) Mod NFACES;
    Top := Tc; TopS := Ts; Bot := Bc; BotS := Bs; Sign := Sg; Asp := As_;
    Career := 255; Level := 0; Grade := 2;
    Fam := -1; Mother := -1; Father := -1; Spouse := -1;
    Id := NextId; Inc(NextId);
    First := Fi; Last := La;
    AgeD := 1 + Hash(P, 7, 9) Mod MaxI(1, AgeDays[St] - 1);
    GEye := ((Ey And 15) Mod NEYES) * 9; GHair := Hc * 9; GSkin := Sk * 9; GFace := Face * 9; Feat := Hash(P, Id, 13) And 255;
    For K := 0 To NPERS - 1 Do Pers[K] := SignPers[Sg Mod NSIGN, K];
    For K := 0 To NNEED - 1 Do Need[K] := 6000 + Hash(P, K, 11) Mod 3000;
    AspMeter := 50; AspPts := 0;
    For K := 0 To 3 Do Wants[K] := 0;
    For K := 0 To 2 Do Fears[K] := 0;
  End;
  InitPx(P);
  NewPerson := P;
End;

Procedure SetJob(P, C, L : LongInt);
Begin
  Per[P].Career := C; Per[P].Level := L; Per[P].Perf := 20;
End;

Procedure SetSkills(P, A, B, C, D, E, F, G : LongInt);
Begin
  Per[P].Skill[0] := A; Per[P].Skill[1] := B; Per[P].Skill[2] := C; Per[P].Skill[3] := D;
  Per[P].Skill[4] := E; Per[P].Skill[5] := F; Per[P].Skill[6] := G;
End;

Procedure SetRel(A, B, D, L : LongInt);
Begin
  If (A < 0) Or (B < 0) Then Exit;
  RelD[A, B] := D; RelD[B, A] := D; RelL[A, B] := L; RelL[B, A] := L;
  Meet(A, B);
End;

Procedure Marry(A, B : LongInt);
Begin
  Per[A].Spouse := B; Per[B].Spouse := A;
  SetLove(A, B, LV_MARRIED);
  AddMemory(A, ME_WED, B); AddMemory(B, ME_WED, A);
End;

Function NewFam(Nm : String; L, Money : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  While (F < MAXFAM) And (Fam[F].Used <> 0) Do Inc(F);
  NewFam := -1;
  If F >= MAXFAM Then Exit;
  FillChar(Fam[F], SizeOf(TFam), 0);
  Fam[F].Used := 1; Fam[F].Name := Nm; Fam[F].Lot := L; Fam[F].Funds := Money;
  If L >= 0 Then Lot[L].Fam := F;
  NewFam := F;
End;

Function FamCount(F : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To MAXP - 1 Do
    If (Per[P].Used <> 0) And (Per[P].Alive <> 0) And (Per[P].Fam = F) Then Inc(N);
  FamCount := N;
End;

{ valeur d'un terrain : terrain, murs, sols, objets }
Function LotValue(L : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := Lot[L].Price;
  For K := 0 To EN - 1 Do V := V + WtPrice[Lot[L].WX[K]] + WtPrice[Lot[L].WY[K]];
  For K := 0 To NTL - 1 Do V := V + FlPrice[Lot[L].Flo[K]];
  For K := 0 To Lot[L].NObj - 1 Do V := V + ObPrice[Lot[L].Obj[K].T];
  LotValue := V;
End;

{ ---- les maisons ---- }

Procedure BuildLavoie;
Begin
  LotReset(0, LK_HOME, 'Maison Lavoie', '12, rue des '#144'rables', 3000);
  BFloor(4, 11, 9, 15, 5); BFloor(10, 11, 15, 15, 1); BFloor(4, 6, 8, 10, 6); BFloor(9, 6, 11, 10, 4);
  BFloor(12, 6, 15, 10, 7); BFloor(14, 16, 14, 19, FL_PAVE); BFloor(12, 18, 17, 19, FL_PAVE);
  BRect(4, 6, 15, 15);
  BHWall(4, 15, 11); BVWall(9, 6, 10); BVWall(12, 6, 10); BVWall(10, 11, 15);
  BWX(6, 11, WT_DOOR); BWX(10, 11, WT_DOOR); BWX(13, 11, WT_DOOR); BWY(10, 13, WT_ARCH);
  BWX(14, 16, WT_DOOR);
  BWX(6, 16, WT_WINDOW); BWX(7, 16, WT_WINDOW); BWX(12, 16, WT_WINDOW); BWX(6, 6, WT_WINDOW); BWX(13, 6, WT_WINDOW);
  BWY(4, 8, WT_WINDOW); BWY(4, 13, WT_WINDOW); BWY(16, 8, WT_WINDOW); BWY(16, 13, WT_WINDOW);
  BPaint(4, 11, 9, 15, 4); BPaint(10, 11, 15, 15, 6); BPaint(4, 6, 8, 10, 9); BPaint(9, 6, 11, 10, 8);
  BPaint(12, 6, 15, 10, 1);
  BExterior(10);
  { cuisine }
  Dummy := BObj(OB_FRIDGE, 4, 11, 3); Dummy := BObj(OB_STOVE, 4, 12, 3); Dummy := BObj(OB_COUNTER, 4, 13, 3);
  Dummy := BObj(OB_KSINK, 4, 14, 3); Dummy := BObj(OB_COUNTER, 4, 15, 3);
  Dummy := BObj(OB_TABLE, 6, 13, 0); Dummy := BObj(OB_CHAIR, 6, 14, 2); Dummy := BObj(OB_CHAIR, 7, 14, 2);
  Dummy := BObj(OB_CHAIR, 6, 12, 0); Dummy := BObj(OB_CHAIR, 7, 12, 0);
  Dummy := BObj(OB_TRASH, 9, 11, 0); Dummy := BObj(OB_PLANT, 9, 15, 0); Dummy := BObj(OB_CLOCK, 7, 11, 0);
  Dummy := BObj(OB_LAMP, 8, 15, 0);
  { salon }
  Dummy := BObj(OB_SOFA, 11, 12, 0); Dummy := BObj(OB_COFFEE, 11, 13, 0); Dummy := BObj(OB_TV, 11, 15, 2);
  Dummy := BObj(OB_ARMCH, 14, 12, 1); Dummy := BObj(OB_BOOKS, 15, 11, 1); Dummy := BObj(OB_STEREO, 15, 14, 1);
  Dummy := BObj(OB_LAMP, 15, 15, 0); Dummy := BObj(OB_PLANT, 10, 15, 0); Dummy := BObj(OB_PAINTING, 12, 11, 0);
  Dummy := BObj(OB_PHONE, 13, 15, 2);
  { salle de bain }
  Dummy := BObj(OB_TOILET, 9, 6, 0); Dummy := BObj(OB_SINK, 10, 6, 0); Dummy := BObj(OB_SHOWER, 11, 6, 0);
  Dummy := BObj(OB_BATH, 9, 9, 2); Dummy := BObj(OB_WLAMP, 11, 10, 2);
  { chambre des parents }
  Dummy := BObj(OB_BED2, 5, 6, 0); Dummy := BObj(OB_NIGHT, 4, 6, 0); Dummy := BObj(OB_NIGHT, 7, 6, 0);
  Dummy := BObj(OB_DRESSER, 8, 7, 1); Dummy := BObj(OB_RUG, 5, 8, 0); Dummy := BObj(OB_LAMP, 8, 10, 0);
  Dummy := BObj(OB_MIRROR, 4, 10, 3);
  { chambre de Lea }
  Dummy := BObj(OB_BED1, 15, 6, 0); Dummy := BObj(OB_PC, 12, 6, 0); Dummy := BObj(OB_EASEL, 15, 9, 1);
  Dummy := BObj(OB_PLANT, 12, 10, 0); Dummy := BObj(OB_WLAMP, 14, 6, 0);
  { dehors }
  Dummy := BObj(OB_MAILBOX, 17, 18, 0); Dummy := BObj(OB_SCOPE, 12, 3, 0);
  Dummy := BObj(OB_TREE, 2, 2, 0); Dummy := BObj(OB_TREE, 17, 3, 0); Dummy := BObj(OB_TREE, 1, 12, 0);
  Dummy := BObj(OB_PINE, 18, 9, 0); Dummy := BObj(OB_PINE, 2, 17, 0); Dummy := BObj(OB_TREE, 7, 2, 0);
  Dummy := BObj(OB_FLOWERS, 5, 17, 0); Dummy := BObj(OB_FLOWERS, 6, 17, 0); Dummy := BObj(OB_FLOWERS, 8, 17, 0);
  Dummy := BObj(OB_FLOWERS, 9, 17, 0); Dummy := BObj(OB_HEDGE, 11, 17, 0); Dummy := BObj(OB_HEDGE, 12, 17, 0);
  Dummy := BObj(OB_BENCH, 2, 7, 3);
End;

Procedure BuildTremblay;
Begin
  LotReset(1, LK_HOME, 'Maison Tremblay-Nguyen', '27, rue des '#144'rables', 3500);
  BFloor(5, 10, 14, 14, 2); BFloor(5, 10, 6, 14, 12); BFloor(5, 5, 8, 9, 8); BFloor(9, 5, 10, 9, 3);
  BFloor(11, 5, 14, 9, 7); BFloor(12, 15, 12, 19, FL_PAVE); BFloor(16, 15, 18, 19, FL_CONCRETE);
  BRect(5, 5, 14, 14);
  BHWall(5, 14, 10); BVWall(9, 5, 9); BVWall(11, 5, 9);
  BWX(8, 10, WT_DOOR); BWX(10, 10, WT_DOOR); BWX(11, 10, WT_DOOR); BWX(12, 15, WT_DOOR);
  BWX(7, 15, WT_WINDOW); BWX(10, 15, WT_WINDOW); BWX(13, 15, WT_WINDOW); BWX(6, 5, WT_WINDOW); BWX(13, 5, WT_WINDOW);
  BWY(5, 7, WT_WINDOW); BWY(5, 12, WT_WINDOW); BWY(15, 7, WT_WINDOW); BWY(15, 12, WT_WINDOW);
  BPaint(5, 10, 14, 14, 0); BPaint(5, 5, 8, 9, 2); BPaint(9, 5, 10, 9, 8); BPaint(11, 5, 14, 9, 3);
  BExterior(7);
  Dummy := BObj(OB_FRIDGE, 5, 10, 3); Dummy := BObj(OB_STOVE, 5, 11, 3); Dummy := BObj(OB_COUNTER, 5, 12, 3);
  Dummy := BObj(OB_KSINK, 5, 13, 3); Dummy := BObj(OB_COUNTER, 5, 14, 3);
  Dummy := BObj(OB_TABLE, 7, 12, 0); Dummy := BObj(OB_CHAIR, 7, 11, 0); Dummy := BObj(OB_CHAIR, 8, 11, 0);
  Dummy := BObj(OB_CHAIR, 7, 13, 2); Dummy := BObj(OB_CHAIR, 8, 13, 2); Dummy := BObj(OB_TRASH, 7, 10, 0);
  Dummy := BObj(OB_SOFA, 12, 11, 0); Dummy := BObj(OB_TV, 13, 14, 2); Dummy := BObj(OB_ARMCH, 10, 12, 3);
  Dummy := BObj(OB_RUG, 12, 12, 0); Dummy := BObj(OB_CHESS, 9, 13, 0); Dummy := BObj(OB_BOOKS, 14, 10, 1);
  Dummy := BObj(OB_LAMP, 14, 14, 0); Dummy := BObj(OB_PLANT, 14, 13, 0); Dummy := BObj(OB_PHONE, 14, 12, 3);
  Dummy := BObj(OB_PAINTING, 13, 10, 0); Dummy := BObj(OB_CLOCK, 6, 10, 0);
  { phase 2b : l'ancienne chambre du rez-de-chaussee devient le hall de
    l'escalier ; les chambres et une salle de bain sont a l'etage }
  Dummy := BObj(OB_STAIRS, 6, 6, 0); Dummy := BObj(OB_DRESSER, 5, 8, 3); Dummy := BObj(OB_LAMP, 8, 5, 0);
  Dummy := BObj(OB_PLANT, 8, 8, 0);
  Dummy := BObj(OB_TOILET, 9, 5, 0); Dummy := BObj(OB_SHOWER, 10, 5, 0); Dummy := BObj(OB_SINK, 9, 8, 3);
  Dummy := BObj(OB_PC, 14, 5, 0);
  Dummy := BObj(OB_ARMCH, 11, 6, 3); Dummy := BObj(OB_PLANT, 12, 8, 0);
  Dummy := BObj(OB_AQUA, 13, 9, 2); Dummy := BObj(OB_WLAMP, 12, 5, 0);
  Dummy := BObj(OB_MAILBOX, 15, 18, 0); Dummy := BObj(OB_GYM, 17, 8, 3);
  Dummy := BObj(OB_TREE, 2, 3, 0); Dummy := BObj(OB_TREE, 17, 2, 0); Dummy := BObj(OB_PINE, 2, 16, 0);
  Dummy := BObj(OB_TREE, 18, 13, 0); Dummy := BObj(OB_PINE, 9, 2, 0);
  Dummy := BObj(OB_FLOWERS, 8, 16, 0); Dummy := BObj(OB_FLOWERS, 9, 16, 0); Dummy := BObj(OB_FLOWERS, 10, 16, 0);
  Dummy := BObj(OB_HEDGE, 2, 10, 0); Dummy := BObj(OB_HEDGE, 2, 11, 0);
  { l'etage : hall (palier et tremie de l'escalier), chambre des parents,
    chambre de Mai, salle de bain }
  SwapLot(1);
  BFloor(5, 5, 14, 14, 1); BFloor(10, 5, 14, 9, 7); BFloor(10, 10, 14, 14, 8); BFloor(5, 11, 9, 14, 3);
  BFloor(6, 6, 6, 8, 0);
  BRect(5, 5, 14, 14);
  BVWall(10, 5, 14); BHWall(10, 14, 10); BHWall(5, 9, 11);
  BWY(10, 7, WT_DOOR); BWY(10, 11, WT_DOOR); BWX(7, 11, WT_DOOR);
  BWX(12, 5, WT_WINDOW); BWX(7, 15, WT_WINDOW); BWX(12, 15, WT_WINDOW); BWY(15, 7, WT_WINDOW); BWY(15, 12, WT_WINDOW);
  BWY(5, 12, WT_WINDOW); BWX(8, 5, WT_WINDOW);
  BPaint(5, 5, 9, 10, 6); BPaint(10, 5, 14, 9, 1); BPaint(10, 10, 14, 14, 9); BPaint(5, 11, 9, 14, 8);
  BExterior(7);
  Dummy := BObj(OB_BED2, 12, 5, 0); Dummy := BObj(OB_NIGHT, 14, 5, 0); Dummy := BObj(OB_NIGHT, 11, 5, 0);
  Dummy := BObj(OB_DRESSER, 14, 8, 1); Dummy := BObj(OB_LAMP, 10, 9, 0); Dummy := BObj(OB_RUG, 12, 7, 0);
  Dummy := BObj(OB_BED1, 14, 12, 1); Dummy := BObj(OB_ARMCH, 11, 13, 1); Dummy := BObj(OB_PLANT, 10, 14, 0);
  Dummy := BObj(OB_BOOKS, 13, 10, 0); Dummy := BObj(OB_LAMP, 14, 14, 0); Dummy := BObj(OB_PAINTING, 12, 10, 0);
  Dummy := BObj(OB_TOILET, 5, 12, 3); Dummy := BObj(OB_BATH, 5, 14, 2); Dummy := BObj(OB_SINK, 9, 12, 1);
  Dummy := BObj(OB_MIRROR, 9, 13, 1);
  Dummy := BObj(OB_PLANT, 9, 5, 0); Dummy := BObj(OB_CLOCK, 9, 10, 1); Dummy := BObj(OB_LAMP, 5, 10, 0);
  SwapLot(1);
  Up[1].Has := 1;
End;

Procedure BuildGagnon;
Begin
  LotReset(2, LK_HOME, 'Studio Gagnon', '5, avenue du Parc', 2500);
  BFloor(6, 7, 13, 13, 1); BFloor(6, 7, 8, 9, 3); BFloor(11, 14, 11, 19, FL_PAVE);
  BRect(6, 7, 13, 13);
  BVWall(9, 7, 9); BHWall(6, 8, 10);
  BWY(9, 8, WT_DOOR); BWX(11, 14, WT_DOOR);
  BWX(8, 14, WT_WINDOW); BWX(12, 14, WT_WINDOW); BWX(11, 7, WT_WINDOW); BWX(12, 7, WT_WINDOW);
  BWY(6, 12, WT_WINDOW); BWY(14, 9, WT_WINDOW); BWY(14, 12, WT_WINDOW);
  BPaint(6, 7, 13, 13, 5); BPaint(6, 7, 8, 9, 8);
  BExterior(12);
  Dummy := BObj(OB_TOILET, 6, 7, 0); Dummy := BObj(OB_SHOWER, 7, 7, 0); Dummy := BObj(OB_SINK, 6, 9, 3);
  Dummy := BObj(OB_FRIDGE, 10, 7, 0); Dummy := BObj(OB_STOVE, 11, 7, 0); Dummy := BObj(OB_KSINK, 12, 7, 0);
  Dummy := BObj(OB_COUNTER, 13, 7, 0);
  Dummy := BObj(OB_TABLE, 6, 11, 0); Dummy := BObj(OB_CHAIR, 6, 12, 2); Dummy := BObj(OB_CHAIR, 7, 12, 2);
  Dummy := BObj(OB_BED1, 13, 10, 0); Dummy := BObj(OB_PC, 9, 13, 2); Dummy := BObj(OB_ARMCH, 10, 10, 0);
  Dummy := BObj(OB_TV, 10, 12, 2); Dummy := BObj(OB_TRASH, 9, 9, 0); Dummy := BObj(OB_PLANT, 13, 13, 0);
  Dummy := BObj(OB_LAMP, 12, 13, 0); Dummy := BObj(OB_MIRROR, 8, 10, 0); Dummy := BObj(OB_PAINTING, 13, 8, 1);
  Dummy := BObj(OB_MAILBOX, 14, 18, 0);
  Dummy := BObj(OB_TREE, 2, 2, 0); Dummy := BObj(OB_TREE, 17, 3, 0); Dummy := BObj(OB_PINE, 3, 15, 0);
  Dummy := BObj(OB_TREE, 17, 16, 0); Dummy := BObj(OB_FLOWERS, 7, 15, 0); Dummy := BObj(OB_FLOWERS, 8, 15, 0);
End;

Procedure BuildForSale;
Begin
  LotReset(3, LK_HOME, 'Maison '#133' vendre', '41, rue des '#144'rables', 3000);
  BFloor(6, 11, 13, 14, 1); BFloor(6, 7, 10, 10, 8); BFloor(11, 7, 13, 10, 3); BFloor(10, 15, 10, 19, FL_PAVE);
  BRect(6, 7, 13, 14);
  BHWall(6, 13, 11); BVWall(11, 7, 10);
  BWX(8, 11, WT_DOOR); BWX(12, 11, WT_DOOR); BWX(10, 15, WT_DOOR);
  BWX(7, 15, WT_WINDOW); BWX(12, 15, WT_WINDOW); BWX(8, 7, WT_WINDOW); BWX(12, 7, WT_WINDOW);
  BWY(6, 9, WT_WINDOW); BWY(6, 13, WT_WINDOW); BWY(14, 9, WT_WINDOW); BWY(14, 13, WT_WINDOW);
  BPaint(6, 11, 13, 14, 0); BPaint(6, 7, 10, 10, 2); BPaint(11, 7, 13, 10, 8);
  BExterior(11);
  Dummy := BObj(OB_TOILET, 11, 7, 0); Dummy := BObj(OB_SINK, 12, 7, 0); Dummy := BObj(OB_SHOWER, 13, 7, 0);
  Dummy := BObj(OB_BED2, 7, 7, 0); Dummy := BObj(OB_NIGHT, 9, 7, 0); Dummy := BObj(OB_LAMP, 10, 10, 0);
  Dummy := BObj(OB_FRIDGE, 6, 11, 3); Dummy := BObj(OB_STOVE, 6, 12, 3); Dummy := BObj(OB_COUNTER, 6, 13, 3);
  Dummy := BObj(OB_KSINK, 6, 14, 3);
  Dummy := BObj(OB_TABLE, 8, 13, 0); Dummy := BObj(OB_CHAIR, 8, 14, 2); Dummy := BObj(OB_CHAIR, 9, 14, 2);
  Dummy := BObj(OB_CHAIR, 8, 12, 0); Dummy := BObj(OB_CHAIR, 9, 12, 0);
  Dummy := BObj(OB_SOFA, 11, 12, 0); Dummy := BObj(OB_TV, 12, 14, 2); Dummy := BObj(OB_TRASH, 13, 11, 0);
  Dummy := BObj(OB_MAILBOX, 15, 18, 0);
  Dummy := BObj(OB_TREE, 3, 3, 0); Dummy := BObj(OB_PINE, 17, 4, 0); Dummy := BObj(OB_TREE, 2, 16, 0);
End;

Procedure BuildEmpty(L : LongInt; Ad : String; Pr : LongInt);
Begin
  LotReset(L, LK_HOME, 'Terrain vacant', Ad, Pr);
  Dummy := BObj(OB_MAILBOX, 15, 18, 0);
  Dummy := BObj(OB_TREE, 3, 3, 0); Dummy := BObj(OB_TREE, 16, 2, 0);
  If L = 5 Then Begin Dummy := BObj(OB_PINE, 2, 15, 0); Dummy := BObj(OB_PINE, 17, 12, 0); End;
End;

Procedure BuildPark;
Var X : LongInt;
Begin
  LotReset(6, LK_COMMU, 'Parc des Tilleuls', 'Place des Tilleuls', 0);
  BFloor(9, 2, 10, 19, FL_PAVE); BFloor(3, 9, 16, 10, FL_PAVE);
  For X := 0 To 5 Do
  Begin
    Dummy := BObj(OB_TREE, 2 + X * 3, 3, 0);
    Dummy := BObj(OB_TREE, 2 + X * 3, 15, 0);
  End;
  Dummy := BObj(OB_PINE, 4, 6, 0); Dummy := BObj(OB_PINE, 15, 6, 0); Dummy := BObj(OB_PINE, 4, 13, 0);
  Dummy := BObj(OB_BENCH, 6, 8, 0); Dummy := BObj(OB_BENCH, 12, 8, 0); Dummy := BObj(OB_BENCH, 6, 11, 2);
  Dummy := BObj(OB_BENCH, 12, 11, 2); Dummy := BObj(OB_FLOWERS, 8, 7, 0); Dummy := BObj(OB_FLOWERS, 11, 7, 0);
  Dummy := BObj(OB_FLOWERS, 8, 12, 0); Dummy := BObj(OB_FLOWERS, 11, 12, 0); Dummy := BObj(OB_SCOPE, 16, 12, 0);
  Dummy := BObj(OB_LAMP, 8, 9, 0); Dummy := BObj(OB_LAMP, 11, 10, 0); Dummy := BObj(OB_TRASH, 11, 9, 0);
  { phase 2b : jeux d'enfants, tables de pique-nique, abribus }
  Dummy := BObj(OB_SWING, 4, 11, 0); Dummy := BObj(OB_SWING, 14, 11, 0);
  Dummy := BObj(OB_PICNIC, 4, 7, 0); Dummy := BObj(OB_PICNIC, 14, 7, 0);
  Dummy := BObj(OB_BUSSTOP, 13, 18, 0);
End;

Procedure BuildCafe;
Begin
  LotReset(7, LK_COMMU, 'Caf'#130' du Coin', '2, rue des '#144'rables', 0);
  BFloor(5, 6, 14, 13, 5); BFloor(9, 14, 10, 19, FL_PAVE); BFloor(3, 15, 16, 17, FL_CONCRETE);
  BRect(5, 6, 14, 13);
  BWX(9, 14, WT_DOOR); BWX(10, 14, WT_DOOR);
  BWX(6, 14, WT_WINDOW); BWX(7, 14, WT_WINDOW); BWX(12, 14, WT_WINDOW); BWX(13, 14, WT_WINDOW);
  BWY(5, 9, WT_WINDOW); BWY(15, 9, WT_WINDOW); BWX(8, 6, WT_WINDOW); BWX(11, 6, WT_WINDOW);
  BPaint(5, 6, 14, 13, 6);
  BExterior(7);
  Dummy := BObj(OB_CAFECTR, 6, 7, 0); Dummy := BObj(OB_KSINK, 9, 6, 0);
  Dummy := BObj(OB_STOVE, 10, 6, 0); Dummy := BObj(OB_FRIDGE, 12, 6, 0); Dummy := BObj(OB_COUNTER, 13, 6, 0);
  Dummy := BObj(OB_TABLE, 6, 9, 0); Dummy := BObj(OB_CHAIR, 6, 10, 2); Dummy := BObj(OB_CHAIR, 7, 10, 2);
  Dummy := BObj(OB_TABLE, 11, 9, 0); Dummy := BObj(OB_CHAIR, 11, 10, 2); Dummy := BObj(OB_CHAIR, 12, 10, 2);
  Dummy := BObj(OB_TABLE, 6, 12, 0); Dummy := BObj(OB_CHAIR, 6, 11, 0); Dummy := BObj(OB_CHAIR, 7, 11, 0);
  Dummy := BObj(OB_PIANO, 12, 12, 2); Dummy := BObj(OB_PLANT, 14, 13, 0); Dummy := BObj(OB_PLANT, 5, 13, 0);
  Dummy := BObj(OB_LAMP, 14, 7, 0); Dummy := BObj(OB_PAINTING, 8, 6, 0); Dummy := BObj(OB_CLOCK, 11, 6, 0);
  Dummy := BObj(OB_BENCH, 4, 16, 0); Dummy := BObj(OB_BENCH, 14, 16, 0); Dummy := BObj(OB_TREE, 2, 3, 0);
  Dummy := BObj(OB_TREE, 17, 3, 0); Dummy := BObj(OB_FLOWERS, 7, 15, 0); Dummy := BObj(OB_FLOWERS, 12, 15, 0);
  Dummy := BObj(OB_METRO, 2, 18, 0); Dummy := BObj(OB_BUSSTOP, 15, 18, 0);
End;

{ ---- phase 2b : terrains communautaires du centre-ville ---- }
{ chapelle Saint-Laurent : nef, bancs, autel, vitraux (fenetres) }
Procedure BuildChapel;
Var Y : LongInt;
Begin
  LotReset(8, LK_COMMU, 'Chapelle Saint-Laurent', '40, rue des '#144'rables', 0);
  BFloor(6, 3, 13, 14, 10); BFloor(9, 6, 10, 14, 6); BFloor(9, 15, 10, 19, FL_PAVE); BFloor(3, 17, 16, 17, FL_CONCRETE);
  BRect(6, 3, 13, 14);
  BWX(9, 15, WT_DOOR); BWX(10, 15, WT_DOOR);
  For Y := 0 To 3 Do Begin BWY(6, 5 + Y * 2, WT_WINDOW); BWY(14, 5 + Y * 2, WT_WINDOW); End;
  BWX(8, 3, WT_WINDOW); BWX(11, 3, WT_WINDOW);
  BPaint(6, 3, 13, 14, 12);
  BExterior(7);
  Dummy := BObj(OB_ALTAR, 9, 4, 0); Dummy := BObj(OB_ARCH, 9, 6, 0);
  For Y := 0 To 3 Do
  Begin
    Dummy := BObj(OB_PEW, 7, 8 + Y * 2, 0); Dummy := BObj(OB_PEW, 11, 8 + Y * 2, 0);
  End;
  Dummy := BObj(OB_PLANT, 7, 4, 0); Dummy := BObj(OB_PLANT, 12, 4, 0); Dummy := BObj(OB_LAMP, 7, 6, 0);
  Dummy := BObj(OB_LAMP, 12, 6, 0); Dummy := BObj(OB_FLOWERS, 8, 4, 0); Dummy := BObj(OB_FLOWERS, 11, 4, 0);
  Dummy := BObj(OB_TREE, 2, 4, 0); Dummy := BObj(OB_TREE, 17, 4, 0); Dummy := BObj(OB_PINE, 3, 12, 0);
  Dummy := BObj(OB_PINE, 16, 12, 0); Dummy := BObj(OB_BENCH, 4, 16, 0); Dummy := BObj(OB_BUSSTOP, 14, 18, 0);
  Dummy := BObj(OB_FLOWERS, 7, 16, 0); Dummy := BObj(OB_FLOWERS, 12, 16, 0);
End;

{ hopital du Centre : accueil, salle d'attente, chambres }
Procedure BuildHospital;
Var X : LongInt;
Begin
  LotReset(9, LK_COMMU, 'H'#147'pital du Centre', '44, rue des '#144'rables', 0);
  BFloor(3, 3, 16, 13, 3); BFloor(3, 3, 16, 7, 4); BFloor(9, 14, 10, 19, FL_PAVE); BFloor(2, 15, 17, 16, FL_CONCRETE);
  BRect(3, 3, 16, 13);
  BHWall(3, 16, 8); BWX(5, 8, WT_DOOR); BWX(10, 8, WT_DOOR); BWX(14, 8, WT_DOOR);
  BVWall(7, 3, 7); BVWall(12, 3, 7);
  BWX(9, 14, WT_DOOR); BWX(10, 14, WT_DOOR);
  For X := 0 To 3 Do Begin BWX(4 + X * 4, 3, WT_WINDOW); BWX(4 + X * 4, 14, WT_WINDOW); End;
  BWY(3, 10, WT_WINDOW); BWY(17, 10, WT_WINDOW);
  BPaint(3, 3, 16, 13, 1); BPaint(3, 8, 16, 13, 0);
  BExterior(10);
  { chambres (au fond) : lits d'hopital }
  Dummy := BObj(OB_HOSPBED, 4, 4, 0); Dummy := BObj(OB_NIGHT, 6, 4, 0);
  Dummy := BObj(OB_HOSPBED, 9, 4, 0); Dummy := BObj(OB_NIGHT, 11, 4, 0);
  Dummy := BObj(OB_HOSPBED, 14, 4, 0); Dummy := BObj(OB_NIGHT, 16, 4, 0);
  Dummy := BObj(OB_PLANT, 6, 7, 0); Dummy := BObj(OB_PLANT, 15, 7, 0);
  { accueil et salle d'attente }
  Dummy := BObj(OB_COUNTER, 12, 9, 0); Dummy := BObj(OB_COUNTER, 13, 9, 0); Dummy := BObj(OB_PHONE, 14, 9, 0);
  Dummy := BObj(OB_CHAIR, 12, 10, 0);
  For X := 0 To 3 Do Dummy := BObj(OB_CHAIR, 4 + X, 12, 0);
  Dummy := BObj(OB_COFFEE, 5, 11, 0); Dummy := BObj(OB_PLANT, 3, 9, 0); Dummy := BObj(OB_AQUA, 8, 9, 0);
  Dummy := BObj(OB_CLOCK, 9, 8, 2); Dummy := BObj(OB_LAMP, 16, 13, 0); Dummy := BObj(OB_TRASH, 11, 12, 0);
  Dummy := BObj(OB_TREE, 1, 17, 0); Dummy := BObj(OB_TREE, 18, 17, 0); Dummy := BObj(OB_BENCH, 5, 16, 0);
  Dummy := BObj(OB_BUSSTOP, 13, 18, 0); Dummy := BObj(OB_METRO, 3, 18, 0);
End;

{ musee des Sciences et des Arts : expositions, sculptures, tableaux }
Procedure BuildMuseum;
Var X : LongInt;
Begin
  LotReset(10, LK_COMMU, 'Mus'#130'e des Sciences et des Arts', '9, rue des '#144'rables', 0);
  BFloor(3, 3, 16, 13, 10); BFloor(6, 6, 13, 10, 2); BFloor(9, 14, 10, 19, FL_PAVE); BFloor(2, 15, 17, 17, FL_PAVE);
  BRect(3, 3, 16, 13);
  BWX(9, 14, WT_DOOR); BWX(10, 14, WT_DOOR);
  BWX(5, 14, WT_WINDOW); BWX(14, 14, WT_WINDOW); BWY(3, 8, WT_WINDOW); BWY(17, 8, WT_WINDOW);
  BPaint(3, 3, 16, 13, 12);
  BExterior(7);
  For X := 0 To 4 Do Dummy := BObj(OB_EXHIB, 4 + X * 3, 3, 0);
  Dummy := BObj(OB_EXHIB, 3, 7, 3); Dummy := BObj(OB_EXHIB, 16, 7, 1);
  Dummy := BObj(OB_SCULPT, 7, 8, 0); Dummy := BObj(OB_SCULPT, 12, 8, 2); Dummy := BObj(OB_SCULPT, 9, 11, 2);
  For X := 0 To 2 Do Dummy := BObj(OB_PAINTING, 5 + X * 4, 3, 0);
  Dummy := BObj(OB_BENCH, 9, 7, 0); Dummy := BObj(OB_PLANT, 3, 13, 0); Dummy := BObj(OB_PLANT, 16, 13, 0);
  Dummy := BObj(OB_LAMP, 3, 3, 0); Dummy := BObj(OB_LAMP, 16, 3, 0); Dummy := BObj(OB_CLOCK, 9, 13, 0);
  Dummy := BObj(OB_TREE, 1, 3, 0); Dummy := BObj(OB_TREE, 18, 3, 0); Dummy := BObj(OB_BENCH, 6, 16, 0);
  Dummy := BObj(OB_METRO, 14, 18, 0); Dummy := BObj(OB_FLOWERS, 4, 16, 0); Dummy := BObj(OB_FLOWERS, 15, 16, 0);
End;

{ ecole primaire des Erables : classe, tableau, pupitres, cour }
Procedure BuildSchool;
Var X, Y : LongInt;
Begin
  LotReset(11, LK_COMMU, #144'cole des '#144'rables', '11, rue des '#144'rables', 0);
  BFloor(3, 3, 16, 11, 9); BFloor(9, 12, 10, 19, FL_PAVE); BFloor(2, 13, 17, 17, FL_CONCRETE);
  BRect(3, 3, 16, 11);
  BWX(9, 12, WT_DOOR); BWX(10, 12, WT_DOOR);
  For X := 0 To 3 Do BWX(4 + X * 4, 3, WT_WINDOW);
  BWX(5, 12, WT_WINDOW); BWX(14, 12, WT_WINDOW);
  BPaint(3, 3, 16, 11, 4);
  BExterior(12);
  Dummy := BObj(OB_BOARD, 9, 3, 0); Dummy := BObj(OB_DESK, 6, 4, 0); Dummy := BObj(OB_CHAIR, 6, 5, 2);
  For Y := 0 To 1 Do
    For X := 0 To 3 Do
    Begin
      Dummy := BObj(OB_DESK, 5 + X * 3, 7 + Y * 2, 0);
      Dummy := BObj(OB_CHAIR, 5 + X * 3, 8 + Y * 2, 0);
    End;
  Dummy := BObj(OB_BOOKS, 15, 4, 1); Dummy := BObj(OB_PLANT, 3, 3, 0); Dummy := BObj(OB_CLOCK, 12, 3, 0);
  Dummy := BObj(OB_PAINTING, 5, 3, 0); Dummy := BObj(OB_SCOPE, 16, 9, 0);
  { la cour : balancoire, bancs ; l'arret de l'autobus }
  Dummy := BObj(OB_SWING, 4, 15, 0); Dummy := BObj(OB_SWING, 13, 15, 0); Dummy := BObj(OB_BENCH, 7, 14, 0);
  Dummy := BObj(OB_BENCH, 11, 14, 0); Dummy := BObj(OB_TREE, 1, 14, 0); Dummy := BObj(OB_TREE, 18, 14, 0);
  Dummy := BObj(OB_BUSSTOP, 14, 18, 0); Dummy := BObj(OB_TRASH, 8, 16, 0);
End;

{ le quartier de depart }
Procedure NewHood0;
Var F, A, B, C, D, E, G, H, I : LongInt;
Begin
  FillChar(Per, SizeOf(Per), 0);
  FillChar(Fam, SizeOf(Fam), 0);
  FillChar(RelD, SizeOf(RelD), 0); FillChar(RelL, SizeOf(RelL), 0); FillChar(RelF, SizeOf(RelF), 0);
  FillChar(Up, SizeOf(Up), 0); CurLv := 0; ViewLv := 0;
  NextId := 1; Day := 0; Minute := 7 * 60 + 30; SubStep := 0; NextBillDay := 2;
  BuildLavoie; BuildTremblay; BuildGagnon; BuildForSale;
  BuildEmpty(4, '8, rue des '#144'rables', 3000); BuildEmpty(5, '16, rue des '#144'rables', 4500);
  BuildPark; BuildCafe;
  BuildChapel; BuildHospital; BuildMuseum; BuildSchool;
  { famille Lavoie }
  F := NewFam('Lavoie', 0, 8500);
  A := NewPerson('Martin', 'Lavoie', 1, AG_ADULTE, 0, 1, 0, 3, 1, 1, 11, 0, 9, A_FORTUNE);
  B := NewPerson('Sophie', 'Lavoie', 0, AG_ADULTE, 0, 3, 1, 2, 2, 2, 2, 2, 6, A_FAMILLE);
  C := NewPerson('L'#130'a', 'Lavoie', 0, AG_ENFANT, 0, 3, 3, 2, 7, 0, 1, 1, 2, A_GRANDIR);
  Per[A].Fam := F; Per[B].Fam := F; Per[C].Fam := F;
  Per[C].Mother := B; Per[C].Father := A;
  SetJob(A, CA_INFO, 2); SetSkills(A, 1, 2, 1, 1, 3, 1, 0);
  SetJob(B, CA_MEDECINE, 1); SetSkills(B, 4, 0, 2, 1, 2, 1, 2);
  SetJob(C, CA_ECOLE, 1); SetSkills(C, 0, 0, 0, 1, 1, 2, 0);
  Marry(A, B); SetRel(A, B, 55, 78); SetRel(A, C, 50, 70); SetRel(B, C, 60, 80);
  Per[A].Face := 2; Per[B].Face := 0; Per[C].Face := 1;
  { ages de depart fixes (la partie de demonstration ne change pas d'une graine a l'autre) }
  Per[A].AgeD := 8; Per[B].AgeD := 5; Per[C].AgeD := 3;
  { les parents de Martin, decedes : l'arbre de Lea montre trois generations }
  D := NewPerson('G'#130'rard', 'Lavoie', 1, AG_AINE, 0, 4, 0, 3, 11, 1, 11, 0, 4, A_FAMILLE);
  E := NewPerson('Monique', 'Lavoie', 0, AG_AINE, 0, 5, 2, 0, 3, 0, 10, 2, 7, A_FAMILLE);
  If (D >= 0) And (E >= 0) Then
  Begin
    Marry(D, E);
    Per[D].Alive := 0; Per[E].Alive := 0; PX[D].Died := -3; PX[E].Died := -1; PX[D].Cause := DC_OLD; PX[E].Cause := DC_OLD;
    Per[E].Spouse := -1;
    Per[A].Mother := E; Per[A].Father := D;
    PX[D].EyeA := 3; PX[D].EyeB := 3; PX[E].EyeA := 0; PX[E].EyeB := 3;
    PX[A].EyeA := 3; PX[A].EyeB := 3;
    SetRel(A, D, 40, 70); SetRel(A, E, 45, 75);
  End;
  { famille Tremblay-Nguyen }
  F := NewFam('Tremblay-Nguyen', 1, 12300);
  D := NewPerson('Julien', 'Tremblay', 1, AG_ADULTE, 1, 0, 0, 0, 0, 0, 1, 0, 0, A_POPULAR);
  E := NewPerson('Linh', 'Nguyen', 0, AG_ADULTE, 2, 0, 2, 0, 8, 1, 9, 2, 5, A_SAVOIR);
  G := NewPerson('Mai', 'Nguyen', 0, AG_AINE, 2, 4, 2, 0, 3, 1, 10, 0, 3, A_FAMILLE);
  Per[D].Fam := F; Per[E].Fam := F; Per[G].Fam := F;
  Per[E].Mother := G;
  SetJob(D, CA_CUISINE, 3); SetSkills(D, 5, 0, 2, 3, 0, 2, 1);
  SetJob(E, CA_SCIENCES, 4); SetSkills(E, 1, 4, 1, 1, 6, 1, 3);
  SetSkills(G, 7, 1, 3, 0, 2, 5, 4);
  Marry(D, E); SetRel(D, E, 60, 82); SetRel(E, G, 55, 75); SetRel(D, G, 30, 45);
  Per[G].AgeD := 5;
  { Olivier Gagnon, colocataire celibataire }
  F := NewFam('Gagnon', 2, 4200);
  H := NewPerson('Olivier', 'Gagnon', 1, AG_ADULTE, 3, 0, 4, 0, 2, 0, 1, 0, 8, A_FORTUNE);
  Per[H].Fam := F;
  SetSkills(H, 1, 1, 2, 1, 1, 3, 0);
  { famille Bouchard (sans maison) }
  F := NewFam('Bouchard', -1, 20000);
  I := NewPerson('Nathalie', 'Bouchard', 0, AG_ADULTE, 1, 2, 1, 3, 3, 1, 9, 0, 4, A_POPULAR);
  C := NewPerson('Samuel', 'Bouchard', 1, AG_ADO, 1, 2, 0, 3, 6, 0, 1, 0, 10, A_GRANDIR);
  Per[I].Fam := F; Per[C].Fam := F; Per[C].Mother := I;
  SetJob(I, CA_AFFAIRES, 0); SetJob(C, CA_ECOLE, 6);
  SetSkills(I, 1, 0, 3, 1, 1, 1, 1);
  SetRel(I, C, 50, 72);
  { voisins }
  SetRel(A, D, 10, 22); SetRel(B, E, 15, 30); SetRel(H, D, 30, 55); SetRel(H, A, 5, 12);
  SetRel(B, G, 20, 35); SetRel(H, E, 5, 10);
  For A := 0 To MAXP - 1 Do
    If Per[A].Used <> 0 Then AddMemory(A, ME_MOVE, -1);
  CurLot := -1; CurFam := -1;
End;

{ ==================================================================== }
{ Partie 10 : horloge, besoins, humeur, competences                     }
{ ==================================================================== }

Const
  SUBMIN = 25;                     { pas de simulation par minute virtuelle }
  MAXACT = 12;
  AK_FAM = 0; AK_MAIL = 1; AK_DELIV = 2; AK_VISIT = 3;
  { phase 2b : personnages de service, Faucheuse, fantome (AK_SOCW = 4 plus bas) }
  AK_MAID = 5; AK_GARDEN = 6; AK_REPAIR = 7; AK_NANNY = 8; AK_FIREM = 9; AK_POLICE = 10; AK_BURGLAR = 11;
  AK_BAILIFF = 12; AK_REAPER = 13; AK_GHOST = 14;
  HO_NONE = 0; HO_PLATE = 1; HO_DIRTY = 2; HO_BOOK = 3; HO_NEWS = 4; HO_PIZZA = 5; HO_MAIL = 6; HO_PHONE = 7;
  HO_BRUSH = 8; HO_WRENCH = 9; HO_GIFT = 10; HO_TRASH = 11; HO_CUP = 12;
  { bulles : icones }
  IC_FOOD = 1; IC_SEAT = 2; IC_WC = 3; IC_BED = 4; IC_SHOWER = 5; IC_FUN = 6; IC_SOCIAL = 7; IC_ENVIR = 8;
  IC_HEART = 9; IC_ZAP = 10; IC_SUN = 11; IC_MONEY = 12; IC_HOUSE = 13; IC_CAR = 14; IC_NOTE = 15; IC_BOOK = 16;
  IC_BALL = 17; IC_DOG = 18; IC_STAR = 19; IC_QUEST = 20; IC_CUP = 21; IC_FLOWER = 22; IC_SKULL = 23; IC_TV = 24;
  IC_PIZZA = 25; IC_WRENCH = 26; IC_BRAIN = 27; IC_CHEF = 28; IC_DUMBBELL = 29; IC_PALETTE = 30; IC_SPARK = 31;
  IC_MAIL = 32; IC_PHONE = 33; IC_MUSIC = 34; IC_CLOUD = 35; IC_ANGRY = 36; IC_LAUGH = 37; IC_SCHOOL = 38;
  IC_SLEEP = 39; IC_GIFT = 40; IC_CHESS = 41; IC_SCOPE = 42; IC_MIRROR = 43; IC_TRASH = 44; IC_PLATE = 45;
  IC_RING = 46; IC_BABY = 47; IC_CAKE = 48; IC_FIRE = 49; IC_BUS = 50; IC_GRAVE = 51; IC_BOTTLE = 52; IC_COAT = 53;
  NeedIcon : Array[0..NNEED - 1] Of LongInt = (IC_FOOD, IC_SEAT, IC_WC, IC_BED, IC_SHOWER, IC_FUN, IC_SOCIAL, IC_ENVIR);
  SkillIcon : Array[0..NSKILL - 1] Of LongInt = (IC_CHEF, IC_WRENCH, IC_SOCIAL, IC_DUMBBELL, IC_BRAIN, IC_PALETTE,
    IC_SPARK);
  TopicIcon : Array[0..11] Of LongInt = (IC_SUN, IC_MONEY, IC_HOUSE, IC_CAR, IC_NOTE, IC_BOOK, IC_BALL, IC_DOG,
    IC_STAR, IC_CUP, IC_FLOWER, IC_TV);

Type
  TActor = Record
    Used, Kind, Away, Hold, NQ, Cancel, Engaged, Visible : Byte;
    P : SmallInt;
    X, Y, Z, Dir, Speed : LongInt;      { position (q), hauteur (q), direction (0..1023) }
    PLen, PPos : LongInt;
    Path : Array[0..63] Of SmallInt;
    WPx, WPy : Array[0..7] Of LongInt;  { points de passage hors grille (rue) }
    NWp, IWp : LongInt;
    QK, QO, QT, QA : Array[0..7] Of SmallInt;
    St, T, T2, Dur, Ok : LongInt;
    Anim, AnimT : LongInt;
    Bub, BubT, BubI1, BubI2, BubGood : LongInt;
    Partner, UseO, UseS, Goal, Wait, Idle, AwayEnd, AwayKind, Moved : LongInt;
    SX0, SY0, SX1, SY1, SZ1 : LongInt;   { glissement vers une place (s'asseoir) }
    FlT, FlC : LongInt;
    FlTxt : String[15];
    DecN, DecPick : LongInt;
    DecK, DecS, DecO : Array[0..9] Of SmallInt;
    DecU, DecI, DecA, DecD, DecR : Array[0..9] Of SmallInt;
  End;

Var
  Act : Array[0..MAXACT - 1] Of TActor;
  ALv, ClSt, ClT, ClDn : Array[0..MAXACT - 1] Of LongInt;
  PanicT : Array[0..MAXACT - 1] Of LongInt;                 { panique (incendie), minutes }   { etage de l'acteur ; escalier en cours }
  SelA, AutoLevel, MinuteTicked, PizzaAt, LastHour, JobOfferA : LongInt;
  Notes : Array[0..5] Of String[80];
  NoteC, NoteT : Array[0..5] Of LongInt;
  NNote : LongInt;
  LogBuf : Array[0..31] Of String[80];     { journal des evenements }
  NLog : LongInt;
  StatTicks, StatMs, StatMax, StatFrames, StatRenderMs : LongInt;
  BgDirty, BgFull : Boolean;
  DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;

Procedure PostNote(S : String; C : LongInt);
Var K : LongInt;
Begin
  If NNote >= 6 Then
  Begin
    For K := 0 To 4 Do Begin Notes[K] := Notes[K + 1]; NoteC[K] := NoteC[K + 1]; NoteT[K] := NoteT[K + 1]; End;
    NNote := 5;
  End;
  Notes[NNote] := S; NoteC[NNote] := C; NoteT[NNote] := 300;
  Inc(NNote);
  If NLog >= 32 Then
  Begin
    For K := 0 To 30 Do LogBuf[K] := LogBuf[K + 1];
    NLog := 31;
  End;
  LogBuf[NLog] := DayShort[Day Mod 7] + ' ' + I2(Minute Div 60) + ':' + I2(Minute Mod 60) + ' ' + Copy(S, 1, 66);
  Inc(NLog);
  If (AutoMode <> 0) Or (TestMode <> 0) Or (ForceEv <> 0) Then Log('  [' + DayShort[Day Mod 7] + ' ' + I2(Minute Div 60) + ':' + I2(Minute Mod 60) + '] ' + S);
End;

{ texte flottant au-dessus d'un acteur (+350 V$, Logique 3...) }
Procedure FloatText(A : LongInt; S : String; C : LongInt);
Begin
  If (A < 0) Or (A >= MAXACT) Then Exit;
  Act[A].FlTxt := S; Act[A].FlC := C; Act[A].FlT := 60;
End;

Function ActOf(P : LongInt) : LongInt;
Var K : LongInt;
Begin
  ActOf := -1;
  For K := 0 To MAXACT - 1 Do
    If (Act[K].Used <> 0) And (Act[K].P = P) And (Act[K].Kind <> AK_MAIL) And (Act[K].Kind <> AK_DELIV) And (Act[K].Kind <> AK_GHOST) Then ActOf := K;
End;

Function ATile(A : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  X := Act[A].X Div QT; Y := Act[A].Y Div QT;
  If (Act[A].X < 0) Or (Act[A].Y < 0) Or Not TileOk(X, Y) Then ATile := -1 Else ATile := Y * LW + X;
End;

{ heure "Lundi 07:30" }
Function ClockStr : String;
Begin
  ClockStr := DayName[Day Mod 7] + ' ' + I2(Minute Div 60) + ':' + I2(Minute Mod 60);
End;

{ niveau de nuit 0 (jour) .. 7 (nuit noire) }
Function NightLevel : LongInt;
Var H : LongInt;
Begin
  H := Minute;
  If (H >= 7 * 60) And (H < 18 * 60) Then NightLevel := 0
  Else If (H >= 18 * 60) And (H < 21 * 60) Then NightLevel := (H - 18 * 60) * 6 Div 180
  Else If (H >= 5 * 60) And (H < 7 * 60) Then NightLevel := 6 - (H - 5 * 60) * 6 Div 120
  Else NightLevel := 6;
End;

{ ---- etape 1 du cycle : mise a jour des besoins (chaque minute) ---- }

{ baisse d'un besoin pendant la minute M de l'heure (exacte sur une heure) }
Function DecayAt(D, M : LongInt) : LongInt;
Begin
  DecayAt := (D * 100 * (M + 1)) Div 60 - (D * 100 * M) Div 60;
End;

Procedure GainSkill(A, P, S, N : LongInt); Forward;

Procedure AspHour(P : LongInt); Forward;
Procedure CrisisMinute(A : LongInt); Forward;

Procedure MajBesoins(A : LongInt);
Var P, K, D, M, Tg, Ix, R : LongInt; Sleeping : Boolean;
Begin
  P := Act[A].P;
  If (P < 0) Or (Per[P].Alive = 0) Then Exit;
  M := Minute Mod 60;
  Ix := 0;
  If Act[A].NQ > 0 Then Ix := Act[A].QK[0];
  Sleeping := ((Ix = IX_SLEEP) Or (Ix = IX_NAP)) And (Act[A].St = 3) Or (Act[A].Anim = AN_FAINT);
  For K := 0 To NNEED - 1 Do
  Begin
    If K = N_ENVIR Then Continue;
    D := DecayAt(NeedDecay[K], M);
    Case K Of
      N_SOCIAL : D := D * (10 + Per[P].Pers[P_EXTRA] - 5) Div 10;
      N_DIVERT : D := D * (10 + Per[P].Pers[P_JOUEUR] - 5) Div 10;
      N_ENERGIE : D := D * (12 + Per[P].Pers[P_ACTIF] - 5) Div 12;
    End;
    If (PX[P].Preg <> 0) And ((K = N_FAIM) Or (K = N_VESSIE)) Then D := D * 3 Div 2;
    If (PX[P].Preg <> 0) And (K = N_ENERGIE) Then D := D * 4 Div 3;
    If Sleeping And ((K = N_FAIM) Or (K = N_VESSIE)) Then D := D Div 2;
    If Sleeping And ((K = N_ENERGIE) Or (K = N_SOCIAL) Or (K = N_DIVERT)) Then D := 0;
    { assis : le confort ne baisse pas }
    If (K = N_CONFORT) And ((Act[A].Anim = AN_SIT) Or (Act[A].Anim = AN_WATCH) Or (Act[A].Anim = AN_LIE) Or
       (Act[A].Anim = AN_EAT) Or (Act[A].Anim = AN_TYPE) Or (Act[A].Anim = AN_PIANO) Or (Act[A].Anim = AN_CHESS)) Then D := 0;
    { sport : l'energie et l'hygiene baissent plus vite }
    If (Ix = IX_WORKOUT) And (Act[A].St = 3) And ((K = N_ENERGIE) Or (K = N_HYGIENE)) Then D := D + 120;
    If (Ix = IX_DANCE) And (Act[A].St = 3) And (K = N_ENERGIE) Then D := D + 40;
    If Act[A].Away <> 0 Then
    Begin
      { au travail ou a l'ecole : on y mange et on y trouve des toilettes }
      If (K = N_FAIM) Or (K = N_VESSIE) Then D := D Div 3;
      If K = N_ENERGIE Then D := D * 2 Div 3;
      If K = N_SOCIAL Then D := -10;
      If K = N_DIVERT Then D := D + 4;
    End;
    NeedAdd(P, K, -D);
  End;
  { environnement : suit la beaute de la piece (20 points par heure) }
  If Act[A].Away = 0 Then
  Begin
    R := 0;
    If ATile(A) >= 0 Then R := RoomOf[ATile(A)];
    Tg := Clamp(50 + RoomBeauty(CurLot, R) Div 2, 0, 100) * 100;
    If Per[P].Need[N_ENVIR] < Tg Then Per[P].Need[N_ENVIR] := MinI(Tg, Per[P].Need[N_ENVIR] + 33)
    Else Per[P].Need[N_ENVIR] := MaxI(Tg, Per[P].Need[N_ENVIR] - 33);
  End;
  { la jauge d'aspiration suit l'humeur, desirs a seuil, crise (Partie 10b) }
  If M = 0 Then AspHour(P);
  If PX[P].Crisis <> 0 Then CrisisMinute(A);
End;

{ ==================================================================== }
{ Partie 11 : les acteurs du terrain, la file d'actions, l'execution    }
{ ==================================================================== }
{ Un acteur est un Viveo present sur le terrain (famille jouee, visiteur)
  ou un personnage non joueur (facteur, livreur). Sa file d'actions
  contient au plus huit actions (interaction, objet ou acteur vise,
  choisie par le joueur ou par l'IA). L'action en tete passe par des
  etapes : 0 preparation (objet libre, reservation, chemin A*), 1 marche,
  2 approche (s'asseoir, entrer dans la douche), 3 utilisation (effets
  chaque minute), 4 sortie ; certaines actions s'enchainent (preparer un
  repas : refrigerateur, cuisiniere, table, assiette sale). }

Const
  { places dans les objets (wu locales) : x, y, hauteur, direction
    regardee (0 +x, 1 +y, 2 -x, 3 -y), couche (1 le long de y tete en -y,
    2 le long de x tete en -x) }
  UseX : Array[0..NOBJ - 1] Of LongInt = (8, 8, 8, 8, 8, 9, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 16, 8, 8, 8,
    8, 8, 8, 8, 5, 16, 8, 8, 16, 8, 8, 8, 16, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 24, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8);
  UseY : Array[0..NOBJ - 1] Of LongInt = (8, 9, 9, 9, 19, 19, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    12, 8, 8, 8, 8, 12, 8, 8, 8, 8, 8, 8, 16, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    8, 8, 8, 8, 24, 8, 8, 8, 8, 9, 8, 19, 8, 8, 8, 8, 8, 8, 8, 8);
  UseZ : Array[0..NOBJ - 1] Of LongInt = (0, 7, 7, 7, 10, 10, 7, 0, 0, 0, 0, 0, 0, 0, 6, 0, 4, 0, 0, 0,
    7, 0, 0, 0, 7, 6, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0);
  UseD : Array[0..NOBJ - 1] Of LongInt = (1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    3, 1, 1, 1, 0, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1);
  UseLie : Array[0..NOBJ - 1] Of LongInt = (0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0);
  Use2X : Array[0..NOBJ - 1] Of LongInt = (0, 0, 0, 24, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 24, 24, 0, 0);
  Use2D : Array[0..NOBJ - 1] Of LongInt = (1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1);

Var
  WorkCarFor, CarSt, CarX, CarWait, CarKind, CarStopX, CarRet : LongInt;
  MailSt, MailA : LongInt;

{ angle (0..1023) de la direction d'un vecteur }
Function Angle(Dx, Dy : LongInt) : LongInt;
Var A, Ax, Ay : LongInt;
Begin
  If (Dx = 0) And (Dy = 0) Then
  Begin
    Angle := 0;
    Exit;
  End;
  Ax := AbsI(Dx); Ay := AbsI(Dy);
  { approximation par octants }
  If Ax >= Ay Then A := (Ay * 128) Div Ax Else A := 256 - (Ax * 128) Div Ay;
  If Dx < 0 Then A := 512 - A;
  If Dy < 0 Then A := 1024 - A;
  Angle := A And 1023;
End;

{ place locale d'un objet -> monde (q) }
Procedure SpotW(O, Slot : LongInt; Var X, Y, Z, D : LongInt);
Var T, Lx, Ld : LongInt;
Begin
  T := Lot[CurLot].Obj[O].T;
  ObjSet(Lot[CurLot].Obj[O].X, Lot[CurLot].Obj[O].Y, Lot[CurLot].Obj[O].R, ObW[T], ObH[T]);
  Lx := UseX[T]; Ld := UseD[T];
  If (Slot = 1) And (Use2X[T] > 0) Then Begin Lx := Use2X[T]; Ld := Use2D[T]; End;
  LocW(Lx, UseY[T], X, Y);
  Z := UseZ[T] * 4;
  D := ((Ld + ObR) And 3) * 256;
End;

{ centre (q) d'une case }
Procedure TileC(I : LongInt; Var X, Y : LongInt);
Begin
  X := (I Mod LW) * QT + QT Div 2; Y := (I Div LW) * QT + QT Div 2;
End;

{ ---- la file d'actions ---- }

Procedure QPop(A : LongInt);
Var K : LongInt;
Begin
  If Act[A].NQ = 0 Then Exit;
  For K := 0 To Act[A].NQ - 2 Do
  Begin
    Act[A].QK[K] := Act[A].QK[K + 1]; Act[A].QO[K] := Act[A].QO[K + 1];
    Act[A].QT[K] := Act[A].QT[K + 1]; Act[A].QA[K] := Act[A].QA[K + 1];
  End;
  Dec(Act[A].NQ);
  Act[A].St := 0; Act[A].Cancel := 0; Act[A].T := 0; Act[A].T2 := 0;
End;

Function QPush(A, K, O, Tg, Au : LongInt) : Boolean;
Var N : LongInt;
Begin
  QPush := False;
  N := Act[A].NQ;
  If N >= 8 Then Exit;
  Act[A].QK[N] := K; Act[A].QO[N] := O; Act[A].QT[N] := Tg; Act[A].QA[N] := Au;
  Inc(Act[A].NQ);
  If N = 0 Then Begin Act[A].St := 0; Act[A].Cancel := 0; End;
  QPush := True;
End;

{ action placee en tete (travail, urgence) : l'action en cours est
  interrompue proprement }
Procedure QFront(A, K, O, Tg, Au : LongInt);
Var J : LongInt;
Begin
  If Act[A].NQ > 0 Then Act[A].Cancel := 1;
  If Act[A].NQ >= 8 Then Act[A].NQ := 7;
  For J := Act[A].NQ DownTo 2 Do
  Begin
    Act[A].QK[J] := Act[A].QK[J - 1]; Act[A].QO[J] := Act[A].QO[J - 1];
    Act[A].QT[J] := Act[A].QT[J - 1]; Act[A].QA[J] := Act[A].QA[J - 1];
  End;
  If Act[A].NQ = 0 Then J := 0 Else J := 1;
  Act[A].QK[J] := K; Act[A].QO[J] := O; Act[A].QT[J] := Tg; Act[A].QA[J] := Au;
  Inc(Act[A].NQ);
  If J = 0 Then Begin Act[A].St := 0; Act[A].Cancel := 0; End;
End;

{ annulation demandee par le joueur (clic sur l'icone de la file) }
Procedure QCancel(A, N : LongInt);
Var K : LongInt;
Begin
  If (N < 0) Or (N >= Act[A].NQ) Then Exit;
  If N = 0 Then
  Begin
    Act[A].Cancel := 1;
    Exit;
  End;
  For K := N To Act[A].NQ - 2 Do
  Begin
    Act[A].QK[K] := Act[A].QK[K + 1]; Act[A].QO[K] := Act[A].QO[K + 1];
    Act[A].QT[K] := Act[A].QT[K + 1]; Act[A].QA[K] := Act[A].QA[K + 1];
  End;
  Dec(Act[A].NQ);
End;

{ ---- reservations ---- }

Procedure Release(A : LongInt);
Var O : LongInt;
Begin
  O := Act[A].UseO;
  If (O >= 0) And (O < Lot[CurLot].NObj) Then
  Begin
    If Lot[CurLot].Obj[O].Res = A + 1 Then Lot[CurLot].Obj[O].Res := 0;
    If Lot[CurLot].Obj[O].Res2 = A + 1 Then Lot[CurLot].Obj[O].Res2 := 0;
  End;
  Act[A].UseO := -1; Act[A].UseS := 0;
End;

{ place libre dans l'objet ? rend la place (0, 1) ou -1 }
Function FreeSlot(O, A : LongInt) : LongInt;
Var T : LongInt;
Begin
  FreeSlot := -1;
  If (O < 0) Or (O >= Lot[CurLot].NObj) Then Exit;
  T := Lot[CurLot].Obj[O].T;
  If T = 0 Then Exit;
  If (Lot[CurLot].Obj[O].Res = 0) Or (Lot[CurLot].Obj[O].Res = A + 1) Then FreeSlot := 0
  Else If ((ObFlags[T] And OF_TWO) <> 0) And ((Lot[CurLot].Obj[O].Res2 = 0) Or (Lot[CurLot].Obj[O].Res2 = A + 1)) Then
    FreeSlot := 1;
End;

Function Reserve(O, A : LongInt) : Boolean;
Var S : LongInt;
Begin
  Reserve := False;
  S := FreeSlot(O, A);
  If S < 0 Then Exit;
  Release(A);
  If S = 0 Then Lot[CurLot].Obj[O].Res := A + 1 Else Lot[CurLot].Obj[O].Res2 := A + 1;
  Act[A].UseO := O; Act[A].UseS := S;
  Reserve := True;
End;

{ ---- deplacements ---- }

{ cases d'acces d'un objet : devant (ou sur les cotes pour un lit) }
Function AccessTiles(O : LongInt; Var Tl : Array Of LongInt) : LongInt;
Var T, R, X, Y, W, H, N, K, I : LongInt;
Procedure AddT(Tx, Ty : LongInt);
Var J : LongInt; Dup : Boolean;
Begin
  If Not TileOk(Tx, Ty) Then Exit;
  If N >= 8 Then Exit;
  Dup := False;
  For J := 0 To N - 1 Do If Tl[J] = Ty * LW + Tx Then Dup := True;
  If Not Dup Then Begin Tl[N] := Ty * LW + Tx; Inc(N); End;
End;
Begin
  N := 0;
  T := Lot[CurLot].Obj[O].T; R := Lot[CurLot].Obj[O].R;
  X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
  ObjDims(T, R, W, H);
  If (ObFlags[T] And OF_BED) <> 0 Then
  Begin
    { lits : par les cotes (le long de la longueur) }
    If (R And 1) = 0 Then
      For K := 0 To H - 1 Do Begin AddT(X - 1, Y + K); AddT(X + W, Y + K); End
    Else
      For K := 0 To W - 1 Do Begin AddT(X + K, Y - 1); AddT(X + K, Y + H); End;
  End
  Else If (T = OB_TRASH) Or (T = OB_PLANT) Or (T = OB_PUDDLE) Or (T = OB_NEWS) Or (T = OB_FLOWERS) Or (T = OB_TREE) Or
          (T = OB_PINE) Or (T = OB_PLATE) Or (T = OB_PIZZA) Then
  Begin
    For K := 0 To 3 Do AddT(X + DX8[K], Y + DY8[K]);
    If (T = OB_PUDDLE) Or (T = OB_NEWS) Then AddT(X, Y);
  End
  Else
  Begin
    For K := 0 To MaxI(W, H) - 1 Do
    Begin
      I := FrontTile(CurLot, O, K);
      If I >= 0 Then AddT(I Mod LW, I Div LW);
    End;
    { une chaise se tire aussi par les cotes et par l'arriere (chaise
      poussee sous la table) }
    If T = OB_CHAIR Then
      For K := 0 To 3 Do
        If EdgeFree(CurLot, X, Y, K) Then AddT(X + DX8[K], Y + DY8[K]);
  End;
  AccessTiles := N;
End;

{ chemin vers la case G ; rend vrai si trouve }
Function PathTo(A, G : LongInt) : Boolean;
Var S, N : LongInt;
Begin
  PathTo := False;
  S := ATile(A);
  If (S < 0) Or (G < 0) Then Exit;
  N := AStar(CurLot, S, G, False, Act[A].Path, 64);
  If N < 0 Then Exit;
  Act[A].PLen := N; Act[A].PPos := 0; Act[A].Goal := G;
  PathTo := True;
End;

{ meilleure case d'acces atteignable (la plus proche) ; -1 si aucune }
Function BestAccess(A, O : LongInt) : LongInt;
Var Tl : Array[0..7] Of LongInt; N, K, B, Bd, S : LongInt;
Begin
  BestAccess := -1;
  N := AccessTiles(O, Tl);
  S := ATile(A);
  If S < 0 Then Exit;
  DistFrom(CurLot, S);
  B := -1; Bd := 999999;
  For K := 0 To N - 1 Do
    If (OccT[Tl[K]] = 0) Or (Tl[K] = S) Then
      If DistM[Tl[K]] < Bd Then Begin Bd := DistM[Tl[K]]; B := Tl[K]; End;
  BestAccess := B;
End;

{ un pas de marche le long du chemin ; rend vrai a l'arrivee }
Function WalkStep(A : LongInt) : Boolean;
Var Tx, Ty, Dx, Dy, D, Sp, Nt, K : LongInt; Blocked : Boolean;
Begin
  WalkStep := False;
  If Act[A].PPos >= Act[A].PLen Then
  Begin
    WalkStep := True;
    Exit;
  End;
  Nt := Act[A].Path[Act[A].PPos];
  TileC(Nt, Tx, Ty);
  Dx := Tx - Act[A].X; Dy := Ty - Act[A].Y;
  D := ISqrt(Dx * Dx + Dy * Dy);
  Sp := Act[A].Speed;
  { un autre Viveo arrete sur la case suivante : on attend, puis on
    contourne }
  Blocked := False;
  { Wait negatif : aucun autre chemin, on passe malgre tout un moment }
  If Act[A].Wait < 0 Then Inc(Act[A].Wait)
  Else If D < 40 Then
    For K := 0 To MAXACT - 1 Do
      If (K <> A) And (Act[K].Used <> 0) And (Act[K].Away = 0) And (Act[K].Moved = 0) And (Act[K].Engaged = 0) And
         (ATile(K) = Nt) And (Nt <> Act[A].Goal) And (Act[K].Z = 0) And (ALv[K] = ALv[A]) Then Blocked := True;
  If Blocked Then
  Begin
    Inc(Act[A].Wait);
    Act[A].Anim := AN_STAND;
    If Act[A].Wait > 30 Then
    Begin
      { nouveau chemin en evitant les cases tenues }
      For K := 0 To NTL - 1 Do ActOcc[K] := 0;
      For K := 0 To MAXACT - 1 Do
        If (K <> A) And (Act[K].Used <> 0) And (Act[K].Away = 0) And (ATile(K) >= 0) And (ALv[K] = ALv[A]) Then ActOcc[ATile(K)] := 1;
      K := AStar(CurLot, ATile(A), Act[A].Goal, True, Act[A].Path, 64);
      If K >= 0 Then Begin Act[A].PLen := K; Act[A].PPos := 0; Act[A].Wait := 0; End
      Else Act[A].Wait := -60;
    End;
    Exit;
  End;
  If Act[A].Wait > 0 Then Act[A].Wait := 0;
  Act[A].Moved := 1;
  Act[A].Anim := AN_WALK;
  If D > 0 Then Act[A].Dir := Angle(Dx, Dy);
  If D <= Sp Then
  Begin
    Act[A].X := Tx; Act[A].Y := Ty;
    Inc(Act[A].PPos);
    If Act[A].PPos >= Act[A].PLen Then WalkStep := True;
  End
  Else
  Begin
    Act[A].X := Act[A].X + Dx * Sp Div D;
    Act[A].Y := Act[A].Y + Dy * Sp Div D;
  End;
End;

{ points de passage hors de la grille (rue) ; rend vrai a l'arrivee }
Function WpStep(A : LongInt) : Boolean;
Var Dx, Dy, D, Sp : LongInt;
Begin
  WpStep := True;
  If Act[A].IWp >= Act[A].NWp Then Exit;
  WpStep := False;
  Dx := Act[A].WPx[Act[A].IWp] - Act[A].X; Dy := Act[A].WPy[Act[A].IWp] - Act[A].Y;
  D := ISqrt(Dx * Dx + Dy * Dy);
  Sp := Act[A].Speed;
  Act[A].Anim := AN_WALK; Act[A].Moved := 1;
  If D > 0 Then Act[A].Dir := Angle(Dx, Dy);
  If D <= Sp Then
  Begin
    Act[A].X := Act[A].WPx[Act[A].IWp]; Act[A].Y := Act[A].WPy[Act[A].IWp];
    Inc(Act[A].IWp);
    If Act[A].IWp >= Act[A].NWp Then WpStep := True;
  End
  Else
  Begin
    Act[A].X := Act[A].X + Dx * Sp Div D; Act[A].Y := Act[A].Y + Dy * Sp Div D;
  End;
End;

Procedure AddWp(A, X, Y : LongInt);
Begin
  If Act[A].NWp >= 8 Then Exit;
  Act[A].WPx[Act[A].NWp] := X; Act[A].WPy[Act[A].NWp] := Y;
  Inc(Act[A].NWp);
End;

{ regarder vers un point (q) }
Procedure FaceTo(A, X, Y : LongInt);
Begin
  If (X <> Act[A].X) Or (Y <> Act[A].Y) Then Act[A].Dir := Angle(X - Act[A].X, Y - Act[A].Y);
End;

Procedure FaceObj(A, O : LongInt);
Var T, W, H, Cx, Cy : LongInt;
Begin
  T := Lot[CurLot].Obj[O].T;
  ObjDims(T, Lot[CurLot].Obj[O].R, W, H);
  Cx := Lot[CurLot].Obj[O].X * QT + W * QT Div 2; Cy := Lot[CurLot].Obj[O].Y * QT + H * QT Div 2;
  FaceTo(A, Cx, Cy);
End;

{ bulle de pensee ou de parole }
Procedure Bubble(A, Kd, I1, I2, Tm, Good : LongInt);
Begin
  Act[A].Bub := Kd; Act[A].BubI1 := I1; Act[A].BubI2 := I2; Act[A].BubT := Tm; Act[A].BubGood := Good;
End;

{ ==================================================================== }
{ Partie 10b : aspirations, desirs et craintes (phase 2a)              }
{ ==================================================================== }
{ Chaque Viveo (a partir de l'enfance) a quatre desirs et trois craintes
  actifs, tires d'une table de 40 desirs et 18 craintes selon l'age,
  l'aspiration (poids fort), la personnalite et les souvenirs (un
  premier baiser donne envie de se marier, un renvoi fait craindre de
  perdre son emploi...). Les evenements du jeu appellent AspEvent : un
  desir realise rapporte ses points d'aspiration et fait monter la jauge,
  une crainte realisee en retire ; le desir (ou la crainte) est aussitot
  remplace, et chaque matin un desir et une crainte se renouvellent. La
  jauge (0..100) suit aussi lentement l'humeur ; ses niveaux : Platine,
  Or, Vert, Rouge et, tout en bas, Crise. Une jauge au plus bas pendant
  douze heures declenche une crise d'aspiration : le Viveo erre, abattu,
  pendant quatre heures (sans violence), puis se reprend. }

Const
  EV_WED = 1; EV_BABY = 2; EV_FRIEND = 3; EV_SKILL = 4; EV_LOVE = 5; EV_KISS = 6; EV_ENGAGE = 7; EV_PROMO = 8;
  EV_JOB = 9; EV_SKMAX = 10; EV_STARS = 11; EV_READ = 12; EV_CHESS = 13; EV_MONEY = 14; EV_BUY = 15; EV_SELLART = 16;
  EV_BESTFR = 17; EV_FRIENDS3 = 18; EV_INVITE = 19; EV_TALK = 20; EV_JOKE = 21; EV_GIFT = 22; EV_FLIRT = 23;
  EV_HOLD = 24; EV_TWALK = 25; EV_FEED = 26; EV_KIDBDAY = 27; EV_GRANDKID = 28; EV_APLUS = 29; EV_HOMEW = 30;
  EV_BDAY = 31; EV_PLAYPC = 32; EV_PIANO = 33; EV_WORKOUT = 34; EV_BILLS = 35; EV_MEAL = 36; EV_MOVEIN = 37;
  EV_ADOPT = 38; EV_PAINT = 39;
  EV_DIVORCE = 50; EV_FIRED = 51; EV_FIRE = 52; EV_BREAKUP = 53; EV_REFUSED = 54; EV_ENEMY = 55; EV_LOSEFIGHT = 56;
  EV_DEATH = 57; EV_FAINT = 58; EV_ACCIDENT = 59; EV_BADGRADE = 60; EV_DEMOTE = 61; EV_BROKE = 62;
  EV_BILLSLATE = 63; EV_JEALOUS = 64; EV_MISSED = 65; EV_BURGLAR = 66; EV_SOCWORK = 67;
  { phase 2b }
  EV_MUSEUM = 40; EV_CAFE = 41; EV_BONUS = 42; EV_ALIEN = 43; EV_OUTING = 44;
  EV_ILL = 68; EV_GHOST = 69; EV_BAILIFF = 70; EV_ELEC = 71;
  { ages : bit de l'age (2 enfant, 3 ado, 4 adulte, 5 aine) }
  AGC = 4; AGT = 8; AGA = 16; AGO = 32; AGALL = 60;
  { aspirations : bit de l'aspiration (famille 1, fortune 2, savoir 4,
    popularite 8, amour 16, grandir 32) }
  NWANT = 44; NFEAR = 22;
  WantName : Array[0..NWANT - 1] Of String[30] = ('', 'Se marier', 'Avoir un enfant', 'Se faire un ami',
    'Apprendre '#133' cuisiner', 'Tomber amoureux', 'Embrasser quelqu''un', 'Se fiancer', 'Obtenir une promotion',
    'Trouver un emploi', 'Gagner une comp'#130'tence', 'Ma'#140'triser une comp'#130'tence', 'Observer les '#130'toiles',
    'Lire un livre', 'Jouer aux '#130'checs', 'Avoir 20 000 V$', 'Acheter un objet neuf', 'Vendre une toile',
    'Devenir meilleurs amis', 'Avoir trois amis', 'Inviter quelqu''un', 'Discuter avec un ami',
    'Raconter une blague', 'Offrir un cadeau', 'Flirter', 'Tenir la main', 'Apprendre '#133' marcher '#133' un bambin',
    'Donner le biberon', 'F'#136'ter l''anniversaire d''un enfant', 'Avoir un petit-enfant', 'Obtenir A+ au bulletin',
    'Faire ses devoirs', 'Grandir', 'Jouer '#133' l''ordinateur', 'Jouer du piano', 'Faire de l''exercice',
    'Payer les factures', 'Pr'#130'parer un bon repas', 'Emm'#130'nager avec l'''#136'tre aim'#130, 'Adopter un enfant',
    'Peindre une toile',
    'Visiter le mus'#130'e', 'Manger au caf'#130, 'Toucher une prime');
  WantPts : Array[0..NWANT - 1] Of LongInt = (0, 5000, 8000, 1000, 500, 2000, 1500, 3000, 2500, 1500, 1000, 6000, 500,
    300, 400, 3000, 600, 800, 2500, 3000, 700, 300, 300, 600, 500, 600, 1500, 800, 2000, 6000, 2000, 500, 1500, 300,
    400, 400, 300, 500, 3000, 6000, 400,
    800, 500, 1500);
  WantIcon : Array[0..NWANT - 1] Of LongInt = (0, IC_RING, IC_BABY, IC_SOCIAL, IC_CHEF, IC_HEART, IC_HEART, IC_RING,
    IC_STAR, IC_CAR, IC_BRAIN, IC_STAR, IC_SCOPE, IC_BOOK, IC_CHESS, IC_MONEY, IC_HOUSE, IC_PALETTE, IC_STAR, IC_SOCIAL,
    IC_PHONE, IC_SOCIAL, IC_LAUGH, IC_GIFT, IC_HEART, IC_HEART, IC_BABY, IC_BOTTLE, IC_CAKE, IC_BABY, IC_SCHOOL, IC_BOOK,
    IC_CAKE, IC_TV, IC_MUSIC, IC_DUMBBELL, IC_MAIL, IC_FOOD, IC_HOUSE, IC_BABY, IC_PALETTE,
    IC_PALETTE, IC_CUP, IC_MONEY);
  WantAge : Array[0..NWANT - 1] Of LongInt = (0, AGA + AGO, AGA, AGALL, AGT + AGA + AGO, AGT + AGA + AGO,
    AGT + AGA + AGO, AGA + AGO, AGA, AGA, AGALL, AGT + AGA + AGO, AGALL, AGALL, AGALL, AGA + AGO, AGT + AGA + AGO,
    AGT + AGA + AGO, AGALL, AGT + AGA + AGO, AGT + AGA + AGO, AGALL, AGALL, AGT + AGA + AGO, AGT + AGA + AGO,
    AGT + AGA + AGO, AGT + AGA + AGO, AGT + AGA + AGO, AGA + AGO, AGA + AGO, AGC + AGT, AGC + AGT, AGC + AGT, AGC + AGT,
    AGALL, AGT + AGA, AGA + AGO, AGT + AGA + AGO, AGA + AGO, AGA + AGO, AGALL,
    AGALL, AGT + AGA + AGO, AGA);
  WantAsp : Array[0..NWANT - 1] Of LongInt = (0, 17, 1, 63, 1, 16, 24, 17, 2, 2, 4, 4, 4, 36, 4, 2, 2, 2, 8, 8, 8, 8,
    40, 24, 16, 16, 1, 1, 1, 1, 32, 32, 32, 32, 4, 24, 2, 1, 16, 1, 36,
    36, 8, 2);
  WantEv : Array[0..NWANT - 1] Of LongInt = (0, EV_WED, EV_BABY, EV_FRIEND, EV_SKILL, EV_LOVE, EV_KISS, EV_ENGAGE,
    EV_PROMO, EV_JOB, EV_SKILL, EV_SKMAX, EV_STARS, EV_READ, EV_CHESS, EV_MONEY, EV_BUY, EV_SELLART, EV_BESTFR,
    EV_FRIENDS3, EV_INVITE, EV_TALK, EV_JOKE, EV_GIFT, EV_FLIRT, EV_HOLD, EV_TWALK, EV_FEED, EV_KIDBDAY, EV_GRANDKID,
    EV_APLUS, EV_HOMEW, EV_BDAY, EV_PLAYPC, EV_PIANO, EV_WORKOUT, EV_BILLS, EV_MEAL, EV_MOVEIN, EV_ADOPT, EV_PAINT,
    EV_MUSEUM, EV_CAFE, EV_BONUS);
  FearName : Array[0..NFEAR - 1] Of String[30] = ('', 'Divorcer', 'Perdre son emploi', 'Subir un incendie', 'Rompre',
    'Essuyer un refus', 'Se faire un ennemi', 'Perdre une bagarre', 'Perdre un proche', 'S'''#130'vanouir de fatigue',
    'Avoir un petit accident', 'Avoir un mauvais bulletin', #144'tre r'#130'trograd'#130, 'Une panne d''appareil',
    'Des factures en retard', 'Voir l'''#136'tre aim'#130' flirter', 'Rater le covoiturage', 'Subir un cambriolage',
    'Qu''on emm'#138'ne un enfant',
    'Tomber malade', 'Voir un fant'#147'me', 'La visite de l''huissier');
  FearPts : Array[0..NFEAR - 1] Of LongInt = (0, 5000, 3000, 2000, 3000, 800, 1000, 1500, 4000, 1000, 800, 2000, 2500,
    500, 1500, 2500, 800, 2000, 6000,
    1500, 1000, 3000);
  FearIcon : Array[0..NFEAR - 1] Of LongInt = (0, IC_RING, IC_CAR, IC_FIRE, IC_HEART, IC_ANGRY, IC_ANGRY, IC_SKULL,
    IC_GRAVE, IC_SLEEP, IC_WC, IC_SCHOOL, IC_STAR, IC_WRENCH, IC_MAIL, IC_HEART, IC_CAR, IC_HOUSE, IC_BABY,
    IC_CLOUD, IC_GRAVE, IC_MAIL);
  FearAge : Array[0..NFEAR - 1] Of LongInt = (0, AGA + AGO, AGA, AGALL, AGT + AGA + AGO, AGALL, AGALL, AGT + AGA,
    AGALL, AGT + AGA + AGO, AGALL, AGC + AGT, AGA, AGA + AGO, AGA + AGO, AGT + AGA + AGO, AGC + AGT + AGA, AGA + AGO,
    AGA + AGO,
    AGALL, AGALL, AGA + AGO);
  FearEv : Array[0..NFEAR - 1] Of LongInt = (0, EV_DIVORCE, EV_FIRED, EV_FIRE, EV_BREAKUP, EV_REFUSED, EV_ENEMY,
    EV_LOSEFIGHT, EV_DEATH, EV_FAINT, EV_ACCIDENT, EV_BADGRADE, EV_DEMOTE, EV_BROKE, EV_BILLSLATE, EV_JEALOUS,
    EV_MISSED, EV_BURGLAR, EV_SOCWORK,
    EV_ILL, EV_GHOST, EV_BAILIFF);
  AspLvName : Array[0..4] Of String[8] = ('Crise', 'Rouge', 'Vert', 'Or', 'Platine');

Function AspLevel(P : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := Per[P].AspMeter;
  If PX[P].Crisis <> 0 Then AspLevel := 0
  Else If M >= 85 Then AspLevel := 4 Else If M >= 65 Then AspLevel := 3 Else If M >= 40 Then AspLevel := 2
  Else If M >= 12 Then AspLevel := 1 Else AspLevel := 0;
End;

{ le Viveo a-t-il un enfant (vivant) ? un enfant adulte ? }
Function HasChild(P, MinSt : LongInt) : Boolean;
Var K : LongInt;
Begin
  HasChild := False;
  For K := 0 To MAXP - 1 Do
    If IsParentOf(P, K) And (Per[K].Alive <> 0) And (Per[K].Stage >= MinSt) Then HasChild := True;
End;

{ un Viveo de cet age est-il dans la famille ? }
Function FamHasStage(F, St : LongInt) : Boolean;
Var K : LongInt;
Begin
  FamHasStage := False;
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam = F) And (Per[K].Stage = St) Then FamHasStage := True;
End;

Function InLove(P : LongInt) : Boolean;
Var K : LongInt;
Begin
  InLove := False;
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (LoveOf(P, K) >= LV_LOVE) And (LoveOf(P, K) <= LV_MARRIED) Then
      InLove := True;
End;

Function LoveOutside(P : LongInt) : Boolean;
Var K : LongInt;
Begin
  LoveOutside := False;
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam <> Per[P].Fam) And
       (LoveOf(P, K) >= LV_LOVE) And (LoveOf(P, K) <= LV_MARRIED) Then LoveOutside := True;
End;

{ ce desir a-t-il un sens pour ce Viveo maintenant ? }
Function WantOk(P, W : LongInt) : Boolean;
Var St, K : LongInt;
Begin
  WantOk := False;
  St := Per[P].Stage;
  If (W <= 0) Or (W >= NWANT) Or (St < AG_ENFANT) Then Exit;
  If (WantAge[W] And (1 Shl St)) = 0 Then Exit;
  For K := 0 To 3 Do If Per[P].Wants[K] = W Then Exit;
  Case WantEv[W] Of
    EV_WED : If (Per[P].Spouse >= 0) Then Exit;
    EV_ENGAGE : If (Per[P].Spouse >= 0) Or Not InLove(P) Then Exit;
    EV_BABY : If (St <> AG_ADULTE) Or (Per[P].Spouse < 0) And Not InLove(P) Then Exit;
    EV_PROMO : If (Per[P].Career >= CA_ECOLE) Then Exit;
    EV_JOB : If (Per[P].Career < CA_ECOLE) Then Exit;
    EV_LOVE : If InLove(P) Then Exit;
    EV_FLIRT, EV_HOLD, EV_KISS : If (St >= AG_ADULTE) And (Per[P].Spouse < 0) And Not InLove(P) And (W <> 6) Then Exit;
    EV_TWALK : If (Per[P].Fam < 0) Or Not FamHasStage(Per[P].Fam, AG_BAMBIN) Then Exit;
    EV_FEED : If (Per[P].Fam < 0) Or Not FamHasStage(Per[P].Fam, AG_BEBE) Then Exit;
    EV_KIDBDAY : If Not HasChild(P, AG_BEBE) Then Exit;
    EV_GRANDKID : If Not HasChild(P, AG_ADULTE) Then Exit;
    EV_MONEY : If (Per[P].Fam < 0) Or (Fam[Per[P].Fam].Funds >= 20000) Then Exit;
    EV_MOVEIN : If Not LoveOutside(P) Then Exit;
    EV_SKILL : If (W = 4) And (Per[P].Skill[SK_CUISINE] >= 10) Then Exit;
    EV_APLUS : If PX[P].Bulletin = 5 Then Exit;
  End;
  WantOk := True;
End;

Function FearOk(P, W : LongInt) : Boolean;
Var St, K : LongInt;
Begin
  FearOk := False;
  St := Per[P].Stage;
  If (W <= 0) Or (W >= NFEAR) Or (St < AG_ENFANT) Then Exit;
  If (FearAge[W] And (1 Shl St)) = 0 Then Exit;
  For K := 0 To 2 Do If Per[P].Fears[K] = W Then Exit;
  Case FearEv[W] Of
    EV_DIVORCE : If Per[P].Spouse < 0 Then Exit;
    EV_FIRED, EV_DEMOTE : If Per[P].Career >= CA_ECOLE Then Exit;
    EV_MISSED : If Per[P].Career >= NCAR Then Exit;
    EV_BREAKUP, EV_JEALOUS : If Not InLove(P) Then Exit;
    EV_SOCWORK : If Not HasChild(P, AG_BEBE) Then Exit;
  End;
  FearOk := True;
End;

{ poids d'un desir : aspiration, personnalite, souvenirs }
Function WantWeight(P, W : LongInt) : LongInt;
Var G, E : LongInt;
Begin
  G := 3;
  If (WantAsp[W] And (1 Shl (Per[P].Asp Mod NASP))) <> 0 Then G := G + 9;
  E := WantEv[W];
  If (E = EV_FRIEND) Or (E = EV_BESTFR) Or (E = EV_FRIENDS3) Or (E = EV_INVITE) Or (E = EV_TALK) Then
    G := G + (Per[P].Pers[P_EXTRA] - 5) Div 2;
  If (E = EV_JOKE) Or (E = EV_PLAYPC) Then G := G + (Per[P].Pers[P_JOUEUR] - 5) Div 2;
  If (E = EV_READ) Or (E = EV_CHESS) Or (E = EV_SKILL) Then G := G + (5 - Per[P].Pers[P_JOUEUR]) Div 2;
  If E = EV_WORKOUT Then G := G + (Per[P].Pers[P_ACTIF] - 5) Div 2;
  If (E = EV_GIFT) Or (E = EV_FEED) Then G := G + (Per[P].Pers[P_GENTIL] - 5) Div 2;
  If (E = EV_BILLS) Or (E = EV_MEAL) Then G := G + (Per[P].Pers[P_SOIGNEUX] - 5) Div 2;
  { souvenirs }
  If ((E = EV_WED) Or (E = EV_ENGAGE)) And HasMemory(P, ME_KISS) Then G := G + 6;
  If (E = EV_BABY) And HasMemory(P, ME_WED) Then G := G + 5;
  If (E = EV_PROMO) And HasMemory(P, ME_PROMO) Then G := G + 2;
  If (E = EV_JOB) And HasMemory(P, ME_FIRED) Then G := G + 6;
  If G < 1 Then G := 1;
  WantWeight := G;
End;

Function FearWeight(P, W : LongInt) : LongInt;
Var G, E : LongInt;
Begin
  G := 4;
  E := FearEv[W];
  If (E = EV_FIRE) And HasMemory(P, ME_FIRE) Then G := G + 10;
  If (E = EV_FIRED) And HasMemory(P, ME_FIRED) Then G := G + 10;
  If (E = EV_DIVORCE) And HasMemory(P, ME_DIVORCE) Then G := G + 8;
  If (E = EV_DEATH) And HasMemory(P, ME_DEATH) Then G := G + 8;
  If (E = EV_ENEMY) And HasMemory(P, ME_ENEMY) Then G := G + 6;
  If (E = EV_BREAKUP) And HasMemory(P, ME_BREAK) Then G := G + 8;
  If (E = EV_BURGLAR) And HasMemory(P, ME_BURGLAR) Then G := G + 10;
  If (E = EV_REFUSED) Then G := G + (5 - Per[P].Pers[P_EXTRA]);
  If (E = EV_BILLSLATE) Then G := G + (Per[P].Pers[P_SOIGNEUX] - 5) Div 2;
  If (E = EV_DIVORCE) Or (E = EV_JEALOUS) Then If (Per[P].Asp Mod NASP = A_AMOUR) Or (Per[P].Asp Mod NASP = A_FAMILLE) Then G := G + 5;
  If (E = EV_FIRED) Or (E = EV_DEMOTE) Then If Per[P].Asp Mod NASP = A_FORTUNE Then G := G + 5;
  If G < 1 Then G := 1;
  FearWeight := G;
End;

Procedure PickWant(P, Slot : LongInt);
Var W, S, R : LongInt;
Begin
  Per[P].Wants[Slot] := 0;
  S := 0;
  For W := 1 To NWANT - 1 Do If WantOk(P, W) Then S := S + WantWeight(P, W);
  If S <= 0 Then Exit;
  R := Rnd(S);
  For W := 1 To NWANT - 1 Do
    If WantOk(P, W) Then
    Begin
      R := R - WantWeight(P, W);
      If R < 0 Then Begin Per[P].Wants[Slot] := W; Exit; End;
    End;
End;

Procedure PickFear(P, Slot : LongInt);
Var W, S, R : LongInt;
Begin
  Per[P].Fears[Slot] := 0;
  S := 0;
  For W := 1 To NFEAR - 1 Do If FearOk(P, W) Then S := S + FearWeight(P, W);
  If S <= 0 Then Exit;
  R := Rnd(S);
  For W := 1 To NFEAR - 1 Do
    If FearOk(P, W) Then
    Begin
      R := R - FearWeight(P, W);
      If R < 0 Then Begin Per[P].Fears[Slot] := W; Exit; End;
    End;
End;

{ tout renouveler (nouvel age, nouveau Viveo) ou seulement les cases vides
  et celles qui n'ont plus de sens }
Procedure RefreshAsp(P : LongInt; Full : Boolean);
Var K, W : LongInt;
Begin
  If (P < 0) Or (Per[P].Used = 0) Then Exit;
  If Per[P].Stage < AG_ENFANT Then
  Begin
    For K := 0 To 3 Do Per[P].Wants[K] := 0;
    For K := 0 To 2 Do Per[P].Fears[K] := 0;
    Exit;
  End;
  For K := 0 To 3 Do
  Begin
    W := Per[P].Wants[K];
    If Full Or (W = 0) Or (W >= NWANT) Then PickWant(P, K)
    Else
    Begin
      Per[P].Wants[K] := 0;
      If WantOk(P, W) Then Per[P].Wants[K] := W Else PickWant(P, K);
    End;
  End;
  For K := 0 To 2 Do
  Begin
    W := Per[P].Fears[K];
    If Full Or (W = 0) Or (W >= NFEAR) Then PickFear(P, K)
    Else
    Begin
      Per[P].Fears[K] := 0;
      If FearOk(P, W) Then Per[P].Fears[K] := W Else PickFear(P, K);
    End;
  End;
End;

Procedure AspMeterAdd(P, D : LongInt);
Begin
  Per[P].AspMeter := Clamp(Per[P].AspMeter + D, 0, 100);
  If Per[P].AspMeter > 12 Then PX[P].LowMin := 0;
End;

{ un evenement est arrive a P : desirs et craintes ; Arg : precision
  (competence pour EV_SKILL) }
Procedure AspEvent(P, Ev, Arg : LongInt);
Var K, W, A, Pts : LongInt; Hit : Boolean;
Begin
  If (P < 0) Or (P >= MAXP) Then Exit;
  If (Per[P].Used = 0) Or (Per[P].Alive = 0) Or (Per[P].Stage < AG_ENFANT) Then Exit;
  A := ActOf(P);
  For K := 0 To 3 Do
  Begin
    W := Per[P].Wants[K];
    If (W <= 0) Or (W >= NWANT) Then Continue;
    Hit := WantEv[W] = Ev;
    If Hit And (Ev = EV_SKILL) And (W = 4) And (Arg <> SK_CUISINE) Then Hit := False;
    If Hit Then
    Begin
      Pts := WantPts[W];
      Per[P].AspPts := Per[P].AspPts + Pts;
      AspMeterAdd(P, MaxI(3, Pts Div 250));
      If A >= 0 Then
      Begin
        FloatText(A, '+' + NStr(Pts) + ' asp.', C_GREEN);
        Bubble(A, 2, WantIcon[W], IC_STAR, 90, 1);
      End;
      If (CurFam >= 0) And (Per[P].Fam = CurFam) Then
        PostNote('D'#130'sir r'#130'alis'#130' : ' + Per[P].First + ' - ' + WantName[W] + ' (+' + NStr(Pts) + ').', C_GREEN);
      PlaySnd(SN_HAPPY);
      If PX[P].Crisis <> 0 Then Begin PX[P].Crisis := 0; PX[P].CrisT := 0; End;
      Per[P].Wants[K] := 0;
      PickWant(P, K);
      Exit;
    End;
  End;
  For K := 0 To 2 Do
  Begin
    W := Per[P].Fears[K];
    If (W <= 0) Or (W >= NFEAR) Then Continue;
    If FearEv[W] = Ev Then
    Begin
      Pts := FearPts[W];
      Per[P].AspPts := MaxI(0, Per[P].AspPts - Pts);
      AspMeterAdd(P, -MaxI(3, Pts Div 250));
      If A >= 0 Then
      Begin
        FloatText(A, '-' + NStr(Pts) + ' asp.', C_RED);
        Bubble(A, 1, FearIcon[W], IC_ANGRY, 90, 0);
      End;
      If (CurFam >= 0) And (Per[P].Fam = CurFam) Then
        PostNote('Crainte r'#130'alis'#130'e : ' + Per[P].First + ' - ' + FearName[W] + ' (-' + NStr(Pts) + ').', C_RED);
      Per[P].Fears[K] := 0;
      PickFear(P, K);
      Exit;
    End;
  End;
End;

{ tous les Viveos d'une famille (achat, factures...) }
Procedure AspEventFam(F, Ev : LongInt);
Var K : LongInt;
Begin
  If F < 0 Then Exit;
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam = F) Then AspEvent(K, Ev, -1);
End;

{ chaque heure : la jauge suit l'humeur, desirs de seuil, crise }
Procedure AspHour(P : LongInt);
Var M, T, A, K, N : LongInt;
Begin
  If (Per[P].Stage < AG_ENFANT) Or (Per[P].Alive = 0) Then Exit;
  M := Mood(P);
  T := Clamp(M - 20, 5, 75);
  If Per[P].AspMeter < T Then AspMeterAdd(P, 1) Else If Per[P].AspMeter > T + 2 Then AspMeterAdd(P, -1);
  { desirs a seuil : argent, nombre d'amis }
  If (Per[P].Fam >= 0) And (Fam[Per[P].Fam].Funds >= 20000) Then AspEvent(P, EV_MONEY, -1);
  N := 0;
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (RelL[P, K] >= 50) Then Inc(N);
  If N >= 3 Then AspEvent(P, EV_FRIENDS3, -1);
  { crise d'aspiration }
  A := ActOf(P);
  If PX[P].Crisis = 0 Then
  Begin
    If Per[P].AspMeter <= 8 Then PX[P].LowMin := MinI(30000, PX[P].LowMin + 60) Else PX[P].LowMin := 0;
    If PX[P].LowMin >= 12 * 60 Then
    Begin
      PX[P].Crisis := 1; PX[P].CrisT := 240; PX[P].LowMin := 0;
      AddMemory(P, ME_CRISIS, -1);
      If (CurFam >= 0) And (Per[P].Fam = CurFam) Then
        PostNote(Per[P].First + ' traverse une crise d''aspiration : plus rien n''a de sens...', C_RED);
      If A >= 0 Then Bubble(A, 1, IC_CLOUD, IC_QUEST, 150, 0);
    End;
  End;
End;

{ chaque minute pendant une crise : abattement visible, puis on se reprend }
Procedure CrisisMinute(A : LongInt);
Var P : LongInt;
Begin
  P := Act[A].P;
  If (P < 0) Or (PX[P].Crisis = 0) Then Exit;
  Dec(PX[P].CrisT);
  If PX[P].CrisT <= 0 Then
  Begin
    PX[P].Crisis := 0; PX[P].CrisT := 0;
    Per[P].AspMeter := 35;
    RefreshAsp(P, True);
    PostNote(Per[P].First + ' se reprend en main : de nouveaux d'#130'sirs l''attendent.', C_GREEN);
    Bubble(A, 2, IC_SUN, IC_STAR, 90, 1);
    Exit;
  End;
  If (Act[A].BubT <= 0) And (Rnd(6) = 0) Then Bubble(A, 1, IC_CLOUD, 0, 70, 0);
End;

{ glissement vers une place (s'asseoir, se coucher, entrer) }
Procedure SlideSet(A, X, Y, Z : LongInt);
Begin
  Act[A].SX0 := Act[A].X; Act[A].SY0 := Act[A].Y; Act[A].SX1 := X; Act[A].SY1 := Y; Act[A].SZ1 := Z;
  Act[A].T2 := 0;
End;

{ rend vrai quand le glissement est fini (10 pas) }
Function SlideStep(A, Z0 : LongInt) : Boolean;
Var K : LongInt;
Begin
  Inc(Act[A].T2);
  K := MinI(10, Act[A].T2);
  Act[A].X := Act[A].SX0 + (Act[A].SX1 - Act[A].SX0) * K Div 10;
  Act[A].Y := Act[A].SY0 + (Act[A].SY1 - Act[A].SY0) * K Div 10;
  Act[A].Z := Z0 + (Act[A].SZ1 - Z0) * K Div 10;
  SlideStep := K >= 10;
End;

{ ---- objets dynamiques (assiettes, flaques, journal, pizza) ---- }

Procedure DirtyTiles(X1, Y1, X2, Y2 : LongInt);
Begin
  If Not BgDirty Then
  Begin
    DirtyX1 := X1; DirtyY1 := Y1; DirtyX2 := X2; DirtyY2 := Y2;
  End
  Else
  Begin
    DirtyX1 := MinI(DirtyX1, X1); DirtyY1 := MinI(DirtyY1, Y1);
    DirtyX2 := MaxI(DirtyX2, X2); DirtyY2 := MaxI(DirtyY2, Y2);
  End;
  BgDirty := True;
End;

Procedure ObjDirty(O : LongInt);
Var W, H : LongInt;
Begin
  If (CurLot < 0) Or (O < 0) Then Exit;
  ObjDims(Lot[CurLot].Obj[O].T, Lot[CurLot].Obj[O].R, W, H);
  DirtyTiles(Lot[CurLot].Obj[O].X - 1, Lot[CurLot].Obj[O].Y - 1, Lot[CurLot].Obj[O].X + W, Lot[CurLot].Obj[O].Y + H);
End;

{ ajoute un objet au terrain courant (reutilise les places vides) }
Function AddObj(T, X, Y, R : LongInt) : LongInt;
Var N, K : LongInt;
Begin
  AddObj := -1;
  If CurLot < 0 Then Exit;
  N := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If (N < 0) And (Lot[CurLot].Obj[K].T = 0) And (Lot[CurLot].Obj[K].Res = 0) And (Lot[CurLot].Obj[K].Res2 = 0) Then N := K;
  If N < 0 Then
  Begin
    If Lot[CurLot].NObj >= MAXOBJ Then Exit;
    N := Lot[CurLot].NObj;
    Inc(Lot[CurLot].NObj);
  End;
  FillChar(Lot[CurLot].Obj[N], SizeOf(TObj), 0);
  Lot[CurLot].Obj[N].T := T; Lot[CurLot].Obj[N].X := X; Lot[CurLot].Obj[N].Y := Y; Lot[CurLot].Obj[N].R := R And 3;
  Lot[CurLot].Obj[N].Day := Day;
  BuildOcc(CurLot);
  ObjDirty(N);
  AddObj := N;
End;

Procedure DelObj(O : LongInt);
Begin
  If (CurLot < 0) Or (O < 0) Or (O >= Lot[CurLot].NObj) Then Exit;
  ObjDirty(O);
  Lot[CurLot].Obj[O].T := 0;
  BuildOcc(CurLot);
End;

{ premier objet de type T le plus proche de l'acteur (selon DistM, deja
  calcule) et libre ; -1 sinon }
Function NearestObj(A, T : LongInt; NeedFree : Boolean) : LongInt;
Var K, B, Bd, G : LongInt;
Begin
  B := -1; Bd := 999999;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = T Then
    Begin
      If NeedFree And (FreeSlot(K, A) < 0) Then Continue;
      If Lot[CurLot].Obj[K].St <> 0 Then Continue;
      G := BestAccess(A, K);
      If G < 0 Then Continue;
      If DistM[G] < Bd Then Begin Bd := DistM[G]; B := K; End;
    End;
  NearestObj := B;
End;

{ case d'une surface (table, comptoir) libre de dessus, proche de (X, Y) }
Function FreeTopNear(X, Y : LongInt) : LongInt;
Var K, I, B, Bd, D, T : LongInt;
Begin
  B := -1; Bd := 999999;
  For K := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[K].T;
    If (T = 0) Or ((ObFlags[T] And OF_SURF) = 0) Then Continue;
    I := ObjTile(CurLot, K, 0);
    If TopT[I] <> 0 Then
    Begin
      I := ObjTile(CurLot, K, 1);
      If TopT[I] <> 0 Then Continue;
    End;
    D := AbsI(I Mod LW - X) + AbsI(I Div LW - Y);
    If D < Bd Then Begin Bd := D; B := I; End;
  End;
  FreeTopNear := B;
End;

{ chaise devant une table (pour manger assis) libre et atteignable }
Function TableChair(A : LongInt) : LongInt;
Var K, F, B, Bd, G, T : LongInt;
Begin
  B := -1; Bd := 999999;
  For K := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[K].T;
    If (T <> OB_CHAIR) Or (FreeSlot(K, A) < 0) Then Continue;
    F := FrontTile(CurLot, K, 0);
    If (F < 0) Or (OccT[F] = 0) Then Continue;
    If Lot[CurLot].Obj[OccT[F] - 1].T <> OB_TABLE Then Continue;
    G := BestAccess(A, K);
    If G < 0 Then Continue;
    If DistM[G] < Bd Then Begin Bd := DistM[G]; B := K; End;
  End;
  TableChair := B;
End;

{ siege libre qui fait face a la television (meme piece, assez pres) }
Function TvSeat(A, Tv : LongInt) : LongInt;
Var K, T, B, Bd, D, I, J, G : LongInt;
Begin
  B := -1; Bd := 999999;
  I := ObjTile(CurLot, Tv, 0);
  For K := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[K].T;
    If (T <> OB_SOFA) And (T <> OB_ARMCH) And (T <> OB_CHAIR) Then Continue;
    If FreeSlot(K, A) < 0 Then Continue;
    J := ObjTile(CurLot, K, 0);
    If RoomOf[J] <> RoomOf[I] Then Continue;
    D := AbsI(J Mod LW - I Mod LW) + AbsI(J Div LW - I Div LW);
    If D > 6 Then Continue;
    { le siege regarde vers la tele : sa case avant est plus proche }
    G := FrontTile(CurLot, K, 0);
    If G < 0 Then Continue;
    If AbsI(G Mod LW - I Mod LW) + AbsI(G Div LW - I Div LW) >= D Then Continue;
    G := BestAccess(A, K);
    If G < 0 Then Continue;
    If T = OB_CHAIR Then D := D + 4;
    If D < Bd Then Begin Bd := D; B := K; End;
  End;
  TvSeat := B;
End;

{ ---- competences ---- }

Procedure GainSkill(A, P, S, N : LongInt);
Var L : LongInt;
Begin
  If (S < 0) Or (S >= NSKILL) Then Exit;
  L := Per[P].Skill[S];
  If L >= 10 Then Exit;
  { les actifs progressent plus vite en physique, les serieux en logique }
  If S = SK_PHYSIQUE Then N := N * (8 + Per[P].Pers[P_ACTIF]) Div 10;
  If S = SK_LOGIQUE Then N := N * (18 - Per[P].Pers[P_JOUEUR]) Div 10;
  If S = SK_CREATIV Then N := N * (8 + Per[P].Pers[P_JOUEUR]) Div 10;
  If S = SK_CHARISME Then N := N * (8 + Per[P].Pers[P_EXTRA]) Div 10;
  Per[P].SkXp[S] := Per[P].SkXp[S] + N;
  If Per[P].SkXp[S] >= SkNeed(L) Then
  Begin
    Per[P].SkXp[S] := 0;
    Per[P].Skill[S] := L + 1;
    FloatText(A, SkillName[S] + ' ' + IStr(L + 1), C_BLUEL);
    PostNote(Per[P].First + ' progresse en ' + SkillName[S] + ' : ' + IStr(L + 1) + '/10.', C_BLUE);
    PlaySnd(SN_SKILL);
    If L + 1 = 10 Then AddMemory(P, ME_SKILL, S);
  End;
End;

{ l'age permet-il l'interaction ? }
Function AgeOk(K, St : LongInt) : Boolean;
Begin
  AgeOk := True;
  If St = AG_BEBE Then Begin AgeOk := False; Exit; End;
  If St = AG_BAMBIN Then
  Begin
    AgeOk := (K = IX_NAP) Or (K = IX_SLEEP) Or (K = IX_TV) Or (K = IX_IDLE) Or (K = IX_GOTO) Or (K = IX_TOILET) Or
             (K = IX_GREET) Or (K = IX_TALK) Or (K = IX_JOKE) Or (K = IX_CAKE) Or (K = IX_GOODBYE) Or (K = IX_ADMIRE) Or
             (K = IX_SWING) Or (K = IX_GOHOME);
    Exit;
  End;
  { phase 2b : balancoire (enfants), extincteur et appels (ados, adultes) }
  If (K = IX_SWING) And (St > AG_ENFANT) Then Begin AgeOk := False; Exit; End;
  If ((K = IX_EXTING) Or (K = IX_CALL)) And (St < AG_ADO) Then Begin AgeOk := False; Exit; End;
  End;
  { reserve aux adultes ; les ados : flirter, tenir la main, s'occuper des petits }
  If (St < AG_ADULTE) And ((K = IX_TRYBABY) Or (K = IX_WEDDING) Or (K = IX_PROPOSE) Or (K = IX_MOVEIN) Or
     (K = IX_DIVORCE) Or (K = IX_ADOPT) Or (K = IX_KISS)) Then AgeOk := False;
  If (St = AG_AINE) And (K = IX_TRYBABY) Then AgeOk := False;
  If (St < AG_ADO) And ((K = IX_FLIRT) Or (K = IX_HOLD) Or (K = IX_BREAKUP) Or (K = IX_FEED) Or (K = IX_CHANGE) Or
     (K = IX_ROCK) Or (K = IX_TWALK) Or (K = IX_TTALK) Or (K = IX_TPOTTY)) Then AgeOk := False;
  If (K = IX_HOMEW) And (St <> AG_ENFANT) And (St <> AG_ADO) Then AgeOk := False;
  If St = AG_ENFANT Then
    If (K = IX_COOK) Or (K = IX_REPAIR) Or (K = IX_JOBPC) Or (K = IX_NEWS) Or (K = IX_KISS) Or (K = IX_BILLS) Or
       (K = IX_STCOOK) Or (K = IX_STMECA) Or (K = IX_PIZZA) Or (K = IX_WORK) Or (K = IX_FIGHT) Or (K = IX_BETRAY) Then
      AgeOk := False;
  If St = AG_ADO Then
    If K = IX_WORK Then AgeOk := False;
End;

{ l'interaction entre-t-elle dans l'objet (s'asseoir, se coucher) ? }
Function EntersObj(T, K : LongInt) : Boolean;
Begin
  EntersObj := False;
  If (K = IX_REPAIR) Or (K = IX_CLEAN) Or (K = IX_ADMIRE) Then Exit;
  Case T Of
    OB_CHAIR, OB_ARMCH, OB_SOFA, OB_BENCH, OB_BED1, OB_BED2, OB_TOILET, OB_SHOWER, OB_BATH, OB_PC, OB_CHESS,
    OB_PIANO, OB_CRIB, OB_PEW, OB_HOSPBED, OB_POOL : EntersObj := True;
  End;
End;

{ interaction en cours (les actions a etapes en changent) }
Function EffK(A : LongInt) : LongInt;
Var K, Ok : LongInt;
Begin
  K := Act[A].QK[0]; Ok := Act[A].Ok;
  EffK := K;
  If K = IX_COOK Then
  Begin
    If Ok = 0 Then EffK := IX_SNACK Else If Ok = 1 Then EffK := IX_COOK Else EffK := IX_EAT;
  End
  Else If K = IX_EATPIZ Then
  Begin
    If Ok >= 1 Then EffK := IX_EATPIZ;
  End
  Else If K = IX_DISHES Then EffK := IX_DISHES
  Else If (K = IX_TV) And (Ok = 1) Then EffK := IX_TV;
End;

Procedure Fail(A, Ic : LongInt);
Begin
  Release(A);
  If Ic > 0 Then Bubble(A, 1, IC_QUEST, Ic, 75, 0);
  Act[A].Hold := HO_NONE;
  Act[A].Anim := AN_STAND; Act[A].Z := 0;
  QPop(A);
  Act[A].Ok := 0;
End;

{ fin normale d'une action }
Procedure Finish(A : LongInt);
Begin
  Release(A);
  Act[A].Anim := AN_STAND; Act[A].Z := 0;
  Act[A].Engaged := 0;
  QPop(A);
  Act[A].Ok := 0;
  Act[A].Idle := 0;
End;

Procedure StartWork(A : LongInt); Forward;
Function IsViv(A : LongInt) : Boolean; Forward;
Function IsBaby(P : LongInt) : Boolean; Forward;
Function RomOk(A, B, K : LongInt) : Boolean; Forward;
Function LoverOf(P : LongInt) : LongInt; Forward;
Procedure Jealousy(A, Pa, Pb : LongInt); Forward;
Procedure Wedding(Pa, Pb : LongInt); Forward;
Procedure MoveInto(P, F : LongInt); Forward;
Function NewFamFor(P : LongInt) : LongInt; Forward;
Procedure ActorGone(P : LongInt); Forward;
Procedure VisitLeave(A : LongInt); Forward;
Function InviteGuest(P : LongInt) : LongInt; Forward;
Procedure TryBabyDone(A : LongInt); Forward;
Procedure AgeUp(P : LongInt; Cake : Boolean); Forward;
Procedure Adopt(St : LongInt); Forward;
Procedure LifeNewDay; Forward;
Function WorkStartMin(C : LongInt) : LongInt; Forward;
Function WorkCallMin(C : LongInt) : LongInt; Forward;
Procedure Bulletin(P : LongInt); Forward;
Procedure SocialWorkerTakes(P : LongInt); Forward;
Function PtTitle(P : LongInt) : String; Forward;
Procedure SocialStart(A : LongInt); Forward;
{ phase 2b (Partie 13d et 12 ter) }
Procedure Use2bMinute(A, K, O : LongInt); Forward;
Function Use2bDone(A, K, O : LongInt) : Boolean; Forward;
Procedure FireRisk(A, O : LongInt); Forward;
Function ShockCheck(A, O : LongInt) : Boolean; Forward;
Procedure AlienCheck(A : LongInt); Forward;
Procedure GraveCalm(A, O : LongInt); Forward;
Procedure TripStep(A : LongInt); Forward;
Procedure SvcStep(A : LongInt); Forward;
Procedure TripCtrl; Forward;
Procedure TripArrive; Forward;

{ ---- l'escalier (phase 2b) ----
  Une action peut viser l'autre niveau : objet QO + 1000 (niveau 0) ou
  + 2000 (niveau 1), case d'"Aller ici" QT + 1000 / + 2000, ou un Viveo
  qui est a l'autre etage. Avant de la preparer, le Viveo marche jusqu'au
  bout de l'escalier, monte ou descend les marches, puis l'action
  reprend au bon niveau (le numero est alors ramene a celui du niveau). }
Function TargetLv(A : LongInt) : LongInt;
Var K, O, Tg : LongInt;
Begin
  TargetLv := -1;
  If Act[A].NQ = 0 Then Exit;
  K := Act[A].QK[0]; O := Act[A].QO[0]; Tg := Act[A].QT[0];
  If (K = IX_WORK) Or (K = IX_SCHOOL) Or ((K = IX_GOHOME) And (O < 0)) Then TargetLv := 0
  Else If O >= 2000 Then TargetLv := 1
  Else If O >= 1000 Then TargetLv := 0
  Else If (K = IX_GOTO) And (Tg >= 1000) Then TargetLv := Tg Div 1000 - 1
  Else If IsSoc(K) And (Tg >= 0) And (Tg < MAXACT) Then
  Begin
    If (Act[Tg].Used <> 0) And (Act[Tg].Away = 0) Then TargetLv := ALv[Tg];
  End;
End;

{ vrai tant que le Viveo est occupe par l'escalier (rien d'autre ce pas) }
Function LevelGate(A : LongInt) : Boolean;
Var W, B, H, E, Sx, Sy, Ex, Ey, N, S, T : LongInt;
Begin
  LevelGate := False;
  If ClSt[A] = 0 Then
  Begin
    If (Act[A].St <> 0) Or (Act[A].NQ = 0) Then Exit;
    W := TargetLv(A);
    If W < 0 Then Exit;
    If W = ALv[A] Then
    Begin
      If Act[A].QO[0] >= 1000 Then Act[A].QO[0] := Act[A].QO[0] Mod 1000;
      If (Act[A].QK[0] = IX_GOTO) And (Act[A].QT[0] >= 1000) Then Act[A].QT[0] := Act[A].QT[0] Mod 1000;
      Exit;
    End;
    If Act[A].Cancel <> 0 Then
    Begin
      If Act[A].QO[0] >= 1000 Then Act[A].QO[0] := -1;
      Exit;
    End;
    LevelGate := True;
    If Not StairEnds(CurLot, B, H) Then Begin FloatText(A, 'Pas d''escalier', C_RED); Fail(A, IC_QUEST); Exit; End;
    If ALv[A] = 0 Then E := B Else E := H;
    Release(A);
    If ATile(A) = E Then Act[A].PLen := 0
    Else If Not PathTo(A, E) Then Begin Fail(A, IC_QUEST); Exit; End;
    ClSt[A] := 1; ClDn[A] := ALv[A]; ClT[A] := 0;
    Exit;
  End;
  LevelGate := True;
  If ClSt[A] = 1 Then
  Begin
    If WalkStep(A) Then
    Begin
      ClSt[A] := 2; ClT[A] := 0;
      { on descend : le Viveo passe au rez-de-chaussee, en haut des marches }
      If ClDn[A] = 1 Then Begin ALv[A] := 0; Act[A].Z := FLOORQ; End;
    End;
    Exit;
  End;
  { sur les marches : du centre d'un bout au centre de l'autre (4 cases) }
  If Not StairEnds(CurLot, B, H) Then Begin ClSt[A] := 0; Act[A].Z := 0; Exit; End;
  N := 44;
  Inc(ClT[A]);
  If ClDn[A] = 0 Then Begin TileC(B, Sx, Sy); TileC(H, Ex, Ey); End
  Else Begin TileC(H, Sx, Sy); TileC(B, Ex, Ey); End;
  T := MinI(ClT[A], N);
  Act[A].X := Sx + (Ex - Sx) * T Div N; Act[A].Y := Sy + (Ey - Sy) * T Div N;
  S := Clamp(4 * QT * T Div N - QT Div 2, 0, 3 * QT);
  If ClDn[A] = 0 Then Act[A].Z := FLOORQ * S Div (3 * QT) Else Act[A].Z := FLOORQ - FLOORQ * S Div (3 * QT);
  Act[A].Dir := Angle(Ex - Sx, Ey - Sy);
  Act[A].Anim := AN_WALK; Act[A].Moved := 1;
  If ClT[A] >= N Then
  Begin
    ClSt[A] := 0; Act[A].Z := 0;
    Act[A].X := Ex; Act[A].Y := Ey;
    If ClDn[A] = 0 Then ALv[A] := 1 Else ALv[A] := 0;
    Act[A].PLen := 0; Act[A].PPos := 0;
  End;
End;
Procedure SocialMinute(A : LongInt); Forward;
Procedure SocialEnd(A : LongInt); Forward;

{ planification : etape 0 }
Procedure PlanStep(A : LongInt);
Var K, O, Tg, T, G, X, Y, Tx, Ty, B, Bd, J, P : LongInt;
Begin
  K := Act[A].QK[0]; O := Act[A].QO[0]; Tg := Act[A].QT[0]; P := Act[A].P;
  If Act[A].Cancel <> 0 Then Begin Finish(A); Exit; End;
  If (K = IX_WORK) Or (K = IX_SCHOOL) Then Begin StartWork(A); Exit; End;
  If ATile(A) < 0 Then Begin Fail(A, 0); Exit; End;
  If (P >= 0) And Not AgeOk(K, Per[P].Stage) Then Begin Fail(A, IC_QUEST); Exit; End;
  If ((K = IX_TRYBABY) Or (K = IX_WEDDING)) And (Tg < 0) Then
  Begin
    B := -1;
    J := LoverOf(P);
    If J >= 0 Then B := ActOf(J);
    If (B >= 0) And ((Act[B].Away <> 0) Or (B = A)) Then B := -1;
    If (K = IX_WEDDING) And (B >= 0) Then If LoveOf(P, J) <> LV_ENGAGED Then B := -1;
    If (K = IX_TRYBABY) And (B >= 0) Then If Per[J].Stage < AG_ADULTE Then B := -1;
    If B < 0 Then
    Begin
      If K = IX_WEDDING Then PostNote(Per[P].First + ' doit d''abord se fiancer, et l''autre doit '#136'tre l'#133'.', C_RED)
      Else PostNote(Per[P].First + ' : l'''#136'tre aim'#130' doit '#136'tre sur le terrain.', C_RED);
      Fail(A, IC_HEART);
      Exit;
    End;
    Act[A].Partner := B;
  End;
  If (K = IX_HOMEW) And (P >= 0) And (PX[P].Homew = 0) Then Begin FloatText(A, 'Pas de devoirs', C_TEXT); Fail(A, 0); Exit; End;
  If (K = IX_CAKE) And (P >= 0) And (Per[P].Stage >= AG_AINE) Then Begin Fail(A, IC_CAKE); Exit; End;
  Case K Of
    IX_GOTO :
      Begin
        If Not PathTo(A, Tg) Then Begin Fail(A, IC_QUEST); Exit; End;
        Act[A].St := 1;
        Exit;
      End;
    IX_IDLE :
      Begin
        { flaner : une case au hasard pas trop loin }
        DistFrom(CurLot, ATile(A));
        B := -1;
        For J := 0 To 30 Do
        Begin
          G := Rnd(LW * LH);
          If (DistM[G] < 999999) And (DistM[G] > 20) And (DistM[G] < 120) And (OccT[G] = 0) Then Begin B := G; Break; End;
        End;
        If (B < 0) Or Not PathTo(A, B) Then Begin Act[A].St := 2; Exit; End;
        Act[A].St := 1;
        Exit;
      End;
  End;
  If IsSoc(K) Then
  Begin
    If (Tg < 0) Or (Tg >= MAXACT) Or (Act[Tg].Used = 0) Or (Act[Tg].Away <> 0) Or (ATile(Tg) < 0) Then
    Begin
      Fail(A, IC_SOCIAL);
      Exit;
    End;
    { case voisine libre de la cible, la plus proche }
    G := ATile(Tg);
    DistFrom(CurLot, ATile(A));
    B := -1; Bd := 999999;
    For J := 0 To 7 Do
    Begin
      Tx := G Mod LW + DX8[J]; Ty := G Div LW + DY8[J];
      If Not Walkable(Tx, Ty) Then Continue;
      If (J < 4) And Not EdgeFree(CurLot, G Mod LW, G Div LW, J) Then Continue;
      If (J >= 4) And Not StepOk(CurLot, G Mod LW, G Div LW, J) Then Continue;
      X := DistM[Ty * LW + Tx];
      If J >= 4 Then X := X + 8;
      If X < Bd Then Begin Bd := X; B := Ty * LW + Tx; End;
    End;
    If B < 0 Then Begin Fail(A, IC_SOCIAL); Exit; End;
    If Not PathTo(A, B) Then Begin Fail(A, IC_SOCIAL); Exit; End;
    Act[A].St := 1; Act[A].T := 0;
    Exit;
  End;
  { action sur un objet }
  If (O < 0) Or (O >= Lot[CurLot].NObj) Or (Lot[CurLot].Obj[O].T = 0) Then Begin Fail(A, IC_QUEST); Exit; End;
  T := Lot[CurLot].Obj[O].T;
  DistFrom(CurLot, ATile(A));
  { actions a etapes : on choisit l'objet de l'etape }
  If (K = IX_COOK) And (Act[A].Ok = 0) And (T <> OB_FRIDGE) Then
  Begin
    J := NearestObj(A, OB_FRIDGE, True);
    If J < 0 Then Begin Fail(A, IC_FOOD); Exit; End;
    O := J; Act[A].QO[0] := J; T := OB_FRIDGE;
  End;
  If (K = IX_DISHES) And (T <> OB_PLATE) And (Act[A].Ok = 0) Then
  Begin
    J := NearestObj(A, OB_PLATE, True);
    If J < 0 Then Begin Fail(A, IC_PLATE); Exit; End;
    O := J; Act[A].QO[0] := J; T := OB_PLATE;
  End;
  If (Lot[CurLot].Obj[O].St <> 0) And (K <> IX_REPAIR) Then
  Begin
    Fail(A, IC_WRENCH);
    Exit;
  End;
  If (K = IX_REPAIR) And (Lot[CurLot].Obj[O].St = 0) Then Begin Fail(A, 0); Exit; End;
  If K <> IX_ADMIRE Then
    If Not Reserve(O, A) Then Begin Fail(A, IC_QUEST); Exit; End;
  G := BestAccess(A, O);
  If G < 0 Then Begin Fail(A, IC_QUEST); Exit; End;
  If Not PathTo(A, G) Then Begin Fail(A, IC_QUEST); Exit; End;
  Act[A].St := 1; Act[A].T := 0;
End;

{ actions a deux (bebe, mariage) : l'autre rejoint l'initiateur }
Procedure PartnerJoin(A, K, O : LongInt);
Var B, J, G, Tl : LongInt;
Begin
  If ((K <> IX_TRYBABY) And (K <> IX_WEDDING)) Or (Act[A].QT[0] >= 0) Then Exit;
  B := Act[A].Partner;
  If (B < 0) Or (B >= MAXACT) Or Not IsViv(B) Then Exit;
  If (Act[B].NQ > 0) And (Act[B].QK[0] = K) Then Exit;
  If Act[B].NQ > 0 Then Act[B].Cancel := 1;
  If K = IX_TRYBABY Then QFront(B, IX_TRYBABY, O, A, 1)
  Else
  Begin
    Tl := ATile(A);
    QFront(B, IX_GOTO, -1, Tl, 1);
    { les invites s'approchent de l'arche }
    For J := 0 To MAXACT - 1 Do
      If IsViv(J) And (J <> A) And (J <> B) And (Act[J].Away = 0) And (Act[J].NQ = 0) And (Per[Act[J].P].Stage > AG_BEBE) Then
      Begin
        G := FrontTile(CurLot, O, 0);
        If G >= 0 Then Dummy := LongInt(QPush(J, IX_GOTO, -1, G, 1));
      End;
    PostNote('C'#130'r'#130'monie de mariage sous l''arche !', C_PINK);
  End;
End;

{ l'initiateur attend que l'autre soit pret }
Function PartnerWait(A : LongInt) : Boolean;
Var B, K : LongInt;
Begin
  PartnerWait := False;
  K := Act[A].QK[0];
  If ((K <> IX_TRYBABY) And (K <> IX_WEDDING)) Or (Act[A].QT[0] >= 0) Then Exit;
  If Act[A].T >= Act[A].Dur * 4 Then Exit;
  B := Act[A].Partner;
  If (B < 0) Or (B >= MAXACT) Or Not IsViv(B) Or (Act[B].Away <> 0) Then Exit;
  If K = IX_TRYBABY Then
    PartnerWait := (Act[B].NQ > 0) And (Act[B].QK[0] = IX_TRYBABY) And (Act[B].St < 3)
  Else
    PartnerWait := (AbsI(Act[B].X - Act[A].X) + AbsI(Act[B].Y - Act[A].Y) > 3 * QT) And (Act[B].NQ > 0);
End;

{ approche : etape 2 }
Procedure ApproachStep(A : LongInt);
Var K, O, T, X, Y, Z, D : LongInt;
Begin
  K := Act[A].QK[0]; O := Act[A].QO[0];
  If K = IX_GOTO Then Begin Finish(A); Exit; End;
  If K = IX_IDLE Then
  Begin
    Act[A].St := 3; Act[A].T := 0; Act[A].Dur := 2 + Rnd(4);
    Exit;
  End;
  If IsSoc(K) Then Begin SocialStart(A); Exit; End;
  T := Lot[CurLot].Obj[O].T;
  If EntersObj(T, EffK(A)) Then
  Begin
    If Act[A].T2 = 0 Then
    Begin
      SpotW(O, Act[A].UseS, X, Y, Z, D);
      Act[A].Dir := D;
      SlideSet(A, X, Y, Z);
      { garde le point de depart pour sortir }
      Act[A].SX0 := Act[A].X; Act[A].SY0 := Act[A].Y;
      Act[A].Anim := AN_WALK;
    End;
    Act[A].Moved := 1;
    If Not SlideStep(A, 0) Then Exit;
  End
  Else
    FaceObj(A, O);
  Act[A].St := 3; Act[A].T := 0;
  Act[A].Dur := IxDur[EffK(A)];
  PartnerJoin(A, K, O);
  If (K = IX_COOK) And (Act[A].Ok = 0) Then Act[A].Dur := 2;
  If (K = IX_DISHES) And (Act[A].Ok = 0) Then Act[A].Dur := 1;
  If (K = IX_EATPIZ) And (Act[A].Ok = 0) Then Act[A].Dur := 1;
  If (K = IX_TV) And (Act[A].Ok = 0) Then Act[A].Dur := 1;
  If K = IX_REPAIR Then Act[A].Dur := MaxI(8, 40 - 3 * Per[Act[A].P].Skill[SK_MECA]);
  If K = IX_CLEAN Then Act[A].Dur := MaxI(4, 14 - Per[Act[A].P].Skill[SK_NETTOY]);
  If (K = IX_COOK) And (Act[A].Ok = 1) Then
  Begin
    Act[A].Dur := MaxI(10, 25 - Per[Act[A].P].Skill[SK_CUISINE]);
    PlaySnd(SN_COOK);
  End;
  Case T Of
    OB_SHOWER, OB_BATH, OB_SINK, OB_KSINK : If (K <> IX_REPAIR) And (K <> IX_CLEAN) Then PlaySnd(SN_WATER);
    OB_TV : If K = IX_TV Then Begin Lot[CurLot].Obj[O].Spare := 1; ObjDirty(O); End;
    OB_STEREO : If K = IX_DANCE Then Begin Lot[CurLot].Obj[O].Spare := 1; PlaySnd(SN_DANCE); End;
    OB_PIANO : If K = IX_PIANO Then PlaySnd(SN_PIANO);
    OB_PHONE : PlaySnd(SN_PHONE);
  End;
End;

{ effets d'une minute d'utilisation }
Procedure UseMinute(A : LongInt);
Var K, P, O, T, Q, G, N, S : LongInt;
Begin
  K := EffK(A); P := Act[A].P; O := Act[A].QO[0];
  If P < 0 Then Exit;
  Q := 100; T := 0;
  If (O >= 0) And (O < Lot[CurLot].NObj) And Not IsSoc(Act[A].QK[0]) Then
  Begin
    T := Lot[CurLot].Obj[O].T;
    If T > 0 Then Q := ObQual[T];
  End;
  { siege occupe pour manger ou regarder la tele : son confort compte }
  If (Act[A].UseO >= 0) And (Act[A].UseO <> O) Then
    If EntersObj(Lot[CurLot].Obj[Act[A].UseO].T, IX_SIT) Then
      NeedAdd(P, N_CONFORT, ObQual[Lot[CurLot].Obj[Act[A].UseO].T] * 30 Div 100);
  If IxNeed1[K] >= 0 Then
  Begin
    If ((K = IX_SLEEP) Or (K = IX_NAP)) And (IxNeed1[K] = N_ENERGIE) Then G := IxRate1[K] * Q Div 100
    Else G := IxRate1[K] * 10 * Q Div 100;
    If (K = IX_EAT) Then G := G + Per[P].Skill[SK_CUISINE] * 20;
    If (K = IX_EAT) And (Act[A].Wait = 99) Then G := G Div 2;     { repas rate }
    NeedAdd(P, IxNeed1[K], G);
  End;
  If IxNeed2[K] >= 0 Then NeedAdd(P, IxNeed2[K], IxRate2[K] * 10 * Q Div 100);
  If IxSkill[K] >= 0 Then GainSkill(A, P, IxSkill[K], 10);
  If (K = IX_COOK) Then GainSkill(A, P, SK_CUISINE, 6);
  If (K = IX_WORKOUT) Then NeedAdd(P, N_DIVERT, 50);
  If (K = IX_READ) Then GainSkill(A, P, SK_LOGIQUE, 2);
  If (T > 0) And ((ObFlags[T] And OF_DIRTY) <> 0) And (K <> IX_CLEAN) Then
    If Rnd(100) < 12 Then Lot[CurLot].Obj[O].Dirt := MinI(100, Lot[CurLot].Obj[O].Dirt + 2);
  If (T > 0) And ((ObFlags[T] And OF_BREAK) <> 0) And (K <> IX_REPAIR) Then
  Begin
    Lot[CurLot].Obj[O].Wear := MinI(250, Lot[CurLot].Obj[O].Wear + 1);
    { panne : de plus en plus probable avec l'usure }
    If (Lot[CurLot].Obj[O].Wear > 120) And (Rnd(3000) < Lot[CurLot].Obj[O].Wear - 100) Then
    Begin
      Lot[CurLot].Obj[O].St := 1;
      ObjDirty(O);
      PostNote('En panne : ' + ObName[T] + '. Appelez un r'#130'parateur ou r'#130'parez-le vous-m'#136'me.', C_RED);
      Bubble(A, 1, IC_WRENCH, IC_ANGRY, 100, 0);
      Act[A].Cancel := 1;
      PlaySnd(SN_ERR);
    End;
  End;
  Case K Of
    IX_PAINT :
      Begin
        Lot[CurLot].Obj[O].V := MinI(100, Lot[CurLot].Obj[O].V + 1 + Per[P].Skill[SK_CREATIV] Div 3);
        If Lot[CurLot].Obj[O].V >= 100 Then
        Begin
          Act[A].Cancel := 1;
          FloatText(A, 'Toile termin'#130'e', C_GREEN);
          ObjDirty(O);
        End;
      End;
    IX_PIANO, IX_DANCE :
      Begin
        { les autres dans la piece ecoutent (ou souffrent) }
        For N := 0 To MAXACT - 1 Do
          If (N <> A) And (Act[N].Used <> 0) And (Act[N].Away = 0) And (Act[N].P >= 0) And (ATile(N) >= 0) And
             (ATile(A) >= 0) Then
            If RoomOf[ATile(N)] = RoomOf[ATile(A)] Then
            Begin
              If (K = IX_DANCE) Or (Per[P].Skill[SK_CREATIV] >= 3) Then NeedAdd(Act[N].P, N_DIVERT, 15)
              Else If Rnd(30) = 0 Then Bubble(N, 1, IC_MUSIC, IC_ANGRY, 60, 0);
            End;
        If (K = IX_PIANO) And (Act[A].T Mod 6 = 0) Then PlaySnd(SN_PIANO);
      End;
    IX_STARS :
      If NightLevel < 3 Then NeedAdd(P, N_DIVERT, -20);   { de jour, on ne voit pas grand-chose }
    IX_CLEAN :
      If T > 0 Then
      Begin
        Lot[CurLot].Obj[O].Dirt := MaxI(0, Lot[CurLot].Obj[O].Dirt - 10 - Per[P].Skill[SK_NETTOY] * 2);
        NeedAdd(P, N_HYGIENE, -30);
      End;
    IX_SHOWER, IX_BATH :
      If (Act[A].T = 0) And (T > 0) Then
      Begin
        S := Lot[CurLot].Obj[O].Dirt Div 4 + 8 - Per[P].Skill[SK_NETTOY];
        If Rnd(100) < S Then Act[A].Wait := 98;     { flaque en sortant }
      End;
  End;
  If (K >= IX_OBJ2) Or (K = IX_SLEEP) Or (K = IX_NAP) Then Use2bMinute(A, K, O);
End;

{ fin d'une utilisation : effets, etape suivante des actions enchainees ;
  rend vrai si l'action continue (etape suivante) }
Function UseDone(A : LongInt) : Boolean;
Var K, O, T, P, J, X, Y, I : LongInt;
Begin
  UseDone := False;
  K := Act[A].QK[0]; O := Act[A].QO[0]; P := Act[A].P;
  T := 0;
  If (O >= 0) And (O < Lot[CurLot].NObj) Then T := Lot[CurLot].Obj[O].T;
  If IsSoc(K) Then Begin SocialEnd(A); Exit; End;
  If Act[A].Cancel <> 0 Then
  Begin
    { action annulee : la television reste allumee, le repas est perdu }
    If (K = IX_COOK) And (Act[A].Hold = HO_PLATE) Then Act[A].Hold := HO_NONE;
    Exit;
  End;
  If K >= IX_OBJ2 Then Begin UseDone := Use2bDone(A, K, O); Exit; End;
  Case K Of
    IX_COOK :
      Begin
        If Act[A].Ok = 0 Then
        Begin
          { du refrigerateur a la cuisiniere }
          Release(A);
          DistFrom(CurLot, ATile(A));
          J := NearestObj(A, OB_STOVE, True);
          Act[A].Ok := 1;
          If J < 0 Then
          Begin
            Act[A].Ok := 2; Act[A].Hold := HO_PLATE;
            J := TableChair(A);
            If J < 0 Then Begin Act[A].Ok := 3; Act[A].St := 3; Act[A].T := 0; Act[A].Dur := 18; UseDone := True; Exit; End;
          End;
          Act[A].QO[0] := J; Act[A].St := 0;
          UseDone := True;
          Exit;
        End;
        If Act[A].Ok = 1 Then
        Begin
          { repas rate (cuisinier debutant) }
          Act[A].Wait := 0;
          If Rnd(100) < 22 - Per[P].Skill[SK_CUISINE] * 5 Then
          Begin
            Act[A].Wait := 99;
            FloatText(A, 'Repas rat'#130, C_RED);
            Bubble(A, 1, IC_FOOD, IC_ANGRY, 80, 0);
          End;
          Lot[CurLot].Obj[O].Dirt := MinI(100, Lot[CurLot].Obj[O].Dirt + 8);
          { incendie : cuisinier debutant, objets trop pres de la cuisiniere }
          FireRisk(A, O);
          Release(A);
          Act[A].Hold := HO_PLATE;
          DistFrom(CurLot, ATile(A));
          J := TableChair(A);
          Act[A].Ok := 2;
          If J < 0 Then
          Begin
            { pas de chaise : on mange debout }
            Act[A].Ok := 3; Act[A].St := 3; Act[A].T := 0; Act[A].Dur := 18;
            UseDone := True;
            Exit;
          End;
          Act[A].QO[0] := J; Act[A].St := 0;
          UseDone := True;
          Exit;
        End;
        { fin du repas : assiette sale sur la table }
        Act[A].Hold := HO_NONE;
        I := FreeTopNear(Act[A].X Div QT, Act[A].Y Div QT);
        If I >= 0 Then Dummy := AddObj(OB_PLATE, I Mod LW, I Div LW, 0);
        PlaySnd(SN_EAT);
      End;
    IX_EATPIZ :
      If Act[A].Ok = 0 Then
      Begin
        { une part : la boite se vide }
        Lot[CurLot].Obj[O].V := Lot[CurLot].Obj[O].V - 1;
        If Lot[CurLot].Obj[O].V <= 0 Then
        Begin
          Release(A);
          DelObj(O);
        End
        Else Release(A);
        Act[A].Hold := HO_PIZZA;
        DistFrom(CurLot, ATile(A));
        J := TableChair(A);
        Act[A].Ok := 1;
        If J < 0 Then Begin Act[A].Ok := 2; Act[A].St := 3; Act[A].T := 0; Act[A].Dur := IxDur[IX_EATPIZ]; UseDone := True; Exit; End;
        Act[A].QO[0] := J; Act[A].St := 0;
        UseDone := True;
        Exit;
      End
      Else Act[A].Hold := HO_NONE;
    IX_DISHES :
      If Act[A].Ok = 0 Then
      Begin
        Release(A);
        DelObj(O);
        Act[A].Hold := HO_DIRTY;
        DistFrom(CurLot, ATile(A));
        J := NearestObj(A, OB_KSINK, True);
        If J < 0 Then J := NearestObj(A, OB_SINK, True);
        If J < 0 Then J := NearestObj(A, OB_TRASH, False);
        If J < 0 Then Begin Act[A].Hold := HO_NONE; Exit; End;
        Act[A].Ok := 1; Act[A].QO[0] := J; Act[A].St := 0;
        UseDone := True;
        Exit;
      End
      Else
      Begin
        Act[A].Hold := HO_NONE;
        GainSkill(A, P, SK_NETTOY, 20);
      End;
    IX_TV :
      If Act[A].Ok = 0 Then
      Begin
        { la tele est allumee : on cherche un siege qui lui fait face }
        Release(A);
        DistFrom(CurLot, ATile(A));
        J := TvSeat(A, O);
        Act[A].Ok := 1;
        Act[A].Partner := O;
        If J < 0 Then Begin Act[A].St := 3; Act[A].T := 0; Act[A].Dur := IxDur[IX_TV]; UseDone := True; Exit; End;
        Act[A].QO[0] := J; Act[A].St := 0;
        UseDone := True;
        Exit;
      End
      Else
      Begin
        J := Act[A].Partner;
        If (J >= 0) And (J < Lot[CurLot].NObj) And (Lot[CurLot].Obj[J].T = OB_TV) Then
        Begin
          Lot[CurLot].Obj[J].Spare := 0;
          ObjDirty(J);
        End;
      End;
    IX_TOILET :
      Begin
        PlaySnd(SN_FLUSH);
        If Rnd(10) < 3 Then Lot[CurLot].Obj[O].Dirt := MinI(100, Lot[CurLot].Obj[O].Dirt + 5);
      End;
    IX_SHOWER, IX_BATH :
      If Act[A].Wait = 98 Then
      Begin
        Act[A].Wait := 0;
        I := FrontTile(CurLot, O, 0);
        If (I >= 0) And (OccT[I] = 0) Then Dummy := AddObj(OB_PUDDLE, I Mod LW, I Div LW, 0);
      End;
    IX_REPAIR :
      If Not ShockCheck(A, O) Then
      Begin
        Lot[CurLot].Obj[O].St := 0; Lot[CurLot].Obj[O].Wear := 0; Lot[CurLot].Obj[O].Spare := 0;
        ObjDirty(O);
        FloatText(A, 'R'#130'par'#130, C_GREEN);
        GainSkill(A, P, SK_MECA, 60);
      End;
    IX_STARS : AlienCheck(A);
    IX_CLEAN :
      If (T = OB_PUDDLE) Or (T = OB_ASH) Then Begin Release(A); DelObj(O); GainSkill(A, P, SK_NETTOY, 25); End
      Else If Lot[CurLot].Obj[O].Dirt > 0 Then
      Begin
        { pas fini : on continue }
        Act[A].T := 0;
        UseDone := True;
        Exit;
      End;
    IX_TRASH :
      Begin
        Lot[CurLot].Obj[O].V := 0;
        ObjDirty(O);
        GainSkill(A, P, SK_NETTOY, 10);
      End;
    IX_BILLS :
      If Fam[CurFam].Bills > 0 Then
      Begin
        If Fam[CurFam].Funds >= Fam[CurFam].Bills Then
        Begin
          Fam[CurFam].Funds := Fam[CurFam].Funds - Fam[CurFam].Bills;
          FloatText(A, '-' + NStr(Fam[CurFam].Bills) + ' V$', C_RED);
          PostNote('Factures pay'#130'es : ' + VStr(Fam[CurFam].Bills) + '.', C_TEXT);
          Fam[CurFam].Bills := 0; Fam[CurFam].BillDays := 0;
          Lot[CurLot].Obj[O].Spare := 0;
          ObjDirty(O);
          PlaySnd(SN_COIN);
        End
        Else
        Begin
          Bubble(A, 1, IC_MONEY, IC_ANGRY, 90, 0);
          PostNote('Pas assez de Vivors pour payer les factures !', C_RED);
        End;
      End
      Else Bubble(A, 1, IC_MAIL, IC_QUEST, 60, 0);
    IX_PIZZA :
      If Fam[CurFam].Funds >= 40 Then
      Begin
        Fam[CurFam].Funds := Fam[CurFam].Funds - 40;
        FloatText(A, '-40 V$', C_RED);
        PizzaAt := Day * 1440 + Minute + 45;
        PostNote('Pizza command'#130'e : livraison dans 45 minutes (40 V$).', C_TEXT);
      End;
    IX_SELLART :
      If Lot[CurLot].Obj[O].V >= 100 Then
      Begin
        J := 30 + Per[P].Skill[SK_CREATIV] * 25 + Rnd(20);
        Fam[CurFam].Funds := Fam[CurFam].Funds + J;
        Fam[CurFam].Earned := Fam[CurFam].Earned + J;
        Lot[CurLot].Obj[O].V := 0;
        ObjDirty(O);
        FloatText(A, '+' + NStr(J) + ' V$', C_MONEY);
        PlaySnd(SN_COIN);
      End
      Else Bubble(A, 1, IC_PALETTE, IC_QUEST, 60, 0);
    IX_HOMEW :
      If P >= 0 Then
      Begin
        PX[P].Homew := 0; Inc(PX[P].HwDays);
        Per[P].Perf := Clamp(Per[P].Perf + 10, -100, 100);
        FloatText(A, 'Devoirs faits', C_GREEN);
        AspEvent(P, EV_HOMEW, -1);
      End;
    IX_CAKE :
      Begin
        Release(A);
        DelObj(O);
        AgeUp(P, True);
      End;
    IX_TRYBABY :
      If Act[A].QT[0] < 0 Then
      Begin
        TryBabyDone(A);
        J := Act[A].Partner;
        If (J >= 0) And (J < MAXACT) And (Act[J].NQ > 0) And (Act[J].QK[0] = IX_TRYBABY) Then Act[J].Cancel := 1;
      End;
    IX_WEDDING :
      Begin
        J := Act[A].Partner;
        If (J >= 0) And (J < MAXACT) And IsViv(J) And (AbsI(Act[J].X - Act[A].X) + AbsI(Act[J].Y - Act[A].Y) <= 4 * QT) Then
        Begin
          FaceTo(J, Act[A].X, Act[A].Y);
          Act[J].Anim := AN_KISS; Act[A].Anim := AN_KISS;
          Wedding(P, Act[J].P);
        End
        Else PostNote('Le mariage est remis : l''autre n''est pas venu sous l''arche.', C_RED);
      End;
    IX_INVITE :
      If InviteGuest(P) < 0 Then PostNote('Personne n''est libre pour venir.', C_TEXT);
    IX_ADOPT :
      If (TestMode <> 0) Or (AutoMode <> 0) Then Adopt(AG_BEBE) Else Begin PendDlg := 3; PendP := P; End;
    IX_MOURN :
      If P >= 0 Then
      Begin
        GraveCalm(A, O);
        If PX[P].Mourn > 0 Then Dec(PX[P].Mourn);
        NeedAdd(P, N_SOCIAL, 1500);
        Bubble(A, 1, IC_GRAVE, IC_HEART, 90, 1);
      End;
    IX_NEWS, IX_JOBPC :
      Begin
        JobOfferA := A;
        If T = OB_NEWS Then Begin Release(A); DelObj(O); End;
      End;
    IX_PHONE :
      Begin
        { bavarder avec un ami : relation +1 }
        For J := 0 To MAXP - 1 Do
          If (Per[J].Used <> 0) And (J <> P) And (Per[J].Fam <> Per[P].Fam) And Knows(P, J) And (Rnd(3) = 0) Then
          Begin
            RelD[P, J] := Clamp(RelD[P, J] + 3, -100, 100); RelD[J, P] := RelD[P, J];
            Break;
          End;
      End;
  End;
End;

{ sortie : etape 4 ; rend vrai quand c'est fini (on glisse vers la case
  d'acces gardee a l'entree) }
Function ExitStep(A : LongInt) : Boolean;
Var O, K : LongInt;
Begin
  ExitStep := True;
  K := Act[A].QK[0]; O := Act[A].UseO;
  If (Act[A].Z = 0) And Not ((O >= 0) And Not IsSoc(K) And EntersObj(Lot[CurLot].Obj[O].T, EffK(A))) Then Exit;
  If Act[A].T2 >= 0 Then
  Begin
    Act[A].SX1 := Act[A].SX0; Act[A].SY1 := Act[A].SY0;
    Act[A].T2 := -1;
  End;
  Act[A].Anim := AN_WALK; Act[A].Moved := 1;
  ExitStep := False;
  If Act[A].Z > 0 Then Act[A].Z := MaxI(0, Act[A].Z - 6);
  Act[A].X := Act[A].X + (Act[A].SX1 - Act[A].X) Div 3;
  Act[A].Y := Act[A].Y + (Act[A].SY1 - Act[A].Y) Div 3;
  If (AbsI(Act[A].X - Act[A].SX1) < 4) And (AbsI(Act[A].Y - Act[A].SY1) < 4) And (Act[A].Z = 0) Then
  Begin
    Act[A].X := Act[A].SX1; Act[A].Y := Act[A].SY1;
    ExitStep := True;
  End;
End;

Procedure AccidentCheck(A : LongInt); Forward;

{ ---- etape 6 du cycle : deplacement et execution (chaque pas) ---- }
Procedure DeplacementExecution(A : LongInt);
Var K, P, Tg : LongInt;
Begin
  If Act[A].Used = 0 Then Exit;
  Act[A].Moved := 0;
  If Act[A].Engaged <> 0 Then
  Begin
    { engage dans une conversation : il regarde son interlocuteur }
    Tg := Act[A].Engaged - 1;
    { l'interlocuteur est-il toujours en conversation avec lui ? (il a pu
      partir au travail ou abandonner) ; sinon on le libere }
    If (Tg < 0) Or (Tg >= MAXACT) Or (Act[Tg].Used = 0) Or (Act[Tg].Away <> 0) Or (Act[Tg].NQ = 0) Or
       Not IsSoc(Act[Tg].QK[0]) Or (Act[Tg].QT[0] <> A) Or (Act[Tg].St < 2) Then
      Act[A].Engaged := 0
    Else
    Begin
      FaceTo(A, Act[Tg].X, Act[Tg].Y);
      Exit;
    End;
  End;
  If Not IsViv(A) Then Exit;
  If Act[A].Away <> 0 Then Exit;
  P := Act[A].P;
  If (P >= 0) And (Per[P].Stage = AG_BEBE) Then Exit;
  If Act[A].Anim = AN_FAINT Then
  Begin
    If (MinuteTicked <> 0) Then
    Begin
      Inc(Act[A].T);
      NeedAdd(P, N_ENERGIE, 60);
      If Act[A].T >= 60 Then Begin Act[A].Anim := AN_STAND; Act[A].T := 0; End;
    End;
    Exit;
  End;
  If Act[A].NQ = 0 Then
  Begin
    If PanicT[A] > 0 Then
    Begin
      If ((Act[A].AnimT Div 20) And 1) = 0 Then Act[A].Anim := AN_WAVE Else Act[A].Anim := AN_ANGRY;
      If Act[A].BubT <= 0 Then Bubble(A, 1, IC_FIRE, IC_ANGRY, 60, 0);
      Exit;
    End;
    If Act[A].Anim <> AN_STAND Then Act[A].Anim := AN_STAND;
    Inc(Act[A].Idle);
    Exit;
  End;
  K := Act[A].QK[0];
  { incendie : panique (sauf celui qui eteint le feu) }
  If (PanicT[A] > 0) And (K <> IX_EXTING) Then
  Begin
    If Act[A].St >= 2 Then Act[A].Cancel := 1
    Else
    Begin
      If ((Act[A].AnimT Div 20) And 1) = 0 Then Act[A].Anim := AN_WAVE Else Act[A].Anim := AN_ANGRY;
      If Act[A].BubT <= 0 Then Bubble(A, 1, IC_FIRE, IC_ANGRY, 60, 0);
      Exit;
    End;
  End;
  { sortie en ville : jusqu'a la rue, puis le vehicule ou le metro }
  If (K = IX_GOHOME) And (Act[A].QO[0] < 0) Then
  Begin
    TripStep(A);
    Exit;
  End;
  { travail, ecole : trajet jusqu'au vehicule }
  If ((K = IX_WORK) Or (K = IX_SCHOOL)) And (Act[A].St <> 0) Then
  Begin
    WorkStep(A);
    Exit;
  End;
  Case Act[A].St Of
    0 : PlanStep(A);
    1 :
      Begin
        If Act[A].Cancel <> 0 Then Begin Act[A].St := 4; Act[A].T2 := 0; Exit; End;
        If WalkStep(A) Then Begin Act[A].St := 2; Act[A].T2 := 0; Act[A].Anim := AN_STAND; End
        Else If IsSoc(K) Then
        Begin
          { la cible s'est eloignee : on replanifie }
          Inc(Act[A].T);
          Tg := Act[A].QT[0];
          If (Act[A].T Mod 50 = 0) And (Tg >= 0) And (ATile(Tg) >= 0) Then
            If AbsI(ATile(Tg) Mod LW - Act[A].Goal Mod LW) + AbsI(ATile(Tg) Div LW - Act[A].Goal Div LW) > 2 Then
              Act[A].St := 0;
        End;
      End;
    2 : ApproachStep(A);
    3 :
      Begin
        Act[A].Anim := IxAnim[EffK(A)];
        If (K = IX_COOK) And (Act[A].Ok >= 2) Then
          If Act[A].Z > 0 Then Act[A].Anim := AN_EAT Else Act[A].Anim := AN_EATST;
        If (K = IX_EATPIZ) And (Act[A].Ok >= 1) Then
          If Act[A].Z > 0 Then Act[A].Anim := AN_EAT Else Act[A].Anim := AN_EATST;
        If (K = IX_TV) And (Act[A].Ok = 1) And (Act[A].Z = 0) And (Act[A].UseO >= 0) Then Act[A].Anim := AN_WATCH;
        If (K = IX_TV) And (Act[A].Ok = 0) Then Act[A].Anim := AN_STAND;
        If (K = IX_IDLE) Then Act[A].Anim := AN_STAND;
        If IsSoc(K) And (Act[A].Ok = 0) And (Act[A].T >= 1) Then Act[A].Anim := AN_SAD;
        If (K = IX_SLEEP) And (Act[A].T Mod 8 = 0) And (MinuteTicked <> 0) Then Bubble(A, 2, IC_SLEEP, 0, 40, 1);
        If MinuteTicked <> 0 Then
        Begin
          If IsSoc(K) Then SocialMinute(A) Else UseMinute(A);
          Inc(Act[A].T);
        End;
        If Act[A].Cancel <> 0 Then Begin Act[A].St := 4; Act[A].T2 := 0; Exit; End;
        If MinuteTicked <> 0 Then
        Begin
          { fin : duree atteinte, ou besoin rempli }
          If (Act[A].Dur > 0) And (Act[A].T >= Act[A].Dur) Then
          Begin
            If (K = IX_SLEEP) And (P >= 0) And (Per[P].Need[N_ENERGIE] < 9500) Then
            Else If PartnerWait(A) Then
            Else If (K = IX_TV) And (P >= 0) And (Per[P].Need[N_DIVERT] < 9000) And (Act[A].T < Act[A].Dur * 2) Then
            Else Begin Act[A].St := 4; Act[A].T2 := 0; End;
          End;
          If (P >= 0) And (IxNeed1[EffK(A)] >= 0) And (Act[A].T >= 3) And Not IsSoc(K) Then
            If Per[P].Need[IxNeed1[EffK(A)]] >= 9900 Then
              If (K <> IX_COOK) And (K <> IX_EATPIZ) Or (Act[A].T >= 8) Then Begin Act[A].St := 4; Act[A].T2 := 0; End;
        End;
      End;
    4 :
      If ExitStep(A) Then
      Begin
        If UseDone(A) Then
        Begin
          { etape suivante d'une action enchainee : place d'utilisation conservee }
          If Act[A].St = 4 Then Act[A].St := 0;
        End
        Else Finish(A);
      End;
  End;
End;

{ ---- interactions sociales ---- }

Function VoiceSnd(P : LongInt) : LongInt;
Begin
  If P < 0 Then VoiceSnd := SN_VOICEM
  Else If Per[P].Stage <= AG_ENFANT Then VoiceSnd := SN_VOICEC
  Else If Per[P].Sex = 0 Then VoiceSnd := SN_VOICEF Else VoiceSnd := SN_VOICEM;
End;

Function Negative(K : LongInt) : Boolean;
Begin
  Negative := (K = IX_INSULT) Or (K = IX_ARGUE) Or (K = IX_FIGHT) Or (K = IX_BETRAY);
End;

{ probabilite d'acceptation (0..100) : relation, humeur, charisme,
  gentillesse de la cible }
Function AcceptChance(Pa, Pb, K : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := 45 + RelD[Pb, Pa] Div 2 + (Mood(Pb) - 50) Div 2 + Per[Pa].Skill[SK_CHARISME] * 3 + (Per[Pb].Pers[P_GENTIL] - 5) * 3;
  Case K Of
    IX_GREET : S := 100;
    IX_TALK : S := S + 20 + (Per[Pb].Pers[P_EXTRA] - 5) * 3;
    IX_JOKE : S := S + (Per[Pb].Pers[P_JOUEUR] - 5) * 6;
    IX_COMPL : S := S + 5;
    IX_GIFT : S := S + 25;
    IX_COMFORT : S := S + 10 - Mood(Pb) Div 4;
    IX_KISS : If Not RomOk(Pa, Pb, K) Or (RelD[Pb, Pa] < 55) Or (RelL[Pb, Pa] < 35) Then S := 0 Else S := S + 10;
    IX_FLIRT : If Not RomOk(Pa, Pb, K) Or (RelD[Pb, Pa] < 15) Then S := 0 Else S := S + 5;
    IX_HOLD : If Not RomOk(Pa, Pb, K) Or (RelD[Pb, Pa] < 40) Or (LoveOf(Pa, Pb) < LV_CRUSH) Then S := 0 Else S := S + 15;
    IX_PROPOSE :
      If Not RomOk(Pa, Pb, K) Or (LoveOf(Pa, Pb) <> LV_LOVE) Or (RelL[Pb, Pa] < 55) Or (Per[Pb].Spouse >= 0) Or
         (Per[Pa].Spouse >= 0) Then S := 0
      Else S := S + 10 + (RelL[Pb, Pa] - 55);
    IX_MOVEIN : If (Per[Pb].Fam = Per[Pa].Fam) Or (LoveOf(Pa, Pb) < LV_LOVE) Or (RelD[Pb, Pa] < 45) Then S := 0 Else S := S + 20;
    IX_BREAKUP, IX_DIVORCE, IX_FEED, IX_CHANGE, IX_ROCK, IX_GOODBYE : S := 100;
    IX_TWALK, IX_TTALK, IX_TPOTTY : S := 80 + (Mood(Pb) - 50) Div 2;
  End;
  If Negative(K) Then S := 100;
  AcceptChance := Clamp(S, 0, 100);
End;

Procedure SocialStart(A : LongInt);
Var Tg, K, Pa, Pb, Kt, D : LongInt;
Begin
  K := Act[A].QK[0]; Tg := Act[A].QT[0];
  Pa := Act[A].P; Pb := Act[Tg].P;
  If (Act[Tg].Used = 0) Or (Act[Tg].Away <> 0) Or (Pb < 0) Then Begin Fail(A, IC_SOCIAL); Exit; End;
  D := ISqrt(Sqr(Act[Tg].X - Act[A].X) + Sqr(Act[Tg].Y - Act[A].Y));
  If D > 110 Then
  Begin
    Inc(Act[A].Wait);
    If Act[A].Wait > 4 Then Begin Act[A].Wait := 0; Fail(A, IC_SOCIAL); Exit; End;
    Act[A].St := 0;
    Exit;
  End;
  Act[A].Wait := 0;
  { la cible est-elle disponible ? }
  Kt := -1;
  If Act[Tg].NQ > 0 Then Kt := Act[Tg].QK[0];
  If (Act[Tg].Engaged <> 0) Or (Act[Tg].Anim = AN_FAINT) Or
     (((Kt = IX_SLEEP) Or (Kt = IX_NAP) Or (Kt = IX_TOILET) Or (Kt = IX_SHOWER) Or (Kt = IX_BATH)) And (Act[Tg].St = 3)) Or
     (IsSoc(Kt) And (Act[Tg].St = 3)) Then
  Begin
    Fail(A, IC_SLEEP);
    Exit;
  End;
  If ((K = IX_GIFT) Or (K = IX_PROPOSE)) And (Fam[CurFam].Funds < 50) Then Begin Fail(A, IC_MONEY); Exit; End;
  If K = IX_GIFT Then
  Begin
    Fam[CurFam].Funds := Fam[CurFam].Funds - 50;
    Act[A].Hold := HO_GIFT;
  End;
  If K = IX_PROPOSE Then
  Begin
    { la bague }
    Fam[CurFam].Funds := Fam[CurFam].Funds - MinI(Fam[CurFam].Funds, 250);
    Act[A].Hold := HO_GIFT;
    FloatText(A, '-250 V$ (bague)', C_RED);
  End;
  Act[Tg].Engaged := A + 1;
  If Per[Pb].Stage <> AG_BEBE Then Act[Tg].Anim := AN_STAND;
  FaceTo(A, Act[Tg].X, Act[Tg].Y);
  FaceTo(Tg, Act[A].X, Act[A].Y);
  Meet(Pa, Pb);
  If Rnd(100) < AcceptChance(Pa, Pb, K) Then Act[A].Ok := 1 Else Act[A].Ok := 0;
  Act[A].Dur := IxDur[K];
  If Act[A].Ok = 0 Then Act[A].Dur := 2;
  Act[A].St := 3; Act[A].T := 0;
  Act[A].Partner := Tg;
  PlaySnd(VoiceSnd(Pa));
  Bubble(A, 3, TopicIcon[Rnd(12)], 0, 50, 1);
End;

Procedure SocialMinute(A : LongInt);
Var Tg, K, Pa, Pb : LongInt;
Begin
  K := Act[A].QK[0]; Tg := Act[A].Partner;
  If (Tg < 0) Or (Act[Tg].Used = 0) Then Begin Act[A].Cancel := 1; Exit; End;
  Pa := Act[A].P; Pb := Act[Tg].P;
  If Act[A].Ok = 0 Then
  Begin
    Act[Tg].Anim := AN_ANGRY;
    If Act[A].T = 0 Then Bubble(Tg, 3, IC_ANGRY, 0, 60, 0);
    Exit;
  End;
  If Negative(K) Then
  Begin
    Act[Tg].Anim := AN_ANGRY;
    If K = IX_FIGHT Then Act[Tg].Anim := AN_FIGHT;
    If Act[A].T Mod 2 = 0 Then Bubble(A, 3, IC_ANGRY, IC_SKULL, 40, 0) Else Bubble(Tg, 3, IC_ANGRY, 0, 40, 0);
    PlaySnd(SN_ANGRY);
    Exit;
  End;
  NeedAdd(Pa, N_SOCIAL, IxRate1[K] * 10);
  NeedAdd(Pb, N_SOCIAL, IxRate1[K] * 10);
  If IxNeed2[K] >= 0 Then Begin NeedAdd(Pa, IxNeed2[K], IxRate2[K] * 10); NeedAdd(Pb, IxNeed2[K], IxRate2[K] * 10); End;
  If IxSkill[K] >= 0 Then GainSkill(A, Pa, IxSkill[K], 4);
  { conversation : chacun son tour, bulles a pictogrammes }
  Case K Of
    IX_JOKE : Begin Act[Tg].Anim := AN_LAUGH; Bubble(A, 3, IC_LAUGH, TopicIcon[Rnd(12)], 45, 1); End;
    IX_KISS : Begin Act[Tg].Anim := AN_KISS; Bubble(A, 2, IC_HEART, IC_HEART, 50, 1); End;
    IX_GIFT : Begin Act[Tg].Anim := AN_JOY; Bubble(Tg, 3, IC_GIFT, IC_HEART, 50, 1); Act[A].Hold := HO_NONE; End;
    IX_COMFORT : Begin Act[Tg].Anim := AN_SAD; Bubble(A, 3, IC_HEART, IC_SUN, 45, 1); End;
    IX_FLIRT : Begin Act[Tg].Anim := AN_LAUGH; Bubble(A, 3, IC_HEART, IC_STAR, 45, 1); End;
    IX_HOLD : Begin Act[Tg].Anim := AN_KISS; Act[A].Anim := AN_KISS; Bubble(Tg, 2, IC_HEART, 0, 45, 1); End;
    IX_PROPOSE : Begin Act[Tg].Anim := AN_JOY; Bubble(A, 3, IC_RING, IC_HEART, 50, 1); End;
    IX_MOVEIN : Begin Act[Tg].Anim := AN_TALK; Bubble(A, 3, IC_HOUSE, IC_HEART, 50, 1); End;
    IX_BREAKUP, IX_DIVORCE : Begin Act[Tg].Anim := AN_SAD; Bubble(A, 3, IC_HEART, IC_ANGRY, 50, 0); End;
    IX_FEED : Bubble(Tg, 2, IC_BOTTLE, 0, 45, 1);
    IX_CHANGE : Bubble(Tg, 2, IC_BABY, IC_SPARK, 45, 1);
    IX_ROCK : Bubble(Tg, 2, IC_SLEEP, IC_HEART, 45, 1);
    IX_TWALK, IX_TTALK, IX_TPOTTY : Begin Act[Tg].Anim := AN_JOY; Bubble(A, 3, IC_BABY, IC_STAR, 45, 1); End;
    IX_GOODBYE : Begin Act[Tg].Anim := AN_WAVE; Act[A].Anim := AN_WAVE; End;
  Else
    Begin
      Act[Tg].Anim := AN_TALK;
      If Act[A].T Mod 2 = 0 Then Bubble(A, 3, TopicIcon[Rnd(12)], TopicIcon[Rnd(12)], 45, 1)
      Else Bubble(Tg, 3, TopicIcon[Rnd(12)], 0, 45, 1);
      If Rnd(3) = 0 Then
        If Act[A].T Mod 2 = 0 Then PlaySnd(VoiceSnd(Pa)) Else PlaySnd(VoiceSnd(Pb));
    End;
  End;
  If Per[Pb].Stage = AG_BEBE Then Act[Tg].Anim := AN_LIE;
End;

Procedure RelAdd(Pa, Pb, D : LongInt);
Var Old : LongInt;
Begin
  Old := RelD[Pa, Pb];
  RelD[Pa, Pb] := Clamp(RelD[Pa, Pb] + D, -100, 100);
  { la relation de longue duree suit lentement la relation du jour }
  If RelD[Pa, Pb] > RelL[Pa, Pb] Then RelL[Pa, Pb] := MinI(100, RelL[Pa, Pb] + MaxI(1, D Div 3))
  Else If RelD[Pa, Pb] < RelL[Pa, Pb] Then RelL[Pa, Pb] := MaxI(-100, RelL[Pa, Pb] - MaxI(1, AbsI(D) Div 3));
  If (Old < 50) And (RelD[Pa, Pb] >= 50) And (Per[Pb].Fam <> Per[Pa].Fam) Then
  Begin
    If Not HasMemory(Pa, ME_FRIEND) Then AddMemory(Pa, ME_FRIEND, Pb);
    PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' sont maintenant amis.', C_GREEN);
    AspEvent(Pa, EV_FRIEND, -1);
  End;
  If (Old < 90) And (RelD[Pa, Pb] >= 90) And (RelL[Pa, Pb] >= 70) Then AspEvent(Pa, EV_BESTFR, -1);
  If (Old > -50) And (RelD[Pa, Pb] <= -50) Then
  Begin
    AddMemory(Pa, ME_ENEMY, Pb);
    PostNote(Per[Pa].First + ' consid'#138're ' + Per[Pb].First + ' comme un ennemi.', C_RED);
    AspEvent(Pa, EV_ENEMY, -1);
  End;
End;

{ effets des nouvelles interactions (amour, petits, visite) }
Procedure SocialLove(A, Tg, K : LongInt);
Var Pa, Pb, V : LongInt;
Begin
  Pa := Act[A].P; Pb := Act[Tg].P;
  Case K Of
    IX_TALK : AspEvent(Pa, EV_TALK, -1);
    IX_JOKE : AspEvent(Pa, EV_JOKE, -1);
    IX_GIFT : AspEvent(Pa, EV_GIFT, -1);
    IX_KISS : Begin AspEvent(Pa, EV_KISS, -1); Jealousy(A, Pa, Pb); End;
    IX_FLIRT :
      Begin
        If (LoveOf(Pa, Pb) = LV_NONE) And (RelD[Pa, Pb] >= 25) And (Rnd(3) = 0) Then SetLove(Pa, Pb, LV_CRUSH);
        AspEvent(Pa, EV_FLIRT, -1);
        Jealousy(A, Pa, Pb);
      End;
    IX_HOLD :
      Begin
        If (LoveOf(Pa, Pb) < LV_LOVE) And (RelD[Pa, Pb] >= 55) Then
        Begin
          SetLove(Pa, Pb, LV_LOVE);
          If (Per[Pa].Sex = 0) And (Per[Pb].Sex = 0) Then PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' sont amoureuses.', C_PINK)
          Else PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' sont amoureux.', C_PINK);
          AspEvent(Pa, EV_LOVE, -1); AspEvent(Pb, EV_LOVE, -1);
        End;
        AspEvent(Pa, EV_HOLD, -1);
        Jealousy(A, Pa, Pb);
      End;
    IX_PROPOSE :
      Begin
        SetLove(Pa, Pb, LV_ENGAGED);
        AddMemory(Pa, ME_ENGAGE, Pb); AddMemory(Pb, ME_ENGAGE, Pa);
        PostNote(Per[Pb].First + ' a dit oui ! ' + Per[Pa].First + ' et ' + Per[Pb].First + ' sont fianc'#130's.', C_PINK);
        PlaySnd(SN_CHIME);
        AspEvent(Pa, EV_ENGAGE, -1); AspEvent(Pb, EV_ENGAGE, -1);
        Bubble(Tg, 2, IC_RING, IC_HEART, 120, 1);
      End;
    IX_MOVEIN :
      If Per[Pb].Fam <> Per[Pa].Fam Then
      Begin
        If FamCount(Per[Pa].Fam) >= MAXACT - 4 Then PostNote('La maison est pleine.', C_RED)
        Else
        Begin
          PostNote(Per[Pb].First + ' emm'#130'nage chez ' + Per[Pa].First + ' !', C_PINK);
          MoveInto(Pb, Per[Pa].Fam);
          AspEvent(Pa, EV_MOVEIN, -1); AspEvent(Pb, EV_MOVEIN, -1);
        End;
      End;
    IX_FEED : Begin NeedAdd(Pb, N_FAIM, 6000); AspEvent(Pa, EV_FEED, -1); End;
    IX_CHANGE : Begin NeedAdd(Pb, N_HYGIENE, 7000); Per[Pb].Need[N_VESSIE] := 10000; End;
    IX_ROCK : Begin NeedAdd(Pb, N_SOCIAL, 4000); NeedAdd(Pb, N_CONFORT, 3000); NeedAdd(Pb, N_ENERGIE, 1500); End;
    IX_TWALK, IX_TTALK, IX_TPOTTY :
      Begin
        V := 25 + Per[Pa].Skill[SK_CHARISME] * 2 + Rnd(10);
        If K = IX_TWALK Then
        Begin
          If PX[Pb].Walk < 100 Then
          Begin
            PX[Pb].Walk := MinI(100, PX[Pb].Walk + V);
            If PX[Pb].Walk >= 100 Then Begin PostNote(Per[Pb].First + ' sait maintenant marcher !', C_GREEN); AddMemory(Pb, ME_WALK, 0); End;
          End;
          AspEvent(Pa, EV_TWALK, -1);
          ActSpeed(Tg);
        End
        Else If K = IX_TTALK Then
        Begin
          If PX[Pb].Talk < 100 Then
          Begin
            PX[Pb].Talk := MinI(100, PX[Pb].Talk + V);
            If PX[Pb].Talk >= 100 Then Begin PostNote(Per[Pb].First + ' sait maintenant parler !', C_GREEN); AddMemory(Pb, ME_WALK, 1); End;
          End;
        End
        Else If PX[Pb].Potty < 100 Then
        Begin
          PX[Pb].Potty := MinI(100, PX[Pb].Potty + V);
          If PX[Pb].Potty >= 100 Then Begin PostNote(Per[Pb].First + ' est propre : plus de couches !', C_GREEN); AddMemory(Pb, ME_WALK, 2); End;
        End;
        FloatText(Tg, IStr(MaxI(PX[Pb].Walk, 0)) + '%', C_GREEN);
        If K = IX_TTALK Then FloatText(Tg, IStr(PX[Pb].Talk) + '%', C_GREEN);
        If K = IX_TPOTTY Then FloatText(Tg, IStr(PX[Pb].Potty) + '%', C_GREEN);
      End;
    IX_GOODBYE : If Act[Tg].Kind = AK_VISIT Then VisitLeave(Tg);
  End;
End;

{ rompre, divorcer }
Procedure SocialBreak(A, Tg, K : LongInt);
Var Pa, Pb, F : LongInt;
Begin
  Pa := Act[A].P; Pb := Act[Tg].P;
  RelAdd(Pa, Pb, IxRel[K] Div 2); RelAdd(Pb, Pa, IxRel[K]);
  AddMemory(Pa, ME_BREAK, Pb); AddMemory(Pb, ME_BREAK, Pa);
  Act[Tg].Anim := AN_SAD;
  Bubble(Tg, 1, IC_HEART, IC_CLOUD, 120, 0);
  If K = IX_DIVORCE Then
  Begin
    SetLove(Pa, Pb, LV_EX);
    If Per[Pa].Spouse = Pb Then Per[Pa].Spouse := -1;
    If Per[Pb].Spouse = Pa Then Per[Pb].Spouse := -1;
    AddMemory(Pa, ME_DIVORCE, Pb); AddMemory(Pb, ME_DIVORCE, Pa);
    AspEvent(Pa, EV_DIVORCE, -1); AspEvent(Pb, EV_DIVORCE, -1);
    PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' divorcent. ' + Per[Pb].First + ' quitte la maison.', C_RED);
    { l'ex-conjoint s'en va avec la moitie de l'argent }
    If Per[Pb].Fam = CurFam Then
    Begin
      F := NewFamFor(Pb);
      If F >= 0 Then
      Begin
        Fam[F].Funds := Fam[CurFam].Funds Div 2;
        Fam[CurFam].Funds := Fam[CurFam].Funds - Fam[F].Funds;
        Per[Pb].Fam := F;
        ActorGone(Pb);
      End;
    End;
  End
  Else
  Begin
    SetLove(Pa, Pb, LV_NONE);
    AspEvent(Pa, EV_BREAKUP, -1); AspEvent(Pb, EV_BREAKUP, -1);
    PostNote(Per[Pa].First + ' rompt avec ' + Per[Pb].First + '.', C_RED);
  End;
End;

Procedure SocialEnd(A : LongInt);
Var Tg, K, Pa, Pb, D, W : LongInt;
Begin
  K := Act[A].QK[0]; Tg := Act[A].Partner;
  Act[A].Hold := HO_NONE;
  If (Tg < 0) Or (Tg >= MAXACT) Then Exit;
  Pa := Act[A].P; Pb := Act[Tg].P;
  If Act[Tg].Engaged = A + 1 Then Act[Tg].Engaged := 0;
  Act[Tg].Anim := AN_STAND;
  If (Pb >= 0) And (Pb < MAXP) Then If Per[Pb].Stage = AG_BEBE Then Act[Tg].Anim := AN_LIE;
  If (Pa < 0) Or (Pb < 0) Then Exit;
  If Act[A].Cancel <> 0 Then Exit;
  If Act[A].Ok = 0 Then
  Begin
    If (K = IX_FLIRT) Or (K = IX_HOLD) Or (K = IX_KISS) Or (K = IX_PROPOSE) Or (K = IX_MOVEIN) Or (K = IX_TALK) Then
      AspEvent(Pa, EV_REFUSED, -1);
    If K = IX_PROPOSE Then PostNote(Per[Pb].First + ' a dit non '#133' la demande en mariage de ' + Per[Pa].First + '.', C_RED);
    RelAdd(Pa, Pb, -6); RelAdd(Pb, Pa, -3);
    NeedAdd(Pa, N_SOCIAL, -600);
    Bubble(A, 3, IC_ANGRY, 0, 70, 0);
    FloatText(A, IxName[K] + ' : refus', C_RED);
    Exit;
  End;
  D := IxRel[K];
  If Negative(K) Then
  Begin
    RelAdd(Pa, Pb, D Div 2); RelAdd(Pb, Pa, D);
    NeedAdd(Pb, N_SOCIAL, -1500);
    If K = IX_FIGHT Then
    Begin
      { le plus fort en physique gagne }
      W := Per[Pa].Skill[SK_PHYSIQUE] - Per[Pb].Skill[SK_PHYSIQUE] + Rnd(5) - 2;
      If W >= 0 Then
      Begin
        NeedAdd(Pb, N_HYGIENE, -3000); NeedAdd(Pb, N_CONFORT, -3000);
        Act[A].Anim := AN_JOY; Act[Tg].Anim := AN_SAD;
        FloatText(Tg, 'Vaincu', C_RED);
        AspEvent(Pb, EV_LOSEFIGHT, -1);
      End
      Else
      Begin
        NeedAdd(Pa, N_HYGIENE, -3000); NeedAdd(Pa, N_CONFORT, -3000);
        FloatText(A, 'Vaincu', C_RED);
        AspEvent(Pa, EV_LOSEFIGHT, -1);
      End;
    End;
    Bubble(Tg, 3, IC_ANGRY, IC_SKULL, 80, 0);
    Exit;
  End;
  If (K = IX_BREAKUP) Or (K = IX_DIVORCE) Then Begin SocialBreak(A, Tg, K); Exit; End;
  RelAdd(Pa, Pb, D); RelAdd(Pb, Pa, D);
  SocialLove(A, Tg, K);
  If K = IX_GIFT Then RelAdd(Pb, Pa, 4);
  If K = IX_KISS Then
  Begin
    If LoveOf(Pa, Pb) < LV_LOVE Then Begin SetLove(Pa, Pb, LV_LOVE); AspEvent(Pa, EV_LOVE, -1); AspEvent(Pb, EV_LOVE, -1); End;
    If (RelF[Pa, Pb] And 16) = 0 Then
    Begin
      RelF[Pa, Pb] := RelF[Pa, Pb] Or 16; RelF[Pb, Pa] := RelF[Pb, Pa] Or 16;
      If Not HasMemory(Pa, ME_KISS) Then AddMemory(Pa, ME_KISS, Pb);
      If Not HasMemory(Pb, ME_KISS) Then AddMemory(Pb, ME_KISS, Pa);
      PostNote('Premier baiser pour ' + Per[Pa].First + ' et ' + Per[Pb].First + ' !', C_PINK);
    End;
  End;
  If (K = IX_COMPL) Or (K = IX_JOKE) Then
    If (RelD[Pa, Pb] >= 40) And (LoveOf(Pa, Pb) = LV_NONE) And Not KinClose(Pa, Pb) And (Rnd(8) = 0) And
       (Per[Pa].Stage >= AG_ADO) And (Per[Pb].Stage >= AG_ADO) Then SetLove(Pa, Pb, LV_CRUSH);
  Case K Of
    IX_KISS : Bubble(A, 2, IC_HEART, 0, 70, 1);
    IX_JOKE : Bubble(Tg, 2, IC_LAUGH, 0, 60, 1);
  Else
    Bubble(Tg, 2, IC_SUN, 0, 50, 1);
  End;
End;

{ ---- etats critiques : accident, malaise ---- }
Procedure AccidentCheck(A : LongInt);
Var P, I, K : LongInt;
Begin
  P := Act[A].P;
  If (P < 0) Or (Act[A].Away <> 0) Or (Act[A].Anim = AN_FAINT) Then Exit;
  K := -1;
  If Act[A].NQ > 0 Then K := Act[A].QK[0];
  If (Per[P].Need[N_VESSIE] < 50) And Not ((K = IX_TOILET) And (Act[A].St >= 2)) Then
  Begin
    I := ATile(A);
    If (I >= 0) And (OccT[I] = 0) And (Act[A].Z = 0) Then Dummy := AddObj(OB_PUDDLE, I Mod LW, I Div LW, 0);
    Per[P].Need[N_VESSIE] := 10000;
    NeedAdd(P, N_HYGIENE, -5000);
    NeedAdd(P, N_SOCIAL, -1000);
    Bubble(A, 1, IC_WC, IC_ANGRY, 120, 0);
    PostNote(Per[P].First + ' n''a pas pu se retenir...', C_RED);
    PlaySnd(SN_ANGRY);
    Act[A].Cancel := 1;
  End;
  If (Per[P].Need[N_ENERGIE] < 30) And Not (((K = IX_SLEEP) Or (K = IX_NAP)) And (Act[A].St >= 2)) Then
  Begin
    While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
    Act[A].Z := 0; Act[A].Anim := AN_FAINT; Act[A].T := 0; Act[A].Hold := HO_NONE;
    Per[P].Need[N_ENERGIE] := MaxI(Per[P].Need[N_ENERGIE], 200);
    If Per[P].Sex = 0 Then PostNote(Per[P].First + ' s''est endormie par terre, '#130'puis'#130'e.', C_RED)
    Else PostNote(Per[P].First + ' s''est endormi par terre, '#130'puis'#130'.', C_RED);
    Exit;
  End;
  If Per[P].Need[N_FAIM] < 30 Then
  Begin
    While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
    Act[A].Z := 0; Act[A].Anim := AN_FAINT; Act[A].T := 20; Act[A].Hold := HO_NONE;
    Per[P].Need[N_FAIM] := 1500;
    If Per[P].Sex = 0 Then PostNote(Per[P].First + ' fait un malaise : elle doit manger !', C_RED)
    Else PostNote(Per[P].First + ' fait un malaise : il doit manger !', C_RED);
    Exit;
  End;
  { bulle de pensee quand un besoin devient bas }
  If (Act[A].BubT <= 0) And (Rnd(20) = 0) Then
    For I := 0 To NNEED - 2 Do
      If Per[P].Need[I] < 2500 Then
      Begin
        Bubble(A, 1, NeedIcon[I], 0, 70, 0);
        Break;
      End;
End;

{ ==================================================================== }
{ Partie 13 : travail, ecole, factures, facteur, livraisons              }
{ ==================================================================== }
{ Une heure avant le debut du travail, la voiture de covoiturage (ou le
  bus scolaire) s'arrete dans la rue devant le terrain et klaxonne ; le
  Viveo y va (action "Aller au travail" placee en tete de sa file).
  Pendant le travail il est absent ; ses besoins evoluent selon des
  regles propres. Au retour : salaire, performance (selon l'humeur du
  depart), promotion si les competences et le nombre d'amis de la
  famille le permettent. Si la voiture repart sans lui : absence ; trois
  absences et c'est le renvoi. Tous les trois jours une facture arrive :
  le facteur passe a 10 h et la depose dans la boite aux lettres. Le
  journal (offres d'emploi) arrive chaque matin a 7 h. }

Const
  NVEH = 6;                { places de vehicules dans la rue }
  VK_CAR = 0; VK_BUS = 1; VK_PIZZA = 2;
  { phase 2b : camionnette (services, huissier), pompiers, police, taxi,
    autobus de ville (ligne 7 Centre-ville) }
  VK_VAN = 3; VK_FIRE = 4; VK_POLICE = 5; VK_TAXI = 6; VK_CITY = 7;
  NVEH0 = 3;               { places des parties VIV1 et VIV2 }
  STREETY = 1376;          { milieu de la voie (q) : 21,5 cases }
  CURBY = 1300;            { trottoir }

Var
  VSt, VX, VKind, VFor, VT, VStop, VCol : Array[0..NVEH - 1] Of LongInt;
  LastWork, BusUp : Array[0..MAXACT - 1] Of LongInt;
  CurbX : LongInt;          { case de l'allee qui touche la rue }
  NewsDay, BillDay0, MailDone : LongInt;

{ case de l'allee au bord de la rue (y = 19), pres de la boite aux lettres }
Procedure FindCurb;
Var X, B, Bd, M, K : LongInt;
Begin
  M := 10;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = OB_MAILBOX Then M := Lot[CurLot].Obj[K].X;
  B := -1; Bd := 99;
  For X := 0 To LW - 1 Do
    If Walkable(X, LH - 1) Then
    Begin
      K := AbsI(X - M);
      If Lot[CurLot].Flo[(LH - 1) * LW + X] = FL_PAVE Then K := K - 3;
      If K < Bd Then Begin Bd := K; B := X; End;
    End;
  If B < 0 Then B := M;
  CurbX := B;
End;

Function MinAbs : LongInt;
Begin
  MinAbs := Day * 1440 + Minute;
End;

Function FreeVeh : LongInt;
Var K : LongInt;
Begin
  FreeVeh := -1;
  For K := NVEH - 1 DownTo 0 Do If VSt[K] = 0 Then FreeVeh := K;
End;

Function VehOf(A : LongInt) : LongInt;
Var K : LongInt;
Begin
  VehOf := -1;
  For K := 0 To NVEH - 1 Do If (VSt[K] <> 0) And (VFor[K] = A) Then VehOf := K;
End;

{ fait venir un vehicule pour l'acteur A (St 1 : arrive, 4 : ramene) }
Procedure CallVeh(A, Kd, St : LongInt);
Var V : LongInt;
Begin
  V := FreeVeh;
  If V < 0 Then Exit;
  VSt[V] := St; VKind[V] := Kd; VFor[V] := A; VT[V] := 0;
  VX[V] := -6 * QT;
  VStop[V] := CurbX * QT + QT Div 2 + (V - 1) * 150;
  VCol[V] := Hash(A, Kd, 3) Mod 6;
  If Kd = VK_PIZZA Then VCol[V] := 6;
End;

{ trajet a pied : de la case de l'allee jusqu'a la portiere }
Procedure WorkStep(A : LongInt);
Var V, P, C, G : LongInt;
Begin
  P := Act[A].P;
  V := VehOf(A);
  If (V < 0) Or (VSt[V] > 2) Then
  Begin
    { pas de vehicule (ou il est reparti) }
    Fail(A, IC_CAR);
    Exit;
  End;
  If Act[A].Cancel <> 0 Then Begin Fail(A, 0); Exit; End;
  Case Act[A].St Of
    0 :
      Begin
        Release(A);
        G := (LH - 1) * LW + CurbX;
        If ATile(A) = G Then Act[A].PLen := 0
        Else If Not PathTo(A, G) Then Begin Fail(A, IC_CAR); Exit; End;
        Act[A].St := 1;
      End;
    1 :
      If WalkStep(A) Then
      Begin
        Act[A].NWp := 0; Act[A].IWp := 0;
        AddWp(A, CurbX * QT + QT Div 2, CURBY);
        If V >= 0 Then AddWp(A, VStop[V], CURBY + 20);
        Act[A].St := 5;
      End;
    5 :
      If WpStep(A) Then
      Begin
        { le vehicule arrive encore : il attend sur le trottoir }
        If VSt[V] <> 2 Then Begin Act[A].Anim := AN_STAND; Exit; End;
        { il monte : absent jusqu'a la fin de la journee }
        C := Per[P].Career;
        Act[A].Away := 1; Act[A].Visible := 0;
        Act[A].AwayEnd := Day * 1440 + (CarStart[C] + CarHours[C]) * 60;
        Act[A].AwayKind := C;
        If PtGo[A] <> 0 Then Begin Act[A].AwayEnd := Day * 1440 + 19 * 60; Act[A].AwayKind := 20; End;
        LastWork[A] := Day;
        { humeur du depart : elle compte pour la performance }
        Act[A].Partner := Mood(P);
        VSt[V] := 3;
        PlaySnd(SN_DOOR);
        QPop(A);
        While Act[A].NQ > 0 Do QPop(A);
        Act[A].NWp := 0; Act[A].IWp := 0;
        If PtGo[A] <> 0 Then PostNote(Per[P].First + ' part '#133' son emploi '#133' temps partiel (' + PtTitle(P) + ').', C_TEXT)
        Else If C = CA_ECOLE Then PostNote(Per[P].First + ' part '#133' l'''#130'cole.', C_TEXT)
        Else PostNote(Per[P].First + ' part au travail (' + JobTitle(P) + ').', C_TEXT);
      End;
  End;
End;

Procedure StartWork(A : LongInt);
Begin
  WorkStep(A);
End;

{ fin de la journee de travail : salaire, performance, promotion }
Procedure WorkReturn(A : LongInt);
Var P, C, L, S, M, Fr : LongInt; Promo : Boolean;
Begin
  P := Act[A].P; C := Per[P].Career;
  Act[A].Away := 0; Act[A].Visible := 1;
  Act[A].NQ := 0; Act[A].St := 0;
  M := Act[A].Partner;
  UniTm[A] := 45;
  If Act[A].AwayKind = 20 Then
  Begin
    { emploi a temps partiel de l'ado }
    PtGo[A] := 0;
    S := PtPay[PX[P].PtJob Mod 4];
    Fam[CurFam].Funds := Fam[CurFam].Funds + S; Fam[CurFam].Earned := Fam[CurFam].Earned + S;
    Inc(PX[P].PtDays);
    FloatText(A, '+' + NStr(S) + ' V$', C_MONEY);
    PostNote(Per[P].First + ' rentre de son emploi '#133' temps partiel : +' + VStr(S) + '.', C_TEXT);
    PlaySnd(SN_COIN);
    Exit;
  End;
  If (C < 0) Or (C >= NCAR) Then Exit;
  L := Per[P].Level;
  Inc(Per[P].JobDays);
  If C = CA_ECOLE Then
  Begin
    Per[P].Perf := Clamp(Per[P].Perf + (M - 45) Div 3 + 3, -100, 100);
    Inc(PX[P].SchDays);
    PX[P].Homew := 1;
    PostNote(Per[P].First + ' rentre de l'''#130'cole (devoirs '#133' faire).', C_TEXT);
    If Day Mod 7 = 4 Then Bulletin(P);
    Exit;
  End;
  S := Salary(C, L);
  Fam[CurFam].Funds := Fam[CurFam].Funds + S;
  Fam[CurFam].Earned := Fam[CurFam].Earned + S;
  FloatText(A, '+' + NStr(S) + ' V$', C_MONEY);
  PlaySnd(SN_COIN);
  Per[P].Perf := Clamp(Per[P].Perf + (M - 45) Div 3 + 6, -100, 100);
  { promotion : performance, competences, amis de la famille }
  Promo := False;
  Fr := FamFriends(Per[P].Fam);
  If (Per[P].Perf >= 60) And (L < 9) Then
    If (Per[P].Skill[CarSk1[C]] >= ReqSk1[L]) And (Per[P].Skill[CarSk2[C]] >= ReqSk2[L]) And (Fr >= ReqFr[L]) Then
      Promo := True;
  If Promo Then
  Begin
    Per[P].Level := L + 1; Per[P].Perf := 10;
    Fam[CurFam].Funds := Fam[CurFam].Funds + Salary(C, L + 1);
    PostNote('Promotion ! ' + Per[P].First + ' devient ' + JobTitle(P) + ' (' + VStr(Salary(C, L + 1)) + ' par jour).', C_GREEN);
    If Not HasMemory(P, ME_PROMO) Then AddMemory(P, ME_PROMO, L + 1);
    AspEvent(P, EV_PROMO, -1);
    PlaySnd(SN_PROMO);
    Bubble(A, 2, IC_STAR, IC_MONEY, 120, 1);
  End
  Else If (Per[P].Perf <= -80) And (L > 0) Then
  Begin
    Per[P].Level := L - 1; Per[P].Perf := -20;
    PostNote(Per[P].First + ' est r'#130'trograd'#130 + FemE(P) + ' : ' + JobTitle(P) + '.', C_RED);
    AspEvent(P, EV_DEMOTE, -1);
  End
  Else If (Per[P].Perf <= -90) And (L = 0) Then
  Begin
    PostNote(Per[P].First + ' est renvoy'#130 + FemE(P) + ' : son travail laissait trop '#133' d'#130'sirer.', C_RED);
    AddMemory(P, ME_FIRED, C); AspEvent(P, EV_FIRED, -1);
    Per[P].Career := 255; Per[P].Level := 0; Per[P].Missed := 0;
  End
  Else
  Begin
    PostNote(Per[P].First + ' rentre du travail : +' + VStr(S) + '.', C_TEXT);
    { carte chance (une journee sur huit environ) }
    If (Rnd(8) = 0) And (ChP < 0) Then
    Begin
      ChP := P; ChK := Rnd(NCHANCE); ChA := A;
      If (TestMode <> 0) Or (AutoMode <> 0) Then ChanceResult(Rnd(2))
      Else If PendDlg = 0 Then PendDlg := 4;
    End;
  End;
End;

{ le vehicule est reparti sans le Viveo }
Procedure Missed(A : LongInt);
Var P : LongInt;
Begin
  P := Act[A].P;
  If (P < 0) Or (Per[P].Career >= NCAR) Then Exit;
  Inc(Per[P].Missed);
  Per[P].Perf := Clamp(Per[P].Perf - 20, -100, 100);
  LastWork[A] := Day;
  AspEvent(P, EV_MISSED, -1);
  If Per[P].Career = CA_ECOLE Then
  Begin
    Inc(PX[P].Absent);
    PostNote(Per[P].First + ' a manqu'#130' le bus scolaire !', C_RED);
    Exit;
  End;
  If Per[P].Missed >= 3 Then
  Begin
    PostNote(Per[P].First + ' est renvoy'#130 + FemE(P) + ' pour absences r'#130'p'#130't'#130'es.', C_RED);
    AddMemory(P, ME_FIRED, Per[P].Career);
    AspEvent(P, EV_FIRED, -1);
    Per[P].Career := 255; Per[P].Level := 0; Per[P].Missed := 0;
  End
  Else PostNote(Per[P].First + ' a manqu'#130' le covoiturage (absence ' + IStr(Per[P].Missed) + '/3).', C_RED);
End;

{ chaque minute : horaires de travail }
Procedure WorkMinute;
Var A, P, C, V, St, Bit : LongInt;
Begin
  { en sortie (terrain communautaire) : pas de covoiturage ; on fait le
    point en rentrant a la maison }
  If (CurLot < 0) Or (Lot[CurLot].Kind = LK_COMMU) Then Exit;
  For A := 0 To MAXACT - 1 Do
  Begin
    If (Act[A].Used = 0) Or (Act[A].Kind <> AK_FAM) Then Continue;
    P := Act[A].P;
    If P < 0 Then Continue;
    C := Per[P].Career;
    If (Act[A].Away <> 0) And (Act[A].AwayKind >= 30) Then Continue;   { enleve (soucoupe) }
    If Act[A].Away <> 0 Then
    Begin
      If MinAbs >= Act[A].AwayEnd Then
        If VehOf(A) < 0 Then
        Begin
          If Act[A].AwayKind = CA_ECOLE Then CallVeh(A, VK_BUS, 4) Else CallVeh(A, VK_CAR, 4);
          If VehOf(A) < 0 Then Begin Act[A].X := CurbX * QT + 32; Act[A].Y := CURBY; WorkReturn(A); End;
        End;
      Continue;
    End;
    { emploi a temps partiel de l'ado : 16 h - 19 h en semaine }
    If (Per[P].Stage = AG_ADO) And (PX[P].PtJob <> 0) And (Day Mod 7 < 5) And (PX[P].LastPt <> Day) Then
    Begin
      If (Minute = 15 * 60 + 40) And (VehOf(A) < 0) Then
      Begin
        PX[P].LastPt := Day; PtGo[A] := 1;
        CallVeh(A, VK_CAR, 1);
        PostNote('La voiture de l''emploi de ' + Per[P].First + ' arrive.', C_TEXT);
        PlaySnd(SN_HORN);
        QFront(A, IX_WORK, -1, -1, 1);
        Continue;
      End;
    End;
    If (PtGo[A] <> 0) And (VehOf(A) >= 0) Then
    Begin
      V := VehOf(A);
      If (VSt[V] = 2) And (Minute >= 16 * 60) Then Begin VSt[V] := 3; PtGo[A] := 0; PostNote(Per[P].First + ' a manqu'#130' son emploi.', C_RED); End;
      Continue;
    End;
    If (C >= NCAR) Or (LastWork[A] = Day) Then Continue;
    Bit := 1 Shl (Day Mod 7);
    If (CarDays[C] And Bit) = 0 Then Continue;
    St := WorkStartMin(C);
    If (Minute = WorkCallMin(C)) And (VehOf(A) < 0) Then
    Begin
      If C = CA_ECOLE Then CallVeh(A, VK_BUS, 1) Else CallVeh(A, VK_CAR, 1);
      If C = CA_ECOLE Then PostNote('Le bus scolaire de ' + Per[P].First + ' arrive.', C_TEXT)
      Else PostNote('La voiture de covoiturage de ' + Per[P].First + ' arrive.', C_TEXT);
      PlaySnd(SN_HORN);
      If Act[A].Anim = AN_FAINT Then Act[A].Anim := AN_STAND;
      QFront(A, IX_WORK, -1, -1, 1);
      If C = CA_ECOLE Then Act[A].QK[0] := IX_SCHOOL;
    End;
    V := VehOf(A);
    { l'action a ete perdue (interrompue) : on la remet en tete }
    If (V >= 0) And (VSt[V] <= 2) And (Minute < St) And (Minute Mod 5 = 0) And (Act[A].Anim <> AN_FAINT) Then
      If (Act[A].NQ = 0) Or ((Act[A].QK[0] <> IX_WORK) And (Act[A].QK[0] <> IX_SCHOOL)) Then
      Begin
        QFront(A, IX_WORK, -1, -1, 1);
        If C = CA_ECOLE Then
        Begin
          If Act[A].QK[0] = IX_WORK Then Act[A].QK[0] := IX_SCHOOL Else Act[A].QK[1] := IX_SCHOOL;
        End;
      End;
    If (V >= 0) And (VSt[V] = 2) And (Minute >= St) Then
    Begin
      { il n'est pas venu : le vehicule repart }
      VSt[V] := 3;
      Missed(A);
      PlaySnd(SN_HORN);
    End;
  End;
End;

{ deplacement des vehicules (chaque pas) }
Procedure VehStep;
Var V, A, Sp : LongInt;
Begin
  For V := 0 To NVEH - 1 Do
  Begin
    If VSt[V] = 0 Then Continue;
    A := VFor[V];
    Sp := 14;
    Case VSt[V] Of
      1, 4 :
        Begin
          { approche : ralentit pres de l'arret }
          If VStop[V] - VX[V] < 200 Then Sp := MaxI(3, (VStop[V] - VX[V]) Div 10);
          VX[V] := VX[V] + Sp;
          If VX[V] >= VStop[V] Then
          Begin
            VX[V] := VStop[V];
            If VSt[V] = 1 Then Begin VSt[V] := 2; PlaySnd(SN_HORN); End
            Else
            Begin
              { retour : le Viveo descend et rentre }
              VSt[V] := 5; VT[V] := 0;
              If (A >= 0) And (Act[A].Used <> 0) Then
              Begin
                If VKind[V] = VK_PIZZA Then
                Else
                Begin
                  Act[A].X := VX[V]; Act[A].Y := CURBY + 20;
                  WorkReturn(A);
                  Act[A].NWp := 0; Act[A].IWp := 0;
                  AddWp(A, CurbX * QT + QT Div 2, CURBY);
                  AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
                  PlaySnd(SN_DOOR);
                End;
              End;
            End;
          End;
        End;
      2 :
        Begin
          Inc(VT[V]);
          If VT[V] Mod 400 = 0 Then PlaySnd(SN_HORN);
        End;
      3 :
        Begin
          VX[V] := VX[V] + MinI(16, 2 + VT[V] Div 4);
          Inc(VT[V]);
          If VX[V] > (LW + 8) * QT Then VSt[V] := 0;
        End;
      5 :
        Begin
          Inc(VT[V]);
          If VT[V] > 40 Then Begin VSt[V] := 3; VT[V] := 0; End;
        End;
    End;
  End;
End;

{ personnages non joueurs : facteur et livreur }
Function SpawnNpc(Kd : LongInt) : LongInt;
Var A : LongInt;
Begin
  SpawnNpc := -1;
  For A := 0 To MAXACT - 1 Do
    If Act[A].Used = 0 Then
    Begin
      FillChar(Act[A], SizeOf(TActor), 0);
      Act[A].Used := 1; Act[A].Kind := Kd; Act[A].P := -1; Act[A].Visible := 1;
      Act[A].UseO := -1; Act[A].Speed := 7; Act[A].Partner := -1;
      Act[A].X := -4 * QT; Act[A].Y := CURBY;
      SpawnNpc := A;
      Exit;
    End;
End;

Procedure NpcStep(A : LongInt);
Var K, M : LongInt;
Begin
  If Act[A].Kind >= AK_MAID Then Begin SvcStep(A); Exit; End;
  If WpStep(A) Then
  Begin
    Case Act[A].St Of
      0 :
        Begin
          { arrive a la boite aux lettres (facteur) ou a l'allee (livreur) }
          Act[A].Anim := AN_STAND;
          Inc(Act[A].T);
          If Act[A].T < 30 Then Exit;
          If Act[A].Kind = AK_SOCW Then SocialWorkerTakes(Act[A].Partner)
          Else If Act[A].Kind = AK_MAIL Then
          Begin
            For K := 0 To Lot[CurLot].NObj - 1 Do
              If Lot[CurLot].Obj[K].T = OB_MAILBOX Then Begin Lot[CurLot].Obj[K].Spare := 1; ObjDirty(K); End;
            PlaySnd(SN_MAIL);
            PostNote('Le facteur a d'#130'pos'#130' les factures : ' + VStr(Fam[CurFam].Bills) + '.', C_TEXT);
          End
          Else
          Begin
            M := FreeTopNear(CurbX, LH - 1);
            If M >= 0 Then
            Begin
              K := AddObj(OB_PIZZA, M Mod LW, M Div LW, 0);
              If K >= 0 Then Lot[CurLot].Obj[K].V := 6;
            End;
            PlaySnd(SN_CHIME);
            PostNote('La pizza est livr'#130'e (sur la table) !', C_GREEN);
          End;
          Act[A].St := 1; Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, Act[A].X, CURBY);
          AddWp(A, (LW + 5) * QT, CURBY);
        End;
      1 : Act[A].Used := 0;
    End;
  End;
End;

Procedure SendNpc(Kd : LongInt);
Var A, Mx, My, K : LongInt;
Begin
  A := SpawnNpc(Kd);
  If A < 0 Then Exit;
  Mx := CurbX; My := LH - 1;
  If Kd = AK_MAIL Then
    For K := 0 To Lot[CurLot].NObj - 1 Do
      If Lot[CurLot].Obj[K].T = OB_MAILBOX Then Begin Mx := Lot[CurLot].Obj[K].X; My := Lot[CurLot].Obj[K].Y + 1; End;
  AddWp(A, Mx * QT + QT Div 2, CURBY);
  If My < LH Then AddWp(A, Mx * QT + QT Div 2, My * QT + QT Div 4) Else AddWp(A, Mx * QT + QT Div 2, CURBY - 30);
End;

{ journal du matin, factures, pizza }
Procedure DailyEvents;
Var K, I, X, Y : LongInt;
Begin
  If (CurLot < 0) Or (Lot[CurLot].Kind = LK_COMMU) Then
  Begin
    If (PizzaAt > 0) And (MinAbs >= PizzaAt) Then PizzaAt := 0;
    Exit;
  End;
  If (Minute = 7 * 60) And (NewsDay <> Day) Then
  Begin
    NewsDay := Day;
    For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T = OB_NEWS Then DelObj(K);
    For I := 0 To 8 Do
    Begin
      X := CurbX + (I Mod 3) - 1; Y := LH - 2 - I Div 3;
      If Walkable(X, Y) Then
      Begin
        Dummy := AddObj(OB_NEWS, X, Y, 0);
        Break;
      End;
    End;
  End;
  If (Minute = 10 * 60) And (Fam[CurFam].Bills > 0) And (MailDone <> Day) Then
  Begin
    MailDone := Day;
    SendNpc(AK_MAIL);
  End;
  If (PizzaAt > 0) And (MinAbs >= PizzaAt) Then
  Begin
    PizzaAt := 0;
    SendNpc(AK_DELIV);
  End;
End;

{ minuit : un jour de plus : age, relations, factures }
Procedure NewDay;
Var P, A, B, K : LongInt;
Begin
  Inc(Day);
  { factures tous les trois jours }
  If Day - BillDay0 >= 3 Then
  Begin
    BillDay0 := Day;
    If Fam[CurFam].Lot >= 0 Then Fam[CurFam].Bills := Fam[CurFam].Bills + 30 + LotValue(Fam[CurFam].Lot) * 15 Div 1000;
  End;
  If Fam[CurFam].Bills > 0 Then
  Begin
    Inc(Fam[CurFam].BillDays);
    If Fam[CurFam].BillDays = 6 Then PostNote('Avertissement : des factures restent impay'#130'es depuis 6 jours !', C_RED);
  End;
  { age, anniversaires, grossesse, deuil, pension (Partie 13c) }
  LifeNewDay;
  { la relation du jour tend vers la relation de longue duree }
  For A := 0 To MAXP - 1 Do
    If (Per[A].Used <> 0) And (Per[A].Fam = CurFam) Then
      For B := 0 To MAXP - 1 Do
        If (B <> A) And Knows(A, B) Then
        Begin
          K := RelD[A, B] - RelL[A, B];
          If K > 2 Then RelD[A, B] := RelD[A, B] - 2 Else If K < -2 Then RelD[A, B] := RelD[A, B] + 2;
        End;
  { usure lente : la poubelle se remplit, la salete s'installe }
  If Lot[CurLot].Kind <> LK_COMMU Then
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = OB_TRASH Then
      Lot[CurLot].Obj[K].V := MinI(10, Lot[CurLot].Obj[K].V + 2);
End;

{ ==================================================================== }
{ Partie 13c : cycle de la vie, amour, famille, ecole (phase 2a)       }
{ ==================================================================== }
{ Seule la famille jouee vieillit (option Vieillissement). Le jour ou un
  Viveo atteint la fin de son age, c'est son anniversaire : un gateau
  (mode Achat, divers) permet de "souffler les bougies" (etincelles, tout
  le monde applaudit) ; sans gateau, il change d'age a 20 h. Un gateau
  fait aussi vieillir quelqu'un d'autre a volonte. L'aine vit de 11 a 31
  jours (tire a la naissance) puis s'eteint paisiblement : fondu au noir,
  message, souvenir et deuil des proches, tombe sur le terrain (urne s'il
  n'y a pas de place dehors) ; l'arbre garde le defunt (portrait gris).
  Les causes de deces sont numerotees (DC_*) : la phase 2b y ajoutera les
  autres causes et la Faucheuse.
  Bebe : couche dans un berceau (ajoute s'il n'y en a pas) ; les adultes
  et les ados lui donnent le biberon, le changent et le bercent (ils le
  font seuls s'il pleure). Bambin : apprend a marcher, a parler et le
  pot avec un adulte. Amour : attirance, amoureux, fiance, marie, ancien
  conjoint ; flirter, tenir la main, embrasser, demander en mariage
  (bague), se marier sous l'arche (les invites applaudissent), emmenager
  ensemble (le Viveo d'une autre famille arrive avec son argent), rompre,
  divorcer ; jalousie des temoins. Jamais entre parents proches ni avec
  des enfants ; les ados entre eux : flirter et tenir la main seulement.
  "Essayer d'avoir un bebe" (lit double, nuage de coeurs, carillon si
  c'est reussi) : trois jours de grossesse (ventre arrondi les jours 2 et
  3, faim et fatigue plus fortes) puis naissance a la maison (fondu,
  prenom au hasard, jumeaux rares, fenetre Heredite). Genetique : yeux et
  cheveux a deux alleles (dominance), boucles dominantes, peau melangee,
  visage d'un des parents, traits fins melanges, personnalite moyenne a
  plus ou moins 2 ; jamais les competences ni la carriere. Adoption par
  telephone. Ecole : autobus scolaire jaune a 7 h 30 (retour 15 h),
  devoirs, bulletin le vendredi (A+ a F), bourse si A+, emploi a temps
  partiel de l'ado (16 h - 19 h), travailleur social si un enfant est
  neglige deux jours (avertissement au bout d'un jour). Travail : carte
  chance (deux choix), renvoi, retraite et pension, uniformes. }

Const
  DC_NONE = 0; DC_OLD = 1;           { causes de deces }
  DC_HUNGER = 2; DC_FIRE = 3; DC_DROWN = 4; DC_ELEC = 5; DC_ILL = 6; DC_FRIGHT = 7; DC_SAT = 8;
  AK_SOCW = 4;                       { travailleur social }
  UN_COAT = 32; UN_POLICE = 33; UN_CHEF = 34; UN_ARMY = 35; UN_SUIT = 36; UN_SPORT = 37; UN_DARK = 38;
  NBABY = 16;
  BabyM : Array[0..NBABY - 1] Of String[12] = ('Thomas', 'Hugo', 'Louis', 'Arthur', 'Jules', 'Adam', 'Victor',
    'Rapha'#130'l', 'No'#130, 'Simon', 'F'#130'lix', 'Th'#130'o', 'Liam', 'Elliot', 'Basile', 'Charles');
  BabyF : Array[0..NBABY - 1] Of String[12] = ('Alice', 'Rose', 'Lina', 'Zo'#130, 'In'#130's', 'Clara', 'Jade',
    'Manon', 'Ad'#138'le', 'Margot', 'Lou', 'Nora', 'Romy', 'Elsa', 'Iris', 'Agathe');
  GradeName : Array[0..5] Of String[2] = ('F', 'D', 'C', 'B', 'A', 'A+');
  PtName : Array[0..3] Of String[28] = ('', 'Commis d'''#130'picerie', 'Serveur au casse-cro'#150'te', 'Aide-moniteur au parc');
  PtNameF : Array[0..3] Of String[28] = ('', 'Commis d'''#130'picerie', 'Serveuse au casse-cro'#150'te', 'Aide-monitrice au parc');
  PtPay : Array[0..3] Of LongInt = (0, 40, 45, 50);
  NCHANCE = 6;
  ChTxt : Array[0..NCHANCE - 1] Of String[90] = (
    'Votre patron vous propose un dossier difficile '#133' finir pour demain.',
    'Un client important vous invite '#133' un souper d''affaires ce soir.',
    'Une machine tombe en panne devant tout le monde.',
    'Un coll'#138'gue vous demande de couvrir une erreur qu''il a faite.',
    'On cherche un volontaire pour une formation le samedi.',
    'Un concours interne r'#130'compense la meilleure id'#130'e de la semaine.');
  ChOpt0 : Array[0..NCHANCE - 1] Of String[28] = ('Accepter le dossier', 'Y aller', 'R'#130'parer soi-m'#136'me',
    'Le couvrir', 'Se porter volontaire', 'Proposer une id'#130'e');
  ChOpt1 : Array[0..NCHANCE - 1] Of String[28] = ('Refuser poliment', 'D'#130'cliner', 'Appeler le technicien',
    'Refuser', 'Laisser passer', 'Ne rien proposer');
  ChSk : Array[0..NCHANCE - 1] Of LongInt = (SK_LOGIQUE, SK_CHARISME, SK_MECA, SK_CHARISME, SK_LOGIQUE, SK_CREATIV);
  MemIcon : Array[0..NMEMK - 1] Of LongInt = (IC_STAR, IC_SOCIAL, IC_HEART, IC_RING, IC_BABY, IC_STAR, IC_CAKE,
    IC_CAR, IC_HOUSE, IC_FIRE, IC_RING, IC_GRAVE, IC_CAR, IC_BRAIN, IC_HOUSE, IC_ANGRY, IC_RING, IC_BABY,
    IC_SCHOOL, IC_SUN, IC_HEART, IC_CLOUD, IC_BABY, IC_BABY, IC_SOCIAL, IC_BABY,
    IC_STAR, IC_CLOUD, IC_CLOUD, IC_MAIL, IC_BUS, IC_MONEY);

Var
  PendDlg, PendP, PendQ, PendR : LongInt;      { fenetre a ouvrir des que possible }
  FadeT : LongInt;                              { fondu au noir (pas restants) }
  AgeFx, PtGo, VisLeave, UniTm : Array[0..MAXACT - 1] Of LongInt;
  HerP, HerM, HerF : LongInt;                   { derniere naissance (fenetre Heredite) }
  ChP, ChK, ChA : LongInt;                      { carte chance en attente }
  BulSch, BulAbs, BulHw, BulPerf : LongInt;     { dernier bulletin (fenetre) }

Function IsViv(A : LongInt) : Boolean;
Begin
  IsViv := (Act[A].Used <> 0) And ((Act[A].Kind = AK_FAM) Or (Act[A].Kind = AK_VISIT)) And (Act[A].P >= 0);
End;

Function VisitorCount : LongInt;
Var A, N : LongInt;
Begin
  N := 0;
  For A := 0 To MAXACT - 1 Do If (Act[A].Used <> 0) And (Act[A].Kind = AK_VISIT) Then Inc(N);
  VisitorCount := N;
End;

Function IsBaby(P : LongInt) : Boolean;
Begin
  IsBaby := (P >= 0) And (P < MAXP) And (Per[P].Stage = AG_BEBE);
End;

{ interactions romantiques permises entre A et B (regle 18) }
Function RomOk(A, B, K : LongInt) : Boolean;
Var Sa, Sb : LongInt;
Begin
  RomOk := False;
  If (A < 0) Or (B < 0) Or (A = B) Then Exit;
  If KinClose(A, B) Then Exit;
  Sa := Per[A].Stage; Sb := Per[B].Stage;
  If (Sa < AG_ADO) Or (Sb < AG_ADO) Then Exit;
  If (Sa = AG_ADO) <> (Sb = AG_ADO) Then Exit;
  If (Sa = AG_ADO) And (K <> IX_FLIRT) And (K <> IX_HOLD) And (K <> IX_BREAKUP) Then Exit;
  RomOk := True;
End;

Function LoverOf(P : LongInt) : LongInt;     { conjoint, fiance ou amoureux (le plus engage) }
Var K, B, Lv : LongInt;
Begin
  B := -1; Lv := 0;
  If (Per[P].Spouse >= 0) And (Per[Per[P].Spouse].Alive <> 0) Then Begin LoverOf := Per[P].Spouse; Exit; End;
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (LoveOf(P, K) >= LV_LOVE) And
       (LoveOf(P, K) <= LV_MARRIED) And (LoveOf(P, K) > Lv) Then Begin Lv := LoveOf(P, K); B := K; End;
  LoverOf := B;
End;

{ une case libre au sol : dedans (Inside) ou dehors, loin de la rue }
Function FreeFloorTile(Inside : Boolean; Near : LongInt) : LongInt;
Var K, X, Y, B, Bd, D : LongInt;
Begin
  B := -1; Bd := 999999;
  For K := 0 To LW * LH - 1 Do
  Begin
    X := K Mod LW; Y := K Div LW;
    If (X < 1) Or (Y < 1) Or (X >= LW - 1) Or (Y >= LH - 3) Then Continue;
    If Not Walkable(X, Y) Then Continue;
    If (RoomOf[K] <> 0) <> Inside Then Continue;
    { garder le passage : les quatre voisines doivent rester praticables }
    If Not Walkable(X - 1, Y) Or Not Walkable(X + 1, Y) Or Not Walkable(X, Y - 1) Or Not Walkable(X, Y + 1) Then Continue;
    If Near >= 0 Then D := AbsI(X - Near Mod LW) + AbsI(Y - Near Div LW) Else D := Hash(X, Y, 5) Mod 50;
    If D < Bd Then Begin Bd := D; B := K; End;
  End;
  FreeFloorTile := B;
End;

{ berceau du terrain (on en ajoute un s'il manque) ; libre de preference }
Function EnsureCrib(P : LongInt) : LongInt;
Var K, I, B : LongInt;
Begin
  B := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = OB_CRIB Then
    Begin
      If B < 0 Then B := K;
      If Lot[CurLot].Obj[K].Res = 0 Then Begin B := K; Break; End;
    End;
  If (B >= 0) And (Lot[CurLot].Obj[B].Res = 0) Then Begin EnsureCrib := B; Exit; End;
  I := FreeFloorTile(True, -1);
  If I >= 0 Then
  Begin
    B := AddObj(OB_CRIB, I Mod LW, I Div LW, 0);
    If (B >= 0) And (TestMode = 0) Then PostNote('Un berceau a '#130't'#130' install'#130' pour ' + Per[P].First + '.', C_TEXT);
  End;
  EnsureCrib := B;
End;

{ le bebe est couche dans son berceau }
Procedure PutInCrib(A : LongInt);
Var O, X, Y, Z, D : LongInt;
Begin
  If (A < 0) Or (Act[A].P < 0) Then Exit;
  While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
  O := EnsureCrib(Act[A].P);
  If O < 0 Then Begin Act[A].Anim := AN_LIE; Exit; End;
  If Not Reserve(O, A) Then Begin Act[A].Anim := AN_LIE; Exit; End;
  SpotW(O, 0, X, Y, Z, D);
  Act[A].X := X; Act[A].Y := Y; Act[A].Z := Z; Act[A].Dir := D;
  Act[A].Anim := AN_LIE; Act[A].Speed := 0;
End;

Procedure ActSpeed(A : LongInt);
Var P : LongInt;
Begin
  P := Act[A].P;
  If P < 0 Then Exit;
  Case Per[P].Stage Of
    AG_BEBE : Act[A].Speed := 0;
    AG_BAMBIN : If PX[P].Walk >= 100 Then Act[A].Speed := 5 Else Act[A].Speed := 3;
    AG_ENFANT : Act[A].Speed := 7;
    AG_AINE : Act[A].Speed := 6;
  Else
    Act[A].Speed := 8;
  End;
End;

{ ---- uniformes (depart et retour du travail) ---- }
Function UniOf(C : LongInt) : LongInt;
Begin
  Case C Of
    CA_MEDECINE, CA_SCIENCES : UniOf := UN_COAT;
    CA_ORDRE : UniOf := UN_POLICE;
    CA_CUISINE : UniOf := UN_CHEF;
    CA_MILITAIRE : UniOf := UN_ARMY;
    CA_AFFAIRES, CA_POLITIQUE : UniOf := UN_SUIT;
    CA_SPORT : UniOf := UN_SPORT;
    CA_CRIME : UniOf := UN_DARK;
  Else
    UniOf := -1;
  End;
End;

{ ---- genetique ---- }
Function NearSignOf(P : LongInt) : LongInt;
Var S, K, D, B, Bd : LongInt;
Begin
  B := 0; Bd := 999999;
  For S := 0 To NSIGN - 1 Do
  Begin
    D := 0;
    For K := 0 To NPERS - 1 Do D := D + Sqr(Per[P].Pers[K] - SignPers[S, K]);
    If D < Bd Then Begin Bd := D; B := S; End;
  End;
  NearSignOf := B;
End;

{ un enfant de Mo et Fa (l'un des deux peut manquer : -1) }
Function MakeChild(Mo, Fa, St : LongInt) : LongInt;
Var P, Sx, K, A1, A2, H1, H2, C1, C2, Sk, Hs, Pa, Pb, V : LongInt; Nm, La : String;
Begin
  MakeChild := -1;
  Sx := Rnd(2);
  If Sx = 0 Then Nm := BabyF[Rnd(NBABY)] Else Nm := BabyM[Rnd(NBABY)];
  La := 'Viv'#130'o';
  If (Fa >= 0) And (Per[Fa].Used <> 0) Then La := Per[Fa].Last Else If (Mo >= 0) And (Per[Mo].Used <> 0) Then La := Per[Mo].Last;
  Pa := Mo; Pb := Fa;
  If Pa < 0 Then Pa := Pb;
  If Pb < 0 Then Pb := Pa;
  If Pa < 0 Then Exit;
  { un allele de chaque parent }
  If Rnd(2) = 0 Then A1 := PX[Pa].EyeA Else A1 := PX[Pa].EyeB;
  If Rnd(2) = 0 Then A2 := PX[Pb].EyeA Else A2 := PX[Pb].EyeB;
  If Rnd(2) = 0 Then H1 := PX[Pa].HairA Else H1 := PX[Pa].HairB;
  If Rnd(2) = 0 Then H2 := PX[Pb].HairA Else H2 := PX[Pb].HairB;
  If Rnd(2) = 0 Then C1 := PX[Pa].CurlA Else C1 := PX[Pa].CurlB;
  If Rnd(2) = 0 Then C2 := PX[Pb].CurlA Else C2 := PX[Pb].CurlB;
  { peau : melange des deux }
  Sk := (Per[Pa].Skin + Per[Pb].Skin + Rnd(2)) Div 2;
  { coiffure de depart : celle du parent du meme sexe, boucles selon les genes }
  If Per[Pa].Sex = Sx Then Hs := Per[Pa].HairS Else Hs := Per[Pb].HairS;
  If (C1 Or C2) <> 0 Then Begin If Not IsCurlyStyle(Hs) Then Hs := 4; End
  Else If IsCurlyStyle(Hs) Then Begin If Sx = 0 Then Hs := 1 Else Hs := 0; End;
  P := NewPerson(Nm, La, Sx, St, Sk, HairOfAlleles(H1, H2), Hs, EyeOfAlleles(A1, A2), Rnd(NCLOTH), 0, Rnd(NCLOTH), 0,
    0, Rnd(NASP));
  If P < 0 Then Exit;
  Per[P].Mother := Mo; Per[P].Father := Fa;
  If Rnd(2) = 0 Then Per[P].Face := Per[Pa].Face Else Per[P].Face := Per[Pb].Face;
  Per[P].Feat := (Per[Pa].Feat And $07) Or (Per[Pb].Feat And $18) Or (Rnd(8) Shl 5);
  If Rnd(2) = 0 Then Per[P].Feat := (Per[Pb].Feat And $07) Or (Per[Pa].Feat And $18) Or (Per[Pa].Feat And $E0);
  Per[P].GEye := Per[P].Eyes * 9; Per[P].GHair := Per[P].Hair * 9; Per[P].GSkin := Sk * 9; Per[P].GFace := Per[P].Face * 9;
  For K := 0 To NPERS - 1 Do
  Begin
    V := (Per[Pa].Pers[K] + Per[Pb].Pers[K] + 1) Div 2 + Rnd(5) - 2;
    Per[P].Pers[K] := Clamp(V, 0, 10);
  End;
  Per[P].Sign := NearSignOf(P);
  For K := 0 To NSKILL - 1 Do Begin Per[P].Skill[K] := 0; Per[P].SkXp[K] := 0; End;
  Per[P].AgeD := 1;
  PX[P].EyeA := A1; PX[P].EyeB := A2; PX[P].HairA := H1; PX[P].HairB := H2; PX[P].CurlA := C1; PX[P].CurlB := C2;
  PX[P].Born := Day;
  If St <= AG_BAMBIN Then Begin PX[P].Walk := 0; PX[P].Talk := 0; PX[P].Potty := 0; End;
  If St >= AG_ENFANT Then Per[P].Career := CA_ECOLE;
  For K := 0 To NNEED - 1 Do Per[P].Need[K] := 8000;
  MakeChild := P;
End;

{ ---- acteurs qui arrivent en cours de partie ---- }
Function ActorFor(P, Kd : LongInt) : LongInt;
Var A, I : LongInt;
Begin
  ActorFor := -1;
  For A := 0 To MAXACT - 4 Do
    If Act[A].Used = 0 Then
    Begin
      FillChar(Act[A], SizeOf(TActor), 0);
      Act[A].Used := 1; Act[A].Kind := Kd; Act[A].P := P; Act[A].Visible := 1;
      Act[A].UseO := -1; Act[A].Partner := -1;
      ActSpeed(A);
      I := FreeFloorTile(True, -1);
      If I < 0 Then I := (LH - 1) * LW + CurbX;
      TileC(I, Act[A].X, Act[A].Y);
      LastWork[A] := -1; AgeFx[A] := 0; PtGo[A] := 0; VisLeave[A] := 0; UniTm[A] := 0;
      ActorFor := A;
      Exit;
    End;
End;

{ fait entrer P dans la famille F (emmenager, mariage, adoption) ; son
  argent suit s'il quitte sa propre famille }
Procedure MoveInto(P, F : LongInt);
Var Old, A, M : LongInt;
Begin
  Old := Per[P].Fam;
  If (Old = F) Or (F < 0) Then Exit;
  If (Old >= 0) And (Fam[Old].Used <> 0) Then
  Begin
    If FamCount(Old) <= 1 Then
    Begin
      M := Fam[Old].Funds;
      Fam[Old].Funds := 0;
      If Fam[Old].Lot >= 0 Then Begin Lot[Fam[Old].Lot].Fam := -1; Fam[Old].Lot := -1; End;
      Fam[Old].Used := 0;
    End
    Else
    Begin
      M := Fam[Old].Funds Div 2;
      Fam[Old].Funds := Fam[Old].Funds - M;
    End;
    Fam[F].Funds := Fam[F].Funds + M;
    If (M > 0) And (F = CurFam) Then PostNote(Per[P].First + ' apporte ' + VStr(M) + ' '#133' la famille.', C_MONEY);
  End;
  Per[P].Fam := F;
  If F = CurFam Then
  Begin
    A := ActOf(P);
    If A >= 0 Then Begin Act[A].Kind := AK_FAM; VisLeave[A] := 0; End
    Else Begin A := ActorFor(P, AK_FAM); If (A >= 0) And IsBaby(P) Then PutInCrib(A); End;
  End;
  AddMemory(P, ME_MOVE, F);
  BgFull := True;
End;

{ la famille qui recoit un Viveo qui s'en va (divorce) : sans maison }
Function NewFamFor(P : LongInt) : LongInt;
Var F : LongInt;
Begin
  NewFamFor := -1;
  For F := 0 To MAXFAM - 1 Do
    If Fam[F].Used = 0 Then
    Begin
      FillChar(Fam[F], SizeOf(TFam), 0);
      Fam[F].Used := 1; Fam[F].Lot := -1; Fam[F].Name := Copy(Per[P].Last, 1, 23);
      NewFamFor := F;
      Exit;
    End;
End;

{ un Viveo quitte le terrain (divorce, travailleur social, visite finie) }
Procedure ActorGone(P : LongInt);
Var A : LongInt;
Begin
  A := ActOf(P);
  If A < 0 Then Exit;
  While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
  Release(A);
  Act[A].Used := 0;
  If SelA = A Then
  Begin
    SelA := 0;
    While (SelA < MAXACT - 1) And ((Act[SelA].Used = 0) Or (Act[SelA].Kind <> AK_FAM)) Do Inc(SelA);
  End;
End;

{ le visiteur s'en va : jusqu'a la rue puis hors de l'ecran }
Procedure VisitLeave(A : LongInt);
Begin
  If (A < 0) Or (Act[A].Kind <> AK_VISIT) Then Exit;
  While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
  Dummy := LongInt(QPush(A, IX_GOTO, -1, (LH - 1) * LW + CurbX, 1));
  VisLeave[A] := 1;
  If Act[A].P >= 0 Then
    If Per[Act[A].P].Sex = 0 Then PostNote(Per[Act[A].P].First + ' rentre chez elle.', C_TEXT)
    Else PostNote(Per[Act[A].P].First + ' rentre chez lui.', C_TEXT);
End;

{ invite (telephone) : un ami ou l'etre aime d'une autre famille arrive }
Function InviteGuest(P : LongInt) : LongInt;
Var K, B, Bs, S, A : LongInt;
Begin
  InviteGuest := -1;
  B := -1; Bs := -999;
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam <> CurFam) And (Per[K].Stage >= AG_ENFANT) And
       (ActOf(K) < 0) And Knows(P, K) Then
    Begin
      S := RelD[P, K] + LoveOf(P, K) * 30 + Rnd(20);
      If (Per[P].Stage <= AG_ADO) <> (Per[K].Stage <= AG_ADO) Then S := S - 80;
      If S > Bs Then Begin Bs := S; B := K; End;
    End;
  If B < 0 Then
    For K := 0 To MAXP - 1 Do
      If (B < 0) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam <> CurFam) And (ActOf(K) < 0) And
         (Per[K].Stage >= AG_ADO) Then B := K;
  If B < 0 Then Exit;
  A := ActorFor(B, AK_VISIT);
  If A < 0 Then Exit;
  Act[A].X := CurbX * QT + QT Div 2; Act[A].Y := (LH - 1) * QT + QT Div 2;
  Act[A].AwayEnd := MinAbs + 300;
  Act[A].Idle := 20;
  Meet(P, B);
  PostNote(Per[B].First + ' ' + Per[B].Last + ' arrive en visite.', C_TEXT);
  PlaySnd(SN_DOOR);
  AspEvent(P, EV_INVITE, -1);
  InviteGuest := A;
End;

{ ---- amour : jalousie des temoins ---- }
Procedure Jealousy(A, Pa, Pb : LongInt);
Var C, Pc : LongInt;
Begin
  For C := 0 To MAXACT - 1 Do
  Begin
    If (C = A) Or Not IsViv(C) Or (Act[C].Away <> 0) Then Continue;
    Pc := Act[C].P;
    If (Pc = Pb) Or (Pc = Pa) Then Continue;
    If (LoveOf(Pc, Pa) < LV_LOVE) Or (LoveOf(Pc, Pa) > LV_MARRIED) Then Continue;
    If AbsI(Act[C].X - Act[A].X) + AbsI(Act[C].Y - Act[A].Y) > 8 * QT Then Continue;
    RelAdd(Pc, Pa, -20); RelAdd(Pc, Pb, -15);
    Act[C].Anim := AN_ANGRY;
    Bubble(C, 1, IC_HEART, IC_ANGRY, 120, 0);
    If Per[Pc].Sex = 0 Then PostNote(Per[Pc].First + ' est jalouse : ' + Per[Pa].First + ' et ' + Per[Pb].First + ' !', C_RED)
    Else PostNote(Per[Pc].First + ' est jaloux : ' + Per[Pa].First + ' et ' + Per[Pb].First + ' !', C_RED);
    AspEvent(Pc, EV_JEALOUS, -1);
  End;
End;

Procedure Wedding(Pa, Pb : LongInt);
Var K, F : LongInt;
Begin
  SetLove(Pa, Pb, LV_MARRIED);
  Per[Pa].Spouse := Pb; Per[Pb].Spouse := Pa;
  AddMemory(Pa, ME_WED, Pb); AddMemory(Pb, ME_WED, Pa);
  F := Per[Pa].Fam;
  If (F = CurFam) And (Per[Pb].Fam <> F) Then MoveInto(Pb, F)
  Else If (Per[Pb].Fam = CurFam) And (Per[Pa].Fam <> CurFam) Then MoveInto(Pa, CurFam);
  PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' se sont mari'#130's ! F'#130'licitations !', C_PINK);
  PlaySnd(SN_CHIME);
  AspEvent(Pa, EV_WED, -1); AspEvent(Pb, EV_WED, -1);
  { les invites applaudissent }
  For K := 0 To MAXACT - 1 Do
    If IsViv(K) And (Act[K].Away = 0) And (Act[K].P <> Pa) And (Act[K].P <> Pb) Then
    Begin
      Act[K].Anim := AN_JOY; Act[K].AnimT := 0;
      Bubble(K, 2, IC_RING, IC_HEART, 120, 1);
      RelAdd(Act[K].P, Pa, 3); RelAdd(Act[K].P, Pb, 3);
    End;
End;

{ ---- grossesse, naissance, adoption ---- }
Procedure BabyArrives(P : LongInt; Adopted : Boolean);
Var A : LongInt;
Begin
  Per[P].Fam := CurFam;
  A := ActorFor(P, AK_FAM);
  If A >= 0 Then
  Begin
    If Per[P].Stage = AG_BEBE Then PutInCrib(A);
    AgeFx[A] := 60;
  End;
  If Adopted Then PX[P].Adopt := 1;
  RefreshAsp(P, True);
  BgFull := True;
End;

Procedure GiveBirth(Mo : LongInt);
Var Fa, B, B2, K, G : LongInt; S : String;
Begin
  Fa := PX[Mo].PregBy;
  If (Fa >= 0) And (Per[Fa].Used = 0) Then Fa := -1;
  PX[Mo].Preg := 0; PX[Mo].PregD := 0; PX[Mo].PregBy := -1;
  FadeT := 40;
  B := MakeChild(Mo, Fa, AG_BEBE);
  If B < 0 Then Begin PostNote('Le quartier est complet : la naissance n''a pas pu avoir lieu.', C_RED); Exit; End;
  BabyArrives(B, False);
  B2 := -1;
  If (Rnd(100) < 6) And (FamCount(CurFam) < MAXACT - 4) Then
  Begin
    B2 := MakeChild(Mo, Fa, AG_BEBE);
    If B2 >= 0 Then Begin BabyArrives(B2, False); PX[B].Twin := 1; PX[B2].Twin := 1; End;
  End;
  If Per[B].Sex = 0 Then S := 'C''est une fille ! Bienvenue '#133' ' + Per[B].First
  Else S := 'C''est un gar'#135'on ! Bienvenue '#133' ' + Per[B].First;
  If B2 >= 0 Then S := 'Des jumeaux ! Bienvenue '#133' ' + Per[B].First + ' et ' + Per[B2].First;
  PostNote(S + ' ' + Per[B].Last + '.', C_PINK);
  PlaySnd(SN_CHIME);
  AddMemory(Mo, ME_BIRTH, B); AspEvent(Mo, EV_BABY, -1);
  If Fa >= 0 Then Begin AddMemory(Fa, ME_BIRTH, B); AspEvent(Fa, EV_BABY, -1); End;
  { grands-parents }
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (IsParentOf(K, Mo) Or ((Fa >= 0) And IsParentOf(K, Fa))) Then
    Begin
      AddMemory(K, ME_GRAND, B); AspEvent(K, EV_GRANDKID, -1);
    End;
  HerP := B; HerM := Mo; HerF := Fa;
  If (TestMode = 0) And (AutoMode = 0) Then Begin PendDlg := 1; PendP := B; End;
  G := ActOf(Mo);
  If G >= 0 Then Begin While Act[G].NQ > 0 Do Begin Release(G); QPop(G); End; Act[G].Anim := AN_JOY; Act[G].Z := 0; End;
End;

Procedure Adopt(St : LongInt);
Var P, Pa, Pb, K, A : LongInt;
Begin
  If FamCount(CurFam) >= MAXACT - 4 Then Begin PostNote('La maison est pleine : adoption impossible.', C_RED); Exit; End;
  { parents adoptifs : un adulte de la famille (et son conjoint) }
  Pa := -1;
  For K := 0 To MAXP - 1 Do
    If (Pa < 0) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam = CurFam) And (Per[K].Stage >= AG_ADULTE) Then Pa := K;
  If Pa < 0 Then Exit;
  Pb := Per[Pa].Spouse;
  P := NewPerson('', '', Rnd(2), St, Rnd(NSKIN), Rnd(4), 0, Rnd(NEYES), Rnd(NCLOTH), 0, Rnd(NCLOTH), 0, Rnd(NSIGN), Rnd(NASP));
  If P < 0 Then Exit;
  If Per[P].Sex = 0 Then Per[P].First := BabyF[Rnd(NBABY)] Else Per[P].First := BabyM[Rnd(NBABY)];
  If Per[P].Sex = 0 Then Per[P].HairS := 1 Else Per[P].HairS := 0;
  Per[P].Last := Per[Pa].Last;
  If Per[Pa].Sex = 0 Then Begin Per[P].Mother := Pa; Per[P].Father := Pb; End
  Else Begin Per[P].Father := Pa; Per[P].Mother := Pb; End;
  If (Pb >= 0) And (Per[Pb].Sex = Per[Pa].Sex) Then Begin Per[P].Mother := Pa; Per[P].Father := Pb; End;
  Per[P].AgeD := 1;
  If St <= AG_BAMBIN Then Begin PX[P].Walk := 0; PX[P].Talk := 0; PX[P].Potty := 0; End;
  If St = AG_BAMBIN Then PX[P].Walk := 100;
  If St >= AG_ENFANT Then Per[P].Career := CA_ECOLE;
  PX[P].Born := Day;
  BabyArrives(P, True);
  A := ActOf(P);
  If (A >= 0) And (St > AG_BEBE) Then Begin Act[A].X := CurbX * QT + QT Div 2; Act[A].Y := (LH - 1) * QT + QT Div 2; End;
  AddMemory(Pa, ME_ADOPT, P); AspEvent(Pa, EV_ADOPT, -1);
  If Pb >= 0 Then Begin AddMemory(Pb, ME_ADOPT, P); AspEvent(Pb, EV_ADOPT, -1); End;
  PostNote('Le service d''adoption confie ' + Per[P].First + ' (' + AgeOf(P) + ') '#133' la famille ' + Fam[CurFam].Name + '.', C_PINK);
  PlaySnd(SN_CHIME);
End;

{ essai reussi ? (A : l'acteur qui a lance l'action) }
Procedure TryBabyDone(A : LongInt);
Var Pa, Pb, B, Mo, Fa : LongInt;
Begin
  Pa := Act[A].P;
  B := Act[A].Partner;
  If (B < 0) Or (B >= MAXACT) Or Not IsViv(B) Then Exit;
  Pb := Act[B].P;
  RelAdd(Pa, Pb, 6); RelAdd(Pb, Pa, 6);
  NeedAdd(Pa, N_DIVERT, 3000); NeedAdd(Pb, N_DIVERT, 3000);
  NeedAdd(Pa, N_SOCIAL, 3000); NeedAdd(Pb, N_SOCIAL, 3000);
  If Per[Pa].Sex = Per[Pb].Sex Then
  Begin
    PostNote(Per[Pa].First + ' et ' + Per[Pb].First + ' : pour agrandir la famille, pensez '#133' l''adoption (t'#130'l'#130'phone).', C_TEXT);
    Exit;
  End;
  If Per[Pa].Sex = 0 Then Begin Mo := Pa; Fa := Pb; End Else Begin Mo := Pb; Fa := Pa; End;
  If (Per[Mo].Stage <> AG_ADULTE) Or (Per[Fa].Stage < AG_ADULTE) Or (PX[Mo].Preg <> 0) Or (Per[Mo].Fam <> CurFam) Or
     (FamCount(CurFam) >= MAXACT - 4) Then Exit;
  If Rnd(100) < 55 Then
  Begin
    PX[Mo].Preg := 1; PX[Mo].PregD := 0; PX[Mo].PregBy := Fa;
    PlaySnd(SN_CHIME);
    PostNote('Carillon ! ' + Per[Mo].First + ' attend un b'#130'b'#130'.', C_PINK);
    Bubble(A, 2, IC_BABY, IC_HEART, 150, 1);
  End;
End;

{ ---- anniversaire ---- }
Procedure AgeUp(P : LongInt; Cake : Boolean);
Var A, K, Pn : LongInt;
Begin
  If (Per[P].Stage >= AG_AINE) Or (Per[P].Alive = 0) Then Exit;
  Per[P].Stage := Per[P].Stage + 1; Per[P].AgeD := 1;
  PX[P].BDay := 0;
  AddMemory(P, ME_BDAY, Per[P].Stage);
  PostNote('Joyeux anniversaire ! ' + Per[P].First + ' devient ' + AgeOf(P) + '.', C_GREEN);
  PlaySnd(SN_HAPPY);
  Case Per[P].Stage Of
    AG_BAMBIN : Begin PX[P].Walk := MinI(PX[P].Walk, 99); End;
    AG_ENFANT :
      Begin
        PX[P].Walk := 100; PX[P].Talk := 100; PX[P].Potty := 100;
        Per[P].Career := CA_ECOLE; Per[P].Level := 0; Per[P].Grade := 2; Per[P].Perf := 0;
      End;
    AG_ADO : Per[P].Level := 3;
    AG_ADULTE :
      Begin
        If Per[P].Career = CA_ECOLE Then Per[P].Career := 255;
        PX[P].PtJob := 0;
      End;
    AG_AINE :
      If Per[P].Career < NCAR Then
      Begin
        Pn := Salary(Per[P].Career, Per[P].Level) Div 2;
        PX[P].Pension := MinI(30000, Pn);
        PostNote(Per[P].First + ' prend sa retraite : pension de ' + VStr(Pn) + ' par jour.', C_TEXT);
        AddMemory(P, ME_RETIRE, Per[P].Career);
        Per[P].Career := 255;
      End;
  End;
  RefreshAsp(P, True);
  AspEvent(P, EV_BDAY, -1);
  For K := 0 To MAXP - 1 Do
    If IsParentOf(K, P) And (Per[K].Alive <> 0) Then AspEvent(K, EV_KIDBDAY, -1);
  A := ActOf(P);
  If A >= 0 Then
  Begin
    AgeFx[A] := 80;
    ActSpeed(A);
    If Per[P].Stage = AG_BAMBIN Then
    Begin
      { il quitte le berceau }
      Release(A); Act[A].Z := 0;
      K := FreeFloorTile(True, ATile(A));
      If K >= 0 Then TileC(K, Act[A].X, Act[A].Y);
    End;
    Act[A].Anim := AN_JOY; Act[A].AnimT := 0;
    Bubble(A, 2, IC_CAKE, IC_STAR, 120, 1);
    If Cake Then
      For K := 0 To MAXACT - 1 Do
        If IsViv(K) And (K <> A) And (Act[K].Away = 0) And (Act[K].Engaged = 0) And (Act[K].NQ = 0) Then
        Begin
          Act[K].Anim := AN_JOY; Act[K].AnimT := 0; FaceTo(K, Act[A].X, Act[A].Y);
          Bubble(K, 3, IC_CAKE, 0, 80, 1);
        End;
  End;
  BgFull := True;
End;

{ ---- deces (vieillesse ; autres causes en phase 2b) ---- }
Procedure KillViveo(P, Cause : LongInt);
Var K, I, O, S, A : LongInt; Out : Boolean;
Begin
  If (P < 0) Or (Per[P].Alive = 0) Then Exit;
  A := ActOf(P);
  Per[P].Alive := 0;
  PX[P].Died := Day; PX[P].Cause := Cause;
  FadeT := 50;
  S := Per[P].Spouse;
  If (S >= 0) And (Per[S].Spouse = P) Then Per[S].Spouse := -1;   { le defunt garde le lien (arbre) }
  { message sobre, selon la cause (version tout public : jamais de corps) }
  Case Cause Of
    DC_HUNGER : PostNote(PName(P) + ' est mort' + FemE(P) + ' de faim : il fallait manger.', C_TEXT);
    DC_FIRE : PostNote(PName(P) + ' n''a pas surv'#130'cu '#133' l''incendie.', C_TEXT);
    DC_DROWN : PostNote(PName(P) + ' s''est noy'#130 + FemE(P) + ' : la piscine n''avait pas d'''#130'chelle.', C_TEXT);
    DC_ELEC : PostNote(PName(P) + ' a '#130't'#130' '#130'lectrocut'#130 + FemE(P) + ' en r'#130'parant un appareil.', C_TEXT);
    DC_ILL : PostNote(PName(P) + ' a succomb'#130' '#133' une maladie qui n''a pas '#130't'#130' soign'#130'e.', C_TEXT);
    DC_FRIGHT : PostNote(PName(P) + ' est mort' + FemE(P) + ' de peur devant un fant'#147'me.', C_TEXT);
    DC_SAT : PostNote(PName(P) + ' a re'#135'u un morceau de satellite. Quelle malchance !', C_TEXT);
  Else
    If Per[P].Sex = 0 Then PostNote(Per[P].First + ' ' + Per[P].Last + ' s''est '#130'teinte paisiblement, '#133' un grand '#131'ge.', C_TEXT)
    Else PostNote(Per[P].First + ' ' + Per[P].Last + ' s''est '#130'teint paisiblement, '#133' un grand '#131'ge.', C_TEXT);
  End;
  { le fantome reviendra peut-etre la nuit (toujours apres un accident) }
  If (Cause <> DC_OLD) Or (Hash(P, Day, 9) Mod 3 = 0) Then Per[P].Ghost := 1 Else Per[P].Ghost := 0;
  { la Faucheuse passe, a l'endroit du deces }
  If A >= 0 Then
  Begin
    I := SpawnNpc(AK_REAPER);
    If I >= 0 Then
    Begin
      Act[I].X := Act[A].X; Act[I].Y := Act[A].Y + 24; Act[I].Speed := 4; Act[I].St := 40; Act[I].T := 0;
      Act[I].Dir := 256;
      ALv[I] := ALv[A];
    End;
  End;
  { souvenirs et deuil des proches }
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (Per[K].Alive <> 0) Then
      If KinClose(K, P) Or (S = K) Or (RelL[K, P] >= 40) Then
      Begin
        AddMemory(K, ME_DEATH, P);
        AspEvent(K, EV_DEATH, -1);
        If KinClose(K, P) Or (S = K) Then PX[K].Mourn := 3 Else PX[K].Mourn := 1;
        I := ActOf(K);
        If I >= 0 Then Begin Act[I].Anim := AN_SAD; Bubble(I, 1, IC_GRAVE, IC_CLOUD, 160, 0); End;
      End;
  { tombe dehors (urne dedans s'il n'y a pas de place) }
  If (A >= 0) And (CurLot >= 0) Then
  Begin
    I := FreeFloorTile(False, -1);
    Out := I >= 0;
    If Not Out Then I := FreeFloorTile(True, -1);
    If I >= 0 Then
    Begin
      If Out Then O := AddObj(OB_GRAVE, I Mod LW, I Div LW, 0) Else O := AddObj(OB_URN, I Mod LW, I Div LW, 0);
      If O >= 0 Then Lot[CurLot].Obj[O].V := P + 1;
    End;
    ActorGone(P);
  End;
  BgFull := True;
End;

{ ---- ecole ---- }
Function WorkStartMin(C : LongInt) : LongInt;
Begin
  If C = CA_ECOLE Then WorkStartMin := 7 * 60 + 30 Else WorkStartMin := CarStart[C] * 60;
End;

Function WorkCallMin(C : LongInt) : LongInt;
Begin
  If C = CA_ECOLE Then WorkCallMin := 7 * 60 Else WorkCallMin := CarStart[C] * 60 - 60;
End;

{ bulletin de la semaine (le vendredi au retour) }
Procedure Bulletin(P : LongInt);
Var G : LongInt;
Begin
  G := Clamp((Per[P].Perf + 100) * 6 Div 201, 0, 5);
  If PX[P].Absent > 0 Then G := G - PX[P].Absent;
  If PX[P].HwDays >= 5 Then Inc(G) Else If PX[P].HwDays <= 1 Then Dec(G);
  If Mood(P) < 30 Then Dec(G);
  G := Clamp(G, 0, 5);
  Per[P].Grade := G; PX[P].Bulletin := G;
  BulSch := PX[P].SchDays; BulAbs := PX[P].Absent; BulHw := PX[P].HwDays; BulPerf := Per[P].Perf;
  PX[P].HwDays := 0; PX[P].SchDays := 0; PX[P].Absent := 0;
  PostNote('Bulletin de ' + Per[P].First + ' : ' + GradeName[G] + '.', C_TEXT);
  If G = 5 Then
  Begin
    Fam[CurFam].Funds := Fam[CurFam].Funds + 100;
    PostNote('A+ ! ' + Per[P].First + ' re'#135'oit une bourse d''excellence de 100 V$.', C_GREEN);
    AddMemory(P, ME_APLUS, -1); AspEvent(P, EV_APLUS, -1);
  End;
  If G >= 3 Then NeedAdd(P, N_DIVERT, 2000);    { argent de poche }
  If G <= 1 Then AspEvent(P, EV_BADGRADE, -1);
  If (TestMode = 0) And (AutoMode = 0) And (PendDlg = 0) Then Begin PendDlg := 2; PendP := P; End;
End;

{ ---- carte chance ---- }
Procedure ChanceResult(Opt : LongInt);
Var P, K, Ok, V : LongInt;
Begin
  P := ChP; K := ChK;
  ChP := -1;
  If (P < 0) Or (Per[P].Used = 0) Then Exit;
  If Opt = 1 Then
  Begin
    PostNote('Carte chance : ' + Per[P].First + ' joue la prudence. Rien ne change.', C_TEXT);
    Exit;
  End;
  Ok := Ord(Rnd(10) < 4 + Per[P].Skill[ChSk[K]] Div 2);
  If Ok <> 0 Then
  Begin
    Case K Mod 3 Of
      0 : Begin V := Salary(Per[P].Career, Per[P].Level); Fam[CurFam].Funds := Fam[CurFam].Funds + V;
            PostNote('Carte chance r'#130'ussie : prime de ' + VStr(V) + ' pour ' + Per[P].First + ' !', C_GREEN); End;
      1 : Begin Per[P].Skill[ChSk[K]] := MinI(10, Per[P].Skill[ChSk[K]] + 1);
            PostNote('Carte chance r'#130'ussie : ' + Per[P].First + ' gagne un point de ' + SkillName[ChSk[K]] + '.', C_GREEN); End;
    Else
      Begin Per[P].Perf := Clamp(Per[P].Perf + 40, -100, 100);
        PostNote('Carte chance r'#130'ussie : le patron de ' + Per[P].First + ' est ravi.', C_GREEN); End;
    End;
    PlaySnd(SN_PROMO);
  End
  Else
  Begin
    V := MinI(Fam[CurFam].Funds, 100 + Rnd(200));
    Fam[CurFam].Funds := Fam[CurFam].Funds - V;
    Per[P].Perf := Clamp(Per[P].Perf - 20, -100, 100);
    PostNote('Carte chance rat'#130'e : ' + Per[P].First + ' perd ' + VStr(V) + '.', C_RED);
    PlaySnd(SN_ERR);
  End;
End;

{ ---- negligence : avertissement puis travailleur social ---- }
Procedure SendSocialWorker(P : LongInt);
Var A : LongInt;
Begin
  A := SpawnNpc(AK_SOCW);
  If A < 0 Then Exit;
  Act[A].Partner := P;
  AddWp(A, CurbX * QT + QT Div 2, CURBY);
  AddWp(A, CurbX * QT + QT Div 2, (LH - 2) * QT);
  PostNote('Le travailleur social arrive pour ' + Per[P].First + '.', C_RED);
  PlaySnd(SN_DOOR);
End;

Procedure SocialWorkerTakes(P : LongInt);
Var K : LongInt;
Begin
  If (P < 0) Or (Per[P].Used = 0) Or (Per[P].Fam <> CurFam) Then Exit;
  PostNote('Le travailleur social emm'#138'ne ' + Per[P].First + ' : l''enfant '#130'tait n'#130'glig'#130'.', C_RED);
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Fam = CurFam) And (K <> P) Then AspEvent(K, EV_SOCWORK, -1);
  ActorGone(P);
  Per[P].Fam := -1;
  PX[P].NegMin := 0; PX[P].NegLv := 0;
  PlaySnd(SN_ERR);
End;

{ ---- chaque jour (minuit), pour la famille jouee ---- }
Procedure LifeNewDay;
Var A, P, K : LongInt;
Begin
  For A := 0 To MAXACT - 1 Do
  Begin
    If (Act[A].Used = 0) Or (Act[A].Kind <> AK_FAM) Then Continue;
    P := Act[A].P;
    If P < 0 Then Continue;
    If AgingOn <> 0 Then
    Begin
      Inc(Per[P].AgeD);
      If Per[P].AgeD > AgeLen(P) Then
      Begin
        If Per[P].Stage < AG_AINE Then
        Begin
          If PX[P].BDay = 0 Then
          Begin
            PX[P].BDay := 1;
            PostNote('C''est l''anniversaire de ' + Per[P].First + ' aujourd''hui : un g'#131'teau ?', C_PINK);
          End;
        End
        Else If PX[P].DieMin = 0 Then PX[P].DieMin := 9 * 60 + Rnd(10 * 60);
      End;
    End;
    { grossesse }
    If PX[P].Preg <> 0 Then
    Begin
      Inc(PX[P].PregD);
      If PX[P].PregD = 1 Then PostNote('Le ventre de ' + Per[P].First + ' s''arrondit.', C_PINK);
    End;
    { devoirs oublies, deuil, retraite }
    If PX[P].Homew <> 0 Then
    Begin
      PX[P].Homew := 0;
      Per[P].Perf := Clamp(Per[P].Perf - 12, -100, 100);
    End;
    If PX[P].Mourn > 0 Then Dec(PX[P].Mourn);
    If (PX[P].Pension > 0) And (Per[P].Career >= NCAR) Then
    Begin
      Fam[CurFam].Funds := Fam[CurFam].Funds + PX[P].Pension;
      Fam[CurFam].Earned := Fam[CurFam].Earned + PX[P].Pension;
    End;
    { un desir et une crainte se renouvellent chaque matin }
    If Per[P].Stage >= AG_ENFANT Then
    Begin
      K := Rnd(4);
      If Per[P].Wants[K] <> 0 Then PickWant(P, K);
      K := Rnd(3);
      If Per[P].Fears[K] <> 0 Then PickFear(P, K);
      RefreshAsp(P, False);
    End;
  End;
End;

{ ---- chaque minute (famille jouee et visiteurs) ---- }
Procedure LifeMinute;
Var A, P, K, M, I, Low : LongInt;
Begin
  M := Minute;
  If FadeT > 0 Then Dec(FadeT);
  For A := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(A) Then Continue;
    P := Act[A].P;
    If AgeFx[A] > 0 Then AgeFx[A] := MaxI(0, AgeFx[A] - 4);
    If UniTm[A] > 0 Then Dec(UniTm[A]);
    { visiteur : l'heure de partir ; arrive au bord de la rue : il s'en va }
    If Act[A].Kind = AK_VISIT Then
    Begin
      If (VisLeave[A] = 0) And (MinAbs >= Act[A].AwayEnd) Then VisitLeave(A);
      If (VisLeave[A] <> 0) And (Act[A].NQ = 0) Then
      Begin
        Act[A].Kind := AK_DELIV; Act[A].St := 1; Act[A].NWp := 0; Act[A].IWp := 0;
        AddWp(A, Act[A].X, CURBY); AddWp(A, (LW + 5) * QT, CURBY);
        VisLeave[A] := 0;
      End;
      Continue;
    End;
    { bebe : reste au berceau, pleure si un besoin est bas, dort seul }
    If Per[P].Stage = AG_BEBE Then
    Begin
      If (Act[A].Engaged = 0) Then Act[A].Anim := AN_LIE;
      If Per[P].Need[N_VESSIE] < 500 Then
      Begin
        Per[P].Need[N_VESSIE] := 10000; NeedAdd(P, N_HYGIENE, -2500);
      End;
      If Per[P].Need[N_ENERGIE] < 4000 Then NeedAdd(P, N_ENERGIE, 120);
      If Per[P].Need[N_FAIM] < 300 Then Per[P].Need[N_FAIM] := 300;
      If (Act[A].BubT <= 0) And (Rnd(12) = 0) Then
      Begin
        If Per[P].Need[N_FAIM] < 3500 Then Bubble(A, 1, IC_BOTTLE, IC_ANGRY, 60, 0)
        Else If Per[P].Need[N_HYGIENE] < 3500 Then Bubble(A, 1, IC_BABY, IC_ANGRY, 60, 0)
        Else If Per[P].Need[N_SOCIAL] < 3500 Then Bubble(A, 1, IC_HEART, IC_QUEST, 60, 0)
        Else If Per[P].Need[N_ENERGIE] < 4500 Then Bubble(A, 2, IC_SLEEP, 0, 50, 1);
      End;
    End;
    { bambin sans le pot : couche }
    If (Per[P].Stage = AG_BAMBIN) And (PX[P].Potty < 100) And (Per[P].Need[N_VESSIE] < 800) Then
    Begin
      Per[P].Need[N_VESSIE] := 10000; NeedAdd(P, N_HYGIENE, -2500);
    End;
    { deces de vieillesse a l'heure tiree }
    If (PX[P].DieMin > 0) And (M = PX[P].DieMin) And (Per[P].Stage = AG_AINE) And (Act[A].Away = 0) Then
    Begin
      KillViveo(P, DC_OLD);
      Continue;
    End;
    { anniversaire sans gateau : a 20 h }
    If (PX[P].BDay <> 0) And (M = 20 * 60) And (Act[A].Away = 0) Then AgeUp(P, False);
    { naissance : le troisieme jour de grossesse, a 10 h }
    If (PX[P].Preg <> 0) And (PX[P].PregD >= 3) And (M >= 10 * 60) And (Act[A].Away = 0) Then GiveBirth(P);
    { deuil : moments de tristesse }
    If (PX[P].Mourn > 0) And (Act[A].BubT <= 0) And (Rnd(240) = 0) Then
    Begin
      Bubble(A, 1, IC_GRAVE, IC_CLOUD, 90, 0);
      NeedAdd(P, N_DIVERT, -300);
    End;
    { souvenirs dans les bulles }
    If (Per[P].NMem > 0) And (Act[A].BubT <= 0) And (Rnd(900) = 0) And (Per[P].Stage >= AG_ENFANT) Then
    Begin
      I := Per[P].MemK[Rnd(Per[P].NMem)] Mod NMEMK;
      If MemGood[I] > 0 Then Bubble(A, 1, MemIcon[I], IC_HEART, 70, 1) Else Bubble(A, 1, MemIcon[I], IC_CLOUD, 70, 0);
    End;
    { negligence d'un enfant (verifiee chaque heure) }
    If (M Mod 60 = 30) And (Per[P].Stage <= AG_ADO) And (Act[A].Kind = AK_FAM) Then
    Begin
      Low := 0;
      For K := 0 To NNEED - 2 Do If Per[P].Need[K] < 800 Then Inc(Low);
      If (Low >= 2) Or (Mood(P) < 12) Then PX[P].NegMin := MinI(30000, PX[P].NegMin + 60)
      Else PX[P].NegMin := MaxI(0, PX[P].NegMin - 20);
      If (PX[P].NegMin >= 24 * 60) And (PX[P].NegLv = 0) Then
      Begin
        PX[P].NegLv := 1;
        PostNote('Avertissement des services sociaux : ' + Per[P].First + ' est n'#130'glig'#130'(e) !', C_RED);
        PlaySnd(SN_ERR);
      End;
      If (PX[P].NegMin >= 48 * 60) And (PX[P].NegLv = 1) Then
      Begin
        PX[P].NegLv := 2;
        SendSocialWorker(P);
      End;
      If (PX[P].NegMin = 0) And (PX[P].NegLv = 1) Then PX[P].NegLv := 0;
    End;
  End;
End;

{ ==================================================================== }
{ Partie 13d : services, evenements, accidents, fantomes (phase 2b)    }
{ ==================================================================== }
{ Les services se commandent par le telephone (Appeler...) : livraison
  de pizza, menage et jardinier (service quotidien payant : a 10 h et a
  14 h), reparateur, gardienne (elle vient quand tous les adultes sont
  partis et qu'il reste des petits a la maison), pompiers et police.
  Chaque personnage arrive dans la rue, par son vehicule ou a pied,
  entre par l'allee, va d'objet en objet par l'A* (SvcTarget, SvcWork)
  puis repart. Etats (SvcStep) : 20 attend son vehicule, 21 de la rue a
  l'allee, 1 choisit sa cible, 2 y marche, 3 travaille, 8 a 11 repart.
  Les evenements sont tires chaque minute de jeu (EventMinute) et animes
  a chaque pas (EventStep) : incendie (cuisiniere et cuisinier debutant,
  ou objet trop pres), propagation aux objets voisins, panique,
  detecteur de fumee qui appelle les pompiers, objets brules (cendres) ;
  fuite d'eau et panne de television ; cambriolage la nuit (l'alarme
  appelle la police, qui arrete le voleur si elle arrive a temps) ;
  maladie (hygiene ; repos ou hopital) ; prime ; visite inattendue d'un
  voisin ; enlevement par une soucoupe (telescope, la nuit ; retour le
  lendemain avec un souvenir) ; satellite (tres rare) ; huissier
  (factures : rappel au 3e jour de retard, saisie au 7e). Les morts
  accidentelles (option du menu Options) passent par PY.DieQ et sont
  traitees au rez-de-chaussee ; la Faucheuse (grande robe sombre, sans
  squelette) traverse le terrain, et le defunt peut revenir la nuit en
  fantome translucide, de la couleur de la cause de son deces. }

Const
  SV_PIZZA = 0; SV_MAID = 1; SV_GARDEN = 2; SV_REPAIR = 3; SV_NANNY = 4; SV_FIRE = 5; SV_POLICE = 6;
  NSVC = 7;
  SvcName : Array[0..NSVC - 1] Of String[32] = ('Livraison de pizza (40 V$)', 'M'#130'nage chaque jour (60 V$)',
    'Jardinier chaque jour (40 V$)', 'R'#130'parateur (80 V$)', 'Gardienne (50 V$ par jour)', 'Pompiers (urgence)',
    'Police (urgence)');
  SvcStop : Array[0..NSVC - 1] Of String[32] = ('', 'Arr'#136'ter le m'#130'nage', 'Arr'#136'ter le jardinier', '',
    'Arr'#136'ter la gardienne', '', '');
  SvcPrice : Array[0..NSVC - 1] Of LongInt = (40, 60, 40, 80, 50, 0, 0);
  { couleur du fantome selon la cause du deces }
  DeathRamp : Array[0..8] Of LongInt = (R_WHITE, R_WHITE, R_GOLD, R_RED, R_BLUE, R_CYAN, R_GREEN, R_PURPLE, R_ORANGE);
  DeathName : Array[0..8] Of String[16] = ('', 'Vieillesse', 'Faim', 'Incendie', 'Noyade', #144'lectrocution',
    'Maladie', 'Peur', 'Satellite');
  { sorties en ville : destinations (terrains communautaires) et moyens }
  NDEST = 6;
  DestLot : Array[0..NDEST - 1] Of LongInt = (7, 6, 8, 9, 10, 11);
  TR_CAR = 0; TR_BUS = 1; TR_METRO = 2;
  TrWord : Array[0..2] Of String[16] = ('taxi', 'autobus 7', 'm'#130'tro');
  TrName : Array[0..2] Of String[38] = ('En voiture (taxi, 30 V$)', 'Autobus, ligne 7 Centre-ville (3 V$)',
    'M'#130'tro (4 V$ par personne)');
  TrPrice : Array[0..2] Of LongInt = (30, 3, 4);

Type
  { ce qui s'ajoute a chaque Viveo (bloc VIV3) }
  TPy = Record
    Ill, DieQ, Burn, Scared, Trapped, Spare1, Spare2, Spare3 : Byte;
    IllMin, Rest, Starve, Spare4 : SmallInt;
  End;
  { services de chaque famille }
  TFx = Record          { les jours sont notes Day + 1 (0 : jamais) }
    Maid, Garden, Nanny, Spare1 : Byte;
    NannyDay, MaidDay, GardDay, RemDay, BailDay, Spare2 : SmallInt;
  End;
  { evenements du terrain joue }
  TEv = Record
    FireOn, FireCall, FireT, BurgA, BurgT, BurgX, BurgY, BurgR, BurgDay, PolA, LeakDay, LeakMin, VisitDay, AlienA,
    AlienT, SatT, SatX, SatY, SatA, BonusDay, TvDay, GhostDay, TripSt, TripDest, TripMode, TripT, TripVeh, Spare1,
    Spare2, Spare3, Spare4, Spare5 : LongInt;
  End;

Var
  PY : Array[0..MAXP - 1] Of TPy;
  FX : Array[0..MAXFAM - 1] Of TFx;
  Ev : TEv;
  TripIn : Array[0..MAXACT - 1] Of LongInt;
  ForceEv : LongInt;                { essais : 1 force les tirages au sort }

Function FindT(T : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindT := -1;
  If CurLot < 0 Then Exit;
  For K := Lot[CurLot].NObj - 1 DownTo 0 Do If Lot[CurLot].Obj[K].T = T Then FindT := K;
End;

Function CountT(T : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  If CurLot >= 0 Then
    For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T = T Then Inc(N);
  CountT := N;
End;

Function KindHere(Kd : LongInt) : LongInt;
Var K : LongInt;
Begin
  KindHere := -1;
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = Kd) Then KindHere := K;
End;

Function OnHome : Boolean;
Begin
  OnHome := (CurLot >= 0) And (CurFam >= 0) And (Lot[CurLot].Kind <> LK_COMMU);
End;

Function Chance(N : LongInt) : Boolean;
Begin
  Chance := (ForceEv <> 0) Or (Rnd(N) = 0);
End;

{ un Viveo de la famille, present, au moins de l'age As }
Function FamHere(As_ : LongInt) : LongInt;
Var A : LongInt;
Begin
  FamHere := -1;
  For A := MAXACT - 1 DownTo 0 Do
    If (Act[A].Used <> 0) And (Act[A].Kind = AK_FAM) And (Act[A].P >= 0) And (Act[A].Away = 0) And
       (Act[A].Visible <> 0) Then
      If Per[Act[A].P].Stage >= As_ Then FamHere := A;
End;

{ souvenir et desir ou crainte pour toute la famille presente }
Procedure FamEvent(Me, EvK, O : LongInt);
Var A, P : LongInt;
Begin
  For A := 0 To MAXACT - 1 Do
    If (Act[A].Used <> 0) And (Act[A].Kind = AK_FAM) And (Act[A].P >= 0) Then
    Begin
      P := Act[A].P;
      If Me > 0 Then AddMemory(P, Me, O);
      If EvK > 0 Then AspEvent(P, EvK, -1);
    End;
End;

{ case d'acces d'un objet la plus proche (DistM deja calcule) }
Function AccessNear(O, S : LongInt) : LongInt;
Var Tl : Array[0..7] Of LongInt; N, K, B, Bd : LongInt;
Begin
  N := AccessTiles(O, Tl);
  B := -1; Bd := 999999;
  For K := 0 To N - 1 Do
    If (OccT[Tl[K]] = 0) Or (Tl[K] = S) Then
      If DistM[Tl[K]] < Bd Then Begin Bd := DistM[Tl[K]]; B := Tl[K]; End;
  AccessNear := B;
End;

{ ---- arrivee d'un personnage de service ---- }
Function SvcSpawn(Kd, Vk : LongInt) : LongInt;
Var A, V : LongInt;
Begin
  A := SpawnNpc(Kd);
  SvcSpawn := A;
  If A < 0 Then
  Begin
    If ForceEv <> 0 Then Log('  (plus de place pour le personnage ' + IStr(Kd) + ')');
    Exit;
  End;
  Act[A].NWp := 0; Act[A].IWp := 0; Act[A].Wait := 0; Act[A].T := 0; Act[A].Ok := -1; Act[A].DecN := 0;
  Act[A].AwayEnd := MinAbs + 150;          { duree de visite au plus }
  ALv[A] := 0; ClSt[A] := 0; PanicT[A] := 0;
  Case Kd Of
    AK_FIREM, AK_POLICE : Act[A].Speed := 11;
    AK_BURGLAR : Act[A].Speed := 5;
  Else
    Act[A].Speed := 7;
  End;
  V := -1;
  If Vk >= 0 Then Begin CallVeh(A, Vk, 1); V := VehOf(A); End;
  If V >= 0 Then Begin Act[A].St := 20; Act[A].Visible := 0; End
  Else
  Begin
    Act[A].St := 21;
    If Kd = AK_BURGLAR Then Act[A].X := (LW + 4) * QT;
    AddWp(A, CurbX * QT + QT Div 2, CURBY);
    AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
  End;
End;

{ deux pompiers (un seul camion) }
Procedure CallFire;
Var A, B : LongInt;
Begin
  If Ev.FireCall >= 0 Then Exit;
  Ev.FireCall := MinAbs;
  A := SvcSpawn(AK_FIREM, VK_FIRE);
  If A < 0 Then Exit;
  B := SpawnNpc(AK_FIREM);
  If B >= 0 Then
  Begin
    Act[B].Speed := 11; Act[B].St := 20; Act[B].Visible := 0; Act[B].Partner := A; Act[B].Ok := -1;
    Act[B].AwayEnd := MinAbs + 150; ALv[B] := 0; ClSt[B] := 0;
    Act[A].Partner := B;
  End;
  PlaySnd(SN_HORN);
  PostNote('Les pompiers arrivent !', C_RED);
End;

Procedure CallPolice;
Begin
  If (Ev.PolA >= 0) And (Act[Ev.PolA].Used <> 0) And (Act[Ev.PolA].Kind = AK_POLICE) Then Exit;
  Ev.PolA := SvcSpawn(AK_POLICE, VK_POLICE);
  If Ev.PolA >= 0 Then PostNote('La police est en route.', C_DKBLUE);
End;

{ ---- l'incendie ---- }
Procedure PanicAll(Fx, Fy : LongInt);
Var A, P : LongInt;
Begin
  For A := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(A) Or (Act[A].Away <> 0) Or (ALv[A] <> 0) Then Continue;
    P := Act[A].P;
    If Per[P].Stage < AG_BAMBIN Then Continue;
    If AbsI(Act[A].X Div QT - Fx) + AbsI(Act[A].Y Div QT - Fy) > 9 Then Continue;
    If (Act[A].NQ > 0) And (Act[A].QK[0] = IX_EXTING) Then Continue;
    PanicT[A] := 3;
  End;
End;

Procedure StartFire(O : LongInt);
Var F, X, Y, T : LongInt;
Begin
  If (O < 0) Or (O >= Lot[CurLot].NObj) Or (CountT(OB_FIRE) >= 6) Then Exit;
  T := Lot[CurLot].Obj[O].T;
  If (T = 0) Or (T = OB_FIRE) Or (T = OB_ASH) Then Exit;
  X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
  F := AddObj(OB_FIRE, X, Y, Lot[CurLot].Obj[O].R);
  If F < 0 Then Exit;
  Lot[CurLot].Obj[F].V := 0; Lot[CurLot].Obj[F].Spare := O + 1;
  If Ev.FireOn = 0 Then
  Begin
    Ev.FireOn := 1; Ev.FireCall := -1; Ev.FireT := 0;
    PostNote('Au feu ! ' + ObName[T] + ' a pris feu !', C_RED);
    PlaySnd(SN_ERR);
    PanicAll(X, Y);
    If FindT(OB_SMOKE) >= 0 Then
    Begin
      PostNote('Le d'#130'tecteur de fum'#130'e sonne : les pompiers sont pr'#130'venus.', C_RED);
      CallFire;
    End;
    FamEvent(ME_FIRE, EV_FIRE, -1);
  End;
End;

{ apres la cuisson : le feu prend-il ? }
Procedure FireRisk(A, O : LongInt);
Var P, R, K, T, X, Y, W, H, Ox, Oy : LongInt;
Begin
  P := Act[A].P;
  If (P < 0) Or (O < 0) Or (Lot[CurLot].Obj[O].T <> OB_STOVE) Or (ALv[A] <> 0) Then Exit;
  Case Per[P].Skill[SK_CUISINE] Of
    0 : R := 6;
    1 : R := 3;
    2 : R := 1;
  Else
    R := 0;
  End;
  { objet inflammable trop pres de la cuisiniere }
  X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
  For K := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[K].T;
    If (T = 0) Or (K = O) Then Continue;
    If Not ((ObCat[T] = CT_SEAT) Or (ObCat[T] = CT_BED) Or (ObCat[T] = CT_DECO) Or (ObCat[T] = CT_HOBBY) Or
       (T = OB_PLANT) Or (T = OB_BOOKS)) Then Continue;
    ObjDims(T, Lot[CurLot].Obj[K].R, W, H);
    Ox := Lot[CurLot].Obj[K].X; Oy := Lot[CurLot].Obj[K].Y;
    If (Ox <= X + 1) And (Ox + W - 1 >= X - 1) And (Oy <= Y + 1) And (Oy + H - 1 >= Y - 1) Then R := R + 5;
  End;
  If (ForceEv <> 0) Or (Rnd(100) < R) Then
  Begin
    StartFire(O);
    Bubble(A, 1, IC_FIRE, IC_ANGRY, 120, 0);
    Act[A].Hold := HO_NONE;
  End;
End;

Procedure FireOut(F : LongInt);
Begin
  If (F < 0) Or (Lot[CurLot].Obj[F].T <> OB_FIRE) Then Exit;
  DelObj(F);
  If CountT(OB_FIRE) = 0 Then
  Begin
    Ev.FireOn := 0;
    PostNote('Le feu est '#130'teint.', C_GREEN);
  End;
End;

{ chaque minute : le feu dure, se propage, brule ; panique ; appel }
Procedure FireMinute;
Var K, O, T, F, X, Y, A, P, J, W, H, Ox, Oy, N, B : LongInt;
Begin
  If Ev.FireOn = 0 Then Exit;
  Inc(Ev.FireT);
  N := Lot[CurLot].NObj;
  For F := 0 To N - 1 Do
  Begin
    If Lot[CurLot].Obj[F].T <> OB_FIRE Then Continue;
    Lot[CurLot].Obj[F].V := Lot[CurLot].Obj[F].V + 1;
    X := Lot[CurLot].Obj[F].X; Y := Lot[CurLot].Obj[F].Y;
    { propagation : un objet voisin toutes les 7 minutes environ }
    If (Lot[CurLot].Obj[F].V Mod 7 = 6) And (Rnd(3) <> 0) Then
    Begin
      B := -1;
      For K := 0 To N - 1 Do
      Begin
        T := Lot[CurLot].Obj[K].T;
        If (T = 0) Or (T = OB_FIRE) Or (T = OB_ASH) Or (T = OB_PUDDLE) Or (T = OB_STAIRS) Or
           ((ObFlags[T] And OF_WALL) <> 0) Or (T = OB_SMOKE) Or (T = OB_ALARM) Then Continue;
        ObjDims(T, Lot[CurLot].Obj[K].R, W, H);
        Ox := Lot[CurLot].Obj[K].X; Oy := Lot[CurLot].Obj[K].Y;
        { voisin dans la meme piece (le feu ne traverse pas les murs) }
        If (Ox <= X + 1) And (Ox + W - 1 >= X - 1) And (Oy <= Y + 1) And (Oy + H - 1 >= Y - 1) And
           (RoomOf[Oy * LW + Ox] = RoomOf[Y * LW + X]) Then
        Begin
          { pas deux feux sur le meme objet }
          For J := 0 To N - 1 Do
            If (Lot[CurLot].Obj[J].T = OB_FIRE) And (Lot[CurLot].Obj[J].Spare = K + 1) Then T := 0;
          If T <> 0 Then B := K;
        End;
      End;
      If B >= 0 Then StartFire(B);
    End;
    { l'objet est brule : des cendres a sa place, puis le feu tombe }
    If Lot[CurLot].Obj[F].V = 24 Then
    Begin
      O := Lot[CurLot].Obj[F].Spare - 1;
      If (O >= 0) And (O < Lot[CurLot].NObj) Then
      Begin
        T := Lot[CurLot].Obj[O].T;
        If (T <> 0) And (T <> OB_FIRE) And (T <> OB_ASH) Then
        Begin
          ObjDirty(O);
          PostNote('Br'#150'l'#130' : ' + ObName[T] + '. Il faudra le remplacer.', C_RED);
          Lot[CurLot].Obj[O].T := OB_ASH; Lot[CurLot].Obj[O].R := 0; Lot[CurLot].Obj[O].V := T;
          Lot[CurLot].Obj[O].St := 0; Lot[CurLot].Obj[O].Res := 0; Lot[CurLot].Obj[O].Res2 := 0;
          BuildOcc(CurLot);
          ObjDirty(O);
        End;
      End;
    End;
    If Lot[CurLot].Obj[F].V >= 30 Then FireOut(F);
  End;
  If Ev.FireOn = 0 Then Exit;
  { les Viveos trop pres se brulent ; les autres paniquent par moments }
  For A := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(A) Or (Act[A].Away <> 0) Or (ALv[A] <> 0) Then Continue;
    P := Act[A].P;
    If PanicT[A] > 0 Then Dec(PanicT[A]);
    B := 99;
    For F := 0 To Lot[CurLot].NObj - 1 Do
      If Lot[CurLot].Obj[F].T = OB_FIRE Then
        B := MinI(B, MaxI(AbsI(Act[A].X Div QT - Lot[CurLot].Obj[F].X), AbsI(Act[A].Y Div QT - Lot[CurLot].Obj[F].Y)));
    If (B <= 1) And Not ((Act[A].NQ > 0) And (Act[A].QK[0] = IX_EXTING)) Then
    Begin
      Inc(PY[P].Burn);
      If PY[P].Burn >= 6 Then
      Begin
        PY[P].Burn := 0;
        If (AccDeath <> 0) And (Per[P].Stage >= AG_ENFANT) Then PY[P].DieQ := DC_FIRE
        Else
        Begin
          NeedAdd(P, N_HYGIENE, -4000); NeedAdd(P, N_CONFORT, -3000);
          PostNote(Per[P].First + ' s''est l'#130'g'#138'rement br'#150'l'#130 + FemE(P) + ' (suie partout).', C_RED);
          Act[A].Cancel := 1;
          AspEvent(P, EV_ACCIDENT, -1);
        End;
      End;
    End
    Else If PY[P].Burn > 0 Then Dec(PY[P].Burn);
    If (B <= 9) And (Ev.FireT Mod 12 = 0) And (Per[P].Stage >= AG_BAMBIN) Then
      If Not ((Act[A].NQ > 0) And (Act[A].QK[0] = IX_EXTING)) Then PanicT[A] := 3;
  End;
  { appel des pompiers : un adulte (ou un ado) au telephone, sinon un voisin }
  If Ev.FireCall < 0 Then
  Begin
    A := FamHere(AG_ADO);
    If (Ev.FireT = 4) And (A >= 0) And (FindT(OB_PHONE) >= 0) Then
    Begin
      PostNote(Per[Act[A].P].First + ' appelle les pompiers.', C_RED);
      CallFire;
    End
    Else If Ev.FireT >= 12 Then
    Begin
      PostNote('Un voisin a vu la fum'#130'e et appelle les pompiers.', C_RED);
      CallFire;
    End;
  End;
End;

{ ---- l'electrocution (reparer un appareil electrique) ---- }
Function ShockCheck(A, O : LongInt) : Boolean;
Var P, T, R, I : LongInt;
Begin
  ShockCheck := False;
  P := Act[A].P;
  If (P < 0) Or (O < 0) Then Exit;
  T := Lot[CurLot].Obj[O].T;
  If Not ((ObCat[T] = CT_ELEC) Or (T = OB_FRIDGE) Or (T = OB_STOVE)) Then Exit;
  R := MaxI(2, 30 - Per[P].Skill[SK_MECA] * 5);
  { pieds dans l'eau : le risque double }
  I := ATile(A);
  For T := 0 To Lot[CurLot].NObj - 1 Do
    If (Lot[CurLot].Obj[T].T = OB_PUDDLE) And (I >= 0) Then
      If (AbsI(Lot[CurLot].Obj[T].X - I Mod LW) <= 1) And (AbsI(Lot[CurLot].Obj[T].Y - I Div LW) <= 1) Then R := R * 2;
  If (ForceEv = 0) And (Rnd(100) >= R) Then Exit;
  ShockCheck := True;
  PlaySnd(SN_ERR);
  FloatText(A, 'Bzzzt !', C_YELLOW);
  AgeFx[A] := 60;
  If (AccDeath <> 0) And (Per[P].Stage >= AG_ADO) And ((ForceEv <> 0) Or (Rnd(4) = 0)) Then
  Begin
    PY[P].DieQ := DC_ELEC;
    Exit;
  End;
  NeedAdd(P, N_ENERGIE, -3500); NeedAdd(P, N_HYGIENE, -1500);
  PostNote(Per[P].First + ' a pris une d'#130'charge '#130'lectrique : l''appareil n''est pas r'#130'par'#130'.', C_RED);
  AspEvent(P, EV_ELEC, -1);
  AspEvent(P, EV_ACCIDENT, -1);
  Act[A].Z := 0; Act[A].Anim := AN_FAINT; Act[A].T := 30;
  GainSkill(A, P, SK_MECA, 20);
End;

{ ---- l'enlevement : telescope, la nuit ---- }
Procedure AlienCheck(A : LongInt);
Var P : LongInt;
Begin
  P := Act[A].P;
  If (P < 0) Or (Act[A].Kind <> AK_FAM) Or (Ev.AlienA >= 0) Or (ALv[A] <> 0) Then Exit;
  If Per[P].Stage < AG_ENFANT Then Exit;
  If (ForceEv = 0) And ((NightLevel < 4) Or (Rnd(10) <> 0)) Then Exit;
  Ev.AlienA := A; Ev.AlienT := 1;
  PostNote('Une lumi'#138're '#130'trange descend au-dessus de ' + Per[P].First + '...', C_PINK);
  PlaySnd(SN_CHIME);
End;

{ ---- se recueillir sur une tombe : le fantome s'apaise ---- }
Function GraveRestless(O : LongInt) : Boolean;
Var D : LongInt;
Begin
  GraveRestless := False;
  If (O < 0) Or (O >= Lot[CurLot].NObj) Then Exit;
  D := Lot[CurLot].Obj[O].V - 1;
  If (D < 0) Or (D >= MAXP) Then Exit;
  GraveRestless := (Per[D].Used <> 0) And (Per[D].Alive = 0) And (Per[D].Ghost <> 0);
End;

Procedure GraveCalm(A, O : LongInt);
Var D, K : LongInt;
Begin
  If (O < 0) Or (O >= Lot[CurLot].NObj) Then Exit;
  If (Lot[CurLot].Obj[O].T <> OB_GRAVE) And (Lot[CurLot].Obj[O].T <> OB_URN) Then Exit;
  If Not GraveRestless(O) Then Exit;
  D := Lot[CurLot].Obj[O].V - 1;
  Per[D].Ghost := 0;
  For K := 0 To MAXACT - 1 Do
    If (Act[K].Used <> 0) And (Act[K].Kind = AK_GHOST) And (Act[K].P = D) Then Act[K].Used := 0;
  PostNote('Le fant'#147'me de ' + Per[D].First + ' est apais'#130' : il reposera en paix.', C_GREEN);
  Bubble(A, 1, IC_GRAVE, IC_HEART, 120, 1);
End;

{ paiement par la famille jouee ; faux si les fonds manquent }
Function Pays(V : LongInt) : Boolean;
Begin
  Pays := False;
  If CurFam < 0 Then Exit;
  If Fam[CurFam].Funds < V Then
  Begin
    PostNote('Pas assez de Vivors (' + VStr(V) + ' n'#130'cessaires).', C_RED);
    PlaySnd(SN_ERR);
    Exit;
  End;
  Fam[CurFam].Funds := Fam[CurFam].Funds - V;
  Pays := True;
End;

{ etat des evenements a l'entree sur un terrain (la sortie en cours est gardee) }
Procedure EvReset;
Var A, B, C, D, E : LongInt;
Begin
  A := Ev.TripSt; B := Ev.TripDest; C := Ev.TripMode; D := Ev.TripT; E := Ev.TripVeh;
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.TripSt := A; Ev.TripDest := B; Ev.TripMode := C; Ev.TripT := D; Ev.TripVeh := E;
  Ev.FireCall := -1; Ev.BurgA := -1; Ev.PolA := -1; Ev.AlienA := -1; Ev.SatA := -1;
  Ev.BurgDay := Day; Ev.LeakDay := -1; Ev.LeakMin := 8 * 60 + Rnd(12 * 60); Ev.TvDay := -1;
  Ev.VisitDay := -1; Ev.BonusDay := -1; Ev.GhostDay := -1;
  If CountT(OB_FIRE) > 0 Then Begin Ev.FireOn := 1; Ev.FireT := 1; End;
  FillChar(PanicT, SizeOf(PanicT), 0);
  FillChar(TripIn, SizeOf(TripIn), 0);
End;

{ nouveau quartier : terrains, familles (NewHood0), puis l'etat de la
  phase 2b remis a zero (sante, services, evenements, sorties) }
Procedure NewNeighborhood;
Begin
  NewHood0;
  FillChar(PY, SizeOf(PY), 0);
  FillChar(FX, SizeOf(FX), 0);
  FillChar(Ev, SizeOf(Ev), 0);
  FillChar(PanicT, SizeOf(PanicT), 0);
  FillChar(TripIn, SizeOf(TripIn), 0);
End;

{ ---- services par telephone ---- }
Function SvcLabel(S : LongInt) : String;
Begin
  If (S < 0) Or (S >= NSVC) Then Begin SvcLabel := '?'; Exit; End;
  SvcLabel := SvcName[S];
  If CurFam < 0 Then Exit;
  If ((S = SV_MAID) And (FX[CurFam].Maid <> 0)) Or ((S = SV_GARDEN) And (FX[CurFam].Garden <> 0)) Or
     ((S = SV_NANNY) And (FX[CurFam].Nanny <> 0)) Then SvcLabel := SvcStop[S];
End;

Function Broken : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If (Lot[CurLot].Obj[K].T <> 0) And (Lot[CurLot].Obj[K].St <> 0) Then Inc(N);
  Broken := N;
End;

Procedure DoCall(S, A : LongInt);
Var F, B : LongInt;
Begin
  F := CurFam;
  If (F < 0) Or Not OnHome Then Exit;
  Case S Of
    SV_PIZZA :
      If PizzaAt > 0 Then PostNote('Une pizza est d'#130'j'#133' en route.', C_TEXT)
      Else If Pays(40) Then
      Begin
        PizzaAt := MinAbs + 45;
        PostNote('Pizza command'#130'e : livraison dans 45 minutes (40 V$).', C_TEXT);
      End;
    SV_MAID :
      If FX[F].Maid <> 0 Then Begin FX[F].Maid := 0; PostNote('Le service de m'#130'nage est arr'#136't'#130'.', C_TEXT); End
      Else
      Begin
        FX[F].Maid := 1;
        PostNote('M'#130'nage chaque jour '#133' 10 h (60 V$ la visite). Premi'#138're visite : maintenant.', C_TEXT);
        If (KindHere(AK_MAID) < 0) And Pays(60) Then Begin FX[F].MaidDay := Day + 1; B := SvcSpawn(AK_MAID, VK_VAN); End;
      End;
    SV_GARDEN :
      If FX[F].Garden <> 0 Then Begin FX[F].Garden := 0; PostNote('Le service du jardinier est arr'#136't'#130'.', C_TEXT); End
      Else
      Begin
        FX[F].Garden := 1;
        PostNote('Jardinier chaque jour '#133' 14 h (40 V$ la visite). Premi'#138're visite : maintenant.', C_TEXT);
        If (KindHere(AK_GARDEN) < 0) And Pays(40) Then Begin FX[F].GardDay := Day + 1; B := SvcSpawn(AK_GARDEN, VK_VAN); End;
      End;
    SV_REPAIR :
      If Broken = 0 Then PostNote('Rien n''est en panne : le r'#130'parateur ne se d'#130'place pas.', C_TEXT)
      Else If KindHere(AK_REPAIR) >= 0 Then PostNote('Le r'#130'parateur est d'#130'j'#133' l'#133'.', C_TEXT)
      Else If Pays(80) Then
      Begin
        B := SvcSpawn(AK_REPAIR, VK_VAN);
        PostNote('Le r'#130'parateur arrive (80 V$).', C_TEXT);
      End;
    SV_NANNY :
      If FX[F].Nanny <> 0 Then Begin FX[F].Nanny := 0; PostNote('La gardienne ne viendra plus.', C_TEXT); End
      Else
      Begin
        FX[F].Nanny := 1;
        PostNote('La gardienne viendra quand les adultes seront partis (50 V$ par jour).', C_TEXT);
      End;
    SV_FIRE :
      If Ev.FireOn <> 0 Then CallFire
      Else PostNote('Aucun feu ici : les pompiers ne viennent pas.', C_TEXT);
    SV_POLICE :
      If (Ev.BurgA >= 0) And (Act[Ev.BurgA].Used <> 0) And (Act[Ev.BurgA].Kind = AK_BURGLAR) Then CallPolice
      Else PostNote('Tout est calme : la police ne se d'#130'place pas.', C_TEXT);
  End;
  If A >= 0 Then Act[A].Anim := AN_PHONE;
  PlaySnd(SN_PHONE);
End;

{ ---- le personnage de service : choix de la cible ---- }
Function SvcSeizable(T : LongInt) : Boolean;
Begin
  SvcSeizable := (T > 0) And (ObCat[T] <> CT_NONE) And (T <> OB_MAILBOX) And (T <> OB_GRAVE) And (T <> OB_URN) And
    (T <> OB_STAIRS) And (T <> OB_TOILET) And (T <> OB_SHOWER) And (T <> OB_BATH) And (T <> OB_SINK) And
    (T <> OB_KSINK) And (T <> OB_TREE) And (T <> OB_PINE) And (T <> OB_HEDGE) And (T <> OB_FLOWERS) And
    (T <> OB_SMOKE) And (T <> OB_ALARM) And (T <> OB_CRIB);
End;

Function Visited(A, O : LongInt) : Boolean;
Var K : LongInt;
Begin
  Visited := False;
  For K := 0 To MinI(Act[A].DecN, 10) - 1 Do If Act[A].DecK[K] = O Then Visited := True;
End;

Procedure MarkVisited(A, O : LongInt);
Begin
  If Act[A].DecN < 10 Then Begin Act[A].DecK[Act[A].DecN] := O; Inc(Act[A].DecN); End;
End;

Function SvcTarget(A : LongInt) : LongInt;
Var K, T, O, B, Bd, G, Kd, S, V, X, Y, I, Bg : LongInt; Ok : Boolean;
Begin
  SvcTarget := -1;
  Kd := Act[A].Kind;
  Act[A].Ok := -1;
  S := ATile(A);
  If S < 0 Then Exit;
  DistFrom(CurLot, S);
  { gardienne : pres d'un petit ; policier : pres du cambrioleur }
  If (Kd = AK_NANNY) Or (Kd = AK_POLICE) Then
  Begin
    B := -1;
    For K := 0 To MAXACT - 1 Do
    Begin
      If (Act[K].Used = 0) Or (Act[K].Away <> 0) Or (ALv[K] <> 0) Or (ATile(K) < 0) Then Continue;
      If (Kd = AK_NANNY) And IsViv(K) And (Act[K].Kind = AK_FAM) Then
        If Per[Act[K].P].Stage <= AG_ENFANT Then B := K;
      If (Kd = AK_POLICE) And (Act[K].Kind = AK_BURGLAR) And (Act[K].St < 30) Then B := K;
    End;
    If B < 0 Then Exit;
    Act[A].Ok := -2 - B;
    I := ATile(B); Bg := -1; Bd := 999999;
    For K := 0 To 8 Do
    Begin
      X := I Mod LW + K Mod 3 - 1; Y := I Div LW + K Div 3 - 1;
      If Not TileOk(X, Y) Or (K = 4) Then Continue;
      G := Y * LW + X;
      If Not Walkable(X, Y) Then Continue;
      If DistM[G] < Bd Then Begin Bd := DistM[G]; Bg := G; End;
    End;
    SvcTarget := Bg;
    Exit;
  End;
  B := -1; Bd := 999999; Bg := -1;
  For O := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[O].T;
    If (T = 0) Or Visited(A, O) Then Continue;
    Ok := False; V := 0;
    Case Kd Of
      AK_MAID :
        Ok := (T = OB_PUDDLE) Or (T = OB_PLATE) Or (T = OB_ASH) Or ((T = OB_TRASH) And (Lot[CurLot].Obj[O].V >= 3)) Or
          (((ObFlags[T] And OF_DIRTY) <> 0) And (Lot[CurLot].Obj[O].Dirt >= 20));
      AK_GARDEN :
        Ok := ((T = OB_FLOWERS) Or (T = OB_HEDGE) Or (T = OB_TREE) Or (T = OB_PINE) Or (T = OB_PLANT)) And
          (Act[A].DecN < 6);
      AK_REPAIR : Ok := (Lot[CurLot].Obj[O].St <> 0) And (T <> OB_FIRE) And (T <> OB_ASH);
      AK_FIREM : Ok := T = OB_FIRE;
      AK_BURGLAR :
        If Act[A].Hold = 0 Then
        Begin
          Ok := ((ObCat[T] = CT_ELEC) Or (ObCat[T] = CT_HOBBY) Or (ObCat[T] = CT_DECO)) And
            ((ObFlags[T] And OF_WALL) = 0) And (ObW[T] * ObH[T] <= 2) And
            (RoomOf[Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X] <> 0);
          V := -ObPrice[T];
        End;
      AK_BAILIFF :
        Begin
          Ok := SvcSeizable(T) And ((ObFlags[T] And OF_WALL) = 0);
          V := -ObPrice[T];
        End;
    End;
    If Not Ok Then Continue;
    G := AccessNear(O, S);
    If (G < 0) Or (DistM[G] >= 999999) Then Continue;
    If (Kd <> AK_BURGLAR) And (Kd <> AK_BAILIFF) Then V := DistM[G];
    If V < Bd Then Begin Bd := V; B := O; Bg := G; End;
  End;
  If B < 0 Then Exit;
  Act[A].Ok := B;
  SvcTarget := Bg;
End;

{ fin de la visite ? }
Function SvcDone(A : LongInt) : Boolean;
Var Kd, K : LongInt;
Begin
  Kd := Act[A].Kind;
  SvcDone := MinAbs > Act[A].AwayEnd;
  If Kd = AK_NANNY Then
  Begin
    { un adulte est rentre, ou il n'y a plus de petits }
    K := FamHere(AG_ADULTE);
    If K >= 0 Then SvcDone := True;
  End;
  If (Kd = AK_FIREM) And (CountT(OB_FIRE) = 0) Then SvcDone := True;
  If (Kd = AK_BURGLAR) And (Act[A].Hold <> 0) Then SvcDone := True;
End;

Procedure SvcLeave(A : LongInt);
Begin
  Act[A].St := 8; Act[A].Anim := AN_STAND;
End;

{ le cambrioleur est arrete : il suit le policier ; l'objet est rendu }
Procedure Arrest(Pa, B : LongInt);
Var O : LongInt;
Begin
  Act[B].St := 30; Act[B].Partner := Pa; Act[B].NWp := 0; Act[B].IWp := 0;
  Act[Pa].Partner := B;
  If (Act[B].Hold <> 0) And (Ev.BurgT > 0) Then
  Begin
    O := AddObj(Ev.BurgT, Ev.BurgX, Ev.BurgY, Ev.BurgR);
    If O >= 0 Then PostNote('Le policier rend l''objet vol'#130' : ' + ObName[Ev.BurgT] + '.', C_GREEN);
    Ev.BurgT := 0;
  End;
  Act[B].Hold := 0;
  PostNote('Le policier arr'#136'te le cambrioleur !', C_GREEN);
  PlaySnd(SN_HAPPY);
  SvcLeave(Pa);
End;

{ une minute de travail sur la cible }
Procedure SvcWork(A : LongInt);
Var O, T, Kd, K, P, V : LongInt;
Begin
  Kd := Act[A].Kind; O := Act[A].Ok; T := 0;
  If (O >= 0) And (O < Lot[CurLot].NObj) Then T := Lot[CurLot].Obj[O].T;
  If (O >= 0) And (T = 0) Then Begin Act[A].St := 1; Exit; End;
  If O >= 0 Then FaceObj(A, O);
  Case Kd Of
    AK_MAID :
      Begin
        Act[A].Anim := AN_CLEAN;
        If (T = OB_PUDDLE) Or (T = OB_PLATE) Or (T = OB_ASH) Then
        Begin
          If Act[A].T >= 3 Then Begin DelObj(O); Act[A].St := 1; End;
        End
        Else If T = OB_TRASH Then Begin Lot[CurLot].Obj[O].V := 0; ObjDirty(O); Act[A].St := 1; End
        Else
        Begin
          Lot[CurLot].Obj[O].Dirt := MaxI(0, Lot[CurLot].Obj[O].Dirt - 25);
          If Lot[CurLot].Obj[O].Dirt = 0 Then Begin ObjDirty(O); Act[A].St := 1; End;
        End;
        If Act[A].St = 1 Then MarkVisited(A, O);
      End;
    AK_GARDEN :
      Begin
        Act[A].Anim := AN_CLEAN;
        If Act[A].T >= 4 Then
        Begin
          Lot[CurLot].Obj[O].Dirt := 0; Lot[CurLot].Obj[O].Wear := 0;
          ObjDirty(O); MarkVisited(A, O); Act[A].St := 1;
        End;
      End;
    AK_REPAIR :
      Begin
        Act[A].Anim := AN_REPAIR;
        If Act[A].T >= 6 Then
        Begin
          Lot[CurLot].Obj[O].St := 0; Lot[CurLot].Obj[O].Wear := 0; Lot[CurLot].Obj[O].Spare := 0;
          ObjDirty(O); MarkVisited(A, O);
          PostNote('Le r'#130'parateur a r'#130'par'#130' : ' + ObName[T] + '.', C_GREEN);
          Act[A].St := 1;
        End;
      End;
    AK_FIREM :
      Begin
        Act[A].Anim := AN_CLEAN;
        If Act[A].T >= 3 Then Begin FireOut(O); Act[A].St := 1; End;
      End;
    AK_BURGLAR :
      Begin
        Act[A].Anim := AN_CLEAN;
        If Act[A].T >= 4 Then
        Begin
          Ev.BurgT := T; Ev.BurgX := Lot[CurLot].Obj[O].X; Ev.BurgY := Lot[CurLot].Obj[O].Y; Ev.BurgR := Lot[CurLot].Obj[O].R;
          DelObj(O);
          Act[A].Hold := HO_GIFT;
          SvcLeave(A);
          FamEvent(ME_BURGLAR, EV_BURGLAR, -1);
        End;
      End;
    AK_BAILIFF :
      Begin
        Act[A].Anim := AN_TALK;
        If Act[A].T >= 2 Then
        Begin
          V := MaxI(10, ObPrice[T] * 6 Div 10);
          Act[A].Dur := Act[A].Dur + V;
          PostNote('L''huissier saisit : ' + ObName[T] + ' (' + VStr(V) + ').', C_RED);
          DelObj(O);
          Act[A].St := 1;
          If (CurFam >= 0) And (Act[A].Dur >= Fam[CurFam].Bills) Then
          Begin
            PostNote('La dette de ' + VStr(Fam[CurFam].Bills) + ' est couverte. L''huissier s''en va.', C_TEXT);
            Fam[CurFam].Bills := 0; Fam[CurFam].BillDays := 0; FX[CurFam].RemDay := 0;
            K := FindT(OB_MAILBOX);
            If K >= 0 Then Begin Lot[CurLot].Obj[K].Spare := 0; ObjDirty(K); End;
            SvcLeave(A);
          End;
        End;
      End;
    AK_NANNY :
      Begin
        Act[A].Anim := AN_TALK;
        For K := 0 To MAXACT - 1 Do
          If IsViv(K) And (Act[K].Kind = AK_FAM) And (Act[K].Away = 0) Then
          Begin
            P := Act[K].P;
            If Per[P].Stage > AG_ENFANT Then Continue;
            NeedAdd(P, N_FAIM, 60); NeedAdd(P, N_HYGIENE, 50); NeedAdd(P, N_SOCIAL, 50); NeedAdd(P, N_DIVERT, 30);
            If Per[P].Need[N_VESSIE] < 2000 Then NeedAdd(P, N_VESSIE, 3000);
            PX[P].NegMin := MaxI(0, PX[P].NegMin - 5);
          End;
        If Act[A].Ok <= -2 Then
        Begin
          K := -2 - Act[A].Ok;
          If (K >= 0) And (K < MAXACT) And (Act[K].Used <> 0) Then FaceTo(A, Act[K].X, Act[K].Y);
        End;
        If Act[A].T >= 20 Then Act[A].St := 1;
      End;
    AK_POLICE :
      Begin
        K := -2 - Act[A].Ok;
        If (K >= 0) And (K < MAXACT) And (Act[K].Used <> 0) And (Act[K].Kind = AK_BURGLAR) And (Act[K].St < 30) Then
        Begin
          If AbsI(Act[K].X - Act[A].X) + AbsI(Act[K].Y - Act[A].Y) <= 2 * QT Then Arrest(A, K)
          Else Act[A].St := 1;
        End
        Else Act[A].St := 1;
      End;
  End;
End;

{ la Faucheuse : elle reste un moment, salue, puis s'en va par la rue }
Procedure ReaperStep(A : LongInt);
Begin
  Case Act[A].St Of
    40 :
      Begin
        Act[A].Anim := AN_STAND;
        Inc(Act[A].T);
        If Act[A].T = 60 Then Act[A].Anim := AN_WAVE;
        If Act[A].T >= 90 Then
        Begin
          Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, Act[A].X, CURBY - 10);
          AddWp(A, (LW + 6) * QT, CURBY - 10);
          Act[A].St := 41;
        End;
      End;
    41 : If WpStep(A) Then Act[A].Used := 0;
  End;
End;

{ le fantome : il flotte pres de sa tombe et fait peur aux vivants }
Procedure GhostStep(A : LongInt);
Var I, X, Y, K, B, P, D : LongInt;
Begin
  Act[A].Z := 18 + (ISin((Act[A].AnimT * 16) And 1023) * 6) Div 16384;
  If WpStep(A) Then
  Begin
    Act[A].NWp := 0; Act[A].IWp := 0;
    I := Act[A].Goal;
    X := Clamp(I Mod LW + Rnd(7) - 3, 1, LW - 2); Y := Clamp(I Div LW + Rnd(7) - 3, 1, LH - 2);
    AddWp(A, X * QT + QT Div 2, Y * QT + QT Div 2);
  End;
  Act[A].Anim := AN_WALK;
  If Act[A].AnimT Mod 25 <> 0 Then Exit;
  D := Act[A].P;
  For K := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(K) Or (Act[K].Away <> 0) Or (ALv[K] <> 0) Then Continue;
    P := Act[K].P;
    If (PY[P].Scared <> 0) Or (Per[P].Stage < AG_BAMBIN) Then Continue;
    If (Act[K].NQ > 0) And ((Act[K].QK[0] = IX_SLEEP) Or (Act[K].QK[0] = IX_NAP)) And (Act[K].St >= 3) Then Continue;
    If AbsI(Act[K].X - Act[A].X) + AbsI(Act[K].Y - Act[A].Y) > 3 * QT Then Continue;
    { la frayeur : les besoins se dechainent (sans violence) }
    PY[P].Scared := 1;
    NeedAdd(P, N_VESSIE, -3000); NeedAdd(P, N_ENERGIE, -1000); NeedAdd(P, N_CONFORT, -2000); NeedAdd(P, N_DIVERT, -1000);
    Act[K].Anim := AN_ANGRY;
    Bubble(K, 1, IC_CLOUD, IC_ANGRY, 120, 0);
    FloatText(K, 'Un fant'#147'me !', C_WHITE);
    PlaySnd(SN_ANGRY);
    If Not HasMemory(P, ME_GHOST) Then AddMemory(P, ME_GHOST, D);
    AspEvent(P, EV_GHOST, -1);
    PostNote(Per[P].First + ' a vu le fant'#147'me de ' + Per[D].First + ' !', C_PINK);
    If (AccDeath <> 0) And (Per[P].Stage = AG_AINE) And Chance(25) Then PY[P].DieQ := DC_FRIGHT;
  End;
End;

{ un pas d'un personnage de service (au rez-de-chaussee) }
Procedure SvcStep(A : LongInt);
Var V, G, K, B : LongInt;
Begin
  K := Act[A].Kind;
  If K = AK_REAPER Then Begin ReaperStep(A); Exit; End;
  If K = AK_GHOST Then Begin GhostStep(A); Exit; End;
  V := VehOf(A);
  If (V < 0) And (Act[A].Partner >= 0) And (Act[A].Partner < MAXACT) Then
    If Act[Act[A].Partner].Kind = K Then V := VehOf(Act[A].Partner);
  Case Act[A].St Of
    20 :
      Begin
        Act[A].Visible := 0;
        If V < 0 Then
        Begin
          Act[A].Visible := 1; Act[A].St := 21; Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, CurbX * QT + QT Div 2, CURBY);
          AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
        End
        Else If VSt[V] = 2 Then
        Begin
          Act[A].X := VX[V] + (A Mod 2) * 40 - 20; Act[A].Y := CURBY + 20; Act[A].Visible := 1;
          Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, CurbX * QT + QT Div 2, CURBY);
          AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
          Act[A].St := 21;
          PlaySnd(SN_DOOR);
        End;
      End;
    21 :
      If WpStep(A) Then
      Begin
        Act[A].NWp := 0; Act[A].IWp := 0; Act[A].St := 1; Act[A].Anim := AN_STAND;
        Case K Of
          AK_MAID : PostNote('La femme de m'#130'nage est arriv'#130'e.', C_TEXT);
          AK_GARDEN : PostNote('Le jardinier est arriv'#130'.', C_TEXT);
          AK_REPAIR : PostNote('Le r'#130'parateur est arriv'#130'.', C_TEXT);
          AK_NANNY : PostNote('La gardienne est arriv'#130'e : elle s''occupe des petits.', C_TEXT);
          AK_BAILIFF : PostNote('L''huissier est l'#133' : il va saisir des objets pour couvrir la dette.', C_RED);
        End;
      End;
    1 :
      Begin
        If SvcDone(A) Then Begin SvcLeave(A); Exit; End;
        G := SvcTarget(A);
        If G < 0 Then
        Begin
          If (K = AK_BAILIFF) And (CurFam >= 0) Then
          Begin
            PostNote('Il n''y a plus rien '#133' saisir : la dette est effac'#130'e.', C_TEXT);
            Fam[CurFam].Bills := 0; Fam[CurFam].BillDays := 0; FX[CurFam].RemDay := 0;
          End;
          If (K = AK_POLICE) And (Act[A].Partner < 0) Then PostNote('Le policier fait une ronde, puis repart.', C_TEXT);
          SvcLeave(A);
          Exit;
        End;
        If ATile(A) = G Then Act[A].PLen := 0
        Else If Not PathTo(A, G) Then
        Begin
          If Act[A].Ok >= 0 Then MarkVisited(A, Act[A].Ok);
          Inc(Act[A].Wait);
          If Act[A].Wait > 12 Then SvcLeave(A);
          Exit;
        End;
        Act[A].St := 2; Act[A].T := 0;
      End;
    2 :
      Begin
        If WalkStep(A) Then Begin Act[A].St := 3; Act[A].T := 0; Act[A].Anim := AN_STAND; End
        Else If K = AK_POLICE Then
        Begin
          { le voleur bouge : on recalcule le chemin de temps en temps }
          Inc(Act[A].T);
          If Act[A].T Mod 40 = 0 Then Act[A].St := 1;
          B := -2 - Act[A].Ok;
          If (B >= 0) And (B < MAXACT) And (Act[B].Used <> 0) And (Act[B].Kind = AK_BURGLAR) And (Act[B].St < 30) Then
            If AbsI(Act[B].X - Act[A].X) + AbsI(Act[B].Y - Act[A].Y) <= QT + QT Div 2 Then Arrest(A, B);
        End;
      End;
    3 :
      If MinuteTicked <> 0 Then Begin Inc(Act[A].T); SvcWork(A); End;
    8 :
      Begin
        Act[A].Ok := -1;
        G := (LH - 1) * LW + CurbX;
        If ATile(A) < 0 Then Act[A].PLen := 0
        Else If ATile(A) = G Then Act[A].PLen := 0
        Else If Not PathTo(A, G) Then Act[A].PLen := 0;
        Act[A].St := 9;
      End;
    9 :
      If WalkStep(A) Then
      Begin
        Act[A].NWp := 0; Act[A].IWp := 0;
        AddWp(A, CurbX * QT + QT Div 2, CURBY);
        If V >= 0 Then AddWp(A, VX[V], CURBY + 20)
        Else If K = AK_BURGLAR Then AddWp(A, (LW + 6) * QT, CURBY)
        Else AddWp(A, -5 * QT, CURBY);
        Act[A].St := 10;
      End;
    10 :
      If WpStep(A) Then
      Begin
        If (K = AK_BURGLAR) And (Act[A].Hold <> 0) And (Ev.BurgT > 0) Then
        Begin
          PostNote('Le cambrioleur s''est enfui avec : ' + ObName[Ev.BurgT] + ' (' + VStr(ObPrice[Ev.BurgT]) + ').', C_RED);
          Ev.BurgT := 0;
        End;
        Act[A].Visible := 0; Act[A].St := 11;
      End;
    11 :
      Begin
        { tout le monde est remonte : le vehicule repart }
        B := Act[A].Partner;
        If (B < 0) Or (B >= MAXACT) Or (Act[B].Used = 0) Or (Act[B].Kind <> K) Or (Act[B].St >= 11) Then
        Begin
          If V >= 0 Then Begin VSt[V] := 3; VT[V] := 0; End;
          Act[A].Used := 0;
          If (B >= 0) And (B < MAXACT) And (Act[B].Kind = K) And (Act[B].St >= 11) Then Act[B].Used := 0;
        End;
      End;
    30 :
      Begin
        { arrete : il suit le policier jusqu'a la voiture de police }
        B := Act[A].Partner;
        If (B < 0) Or (B >= MAXACT) Or (Act[B].Used = 0) Or (Act[B].Kind <> AK_POLICE) Then Begin Act[A].Used := 0; Exit; End;
        If Act[B].Visible = 0 Then Begin Act[A].Used := 0; Exit; End;
        Act[A].X := Act[B].X - 30; Act[A].Y := Act[B].Y - 10; Act[A].Dir := Act[B].Dir;
        Act[A].Anim := Act[B].Anim; Act[A].Moved := 1;
      End;
  End;
End;

{ ---- l'enlevement et le satellite : animations (chaque pas) ---- }
Procedure EventStep;
Var A, P, T, I, O : LongInt;
Begin
  { soucoupe }
  If Ev.AlienA >= 0 Then
  Begin
    A := Ev.AlienA;
    Inc(Ev.AlienT);
    T := Ev.AlienT;
    If (A < 0) Or (A >= MAXACT) Or (Act[A].Used = 0) Then Begin Ev.AlienA := -1; Ev.AlienT := 0; End
    Else If T < 1000 Then
    Begin
      { depart : le Viveo monte dans le faisceau }
      If T <= 60 Then Act[A].Anim := AN_WAVE;
      If (T > 60) And (T <= 240) Then Begin Act[A].Z := (T - 60) * 2; Act[A].Anim := AN_WAVE; End;
      If T = 240 Then
      Begin
        P := Act[A].P;
        While Act[A].NQ > 0 Do Begin Release(A); QPop(A); End;
        Release(A);
        Act[A].Z := 0; Act[A].Visible := 0; Act[A].Away := 1; Act[A].AwayKind := 30;
        If Minute < 6 * 60 Then Act[A].AwayEnd := Day * 1440 + 8 * 60 + Rnd(90)
        Else Act[A].AwayEnd := (Day + 1) * 1440 + 8 * 60 + Rnd(90);
        PostNote(Per[P].First + ' a '#130't'#130' enlev'#130 + FemE(P) + ' par une soucoupe volante ! Retour pr'#130'vu demain.', C_PINK);
        For I := 0 To MAXACT - 1 Do
          If IsViv(I) And (I <> A) And (Act[I].Away = 0) Then Bubble(I, 1, IC_QUEST, IC_STAR, 120, 0);
      End;
      If T >= 300 Then Begin Ev.AlienA := -1; Ev.AlienT := 0; End;
    End
    Else
    Begin
      { retour : le faisceau le redepose avec un souvenir }
      If T = 1060 Then Begin Act[A].Visible := 1; Act[A].Z := 360; Act[A].Away := 0; End;
      If (T > 1060) And (T <= 1240) Then Begin Act[A].Z := MaxI(0, 360 - (T - 1060) * 2); Act[A].Anim := AN_WAVE; End;
      If T = 1241 Then
      Begin
        P := Act[A].P;
        Act[A].Z := 0; Act[A].Anim := AN_JOY; Act[A].AwayKind := 0;
        I := FreeFloorTile(False, ATile(A));
        If I >= 0 Then
        Begin
          O := AddObj(OB_SOUVENIR, I Mod LW, I Div LW, 0);
          If O >= 0 Then Lot[CurLot].Obj[O].V := P + 1;
        End;
        AddMemory(P, ME_ALIEN, -1);
        AspEvent(P, EV_ALIEN, -1);
        NeedAdd(P, N_DIVERT, 3000);
        PostNote(Per[P].First + ' est revenu' + FemE(P) + ' avec un souvenir de l''espace !', C_PINK);
        PlaySnd(SN_HAPPY);
      End;
      If T >= 1300 Then Begin Ev.AlienA := -1; Ev.AlienT := 0; End;
    End;
  End;
  { satellite }
  If Ev.SatT > 0 Then
  Begin
    Inc(Ev.SatT);
    If Ev.SatT = 90 Then
    Begin
      I := (Ev.SatY Div QT) * LW + Ev.SatX Div QT;
      PlaySnd(SN_DEMO);
      A := Ev.SatA;
      If (A >= 0) And (A < MAXACT) And IsViv(A) And (Act[A].Away = 0) And (AccDeath <> 0) And
         (AbsI(Act[A].X - Ev.SatX) + AbsI(Act[A].Y - Ev.SatY) < QT) Then
      Begin
        P := Act[A].P;
        KillViveo(P, DC_SAT);
      End
      Else If (A >= 0) And (A < MAXACT) And IsViv(A) Then
      Begin
        PostNote('Un morceau de satellite tombe juste '#133' c'#147't'#130' de ' + Per[Act[A].P].First + ' !', C_ORANGE);
        Bubble(A, 1, IC_STAR, IC_QUEST, 120, 0);
        AspEvent(Act[A].P, EV_ACCIDENT, -1);
      End
      Else PostNote('Un morceau de satellite est tomb'#130' dans le jardin !', C_ORANGE);
      If (I >= 0) And (I < NTL) Then
      Begin
        If OccT[I] <> 0 Then I := FreeFloorTile(False, I);
        If I >= 0 Then Dummy := AddObj(OB_SATDEB, I Mod LW, I Div LW, 0);
      End;
    End;
    If Ev.SatT >= 140 Then Ev.SatT := 0;
  End;
End;

{ ---- les morts accidentelles en attente (au rez-de-chaussee) ---- }
Procedure DeathQueue;
Var A, P, C : LongInt;
Begin
  For A := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(A) Then Continue;
    P := Act[A].P;
    If PY[P].DieQ = 0 Then Continue;
    C := PY[P].DieQ; PY[P].DieQ := 0;
    If AccDeath = 0 Then Continue;
    ClSt[A] := 0;
    KillViveo(P, C);
  End;
End;

{ ---- sante : maladie (hygiene), faim prolongee, piscine ---- }
Procedure HealthMinute;
Var A, P, K : LongInt;
Begin
  For A := 0 To MAXACT - 1 Do
  Begin
    If Not IsViv(A) Or (Act[A].Away <> 0) Then Continue;
    P := Act[A].P;
    If Per[P].Stage = AG_BEBE Then Continue;
    K := -1;
    If Act[A].NQ > 0 Then K := Act[A].QK[0];
    { maladie }
    If PY[P].Ill = 0 Then
    Begin
      If (Per[P].Need[N_HYGIENE] < 1500) And (Rnd(700) = 0) Then
      Begin
        PY[P].Ill := 1; PY[P].IllMin := 0; PY[P].Rest := 0;
        PostNote(Per[P].First + ' est malade (manque d''hygi'#138'ne) : repos au lit, ou l''h'#147'pital.', C_RED);
        AddMemory(P, ME_ILL, -1);
        AspEvent(P, EV_ILL, -1);
        Bubble(A, 1, IC_BOTTLE, IC_CLOUD, 120, 0);
      End;
    End
    Else
    Begin
      Inc(PY[P].IllMin);
      NeedAdd(P, N_ENERGIE, -6); NeedAdd(P, N_CONFORT, -4); NeedAdd(P, N_DIVERT, -3);
      If ((K = IX_SLEEP) Or (K = IX_NAP)) And (Act[A].St = 3) Then Inc(PY[P].Rest);
      If (Act[A].BubT <= 0) And (Rnd(120) = 0) Then
      Begin
        Bubble(A, 1, IC_BOTTLE, IC_CLOUD, 80, 0);
        FloatText(A, 'Atchoum !', C_GREEN);
      End;
      If PY[P].Rest >= 360 Then
      Begin
        PY[P].Ill := 0;
        PostNote(Per[P].First + ' est gu'#130'ri' + FemE(P) + ' gr'#131'ce au repos.', C_GREEN);
      End
      Else If PY[P].IllMin >= 3 * 1440 Then
      Begin
        PY[P].Ill := 0;
        If AccDeath <> 0 Then PY[P].DieQ := DC_ILL
        Else PostNote(Per[P].First + ' a fini par gu'#130'rir, mais il '#130'tait temps.', C_TEXT);
      End
      Else If PY[P].IllMin = 2 * 1440 Then
        PostNote(Per[P].First + ' est tr'#138's malade : il faut se soigner (lit ou h'#147'pital) !', C_RED);
    End;
    { faim prolongee }
    If Per[P].Need[N_FAIM] < 2000 Then
    Begin
      Inc(PY[P].Starve);
      If PY[P].Starve = 720 Then
      Begin
        If AccDeath <> 0 Then PostNote(Per[P].First + ' va mourir de faim : il faut manger !', C_RED)
        Else PostNote(Per[P].First + ' est affam'#130 + FemE(P) + ' : il faut manger !', C_RED);
      End;
      If (PY[P].Starve >= 1440) And (AccDeath <> 0) And (Per[P].Stage >= AG_ENFANT) Then PY[P].DieQ := DC_HUNGER;
    End
    Else PY[P].Starve := MaxI(0, PY[P].Starve - 5);
  End;
End;

{ une echelle touche-t-elle la piscine ? }
Function PoolLadder(O : LongInt) : Boolean;
Var K, X, Y, W, H : LongInt;
Begin
  PoolLadder := False;
  If (O < 0) Or (O >= Lot[CurLot].NObj) Then Exit;
  ObjDims(OB_POOL, Lot[CurLot].Obj[O].R, W, H);
  X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = OB_LADDER Then
      If (Lot[CurLot].Obj[K].X >= X - 1) And (Lot[CurLot].Obj[K].X <= X + W) And (Lot[CurLot].Obj[K].Y >= Y - 1) And
         (Lot[CurLot].Obj[K].Y <= Y + H) Then PoolLadder := True;
End;

{ chaque minute d'une action de la phase 2b (et du sommeil) }
Procedure Use2bMinute(A, K, O : LongInt);
Var P, T : LongInt;
Begin
  P := Act[A].P;
  If P < 0 Then Exit;
  T := 0;
  If (O >= 0) And (O < Lot[CurLot].NObj) Then T := Lot[CurLot].Obj[O].T;
  Case K Of
    IX_SWIM :
      If Not PoolLadder(O) Then
      Begin
        { pas d'echelle : impossible de sortir de l'eau }
        If PY[P].Trapped = 0 Then
        Begin
          PY[P].Trapped := 1;
          PostNote(Per[P].First + ' ne trouve pas d'''#130'chelle pour sortir de la piscine !', C_RED);
        End;
        If PY[P].Trapped = 1 Then
        Begin
          Act[A].Cancel := 0;
          If Act[A].T >= Act[A].Dur - 2 Then Act[A].T := Act[A].Dur - 3;
          NeedAdd(P, N_ENERGIE, -60);
          If (Act[A].BubT <= 0) And (Rnd(8) = 0) Then Bubble(A, 1, IC_QUEST, IC_ANGRY, 60, 0);
          If Per[P].Need[N_ENERGIE] < 500 Then
          Begin
            If AccDeath <> 0 Then Begin PY[P].DieQ := DC_DROWN; PY[P].Trapped := 0; End
            Else
            Begin
              PY[P].Trapped := 2;
              Act[A].Cancel := 1;
              PostNote(Per[P].First + ' est rep'#136'ch'#130 + FemE(P) + ' par un voisin, '#130'puis'#130 + FemE(P) + '. Il faut une '#130'chelle !', C_RED);
              AspEvent(P, EV_ACCIDENT, -1);
            End;
          End;
        End;
      End;
    IX_HEAL : If PY[P].Ill <> 0 Then PY[P].Rest := PY[P].Rest + 6;
    IX_EXHIB : If T = OB_SCULPT Then GainSkill(A, P, SK_CREATIV, 10);
  End;
End;

{ fin d'une action de la phase 2b ; vrai si l'action continue }
Function Use2bDone(A, K, O : LongInt) : Boolean;
Var P, T, R : LongInt;
Begin
  Use2bDone := False;
  P := Act[A].P;
  If P < 0 Then Exit;
  T := 0;
  If (O >= 0) And (O < Lot[CurLot].NObj) Then T := Lot[CurLot].Obj[O].T;
  Case K Of
    IX_EXTING :
      If T = OB_FIRE Then
      Begin
        R := 65 + Per[P].Skill[SK_MECA] * 5 + Per[P].Skill[SK_PHYSIQUE] * 2;
        If (ForceEv <> 0) Or (Rnd(100) < R) Then
        Begin
          Release(A);
          FireOut(O);
          FloatText(A, 'Feu '#130'teint !', C_GREEN);
          GainSkill(A, P, SK_MECA, 30);
          PanicT[A] := 0;
        End
        Else FloatText(A, 'Le feu reprend !', C_RED);
      End;
    IX_SWIM :
      Begin
        If PY[P].Trapped = 2 Then
        Begin
          Act[A].Anim := AN_FAINT; Act[A].T := 0;
        End;
        PY[P].Trapped := 0;
      End;
    IX_HEAL :
      If PY[P].Ill <> 0 Then
      Begin
        If Pays(80) Then
        Begin
          PY[P].Ill := 0; PY[P].IllMin := 0;
          FloatText(A, '-80 V$', C_RED);
          PostNote(Per[P].First + ' est soign'#130 + FemE(P) + ' '#133' l''h'#147'pital (80 V$).', C_GREEN);
        End;
      End
      Else
      Begin
        NeedAdd(P, N_ENERGIE, 1500);
        FloatText(A, 'En pleine forme', C_GREEN);
      End;
    IX_EXHIB :
      Begin
        AspEvent(P, EV_MUSEUM, -1);
        NeedAdd(P, N_DIVERT, 800);
      End;
    IX_EATOUT :
      If Pays(15) Then
      Begin
        FloatText(A, '-15 V$', C_RED);
        NeedAdd(P, N_FAIM, 4000);
        AspEvent(P, EV_CAFE, -1);
        PlaySnd(SN_EAT);
      End;
    IX_PICNIC : NeedAdd(P, N_FAIM, 1500);
    IX_CALL : DoCall(Act[A].QT[0], A);
    IX_MEDIT :
      Begin
        If PX[P].Mourn > 0 Then Dec(PX[P].Mourn);
        Bubble(A, 2, IC_SUN, IC_HEART, 80, 1);
      End;
  End;
End;

{ ---- le ramassage des cendres (nettoyer) ---- }

{ ---- chaque minute de jeu ---- }
Procedure EventMinute;
Var A, P, K, O, M, I, N, B, F, C : LongInt;
Begin
  If CurLot < 0 Then Exit;
  M := Minute; F := CurFam;
  DeathQueue;
  HealthMinute;
  FireMinute;
  For A := 0 To MAXACT - 1 Do If (PanicT[A] > 0) And (Ev.FireOn = 0) Then PanicT[A] := 0;
  { la soucoupe ramene le Viveo enleve }
  For A := 0 To MAXACT - 1 Do
    If (Act[A].Used <> 0) And (Act[A].Kind = AK_FAM) And (Act[A].Away <> 0) And (Act[A].AwayKind = 30) And
       (MinAbs >= Act[A].AwayEnd) And (Ev.AlienA < 0) And OnHome Then
    Begin
      I := FreeFloorTile(False, (LH - 3) * LW + CurbX);
      If I < 0 Then I := (LH - 1) * LW + CurbX;
      TileC(I, Act[A].X, Act[A].Y);
      ALv[A] := 0;
      Ev.AlienA := A; Ev.AlienT := 1000;
      PostNote('La soucoupe revient !', C_PINK);
    End;
  { les fantomes : la nuit, pres de leur tombe }
  If (M = 23 * 60) And (Ev.GhostDay <> Day) Then
  Begin
    Ev.GhostDay := Day;
    For O := 0 To Lot[CurLot].NObj - 1 Do
    Begin
      If (Lot[CurLot].Obj[O].T <> OB_GRAVE) And (Lot[CurLot].Obj[O].T <> OB_URN) Then Continue;
      If Not GraveRestless(O) Or Not Chance(2) Then Continue;
      P := Lot[CurLot].Obj[O].V - 1;
      B := SpawnNpc(AK_GHOST);
      If B < 0 Then Continue;
      Act[B].P := P; Act[B].Speed := 3; Act[B].St := 0;
      Act[B].X := Lot[CurLot].Obj[O].X * QT + QT Div 2; Act[B].Y := Lot[CurLot].Obj[O].Y * QT + QT + QT Div 2;
      Act[B].Goal := Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X;
      ALv[B] := 0;
      PostNote('Une silhouette p'#131'le flotte pr'#138's de la tombe de ' + Per[P].First + '...', C_PINK);
    End;
  End;
  If M = 5 * 60 Then
  Begin
    For A := 0 To MAXACT - 1 Do If (Act[A].Used <> 0) And (Act[A].Kind = AK_GHOST) Then Act[A].Used := 0;
    For P := 0 To MAXP - 1 Do PY[P].Scared := 0;
  End;
  If Not OnHome Then Exit;
  { factures : rappel, puis l'huissier }
  If Fam[F].Bills = 0 Then FX[F].RemDay := 0;
  If (M = 9 * 60) And (Fam[F].Bills > 0) Then
  Begin
    If (Fam[F].BillDays >= 3) And (FX[F].RemDay = 0) Then
    Begin
      FX[F].RemDay := Day + 1;
      PostNote('Rappel : ' + VStr(Fam[F].Bills) + ' de factures impay'#130'es. Sans paiement, l''huissier viendra.', C_RED);
      PlaySnd(SN_MAIL);
      K := FindT(OB_MAILBOX);
      If K >= 0 Then Begin Lot[CurLot].Obj[K].Spare := 1; ObjDirty(K); End;
    End;
  End;
  If (M = 11 * 60) And (Fam[F].Bills > 0) And (Fam[F].BillDays >= 7) And (FX[F].BailDay <> Day + 1) And
     (KindHere(AK_BAILIFF) < 0) Then
  Begin
    FX[F].BailDay := Day + 1;
    B := SvcSpawn(AK_BAILIFF, VK_VAN);
    If B >= 0 Then
    Begin
      Act[B].Dur := 0;
      PostNote('L''huissier arrive : les factures sont impay'#130'es depuis ' + IStr(Fam[F].BillDays) + ' jours.', C_RED);
      FamEvent(ME_SEIZE, EV_BAILIFF, -1);
    End;
  End;
  { services quotidiens }
  If (M = 10 * 60) And (FX[F].Maid <> 0) And (FX[F].MaidDay <> Day + 1) And (KindHere(AK_MAID) < 0) Then
  Begin
    FX[F].MaidDay := Day + 1;
    If Pays(60) Then B := SvcSpawn(AK_MAID, VK_VAN) Else FX[F].Maid := 0;
  End;
  If (M = 14 * 60) And (FX[F].Garden <> 0) And (FX[F].GardDay <> Day + 1) And (KindHere(AK_GARDEN) < 0) Then
  Begin
    FX[F].GardDay := Day + 1;
    If Pays(40) Then B := SvcSpawn(AK_GARDEN, VK_VAN) Else FX[F].Garden := 0;
  End;
  If (M Mod 10 = 0) And (FX[F].Nanny <> 0) And (KindHere(AK_NANNY) < 0) And (FamHere(AG_ADULTE) < 0) Then
  Begin
    N := 0;
    For A := 0 To MAXACT - 1 Do
      If IsViv(A) And (Act[A].Kind = AK_FAM) And (Act[A].Away = 0) Then
        If Per[Act[A].P].Stage <= AG_ENFANT Then Inc(N);
    If N > 0 Then
    Begin
      C := 0;
      If FX[F].NannyDay <> Day + 1 Then C := 50;
      If (C = 0) Or Pays(C) Then
      Begin
        FX[F].NannyDay := Day + 1;
        B := SvcSpawn(AK_NANNY, -1);
        If B >= 0 Then Act[B].AwayEnd := MinAbs + 12 * 60;
      End
      Else FX[F].Nanny := 0;
    End;
  End;
  { fuite d'eau (une fois par jour au plus) }
  If Ev.LeakDay <> Day Then
  Begin
    If M = 0 Then Ev.LeakMin := 8 * 60 + Rnd(12 * 60);
    If (M = Ev.LeakMin) And Chance(8) Then
    Begin
      Ev.LeakDay := Day;
      N := 0; B := -1;
      For O := 0 To Lot[CurLot].NObj - 1 Do
        If ((Lot[CurLot].Obj[O].T = OB_TOILET) Or (Lot[CurLot].Obj[O].T = OB_SHOWER)) And (Lot[CurLot].Obj[O].St = 0) Then
        Begin
          Inc(N);
          If Rnd(N) = 0 Then B := O;
        End;
      If B >= 0 Then
      Begin
        Lot[CurLot].Obj[B].St := 1; Lot[CurLot].Obj[B].Spare := 2;
        ObjDirty(B);
        I := FrontTile(CurLot, B, 0);
        If (I >= 0) And (OccT[I] = 0) Then Dummy := AddObj(OB_PUDDLE, I Mod LW, I Div LW, 0);
        PostNote('Fuite d''eau : ' + ObName[Lot[CurLot].Obj[B].T] + ' fuit ! R'#130'parez-le ou appelez le r'#130'parateur.', C_RED);
        PlaySnd(SN_WATER);
        FamEvent(0, EV_BROKE, -1);
      End;
    End;
  End;
  { la fuite mouille le sol toutes les 45 minutes }
  If M Mod 45 = 0 Then
    For O := 0 To Lot[CurLot].NObj - 1 Do
      If (Lot[CurLot].Obj[O].St <> 0) And (Lot[CurLot].Obj[O].Spare = 2) And (CountT(OB_PUDDLE) < 6) Then
      Begin
        I := FrontTile(CurLot, O, 0);
        If I >= 0 Then I := FreeFloorTile(True, I);
        If (I >= 0) And (OccT[I] = 0) Then Dummy := AddObj(OB_PUDDLE, I Mod LW, I Div LW, 0);
      End;
  { panne de television (usure ou mauvais jour) }
  If (M = 20 * 60) And (Ev.TvDay <> Day) And Chance(15) Then
  Begin
    Ev.TvDay := Day;
    O := FindT(OB_TV);
    If (O >= 0) And (Lot[CurLot].Obj[O].St = 0) Then
    Begin
      Lot[CurLot].Obj[O].St := 1; ObjDirty(O);
      PostNote('La t'#130'l'#130'vision est en panne. R'#130'parez-la ou appelez le r'#130'parateur.', C_RED);
      FamEvent(0, EV_BROKE, -1);
    End;
  End;
  { cambriolage : la nuit (entre 1 h et 4 h), une fois par jour au plus }
  If (M >= 60) And (M < 4 * 60) And (M Mod 20 = 0) And (Ev.BurgDay <> Day) And (KindHere(AK_BURGLAR) < 0) And
     Chance(40) Then
  Begin
    Ev.BurgDay := Day;
    B := SvcSpawn(AK_BURGLAR, -1);
    If B >= 0 Then Begin Ev.BurgA := B; Ev.BurgT := 0; Ev.PolA := -1; End;
  End;
  { le cambrioleur entre : l'alarme sonne ; ou quelqu'un d'eveille le voit }
  B := Ev.BurgA;
  If (B >= 0) And (B < MAXACT) And (Act[B].Used <> 0) And (Act[B].Kind = AK_BURGLAR) And (Act[B].St < 30) Then
  Begin
    I := ATile(B);
    If (Ev.PolA < 0) And (I >= 0) Then
    Begin
      If (RoomOf[I] <> 0) And (FindT(OB_ALARM) >= 0) Then
      Begin
        PostNote('L''alarme sonne ! Un cambrioleur est dans la maison. La police est pr'#130'venue.', C_RED);
        PlaySnd(SN_ERR);
        CallPolice;
      End
      Else
        For A := 0 To MAXACT - 1 Do
          If IsViv(A) And (Act[A].Kind = AK_FAM) And (Act[A].Away = 0) And (ALv[A] = 0) And (Ev.PolA < 0) Then
          Begin
            P := Act[A].P;
            If Per[P].Stage < AG_ADO Then Continue;
            If (Act[A].NQ > 0) And ((Act[A].QK[0] = IX_SLEEP) Or (Act[A].QK[0] = IX_NAP)) Then Continue;
            If AbsI(Act[A].X - Act[B].X) + AbsI(Act[A].Y - Act[B].Y) > 6 * QT Then Continue;
            PostNote(Per[P].First + ' surprend un cambrioleur et appelle la police !', C_RED);
            Bubble(A, 1, IC_QUEST, IC_ANGRY, 120, 0);
            CallPolice;
          End;
    End;
  End
  Else Ev.BurgA := -1;
  { prime au travail (19 h) }
  If (M = 19 * 60) And (Ev.BonusDay <> Day) Then
  Begin
    Ev.BonusDay := Day;
    For A := 0 To MAXACT - 1 Do
    Begin
      If Not IsViv(A) Or (Act[A].Kind <> AK_FAM) Or (Act[A].Away <> 0) Then Continue;
      P := Act[A].P;
      C := Per[P].Career;
      If (C >= NCAR) Or (C = CA_ECOLE) Or (LastWork[A] <> Day) Or (Per[P].Perf < 30) Then Continue;
      If Not Chance(10) Then Continue;
      N := MaxI(50, Salary(C, Per[P].Level));
      Fam[F].Funds := Fam[F].Funds + N; Fam[F].Earned := Fam[F].Earned + N;
      FloatText(A, '+' + NStr(N) + ' V$', C_MONEY);
      PostNote('Prime ! ' + Per[P].First + ' re'#135'oit ' + VStr(N) + ' pour son excellent travail.', C_GREEN);
      AddMemory(P, ME_BONUS, -1);
      AspEvent(P, EV_BONUS, -1);
      PlaySnd(SN_COIN);
    End;
  End;
  { visite inattendue d'un voisin (de 11 h a 18 h) }
  If (M >= 11 * 60) And (M <= 18 * 60) And (M Mod 30 = 0) And (Ev.VisitDay <> Day) And (VisitorCount = 0) And Chance(16) Then
  Begin
    Ev.VisitDay := Day;
    A := FamHere(AG_ADO);
    If A >= 0 Then
    Begin
      P := Act[A].P; B := -1;
      For K := 0 To MAXP - 1 Do
        If (Per[K].Used <> 0) And (Per[K].Alive <> 0) And (Per[K].Fam >= 0) And (Per[K].Fam <> F) And
           (Per[K].Stage >= AG_ADO) And (ActOf(K) < 0) Then
          If Fam[Per[K].Fam].Lot >= 0 Then
            If (B < 0) Or (Hash(K, Day, 3) Mod 7 > Hash(B, Day, 3) Mod 7) Then B := K;
      If B >= 0 Then
      Begin
        I := ActorFor(B, AK_VISIT);
        If I >= 0 Then
        Begin
          Act[I].X := CurbX * QT + QT Div 2; Act[I].Y := (LH - 1) * QT + QT Div 2;
          Act[I].AwayEnd := MinAbs + 150; Act[I].Idle := 20; ALv[I] := 0;
          Meet(P, B);
          AspEvent(P, EV_INVITE, -1);
          PostNote('Visite inattendue : ' + PName(B) + ', du ' + Lot[Fam[Per[B].Fam].Lot].Adresse + ', sonne '#133' la porte.', C_TEXT);
          PlaySnd(SN_CHIME);
        End;
      End;
    End;
  End;
  { satellite (tres rare, de jour, dehors) }
  If (M >= 9 * 60) And (M < 19 * 60) And (Ev.SatT = 0) And (Ev.AlienA < 0) And
     (((ForceEv = 0) And (Rnd(40000) = 0)) Or (ForceEv = 4)) Then
  Begin
    B := -1;
    For A := 0 To MAXACT - 1 Do
      If IsViv(A) And (Act[A].Away = 0) And (ALv[A] = 0) And (ATile(A) >= 0) Then
        If RoomOf[ATile(A)] = 0 Then B := A;
    Ev.SatA := B;
    If B >= 0 Then Begin Ev.SatX := Act[B].X; Ev.SatY := Act[B].Y; End
    Else Begin Ev.SatX := (4 + Rnd(12)) * QT + QT Div 2; Ev.SatY := (2 + Rnd(4)) * QT + QT Div 2; End;
    Ev.SatT := 1;
    PlaySnd(SN_HORN);
  End;
End;

{ ==================================================================== }
{ Partie 12 : l'intelligence artificielle des Viveos                     }
{ ==================================================================== }
{ Quand un Viveo n'a plus rien a faire (file vide), il decide seul selon
  le cycle en six etapes du cahier :
    1. Mise a jour des besoins       (MajBesoins, chaque minute)
    2. Analyse de la situation       (AnalyseSituation)
    3. Recherche des actions possibles (RechercheActions)
    4. Calcul des priorites           (CalculPriorites)
    5. Selection de la meilleure action (SelectionAction)
    6. Deplacement et execution       (DeplacementExecution, chaque pas)
  Priorite d'une action : P = U + I + A - D - R
    U utilite : gain de besoins, pondere par l'urgence (un besoin bas
      compte beaucoup plus : 1 + (100 - v)^2 / 600) ;
    I interet : personnalite (cinq axes) et aspiration ;
    A ambiance : beaute de la piece ou se trouve l'objet ;
    D distance : longueur du chemin (Dijkstra depuis le Viveo) ;
    R risque : objet sale, cuisine ratee, refus social, travail proche.
  En autonomie libre, le Viveo tire au sort parmi les trois meilleures
  actions (poids 3, 2, 1) ; en autonomie moyenne il prend la meilleure
  si elle repond a un besoin ; sans autonomie il n'agit que pour un
  besoin critique. Un seul Viveo decide par pas (temps borne). La
  fenetre "Pensees du Viveo" montre le classement et la decision. }

Const
  MAXCAND = 96;

Var
  CN : LongInt;
  CK, CO, CT, CU, CI, CA, CD, CR, CP : Array[0..MAXCAND - 1] Of LongInt;
  SitWork, SitNight, SitLow, SitLowV, AiRR, AiCount : LongInt;
  RBCache : Array[0..63] Of LongInt;
  RBOk : Array[0..63] Of Boolean;

Function Urgency(V : LongInt) : LongInt;     { x100 }
Begin
  Urgency := 100 + (100 - V) * (100 - V) Div 6;
End;

{ ---- etape 2 ---- }
Procedure AnalyseSituation(A : LongInt);
Var P, K, C, St : LongInt;
Begin
  P := Act[A].P;
  SitLow := -1; SitLowV := 101;
  For K := 0 To NNEED - 2 Do
    If NeedV(P, K) < SitLowV Then Begin SitLowV := NeedV(P, K); SitLow := K; End;
  { minutes avant le depart au travail (999 : pas aujourd'hui) }
  SitWork := 999;
  C := Per[P].Career;
  If (C < NCAR) And (LastWork[A] <> Day) And ((CarDays[C] And (1 Shl (Day Mod 7))) <> 0) Then
  Begin
    St := WorkCallMin(C);
    If St >= Minute Then SitWork := St - Minute;
  End;
  SitNight := 0;
  If (Minute >= 22 * 60) Or (Minute < 6 * 60) Then SitNight := 1;
  For K := 0 To 63 Do RBOk[K] := False;
End;

Procedure AddCand(K, O, Tg, D : LongInt);
Begin
  If CN >= MAXCAND Then Exit;
  CK[CN] := K; CO[CN] := O; CT[CN] := Tg; CD[CN] := D;
  CU[CN] := 0; CI[CN] := 0; CA[CN] := 0; CR[CN] := 0; CP[CN] := 0;
  Inc(CN);
End;

{ ---- etape 3 ---- }
Procedure RechercheActions(A : LongInt);
Var P, O, T, J, K, G, B, Pb, Kt, Sb, Sh, Se, Ds, Lv0 : LongInt; Plates : Boolean;

{ objets du niveau actif ; Base : numero ajoute (autre etage), Extra :
  distance de l'escalier }
Procedure ScanObjs(Base, Extra : LongInt);
Begin
  For O := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[O].T;
    If T = 0 Then Continue;
    For J := 0 To 3 Do
    Begin
      Case J Of
        0 : K := ObIx1[T];
        1 : K := ObIx2[T];
        2 : K := ObIx3[T];
      Else
        K := ObIx4[T];
      End;
      If K = 0 Then Continue;
      If Not AgeOk(K, Per[P].Stage) Then Continue;
      If (K = IX_REPAIR) <> (Lot[CurLot].Obj[O].St <> 0) Then Continue;
      If (T = OB_CRIB) <> (Per[P].Stage <= AG_BAMBIN) Then If (K = IX_NAP) Or (K = IX_SLEEP) Then Continue;
      If Per[P].Stage = AG_BAMBIN Then If (K = IX_TOILET) And (PX[P].Potty < 100) Then Continue;
      If (K = IX_TRYBABY) Or (K = IX_WEDDING) Or (K = IX_ADOPT) Or (K = IX_CAKE) And (PX[P].BDay = 0) Then Continue;
      If (K = IX_HOMEW) And (PX[P].Homew = 0) Then Continue;
      If (K = IX_MOURN) And (PX[P].Mourn = 0) And Not GraveRestless(O) Then Continue;
      If (K = IX_INVITE) And ((NeedV(P, N_SOCIAL) > 45) Or (Act[A].Kind <> AK_FAM) Or (VisitorCount >= 2) Or (Minute > 20 * 60) Or (Minute < 9 * 60)) Then Continue;
      If Act[A].Kind = AK_VISIT Then
        If (K = IX_BILLS) Or (K = IX_PIZZA) Or (K = IX_JOBPC) Or (K = IX_NEWS) Or (K = IX_SELLART) Or (K = IX_INVITE) Then Continue;
      Case K Of
        IX_CLEAN : If (T <> OB_PUDDLE) And (T <> OB_ASH) And (Lot[CurLot].Obj[O].Dirt < 40) Then Continue;
        IX_TRASH : If Lot[CurLot].Obj[O].V < 6 Then Continue;
        IX_BILLS : If (Fam[CurFam].Bills = 0) Or (Lot[CurLot].Obj[O].Spare = 0) Then Continue;
        IX_SELLART : If Lot[CurLot].Obj[O].V < 100 Then Continue;
        IX_PAINT : If Lot[CurLot].Obj[O].V >= 100 Then Continue;
        IX_DISHES : If (T <> OB_PLATE) Then Continue;
        IX_JOBPC, IX_NEWS :
          If Per[P].Stage = AG_ADO Then Begin If PX[P].PtJob <> 0 Then Continue; End
          Else If (Per[P].Career < NCAR) Or (Per[P].Stage <> AG_ADULTE) Then Continue;
        IX_PIZZA : If (NeedV(P, N_FAIM) > 45) Or (Fam[CurFam].Funds < 300) Or (PizzaAt > 0) Then Continue;
        IX_COOK : If T = OB_STOVE Then Continue;
        IX_STARS : If NightLevel < 4 Then Continue;
        IX_ADMIRE : If (T = OB_TREE) Or (T = OB_FLOWERS) Then If Rnd(3) <> 0 Then Continue;
      End;
      If (K <> IX_ADMIRE) And (FreeSlot(O, A) < 0) Then Continue;
      If (K = IX_CALL) Or (K = IX_GOHOME) Then Continue;
      If (K = IX_EXTING) And (Per[P].Stage < AG_ADO) Then Continue;
      G := BestAccess(A, O);
      If G < 0 Then Continue;
      AddCand(K, O + Base, -1, DistM[G] + Extra);
    End;
  End;
End;

Begin
  CN := 0;
  P := Act[A].P;
  If ATile(A) < 0 Then Exit;
  DistFrom(CurLot, ATile(A));
  Plates := False;
  For O := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[O].T = OB_PLATE Then Plates := True;
  ScanObjs(0, 0);
  { l'autre etage, par l'escalier (le detour compte dans la distance) }
  If (Up[CurLot].Has <> 0) And StairEnds(CurLot, Sb, Sh) And (Act[A].Kind = AK_FAM) Then
  Begin
    Lv0 := CurLv;
    If Lv0 = 0 Then Se := Sb Else Se := Sh;
    Ds := DistM[Se];
    If Ds < 999999 Then
    Begin
      SwLevel(1 - Lv0);
      If Lv0 = 0 Then Se := Sh Else Se := Sb;
      DistFrom(CurLot, Se);
      ScanObjs(1000 * (2 - Lv0), Ds + 60);
      SwLevel(Lv0);
      DistFrom(CurLot, ATile(A));
    End;
  End;
  { interactions sociales avec les Viveos presents }
  For B := 0 To MAXACT - 1 Do
  Begin
    If (B = A) Or (Act[B].Used = 0) Or (Act[B].Away <> 0) Or (Act[B].P < 0) Or (Act[B].Engaged <> 0) Or Not IsViv(B) Then Continue;
    If (ATile(B) < 0) Or (ALv[B] <> ALv[A]) Or (ClSt[B] <> 0) Then Continue;
    Kt := -1;
    If Act[B].NQ > 0 Then Kt := Act[B].QK[0];
    If (Kt = IX_SLEEP) Or (Kt = IX_NAP) Or (Kt = IX_TOILET) Or (Kt = IX_SHOWER) Or (Kt = IX_BATH) Or IsSoc(Kt) Or
       (Act[B].Anim = AN_FAINT) Then Continue;
    Pb := Act[B].P;
    G := DistM[ATile(B)];
    If G >= 999999 Then
    Begin
      { la case de B est occupee (siege) : distance a vol d'oiseau }
      G := (AbsI(Act[B].X - Act[A].X) + AbsI(Act[B].Y - Act[A].Y)) * 10 Div QT;
    End;
    { les petits : soins et apprentissages ; le bambin babille }
    If (Per[Pb].Stage <= AG_BAMBIN) Or (Per[P].Stage = AG_BAMBIN) Then
    Begin
      If Per[P].Stage >= AG_ADO Then
      Begin
        If NeedV(Pb, N_FAIM) < 55 Then AddCand(IX_FEED, -1, B, G);
        If (NeedV(Pb, N_HYGIENE) < 55) And ((Per[Pb].Stage = AG_BEBE) Or (PX[Pb].Potty < 100)) Then AddCand(IX_CHANGE, -1, B, G);
        If (Per[Pb].Stage = AG_BEBE) And ((NeedV(Pb, N_SOCIAL) < 55) Or (NeedV(Pb, N_ENERGIE) < 45)) Then AddCand(IX_ROCK, -1, B, G);
        If Per[Pb].Stage = AG_BAMBIN Then
        Begin
          If PX[Pb].Walk < 100 Then AddCand(IX_TWALK, -1, B, G)
          Else If PX[Pb].Talk < 100 Then AddCand(IX_TTALK, -1, B, G)
          Else If PX[Pb].Potty < 100 Then AddCand(IX_TPOTTY, -1, B, G);
        End;
      End;
      If (Per[Pb].Stage = AG_BAMBIN) Or ((Per[P].Stage = AG_BAMBIN) And (Per[Pb].Stage > AG_BEBE)) Then AddCand(IX_TALK, -1, B, G);
      Continue;
    End;
    If Not Knows(P, Pb) Then AddCand(IX_GREET, -1, B, G)
    Else
    Begin
      AddCand(IX_TALK, -1, B, G);
      If Per[P].Pers[P_JOUEUR] >= 4 Then AddCand(IX_JOKE, -1, B, G);
      If RelD[P, Pb] >= 10 Then AddCand(IX_COMPL, -1, B, G);
      If (Mood(Pb) < 35) And (RelD[P, Pb] >= 0) Then AddCand(IX_COMFORT, -1, B, G);
      If (LoveOf(P, Pb) >= LV_LOVE) And (LoveOf(P, Pb) <= LV_MARRIED) And AgeOk(IX_KISS, Per[P].Stage) And RomOk(P, Pb, IX_KISS) Then AddCand(IX_KISS, -1, B, G);
      If (LoveOf(P, Pb) <= LV_CRUSH) And (RelD[P, Pb] >= 30) And AgeOk(IX_FLIRT, Per[P].Stage) And RomOk(P, Pb, IX_FLIRT) And
         (LoverOf(P) < 0) Then AddCand(IX_FLIRT, -1, B, G);
      If (LoveOf(P, Pb) >= LV_CRUSH) And (LoveOf(P, Pb) <= LV_MARRIED) And AgeOk(IX_HOLD, Per[P].Stage) And RomOk(P, Pb, IX_HOLD) Then AddCand(IX_HOLD, -1, B, G);
      If (RelD[P, Pb] < -30) And (Per[P].Pers[P_GENTIL] <= 4) Then AddCand(IX_ARGUE, -1, B, G);
    End;
  End;
  AddCand(IX_IDLE, -1, -1, 0);
End;

{ gain (points) du besoin N par l'interaction K sur toute sa duree }
Function NeedGain(P, K, N : LongInt) : LongInt;
Var G : LongInt;
Begin
  G := 0;
  If IxNeed1[K] = N Then
  Begin
    If ((K = IX_SLEEP) Or (K = IX_NAP)) Then G := IxRate1[K] * IxDur[K] Div 100
    Else G := IxRate1[K] * MaxI(1, IxDur[K]) Div 10;
  End;
  If IxNeed2[K] = N Then G := G + IxRate2[K] * MaxI(1, IxDur[K]) Div 10;
  If (K = IX_COOK) And (N = N_FAIM) Then G := 80;
  If (K = IX_SNACK) And (N = N_FAIM) Then G := 18;
  If (K = IX_EATPIZ) And (N = N_FAIM) Then G := 50;
  If (K = IX_COOK) And (N = N_CONFORT) Then G := 10;
  If (K = IX_TV) And (N = N_CONFORT) Then G := 15;
  G := MinI(G, 100 - NeedV(P, N));
  If G < 0 Then G := 0;
  NeedGain := G;
End;

{ ---- etape 4 ---- }
Procedure CalculPriorites(A : LongInt);
Var J, K, P, N, U, I, Ax, T, O, R, Rm, Tl, Pb, C : LongInt;
Begin
  P := Act[A].P;
  C := Per[P].Career;
  For J := 0 To CN - 1 Do
  Begin
    K := CK[J]; O := CO[J];
    { U : besoins }
    U := 0;
    For N := 0 To NNEED - 2 Do
      U := U + NeedGain(P, K, N) * Urgency(NeedV(P, N)) * NeedWeight[N] Div 400;
    { social : la cible aussi y gagne (on aime faire plaisir) }
    If IsSoc(K) And Not Negative(K) Then U := U + 4;
    If IxSkill[K] >= 0 Then
    Begin
      U := U + 6;
      If (C < NCAR) And ((IxSkill[K] = CarSk1[C]) Or (IxSkill[K] = CarSk2[C])) Then U := U + 8;
    End;
    Case K Of
      IX_CLEAN, IX_DISHES, IX_TRASH : U := U + 10 + Per[P].Pers[P_SOIGNEUX] * 2;
      IX_REPAIR : U := U + 18;
      IX_BILLS : U := U + 14 + Fam[CurFam].BillDays * 6;
      IX_JOBPC, IX_NEWS : U := U + 30;
      IX_SELLART : U := U + 25;
      IX_IDLE : U := 3;
      IX_HOMEW : U := U + 22 + Per[P].Pers[P_SOIGNEUX] * 2;
      IX_CAKE : U := U + 40;
      IX_MOURN : U := U + 12;
      IX_INVITE : U := U + 10;
      IX_FEED : U := U + 15 + (100 - NeedV(Act[CT[J]].P, N_FAIM)) Div 2 + Per[P].Pers[P_GENTIL];
      IX_CHANGE : U := U + 12 + (100 - NeedV(Act[CT[J]].P, N_HYGIENE)) Div 2 + Per[P].Pers[P_SOIGNEUX];
      IX_ROCK : U := U + 8 + (100 - NeedV(Act[CT[J]].P, N_SOCIAL)) Div 3 + Per[P].Pers[P_GENTIL];
      IX_TWALK, IX_TTALK, IX_TPOTTY : U := U + 10 + Per[P].Pers[P_GENTIL];
      IX_FLIRT, IX_HOLD : U := U + 4;
      IX_EXTING : U := U + 150;
      { cuisine brulee (plus de refrigerateur) : on commande une pizza }
      IX_PIZZA : If FindT(OB_FRIDGE) < 0 Then U := U + 30 + (100 - NeedV(P, N_FAIM));
      IX_HEAL : If PY[P].Ill <> 0 Then U := U + 60 Else U := U - 200;
      IX_EATOUT : If Fam[CurFam].Funds < 15 Then U := U - 200 Else U := U + 6;
      IX_MEDIT : U := U + 4;
      IX_SWIM : If NeedV(P, N_ENERGIE) < 40 Then U := U - 60;
    End;
    { I : interet (personnalite, aspiration) }
    I := 0;
    For Ax := 0 To NPERS - 1 Do I := I + IxPers[K, Ax] * (Per[P].Pers[Ax] - 5);
    I := I + IxAsp[K, Per[P].Asp Mod NASP] * 2;
    { A : ambiance de la piece }
    Ax := 0;
    If (O >= 0) And (O < MAXOBJ) And (Lot[CurLot].Obj[O].T <> 0) Then
    Begin
      Tl := ObjTile(CurLot, O, 0);
      Rm := RoomOf[Tl];
      If Not RBOk[Rm] Then Begin RBCache[Rm] := RoomBeauty(CurLot, Rm); RBOk[Rm] := True; End;
      Ax := RBCache[Rm] Div 12;
    End;
    { R : risques }
    R := 0;
    If (O >= 0) And (O < MAXOBJ) And (Lot[CurLot].Obj[O].T <> 0) Then
    Begin
      T := Lot[CurLot].Obj[O].T;
      If (K <> IX_CLEAN) Then R := R + Lot[CurLot].Obj[O].Dirt Div 12;
      If (T = OB_SOFA) And (K = IX_NAP) Then R := R + 2;
    End;
    If K = IX_COOK Then R := R + MaxI(0, 3 - Per[P].Skill[SK_CUISINE]) * 2;
    If K = IX_PIZZA Then R := R + 6;
    If IsSoc(K) And (CT[J] >= 0) Then
    Begin
      Pb := Act[CT[J]].P;
      R := R + (100 - AcceptChance(P, Pb, K)) Div 6;
      If Negative(K) Then R := R + 8 - (5 - Per[P].Pers[P_GENTIL]) * 2;
    End;
    { travail bientot : rien de long }
    If SitWork < 999 Then
      If IxDur[K] > SitWork Then R := R + 40;
    { la nuit, on evite les loisirs bruyants quand on est fatigue }
    If (SitNight <> 0) And (K <> IX_SLEEP) And (NeedV(P, N_ENERGIE) < 50) And (IxNeed1[K] = N_DIVERT) Then R := R + 10;
    If (K = IX_SLEEP) And (SitNight = 0) And (NeedV(P, N_ENERGIE) > 35) Then R := R + 20;
    CU[J] := U; CI[J] := I; CA[J] := Ax; CR[J] := R;
    CP[J] := U + I + Ax - CD[J] * 3 Div 20 - R;
  End;
End;

{ ---- etape 5 ---- }
Procedure SelectionAction(A : LongInt);
Var Ord : Array[0..MAXCAND - 1] Of LongInt;
    J, K, Tmp, N, W, Pick, P, Best : LongInt; Ok : Boolean;
Begin
  P := Act[A].P;
  For J := 0 To CN - 1 Do Ord[J] := J;
  { tri par priorite decroissante (selection simple : CN <= 96) }
  For J := 0 To CN - 2 Do
  Begin
    Best := J;
    For K := J + 1 To CN - 1 Do If CP[Ord[K]] > CP[Ord[Best]] Then Best := K;
    Tmp := Ord[J]; Ord[J] := Ord[Best]; Ord[Best] := Tmp;
  End;
  { diagnostic : les dix premieres }
  N := MinI(10, CN);
  Act[A].DecN := N;
  For J := 0 To N - 1 Do
  Begin
    K := Ord[J];
    Act[A].DecK[J] := CK[K]; Act[A].DecO[J] := CO[K]; Act[A].DecS[J] := Clamp(CP[K], -9999, 9999);
    Act[A].DecU[J] := Clamp(CU[K], -9999, 9999); Act[A].DecI[J] := Clamp(CI[K], -9999, 9999);
    Act[A].DecA[J] := Clamp(CA[K], -9999, 9999); Act[A].DecD[J] := Clamp(CD[K] * 3 Div 20, -9999, 9999);
    Act[A].DecR[J] := Clamp(CR[K], -9999, 9999);
    If IsSoc(CK[K]) Then Act[A].DecO[J] := -2 - CT[K];
  End;
  Act[A].DecPick := -1;
  If CN = 0 Then Exit;
  Pick := 0;
  Ok := CP[Ord[0]] > 0;
  Case AutoLevel Of
    0 : Ok := Ok And (SitLowV < 20) And (CU[Ord[0]] > 8);
    1 : Ok := Ok And (CU[Ord[0]] > 8);
  Else
    Begin
      { libre : tirage parmi les trois meilleures (3, 2, 1) }
      W := 3;
      If (CN >= 2) And (CP[Ord[1]] > 0) And (CP[Ord[1]] * 10 >= CP[Ord[0]] * 7) Then W := W + 2;
      If (CN >= 3) And (CP[Ord[2]] > 0) And (CP[Ord[2]] * 10 >= CP[Ord[0]] * 7) And (W = 5) Then W := W + 1;
      J := Rnd(W);
      If J >= 5 Then Pick := 2 Else If J >= 3 Then Pick := 1 Else Pick := 0;
    End;
  End;
  If Not Ok Then
  Begin
    Act[A].Idle := 0;
    Exit;
  End;
  K := Ord[Pick];
  Act[A].DecPick := Pick;
  Dummy := LongInt(QPush(A, CK[K], CO[K], CT[K], 1));
  Act[A].Idle := 0;
End;

{ un tour d'IA : un seul Viveo par pas }
Procedure AiTurn;
Var J, A : LongInt;
Begin
  For J := 1 To MAXACT Do
  Begin
    A := (AiRR + J) Mod MAXACT;
    If Not IsViv(A) Or (Act[A].Away <> 0) Or (Act[A].NQ > 0) Then Continue;
    If Per[Act[A].P].Stage = AG_BEBE Then Continue;
    If (Act[A].Engaged <> 0) Or (Act[A].Anim = AN_FAINT) Or (Act[A].IWp < Act[A].NWp) Then Continue;
    If Act[A].Idle < 12 Then Continue;
    { le visiteur qui s'en va ne choisit plus rien (sinon il ne part jamais) }
    If (Act[A].Kind = AK_VISIT) And (VisLeave[A] <> 0) Then Continue;
    AiRR := A;
    SwLevel(ALv[A]);
    AnalyseSituation(A);
    RechercheActions(A);
    CalculPriorites(A);
    SelectionAction(A);
    Inc(AiCount);
    Exit;
  End;
End;

{ une action autonome de loisir est interrompue si un besoin devient
  critique }
Procedure CriticalCheck(A : LongInt);
Var P, K, N : LongInt;
Begin
  P := Act[A].P;
  If (Act[A].NQ = 0) Or (Act[A].QA[0] = 0) Or (Act[A].Cancel <> 0) Then Exit;
  K := Act[A].QK[0];
  If (K = IX_WORK) Or (K = IX_SCHOOL) Then Exit;
  For N := 0 To NNEED - 2 Do
    If (NeedV(P, N) < 12) And (IxNeed1[EffK(A)] <> N) And (IxNeed2[EffK(A)] <> N) Then
      If Not ((K = IX_COOK) And (N = N_FAIM)) Then
      Begin
        Act[A].Cancel := 1;
        Exit;
      End;
End;

{ ==================================================================== }
{ Partie 12 bis : le pas de simulation, entree sur un terrain            }
{ ==================================================================== }

Procedure SimStep;
Var A : LongInt;
Begin
  MinuteTicked := 0;
  Inc(SubStep);
  If SubStep >= SUBMIN Then
  Begin
    SubStep := 0;
    Inc(Minute);
    MinuteTicked := 1;
    If Minute >= 1440 Then Begin Minute := 0; SwLevel(0); NewDay; End;
  End;
  If MinuteTicked <> 0 Then
  Begin
    For A := 0 To MAXACT - 1 Do
      If IsViv(A) Then
      Begin
        SwLevel(ALv[A]);
        MajBesoins(A);
        If Per[Act[A].P].Stage >= AG_BAMBIN Then AccidentCheck(A);
        CriticalCheck(A);
      End;
    SwLevel(0);
    WorkMinute;
    DailyEvents;
    LifeMinute;
    EventMinute;
  End;
  For A := 0 To MAXACT - 1 Do
  Begin
    If Act[A].Used = 0 Then Continue;
    If Act[A].BubT > 0 Then Dec(Act[A].BubT);
    If Act[A].FlT > 0 Then Dec(Act[A].FlT);
    Inc(Act[A].AnimT);
    If Not IsViv(A) Then Begin SwLevel(0); NpcStep(A); Continue; End;
    If Act[A].Away <> 0 Then Continue;
    SwLevel(ALv[A]);
    If Act[A].IWp < Act[A].NWp Then
    Begin
      If WpStep(A) Then Begin Act[A].NWp := 0; Act[A].IWp := 0; Act[A].Anim := AN_STAND; End;
      Continue;
    End;
    If LevelGate(A) Then Continue;
    DeplacementExecution(A);
  End;
  SwLevel(0);
  VehStep;
  EventStep;
  TripCtrl;
  AiTurn;
  SwLevel(ViewLv);
End;

{ entree de la famille F sur son terrain L }
Procedure EnterLot(L, F : LongInt);
Var P, A, K, I, J, C, S, E : LongInt;
Begin
  { le terrain quitte revient au rez-de-chaussee (son etage dans Up) }
  SwLevel(0);
  CurLot := L; CurFam := F; CurLv := 0; ViewLv := 0; UnLift := 0;
  If F >= 0 Then Fam[F].Played := 1;
  FillChar(Act, SizeOf(Act), 0);
  For K := 0 To NVEH - 1 Do VSt[K] := 0;
  For K := 0 To MAXACT - 1 Do
  Begin
    LastWork[K] := -1; AgeFx[K] := 0; PtGo[K] := 0; VisLeave[K] := 0; UniTm[K] := 0;
    ALv[K] := 0; ClSt[K] := 0; ClT[K] := 0; ClDn[K] := 0; PanicT[K] := 0;
  End;
  For K := 0 To Lot[L].NObj - 1 Do Begin Lot[L].Obj[K].Res := 0; Lot[L].Obj[K].Res2 := 0; End;
  For K := 0 To Up[L].NObj - 1 Do Begin Up[L].Obj[K].Res := 0; Up[L].Obj[K].Res2 := 0; End;
  { l'etage d'abord (occupation, pieces), puis le rez-de-chaussee }
  SwLevel(1);
  BuildOcc(L);
  FindRooms(L);
  SwLevel(0);
  BuildOcc(L);
  FindRooms(L);
  FindCurb;
  NewsDay := -1; MailDone := -1; PizzaAt := 0;
  BillDay0 := Day;
  A := 0;
  If F >= 0 Then
    For P := 0 To MAXP - 1 Do
      If (Per[P].Used <> 0) And (Per[P].Alive <> 0) And (Per[P].Fam = F) And (A < MAXACT - 3) And
         Not ((Lot[L].Kind = LK_COMMU) And (Per[P].Stage = AG_BEBE)) Then
      Begin
        Act[A].Used := 1; Act[A].Kind := AK_FAM; Act[A].P := P; Act[A].Visible := 1;
        Act[A].UseO := -1; Act[A].Partner := -1;
        If Per[P].Stage <= AG_ENFANT Then Act[A].Speed := 7 Else Act[A].Speed := 8;
        { une case libre dans la maison }
        I := -1;
        For J := 0 To 200 Do
        Begin
          K := Hash(P, J, Day) Mod (LW * LH);
          If (OccT[K] = 0) And (RoomOf[K] <> 0) Then Begin I := K; Break; End;
        End;
        If I < 0 Then I := (LH - 1) * LW + CurbX;
        TileC(I, Act[A].X, Act[A].Y);
        Act[A].Dir := Rnd(4) * 256;
        { deja au travail ? }
        C := Per[P].Career;
        If (C < NCAR) And ((CarDays[C] And (1 Shl (Day Mod 7))) <> 0) Then
        Begin
          S := WorkStartMin(C); E := (CarStart[C] + CarHours[C]) * 60;
          If (Minute >= S) And (Minute < E) Then
          Begin
            Act[A].Away := 1; Act[A].Visible := 0; Act[A].AwayEnd := Day * 1440 + E; Act[A].AwayKind := C;
            Act[A].Partner := 60; LastWork[A] := Day;
          End
          Else If Minute >= WorkCallMin(C) Then LastWork[A] := Day;
        End;
        ActSpeed(A);
        If (Per[P].Stage = AG_BEBE) And (Act[A].Away = 0) Then PutInCrib(A);
        Inc(A);
      End;
  { desirs et craintes de depart }
  For A := 0 To MAXACT - 1 Do
    If (Act[A].Used <> 0) And (Act[A].P >= 0) Then
    Begin
      P := Act[A].P;
      If (Per[P].Wants[0] Or Per[P].Wants[1] Or Per[P].Wants[2] Or Per[P].Wants[3]) = 0 Then RefreshAsp(P, True);
    End;
  SelA := 0;
  While (SelA < MAXACT - 1) And ((Act[SelA].Used = 0) Or (Act[SelA].Away <> 0)) Do Inc(SelA);
  If Act[SelA].Used = 0 Then SelA := 0;
  EvReset;
  BgFull := True;
End;

{ ==================================================================== }
{ Partie 12 ter : sorties en ville (terrains communautaires)           }
{ ==================================================================== }
{ Viveo -> Sortir en ville... : la famille presente (sauf le bebe, garde
  par la gardienne) part pour un terrain communautaire : cafe du Coin,
  parc des Tilleuls, chapelle, hopital, musee, ecole. Trois moyens : la
  voiture (taxi jaune, 30 V$), l'autobus de ville (ligne 7
  Centre-ville, 3 V$ par personne, il s'arrete a l'abribus) et le metro
  (4 V$ par personne : on marche jusqu'a l'entree de metro au bout de la
  rue). Chaque voyageur suit l'action IX_GOHOME sans objet (TripStep) :
  l'allee, le trottoir, puis le vehicule. Quand tout le monde est a bord
  (TripCtrl), le vehicule part ; a la fin du trajet, le terrain de
  destination est charge (EnterLot) et les voyageurs descendent. Sur le
  terrain communautaire, des Viveos des familles non jouees se
  promenent aussi (citadins, en visiteurs) et le temps continue. On
  rentre par le menu (Viveo -> Rentrer a la maison), ou en cliquant sur
  l'abribus ou sur l'entree de metro. }

Var
  TripPer : Array[0..MAXACT - 1] Of LongInt;      { voyageurs (numeros de Viveo) }

Procedure CenterOnW(X, Y : LongInt); Forward;

{ les citadins : des Viveos des familles non jouees }
Procedure Townies(N : LongInt);
Var K, B, I, C, S, T : LongInt;
Begin
  C := 0;
  S := Hash(Day, Minute, 7) Mod MAXP;
  For K := 0 To MAXP - 1 Do
  Begin
    If C >= N Then Break;
    B := (K + S) Mod MAXP;
    If (Per[B].Used = 0) Or (Per[B].Alive = 0) Or (Per[B].Fam = CurFam) Or (Per[B].Stage < AG_ENFANT) Or
       (ActOf(B) >= 0) Then Continue;
    I := ActorFor(B, AK_VISIT);
    If I < 0 Then Break;
    T := FreeFloorTile(False, -1);
    If T >= 0 Then TileC(T, Act[I].X, Act[I].Y);
    Act[I].X := Act[I].X + (C - 1) * QT;
    If ATile(I) < 0 Then TileC(T, Act[I].X, Act[I].Y);
    Act[I].AwayEnd := MinAbs + 120 + Rnd(240); Act[I].Idle := 12 + C * 5;
    ALv[I] := 0; ClSt[I] := 0;
    Inc(C);
  End;
End;

{ depart : paiement, file des voyageurs, vehicule }
Procedure StartTrip(Dest, Mode : LongInt);
Var A, N, P, C, B, First : LongInt;
Begin
  If (CurFam < 0) Or (CurLot < 0) Or (Dest < 0) Or (Dest >= NLOT) Then Exit;
  If Ev.TripSt <> 0 Then Begin PostNote('Un d'#130'part est d'#130'j'#133' en cours.', C_RED); Exit; End;
  If Dest = CurLot Then Begin PostNote('Vous y '#136'tes d'#130'j'#133'.', C_TEXT); Exit; End;
  N := 0; B := 0;
  For A := 0 To MAXACT - 1 Do
    If IsViv(A) And (Act[A].Kind = AK_FAM) And (Act[A].Away = 0) Then
    Begin
      If Per[Act[A].P].Stage >= AG_BAMBIN Then Inc(N) Else Inc(B);
    End;
  If N = 0 Then Begin PostNote('Personne n''est l'#133' pour partir.', C_RED); Exit; End;
  If Mode = TR_CAR Then C := TrPrice[TR_CAR] Else C := TrPrice[Mode] * N;
  If (B > 0) And OnHome Then C := C + 50;
  If Not Pays(C) Then Exit;
  If (B > 0) And OnHome Then PostNote('La gardienne garde le b'#130'b'#130' pendant la sortie (50 V$).', C_TEXT);
  Ev.TripSt := 1; Ev.TripDest := Dest; Ev.TripMode := Mode; Ev.TripT := 0; Ev.TripVeh := -1;
  First := -1;
  For A := 0 To MAXACT - 1 Do
  Begin
    TripIn[A] := 0;
    If Not IsViv(A) Or (Act[A].Kind <> AK_FAM) Or (Act[A].Away <> 0) Then Continue;
    P := Act[A].P;
    If Per[P].Stage < AG_BAMBIN Then Continue;
    If Act[A].Anim = AN_FAINT Then Act[A].Anim := AN_STAND;
    QFront(A, IX_GOHOME, -1, -1, 0);
    TripIn[A] := 1;
    If First < 0 Then First := A;
  End;
  If Mode = TR_CAR Then CallVeh(First, VK_TAXI, 1)
  Else If Mode = TR_BUS Then CallVeh(First, VK_CITY, 1);
  If Mode <> TR_METRO Then Ev.TripVeh := VehOf(First);
  If Dest = Fam[CurFam].Lot Then PostNote('Retour '#133' la maison (' + TrWord[Mode] + ').', C_TEXT)
  Else PostNote('D'#130'part pour : ' + Lot[Dest].Name + ' (' + TrWord[Mode] + ').', C_TEXT);
  If Mode = TR_BUS Then PlaySnd(SN_HORN);
End;

{ un voyageur : l'allee, le trottoir, le vehicule (ou le metro) }
Procedure TripStep(A : LongInt);
Var G, V : LongInt;
Begin
  { a bord : il attend la fin du trajet (TripArrive) }
  If (TripIn[A] = 2) And (Ev.TripSt = 2) Then Begin Act[A].Visible := 0; Exit; End;
  If (Ev.TripSt <> 1) Or (TripIn[A] = 0) Then Begin TripIn[A] := 0; QPop(A); Exit; End;
  If (Act[A].Cancel <> 0) And (Act[A].St < 6) Then
  Begin
    TripIn[A] := 0; Act[A].NWp := 0; Act[A].IWp := 0; QPop(A);
    Exit;
  End;
  V := Ev.TripVeh;
  Case Act[A].St Of
    0 :
      Begin
        Release(A);
        Act[A].Z := 0;
        G := (LH - 1) * LW + CurbX;
        If ATile(A) = G Then Act[A].PLen := 0
        Else If Not PathTo(A, G) Then Begin TileC(G, Act[A].X, Act[A].Y); Act[A].PLen := 0; End;
        Act[A].St := 1;
      End;
    1 :
      If WalkStep(A) Then
      Begin
        Act[A].NWp := 0; Act[A].IWp := 0;
        AddWp(A, CurbX * QT + QT Div 2 + (A Mod 3) * 24 - 24, CURBY);
        Act[A].St := 5;
      End;
    5 :
      If WpStep(A) Then
      Begin
        Act[A].Anim := AN_STAND;
        If Ev.TripMode = TR_METRO Then
        Begin
          Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, -4 * QT, CURBY);
          Act[A].St := 6;
        End
        Else If (V >= 0) And (VSt[V] = 2) Then
        Begin
          Act[A].NWp := 0; Act[A].IWp := 0;
          AddWp(A, VX[V], CURBY + 20);
          Act[A].St := 6;
        End;
      End;
    6 :
      If WpStep(A) Then
      Begin
        Act[A].Visible := 0; TripIn[A] := 2; Act[A].St := 7; Act[A].Anim := AN_STAND;
        PlaySnd(SN_DOOR);
      End;
  End;
End;

{ arrivee : le terrain de destination, les voyageurs descendent }
Procedure TripArrive;
Var Ps : Array[0..MAXACT - 1] Of LongInt; N, A, K, Dest, Md, I, V, X, Y, A0, P : LongInt; Home : Boolean;
Begin
  N := 0;
  For A := 0 To MAXACT - 1 Do
    If (TripIn[A] = 2) And (Act[A].Used <> 0) And (Act[A].P >= 0) Then Begin Ps[N] := Act[A].P; Inc(N); End;
  Dest := Ev.TripDest; Md := Ev.TripMode;
  Ev.TripSt := 0;
  If (N = 0) Or (CurFam < 0) Then Exit;
  Home := Dest = Fam[CurFam].Lot;
  EnterLot(Dest, CurFam);
  For K := 0 To N - 1 Do TripPer[K] := Ps[K];
  V := -1;
  A0 := ActOf(Ps[0]);
  If (Md <> TR_METRO) And (A0 >= 0) Then
  Begin
    If Md = TR_CAR Then CallVeh(A0, VK_TAXI, 1) Else CallVeh(A0, VK_CITY, 1);
    V := VehOf(A0);
    If V >= 0 Then Begin VX[V] := VStop[V]; VSt[V] := 5; VT[V] := 0; End;
  End;
  I := FindT(OB_METRO);
  For K := 0 To N - 1 Do
  Begin
    A := ActOf(Ps[K]);
    If A < 0 Then Continue;
    While Act[A].NQ > 0 Do QPop(A);
    Act[A].St := 0; Act[A].Away := 0; Act[A].Visible := 1; Act[A].Z := 0; ALv[A] := 0;
    If V >= 0 Then Begin X := VX[V] + K * 16 - 30; Y := CURBY + 20; End
    Else If (Md = TR_METRO) And (I >= 0) Then
    Begin
      X := Lot[CurLot].Obj[I].X * QT + QT + K * 12; Y := CURBY + 10;
    End
    Else Begin X := -2 * QT - K * 40; Y := CURBY; End;
    Act[A].X := X; Act[A].Y := Y;
    Act[A].NWp := 0; Act[A].IWp := 0;
    AddWp(A, CurbX * QT + QT Div 2 + (K Mod 3) * 20 - 20, CURBY);
    AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
    Act[A].Idle := 10 + K * 4;
  End;
  If Home Then
  Begin
    PostNote('De retour '#133' la maison.', C_TEXT);
    For A := 0 To MAXACT - 1 Do
      If IsViv(A) And (Act[A].Kind = AK_FAM) Then
        If Per[Act[A].P].Stage = AG_BEBE Then
        Begin
          P := Act[A].P;
          For K := 0 To NNEED - 2 Do If Per[P].Need[K] < 7000 Then Per[P].Need[K] := 7000;
        End;
  End
  Else
  Begin
    Townies(3);
    For K := 0 To N - 1 Do
    Begin
      AddMemory(Ps[K], ME_OUTING, Dest);
      AspEvent(Ps[K], EV_OUTING, -1);
    End;
    PostNote('Arriv'#130'e : ' + Lot[Dest].Name + '. Pour rentrer : menu Viv'#130'o.', C_TEXT);
  End;
  CenterOnW(CurbX * QT, (LH - 4) * QT);
  PlaySnd(SN_DOOR);
End;

{ chaque pas : tout le monde est-il a bord ? le trajet est-il fini ? }
Procedure TripCtrl;
Var A, N, B, V : LongInt;
Begin
  If Ev.TripSt = 0 Then Exit;
  V := Ev.TripVeh;
  If Ev.TripSt = 1 Then
  Begin
    N := 0; B := 0;
    For A := 0 To MAXACT - 1 Do
    Begin
      If TripIn[A] = 0 Then Continue;
      If (Act[A].Used = 0) Or ((TripIn[A] = 1) And ((Act[A].NQ = 0) Or (Act[A].QK[0] <> IX_GOHOME))) And
         (Act[A].Cancel = 0) And (Act[A].St = 0) And (Ev.TripT > 50) Then
      Begin
        TripIn[A] := 0; Continue;
      End;
      Inc(N);
      If TripIn[A] = 2 Then Inc(B);
    End;
    Inc(Ev.TripT);
    If N = 0 Then
    Begin
      Ev.TripSt := 0;
      If (V >= 0) And (VSt[V] <> 0) Then Begin VSt[V] := 3; VT[V] := 0; End;
      PostNote('La sortie est annul'#130'e.', C_TEXT);
      Exit;
    End;
    If B = N Then
    Begin
      If (V >= 0) And (VSt[V] <> 0) Then Begin VSt[V] := 3; VT[V] := 0; End;
      Ev.TripSt := 2; Ev.TripT := 0;
    End;
    Exit;
  End;
  Inc(Ev.TripT);
  If ((Ev.TripMode = TR_METRO) And (Ev.TripT > 40)) Or ((Ev.TripMode <> TR_METRO) And ((V < 0) Or (VSt[V] = 0))) Then
    TripArrive;
End;

{ menus de la sortie (ouverts par les commandes du menu Viveo) }
Procedure GoHomeVia(Mode : LongInt);
Begin
  If (CurFam < 0) Or (Fam[CurFam].Lot < 0) Then Exit;
  If OnHome Then Begin PostNote('La famille est d'#130'j'#133' '#133' la maison.', C_TEXT); Exit; End;
  StartTrip(Fam[CurFam].Lot, Mode);
End;

{ ==================================================================== }
{ Partie 14 : le dessin des objets                                      }
{ ==================================================================== }
{ Chaque objet est construit de boites, de panneaux, de cylindres et de
  boules en coordonnees locales (unites : 16 par case ; l'avant de
  l'objet est le cote +y local). Le meme code dessine l'objet dans la
  maison (canevas du terrain), le fantome du mode Achat (ecran, teinte)
  et les vignettes du catalogue. }

{ hauteur du dessus des surfaces (assiette, pizza) }
Function SurfZ(T : LongInt) : LongInt;
Begin
  Case T Of
    OB_TABLE : SurfZ := 13;
    OB_COUNTER, OB_KSINK : SurfZ := 14;
    OB_DESK : SurfZ := 12;
    OB_COFFEE : SurfZ := 7;
    OB_NIGHT : SurfZ := 10;
    OB_DRESSER : SurfZ := 16;
  Else
    SurfZ := 0;
  End;
End;

Procedure Legs4(X1, Y1, X2, Y2, H, W, Rp, S : LongInt);
Begin
  OBoxS(X1, Y1, 0, X1 + W, Y1 + W, H, Rp, S);
  OBoxS(X2 - W, Y1, 0, X2, Y1 + W, H, Rp, S);
  OBoxS(X1, Y2 - W, 0, X1 + W, Y2, H, Rp, S);
  OBoxS(X2 - W, Y2 - W, 0, X2, Y2, H, Rp, S);
End;

{ facade d'un meuble : portes et poignees sur le cote +y local }
Procedure CabFront(X1, X2, Z1, Z2, Ly, N, Rp : LongInt);
Var K, W, Xa : LongInt;
Begin
  If Not FaceVis(1) Then Exit;
  W := (X2 - X1) Div MaxI(1, N);
  For K := 0 To N - 1 Do
  Begin
    Xa := X1 + K * W;
    OPanY(Xa + 1, Xa + W - 1, Z1 + 1, Z2 - 1, Ly, 1, Col(Rp, 5));
    OPanY(Xa + W Div 2 - 1, Xa + W Div 2 + 1, Z2 - 4, Z2 - 3, Ly, 1, Col(R_STEEL, 6));
  End;
End;

Procedure DrawObjT(T, R, V, Sp, St : LongInt);
Var K, C, Rp, Z, X, I : LongInt;
Begin
  Case T Of
    OB_CHAIR :
      Begin
        Legs4(3, 4, 13, 14, 7, 1, R_WOOD, 3);
        OBoxT(3, 4, 7, 13, 14, 8, TX_WOODG, R_WOOD);
        OBoxS(3, 3, 8, 4, 4, 20, R_WOOD, 4); OBoxS(12, 3, 8, 13, 4, 20, R_WOOD, 4);
        OBoxT(3, 3, 14, 13, 4, 20, TX_WOODG, R_WOOD);
      End;
    OB_ARMCH :
      Begin
        OBoxT(2, 4, 1, 14, 15, 7, TX_FABRIC, R_WOODD);
        OBoxS(4, 5, 7, 12, 14, 9, R_WOODD, 5);
        OBoxT(2, 2, 1, 14, 5, 18, TX_FABRIC, R_WOODD);
        OBoxS(2, 5, 7, 4, 15, 12, R_WOODD, 4); OBoxS(12, 5, 7, 14, 15, 12, R_WOODD, 4);
      End;
    OB_SOFA :
      Begin
        OBoxS(2, 4, 0, 30, 14, 1, R_BLACK, 2);
        OBoxT(1, 4, 1, 31, 15, 7, TX_FABRIC, R_SAGE);
        OBoxS(4, 5, 7, 15, 14, 9, R_SAGE, 5); OBoxS(17, 5, 7, 28, 14, 9, R_SAGE, 5);
        OBoxT(1, 2, 1, 31, 5, 17, TX_FABRIC, R_SAGE);
        OBoxS(1, 5, 7, 4, 15, 12, R_SAGE, 4); OBoxS(28, 5, 7, 31, 15, 12, R_SAGE, 4);
      End;
    OB_BED1, OB_BED2 :
      Begin
        If T = OB_BED1 Then X := 16 Else X := 32;
        OBoxT(1, 1, 1, X - 1, 31, 6, TX_WOODG, R_WOOD);
        OBoxS(2, 3, 6, X - 2, 30, 9, R_WHITE, 6);
        If T = OB_BED1 Then OBoxT(2, 11, 9, X - 2, 30, 10, TX_COVER, R_BLUE)
        Else OBoxT(2, 11, 9, X - 2, 30, 10, TX_COVER, R_RED);
        OBoxS(3, 4, 9, 13, 9, 11, R_WHITE, 7);
        If T = OB_BED2 Then OBoxS(19, 4, 9, 29, 9, 11, R_WHITE, 7);
        OBoxT(1, 0, 1, X - 1, 2, 17, TX_WOODG, R_WOOD);
        OBoxS(1, 30, 1, X - 1, 32, 10, R_WOOD, 3);
      End;
    OB_CRIB :
      Begin
        OBoxS(2, 2, 6, 14, 14, 8, R_WHITE, 6);
        For K := 0 To 4 Do
        Begin
          OBoxS(2 + K * 3, 13, 2, 3 + K * 3, 14, 15, R_WOOD, 5);
          OBoxS(2 + K * 3, 2, 2, 3 + K * 3, 3, 15, R_WOOD, 5);
        End;
      End;
    OB_TABLE :
      Begin
        Legs4(2, 2, 30, 14, 12, 2, R_WOOD, 3);
        OBoxT(1, 1, 12, 31, 15, 13, TX_WOODG, R_WOOD);
      End;
    OB_COUNTER, OB_KSINK :
      Begin
        OBoxT(0, 2, 0, 16, 16, 13, TX_PANEL, R_BEIGE);
        CabFront(0, 16, 1, 12, 16, 2, R_BEIGE);
        OBoxT(0, 1, 13, 16, 16, 14, TX_STONE, R_GRAY);
        If T = OB_KSINK Then
        Begin
          OTop(3, 4, 13, 13, 14, Col(R_STEEL, 3));
          OBoxS(7, 2, 14, 9, 4, 19, R_STEEL, 6);
          OBoxS(7, 4, 18, 9, 7, 19, R_STEEL, 6);
        End;
      End;
    OB_DESK :
      Begin
        Legs4(1, 2, 15, 14, 11, 1, R_WOOD, 4);
        OBoxS(10, 3, 5, 15, 14, 11, R_WOOD, 4);
        OBoxT(1, 2, 11, 15, 14, 12, TX_WOODG, R_WOOD);
      End;
    OB_COFFEE :
      Begin
        Legs4(2, 4, 14, 13, 6, 2, R_WOODD, 3);
        OBoxT(1, 3, 5, 15, 14, 7, TX_WOODG, R_WOODD);
      End;
    OB_NIGHT :
      Begin
        OBoxT(2, 3, 0, 14, 15, 10, TX_WOODG, R_WOOD);
        OPanY(3, 13, 6, 9, 15, 1, Col(R_WOOD, 5));
        OPanY(7, 9, 7, 8, 15, 1, Col(R_GOLD, 6));
      End;
    OB_DRESSER :
      Begin
        OBoxT(1, 3, 0, 15, 15, 16, TX_WOODG, R_WOODD);
        For K := 0 To 2 Do
        Begin
          OPanY(2, 14, 1 + K * 5, 5 + K * 5, 15, 1, Col(R_WOODD, 5));
          OPanY(7, 9, 3 + K * 5, 4 + K * 5, 15, 1, Col(R_GOLD, 6));
        End;
      End;
    OB_FRIDGE :
      Begin
        OBoxS(1, 3, 0, 15, 15, 31, R_WHITE, 6);
        OPanY(2, 14, 22, 30, 15, 1, Col(R_WHITE, 7));
        OPanY(2, 14, 1, 21, 15, 1, Col(R_WHITE, 7));
        OPanY(12, 13, 14, 20, 15, 1, Col(R_STEEL, 4)); OPanY(12, 13, 23, 27, 15, 1, Col(R_STEEL, 4));
        If St <> 0 Then OBall(8, 9, 34, 3, R_GRAY, 2);
      End;
    OB_STOVE :
      Begin
        OBoxS(1, 2, 0, 15, 15, 13, R_WHITE, 6);
        OPanY(3, 13, 2, 9, 15, 1, Col(R_BLACK, 2));
        OPanY(3, 13, 10, 11, 15, 1, Col(R_STEEL, 5));
        OBoxS(1, 2, 13, 15, 15, 14, R_BLACK, 2);
        ODisc(5, 6, 2, 14, Col(R_BLACK, 4)); ODisc(11, 6, 2, 14, Col(R_BLACK, 4));
        ODisc(5, 11, 2, 14, Col(R_BLACK, 4)); ODisc(11, 11, 2, 14, Col(R_BLACK, 4));
        OBoxS(1, 1, 13, 15, 3, 18, R_WHITE, 5);
        If St <> 0 Then OBall(8, 9, 22, 3, R_GRAY, 2);
      End;
    OB_TOILET :
      Begin
        OCyl(8, 10, 3, 0, 6, R_WHITE, 6);
        OCyl(8, 10, 5, 6, 8, R_WHITE, 7);
        ODisc(8, 10, 3, 8, Col(R_GLASS, 5));
        OBoxS(4, 1, 6, 12, 5, 16, R_WHITE, 6);
        If St <> 0 Then ODisc(8, 13, 6, 0, Col(R_WATER, 6));
      End;
    OB_SHOWER :
      Begin
        OBoxS(1, 1, 0, 15, 15, 2, R_WHITE, 6);
        OTop(3, 3, 13, 13, 2, Col(R_GLASS, 4));
        OBoxT(1, 0, 0, 15, 2, 34, TX_WTILE, R_GLASS);
        OBoxS(0, 2, 0, 1, 15, 34, R_GLASS, 6);
        OBoxS(15, 2, 0, 16, 15, 10, R_GLASS, 7);
        OBoxS(15, 14, 0, 16, 15, 34, R_STEEL, 5);
        OBoxS(0, 14, 0, 1, 15, 34, R_STEEL, 5);
        OBoxS(0, 14, 33, 16, 15, 34, R_STEEL, 5);
        OBoxS(7, 2, 28, 9, 5, 29, R_STEEL, 6);
      End;
    OB_BATH :
      Begin
        OBoxS(1, 2, 0, 31, 15, 9, R_WHITE, 6);
        OTop(3, 4, 29, 13, 9, Col(R_WATER, 6));
        OBoxS(27, 6, 9, 29, 8, 13, R_STEEL, 6);
      End;
    OB_SINK :
      Begin
        OCyl(8, 9, 2, 0, 9, R_WHITE, 6);
        OBoxS(3, 4, 9, 13, 14, 12, R_WHITE, 7);
        OTop(5, 6, 11, 12, 12, Col(R_GLASS, 4));
        OBoxS(7, 4, 12, 9, 6, 15, R_STEEL, 6);
        OBoxS(4, 0, 16, 12, 1, 26, R_GLASS, 6);
      End;
    OB_TV :
      Begin
        OBoxT(2, 5, 0, 14, 14, 7, TX_WOODG, R_WOODD);
        OBoxS(2, 5, 7, 14, 11, 19, R_BLACK, 2);
        If St <> 0 Then C := Col(R_GRAY, 2)
        Else If Sp <> 0 Then C := Col(R_CYAN, 6) Else C := Col(R_BLACK, 4);
        OPanY(3, 13, 8, 18, 11, 1, C);
        If (Sp <> 0) And (St = 0) Then
        Begin
          OPanY(4, 7, 9, 12, 11, 1, Col(R_GREEN, 5)); OPanY(8, 12, 13, 17, 11, 1, Col(R_GOLD, 6));
          OPanY(9, 12, 9, 11, 11, 1, Col(R_RED, 5));
        End;
      End;
    OB_PC :
      Begin
        Legs4(1, 1, 15, 9, 11, 1, R_WOOD, 4);
        OBoxT(1, 1, 11, 15, 9, 12, TX_WOODG, R_WOOD);
        OBoxS(4, 2, 12, 12, 5, 21, R_BEIGE, 5);
        If St <> 0 Then C := Col(R_GRAY, 2) Else If Sp <> 0 Then C := Col(R_BLUE, 6) Else C := Col(R_BLUE, 2);
        OPanY(5, 11, 13, 20, 5, 1, C);
        OBoxS(5, 6, 12, 11, 8, 13, R_BEIGE, 6);
        OCyl(8, 13, 1, 0, 7, R_BLACK, 3);
        OBoxS(4, 11, 7, 12, 15, 8, R_BLUE, 3);
        OBoxS(4, 14, 8, 12, 15, 17, R_BLUE, 3);
      End;
    OB_STEREO :
      Begin
        OBoxS(3, 6, 0, 13, 13, 15, R_BLACK, 3);
        OPanY(4, 7, 2, 6, 13, 1, Col(R_GRAY, 2)); OPanY(9, 12, 2, 6, 13, 1, Col(R_GRAY, 2));
        If Sp <> 0 Then C := Col(R_GREEN, 7) Else C := Col(R_GREEN, 3);
        OPanY(5, 11, 10, 12, 13, 1, C);
      End;
    OB_PHONE :
      Begin
        Legs4(4, 5, 12, 13, 10, 1, R_WOOD, 4);
        OBoxT(4, 5, 9, 12, 13, 10, TX_WOODG, R_WOOD);
        OBoxS(6, 7, 10, 10, 11, 12, R_RED, 4);
        OBoxS(6, 7, 12, 10, 8, 13, R_RED, 5);
      End;
    OB_BOOKS :
      Begin
        OBoxT(1, 2, 0, 15, 8, 31, TX_WOODG, R_WOOD);
        If FaceVis(1) Then
          For K := 0 To 3 Do
          Begin
            OPanY(2, 14, 2 + K * 7, 7 + K * 7, 8, 1, Col(R_WOODD, 2));
            For X := 0 To 4 Do
              OPanY(2 + X * 2 + (K And 1), 3 + X * 2 + (K And 1), 2 + K * 7, 6 + K * 7 - (X + K) Mod 2, 8, 1,
                Col(ClothR[(X * 3 + K * 5) Mod 8], 4));
          End;
      End;
    OB_CHESS :
      Begin
        OCyl(16, 8, 2, 0, 10, R_WOODD, 3);
        OBoxT(9, 3, 10, 23, 13, 11, TX_CHECK, R_WHITE);
        OBoxS(11, 5, 11, 12, 6, 13, R_BLACK, 2); OBoxS(20, 10, 11, 21, 11, 13, R_WHITE, 7);
        OCyl(4, 8, 3, 0, 6, R_WOOD, 5); OCyl(28, 8, 3, 0, 6, R_WOOD, 5);
      End;
    OB_PIANO :
      Begin
        OBoxS(1, 1, 0, 31, 8, 26, R_BLACK, 3);
        OBoxS(2, 8, 11, 30, 12, 13, R_BLACK, 3);
        OTop(3, 8, 29, 11, 13, Col(R_WHITE, 7));
        If FaceVis(1) Then OPanY(4, 28, 14, 22, 8, 1, Col(R_BLACK, 2));
        OBoxS(8, 12, 0, 24, 15, 6, R_BLACK, 3);
      End;
    OB_EASEL :
      Begin
        OLine(4, 12, 0, 8, 8, 26, 1, Col(R_WOOD, 4));
        OLine(12, 12, 0, 8, 8, 26, 1, Col(R_WOOD, 4));
        OLine(8, 3, 0, 8, 8, 24, 1, Col(R_WOOD, 3));
        OBoxS(3, 8, 10, 13, 9, 11, R_WOOD, 4);
        OBoxS(4, 8, 11, 12, 9, 24, R_WHITE, 7);
        If (V > 0) And FaceVis(1) Then
        Begin
          OPanY(5, 5 + MinI(6, V Div 15), 12, 17, 9, 1, Col(R_BLUE, 5));
          If V > 40 Then OPanY(7, 11, 16, 22, 9, 1, Col(R_GOLD, 6));
          If V > 70 Then OPanY(5, 8, 19, 23, 9, 1, Col(R_RED, 5));
          If V >= 100 Then OPanY(9, 11, 12, 15, 9, 1, Col(R_GREEN, 5));
        End;
      End;
    OB_SCOPE :
      Begin
        OLine(4, 12, 0, 8, 8, 14, 1, Col(R_STEEL, 3));
        OLine(12, 12, 0, 8, 8, 14, 1, Col(R_STEEL, 3));
        OLine(8, 3, 0, 8, 8, 14, 1, Col(R_STEEL, 3));
        OLine(8, 12, 12, 8, 4, 24, 3, Col(R_WHITE, 6));
      End;
    OB_GYM :
      Begin
        OBoxS(6, 6, 0, 26, 10, 7, R_BLACK, 3);
        OBoxS(6, 6, 7, 26, 10, 8, R_RED, 3);
        OBoxS(3, 7, 0, 4, 9, 20, R_STEEL, 5); OBoxS(28, 7, 0, 29, 9, 20, R_STEEL, 5);
        OLine(1, 8, 19, 31, 8, 19, 1, Col(R_STEEL, 6));
        OCyl(2, 8, 4, 15, 23, R_BLACK, 4); OCyl(30, 8, 4, 15, 23, R_BLACK, 4);
      End;
    OB_MIRROR :
      Begin
        OBoxT(3, 7, 0, 13, 9, 30, TX_WOODG, R_WOODD);
        OPanY(4, 12, 3, 29, 9, 1, Col(R_GLASS, 6));
        OPanY(5, 7, 15, 26, 9, 1, Col(R_GLASS, 7));
      End;
    OB_PLANT :
      Begin
        OCyl(8, 8, 4, 0, 7, R_BRICK, 4);
        OBall(8, 8, 13, 6, R_FOLI, 4);
        OBall(5, 9, 10, 4, R_FOLI, 3); OBall(11, 7, 16, 4, R_FOLI, 5);
      End;
    OB_PAINTING :
      Begin
        OBoxS(3, 0, 13, 13, 1, 27, R_GOLD, 4);
        If FaceVis(1) Then
        Begin
          OPanY(4, 12, 14, 26, 1, 1, Col(R_CYAN, 5));
          OPanY(4, 12, 14, 18, 1, 1, Col(R_GREEN, 4));
          OPanY(8, 11, 20, 24, 1, 1, Col(R_GOLD, 7));
        End;
      End;
    OB_RUG :
      Begin
        OBoxT(1, 1, 0, 31, 31, 0, TX_DITHER, R_RED);
        OBoxT(4, 4, 0, 28, 28, 0, TX_CARPET, R_BEIGE);
        OBoxT(10, 10, 0, 22, 22, 0, TX_DITHER, R_BLUE);
      End;
    OB_LAMP :
      Begin
        ODisc(8, 8, 3, 0, Col(R_STEEL, 3));
        OLine(8, 8, 0, 8, 8, 24, 1, Col(R_STEEL, 4));
        OCyl(8, 8, 4, 22, 30, R_BEIGE, 7);
      End;
    OB_WLAMP :
      Begin
        OBoxS(6, 0, 20, 10, 2, 22, R_STEEL, 4);
        OBall(8, 3, 24, 3, R_GOLD, 7);
      End;
    OB_TREE :
      Begin
        OCyl(8, 8, 2, 0, 22, R_WOODD, 4);
        OBall(8, 8, 34, 11, R_FOLI, 4);
        OBall(4, 10, 28, 8, R_FOLI, 3); OBall(12, 6, 30, 8, R_FOLI, 4); OBall(9, 9, 42, 8, R_FOLI, 5);
      End;
    OB_PINE :
      Begin
        OCyl(8, 8, 2, 0, 8, R_WOODD, 3);
        OBall(8, 8, 12, 8, R_FOLI, 2);
        OBall(8, 8, 22, 7, R_FOLI, 3);
        OBall(8, 8, 31, 5, R_FOLI, 3);
        OBall(8, 8, 38, 3, R_FOLI, 4);
      End;
    OB_FLOWERS :
      Begin
        OBoxS(1, 3, 0, 15, 13, 2, R_WOODD, 2);
        For K := 0 To 5 Do
        Begin
          OBall(3 + (K Mod 3) * 5, 5 + (K Div 3) * 5, 4, 2, R_FOLI, 4);
          OBall(3 + (K Mod 3) * 5, 6 + (K Div 3) * 5, 6, 1, ClothR[(K * 5 + 4) Mod 8], 6);
        End;
      End;
    OB_TRASH :
      Begin
        OCyl(8, 8, 4, 0, 11, R_STEEL, 4);
        ODisc(8, 8, 4, 12, Col(R_STEEL, 6));
        If V >= 6 Then Begin OBall(5, 12, 3, 3, R_BLACK, 3); OBall(11, 13, 3, 3, R_BLACK, 3); End;
      End;
    OB_MAILBOX :
      Begin
        OBoxS(7, 7, 0, 9, 9, 12, R_WOODD, 3);
        OBoxS(4, 5, 12, 12, 11, 17, R_BLUE, 4);
        If Sp <> 0 Then OBoxS(12, 7, 14, 13, 8, 21, R_RED, 5)
        Else OBoxS(12, 7, 14, 13, 8, 16, R_RED, 3);
      End;
    OB_BENCH :
      Begin
        OBoxS(3, 6, 0, 4, 11, 7, R_BLACK, 3); OBoxS(28, 6, 0, 29, 11, 7, R_BLACK, 3);
        OBoxT(2, 5, 7, 30, 11, 8, TX_WOODG, R_WOOD);
        OBoxT(2, 3, 10, 30, 4, 16, TX_WOODG, R_WOOD);
        OBoxS(3, 4, 7, 4, 5, 16, R_BLACK, 3); OBoxS(28, 4, 7, 29, 5, 16, R_BLACK, 3);
      End;
    OB_CLOCK :
      Begin
        OBoxS(5, 0, 19, 11, 1, 27, R_WOODD, 4);
        OPanY(6, 10, 20, 26, 1, 1, Col(R_WHITE, 7));
        OPanY(8, 8, 23, 26, 1, 1, Col(R_BLACK, 2));
      End;
    OB_AQUA :
      Begin
        OBoxT(1, 4, 0, 15, 12, 10, TX_WOODG, R_WOODD);
        OBoxS(1, 4, 10, 15, 12, 21, R_WATER, 5);
        If FaceVis(1) Then
        Begin
          OPanY(4, 6, 14, 15, 12, 1, Col(R_ORANGE, 6)); OPanY(10, 12, 17, 18, 12, 1, Col(R_GOLD, 7));
          OPanY(3, 4, 11, 16, 12, 1, Col(R_FOLI, 4));
        End;
      End;
    OB_HEDGE : OBoxT(1, 3, 0, 15, 13, 11, TX_HEDGE, R_FOLI);
    OB_PLATE :
      Begin
        ODisc(8, 8, 3, V, Col(R_WHITE, 7));
        OBall(8, 8, V + 1, 1, R_ORANGE, 3);
      End;
    OB_PUDDLE : ODisc(8, 8, 6, 0, Col(R_WATER, 6));
    OB_NEWS :
      Begin
        OBoxS(5, 7, 0, 11, 10, 1, R_WHITE, 6);
        OBoxS(5, 8, 1, 11, 9, 2, R_GRAY, 5);
      End;
    OB_PIZZA :
      Begin
        OBoxS(3, 3, V, 13, 13, V + 2, R_BEIGE, 4);
        OTop(6, 6, 10, 10, V + 2, Col(R_RED, 4));
      End;
    OB_GRAVE :
      Begin
        OBoxS(4, 6, 0, 12, 9, 14, R_GRAY, 4);
        OBoxS(3, 5, 0, 13, 13, 1, R_GRAY, 3);
        OBall(8, 7, 14, 4, R_GRAY, 4);
        OLine(8, 5, 8, 8, 5, 13, 1, Col(R_GRAY, 1));
        OLine(6, 5, 11, 10, 5, 11, 1, Col(R_GRAY, 1));
        OBall(6, 11, 2, 1, R_RED, 5);
        OBall(10, 11, 2, 1, R_GOLD, 6);
      End;
    OB_CAKE :
      Begin
        { gateau a deux etages sur son plateau, bougies allumees }
        ODisc(8, 8, 6, V, Col(R_WHITE, 7));
        OCyl(8, 8, 5, V, V + 4, R_PINK, 6);
        OCyl(8, 8, 3, V + 4, V + 7, R_WHITE, 7);
        For I := 0 To 3 Do
        Begin
          OLine(6 + (I And 1) * 4, 7 + (I Shr 1) * 2, V + 7, 6 + (I And 1) * 4, 7 + (I Shr 1) * 2, V + 10, 1, Col(R_BLUE, 6));
          OBall(6 + (I And 1) * 4, 7 + (I Shr 1) * 2, V + 11, 1, R_GOLD, 7);
        End;
      End;
    OB_ARCH :
      Begin
        { arche de mariage : deux montants blancs, arc fleuri }
        OBoxS(1, 7, 0, 3, 9, 30, R_WHITE, 6);
        OBoxS(13, 7, 0, 15, 9, 30, R_WHITE, 6);
        OBoxS(1, 7, 30, 15, 9, 33, R_WHITE, 7);
        For I := 0 To 6 Do
          If (I And 1) = 0 Then OBall(2 + I * 2, 8, 34, 2, R_PINK, 6)
          Else OBall(2 + I * 2, 8, 34, 2, R_FOLI, 4);
        OBall(2, 8, 20, 2, R_PINK, 6); OBall(14, 8, 20, 2, R_PINK, 6);
        OBall(2, 8, 10, 2, R_FOLI, 4); OBall(14, 8, 10, 2, R_FOLI, 4);
      End;
    OB_URN :
      Begin
        { urne sur un socle }
        OBoxS(4, 4, 0, 12, 12, 8, R_WOODD, 3);
        OCyl(8, 8, 3, 8, 11, R_GOLD, 5);
        OBall(8, 8, 14, 4, R_GOLD, 6);
        OCyl(8, 8, 2, 16, 19, R_GOLD, 5);
        OBall(8, 8, 20, 2, R_GOLD, 7);
      End;
    { ---- phase 2b ---- }
    OB_STAIRS :
      Begin
        { escalier droit : on monte vers -y (marche du bas a y = 48) }
        For I := 0 To 7 Do
          OBoxT(2, 48 - (I + 1) * 6, I * 5, 14, 48 - I * 6, (I + 1) * 5, TX_WOODG, R_WOOD);
        OBoxS(1, 0, 0, 2, 48, 3, R_WOODD, 3); OBoxS(14, 0, 0, 15, 48, 3, R_WOODD, 3);
        For I := 0 To 7 Do
        Begin
          OBoxS(1, 48 - (I + 1) * 6, I * 5, 2, 48 - I * 6, (I + 1) * 5 + 1, R_WOODD, 3);
          OBoxS(14, 48 - (I + 1) * 6, I * 5, 15, 48 - I * 6, (I + 1) * 5 + 1, R_WOODD, 3);
        End;
        { rampe et balustres }
        OLine(15, 46, 14, 15, 1, 52, 1, Col(R_WOODD, 3));
        For I := 0 To 3 Do OLine(15, 43 - I * 12, I * 10 + 3, 15, 43 - I * 12, I * 10 + 15, 1, Col(R_WOODD, 4));
      End;
    OB_FIRE :
      Begin
        { braises (les flammes animees sont dessinees par-dessus la scene) }
        ODisc(8, 8, 7, 0, Col(R_BLACK, 1));
        OBall(5, 9, 1, 2, R_ORANGE, 5); OBall(10, 7, 1, 2, R_RED, 5); OBall(9, 11, 1, 1, R_GOLD, 6);
      End;
    OB_SMOKE :
      Begin
        { detecteur de fumee (au mur, pres du plafond) }
        OBoxS(5, 0, 34, 11, 3, 36, R_WHITE, 7);
        ODisc(8, 2, 2, 34, Col(R_WHITE, 5));
        OBall(10, 3, 35, 1, R_RED, 6);
      End;
    OB_ALARM :
      Begin
        { centrale d'alarme : clavier et voyant }
        OBoxS(5, 0, 16, 11, 2, 26, R_WHITE, 6);
        OPanY(6, 10, 22, 25, 2, 1, Col(R_GREEN, 4));
        For I := 0 To 2 Do OPanY(6 + I * 2, 7 + I * 2, 18, 20, 2, 1, Col(R_GRAY, 3));
        OBall(10, 2, 25, 1, R_RED, 6);
      End;
    OB_POOL :
      Begin
        { piscine creusee : margelle de pierre, eau claire, lignes }
        OBoxT(0, 0, 0, 48, 3, 1, TX_STONE, R_GRAY); OBoxT(0, 45, 0, 48, 48, 1, TX_STONE, R_GRAY);
        OBoxT(0, 3, 0, 3, 45, 1, TX_STONE, R_GRAY); OBoxT(45, 3, 0, 48, 45, 1, TX_STONE, R_GRAY);
        OTop(3, 3, 45, 45, 0, Col(R_WATER, 5));
        OTop(3, 3, 45, 6, 0, Col(R_WATER, 3));
        OTop(3, 6, 6, 45, 0, Col(R_WATER, 3));
        For I := 1 To 3 Do OTop(3, 3 + I * 10 + 1, 45, 3 + I * 10 + 2, 0, Col(R_WATER, 7));
      End;
    OB_LADDER :
      Begin
        { echelle de piscine : deux tubes recourbes, trois barreaux }
        OLine(4, 4, 0, 4, 4, 16, 1, Col(R_STEEL, 6)); OLine(12, 4, 0, 12, 4, 16, 1, Col(R_STEEL, 6));
        OLine(4, 4, 16, 4, 10, 13, 1, Col(R_STEEL, 6)); OLine(12, 4, 16, 12, 10, 13, 1, Col(R_STEEL, 6));
        OLine(4, 10, 13, 4, 10, 0, 1, Col(R_STEEL, 5)); OLine(12, 10, 13, 12, 10, 0, 1, Col(R_STEEL, 5));
        For I := 0 To 2 Do OBoxS(4, 3, 3 + I * 4, 12, 5, 4 + I * 4, R_STEEL, 5);
      End;
    OB_ASH :
      Begin
        { restes calcines d'un objet brule (V : type d'origine) }
        ODisc(8, 8, 7, 0, Col(R_BLACK, 1));
        OBoxS(3, 5, 0, 12, 11, 3, R_BLACK, 2);
        OBoxS(5, 4, 3, 7, 6, 9, R_BLACK, 3); OBoxS(10, 9, 3, 11, 10, 6, R_BLACK, 2);
        OBall(6, 10, 3, 2, R_GRAY, 2); OBall(11, 6, 2, 2, R_GRAY, 3);
      End;
    OB_SOUVENIR :
      Begin
        { souvenir d'un voyage chez les extraterrestres : soucoupe en vitrine }
        OBoxS(4, 4, 0, 12, 12, 10, R_WOODD, 3);
        ODisc(8, 8, 6, 12, Col(R_STEEL, 6));
        OCyl(8, 8, 4, 11, 12, R_STEEL, 4);
        OBall(8, 8, 14, 3, R_GREEN, 6);
        OBall(4, 8, 12, 1, R_GOLD, 7); OBall(12, 8, 12, 1, R_GOLD, 7);
      End;
    OB_SATDEB :
      Begin
        { debris de satellite : caisson tordu, panneau solaire, antenne }
        ODisc(8, 8, 8, 0, Col(R_BLACK, 2));
        OBoxS(3, 5, 0, 11, 11, 6, R_STEEL, 4);
        OBoxS(4, 6, 6, 10, 10, 8, R_GOLD, 5);
        OBoxS(9, 0, 2, 16, 6, 3, R_BLUE, 3);
        OLine(4, 6, 8, 1, 2, 18, 1, Col(R_STEEL, 6));
        OBall(1, 2, 18, 1, R_STEEL, 6);
      End;
    OB_PEW :
      Begin
        { banc d'eglise a dossier }
        OBoxT(1, 5, 0, 31, 14, 7, TX_WOODG, R_WOODD);
        OBoxT(1, 2, 0, 31, 5, 20, TX_WOODG, R_WOODD);
        OBoxS(0, 2, 0, 1, 14, 12, R_WOODD, 3); OBoxS(31, 2, 0, 32, 14, 12, R_WOODD, 3);
      End;
    OB_ALTAR :
      Begin
        { autel de pierre, nappe, cierges et croix doree }
        OBoxT(2, 3, 0, 30, 13, 16, TX_STONE, R_WHITE);
        OBoxS(2, 3, 16, 30, 13, 17, R_WHITE, 7);
        OPanY(4, 28, 11, 16, 13, 1, Col(R_GOLD, 5));
        OCyl(6, 8, 1, 17, 23, R_WHITE, 7); OBall(6, 8, 24, 1, R_GOLD, 7);
        OCyl(26, 8, 1, 17, 23, R_WHITE, 7); OBall(26, 8, 24, 1, R_GOLD, 7);
        OBoxS(15, 7, 17, 17, 9, 31, R_GOLD, 6); OBoxS(12, 7, 26, 20, 9, 28, R_GOLD, 6);
      End;
    OB_HOSPBED :
      Begin
        { lit d'hopital : cadre d'acier, barriere, potence de perfusion }
        Legs4(2, 2, 14, 30, 5, 1, R_STEEL, 5);
        OBoxS(1, 1, 5, 15, 31, 6, R_STEEL, 4);
        OBoxS(2, 2, 6, 14, 30, 9, R_WHITE, 7);
        OBoxT(2, 11, 9, 14, 30, 10, TX_COVER, R_CYAN);
        OBoxS(3, 3, 9, 13, 8, 11, R_WHITE, 7);
        OBoxS(1, 0, 1, 15, 2, 18, R_STEEL, 5);
        OLine(15, 8, 11, 15, 24, 11, 1, Col(R_STEEL, 6));
        OLine(15, 1, 0, 15, 1, 30, 1, Col(R_STEEL, 6));
        OBoxS(14, 0, 24, 16, 2, 29, R_WATER, 7);
      End;
    OB_EXHIB :
      Begin
        { piece de musee sous vitrine : socle blanc, objet dore }
        OBoxS(2, 2, 0, 14, 14, 14, R_WHITE, 6);
        OBoxS(5, 6, 14, 11, 10, 16, R_WOODD, 3);
        OBall(8, 8, 19, 3, R_GOLD, 6); OBall(8, 8, 23, 2, R_GOLD, 7);
        OLine(3, 3, 14, 3, 3, 28, 1, Col(R_GLASS, 6)); OLine(13, 3, 14, 13, 3, 28, 1, Col(R_GLASS, 6));
        OLine(3, 13, 14, 3, 13, 28, 1, Col(R_GLASS, 7)); OLine(13, 13, 14, 13, 13, 28, 1, Col(R_GLASS, 7));
        OTop(3, 3, 13, 13, 28, Col(R_GLASS, 6));
      End;
    OB_SCULPT :
      Begin
        { sculpture moderne sur plinthe }
        OBoxS(3, 3, 0, 13, 13, 10, R_GRAY, 5);
        OCyl(8, 8, 2, 10, 20, R_WHITE, 6);
        OBall(8, 8, 24, 4, R_WHITE, 7);
        OBall(11, 6, 29, 2, R_WHITE, 6);
        OLine(8, 8, 22, 3, 9, 30, 1, Col(R_WHITE, 5));
      End;
    OB_BOARD :
      Begin
        { tableau noir d'ecole sur pieds, craies }
        OBoxS(2, 7, 0, 3, 9, 32, R_WOODD, 3); OBoxS(29, 7, 0, 30, 9, 32, R_WOODD, 3);
        OBoxS(1, 7, 10, 31, 9, 32, R_WOODD, 4);
        OPanY(2, 30, 11, 31, 9, 1, Col(R_GREEN, 2));
        OPanY(2, 30, 11, 31, 7, 3, Col(R_GREEN, 2));
        OLine(5, 10, 26, 12, 10, 26, 1, Col(R_WHITE, 7)); OLine(5, 10, 22, 16, 10, 22, 1, Col(R_WHITE, 6));
        OLine(18, 10, 27, 22, 10, 19, 1, Col(R_WHITE, 7)); OLine(22, 10, 27, 18, 10, 19, 1, Col(R_WHITE, 7));
        OBoxS(2, 9, 10, 30, 11, 11, R_WOODD, 4);
      End;
    OB_SWING :
      Begin
        { balancoire : portique en A, deux sieges }
        OLine(1, 1, 0, 1, 8, 30, 1, Col(R_RED, 4)); OLine(1, 15, 0, 1, 8, 30, 1, Col(R_RED, 4));
        OLine(31, 1, 0, 31, 8, 30, 1, Col(R_RED, 4)); OLine(31, 15, 0, 31, 8, 30, 1, Col(R_RED, 4));
        OBoxS(0, 7, 29, 32, 9, 31, R_RED, 5);
        For I := 0 To 1 Do
        Begin
          OLine(7 + I * 13, 8, 29, 7 + I * 13, 8, 8, 1, Col(R_GRAY, 5));
          OLine(12 + I * 13, 8, 29, 12 + I * 13, 8, 8, 1, Col(R_GRAY, 5));
          OBoxS(6 + I * 13, 6, 7, 13 + I * 13, 10, 8, R_BLUE + I * 0, 5);
        End;
      End;
    OB_PICNIC :
      Begin
        { table de pique-nique et ses deux bancs }
        Legs4(4, 6, 28, 10, 11, 1, R_WOOD, 3);
        OBoxT(1, 4, 11, 31, 12, 12, TX_WOODG, R_WOOD);
        OBoxT(2, 0, 6, 30, 3, 7, TX_WOODG, R_WOOD); OBoxT(2, 13, 6, 30, 16, 7, TX_WOODG, R_WOOD);
        OBoxS(4, 1, 0, 5, 2, 6, R_WOOD, 3); OBoxS(27, 1, 0, 28, 2, 6, R_WOOD, 3);
        OBoxS(4, 14, 0, 5, 15, 6, R_WOOD, 3); OBoxS(27, 14, 0, 28, 15, 6, R_WOOD, 3);
        OTop(8, 6, 16, 10, 12, Col(R_RED, 5)); OTop(8, 6, 16, 10, 12, Col(R_RED, 5));
      End;
    OB_CAFECTR :
      Begin
        { comptoir du cafe : machine a espresso, vitrine de patisseries }
        OBoxT(0, 2, 0, 32, 16, 14, TX_PANEL, R_WOODD);
        CabFront(0, 32, 1, 12, 16, 4, R_WOODD);
        OBoxT(0, 1, 14, 32, 16, 15, TX_STONE, R_GRAY);
        OBoxS(3, 3, 15, 12, 10, 24, R_STEEL, 6);
        OBoxS(4, 9, 17, 11, 11, 18, R_BLACK, 3);
        OCyl(6, 12, 1, 15, 17, R_WHITE, 7); OCyl(10, 12, 1, 15, 17, R_WHITE, 7);
        OBoxS(17, 4, 15, 30, 13, 16, R_WOODD, 4);
        OBall(20, 8, 17, 2, R_GOLD, 5); OBall(24, 9, 17, 2, R_ORANGE, 5); OBall(27, 7, 17, 2, R_PINK, 6);
        OLine(17, 13, 16, 17, 13, 21, 1, Col(R_GLASS, 7)); OLine(30, 13, 16, 30, 13, 21, 1, Col(R_GLASS, 7));
        OTop(17, 4, 30, 13, 21, Col(R_GLASS, 6));
      End;
    OB_METRO :
      Begin
        { bouche de metro : marches qui descendent, garde-corps, poteau
          et logo (M blanc dans un carre bleu) }
        OTop(2, 2, 30, 14, 0, Col(R_BLACK, 2));
        For I := 0 To 4 Do OTop(3, 3 + I * 2, 29, 4 + I * 2, 0, Col(R_GRAY, 4 - I Div 2));
        OBoxS(1, 1, 0, 2, 15, 10, R_GREEN, 3); OBoxS(30, 1, 0, 31, 15, 10, R_GREEN, 3);
        OBoxS(1, 1, 0, 31, 2, 10, R_GREEN, 3);
        OLine(29, 14, 0, 29, 14, 32, 1, Col(R_STEEL, 5));
        OBoxS(25, 13, 32, 32, 15, 39, R_BLUE, 5);
        OLine(26, 15, 33, 26, 15, 38, 1, Col(R_WHITE, 7)); OLine(26, 15, 38, 28, 15, 35, 1, Col(R_WHITE, 7));
        OLine(28, 15, 35, 31, 15, 38, 1, Col(R_WHITE, 7)); OLine(31, 15, 38, 31, 15, 33, 1, Col(R_WHITE, 7));
      End;
    OB_BUSSTOP :
      Begin
        { abribus de la ligne 7 : paroi vitree, toit, banc, panneau }
        OBoxS(1, 1, 0, 31, 2, 26, R_GLASS, 6);
        OBoxS(1, 1, 0, 2, 9, 26, R_GLASS, 7);
        OBoxS(0, 0, 26, 32, 10, 28, R_STEEL, 5);
        OBoxS(4, 3, 7, 26, 7, 8, R_STEEL, 6);
        OBoxS(5, 3, 0, 6, 4, 7, R_STEEL, 4); OBoxS(24, 3, 0, 25, 4, 7, R_STEEL, 4);
        OLine(30, 14, 0, 30, 14, 30, 1, Col(R_STEEL, 5));
        OBoxS(26, 13, 30, 32, 15, 38, R_WHITE, 7);
        OLine(27, 15, 37, 31, 15, 37, 1, Col(R_RED, 4)); OLine(31, 15, 37, 28, 15, 31, 1, Col(R_RED, 4));
      End;
  End;
End;

{ objet O du terrain courant ; Ztop : hauteur du support (assiette) }
Procedure DrawObj(L, O : LongInt);
Var T, W, H, I, Zs, V : LongInt;
Begin
  T := Lot[L].Obj[O].T;
  If T = 0 Then Exit;
  ObjDims(T, Lot[L].Obj[O].R, W, H);
  ObjSet(Lot[L].Obj[O].X, Lot[L].Obj[O].Y, Lot[L].Obj[O].R, ObW[T], ObH[T]);
  I := Lot[L].Obj[O].Y * LW + Lot[L].Obj[O].X;
  ZBits := 0;
  If (I >= 0) And (I < NTL) And (RoomOf[I] <> 0) Then
  Begin
    ZBits := ZF_IN;
    If RoomLit[RoomOf[I]] <> 0 Then ZBits := ZBits Or ZF_LIT;
  End;
  V := Lot[L].Obj[O].V;
  If (ObFlags[T] And OF_ONTOP) <> 0 Then
  Begin
    Zs := 0;
    If (I >= 0) And (I < NTL) And (OccT[I] <> 0) Then Zs := SurfZ(Lot[L].Obj[OccT[I] - 1].T);
    V := Zs;
  End;
  DrawObjT(T, Lot[L].Obj[O].R, V, Lot[L].Obj[O].Spare, Lot[L].Obj[O].St);
  ZBits := 0;
End;

{ ==================================================================== }
{ Partie 16 : le rendu du terrain et du quartier                        }
{ ==================================================================== }
{ Le terrain (20 x 20 cases, plus une marge de 3 cases avec la rue) est
  dessine une fois dans un canevas (image + tampon de profondeur) ; une
  modification (achat, mur, assiette...) ne redessine que le rectangle
  touche. A chaque image, la partie visible du canevas est recopiee dans
  l'ecran ; la nuit, chaque point passe par une table selon les bits du
  tampon de profondeur (dehors, dedans sans lampe, piece eclairee). Les
  Viveos, les vehicules et les bulles sont ensuite dessines par-dessus,
  testes contre la profondeur du canevas. Murs : bas, coupes (les murs
  qui cachent l'interieur sont abaisses) ou hauts. }

Const
  MARG = 3;
  WM_BAS = 0; WM_COUPE = 1; WM_HAUT = 2;

Var
  Bg : PBA;
  BgZ : PWA;
  ViewX, ViewY, VW, VH, WallMode, ZoomLv, BgSc, BgRot, BgLot : LongInt;
  QBg : PBA;                 { canevas du quartier }
  QZ : PWA;
  QW, QH, QOX, QOY, QReady, QHover : LongInt;

{ hauteur de plus pour un etage (q) : canevas et rectangles sales }
Function UpHt : LongInt;
Begin
  UpHt := 0;
  If (CurLot >= 0) And ((Up[CurLot].Has <> 0) Or (ViewLv <> 0)) Then UpHt := FLOORQ;
End;

{ dimensions du canevas pour l'echelle Sc }
Procedure CanvasSetup;
Var Span, Top : LongInt;
Begin
  RotC := LW * QT;
  Span := RotC + 2 * MARG * QT;
  Top := ((50 * 4 + UpHt) * Sc * 5) Div 4096 + 8;
  ZW := MinI(MaxVW, (Span * 2 * Sc) Div 1024 + 16);
  ZH := MinI(MaxVH, (Span * 2 * Sc) Div 2048 + Top + 24);
  OX := (Span * Sc) Div 1024 + 8;
  OY := (2 * MARG * QT * Sc) Div 2048 + Top + 8;
End;

{ quadrilatere de sol (coordonnees du monde en q), texture du monde }
Procedure GroundQuad(X1, Y1, X2, Y2, Tx, Rp : LongInt);
Var Ax, Ay, Bx, By, Cx, Cy, Dx, Dy : LongInt;
Begin
  RotQ(X1, Y1, Ax, Ay); RotQ(X2, Y1, Bx, By); RotQ(X2, Y2, Cx, Cy); RotQ(X1, Y2, Dx, Dy);
  TexId := Tx; TexRamp := Rp; TexCol := Col(Rp, 4); ShAdj := 0;
  NV := 4;
  RVX[0] := Ax; RVY[0] := Ay; RVZ[0] := 0; RVU[0] := X1; RVV[0] := Y1;
  RVX[1] := Bx; RVY[1] := By; RVZ[1] := 0; RVU[1] := X2; RVV[1] := Y1;
  RVX[2] := Cx; RVY[2] := Cy; RVZ[2] := 0; RVU[2] := X2; RVV[2] := Y2;
  RVX[3] := Dx; RVY[3] := Dy; RVZ[3] := 0; RVU[3] := X1; RVV[3] := Y2;
  ZPolyR;
End;

{ un pan de mur ; Hz : arete horizontale (le long de x) ; (Ex, Ey) :
  origine de l'arete en cases du monde ; Pa / Pb : revetements des cotes
  nord-ouest / sud-est ; Ia / Ib : cote interieur (bits de profondeur) }
Procedure DrawWall(Hz : Boolean; Ex, Ey, T, Pa, Pb, H, Ia, Ib : LongInt);
Var X1, Y1, X2, Y2, Pv, Iv, Th, L1, L2, Z1, Z2 : LongInt; SideB : Boolean;

  { boite du mur entre les positions L1..L2 (q le long de l'arete) }
  Procedure Seg(A1, A2, Za, Zb, Tx, Rp, Tc : LongInt);
  Begin
    If Za >= Zb Then Exit;
    TexRamp := Rp; TexCol := Tc;
    If Hz Then ZBoxW(Ex * QT + A1, Ey * QT - Th, Za, Ex * QT + A2, Ey * QT + Th, Zb, TX_SOLID, Tx)
    Else ZBoxW(Ex * QT - Th, Ey * QT + A1, Za, Ex * QT + Th, Ey * QT + A2, Zb, TX_SOLID, Tx);
  End;

Begin
  Th := 4;
  If Hz Then SideB := RotDir(1) <= 1 Else SideB := RotDir(0) <= 1;
  If SideB Then Begin Pv := Pb; Iv := Ib; End Else Begin Pv := Pa; Iv := Ia; End;
  ZBits := Iv;
  If T = WT_FENCE Then
  Begin
    Seg(-2, 4, 0, 52, TX_SOLID, R_WHITE, Col(R_WHITE, 6));
    Seg(0, QT, 16, 20, TX_SOLID, R_WHITE, Col(R_WHITE, 6));
    Seg(0, QT, 36, 40, TX_SOLID, R_WHITE, Col(R_WHITE, 6));
    Seg(28, 36, 0, 44, TX_SOLID, R_WHITE, Col(R_WHITE, 6));
    ZBits := 0;
    Exit;
  End;
  Z2 := H * 4;
  Case T Of
    WT_WALL : Seg(-4, QT + 4, 0, Z2, WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
    WT_WINDOW :
      Begin
        Seg(-4, QT + 4, 0, MinI(Z2, 56), WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
        If Z2 > 56 Then
        Begin
          Seg(-4, 8, 56, MinI(Z2, 120), WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
          Seg(QT - 8, QT + 4, 56, MinI(Z2, 120), WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
          { vitre et croisillons }
          Th := 1;
          Seg(8, QT - 8, 56, MinI(Z2, 120), TX_SOLID, R_GLASS, Col(R_GLASS, 5));
          Th := 2;
          Seg(30, 34, 56, MinI(Z2, 120), TX_SOLID, R_WHITE, Col(R_WHITE, 7));
          If Z2 > 88 Then Seg(8, QT - 8, 86, 90, TX_SOLID, R_WHITE, Col(R_WHITE, 7));
          Th := 6;
          Seg(6, QT - 6, 52, 56, TX_SOLID, R_WHITE, Col(R_WHITE, 6));
          Th := 4;
          If Z2 > 120 Then Seg(-4, QT + 4, 120, Z2, WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
        End;
      End;
    WT_DOOR, WT_ARCH :
      Begin
        If T = WT_DOOR Then Begin L1 := 6; L2 := QT - 6; Z1 := 124; End Else Begin L1 := 2; L2 := QT - 2; Z1 := 132; End;
        Seg(-4, L1, 0, Z2, WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
        Seg(L2, QT + 4, 0, Z2, WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
        If Z2 > Z1 Then Seg(L1, L2, Z1, Z2, WpTex[Pv], WpRamp[Pv], Col(R_WHITE, 5));
        If T = WT_DOOR Then
        Begin
          { chambranle de bois }
          Th := 6;
          Seg(L1 - 2, L1 + 2, 0, MinI(Z2, Z1 + 2), TX_SOLID, R_WOODD, Col(R_WOODD, 4));
          Seg(L2 - 2, L2 + 2, 0, MinI(Z2, Z1 + 2), TX_SOLID, R_WOODD, Col(R_WOODD, 4));
          If Z2 > Z1 Then Seg(L1 - 2, L2 + 2, Z1 - 2, Z1 + 2, TX_SOLID, R_WOODD, Col(R_WOODD, 4));
          Th := 4;
        End;
      End;
  End;
  ZBits := 0;
End;

{ bits de profondeur d'une case (dedans, piece eclairee) }
Function TileBits(I : LongInt) : LongInt;
Var R : LongInt;
Begin
  TileBits := 0;
  If (I < 0) Or (I >= NTL) Then Exit;
  R := RoomOf[I];
  If R = 0 Then Exit;
  If RoomLit[R] <> 0 Then TileBits := ZF_IN Or ZF_LIT Else TileBits := ZF_IN;
End;

{ hauteur d'un mur selon le mode : coupe = bas si la case du cote de la
  camera est dehors }
Function WallHeight(Near : LongInt) : LongInt;
Begin
  Case WallMode Of
    WM_BAS : WallHeight := WALLLO;
    WM_HAUT : WallHeight := WALLH;
  Else
    If (Near >= 0) And (Near < NTL) And (RoomOf[Near] <> 0) Then WallHeight := WALLH Else WallHeight := WALLLO;
  End;
End;

{ sol de la marge et de la rue (en dehors du terrain) }
Procedure DrawStreet;
Var X, K : LongInt;
Begin
  ZBits := 0;
  { herbe autour }
  GroundQuad(-MARG * QT, -MARG * QT, 0, (LH + MARG) * QT, TX_GRASS, R_GRASS);
  GroundQuad(LW * QT, -MARG * QT, (LW + MARG) * QT, (LH + MARG) * QT, TX_GRASS, R_GRASS);
  GroundQuad(0, -MARG * QT, LW * QT, 0, TX_GRASS, R_GRASS);
  { trottoir, bordure, chaussee, ligne }
  GroundQuad(0, LH * QT, LW * QT, LH * QT + 48, TX_CONCRETE, R_GRAY);
  TexRamp := R_GRAY; TexCol := Col(R_GRAY, 5);
  ZBoxW(-MARG * QT, LH * QT + 44, 0, (LW + MARG) * QT, LH * QT + 52, 4, TX_SOLID, TX_SOLID);
  GroundQuad(-MARG * QT, LH * QT + 52, (LW + MARG) * QT, (LH + MARG) * QT, TX_ROAD, R_ROAD);
  For K := -2 To LW + 2 Do
  Begin
    X := K * QT;
    TexRamp := R_WHITE; TexCol := Col(R_WHITE, 6);
    ZBoxW(X + 8, STREETY - 3, 0, X + 40, STREETY + 3, 0, TX_SOLID, TX_SOLID);
  End;
  { arbres de la marge (decor) }
  For K := 0 To 6 Do
  Begin
    ObjSet(-2, 1 + K * 3, 0, 1, 1); DrawObjT(OB_TREE + (K And 1) * (OB_PINE - OB_TREE), 0, 0, 0, 0);
    ObjSet(LW + 1, 2 + K * 3, 0, 1, 1); DrawObjT(OB_PINE - (K And 1) * (OB_PINE - OB_TREE), 0, 0, 0, 0);
  End;
  For K := 0 To 5 Do
  Begin
    ObjSet(1 + K * 4, -2, 0, 1, 1); DrawObjT(OB_TREE, 0, 0, 0, 0);
  End;
End;

{ rendu du terrain L dans le canevas (rectangle X1..Y2 du canevas) }
Procedure RenderLot(L, X1, Y1, X2, Y2 : LongInt);
Var X, Y, K, I, F, Xs, Near, T, Ia, Ib, H, Bb, Ms, Lv0, Pass : LongInt;
Begin
  Ms := NowMs;
  Target(Bg, ZW, ZH, 0);
  X1 := MaxI(0, X1); Y1 := MaxI(0, Y1); X2 := MinI(ZW - 1, X2); Y2 := MinI(ZH - 1, Y2);
  If (X1 > X2) Or (Y1 > Y2) Then Exit;
  SetClip(X1, Y1, X2, Y2);
  TOffX := 0; TOffY := 0; ZB := BgZ;
  For Y := Y1 To Y2 Do
  Begin
    FillChar(Bg^[Y * ZW + X1], X2 - X1 + 1, Col(R_GRASS, 2));
    FillChar(BgZ^[Y * ZW + X1], (X2 - X1 + 1) * 2, 0);
    If IdB <> Nil Then FillChar(IdB^[Y * ZW + X1], X2 - X1 + 1, 251);
  End;
  Move(IdentT, LutCur, 256);
  ZTest := 1; ZWrite := 1; ZBias := 0; ZBits := 0; ShAdj := 0;
  If IdB <> Nil Then IdOn := 1;
  CurId := 251;
  DrawStreet;
  CurId := 0;
  { deux passes quand on regarde l'etage : le rez-de-chaussee (murs
    hauts, objets qu'on ne choisit pas a la souris), puis l'etage releve
    d'une hauteur de mur et avance en profondeur (il couvre ce qui est
    dessous) }
  Lv0 := CurLv;
  For Pass := 0 To 1 Do
  Begin
  If Pass = 1 Then
  Begin
    If (ViewLv = 0) Or (L <> CurLot) Then Break;
    ZLift := FLOORQ; ZBias := UPB;
  End;
  If L = CurLot Then SwLevel(Pass);
  { sols : plages de cases semblables }
  For Y := 0 To LH - 1 Do
  Begin
    X := 0;
    While X < LW Do
    Begin
      I := Y * LW + X; F := Lot[L].Flo[I]; Bb := TileBits(I);
      Xs := X;
      While (X < LW) And (Lot[L].Flo[Y * LW + X] = F) And (TileBits(Y * LW + X) = Bb) Do Inc(X);
      ZBits := Bb;
      If (Pass = 0) Or (F <> 0) Then GroundQuad(Xs * QT, Y * QT, X * QT, (Y + 1) * QT, FlTex[F], FlRamp[F]);
    End;
  End;
  ZBits := 0;
  { murs }
  CurId := 250;
  For Y := 0 To LH Do
    For X := 0 To LW - 1 Do
    Begin
      T := Lot[L].WX[Y * EW + X];
      If T = WT_NONE Then Continue;
      Ia := 0; Ib := 0;
      If Y > 0 Then Ia := TileBits((Y - 1) * LW + X);
      If Y < LH Then Ib := TileBits(Y * LW + X);
      If RotDir(1) <= 1 Then Near := Y * LW + X Else Near := (Y - 1) * LW + X;
      If (Near < 0) Or (Near >= NTL) Then Near := -1;
      H := WallHeight(Near);
      If (Pass = 0) And (ViewLv = 1) And (L = CurLot) And (Up[L].Has <> 0) Then H := WALLH;
      DrawWall(True, X, Y, T, Lot[L].WXa[Y * EW + X], Lot[L].WXb[Y * EW + X], H, Ia, Ib);
    End;
  For Y := 0 To LH - 1 Do
    For X := 0 To LW Do
    Begin
      T := Lot[L].WY[Y * EW + X];
      If T = WT_NONE Then Continue;
      Ia := 0; Ib := 0;
      If X > 0 Then Ia := TileBits(Y * LW + X - 1);
      If X < LW Then Ib := TileBits(Y * LW + X);
      If RotDir(0) <= 1 Then Begin If X < LW Then Near := Y * LW + X Else Near := -1; End
      Else Begin If X > 0 Then Near := Y * LW + X - 1 Else Near := -1; End;
      H := WallHeight(Near);
      If (Pass = 0) And (ViewLv = 1) And (L = CurLot) And (Up[L].Has <> 0) Then H := WALLH;
      DrawWall(False, X, Y, T, Lot[L].WYa[Y * EW + X], Lot[L].WYb[Y * EW + X], H, Ia, Ib);
    End;
  { objets }
  For K := 0 To Lot[L].NObj - 1 Do
  Begin
    CurId := K + 1;
    If (Pass = 0) And (ViewLv = 1) And (L = CurLot) And (Up[L].Has <> 0) Then CurId := 0;
    DrawObj(L, K);
  End;
  ZLift := 0; ZBias := 0;
  End;
  If L = CurLot Then SwLevel(Lv0);
  IdOn := 0; CurId := 0;
  NoClip;
  BgLot := L; BgSc := Sc; BgRot := CamRot;
  StatRenderMs := MsSince(Ms);
End;

{ rectangle du canevas couvert par les cases X1..X2, Y1..Y2 (avec la
  hauteur des murs et des arbres) }
Procedure TileRectScr(X1, Y1, X2, Y2 : LongInt; Var Sx1, Sy1, Sx2, Sy2 : LongInt);
Var K, X, Y, Px, Py : LongInt;
Begin
  Sx1 := 99999; Sy1 := 99999; Sx2 := -99999; Sy2 := -99999;
  For K := 0 To 3 Do
  Begin
    If (K And 1) = 0 Then X := X1 * QT Else X := (X2 + 1) * QT;
    If (K And 2) = 0 Then Y := Y1 * QT Else Y := (Y2 + 1) * QT;
    ProjW(X, Y, 0); Px := PSx; Py := PSy;
    Sx1 := MinI(Sx1, Px); Sx2 := MaxI(Sx2, Px); Sy2 := MaxI(Sy2, Py);
    ProjW(X, Y, 50 * 4 + UpHt); Sy1 := MinI(Sy1, PSy);
  End;
  Sx1 := Sx1 - 4; Sx2 := Sx2 + 4; Sy1 := Sy1 - 4; Sy2 := Sy2 + 4;
End;

{ met a jour le canevas : tout, ou seulement le rectangle sale }
Procedure UpdateBg;
Var Sx1, Sy1, Sx2, Sy2 : LongInt;
Begin
  If CurLot < 0 Then Exit;
  If BgFull Or (BgLot <> CurLot) Or (BgSc <> Sc) Or (BgRot <> CamRot) Then
  Begin
    CanvasSetup;
    FindRooms(CurLot);
    BuildOcc(CurLot);
    RenderLot(CurLot, 0, 0, ZW - 1, ZH - 1);
    BgFull := False; BgDirty := False;
    Exit;
  End;
  If BgDirty Then
  Begin
    TileRectScr(DirtyX1, DirtyY1, DirtyX2, DirtyY2, Sx1, Sy1, Sx2, Sy2);
    BgDirty := False;
    RenderLot(CurLot, Sx1, Sy1, Sx2, Sy2);
  End;
End;

{ recopie la vue (avec la nuit) dans l'ecran }
Procedure CopyView(Dst : PBA; DW, DH, Night : LongInt);
Var Y, X, Sr, Dr, Z, W : LongInt;
Begin
  ViewX := Clamp(ViewX, 0, MaxI(0, ZW - VW));
  ViewY := Clamp(ViewY, 0, MaxI(0, ZH - VH));
  W := MinI(VW, ZW);
  For Y := 0 To MinI(VH, ZH) - 1 Do
  Begin
    Sr := (ViewY + Y) * ZW + ViewX;
    Dr := (DH - 1 - Y) * DW;
    If Night = 0 Then Move(Bg^[Sr], Dst^[Dr], W)
    Else
      For X := 0 To W - 1 Do
      Begin
        Z := BgZ^[Sr + X];
        If (Z And ZF_IN) = 0 Then Dst^[Dr + X] := NightO[Night, Bg^[Sr + X]]
        Else If (Z And ZF_LIT) = 0 Then Dst^[Dr + X] := NightI[Night, Bg^[Sr + X]]
        Else Dst^[Dr + X] := Bg^[Sr + X];
      End;
  End;
End;

{ ---- le quartier ---- }

{ case locale d'un terrain -> case du quartier }
Procedure LotToN(L, X, Y : LongInt; Var Nx, Ny : LongInt);
Begin
  If LotNR[L] = 0 Then Begin Nx := LotNX[L] + X; Ny := LotNY[L] + Y; End
  Else Begin Nx := LotNX[L] + LW - 1 - X; Ny := LotNY[L] + LH - 1 - Y; End;
End;

{ toit d'une maison : croupe au-dessus du rectangle des pieces }
Procedure DrawRoof(L : LongInt);
Var X, Y, X1, Y1, X2, Y2, Ax, Ay, Bx, By, K, Zt, Zr, Rx1, Ry1, Rx2, Ry2, M, A1, A2 : LongInt;
Begin
  X1 := 99; Y1 := 99; X2 := -1; Y2 := -1;
  FindRooms(L);
  For Y := 0 To LH - 1 Do
    For X := 0 To LW - 1 Do
      If RoomOf[Y * LW + X] <> 0 Then
      Begin
        LotToN(L, X, Y, Ax, Ay);
        X1 := MinI(X1, Ax); Y1 := MinI(Y1, Ay); X2 := MaxI(X2, Ax); Y2 := MaxI(Y2, Ay);
      End;
  If X2 < 0 Then Exit;
  Rx1 := X1 * QT - 12; Ry1 := Y1 * QT - 12; Rx2 := (X2 + 1) * QT + 12; Ry2 := (Y2 + 1) * QT + 12;
  Zt := WALLH * 4; Zr := Zt + 90;
  { maison a etage : le toit repose sur les murs de l'etage }
  If Up[L].Has <> 0 Then Begin Zt := Zt + FLOORQ; Zr := Zr + FLOORQ; End;
  M := MinI(Rx2 - Rx1, Ry2 - Ry1) Div 2;
  TexRamp := R_ROOF; TexCol := Col(R_ROOF, 4); ZBits := 0;
  { faitage le long du plus grand cote }
  If Rx2 - Rx1 >= Ry2 - Ry1 Then
  Begin
    A1 := Rx1 + M; A2 := Rx2 - M;
    TexId := TX_ROOF; ShAdj := 1;
    NV := 4;
    RVX[0] := Rx1; RVY[0] := Ry2; RVZ[0] := Zt; RVU[0] := Rx1; RVV[0] := 0;
    RVX[1] := Rx2; RVY[1] := Ry2; RVZ[1] := Zt; RVU[1] := Rx2; RVV[1] := 0;
    RVX[2] := A2; RVY[2] := (Ry1 + Ry2) Div 2; RVZ[2] := Zr; RVU[2] := A2; RVV[2] := 120;
    RVX[3] := A1; RVY[3] := (Ry1 + Ry2) Div 2; RVZ[3] := Zr; RVU[3] := A1; RVV[3] := 120;
    ZPolyR;
    ShAdj := -1;
    RVX[0] := Rx1; RVY[0] := Ry1; RVZ[0] := Zt; RVU[0] := Rx1; RVV[0] := 0;
    RVX[1] := Rx2; RVY[1] := Ry1; RVZ[1] := Zt; RVU[1] := Rx2; RVV[1] := 0;
    ZPolyR;
    ShAdj := -1; NV := 3;
    RVX[0] := Rx2; RVY[0] := Ry1; RVZ[0] := Zt; RVU[0] := Ry1; RVV[0] := 0;
    RVX[1] := Rx2; RVY[1] := Ry2; RVZ[1] := Zt; RVU[1] := Ry2; RVV[1] := 0;
    RVX[2] := A2; RVY[2] := (Ry1 + Ry2) Div 2; RVZ[2] := Zr; RVU[2] := (Ry1 + Ry2) Div 2; RVV[2] := 120;
    ZPolyR;
  End
  Else
  Begin
    A1 := Ry1 + M; A2 := Ry2 - M;
    TexId := TX_ROOF; ShAdj := -1;
    NV := 4;
    RVX[0] := Rx2; RVY[0] := Ry1; RVZ[0] := Zt; RVU[0] := Ry1; RVV[0] := 0;
    RVX[1] := Rx2; RVY[1] := Ry2; RVZ[1] := Zt; RVU[1] := Ry2; RVV[1] := 0;
    RVX[2] := (Rx1 + Rx2) Div 2; RVY[2] := A2; RVZ[2] := Zr; RVU[2] := A2; RVV[2] := 120;
    RVX[3] := (Rx1 + Rx2) Div 2; RVY[3] := A1; RVZ[3] := Zr; RVU[3] := A1; RVV[3] := 120;
    ZPolyR;
    ShAdj := 1; NV := 3;
    RVX[0] := Rx1; RVY[0] := Ry2; RVZ[0] := Zt; RVU[0] := Rx1; RVV[0] := 0;
    RVX[1] := Rx2; RVY[1] := Ry2; RVZ[1] := Zt; RVU[1] := Rx2; RVV[1] := 0;
    RVX[2] := (Rx1 + Rx2) Div 2; RVY[2] := A2; RVZ[2] := Zr; RVU[2] := (Rx1 + Rx2) Div 2; RVV[2] := 120;
    ZPolyR;
  End;
  ShAdj := 0;
End;

{ rendu de tout le quartier (une fois) }
Procedure RenderQuartier;
Var L, X, Y, I, F, Nx, Ny, T, W, H, K, Pa, Pb, Ia, Ib, SvSc, SvRot, Ex, Ey, Lv : LongInt;
Begin
  If QBg = Nil Then Exit;
  Lv := CurLv;
  SwLevel(0);
  SvSc := Sc; SvRot := CamRot;
  Sc := 72; CamRot := 0; RotC := 0;
  QW := MinI(MaxVW, ((NBW + NBH) * QT * Sc) Div 1024 + 24);
  QH := MinI(MaxVH, ((NBW + NBH) * QT * Sc) Div 2048 + 60);
  QOX := (NBH * QT * Sc) Div 1024 + 12;
  QOY := 48;
  OX := QOX; OY := QOY;
  ZW := QW; ZH := QH;
  Target(QBg, QW, QH, 0); NoClip;
  TOffX := 0; TOffY := 0; ZB := QZ;
  FillChar(QBg^, QW * QH, Col(R_GRASS, 2));
  FillChar(QZ^, QW * QH * 2, 0);
  Move(IdentT, LutCur, 256);
  ZTest := 1; ZWrite := 1; ZBias := 0; ZBits := 0;
  { herbe, rue, trottoirs, eau }
  GroundQuad(0, 0, NBW * QT, NBH * QT, TX_GRASS, R_GRASS);
  GroundQuad(0, 22 * QT, NBW * QT, 23 * QT, TX_CONCRETE, R_GRAY);
  GroundQuad(0, 23 * QT, NBW * QT, 27 * QT, TX_ROAD, R_ROAD);
  GroundQuad(0, 27 * QT, NBW * QT, 28 * QT, TX_CONCRETE, R_GRAY);
  For K := 0 To NBW Div 2 Do
  Begin
    TexRamp := R_WHITE; TexCol := Col(R_WHITE, 6);
    ZBoxW(K * 2 * QT + 8, 25 * QT - 4, 0, K * 2 * QT + 56, 25 * QT + 4, 0, TX_SOLID, TX_SOLID);
  End;
  GroundQuad(80 * QT, 40 * QT, 88 * QT, 50 * QT, TX_WATER, R_WATER);
  For L := 0 To NLOT - 1 Do
  Begin
    FindRooms(L);
    BuildOcc(L);
    { sols }
    For Y := 0 To LH - 1 Do
      For X := 0 To LW - 1 Do
      Begin
        F := Lot[L].Flo[Y * LW + X];
        If F = FL_GRASS Then Continue;
        LotToN(L, X, Y, Nx, Ny);
        GroundQuad(Nx * QT, Ny * QT, (Nx + 1) * QT, (Ny + 1) * QT, FlTex[F], FlRamp[F]);
      End;
    { murs (hauts) }
    For Y := 0 To LH Do
      For X := 0 To LW - 1 Do
      Begin
        T := Lot[L].WX[Y * EW + X];
        If T = WT_NONE Then Continue;
        Pa := Lot[L].WXa[Y * EW + X]; Pb := Lot[L].WXb[Y * EW + X];
        If LotNR[L] = 0 Then Begin Ex := LotNX[L] + X; Ey := LotNY[L] + Y; End
        Else Begin Ex := LotNX[L] + LW - 1 - X; Ey := LotNY[L] + LH - Y; K := Pa; Pa := Pb; Pb := K; End;
        DrawWall(True, Ex, Ey, T, Pa, Pb, WALLH, 0, 0);
      End;
    For Y := 0 To LH - 1 Do
      For X := 0 To LW Do
      Begin
        T := Lot[L].WY[Y * EW + X];
        If T = WT_NONE Then Continue;
        Pa := Lot[L].WYa[Y * EW + X]; Pb := Lot[L].WYb[Y * EW + X];
        If LotNR[L] = 0 Then Begin Ex := LotNX[L] + X; Ey := LotNY[L] + Y; End
        Else Begin Ex := LotNX[L] + LW - X; Ey := LotNY[L] + LH - 1 - Y; K := Pa; Pa := Pb; Pb := K; End;
        DrawWall(False, Ex, Ey, T, Pa, Pb, WALLH, 0, 0);
      End;
    { murs de l'etage (phase 2b), poses sur ceux du rez-de-chaussee }
    If Up[L].Has <> 0 Then
    Begin
      ZLift := FLOORQ;
      For Y := 0 To LH Do
        For X := 0 To LW - 1 Do
        Begin
          T := Up[L].WX[Y * EW + X];
          If T = WT_NONE Then Continue;
          Pa := Up[L].WXa[Y * EW + X]; Pb := Up[L].WXb[Y * EW + X];
          If LotNR[L] = 0 Then Begin Ex := LotNX[L] + X; Ey := LotNY[L] + Y; End
          Else Begin Ex := LotNX[L] + LW - 1 - X; Ey := LotNY[L] + LH - Y; K := Pa; Pa := Pb; Pb := K; End;
          DrawWall(True, Ex, Ey, T, Pa, Pb, WALLH, 0, 0);
        End;
      For Y := 0 To LH - 1 Do
        For X := 0 To LW Do
        Begin
          T := Up[L].WY[Y * EW + X];
          If T = WT_NONE Then Continue;
          Pa := Up[L].WYa[Y * EW + X]; Pb := Up[L].WYb[Y * EW + X];
          If LotNR[L] = 0 Then Begin Ex := LotNX[L] + X; Ey := LotNY[L] + Y; End
          Else Begin Ex := LotNX[L] + LW - X; Ey := LotNY[L] + LH - 1 - Y; K := Pa; Pa := Pb; Pb := K; End;
          DrawWall(False, Ex, Ey, T, Pa, Pb, WALLH, 0, 0);
        End;
      ZLift := 0;
    End;
    { objets d'exterieur seulement (le toit cache le reste) }
    For K := 0 To Lot[L].NObj - 1 Do
    Begin
      T := Lot[L].Obj[K].T;
      If T = 0 Then Continue;
      I := Lot[L].Obj[K].Y * LW + Lot[L].Obj[K].X;
      If RoomOf[I] <> 0 Then Continue;
      ObjDims(T, Lot[L].Obj[K].R, W, H);
      If LotNR[L] = 0 Then ObjSet(LotNX[L] + Lot[L].Obj[K].X, LotNY[L] + Lot[L].Obj[K].Y, Lot[L].Obj[K].R, ObW[T], ObH[T])
      Else ObjSet(LotNX[L] + LW - Lot[L].Obj[K].X - W, LotNY[L] + LH - Lot[L].Obj[K].Y - H, Lot[L].Obj[K].R + 2, ObW[T], ObH[T]);
      DrawObjT(T, Lot[L].Obj[K].R, Lot[L].Obj[K].V, 0, 0);
    End;
    DrawRoof(L);
  End;
  { arbres du quartier }
  For K := 0 To 40 Do
  Begin
    X := Hash(K, 1, 77) Mod NBW; Y := Hash(K, 2, 77) Mod NBH;
    If (Y >= 21) And (Y <= 29) Then Continue;
    If (X >= 80) And (Y >= 39) Then Continue;
    I := -1;
    For L := 0 To NLOT - 1 Do
      If (X >= LotNX[L]) And (X < LotNX[L] + LW) And (Y >= LotNY[L]) And (Y < LotNY[L] + LH) Then I := L;
    If I >= 0 Then Continue;
    ObjSet(X, Y, 0, 1, 1);
    If (K And 1) = 0 Then DrawObjT(OB_TREE, 0, 0, 0, 0) Else DrawObjT(OB_PINE, 0, 0, 0, 0);
  End;
  Sc := SvSc; CamRot := SvRot; QReady := 1;
  { on redonne l'ecran comme cible (sinon le titre s'ecrirait dans le
    canevas du quartier) }
  Target(Scr, ScrW, ScrH, 1); NoClip;
  SwLevel(Lv);
  If CurLot >= 0 Then Begin FindRooms(CurLot); BuildOcc(CurLot); End;
  BgFull := True;
End;

{ ==================================================================== }
{ Partie 15 : les Viveos a l'ecran, portraits, pictogrammes, bulles     }
{ ==================================================================== }
{ Un Viveo est dessine dans l'espace de l'ecran a partir de son point au
  sol projete : jambes, corps, bras, tete, cheveux, visage, selon la
  pose de l'action en cours (marcher, s'asseoir, manger, danser...) et
  l'une des huit directions de vue. La profondeur de ses points est celle
  de sa position : il passe devant ce qui est derriere lui et derriere
  ce qui est devant (murs, meubles). Les portraits (fiche, barre de la
  famille, creation) sont dessines en 2D a plus grande echelle. Les
  bulles de pensee et de parole contiennent des pictogrammes (le
  charabia des Viveos ne s'ecrit pas !). }

Type
  TLook = Record
    Sex, Stage, Skin, Hair, HairS, Eyes, Face, Top, TopS, Bot, BotS, Acc, Uni, Feat : LongInt;
    Preg : LongInt;      { 1, 2 : ventre arrondi (2e et 3e jour de la grossesse) }
  End;

Const
  AC_NONE = 0; AC_CAP = 1; AC_GLASS = 2; AC_BEARD = 3; AC_HAT = 4; AC_TOQUE = 5;
  { uniformes des personnages de service (phase 2b) }
  UN_FIRE = 39; UN_MAID = 40; UN_GARDEN = 41; UN_REPAIR = 42; UN_BAILIFF = 43; UN_ROBE = 44;

Procedure LookOf(P : LongInt; Var Lk : TLook);
Begin
  Lk.Sex := Per[P].Sex; Lk.Stage := Per[P].Stage; Lk.Skin := Per[P].Skin; Lk.Hair := Per[P].Hair;
  Lk.HairS := Per[P].HairS; Lk.Eyes := Per[P].Eyes; Lk.Face := Per[P].Face; Lk.Top := Per[P].Top;
  Lk.TopS := Per[P].TopS; Lk.Bot := Per[P].Bot; Lk.BotS := Per[P].BotS; Lk.Acc := Per[P].Spare; Lk.Uni := -1;
  Lk.Feat := Per[P].Feat;
  Lk.Preg := 0;
  If (PX[P].Preg <> 0) And (PX[P].PregD >= 1) Then Lk.Preg := MinI(2, PX[P].PregD);
  { le bebe n'a qu'un duvet (cheveux ras) }
  If Per[P].Stage = AG_BEBE Then Lk.HairS := 5;
  If Per[P].Stage = AG_AINE Then
    If (Lk.Hair < 4) Or (Lk.Hair > 5) Then Lk.Hair := 4;
End;

{ ---- pictogrammes (14 x 14 environ, centre Cx, Cy) ---- }
Procedure DrawIcon(Ic, Cx, Cy : LongInt);
Var X, Y, K : LongInt;
Begin
  X := Cx; Y := Cy;
  Case Ic Of
    IC_FOOD :
      Begin
        Oval(X, Y + 2, 6, 3, Col(R_WHITE, 7)); Oval(X, Y + 1, 4, 2, Col(R_ORANGE, 5));
        Line(X - 6, Y - 5, X - 6, Y + 1, Col(R_STEEL, 3)); Line(X + 6, Y - 5, X + 6, Y + 1, Col(R_STEEL, 3));
        Pix(X - 7, Y - 5, Col(R_STEEL, 3)); Pix(X - 5, Y - 5, Col(R_STEEL, 3));
      End;
    IC_SEAT :
      Begin
        Rect(X - 5, Y - 1, X + 5, Y + 1, Col(R_RED, 4)); Rect(X - 5, Y - 6, X - 3, Y + 1, Col(R_RED, 3));
        Rect(X + 3, Y - 6, X + 5, Y + 1, Col(R_RED, 3)); Rect(X - 5, Y - 6, X + 5, Y - 4, Col(R_RED, 5));
        Line(X - 4, Y + 2, X - 4, Y + 5, Col(R_WOODD, 3)); Line(X + 4, Y + 2, X + 4, Y + 5, Col(R_WOODD, 3));
      End;
    IC_WC :
      Begin
        Oval(X, Y + 2, 5, 3, Col(R_WHITE, 7)); Rect(X - 4, Y - 6, X + 4, Y - 1, Col(R_WHITE, 6));
        Rect(X - 2, Y + 4, X + 2, Y + 6, Col(R_WHITE, 5)); Oval(X, Y + 2, 3, 1, Col(R_GLASS, 5));
      End;
    IC_BED, IC_SLEEP :
      Begin
        If Ic = IC_BED Then
        Begin
          Rect(X - 6, Y, X + 6, Y + 3, Col(R_WOOD, 4)); Rect(X - 6, Y - 2, X + 6, Y, Col(R_BLUE, 5));
          Rect(X - 6, Y - 4, X - 3, Y - 1, Col(R_WHITE, 7)); Rect(X - 7, Y - 5, X - 6, Y + 5, Col(R_WOOD, 3));
        End
        Else
        Begin
          Text8(X - 6, Y - 6, 'z', C_DKBLUE); Text8(X - 1, Y - 3, 'Z', C_DKBLUE);
        End;
      End;
    IC_SHOWER :
      Begin
        Rect(X - 1, Y - 6, X + 4, Y - 5, Col(R_STEEL, 4)); Oval(X - 2, Y - 4, 3, 1, Col(R_STEEL, 5));
        For K := 0 To 3 Do Line(X - 4 + K * 2, Y - 1, X - 5 + K * 2, Y + 5, Col(R_WATER, 6));
      End;
    IC_FUN :
      Begin
        Disc(X, Y, 6, Col(R_GOLD, 6)); Pix(X - 2, Y - 2, C_BLACK); Pix(X + 2, Y - 2, C_BLACK);
        Line(X - 3, Y + 2, X + 3, Y + 2, C_BLACK); Pix(X - 4, Y + 1, C_BLACK); Pix(X + 4, Y + 1, C_BLACK);
      End;
    IC_SOCIAL :
      Begin
        Disc(X - 3, Y - 3, 2, Col(R_SKIN2, 5)); Rect(X - 5, Y, X - 1, Y + 6, Col(R_BLUE, 4));
        Disc(X + 3, Y - 2, 2, Col(R_SKIN1, 5)); Rect(X + 1, Y + 1, X + 5, Y + 6, Col(R_RED, 4));
      End;
    IC_ENVIR, IC_HOUSE :
      Begin
        Tri2(X - 7, Y - 1, X, Y - 7, X + 7, Y - 1, Col(R_ROOF, 5)); Rect(X - 5, Y - 1, X + 5, Y + 6, Col(R_BEIGE, 5));
        Rect(X - 1, Y + 2, X + 1, Y + 6, Col(R_WOODD, 3)); Rect(X + 2, Y, X + 4, Y + 2, Col(R_GLASS, 5));
      End;
    IC_HEART :
      Begin
        Disc(X - 3, Y - 2, 3, Col(R_RED, 5)); Disc(X + 3, Y - 2, 3, Col(R_RED, 5));
        Tri2(X - 6, Y - 1, X + 6, Y - 1, X, Y + 6, Col(R_RED, 5)); Pix(X - 4, Y - 3, Col(R_PINK, 7));
      End;
    IC_ZAP, IC_SPARK :
      Begin
        Tri2(X + 2, Y - 7, X - 4, Y + 1, X, Y + 1, Col(R_GOLD, 6)); Tri2(X, Y - 1, X + 4, Y - 1, X - 2, Y + 7, Col(R_GOLD, 6));
        If Ic = IC_SPARK Then Begin Pix(X - 5, Y - 5, Col(R_GOLD, 7)); Pix(X + 5, Y + 4, Col(R_GOLD, 7)); Pix(X + 5, Y - 5, Col(R_CYAN, 7)); End;
      End;
    IC_SUN :
      Begin
        For K := 0 To 7 Do Line(X, Y, X + 7 * ICos(K * 128) Div 16384, Y + 7 * ISin(K * 128) Div 16384, Col(R_GOLD, 6));
        Disc(X, Y, 4, Col(R_GOLD, 7));
      End;
    IC_MONEY :
      Begin
        Oval(X, Y, 6, 6, Col(R_GREEN, 4)); Oval(X, Y, 4, 4, Col(R_GREEN, 6));
        Text8(X - 3, Y - 4, 'V', Col(R_GREEN, 2));
      End;
    IC_CAR :
      Begin
        Rect(X - 7, Y - 1, X + 7, Y + 3, Col(R_RED, 4)); Rect(X - 4, Y - 5, X + 3, Y - 1, Col(R_RED, 5));
        Rect(X - 3, Y - 4, X + 2, Y - 2, Col(R_GLASS, 5));
        Disc(X - 4, Y + 4, 2, C_BLACK); Disc(X + 4, Y + 4, 2, C_BLACK);
      End;
    IC_NOTE, IC_MUSIC :
      Begin
        Disc(X - 3, Y + 4, 2, C_BLACK); Line(X - 1, Y + 4, X - 1, Y - 6, C_BLACK);
        Disc(X + 4, Y + 2, 2, C_BLACK); Line(X + 6, Y + 2, X + 6, Y - 7, C_BLACK);
        Line(X - 1, Y - 6, X + 6, Y - 7, C_BLACK); Line(X - 1, Y - 5, X + 6, Y - 6, C_BLACK);
      End;
    IC_BOOK :
      Begin
        Rect(X - 6, Y - 5, X - 1, Y + 5, Col(R_BLUE, 4)); Rect(X + 1, Y - 5, X + 6, Y + 5, Col(R_BLUE, 5));
        Rect(X - 5, Y - 4, X - 1, Y + 4, Col(R_WHITE, 7)); Rect(X + 1, Y - 4, X + 5, Y + 4, Col(R_WHITE, 6));
        Line(X - 4, Y - 2, X - 2, Y - 2, C_DGRAY); Line(X + 2, Y - 2, X + 4, Y - 2, C_DGRAY);
      End;
    IC_BALL :
      Begin
        Disc(X, Y, 6, Col(R_WHITE, 7)); Disc(X, Y, 2, C_BLACK);
        Pix(X - 4, Y - 3, C_BLACK); Pix(X + 4, Y - 3, C_BLACK); Pix(X - 3, Y + 4, C_BLACK); Pix(X + 3, Y + 4, C_BLACK);
      End;
    IC_DOG :
      Begin
        Oval(X, Y + 1, 5, 3, Col(R_WOOD, 4)); Disc(X + 5, Y - 3, 3, Col(R_WOOD, 5));
        Rect(X - 4, Y + 3, X - 3, Y + 6, Col(R_WOOD, 3)); Rect(X + 2, Y + 3, X + 3, Y + 6, Col(R_WOOD, 3));
        Pix(X + 6, Y - 4, C_BLACK); Line(X - 5, Y - 1, X - 7, Y - 4, Col(R_WOOD, 3));
      End;
    IC_STAR :
      Begin
        Tri2(X, Y - 7, X - 3, Y + 1, X + 3, Y + 1, Col(R_GOLD, 6)); Tri2(X - 7, Y - 2, X + 7, Y - 2, X, Y + 3, Col(R_GOLD, 6));
        Tri2(X - 2, Y + 1, X - 5, Y + 7, X + 1, Y + 2, Col(R_GOLD, 6)); Tri2(X + 2, Y + 1, X + 5, Y + 7, X - 1, Y + 2, Col(R_GOLD, 6));
      End;
    IC_QUEST : Begin Text8(X - 3, Y - 7, '?', C_RED); End;
    IC_CUP :
      Begin
        Rect(X - 4, Y - 3, X + 3, Y + 4, Col(R_WHITE, 7)); Ring(X + 4, Y, 2, Col(R_WHITE, 6));
        Rect(X - 3, Y - 2, X + 2, Y - 1, Col(R_WOODD, 3)); Line(X - 2, Y - 7, X - 1, Y - 5, C_DGRAY); Line(X + 1, Y - 7, X + 2, Y - 5, C_DGRAY);
      End;
    IC_FLOWER :
      Begin
        Line(X, Y, X, Y + 7, Col(R_GREEN, 4));
        For K := 0 To 4 Do Disc(X + 3 * ICos(K * 205) Div 16384, Y - 2 + 3 * ISin(K * 205) Div 16384, 2, Col(R_PINK, 5));
        Disc(X, Y - 2, 1, Col(R_GOLD, 7));
      End;
    IC_SKULL :
      Begin
        Disc(X, Y - 1, 5, Col(R_WHITE, 7)); Rect(X - 3, Y + 3, X + 3, Y + 6, Col(R_WHITE, 6));
        Disc(X - 2, Y - 1, 1, C_BLACK); Disc(X + 2, Y - 1, 1, C_BLACK); Pix(X, Y + 2, C_BLACK);
      End;
    IC_TV :
      Begin
        Rect(X - 7, Y - 5, X + 7, Y + 4, C_BLACK); Rect(X - 6, Y - 4, X + 6, Y + 3, Col(R_CYAN, 5));
        Line(X - 3, Y - 8, X, Y - 5, C_DGRAY); Line(X + 3, Y - 8, X, Y - 5, C_DGRAY);
      End;
    IC_PIZZA :
      Begin
        Tri2(X - 6, Y - 5, X + 6, Y - 5, X, Y + 7, Col(R_GOLD, 6)); Rect(X - 6, Y - 6, X + 6, Y - 5, Col(R_WOOD, 4));
        Disc(X - 2, Y - 2, 1, Col(R_RED, 4)); Disc(X + 2, Y - 1, 1, Col(R_RED, 4)); Disc(X, Y + 2, 1, Col(R_RED, 4));
      End;
    IC_WRENCH :
      Begin
        ThickLine(X - 5, Y + 5, X + 3, Y - 3, 2, Col(R_STEEL, 4)); Disc(X + 4, Y - 4, 3, Col(R_STEEL, 5));
        Disc(X + 5, Y - 5, 1, C_BUBBLE);
      End;
    IC_BRAIN :
      Begin
        Oval(X, Y, 7, 5, Col(R_PINK, 5)); Line(X, Y - 5, X, Y + 5, Col(R_PINK, 3));
        Line(X - 5, Y - 1, X - 2, Y + 1, Col(R_PINK, 3)); Line(X + 2, Y - 2, X + 5, Y, Col(R_PINK, 3));
      End;
    IC_CHEF :
      Begin
        Disc(X - 3, Y - 3, 3, Col(R_WHITE, 7)); Disc(X + 3, Y - 3, 3, Col(R_WHITE, 7)); Disc(X, Y - 5, 3, Col(R_WHITE, 7));
        Rect(X - 4, Y - 1, X + 4, Y + 5, Col(R_WHITE, 6)); Line(X - 4, Y + 2, X + 4, Y + 2, Col(R_GRAY, 5));
      End;
    IC_DUMBBELL :
      Begin
        Rect(X - 5, Y - 1, X + 5, Y + 1, Col(R_STEEL, 5)); Rect(X - 7, Y - 4, X - 5, Y + 4, C_DGRAY);
        Rect(X + 5, Y - 4, X + 7, Y + 4, C_DGRAY);
      End;
    IC_PALETTE :
      Begin
        Oval(X, Y, 7, 5, Col(R_WOOD, 6)); Disc(X + 3, Y + 2, 1, C_BUBBLE);
        Disc(X - 4, Y - 1, 1, Col(R_RED, 5)); Disc(X - 1, Y - 3, 1, Col(R_BLUE, 5)); Disc(X + 3, Y - 2, 1, Col(R_GREEN, 5));
        Disc(X - 3, Y + 2, 1, Col(R_GOLD, 6));
      End;
    IC_MAIL :
      Begin
        Rect(X - 7, Y - 4, X + 7, Y + 4, Col(R_WHITE, 7)); Frame2(X - 7, Y - 4, X + 7, Y + 4, C_DGRAY);
        Line(X - 7, Y - 4, X, Y + 1, C_DGRAY); Line(X + 7, Y - 4, X, Y + 1, C_DGRAY);
      End;
    IC_PHONE :
      Begin
        Rect(X - 6, Y, X + 6, Y + 5, Col(R_RED, 4)); Rect(X - 7, Y - 4, X + 7, Y - 2, Col(R_RED, 5));
        Disc(X, Y + 2, 1, Col(R_WHITE, 7));
      End;
    IC_CLOUD :
      Begin
        Disc(X - 3, Y, 3, C_GRAY); Disc(X + 2, Y - 1, 4, C_GRAY); Disc(X + 5, Y + 1, 2, C_GRAY);
      End;
    IC_ANGRY :
      Begin
        Disc(X, Y, 6, Col(R_RED, 4)); Line(X - 4, Y - 3, X - 1, Y - 1, C_BLACK); Line(X + 4, Y - 3, X + 1, Y - 1, C_BLACK);
        Line(X - 3, Y + 3, X + 3, Y + 3, C_BLACK); Pix(X - 4, Y + 4, C_BLACK); Pix(X + 4, Y + 4, C_BLACK);
      End;
    IC_LAUGH :
      Begin
        Disc(X, Y, 6, Col(R_GOLD, 6)); Line(X - 4, Y - 2, X - 1, Y - 2, C_BLACK); Line(X + 1, Y - 2, X + 4, Y - 2, C_BLACK);
        Oval(X, Y + 2, 3, 2, C_BLACK); Rect(X - 2, Y + 1, X + 2, Y + 1, C_WHITE);
      End;
    IC_SCHOOL :
      Begin
        Rect(X - 6, Y - 2, X + 6, Y + 6, Col(R_BRICK, 4)); Tri2(X - 7, Y - 2, X, Y - 7, X + 7, Y - 2, Col(R_GRAY, 4));
        Rect(X - 1, Y + 2, X + 1, Y + 6, Col(R_WOODD, 3)); Disc(X, Y - 3, 1, Col(R_WHITE, 7));
      End;
    IC_GIFT :
      Begin
        Rect(X - 6, Y - 3, X + 6, Y + 6, Col(R_PURPLE, 5)); Rect(X - 1, Y - 3, X + 1, Y + 6, Col(R_GOLD, 6));
        Rect(X - 6, Y, X + 6, Y + 1, Col(R_GOLD, 6)); Disc(X - 2, Y - 5, 2, Col(R_GOLD, 6)); Disc(X + 2, Y - 5, 2, Col(R_GOLD, 6));
      End;
    IC_CHESS :
      Begin
        Disc(X, Y - 5, 2, C_BLACK); Rect(X - 2, Y - 3, X + 2, Y + 3, C_BLACK); Rect(X - 4, Y + 3, X + 4, Y + 6, C_BLACK);
      End;
    IC_SCOPE :
      Begin
        ThickLine(X - 6, Y + 2, X + 5, Y - 5, 3, Col(R_STEEL, 5)); Line(X - 1, Y, X - 4, Y + 7, C_DGRAY); Line(X - 1, Y, X + 2, Y + 7, C_DGRAY);
      End;
    IC_MIRROR :
      Begin
        Oval(X, Y - 1, 4, 6, Col(R_WOODD, 4)); Oval(X, Y - 1, 3, 5, Col(R_GLASS, 6)); Rect(X - 3, Y + 5, X + 3, Y + 6, Col(R_WOODD, 3));
      End;
    IC_TRASH :
      Begin
        Rect(X - 4, Y - 3, X + 4, Y + 6, Col(R_STEEL, 4)); Rect(X - 5, Y - 5, X + 5, Y - 4, Col(R_STEEL, 5));
        Line(X - 2, Y - 1, X - 2, Y + 4, Col(R_STEEL, 2)); Line(X + 2, Y - 1, X + 2, Y + 4, Col(R_STEEL, 2));
      End;
    IC_PLATE : Begin Oval(X, Y, 7, 4, Col(R_WHITE, 7)); Oval(X, Y, 4, 2, Col(R_WHITE, 5)); Pix(X + 2, Y, Col(R_ORANGE, 4)); End;
    IC_RING :
      Begin
        Ring(X, Y + 2, 5, Col(R_GOLD, 6)); Ring(X, Y + 2, 4, Col(R_GOLD, 4));
        Tri2(X - 3, Y - 4, X + 3, Y - 4, X, Y - 1, Col(R_CYAN, 7)); Rect(X - 3, Y - 6, X + 3, Y - 4, Col(R_CYAN, 6));
        Pix(X - 1, Y - 5, Col(R_WHITE, 7));
      End;
    IC_BABY :
      Begin
        Disc(X, Y - 2, 5, Col(R_SKIN1, 6)); Pix(X - 2, Y - 3, C_BLACK); Pix(X + 2, Y - 3, C_BLACK);
        Line(X - 1, Y, X + 1, Y, Col(R_RED, 4)); Rect(X - 5, Y + 3, X + 5, Y + 7, Col(R_PINK, 6));
        Pix(X, Y - 7, Col(R_WOOD, 4)); Pix(X + 1, Y - 8, Col(R_WOOD, 4));
      End;
    IC_CAKE :
      Begin
        Rect(X - 6, Y, X + 6, Y + 6, Col(R_PINK, 6)); Rect(X - 6, Y, X + 6, Y + 1, Col(R_WHITE, 7));
        Rect(X - 7, Y + 6, X + 7, Y + 7, Col(R_WHITE, 6));
        For K := 0 To 2 Do
        Begin
          Line(X - 4 + K * 4, Y - 4, X - 4 + K * 4, Y - 1, Col(R_CYAN, 6)); Pix(X - 4 + K * 4, Y - 5, Col(R_ORANGE, 7));
        End;
      End;
    IC_FIRE :
      Begin
        Oval(X, Y + 2, 5, 5, Col(R_RED, 5)); Tri2(X - 5, Y + 1, X + 5, Y + 1, X + 1, Y - 8, Col(R_RED, 5));
        Oval(X, Y + 3, 3, 3, Col(R_ORANGE, 6)); Tri2(X - 3, Y + 2, X + 3, Y + 2, X - 1, Y - 4, Col(R_ORANGE, 6));
        Oval(X, Y + 4, 1, 2, Col(R_GOLD, 7));
      End;
    IC_BUS :
      Begin
        Rect(X - 7, Y - 4, X + 7, Y + 4, Col(R_GOLD, 6)); Rect(X - 6, Y - 3, X + 3, Y - 1, Col(R_GLASS, 6));
        Line(X - 7, Y + 1, X + 7, Y + 1, C_BLACK); Rect(X + 4, Y - 3, X + 6, Y + 3, Col(R_GOLD, 5));
        Disc(X - 4, Y + 5, 2, C_BLACK); Disc(X + 4, Y + 5, 2, C_BLACK); Pix(X + 7, Y - 4, Col(R_RED, 7));
      End;
    IC_GRAVE :
      Begin
        Oval(X, Y - 3, 4, 3, Col(R_GRAY, 5)); Rect(X - 4, Y - 3, X + 4, Y + 5, Col(R_GRAY, 5));
        Line(X, Y - 3, X, Y + 2, Col(R_GRAY, 2)); Line(X - 2, Y - 1, X + 2, Y - 1, Col(R_GRAY, 2));
        Rect(X - 7, Y + 5, X + 7, Y + 6, Col(R_GRASS, 4));
      End;
    IC_BOTTLE :
      Begin
        Rect(X - 3, Y - 2, X + 3, Y + 6, Col(R_WHITE, 7)); Rect(X - 3, Y + 1, X + 3, Y + 6, Col(R_BEIGE, 7));
        Rect(X - 2, Y - 4, X + 2, Y - 2, Col(R_CYAN, 6)); Oval(X, Y - 6, 1, 2, Col(R_ORANGE, 5));
      End;
    IC_COAT :
      Begin
        Rect(X - 5, Y - 4, X + 5, Y + 6, Col(R_WHITE, 7)); Tri2(X - 2, Y - 5, X + 2, Y - 5, X, Y, Col(R_BLUE, 4));
        Line(X, Y, X, Y + 6, Col(R_GRAY, 4)); Rect(X - 8, Y - 3, X - 5, Y + 4, Col(R_WHITE, 6)); Rect(X + 5, Y - 3, X + 8, Y + 4, Col(R_WHITE, 6));
      End;
  Else
    Disc(X, Y, 3, C_GRAY);
  End;
End;

{ icone d'une interaction (file d'actions, menus) }
Function IxIcon(K : LongInt) : LongInt;
Begin
  Case K Of
    IX_SIT : IxIcon := IC_SEAT;
    IX_NAP, IX_SLEEP : IxIcon := IC_BED;
    IX_SNACK, IX_COOK, IX_EAT, IX_EATPIZ : IxIcon := IC_FOOD;
    IX_TOILET : IxIcon := IC_WC;
    IX_SHOWER, IX_BATH, IX_WASHH : IxIcon := IC_SHOWER;
    IX_DISHES : IxIcon := IC_PLATE;
    IX_TV : IxIcon := IC_TV;
    IX_PLAYPC, IX_JOBPC : IxIcon := IC_ZAP;
    IX_DANCE, IX_PIANO : IxIcon := IC_MUSIC;
    IX_READ, IX_STCOOK, IX_STMECA, IX_STCLEAN, IX_NEWS : IxIcon := IC_BOOK;
    IX_CHESS : IxIcon := IC_CHESS;
    IX_PAINT, IX_SELLART : IxIcon := IC_PALETTE;
    IX_STARS : IxIcon := IC_SCOPE;
    IX_WORKOUT : IxIcon := IC_DUMBBELL;
    IX_SPEECH : IxIcon := IC_MIRROR;
    IX_TRASH : IxIcon := IC_TRASH;
    IX_CLEAN : IxIcon := IC_SPARK;
    IX_REPAIR : IxIcon := IC_WRENCH;
    IX_BILLS : IxIcon := IC_MAIL;
    IX_WORK : IxIcon := IC_CAR;
    IX_SCHOOL : IxIcon := IC_SCHOOL;
    IX_ADMIRE : IxIcon := IC_FLOWER;
    IX_PIZZA : IxIcon := IC_PIZZA;
    IX_PHONE : IxIcon := IC_PHONE;
    IX_GOTO, IX_IDLE : IxIcon := IC_HOUSE;
    IX_GIFT : IxIcon := IC_GIFT;
    IX_KISS, IX_COMFORT : IxIcon := IC_HEART;
    IX_JOKE : IxIcon := IC_LAUGH;
    IX_INSULT, IX_ARGUE, IX_FIGHT, IX_BETRAY : IxIcon := IC_ANGRY;
    IX_HOMEW : IxIcon := IC_SCHOOL;
    IX_CAKE : IxIcon := IC_CAKE;
    IX_TRYBABY, IX_FLIRT, IX_HOLD : IxIcon := IC_HEART;
    IX_WEDDING, IX_PROPOSE : IxIcon := IC_RING;
    IX_INVITE : IxIcon := IC_PHONE;
    IX_ADOPT, IX_CHANGE, IX_ROCK, IX_TWALK, IX_TTALK, IX_TPOTTY : IxIcon := IC_BABY;
    IX_FEED : IxIcon := IC_BOTTLE;
    IX_MOURN : IxIcon := IC_GRAVE;
    IX_MOVEIN : IxIcon := IC_HOUSE;
    IX_BREAKUP, IX_DIVORCE : IxIcon := IC_ANGRY;
  Else
    IxIcon := IC_SOCIAL;
  End;
End;

{ ---- le corps ---- }

Var
  PU : LongInt;          { points par unite du corps x 64 }
  PD0 : LongInt;         { profondeur du Viveo }

Function PP(U : LongInt) : LongInt;
Begin
  PP := (U * PU) Div 64;
End;

{ direction de vue (0 face, 2 profil gauche, 4 dos, 6 profil droit) }
Function ViewDir(Dir : LongInt) : LongInt;
Begin
  ViewDir := ((Dir + CamRot * 256 - 128 + 64 + 4096) Div 128) Mod 8;
End;

{ vecteur ecran (x 64) d'une direction du monde (angle 0..1023) }
Procedure DirScr(Dir : LongInt; Var Dx, Dy : LongInt);
Var A, Rx, Ry : LongInt;
Begin
  A := (Dir + CamRot * 256) And 1023;
  Rx := ICos(A) Div 256; Ry := ISin(A) Div 256;
  Dx := Rx - Ry; Dy := (Rx + Ry) Div 2;
End;

Procedure Limb(X1, Y1, X2, Y2, W, Rp, S : LongInt);
Begin
  ZLimb(X1, Y1, X2, Y2, MaxI(1, W), PD0, PD0, Rp, S);
End;

{ cheveux (devant : face visible) }
Procedure DrawHair(Var Lk : TLook; Hx, Hy, R, Vd, Side : LongInt; Front : Boolean);
Var Hc, K : LongInt;
Begin
  Hc := HairR[Lk.Hair Mod NHAIRC];
  Case Lk.HairS Of
    5 : { rases }
      If R >= 4 Then ZOval(Hx, Hy - R + R Div 3, R - 1, R Div 3, PD0 + 2, Col(Hc, 3));
  Else
    Begin
      ZOval(Hx, Hy - R Div 3, R + 1, R - R Div 4, PD0 + 2, Col(Hc, 4));
      If Front Then
        { frange : le visage reste visible }
        ZOval(Hx + Side, Hy - R + R Div 2, R, R Div 2, PD0 + 3, Col(Hc, 5))
      Else
        ZOval(Hx, Hy, R + 1, R, PD0 + 3, Col(Hc, 4));
      Case Lk.HairS Of
        1 : { longs }
          Begin
            ZSpan(Hy, Hx - R - 1, Hx - R + 1, PD0 + 1, Col(Hc, 3));
            For K := 0 To R + R Div 2 Do
            Begin
              ZSpan(Hy + K, Hx - R - 1, Hx - R + R Div 3, PD0 + 1, Col(Hc, 3));
              ZSpan(Hy + K, Hx + R - R Div 3, Hx + R + 1, PD0 + 1, Col(Hc, 3));
              If Not Front Then ZSpan(Hy + K, Hx - R, Hx + R, PD0 + 4, Col(Hc, 4));
            End;
          End;
        2 : ZBall(Hx - Side * 2, Hy - R - R Div 3, R Div 2 + 1, R Div 2, PD0 + 4, Hc, 4);   { chignon }
        3 : { queue de cheval }
          Begin
            If Front Then ZThick(Hx - Side * R, Hy - R Div 2, Hx - Side * (R + 2), Hy + R, MaxI(2, R Div 2), PD0 - 2, PD0 - 2, Col(Hc, 3))
            Else ZThick(Hx, Hy - R Div 2, Hx, Hy + R + 2, MaxI(2, R Div 2), PD0 + 4, PD0 + 4, Col(Hc, 3));
          End;
        4 : { boucles }
          For K := 0 To 5 Do
            ZBall(Hx + (R * ICos(K * 120 + 512)) Div 16384, Hy - R Div 3 + (R * ISin(K * 120 + 512)) Div 20000, R Div 3 + 1,
              R Div 3 + 1, PD0 + 3, Hc, 4);
      End;
    End;
  End;
  If Lk.Acc = AC_CAP Then
  Begin
    ZOval(Hx, Hy - R + 1, R + 1, R Div 2 + 1, PD0 + 5, Col(ClothR[Lk.Top Mod NCLOTH], 3));
    If Front Then ZSpan(Hy - R + R Div 2 + 1, Hx - R + Side * 2, Hx + R + Side * 3, PD0 + 6, Col(ClothR[Lk.Top Mod NCLOTH], 2));
  End;
End;

{ visage : yeux, bouche (humeur), lunettes, barbe }
Procedure DrawFaceS(Var Lk : TLook; Hx, Hy, R, Side, Md : LongInt);
Var Ex, Ec : LongInt;
Begin
  Ex := MaxI(1, R Div 2);
  Ec := EyeCol(Lk.Eyes);
  If R >= 5 Then
  Begin
    ZSpan(Hy, Hx - Ex + Side, Hx - Ex + Side + 1, PD0 + 5, C_WHITE);
    ZSpan(Hy, Hx + Ex - 1 + Side, Hx + Ex + Side, PD0 + 5, C_WHITE);
    ZPixel(Hx - Ex + Side + 1, Hy, PD0 + 6, Ec); ZPixel(Hx + Ex + Side, Hy, PD0 + 6, Ec);
  End
  Else
  Begin
    ZPixel(Hx - Ex + Side, Hy, PD0 + 5, C_BLACK); ZPixel(Hx + Ex + Side, Hy, PD0 + 5, C_BLACK);
  End;
  If Md >= 0 Then
  Begin
    If Md >= 60 Then
    Begin
      ZSpan(Hy + R Div 2, Hx - 1 + Side, Hx + 1 + Side, PD0 + 5, Col(R_RED, 3));
      ZPixel(Hx - 2 + Side, Hy + R Div 2 - 1, PD0 + 5, Col(R_RED, 3)); ZPixel(Hx + 2 + Side, Hy + R Div 2 - 1, PD0 + 5, Col(R_RED, 3));
    End
    Else If Md >= 35 Then ZSpan(Hy + R Div 2, Hx - 1 + Side, Hx + 1 + Side, PD0 + 5, Col(R_RED, 2))
    Else
    Begin
      ZSpan(Hy + R Div 2, Hx - 1 + Side, Hx + 1 + Side, PD0 + 5, Col(R_RED, 2));
      ZPixel(Hx - 2 + Side, Hy + R Div 2 + 1, PD0 + 5, Col(R_RED, 2)); ZPixel(Hx + 2 + Side, Hy + R Div 2 + 1, PD0 + 5, Col(R_RED, 2));
    End;
  End;
  If Lk.Acc = AC_GLASS Then
  Begin
    ZSpan(Hy - 1, Hx - Ex - 1 + Side, Hx + Ex + 1 + Side, PD0 + 7, C_BLACK);
  End;
  If (Lk.Acc = AC_BEARD) And (Lk.Sex = 1) Then
    ZOval(Hx + Side, Hy + R - R Div 3, R - 1, R Div 3 + 1, PD0 + 6, Col(HairR[Lk.Hair Mod NHAIRC], 3));
End;

{ un Viveo debout, assis, couche... ; (X, Y) : pied (canevas), D :
  profondeur, Sc : echelle, Md : humeur (-1 : pas d'expression) }
Procedure DrawBody(Var Lk : TLook; X, Y, D, Dir, An, Tm, Hold, Md : LongInt);
Var Vd, Side, Fr, H, Hip, Sh, Hx, Hy, R, Sk, Tc, Bc, Sw, Lx, Rx, Ly, Ry, Ax1, Ay1, Ax2, Ay2, Bx2, By2, W, Ph, Dx, Dy,
    Bob, Kn, Sx, Lg, Shoe, Hw : LongInt;
    Back, Sit, Dress : Boolean;
Begin
  PU := (Sc * 5 * 64 * AgeScale[Lk.Stage]) Div (1024 * 100);
  If PU < 20 Then PU := 20;
  PD0 := D;
  Vd := ViewDir(Dir);
  Back := (Vd >= 3) And (Vd <= 5);
  Case Vd Of
    0, 4 : Side := 0;
    1, 2, 3 : Side := -1;
  Else
    Side := 1;
  End;
  If Back Then Side := -Side;
  Sk := SkinR[Lk.Skin Mod NSKIN];
  Tc := ClothR[Lk.Top Mod NCLOTH]; Bc := ClothR[Lk.Bot Mod NCLOTH];
  If Lk.Uni >= 0 Then Begin Tc := Lk.Uni; Bc := Lk.Uni; End;
  Case Lk.Uni Of
    UN_COAT, UN_CHEF : Begin Tc := R_WHITE; Bc := R_GRAY; End;
    UN_POLICE : Begin Tc := R_BLUE; Bc := R_BLUE; End;
    UN_ARMY : Begin Tc := R_SAGE; Bc := R_SAGE; End;
    UN_SUIT : Begin Tc := R_GRAY; Bc := R_GRAY; End;
    UN_SPORT : Begin Tc := R_RED; Bc := R_WHITE; End;
    UN_DARK : Begin Tc := R_BLACK; Bc := R_BLACK; End;
    UN_FIRE : Begin Tc := R_ORANGE; Bc := R_BLACK; End;
    UN_MAID : Begin Tc := R_CYAN; Bc := R_CYAN; End;
    UN_GARDEN : Begin Tc := R_GREEN; Bc := R_WOOD; End;
    UN_REPAIR : Begin Tc := R_STEEL; Bc := R_STEEL; End;
    UN_BAILIFF : Begin Tc := R_GRAY; Bc := R_GRAY; End;
    UN_ROBE : Begin Tc := R_BLACK; Bc := R_BLACK; End;
  End;
  Dress := (Lk.TopS = 2) Or (Lk.Uni = UN_MAID) Or (Lk.Uni = UN_ROBE);
  Shoe := Col(R_BLACK, 2);
  { proportions : la tete est plus grosse chez les enfants }
  H := PP(30);
  If Lk.Stage <= AG_ENFANT Then R := PP(4) Else R := PP(3) + 1;
  R := MaxI(2, R);
  Hip := PP(14); Sh := PP(23);
  Hw := MaxI(1, PP(2));
  W := MaxI(2, PP(3));
  Ph := (Tm * 40) And 1023;
  Bob := 0;
  Sit := (An = AN_SIT) Or (An = AN_EAT) Or (An = AN_WATCH) Or (An = AN_TYPE) Or (An = AN_PIANO) Or (An = AN_TOILET) Or
         (An = AN_CHESS);
  { couche (lit, malaise) }
  If (An = AN_LIE) Or (An = AN_FAINT) Or (An = AN_BATH) Then
  Begin
    DirScr(Dir, Dx, Dy);
    If An = AN_FAINT Then DirScr(Dir + 256, Dx, Dy);
    { tete a l'oppose de la direction (vers l'oreiller) }
    Hx := X - (Dx * PP(11)) Div 64; Hy := Y - (Dy * PP(11)) Div 64 - PP(2);
    Lx := X + (Dx * PP(12)) Div 64; Ly := Y + (Dy * PP(12)) Div 64 - PP(1);
    If An = AN_BATH Then
    Begin
      ZBall(Hx, Hy - PP(2), R, R, D + 8, Sk, 5);
      DrawHair(Lk, Hx, Hy - PP(2), R, Vd, 0, True);
      Exit;
    End;
    If An = AN_LIE Then
      ZThick(Hx, Hy + PP(2), Lx, Ly, PP(7), D + 6, D + 6, Col(R_WHITE, 5))
    Else
    Begin
      ZThick(Hx, Hy + PP(1), (Hx + Lx) Div 2, (Hy + Ly) Div 2, PP(5), D + 4, D + 4, Col(Tc, 4));
      ZThick((Hx + Lx) Div 2, (Hy + Ly) Div 2, Lx, Ly, PP(4), D + 4, D + 4, Col(Bc, 3));
    End;
    ZBall(Hx, Hy, R, R, D + 8, Sk, 5);
    DrawHair(Lk, Hx, Hy, R, Vd, 0, True);
    If An = AN_LIE Then
    Begin
      { couverture par-dessus le corps }
      ZThick((Hx * 2 + Lx) Div 3, (Hy * 2 + Ly) Div 3 + PP(2), Lx, Ly + PP(1), PP(8), D + 9, D + 9, Col(R_BLUE, 4));
    End;
    Exit;
  End;
  Case An Of
    AN_DANCE : Bob := AbsI(ISin(Ph * 2)) * PP(2) Div 16384;
    AN_JOY : Bob := AbsI(ISin(Ph * 2)) * PP(4) Div 16384;
    AN_LAUGH : Bob := AbsI(ISin(Ph * 4)) * PP(1) Div 16384;
  End;
  Y := Y - Bob;
  { jambes }
  Sw := 0;
  If An = AN_WALK Then Sw := (ISin(Ph * 2) * PP(3)) Div 16384;
  If An = AN_DANCE Then Sw := (ISin(Ph) * PP(2)) Div 16384;
  Kn := PP(7);
  If Sit Then
  Begin
    { assis : cuisses vers l'avant, tibias vers le bas }
    DirScr(Dir, Dx, Dy);
    Hip := 0;
    Lx := X + (Dx * PP(7)) Div 64; Ly := Y + (Dy * PP(7)) Div 64;
    If Not Back Then
    Begin
      Limb(X - Hw, Y - PP(1), Lx - Hw, Ly - PP(1), W, Bc, 4);
      Limb(X + Hw, Y - PP(1), Lx + Hw, Ly - PP(1), W, Bc, 4);
      Limb(Lx - Hw, Ly - PP(1), Lx - Hw, Ly + PP(6), W - 1, Bc, 3);
      Limb(Lx + Hw, Ly - PP(1), Lx + Hw, Ly + PP(6), W - 1, Bc, 3);
      ZSpan(Ly + PP(6), Lx - Hw - 1, Lx - Hw + 1, D + 2, Shoe); ZSpan(Ly + PP(6), Lx + Hw - 1, Lx + Hw + 1, D + 2, Shoe);
    End;
    If An = AN_TOILET Then Y := Y + PP(1);
  End
  Else If (An = AN_REPAIR) Or (An = AN_CLEAN) Then
  Begin
    { a genoux / penche }
    Hip := PP(7);
    Limb(X - Hw, Y - Hip, X - Hw - Side * PP(3), Y - PP(1), W, Bc, 4);
    Limb(X + Hw, Y - Hip, X + Hw - Side * PP(3), Y - PP(1), W, Bc, 3);
    ZSpan(Y, X - Hw - 1 - Side * PP(4), X - Hw + 1 - Side * PP(4), D + 1, Shoe);
  End
  Else
  Begin
    Lg := Y - Hip;
    If Dress And (Lk.BotS <> 1) Then
    Begin
      Limb(X - Hw + Sw, Lg + PP(5), X - Hw + Sw, Y, W - 1, Sk, 4);
      Limb(X + Hw - Sw, Lg + PP(5), X + Hw - Sw, Y, W - 1, Sk, 4);
    End
    Else If Lk.BotS = 1 Then
    Begin
      Limb(X - Hw, Lg, X - Hw + Sw, Lg + Kn, W, Bc, 4); Limb(X + Hw, Lg, X + Hw - Sw, Lg + Kn, W, Bc, 3);
      Limb(X - Hw + Sw, Lg + Kn, X - Hw + Sw, Y, W - 1, Sk, 4); Limb(X + Hw - Sw, Lg + Kn, X + Hw - Sw, Y, W - 1, Sk, 3);
    End
    Else If Lk.BotS = 2 Then
    Begin
      Limb(X - Hw + Sw, Lg + PP(3), X - Hw + Sw, Y, W - 1, Sk, 4);
      Limb(X + Hw - Sw, Lg + PP(3), X + Hw - Sw, Y, W - 1, Sk, 4);
      ZTri(X - PP(4), Lg + PP(7), X + PP(4), Lg + PP(7), X, Lg - PP(1), D + 2, Col(Bc, 4));
    End
    Else
    Begin
      Limb(X - Hw, Lg, X - Hw + Sw, Y, W, Bc, 4);
      Limb(X + Hw, Lg, X + Hw - Sw, Y, W, Bc, 3);
    End;
    ZSpan(Y, X - Hw - 1 + Sw + Side, X - Hw + 1 + Sw + Side, D + 1, Shoe);
    ZSpan(Y, X + Hw - 1 - Sw + Side, X + Hw + 1 - Sw + Side, D + 1, Shoe);
  End;
  { corps }
  Hip := Y - Hip;
  Sh := Hip - PP(9);
  If An = AN_SAD Then Sh := Sh + PP(1);
  If Dress Then
    ZQuadS(X - PP(3), Sh, X + PP(3), Sh, X + PP(4), Hip + PP(6), X - PP(4), Hip + PP(6), D + 2, Col(Tc, 4))
  Else
    ZQuadS(X - PP(3), Sh, X + PP(3), Sh, X + PP(3) - 1, Hip, X - PP(3) + 1, Hip, D + 2, Col(Tc, 4));
  ZSpan(Sh, X - PP(3), X + PP(3), D + 3, Col(Tc, 5));
  If Not Back Then
  Begin
    If Lk.TopS = 1 Then ZTri(X - PP(1), Sh, X + PP(1), Sh, X, Sh + PP(2), D + 3, Col(R_WHITE, 7));
    If Lk.TopS = 3 Then
    Begin
      ZThick(X, Sh, X, Hip, MaxI(1, PP(1)), D + 3, D + 3, Col(R_WHITE, 6));
      ZThick(X - PP(3), Sh, X - PP(1), Hip, MaxI(1, PP(1)), D + 3, D + 3, Col(Tc, 2));
      ZThick(X + PP(3), Sh, X + PP(1), Hip, MaxI(1, PP(1)), D + 3, D + 3, Col(Tc, 2));
    End;
    If (Lk.Uni = R_BLUE) And (PP(4) >= 3) Then ZPixel(X - PP(2), Sh + PP(2), D + 4, Col(R_GOLD, 7));
  End;
  { bras }
  Ax1 := X - PP(3); Ay1 := Sh + 1; Bx2 := X + PP(3);
  Lx := Ax1 - PP(1); Ly := Hip; Rx := Bx2 + PP(1); Ry := Hip;
  Case An Of
    AN_WALK : Begin Ly := Hip - (ISin(Ph * 2) * PP(2)) Div 16384; Ry := Hip + (ISin(Ph * 2) * PP(2)) Div 16384; End;
    AN_EAT, AN_EATST : Begin Rx := X + PP(1); Ry := Sh - PP(1) + (AbsI(ISin(Ph)) * PP(4)) Div 16384; Lx := X - PP(2); Ly := Hip - PP(3); End;
    AN_TALK, AN_PHONE :
      Begin
        If An = AN_PHONE Then Begin Rx := X + PP(2); Ry := Sh - PP(3); End
        Else Begin Rx := Bx2 + PP(3); Ry := Sh + PP(2) + (ISin(Ph * 3) * PP(2)) Div 16384; End;
      End;
    AN_DANCE, AN_JOY : Begin Lx := Ax1 - PP(3); Ly := Sh - PP(5) + (ISin(Ph * 2) * PP(2)) Div 16384; Rx := Bx2 + PP(3); Ry := Sh - PP(5) - (ISin(Ph * 2) * PP(2)) Div 16384; End;
    AN_WAVE : Begin Rx := Bx2 + PP(2); Ry := Sh - PP(6) + (ISin(Ph * 4) * PP(1)) Div 16384; End;
    AN_ANGRY : Begin Lx := Ax1 - PP(2); Ly := Hip - PP(2); Rx := Bx2 + PP(2); Ry := Hip - PP(2); End;
    AN_FIGHT : Begin Lx := Ax1 - PP(4); Ly := Sh + (ISin(Ph * 5) * PP(3)) Div 16384; Rx := Bx2 + PP(4); Ry := Sh - (ISin(Ph * 5) * PP(3)) Div 16384; End;
    AN_COOK, AN_WASH, AN_TYPE, AN_PIANO, AN_FRIDGE, AN_CHESS, AN_REPAIR :
      Begin
        Lx := X - PP(2) + Side * PP(3); Ly := Sh + PP(4) + (ISin(Ph * 3) * PP(1)) Div 16384;
        Rx := X + PP(2) + Side * PP(3); Ry := Sh + PP(4) - (ISin(Ph * 3) * PP(1)) Div 16384;
      End;
    AN_READ, AN_GIFT : Begin Lx := X - PP(2) + Side * PP(2); Ly := Sh + PP(3); Rx := X + PP(2) + Side * PP(2); Ry := Sh + PP(3); End;
    AN_PAINT, AN_MIRROR : Begin Rx := Bx2 + Side * PP(4); Ry := Sh - PP(1) + (ISin(Ph * 2) * PP(2)) Div 16384; End;
    AN_LIFT : Begin Lx := Ax1 - PP(2); Rx := Bx2 + PP(2); Ly := Sh - PP(4) + (AbsI(ISin(Ph)) * PP(5)) Div 16384; Ry := Ly; End;
    AN_CLEAN : Begin Rx := Bx2 + Side * PP(5); Ry := Hip + PP(2) + (ISin(Ph * 3) * PP(1)) Div 16384; End;
    AN_SHOWER : Begin Lx := X - PP(2); Ly := Sh - PP(3) + (ISin(Ph * 4) * PP(1)) Div 16384; Rx := X + PP(2); Ry := Sh - PP(3) - (ISin(Ph * 4) * PP(1)) Div 16384; End;
    AN_TELESC : Begin Rx := X + Side * PP(4); Ry := Sh - PP(2); Lx := X + Side * PP(3); Ly := Sh - PP(1); End;
    AN_KISS : Begin Rx := Bx2 + Side * PP(3); Ry := Sh + PP(2); End;
    AN_WATCH, AN_SIT : Begin Lx := Ax1 + PP(1); Ly := Hip; Rx := Bx2 - PP(1); Ry := Hip; End;
    AN_SAD : Begin Lx := Ax1; Ly := Hip + PP(1); Rx := Bx2; Ry := Hip + PP(1); End;
  End;
  Limb(Ax1, Ay1, Lx, Ly, W - 1, Tc, 4);
  Limb(Bx2, Ay1, Rx, Ry, W - 1, Tc, 3);
  ZDisc(Lx, Ly, MaxI(0, PP(1) - 1), D + 4, Col(Sk, 5));
  ZDisc(Rx, Ry, MaxI(0, PP(1) - 1), D + 4, Col(Sk, 5));
  { objets tenus }
  Case Hold Of
    HO_PLATE, HO_DIRTY : ZOval((Lx + Rx) Div 2, (Ly + Ry) Div 2 - 1, PP(3), PP(1), D + 6, Col(R_WHITE, 7));
    HO_PIZZA : ZTri(Rx, Ry, Rx + PP(3), Ry - PP(2), Rx + PP(2), Ry + PP(1), D + 6, Col(R_GOLD, 6));
    HO_GIFT : Begin ZOval((Lx + Rx) Div 2, (Ly + Ry) Div 2, PP(2), PP(2), D + 6, Col(R_PURPLE, 5)); ZPixel((Lx + Rx) Div 2, (Ly + Ry) Div 2 - PP(2), D + 7, Col(R_GOLD, 7)); End;
  End;
  If An = AN_READ Then ZQuadS(Lx, Ly - PP(2), Rx, Ry - PP(2), Rx, Ry + 1, Lx, Ly + 1, D + 6, Col(R_BLUE, 4));
  If An = AN_PHONE Then ZThick(Rx, Ry, Rx, Ry - PP(2), 2, D + 6, D + 6, Col(R_RED, 4));
  If An = AN_PAINT Then ZThick(Rx, Ry, Rx + Side * PP(2), Ry - PP(2), 1, D + 6, D + 6, Col(R_WOOD, 3));
  If An = AN_COOK Then ZOval((Lx + Rx) Div 2 + Side * PP(2), Ly, PP(2), PP(1), D + 6, Col(R_BLACK, 3));
  { tete }
  Hx := X + Side; Hy := Sh - R - MaxI(1, PP(1));
  If An = AN_SAD Then Hy := Hy + 1;
  ZBall(Hx, Hy, R, R, D + 4, Sk, 5);
  If Not Back Then
  Begin
    If (An = AN_TALK) And ((Tm Div 6) Mod 2 = 0) Then Md := 30;
    If An = AN_ANGRY Then Md := 10;
    If (An = AN_LAUGH) Or (An = AN_JOY) Then Md := 90;
    DrawFaceS(Lk, Hx, Hy, R, Side, Md);
  End;
  DrawHair(Lk, Hx, Hy, R, Vd, Side, Not Back);
  If An = AN_SHOWER Then
    For Sx := 0 To 3 Do
      ZThick(Hx - PP(3) + Sx * PP(2), Hy - PP(8) + ((Tm + Sx * 5) Mod 8), Hx - PP(3) + Sx * PP(2), Hy - PP(6) + ((Tm + Sx * 5) Mod 8), 1, D + 9, D + 9, Col(R_WATER, 7));
  If An = AN_FIGHT Then
    For Sx := 0 To 5 Do
      ZDisc(X + (PP(6) * ICos(Sx * 170 + Tm * 30)) Div 16384, Sh + (PP(4) * ISin(Sx * 170 + Tm * 30)) Div 16384, PP(2), D + 12, Col(R_GRAY, 5));
End;

{ ---- portrait (buste) en 2D : S = taille du carre ---- }
{ ==================================================================== }
{ Partie 13b : rendu modele des Viveos (portraits, apercus, sprites)     }
{ Un Viveo est decrit par un champ de distance signe (SDF) : une union  }
{ LISSE (minimum polynomial, rayon de raccord K propre a chaque piece)  }
{ d'ellipsoides, de capsules coniques et d'anneaux. Le cou se fond dans }
{ la tete et dans les trapezes, les trapezes dans les epaules, les      }
{ epaules dans les bras, le torse dans le bassin et les cuisses : une   }
{ seule surface continue, sans coupure aux articulations. Les orbites,  }
{ les narines et le pavillon des oreilles sont creuses par soustraction }
{ lisse ; les coupes (ourlets, ligne des cheveux, paupieres) par des    }
{ plans ou par la table de la ligne des cheveux.                        }
{ Rendu : lancer de rayon orthographique (pas de sphere) dans le champ, }
{ par tuiles de 8 x 8 points qui ne gardent que les pieces qui les      }
{ touchent. Au point touche : normale par le gradient du champ, occlu-  }
{ sion ambiante (le champ est sonde le long de la normale : aisselles,  }
{ entre les jambes, sous le menton, au col), lumiere cle en haut a      }
{ gauche avec diffusion sous la peau (eclairage enveloppant), lumiere de }
{ remplissage froide, lumiere de contour, ciel et sol ; reflets selon   }
{ la matiere (peau satinee, cuir brillant, cheveux en bandeau anisotrope }
{ de Kajiya). Les textures sont calculees au point touche : meches qui  }
{ suivent l'ecoulement des cheveux, sourcils en poils, iris, cils,      }
{ barbe, rides, plis et coutures des vetements, boutons, lacets...      }
{ Anticrenelage : les points de bord (silhouette, changement de matiere }
{ ou de profondeur) sont recalcules avec 4 sous-points de plus, puis la }
{ couleur (en RVB) est convertie vers la palette par une table de 64 x  }
{ 64 x 64 entrees remplie a la demande. Chaque image est gardee en      }
{ cache ; en jeu, les images manquantes sont calculees petit a petit a  }
{ la minuterie (RWork) et l'ecran les montre des qu'elles sont pretes.  }
{ ==================================================================== }

Const
  RMAXW = 200; RMAXH = 240; RCSLOT = 48000; NRC = 24;
  NPRM = 230;
  RTL = 8; RNTX = 25; RNTY = 30; RTLN = 140;
  PK_ELL = 1; PK_CONE = 2; PK_RING = 3;
  CL_NONE = 0; CL_PLANE = 1; CL_OR = 2; CL_AND = 3; CL_HAIR = 4; CL_BEARD = 5;
  M_SKIN = 1; M_LIP = 2; M_EYE = 3; M_HAIR = 4; M_TOP = 5; M_BOT = 6; M_SHOE = 7; M_SOLE = 8; M_WHITE = 9;
  M_TIE = 10; M_BELT = 11; M_FRAME = 12; M_HAT = 13; M_BEARD = 14; M_GOLD = 15; M_BLANKET = 16;
  NMAT = 17;
  { roles des pieces (pour les textures) }
  RO_NONE = 0; RO_TORSO = 1; RO_NECK = 2; RO_ARM = 3; RO_LEG = 4; RO_HAND = 5; RO_HEAD = 6; RO_LIDU = 7;
  RO_LIDL = 8; RO_EYE = 9; RO_HAIRT = 10; RO_HAIRL = 11; RO_CURL = 12; RO_MUST = 13; RO_SKIRT = 14;
  RO_EAR = 15; RO_SLEEVE = 16; RO_COLLAR = 17; RO_SHOE = 18; RO_BRAID = 19; RO_LIP = 20; RO_BEARD = 21; RO_HAT = 22;
  { poses }
  PS_STAND = 0; PS_WALK = 1; PS_SIT = 2; PS_SITF = 3; PS_ARMSF = 4; PS_UP = 5; PS_WAVE = 6; PS_LIE = 7;

Var
  RBf : PBA;                     { image finale (indices de palette) }
  RCl, RDp : PLA;                { couleur RVB et profondeur de chaque point }
  RMt : PBA;                     { matiere (0 : vide) }
  RLut : PBA;                    { RVB (6 bits par couleur) -> palette }
  SqTb : PWA;                    { racine carree x 128 de 0..65535 }
  RW, RH, ROpaque : LongInt;
  NPr : LongInt;
  PKd, PCx, PCy, PCz, PBx, PBy, PBz, PRa, PRb, PL2, PEx, PEy, PEz, PWx, PWy, PWz, PRm, PKb, PMt, PSb, PRo,
  PCl, PN1x, PN1y, PN1z, PN1w, PN2x, PN2y, PN2z, PN2w, PDa, PDf, PX1, PX2, PY1, PY2, PZ1, PZ2 : Array[0..NPRM - 1] Of LongInt;
  TlN, TlT0, TlT1 : Array[0..RNTX * RNTY - 1] Of LongInt;
  TlL : PBA;
  CurT, CurN : LongInt;
  MapMat, MapPr : LongInt;
  { camera : droite, haut, vers la camera (x 16384), origine, pixel de l'origine, unites par point x 16 }
  CRx, CRy, CRz, CUx, CUy, CUz, CVx, CVy, CVz, COx, COy, COz, CPx, CPy, CUps, CFar : LongInt;
  LKx, LKy, LKz, LFx, LFy, LFz, LBx, LBy, LBz, LHx, LHy, LHz : LongInt;
  MtR, MtG, MtB, MtSp, MtSh, MtWr : Array[0..NMAT - 1] Of LongInt;
  { reperes du modele }
  HdX, HdY, HdZ, HdS, HlN : LongInt;
  HlT : Array[0..16] Of LongInt;           { ligne des cheveux (hu) selon l'azimut }
  RExpo, MEyeK, LipW, LipUp, LipArc, LipLo, RPxHu, NoseW, EyeY, MBlink, MLiner, MShadow, HairSt, HairPx, BeardSt, MSmile, MFem, MKid, MOld, MDet, MSkinI, MHairI, MTopS, MBotS, MJeans, MHl, MUni, MBab, MLowF, MEyeX : LongInt;
  NeckY, HemY, WaistY, ChestY, ShY, PelY, HipW, RAoR, RBgTop, RBgBot : LongInt;
  LidU : Array[0..1] Of LongInt;
  EyeC : Array[0..11] Of LongInt;           { 3..5 iris, 6..8 collerette, 9 = couleur de l'oeil gauche }
  REdge, Md0, MBald : LongInt;
  RStat : LongInt;
  { cache des images calculees }
  RcPool : PBA;
  RcA, RcB, RcC, RcW, RcH, RcUse, RcAx, RcAy : Array[0..NRC - 1] Of LongInt;
  RcClock : LongInt;                           { nombre d'evaluations du champ (mesure) }

{ ---- outils ---- }
Function FSq(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  If N < 65536 Then
  Begin
    If N <= 0 Then FSq := 0 Else FSq := SqTb^[N] Div 128;
    Exit;
  End;
  K := 1;
  While N >= 65536 Do Begin N := N Div 4; K := K * 2; End;
  FSq := (SqTb^[N] * K) Div 128;
End;

Function RHash(X, Y, Z : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := X * 374761393 + Y * 668265263 + Z * 1440662683;
  H := (H Xor ((H Shr 13) And $7FFFF)) * 1274126177;
  H := H Xor ((H Shr 16) And $FFFF);
  RHash := (H Shr 8) And 255;
End;

{ bruit de valeur 3D : coordonnees en 1/256 de cellule, resultat 0..255 }
Function RNz(X, Y, Z : LongInt) : LongInt;
Var Ix, Iy, Iz, Fx, Fy, Fz, A, B, C, D : LongInt;
Begin
  X := X + $4000000; Y := Y + $4000000; Z := Z + $4000000;
  Ix := X Div 256; Iy := Y Div 256; Iz := Z Div 256;
  Fx := X And 255; Fy := Y And 255; Fz := Z And 255;
  Fx := (Fx * Fx * (768 - 2 * Fx)) Div 65536;
  Fy := (Fy * Fy * (768 - 2 * Fy)) Div 65536;
  Fz := (Fz * Fz * (768 - 2 * Fz)) Div 65536;
  A := RHash(Ix, Iy, Iz); B := RHash(Ix + 1, Iy, Iz); A := A + ((B - A) * Fx) Div 256;
  C := RHash(Ix, Iy + 1, Iz); D := RHash(Ix + 1, Iy + 1, Iz); C := C + ((D - C) * Fx) Div 256;
  A := A + ((C - A) * Fy) Div 256;
  B := RHash(Ix, Iy, Iz + 1); C := RHash(Ix + 1, Iy, Iz + 1); B := B + ((C - B) * Fx) Div 256;
  C := RHash(Ix, Iy + 1, Iz + 1); D := RHash(Ix + 1, Iy + 1, Iz + 1); C := C + ((D - C) * Fx) Div 256;
  B := B + ((C - B) * Fy) Div 256;
  RNz := A + ((B - A) * Fz) Div 256;
End;

{ angle de (X, Z) sur 1024 pas : 0 vers +Z (devant), 256 vers +X }
Function RAtan(X, Z : LongInt) : LongInt;
Var Ax, Az, T, A : LongInt;
Begin
  Ax := AbsI(X); Az := AbsI(Z);
  If (Ax = 0) And (Az = 0) Then Begin RAtan := 0; Exit; End;
  If Ax <= Az Then
  Begin
    T := (Ax * 1024) Div Az;
    A := (T * (1024 + (280 * (1024 - T)) Div 1024)) Div 8192;
  End
  Else
  Begin
    T := (Az * 1024) Div Ax;
    A := 256 - (T * (1024 + (280 * (1024 - T)) Div 1024)) Div 8192;
  End;
  If Z < 0 Then A := 512 - A;
  If X < 0 Then A := -A;
  RAtan := A And 1023;
End;

{ puissance d'un facteur sur 1024 (P = 1, 2, 4, 8, 16, 32, 64) }
Function RPow(V, P : LongInt) : LongInt;
Begin
  If V <= 0 Then Begin RPow := 0; Exit; End;
  If V > 1024 Then V := 1024;
  While P > 1 Do Begin V := (V * V) Div 1024; P := P Div 2; End;
  RPow := V;
End;

Function SMin(A, B, K : LongInt) : LongInt;
Var H : LongInt;
Begin
  If A < B Then SMin := A Else SMin := B;
  If K <= 0 Then Exit;
  H := K - AbsI(A - B);
  If H <= 0 Then Exit;
  If A < B Then SMin := A - (H * H) Div (4 * K) Else SMin := B - (H * H) Div (4 * K);
End;

Function RNorm3(Var X, Y, Z : LongInt) : LongInt;
Var L : LongInt;
Begin
  { reduit les grands vecteurs (pas de debordement des carres) }
  While (AbsI(X) > 20000) Or (AbsI(Y) > 20000) Or (AbsI(Z) > 20000) Do
  Begin
    X := X Div 4; Y := Y Div 4; Z := Z Div 4;
  End;
  L := FSq(X * X + Y * Y + Z * Z);
  If L < 1 Then L := 1;
  X := (X * 1024) Div L; Y := (Y * 1024) Div L; Z := (Z * 1024) Div L;
  RNorm3 := L;
End;

Procedure RInit;
Var K, R : LongInt;
Begin
  MEyeK := 1024; MEyeX := 1000; RExpo := 1024;
  RBf := MemGet(RMAXW * RMAXH);
  RMt := MemGet(RMAXW * RMAXH);
  RCl := MemGet(RMAXW * RMAXH * 4);
  RDp := MemGet(RMAXW * RMAXH * 4);
  TlL := MemGet(RNTX * RNTY * RTLN);
  RLut := MemGet(262144);
  SqTb := MemGet(65536 * 2);
  R := 0;
  For K := 0 To 65535 Do
  Begin
    While (R + 1) * (R + 1) <= K * 16384 Do Inc(R);
    SqTb^[K] := R;
  End;
  RcPool := MemGet(NRC * RCSLOT);
  For K := 0 To NRC - 1 Do Begin RcA[K] := -1; RcB[K] := -1; RcC[K] := -1; RcUse[K] := 0; End;
  RcClock := 0;
End;

{ ---- les pieces du modele ---- }
Procedure PBox(I : LongInt);
Var M : LongInt;
Begin
  Case PKd[I] Of
    PK_ELL :
      Begin
        PX1[I] := PCx[I] - PEx[I]; PX2[I] := PCx[I] + PEx[I];
        PY1[I] := PCy[I] - PEy[I]; PY2[I] := PCy[I] + PEy[I];
        PZ1[I] := PCz[I] - PEz[I]; PZ2[I] := PCz[I] + PEz[I];
      End;
    PK_CONE :
      Begin
        M := MaxI(PRa[I], PRb[I]);
        PX1[I] := MinI(PCx[I], PCx[I] + PBx[I]) - M; PX2[I] := MaxI(PCx[I], PCx[I] + PBx[I]) + M;
        PY1[I] := MinI(PCy[I], PCy[I] + PBy[I]) - M; PY2[I] := MaxI(PCy[I], PCy[I] + PBy[I]) + M;
        PZ1[I] := MinI(PCz[I], PCz[I] + PBz[I]) - M; PZ2[I] := MaxI(PCz[I], PCz[I] + PBz[I]) + M;
      End;
  Else
    Begin
      M := PRa[I] + PRb[I];
      PX1[I] := PCx[I] - PBx[I] - M; PX2[I] := PCx[I] + PBx[I] + M;
      PY1[I] := PCy[I] - PBy[I] - M; PY2[I] := PCy[I] + PBy[I] + M;
      PZ1[I] := PCz[I] - PRb[I]; PZ2[I] := PCz[I] + PRb[I];
    End;
  End;
  M := PDa[I];
  PX1[I] := PX1[I] - M; PX2[I] := PX2[I] + M; PY1[I] := PY1[I] - M; PY2[I] := PY2[I] + M;
  PZ1[I] := PZ1[I] - M; PZ2[I] := PZ2[I] + M;
End;

Function PNew(Kd, K, Mt, Ro : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := NPr;
  If NPr < NPRM - 1 Then Inc(NPr);
  PKd[I] := Kd; PKb[I] := K; PMt[I] := Mt; PRo[I] := Ro; PSb[I] := 0; PCl[I] := CL_NONE; PDa[I] := 0; PDf[I] := 0;
  PNew := I;
End;

{ ellipsoide (centre, demi-axes) }
Function AddE(X, Y, Z, Rx, Ry, Rz, K, Mt, Ro : LongInt) : LongInt;
Var I, M : LongInt;
Begin
  I := PNew(PK_ELL, K, Mt, Ro);
  Rx := MaxI(2, Rx); Ry := MaxI(2, Ry); Rz := MaxI(2, Rz);
  M := MinI(Rx, MinI(Ry, Rz));
  PCx[I] := X; PCy[I] := Y; PCz[I] := Z;
  PEx[I] := Rx; PEy[I] := Ry; PEz[I] := Rz;   { gardes pour la boite }
  PRm[I] := M;
  PWx[I] := (M * 1024) Div Rx; PWy[I] := (M * 1024) Div Ry; PWz[I] := (M * 1024) Div Rz;
  PBox(I);
  PEx[I] := 524288 Div Rx; PEy[I] := 524288 Div Ry; PEz[I] := 524288 Div Rz;
  AddE := I;
End;

{ capsule conique de A (rayon Ra) a B (rayon Rb) }
Function AddC(Ax, Ay, Az, Ra, Bx, By, Bz, Rb, K, Mt, Ro : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := PNew(PK_CONE, K, Mt, Ro);
  PCx[I] := Ax; PCy[I] := Ay; PCz[I] := Az;
  PBx[I] := Bx - Ax; PBy[I] := By - Ay; PBz[I] := Bz - Az;
  PRa[I] := MaxI(1, Ra); PRb[I] := MaxI(1, Rb);
  PL2[I] := MaxI(1, PBx[I] * PBx[I] + PBy[I] * PBy[I] + PBz[I] * PBz[I]);
  PRm[I] := MaxI(PRa[I], PRb[I]);
  PBox(I);
  AddC := I;
End;

{ anneau : rectangle arrondi (demi-cotes Hx, Hy, coin Rc) dans le plan XY, tube Rt }
Function AddRing(X, Y, Z, Hx, Hy, Rc, Rt, K, Mt : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := PNew(PK_RING, K, Mt, RO_NONE);
  PCx[I] := X; PCy[I] := Y; PCz[I] := Z; PBx[I] := Hx; PBy[I] := Hy; PRa[I] := Rc; PRb[I] := Rt;
  PRm[I] := Rt * 4;
  PBox(I);
  AddRing := I;
End;

{ plan de coupe : on garde le cote ou (N.P) / 1024 + W < 0 }
Procedure PClip(I, Nx, Ny, Nz, Px, Py, Pz : LongInt);
Begin
  RNorm3(Nx, Ny, Nz);
  If PCl[I] = CL_NONE Then
  Begin
    PCl[I] := CL_PLANE;
    PN1x[I] := Nx; PN1y[I] := Ny; PN1z[I] := Nz; PN1w[I] := -(Nx * Px + Ny * Py + Nz * Pz) Div 1024;
  End
  Else
  Begin
    If PCl[I] = CL_PLANE Then PCl[I] := CL_AND;
    PN2x[I] := Nx; PN2y[I] := Ny; PN2z[I] := Nz; PN2w[I] := -(Nx * Px + Ny * Py + Nz * Pz) Div 1024;
  End;
End;

Procedure PDisp(I, A, F : LongInt);
Begin
  PDa[I] := A; PDf[I] := F;
  PBox(I);
  If PKd[I] = PK_ELL Then
  Begin
    { PBox a ete appelee avec les demi-axes : on les retrouve par PEx }
    PX1[I] := PCx[I] - 524288 Div PEx[I] - A; PX2[I] := PCx[I] + 524288 Div PEx[I] + A;
    PY1[I] := PCy[I] - 524288 Div PEy[I] - A; PY2[I] := PCy[I] + 524288 Div PEy[I] + A;
    PZ1[I] := PCz[I] - 524288 Div PEz[I] - A; PZ2[I] := PCz[I] + 524288 Div PEz[I] + A;
  End;
End;

{ ligne des cheveux : hauteur (hu) selon l'azimut (17 valeurs, 64 pas) }
Function HairLine(X, Y, Z : LongInt) : LongInt;
Var A, K, F, Yl, Hx, Hy, Hz : LongInt;
Begin
  Hx := ((X - HdX) * 1000) Div HdS; Hy := ((Y - HdY) * 1000) Div HdS; Hz := ((Z - HdZ) * 1000) Div HdS;
  If (Hy < 0) And (MLowF > 0) And (MLowF <> 1000) Then Hy := (Hy * 1000) Div MLowF;
  A := RAtan(Hx, Hz);
  If A > 512 Then A := 1024 - A;
  K := A Div 32; F := A And 31;
  Yl := HlT[K] + ((HlT[K + 1] - HlT[K]) * F) Div 32;
  { bord irregulier : petites meches }
  Yl := Yl + (RHash(A Div 3, 7, HairSt) And 15) - 8;
  HairLine := ((Yl - Hy) * HdS) Div 1000;
End;

{ ligne de la barbe : des favoris aux commissures, sous le nez (moustache a part) }
{ hauteur (hu) du bord superieur de la barbe selon l'azimut autour de la
  tete : sous la levre au milieu, remonte vers les commissures, suit la joue
  en diagonale jusqu'au favori devant l'oreille ; rien derriere l'oreille }
Const BdT : Array[0..10] Of LongInt = (-372, -330, -262, -190, -132, -90, -50, -6, 40, -320, -560);
Function BeardYc(Hx, Hz : LongInt) : LongInt;
Var A, K, F, Yc : LongInt;
Begin
  A := RAtan(Hx, Hz);
  If A > 512 Then A := 1024 - A;
  If A >= 320 Then Begin BeardYc := -560; Exit; End;
  K := A Div 32; F := A And 31;
  Yc := BdT[K] + ((BdT[K + 1] - BdT[K]) * F) Div 32;
  If (BeardSt = 3) And (A > 40) And (A < 280) Then Yc := Yc + 30;
  BeardYc := Yc + (RHash(A Div 2, 5, 3) And 7) - 4;
End;

Function BeardLine(X, Y, Z : LongInt) : LongInt;
Var Hx, Hy, Hz : LongInt;
Begin
  Hx := ((X - HdX) * 1000) Div HdS; Hy := ((Y - HdY) * 1000) Div HdS; Hz := ((Z - HdZ) * 1000) Div HdS;
  If (Hy < 0) And (MLowF > 0) And (MLowF <> 1000) Then Hy := (Hy * 1000) Div MLowF;
  BeardLine := ((Hy - BeardYc(Hx, Hz)) * HdS) Div 1000;
End;

{ distance a une piece }
Function PrimD(I, X, Y, Z : LongInt) : LongInt;
Var Dx, Dy, Dz, Qx, Qy, Qz, K0, K1, D, T, C, E : LongInt;
Begin
  Dx := X - PCx[I]; Dy := Y - PCy[I]; Dz := Z - PCz[I];
  Case PKd[I] Of
    PK_ELL :
      Begin
        Qx := (Dx * PEx[I]) Div 256; Qy := (Dy * PEy[I]) Div 256; Qz := (Dz * PEz[I]) Div 256;
        If (AbsI(Qx) > 26000) Or (AbsI(Qy) > 26000) Or (AbsI(Qz) > 26000) Then
        Begin
          { loin d'un ellipsoide mince : la boite suffit (et evite le debordement) }
          D := MaxI(AbsI(Dx) - 524288 Div PEx[I], MaxI(AbsI(Dy) - 524288 Div PEy[I], AbsI(Dz) - 524288 Div PEz[I]));
          PrimD := D; Exit;
        End;
        K0 := FSq(Qx * Qx + Qy * Qy + Qz * Qz);
        Qx := (Qx * PWx[I]) Div 1024; Qy := (Qy * PWy[I]) Div 1024; Qz := (Qz * PWz[I]) Div 1024;
        K1 := FSq(Qx * Qx + Qy * Qy + Qz * Qz);
        If K1 < 1 Then D := -PRm[I] Else D := ((K0 * (K0 - 2048)) Div K1) * PRm[I] Div 2048;
      End;
    PK_CONE :
      Begin
        T := Dx * PBx[I] + Dy * PBy[I] + Dz * PBz[I];
        If T <= 0 Then T := 0
        Else If T >= PL2[I] Then T := 1024
        Else If PL2[I] < 2000000 Then T := (T * 1024) Div PL2[I]
        Else T := T Div (PL2[I] Div 1024);
        Qx := Dx - (PBx[I] * T) Div 1024; Qy := Dy - (PBy[I] * T) Div 1024; Qz := Dz - (PBz[I] * T) Div 1024;
        D := FSq(Qx * Qx + Qy * Qy + Qz * Qz) - (PRa[I] + ((PRb[I] - PRa[I]) * T) Div 1024);
      End;
  Else
    Begin
      Qx := AbsI(Dx) - PBx[I]; Qy := AbsI(Dy) - PBy[I];
      If (Qx > 0) And (Qy > 0) Then E := FSq(Qx * Qx + Qy * Qy) Else E := MaxI(Qx, Qy);
      E := E - PRa[I];
      D := FSq(E * E + Dz * Dz) - PRb[I];
    End;
  End;
  If PCl[I] <> CL_NONE Then
  Begin
    If PCl[I] = CL_HAIR Then C := HairLine(X, Y, Z)
    Else If PCl[I] = CL_BEARD Then C := BeardLine(X, Y, Z)
    Else
    Begin
      C := (PN1x[I] * X + PN1y[I] * Y + PN1z[I] * Z) Div 1024 + PN1w[I];
      If PCl[I] <> CL_PLANE Then
      Begin
        E := (PN2x[I] * X + PN2y[I] * Y + PN2z[I] * Z) Div 1024 + PN2w[I];
        If PCl[I] = CL_OR Then C := MinI(C, E) Else C := MaxI(C, E);
      End;
    End;
    If C > D Then D := C;
  End;
  If (PDa[I] > 0) And (D < PDa[I] * 2) Then
    D := D + ((RNz(X * PDf[I] Div 4, Y * PDf[I] Div 16, Z * PDf[I] Div 4) - 128) * PDa[I]) Div 128;
  PrimD := D;
End;

{ le champ : union lisse des pieces de la tuile courante }
Function Map(X, Y, Z : LongInt) : LongInt;
Var J, I, D, Di, Db, E, Best : LongInt;
Begin
  D := 1000000; Best := 1000000; MapMat := 0; MapPr := -1;
  Inc(RStat);
  For J := CurT To CurT + CurN - 1 Do
  Begin
    I := TlL^[J];
    Db := 0;
    If X < PX1[I] Then Db := PX1[I] - X Else If X > PX2[I] Then Db := X - PX2[I];
    If Y < PY1[I] Then E := PY1[I] - Y Else If Y > PY2[I] Then E := Y - PY2[I] Else E := 0;
    If E > Db Then Db := E;
    If Z < PZ1[I] Then E := PZ1[I] - Z Else If Z > PZ2[I] Then E := Z - PZ2[I] Else E := 0;
    If E > Db Then Db := E;
    If PSb[I] = 0 Then
    Begin
      If Db >= D + PKb[I] Then Continue;
      Di := PrimD(I, X, Y, Z);
      { matiere : la piece dont la surface est la plus proche (une piece
        enfermee dans une autre, l'oeil sous la paupiere, a un Di negatif) }
      If AbsI(Di) < Best Then Begin Best := AbsI(Di); MapMat := PMt[I]; MapPr := I; End;
      D := SMin(D, Di, PKb[I]);
    End
    Else
    Begin
      If Db >= PKb[I] - D Then Continue;
      Di := PrimD(I, X, Y, Z);
      D := -SMin(-D, Di, PKb[I]);
    End;
  End;
  Map := D;
End;

{ ---- camera orthographique : Yaw autour de la verticale, Pitch vers le bas ---- }
Procedure RCam(Yaw, Pitch, Ox, Oy, Oz, Px, Py, Ups16 : LongInt);
Var Sy, Cy, Sp, Cp : LongInt;
Begin
  Sy := ISin(Yaw And 1023); Cy := ICos(Yaw And 1023); Sp := ISin(Pitch And 1023); Cp := ICos(Pitch And 1023);
  CVx := (Sy * Cp) Div 16384; CVy := Sp; CVz := (Cy * Cp) Div 16384;
  CRx := Cy; CRy := 0; CRz := -Sy;
  CUx := -(Sy * Sp) Div 16384; CUy := Cp; CUz := -(Cy * Sp) Div 16384;
  COx := Ox; COy := Oy; COz := Oz; CPx := Px; CPy := Py; CUps := MaxI(1, Ups16);
  CFar := 9000;
  { taille d'un point en hu (les traits fins restent visibles en petit) }
  RPxHu := (CUps * 1000) Div (16 * MaxI(1, HdS));
End;

{ lumieres donnees dans l'espace de la camera (x, y, z sur 1024) -> modele }
Procedure RLight(Var Lx, Ly, Lz : LongInt; Ax, Ay, Az : LongInt);
Begin
  Lx := (CRx * Ax + CUx * Ay + CVx * Az) Div 16384;
  Ly := (CRy * Ax + CUy * Ay + CVy * Az) Div 16384;
  Lz := (CRz * Ax + CUz * Ay + CVz * Az) Div 16384;
  RNorm3(Lx, Ly, Lz);
End;

Procedure RLights;
Begin
  RLight(LKx, LKy, LKz, -330, 420, 860);    { cle : en haut a gauche, presque de face (~30 degres) }
  RLight(LFx, LFy, LFz, 700, -40, 720);     { remplissage : a droite, devant }
  RLight(LBx, LBy, LBz, 560, 420, -720);    { contour : derriere, a droite }
  LHx := LKx + CVx Div 16; LHy := LKy + CVy Div 16; LHz := LKz + CVz Div 16;
  RNorm3(LHx, LHy, LHz);
End;

{ tuiles : chaque tuile garde la liste des pieces dont la boite projetee la touche }
Procedure RTiles;
Var I, K, Ntx, Nty, Cx, Cy, Cz, U, V, W, U1, U2, V1, V2, W1, W2, M, Tx, Ty, Tx1, Tx2, Ty1, Ty2, T : LongInt;
Begin
  Ntx := (RW + RTL - 1) Div RTL; Nty := (RH + RTL - 1) Div RTL;
  For K := 0 To RNTX * RNTY - 1 Do Begin TlN[K] := 0; TlT0[K] := 999999; TlT1[K] := -999999; End;
  For I := 0 To NPr - 1 Do
  Begin
    M := PKb[I] + RAoR;
    U1 := 999999; U2 := -999999; V1 := 999999; V2 := -999999; W1 := 999999; W2 := -999999;
    For K := 0 To 7 Do
    Begin
      If K And 1 = 0 Then Cx := PX1[I] - M Else Cx := PX2[I] + M;
      If K And 2 = 0 Then Cy := PY1[I] - M Else Cy := PY2[I] + M;
      If K And 4 = 0 Then Cz := PZ1[I] - M Else Cz := PZ2[I] + M;
      Cx := Cx - COx; Cy := Cy - COy; Cz := Cz - COz;
      U := (Cx * CRx + Cy * CRy + Cz * CRz) Div 16384;
      V := (Cx * CUx + Cy * CUy + Cz * CUz) Div 16384;
      W := (Cx * CVx + Cy * CVy + Cz * CVz) Div 16384;
      If U < U1 Then U1 := U; If U > U2 Then U2 := U;
      If V < V1 Then V1 := V; If V > V2 Then V2 := V;
      If W < W1 Then W1 := W; If W > W2 Then W2 := W;
    End;
    Tx1 := CPx + (U1 * 16) Div CUps - 1; Tx2 := CPx + (U2 * 16) Div CUps + 1;
    Ty1 := CPy - (V2 * 16) Div CUps - 1; Ty2 := CPy - (V1 * 16) Div CUps + 1;
    If (Tx2 < 0) Or (Ty2 < 0) Or (Tx1 >= RW) Or (Ty1 >= RH) Then Continue;
    Tx1 := MaxI(0, Tx1) Div RTL; Tx2 := MinI(RW - 1, Tx2) Div RTL;
    Ty1 := MaxI(0, Ty1) Div RTL; Ty2 := MinI(RH - 1, Ty2) Div RTL;
    For Ty := Ty1 To Ty2 Do
      For Tx := Tx1 To Tx2 Do
      Begin
        T := Ty * RNTX + Tx;
        If TlN[T] < RTLN Then
        Begin
          TlL^[T * RTLN + TlN[T]] := I; Inc(TlN[T]);
          If PSb[I] = 0 Then
          Begin
            If CFar - W2 < TlT0[T] Then TlT0[T] := CFar - W2;
            If CFar - W1 > TlT1[T] Then TlT1[T] := CFar - W1;
          End;
        End;
      End;
  End;
End;

{ ---- textures et eclairage ---- }
Var
  TxMt, TxR, TxG, TxB, TxSp, TxSh, TxWr, TxAo, TxHair, TxGlow, TxStr, TxTx, TxTy, TxTz, TxHs : LongInt;

{ melange de la couleur courante vers (R, G, B) : A sur 256 }
Procedure TMix(R, G, B, A : LongInt);
Begin
  If A <= 0 Then Exit;
  If A > 256 Then A := 256;
  TxR := TxR + ((R - TxR) * A) Div 256;
  TxG := TxG + ((G - TxG) * A) Div 256;
  TxB := TxB + ((B - TxB) * A) Div 256;
End;

{ multiplie la couleur courante par F / 1024 }
Procedure TMul(F : LongInt);
Begin
  TxR := (TxR * F) Div 1024; TxG := (TxG * F) Div 1024; TxB := (TxB * F) Div 1024;
End;

Procedure TMat(M : LongInt);
Begin
  TxR := MtR[M]; TxG := MtG[M]; TxB := MtB[M]; TxSp := MtSp[M]; TxSh := MtSh[M]; TxWr := MtWr[M];
End;

{ trait doux : 256 sur la ligne, 0 a la distance W (D, W en hu) }
Function TLine(D, W : LongInt) : LongInt;
Begin
  D := AbsI(D);
  If D >= W Then TLine := 0 Else TLine := ((W - D) * 256) Div W;
End;

{ distance (hu) du point (X, Y) au segment (Ax, Ay) - (Bx, By) }
Function TSeg(X, Y, Ax, Ay, Bx, By : LongInt) : LongInt;
Var Dx, Dy, L, T, Qx, Qy : LongInt;
Begin
  Dx := Bx - Ax; Dy := By - Ay; L := Dx * Dx + Dy * Dy;
  If L < 1 Then L := 1;
  T := ((X - Ax) * Dx + (Y - Ay) * Dy) * 256 Div L;
  If T < 0 Then T := 0; If T > 256 Then T := 256;
  Qx := X - Ax - (Dx * T) Div 256; Qy := Y - Ay - (Dy * T) Div 256;
  TSeg := FSq(Qx * Qx + Qy * Qy);
End;

Procedure TPert(Var Nx, Ny, Nz : LongInt; Dx, Dy, Dz : LongInt);
Begin
  Nx := Nx + Dx; Ny := Ny + Dy; Nz := Nz + Dz;
  RNorm3(Nx, Ny, Nz);
End;

{ masque de la barbe (0..256) en coordonnees de la tete (hu) }
Function BeardMask(Hx, Hy, Hz, St : LongInt) : LongInt;
Var Ax, Yc, M, E, Mo : LongInt;
Begin
  BeardMask := 0;
  If Hz < -120 Then Exit;
  Ax := AbsI(Hx);
  Mo := 0;
  Case St Of
    0 : { bouc et moustache }
      Begin
        If Ax > 150 Then Exit;
        Yc := -380 + (Ax * Ax) Div 400;
        If Hy > Yc Then M := 0 Else M := MinI(256, (Yc - Hy) * 12);
        If Hy < -560 Then M := 0;
      End;
    1, 3 : { barbe courte / pleine : le meme bord que le volume, adouci }
      Begin
        Yc := BeardYc(Hx, Hz) + 12;
        If Hy > Yc Then M := MaxI(0, 256 - (Hy - Yc) * 8) Else M := 256;
        If Hy < -640 Then M := MaxI(0, 256 - (-640 - Hy) * 6);
      End;
  Else
    Begin
      { ombre de barbe (rasee de pres) }
      If Ax > 320 Then Exit;
      Yc := -60 - ((320 - Ax) * 200) Div 320;
      If Hy > Yc Then M := MaxI(0, 256 - (Hy - Yc) * 8) Else M := 256;
      If Hy < -600 Then M := 0;
    End;
  End;
  { la bouche reste libre }
  E := ((Hx * Hx) * 100) Div (125 * 125) + (((Hy + 322) * (Hy + 322)) * 100) Div (44 * 44);
  If E < 100 Then M := 0 Else If E < 160 Then M := (M * (E - 100)) Div 60;
  BeardMask := M;
End;

{ les coiffures (HairS) : longueur (0 courte, 1 menton, 2 epaules,
  3 longue), frange (1 droite, 2 rideau, 3 meche de cote), ondulation
  (1 ondulee, 2 boucles), raie (0 milieu, 1 cote, 2 aucune), attache
  (1 chignon haut, 2 chignon bas, 3 queue, 4 tresses, 5 frisee/afro,
  6 rasee, 7 en brosse), epaisseur de la calotte, degrade }
Const
  HsLenT : Array[0..NHAIRS - 1] Of LongInt = (0, 3, 0, 0, 0, 0, 0, 3, 1, 0, 3, 3, 3, 2, 1, 0, 2, 0, 0, 1);
  HsFrT : Array[0..NHAIRS - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 3, 2, 0, 0, 0);
  HsWvT : Array[0..NHAIRS - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 0, 1, 0, 1, 0, 0, 0);
  HsPartT : Array[0..NHAIRS - 1] Of LongInt = (2, 0, 2, 2, 2, 2, 1, 1, 0, 0, 2, 0, 1, 1, 1, 2, 0, 0, 2, 1);
  HsXT : Array[0..NHAIRS - 1] Of LongInt = (0, 0, 1, 3, 5, 6, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 2, 7, 0);
  HsTT : Array[0..NHAIRS - 1] Of LongInt = (16, 24, 22, 22, 0, 7, 30, 24, 26, 14, 24, 24, 26, 24, 28, 22, 28, 22, 26, 26);
  HsLayT : Array[0..NHAIRS - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0);

{ ouverture de l'oeil en amande (Lx vers la tempe, Ly depuis le centre de
  l'oeil, en hu) : rend 1 dedans ; Yu, Yl = bords superieur et inferieur a
  cet endroit, T = position le long de l'oeil (-1024 coin interne, +1024
  coin externe). Le coin interne est plus bas et pointu, l'externe un peu
  plus haut ; la paupiere superieure est plus bombee que l'inferieure et
  couvre le haut de l'iris, l'inferieure l'effleure. }
Function EyeAlm(Lx, Ly : LongInt; Var Yu, Yl, T : LongInt) : LongInt;
Var W, U, Tc, Fu, Yb, Au, Al : LongInt;
Begin
  If MKid <> 0 Then W := 60 Else W := 57;
  T := (Lx * 1024) Div W;
  Tc := Clamp(T, -1024, 1024);
  U := 1024 - (Tc * Tc) Div 1024;
  { bebe et bambin : yeux ronds, ouverts, sans pente vers le coin interne }
  If MBab > 0 Then Yb := -3 + (Tc * (5 - MBab * 3)) Div 1024 Else Yb := -3 + (Tc * 5) Div 1024;
  Au := 17 + MFem * 2 + MKid * 3 + MBab * 7;
  If (MOld <> 0) And (Tc > 0) Then Au := Au - (Tc * 6) Div 1024;
  Al := 22 + MKid * 2 + MBab * 3;
  Fu := (U * (1536 - U Div 2)) Div 1024;
  Yu := Yb + (Au * Fu) Div 1024;
  Yl := Yb - (Al * U) Div 1024;
  If MBlink > 0 Then Yu := Yu - ((Yu - Yl) * MBlink) Div 256;
  If (AbsI(T) < 1024) And (Ly < Yu) And (Ly > Yl) Then EyeAlm := 1 Else EyeAlm := 0;
End;

{ couleur des fards (maquillage des yeux : 1..7) }
Const FardRGB : Array[0..7] Of LongInt = (0, $8A6A5A, $4A78C0, $4E8A5A, $8A5AA0, $3A3236, $3A3236, $D07A50);

{ la peau autour de l'ouverture : fard, pli, cils, eye-liner, paupiere
  inferieure (appele pour le globe hors de l'amande et pour la peau voisine) }
Procedure EyeLid(Lx, Ly, Yu, Yl, T : LongInt);
Var D, Lw, A, Cr, Yt, C : LongInt;
Begin
  Cr := Yu + 11 + MFem * 2 + MKid * 2 - MOld * 3;
  { fard en degrade de la ligne des cils vers le pli }
  If (MShadow > 0) And (MShadow <> 6) And (Ly > Yu - 2) And (Ly < Cr + 16) And (T > -1100) And (T < 1250) Then
  Begin
    C := FardRGB[MShadow];
    A := ((Cr + 16 - Ly) * 190) Div MaxI(1, Cr + 16 - Yu);
    If T > 1024 Then A := (A * (1250 - T)) Div 226;
    If T < -900 Then A := (A * (1100 + T)) Div 200;
    TMix((C Shr 16) And 255, (C Shr 8) And 255, C And 255, Clamp(A, 0, 190));
  End;
  { le pli de la paupiere : trait fin plus fonce, la peau claire au-dessus }
  If (T > -1000) And (T < 1100) And (MBab < 2) Then
  Begin
    D := Ly - Cr;
    If AbsI(D) < 4 Then TMul(1024 - (4 - AbsI(D)) * 36)
    Else If (D >= 4) And (D < 12) Then TMul(1030);
  End;
  { cils : trait fonce qui s'epaissit vers le coin externe }
  If MFem <> 0 Then Lw := 6 + (MaxI(0, T) * 6) Div 1024 Else Lw := 4 + (MaxI(0, T) * 3) Div 1024;
  If MKid <> 0 Then Lw := Lw - 1;
  If MBab = 2 Then Lw := Lw - 1;
  If MLiner <> 0 Then Lw := Lw + 2;
  Lw := MaxI(Lw, (RPxHu * 3) Div 4);
  D := Ly - Yu;
  If (T > -1024) And (T < 1024) And (D > -2) And (D < Lw + 2) Then
  Begin
    If D > Lw Then A := ((Lw + 2 - D) * 230) Div 2 Else A := 230;
    If T < -800 Then A := (A * (1024 + T)) Div 224;
    TMix(24, 16, 16, A);
  End;
  { coin externe : les cils (et l'eye-liner) se prolongent en pointe }
  If (T >= 900) And ((MFem <> 0) Or (MLiner <> 0)) And (MKid = 0) Then
  Begin
    Yt := Yu + ((T - 900) * 7) Div 256;
    If MLiner <> 0 Then C := 1400 Else C := 1180;
    If T < C Then
    Begin
      D := AbsI(Ly - Yt - Lw Div 2);
      A := ((C - T) * Lw) Div (C - 900);
      If D < A Then TMix(24, 16, 16, 220);
    End;
  End;
  { cils feminins : petites pointes vers le haut et l'exterieur }
  If (MFem <> 0) And (MKid = 0) And (T > 200) And (T < 1200) And (D >= Lw) And (D < Lw + 7) Then
    If RHash((Lx * 4 - (Ly - Yu) * 3) Div 6, 3, 9) And 3 = 0 Then TMix(26, 18, 18, 170);
  { paupiere inferieure : trait tres leger, ombre douce dessous }
  D := Yl - Ly;
  If (T > -1024) And (T < 1024) And (D >= -1) Then
  Begin
    If D < 3 Then TMix(150, 92, 88, 60)
    Else If D < 12 Then TMul(1024 - (12 - D) * 4);
    If (MLiner <> 0) And (D < 4) And (T > 0) Then TMix(30, 22, 22, 120);
  End;
End;

{ bouche (hu, coordonnees de la tete) : rend 1 sur le vermillon des levres.
  Ym = ligne de fermeture (coins selon l'humeur, tubercule au centre),
  Yt = bord de la levre superieure (arc de Cupidon : deux sommets arrondis
  et un creux central), Yb = bord de la levre inferieure (plus pleine,
  arrondie), U = 1024 au milieu, 0 aux commissures. }
Function LipAt(Hx, Hy : LongInt; Var Ym, Yt, Yb, U : LongInt) : LongInt;
Var T, S, Pk, Hu, Hl : LongInt;
Begin
  LipAt := 0;
  T := (AbsI(Hx) * 1024) Div MaxI(1, LipW);
  Ym := -318 + MSmile; Yt := Ym; Yb := Ym; U := 0;
  If T >= 1024 Then Exit;
  U := 1024 - (T * T) Div 1024;
  Ym := -318 + (MSmile * (1024 - U)) Div 1024;
  If T < 240 Then Ym := Ym - (4 * (240 - T)) Div 240;
  Pk := 300;
  If T <= Pk Then
  Begin
    S := ((Pk - T) * 1024) Div Pk;
    Hu := LipUp - (LipArc * ((S * S) Div 1024)) Div 1024;
  End
  Else
  Begin
    S := ((T - Pk) * 1024) Div (1024 - Pk);
    Hu := (LipUp * (1024 - (S * S) Div 1024)) Div 1024;
  End;
  Yt := Ym + Hu;
  Hl := (LipLo * ((FSq(U * 1024) * 3 + U) Div 4)) Div 1024;
  Yb := Ym - Hl;
  If (Hy < Yt) And (Hy > Yb) Then LipAt := 1;
End;

{ peinture des levres et de leur pourtour (Mt devient M_LIP sur le vermillon) }
Procedure LipPaint(X, Y, Z, Hx, Hy : LongInt; Var Nx, Ny, Nz, Mt : LongInt);
Var Ym, Yt, Yb, U, D, A, N1, In_, W : LongInt;
Begin
  In_ := LipAt(Hx, Hy, Ym, Yt, Yb, U);
  If In_ <> 0 Then
  Begin
    Mt := M_LIP; TMat(M_LIP);
    { ridules verticales fines, plus fonce vers la ligne de fermeture }
    N1 := RNz(X * 40, Y * 3, Z * 40);
    TMul(985 + (N1 - 128) Div 5);
    If Hy > Ym Then
    Begin
      { levre superieure : tournee vers le bas, plus foncee }
      D := Hy - Ym;
      TMul(900 + (D * 120) Div MaxI(1, Yt - Ym));
      TPert(Nx, Ny, Nz, 0, -260 + ((Hy - Ym) * 300) Div MaxI(1, Yt - Ym), 0);
    End
    Else
    Begin
      { levre inferieure : pleine, eclairee au centre, ombre en dessous }
      D := Ym - Hy;
      A := (D * 1024) Div MaxI(1, Ym - Yb);
      TPert(Nx, Ny, Nz, 0, 340 - (A * 700) Div 1024, 0);
      If D < 6 Then TMul(880 + D * 20);
      If (A > 250) And (A < 620) And (U > 500) Then TxSp := TxSp + 60;
    End;
    { la ligne de fermeture, ondulee ; entrouverte quand il rit (dents) }
    D := AbsI(Hy - Ym);
    If (MSmile >= 16) And (RPxHu <= 18) And (U > 600) And (Hy > Ym - 4) And (Hy < Ym + 3) Then
    Begin
      Mt := M_WHITE; TxR := 226; TxG := 220; TxB := 206; TxSp := 40;
      If AbsI(Hx) Mod 22 < 2 Then TMul(880);
    End
    Else
    Begin
      { en petit : un trait d'au moins 0,8 point, levres plus soutenues }
      W := MaxI(4, (RPxHu * 4) Div 10);
      If D < W Then TMix(70, 28, 30, ((W - D) * 200) Div W);
      If RPxHu > 18 Then TMix(150, 50, 56, 70);
    End;
  End
  Else
  Begin
    { bord blanc au-dessus de l'arc, ombre sous la levre inferieure,
      fossette des commissures }
    If (U > 0) And (Hy >= Yt) And (Hy < Yt + 4) Then TMul(1030);
    If (U > 0) And (Hy <= Yb) And (Hy > Yb - 22) Then TMul(1024 - ((22 - (Yb - Hy)) * 150) Div 22);
    D := FSq((AbsI(Hx) - LipW) * (AbsI(Hx) - LipW) + (Hy - Ym) * (Hy - Ym));
    If D < 12 Then TMul(1024 - (12 - D) * 14);
  End;
End;

Procedure RTex(X, Y, Z : LongInt; Var Nx, Ny, Nz : LongInt; Var Mt : LongInt);
Var Ro, Hx, Hy, Hz, K, A, D, N1, N2, Ex, Ey, Ez, Rr, Ir, E, Side, Q, W, L, Ly, Yc, Lx, Tl : LongInt;
Begin
  TMat(Mt);
  TxAo := 1024; TxHair := 0; TxGlow := 0;
  If MapPr >= 0 Then Ro := PRo[MapPr] Else Ro := RO_NONE;
  Hx := ((X - HdX) * 1000) Div HdS; Hy := ((Y - HdY) * 1000) Div HdS; Hz := ((Z - HdZ) * 1000) Div HdS;
  If (Hy < 0) And (MLowF > 0) And (MLowF <> 1000) Then Hy := (Hy * 1000) Div MLowF;
  If X > HdX Then Side := 1 Else Side := -1;
  { le torse : haut ou bas selon la ligne de l'ourlet, encolure, ceinture }
  If ((Mt = M_TOP) Or (Mt = M_BOT)) And (Ro = RO_TORSO) Then
  Begin
    If (MBotS = 3) Or (Y >= HemY - (X * X) Div 6000 + 10) Then Mt := M_TOP Else Mt := M_BOT;
    TMat(Mt);
    If (Mt = M_BOT) And (MTopS <> 0) And (MTopS <> 5) And (MBotS = 0) And (Y > HemY - 110) And (Y < HemY + 20) Then
    Begin
      { ceinture de cuir et boucle }
      Mt := M_BELT; TMat(Mt);
      If (Z > 0) And (AbsI(X) < 70) Then
      Begin
        TMat(M_GOLD);
        If (AbsI(X) < 40) And (Y > HemY - 80) And (Y < HemY - 10) Then TMul(600);
      End;
      If (Y > HemY - 20) Or (Y < HemY - 95) Then TMul(780);
    End;
  End;
  Case Mt Of
    M_SKIN :
      Begin
        N1 := RNz(X * 2, Y * 2, Z * 2);
        TMul(1000 + (N1 - 128) Div 6);
        If (Ro = RO_HEAD) Or (Ro = RO_LIDU) Or (Ro = RO_LIDL) Or (Ro = RO_NECK) Or (Ro = RO_EAR) Or (Ro = RO_LIP) Then
        Begin
          { paupieres : ligne des cils, ombre a paupieres }
          If (Ro = RO_LIDU) And (MapPr >= 0) Then
          Begin
            D := -((PN1x[MapPr] * X + PN1y[MapPr] * Y + PN1z[MapPr] * Z) Div 1024 + PN1w[MapPr]);
            D := (D * 1000) Div HdS;
            If MFem <> 0 Then L := 15 Else L := 9;
            If MKid <> 0 Then L := L + 2;
            If D < L Then TMix(28, 20, 22, 256 - (D * 120) Div L)
            Else If (MFem <> 0) And (MKid = 0) Then TMix(150, 110, 120, 70)
            Else TMix(TxR - 40, TxG - 40, TxB - 30, 60);
            { cils de la femme : petites pointes vers l'exterieur }
            If (MFem <> 0) And (D < L + 10) And (RHash((Hx * Side) Div 9, 3, 1) And 1 = 0) And (AbsI(Hx) > 140) Then
              TMix(30, 20, 20, 200);
          End;
          If (Ro = RO_LIDL) And (MapPr >= 0) Then
          Begin
            D := -((PN1x[MapPr] * X + PN1y[MapPr] * Y + PN1z[MapPr] * Z) Div 1024 + PN1w[MapPr]);
            D := (D * 1000) Div HdS;
            If D < 6 Then TMix(90, 56, 52, 150);
          End;
          If (Ro = RO_HEAD) Or (Ro = RO_NECK) Or (Ro = RO_LIP) Then
          Begin
            { sourcils en poils }
            Q := AbsI(Hx) - 132;
            If (AbsI(Q) < 108) And (Hz > 120) And (Hy > 30) And (Hy < 170) Then
            Begin
              If MFem <> 0 Then Begin Yc := 92 + (34 * (11664 - Q * Q)) Div 11664 - Q Div 8; W := 13; End
              Else Begin Yc := 88 + (20 * (11664 - Q * Q)) Div 11664 - Q Div 12; W := 21; End;
              If MKid <> 0 Then W := W - 3;
              { en petit : au moins 1,2 point d'epaisseur, sourcil continu }
              W := MaxI(W, (RPxHu * 6) Div 10);
              W := W - (MaxI(0, Q) * W) Div 220;
              If Q < -80 Then W := (W * (108 + Q + 28)) Div 56;
              D := AbsI(Hy - Yc);
              If (D < W) And (W > 0) Then
              Begin
                { poils : traits fins penches vers l'exterieur }
                N1 := RNz(((AbsI(Hx) * 4 + Hy * 3) * 256) Div 40, Hy * 2, 9);
                A := ((W - D) * 256) Div W;
                If RPxHu > 18 Then A := (A * (190 + N1 Div 3)) Div 256 Else A := (A * (90 + N1)) Div 256;
                { bebe : sourcils a peine marques ; bambin : legers }
                If MBab > 0 Then A := (A * (3 - MBab)) Div 5 - 20 * MBab;
                If A > 0 Then TMix(MtR[M_BEARD], MtG[M_BEARD], MtB[M_BEARD], MinI(240, A + 40 - MBab * 20));
              End;
            End;
            { arcades : leger ombrage sous le sourcil }
            If (AbsI(AbsI(Hx) - 125) < 90) And (Hy > -10) And (Hy < 70) And (Hz > 200) And (MBab = 0) Then TMul(970);
            { joues : rose leger (femmes, enfants) }
            If (MFem <> 0) Or (MKid <> 0) Then
            Begin
              D := ((AbsI(Hx) - 175) * (AbsI(Hx) - 175) + (Hy + 170) * (Hy + 170)) Div 100;
              If D < 144 Then TMix(232, 120, 120, ((144 - D) * (40 + MBab * 12)) Div 144);
            End;
            { sillons nez-bouche, rides des aines }
            If MKid = 0 Then
            Begin
              D := TSeg(AbsI(Hx), Hy, 62, -205, 132, -340);
              If MOld <> 0 Then W := 9 Else W := 5;
              If D < W Then TMul(1024 - (TLine(D, W) * (110 + MOld * 120)) Div 256)
              Else If D < W * 3 Then If AbsI(Hx) < 100 + (Hy + 205) Div 2 Then TMul(1024 + ((W * 3 - D) * 30) Div (W * 2));
            End;
            If MOld <> 0 Then
            Begin
              For K := 0 To 2 Do
              Begin
                D := Hy - (210 + K * 42) - (RNz(Hx * 6, K * 256, 5) - 128) Div 16;
                If (AbsI(Hx) < 190 - K * 20) And (Hz > 150) Then
                Begin
                  A := TLine(D, 6);
                  If A > 0 Then TMul(1024 - (A * 160) Div 256);
                  If (D < -6) And (D > -14) Then TMul(1040);
                End;
              End;
              { pattes d'oie et cernes }
              For K := 0 To 2 Do
              Begin
                D := TSeg(AbsI(Hx), Hy, 205, 0 - K * 22 + 20, 262, 26 - K * 30 + 20);
                If D < 5 Then TMul(1024 - TLine(D, 5) * 120 Div 256);
              End;
              D := FSq((AbsI(Hx) - 128) * (AbsI(Hx) - 128) + (Hy + 10) * (Hy + 10));
              If (Hy < -50) And (AbsI(D - 85) < 6) Then TMul(900);
            End;
            { narines : deux petites virgules a peine plus foncees, sous le
              bout du nez ; le philtre reste de la couleur de la peau, eclaire,
              avec un leger creux vertical }
            If (Hz > 280) And (AbsI(Hx) < 90) And (Hy < -190) And (Hy > -300) Then
            Begin
              Q := AbsI(Hx) - (32 * NoseW) Div 1000;
              D := ((Q * Q) * 100) Div ((18 * NoseW * 18 * NoseW) Div 1000000 + 1) + (((Hy + 214 - Q Div 4) * (Hy + 214 - Q Div 4)) * 100) Div 81;
              If D < 100 Then TMul(1024 - ((100 - D) * 22) Div 10);
              If (Hy < -222) And (AbsI(Hx) < 90) Then
              Begin
                TxAo := 1024 + ((90 - AbsI(Hx)) * 700) Div 90;
                TMul(1030);
                D := AbsI(AbsI(Hx) - 20);
                If D < 8 Then TMul(1024 + (8 - D) * 4) Else If AbsI(Hx) < 12 Then TMul(1000);
              End;
            End;
            { commissures }
            D := FSq((AbsI(Hx) - 112) * (AbsI(Hx) - 112) + (Hy + 322 - MSmile) * (Hy + 322 - MSmile));
            If D < 16 Then TMul(1024 - ((16 - D) * 18));
            { duvet du bebe : un voile fin de la couleur des cheveux au-dessus
              de la ligne, qui se fond dans la peau }
            If (MBab = 2) And (Ro = RO_HEAD) And (Hy > 60) Then
            Begin
              D := (HairLine(X, Y, Z) * 1000) Div HdS;
              If D < 30 Then
              Begin
                N2 := RNz(X * 40, Y * 40, Z * 40);
                A := Clamp((30 - D) * 3, 0, 120);
                A := (A * (N2 + 96)) Div 300;
                TMix(MtR[M_HAIR], MtG[M_HAIR], MtB[M_HAIR], A);
              End;
            End;
            { ombre des cheveux sur le front }
            If (HairSt <> 5) And (HairSt >= 0) And (Hy > 120) And (Hz > 0) Then
            Begin
              D := (HairLine(X, Y, Z) * 1000) Div HdS;
              If (D > 0) And (D < 60) Then TMul(1024 - ((60 - D) * 150) Div 60);
            End;
            { cou : ombre sous le menton, sterno-cleido-mastoidiens, creux de la gorge }
            If ((Ro = RO_NECK) Or (Ny < -500)) And (Hy < -440) And (Hz > -60) Then
            Begin
              { ombre portee du menton : forte sous la machoire, douce en bas }
              A := Clamp(((Hy + 720) * 256) Div 220, 0, 256);
              If Ro <> RO_NECK Then A := (A * Clamp(((-Ny - 500) * 256) Div 300, 0, 256)) Div 256;
              TMul(1024 - (A * 330) Div 256);
              D := TSeg(AbsI(Hx), Hy, 205, -470, 45, -880);
              If D < 30 Then TMul(1024 - TLine(D, 30) * 70 Div 256)
              Else If (D < 60) And (AbsI(Hx) > 70) Then TMul(1035);
              D := FSq(Hx * Hx + (Hy + 870) * (Hy + 870));
              If D < 50 Then TMul(1024 - ((50 - D) * 200) Div 50);
            End;
            { barbe : ombre ou texture (la barbe en volume a sa propre matiere) }
            If (MFem = 0) And (MKid = 0) And (BeardSt >= 0) Then
            Begin
              A := BeardMask(Hx, Hy, Hz, BeardSt);
              If A > 0 Then
              Begin
                N1 := RNz(X * 24, Y * 24, Z * 24);
                If BeardSt = 2 Then A := (A * (40 + N1 Div 3)) Div 256 Else A := (A * (100 + N1 Div 2)) Div 256;
                TMix((MtR[M_BEARD] + TxR * 2) Div 3 - 20, (MtG[M_BEARD] + TxG * 2) Div 3 - 18, (MtB[M_BEARD] + TxB * 2) Div 3 - 8, A);
              End;
            End;
            { la bouche }
            If (AbsI(Hx) < LipW + 40) And (Hy > -420) And (Hy < -250) And (Hz > 280) Then
              LipPaint(X, Y, Z, Hx, Hy, Nx, Ny, Nz, Mt);
            { autour des yeux : pli, cils, fard (meme dessin que sur le globe) }
            If (AbsI(AbsI(Hx) - 128) < (90 * MEyeK) Div 1024) And (Hy > EyeY - (40 * MEyeK) Div 1024) And
               (Hy < EyeY + (60 * MEyeK) Div 1024) And (Hz > 240) Then
            Begin
              Lx := ((AbsI(Hx) - 128) * 1024) Div MEyeK; Ly := ((Hy - EyeY) * 1024) Div MEyeK;
              E := EyeAlm(Lx, Ly, Yc, L, Tl);
              EyeLid(Lx, Ly, Yc, L, Tl);
            End;
          End;
        End;
        If Ro = RO_HAND Then
        Begin
          { ongles et plis des doigts : l'occlusion fait le reste }
          TxSp := 30;
        End;
      End;
    M_LIP :
      Begin
        N1 := RNz(X * 12, Y, Z * 12);
        TMul(980 + (N1 - 128) Div 4);
        { ligne de la bouche }
        Yc := -318 + MSmile - (MSmile * (110 * 110 - Hx * Hx)) Div (110 * 110);
        D := Hy - Yc;
        A := TLine(D, 9);
        If A > 0 Then TMix(70, 26, 28, (A * 230) Div 256);
        If D > 9 Then TMul(930);
        { arc de Cupidon : reflet de la levre inferieure }
        If (D < -12) And (D > -34) And (AbsI(Hx) < 60) Then TMul(1080);
      End;
    M_EYE :
      Begin
        If MapPr >= 0 Then
        Begin
          { ouverture en amande (coordonnees de la tete, Lx vers la tempe) }
          Lx := ((PCx[MapPr] - HdX) * 1000) Div HdS;
          If Lx >= 0 Then Lx := Hx - Lx Else Lx := Lx - Hx;
          Ly := Hy - EyeY;
          Lx := (Lx * 1024) Div MEyeK; Ly := (Ly * 1024) Div MEyeK;
          E := EyeAlm(Lx, Ly, Yc, L, Tl);
          If E = 0 Then
          Begin
            { hors de l'ouverture : la paupiere (peau), les cils, le pli }
            Mt := M_SKIN; TMat(M_SKIN);
            N1 := RNz(X * 2, Y * 2, Z * 2);
            TMul(1000 + (N1 - 128) Div 8);
            EyeLid(Lx, Ly, Yc, L, Tl);
          End
          Else
          Begin
            Ex := X - PCx[MapPr]; Ey := Y - PCy[MapPr]; Ez := Z - PCz[MapPr];
            W := MaxI(1, PRm[MapPr]);
            Ex := (Ex * 1024) Div W; Ey := (Ey * 1024) Div W; Ez := (Ez * 1024) Div W;
            { le regard suit la camera (les yeux regardent le joueur) : on
              mesure l'ecart a l'axe du regard (G = direction de la camera) }
            Q := (Ex * CVx + Ey * CVy + Ez * CVz) Div 16384;
            Ex := Ex - (CVx * Q) Div 16384; Ey := Ey - (CVy * Q) Div 16384; W := Ez - (CVz * Q) Div 16384;
            Rr := FSq(Ex * Ex + Ey * Ey + W * W);
            { coordonnees dans le plan de l'oeil vu de face : droite, haut }
            D := (Ex * CRx + Ey * CRy + W * CRz) Div 16384;
            Ey := (Ex * CUx + Ey * CUy + W * CUz) Div 16384;
            Ex := D; Ez := Q;
            If MKid <> 0 Then Ir := 470 + MBab * 25 Else Ir := 430;
            If (Ez > 0) And (Rr < Ir) Then
            Begin
              { iris : fibres radiales, anneau limbal fonce, collerette chaude,
                pupille }
              TMat(M_EYE);
              If (EyeC[9] >= 0) And (PCx[MapPr] < HdX) Then
              Begin
                TxR := (EyeRGB[EyeC[9]] Shr 16) And 255; TxG := (EyeRGB[EyeC[9]] Shr 8) And 255; TxB := EyeRGB[EyeC[9]] And 255;
                A := EyeCRGB[EyeC[9]];
              End
              Else
              Begin
                TxR := EyeC[3]; TxG := EyeC[4]; TxB := EyeC[5];
                A := (EyeC[6] Shl 16) Or (EyeC[7] Shl 8) Or EyeC[8];
              End;
              K := RAtan(Ex, Ey);
              N1 := RNz(K * 40, 7, 3); N2 := RNz(K * 90, Rr * 3, 11);
              TMul(760 + (N1 * 3) Div 2 + (N2 - 128));
              Q := (Rr * 1024) Div Ir;
              If Q < 560 Then TMix((A Shr 16) And 255, (A Shr 8) And 255, A And 255, ((560 - Q) * 200) Div 220);
              If Q > 820 Then TMul(1024 - ((Q - 820) * 560) Div 204);
              If Q < 330 Then Begin TxR := 10; TxG := 8; TxB := 12; End
              Else If Q < 370 Then TMul(500 + ((Q - 330) * 524) Div 40);
              TxSp := 220; TxSh := 64;
            End
            Else
            Begin
              { blanc de l'oeil : gris-beige clair, rose vers les coins }
              TxR := 222; TxG := 214; TxB := 204;
              If AbsI(Lx) > 30 Then TMix(214, 164, 156, MinI(110, ((AbsI(Lx) - 30) * 110) Div 30));
            End;
            { ombre de la paupiere superieure sur l'oeil, caroncule rosee }
            D := Yc - Ly;
            If D < 14 Then TMul(1024 - ((14 - D) * 26));
            If Lx < -38 Then TMix(206, 128, 126, MinI(220, (-38 - Lx) * 16));
            { un seul petit reflet (la fenetre, en haut a gauche) }
            D := (Ex + 190) * (Ex + 190) + (Ey - 200) * (Ey - 200);
            If (D < 80 * 80) And (Rr < Ir + 40) Then Begin TxR := 250; TxG := 250; TxB := 250; TxGlow := 1; End;
          End;
        End;
      End;
    M_HAIR, M_BEARD :
      Begin
        TxHair := 1;
        If (Ro = RO_MUST) Or (Ro = RO_BEARD) Then
        Begin
          { poils de barbe : vers le bas et l'exterieur }
          N1 := RNz(((AbsI(Hx) * 3 - Hy) * 256) Div 22, ((Hy + AbsI(Hx) * 2) * 256) Div 90, 11);
          N2 := RNz(X * 40, Y * 40, Z * 40);
          TMul(560 + (N1 * 3 + N2) Div 2);
          TxTx := Side * 600; TxTy := -800; TxTz := 0;
          TxStr := N1;
          { bord adouci vers la peau }
          If Ro = RO_BEARD Then
          Begin
            A := BeardMask(Hx, Hy, Hz, BeardSt);
            If A < 200 Then TMix(MtR[M_SKIN], MtG[M_SKIN], MtB[M_SKIN], ((200 - A) * 160) Div 200);
          End;
        End
        Else If (Ro = RO_CURL) Then
        Begin
          { boucles : bruit en spirale (deux octaves, domaine tordu) }
          N1 := RNz(X * 10 + RNz(Y * 6, Z * 6, X * 6) * 6, Y * 10, Z * 10);
          N2 := RNz(X * 26, Y * 26 + N1 * 3, Z * 26);
          A := AbsI(N1 - 128) * 2;
          TMul(520 + (256 - A) * 2 + N2 Div 2);
          If (MHl <> 0) And (N1 > 165) Then TMix(232, 200, 140, MinI(190, (N1 - 165) * 4));
          TPert(Nx, Ny, Nz, (N2 - 128) * 3, (N1 - 128) * 3, 0);
          TxTx := (N1 - 128) * 4; TxTy := -1024; TxTz := (N2 - 128) * 4;
          TxStr := N2;
        End
        Else
        Begin
          { meches : bandes allongees qui suivent l'ecoulement }
          If Ro = RO_HAIRL Then A := RAtan(Hx, Hz + 300) Else A := RAtan(Hx - HairPx, Hz + 40);
          If HsWvT[HairSt] = 1 Then
          Begin
            { ondulations }
            A := A + (ISin((Hy * 3) And 1023) * 12) Div 16384;
          End;
          N1 := RNz(A * 30, (Hy * 256) Div 110, 1);
          N2 := RNz(A * 90, (Hy * 256) Div 40, 2);
          TMul(600 + (N1 * 5 + N2 * 3) Div 4);
          TxStr := (N1 + N2) Div 2;
          If MHl <> 0 Then
          Begin
            { balayage : meches plus claires, fines, qui suivent les cheveux
              et s'eclaircissent vers les pointes }
            K := RNz(A * 60, (Hy * 256) Div 900, 9);
            If K > 150 Then TMix(236, 206, 150, MinI(210, (K - 150) * 3 + MaxI(0, (300 - Hy) Div 6)));
          End;
          { raie : sillon le long de la raie }
          If (HsPartT[HairSt] <> 2) And (HsFrT[HairSt] = 0) Then
            If (Hy > 330) And (AbsI(Hx - HairPx) < 18) And (Hz > -150) Then TMix(MtR[M_SKIN], MtG[M_SKIN], MtB[M_SKIN], 120);
          If HairSt = 5 Then
          Begin
            { rases : peau visible entre les poils }
            N2 := RNz(X * 60, Y * 60, Z * 60);
            { duvet du bebe : encore plus fin, la peau domine }
            If (MBab = 2) And (Ro = RO_HAIRT) Then TMix(MtR[M_SKIN], MtG[M_SKIN], MtB[M_SKIN], 165 + N2 Div 4)
            Else TMix(MtR[M_SKIN], MtG[M_SKIN], MtB[M_SKIN], 120 + N2 Div 3);
            TxHair := 0; TxSp := 10;
          End;
          If HairSt = 9 Then
          Begin
            { tresses : relief des meches croisees }
            If Ro = RO_BRAID Then TMul(800 + AbsI(ISin((Y * 6) And 1023)) Div 40);
          End;
          { bord de la chevelure : les poils s'eclaircissent vers la peau,
            irregulierement (pas de bord net de casque) }
          If (Ro = RO_HAIRT) And (HairSt <> 5) Then
          Begin
            D := -(HairLine(X, Y, Z) * 1000) Div HdS;
            If (HsLenT[HairSt] = 0) And ((HsXT[HairSt] = 0) Or (HsXT[HairSt] = 7)) And (MFem = 0) Then L := 34 Else L := 0;
            If (L > 0) And (D < L) Then
            Begin
              N2 := RNz(A * 120, Hy * 8, 4);
              K := ((L - D) * 256) Div L - (N2 - 128) Div 2;
              If K > 0 Then TMix(MtR[M_SKIN], MtG[M_SKIN], MtB[M_SKIN], MinI(200, K));
            End;
          End;
          { tangente : vers le bas, projetee sur la surface }
          TxTx := (Nx * Ny) Div 1024; TxTy := -1024 + (Ny * Ny) Div 1024; TxTz := (Nz * Ny) Div 1024;
          If AbsI(TxTy) < 200 Then Begin TxTx := Hx - HairPx; TxTy := 0; TxTz := Hz + 40; End;
        End;
        TxHs := TxSp;
      End;
    M_TOP, M_BOT, M_WHITE, M_BLANKET :
      Begin
        N1 := RNz(X * 3, Y, Z * 3);
        N2 := RNz(X * 30, Y * 30, Z * 30);
        TMul(990 + (N2 - 128) Div 5);
        If Mt = M_BLANKET Then
        Begin
          { courtepointe : carres piques, un carre sur deux plus clair, gros plis }
          K := ((X + 4000) Div 160 + (Y + 4000) Div 160) And 1;
          If K = 0 Then TMul(1080) Else TMul(930);
          If ((X + 4000) Mod 160 < 10) Or ((Y + 4000) Mod 160 < 10) Then TMul(820);
          TPert(Nx, Ny, Nz, (N1 - 128) * 4, (ISin((Y * 2 + N1 * 3) And 1023) * 200) Div 16384, 0);
        End;
        If (MUni = UN_POLICE) And (Mt = M_TOP) And (Ro = RO_TORSO) And (Z > 0) Then
        Begin
          { insigne dore sur la poitrine, epaulettes }
          D := (X + 230) * (X + 230) + (Y - (NeckY - 420)) * (Y - (NeckY - 420));
          If D < 70 * 70 Then Begin TMat(M_GOLD); If D > 55 * 55 Then TMul(760); End;
        End;
        { plis doux du tissu }
        TPert(Nx, Ny, Nz, (N1 - 128) * 2, 0, 0);
        If (Mt = M_BOT) And (MJeans <> 0) Then
        Begin
          { jean : serge en diagonale }
          If ((X + Y * 2) Div 6) And 1 = 0 Then TMul(1060) Else TMul(960);
        End;
        If (Ro = RO_LEG) And (Mt = M_BOT) Then
        Begin
          { plis verticaux du pantalon, plis tasses a la cheville }
          N1 := RNz(X * 5, Y Div 2, Z * 5);
          TPert(Nx, Ny, Nz, (ISin((X * 3 + N1 * 4) And 1023) * 170) Div 16384, 0, 0);
          If Y < 700 Then TPert(Nx, Ny, Nz, 0, (ISin((Y * 5 + N1 * 3) And 1023) * 220) Div 16384, 0);
        End;
        If (Ro = RO_SLEEVE) Or (Ro = RO_ARM) Then
        Begin
          N1 := RNz(X * 4, Y * 4, Z * 4);
          TPert(Nx, Ny, Nz, 0, (ISin((Y * 4 + N1 * 4) And 1023) * 160) Div 16384, 0);
        End;
        If (Ro = RO_TORSO) And (Mt = M_TOP) Then
        Begin
          Lx := X; Ly := NeckY - Y;
          { encolure }
          If (MTopS = 0) And (Z > 0) Then
          Begin
            { T-shirt : encolure ronde et cote }
            Yc := 150 - (Lx * Lx) Div 380;
            If Ly < Yc Then Begin Mt := M_SKIN; TMat(M_SKIN); TMul(960); End
            Else If Ly < Yc + 34 Then TMul(880);
          End;
          If (MTopS = 2) And (Z > 0) Then
          Begin
            { robe : decollete en V arrondi }
            Yc := 330 - (AbsI(Lx) * 3) Div 2;
            If Ly < Yc Then
            Begin
              Mt := M_SKIN; TMat(M_SKIN); TMul(980);
              { clavicules }
              D := Ly - 70 + (AbsI(Lx) * AbsI(Lx)) Div 3000;
              If (AbsI(Lx) > 60) And (AbsI(D) < 14) Then TMul(1060);
              If (AbsI(Lx) > 60) And (D > 14) And (D < 30) Then TMul(940);
              { collier }
              D := Ly - 150 + (Lx * Lx) Div 900;
              If AbsI(D) < 9 Then Begin TMat(M_GOLD); End;
            End
            Else If Ly < Yc + 20 Then TMul(850);
          End;
          If MTopS = 1 Then
          Begin
            { chemise : patte, boutons }
            If (Z > 0) And (AbsI(Lx) < 34) And (Ly > 120) Then
            Begin
              If AbsI(Lx) > 26 Then TMul(880);
              K := (Ly - 230) Mod 260;
              D := (Lx * Lx) + (K - 0) * (K - 0);
              If (Ly > 200) And (D < 22 * 22) Then Begin TxR := 236; TxG := 232; TxB := 220; TxSp := 160; If D > 15 * 15 Then TMul(780); End;
            End;
            { poche de poitrine }
            If (Z > 0) And (Lx > 140) And (Lx < 330) And (Ly > 330) And (Ly < 600) Then
              If (Ly < 350) Or (Lx < 154) Or (Lx > 316) Or (Ly > 586) Then TMul(900);
          End;
          If MTopS = 3 Then
          Begin
            { veston : chemise blanche et cravate dans le V, revers, boutons }
            If (Z > 0) And (Ly > -60) Then
            Begin
              W := 70 + (Ly * 30) Div 100;
              If (AbsI(Lx) < W) And (Ly < 1050) Then
              Begin
                Mt := M_WHITE; TMat(M_WHITE);
                Tl := 32 + (Ly * 5) Div 100;
                If Ly < 110 Then Tl := 52 - Ly Div 6;
                If AbsI(Lx) < Tl Then
                Begin
                  Mt := M_TIE; TMat(M_TIE);
                  If ((Ly - Lx * 2) Div 40) And 1 = 0 Then TMul(1100);
                  If Ly < 110 Then TMul(1080);
                  If AbsI(Lx) > Tl - 6 Then TMul(800);
                End
                Else If AbsI(Lx) > W - 14 Then TMul(800);
              End
              Else If AbsI(Lx) < W + 40 Then
              Begin
                { revers }
                If AbsI(Lx) < W + 6 Then TMul(600) Else TMul(1090);
              End;
              If (AbsI(Lx) < 30) And ((Ly > 1080) And (Ly < 1140) Or (Ly > 1330) And (Ly < 1390)) Then
                Begin TxR := 30; TxG := 30; TxB := 34; TxSp := 180; End;
            End;
          End;
          If (MTopS = 5) And (Z > 0) Then
          Begin
            { grenouillere : encolure ronde a cotes, trois pressions blanches }
            Yc := 110 - (Lx * Lx) Div 500;
            If Ly < Yc Then TMul(1060) Else If Ly < Yc + 40 Then TMul(900);
            K := Ly - 260;
            If (K > 0) And (K < 900) Then
            Begin
              K := K Mod 300;
              D := Lx * Lx + (K - 40) * (K - 40);
              If D < 26 * 26 Then Begin TxR := 246; TxG := 244; TxB := 238; TxSp := 120; If D > 18 * 18 Then TMul(820); End;
            End;
          End;
          If (MTopS = 4) And (Z > 0) Then
          Begin
            { cardigan d'aine : cotes, V, chemisier, boutons }
            If ((AbsI(Lx) + 4) Div 14) And 1 = 0 Then TMul(1060) Else TMul(950);
            W := 60 + (Ly * 28) Div 100;
            If (AbsI(Lx) < W) And (Ly < 700) Then
            Begin
              Mt := M_WHITE; TMat(M_WHITE);
              If Ly < 40 Then TMul(900);
            End
            Else If AbsI(Lx) < W + 24 Then TMul(880);
            If (Ly > 700) And (AbsI(Lx) < 28) Then
            Begin
              K := (Ly - 720) Mod 230;
              If K * K + Lx * Lx < 20 * 20 Then Begin TxR := 120; TxG := 90; TxB := 60; TxSp := 120; End
              Else If AbsI(Lx) > 22 Then TMul(860);
            End;
          End;
        End;
        If (Ro = RO_TORSO) And (Mt = M_BOT) And (MBotS <> 2) And (Z > 0) Then
        Begin
          { poches avant et braguette }
          D := TSeg(AbsI(X), Y, HipW - 110, HemY - 40, HipW - 230, HemY - 330);
          If D < 9 Then TMul(800);
          If (AbsI(X) < 10) And (Y < HemY - 90) And (Y > PelY - 300) Then TMul(860);
          If (MJeans <> 0) And (D > 14) And (D < 20) Then TMix(200, 140, 60, 120);
        End;
        If (Ro = RO_SKIRT) And (Y < HemY + 60) Then TMul(900);
      End;
    M_SHOE :
      Begin
        N2 := RNz(X * 20, Y * 20, Z * 20);
        TMul(980 + (N2 - 128) Div 6);
        { lacets }
        If (Ny > 500) And (MKid <> 0) Or (Ny > 600) Then
          If (((Z + AbsI(X)) Div 20) And 3 = 0) And (MapPr >= 0) Then TMix(230, 226, 220, 160);
      End;
  End;
  If (Mt = M_FRAME) Then TxSp := 220;
End;

{ eclairage d'un point touche : couleur (0..255) dans Cr, Cg, Cb }
Procedure RShade(X, Y, Z, Nx, Ny, Nz, Ao : LongInt; Var Cr, Cg, Cb : LongInt);
Var Mt, Ndl, Dk, Df, Ha, Lr, Lg, Lb, Ndh, Sp, Rim, Ndv, A, Th, St : LongInt;
Begin
  Mt := MapMat;
  If Mt <= 0 Then Mt := M_TOP;
  RTex(X, Y, Z, Nx, Ny, Nz, Mt);
  TxMt := Mt;
  If TxGlow <> 0 Then Begin Cr := TxR; Cg := TxG; Cb := TxB; Exit; End;
  Ao := (Ao * TxAo) Div 1024;
  Ndl := (Nx * LKx + Ny * LKy + Nz * LKz) Div 1024;
  If (Mt = M_SKIN) Or (Mt = M_LIP) Or (Mt = M_EYE) Then
  Begin
    { peau : demi-Lambert (terminateur doux, sans seuil) ; le cote ombre
      garde plus de 60 % de la luminance du cote eclaire }
    Dk := (Ndl + 1024) Div 2;
    Dk := (Dk * Dk) Div 1024;
    Df := (Nx * LFx + Ny * LFy + Nz * LFz + 1048576) Div 2048;
    Dk := (Dk * (500 + (524 * Ao) Div 1024)) Div 1024;
    A := (Ao * 3 + 1024) Div 4;
    Lr := (A * 560) Div 1024 + (Dk * 520) Div 1024 + (Df * 110) Div 1024;
    Lg := (A * 550) Div 1024 + (Dk * 505) Div 1024 + (Df * 115) Div 1024;
    Lb := (A * 550) Div 1024 + (Dk * 480) Div 1024 + (Df * 125) Div 1024;
  End
  Else
  Begin
    Dk := ((Ndl + TxWr) * 1024) Div (1024 + TxWr);
    If Dk < 0 Then Dk := 0;
    Df := (Nx * LFx + Ny * LFy + Nz * LFz) Div 1024;
    If Df < 0 Then Df := 0;
    Ha := 512 + Ny Div 2;
    Dk := (Dk * (300 + (724 * Ao) Div 1024)) Div 1024;
    Lr := (((Ha * 300 + (1024 - Ha) * 200) Div 1024) * Ao) Div 1024 + (Dk * 860) Div 1024 + (Df * 170) Div 1024;
    Lg := (((Ha * 320 + (1024 - Ha) * 180) Div 1024) * Ao) Div 1024 + (Dk * 830) Div 1024 + (Df * 195) Div 1024;
    Lb := (((Ha * 370 + (1024 - Ha) * 150) Div 1024) * Ao) Div 1024 + (Dk * 770) Div 1024 + (Df * 250) Div 1024;
  End;
  If (Mt = M_SKIN) Or (Mt = M_LIP) Then
  Begin
    { diffusion sous la peau : bord de l'ombre plus chaud }
    A := (Dk * (1024 - Dk)) Div 1024;
    Lr := Lr + (A * 260) Div 1024; Lg := Lg + (A * 70) Div 1024; Lb := Lb + (A * 30) Div 1024;
    { lumiere renvoyee par le bas (le dessous du nez, du menton ne
      deviennent pas des taches sombres) }
    If Ny < 0 Then
    Begin
      A := (-Ny * Ao) Div 1024;
      Lr := Lr + (A * 170) Div 1024; Lg := Lg + (A * 140) Div 1024; Lb := Lb + (A * 120) Div 1024;
    End;
  End;
  Cr := (TxR * Lr) Div 1024; Cg := (TxG * Lg) Div 1024; Cb := (TxB * Lb) Div 1024;
  { reflets }
  If TxHair <> 0 Then
  Begin
    RNorm3(TxTx, TxTy, TxTz);
    Th := (TxTx * LHx + TxTy * LHy + TxTz * LHz) Div 1024;
    A := Th + 180;
    Sp := RPow(FSq(MaxI(0, 1048576 - A * A)), 64);
    A := Th - 220;
    St := RPow(FSq(MaxI(0, 1048576 - A * A)), 16);
    Sp := (Sp * TxSp * (60 + TxStr)) Div (256 * 316);
    St := (St * TxSp * (40 + TxStr)) Div (256 * 296);
    Sp := (Sp * Ao) Div 1024; St := (St * Ao) Div 1024;
    If Dk = 0 Then Begin Sp := Sp Div 3; St := St Div 3; End;
    If MHairI = 0 Then
    Begin
      Cr := Cr + (Sp * 120) Div 1024; Cg := Cg + (Sp * 140) Div 1024; Cb := Cb + (Sp * 190) Div 1024;
    End
    Else
    Begin
      Cr := Cr + (Sp * 200) Div 1024 + (St * TxR) Div 700; Cg := Cg + (Sp * 190) Div 1024 + (St * TxG) Div 700;
      Cb := Cb + (Sp * 170) Div 1024 + (St * TxB) Div 700;
    End;
  End
  Else If TxSp > 0 Then
  Begin
    Ndh := (Nx * LHx + Ny * LHy + Nz * LHz) Div 1024;
    Sp := (RPow(Ndh, TxSh) * TxSp) Div 256;
    Sp := (Sp * Ao) Div 1024;
    If Ndl < 0 Then Sp := 0;
    Cr := Cr + (Sp * 240) Div 1024; Cg := Cg + (Sp * 236) Div 1024; Cb := Cb + (Sp * 226) Div 1024;
  End;
  { lumiere de contour }
  Ndv := (Nx * CVx + Ny * CVy + Nz * CVz) Div 16384;
  A := 1024 - MaxI(0, Ndv);
  Rim := RPow(A, 4);
  A := (Nx * LBx + Ny * LBy + Nz * LBz) Div 1024;
  Rim := (Rim * MaxI(0, 300 + A)) Div 1024;
  Rim := (Rim * Ao) Div 1024;
  Cr := Cr + (Rim * 70) Div 1024; Cg := Cg + (Rim * 74) Div 1024; Cb := Cb + (Rim * 84) Div 1024;
  If RExpo <> 1024 Then
  Begin
    Cr := (Cr * RExpo) Div 1024; Cg := (Cg * RExpo) Div 1024; Cb := (Cb * RExpo) Div 1024;
  End;
  { compression douce des hautes lumieres }
  If Cr > 220 Then Cr := 220 + (Cr - 220) Div 3; If Cg > 220 Then Cg := 220 + (Cg - 220) Div 3;
  If Cb > 220 Then Cb := 220 + (Cb - 220) Div 3;
  Cr := Clamp(Cr, 0, 255); Cg := Clamp(Cg, 0, 255); Cb := Clamp(Cb, 0, 255);
End;

{ ---- un echantillon (Sx16, Sy16 en 1/16 de point) ---- }
Function RSample(Sx16, Sy16 : LongInt; Var Cr, Cg, Cb, Dep, Mt : LongInt) : Boolean;
Var Ti, T, T1, U, V, Ox, Oy, Oz, X, Y, Z, D, K, Eps, E, Nx, Ny, Nz, N1, N2, N3, N4, Ao, H, Pr, Oc : LongInt;
Begin
  RSample := False; Mt := 0;
  If (Sx16 < 0) Or (Sy16 < 0) Then Exit;
  Ti := ((Sy16 Div 16) Div RTL) * RNTX + (Sx16 Div 16) Div RTL;
  CurN := TlN[Ti]; CurT := Ti * RTLN;
  If CurN = 0 Then Exit;
  U := ((Sx16 - CPx * 16) * CUps) Div 256; V := ((CPy * 16 - Sy16) * CUps) Div 256;
  Ox := COx + (CRx * U + CUx * V + CVx * CFar) Div 16384;
  Oy := COy + (CRy * U + CUy * V + CVy * CFar) Div 16384;
  Oz := COz + (CRz * U + CUz * V + CVz * CFar) Div 16384;
  Eps := MaxI(2, CUps Div 80);
  T := TlT0[Ti]; T1 := TlT1[Ti];
  If T1 < T Then Exit;
  K := 0;
  Repeat
    X := Ox - (CVx * T) Div 16384; Y := Oy - (CVy * T) Div 16384; Z := Oz - (CVz * T) Div 16384;
    D := Map(X, Y, Z);
    If D < Eps Then Break;
    T := T + D;
    Inc(K);
    If (T > T1) Or (K >= 72) Then Exit;
  Until False;
  Mt := MapMat; Pr := MapPr;
  If Mt = 0 Then Exit;
  Dep := T;
  { normale : gradient du champ (tetraedre) }
  E := MaxI(3, CUps Div 10);
  N1 := Map(X + E, Y - E, Z - E); N2 := Map(X - E, Y - E, Z + E);
  N3 := Map(X - E, Y + E, Z - E); N4 := Map(X + E, Y + E, Z + E);
  Nx := (N1 - N2 - N3 + N4) * 64; Ny := (-N1 - N2 + N3 + N4) * 64; Nz := (-N1 + N2 - N3 + N4) * 64;
  RNorm3(Nx, Ny, Nz);
  { occlusion ambiante : le champ sonde le long de la normale }
  Oc := 0;
  For K := 1 To 3 Do
  Begin
    H := (RAoR * K) Div 3;
    D := Map(X + (Nx * H) Div 1024, Y + (Ny * H) Div 1024, Z + (Nz * H) Div 1024);
    If D < H Then Oc := Oc + ((H - D) * 1024 * (4 - K)) Div (H * 6);
  End;
  Ao := 1024 - (Oc * 14) Div 10;
  If Ao < 180 Then Ao := 180;
  MapMat := Mt; MapPr := Pr;
  RShade(X, Y, Z, Nx, Ny, Nz, Ao, Cr, Cg, Cb);
  { la matiere peinte compte pour l'anticrenelage (amande de l'oeil, levres) }
  If TxMt > 0 Then Mt := TxMt;
  RSample := True;
End;

Function RBgCol(Y : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((RBgTop Shr 16) And 255) + ((((RBgBot Shr 16) And 255) - ((RBgTop Shr 16) And 255)) * Y) Div MaxI(1, RH);
  G := ((RBgTop Shr 8) And 255) + ((((RBgBot Shr 8) And 255) - ((RBgTop Shr 8) And 255)) * Y) Div MaxI(1, RH);
  B := (RBgTop And 255) + (((RBgBot And 255) - (RBgTop And 255)) * Y) Div MaxI(1, RH);
  RBgCol := (R Shl 16) Or (G Shl 8) Or B;
  { fond uni (pas de tramage) }
  If ROpaque <> 0 Then RBgCol := Pal[Col(R_GLASS, 6)];
End;

{ premier passage : un echantillon au centre de chaque point (lignes Y1..Y2) }
Procedure RPass1(Y1, Y2 : LongInt);
Var X, Y, P, Cr, Cg, Cb, Dp, Mt : LongInt;
Begin
  For Y := Y1 To MinI(Y2, RH - 1) Do
    For X := 0 To RW - 1 Do
    Begin
      P := Y * RW + X;
      If RSample(X * 16 + 8, Y * 16 + 8, Cr, Cg, Cb, Dp, Mt) Then
      Begin
        RCl^[P] := (Cr Shl 16) Or (Cg Shl 8) Or Cb; RDp^[P] := Dp; RMt^[P] := Mt;
      End
      Else
      Begin
        RMt^[P] := 0; RDp^[P] := 999999;
        If ROpaque <> 0 Then RCl^[P] := RBgCol(Y) Else RCl^[P] := 0;
      End;
    End;
End;

Function REdgeAt(P, Q : LongInt) : Boolean;
Begin
  If (RMt^[P] And 63) <> (RMt^[Q] And 63) Then REdgeAt := True
  Else If RMt^[P] = 0 Then REdgeAt := False
  Else REdgeAt := AbsI(RDp^[P] - RDp^[Q]) > REdge;
End;

{ second passage : les points de bord recoivent 4 sous-points de plus }
Procedure RPass2(Y1, Y2 : LongInt);
Var X, Y, P, K, N, Sr, Sg, Sb, Cr, Cg, Cb, Dp, Mt, Ox, Oy, Bg : LongInt; Ed : Boolean;
Begin
  For Y := Y1 To MinI(Y2, RH - 1) Do
    For X := 0 To RW - 1 Do
    Begin
      P := Y * RW + X;
      Ed := False;
      If (X > 0) And REdgeAt(P, P - 1) Then Ed := True
      Else If (X < RW - 1) And REdgeAt(P, P + 1) Then Ed := True
      Else If (Y > 0) And REdgeAt(P, P - RW) Then Ed := True
      Else If (Y < RH - 1) And REdgeAt(P, P + RW) Then Ed := True;
      If Not Ed Then Continue;
      Mt := RMt^[P];
      If Mt <> 0 Then
      Begin
        Sr := (RCl^[P] Shr 16) And 255; Sg := (RCl^[P] Shr 8) And 255; Sb := RCl^[P] And 255; N := 1;
      End
      Else Begin Sr := 0; Sg := 0; Sb := 0; N := 0; End;
      If ROpaque <> 0 Then Bg := RBgCol(Y) Else Bg := 0;
      For K := 0 To 3 Do
      Begin
        Case K Of
          0 : Begin Ox := -5; Oy := -2; End;
          1 : Begin Ox := 2; Oy := -5; End;
          2 : Begin Ox := 5; Oy := 2; End;
        Else
          Begin Ox := -2; Oy := 5; End;
        End;
        If RSample(X * 16 + 8 + Ox, Y * 16 + 8 + Oy, Cr, Cg, Cb, Dp, Mt) Then
        Begin
          Sr := Sr + Cr; Sg := Sg + Cg; Sb := Sb + Cb; Inc(N);
        End
        Else If ROpaque <> 0 Then
        Begin
          Sr := Sr + ((Bg Shr 16) And 255); Sg := Sg + ((Bg Shr 8) And 255); Sb := Sb + (Bg And 255);
        End;
      End;
      If ROpaque <> 0 Then
        RCl^[P] := ((Sr Div 5) Shl 16) Or ((Sg Div 5) Shl 8) Or (Sb Div 5)
      Else If N >= 3 Then
      Begin
        { silhouette : couleur moyenne, un peu assombrie si le point est partiel }
        K := 1024 - (5 - N) * 70;
        RCl^[P] := (((Sr * K) Div (N * 1024)) Shl 16) Or (((Sg * K) Div (N * 1024)) Shl 8) Or ((Sb * K) Div (N * 1024));
        If RMt^[P] = 0 Then RMt^[P] := 1;
      End
      Else RMt^[P] := 0;
      RMt^[P] := RMt^[P] Or 64;
    End;
End;

{ RVB -> indice de palette (table remplie a la demande) }
Function RLutGet(C : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  K := (((C Shr 18) And 63) Shl 12) Or (((C Shr 10) And 63) Shl 6) Or ((C Shr 2) And 63);
  V := RLut^[K];
  If V = 0 Then
  Begin
    V := Nearest((C And $FCFCFC) Or $020202);
    RLut^[K] := V;
  End;
  RLutGet := V;
End;

{ peau : chaque point de peau est porte sur la rampe de sa teinte (8 tons
  chauds, de l'ombre au reflet) d'apres sa luminance, avec une diffusion
  d'erreur legere (Floyd-Steinberg, 3/4) limitee aux points de peau ; les
  traits peints sur la peau (sourcils, fard, cils) trop loin de la teinte
  gardent la couleur la plus proche. Le fond est fait de larges aplats. }
Var
  QErr : Array[0..1, 0..515] Of LongInt;

Function RLum(C : LongInt) : LongInt;
Begin
  RLum := (((C Shr 16) And 255) * 77 + ((C Shr 8) And 255) * 150 + (C And 255) * 29) Shr 8;
End;

Procedure RQuant;
Var P, C, R, G, B, D, X, Y, Rp, K, Yv, T, E, Cur, Nx, Q, Rs : LongInt;
    Yr : Array[0..7] Of LongInt;
Begin
  Rp := R_SKIN1 + (MSkinI And 3);
  For K := 0 To 7 Do Yr[K] := RLum(Pal[Col(Rp, K)]);
  For K := 0 To 515 Do Begin QErr[0, K] := 0; QErr[1, K] := 0; End;
  Cur := 0;
  For Y := 0 To RH - 1 Do
  Begin
    Nx := 1 - Cur;
    For K := 0 To MinI(515, RW + 2) Do QErr[Nx, K] := 0;
    For X := 0 To RW - 1 Do
    Begin
      P := Y * RW + X;
      If (RMt^[P] = 0) And (ROpaque = 0) Then RBf^[P] := 0
      Else If RMt^[P] = 0 Then RBf^[P] := Col(R_GLASS, 6)
      Else
      Begin
        C := RCl^[P];
        Q := -1;
        If ((RMt^[P] And 63) = M_SKIN) And (X < 512) Then
        Begin
          { position dans la rampe (en 1/256 de ton) d'apres la luminance }
          Yv := RLum(C);
          If Yv <= Yr[0] Then T := 0
          Else If Yv >= Yr[7] Then T := 7 * 256
          Else
          Begin
            K := 0;
            While (K < 6) And (Yv > Yr[K + 1]) Do Inc(K);
            T := K * 256 + ((Yv - Yr[K]) * 256) Div MaxI(1, Yr[K + 1] - Yr[K]);
          End;
          { la couleur est-elle bien de la peau ? }
          K := Clamp(T Div 256, 0, 6);
          Rs := Mix(Pal[Col(Rp, K)], Pal[Col(Rp, K + 1)], T - K * 256, 256);
          D := AbsI(((C Shr 16) And 255) - ((Rs Shr 16) And 255)) + AbsI(((C Shr 8) And 255) - ((Rs Shr 8) And 255)) +
            AbsI((C And 255) - (Rs And 255));
          If D < 120 Then
          Begin
            T := T + QErr[Cur, X + 1];
            Q := Clamp((T + 128) Div 256, 0, 7);
            E := ((T - Q * 256) * 3) Div 4;
            E := Clamp(E, -200, 200);
            QErr[Cur, X + 2] := QErr[Cur, X + 2] + (E * 7) Div 16;
            QErr[Nx, X] := QErr[Nx, X] + (E * 3) Div 16;
            QErr[Nx, X + 1] := QErr[Nx, X + 1] + (E * 5) Div 16;
            QErr[Nx, X + 2] := QErr[Nx, X + 2] + E Div 16;
            RBf^[P] := Col(Rp, Q);
          End;
        End;
        If Q < 0 Then
        Begin
          { autres matieres : tramage tres leger (4 x 4) }
          D := (((X And 1) * 2 + (Y And 1)) * 4 + ((X Shr 1) And 1) * 2 + ((Y Shr 1) And 1)) - 7;
          D := D Div 2;
          R := Clamp(((C Shr 16) And 255) + D, 0, 255); G := Clamp(((C Shr 8) And 255) + D, 0, 255); B := Clamp((C And 255) + D, 0, 255);
          RBf^[P] := RLutGet((R Shl 16) Or (G Shl 8) Or B);
        End;
      End;
    End;
    Cur := Nx;
  End;
End;

{ ---- le modele d'un Viveo ---- }
Const
  SkinRGB : Array[0..3] Of LongInt = ($ECC4A8, $D6A078, $AE7650, $6E462E);
  LipRGB : Array[0..3] Of LongInt = ($C87272, $BC6A60, $96564A, $6E3A34);
  HairRGB : Array[0..7] Of LongInt = ($1E1C22, $3E2A1C, $C8A060, $A04A22, $8E8C8A, $DEDCD6, $684630, $6A281C);
  BabyRGB : Array[0..5] Of LongInt = ($F2B6C6, $AED0F0, $F2E4A0, $F2F0E8, $B8D6F6, $F6C4D2);
  ClothRGB : Array[0..12] Of LongInt = ($B02428, $2E58A8, $2E8A48, $6A3A98, $E07AA0, $20A0A8, $E07828, $E8C040,
    $E8E8E4, $2A2A30, $6A4428, $8A8C90, $8A8A5A);

Var
  { articulations : 0/1 epaules, 2/3 coudes, 4/5 poignets, 6/7 hanches, 8/9 genoux, 10/11 chevilles }
  JX, JY, JZ : Array[0..11] Of LongInt;
  FdX, FdZ : Array[0..1] Of LongInt;      { direction des pieds (1024) }
  Hu, MRx, MSc : LongInt;

Procedure SetMat(M, C, Sp, Sh, Wr : LongInt);
Begin
  MtR[M] := (C Shr 16) And 255; MtG[M] := (C Shr 8) And 255; MtB[M] := C And 255;
  MtSp[M] := Sp; MtSh[M] := Sh; MtWr[M] := Wr;
End;

Function MixRGB(C1, C2, A : LongInt) : LongInt;
Begin
  MixRGB := Mix(C1, C2, A, 256);
End;

{ pieces de la tete en hu (millieme de la hauteur de la tete), autour de HdX, HdY, HdZ }
Function HX(V : LongInt) : LongInt; Begin HX := HdX + (V * HdS) Div 1000; End;
Function HY(V : LongInt) : LongInt;
Begin
  If V < 0 Then V := (V * MLowF) Div 1000;
  HY := HdY + (V * HdS) Div 1000;
End;
Function HZ(V : LongInt) : LongInt; Begin HZ := HdZ + (V * HdS) Div 1000; End;
Function HR(V : LongInt) : LongInt; Begin HR := (V * HdS) Div 1000; End;

Function AddH(X, Y, Z, Rx, Ry, Rz, K, Mt, Ro : LongInt) : LongInt;
Begin
  AddH := AddE(HX(X), HY(Y), HZ(Z), HR(Rx), HR(Ry), HR(Rz), HR(K), Mt, Ro);
End;

Function AddHC(Ax, Ay, Az, Ra, Bx, By, Bz, Rb, K, Mt, Ro : LongInt) : LongInt;
Begin
  AddHC := AddC(HX(Ax), HY(Ay), HZ(Az), HR(Ra), HX(Bx), HY(By), HZ(Bz), HR(Rb), HR(K), Mt, Ro);
End;

{ plan de coupe en coordonnees de la tete }
Procedure HClip(I, Nx, Ny, Nz, Px, Py, Pz : LongInt);
Begin
  PClip(I, Nx, Ny, Nz, HX(Px), HY(Py), HZ(Pz));
End;

Procedure SetHl(A0, A1, A2, A3, A4, A5, A6, A7, A8, A9, A10, A11, A12, A13, A14, A15, A16 : LongInt);
Begin
  HlT[0] := A0; HlT[1] := A1; HlT[2] := A2; HlT[3] := A3; HlT[4] := A4; HlT[5] := A5; HlT[6] := A6; HlT[7] := A7;
  HlT[8] := A8; HlT[9] := A9; HlT[10] := A10; HlT[11] := A11; HlT[12] := A12; HlT[13] := A13; HlT[14] := A14;
  HlT[15] := A15; HlT[16] := A16;
End;

{ meches : deplacement allonge a la verticale, plus fort pour les ondulees,
  les boucles et les coupes degradees (pointes irregulieres) }
Procedure HairDisp(I, Hs : LongInt);
Begin
  Case HsWvT[Hs] Of
    1 : PDisp(I, HR(16), 30);
    2 : PDisp(I, HR(26), 22);
  Else
    If HsLayT[Hs] <> 0 Then PDisp(I, HR(11), 46) Else PDisp(I, HR(6), 60);
  End;
End;

{ profils des huit formes de visage (pour mille) : Ovale, Rond, Carre,
  Rectangulaire, Coeur, Diamant, Triangle inverse, Poire }
Const
  FwT : Array[0..7] Of LongInt = (1000, 1040, 1000, 960, 1070, 930, 1070, 930);
  CwT : Array[0..7] Of LongInt = (1000, 1040, 1000, 980, 1000, 1090, 1020, 980);
  JwT : Array[0..7] Of LongInt = (940, 1060, 1110, 1010, 860, 900, 870, 1150);
  ChT : Array[0..7] Of LongInt = (880, 1080, 1320, 1080, 720, 780, 760, 1200);
  LnT : Array[0..7] Of LongInt = (-28, -50, -26, 18, -12, -4, -16, -36);

Procedure RHeadModel(Var Lk : TLook);
Var S, K, I, Fc, F1, F2, F3, Sm, Ly, Ey, Er, Nz, Nw, Up, Mw, T, Hs, Hat, Jw, Cn, Ln, Ro, CrY, CrZ, CrX, CrYr, CrZr : LongInt;
Begin
  F1 := Lk.Feat And 7; F2 := (Lk.Feat Shr 3) And 3; F3 := (Lk.Feat Shr 5) And 7;
  Sm := MSmile;
  Hs := HairSt; Hat := Lk.Acc;
  If (Lk.Uni = UN_POLICE) Or (Lk.Uni = UN_ARMY) Then Hat := AC_CAP;
  If Lk.Uni = UN_CHEF Then Hat := AC_TOQUE;
  If Lk.Uni = UN_FIRE Then Hat := AC_HAT;
  If (Lk.Uni = UN_GARDEN) Or (Lk.Uni = UN_REPAIR) Then Hat := AC_CAP;
  If Lk.Uni = UN_ROBE Then Hat := AC_NONE;
  { crane, front, milieu du visage, pommettes }
  CrY := 115; CrZ := -60; CrX := 330 + MKid * 20; CrYr := 390 + MKid * 12; CrZr := 420 + MKid * 15;
  If MBab > 0 Then
  Begin
    { bebe : le crane domine (grand, rond, front haut et bombe) }
    CrY := 140 + MBab * 30; CrZ := -70 - MBab * 20; CrX := 360 + MBab * 15; CrYr := 410 + MBab * 25; CrZr := 440 + MBab * 25;
  End;
  I := AddH(0, CrY, CrZ, CrX, CrYr, CrZr, 110, M_SKIN, RO_HEAD);
  Fc := Lk.Face Mod NFACES;
  If MBab > 0 Then I := AddH(0, 230 + MBab * 15, 110, 300, 250 + MBab * 25, 275, 90, M_SKIN, RO_HEAD)
  Else I := AddH(0, 200, 110, (275 * FwT[Fc]) Div 1000, 215, 262, 90, M_SKIN, RO_HEAD);
  I := AddH(0, -130, 150, 278 + F1 * 3, 250, 268, 100, M_SKIN, RO_HEAD);
  If MDet > 0 Then
  Begin
    I := AddH(-(205 * CwT[Fc]) Div 1000, -45, 212, 104, 80, 112, 80, M_SKIN, RO_HEAD);
    I := AddH((205 * CwT[Fc]) Div 1000, -45, 212, 104, 80, 112, 80, M_SKIN, RO_HEAD);
  End;
  { machoire et menton selon la forme du visage : huit profils de largeur
    (front, pommettes, machoire, menton) et de longueur du bas du visage }
  K := 1000; If MFem <> 0 Then K := 930;
  Jw := (JwT[Fc] * K) Div 1000; Cn := (ChT[Fc] * K) Div 1000; Ln := LnT[Fc];
  If MBab > 0 Then
  Begin
    { bebe : bas du visage rond et plein, petit menton fuyant }
    I := AddH(0, -225, 105, 285 + MBab * 18, 215, 280, 120, M_SKIN, RO_HEAD);
    I := AddH(0, -372 + MBab * 12, 238, 84, 66, 90, 85, M_SKIN, RO_HEAD);
  End
  Else
  Begin
    I := AddH(0, -300 - Ln Div 2, 116, (240 * Jw) Div 1000, 214 + Ln Div 2, 268, 100, M_SKIN, RO_HEAD);
    I := AddH(0, -428 - Ln, 280, (100 * Cn) Div 1000, 78, 106, 85, M_SKIN, RO_HEAD);
  End;
  If ((Fc = 2) Or (Fc = 3) Or (Fc = 7)) And (MBab = 0) Then
  Begin
    { angles de la machoire marques }
    I := AddH(-(226 * Jw) Div 1000, -318 - Ln, 12, 52, 72, 84, 90, M_SKIN, RO_HEAD);
    I := AddH((226 * Jw) Div 1000, -318 - Ln, 12, 52, 72, 84, 90, M_SKIN, RO_HEAD);
  End;
  { joues pleines (femmes, enfants ; un peu chez les hommes) }
  If (MFem <> 0) Or (MKid <> 0) Then K := 100 Else K := 84;
  If MOld <> 0 Then K := K - 12;
  If MBab > 0 Then
  Begin
    { joues rondes et pleines du bebe }
    K := 110 + MBab * 10;
    I := AddH(-172, -160, 205, K, (K * 9) Div 10, K, 110, M_SKIN, RO_HEAD);
    I := AddH(172, -160, 205, K, (K * 9) Div 10, K, 110, M_SKIN, RO_HEAD);
  End;
  I := AddH(-140, -160, 228, K, (K * 9) Div 10, K, 90, M_SKIN, RO_HEAD);
  I := AddH(140, -160, 228, K, (K * 9) Div 10, K, 90, M_SKIN, RO_HEAD);
  If Fc = 1 Then
  Begin
    I := AddH(-188, -205, 212, 126, 136, 126, 120, M_SKIN, RO_HEAD);
    I := AddH(188, -205, 212, 126, 136, 126, 120, M_SKIN, RO_HEAD);
  End;
  { arcades sourcilieres }
  If MFem <> 0 Then K := 34 Else K := 50;
  If MKid <> 0 Then K := 30;
  If MBab = 0 Then
  Begin
    I := AddHC(-198, 70, 316, K, 0, 92, 370, K + 4, 70, M_SKIN, RO_HEAD);
    I := AddHC(198, 70, 316, K, 0, 92, 370, K + 4, 70, M_SKIN, RO_HEAD);
  End;
  { oreilles et pavillon }
  For S := -1 To 1 Do
    If S <> 0 Then
    Begin
      I := AddH(S * 318, -78, -35, 42, 136, 82, 28, M_SKIN, RO_EAR);
      If MDet > 1 Then
      Begin
        I := AddH(S * 350, -64, -22, 26, 90, 50, 10, M_SKIN, RO_EAR);
        PSb[I] := 1;
      End;
    End;
  { orbites (creux doux), globes et paupieres : l'ouverture en amande, la
    ligne des cils et le pli sont peints sur le globe (RTex, EyeAlm), le
    globe se fond dans le visage ; un bourrelet de paupiere au-dessus }
  If MKid <> 0 Then Begin Er := 66; Ey := -6; End Else Begin Er := 62; Ey := 2; End;
  Er := (Er * MEyeK) Div 1024;
  EyeY := Ey;
  If MDet > 0 Then
    For S := -1 To 1 Do
      If S <> 0 Then
      Begin
        If MBab > 0 Then I := AddH(S * 128, Ey + 18, 360, (78 * MEyeK) Div 1024, (30 * MEyeK) Div 1024, 18, 30, M_SKIN, RO_HEAD)
        Else I := AddH(S * 128, Ey + 30, 360, (76 * MEyeK) Div 1024, (36 * MEyeK) Div 1024, 22, 34, M_SKIN, RO_HEAD);
        PSb[I] := 1;
      End;
  For S := -1 To 1 Do
    If S <> 0 Then
    Begin
      I := AddH(S * 128, Ey, 316, Er, Er, Er, 16, M_EYE, RO_EYE);
      If S < 0 Then K := 0 Else K := 1;
      LidU[K] := I;
      If (MDet > 0) And (MBab = 0) Then
      Begin
        { paupiere fixe au-dessus du pli (plus lourde chez l'aine) }
        I := AddH(S * 126, Ey + ((46 - MOld * 8 + MBab * 6) * MEyeK) Div 1024, 322 + (Er - 62) Div 2, (64 * MEyeK) Div 1024, 24, 54, 22, M_SKIN, RO_HEAD);
      End;
    End;
  { nez }
  Nz := 1000 + (F3 - 3) * 25;
  If MFem <> 0 Then Nz := (Nz * 88) Div 100;
  If MKid <> 0 Then Nz := (Nz * (80 - MBab * 12)) Div 100;
  { largeur du nez : celui des femmes est plus etroit (ailes, arete, bout),
    plus encore chez les fillettes ; le bout est un peu retrousse }
  Nw := 1000 + (F2 - 1) * 40;
  If MFem <> 0 Then Nw := (Nw * 78) Div 100;
  If MKid <> 0 Then Nw := (Nw * (88 - MBab * 6)) Div 100;
  Up := MFem * 8 + MKid * 10 + MBab * 10;
  { petit nez retrousse du bebe : arete basse et courte }
  I := AddHC(0, 48 - MBab * 45, 376 - MBab * 14, (28 * Nw) Div 1000, 0, -158 + Up, 452 + (Nz - 1000) Div 10, (40 * Nw) Div 1000, 60, M_SKIN, RO_HEAD);
  I := AddH(0, -176 + Up, 458 + (Nz - 1000) Div 10 - Up, (50 * Nw) Div 1000, (46 * Nz) Div 1000, (50 * Nz) Div 1000, 40, M_SKIN, RO_HEAD);
  I := AddH(-(56 * Nw) Div 1000, -203 + Up Div 2, 416, (40 * Nw) Div 1000, (35 * Nz) Div 1000, 38, 34, M_SKIN, RO_HEAD);
  I := AddH((56 * Nw) Div 1000, -203 + Up Div 2, 416, (40 * Nw) Div 1000, (35 * Nz) Div 1000, 38, 34, M_SKIN, RO_HEAD);
  NoseW := Nw;
  { (les narines sont peintes : un creux fait une tache noire) }
  { levres : deux bourrelets doux (le dessin du vermillon, l'arc de Cupidon
    et la ligne de fermeture sont peints : LipAt) ; la bouche de la femme est
    moins large, ses levres plus pleines ; celle de l'homme plus large, plus
    mince }
  If MBab > 0 Then Begin Mw := 86 - MBab * 9; LipUp := 20; LipLo := 27; LipArc := 7; End
  Else If MKid <> 0 Then Begin Mw := 96 - MFem * 6; LipUp := 22; LipLo := 28 + MFem * 2; LipArc := 6; End
  Else If MFem <> 0 Then Begin Mw := 106; LipUp := 32; LipLo := 42; LipArc := 9; End
  Else Begin Mw := 122; LipUp := 22; LipLo := 30; LipArc := 6; End;
  LipUp := LipUp + (F1 - 3); LipLo := LipLo + (F1 - 3) * 2;
  LipArc := LipArc + ((Lk.Feat Shr 2) And 3) - 1;
  LipW := Mw;
  { maxillaire : pente douce du nez a la levre (pas de marche) }
  I := AddH(0, -268, 360 - MBab * 14, Mw + 10, 70, 66, 60, M_SKIN, RO_HEAD);
  I := AddH(0, -318 + LipUp Div 3, 418, Mw - 12, LipUp Div 2 + 2, 30, 24, M_SKIN, RO_LIP);
  I := AddH(0, -320 - LipLo Div 2, 412, Mw - 18, LipLo Div 2 + 6, 30 + LipLo Div 6, 24, M_SKIN, RO_LIP);
  I := AddH(0, -318, 448, Mw - 8, 4, 30, 8, M_SKIN, RO_LIP);
  PSb[I] := 1;
  { barbe et moustache en volume }
  If (MFem = 0) And (MKid = 0) And ((BeardSt = 0) Or (BeardSt = 1) Or (BeardSt = 3)) Then
  Begin
    If BeardSt = 3 Then T := 46 Else T := 22;
    If BeardSt = 0 Then
    Begin
      I := AddH(0, -425, 282, 120, 92, 130, 30, M_BEARD, RO_BEARD);
      PDisp(I, HR(8), 40);
    End
    Else
    Begin
      I := AddH(0, -300 - Ln Div 2, 116, (240 * Jw) Div 1000 + T, 214 + Ln Div 2 + T, 268 + T, 40, M_BEARD, RO_BEARD);
      PCl[I] := CL_BEARD;
      PDisp(I, HR(6 + T Div 6), 40);
      I := AddH(0, -432 - Ln, 282, (100 * Cn) Div 1000 + 30 + T, 84 + T, 110 + T, 40, M_BEARD, RO_BEARD);
      PDisp(I, HR(6 + T Div 6), 40);
    End;
    { moustache : arc qui suit la levre superieure, effilee, pointes tombantes }
    For S := -1 To 1 Do
      If S <> 0 Then
      Begin
        I := AddHC(0, -252, 466, 24, S * 62, -262, 452, 21, 14, M_BEARD, RO_MUST);
        I := AddHC(S * 62, -262, 452, 21, S * (Mw + 6), -300 + Sm, 414, 10, 14, M_BEARD, RO_MUST);
      End;
  End;
  { cheveux : une calotte qui suit la ligne des cheveux, du volume sur le
    dessus, puis la longueur (nuque, cotes, meches devant les epaules), la
    frange, et les attaches (chignon, queue, tresses) ; les deplacements
    allonges a la verticale font des meches et des pointes irregulieres }
  If MBald <> 0 Then Hs := 0;
  T := HsTT[Hs];
  If (HsXT[Hs] <> 5) And (MBald = 0) And (MBab < 2) Then
  Begin
    If MBab > 0 Then I := AddH(0, CrY + 10, CrZ + 2, CrX + 21 + T, CrYr + 14 + T, CrZr + 20 + T, 10, M_HAIR, RO_HAIRT)
    Else I := AddH(0, 125, -58, 351 + T, 404 + T, 440 + T, 10, M_HAIR, RO_HAIRT);
    PCl[I] := CL_HAIR;
    { relief des meches sur le dessus (pas de calotte lisse en casque) }
    If HsXT[Hs] <> 6 Then PDisp(I, HR(9), 48);
  End;
  If (MBald = 0) And (MBab < 2) Then
  Begin
    { volume du dessus }
    If (MFem <> 0) And (HsXT[Hs] <> 5) And (HsXT[Hs] <> 6) Then
    Begin
      I := AddH(0, 330, -20, 312, 178 + T Div 3, 380, 30, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR;
      { coiffures attachees : dessus lisse, tire vers l'attache }
      If (HsXT[Hs] >= 1) And (HsXT[Hs] <= 3) Then PDisp(I, HR(5), 40) Else PDisp(I, HR(10), 40);
    End
    Else If (HsXT[Hs] = 0) And (HsLenT[Hs] = 0) Then
    Begin
      If HsPartT[Hs] = 1 Then
      Begin
        I := AddH(50, 340, 30, 322, 182, 382, 30, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR; PDisp(I, HR(7), 50);
        I := AddHC(-130, 420, 250, 56, 230, 330, 300, 74, 25, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR;
      End
      Else
      Begin
        I := AddH(-20, 330, 10, 300, 170, 360, 30, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR; PDisp(I, HR(8), 50);
        I := AddH(40, 340, 230, 200, 92, 140, 25, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR; PDisp(I, HR(8), 50);
      End;
    End;
    If HsXT[Hs] = 7 Then
    Begin
      { en brosse : dessus plat }
      I := AddH(0, 360, -10, 318, 200, 384, 20, M_HAIR, RO_HAIRT); PCl[I] := CL_HAIR;
      HClip(I, 0, 1024, 0, 0, 500, 0); PDisp(I, HR(6), 90);
    End;
    { longueur : nuque et cotes, plus longue et evasee vers le bas }
    If HsLenT[Hs] > 0 Then
    Begin
      Case HsLenT[Hs] Of 1 : K := -560; 2 : K := -800; Else K := -1080; End;
      If HsWvT[Hs] = 2 Then Ro := RO_CURL Else Ro := RO_HAIRL;
      I := AddH(0, (200 + K) Div 2, -250, 366 + HsWvT[Hs] * 30, (200 - K) Div 2 + 40, 212 + HsWvT[Hs] * 20, 90, M_HAIR, Ro);
      HClip(I, 0, -1024, 0, 0, K, 0); HClip(I, 0, 0, 1024, 0, 0, 120);
      HairDisp(I, Hs);
      For S := -1 To 1 Do
        If S <> 0 Then
        Begin
          { cotes : de la tempe a la pointe, un peu en avant pour le carre }
          If HsLenT[Hs] = 1 Then
            I := AddHC(S * 304, 160, 90, 84, S * 348, K + 70, 70, 112 + HsWvT[Hs] * 20, 90, M_HAIR, Ro)
          Else
            I := AddHC(S * 300, 180, 80, 88, S * (352 + HsWvT[Hs] * 30), K + 80, 0, 104 + HsWvT[Hs] * 24, 90, M_HAIR, Ro);
          HClip(I, 0, -1024, 0, 0, K + 10, 0);
          HairDisp(I, Hs);
          { meches longues devant les epaules ; degrade : meches qui encadrent le visage }
          If (HsLenT[Hs] = 3) And ((S = -1) Or (HsPartT[Hs] = 0)) Then
          Begin
            { une nappe plate posee sur le devant de l'epaule (pas un tube) }
            I := AddH(S * 322, (-180 + K + 120) Div 2, 214, 92, (-180 - K - 120) Div 2, 34, 60, M_HAIR, Ro);
            HClip(I, 0, -1024, 0, 0, K + 120, 0);
            HairDisp(I, Hs);
          End;
          If HsLayT[Hs] <> 0 Then
          Begin
            I := AddHC(S * 306, 60, 190, 50, S * 312, -420, 215, 40, 40, M_HAIR, Ro);
            HClip(I, 0, -1024, 0, 0, -430, 0);
            HairDisp(I, Hs);
          End;
        End;
    End;
    { frange }
    Case HsFrT[Hs] Of
      1 :
        Begin
          { droite, qui couvre le front jusqu'aux sourcils }
          I := AddH(0, 258, 296, 286, 132, 156, 20, M_HAIR, RO_HAIRT);
          HClip(I, 0, -1024, 0, 0, 150, 0);
          PDisp(I, HR(7), 70);
        End;
      2 :
        For S := -1 To 1 Do
          If S <> 0 Then
          Begin
            { rideau : separee au milieu, s'ecarte vers les tempes }
            I := AddH(S * 180, 250, 286, 150, 160, 70, 40, M_HAIR, RO_HAIRT);
            HClip(I, 0, -1024, 0, 0, 90, 0);
            HClip(I, -S * 1024, 0, 0, S * 40, 0, 0);
            PDisp(I, HR(7), 60);
          End;
      3 :
        Begin
          { meche de cote (coupe garconne) }
          I := AddHC(-150, 390, 270, 76, 190, 220, 330, 56, 30, M_HAIR, RO_HAIRT);
          HClip(I, 0, -1024, 0, 0, 200, 0);
          PDisp(I, HR(8), 60);
        End;
    End;
    { attaches }
    Case HsXT[Hs] Of
      1 :
        Begin
          { chignon haut : une boule ronde et lisse posee en haut et en
            arriere du crane (pas de pointe dans la silhouette) }
          I := AddH(0, 520, -215, 172, 140, 165, 70, M_HAIR, RO_CURL);
          PDisp(I, HR(4), 30);
          { meches qui s'echappent }
          For S := -1 To 1 Do
            If S <> 0 Then
            Begin
              I := AddHC(S * 300, 120, 120, 22, S * 316, -200, 150, 14, 10, M_HAIR, RO_HAIRL);
              PDisp(I, HR(6), 50);
            End;
        End;
      2 :
        Begin
          { chignon bas, large : il depasse de chaque cote de la nuque,
            sous les oreilles (visible de face), avec une barrette }
          I := AddH(0, -220, -340, 385, 180, 190, 50, M_HAIR, RO_CURL);
          PDisp(I, HR(9), 60);
          I := AddH(0, -60, -380, 230, 28, 40, 10, M_TIE, RO_NONE);
        End;
      3 :
        Begin
          { queue de cheval haute : le chouchou depasse au sommet du crane,
            la queue retombe derriere la nuque et part un peu de cote }
          I := AddH(0, 470, -350, 100, 90, 92, 50, M_HAIR, RO_HAIRT);
          I := AddH(0, 495, -400, 88, 58, 84, 10, M_TIE, RO_NONE);
          I := AddHC(0, 500, -450, 104, 190, -420, -610, 62, 60, M_HAIR, RO_HAIRL);
          PDisp(I, HR(5), 40);
        End;
      4 :
        For S := -1 To 1 Do
          If S <> 0 Then
            For K := 0 To 7 Do
            Begin
              I := AddH(S * (300 + K * 10 + ((K And 1) * 2 - 1) * 16), -150 - K * 110, -150 + K * 45, 66 - K * 2, 78, 66 - K * 2, 34,
                M_HAIR, RO_BRAID);
              If K = 7 Then I := AddH(S * 375, -150 - 8 * 110 + 10, 210, 34, 30, 34, 10, M_TIE, RO_NONE);
            End;
      5 :
        Begin
          If MBab > 0 Then I := AddH(0, CrY + 25, CrZ + 10, CrX + 50, CrYr + 40, CrZr + 45, 10, M_HAIR, RO_CURL)
          Else If MFem <> 0 Then I := AddH(0, 175, -50, 470, 520, 520, 10, M_HAIR, RO_CURL)
          Else I := AddH(0, 160, -50, 400, 460, 470, 10, M_HAIR, RO_CURL);
          PCl[I] := CL_HAIR;
          PDisp(I, HR(32), 22);
        End;
    End;
  End;
  { couvre-chefs et lunettes }
  If Hat = AC_CAP Then
  Begin
    I := AddH(0, 190, -40, 376, 350, 456, 0, M_HAT, RO_NONE);
    HClip(I, 0, -1024, -380, 0, 210, 0);
    I := AddH(0, 236, 420, 300, 20, 200, 0, M_HAT, RO_NONE);
    HClip(I, 0, 0, -1024, 0, 0, 300);
  End;
  If Hat = AC_HAT Then
  Begin
    I := AddH(0, 420, -40, 340, 250, 400, 0, M_HAT, RO_NONE);
    HClip(I, 0, -1024, 0, 0, 250, 0);
    I := AddH(0, 262, -40, 650, 24, 700, 0, M_HAT, RO_NONE);
    I := AddH(0, 300, -40, 346, 46, 406, 0, M_TIE, RO_NONE);
    HClip(I, 0, -1024, 0, 0, 262, 0);
  End;
  If Hat = AC_TOQUE Then
  Begin
    { toque de cuisinier : bandeau droit, puis le haut bouffant et plisse }
    I := AddH(0, 440, -40, 360, 230, 410, 0, M_HAT, RO_NONE);
    HClip(I, 0, -1024, 0, 0, 300, 0);
    I := AddH(0, 800, -40, 420, 230, 460, 70, M_HAT, RO_HAT);
    PDisp(I, HR(14), 40);
  End;
  If (Hat = AC_GLASS) And (MDet > 0) Then
  Begin
    For S := -1 To 1 Do
      If S <> 0 Then
      Begin
        I := AddRing(HX(S * 132), HY(4), HZ(468), HR(66), HR(36), HR(30), HR(9), 0, M_FRAME);
        I := AddHC(S * 226, 20, 458, 9, S * 330, 20, 80, 9, 0, M_FRAME, RO_NONE);
      End;
    I := AddHC(-38, 24, 478, 9, 38, 24, 478, 9, 0, M_FRAME, RO_NONE);
  End;
End;

{ fraction verticale (millieme de la hauteur du menton) et largeur (unites de l'adulte) }
Function FV(V : LongInt) : LongInt; Begin FV := (V * MSc) Div 1000; End;
Function FC(V : LongInt) : LongInt;
Var B : LongInt;
Begin
  { bebe et bambin : jambes courtes, tronc long (les hanches descendent) }
  If MBab > 0 Then
  Begin
    B := 600 - MBab * 65;
    If V <= 600 Then V := (V * B) Div 600 Else V := B + ((V - 600) * (1000 - B)) Div 400;
  End;
  FC := (V * MSc * 6) Div 1000;
End;
Function FW(V : LongInt) : LongInt; Begin FW := (V * MRx) Div 1000; End;

Procedure JSet(J, X, Y, Z : LongInt);
Begin
  JX[J] := X; JY[J] := Y; JZ[J] := Z;
End;

{ point a la distance L dans la direction (Dx, Dy, Dz) depuis l'articulation J }
Procedure JFrom(J, Src, Dx, Dy, Dz, L : LongInt);
Begin
  RNorm3(Dx, Dy, Dz);
  JSet(J, JX[Src] + (Dx * L) Div 1024, JY[Src] + (Dy * L) Div 1024, JZ[Src] + (Dz * L) Div 1024);
End;

{ main : paume, doigts, pouce, le long de l'avant-bras (S = cote) }
Procedure RHand(W, E, S, Sz : LongInt);
Var Dx, Dy, Dz, Wx, Wy, Wz, Nx, Ny, Nz, K, I, Bx, By, Bz, Ox : LongInt;
Begin
  Dx := JX[W] - JX[E]; Dy := JY[W] - JY[E]; Dz := JZ[W] - JZ[E];
  RNorm3(Dx, Dy, Dz);
  { largeur de la paume : D x (1, 0, 0) ; normale de la paume : D x W }
  Wx := 0; Wy := Dz; Wz := -Dy;
  If AbsI(Wy) + AbsI(Wz) < 200 Then Begin Wx := 0; Wy := 1024; Wz := 0; End;
  RNorm3(Wx, Wy, Wz);
  Nx := (Dy * Wz - Dz * Wy) Div 1024; Ny := (Dz * Wx - Dx * Wz) Div 1024; Nz := (Dx * Wy - Dy * Wx) Div 1024;
  RNorm3(Nx, Ny, Nz);
  Nx := Nx * S; Ny := Ny * S; Nz := Nz * S;
  Bx := JX[W]; By := JY[W]; Bz := JZ[W];
  For K := -1 To 1 Do
    If K <> 0 Then
      I := AddC(Bx + (Dx * Sz * 50 + Wx * K * Sz * 40) Div 1024000, By + (Dy * Sz * 50 + Wy * K * Sz * 40) Div 1024000,
        Bz + (Dz * Sz * 50 + Wz * K * Sz * 40) Div 1024000, (Sz * 52) Div 1000,
        Bx + (Dx * Sz * 330 + Wx * K * Sz * 62) Div 1024000, By + (Dy * Sz * 330 + Wy * K * Sz * 62) Div 1024000,
        Bz + (Dz * Sz * 330 + Wz * K * Sz * 62) Div 1024000, (Sz * 46) Div 1000, (Sz * 40) Div 1000, M_SKIN, RO_HAND);
  If MDet > 0 Then
  Begin
    { quatre doigts legerement replies vers la paume }
    For K := 0 To 3 Do
    Begin
      Ox := (K * 2 - 3) * 34;
      I := AddC(Bx + (Dx * Sz * 360 + Wx * Ox * Sz) Div 1024000, By + (Dy * Sz * 360 + Wy * Ox * Sz) Div 1024000,
        Bz + (Dz * Sz * 360 + Wz * Ox * Sz) Div 1024000, (Sz * 30) Div 1000,
        Bx + (Dx * Sz * (600 - AbsI(Ox)) + Wx * Ox * Sz + Nx * Sz * 70) Div 1024000,
        By + (Dy * Sz * (600 - AbsI(Ox)) + Wy * Ox * Sz + Ny * Sz * 70) Div 1024000,
        Bz + (Dz * Sz * (600 - AbsI(Ox)) + Wz * Ox * Sz + Nz * Sz * 70) Div 1024000, (Sz * 23) Div 1000, (Sz * 12) Div 1000,
        M_SKIN, RO_HAND);
    End;
  End;
  { pouce }
  I := AddC(Bx + (Dx * Sz * 110 + Wx * Sz * 70 + Nx * Sz * 30) Div 1024000, By + (Dy * Sz * 110 + Wy * Sz * 70 + Ny * Sz * 30) Div 1024000,
    Bz + (Dz * Sz * 110 + Wz * Sz * 70 + Nz * Sz * 30) Div 1024000, (Sz * 38) Div 1000,
    Bx + (Dx * Sz * 360 + Wx * Sz * 120 + Nx * Sz * 90) Div 1024000, By + (Dy * Sz * 360 + Wy * Sz * 120 + Ny * Sz * 90) Div 1024000,
    Bz + (Dz * Sz * 360 + Wz * Sz * 120 + Nz * Sz * 90) Div 1024000, (Sz * 26) Div 1000, (Sz * 20) Div 1000, M_SKIN, RO_HAND);
End;

{ apparence -> matieres }
Procedure RMats(Var Lk : TLook);
Var Sk, Hc, C, Tc, Bc : LongInt;
Begin
  Sk := SkinRGB[Lk.Skin And 3];
  Hc := HairRGB[Lk.Hair Mod 8];
  SetMat(M_SKIN, Sk, 34, 16, 260);
  If (MFem <> 0) And (MKid = 0) Then C := MixRGB(LipRGB[Lk.Skin And 3], $C03C58, 150 - (Lk.Skin And 3) * 25)
  Else C := MixRGB(LipRGB[Lk.Skin And 3], SkinRGB[Lk.Skin And 3], 110 - MKid * 30);
  SetMat(M_LIP, C, 90, 32, 200);
  SetMat(M_EYE, $EEEAE4, 160, 64, 0);
  { la Faucheuse : le visage reste dans l'ombre du capuchon }
  If Lk.Uni = UN_ROBE Then
  Begin
    SetMat(M_SKIN, $3A3540, 20, 8, 40); SetMat(M_LIP, $2E2A34, 20, 8, 40); SetMat(M_EYE, $56525E, 20, 8, 0);
  End;
  C := (Lk.Eyes And 15) Mod NEYES;
  EyeC[3] := (EyeRGB[C] Shr 16) And 255; EyeC[4] := (EyeRGB[C] Shr 8) And 255; EyeC[5] := EyeRGB[C] And 255;
  EyeC[6] := (EyeCRGB[C] Shr 16) And 255; EyeC[7] := (EyeCRGB[C] Shr 8) And 255; EyeC[8] := EyeCRGB[C] And 255;
  { heterochromie : l'autre oeil bleu (ou noisette si le premier est bleu) }
  EyeC[9] := -1;
  If Lk.Eyes And 16 <> 0 Then
  Begin
    If (C = 3) Or (C = 10) Or (C = 11) Or (C = 4) Then EyeC[9] := 1 Else EyeC[9] := 10;
  End;
  If Lk.Hair Mod 8 = 0 Then SetMat(M_HAIR, Hc, 130, 64, 40) Else SetMat(M_HAIR, Hc, 110, 64, 40);
  SetMat(M_BEARD, MixRGB(Hc, $000000, 40), 50, 32, 40);
  If Lk.Hair Mod 8 = 2 Then SetMat(M_BEARD, MixRGB(Hc, $402010, 90), 50, 32, 40);
  If Lk.Uni >= 0 Then
  Begin
    Case Lk.Uni Of
      UN_COAT : Begin Tc := $E8E8E2; Bc := $3A4254; End;      { blouse blanche }
      UN_POLICE : Begin Tc := $36558E; Bc := $1C2848; End;    { uniforme bleu }
      UN_CHEF : Begin Tc := $F0F0EA; Bc := $3A3A3E; End;      { veste blanche }
      UN_ARMY : Begin Tc := $5E6A3A; Bc := $4E5830; End;      { kaki }
      UN_SUIT : Begin Tc := $2A2E3C; Bc := $2A2E3C; End;      { complet sombre }
      UN_SPORT : Begin Tc := $C42A2A; Bc := $EEEEEA; End;     { maillot et short }
      UN_DARK : Begin Tc := $1E1E22; Bc := $222226; End;      { tout en noir }
      UN_FIRE : Begin Tc := $3C3A2E; Bc := $2E2C24; End;      { veste de pompier }
      UN_MAID : Begin Tc := $8AAED0; Bc := $8AAED0; End;      { blouse bleu clair }
      UN_GARDEN : Begin Tc := $4E7A3A; Bc := $5C4A30; End;    { vert et brun }
      UN_REPAIR : Begin Tc := $4A5E80; Bc := $4A5E80; End;    { combinaison }
      UN_BAILIFF : Begin Tc := $5C5E66; Bc := $4C4E56; End;   { complet gris }
      UN_ROBE : Begin Tc := $16141C; Bc := $16141C; End;      { grande robe sombre }
      R_BLUE : Begin Tc := $2E4A90; Bc := Tc; End;
    Else
      Begin Tc := $B02428; Bc := Tc; End;
    End;
  End
  Else
  Begin
    Tc := ClothRGB[Lk.Top Mod 13]; Bc := ClothRGB[Lk.Bot Mod 13];
  End;
  If MTopS = 4 Then Tc := MixRGB(Tc, $9A8A78, 110);
  If MBab > 0 Then
  Begin
    { grenouillere ou pyjama uni, couleur pastel }
    Tc := BabyRGB[Lk.Top Mod 6]; Bc := Tc;
  End;
  SetMat(M_TOP, Tc, 20, 8, 120);
  If MTopS = 3 Then SetMat(M_TOP, Tc, 34, 16, 100);
  SetMat(M_BOT, Bc, 18, 8, 120);
  MJeans := Ord((Lk.Bot Mod 13 = 1) And (MBotS = 0) And (Lk.Uni < 0) And (MBab = 0));
  If MJeans <> 0 Then SetMat(M_BOT, $3A5A8E, 16, 8, 120);
  If MTopS = 2 Then SetMat(M_BOT, Tc, 20, 8, 120);
  If MBab = 2 Then SetMat(M_SHOE, Tc, 20, 8, 120)
  Else If MKid <> 0 Then SetMat(M_SHOE, $D8D8DC, 60, 16, 40)
  Else If MTopS = 3 Then SetMat(M_SHOE, $1A1A1E, 200, 64, 20)
  Else If (MFem <> 0) And ((MBotS = 2) Or (MTopS = 2)) Then SetMat(M_SHOE, MixRGB(Tc, $201010, 120), 170, 64, 20)
  Else SetMat(M_SHOE, $4A2E1C, 150, 32, 20);
  If MBab = 2 Then SetMat(M_SOLE, MixRGB(Tc, $FFFFFF, 120), 20, 8, 120)
  Else If MKid <> 0 Then SetMat(M_SOLE, $3A70C8, 20, 8, 40) Else SetMat(M_SOLE, $2A2420, 20, 8, 40);
  SetMat(M_WHITE, $EEEEEA, 20, 8, 120);
  If (Lk.Top Mod 13 = 0) Or (Lk.Top Mod 13 = 4) Then SetMat(M_TIE, $2A3A70, 60, 16, 80) Else SetMat(M_TIE, $A01C24, 60, 16, 80);
  SetMat(M_BELT, $3A2414, 140, 32, 40);
  SetMat(M_FRAME, $1C1A1C, 220, 64, 0);
  SetMat(M_HAT, Tc, 20, 8, 100);
  If Lk.Acc = AC_HAT Then SetMat(M_HAT, $8A6A3E, 20, 8, 100);
  If Lk.Uni = UN_POLICE Then SetMat(M_HAT, $1C2848, 40, 16, 100);
  If Lk.Uni = UN_CHEF Then SetMat(M_HAT, $F6F6F2, 20, 8, 120);
  If Lk.Uni = UN_COAT Then SetMat(M_TIE, $6A7A9A, 60, 16, 80);
  If Lk.Uni = UN_FIRE Then SetMat(M_HAT, $C42820, 60, 16, 100);         { casque rouge }
  If Lk.Uni = UN_GARDEN Then SetMat(M_HAT, $4E7A3A, 20, 8, 100);
  If Lk.Uni = UN_REPAIR Then SetMat(M_HAT, $D08A20, 30, 8, 100);
  If Lk.Uni = UN_ROBE Then SetMat(M_HAIR, $1C1822, 20, 8, 120);         { capuchon (la robe) }
  If Lk.Uni = UN_BAILIFF Then SetMat(M_TIE, $5A1A20, 60, 16, 80);
  { couverture (pose couchee) : courtepointe bleue, rose pour les petits }
  If Lk.Stage <= AG_BAMBIN Then SetMat(M_BLANKET, $D89AB0, 16, 8, 140) Else SetMat(M_BLANKET, $5274B4, 16, 8, 140);
  SetMat(M_GOLD, $E0B048, 220, 32, 0);
End;

{ le modele complet : Pose, Fr (image de la marche) }
Procedure RModel(Var Lk : TLook; Pose, Fr : LongInt);
Var Ht, Hh, Ch, S, J, I, K, Ph, A, B, Bd, Px, Tilt, Lu, Lf, Lt, Ls, Up, Shx, DelR, UpR, ElR, FaR, WrR, ThR, KnR, CaR,
    AnR, NeR, NbR, ChR, ChRy, ChRz, WaR, WaRz, PeR, PeRz, Sv, Dz, Sl, Mx, My, Mz, Lift, Fs, Ax, Ay, Az, LegM,
    Sleeve, Hem, HemR, Stoop, Hs : LongInt;
Begin
  NPr := 0;
  MFem := Ord(Lk.Sex = 0); MKid := Ord(Lk.Stage <= AG_ENFANT); MOld := Ord(Lk.Stage = AG_AINE);
  If Lk.Stage < AG_ADO Then MFem := Ord((Lk.Sex = 0) And False);
  MSkinI := Lk.Skin And 3; MHairI := Lk.Hair Mod 8;
  If (Lk.Hair And 8) <> 0 Then MHl := 1 Else MHl := 0;
  MUni := Lk.Uni;
  { bebe (2) et bambin (1) : crane rond et grand, traits groupes en bas }
  MBab := 0;
  If Lk.Stage = AG_BEBE Then MBab := 2 Else If Lk.Stage = AG_BAMBIN Then MBab := 1;
  If MEyeX > 0 Then MEyeK := (MEyeK * 1000) Div MEyeX;
  MEyeX := 1000 + MBab * 140; MEyeK := (MEyeK * MEyeX) Div 1000;
  HairSt := Lk.HairS Mod NHAIRS;
  { le bebe n'a qu'un duvet ; le bambin garde des cheveux courts }
  If MBab = 2 Then HairSt := 5;
  If (MBab = 1) And ((HsLenT[HairSt] > 1) Or ((HsXT[HairSt] >= 1) And (HsXT[HairSt] <= 4)) Or (HsXT[HairSt] = 6)) Then
    If Lk.Sex = 0 Then HairSt := 8 Else HairSt := 0;
  Hs := HairSt;
  MTopS := Lk.TopS Mod 4; MBotS := Lk.BotS Mod 3;
  If MTopS = 2 Then MBotS := 3;                 { robe }
  If (MOld <> 0) And (MTopS = 0) Then MTopS := 4;  { cardigan }
  If (MOld <> 0) And (MBotS = 1) Then MBotS := 0;  { jamais de short pour les aines }
  If (MOld <> 0) And (Lk.Sex = 0) And (MBotS = 0) And (MTopS <> 3) Then MBotS := 2;
  { bebe : grenouillere unie (pieds compris) ; bambin : pyjama uni }
  If MBab > 0 Then Begin MTopS := 5; MBotS := 0; End;
  { uniformes de travail : la coupe du haut et du bas }
  Case MUni Of
    UN_COAT, UN_POLICE, UN_ARMY, UN_CHEF : Begin MTopS := 1; MBotS := 0; End;
    UN_SUIT : Begin MTopS := 3; MBotS := 0; End;
    UN_SPORT : Begin MTopS := 0; MBotS := 1; End;
    UN_DARK : Begin MTopS := 0; MBotS := 0; End;
    UN_FIRE, UN_GARDEN, UN_REPAIR : Begin MTopS := 1; MBotS := 0; End;
    UN_BAILIFF : Begin MTopS := 3; MBotS := 0; End;
    UN_MAID : Begin MTopS := 2; MBotS := 3; End;
    UN_ROBE : Begin MTopS := 2; MBotS := 3; HairSt := 1; Hs := 1; End;
  End;
  { couche sous la couverture : pas de jupe evasee qui la traverserait }
  If (Pose = PS_LIE) And (MBotS >= 2) Then MBotS := 0;
  BeardSt := -1;
  If (Lk.Sex = 1) And (Lk.Stage >= AG_ADULTE) Then
  Begin
    If Lk.Acc = AC_BEARD Then
    Begin
      Case ((Lk.Feat Shr 5) And 7) Mod 3 Of 0 : BeardSt := 1; 1 : BeardSt := 3; Else BeardSt := 0; End;
    End
    Else If (Lk.Feat Shr 3) And 3 = 3 Then BeardSt := 2;
  End;
  MBald := 0;
  { proportions }
  Case Lk.Stage Of
    AG_BEBE : Begin Ht := 2650; Hh := 700; MRx := 1180; End;
    AG_BAMBIN : Begin Ht := 3450; Hh := 760; MRx := 1150; End;
    AG_ENFANT : Begin Ht := 4900; Hh := 910; MRx := 1100; End;
    AG_ADO : Begin Ht := 6350; Hh := 960; MRx := 960; End;
    AG_AINE : Begin Ht := 6800; Hh := 990; MRx := 1000; End;
  Else
    Begin Ht := 7000; Hh := 1000; MRx := 1000; End;
  End;
  If (Lk.Sex = 0) And (Lk.Stage >= AG_ADO) Then Begin Ht := (Ht * 95) Div 100; Hh := (Hh * 96) Div 100; End;
  Ch := Ht - Hh;
  MSc := (Ch * 1000) Div 6000;
  MRx := (MRx * MSc) Div 1000;
  HdS := Hh;
  If MKid <> 0 Then MLowF := 880 Else MLowF := 1000;
  If MBab = 2 Then MLowF := 780 Else If MBab = 1 Then MLowF := 830;
  If (Md0 >= 60) Then MSmile := 16 Else If Md0 < 35 Then MSmile := -12 Else MSmile := 4;
  { maquillage des yeux (bits 5..7 de Eyes) : 1 brun, 2 bleu, 3 vert,
    4 violet, 5 charbonneux (avec trait), 6 eye-liner seul, 7 orange }
  MShadow := (Lk.Eyes Shr 5) And 7;
  If (MShadow = 5) Or (MShadow = 6) Then MLiner := 1 Else MLiner := 0;
  If (MKid <> 0) And (Lk.Stage < AG_ADO) Then Begin MShadow := 0; MLiner := 0; End;
  { mesures (unites de l'adulte, mises a l'echelle) }
  If MFem <> 0 Then
  Begin
    Shx := 620; DelR := 132; UpR := 112; ElR := 88; FaR := 96; WrR := 60; ThR := 300; KnR := 168; CaR := 176; AnR := 98;
    NeR := 165; NbR := 192; ChR := 540; ChRy := 500; ChRz := 360; WaR := 450; WaRz := 330; PeR := 730; PeRz := 400;
  End
  Else
  Begin
    Shx := 700; DelR := 150; UpR := 138; ElR := 106; FaR := 118; WrR := 74; ThR := 286; KnR := 178; CaR := 172; AnR := 104;
    NeR := 198; NbR := 228; ChR := 590; ChRy := 540; ChRz := 345; WaR := 545; WaRz := 365; PeR := 650; PeRz := 380;
  End;
  If Lk.Stage = AG_ADO Then Begin ChR := (ChR * 94) Div 100; WaR := (WaR * 94) Div 100; DelR := (DelR * 92) Div 100; End;
  If MOld <> 0 Then Begin WaR := WaR + 60; WaRz := WaRz + 50; Shx := Shx - 20; End;
  If MBab > 0 Then
  Begin
    { epaules etroites et arrondies, ventre rond, membres potelees }
    Shx := Shx - 60 - MBab * 60; DelR := DelR - 10 * MBab; ChR := ChR - 30 * MBab; WaR := WaR + 20 * MBab; WaRz := WaRz + 15 * MBab;
    UpR := UpR + 10 * MBab; ElR := ElR + 12 * MBab; FaR := FaR + 8 * MBab; ThR := ThR + 20 * MBab; KnR := KnR + 10 * MBab;
    NbR := NbR + 30 * MBab;
  End;
  Stoop := 0; If MOld <> 0 Then Stoop := FW(120);
  { reperes verticaux }
  NeckY := FC(944); ShY := FC(925); ChestY := FC(850); WaistY := FC(742); PelY := FC(655);
  Lu := FC(203); Lf := FC(170); Lt := FC(272); Ls := FC(272);
  If MBab > 0 Then Begin Lt := FC(600) - FC(325); Ls := FC(325) - FC(55); End;
  Px := 0; Tilt := 0; Lift := 0;
  { ---- squelette selon la pose ---- }
  For S := 0 To 1 Do
  Begin
    Sv := S * 2 - 1;
    JSet(6 + S, Sv * FW(330), FC(600), 0);
    FdX[S] := Sv * 200; FdZ[S] := 1004;
  End;
  Case Pose Of
    PS_WALK :
      Begin
        Ph := (Fr And 3) * 256 + 128;
        For S := 0 To 1 Do
        Begin
          Sv := S * 2 - 1;
          If S = 0 Then A := (ISin(Ph) * 80) Div 16384 Else A := -(ISin(Ph) * 80) Div 16384;
          If S = 0 Then B := ISin((Ph + 256) And 1023) Else B := ISin((Ph + 768) And 1023);
          Bd := MaxI(0, (B * 110) Div 16384);
          JFrom(8 + S, 6 + S, 0, -ICos(A And 1023), ISin(A And 1023), Lt);
          JFrom(10 + S, 8 + S, 0, -ICos((A - Bd) And 1023), ISin((A - Bd) And 1023), Ls);
          FdX[S] := Sv * 60; FdZ[S] := 1020;
        End;
        Lift := FC(55) - MinI(JY[10], JY[11]);
      End;
    PS_SIT, PS_SITF :
      Begin
        Lift := FC(325) + FV(40) - FC(600);
        For S := 0 To 1 Do
        Begin
          Sv := S * 2 - 1;
          JSet(6 + S, Sv * FW(320), FC(600), 0);
          JSet(8 + S, Sv * FW(300), FC(600) + FV(10), Lt);
          JSet(10 + S, Sv * FW(300), FC(55) - Lift, Lt + FV(30));
        End;
      End;
  Else
    Begin
      { debout : poids sur la jambe droite (S = 1), leger hanchement }
      Px := FW(45); Tilt := FV(12);
      JSet(6, -FW(330) + Px, FC(600) - Tilt, 0); JSet(7, FW(330) + Px, FC(600) + Tilt, 0);
      JSet(9, FW(300), FC(325), FW(10)); JSet(11, FW(290), FC(55), -FW(10));
      JSet(8, -FW(300), FC(325) + FV(8), FW(70)); JSet(10, -FW(345), FC(55), FW(70));
      FdX[0] := -330; FdZ[0] := 970; FdX[1] := 160; FdZ[1] := 1010;
    End;
  End;
  For J := 0 To 11 Do JY[J] := JY[J] + Lift;
  { epaules (contre-inclinaison) }
  JSet(0, -FW(Shx), ShY - FV(30 + MBab * 90) + Tilt Div 2, -FW(40) + Stoop Div 2);
  JSet(1, FW(Shx), ShY - FV(30 + MBab * 90) - Tilt Div 2, -FW(40) + Stoop Div 2);
  For S := 0 To 1 Do
  Begin
    Sv := S * 2 - 1;
    Case Pose Of
      PS_WALK :
        Begin
          Ph := (Fr And 3) * 256 + 128;
          If S = 0 Then A := -(ISin(Ph) * 50) Div 16384 Else A := (ISin(Ph) * 50) Div 16384;
          JFrom(2 + S, S, Sv * 120, -ICos(A And 1023), ISin(A And 1023), Lu);
          JFrom(4 + S, 2 + S, Sv * 60, -ICos((A + 60) And 1023), ISin((A + 60) And 1023), Lf);
        End;
      PS_SIT :
        Begin
          JFrom(2 + S, S, Sv * 90, -1000, 220, Lu);
          JFrom(4 + S, 2 + S, -Sv * 120, -560, 830, Lf);
        End;
      PS_SITF, PS_ARMSF :
        Begin
          JFrom(2 + S, S, Sv * 120, -980, 200, Lu);
          JFrom(4 + S, 2 + S, -Sv * 260, 80, 980, Lf);
        End;
      PS_UP :
        Begin
          JFrom(2 + S, S, Sv * 700, 700, 100, Lu);
          JFrom(4 + S, 2 + S, Sv * 200, 980, 0, Lf);
        End;
      PS_WAVE :
        If S = 1 Then
        Begin
          JFrom(2 + S, S, 860, 300, 120, Lu);
          JFrom(4 + S, 2 + S, 100, 1000, 0, Lf);
        End
        Else
        Begin
          JFrom(2 + S, S, Sv * 120, -1000, -40, Lu);
          JFrom(4 + S, 2 + S, Sv * 50, -980, 210, Lf);
        End;
    Else
      Begin
        { bras detendus, un peu ecartes, coudes legerement plies }
        JFrom(2 + S, S, Sv * 125, -1000, -45, Lu);
        JFrom(4 + S, 2 + S, Sv * 40, -975, 220, Lf);
      End;
    End;
  End;
  PelY := PelY + Lift; WaistY := WaistY + Lift; ChestY := ChestY + Lift; NeckY := NeckY + Lift; ShY := ShY + Lift;
  For J := 0 To 5 Do JY[J] := JY[J] + Lift;
  { la tete }
  HdX := Px Div 3; HdY := Ch + (Hh * 500) Div 1000 + Lift; HdZ := FW(30) + Stoop;
  { pas de cou visible chez le bebe : la tete repose sur les epaules }
  If MBab > 0 Then HdY := HdY - (Hh * (200 + MBab * 75)) Div 1000;
  If MOld <> 0 Then HdY := HdY - FV(20);
  HipW := FW(PeR);
  { ourlet du haut (rentre ou non) }
  If (MTopS = 1) Or (MTopS = 3) Then HemY := WaistY - FV(40) Else HemY := WaistY - FV(110);
  If MTopS = 2 Then HemY := WaistY;
  { la ligne des cheveux selon la coiffure }
  If HsLenT[Hs] > 0 Then SetHl(352, 346, 330, 306, 284, 266, 232, 150, 60, 40, -40, -160, -260, -320, -350, -360, -360)
  Else If (HsXT[Hs] >= 1) And (HsXT[Hs] <= 4) Then SetHl(335, 333, 328, 316, 290, 250, 190, 90, 40, 70, 20, -100, -200, -270, -310, -330, -335)
  Else If HsXT[Hs] = 5 Then SetHl(300, 300, 296, 280, 250, 200, 120, 0, -60, -100, -150, -200, -260, -300, -320, -330, -330)
  Else If HsXT[Hs] = 6 Then SetHl(340, 338, 330, 315, 290, 250, 180, 60, -20, 50, 20, -100, -200, -260, -300, -320, -330)
  Else SetHl(330, 328, 322, 305, 275, 235, 160, 10, -50, 40, 10, -110, -210, -270, -310, -330, -335);
  If (HsLenT[Hs] = 1) And (MFem <> 0) Then SetHl(352, 346, 330, 306, 284, 266, 232, 150, 60, 40, -40, -160, -260, -320, -350, -360, -360);
  { front haut du bebe et du bambin : la ligne des cheveux remonte }
  If MBab > 0 Then For K := 0 To 16 Do HlT[K] := HlT[K] + (MBab * 70 * (16 - K)) Div 16 + MBab * 25;
  If HsPartT[Hs] = 1 Then HairPx := -130 Else HairPx := 0;
  If MDet = 0 Then RAoR := FW(90) Else RAoR := FW(70);
  RMats(Lk);
  { ---- tronc (une seule surface : bassin, ventre, poitrine, dos, trapezes) ---- }
  I := AddE(Px, PelY, -FW(10), FW(PeR), FV(330), FW(PeRz), 0, M_TOP, RO_TORSO);
  I := AddE(Px Div 2, WaistY - FV(40), FW(20), FW(WaR), FV(480), FW(WaRz), FW(260), M_TOP, RO_TORSO);
  I := AddE(0, ChestY - FV(40), Stoop Div 3, FW(ChR), FV(ChRy - 40), FW(ChRz), FW(260), M_TOP, RO_TORSO);
  If (Lk.Preg > 0) And (Lk.Stage >= AG_ADO) Then
  Begin
    { grossesse : ventre arrondi sous la poitrine, plus marque le 3e jour }
    I := AddE(Px Div 2, WaistY - FV(20), FW(150 + Lk.Preg * 95), FW(WaR - 60 + Lk.Preg * 30), FV(230 + Lk.Preg * 40),
      FW(230 + Lk.Preg * 75), FW(160), M_TOP, RO_TORSO);
  End;
  If MOld <> 0 Then I := AddE(0, WaistY - FV(80), FW(110), FW(WaR - 80), FV(260), FW(260), FW(200), M_TOP, RO_TORSO);
  If MBab > 0 Then
    { tronc du petit : une seule forme douce du bassin aux aisselles, ventre rond }
    I := AddE(Px Div 2, (PelY + ChestY) Div 2, FW(10), FW(WaR + 30), (ChestY - PelY) Div 2 + FV(200), FW(WaRz + 20), FW(200), M_TOP, RO_TORSO);
  If MFem <> 0 Then
  Begin
    { femme : poitrine discrete sous le vetement, une forme douce ;
      tres legere chez l'adolescente, aucune chez l'enfant }
    If Lk.Stage >= AG_ADULTE Then K := 900 Else If Lk.Stage = AG_ADO Then K := 600 Else K := 0;
    If K > 0 Then
      For S := -1 To 1 Do
        If S <> 0 Then I := AddE(S * FW(170), ChestY - FV(10), FW(200), FW((190 * K) Div 1000), FV((140 * K) Div 1000),
          FW((170 * K) Div 1000), FW(200), M_TOP, RO_TORSO);
  End
  Else If MKid = 0 Then
    { homme : un seul plan large, a peine bombe (pas de rondeurs separees) }
    I := AddE(0, ChestY + FV(50), FW(120), FW(460), FV(150), FW(200), FW(200), M_TOP, RO_TORSO);
  For S := -1 To 1 Do
    If S <> 0 Then
    Begin
      I := AddE(S * FW(250), ChestY + FV(170), -FW(200) + Stoop, FW(240), FV(260), FW(190), FW(160), M_TOP, RO_TORSO);
      { trapeze : du cou a l'epaule, pente douce (pas chez le petit) }
      If MBab = 0 Then I := AddC(S * FW(NbR - 60), NeckY + FV(70), -FW(80) + Stoop Div 2, FW(130), S * FW(Shx - 60), ShY - FV(60), -FW(50) + Stoop Div 2,
        FW(120), FW(170), M_TOP, RO_TORSO);
      { fessiers }
      I := AddE(Px + S * FW(200), PelY - FV(20), -FW(170), FW(230), FV(220), FW(210), FW(180), M_TOP, RO_TORSO);
    End;
  If MOld <> 0 Then I := AddE(0, ChestY + FV(220), -FW(250) + Stoop, FW(420), FV(250), FW(200), FW(220), M_TOP, RO_TORSO);
  { ---- bras ---- }
  For S := 0 To 1 Do
  Begin
    Sv := S * 2 - 1;
    { deltoide (sous la manche) }
    I := AddE(JX[S] + Sv * FW(24), JY[S] - FV(150), JZ[S], FW(DelR), FV(DelR + 60), FW(DelR + 10), FW(230), M_TOP, RO_SLEEVE);
    If (MTopS = 1) Or (MTopS = 3) Or (MTopS = 4) Or (MTopS = 5) Then Sleeve := 1 Else Sleeve := 0;
    If Sleeve <> 0 Then
    Begin
      I := AddC(JX[S], JY[S] - FV(100), JZ[S], FW(UpR + 14), JX[2 + S], JY[2 + S], JZ[2 + S], FW(ElR + 26), FW(150), M_TOP, RO_ARM);
      I := AddC(JX[2 + S], JY[2 + S], JZ[2 + S], FW(ElR + 32), JX[4 + S] - (JX[4 + S] - JX[2 + S]) Div 12,
        JY[4 + S] - (JY[4 + S] - JY[2 + S]) Div 12, JZ[4 + S] - (JZ[4 + S] - JZ[2 + S]) Div 12, FW(WrR + 30), FW(60), M_TOP, RO_ARM);
      { poignet nu sous la manchette }
      I := AddC(JX[2 + S] + ((JX[4 + S] - JX[2 + S]) * 7) Div 10, JY[2 + S] + ((JY[4 + S] - JY[2 + S]) * 7) Div 10,
        JZ[2 + S] + ((JZ[4 + S] - JZ[2 + S]) * 7) Div 10, FW(WrR + 4), JX[4 + S], JY[4 + S], JZ[4 + S], FW(WrR), FW(20), M_SKIN, RO_ARM);
    End
    Else
    Begin
      I := AddC(JX[S], JY[S] - FV(100), JZ[S], FW(UpR), JX[2 + S], JY[2 + S], JZ[2 + S], FW(ElR), FW(100), M_SKIN, RO_ARM);
      I := AddC(JX[2 + S], JY[2 + S], JZ[2 + S], FW(ElR + 6), JX[4 + S], JY[4 + S], JZ[4 + S], FW(WrR), FW(70), M_SKIN, RO_ARM);
      { muscle de l'avant-bras }
      I := AddC(JX[2 + S] + (JX[4 + S] - JX[2 + S]) Div 12, JY[2 + S] + (JY[4 + S] - JY[2 + S]) Div 12,
        JZ[2 + S] + (JZ[4 + S] - JZ[2 + S]) Div 12, FW(FaR + 6), JX[2 + S] + (JX[4 + S] - JX[2 + S]) Div 2,
        JY[2 + S] + (JY[4 + S] - JY[2 + S]) Div 2, JZ[2 + S] + (JZ[4 + S] - JZ[2 + S]) Div 2, FW(FaR - 14), FW(70), M_SKIN, RO_ARM);
      { manche courte : coupee net au milieu du bras }
      Mx := JX[S] + ((JX[2 + S] - JX[S]) * 46) Div 100; My := JY[S] + ((JY[2 + S] - JY[S]) * 46) Div 100;
      Mz := JZ[S] + ((JZ[2 + S] - JZ[S]) * 46) Div 100;
      I := AddC(JX[S], JY[S] - FV(90), JZ[S], FW(UpR + 22), Mx + (JX[2 + S] - JX[S]) Div 10, My + (JY[2 + S] - JY[S]) Div 10,
        Mz + (JZ[2 + S] - JZ[S]) Div 10, FW(UpR + 20), FW(60), M_TOP, RO_SLEEVE);
      PClip(I, JX[2 + S] - JX[S], JY[2 + S] - JY[S], JZ[2 + S] - JZ[S], Mx, My, Mz);
    End;
    RHand(4 + S, 2 + S, Sv, FV(1000));
  End;
  { ---- jambes ---- }
  If (MBotS = 0) Then LegM := 0 Else LegM := 1;
  For S := 0 To 1 Do
  Begin
    Sv := S * 2 - 1;
    Ax := JX[10 + S]; Ay := JY[10 + S]; Az := JZ[10 + S];
    If LegM = 0 Then
    Begin
      I := AddC(JX[6 + S], JY[6 + S], JZ[6 + S], FW(ThR + 30), JX[8 + S], JY[8 + S], JZ[8 + S], FW(KnR + 40), FW(170), M_BOT, RO_LEG);
      I := AddC(JX[8 + S], JY[8 + S], JZ[8 + S], FW(KnR + 40), Ax, Ay + FV(10), Az, FW(AnR + 72), FW(60), M_BOT, RO_LEG);
    End
    Else
    Begin
      I := AddC(JX[6 + S], JY[6 + S], JZ[6 + S], FW(ThR), JX[8 + S], JY[8 + S], JZ[8 + S], FW(KnR), FW(170), M_SKIN, RO_LEG);
      I := AddC(JX[8 + S], JY[8 + S], JZ[8 + S], FW(KnR - 6), Ax, Ay, Az, FW(AnR), FW(60), M_SKIN, RO_LEG);
      { mollet et rotule }
      I := AddC(JX[8 + S] + (Ax - JX[8 + S]) Div 8, JY[8 + S] + (Ay - JY[8 + S]) Div 8, JZ[8 + S] - FW(40),
        FW(CaR), JX[8 + S] + (Ax - JX[8 + S]) Div 2, JY[8 + S] + (Ay - JY[8 + S]) Div 2, JZ[8 + S] - FW(30), FW(CaR - 50), FW(80), M_SKIN, RO_LEG);
      If MDet > 0 Then I := AddE(JX[8 + S], JY[8 + S] + FV(6), JZ[8 + S] + FW(KnR - 60), FW(80), FV(70), FW(70), FW(50), M_SKIN, RO_LEG);
      If MBotS = 1 Then
      Begin
        { short }
        Mx := JX[6 + S] + ((JX[8 + S] - JX[6 + S]) * 50) Div 100; My := JY[6 + S] + ((JY[8 + S] - JY[6 + S]) * 50) Div 100;
        Mz := JZ[6 + S] + ((JZ[8 + S] - JZ[6 + S]) * 50) Div 100;
        I := AddC(JX[6 + S], JY[6 + S] + FV(20), JZ[6 + S], FW(ThR + 50), JX[8 + S], JY[8 + S], JZ[8 + S], FW(ThR + 10), FW(60), M_BOT, RO_LEG);
        PClip(I, JX[8 + S] - JX[6 + S], JY[8 + S] - JY[6 + S], JZ[8 + S] - JZ[6 + S], Mx, My, Mz);
      End;
    End;
    { chaussure : talon, bout, semelle }
    Fs := FW(1000);
    I := AddC(Ax, Ay - FV(10), Az, FW(AnR + 20), Ax + (FdX[S] * FW(230)) Div 1024, FV(80) + (Ay - FC(55)), Az + (FdZ[S] * FW(230)) Div 1024,
      FW(105), FW(70), M_SHOE, RO_SHOE);
    I := AddC(Ax - (FdX[S] * FW(80)) Div 1024, FV(30) + (Ay - FC(55)) + FW(20), Az - (FdZ[S] * FW(80)) Div 1024, FW(118),
      Ax + (FdX[S] * FW(470)) Div 1024, FV(18) + (Ay - FC(55)) + FW(15), Az + (FdZ[S] * FW(470)) Div 1024, FW(92), FW(70), M_SHOE, RO_SHOE);
    PClip(I, 0, 1024, 0, 0, Ay + FV(10), 0);
    I := AddC(Ax - (FdX[S] * FW(85)) Div 1024, (Ay - FC(55)) + FW(70), Az - (FdZ[S] * FW(85)) Div 1024, FW(128),
      Ax + (FdX[S] * FW(480)) Div 1024, (Ay - FC(55)) + FW(70), Az + (FdZ[S] * FW(480)) Div 1024, FW(102), 0, M_SOLE, RO_SHOE);
    PClip(I, 0, 1024, 0, 0, (Ay - FC(55)) + FW(40), 0);
    PClip(I, 0, -1024, 0, 0, Ay - FC(55), 0);
  End;
  { ---- jupe ou robe : cloche evasee avec plis ---- }
  If (MBotS = 2) Or (MBotS = 3) Then
  Begin
    If MOld <> 0 Then Hem := FC(230) + Lift Else Hem := FC(355) + Lift;
    If Pose = PS_SIT Then Hem := FC(600) + Lift - FV(20);
    HemR := FW(PeR + 140);
    If (Pose = PS_SIT) Or (Pose = PS_SITF) Then
    Begin
      I := AddC(Px, WaistY, 0, FW(WaR + 30), Px, PelY - FV(30), FW(120), FW(PeR + 60), FW(150), M_BOT, RO_SKIRT);
      For S := 0 To 1 Do
        I := AddC(JX[6 + S], JY[6 + S] + FV(15), JZ[6 + S], FW(ThR + 70), JX[8 + S], JY[8 + S] + FV(20), JZ[8 + S] - FW(40),
          FW(ThR + 30), FW(150), M_BOT, RO_SKIRT);
    End
    Else
    Begin
      I := AddC(Px, WaistY + FV(10), 0, FW(WaR + 20), Px, Hem, FW(20), HemR, FW(140), M_BOT, RO_SKIRT);
      PClip(I, 0, -1024, 0, 0, Hem, 0);
      PDisp(I, FW(18), 5);
    End;
    If MBotS = 3 Then HemY := WaistY;
  End;
  { ---- cou, col ---- }
  I := AddC(HX(0), HY(-360), HZ(-50), HR(NeR), 0, NeckY + FV(10), -FW(70) + Stoop Div 2, FW(NbR), FW(80),
    M_SKIN, RO_NECK);
  If (MTopS = 1) Or (MTopS = 3) Then
  Begin
    { col montant de la chemise, ouvert en V devant }
    I := AddC(0, NeckY - FV(40), -FW(80) + Stoop Div 2, FW(NbR + 34), 0, NeckY + FV(120), -FW(70) + Stoop Div 2, FW(NbR + 14),
      FW(20), M_TOP, RO_COLLAR);
    If MTopS = 3 Then PMt[I] := M_WHITE;
    PClip(I, -1024, 300, 0, 0, NeckY - FV(40), 0);
    PClip(I, 1024, 300, 0, 0, NeckY - FV(40), 0);
    PCl[I] := CL_OR;
  End;
  If MTopS = 2 Then HemY := WaistY;
  If Pose = PS_LIE Then
  Begin
    { couche sur le dos : la couverture couvre des pieds a la poitrine
      (une nappe aplatie, coupee droite sous les aisselles ; le devant du
      corps est vers le haut), le drap blanc replie par-dessus }
    I := AddE(0, FC(370), FW(240), FW(1000), FC(590), FW(390), 0, M_BLANKET, RO_NONE);
    PClip(I, 0, 1024, 0, 0, FC(800), 0);
    If (Lk.Preg > 0) And (Lk.Stage >= AG_ADO) Then
    Begin
      { femme enceinte : le ventre fait une bosse ronde sous la couverture }
      I := AddE(Px Div 2, WaistY - FV(170), FW(380), FW(WaR + 60 + Lk.Preg * 40), FV(320 + Lk.Preg * 60),
        FW(380 + Lk.Preg * 190), FW(240), M_BLANKET, RO_NONE);
      PClip(I, 0, 1024, 0, 0, FC(800), 0);
    End;
    I := AddC(-FW(660), FC(795), FW(380), FW(55), FW(660), FC(795), FW(380), FW(55), FW(30), M_WHITE, RO_NONE);
  End;
  RHeadModel(Lk);
End;

{ ---- prises de vue ---- }
Procedure RSetup(W, H, Opq : LongInt);
Begin
  RW := MinI(W, RMAXW); RH := MinI(H, RMAXH); ROpaque := Opq; RStat := 0;
  RExpo := 1024;
End;

Procedure RRunAll;
Begin
  RLights; RTiles;
  REdge := MaxI(4, (CUps * 2) Div 16);
  RPass1(0, RH - 1);
  RPass2(0, RH - 1);
  RQuant;
End;

{ portrait : buste cadre serre (tete, cou, epaules, haut des bras) }
Procedure RPortraitPrep(Var Lk : TLook; S, Md : LongInt);
Var U : LongInt;
Begin
  Md0 := Md;
  If S >= 56 Then MDet := 2 Else MDet := 1;
  { en petit, les yeux sont un peu agrandis (au moins un point net pour
    l'iris) : 1800 / S hu par point }
  MEyeK := Clamp(1024 + ((1800 Div MaxI(1, S) - 14) * 1024) Div 36, 1024, 1460); MEyeX := 1000;
  RModel(Lk, PS_STAND, 0);
  RSetup(S, S, 1);
  RBgTop := $A8CCEC; RBgBot := $E4EEF6;
  U := ((1800 + MBab * 160) * HdS * 16) Div (1000 * S);
  RCam(-20, 10, HdX, HdY - (HdS * (300 - MBab * 120)) Div 1000, HdZ, S Div 2, S Div 2, U);
End;

Procedure RPortrait(Var Lk : TLook; S, Md : LongInt);
Begin
  RPortraitPrep(Lk, S, Md);
  RRunAll;
End;

{ apercu en pied : Turn 0 face (un peu de trois-quarts), 1 et 3 trois-quarts, 2 dos }
Procedure RBodyPrep(Var Lk : TLook; Ht, Turn, Md : LongInt);
Var W, Top, Yaw : LongInt;
Begin
  Md0 := Md;
  If Ht >= 120 Then MDet := 1 Else MDet := 0;
  MEyeK := Clamp(1024 + ((7500 Div MaxI(1, Ht) - 14) * 1024) Div 36, 1024, 1460); MEyeX := 1000;
  RModel(Lk, PS_STAND, 0);
  W := (Ht * 52) Div 100 + 16;
  RSetup(W, Ht + 6, 0);
  Top := HdY + (HdS * 560) Div 1000;
  Case Turn And 3 Of 1 : Yaw := 150; 2 : Yaw := 512; 3 : Yaw := -150; Else Yaw := -40; End;
  RCam(Yaw, 12, 0, 0, 0, W Div 2, Ht + 3, (Top * 16) Div Ht);
End;

Procedure RBody(Var Lk : TLook; Ht, Turn, Md : LongInt);
Begin
  RBodyPrep(Lk, Ht, Turn, Md);
  RRunAll;
End;

{ sprite de la vue de la maison : Dir 0..7 (0 face), HtPx hauteur d'un adulte debout }
Var SpAx, SpAy, SpAx0, SpAy0 : LongInt;      { point d'ancrage du sprite (pieds, ou siege) }

Procedure RSpritePrep(Var Lk : TLook; Pose, Fr, Dir, HtPx : LongInt);
Var W, H, Top, U, Ay : LongInt;
Begin
  Md0 := 60;
  MDet := 0;
  If HtPx >= 56 Then MDet := 1;
  MEyeK := 1024; MEyeX := 1000;
  RModel(Lk, Pose, Fr);
  Top := HdY + (HdS * 560) Div 1000;
  U := (7000 * 16) Div HtPx;
  If Pose = PS_LIE Then
  Begin
    { couche sur le dos : la camera de la maison est calculee comme pour un
      Viveo debout (repere du monde), puis ses trois axes sont exprimes dans
      le repere du modele couche : y(modele) = -z(monde) (la tete vers
      l'oreiller, a l'oppose de la direction), z(modele) = y(monde) (le
      devant du corps vers le haut) }
    W := (Top * 16 * 100) Div (U * 100) + 4;
    H := (Top * 16 * 62) Div (U * 100) + 6;
    RSetup(W, H, 0);
    SpAx := W Div 2; SpAy := H Div 2;
    RCam(Dir * 128, 85, 0, (Top * 48) Div 100, -FW(200), SpAx, SpAy, U);
    Ay := CRy; CRy := -CRz; CRz := Ay;
    Ay := CUy; CUy := -CUz; CUz := Ay;
    Ay := CVy; CVy := -CVz; CVz := Ay;
    RExpo := 1000;
    Exit;
  End;
  H := (Top * 16 * 90) Div (U * 100) + 10;
  If MUni = UN_CHEF Then H := H + (HdS * 16 * 460) Div (1000 * U);
  W := (Top * 16 * 62) Div (U * 100) + 6;
  If (Pose = PS_UP) Or (Pose = PS_WAVE) Then H := H + (FV(300) * 16) Div U;
  If (Pose = PS_SIT) Or (Pose = PS_SITF) Then
  Begin
    { ancre au siege : les jambes descendent devant }
    Ay := JY[6];
    H := H + 6;
  End
  Else Ay := 0;
  RSetup(W, H, 0);
  SpAx := W Div 2;
  If Ay = 0 Then SpAy := H - 4 Else SpAy := H - 4 - (Ay * 16 * 87) Div (U * 100);
  RCam(Dir * 128, 85, 0, Ay, 0, SpAx, SpAy, U);
  { vu d'en haut, le dessus recoit toute la lumiere : exposition reduite }
  RExpo := 1000;
End;

Procedure RSprite(Var Lk : TLook; Pose, Fr, Dir, HtPx : LongInt);
Begin
  RSpritePrep(Lk, Pose, Fr, Dir, HtPx);
  RRunAll;
End;

{ ---- cache des images ---- }
{ Les images (portraits, apercus en pied, sprites de la maison) sont rendues
  par petits morceaux a chaque top de la minuterie (RJobStep, budget compte
  en evaluations du champ) : le bureau ne se bloque jamais. Une image
  demandee et absente est mise dans la file ; l'appelant dessine en
  attendant une silhouette (portrait) ou l'ancien bonhomme (maison). Deux
  reserves : NRC grandes cases (portraits, apercus), NSP petites (sprites). }
Const
  NSP = 96; SPSLOT = 6656; NRQ = 24;
  RJ_BUDGET = 9000;          { evaluations du champ par top (environ 0,1 s) }
Var
  SpPool : PBA;
  SpA, SpB, SpC, SpW, SpH, SpUse, SpXa, SpYa : Array[0..NSP - 1] Of LongInt;
  RqLk : Array[0..NRQ - 1] Of TLook;
  RqKind, RqS, RqT, RqMd, RqA, RqB, RqC, RqLast : Array[0..NRQ - 1] Of LongInt;
  RqN, JbPh, JbRow, RDone, RBusy : LongInt;

Procedure RCacheInit;
Var K : LongInt;
Begin
  SpPool := MemGet(NSP * SPSLOT);
  For K := 0 To NSP - 1 Do Begin SpA[K] := -1; SpB[K] := -1; SpC[K] := -1; SpUse[K] := 0; End;
  RqN := 0; JbPh := 0; RDone := 0;
End;

Procedure RKey(Var Lk : TLook; Kind, S, Turn, Md : LongInt; Var A, B, C : LongInt);
Var Mc : LongInt;
Begin
  If Kind = 2 Then Mc := Md And 63
  Else If Md >= 60 Then Mc := 2 Else If Md >= 35 Then Mc := 1 Else Mc := 0;
  A := (((((Lk.Sex And 1) * 8 + (Lk.Stage And 7)) * 4 + (Lk.Skin And 3)) * 16 + (Lk.Hair And 15)) * 32 + (Lk.HairS And 31));
  A := ((A * 256 + (Lk.Eyes And 255)) * 8 + (Lk.Face And 7)) * 8 + (Lk.Acc And 7);
  B := ((((Lk.Top And 15) * 4 + (Lk.TopS And 3)) * 16 + (Lk.Bot And 15)) * 4 + (Lk.BotS And 3)) * 64 + ((Lk.Uni + 1) And 63);
  B := B * 256 + (Lk.Feat And 255);
  C := (((Kind And 3) * 1024 + (S And 1023)) * 8 + (Turn And 7)) * 64 + Mc;
  C := C + (Lk.Preg And 3) * 4194304;
End;

{ cherche une image deja rendue (-1 : absente) ; les sprites sont numerotes
  a partir de NRC }
Function RFind(A, B, C, Kind : LongInt) : LongInt;
Var K : LongInt;
Begin
  RFind := -1;
  If Kind = 2 Then
  Begin
    For K := 0 To NSP - 1 Do
      If (SpA[K] = A) And (SpB[K] = B) And (SpC[K] = C) Then
      Begin
        Inc(RcClock); SpUse[K] := RcClock; RFind := NRC + K; Exit;
      End;
  End
  Else
    For K := 0 To NRC - 1 Do
      If (RcA[K] = A) And (RcB[K] = B) And (RcC[K] = C) Then
      Begin
        Inc(RcClock); RcUse[K] := RcClock; RFind := K; Exit;
      End;
End;

{ range l'image qui vient d'etre rendue (RBf, RW x RH) dans le cache }
Function RStore(A, B, C, Kind : LongInt) : LongInt;
Var K, Best : LongInt;
Begin
  If (Kind = 2) And (RW * RH <= SPSLOT) Then
  Begin
    Best := 0;
    For K := 1 To NSP - 1 Do If SpUse[K] < SpUse[Best] Then Best := K;
    Move(RBf^[0], SpPool^[Best * SPSLOT], RW * RH);
    SpA[Best] := A; SpB[Best] := B; SpC[Best] := C; SpW[Best] := RW; SpH[Best] := RH;
    SpXa[Best] := SpAx0; SpYa[Best] := SpAy0;
    Inc(RcClock); SpUse[Best] := RcClock;
    RStore := NRC + Best;
  End
  Else
  Begin
    Best := 0;
    For K := 1 To NRC - 1 Do If RcUse[K] < RcUse[Best] Then Best := K;
    Move(RBf^[0], RcPool^[Best * RCSLOT], MinI(RW * RH, RCSLOT));
    RcA[Best] := A; RcB[Best] := B; RcC[Best] := C; RcW[Best] := RW; RcH[Best] := RH;
    RcAx[Best] := SpAx0; RcAy[Best] := SpAy0;
    Inc(RcClock); RcUse[Best] := RcClock;
    RStore := Best;
  End;
End;

Procedure RPrep(Var Lk : TLook; Kind, S, Turn, Md : LongInt);
Begin
  Case Kind Of
    0 : RPortraitPrep(Lk, S, Md);
    1 : RBodyPrep(Lk, S, Turn, Md);
  Else
    RSpritePrep(Lk, (Md Shr 2) And 7, Md And 3, Turn, S);
  End;
  If Kind = 2 Then Begin SpAx0 := SpAx; SpAy0 := SpAy; End
  Else Begin SpAx0 := RW Div 2; SpAy0 := RH - 1; End;
  RLights; RTiles;
  REdge := MaxI(4, (CUps * 2) Div 16);
End;

{ rendu immediat (essais) }
Function RCacheNow(Var Lk : TLook; Kind, S, Turn, Md : LongInt) : LongInt;
Var A, B, C, E : LongInt;
Begin
  RKey(Lk, Kind, S, Turn, Md, A, B, C);
  E := RFind(A, B, C, Kind);
  If E < 0 Then
  Begin
    JbPh := 0;                 { le travail en cours recommencera }
    RPrep(Lk, Kind, S, Turn, Md);
    RPass1(0, RH - 1); RPass2(0, RH - 1); RQuant;
    E := RStore(A, B, C, Kind);
  End;
  RCacheNow := E;
End;

{ image prete, ou -1 (la demande est mise dans la file) }
Function RCacheGet(Var Lk : TLook; Kind, S, Turn, Md : LongInt) : LongInt;
Var A, B, C, E, K : LongInt;
Begin
  RCacheGet := -1;
  If (RBf = Nil) Or (RcPool = Nil) Or (SpPool = Nil) Then Exit;
  RKey(Lk, Kind, S, Turn, Md, A, B, C);
  E := RFind(A, B, C, Kind);
  If E >= 0 Then Begin RCacheGet := E; Exit; End;
  For K := 0 To RqN - 1 Do
    If (RqA[K] = A) And (RqB[K] = B) And (RqC[K] = C) Then Begin RqLast[K] := Frames; Exit; End;
  If RqN >= NRQ Then Exit;
  RqLk[RqN] := Lk; RqKind[RqN] := Kind; RqS[RqN] := S; RqT[RqN] := Turn; RqMd[RqN] := Md;
  RqA[RqN] := A; RqB[RqN] := B; RqC[RqN] := C; RqLast[RqN] := Frames;
  Inc(RqN);
End;

Procedure RqPop;
Var K : LongInt;
Begin
  For K := 1 To RqN - 1 Do
  Begin
    RqLk[K - 1] := RqLk[K]; RqKind[K - 1] := RqKind[K]; RqS[K - 1] := RqS[K]; RqT[K - 1] := RqT[K];
    RqMd[K - 1] := RqMd[K]; RqA[K - 1] := RqA[K]; RqB[K - 1] := RqB[K]; RqC[K - 1] := RqC[K];
    RqLast[K - 1] := RqLast[K];
  End;
  If RqN > 0 Then Dec(RqN);
  JbPh := 0;
End;

{ un morceau du travail de rendu (appele a chaque top) ; rend 1 si une image
  vient d'etre terminee }
Function RJobStep(Bud : LongInt) : LongInt;
Var Spent, S0 : LongInt;
Begin
  RJobStep := 0;
  Spent := 0;
  While (RqN > 0) And (Spent < Bud) Do
  Begin
    If JbPh = 0 Then
    Begin
      { demande perimee (plus redemandee depuis 3 s) : abandonnee }
      If (Frames - RqLast[0] > 75) Or (Frames - RqLast[0] < 0) Then Begin RqPop; Continue; End;
      If RFind(RqA[0], RqB[0], RqC[0], RqKind[0]) >= 0 Then Begin RqPop; Continue; End;
      RPrep(RqLk[0], RqKind[0], RqS[0], RqT[0], RqMd[0]);
      JbRow := 0; JbPh := 1;
      Spent := Spent + 1500;
    End
    Else If JbPh = 1 Then
    Begin
      S0 := RStat; RPass1(JbRow, JbRow); Spent := Spent + RStat - S0 + 20;
      Inc(JbRow);
      If JbRow >= RH Then Begin JbRow := 0; JbPh := 2; End;
    End
    Else If JbPh = 2 Then
    Begin
      S0 := RStat; RPass2(JbRow, JbRow); Spent := Spent + RStat - S0 + 20;
      Inc(JbRow);
      If JbRow >= RH Then JbPh := 3;
    End
    Else
    Begin
      RQuant;
      S0 := RStore(RqA[0], RqB[0], RqC[0], RqKind[0]);
      RqPop;
      Inc(RDone); RJobStep := 1;
      Spent := Spent + 1000;
    End;
  End;
End;

{ copie d'une image du cache dans la cible courante (0 = transparent) }
Procedure RBlitC(E, X, Y : LongInt; Opaque : Boolean);
Var I, J, C, Base, W, H : LongInt; P : PBA;
Begin
  If E < 0 Then Exit;
  If E >= NRC Then Begin P := SpPool; Base := (E - NRC) * SPSLOT; W := SpW[E - NRC]; H := SpH[E - NRC]; End
  Else Begin P := RcPool; Base := E * RCSLOT; W := RcW[E]; H := RcH[E]; End;
  For J := 0 To H - 1 Do
    For I := 0 To W - 1 Do
    Begin
      C := P^[Base + J * W + I];
      If (C <> 0) Or Opaque Then Pix(X + I, Y + J, C);
    End;
End;

{ sprite du cache dans la vue de la maison (tampon de profondeur, teinte de
  l'heure LutCur, identifiant pour le clic) ; X, Y = point d'ancrage }
Var GhostR : LongInt;     { 0 : opaque ; R + 1 : fantome translucide de la rampe R }

Procedure RBlitZ(E, X, Y, D : LongInt);
Var I, J, C, Base, W, H, X0, Y0, Xs, Zi, Rb : LongInt;
Begin
  If (E < NRC) Or (E >= NRC + NSP) Then Exit;
  E := E - NRC;
  Base := E * SPSLOT; W := SpW[E]; H := SpH[E];
  X0 := X - SpXa[E]; Y0 := Y - SpYa[E];
  For J := 0 To H - 1 Do
  Begin
    Y := Y0 + J;
    If (Y < MaxI(ClY1 + TOffY, 0)) Or (Y > MinI(ClY2 + TOffY, ZH - 1)) Then Continue;
    Rb := RowA(Y - TOffY) - TOffX;
    For I := 0 To W - 1 Do
    Begin
      C := SpPool^[Base + J * W + I];
      If C = 0 Then Continue;
      Xs := X0 + I;
      If (Xs < MaxI(ClX1 + TOffX, 0)) Or (Xs > MinI(ClX2 + TOffX, ZW - 1)) Then Continue;
      Zi := Y * ZW + Xs;
      If GhostR <> 0 Then
      Begin
        { fantome : un point sur deux, teinte pale de la cause du deces }
        If ((Xs + Y) And 1) = 0 Then Continue;
        If (ZTest = 0) Or (D >= (ZB^[Zi] And ZMASK)) Then
        Begin
          If (C >= RAMP0) And (C < RAMP0 + NRAMP * NSH) Then TgtP^[Rb + Xs] := Col(GhostR - 1, 4 + ((C - RAMP0) Mod NSH) Div 2)
          Else TgtP^[Rb + Xs] := Col(GhostR - 1, 6);
        End;
        Continue;
      End;
      If (ZTest = 0) Or (D >= (ZB^[Zi] And ZMASK)) Then
      Begin
        TgtP^[Rb + Xs] := LutCur[C];
        If ZWrite <> 0 Then
        Begin
          ZB^[Zi] := D Or ZBits;
          If IdOn <> 0 Then IdB^[Zi] := CurId;
        End;
      End;
    End;
  End;
End;

{ silhouette grise d'attente (portrait pas encore rendu) }
Procedure RWaitPortrait(X, Y, S : LongInt);
Var K : LongInt;
Begin
  For K := 0 To S - 1 Do Rect(X, Y + K, X + S - 1, Y + K, Col(R_GLASS, 7 - (K * 3) Div S));
  Oval(X + S Div 2, Y + S - 1, (S * 44) Div 100, (S * 26) Div 100, Col(R_GLASS, 3));
  Oval(X + S Div 2, Y + (S * 44) Div 100, (S * 18) Div 100, (S * 24) Div 100, Col(R_GLASS, 3));
End;

Procedure DrawPortrait(Var Lk : TLook; X, Y, S, Md : LongInt);
Var Sx1, Sy1, Sx2, Sy2, E : LongInt;
Begin
  { le portrait est coupe a son cadre (photo d'identite) : on restreint la
    zone de dessin au carre X..X+S-1, Y..Y+S-1, puis on la rend }
  Sx1 := ClX1; Sy1 := ClY1; Sx2 := ClX2; Sy2 := ClY2;
  ClX1 := MaxI(Sx1, X); ClY1 := MaxI(Sy1, Y); ClX2 := MinI(Sx2, X + S - 1); ClY2 := MinI(Sy2, Y + S - 1);
  If (ClX1 <= ClX2) And (ClY1 <= ClY2) Then
  Begin
    E := -1;
    If (S >= 8) And (S <= RMAXW) Then E := RCacheGet(Lk, 0, S, 0, Md);
    If E >= 0 Then RBlitC(E, X, Y, True) Else RWaitPortrait(X, Y, S);
    Frame2(X, Y, X + S - 1, Y + S - 1, C_DGRAY);
  End;
  ClX1 := Sx1; ClY1 := Sy1; ClX2 := Sx2; ClY2 := Sy2;
End;

Procedure PortraitOf(P, X, Y, S : LongInt);
Var Lk : TLook;
Begin
  LookOf(P, Lk);
  DrawPortrait(Lk, X, Y, S, Mood(P));
End;

{ ---- bulles ---- }
Procedure DrawBubble(X, Y, Kd, I1, I2, Good : LongInt);
Var W, H, X1, Y1, X2, Y2, K : LongInt;
Begin
  If I2 > 0 Then W := 38 Else W := 22;
  H := 20;
  X1 := X - W Div 2; X2 := X1 + W; Y2 := Y - 8; Y1 := Y2 - H;
  If Kd = 3 Then
  Begin
    { parole : rectangle arrondi et pointe }
    RRect(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1, 6, C_OUT);
    RRect(X1, Y1, X2, Y2, 5, C_BUBBLE);
    Tri2(X - 3, Y2, X + 3, Y2, X - 1, Y - 2, C_OUT);
    Tri2(X - 2, Y2 - 1, X + 2, Y2 - 1, X - 1, Y - 4, C_BUBBLE);
  End
  Else
  Begin
    { pensee : nuage et petits ronds }
    For K := 0 To 4 Do Disc(X1 + 5 + K * (W - 10) Div 4, Y1 + 3 + (K And 1) * 2, 6, C_OUT);
    For K := 0 To 4 Do Disc(X1 + 5 + K * (W - 10) Div 4, Y2 - 3 - (K And 1) * 2, 6, C_OUT);
    RRect(X1 - 1, Y1 + 1, X2 + 1, Y2 - 1, 6, C_OUT);
    For K := 0 To 4 Do Disc(X1 + 5 + K * (W - 10) Div 4, Y1 + 3 + (K And 1) * 2, 5, C_BUBBLE);
    For K := 0 To 4 Do Disc(X1 + 5 + K * (W - 10) Div 4, Y2 - 3 - (K And 1) * 2, 5, C_BUBBLE);
    RRect(X1, Y1 + 2, X2, Y2 - 2, 5, C_BUBBLE);
    Disc(X + 1, Y - 5, 2, C_OUT); Disc(X + 1, Y - 5, 1, C_BUBBLE); Pix(X + 2, Y - 1, C_OUT);
  End;
  If I2 > 0 Then
  Begin
    DrawIcon(I1, X - 9, (Y1 + Y2) Div 2);
    DrawIcon(I2, X + 9, (Y1 + Y2) Div 2);
  End
  Else DrawIcon(I1, X, (Y1 + Y2) Div 2);
  If Good = 0 Then
  Begin
    { besoin, refus : barre rouge }
    Line(X1 + 3, Y2 - 3, X2 - 3, Y1 + 3, C_RED);
    Line(X1 + 4, Y2 - 3, X2 - 2, Y1 + 3, C_RED);
  End;
End;

{ fleche du Viveo choisi (original : fleche doree qui flotte) }
Procedure SelMark(X, Y, Tm : LongInt);
Var B : LongInt;
Begin
  B := (ISin(Tm * 24) * 3) Div 16384;
  Y := Y + B;
  Tri2(X - 7, Y - 9, X + 7, Y - 9, X, Y, C_OUT);
  Tri2(X - 5, Y - 8, X + 5, Y - 8, X, Y - 2, C_YELLOW);
  Rect(X - 3, Y - 15, X + 3, Y - 9, C_OUT);
  Rect(X - 2, Y - 14, X + 2, Y - 8, C_YELLOW);
  Pix(X - 1, Y - 13, C_WHITE);
End;

{ ---- vehicules (dans le monde, testes contre le canevas) ---- }

{ boite d'un vehicule (coordonnees du monde, q) de la rampe Rp, teinte S }
Procedure VBox(X1, Y1, Z1, X2, Y2, Z2, Rp, S : LongInt);
Begin
  TexRamp := Rp; TexCol := Col(Rp, S);
  ZBoxW(X1, Y1, Z1, X2, Y2, Z2, TX_SOLID, TX_SOLID);
End;

{ vehicules de la phase 2b : fourgon de l'huissier, camion de pompiers,
  voiture de police, taxi, autobus de ville (ligne 7) ; l'avant est en +x }
Procedure DrawVeh2b(V : LongInt);
Var X, Y, L, Wd, F, B, K : LongInt; Lt : Boolean;
Begin
  X := VX[V]; Y := STREETY + 14; Wd := 28;
  Case VKind[V] Of
    VK_FIRE, VK_CITY : L := 210;
    VK_VAN : L := 150;
  Else
    L := 124;
  End;
  F := X + L Div 2; B := X - L Div 2;
  Lt := ((VSt[V] = 1) Or (VSt[V] = 2) Or (VSt[V] = 5)) And (((VT[V] Div 5) And 1) = 0);
  ZBits := 0;
  { roues }
  VBox(B + 14, Y - Wd - 2, 0, B + 32, Y + Wd + 2, 13, R_BLACK, 2);
  VBox(F - 32, Y - Wd - 2, 0, F - 14, Y + Wd + 2, 13, R_BLACK, 2);
  If L > 180 Then VBox(B + 40, Y - Wd - 2, 0, B + 58, Y + Wd + 2, 13, R_BLACK, 2);
  Case VKind[V] Of
    VK_FIRE :
      Begin
        { camion rouge : cabine a l'avant, caisse a rangements, echelle sur le toit }
        VBox(B, Y - Wd, 8, F - 46, Y + Wd, 50, R_RED, 4);
        VBox(F - 46, Y - Wd, 8, F, Y + Wd, 58, R_RED, 5);
        VBox(F - 44, Y + Wd, 34, F - 4, Y + Wd + 1, 54, R_GLASS, 5);
        VBox(F - 44, Y - Wd - 1, 34, F - 4, Y - Wd, 54, R_GLASS, 5);
        VBox(F, Y - Wd + 4, 34, F + 1, Y + Wd - 4, 54, R_GLASS, 5);
        For K := 0 To 3 Do
        Begin
          VBox(B + 6 + K * 38, Y + Wd, 14, B + 38 + K * 38, Y + Wd + 1, 44, R_STEEL, 5);
          VBox(B + 6 + K * 38, Y - Wd - 1, 14, B + 38 + K * 38, Y - Wd, 44, R_STEEL, 5);
        End;
        VBox(B, Y + Wd, 22, F, Y + Wd + 1, 25, R_WHITE, 7);
        VBox(B, Y - Wd - 1, 22, F, Y - Wd, 25, R_WHITE, 7);
        { echelle }
        VBox(B + 4, Y - 14, 52, F - 50, Y - 10, 56, R_STEEL, 6);
        VBox(B + 4, Y + 10, 52, F - 50, Y + 14, 56, R_STEEL, 6);
        For K := 0 To 7 Do VBox(B + 10 + K * 19, Y - 12, 53, B + 13 + K * 19, Y + 12, 55, R_STEEL, 5);
        { gyrophares }
        If Lt Then VBox(F - 40, Y - 16, 58, F - 10, Y + 16, 63, R_RED, 7)
        Else VBox(F - 40, Y - 16, 58, F - 10, Y + 16, 63, R_RED, 2);
        VBox(F, Y - Wd + 4, 12, F + 4, Y + Wd - 4, 18, R_STEEL, 6);
      End;
    VK_POLICE, VK_TAXI :
      Begin
        If VKind[V] = VK_POLICE Then K := R_WHITE Else K := R_GOLD;
        VBox(B, Y - Wd, 8, F, Y + Wd, 30, K, 5);
        VBox(X - L Div 4, Y - Wd + 4, 30, X + L Div 4, Y + Wd - 4, 50, K, 6);
        VBox(X - L Div 4 + 4, Y + Wd - 4, 32, X + L Div 4 - 4, Y + Wd - 3, 48, R_GLASS, 5);
        VBox(X - L Div 4 + 4, Y - Wd + 3, 32, X + L Div 4 - 4, Y - Wd + 4, 48, R_GLASS, 5);
        VBox(X + L Div 4, Y - Wd + 6, 32, X + L Div 4 + 1, Y + Wd - 6, 48, R_GLASS, 5);
        If VKind[V] = VK_POLICE Then
        Begin
          { bande bleue et rampe de feux bleu et rouge }
          VBox(B, Y + Wd, 16, F, Y + Wd + 1, 22, R_BLUE, 3);
          VBox(B, Y - Wd - 1, 16, F, Y - Wd, 22, R_BLUE, 3);
          If Lt Then Begin VBox(X - 10, Y - 14, 50, X + 10, Y, 55, R_BLUE, 7); VBox(X - 10, Y, 50, X + 10, Y + 14, 55, R_RED, 2); End
          Else Begin VBox(X - 10, Y - 14, 50, X + 10, Y, 55, R_BLUE, 2); VBox(X - 10, Y, 50, X + 10, Y + 14, 55, R_RED, 7); End;
        End
        Else
        Begin
          { damier et enseigne lumineuse du taxi }
          For K := 0 To 5 Do VBox(B + 20 + K * 14, Y + Wd, 18, B + 27 + K * 14, Y + Wd + 1, 22, R_BLACK, 2);
          For K := 0 To 5 Do VBox(B + 20 + K * 14, Y - Wd - 1, 18, B + 27 + K * 14, Y - Wd, 22, R_BLACK, 2);
          VBox(X - 12, Y - 8, 50, X + 12, Y + 8, 57, R_WHITE, 7);
          VBox(X - 13, Y - 9, 50, X + 13, Y + 9, 51, R_BLACK, 2);
        End;
        VBox(F, Y - Wd + 4, 16, F + 1, Y - Wd + 10, 22, R_GOLD, 7);
        VBox(F, Y + Wd - 10, 16, F + 1, Y + Wd - 4, 22, R_GOLD, 7);
      End;
    VK_VAN :
      Begin
        { fourgon gris de l'huissier : cabine et grande caisse }
        VBox(B, Y - Wd, 8, F - 40, Y + Wd, 66, R_STEEL, 5);
        VBox(F - 40, Y - Wd, 8, F, Y + Wd, 30, R_STEEL, 4);
        VBox(F - 40, Y - Wd + 2, 30, F - 10, Y + Wd - 2, 52, R_STEEL, 5);
        VBox(F - 10, Y - Wd + 4, 32, F - 9, Y + Wd - 4, 50, R_GLASS, 5);
        VBox(F - 36, Y + Wd - 2, 32, F - 14, Y + Wd - 1, 50, R_GLASS, 5);
        VBox(F - 36, Y - Wd + 1, 32, F - 14, Y - Wd + 2, 50, R_GLASS, 5);
        VBox(B + 8, Y + Wd, 36, F - 48, Y + Wd + 1, 44, R_BLUE, 3);
        VBox(B + 8, Y - Wd - 1, 36, F - 48, Y - Wd, 44, R_BLUE, 3);
        VBox(F, Y - Wd + 4, 16, F + 1, Y - Wd + 10, 22, R_GOLD, 7);
        VBox(F, Y + Wd - 10, 16, F + 1, Y + Wd - 4, 22, R_GOLD, 7);
      End;
  Else
    Begin
      { autobus de ville : blanc, bande bleue, longues vitres, girouette a l'avant }
      VBox(B, Y - Wd, 8, F, Y + Wd, 70, R_WHITE, 5);
      VBox(B, Y + Wd, 14, F, Y + Wd + 1, 24, R_BLUE, 4);
      VBox(B, Y - Wd - 1, 14, F, Y - Wd, 24, R_BLUE, 4);
      For K := 0 To 6 Do
      Begin
        VBox(B + 8 + K * 28, Y + Wd, 34, B + 32 + K * 28, Y + Wd + 1, 62, R_GLASS, 5);
        VBox(B + 8 + K * 28, Y - Wd - 1, 34, B + 32 + K * 28, Y - Wd, 62, R_GLASS, 5);
      End;
      VBox(F, Y - Wd + 3, 28, F + 1, Y + Wd - 3, 62, R_GLASS, 5);
      VBox(F, Y - Wd + 3, 63, F + 2, Y + Wd - 3, 69, R_BLACK, 2);
      VBox(F - 2, Y - Wd + 6, 64, F + 3, Y - Wd + 26, 68, R_GOLD, 7);
      { portes (s'ouvrent a l'arret) }
      If (VSt[V] = 2) Or (VSt[V] = 5) Then VBox(F - 40, Y + Wd, 10, F - 22, Y + Wd + 2, 62, R_BLACK, 3)
      Else VBox(F - 40, Y + Wd, 10, F - 22, Y + Wd + 2, 62, R_GLASS, 4);
      VBox(F, Y - Wd + 4, 14, F + 1, Y - Wd + 10, 20, R_GOLD, 7);
      VBox(F, Y + Wd - 10, 14, F + 1, Y + Wd - 4, 20, R_GOLD, 7);
    End;
  End;
End;

Procedure DrawVehicle(V : LongInt);
Var X, Y, L, Wd, Cr, Hb : LongInt;
Begin
  If VKind[V] >= VK_VAN Then Begin DrawVeh2b(V); Exit; End;
  X := VX[V]; Y := STREETY + 14;
  If VKind[V] = VK_BUS Then Begin L := 200; Cr := R_GOLD; Hb := 64; End
  Else If VKind[V] = VK_PIZZA Then Begin L := 80; Cr := R_RED; Hb := 30; End
  Else
  Begin
    L := 120; Hb := 30;
    Case VCol[V] Of
      0 : Cr := R_RED; 1 : Cr := R_BLUE; 2 : Cr := R_GREEN; 3 : Cr := R_WHITE; 4 : Cr := R_STEEL;
    Else Cr := R_PURPLE;
    End;
  End;
  Wd := 28;
  ZBits := 0;
  TexRamp := R_BLACK; TexCol := Col(R_BLACK, 2);
  ZBoxW(X - L Div 2 + 14, Y - Wd - 2, 0, X - L Div 2 + 30, Y + Wd + 2, 12, TX_SOLID, TX_SOLID);
  ZBoxW(X + L Div 2 - 30, Y - Wd - 2, 0, X + L Div 2 - 14, Y + Wd + 2, 12, TX_SOLID, TX_SOLID);
  TexRamp := Cr; TexCol := Col(Cr, 5);
  If VKind[V] = VK_BUS Then TexCol := Col(R_GOLD, 4);
  If VKind[V] = VK_BUS Then ZBoxW(X - L Div 2, Y - Wd, 8, X + L Div 2 - 36, Y + Wd, Hb, TX_SOLID, TX_SOLID)
  Else ZBoxW(X - L Div 2, Y - Wd, 8, X + L Div 2, Y + Wd, Hb, TX_SOLID, TX_SOLID);
  If VKind[V] = VK_BUS Then
  Begin
    { autobus scolaire jaune : la caisse s'arrete devant le capot ; le
      capot (plus bas) porte la calandre chromee ; bandes noires sur les
      flancs ; gyrophares rouges aux quatre coins du toit (ils clignotent
      a l'arret) ; retroviseurs sur des bras de chaque cote du capot }
    TexRamp := R_GOLD; TexCol := Col(R_GOLD, 4);
    ZBoxW(X + L Div 2 - 36, Y - Wd + 2, 8, X + L Div 2, Y + Wd - 2, 34, TX_SOLID, TX_SOLID);
    { calandre chromee et pare-chocs }
    TexRamp := R_STEEL; TexCol := Col(R_STEEL, 7);
    ZBoxW(X + L Div 2, Y - Wd + 6, 14, X + L Div 2 + 2, Y + Wd - 6, 32, TX_SOLID, TX_SOLID);
    TexRamp := R_STEEL; TexCol := Col(R_STEEL, 4);
    For Hb := 0 To 3 Do
      ZBoxW(X + L Div 2 + 2, Y - Wd + 8, 16 + Hb * 4, X + L Div 2 + 3, Y + Wd - 8, 17 + Hb * 4, TX_SOLID, TX_SOLID);
    TexRamp := R_BLACK; TexCol := Col(R_BLACK, 2);
    ZBoxW(X + L Div 2 + 2, Y - Wd - 1, 6, X + L Div 2 + 6, Y + Wd + 1, 12, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2 - 4, Y - Wd - 1, 6, X - L Div 2, Y + Wd + 1, 12, TX_SOLID, TX_SOLID);
    { phares }
    TexRamp := R_WHITE; TexCol := Col(R_WHITE, 7);
    ZBoxW(X + L Div 2 + 1, Y - Wd + 3, 24, X + L Div 2 + 3, Y - Wd + 8, 29, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 2 + 1, Y + Wd - 8, 24, X + L Div 2 + 3, Y + Wd - 3, 29, TX_SOLID, TX_SOLID);
    { pare-brise et fenetres des deux cotes }
    TexRamp := R_GLASS; TexCol := Col(R_GLASS, 5);
    ZBoxW(X + L Div 2 - 37, Y - Wd + 3, 38, X + L Div 2 - 36, Y + Wd - 3, 60, TX_SOLID, TX_SOLID);
    For Hb := 0 To 5 Do
    Begin
      ZBoxW(X - L Div 2 + 10 + Hb * 25, Y + Wd, 38, X - L Div 2 + 30 + Hb * 25, Y + Wd + 1, 56, TX_SOLID, TX_SOLID);
      ZBoxW(X - L Div 2 + 10 + Hb * 25, Y - Wd - 1, 38, X - L Div 2 + 30 + Hb * 25, Y - Wd, 56, TX_SOLID, TX_SOLID);
    End;
    { bandes noires }
    TexRamp := R_BLACK; TexCol := Col(R_BLACK, 2);
    ZBoxW(X - L Div 2, Y + Wd, 26, X + L Div 2 - 36, Y + Wd + 1, 29, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2, Y + Wd, 32, X + L Div 2 - 36, Y + Wd + 1, 34, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2, Y - Wd - 1, 26, X + L Div 2 - 36, Y - Wd, 29, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2, Y - Wd - 1, 32, X + L Div 2 - 36, Y - Wd, 34, TX_SOLID, TX_SOLID);
    { gyrophares rouges }
    If ((VSt[V] = 2) Or (VSt[V] = 5)) And (((VT[V] Div 6) And 1) = 0) Then Begin TexRamp := R_RED; TexCol := Col(R_RED, 5); End
    Else Begin TexRamp := R_RED; TexCol := Col(R_RED, 2); End;
    ZBoxW(X + L Div 2 - 46, Y - Wd + 2, 64, X + L Div 2 - 38, Y - Wd + 8, 69, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 2 - 46, Y + Wd - 8, 64, X + L Div 2 - 38, Y + Wd - 2, 69, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2 + 2, Y - Wd + 2, 64, X - L Div 2 + 10, Y - Wd + 8, 69, TX_SOLID, TX_SOLID);
    ZBoxW(X - L Div 2 + 2, Y + Wd - 8, 64, X - L Div 2 + 10, Y + Wd - 2, 69, TX_SOLID, TX_SOLID);
    { retroviseurs }
    TexRamp := R_BLACK; TexCol := Col(R_BLACK, 3);
    ZBoxW(X + L Div 2 - 30, Y + Wd, 46, X + L Div 2 - 28, Y + Wd + 10, 48, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 2 - 30, Y + Wd + 8, 38, X + L Div 2 - 26, Y + Wd + 12, 52, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 2 - 30, Y - Wd - 10, 46, X + L Div 2 - 28, Y - Wd, 48, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 2 - 30, Y - Wd - 12, 38, X + L Div 2 - 26, Y - Wd - 8, 52, TX_SOLID, TX_SOLID);
  End
  Else
  Begin
    TexRamp := Cr; TexCol := Col(Cr, 6);
    ZBoxW(X - L Div 4, Y - Wd + 4, Hb, X + L Div 4, Y + Wd - 4, Hb + 22, TX_SOLID, TX_SOLID);
    TexRamp := R_GLASS; TexCol := Col(R_GLASS, 5);
    ZBoxW(X - L Div 4 + 4, Y + Wd - 4, Hb + 2, X + L Div 4 - 4, Y + Wd - 3, Hb + 20, TX_SOLID, TX_SOLID);
    ZBoxW(X + L Div 4, Y - Wd + 6, Hb + 2, X + L Div 4 + 1, Y + Wd - 6, Hb + 20, TX_SOLID, TX_SOLID);
  End;
  TexRamp := R_GOLD; TexCol := Col(R_GOLD, 7);
  ZBoxW(X + L Div 2, Y - Wd + 4, 16, X + L Div 2 + 1, Y - Wd + 10, 22, TX_SOLID, TX_SOLID);
  ZBoxW(X + L Div 2, Y + Wd - 10, 16, X + L Div 2 + 1, Y + Wd - 4, 22, TX_SOLID, TX_SOLID);
End;

{ ==================================================================== }
{ Partie 17 : l'interface du mode Vie                                   }
{ ==================================================================== }
{ En haut : la maison (vue isometrique), la file d'actions du Viveo
  choisi (en haut a gauche ; un clic sur une icone annule l'action), les
  avis (en haut a droite), les bulles et les textes flottants. En bas,
  le panneau gris a l'OS/2 : boutons des modes, portrait et humeur du
  Viveo choisi, portraits de la famille, carnet a onglets (Besoins,
  Personnalite, Competences, Relations, Carriere), horloge "Lundi -
  07:30", vitesse de simulation, Vivors de la famille. Un clic sur un
  objet ou un Viveo ouvre la liste de ses interactions (une liste a
  l'OS/2, a la place du menu circulaire des jeux du genre). }

Const
  MD_TITLE = 0; MD_QUARTIER = 1; MD_VIE = 2; MD_ACHAT = 3; MD_CONSTR = 4; MD_CREATE = 5;
  DK_NONE = 0; DK_MENU = 1; DK_TEXT = 2; DK_FINANCE = 3; DK_PENSEES = 4; DK_JOBS = 5; DK_BUDGET = 6; DK_LOT = 7;
  DK_SOUV = 8; DK_TREE = 9; DK_ASK = 10; DK_SAVEAS = 11; DK_FICHE = 12; DK_PHOTO = 13;
  DK_HERED = 14; DK_BULL = 15; DK_CHANCE = 16;
  TB_BESOINS = 0; TB_PERSO = 1; TB_COMP = 2; TB_REL = 3; TB_CARR = 4; TB_ASPIR = 5; NTAB = 6;
  TabName : Array[0..NTAB - 1] Of String[14] = ('Besoins', 'Caract.', 'Comp.', 'Relat.', 'Carri'#138're', 'Aspiration');
  { boutons }
  BT_MODEVIE = 1; BT_MODEACH = 2; BT_MODECON = 3; BT_MODEQUA = 4; BT_SPEED0 = 10; BT_TAB0 = 20; BT_FAM0 = 30;
  BT_QUEUE0 = 50; BT_MENU0 = 60; BT_OK = 100; BT_CANCEL = 101; BT_YES = 102; BT_NO = 103; BT_CLOSE = 104;
  BT_JOB0 = 110; BT_RELUP = 120; BT_RELDN = 121; BT_FICHE = 122; BT_PENS = 123; BT_PLAY = 130; BT_MOVE = 131;
  BT_NEWFAM = 132; BT_VISIT = 133; BT_LOT0 = 140; BT_FAMQ0 = 150; BT_CAT0 = 170; BT_ITEM0 = 200; BT_TOOL0 = 260; BT_PAPER0 = 280;
  BT_ROT = 300; BT_SELL = 301; BT_PREV = 302; BT_NEXT = 303; BT_TITLE0 = 310; BT_CR0 = 320; BT_BUDOK = 400;
  BT_CH0 = 470; BT_CH1 = 471; BT_TREE0 = 480;
  BT_TXTUP = 401; BT_TXTDN = 402; BT_ROOM0 = 410; BT_PLAN = 420; BT_AUTO0 = 430; BT_QFIN = 460;
  MAXBT = 320;

Var
  Scr : PBA;
  ScrW, ScrH, Mode, DlgK, Tab, Frames, Blink, MouseX, MouseY, MouseDn : LongInt;
  BtN : LongInt;
  BtX1, BtY1, BtX2, BtY2, BtId : Array[0..MAXBT - 1] Of LongInt;
  { menu des interactions }
  MenuN, MenuSel, MenuX, MenuY, MenuObj, MenuTgt, MenuTileX, MenuTileY : LongInt;
  MenuK : Array[0..15] Of LongInt;
  TripPick : LongInt;                     { destination choisie (sortie en ville) }
  MenuTitle : String[40];
  { boite de texte }
  TxtTitle : String[40];
  TxtN, TxtTop : LongInt;
  TxtL : Array[0..79] Of String[70];
  AskText : String[120];
  AskAct : LongInt;
  RelTop : LongInt;
  { boites des acteurs a l'ecran (choix a la souris) }
  AX1, AY1, AX2, AY2 : Array[0..MAXACT - 1] Of LongInt;
  HoverTX, HoverTY : LongInt;
  JobOfs : Array[0..2] Of LongInt;
  FicheP : LongInt;

Procedure BtAdd(X1, Y1, X2, Y2, Id : LongInt);
Begin
  If BtN >= MAXBT Then Exit;
  BtX1[BtN] := X1; BtY1[BtN] := Y1; BtX2[BtN] := X2; BtY2[BtN] := Y2; BtId[BtN] := Id;
  Inc(BtN);
End;

Function BtHit(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  BtHit := -1;
  For K := BtN - 1 DownTo 0 Do
    If (X >= BtX1[K]) And (X <= BtX2[K]) And (Y >= BtY1[K]) And (Y <= BtY2[K]) Then
    Begin
      BtHit := BtId[K];
      Exit;
    End;
End;

{ bouton a l'OS/2 enregistre dans la table }
Procedure PBtn(X1, Y1, X2, Y2 : LongInt; S : String; Id : LongInt; On : Boolean);
Begin
  PushButton(X1, Y1, X2, Y2, S, On, False);
  If On Then BtAdd(X1, Y1, X2, Y2, Id);
End;

{ petit bouton a icone (enfonce si Down) }
Procedure IconBtn(X1, Y1, X2, Y2, Ic : LongInt; Down : Boolean; Id : LongInt);
Begin
  ButtonFace(X1, Y1, X2, Y2, Down);
  If Down Then DrawIcon(Ic, (X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 + 1) Else DrawIcon(Ic, (X1 + X2) Div 2, (Y1 + Y2) Div 2);
  BtAdd(X1, Y1, X2, Y2, Id);
End;

{ jauge a dix segments arrondis (competences, personnalite) }
Procedure Segs10(X, Y, V, Rp : LongInt);
Var K, X1 : LongInt;
Begin
  For K := 0 To 9 Do
  Begin
    X1 := X + K * 11;
    If K < V Then
    Begin
      RRect(X1, Y, X1 + 9, Y + 7, 2, Col(Rp, 3));
      RRect(X1 + 1, Y + 1, X1 + 8, Y + 6, 2, Col(Rp, 5));
      Rect(X1 + 2, Y + 1, X1 + 7, Y + 2, Col(Rp, 7));
    End
    Else
    Begin
      RRect(X1, Y, X1 + 9, Y + 7, 2, C_DGRAY);
      RRect(X1 + 1, Y + 1, X1 + 8, Y + 6, 2, C_LGRAY);
      Rect(X1 + 2, Y + 5, X1 + 7, Y + 5, C_GRAY);
    End;
  End;
End;

{ ---- la vue de la maison ---- }

{ un Viveo dans la maison, dessine par le meme moteur que les portraits
  (sprite garde en cache, calcule par morceaux) ; False : pas encore pret
  ou pose non prevue, l'appelant dessine l'ancien bonhomme }
Function DrawSprite(Var Lk : TLook; X, Y, D, Dir, An, Tm, Hold, Md : LongInt) : Boolean;
Var Ps, Fr, Vd, Ht, E, Hy, Lx, Rx, Dx, Dy : LongInt;
Begin
  DrawSprite := False;
  If (RBf = Nil) Or (SpPool = Nil) Then Exit;
  Fr := 0;
  Case An Of
    AN_WALK : Begin Ps := PS_WALK; Fr := ((Tm * 40) Shr 8) And 3; End;
    AN_SIT, AN_WATCH, AN_TOILET, AN_CHESS : Ps := PS_SIT;
    AN_EAT, AN_TYPE, AN_PIANO : Ps := PS_SITF;
    AN_JOY, AN_DANCE, AN_LAUGH : If (Tm Div 8) And 1 = 0 Then Ps := PS_UP Else Ps := PS_STAND;
    AN_WAVE : Ps := PS_WAVE;
    AN_COOK, AN_CLEAN, AN_WASH, AN_REPAIR, AN_PAINT, AN_FRIDGE, AN_EATST, AN_READ, AN_GIFT, AN_MIRROR, AN_LIFT : Ps := PS_ARMSF;
    AN_STAND, AN_TALK, AN_PHONE, AN_ANGRY, AN_SAD, AN_KISS, AN_TELESC : Ps := PS_STAND;
    AN_LIE : Ps := PS_LIE;
  Else
    Exit;
  End;
  If (Hold <> 0) And (Ps <> PS_LIE) Then Ps := PS_ARMSF;
  Vd := ViewDir(Dir);
  Ht := (Sc * 5 * 34) Div 1024;
  If (Ht < 20) Or (Ht > 88) Then Exit;
  { le bebe au berceau est dessine un peu plus grand, pour qu'on le voie }
  If (Lk.Stage = AG_BEBE) And (Ps = PS_LIE) Then Ht := (Ht * 3) Div 2;
  E := RCacheGet(Lk, 2, Ht, Vd, Ps * 4 + Fr);
  If E < 0 Then Exit;
  RBlitZ(E, X, Y, D);
  { objets tenus devant soi }
  If Hold <> 0 Then
  Begin
    PU := (Sc * 5 * 64 * AgeScale[Lk.Stage]) Div (1024 * 100);
    If PU < 20 Then PU := 20;
    DirScr(Dir, Dx, Dy);
    Hy := Y - (Ht * AgeScale[Lk.Stage] * 52) Div 10000 + (Dy * PP(3)) Div 64;
    Lx := X + (Dx * PP(3)) Div 64 - PP(2); Rx := Lx + PP(4);
    Case Hold Of
      HO_PLATE, HO_DIRTY : ZOval((Lx + Rx) Div 2, Hy, PP(3), PP(1), D + 6, Col(R_WHITE, 7));
      HO_PIZZA : ZTri(Rx, Hy, Rx + PP(3), Hy - PP(2), Rx + PP(2), Hy + PP(1), D + 6, Col(R_GOLD, 6));
      HO_GIFT : Begin ZOval((Lx + Rx) Div 2, Hy, PP(2), PP(2), D + 6, Col(R_PURPLE, 5)); ZPixel((Lx + Rx) Div 2, Hy - PP(2), D + 7, Col(R_GOLD, 7)); End;
    End;
  End;
  DrawSprite := True;
End;

{ rampe de couleur du fantome (cause du deces) ; hors de DrawActors, dont
  la variable locale Px masquerait le tableau global PX }
Function DeathRampOf(P : LongInt) : LongInt;
Begin
  DeathRampOf := R_WHITE;
  If (P >= 0) And (P < MAXP) Then DeathRampOf := DeathRamp[Clamp(PX[P].Cause, 0, 8)];
End;

Procedure DrawActors;
Var Ord : Array[0..MAXACT - 1] Of LongInt;
    Dp : Array[0..MAXACT - 1] Of LongInt;
    N, K, J, T, A, Px, Py, Lk0, Md : LongInt; Lk : TLook;
Begin
  N := 0;
  For A := 0 To MAXACT - 1 Do
  Begin
    AX1[A] := -1; AX2[A] := -2;
    If (Act[A].Used = 0) Or (Act[A].Visible = 0) Or (Act[A].Away <> 0) Then Continue;
    If (ALv[A] = 1) And (ViewLv = 0) Then Continue;
    ProjW(Act[A].X, Act[A].Y, Act[A].Z);
    Ord[N] := A; Dp[N] := PD + ALv[A] * UPB; Inc(N);
  End;
  For K := 1 To N - 1 Do
    For J := K DownTo 1 Do
      If Dp[J] < Dp[J - 1] Then
      Begin
        T := Dp[J]; Dp[J] := Dp[J - 1]; Dp[J - 1] := T;
        T := Ord[J]; Ord[J] := Ord[J - 1]; Ord[J - 1] := T;
      End;
  For K := 0 To N - 1 Do
  Begin
    A := Ord[K];
    ZLift := ALv[A] * FLOORQ; ZBias := ALv[A] * UPB;
    If Act[A].Z = 0 Then GroundShadow(Act[A].X, Act[A].Y, 5);
    ProjW(Act[A].X, Act[A].Y, Act[A].Z);
    ZLift := 0;
    Px := PSx; Py := PSy;
    If Act[A].P >= 0 Then
    Begin
      LookOf(Act[A].P, Lk);
      Md := Mood(Act[A].P);
      { uniforme de travail : en partant (file : travail) et au retour }
      If (Act[A].Kind = AK_FAM) And (Per[Act[A].P].Stage >= AG_ADULTE) And
         (((Act[A].NQ > 0) And (Act[A].QK[0] = IX_WORK)) Or (UniTm[A] > 0)) Then
        Lk.Uni := UniOf(Per[Act[A].P].Career);
      If Act[A].Kind = AK_SOCW Then Lk.Uni := UN_SUIT;
      { fantome : silhouette du defunt, translucide, de la couleur de sa mort }
      If Act[A].Kind = AK_GHOST Then
      Begin
        GhostR := DeathRampOf(Act[A].P) + 1;
        Md := 30;
      End;
    End
    Else
    Begin
      FillChar(Lk, SizeOf(Lk), 0);
      Lk.Stage := AG_ADULTE; Lk.Skin := A Mod 4; Lk.Hair := 1; Lk.HairS := 0; Lk.Acc := AC_CAP;
      If Act[A].Kind = AK_MAIL Then Lk.Uni := R_BLUE Else Lk.Uni := R_RED;
      Lk.Top := 1; Md := 60;
      { personnages de service (phase 2b) }
      Lk.Sex := 1; Lk.Face := A Mod 3; Lk.Eyes := A Mod 4;
      Case Act[A].Kind Of
        AK_MAID : Begin Lk.Sex := 0; Lk.HairS := 1; Lk.Hair := 2; Lk.Uni := UN_MAID; Lk.Acc := AC_NONE; End;
        AK_GARDEN : Begin Lk.Uni := UN_GARDEN; Lk.Hair := 3; Lk.Acc := AC_CAP; End;
        AK_REPAIR : Begin Lk.Uni := UN_REPAIR; Lk.Hair := 0; Lk.Acc := AC_CAP; End;
        AK_NANNY : Begin Lk.Sex := 0; Lk.HairS := 1; Lk.Hair := 4; Lk.Uni := R_PINK; Lk.Acc := AC_GLASS; Lk.Stage := AG_AINE; End;
        AK_FIREM : Begin Lk.Uni := UN_FIRE; Lk.Acc := AC_HAT; End;
        AK_POLICE : Begin Lk.Uni := UN_POLICE; Lk.Acc := AC_HAT; Lk.Sex := A And 1; Lk.HairS := Lk.Sex Xor 1; End;
        AK_BURGLAR : Begin Lk.Uni := UN_DARK; Lk.Acc := AC_CAP; Lk.Hair := 0; Md := 40; End;
        AK_BAILIFF : Begin Lk.Uni := UN_BAILIFF; Lk.Acc := AC_GLASS; Lk.Hair := 4; End;
        AK_REAPER : Begin Lk.Uni := UN_ROBE; Lk.Acc := AC_NONE; Lk.Skin := 0; Lk.Hair := 0; Md := 50; End;
      End;
    End;
    If Not DrawSprite(Lk, Px, Py, PD + 8 + ZBias, Act[A].Dir, Act[A].Anim, Act[A].AnimT, Act[A].Hold, Md) Then
      If GhostR = 0 Then DrawBody(Lk, Px, Py, PD + 8 + ZBias, Act[A].Dir, Act[A].Anim, Act[A].AnimT, Act[A].Hold, Md);
    GhostR := 0;
    ZBias := 0;
    AX1[A] := Px - 12 - TOffX; AX2[A] := Px + 12 - TOffX;
    AY1[A] := Py - (Sc * 5 * 34) Div 1024 - TOffY; AY2[A] := Py + 3 - TOffY;
  End;
End;

{ ---- effets de la phase 2b, par-dessus la scene : flammes et fumee,
  soucoupe et faisceau, chute du satellite, faux de la Faucheuse,
  girouette de l'autobus de la ligne 7 ---- }
Procedure DrawFx2b;
Var O, K, X, Y, Px, Py, U, H, W, T, Tt, Sz, Gy, A, C, V : LongInt;
Begin
  U := MaxI(8, (Sc * 5 * 34) Div 1024);        { hauteur d'un adulte (points) }
  { flammes et fumee (feux du rez-de-chaussee) }
  If (CurLot >= 0) And (ViewLv = 0) Then
    For O := 0 To Lot[CurLot].NObj - 1 Do
    Begin
      If Lot[CurLot].Obj[O].T <> OB_FIRE Then Continue;
      ProjW(Lot[CurLot].Obj[O].X * QT + QT Div 2, Lot[CurLot].Obj[O].Y * QT + QT Div 2, 0);
      Px := PSx - ViewX; Py := PSy - ViewY;
      { fumee qui monte }
      For K := 0 To 4 Do
      Begin
        T := (Frames * 2 + K * 23 + O * 7) Mod 110;
        Y := Py - U Div 2 - T * U Div 60;
        X := Px + ((ISin((T * 9 + K * 200) And 1023) * U) Div (16384 * 5));
        H := U Div 6 + T * U Div 400;
        OvalT(X, Y, H, (H * 3) Div 4, DarkT);
        If T < 60 Then OvalT(X, Y, H, (H * 3) Div 4, DarkT);
      End;
      { langues de feu }
      For K := 0 To 6 Do
      Begin
        X := Px + ((K * 37 + O * 11) Mod 9 - 4) * U Div 14;
        H := U Div 3 + ((ISin((Frames * 40 + K * 150) And 1023) + 16384) * U) Div (16384 * 5);
        If (K Mod 3) = 0 Then H := (H * 3) Div 4;
        W := MaxI(2, U Div 9);
        Tri2(X - W, Py + 2, X + W, Py + 2, X + (ISin((Frames * 25 + K * 90) And 1023) * W) Div 32768, Py - H, C_RED);
        Tri2(X - (W * 2) Div 3, Py + 1, X + (W * 2) Div 3, Py + 1, X, Py - (H * 3) Div 4, C_ORANGE);
        Tri2(X - W Div 3, Py, X + W Div 3, Py, X, Py - H Div 3, C_YELLOW);
      End;
    End;
  { soucoupe volante et faisceau }
  A := Ev.AlienA;
  If (A >= 0) And (A < MAXACT) And (Act[A].Used <> 0) And (ViewLv = 0) Then
  Begin
    T := Ev.AlienT;
    If T >= 1000 Then Tt := T - 1000 Else Tt := T;
    If Tt < 40 Then Sz := 1100 - Tt * 17
    Else If Tt > 250 Then Sz := 420 + (Tt - 250) * 18
    Else Sz := 420;
    ProjW(Act[A].X, Act[A].Y, 0); Gy := PSy - ViewY;
    ProjW(Act[A].X, Act[A].Y, Sz);
    Px := PSx - ViewX; Py := PSy - ViewY;
    If (Tt >= 40) And (Tt <= 250) Then
      For Y := Py + U Div 6 To Gy + U Div 8 Do
      Begin
        W := U Div 8 + ((Y - Py) * U) Div MaxI(1, (Gy - Py) * 2);
        RectT(Px - W, Y, Px + W, Y, LightT);
        If ((Y + Frames) Mod 6) < 3 Then RectT(Px - W Div 2, Y, Px + W Div 2, Y, LightT);
      End;
    W := (U * 4) Div 5;
    Oval(Px, Py, W + 1, W Div 4 + 1, C_BLACK);
    Oval(Px, Py, W, W Div 4, Col(R_STEEL, 4));
    Oval(Px, Py - 1, W - 2, W Div 6, Col(R_STEEL, 6));
    Oval(Px, Py - W Div 5, W Div 3, W Div 4, Col(R_CYAN, 5));
    Oval(Px - W Div 10, Py - W Div 4, W Div 8, W Div 10, Col(R_CYAN, 7));
    For K := 0 To 5 Do
    Begin
      If ((Frames Div 4 + K) And 1) = 0 Then C := C_YELLOW Else C := C_RED;
      Disc(Px - W + 4 + K * (2 * W - 8) Div 5, Py + 1, MaxI(1, U Div 20), C);
    End;
  End;
  { chute du satellite : boule de feu et trainee, puis poussiere }
  If (Ev.SatT > 0) And (ViewLv = 0) Then
  Begin
    T := Ev.SatT;
    If T < 90 Then
    Begin
      Sz := (90 - T) * 14;
      ProjW(Ev.SatX, Ev.SatY, Sz);
      Px := PSx - ViewX; Py := PSy - ViewY;
      For K := 1 To 8 Do
      Begin
        If K < 4 Then C := C_YELLOW Else If K < 7 Then C := C_ORANGE Else C := C_DGRAY;
        Disc(Px - K * U Div 5, Py - K * U Div 4, MaxI(1, U Div 7 - K Div 2), C);
      End;
      Disc(Px, Py, MaxI(2, U Div 6), C_WHITE);
      { ombre au sol qui grandit }
      ProjW(Ev.SatX, Ev.SatY, 0);
      OvalT(PSx - ViewX, PSy - ViewY, U Div 4 + T * U Div 200, U Div 8 + T * U Div 400, DarkT);
    End
    Else
    Begin
      ProjW(Ev.SatX, Ev.SatY, 0);
      Px := PSx - ViewX; Py := PSy - ViewY;
      For K := 0 To 5 Do
      Begin
        H := U Div 5 + (T - 90) * U Div 50;
        OvalT(Px + ((K * 47) Mod 11 - 5) * H Div 5, Py - (T - 90) * U Div 70 - K * U Div 12, H, (H * 2) Div 3, DarkT);
      End;
    End;
  End;
  { faux de la Faucheuse (manche de bois, lame d'acier) }
  For A := 0 To MAXACT - 1 Do
  Begin
    If (Act[A].Used = 0) Or (Act[A].Kind <> AK_REAPER) Or (Act[A].Visible = 0) Then Continue;
    If (ALv[A] = 1) And (ViewLv = 0) Then Continue;
    ZLift := ALv[A] * FLOORQ;
    ProjW(Act[A].X, Act[A].Y, Act[A].Z);
    ZLift := 0;
    Px := PSx - ViewX + U Div 4; Py := PSy - ViewY;
    Line(Px, Py, Px + U Div 10, Py - U - U Div 5, Col(R_WOODD, 3));
    Line(Px + 1, Py, Px + 1 + U Div 10, Py - U - U Div 5, Col(R_WOODD, 4));
    X := Px + U Div 10; Y := Py - U - U Div 5;
    For K := 0 To U Div 2 Do
      Pix(X - K, Y + (K * K) Div MaxI(1, U), Col(R_STEEL, 6 - (K * 3) Div MaxI(1, U)));
    For K := 0 To U Div 2 Do
      Pix(X - K, Y + 1 + (K * K) Div MaxI(1, U), Col(R_STEEL, 4));
  End;
  { girouette de l'autobus de ville : ligne 7 Centre-ville }
  For V := 0 To NVEH - 1 Do
  Begin
    If (VSt[V] = 0) Or (VKind[V] <> VK_CITY) Then Continue;
    ProjW(VX[V] + 104, STREETY + 14, 76);
    Px := PSx - ViewX; Py := PSy - ViewY;
    Rect(Px - 4, Py - 18, Px + 104, Py - 5, C_BLACK);
    Text8(Px, Py - 16, '7 Centre-ville', C_GOLD);
  End;
End;

{ bulles, fleche du Viveo choisi, textes flottants (au-dessus de tout) }
Procedure DrawOverheads;
Var A, Px, Py, Hd, Y, K, T, X, C : LongInt;
Begin
  DrawFx2b;
  For A := 0 To MAXACT - 1 Do
  Begin
    If (Act[A].Used = 0) Or (Act[A].Visible = 0) Or (Act[A].Away <> 0) Then Continue;
    If (ALv[A] = 1) And (ViewLv = 0) Then Continue;
    ZLift := ALv[A] * FLOORQ;
    ProjW(Act[A].X, Act[A].Y, Act[A].Z);
    ZLift := 0;
    Px := PSx - ViewX; Py := PSy - ViewY;
    Hd := Py - (Sc * 5 * 34) Div 1024;
    If (Act[A].P >= 0) And (Per[Act[A].P].Stage <= AG_ENFANT) Then Hd := Py - (Sc * 5 * 24) Div 1024;
    If Act[A].Anim = AN_LIE Then Hd := Py - 14;
    If (A = SelA) And (Act[A].Kind = AK_FAM) Then SelMark(Px, Hd - 2, Frames);
    If Act[A].BubT > 0 Then
    Begin
      Y := Hd - 2;
      If A = SelA Then Y := Y - 16;
      DrawBubble(Px, Y, Act[A].Bub, Act[A].BubI1, Act[A].BubI2, Act[A].BubGood);
    End;
    If Act[A].FlT > 0 Then
    Begin
      Y := Hd - 30 - (60 - Act[A].FlT) Div 2;
      Text8Out(Px - Length(Act[A].FlTxt) * 7 Div 2, Y, Act[A].FlTxt, Act[A].FlC, C_BLACK);
    End;
    { essayer d'avoir un bebe : nuage rose et coeurs au-dessus du lit }
    If (Act[A].Anim = AN_LIE) And (Act[A].NQ > 0) And (Act[A].QK[0] = IX_TRYBABY) And
       ((Act[A].Partner < 0) Or (Act[A].Partner > A)) Then
    Begin
      Y := Py - 22;
      For K := 0 To 6 Do
        Disc(Px - 24 + K * 8, Y + ((K * 5) Mod 3) * 3 - 3 + (ISin((Frames * 12 + K * 140) And 1023) * 2) Div 16384, 9, C_OUT);
      For K := 0 To 6 Do
        Disc(Px - 24 + K * 8, Y + ((K * 5) Mod 3) * 3 - 3 + (ISin((Frames * 12 + K * 140) And 1023) * 2) Div 16384, 8, Col(R_PINK, 6));
      For K := 0 To 3 Do
        DrawIcon(IC_HEART, Px - 18 + K * 12, Y - 6 - ((Frames Div 3 + K * 7) Mod 18));
    End;
    { anniversaire : etincelles qui tournent et montent autour du Viveo }
    If AgeFx[A] > 0 Then
      For K := 0 To 9 Do
      Begin
        T := (Frames * 18 + K * 102) And 1023;
        Y := Py - 4 - ((80 - AgeFx[A]) * 3 + K * 7) Mod 60;
        X := Px + (ICos(T) * 14) Div 16384;
        If (K And 1) = 0 Then C := C_YELLOW Else C := C_WHITE;
        Pix(X, Y, C); Pix(X - 1, Y, C); Pix(X + 1, Y, C); Pix(X, Y - 1, C); Pix(X, Y + 1, C);
      End;
  End;
  { fondu au noir (naissance, deces) }
  If FadeT > 0 Then
  Begin
    RectT(0, 0, VW - 1, VH - 1, DarkT);
    If FadeT > 15 Then RectT(0, 0, VW - 1, VH - 1, DarkT);
    If FadeT > 30 Then RectT(0, 0, VW - 1, VH - 1, DarkT);
  End;
End;

{ avis (en haut a droite de la vue) }
Procedure DrawNotes;
Var K, Y, W, N, X : LongInt;
Begin
  Y := 4; N := 0;
  For K := NNote - 1 DownTo 0 Do
  Begin
    If (NoteT[K] <= 0) Or (N >= 3) Then Continue;
    W := MinI(VW - 60, Length(Notes[K]) * 7 + 10);
    X := VW - W - 4;
    Rect(X, Y, X + W, Y + 13, C_NOTE);
    Frame2(X, Y, X + W, Y + 13, C_DGRAY);
    Rect(X + 1, Y + 1, X + 3, Y + 12, NoteC[K]);
    Text8(X + 6, Y + 3, Fit(Notes[K], (W - 10) Div 7), C_TEXT);
    Y := Y + 16; Inc(N);
  End;
End;

{ file d'actions du Viveo choisi }
Procedure DrawQueue;
Var K, X, S : LongInt;
Begin
  If (SelA < 0) Or (Act[SelA].Used = 0) Then Exit;
  X := 4;
  For K := 0 To Act[SelA].NQ - 1 Do
  Begin
    If K = 0 Then S := 30 Else S := 24;
    ButtonFace(X, 4, X + S, 4 + S, K = 0);
    If (Act[SelA].Cancel <> 0) And (K = 0) Then RectT(X + 2, 6, X + S - 2, 2 + S, GrayT);
    DrawIcon(IxIcon(Act[SelA].QK[K]), X + S Div 2, 4 + S Div 2);
    If Act[SelA].QA[K] <> 0 Then Pix(X + S - 3, 7, C_BLUE);
    BtAdd(X, 4, X + S, 4 + S, BT_QUEUE0 + K);
    X := X + S + 3;
  End;
  If Act[SelA].NQ > 0 Then
    Text8Out(4, 38, Fit(IxName[Act[SelA].QK[0]], 30), C_WHITE, C_BLACK);
End;

{ dessin de la vue d'un terrain (Vie, Achat, Construction) }
Procedure DrawHouseView;
Var V, Night : LongInt;
Begin
  UpdateBg;
  If Mode = MD_VIE Then Night := NightLevel Else Night := MinI(NightLevel, 2);
  CopyView(Scr, ScrW, ScrH, Night);
  Target(Scr, ScrW, ScrH, 1);
  SetClip(0, 0, VW - 1, VH - 1);
  TOffX := ViewX; TOffY := ViewY; ZB := BgZ;
  ZTest := 1; ZWrite := 0; ZBias := 0; ZBits := 0;
  Move(IdentT, LutCur, 256);
  If Night >= 4 Then Move(NightO[Night], LutCur, 256);
  For V := 0 To NVEH - 1 Do If VSt[V] <> 0 Then DrawVehicle(V);
  Move(IdentT, LutCur, 256);
  DrawActors;
  NoClip;
End;

{ ---- panneau du bas (mode Vie) ---- }

Procedure TabBesoins(X, Y, P : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  For K := 0 To NNEED - 1 Do
  Begin
    Cx := X + (K Div 4) * 176; Cy := Y + 4 + (K Mod 4) * 21;
    DrawIcon(NeedIcon[K], Cx + 8, Cy + 6);
    Text8(Cx + 18, Cy, NeedName[K], C_TEXT);
    NeedBar(Cx + 18, Cy + 10, Cx + 160, Cy + 15, NeedV(P, K));
  End;
End;

Procedure TabPerso(X, Y, P : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NPERS - 1 Do
  Begin
    Text8(X, Y + 4 + K * 15, PersLo[K], C_DIM);
    Segs10(X + 72, Y + 4 + K * 15, Per[P].Pers[K], R_BLUE);
    Text8(X + 186, Y + 4 + K * 15, PersHi[K], C_TEXT);
  End;
  Text8(X, Y + 80, 'Signe : ' + SignName[Per[P].Sign Mod NSIGN] + '   Aspiration : ' + AspName[Per[P].Asp Mod NASP], C_DKBLUE);
End;

Procedure TabComp(X, Y, P : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  For K := 0 To NSKILL - 1 Do
  Begin
    Cx := X + (K Div 4) * 178; Cy := Y + 3 + (K Mod 4) * 21;
    DrawIcon(SkillIcon[K], Cx + 8, Cy + 7);
    Text8(Cx + 18, Cy, SkillName[K], C_TEXT);
    Text8(Cx + 138, Cy, IStr(Per[P].Skill[K]) + '/10', C_DKBLUE);
    Segs10(Cx + 18, Cy + 10, Per[P].Skill[K], R_BLUE);
  End;
  { progression vers le point suivant }
  Text8(X + 178, Y + 70, 'Progression :', C_DIM);
End;

Procedure TabRel(X, Y, P : LongInt);
Var B, N, Cx, Cy, S, K : LongInt; Lst : Array[0..MAXP - 1] Of LongInt;
Begin
  N := 0;
  For B := 0 To MAXP - 1 Do
    If (B <> P) And (Per[B].Used <> 0) And Knows(P, B) Then Begin Lst[N] := B; Inc(N); End;
  If N = 0 Then Begin Text8(X + 4, Y + 30, 'Aucune relation pour le moment.', C_DIM); Exit; End;
  RelTop := Clamp(RelTop, 0, MaxI(0, N - 4));
  For K := 0 To 3 Do
  Begin
    If RelTop + K >= N Then Break;
    B := Lst[RelTop + K];
    Cx := X + (K Mod 2) * 172; Cy := Y + 2 + (K Div 2) * 42;
    PortraitOf(B, Cx, Cy, 32);
    Text8(Cx + 36, Cy, Fit(PName(B), 19), C_TEXT);
    S := RelState(RelL[P, B]);
    If LoveOf(P, B) > 0 Then Text8(Cx + 36, Cy + 9, LoveName[LoveOf(P, B)], C_PINK)
    Else Text8(Cx + 36, Cy + 9, RelName[S], C_DKBLUE);
    Gauge(Cx + 36, Cy + 20, Cx + 160, Cy + 23, RelD[P, B] + 100, 200, NeedCol((RelD[P, B] + 100) Div 2));
    Gauge(Cx + 36, Cy + 27, Cx + 160, Cy + 30, RelL[P, B] + 100, 200, C_BLUE);
  End;
  ArrowButton(X + 340, Y + 2, X + 354, Y + 40, 2, RelTop > 0); BtAdd(X + 340, Y + 2, X + 354, Y + 40, BT_RELUP);
  ArrowButton(X + 340, Y + 46, X + 354, Y + 84, 3, RelTop + 4 < N); BtAdd(X + 340, Y + 46, X + 354, Y + 84, BT_RELDN);
End;

Procedure TabCarr(X, Y, P : LongInt);
Var C, L : LongInt;
Begin
  C := Per[P].Career;
  If (C >= NCAR) Then
  Begin
    Text(X + 4, Y + 4, JobTitle(P), C_TEXT);
    If Per[P].Stage = AG_ADULTE Then
    Begin
      Text8(X + 4, Y + 26, 'Cherchez un emploi dans le journal du matin', C_DIM);
      Text8(X + 4, Y + 36, 'ou sur l''ordinateur.', C_DIM);
    End;
    Exit;
  End;
  L := Per[P].Level;
  If C = CA_ECOLE Then
  Begin
    Text(X + 4, Y + 2, JobTitle(P) + ' - ' + AgeOf(P), C_TEXT);
    Text8(X + 4, Y + 22, 'Autobus : 07:00 - 07:30   Retour : ' + I2(CarStart[C] + CarHours[C]) + ':00', C_TEXT);
    Text8(X + 4, Y + 36, 'Bulletin : ' + GradeName[Per[P].Grade Mod 6] + '   Devoirs : ' + IStr(PX[P].HwDays) + '/5', C_DKBLUE);
    If PX[P].Homew <> 0 Then Text8(X + 220, Y + 36, 'Devoirs '#133' faire !', C_RED);
    If PX[P].PtJob <> 0 Then Text8(X + 4, Y + 68, 'Emploi 16-19 h : ' + PtTitle(P) + ' (' +
      VStr(PtPay[PX[P].PtJob Mod 4]) + ')', C_DKBLUE);
    Text8(X + 4, Y + 54, 'Performance', C_TEXT);
    Gauge(X + 90, Y + 54, X + 340, Y + 60, Per[P].Perf + 100, 200, C_BARG);
    Exit;
  End;
  Text(X + 4, Y + 2, Fit(JobTitle(P), 26), C_TEXT);
  Text8(X + 220, Y + 6, 'Carri'#138're ' + CarName[C], C_DKBLUE);
  Text8(X + 4, Y + 22, 'Salaire : ' + VStr(Salary(C, L)) + ' par jour   Horaire : ' + I2(CarStart[C]) + ':00 - ' +
    I2(CarStart[C] + CarHours[C]) + ':00', C_TEXT);
  Text8(X + 4, Y + 34, 'Covoiturage : ' + I2(CarStart[C] - 1) + ':00   Absences : ' + IStr(Per[P].Missed) + '/3   Jours : ' +
    IStr(Per[P].JobDays), C_TEXT);
  Text8(X + 4, Y + 48, 'Performance', C_TEXT);
  Gauge(X + 90, Y + 48, X + 340, Y + 54, Per[P].Perf + 100, 200, NeedCol((Per[P].Perf + 100) Div 2));
  If L < 9 Then
  Begin
    Text8(X + 4, Y + 62, 'Promotion : ' + SkillName[CarSk1[C]] + ' ' + IStr(Per[P].Skill[CarSk1[C]]) + '/' + IStr(ReqSk1[L]) +
      ', ' + SkillName[CarSk2[C]] + ' ' + IStr(Per[P].Skill[CarSk2[C]]) + '/' + IStr(ReqSk2[L]) + ', amis ' +
      IStr(FamFriends(Per[P].Fam)) + '/' + IStr(ReqFr[L]), C_DIM);
    Text8(X + 4, Y + 74, 'Poste suivant : ' + Fit(CarTitleOf(C, L + 1, Per[P].Sex), 26) + ' (' + VStr(Salary(C, L + 1)) + ')', C_DIM);
  End;
End;

Procedure DrawViePanel;
Var Y0, P, K, X, F, N, Sp, A : LongInt;
Begin
  Y0 := VH;
  Rect(0, Y0, CW - 1, CH - 1, C_GRAY);
  Bevel(0, Y0, CW - 1, CH - 1, C_WHITE, C_DGRAY);
  { modes }
  IconBtn(4, Y0 + 4, 44, Y0 + 28, IC_SOCIAL, Mode = MD_VIE, BT_MODEVIE);
  IconBtn(4, Y0 + 30, 44, Y0 + 54, IC_SEAT, Mode = MD_ACHAT, BT_MODEACH);
  IconBtn(4, Y0 + 56, 44, Y0 + 80, IC_HOUSE, Mode = MD_CONSTR, BT_MODECON);
  IconBtn(4, Y0 + 82, 44, Y0 + 106, IC_ENVIR, False, BT_MODEQUA);
  { le Viveo choisi ; s'il n'existe plus (parti, demenage), le premier
    membre de la famille : l'horloge, la vitesse et l'argent restent
    toujours affiches }
  P := -1; A := SelA;
  If (A < 0) Or (A >= MAXACT) Then A := -1
  Else If (Act[A].Used = 0) Or (Act[A].P < 0) Then A := -1;
  If A < 0 Then
    For K := 0 To MAXACT - 1 Do
      If (A < 0) And (Act[K].Used <> 0) And (Act[K].Kind = AK_FAM) And (Act[K].P >= 0) Then A := K;
  If A >= 0 Then P := Act[A].P;
  { portrait, humeur }
  If P >= 0 Then
  Begin
    PortraitOf(P, 52, Y0 + 4, 48);
    BtAdd(52, Y0 + 4, 100, Y0 + 52, BT_FICHE);
    Text8(50, Y0 + 55, Fit(Per[P].First, 8), C_TEXT);
    Gauge(52, Y0 + 66, 100, Y0 + 70, Mood(P), 100, NeedCol(Mood(P)));
  End;
  { famille }
  N := 0;
  For K := 0 To MAXACT - 1 Do
    If (Act[K].Used <> 0) And (Act[K].Kind = AK_FAM) And (N < 6) Then
    Begin
      X := 50 + (N Mod 3) * 20; F := Y0 + 74 + (N Div 3) * 19;
      PortraitOf(Act[K].P, X, F, 18);
      If K = SelA Then Frame2(X - 1, F - 1, X + 18, F + 18, C_YELLOW);
      If Act[K].Away <> 0 Then RectT(X, F, X + 17, F + 17, GrayT);
      BtAdd(X, F, X + 17, F + 17, BT_FAM0 + K);
      Inc(N);
    End;
  { carnet }
  X := 113;
  For K := 0 To NTAB - 1 Do
  Begin
    F := MLen(TabName[K]) * 8 + 2;
    NoteTab(X, Y0 + 2, X + F - 1, Y0 + 19, TabName[K], K = Tab);
    BtAdd(X, Y0 + 2, X + F - 1, Y0 + 19, BT_TAB0 + K);
    X := X + F;
  End;
  Rect(112, Y0 + 20, 470, CH - 4, C_GRAY);
  Bevel(112, Y0 + 20, 470, CH - 4, C_WHITE, C_DGRAY);
  If P < 0 Then
    CText(291, Y0 + 56, 'Toute la famille est absente.', C_TEXT)
  Else If (Act[A].Away <> 0) And ((Tab = TB_BESOINS) Or (Tab = TB_PERSO)) Then
  Begin
    { absent : un message a la place des besoins }
    If Act[A].AwayKind = CA_ECOLE Then CText(291, Y0 + 50, Per[P].First + ' est '#133' l'''#130'cole.', C_TEXT)
    Else CText(291, Y0 + 50, Per[P].First + ' est au travail.', C_TEXT);
    CText(291, Y0 + 70, 'Retour vers ' + I2((Act[A].AwayEnd Mod 1440) Div 60) + ':' + I2(Act[A].AwayEnd Mod 60) + '.', C_DIM);
  End
  Else
    Case Tab Of
      TB_BESOINS : TabBesoins(118, Y0 + 22, P);
      TB_PERSO : TabPerso(118, Y0 + 22, P);
      TB_COMP : TabComp(118, Y0 + 22, P);
      TB_REL : TabRel(114, Y0 + 22, P);
      TB_CARR : TabCarr(116, Y0 + 22, P);
      TB_ASPIR : TabAspir(118, Y0 + 22, P);
    End;
  { horloge, vitesse, argent }
  X := 476;
  SunkenA(X, Y0 + 4, CW - 6, Y0 + 40, C_WHITE);
  Text(X + 6, Y0 + 6, DayName[Day Mod 7] + ' - ' + I2(Minute Div 60) + ':' + I2(Minute Mod 60), C_TEXT);
  If Speed = 0 Then Text8(X + 6, Y0 + 26, 'Simulation en pause', C_RED)
  Else Text8(X + 6, Y0 + 26, 'Vitesse : x' + IStr(Speed), C_DKBLUE);
  For K := 0 To 3 Do
  Begin
    Case K Of 0 : Sp := 0; 1 : Sp := 1; 2 : Sp := 3; Else Sp := 10; End;
    ButtonFace(X + K * 38, Y0 + 44, X + K * 38 + 35, Y0 + 62, Speed = Sp);
    Case K Of
      0 : Begin Rect(X + 13, Y0 + 48, X + 15, Y0 + 58, C_TEXT); Rect(X + 19, Y0 + 48, X + 21, Y0 + 58, C_TEXT); End;
      1 : Arrow(X + 38 + 17, Y0 + 53, 1, C_TEXT);
      2 : Begin Arrow(X + 76 + 13, Y0 + 53, 1, C_TEXT); Arrow(X + 76 + 20, Y0 + 53, 1, C_TEXT); End;
      3 : Begin Arrow(X + 114 + 10, Y0 + 53, 1, C_TEXT); Arrow(X + 114 + 17, Y0 + 53, 1, C_TEXT); Arrow(X + 114 + 24, Y0 + 53, 1, C_TEXT); End;
    End;
    BtAdd(X + K * 38, Y0 + 44, X + K * 38 + 35, Y0 + 62, BT_SPEED0 + K);
  End;
  SunkenA(X, Y0 + 66, CW - 6, Y0 + 86, C_WHITE);
  If CurFam >= 0 Then RText(CW - 12, Y0 + 68, NStr(Fam[CurFam].Funds) + ' V$', C_MONEY);
  { le nom raccourci laisse la place au montant (10 000 V$ et plus) }
  If CurFam >= 0 Then
  Begin
    K := MinI(10, MaxI(4, (CW - 12 - 8 * Length(NStr(Fam[CurFam].Funds) + ' V$') - X - 10) Div 7));
    If K >= 10 Then Text8(X + 4, Y0 + 72, Fit('Fam. ' + Fam[CurFam].Name, 10), C_DIM)
    Else Text8(X + 4, Y0 + 72, Fit(Fam[CurFam].Name, K), C_DIM);
  End;
  If P >= 0 Then Text8(X + 2, Y0 + 92, MoodName[MoodLevel(Mood(P))], NeedCol(Mood(P)));
  Text8(X + 84, Y0 + 92, 'Jour ' + IStr(Day + 1), C_DIM);
End;

{ ---- le menu des interactions ---- }

Procedure OpenMenu(X, Y : LongInt; Title : String);
Begin
  MenuX := X; MenuY := Y; MenuTitle := Title; MenuSel := -1;
  DlgK := DK_MENU;
End;

Procedure MenuAdd(K : LongInt);
Begin
  If MenuN < 16 Then Begin MenuK[MenuN] := K; Inc(MenuN); End;
End;

Function MenuLabel(K : LongInt) : String;
Begin
  Case K Of
    -1 : MenuLabel := 'S'#130'lectionner';
    -2 : MenuLabel := 'Vendre';
    -3 : MenuLabel := 'Voir la fiche';
    -10 : MenuLabel := 'Adopter un b'#130'b'#130;
    -11 : MenuLabel := 'Adopter un bambin';
    -12 : MenuLabel := 'Adopter un enfant';
    -26..-20 : MenuLabel := SvcLabel(-20 - K);
    -35..-30 : MenuLabel := Lot[DestLot[-30 - K]].Name;
    -42..-40 : MenuLabel := TrName[-40 - K];
  Else
    MenuLabel := IxName[K];
  End;
End;

Procedure DrawMenu;
Var K, W, H, X1, Y1, X2, Y2, Y : LongInt;
Begin
  W := Length(MenuTitle) * 8 + 16;
  For K := 0 To MenuN - 1 Do W := MaxI(W, Length(MenuLabel(MenuK[K])) * 8 + 34);
  H := 22 + MenuN * 18 + 4;
  X1 := Clamp(MenuX, 2, CW - W - 8); Y1 := Clamp(MenuY - 10, 2, CH - H - 8);
  X2 := X1 + W; Y2 := Y1 + H;
  DropShadow(X1, Y1, X2, Y2);
  Rect(X1, Y1, X2, Y2, C_WHITE);
  Bevel(X1, Y1, X2, Y2, C_LGRAY, C_BLACK);
  Rect(X1 + 2, Y1 + 2, X2 - 2, Y1 + 19, C_TITLE);
  Text(X1 + 8, Y1 + 3, MenuTitle, C_WHITE);
  For K := 0 To MenuN - 1 Do
  Begin
    Y := Y1 + 22 + K * 18;
    If (MouseX >= X1) And (MouseX <= X2) And (MouseY >= Y) And (MouseY < Y + 18) Then
    Begin
      Rect(X1 + 2, Y, X2 - 2, Y + 17, C_SEL);
      MenuSel := K;
      Text(X1 + 26, Y + 1, MenuLabel(MenuK[K]), C_WHITE);
    End
    Else Text(X1 + 26, Y + 1, MenuLabel(MenuK[K]), C_TEXT);
    If MenuK[K] >= 0 Then DrawIcon(IxIcon(MenuK[K]), X1 + 13, Y + 9)
    Else If MenuK[K] <= -40 Then
    Begin
      If MenuK[K] = -40 Then DrawIcon(IC_CAR, X1 + 13, Y + 9) Else DrawIcon(IC_BUS, X1 + 13, Y + 9);
    End
    Else If MenuK[K] <= -30 Then DrawIcon(IC_HOUSE, X1 + 13, Y + 9)
    Else If MenuK[K] <= -20 Then DrawIcon(IC_PHONE, X1 + 13, Y + 9)
    Else If MenuK[K] <= -10 Then DrawIcon(IC_BABY, X1 + 13, Y + 9);
    BtAdd(X1, Y, X2, Y + 17, BT_MENU0 + K);
  End;
End;

{ ==================================================================== }
{ Partie 18 : modes Achat et Construction, vue de dessus                 }
{ ==================================================================== }
{ Achat : catalogue par fonction ou par piece, vignettes dessinees par le
  moteur, prix, description ; l'objet choisi suit la souris (fantome
  vert si la place est bonne, rouge sinon), R ou le bouton droit le
  tourne d'un quart de tour, un clic le pose et le paie. Un clic sur un
  objet de la maison le prend en main (Echap le remet en place) ; le
  bouton "Vendre" le revend (80 % du prix, moins l'usure).
  Construction : murs (glisser le long de la grille), pieces (glisser un
  rectangle), portes, fenetres, arches, clotures, sols, revetements de
  murs (un clic peint les murs de la piece), demolition ; le cout est
  affiche pendant le trace et debite a la pose. La vue de dessus montre
  le plan avec le nom des pieces detecte automatiquement. }

Const
  TL_WALL = 0; TL_ROOM = 1; TL_DOOR = 2; TL_WINDOW = 3; TL_ARCH = 4; TL_FENCE = 5; TL_FLOOR = 6; TL_PAPER = 7;
  TL_DEMO = 8; TL_STAIRS = 9;
  NTOOL = 10;
  STAIRPRICE = 900;
  ToolName : Array[0..NTOOL - 1] Of String[16] = ('Mur', 'Pi'#138'ce', 'Porte', 'Fen'#136'tre', 'Arche', 'Cl'#147'ture',
    'Sol', 'Rev'#136'tement', 'D'#130'molir', 'Escalier');
  ToolIcon : Array[0..NTOOL - 1] Of LongInt = (IC_HOUSE, IC_ENVIR, IC_HOUSE, IC_HOUSE, IC_HOUSE, IC_FLOWER, IC_PALETTE,
    IC_PALETTE, IC_WRENCH, IC_HOUSE);
  THW = 44; THH = 40;

Var
  Thumb : PBA;
  ThZ : PWA;
  ThReady : LongInt;
  CatMode, CatSel, CatTop, BuyT, BuyR, PickO, PickT, PickX, PickY, PickR, PickV : LongInt;
  BuyOk : Boolean;
  Tool, ToolSub, DragOn, DragX0, DragY0, DragX1, DragY1, BuildCost : LongInt;
  PlanOn, StatSold, StatBought, StatBuilt : LongInt;
  CatList : Array[0..NOBJ - 1] Of LongInt;
  CatN : LongInt;

{ vignettes du catalogue (une fois) }
Procedure MakeThumbs;
Var T, K, SvSc, SvRot, SvOX, SvOY, SvZW, SvZH, W, H : LongInt;
Begin
  If (Thumb = Nil) Or (ThZ = Nil) Then Exit;
  SvSc := Sc; SvRot := CamRot; SvOX := OX; SvOY := OY; SvZW := ZW; SvZH := ZH;
  CamRot := 0; RotC := LW * QT;
  For T := 1 To NOBJ - 1 Do
  Begin
    W := ObW[T]; H := ObH[T];
    If (W > 1) Or (H > 1) Then Sc := 112 Else Sc := 176;
    If (T = OB_TREE) Or (T = OB_PINE) Then Sc := 112;
    ZW := THW; ZH := THH;
    Target(PBA(LongInt(Thumb) + T * THW * THH), THW, THH, 0); NoClip;
    ZB := ThZ; TOffX := 0; TOffY := 0;
    FillChar(PBA(LongInt(Thumb) + T * THW * THH)^, THW * THH, C_WHITE);
    FillChar(ThZ^, THW * THH * 2, 0);
    { centre de l'emprise au milieu, un peu bas }
    OX := THW Div 2 - ((W - H) * QT * Sc) Div 2048;
    OY := THH - 6 - ((W + H) * QT * Sc) Div 4096;
    ZTest := 1; ZWrite := 1; ZBits := 0; ZBias := 0; IdOn := 0;
    Move(IdentT, LutCur, 256);
    ObjSet(0, 0, 0, W, H);
    K := 0;
    If (ObFlags[T] And OF_ONTOP) <> 0 Then K := 0;
    DrawObjT(T, 0, K, 0, 0);
  End;
  Sc := SvSc; CamRot := SvRot; OX := SvOX; OY := SvOY; ZW := SvZW; ZH := SvZH;
  ZB := BgZ; RotC := LW * QT;
  ThReady := 1;
  Target(Scr, ScrW, ScrH, 1); NoClip;
End;

Procedure DrawThumb(T, X, Y : LongInt);
Var R : LongInt; Src : PBA;
Begin
  If ThReady = 0 Then MakeThumbs;
  If (Thumb = Nil) Or (ThReady = 0) Then Exit;
  Src := PBA(LongInt(Thumb) + T * THW * THH);
  For R := 0 To THH - 1 Do
    If (Y + R >= 0) And (Y + R < ScrH) Then
      Move(Src^[R * THW], Scr^[(ScrH - 1 - (Y + R)) * ScrW + X], THW);
End;

{ liste du catalogue selon la categorie ou la piece choisie }
Procedure BuildCatList;
Var T : LongInt;
Begin
  CatN := 0;
  For T := 1 To NOBJ - 1 Do
  Begin
    If (ObCat[T] = CT_NONE) Or (ObPrice[T] <= 0) Then Continue;
    If CatMode = 0 Then
    Begin
      If ObCat[T] <> CatSel Then Continue;
    End
    Else If (ObRoom[T] And (1 Shl CatSel)) = 0 Then Continue;
    CatList[CatN] := T; Inc(CatN);
  End;
  CatTop := Clamp(CatTop, 0, MaxI(0, CatN - 1));
End;

{ case du terrain sous la souris (-1 hors du terrain) }
Function MouseTile(Mx, My : LongInt; Var Tx, Ty : LongInt) : Boolean;
Var X, Y : LongInt;
Begin
  UnProj(Mx + ViewX, My + ViewY, X, Y);
  If X < 0 Then Tx := -1 - ((-X) Div QT) Else Tx := X Div QT;
  If Y < 0 Then Ty := -1 - ((-Y) Div QT) Else Ty := Y Div QT;
  MouseTile := TileOk(Tx, Ty);
End;

{ sommet de la grille le plus proche de la souris }
Procedure MouseVertex(Mx, My : LongInt; Var Vx, Vy : LongInt);
Var X, Y : LongInt;
Begin
  UnProj(Mx + ViewX, My + ViewY, X, Y);
  Vx := Clamp((X + QT Div 2) Div QT, 0, LW); Vy := Clamp((Y + QT Div 2) Div QT, 0, LH);
  If X < 0 Then Vx := 0;
  If Y < 0 Then Vy := 0;
End;

{ arete la plus proche (H : horizontale) ; rend faux si trop loin }
Function MouseEdge(Mx, My : LongInt; Var Ex, Ey : LongInt; Var Hz : Boolean) : Boolean;
Var X, Y, Fx, Fy, Dx, Dy : LongInt;
Begin
  MouseEdge := False;
  UnProj(Mx + ViewX, My + ViewY, X, Y);
  If (X < 0) Or (Y < 0) Or (X >= LW * QT) Or (Y >= LH * QT + QT Div 2) Then Exit;
  Fx := X Mod QT; Fy := Y Mod QT;
  Dx := MinI(Fx, QT - Fx); Dy := MinI(Fy, QT - Fy);
  If Dy <= Dx Then
  Begin
    Hz := True; Ex := X Div QT; Ey := (Y + QT Div 2) Div QT;
  End
  Else
  Begin
    Hz := False; Ex := (X + QT Div 2) Div QT; Ey := Y Div QT;
  End;
  MouseEdge := (Ex >= 0) And (Ey >= 0) And (Ex <= LW) And (Ey <= LH);
End;

{ un objet de type T peut-il etre pose en (X, Y) avec la rotation R ? }
Function CanPlace(T, X, Y, R : LongInt) : Boolean;
Var W, H, Xx, Yy, I, F, O, Bx, By : LongInt;
Begin
  CanPlace := False;
  ObjDims(T, R, W, H);
  F := ObFlags[T];
  For Yy := Y To Y + H - 1 Do
    For Xx := X To X + W - 1 Do
    Begin
      If Not TileOk(Xx, Yy) Then Exit;
      I := Yy * LW + Xx;
      If (F And OF_ONTOP) <> 0 Then
      Begin
        If TopT[I] <> 0 Then Exit;
        If (OccT[I] <> 0) And ((ObFlags[Lot[CurLot].Obj[OccT[I] - 1].T] And OF_SURF) = 0) Then Exit;
      End
      Else If ((F And (OF_FLAT Or OF_WALL)) = 0) And (OccT[I] <> 0) Then Exit;
      If ((F And OF_OUTONLY) <> 0) And (RoomOf[I] <> 0) Then Exit;
      { pas a cheval sur un mur }
      If (Xx > X) And WBlock(GetWY(CurLot, Xx, Yy)) Then Exit;
      If (Yy > Y) And WBlock(GetWX(CurLot, Xx, Yy)) Then Exit;
      If (F And OF_FLAT) <> 0 Then
        For O := 0 To Lot[CurLot].NObj - 1 Do
          If (Lot[CurLot].Obj[O].T = T) And (Lot[CurLot].Obj[O].X = Xx) And (Lot[CurLot].Obj[O].Y = Yy) Then Exit;
    End;
  { objet mural : un mur derriere }
  If (F And OF_WALL) <> 0 Then
  Begin
    Case R And 3 Of
      0 : If GetWX(CurLot, X, Y) <> WT_WALL Then Exit;
      1 : If GetWY(CurLot, X + W, Y) <> WT_WALL Then Exit;
      2 : If GetWX(CurLot, X, Y + H) <> WT_WALL Then Exit;
    Else
      If GetWY(CurLot, X, Y) <> WT_WALL Then Exit;
    End;
    For O := 0 To Lot[CurLot].NObj - 1 Do
      If (Lot[CurLot].Obj[O].T <> 0) And ((ObFlags[Lot[CurLot].Obj[O].T] And OF_WALL) <> 0) And
         (Lot[CurLot].Obj[O].X = X) And (Lot[CurLot].Obj[O].Y = Y) And (Lot[CurLot].Obj[O].R = R) Then Exit;
    CanPlace := True;
    Exit;
  End;
  { la case de devant doit rester accessible (objets utilisables) }
  If (ObIx1[T] <> 0) And ((F And OF_FLAT) = 0) And ((ObFlags[T] And OF_BED) = 0) Then
  Begin
    Bx := X; By := Y;
    Case R And 3 Of
      0 : Begin By := Y + H; If Not EdgeFree(CurLot, X, Y + H - 1, 1) Then Exit; End;
      1 : Begin Bx := X - 1; If Not EdgeFree(CurLot, X, Y, 2) Then Exit; End;
      2 : Begin By := Y - 1; If Not EdgeFree(CurLot, X, Y, 3) Then Exit; End;
    Else
      Begin Bx := X + W; If Not EdgeFree(CurLot, X + W - 1, Y, 0) Then Exit; End;
    End;
    If Not Walkable(Bx, By) Then Exit;
  End;
  CanPlace := True;
End;

{ valeur de revente d'un objet }
Function SellValue(O : LongInt) : LongInt;
Var T, V : LongInt;
Begin
  T := Lot[CurLot].Obj[O].T;
  V := ObPrice[T] * 8 Div 10 - Lot[CurLot].Obj[O].Wear Div 4;
  If (Day - Lot[CurLot].Obj[O].Day) > 7 Then V := V * 3 Div 4;
  If V < 0 Then V := 0;
  SellValue := V;
End;

Procedure Charge(V : LongInt);
Begin
  If CurFam >= 0 Then Fam[CurFam].Funds := Fam[CurFam].Funds - V;
End;

Function Afford(V : LongInt) : Boolean;
Begin
  Afford := (CurFam < 0) Or (Fam[CurFam].Funds >= V);
End;

{ dessin du fantome (objet en main) a la souris }
Procedure DrawGhost;
Var Tx, Ty, T, R, K : LongInt;
Begin
  If PickO >= 0 Then Begin T := PickT; R := BuyR; End Else Begin T := BuyT; R := BuyR; End;
  If T <= 0 Then Exit;
  If MouseY >= VH Then Exit;
  If Not MouseTile(MouseX, MouseY, Tx, Ty) Then Exit;
  BuyOk := CanPlace(T, Tx, Ty, R) And ((PickO >= 0) Or Afford(ObPrice[T]));
  Target(Scr, ScrW, ScrH, 1);
  SetClip(0, 0, VW - 1, VH - 1);
  TOffX := ViewX; TOffY := ViewY; ZB := BgZ;
  ZTest := 1; ZWrite := 0; ZBits := 0; IdOn := 0;
  If BuyOk Then Move(GhostT, LutCur, 256) Else Move(BadT, LutCur, 256);
  ObjSet(Tx, Ty, R, ObW[T], ObH[T]);
  K := 0;
  If ((ObFlags[T] And OF_ONTOP) <> 0) And (OccT[Ty * LW + Tx] <> 0) Then K := SurfZ(Lot[CurLot].Obj[OccT[Ty * LW + Tx] - 1].T);
  DrawObjT(T, R, K, 0, 0);
  Move(IdentT, LutCur, 256);
  NoClip;
End;

{ ---- construction ---- }

{ cout et application d'un trace de murs (de V0 a V1, sommets) }
Function WallRun(X0, Y0, X1, Y1, T : LongInt; Apply : Boolean) : LongInt;
Var K, N, C, Dx, Dy, X, Y, Cur : LongInt; Hz : Boolean;
Begin
  C := 0;
  Hz := AbsI(X1 - X0) >= AbsI(Y1 - Y0);
  If Hz Then Begin N := AbsI(X1 - X0); Dx := Ord(X1 > X0) * 2 - 1; Dy := 0; End
  Else Begin N := AbsI(Y1 - Y0); Dy := Ord(Y1 > Y0) * 2 - 1; Dx := 0; End;
  X := X0; Y := Y0;
  For K := 0 To N - 1 Do
  Begin
    If Hz Then
    Begin
      If Dx < 0 Then Begin X := X - 1; Cur := GetWX(CurLot, X, Y); End Else Cur := GetWX(CurLot, X, Y);
      If T = WT_NONE Then
      Begin
        If Cur <> WT_NONE Then C := C - WtPrice[Cur] Div 2;
        If Apply And (Y <= LH) And (X < LW) Then Lot[CurLot].WX[Y * EW + X] := WT_NONE;
      End
      Else If Cur = WT_NONE Then
      Begin
        C := C + WtPrice[T];
        If Apply And (Y <= LH) And (X < LW) Then Lot[CurLot].WX[Y * EW + X] := T;
      End;
      If Dx > 0 Then X := X + 1;
    End
    Else
    Begin
      If Dy < 0 Then Begin Y := Y - 1; Cur := GetWY(CurLot, X, Y); End Else Cur := GetWY(CurLot, X, Y);
      If T = WT_NONE Then
      Begin
        If Cur <> WT_NONE Then C := C - WtPrice[Cur] Div 2;
        If Apply And (X <= LW) And (Y < LH) Then Lot[CurLot].WY[Y * EW + X] := WT_NONE;
      End
      Else If Cur = WT_NONE Then
      Begin
        C := C + WtPrice[T];
        If Apply And (X <= LW) And (Y < LH) Then Lot[CurLot].WY[Y * EW + X] := T;
      End;
      If Dy > 0 Then Y := Y + 1;
    End;
  End;
  WallRun := C;
End;

{ apres un changement de murs : pieces, revetements par defaut }
Procedure AfterBuild;
Var X, Y, I : LongInt;
Begin
  FindRooms(CurLot);
  BuildOcc(CurLot);
  { les faces de murs nouvelles tournees vers une piece prennent la
    peinture creme (elles etaient en bardage) }
  For Y := 0 To LH Do
    For X := 0 To LW - 1 Do
    Begin
      I := Y * EW + X;
      If Lot[CurLot].WX[I] = WT_NONE Then Continue;
      If (Y < LH) And (RoomOf[Y * LW + X] <> 0) And (Lot[CurLot].WXb[I] >= WP_SIDING) Then Lot[CurLot].WXb[I] := 0;
      If (Y > 0) And (RoomOf[(Y - 1) * LW + X] <> 0) And (Lot[CurLot].WXa[I] >= WP_SIDING) Then Lot[CurLot].WXa[I] := 0;
    End;
  For Y := 0 To LH - 1 Do
    For X := 0 To LW Do
    Begin
      I := Y * EW + X;
      If Lot[CurLot].WY[I] = WT_NONE Then Continue;
      If (X < LW) And (RoomOf[Y * LW + X] <> 0) And (Lot[CurLot].WYb[I] >= WP_SIDING) Then Lot[CurLot].WYb[I] := 0;
      If (X > 0) And (RoomOf[Y * LW + X - 1] <> 0) And (Lot[CurLot].WYa[I] >= WP_SIDING) Then Lot[CurLot].WYa[I] := 0;
    End;
  BgFull := True;
End;

{ revetement de toutes les faces de murs d'une piece (ou de la face
  cliquee dehors) }
Function PaintRoom(Tx, Ty, P : LongInt; Apply : Boolean) : LongInt;
Var X, Y, I, R, C : LongInt;
Begin
  C := 0;
  If Not TileOk(Tx, Ty) Then Begin PaintRoom := 0; Exit; End;
  R := RoomOf[Ty * LW + Tx];
  For Y := 0 To LH - 1 Do
    For X := 0 To LW - 1 Do
    Begin
      If RoomOf[Y * LW + X] <> R Then Continue;
      If (R = 0) And ((AbsI(X - Tx) > 1) Or (AbsI(Y - Ty) > 1)) Then Continue;
      I := Y * EW + X;
      If WSep(Lot[CurLot].WX[I]) Then Begin C := C + WpPrice[P]; If Apply Then Lot[CurLot].WXb[I] := P; End;
      If WSep(Lot[CurLot].WX[I + EW]) Then Begin C := C + WpPrice[P]; If Apply Then Lot[CurLot].WXa[I + EW] := P; End;
      If WSep(Lot[CurLot].WY[I]) Then Begin C := C + WpPrice[P]; If Apply Then Lot[CurLot].WYb[I] := P; End;
      If WSep(Lot[CurLot].WY[I + 1]) Then Begin C := C + WpPrice[P]; If Apply Then Lot[CurLot].WYa[I + 1] := P; End;
    End;
  PaintRoom := C;
End;

Function FloorRect(X0, Y0, X1, Y1, F : LongInt; Apply : Boolean) : LongInt;
Var X, Y, C : LongInt;
Begin
  C := 0;
  For Y := MinI(Y0, Y1) To MaxI(Y0, Y1) Do
    For X := MinI(X0, X1) To MaxI(X0, X1) Do
      If TileOk(X, Y) And (Lot[CurLot].Flo[Y * LW + X] <> F) Then
      Begin
        C := C + FlPrice[F];
        If Apply Then Lot[CurLot].Flo[Y * LW + X] := F;
      End;
  FloorRect := C;
End;

{ pose d'une porte, fenetre ou arche sur une arete qui porte un mur }
Function SetOpening(Ex, Ey : LongInt; Hz : Boolean; T : LongInt; Apply : Boolean) : LongInt;
Var Cur : LongInt;
Begin
  SetOpening := -1;
  If Hz Then Cur := GetWX(CurLot, Ex, Ey) Else Cur := GetWY(CurLot, Ex, Ey);
  If (Cur = WT_NONE) Or (Cur = WT_FENCE) Or (Cur = T) Then Exit;
  SetOpening := WtPrice[T];
  If Apply Then
    If Hz Then Lot[CurLot].WX[Ey * EW + Ex] := T Else Lot[CurLot].WY[Ey * EW + Ex] := T;
End;

{ trace en cours : murs fantomes }
Procedure DrawBuildPreview;
Var K, N, X, Y, Dx, Dy, Ex, Ey, T, Vx, Vy : LongInt; Hz : Boolean;
Begin
  Target(Scr, ScrW, ScrH, 1);
  SetClip(0, 0, VW - 1, VH - 1);
  TOffX := ViewX; TOffY := ViewY; ZB := BgZ;
  ZTest := 1; ZWrite := 0; ZBits := 0; IdOn := 0;
  If BuildCost <= 0 Then Move(GhostT, LutCur, 256)
  Else If Afford(BuildCost) Then Move(GhostT, LutCur, 256) Else Move(BadT, LutCur, 256);
  TexRamp := R_WHITE; TexCol := Col(R_WHITE, 6);
  If (DragOn <> 0) And ((Tool = TL_WALL) Or (Tool = TL_FENCE) Or (Tool = TL_DEMO)) Then
  Begin
    Hz := AbsI(DragX1 - DragX0) >= AbsI(DragY1 - DragY0);
    If Hz Then
    Begin
      X := MinI(DragX0, DragX1); N := AbsI(DragX1 - DragX0);
      If Tool = TL_DEMO Then Begin TexRamp := R_RED; TexCol := Col(R_RED, 5); End;
      ZBoxW(X * QT, DragY0 * QT - 5, 0, (X + N) * QT, DragY0 * QT + 5, 40, TX_SOLID, TX_SOLID);
    End
    Else
    Begin
      Y := MinI(DragY0, DragY1); N := AbsI(DragY1 - DragY0);
      If Tool = TL_DEMO Then Begin TexRamp := R_RED; TexCol := Col(R_RED, 5); End;
      ZBoxW(DragX0 * QT - 5, Y * QT, 0, DragX0 * QT + 5, (Y + N) * QT, 40, TX_SOLID, TX_SOLID);
    End;
  End;
  If (DragOn <> 0) And (Tool = TL_ROOM) Then
  Begin
    X := MinI(DragX0, DragX1); Y := MinI(DragY0, DragY1);
    Dx := MaxI(DragX0, DragX1); Dy := MaxI(DragY0, DragY1);
    ZBoxW(X * QT, Y * QT - 5, 0, Dx * QT, Y * QT + 5, 40, TX_SOLID, TX_SOLID);
    ZBoxW(X * QT, Dy * QT - 5, 0, Dx * QT, Dy * QT + 5, 40, TX_SOLID, TX_SOLID);
    ZBoxW(X * QT - 5, Y * QT, 0, X * QT + 5, Dy * QT, 40, TX_SOLID, TX_SOLID);
    ZBoxW(Dx * QT - 5, Y * QT, 0, Dx * QT + 5, Dy * QT, 40, TX_SOLID, TX_SOLID);
  End;
  If (DragOn <> 0) And (Tool = TL_FLOOR) Then
  Begin
    X := MinI(DragX0, DragX1); Y := MinI(DragY0, DragY1);
    Dx := MaxI(DragX0, DragX1); Dy := MaxI(DragY0, DragY1);
    TexRamp := FlRamp[ToolSub]; TexCol := Col(FlRamp[ToolSub], 5);
    ZBoxW(X * QT, Y * QT, 0, (Dx + 1) * QT, (Dy + 1) * QT, 0, FlTex[ToolSub], FlTex[ToolSub]);
  End;
  If (DragOn = 0) And ((Tool = TL_DOOR) Or (Tool = TL_WINDOW) Or (Tool = TL_ARCH)) And (MouseY < VH) Then
    If MouseEdge(MouseX, MouseY, Ex, Ey, Hz) Then
    Begin
      If Hz Then ZBoxW(Ex * QT, Ey * QT - 6, 0, (Ex + 1) * QT, Ey * QT + 6, 50, TX_SOLID, TX_SOLID)
      Else ZBoxW(Ex * QT - 6, Ey * QT, 0, Ex * QT + 6, (Ey + 1) * QT, 50, TX_SOLID, TX_SOLID);
    End;
  If (DragOn = 0) And ((Tool = TL_WALL) Or (Tool = TL_ROOM) Or (Tool = TL_FENCE) Or (Tool = TL_DEMO)) And (MouseY < VH) Then
  Begin
    MouseVertex(MouseX, MouseY, Vx, Vy);
    ZBoxW(Vx * QT - 6, Vy * QT - 6, 0, Vx * QT + 6, Vy * QT + 6, 46, TX_SOLID, TX_SOLID);
  End;
  Move(IdentT, LutCur, 256);
  NoClip;
End;

{ ---- panneaux du bas ---- }

Procedure DrawModeButtons;
Var Y0 : LongInt;
Begin
  Y0 := VH;
  Rect(0, Y0, CW - 1, CH - 1, C_GRAY);
  Bevel(0, Y0, CW - 1, CH - 1, C_WHITE, C_DGRAY);
  IconBtn(4, Y0 + 4, 44, Y0 + 28, IC_SOCIAL, Mode = MD_VIE, BT_MODEVIE);
  IconBtn(4, Y0 + 30, 44, Y0 + 54, IC_SEAT, Mode = MD_ACHAT, BT_MODEACH);
  IconBtn(4, Y0 + 56, 44, Y0 + 80, IC_HOUSE, Mode = MD_CONSTR, BT_MODECON);
  IconBtn(4, Y0 + 82, 44, Y0 + 106, IC_ENVIR, False, BT_MODEQUA);
End;

Procedure DrawAchatPanel;
Var Y0, K, X, Y, T, N, Ic : LongInt; S : String;
Begin
  DrawModeButtons;
  Y0 := VH;
  { fonction / piece }
  ButtonFace(50, Y0 + 4, 110, Y0 + 20, CatMode = 0); Text8(54, Y0 + 9, 'Fonction', C_TEXT); BtAdd(50, Y0 + 4, 110, Y0 + 20, BT_ROOM0 + 100);
  ButtonFace(112, Y0 + 4, 162, Y0 + 20, CatMode = 1); Text8(118, Y0 + 9, 'Pi'#138'ce', C_TEXT); BtAdd(112, Y0 + 4, 162, Y0 + 20, BT_ROOM0 + 101);
  If CatMode = 0 Then N := NCAT - 1 Else N := NROOMK;
  For K := 0 To N - 1 Do
  Begin
    X := 50 + (K Mod 2) * 57; Y := Y0 + 23 + (K Div 2) * 15;
    If CatMode = 0 Then S := CatName[K] Else S := RoomKName[K];
    If K = CatSel Then Rect(X, Y, X + 55, Y + 13, C_SEL) Else Rect(X, Y, X + 55, Y + 13, C_LGRAY);
    If K = CatSel Then Text8(X + 2, Y + 3, Fit(S, 7), C_WHITE) Else Text8(X + 2, Y + 3, Fit(S, 7), C_TEXT);
    BtAdd(X, Y, X + 55, Y + 13, BT_CAT0 + K);
  End;
  { vignettes }
  BuildCatList;
  SunkenA(168, Y0 + 4, 470, CH - 6, C_WHITE);
  For K := 0 To 11 Do
  Begin
    If CatTop + K >= CatN Then Break;
    T := CatList[CatTop + K];
    X := 172 + (K Mod 6) * 48; Y := Y0 + 6 + (K Div 6) * 51;
    DrawThumb(T, X, Y);
    If T = BuyT Then Frame2(X - 1, Y - 1, X + THW, Y + THH, C_GREEN);
    If T = BuyT Then Frame2(X - 2, Y - 2, X + THW + 1, Y + THH + 1, C_GREEN);
    Text8(X + 2, Y + THH + 1, NStr(ObPrice[T]), C_MONEY);
    BtAdd(X, Y, X + THW - 1, Y + THH + 9, BT_ITEM0 + CatTop + K);
  End;
  ArrowButton(456, Y0 + 6, 468, Y0 + 52, 2, CatTop > 0); BtAdd(456, Y0 + 6, 468, Y0 + 52, BT_PREV);
  ArrowButton(456, Y0 + 56, 468, CH - 8, 3, CatTop + 12 < CatN); BtAdd(456, Y0 + 56, 468, CH - 8, BT_NEXT);
  { fiche de l'objet choisi }
  X := 476;
  SunkenA(X, Y0 + 4, CW - 6, Y0 + 72, C_PAPER);
  If PickO >= 0 Then T := PickT Else T := BuyT;
  If T > 0 Then
  Begin
    Text8(X + 4, Y0 + 7, Fit(ObName[T], 20), C_TEXT);
    If PickO >= 0 Then Text8(X + 4, Y0 + 17, 'En main (Echap)', C_DKBLUE)
    Else Text8(X + 4, Y0 + 17, 'Prix : ' + VStr(ObPrice[T]), C_MONEY);
    Dummy := WrapN(20, ObDesc[T]);
    Ic := 0;
    S := ObDesc[T];
    While (Length(S) > 0) And (Ic < 3) Do
    Begin
      Text8(X + 4, Y0 + 28 + Ic * 10, Copy(S, 1, 21), C_DIM);
      Delete(S, 1, 21);
      Inc(Ic);
    End;
    Text8(X + 4, Y0 + 60, 'Beaut'#130' ' + IStr(ObBeauty[T]) + '  Qualit'#130' ' + IStr(ObQual[T] Div 10), C_DIM);
  End
  Else
  Begin
    Text8(X + 4, Y0 + 8, 'Choisissez un objet', C_DIM);
    Text8(X + 4, Y0 + 18, 'du catalogue, ou', C_DIM);
    Text8(X + 4, Y0 + 28, 'cliquez sur un objet', C_DIM);
    Text8(X + 4, Y0 + 38, 'de la maison pour', C_DIM);
    Text8(X + 4, Y0 + 48, 'le d'#130'placer ou', C_DIM);
    Text8(X + 4, Y0 + 58, 'le vendre.', C_DIM);
  End;
  PBtn(X, Y0 + 76, X + 72, Y0 + 92, '~Tourner', BT_ROT, T > 0);
  PBtn(X + 76, Y0 + 76, CW - 6, Y0 + 92, '~Vendre', BT_SELL, PickO >= 0);
  If CurFam >= 0 Then RText(CW - 8, Y0 + 94, NStr(Fam[CurFam].Funds) + ' V$', C_MONEY);
End;

Procedure DrawConstrPanel;
Var Y0, K, X, Y, N, C : LongInt; S : String;
Begin
  DrawModeButtons;
  Y0 := VH;
  For K := 0 To NTOOL - 1 Do
  Begin
    { quatre rangees de trois outils (phase 2b : l'escalier) }
    X := 50 + (K Mod 3) * 50; Y := Y0 + 3 + (K Div 3) * 27;
    ButtonFace(X, Y, X + 47, Y + 25, K = Tool);
    Y := Y - 4;
    Case K Of
      TL_WALL : Begin Rect(X + 10, Y + 8, X + 37, Y + 13, Col(R_BEIGE, 5)); Rect(X + 10, Y + 13, X + 37, Y + 14, C_DGRAY); End;
      TL_ROOM : Begin Frame2(X + 12, Y + 5, X + 35, Y + 16, Col(R_BRICK, 3)); Frame2(X + 13, Y + 6, X + 34, Y + 15, Col(R_BRICK, 4)); End;
      TL_DOOR : Begin Rect(X + 18, Y + 4, X + 29, Y + 17, Col(R_WOOD, 4)); Pix(X + 27, Y + 11, Col(R_GOLD, 7)); End;
      TL_WINDOW : Begin Rect(X + 15, Y + 5, X + 32, Y + 16, Col(R_GLASS, 6)); Frame2(X + 15, Y + 5, X + 32, Y + 16, C_WHITE); Rect(X + 23, Y + 5, X + 24, Y + 16, C_WHITE); End;
      TL_ARCH : Begin Rect(X + 14, Y + 4, X + 33, Y + 17, Col(R_BEIGE, 5)); Disc(X + 23, Y + 10, 5, C_GRAY); Rect(X + 18, Y + 10, X + 28, Y + 17, C_GRAY); End;
      TL_FENCE : For N := 0 To 4 Do Rect(X + 12 + N * 5, Y + 6, X + 13 + N * 5, Y + 16, C_WHITE);
      TL_FLOOR : Begin Rect(X + 12, Y + 6, X + 35, Y + 16, Col(R_WOOD, 5)); Line(X + 12, Y + 11, X + 35, Y + 11, Col(R_WOOD, 3)); End;
      TL_PAPER : Begin Rect(X + 14, Y + 4, X + 33, Y + 17, Col(R_PINK, 5)); Disc(X + 20, Y + 9, 1, Col(R_SAGE, 4)); Disc(X + 27, Y + 13, 1, Col(R_SAGE, 4)); End;
      TL_DEMO : DrawIcon(IC_WRENCH, X + 23, Y + 11);
      TL_STAIRS :
        For N := 0 To 4 Do
        Begin
          Rect(X + 13 + N * 4, Y + 16 - N * 3, X + 17 + N * 4, Y + 17 - N * 3, Col(R_WOOD, 5));
          Rect(X + 13 + N * 4, Y + 17 - N * 3, X + 17 + N * 4, Y + 17, Col(R_WOOD, 3));
        End;
    End;
    Y := Y + 4;
    Text8(X + 24 - Length(ToolName[K]) * 7 Div 2, Y + 16, Fit(ToolName[K], 6), C_TEXT);
    BtAdd(X, Y, X + 47, Y + 25, BT_TOOL0 + K);
  End;
  { echantillons (sols, revetements) }
  SunkenA(204, Y0 + 4, 470, CH - 6, C_WHITE);
  If (Tool = TL_FLOOR) Or (Tool = TL_PAPER) Then
  Begin
    If Tool = TL_FLOOR Then N := NFLOOR Else N := NWALLP;
    For K := 0 To N - 1 Do
    Begin
      X := 208 + (K Mod 7) * 37; Y := Y0 + 7 + (K Div 7) * 49;
      If Tool = TL_FLOOR Then Begin TexId := FlTex[K]; TexRamp := FlRamp[K]; End Else Begin TexId := WpTex[K]; TexRamp := WpRamp[K]; End;
      TexCol := Col(TexRamp, 5);
      For Y0 := 0 To 27 Do
        For C := 0 To 31 Do
          Pix(X + C, Y + Y0, TexAt(C * 2, 80 - Y0 * 2));
      Y0 := VH;
      If K = ToolSub Then Begin Frame2(X - 1, Y - 1, X + 32, Y + 28, C_GREEN); Frame2(X - 2, Y - 2, X + 33, Y + 29, C_GREEN); End
      Else Frame2(X - 1, Y - 1, X + 32, Y + 28, C_DGRAY);
      If Tool = TL_FLOOR Then C := FlPrice[K] Else C := WpPrice[K];
      Text8(X + 1, Y + 31, NStr(C), C_MONEY);
      BtAdd(X - 1, Y - 1, X + 32, Y + 40, BT_PAPER0 + K);
    End;
    If Tool = TL_FLOOR Then S := FlName[ToolSub] Else S := WpName[ToolSub];
  End
  Else
  Begin
    Case Tool Of
      TL_WALL : S := 'Glissez le long de la grille pour tracer un mur (' + NStr(WtPrice[WT_WALL]) + ' V$ la case).';
      TL_ROOM : S := 'Glissez un rectangle : quatre murs d''un coup.';
      TL_DOOR : S := 'Cliquez sur un mur pour y poser une porte (' + NStr(WtPrice[WT_DOOR]) + ' V$).';
      TL_WINDOW : S := 'Cliquez sur un mur pour y poser une fen'#136'tre (' + NStr(WtPrice[WT_WINDOW]) + ' V$).';
      TL_ARCH : S := 'Cliquez sur un mur pour l''ouvrir en arche (' + NStr(WtPrice[WT_ARCH]) + ' V$).';
      TL_FENCE : S := 'Glissez pour poser une cl'#147'ture (' + NStr(WtPrice[WT_FENCE]) + ' V$ la case).';
      TL_DEMO : S := 'Glissez sur des murs pour les d'#130'molir (la moiti'#130' du prix est rendue).';
      TL_STAIRS : S := 'Escalier droit (' + NStr(STAIRPRICE) + ' V$), au rez-de-chauss'#130'e : cliquez sur la case du haut. ' +
        'Orientation : ' + IStr(ToolSub * 90) + #248' (cliquez de nouveau sur l''outil pour tourner).';
    Else
      S := '';
    End;
    Dummy := WrapAt(212, Y0 + 12, 31, 5, S, C_TEXT, 16);
    S := '';
  End;
  X := 476;
  SunkenA(X, Y0 + 4, CW - 6, Y0 + 72, C_PAPER);
  Text8(X + 4, Y0 + 8, Fit(ToolName[Tool], 20), C_TEXT);
  If S <> '' Then Text8(X + 4, Y0 + 20, Fit(S, 20), C_DKBLUE);
  If DragOn <> 0 Then
  Begin
    If BuildCost >= 0 Then Text8(X + 4, Y0 + 34, 'Co'#150't : ' + VStr(BuildCost), C_RED)
    Else Text8(X + 4, Y0 + 34, 'Rendu : ' + VStr(-BuildCost), C_GREEN);
  End;
  Text8(X + 4, Y0 + 58, 'Valeur : ' + VStr(LotValue(CurLot)), C_DIM);
  PBtn(X, Y0 + 76, CW - 6, Y0 + 92, 'Vue de ~dessus', BT_PLAN, True);
  If CurFam >= 0 Then RText(CW - 8, Y0 + 94, NStr(Fam[CurFam].Funds) + ' V$', C_MONEY);
End;

{ ---- vue de dessus : plan du terrain, noms des pieces ---- }
Procedure DrawPlan;
Var S, X0, Y0, X, Y, I, F, T, K, W, H, R, Cx, Cy, N, Bx0, By0, Bx1, By1 : LongInt; Nm : String;
Begin
  FindRooms(CurLot); BuildOcc(CurLot);
  { cadrage sur la partie batie du terrain (sols, pieces, murs), avec une
    case de marge : le plan est plus grand et les noms lisibles }
  Bx0 := LW; By0 := LH; Bx1 := -1; By1 := -1;
  For Y := 0 To LH - 1 Do
    For X := 0 To LW - 1 Do
    Begin
      I := Y * LW + X;
      If (Lot[CurLot].Flo[I] <> FL_GRASS) Or (RoomOf[I] <> 0) Or (Lot[CurLot].WX[Y * EW + X] <> WT_NONE) Or
         (Lot[CurLot].WY[Y * EW + X] <> WT_NONE) Then
      Begin
        Bx0 := MinI(Bx0, X); By0 := MinI(By0, Y); Bx1 := MaxI(Bx1, X); By1 := MaxI(By1, Y);
      End;
    End;
  If Bx1 < 0 Then Begin Bx0 := 0; By0 := 0; Bx1 := LW - 1; By1 := LH - 1; End;
  Bx0 := MaxI(0, Bx0 - 1); By0 := MaxI(0, By0 - 1); Bx1 := MinI(LW - 1, Bx1 + 1); By1 := MinI(LH - 1, By1 + 1);
  S := MinI((VH - 20) Div (By1 - By0 + 1), (VW - 16) Div (Bx1 - Bx0 + 1));
  S := Clamp(S, 8, 36);
  X0 := (VW - S * (Bx1 - Bx0 + 1)) Div 2 - Bx0 * S; Y0 := (VH - S * (By1 - By0 + 1)) Div 2 + 6 - By0 * S;
  SetClip(0, 0, VW - 1, VH - 1);
  Rect(0, 0, VW - 1, VH - 1, Col(R_GRASS, 3));
  For Y := 0 To LH - 1 Do
    For X := 0 To LW - 1 Do
    Begin
      I := Y * LW + X; F := Lot[CurLot].Flo[I];
      If (F = FL_GRASS) And (RoomOf[I] = 0) Then Continue;
      TexId := FlTex[F]; TexRamp := FlRamp[F]; TexCol := Col(TexRamp, 5);
      Rect(X0 + X * S, Y0 + Y * S, X0 + X * S + S - 1, Y0 + Y * S + S - 1, TexAt(X * 64 + 20, Y * 64 + 20));
    End;
  { grille legere }
  For X := 0 To LW Do Line(X0 + X * S, Y0, X0 + X * S, Y0 + LH * S, Col(R_GRASS, 2));
  For Y := 0 To LH Do Line(X0, Y0 + Y * S, X0 + LW * S, Y0 + Y * S, Col(R_GRASS, 2));
  { objets }
  For K := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[K].T;
    If (T = 0) Or ((ObFlags[T] And OF_WALL) <> 0) Then Continue;
    ObjDims(T, Lot[CurLot].Obj[K].R, W, H);
    X := X0 + Lot[CurLot].Obj[K].X * S; Y := Y0 + Lot[CurLot].Obj[K].Y * S;
    If (T = OB_TREE) Or (T = OB_PINE) Then Begin Disc(X + S Div 2, Y + S Div 2, S Div 2, Col(R_FOLI, 3)); Continue; End;
    If T = OB_RUG Then Begin Frame2(X + 2, Y + 2, X + W * S - 3, Y + H * S - 3, Col(R_RED, 4)); Continue; End;
    Rect(X + 2, Y + 2, X + W * S - 3, Y + H * S - 3, C_WHITE);
    Frame2(X + 2, Y + 2, X + W * S - 3, Y + H * S - 3, C_DGRAY);
    If S >= 14 Then DrawIcon(IxIcon(ObIx1[T]), X + W * S Div 2, Y + H * S Div 2);
  End;
  { murs }
  For Y := 0 To LH Do
    For X := 0 To LW - 1 Do
    Begin
      T := Lot[CurLot].WX[Y * EW + X];
      Case T Of
        WT_WALL : Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + S, Y0 + Y * S + 1, C_BLACK);
        WT_WINDOW : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + S, Y0 + Y * S + 1, C_BLACK);
          Rect(X0 + X * S + 3, Y0 + Y * S, X0 + X * S + S - 4, Y0 + Y * S, C_CYAN); End;
        WT_DOOR : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + 1, C_BLACK);
          Rect(X0 + X * S + S - 2, Y0 + Y * S - 1, X0 + X * S + S, Y0 + Y * S + 1, C_BLACK);
          Line(X0 + X * S + 2, Y0 + Y * S, X0 + X * S + S - 3, Y0 + Y * S - S + 4, Col(R_WOOD, 3)); End;
        WT_ARCH : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + 1, C_BLACK);
          Rect(X0 + X * S + S - 2, Y0 + Y * S - 1, X0 + X * S + S, Y0 + Y * S + 1, C_BLACK); End;
        WT_FENCE : Rect(X0 + X * S, Y0 + Y * S, X0 + X * S + S, Y0 + Y * S, C_WHITE);
      End;
    End;
  For Y := 0 To LH - 1 Do
    For X := 0 To LW Do
    Begin
      T := Lot[CurLot].WY[Y * EW + X];
      Case T Of
        WT_WALL : Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + S, C_BLACK);
        WT_WINDOW : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + S, C_BLACK);
          Rect(X0 + X * S, Y0 + Y * S + 3, X0 + X * S, Y0 + Y * S + S - 4, C_CYAN); End;
        WT_DOOR : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + 1, C_BLACK);
          Rect(X0 + X * S - 1, Y0 + Y * S + S - 2, X0 + X * S + 1, Y0 + Y * S + S, C_BLACK);
          Line(X0 + X * S, Y0 + Y * S + 2, X0 + X * S + S - 4, Y0 + Y * S + S - 3, Col(R_WOOD, 3)); End;
        WT_ARCH : Begin Rect(X0 + X * S - 1, Y0 + Y * S - 1, X0 + X * S + 1, Y0 + Y * S + 1, C_BLACK);
          Rect(X0 + X * S - 1, Y0 + Y * S + S - 2, X0 + X * S + 1, Y0 + Y * S + S, C_BLACK); End;
        WT_FENCE : Rect(X0 + X * S, Y0 + Y * S, X0 + X * S, Y0 + Y * S + S, C_WHITE);
      End;
    End;
  { noms des pieces (au centre de chacune) }
  For R := 1 To NRoom Do
  Begin
    Cx := 0; Cy := 0; N := 0;
    For I := 0 To NTL - 1 Do
      If RoomOf[I] = R Then Begin Cx := Cx + I Mod LW; Cy := Cy + I Div LW; Inc(N); End;
    If N = 0 Then Continue;
    Cx := X0 + (Cx * S) Div N + S Div 2; Cy := Y0 + (Cy * S) Div N + S Div 2;
    Nm := RoomName[R];
    Rect(Cx - Length(Nm) * 7 Div 2 - 2, Cy - 9, Cx + Length(Nm) * 7 Div 2 + 2, Cy + 9, C_NOTE);
    Frame2(Cx - Length(Nm) * 7 Div 2 - 2, Cy - 9, Cx + Length(Nm) * 7 Div 2 + 2, Cy + 9, C_DGRAY);
    Text8(Cx - Length(Nm) * 7 Div 2, Cy - 8, Nm, C_TEXT);
    Text8(Cx - 3 * 7, Cy + 1, Fit(IStr(N) + ' cases', 6), C_DIM);
  End;
  { rue }
  Rect(X0, Y0 + LH * S + 2, X0 + LW * S, MinI(VH - 1, Y0 + LH * S + 8), C_DGRAY);
  Text8(4, 4, 'Vue de dessus - ' + Lot[CurLot].Name + ' (' + Lot[CurLot].Adresse + ')', C_WHITE);
  For K := 0 To MAXACT - 1 Do
    If (Act[K].Used <> 0) And (Act[K].Visible <> 0) And (Act[K].Away = 0) And (Act[K].X >= 0) And (Act[K].Y >= 0) Then
    Begin
      Disc(X0 + Act[K].X * S Div QT, Y0 + Act[K].Y * S Div QT, 3, C_BLACK);
      If K = SelA Then Disc(X0 + Act[K].X * S Div QT, Y0 + Act[K].Y * S Div QT, 2, C_YELLOW)
      Else Disc(X0 + Act[K].X * S Div QT, Y0 + Act[K].Y * S Div QT, 2, C_GREEN);
    End;
  NoClip;
End;

{ ---- actions du joueur en modes Achat et Construction ---- }

{ un Viveo coince sur une case bloquee va sur la case libre la plus proche }
Procedure Unstick(A : LongInt);
Var I, R, X, Y, X0, Y0 : LongInt;
Begin
  If (Act[A].Used = 0) Or (Act[A].Away <> 0) Or (Act[A].Kind <> AK_FAM) Then Exit;
  I := ATile(A);
  If (I >= 0) And (OccT[I] = 0) Then Exit;
  If (I >= 0) And (Act[A].Z > 0) Then Exit;      { assis ou couche : dans l'objet }
  If I < 0 Then Begin X0 := LW Div 2; Y0 := LH - 1; End Else Begin X0 := I Mod LW; Y0 := I Div LW; End;
  For R := 1 To LW Do
    For Y := Y0 - R To Y0 + R Do
      For X := X0 - R To X0 + R Do
        If Walkable(X, Y) Then
        Begin
          TileC(Y * LW + X, Act[A].X, Act[A].Y);
          Exit;
        End;
End;

{ les Viveos qui utilisent ou visent l'objet O abandonnent }
Procedure ActorsOff(O : LongInt);
Var A, N : LongInt; Hit : Boolean;
Begin
  For A := 0 To MAXACT - 1 Do
  Begin
    If (Act[A].Used = 0) Or (Act[A].Kind <> AK_FAM) Then Continue;
    Hit := Act[A].UseO = O;
    For N := 0 To Act[A].NQ - 1 Do If Act[A].QO[N] = O Then Hit := True;
    If Not Hit Then Continue;
    Release(A);
    Act[A].NQ := 0; Act[A].St := 0; Act[A].Cancel := 0; Act[A].T := 0; Act[A].T2 := 0;
    Act[A].Z := 0; Act[A].Anim := AN_STAND; Act[A].Hold := 0; Act[A].PLen := 0; Act[A].PPos := 0;
    If Act[A].Partner >= 0 Then
      If (Act[A].Partner < MAXACT) And (Act[Act[A].Partner].Engaged <> 0) Then Act[Act[A].Partner].Engaged := 0;
    Act[A].Partner := -1; Act[A].Engaged := 0;
    Act[A].Moved := 1;
  End;
End;

Procedure AllUnstick;
Var A : LongInt;
Begin
  BuildOcc(CurLot);
  For A := 0 To MAXACT - 1 Do Unstick(A);
End;

{ objets muraux restes sans mur : revendus }
{ objet mural sans mur derriere lui ? }
Function WallObjBad(L, O : LongInt) : Boolean;
Var T, X, Y, R, W : LongInt;
Begin
  WallObjBad := False;
  T := Lot[L].Obj[O].T;
  If (T = 0) Or ((ObFlags[T] And OF_WALL) = 0) Then Exit;
  X := Lot[L].Obj[O].X; Y := Lot[L].Obj[O].Y; R := Lot[L].Obj[O].R;
  Case R And 3 Of
    0 : W := GetWX(L, X, Y);
    1 : W := GetWY(L, X + 1, Y);
    2 : W := GetWX(L, X, Y + 1);
  Else
    W := GetWY(L, X, Y);
  End;
  WallObjBad := W <> WT_WALL;
End;

Procedure WallObjCheck;
Var O : LongInt;
Begin
  For O := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    If WallObjBad(CurLot, O) Then
    Begin
      Charge(-SellValue(O));
      ActorsOff(O);
      DelObj(O);
    End;
  End;
End;

Procedure AchatPick(O : LongInt);
Var T : LongInt;
Begin
  T := Lot[CurLot].Obj[O].T;
  If (T = 0) Then Exit;
  If (ObFlags[T] And OF_NOSELL) <> 0 Then
  Begin
    PostNote(ObName[T] + ' : cet objet ne peut pas '#136'tre d'#130'plac'#130'.', C_RED);
    PlaySnd(SN_ERR);
    Exit;
  End;
  ActorsOff(O);
  PickO := O; PickT := T; PickX := Lot[CurLot].Obj[O].X; PickY := Lot[CurLot].Obj[O].Y;
  PickR := Lot[CurLot].Obj[O].R; PickV := Lot[CurLot].Obj[O].V;
  BuyR := PickR; BuyT := 0;
  ObjDirty(O);
  Lot[CurLot].Obj[O].T := 0;
  BuildOcc(CurLot);
  PlaySnd(SN_CLICK);
End;

{ Echap : remet l'objet en main a sa place, ou lache l'objet du catalogue }
Procedure AchatCancel;
Begin
  If PickO >= 0 Then
  Begin
    Lot[CurLot].Obj[PickO].T := PickT;
    Lot[CurLot].Obj[PickO].X := PickX; Lot[CurLot].Obj[PickO].Y := PickY; Lot[CurLot].Obj[PickO].R := PickR;
    BuildOcc(CurLot);
    ObjDirty(PickO);
    PickO := -1;
    AllUnstick;
  End
  Else BuyT := 0;
End;

Procedure AchatSell;
Var V : LongInt;
Begin
  If PickO < 0 Then Exit;
  Lot[CurLot].Obj[PickO].T := PickT;
  V := SellValue(PickO);
  Lot[CurLot].Obj[PickO].T := 0;
  Lot[CurLot].Obj[PickO].Res := 0; Lot[CurLot].Obj[PickO].Res2 := 0;
  Charge(-V);
  PostNote(ObName[PickT] + ' vendu : +' + VStr(V), C_GREEN);
  Inc(StatSold);
  PickO := -1;
  BuildOcc(CurLot);
  PlaySnd(SN_COIN);
End;

{ nombre d'objets utilisables qu'on ne peut plus atteindre depuis la rue
  (un meuble pose ne doit pas enfermer la cuisine : sinon les Viveos y
  restent coinces et manquent leur covoiturage) }
Function UnreachCount : LongInt;
Var O, T, N, K, Bad : LongInt; Ok : Boolean;
    Tl : Array[0..7] Of LongInt;
Begin
  Bad := 0;
  BuildOcc(CurLot); FindCurb;
  DistFrom(CurLot, (LH - 1) * LW + CurbX);
  For O := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    T := Lot[CurLot].Obj[O].T;
    If (T = 0) Or (ObIx1[T] = 0) Then Continue;
    If (ObFlags[T] And OF_WALL) <> 0 Then Continue;
    N := AccessTiles(O, Tl);
    Ok := False;
    For K := 0 To N - 1 Do If DistM[Tl[K]] < 999999 Then Ok := True;
    If Not Ok Then Inc(Bad);
  End;
  UnreachCount := Bad;
End;

{ clic dans la vue en mode Achat }
Procedure AchatClick(Mx, My : LongInt; Right : Boolean);
Var Tx, Ty, O, T, Id, Cx, Cy, N0, Ox, Oy, Or0 : LongInt;
Begin
  If Right Then
  Begin
    If (BuyT > 0) Or (PickO >= 0) Then BuyR := (BuyR + 1) And 3;
    Exit;
  End;
  If (BuyT > 0) Or (PickO >= 0) Then
  Begin
    If PickO >= 0 Then T := PickT Else T := BuyT;
    If Not MouseTile(Mx, My, Tx, Ty) Then Begin PlaySnd(SN_ERR); Exit; End;
    If Not CanPlace(T, Tx, Ty, BuyR) Then
    Begin
      PostNote('Impossible de poser l''objet ici.', C_RED);
      PlaySnd(SN_ERR); Exit;
    End;
    If PickO >= 0 Then
    Begin
      { l'objet deplace est hors du terrain pendant qu'on le tient : on compare avec lui a son ancienne place }
      Ox := Lot[CurLot].Obj[PickO].X; Oy := Lot[CurLot].Obj[PickO].Y; Or0 := Lot[CurLot].Obj[PickO].R;
      Lot[CurLot].Obj[PickO].T := PickT;
      N0 := UnreachCount;
      Lot[CurLot].Obj[PickO].X := Tx; Lot[CurLot].Obj[PickO].Y := Ty;
      Lot[CurLot].Obj[PickO].R := BuyR;
      If UnreachCount > N0 Then
      Begin
        Lot[CurLot].Obj[PickO].X := Ox; Lot[CurLot].Obj[PickO].Y := Oy; Lot[CurLot].Obj[PickO].R := Or0;
        Lot[CurLot].Obj[PickO].T := 0;
        BuildOcc(CurLot);
        PostNote('Impossible : l''objet bloquerait le passage.', C_RED);
        PlaySnd(SN_ERR); Exit;
      End;
      BuildOcc(CurLot);
      ObjDirty(PickO);
      PickO := -1;
      PlaySnd(SN_BUILD);
      AllUnstick;
      Exit;
    End;
    If Not Afford(ObPrice[T]) Then
    Begin
      PostNote('Fonds insuffisants pour ' + ObName[T] + '.', C_RED);
      PlaySnd(SN_ERR); Exit;
    End;
    N0 := UnreachCount;
    O := AddObj(T, Tx, Ty, BuyR);
    If O < 0 Then Begin PostNote('Le terrain est plein.', C_RED); PlaySnd(SN_ERR); Exit; End;
    If UnreachCount > N0 Then
    Begin
      DelObj(O);
      PostNote('Impossible : l''objet bloquerait le passage.', C_RED);
      PlaySnd(SN_ERR); Exit;
    End;
    If (ObFlags[T] And OF_ONTOP) <> 0 Then Lot[CurLot].Obj[O].V := 0;
    Charge(ObPrice[T]);
    Inc(StatBought);
    PlaySnd(SN_BUY);
    AllUnstick;
    Exit;
  End;
  { rien en main : prendre l'objet sous la souris }
  Cx := Mx + ViewX; Cy := My + ViewY;
  If (IdB = Nil) Or (Cx < 0) Or (Cy < 0) Or (Cx >= ZW) Or (Cy >= ZH) Then Exit;
  Id := IdB^[Cy * ZW + Cx];
  If (Id >= 1) And (Id <= 249) And (Id - 1 < Lot[CurLot].NObj) Then AchatPick(Id - 1);
End;

{ cout du trace en cours (sans l'appliquer) }
Function DragCost(Apply : Boolean) : LongInt;
Var C, X0, Y0, X1, Y1 : LongInt;
Begin
  C := 0;
  Case Tool Of
    TL_WALL : C := WallRun(DragX0, DragY0, DragX1, DragY1, WT_WALL, Apply);
    TL_FENCE : C := WallRun(DragX0, DragY0, DragX1, DragY1, WT_FENCE, Apply);
    TL_DEMO : C := WallRun(DragX0, DragY0, DragX1, DragY1, WT_NONE, Apply);
    TL_ROOM :
      Begin
        X0 := MinI(DragX0, DragX1); Y0 := MinI(DragY0, DragY1);
        X1 := MaxI(DragX0, DragX1); Y1 := MaxI(DragY0, DragY1);
        If (X1 > X0) And (Y1 > Y0) Then
        Begin
          C := WallRun(X0, Y0, X1, Y0, WT_WALL, Apply) + WallRun(X0, Y1, X1, Y1, WT_WALL, Apply) +
               WallRun(X0, Y0, X0, Y1, WT_WALL, Apply) + WallRun(X1, Y0, X1, Y1, WT_WALL, Apply);
        End;
      End;
    TL_FLOOR : C := FloorRect(DragX0, DragY0, DragX1, DragY1, ToolSub, Apply);
  End;
  DragCost := C;
End;

{ escalier droit (phase 2b) : un seul par terrain, pose au rez-de-chaussee ;
  a l'etage, la tremie est videe et le palier recoit un plancher. Ui :
  messages et sons (faux pour les essais) }
Function PlaceStairs(X, Y, R : LongInt; Ui : Boolean) : Boolean;
Var O, N0, B, H, K, W, Hh, I, J, Lf : LongInt;
Begin
  PlaceStairs := False;
  If CurLot < 0 Then Exit;
  If ViewLv <> 0 Then
  Begin
    If Ui Then Begin PostNote('L''escalier se pose au rez-de-chauss'#130'e (touche Fin).', C_RED); PlaySnd(SN_ERR); End;
    Exit;
  End;
  If Up[CurLot].StOk <> 0 Then
  Begin
    If Ui Then Begin PostNote('Ce terrain a d'#130'j'#133' un escalier.', C_RED); PlaySnd(SN_ERR); End;
    Exit;
  End;
  ObjDims(OB_STAIRS, R, W, Hh);
  If Not CanPlace(OB_STAIRS, X, Y, R) Then
  Begin
    If Ui Then Begin PostNote('Pas de place pour l''escalier ici.', C_RED); PlaySnd(SN_ERR); End;
    Exit;
  End;
  If Not Afford(STAIRPRICE) Then
  Begin
    If Ui Then Begin PostNote('Fonds insuffisants pour l''escalier.', C_RED); PlaySnd(SN_ERR); End;
    Exit;
  End;
  N0 := UnreachCount;
  O := AddObj(OB_STAIRS, X, Y, R);
  If O < 0 Then Exit;
  BuildOcc(CurLot);
  If Not StairEnds(CurLot, B, H) Or (OccT[B] <> 0) Or (UnreachCount > N0) Then
  Begin
    DelObj(O); BuildOcc(CurLot);
    If Ui Then Begin PostNote('Impossible : il faut une case libre au pied de l''escalier.', C_RED); PlaySnd(SN_ERR); End;
    Exit;
  End;
  Charge(STAIRPRICE);
  { etage : tremie (vide au-dessus des marches) et palier }
  Lf := Lot[CurLot].Flo[H];
  If Lf = 0 Then Lf := 1;
  SwLevel(1);
  For J := Y To Y + Hh - 1 Do
    For I := X To X + W - 1 Do
      If TileOk(I, J) Then Lot[CurLot].Flo[J * LW + I] := 0;
  If Lot[CurLot].Flo[H] = 0 Then Lot[CurLot].Flo[H] := Lf;
  BuildOcc(CurLot); FindRooms(CurLot);
  SwLevel(0);
  AfterBuild;
  BgFull := True;
  PlaceStairs := True;
  If Ui Then
  Begin
    PostNote('Escalier pos'#130' : Origine pour voir l'''#130'tage et y construire.', C_TEXT);
    PlaySnd(SN_BUILD);
  End;
End;

Procedure ConstrDown(Mx, My : LongInt);
Var Ex, Ey, C, Tp : LongInt; Hz : Boolean;
Begin
  Case Tool Of
    TL_WALL, TL_ROOM, TL_FENCE, TL_DEMO :
      Begin
        MouseVertex(Mx, My, DragX0, DragY0);
        DragX1 := DragX0; DragY1 := DragY0; DragOn := 1; BuildCost := 0;
      End;
    TL_FLOOR :
      Begin
        If Not MouseTile(Mx, My, DragX0, DragY0) Then Exit;
        DragX1 := DragX0; DragY1 := DragY0; DragOn := 1; BuildCost := DragCost(False);
      End;
    TL_DOOR, TL_WINDOW, TL_ARCH :
      Begin
        If Not MouseEdge(Mx, My, Ex, Ey, Hz) Then Exit;
        If Tool = TL_DOOR Then Tp := WT_DOOR Else If Tool = TL_WINDOW Then Tp := WT_WINDOW Else Tp := WT_ARCH;
        C := SetOpening(Ex, Ey, Hz, Tp, False);
        If C < 0 Then Begin PostNote('Il faut un mur pour cela.', C_RED); PlaySnd(SN_ERR); Exit; End;
        If Not Afford(C) Then Begin PostNote('Fonds insuffisants.', C_RED); PlaySnd(SN_ERR); Exit; End;
        Dummy := SetOpening(Ex, Ey, Hz, Tp, True);
        Charge(C);
        WallObjCheck;
        AfterBuild;
        PlaySnd(SN_BUILD);
      End;
    TL_STAIRS :
      Begin
        If Not MouseTile(Mx, My, Ex, Ey) Then Exit;
        PlaceStairs(Ex, Ey, ToolSub, True);
      End;
    TL_PAPER :
      Begin
        If Not MouseTile(Mx, My, Ex, Ey) Then Exit;
        C := PaintRoom(Ex, Ey, ToolSub, False);
        If C <= 0 Then Begin PostNote('Aucun mur '#133' rev'#136'tir ici.', C_RED); PlaySnd(SN_ERR); Exit; End;
        If Not Afford(C) Then Begin PostNote('Fonds insuffisants.', C_RED); PlaySnd(SN_ERR); Exit; End;
        Dummy := PaintRoom(Ex, Ey, ToolSub, True);
        Charge(C);
        BgFull := True;
        PlaySnd(SN_BUILD);
      End;
  End;
End;

Procedure ConstrMove(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  If DragOn = 0 Then Exit;
  If Tool = TL_FLOOR Then
  Begin
    If MouseTile(Mx, My, X, Y) Then Begin DragX1 := X; DragY1 := Y; End;
  End
  Else
  Begin
    MouseVertex(Mx, My, X, Y);
    If Tool <> TL_ROOM Then
      If AbsI(X - DragX0) >= AbsI(Y - DragY0) Then Y := DragY0 Else X := DragX0;
    DragX1 := X; DragY1 := Y;
  End;
  BuildCost := DragCost(False);
End;

Procedure ConstrUp;
Var C : LongInt;
Begin
  If DragOn = 0 Then Exit;
  DragOn := 0;
  C := DragCost(False);
  If (C = 0) And (Tool <> TL_DEMO) Then Exit;
  If (C > 0) And Not Afford(C) Then
  Begin
    PostNote('Fonds insuffisants (' + VStr(C) + ').', C_RED);
    PlaySnd(SN_ERR); Exit;
  End;
  Dummy := DragCost(True);
  Charge(C);
  Inc(StatBuilt);
  If Tool = TL_FLOOR Then
  Begin
    DirtyTiles(MinI(DragX0, DragX1) - 1, MinI(DragY0, DragY1) - 1, MaxI(DragX0, DragX1) + 1, MaxI(DragY0, DragY1) + 1);
    PlaySnd(SN_BUILD);
  End
  Else
  Begin
    WallObjCheck;
    AfterBuild;
    If Tool = TL_DEMO Then PlaySnd(SN_DEMO) Else PlaySnd(SN_BUILD);
  End;
  AllUnstick;
End;

{ ==================================================================== }
{ Partie 19 : creation de Viveo et de famille, budget, finances          }
{ ==================================================================== }
{ L'ecran de creation suit des etapes numerotees : 1 Corps et visage,
  2 Cheveux, 3 Personnalite (signe, aspiration, biographie), 4 Vetements,
  puis Valider. Au centre : le grand portrait du visage et l'apercu en
  pied (ou la roue du zodiaque a l'etape 3). La personnalite se regle sur
  cinq lignes de dix cases (25 points a repartir) ; choisir un signe sur
  la roue pose son profil. La famille compte jusqu'a huit membres ; il
  faut au moins un adulte. A la validation, la famille recoit 20 000 V$
  (ecran du budget de depart) et va s'installer depuis le Quartier. }

Const
  CR_STEP0 = 1000; CR_MEM0 = 1010; CR_ADDA = 1020; CR_ADDC = 1021; CR_DEL = 1022; CR_SEX0 = 1030;
  CR_AGE0 = 1035; CR_SKIN0 = 1040; CR_EYE0 = 1045; CR_FACE0 = 1050; CR_ACC0 = 1055; CR_PRE0 = 1060;
  CR_MORE = 1068; CR_HC0 = 1070; CR_HS0 = 1080; CR_BOX0 = 1100; CR_SIGN0 = 1160; CR_ASP0 = 1175;
  CR_RESET = 1182; CR_TS0 = 1185; CR_TC0 = 1190; CR_BS0 = 1205; CR_BC0 = 1210; CR_RAND = 1230;
  CR_OK = 1231; CR_CANCEL = 1232; CR_FFIRST = 1233; CR_FFAM = 1234; CR_FBIO = 1235; CR_TURN = 1236;
  CR_EYEB0 = 1240; CR_HET = 1252; CR_MK0 = 1253; CR_BAL = 1261;
  { coiffures proposees au hasard : femmes (du volume, jamais rase), hommes }
  HairF : Array[0..7] Of LongInt = (1, 7, 8, 2, 13, 9, 14, 16);
  HairM : Array[0..4] Of LongInt = (0, 6, 18, 19, 5);
  MkName : Array[0..7] Of String[10] = ('Aucun', 'Naturel', 'Bleu', 'Vert', 'Violet', 'Charbon', 'Trait', 'Corail');
  NFIRST = 16; NLAST = 16;
  FirstM : Array[0..NFIRST - 1] Of String[12] = ('Mathieu', 'Olivier', 'Gabriel', 'Samuel', 'Antoine', 'Nicolas',
    'Julien', 'Hugo', 'Thomas', 'Benoit', 'Louis', 'Alexis', 'Rapha'#130'l', 'Vincent', 'Simon', 'Marc');
  FirstF : Array[0..NFIRST - 1] Of String[12] = ('Camille', 'Chlo'#130, 'Emma', 'Juliette', 'Marie', 'Ana'#139's',
    'Sarah', 'Florence', 'Rosalie', 'Audrey', 'Laurence', 'Zo'#130, 'Isabelle', 'Charlotte', 'Ariane', 'Nadia');
  LastNm : Array[0..NLAST - 1] Of String[12] = ('Fortin', 'Gauthier', 'Pelletier', 'Morin', 'Leblanc', 'Roy',
    'Caron', 'Dubois', 'Girard', 'Ouellet', 'Bergeron', 'Lefebvre', 'Fournier', 'Simard', 'Paquette', 'Lemieux');
  StepName : Array[0..3] Of String[20] = ('Corps et visage', 'Cheveux', 'Personnalit'#130, 'V'#136'tements');
  AccName : Array[0..4] Of String[10] = ('Aucun', 'Casquette', 'Lunettes', 'Barbe', 'Chapeau');
  CrAgeSt : Array[0..3] Of LongInt = (AG_ENFANT, AG_ADO, AG_ADULTE, AG_AINE);
  CrAgeNm : Array[0..3] Of String[8] = ('Enfant', 'Ado', 'Adulte', 'A'#140'n'#130);
  WHR = 78;                          { rayon de la roue du zodiaque }

Var
  CrN, CrSel, CrStep, CrFocus, CrSeed, CrTurn, CrBack : LongInt;
  CrP : Array[0..7] Of TPerson;
  CrBio : Array[0..7] Of String[60];
  CrFamName : String[23];
  CrMsg : String[60];
  PerBio : Array[0..MAXP - 1] Of String[60];
  WheelMap : Array[0..(2 * WHR + 1) * (2 * WHR + 1) - 1] Of Byte;
  WheelOk : LongInt;
  SelFam, SelLot : LongInt;          { famille et terrain choisis au quartier }

Function CrPoints(I : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To NPERS - 1 Do S := S + CrP[I].Pers[K];
  CrPoints := S;
End;

{ signe le plus proche d'un profil de personnalite }
Function NearSign(Var Pp : TPerson) : LongInt;
Var G, K, D, B, Bd : LongInt;
Begin
  B := 0; Bd := 9999;
  For G := 0 To NSIGN - 1 Do
  Begin
    D := 0;
    For K := 0 To NPERS - 1 Do D := D + AbsI(Pp.Pers[K] - SignPers[G, K]);
    If D < Bd Then Begin Bd := D; B := G; End;
  End;
  NearSign := B;
End;

Procedure CrSetSign(I, G : LongInt);
Var K : LongInt;
Begin
  CrP[I].Sign := G;
  For K := 0 To NPERS - 1 Do CrP[I].Pers[K] := SignPers[G, K];
End;

{ un Viveo au hasard (garde le sexe et l'age si Keep) }
Procedure CrRandom(I : LongInt; Keep : Boolean);
Var Sx, St : LongInt;
Begin
  Sx := CrP[I].Sex; St := CrP[I].Stage;
  If Not Keep Then Begin Sx := Rnd(2); St := AG_ADULTE; End;
  CrP[I].Used := 1; CrP[I].Alive := 1;
  CrP[I].Sex := Sx; CrP[I].Stage := St;
  CrP[I].Skin := Rnd(NSKIN); CrP[I].Eyes := Rnd(NEYES); CrP[I].Face := Rnd(NFACES); CrP[I].Feat := Rnd(256);
  CrP[I].Hair := Rnd(NHAIRC);
  If (CrP[I].Hair = 4) Or (CrP[I].Hair = 5) Then CrP[I].Hair := 1 + Rnd(2);
  If St = AG_AINE Then CrP[I].Hair := 4 + Rnd(2);
  If Sx = 0 Then
  Begin
    CrP[I].HairS := HairF[Rnd(8)]; CrP[I].TopS := Rnd(3); CrP[I].BotS := Rnd(3);
    If CrP[I].TopS = 2 Then CrP[I].BotS := 2;
    CrP[I].First := FirstF[Rnd(NFIRST)];
    CrP[I].Spare := 0;
    If Rnd(4) = 0 Then CrP[I].Spare := AC_GLASS;
  End
  Else
  Begin
    CrP[I].HairS := HairM[Rnd(5)];
    CrP[I].TopS := Rnd(2) * 3; If Rnd(3) = 0 Then CrP[I].TopS := 1;
    CrP[I].BotS := Rnd(2);
    CrP[I].First := FirstM[Rnd(NFIRST)];
    CrP[I].Spare := 0;
    Case Rnd(6) Of 0 : CrP[I].Spare := AC_GLASS; 1 : CrP[I].Spare := AC_BEARD; 2 : CrP[I].Spare := AC_CAP; End;
  End;
  CrP[I].Top := Rnd(NCLOTH); CrP[I].Bot := Rnd(NCLOTH);
  If CrP[I].Bot = CrP[I].Top Then CrP[I].Bot := (CrP[I].Top + 9) Mod NCLOTH;
  CrSetSign(I, Rnd(NSIGN));
  If St <= AG_ENFANT Then CrP[I].Asp := A_GRANDIR Else CrP[I].Asp := Rnd(NASP - 1);
  CrP[I].Last := CrFamName;
  CrBio[I] := '';
End;

Procedure CrAdd(St : LongInt);
Begin
  If CrN >= 8 Then Exit;
  FillChar(CrP[CrN], SizeOf(TPerson), 0);
  CrP[CrN].Sex := Rnd(2); CrP[CrN].Stage := St;
  CrRandom(CrN, True);
  CrSel := CrN;
  Inc(CrN);
End;

Procedure CrInit;
Begin
  CrN := 0; CrSel := 0; CrStep := 0; CrFocus := 0; CrSeed := Rnd(1000); CrTurn := 0; CrMsg := '';
  CrFamName := LastNm[Rnd(NLAST)];
  CrAdd(AG_ADULTE);
  CrBack := Mode;
End;

Procedure CrDel;
Var K : LongInt;
Begin
  If CrN <= 1 Then Exit;
  For K := CrSel To CrN - 2 Do Begin CrP[K] := CrP[K + 1]; CrBio[K] := CrBio[K + 1]; End;
  Dec(CrN);
  If CrSel >= CrN Then CrSel := CrN - 1;
End;

{ verification ; rend un message vide si tout va bien }
Function CrCheck : String;
Var K, A : LongInt;
Begin
  CrCheck := '';
  A := 0;
  If Length(CrFamName) = 0 Then Begin CrCheck := 'Donnez un nom '#133' la famille.'; Exit; End;
  For K := 0 To CrN - 1 Do
  Begin
    If Length(CrP[K].First) = 0 Then Begin CrCheck := 'Un membre n''a pas de pr'#130'nom.'; Exit; End;
    If CrPoints(K) <> 25 Then Begin CrCheck := CrP[K].First + ' : la personnalit'#130' doit compter 25 points.'; Exit; End;
    If CrP[K].Stage >= AG_ADULTE Then Inc(A);
  End;
  If A = 0 Then CrCheck := 'Il faut au moins un adulte dans la famille.';
End;

{ creation de la famille ; rend son numero ou -1 }
Function CrCommit : LongInt;
Var F, K, P, J : LongInt; Ids : Array[0..7] Of LongInt;
Begin
  CrCommit := -1;
  F := NewFam(CrFamName, -1, 20000);
  If F < 0 Then Begin CrMsg := 'Trop de familles dans le quartier.'; Exit; End;
  For K := 0 To CrN - 1 Do
  Begin
    P := NewPerson(CrP[K].First, CrFamName, CrP[K].Sex, CrP[K].Stage, CrP[K].Skin, CrP[K].Hair, CrP[K].HairS,
      CrP[K].Eyes, CrP[K].Top, CrP[K].TopS, CrP[K].Bot, CrP[K].BotS, CrP[K].Sign, CrP[K].Asp);
    Ids[K] := P;
    If P < 0 Then Continue;
    Per[P].Face := CrP[K].Face; Per[P].Feat := CrP[K].Feat; Per[P].Spare := CrP[K].Spare; Per[P].Fam := F;
    For J := 0 To NPERS - 1 Do Per[P].Pers[J] := CrP[K].Pers[J];
    If (CrP[K].Stage = AG_ENFANT) Or (CrP[K].Stage = AG_ADO) Then SetJob(P, CA_ECOLE, CrP[K].Stage - AG_ENFANT);
    PerBio[P] := CrBio[K];
    AddMemory(P, ME_MOVE, -1);
  End;
  For K := 0 To CrN - 1 Do
    For J := K + 1 To CrN - 1 Do
      If (Ids[K] >= 0) And (Ids[J] >= 0) Then SetRel(Ids[K], Ids[J], 45, 30);
  CrCommit := F;
End;

{ angle (degres 0..359) du vecteur (X, Y) compte depuis l'axe Y, dans le
  sens de X (sens des aiguilles d'une montre a l'ecran) }
Function AngDeg(X, Y : LongInt) : LongInt;
Var R : Real; A : LongInt;
Begin
  If (X = 0) And (Y = 0) Then Begin AngDeg := 0; Exit; End;
  If Y = 0 Then
  Begin
    If X > 0 Then AngDeg := 90 Else AngDeg := 270;
    Exit;
  End;
  R := ArcTan(X / Y) * 180 / Pi;
  A := Round(R);
  If Y < 0 Then A := A + 180;
  If A < 0 Then A := A + 360;
  AngDeg := A Mod 360;
End;

{ roue du zodiaque : carte des secteurs (une fois) }
Procedure MakeWheel;
Var X, Y, D2, A, S : LongInt;
Begin
  For Y := -WHR To WHR Do
    For X := -WHR To WHR Do
    Begin
      D2 := X * X + Y * Y;
      S := 255;
      If D2 <= WHR * WHR Then
      Begin
        If D2 < 26 * 26 Then S := 254
        Else
        Begin
          { angle depuis le haut, sens des aiguilles d'une montre }
          A := AngDeg(X, -Y);
          S := ((A + 15) Div 30) Mod 12;
        End;
      End;
      WheelMap[(Y + WHR) * (2 * WHR + 1) + X + WHR] := S;
    End;
  WheelOk := 1;
End;

Procedure DrawWheel(Cx, Cy, Sel : LongInt);
Var X, Y, S, C, K, Ax, Ay, Rr : LongInt; Row : LongInt;
Begin
  If WheelOk = 0 Then MakeWheel;
  For Y := -WHR To WHR Do
  Begin
    Row := (Y + WHR) * (2 * WHR + 1) + WHR;
    For X := -WHR To WHR Do
    Begin
      S := WheelMap[Row + X];
      If S = 255 Then Continue;
      If S = 254 Then C := Col(R_GOLD, 6)
      Else If S = Sel Then C := C_SEL
      Else If (S And 1) = 0 Then C := Col(R_GLASS, 6) Else C := Col(R_GLASS, 5);
      Pix(Cx + X, Cy + Y, C);
    End;
  End;
  Ring(Cx, Cy, WHR, C_DGRAY); Ring(Cx, Cy, 26, C_DGRAY);
  For K := 0 To 11 Do
  Begin
    { rayons entre les secteurs }
    Ax := (ISin((K * 30 + 15) * 1024 Div 360) * WHR) Div 16384;
    Ay := -(ICos((K * 30 + 15) * 1024 Div 360) * WHR) Div 16384;
    Line(Cx + Ax * 26 Div WHR, Cy + Ay * 26 Div WHR, Cx + Ax, Cy + Ay, C_DGRAY);
    { nom abrege du signe }
    Rr := 53;
    Ax := (ISin((K * 30) * 1024 Div 360) * Rr) Div 16384;
    Ay := -(ICos((K * 30) * 1024 Div 360) * Rr) Div 16384;
    If K = Sel Then C := C_WHITE Else C := C_TEXT;
    Text8(Cx + Ax - 10, Cy + Ay - 4, Copy(SignName[K], 1, 3), C);
  End;
  DrawIcon(IC_STAR, Cx, Cy);
End;

{ case d'un echantillon de couleur }
Procedure Swatch(X, Y, W, C : LongInt; Sel : Boolean; Id : LongInt);
Begin
  Rect(X, Y, X + W - 1, Y + W - 1, C);
  If Sel Then
  Begin
    Frame2(X - 2, Y - 2, X + W + 1, Y + W + 1, C_BLACK);
    Frame2(X - 3, Y - 3, X + W + 2, Y + W + 2, C_YELLOW);
  End
  Else Bevel(X - 1, Y - 1, X + W, Y + W, C_DGRAY, C_WHITE);
  BtAdd(X - 2, Y - 2, X + W + 1, Y + W + 1, Id);
End;

Procedure Radio(X, Y : LongInt; S : String; On : Boolean; Id : LongInt);
Begin
  RadioMark(X, Y, On);
  Text8(X + 16, Y + 3, S, C_TEXT);
  BtAdd(X, Y, X + 16 + Length(S) * 7, Y + 12, Id);
End;

{ apercu de corps entier (pose debout, tourne selon CrTurn) }
Procedure FullBody(Var Lk : TLook; X, Y, Turn, Md : LongInt);
Var Ht, E : LongInt;
Begin
  { apercu en pied (rendu modele, garde en cache) ; X, Y : point entre les
    pieds ; la zone de coupe de l'appelant est respectee }
  Target(Scr, ScrW, ScrH, 1);
  Case Lk.Stage Of
    AG_BEBE : Ht := 64;
    AG_BAMBIN : Ht := 84;
    AG_ENFANT : Ht := 112;
    AG_ADO : Ht := 146;
    AG_AINE : Ht := 152;
  Else
    Ht := 158;
  End;
  Oval(X, Y, Ht Div 6, Ht Div 28 + 2, Col(R_GLASS, 3));
  If (RBf = Nil) Or (RcPool = Nil) Then Exit;
  E := RCacheGet(Lk, 1, Ht, Turn, Md);
  If E >= 0 Then RBlitC(E, X - RcW[E] Div 2, Y - RcH[E] + 4, False)
  Else
  Begin
    { silhouette d'attente }
    Oval(X, Y - (Ht * 88) Div 100, Ht Div 14, Ht Div 12, Col(R_GLASS, 4));
    Rect(X - Ht Div 9, Y - (Ht * 78) Div 100, X + Ht Div 9, Y - (Ht * 45) Div 100, Col(R_GLASS, 4));
    Rect(X - Ht Div 12, Y - (Ht * 45) Div 100, X + Ht Div 12, Y - 2, Col(R_GLASS, 4));
  End;
End;

Procedure CrLook(Var Pp : TPerson; Var Lk : TLook);
Begin
  Lk.Sex := Pp.Sex; Lk.Stage := Pp.Stage; Lk.Skin := Pp.Skin; Lk.Hair := Pp.Hair; Lk.HairS := Pp.HairS;
  Lk.Eyes := Pp.Eyes; Lk.Face := Pp.Face; Lk.Top := Pp.Top; Lk.TopS := Pp.TopS; Lk.Bot := Pp.Bot;
  Lk.BotS := Pp.BotS; Lk.Acc := Pp.Spare; Lk.Uni := -1; Lk.Feat := Pp.Feat; Lk.Preg := 0;
End;

{ visage propose n (variete de portraits) }
Procedure CrPreset(N : LongInt; Var Pp : TPerson);
Begin
  Pp.Skin := Hash(CrSeed, N, 1) Mod NSKIN;
  Pp.Face := Hash(CrSeed, N, 3) Mod NFACES;
  Pp.Feat := Hash(CrSeed, N, 7) And 255;
  Pp.Hair := Hash(CrSeed, N, 4) Mod NHAIRC;
  If (Pp.Stage < AG_AINE) And ((Pp.Hair = 4) Or (Pp.Hair = 5)) Then Pp.Hair := 6;
  If Pp.Sex = 0 Then Pp.HairS := HairF[Hash(CrSeed, N, 5) Mod 8] Else Pp.HairS := HairM[Hash(CrSeed, N, 5) Mod 5];
  { couleurs d'yeux : les douze ; un peu de maquillage pour certaines femmes }
  Pp.Eyes := Hash(CrSeed, N, 2) Mod NEYES;
  If (Pp.Sex = 0) And (Pp.Stage >= AG_ADO) And (Hash(CrSeed, N, 9) Mod 3 = 0) Then Pp.Eyes := Pp.Eyes + (1 + Hash(CrSeed, N, 10) Mod 7) * 32;
  Case Hash(CrSeed, N, 6) Mod 7 Of
    0 : Pp.Spare := AC_GLASS;
    1 : If (Pp.Sex <> 0) And (Pp.Stage > AG_ENFANT) Then Pp.Spare := AC_BEARD Else Pp.Spare := AC_NONE;
  Else
    Pp.Spare := AC_NONE;
  End;
End;

Procedure DrawCreate;
Var X0, Y0, K, X, Y, I, C, Pts, N, J, Kk : LongInt; Lk : TLook; Tp : TPerson; S : String;
Begin
  Rect(0, 0, CW - 1, CH - 1, Col(R_GLASS, 4));
  X0 := MaxI(0, (CW - 632) Div 2); Y0 := MaxI(0, (CH - 410) Div 2);
  WinFrame(X0, Y0, X0 + 631, Y0 + 409, 'Cr'#130'ation de Viv'#130'o - Famille ' + CrFamName);
  I := CrSel;
  { --- colonne de gauche : etapes, famille --- }
  For K := 0 To 3 Do
  Begin
    Y := Y0 + 28 + K * 24;
    ButtonFace(X0 + 8, Y, X0 + 150, Y + 21, K = CrStep);
    If K = CrStep Then Rect(X0 + 10, Y + 2, X0 + 148, Y + 19, C_SEL);
    Disc(X0 + 20, Y + 10, 7, C_DKBLUE);
    Text8(X0 + 17, Y + 7, IStr(K + 1), C_WHITE);
    If K = CrStep Then Text8(X0 + 32, Y + 7, StepName[K], C_WHITE) Else Text8(X0 + 32, Y + 7, StepName[K], C_TEXT);
    BtAdd(X0 + 8, Y, X0 + 150, Y + 21, CR_STEP0 + K);
  End;
  Text8(X0 + 8, Y0 + 130, 'Nom de famille :', C_TEXT);
  EditField(X0 + 9, Y0 + 142, X0 + 150, CrFamName, CrFocus = 2, (Blink And 16) <> 0);
  BtAdd(X0 + 9, Y0 + 142, X0 + 150, Y0 + 159, CR_FFAM);
  Text8(X0 + 8, Y0 + 168, 'Membres (' + IStr(CrN) + '/8) :', C_TEXT);
  For K := 0 To 7 Do
  Begin
    X := X0 + 9 + (K Mod 4) * 36; Y := Y0 + 180 + (K Div 4) * 38;
    If K < CrN Then
    Begin
      CrLook(CrP[K], Lk);
      DrawPortrait(Lk, X, Y, 32, 70);
      If K = CrSel Then Begin Frame2(X - 2, Y - 2, X + 33, Y + 33, C_YELLOW); Frame2(X - 3, Y - 3, X + 34, Y + 34, C_BLACK); End
      Else Frame2(X - 1, Y - 1, X + 32, Y + 32, C_DGRAY);
      BtAdd(X, Y, X + 31, Y + 31, CR_MEM0 + K);
    End
    Else SunkenA(X, Y, X + 31, Y + 31, C_LGRAY);
  End;
  PBtn(X0 + 8, Y0 + 260, X0 + 76, Y0 + 278, '+ Adulte', CR_ADDA, CrN < 8);
  PBtn(X0 + 80, Y0 + 260, X0 + 150, Y0 + 278, '+ Enfant', CR_ADDC, CrN < 8);
  PBtn(X0 + 8, Y0 + 282, X0 + 150, Y0 + 300, 'Retirer ce membre', CR_DEL, CrN > 1);
  { resume du membre choisi }
  SunkenA(X0 + 8, Y0 + 306, X0 + 150, Y0 + 380, C_PAPER);
  Text8(X0 + 12, Y0 + 310, Fit(CrP[I].First + ' ' + CrFamName, 19), C_TEXT);
  Text8(X0 + 12, Y0 + 321, CrAgeNm[MaxI(0, CrP[I].Stage - AG_ENFANT)] + ', ' + SignName[CrP[I].Sign Mod NSIGN], C_DIM);
  Text8(X0 + 12, Y0 + 332, 'Aspiration : ' + Fit(AspName[CrP[I].Asp Mod NASP], 7), C_DIM);
  Pts := CrPoints(I);
  If Pts = 25 Then Text8(X0 + 12, Y0 + 343, 'Personnalit'#130' : OK', C_GREEN)
  Else Text8(X0 + 12, Y0 + 343, 'Personnalit'#130' : ' + IStr(Pts) + '/25', C_RED);
  If CrMsg <> '' Then Dummy := WrapAt(X0 + 12, Y0 + 356, 19, 2, CrMsg, C_RED, 10);
  { --- colonne du milieu : portrait, prenom, apercu --- }
  CrLook(CrP[I], Lk);
  SunkenA(X0 + 160, Y0 + 26, X0 + 328, Y0 + 162, -1);
  DrawPortrait(Lk, X0 + 178, Y0 + 28, 132, 75);
  Text8(X0 + 160, Y0 + 172, 'Pr'#130'nom :', C_TEXT);
  EditField(X0 + 220, Y0 + 167, X0 + 328, CrP[I].First, CrFocus = 1, (Blink And 16) <> 0);
  BtAdd(X0 + 220, Y0 + 167, X0 + 328, Y0 + 184, CR_FFIRST);
  SunkenA(X0 + 160, Y0 + 192, X0 + 328, Y0 + 380, Col(R_GLASS, 7));
  If CrStep = 2 Then
  Begin
    DrawWheel(X0 + 244, Y0 + 276, NearSign(CrP[I]));
    BtAdd(X0 + 244 - WHR, Y0 + 276 - WHR, X0 + 244 + WHR, Y0 + 276 + WHR, CR_SIGN0);
    CText(X0 + 244, Y0 + 358, SignName[NearSign(CrP[I])], C_DKBLUE);
  End
  Else
  Begin
    SetClip(X0 + 161, Y0 + 193, X0 + 327, Y0 + 379);
    FullBody(Lk, X0 + 244, Y0 + 368, CrTurn, 75);
    NoClip;
    ArrowButton(X0 + 164, Y0 + 360, X0 + 180, Y0 + 376, 2, True); BtAdd(X0 + 164, Y0 + 360, X0 + 180, Y0 + 376, CR_TURN);
    ArrowButton(X0 + 308, Y0 + 360, X0 + 324, Y0 + 376, 3, True); BtAdd(X0 + 308, Y0 + 360, X0 + 324, Y0 + 376, CR_TURN + 1);
    Text8(X0 + 164, Y0 + 196, 'Aper'#135'u en pied', C_DIM);
  End;
  { --- colonne de droite : editeur de l'etape --- }
  X := X0 + 338;
  SunkenA(X, Y0 + 26, X0 + 624, Y0 + 380, C_GRAY);
  Case CrStep Of
    0 :
      Begin
        Text8(X + 6, Y0 + 32, 'Sexe', C_DKBLUE);
        Radio(X + 70, Y0 + 30, 'Femme', CrP[I].Sex = 0, CR_SEX0);
        Radio(X + 150, Y0 + 30, 'Homme', CrP[I].Sex = 1, CR_SEX0 + 1);
        Text8(X + 6, Y0 + 52, #131'ge', C_DKBLUE);
        For K := 0 To 3 Do Radio(X + 70 + (K Mod 2) * 80, Y0 + 50 + (K Div 2) * 16, CrAgeNm[K], CrP[I].Stage = CrAgeSt[K], CR_AGE0 + K);
        Text8(X + 6, Y0 + 92, 'Peau', C_DKBLUE);
        For K := 0 To NSKIN - 1 Do Swatch(X + 70 + K * 30, Y0 + 88, 20, Col(SkinR[K], 5), CrP[I].Skin = K, CR_SKIN0 + K);
        Text8(X + 6, Y0 + 118, 'Yeux', C_DKBLUE);
        { douze couleurs d'iris (deux rangees) et l'heterochromie }
        For K := 0 To NEYES - 1 Do
        Begin
          C := X + 62 + (K Mod 6) * 22; Y := Y0 + 110 + (K Div 6) * 19;
          Swatch(C, Y, 15, C_WHITE, (CrP[I].Eyes And 15) = K, CR_EYEB0 + K);
          Disc(C + 7, Y + 7, 6, EyeCol(K));
          Disc(C + 7, Y + 7, 2, C_BLACK);
          Pix(C + 5, Y + 5, C_WHITE);
        End;
        RadioMark(X + 200, Y0 + 112, (CrP[I].Eyes And 16) <> 0);
        Text8(X + 216, Y0 + 115, 'Deux', C_TEXT);
        Text8(X + 216, Y0 + 127, 'couleurs', C_TEXT);
        BtAdd(X + 200, Y0 + 110, X + 284, Y0 + 138, CR_HET);
        Text8(X + 6, Y0 + 152, 'Visage', C_DKBLUE);
        { huit formes : fleches precedente / suivante }
        ArrowButton(X + 70, Y0 + 148, X + 86, Y0 + 164, 2, True); BtAdd(X + 70, Y0 + 148, X + 86, Y0 + 164, CR_FACE0);
        Rect(X + 90, Y0 + 148, X + 200, Y0 + 164, C_WHITE);
        Frame2(X + 89, Y0 + 147, X + 201, Y0 + 165, C_DGRAY);
        CText(X + 145, Y0 + 151, FaceName[CrP[I].Face Mod NFACES], C_TEXT);
        ArrowButton(X + 204, Y0 + 148, X + 220, Y0 + 164, 3, True); BtAdd(X + 204, Y0 + 148, X + 220, Y0 + 164, CR_FACE0 + 1);
        Text8(X + 6, Y0 + 174, 'D'#130'tail', C_DKBLUE);
        For K := 0 To 4 Do
          If (K = AC_BEARD) And ((CrP[I].Sex = 0) Or (CrP[I].Stage <= AG_ENFANT)) Then
          Begin
            { pas de barbe pour une femme ni pour un enfant : choix grise }
            Text8(X + 58 + (K Mod 3) * 68 + 16, Y0 + 175 + (K Div 3) * 16, AccName[K], C_DGRAY);
          End
          Else Radio(X + 58 + (K Mod 3) * 68 + Ord(K Mod 3 = 2) * 12, Y0 + 172 + (K Div 3) * 16, AccName[K], CrP[I].Spare = K, CR_ACC0 + K);
        Text8(X + 6, Y0 + 212, 'Visages propos'#130's (clic : appliquer)', C_DKBLUE);
        For K := 0 To 7 Do
        Begin
          Tp := CrP[I];
          CrPreset(K, Tp);
          CrLook(Tp, Lk);
          C := X + 8 + (K Mod 4) * 68; Y := Y0 + 226 + (K Div 4) * 66;
          DrawPortrait(Lk, C, Y, 60, 70);
          Frame2(C - 1, Y - 1, C + 60, Y + 60, C_DGRAY);
          BtAdd(C, Y, C + 59, Y + 59, CR_PRE0 + K);
        End;
        PBtn(X + 146, Y0 + 358, X + 280, Y0 + 375, 'Autres visages', CR_MORE, True);
      End;
    1 :
      Begin
        Text8(X + 6, Y0 + 32, 'Couleur des cheveux', C_DKBLUE);
        { balayage : meches plus claires dans la couleur choisie (bit 3) }
        CheckMark(X + 170, Y0 + 29, (CrP[I].Hair And 8) <> 0);
        Text8(X + 186, Y0 + 32, 'Balayage', C_TEXT);
        BtAdd(X + 168, Y0 + 27, X + 186 + 8 * 7, Y0 + 42, CR_BAL);
        For K := 0 To NHAIRC - 1 Do
        Begin
          Swatch(X + 10 + K * 34, Y0 + 46, 24, Col(HairR[K], 4), (CrP[I].Hair And 7) = K, CR_HC0 + K);
          { noms en quinconce (deux rangees) pour qu'ils tiennent en entier }
          Text8(X + 22 + K * 34 - Length(HairCName[K]) * 7 Div 2, Y0 + 72 + (K And 1) * 10, HairCName[K], C_DIM);
        End;
        { coupes nommees (portrait calcule avec chaque coupe), filtrees selon
          le sexe du membre : 15 pour les femmes et les filles, 6 pour les
          hommes et les garcons ; cinq colonnes, trois rangees }
        If CrP[I].Sex = 0 Then Begin N := NHSF; Text8(X + 6, Y0 + 92, 'Coiffure (femme)', C_DKBLUE); End
        Else Begin N := NHSM; Text8(X + 6, Y0 + 92, 'Coiffure (homme)', C_DKBLUE); End;
        For J := 0 To N - 1 Do
        Begin
          If CrP[I].Sex = 0 Then K := HsF[J] Else K := HsM[J];
          Tp := CrP[I]; Tp.HairS := K; If Tp.Spare = AC_CAP Then Tp.Spare := 0;
          If Tp.Spare = AC_HAT Then Tp.Spare := 0;
          CrLook(Tp, Lk);
          C := X + 8 + (J Mod 5) * 56; Y := Y0 + 104 + (J Div 5) * 74;
          DrawPortrait(Lk, C, Y, 52, 70);
          If CrP[I].HairS = K Then Begin Frame2(C - 2, Y - 2, C + 53, Y + 53, C_YELLOW); Frame2(C - 3, Y - 3, C + 54, Y + 54, C_BLACK); End
          Else Frame2(C - 1, Y - 1, C + 52, Y + 52, C_DGRAY);
          { nom sur une ou deux lignes (police 7 points) }
          S := HairSName[K]; Kk := Pos(' ', S);
          If Kk > 0 Then
          Begin
            Text8(C + 26 - (Kk - 1) * 7 Div 2, Y + 54, Copy(S, 1, Kk - 1), C_TEXT);
            Text8(C + 26 - (Length(S) - Kk) * 7 Div 2, Y + 63, Copy(S, Kk + 1, 16), C_TEXT);
          End
          Else Text8(C + 26 - Length(S) * 7 Div 2, Y + 58, S, C_TEXT);
          BtAdd(C, Y, C + 51, Y + 68, CR_HS0 + K);
        End;
        { maquillage des yeux (fard en degrade, trait d'eye-liner) }
        Text8(X + 6, Y0 + 338, 'Maquillage des yeux', C_DKBLUE);
        For K := 0 To 7 Do
        Begin
          C := X + 8 + K * 34; Y := Y0 + 352;
          If K = 0 Then Swatch(C, Y, 16, Col(R_GLASS, 7), (CrP[I].Eyes Shr 5) = K, CR_MK0 + K)
          Else If K = 6 Then Swatch(C, Y, 16, C_BLACK, (CrP[I].Eyes Shr 5) = K, CR_MK0 + K)
          Else Swatch(C, Y, 16, Nearest(FardRGB[K]), (CrP[I].Eyes Shr 5) = K, CR_MK0 + K);
          If (CrP[I].Eyes Shr 5) = K Then Text8(X + 160, Y0 + 338, MkName[K], C_TEXT);
        End;
      End;
    2 :
      Begin
        Text8(X + 6, Y0 + 30, 'Personnalit'#130' (cliquez les cases)', C_DKBLUE);
        For K := 0 To NPERS - 1 Do
        Begin
          Y := Y0 + 46 + K * 24;
          Text8(X + 4, Y + 3, Fit(PersLo[K], 9), C_DIM);
          For C := 0 To 9 Do
          Begin
            If C < CrP[I].Pers[K] Then
            Begin
              Rect(X + 70 + C * 14, Y, X + 81 + C * 14, Y + 11, Col(R_BLUE, 5));
              Rect(X + 71 + C * 14, Y + 1, X + 80 + C * 14, Y + 3, Col(R_BLUE, 7));
            End
            Else Rect(X + 70 + C * 14, Y, X + 81 + C * 14, Y + 11, C_WHITE);
            Bevel(X + 69 + C * 14, Y - 1, X + 82 + C * 14, Y + 12, C_DGRAY, C_WHITE);
            BtAdd(X + 69 + C * 14, Y - 1, X + 82 + C * 14, Y + 12, CR_BOX0 + K * 10 + C);
          End;
          Text8(X + 214, Y + 3, Fit(PersHi[K], 10), C_TEXT);
        End;
        Pts := CrPoints(I);
        Text8(X + 6, Y0 + 170, 'Points :', C_TEXT);
        For C := 0 To 24 Do
          If C < Pts Then Rect(X + 66 + C * 8, Y0 + 168, X + 72 + C * 8, Y0 + 178, C_GREEN)
          Else Rect(X + 66 + C * 8, Y0 + 168, X + 72 + C * 8, Y0 + 178, C_WHITE);
        Frame2(X + 64, Y0 + 166, X + 266, Y0 + 180, C_DGRAY);
        Text(X + 6, Y0 + 184, IStr(Pts) + '/25 points', C_TEXT);
        If Pts = 25 Then Text(X + 130, Y0 + 184, 'R'#130'partition valide', C_GREEN)
        Else If Pts < 25 Then Text(X + 130, Y0 + 184, 'Reste ' + IStr(25 - Pts) + ' point(s)', C_RED)
        Else Text(X + 130, Y0 + 184, 'Trop de points', C_RED);
        PBtn(X + 6, Y0 + 204, X + 118, Y0 + 221, 'R'#130'initialiser', CR_RESET, True);
        Text8(X + 124, Y0 + 209, Fit(SignName[NearSign(CrP[I])] + ' : ' + SignDesc[NearSign(CrP[I])], 22), C_DKBLUE);
        Text8(X + 6, Y0 + 230, 'Aspiration', C_DKBLUE);
        For K := 0 To NASP - 1 Do Radio(X + 8 + (K Mod 2) * 140, Y0 + 242 + (K Div 2) * 15, AspName[K], CrP[I].Asp = K, CR_ASP0 + K);
        Text8(X + 8, Y0 + 290, Fit(AspDesc[CrP[I].Asp Mod NASP], 39), C_DIM);
        Text8(X + 6, Y0 + 306, 'Biographie', C_DKBLUE);
        Rect(X + 6, Y0 + 318, X + 280, Y0 + 372, C_WHITE);
        Bevel(X + 5, Y0 + 317, X + 281, Y0 + 373, C_DGRAY, C_WHITE);
        S := CrBio[I];
        If (CrFocus = 3) And ((Blink And 16) <> 0) Then S := S + '_';
        Dummy := WrapAt(X + 9, Y0 + 321, 38, 4, S, C_TEXT, 12);
        BtAdd(X + 6, Y0 + 318, X + 280, Y0 + 372, CR_FBIO);
      End;
    3 :
      Begin
        Text8(X + 6, Y0 + 32, 'Haut', C_DKBLUE);
        { coupes : liste verticale a droite des couleurs }
        For K := 0 To 3 Do Radio(X + 220, Y0 + 50 + K * 15, Fit(TopSName[K], 8), CrP[I].TopS = K, CR_TS0 + K);
        For K := 0 To NCLOTH - 1 Do
          Swatch(X + 12 + (K Mod 7) * 30, Y0 + 52 + (K Div 7) * 28, 20, Col(ClothR[K], 4), CrP[I].Top = K, CR_TC0 + K);
        Text8(X + 6, Y0 + 116, 'Bas', C_DKBLUE);
        For K := 0 To 2 Do Radio(X + 220, Y0 + 134 + K * 15, BotSName[K], CrP[I].BotS = K, CR_BS0 + K);
        For K := 0 To NCLOTH - 1 Do
          Swatch(X + 12 + (K Mod 7) * 30, Y0 + 136 + (K Div 7) * 28, 20, Col(ClothR[K], 4), CrP[I].Bot = K, CR_BC0 + K);
        Text8(X + 6, Y0 + 200, 'Tenues de la famille', C_DKBLUE);
        For K := 0 To CrN - 1 Do
        Begin
          CrLook(CrP[K], Lk);
          C := X + 6 + (K Mod 4) * 70; Y := Y0 + 212 + (K Div 4) * 82;
          DrawPortrait(Lk, C + 6, Y, 58, 70);
          Text8(C + 4, Y + 61, Fit(CrP[K].First, 9), C_TEXT);
          BtAdd(C + 6, Y, C + 63, Y + 70, CR_MEM0 + K);
        End;
      End;
  End;
  { --- boutons du bas --- }
  PBtn(X0 + 338, Y0 + 386, X0 + 430, Y0 + 404, 'Au ~hasard', CR_RAND, True);
  PBtn(X0 + 160, Y0 + 386, X0 + 230, Y0 + 404, '< Pr'#130'c.', BT_PREV, CrStep > 0);
  PBtn(X0 + 236, Y0 + 386, X0 + 328, Y0 + 404, 'Suivant >', BT_NEXT, CrStep < 3);
  PBtn(X0 + 448, Y0 + 386, X0 + 532, Y0 + 404, '~Valider', CR_OK, True);
  PBtn(X0 + 540, Y0 + 386, X0 + 624, Y0 + 404, '~Annuler', CR_CANCEL, True);
  Text8(X0 + 8, Y0 + 391, IStr(CrStep + 1) + '/4 ' + StepName[CrStep], C_DKBLUE);
End;

Procedure CrStageSet(I, St : LongInt);
Begin
  CrP[I].Stage := St;
  If (St <= AG_ENFANT) Then CrP[I].Asp := A_GRANDIR
  Else If CrP[I].Asp = A_GRANDIR Then CrP[I].Asp := A_FAMILLE;
  If (St = AG_AINE) And (CrP[I].Hair <> 5) Then CrP[I].Hair := 4;
  If (St < AG_AINE) And (((CrP[I].Hair And 7) = 4) Or ((CrP[I].Hair And 7) = 5)) Then CrP[I].Hair := 1;
End;

{ un clic dans l'ecran de creation ; rend vrai si l'ecran se ferme }
Function CrClick(Id, Mx, My : LongInt) : Boolean;
Var I, K, R, C, Pts, X0, Y0, Dx, Dy, S : LongInt;
Begin
  CrClick := False;
  I := CrSel;
  CrMsg := '';
  If (Id <> CR_FFIRST) And (Id <> CR_FFAM) And (Id <> CR_FBIO) Then CrFocus := 0;
  If (Id >= CR_STEP0) And (Id < CR_STEP0 + 4) Then CrStep := Id - CR_STEP0
  Else If (Id >= CR_MEM0) And (Id < CR_MEM0 + 8) Then CrSel := Id - CR_MEM0
  Else If Id = CR_ADDA Then CrAdd(AG_ADULTE)
  Else If Id = CR_ADDC Then CrAdd(AG_ENFANT)
  Else If Id = CR_DEL Then CrDel
  Else If (Id >= CR_SEX0) And (Id < CR_SEX0 + 2) Then
  Begin
    If CrP[I].Sex <> Id - CR_SEX0 Then
    Begin
      CrP[I].Sex := Id - CR_SEX0;
      { la coupe suit la liste du sexe choisi }
      If (CrP[I].Sex = 0) And ((CrP[I].HairS = 0) Or (CrP[I].HairS = 5) Or (CrP[I].HairS = 6) Or (CrP[I].HairS >= 18)) Then CrP[I].HairS := 1;
      If (CrP[I].Sex = 1) And (CrP[I].HairS <> 0) And (CrP[I].HairS <> 4) And (CrP[I].HairS <> 5) And (CrP[I].HairS <> 6) And (CrP[I].HairS < 18) Then CrP[I].HairS := 0;
      If CrP[I].Sex = 0 Then Begin CrP[I].First := FirstF[Rnd(NFIRST)]; If CrP[I].Spare = AC_BEARD Then CrP[I].Spare := 0; End
      Else Begin CrP[I].First := FirstM[Rnd(NFIRST)]; If CrP[I].TopS = 2 Then CrP[I].TopS := 0; If CrP[I].BotS = 2 Then CrP[I].BotS := 0; End;
    End;
  End
  Else If (Id >= CR_AGE0) And (Id < CR_AGE0 + 4) Then CrStageSet(I, CrAgeSt[Id - CR_AGE0])
  Else If (Id >= CR_SKIN0) And (Id < CR_SKIN0 + NSKIN) Then CrP[I].Skin := Id - CR_SKIN0
  Else If (Id >= CR_EYEB0) And (Id < CR_EYEB0 + NEYES) Then CrP[I].Eyes := (CrP[I].Eyes And $F0) Or (Id - CR_EYEB0)
  Else If Id = CR_HET Then CrP[I].Eyes := CrP[I].Eyes Xor 16
  Else If (Id >= CR_MK0) And (Id < CR_MK0 + 8) Then CrP[I].Eyes := (CrP[I].Eyes And 31) Or ((Id - CR_MK0) Shl 5)
  Else If Id = CR_FACE0 Then CrP[I].Face := (CrP[I].Face + NFACES - 1) Mod NFACES
  Else If Id = CR_FACE0 + 1 Then CrP[I].Face := (CrP[I].Face + 1) Mod NFACES
  Else If (Id >= CR_ACC0) And (Id < CR_ACC0 + 5) Then
  Begin
    If (Id - CR_ACC0 <> AC_BEARD) Or ((CrP[I].Sex <> 0) And (CrP[I].Stage > AG_ENFANT)) Then CrP[I].Spare := Id - CR_ACC0;
  End
  Else If (Id >= CR_PRE0) And (Id < CR_PRE0 + 8) Then CrPreset(Id - CR_PRE0, CrP[I])
  Else If Id = CR_MORE Then CrSeed := CrSeed + 17
  Else If (Id >= CR_HC0) And (Id < CR_HC0 + NHAIRC) Then CrP[I].Hair := (CrP[I].Hair And 8) Or (Id - CR_HC0)
  Else If Id = CR_BAL Then
  Begin
    If CrP[I].Stage = AG_AINE Then CrP[I].Hair := CrP[I].Hair And 7 Else CrP[I].Hair := CrP[I].Hair Xor 8;
  End
  Else If (Id >= CR_HS0) And (Id < CR_HS0 + NHAIRS) Then CrP[I].HairS := Id - CR_HS0
  Else If (Id >= CR_BOX0) And (Id < CR_BOX0 + 50) Then
  Begin
    R := (Id - CR_BOX0) Div 10; C := (Id - CR_BOX0) Mod 10 + 1;
    If CrP[I].Pers[R] = C Then C := C - 1;
    Pts := CrPoints(I) - CrP[I].Pers[R];
    If Pts + C > 25 Then
    Begin
      C := 25 - Pts;
      PlaySnd(SN_ERR);
    End;
    If C < 0 Then C := 0;
    CrP[I].Pers[R] := C;
    CrP[I].Sign := NearSign(CrP[I]);
  End
  Else If Id = CR_SIGN0 Then
  Begin
    X0 := MaxI(0, (CW - 632) Div 2); Y0 := MaxI(0, (CH - 410) Div 2);
    Dx := Mx - (X0 + 244); Dy := My - (Y0 + 276);
    If (AbsI(Dx) <= WHR) And (AbsI(Dy) <= WHR) Then
    Begin
      S := WheelMap[(Dy + WHR) * (2 * WHR + 1) + Dx + WHR];
      If S < 12 Then Begin CrSetSign(I, S); PlaySnd(SN_CHIME); End;
    End;
  End
  Else If (Id >= CR_ASP0) And (Id < CR_ASP0 + NASP) Then CrP[I].Asp := Id - CR_ASP0
  Else If Id = CR_RESET Then CrSetSign(I, CrP[I].Sign Mod NSIGN)
  Else If (Id >= CR_TS0) And (Id < CR_TS0 + 4) Then CrP[I].TopS := Id - CR_TS0
  Else If (Id >= CR_TC0) And (Id < CR_TC0 + NCLOTH) Then CrP[I].Top := Id - CR_TC0
  Else If (Id >= CR_BS0) And (Id < CR_BS0 + 3) Then CrP[I].BotS := Id - CR_BS0
  Else If (Id >= CR_BC0) And (Id < CR_BC0 + NCLOTH) Then CrP[I].Bot := Id - CR_BC0
  Else If Id = CR_RAND Then Begin CrRandom(I, True); PlaySnd(SN_CHIME); End
  Else If Id = CR_TURN Then CrTurn := (CrTurn + 7) And 7
  Else If Id = CR_TURN + 1 Then CrTurn := (CrTurn + 1) And 7
  Else If Id = CR_FFIRST Then CrFocus := 1
  Else If Id = CR_FFAM Then CrFocus := 2
  Else If Id = CR_FBIO Then CrFocus := 3
  Else If Id = BT_PREV Then Begin If CrStep > 0 Then Dec(CrStep); End
  Else If Id = BT_NEXT Then Begin If CrStep < 3 Then Inc(CrStep); End
  Else If Id = CR_CANCEL Then CrClick := True
  Else If Id = CR_OK Then
  Begin
    CrMsg := CrCheck;
    If CrMsg <> '' Then PlaySnd(SN_ERR)
    Else
    Begin
      K := CrCommit;
      If K >= 0 Then
      Begin
        SelFam := K;
        PostNote('La famille ' + CrFamName + ' arrive dans le quartier (20 000 V$).', C_GREEN);
        PlaySnd(SN_START);
        CrClick := True;
      End
      Else PlaySnd(SN_ERR);
    End;
  End;
  For K := 0 To CrN - 1 Do CrP[K].Last := CrFamName;
End;

{ saisie au clavier dans les champs }
Procedure CrKey(Ch, Vk : LongInt);
Var S : String;
Begin
  If CrFocus = 0 Then Exit;
  Case CrFocus Of
    1 : S := CrP[CrSel].First;
    2 : S := CrFamName;
  Else
    S := CrBio[CrSel];
  End;
  If Vk = VK_BACKSPACE Then
  Begin
    If Length(S) > 0 Then Delete(S, Length(S), 1);
  End
  Else If Vk = VK_TAB Then
  Begin
    CrFocus := CrFocus Mod 3 + 1;
    Exit;
  End
  Else If (Vk = VK_NEWLINE) Or (Vk = VK_ESC) Then
  Begin
    CrFocus := 0;
    Exit;
  End
  Else If (Ch >= 32) And (Ch < 255) Then
  Begin
    Case CrFocus Of
      1 : If Length(S) < 15 Then S := S + Chr(Ch);
      2 : If Length(S) < 19 Then S := S + Chr(Ch);
    Else
      If Length(S) < 60 Then S := S + Chr(Ch);
    End;
  End;
  Case CrFocus Of
    1 : CrP[CrSel].First := S;
    2 : CrFamName := S;
  Else
    CrBio[CrSel] := S;
  End;
End;

{ ---- budget de depart (20 000 V$) ---- }
Procedure DrawBudget(F : LongInt);
Const
  BdName : Array[0..5] Of String[16] = ('Terrain', 'Construction', 'Mobilier', #144'lectrom'#130'nagers', 'D'#130'coration',
    'Argent restant');
  BdPct : Array[0..5] Of LongInt = (150, 400, 175, 100, 25, 150);
  BdIc : Array[0..5] Of LongInt = (IC_ENVIR, IC_HOUSE, IC_SEAT, IC_FOOD, IC_FLOWER, IC_MONEY);
Var X0, Y0, K, V, T, Y, W : LongInt; S : String;
Begin
  X0 := (CW - 400) Div 2; Y0 := MaxI(0, (CH - 330) Div 2);
  If F < 0 Then T := 20000 Else T := MaxI(Fam[F].Funds, 0);
  If (F >= 0) Then S := 'Budget de d'#130'part - Famille ' + Fam[F].Name Else S := 'Budget de d'#130'part';
  WinFrame(X0, Y0, X0 + 399, Y0 + 329, S);
  Text(X0 + 16, Y0 + 32, 'Fonds de la famille :', C_TEXT);
  BigText(X0 + 200, Y0 + 26, NStr(T) + ' V$', 2, R_GREEN, C_DGRAY);
  Text8(X0 + 16, Y0 + 63, 'R'#130'partition conseill'#130'e pour s''installer :', C_DIM);
  For K := 0 To 5 Do
  Begin
    Y := Y0 + 76 + K * 31;
    V := (T * BdPct[K]) Div 1000;
    SunkenA(X0 + 14, Y, X0 + 385, Y + 27, C_PAPER);
    DrawIcon(BdIc[K], X0 + 28, Y + 13);
    Text(X0 + 42, Y + 6, BdName[K], C_TEXT);
    RText(X0 + 236, Y + 6, NStr(V) + ' V$', C_MONEY);
    W := (88 * BdPct[K]) Div 400;
    If K = 5 Then Rect(X0 + 244, Y + 8, X0 + 244 + W, Y + 19, C_GREEN)
    Else Rect(X0 + 244, Y + 8, X0 + 244 + W, Y + 19, Col(R_BLUE, 5));
    Rect(X0 + 244, Y + 8, X0 + 244 + W, Y + 9, Col(R_WHITE, 7));
    Frame2(X0 + 243, Y + 7, X0 + 333, Y + 20, C_DGRAY);
    Text8(X0 + 340, Y + 10, IStr(BdPct[K] Div 10) + ',' + IStr(BdPct[K] Mod 10) + '%', C_DIM);
  End;
  Text8(X0 + 16, Y0 + 270, 'Un terrain vide co'#150'te moins cher, mais il faut construire.', C_DIM);
  Text8(X0 + 16, Y0 + 282, 'Gardez de quoi payer les factures (tous les 3 jours).', C_DIM);
  PBtn(X0 + 150, Y0 + 300, X0 + 250, Y0 + 320, 'OK', BT_BUDOK, True);
End;

{ ---- finances de la famille ---- }
Procedure DrawFinance;
Var X0, Y0, P, Y, Sal, Tot, Mob, K, F, Vt : LongInt;
Begin
  F := CurFam;
  If F < 0 Then F := SelFam;
  X0 := (CW - 440) Div 2; Y0 := MaxI(0, (CH - 340) Div 2);
  WinFrame(X0, Y0, X0 + 439, Y0 + 339, 'Finances');
  If F < 0 Then Begin Text(X0 + 20, Y0 + 40, 'Aucune famille choisie.', C_TEXT); PBtn(X0 + 170, Y0 + 310, X0 + 270, Y0 + 330, 'OK', BT_CLOSE, True); Exit; End;
  Text(X0 + 16, Y0 + 30, 'Famille ' + Fam[F].Name, C_TEXT);
  Text(X0 + 16, Y0 + 50, 'Vivors en caisse', C_TEXT);
  If Fam[F].Funds >= 0 Then RText(X0 + 424, Y0 + 50, VStr(Fam[F].Funds), C_GREEN) Else RText(X0 + 424, Y0 + 50, VStr(Fam[F].Funds), C_RED);
  Line(X0 + 14, Y0 + 70, X0 + 425, Y0 + 70, C_DGRAY);
  Text8(X0 + 16, Y0 + 76, 'Revenus quotidiens', C_DKBLUE);
  Y := Y0 + 90; Tot := 0;
  For P := 0 To MAXP - 1 Do
    If (Per[P].Used <> 0) And (Per[P].Alive <> 0) And (Per[P].Fam = F) Then
    Begin
      If (Per[P].Career < NCAR) And (Per[P].Career <> CA_ECOLE) Then
      Begin
        Sal := Salary(Per[P].Career, Per[P].Level);
        Text8(X0 + 22, Y, Fit(Per[P].First + ' - ' + CarTitleOf(Per[P].Career, Per[P].Level Mod 10, Per[P].Sex), 42), C_TEXT);
        Text8(X0 + 330, Y, '+' + NStr(Sal) + ' V$', C_GREEN);
        Tot := Tot + Sal;
      End
      Else If Per[P].Career = CA_ECOLE Then Text8(X0 + 22, Y, Fit(Per[P].First + ' - ' + #130'cole (note ' + IStr(Per[P].Grade) + ')', 42), C_DIM)
      Else Text8(X0 + 22, Y, Fit(Per[P].First + ' - sans emploi', 42), C_DIM);
      Y := Y + 11;
      If Y > Y0 + 170 Then Break;
    End;
  Text8(X0 + 22, Y0 + 178, 'Total par jour travaill'#130, C_TEXT);
  Text8(X0 + 330, Y0 + 178, NStr(Tot) + ' V$', C_GREEN);
  Line(X0 + 14, Y0 + 192, X0 + 425, Y0 + 192, C_DGRAY);
  Text8(X0 + 16, Y0 + 198, 'D'#130'penses et patrimoine', C_DKBLUE);
  Text8(X0 + 22, Y0 + 212, 'Factures impay'#130'es', C_TEXT);
  Text8(X0 + 330, Y0 + 212, NStr(Fam[F].Bills) + ' V$', C_RED);
  If Fam[F].Lot >= 0 Then
  Begin
    Vt := LotValue(Fam[F].Lot);
    Mob := 0;
    For K := 0 To Lot[Fam[F].Lot].NObj - 1 Do Mob := Mob + ObPrice[Lot[Fam[F].Lot].Obj[K].T];
    Text8(X0 + 22, Y0 + 224, 'Prochaine facture (estim'#130'e)', C_TEXT);
    Text8(X0 + 330, Y0 + 224, NStr(30 + Vt * 15 Div 1000) + ' V$', C_RED);
    Text8(X0 + 22, Y0 + 236, 'Valeur du mobilier', C_TEXT);
    Text8(X0 + 330, Y0 + 236, NStr(Mob) + ' V$', C_TEXT);
    Text8(X0 + 22, Y0 + 248, 'Valeur de la maison et du terrain', C_TEXT);
    Text8(X0 + 330, Y0 + 248, NStr(Vt) + ' V$', C_TEXT);
  End
  Else
  Begin
    Vt := 0;
    Text8(X0 + 22, Y0 + 236, 'Sans logement : installez-vous depuis le Quartier.', C_DIM);
  End;
  Line(X0 + 14, Y0 + 266, X0 + 425, Y0 + 266, C_DGRAY);
  Text(X0 + 16, Y0 + 274, 'Patrimoine total', C_TEXT);
  RText(X0 + 424, Y0 + 274, VStr(Fam[F].Funds + Vt), C_MONEY);
  Text8(X0 + 16, Y0 + 294, 'Gagn'#130' depuis l''arriv'#130'e : ' + NStr(Fam[F].Earned) + ' V$', C_DIM);
  PBtn(X0 + 170, Y0 + 312, X0 + 270, Y0 + 332, 'OK', BT_CLOSE, True);
End;

{ ==================================================================== }
{ Partie 20 : ecran titre, quartier, menus d'interactions, dialogues     }
{ ==================================================================== }
{ L'ecran titre montre le quartier en fond et les choix de depart. Le
  mode Quartier affiche les huit terrains vus de haut (un seul rendu,
  fait au demarrage) : le terrain survole est encadre, un clic le choisit
  ; le panneau du bas donne ses renseignements et les familles. Les
  boites de dialogue (aide, pensees, offres d'emploi, fiche, souvenirs,
  arbre genealogique, questions) se dessinent par-dessus la vue ; le
  temps est suspendu tant qu'une boite est ouverte. }

Const
  TT_PLAY = 0; TT_QUART = 1; TT_NEWF = 2; TT_LOAD = 3; TT_QUIT = 4;
  TitleLbl : Array[0..4] Of String[28] = ('Jouer la famille Lavoie', 'Quartier des '#144'rables', 'Cr'#130'er une famille',
    'Charger la partie', 'Quitter');
  AS_NONE = 0; AS_NEWGAME = 1; AS_QUIT = 2; AS_MOVEOUT = 3; AS_LOAD = 4;

Var
  QViewX, QViewY, QSelL : LongInt;
  DlgP : LongInt;                    { Viveo de la fiche, des souvenirs, de l'arbre }
  JobP : LongInt;                    { Viveo qui regarde les offres }
  SaveName : String[8];
  WantQuit : LongInt;

{ ---- texte des boites ---- }
Procedure TxtClr(T : String);
Begin
  TxtTitle := T; TxtN := 0; TxtTop := 0;
End;

{ ajoute un paragraphe coupe a 60 caracteres }
Procedure TxtAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then
  Begin
    If TxtN < 80 Then Begin TxtL[TxtN] := ''; Inc(TxtN); End;
    Exit;
  End;
  While (Length(S) > 0) And (TxtN < 80) Do
  Begin
    If Length(S) <= 60 Then
    Begin
      TxtL[TxtN] := S; Inc(TxtN); S := '';
    End
    Else
    Begin
      K := 61;
      While (K > 1) And (S[K] <> ' ') Do Dec(K);
      If K <= 1 Then K := 61;
      TxtL[TxtN] := Copy(S, 1, K - 1); Inc(TxtN);
      Delete(S, 1, K);
    End;
  End;
End;

Procedure ShowText;
Begin
  DlgK := DK_TEXT;
End;

Procedure HelpGuide;
Begin
  TxtClr('Guide du d'#130'butant');
  TxtAdd('Bienvenue dans Viv'#130'o ! Vous veillez sur une famille de Viv'#130'os : de petites personnes qui ont des besoins, une personnalit'#130', des amis et un travail.');
  TxtAdd('');
  TxtAdd('1. Choisissez une famille au Quartier (F1) et cliquez sur Jouer. La famille Lavoie vous attend au 12, rue des '#144'rables.');
  TxtAdd('2. En mode Vie (F2), cliquez sur un Viv'#130'o pour le choisir, puis sur un objet ou un autre Viv'#130'o : la liste des actions s''ouvre. Les actions choisies s''alignent dans la file en haut '#133' gauche (un clic sur une ic'#147'ne l''annule).');
  TxtAdd('3. Surveillez les huit besoins (onglet Besoins) : faim, confort, vessie, '#130'nergie, hygi'#138'ne, divertissement, social et environnement. L''humeur en d'#130'pend.');
  TxtAdd('4. Le covoiturage passe une heure avant le travail. Un Viv'#130'o de bonne humeur, comp'#130'tent et entour'#130' d''amis obtient des promotions.');
  TxtAdd('5. Payez les factures d'#133' la bo'#140'te aux lettres. Le mode Achat (F3) et le mode Construction (F4) suspendent le temps.');
  TxtAdd('6. Partie -> Enregistrer garde tout le quartier dans VIVEO.SAV.');
  ShowText;
End;

Procedure HelpRules;
Begin
  TxtClr('R'#138'gles de la vie des Viv'#130'os');
  TxtAdd('Besoins : chacun va de 0 '#133' 100 et baisse avec le temps (plus ou moins vite selon la personnalit'#130'). Un besoin vide provoque un accident : flaque, '#130'vanouissement...');
  TxtAdd('');
  TxtAdd('D'#130'cision : quand il est libre, un Viv'#130'o note chaque action possible : P = U + I + A - D - R (urgence du besoin, int'#130'r'#136't selon la personnalit'#130', aspiration, distance, risque). Il choisit parmi les meilleures ; Aide -> Pens'#130'es du Viv'#130'o montre ce calcul.');
  TxtAdd('');
  TxtAdd('Autonomie (Options) : faible, normale ou libre. Les ordres du joueur passent toujours avant.');
  TxtAdd('');
  TxtAdd('Travail : dix '#130'chelons par carri'#138're ; la promotion demande deux comp'#130'tences et des amis de la famille. Trois absences et c''est le renvoi.');
  TxtAdd('');
  TxtAdd('Argent : salaires et ventes (toiles) ; d'#130'penses : achats, pizza, factures tous les trois jours (selon la valeur de la maison).');
  TxtAdd('');
  TxtAdd('Relations : de -100 '#133' +100. Ami au-del'#133' de 50, ennemi sous -50. L''amour vient avec les compliments et les baisers.');
  TxtAdd('');
  TxtAdd('Cycle de vie : les enfants grandissent '#133' leur anniversaire ; adolescents, adultes, puis a'#140'n'#130's.');
  ShowText;
End;

Procedure HelpKeys;
Begin
  TxtClr('Commandes');
  TxtAdd('F1 Quartier   F2 Vie   F3 Achat   F4 Construction   F5 Cr'#130'ation');
  TxtAdd('Espace : pause / reprise    1 2 3 4 : pause, x1, x3, x10');
  TxtAdd('Fl'#138'ches : d'#130'placer la vue    + et - : zoom');
  TxtAdd('Page pr'#130'c. / Page suiv. : tourner la cam'#130'ra');
  TxtAdd('Tab : Viv'#130'o suivant    M : murs (bas, coup'#130's, hauts)');
  TxtAdd('R ou bouton droit : tourner l''objet (mode Achat)');
  TxtAdd('Suppr : vendre l''objet en main    Echap : annuler');
  TxtAdd('D : vue de dessus (mode Construction)');
  TxtAdd('');
  TxtAdd('Param'#138'tres : /SEED:n /NOSOUND /AUTO /TEST /VIE /ECRAN:n /EVENEMENTS');
  ShowText;
End;

Procedure HelpAbout;
Begin
  TxtClr('A propos de Viv'#130'o');
  TxtAdd('Viv'#130'o 1.0 - simulateur de vie pour OS2-Zero');
  TxtAdd('Sylvain Maltais (support@gladir.com), 2026');
  TxtAdd('www.gladir.com/os2-0');
  TxtAdd('');
  TxtAdd('Une famille, une maison, des besoins et des r'#136'ves. Tout est dessin'#130' par le programme : vue isom'#130'trique, tampon de profondeur, Viv'#130'os articul'#130's, intelligence par priorit'#130's, chemins A*.');
  TxtAdd('');
  TxtAdd('La monnaie est le Vivor (V$). Les Viv'#130'os parlent par pictogrammes.');
  TxtAdd('');
  TxtAdd('Compil'#130' par OS2PC. Programme en un seul fichier Pascal.');
  ShowText;
End;

Procedure ShowSouvenirs(P : LongInt);
Var J, O : LongInt; S : String;
Begin
  If (P < 0) Then Exit;
  If TestMode = 0 Then Begin DlgP := P; SouvTop := 0; DlgK := DK_SOUV; Exit; End;
  TxtClr('Souvenirs de ' + Per[P].First);
  If Per[P].NMem = 0 Then TxtAdd('Aucun souvenir pour l''instant.');
  For J := Per[P].NMem - 1 DownTo 0 Do
  Begin
    S := 'Jour ' + IStr(Per[P].MemD[J] + 1) + ' (' + DayName[Per[P].MemD[J] Mod 7] + ') : ' + MemName[Per[P].MemK[J] Mod NMEMK];
    O := Per[P].MemO[J];
    If (O >= 0) And (O < MAXP) And (Per[O].Used <> 0) Then
      Case Per[P].MemK[J] Of
        ME_SKILL : S := S + ' (' + SkillName[O Mod NSKILL] + ')';
        ME_PROMO, ME_JOB : ;
      Else
        S := S + ' (' + PName(O) + ')';
      End;
    TxtAdd(S);
  End;
  TxtAdd('');
  If PerBio[P] <> '' Then Begin TxtAdd('Biographie :'); TxtAdd(PerBio[P]); End;
  ShowText;
End;

Procedure DrawTextDlg;
Var X0, Y0, K, N : LongInt;
Begin
  X0 := MaxI(0, (CW - 520) Div 2); Y0 := MaxI(0, (CH - 360) Div 2);
  WinFrame(X0, Y0, X0 + 519, Y0 + 359, TxtTitle);
  SunkenA(X0 + 10, Y0 + 28, X0 + 490, Y0 + 322, C_WHITE);
  N := 18;
  For K := 0 To N - 1 Do
    If TxtTop + K < TxtN Then Text(X0 + 16, Y0 + 31 + K * 16, TxtL[TxtTop + K], C_TEXT);
  ArrowButton(X0 + 494, Y0 + 28, X0 + 510, Y0 + 172, 2, TxtTop > 0); BtAdd(X0 + 494, Y0 + 28, X0 + 510, Y0 + 172, BT_TXTUP);
  ArrowButton(X0 + 494, Y0 + 176, X0 + 510, Y0 + 322, 3, TxtTop + N < TxtN); BtAdd(X0 + 494, Y0 + 176, X0 + 510, Y0 + 322, BT_TXTDN);
  PBtn(X0 + 210, Y0 + 330, X0 + 310, Y0 + 350, 'OK', BT_CLOSE, True);
End;

{ ---- Pensees du Viveo (diagnostic de la decision) ---- }
Function DecObjName(A, J : LongInt) : String;
Var O : LongInt;
Begin
  O := Act[A].DecO[J];
  DecObjName := '';
  If (O >= 0) And (O < Lot[CurLot].NObj) And (Lot[CurLot].Obj[O].T <> 0) Then DecObjName := ObName[Lot[CurLot].Obj[O].T]
  Else If (O <= -2) And (-2 - O < MAXACT) And (Act[-2 - O].P >= 0) Then DecObjName := Per[Act[-2 - O].P].First;
End;

Procedure DrawPensees;
Var X0, Y0, A, P, J, Y, Mx, W, K, C : LongInt; S : String;
Begin
  X0 := MaxI(0, (CW - 600) Div 2); Y0 := MaxI(0, (CH - 400) Div 2);
  A := SelA;
  If (A < 0) Or (Act[A].Used = 0) Or (Act[A].P < 0) Then
  Begin
    WinFrame(X0, Y0, X0 + 599, Y0 + 120, 'Pens'#130'es du Viv'#130'o');
    Text(X0 + 16, Y0 + 40, 'Aucun Viv'#130'o choisi.', C_TEXT);
    PBtn(X0 + 250, Y0 + 90, X0 + 350, Y0 + 110, 'OK', BT_CLOSE, True);
    Exit;
  End;
  P := Act[A].P;
  WinFrame(X0, Y0, X0 + 599, Y0 + 399, 'Pens'#130'es du Viv'#130'o - ' + PName(P));
  PortraitOf(P, X0 + 12, Y0 + 28, 56);
  Frame2(X0 + 11, Y0 + 27, X0 + 68, Y0 + 84, C_DGRAY);
  If Act[A].NQ > 0 Then S := 'Action en cours : ' + IxName[Act[A].QK[0]] Else S := 'Libre, il r'#130'fl'#130'chit...';
  Text(X0 + 78, Y0 + 28, Fit(S, 60), C_TEXT);
  Text8(X0 + 78, Y0 + 46, 'Humeur ' + IStr(Mood(P)) + ' (' + MoodName[MoodLevel(Mood(P))] + ')   Signe ' + SignName[Per[P].Sign Mod NSIGN] +
    '   Aspiration ' + AspName[Per[P].Asp Mod NASP], C_DIM);
  For K := 0 To NNEED - 1 Do
  Begin
    DrawIcon(NeedIcon[K], X0 + 86 + K * 62, Y0 + 70);
    Gauge(X0 + 96 + K * 62, Y0 + 66, X0 + 140 + K * 62, Y0 + 73, NeedV(P, K), 100, NeedCol(NeedV(P, K)));
  End;
  { en-tetes }
  Y := Y0 + 92;
  Rect(X0 + 10, Y, X0 + 589, Y + 15, C_TITLE);
  Text8(X0 + 14, Y + 4, 'Rang  Action envisag'#130'e', C_WHITE);
  Text8(X0 + 274, Y + 4, '  U     I     A    -D    -R', C_WHITE);
  Text8(X0 + 470, Y + 4, 'Priorit'#130' P', C_WHITE);
  Mx := 1;
  For J := 0 To Act[A].DecN - 1 Do Mx := MaxI(Mx, Act[A].DecS[J]);
  For J := 0 To Act[A].DecN - 1 Do
  Begin
    Y := Y0 + 110 + J * 22;
    If J = Act[A].DecPick Then Rect(X0 + 10, Y - 2, X0 + 589, Y + 18, Col(R_GREEN, 6))
    Else If (J And 1) = 0 Then Rect(X0 + 10, Y - 2, X0 + 589, Y + 18, C_PAPER)
    Else Rect(X0 + 10, Y - 2, X0 + 589, Y + 18, C_WHITE);
    Text8(X0 + 16, Y + 4, IStr(J + 1), C_TEXT);
    DrawIcon(IxIcon(Act[A].DecK[J]), X0 + 44, Y + 8);
    S := IxName[Act[A].DecK[J]];
    If DecObjName(A, J) <> '' Then S := S + ' (' + DecObjName(A, J) + ')';
    Text8(X0 + 56, Y + 4, Fit(S, 30), C_TEXT);
    Text8(X0 + 270, Y + 4, Copy('     ', 1, 5 - Length(IStr(Act[A].DecU[J]))) + IStr(Act[A].DecU[J]), C_TEXT);
    Text8(X0 + 312, Y + 4, Copy('     ', 1, 5 - Length(IStr(Act[A].DecI[J]))) + IStr(Act[A].DecI[J]), C_TEXT);
    Text8(X0 + 354, Y + 4, Copy('     ', 1, 5 - Length(IStr(Act[A].DecA[J]))) + IStr(Act[A].DecA[J]), C_TEXT);
    Text8(X0 + 396, Y + 4, Copy('     ', 1, 5 - Length(IStr(Act[A].DecD[J]))) + IStr(Act[A].DecD[J]), C_RED);
    Text8(X0 + 438, Y + 4, Copy('     ', 1, 5 - Length(IStr(Act[A].DecR[J]))) + IStr(Act[A].DecR[J]), C_RED);
    W := 0;
    If Act[A].DecS[J] > 0 Then W := (Act[A].DecS[J] * 80) Div Mx;
    If J = Act[A].DecPick Then C := C_GREEN Else C := Col(R_BLUE, 5);
    Rect(X0 + 476, Y + 3, X0 + 476 + W, Y + 12, C);
    Text8(X0 + 560, Y + 4, IStr(Act[A].DecS[J]), C_TEXT);
    If J = Act[A].DecPick Then Arrow(X0 + 584, Y + 8, 2, C_DKBLUE);
  End;
  If Act[A].DecN = 0 Then Text(X0 + 20, Y0 + 120, 'Pas encore de d'#130'cision (le Viv'#130'o est occup'#130').', C_DIM);
  Text8(X0 + 12, Y0 + 336, 'P = U + I + A - D - R : urgence du besoin, int'#130'r'#136't de la personnalit'#130', aspiration,', C_DIM);
  Text8(X0 + 12, Y0 + 346, 'distance du trajet, risque (objet sale, en panne, refus probable...). La ligne verte', C_DIM);
  Text8(X0 + 12, Y0 + 356, 'est l''action retenue (tirage parmi les meilleures selon l''autonomie).', C_DIM);
  PBtn(X0 + 250, Y0 + 372, X0 + 350, Y0 + 392, 'OK', BT_CLOSE, True);
End;

{ ---- offres d'emploi (journal ou ordinateur) ---- }
Procedure MakeJobOffers(P : LongInt);
Var K, C, J : LongInt; Dup : Boolean;
Begin
  JobP := P;
  For K := 0 To 2 Do
  Begin
    Repeat
      C := Rnd(NCAR - 1);
      Dup := False;
      For J := 0 To K - 1 Do If JobOfs[J] = C Then Dup := True;
    Until Not Dup;
    JobOfs[K] := C;
  End;
  { l'informatique revient souvent dans les annonces }
  If Rnd(2) = 0 Then
  Begin
    Dup := False;
    For J := 0 To 2 Do If JobOfs[J] = CA_INFO Then Dup := True;
    If Not Dup Then JobOfs[0] := CA_INFO;
  End;
End;

{ emploi a temps partiel de l'ado (ordinateur ou journal) : 16 h - 19 h
  les jours de semaine, paye a son retour }
Function PtTitle(P : LongInt) : String;
Begin
  If Per[P].Sex = 0 Then PtTitle := PtNameF[PX[P].PtJob Mod 4] Else PtTitle := PtName[PX[P].PtJob Mod 4];
End;

Procedure GivePtJob(P : LongInt);
Var S : String;
Begin
  If (P < 0) Or (Per[P].Stage <> AG_ADO) Or (PX[P].PtJob <> 0) Then Exit;
  PX[P].PtJob := 1 + Rnd(3);
  PX[P].LastPt := Day;
  If Per[P].Sex = 0 Then S := ' est engag'#130'e '#133' temps partiel : ' Else S := ' est engag'#130' '#133' temps partiel : ';
  PostNote(Per[P].First + S + PtTitle(P) + ' (16 h - 19 h, +' + VStr(PtPay[PX[P].PtJob Mod 4]) + ').', C_GREEN);
  If Not HasMemory(P, ME_JOB) Then AddMemory(P, ME_JOB, -1);
  PlaySnd(SN_PROMO);
End;

Procedure AcceptJob(K : LongInt);
Var P, C : LongInt; S : String;
Begin
  P := JobP;
  If (P < 0) Or (K < 0) Or (K > 2) Then Exit;
  C := JobOfs[K];
  SetJob(P, C, 0);
  Per[P].Missed := 0; Per[P].JobDays := 0;
  If Not HasMemory(P, ME_JOB) Then AddMemory(P, ME_JOB, -1);
  If Per[P].Sex = 0 Then S := ' est engag'#130'e : ' Else S := ' est engag'#130' : ';
  PostNote(Per[P].First + S + CarTitleOf(C, 0, Per[P].Sex) + ' (' + CarName[C] + ').', C_GREEN);
  PlaySnd(SN_PROMO);
End;

Procedure DrawJobs;
Var X0, Y0, K, C, Y : LongInt; S : String;
Begin
  X0 := MaxI(0, (CW - 480) Div 2); Y0 := MaxI(0, (CH - 300) Div 2);
  WinFrame(X0, Y0, X0 + 479, Y0 + 299, 'Offres d''emploi');
  If JobP >= 0 Then Text(X0 + 16, Y0 + 30, 'Les petites annonces pour ' + Per[JobP].First + ' :', C_TEXT);
  For K := 0 To 2 Do
  Begin
    C := JobOfs[K];
    Y := Y0 + 54 + K * 66;
    RaisedA(X0 + 14, Y, X0 + 465, Y + 60, C_PAPER);
    DrawIcon(IC_MONEY, X0 + 32, Y + 18);
    If JobP >= 0 Then Text(X0 + 48, Y + 4, CarTitleOf(C, 0, Per[JobP].Sex) + ' - ' + CarName[C], C_TEXT)
    Else Text(X0 + 48, Y + 4, CarTitle[C * 10] + ' - ' + CarName[C], C_TEXT);
    S := 'Salaire : ' + VStr(Salary(C, 0)) + ' par jour   Horaire : ' + I2(CarStart[C]) + ':00 - ' + I2((CarStart[C] + CarHours[C]) Mod 24) + ':00';
    Text8(X0 + 48, Y + 24, S, C_DIM);
    S := 'Comp'#130'tences utiles : ' + SkillName[CarSk1[C]] + ', ' + SkillName[CarSk2[C]];
    Text8(X0 + 48, Y + 36, S, C_DIM);
    PBtn(X0 + 380, Y + 34, X0 + 458, Y + 54, 'Accepter', BT_JOB0 + K, True);
  End;
  PBtn(X0 + 190, Y0 + 268, X0 + 290, Y0 + 288, 'Plus tard', BT_CLOSE, True);
End;

{ ---- question oui / non ---- }
Procedure AskBox(S : String; Act_ : LongInt);
Begin
  AskText := S; AskAct := Act_; DlgK := DK_ASK;
End;

Procedure DrawAsk;
Var X0, Y0 : LongInt;
Begin
  X0 := MaxI(0, (CW - 380) Div 2); Y0 := MaxI(0, (CH - 140) Div 2);
  WinFrame(X0, Y0, X0 + 379, Y0 + 139, 'Viv'#130'o');
  DrawIcon(IC_QUEST, X0 + 30, Y0 + 56);
  Dummy := WrapAt(X0 + 52, Y0 + 36, 38, 4, AskText, C_TEXT, 16);
  PBtn(X0 + 90, Y0 + 106, X0 + 180, Y0 + 126, '~Oui', BT_YES, True);
  PBtn(X0 + 200, Y0 + 106, X0 + 290, Y0 + 126, '~Non', BT_NO, True);
End;

Procedure DrawSaveAs;
Var X0, Y0 : LongInt;
Begin
  X0 := MaxI(0, (CW - 360) Div 2); Y0 := MaxI(0, (CH - 130) Div 2);
  WinFrame(X0, Y0, X0 + 359, Y0 + 129, 'Enregistrer sous');
  Text(X0 + 16, Y0 + 36, 'Nom du fichier (8 lettres) :', C_TEXT);
  EditField(X0 + 16, Y0 + 58, X0 + 200, SaveName, True, (Blink And 16) <> 0);
  Text(X0 + 206, Y0 + 58, '.SAV', C_TEXT);
  PBtn(X0 + 80, Y0 + 96, X0 + 170, Y0 + 116, 'OK', BT_OK, True);
  PBtn(X0 + 190, Y0 + 96, X0 + 280, Y0 + 116, 'Annuler', BT_CANCEL, True);
End;

{ ---- fiche d'un Viveo ---- }
Procedure DrawFiche;
Var X0, Y0, P, K, Y : LongInt;
Begin
  P := DlgP;
  If (P < 0) Or (Per[P].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  X0 := MaxI(0, (CW - 560) Div 2); Y0 := MaxI(0, (CH - 380) Div 2);
  WinFrame(X0, Y0, X0 + 559, Y0 + 379, 'Fiche - ' + PName(P));
  PortraitOf(P, X0 + 14, Y0 + 30, 100);
  Frame2(X0 + 13, Y0 + 29, X0 + 114, Y0 + 130, C_DGRAY);
  Text(X0 + 124, Y0 + 30, PName(P), C_TEXT);
  Text8(X0 + 124, Y0 + 50, AgeOf(P) + ' (jour ' + IStr(Per[P].AgeD) + '/' + IStr(AgeDays[Per[P].Stage]) + ')   ' +
    SignName[Per[P].Sign Mod NSIGN], C_DKBLUE);
  Text8(X0 + 124, Y0 + 62, 'Aspiration : ' + AspName[Per[P].Asp Mod NASP] + ' - ' + AspDesc[Per[P].Asp Mod NASP], C_DIM);
  Text8(X0 + 124, Y0 + 74, 'Emploi : ' + Fit(JobTitle(P), 50), C_DIM);
  If Per[P].Fam >= 0 Then Text8(X0 + 124, Y0 + 86, 'Famille : ' + Fam[Per[P].Fam].Name, C_DIM);
  If (Per[P].Spouse >= 0) And (Per[P].Spouse < MAXP) Then Text8(X0 + 124, Y0 + 98, 'Conjoint : ' + PName(Per[P].Spouse), C_DIM);
  Text8(X0 + 124, Y0 + 110, 'Humeur : ' + MoodName[MoodLevel(Mood(P))], NeedCol(Mood(P)));
  If PerBio[P] <> '' Then Dummy := WrapAt(X0 + 124, Y0 + 122, 60, 2, PerBio[P], C_TEXT, 10);
  Text8(X0 + 14, Y0 + 148, 'Personnalit'#130, C_DKBLUE);
  For K := 0 To NPERS - 1 Do
  Begin
    Y := Y0 + 162 + K * 18;
    Text8(X0 + 14, Y + 2, Fit(PersHi[K], 10), C_TEXT);
    Segs10(X0 + 90, Y, Per[P].Pers[K], R_BLUE);
  End;
  Text8(X0 + 290, Y0 + 148, 'Comp'#130'tences', C_DKBLUE);
  For K := 0 To NSKILL - 1 Do
  Begin
    Y := Y0 + 162 + K * 18;
    DrawIcon(SkillIcon[K], X0 + 296, Y + 5);
    Text8(X0 + 306, Y + 2, Fit(SkillName[K], 10), C_TEXT);
    Segs10(X0 + 380, Y, Per[P].Skill[K], R_BLUE);
    Text8(X0 + 500, Y + 2, IStr(Per[P].Skill[K]) + '/10', C_DIM);
  End;
  PBtn(X0 + 14, Y0 + 346, X0 + 124, Y0 + 368, '~Souvenirs', BT_FICHE, True);
  PBtn(X0 + 132, Y0 + 346, X0 + 262, Y0 + 368, '~Arbre familial', BT_PENS, True);
  PBtn(X0 + 440, Y0 + 346, X0 + 544, Y0 + 368, 'OK', BT_CLOSE, True);
End;

{ ---- arbre genealogique (parents, conjoint, enfants) ---- }
Procedure TreeBox(P, X, Y : LongInt; Lbl : String);
Begin
  RaisedA(X, Y, X + 110, Y + 62, C_PAPER);
  If (P >= 0) And (P < MAXP) And (Per[P].Used <> 0) Then
  Begin
    PortraitOf(P, X + 4, Y + 4, 40);
    Text8(X + 48, Y + 8, Fit(Per[P].First, 8), C_TEXT);
    Text8(X + 48, Y + 20, Fit(Per[P].Last, 8), C_DIM);
    If (Per[P].Alive = 0) And (Per[P].Sex = 0) Then Text8(X + 48, Y + 32, '(d'#130'c'#130'd'#130'e)', C_DIM)
    Else If Per[P].Alive = 0 Then Text8(X + 48, Y + 32, '(d'#130'c'#130'd'#130')', C_DIM);
  End
  Else Text8(X + 30, Y + 22, 'inconnu', C_DIM);
  Text8(X + 4, Y + 50, Lbl, C_DKBLUE);
End;

{ ---- photo de famille : chaque membre en pied (famille en cours de
  creation, ou famille jouee) ---- }
Procedure DrawPhoto;
Var X0, Y0, N, K, P, X, W, F : LongInt; Lk : TLook; Nm : Array[0..7] Of String[16]; Lks : Array[0..7] Of TLook;
Begin
  N := 0;
  If Mode = MD_CREATE Then
  Begin
    For K := 0 To CrN - 1 Do
      If N < 8 Then Begin CrLook(CrP[K], Lks[N]); Nm[N] := Fit(CrP[K].First, 12); Inc(N); End;
  End
  Else
  Begin
    F := CurFam;
    If F < 0 Then F := SelFam;
    For P := 0 To MAXP - 1 Do
      If (Per[P].Used <> 0) And (F >= 0) And (Per[P].Fam = F) And (N < 8) Then
      Begin
        LookOf(P, Lks[N]); Nm[N] := Fit(Per[P].First, 12); Inc(N);
      End;
  End;
  X0 := MaxI(0, (CW - 600) Div 2); Y0 := MaxI(0, (CH - 330) Div 2);
  WinFrame(X0, Y0, X0 + 599, Y0 + 329, 'Photo de famille');
  SunkenA(X0 + 10, Y0 + 28, X0 + 589, Y0 + 290, Col(R_GLASS, 6));
  Rect(X0 + 11, Y0 + 230, X0 + 588, Y0 + 289, Col(R_GRASS, 5));
  If N = 0 Then Begin Text(X0 + 40, Y0 + 140, 'Aucun Viv'#130'o.', C_TEXT); N := 1; End
  Else
  Begin
    W := 560 Div N;
    SetClip(X0 + 11, Y0 + 29, X0 + 588, Y0 + 289);
    For K := 0 To N - 1 Do
    Begin
      X := X0 + 20 + K * W + W Div 2;
      Lk := Lks[K];
      FullBody(Lk, X, Y0 + 252, 0, 75);
    End;
    NoClip;
    For K := 0 To N - 1 Do
    Begin
      X := X0 + 20 + K * W + W Div 2;
      CText(X, Y0 + 266, Nm[K], C_TEXT);
    End;
  End;
  PBtn(X0 + 250, Y0 + 300, X0 + 350, Y0 + 320, 'OK', BT_CLOSE, True);
End;

{ ---- arbre genealogique : trois generations au moins, liens deduits au
  survol, clic sur une case pour recentrer l'arbre (defilement de
  generation en generation), defunts en gris ---- }
Const
  NTRB = 16;
Var
  TrN : LongInt;
  TrP, TrX, TrY : Array[0..NTRB - 1] Of LongInt;

Procedure TreeCell(P, X, Y : LongInt; Lbl : String);
Begin
  RaisedA(X, Y, X + 96, Y + 54, C_PAPER);
  If (P >= 0) And (P < MAXP) And (Per[P].Used <> 0) Then
  Begin
    PortraitOf(P, X + 3, Y + 3, 34);
    Frame2(X + 2, Y + 2, X + 38, Y + 38, C_DGRAY);
    If Per[P].Alive = 0 Then Begin RectT(X + 3, Y + 3, X + 37, Y + 37, GrayT); RectT(X + 3, Y + 3, X + 37, Y + 37, GrayT); End;
    Text8(X + 41, Y + 5, Fit(Per[P].First, 7), C_TEXT);
    Text8(X + 41, Y + 16, Fit(Per[P].Last, 7), C_DIM);
    If (Per[P].Alive = 0) And (Per[P].Sex = 0) Then Text8(X + 41, Y + 27, 'd'#130'c'#130'd'#130'e', C_DIM)
    Else If Per[P].Alive = 0 Then Text8(X + 41, Y + 27, 'd'#130'c'#130'd'#130, C_DIM)
    Else If (PX[P].Adopt <> 0) And (Per[P].Sex = 0) Then Text8(X + 41, Y + 27, 'adopt'#130'e', C_DKBLUE)
    Else If PX[P].Adopt <> 0 Then Text8(X + 41, Y + 27, 'adopt'#130, C_DKBLUE)
    Else Text8(X + 41, Y + 27, Fit(AgeOf(P), 7), C_DKBLUE);
    If TrN < NTRB Then Begin TrP[TrN] := P; TrX[TrN] := X; TrY[TrN] := Y; Inc(TrN); End;
  End
  Else Text8(X + 24, Y + 20, 'inconnu', C_DIM);
  Text8(X + 3, Y + 43, Lbl, C_DKBLUE);
End;

Function SpouseOf(P : LongInt) : LongInt;
Var K : LongInt;
Begin
  SpouseOf := Per[P].Spouse;
  If Per[P].Spouse >= 0 Then Exit;
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And (Per[K].Spouse = P) Then SpouseOf := K;
End;

Function ParentLbl(P : LongInt) : String;
Begin
  If (P >= 0) And (P < MAXP) Then If Per[P].Sex = 0 Then Begin ParentLbl := 'M'#138're'; Exit; End;
  ParentLbl := 'P'#138're';
End;

Procedure DrawTree;
Var X0, Y0, P, K, N, Cx, Mo, Fa, Sp, X, Hv : LongInt; S : String;
Begin
  P := DlgP;
  If (P < 0) Or (Per[P].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  X0 := MaxI(0, (CW - 600) Div 2); Y0 := MaxI(0, (CH - 400) Div 2);
  WinFrame(X0, Y0, X0 + 599, Y0 + 399, 'Arbre g'#130'n'#130'alogique - ' + PName(P));
  SunkenA(X0 + 8, Y0 + 26, X0 + 591, Y0 + 344, C_WHITE);
  TrN := 0;
  Cx := X0 + 300;
  Mo := Per[P].Mother; Fa := Per[P].Father;
  { grands-parents }
  Text8(X0 + 14, Y0 + 30, 'Grands-parents', C_DIM);
  If Mo >= 0 Then
  Begin
    TreeCell(Per[Mo].Mother, X0 + 20, Y0 + 40, 'Grand-m'#138're');
    TreeCell(Per[Mo].Father, X0 + 124, Y0 + 40, 'Grand-p'#138're');
    Line(X0 + 120, Y0 + 95, X0 + 120, Y0 + 112, C_DGRAY);
  End;
  If Fa >= 0 Then
  Begin
    TreeCell(Per[Fa].Mother, X0 + 376, Y0 + 40, 'Grand-m'#138're');
    TreeCell(Per[Fa].Father, X0 + 480, Y0 + 40, 'Grand-p'#138're');
    Line(X0 + 476, Y0 + 95, X0 + 476, Y0 + 112, C_DGRAY);
  End;
  { parents }
  TreeCell(Mo, X0 + 72, Y0 + 112, ParentLbl(Mo));
  TreeCell(Fa, X0 + 428, Y0 + 112, ParentLbl(Fa));
  Line(X0 + 169, Y0 + 139, X0 + 428, Y0 + 139, C_RED);
  Line(Cx, Y0 + 139, Cx, Y0 + 184, C_DGRAY);
  { freres et soeurs, le Viveo, son conjoint }
  TreeCell(P, Cx - 48, Y0 + 184, 'Soi-m'#136'me');
  Frame2(Cx - 49, Y0 + 183, Cx + 49, Y0 + 239, C_YELLOW);
  Sp := SpouseOf(P);
  If Sp >= 0 Then
  Begin
    Line(Cx + 49, Y0 + 211, Cx + 80, Y0 + 211, C_RED);
    TreeCell(Sp, Cx + 80, Y0 + 184, Fit(RelLabel(P, Sp), 12));
  End;
  N := 0;
  For K := 0 To MAXP - 1 Do
    If (K <> P) And (Per[K].Used <> 0) And (N < 2) And
       (((Mo >= 0) And (Per[K].Mother = Mo)) Or ((Fa >= 0) And (Per[K].Father = Fa))) Then
    Begin
      X := Cx - 156 - N * 104;
      Line(X + 48, Y0 + 184, X + 48, Y0 + 170, C_DGRAY); Line(X + 48, Y0 + 170, Cx, Y0 + 170, C_DGRAY);
      TreeCell(K, X, Y0 + 184, Fit(RelLabel(P, K), 12));
      Inc(N);
    End;
  { enfants }
  N := 0;
  For K := 0 To MAXP - 1 Do
    If (Per[K].Used <> 0) And IsParentOf(P, K) And (N < 5) Then
    Begin
      X := X0 + 32 + N * 108;
      Line(Cx, Y0 + 240, Cx, Y0 + 262, C_DGRAY); Line(Cx, Y0 + 262, X + 48, Y0 + 262, C_DGRAY);
      Line(X + 48, Y0 + 262, X + 48, Y0 + 274, C_DGRAY);
      TreeCell(K, X, Y0 + 274, Fit(RelLabel(P, K), 12));
      Inc(N);
    End;
  If N = 0 Then Text8(Cx - 40, Y0 + 290, 'Pas d''enfant.', C_DIM);
  { survol : lien deduit }
  Hv := -1;
  For K := 0 To TrN - 1 Do
    If (MouseX >= TrX[K]) And (MouseX <= TrX[K] + 96) And (MouseY >= TrY[K]) And (MouseY <= TrY[K] + 54) Then Hv := TrP[K];
  If Hv >= 0 Then
  Begin
    S := PName(Hv) + ' : ' + RelLabel(P, Hv) + ' de ' + Per[P].First;
    If (Per[Hv].Alive = 0) And (Per[Hv].Sex = 0) Then S := S + ' (d'#130'c'#130'd'#130'e)'
    Else If Per[Hv].Alive = 0 Then S := S + ' (d'#130'c'#130'd'#130')';
    Text(X0 + 14, Y0 + 350, Fit(S, 70), C_TEXT);
  End
  Else Text8(X0 + 14, Y0 + 354, 'Survolez une case pour voir le lien ; cliquez pour recentrer l''arbre.', C_DIM);
  ArrowButton(X0 + 14, Y0 + 372, X0 + 44, Y0 + 392, 2, (Mo >= 0) Or (Fa >= 0)); BtAdd(X0 + 14, Y0 + 372, X0 + 44, Y0 + 392, BT_TXTUP);
  ArrowButton(X0 + 48, Y0 + 372, X0 + 78, Y0 + 392, 3, N > 0); BtAdd(X0 + 48, Y0 + 372, X0 + 78, Y0 + 392, BT_TXTDN);
  For K := 0 To TrN - 1 Do BtAdd(TrX[K], TrY[K], TrX[K] + 96, TrY[K] + 54, BT_TREE0 + K);
  PBtn(X0 + 250, Y0 + 372, X0 + 350, Y0 + 392, 'OK', BT_CLOSE, True);
End;

{ ---- souvenirs : liste chronologique avec pictogrammes ---- }
Var
  SouvTop : LongInt;

Procedure DrawSouv;
Var X0, Y0, P, J, K, O, Y, N, I : LongInt; S : String;
Begin
  P := DlgP;
  If (P < 0) Or (Per[P].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  X0 := MaxI(0, (CW - 520) Div 2); Y0 := MaxI(0, (CH - 380) Div 2);
  WinFrame(X0, Y0, X0 + 519, Y0 + 379, 'Souvenirs de ' + PName(P));
  PortraitOf(P, X0 + 12, Y0 + 30, 48);
  Text(X0 + 70, Y0 + 32, PName(P), C_TEXT);
  Text8(X0 + 70, Y0 + 52, AgeOf(P) + ' - ' + IStr(Per[P].NMem) + ' souvenir(s)', C_DIM);
  SunkenA(X0 + 10, Y0 + 84, X0 + 490, Y0 + 340, C_WHITE);
  N := Per[P].NMem;
  SouvTop := Clamp(SouvTop, 0, MaxI(0, N - 9));
  If N = 0 Then Text8(X0 + 20, Y0 + 96, 'Aucun souvenir pour l''instant.', C_DIM);
  For K := 0 To 8 Do
  Begin
    J := N - 1 - (SouvTop + K);
    If J < 0 Then Break;
    Y := Y0 + 88 + K * 28;
    I := Per[P].MemK[J] Mod NMEMK;
    If MemGood[I] > 0 Then Rect(X0 + 14, Y, X0 + 40, Y + 25, Col(R_GREEN, 6)) Else Rect(X0 + 14, Y, X0 + 40, Y + 25, Col(R_RED, 6));
    DrawIcon(MemIcon[I], X0 + 27, Y + 12);
    Text8(X0 + 48, Y + 2, 'Jour ' + IStr(Per[P].MemD[J] + 1) + ' (' + DayName[Per[P].MemD[J] Mod 7] + ')', C_DIM);
    S := MemName[I];
    O := Per[P].MemO[J];
    If (O >= 0) And (O < MAXP) Then
      If Per[O].Used <> 0 Then
        Case I Of
          ME_SKILL, ME_PROMO, ME_JOB, ME_BDAY, ME_FIRED, ME_RETIRE, ME_MOVE, ME_WALK, ME_APLUS : ;
        Else
          S := S + ' (' + PName(O) + ')';
        End;
    If (I = ME_SKILL) And (O >= 0) Then S := S + ' (' + SkillName[O Mod NSKILL] + ')';
    If I = ME_BDAY Then S := S + ' (' + AgeName[O Mod NAGE] + ')';
    Text(X0 + 48, Y + 10, Fit(S, 46), C_TEXT);
    If MemGood[I] > 0 Then RText(X0 + 484, Y + 6, '+', C_GREEN) Else RText(X0 + 484, Y + 6, '-', C_RED);
  End;
  ArrowButton(X0 + 494, Y0 + 84, X0 + 510, Y0 + 210, 2, SouvTop > 0); BtAdd(X0 + 494, Y0 + 84, X0 + 510, Y0 + 210, BT_TXTUP);
  ArrowButton(X0 + 494, Y0 + 214, X0 + 510, Y0 + 340, 3, SouvTop + 9 < N); BtAdd(X0 + 494, Y0 + 214, X0 + 510, Y0 + 340, BT_TXTDN);
  PBtn(X0 + 210, Y0 + 350, X0 + 310, Y0 + 370, 'OK', BT_CLOSE, True);
End;

{ ---- heredite : tableau 2 x 2 des alleles des yeux ---- }
Procedure DrawHered;
Var X0, Y0, B, M, F, I, J, Am, Af, E, X, Y : LongInt;
Begin
  B := HerP; M := HerM; F := HerF;
  If (B < 0) Or (Per[B].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  If M < 0 Then M := F;
  If F < 0 Then F := M;
  X0 := MaxI(0, (CW - 560) Div 2); Y0 := MaxI(0, (CH - 360) Div 2);
  WinFrame(X0, Y0, X0 + 559, Y0 + 359, 'H'#130'r'#130'dit'#130' - ' + PName(B));
  If M >= 0 Then Begin PortraitOf(M, X0 + 16, Y0 + 34, 64); CText(X0 + 48, Y0 + 100, Fit(Per[M].First, 10), C_TEXT); End;
  If F >= 0 Then Begin PortraitOf(F, X0 + 96, Y0 + 34, 64); CText(X0 + 128, Y0 + 100, Fit(Per[F].First, 10), C_TEXT); End;
  PortraitOf(B, X0 + 48, Y0 + 150, 80);
  CText(X0 + 88, Y0 + 234, Fit(Per[B].First, 12), C_TEXT);
  Line(X0 + 88, Y0 + 116, X0 + 88, Y0 + 148, C_DGRAY);
  Text8(X0 + 16, Y0 + 256, 'Yeux : ' + EyeName[Per[B].Eyes Mod NEYES], C_TEXT);
  Text8(X0 + 16, Y0 + 268, 'Cheveux : ' + HairCName[Per[B].Hair Mod 8], C_TEXT);
  Text8(X0 + 16, Y0 + 280, 'Peau : ' + SkinName[Per[B].Skin Mod NSKIN], C_TEXT);
  Text8(X0 + 16, Y0 + 292, 'Visage : ' + FaceName[Per[B].Face Mod NFACES], C_TEXT);
  If (PX[B].CurlA Or PX[B].CurlB) <> 0 Then Text8(X0 + 16, Y0 + 304, 'Cheveux boucl'#130's (dominant)', C_TEXT)
  Else Text8(X0 + 16, Y0 + 304, 'Cheveux lisses', C_TEXT);
  { tableau : lignes = alleles de la mere, colonnes = alleles du pere }
  X := X0 + 220; Y := Y0 + 34;
  Text8(X, Y, 'Couleur des yeux : un all'#138'le de chaque parent', C_DKBLUE);
  Text8(X + 110, Y + 16, 'P'#138're', C_DIM);
  For J := 0 To 1 Do
  Begin
    If J = 0 Then Af := PX[F].EyeA Else Af := PX[F].EyeB;
    Rect(X + 70 + J * 130, Y + 28, X + 196 + J * 130, Y + 46, C_LGRAY);
    Rect(X + 74 + J * 130, Y + 31, X + 86 + J * 130, Y + 43, EyeCol(Af));
    Text8(X + 90 + J * 130, Y + 33, Fit(EyeName[Af Mod NEYES], 13), C_TEXT);
  End;
  Text8(X, Y + 50, 'M'#138're', C_DIM);
  For I := 0 To 1 Do
  Begin
    If I = 0 Then Am := PX[M].EyeA Else Am := PX[M].EyeB;
    Rect(X, Y + 60 + I * 70, X + 66, Y + 124 + I * 70, C_LGRAY);
    Rect(X + 4, Y + 64 + I * 70, X + 16, Y + 76 + I * 70, EyeCol(Am));
    Text8(X + 4, Y + 82 + I * 70, Fit(EyeName[Am Mod NEYES], 8), C_TEXT);
    For J := 0 To 1 Do
    Begin
      If J = 0 Then Af := PX[F].EyeA Else Af := PX[F].EyeB;
      E := EyeOfAlleles(Am, Af);
      If ((Am = PX[B].EyeA) And (Af = PX[B].EyeB)) Or ((Am = PX[B].EyeB) And (Af = PX[B].EyeA)) Then
        Rect(X + 70 + J * 130, Y + 60 + I * 70, X + 196 + J * 130, Y + 124 + I * 70, C_YELLOW)
      Else Rect(X + 70 + J * 130, Y + 60 + I * 70, X + 196 + J * 130, Y + 124 + I * 70, C_PAPER);
      Frame2(X + 70 + J * 130, Y + 60 + I * 70, X + 196 + J * 130, Y + 124 + I * 70, C_DGRAY);
      Disc(X + 100 + J * 130, Y + 84 + I * 70, 13, C_WHITE);
      Disc(X + 100 + J * 130, Y + 84 + I * 70, 9, EyeCol(E));
      Disc(X + 100 + J * 130, Y + 84 + I * 70, 4, C_BLACK);
      Text8(X + 118 + J * 130, Y + 70 + I * 70, Fit(EyeName[Am Mod NEYES], 9), C_DIM);
      Text8(X + 118 + J * 130, Y + 80 + I * 70, '+ ' + Fit(EyeName[Af Mod NEYES], 8), C_DIM);
      Text8(X + 76 + J * 130, Y + 110 + I * 70, '= ' + EyeName[E], C_TEXT);
    End;
  End;
  Dummy := WrapAt(X, Y + 206, 40, 4, 'Chaque case a une chance sur quatre. La couleur dominante l''emporte : deux parents '
    + 'aux yeux bruns porteurs du bleu ont 3 chances sur 4 d''avoir un enfant aux yeux bruns. La case jaune est celle du b'#130'b'#130'.', C_TEXT, 12);
  PBtn(X0 + 230, Y0 + 328, X0 + 330, Y0 + 350, 'OK', BT_CLOSE, True);
End;

{ ---- bulletin scolaire ---- }
Procedure DrawBulletinDlg;
Var X0, Y0, P, G : LongInt; S : String;
Begin
  P := PendP;
  If (P < 0) Or (Per[P].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  G := Per[P].Grade Mod 6;
  X0 := MaxI(0, (CW - 420) Div 2); Y0 := MaxI(0, (CH - 320) Div 2);
  WinFrame(X0, Y0, X0 + 419, Y0 + 319, 'Bulletin scolaire');
  Rect(X0 + 10, Y0 + 28, X0 + 409, Y0 + 280, Col(R_BEIGE, 7));
  Frame2(X0 + 14, Y0 + 32, X0 + 405, Y0 + 276, Col(R_WOODD, 4));
  Text(X0 + 24, Y0 + 38, #144'cole du quartier - semaine ' + IStr(Day Div 7 + 1), C_TEXT);
  PortraitOf(P, X0 + 24, Y0 + 62, 64);
  Text(X0 + 100, Y0 + 64, PName(P), C_TEXT);
  Text8(X0 + 100, Y0 + 84, JobTitle(P) + ' - ' + AgeOf(P), C_DIM);
  { la note }
  Disc(X0 + 350, Y0 + 90, 28, C_WHITE); Ring(X0 + 350, Y0 + 90, 28, Col(R_RED, 4));
  If G >= 4 Then S := GradeName[G] Else S := GradeName[G];
  CText(X0 + 350, Y0 + 82, S, Col(R_RED, 3));
  Text8(X0 + 24, Y0 + 140, 'Pr'#130'sence : ' + IStr(BulSch) + ' jour(s), absences : ' + IStr(BulAbs), C_TEXT);
  Text8(X0 + 24, Y0 + 154, 'Devoirs faits : ' + IStr(BulHw) + ' sur 5', C_TEXT);
  Text8(X0 + 24, Y0 + 168, 'Humeur en classe : ' + MoodName[MoodLevel(Mood(P))], C_TEXT);
  Text8(X0 + 24, Y0 + 182, 'Performance', C_TEXT);
  Gauge(X0 + 110, Y0 + 182, X0 + 390, Y0 + 188, BulPerf + 100, 200, NeedCol((BulPerf + 100) Div 2));
  Case G Of
    5 : S := 'Excellent ! Bourse d''excellence : 100 V$ vers'#130's '#133' la famille.';
    4 : S := 'Tr'#138's bon travail. Continuez ainsi.';
    3 : S := 'Bon travail. Un peu plus de devoirs pour viser le A.';
    2 : S := 'Passable. Les devoirs et une bonne humeur aideraient.';
    1 : S := 'Insuffisant : devoirs oubli'#130's ou absences.';
  Else
    S := #144'chec : il faut faire ses devoirs et aller '#133' l'''#130'cole.';
  End;
  Dummy := WrapAt(X0 + 24, Y0 + 204, 46, 3, S, C_DKBLUE, 14);
  If G >= 3 Then Text8(X0 + 24, Y0 + 252, 'Argent de poche de la semaine accord'#130' par les parents.', C_GREEN);
  PBtn(X0 + 160, Y0 + 288, X0 + 260, Y0 + 310, 'OK', BT_CLOSE, True);
End;

{ ---- carte chance ---- }
Procedure DrawChance;
Var X0, Y0, P : LongInt;
Begin
  P := ChP;
  If (P < 0) Or (Per[P].Used = 0) Then Begin DlgK := DK_NONE; Exit; End;
  X0 := MaxI(0, (CW - 440) Div 2); Y0 := MaxI(0, (CH - 260) Div 2);
  WinFrame(X0, Y0, X0 + 439, Y0 + 259, 'Carte chance - ' + PName(P));
  Rect(X0 + 14, Y0 + 30, X0 + 425, Y0 + 210, Col(R_GOLD, 6));
  Frame2(X0 + 18, Y0 + 34, X0 + 421, Y0 + 206, Col(R_ORANGE, 3));
  DrawIcon(IC_STAR, X0 + 40, Y0 + 56); DrawIcon(IC_QUEST, X0 + 400, Y0 + 56);
  PortraitOf(P, X0 + 30, Y0 + 76, 56);
  Text(X0 + 100, Y0 + 44, Fit(JobTitle(P), 36), C_TEXT);
  Dummy := WrapAt(X0 + 100, Y0 + 76, 38, 5, ChTxt[ChK Mod NCHANCE], C_TEXT, 16);
  Text8(X0 + 100, Y0 + 170, 'Comp'#130'tence utile : ' + SkillName[ChSk[ChK Mod NCHANCE]] + ' (' +
    IStr(Per[P].Skill[ChSk[ChK Mod NCHANCE]]) + '/10)', C_DKBLUE);
  PBtn(X0 + 30, Y0 + 222, X0 + 210, Y0 + 246, ChOpt0[ChK Mod NCHANCE], BT_CH0, True);
  PBtn(X0 + 230, Y0 + 222, X0 + 410, Y0 + 246, ChOpt1[ChK Mod NCHANCE], BT_CH1, True);
End;

{ fenetre en attente (naissance, bulletin, adoption, carte chance) }
Procedure OpenPending;
Begin
  If (DlgK <> DK_NONE) Or (PendDlg = 0) Or (Mode <> MD_VIE) Then Exit;
  Case PendDlg Of
    1 : DlgK := DK_HERED;
    2 : DlgK := DK_BULL;
    3 :
      Begin
        MenuN := 0; MenuObj := -1; MenuTgt := -1;
        MenuAdd(-10); MenuAdd(-11); MenuAdd(-12);
        OpenMenu(CW Div 2 - 80, CH Div 3, 'Service d''adoption');
      End;
    4 : DlgK := DK_CHANCE;
  End;
  If PendDlg <> 2 Then PendP := PendP;
  PendDlg := 0;
  If (DlgK <> DK_NONE) And (Speed > 0) Then Begin SpeedSave := Speed; Speed := 0; End;
End;

{ ---- onglet Aspiration : quatre desirs, trois craintes, jauge ---- }
Procedure TabAspir(X, Y, P : LongInt);
Var K, W, Bx, Lv, Hv, Hk, H, C, Yy : LongInt; S : String;
Begin
  Hv := -1; Hk := 0;
  If Per[P].Stage < AG_ENFANT Then
  Begin
    Text8(X + 4, Y + 30, 'Les b'#130'b'#130's et les bambins n''ont pas encore d''aspiration.', C_DIM);
    Exit;
  End;
  Text8(X + 2, Y + 1, 'D'#130'sirs', C_GREEN);
  For K := 0 To 3 Do
  Begin
    W := Per[P].Wants[K];
    Bx := X + 2 + K * 40;
    SunkenA(Bx, Y + 11, Bx + 36, Y + 47, Col(R_GREEN, 7));
    If (W > 0) And (W < NWANT) Then
    Begin
      DrawIcon(WantIcon[W], Bx + 18, Y + 29);
      Text8(Bx + 1, Y + 50, '+' + IStr(WantPts[W]), C_GREEN);
      If (MouseX >= Bx) And (MouseX <= Bx + 36) And (MouseY >= Y + 11) And (MouseY <= Y + 47) Then Begin Hv := W; Hk := 1; End;
    End;
  End;
  Text8(X + 170, Y + 1, 'Craintes', C_RED);
  For K := 0 To 2 Do
  Begin
    W := Per[P].Fears[K];
    Bx := X + 170 + K * 40;
    SunkenA(Bx, Y + 11, Bx + 36, Y + 47, Col(R_RED, 7));
    If (W > 0) And (W < NFEAR) Then
    Begin
      DrawIcon(FearIcon[W], Bx + 18, Y + 29);
      Text8(Bx + 1, Y + 50, '-' + IStr(FearPts[W]), C_RED);
      If (MouseX >= Bx) And (MouseX <= Bx + 36) And (MouseY >= Y + 11) And (MouseY <= Y + 47) Then Begin Hv := W; Hk := 2; End;
    End;
  End;
  { jauge : Crise, Rouge, Vert, Or, Platine (de bas en haut) }
  Bx := X + 300; Lv := AspLevel(P);
  SunkenA(Bx, Y + 2, Bx + 18, Y + 80, C_BLACK);
  For K := 0 To 4 Do
  Begin
    Case K Of 0 : C := Col(R_RED, 2); 1 : C := Col(R_RED, 5); 2 : C := Col(R_GREEN, 5); 3 : C := Col(R_GOLD, 6); Else C := Col(R_STEEL, 7); End;
    Yy := Y + 64 - K * 15;
    If K <= Lv Then Rect(Bx + 2, Yy, Bx + 16, Yy + 13, C) Else Rect(Bx + 2, Yy, Bx + 16, Yy + 13, C_DGRAY);
  End;
  H := Y + 78 - (Per[P].AspMeter * 76) Div 100;
  Line(Bx - 4, H, Bx - 1, H, C_TEXT); Line(Bx + 19, H, Bx + 22, H, C_TEXT);
  Text8(Bx + 24, Y + 4, AspLvName[Lv], C_TEXT);
  Text8(Bx + 24, Y + 18, IStr(Per[P].AspMeter) + '%', C_DIM);
  Text8(X + 2, Y + 62, 'Points : ' + NStr(Per[P].AspPts), C_DKBLUE);
  If Hk = 1 Then S := 'D'#130'sir : ' + WantName[Hv]
  Else If Hk = 2 Then S := 'Crainte : ' + FearName[Hv]
  Else If PX[P].Crisis <> 0 Then S := 'Crise d''aspiration !'
  Else S := AspName[Per[P].Asp Mod NASP];
  Text8(X + 2, Y + 73, Fit(S, 42), C_TEXT);
End;

{ ---- menus d'interactions (mode Vie) ---- }

Procedure MenuForObj(O, Mx, My : LongInt);
Var T, J, K, P : LongInt;
Begin
  T := Lot[CurLot].Obj[O].T;
  If T = 0 Then Exit;
  MenuN := 0; MenuObj := O; MenuTgt := -1;
  If (SelA >= 0) And (Act[SelA].P >= 0) Then P := Act[SelA].P Else P := -1;
  For J := 0 To 3 Do
  Begin
    Case J Of
      0 : K := ObIx1[T];
      1 : K := ObIx2[T];
      2 : K := ObIx3[T];
    Else
      K := ObIx4[T];
    End;
    If K = 0 Then Continue;
    If (P >= 0) And Not AgeOk(K, Per[P].Stage) Then Continue;
    If (K = IX_REPAIR) And (Lot[CurLot].Obj[O].St = 0) Then Continue;
    If (K <> IX_REPAIR) And (Lot[CurLot].Obj[O].St <> 0) And (K <> IX_CLEAN) Then Continue;
    If (K = IX_BILLS) And ((CurFam < 0) Or (Fam[CurFam].Bills = 0)) Then Continue;
    If (K = IX_SELLART) And (Lot[CurLot].Obj[O].V < 100) Then Continue;
    If (K = IX_CLEAN) And (T <> OB_PUDDLE) And (T <> OB_ASH) And (Lot[CurLot].Obj[O].Dirt < 20) Then Continue;
    If (K = IX_TRASH) And (Lot[CurLot].Obj[O].V < 3) Then Continue;
    If ((K = IX_JOBPC) Or (K = IX_NEWS)) And (P >= 0) And (Per[P].Stage <> AG_ADULTE) And (Per[P].Stage <> AG_ADO) Then Continue;
    If (T = OB_CRIB) And (P >= 0) And (Per[P].Stage > AG_BAMBIN) Then Continue;
    If (K = IX_HOMEW) And (P >= 0) And (PX[P].Homew = 0) Then Continue;
    MenuAdd(K);
  End;
  { le telephone : appeler un service }
  If (T = OB_PHONE) And ((P < 0) Or AgeOk(IX_CALL, Per[P].Stage)) And OnHome Then MenuAdd(IX_CALL);
  If MenuN = 0 Then
  Begin
    If (ObFlags[T] And OF_NOSELL) = 0 Then PostNote(ObName[T] + ' : ' + ObDesc[T], C_TEXT);
    Exit;
  End;
  If ((T = OB_GRAVE) Or (T = OB_URN)) And (Lot[CurLot].Obj[O].V >= 1) And (Lot[CurLot].Obj[O].V <= MAXP) Then
    OpenMenu(Mx, My, 'Repose en paix : ' + PName(Lot[CurLot].Obj[O].V - 1))
  Else OpenMenu(Mx, My, ObName[T]);
End;

Procedure MenuForActor(B, Mx, My : LongInt);
Var P, Pb : LongInt;
Begin
  MenuN := 0; MenuObj := -1; MenuTgt := B;
  Pb := Act[B].P;
  If Pb < 0 Then
  Begin
    { personnages de service : leur role }
    Case Act[B].Kind Of
      AK_MAIL : PostNote('Le facteur.', C_TEXT);
      AK_DELIV : PostNote('Le livreur de pizza.', C_TEXT);
      AK_MAID : PostNote('La femme de m'#130'nage.', C_TEXT);
      AK_GARDEN : PostNote('Le jardinier.', C_TEXT);
      AK_REPAIR : PostNote('Le r'#130'parateur.', C_TEXT);
      AK_NANNY : PostNote('La gardienne.', C_TEXT);
      AK_FIREM : PostNote('Un pompier.', C_TEXT);
      AK_POLICE : PostNote('L''agent de police.', C_TEXT);
      AK_BURGLAR : PostNote('Un cambrioleur !', C_RED);
      AK_BAILIFF : PostNote('L''huissier.', C_TEXT);
      AK_REAPER : PostNote('La Faucheuse.', C_TEXT);
    End;
    Exit;
  End;
  If (B = SelA) Or ((Act[B].Kind <> AK_FAM) And (Act[B].Kind <> AK_VISIT)) Or (SelA < 0) Or (Act[SelA].P < 0) Then
  Begin
    If B <> SelA Then MenuAdd(-1);
    MenuAdd(-3);
    OpenMenu(Mx, My, PName(Pb));
    Exit;
  End;
  P := Act[SelA].P;
  If Act[B].Kind = AK_FAM Then MenuAdd(-1);
  If Per[P].Stage <= AG_BAMBIN Then
  Begin
    If Per[P].Stage = AG_BAMBIN Then MenuAdd(IX_TALK);
  End
  Else If Per[Pb].Stage = AG_BEBE Then
  Begin
    If Per[P].Stage >= AG_ADO Then Begin MenuAdd(IX_FEED); MenuAdd(IX_CHANGE); MenuAdd(IX_ROCK); End;
  End
  Else If Per[Pb].Stage = AG_BAMBIN Then
  Begin
    MenuAdd(IX_TALK);
    If Per[P].Stage >= AG_ADO Then
    Begin
      MenuAdd(IX_FEED);
      If PX[Pb].Potty < 100 Then MenuAdd(IX_CHANGE);
      If PX[Pb].Walk < 100 Then MenuAdd(IX_TWALK);
      If PX[Pb].Talk < 100 Then MenuAdd(IX_TTALK);
      If PX[Pb].Potty < 100 Then MenuAdd(IX_TPOTTY);
    End;
  End
  Else If Not Knows(P, Pb) Then MenuAdd(IX_GREET)
  Else
  Begin
    MenuAdd(IX_TALK); MenuAdd(IX_JOKE); MenuAdd(IX_COMPL);
    If Mood(Pb) < 50 Then MenuAdd(IX_COMFORT);
    If (RelD[P, Pb] >= 40) Then MenuAdd(IX_GIFT);
    If RomOk(P, Pb, IX_FLIRT) And AgeOk(IX_FLIRT, Per[P].Stage) And (LoveOf(P, Pb) < LV_MARRIED) Then MenuAdd(IX_FLIRT);
    If RomOk(P, Pb, IX_HOLD) And AgeOk(IX_HOLD, Per[P].Stage) And (LoveOf(P, Pb) >= LV_CRUSH) And (LoveOf(P, Pb) <= LV_MARRIED) Then MenuAdd(IX_HOLD);
    If RomOk(P, Pb, IX_KISS) And AgeOk(IX_KISS, Per[P].Stage) And (LoveOf(P, Pb) >= LV_CRUSH) And (LoveOf(P, Pb) <= LV_MARRIED) Then MenuAdd(IX_KISS);
    If RomOk(P, Pb, IX_PROPOSE) And AgeOk(IX_PROPOSE, Per[P].Stage) And (LoveOf(P, Pb) = LV_LOVE) Then MenuAdd(IX_PROPOSE);
    If AgeOk(IX_WEDDING, Per[P].Stage) And (LoveOf(P, Pb) = LV_ENGAGED) Then MenuAdd(IX_WEDDING);
    If AgeOk(IX_TRYBABY, Per[P].Stage) And AgeOk(IX_TRYBABY, Per[Pb].Stage) And (LoveOf(P, Pb) >= LV_LOVE) And
       (LoveOf(P, Pb) <= LV_MARRIED) And Not KinClose(P, Pb) Then MenuAdd(IX_TRYBABY);
    If AgeOk(IX_MOVEIN, Per[P].Stage) And (Per[Pb].Fam <> Per[P].Fam) And (LoveOf(P, Pb) >= LV_LOVE) And
       (LoveOf(P, Pb) <= LV_MARRIED) And (Per[Pb].Stage >= AG_ADULTE) Then MenuAdd(IX_MOVEIN);
    If (LoveOf(P, Pb) = LV_MARRIED) And AgeOk(IX_DIVORCE, Per[P].Stage) Then MenuAdd(IX_DIVORCE)
    Else If (LoveOf(P, Pb) >= LV_CRUSH) And (LoveOf(P, Pb) <= LV_ENGAGED) And AgeOk(IX_BREAKUP, Per[P].Stage) Then MenuAdd(IX_BREAKUP);
    MenuAdd(IX_ARGUE);
    If RelD[P, Pb] < -20 Then MenuAdd(IX_INSULT);
    If (RelD[P, Pb] < -40) And (Per[P].Stage >= AG_ADO) Then MenuAdd(IX_FIGHT);
    If Act[B].Kind = AK_VISIT Then MenuAdd(IX_GOODBYE);
  End;
  MenuAdd(-3);
  OpenMenu(Mx, My, PName(Pb));
End;

{ choix dans le menu : met l'action dans la file du Viveo choisi }
Procedure MenuPick(K : LongInt);
Var Kk, Kt : LongInt;
Begin
  DlgK := DK_NONE;
  If (K < 0) Or (K >= MenuN) Then Exit;
  Kk := MenuK[K];
  If Kk = -1 Then
  Begin
    If (MenuTgt >= 0) And (Act[MenuTgt].Kind = AK_FAM) Then SelA := MenuTgt;
    Exit;
  End;
  If Kk = -3 Then
  Begin
    If MenuTgt >= 0 Then Begin DlgP := Act[MenuTgt].P; DlgK := DK_FICHE; End;
    Exit;
  End;
  { phase 2b : services (telephone), sorties en ville }
  If (Kk <= -20) And (Kk >= -26) Then
  Begin
    If (SelA < 0) Or (Act[SelA].Used = 0) Or (Act[SelA].Kind <> AK_FAM) Or (Act[SelA].Away <> 0) Then Exit;
    If MenuObj < 0 Then Begin DoCall(-20 - Kk, SelA); Exit; End;
    Kt := MenuObj;
    If ALv[SelA] <> ViewLv Then Kt := Kt + 1000 * (ViewLv + 1);
    If Not QPush(SelA, IX_CALL, Kt, -20 - Kk, 0) Then PostNote('La file d''actions est pleine.', C_RED);
    PlaySnd(SN_CLICK);
    Exit;
  End;
  If (Kk <= -30) And (Kk >= -35) Then
  Begin
    TripPick := DestLot[-30 - Kk];
    MenuN := 0; MenuObj := -1; MenuTgt := -1;
    MenuAdd(-40); MenuAdd(-41); MenuAdd(-42);
    OpenMenu(MenuX, MenuY, Lot[TripPick].Name);
    Exit;
  End;
  If (Kk <= -40) And (Kk >= -42) Then Begin StartTrip(TripPick, -40 - Kk); Exit; End;
  If Kk = IX_CALL Then
  Begin
    MenuN := 0; MenuTgt := -1;
    For Kt := 0 To NSVC - 1 Do MenuAdd(-20 - Kt);
    OpenMenu(MenuX, MenuY, 'Appeler...');
    Exit;
  End;
  If Kk = IX_GOHOME Then
  Begin
    If (MenuObj >= 0) And (Lot[CurLot].Obj[MenuObj].T = OB_METRO) Then GoHomeVia(TR_METRO) Else GoHomeVia(TR_BUS);
    Exit;
  End;
  If Kk <= -10 Then Begin Adopt(AG_BEBE - 10 - Kk); Exit; End;
  { mariage et bebe choisis sur la personne : l'arche ou le lit double }
  If ((Kk = IX_WEDDING) Or (Kk = IX_TRYBABY)) And (MenuObj < 0) Then
  Begin
    MenuObj := -1;
    For Kt := 0 To Lot[CurLot].NObj - 1 Do
      If (MenuObj < 0) And (((Kk = IX_WEDDING) And (Lot[CurLot].Obj[Kt].T = OB_ARCH)) Or
         ((Kk = IX_TRYBABY) And (Lot[CurLot].Obj[Kt].T = OB_BED2))) Then MenuObj := Kt;
    If MenuObj < 0 Then
    Begin
      If Kk = IX_WEDDING Then PostNote('Il faut une arche de mariage (mode Achat, Ext'#130'rieur).', C_RED)
      Else PostNote('Il faut un lit double.', C_RED);
      Exit;
    End;
  End;
  If (SelA < 0) Or (Act[SelA].Used = 0) Then Exit;
  If Act[SelA].Away <> 0 Then Begin PostNote(PName(Act[SelA].P) + ' n''est pas l'#133'.', C_RED); Exit; End;
  If IsSoc(Kk) Then
  Begin
    If Not QPush(SelA, Kk, -1, MenuTgt, 0) Then PostNote('La file d''actions est pleine.', C_RED);
  End
  Else
  Begin
    Kt := MenuObj;
    If (Kt >= 0) And (ALv[SelA] <> ViewLv) Then Kt := Kt + 1000 * (ViewLv + 1);
    If Not QPush(SelA, Kk, Kt, -1, 0) Then PostNote('La file d''actions est pleine.', C_RED);
  End;
  PlaySnd(SN_CLICK);
End;

{ Viveo -> Sortir en ville... : destination, puis moyen de transport }
Procedure OutingMenu;
Var K : LongInt;
Begin
  If (Mode <> MD_VIE) Or (CurFam < 0) Or (CurLot < 0) Then Exit;
  MenuN := 0; MenuObj := -1; MenuTgt := -1;
  For K := 0 To NDEST - 1 Do If DestLot[K] <> CurLot Then MenuAdd(-30 - K);
  OpenMenu(CW Div 2 - 120, CH Div 4, 'Sortir en ville');
End;

{ Viveo -> Rentrer a la maison }
Procedure GoHome;
Begin
  If (Mode <> MD_VIE) Or (CurFam < 0) Or (CurLot < 0) Then Exit;
  If OnHome Then Begin PostNote('La famille est d'#130'j'#133' '#133' la maison.', C_TEXT); Exit; End;
  TripPick := Fam[CurFam].Lot;
  If TripPick < 0 Then Exit;
  MenuN := 0; MenuObj := -1; MenuTgt := -1;
  MenuAdd(-40); MenuAdd(-41); MenuAdd(-42);
  OpenMenu(CW Div 2 - 120, CH Div 4, 'Rentrer '#133' la maison');
End;

{ ---- ecran titre ---- }
Procedure DrawTitle;
Var X0, Y0, K, Y, Sx, Sy : LongInt; Lk : TLook;
Begin
  Rect(0, 0, CW - 1, CH - 1, Col(R_GRASS, 3));
  If (QReady <> 0) And (QBg <> Nil) Then
  Begin
    Sx := MaxI(0, (QW - CW) Div 2); Sy := MaxI(0, (QH - CH) Div 2);
    For Y := 0 To MinI(CH, QH) - 1 Do
      Move(QBg^[(Sy + Y) * QW + Sx], Scr^[(ScrH - 1 - Y) * ScrW], MinI(CW, QW));
    RectT(0, 0, CW - 1, CH - 1, DarkT);
  End;
  X0 := (CW - 360) Div 2; Y0 := MaxI(4, (CH - 380) Div 2);
  BigText(X0 + 52, Y0 + 6, 'Viv'#130'o', 6, R_GOLD, C_BLACK);
  Text8Out(X0 + 70, Y0 + 104, 'Simulateur de vie pour OS2-Zero', C_WHITE, C_BLACK);
  WinFrame(X0 + 30, Y0 + 122, X0 + 330, Y0 + 350, 'Bienvenue');
  For K := 0 To 4 Do
  Begin
    Y := Y0 + 152 + K * 36;
    PBtn(X0 + 50, Y, X0 + 310, Y + 28, TitleLbl[K], BT_TITLE0 + K, True);
  End;
  { quelques Viveos du quartier }
  For K := 0 To 4 Do
    If Per[K].Used <> 0 Then
    Begin
      LookOf(K, Lk);
      Sx := 8 + K * 70; Sy := CH - 72;
      If Sx + 64 > X0 + 20 Then Sx := Sx + 380;
      If Sx + 64 < CW Then
      Begin
        DrawPortrait(Lk, Sx, Sy, 64, 80);
        Frame2(Sx - 1, Sy - 1, Sx + 64, Sy + 64, C_BLACK);
      End;
    End;
  Text8Out(CW - 112, 6, 'Version 1.0', C_LGRAY, C_BLACK);
End;

{ ---- mode Quartier ---- }
Procedure QProj(Nx, Ny : LongInt; Var Sx, Sy : LongInt);
Begin
  Sx := QOX + ((Nx - Ny) * QT * 72) Div 1024 - QViewX;
  Sy := QOY + ((Nx + Ny) * QT * 72) Div 2048 - QViewY;
End;

Function QLotAt(Mx, My : LongInt) : LongInt;
Var A, B, Rx, Ry, Tx, Ty, L : LongInt;
Begin
  QLotAt := -1;
  A := ((Mx + QViewX - QOX) * 1024) Div 72;
  B := ((My + QViewY - QOY) * 2048) Div 72;
  Rx := (A + B) Div 2; Ry := (B - A) Div 2;
  If (Rx < 0) Or (Ry < 0) Then Exit;
  Tx := Rx Div QT; Ty := Ry Div QT;
  For L := 0 To NLOT - 1 Do
    If (Tx >= LotNX[L]) And (Tx < LotNX[L] + LW) And (Ty >= LotNY[L]) And (Ty < LotNY[L] + LH) Then QLotAt := L;
End;

Procedure QOutline(L, C : LongInt);
Var Ax, Ay, Bx, By, Cx, Cy, Dx, Dy : LongInt;
Begin
  QProj(LotNX[L], LotNY[L], Ax, Ay); QProj(LotNX[L] + LW, LotNY[L], Bx, By);
  QProj(LotNX[L] + LW, LotNY[L] + LH, Cx, Cy); QProj(LotNX[L], LotNY[L] + LH, Dx, Dy);
  ThickLine(Ax, Ay, Bx, By, 2, C); ThickLine(Bx, By, Cx, Cy, 2, C);
  ThickLine(Cx, Cy, Dx, Dy, 2, C); ThickLine(Dx, Dy, Ax, Ay, 2, C);
End;

Function LotLabel(L : LongInt) : String;
Begin
  If Lot[L].Kind = LK_COMMU Then LotLabel := Lot[L].Name
  Else If Lot[L].Fam >= 0 Then LotLabel := Fam[Lot[L].Fam].Name
  Else If (Lot[L].NObj > 0) And (Pos('vendre', Lot[L].Name) > 0) Then LotLabel := Lot[L].Name
  Else If Lot[L].NObj > 0 Then LotLabel := Lot[L].Name + ' ('#133' vendre)'
  Else LotLabel := 'Terrain vide';
End;

Var
  QFamTop : LongInt;

Procedure DrawQuartier;
Var Y, L, Sx, Sy, K, F, X0, Y0, X, N : LongInt; S : String;
Begin
  Rect(0, 0, CW - 1, VH - 1, Col(R_GRASS, 2));
  If (QReady <> 0) And (QBg <> Nil) Then
  Begin
    QViewX := Clamp(QViewX, 0, MaxI(0, QW - VW)); QViewY := Clamp(QViewY, 0, MaxI(0, QH - VH));
    For Y := 0 To MinI(VH, QH) - 1 Do
      Move(QBg^[(QViewY + Y) * QW + QViewX], Scr^[(ScrH - 1 - Y) * ScrW], MinI(VW, QW));
  End;
  SetClip(0, 0, VW - 1, VH - 1);
  If QHover >= 0 Then QOutline(QHover, C_WHITE);
  If QSelL >= 0 Then QOutline(QSelL, C_YELLOW);
  { etiquettes }
  For L := 0 To NLOT - 1 Do
  Begin
    QProj(LotNX[L] + LW Div 2, LotNY[L] + LH Div 2, Sx, Sy);
    S := LotLabel(L);
    Sy := Sy - 30;
    Rect(Sx - Length(S) * 7 Div 2 - 3, Sy - 2, Sx + Length(S) * 7 Div 2 + 3, Sy + 9, C_NOTE);
    Frame2(Sx - Length(S) * 7 Div 2 - 3, Sy - 2, Sx + Length(S) * 7 Div 2 + 3, Sy + 9, C_BLACK);
    Text8(Sx - Length(S) * 7 Div 2, Sy, S, C_TEXT);
    Line(Sx, Sy + 10, Sx, Sy + 22, C_BLACK);
  End;
  { metro (M blanc dans un carre bleu) et arrets de la ligne 7 }
  For L := 0 To NLOT - 1 Do
    For K := 0 To Lot[L].NObj - 1 Do
    Begin
      If (Lot[L].Obj[K].T <> OB_METRO) And (Lot[L].Obj[K].T <> OB_BUSSTOP) Then Continue;
      LotToN(L, Lot[L].Obj[K].X, Lot[L].Obj[K].Y, X, Y);
      QProj(X, Y, Sx, Sy);
      Sy := Sy - 16;
      If Lot[L].Obj[K].T = OB_METRO Then
      Begin
        Rect(Sx - 6, Sy - 6, Sx + 6, Sy + 6, C_WHITE);
        Rect(Sx - 5, Sy - 5, Sx + 5, Sy + 5, C_BLUE);
        Line(Sx - 3, Sy + 3, Sx - 3, Sy - 3, C_WHITE); Line(Sx - 3, Sy - 3, Sx, Sy, C_WHITE);
        Line(Sx, Sy, Sx + 3, Sy - 3, C_WHITE); Line(Sx + 3, Sy - 3, Sx + 3, Sy + 3, C_WHITE);
        Line(Sx - 2, Sy + 3, Sx - 2, Sy - 2, C_WHITE); Line(Sx + 2, Sy - 2, Sx + 2, Sy + 3, C_WHITE);
      End
      Else
      Begin
        Rect(Sx - 5, Sy - 6, Sx + 5, Sy + 6, C_BLACK);
        Rect(Sx - 4, Sy - 5, Sx + 4, Sy + 5, C_WHITE);
        Text8(Sx - 3, Sy - 4, '7', C_RED);
      End;
    End;
  NoClip;
  Text8Out(6, 4, 'Quartier des '#144'rables - choisissez un terrain', C_WHITE, C_BLACK);
  { panneau }
  Y0 := VH;
  Rect(0, Y0, CW - 1, CH - 1, C_GRAY);
  Bevel(0, Y0, CW - 1, CH - 1, C_WHITE, C_DGRAY);
  IconBtn(4, Y0 + 4, 44, Y0 + 28, IC_SOCIAL, False, BT_MODEVIE);
  IconBtn(4, Y0 + 82, 44, Y0 + 106, IC_ENVIR, True, BT_MODEQUA);
  { terrain choisi }
  SunkenA(50, Y0 + 4, 290, Y0 + 106, C_PAPER);
  L := QSelL;
  If L < 0 Then L := QHover;
  If L >= 0 Then
  Begin
    Text(54, Y0 + 6, Fit(Lot[L].Name, 29), C_TEXT);
    Text8(54, Y0 + 24, Lot[L].Adresse, C_DIM);
    If Lot[L].Kind = LK_COMMU Then Text8(54, Y0 + 36, 'Terrain communautaire', C_DKBLUE)
    Else If Lot[L].Fam >= 0 Then Text8(54, Y0 + 36, Fit('Habit'#130' par la famille ' + Fam[Lot[L].Fam].Name, 33), C_DKBLUE)
    Else Text8(54, Y0 + 36, #133' vendre', C_GREEN);
    Text8(54, Y0 + 48, 'Valeur : ' + VStr(LotValue(L)), C_TEXT);
    Text8(54, Y0 + 60, 'Terrain seul : ' + VStr(Lot[L].Price), C_DIM);
    N := 0;
    For K := 0 To Lot[L].NObj - 1 Do If Lot[L].Obj[K].T <> 0 Then Inc(N);
    Text8(54, Y0 + 72, IStr(N) + ' objets', C_DIM);
    If (Lot[L].Kind = LK_COMMU) And (SelFam >= 0) And (Fam[SelFam].Lot >= 0) Then
      PBtn(166, Y0 + 82, 286, Y0 + 102, '~Visiter (' + Fit(Fam[SelFam].Name, 7) + ')', BT_VISIT, True)
    Else If (Lot[L].Fam >= 0) And (Lot[L].Kind <> LK_COMMU) Then PBtn(196, Y0 + 82, 286, Y0 + 102, '~Jouer', BT_PLAY, True)
    Else If (Lot[L].Kind <> LK_COMMU) And (SelFam >= 0) And (Fam[SelFam].Lot < 0) Then
      PBtn(186, Y0 + 82, 286, Y0 + 102, '~Emm'#130'nager', BT_MOVE, True);
  End
  Else
  Begin
    Text8(54, Y0 + 10, 'Survolez un terrain pour le d'#130'tail,', C_DIM);
    Text8(54, Y0 + 22, 'cliquez pour le choisir.', C_DIM);
  End;
  { familles }
  SunkenA(296, Y0 + 4, CW - 6, Y0 + 82, C_WHITE);
  { toutes les familles : on fait defiler la liste si elle deborde }
  N := 0;
  For F := 0 To MAXFAM - 1 Do If Fam[F].Used <> 0 Then Inc(N);
  Sx := MaxI(1, (CW - 6 - 300 - 20) Div 58);
  QFamTop := Clamp(QFamTop, 0, MaxI(0, N - Sx));
  X := 300; Sy := 0;
  For F := 0 To MAXFAM - 1 Do
  Begin
    If Fam[F].Used = 0 Then Continue;
    Inc(Sy);
    If Sy <= QFamTop Then Continue;
    If Sy > QFamTop + Sx Then Break;
    If F = SelFam Then Rect(X - 2, Y0 + 6, X + 55, Y0 + 80, C_SEL);
    K := 0;
    For Y := 0 To MAXP - 1 Do
      If (Per[Y].Used <> 0) And (Per[Y].Fam = F) And (Per[Y].Alive <> 0) And (K < 2) Then
      Begin
        PortraitOf(Y, X + K * 27, Y0 + 10, 26);
        Inc(K);
      End;
    If F = SelFam Then
    Begin
      Text8(X, Y0 + 44, Fit(Fam[F].Name, 7), C_WHITE);
      Text8(X, Y0 + 56, NStr(Fam[F].Funds), C_WHITE);
    End
    Else
    Begin
      Text8(X, Y0 + 44, Fit(Fam[F].Name, 7), C_TEXT);
      Text8(X, Y0 + 56, NStr(Fam[F].Funds), C_MONEY);
    End;
    If Fam[F].Lot < 0 Then Text8(X, Y0 + 68, #133' loger', C_RED);
    BtAdd(X - 2, Y0 + 6, X + 55, Y0 + 80, BT_FAMQ0 + F);
    X := X + 58;
  End;
  ArrowButton(CW - 22, Y0 + 6, CW - 8, Y0 + 42, 2, QFamTop > 0); BtAdd(CW - 22, Y0 + 6, CW - 8, Y0 + 42, BT_FAMQ0 + MAXFAM);
  ArrowButton(CW - 22, Y0 + 44, CW - 8, Y0 + 80, 3, QFamTop + Sx < N); BtAdd(CW - 22, Y0 + 44, CW - 8, Y0 + 80, BT_FAMQ0 + MAXFAM + 1);
  PBtn(296, Y0 + 86, 440, Y0 + 106, '~Nouvelle famille', BT_NEWFAM, True);
  PBtn(446, Y0 + 86, 540, Y0 + 106, '~Budget', BT_BUDOK + 50, SelFam >= 0);
  PBtn(546, Y0 + 86, CW - 6, Y0 + 106, '~Finances', BT_QFIN, SelFam >= 0);
End;

{ installation d'une famille sur un terrain }
Function MoveIn(F, L : LongInt) : Boolean;
Var V : LongInt;
Begin
  MoveIn := False;
  If (F < 0) Or (L < 0) Or (Lot[L].Fam >= 0) Or (Lot[L].Kind = LK_COMMU) Then Exit;
  V := LotValue(L);
  If Fam[F].Funds < V Then
  Begin
    PostNote('Fonds insuffisants : ce terrain vaut ' + VStr(V) + '.', C_RED);
    PlaySnd(SN_ERR); Exit;
  End;
  Fam[F].Funds := Fam[F].Funds - V;
  Fam[F].Lot := L; Lot[L].Fam := F; Lot[L].Kind := LK_HOME;
  PostNote('La famille ' + Fam[F].Name + ' emm'#130'nage au ' + Lot[L].Adresse + ' (-' + VStr(V) + ').', C_GREEN);
  QReady := 0;
  MoveIn := True;
End;

{ ==================================================================== }
{ Partie 21 : enregistrement (VIVEO.SAV) et reglages (VIVEO.INI)         }
{ ==================================================================== }
{ La partie est gardee en un seul fichier binaire : l'en-tete 'VIV1', la
  taille de chaque bloc (pour refuser un fichier d'une autre version),
  puis les blocs bruts : terrains, Viveos, familles, relations,
  biographies, horloge, acteurs du terrain joue, vehicules. Le fichier va
  dans le repertoire du programme (sinon C:\). Les reglages (son,
  musique, autonomie, murs, zoom, vitesse) vont dans VIVEO.INI, un
  fichier texte "cle=valeur". Les fichiers sont ouverts par DosOpen. }

Const
  SAVEMAX = 524288;
  SAVETAG = $31564956;               { 'VIV1' }
  SAVETAG2 = $32564956;              { 'VIV2' : phase 2a }
  SAVETAG3 = $33564956;              { 'VIV3' : phase 2b (etages, evenements, sorties) }
  NLOT0 = 8;                         { terrains des parties VIV1 et VIV2 }

Var
  SavDir : String;
  SaveBuf : PBA;
  SvPos, SvMax : LongInt;
  SvOk, SvDry : Boolean;
  SvVer : LongInt;
  SvForce : LongInt;                   { essais : ecrit l'ancien format 1 ou 2 }
  SaveFile : String[12];

Function SVal(S : String) : LongInt;
Var K, V : LongInt; Ng : Boolean;
Begin
  V := 0; Ng := False;
  For K := 1 To Length(S) Do
    If S[K] = '-' Then Ng := True
    Else If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48
    Else If S[K] <> ' ' Then Break;
  If Ng Then SVal := -V Else SVal := V;
End;

Procedure SetSavDir;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then SavDir := Copy(S, 1, K) Else SavDir := 'C:\';
End;

{ lecture d'un fichier entier ; rend la taille ou -1 }
Function ReadWhole(Name : String; Buf : PBA; Max : LongInt) : LongInt;
Var H, Ac, R, N : LongInt;
Begin
  ReadWhole := -1;
  H := 0; Ac := 0;
  If DosOpen(Z(SavDir + Name), LongInt(@H), LongInt(@Ac), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    H := 0;
    If DosOpen(Z('C:\' + Name), LongInt(@H), LongInt(@Ac), 0, 0, 1, $40, 0) <> 0 Then Exit;
  End;
  N := 0;
  Repeat
    Ac := 0;
    R := DosRead(H, LongInt(Buf) + N, MinI(65536, Max - N), LongInt(@Ac));
    If (R <> 0) Then Break;
    N := N + Ac;
  Until (Ac = 0) Or (N >= Max);
  Dummy := DosClose(H);
  ReadWhole := N;
End;

Function WriteWhole(Name : String; Buf : PBA; N : LongInt) : Boolean;
Var H, Ac, R, W : LongInt;
Begin
  WriteWhole := False;
  H := 0; Ac := 0;
  If DosOpen(Z(SavDir + Name), LongInt(@H), LongInt(@Ac), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    H := 0;
    If DosOpen(Z('C:\' + Name), LongInt(@H), LongInt(@Ac), 0, 0, $12, $41, 0) <> 0 Then Exit;
  End;
  W := 0;
  While W < N Do
  Begin
    Ac := 0;
    R := DosWrite(H, LongInt(Buf) + W, MinI(65536, N - W), LongInt(@Ac));
    If (R <> 0) Or (Ac <= 0) Then Break;
    W := W + Ac;
  End;
  Dummy := DosClose(H);
  WriteWhole := W = N;
End;

{ un bloc : W vrai = vers le tampon ; chaque bloc est precede de sa taille }
Procedure SvBlock(A, N : LongInt; W : Boolean);
Var L : LongInt;
Begin
  If Not SvOk Then Exit;
  If SvPos + N + 4 > SvMax Then Begin SvOk := False; Exit; End;
  If W Then
  Begin
    Move(N, SaveBuf^[SvPos], 4);
    Move(Pointer(A)^, SaveBuf^[SvPos + 4], N);
  End
  Else
  Begin
    Move(SaveBuf^[SvPos], L, 4);
    If L <> N Then Begin SvOk := False; Exit; End;
    If Not SvDry Then Move(SaveBuf^[SvPos + 4], Pointer(A)^, N)
    Else If N = 4 Then
    Begin
      Move(SaveBuf^[SvPos + 4], L, 4);
      If (SvPos = 0) And (L <> SAVETAG) And (L <> SAVETAG2) And (L <> SAVETAG3) Then SvOk := False;
      If SvPos = 0 Then Begin If L = SAVETAG3 Then SvVer := 3 Else If L = SAVETAG2 Then SvVer := 2 Else SvVer := 1; End;
    End;
  End;
  SvPos := SvPos + N + 4;
End;

Procedure SvAll(W : Boolean);
Var Tg, Nl, Nv : LongInt;
Begin
  SvOk := True;
  SvPos := 0;
  Tg := SAVETAG3;
  If W And (SvForce = 2) Then Tg := SAVETAG2;
  If W And (SvForce = 1) Then Tg := SAVETAG;
  SvBlock(LongInt(@Tg), 4, W);
  If W Then Begin If SvForce > 0 Then SvVer := SvForce Else SvVer := 3; End
  Else If Not SvDry Then
  Begin
    If Tg = SAVETAG3 Then SvVer := 3 Else If Tg = SAVETAG2 Then SvVer := 2 Else If Tg = SAVETAG Then SvVer := 1 Else SvOk := False;
  End;
  { VIV1 et VIV2 : 8 terrains et 3 vehicules }
  If SvVer >= 3 Then Nl := NLOT Else Nl := NLOT0;
  If SvVer >= 3 Then Nv := NVEH Else Nv := NVEH0;
  SvBlock(LongInt(@Lot), SizeOf(Lot[0]) * Nl, W);
  SvBlock(LongInt(@Per), SizeOf(Per), W);
  SvBlock(LongInt(@Fam), SizeOf(Fam), W);
  SvBlock(LongInt(@RelD), SizeOf(RelD), W);
  SvBlock(LongInt(@RelL), SizeOf(RelL), W);
  SvBlock(LongInt(@RelF), SizeOf(RelF), W);
  SvBlock(LongInt(@PerBio), SizeOf(PerBio), W);
  SvBlock(LongInt(@Day), 4, W); SvBlock(LongInt(@Minute), 4, W); SvBlock(LongInt(@SubStep), 4, W);
  SvBlock(LongInt(@NextId), 4, W); SvBlock(LongInt(@NextBillDay), 4, W);
  SvBlock(LongInt(@CurLot), 4, W); SvBlock(LongInt(@CurFam), 4, W);
  SvBlock(LongInt(@Act), SizeOf(Act), W);
  SvBlock(LongInt(@SelA), 4, W); SvBlock(LongInt(@PizzaAt), 4, W);
  SvBlock(LongInt(@NewsDay), 4, W); SvBlock(LongInt(@BillDay0), 4, W); SvBlock(LongInt(@MailDone), 4, W);
  SvBlock(LongInt(@VSt), SizeOf(VSt[0]) * Nv, W); SvBlock(LongInt(@VX), SizeOf(VX[0]) * Nv, W);
  SvBlock(LongInt(@VKind), SizeOf(VKind[0]) * Nv, W); SvBlock(LongInt(@VFor), SizeOf(VFor[0]) * Nv, W);
  SvBlock(LongInt(@VT), SizeOf(VT[0]) * Nv, W); SvBlock(LongInt(@VStop), SizeOf(VStop[0]) * Nv, W);
  SvBlock(LongInt(@VCol), SizeOf(VCol[0]) * Nv, W);
  SvBlock(LongInt(@LastWork), SizeOf(LastWork), W); SvBlock(LongInt(@BusUp), SizeOf(BusUp), W);
  SvBlock(LongInt(@CurbX), 4, W);
  { phase 2a (VIV2) : cycle de la vie, famille, ecole }
  If SvVer >= 2 Then
  Begin
    SvBlock(LongInt(@PX), SizeOf(PX), W);
    SvBlock(LongInt(@AgingOn), 4, W);
    SvBlock(LongInt(@PtGo), SizeOf(PtGo), W);
    SvBlock(LongInt(@VisLeave), SizeOf(VisLeave), W);
    SvBlock(LongInt(@UniTm), SizeOf(UniTm), W);
  End;
  { phase 2b (VIV3) : etages, sante, services, evenements, sorties }
  If SvVer >= 3 Then
  Begin
    SvBlock(LongInt(@Up), SizeOf(Up), W);
    SvBlock(LongInt(@ALv), SizeOf(ALv), W);
    SvBlock(LongInt(@ClSt), SizeOf(ClSt), W); SvBlock(LongInt(@ClT), SizeOf(ClT), W); SvBlock(LongInt(@ClDn), SizeOf(ClDn), W);
    SvBlock(LongInt(@PY), SizeOf(PY), W);
    SvBlock(LongInt(@FX), SizeOf(FX), W);
    SvBlock(LongInt(@Ev), SizeOf(Ev), W);
    SvBlock(LongInt(@TripIn), SizeOf(TripIn), W);
    SvBlock(LongInt(@PanicT), SizeOf(PanicT), W);
  End;
End;

{ partie VIV1 (phase 1) : valeurs de depart de la phase 2a, nouveaux
  numeros des interactions sociales dans les files }
Procedure SvUpgrade;
Var P, A, K : LongInt;
Begin
  For P := 0 To MAXP - 1 Do If Per[P].Used <> 0 Then InitPx(P);
  For A := 0 To MAXACT - 1 Do
  Begin
    For K := 0 To 7 Do If Act[A].QK[K] >= 40 Then Act[A].QK[K] := Act[A].QK[K] + IX_SHIFT1;
    For K := 0 To 9 Do If Act[A].DecK[K] >= 40 Then Act[A].DecK[K] := Act[A].DecK[K] + IX_SHIFT1;
    AgeFx[A] := 0; PtGo[A] := 0; VisLeave[A] := 0; UniTm[A] := 0;
  End;
End;

Function SaveGame(Name : String) : Boolean;
Var Lv : LongInt;
Begin
  SaveGame := False;
  If SaveBuf = Nil Then Exit;
  SvMax := SAVEMAX; SvDry := False;
  { le terrain joue est enregistre au rez-de-chaussee }
  Lv := CurLv;
  SwLevel(0);
  SvAll(True);
  SwLevel(Lv);
  If Not SvOk Then Exit;
  SaveGame := WriteWhole(Name, SaveBuf, SvPos);
End;

{ partie VIV1 ou VIV2 : les terrains communautaires et l'etage de la
  phase 2b sont construits, aucun evenement en cours }
Procedure SvUpgrade3;
Var K : LongInt;
Begin
  FillChar(Up, SizeOf(Up), 0);
  BuildChapel; BuildHospital; BuildMuseum; BuildSchool;
  For K := NVEH0 To NVEH - 1 Do VSt[K] := 0;
  FillChar(PY, SizeOf(PY), 0); FillChar(FX, SizeOf(FX), 0);
  FillChar(ALv, SizeOf(ALv), 0); FillChar(ClSt, SizeOf(ClSt), 0);
  FillChar(ClT, SizeOf(ClT), 0); FillChar(ClDn, SizeOf(ClDn), 0);
  FillChar(Ev, SizeOf(Ev), 0); Ev.TripSt := 0;
End;

{ relit une partie ; en cas d'erreur, rien n'est change (copie de secours) }
Function LoadGame(Name : String) : Boolean;
Var N : LongInt;
Begin
  LoadGame := False;
  If SaveBuf = Nil Then Exit;
  N := ReadWhole(Name, SaveBuf, SAVEMAX);
  If N < 8 Then Exit;
  SvMax := N;
  { verification a blanc : en-tete et tailles, puis lecture }
  SvDry := True;
  SvAll(False);
  SvDry := False;
  If Not SvOk Then Exit;
  SwLevel(0);
  SvAll(False);
  If Not SvOk Then Exit;
  If SvVer < 2 Then SvUpgrade;
  If SvVer < 3 Then SvUpgrade3;
  BgFull := True; QReady := 0;
  CurLv := 0; ViewLv := 0; UnLift := 0;
  If CurLot >= 0 Then
  Begin
    SwLevel(1); BuildOcc(CurLot); FindRooms(CurLot); SwLevel(0);
    FindRooms(CurLot); BuildOcc(CurLot); FindCurb;
  End;
  If SvVer < 3 Then EvReset;
  LoadGame := True;
End;

{ ---- reglages ---- }
Procedure SaveCfg;
Var S : String; B : Array[0..511] Of Byte; N, K : LongInt;
Begin
  S := 'Son=' + IStr(SoundOn) + #13#10 + 'Musique=' + IStr(MusicOn) + #13#10 + 'Autonomie=' + IStr(AutoLevel) + #13#10 +
    'Murs=' + IStr(WallMode) + #13#10 + 'Zoom=' + IStr(ZoomLv) + #13#10 + 'Vitesse=' + IStr(SpeedSave) + #13#10 +
    'Vieillissement=' + IStr(AgingOn) + #13#10 + 'MortsAccidentelles=' + IStr(AccDeath) + #13#10;
  N := Length(S);
  For K := 1 To N Do B[K - 1] := Ord(S[K]);
  Dummy := LongInt(WriteWhole('VIVEO.INI', @B, N));
End;

Procedure LoadCfgV;
Var B : Array[0..511] Of Byte; N, K, V : LongInt; Lin, Key : String;
Begin
  N := ReadWhole('VIVEO.INI', @B, 500);
  If N <= 0 Then Exit;
  Lin := '';
  For K := 0 To N Do
  Begin
    If (K = N) Or (B[K] = 10) Or (B[K] = 13) Then
    Begin
      If Pos('=', Lin) > 1 Then
      Begin
        Key := Copy(Lin, 1, Pos('=', Lin) - 1);
        V := SVal(Copy(Lin, Pos('=', Lin) + 1, 10));
        If Key = 'Son' Then SoundOn := Clamp(V, 0, 1)
        Else If Key = 'Musique' Then MusicOn := Clamp(V, 0, 1)
        Else If Key = 'Autonomie' Then AutoLevel := Clamp(V, 0, 2)
        Else If Key = 'Murs' Then WallMode := Clamp(V, 0, 2)
        Else If Key = 'Zoom' Then ZoomLv := Clamp(V, 0, 1)
        Else If Key = 'Vitesse' Then SpeedSave := Clamp(V, 1, 10)
        Else If Key = 'Vieillissement' Then AgingOn := Clamp(V, 0, 1)
        Else If Key = 'MortsAccidentelles' Then AccDeath := Clamp(V, 0, 1);
      End;
      Lin := '';
    End
    Else If Length(Lin) < 60 Then Lin := Lin + Chr(B[K]);
  End;
End;

{ ==================================================================== }
{ Partie 22 : minuterie, souris, clavier, menus, fenetre PM              }
{ ==================================================================== }
{ Toutes les 40 ms : la simulation avance (un pas a x1, trois a x3, dix a
  x10 ; en demonstration, autant que possible en 30 ms), puis l'image
  est refaite et seules les bandes qui ont change sont envoyees a PM
  (BlitDiff). La duree de chaque top est mesuree (Options -> Mesures, et
  journal COM1 en /AUTO). }

Const
  CM_NEW = 2001; CM_SAVE = 2002; CM_SAVEAS = 2003; CM_LOAD = 2004; CM_QUIT = 2005; CM_TITLE = 2006;
  CM_MQUART = 2010; CM_MVIE = 2011; CM_MACHAT = 2012; CM_MCONSTR = 2013; CM_MCREATE = 2014;
  CM_NEXTV = 2020; CM_FICHE = 2021; CM_SOUV = 2022; CM_TREE = 2023; CM_FIN = 2024; CM_BUDGET = 2025;
  CM_CENTER = 2026; CM_PHOTO = 2027;
  CM_ZIN = 2030; CM_ZOUT = 2031; CM_ROTL = 2032; CM_ROTR = 2033; CM_WBAS = 2034; CM_WCOUPE = 2035;
  CM_WHAUT = 2036; CM_PLAN = 2037; CM_UPLV = 2038; CM_DNLV = 2039; CM_DEATHS = 2052; CM_OUTING = 2028;
  CM_GOHOME = 2029;
  CM_SP0 = 2040; CM_SP1 = 2041; CM_SP3 = 2042; CM_SP10 = 2043; CM_AUT0 = 2044; CM_AUT1 = 2045; CM_AUT2 = 2046;
  CM_SOUND = 2047; CM_MUSIC = 2048; CM_PAD = 2049; CM_STATS = 2050; CM_AGING = 2051;
  CM_GUIDE = 2060; CM_RULES = 2061; CM_KEYS = 2062; CM_PENS = 2063; CM_ABOUT = 2064;

Var
  PrvB : PBA;
  PrvOk, BtDlg0, SpeedHold, AutoDays, EcranArg, VieArg, AutoT0, TickMs : LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  StatHourMs, StatHourN, StatHourMax : LongInt;

Procedure Resize(W, H : LongInt);
Begin
  CW := Clamp(W, 320, MaxVW); CH := Clamp(H, 240, MaxVH);
  ScrW := (CW + 3) And Not 3; ScrH := CH;
  HdrInit(LongInt(@BmiV), ScrW, ScrH);
  VW := CW; VH := CH - PanH;
  PrvOk := 0;
End;

Procedure Blit(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := 0; P[2] := CW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := CW; P[7] := CH;
  Dummy := GpiDrawBits(H, LongInt(Scr), LongInt(@BmiV), 4, LongInt(@P), $CC, 0);
  If PrvB <> Nil Then Move(Scr^[0], PrvB^[0], ScrW * ScrH);
  PrvOk := 1;
End;

Procedure BlitDiff(H : LongInt);
Var P : Array[0..7] Of LongInt; W4, Y0, Y1, R, O, Xa, Xb, Bx1, Bx2 : LongInt; Sl, Pl2 : PLA;
Begin
  If (PrvB = Nil) Or (PrvOk = 0) Then
  Begin
    Blit(H);
    Exit;
  End;
  Sl := PLA(Scr); Pl2 := PLA(PrvB);
  W4 := ScrW Div 4;
  Y0 := 0;
  While Y0 < CH Do
  Begin
    Y1 := MinI(CH, Y0 + 16);
    Bx1 := W4; Bx2 := -1;
    For R := Y0 To Y1 - 1 Do
    Begin
      O := R * W4;
      Xa := 0;
      While (Xa < W4) And (Sl^[O + Xa] = Pl2^[O + Xa]) Do Inc(Xa);
      If Xa < W4 Then
      Begin
        Xb := W4 - 1;
        While Sl^[O + Xb] = Pl2^[O + Xb] Do Dec(Xb);
        If Xa < Bx1 Then Bx1 := Xa;
        If Xb > Bx2 Then Bx2 := Xb;
        Move(Sl^[O + Xa], Pl2^[O + Xa], (Xb - Xa + 1) * 4);
      End;
    End;
    If Bx2 >= 0 Then
    Begin
      P[0] := Bx1 * 4; P[1] := Y0; P[2] := MinI(CW, Bx2 * 4 + 4); P[3] := Y1;
      P[4] := P[0]; P[5] := Y0; P[6] := P[2]; P[7] := Y1;
      If P[2] > P[0] Then Dummy := GpiDrawBits(H, LongInt(Scr), LongInt(@BmiV), 4, LongInt(@P), $CC, 0);
    End;
    Y0 := Y1;
  End;
End;

{ ---- camera ---- }
Procedure CenterOnW(X, Y : LongInt);
Begin
  CanvasSetup;
  ProjW(X, Y, 0);
  ViewX := Clamp(PSx - VW Div 2, 0, MaxI(0, ZW - VW));
  ViewY := Clamp(PSy - VH Div 2, 0, MaxI(0, ZH - VH));
End;

Procedure ViewCenterW(Var X, Y : LongInt);
Begin
  CanvasSetup;
  UnProj(ViewX + VW Div 2, ViewY + VH Div 2, X, Y);
  X := Clamp(X, -MARG * QT, (LW + MARG) * QT); Y := Clamp(Y, -MARG * QT, (LH + MARG) * QT);
End;

Procedure SetZoom(Z : LongInt);
Var X, Y : LongInt;
Begin
  Z := Clamp(Z, 0, 1);
  If (Z = ZoomLv) And (Sc = 256 + Z * 128) Then Exit;
  ViewCenterW(X, Y);
  ZoomLv := Z;
  Sc := 256 + Z * 128;
  CenterOnW(X, Y);
  BgFull := True;
End;

Procedure Rotate(D : LongInt);
Var X, Y : LongInt;
Begin
  ViewCenterW(X, Y);
  CamRot := (CamRot + D) And 3;
  CenterOnW(X, Y);
  BgFull := True;
End;

Procedure CenterSel;
Begin
  If (SelA >= 0) And (Act[SelA].Used <> 0) And (Act[SelA].Away = 0) Then CenterOnW(Act[SelA].X, Act[SelA].Y)
  Else CenterOnW(LW * QT Div 2, LH * QT Div 2 + QT);
End;

{ ---- modes ---- }
Procedure PlayLot(L : LongInt);
Begin
  If (L < 0) Or (Lot[L].Fam < 0) Then Exit;
  Sc := 256 + ZoomLv * 128;
  EnterLot(L, Lot[L].Fam);
  CenterOnW(LW * QT Div 2, LH * QT Div 2 + QT);
  Mode := MD_VIE; DlgK := DK_NONE; Tab := TB_BESOINS;
  If AutoMode <> 0 Then Speed := 10 Else Speed := SpeedSave;
  PickO := -1; BuyT := 0; DragOn := 0; PlanOn := 0;
  GmStart;
  PostNote('Bienvenue chez les ' + Fam[CurFam].Name + ', ' + Lot[L].Adresse + '.', C_TEXT);
  PlaySnd(SN_DOOR);
End;

{ phase 2b : la famille choisie au quartier va directement (en taxi) sur
  un terrain communautaire ; elle en rentre par Viveo -> Rentrer }
Procedure VisitLot(L : LongInt);
Var A, K, V, A0 : LongInt;
Begin
  If (L < 0) Or (Lot[L].Kind <> LK_COMMU) Or (SelFam < 0) Or (Fam[SelFam].Lot < 0) Then Exit;
  Sc := 256 + ZoomLv * 128;
  EnterLot(L, SelFam);
  Mode := MD_VIE; DlgK := DK_NONE; Tab := TB_BESOINS;
  If AutoMode <> 0 Then Speed := 10 Else Speed := SpeedSave;
  PickO := -1; BuyT := 0; DragOn := 0; PlanOn := 0;
  GmStart;
  { la famille descend du taxi au bord du trottoir }
  A0 := -1; K := 0;
  For A := 0 To MAXACT - 1 Do
    If IsViv(A) And (Act[A].Kind = AK_FAM) And (Act[A].Away = 0) Then
    Begin
      If A0 < 0 Then
      Begin
        A0 := A;
        CallVeh(A0, VK_TAXI, 1);
        V := VehOf(A0);
        If V >= 0 Then Begin VX[V] := VStop[V]; VSt[V] := 5; VT[V] := 0; End;
      End;
      V := VehOf(A0);
      If V >= 0 Then Act[A].X := VX[V] + K * 16 - 30 Else Act[A].X := -2 * QT - K * 40;
      Act[A].Y := CURBY + 20; Act[A].Z := 0; ALv[A] := 0;
      Act[A].NWp := 0; Act[A].IWp := 0;
      AddWp(A, CurbX * QT + QT Div 2 + (K Mod 3) * 20 - 20, CURBY);
      AddWp(A, CurbX * QT + QT Div 2, (LH - 1) * QT + QT Div 2);
      AddMemory(Act[A].P, ME_OUTING, L);
      AspEvent(Act[A].P, EV_OUTING, -1);
      Inc(K);
    End;
  Townies(3);
  CenterOnW(CurbX * QT, (LH - 4) * QT);
  PostNote('Les ' + Fam[CurFam].Name + ' visitent : ' + Lot[L].Name + '.', C_TEXT);
  PlaySnd(SN_DOOR);
End;

Procedure SetMarks; Forward;

{ etage regarde (phase 2b) : l'interface travaille sur ce niveau }
Procedure SetViewLv(Lv : LongInt);
Begin
  If (CurLot < 0) Or (Lv < 0) Or (Lv > 1) Then Exit;
  If (Lv = 1) And (Up[CurLot].Has = 0) And (Mode <> MD_CONSTR) Then
  Begin
    PostNote('Cette maison n''a pas d'''#130'tage (mode Construction : plancher de l'''#130'tage).', C_RED);
    Exit;
  End;
  If Mode = MD_ACHAT Then AchatCancel;
  ViewLv := Lv;
  SwLevel(Lv);
  If Lv = 1 Then UnLift := FLOORQ Else UnLift := 0;
  BgFull := True;
  If Lv = 1 Then PostNote(#144'tage sup'#130'rieur (Fin : rez-de-chauss'#130'e).', C_TEXT)
  Else PostNote('Rez-de-chauss'#130'e (Origine : '#130'tage).', C_TEXT);
  SetMarks;
End;

Procedure SetMode(M : LongInt);
Begin
  If M = Mode Then Exit;
  If M = MD_QUARTIER Then Begin ViewLv := 0; SwLevel(0); UnLift := 0; End;
  If (Mode = MD_ACHAT) And (PickO >= 0) Then AchatCancel;
  If Mode = MD_CONSTR Then DragOn := 0;
  If ((M = MD_VIE) Or (M = MD_ACHAT) Or (M = MD_CONSTR)) And (CurLot < 0) Then
  Begin
    PostNote('Choisissez d''abord une famille au Quartier.', C_RED);
    M := MD_QUARTIER;
  End;
  If (M = MD_ACHAT) Or (M = MD_CONSTR) Then
  Begin
    If (Mode = MD_VIE) And (Speed <> 0) Then SpeedHold := Speed;
    Speed := 0;
    BuyT := 0; PickO := -1;
  End;
  If (M = MD_VIE) And ((Mode = MD_ACHAT) Or (Mode = MD_CONSTR)) Then
  Begin
    If SpeedHold > 0 Then Speed := SpeedHold Else Speed := SpeedSave;
    AllUnstick;
  End;
  If M = MD_CREATE Then CrInit;
  If M = MD_QUARTIER Then
  Begin
    If (Mode = MD_VIE) And (Speed <> 0) Then SpeedHold := Speed;
    If (CurLot >= 0) Then QSelL := CurLot;
    If CurFam >= 0 Then SelFam := CurFam;
  End;
  Mode := M; DlgK := DK_NONE;
  BgFull := BgFull Or (M = MD_VIE) Or (M = MD_ACHAT) Or (M = MD_CONSTR);
  PlaySnd(SN_CLICK);
End;

Procedure NextViveo;
Var K, A : LongInt;
Begin
  For K := 1 To MAXACT Do
  Begin
    A := (SelA + K) Mod MAXACT;
    If (Act[A].Used <> 0) And (Act[A].Kind = AK_FAM) And (Act[A].Away = 0) Then
    Begin
      SelA := A;
      CenterSel;
      Exit;
    End;
  End;
End;

Procedure DoSave(Name : String);
Begin
  If SaveGame(Name) Then PostNote('Partie enregistr'#130'e dans ' + Name + '.', C_GREEN)
  Else PostNote('Impossible d''enregistrer ' + Name + '.', C_RED);
End;

Procedure DoLoad(Name : String);
Begin
  If LoadGame(Name) Then
  Begin
    PostNote('Partie charg'#130'e (' + Name + ').', C_GREEN);
    DlgK := DK_NONE; PickO := -1; BuyT := 0;
    If (CurLot >= 0) And (CurFam >= 0) Then
    Begin
      Sc := 256 + ZoomLv * 128;
      CenterSel;
      Mode := MD_VIE;
      If Speed = 0 Then Speed := SpeedSave;
    End
    Else Mode := MD_QUARTIER;
  End
  Else PostNote('Aucune partie lisible (' + Name + ').', C_RED);
End;

Procedure DoAsk(K : LongInt);
Begin
  DlgK := DK_NONE;
  Case K Of
    AS_NEWGAME :
      Begin
        NewNeighborhood;
        FillChar(Act, SizeOf(Act), 0);
        FillChar(PerBio, SizeOf(PerBio), 0);
        CurLot := -1; CurFam := -1; SelFam := -1; QSelL := -1;
        QReady := 0; Mode := MD_TITLE;
      End;
    AS_QUIT : WantQuit := 1;
    AS_LOAD : DoLoad(SaveFile);
  End;
End;

Procedure OpenFiche(P : LongInt);
Begin
  If P < 0 Then Exit;
  DlgP := P; DlgK := DK_FICHE;
End;

Function SelP : LongInt;
Begin
  SelP := -1;
  If (SelA >= 0) And (Act[SelA].Used <> 0) Then SelP := Act[SelA].P;
End;

{ ---- dessin de tout l'ecran ---- }
Procedure RenderAll;
Begin
  BtN := 0;
  Target(Scr, ScrW, ScrH, 1); NoClip;
  Move(IdentT, LutCur, 256);
  Case Mode Of
    MD_TITLE :
      Begin
        If QReady = 0 Then RenderQuartier;
        DrawTitle;
      End;
    MD_QUARTIER :
      Begin
        If QReady = 0 Then RenderQuartier;
        DrawQuartier;
        DrawNotes;
      End;
    MD_VIE :
      Begin
        DrawHouseView;
        DrawOverheads;
        DrawQueue;
        DrawNotes;
        DrawViePanel;
      End;
    MD_ACHAT :
      Begin
        DrawHouseView;
        DrawGhost;
        Text8Out(4, 4, 'Mode Achat - temps suspendu', C_WHITE, C_BLACK);
        DrawNotes;
        DrawAchatPanel;
      End;
    MD_CONSTR :
      Begin
        If PlanOn <> 0 Then DrawPlan
        Else
        Begin
          DrawHouseView;
          DrawBuildPreview;
          Text8Out(4, 4, 'Mode Construction - temps suspendu', C_WHITE, C_BLACK);
        End;
        DrawNotes;
        DrawConstrPanel;
      End;
    MD_CREATE : DrawCreate;
  End;
  Target(Scr, ScrW, ScrH, 1); NoClip;
  BtDlg0 := BtN;
  OpenPending;
  Case DlgK Of
    DK_MENU : DrawMenu;
    DK_SOUV : DrawSouv;
    DK_HERED : DrawHered;
    DK_BULL : DrawBulletinDlg;
    DK_CHANCE : DrawChance;
    DK_TEXT : DrawTextDlg;
    DK_FINANCE : DrawFinance;
    DK_PENSEES : DrawPensees;
    DK_JOBS : DrawJobs;
    DK_BUDGET : If CurFam >= 0 Then DrawBudget(CurFam) Else DrawBudget(SelFam);
    DK_ASK : DrawAsk;
    DK_SAVEAS : DrawSaveAs;
    DK_FICHE : DrawFiche;
    DK_TREE : DrawTree;
    DK_PHOTO : DrawPhoto;
  End;
End;

{ ---- boutons ---- }
Procedure DlgButton(Id : LongInt);
Var K, Kk : LongInt;
Begin
  PlaySnd(SN_CLICK);
  Kk := -1;
  Case DlgK Of
    DK_MENU :
      If (Id >= BT_MENU0) And (Id < BT_MENU0 + 16) Then MenuPick(Id - BT_MENU0) Else DlgK := DK_NONE;
    DK_TREE :
      If (Id = BT_TXTUP) And (DlgP >= 0) Then
      Begin
        If Per[DlgP].Mother >= 0 Then DlgP := Per[DlgP].Mother Else If Per[DlgP].Father >= 0 Then DlgP := Per[DlgP].Father;
      End
      Else If (Id = BT_TXTDN) And (DlgP >= 0) Then
      Begin
        For K := MAXP - 1 DownTo 0 Do If IsParentOf(DlgP, K) Then Kk := K;
        If Kk >= 0 Then DlgP := Kk;
      End
      Else If (Id >= BT_TREE0) And (Id < BT_TREE0 + NTRB) Then
      Begin
        If Id - BT_TREE0 < TrN Then DlgP := TrP[Id - BT_TREE0];
      End
      Else If Id = BT_CLOSE Then DlgK := DK_NONE;
    DK_SOUV :
      Begin
        If Id = BT_TXTUP Then SouvTop := MaxI(0, SouvTop - 3)
        Else If Id = BT_TXTDN Then SouvTop := SouvTop + 3
        Else If Id = BT_CLOSE Then DlgK := DK_FICHE;
      End;
    DK_CHANCE :
      If (Id = BT_CH0) Or (Id = BT_CH1) Then
      Begin
        ChanceResult(Id - BT_CH0);
        DlgK := DK_NONE;
        If (Speed = 0) And (SpeedSave > 0) Then Speed := SpeedSave;
      End;
    DK_HERED, DK_BULL :
      If (Id = BT_CLOSE) Or (Id = BT_OK) Then
      Begin
        DlgK := DK_NONE;
        If (Speed = 0) And (SpeedSave > 0) Then Speed := SpeedSave;
      End;
    DK_TEXT :
      Begin
        If Id = BT_TXTUP Then TxtTop := MaxI(0, TxtTop - 6)
        Else If Id = BT_TXTDN Then Begin If TxtTop + 18 < TxtN Then TxtTop := TxtTop + 6; End
        Else If Id = BT_CLOSE Then DlgK := DK_NONE;
      End;
    DK_JOBS :
      Begin
        If (Id >= BT_JOB0) And (Id < BT_JOB0 + 3) Then AcceptJob(Id - BT_JOB0);
        If (Id = BT_CLOSE) Or ((Id >= BT_JOB0) And (Id < BT_JOB0 + 3)) Then DlgK := DK_NONE;
      End;
    DK_ASK :
      If Id = BT_YES Then DoAsk(AskAct) Else If Id = BT_NO Then DlgK := DK_NONE;
    DK_SAVEAS :
      If Id = BT_OK Then
      Begin
        If SaveName = '' Then SaveName := 'VIVEO';
        SaveFile := SaveName + '.SAV';
        DoSave(SaveFile);
        DlgK := DK_NONE;
      End
      Else If Id = BT_CANCEL Then DlgK := DK_NONE;
    DK_FICHE :
      If Id = BT_FICHE Then ShowSouvenirs(DlgP)
      Else If Id = BT_PENS Then DlgK := DK_TREE
      Else If Id = BT_CLOSE Then DlgK := DK_NONE;
    DK_BUDGET : If (Id = BT_BUDOK) Or (Id = BT_CLOSE) Then DlgK := DK_NONE;
  Else
    If (Id = BT_CLOSE) Or (Id = BT_OK) Then DlgK := DK_NONE;
  End;
End;

Procedure PanelButton(Id : LongInt);
Var K : LongInt;
Begin
  If Id <> BT_MENU0 Then PlaySnd(SN_CLICK);
  If Id = BT_MODEVIE Then SetMode(MD_VIE)
  Else If Id = BT_MODEACH Then SetMode(MD_ACHAT)
  Else If Id = BT_MODECON Then SetMode(MD_CONSTR)
  Else If Id = BT_MODEQUA Then SetMode(MD_QUARTIER)
  Else If (Id >= BT_SPEED0) And (Id < BT_SPEED0 + 4) Then
  Begin
    Case Id - BT_SPEED0 Of 0 : Speed := 0; 1 : Speed := 1; 2 : Speed := 3; Else Speed := 10; End;
    If Speed > 0 Then SpeedSave := Speed;
  End
  Else If (Id >= BT_TAB0) And (Id < BT_TAB0 + NTAB) Then Tab := Id - BT_TAB0
  Else If (Id >= BT_FAM0) And (Id < BT_FAM0 + MAXACT) Then
  Begin
    K := Id - BT_FAM0;
    If K = SelA Then CenterSel Else SelA := K;
  End
  Else If (Id >= BT_QUEUE0) And (Id < BT_QUEUE0 + 8) Then
  Begin
    If SelA >= 0 Then QCancel(SelA, Id - BT_QUEUE0);
  End
  Else If Id = BT_RELUP Then RelTop := MaxI(0, RelTop - 1)
  Else If Id = BT_RELDN Then Inc(RelTop)
  Else If Id = BT_FICHE Then OpenFiche(SelP)
  { Achat }
  Else If Id = BT_ROOM0 + 100 Then Begin CatMode := 0; CatSel := 0; CatTop := 0; End
  Else If Id = BT_ROOM0 + 101 Then Begin CatMode := 1; CatSel := 0; CatTop := 0; End
  Else If (Id >= BT_CAT0) And (Id < BT_CAT0 + 12) Then Begin CatSel := Id - BT_CAT0; CatTop := 0; End
  Else If (Id >= BT_ITEM0) And (Id < BT_ITEM0 + NOBJ) Then
  Begin
    If PickO >= 0 Then AchatCancel;
    K := Id - BT_ITEM0;
    If K < CatN Then Begin BuyT := CatList[K]; BuyR := 0; End;
  End
  Else If Id = BT_PREV Then CatTop := MaxI(0, CatTop - 6)
  Else If Id = BT_NEXT Then Begin If CatTop + 12 < CatN Then CatTop := CatTop + 6; End
  Else If Id = BT_ROT Then BuyR := (BuyR + 1) And 3
  Else If Id = BT_SELL Then AchatSell
  { Construction }
  Else If (Id >= BT_TOOL0) And (Id < BT_TOOL0 + NTOOL) Then
  Begin
    If (Tool = TL_STAIRS) And (Id - BT_TOOL0 = TL_STAIRS) Then ToolSub := (ToolSub + 1) And 3
    Else
    Begin
      Tool := Id - BT_TOOL0; DragOn := 0;
      If Tool = TL_FLOOR Then ToolSub := 1 Else ToolSub := 0;
    End;
  End
  Else If (Id >= BT_PAPER0) And (Id < BT_PAPER0 + 16) Then ToolSub := Id - BT_PAPER0
  Else If Id = BT_PLAN Then PlanOn := 1 - PlanOn
  { Quartier }
  Else If Id = BT_PLAY Then
  Begin
    If QSelL >= 0 Then PlayLot(QSelL);
  End
  Else If Id = BT_VISIT Then
  Begin
    If QSelL >= 0 Then VisitLot(QSelL);
  End
  Else If Id = BT_MOVE Then
  Begin
    If (QSelL >= 0) And (SelFam >= 0) Then
      If MoveIn(SelFam, QSelL) Then
      Begin
        PlayLot(QSelL);
        If Lot[QSelL].NObj = 0 Then SetMode(MD_CONSTR);
      End;
  End
  Else If Id = BT_NEWFAM Then SetMode(MD_CREATE)
  Else If Id = BT_FAMQ0 + MAXFAM Then QFamTop := MaxI(0, QFamTop - 1)
  Else If Id = BT_FAMQ0 + MAXFAM + 1 Then Inc(QFamTop)
  Else If (Id >= BT_FAMQ0) And (Id < BT_FAMQ0 + MAXFAM) Then
  Begin
    SelFam := Id - BT_FAMQ0;
    If Fam[SelFam].Lot >= 0 Then QSelL := Fam[SelFam].Lot;
  End
  Else If Id = BT_BUDOK + 50 Then DlgK := DK_BUDGET
  Else If Id = BT_QFIN Then DlgK := DK_FINANCE
  { titre }
  Else If (Id >= BT_TITLE0) And (Id < BT_TITLE0 + 5) Then
    Case Id - BT_TITLE0 Of
      TT_PLAY : PlayLot(0);
      TT_QUART : SetMode(MD_QUARTIER);
      TT_NEWF : SetMode(MD_CREATE);
      TT_LOAD : DoLoad(SaveFile);
      TT_QUIT : WantQuit := 1;
    End;
End;

{ ---- souris ---- }
Procedure ViewClick(X, Y : LongInt; Right : Boolean);
Var A, B, Id, Cx, Cy, Tx, Ty : LongInt;
Begin
  Case Mode Of
    MD_VIE :
      Begin
        If Right Then Exit;
        B := -1;
        For A := 0 To MAXACT - 1 Do
          If (X >= AX1[A]) And (X <= AX2[A]) And (Y >= AY1[A]) And (Y <= AY2[A]) Then B := A;
        If B >= 0 Then
        Begin
          If (Act[B].Kind = AK_FAM) And (B <> SelA) And (SelA >= 0) And (Act[SelA].Away <> 0) Then SelA := B
          Else MenuForActor(B, X, Y);
          Exit;
        End;
        Cx := X + ViewX; Cy := Y + ViewY;
        If (IdB = Nil) Or (Cx < 0) Or (Cy < 0) Or (Cx >= ZW) Or (Cy >= ZH) Then Exit;
        Id := IdB^[Cy * ZW + Cx];
        If (Id >= 1) And (Id <= 249) And (Id - 1 < Lot[CurLot].NObj) Then MenuForObj(Id - 1, X, Y)
        Else If (Id = 0) Or (Id = 251) Then
        Begin
          If MouseTile(X, Y, Tx, Ty) And Walkable(Tx, Ty) And (SelA >= 0) And (Act[SelA].Away = 0) Then
          Begin
            A := Ty * LW + Tx;
            If ALv[SelA] <> ViewLv Then A := A + 1000 * (ViewLv + 1);
            If QPush(SelA, IX_GOTO, -1, A, 0) Then PlaySnd(SN_CLICK);
          End;
        End;
      End;
    MD_ACHAT : AchatClick(X, Y, Right);
    MD_CONSTR :
      If PlanOn = 0 Then
      Begin
        If Right Then DragOn := 0 Else ConstrDown(X, Y);
      End;
    MD_QUARTIER :
      Begin
        A := QLotAt(X, Y);
        If A >= 0 Then Begin QSelL := A; PlaySnd(SN_CLICK); End;
      End;
  End;
End;

Procedure MouseDown(Mp1 : LongInt; Right : Boolean);
Var X, Y, Id, K : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  MouseX := X; MouseY := Y;
  If DlgK <> DK_NONE Then
  Begin
    If Right Then Begin If DlgK = DK_MENU Then DlgK := DK_NONE; Exit; End;
    { recherche limitee aux boutons de la boite }
    Id := -1;
    For K := BtN - 1 DownTo BtDlg0 Do
      If (Id < 0) And (X >= BtX1[K]) And (X <= BtX2[K]) And (Y >= BtY1[K]) And (Y <= BtY2[K]) Then Id := BtId[K];
    If Id >= 0 Then DlgButton(Id)
    Else If DlgK = DK_MENU Then DlgK := DK_NONE;
    Exit;
  End;
  If Mode = MD_CREATE Then
  Begin
    If Right Then Exit;
    Id := BtHit(X, Y);
    If Id >= 0 Then
      If CrClick(Id, X, Y) Then
      Begin
        If SelFam >= 0 Then
        Begin
          Mode := MD_QUARTIER; QSelL := -1; DlgK := DK_BUDGET;
        End
        Else If CurLot >= 0 Then Mode := MD_VIE
        Else Mode := MD_TITLE;
        If (CrBack = MD_TITLE) And (SelFam < 0) Then Mode := MD_TITLE;
      End;
    Exit;
  End;
  Id := BtHit(X, Y);
  If (Id >= 0) And Not Right Then Begin PanelButton(Id); Exit; End;
  If (Mode <> MD_TITLE) And (Y < VH) Then ViewClick(X, Y, Right);
  If (Mode = MD_ACHAT) And Right Then Exit;
End;

Procedure MouseMoveV(Mp1 : LongInt);
Var X, Y : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  MouseX := X; MouseY := Y;
  If DlgK <> DK_NONE Then Exit;
  If Mode = MD_QUARTIER Then
  Begin
    If Y < VH Then QHover := QLotAt(X, Y) Else QHover := -1;
  End
  Else If (Mode = MD_CONSTR) And (DragOn <> 0) Then ConstrMove(X, Y);
End;

Procedure MouseUpV(Mp1 : LongInt);
Begin
  If (Mode = MD_CONSTR) And (DragOn <> 0) And (DlgK = DK_NONE) Then ConstrUp;
End;

Procedure MouseDbl(Mp1 : LongInt);
Var X, Y, L : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  If (Mode = MD_QUARTIER) And (DlgK = DK_NONE) And (Y < VH) Then
  Begin
    L := QLotAt(X, Y);
    If (L >= 0) And (Lot[L].Fam >= 0) And (Lot[L].Kind <> LK_COMMU) Then PlayLot(L);
  End;
End;

{ ---- menus de la fenetre ---- }
Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  If Frame = 0 Then Exit;
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);   { masque = coche, valeur = 0 }
End;

Procedure SetMarks;
Begin
  SetMark(CM_MQUART, Mode = MD_QUARTIER); SetMark(CM_MVIE, Mode = MD_VIE); SetMark(CM_MACHAT, Mode = MD_ACHAT);
  SetMark(CM_MCONSTR, Mode = MD_CONSTR); SetMark(CM_MCREATE, Mode = MD_CREATE);
  SetMark(CM_WBAS, WallMode = WM_BAS); SetMark(CM_WCOUPE, WallMode = WM_COUPE); SetMark(CM_WHAUT, WallMode = WM_HAUT);
  SetMark(CM_PLAN, PlanOn <> 0);
  SetMark(CM_SP0, Speed = 0); SetMark(CM_SP1, Speed = 1); SetMark(CM_SP3, Speed = 3); SetMark(CM_SP10, Speed = 10);
  SetMark(CM_AUT0, AutoLevel = 0); SetMark(CM_AUT1, AutoLevel = 1); SetMark(CM_AUT2, AutoLevel = 2);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0); SetMark(CM_PAD, PadUse <> 0);
  SetMark(CM_AGING, AgingOn <> 0); SetMark(CM_DEATHS, AccDeath <> 0);
  SetMark(CM_UPLV, ViewLv = 1); SetMark(CM_DNLV, ViewLv = 0);
END;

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
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1001, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...');
  MItem(MIS_TEXT, 0, CM_TITLE, #144'cran ~titre');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + #9 + 'Ctrl+S');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_LOAD, '~Charger...' + #9 + 'Ctrl+O');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Mode');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_MQUART, '~Quartier' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_MVIE, '~Vie' + #9 + 'F2');
  MItem(MIS_TEXT, 0, CM_MACHAT, '~Achat' + #9 + 'F3');
  MItem(MIS_TEXT, 0, CM_MCONSTR, '~Construction' + #9 + 'F4');
  MItem(MIS_TEXT, 0, CM_MCREATE, 'C~r'#130'ation de Viv'#130'o' + #9 + 'F5');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1003, '~Viv'#130'o');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEXTV, 'Viv'#130'o ~suivant' + #9 + 'Tab');
  MItem(MIS_TEXT, 0, CM_CENTER, '~Centrer la vue' + #9 + 'C');
  MSep;
  MItem(MIS_TEXT, 0, CM_FICHE, '~Fiche...');
  MItem(MIS_TEXT, 0, CM_SOUV, 'S~ouvenirs...');
  MItem(MIS_TEXT, 0, CM_TREE, '~Arbre familial...');
  MItem(MIS_TEXT, 0, CM_PHOTO, '~Photo de famille...');
  MSep;
  MItem(MIS_TEXT, 0, CM_OUTING, 'Sortir en ~ville...');
  MItem(MIS_TEXT, 0, CM_GOHOME, 'R~entrer '#133' la maison');
  MSep;
  MItem(MIS_TEXT, 0, CM_FIN, 'F~inances...');
  MItem(MIS_TEXT, 0, CM_BUDGET, '~Budget de d'#130'part...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1004, 'A~ffichage');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_ZIN, '~Rapprocher' + #9 + '+');
  MItem(MIS_TEXT, 0, CM_ZOUT, '~'#144'loigner' + #9 + '-');
  MItem(MIS_TEXT, 0, CM_ROTL, 'Tourner '#133' ~gauche' + #9 + 'Pg.Pr'#130'c');
  MItem(MIS_TEXT, 0, CM_ROTR, 'Tourner '#133' ~droite' + #9 + 'Pg.Suiv');
  MSep;
  MItem(MIS_TEXT, 0, CM_WBAS, 'Murs ~bas');
  MItem(MIS_TEXT, 0, CM_WCOUPE, 'Murs ~coup'#130's' + #9 + 'M');
  MItem(MIS_TEXT, 0, CM_WHAUT, 'Murs ~hauts');
  MSep;
  MItem(MIS_TEXT, 0, CM_UPLV, #144'tage ~sup'#130'rieur' + #9 + 'Origine');
  MItem(MIS_TEXT, 0, CM_DNLV, #144'tage ~inf'#130'rieur' + #9 + 'Fin');
  MSep;
  MItem(MIS_TEXT, 0, CM_PLAN, '~Vue de dessus' + #9 + 'D');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1005, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SP0, '~Pause' + #9 + '1');
  MItem(MIS_TEXT, 0, CM_SP1, 'Vitesse x~1' + #9 + '2');
  MItem(MIS_TEXT, 0, CM_SP3, 'Vitesse x~3' + #9 + '3');
  MItem(MIS_TEXT, 0, CM_SP10, 'Vitesse x1~0' + #9 + '4');
  MSep;
  MItem(MIS_TEXT, 0, CM_AUT0, 'Autonomie ~faible');
  MItem(MIS_TEXT, 0, CM_AUT1, 'Autonomie ~normale');
  MItem(MIS_TEXT, 0, CM_AUT2, 'Autonomie ~libre');
  MSep;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique');
  MItem(MIS_TEXT, 0, CM_AGING, '~Vieillissement');
  MItem(MIS_TEXT, 0, CM_DEATHS, 'Morts a~ccidentelles');
  MItem(MIS_TEXT, 0, CM_PAD, 'M~anette');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, 'M~esures...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1006, 'Ai~de');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_GUIDE, '~Guide du d'#130'butant...');
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles...');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes...');
  MSep;
  MItem(MIS_TEXT, 0, CM_PENS, '~Pens'#130'es du Viv'#130'o...' + #9 + 'P');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, 'A ~propos de Viv'#130'o...');
  MenuClose;
  MenuClose;
End;

Procedure ShowStats;
Var K : LongInt;
Begin
  TxtClr('Mesures');
  If StatTicks > 0 Then TxtAdd('Dur'#130'e moyenne d''un top (simulation + image) : ' + IStr(StatMs Div StatTicks) + ' ms');
  TxtAdd('Dur'#130'e maximale d''un top : ' + IStr(StatMax) + ' ms');
  TxtAdd('Dernier rendu du terrain : ' + IStr(StatRenderMs) + ' ms');
  TxtAdd('Polygones dessin'#130's : ' + IStr(NPoly));
  TxtAdd('Tops mesur'#130's : ' + IStr(StatTicks));
  TxtAdd('Objets achet'#130's : ' + IStr(StatBought) + '   vendus : ' + IStr(StatSold) + '   travaux : ' + IStr(StatBuilt));
  TxtAdd('');
  TxtAdd('Journal :');
  For K := 0 To NLog - 1 Do TxtAdd(LogBuf[K]);
  ShowText;
End;

Procedure Command(C : LongInt);
Begin
  Case C Of
    CM_NEW : AskBox('Commencer une nouvelle partie ? La partie en cours sera perdue si elle n''est pas enregistr'#130'e.', AS_NEWGAME);
    CM_TITLE : Begin If Mode = MD_VIE Then SpeedHold := Speed; Mode := MD_TITLE; DlgK := DK_NONE; End;
    CM_SAVE : DoSave(SaveFile);
    CM_SAVEAS : Begin SaveName := Copy(SaveFile, 1, Pos('.', SaveFile + '.') - 1); DlgK := DK_SAVEAS; End;
    CM_LOAD : AskBox('Charger la partie ' + SaveFile + ' ? La partie en cours sera remplac'#130'e.', AS_LOAD);
    CM_QUIT : WantQuit := 1;
    CM_MQUART : SetMode(MD_QUARTIER);
    CM_MVIE : SetMode(MD_VIE);
    CM_MACHAT : SetMode(MD_ACHAT);
    CM_MCONSTR : SetMode(MD_CONSTR);
    CM_MCREATE : SetMode(MD_CREATE);
    CM_NEXTV : NextViveo;
    CM_CENTER : CenterSel;
    CM_FICHE : OpenFiche(SelP);
    CM_SOUV : ShowSouvenirs(SelP);
    CM_TREE : If SelP >= 0 Then Begin DlgP := SelP; DlgK := DK_TREE; End;
    CM_PHOTO : DlgK := DK_PHOTO;
    CM_FIN : DlgK := DK_FINANCE;
    CM_BUDGET : DlgK := DK_BUDGET;
    CM_ZIN : SetZoom(1);
    CM_ZOUT : SetZoom(0);
    CM_ROTL : Rotate(3);
    CM_ROTR : Rotate(1);
    CM_WBAS : Begin WallMode := WM_BAS; BgFull := True; End;
    CM_WCOUPE : Begin WallMode := WM_COUPE; BgFull := True; End;
    CM_WHAUT : Begin WallMode := WM_HAUT; BgFull := True; End;
    CM_PLAN : Begin If Mode <> MD_CONSTR Then SetMode(MD_CONSTR); PlanOn := 1 - PlanOn; End;
    CM_SP0 : Speed := 0;
    CM_SP1 : Begin Speed := 1; SpeedSave := 1; End;
    CM_SP3 : Begin Speed := 3; SpeedSave := 3; End;
    CM_SP10 : Begin Speed := 10; SpeedSave := 10; End;
    CM_AUT0 : AutoLevel := 0;
    CM_AUT1 : AutoLevel := 1;
    CM_AUT2 : AutoLevel := 2;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_MUSIC : MusicOn := 1 - MusicOn;
    CM_AGING :
      Begin
        AgingOn := 1 - AgingOn;
        If AgingOn <> 0 Then PostNote('Vieillissement : oui (la famille jou'#130'e vieillit).', C_TEXT)
        Else PostNote('Vieillissement : non (les Viv'#130'os ne vieillissent plus).', C_TEXT);
        SaveCfg;
      End;
    CM_PAD : Begin PadUse := 1 - PadUse; If (PadUse <> 0) And (PadOk = 0) Then PadLoad; End;
    CM_DEATHS :
      Begin
        AccDeath := 1 - AccDeath;
        If AccDeath <> 0 Then PostNote('Morts accidentelles : oui (feu, noyade, faim, maladie...).', C_TEXT)
        Else PostNote('Morts accidentelles : non (seule la vieillesse emporte les Viv'#130'os).', C_TEXT);
        SaveCfg;
      End;
    CM_UPLV : SetViewLv(1);
    CM_DNLV : SetViewLv(0);
    CM_OUTING : OutingMenu;
    CM_GOHOME : GoHome;
    CM_STATS : ShowStats;
    CM_GUIDE : HelpGuide;
    CM_RULES : HelpRules;
    CM_KEYS : HelpKeys;
    CM_PENS : DlgK := DK_PENSEES;
    CM_ABOUT : HelpAbout;
  End;
  If (Speed <> 0) And ((Mode = MD_ACHAT) Or (Mode = MD_CONSTR)) Then Begin SpeedHold := Speed; Speed := 0; End;
  SetMarks;
End;

{ ---- clavier ---- }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then Begin KeyChar := False; Exit; End;
  If (Fl And KC_VIRTUALKEY) = 0 Then Vk := 0;
  If (Fl And KC_CHAR) = 0 Then Ch := 0;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 19) Or (Ch = Ord('s')) Or (Ch = Ord('S')) Then Command(CM_SAVE)
    Else If (Ch = 15) Or (Ch = Ord('o')) Or (Ch = Ord('O')) Then Command(CM_LOAD)
    Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then Begin KeyChar := False; Exit; End;
  { saisie de texte }
  If (Mode = MD_CREATE) And (CrFocus > 0) And (DlgK = DK_NONE) Then Begin CrKey(Ch, Vk); Exit; End;
  If DlgK = DK_SAVEAS Then
  Begin
    If Vk = VK_BACKSPACE Then Begin If Length(SaveName) > 0 Then Delete(SaveName, Length(SaveName), 1); End
    Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then DlgButton(BT_OK)
    Else If Vk = VK_ESC Then DlgK := DK_NONE
    Else If (Length(SaveName) < 8) And (((Ch >= 48) And (Ch <= 57)) Or ((Ch >= 65) And (Ch <= 90)) Or ((Ch >= 97) And (Ch <= 122))) Then
      SaveName := SaveName + UpCase(Chr(Ch));
    Exit;
  End;
  If DlgK <> DK_NONE Then
  Begin
    If (Vk = VK_ESC) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then
    Begin
      If DlgK = DK_ASK Then
      Begin
        If Vk = VK_ESC Then DlgK := DK_NONE Else DoAsk(AskAct);
      End
      Else DlgK := DK_NONE;
    End
    Else If (DlgK = DK_ASK) And ((Ch = Ord('o')) Or (Ch = Ord('O'))) Then DoAsk(AskAct)
    Else If (DlgK = DK_ASK) And ((Ch = Ord('n')) Or (Ch = Ord('N'))) Then DlgK := DK_NONE
    Else If (DlgK = DK_TEXT) And (Vk = VK_DOWN) Then DlgButton(BT_TXTDN)
    Else If (DlgK = DK_TEXT) And (Vk = VK_UP) Then DlgButton(BT_TXTUP);
    Exit;
  End;
  Case Vk Of
    VK_F1 : Begin SetMode(MD_QUARTIER); Exit; End;
    VK_F2 : Begin SetMode(MD_VIE); Exit; End;
    VK_F3 : Begin SetMode(MD_ACHAT); Exit; End;
    VK_F4 : Begin SetMode(MD_CONSTR); Exit; End;
    VK_F5 : Begin SetMode(MD_CREATE); Exit; End;
    VK_ESC :
      Begin
        If Mode = MD_ACHAT Then AchatCancel
        Else If (Mode = MD_CONSTR) And (DragOn <> 0) Then DragOn := 0
        Else If (Mode = MD_CONSTR) And (PlanOn <> 0) Then PlanOn := 0
        Else If Mode = MD_CREATE Then Mode := CrBack;
        Exit;
      End;
    VK_DELETE : Begin If Mode = MD_ACHAT Then AchatSell; Exit; End;
    VK_TAB : Begin NextViveo; Exit; End;
    VK_PAGEUP : Begin If Mode In [MD_VIE, MD_ACHAT, MD_CONSTR] Then Rotate(3); Exit; End;
    VK_HOME : Begin If Mode In [MD_VIE, MD_ACHAT, MD_CONSTR] Then SetViewLv(1); Exit; End;
    VK_END : Begin If Mode In [MD_VIE, MD_ACHAT, MD_CONSTR] Then SetViewLv(0); Exit; End;
    VK_PAGEDOWN : Begin If Mode In [MD_VIE, MD_ACHAT, MD_CONSTR] Then Rotate(1); Exit; End;
    VK_LEFT : Begin ViewX := ViewX - 48; QViewX := QViewX - 48; Exit; End;
    VK_RIGHT : Begin ViewX := ViewX + 48; QViewX := QViewX + 48; Exit; End;
    VK_UP : Begin ViewY := ViewY - 40; QViewY := QViewY - 40; Exit; End;
    VK_DOWN : Begin ViewY := ViewY + 40; QViewY := QViewY + 40; Exit; End;
    VK_SPACE :
      Begin
        If Mode = MD_VIE Then
        Begin
          If Speed = 0 Then Speed := SpeedSave Else Speed := 0;
        End;
        Exit;
      End;
  End;
  Case Chr(Ch) Of
    '1' : Command(CM_SP0);
    '2' : Command(CM_SP1);
    '3' : Command(CM_SP3);
    '4' : Command(CM_SP10);
    '+', '=' : Command(CM_ZIN);
    '-' : Command(CM_ZOUT);
    'r', 'R' : If Mode = MD_ACHAT Then BuyR := (BuyR + 1) And 3;
    'm', 'M' : Begin WallMode := (WallMode + 1) Mod 3; BgFull := True; End;
    'd', 'D' : If Mode = MD_CONSTR Then PlanOn := 1 - PlanOn;
    'c', 'C' : CenterSel;
    'p', 'P' : DlgK := DK_PENSEES;
    ' ' : If Mode = MD_VIE Then Begin If Speed = 0 Then Speed := SpeedSave Else Speed := 0; End;
  Else
    KeyChar := False;
  End;
End;

{ ---- minuterie ---- }
Procedure AutoReport;
Var P, F : LongInt;
Begin
  F := CurFam;
  Log('VIVEO /AUTO : ' + IStr(Day) + ' jour(s) simule(s), ' + ClockStr);
  If F >= 0 Then Log('  Famille ' + Fam[F].Name + ' : ' + IStr(Fam[F].Funds) + ' V$, factures ' + IStr(Fam[F].Bills) +
    ' V$, gagne ' + IStr(Fam[F].Earned) + ' V$');
  For P := 0 To MAXP - 1 Do
    If (Per[P].Used <> 0) And (Per[P].Fam = F) And (F >= 0) Then
      Log('  ' + PName(P) + ' : humeur ' + IStr(Mood(P)) + ', ' + JobTitle(P) + ', faim ' + IStr(NeedV(P, 0)) + ', energie ' +
        IStr(NeedV(P, 3)) + ', hygiene ' + IStr(NeedV(P, 4)));
  If StatTicks > 0 Then Log('  Top moyen ' + IStr(StatMs Div StatTicks) + ' ms, max ' + IStr(StatMax) + ' ms, rendu terrain ' +
    IStr(StatRenderMs) + ' ms, ' + IStr(StatTicks) + ' tops');
End;

Procedure TimerTick;
Var K, N, Cap, T0, Bud, Ms : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Or (Scr = Nil) Then Exit;
  If WantQuit <> 0 Then
  Begin
    WantQuit := 0;
    SaveCfg;
    If CurFam >= 0 Then GmFinish(Fam[CurFam].Funds);
    Dummy := WinPostMsg(Frame, WM_QUIT, 0, 0);
    Exit;
  End;
  Inc(Frames); Inc(Blink);
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Then Exit;
  T0 := NowMs;
  { simulation }
  If (Mode = MD_VIE) And (CurLot >= 0) And ((DlgK = DK_NONE) Or (DlgK = DK_MENU) Or (AutoMode <> 0)) Then
  Begin
    N := Speed; Bud := 25;
    If AutoMode <> 0 Then Begin N := 25; Bud := 30; End;
    For K := 1 To N Do
    Begin
      SimStep;
      If MsSince(T0) > Bud Then Break;
    End;
    { offre d'emploi (journal, ordinateur) }
    If (JobOfferA >= 0) And (Act[JobOfferA].P >= 0) Then
    Begin
      K := Act[JobOfferA].P;
      JobOfferA := -1;
      If Per[K].Stage = AG_ADO Then GivePtJob(K)
      Else If Per[K].Career >= NCAR Then
      Begin
        MakeJobOffers(K);
        If AutoMode <> 0 Then AcceptJob(0) Else DlgK := DK_JOBS;
      End;
    End;
    If AutoMode <> 0 Then
    Begin
      If Minute Div 60 <> LastHour Then
      Begin
        LastHour := Minute Div 60;
        If StatHourN > 0 Then
          Log('  [' + ClockStr + '] top moyen ' + IStr(StatHourMs Div StatHourN) + ' ms, max ' + IStr(StatHourMax) + ' ms');
        StatHourMs := 0; StatHourN := 0; StatHourMax := 0;
      End;
      If (AutoDays > 0) And (Day >= AutoDays) Then
      Begin
        AutoReport;
        If SaveGame('VIVEOAUT.SAV') Then Log('  partie enregistree : VIVEOAUT.SAV');
        Log('VIVEO /AUTO : fin');
        AutoDays := 0;
        WantQuit := 1;
      End;
      If (AutoMode <> 0) And (Act[SelA].Used <> 0) And (Act[SelA].Away = 0) And (Frames Mod 50 = 0) Then CenterSel;
    End;
  End;
  For K := 0 To NNote - 1 Do If NoteT[K] > 0 Then Dec(NoteT[K]);
  { rendu des personnages par morceaux }
  { a la creation (simulation arretee), trois fois plus de calcul par top :
    environ 110 ms de rendu, l'ecran reste sous 300 ms par top }
  If AutoMode <> 0 Then K := RJobStep(RJ_BUDGET Div 3)
  Else If Mode = MD_CREATE Then K := RJobStep(RJ_BUDGET * 3)
  Else K := RJobStep(RJ_BUDGET);
  RenderAll;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDiff(Hps);
  Dummy := WinReleasePS(Hps);
  Ms := MsSince(T0);
  TickMs := Ms;
  If Mode = MD_VIE Then
  Begin
    Inc(StatTicks); StatMs := StatMs + Ms; If Ms > StatMax Then StatMax := Ms;
    Inc(StatHourN); StatHourMs := StatHourMs + Ms; If Ms > StatHourMax Then StatHourMax := Ms;
  End;
  If (Frames And 31) = 0 Then SetMarks;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  RenderAll;
  Blit(Hps);
  Dummy := WinEndPaint(Hps);
  PrvOk := 0;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Resize(Rc[2] - Rc[0], Rc[3] - Rc[1]);
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_MOUSEMOVE :
      Begin
        MouseMoveV(Mp1);
        MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        MouseDn := 1;
        MouseDown(Mp1, False);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        MouseDn := 0;
        MouseUpV(Mp1);
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        MouseDbl(Mp1);
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MouseDown(Mp1, True);
        MainProc := 1;
      End;
    WM_BUTTON2UP : MainProc := 1;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        SaveCfg;
        If CurFam >= 0 Then GmFinish(Fam[CurFam].Funds);
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Partie 23 : essais (/TEST) sur COM1                                    }
{ ==================================================================== }
{ Les regles sont essayees sans fenetre : besoins, humeur, chemins A*,
  reservations, choix de l'IA, relations, carriere, age, factures,
  achat et construction, pieces, acces a tous les objets des maisons
  livrees, enregistrement puis relecture, et deux jours de vie simulee.
  La derniere ligne donne le bilan : "VIVEO /TEST : n essais, n OK,
  0 ECHEC". }

Var
  TstN, TstOk : LongInt;

Procedure Check(S : String; B : Boolean);
Begin
  Inc(TstN);
  If B Then
  Begin
    Inc(TstOk);
    Log('  OK     ' + S);
  End
  Else Log('  ECHEC  ' + S);
End;

Function FindObj(T : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindObj := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If (Lot[CurLot].Obj[K].T = T) And (FindObj < 0) Then FindObj := K;
End;

{ choix de l'IA pour le Viveo A (file videe) : rend l'action choisie }
Function AiChoice(A : LongInt) : LongInt;
Begin
  Act[A].NQ := 0; Act[A].St := 0;
  AnalyseSituation(A);
  RechercheActions(A);
  CalculPriorites(A);
  SelectionAction(A);
  If Act[A].DecN > 0 Then AiChoice := Act[A].DecK[0] Else AiChoice := -1;
  Act[A].NQ := 0; Act[A].St := 0;
  Release(A);
End;

Procedure SetNeeds(P, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NNEED - 1 Do Per[P].Need[K] := V;
End;

{ mises en scene de la phase 2a pour les captures (/ECRAN:17 a 29) : le
  jeu est place dans une situation precise (vraie partie, vraies regles),
  puis mis en pause }
Procedure PutAt(A, X, Y, Ox, Oy : LongInt);
Begin
  If A < 0 Then Exit;
  TileC(Y * LW + X, Act[A].X, Act[A].Y);
  Act[A].X := Act[A].X + Ox; Act[A].Y := Act[A].Y + Oy; Act[A].Z := 0;
  Act[A].NWp := 0; Act[A].IWp := 0; Act[A].NQ := 0;
End;

Procedure EcranVie(N : LongInt);
Var P, Pw, Pl, A, B, C, K, O, I, X, Y, Pa, Pb : LongInt;
Begin
  Case N Of
    17 : Begin PlayLot(0); For K := 1 To 30 * SUBMIN Do SimStep; SelA := 0; Tab := TB_ASPIR; Speed := 0; End;
    18 :
      Begin
        { mariage d'Olivier Gagnon et de Nathalie Bouchard sous l'arche, chez Olivier }
        PlayLot(2);
        Pa := Act[0].P; Pb := -1;
        For K := 0 To MAXP - 1 Do If (Per[K].Used <> 0) And (Per[K].First = 'Nathalie') Then Pb := K;
        If Pb < 0 Then Exit;
        Meet(Pa, Pb); SetLove(Pa, Pb, LV_ENGAGED); RelAdd(Pa, Pb, 60); RelAdd(Pb, Pa, 60);
        I := FreeFloorTile(False, -1);
        If I < 0 Then Exit;
        X := I Mod LW; Y := I Div LW;
        O := AddObj(OB_ARCH, X, Y, 0);
        A := 0; B := ActorFor(Pb, AK_VISIT);
        PutAt(A, X, Y, -QT Div 4, QT Div 2); PutAt(B, X, Y, QT Div 4, QT Div 2);
        FaceTo(A, Act[B].X, Act[B].Y); FaceTo(B, Act[A].X, Act[A].Y);
        C := -1;
        For K := 0 To MAXP - 1 Do If (Per[K].Used <> 0) And (Per[K].First = 'Samuel') Then C := ActorFor(K, AK_VISIT);
        If C >= 0 Then Begin PutAt(C, X, MinI(LH - 2, Y + 2), -QT Div 3, 0); FaceTo(C, Act[A].X, Act[A].Y); End;
        For K := 0 To MAXP - 1 Do If (Per[K].Used <> 0) And (Per[K].First = 'Linh') Then C := ActorFor(K, AK_VISIT);
        If C >= 0 Then Begin PutAt(C, X, MinI(LH - 2, Y + 2), QT Div 3, 0); FaceTo(C, Act[A].X, Act[A].Y); End;
        Wedding(Pa, Pb);
        Act[A].Anim := AN_KISS; Act[B].Anim := AN_KISS;
        For K := 0 To MAXACT - 1 Do If Act[K].Used <> 0 Then Act[K].Engaged := 1;
        SetZoom(1); CenterOnW(Act[A].X, Act[A].Y);
        Speed := 0;
      End;
    19 :
      Begin
        { un bebe dans son berceau, sa mere a cote }
        PlayLot(0);
        P := Act[0].P; Pw := Act[1].P;
        B := MakeChild(Pw, P, AG_BEBE);
        If B < 0 Then Exit;
        Per[B].First := 'Alice'; Per[B].Sex := 0;
        O := FindObj(OB_SOFA);
        If O >= 0 Then
        Begin
          I := FreeFloorTile(True, Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X);
          If I >= 0 Then K := AddObj(OB_CRIB, I Mod LW, I Div LW, 0);
        End;
        BabyArrives(B, False);
        A := ActOf(B);
        If A >= 0 Then
        Begin
          I := (Act[A].Y Div QT) * LW + Act[A].X Div QT;
          I := FreeFloorTile(True, I);
          If I >= 0 Then Begin PutAt(1, I Mod LW, I Div LW, 0, 0); FaceTo(1, Act[A].X, Act[A].Y); Act[1].Anim := AN_TALK; Act[1].Engaged := 1; End;
          SelA := A; SetZoom(1); CenterOnW(Act[A].X, Act[A].Y);
        End;
        Speed := 0;
      End;
    20 :
      Begin
        { anniversaire de Lea : gateau sur la table, la famille applaudit }
        Minute := 18 * 60 + 30;
        PlayLot(0);
        For K := 0 To MAXACT - 1 Do
          If (Act[K].Used <> 0) And (Act[K].Kind = AK_FAM) Then Begin Act[K].Away := 0; Act[K].Visible := 1; End;
        For K := 0 To NVEH - 1 Do VSt[K] := 0;
        Pl := Act[2].P;
        O := FindObj(OB_TABLE);
        If O >= 0 Then
        Begin
          X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
          K := AddObj(OB_CAKE, X, Y, 0);
          PutAt(2, X, MinI(LH - 1, Y + 1), 0, 0);
          PutAt(0, X, MinI(LH - 1, Y + 1), -(QT * 3) Div 4, QT Div 2);
          PutAt(1, X, MinI(LH - 1, Y + 1), (QT * 3) Div 4, QT Div 2);
          FaceTo(2, Act[2].X, Act[2].Y - QT);
          FaceTo(0, Act[2].X, Act[2].Y); FaceTo(1, Act[2].X, Act[2].Y);
          SetZoom(1); CenterOnW(Act[2].X, Act[2].Y);
        End;
        PX[Pl].BDay := 1;
        AgeUp(Pl, True);
        SelA := 2;
        Speed := 0;
      End;
    21 : Begin PlayLot(0); DlgP := Act[2].P; DlgK := DK_TREE; Speed := 0; End;
    22 :
      Begin
        PlayLot(0);
        P := Act[0].P; Pw := Act[1].P;
        Day := 6;
        AddMemory(P, ME_PROMO, 3);
        Day := 9; AddMemory(P, ME_BIRTH, Act[2].P);
        Day := 14; AddMemory(P, ME_CRISIS, -1);
        Day := 18; AddMemory(P, ME_PROMO, 4);
        Day := 23; AddMemory(P, ME_DEATH, Per[P].Father);
        ShowSouvenirs(P);
        Speed := 0;
      End;
    23 :
      Begin
        { l'autobus scolaire jaune s'arrete devant la maison (07:00 a 07:30) }
        Minute := 6 * 60 + 45;
        PlayLot(0);
        K := 0;
        While (K < 120 * SUBMIN) And Not ((VSt[0] = 2) And (VKind[0] = VK_BUS) Or (VSt[1] = 2) And (VKind[1] = VK_BUS) Or
              (VSt[2] = 2) And (VKind[2] = VK_BUS)) Do Begin SimStep; Inc(K); End;
        For I := 0 To NVEH - 1 Do
          If (VSt[I] <> 0) And (VKind[I] = VK_BUS) Then Begin SetZoom(1); CenterOnW(VX[I], STREETY - QT * 3); End;
        SelA := 2; Tab := TB_CARR;
        Speed := 0;
      End;
    24 :
      Begin
        PlayLot(0);
        Pl := Act[2].P;
        Per[Pl].Perf := 70; PX[Pl].HwDays := 5; PX[Pl].SchDays := 5; PX[Pl].Absent := 0;
        Bulletin(Pl);
        SelA := 2;
      End;
    25 :
      Begin
        { uniformes : Julien (cuisine, toque) et Linh (sciences, blouse) rentrent du travail }
        PlayLot(1);
        For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_FAM) Then UniTm[K] := 45;
        I := FreeFloorTile(False, (LH - 1) * LW + CurbX);
        If I >= 0 Then
        Begin
          PutAt(0, I Mod LW, I Div LW, -QT Div 4, 0); PutAt(1, I Mod LW, I Div LW, QT Div 4, 0);
          FaceTo(0, Act[1].X, Act[1].Y + QT); FaceTo(1, Act[0].X, Act[0].Y + QT);
          Act[0].Anim := AN_WAVE; Act[0].Engaged := 1; Act[1].Engaged := 1;
          SetZoom(1); CenterOnW(Act[0].X, Act[0].Y);
        End;
        SelA := 0; Tab := TB_CARR;
        Speed := 0;
      End;
    26 :
      Begin
        { Mai Nguyen s'eteint : tombe au jardin, la famille se recueille }
        PlayLot(1);
        P := -1;
        For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].P >= 0) And (Per[Act[K].P].Stage = AG_AINE) Then P := Act[K].P;
        If P >= 0 Then KillViveo(P, DC_OLD);
        FadeT := 0;
        O := FindObj(OB_GRAVE);
        If O < 0 Then O := FindObj(OB_URN);
        If O >= 0 Then
        Begin
          { la tombe pres de l'allee, bien en vue de la rue }
          I := FreeFloorTile(False, (LH - 6) * LW + MinI(LW - 3, CurbX + 3));
          If I >= 0 Then
          Begin
            Lot[CurLot].Obj[O].X := I Mod LW; Lot[CurLot].Obj[O].Y := I Div LW;
            BuildOcc(CurLot); BgFull := True;
          End;
          X := Lot[CurLot].Obj[O].X; Y := Lot[CurLot].Obj[O].Y;
          PutAt(0, X, MinI(LH - 1, Y + 1), -QT Div 4, 0); PutAt(1, X, MinI(LH - 1, Y + 1), QT Div 4, 0);
          FaceTo(0, Act[0].X, Act[0].Y - QT); FaceTo(1, Act[1].X, Act[1].Y - QT);
          Act[0].Anim := AN_SAD; Act[1].Anim := AN_SAD; Act[0].Engaged := 1; Act[1].Engaged := 1;
          SetZoom(1); CenterOnW(Act[0].X, Act[0].Y);
        End;
        Speed := 0;
      End;
    27 :
      Begin
        { naissance : la fenetre Heredite }
        PlayLot(0);
        P := Act[0].P; Pw := Act[1].P;
        PX[P].EyeA := 0; PX[P].EyeB := 3; PX[Pw].EyeA := 2; PX[Pw].EyeB := 3;
        PX[Pw].Preg := 1; PX[Pw].PregD := 3; PX[Pw].PregBy := P;
        GiveBirth(Pw);
        FadeT := 0;
      End;
    28 :
      Begin
        { la nuit : Sophie enceinte (3e jour), on dort sous la couverture }
        PlayLot(0);
        Pw := Act[1].P;
        PX[Pw].Preg := 1; PX[Pw].PregD := 2; PX[Pw].PregBy := Act[0].P;
        Minute := 21 * 60 + 30;
        For K := 0 To MAXACT - 1 Do If Act[K].Used <> 0 Then Per[Act[K].P].Need[N_ENERGIE] := 900;
        { Martin veille encore : on voit la bosse du ventre de Sophie sous la couverture }
        Per[Act[0].P].Need[N_ENERGIE] := 9000;
        K := 0;
        While (K < 150 * SUBMIN) And Not ((Act[1].Anim = AN_LIE) And (Act[2].Anim = AN_LIE)) Do Begin SimStep; Inc(K); End;
        SelA := 1;
        SetZoom(1); CenterOnW(Act[1].X, Act[1].Y);
        Speed := 0;
      End;
    29 :
      Begin
        { essayer d'avoir un bebe : nuage de coeurs au-dessus du lit double }
        PlayLot(0);
        O := FindObj(OB_BED2);
        If O < 0 Then Exit;
        Minute := 21 * 60;
        QFront(0, IX_TRYBABY, O, -1, 0);
        K := 0;
        While (K < 120 * SUBMIN) And Not ((Act[0].Anim = AN_LIE) And (Act[1].Anim = AN_LIE)) Do Begin SimStep; Inc(K); End;
        SetZoom(1); CenterOnW(Act[0].X, Act[0].Y);
        SelA := 0;
        Speed := 0;
      End;
  End;
End;

{ essais de la phase 2a : cycle de la vie, famille, ecole, sauvegarde }
Procedure RunLifeTests;
Var A, P, Pw, Pl, Pg, Pa, Pb, B, K, N, V, V2, O, Bl, Ok2 : LongInt; Ok : Boolean; S : String; Lk : TLook;
Begin
  NewNeighborhood;
  EnterLot(0, 0);
  A := 0; P := Act[0].P; Pw := Act[1].P; Pl := Act[2].P;
  Pg := Per[P].Father;
  { desirs et craintes }
  Check('aspirations : ' + IStr(NWANT - 1) + ' desirs et ' + IStr(NFEAR - 1) + ' craintes', (NWANT - 1 >= 30) And (NFEAR - 1 >= 15));
  RefreshAsp(P, True);
  N := 0;
  For K := 0 To 3 Do If (Per[P].Wants[K] > 0) And (Per[P].Wants[K] < NWANT) Then Inc(N);
  For K := 0 To 2 Do If (Per[P].Fears[K] > 0) And (Per[P].Fears[K] < NFEAR) Then Inc(N);
  Ok := (Per[P].Wants[0] <> Per[P].Wants[1]) And (Per[P].Wants[0] <> Per[P].Wants[2]) And (Per[P].Wants[1] <> Per[P].Wants[3]);
  Check('aspirations : Martin a 4 desirs et 3 craintes (' + WantName[Per[P].Wants[0]] + ', ' + FearName[Per[P].Fears[0]] + ')', (N = 7) And Ok);
  V := Per[P].AspPts; K := Per[P].Wants[0];
  AspEvent(P, WantEv[K], SK_CUISINE);   { la precision ne sert qu'au desir << progresser en cuisine >> }
  Check('aspirations : desir realise, points ' + IStr(V) + ' -> ' + IStr(Per[P].AspPts) + ', remplace', (Per[P].AspPts > V) And (Per[P].Wants[0] > 0));
  V := Per[P].AspMeter; K := Per[P].Fears[0];
  AspEvent(P, FearEv[K], -1);
  Check('aspirations : crainte realisee, jauge ' + IStr(V) + ' -> ' + IStr(Per[P].AspMeter), Per[P].AspMeter < V);
  Per[P].AspMeter := 90; V := AspLevel(P);
  Per[P].AspMeter := 70; V2 := AspLevel(P);
  Per[P].AspMeter := 50; N := AspLevel(P);
  Per[P].AspMeter := 20; B := AspLevel(P);
  Check('jauge : Platine, Or, Vert, Rouge (' + AspLvName[V] + ', ' + AspLvName[V2] + ', ' + AspLvName[N] + ', ' + AspLvName[B] + ')',
    (V = 4) And (V2 = 3) And (N = 2) And (B = 1));
  { crise : douze heures sous 8 avec une humeur au plus bas }
  SetNeeds(P, 500); Per[P].AspMeter := 5; PX[P].LowMin := 0;
  For K := 1 To 13 Do AspHour(P);
  Check('crise d''aspiration apres 12 h au plus bas (' + AspLvName[AspLevel(P)] + ', souvenir)', (PX[P].Crisis <> 0) And (AspLevel(P) = 0) And HasMemory(P, ME_CRISIS));
  PX[P].CrisT := 1; CrisisMinute(A);
  Check('crise : on se reprend en main (jauge ' + IStr(Per[P].AspMeter) + ')', (PX[P].Crisis = 0) And (Per[P].AspMeter >= 30));
  SetNeeds(P, 8000);
  { vieillissement }
  AgingOn := 0; V := Per[Pl].AgeD;
  LifeNewDay;
  Check('vieillissement non : l''age de Lea ne bouge pas', Per[Pl].AgeD = V);
  AgingOn := 1;
  Per[Pl].AgeD := AgeLen(Pl);
  LifeNewDay;
  Check('vieillissement : anniversaire annonce (gateau)', PX[Pl].BDay <> 0);
  O := AddObj(OB_CAKE, 1, 1, 0);
  AgeUp(Pl, True);
  Check('anniversaire : Lea devient ' + AgeName[Per[Pl].Stage] + ' (souvenir, etincelles)', (Per[Pl].Stage = AG_ADO) And (PX[Pl].BDay = 0) And
    HasMemory(Pl, ME_BDAY) And (AgeFx[2] > 0));
  If O >= 0 Then Lot[CurLot].Obj[O].T := 0;
  Check('durees : bebe 3, bambin 4, enfant 8, ado 15, adulte 29 jours', (AgeDays[AG_BEBE] = 3) And (AgeDays[AG_BAMBIN] = 4) And
    (AgeDays[AG_ENFANT] = 8) And (AgeDays[AG_ADO] = 15) And (AgeDays[AG_ADULTE] = 29));
  { arbre : liens deduits }
  Check('arbre : Gerard est le grand-pere de Lea (' + RelLabel(Pl, Pg) + ')', (Pg >= 0) And (RelLabel(Pl, Pg) = 'Grand-p'#138're'));
  Check('arbre : Martin est le pere de Lea, Sophie la conjointe de Martin', (RelLabel(Pl, P) = 'P'#138're') And (RelLabel(P, Pw) = 'Conjointe'));
  Check('arbre : trois generations, les defunts gardes', (Pg >= 0) And (Per[Pg].Alive = 0) And (Per[Pg].Used <> 0));
  { amour et interdits }
  Pa := NewPerson('Paul', 'Essai', 1, AG_ADULTE, 1, 0, 0, 1, 2, 0, 1, 0, 3, A_FAMILLE);
  Pb := NewPerson('Julie', 'Essai', 0, AG_ADULTE, 2, 1, 1, 0, 3, 1, 2, 0, 4, A_FAMILLE);
  Per[Pa].Fam := CurFam; Per[Pb].Fam := 1;
  Check('amour : permis entre adultes sans lien, interdit en famille ou avec un enfant',
    RomOk(Pa, Pb, IX_KISS) And Not RomOk(P, Pl, IX_FLIRT) And Not RomOk(Pg, Pl, IX_FLIRT) And Not RomOk(Pa, Pl, IX_FLIRT));
  SetLove(Pa, Pb, LV_ENGAGED);
  Wedding(Pa, Pb);
  Check('mariage : epoux lies, souvenir, Julie emmenage', (LoveOf(Pa, Pb) = LV_MARRIED) And (Per[Pa].Spouse = Pb) And (Per[Pb].Spouse = Pa) And
    HasMemory(Pb, ME_WED) And (Per[Pb].Fam = CurFam));
  { grossesse et naissance }
  N := FamCount(CurFam);
  Act[1].Partner := 0;
  Ok := False;
  For K := 1 To 40 Do
    If Not Ok Then
    Begin
      TryBabyDone(1);
      Ok := PX[Pw].Preg <> 0;
    End;
  Check('grossesse : carillon, Sophie attend un bebe de Martin', Ok And (PX[Pw].PregBy = P));
  LifeNewDay; LifeNewDay;
  LookOf(Pw, Lk);
  Check('grossesse : ventre arrondi au 3e jour (' + IStr(Lk.Preg) + ')', (PX[Pw].PregD = 2) And (Lk.Preg = 2));
  LifeNewDay;
  Act[1].Away := 0; Minute := 10 * 60;
  LifeMinute;
  B := -1;
  For K := 0 To MAXP - 1 Do If (B < 0) And (Per[K].Used <> 0) And (Per[K].Mother = Pw) And (Per[K].Stage = AG_BEBE) Then B := K;
  Check('naissance : un bebe chez les Lavoie (' + IStr(FamCount(CurFam) - N) + ' de plus)', (B >= 0) And (PX[Pw].Preg = 0) And (FamCount(CurFam) > N));
  If B >= 0 Then
  Begin
    V := ActOf(B);
    Check('naissance : ' + Per[B].First + ' couche dans le berceau, souvenirs des parents', (V >= 0) And (Act[V].Anim = AN_LIE) And
      HasMemory(Pw, ME_BIRTH) And HasMemory(P, ME_BIRTH) And (FindObj(OB_CRIB) >= 0));
    Check('naissance : fenetre Heredite preparee (' + Per[B].First + ')', (HerP = B) And (HerM = Pw) And (HerF = P));
    AgeUp(B, False);
    Check('bebe -> bambin : il quitte le berceau', (Per[B].Stage = AG_BAMBIN) And ((V < 0) Or (Act[V].Anim <> AN_LIE) Or (Act[V].Z = 0)));
    AgeUp(B, False);
    Check('bambin -> enfant : il va a l''ecole', (Per[B].Stage = AG_ENFANT) And (Per[B].Career = CA_ECOLE));
  End;
  { genetique : Bb x Bb, trois chances sur quatre pour la couleur dominante }
  PX[P].EyeA := 0; PX[P].EyeB := 3; PX[Pw].EyeA := 0; PX[Pw].EyeB := 3;
  PX[P].HairA := 1; PX[P].HairB := 2; PX[Pw].HairA := 2; PX[Pw].HairB := 2;
  N := 0; V := 0; V2 := 0;
  For K := 1 To 400 Do
  Begin
    O := MakeChild(Pw, P, AG_BEBE);
    If O >= 0 Then
    Begin
      Inc(N);
      If Per[O].Eyes = 3 Then Inc(V);
      If Per[O].Hair = 2 Then Inc(V2);
      Per[O].Used := 0;
    End;
  End;
  If N = 0 Then N := 1;
  Check('genetique : yeux recessifs ' + IStr(V) + '/' + IStr(N) + ' (' + IStr(V * 100 Div N) + ' %, attendu 25 %)', (N >= 300) And
    (V * 100 Div N >= 18) And (V * 100 Div N <= 32));
  Check('genetique : cheveux blonds recessifs ' + IStr(V2 * 100 Div N) + ' % (attendu 50 %)', (V2 * 100 Div N >= 40) And (V2 * 100 Div N <= 60));
  Check('genetique : dominance (brun sur bleu, noir sur blond)', (EyeOfAlleles(0, 3) = 0) And (EyeOfAlleles(3, 3) = 3) And (HairOfAlleles(0, 2) = 0));
  { adoption }
  N := FamCount(CurFam);
  Adopt(AG_BAMBIN);
  Check('adoption : un bambin arrive par le service d''adoption', FamCount(CurFam) = N + 1);
  { ecole : autobus et bulletin }
  Check('ecole : autobus scolaire devant la maison de 07:00 a 07:30', (WorkStartMin(CA_ECOLE) = 7 * 60 + 30) And (WorkCallMin(CA_ECOLE) = 7 * 60));
  Per[Pl].Career := CA_ECOLE; Per[Pl].Perf := 100; PX[Pl].HwDays := 5; PX[Pl].Absent := 0; PX[Pl].SchDays := 5;
  SetNeeds(Pl, 9000);
  V := Fam[CurFam].Funds;
  Bulletin(Pl);
  Check('bulletin : ' + GradeName[Per[Pl].Grade] + ', bourse de 100 V$', (Per[Pl].Grade = 5) And (Fam[CurFam].Funds = V + 100) And HasMemory(Pl, ME_APLUS));
  Per[Pl].Perf := -100; PX[Pl].HwDays := 0; PX[Pl].Absent := 2;
  Bulletin(Pl);
  Check('bulletin : absences et devoirs oublies -> ' + GradeName[Per[Pl].Grade], Per[Pl].Grade = 0);
  { emploi a temps partiel de l'ado (recherche a l'ordinateur ou au journal) }
  PX[Pl].PtJob := 0;
  GivePtJob(Pl);
  Check('ado : Lea trouve un emploi a temps partiel (' + PtTitle(Pl) + ', ' + IStr(PtPay[PX[Pl].PtJob Mod 4]) + ' V$)',
    (PX[Pl].PtJob >= 1) And (PX[Pl].PtJob <= 3) And (PtTitle(Pl) = PtNameF[PX[Pl].PtJob]));
  PX[Pl].PtJob := 0;
  { negligence : avertissement au bout d'un jour, travailleur social au bout de deux }
  V := ActOf(Pl);
  If V >= 0 Then Act[V].Away := 0;
  SetNeeds(Pl, 500);
  PX[Pl].NegMin := 23 * 60; PX[Pl].NegLv := 0;
  Minute := 10 * 60 + 30;
  LifeMinute;
  Ok := PX[Pl].NegLv = 1;
  PX[Pl].NegMin := 47 * 60;
  LifeMinute;
  N := 0;
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_SOCW) And (Act[K].Partner = Pl) Then Inc(N);
  Check('negligence : avertissement apres un jour, travailleur social apres deux', (V >= 0) And Ok And (PX[Pl].NegLv = 2) And (N = 1));
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_SOCW) Then Act[K].Used := 0;
  PX[Pl].NegMin := 0; PX[Pl].NegLv := 0;
  SetNeeds(Pl, 9000);
  { carriere : retrogradation, renvoi, retraite }
  Per[Pa].Career := CA_ORDRE; Per[Pa].Level := 2; Per[Pa].Perf := -100;
  B := ActorFor(Pa, AK_FAM);
  If B >= 0 Then
  Begin
    Act[B].Away := 1; Act[B].Partner := 10; Act[B].AwayKind := CA_ORDRE;
    WorkReturn(B);
    Check('carriere : retrogradation (' + JobTitle(Pa) + ')', Per[Pa].Level = 1);
    Per[Pa].Level := 0; Per[Pa].Perf := -100; Act[B].Away := 1;
    WorkReturn(B);
    Check('carriere : renvoi au premier echelon', Per[Pa].Career = 255);
    Per[Pa].Career := CA_ORDRE; Per[Pa].Level := 4; Lk.Uni := UniOf(CA_ORDRE);
    Check('carriere : uniforme bleu des forces de l''ordre, toque de la cuisine, blouse de la medecine',
      (UniOf(CA_ORDRE) = UN_POLICE) And (UniOf(CA_CUISINE) = UN_CHEF) And (UniOf(CA_MEDECINE) = UN_COAT));
    Per[Pa].AgeD := AgeLen(Pa);
    Per[Pa].Stage := AG_ADULTE;
    AgeUp(Pa, False);
    Check('retraite : pension de ' + IStr(PX[Pa].Pension) + ' V$ par jour', (Per[Pa].Stage = AG_AINE) And (PX[Pa].Pension = Salary(CA_ORDRE, 4) Div 2) And
      (Per[Pa].Career = 255));
    { deces de vieillesse }
    PX[Pa].DieMin := 15 * 60; Minute := 15 * 60; Act[B].Away := 0;
    LifeMinute;
    O := -1;
    For K := 0 To Lot[CurLot].NObj - 1 Do
      If ((Lot[CurLot].Obj[K].T = OB_GRAVE) Or (Lot[CurLot].Obj[K].T = OB_URN)) And (Lot[CurLot].Obj[K].V = Pa + 1) Then O := K;
    Check('deces de vieillesse : Paul s''eteint, tombe ou urne a son nom', (Per[Pa].Alive = 0) And (PX[Pa].Cause = DC_OLD) And (O >= 0) And (ActOf(Pa) < 0));
    Check('deces : Julie en deuil, souvenir ; le defunt reste dans l''arbre', (PX[Pb].Mourn > 0) And HasMemory(Pb, ME_DEATH) And
      (Per[Pa].Spouse = Pb) And (Per[Pb].Spouse = -1) And (Per[Pa].Used <> 0));
  End;
  { sauvegarde : nouveau format, puis ancien }
  V := PX[Pw].EyeA; V2 := PX[Pl].Bulletin; Bl := FamCount(CurFam);
  AgingOn := 0;
  Ok := SaveGame('VIVEOTST.SAV');
  N := SvPos;
  PX[Pw].EyeA := 9; PX[Pl].Bulletin := 4; AgingOn := 1;
  Ok := Ok And LoadGame('VIVEOTST.SAV');
  Check('sauvegarde VIV3 : genes, bulletin, option relus (' + IStr(N) + ' octets)', Ok And (SvVer = 3) And (PX[Pw].EyeA = V) And
    (PX[Pl].Bulletin = V2) And (AgingOn = 0) And (FamCount(CurFam) = Bl));
  AgingOn := 1;
  { fichier de la phase 2a : etiquette VIV2, 8 terrains, 3 vehicules }
  SvForce := 2;
  Ok := SaveGame('VIVEOV2.SAV');
  SvForce := 0; K := SvPos;
  PX[Pw].EyeA := 9; Lot[9].Name := '?';
  Ok := Ok And LoadGame('VIVEOV2.SAV');
  Check('relecture d''une partie VIV2 (' + IStr(K) + ' octets) : terrains communautaires de la phase 2b ajoutes',
    Ok And (SvVer = 2) And (PX[Pw].EyeA = V) And (Lot[9].Kind = LK_COMMU) And (Lot[9].Name <> '?'));
  { fichier de la phase 1 : etiquette VIV1, sans les blocs de la phase 2a }
  SvForce := 1;
  Ok := SaveGame('VIVEOTST.SAV');
  SvForce := 0;
  K := SvPos;
  Ok2 := Ord(WriteWhole('VIVEOV1.SAV', SaveBuf, K));
  PX[Pw].EyeA := 9;
  Ok := (Ok2 <> 0) And LoadGame('VIVEOV1.SAV');
  Check('relecture d''une partie VIV1 (' + IStr(K) + ' octets, ecrit ' + IStr(Ok2) + ', version ' + IStr(SvVer) + ', yeux ' +
    IStr(PX[Pw].EyeA) + ') : genes deduits de l''apparence', Ok And (SvVer = 1) And (PX[Pw].EyeA <> 9) And
    (Per[Pl].Used <> 0) And (AgingOn = 1));
  AgingOn := 1;
End;

{ ---- essais de la phase 2b : etage, evenements, morts, services,
  huissier, sorties ---- }
Var T2Stop : LongInt;

{ quelques minutes de vie simulee (les boites de dialogue sont fermees) }
Procedure Sim2b(Mins : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Mins * SUBMIN Do
  Begin
    SimStep;
    If DlgK <> 0 Then DlgK := 0;
    If JobOfferA >= 0 Then JobOfferA := -1;
    If T2Stop <> 0 Then Exit;
  End;
End;

{ un quartier neuf, un samedi a 6 h 30, la famille F sur le terrain L }
Procedure Fresh2b(L, F : LongInt);
Var A : LongInt;
Begin
  NewNeighborhood;
  Day := 5; Minute := 6 * 60 + 30;
  EnterLot(L, F);
  ForceEv := 0; AccDeath := 1; T2Stop := 0; AutoLevel := 0;
  For A := 0 To MAXACT - 1 Do
    If IsViv(A) Then Begin SetNeeds(Act[A].P, 7000); Act[A].NQ := 0; Act[A].St := 0; End;
End;

Function PerNamed(S : String) : LongInt;
Var K : LongInt;
Begin
  PerNamed := -1;
  For K := 0 To MAXP - 1 Do If (Per[K].Used <> 0) And (Per[K].First = S) Then PerNamed := K;
End;

{ objet T du terrain courant, a moins de D cases de (X, Y) ; -1 sinon }
Function NearT(T, X, Y, D : LongInt) : LongInt;
Var K : LongInt;
Begin
  NearT := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If Lot[CurLot].Obj[K].T = T Then
      If (AbsI(Lot[CurLot].Obj[K].X - X) <= D) And (AbsI(Lot[CurLot].Obj[K].Y - Y) <= D) Then NearT := K;
End;

{ une case libre du dehors pres de la rue }
Function YardTile : LongInt;
Begin
  YardTile := FreeFloorTile(False, (LH - 3) * LW + CurbX);
End;

{ deces accidentel de cause C pour le Viveo de l'acteur A, option oui ou
  non : Prep prepare la situation, puis on joue une minute d'evenements }
Function DeathCase(C : LongInt; On : Boolean) : Boolean;
Var A, P, O, I, K, Pm : LongInt; Ok : Boolean;
Begin
  Fresh2b(0, 0);
  If On Then AccDeath := 1 Else AccDeath := 0;
  P := PerNamed('Martin'); A := ActOf(P); Pm := PerNamed('Sophie');
  DeathCase := False;
  If A < 0 Then Exit;
  Minute := 12 * 60;
  Case C Of
    DC_HUNGER :
      Begin
        Per[P].Need[N_FAIM] := 0; PY[P].Starve := 1439;
        HealthMinute;
      End;
    DC_FIRE :
      Begin
        O := FindObj(OB_STOVE);
        ForceEv := 1; FireRisk(A, O); ForceEv := 0;
        TileC(Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X, Act[A].X, Act[A].Y);
        Act[A].NQ := 0; PY[P].Burn := 5;
        FireMinute;
      End;
    DC_DROWN :
      Begin
        I := YardTile;
        O := -1;
        For K := 0 To 300 Do
          If O < 0 Then
          Begin
            I := (Hash(K, 3, 9) Mod (LW - 4)) + ((Hash(K, 4, 9) Mod (LH - 6)) * LW);
            If CanPlace(OB_POOL, I Mod LW, I Div LW, 0) Then O := AddObj(OB_POOL, I Mod LW, I Div LW, 0);
          End;
        If O < 0 Then Exit;
        Per[P].Need[N_ENERGIE] := 400;
        Act[A].T := 5; Act[A].Dur := 60;
        Use2bMinute(A, IX_SWIM, O);
        Use2bMinute(A, IX_SWIM, O);
      End;
    DC_ELEC :
      Begin
        O := FindObj(OB_TV);
        ForceEv := 1; Ok := ShockCheck(A, O); ForceEv := 0;
      End;
    DC_ILL :
      Begin
        PY[P].Ill := 1; PY[P].IllMin := 3 * 1440 - 1; PY[P].Rest := 0;
        HealthMinute;
      End;
    DC_SAT :
      Begin
        Ev.SatA := A; Ev.SatX := Act[A].X; Ev.SatY := Act[A].Y; Ev.SatT := 1;
        For K := 1 To 95 Do EventStep;
      End;
  End;
  EventMinute;
  If On Then
    DeathCase := (Per[P].Alive = 0) And (PX[P].Cause = C) And (KindHere(AK_REAPER) >= 0) And (PX[Pm].Mourn > 0) And
      (Per[P].Used <> 0) And (ActOf(P) < 0)
  Else
    DeathCase := Per[P].Alive <> 0;
End;

Procedure Tests2b;
Var A, B, P, Pm, O, K, I, J, N, G, F, V, Ms, MaxT, Bl : LongInt; Ok, Ok2 : Boolean; S : String;
  Tl : Array[0..7] Of LongInt;
Begin
  Log('  -- phase 2b --');
  NewNeighborhood;
  Check('quartier : 12 terrains, dont chapelle, hopital, musee et ecole', (Lot[8].Kind = LK_COMMU) And (Lot[9].Kind = LK_COMMU) And
    (Lot[10].Kind = LK_COMMU) And (Lot[11].Kind = LK_COMMU) And (Up[1].Has <> 0));
  { ---- etage : l'escalier et l'A* d'un etage a l'autre ---- }
  Fresh2b(1, 1);
  Ok := StairEnds(CurLot, B, G);
  Check('maison Tremblay-Nguyen : escalier droit (bas ' + IStr(B) + ', palier ' + IStr(G) + '), etage habitable',
    Ok And (Up[1].StOk <> 0) And (Up[1].Has <> 0));
  { tous les objets de l'etage s'atteignent depuis le palier }
  SwLevel(1); DistFrom(CurLot, G);
  F := 0; S := '';
  For O := 0 To Lot[CurLot].NObj - 1 Do
  Begin
    I := Lot[CurLot].Obj[O].T;
    If (I = 0) Or (ObIx1[I] = 0) Or ((ObFlags[I] And OF_WALL) <> 0) Then Continue;
    N := AccessTiles(O, Tl); Ok2 := False;
    For K := 0 To N - 1 Do If DistM[Tl[K]] < 999999 Then Ok2 := True;
    If Not Ok2 Then Begin Inc(F); If Length(S) < 60 Then S := S + ' ' + ObName[I]; End;
  End;
  SwLevel(0);
  Check('maison Tremblay-Nguyen : tous les objets de l''etage sont accessibles' + S, Ok And (F = 0));
  P := PerNamed('Mai'); A := ActOf(P);
  SwLevel(1); O := FindObj(OB_BED1); I := -1;
  If O >= 0 Then I := FreeFloorTile(True, Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X);
  SwLevel(0);
  Ok := False; N := 0;
  If (A >= 0) And (I >= 0) Then
  Begin
    Act[A].NQ := 0; Act[A].St := 0; AutoLevel := 0;
    Ok := QPush(A, IX_GOTO, -1, I + 2000, 0);
    While (N < 400) And Not ((ALv[A] = 1) And (Act[A].NQ = 0)) Do Begin Sim2b(1); Inc(N); End;
  End;
  Check('A* entre les etages : Mai monte l''escalier jusqu''a sa chambre (' + IStr(N) + ' min, etage ' + IStr(ALv[A]) + ')',
    Ok And (ALv[A] = 1) And (ATile(A) = I));
  { redescendre : une case du rez-de-chaussee }
  J := YardTile; N := 0;
  If J >= 0 Then
  Begin
    Ok := QPush(A, IX_GOTO, -1, J + 1000, 0);
    While (N < 400) And Not ((ALv[A] = 0) And (Act[A].NQ = 0)) Do Begin Sim2b(1); Inc(N); End;
  End;
  Check('A* entre les etages : Mai redescend dans le jardin (' + IStr(N) + ' min)', (J >= 0) And (ALv[A] = 0) And (ATile(A) = J));
  { objet de l'etage : le lit (action d'un autre etage) }
  N := 0;
  Per[P].Need[N_ENERGIE] := 1500;
  Ok := QPush(A, IX_SLEEP, O + 2000, -1, 0);
  While (N < 400) And Not ((ALv[A] = 1) And (Act[A].NQ > 0) And (Act[A].QK[0] = IX_SLEEP) And (Act[A].St >= 3)) Do
  Begin Sim2b(1); Inc(N); End;
  Check('etage : Mai va dormir dans son lit, a l''etage (' + IStr(N) + ' min)', Ok And (ALv[A] = 1) And (Act[A].St >= 3));
  AutoLevel := 2;
  { escalier pose en mode Construction (maison Lavoie) }
  Fresh2b(0, 0);
  Ok := False; V := Fam[0].Funds;
  For J := 2 To LH - 6 Do
    For I := 2 To LW - 3 Do
      If Not Ok Then Ok := PlaceStairs(I, J, 0, False);
  SwLevel(1);
  N := 0;
  For K := 0 To NTL - 1 Do If Lot[CurLot].Flo[K] <> 0 Then Inc(N);
  SwLevel(0);
  Check('Construction : escalier pose (' + IStr(V - Fam[0].Funds) + ' V$), palier de l''etage (' + IStr(N) + ' case)',
    Ok And (Up[0].StOk <> 0) And (Up[0].Has <> 0) And (N = 1) And (V - Fam[0].Funds = STAIRPRICE));
  Ok2 := PlaceStairs(2, 2, 1, False);
  Check('Construction : un seul escalier par terrain', Not Ok2);
  { ---- incendie ---- }
  Fresh2b(0, 0);
  P := PerNamed('Martin'); A := ActOf(P);
  O := FindObj(OB_STOVE);
  ForceEv := 1; FireRisk(A, O); ForceEv := 0;
  F := FindObj(OB_FIRE);
  Check('incendie : la cuisiniere prend feu (souvenir et crainte du feu)', (F >= 0) And (Ev.FireOn <> 0) And HasMemory(P, ME_FIRE));
  N := 0;
  For K := 0 To MAXACT - 1 Do If PanicT[K] > 0 Then Inc(N);
  Check('incendie : panique (' + IStr(N) + ' Viveo)', N > 0);
  N := 0; Ok := False; Ok2 := False;
  While (N < 120) And (CountT(OB_FIRE) > 0) Do
  Begin
    Sim2b(1); Inc(N);
    B := KindHere(AK_FIREM);
    If B >= 0 Then
    Begin
      Ok := True;
      For K := 0 To NVEH - 1 Do If (VSt[K] <> 0) And (VKind[K] = VK_FIRE) Then Ok2 := True;
    End;
  End;
  Check('incendie : appel, camion de pompiers, feu eteint en ' + IStr(N) + ' min', Ok And Ok2 And (CountT(OB_FIRE) = 0) And (Ev.FireOn = 0));
  { detecteur de fumee : appel automatique }
  Fresh2b(0, 0);
  O := FindObj(OB_STOVE);
  Dummy := AddObj(OB_SMOKE, Lot[CurLot].Obj[O].X, Lot[CurLot].Obj[O].Y, 0);
  StartFire(O);
  Check('incendie : le detecteur de fumee appelle les pompiers tout de suite', (Ev.FireCall >= 0) And (KindHere(AK_FIREM) >= 0));
  { extincteur, puis objet brule }
  Fresh2b(0, 0);
  P := PerNamed('Martin'); A := ActOf(P);
  O := FindObj(OB_STOVE); StartFire(O); F := FindObj(OB_FIRE);
  ForceEv := 1; Ok := Use2bDone(A, IX_EXTING, F); ForceEv := 0;
  Check('incendie : l''extincteur eteint le feu', CountT(OB_FIRE) = 0);
  O := FindObj(OB_SOFA);
  If O < 0 Then O := FindObj(OB_ARMCH);
  StartFire(O); F := FindObj(OB_FIRE);
  If F >= 0 Then Lot[CurLot].Obj[F].V := 23;
  Ev.FireCall := 0;
  FireMinute;
  Check('incendie : objet brule, des cendres a remplacer (' + ObName[Lot[CurLot].Obj[O].V] + ')', Lot[CurLot].Obj[O].T = OB_ASH);
  { ---- panne de television, reparateur ---- }
  Fresh2b(0, 0);
  ForceEv := 1; Minute := 20 * 60 - 1; Ev.TvDay := -1;
  Sim2b(1);
  ForceEv := 0;
  O := FindObj(OB_TV);
  Check('panne : la television tombe en panne a 20 h', (O >= 0) And (Lot[CurLot].Obj[O].St <> 0));
  P := PerNamed('Sophie'); A := ActOf(P);
  Minute := 9 * 60;
  DoCall(SV_REPAIR, A);
  B := KindHere(AK_REPAIR); N := 0;
  While (N < 150) And (Lot[CurLot].Obj[O].St <> 0) Do Begin Sim2b(1); Inc(N); End;
  Check('service : le reparateur (fourgon) repare la television en ' + IStr(N) + ' min', (B >= 0) And (Lot[CurLot].Obj[O].St = 0));
  { fuite d'eau }
  Fresh2b(0, 0);
  ForceEv := 1; Ev.LeakDay := -1; Minute := 10 * 60; Ev.LeakMin := 10 * 60 + 1;
  Sim2b(1);
  ForceEv := 0;
  N := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do If (Lot[CurLot].Obj[K].St <> 0) And (Lot[CurLot].Obj[K].Spare = 2) Then Inc(N);
  Check('fuite d''eau : la plomberie fuit, une flaque', (N > 0) And (CountT(OB_PUDDLE) > 0));
  { electrocution sans mort : option non }
  P := PerNamed('Martin'); A := ActOf(P);
  AccDeath := 0; O := FindObj(OB_TV);
  ForceEv := 1; Ok := ShockCheck(A, O); ForceEv := 0;
  Check('reparer : risque d''electrocution (decharge, souvenir de l''accident)', Ok And (Act[A].Anim = AN_FAINT) And (Per[P].Alive <> 0));
  { ---- services par telephone ---- }
  Fresh2b(0, 0);
  P := PerNamed('Sophie'); A := ActOf(P);
  Minute := 9 * 60;
  For K := 0 To 1 Do
  Begin
    I := FreeFloorTile(True, -1);
    If I >= 0 Then Dummy := AddObj(OB_PUDDLE, I Mod LW, I Div LW, 0);
    BuildOcc(CurLot);
  End;
  N := CountT(OB_PUDDLE);
  O := FindObj(OB_PHONE);
  Ok := QPush(A, IX_CALL, O, SV_MAID, 0);
  J := 0;
  While (J < 60) And (KindHere(AK_MAID) < 0) Do Begin Sim2b(1); Inc(J); End;
  Check('telephone : Appeler... la femme de menage (abonnement, arrivee en ' + IStr(J) + ' min)', (FX[0].Maid <> 0) And (KindHere(AK_MAID) >= 0));
  J := 0;
  While (J < 200) And (CountT(OB_PUDDLE) > 0) Do Begin Sim2b(1); Inc(J); End;
  Check('service : la femme de menage nettoie les flaques (' + IStr(N) + ' en ' + IStr(J) + ' min)', CountT(OB_PUDDLE) = 0);
  DoCall(SV_GARDEN, A);
  Check('service : le jardinier vient (abonnement)', (FX[0].Garden <> 0) And (KindHere(AK_GARDEN) >= 0));
  DoCall(SV_PIZZA, A);
  Check('service : le livreur de pizza est commande', PizzaAt > 0);
  DoCall(SV_NANNY, A);
  Check('service : gardienne inscrite', FX[0].Nanny <> 0);
  { la gardienne vient quand les adultes sont partis }
  For K := 0 To MAXACT - 1 Do
    If IsViv(K) And (Act[K].Kind = AK_FAM) And (Per[Act[K].P].Stage >= AG_ADULTE) Then
    Begin Act[K].Away := 1; Act[K].Visible := 0; Act[K].AwayEnd := MinAbs + 600; Act[K].AwayKind := 0; End;
  Minute := (Minute Div 10) * 10 + 9;
  Sim2b(2);
  Check('service : la gardienne arrive aupres de Lea', KindHere(AK_NANNY) >= 0);
  { ---- cambriolage nocturne, alarme, police ---- }
  Fresh2b(0, 0);
  I := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do If (I < 0) And (Lot[CurLot].Obj[K].T = OB_WLAMP) Then I := K;
  If I >= 0 Then Dummy := AddObj(OB_ALARM, Lot[CurLot].Obj[I].X, Lot[CurLot].Obj[I].Y, Lot[CurLot].Obj[I].R)
  Else Dummy := AddObj(OB_ALARM, 0, 0, 0);
  Minute := 59; Ev.BurgDay := -1; ForceEv := 1;
  Sim2b(1);
  ForceEv := 0;
  B := Ev.BurgA;
  Check('cambriolage : un cambrioleur arrive a ' + ClockStr, (B >= 0) And (Act[B].Kind = AK_BURGLAR));
  N := 0; Ok := False; Ok2 := False;
  While (N < 240) And (KindHere(AK_BURGLAR) >= 0) Do
  Begin
    Sim2b(1); Inc(N);
    If KindHere(AK_POLICE) >= 0 Then Ok := True;
    If (B >= 0) And (Act[B].Used <> 0) And (Act[B].Kind = AK_BURGLAR) And (Act[B].St = 30) Then Ok2 := True;
  End;
  Check('cambriolage : l''alarme appelle la police, arrestation (' + IStr(N) + ' min)', Ok And Ok2);
  { sans alarme : le cambrioleur vole, souvenir et crainte }
  Fresh2b(0, 0);
  Minute := 59; Ev.BurgDay := -1; ForceEv := 1;
  For K := 0 To MAXACT - 1 Do
    If IsViv(K) Then Begin Act[K].Away := 1; Act[K].Visible := 0; Act[K].AwayEnd := MinAbs + 900; Act[K].AwayKind := 0; End;
  Sim2b(1);
  ForceEv := 0;
  N := 0; V := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T <> 0 Then Inc(V);
  While (N < 240) And (KindHere(AK_BURGLAR) >= 0) Do Begin Sim2b(1); Inc(N); End;
  J := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T <> 0 Then Inc(J);
  P := PerNamed('Martin');
  Check('cambriolage : maison vide, un objet vole (' + IStr(V) + ' -> ' + IStr(J) + ' objets), souvenir', (J < V) And HasMemory(P, ME_BURGLAR));
  { ---- maladie, prime, visite, soucoupe ---- }
  Fresh2b(0, 0);
  P := PerNamed('Martin'); A := ActOf(P);
  PY[P].Ill := 1; PY[P].IllMin := 100; PY[P].Rest := 359;
  Act[A].NQ := 0; Dummy := QPush(A, IX_SLEEP, FindObj(OB_BED2), -1, 0); Act[A].St := 3;
  HealthMinute;
  Check('maladie : le repos au lit guerit', PY[P].Ill = 0);
  PY[P].Ill := 1; V := Fam[0].Funds;
  Ok := Use2bDone(A, IX_HEAL, -1);
  Check('maladie : soins a l''hopital (' + IStr(V - Fam[0].Funds) + ' V$)', (PY[P].Ill = 0) And (V - Fam[0].Funds = 80));
  LastWork[A] := Day; Per[P].Perf := 80; Ev.BonusDay := -1; Minute := 19 * 60 - 1; ForceEv := 1;
  Act[A].NQ := 0; Act[A].Away := 0;
  Sim2b(1);
  ForceEv := 0;
  Check('prime au travail : souvenir et Vivors', HasMemory(P, ME_BONUS));
  Fresh2b(0, 0);
  Minute := 11 * 60 + 29; ForceEv := 1; Ev.VisitDay := -1;
  Sim2b(1);
  ForceEv := 0;
  Check('visite inattendue d''un voisin', VisitorCount > 0);
  Fresh2b(0, 0);
  P := PerNamed('Martin'); A := ActOf(P);
  Minute := 23 * 60;
  ForceEv := 1; AlienCheck(A); ForceEv := 0;
  For K := 1 To 310 Do EventStep;
  Check('soucoupe : Martin est enleve (telescope, la nuit)', (Act[A].Away <> 0) And (Act[A].AwayKind = 30));
  Act[A].AwayEnd := MinAbs;
  EventMinute;
  For K := 1 To 245 Do EventStep;
  Check('soucoupe : retour le lendemain avec un souvenir de l''espace', (Act[A].Away = 0) And (FindObj(OB_SOUVENIR) >= 0) And
    HasMemory(P, ME_ALIEN));
  { ---- les causes de deces (option oui, puis non) ---- }
  Check('deces de faim (option oui) : fondu, Faucheuse, deuil, tombe', DeathCase(DC_HUNGER, True));
  Check('faim, option non : on survit', DeathCase(DC_HUNGER, False));
  Check('deces dans l''incendie (option oui)', DeathCase(DC_FIRE, True));
  Check('incendie, option non : suie seulement', DeathCase(DC_FIRE, False));
  Check('noyade dans une piscine sans echelle (option oui)', DeathCase(DC_DROWN, True));
  Check('piscine sans echelle, option non : repeche par un voisin', DeathCase(DC_DROWN, False));
  Check('electrocution (option oui)', DeathCase(DC_ELEC, True));
  Check('electrocution, option non : une decharge', DeathCase(DC_ELEC, False));
  Check('maladie non soignee (option oui)', DeathCase(DC_ILL, True));
  Check('maladie, option non : guerison tardive', DeathCase(DC_ILL, False));
  Check('chute d''un satellite (option oui)', DeathCase(DC_SAT, True));
  Check('satellite, option non : il tombe a cote', DeathCase(DC_SAT, False) And (FindObj(OB_SATDEB) >= 0));
  { piscine avec echelle : rien }
  Fresh2b(0, 0);
  P := PerNamed('Martin'); A := ActOf(P);
  O := -1;
  For K := 0 To 300 Do
    If O < 0 Then
    Begin
      I := (Hash(K, 3, 9) Mod (LW - 4)) + ((Hash(K, 4, 9) Mod (LH - 6)) * LW);
      If CanPlace(OB_POOL, I Mod LW, I Div LW, 0) Then O := AddObj(OB_POOL, I Mod LW, I Div LW, 0);
    End;
  If O >= 0 Then Dummy := AddObj(OB_LADDER, Lot[CurLot].Obj[O].X + 3, Lot[CurLot].Obj[O].Y, 0);
  Per[P].Need[N_ENERGIE] := 400;
  Use2bMinute(A, IX_SWIM, O);
  Check('piscine avec echelle : on en sort sans danger', (O >= 0) And PoolLadder(O) And (PY[P].Trapped = 0));
  { fantome et peur }
  Fresh2b(1, 1);
  P := PerNamed('Julien'); Pm := PerNamed('Mai');
  KillViveo(P, DC_FIRE);
  O := -1;
  For K := 0 To Lot[CurLot].NObj - 1 Do
    If ((Lot[CurLot].Obj[K].T = OB_GRAVE) Or (Lot[CurLot].Obj[K].T = OB_URN)) And (Lot[CurLot].Obj[K].V = P + 1) Then O := K;
  Per[P].Ghost := 1;
  Minute := 23 * 60 - 1; Ev.GhostDay := -1; ForceEv := 1;
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_REAPER) Then Act[K].Used := 0;
  Sim2b(1);
  B := KindHere(AK_GHOST);
  Check('fantome : la nuit, il revient pres de sa tombe (couleur de l''incendie)', (O >= 0) And (B >= 0) And (Act[B].P = P) And
    (DeathRamp[PX[P].Cause] = R_RED));
  A := ActOf(Pm);
  If (A >= 0) And (B >= 0) Then
  Begin
    Act[A].X := Act[B].X + 20; Act[A].Y := Act[B].Y; Act[A].NQ := 0; ALv[A] := 0; Act[A].Away := 0;
    Act[B].AnimT := 25;
    AccDeath := 1; PY[Pm].Scared := 0;
    SvcStep(B);
  End;
  Check('fantome : Mai a peur (souvenir) ; une aine peut mourir de peur', (A >= 0) And (PY[Pm].Scared <> 0) And HasMemory(Pm, ME_GHOST) And
    (PY[Pm].DieQ = DC_FRIGHT));
  PY[Pm].DieQ := 0;
  ForceEv := 0;
  If A >= 0 Then GraveCalm(A, O);
  Check('Se recueillir : le fantome est apaise', (Per[P].Ghost = 0) And (KindHere(AK_GHOST) < 0));
  { ---- factures impayees : rappel, huissier ---- }
  Fresh2b(0, 0);
  Fam[0].Bills := 900; Fam[0].BillDays := 7; FX[0].RemDay := 0;
  Minute := 9 * 60 - 1;
  Sim2b(1);
  Check('factures : rappel au bout de trois jours', FX[0].RemDay <> 0);
  V := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T <> 0 Then Inc(V);
  Minute := 11 * 60 - 1;
  Sim2b(1);
  B := KindHere(AK_BAILIFF);
  Check('factures : l''huissier arrive au bout de sept jours (fourgon)', (B >= 0) And HasMemory(PerNamed('Sophie'), ME_SEIZE));
  N := 0;
  While (N < 300) And (Fam[0].Bills > 0) Do Begin Sim2b(1); Inc(N); End;
  J := 0;
  For K := 0 To Lot[CurLot].NObj - 1 Do If Lot[CurLot].Obj[K].T <> 0 Then Inc(J);
  Check('huissier : objets saisis jusqu''a couvrir la dette (' + IStr(V - J) + ' objets, ' + IStr(N) + ' min)', (Fam[0].Bills = 0) And (J < V));
  { ---- cuisine brulee : la famille affamee commande une pizza ---- }
  Fresh2b(0, 0);
  For O := 0 To Lot[CurLot].NObj - 1 Do
    If (Lot[CurLot].Obj[O].T = OB_FRIDGE) Or (Lot[CurLot].Obj[O].T = OB_STOVE) Then
    Begin
      Lot[CurLot].Obj[O].V := Lot[CurLot].Obj[O].T; Lot[CurLot].Obj[O].T := OB_ASH; Lot[CurLot].Obj[O].R := 0;
    End;
  BuildOcc(CurLot);
  For K := 0 To MAXACT - 1 Do If IsViv(K) Then Per[Act[K].P].Need[N_FAIM] := 3000;
  AutoLevel := 2; Minute := 18 * 60; Ok := False; N := 0;
  While (N < 240) And Not Ok Do
  Begin
    Sim2b(1); Inc(N);
    If (PizzaAt > 0) Or (CountT(OB_PIZZA) > 0) Then Ok := True;
  End;
  AutoLevel := 0;
  Check('cuisine brulee (sans refrigerateur) : la famille affamee commande une pizza (' + IStr(N) + ' min)', Ok);
  { ---- sortie en ville : autobus, puis metro ---- }
  Fresh2b(0, 0);
  Minute := 10 * 60; Ms := MinAbs;
  V := Fam[0].Funds;
  StartTrip(7, TR_BUS);
  N := 0; Ok := False;
  While (N < 240) And (CurLot <> 7) Do
  Begin
    Sim2b(1); Inc(N);
    For K := 0 To NVEH - 1 Do If (VSt[K] <> 0) And (VKind[K] = VK_CITY) Then Ok := True;
  End;
  P := PerNamed('Martin');
  J := 0;
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_VISIT) Then Inc(J);
  Check('sortie : autobus de la ligne 7 jusqu''au cafe (' + IStr(N) + ' min, ' + IStr(V - Fam[0].Funds) + ' V$, ' + IStr(J) + ' habitues)',
    Ok And (CurLot = 7) And (Lot[CurLot].Kind = LK_COMMU) And (J > 0) And HasMemory(P, ME_OUTING) And (V > Fam[0].Funds));
  Sim2b(30);
  Check('sortie : le temps continue sur le terrain communautaire (' + ClockStr + ')', MinAbs > Ms + 30);
  GoHomeVia(TR_METRO);
  N := 0;
  While (N < 240) And (CurLot <> 0) Do Begin Sim2b(1); Inc(N); End;
  Check('sortie : retour a la maison en metro (' + IStr(N) + ' min)', (CurLot = 0) And (CurFam = 0));
  { la nuit suivante, la vie reprend a la maison : cambriolage possible }
  ForceEv := 1; AccDeath := 0; Ok := False; N := 0;
  While (N < 24 * 60) And Not Ok Do
  Begin
    Sim2b(1); Inc(N);
    If KindHere(AK_BURGLAR) >= 0 Then Ok := True;
  End;
  ForceEv := 0; AccDeath := 1;
  J := 0;
  For K := 0 To MAXACT - 1 Do If Act[K].Used <> 0 Then Inc(J);
  Check('sortie : de retour, les evenements de la nuit reprennent (cambrioleur a ' + ClockStr + ', ' + IStr(J) + ' personnages)', Ok);
  Fresh2b(0, 0);
  StartTrip(9, TR_CAR);
  N := 0;
  While (N < 240) And (CurLot <> 9) Do Begin Sim2b(1); Inc(N); End;
  Check('sortie : taxi jusqu''a l''hopital (' + IStr(N) + ' min)', CurLot = 9);
  { ---- option Morts accidentelles dans VIVEO.INI ---- }
  V := AccDeath;
  AccDeath := 0; SaveCfg; AccDeath := 1; LoadCfgV;
  Check('option Morts accidentelles relue de VIVEO.INI', AccDeath = 0);
  AccDeath := V; SaveCfg;
  { ---- sauvegarde VIV3 : etage, evenements ---- }
  Fresh2b(1, 1);
  PY[PerNamed('Mai')].Ill := 1; FX[1].Maid := 1;
  Ok := SaveGame('VIVEOTST.SAV');
  FillChar(Up, SizeOf(Up), 0); PY[PerNamed('Mai')].Ill := 0; FX[1].Maid := 0;
  Ok := Ok And LoadGame('VIVEOTST.SAV');
  Check('sauvegarde VIV3 : etage, maladie, abonnement relus', Ok And (Up[1].Has <> 0) And (Up[1].StOk <> 0) And
    (PY[PerNamed('Mai')].Ill = 1) And (FX[1].Maid = 1));
  { ---- trois jours de vie avec tous les evenements forces ---- }
  Fresh2b(0, 0);
  AutoLevel := 2; ForceEv := 1; MaxT := 0; AccDeath := 0;
  For K := 1 To 3 * 1440 Do
  Begin
    Ms := NowMs;
    Sim2b(1);
    Ms := MsSince(Ms);
    If Ms > MaxT Then MaxT := Ms;
  End;
  ForceEv := 0; AccDeath := 1;
  Check('3 jours d''evenements forces sans blocage (' + ClockStr + ', minute la plus lente ' + IStr(MaxT) + ' ms)', Day >= 8);
  AutoLevel := 2;
End;

{ mises en scene de la phase 2b pour les captures (/ECRAN:30 a 44) : vraie
  partie, vraies regles (les tirages au sort sont forces le temps de la
  mise en place), puis pause }
Procedure EcSim(Mins : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Mins * SUBMIN Do Begin SimStep; If DlgK = DK_CHANCE Then DlgK := DK_NONE; End;
End;

Procedure EcranVie2b(N : LongInt);
Var A, B, P, O, K, I, F : LongInt;
Begin
  Case N Of
    30 :
      Begin
        { incendie dans la cuisine des Lavoie : flammes, panique, pompiers }
        Minute := 17 * 60;
        PlayLot(0);
        O := FindObj(OB_STOVE);
        StartFire(O);
        K := 0;
        While (K < 90) And Not ((KindHere(AK_FIREM) >= 0) And (Act[KindHere(AK_FIREM)].St = 3)) Do Begin EcSim(1); Inc(K); End;
        SetZoom(1); CenterOnW(Lot[CurLot].Obj[O].X * QT, Lot[CurLot].Obj[O].Y * QT + QT * 3);
        Speed := 0;
      End;
    31, 32 :
      Begin
        { l'etage des Tremblay-Nguyen ; 32 : Mai dans l'escalier }
        Minute := 10 * 60;
        PlayLot(1);
        A := ActOf(PerNamed('Mai'));
        AutoLevel := 0;
        SwLevel(1); O := FindObj(OB_BED1); I := FreeFloorTile(True, Lot[CurLot].Obj[O].Y * LW + Lot[CurLot].Obj[O].X); SwLevel(0);
        If (A >= 0) And (I >= 0) Then Dummy := QPush(A, IX_GOTO, -1, I + 2000, 0);
        K := 0;
        If N = 32 Then
          While (K < 200 * SUBMIN) And Not ((A >= 0) And (ClSt[A] = 2) And (ClT[A] >= 22)) Do Begin SimStep; Inc(K); End
        Else
          While (K < 200) And Not ((A >= 0) And (ALv[A] = 1) And (Act[A].NQ = 0)) Do Begin EcSim(1); Inc(K); End;
        If N = 31 Then SetViewLv(1);
        SelA := A; SetZoom(1);
        If N = 31 Then CenterOnW(10 * QT, 11 * QT)
        Else If A >= 0 Then CenterOnW(Act[A].X, Act[A].Y);
        AutoLevel := 2;
        Speed := 0;
      End;
    33 :
      Begin
        { cambriolage la nuit : l'alarme a sonne, la police arrive }
        Minute := 59;
        PlayLot(0);
        O := FindObj(OB_WLAMP);
        If O >= 0 Then Dummy := AddObj(OB_ALARM, Lot[CurLot].Obj[O].X, Lot[CurLot].Obj[O].Y, Lot[CurLot].Obj[O].R);
        Ev.BurgDay := -1; ForceEv := 1; EcSim(1); ForceEv := 0;
        K := 0;
        While (K < 3000) And Not ((KindHere(AK_POLICE) >= 0) And (Act[KindHere(AK_POLICE)].St >= 2) And (Act[KindHere(AK_POLICE)].Visible <> 0)) Do
        Begin SimStep; Inc(K); End;
        For K := 1 To 40 Do SimStep;
        B := KindHere(AK_BURGLAR);
        SetZoom(1);
        If B >= 0 Then CenterOnW(Act[B].X, Act[B].Y);
        Speed := 0;
      End;
    34 :
      Begin
        { fantome de Julien (mort dans un incendie) pres de sa tombe }
        Minute := 22 * 60 + 50;
        PlayLot(1);
        P := PerNamed('Julien');
        { un adulte present sur le terrain (sinon pas de tombe) }
        If ActOf(P) < 0 Then
          For K := MAXACT - 1 DownTo 0 Do
            If IsViv(K) And (Act[K].Kind = AK_FAM) And (Act[K].Away = 0) And (Per[Act[K].P].Stage >= AG_ADULTE) Then P := Act[K].P;
        KillViveo(P, DC_FIRE);
        Per[P].Ghost := 1; FadeT := 0;
        For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_REAPER) Then Act[K].Used := 0;
        ForceEv := 1; EcSim(15); ForceEv := 0;
        EcSim(3);
        B := -1;
        For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].Kind = AK_GHOST) And (Act[K].P = P) Then B := K;
        If B < 0 Then B := KindHere(AK_GHOST);
        O := FindObj(OB_SOFA);
        If O >= 0 Then I := FreeFloorTile(True, (Lot[CurLot].Obj[O].Y + 2) * LW + Lot[CurLot].Obj[O].X) Else I := -1;
        If (B >= 0) And (I >= 0) Then
        Begin
          { le fantome hante le salon (piece eclairee) }
          TileC(I, Act[B].X, Act[B].Y);
          Act[B].NWp := 0; Act[B].IWp := 0; AddWp(B, Act[B].X, Act[B].Y);
        End;
        SetZoom(1);
        If B >= 0 Then CenterOnW(Act[B].X, Act[B].Y);
        Speed := 0; DlgK := DK_NONE;
      End;
    35 :
      Begin
        { la soucoupe : Martin monte dans le faisceau, la nuit }
        Minute := 23 * 60;
        PlayLot(0);
        A := ActOf(PerNamed('Martin'));
        I := FreeFloorTile(False, (LH - 4) * LW + CurbX);
        If (A >= 0) And (I >= 0) Then
        Begin
          PutAt(A, I Mod LW, I Div LW, 0, 0);
          ForceEv := 1; AlienCheck(A); ForceEv := 0;
          For K := 1 To 120 Do EventStep;
          SetZoom(1); CenterOnW(Act[A].X, Act[A].Y);
          ViewY := MaxI(0, ViewY - 100);
        End;
        Speed := 0;
      End;
    36 :
      Begin
        { un morceau de satellite tombe dans le jardin }
        Minute := 14 * 60;
        PlayLot(0);
        A := ActOf(PerNamed('Sophie'));
        I := FreeFloorTile(False, (LH - 4) * LW + CurbX);
        If (A >= 0) And (I >= 0) Then
        Begin
          PutAt(A, I Mod LW, I Div LW, 0, 0);
          Ev.SatA := -1; Ev.SatX := Act[A].X + QT * 2; Ev.SatY := Act[A].Y - QT; Ev.SatT := 1;
          For K := 1 To 70 Do EventStep;
          SetZoom(1); CenterOnW(Ev.SatX, Ev.SatY);
          ViewY := MaxI(0, ViewY - 50);
        End;
        Speed := 0;
      End;
    37 :
      Begin
        { factures impayees : l'huissier saisit des objets }
        Minute := 10 * 60 + 55;
        PlayLot(0);
        Fam[CurFam].Bills := 1500; Fam[CurFam].BillDays := 8; FX[CurFam].RemDay := Day + 1;
        K := 0;
        While (K < 120) And Not ((KindHere(AK_BAILIFF) >= 0) And (Act[KindHere(AK_BAILIFF)].St = 3)) Do Begin EcSim(1); Inc(K); End;
        B := KindHere(AK_BAILIFF);
        SetZoom(1);
        If B >= 0 Then CenterOnW(Act[B].X, Act[B].Y);
        Speed := 0;
      End;
    38, 42, 43 :
      Begin
        { visite d'un terrain communautaire : 38 cafe, 42 hopital, 43 musee }
        Minute := 13 * 60; Day := 5;
        SelFam := 0;
        If N = 38 Then VisitLot(7) Else If N = 42 Then VisitLot(9) Else VisitLot(10);
        EcSim(25);
        SelA := 0;
        For K := MAXACT - 1 DownTo 0 Do If IsViv(K) And (Act[K].Kind = AK_FAM) And (Act[K].Away = 0) Then SelA := K;
        SetZoom(1); CenterOnW(LW * QT Div 2, LH * QT Div 2);
        Speed := 0;
      End;
    39 :
      Begin
        { l'autobus de la ligne 7 "Centre-ville" s'arrete pour la famille }
        Minute := 10 * 60;
        PlayLot(0);
        StartTrip(7, TR_BUS);
        K := 0; F := -1;
        While (K < 120 * SUBMIN) And (F < 0) Do
        Begin
          SimStep; Inc(K);
          For I := 0 To NVEH - 1 Do If (VSt[I] = 2) And (VKind[I] = VK_CITY) Then F := I;
        End;
        For K := 1 To 3 * SUBMIN Do SimStep;
        SetZoom(1);
        If F >= 0 Then CenterOnW(VX[F], STREETY - QT * 3);
        Speed := 0;
      End;
    40 :
      Begin
        { la Faucheuse (grande robe sombre) vient chercher Martin }
        Minute := 15 * 60;
        PlayLot(0);
        A := ActOf(PerNamed('Martin'));
        I := FreeFloorTile(False, (LH - 4) * LW + CurbX);
        If (A >= 0) And (I >= 0) Then PutAt(A, I Mod LW, I Div LW, 0, 0);
        If A >= 0 Then KillViveo(Act[A].P, DC_HUNGER);
        For K := 1 To 30 Do SimStep;
        FadeT := 0;
        B := KindHere(AK_REAPER);
        SetZoom(1);
        If B >= 0 Then CenterOnW(Act[B].X, Act[B].Y);
        Speed := 0; DlgK := DK_NONE;
      End;
    41 : Begin SelFam := 1; Mode := MD_QUARTIER; QSelL := 9; QHover := 9; End;
    44 :
      Begin
        PlayLot(0); SetMode(MD_CONSTR); Tool := TL_STAIRS; ToolSub := 0;
      End;
    45 :
      Begin
        { les personnages de service, en rang sur l'allee (portraits x4) }
        Minute := 11 * 60;
        PlayLot(0);
        For K := 0 To 7 Do
        Begin
          Case K Of
            0 : F := AK_MAID; 1 : F := AK_GARDEN; 2 : F := AK_REPAIR; 3 : F := AK_NANNY;
            4 : F := AK_FIREM; 5 : F := AK_POLICE; 6 : F := AK_BURGLAR;
          Else F := AK_BAILIFF;
          End;
          B := SpawnNpc(F);
          If B < 0 Then Continue;
          Act[B].X := (CurbX - 4 + K) * QT + QT Div 2; Act[B].Y := (LH - 2) * QT + QT Div 2;
          Act[B].St := 99; Act[B].Dir := Angle(QT, QT); Act[B].Anim := AN_STAND; Act[B].NWp := 0; Act[B].IWp := 0;
        End;
        SetZoom(1); CenterOnW(CurbX * QT, (LH - 3) * QT);
        Speed := 0;
      End;
  End;
End;

Procedure RunTests;
Var A, P, B, Pb, O, K, J, V, V2, G, L, T, Bad, Tx, F, Ms, N, Faint, Sum : LongInt; Ok : Boolean; S : String; Lk : TLook;
    Path : Array[0..63] Of SmallInt;
    Tl : Array[0..7] Of LongInt;
Begin
  TstN := 0; TstOk := 0;
  Log('VIVEO /TEST : essais des regles (graine ' + IStr(Seed0) + ')');
  If TestMode = 2 Then
  Begin
    Tests2b;
    Log('VIVEO /TEST : ' + IStr(TstN) + ' essais, ' + IStr(TstOk) + ' OK, ' + IStr(TstN - TstOk) + ' ECHEC');
    Exit;
  End;
  NewNeighborhood;
  Check('quartier : 4 familles, 8 terrains', (Fam[0].Used <> 0) And (Fam[3].Used <> 0) And (Lot[7].Kind = LK_COMMU));
  EnterLot(0, 0);
  A := 0; P := Act[A].P;
  Check('famille Lavoie : 3 Viveos sur le terrain', (Act[0].Used <> 0) And (Act[1].Used <> 0) And (Act[2].Used <> 0));
  { besoins }
  SetNeeds(P, 8000);
  Act[A].Away := 0; Act[A].NQ := 0;
  V := Per[P].Need[N_FAIM];
  For K := 1 To 60 Do MajBesoins(A);
  Check('les besoins baissent avec le temps (faim ' + IStr(V Div 100) + ' -> ' + IStr(Per[P].Need[N_FAIM] Div 100) + ')',
    Per[P].Need[N_FAIM] < V);
  SetNeeds(P, 9500);
  V := Mood(P);
  SetNeeds(P, 1000);
  V2 := Mood(P);
  Check('humeur : besoins combles ' + IStr(V) + ', besoins vides ' + IStr(V2), (V >= 80) And (V2 <= 25) And (V2 >= 0) And (V <= 100));
  { chemins }
  O := FindObj(OB_FRIDGE);
  G := BestAccess(A, O);
  Check('A* : le refrigerateur est atteignable', (O >= 0) And (G >= 0) And PathTo(A, G));
  N := AStar(CurLot, (LH - 1) * LW + CurbX, G, False, Path, 64);
  Check('A* : de la rue a la cuisine en ' + IStr(N) + ' pas', N > 0);
  { reservations }
  O := FindObj(OB_TOILET);
  Ok := Reserve(O, 0);
  Check('reservation : la toilette est prise par un seul Viveo', Ok And (FreeSlot(O, 1) < 0));
  Release(0);
  Check('reservation : liberee ensuite', FreeSlot(O, 1) = 0);
  { choix de l'IA }
  AutoLevel := 1; Minute := 12 * 60;
  For B := 0 To MAXACT - 1 Do If Act[B].Used <> 0 Then SetNeeds(Act[B].P, 9000);
  SetNeeds(P, 9000); Per[P].Need[N_FAIM] := 600;
  K := AiChoice(A);
  Check('IA : affame, il va manger (' + IxName[MaxI(0, K)] + ')', (K = IX_SNACK) Or (K = IX_COOK) Or (K = IX_EAT) Or (K = IX_PIZZA) Or (K = IX_EATPIZ));
  SetNeeds(P, 9000); Per[P].Need[N_VESSIE] := 500;
  K := AiChoice(A);
  Check('IA : vessie pleine, toilette (' + IxName[MaxI(0, K)] + ')', K = IX_TOILET);
  SetNeeds(P, 9000); Per[P].Need[N_ENERGIE] := 400; Minute := 23 * 60;
  K := AiChoice(A);
  Check('IA : epuise la nuit, il va dormir (' + IxName[MaxI(0, K)] + ')', (K = IX_SLEEP) Or (K = IX_NAP));
  SetNeeds(P, 9000); Per[P].Need[N_HYGIENE] := 500; Minute := 12 * 60;
  K := AiChoice(A);
  Check('IA : sale, douche ou bain (' + IxName[MaxI(0, K)] + ')', (K = IX_SHOWER) Or (K = IX_BATH) Or (K = IX_WASHH));
  Check('IA : diagnostic P = U + I + A - D - R garde', (Act[A].DecN > 0) And (Act[A].DecS[0] >= Act[A].DecS[MaxI(0, Act[A].DecN - 1)]));
  { relations }
  B := 1; Pb := Act[B].P;
  V := RelD[P, Pb];
  RelAdd(P, Pb, 8);
  Check('relations : +8 apres une bonne discussion (' + IStr(V) + ' -> ' + IStr(RelD[P, Pb]) + ')', RelD[P, Pb] > V);
  { carriere }
  Check('salaire Informatique : 120 V$ au premier echelon', Salary(CA_INFO, 0) = 120);
  Per[P].Career := CA_INFO; Per[P].Level := 0; Per[P].Perf := 70;
  Per[P].Skill[CarSk1[CA_INFO]] := 5; Per[P].Skill[CarSk2[CA_INFO]] := 5;
  V := Fam[CurFam].Funds;
  Act[A].Away := 1; Act[A].Partner := 70;
  WorkReturn(A);
  Check('travail : salaire verse et promotion (' + JobTitle(P) + ')', (Per[P].Level = 1) And (Fam[CurFam].Funds > V));
  { age }
  Pb := Act[2].P;
  K := Per[Pb].Stage;
  Per[Pb].AgeD := AgeDays[K];
  NewDay;
  If PX[Pb].BDay <> 0 Then AgeUp(Pb, True);
  Check('age : ' + Per[Pb].First + ' grandit a son anniversaire (' + AgeName[Per[Pb].Stage] + ')', Per[Pb].Stage = K + 1);
  { factures }
  V := Fam[CurFam].Bills;
  NewDay; NewDay; NewDay;
  Check('factures : arrivent tous les trois jours (' + IStr(Fam[CurFam].Bills) + ' V$)', Fam[CurFam].Bills > V);
  { pieces }
  FindRooms(0);
  Ok := False;
  For K := 1 To NRoom Do If RoomName[K] = 'Cuisine' Then Ok := True;
  Check('pieces : ' + IStr(NRoom) + ' pieces trouvees, dont la cuisine', (NRoom >= 4) And Ok);
  { achat et construction }
  BuildOcc(CurLot);
  O := FindObj(OB_FRIDGE);
  Check('achat : refus sur une case occupee', Not CanPlace(OB_CHAIR, Lot[CurLot].Obj[O].X, Lot[CurLot].Obj[O].Y, 0));
  Ok := False;
  For J := 0 To 3 Do
    For K := 0 To LW - 1 Do
      If (Not Ok) And CanPlace(OB_FLOWERS, K, J, 0) Then Begin Ok := True; Tx := K; L := J; End;
  Check('achat : massif de fleurs pose dans le jardin', Ok);
  If Ok Then
  Begin
    V := Fam[CurFam].Funds;
    O := AddObj(OB_FLOWERS, Tx, L, 0);
    Charge(ObPrice[OB_FLOWERS]);
    Check('achat : objet ajoute et paye', (O >= 0) And (Fam[CurFam].Funds = V - ObPrice[OB_FLOWERS]));
    Lot[CurLot].Obj[O].T := 0;
  End;
  V := WallRun(1, 1, 4, 1, WT_WALL, False);
  Check('construction : un mur de 3 cases coute ' + IStr(V) + ' V$', V = 3 * WtPrice[WT_WALL]);
  V := FloorRect(0, 0, 1, 1, 1, False);
  Check('construction : parquet de 4 cases ' + IStr(V) + ' V$', V = 4 * FlPrice[1]);
  { acces a tous les objets des maisons livrees }
  For L := 0 To 3 Do
  Begin
    CurLot := L;
    FindRooms(L); BuildOcc(L); FindCurb;
    DistFrom(L, (LH - 1) * LW + CurbX);
    Bad := 0; S := '';
    For O := 0 To Lot[L].NObj - 1 Do
    Begin
      T := Lot[L].Obj[O].T;
      If (T = 0) Or (ObIx1[T] = 0) Then Continue;
      If (ObFlags[T] And OF_WALL) <> 0 Then Continue;
      N := AccessTiles(O, Tl);
      Ok := False;
      For K := 0 To N - 1 Do If DistM[Tl[K]] < 999999 Then Ok := True;
      If Not Ok Then
      Begin
        Inc(Bad);
        If Length(S) < 60 Then S := S + ' ' + ObName[T];
      End;
    End;
    Check('maison ' + IStr(L) + ' (' + Lot[L].Name + ') : tous les objets sont accessibles' + S, Bad = 0);
    Bad := 0; S := '';
    For O := 0 To Lot[L].NObj - 1 Do
      If WallObjBad(L, O) Then
      Begin
        Inc(Bad);
        If Length(S) < 60 Then S := S + ' ' + ObName[Lot[L].Obj[O].T] + '(' + IStr(Lot[L].Obj[O].X) + ',' + IStr(Lot[L].Obj[O].Y) + ',' + IStr(Lot[L].Obj[O].R) + ')';
      End;
    Check('maison ' + IStr(L) + ' : objets muraux contre un mur' + S, Bad = 0);
  End;
  { enregistrement }
  EnterLot(0, 0);
  V := Fam[0].Funds; V2 := Lot[0].NObj;
  Ok := SaveGame('VIVEOTST.SAV');
  Check('enregistrement : VIVEOTST.SAV ecrit (' + IStr(SvPos) + ' octets)', Ok);
  Fam[0].Funds := 1; Lot[0].NObj := 0; Day := 99;
  Ok := LoadGame('VIVEOTST.SAV');
  Check('relecture : fonds, objets et jour retrouves', Ok And (Fam[0].Funds = V) And (Lot[0].NObj = V2) And (Day <> 99));
  { phase 2a : cycle de la vie, famille, ecole }
  RunLifeTests;
  { visite : l'invite repart a l'heure dite (il ne se remet pas a jouer) }
  NewNeighborhood;
  EnterLot(0, 0);
  AutoLevel := 2;
  Minute := 14 * 60;
  V := InviteGuest(Act[1].P);
  Pb := -1;
  If V >= 0 Then Begin Act[V].AwayEnd := MinAbs + 30; Pb := Act[V].P; End;
  For K := 1 To 240 * SUBMIN Do
  Begin
    SimStep;
    If DlgK <> 0 Then DlgK := 0;
    If JobOfferA >= 0 Then JobOfferA := -1;
  End;
  { (la place de l'invite a pu servir a une visite inattendue : on suit la personne) }
  If Pb >= 0 Then V2 := ActOf(Pb) Else V2 := -1;
  Check('visite : l''invite repart a l''heure dite (' + ClockStr + ')', (V >= 0) And ((V2 < 0) Or (Act[V2].Kind <> AK_VISIT)));
  { les Bouchard emmenagent au 41 : Nathalie prend son covoiturage de 08:00 }
  NewNeighborhood;
  Ok := MoveIn(3, 3);
  EnterLot(3, 3);
  AutoLevel := 2;
  Minute := 7 * 60 + 40;
  B := -1;
  For K := 0 To MAXACT - 1 Do If (Act[K].Used <> 0) And (Act[K].P >= 0) Then If Per[Act[K].P].Stage = AG_ADULTE Then B := K;
  For K := 1 To 90 * SUBMIN Do
  Begin
    SimStep;
    If DlgK <> 0 Then DlgK := 0;
    If JobOfferA >= 0 Then JobOfferA := -1;
  End;
  S := '?';
  If B >= 0 Then S := IxName[MaxI(0, Act[B].QK[0])] + ', ' + IStr(Act[B].NQ);
  Check('41, rue des Erables : Nathalie part au travail (' + ClockStr + ', ' + S + ')', Ok And (B >= 0) And (Act[B].Away <> 0) And
    (Per[Act[B].P].Missed = 0));
  { deux jours de vie simulee }
  NewNeighborhood;
  EnterLot(0, 0);
  AutoLevel := 2;
  Ms := NowMs; Faint := 0;
  V := Fam[0].Funds;
  For K := 1 To 2 * 1440 * SUBMIN Do
  Begin
    SimStep;
    If (K Mod SUBMIN = 0) Then
      For J := 0 To MAXACT - 1 Do If (Act[J].Used <> 0) And (Act[J].Anim = AN_FAINT) Then Inc(Faint);
    If DlgK <> 0 Then DlgK := 0;
    If JobOfferA >= 0 Then JobOfferA := -1;
  End;
  Ms := MsSince(Ms);
  Sum := 0; N := 0;
  For J := 0 To MAXACT - 1 Do
    If (Act[J].Used <> 0) And (Act[J].Kind = AK_FAM) Then Begin Sum := Sum + Mood(Act[J].P); Inc(N); End;
  If N > 0 Then Sum := Sum Div N;
  Log('  (2 jours : ' + IStr(Ms) + ' ms, soit ' + IStr(Ms * 1000 Div (2 * 1440 * SUBMIN)) + ' us par pas ; humeur moyenne ' + IStr(Sum) +
    ', fonds ' + IStr(V) + ' -> ' + IStr(Fam[0].Funds) + ' V$)');
  Check('vie simulee : 2 jours sans blocage, ' + ClockStr, (Day = 2) And (N = 3));
  Check('vie simulee : salaires verses (gagne ' + IStr(Fam[0].Earned) + ' V$)', Fam[0].Earned > 0);
  Check('vie simulee : humeur moyenne correcte (' + IStr(Sum) + ')', Sum >= 30);
  { rendu des personnages : images non vides et temps de calcul }
  If RBf <> Nil Then
  Begin
    LookOf(Act[0].P, Lk);
    For K := 0 To 3 Do
    Begin
      Ms := NowMs;
      Case K Of
        0 : RPortrait(Lk, 84, 60);
        1 : RPortrait(Lk, 150, 60);
        2 : RBody(Lk, 158, 0, 60);
      Else
        For J := 0 To 7 Do RSprite(Lk, PS_STAND, 0, J, 42);
      End;
      Ms := MsSince(Ms);
      N := 0;
      For J := 0 To RW * RH - 1 Do If RMt^[J] <> 0 Then Inc(N);
      Case K Of
        0 : S := 'portrait 84'; 1 : S := 'portrait 150'; 2 : S := 'apercu en pied 158';
      Else S := '8 sprites 42';
      End;
      Check('rendu : ' + S + ' (' + IStr(RW) + 'x' + IStr(RH) + ', ' + IStr(N) + ' points du Viveo, ' + IStr(Ms) + ' ms)', N > (RW * RH) Div 10);
    End;
    { phase 2a : couche sous la couverture, uniforme et toque, grossesse, bebe }
    For K := 0 To 3 Do
    Begin
      LookOf(Act[0].P, Lk);
      Case K Of
        0 : RSprite(Lk, PS_LIE, 0, 1, 64);
        1 : Begin Lk.Uni := UN_CHEF; RSprite(Lk, PS_STAND, 0, 1, 64); End;
        2 : Begin LookOf(Act[1].P, Lk); Lk.Preg := 2; RSprite(Lk, PS_STAND, 0, 2, 64); End;
      Else
        Begin Lk.Stage := AG_BEBE; RSprite(Lk, PS_LIE, 0, 1, 64); End;
      End;
      N := 0; V := 0;
      For J := 0 To RW * RH - 1 Do
      Begin
        If RMt^[J] <> 0 Then Inc(N);
        If (RMt^[J] = M_BLANKET) Or (RMt^[J] = M_HAT) Then Inc(V);
      End;
      Case K Of
        0 : S := 'couche sous la couverture'; 1 : S := 'cuisinier en toque'; 2 : S := 'femme enceinte';
      Else S := 'bebe dans son berceau';
      End;
      Check('rendu : ' + S + ' (' + IStr(RW) + 'x' + IStr(RH) + ', ' + IStr(N) + ' points, ' + IStr(V) + ' couverture/toque)',
        (N > (RW * RH) Div 20) And (RW * RH <= SPSLOT) And ((K = 2) Or (V > 20)));
    End;
  End;
  Tests2b;
  Log('VIVEO /TEST : ' + IStr(TstN) + ' essais, ' + IStr(TstOk) + ' OK, ' + IStr(TstN - TstOk) + ' ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                    }
{ ==================================================================== }

Var
  Flg, M, X, Y, FrW, FrH, ScW, ScH, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  Seed := NowMs And $7FFFFFF;
  SoundOn := 1; MusicOn := 1; TestMode := 0; AutoMode := 0; AutoDays := 0; EcranArg := 0; VieArg := 0;
  AgingOn := 1; ChP := -1; PendDlg := 0; HerP := -1; HerM := -1; HerF := -1; FadeT := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Seed := SVal(Copy(S, 7, 20));
    If S = '/TEST' Then TestMode := 1;
    If S = '/TEST2B' Then TestMode := 2;
    If S = '/AUTO' Then AutoMode := 1;
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/AUTO:') Then Begin AutoMode := 1; AutoDays := SVal(Copy(S, 7, 20)); End;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/VIE' Then VieArg := 1;
    If S = '/EVENEMENTS' Then ForceEv := 1;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ECRAN:') Then EcranArg := SVal(Copy(S, 8, 20));
  End;
  Seed0 := Seed;
  InitSin;
  InitPal;
  InitShade;
  SetSavDir;
  SaveBuf := MemGet(SAVEMAX);
  RInit; RCacheInit;
  JobOfferA := -1; PickO := -1; SelFam := -1; QSelL := -1; QHover := -1; DlgP := -1; JobP := -1; MenuObj := -1;
  Speed := 1; SpeedSave := 1; SpeedHold := 1; AutoLevel := 1; WallMode := WM_COUPE; ZoomLv := 0; Sc := 256; CamRot := 0;
  SaveName := 'VIVEO'; SaveFile := 'VIVEO.SAV'; Tool := TL_WALL; CatMode := 0; CatSel := 0; LastHour := -1;
  NewNeighborhood;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    Bg := MemGet(MaxVW * MaxVH); BgZ := MemGet(MaxVW * MaxVH * 2); IdB := MemGet(MaxVW * MaxVH);
    RunTests;
    Halt(0);
  End;
  GmLoad;
  PadLoad;
  If SoundOn <> 0 Then MakeSounds;
  MdmInit;
  Scr := MemGet(MaxVW * MaxVH);
  PrvB := MemGet(MaxVW * MaxVH);
  Bg := MemGet(MaxVW * MaxVH);
  BgZ := MemGet(MaxVW * MaxVH * 2);
  IdB := MemGet(MaxVW * MaxVH);
  QBg := MemGet(MaxVW * MaxVH);
  QZ := MemGet(MaxVW * MaxVH * 2);
  Thumb := MemGet(NOBJ * THW * THH);
  ThZ := MemGet(THW * THH * 2);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If (Scr = Nil) Or (Bg = Nil) Or (BgZ = Nil) Or (QBg = Nil) Or (QZ = Nil) Then
  Begin
    Dummy := Ask('M'#130'moire insuffisante pour Viv'#130'o.', 'Viv'#130'o', MB_OK Or MB_WARNING);
    Halt(1);
  End;
  LoadFont;
  MakeFont8;
  LoadCfgV;
  If AutoMode <> 0 Then Begin AutoLevel := 2; SoundOn := 0; MusicOn := 0; End;
  Sc := 256 + ZoomLv * 128;
  PalToBmi;
  Resize(CWant, CHWant);
  Mode := MD_TITLE;
  If (AutoMode <> 0) Or (VieArg <> 0) Then
  Begin
    PlayLot(0);
    If AutoMode <> 0 Then
    Begin
      Speed := 10;
      Log('VIVEO /AUTO : la famille Lavoie vit seule (graine ' + IStr(Seed0) + ', ' + IStr(AutoDays) + ' jour(s))');
    End;
  End;
  Case EcranArg Of
    1 :
      Begin
        PlayLot(0); SetMode(MD_ACHAT);
        CatMode := 0; CatSel := CT_SEAT; BuyT := OB_ARMCH; BuyR := 0;
        MouseX := 300; MouseY := 150;
      End;
    2 : Begin PlayLot(0); SetMode(MD_CONSTR); Tool := TL_PAPER; ToolSub := 5; End;
    3 : Begin SetMode(MD_CREATE); CrStep := 2; CrAdd(AG_ADULTE); CrAdd(AG_ENFANT); CrSel := 0; End;
    4 : Begin Mode := MD_QUARTIER; QSelL := 0; QHover := 3; End;
    5 : Begin PlayLot(0); SetMode(MD_CONSTR); PlanOn := 1; End;
    6 : Begin PlayLot(0); For K := 1 To 30 * SUBMIN Do SimStep; DlgK := DK_FINANCE; End;
    7 : Begin PlayLot(0); For K := 1 To 30 * SUBMIN Do SimStep; DlgK := DK_PENSEES; End;
    8 : Begin SelFam := 3; Mode := MD_QUARTIER; DlgK := DK_BUDGET; End;
    9 : Begin PlayLot(0); For K := 1 To 20 * SUBMIN Do SimStep; Tab := TB_COMP; End;
    10 : Begin PlayLot(0); DlgP := Act[0].P; DlgK := DK_FICHE; End;
    11 : Begin SetMode(MD_CREATE); CrStep := 0; End;
    12 : Begin SetMode(MD_CREATE); CrStep := 1; End;
    13 : Begin SetMode(MD_CREATE); CrStep := 3; CrAdd(AG_ADULTE); CrAdd(AG_ENFANT); CrAdd(AG_ENFANT); CrSel := 0; End;
    14 : Begin PlayLot(0); For K := 1 To 20 * SUBMIN Do SimStep; Tab := TB_REL; End;
    15 : Begin PlayLot(0); DlgP := Act[0].P; DlgK := DK_TREE; End;
    16 :
      Begin
        SetMode(MD_CREATE); CrStep := 3;
        CrP[0].Sex := 1; CrRandom(0, True);
        CrP[0].Hair := 1; CrP[0].HairS := 0; CrP[0].TopS := 1; CrP[0].BotS := 0;
        CrAdd(AG_ADULTE); CrP[1].Sex := 0; CrRandom(1, True);
        CrP[1].Hair := 2; CrP[1].HairS := 1; CrP[1].TopS := 2; CrP[1].BotS := 2; CrP[1].Spare := 0;
        CrAdd(AG_ENFANT); CrAdd(AG_AINE);
        CrSel := 0; DlgK := DK_PHOTO;
      End;
  End;
  If (EcranArg >= 17) And (EcranArg <= 29) Then EcranVie(EcranArg);
  If (EcranArg >= 30) And (EcranArg <= 45) Then EcranVie2b(EcranArg);
  Dummy := WinRegisterClass(Hab, Z('VIVEO'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('VIVEO'), Z2('Viv'#130'o'), 0, 0, 0, LongInt(@Client));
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
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  PlaySnd(SN_START);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
