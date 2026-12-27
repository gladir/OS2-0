{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ZOO - Mon Zoo, jeu de gestion de zoo en vue isometrique 3D
                pour le Presentation Manager d'OS2-Zero.
}

{ Mon Zoo
  -------

  Le joueur construit et dirige un parc zoologique : il prepare le terrain,
  monte les clotures, achete les animaux, trace les allees, installe les
  kiosques et les toilettes, embauche gardiens et employes d'entretien, fixe
  le prix d'entree et fait avancer la recherche. Les visiteurs arrivent si
  le zoo est beau, propre et varie ; les animaux sont heureux si leur enclos
  leur ressemble (terrain, plantes, abris, jouets, place, congeneres).

  Monde
    Une carte de 128 x 128 cases. Chaque case a un terrain (herbe, savane,
    sable, terre, neige, roche, jungle, eau douce, eau de mer, marais,
    allee), une hauteur (relief, falaises), un objet (plante, rocher, abri,
    jouet, installation, tunnel...) et deux aretes de cloture (vers le nord
    et vers l'ouest : bois, fer forge, beton, grillage, vitre, haute
    cloture, avec ou sans porte). Un enclos est une zone fermee de clotures (remplissage par
    ScanEnclosures) ; la cloture la plus faible decide des evasions.

  Cartes et modes
    Terrain vierge, Petit zoo de campagne (trois enclos deja construits),
    Zoo du bord de mer (la mer a l'est, animaux marins) et Vallee perdue
    (falaises, dinosaures). Chaque carte a son scenario (note, visiteurs,
    especes, delai en annees) ; le mode libre donne tout l'argent et toute
    la recherche.

  Animaux
    42 especes : lion, tigre, elephant, girafe, zebre, rhinoceros,
    hippopotame, gorille, panda, ours polaire, manchot, flamant, crocodile,
    chameau, kangourou, loup, fourmilier, panthere nebuleuse, hyene ; dauphin,
    orque, otarie, cachalot, baleine a bosse, baleine franche, calmar geant,
    pieuvre, elephant de mer, requin, thon ; parasaurolophus, apatosaure,
    allosaure, spinosaure, iguanodon, plesiosaure, mammouth, triceratops,
    stegosaure, tyrannosaure ; licorne et monstre du lac. Chacune a un modele
    3D (corps, cou, tete, pattes articulees, queue, cornes, defenses,
    crinieres, nageoires...) avec motifs (rayures, taches, rosettes,
    plaques), son biome, ses besoins, son prix, sa solidite de cloture et
    une fiche (photo et fait reel) dans le catalogue.
    Comportements : marche, course, repos, sommeil la nuit, manger a la
    mangeoire, jouer, nager, sauter (dauphins, orques), souffler (baleines),
    maladie (teinte verdatre), naissances (bebe plus petit), vieillesse,
    evasions et capture par un gardien.

  Rendu 3D (logiciel, en entiers)
    Vue isometrique a 4 orientations et 3 zooms (cases de 16, 32 et 64
    points). Le terrain (textures, neige l'hiver, bords d'eau, bordures des
    allees, faces des falaises) est dessine une fois dans une image de fond
    (Bg) refaite quand la carte ou la vue change ; chaque image de jeu copie
    ce fond puis dessine, du fond vers l'avant, objets, clotures, animaux,
    visiteurs et personnel. Les animaux et les objets sont rendus par un
    petit moteur 3D (triangles, tampon de profondeur, ombrage, contour
    noir) en images-sprites mises en cache : 5 directions rendues, les 3
    autres par symetrie, plusieurs poses d'animation, 2 tailles. Le cache
    se remplit peu a peu a la minuterie (message "Dessin des animaux")
    pour ne pas bloquer le bureau. Les visiteurs et le personnel sont des
    personnages de dessin anime (grosse tete, vetements de couleurs
    variees, bulles de pensee : faim, soif, toilettes, fatigue, sale,
    content, emerveille, peur, colere). L'image entiere est copiee par
    GpiDrawBits.

  Fenetre
    Redimensionnable et agrandissable : l'image suit la zone cliente
    (jusqu'a 1280 x 1024) ; par defaut elle tient dans un ecran 640 x 480.
    A droite la palette des outils (categories, liste des articles, aide,
    mini-carte), en bas la barre d'etat (argent, date, visiteurs, note en
    etoiles, vitesse, rotation et zoom).

  Gestion
    Billets d'entree, ventes des kiosques (boissons, glaces, hot-dogs,
    souvenirs, ballons, restaurant), dons a la borne d'information,
    baignade avec les dauphins ; salaires, nourriture, entretien, recherche.
    Bilan financier mensuel et annuel, note du zoo (bonheur des animaux et
    des visiteurs, proprete, variete), trophees (GAMERS.DLL), nouvelles
    defilantes, calendrier (mois de 10 jours), hiver enneige.

  Personnel
    Gardiens (nourrissent, nettoient les enclos, rattrapent les animaux
    evades), employes d'entretien (ramassent les dechets des allees,
    reparent les clotures), guides et soigneurs des animaux marins. Ils passent par les portes des enclos.

  Mode visiteur (V) et mode gardien (G)
    On marche soi-meme dans le zoo (fleches ou ZQSD) ; Espace : acheter au
    kiosque voisin, voir la fiche de l'animal voisin (visiteur) ou nourrir
    l'enclos, ramasser les dechets (gardien). La vue suit le personnage.

  Tunnel sous-marin
    Le bassin des dauphins et des orques peut etre traverse par un tunnel
    vitre : les visiteurs y passent sous l'eau ; la fenetre "Vue du tunnel"
    montre les animaux qui nagent au-dessus.

  Demonstration (Partie -> Demonstration, demande 312)
    Le jeu se joue tout seul, comme un joueur : sur un terrain vierge a
    part, allees tracees case par case, puis pour chaque enclos le
    terrain et la cloture tires a la souris, plantes, rochers, abri,
    mangeoire, jouet, borne et kiosque poses un a un (fantome d'abord),
    arrivee des animaux en gros plan avec leur fiche, embauche du
    personnel, puis le zoo vit en temps accelere (visiteurs, argent,
    recherche) pendant que la camera se promene, tourne et zoome et que
    le panneau Informations montre un visiteur ou un animal. Apres 16
    enclos, vue d'ensemble et nouvelle demonstration. Le bandeau
    "DEMONSTRATION" (en bas de la vue) dit ce qui se fait ; le titre de
    la fenetre et la coche du menu aussi. Une touche, un clic, un bouton
    de la manette ou une commande du menu y met fin : la partie du
    joueur, mise de cote en memoire au debut (SavData, SavLive), reprend
    exactement ou elle en etait. Rien n'est ecrit dans ZOO.SAV ; aucun
    trophee ni aucun score n'est envoye a GAMERS.DLL pendant la
    demonstration. Sons du jeu comme en partie normale.

  Enregistrement
    ZOO.SAV, plusieurs emplacements (un en-tete de 512 octets avec la
    description de chaque emplacement, puis les donnees).

  Commandes
    Souris : outil de la palette (clic ou glisser), bouton droit : annuler
    l'outil ou faire glisser la vue ; fleches ou bords de l'ecran : faire
    defiler ; , et . : tourner ; + et - : zoom ; R : tourner l'objet a
    placer ; Suppr : demolir ; Echap : informations ; Espace : pause ;
    1, 2, 3 : vitesse ; F1 : regles ; F2 / F3 : enregistrer / charger ;
    A : acheter un animal ; F : bilan financier ; V / G : modes a pied.
    Manette (GAMEPAD.DLL) : stick, A action, B pause, LB/RB tourner, X/Y zoom.
    Partie -> Demonstration : le zoo se construit tout seul ; toute
    touche, un clic ou un bouton de la manette rend la main.

  Parametres
    /SEED:n   graine du hasard
    /MAP:n    carte de depart (0 a 3), /LIBRE : mode libre
    /AUTO     le zoo se construit tout seul (demonstration et essais)
    /NOSOUND  sans son
    /TEST     essais automatiques, resultats sur COM1 (dont le mode
              Demonstration : demarrage, construction, fin par une
              touche, un clic ou le menu, partie du joueur intacte)
    /BENCH    mesure de la vitesse sur COM1, sans fenetre (/BENCH:n : n
              images, 200 par defaut ; graine 12345 sauf /SEED:n) :
              simulation de 1500 pas du zoo construit par /AUTO, images
              3D des animaux, 12 dessins du sol, puis n images completes
              (vue, palette, barre d'etat) en tournant la vue et en
              changeant de zoom ; chaque etape donne son temps et une
              empreinte (somme des points de l'image, de la carte) qui
              doit rester la meme d'une version a l'autre

  Optimisations (demande 278)
    La directive $OPTIMIZATION REGVAR,PEEPHOLE : variables des boucles dans
    ESI, EDI et EBX. 53 petites routines appelees sans arret portent la
    directive Register (parametres dans EAX, EDX, ECX) : memoire (WrB,
    RdB, WrL...), MinI, MaxI, Clamp, ISin, ICos, ISqrt, Hash, Rnd, Pix,
    GetPix, RowA, TI, InMap, IsWater, GroundAt, CornerH, ScrX, ScrY,
    TexCol, SprW, SprH... Algorithmes, sans changer l'image : ISqrt lit
    une table de 64 Ko pour N < 65536 (disques, ellipses) ; Rect remplit
    une ligne par FillChar ; Text dessine rangee par rangee (ligne et
    decoupage vertical calcules une fois) ; DrawSprite ne parcourt que
    les lignes visibles et avance l'indice source par addition ; les
    tables de couleurs des sprites (LutReset, eau, malade, objets) sont
    copiees par Move ; la mini-carte est recopiee ligne par ligne ;
    FindPath separe X et Z par masque et decalage. Mesure (/BENCH, QEMU
    -icount shift=1, mediane de 3) : images completes 11,4 -> 5,6 s
    (vue 8,1 -> 3,5 s), total 27,8 -> 21,0 s, empreintes identiques ;
    les images 3D des animaux (calcul en reels) ne changent pas.
}

Program ZOO;

{$R-,S-,I-}
{ optimiseur d'OS2PC (demande 278) : variables des boucles dans les
  registres ESI, EDI, EBX, optimisations a lucarne ; les petites routines
  appelees sans arret portent la directive Register }
{$OPTIMIZATION REGVAR,PEEPHOLE}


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
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_PAUSE = $0D; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F9 = $28;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

  { fenetre : vue, palette d'outils a droite, barre d'etat en bas }
  CWant = 632; CHWant = 410;
  PalW = 168;                    { largeur de la palette d'outils }
  StatH = 24;                    { barre d'etat (dessinee par PM) }
  MaxVW = 1280; MaxVH = 1024;    { plus grande vue (image en memoire) }
  MinCW = 480; MinCH = 330;

  { la carte }
  MW = 128; MH = 128; MN = MW * MH;
  FP = 256;                      { une case = 256 unites (positions fixes) }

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
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  Seed, TestMode, AutoAll, SoundOn, Modal, MenuUp, MenuStale, WasActive, LastMs, AccMs : LongInt;
  { mode Demonstration (demande 312) : 1 pendant la demonstration ; DmMsg : ce
    que fait la demonstration (bandeau de la vue) }
  DemoOn : LongInt;
  DmMsg : String[60];
  SinT : Array[0..1023] Of LongInt;
  Pal : Array[0..255] Of LongInt;

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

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

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

{ hachage (decor stable, sans changer le hasard du jeu) }
Function Hash(X, Y, K : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  H := (X * 73856093) Xor (Y * 19349663) Xor (K * 83492791);
  H := (H Xor (H Shr 13)) * 1274126177;
  H := H Xor (H Shr 16);
  Hash := H And $7FFF;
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

{ sinus sur 1024 pas par tour, resultat sur 16384 (approximation de
  Bhaskara) }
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

Function ISin(A : LongInt) : LongInt; Register;
Begin
  ISin := SinT[A And 1023];
End;

Function ICos(A : LongInt) : LongInt; Register;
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
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';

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

{ memoire : grands blocs (DosAllocMem, au-dela de 16 Mo) }
Function BigAlloc(N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  BigAlloc := A;
End;

Function MemGet(N : LongInt) : Pointer;
Begin
  MemGet := Pointer(BigAlloc(N));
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
  GameName = 'Mon Zoo';

Var
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId, Reported : LongInt;
  PlayerNm : String;
  { GAMEPAD.DLL }
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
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
  If (PadOk <> 0) And (RumbleT > 0) And (FnRumble <> 0) Then Dummy := DllCall(FnRumble, PadIdx, 0, 0, 0);
  RumbleT := 0;
End;

Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Or (DemoOn <> 0) Or
     (FnRumble = 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

{ ==================================================================== }
{ Sons (MDM.DLL)                                                        }
{ ==================================================================== }

Const
  SndRate = 11025;
  SN_CLICK = 0; SN_BUILD = 1; SN_COIN = 2; SN_ERR = 3; SN_BIRTH = 4; SN_ALARM = 5; SN_ROAR = 6; SN_TRUMPET = 7;
  SN_SPLASH = 8; SN_DEMOL = 9; SN_FENCE = 10; SN_PLANT = 11; SN_BUY = 12; SN_AWARD = 13; SN_WHALE = 14;
  SN_START = 15; SN_EAT = 16; SN_CLEAN = 17; SN_DONE = 18; SN_DINO = 19;
  NSND = 20;

Var
  SndBuf : Array[0..89999] Of Byte;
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

Procedure SndStart(N : LongInt);
Begin
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
End;

{ ton (onde carree adoucie) de F1 a F2 Hz, ajoute a la suite du son N ;
  Tri <> 0 : onde triangulaire (plus douce) }
Procedure AddToneW(N, F1, F2, Ms, Vol, Tri : LongInt);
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
    If Tri <> 0 Then
    Begin
      If Ph < 32768 Then V := -Vol + (Ph * 2 * Vol) Div 32768 Else V := Vol - ((Ph - 32768) * 2 * Vol) Div 32768;
    End
    Else
    Begin
      If Ph < 32768 Then V := Vol Else V := -Vol;
      If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    End;
    SndBuf[NSndBuf + K] := 128 + V * Env Div 255;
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
  SndPrio := 0; AddTone(SN_CLICK, 1200, 1100, 25, 30);
  SndPrio := 2; AddNoise(SN_BUILD, 50, 70, 2); AddTone(SN_BUILD, 500, 300, 60, 40); AddNoise(SN_BUILD, 40, 50, 3);
  SndPrio := 3; AddTone(SN_COIN, 1568, 1568, 60, 50); AddTone(SN_COIN, 2093, 2093, 150, 50);
  SndPrio := 2; AddTone(SN_ERR, 180, 160, 140, 50);
  SndPrio := 5; AddTone(SN_BIRTH, 523, 523, 100, 50); AddTone(SN_BIRTH, 659, 659, 100, 50);
  AddTone(SN_BIRTH, 784, 784, 100, 50); AddTone(SN_BIRTH, 1047, 1047, 280, 55);
  SndPrio := 6; For K := 1 To 3 Do Begin AddTone(SN_ALARM, 880, 660, 160, 60); AddTone(SN_ALARM, 660, 880, 160, 60); End;
  SndPrio := 4; AddNoise(SN_ROAR, 80, 50, 6); AddNoise(SN_ROAR, 420, 95, 11); AddToneW(SN_ROAR, 120, 70, 300, 40, 1);
  SndPrio := 4; AddToneW(SN_TRUMPET, 400, 900, 120, 60, 0); AddToneW(SN_TRUMPET, 900, 700, 380, 55, 0);
  SndPrio := 2; AddNoise(SN_SPLASH, 160, 70, 2); AddTone(SN_SPLASH, 400, 200, 60, 25);
  SndPrio := 3; AddNoise(SN_DEMOL, 90, 80, 4); AddNoise(SN_DEMOL, 200, 60, 8);
  SndPrio := 2; AddTone(SN_FENCE, 900, 900, 30, 40); AddSilence(SN_FENCE, 30); AddTone(SN_FENCE, 700, 700, 40, 40);
  SndPrio := 1; AddNoise(SN_PLANT, 60, 40, 1); AddTone(SN_PLANT, 700, 1100, 50, 30);
  SndPrio := 3; AddTone(SN_BUY, 1047, 1047, 60, 45); AddTone(SN_BUY, 1319, 1319, 100, 45);
  SndPrio := 6; AddTone(SN_AWARD, 784, 784, 90, 50); AddTone(SN_AWARD, 988, 988, 90, 50);
  AddTone(SN_AWARD, 1175, 1175, 90, 50); AddTone(SN_AWARD, 1568, 1568, 320, 55);
  SndPrio := 3; AddToneW(SN_WHALE, 300, 520, 500, 55, 1); AddToneW(SN_WHALE, 520, 260, 600, 50, 1);
  SndPrio := 4; AddTone(SN_START, 392, 392, 90, 50); AddTone(SN_START, 523, 523, 90, 50);
  AddTone(SN_START, 659, 659, 90, 50); AddTone(SN_START, 784, 784, 200, 55);
  SndPrio := 1; AddNoise(SN_EAT, 40, 40, 2); AddSilence(SN_EAT, 40); AddNoise(SN_EAT, 40, 40, 2);
  SndPrio := 1; AddNoise(SN_CLEAN, 150, 35, 1);
  SndPrio := 3; AddTone(SN_DONE, 1319, 1319, 80, 45); AddTone(SN_DONE, 1760, 1760, 180, 45);
  SndPrio := 4; AddNoise(SN_DINO, 120, 60, 9); AddToneW(SN_DINO, 220, 90, 500, 60, 1); AddNoise(SN_DINO, 200, 70, 14);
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


{ en-tetes des images de PM (palette de 256 couleurs) }
Var
  BmiV, BmiP : Array[0..16 + 256 * 4 - 1] Of Byte;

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

{ ==================================================================== }
{ Palette : rampes de 8 teintes (ombre -> couleur -> reflet)            }
{ ==================================================================== }

Const
  NSH = 8;
  RAMP0 = 2;                     { 0 : transparent, 1 : ombre portee }
  R_BLACK = 0; R_GRAY = 1; R_WHITE = 2; R_CREAM = 3; R_TAWNY = 4; R_ORANGE = 5; R_BROWN = 6; R_REDBR = 7;
  R_OLIVE = 8; R_GRASS = 9; R_FOLI = 10; R_SAVAN = 11; R_SAND = 12; R_DIRT = 13; R_ROCK = 14; R_WATER = 15;
  R_SEA = 16; R_BLUEG = 17; R_PINK = 18; R_RED = 19; R_YELLOW = 20; R_BLUE = 21; R_PURPLE = 22; R_SKIN = 23;
  R_WOOD = 24; R_KHAKI = 25; R_GREEN = 26; R_CONC = 27;
  NRAMP = 28;
  { couleurs de l'interface (apres les rampes : 226 a 255) }
  C_BLACK = 226; C_WHITE = 227; C_GRAY = 228; C_DGRAY = 229; C_LGRAY = 230; C_TITLE = 231; C_TEXT = 232;
  C_RED = 233; C_GREEN = 234; C_GOLD = 235; C_OUT = 236; C_SEL = 237; C_SKY = 238; C_SKY2 = 239;
  C_BLUEL = 240; C_DIM = 241; C_PAPER = 242; C_ORANGE = 243; C_GREENDK = 244; C_MAPBG = 245; C_TITLE2 = 246;
  C_YELLOW = 247; C_CYAN = 248; C_FOAM = 249; C_DEEP = 250; C_INFO = 251; C_BUBBLE = 252; C_GOLD2 = 253;
  C_BROWNUI = 254; C_KEY = 255;
  { rampes : teinte sombre, couleur, teinte claire (RVB) }
  RampLo : Array[0..NRAMP - 1] Of LongInt = (
    $08080C, $26272C, $6E7486, $6A5A40, $4E3414, $5A2004, $1E120A, $3A140C,
    $1C2210, $1A4214, $0A2A0E, $5A4C1C, $826A44, $34200E, $302E2E, $0C3442,
    $081C42, $262E3C, $702438, $560808, $6C4C00, $0C1658, $2C0C3A, $784028,
    $3A200C, $423C1A, $083C12, $46464C);
  RampMid : Array[0..NRAMP - 1] Of LongInt = (
    $2A282C, $7C7A76, $D6D6D2, $E0D0A8, $C89A5A, $E06E1C, $64402A, $A04A30,
    $6A6E38, $58A034, $2E7A30, $C8B05A, $E0C890, $8A5C36, $86827A, $2C8098,
    $1E5496, $6E7E92, $EA7896, $D22A22, $F0C820, $3462D2, $8440AA, $F0B88C,
    $9A6638, $A0965A, $2EAA3E, $AAA8A0);
  RampHi : Array[0..NRAMP - 1] Of LongInt = (
    $86848E, $D2D0CA, $FFFFFA, $FFF8E8, $FAE2AE, $FFC488, $C08E62, $E8A882,
    $BEC27A, $B8E278, $86C872, $F6E8A8, $FFF6D6, $CCA680, $D8D4CC, $90D2E0,
    $80B8EA, $CAD4E4, $FFD8E2, $FF9A88, $FFFAAE, $A8C4FF, $D8B0F4, $FFEEDA,
    $E6BE84, $E6E0AA, $A6F0A0, $EEEEE8);
  UiRGB : Array[0..29] Of LongInt = (
    $000000, $FFFFFF, $CCCCCC, $808080, $E6E6E6, $00007C, $101010, $D01818, $1C9A2C, $F6C428,
    $16141C, $00007C, $9CD0F4, $5A9AD8, $A8C8F0, $8C8C8C, $FFFCE8, $F08A1C, $1E5A1E, $2A3A2A,
    $4060B0, $FFF060, $40D0E0, $E8F4FF, $0A2850, $3060C0, $FAFAFA, $B07C10, $8A5A2A, $FF00FF);

Var
  { tables de couleurs : ombre, eclairci, sous l'eau douce / salee, verre,
    selection, refus, et decalage de teinte dans une rampe }
  DarkT, LightT, WaterT, SeaT, DeepT, GlassT, SelT, BadT, GoodT, NightT : Array[0..255] Of Byte;
  ShadeT : Array[0..6, 0..255] Of Byte;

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

Function Col(R, S : LongInt) : LongInt; Register;
Begin
  Col := RAMP0 + R * NSH + S;
End;

{ couleur la plus proche de C dans la palette (rampes et interface) }
Function Nearest(C : LongInt) : LongInt; Register;
Var K, D, Bd, B, R, G, Bl, Dr, Dg, Db : LongInt;
Begin
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; Bl := C And 255;
  Bd := MaxLongInt; B := C_BLACK;
  For K := RAMP0 To 254 Do
  Begin
    Dr := ((Pal[K] Shr 16) And 255) - R; Dg := ((Pal[K] Shr 8) And 255) - G; Db := (Pal[K] And 255) - Bl;
    D := Dr * Dr * 3 + Dg * Dg * 4 + Db * Db * 2;
    If D < Bd Then
    Begin
      Bd := D; B := K;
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

Procedure InitPal;
Var K, R, S, C, J : LongInt;
Begin
  For K := 0 To 255 Do Pal[K] := 0;
  Pal[1] := $202020;
  For R := 0 To NRAMP - 1 Do
  Begin
    { 0..4 : de l'ombre a la couleur ; 5..7 : vers la teinte claire }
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
  { ombre portee : deux teintes de moins dans la rampe }
  For K := 0 To 255 Do
  Begin
    DarkT[K] := K; LightT[K] := K;
    For J := 0 To 6 Do ShadeT[J, K] := K;
  End;
  For K := RAMP0 To RAMP0 + NRAMP * NSH - 1 Do
  Begin
    S := (K - RAMP0) Mod NSH; C := K - S;
    DarkT[K] := C + MaxI(0, S - 2);
    LightT[K] := C + MinI(NSH - 1, S + 1);
    For J := 0 To 6 Do ShadeT[J, K] := C + Clamp(S + J - 3, 0, NSH - 1);
  End;
  For K := C_BLACK To 254 Do DarkT[K] := Nearest(Mix(Pal[K], 0, 40, 100));
  TintLut(WaterT, $1E6E7A, 45);
  TintLut(SeaT, $14467E, 50);
  TintLut(DeepT, $0C2C5C, 68);
  TintLut(GlassT, $B0E0F0, 30);
  TintLut(SelT, $FFF060, 40);
  TintLut(BadT, $FF2010, 50);
  TintLut(GoodT, $40FF60, 35);
  TintLut(NightT, $101840, 45);
End;

{ ==================================================================== }
{ Dessin 2D dans les images en memoire                                  }
{ ==================================================================== }

Var
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  TgtP : PBA;
  WClip : PBA;                    { fond de la vue : la partie immergee
                                    d'un nageur ne couvre que l'eau }
  TgtW, TgtH, TgtFlip, ClX1, ClY1, ClX2, ClY2 : LongInt;

{ cible : image, largeur, hauteur ; Flip : image de PM (lignes du bas
  vers le haut) }
Procedure Target(P : PBA; W, H, Flip : LongInt);
Begin
  WClip := Nil;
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

Function RowA(Y : LongInt) : LongInt; Register;
Begin
  If TgtFlip <> 0 Then RowA := (TgtH - 1 - Y) * TgtW Else RowA := Y * TgtW;
End;

Procedure Pix(X, Y, C : LongInt); Register;
Begin
  If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then
  Begin
    If TgtFlip <> 0 Then Y := TgtH - 1 - Y;
    TgtP^[Y * TgtW + X] := C;
  End;
End;

Function GetPix(X, Y : LongInt) : LongInt; Register;
Begin
  If (X >= 0) And (X < TgtW) And (Y >= 0) And (Y < TgtH) Then GetPix := TgtP^[RowA(Y) + X] Else GetPix := -1;
End;

{ pixel passe par une table de couleurs }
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
Var Y, B, X : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  { une ligne : FillChar (demande 278) }
  X := X2 - X1 + 1;
  For Y := Y1 To Y2 Do
  Begin
    B := RowA(Y);
    FillChar(TgtP^[B + X1], X, C);
  End;
End;

{ rectangle passe par une table (assombrir, teinter) }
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

Procedure LineT(X1, Y1, X2, Y2 : LongInt; Var L : Array Of Byte);
Var N, K : LongInt;
Begin
  N := MaxI(AbsI(X2 - X1), AbsI(Y2 - Y1));
  If N = 0 Then N := 1;
  For K := 0 To N Do PixT(X1 + (X2 - X1) * K Div N, Y1 + (Y2 - Y1) * K Div N, L);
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

{ ellipse pleine (demi-axes Rx, Ry) }
Procedure Oval(Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, W : LongInt;
Begin
  If Ry <= 0 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256) Div (Ry * 16);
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

{ triangle plein (sommets quelconques) }
Procedure Tri2(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Var Y, Xa, Xb, T : LongInt;
Begin
  If Y2 < Y1 Then Begin T := Y1; Y1 := Y2; Y2 := T; T := X1; X1 := X2; X2 := T; End;
  If Y3 < Y1 Then Begin T := Y1; Y1 := Y3; Y3 := T; T := X1; X1 := X3; X3 := T; End;
  If Y3 < Y2 Then Begin T := Y2; Y2 := Y3; Y3 := T; T := X2; X2 := X3; X3 := T; End;
  If Y3 = Y1 Then Exit;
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

{ texte (police 8 x 16 de VIOCALLS) ; la ligne et le decoupage vertical
  sont calcules une fois par rangee de la police (demande 278) }
Procedure Text(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Yr, Ra, X0, Px, G : LongInt;
Begin
  If FontH = 0 Then Exit;
  For R := 0 To FontH - 1 Do
  Begin
    Yr := Y + R;
    If (Yr < ClY1) Or (Yr > ClY2) Then Continue;
    Ra := RowA(Yr);
    X0 := X;
    For I := 1 To Length(S) Do
    Begin
      G := Ord(S[I]) * FontH + R;
      B := Font[G];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            Px := X0 + K;
            If (Px >= ClX1) And (Px <= ClX2) Then TgtP^[Ra + Px] := C;
          End;
      X0 := X0 + 8;
    End;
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

{ texte entoure (lisible sur la vue) }
Procedure TextOut(X, Y : LongInt; S : String; C, O : LongInt);
Begin
  Text(X - 1, Y, S, O); Text(X + 1, Y, S, O); Text(X, Y - 1, S, O); Text(X, Y + 1, S, O);
  Text(X, Y, S, C);
End;

{ petits chiffres 3 x 5 }
Const
  Dig35 : Array[0..14] Of LongInt = (
    $7B6F, $2C97, $73E7, $73CF, $5BC9, $79CF, $79EF, $7249, $7BEF, $7BCF, $0B80, $12A4, $01C0, $05D0, $7FFF);

Procedure Digit(X, Y, D, C : LongInt);
Var R, K, B : LongInt;
Begin
  B := Dig35[D];
  For R := 0 To 4 Do
    For K := 0 To 2 Do
      If (B And (1 Shl (14 - R * 3 - K))) <> 0 Then Pix(X + K, Y + R, C);
End;

Function DigOf(Ch : Char) : LongInt;
Begin
  Case Ch Of
    '0'..'9' : DigOf := Ord(Ch) - 48;
    'x' : DigOf := 10;
    '/' : DigOf := 11;
    '-' : DigOf := 12;
    '+' : DigOf := 13;
  Else
    DigOf := -1;
  End;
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
          D := DigOf(S[I]);
          If D >= 0 Then Digit(X + (I - 1) * 4 + Dx, Y + Dy, D, O);
        End;
  For I := 1 To Length(S) Do
  Begin
    D := DigOf(S[I]);
    If D >= 0 Then Digit(X + (I - 1) * 4, Y, D, C);
  End;
End;

Function Fit(S : String; N : LongInt) : String;
Begin
  If N < 1 Then N := 1;
  If Length(S) > N Then S := Copy(S, 1, MaxI(1, N - 1)) + '.';
  Fit := S;
End;

Procedure CText(Cx, Y : LongInt; S : String; C : LongInt);
Begin
  Text(Cx - Length(S) * 4, Y, S, C);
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
  Rect(X1, Y1, X2, Y2, C_GRAY);
  If Down Then
  Begin
    Rect(X1, Y1, X2, Y2, C_LGRAY);
    Bevel(X1, Y1, X2, Y2, C_DGRAY, C_WHITE);
    Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BLACK, C_LGRAY);
  End
  Else
  Begin
    Bevel(X1, Y1, X2, Y2, C_WHITE, C_BLACK);
    Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_LGRAY, C_DGRAY);
  End;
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

Function HapCol(V : LongInt) : LongInt; Register;
Begin
  If V >= 70 Then HapCol := C_GREEN Else If V >= 40 Then HapCol := C_GOLD Else HapCol := C_RED;
End;

{ ==================================================================== }
{ Atelier 3D : rendu des sprites (animaux, personnages, objets)         }
{ ==================================================================== }
{ Un modele est une liste de primitives (spheres, ellipsoides, boites,
  troncs de cone) placees dans le repere du modele (metres : x vers
  l'avant, y vers le haut, z vers la droite). Le rendu est orthographique,
  dans l'axe de la vue isometrique (azimut 45 degres, hauteur 30 degres) :
  1) chaque primitive est rasterisee par intersection exacte du rayon de
     chaque point avec la primitive (tampon de profondeur GZ, numero de
     primitive GI) ;
  2) ombrage differe : pour chaque point visible on retrouve le point du
     modele et la normale ; la fonction de motif de la primitive donne la
     rampe de couleur (rayures, taches, rosettes...) ; eclairage diffus,
     reflet speculaire, occlusion ambiante, grain du pelage ;
  3) contour (doux pour les animaux, noir pour les personnages), ombre
     portee au sol (projection verticale des primitives), recadrage et
     rangement dans la reserve de sprites. }

Const
  MaxPr = 900;
  PT_SPH = 0; PT_ELL = 1; PT_BOX = 2; PT_CYL = 3;
  GBW = 560; GBH = 440; GBN = GBW * GBH;
  ST_REAL = 0; ST_TOON = 1; ST_OBJ = 2;
  ZNONE = -2000000000;
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

Type
  TR3 = Array[0..2] Of Real;
  TR9 = Array[0..8] Of Real;

Var
  NPr : LongInt;
  PrT, PrPat : Array[0..MaxPr - 1] Of LongInt;
  PrC : Array[0..MaxPr - 1] Of TR3;     { centre (modele) }
  PrX : Array[0..MaxPr - 1] Of TR9;     { axes du repere local (modele) }
  PrR : Array[0..MaxPr - 1] Of TR3;     { demi-tailles ; cylindre : r0, r1, h }
  PrE : Array[0..MaxPr - 1] Of Real;    { cylindre : aplatissement (axe z) }
  { apres la transformation de la vue (points) }
  VC : Array[0..MaxPr - 1] Of TR3;
  VX : Array[0..MaxPr - 1] Of TR9;
  VR : Array[0..MaxPr - 1] Of TR3;
  BX1, BY1, BX2, BY2 : Array[0..MaxPr - 1] Of LongInt;
  { repere courant du constructeur (os) }
  FO : TR3;
  FM : TR9;
  FStO : Array[0..23] Of TR3;
  FStM : Array[0..23] Of TR9;
  FSp : LongInt;
  { tampons de rendu }
  GZ : PLA;
  GI : PWA;
  GC : PBA;
  GW, GH, GOx, GOy : LongInt;
  { vue : rotation (lignes : droite, bas, vers l'observateur), echelle }
  VRot : TR9;
  VSc : Real;
  { reserve de sprites }
  PoolP : PBA;
  PoolSz, PoolUsed, PoolFull : LongInt;
  { sortie de la fonction de motif }
  PatR, PatR2, PatMix, PatGl, PatFlat, PatHole : LongInt;
  PatSh : Real;
  { entree de la fonction de motif : point et normale du modele, point
    local de la primitive (ramene a l'unite) }
  GMx, GMy, GMz, GNx, GNy, GNz, GLx, GLy, GLz : Real;
  RStyle, RShadow, RFur, RNoAO : LongInt;
  LtX, LtY, LtZ, HtX, HtY, HtZ : Real;
  RendPix, RendCnt : LongInt;


Procedure InitRender;
Var N : LongInt; L : Real; A : Pointer;
Begin
  GZ := MemGet(GBN * 4);
  GI := MemGet(GBN * 2);
  GC := MemGet(GBN);
  N := 22000000;
  A := Nil;
  While (A = Nil) And (N >= 3000000) Do
  Begin
    A := MemGet(N);
    If A = Nil Then N := N - 4000000;
  End;
  PoolP := A; PoolSz := N; PoolUsed := 16; PoolFull := 0;
  If A = Nil Then PoolSz := 0;
  { lumiere : en haut a gauche, vers l'observateur }
  LtX := -0.48; LtY := -0.74; LtZ := 0.47;
  L := Sqrt(LtX * LtX + LtY * LtY + LtZ * LtZ);
  LtX := LtX / L; LtY := LtY / L; LtZ := LtZ / L;
  HtX := LtX; HtY := LtY; HtZ := LtZ + 1.0;
  L := Sqrt(HtX * HtX + HtY * HtY + HtZ * HtZ);
  HtX := HtX / L; HtY := HtY / L; HtZ := HtZ / L;
  RendPix := 0; RendCnt := 0;
End;

{ ---- repere courant (squelette) ---- }

Procedure FReset;
Begin
  FO[0] := 0.0; FO[1] := 0.0; FO[2] := 0.0;
  FM[0] := 1.0; FM[1] := 0.0; FM[2] := 0.0;
  FM[3] := 0.0; FM[4] := 1.0; FM[5] := 0.0;
  FM[6] := 0.0; FM[7] := 0.0; FM[8] := 1.0;
  FSp := 0;
End;

Procedure FPush;
Begin
  If FSp > 23 Then Exit;
  FStO[FSp] := FO; FStM[FSp] := FM;
  Inc(FSp);
End;

Procedure FPop;
Begin
  If FSp <= 0 Then Exit;
  Dec(FSp);
  FO := FStO[FSp]; FM := FStM[FSp];
End;

{ point du repere courant -> modele }
Procedure FPt(X, Y, Z : Real; Var P : TR3);
Begin
  P[0] := FO[0] + X * FM[0] + Y * FM[3] + Z * FM[6];
  P[1] := FO[1] + X * FM[1] + Y * FM[4] + Z * FM[7];
  P[2] := FO[2] + X * FM[2] + Y * FM[5] + Z * FM[8];
End;

{ deplacer l'origine (coordonnees du repere courant) }
Procedure FMove(X, Y, Z : Real);
Var P : TR3;
Begin
  FPt(X, Y, Z, P);
  FO := P;
End;

Function Rad(D : Real) : Real;
Begin
  Rad := D * 0.0174532925;
End;

{ lacet : l'axe x tourne vers z (degres) }
Procedure FYaw(D : Real);
Var C, S, T : Real; K : LongInt;
Begin
  C := Cos(Rad(D)); S := Sin(Rad(D));
  For K := 0 To 2 Do
  Begin
    T := FM[K] * C + FM[6 + K] * S;
    FM[6 + K] := -FM[K] * S + FM[6 + K] * C;
    FM[K] := T;
  End;
End;

{ tangage : l'axe x monte vers y (degres) }
Procedure FPitch(D : Real);
Var C, S, T : Real; K : LongInt;
Begin
  C := Cos(Rad(D)); S := Sin(Rad(D));
  For K := 0 To 2 Do
  Begin
    T := FM[K] * C + FM[3 + K] * S;
    FM[3 + K] := -FM[K] * S + FM[3 + K] * C;
    FM[K] := T;
  End;
End;

{ roulis : l'axe y tourne vers z (degres) }
Procedure FRoll(D : Real);
Var C, S, T : Real; K : LongInt;
Begin
  C := Cos(Rad(D)); S := Sin(Rad(D));
  For K := 0 To 2 Do
  Begin
    T := FM[3 + K] * C + FM[6 + K] * S;
    FM[6 + K] := -FM[3 + K] * S + FM[6 + K] * C;
    FM[3 + K] := T;
  End;
End;

{ ---- primitives (coordonnees du repere courant, metres) ---- }

Function NewPr(T, Pat : LongInt) : LongInt;
Begin
  If NPr >= MaxPr Then
  Begin
    NewPr := -1;
    Exit;
  End;
  PrT[NPr] := T; PrPat[NPr] := Pat; PrE[NPr] := 1.0;
  NewPr := NPr;
  Inc(NPr);
End;

Procedure SetAxesF(N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 8 Do PrX[N][K] := FM[K];
End;

Procedure Sph(X, Y, Z, R : Real; Pat : LongInt);
Var N : LongInt;
Begin
  If R <= 0.0005 Then Exit;
  N := NewPr(PT_SPH, Pat);
  If N < 0 Then Exit;
  FPt(X, Y, Z, PrC[N]); SetAxesF(N);
  PrR[N][0] := R; PrR[N][1] := R; PrR[N][2] := R;
End;

Procedure Ell(X, Y, Z, Rx, Ry, Rz : Real; Pat : LongInt);
Var N : LongInt;
Begin
  If (Rx <= 0.0005) Or (Ry <= 0.0005) Or (Rz <= 0.0005) Then Exit;
  N := NewPr(PT_ELL, Pat);
  If N < 0 Then Exit;
  FPt(X, Y, Z, PrC[N]); SetAxesF(N);
  PrR[N][0] := Rx; PrR[N][1] := Ry; PrR[N][2] := Rz;
End;

Procedure Box(X, Y, Z, Hx, Hy, Hz : Real; Pat : LongInt);
Var N : LongInt;
Begin
  If (Hx <= 0.0005) Or (Hy <= 0.0005) Or (Hz <= 0.0005) Then Exit;
  N := NewPr(PT_BOX, Pat);
  If N < 0 Then Exit;
  FPt(X, Y, Z, PrC[N]); SetAxesF(N);
  PrR[N][0] := Hx; PrR[N][1] := Hy; PrR[N][2] := Hz;
End;

{ tronc de cone le long de l'axe y du repere (r0 en bas, r1 en haut) }
Procedure Cyl(X, Y, Z, R0, R1, H : Real; Pat : LongInt);
Var N : LongInt;
Begin
  If (H <= 0.0005) Or ((R0 <= 0.0005) And (R1 <= 0.0005)) Then Exit;
  If R0 < 0.0005 Then R0 := 0.0005;
  If R1 < 0.0005 Then R1 := 0.0005;
  N := NewPr(PT_CYL, Pat);
  If N < 0 Then Exit;
  FPt(X, Y, Z, PrC[N]); SetAxesF(N);
  PrR[N][0] := R0; PrR[N][1] := R1; PrR[N][2] := H;
End;

{ axes d'une primitive orientee de A vers B (dans le modele) : l'axe
  principal U, puis deux axes perpendiculaires (le second au plus pres de
  l'axe y du repere courant) }
Procedure AxesAlong(N : LongInt; Ux, Uy, Uz : Real; Main : LongInt);
Var Vx, Vy, Vz, Wx, Wy, Wz, L, D : Real; A, B, C : LongInt;
Begin
  { V : y du repere, rendu perpendiculaire a U }
  Vx := FM[3]; Vy := FM[4]; Vz := FM[5];
  D := Vx * Ux + Vy * Uy + Vz * Uz;
  Vx := Vx - D * Ux; Vy := Vy - D * Uy; Vz := Vz - D * Uz;
  L := Sqrt(Vx * Vx + Vy * Vy + Vz * Vz);
  If L < 0.001 Then
  Begin
    Vx := FM[0]; Vy := FM[1]; Vz := FM[2];
    D := Vx * Ux + Vy * Uy + Vz * Uz;
    Vx := Vx - D * Ux; Vy := Vy - D * Uy; Vz := Vz - D * Uz;
    L := Sqrt(Vx * Vx + Vy * Vy + Vz * Vz);
    If L < 0.001 Then L := 1.0;
  End;
  Vx := Vx / L; Vy := Vy / L; Vz := Vz / L;
  Wx := Uy * Vz - Uz * Vy; Wy := Uz * Vx - Ux * Vz; Wz := Ux * Vy - Uy * Vx;
  { Main : numero de l'axe qui suit U (0 pour un ellipsoide, 1 pour un
    cylindre) }
  If Main = 0 Then
  Begin
    A := 0; B := 3; C := 6;
  End
  Else
  Begin
    A := 3; B := 6; C := 0;
  End;
  PrX[N][A] := Ux; PrX[N][A + 1] := Uy; PrX[N][A + 2] := Uz;
  PrX[N][B] := Vx; PrX[N][B + 1] := Vy; PrX[N][B + 2] := Vz;
  PrX[N][C] := Wx; PrX[N][C + 1] := Wy; PrX[N][C + 2] := Wz;
  If Main <> 0 Then
  Begin
    { cylindre : x = V, z = W }
    PrX[N][0] := Vx; PrX[N][1] := Vy; PrX[N][2] := Vz;
    PrX[N][6] := Wx; PrX[N][7] := Wy; PrX[N][8] := Wz;
  End;
End;

{ tronc de cone entre deux points (repere courant) }
Procedure Tube(X0, Y0, Z0, R0, X1, Y1, Z1, R1 : Real; Pat : LongInt);
Var N : LongInt; A, B : TR3; L, Ux, Uy, Uz : Real;
Begin
  FPt(X0, Y0, Z0, A); FPt(X1, Y1, Z1, B);
  Ux := B[0] - A[0]; Uy := B[1] - A[1]; Uz := B[2] - A[2];
  L := Sqrt(Ux * Ux + Uy * Uy + Uz * Uz);
  If L < 0.001 Then
  Begin
    Sph(X0, Y0, Z0, R0, Pat);
    Exit;
  End;
  If R0 < 0.0005 Then R0 := 0.0005;
  If R1 < 0.0005 Then R1 := 0.0005;
  N := NewPr(PT_CYL, Pat);
  If N < 0 Then Exit;
  PrC[N][0] := (A[0] + B[0]) * 0.5; PrC[N][1] := (A[1] + B[1]) * 0.5; PrC[N][2] := (A[2] + B[2]) * 0.5;
  AxesAlong(N, Ux / L, Uy / L, Uz / L, 1);
  PrR[N][0] := R0; PrR[N][1] := R1; PrR[N][2] := L * 0.5;
End;

{ membre arrondi : tronc de cone avec une sphere a chaque bout }
Procedure Limb(X0, Y0, Z0, R0, X1, Y1, Z1, R1 : Real; Pat : LongInt);
Begin
  Tube(X0, Y0, Z0, R0, X1, Y1, Z1, R1, Pat);
  Sph(X0, Y0, Z0, R0, Pat);
  Sph(X1, Y1, Z1, R1, Pat);
End;

{ ellipsoide etire de A a B (largeur Rw, hauteur Rh) }
Procedure Seg(X0, Y0, Z0, X1, Y1, Z1, Rw, Rh : Real; Pat : LongInt);
Var N : LongInt; A, B : TR3; L, Ux, Uy, Uz : Real;
Begin
  FPt(X0, Y0, Z0, A); FPt(X1, Y1, Z1, B);
  Ux := B[0] - A[0]; Uy := B[1] - A[1]; Uz := B[2] - A[2];
  L := Sqrt(Ux * Ux + Uy * Uy + Uz * Uz);
  If (L < 0.001) Or (Rw <= 0.0005) Or (Rh <= 0.0005) Then Exit;
  N := NewPr(PT_ELL, Pat);
  If N < 0 Then Exit;
  PrC[N][0] := (A[0] + B[0]) * 0.5; PrC[N][1] := (A[1] + B[1]) * 0.5; PrC[N][2] := (A[2] + B[2]) * 0.5;
  AxesAlong(N, Ux / L, Uy / L, Uz / L, 0);
  PrR[N][0] := L * 0.5; PrR[N][1] := Rh; PrR[N][2] := Rw;
End;

{ chaine de spheres le long d'une courbe de Bezier quadratique (queues,
  trompes, cous souples) : rayon de R0 a R1 }
Procedure Curve(X0, Y0, Z0, Xc, Yc, Zc, X1, Y1, Z1, R0, R1 : Real; N, Pat : LongInt);
Var K : LongInt; T, U, X, Y, Z, Px, Py, Pz, R, Rp : Real;
Begin
  If N < 2 Then N := 2;
  Px := X0; Py := Y0; Pz := Z0; Rp := R0;
  For K := 1 To N Do
  Begin
    T := K / N; U := 1.0 - T;
    X := U * U * X0 + 2.0 * U * T * Xc + T * T * X1;
    Y := U * U * Y0 + 2.0 * U * T * Yc + T * T * Y1;
    Z := U * U * Z0 + 2.0 * U * T * Zc + T * T * Z1;
    R := R0 + (R1 - R0) * T;
    Tube(Px, Py, Pz, Rp, X, Y, Z, R, Pat);
    If K < N Then Sph(X, Y, Z, R, Pat);
    Px := X; Py := Y; Pz := Z; Rp := R;
  End;
End;

{ ---- bruit et cellules (motifs) ---- }

Function Flr(X : Real) : LongInt;
Var I : LongInt;
Begin
  If (X > 1000000.0) Or (X < -1000000.0) Then
  Begin
    Flr := 0;
    Exit;
  End;
  I := Trunc(X);
  If (X < 0.0) And (I <> X) Then Dec(I);
  Flr := I;
End;

Function HashR(X, Y, Z, K : LongInt) : Real;
Begin
  HashR := Hash(X + K * 131, Y * 7 + 3, Z * 13 + K) / 32768.0;
End;

Function SmoothT(T : Real) : Real;
Begin
  SmoothT := T * T * (3.0 - 2.0 * T);
End;

{ bruit de valeur 3D lisse (0..1) }
Function Noise3(X, Y, Z : Real; K : LongInt) : Real;
Var Ix, Iy, Iz : LongInt; Fx, Fy, Fz, A, B, C, D, E, F : Real;
Begin
  Ix := Flr(X); Iy := Flr(Y); Iz := Flr(Z);
  Fx := SmoothT(X - Ix); Fy := SmoothT(Y - Iy); Fz := SmoothT(Z - Iz);
  A := HashR(Ix, Iy, Iz, K) + (HashR(Ix + 1, Iy, Iz, K) - HashR(Ix, Iy, Iz, K)) * Fx;
  B := HashR(Ix, Iy + 1, Iz, K) + (HashR(Ix + 1, Iy + 1, Iz, K) - HashR(Ix, Iy + 1, Iz, K)) * Fx;
  C := HashR(Ix, Iy, Iz + 1, K) + (HashR(Ix + 1, Iy, Iz + 1, K) - HashR(Ix, Iy, Iz + 1, K)) * Fx;
  D := HashR(Ix, Iy + 1, Iz + 1, K) + (HashR(Ix + 1, Iy + 1, Iz + 1, K) - HashR(Ix, Iy + 1, Iz + 1, K)) * Fx;
  E := A + (B - A) * Fy;
  F := C + (D - C) * Fy;
  Noise3 := E + (F - E) * Fz;
End;

{ bruit fractal (deux octaves) }
Function Fbm(X, Y, Z : Real; K : LongInt) : Real;
Begin
  Fbm := Noise3(X, Y, Z, K) * 0.65 + Noise3(X * 2.1, Y * 2.1, Z * 2.1, K + 7) * 0.35;
End;

Var
  CF1, CF2 : Real;
  CId : LongInt;

{ cellules de Voronoi 3D : distances au point le plus proche (CF1) et au
  second (CF2), numero de la cellule (CId) ; Jit : desordre (0..1) }
Procedure Cells(X, Y, Z, Jit : Real; K : LongInt);
Var Ix, Iy, Iz, I, J, L, Cx, Cy, Cz : LongInt; Px, Py, Pz, D : Real;
Begin
  Ix := Flr(X); Iy := Flr(Y); Iz := Flr(Z);
  CF1 := 9.0; CF2 := 9.0; CId := 0;
  For I := -1 To 1 Do
    For J := -1 To 1 Do
      For L := -1 To 1 Do
      Begin
        Cx := Ix + I; Cy := Iy + J; Cz := Iz + L;
        Px := Cx + 0.5 + (HashR(Cx, Cy, Cz, K) - 0.5) * Jit;
        Py := Cy + 0.5 + (HashR(Cx, Cy, Cz, K + 1) - 0.5) * Jit;
        Pz := Cz + 0.5 + (HashR(Cx, Cy, Cz, K + 2) - 0.5) * Jit;
        D := (Px - X) * (Px - X) + (Py - Y) * (Py - Y) + (Pz - Z) * (Pz - Z);
        If D < CF1 Then
        Begin
          CF2 := CF1; CF1 := D; CId := Hash(Cx, Cy, Cz);
        End
        Else If D < CF2 Then CF2 := D;
      End;
  CF1 := Sqrt(CF1); CF2 := Sqrt(CF2);
End;

Function Frac(X : Real) : Real;
Begin
  Frac := X - Flr(X);
End;

Function SmoothStep(A, B, X : Real) : Real;
Var T : Real;
Begin
  If B = A Then
  Begin
    If X < A Then SmoothStep := 0.0 Else SmoothStep := 1.0;
    Exit;
  End;
  T := (X - A) / (B - A);
  If T < 0.0 Then T := 0.0;
  If T > 1.0 Then T := 1.0;
  SmoothStep := T * T * (3.0 - 2.0 * T);
End;

Function AbsR(X : Real) : Real;
Begin
  If X < 0.0 Then AbsR := -X Else AbsR := X;
End;

Function MinR(A, B : Real) : Real;
Begin
  If A < B Then MinR := A Else MinR := B;
End;

Function MaxR(A, B : Real) : Real;
Begin
  If A > B Then MaxR := A Else MaxR := B;
End;

Function ClampR(X, A, B : Real) : Real;
Begin
  If X < A Then X := A;
  If X > B Then X := B;
  ClampR := X;
End;

{ melange (0..16) de la seconde rampe }
Procedure PMix(R2 : LongInt; F : Real);
Begin
  PatR2 := R2;
  PatMix := Trunc(ClampR(F, 0.0, 1.0) * 16.0);
End;

Procedure PSet(R : LongInt; Sh : Real);
Begin
  PatR := R; PatSh := Sh; PatMix := 0;
End;

Procedure Pattern(P : LongInt); Forward;

{ ---- la vue ---- }

{ vue d'un modele dont l'avant (x) fait l'angle H (degres) avec l'axe +X
  du monde (vers +Z positif) ; Sc : points par metre }
Procedure SetView(H, Sc : Real);
Const
  S2 = 0.70710678; C30 = 0.8660254; S30 = 0.5;
Var
  Ch, Sh : Real; Rw, Uw, Fw : TR3;
Begin
  Ch := Cos(Rad(H)); Sh := Sin(Rad(H));
  { droite, haut et vers l'observateur, dans le monde }
  Rw[0] := S2; Rw[1] := 0.0; Rw[2] := -S2;
  Uw[0] := -S30 * S2; Uw[1] := C30; Uw[2] := -S30 * S2;
  Fw[0] := C30 * S2; Fw[1] := S30; Fw[2] := C30 * S2;
  { axes du modele dans le monde : x = (ch, 0, sh), y = (0,1,0),
    z = (-sh, 0, ch) ; ligne de VRot = vecteur de vue exprime dans le
    modele }
  VRot[0] := Rw[0] * Ch + Rw[2] * Sh; VRot[1] := Rw[1]; VRot[2] := -Rw[0] * Sh + Rw[2] * Ch;
  VRot[3] := -(Uw[0] * Ch + Uw[2] * Sh); VRot[4] := -Uw[1]; VRot[5] := -(-Uw[0] * Sh + Uw[2] * Ch);
  VRot[6] := Fw[0] * Ch + Fw[2] * Sh; VRot[7] := Fw[1]; VRot[8] := -Fw[0] * Sh + Fw[2] * Ch;
  VSc := Sc;
End;

Procedure ToView3(X, Y, Z : Real; Var V : TR3);
Begin
  V[0] := (VRot[0] * X + VRot[1] * Y + VRot[2] * Z) * VSc;
  V[1] := (VRot[3] * X + VRot[4] * Y + VRot[5] * Z) * VSc;
  V[2] := (VRot[6] * X + VRot[7] * Y + VRot[8] * Z) * VSc;
End;

{ direction (sans echelle) }
Procedure DirView(X, Y, Z : Real; Var V : TR3);
Begin
  V[0] := VRot[0] * X + VRot[1] * Y + VRot[2] * Z;
  V[1] := VRot[3] * X + VRot[4] * Y + VRot[5] * Z;
  V[2] := VRot[6] * X + VRot[7] * Y + VRot[8] * Z;
End;

Procedure PrepPrims(Var MinX, MinY, MaxX, MaxY : LongInt);
Var N, K : LongInt; V : TR3; Ex, Ey, A, B, C : Real;
Begin
  MinX := 100000; MinY := 100000; MaxX := -100000; MaxY := -100000;
  For N := 0 To NPr - 1 Do
  Begin
    ToView3(PrC[N][0], PrC[N][1], PrC[N][2], VC[N]);
    For K := 0 To 2 Do
    Begin
      DirView(PrX[N][K * 3], PrX[N][K * 3 + 1], PrX[N][K * 3 + 2], V);
      VX[N][K * 3] := V[0]; VX[N][K * 3 + 1] := V[1]; VX[N][K * 3 + 2] := V[2];
      VR[N][K] := PrR[N][K] * VSc;
    End;
    Case PrT[N] Of
      PT_SPH :
        Begin
          Ex := VR[N][0]; Ey := VR[N][0];
        End;
      PT_ELL :
        Begin
          A := VR[N][0] * VX[N][0]; B := VR[N][1] * VX[N][3]; C := VR[N][2] * VX[N][6];
          Ex := Sqrt(A * A + B * B + C * C);
          A := VR[N][0] * VX[N][1]; B := VR[N][1] * VX[N][4]; C := VR[N][2] * VX[N][7];
          Ey := Sqrt(A * A + B * B + C * C);
        End;
      PT_BOX :
        Begin
          Ex := AbsR(VR[N][0] * VX[N][0]) + AbsR(VR[N][1] * VX[N][3]) + AbsR(VR[N][2] * VX[N][6]);
          Ey := AbsR(VR[N][0] * VX[N][1]) + AbsR(VR[N][1] * VX[N][4]) + AbsR(VR[N][2] * VX[N][7]);
        End;
    Else
      Begin
        A := MaxR(VR[N][0], VR[N][1]);
        Ex := AbsR(VR[N][2] * VX[N][3]) + A * (AbsR(VX[N][0]) + AbsR(VX[N][6]) * PrE[N]);
        Ey := AbsR(VR[N][2] * VX[N][4]) + A * (AbsR(VX[N][1]) + AbsR(VX[N][7]) * PrE[N]);
      End;
    End;
    BX1[N] := Flr(VC[N][0] - Ex) - 1; BX2[N] := Flr(VC[N][0] + Ex) + 1;
    BY1[N] := Flr(VC[N][1] - Ey) - 1; BY2[N] := Flr(VC[N][1] + Ey) + 1;
    If BX1[N] < MinX Then MinX := BX1[N];
    If BY1[N] < MinY Then MinY := BY1[N];
    If BX2[N] > MaxX Then MaxX := BX2[N];
    If BY2[N] > MaxY Then MaxY := BY2[N];
  End;
End;

{ ---- rasterisation ---- }

Procedure PutZ1(X, Y : LongInt; Z : Real; N : LongInt);
Var I, Zi : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= GW) Or (Y >= GH) Then Exit;
  If (Z > 30000.0) Or (Z < -30000.0) Then Exit;
  Zi := Trunc(Z * 64.0);
  I := Y * GW + X;
  If Zi > GZ^[I] Then
  Begin
    GZ^[I] := Zi; GI^[I] := N + 1;
  End;
End;

Procedure RastSph(N : LongInt);
Var X, Y, X1, X2, Y1, Y2 : LongInt; Dx, Dy, R2, D : Real;
Begin
  R2 := VR[N][0] * VR[N][0];
  Y1 := MaxI(0, BY1[N] + GOy); Y2 := MinI(GH - 1, BY2[N] + GOy);
  X1 := MaxI(0, BX1[N] + GOx); X2 := MinI(GW - 1, BX2[N] + GOx);
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y - GOy + 0.5 - VC[N][1];
    For X := X1 To X2 Do
    Begin
      Dx := X - GOx + 0.5 - VC[N][0];
      D := R2 - Dx * Dx - Dy * Dy;
      If D > 0.0 Then PutZ1(X, Y, VC[N][2] + Sqrt(D), N);
    End;
  End;
End;

Procedure RastEll(N : LongInt);
Var X, Y, X1, X2, Y1, Y2 : LongInt;
  Dx, Dy, O0, O1, O2, K0, K1, K2, Q0, Q1, Q2, A, B, C, D : Real;
Begin
  Q0 := 1.0 / (VR[N][0] * VR[N][0]); Q1 := 1.0 / (VR[N][1] * VR[N][1]); Q2 := 1.0 / (VR[N][2] * VR[N][2]);
  K0 := VX[N][2]; K1 := VX[N][5]; K2 := VX[N][8];
  A := K0 * K0 * Q0 + K1 * K1 * Q1 + K2 * K2 * Q2;
  If A < 0.0000001 Then Exit;
  Y1 := MaxI(0, BY1[N] + GOy); Y2 := MinI(GH - 1, BY2[N] + GOy);
  X1 := MaxI(0, BX1[N] + GOx); X2 := MinI(GW - 1, BX2[N] + GOx);
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y - GOy + 0.5 - VC[N][1];
    For X := X1 To X2 Do
    Begin
      Dx := X - GOx + 0.5 - VC[N][0];
      O0 := VX[N][0] * Dx + VX[N][1] * Dy;
      O1 := VX[N][3] * Dx + VX[N][4] * Dy;
      O2 := VX[N][6] * Dx + VX[N][7] * Dy;
      B := O0 * K0 * Q0 + O1 * K1 * Q1 + O2 * K2 * Q2;
      C := O0 * O0 * Q0 + O1 * O1 * Q1 + O2 * O2 * Q2 - 1.0;
      D := B * B - A * C;
      If D > 0.0 Then PutZ1(X, Y, VC[N][2] + (-B + Sqrt(D)) / A, N);
    End;
  End;
End;

{ intervalle de la dalle |O + t K| <= R ; faux si vide }
Function Slab(O, K, R : Real; Var T0, T1 : Real) : Boolean;
Var A, B : Real;
Begin
  Slab := True;
  If AbsR(K) < 0.000001 Then
  Begin
    If AbsR(O) > R Then Slab := False;
    Exit;
  End;
  A := (-R - O) / K; B := (R - O) / K;
  If A > B Then
  Begin
    T0 := MaxR(T0, B); T1 := MinR(T1, A);
  End
  Else
  Begin
    T0 := MaxR(T0, A); T1 := MinR(T1, B);
  End;
  If T0 > T1 Then Slab := False;
End;

Procedure RastBox(N : LongInt);
Var X, Y, X1, X2, Y1, Y2 : LongInt; Dx, Dy, T0, T1 : Real;
Begin
  Y1 := MaxI(0, BY1[N] + GOy); Y2 := MinI(GH - 1, BY2[N] + GOy);
  X1 := MaxI(0, BX1[N] + GOx); X2 := MinI(GW - 1, BX2[N] + GOx);
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y - GOy + 0.5 - VC[N][1];
    For X := X1 To X2 Do
    Begin
      Dx := X - GOx + 0.5 - VC[N][0];
      T0 := -100000.0; T1 := 100000.0;
      If Not Slab(VX[N][0] * Dx + VX[N][1] * Dy, VX[N][2], VR[N][0], T0, T1) Then Continue;
      If Not Slab(VX[N][3] * Dx + VX[N][4] * Dy, VX[N][5], VR[N][1], T0, T1) Then Continue;
      If Not Slab(VX[N][6] * Dx + VX[N][7] * Dy, VX[N][8], VR[N][2], T0, T1) Then Continue;
      PutZ1(X, Y, VC[N][2] + T1, N);
    End;
  End;
End;

Procedure RastCyl(N : LongInt);
Var X, Y, X1, X2, Y1, Y2 : LongInt;
  Dx, Dy, O0, O1, O2, K0, K1, K2, M, Q, E2, A, B, C, D, Ta, Tb, R1, R2, T, S : Real; Ok : Boolean;
Begin
  K0 := VX[N][2]; K1 := VX[N][5]; K2 := VX[N][8];
  M := (VR[N][1] - VR[N][0]) / (2.0 * VR[N][2]);
  Q := (VR[N][0] + VR[N][1]) * 0.5;
  E2 := PrE[N] * PrE[N];
  A := K0 * K0 + K2 * K2 / E2 - M * M * K1 * K1;
  Y1 := MaxI(0, BY1[N] + GOy); Y2 := MinI(GH - 1, BY2[N] + GOy);
  X1 := MaxI(0, BX1[N] + GOx); X2 := MinI(GW - 1, BX2[N] + GOx);
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y - GOy + 0.5 - VC[N][1];
    For X := X1 To X2 Do
    Begin
      Dx := X - GOx + 0.5 - VC[N][0];
      O0 := VX[N][0] * Dx + VX[N][1] * Dy;
      O1 := VX[N][3] * Dx + VX[N][4] * Dy;
      O2 := VX[N][6] * Dx + VX[N][7] * Dy;
      Ta := -100000.0; Tb := 100000.0;
      If Not Slab(O1, K1, VR[N][2], Ta, Tb) Then Continue;
      B := O0 * K0 + O2 * K2 / E2 - M * K1 * (M * O1 + Q);
      C := O0 * O0 + O2 * O2 / E2 - (M * O1 + Q) * (M * O1 + Q);
      Ok := False; T := 0.0;
      If AbsR(A) < 0.0000001 Then
      Begin
        { lineaire : 2 B t + C <= 0 }
        If AbsR(B) < 0.0000001 Then
        Begin
          If C <= 0.0 Then
          Begin
            Ok := True; T := Tb;
          End;
        End
        Else
        Begin
          S := -C / (2.0 * B);
          If B > 0.0 Then
          Begin
            { t <= S }
            If Ta <= S Then
            Begin
              Ok := True; T := MinR(Tb, S);
            End;
          End
          Else If Tb >= S Then
          Begin
            Ok := True; T := Tb;
          End;
        End;
      End
      Else
      Begin
        D := B * B - A * C;
        If D < 0.0 Then
        Begin
          If A < 0.0 Then
          Begin
            Ok := True; T := Tb;
          End;
        End
        Else
        Begin
          S := Sqrt(D);
          R1 := (-B - S) / A; R2 := (-B + S) / A;
          If R1 > R2 Then
          Begin
            S := R1; R1 := R2; R2 := S;
          End;
          If A > 0.0 Then
          Begin
            { dedans entre R1 et R2 }
            If (R2 >= Ta) And (R1 <= Tb) Then
            Begin
              Ok := True; T := MinR(Tb, R2);
            End;
          End
          Else
          Begin
            { dedans hors de [R1, R2] }
            If (Tb >= R2) Or (Tb <= R1) Then
            Begin
              Ok := True; T := Tb;
            End
            Else If R1 >= Ta Then
            Begin
              Ok := True; T := R1;
            End;
          End;
        End;
      End;
      If Ok Then PutZ1(X, Y, VC[N][2] + T, N);
    End;
  End;
End;

{ ---- ombrage differe ---- }

Var
  ShadeLvl : Array[0..GBN - 1] Of Byte;

{ normale (vue) et point local d'une primitive au point (Dx, Dy, T) }
Procedure SurfAt(N : LongInt; Dx, Dy, T : Real; Var Nx, Ny, Nz : Real);
Var L0, L1, L2, M, Q, R, A, B, C : Real;
Begin
  L0 := VX[N][0] * Dx + VX[N][1] * Dy + VX[N][2] * T;
  L1 := VX[N][3] * Dx + VX[N][4] * Dy + VX[N][5] * T;
  L2 := VX[N][6] * Dx + VX[N][7] * Dy + VX[N][8] * T;
  Case PrT[N] Of
    PT_SPH :
      Begin
        Nx := Dx; Ny := Dy; Nz := T;
        GLx := L0 / VR[N][0]; GLy := L1 / VR[N][0]; GLz := L2 / VR[N][0];
      End;
    PT_ELL :
      Begin
        A := L0 / (VR[N][0] * VR[N][0]); B := L1 / (VR[N][1] * VR[N][1]); C := L2 / (VR[N][2] * VR[N][2]);
        Nx := A * VX[N][0] + B * VX[N][3] + C * VX[N][6];
        Ny := A * VX[N][1] + B * VX[N][4] + C * VX[N][7];
        Nz := A * VX[N][2] + B * VX[N][5] + C * VX[N][8];
        GLx := L0 / VR[N][0]; GLy := L1 / VR[N][1]; GLz := L2 / VR[N][2];
      End;
    PT_BOX :
      Begin
        A := AbsR(L0) / VR[N][0]; B := AbsR(L1) / VR[N][1]; C := AbsR(L2) / VR[N][2];
        GLx := L0 / VR[N][0]; GLy := L1 / VR[N][1]; GLz := L2 / VR[N][2];
        If (A >= B) And (A >= C) Then
        Begin
          If L0 < 0.0 Then A := -1.0 Else A := 1.0;
          Nx := A * VX[N][0]; Ny := A * VX[N][1]; Nz := A * VX[N][2];
        End
        Else If B >= C Then
        Begin
          If L1 < 0.0 Then A := -1.0 Else A := 1.0;
          Nx := A * VX[N][3]; Ny := A * VX[N][4]; Nz := A * VX[N][5];
        End
        Else
        Begin
          If L2 < 0.0 Then A := -1.0 Else A := 1.0;
          Nx := A * VX[N][6]; Ny := A * VX[N][7]; Nz := A * VX[N][8];
        End;
      End;
  Else
    Begin
      M := (VR[N][1] - VR[N][0]) / (2.0 * VR[N][2]);
      Q := (VR[N][0] + VR[N][1]) * 0.5;
      R := M * L1 + Q;
      If R < 0.01 Then R := 0.01;
      GLx := L0 / R; GLy := L1 / VR[N][2]; GLz := L2 / (R * PrE[N]);
      If (AbsR(L1) >= VR[N][2] - 0.6) And (L0 * L0 + (L2 / PrE[N]) * (L2 / PrE[N]) < R * R * 0.9) Then
      Begin
        If L1 < 0.0 Then A := -1.0 Else A := 1.0;
        Nx := A * VX[N][3]; Ny := A * VX[N][4]; Nz := A * VX[N][5];
      End
      Else
      Begin
        A := L0; B := -M * R; C := L2 / (PrE[N] * PrE[N]);
        Nx := A * VX[N][0] + B * VX[N][3] + C * VX[N][6];
        Ny := A * VX[N][1] + B * VX[N][4] + C * VX[N][7];
        Nz := A * VX[N][2] + B * VX[N][5] + C * VX[N][8];
      End;
    End;
  End;
  A := Sqrt(Nx * Nx + Ny * Ny + Nz * Nz);
  If A < 0.000001 Then
  Begin
    Nx := 0.0; Ny := 0.0; Nz := 1.0;
  End
  Else
  Begin
    Nx := Nx / A; Ny := Ny / A; Nz := Nz / A;
  End;
End;

Procedure ShadeAll;
Var X, Y, I, N, Zi, Cnt, J, Dx2, Dy2, Sh, R : LongInt;
  Dx, Dy, Z, T, Nx, Ny, Nz, Df, Sp, V, Ao : Real;
Begin
  For Y := 0 To GH - 1 Do
    For X := 0 To GW - 1 Do
    Begin
      I := Y * GW + X;
      GC^[I] := 0;
      If GI^[I] = 0 Then Continue;
      N := GI^[I] - 1;
      Z := GZ^[I] / 64.0;
      Dx := X - GOx + 0.5 - VC[N][0]; Dy := Y - GOy + 0.5 - VC[N][1];
      T := Z - VC[N][2];
      SurfAt(N, Dx, Dy, T, Nx, Ny, Nz);
      { point et normale du modele (inverse de la rotation de la vue) }
      Dx := (X - GOx + 0.5) / VSc; Dy := (Y - GOy + 0.5) / VSc; T := Z / VSc;
      GMx := VRot[0] * Dx + VRot[3] * Dy + VRot[6] * T;
      GMy := VRot[1] * Dx + VRot[4] * Dy + VRot[7] * T;
      GMz := VRot[2] * Dx + VRot[5] * Dy + VRot[8] * T;
      GNx := VRot[0] * Nx + VRot[3] * Ny + VRot[6] * Nz;
      GNy := VRot[1] * Nx + VRot[4] * Ny + VRot[7] * Nz;
      GNz := VRot[2] * Nx + VRot[5] * Ny + VRot[8] * Nz;
      PatR := R_GRAY; PatR2 := R_GRAY; PatMix := 0; PatSh := 0.0; PatGl := 1; PatFlat := 0; PatHole := 0;
      Pattern(PrPat[N]);
      If PatHole <> 0 Then
      Begin
        If (PatHole = 1) Or (((X + Y) And 1) = 0) Then Continue;
      End;
      { eclairage }
      Df := Nx * LtX + Ny * LtY + Nz * LtZ;
      If Df < 0.0 Then Df := Df * 0.25;
      Sp := Nx * HtX + Ny * HtY + Nz * HtZ;
      If RStyle = ST_TOON Then
      Begin
        If Df > 0.55 Then V := 5.0 Else If Df > 0.1 Then V := 3.6 Else V := 2.2;
        V := V + PatSh;
      End
      Else
      Begin
        V := 1.6 + 4.6 * Df + PatSh;
        { grain du pelage }
        If RFur <> 0 Then V := V + (Hash(X, Y, NPr) And 255) / 255.0 * 0.9 - 0.45;
        { occlusion ambiante : voisins plus proches de l'observateur }
        If RNoAO = 0 Then
        Begin
          Cnt := 0;
          For J := 0 To 7 Do
          Begin
            Case J Of
              0 : Begin Dx2 := 3; Dy2 := 0; End;
              1 : Begin Dx2 := -3; Dy2 := 0; End;
              2 : Begin Dx2 := 0; Dy2 := 3; End;
              3 : Begin Dx2 := 0; Dy2 := -3; End;
              4 : Begin Dx2 := 2; Dy2 := 2; End;
              5 : Begin Dx2 := -2; Dy2 := 2; End;
              6 : Begin Dx2 := 2; Dy2 := -2; End;
            Else
              Begin Dx2 := -2; Dy2 := -2; End;
            End;
            If (X + Dx2 >= 0) And (X + Dx2 < GW) And (Y + Dy2 >= 0) And (Y + Dy2 < GH) Then
            Begin
              Zi := GZ^[(Y + Dy2) * GW + X + Dx2];
              If Zi > GZ^[I] + 160 Then Inc(Cnt);
            End;
          End;
          Ao := Cnt * 0.24;
          V := V - Ao;
        End;
      End;
      If PatFlat <> 0 Then V := 3.0 + PatSh;
      Sh := Trunc(ClampR(V + 0.5, 0.0, 6.0));
      If (PatGl > 0) And (Sp > 0.0) And (PatFlat = 0) Then
      Begin
        Sp := Sp * Sp; Sp := Sp * Sp; Sp := Sp * Sp; Sp := Sp * Sp;
        Sp := Sp * PatGl;
        If Sp > 0.55 Then Sh := 7 Else If (Sp > 0.28) And (Sh < 6) Then Inc(Sh);
      End;
      R := PatR;
      If (PatMix > 0) And (Bayer[(Y And 3) * 4 + (X And 3)] < PatMix) Then R := PatR2;
      If (R < 0) Or (R >= NRAMP) Then R := R_GRAY;
      GC^[I] := Col(R, Sh);
    End;
End;

{ contours : doux (teinte la plus sombre de la rampe voisine) ou noirs ;
  les personnages ont aussi des traits interieurs (saut de profondeur) }
Procedure Outlines;
Var X, Y, I, C, D, K : LongInt;
Begin
  For Y := 0 To GH - 1 Do
    For X := 0 To GW - 1 Do
    Begin
      I := Y * GW + X;
      If GC^[I] <> 0 Then
      Begin
        If RStyle = ST_TOON Then
        Begin
          { trait interieur : voisin bien plus loin et d'une autre piece }
          If (X + 1 < GW) And (GI^[I + 1] <> 0) And (GI^[I + 1] <> GI^[I]) And (GZ^[I] - GZ^[I + 1] > 64 * 5) Then
            GC^[I + 1] := C_OUT;
          If (Y + 1 < GH) And (GI^[I + GW] <> 0) And (GI^[I + GW] <> GI^[I]) And (GZ^[I] - GZ^[I + GW] > 64 * 5) Then
            GC^[I + GW] := C_OUT;
        End;
        Continue;
      End;
      If GI^[I] <> 0 Then Continue;
      C := 0;
      For K := 0 To 3 Do
      Begin
        Case K Of
          0 : If X > 0 Then D := I - 1 Else D := -1;
          1 : If X < GW - 1 Then D := I + 1 Else D := -1;
          2 : If Y > 0 Then D := I - GW Else D := -1;
        Else
          If Y < GH - 1 Then D := I + GW Else D := -1;
        End;
        If (D >= 0) And (GI^[D] <> 0) And (GC^[D] <> 0) And (GC^[D] <> 255) Then C := GC^[D];
      End;
      If C <> 0 Then
      Begin
        If RStyle = ST_TOON Then ShadeLvl[I] := 1
        Else If (C >= RAMP0) And (C < RAMP0 + NRAMP * NSH) Then ShadeLvl[I] := 2 + (C - RAMP0) Div NSH
        Else ShadeLvl[I] := 1;
      End
      Else ShadeLvl[I] := 0;
    End;
  For I := 0 To GW * GH - 1 Do
    If (GC^[I] = 0) And (ShadeLvl[I] <> 0) Then
    Begin
      If ShadeLvl[I] = 1 Then GC^[I] := C_OUT Else GC^[I] := Col(ShadeLvl[I] - 2, 0);
      ShadeLvl[I] := 0;
    End;
End;

{ ombre portee : projection verticale des primitives sur le sol (y = 0) }
Procedure GroundShadow;
Var X, Y, I, N, X1, Y1, X2, Y2 : LongInt;
  A, B, C, D, Det, Px, Pz, Dx, Dy, Ex, Ez, Rx, Rz, Gx, Gz, U, W : Real;
  Fx, Fz, Fr : Array[0..MaxPr - 1] Of Real;
  Fz2 : Array[0..MaxPr - 1] Of Real;
  NF : LongInt;
Begin
  { sol : (vx, vy) = VSc * (VRot0 x + VRot2 z, VRot3 x + VRot5 z) }
  A := VRot[0] * VSc; B := VRot[2] * VSc; C := VRot[3] * VSc; D := VRot[5] * VSc;
  Det := A * D - B * C;
  If AbsR(Det) < 0.00001 Then Exit;
  NF := 0;
  X1 := 100000; Y1 := 100000; X2 := -100000; Y2 := -100000;
  For N := 0 To NPr - 1 Do
  Begin
    If PrC[N][1] - PrR[N][1] > 1.8 Then Continue;
    Rx := Sqrt(Sqr(PrR[N][0] * PrX[N][0]) + Sqr(PrR[N][1] * PrX[N][3]) + Sqr(PrR[N][2] * PrX[N][6]));
    Rz := Sqrt(Sqr(PrR[N][0] * PrX[N][2]) + Sqr(PrR[N][1] * PrX[N][5]) + Sqr(PrR[N][2] * PrX[N][8]));
    If PrT[N] = PT_CYL Then
    Begin
      Rx := AbsR(PrR[N][2] * PrX[N][3]) + MaxR(PrR[N][0], PrR[N][1]);
      Rz := AbsR(PrR[N][2] * PrX[N][5]) + MaxR(PrR[N][0], PrR[N][1]);
    End;
    Fx[NF] := PrC[N][0]; Fz[NF] := PrC[N][2]; Fr[NF] := Rx * 1.08 + 0.02; Fz2[NF] := Rz * 1.08 + 0.02;
    Px := A * Fx[NF] + B * Fz[NF]; Pz := C * Fx[NF] + D * Fz[NF];
    U := (Fr[NF] + Fz2[NF]) * VSc;
    X1 := MinI(X1, Flr(Px - U)); X2 := MaxI(X2, Flr(Px + U) + 1);
    Y1 := MinI(Y1, Flr(Pz - U)); Y2 := MaxI(Y2, Flr(Pz + U) + 1);
    Inc(NF);
  End;
  If NF = 0 Then Exit;
  X1 := MaxI(0, X1 + GOx); X2 := MinI(GW - 1, X2 + GOx);
  Y1 := MaxI(0, Y1 + GOy); Y2 := MinI(GH - 1, Y2 + GOy);
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      I := Y * GW + X;
      If GC^[I] <> 0 Then Continue;
      Dx := X - GOx + 0.5; Dy := Y - GOy + 0.5;
      Gx := (D * Dx - B * Dy) / Det; Gz := (-C * Dx + A * Dy) / Det;
      For N := 0 To NF - 1 Do
      Begin
        Ex := (Gx - Fx[N]) / Fr[N]; Ez := (Gz - Fz[N]) / Fz2[N];
        If Ex * Ex + Ez * Ez < 1.0 Then
        Begin
          GC^[I] := 1;
          Break;
        End;
      End;
    End;
End;

{ ---- reserve de sprites ---- }
{ sprite : largeur, hauteur, point d'ancrage (x, y) sur 16 bits, puis les
  points (0 transparent, 1 ombre portee) }

Function SprW(S : LongInt) : LongInt; Register;
Begin
  SprW := PoolP^[S] + PoolP^[S + 1] * 256;
End;

Function SprH(S : LongInt) : LongInt; Register;
Begin
  SprH := PoolP^[S + 2] + PoolP^[S + 3] * 256;
End;

Function SprAX(S : LongInt) : LongInt; Register;
Begin
  SprAX := S16(PoolP^[S + 4] + PoolP^[S + 5] * 256);
End;

Function SprAY(S : LongInt) : LongInt; Register;
Begin
  SprAY := S16(PoolP^[S + 6] + PoolP^[S + 7] * 256);
End;

{ range l'image GC (recadree) dans la reserve ; -1 si plus de place }
Function StoreSprite : LongInt;
Var X, Y, X1, Y1, X2, Y2, W, H, S, I : LongInt;
Begin
  StoreSprite := -1;
  X1 := GW; Y1 := GH; X2 := -1; Y2 := -1;
  For Y := 0 To GH - 1 Do
    For X := 0 To GW - 1 Do
      If GC^[Y * GW + X] <> 0 Then
      Begin
        If X < X1 Then X1 := X;
        If X > X2 Then X2 := X;
        If Y < Y1 Then Y1 := Y;
        If Y > Y2 Then Y2 := Y;
      End;
  If X2 < 0 Then
  Begin
    X1 := GOx; X2 := GOx; Y1 := GOy; Y2 := GOy;
  End;
  W := X2 - X1 + 1; H := Y2 - Y1 + 1;
  If (PoolP = Nil) Or (PoolUsed + 8 + W * H > PoolSz) Then
  Begin
    PoolFull := 1;
    Exit;
  End;
  S := PoolUsed;
  PoolP^[S] := W And 255; PoolP^[S + 1] := W Shr 8;
  PoolP^[S + 2] := H And 255; PoolP^[S + 3] := H Shr 8;
  I := (GOx - X1) And $FFFF; PoolP^[S + 4] := I And 255; PoolP^[S + 5] := I Shr 8;
  I := (GOy - Y1) And $FFFF; PoolP^[S + 6] := I And 255; PoolP^[S + 7] := I Shr 8;
  I := S + 8;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      PoolP^[I] := GC^[Y * GW + X];
      Inc(I);
    End;
  PoolUsed := I;
  RendPix := RendPix + W * H;
  Inc(RendCnt);
  StoreSprite := S;
End;

{ rendu de la liste de primitives : angle H (degres), Sc points par metre }
Function RenderPrims(H, Sc : Real) : LongInt;
Var MinX, MinY, MaxX, MaxY, N, K : LongInt;
Begin
  RenderPrims := -1;
  If (GZ = Nil) Or (PoolP = Nil) Then Exit;
  SetView(H, Sc);
  PrepPrims(MinX, MinY, MaxX, MaxY);
  If NPr = 0 Then
  Begin
    MinX := 0; MinY := 0; MaxX := 1; MaxY := 1;
  End;
  { marge : contour et ombre au sol }
  GW := MaxX - MinX + 1 + 8;
  GH := MaxY - MinY + 1 + 8;
  If RShadow <> 0 Then
  Begin
    GW := GW + 16; GH := GH + 10;
  End;
  If GW > GBW Then GW := GBW;
  If GH > GBH Then GH := GBH;
  GOx := -MinX + 4; GOy := -MinY + 4;
  If RShadow <> 0 Then GOx := GOx + 8;
  If GW < 4 Then GW := 4;
  If GH < 4 Then GH := 4;
  For K := 0 To GW * GH - 1 Do
  Begin
    GZ^[K] := ZNONE; GI^[K] := 0; GC^[K] := 0; ShadeLvl[K] := 0;
  End;
  For N := 0 To NPr - 1 Do
    Case PrT[N] Of
      PT_SPH : RastSph(N);
      PT_ELL : RastEll(N);
      PT_BOX : RastBox(N);
    Else
      RastCyl(N);
    End;
  ShadeAll;
  Outlines;
  If RShadow <> 0 Then GroundShadow;
  RenderPrims := StoreSprite;
End;

{ ---- dessin des sprites dans une image (cible courante) ---- }

Var
  IdT : Array[0..255] Of Byte;
  SprLut, SprLut2 : Array[0..255] Of Byte;

{ sprite S, ancre en (X, Y) ; Flip : miroir ; Dv : 1, 2 ou 4 (reduction) ;
  Wl : les points sous la ligne Wl passent par SprLut2 (sous l'eau), les
  autres par SprLut ; NoSh : sans ombre portee }
Procedure DrawSprite(S, X, Y, Flip, Dv, Wl, NoSh : LongInt);
Var W, H, Ax, Ay, Dw, Dh, I, J, Sx, Sy, Px, Py, B, C, C2, Rb, Xa, Xb, Ya, Yb, Dx : LongInt;
Begin
  If (S < 0) Or (PoolP = Nil) Then Exit;
  W := SprW(S); H := SprH(S); Ax := SprAX(S); Ay := SprAY(S);
  If Dv < 1 Then Dv := 1;
  Dw := W Div Dv; Dh := H Div Dv;
  If (Dw <= 0) Or (Dh <= 0) Then Exit;
  Py := Y - Ay Div Dv;
  If Flip <> 0 Then Px := X - (W - 1 - Ax) Div Dv Else Px := X - Ax Div Dv;
  If (Px > ClX2) Or (Py > ClY2) Or (Px + Dw - 1 < ClX1) Or (Py + Dh - 1 < ClY1) Then Exit;
  Xa := MaxI(0, ClX1 - Px); Xb := MinI(Dw - 1, ClX2 - Px);
  B := S + 8;
  { demande 278 : lignes visibles seulement, adresse de la ligne source
    calculee une fois par ligne, pas horizontal sans multiplication }
  Ya := MaxI(0, ClY1 - Py); Yb := MinI(Dh - 1, ClY2 - Py);
  If Flip <> 0 Then Dx := -Dv Else Dx := Dv;
  For J := Ya To Yb Do
  Begin
    Sy := Py + J;
    Rb := RowA(Sy) + Px;
    If Flip <> 0 Then Sx := B + J * Dv * W + (Dw - 1 - Xa) * Dv Else Sx := B + J * Dv * W + Xa * Dv;
    Sx := Sx - Dx;
    For I := Xa To Xb Do
    Begin
      Sx := Sx + Dx;
      C := PoolP^[Sx];
      If C = 0 Then Continue;
      If C = 1 Then
      Begin
        If NoSh = 0 Then TgtP^[Rb + I] := DarkT[TgtP^[Rb + I]];
      End
      Else If Sy >= Wl Then
      Begin
        If WClip <> Nil Then
        Begin
          C2 := WClip^[Rb + I];
          If (C2 < RAMP0 + R_ROCK * NSH) Or (C2 >= RAMP0 + (R_SEA + 1) * NSH) Then Continue;
        End;
        TgtP^[Rb + I] := SprLut2[C];
      End
      Else TgtP^[Rb + I] := SprLut[C];
    End;
  End;
End;

{ tables identite : copiees par Move (demande 278 ; appele deux fois par
  objet ou animal dessine) }
Var
  IdLut : Array[0..255] Of Byte;
  IdLutOk : LongInt;

Procedure LutReset;
Var K : LongInt;
Begin
  If IdLutOk = 0 Then
  Begin
    For K := 0 To 255 Do IdLut[K] := K;
    IdLutOk := 1;
  End;
  Move(IdLut, SprLut, 256);
  Move(IdLut, SprLut2, 256);
End;

{ sprite reduit pour tenir dans une case Bw x Bh (vignettes, fiches) }
Procedure DrawSpriteFit(S, X, Y, Bw, Bh, Flip : LongInt);
Var W, H, I, J, Sx, Sy, C, Num, Den, Ox, Oy : LongInt;
Begin
  If (S < 0) Or (PoolP = Nil) Then Exit;
  W := SprW(S); H := SprH(S);
  { echelle Num / Den <= 1 }
  Num := 1; Den := 1;
  If W * Bh > H * Bw Then
  Begin
    If W > Bw Then
    Begin
      Num := Bw; Den := W;
    End;
  End
  Else If H > Bh Then
  Begin
    Num := Bh; Den := H;
  End;
  Ox := X + (Bw - W * Num Div Den) Div 2; Oy := Y + (Bh - H * Num Div Den) Div 2;
  For J := 0 To H * Num Div Den - 1 Do
    For I := 0 To W * Num Div Den - 1 Do
    Begin
      Sx := I * Den Div Num; Sy := J * Den Div Num;
      If Flip <> 0 Then Sx := W - 1 - Sx;
      C := PoolP^[S + 8 + Sy * W + Sx];
      If C > 1 Then Pix(Ox + I, Oy + J, C)
      Else If C = 1 Then PixT(Ox + I, Oy + J, DarkT);
    End;
End;

{ ==================================================================== }
{ Motifs des pelages, peaux, plumes et matieres                         }
{ ==================================================================== }
{ Chaque primitive porte un numero de motif. La fonction Pattern recoit
  le point du modele (GMx, GMy, GMz, en metres), la normale du modele
  (GNx, GNy, GNz) et le point local de la primitive (GLx, GLy, GLz) ; elle
  choisit la rampe (PatR), une seconde rampe tramee (PatR2, PatMix), un
  decalage de teinte (PatSh), la brillance (PatGl). }

Const
  { matieres simples }
  P_BLACK = 0; P_GRAY = 1; P_WHITE = 2; P_CREAM = 3; P_TAWNY = 4; P_ORANGE = 5; P_BROWN = 6; P_REDBR = 7;
  P_OLIVE = 8; P_GRASS = 9; P_FOLI = 10; P_SAVAN = 11; P_SAND = 12; P_DIRT = 13; P_ROCK = 14; P_WATER = 15;
  P_SEA = 16; P_BLUEG = 17; P_PINK = 18; P_RED = 19; P_YELLOW = 20; P_BLUE = 21; P_PURPLE = 22; P_SKIN = 23;
  P_WOOD = 24; P_KHAKI = 25; P_GREEN = 26; P_CONC = 27;
  { details }
  P_EYE = 30; P_NOSE = 31; P_HOOF = 32; P_HORN = 33; P_IVORY = 34; P_CLAW = 35; P_TONGUE = 36; P_EYEAMB = 37;
  P_GLASS = 38; P_METAL = 39; P_GOLD = 40; P_DKGRAY = 41; P_DKBROWN = 42; P_LEAF = 43; P_BARK = 44;
  P_THATCH = 45; P_ROOF = 46; P_STONE = 47; P_ASPH = 48; P_GRAYBR = 49;
  { pelages }
  P_TIGER = 50; P_TIGERLEG = 51; P_TIGERHEAD = 52; P_TIGERTAIL = 53; P_TIGERFACE = 54;
  P_LION = 55; P_LIONMANE = 56; P_LIONFACE = 57;
  P_ZEBRA = 58; P_ZEBRALEG = 59; P_ZEBRANECK = 60; P_ZEBRAHEAD = 61; P_ZEBRAMANE = 62;
  P_GIRAFFE = 63; P_GIRLEG = 64; P_GIRHEAD = 65;
  P_ELEPH = 66; P_RHINO = 67; P_HIPPO = 68;
  P_GORILLA = 69; P_GORSILVER = 70; P_GORFACE = 71;
  P_PANDA = 72; P_PANDAHEAD = 73;
  P_POLAR = 74; P_PENGBODY = 75; P_PENGHEAD = 76; P_FLAMINGO = 77; P_CROC = 78; P_CROCBELLY = 79;
  P_CAMEL = 80; P_KANGA = 81; P_WOLF = 82; P_WOLFHEAD = 83; P_WOLFTAIL = 84;
  P_ANTEATER = 85; P_ANTLEG = 86; P_ANTTAIL = 87; P_ANTHEAD = 88;
  P_CLOUDED = 89; P_CLOUDLEG = 90; P_CLOUDTAIL = 91; P_CLOUDHEAD = 92;
  P_HYENA = 93; P_HYENALEG = 94; P_HYENAHEAD = 95;
  P_DOLPHIN = 96; P_ORCA = 97; P_ORCAFIN = 98; P_SEALION = 99; P_SPERM = 100; P_HUMP = 101; P_HUMPFIN = 102;
  P_BOWHEAD = 103; P_SQUID = 104; P_OCTO = 105; P_OCTOARM = 106; P_ESEAL = 107; P_TSHARK = 108; P_TUNA = 109;
  P_TUNAFIN = 110; P_PARA = 111; P_PARACREST = 112; P_APATO = 113; P_ALLO = 114; P_SPINO = 115; P_SPINOSAIL = 116;
  P_IGUANO = 117; P_PLESIO = 118; P_MAMMOTH = 119; P_TRIC = 120; P_TRICFRILL = 121; P_STEGO = 122; P_STEGOPLATE = 123;
  P_TREX = 124; P_UNICORN = 125; P_UNIMANE = 126; P_UNIHORN = 127; P_NESSIE = 128; P_BEAK = 129; P_SHARKBELLY = 130;
  P_CAMELHUMP = 131; P_RHINOHEAD = 132; P_ELEPHEAR = 133; P_HUMPHEAD = 134; P_SPERMHEAD = 135;
  { personnages (rampes remplacees au dessin pour les visiteurs) }
  P_TSKIN = 140; P_TSHIRT = 141; P_TPANTS = 142; P_THAIR = 143; P_TSHOE = 144; P_TEYE = 145; P_TWHITE = 146;
  P_TKHAKI = 147; P_TBLUE = 148; P_TMOUTH = 149; P_TCHEEK = 150; P_TWET = 151; P_TBRIGHT = 152; P_TYELLOW = 153;
  P_TRED = 154; P_TGREEN = 155; P_TDARK = 156; P_TMETAL = 157; P_TBROWN = 158;
  { objets }
  P_GRASSOBJ = 160; P_WATEROBJ = 161; P_PATHOBJ = 162; P_FENCEWIRE = 163; P_ICE = 164; P_SNOWCAP = 165;
  P_BAMBOO = 166; P_FERN = 167; P_PALMLEAF = 168; P_CACTUS = 169; P_FLOWER = 170; P_BIRCH = 171; P_CONIFER = 172;
  P_STRIPEAWN = 173; P_CANVAS = 174; P_SIGN = 175; P_LAMPGLOW = 176; P_TOY = 177; P_BRICK = 178;


{ angle du vecteur (X, Z) en tours (0..1) }
Function Angle2(X, Z : Real) : Real;
Var A : Real;
Begin
  If AbsR(X) < 0.000000001 Then
  Begin
    If Z >= 0.0 Then A := 1.5707963 Else A := -1.5707963;
  End
  Else
  Begin
    If AbsR(Z / X) > 1000000.0 Then
    Begin
      If Z >= 0.0 Then A := 1.5707963 Else A := -1.5707963;
    End
    Else A := ArcTan(Z / X);
    If X < 0.0 Then A := A + 3.1415927;
  End;
  Angle2 := Frac(A / 6.2831853);
End;

{ ventre : la normale regarde vers le bas }
Function Belly(Lo, Hi : Real) : Real;
Begin
  Belly := SmoothStep(-Lo, -Hi, GNy);
End;

{ deux rampes melangees selon F (0..1) : la seconde est tramee }
Procedure PBlend(R1, R2 : LongInt; F, Sh : Real);
Begin
  If F >= 0.94 Then PSet(R2, Sh)
  Else
  Begin
    PSet(R1, Sh);
    If F > 0.06 Then PMix(R2, F);
  End;
End;

Procedure PatternFur(P : LongInt);
Var V, W, F, N, B, D, E : Real; K : LongInt;
Begin
  Case P Of
    { ---------------- tigre de Siberie ---------------- }
    P_TIGER :
      Begin
        B := Belly(0.05, 0.5);
        N := Fbm(GMx * 2.4, GMy * 2.4, GMz * 2.4, 1);
        PBlend(R_ORANGE, R_WHITE, B * 1.3 - 0.2, -0.2 + (GMy - 0.7) * 0.8);
        V := GMx * 5.0 + N * 1.7 + AbsR(GMz) * 1.4 + GMy * 0.6;
        F := Frac(V);
        W := 0.13 + 0.10 * Noise3(GMx * 5.0, GMy * 3.0, GMz * 3.0, 2);
        W := W * ClampR(1.15 - B * 1.4, 0.0, 1.0);
        If F < W Then
        Begin
          { rayure double : un trou clair au milieu des larges rayures }
          If (W > 0.17) And (F > W * 0.42) And (F < W * 0.58) And (Noise3(GMx * 7.0, GMy * 7.0, 1.0, 4) > 0.55) Then
          Else PSet(R_BLACK, 0.4);
        End;
      End;
    P_TIGERLEG :
      Begin
        B := Belly(0.1, 0.5);
        PBlend(R_ORANGE, R_WHITE, B + SmoothStep(0.35, 0.12, GMy) * 0.5, 0.1);
        If GNz * GMz < -0.002 Then PBlend(R_ORANGE, R_WHITE, 0.7, 0.0);
        V := GMy * 8.0 + Fbm(GMx * 4.0, GMy * 4.0, GMz * 4.0, 3) * 1.4 + GMx * 1.5;
        If (Frac(V) < 0.15) And (GMy > 0.14) And (GNz * GMz >= -0.002) Then PSet(R_BLACK, 0.4);
      End;
    P_TIGERTAIL :
      Begin
        V := -GMx * 7.0 + Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 5) * 0.8;
        PSet(R_ORANGE, 0.0);
        If GNy < -0.4 Then PMix(R_WHITE, 0.5);
        If (Frac(V) < 0.32) Or (GMy < 0.28) Then PSet(R_BLACK, 0.4);
      End;
    P_TIGERHEAD :
      Begin
        PSet(R_ORANGE, 0.1);
        { taches blanches au-dessus des yeux }
        If (GLx > 0.55) And (GLy > -0.05) And (GLy < 0.45) And (AbsR(GLz) > 0.22) And (AbsR(GLz) < 0.62) Then
          PSet(R_WHITE, -0.2);
        { rayures du front et des joues }
        V := AbsR(GMz) * 22.0 + Noise3(GMx * 9.0, GMy * 9.0, GMz * 9.0, 6) * 1.5;
        If (GLy > 0.25) And (Frac(V) < 0.22) And (GLx < 0.75) Then PSet(R_BLACK, 0.4);
        V := GMy * 30.0 + GMx * 8.0;
        If (AbsR(GLz) > 0.7) And (Frac(V) < 0.2) Then PSet(R_BLACK, 0.4);
        If GLy < -0.55 Then PSet(R_WHITE, -0.3);
      End;
    P_TIGERFACE :
      Begin
        PSet(R_WHITE, -0.3);
        V := GMy * 26.0 + GMx * 9.0 + Noise3(GMx * 12.0, GMy * 12.0, GMz * 12.0, 7);
        If (AbsR(GLz) > 0.45) And (Frac(V) < 0.18) And (GLx < 0.5) Then PSet(R_BLACK, 0.4);
        If (GLy > 0.4) And (GLx < 0.6) Then PBlend(R_WHITE, R_ORANGE, 0.6, 0.0);
      End;
    { ---------------- lion ---------------- }
    P_LION :
      Begin
        B := Belly(0.1, 0.6);
        N := Fbm(GMx * 3.0, GMy * 3.0, GMz * 3.0, 8);
        PBlend(R_TAWNY, R_CREAM, B * 0.9, -0.2 + (N - 0.5) * 1.0 + (GMy - 0.8) * 0.6);
      End;
    P_LIONMANE :
      Begin
        N := Fbm(GMx * 9.0, GMy * 3.5, GMz * 9.0, 9);
        V := ClampR((0.95 - GMx) * 1.4 + (0.9 - GMy) * 0.6, 0.0, 1.0);
        PBlend(R_TAWNY, R_BROWN, V * 0.8 + (N - 0.5) * 0.8, -0.3 + (N - 0.5) * 2.2);
        If V > 0.85 Then PMix(R_BLACK, (V - 0.85) * 3.0);
      End;
    P_LIONFACE :
      Begin
        PSet(R_TAWNY, 0.4);
        If (GLx > 0.4) And (GLy < 0.1) Then PBlend(R_TAWNY, R_CREAM, 0.7, 0.3);
        If GLy < -0.5 Then PSet(R_CREAM, 0.2);
      End;
    { ---------------- zebre ---------------- }
    P_ZEBRA :
      Begin
        N := Noise3(GMx * 4.0, GMy * 4.0, GMz * 4.0, 10) * 0.5;
        If GMx < -0.3 Then V := ((GMy - 0.9) * 1.1 - (GMx + 0.3) * 0.8) * 6.5 + N + GMx * 6.0 * 0.0 - 2.0
        Else V := GMx * 6.5 + N + AbsR(GMz) * 1.2;
        If Frac(V) < 0.46 Then PSet(R_BLACK, 0.2) Else PSet(R_WHITE, -0.6);
        If GNy < -0.7 Then PSet(R_WHITE, -0.8);
      End;
    P_ZEBRALEG :
      Begin
        V := GMy * 13.0 + Noise3(GMx * 4.0, GMy * 4.0, GMz * 4.0, 11) * 0.4;
        If (Frac(V) < 0.45) Or (GMy < 0.07) Then PSet(R_BLACK, 0.2) Else PSet(R_WHITE, -0.6);
      End;
    P_ZEBRANECK, P_ZEBRAMANE :
      Begin
        V := (GMx * 0.62 + GMy * 0.78) * 13.0 + Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 12) * 0.4;
        If Frac(V) < 0.45 Then PSet(R_BLACK, 0.2) Else PSet(R_WHITE, -0.6);
        If (P = P_ZEBRAMANE) And (GLy > 0.6) Then PSet(R_BLACK, 0.3);
      End;
    P_ZEBRAHEAD :
      Begin
        V := (GMx * 0.85 - GMy * 0.5) * 22.0 + AbsR(GMz) * 6.0;
        If Frac(V) < 0.42 Then PSet(R_BLACK, 0.2) Else PSet(R_WHITE, -0.6);
        If GLx > 0.62 Then PSet(R_BLACK, 0.4);
      End;
    { ---------------- girafe ---------------- }
    P_GIRAFFE, P_GIRLEG :
      Begin
        If P = P_GIRLEG Then K := 5 Else K := 3;
        Cells(GMx * 3.4, GMy * 3.4, GMz * 3.4, 0.95, 11);
        E := CF2 - CF1;
        W := 0.15;
        If P = P_GIRLEG Then W := 0.15 + SmoothStep(1.7, 0.9, GMy) * 0.9;
        If E < W Then PSet(R_CREAM, -0.4)
        Else
        Begin
          If (CId Mod 3) = 0 Then PBlend(R_BROWN, R_REDBR, 0.5, 0.4 - CF1 * 0.6)
          Else PBlend(R_REDBR, R_BROWN, 0.3, 0.1 - CF1 * 0.5);
        End;
        If Belly(0.3, 0.7) > 0.5 Then PSet(R_CREAM, -0.3);
      End;
    P_GIRHEAD :
      Begin
        PBlend(R_TAWNY, R_CREAM, 0.4, 0.2);
        Cells(GMx * 7.0, GMy * 7.0, GMz * 7.0, 0.9, 13);
        If (CF1 < 0.25) And (GLx < 0.3) Then PSet(R_REDBR, 0.0);
        If GLx > 0.7 Then PSet(R_TAWNY, -0.5);
      End;
    { ---------------- pachydermes ---------------- }
    P_ELEPH, P_ELEPHEAR :
      Begin
        N := Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 14);
        PSet(R_GRAY, -0.4 + (N - 0.5) * 0.8);
        V := Frac(GMy * 26.0 + N * 4.0 + AbsR(GMz) * 3.0);
        W := Frac(GMx * 24.0 + N * 3.0);
        If (V < 0.11) Or ((W < 0.07) And (GMy < 1.3)) Then PSet(R_GRAY, -1.6);
        If GMy < 0.6 Then PMix(R_DIRT, 0.25);
        If P = P_ELEPHEAR Then
        Begin
          If Noise3(GMx * 18.0, GMy * 18.0, GMz * 18.0, 15) > 0.7 Then PSet(R_GRAY, -1.3);
          If GNz * GMz < 0.0 Then PMix(R_PINK, 0.35);
        End;
      End;
    P_RHINO, P_RHINOHEAD :
      Begin
        N := Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 16);
        PSet(R_GRAY, -0.5 + (N - 0.5) * 0.9);
        PMix(R_BROWN, 0.22);
        If P = P_RHINO Then
          If (AbsR(GMx - 0.55) < 0.03) Or (AbsR(GMx + 0.62) < 0.035) Or (AbsR(GMy - 0.55) < 0.025) Then PSet(R_GRAY, -2.0);
        If Frac(GMy * 18.0 + N * 3.0) < 0.08 Then PSet(R_GRAY, -1.5);
      End;
    P_HIPPO :
      Begin
        B := Belly(0.0, 0.5);
        PSet(R_GRAY, -0.5 + (GMy - 0.7) * 0.6);
        PMix(R_BROWN, 0.3);
        If B > 0.3 Then PBlend(R_GRAY, R_PINK, B * 0.8, -0.2);
        PatGl := 1;
      End;
    { ---------------- primates, ours ---------------- }
    P_GORILLA :
      Begin
        N := Noise3(GMx * 14.0, GMy * 14.0, GMz * 14.0, 17);
        PSet(R_BLACK, 0.6 + (N - 0.5) * 1.6);
      End;
    P_GORSILVER :
      Begin
        N := Noise3(GMx * 14.0, GMy * 14.0, GMz * 14.0, 18);
        PBlend(R_GRAY, R_BLACK, 0.35 + (N - 0.5) * 0.6, 0.2 + (N - 0.5) * 1.2);
      End;
    P_GORFACE :
      Begin
        PSet(R_BLACK, 1.4); PatGl := 2;
      End;
    P_PANDA :
      Begin
        N := Noise3(GMx * 10.0, GMy * 10.0, GMz * 10.0, 19);
        PBlend(R_WHITE, R_CREAM, 0.35, -0.6 + (N - 0.5) * 0.6);
        { bande noire des epaules }
        If (AbsR(GMx - 0.22) < 0.16 + GMy * 0.05) And (GMy > 0.42) Then PSet(R_BLACK, 0.6);
      End;
    P_PANDAHEAD :
      Begin
        PBlend(R_WHITE, R_CREAM, 0.25, -0.5);
        If (GLx > 0.35) And (AbsR(GLz) > 0.12) And (AbsR(GLz) < 0.58) And (GLy > -0.25) And (GLy < 0.38) Then
          If Sqr((AbsR(GLz) - 0.36) / 0.22) + Sqr((GLy - 0.05) / 0.3) < 1.0 Then PSet(R_BLACK, 0.5);
      End;
    P_POLAR :
      Begin
        N := Fbm(GMx * 6.0, GMy * 6.0, GMz * 6.0, 20);
        PBlend(R_CREAM, R_WHITE, 0.45 + (N - 0.5), -0.4 + (N - 0.5) * 1.0);
      End;
    { ---------------- oiseaux ---------------- }
    P_PENGBODY :
      Begin
        If (GNx > 0.2) And (GMy < 0.95) Then PSet(R_WHITE, -0.4)
        Else
        Begin
          PSet(R_BLACK, 1.0); PMix(R_BLUEG, 0.2);
        End;
        If (GNx > 0.1) And (GMy > 0.8) And (GMy < 0.95) Then PBlend(R_WHITE, R_YELLOW, 0.5, 0.5);
        PatGl := 2;
      End;
    P_PENGHEAD :
      Begin
        PSet(R_BLACK, 1.0);
        If (AbsR(GLz) > 0.5) And (GLy < 0.25) And (GLx < 0.5) Then PBlend(R_YELLOW, R_ORANGE, 0.5, 0.0);
        If (GLy < -0.45) And (GLx > 0.2) Then PBlend(R_WHITE, R_YELLOW, 0.4, 0.3);
        PatGl := 2;
      End;
    P_FLAMINGO :
      Begin
        N := Noise3(GMx * 12.0, GMy * 12.0, GMz * 12.0, 21);
        PSet(R_PINK, -0.2 + (N - 0.5) * 0.8);
        If (GMy > 0.9) And (GMy < 1.1) And (GNy > 0.0) And (GMx < 0.05) Then PBlend(R_PINK, R_RED, 0.5, 0.0);
        If (GMx < -0.25) And (GMy < 1.0) Then PSet(R_BLACK, 0.5);
      End;
    P_BEAK : PSet(R_GRAY, -1.2);
    { ---------------- reptiles ---------------- }
    P_CROC, P_CROCBELLY :
      Begin
        Cells(GMx * 16.0, GMy * 16.0, GMz * 16.0, 0.6, 22);
        If P = P_CROCBELLY Then
        Begin
          PBlend(R_CREAM, R_OLIVE, 0.35, -0.4);
          If (Frac(GMx * 14.0) < 0.12) Or (Frac(GMz * 14.0) < 0.12) Then PSet(R_OLIVE, -0.6);
        End
        Else
        Begin
          PSet(R_OLIVE, -1.4 + (CF2 - CF1) * 2.0);
          If CF2 - CF1 < 0.08 Then PSet(R_OLIVE, -2.0);
          If (Frac(GMx * 2.8) < 0.22) And (GNy > 0.3) Then PSet(R_OLIVE, -1.8);
          If GNy < -0.2 Then PMix(R_CREAM, 0.4);
        End;
        PatGl := 2;
      End;
    { ---------------- autres mammiferes ---------------- }
    P_CAMEL, P_CAMELHUMP :
      Begin
        N := Fbm(GMx * 7.0, GMy * 3.0, GMz * 7.0, 23);
        PBlend(R_TAWNY, R_BROWN, 0.45 + (N - 0.5) * 0.6, -0.3 + (N - 0.5) * 1.6);
        If P = P_CAMELHUMP Then PBlend(R_TAWNY, R_BROWN, 0.6 + (N - 0.5), -0.2 + (N - 0.5) * 2.0);
        If Belly(0.2, 0.6) > 0.5 Then PMix(R_CREAM, 0.3);
      End;
    P_KANGA :
      Begin
        B := Belly(0.0, 0.5);
        PBlend(R_REDBR, R_CREAM, B * 0.8 + SmoothStep(0.2, 0.7, GNx) * 0.3, 0.0);
      End;
    P_WOLF, P_WOLFHEAD, P_WOLFTAIL :
      Begin
        N := Fbm(GMx * 8.0, GMy * 8.0, GMz * 8.0, 24);
        B := Belly(0.0, 0.45);
        PSet(R_GRAY, 0.3 + (N - 0.5) * 1.6);
        If (GMy > 0.25) And (GNy > -0.2) Then PMix(R_TAWNY, 0.35);
        If (GNy > 0.55) And (GMx > -0.6) And (GMx < 0.45) Then PBlend(R_GRAY, R_BLACK, 0.55 + (N - 0.5), -0.2);
        If B > 0.4 Then PBlend(R_GRAY, R_CREAM, B, 0.0);
        If P = P_WOLFHEAD Then
        Begin
          If (GLx > 0.3) And (GLy < 0.0) Then PBlend(R_GRAY, R_CREAM, 0.8, 0.0);
          If (GLy > 0.3) And (GLx < 0.4) Then PMix(R_BLACK, 0.3);
        End;
        If (P = P_WOLFTAIL) And (GMx < -1.05) Then PSet(R_BLACK, 0.5);
      End;
    { ---------------- fourmilier geant ---------------- }
    P_ANTEATER :
      Begin
        N := Noise3(GMx * 16.0, GMy * 6.0, GMz * 16.0, 25);
        PBlend(R_GRAY, R_BROWN, 0.5, -0.4 + (N - 0.5) * 1.8);
        D := (GMx - 0.42) + (GMy - 0.40);
        If (GMy > 0.3) And (GMx > -0.25) Then
        Begin
          If AbsR(D) < 0.075 Then PSet(R_BLACK, 0.4)
          Else If (D > -0.12) And (D < 0.0) Then PSet(R_WHITE, -0.6)
          Else If (D > 0.0) And (D < 0.11) Then PSet(R_WHITE, -0.6);
        End;
        If (GMy > 0.5) And (GMx < -0.4) Then PMix(R_BLACK, 0.3);
      End;
    P_ANTLEG :
      Begin
        If GMx > 0.0 Then
        Begin
          PSet(R_CREAM, -0.6);
          If (GMy > 0.1) And (GMy < 0.19) Then PSet(R_BLACK, 0.4);
          If GMy < 0.06 Then PSet(R_GRAY, -1.0);
        End
        Else PBlend(R_GRAY, R_BLACK, 0.4, -0.4);
      End;
    P_ANTTAIL :
      Begin
        N := Noise3(GMx * 4.0, GMy * 30.0, GMz * 30.0, 26);
        PBlend(R_GRAY, R_BLACK, 0.4 + (N - 0.5) * 0.8, -0.2 + (N - 0.5) * 2.2);
        PMix(R_BROWN, 0.3);
      End;
    P_ANTHEAD :
      Begin
        N := Noise3(GMx * 20.0, GMy * 20.0, GMz * 20.0, 27);
        PBlend(R_GRAY, R_BROWN, 0.4, -0.2 + (N - 0.5));
      End;
    { ---------------- panthere nebuleuse ---------------- }
    P_CLOUDED :
      Begin
        B := Belly(0.0, 0.5);
        PBlend(R_TAWNY, R_GRAY, 0.45, 0.4);
        Cells(GMx * 4.2, GMy * 4.6, GMz * 4.6, 0.95, 28);
        E := CF2 - CF1;
        If (E > 0.16) And (B < 0.5) Then
        Begin
          If E < 0.3 Then PSet(R_BLACK, 0.3)
          Else PBlend(R_GRAY, R_BROWN, 0.5, -0.9);
        End;
        If B >= 0.5 Then
        Begin
          PBlend(R_CREAM, R_GRAY, 0.25, -0.2);
          Cells(GMx * 9.0, GMy * 9.0, GMz * 9.0, 0.9, 29);
          If CF1 < 0.22 Then PSet(R_BLACK, 0.3);
        End;
      End;
    P_CLOUDLEG, P_CLOUDHEAD :
      Begin
        PBlend(R_TAWNY, R_GRAY, 0.45, 0.4);
        Cells(GMx * 10.0, GMy * 10.0, GMz * 10.0, 0.9, 30);
        If CF1 < 0.26 Then PSet(R_BLACK, 0.3);
        If P = P_CLOUDHEAD Then
        Begin
          If (GLx > 0.55) And (GLy < 0.1) Then PBlend(R_CREAM, R_GRAY, 0.2, 0.0);
          If (GLy > 0.2) And (AbsR(GLz) < 0.12) Then PSet(R_BLACK, 0.3);
        End;
      End;
    P_CLOUDTAIL :
      Begin
        PBlend(R_TAWNY, R_GRAY, 0.45, 0.3);
        V := Frac(-GMx * 6.0);
        If V < 0.18 Then PSet(R_BLACK, 0.3) Else If V < 0.45 Then PBlend(R_GRAY, R_BROWN, 0.4, -0.8);
      End;
    { ---------------- hyene tachetee ---------------- }
    P_HYENA, P_HYENALEG :
      Begin
        B := Belly(0.0, 0.5);
        N := Noise3(GMx * 8.0, GMy * 8.0, GMz * 8.0, 31);
        PBlend(R_TAWNY, R_GRAY, 0.38, -0.1 + (N - 0.5) * 0.8);
        If B > 0.5 Then PBlend(R_CREAM, R_TAWNY, 0.4, -0.2);
        If P = P_HYENALEG Then Cells(GMx * 10.0, GMy * 10.0, GMz * 10.0, 0.9, 32)
        Else Cells(GMx * 6.5, GMy * 6.5, GMz * 6.5, 0.9, 33);
        If (CF1 < 0.27) And (B < 0.6) Then PBlend(R_BROWN, R_BLACK, 0.3, -0.4);
        If (P = P_HYENA) And (GNy > 0.6) And (GMx > 0.1) Then PBlend(R_BROWN, R_GRAY, 0.3, -0.5);
      End;
    P_HYENAHEAD :
      Begin
        PBlend(R_TAWNY, R_GRAY, 0.4, 0.1);
        If GLx > 0.45 Then PSet(R_BROWN, -1.2);
        Cells(GMx * 12.0, GMy * 12.0, GMz * 12.0, 0.9, 34);
        If (CF1 < 0.2) And (GLx < 0.3) Then PSet(R_BROWN, -0.8);
      End;
    { ---------------- animaux marins ---------------- }
    P_DOLPHIN :
      Begin
        B := Belly(0.0, 0.45);
        PSet(R_BLUEG, -0.1);
        If (GNy > 0.25) And (GMx > -0.9) Then PSet(R_BLUEG, -1.0);
        If B > 0.4 Then PBlend(R_WHITE, R_PINK, 0.15, -0.6);
        PatGl := 4;
      End;
    P_ORCA, P_ORCAFIN :
      Begin
        PSet(R_BLACK, 0.8); PatGl := 4;
        If P = P_ORCA Then
        Begin
          B := Belly(-0.05, 0.4);
          If (B > 0.45) And (GMx > -1.4) And (GMx < 1.65) Then PSet(R_WHITE, -0.4);
          { lobe blanc du flanc arriere }
          If (GMx > -1.25) And (GMx < -0.35) And (GMy < 0.05 - (GMx + 0.8) * (GMx + 0.8) * 0.4) And (AbsR(GMz) > 0.2) Then
            PSet(R_WHITE, -0.4);
          { tache de l'oeil }
          If (GMx > 1.05) And (GMx < 1.5) And (GMy > 0.06) And (GMy < 0.2) And (AbsR(GMz) > 0.18) Then
            If Sqr((GMx - 1.27) / 0.22) + Sqr((GMy - 0.13) / 0.07) < 1.0 Then PSet(R_WHITE, -0.3);
          { selle grise }
          If (GMx > -0.65) And (GMx < 0.0) And (GNy > 0.7) Then PBlend(R_BLACK, R_GRAY, 0.6, 0.0);
        End;
      End;
    P_SEALION :
      Begin
        N := Noise3(GMx * 10.0, GMy * 10.0, GMz * 10.0, 35);
        PBlend(R_REDBR, R_BROWN, 0.55, -0.6 + (N - 0.5) * 0.6);
        PatGl := 4;
      End;
    P_SPERM, P_SPERMHEAD :
      Begin
        N := Noise3(GMx * 4.0, GMy * 4.0, GMz * 4.0, 36);
        PSet(R_GRAY, -1.4 + (N - 0.5) * 0.8);
        PMix(R_BLUEG, 0.12);
        V := Frac(GMy * 8.0 + N * 3.0 + GMx * 0.5);
        If V < 0.09 Then PSet(R_GRAY, -2.2);
        PatGl := 3;
      End;
    P_HUMP, P_HUMPHEAD :
      Begin
        B := Belly(0.0, 0.4);
        PSet(R_BLACK, 1.0); PMix(R_BLUEG, 0.25);
        If B > 0.4 Then
        Begin
          If Frac(GMz * 9.0) < 0.45 Then PSet(R_WHITE, -0.6) Else PSet(R_GRAY, -0.4);
        End;
        If P = P_HUMPHEAD Then
        Begin
          Cells(GMx * 10.0, GMy * 10.0, GMz * 10.0, 0.7, 37);
          If (CF1 < 0.18) And (GNy > 0.2) Then PSet(R_GRAY, -0.2);
        End;
        PatGl := 3;
      End;
    P_HUMPFIN :
      Begin
        PSet(R_WHITE, -0.4);
        If Noise3(GMx * 9.0, GMy * 9.0, GMz * 9.0, 38) > 0.62 Then PSet(R_GRAY, -1.0);
        If GNy > 0.5 Then PBlend(R_WHITE, R_BLACK, 0.5, 0.0);
      End;
    P_BOWHEAD :
      Begin
        PSet(R_BLACK, 0.7); PatGl := 4;
        If (GMx > 1.4) And (GNy < -0.1) And (GMy < 0.15) Then
        Begin
          PSet(R_WHITE, -0.5);
          Cells(GMx * 14.0, GMy * 14.0, GMz * 14.0, 0.8, 39);
          If CF1 < 0.2 Then PSet(R_BLACK, 0.6);
        End;
      End;
    P_SQUID :
      Begin
        V := (Hash(Flr(GMx * 60.0), Flr(GMy * 60.0), Flr(GMz * 60.0)) And 255) / 255.0;
        PBlend(R_REDBR, R_PINK, 0.35, -0.3 + (V - 0.5) * 1.2);
        PatGl := 3;
      End;
    P_OCTO, P_OCTOARM :
      Begin
        N := Noise3(GMx * 22.0, GMy * 22.0, GMz * 22.0, 40);
        PBlend(R_ORANGE, R_REDBR, 0.6, -0.4 + (N - 0.5) * 2.0);
        If (P = P_OCTOARM) And (GNy < -0.3) Then
        Begin
          PBlend(R_PINK, R_CREAM, 0.4, 0.0);
          Cells(GMx * 22.0, GMy * 22.0, GMz * 22.0, 0.5, 41);
          If CF1 < 0.28 Then PSet(R_CREAM, 0.3);
        End;
        PatGl := 2;
      End;
    P_ESEAL :
      Begin
        N := Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 42);
        PBlend(R_GRAY, R_BROWN, 0.5, -0.5 + (N - 0.5) * 1.0);
        If Frac(GMy * 14.0 + N * 2.0) < 0.1 Then PSet(R_GRAY, -1.6);
        If (GMx > 0.9) And (Noise3(GMx * 30.0, GMy * 30.0, GMz * 30.0, 43) > 0.8) Then PSet(R_PINK, -0.5);
        PatGl := 2;
      End;
    P_TSHARK :
      Begin
        N := Noise3(GMx * 3.0, GMy * 3.0, GMz * 3.0, 44);
        PSet(R_BLUEG, -0.4);
        If (Frac(GMx * 3.2 + N * 1.2) < 0.22) And (GNy > -0.15) Then PSet(R_BLUEG, -1.6);
        If Belly(0.0, 0.4) > 0.5 Then PSet(R_WHITE, -0.6);
        PatGl := 2;
      End;
    P_SHARKBELLY : PSet(R_WHITE, -0.6);
    P_TUNA :
      Begin
        If GNy > 0.45 Then
        Begin
          PSet(R_BLUE, -1.6); PMix(R_BLACK, 0.4);
        End
        Else If GNy > -0.3 Then
        Begin
          PSet(R_WHITE, -1.2); PMix(R_BLUEG, 0.5); PatGl := 4;
          If (GNy > 0.15) And (Frac(GMx * 10.0) < 0.2) Then PSet(R_BLUEG, -0.6);
        End
        Else PSet(R_WHITE, -0.5);
        PatGl := 4;
      End;
    P_TUNAFIN : PSet(R_YELLOW, -0.5);
    { ---------------- prehistoire ---------------- }
    P_PARA :
      Begin
        B := Belly(0.0, 0.5);
        N := Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 45);
        PBlend(R_OLIVE, R_GREEN, 0.12, -0.3 + (N - 0.5) * 1.0);
        If (Frac(GMx * 2.4 + N * 0.6) < 0.28) And (GNy > -0.05) And (B < 0.3) Then PBlend(R_OLIVE, R_BROWN, 0.6, -1.0);
        If B > 0.45 Then PBlend(R_CREAM, R_OLIVE, 0.25, -0.2);
        If Noise3(GMx * 25.0, GMy * 25.0, GMz * 25.0, 46) > 0.78 Then PSet(R_CREAM, -0.5);
      End;
    P_PARACREST :
      Begin
        PBlend(R_ORANGE, R_REDBR, ClampR(GLy * 0.5 + 0.5, 0.0, 1.0), 0.0);
        If AbsR(GLx) > 0.85 Then PSet(R_REDBR, -1.2);
      End;
    P_APATO :
      Begin
        B := Belly(0.0, 0.5);
        N := Fbm(GMx * 2.0, GMy * 2.0, GMz * 2.0, 47);
        PBlend(R_GRAY, R_OLIVE, 0.45, -0.3 + (N - 0.5) * 1.4);
        If Frac(GMy * 10.0 + N * 2.0) < 0.07 Then PSet(R_GRAY, -1.5);
        If B > 0.45 Then PBlend(R_CREAM, R_GRAY, 0.35, -0.2);
      End;
    P_ALLO, P_TREX :
      Begin
        B := Belly(0.0, 0.5);
        N := Noise3(GMx * 7.0, GMy * 7.0, GMz * 7.0, 48);
        If P = P_ALLO Then PBlend(R_TAWNY, R_BROWN, 0.5, -0.2 + (N - 0.5))
        Else PBlend(R_BROWN, R_OLIVE, 0.45, -0.1 + (N - 0.5));
        If (Frac(GMx * 3.6 + N * 0.5) < 0.22) And (GNy > 0.15) Then PBlend(R_BROWN, R_BLACK, 0.3, -0.8);
        If B > 0.45 Then PBlend(R_CREAM, R_TAWNY, 0.3, -0.2);
        Cells(GMx * 18.0, GMy * 18.0, GMz * 18.0, 0.6, 49);
        If CF2 - CF1 < 0.06 Then PatSh := PatSh - 0.8;
      End;
    P_SPINO :
      Begin
        B := Belly(0.0, 0.5);
        N := Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 50);
        PBlend(R_OLIVE, R_GRAY, 0.35, -0.2 + (N - 0.5));
        If B > 0.45 Then PBlend(R_CREAM, R_OLIVE, 0.3, -0.2);
      End;
    P_SPINOSAIL :
      Begin
        PBlend(R_ORANGE, R_RED, ClampR((GMy - 1.8) * 0.8, 0.0, 1.0), 0.0);
        If Frac(GMx * 6.0) < 0.12 Then PSet(R_REDBR, -1.0);
        If GLy > 0.85 Then PSet(R_REDBR, -1.4);
      End;
    P_IGUANO, P_STEGO, P_TRIC :
      Begin
        B := Belly(0.0, 0.5);
        N := Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 51);
        Case P Of
          P_IGUANO : PBlend(R_OLIVE, R_GRAY, 0.35, -0.5 + (N - 0.5) * 1.2);
          P_STEGO : PBlend(R_OLIVE, R_GREEN, 0.3, -0.3 + (N - 0.5) * 1.2);
        Else
          PBlend(R_OLIVE, R_BROWN, 0.5, -0.2 + (N - 0.5) * 1.2);
        End;
        If B > 0.45 Then PBlend(R_CREAM, R_OLIVE, 0.3, -0.3);
        Cells(GMx * 16.0, GMy * 16.0, GMz * 16.0, 0.6, 52);
        If CF2 - CF1 < 0.07 Then PatSh := PatSh - 0.9;
      End;
    P_STEGOPLATE :
      Begin
        PBlend(R_ORANGE, R_REDBR, ClampR(0.6 - GLy * 0.5, 0.0, 1.0), 0.0);
        If Noise3(GMx * 20.0, GMy * 20.0, GMz * 20.0, 53) > 0.68 Then PSet(R_REDBR, -1.0);
      End;
    P_TRICFRILL :
      Begin
        PBlend(R_TAWNY, R_REDBR, 0.3, 0.0);
        If AbsR(GLx) > 0.8 Then PSet(R_BROWN, -1.0);
        Cells(GMx * 9.0, GMy * 9.0, GMz * 9.0, 0.8, 54);
        If CF1 < 0.22 Then PSet(R_REDBR, -0.4);
      End;
    P_PLESIO, P_NESSIE :
      Begin
        B := Belly(0.0, 0.45);
        N := Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 55);
        If P = P_PLESIO Then PBlend(R_BLUEG, R_OLIVE, 0.3, -0.9 + (N - 0.5) * 1.2)
        Else PBlend(R_OLIVE, R_GREEN, 0.2, -1.0 + (N - 0.5) * 1.4);
        If B > 0.45 Then PBlend(R_CREAM, R_BLUEG, 0.4, -0.3);
        If Noise3(GMx * 15.0, GMy * 15.0, GMz * 15.0, 56) > 0.75 Then PatSh := PatSh - 0.9;
        PatGl := 3;
      End;
    P_MAMMOTH :
      Begin
        N := Noise3(GMx * 22.0, GMy * 3.0, GMz * 22.0, 57);
        W := Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 58);
        PBlend(R_BROWN, R_REDBR, 0.25 + (W - 0.5) * 0.6, -0.2 + (N - 0.5) * 2.4);
        If GMy > 2.2 Then PMix(R_BLACK, 0.25);
        PatGl := 0;
      End;
    { ---------------- legendes ---------------- }
    P_UNICORN :
      Begin
        PBlend(R_WHITE, R_CREAM, 0.2, -0.3);
        If GNy < -0.3 Then PMix(R_BLUEG, 0.25);
        PatGl := 2;
      End;
    P_UNIMANE :
      Begin
        N := Noise3(GMx * 6.0, GMy * 30.0, GMz * 30.0, 59);
        PBlend(R_WHITE, R_PINK, 0.15 + N * 0.4, -0.6 + (N - 0.5) * 1.8);
        If N > 0.75 Then PMix(R_PURPLE, 0.35);
      End;
    P_UNIHORN :
      Begin
        V := Frac(GLy * 4.0 + Angle2(GLx, GLz));
        If V < 0.3 Then PSet(R_YELLOW, -1.2) Else PSet(R_YELLOW, 0.0);
        PatGl := 4;
      End;
    { ---------------- personnages (dessin anime) ---------------- }
    P_TSKIN : PSet(R_SKIN, 0.0);
    P_TSHIRT : PSet(R_RED, 0.0);
    P_TPANTS : PSet(R_BLUE, 0.0);
    P_THAIR : PSet(R_BROWN, 0.0);
    P_TSHOE : PSet(R_BLACK, 1.0);
    P_TEYE :
      Begin
        PSet(R_BLACK, -1.0); PatGl := 4;
      End;
    P_TWHITE : PSet(R_WHITE, 0.5);
    P_TKHAKI : PSet(R_KHAKI, 0.0);
    P_TBLUE : PSet(R_BLUEG, -0.3);
    P_TMOUTH : PSet(R_RED, -1.5);
    P_TCHEEK : PSet(R_PINK, 0.5);
    P_TWET :
      Begin
        PSet(R_BLACK, 1.2);
        If AbsR(GLz) > 0.75 Then PSet(R_BLUE, 0.5);
        PatGl := 3;
      End;
    P_TBRIGHT :
      Begin
        PSet(R_ORANGE, 0.3);
        Cells(GMx * 30.0, GMy * 30.0, GMz * 30.0, 0.8, 60);
        If CF1 < 0.3 Then PSet(R_YELLOW, 0.5);
      End;
    P_TYELLOW : PSet(R_YELLOW, 0.0);
    P_TRED : PSet(R_RED, -0.5);
    P_TGREEN : PSet(R_GREEN, 0.0);
    P_TDARK : PSet(R_BLACK, 1.5);
    P_TMETAL :
      Begin
        PSet(R_CONC, 0.0); PatGl := 3;
      End;
    P_TBROWN : PSet(R_WOOD, 0.0);
  Else
    PSet(R_GRAY, 0.0);
  End;
End;
Procedure Pattern(P : LongInt);
Var V, W, F, N, B : Real; K : LongInt;
Begin
  PatGl := 1;
  Case P Of
    0..27 :
      Begin
        PSet(P, 0.0);
        If (P = P_WATER) Or (P = P_SEA) Then PatGl := 3;
      End;
    P_EYE :
      Begin
        PSet(R_BLACK, -1.0); PatGl := 4;
      End;
    P_EYEAMB :
      Begin
        { iris ambre, pupille noire au centre (vers l'avant de la sphere) }
        If GLx > 0.55 Then PSet(R_BLACK, -1.0) Else PSet(R_YELLOW, -0.5);
        PatGl := 4;
      End;
    P_NOSE :
      Begin
        PSet(R_BLACK, 0.3); PatGl := 3;
      End;
    P_HOOF : PSet(R_BLACK, 0.8);
    P_HORN :
      Begin
        PSet(R_GRAY, -1.0 + GLy * 0.6); PMix(R_CREAM, 0.25 + GLy * 0.3);
      End;
    P_IVORY :
      Begin
        PSet(R_CREAM, 0.3); PatGl := 2;
      End;
    P_CLAW : PSet(R_CREAM, -1.0);
    P_TONGUE : PSet(R_PINK, -0.5);
    P_GLASS :
      Begin
        PSet(R_WATER, 1.8); PatGl := 4;
        If AbsR(GNy) < 0.97 Then PatHole := 2;
      End;
    P_METAL :
      Begin
        PSet(R_CONC, -0.5); PatGl := 3;
      End;
    P_GOLD :
      Begin
        PSet(R_YELLOW, -0.6); PatGl := 4;
      End;
    P_DKGRAY : PSet(R_GRAY, -1.6);
    P_DKBROWN : PSet(R_BROWN, -1.2);
    P_GRAYBR :
      Begin
        PSet(R_GRAY, -0.3); PMix(R_BROWN, 0.45);
      End;
    P_LEAF :
      Begin
        V := Noise3(GMx * 9.0, GMy * 9.0, GMz * 9.0, 3);
        PSet(R_FOLI, (V - 0.5) * 2.4);
        If V > 0.72 Then PMix(R_GRASS, 0.6);
        PatGl := 0;
      End;
    P_BARK :
      Begin
        V := Noise3(GMx * 14.0, GMy * 3.0, GMz * 14.0, 5);
        PSet(R_BROWN, (V - 0.5) * 2.0 + 0.4);
        PatGl := 0;
      End;
    P_THATCH :
      Begin
        V := Frac(GMx * 23.0 + Noise3(GMx * 6.0, GMy * 6.0, GMz * 6.0, 2) * 2.0);
        PSet(R_SAVAN, -0.4 + V * 1.0);
        PatGl := 0;
      End;
    P_ROOF :
      Begin
        If Frac(GMy * 9.0) < 0.15 Then PSet(R_RED, -1.2) Else PSet(R_RED, -0.2);
      End;
    P_STONE :
      Begin
        V := Fbm(GMx * 6.0, GMy * 6.0, GMz * 6.0, 9);
        PSet(R_ROCK, (V - 0.5) * 2.6);
        If V > 0.66 Then PMix(R_SAND, 0.3);
        PatGl := 0;
      End;
    P_ASPH : PSet(R_CONC, -2.0);
    P_BRICK :
      Begin
        K := Flr(GMy * 12.0);
        V := Frac(GMx * 6.0 + GMz * 6.0 + (K And 1) * 0.5);
        If (Frac(GMy * 12.0) < 0.12) Or (V < 0.06) Then PSet(R_CONC, 0.0) Else PSet(R_REDBR, -0.3);
      End;
    P_ICE :
      Begin
        PSet(R_WHITE, -0.5 + Noise3(GMx * 5.0, GMy * 5.0, GMz * 5.0, 4)); PMix(R_WATER, 0.3); PatGl := 3;
      End;
    P_SNOWCAP : PSet(R_WHITE, 0.0);
    P_BAMBOO :
      Begin
        If Frac(GMy * 3.0) < 0.06 Then PSet(R_OLIVE, -0.5) Else PSet(R_GRASS, 0.2);
        PatGl := 2;
      End;
    P_FERN :
      Begin
        PSet(R_GREEN, -0.8 + Noise3(GMx * 12.0, GMy * 12.0, GMz * 12.0, 6) * 1.6); PatGl := 0;
      End;
    P_PALMLEAF :
      Begin
        V := Frac(GLx * 6.0);
        PSet(R_GRASS, -0.6 + V * 1.0); PMix(R_OLIVE, 0.25); PatGl := 0;
      End;
    P_CACTUS :
      Begin
        If Frac(Angle2(GLx, GLz) * 2.0) < 0.15 Then PSet(R_GREEN, -1.0) Else PSet(R_GREEN, -0.2);
        PMix(R_OLIVE, 0.5);
      End;
    P_FLOWER :
      Begin
        K := Hash(Flr(GMx * 40.0), Flr(GMz * 40.0), 3) Mod 4;
        Case K Of
          0 : PSet(R_RED, 0.5);
          1 : PSet(R_YELLOW, 0.5);
          2 : PSet(R_PURPLE, 0.8);
        Else
          PSet(R_WHITE, 0.0);
        End;
      End;
    P_BIRCH :
      Begin
        If Noise3(GMx * 20.0, GMy * 30.0, GMz * 20.0, 8) > 0.72 Then PSet(R_BLACK, 1.0) Else PSet(R_WHITE, -0.8);
      End;
    P_CONIFER :
      Begin
        V := Noise3(GMx * 10.0, GMy * 10.0, GMz * 10.0, 3);
        PSet(R_FOLI, -1.4 + V * 1.6); PatGl := 0;
      End;
    P_STRIPEAWN :
      Begin
        If Frac(Angle2(GLx, GLz) * 4.0) < 0.5 Then PSet(R_RED, 0.0) Else PSet(R_WHITE, -0.3);
      End;
    P_CANVAS : PSet(R_CREAM, -0.3);
    P_SIGN : PSet(R_WOOD, 0.5);
    P_LAMPGLOW :
      Begin
        PSet(R_YELLOW, 2.0); PatFlat := 1;
      End;
    P_TOY :
      Begin
        If Frac(Angle2(GLx, GLz) * 3.0) < 0.33 Then PSet(R_RED, 0.0)
        Else If Frac(Angle2(GLx, GLz) * 3.0) < 0.66 Then PSet(R_YELLOW, 0.0)
        Else PSet(R_BLUE, 0.0);
        PatGl := 3;
      End;
    P_FENCEWIRE :
      Begin
        PSet(R_CONC, -0.2); PatGl := 2;
        V := Frac((GMx + GMy) * 7.0); W := Frac((GMx - GMy) * 7.0);
        If (V > 0.16) And (W > 0.16) Then PatHole := 1;
      End;
  Else
    PatternFur(P);
  End;
End;

{ ==================================================================== }
{ Modeles des animaux                                                   }
{ ==================================================================== }
{ Chaque espece est construite en metres, a sa vraie taille ; l'echelle
  d'affichage (SpScale) la ramene aux cases du zoo. Images : 0 a 3 la
  marche (ou la nage), 4 le repos, 5 manger (ou plonger), 6 dormir (ou
  sauter hors de l'eau). }

Const
  F_IDLE = 4; F_EAT = 5; F_SLEEP = 6;
  NFRAME = 7;

Var
  AnF, AnVar : LongInt;
  AnPh : Real;
  { quadrupede generique }
  QLen, QChest, QChestW, QBelly, QHip, QHipW, QWith, QHipH, QNeckA, QNeckL, QNeckR0, QNeckR1 : Real;
  QHeadA, QHeadR, QHeadL, QMuzR, QLegZ, QLegZH, QFL1, QFL2, QFL3, QHL1, QHL2, QHL3 : Real;
  QFR1, QFR2, QHR1, QHR2, QFootL, QTailL, QTailR, QTailDrop, QStride, QBodyDrop, QHeadW : Real;
  QPBody, QPLeg, QPHLeg, QPNeck, QPHead, QPMuz, QPTail, QPFoot, QFoot, QTailCurl : LongInt;
  { repere de la tete (pour les details propres a l'espece) }
  HdO : TR3;
  HdM : TR9;
  NkO : TR3;
  NkM : TR9;

Function Walking : Boolean;
Begin
  Walking := AnF < 4;
End;

Function SwS(Off : Real) : Real;
Begin
  If Walking Then SwS := Sin(Rad(AnPh + Off)) Else SwS := 0.0;
End;

Function SwC(Off : Real) : Real;
Begin
  If Walking Then SwC := Cos(Rad(AnPh + Off)) Else SwC := 0.0;
End;

Function LiftOf(Off : Real) : Real;
Begin
  LiftOf := MaxR(0.0, SwC(Off));
End;

Procedure SaveHead;
Begin
  HdO := FO; HdM := FM;
End;

Procedure LoadHead;
Begin
  FO := HdO; FM := HdM;
End;

{ membre en trois segments ; angles depuis la verticale (degres, positif =
  vers l'avant) ; FootK : 0 sabot, 1 patte, 2 pied d'elephant, 3 rien }
Procedure Leg3(X, Y, Z, A1, L1, R1, A2, L2, R2, A3, L3, R3 : Real; PatA, PatB, PatF, FootK : LongInt; FootL : Real);
Var X1, Y1, X2, Y2, X3, Y3 : Real;
Begin
  X1 := X + L1 * Sin(Rad(A1)); Y1 := Y - L1 * Cos(Rad(A1));
  X2 := X1 + L2 * Sin(Rad(A2)); Y2 := Y1 - L2 * Cos(Rad(A2));
  X3 := X2 + L3 * Sin(Rad(A3)); Y3 := Y2 - L3 * Cos(Rad(A3));
  Seg(X, Y + R1 * 0.4, Z, X1, Y1, Z, R1 * 1.05, R1 * 1.25, PatA);
  Limb(X1, Y1, Z, R1 * 0.72, X2, Y2, Z, R2, PatB);
  Limb(X2, Y2, Z, R2, X3, Y3, Z, R3, PatB);
  Case FootK Of
    0 :
      Begin
        Tube(X3, Y3 + R3 * 0.2, Z, R3 * 1.0, X3 + FootL * 0.2, Y3 - R3 * 1.1, Z, R3 * 1.18, PatF);
      End;
    1 : Ell(X3 + FootL * 0.35, Y3 - R3 * 0.35, Z, FootL * 0.6, R3 * 0.75, R3 * 1.05, PatF);
    2 :
      Begin
        FPush; FMove(X3, Y3 - R3 * 0.3, Z);
        Cyl(0.0, 0.0, 0.0, R3 * 1.12, R3 * 1.02, R3 * 0.45, PatF);
        FPop;
      End;
  End;
End;

{ queue souple (base, longueur, chute, rayon) }
Procedure Tail(X, Y, L, Drop, R, Sway : Real; Pat : LongInt);
Begin
  Curve(X, Y, 0.0, X - L * 0.5, Y - Drop * 0.75, Sway * 0.5, X - L * 0.85, Y - Drop, Sway, R, R * 0.6, 6, Pat);
End;

{ quadrupede generique : tronc, cou, tete, pattes, queue }
Procedure BuildQuad;
Var ShY, HpY, Fx, Hx, Fy, Hy, S, Sl, B, A1, NA, HA, Lie, Bob : Real; K : LongInt;
Begin
  Lie := 0.0;
  If AnF = F_SLEEP Then Lie := 1.0;
  Bob := 0.0;
  If Walking Then Bob := AbsR(SwC(0.0)) * QWith * 0.015;
  ShY := QWith - QChest * 0.85 - Lie * QBodyDrop + Bob;
  HpY := QHipH - QHip * 0.85 - Lie * QBodyDrop + Bob;
  { tronc : poitrine, ventre, hanches }
  Ell(QLen * 0.5, ShY, 0.0, QLen * 0.52, QChest, QChestW, QPBody);
  Ell(0.0, (ShY + HpY) * 0.5 - QBelly * 0.1, 0.0, QLen * 0.78, QBelly, QChestW * 0.94, QPBody);
  Ell(-QLen * 0.58, HpY, 0.0, QLen * 0.46, QHip, QHipW, QPBody);
  { omoplates }
  Ell(QLen * 0.58, ShY + QChest * 0.55, QChestW * 0.45, QLen * 0.25, QChest * 0.45, QChestW * 0.4, QPBody);
  Ell(QLen * 0.58, ShY + QChest * 0.55, -QChestW * 0.45, QLen * 0.25, QChest * 0.45, QChestW * 0.4, QPBody);
  { cou et tete }
  NA := QNeckA; HA := QHeadA;
  If AnF = F_EAT Then
  Begin
    NA := -QNeckA * 0.2 - 28.0; HA := 70.0;
  End;
  If AnF = F_SLEEP Then
  Begin
    NA := QNeckA * 0.3 - 18.0; HA := 15.0;
  End;
  If Walking Then NA := NA + SwS(90.0) * 3.0;
  FPush;
  FMove(QLen * 0.86, ShY + QChest * 0.35, 0.0);
  FPitch(NA);
  Seg(-QNeckL * 0.12, 0.0, 0.0, QNeckL, 0.0, 0.0, QNeckR1 * 1.05, (QNeckR0 + QNeckR1) * 0.55, QPNeck);
  Tube(-QNeckL * 0.1, 0.0, 0.0, QNeckR0, QNeckL, 0.0, 0.0, QNeckR1, QPNeck);
  NkO := FO; NkM := FM;
  FMove(QNeckL, 0.0, 0.0);
  FPitch(-NA - HA);
  SaveHead;
  { crane et museau }
  Ell(QHeadR * 0.5, 0.0, 0.0, QHeadR * 1.05, QHeadR * 0.92, QHeadW, QPHead);
  Seg(QHeadR * 0.6, -QHeadR * 0.12, 0.0, QHeadL, -QHeadR * 0.2, 0.0, QMuzR * 0.95, QMuzR, QPMuz);
  FPop;
  { pattes }
  Fx := QLen * 0.55; Hx := -QLen * 0.6;
  Fy := ShY - QChest * 0.25; Hy := HpY - QHip * 0.2;
  If Lie > 0.5 Then
  Begin
    { couche : pattes repliees sous le corps, celles de devant allongees }
    For K := 0 To 1 Do
    Begin
      If K = 0 Then S := 1.0 Else S := -1.0;
      Limb(Fx, Fy, S * QLegZ, QFR1, Fx + QFL2 * 0.9, QFR2 * 1.2, S * QLegZ * 1.05, QFR2, QPLeg);
      Limb(Fx + QFL2 * 0.9, QFR2 * 1.2, S * QLegZ * 1.05, QFR2, Fx + QFL2 * 0.9 + QFootL, QFR2, S * QLegZ * 1.05, QFR2 * 0.9, QPLeg);
      Ell(Hx + QHip * 0.2, Hy * 0.7, S * (QHipW * 0.82), QHip * 0.9, QHip * 0.75, QHipW * 0.35, QPHLeg);
      Limb(Hx + QHip * 0.4, QHR2 * 1.3, S * (QHipW * 1.02), QHR2, Hx + QHip * 0.4 + QHL3 * 1.1, QHR2, S * QLegZH, QHR2 * 0.9, QPHLeg);
    End;
  End
  Else
  For K := 0 To 3 Do
  Begin
    If (K And 1) = 0 Then S := 1.0 Else S := -1.0;
    Case K Of
      0 : B := 0.0;
      1 : B := 180.0;
      2 : B := 180.0;
    Else
      B := 0.0;
    End;
    Sl := SwS(B) * QStride;
    A1 := LiftOf(B);
    If K < 2 Then
      Leg3(Fx, Fy, S * QLegZ, -8.0 + Sl, QFL1, QFR1, 2.0 + Sl - A1 * 25.0, QFL2, QFR2, 4.0 + Sl - A1 * 60.0, QFL3,
           QFR2 * 0.8, QPLeg, QPLeg, QPFoot, QFoot, QFootL)
    Else
      Leg3(Hx, Hy, S * QLegZH, 22.0 + Sl, QHL1, QHR1, -24.0 + Sl - A1 * 20.0, QHL2, QHR2, 8.0 + Sl + A1 * 30.0, QHL3,
           QHR2 * 0.82, QPHLeg, QPHLeg, QPFoot, QFoot, QFootL);
  End;
  { queue }
  If QTailL > 0.01 Then
  Begin
    S := SwS(45.0) * 0.12;
    If AnF = F_SLEEP Then
      Curve(-QLen * 1.0, HpY, 0.0, -QLen * 1.0 - QTailL * 0.5, 0.08, 0.1, -QLen * 0.6, 0.06, QChestW * 1.4,
            QTailR, QTailR * 0.6, 6, QPTail)
    Else If QTailCurl <> 0 Then
      Curve(-QLen * 1.0, HpY + QHip * 0.3, 0.0, -QLen * 1.0 - QTailL * 0.8, HpY + QTailL * 0.4, S,
            -QLen * 1.0 - QTailL * 0.3, HpY + QTailL * 0.7, S, QTailR, QTailR * 0.7, 6, QPTail)
    Else Tail(-QLen * 0.98, HpY + QHip * 0.35, QTailL, QTailDrop, QTailR, S, QPTail);
  End;
End;

Procedure QDefaults;
Begin
  QLen := 0.6; QChest := 0.3; QChestW := 0.22; QBelly := 0.27; QHip := 0.27; QHipW := 0.2;
  QWith := 1.0; QHipH := 1.0; QNeckA := 20.0; QNeckL := 0.3; QNeckR0 := 0.16; QNeckR1 := 0.13;
  QHeadA := 10.0; QHeadR := 0.15; QHeadL := 0.35; QMuzR := 0.08; QHeadW := 0.14; QLegZ := 0.14; QLegZH := 0.13;
  QFL1 := 0.3; QFL2 := 0.3; QFL3 := 0.12; QHL1 := 0.32; QHL2 := 0.3; QHL3 := 0.18;
  QFR1 := 0.09; QFR2 := 0.06; QHR1 := 0.12; QHR2 := 0.06; QFootL := 0.12; QTailL := 0.6; QTailR := 0.05;
  QTailDrop := 0.5; QStride := 18.0; QBodyDrop := 0.5;
  QPBody := P_GRAY; QPLeg := P_GRAY; QPHLeg := P_GRAY; QPNeck := P_GRAY; QPHead := P_GRAY; QPMuz := P_GRAY;
  QPTail := P_GRAY; QPFoot := P_HOOF; QFoot := 0; QTailCurl := 0;
End;

{ yeux (dans le repere de la tete) }
Procedure Eyes(X, Y, Z, R : Real; Pat : LongInt);
Begin
  Sph(X, Y, Z, R, Pat);
  Sph(X, Y, -Z, R, Pat);
End;

{ oreilles arrondies (felins, ours) }
Procedure RoundEars(X, Y, Z, R : Real; Pat : LongInt);
Begin
  Ell(X, Y, Z, R * 0.45, R, R * 0.85, Pat);
  Ell(X, Y, -Z, R * 0.45, R, R * 0.85, Pat);
End;

{ oreilles pointues }
Procedure PointEars(X, Y, Z, L, W, Tilt : Real; Pat : LongInt);
Begin
  Tube(X, Y, Z, W, X - L * 0.2, Y + L, Z + Tilt, W * 0.15, Pat);
  Tube(X, Y, -Z, W, X - L * 0.2, Y + L, -Z - Tilt, W * 0.15, Pat);
End;

{ ---------------- felins ---------------- }

Procedure ModelTiger(Big : Real; Clouded : Boolean);
Var S : Real;
Begin
  QDefaults;
  S := Big;
  QLen := 0.82 * S; QChest := 0.35 * S; QChestW := 0.25 * S; QBelly := 0.3 * S; QHip := 0.3 * S; QHipW := 0.23 * S;
  QWith := 0.98 * S; QHipH := 0.95 * S; QNeckA := 14.0; QNeckL := 0.22 * S; QNeckR0 := 0.24 * S; QNeckR1 := 0.2 * S;
  QHeadA := 14.0; QHeadR := 0.19 * S; QHeadL := 0.36 * S; QMuzR := 0.115 * S; QHeadW := 0.19 * S;
  QLegZ := 0.16 * S; QLegZH := 0.15 * S;
  QFL1 := 0.26 * S; QFL2 := 0.24 * S; QFL3 := 0.09 * S; QHL1 := 0.3 * S; QHL2 := 0.27 * S; QHL3 := 0.15 * S;
  QFR1 := 0.13 * S; QFR2 := 0.085 * S; QHR1 := 0.16 * S; QHR2 := 0.078 * S; QFootL := 0.15 * S;
  QTailL := 0.9 * S; QTailR := 0.06 * S; QTailDrop := 0.75 * S; QStride := 20.0; QBodyDrop := 0.6 * S;
  If Clouded Then
  Begin
    QPBody := P_CLOUDED; QPLeg := P_CLOUDLEG; QPHLeg := P_CLOUDLEG; QPNeck := P_CLOUDED; QPHead := P_CLOUDHEAD;
    QPMuz := P_CLOUDHEAD; QPTail := P_CLOUDTAIL; QPFoot := P_CLOUDLEG;
    QTailL := 1.25 * S; QTailR := 0.07 * S; QFL1 := 0.26 * S; QFL2 := 0.24 * S; QHL2 := 0.26 * S;
    QWith := 0.88 * S; QHipH := 0.9 * S;
  End
  Else
  Begin
    QPBody := P_TIGER; QPLeg := P_TIGERLEG; QPHLeg := P_TIGERLEG; QPNeck := P_TIGER; QPHead := P_TIGERHEAD;
    QPMuz := P_TIGERFACE; QPTail := P_TIGERTAIL; QPFoot := P_TIGERLEG;
  End;
  QFoot := 1;
  BuildQuad;
  LoadHead;
  { joues (collerette) }
  If Clouded Then
  Begin
    Ell(QHeadR * 0.6, -QHeadR * 0.35, QHeadR * 0.6, QHeadR * 0.55, QHeadR * 0.5, QHeadR * 0.45, P_CLOUDHEAD);
    Ell(QHeadR * 0.6, -QHeadR * 0.35, -QHeadR * 0.6, QHeadR * 0.55, QHeadR * 0.5, QHeadR * 0.45, P_CLOUDHEAD);
  End
  Else
  Begin
    Ell(QHeadR * 0.35, -QHeadR * 0.3, QHeadR * 0.72, QHeadR * 0.62, QHeadR * 0.58, QHeadR * 0.5, P_TIGERFACE);
    Ell(QHeadR * 0.35, -QHeadR * 0.3, -QHeadR * 0.72, QHeadR * 0.62, QHeadR * 0.58, QHeadR * 0.5, P_TIGERFACE);
  End;
  { menton, nez, yeux, oreilles }
  Ell(QHeadL * 0.82, -QHeadR * 0.55, 0.0, QMuzR * 0.7, QMuzR * 0.45, QMuzR * 0.75, P_WHITE);
  Ell(QHeadL * 1.0, -QHeadR * 0.08, 0.0, QMuzR * 0.32, QMuzR * 0.28, QMuzR * 0.42, P_PINK);
  Ell(QHeadL * 1.03, -QHeadR * 0.1, 0.0, QMuzR * 0.22, QMuzR * 0.2, QMuzR * 0.3, P_NOSE);
  If AnF <> F_SLEEP Then Eyes(QHeadR * 1.12, QHeadR * 0.28, QHeadR * 0.52, QHeadR * 0.16, P_EYEAMB)
  Else Eyes(QHeadR * 1.12, QHeadR * 0.28, QHeadR * 0.52, QHeadR * 0.12, P_DKGRAY);
  RoundEars(QHeadR * 0.05, QHeadR * 0.85, QHeadR * 0.62, QHeadR * 0.38, P_BLACK);
  If Not Clouded Then
  Begin
    Ell(QHeadR * 0.12, QHeadR * 0.86, QHeadR * 0.62, QHeadR * 0.12, QHeadR * 0.16, QHeadR * 0.14, P_WHITE);
    Ell(QHeadR * 0.12, QHeadR * 0.86, -QHeadR * 0.62, QHeadR * 0.12, QHeadR * 0.16, QHeadR * 0.14, P_WHITE);
  End;
End;

{ ---------------- lion ---------------- }

Procedure ModelLion;
Var Male : Boolean;
Begin
  Male := AnVar = 0;
  QDefaults;
  QLen := 0.8; QChest := 0.33; QChestW := 0.23; QBelly := 0.27; QHip := 0.28; QHipW := 0.21;
  QWith := 1.05; QHipH := 1.0; QNeckA := 16.0; QNeckL := 0.24; QNeckR0 := 0.22; QNeckR1 := 0.19;
  QHeadA := 12.0; QHeadR := 0.18; QHeadL := 0.37; QMuzR := 0.11; QHeadW := 0.17;
  QLegZ := 0.16; QLegZH := 0.15;
  QFL1 := 0.28; QFL2 := 0.27; QFL3 := 0.1; QHL1 := 0.32; QHL2 := 0.29; QHL3 := 0.16;
  QFR1 := 0.12; QFR2 := 0.08; QHR1 := 0.15; QHR2 := 0.075; QFootL := 0.15;
  QTailL := 0.9; QTailR := 0.045; QTailDrop := 0.7; QStride := 20.0; QBodyDrop := 0.62;
  QPBody := P_LION; QPLeg := P_LION; QPHLeg := P_LION; QPNeck := P_LION; QPHead := P_LIONFACE; QPMuz := P_LIONFACE;
  QPTail := P_LION; QPFoot := P_LION; QFoot := 1;
  If Not Male Then
  Begin
    QLen := 0.72; QChest := 0.29; QWith := 0.95; QHipH := 0.92; QHeadR := 0.16; QHeadW := 0.15;
  End;
  BuildQuad;
  { touffe noire au bout de la queue }
  If AnF = F_SLEEP Then Sph(-QLen * 0.6, 0.08, QChestW * 1.4, 0.07, P_DKBROWN)
  Else Sph(-QLen * 0.98 - QTailL * 0.85, QHipH - QHip * 0.5 - QTailDrop, 0.0, 0.075, P_DKBROWN);
  If Male Then
  Begin
    { criniere autour du cou et de la tete, sur le poitrail }
    FO := NkO; FM := NkM;
    Seg(-0.05, 0.05, 0.0, QNeckL * 1.1, 0.06, 0.0, 0.3, 0.33, P_LIONMANE);
    Ell(QNeckL * 0.4, -0.18, 0.0, 0.22, 0.26, 0.24, P_LIONMANE);
    LoadHead;
    Ell(-0.02, 0.0, 0.0, 0.2, 0.33, 0.3, P_LIONMANE);
    Ell(0.08, 0.14, 0.0, 0.14, 0.2, 0.23, P_LIONMANE);
  End;
  LoadHead;
  Ell(QHeadL * 0.8, -QHeadR * 0.55, 0.0, QMuzR * 0.7, QMuzR * 0.45, QMuzR * 0.75, P_CREAM);
  Ell(QHeadL * 1.02, -QHeadR * 0.1, 0.0, QMuzR * 0.24, QMuzR * 0.22, QMuzR * 0.32, P_NOSE);
  If AnF <> F_SLEEP Then Eyes(QHeadR * 1.1, QHeadR * 0.3, QHeadR * 0.5, QHeadR * 0.15, P_EYEAMB)
  Else Eyes(QHeadR * 1.1, QHeadR * 0.3, QHeadR * 0.5, QHeadR * 0.1, P_DKBROWN);
  RoundEars(QHeadR * 0.05, QHeadR * 0.82, QHeadR * 0.62, QHeadR * 0.34, P_LIONFACE);
End;

{ ---------------- elephant d'Afrique, mammouth ---------------- }

Procedure ModelElephant(Mammoth : Boolean);
Var S, Tk, Ty : Real; Pb, Ph : LongInt;
Begin
  QDefaults;
  If Mammoth Then
  Begin
    Pb := P_MAMMOTH; Ph := P_MAMMOTH;
  End
  Else
  Begin
    Pb := P_ELEPH; Ph := P_ELEPH;
  End;
  QLen := 1.55; QChest := 0.85; QChestW := 0.68; QBelly := 0.85; QHip := 0.78; QHipW := 0.62;
  QWith := 3.15; QHipH := 2.95; QNeckA := 10.0; QNeckL := 0.3; QNeckR0 := 0.62; QNeckR1 := 0.55;
  QHeadA := 30.0; QHeadR := 0.58; QHeadL := 0.85; QMuzR := 0.32; QHeadW := 0.5;
  QLegZ := 0.42; QLegZH := 0.4;
  QFL1 := 0.95; QFL2 := 0.75; QFL3 := 0.15; QHL1 := 0.95; QHL2 := 0.7; QHL3 := 0.2;
  QFR1 := 0.32; QFR2 := 0.26; QHR1 := 0.36; QHR2 := 0.25; QFootL := 0.3;
  QTailL := 0.55; QTailR := 0.06; QTailDrop := 1.15; QStride := 14.0; QBodyDrop := 1.6;
  QPBody := Pb; QPLeg := Pb; QPHLeg := Pb; QPNeck := Pb; QPHead := Ph; QPMuz := Ph; QPTail := Pb; QPFoot := P_GRAYBR;
  QFoot := 2;
  If Mammoth Then
  Begin
    QWith := 3.25; QHipH := 2.6; QChest := 0.9; QHeadR := 0.6; QHeadA := 38.0;
  End;
  BuildQuad;
  LoadHead;
  If Mammoth Then
  Begin
    { dome du crane, bosse des epaules, jupe de longs poils }
    Ell(0.1, 0.45, 0.0, 0.45, 0.42, 0.42, P_MAMMOTH);
    Ell(0.3, -0.2, 0.42, 0.18, 0.22, 0.08, P_MAMMOTH);
    Ell(0.3, -0.2, -0.42, 0.18, 0.22, 0.08, P_MAMMOTH);
  End
  Else
  Begin
    { grandes oreilles d'Afrique }
    FPush; FMove(-0.1, -0.05, 0.5); FYaw(-25.0);
    Ell(-0.25, -0.1, 0.0, 0.55, 0.72, 0.07, P_ELEPHEAR);
    FPop;
    FPush; FMove(-0.1, -0.05, -0.5); FYaw(25.0);
    Ell(-0.25, -0.1, 0.0, 0.55, 0.72, 0.07, P_ELEPHEAR);
    FPop;
  End;
  { trompe }
  If AnF = F_EAT Then
    Curve(QHeadL * 0.95, -0.25, 0.0, QHeadL * 1.5, -1.0, 0.0, QHeadL * 1.6, -1.55, 0.25, 0.22, 0.08, 7, Ph)
  Else If AnF = F_SLEEP Then
    Curve(QHeadL * 0.95, -0.25, 0.0, QHeadL * 1.35, -0.6, 0.0, QHeadL * 1.6, -0.75, 0.1, 0.22, 0.09, 7, Ph)
  Else
  Begin
    Tk := SwS(0.0) * 0.15;
    Curve(QHeadL * 0.95, -0.25, 0.0, QHeadL * 1.3, -0.95, Tk, QHeadL * 1.0, -1.95, Tk * 2.0, 0.22, 0.08, 7, Ph);
  End;
  { defenses }
  If Mammoth Then
  Begin
    Curve(QHeadL * 0.8, -0.45, 0.25, QHeadL * 1.9, -1.4, 0.55, QHeadL * 2.1, -0.4, 0.15, 0.1, 0.04, 8, P_IVORY);
    Curve(QHeadL * 0.8, -0.45, -0.25, QHeadL * 1.9, -1.4, -0.55, QHeadL * 2.1, -0.4, -0.15, 0.1, 0.04, 8, P_IVORY);
  End
  Else
  Begin
    Curve(QHeadL * 0.8, -0.45, 0.22, QHeadL * 1.25, -0.95, 0.3, QHeadL * 1.55, -0.75, 0.25, 0.08, 0.03, 5, P_IVORY);
    Curve(QHeadL * 0.8, -0.45, -0.22, QHeadL * 1.25, -0.95, -0.3, QHeadL * 1.55, -0.75, -0.25, 0.08, 0.03, 5, P_IVORY);
  End;
  Eyes(QHeadL * 0.55, 0.12, 0.42, 0.05, P_EYE);
  If Mammoth And (AnF <> F_SLEEP) Then
  Begin
    { longs poils pendant sous le ventre }
    FReset;
    Ell(0.0, QWith * 0.48, 0.0, QLen * 1.05, 0.55, QChestW * 1.08, P_MAMMOTH);
    Ell(QLen * 0.55, QWith * 0.62, 0.0, 0.55, 0.65, QChestW * 1.12, P_MAMMOTH);
  End;
  { touffe de la queue }
  If AnF <> F_SLEEP Then
  Begin
    FReset;
    Sph(-QLen * 0.98 - QTailL * 0.85, QHipH - QHip * 0.5 - QTailDrop, 0.0, 0.1, P_DKGRAY);
  End;
End;

{ ---------------- girafe ---------------- }

Procedure ModelGiraffe;
Var K : LongInt;
Begin
  QDefaults;
  QLen := 1.0; QChest := 0.55; QChestW := 0.4; QBelly := 0.5; QHip := 0.45; QHipW := 0.35;
  QWith := 3.0; QHipH := 2.45; QNeckA := 58.0; QNeckL := 1.95; QNeckR0 := 0.3; QNeckR1 := 0.13;
  QHeadA := 30.0; QHeadR := 0.17; QHeadL := 0.55; QMuzR := 0.1; QHeadW := 0.13;
  QLegZ := 0.26; QLegZH := 0.25;
  QFL1 := 0.85; QFL2 := 0.82; QFL3 := 0.4; QHL1 := 0.6; QHL2 := 0.72; QHL3 := 0.5;
  QFR1 := 0.15; QFR2 := 0.075; QHR1 := 0.2; QHR2 := 0.075; QFootL := 0.16;
  QTailL := 0.95; QTailR := 0.04; QTailDrop := 0.85; QStride := 16.0; QBodyDrop := 1.45;
  QPBody := P_GIRAFFE; QPLeg := P_GIRLEG; QPHLeg := P_GIRLEG; QPNeck := P_GIRAFFE; QPHead := P_GIRHEAD;
  QPMuz := P_GIRHEAD; QPTail := P_GIRAFFE; QPFoot := P_HOOF; QFoot := 0;
  BuildQuad;
  { criniere courte le long du cou }
  FO := NkO; FM := NkM;
  For K := 0 To 6 Do Ell(QNeckL * (0.1 + K * 0.13), QNeckR0 * (0.95 - K * 0.09), 0.0, 0.16, 0.07, 0.03, P_DKBROWN);
  LoadHead;
  { ossicones, oreilles, yeux }
  Tube(0.05, 0.12, 0.07, 0.035, -0.02, 0.33, 0.09, 0.03, P_GIRHEAD);
  Tube(0.05, 0.12, -0.07, 0.035, -0.02, 0.33, -0.09, 0.03, P_GIRHEAD);
  Sph(-0.02, 0.34, 0.09, 0.04, P_BLACK); Sph(-0.02, 0.34, -0.09, 0.04, P_BLACK);
  Tube(0.0, 0.06, 0.12, 0.045, -0.12, 0.12, 0.25, 0.015, P_GIRHEAD);
  Tube(0.0, 0.06, -0.12, 0.045, -0.12, 0.12, -0.25, 0.015, P_GIRHEAD);
  Eyes(0.2, 0.05, 0.11, 0.035, P_EYE);
  Ell(QHeadL * 0.98, -0.07, 0.0, 0.06, 0.07, 0.085, P_DKBROWN);
  If AnF <> F_SLEEP Then
  Begin
    FReset;
    Sph(-QLen * 0.98 - QTailL * 0.85, QHipH - QHip * 0.5 - QTailDrop, 0.0, 0.07, P_BLACK);
  End;
End;

{ ---------------- zebre, licorne ---------------- }

Procedure ModelHorse(Uni : Boolean);
Var K : LongInt; Pb, Pl, Pn, Ph, Pm : LongInt;
Begin
  QDefaults;
  If Uni Then
  Begin
    Pb := P_UNICORN; Pl := P_UNICORN; Pn := P_UNICORN; Ph := P_UNICORN; Pm := P_UNIMANE;
  End
  Else
  Begin
    Pb := P_ZEBRA; Pl := P_ZEBRALEG; Pn := P_ZEBRANECK; Ph := P_ZEBRAHEAD; Pm := P_ZEBRAMANE;
  End;
  QLen := 0.85; QChest := 0.38; QChestW := 0.26; QBelly := 0.36; QHip := 0.34; QHipW := 0.26;
  QWith := 1.35; QHipH := 1.35; QNeckA := 48.0; QNeckL := 0.62; QNeckR0 := 0.24; QNeckR1 := 0.14;
  QHeadA := 62.0; QHeadR := 0.15; QHeadL := 0.55; QMuzR := 0.09; QHeadW := 0.12;
  QLegZ := 0.15; QLegZH := 0.15;
  QFL1 := 0.36; QFL2 := 0.36; QFL3 := 0.22; QHL1 := 0.38; QHL2 := 0.34; QHL3 := 0.28;
  QFR1 := 0.12; QFR2 := 0.05; QHR1 := 0.16; QHR2 := 0.052; QFootL := 0.1;
  QTailL := 0.55; QTailR := 0.04; QTailDrop := 0.55; QStride := 22.0; QBodyDrop := 0.75;
  QPBody := Pb; QPLeg := Pl; QPHLeg := Pl; QPNeck := Pn; QPHead := Ph; QPMuz := Ph; QPTail := Pb; QPFoot := P_HOOF;
  If Uni Then
  Begin
    QPFoot := P_GOLD; QLen := 0.9; QWith := 1.55; QHipH := 1.55; QFL1 := 0.42; QFL2 := 0.42; QHL1 := 0.44; QHL2 := 0.4;
    QTailL := 0.85;
  End;
  QFoot := 0;
  BuildQuad;
  { criniere dressee (zebre) ou flottante (licorne) }
  FO := NkO; FM := NkM;
  If Uni Then
  Begin
    For K := 0 To 5 Do
      Ell(QNeckL * (0.05 + K * 0.17), QNeckR0 * (0.9 - K * 0.1) + 0.02, 0.06, 0.13, 0.14, 0.05, P_UNIMANE);
    Curve(QNeckL * 0.1, QNeckR0 * 0.9, 0.08, QNeckL * 0.3, -0.2, 0.18, QNeckL * 0.2, -0.45, 0.16, 0.08, 0.03, 4, P_UNIMANE);
  End
  Else
    For K := 0 To 6 Do Ell(QNeckL * (0.02 + K * 0.15), QNeckR0 * (0.98 - K * 0.1), 0.0, 0.1, 0.1, 0.025, P_ZEBRAMANE);
  LoadHead;
  PointEars(0.0, 0.12, 0.07, 0.16, 0.04, 0.03, Ph);
  Eyes(0.18, 0.06, 0.1, 0.035, P_EYE);
  If Uni Then
  Begin
    { corne en spirale doree et toupet }
    Tube(0.12, 0.12, 0.0, 0.035, 0.42, 0.55, 0.0, 0.006, P_UNIHORN);
    Ell(0.06, 0.12, 0.0, 0.08, 0.06, 0.07, P_UNIMANE);
  End;
  If AnF <> F_SLEEP Then
  Begin
    FReset;
    If Uni Then
      Curve(-QLen * 0.98, QHipH - QHip * 0.2, 0.0, -QLen * 1.5, QHipH - 0.6, 0.1, -QLen * 1.3, 0.35, 0.0, 0.11, 0.05, 5, P_UNIMANE)
    Else Sph(-QLen * 0.98 - QTailL * 0.85, QHipH - QHip * 0.5 - QTailDrop, 0.0, 0.06, P_BLACK);
  End;
End;

{ ---------------- rhinoceros blanc ---------------- }

Procedure ModelRhino;
Begin
  QDefaults;
  QLen := 1.3; QChest := 0.62; QChestW := 0.55; QBelly := 0.6; QHip := 0.55; QHipW := 0.5;
  QWith := 1.75; QHipH := 1.62; QNeckA := -8.0; QNeckL := 0.35; QNeckR0 := 0.48; QNeckR1 := 0.42;
  QHeadA := 30.0; QHeadR := 0.33; QHeadL := 0.9; QMuzR := 0.24; QHeadW := 0.28;
  QLegZ := 0.36; QLegZH := 0.34;
  QFL1 := 0.42; QFL2 := 0.36; QFL3 := 0.1; QHL1 := 0.42; QHL2 := 0.34; QHL3 := 0.12;
  QFR1 := 0.22; QFR2 := 0.16; QHR1 := 0.25; QHR2 := 0.16; QFootL := 0.18;
  QTailL := 0.5; QTailR := 0.04; QTailDrop := 0.45; QStride := 16.0; QBodyDrop := 0.85;
  QPBody := P_RHINO; QPLeg := P_RHINO; QPHLeg := P_RHINO; QPNeck := P_RHINO; QPHead := P_RHINOHEAD;
  QPMuz := P_RHINOHEAD; QPTail := P_RHINO; QPFoot := P_GRAYBR; QFoot := 2;
  BuildQuad;
  { bosse du garrot }
  Ell(QLen * 0.68, QWith - QChest * 0.25 - Ord(AnF = F_SLEEP) * QBodyDrop, 0.0, 0.32, 0.22, 0.3, P_RHINO);
  LoadHead;
  { levre carree, cornes, oreilles en cornet }
  Ell(QHeadL * 1.0, -0.12, 0.0, 0.12, 0.13, 0.22, P_RHINOHEAD);
  Tube(QHeadL * 0.88, 0.05, 0.0, 0.12, QHeadL * 1.15, 0.62, 0.0, 0.012, P_HORN);
  Tube(QHeadL * 0.55, 0.12, 0.0, 0.09, QHeadL * 0.6, 0.38, 0.0, 0.012, P_HORN);
  Tube(-0.05, 0.25, 0.16, 0.07, -0.12, 0.45, 0.22, 0.04, P_RHINOHEAD);
  Tube(-0.05, 0.25, -0.16, 0.07, -0.12, 0.45, -0.22, 0.04, P_RHINOHEAD);
  Eyes(QHeadL * 0.4, 0.02, 0.26, 0.035, P_EYE);
End;

{ ---------------- hippopotame ---------------- }

Procedure ModelHippo;
Begin
  QDefaults;
  QLen := 1.25; QChest := 0.62; QChestW := 0.65; QBelly := 0.66; QHip := 0.6; QHipW := 0.62;
  QWith := 1.45; QHipH := 1.45; QNeckA := 0.0; QNeckL := 0.2; QNeckR0 := 0.5; QNeckR1 := 0.48;
  QHeadA := 18.0; QHeadR := 0.4; QHeadL := 0.85; QMuzR := 0.33; QHeadW := 0.38;
  QLegZ := 0.42; QLegZH := 0.42;
  QFL1 := 0.26; QFL2 := 0.22; QFL3 := 0.06; QHL1 := 0.26; QHL2 := 0.22; QHL3 := 0.08;
  QFR1 := 0.2; QFR2 := 0.17; QHR1 := 0.22; QHR2 := 0.17; QFootL := 0.18;
  QTailL := 0.3; QTailR := 0.05; QTailDrop := 0.2; QStride := 14.0; QBodyDrop := 0.45;
  QPBody := P_HIPPO; QPLeg := P_HIPPO; QPHLeg := P_HIPPO; QPNeck := P_HIPPO; QPHead := P_HIPPO; QPMuz := P_HIPPO;
  QPTail := P_HIPPO; QPFoot := P_DKGRAY; QFoot := 2;
  BuildQuad;
  LoadHead;
  { large museau, narines, yeux et oreilles sur le dessus }
  Ell(QHeadL * 0.92, -0.08, 0.0, 0.3, 0.3, 0.42, P_HIPPO);
  Sph(QHeadL * 1.08, 0.16, 0.12, 0.07, P_HIPPO); Sph(QHeadL * 1.08, 0.16, -0.12, 0.07, P_HIPPO);
  Sph(QHeadL * 1.14, 0.19, 0.12, 0.03, P_NOSE); Sph(QHeadL * 1.14, 0.19, -0.12, 0.03, P_NOSE);
  Sph(0.12, 0.33, 0.2, 0.08, P_HIPPO); Sph(0.12, 0.33, -0.2, 0.08, P_HIPPO);
  Eyes(0.17, 0.36, 0.22, 0.04, P_EYE);
  RoundEars(-0.12, 0.38, 0.18, 0.07, P_HIPPO);
  If AnF = F_EAT Then
  Begin
    { gueule grande ouverte (baillement) }
    Ell(QHeadL * 0.7, -0.4, 0.0, 0.4, 0.1, 0.33, P_HIPPO);
    Ell(QHeadL * 0.65, -0.3, 0.0, 0.3, 0.08, 0.25, P_PINK);
    Tube(QHeadL * 0.9, -0.35, 0.2, 0.04, QHeadL * 0.95, -0.12, 0.2, 0.015, P_IVORY);
    Tube(QHeadL * 0.9, -0.35, -0.2, 0.04, QHeadL * 0.95, -0.12, -0.2, 0.015, P_IVORY);
  End;
End;

{ ---------------- chameau de Bactriane ---------------- }

Procedure ModelCamel;
Var Dy : Real;
Begin
  QDefaults;
  QLen := 0.95; QChest := 0.45; QChestW := 0.33; QBelly := 0.42; QHip := 0.38; QHipW := 0.3;
  QWith := 1.85; QHipH := 1.8; QNeckA := 30.0; QNeckL := 0.8; QNeckR0 := 0.24; QNeckR1 := 0.13;
  QHeadA := -25.0; QHeadR := 0.16; QHeadL := 0.5; QMuzR := 0.1; QHeadW := 0.13;
  QLegZ := 0.2; QLegZH := 0.2;
  QFL1 := 0.55; QFL2 := 0.52; QFL3 := 0.3; QHL1 := 0.5; QHL2 := 0.52; QHL3 := 0.32;
  QFR1 := 0.14; QFR2 := 0.07; QHR1 := 0.18; QHR2 := 0.07; QFootL := 0.2;
  QTailL := 0.45; QTailR := 0.04; QTailDrop := 0.4; QStride := 18.0; QBodyDrop := 1.15;
  QPBody := P_CAMEL; QPLeg := P_CAMEL; QPHLeg := P_CAMEL; QPNeck := P_CAMEL; QPHead := P_CAMEL; QPMuz := P_CAMEL;
  QPTail := P_CAMEL; QPFoot := P_CAMELHUMP; QFoot := 1;
  If AnF = F_EAT Then QHeadA := 40.0;
  BuildQuad;
  Dy := 0.0;
  If AnF = F_SLEEP Then Dy := QBodyDrop;
  { deux bosses poilues }
  Ell(0.4, QWith - 0.02 - Dy, 0.0, 0.3, 0.32, 0.2, P_CAMELHUMP);
  Ell(-0.4, QHipH - 0.04 - Dy, 0.0, 0.3, 0.3, 0.2, P_CAMELHUMP);
  Sph(0.46, QWith + 0.22 - Dy, 0.0, 0.12, P_CAMELHUMP);
  Sph(-0.34, QHipH + 0.2 - Dy, 0.0, 0.12, P_CAMELHUMP);
  { barbe sous le cou }
  FO := NkO; FM := NkM;
  Ell(QNeckL * 0.45, -0.18, 0.0, 0.32, 0.12, 0.14, P_CAMELHUMP);
  LoadHead;
  RoundEars(-0.02, 0.13, 0.1, 0.06, P_CAMEL);
  Eyes(0.16, 0.08, 0.11, 0.033, P_EYE);
  Ell(QHeadL * 0.98, -0.03, 0.0, 0.06, 0.06, 0.08, P_CAMELHUMP);
End;

{ ---------------- loup gris, hyene tachetee ---------------- }

Procedure ModelWolf;
Begin
  QDefaults;
  QLen := 0.52; QChest := 0.23; QChestW := 0.15; QBelly := 0.19; QHip := 0.19; QHipW := 0.14;
  QWith := 0.82; QHipH := 0.8; QNeckA := 28.0; QNeckL := 0.24; QNeckR0 := 0.15; QNeckR1 := 0.12;
  QHeadA := 26.0; QHeadR := 0.11; QHeadL := 0.33; QMuzR := 0.055; QHeadW := 0.105;
  QLegZ := 0.1; QLegZH := 0.1;
  QFL1 := 0.24; QFL2 := 0.25; QFL3 := 0.1; QHL1 := 0.26; QHL2 := 0.25; QHL3 := 0.15;
  QFR1 := 0.065; QFR2 := 0.04; QHR1 := 0.09; QHR2 := 0.04; QFootL := 0.08;
  QTailL := 0.48; QTailR := 0.08; QTailDrop := 0.45; QStride := 24.0; QBodyDrop := 0.5;
  QPBody := P_WOLF; QPLeg := P_WOLF; QPHLeg := P_WOLF; QPNeck := P_WOLF; QPHead := P_WOLFHEAD; QPMuz := P_WOLFHEAD;
  QPTail := P_WOLFTAIL; QPFoot := P_WOLF; QFoot := 1;
  BuildQuad;
  { collerette de fourrure }
  FO := NkO; FM := NkM;
  Ell(QNeckL * 0.4, 0.0, 0.0, 0.18, 0.17, 0.15, P_WOLF);
  LoadHead;
  PointEars(-0.02, 0.08, 0.06, 0.12, 0.045, 0.02, P_WOLFHEAD);
  Eyes(0.13, 0.04, 0.07, 0.022, P_EYEAMB);
  Sph(QHeadL * 1.0, -0.02, 0.0, 0.03, P_NOSE);
End;

Procedure ModelHyena;
Begin
  QDefaults;
  QLen := 0.58; QChest := 0.3; QChestW := 0.19; QBelly := 0.24; QHip := 0.22; QHipW := 0.17;
  QWith := 0.88; QHipH := 0.68; QNeckA := 22.0; QNeckL := 0.24; QNeckR0 := 0.19; QNeckR1 := 0.15;
  QHeadA := 24.0; QHeadR := 0.14; QHeadL := 0.33; QMuzR := 0.08; QHeadW := 0.13;
  QLegZ := 0.12; QLegZH := 0.11;
  QFL1 := 0.27; QFL2 := 0.25; QFL3 := 0.09; QHL1 := 0.21; QHL2 := 0.2; QHL3 := 0.12;
  QFR1 := 0.085; QFR2 := 0.05; QHR1 := 0.1; QHR2 := 0.045; QFootL := 0.09;
  QTailL := 0.3; QTailR := 0.06; QTailDrop := 0.3; QStride := 22.0; QBodyDrop := 0.45;
  QPBody := P_HYENA; QPLeg := P_HYENALEG; QPHLeg := P_HYENALEG; QPNeck := P_HYENA; QPHead := P_HYENAHEAD;
  QPMuz := P_HYENAHEAD; QPTail := P_HYENA; QPFoot := P_HYENALEG; QFoot := 1;
  BuildQuad;
  { courte criniere sombre }
  FO := NkO; FM := NkM;
  Ell(QNeckL * 0.3, QNeckR0 * 0.85, 0.0, 0.3, 0.06, 0.04, P_DKBROWN);
  FReset;
  If AnF <> F_SLEEP Then
  Begin
    Ell(0.15, QWith - Ord(AnF = F_SLEEP) * QBodyDrop - 0.02, 0.0, 0.35, 0.05, 0.035, P_DKBROWN);
    Sph(-QLen * 0.98 - QTailL * 0.8, QHipH - QHip * 0.5 - QTailDrop, 0.0, 0.065, P_BLACK);
  End;
  LoadHead;
  RoundEars(-0.02, 0.12, 0.09, 0.07, P_HYENAHEAD);
  Eyes(0.15, 0.05, 0.09, 0.025, P_EYE);
  Sph(QHeadL * 1.0, -0.03, 0.0, 0.04, P_NOSE);
End;

{ ---------------- fourmilier geant ---------------- }

Procedure ModelAnteater;
Var Hy, Dy, Sw : Real; K : LongInt;
Begin
  QDefaults;
  QLen := 0.62; QChest := 0.3; QChestW := 0.19; QBelly := 0.27; QHip := 0.27; QHipW := 0.18;
  QWith := 0.76; QHipH := 0.8; QNeckA := -12.0; QNeckL := 0.22; QNeckR0 := 0.16; QNeckR1 := 0.1;
  QHeadA := 8.0; QHeadR := 0.09; QHeadL := 0.5; QMuzR := 0.035; QHeadW := 0.08;
  QLegZ := 0.13; QLegZH := 0.12;
  QFL1 := 0.2; QFL2 := 0.2; QFL3 := 0.06; QHL1 := 0.24; QHL2 := 0.2; QHL3 := 0.1;
  QFR1 := 0.08; QFR2 := 0.06; QHR1 := 0.1; QHR2 := 0.05; QFootL := 0.1;
  QTailL := 0.0; QStride := 16.0; QBodyDrop := 0.4;
  QPBody := P_ANTEATER; QPLeg := P_ANTLEG; QPHLeg := P_ANTLEG; QPNeck := P_ANTEATER; QPHead := P_ANTHEAD;
  QPMuz := P_ANTHEAD; QPTail := P_ANTTAIL; QPFoot := P_ANTLEG; QFoot := 1;
  BuildQuad;
  LoadHead;
  { long museau tubulaire, petits yeux et oreilles }
  Tube(QHeadR * 0.6, -0.02, 0.0, 0.055, QHeadL + 0.1, -0.05, 0.0, 0.025, P_ANTHEAD);
  Sph(QHeadL + 0.1, -0.05, 0.0, 0.026, P_NOSE);
  Eyes(0.08, 0.035, 0.065, 0.015, P_EYE);
  RoundEars(-0.02, 0.07, 0.06, 0.035, P_ANTHEAD);
  { criniere de poils raides le long du dos }
  Dy := 0.0;
  If AnF = F_SLEEP Then Dy := QBodyDrop;
  FReset;
  For K := 0 To 5 Do Ell(0.35 - K * 0.17, QWith + 0.02 - Dy + K * 0.01, 0.0, 0.14, 0.07, 0.035, P_ANTTAIL);
  { immense queue en panache }
  Sw := SwS(30.0) * 4.0;
  Hy := QHipH - Dy;
  FPush; FMove(-QLen * 0.95, Hy - 0.15, 0.0); FYaw(Sw);
  If AnF = F_SLEEP Then
  Begin
    { la queue couvre le corps comme une couverture }
    FPitch(-160.0);
    Ell(0.45, -0.1, 0.0, 0.6, 0.22, 0.24, P_ANTTAIL);
  End
  Else
  Begin
    FPitch(-12.0);
    Ell(-0.45, 0.02, 0.0, 0.55, 0.3, 0.06, P_ANTTAIL);
    Ell(-0.25, -0.12, 0.0, 0.4, 0.22, 0.08, P_ANTTAIL);
  End;
  FPop;
End;

{ ---------------- panda geant, ours polaire ---------------- }

Procedure ModelBear(Panda : Boolean);
Var Pb, Pl, Ph : LongInt;
Begin
  QDefaults;
  If Panda Then
  Begin
    Pb := P_PANDA; Pl := P_BLACK; Ph := P_PANDAHEAD;
    QLen := 0.55; QChest := 0.38; QChestW := 0.32; QBelly := 0.36; QHip := 0.34; QHipW := 0.3;
    QWith := 0.85; QHipH := 0.82; QNeckA := 10.0; QNeckL := 0.12; QNeckR0 := 0.27; QNeckR1 := 0.25;
    QHeadA := 10.0; QHeadR := 0.24; QHeadL := 0.34; QMuzR := 0.1; QHeadW := 0.25;
    QFL1 := 0.22; QFL2 := 0.18; QFL3 := 0.06; QHL1 := 0.22; QHL2 := 0.18; QHL3 := 0.08;
    QFR1 := 0.14; QFR2 := 0.11; QHR1 := 0.16; QHR2 := 0.11; QFootL := 0.15;
    QLegZ := 0.22; QLegZH := 0.2; QBodyDrop := 0.45;
  End
  Else
  Begin
    Pb := P_POLAR; Pl := P_POLAR; Ph := P_POLAR;
    QLen := 0.88; QChest := 0.46; QChestW := 0.36; QBelly := 0.44; QHip := 0.44; QHipW := 0.35;
    QWith := 1.3; QHipH := 1.35; QNeckA := 2.0; QNeckL := 0.45; QNeckR0 := 0.3; QNeckR1 := 0.2;
    QHeadA := 10.0; QHeadR := 0.17; QHeadL := 0.43; QMuzR := 0.1; QHeadW := 0.15;
    QFL1 := 0.36; QFL2 := 0.33; QFL3 := 0.08; QHL1 := 0.38; QHL2 := 0.32; QHL3 := 0.1;
    QFR1 := 0.17; QFR2 := 0.13; QHR1 := 0.2; QHR2 := 0.13; QFootL := 0.22;
    QLegZ := 0.24; QLegZH := 0.23; QBodyDrop := 0.72;
  End;
  QTailL := 0.0; QStride := 18.0;
  QPBody := Pb; QPLeg := Pl; QPHLeg := Pl; QPNeck := Pb; QPHead := Ph; QPMuz := Ph; QPTail := Pb; QPFoot := Pl;
  QFoot := 1;
  BuildQuad;
  LoadHead;
  If Panda Then
  Begin
    RoundEars(-0.02, 0.2, 0.16, 0.09, P_BLACK);
    Ell(QHeadL * 0.95, -0.02, 0.0, 0.05, 0.04, 0.06, P_NOSE);
    Eyes(0.24, 0.07, 0.12, 0.022, P_EYE);
  End
  Else
  Begin
    RoundEars(0.0, 0.13, 0.11, 0.05, P_POLAR);
    Ell(QHeadL * 1.0, 0.0, 0.0, 0.04, 0.04, 0.05, P_NOSE);
    Eyes(0.18, 0.06, 0.08, 0.022, P_EYE);
  End;
  FReset;
  Ell(-QLen * 1.0, QHipH - QHip * 0.4 - Ord(AnF = F_SLEEP) * QBodyDrop, 0.0, 0.07, 0.07, 0.07, Pb);
End;

{ ---------------- corps en colonne (poissons, cetaces, reptiles) ---------------- }

Const
  MaxSpn = 24;

Var
  SnX, SnY, SnZ, SnW, SnH : Array[0..MaxSpn] Of Real;
  SnN : LongInt;

Procedure SpPt(X, Y, Z, W, H : Real);
Begin
  If SnN > MaxSpn Then Exit;
  SnX[SnN] := X; SnY[SnN] := Y; SnZ[SnN] := Z; SnW[SnN] := W; SnH[SnN] := H;
  Inc(SnN);
End;

{ relie les points de la colonne par des troncs de cone elliptiques, avec
  un ellipsoide a chaque jointure : la surface reste lisse }
Procedure SpBody(Pat : LongInt);
Var K, N, M : LongInt; Dx, Dy, Dz, L, Wj, Hj : Real;
Begin
  For K := 0 To SnN - 1 Do
  Begin
    If K < SnN - 1 Then
    Begin
      N := NPr;
      Tube(SnX[K], SnY[K], SnZ[K], SnH[K], SnX[K + 1], SnY[K + 1], SnZ[K + 1], SnH[K + 1], Pat);
      If (NPr > N) And (SnH[K] + SnH[K + 1] > 0.0001) Then PrE[N] := (SnW[K] + SnW[K + 1]) / (SnH[K] + SnH[K + 1]);
    End;
    If K = 0 Then M := 1 Else M := K;
    Dx := SnX[M] - SnX[M - 1]; Dy := SnY[M] - SnY[M - 1]; Dz := SnZ[M] - SnZ[M - 1];
    L := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz);
    If L < 0.0001 Then Continue;
    Wj := SnW[K]; Hj := SnH[K];
    L := MinR(Wj, Hj) * 0.95 / L;
    Seg(SnX[K] - Dx * L, SnY[K] - Dy * L, SnZ[K] - Dz * L, SnX[K] + Dx * L, SnY[K] + Dy * L, SnZ[K] + Dz * L, Wj, Hj, Pat);
  End;
End;

{ colonne le long de x, de Xh (tete) a Xt (queue), avec ondulation laterale
  (Lat) ou verticale (Vert) qui croit vers la queue ; Prof donne la
  silhouette (largeur relative) }
Var
  SpProfW, SpProfH : Array[0..12] Of Real;

Procedure SpWave(Xh, Xt, Y0, W, H, Lat, Vert, Pitch : Real; N : LongInt);
Var K : LongInt; T, X, Y, Z, A, Ph : Real;
Begin
  SnN := 0;
  For K := 0 To N Do
  Begin
    T := K / N;
    X := Xh + (Xt - Xh) * T;
    A := T * T;
    Ph := AnPh - T * 140.0;
    Z := Lat * A * Sin(Rad(Ph));
    Y := Y0 + Vert * A * Sin(Rad(Ph)) + (X - Xh) * Sin(Rad(Pitch));
    SpPt(X, Y, Z, W * SpProfW[K], H * SpProfH[K]);
  End;
End;

Procedure SetProf(A0, A1, A2, A3, A4, A5, A6, A7, A8 : Real);
Begin
  SpProfW[0] := A0; SpProfW[1] := A1; SpProfW[2] := A2; SpProfW[3] := A3; SpProfW[4] := A4;
  SpProfW[5] := A5; SpProfW[6] := A6; SpProfW[7] := A7; SpProfW[8] := A8;
  SpProfH := SpProfW;
End;

{ nageoire plate (ellipsoide aplati) orientee : point d'attache, direction }
Procedure Fin(X, Y, Z, Dx, Dy, Dz, L, W, T : Real; Pat : LongInt);
Var Ln : Real;
Begin
  Ln := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz);
  If Ln < 0.0001 Then Exit;
  Dx := Dx / Ln; Dy := Dy / Ln; Dz := Dz / Ln;
  Seg(X, Y, Z, X + Dx * L, Y + Dy * L, Z + Dz * L, W, T, Pat);
End;

Procedure FinV(X, Y, Z, Dx, Dy, Dz, L, W, T : Real; Pat : LongInt);
Var Ln : Real;
Begin
  Ln := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz);
  If Ln < 0.0001 Then Exit;
  Dx := Dx / Ln; Dy := Dy / Ln; Dz := Dz / Ln;
  Seg(X, Y, Z, X + Dx * L, Y + Dy * L, Z + Dz * L, T, W, Pat);
End;

{ pose de nage : 0..3 nage, 4 lent, 5 plonge, 6 saute }
Function SwimPitch : Real;
Begin
  Case AnF Of
    F_EAT : SwimPitch := 25.0;
    F_SLEEP : SwimPitch := -35.0;
  Else
    SwimPitch := 0.0;
  End;
End;

{ ---------------- cetaces ---------------- }

{ K : 0 dauphin, 1 orque, 2 cachalot, 3 baleine a bosse, 4 baleine boreale }
Procedure ModelCetacean(K : LongInt);
Var L, W, H, Y0, Pt, Vt, Xt, Yt, Zt, Ft : Real; Pb, Pf, Ph : LongInt;
Begin
  Case K Of
    0 : Begin L := 2.6; W := 0.24; H := 0.27; Pb := P_DOLPHIN; Pf := P_DOLPHIN; Ph := P_DOLPHIN; End;
    1 : Begin L := 7.0; W := 0.75; H := 0.85; Pb := P_ORCA; Pf := P_ORCAFIN; Ph := P_ORCA; End;
    2 : Begin L := 15.0; W := 1.45; H := 1.65; Pb := P_SPERM; Pf := P_SPERM; Ph := P_SPERMHEAD; End;
    3 : Begin L := 14.0; W := 1.5; H := 1.5; Pb := P_HUMP; Pf := P_HUMPFIN; Ph := P_HUMPHEAD; End;
  Else
    Begin L := 15.0; W := 1.85; H := 1.85; Pb := P_BOWHEAD; Pf := P_BOWHEAD; Ph := P_BOWHEAD; End;
  End;
  Pt := SwimPitch;
  FPush; FPitch(Pt);
  Vt := H * 0.9;
  If AnF = F_IDLE Then Vt := H * 0.35;
  Y0 := 0.0;
  Case K Of
    0, 1 : SetProf(0.35, 0.8, 0.98, 1.0, 0.9, 0.7, 0.45, 0.25, 0.14);
    2 : SetProf(0.92, 1.0, 1.0, 0.95, 0.85, 0.7, 0.5, 0.3, 0.16);
    3 : SetProf(0.5, 0.85, 1.0, 0.98, 0.85, 0.65, 0.42, 0.24, 0.13);
  Else SetProf(0.85, 1.0, 1.0, 0.98, 0.9, 0.72, 0.48, 0.28, 0.14);
  End;
  SpWave(L * 0.5, -L * 0.5, Y0, W, H, 0.0, Vt * 0.6, 0.0, 8);
  { le corps (ventre clair selon le motif) }
  SpBody(Pb);
  { tete : rostre du dauphin, front carre du cachalot, grande bouche arquee de la boreale }
  Case K Of
    0 :
      Begin
        Ell(L * 0.47, 0.03, 0.0, L * 0.09, H * 0.42, W * 0.42, Ph);
        Seg(L * 0.5, -H * 0.12, 0.0, L * 0.62, -H * 0.14, 0.0, W * 0.16, H * 0.12, Ph);
        Eyes(L * 0.43, -H * 0.05, W * 0.33, W * 0.07, P_EYE);
      End;
    1 :
      Begin
        Ell(L * 0.45, -H * 0.05, 0.0, L * 0.1, H * 0.6, W * 0.6, Ph);
        Eyes(L * 0.41, 0.0, W * 0.5, W * 0.05, P_EYE);
      End;
    2 :
      Begin
        Tube(L * 0.25, H * 0.1, 0.0, H * 0.88, L * 0.5, H * 0.15, 0.0, H * 0.8, Ph);
        Ell(L * 0.5, H * 0.15, 0.0, L * 0.04, H * 0.8, H * 0.8, Ph);
        Seg(L * 0.18, -H * 0.82, 0.0, L * 0.48, -H * 0.72, 0.0, W * 0.18, H * 0.08, P_SPERM);
        Eyes(L * 0.24, -H * 0.35, W * 0.88, W * 0.04, P_EYE);
      End;
    3 :
      Begin
        Seg(L * 0.28, -H * 0.2, 0.0, L * 0.54, -H * 0.05, 0.0, W * 0.75, H * 0.45, Ph);
        Eyes(L * 0.27, -H * 0.3, W * 0.85, W * 0.04, P_EYE);
      End;
  Else
    Begin
      Ell(L * 0.36, H * 0.05, 0.0, L * 0.18, H * 0.95, W * 0.88, Ph);
      Ell(L * 0.42, -H * 0.4, 0.0, L * 0.12, H * 0.5, W * 0.82, P_WHITE);
      Eyes(L * 0.28, -H * 0.38, W * 0.88, W * 0.04, P_EYE);
    End;
  End;
  { nageoires pectorales }
  Case K Of
    3 :
      Begin
        Fin(L * 0.25, -H * 0.5, W * 0.7, -0.3, -0.3, 1.0, L * 0.3, L * 0.045, W * 0.08, Pf);
        Fin(L * 0.25, -H * 0.5, -W * 0.7, -0.3, -0.3, -1.0, L * 0.3, L * 0.045, W * 0.08, Pf);
      End;
    1 :
      Begin
        Fin(L * 0.27, -H * 0.55, W * 0.6, -0.4, -0.6, 1.0, L * 0.14, L * 0.04, W * 0.08, P_BLACK);
        Fin(L * 0.27, -H * 0.55, -W * 0.6, -0.4, -0.6, -1.0, L * 0.14, L * 0.04, W * 0.08, P_BLACK);
      End;
  Else
    Begin
      Fin(L * 0.27, -H * 0.5, W * 0.75, -0.6, -0.5, 1.0, L * 0.11, L * 0.028, W * 0.09, Pf);
      Fin(L * 0.27, -H * 0.5, -W * 0.75, -0.6, -0.5, -1.0, L * 0.11, L * 0.028, W * 0.09, Pf);
    End;
  End;
  { aileron dorsal }
  Case K Of
    0 : FinV(-L * 0.02, H * 0.75, 0.0, -0.6, 1.0, 0.0, H * 0.75, L * 0.06, W * 0.1, Pb);
    1 : FinV(-L * 0.02, H * 0.65, 0.0, -0.08, 1.0, 0.0, H * 1.6, L * 0.045, W * 0.12, Pf);
    2 : Ell(-L * 0.18, H * 0.75, 0.0, L * 0.05, H * 0.18, W * 0.1, Pb);
    3 : Ell(-L * 0.12, H * 0.7, 0.0, L * 0.04, H * 0.2, W * 0.1, Pb);
  End;
  { tache blanche de l'orque, nageoire caudale }
  If K = 1 Then
  Begin
    Ell(L * 0.33, H * 0.3, W * 0.66, L * 0.06, H * 0.16, W * 0.12, P_WHITE);
    Ell(L * 0.33, H * 0.3, -W * 0.66, L * 0.06, H * 0.16, W * 0.12, P_WHITE);
  End;
  Xt := SnX[SnN - 1]; Yt := SnY[SnN - 1]; Zt := SnZ[SnN - 1];
  Ft := Sin(Rad(AnPh - 140.0 - 40.0)) * 0.45;
  If Not Walking And (AnF <> F_IDLE) Then Ft := 0.0;
  Fin(Xt + L * 0.03, Yt, Zt, -0.55, Ft, 1.0, L * 0.12, L * 0.045, H * 0.07, Pf);
  Fin(Xt + L * 0.03, Yt, Zt, -0.55, Ft, -1.0, L * 0.12, L * 0.045, H * 0.07, Pf);
  If K = 3 Then
  Begin
    { protuberances de la baleine a bosse }
    Sph(L * 0.45, H * 0.15, W * 0.25, W * 0.09, Ph); Sph(L * 0.4, H * 0.3, -W * 0.2, W * 0.09, Ph);
    Sph(L * 0.35, H * 0.35, W * 0.1, W * 0.09, Ph);
  End;
  FPop;
End;

{ ---------------- requin-tigre, thon rouge ---------------- }

Procedure ModelFish(Tuna : Boolean);
Var L, W, H, Lat, Xt, Yt, Zt, Ft : Real; Pb, Pf : LongInt;
Begin
  If Tuna Then
  Begin
    L := 2.4; W := 0.26; H := 0.34; Pb := P_TUNA; Pf := P_TUNAFIN;
    SetProf(0.45, 0.85, 1.0, 1.0, 0.88, 0.62, 0.36, 0.16, 0.08);
  End
  Else
  Begin
    L := 4.2; W := 0.32; H := 0.36; Pb := P_TSHARK; Pf := P_TSHARK;
    SetProf(0.55, 0.88, 1.0, 0.98, 0.85, 0.65, 0.45, 0.28, 0.16);
  End;
  FPush; FPitch(SwimPitch * 0.6);
  Lat := W * 1.4;
  If AnF = F_IDLE Then Lat := W * 0.6;
  SpWave(L * 0.5, -L * 0.5, 0.0, W, H, Lat, 0.0, 0.0, 8);
  SpBody(Pb);
  Xt := SnX[SnN - 1]; Yt := SnY[SnN - 1]; Zt := SnZ[SnN - 1];
  Ft := Sin(Rad(AnPh - 180.0)) * 0.5;
  If Tuna Then
  Begin
    Ell(L * 0.46, -H * 0.05, 0.0, L * 0.07, H * 0.58, W * 0.6, Pb);
    Eyes(L * 0.45, H * 0.08, W * 0.42, W * 0.13, P_EYE);
    { caudale en croissant, dorsales et pinnules jaunes }
    FinV(Xt, Yt, Zt, -0.5, 1.0, Ft, H * 1.15, L * 0.03, W * 0.08, Pf);
    FinV(Xt, Yt, Zt, -0.5, -1.0, Ft, H * 1.15, L * 0.03, W * 0.08, Pf);
    FinV(L * 0.1, H * 0.85, 0.0, -0.6, 1.0, 0.0, H * 0.55, L * 0.05, W * 0.08, Pf);
    FinV(-L * 0.12, H * 0.6, 0.0, -0.3, 1.0, 0.0, H * 0.45, L * 0.04, W * 0.07, P_YELLOW);
    FinV(-L * 0.12, -H * 0.6, 0.0, -0.3, -1.0, 0.0, H * 0.45, L * 0.04, W * 0.07, P_YELLOW);
    Fin(L * 0.25, -H * 0.1, W * 0.9, -0.7, -0.2, 0.4, L * 0.22, L * 0.025, W * 0.08, Pf);
    Fin(L * 0.25, -H * 0.1, -W * 0.9, -0.7, -0.2, -0.4, L * 0.22, L * 0.025, W * 0.08, Pf);
  End
  Else
  Begin
    { museau large et arrondi, fentes branchiales, grande dorsale }
    Ell(L * 0.48, -H * 0.05, 0.0, L * 0.06, H * 0.5, W * 0.85, Pb);
    Eyes(L * 0.47, H * 0.05, W * 0.72, W * 0.08, P_EYE);
    Ell(L * 0.47, -H * 0.45, 0.0, L * 0.035, H * 0.08, W * 0.55, P_DKGRAY);
    FinV(L * 0.08, H * 0.85, 0.0, -0.45, 1.0, 0.0, H * 1.2, L * 0.05, W * 0.12, Pb);
    FinV(Xt, Yt, Zt, -0.6, 1.0, Ft, H * 1.7, L * 0.035, W * 0.1, Pb);
    FinV(Xt, Yt, Zt, -0.4, -1.0, Ft, H * 0.7, L * 0.03, W * 0.09, Pb);
    Fin(L * 0.25, -H * 0.55, W * 0.7, -0.4, -0.5, 1.0, L * 0.2, L * 0.04, W * 0.08, Pb);
    Fin(L * 0.25, -H * 0.55, -W * 0.7, -0.4, -0.5, -1.0, L * 0.2, L * 0.04, W * 0.08, Pb);
  End;
  FPop;
End;

{ ---------------- otarie, elephant de mer ---------------- }

Procedure ModelSeal(Big : Boolean);
Var L, W, H, Y0, Pt, Lift, Bend : Real; Pb : LongInt; Swim : Boolean;
Begin
  { sur la terre : marche en ondulant ; AnVar = 1 : dans l'eau }
  Swim := AnVar = 1;
  If Big Then
  Begin
    L := 4.5; W := 0.7; H := 0.62; Pb := P_ESEAL;
    SetProf(0.42, 0.7, 0.92, 1.0, 1.0, 0.92, 0.75, 0.5, 0.3);
  End
  Else
  Begin
    L := 2.0; W := 0.25; H := 0.26; Pb := P_SEALION;
    SetProf(0.45, 0.5, 0.8, 1.0, 0.98, 0.85, 0.65, 0.42, 0.25);
  End;
  FPush;
  If Swim Then
  Begin
    FPitch(SwimPitch);
    SpWave(L * 0.5, -L * 0.5, 0.0, W, H, 0.0, H * 0.4, 0.0, 8);
  End
  Else
  Begin
    { a terre : avant redresse sur les nageoires, arriere au sol }
    Lift := 0.0;
    If Walking Then Lift := MaxR(0.0, Sin(Rad(AnPh))) * H * 0.35;
    If AnF = F_SLEEP Then Bend := 0.0 Else If Big Then Bend := 0.45 Else Bend := 0.9;
    SnN := 0;
    SpPt(L * 0.5, H * 0.7 + Bend * L * 0.32 + Lift, 0.0, W * SpProfW[0], H * SpProfH[0]);
    SpPt(L * 0.38, H * 0.85 + Bend * L * 0.22 + Lift, 0.0, W * SpProfW[1], H * SpProfH[1]);
    SpPt(L * 0.25, H * 0.95 + Bend * L * 0.12 + Lift * 0.8, 0.0, W * SpProfW[2], H * SpProfH[2]);
    SpPt(L * 0.12, H * 1.0 + Bend * L * 0.04 + Lift * 0.5, 0.0, W * SpProfW[3], H * SpProfH[3]);
    SpPt(0.0, H * 0.95 + Lift * 0.3, 0.0, W * SpProfW[4], H * SpProfH[4]);
    SpPt(-L * 0.12, H * 0.9, 0.0, W * SpProfW[5], H * SpProfH[5]);
    SpPt(-L * 0.25, H * 0.75, 0.0, W * SpProfW[6], H * SpProfH[6]);
    SpPt(-L * 0.38, H * 0.55, 0.0, W * SpProfW[7], H * SpProfH[7]);
    SpPt(-L * 0.48, H * 0.4, 0.0, W * SpProfW[8], H * SpProfH[8]);
  End;
  SpBody(Pb);
  { tete }
  FMove(SnX[0], SnY[0], SnZ[0]);
  If Not Swim Then FPitch(-15.0 - Bend * 10.0);
  If AnF = F_EAT Then FPitch(-30.0);
  If Big Then
  Begin
    Ell(L * 0.04, 0.0, 0.0, L * 0.08, H * 0.42, W * 0.45, Pb);
    { trompe du male }
    Curve(L * 0.09, H * 0.05, 0.0, L * 0.15, -H * 0.05, 0.0, L * 0.13, -H * 0.35, 0.0, W * 0.2, W * 0.15, 4, Pb);
    Eyes(L * 0.06, H * 0.15, W * 0.32, W * 0.06, P_EYE);
  End
  Else
  Begin
    Ell(L * 0.06, 0.0, 0.0, L * 0.08, H * 0.6, W * 0.6, Pb);
    Seg(L * 0.08, -H * 0.1, 0.0, L * 0.17, -H * 0.2, 0.0, W * 0.32, H * 0.3, Pb);
    Sph(L * 0.18, -H * 0.15, 0.0, W * 0.1, P_NOSE);
    Eyes(L * 0.1, H * 0.15, W * 0.38, W * 0.1, P_EYE);
    Sph(L * 0.02, H * 0.25, W * 0.45, W * 0.06, Pb); Sph(L * 0.02, H * 0.25, -W * 0.45, W * 0.06, Pb);
  End;
  FPop;
  { nageoires avant et arriere }
  If Swim Then
  Begin
    Fin(L * 0.25, -H * 0.4, W * 0.8, -0.5, -0.4 + SwS(0.0) * 0.4, 1.0, L * 0.2, L * 0.05, W * 0.08, Pb);
    Fin(L * 0.25, -H * 0.4, -W * 0.8, -0.5, -0.4 + SwS(0.0) * 0.4, -1.0, L * 0.2, L * 0.05, W * 0.08, Pb);
  End
  Else
  Begin
    Lift := SnY[3] - H * 0.3;
    Fin(SnX[3], Lift, W * 0.65, 0.25, -1.0, 0.45, Lift + 0.02, L * 0.05, W * 0.12, Pb);
    Fin(SnX[3], Lift, -W * 0.65, 0.25, -1.0, -0.45, Lift + 0.02, L * 0.05, W * 0.12, Pb);
  End;
  Fin(SnX[SnN - 1], SnY[SnN - 1], SnZ[SnN - 1], -1.0, 0.0, 0.5, L * 0.16, L * 0.04, W * 0.08, Pb);
  Fin(SnX[SnN - 1], SnY[SnN - 1], SnZ[SnN - 1], -1.0, 0.0, -0.5, L * 0.16, L * 0.04, W * 0.08, Pb);
End;

{ ---------------- calmar geant, pieuvre ---------------- }

Procedure ModelCephalo(Squid : Boolean);
Var K : LongInt; A, Ca, Sa, L, R, Wv, X1, Y1, Z1, Xc, Yc, Zc : Real; Pb, Pa : LongInt;
Begin
  If Squid Then
  Begin
    Pb := P_SQUID; Pa := P_SQUID;
    { manteau horizontal, nageoires en losange a l'arriere, bras vers l'avant }
    FPush; FPitch(SwimPitch * 0.5);
    Seg(-4.0, 0.0, 0.0, 0.6, 0.0, 0.0, 0.55, 0.55, Pb);
    Fin(-3.8, 0.0, 0.0, 0.3, 0.0, 1.0, 1.0, 0.6, 0.05, Pb);
    Fin(-3.8, 0.0, 0.0, 0.3, 0.0, -1.0, 1.0, 0.6, 0.05, Pb);
    Ell(0.75, 0.0, 0.0, 0.4, 0.42, 0.45, Pb);
    Eyes(0.8, 0.1, 0.38, 0.17, P_EYEAMB);
    For K := 0 To 7 Do
    Begin
      A := Rad(K * 45.0 + 22.0); Ca := Cos(A); Sa := Sin(A);
      Wv := Sin(Rad(AnPh + K * 50.0)) * 0.35;
      Curve(1.0, Ca * 0.25, Sa * 0.25, 2.3, Ca * (0.5 + Wv), Sa * (0.5 - Wv), 3.6, Ca * 0.6, Sa * 0.6, 0.12, 0.03, 5, Pa);
    End;
    Wv := Sin(Rad(AnPh)) * 0.5;
    Curve(1.0, 0.1, 0.12, 4.0, 0.4 + Wv, 0.5, 6.5, 0.2, 0.3, 0.07, 0.04, 6, Pa);
    Curve(1.0, 0.1, -0.12, 4.0, 0.4 - Wv, -0.5, 6.5, 0.2, -0.3, 0.07, 0.04, 6, Pa);
    Ell(6.6, 0.2, 0.3, 0.3, 0.1, 0.12, Pa); Ell(6.6, 0.2, -0.3, 0.3, 0.1, 0.12, Pa);
    FPop;
  End
  Else
  Begin
    Pb := P_OCTO; Pa := P_OCTOARM;
    { tete-manteau en sac et huit bras qui ondulent sur le fond }
    Ell(-0.25, 0.75 + SwS(0.0) * 0.05, 0.0, 0.55, 0.42, 0.42, Pb);
    Ell(0.15, 0.4, 0.0, 0.32, 0.3, 0.36, Pb);
    Eyes(0.32, 0.55, 0.22, 0.08, P_EYEAMB);
    For K := 0 To 7 Do
    Begin
      A := Rad(K * 45.0 + 22.0); Ca := Cos(A); Sa := Sin(A);
      If AnF = F_SLEEP Then L := 0.8 Else L := 1.6;
      Wv := Sin(Rad(AnPh * 1.0 + K * 70.0)) * 0.35;
      X1 := Ca * L; Z1 := Sa * L; Y1 := 0.08;
      Xc := Ca * L * 0.5 - Sa * Wv; Zc := Sa * L * 0.5 + Ca * Wv; Yc := 0.05;
      If (AnF = F_EAT) And (K < 2) Then Y1 := 0.8;
      Curve(0.1 + Ca * 0.2, 0.3, Sa * 0.2, Xc, Yc, Zc, X1 + Sa * Wv * 0.8, Y1, Z1 - Ca * Wv * 0.8, 0.13, 0.025, 6, Pa);
    End;
  End;
End;

{ ---------------- gorille (marche sur les phalanges) ---------------- }

Procedure ModelGorilla;
Var Dy : Real;
Begin
  QDefaults;
  QLen := 0.42; QChest := 0.4; QChestW := 0.36; QBelly := 0.36; QHip := 0.3; QHipW := 0.27;
  QWith := 1.35; QHipH := 0.95; QNeckA := 10.0; QNeckL := 0.08; QNeckR0 := 0.2; QNeckR1 := 0.18;
  QHeadA := 8.0; QHeadR := 0.16; QHeadL := 0.24; QMuzR := 0.12; QHeadW := 0.15;
  QLegZ := 0.34; QLegZH := 0.2;
  QFL1 := 0.38; QFL2 := 0.36; QFL3 := 0.06; QHL1 := 0.3; QHL2 := 0.28; QHL3 := 0.1;
  QFR1 := 0.13; QFR2 := 0.1; QHR1 := 0.13; QHR2 := 0.09; QFootL := 0.14;
  QTailL := 0.0; QStride := 18.0; QBodyDrop := 0.55;
  QPBody := P_GORILLA; QPLeg := P_GORILLA; QPHLeg := P_GORILLA; QPNeck := P_GORILLA; QPHead := P_GORILLA;
  QPMuz := P_GORFACE; QPTail := P_GORILLA; QPFoot := P_GORFACE; QFoot := 1;
  BuildQuad;
  Dy := 0.0;
  If AnF = F_SLEEP Then Dy := QBodyDrop;
  { dos argente et grosses epaules }
  Ell(-0.05, QWith - 0.25 - Dy, 0.0, 0.42, 0.25, 0.32, P_GORSILVER);
  Ell(0.25, QWith - 0.12 - Dy, 0.0, 0.3, 0.26, 0.42, P_GORILLA);
  LoadHead;
  { crete sagittale, arcades, face noire }
  Ell(-0.02, 0.15, 0.0, 0.16, 0.13, 0.09, P_GORILLA);
  Ell(QHeadR * 0.95, 0.05, 0.0, 0.05, 0.05, 0.14, P_GORFACE);
  Ell(QHeadR * 1.05, -0.08, 0.0, 0.08, 0.1, 0.13, P_GORFACE);
  Eyes(QHeadR * 1.15, 0.0, 0.06, 0.02, P_EYE);
  Sph(QHeadR * 1.3, -0.05, 0.035, 0.025, P_BLACK); Sph(QHeadR * 1.3, -0.05, -0.035, 0.025, P_BLACK);
  RoundEars(0.0, 0.02, 0.15, 0.04, P_GORFACE);
End;

{ ---------------- kangourou roux ---------------- }

Procedure ModelKangaroo;
Var T, Hop, Y0, Ly, Tilt, Th, Kn, Ak, Fx, Fy, Kx, Ky, Ax, Ay, S : Real; K : LongInt;
Begin
  { saut : 0 accroupi, 1 poussee, 2 en l'air, 3 reception }
  T := AnPh / 360.0;
  Hop := 0.0; Tilt := 35.0; Kn := 60.0;
  If Walking Then
  Begin
    Hop := MaxR(0.0, Sin(Rad(AnPh))) * 0.45;
    Tilt := 50.0 + Sin(Rad(AnPh)) * 15.0;
    Kn := 50.0 - Sin(Rad(AnPh)) * 35.0;
  End
  Else If AnF = F_EAT Then
  Begin
    Tilt := 70.0; Kn := 75.0;
  End
  Else If AnF = F_SLEEP Then
  Begin
    Tilt := 85.0; Kn := 85.0;
  End;
  { la cuisse part de la hanche ; tibia et long pied au sol }
  Th := 0.42; Ly := 0.48;
  Ak := Kn;
  Y0 := Hop + 0.06 + Ly * Cos(Rad(Ak * 0.6)) * 0.55 + Th * Cos(Rad(Ak));
  { tronc incline vers l'avant }
  FPush; FMove(0.0, Y0, 0.0); FRoll(0.0);
  FPitch(Tilt - 90.0);
  { FPitch tourne autour de z : le tronc suit l'axe y du repere }
  Seg(0.0, -0.05, 0.0, 0.0, 0.62, 0.0, 0.26, 0.25, P_KANGA);
  Ell(0.03, 0.0, 0.0, 0.25, 0.3, 0.3, P_KANGA);
  Ell(0.05, 0.6, 0.0, 0.14, 0.18, 0.15, P_KANGA);
  { cou et tete }
  FPush; FMove(0.02, 0.72, 0.0); FPitch(90.0 - Tilt + 5.0);
  If AnF = F_EAT Then FPitch(-40.0);
  Tube(0.0, -0.1, 0.0, 0.1, 0.06, 0.12, 0.0, 0.08, P_KANGA);
  FMove(0.06, 0.15, 0.0);
  Ell(0.03, 0.0, 0.0, 0.11, 0.1, 0.09, P_KANGA);
  Seg(0.06, -0.02, 0.0, 0.24, -0.04, 0.0, 0.06, 0.06, P_KANGA);
  Sph(0.25, -0.03, 0.0, 0.03, P_NOSE);
  Eyes(0.1, 0.04, 0.06, 0.018, P_EYE);
  PointEars(-0.02, 0.07, 0.05, 0.15, 0.045, 0.04, P_KANGA);
  FPop;
  { petits bras }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := 1.0 Else S := -1.0;
    Limb(0.12, 0.45, S * 0.15, 0.045, 0.24, 0.25, S * 0.13, 0.035, P_KANGA);
    Limb(0.24, 0.25, S * 0.13, 0.035, 0.28, 0.1, S * 0.1, 0.03, P_KANGA);
  End;
  FPop;
  { pattes arrieres et queue (repere du sol) }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := 1.0 Else S := -1.0;
    Ell(-0.02, Y0 - 0.02, S * 0.17, 0.24, 0.2, 0.11, P_KANGA);
    Kx := Th * Sin(Rad(Ak)); Ky := Y0 - Th * Cos(Rad(Ak));
    Limb(0.0, Y0, S * 0.18, 0.12, Kx, Ky, S * 0.17, 0.07, P_KANGA);
    Ax := Kx - Ly * Cos(Rad(Ak * 0.6)) * 0.85; Ay := Hop + 0.08;
    Limb(Kx, Ky, S * 0.17, 0.065, Ax, Ay, S * 0.16, 0.04, P_KANGA);
    Seg(Ax - 0.02, Ay - 0.02, S * 0.16, Ax + 0.3, Hop + 0.03, S * 0.16, 0.05, 0.035, P_KANGA);
  End;
  S := 0.0;
  If Walking Then S := Sin(Rad(AnPh + 90.0)) * 0.15;
  Curve(-0.2, Y0 - 0.05, 0.0, -0.65, Hop + 0.12 + S, 0.0, -1.05, Hop + 0.08 + S * 2.0, 0.0, 0.11, 0.035, 6, P_KANGA);
End;

{ ---------------- manchot ---------------- }

Procedure ModelPenguin;
Var Rl, Sw, Lf, Rf : Real; Swim : Boolean;
Begin
  Swim := AnVar = 1;
  FPush;
  If Swim Then
  Begin
    { a plat, la tete en avant }
    FMove(0.0, 0.25, 0.0); FPitch(-90.0 + SwimPitch);
  End
  Else
  Begin
    Rl := SwS(0.0) * 8.0;
    FRoll(Rl);
    If AnF = F_EAT Then FPitch(-35.0);
    If AnF = F_SLEEP Then FPitch(-8.0);
  End;
  { corps en fuseau : dos noir, ventre blanc, tache orangee du cou }
  Ell(0.0, 0.42, 0.0, 0.2, 0.38, 0.19, P_PENGBODY);
  Ell(0.02, 0.72, 0.0, 0.12, 0.14, 0.11, P_PENGHEAD);
  Seg(0.1, 0.74, 0.0, 0.25, 0.72, 0.0, 0.025, 0.03, P_BEAK);
  Eyes(0.1, 0.77, 0.06, 0.015, P_EYE);
  Sw := 0.0;
  If Swim And Walking Then Sw := SwS(0.0) * 40.0
  Else If Walking Then Sw := 15.0 + SwS(0.0) * 10.0;
  Fin(0.0, 0.58, 0.17, -0.25, -1.0, 0.3 + Sw / 60.0, 0.32, 0.06, 0.02, P_BLACK);
  Fin(0.0, 0.58, -0.17, -0.25, -1.0, -0.3 - Sw / 60.0, 0.32, 0.06, 0.02, P_BLACK);
  { pattes roses }
  Lf := LiftOf(0.0) * 0.04; Rf := LiftOf(180.0) * 0.04;
  If Not Swim Then
  Begin
    Ell(0.08, 0.02 + Lf, 0.07, 0.08, 0.025, 0.045, P_PINK);
    Ell(0.08, 0.02 + Rf, -0.07, 0.08, 0.025, 0.045, P_PINK);
  End;
  Seg(-0.17, 0.12, 0.0, -0.26, 0.05, 0.0, 0.05, 0.02, P_BLACK);
  FPop;
End;

{ ---------------- flamant rose ---------------- }

Procedure ModelFlamingo;
Var Hy, Lx, S, Ky : Real; K : LongInt;
Begin
  Hy := 0.95;
  { corps ovale }
  If AnF = F_SLEEP Then Hy := 0.8;
  Ell(0.0, Hy, 0.0, 0.24, 0.13, 0.13, P_FLAMINGO);
  Ell(-0.15, Hy + 0.02, 0.0, 0.15, 0.08, 0.1, P_FLAMINGO);
  Seg(-0.2, Hy + 0.02, 0.0, -0.32, Hy - 0.04, 0.0, 0.07, 0.04, P_BLACK);
  { cou en S et tete au bec coude }
  If AnF = F_EAT Then
  Begin
    Curve(0.18, Hy + 0.05, 0.0, 0.5, Hy + 0.3, 0.0, 0.42, 0.15, 0.0, 0.035, 0.025, 7, P_FLAMINGO);
    FPush; FMove(0.42, 0.13, 0.0); FPitch(-120.0);
  End
  Else If AnF = F_SLEEP Then
  Begin
    { tete repliee sur le dos }
    Curve(0.18, Hy + 0.05, 0.0, 0.25, Hy + 0.25, 0.05, 0.0, Hy + 0.14, 0.1, 0.035, 0.03, 5, P_FLAMINGO);
    FPush; FMove(0.0, Hy + 0.15, 0.1); FYaw(160.0);
  End
  Else
  Begin
    S := SwS(0.0) * 0.03;
    Curve(0.18, Hy + 0.05, 0.0, 0.05 + S, Hy + 0.35, 0.0, 0.2 + S, Hy + 0.62, 0.0, 0.035, 0.025, 7, P_FLAMINGO);
    FPush; FMove(0.2 + S, Hy + 0.64, 0.0); FPitch(-10.0);
  End;
  Sph(0.0, 0.0, 0.0, 0.045, P_FLAMINGO);
  Tube(0.03, 0.0, 0.0, 0.025, 0.1, -0.01, 0.0, 0.02, P_CREAM);
  Tube(0.1, -0.01, 0.0, 0.02, 0.14, -0.06, 0.0, 0.01, P_BLACK);
  Eyes(0.02, 0.015, 0.035, 0.01, P_EYEAMB);
  FPop;
  { longues pattes (une seule au repos) }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then S := 1.0 Else S := -1.0;
    If (AnF = F_SLEEP) And (K = 1) Then
    Begin
      Tube(0.0, Hy - 0.1, -0.04, 0.015, -0.12, Hy - 0.3, -0.04, 0.012, P_PINK);
      Continue;
    End;
    Lx := SwS(K * 180.0) * 0.12;
    Ky := Hy * 0.5 + LiftOf(K * 180.0) * 0.08;
    Tube(0.0, Hy - 0.08, S * 0.05, 0.016, Lx * 0.5 - 0.02, Ky, S * 0.05, 0.016, P_PINK);
    Sph(Lx * 0.5 - 0.02, Ky, S * 0.05, 0.02, P_PINK);
    Tube(Lx * 0.5 - 0.02, Ky, S * 0.05, 0.014, Lx, 0.03 + LiftOf(K * 180.0) * 0.06, S * 0.05, 0.012, P_PINK);
    Ell(Lx + 0.05, 0.015 + LiftOf(K * 180.0) * 0.06, S * 0.05, 0.07, 0.012, 0.04, P_PINK);
  End;
End;

{ ---------------- crocodile du Nil ---------------- }

Procedure ModelCroc;
Var L, Sw, S, Lx, Lz, Ly, B, Jaw : Real; K : LongInt; Swim : Boolean;
Begin
  Swim := AnVar = 1;
  L := 4.2;
  SetProf(0.32, 0.45, 0.85, 1.0, 1.0, 0.8, 0.55, 0.35, 0.15);
  Sw := 0.12;
  If Swim Then Sw := 0.35;
  If Not Walking Then Sw := 0.03;
  SpWave(L * 0.25, -L * 0.62, 0.22, 0.32, 0.2, Sw * 1.5, 0.0, 0.0, 8);
  SpBody(P_CROC);
  { museau long et plat, yeux saillants, narines }
  Jaw := 0.0;
  If AnF = F_EAT Then Jaw := 25.0;
  FPush; FMove(L * 0.27, 0.22, 0.0);
  FPitch(-Jaw * 0.3);
  Seg(-0.05, 0.02, 0.0, 0.75, -0.02, 0.0, 0.15, 0.08, P_CROC);
  Sph(0.72, 0.04, 0.05, 0.035, P_CROC); Sph(0.72, 0.04, -0.05, 0.035, P_CROC);
  Ell(0.05, 0.1, 0.1, 0.06, 0.05, 0.05, P_CROC); Ell(0.05, 0.1, -0.1, 0.06, 0.05, 0.05, P_CROC);
  Eyes(0.08, 0.13, 0.1, 0.025, P_EYEAMB);
  FPitch(Jaw * 1.3);
  Seg(-0.05, -0.06, 0.0, 0.72, -0.08, 0.0, 0.14, 0.05, P_CROCBELLY);
  { dents }
  For K := 0 To 4 Do
  Begin
    Sph(0.15 + K * 0.12, -0.03, 0.12 - K * 0.008, 0.015, P_IVORY);
    Sph(0.15 + K * 0.12, -0.03, -0.12 + K * 0.008, 0.015, P_IVORY);
  End;
  FPop;
  { ecailles dorsales }
  For K := 1 To 7 Do
  Begin
    Sph(SnX[K], SnY[K] + SnH[K] * 0.82, SnZ[K] + SnW[K] * 0.3, SnH[K] * 0.22, P_CROC);
    Sph(SnX[K], SnY[K] + SnH[K] * 0.82, SnZ[K] - SnW[K] * 0.3, SnH[K] * 0.22, P_CROC);
  End;
  { pattes laterales }
  If Not Swim Then
  For K := 0 To 3 Do
  Begin
    If (K And 1) = 0 Then S := 1.0 Else S := -1.0;
    If K < 2 Then Lx := L * 0.12 Else Lx := -L * 0.12;
    Case K Of 0, 3 : B := 0.0; Else B := 180.0; End;
    Lz := S * 0.45; Ly := 0.04 + LiftOf(B) * 0.06;
    Limb(Lx, 0.2, S * 0.22, 0.07, Lx + SwS(B) * 0.18, 0.12, Lz, 0.05, P_CROC);
    Limb(Lx + SwS(B) * 0.18, 0.12, Lz, 0.05, Lx + SwS(B) * 0.25 + 0.05, Ly, Lz * 1.05, 0.045, P_CROC);
    Ell(Lx + SwS(B) * 0.25 + 0.1, Ly - 0.02, Lz * 1.05, 0.1, 0.025, 0.07, P_CROC);
  End;
End;

{ ---------------- dinosaures bipedes ---------------- }

{ K : 0 Allosaure, 1 Tyrannosaure, 2 Spinosaure, 3 Parasaurolophus, 4 Iguanodon }
Procedure ModelTheropod(K : LongInt);
Var L, Hh, Hd, Bw, Nk, Tl, Sw, Bob, Lean, Hx, Hy, Sl, A1, S, B, Ax, Ay, Ex, Ey, Hx2, Hy2, Hr : Real;
  Lk : Real; I, J : LongInt; Pb, Pl : LongInt; Quad : Boolean;
Begin
  Case K Of
    0 : Begin L := 8.5; Hh := 2.3; Hd := 0.42; Bw := 0.5; Nk := 0.7; Pb := P_ALLO; End;
    1 : Begin L := 12.0; Hh := 3.1; Hd := 0.68; Bw := 0.75; Nk := 0.75; Pb := P_TREX; End;
    2 : Begin L := 14.0; Hh := 2.6; Hd := 0.42; Bw := 0.6; Nk := 1.3; Pb := P_SPINO; End;
    3 : Begin L := 9.5; Hh := 2.3; Hd := 0.34; Bw := 0.55; Nk := 1.0; Pb := P_PARA; End;
  Else
    Begin L := 10.0; Hh := 2.5; Hd := 0.36; Bw := 0.62; Nk := 0.95; Pb := P_IGUANO; End;
  End;
  Pl := Pb;
  Quad := ((K = 3) Or (K = 4)) And (AnF = F_EAT);
  Bob := 0.0;
  If Walking Then Bob := AbsR(SwC(0.0)) * Hh * 0.03;
  Lean := 0.0;
  If AnF = F_EAT Then Lean := -18.0;
  If AnF = F_SLEEP Then Hy := Bw * 1.05 Else Hy := Hh + Bob;
  Hx := 0.0;
  { colonne : de la tete au bout de la queue }
  Sw := SwS(90.0) * 0.25;
  SnN := 0;
  Tl := L * 0.55;
  SpPt(L * 0.28, Hy + 0.15 + L * 0.28 * Sin(Rad(Lean)), 0.0, Bw * 0.55, Bw * 0.6);
  SpPt(L * 0.2, Hy + 0.18 + L * 0.2 * Sin(Rad(Lean)), 0.0, Bw * 0.85, Bw * 0.95);
  SpPt(L * 0.1, Hy + 0.12 + L * 0.1 * Sin(Rad(Lean)), 0.0, Bw * 1.0, Bw * 1.2);
  SpPt(0.0, Hy + 0.05, 0.0, Bw * 0.9, Bw * 1.0);
  SpPt(-Tl * 0.18, Hy + 0.08, Sw * 0.1, Bw * 0.65, Bw * 0.72);
  SpPt(-Tl * 0.38, Hy - 0.02, Sw * 0.35, Bw * 0.45, Bw * 0.5);
  SpPt(-Tl * 0.6, Hy - 0.15, Sw * 0.7, Bw * 0.28, Bw * 0.32);
  SpPt(-Tl * 0.8, Hy - 0.3, Sw * 1.1, Bw * 0.16, Bw * 0.18);
  SpPt(-Tl * 1.0, Hy - 0.42, Sw * 1.6, Bw * 0.06, Bw * 0.07);
  If AnF = F_SLEEP Then
    For I := 4 To SnN - 1 Do
    Begin
      SnY[I] := SnH[I] + 0.02;
      SnZ[I] := (I - 3) * (I - 3) * 0.12;
    End;
  SpBody(Pb);
  { voile du spinosaure, plaques de dos }
  If K = 2 Then
    For I := 0 To 6 Do
    Begin
      Ex := L * 0.22 - I * L * 0.06;
      Hr := Sin(Rad(25.0 + I * 22.0)) * 1.5;
      FinV(Ex, Hy + Bw * 0.9, SnZ[MinI(I Div 2 + 2, SnN - 1)] * 0.0, 0.0, 1.0, 0.0, Hr, L * 0.04, 0.05, P_SPINOSAIL);
    End;
  { cou et tete }
  FPush;
  FMove(L * 0.28, Hy + 0.15 + L * 0.28 * Sin(Rad(Lean)), 0.0);
  If AnF = F_EAT Then FPitch(-55.0) Else If AnF = F_SLEEP Then FPitch(-10.0) Else FPitch(35.0 + SwS(0.0) * 3.0);
  If K >= 3 Then FPitch(15.0);
  Tube(0.0, 0.0, 0.0, Bw * 0.55, Nk, 0.0, 0.0, Bw * 0.38, Pb);
  FMove(Nk, 0.0, 0.0);
  If AnF = F_EAT Then FPitch(-20.0) Else FPitch(-45.0 - Ord(K >= 3) * 15.0);
  Sph(0.0, 0.0, 0.0, Bw * 0.38, Pb);
  Case K Of
    0, 1 :
      Begin
        { tete massive, machoires et dents }
        Seg(-Hd * 0.2, Hd * 0.1, 0.0, Hd * 2.1, -Hd * 0.05, 0.0, Hd * 0.48, Hd * 0.55, Pb);
        Seg(Hd * 0.1, -Hd * 0.35, 0.0, Hd * 1.9, -Hd * 0.42, 0.0, Hd * 0.4, Hd * 0.22, Pb);
        For I := 0 To 5 Do
        Begin
          Sph(Hd * (0.6 + I * 0.25), -Hd * 0.27, Hd * (0.38 - I * 0.03), Hd * 0.05, P_IVORY);
          Sph(Hd * (0.6 + I * 0.25), -Hd * 0.27, -Hd * (0.38 - I * 0.03), Hd * 0.05, P_IVORY);
        End;
        Eyes(Hd * 0.55, Hd * 0.3, Hd * 0.4, Hd * 0.07, P_EYEAMB);
        If K = 0 Then
        Begin
          Ell(Hd * 0.65, Hd * 0.48, Hd * 0.28, Hd * 0.12, Hd * 0.1, Hd * 0.06, P_REDBR);
          Ell(Hd * 0.65, Hd * 0.48, -Hd * 0.28, Hd * 0.12, Hd * 0.1, Hd * 0.06, P_REDBR);
        End;
      End;
    2 :
      Begin
        { long museau de crocodile }
        Ell(Hd * 0.2, 0.0, 0.0, Hd * 0.6, Hd * 0.5, Hd * 0.45, Pb);
        Seg(Hd * 0.4, -Hd * 0.1, 0.0, Hd * 3.2, -Hd * 0.2, 0.0, Hd * 0.25, Hd * 0.25, Pb);
        Sph(Hd * 3.1, -Hd * 0.15, 0.0, Hd * 0.3, Pb);
        Eyes(Hd * 0.5, Hd * 0.3, Hd * 0.35, Hd * 0.07, P_EYEAMB);
      End;
    3 :
      Begin
        { bec de canard et longue crete tubulaire vers l'arriere }
        Ell(Hd * 0.2, 0.0, 0.0, Hd * 0.65, Hd * 0.6, Hd * 0.5, Pb);
        Seg(Hd * 0.5, -Hd * 0.2, 0.0, Hd * 1.9, -Hd * 0.35, 0.0, Hd * 0.38, Hd * 0.3, Pb);
        Ell(Hd * 1.85, -Hd * 0.38, 0.0, Hd * 0.22, Hd * 0.1, Hd * 0.42, P_CREAM);
        Curve(Hd * 0.3, Hd * 0.45, 0.0, -Hd * 1.2, Hd * 1.3, 0.0, -Hd * 3.0, Hd * 1.0, 0.0, Hd * 0.2, Hd * 0.16, 6, P_PARACREST);
        Eyes(Hd * 0.45, Hd * 0.2, Hd * 0.42, Hd * 0.08, P_EYE);
      End;
  Else
    Begin
      Ell(Hd * 0.2, 0.0, 0.0, Hd * 0.65, Hd * 0.6, Hd * 0.5, Pb);
      Seg(Hd * 0.4, -Hd * 0.15, 0.0, Hd * 1.9, -Hd * 0.3, 0.0, Hd * 0.38, Hd * 0.42, Pb);
      Ell(Hd * 1.85, -Hd * 0.45, 0.0, Hd * 0.2, Hd * 0.1, Hd * 0.3, P_GRAYBR);
      Eyes(Hd * 0.45, Hd * 0.2, Hd * 0.42, Hd * 0.08, P_EYE);
    End;
  End;
  FPop;
  { bras }
  For I := 0 To 1 Do
  Begin
    If I = 0 Then S := 1.0 Else S := -1.0;
    Ax := L * 0.17; Ay := Hy - Bw * 0.3 + L * 0.17 * Sin(Rad(Lean));
    If K = 1 Then
    Begin
      Limb(Ax, Ay, S * Bw * 0.7, 0.1, Ax + 0.35, Ay - 0.25, S * Bw * 0.75, 0.07, Pb);
      Limb(Ax + 0.35, Ay - 0.25, S * Bw * 0.75, 0.07, Ax + 0.55, Ay - 0.2, S * Bw * 0.7, 0.05, Pb);
    End
    Else If Quad Then
    Begin
      Limb(Ax, Ay, S * Bw * 0.75, Bw * 0.22, Ax + 0.2, Ay * 0.5, S * Bw * 0.8, Bw * 0.17, Pb);
      Limb(Ax + 0.2, Ay * 0.5, S * Bw * 0.8, Bw * 0.17, Ax + 0.25, 0.1, S * Bw * 0.82, Bw * 0.14, Pb);
      Ell(Ax + 0.32, 0.06, S * Bw * 0.82, Bw * 0.22, 0.07, Bw * 0.16, Pb);
    End
    Else
    Begin
      Ex := Ax + Hh * 0.12 + SwS(I * 180.0) * 0.05; Ey := Ay - Hh * 0.16;
      Limb(Ax, Ay, S * Bw * 0.75, Bw * 0.2, Ex, Ey, S * Bw * 0.85, Bw * 0.13, Pb);
      Limb(Ex, Ey, S * Bw * 0.85, Bw * 0.13, Ex + Hh * 0.14, Ey - Hh * 0.03, S * Bw * 0.8, Bw * 0.09, Pb);
      If K = 4 Then Tube(Ex + Hh * 0.14, Ey - Hh * 0.03, S * Bw * 0.8, Bw * 0.07, Ex + Hh * 0.3, Ey + Hh * 0.02,
        S * Bw * 0.95, 0.01, P_HORN)
      Else For J := 0 To 2 Do Tube(Ex + Hh * 0.14, Ey - Hh * 0.03, S * Bw * 0.8, Bw * 0.05,
        Ex + Hh * 0.2, Ey - Hh * 0.07 - J * 0.04, S * Bw * 0.8, 0.008, P_CLAW);
    End;
  End;
  { pattes arriere : cuisse puissante, tibia, metatarse, pied a trois doigts }
  For I := 0 To 1 Do
  Begin
    If I = 0 Then S := 1.0 Else S := -1.0;
    If I = 0 Then B := 0.0 Else B := 180.0;
    Ell(-Bw * 0.1, Hy - Bw * 0.2, S * Bw * 0.72, Hh * 0.28, Hh * 0.25, Bw * 0.32, Pb);
    If AnF = F_SLEEP Then
    Begin
      Ell(Hh * 0.15, Bw * 0.35, S * Bw * 1.05, Hh * 0.3, Bw * 0.3, Bw * 0.25, Pb);
      Continue;
    End;
    Sl := SwS(B) * 22.0;
    A1 := LiftOf(B);
    Lk := (Hh - Bw * 0.3 - 0.04) / 1.0045;
    Leg3(-Bw * 0.05, Hy - Bw * 0.3, S * Bw * 0.8, 20.0 + Sl, Lk * 0.42, Bw * 0.42, -25.0 + Sl - A1 * 20.0, Lk * 0.4, Bw * 0.24,
         18.0 + Sl + A1 * 30.0, Lk * 0.26, Bw * 0.14, Pb, Pb, Pb, 3, 0.0);
    { pied : on recalcule le bout de la jambe }
    Ex := -Bw * 0.05 + Lk * 0.42 * Sin(Rad(20.0 + Sl)) + Lk * 0.4 * Sin(Rad(-25.0 + Sl - A1 * 20.0))
          + Lk * 0.26 * Sin(Rad(18.0 + Sl + A1 * 30.0));
    Ey := Hy - Bw * 0.3 - Lk * 0.42 * Cos(Rad(20.0 + Sl)) - Lk * 0.4 * Cos(Rad(-25.0 + Sl - A1 * 20.0))
          - Lk * 0.26 * Cos(Rad(18.0 + Sl + A1 * 30.0));
    For J := 0 To 2 Do
      Seg(Ex, Ey, S * Bw * 0.8, Ex + Hh * 0.22, MaxR(0.03, Ey - Bw * 0.05), S * Bw * 0.8 + (J - 1) * Bw * 0.2,
          Bw * 0.07, Bw * 0.06, Pb);
  End;
End;

{ ---------------- dinosaures quadrupedes ---------------- }

Procedure ModelApatosaurus;
Var Sw, Hy, Ny, S : Real; I : LongInt;
Begin
  QDefaults;
  QLen := 2.4; QChest := 1.15; QChestW := 0.95; QBelly := 1.15; QHip := 1.2; QHipW := 0.95;
  QWith := 4.1; QHipH := 4.3; QNeckA := 40.0; QNeckL := 0.1; QNeckR0 := 0.6; QNeckR1 := 0.55;
  QHeadA := 0.0; QHeadR := 0.01; QHeadL := 0.02; QMuzR := 0.01; QHeadW := 0.01;
  QLegZ := 0.68; QLegZH := 0.68;
  QFL1 := 1.3; QFL2 := 1.1; QFL3 := 0.2; QHL1 := 1.45; QHL2 := 1.15; QHL3 := 0.25;
  QFR1 := 0.45; QFR2 := 0.36; QHR1 := 0.55; QHR2 := 0.4; QFootL := 0.4;
  QTailL := 0.0; QStride := 12.0; QBodyDrop := 2.3;
  QPBody := P_APATO; QPLeg := P_APATO; QPHLeg := P_APATO; QPNeck := P_APATO; QPHead := P_APATO; QPMuz := P_APATO;
  QPFoot := P_GRAYBR; QFoot := 2;
  BuildQuad;
  Hy := QHipH - QHip * 0.85 - Ord(AnF = F_SLEEP) * QBodyDrop;
  Sw := SwS(90.0) * 1.2;
  { long cou }
  If AnF = F_EAT Then Ny := 0.6 Else If AnF = F_SLEEP Then Ny := 1.0 Else Ny := Hy + 4.5;
  Curve(QLen * 1.0, Hy + 0.6, 0.0, QLen * 1.0 + 4.0, Hy + 2.2, Sw * 0.3, QLen + 6.5, Ny, Sw * 0.6, 0.75, 0.3, 9, P_APATO);
  FPush; FMove(QLen + 6.5, Ny, Sw * 0.6);
  If AnF = F_EAT Then FPitch(-60.0) Else FPitch(-15.0);
  Ell(0.25, 0.0, 0.0, 0.45, 0.25, 0.24, P_APATO);
  Seg(0.4, -0.08, 0.0, 0.85, -0.12, 0.0, 0.18, 0.16, P_APATO);
  Eyes(0.3, 0.1, 0.18, 0.05, P_EYE);
  FPop;
  { tres longue queue en fouet }
  S := SwS(0.0) * 1.0;
  If AnF = F_SLEEP Then
    Curve(-QLen * 1.0, Hy, 0.0, -QLen - 5.0, 0.5, 1.0, -QLen + 1.0, 0.4, 4.0, 0.85, 0.12, 10, P_APATO)
  Else
    Curve(-QLen * 1.0, Hy + 0.3, 0.0, -QLen - 4.0, Hy - 0.3, S, -QLen - 9.0, 0.6, S * 3.0, 0.85, 0.08, 10, P_APATO);
End;

Procedure ModelTriceratops;
Begin
  QDefaults;
  QLen := 1.7; QChest := 0.9; QChestW := 0.8; QBelly := 0.9; QHip := 0.95; QHipW := 0.8;
  QWith := 2.5; QHipH := 2.9; QNeckA := -5.0; QNeckL := 0.3; QNeckR0 := 0.6; QNeckR1 := 0.55;
  QHeadA := 20.0; QHeadR := 0.55; QHeadL := 1.4; QMuzR := 0.32; QHeadW := 0.5;
  QLegZ := 0.62; QLegZH := 0.6;
  QFL1 := 0.65; QFL2 := 0.55; QFL3 := 0.12; QHL1 := 0.85; QHL2 := 0.7; QHL3 := 0.2;
  QFR1 := 0.32; QFR2 := 0.24; QHR1 := 0.42; QHR2 := 0.26; QFootL := 0.3;
  QTailL := 2.6; QTailR := 0.38; QTailDrop := 1.3; QStride := 14.0; QBodyDrop := 1.2;
  QPBody := P_TRIC; QPLeg := P_TRIC; QPHLeg := P_TRIC; QPNeck := P_TRIC; QPHead := P_TRIC; QPMuz := P_TRIC;
  QPTail := P_TRIC; QPFoot := P_GRAYBR; QFoot := 2;
  BuildQuad;
  LoadHead;
  { collerette osseuse, trois cornes, bec }
  FPush; FMove(-0.25, 0.5, 0.0); FPitch(-65.0);
  Cyl(0.0, 0.0, 0.0, 1.0, 1.05, 0.06, P_TRICFRILL);
  FPop;
  Tube(0.35, 0.45, 0.28, 0.13, 1.4, 1.3, 0.38, 0.015, P_HORN);
  Tube(0.35, 0.45, -0.28, 0.13, 1.4, 1.3, -0.38, 0.015, P_HORN);
  Tube(QHeadL * 0.85, 0.15, 0.0, 0.1, QHeadL * 0.95, 0.55, 0.0, 0.015, P_HORN);
  Seg(QHeadL * 0.9, -0.2, 0.0, QHeadL * 1.12, -0.35, 0.0, 0.14, 0.16, P_BEAK);
  Eyes(0.3, 0.2, 0.42, 0.06, P_EYEAMB);
End;

Procedure ModelStegosaurus;
Var I : LongInt; T, X, Y, H, Hy, S, Dy : Real;
Begin
  QDefaults;
  QLen := 1.7; QChest := 0.8; QChestW := 0.72; QBelly := 0.9; QHip := 1.0; QHipW := 0.8;
  QWith := 2.1; QHipH := 3.0; QNeckA := -15.0; QNeckL := 0.6; QNeckR0 := 0.4; QNeckR1 := 0.25;
  QHeadA := 10.0; QHeadR := 0.22; QHeadL := 0.62; QMuzR := 0.13; QHeadW := 0.2;
  QLegZ := 0.55; QLegZH := 0.6;
  QFL1 := 0.55; QFL2 := 0.48; QFL3 := 0.1; QHL1 := 0.95; QHL2 := 0.8; QHL3 := 0.25;
  QFR1 := 0.25; QFR2 := 0.2; QHR1 := 0.4; QHR2 := 0.24; QFootL := 0.3;
  QTailL := 3.0; QTailR := 0.4; QTailDrop := 1.6; QStride := 14.0; QBodyDrop := 1.1;
  QPBody := P_STEGO; QPLeg := P_STEGO; QPHLeg := P_STEGO; QPNeck := P_STEGO; QPHead := P_STEGO; QPMuz := P_STEGO;
  QPTail := P_STEGO; QPFoot := P_GRAYBR; QFoot := 2;
  BuildQuad;
  Dy := Ord(AnF = F_SLEEP) * QBodyDrop;
  { deux rangees de plaques alternees le long du dos }
  For I := 0 To 9 Do
  Begin
    T := I / 9.0;
    X := QLen * 1.05 - T * QLen * 2.9;
    Y := QWith + (QHipH - QWith) * Sin(Rad(T * 180.0)) * 1.0 + 0.1 - Dy;
    If T > 0.6 Then Y := Y - (T - 0.6) * 2.5;
    H := 0.35 + Sin(Rad(T * 180.0)) * 0.6;
    If (I And 1) = 0 Then S := 0.12 Else S := -0.12;
    FinV(X, Y - 0.25, S, 0.1, 1.0, S * 0.5, H + 0.25, H * 0.45, 0.05, P_STEGOPLATE);
  End;
  { pointes de la queue }
  If AnF <> F_SLEEP Then
  Begin
    Hy := QHipH - QHip * 0.85;
    X := -QLen * 0.98 - QTailL * 0.8; Y := Hy + QHip * 0.35 - QTailDrop * 0.95;
    Tube(X, Y + 0.1, 0.1, 0.07, X - 0.3, Y + 0.6, 0.7, 0.01, P_HORN);
    Tube(X, Y + 0.1, -0.1, 0.07, X - 0.3, Y + 0.6, -0.7, 0.01, P_HORN);
    Tube(X - 0.4, Y, 0.08, 0.06, X - 0.8, Y + 0.5, 0.6, 0.01, P_HORN);
    Tube(X - 0.4, Y, -0.08, 0.06, X - 0.8, Y + 0.5, -0.6, 0.01, P_HORN);
  End;
  LoadHead;
  Eyes(0.18, 0.06, 0.16, 0.035, P_EYE);
  Ell(QHeadL * 0.95, -0.08, 0.0, 0.08, 0.06, 0.1, P_BEAK);
End;

{ ---------------- plesiosaure, monstre du loch Ness ---------------- }

Procedure ModelPlesio(Nessie : Boolean);
Var L, W, H, F, Ny, Nx : Real; Pt : LongInt;
Begin
  If Nessie Then
  Begin
    L := 6.0; W := 0.9; H := 0.7; Pt := P_NESSIE;
  End
  Else
  Begin
    L := 4.5; W := 0.65; H := 0.5; Pt := P_PLESIO;
  End;
  FPush; FPitch(SwimPitch * 0.6);
  SetProf(0.5, 0.85, 1.0, 1.0, 0.92, 0.75, 0.5, 0.3, 0.12);
  SpWave(L * 0.3, -L * 0.45, 0.0, W, H, 0.0, H * 0.25, 0.0, 8);
  SpBody(Pt);
  { long cou souple, petite tete }
  F := SwS(90.0) * 0.3;
  If Nessie And (AnF = F_IDLE) Then
  Begin
    Nx := L * 0.65; Ny := 2.6;
  End
  Else If AnF = F_EAT Then
  Begin
    Nx := L * 0.75; Ny := -0.9;
  End
  Else
  Begin
    Nx := L * 0.9; Ny := 0.9;
  End;
  Curve(L * 0.3, 0.1, 0.0, L * 0.6, 0.2 + Ny * 0.2, F, Nx, Ny, F * 1.5, H * 0.5, H * 0.22, 8, Pt);
  FPush; FMove(Nx, Ny, F * 1.5);
  If Ny > 1.5 Then FPitch(-30.0);
  Ell(0.12, 0.0, 0.0, H * 0.45, H * 0.28, H * 0.28, Pt);
  Seg(0.2, -0.04, 0.0, 0.2 + H * 0.6, -0.08, 0.0, H * 0.16, H * 0.13, Pt);
  Eyes(0.18, H * 0.12, H * 0.2, H * 0.06, P_EYEAMB);
  FPop;
  { quatre nageoires qui battent }
  F := SwS(0.0) * 0.6;
  Fin(L * 0.18, -H * 0.35, W * 0.8, -0.3, F, 1.0, L * 0.3, L * 0.07, H * 0.1, Pt);
  Fin(L * 0.18, -H * 0.35, -W * 0.8, -0.3, F, -1.0, L * 0.3, L * 0.07, H * 0.1, Pt);
  Fin(-L * 0.2, -H * 0.3, W * 0.7, -0.5, -F, 1.0, L * 0.25, L * 0.06, H * 0.1, Pt);
  Fin(-L * 0.2, -H * 0.3, -W * 0.7, -0.5, -F, -1.0, L * 0.25, L * 0.06, H * 0.1, Pt);
  If Nessie Then
  Begin
    { bosses sur le dos }
    Sph(L * 0.05, H * 0.75, 0.0, H * 0.4, Pt);
    Sph(-L * 0.2, H * 0.7, 0.0, H * 0.35, Pt);
  End;
  FPop;
End;

{ ==================================================================== }
{ Personnages (style dessin anime : grosse tete ronde, contour noir)    }
{ ==================================================================== }
{ K : 0 visiteur, 1 visiteuse, 2 enfant, 3 gardien, 4 employe
  d'entretien, 5 guide, 6 soigneur marin. Images : 0 a 3 marche, 4 repos,
  5 action (nourrir, balayer, manger une glace, parler), 6 assis.
  Les visiteurs sont dessines avec les rampes rouge (chemise), bleue
  (pantalon), brune (cheveux) ; on les remplace au dessin pour varier. }

Const
  PK_MAN = 0; PK_WOMAN = 1; PK_CHILD = 2; PK_KEEPER = 3; PK_CLEANER = 4; PK_GUIDE = 5; PK_MARINE = 6;
  NPK = 7;

Procedure ModelPerson(K : LongInt);
Var S, Hh, Hr, Tw, Leg, Arm, Sw, Sa, Lx, Ly, Bx, Hy, Sit : Real;
  I : LongInt; Ps, Pp, Pa, Pf, Ph : LongInt;
Begin
  { proportions }
  S := 1.0;
  If K = PK_CHILD Then S := 0.68;
  Hr := 0.3 * S;
  If K = PK_CHILD Then Hr := 0.25;
  Leg := 0.62 * S; Tw := 0.19 * S; Arm := 0.5 * S;
  Sit := 0.0;
  If AnF = F_SLEEP Then Sit := 1.0;
  Ps := P_TSHIRT; Pp := P_TPANTS; Pa := P_TSKIN; Pf := P_TSHOE; Ph := P_THAIR;
  Case K Of
    PK_KEEPER : Begin Ps := P_TKHAKI; Pp := P_TKHAKI; Pa := P_TSKIN; End;
    PK_CLEANER : Begin Ps := P_TBLUE; Pp := P_TBLUE; End;
    PK_GUIDE : Begin Ps := P_TBRIGHT; Pp := P_TKHAKI; End;
    PK_MARINE : Begin Ps := P_TWET; Pp := P_TWET; Pa := P_TWET; Pf := P_TWET; End;
  End;
  Sw := SwS(0.0);
  Hy := Leg + 0.04 * S - Sit * (Leg - 0.42 * S);
  If Walking Then Hy := Hy + AbsR(SwC(0.0)) * 0.03 * S;
  { jambes (ou assis : cuisses a l'horizontale) }
  For I := 0 To 1 Do
  Begin
    If I = 0 Then Lx := 1.0 Else Lx := -1.0;
    If Sit > 0.5 Then
    Begin
      Limb(0.0, Hy, Lx * 0.09 * S, 0.08 * S, 0.36 * S, Hy, Lx * 0.09 * S, 0.075 * S, Pp);
      Limb(0.36 * S, Hy, Lx * 0.09 * S, 0.07 * S, 0.38 * S, 0.06, Lx * 0.09 * S, 0.06 * S, Pp);
      Ell(0.44 * S, 0.04, Lx * 0.09 * S, 0.1 * S, 0.05, 0.065 * S, Pf);
    End
    Else
    Begin
      Sa := Sw * 28.0 * Lx;
      Bx := Sin(Rad(Sa)) * Leg; Ly := LiftOf(Ord(I = 1) * 180.0) * 0.06 * S;
      If (K = PK_WOMAN) Then
        Limb(0.0, Hy - 0.25 * S, Lx * 0.08 * S, 0.055 * S, Bx * 0.95, 0.08 + Ly, Lx * 0.08 * S, 0.05 * S, P_TSKIN)
      Else
        Limb(0.0, Hy, Lx * 0.09 * S, 0.08 * S, Bx * 0.95, 0.08 + Ly, Lx * 0.09 * S, 0.065 * S, Pp);
      Ell(Bx + 0.06 * S, 0.045 + Ly, Lx * 0.09 * S, 0.12 * S, 0.055 * S, 0.07 * S, Pf);
    End;
  End;
  { tronc ; la visiteuse porte une robe }
  If K = PK_WOMAN Then
  Begin
    Tube(0.0, Hy - 0.3 * S, 0.0, 0.23 * S, 0.0, Hy + 0.2 * S, 0.0, 0.15 * S, Ps);
    Ell(0.0, Hy + 0.28 * S, 0.0, 0.15 * S, 0.17 * S, 0.19 * S, Ps);
  End
  Else
  Begin
    Ell(0.0, Hy + 0.05 * S, 0.0, 0.15 * S, 0.12 * S, 0.19 * S, Pp);
    Tube(0.0, Hy + 0.05 * S, 0.0, Tw, 0.0, Hy + 0.38 * S, 0.0, Tw * 1.05, Ps);
    Ell(0.0, Hy + 0.4 * S, 0.0, 0.15 * S, 0.1 * S, Tw * 1.05, Ps);
  End;
  { bras : balancement ou action }
  For I := 0 To 1 Do
  Begin
    If I = 0 Then Lx := 1.0 Else Lx := -1.0;
    Sa := -Sw * 30.0 * Lx;
    If AnF = F_EAT Then
    Begin
      If I = 0 Then Sa := 70.0 Else Sa := 10.0;
    End;
    If (K = PK_GUIDE) And (I = 0) And Not Walking Then Sa := 80.0;
    If (K = PK_CLEANER) And (AnF = F_EAT) Then Sa := 40.0 + Sw * 10.0;
    Bx := Sin(Rad(Sa)) * Arm; Ly := Hy + 0.4 * S - Cos(Rad(Sa)) * Arm;
    Limb(0.0, Hy + 0.38 * S, Lx * (Tw + 0.06 * S), 0.055 * S, Bx * 0.5, (Hy + 0.38 * S + Ly) * 0.5 + 0.02, Lx * (Tw + 0.09 * S),
         0.05 * S, Ps);
    Limb(Bx * 0.5, (Hy + 0.38 * S + Ly) * 0.5 + 0.02, Lx * (Tw + 0.09 * S), 0.045 * S, Bx, Ly, Lx * (Tw + 0.08 * S), 0.045 * S, Pa);
    Sph(Bx, Ly, Lx * (Tw + 0.08 * S), 0.06 * S, Pa);
    { objets tenus }
    If I = 0 Then
    Begin
      Case K Of
        PK_KEEPER :
          Begin
            { seau de nourriture }
            Cyl(Bx, Ly - 0.18, Lx * (Tw + 0.12), 0.09, 0.11, 0.1, P_TMETAL);
            Ell(Bx, Ly - 0.08, Lx * (Tw + 0.12), 0.09, 0.03, 0.09, P_TBROWN);
          End;
        PK_GUIDE :
          If Not Walking Then
          Begin
            Tube(Bx, Ly, Lx * (Tw + 0.08), 0.04, Bx + 0.25, Ly + 0.05, Lx * (Tw + 0.08), 0.1, P_TWHITE);
          End;
        PK_CLEANER :
          Begin
            { balai }
            Tube(Bx - 0.3, Ly + 0.4, Lx * (Tw + 0.1), 0.02, Bx + 0.35, 0.05, Lx * (Tw + 0.1), 0.02, P_TBROWN);
            Box(Bx + 0.38, 0.05, Lx * (Tw + 0.1), 0.05, 0.05, 0.15, P_TYELLOW);
          End;
        PK_MAN, PK_WOMAN, PK_CHILD :
          If AnF = F_EAT Then
          Begin
            { cornet de glace }
            Tube(Bx + 0.02, Ly - 0.06, Lx * (Tw + 0.08), 0.01, Bx + 0.02, Ly + 0.08, Lx * (Tw + 0.08), 0.045, P_TBROWN);
            Sph(Bx + 0.02, Ly + 0.12, Lx * (Tw + 0.08), 0.055, P_TCHEEK);
          End;
      End;
    End;
  End;
  { tete ronde, gros yeux, nez, bouche souriante, joues roses }
  FPush; FMove(0.0, Hy + 0.5 * S + Hr * 0.9, 0.0);
  If Walking Then FRoll(Sw * 4.0);
  Sph(0.0, 0.0, 0.0, Hr, Pa);
  If K <> PK_MARINE Then
  Begin
    Ell(Hr * 0.8, Hr * 0.12, Hr * 0.33, Hr * 0.12, Hr * 0.24, Hr * 0.16, P_TWHITE);
    Ell(Hr * 0.8, Hr * 0.12, -Hr * 0.33, Hr * 0.12, Hr * 0.24, Hr * 0.16, P_TWHITE);
    Sph(Hr * 0.9, Hr * 0.1, Hr * 0.33, Hr * 0.1, P_TEYE);
    Sph(Hr * 0.9, Hr * 0.1, -Hr * 0.33, Hr * 0.1, P_TEYE);
    Sph(Hr * 1.0, -Hr * 0.12, 0.0, Hr * 0.16, Pa);
    Ell(Hr * 0.82, -Hr * 0.45, 0.0, Hr * 0.1, Hr * 0.07, Hr * 0.3, P_TMOUTH);
    Sph(Hr * 0.72, -Hr * 0.22, Hr * 0.58, Hr * 0.12, P_TCHEEK);
    Sph(Hr * 0.72, -Hr * 0.22, -Hr * 0.58, Hr * 0.12, P_TCHEEK);
    Sph(0.0, 0.0, Hr * 0.98, Hr * 0.17, Pa); Sph(0.0, 0.0, -Hr * 0.98, Hr * 0.17, Pa);
  End
  Else
  Begin
    { masque de plongee releve et visage }
    Ell(Hr * 0.75, -Hr * 0.1, 0.0, Hr * 0.3, Hr * 0.55, Hr * 0.7, P_TSKIN);
    Sph(Hr * 0.95, 0.0, Hr * 0.25, Hr * 0.09, P_TEYE); Sph(Hr * 0.95, 0.0, -Hr * 0.25, Hr * 0.09, P_TEYE);
    Ell(Hr * 0.95, -Hr * 0.4, 0.0, Hr * 0.06, Hr * 0.05, Hr * 0.2, P_TMOUTH);
    Ell(Hr * 0.1, Hr * 0.75, 0.0, Hr * 0.5, Hr * 0.2, Hr * 0.8, P_TYELLOW);
  End;
  { coiffures et chapeaux }
  Case K Of
    PK_MAN : Ell(-Hr * 0.15, Hr * 0.4, 0.0, Hr * 0.85, Hr * 0.65, Hr * 0.98, Ph);
    PK_WOMAN :
      Begin
        Ell(-Hr * 0.15, Hr * 0.35, 0.0, Hr * 0.9, Hr * 0.72, Hr * 1.04, Ph);
        Ell(-Hr * 0.55, -Hr * 0.45, 0.0, Hr * 0.5, Hr * 0.8, Hr * 0.95, Ph);
      End;
    PK_CHILD :
      Begin
        { casquette }
        Ell(0.0, Hr * 0.5, 0.0, Hr * 0.9, Hr * 0.55, Hr * 0.92, P_TYELLOW);
        Ell(Hr * 0.75, Hr * 0.48, 0.0, Hr * 0.5, Hr * 0.06, Hr * 0.55, P_TYELLOW);
      End;
    PK_KEEPER :
      Begin
        { chapeau de brousse }
        Cyl(0.0, Hr * 0.55, 0.0, Hr * 1.55, Hr * 1.5, Hr * 0.06, P_TKHAKI);
        Cyl(0.0, Hr * 0.85, 0.0, Hr * 0.85, Hr * 0.7, Hr * 0.3, P_TKHAKI);
        Cyl(0.0, Hr * 0.65, 0.0, Hr * 0.88, Hr * 0.88, Hr * 0.08, P_TBROWN);
      End;
    PK_CLEANER :
      Begin
        Ell(0.0, Hr * 0.5, 0.0, Hr * 0.9, Hr * 0.55, Hr * 0.92, P_TBLUE);
        Ell(Hr * 0.75, Hr * 0.48, 0.0, Hr * 0.5, Hr * 0.06, Hr * 0.55, P_TBLUE);
      End;
    PK_GUIDE :
      Begin
        Ell(-Hr * 0.15, Hr * 0.4, 0.0, Hr * 0.85, Hr * 0.65, Hr * 0.98, Ph);
        Cyl(0.0, Hr * 0.75, 0.0, Hr * 0.95, Hr * 0.95, Hr * 0.12, P_TRED);
      End;
  End;
  FPop;
  If K = PK_GUIDE Then
  Begin
    { badge et sacoche }
    Sph(Tw * 0.95, Hy + 0.32 * S, -0.08, 0.04, P_TYELLOW);
  End;
  If K = PK_MARINE Then
  Begin
    { palmes a la ceinture }
    Ell(-Tw * 0.9, Hy + 0.15, 0.12, 0.05, 0.18, 0.08, P_TYELLOW);
  End;
End;

{ poubelle a roulettes de l'employe d'entretien (dessinee a part) }
Procedure ModelCart;
Begin
  Box(0.0, 0.42, 0.0, 0.25, 0.3, 0.22, P_TGREEN);
  Box(0.0, 0.75, 0.0, 0.27, 0.04, 0.24, P_TDARK);
  FPush; FMove(-0.22, 0.08, 0.26); FPitch(0.0);
  Sph(0.0, 0.0, 0.0, 0.08, P_TDARK);
  FPop;
  Sph(-0.22, 0.08, -0.26, 0.08, P_TDARK);
  Tube(-0.25, 0.7, 0.0, 0.02, -0.4, 0.95, 0.0, 0.02, P_TMETAL);
End;

{ ==================================================================== }
{ Objets du zoo : plantes, rochers, abris, jouets, installations        }
{ ==================================================================== }
{ Les objets sont construits en metres sur une case de 1,5 m (de -0,75
  a +0,75 en x et en z), la facade vers +x. Ils sont rendus une fois par
  zoom dans deux directions (les deux autres sont des miroirs). }

Const
  { plantes }
  O_OAK = 0; O_ACACIA = 1; O_PALM = 2; O_BAMBOO = 3; O_PINE = 4; O_BIRCH = 5; O_CACTUS = 6; O_FERN = 7;
  O_BUSH = 8; O_BAOBAB = 9; O_TALLGR = 10; O_REED = 11; O_JUNGLE = 12;
  { rochers }
  O_ROCK = 13; O_BOULDER = 14; O_ICEROCK = 15;
  { abris, jouets, nourriture }
  O_HUT = 16; O_CAVE = 17; O_SHADE = 18; O_BALL = 19; O_LOG = 20; O_TIRE = 21; O_CLIMB = 22; O_TROUGH = 23;
  { installations pour les visiteurs }
  O_TOILET = 24; O_DRINKS = 25; O_ICECR = 26; O_HOTDOG = 27; O_SOUVEN = 28; O_BALLOON = 29; O_RESTAU = 30;
  O_BENCH = 31; O_BIN = 32; O_FOUNT = 33; O_PICNIC = 34; O_INFO = 35; O_VIEW = 36; O_PLAY = 37; O_STATUE = 38;
  O_LAMP = 39; O_ENTRY = 40; O_TUNNEL = 41; O_DSWIM = 42; O_FLOWERS = 43; O_STAFF = 44; O_ICEBERG = 45;
  NOBJ = 46;

{ arbre generique : tronc, branches et masses de feuillage }
Procedure TreeCrown(X, Y, Z, R : Real; Pat : LongInt);
Begin
  Sph(X, Y, Z, R, Pat);
  Sph(X + R * 0.55, Y - R * 0.25, Z + R * 0.3, R * 0.72, Pat);
  Sph(X - R * 0.5, Y - R * 0.2, Z - R * 0.4, R * 0.7, Pat);
  Sph(X - R * 0.2, Y + R * 0.4, Z + R * 0.5, R * 0.65, Pat);
  Sph(X + R * 0.3, Y + R * 0.35, Z - R * 0.45, R * 0.6, Pat);
End;

Procedure ModelObj(T : LongInt);
Var K : LongInt; A, X, Z, R : Real;
Begin
  Case T Of
    O_OAK :
      Begin
        Tube(0.0, 0.0, 0.0, 0.22, 0.0, 2.2, 0.0, 0.14, P_BARK);
        Tube(0.0, 1.8, 0.0, 0.1, 0.6, 2.6, 0.3, 0.05, P_BARK);
        Tube(0.0, 1.9, 0.0, 0.1, -0.5, 2.7, -0.3, 0.05, P_BARK);
        TreeCrown(0.0, 3.3, 0.0, 1.25, P_LEAF);
      End;
    O_ACACIA :
      Begin
        Tube(0.0, 0.0, 0.0, 0.14, 0.2, 1.8, 0.0, 0.09, P_BARK);
        Tube(0.2, 1.7, 0.0, 0.08, 1.0, 2.9, 0.4, 0.04, P_BARK);
        Tube(0.2, 1.7, 0.0, 0.08, -0.7, 2.8, -0.3, 0.04, P_BARK);
        Ell(0.2, 3.05, 0.0, 1.9, 0.38, 1.6, P_LEAF);
        Ell(0.6, 3.25, 0.3, 1.0, 0.3, 0.9, P_LEAF);
      End;
    O_PALM :
      Begin
        Curve(0.0, 0.0, 0.0, 0.5, 2.0, 0.0, 0.2, 3.8, 0.1, 0.16, 0.11, 6, P_BARK);
        For K := 0 To 6 Do
        Begin
          A := Rad(K * 51.0);
          Curve(0.2, 3.85, 0.1, 0.2 + Cos(A) * 1.0, 4.3, 0.1 + Sin(A) * 1.0, 0.2 + Cos(A) * 1.8, 3.2, 0.1 + Sin(A) * 1.8,
                0.16, 0.04, 4, P_PALMLEAF);
        End;
        Sph(0.25, 3.7, 0.15, 0.13, P_DKBROWN); Sph(0.1, 3.7, 0.0, 0.13, P_DKBROWN);
      End;
    O_BAMBOO :
      For K := 0 To 6 Do
      Begin
        X := (HashR(K, 1, 0, 3) - 0.5) * 0.9; Z := (HashR(K, 2, 0, 3) - 0.5) * 0.9;
        R := 2.6 + HashR(K, 3, 0, 3) * 1.6;
        Tube(X, 0.0, Z, 0.05, X + 0.15, R, Z, 0.035, P_BAMBOO);
        Ell(X + 0.25, R - 0.3, Z, 0.35, 0.08, 0.15, P_LEAF);
        Ell(X - 0.1, R - 0.7, Z + 0.1, 0.3, 0.07, 0.15, P_LEAF);
      End;
    O_PINE :
      Begin
        Tube(0.0, 0.0, 0.0, 0.16, 0.0, 1.0, 0.0, 0.12, P_BARK);
        Cyl(0.0, 0.8, 0.0, 1.2, 0.5, 1.4, P_CONIFER);
        Cyl(0.0, 2.0, 0.0, 0.95, 0.3, 1.3, P_CONIFER);
        Cyl(0.0, 3.1, 0.0, 0.7, 0.02, 1.4, P_CONIFER);
      End;
    O_BIRCH :
      Begin
        Tube(0.0, 0.0, 0.0, 0.12, 0.1, 3.0, 0.0, 0.07, P_BIRCH);
        Ell(0.1, 3.1, 0.0, 0.8, 1.3, 0.8, P_LEAF);
        Ell(0.3, 2.4, 0.2, 0.6, 0.8, 0.6, P_LEAF);
      End;
    O_CACTUS :
      Begin
        Tube(0.0, 0.0, 0.0, 0.2, 0.0, 2.2, 0.0, 0.18, P_CACTUS); Sph(0.0, 2.2, 0.0, 0.18, P_CACTUS);
        Tube(0.0, 1.0, 0.0, 0.12, 0.55, 1.1, 0.0, 0.11, P_CACTUS);
        Tube(0.55, 1.05, 0.0, 0.11, 0.55, 1.75, 0.0, 0.1, P_CACTUS); Sph(0.55, 1.75, 0.0, 0.1, P_CACTUS);
        Tube(0.0, 1.3, 0.0, 0.11, -0.45, 1.35, 0.1, 0.1, P_CACTUS);
        Tube(-0.45, 1.3, 0.1, 0.1, -0.45, 1.9, 0.1, 0.09, P_CACTUS); Sph(-0.45, 1.9, 0.1, 0.09, P_CACTUS);
        Sph(0.0, 2.38, 0.0, 0.07, P_FLOWER);
      End;
    O_FERN :
      For K := 0 To 7 Do
      Begin
        A := Rad(K * 45.0 + 10.0);
        Curve(0.0, 0.1, 0.0, Cos(A) * 0.6, 1.0, Sin(A) * 0.6, Cos(A) * 1.0, 0.4, Sin(A) * 1.0, 0.12, 0.03, 4, P_FERN);
      End;
    O_BUSH :
      Begin
        Sph(0.0, 0.5, 0.0, 0.6, P_FOLI);
        Sph(0.35, 0.45, 0.3, 0.45, P_FOLI);
        Sph(-0.35, 0.4, -0.25, 0.45, P_FOLI);
        For K := 0 To 6 Do
          Sph((HashR(K, 4, 0, 5) - 0.5) * 1.0, 0.5 + HashR(K, 5, 0, 5) * 0.5, (HashR(K, 6, 0, 5) - 0.5) * 1.0, 0.09, P_FLOWER);
      End;
    O_BAOBAB :
      Begin
        Tube(0.0, 0.0, 0.0, 0.75, 0.0, 2.6, 0.0, 0.5, P_BARK);
        For K := 0 To 4 Do
        Begin
          A := Rad(K * 72.0);
          Tube(0.0, 2.5, 0.0, 0.18, Cos(A) * 0.9, 3.3, Sin(A) * 0.9, 0.06, P_BARK);
          Sph(Cos(A) * 0.95, 3.4, Sin(A) * 0.95, 0.35, P_LEAF);
        End;
      End;
    O_TALLGR :
      For K := 0 To 14 Do
      Begin
        X := (HashR(K, 7, 0, 5) - 0.5) * 1.2; Z := (HashR(K, 8, 0, 5) - 0.5) * 1.2;
        Tube(X, 0.0, Z, 0.04, X + (HashR(K, 9, 0, 5) - 0.5) * 0.4, 0.6 + HashR(K, 1, 1, 5) * 0.5, Z, 0.005, P_SAVAN);
      End;
    O_REED :
      For K := 0 To 11 Do
      Begin
        X := (HashR(K, 7, 1, 5) - 0.5) * 1.1; Z := (HashR(K, 8, 1, 5) - 0.5) * 1.1;
        R := 1.1 + HashR(K, 9, 1, 5) * 0.7;
        Tube(X, 0.0, Z, 0.025, X + 0.1, R, Z, 0.012, P_OLIVE);
        If (K And 1) = 0 Then Ell(X + 0.1, R + 0.1, Z, 0.04, 0.15, 0.04, P_DKBROWN);
      End;
    O_JUNGLE :
      Begin
        Tube(0.0, 0.0, 0.0, 0.3, 0.1, 4.0, 0.0, 0.16, P_BARK);
        Tube(0.0, 0.0, 0.0, 0.35, 0.45, 0.0, 0.3, 0.1, P_BARK);
        Tube(0.0, 0.0, 0.0, 0.35, -0.4, 0.0, -0.3, 0.1, P_BARK);
        TreeCrown(0.1, 4.4, 0.0, 1.0, P_FOLI);
        Curve(0.6, 4.0, 0.3, 0.9, 2.5, 0.5, 0.8, 1.2, 0.6, 0.03, 0.02, 4, P_LEAF);
      End;
    O_ROCK :
      Begin
        Ell(0.0, 0.2, 0.0, 0.55, 0.42, 0.45, P_STONE);
        Ell(0.35, 0.15, 0.25, 0.3, 0.25, 0.28, P_STONE);
      End;
    O_BOULDER :
      Begin
        Ell(0.0, 0.5, 0.0, 0.75, 0.85, 0.7, P_STONE);
        Ell(0.3, 0.9, 0.2, 0.5, 0.55, 0.5, P_STONE);
        Ell(-0.35, 0.3, -0.35, 0.45, 0.4, 0.4, P_STONE);
      End;
    O_ICEROCK, O_ICEBERG :
      Begin
        Box(0.0, 0.45, 0.0, 0.6, 0.45, 0.55, P_ICE);
        Ell(0.0, 0.9, 0.0, 0.62, 0.3, 0.57, P_SNOWCAP);
        If T = O_ICEBERG Then Box(0.3, 1.1, 0.2, 0.3, 0.5, 0.25, P_ICE);
      End;
    O_HUT :
      Begin
        For K := 0 To 3 Do
        Begin
          X := 0.6 * (1 - 2 * (K And 1)); Z := 0.6 * (1 - 2 * ((K Shr 1) And 1));
          Tube(X, 0.0, Z, 0.07, X, 1.5, Z, 0.06, P_WOOD);
        End;
        Box(0.0, 0.6, -0.6, 0.65, 0.6, 0.05, P_WOOD);
        Cyl(0.0, 1.5, 0.0, 1.05, 0.1, 0.75, P_THATCH);
      End;
    O_CAVE :
      Begin
        Ell(0.0, 0.6, 0.0, 0.8, 0.95, 0.75, P_STONE);
        Ell(-0.3, 0.9, 0.3, 0.6, 0.7, 0.5, P_STONE);
        Ell(0.65, 0.35, 0.0, 0.12, 0.42, 0.35, P_BLACK);
      End;
    O_SHADE :
      Begin
        Tube(0.6, 0.0, 0.6, 0.05, 0.6, 1.9, 0.6, 0.05, P_WOOD);
        Tube(-0.6, 0.0, -0.6, 0.05, -0.6, 1.6, -0.6, 0.05, P_WOOD);
        Tube(0.6, 0.0, -0.6, 0.05, 0.6, 1.9, -0.6, 0.05, P_WOOD);
        Tube(-0.6, 0.0, 0.6, 0.05, -0.6, 1.6, 0.6, 0.05, P_WOOD);
        FPush; FMove(0.0, 1.78, 0.0); FRoll(0.0); FPitch(11.0);
        Box(0.0, 0.0, 0.0, 0.75, 0.04, 0.75, P_CANVAS);
        FPop;
      End;
    O_BALL :
      Begin
        Sph(0.0, 0.42, 0.0, 0.4, P_TOY);
      End;
    O_LOG :
      Begin
        FPush; FMove(0.0, 0.25, 0.0);
        Tube(-0.7, 0.0, -0.1, 0.24, 0.7, 0.0, 0.1, 0.22, P_BARK);
        FPop;
        Tube(0.2, 0.35, 0.05, 0.06, 0.35, 0.75, 0.15, 0.03, P_BARK);
      End;
    O_TIRE :
      Begin
        Tube(-0.6, 0.0, 0.0, 0.07, -0.6, 2.0, 0.0, 0.06, P_WOOD);
        Tube(0.6, 0.0, 0.0, 0.07, 0.6, 2.0, 0.0, 0.06, P_WOOD);
        Tube(-0.7, 2.0, 0.0, 0.06, 0.7, 2.0, 0.0, 0.06, P_WOOD);
        Tube(0.0, 2.0, 0.0, 0.01, 0.0, 0.85, 0.0, 0.01, P_DKGRAY);
        FPush; FMove(0.0, 0.62, 0.0); FPitch(90.0);
        For K := 0 To 9 Do
        Begin
          A := Rad(K * 36.0);
          Sph(Cos(A) * 0.24, 0.0, Sin(A) * 0.24, 0.1, P_BLACK);
        End;
        FPop;
      End;
    O_CLIMB :
      Begin
        For K := 0 To 2 Do
        Begin
          Tube(-0.6 + K * 0.6, 0.0, -0.5, 0.06, -0.6 + K * 0.6, 2.3, -0.5, 0.05, P_WOOD);
          Tube(-0.6 + K * 0.6, 0.0, 0.5, 0.06, -0.6 + K * 0.6, 2.3, 0.5, 0.05, P_WOOD);
          Tube(-0.6 + K * 0.6, 0.8 + K * 0.6, -0.5, 0.04, -0.6 + K * 0.6, 0.8 + K * 0.6, 0.5, 0.04, P_WOOD);
        End;
        Box(0.0, 2.3, 0.0, 0.7, 0.05, 0.55, P_WOOD);
        Curve(-0.6, 2.25, 0.0, 0.0, 1.4, 0.2, 0.6, 2.25, 0.0, 0.025, 0.025, 5, P_CANVAS);
      End;
    O_TROUGH :
      Begin
        Box(0.0, 0.3, 0.0, 0.6, 0.3, 0.35, P_WOOD);
        Ell(0.0, 0.62, 0.0, 0.52, 0.1, 0.28, P_GRASS);
        Sph(0.25, 0.68, 0.05, 0.1, P_RED); Sph(-0.2, 0.68, -0.08, 0.1, P_ORANGE);
      End;
    O_TOILET :
      Begin
        Box(0.0, 1.05, 0.0, 0.72, 1.05, 0.7, P_BRICK);
        FPush; FMove(0.0, 2.1, 0.0); FPitch(0.0);
        Box(0.0, 0.08, 0.0, 0.8, 0.08, 0.78, P_ROOF);
        FPop;
        Box(0.73, 0.75, 0.28, 0.02, 0.72, 0.22, P_WOOD);
        Box(0.73, 0.75, -0.28, 0.02, 0.72, 0.22, P_WOOD);
        Box(0.74, 1.7, 0.0, 0.02, 0.18, 0.3, P_SIGN);
      End;
    O_DRINKS, O_ICECR, O_HOTDOG, O_SOUVEN :
      Begin
        { kiosque : comptoir, auvent raye, enseigne en forme du produit }
        Box(0.0, 0.55, 0.0, 0.62, 0.55, 0.62, P_WOOD);
        Box(0.63, 0.95, 0.0, 0.02, 0.15, 0.5, P_BLACK);
        Tube(0.6, 1.1, 0.6, 0.04, 0.6, 1.95, 0.6, 0.04, P_WOOD);
        Tube(0.6, 1.1, -0.6, 0.04, 0.6, 1.95, -0.6, 0.04, P_WOOD);
        Tube(-0.6, 1.1, 0.6, 0.04, -0.6, 1.95, 0.6, 0.04, P_WOOD);
        Tube(-0.6, 1.1, -0.6, 0.04, -0.6, 1.95, -0.6, 0.04, P_WOOD);
        FPush; FMove(0.15, 2.05, 0.0); FPitch(-14.0);
        Box(0.0, 0.0, 0.0, 0.9, 0.06, 0.78, P_STRIPEAWN);
        FPop;
        Case T Of
          O_DRINKS :
            Begin
              Cyl(0.0, 2.25, 0.0, 0.22, 0.28, 0.45, P_RED); Tube(0.05, 2.9, 0.0, 0.025, 0.15, 3.2, 0.0, 0.025, P_WHITE);
            End;
          O_ICECR :
            Begin
              Tube(0.0, 2.15, 0.0, 0.02, 0.0, 2.65, 0.0, 0.2, P_CREAM); Sph(0.0, 2.8, 0.0, 0.24, P_PINK);
              Sph(0.0, 3.05, 0.0, 0.16, P_WHITE);
            End;
          O_HOTDOG :
            Begin
              Ell(0.0, 2.4, 0.0, 0.18, 0.15, 0.5, P_CREAM); Ell(0.0, 2.5, 0.0, 0.1, 0.1, 0.6, P_REDBR);
              Ell(0.0, 2.58, 0.0, 0.04, 0.02, 0.45, P_YELLOW);
            End;
        Else
          Begin
            Box(0.0, 2.5, 0.0, 0.08, 0.3, 0.35, P_SIGN);
            Sph(0.0, 2.95, 0.0, 0.2, P_GOLD);
          End;
        End;
      End;
    O_BALLOON :
      Begin
        Box(0.0, 0.45, 0.0, 0.4, 0.45, 0.4, P_STRIPEAWN);
        For K := 0 To 5 Do
        Begin
          A := Rad(K * 60.0);
          X := Cos(A) * 0.35; Z := Sin(A) * 0.35;
          Tube(0.0, 0.9, 0.0, 0.006, X, 2.2 + (K Mod 3) * 0.25, Z, 0.006, P_WHITE);
          Case K Mod 4 Of
            0 : Ell(X, 2.45 + (K Mod 3) * 0.25, Z, 0.22, 0.28, 0.22, P_RED);
            1 : Ell(X, 2.45 + (K Mod 3) * 0.25, Z, 0.22, 0.28, 0.22, P_YELLOW);
            2 : Ell(X, 2.45 + (K Mod 3) * 0.25, Z, 0.22, 0.28, 0.22, P_BLUE);
          Else Ell(X, 2.45 + (K Mod 3) * 0.25, Z, 0.22, 0.28, 0.22, P_GREEN);
          End;
        End;
      End;
    O_RESTAU :
      Begin
        Box(-0.1, 1.0, 0.0, 0.65, 1.0, 0.72, P_BRICK);
        Box(0.56, 0.75, 0.0, 0.02, 0.45, 0.45, P_GLASS);
        FPush; FMove(-0.1, 2.0, 0.0);
        Cyl(0.0, 0.0, 0.0, 1.05, 0.15, 0.9, P_ROOF);
        FPop;
        Box(0.62, 2.0, 0.0, 0.04, 0.22, 0.55, P_SIGN);
        { terrasse : parasol et table }
        Tube(0.62, 0.0, 0.5, 0.03, 0.62, 1.3, 0.5, 0.03, P_METAL);
        Cyl(0.62, 1.2, 0.5, 0.45, 0.05, 0.25, P_STRIPEAWN);
      End;
    O_BENCH :
      Begin
        Box(0.15, 0.42, 0.0, 0.2, 0.04, 0.68, P_WOOD);
        Box(-0.08, 0.72, 0.0, 0.03, 0.18, 0.68, P_WOOD);
        Box(0.15, 0.2, 0.55, 0.18, 0.2, 0.04, P_METAL);
        Box(0.15, 0.2, -0.55, 0.18, 0.2, 0.04, P_METAL);
      End;
    O_BIN :
      Begin
        Cyl(0.0, 0.0, 0.0, 0.25, 0.28, 0.85, P_GREEN);
        Cyl(0.0, 0.85, 0.0, 0.3, 0.2, 0.12, P_DKGRAY);
      End;
    O_FOUNT :
      Begin
        Cyl(0.0, 0.0, 0.0, 0.72, 0.72, 0.35, P_STONE);
        Cyl(0.0, 0.3, 0.0, 0.62, 0.62, 0.06, P_WATEROBJ);
        Tube(0.0, 0.3, 0.0, 0.1, 0.0, 1.0, 0.0, 0.08, P_STONE);
        Cyl(0.0, 1.0, 0.0, 0.3, 0.38, 0.1, P_STONE);
        Ell(0.0, 1.3, 0.0, 0.08, 0.3, 0.08, P_WATEROBJ);
      End;
    O_PICNIC :
      Begin
        Box(0.0, 0.7, 0.0, 0.45, 0.04, 0.7, P_WOOD);
        Box(0.5, 0.42, 0.0, 0.12, 0.03, 0.7, P_WOOD);
        Box(-0.5, 0.42, 0.0, 0.12, 0.03, 0.7, P_WOOD);
        Box(0.0, 0.35, 0.55, 0.4, 0.35, 0.04, P_WOOD);
        Box(0.0, 0.35, -0.55, 0.4, 0.35, 0.04, P_WOOD);
        Tube(0.0, 0.7, 0.0, 0.03, 0.0, 2.0, 0.0, 0.03, P_METAL);
        Cyl(0.0, 1.85, 0.0, 0.9, 0.05, 0.3, P_STRIPEAWN);
      End;
    O_INFO :
      Begin
        Tube(0.0, 0.0, 0.0, 0.06, 0.0, 1.6, 0.0, 0.05, P_WOOD);
        FPush; FMove(0.0, 1.5, 0.0); FPitch(-20.0);
        Box(0.04, 0.0, 0.0, 0.04, 0.32, 0.45, P_SIGN);
        FPop;
        Sph(0.0, 1.95, 0.0, 0.12, P_BLUE);
      End;
    O_VIEW :
      Begin
        For K := 0 To 3 Do
        Begin
          X := 0.6 * (1 - 2 * (K And 1)); Z := 0.6 * (1 - 2 * ((K Shr 1) And 1));
          Tube(X, 0.0, Z, 0.08, X, 3.2, Z, 0.07, P_WOOD);
        End;
        Box(0.0, 2.4, 0.0, 0.75, 0.06, 0.75, P_WOOD);
        Box(0.73, 2.8, 0.0, 0.02, 0.35, 0.73, P_WOOD);
        Box(0.0, 2.8, 0.73, 0.73, 0.35, 0.02, P_WOOD);
        Cyl(0.0, 3.2, 0.0, 1.05, 0.1, 0.8, P_THATCH);
        Tube(-0.6, 0.0, 0.3, 0.05, 0.4, 2.4, 0.3, 0.05, P_WOOD);
      End;
    O_PLAY :
      Begin
        { toboggan, balancoire }
        Box(-0.4, 1.2, -0.3, 0.3, 0.04, 0.3, P_RED);
        Tube(-0.65, 0.0, -0.55, 0.04, -0.65, 1.2, -0.55, 0.04, P_YELLOW);
        Tube(-0.15, 0.0, -0.05, 0.04, -0.15, 1.2, -0.05, 0.04, P_YELLOW);
        FPush; FMove(0.2, 0.6, -0.3); FPitch(-35.0);
        Box(0.0, 0.0, 0.0, 0.75, 0.03, 0.2, P_BLUE);
        FPop;
        Tube(0.0, 0.0, 0.55, 0.04, 0.4, 1.4, 0.55, 0.04, P_RED);
        Tube(0.8, 0.0, 0.55, 0.04, 0.4, 1.4, 0.55, 0.04, P_RED);
        Box(0.4, 0.5, 0.55, 0.15, 0.03, 0.08, P_YELLOW);
      End;
    O_STATUE :
      Begin
        Box(0.0, 0.4, 0.0, 0.45, 0.4, 0.45, P_STONE);
        { statue d'elephant en bronze }
        FPush; FMove(0.0, 0.8, 0.0);
        Ell(0.0, 0.55, 0.0, 0.4, 0.3, 0.25, P_GOLD);
        Sph(0.38, 0.65, 0.0, 0.2, P_GOLD);
        Curve(0.5, 0.6, 0.0, 0.65, 0.3, 0.0, 0.6, 0.1, 0.0, 0.07, 0.04, 4, P_GOLD);
        Tube(0.25, 0.4, 0.15, 0.09, 0.25, 0.0, 0.15, 0.08, P_GOLD);
        Tube(0.25, 0.4, -0.15, 0.09, 0.25, 0.0, -0.15, 0.08, P_GOLD);
        Tube(-0.25, 0.4, 0.15, 0.09, -0.25, 0.0, 0.15, 0.08, P_GOLD);
        Tube(-0.25, 0.4, -0.15, 0.09, -0.25, 0.0, -0.15, 0.08, P_GOLD);
        Ell(0.3, 0.7, 0.2, 0.08, 0.18, 0.15, P_GOLD); Ell(0.3, 0.7, -0.2, 0.08, 0.18, 0.15, P_GOLD);
        FPop;
      End;
    O_LAMP :
      Begin
        Tube(0.0, 0.0, 0.0, 0.06, 0.0, 2.6, 0.0, 0.04, P_METAL);
        Tube(0.0, 2.55, 0.0, 0.03, 0.3, 2.65, 0.0, 0.03, P_METAL);
        Sph(0.3, 2.55, 0.0, 0.12, P_LAMPGLOW);
      End;
    O_ENTRY :
      Begin
        { portail du zoo : deux piliers, arche et enseigne }
        Box(0.0, 1.3, 0.62, 0.22, 1.3, 0.12, P_STONE);
        Box(0.0, 1.3, -0.62, 0.22, 1.3, 0.12, P_STONE);
        Box(0.0, 2.75, 0.0, 0.25, 0.25, 0.85, P_WOOD);
        Box(0.26, 2.75, 0.0, 0.02, 0.2, 0.75, P_SIGN);
        Sph(0.0, 3.25, 0.62, 0.18, P_FOLI); Sph(0.0, 3.25, -0.62, 0.18, P_FOLI);
        Sph(0.0, 2.7, 0.0, 0.0, P_FOLI);
      End;
    O_TUNNEL :
      Begin
        { tunnel de verre sous l'eau : arche transparente et sol }
        Box(0.0, 0.05, 0.0, 0.5, 0.05, 0.75, P_CONC);
        { (le tube suit l'axe z : une colonne de cases dans le bassin) }
        FPush; FMove(0.0, 0.1, 0.0); FRoll(90.0);
        Cyl(0.0, -0.75, 0.0, 0.55, 0.55, 1.5, P_GLASS);
        { armature : un arceau de metal a chaque bout du troncon }
        Cyl(0.0, -0.75, 0.0, 0.59, 0.59, 0.07, P_METAL);
        Cyl(0.0, 0.68, 0.0, 0.59, 0.59, 0.07, P_METAL);
        FPop;
      End;
    O_DSWIM :
      Begin
        { ponton de baignade avec les dauphins }
        Box(0.0, 0.25, 0.0, 0.75, 0.08, 0.6, P_WOOD);
        Tube(0.6, 0.0, 0.5, 0.05, 0.6, 0.25, 0.5, 0.05, P_WOOD);
        Tube(0.6, 0.0, -0.5, 0.05, 0.6, 0.25, -0.5, 0.05, P_WOOD);
        Tube(-0.6, 0.3, 0.55, 0.03, -0.6, 1.0, 0.55, 0.03, P_METAL);
        Tube(-0.6, 0.3, -0.55, 0.03, -0.6, 1.0, -0.55, 0.03, P_METAL);
        Tube(-0.6, 1.0, 0.55, 0.03, -0.6, 1.0, -0.55, 0.03, P_METAL);
        Box(-0.3, 0.8, 0.0, 0.02, 0.18, 0.3, P_SIGN);
        Sph(0.3, 0.45, 0.3, 0.15, P_RED);
      End;
    O_FLOWERS :
      Begin
        Box(0.0, 0.12, 0.0, 0.68, 0.12, 0.68, P_BRICK);
        Ell(0.0, 0.25, 0.0, 0.6, 0.08, 0.6, P_DIRT);
        For K := 0 To 11 Do
          Sph((HashR(K, 3, 3, 7) - 0.5) * 1.0, 0.36, (HashR(K, 4, 3, 7) - 0.5) * 1.0, 0.11, P_FLOWER);
      End;
    O_STAFF :
      Begin
        { cabane du personnel }
        Box(0.0, 0.9, 0.0, 0.7, 0.9, 0.65, P_WOOD);
        FPush; FMove(0.0, 1.8, 0.0);
        Cyl(0.0, 0.0, 0.0, 1.05, 0.08, 0.7, P_ROOF);
        FPop;
        Box(0.71, 0.65, 0.2, 0.02, 0.62, 0.22, P_DKBROWN);
        Box(0.71, 1.1, -0.3, 0.02, 0.18, 0.18, P_GLASS);
      End;
  End;
End;

{ ==================================================================== }
{ Clotures (un cote de case, le long de x)                              }
{ ==================================================================== }

Const
  FT_NONE = 0; FT_WOOD = 1; FT_IRON = 2; FT_CONC = 3; FT_MESH = 4; FT_GLASS = 5; FT_HIGH = 6;
  NFT = 7;
  FT_GATE = 16;

Procedure ModelFence(T : LongInt; Gate : Boolean);
Var K, N : LongInt; X, H : Real;
Begin
  Case T Of
    FT_WOOD :
      Begin
        If Gate Then
        Begin
          Tube(-0.72, 0.0, 0.0, 0.06, -0.72, 1.25, 0.0, 0.05, P_WOOD);
          Tube(0.72, 0.0, 0.0, 0.06, 0.72, 1.25, 0.0, 0.05, P_WOOD);
          Box(0.0, 0.5, 0.0, 0.66, 0.04, 0.025, P_WOOD);
          Box(0.0, 0.95, 0.0, 0.66, 0.04, 0.025, P_WOOD);
          FPush; FMove(0.0, 0.72, 0.0); FRoll(0.0);
          Box(0.0, 0.0, 0.0, 0.03, 0.3, 0.025, P_WOOD);
          FPop;
        End
        Else
        Begin
          Tube(-0.72, 0.0, 0.0, 0.05, -0.72, 1.1, 0.0, 0.045, P_WOOD);
          Tube(0.0, 0.0, 0.0, 0.05, 0.0, 1.1, 0.0, 0.045, P_WOOD);
          Box(0.0, 0.45, 0.0, 0.76, 0.045, 0.025, P_WOOD);
          Box(0.0, 0.9, 0.0, 0.76, 0.045, 0.025, P_WOOD);
        End;
      End;
    FT_IRON :
      Begin
        Box(0.0, 0.08, 0.0, 0.76, 0.06, 0.03, P_METAL);
        Box(0.0, 1.25, 0.0, 0.76, 0.03, 0.02, P_METAL);
        N := 7;
        If Gate Then N := 4;
        For K := 0 To N - 1 Do
        Begin
          X := -0.7 + K * 1.4 / (N - 1);
          Tube(X, 0.1, 0.0, 0.018, X, 1.45, 0.0, 0.012, P_METAL);
          Sph(X, 1.48, 0.0, 0.03, P_GOLD);
        End;
      End;
    FT_CONC :
      Begin
        If Gate Then
        Begin
          Box(-0.62, 0.8, 0.0, 0.14, 0.8, 0.12, P_CONC);
          Box(0.62, 0.8, 0.0, 0.14, 0.8, 0.12, P_CONC);
          Box(0.0, 0.7, 0.0, 0.48, 0.7, 0.03, P_METAL);
        End
        Else Box(0.0, 0.8, 0.0, 0.76, 0.8, 0.12, P_CONC);
      End;
    FT_MESH :
      Begin
        Tube(-0.72, 0.0, 0.0, 0.035, -0.72, 1.9, 0.0, 0.03, P_METAL);
        Tube(0.72, 0.0, 0.0, 0.035, 0.72, 1.9, 0.0, 0.03, P_METAL);
        Box(0.0, 0.95, 0.0, 0.72, 0.92, 0.008, P_FENCEWIRE);
        If Gate Then Box(0.0, 0.95, 0.01, 0.4, 0.85, 0.01, P_METAL);
      End;
    FT_GLASS :
      Begin
        Box(0.0, 0.08, 0.0, 0.76, 0.08, 0.06, P_CONC);
        Box(0.0, 0.85, 0.0, 0.74, 0.7, 0.02, P_GLASS);
        Box(0.0, 1.57, 0.0, 0.76, 0.03, 0.04, P_METAL);
        If Gate Then Box(0.0, 0.85, 0.03, 0.02, 0.7, 0.03, P_METAL);
      End;
    FT_HIGH :
      Begin
        H := 3.2;
        Box(0.0, 0.25, 0.0, 0.76, 0.25, 0.1, P_CONC);
        Tube(-0.7, 0.0, 0.0, 0.05, -0.7, H, 0.0, 0.045, P_METAL);
        Tube(0.7, 0.0, 0.0, 0.05, 0.7, H, 0.0, 0.045, P_METAL);
        Box(0.0, (H + 0.5) * 0.5, 0.0, 0.7, (H - 0.5) * 0.5, 0.008, P_FENCEWIRE);
        Tube(-0.7, H, 0.0, 0.03, 0.7, H, 0.0, 0.03, P_METAL);
        For K := 0 To 4 Do Tube(-0.6 + K * 0.3, H, 0.0, 0.01, -0.6 + K * 0.3, H + 0.3, 0.3, 0.01, P_METAL);
        If Gate Then Box(0.0, 1.0, 0.02, 0.45, 0.95, 0.015, P_METAL);
      End;
  End;
End;

{ ==================================================================== }
{ Donnees du jeu : terrains, especes, objets                            }
{ ==================================================================== }

Const
  { terrains }
  T_GRASS = 0; T_SAVAN = 1; T_SAND = 2; T_DIRT = 3; T_SNOW = 4; T_ROCK = 5; T_JUNGLE = 6; T_FRESH = 7;
  T_SALT = 8; T_MARSH = 9; T_PATH = 10;
  NTER = 11;
  TerName : Array[0..NTER - 1] Of String[20] = (
    'Herbe', 'Savane', 'Sable', 'Terre', 'Neige (toundra)', 'Roche', 'Jungle', 'Eau douce', 'Eau sal'#130'e',
    'Marais', 'All'#130'e');
  TerRamp : Array[0..NTER - 1] Of LongInt = (
    R_GRASS, R_SAVAN, R_SAND, R_DIRT, R_WHITE, R_ROCK, R_FOLI, R_WATER, R_SEA, R_OLIVE, R_CONC);
  TerPrice : Array[0..NTER - 1] Of LongInt = (5, 5, 5, 5, 8, 8, 8, 15, 20, 8, 12);

  { especes }
  NSP = 42;
  SP_LION = 0; SP_TIGER = 1; SP_ELEPH = 2; SP_GIRAFFE = 3; SP_ZEBRA = 4; SP_RHINO = 5; SP_HIPPO = 6;
  SP_GORILLA = 7; SP_PANDA = 8; SP_POLAR = 9; SP_PENGUIN = 10; SP_FLAMINGO = 11; SP_CROC = 12; SP_CAMEL = 13;
  SP_KANGA = 14; SP_WOLF = 15; SP_ANTEATER = 16; SP_CLOUDED = 17; SP_HYENA = 18; SP_DOLPHIN = 19; SP_ORCA = 20;
  SP_SEALION = 21; SP_SPERM = 22; SP_HUMP = 23; SP_BOWHEAD = 24; SP_SQUID = 25; SP_OCTO = 26; SP_ESEAL = 27;
  SP_SHARK = 28; SP_TUNA = 29; SP_PARA = 30; SP_APATO = 31; SP_ALLO = 32; SP_SPINO = 33; SP_IGUANO = 34;
  SP_PLESIO = 35; SP_MAMMOTH = 36; SP_TRIC = 37; SP_STEGO = 38; SP_TREX = 39; SP_UNICORN = 40; SP_NESSIE = 41;
  { personnages et chariot apres les especes (meme cache d'images) }
  CR_PEOPLE = 42; CR_CART = 49;
  NCR = 50;

  SpName : Array[0..NSP - 1] Of String[30] = (
    'Lion', 'Tigre de Sib'#130'rie', 'El'#130'phant d''Afrique', 'Girafe', 'Z'#138'bre', 'Rhinoc'#130'ros blanc',
    'Hippopotame', 'Gorille', 'Panda g'#130'ant', 'Ours polaire', 'Manchot', 'Flamant rose', 'Crocodile du Nil',
    'Chameau de Bactriane', 'Kangourou roux', 'Loup gris', 'Fourmilier g'#130'ant', 'Panth'#138're n'#130'buleuse',
    'Hy'#138'ne tachet'#130'e', 'Dauphin', 'Orque', 'Otarie', 'Cachalot', 'Baleine '#133' bosse', 'Baleine bor'#130'ale',
    'Calmar g'#130'ant', 'Pieuvre du Pacifique', 'El'#130'phant de mer', 'Requin-tigre', 'Thon rouge',
    'Parasaurolophus', 'Apatosaurus', 'Allosaurus', 'Spinosaurus', 'Iguanodon', 'Pl'#130'siosaure',
    'Mammouth laineux', 'Tric'#130'ratops', 'St'#130'gosaure', 'Tyrannosaure', 'Licorne', 'Monstre du loch Ness');
  { habitat : 0 terrestre, 1 aquatique, 2 amphibie }
  SpKind : Array[0..NSP - 1] Of Byte = (
    0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 2, 0, 2, 0, 0, 0, 0, 0, 0, 1, 1, 2, 1, 1, 1, 1, 1, 2, 1, 1,
    0, 0, 0, 2, 0, 1, 0, 0, 0, 0, 0, 1);
  { terrain prefere et terrain secondaire }
  SpBio1 : Array[0..NSP - 1] Of Byte = (
    T_SAVAN, T_SNOW, T_SAVAN, T_SAVAN, T_SAVAN, T_SAVAN, T_FRESH, T_JUNGLE, T_GRASS, T_SNOW, T_SNOW, T_MARSH,
    T_MARSH, T_SAND, T_DIRT, T_GRASS, T_GRASS, T_JUNGLE, T_SAVAN, T_SALT, T_SALT, T_SALT, T_SALT, T_SALT, T_SALT,
    T_SALT, T_SALT, T_SALT, T_SALT, T_SALT, T_MARSH, T_GRASS, T_DIRT, T_MARSH, T_GRASS, T_SALT, T_SNOW, T_GRASS,
    T_GRASS, T_DIRT, T_GRASS, T_FRESH);
  SpBio2 : Array[0..NSP - 1] Of Byte = (
    T_SAND, T_GRASS, T_DIRT, T_GRASS, T_GRASS, T_DIRT, T_MARSH, T_GRASS, T_JUNGLE, T_SALT, T_SALT, T_FRESH,
    T_FRESH, T_ROCK, T_SAVAN, T_SNOW, T_SAVAN, T_GRASS, T_DIRT, T_SALT, T_SALT, T_SAND, T_SALT, T_SALT, T_SALT,
    T_SALT, T_SALT, T_SAND, T_SALT, T_SALT, T_JUNGLE, T_JUNGLE, T_ROCK, T_FRESH, T_JUNGLE, T_SALT, T_ROCK, T_SAVAN,
    T_JUNGLE, T_JUNGLE, T_SNOW, T_FRESH);
  { plante preferee (objet) }
  SpPlant : Array[0..NSP - 1] Of Byte = (
    O_ACACIA, O_PINE, O_BAOBAB, O_ACACIA, O_TALLGR, O_ACACIA, O_REED, O_JUNGLE, O_BAMBOO, O_ICEROCK, O_ICEROCK,
    O_REED, O_REED, O_CACTUS, O_TALLGR, O_PINE, O_BUSH, O_JUNGLE, O_TALLGR, O_ROCK, O_ROCK, O_ROCK, O_ROCK,
    O_ROCK, O_ICEBERG, O_ROCK, O_ROCK, O_ROCK, O_ROCK, O_ROCK, O_FERN, O_JUNGLE, O_FERN, O_REED, O_FERN, O_ROCK,
    O_PINE, O_FERN, O_FERN, O_JUNGLE, O_BIRCH, O_REED);
  SpPrice : Array[0..NSP - 1] Of LongInt = (
    2500, 4000, 8000, 4500, 1200, 6000, 5000, 6000, 10000, 7000, 1500, 800, 3000, 2000, 1500, 2000, 2500, 5000,
    1800, 9000, 20000, 3000, 40000, 45000, 45000, 30000, 6000, 7000, 15000, 5000, 60000, 90000, 80000, 100000,
    55000, 80000, 50000, 70000, 65000, 150000, 200000, 250000);
  { niveau de recherche necessaire }
  SpTier : Array[0..NSP - 1] Of Byte = (
    0, 1, 1, 0, 0, 1, 1, 1, 2, 2, 0, 0, 1, 0, 0, 0, 1, 2, 0, 2, 3, 1, 4, 4, 4, 4, 2, 2, 3, 2,
    5, 6, 6, 6, 5, 6, 5, 5, 5, 7, 8, 8);
  { solidite de cloture necessaire (1 bois ... 6 haute cloture) }
  SpFence : Array[0..NSP - 1] Of Byte = (
    4, 4, 4, 1, 1, 4, 3, 4, 2, 4, 1, 1, 3, 1, 2, 3, 1, 4, 3, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1,
    3, 4, 6, 6, 3, 1, 4, 4, 4, 6, 2, 1);
  { cases d'espace par animal }
  SpSpace : Array[0..NSP - 1] Of Byte = (
    10, 12, 20, 14, 8, 14, 12, 10, 8, 12, 3, 3, 8, 10, 8, 8, 8, 8, 8, 16, 30, 8, 50, 50, 50, 30, 8, 14, 24, 10,
    24, 50, 30, 36, 24, 30, 24, 24, 24, 40, 12, 40);
  { taille ideale du groupe }
  SpGroup : Array[0..NSP - 1] Of Byte = (
    4, 2, 4, 4, 6, 2, 3, 4, 2, 2, 8, 10, 3, 3, 5, 5, 2, 2, 4, 4, 3, 5, 2, 2, 2, 1, 1, 3, 2, 6,
    4, 3, 2, 1, 4, 2, 3, 3, 3, 1, 3, 1);
  { attrait pour les visiteurs (0 a 10) }
  SpFame : Array[0..NSP - 1] Of Byte = (
    8, 8, 9, 7, 5, 6, 6, 7, 9, 8, 7, 5, 6, 4, 5, 5, 4, 5, 4, 8, 9, 6, 9, 10, 9, 8, 6, 6, 7, 4,
    10, 10, 10, 10, 9, 9, 10, 10, 10, 10, 10, 10);
  { danger s'il s'echappe (0 inoffensif, 2 tres dangereux) }
  SpDanger : Array[0..NSP - 1] Of Byte = (
    2, 2, 1, 0, 0, 1, 1, 1, 0, 2, 0, 0, 2, 0, 0, 2, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0,
    0, 1, 2, 2, 0, 0, 1, 1, 1, 2, 0, 0);
  { echelle d'affichage (centiemes) : les geants sont un peu reduits }
  SpSc : Array[0..NSP - 1] Of Byte = (
    100, 100, 90, 90, 100, 95, 95, 100, 100, 100, 130, 120, 95, 100, 100, 110, 110, 110, 110, 100, 70, 105, 42,
    45, 42, 50, 110, 80, 70, 95, 70, 45, 65, 55, 65, 70, 85, 70, 70, 55, 100, 70);
  { cri (son) }
  SpSnd : Array[0..NSP - 1] Of Byte = (
    SN_ROAR, SN_ROAR, SN_TRUMPET, SN_EAT, SN_EAT, SN_EAT, SN_SPLASH, SN_ROAR, SN_EAT, SN_ROAR, SN_SPLASH,
    SN_EAT, SN_SPLASH, SN_EAT, SN_EAT, SN_ROAR, SN_EAT, SN_ROAR, SN_ROAR, SN_SPLASH, SN_WHALE, SN_SPLASH,
    SN_WHALE, SN_WHALE, SN_WHALE, SN_SPLASH, SN_SPLASH, SN_ROAR, SN_SPLASH, SN_SPLASH, SN_DINO, SN_DINO,
    SN_DINO, SN_DINO, SN_DINO, SN_SPLASH, SN_TRUMPET, SN_DINO, SN_DINO, SN_DINO, SN_AWARD, SN_WHALE);
  SpFact1 : Array[0..NSP - 1] Of String[90] = (
    'Le rugissement du lion s''entend '#133' 8 km. Les lionnes chassent en groupe ;',
    'C''est le plus grand des f'#130'lins : jusqu'''#133' 300 kg. Ses rayures sont uniques,',
    'Le plus grand animal terrestre : 6 tonnes. Sa trompe compte 40 000 muscles ;',
    'Le plus grand animal du monde : 5,5 m. Son coeur p'#138'se 11 kg et sa langue',
    'Chaque z'#138'bre a ses propres rayures, comme une empreinte digitale. Elles',
    'Malgr'#130' son nom, le rhinoc'#130'ros blanc est gris. Sa corne est faite de',
    'L''hippopotame passe le jour dans l''eau et sort la nuit pour brouter. Sa',
    'Le plus grand des primates. Un m'#131'le adulte au dos argent'#130' dirige le',
    'Le panda mange 12 '#133' 38 kg de bambou par jour et y passe 14 heures. Son',
    'Sa peau est noire et ses poils sont creux et transparents : c''est la lumi'#138're',
    'Le manchot ne vole pas mais nage '#133' 25 km/h. Les plumes serr'#130'es et la graisse',
    'Le flamant doit sa couleur rose aux crevettes et aux algues qu''il mange. Il',
    'Le crocodile du Nil peut rester une heure sous l''eau. La femelle transporte',
    'Le chameau de Bactriane a deux bosses de graisse (et non d''eau). Il peut boire',
    'Le kangourou fait des bonds de 9 m et file '#133' 60 km/h. Le petit vit 8 mois',
    'Le loup vit en meute guid'#130'e par un couple. Son hurlement porte '#133' 10 km et',
    'Le fourmilier n''a pas de dents : sa langue de 60 cm sort 150 fois par minute',
    'Ses canines sont les plus longues des f'#130'lins par rapport '#133' sa taille. Elle',
    'L''hy'#138'ne tachet'#130'e chasse surtout elle-m'#136'me. Son ricanement sert '#133' communiquer',
    'Le dauphin dort d''un seul h'#130'misph'#138're du cerveau '#133' la fois et se rep'#138're par',
    'L''orque est le plus grand des dauphins : 9 m. Chaque groupe a son propre',
    'L''otarie se reconna'#140't '#133' ses petites oreilles et marche sur ses quatre',
    'Le cachalot plonge '#133' plus de 2 000 m pour chasser le calmar g'#130'ant. Son',
    'La baleine '#133' bosse chante des m'#130'lodies qui changent chaque ann'#130'e. Ses',
    'La baleine bor'#130'ale peut vivre plus de 200 ans. Son cr'#131'ne massif lui',
    'Ses yeux, gros comme des ballons de football, sont les plus grands du r'#138'gne',
    'La pieuvre a trois coeurs, le sang bleu et change de couleur en une fraction',
    'Le m'#131'le, avec sa trompe gonflable, p'#138'se jusqu'''#133' 4 tonnes. Il peut plonger',
    'Le requin-tigre mange presque tout ; on a trouv'#130' des plaques',
    'Le thon rouge nage '#133' 70 km/h et traverse l''Atlantique. Son sang est plus',
    'Sa cr'#136'te creuse de 1,8 m servait de trompette : l''air y r'#130'sonnait',
    'Ce g'#130'ant au long cou mesurait 22 m et pesait 20 tonnes. Il avalait des',
    'Grand chasseur du Jurassique (8,5 m), il avait deux petites cr'#136'tes',
    'Le plus long des carnivores (15 m) p'#136'chait des poissons g'#130'ants. La voile',
    'Ses pouces portaient une pointe osseuse : la premi'#138're d'#130'couverte (1822)',
    'Reptile marin aux quatre nageoires qui volait sous l''eau. Il n'''#130'tait',
    'Cousin de l'''#130'l'#130'phant couvert d''une fourrure de 90 cm. Les derniers',
    'Sa collerette osseuse mesurait 2 m. Ses trois cornes servaient '#133' se',
    'Les plaques de son dos r'#130'chauffaient le sang au soleil. Sa queue portait',
    'Le roi des dinosaures : 12 m, 8 tonnes et une morsure plus forte que celle',
    'Cheval l'#130'gendaire '#133' la corne torsad'#130'e. On disait que sa corne',
    'Selon la l'#130'gende, il vit dans le loch Ness en '#144'cosse depuis 565.');
  SpFact2 : Array[0..NSP - 1] Of String[90] = (
    'le m'#131'le d'#130'fend le territoire et dort jusqu'''#133' 20 heures par jour.',
    'et il adore l''eau : c''est un excellent nageur.',
    'il boit 200 litres d''eau par jour et vit en troupeau guid'#130' par une matriarche.',
    'bleu-noir 50 cm. Elle ne dort que 2 heures par jour, par petits sommes.',
    'troublent les mouches et les pr'#130'dateurs quand le troupeau court.',
    'k'#130'ratine, comme nos ongles. Il broute l''herbe avec sa grosse l'#138'vre carr'#130'e.',
    'peau s'#130'cr'#138'te un liquide rouge qui la prot'#138'ge du soleil.',
    'groupe. Il se frappe la poitrine pour impressionner ses rivaux.',
    'faux pouce lui sert '#133' tenir les tiges. Il vient des montagnes de Chine.',
    'refl'#130't'#130'e qui le fait para'#140'tre blanc. Il nage des centaines de kilom'#138'tres.',
    'le prot'#138'gent du froid ; les manchots se serrent pour se r'#130'chauffer.',
    'dort souvent sur une seule patte et filtre l''eau avec son bec coud'#130'.',
    'ses petits dans sa gueule jusqu'''#133' l''eau. Il existe depuis 200 millions d''ann'#130'es.',
    '100 litres en 10 minutes et supporte de -30 '#133' +50 degr'#130's.',
    'dans la poche de sa m'#138're. Sa queue lui sert de cinqui'#138'me patte.',
    'il peut parcourir 50 km en une nuit. Le chien descend du loup.',
    'pour attraper 30 000 fourmis par jour. Sa queue lui sert de couverture.',
    'grimpe la t'#136'te en bas le long des troncs gr'#131'ce '#133' sa longue queue.',
    'avec le clan ; ce sont les femelles qui dirigent.',
    'l'#130'cholocation. Chaque dauphin a un sifflement qui lui sert de nom.',
    'dialecte. Elle chasse en '#130'quipe, m'#136'me les baleines.',
    'membres sur la terre. Elle est tr'#138's joueuse et tr'#138's bruyante.',
    'cerveau est le plus gros du r'#138'gne animal : 8 kg.',
    'nageoires pectorales mesurent 5 m, un tiers de son corps.',
    'permet de briser une glace de 60 cm pour respirer.',
    'animal. Il vit dans les grandes profondeurs et reste tr'#138's myst'#130'rieux.',
    'de seconde. Elle sait ouvrir un bocal et s'''#130'chapper d''un aquarium.',
    '1 500 m et retenir sa respiration pendant deux heures.',
    'd''immatriculation dans son estomac. Ses rayures p'#131'lissent avec l'''#131'ge.',
    'chaud que l''eau : il est presque un poisson '#133' sang chaud.',
    'et le troupeau s''appelait de tr'#138's loin. Il vivait il y a 76 millions d''ann'#130'es.',
    'pierres pour broyer les plantes dans son estomac.',
    'au-dessus des yeux. Il vivait il y a 150 millions d''ann'#130'es.',
    'de son dos atteignait 1,6 m. Il vivait il y a 100 millions d''ann'#130'es.',
    'apr'#138's le M'#130'galosaure. Il marchait sur deux ou quatre pattes.',
    'pas un dinosaure mais un reptile de l'''#130'poque. Il avalait des cailloux.',
    'vivaient sur l'''#140'le Wrangel il y a 4 000 ans, au temps des pyramides.',
    'd'#130'fendre contre le tyrannosaure. Il vivait il y a 68 millions d''ann'#130'es.',
    'quatre pointes. Son cerveau avait la taille d''une noix.',
    'd''un lion. Ses petits bras pouvaient soulever 200 kg.',
    'purifiait l''eau. Animal imaginaire : seuls les meilleurs zoos en ont une !',
    'Personne ne l''a jamais vu de pr'#138's... sauf vos visiteurs.');

  { objets : nom, categorie, prix, entretien par mois, recette }
  OC_PLANT = 0; OC_ROCK = 1; OC_SHELTER = 2; OC_TOY = 3; OC_FAC = 4; OC_MARINE = 5; OC_DECO = 6;
  ObjName : Array[0..NOBJ - 1] Of String[30] = (
    'Ch'#136'ne', 'Acacia', 'Palmier', 'Bambous', 'Sapin', 'Bouleau', 'Cactus', 'Foug'#138're', 'Buisson fleuri',
    'Baobab', 'Hautes herbes', 'Roseaux', 'Arbre de la jungle', 'Rocher', 'Gros rocher', 'Bloc de glace',
    'Abri de chaume', 'Grotte', 'Auvent', 'Ballon', 'Tronc '#133' gratter', 'Pneu suspendu', 'Portique',
    'Mangeoire', 'Toilettes', 'Kiosque de boissons', 'Kiosque de glaces', 'Kiosque de hot-dogs', 'Souvenirs',
    'Ballons', 'Restaurant', 'Banc', 'Poubelle', 'Fontaine', 'Pique-nique', 'Borne d''information',
    'Belv'#130'd'#138're', 'Aire de jeux', 'Statue', 'R'#130'verb'#138're', 'Entr'#130'e du zoo', 'Tunnel sous-marin',
    'Baignade avec les dauphins', 'Massif de fleurs', 'Cabane du personnel', 'Banquise');
  ObjCat : Array[0..NOBJ - 1] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 6, 4,
    4, 4, 4, 6, 6, 6, 5, 5, 6, 4, 1);
  ObjPrice : Array[0..NOBJ - 1] Of LongInt = (
    60, 60, 70, 50, 50, 50, 40, 30, 40, 120, 20, 20, 90, 40, 80, 60, 300, 400, 150, 60, 50, 80, 150, 100,
    800, 600, 600, 700, 900, 400, 2500, 60, 30, 500, 150, 200, 700, 1200, 1000, 40, 0, 3000, 6000, 80, 600, 120);
  ObjUpk : Array[0..NOBJ - 1] Of LongInt = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 3, 2, 1, 2, 4, 5, 40, 25, 25, 25, 25, 15, 80, 1, 2,
    10, 3, 5, 10, 20, 5, 2, 0, 60, 80, 2, 10, 0);
  { recette d'un achat (kiosques) }
  ObjSell : Array[0..NOBJ - 1] Of LongInt = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 4, 5, 8, 3, 12, 0, 0, 0, 0,
    0, 0, 2, 0, 0, 0, 0, 25, 0, 0, 0);
  { terrain prefere des plantes et rochers (255 : tous) }
  ObjBio : Array[0..NOBJ - 1] Of Byte = (
    T_GRASS, T_SAVAN, T_SAND, T_JUNGLE, T_SNOW, T_GRASS, T_SAND, T_JUNGLE, T_GRASS, T_SAVAN, T_SAVAN, T_MARSH,
    T_JUNGLE, T_ROCK, T_ROCK, T_SNOW, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
    255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, T_SALT);
  { niveau de recherche necessaire }
  ObjTier : Array[0..NOBJ - 1] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 0, 0,
    1, 2, 2, 0, 0, 3, 2, 0, 0, 1);

  FtName : Array[0..NFT - 1] Of String[24] = (
    '', 'Bois', 'Fer forg'#130, 'B'#130'ton', 'Grillage', 'Verre', 'Haute cl'#147'ture');
  FtStr : Array[0..NFT - 1] Of Byte = (0, 1, 2, 4, 3, 4, 6);
  FtPrice : Array[0..NFT - 1] Of LongInt = (0, 20, 40, 70, 50, 90, 150);
  FtTier : Array[0..NFT - 1] Of Byte = (0, 0, 0, 0, 0, 2, 4);

  { recherche : 9 niveaux }
  NTIER = 9;
  TierName : Array[0..NTIER - 1] Of String[34] = (
    'Animaux de base', 'Grands mammif'#138'res', 'Animaux rares', 'Grands pr'#130'dateurs marins',
    'Cachalots et baleines', 'Dinosaures herbivores', 'Grands dinosaures', 'Tyrannosaure',
    'Cr'#130'atures l'#130'gendaires');
  TierCost : Array[0..NTIER - 1] Of LongInt = (0, 30, 60, 100, 160, 240, 330, 430, 560);

{ ==================================================================== }
{ La carte                                                              }
{ ==================================================================== }

Const
  MAXA = 160;   { animaux }
  MAXV = 220;   { visiteurs }
  MAXS = 40;    { personnel }
  MAXE = 64;    { enclos }
  MAXP = 48;    { etapes d'un chemin }
  NSTK = 4;     { types de personnel }
  ST_KEEPER = 0; ST_CLEANER = 1; ST_GUIDE = 2; ST_MARINE = 3;
  StName : Array[0..NSTK - 1] Of String[24] = (
    'Gardien', 'Employ'#130' d''entretien', 'Guide', 'Soigneur marin');
  StSalary : Array[0..NSTK - 1] Of LongInt = (500, 350, 400, 600);
  StKind : Array[0..NSTK - 1] Of Byte = (PK_KEEPER, PK_CLEANER, PK_GUIDE, PK_MARINE);

Var
  Ter : Array[0..MN - 1] Of Byte;            { terrain }
  Hgt : Array[0..(MW + 1) * (MH + 1) - 1] Of Byte;   { hauteur des coins }
  ObjT, ObjR : Array[0..MN - 1] Of Byte;     { objet (type + 1), rotation }
  FenN, FenW : Array[0..MN - 1] Of Byte;     { clotures nord et ouest (type, + 16 : porte) }
  FenCN, FenCW : Array[0..MN - 1] Of Byte;   { etat des clotures (0 a 100) }
  Encl : Array[0..MN - 1] Of Byte;           { numero d'enclos (0 : allees, public) }
  Litter : Array[0..MN - 1] Of Byte;         { dechets (allees) ou crottes (enclos) }
  Owned : Array[0..MN - 1] Of Byte;          { 1 : terrain du zoo }
  TileHd : Array[0..MN - 1] Of SmallInt;     { premiere entite de la case (dessin) }
  BfsD : Array[0..MN - 1] Of SmallInt;       { distances (recherche de chemin) }
  BfsQ : Array[0..MN - 1] Of SmallInt;

  { enclos }
  NEn : LongInt;
  EnTiles, EnWater, EnSalt, EnLand, EnShelter, EnToy, EnFood, EnPlant, EnRock, EnMinF, EnGate, EnPoop : Array[0..MAXE] Of LongInt;
  EnTer : Array[0..MAXE, 0..NTER - 1] Of SmallInt;
  EnPl : Array[0..MAXE, 0..NOBJ - 1] Of SmallInt;
  EnCx, EnCz, EnClosed, EnViewT : Array[0..MAXE] Of LongInt;

  { animaux }
  NAn : LongInt;
  AnSp, AnX, AnZ, AnA, AnTx, AnTz, AnSt, AnT, AnFr, AnAge, AnSex, AnHun, AnHea, AnHap, AnEn, AnFree, AnBaby,
  AnSwim, AnSick, AnPreg, AnId : Array[0..MAXA - 1] Of LongInt;
  AnNm : Array[0..MAXA - 1] Of String[14];

  { visiteurs }
  NVi : LongInt;
  ViX, ViZ, ViA, ViSt, ViT, ViK, ViCol, ViMon, ViHap, ViHun, ViThi, ViLoo, ViEne, ViTh, ViThT, ViTx, ViTz,
  ViGoal, ViNp, ViPi, ViSeen, ViSpent, ViAge, ViFr, ViLit : Array[0..MAXV - 1] Of LongInt;
  ViPath : Array[0..MAXV - 1, 0..MAXP - 1] Of SmallInt;

  { personnel }
  NSt : LongInt;
  StK, StX, StZ, StA, StSt, StT, StTx, StTz, StJob, StEn, StNp, StPi, StFr, StWork, StHome, StFx, StFz : Array[0..MAXS - 1] Of LongInt;
  StPath : Array[0..MAXS - 1, 0..MAXP - 1] Of SmallInt;

{ case -> indice }
Function TI(X, Z : LongInt) : LongInt; Register;
Begin
  TI := Z * MW + X;
End;

Function InMap(X, Z : LongInt) : Boolean; Register;
Begin
  InMap := (X >= 0) And (Z >= 0) And (X < MW) And (Z < MH);
End;

Function HI(X, Z : LongInt) : LongInt; Register;
Begin
  HI := Z * (MW + 1) + X;
End;

Function IsWater(T : LongInt) : Boolean; Register;
Begin
  IsWater := (T = T_FRESH) Or (T = T_SALT);
End;

{ hauteur moyenne d'une case (en niveaux x 4) }
Function TileH4(X, Z : LongInt) : LongInt; Register;
Begin
  If Not InMap(X, Z) Then
  Begin
    TileH4 := 0;
    Exit;
  End;
  TileH4 := Hgt[HI(X, Z)] + Hgt[HI(X + 1, Z)] + Hgt[HI(X, Z + 1)] + Hgt[HI(X + 1, Z + 1)];
End;

Function MinH(X, Z : LongInt) : LongInt; Register;
Begin
  MinH := MinI(MinI(Hgt[HI(X, Z)], Hgt[HI(X + 1, Z)]), MinI(Hgt[HI(X, Z + 1)], Hgt[HI(X + 1, Z + 1)]));
End;

{ hauteur du sol en un point (unites FP) : interpolation des coins ;
  l'eau est plate, au niveau du coin le plus bas }
Function GroundAt(Px, Pz : LongInt) : LongInt; Register;
Var X, Z, Fx, Fz, H0, H1, H2, H3 : LongInt;
Begin
  X := Px Div FP; Z := Pz Div FP;
  If Not InMap(X, Z) Then
  Begin
    GroundAt := 0;
    Exit;
  End;
  If IsWater(Ter[TI(X, Z)]) Then
  Begin
    GroundAt := MinH(X, Z) * FP;
    Exit;
  End;
  Fx := Px - X * FP; Fz := Pz - Z * FP;
  H0 := Hgt[HI(X, Z)]; H1 := Hgt[HI(X + 1, Z)]; H2 := Hgt[HI(X, Z + 1)]; H3 := Hgt[HI(X + 1, Z + 1)];
  GroundAt := (H0 * (FP - Fx) * (FP - Fz) + H1 * Fx * (FP - Fz) + H2 * (FP - Fx) * Fz + H3 * Fx * Fz) Div FP;
End;

{ cloture entre deux cases voisines (0 : aucune) }
Function FenceBetween(X1, Z1, X2, Z2 : LongInt) : LongInt;
Begin
  FenceBetween := 0;
  If Not InMap(X1, Z1) Or Not InMap(X2, Z2) Then Exit;
  If Z1 = Z2 Then
  Begin
    If X2 = X1 + 1 Then FenceBetween := FenW[TI(X2, Z2)]
    Else If X2 = X1 - 1 Then FenceBetween := FenW[TI(X1, Z1)];
  End
  Else If X1 = X2 Then
  Begin
    If Z2 = Z1 + 1 Then FenceBetween := FenN[TI(X2, Z2)]
    Else If Z2 = Z1 - 1 Then FenceBetween := FenN[TI(X1, Z1)];
  End;
End;

Procedure FenceCell(X1, Z1, X2, Z2 : LongInt; Var Ix : LongInt; Var North : Boolean);
Begin
  Ix := -1; North := False;
  If Z1 = Z2 Then
  Begin
    North := False;
    If X2 = X1 + 1 Then Ix := TI(X2, Z2) Else If X2 = X1 - 1 Then Ix := TI(X1, Z1);
  End
  Else
  Begin
    North := True;
    If Z2 = Z1 + 1 Then Ix := TI(X2, Z2) Else If Z2 = Z1 - 1 Then Ix := TI(X1, Z1);
  End;
End;

Const
  DX4 : Array[0..3] Of LongInt = (1, 0, -1, 0);
  DZ4 : Array[0..3] Of LongInt = (0, 1, 0, -1);

{ ==================================================================== }
{ Cache des images (rendues a la demande)                               }
{ ==================================================================== }

Const
  NZI = 2;            { deux tailles d'images : 32 et 64 points par case }
  NFR = 11;           { 7 images + 4 de nage pour les amphibies }
  CRK = NFR * 5;
  OBK = 2;
  FENK = 2;

Var
  CrSpr : Array[0..NCR - 1, 0..NZI - 1, 0..CRK - 1] Of LongInt;
  ObSpr : Array[0..NOBJ - 1, 0..NZI - 1, 0..OBK - 1] Of LongInt;
  FeSpr : Array[0..NFT - 1, 0..1, 0..NZI - 1] Of LongInt;
  { file d'attente : genre (0 creature, 1 objet, 2 cloture), a, b, c }
  RqK, RqA, RqB, RqC : Array[0..511] Of LongInt;
  RqN, RqDone, CacheGen : LongInt;

Procedure CacheReset;
Var A, B, C : LongInt;
Begin
  For A := 0 To NCR - 1 Do
    For B := 0 To NZI - 1 Do
      For C := 0 To CRK - 1 Do CrSpr[A, B, C] := -1;
  For A := 0 To NOBJ - 1 Do
    For B := 0 To NZI - 1 Do
      For C := 0 To OBK - 1 Do ObSpr[A, B, C] := -1;
  For A := 0 To NFT - 1 Do
    For B := 0 To 1 Do
      For C := 0 To NZI - 1 Do FeSpr[A, B, C] := -1;
  RqN := 0;
  If PoolP <> Nil Then
  Begin
    PoolUsed := 16; PoolFull := 0;
  End;
  Inc(CacheGen);
End;

{ points par metre pour une taille d'image }
Function PxPerM(Zi : LongInt) : Real;
Begin
  If Zi = 0 Then PxPerM := 32.0 * 0.4714 Else PxPerM := 64.0 * 0.4714;
End;

{ construit le modele d'une creature (espece ou personnage) }
Procedure BuildCreature(Cr, Fr : LongInt);
Begin
  NPr := 0; FReset;
  AnVar := 0;
  If Fr >= 7 Then
  Begin
    AnVar := 1; AnF := Fr - 7;
  End
  Else AnF := Fr;
  AnPh := (AnF And 3) * 90.0;
  If AnF >= 4 Then AnPh := 0.0;
  RStyle := ST_REAL; RShadow := 1; RFur := 1; RNoAO := 0;
  If Cr >= CR_PEOPLE Then
  Begin
    RStyle := ST_TOON; RFur := 0;
    If Cr = CR_CART Then ModelCart Else ModelPerson(Cr - CR_PEOPLE);
    Exit;
  End;
  Case Cr Of
    SP_LION : ModelLion;
    SP_TIGER : ModelTiger(1.0, False);
    SP_ELEPH : ModelElephant(False);
    SP_GIRAFFE : ModelGiraffe;
    SP_ZEBRA : ModelHorse(False);
    SP_RHINO : ModelRhino;
    SP_HIPPO : ModelHippo;
    SP_GORILLA : ModelGorilla;
    SP_PANDA : ModelBear(True);
    SP_POLAR : ModelBear(False);
    SP_PENGUIN : ModelPenguin;
    SP_FLAMINGO : ModelFlamingo;
    SP_CROC : ModelCroc;
    SP_CAMEL : ModelCamel;
    SP_KANGA : ModelKangaroo;
    SP_WOLF : ModelWolf;
    SP_ANTEATER : ModelAnteater;
    SP_CLOUDED : ModelTiger(0.75, True);
    SP_HYENA : ModelHyena;
    SP_DOLPHIN : ModelCetacean(0);
    SP_ORCA : ModelCetacean(1);
    SP_SEALION : ModelSeal(False);
    SP_SPERM : ModelCetacean(2);
    SP_HUMP : ModelCetacean(3);
    SP_BOWHEAD : ModelCetacean(4);
    SP_SQUID : ModelCephalo(True);
    SP_OCTO : ModelCephalo(False);
    SP_ESEAL : ModelSeal(True);
    SP_SHARK : ModelFish(False);
    SP_TUNA : ModelFish(True);
    SP_PARA : ModelTheropod(3);
    SP_APATO : ModelApatosaurus;
    SP_ALLO : ModelTheropod(0);
    SP_SPINO : ModelTheropod(2);
    SP_IGUANO : ModelTheropod(4);
    SP_PLESIO : ModelPlesio(False);
    SP_MAMMOTH : ModelElephant(True);
    SP_TRIC : ModelTriceratops;
    SP_STEGO : ModelStegosaurus;
    SP_TREX : ModelTheropod(1);
    SP_UNICORN : ModelHorse(True);
    SP_NESSIE : ModelPlesio(True);
  End;
End;

Function CrScale(Cr, Zi : LongInt) : Real;
Var S : Real;
Begin
  S := PxPerM(Zi);
  If Cr < NSP Then S := S * SpSc[Cr] / 100.0
  Else S := S * 0.85;
  CrScale := S;
End;

Procedure RenderOne(K, A, B, C : LongInt);
Var S, Fr, D : LongInt;
Begin
  S := -1;
  Case K Of
    0 :
      Begin
        Fr := C Div 5; D := C Mod 5;
        BuildCreature(A, Fr);
        If (B = 0) And (A < NSP) Then RNoAO := 1;
        S := RenderPrims(45.0 - 45.0 * D, CrScale(A, B));
        CrSpr[A, B, C] := S;
      End;
    1 :
      Begin
        NPr := 0; FReset; AnF := 4; AnVar := 0; AnPh := 0.0;
        RStyle := ST_OBJ; RShadow := 1; RFur := 0; RNoAO := 0;
        ModelObj(A);
        If C = 0 Then S := RenderPrims(0.0, PxPerM(B)) Else S := RenderPrims(-90.0, PxPerM(B));
        ObSpr[A, B, C] := S;
      End;
    2 :
      Begin
        NPr := 0; FReset; AnF := 4; AnVar := 0; AnPh := 0.0;
        RStyle := ST_OBJ; RShadow := 1; RFur := 0; RNoAO := 0;
        ModelFence(A, B = 1);
        S := RenderPrims(0.0, PxPerM(C));
        FeSpr[A, B, C] := S;
      End;
  End;
  If S < 0 Then
  Begin
    { reserve pleine : on vide le cache, tout sera redessine }
    If PoolFull <> 0 Then CacheReset;
  End;
  Inc(RqDone);
End;

{ demande une image : rendue tout de suite (Now) ou mise en file }
Procedure Request(K, A, B, C : LongInt; Now : Boolean);
Var I : LongInt;
Begin
  If Now Then
  Begin
    RenderOne(K, A, B, C);
    Exit;
  End;
  For I := 0 To RqN - 1 Do
    If (RqK[I] = K) And (RqA[I] = A) And (RqB[I] = B) And (RqC[I] = C) Then Exit;
  If RqN >= 512 Then Exit;
  RqK[RqN] := K; RqA[RqN] := A; RqB[RqN] := B; RqC[RqN] := C;
  Inc(RqN);
End;

Function CrSprite(Cr, Zi, Fr, D : LongInt; Now : Boolean) : LongInt;
Var C : LongInt;
Begin
  C := Fr * 5 + D;
  If CrSpr[Cr, Zi, C] < 0 Then Request(0, Cr, Zi, C, Now);
  CrSprite := CrSpr[Cr, Zi, C];
End;

Function ObSprite(O, Zi, D : LongInt; Now : Boolean) : LongInt;
Begin
  If ObSpr[O, Zi, D] < 0 Then Request(1, O, Zi, D, Now);
  ObSprite := ObSpr[O, Zi, D];
End;

Function FeSprite(F, G, Zi : LongInt; Now : Boolean) : LongInt;
Begin
  If FeSpr[F, G, Zi] < 0 Then Request(2, F, G, Zi, Now);
  FeSprite := FeSpr[F, G, Zi];
End;

{ rend les images en attente pendant au plus Ms millisecondes }
Procedure PumpCache(Ms : LongInt);
Var T0, I : LongInt;
Begin
  T0 := NowMs;
  While RqN > 0 Do
  Begin
    RenderOne(RqK[0], RqA[0], RqB[0], RqC[0]);
    For I := 1 To RqN - 1 Do
    Begin
      RqK[I - 1] := RqK[I]; RqA[I - 1] := RqA[I]; RqB[I - 1] := RqB[I]; RqC[I - 1] := RqC[I];
    End;
    If RqN > 0 Then Dec(RqN);
    If NowMs - T0 >= Ms Then Exit;
  End;
End;

{ ==================================================================== }
{ Etat de la partie                                                     }
{ ==================================================================== }

Const
  STEPMS = 50;           { un pas de simulation }
  DAYSTEPS = 400;        { pas par jour (20 s au rythme normal) }
  MONDAYS = 10;          { jours par mois }
  { finances }
  IN_ENTRY = 0; IN_SHOP = 1; IN_DON = 2; IN_SWIM = 3;
  EX_SALARY = 4; EX_FOOD = 5; EX_UPKEEP = 6; EX_BUILD = 7; EX_ANIMAL = 8; EX_RESEARCH = 9;
  NFIN = 10;
  FinName : Array[0..NFIN - 1] Of String[26] = (
    'Entr'#130'es', 'Boutiques et kiosques', 'Dons', 'Baignade (dauphins)', 'Salaires', 'Nourriture',
    'Entretien', 'Constructions', 'Achats d''animaux', 'Recherche');
  MonName : Array[0..11] Of String[10] = (
    'janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin', 'juillet', 'ao'#150't', 'septembre', 'octobre',
    'novembre', 'd'#130'cembre');
  { pensees des visiteurs }
  TH_NONE = 0; TH_HUNGRY = 1; TH_THIRST = 2; TH_LOO = 3; TH_HAPPY = 4; TH_ANGRY = 5; TH_WOW = 6; TH_DIRTY = 7;
  TH_TIRED = 8; TH_PRICE = 9; TH_FEAR = 10; TH_ICE = 11;
  { etats des visiteurs }
  VS_WALK = 0; VS_WATCH = 1; VS_USE = 2; VS_SIT = 3; VS_LEAVE = 4; VS_FLEE = 5; VS_SWIM = 6; VS_HIDE = 7;
  { etats des animaux }
  AS_IDLE = 0; AS_WALK = 1; AS_EAT = 2; AS_SLEEP = 3; AS_PLAY = 4;
  { trophees }
  NAW = 12;
  AwName : Array[0..NAW - 1] Of String[40] = (
    'Premier pensionnaire', 'Dix esp'#138'ces', 'Cent visiteurs', 'Mille visiteurs', 'Premi'#138're naissance',
    'Zoo cinq '#130'toiles (note 80)', 'Grand bassin (c'#130'tac'#130')', 'Retour du Jurassique',
    'Cr'#130'ature l'#130'gendaire', 'Zoo prosp'#138're (100 000 $)', 'Zoo impeccable', 'Objectif atteint');

Var
  Money, Day, DayT, EntryPrice, Rating, ResLevel, ResPts, ResBudget, Speed, FreeMode, Scen, GameSteps : LongInt;
  FinCur, FinLast, FinYear : Array[0..NFIN - 1] Of LongInt;
  TotVisitors, TotBirths, TotEscapes, VisToday, VisLastMonth, AvgVisHap, AvgAnHap, Clean, Awards, ZooOpen : LongInt;
  GoalRating, GoalVis, GoalSpec, GoalMoney, GoalYears, GoalDone, GoalDino, GoalMarine : LongInt;
  NewsS : Array[0..7] Of String[80];
  NewsD : Array[0..7] Of LongInt;
  NewsN, TickerT : LongInt;
  BfsG : Array[0..MN - 1] Of LongInt;
  BfsGen : LongInt;
  EntX, EntZ : LongInt;           { case de l'entree }
  NeedBg, NeedDraw, NeedPanel : LongInt;
  ViewOn : LongInt;               { mode visiteur : -1 non, sinon 0 visiteur, 1 gardien }
  PlX, PlZ, PlAng, PlFr, PlMoving, PlCarry : LongInt;
  Swims, TunnelVis : LongInt;

Procedure News(S : String);
Var K : LongInt;
Begin
  For K := 7 DownTo 1 Do
  Begin
    NewsS[K] := NewsS[K - 1]; NewsD[K] := NewsD[K - 1];
  End;
  NewsS[0] := Copy(S, 1, 80); NewsD[0] := Day;
  If NewsN < 8 Then Inc(NewsN);
  TickerT := 160;
  NeedDraw := 1;
  If TestMode <> 0 Then Log('  [info] ' + S);
End;

Function DateStr(D : LongInt) : String;
Var M, Y : LongInt;
Begin
  { la partie commence le 1er avril }
  M := (D Div MONDAYS + 3) Mod 12; Y := (D + 3 * MONDAYS) Div (MONDAYS * 12) + 1;
  DateStr := IStr(D Mod MONDAYS * 3 + 1) + ' ' + MonName[M] + ', an ' + IStr(Y);
End;

Function Month : LongInt;
Begin
  Month := (Day Div MONDAYS + 3) Mod 12;
End;

Function Winter : Boolean;
Begin
  Winter := (Month = 11) Or (Month <= 1);
End;

Procedure Spend(Cat, V : LongInt);
Begin
  If FreeMode = 0 Then Money := Money - V;
  FinCur[Cat] := FinCur[Cat] + V;
  NeedPanel := 1;
End;

Procedure Earn(Cat, V : LongInt);
Begin
  Money := Money + V;
  FinCur[Cat] := FinCur[Cat] + V;
  NeedPanel := 1;
End;

Function CanPay(V : LongInt) : Boolean;
Begin
  CanPay := (FreeMode <> 0) Or (Money >= V);
End;

{ angle (0..1023, 0 = +x, 256 = +z) d'un vecteur }
Function IAng(Dx, Dz : LongInt) : LongInt;
Var A : Real; K : LongInt;
Begin
  If (Dx = 0) And (Dz = 0) Then
  Begin
    IAng := 0;
    Exit;
  End;
  If Dx = 0 Then
  Begin
    If Dz > 0 Then IAng := 256 Else IAng := 768;
    Exit;
  End;
  A := ArcTan(Dz / Dx);
  If Dx < 0 Then A := A + Pi;
  K := Round(A * 512.0 / Pi);
  IAng := K And 1023;
End;

{ ==================================================================== }
{ Enclos : remplissage depuis l'entree, borne par les clotures          }
{ ==================================================================== }

Function Passable(X1, Z1, X2, Z2 : LongInt) : Boolean;
Begin
  Passable := FenceBetween(X1, Z1, X2, Z2) = 0;
End;

Procedure ScanEnclosures;
Var I, J, K, X, Z, Nx, Nz, Qh, Qt, E, T, O, F, Ix, Tot : LongInt; North : Boolean;
Begin
  For I := 0 To MN - 1 Do Encl[I] := 255;
  NEn := 0;
  { la region qui touche le bord de la carte ou l'entree est publique }
  For I := 0 To MN - 1 Do
  Begin
    If Encl[I] <> 255 Then Continue;
    X := I Mod MW; Z := I Div MW;
    Qh := 0; Qt := 0;
    BfsQ[Qt] := I; Inc(Qt);
    Encl[I] := 254;
    Tot := 0; E := 0;
    While Qh < Qt Do
    Begin
      K := BfsQ[Qh]; Inc(Qh);
      Inc(Tot);
      X := K Mod MW; Z := K Div MW;
      If (X = 0) Or (Z = 0) Or (X = MW - 1) Or (Z = MH - 1) Then E := 1;
      If (X = EntX) And (Z = EntZ) Then E := 1;
      For J := 0 To 3 Do
      Begin
        Nx := X + DX4[J]; Nz := Z + DZ4[J];
        If Not InMap(Nx, Nz) Then Continue;
        If Encl[TI(Nx, Nz)] <> 255 Then Continue;
        If Not Passable(X, Z, Nx, Nz) Then Continue;
        Encl[TI(Nx, Nz)] := 254;
        BfsQ[Qt] := TI(Nx, Nz); Inc(Qt);
      End;
    End;
    { numero : 0 public, sinon nouvel enclos }
    If (E <> 0) Or (NEn >= MAXE) Then T := 0
    Else
    Begin
      Inc(NEn); T := NEn;
    End;
    For J := 0 To Qt - 1 Do Encl[BfsQ[J]] := T;
  End;
  { statistiques des enclos }
  For E := 0 To MAXE Do
  Begin
    EnTiles[E] := 0; EnWater[E] := 0; EnSalt[E] := 0; EnLand[E] := 0; EnShelter[E] := 0; EnToy[E] := 0;
    EnPlant[E] := 0; EnRock[E] := 0; EnMinF[E] := 100; EnGate[E] := -1; EnPoop[E] := 0; EnCx[E] := 0; EnCz[E] := 0;
    For T := 0 To NTER - 1 Do EnTer[E, T] := 0;
    For T := 0 To NOBJ - 1 Do EnPl[E, T] := 0;
  End;
  For I := 0 To MN - 1 Do
  Begin
    E := Encl[I];
    If E = 0 Then Continue;
    X := I Mod MW; Z := I Div MW;
    Inc(EnTiles[E]); EnCx[E] := EnCx[E] + X; EnCz[E] := EnCz[E] + Z;
    T := Ter[I];
    Inc(EnTer[E, T]);
    If IsWater(T) Then
    Begin
      Inc(EnWater[E]);
      If T = T_SALT Then Inc(EnSalt[E]);
    End
    Else Inc(EnLand[E]);
    EnPoop[E] := EnPoop[E] + Litter[I];
    O := ObjT[I];
    If O > 0 Then
    Begin
      O := O - 1;
      Inc(EnPl[E, O]);
      Case ObjCat[O] Of
        OC_PLANT : Inc(EnPlant[E]);
        OC_ROCK : Inc(EnRock[E]);
        OC_SHELTER : Inc(EnShelter[E]);
        OC_TOY : If O <> O_TROUGH Then Inc(EnToy[E]);
      End;
    End;
    { clotures du bord et porte }
    For J := 0 To 3 Do
    Begin
      Nx := X + DX4[J]; Nz := Z + DZ4[J];
      If Not InMap(Nx, Nz) Then Continue;
      F := FenceBetween(X, Z, Nx, Nz);
      If F = 0 Then Continue;
      FenceCell(X, Z, Nx, Nz, Ix, North);
      If North Then K := FenCN[Ix] Else K := FenCW[Ix];
      If FtStr[F And 15] * 20 < EnMinF[E] Then EnMinF[E] := FtStr[F And 15] * 20;
      { une cloture abimee (etat sous 50 %) perd de sa solidite }
      If K < 50 Then
        If FtStr[F And 15] * 20 * (K + 50) Div 100 < EnMinF[E] Then EnMinF[E] := FtStr[F And 15] * 20 * (K + 50) Div 100;
      If ((F And FT_GATE) <> 0) And (Encl[TI(Nx, Nz)] = 0) Then EnGate[E] := TI(Nx, Nz);
    End;
  End;
  For E := 1 To NEn Do
    If EnTiles[E] > 0 Then
    Begin
      EnCx[E] := EnCx[E] Div EnTiles[E]; EnCz[E] := EnCz[E] Div EnTiles[E];
    End;
  { les animaux suivent leur enclos (par la case ou ils sont) }
  For I := 0 To NAn - 1 Do
    If AnFree[I] = 0 Then AnEn[I] := Encl[TI(AnX[I] Div FP, AnZ[I] Div FP)];
End;

{ ==================================================================== }
{ Recherche de chemin (en largeur, bornee)                              }
{ ==================================================================== }

Const
  PM_VIS = 0; PM_STAFF = 1;
  { buts }
  PG_TILE = 0; PG_OBJ = 1; PG_LITTER = 2; PG_ENCL = 3; PG_ANIMAL = 4; PG_FENCE = 5; PG_EXIT = 6; PG_POOL = 7;

Var
  PathBuf : Array[0..MAXP - 1] Of SmallInt;
  PathN, PgTx, PgTz, PgObj, PgEn : LongInt;
  PathEnd : LongInt;

Function Blocks(I : LongInt) : Boolean; Register;
Var O : LongInt;
Begin
  O := ObjT[I];
  If O = 0 Then
  Begin
    Blocks := False;
    Exit;
  End;
  O := O - 1;
  Blocks := (ObjCat[O] = OC_FAC) Or (ObjCat[O] = OC_SHELTER) Or (O = O_STATUE) Or (O = O_FOUNT) Or (O = O_BOULDER)
            Or (O = O_ICEBERG) Or (O = O_ICEROCK);
End;

{ un visiteur peut-il aller de la case A a la case B ? }
Function VisStep(X1, Z1, X2, Z2 : LongInt) : Boolean;
Var I, T : LongInt;
Begin
  VisStep := False;
  If Not InMap(X2, Z2) Then Exit;
  I := TI(X2, Z2);
  T := Ter[I];
  If (T <> T_PATH) And (ObjT[I] <> O_TUNNEL + 1) And (ObjT[I] <> O_ENTRY + 1) Then Exit;
  If (ObjT[I] <> O_TUNNEL + 1) And (ObjT[TI(X1, Z1)] <> O_TUNNEL + 1) Then
    If FenceBetween(X1, Z1, X2, Z2) <> 0 Then Exit;
  VisStep := True;
End;

{ le personnel passe partout sauf l'eau profonde, les batiments et les
  clotures (les portes s'ouvrent) }
Function StaffOk(X1, Z1, X2, Z2 : LongInt) : Boolean;
Var I, F : LongInt;
Begin
  StaffOk := False;
  If Not InMap(X2, Z2) Then Exit;
  I := TI(X2, Z2);
  If IsWater(Ter[I]) And (ObjT[I] <> O_TUNNEL + 1) Then Exit;
  If Blocks(I) And (ObjT[I] <> O_ENTRY + 1) Then Exit;
  F := FenceBetween(X1, Z1, X2, Z2);
  If (F <> 0) And ((F And FT_GATE) = 0) Then Exit;
  StaffOk := True;
End;

Function Adj4Obj(X, Z, O : LongInt) : Boolean; Register;
Var J, Nx, Nz : LongInt;
Begin
  Adj4Obj := False;
  For J := 0 To 3 Do
  Begin
    Nx := X + DX4[J]; Nz := Z + DZ4[J];
    If InMap(Nx, Nz) Then
      If ObjT[TI(Nx, Nz)] = O + 1 Then
      Begin
        Adj4Obj := True;
        PgTx := Nx; PgTz := Nz;
        Exit;
      End;
  End;
End;

Function GoalHit(Kind, X, Z : LongInt) : Boolean; Register;
Var I, J, Nx, Nz : LongInt;
Begin
  GoalHit := False;
  I := TI(X, Z);
  Case Kind Of
    PG_TILE : GoalHit := (X = PgTx) And (Z = PgTz);
    PG_OBJ : GoalHit := Adj4Obj(X, Z, PgObj);
    PG_LITTER : GoalHit := (Litter[I] > 0) And (Ter[I] = T_PATH);
    PG_ENCL : GoalHit := (Encl[I] = PgEn) And Not IsWater(Ter[I]);
    PG_EXIT : GoalHit := (X = EntX) And (Z = EntZ);
    PG_POOL :
      For J := 0 To 3 Do
      Begin
        Nx := X + DX4[J]; Nz := Z + DZ4[J];
        If InMap(Nx, Nz) Then
          If (Encl[TI(Nx, Nz)] = PgEn) And Not IsWater(Ter[I]) Then
          Begin
            GoalHit := True;
            Exit;
          End;
      End;
    PG_FENCE :
      For J := 0 To 3 Do
      Begin
        Nx := X + DX4[J]; Nz := Z + DZ4[J];
        If InMap(Nx, Nz) Then
          If FenceBetween(X, Z, Nx, Nz) <> 0 Then
            If (J = 0) And (FenCW[TI(Nx, Nz)] < 60) Or (J = 1) And (FenCN[TI(Nx, Nz)] < 60) Or
               (J = 2) And (FenCW[I] < 60) Or (J = 3) And (FenCN[I] < 60) Then
            Begin
              GoalHit := True;
              PgTx := Nx; PgTz := Nz;
              Exit;
            End;
      End;
  End;
End;

{ cherche un chemin depuis (Sx, Sz) ; resultat dans PathBuf (PathN cases),
  PathEnd : case d'arrivee ; MaxN : nombre de cases explorees au plus }
Function FindPath(Sx, Sz, Mode, Kind, MaxN : LongInt) : Boolean;
Var Qh, Qt, K, X, Z, Nx, Nz, J, Found, D, Cx, Cz, Ok, N : LongInt; Can : Boolean;
Begin
  FindPath := False;
  PathN := 0; PathEnd := -1;
  If Not InMap(Sx, Sz) Then Exit;
  Inc(BfsGen);
  Qh := 0; Qt := 0; Found := -1;
  K := TI(Sx, Sz);
  BfsG[K] := BfsGen; BfsD[K] := 0;
  BfsQ[Qt] := K; Inc(Qt);
  While (Qh < Qt) And (Found < 0) Do
  Begin
    K := BfsQ[Qh]; Inc(Qh);
    X := K And (MW - 1); Z := K Shr 7;        { MW = 128, K >= 0 (demande 278) }
    If GoalHit(Kind, X, Z) Then
    Begin
      Found := K;
      Break;
    End;
    If Qt >= MaxN Then Continue;
    For J := 0 To 3 Do
    Begin
      Nx := X + DX4[J]; Nz := Z + DZ4[J];
      If Not InMap(Nx, Nz) Then Continue;
      N := TI(Nx, Nz);
      If BfsG[N] = BfsGen Then Continue;
      If Mode = PM_VIS Then Can := VisStep(X, Z, Nx, Nz) Else Can := StaffOk(X, Z, Nx, Nz);
      If Not Can Then Continue;
      BfsG[N] := BfsGen; BfsD[N] := BfsD[K] + 1;
      BfsQ[Qt] := N; Inc(Qt);
    End;
  End;
  If Found < 0 Then Exit;
  PathEnd := Found;
  { remontee de l'arrivee vers le depart (dans BfsQ) }
  D := BfsD[Found]; K := Found; Ok := 0;
  BfsQ[0] := K; N := 1;
  While D > 0 Do
  Begin
    X := K And (MW - 1); Z := K Shr 7;        { MW = 128, K >= 0 (demande 278) }
    Cx := -1;
    For J := 0 To 3 Do
    Begin
      Nx := X + DX4[J]; Nz := Z + DZ4[J];
      If Not InMap(Nx, Nz) Then Continue;
      If (BfsG[TI(Nx, Nz)] = BfsGen) And (BfsD[TI(Nx, Nz)] = D - 1) Then
      Begin
        If Mode = PM_VIS Then Can := VisStep(Nx, Nz, X, Z) Else Can := StaffOk(Nx, Nz, X, Z);
        If Can Then
        Begin
          Cx := TI(Nx, Nz);
          Break;
        End;
      End;
    End;
    If Cx < 0 Then Exit;
    K := Cx; Dec(D);
    If N < MN Then
    Begin
      BfsQ[N] := K; Inc(N);
    End;
  End;
  { BfsQ[N-1] est le depart ; on garde les MAXP premieres cases }
  PathN := 0;
  J := N - 2;
  While (J >= 0) And (PathN < MAXP) Do
  Begin
    PathBuf[PathN] := BfsQ[J]; Inc(PathN);
    Dec(J);
  End;
  FindPath := True;
End;

{ ==================================================================== }
{ Animaux                                                               }
{ ==================================================================== }

Const
  ANames : Array[0..23] Of String[10] = (
    'Kali', 'Simba', 'Nala', 'Zora', 'Bao', 'Tika', 'Moka', 'Rio', 'Luna', 'Pepin', 'Tango', 'Olga', 'Boris',
    'Fifi', 'Gaspard', 'Lulu', 'Nemo', 'Plume', 'Caramel', 'Hector', 'Iris', 'Jade', 'Kiwi', 'Max');

Function Aquatic(Sp : LongInt) : Boolean; Register;
Begin
  Aquatic := SpKind[Sp] = 1;
End;

{ l'animal peut-il etre sur cette case ? }
Function AnOk(A, X, Z : LongInt) : Boolean; Register;
Var I, Sp : LongInt;
Begin
  AnOk := False;
  If Not InMap(X, Z) Then Exit;
  I := TI(X, Z);
  Sp := AnSp[A];
  If AnFree[A] = 0 Then
    If Encl[I] <> AnEn[A] Then Exit;
  If AnFree[A] <> 0 Then
    If Encl[I] <> 0 Then Exit;
  Case SpKind[Sp] Of
    0 : If IsWater(Ter[I]) Then Exit;
    1 : If Not IsWater(Ter[I]) Then Exit;
  End;
  If Blocks(I) Then Exit;
  AnOk := True;
End;

Function AddAnimal(Sp, X, Z : LongInt) : LongInt;
Var A, K, J : LongInt; Ok : Boolean;
Begin
  AddAnimal := -1;
  If NAn >= MAXA Then Exit;
  A := NAn; Inc(NAn);
  AnSp[A] := Sp; AnX[A] := X * FP + FP Div 2; AnZ[A] := Z * FP + FP Div 2; AnA[A] := Rnd(1024);
  AnTx[A] := AnX[A]; AnTz[A] := AnZ[A]; AnSt[A] := AS_IDLE; AnT[A] := 20 + Rnd(60); AnFr[A] := 0;
  AnAge[A] := 0; AnSex[A] := Rnd(2); AnHun[A] := 80; AnHea[A] := 100; AnHap[A] := 60;
  AnEn[A] := Encl[TI(X, Z)]; AnFree[A] := 0; AnBaby[A] := 0; AnSick[A] := 0; AnPreg[A] := 0; AnSwim[A] := 0;
  { un nom que ne porte pas deja un animal de la meme espece }
  For K := 1 To 12 Do
  Begin
    AnId[A] := Rnd(100000);
    Ok := True;
    For J := 0 To NAn - 2 Do
      If (AnSp[J] = Sp) And (AnNm[J] = ANames[AnId[A] Mod 24]) Then Ok := False;
    If Ok Then Break;
  End;
  AnNm[A] := ANames[AnId[A] Mod 24];
  AddAnimal := A;
End;

Procedure DelAnimal(A : LongInt);
Var B : LongInt;
Begin
  For B := A To NAn - 2 Do
  Begin
    AnSp[B] := AnSp[B + 1]; AnX[B] := AnX[B + 1]; AnZ[B] := AnZ[B + 1]; AnA[B] := AnA[B + 1];
    AnTx[B] := AnTx[B + 1]; AnTz[B] := AnTz[B + 1]; AnSt[B] := AnSt[B + 1]; AnT[B] := AnT[B + 1];
    AnFr[B] := AnFr[B + 1]; AnAge[B] := AnAge[B + 1]; AnSex[B] := AnSex[B + 1]; AnHun[B] := AnHun[B + 1];
    AnHea[B] := AnHea[B + 1]; AnHap[B] := AnHap[B + 1]; AnEn[B] := AnEn[B + 1]; AnFree[B] := AnFree[B + 1];
    AnBaby[B] := AnBaby[B + 1]; AnSwim[B] := AnSwim[B + 1]; AnSick[B] := AnSick[B + 1]; AnPreg[B] := AnPreg[B + 1];
    AnId[B] := AnId[B + 1]; AnNm[B] := AnNm[B + 1];
  End;
  Dec(NAn);
End;

{ nombre d'animaux d'une espece dans un enclos }
Function CountSp(E, Sp : LongInt) : LongInt; Register;
Var A, N : LongInt;
Begin
  N := 0;
  For A := 0 To NAn - 1 Do
    If (AnEn[A] = E) And (AnSp[A] = Sp) And (AnFree[A] = 0) Then Inc(N);
  CountSp := N;
End;

Function CountIn(E : LongInt) : LongInt; Register;
Var A, N : LongInt;
Begin
  N := 0;
  For A := 0 To NAn - 1 Do
    If (AnEn[A] = E) And (AnFree[A] = 0) Then Inc(N);
  CountIn := N;
End;

{ bonheur d'un animal selon son enclos (0 a 100), detail dans HapWhy }
Var
  HapBio, HapSpace, HapGroup, HapShel, HapToy, HapFood, HapClean, HapPlant, HapFence : LongInt;

Function EvalHappy(A : LongInt) : LongInt;
Var E, Sp, T, N, Need, V, W, Land : LongInt;
Begin
  Sp := AnSp[A]; E := AnEn[A];
  If (AnFree[A] <> 0) Or (E <= 0) Then
  Begin
    HapBio := 0; HapSpace := 0; HapGroup := 0; HapShel := 0; HapToy := 0; HapFood := 0; HapClean := 0;
    HapPlant := 0; HapFence := 0;
    EvalHappy := 10;
    Exit;
  End;
  { terrain : part des cases du bon terrain }
  T := EnTiles[E];
  If T < 1 Then T := 1;
  If SpKind[Sp] = 1 Then
  Begin
    { aquatique : eau du bon type }
    If SpBio1[Sp] = T_SALT Then V := EnSalt[E] * 100 Div T Else V := (EnWater[E] - EnSalt[E]) * 100 Div T;
  End
  Else
  Begin
    V := (EnTer[E, SpBio1[Sp]] * 100 + EnTer[E, SpBio2[Sp]] * 60) Div T;
    If SpKind[Sp] = 2 Then
    Begin
      { amphibie : il faut aussi de l'eau }
      If EnWater[E] = 0 Then V := V Div 2;
    End;
  End;
  HapBio := Clamp(V, 0, 100);
  { espace }
  N := CountIn(E);
  If N < 1 Then N := 1;
  Need := SpSpace[Sp] * N;
  If SpKind[Sp] = 1 Then Land := EnWater[E] Else If SpKind[Sp] = 0 Then Land := EnLand[E] Else Land := T;
  HapSpace := Clamp(Land * 100 Div MaxI(1, Need), 0, 100);
  { compagnons de la meme espece }
  W := CountSp(E, Sp);
  If W >= SpGroup[Sp] Then HapGroup := 100
  Else HapGroup := Clamp(40 + W * 60 Div MaxI(1, SpGroup[Sp]), 0, 100);
  If SpGroup[Sp] = 1 Then HapGroup := 100;
  { abri, jouets, plantes }
  If SpKind[Sp] = 1 Then
  Begin
    HapShel := 100;
    If EnRock[E] > 0 Then HapToy := 100 Else HapToy := 50;
  End
  Else
  Begin
    If EnShelter[E] > 0 Then HapShel := 100 Else HapShel := 20;
    If EnToy[E] > 0 Then HapToy := MinI(100, 60 + EnToy[E] * 20) Else HapToy := 30;
  End;
  If EnPl[E, SpPlant[Sp]] > 0 Then HapPlant := MinI(100, 60 + EnPl[E, SpPlant[Sp]] * 10)
  Else If EnPlant[E] + EnRock[E] > 0 Then HapPlant := 50 Else HapPlant := 20;
  HapFood := Clamp(AnHun[A], 0, 100);
  HapClean := Clamp(100 - EnPoop[E] * 6, 0, 100);
  If EnMinF[E] >= SpFence[Sp] * 20 Then HapFence := 100 Else HapFence := 60;
  V := (HapBio * 26 + HapSpace * 16 + HapGroup * 12 + HapShel * 8 + HapToy * 8 + HapPlant * 8 + HapFood * 12 +
        HapClean * 10) Div 100;
  If AnSick[A] <> 0 Then V := V - 20;
  EvalHappy := Clamp(V, 0, 100);
End;

{ choisit une destination dans l'enclos (ou dans le public si evade) }
Procedure AnNewTarget(A : LongInt);
Var K, X, Z, R : LongInt;
Begin
  R := 6;
  If AnFree[A] <> 0 Then R := 10;
  For K := 1 To 12 Do
  Begin
    X := AnX[A] Div FP + Rnd(2 * R + 1) - R; Z := AnZ[A] Div FP + Rnd(2 * R + 1) - R;
    If AnOk(A, X, Z) Then
    Begin
      AnTx[A] := X * FP + 40 + Rnd(FP - 80); AnTz[A] := Z * FP + 40 + Rnd(FP - 80);
      Exit;
    End;
  End;
  AnTx[A] := AnX[A]; AnTz[A] := AnZ[A];
End;

Function AnSpeed(A : LongInt) : LongInt; Register;
Var Sp, V : LongInt;
Begin
  Sp := AnSp[A];
  Case Sp Of
    SP_PENGUIN, SP_FLAMINGO, SP_ANTEATER, SP_CROC, SP_OCTO : V := 3;
    SP_ELEPH, SP_MAMMOTH, SP_APATO, SP_RHINO, SP_HIPPO, SP_STEGO, SP_TRIC, SP_PANDA, SP_ESEAL, SP_SPERM, SP_HUMP,
    SP_BOWHEAD : V := 4;
    SP_KANGA, SP_DOLPHIN, SP_TUNA, SP_ORCA : V := 8;
  Else
    V := 5;
  End;
  If AnFree[A] <> 0 Then V := V + 2;
  If AnBaby[A] > 0 Then V := V - 1;
  AnSpeed := MaxI(2, V);
End;

Procedure AnimalStep(A : LongInt);
Var Dx, Dz, D, V, Nx, Nz, Sp, Tx, Tz, I, E : LongInt;
Begin
  Sp := AnSp[A];
  Dec(AnT[A]);
  I := TI(AnX[A] Div FP, AnZ[A] Div FP);
  AnSwim[A] := Ord(IsWater(Ter[I]));
  Case AnSt[A] Of
    AS_WALK :
      Begin
        Dx := AnTx[A] - AnX[A]; Dz := AnTz[A] - AnZ[A];
        D := ISqrt(Dx * Dx + Dz * Dz);
        V := AnSpeed(A);
        If D <= V Then
        Begin
          AnSt[A] := AS_IDLE; AnT[A] := 30 + Rnd(120);
          If Aquatic(Sp) Then AnT[A] := 5 + Rnd(20);
        End
        Else
        Begin
          Nx := AnX[A] + Dx * V Div D; Nz := AnZ[A] + Dz * V Div D;
          If AnOk(A, Nx Div FP, Nz Div FP) Or ((Nx Div FP = AnX[A] Div FP) And (Nz Div FP = AnZ[A] Div FP)) Then
          Begin
            AnX[A] := Nx; AnZ[A] := Nz;
            AnA[A] := IAng(Dx, Dz);
          End
          Else
          Begin
            AnNewTarget(A);
            If AnFree[A] = 0 Then
            Begin
              { pousse la cloture si elle est trop faible }
            End;
          End;
          AnFr[A] := (AnFr[A] + 1) And 31;
        End;
      End;
  Else
    Begin
      If AnT[A] <= 0 Then
      Begin
        E := AnEn[A];
        If (AnHun[A] < 45) And (E > 0) And (EnFood[E] > 0) And (AnFree[A] = 0) Then
        Begin
          AnSt[A] := AS_EAT; AnT[A] := 60 + Rnd(40);
          EnFood[E] := MaxI(0, EnFood[E] - 6);
          AnHun[A] := MinI(100, AnHun[A] + 45);
        End
        Else If (DayT > DAYSTEPS * 85 Div 100) And Not Aquatic(Sp) And (Rnd(3) = 0) And (AnFree[A] = 0) Then
        Begin
          AnSt[A] := AS_SLEEP; AnT[A] := 120 + Rnd(120);
        End
        Else If Rnd(10) < 7 Then
        Begin
          AnNewTarget(A);
          AnSt[A] := AS_WALK; AnT[A] := 400;
        End
        Else
        Begin
          AnSt[A] := AS_IDLE; AnT[A] := 30 + Rnd(80);
          If Aquatic(Sp) And (Rnd(4) = 0) Then
          Begin
            AnSt[A] := AS_PLAY; AnT[A] := 24;
            If (Sp = SP_DOLPHIN) Or (Sp = SP_ORCA) Or (Sp = SP_HUMP) Then PlaySnd(SN_SPLASH);
          End;
        End;
        { crottes }
        If (E > 0) And (AnFree[A] = 0) And (Rnd(40) = 0) And Not Aquatic(Sp) Then
          If Litter[I] < 6 Then Inc(Litter[I]);
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Visiteurs                                                             }
{ ==================================================================== }

Procedure Think(V, T : LongInt);
Begin
  ViTh[V] := T; ViThT[V] := 70;
End;

Function AddVisitor : LongInt;
Var V, K : LongInt;
Begin
  AddVisitor := -1;
  If NVi >= MAXV Then Exit;
  V := NVi; Inc(NVi);
  ViX[V] := EntX * FP + FP Div 2; ViZ[V] := EntZ * FP + FP Div 2; ViA[V] := 0; ViSt[V] := VS_WALK; ViT[V] := 0;
  K := Rnd(10);
  If K < 4 Then ViK[V] := PK_MAN Else If K < 8 Then ViK[V] := PK_WOMAN Else ViK[V] := PK_CHILD;
  ViCol[V] := Rnd(4096);
  ViMon[V] := 40 + Rnd(120); ViHap[V] := 70; ViHun[V] := Rnd(30); ViThi[V] := Rnd(30); ViLoo[V] := Rnd(20);
  ViEne[V] := 100; ViTh[V] := 0; ViThT[V] := 0; ViTx[V] := EntX; ViTz[V] := EntZ; ViGoal[V] := -1; ViNp[V] := 0;
  ViPi[V] := 0; ViSeen[V] := 0; ViSpent[V] := 0; ViAge[V] := 0; ViFr[V] := 0; ViLit[V] := 0;
  AddVisitor := V;
End;

Procedure DelVisitor(V : LongInt);
Var K : LongInt;
Begin
  Dec(NVi);
  If V = NVi Then Exit;
  ViX[V] := ViX[NVi]; ViZ[V] := ViZ[NVi]; ViA[V] := ViA[NVi]; ViSt[V] := ViSt[NVi]; ViT[V] := ViT[NVi];
  ViK[V] := ViK[NVi]; ViCol[V] := ViCol[NVi]; ViMon[V] := ViMon[NVi]; ViHap[V] := ViHap[NVi];
  ViHun[V] := ViHun[NVi]; ViThi[V] := ViThi[NVi]; ViLoo[V] := ViLoo[NVi]; ViEne[V] := ViEne[NVi];
  ViTh[V] := ViTh[NVi]; ViThT[V] := ViThT[NVi]; ViTx[V] := ViTx[NVi]; ViTz[V] := ViTz[NVi];
  ViGoal[V] := ViGoal[NVi]; ViNp[V] := ViNp[NVi]; ViPi[V] := ViPi[NVi]; ViSeen[V] := ViSeen[NVi];
  ViSpent[V] := ViSpent[NVi]; ViAge[V] := ViAge[NVi]; ViFr[V] := ViFr[NVi]; ViLit[V] := ViLit[NVi];
  For K := 0 To MAXP - 1 Do ViPath[V, K] := ViPath[NVi, K];
End;

{ prochaine case d'un visiteur qui flane : tout droit de preference }
Procedure ViWander(V : LongInt);
Var X, Z, J, Px, Pz, Best, Sc, Bs, Nx, Nz : LongInt;
Begin
  X := ViX[V] Div FP; Z := ViZ[V] Div FP;
  Px := ViPi[V] Mod 1000; Pz := ViPi[V] Div 1000;
  Best := -1; Bs := -999;
  For J := 0 To 3 Do
  Begin
    Nx := X + DX4[J]; Nz := Z + DZ4[J];
    If Not VisStep(X, Z, Nx, Nz) Then Continue;
    Sc := Rnd(10);
    If (Nx - X = X - Px) And (Nz - Z = Z - Pz) Then Sc := Sc + 6;
    If (Nx = Px) And (Nz = Pz) Then Sc := Sc - 20;
    If Sc > Bs Then
    Begin
      Bs := Sc; Best := J;
    End;
  End;
  ViPi[V] := X + Z * 1000;
  If Best >= 0 Then
  Begin
    ViTx[V] := X + DX4[Best]; ViTz[V] := Z + DZ4[Best];
  End
  Else
  Begin
    ViTx[V] := X; ViTz[V] := Z;
  End;
End;

{ visiteur sur une case : regarde les animaux voisins (enclos a cote) }
Function WatchSpot(V : LongInt; Var Ex, Ez : LongInt) : LongInt;
Var X, Z, J, E, Nx, Nz, D : LongInt;
Begin
  WatchSpot := 0;
  X := ViX[V] Div FP; Z := ViZ[V] Div FP;
  For D := 1 To 2 Do
    For J := 0 To 3 Do
    Begin
      Nx := X + DX4[J] * D; Nz := Z + DZ4[J] * D;
      If Not InMap(Nx, Nz) Then Continue;
      E := Encl[TI(Nx, Nz)];
      If (D = 2) And (Encl[TI(X + DX4[J], Z + DZ4[J])] <> 0) Then Continue;
      If (E > 0) And (CountIn(E) > 0) Then
      Begin
        Ex := Nx; Ez := Nz;
        WatchSpot := E;
        Exit;
      End;
    End;
End;

Function AnimalNear(Tx, Tz, R : LongInt) : LongInt; Register;
Var A, Best, D, Bd : LongInt;
Begin
  Best := -1; Bd := R * R * FP * FP;
  For A := 0 To NAn - 1 Do
  Begin
    D := Sqr((AnX[A] - Tx * FP - FP Div 2) Div 4) + Sqr((AnZ[A] - Tz * FP - FP Div 2) Div 4);
    If D * 16 < Bd Then
    Begin
      Bd := D * 16; Best := A;
    End;
  End;
  AnimalNear := Best;
End;

{ le visiteur veut un service : quel objet ? }
Function ViNeed(V : LongInt) : LongInt; Register;
Begin
  ViNeed := -1;
  If ViLoo[V] > 75 Then ViNeed := O_TOILET
  Else If ViHun[V] > 70 Then
  Begin
    If ViMon[V] > 20 Then ViNeed := O_RESTAU + 100 Else ViNeed := O_HOTDOG;
  End
  Else If ViThi[V] > 70 Then ViNeed := O_DRINKS
  Else If ViEne[V] < 30 Then ViNeed := O_BENCH;
End;

Procedure ViUse(V, O : LongInt);
Var P : LongInt;
Begin
  P := ObjSell[O];
  If O = O_DSWIM Then P := 25;
  If (P > 0) And (ViMon[V] < P) Then
  Begin
    Think(V, TH_PRICE);
    ViHap[V] := ViHap[V] - 5;
    Exit;
  End;
  ViMon[V] := ViMon[V] - P; ViSpent[V] := ViSpent[V] + P;
  If O = O_DSWIM Then Earn(IN_SWIM, P) Else If P > 0 Then Earn(IN_SHOP, P);
  If P > 0 Then PlaySnd(SN_COIN);
  Case O Of
    O_TOILET : Begin ViLoo[V] := 0; ViSt[V] := VS_HIDE; ViT[V] := 40; End;
    O_DRINKS : Begin ViThi[V] := 0; ViSt[V] := VS_USE; ViT[V] := 40; Think(V, TH_HAPPY); End;
    O_ICECR : Begin ViThi[V] := MaxI(0, ViThi[V] - 40); ViHun[V] := MaxI(0, ViHun[V] - 20); ViSt[V] := VS_USE;
      ViT[V] := 60; Think(V, TH_ICE); ViLit[V] := 1; End;
    O_HOTDOG : Begin ViHun[V] := 0; ViSt[V] := VS_USE; ViT[V] := 60; ViLit[V] := 1; End;
    O_RESTAU : Begin ViHun[V] := 0; ViThi[V] := 0; ViSt[V] := VS_HIDE; ViT[V] := 120; ViHap[V] := ViHap[V] + 10; End;
    O_SOUVEN, O_BALLOON : Begin ViHap[V] := ViHap[V] + 12; ViSt[V] := VS_USE; ViT[V] := 30; Think(V, TH_HAPPY); End;
    O_BENCH, O_PICNIC : Begin ViEne[V] := 100; ViSt[V] := VS_SIT; ViT[V] := 120; End;
    O_PLAY : Begin ViHap[V] := ViHap[V] + 10; ViSt[V] := VS_USE; ViT[V] := 80; End;
    O_DSWIM : Begin ViHap[V] := ViHap[V] + 25; ViSt[V] := VS_SWIM; ViT[V] := 220; Inc(Swims); Think(V, TH_WOW); End;
  Else
    Begin
      ViSt[V] := VS_USE; ViT[V] := 30;
    End;
  End;
  ViHap[V] := Clamp(ViHap[V], 0, 100);
End;

Procedure VisitorStep(V : LongInt);
Var X, Z, Dx, Dz, D, Ex, Ez, E, A, N, O, K, Tx, Tz : LongInt;
Begin
  Inc(ViAge[V]);
  If ViThT[V] > 0 Then Dec(ViThT[V]);
  { besoins }
  If (ViAge[V] And 15) = 0 Then
  Begin
    If (ViAge[V] And 63) = 0 Then
    Begin
      Inc(ViHun[V]); Inc(ViThi[V]);
      If (ViAge[V] And 127) = 0 Then Inc(ViLoo[V]);
      Dec(ViEne[V]);
    End;
    X := ViX[V] Div FP; Z := ViZ[V] Div FP;
    If Litter[TI(X, Z)] > 2 Then
    Begin
      Dec(ViHap[V]);
      If Rnd(8) = 0 Then Think(V, TH_DIRTY);
    End;
    If (ViHun[V] > 90) Or (ViThi[V] > 90) Or (ViLoo[V] > 95) Then Dec(ViHap[V]);
    If (ViHun[V] > 80) And (ViThT[V] = 0) And (Rnd(3) = 0) Then Think(V, TH_HUNGRY)
    Else If (ViThi[V] > 80) And (ViThT[V] = 0) And (Rnd(3) = 0) Then Think(V, TH_THIRST)
    Else If (ViLoo[V] > 85) And (ViThT[V] = 0) And (Rnd(3) = 0) Then Think(V, TH_LOO)
    Else If (ViEne[V] < 20) And (ViThT[V] = 0) And (Rnd(4) = 0) Then Think(V, TH_TIRED);
    ViHap[V] := Clamp(ViHap[V], 0, 100);
    { depart : fatigue, argent, ou mecontent }
    If (ViSt[V] <> VS_LEAVE) And ((ViAge[V] > 3500 + ViCol[V] Mod 3000) Or (ViHap[V] < 15) Or (ViEne[V] < 5)) Then
    Begin
      ViSt[V] := VS_LEAVE; ViNp[V] := 0; ViGoal[V] := -1;
      If ViHap[V] < 15 Then Think(V, TH_ANGRY);
    End;
  End;
  { animal evade tout pres : fuite }
  If ((ViAge[V] And 7) = 0) And (TotEscapes > 0) Then
    For A := 0 To NAn - 1 Do
      If (AnFree[A] <> 0) And (SpDanger[AnSp[A]] > 0) Then
        If (AbsI(AnX[A] - ViX[V]) < 5 * FP) And (AbsI(AnZ[A] - ViZ[V]) < 5 * FP) Then
        Begin
          If ViSt[V] <> VS_FLEE Then
          Begin
            Think(V, TH_FEAR);
            ViHap[V] := MaxI(0, ViHap[V] - 15);
          End;
          ViSt[V] := VS_LEAVE; ViNp[V] := 0;
        End;
  Case ViSt[V] Of
    VS_WATCH, VS_USE, VS_SIT, VS_HIDE, VS_SWIM :
      Begin
        Dec(ViT[V]);
        If ViSt[V] = VS_WATCH Then
        Begin
          If (ViT[V] And 31) = 0 Then
          Begin
            E := WatchSpot(V, Ex, Ez);
            A := AnimalNear(Ex, Ez, 6);
            If A >= 0 Then
            Begin
              ViHap[V] := MinI(100, ViHap[V] + SpFame[AnSp[A]] Div 3 + AnHap[A] Div 40);
              If (SpFame[AnSp[A]] >= 8) And (Rnd(3) = 0) Then Think(V, TH_WOW);
              ViA[V] := IAng(AnX[A] - ViX[V], AnZ[A] - ViZ[V]);
            End;
          End;
        End;
        If ViT[V] <= 0 Then
        Begin
          If ViSt[V] = VS_WATCH Then
          Begin
            Inc(ViSeen[V]);
            { don a la borne d'information voisine }
            X := ViX[V] Div FP; Z := ViZ[V] Div FP;
            If Adj4Obj(X, Z, O_INFO) And (ViHap[V] > 60) And (ViMon[V] > 5) Then
            Begin
              ViMon[V] := ViMon[V] - 3; Earn(IN_DON, 3);
            End;
          End;
          ViSt[V] := VS_WALK;
          If ViLit[V] <> 0 Then
          Begin
            { dechet : a la poubelle voisine ou par terre }
            ViLit[V] := 0;
            X := ViX[V] Div FP; Z := ViZ[V] Div FP;
            If Not Adj4Obj(X, Z, O_BIN) Then
              If (Rnd(3) = 0) And (Ter[TI(X, Z)] = T_PATH) And (Litter[TI(X, Z)] < 8) Then Inc(Litter[TI(X, Z)]);
          End;
        End;
        Exit;
      End;
  End;
  { marche vers la case suivante }
  Dx := ViTx[V] * FP + FP Div 2 - ViX[V]; Dz := ViTz[V] * FP + FP Div 2 - ViZ[V];
  D := AbsI(Dx) + AbsI(Dz);
  If D > 10 Then
  Begin
    If Dx > 0 Then ViX[V] := ViX[V] + MinI(10, Dx) Else If Dx < 0 Then ViX[V] := ViX[V] - MinI(10, -Dx);
    If Dz > 0 Then ViZ[V] := ViZ[V] + MinI(10, Dz) Else If Dz < 0 Then ViZ[V] := ViZ[V] - MinI(10, -Dz);
    ViA[V] := IAng(Dx, Dz);
    ViFr[V] := (ViFr[V] + 1) And 31;
    Exit;
  End;
  ViX[V] := ViTx[V] * FP + FP Div 2; ViZ[V] := ViTz[V] * FP + FP Div 2;
  X := ViTx[V]; Z := ViTz[V];
  { sortie }
  If ViSt[V] = VS_LEAVE Then
  Begin
    If (X = EntX) And (Z = EntZ) Then
    Begin
      If ViHap[V] >= 50 Then Inc(VisToday);
      AvgVisHap := (AvgVisHap * 15 + ViHap[V] * 100) Div 16;
      DelVisitor(V);
      Exit;
    End;
    If ViNp[V] = 0 Then
    Begin
      If FindPath(X, Z, PM_VIS, PG_EXIT, 4000) Then
      Begin
        For K := 0 To PathN - 1 Do ViPath[V, K] := PathBuf[K];
        ViNp[V] := PathN; ViPi[V] := 0;
      End
      Else
      Begin
        DelVisitor(V);
        Exit;
      End;
    End;
  End;
  { arrive au but : utiliser l'installation }
  If (ViNp[V] = 0) And (ViGoal[V] >= 0) Then
  Begin
    O := ViGoal[V]; ViGoal[V] := -1;
    If Adj4Obj(X, Z, O) Then
    Begin
      ViA[V] := IAng((PgTx - X) * FP, (PgTz - Z) * FP);
      ViUse(V, O);
      Exit;
    End;
  End;
  { suivre le chemin prevu }
  If ViNp[V] > 0 Then
  Begin
    K := ViPath[V, 0];
    For N := 1 To ViNp[V] - 1 Do ViPath[V, N - 1] := ViPath[V, N];
    Dec(ViNp[V]);
    ViTx[V] := K Mod MW; ViTz[V] := K Div MW;
    Exit;
  End;
  { besoins : chercher l'installation la plus proche (de temps en temps) }
  If Rnd(2) = 0 Then
    For N := 0 To 7 Do
    Begin
      O := -1;
      Case N Of
        0 : If ViLoo[V] > 75 Then O := O_TOILET;
        1 : If (ViHun[V] > 70) And (ViMon[V] > 20) Then O := O_RESTAU;
        2 : If ViHun[V] > 70 Then O := O_HOTDOG;
        3 : If ViThi[V] > 70 Then O := O_DRINKS;
        4 : If (ViThi[V] > 70) Or (ViHun[V] > 80) Then O := O_ICECR;
        5 : If ViEne[V] < 30 Then O := O_BENCH;
        6 : If ViEne[V] < 30 Then O := O_PICNIC;
      End;
      If O < 0 Then Continue;
      PgObj := O;
      If FindPath(X, Z, PM_VIS, PG_OBJ, 3000) Then
      Begin
        For K := 0 To PathN - 1 Do ViPath[V, K] := PathBuf[K];
        ViNp[V] := PathN; ViGoal[V] := O;
        If PathN = 0 Then
        Begin
          ViGoal[V] := -1;
          If Adj4Obj(X, Z, O) Then ViUse(V, O);
        End;
        Exit;
      End;
    End;
  { envies : glace, souvenirs, ballons, baignade }
  If Rnd(20) = 0 Then
  Begin
    Case Rnd(6) Of
      0 : O := O_ICECR;
      1 : O := O_SOUVEN;
      2 : O := O_BALLOON;
      3 : O := O_DSWIM;
      4 : O := O_PLAY;
    Else O := O_FOUNT;
    End;
    If Adj4Obj(X, Z, O) And (O <> O_FOUNT) Then
    Begin
      If (O <> O_PLAY) Or (ViK[V] = PK_CHILD) Then
      Begin
        ViUse(V, O);
        Exit;
      End;
    End;
  End;
  { regarder les animaux }
  E := WatchSpot(V, Ex, Ez);
  If (E > 0) And (Rnd(3) = 0) Then
  Begin
    ViSt[V] := VS_WATCH; ViT[V] := 80 + Rnd(120);
    ViA[V] := IAng((Ex - X) * FP, (Ez - Z) * FP);
    Exit;
  End;
  ViWander(V);
End;

{ ==================================================================== }
{ Personnel                                                             }
{ ==================================================================== }

Const
  SS_IDLE = 0; SS_GO = 1; SS_WORK = 2;
  J_NONE = 0; J_FEED = 1; J_CLEAN = 2; J_LITTER = 3; J_REPAIR = 4; J_CATCH = 5; J_GUIDE = 6;

Function AddStaff(K, X, Z : LongInt) : LongInt;
Var S : LongInt;
Begin
  AddStaff := -1;
  If NSt >= MAXS Then Exit;
  S := NSt; Inc(NSt);
  StK[S] := K; StX[S] := X * FP + FP Div 2; StZ[S] := Z * FP + FP Div 2; StA[S] := 0; StSt[S] := SS_IDLE;
  StT[S] := 10 + Rnd(30); StTx[S] := X; StTz[S] := Z; StJob[S] := J_NONE; StEn[S] := 0; StNp[S] := 0; StPi[S] := 0;
  StFr[S] := 0; StWork[S] := 0; StHome[S] := 0;
  AddStaff := S;
End;

Procedure DelStaff(S : LongInt);
Var K, J : LongInt;
Begin
  For K := S To NSt - 2 Do
  Begin
    StK[K] := StK[K + 1]; StX[K] := StX[K + 1]; StZ[K] := StZ[K + 1]; StA[K] := StA[K + 1]; StSt[K] := StSt[K + 1];
    StT[K] := StT[K + 1]; StTx[K] := StTx[K + 1]; StTz[K] := StTz[K + 1]; StJob[K] := StJob[K + 1];
    StEn[K] := StEn[K + 1]; StNp[K] := StNp[K + 1]; StPi[K] := StPi[K + 1]; StFr[K] := StFr[K + 1];
    StWork[K] := StWork[K + 1]; StHome[K] := StHome[K + 1];
    For J := 0 To MAXP - 1 Do StPath[K, J] := StPath[K + 1, J];
  End;
  Dec(NSt);
End;

Procedure StCopyPath(S : LongInt);
Var K : LongInt;
Begin
  For K := 0 To PathN - 1 Do StPath[S, K] := PathBuf[K];
  StNp[S] := PathN;
End;

{ un enclos qui a besoin d'un gardien (nourriture ou proprete) }
Function NeedyEncl(Marine : Boolean) : LongInt;
Var E, Best, Sc, Bs, N, W : LongInt;
Begin
  Best := 0; Bs := 0;
  For E := 1 To NEn Do
  Begin
    N := CountIn(E);
    If N = 0 Then Continue;
    W := Ord(EnWater[E] * 2 > EnTiles[E]);
    If Marine <> (W = 1) Then Continue;
    Sc := (100 - EnFood[E]) + EnPoop[E] * 8 - EnViewT[E];
    If (EnFood[E] < 50) Or (EnPoop[E] > 3) Then
      If Sc > Bs Then
      Begin
        Bs := Sc; Best := E;
      End;
  End;
  NeedyEncl := Best;
End;

{ un animal evade est ramene dans son enclos et la cloture reparee }
Procedure CatchAnimal(A : LongInt);
Var K, E, X, Z, I : LongInt;
Begin
  { AnFree = 1 + case de depart : l'enclos d'origine, meme renumerote }
  E := AnEn[A];
  If (AnFree[A] > 1) And (AnFree[A] <= MN) Then
    If Encl[AnFree[A] - 1] > 0 Then E := Encl[AnFree[A] - 1];
  AnEn[A] := E;
  AnFree[A] := 0;
  AnPreg[A] := 12;
  For K := 1 To 400 Do
  Begin
    X := Rnd(MW); Z := Rnd(MH);
    If (EnTiles[E] > 0) And (K < 200) Then
    Begin
      X := EnCx[E] + Rnd(11) - 5; Z := EnCz[E] + Rnd(11) - 5;
    End;
    If AnOk(A, X, Z) Then
    Begin
      AnX[A] := X * FP + FP Div 2; AnZ[A] := Z * FP + FP Div 2;
      AnTx[A] := AnX[A]; AnTz[A] := AnZ[A]; AnSt[A] := AS_IDLE; AnT[A] := 60;
      Break;
    End;
  End;
  { les clotures cassees de l'enclos sont remises en etat }
  For I := 0 To MN - 1 Do
  Begin
    If (FenN[I] <> 0) And (FenCN[I] < 30) Then FenCN[I] := 100;
    If (FenW[I] <> 0) And (FenCW[I] < 30) Then FenCW[I] := 100;
  End;
  News(SpName[AnSp[A]] + ' ' + AnNm[A] + ' a '#130't'#130' rattrap'#130' par un gardien.');
  ScanEnclosures;
End;

{ evasion : l'animal passe par-dessus une cloture trop faible }
Procedure EscapeAnimal(A : LongInt);
Var X, Z, J, Nx, Nz, F, Ix, K : LongInt; North : Boolean;
Begin
  X := AnX[A] Div FP; Z := AnZ[A] Div FP;
  { la case publique la plus proche, de l'autre cote d'une cloture }
  For K := 1 To 300 Do
  Begin
    Nx := X + Rnd(13) - 6; Nz := Z + Rnd(13) - 6;
    If Not InMap(Nx, Nz) Then Continue;
    If (Encl[TI(Nx, Nz)] = 0) And Not IsWater(Ter[TI(Nx, Nz)]) And Not Blocks(TI(Nx, Nz)) Then
    Begin
      AnFree[A] := 1 + TI(X, Z);
      AnX[A] := Nx * FP + FP Div 2; AnZ[A] := Nz * FP + FP Div 2;
      AnTx[A] := AnX[A]; AnTz[A] := AnZ[A]; AnSt[A] := AS_IDLE; AnT[A] := 10;
      Inc(TotEscapes);
      News('Alerte : ' + SpName[AnSp[A]] + ' ' + AnNm[A] + ' s'''#130'chappe de son enclos !');
      PlaySnd(SN_ALARM);
      PadRumble(30000, 30000, 12);
      Exit;
    End;
  End;
End;

Procedure StaffStep(S : LongInt);
Var X, Z, Dx, Dz, E, K, A, I, Ix, J : LongInt; Ok, North : Boolean;
Begin
  X := StX[S] Div FP; Z := StZ[S] Div FP;
  Case StSt[S] Of
    SS_IDLE :
      Begin
        Dec(StT[S]);
        If StT[S] > 0 Then Exit;
        StT[S] := 20 + Rnd(30);
        StJob[S] := J_NONE;
        Ok := False;
        StNp[S] := 0;
        Case StK[S] Of
          ST_KEEPER, ST_MARINE :
            Begin
              If StK[S] = ST_KEEPER Then
                For A := 0 To NAn - 1 Do
                  If (AnFree[A] <> 0) And Not Ok Then
                  Begin
                    PgTx := AnX[A] Div FP; PgTz := AnZ[A] Div FP;
                    If FindPath(X, Z, PM_STAFF, PG_TILE, 9000) Then
                    Begin
                      StCopyPath(S); StJob[S] := J_CATCH; StEn[S] := A; Ok := True;
                    End;
                  End;
              If Not Ok Then
              Begin
                E := NeedyEncl(StK[S] = ST_MARINE);
                If E > 0 Then
                Begin
                  PgEn := E;
                  If StK[S] = ST_MARINE Then Ok := FindPath(X, Z, PM_STAFF, PG_POOL, 9000)
                  Else Ok := FindPath(X, Z, PM_STAFF, PG_ENCL, 9000);
                  If Ok Then
                  Begin
                    StCopyPath(S); StJob[S] := J_FEED; StEn[S] := E; Ok := True;
                    EnViewT[E] := 60;
                  End;
                End;
              End;
            End;
          ST_CLEANER :
            Begin
              If Rnd(3) = 0 Then
                If FindPath(X, Z, PM_STAFF, PG_FENCE, 4000) Then
                Begin
                  StCopyPath(S); StJob[S] := J_REPAIR; StFx[S] := PgTx; StFz[S] := PgTz; Ok := True;
                End;
              If Not Ok Then
                If FindPath(X, Z, PM_STAFF, PG_LITTER, 4000) Then
                Begin
                  StCopyPath(S); StJob[S] := J_LITTER; Ok := True;
                End;
            End;
        End;
        If Not Ok Then
        Begin
          { promenade (les guides restent dans les allees) }
          For K := 0 To 3 Do
          Begin
            J := (K + Rnd(4)) And 3;
            If StaffOk(X, Z, X + DX4[J], Z + DZ4[J]) Then
              If (StK[S] = ST_KEEPER) Or (StK[S] = ST_MARINE) Or (Ter[TI(X + DX4[J], Z + DZ4[J])] = T_PATH) Then
              Begin
                StPath[S, 0] := TI(X + DX4[J], Z + DZ4[J]); StNp[S] := 1;
                If StK[S] = ST_GUIDE Then StJob[S] := J_GUIDE;
                Break;
              End;
          End;
        End;
        StTx[S] := X; StTz[S] := Z;
        StSt[S] := SS_GO;
      End;
    SS_WORK :
      Begin
        Dec(StT[S]);
        StFr[S] := (StFr[S] + 1) And 31;
        If StT[S] > 0 Then Exit;
        I := TI(X, Z);
        Case StJob[S] Of
          J_FEED :
            Begin
              E := StEn[S];
              EnFood[E] := 100;
              For K := 0 To MN - 1 Do
                If (Encl[K] = E) And (Litter[K] > 0) Then Litter[K] := 0;
              EnPoop[E] := 0; Inc(StWork[S]);
              PlaySnd(SN_EAT);
              NeedBg := 1;
            End;
          J_LITTER :
            Begin
              Litter[I] := 0; Inc(StWork[S]);
              NeedBg := 1;
            End;
          J_REPAIR :
            Begin
              FenceCell(X, Z, StFx[S], StFz[S], Ix, North);
              If Ix >= 0 Then
              Begin
                If North Then FenCN[Ix] := 100 Else FenCW[Ix] := 100;
              End;
              Inc(StWork[S]);
            End;
        End;
        StJob[S] := J_NONE; StSt[S] := SS_IDLE; StT[S] := 10;
      End;
  Else
    Begin
      { SS_GO : avance vers la case suivante du chemin }
      Dx := StTx[S] * FP + FP Div 2 - StX[S]; Dz := StTz[S] * FP + FP Div 2 - StZ[S];
      If AbsI(Dx) + AbsI(Dz) > 14 Then
      Begin
        If Dx > 0 Then StX[S] := StX[S] + MinI(14, Dx) Else If Dx < 0 Then StX[S] := StX[S] - MinI(14, -Dx);
        If Dz > 0 Then StZ[S] := StZ[S] + MinI(14, Dz) Else If Dz < 0 Then StZ[S] := StZ[S] - MinI(14, -Dz);
        StA[S] := IAng(Dx, Dz);
        StFr[S] := (StFr[S] + 1) And 31;
        If StJob[S] = J_CATCH Then
        Begin
          A := StEn[S];
          If (A < NAn) And (AnFree[A] <> 0) Then
            If (AbsI(AnX[A] - StX[S]) < FP) And (AbsI(AnZ[A] - StZ[S]) < FP) Then
            Begin
              CatchAnimal(A);
              StJob[S] := J_NONE; StNp[S] := 0; StSt[S] := SS_IDLE; StT[S] := 30; Inc(StWork[S]);
            End;
        End;
        Exit;
      End;
      StX[S] := StTx[S] * FP + FP Div 2; StZ[S] := StTz[S] * FP + FP Div 2;
      If StNp[S] > 0 Then
      Begin
        K := StPath[S, 0];
        For J := 1 To StNp[S] - 1 Do StPath[S, J - 1] := StPath[S, J];
        Dec(StNp[S]);
        { le chemin peut avoir change (cloture posee) }
        If Not StaffOk(StTx[S], StTz[S], K Mod MW, K Div MW) Then
        Begin
          StSt[S] := SS_IDLE; StT[S] := 5; StNp[S] := 0;
          Exit;
        End;
        StTx[S] := K Mod MW; StTz[S] := K Div MW;
        Exit;
      End;
      Case StJob[S] Of
        J_FEED : Begin StSt[S] := SS_WORK; StT[S] := 60; End;
        J_LITTER : Begin StSt[S] := SS_WORK; StT[S] := 30; PlaySnd(SN_CLEAN); End;
        J_REPAIR : Begin StSt[S] := SS_WORK; StT[S] := 50; StA[S] := IAng((StFx[S] - X) * FP, (StFz[S] - Z) * FP); End;
        J_CATCH :
          Begin
            A := StEn[S];
            If (A < NAn) And (AnFree[A] <> 0) Then
              If (AbsI(AnX[A] - StX[S]) < 2 * FP) And (AbsI(AnZ[A] - StZ[S]) < 2 * FP) Then
              Begin
                CatchAnimal(A);
                Inc(StWork[S]);
              End;
            StSt[S] := SS_IDLE; StT[S] := 2; StJob[S] := J_NONE;
          End;
      Else
        Begin
          StSt[S] := SS_IDLE; StT[S] := 5 + Rnd(20);
          If StK[S] = ST_GUIDE Then
            For K := 0 To NVi - 1 Do
              If (AbsI(ViX[K] - StX[S]) < 3 * FP) And (AbsI(ViZ[K] - StZ[S]) < 3 * FP) Then
                ViHap[K] := MinI(100, ViHap[K] + 2);
        End;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Jours, mois, recherche, note, trophees, objectifs                     }
{ ==================================================================== }

Function CountSpecies : LongInt;
Var Seen : Array[0..NSP - 1] Of Byte; A, N : LongInt;
Begin
  For A := 0 To NSP - 1 Do Seen[A] := 0;
  N := 0;
  For A := 0 To NAn - 1 Do
    If Seen[AnSp[A]] = 0 Then
    Begin
      Seen[AnSp[A]] := 1; Inc(N);
    End;
  CountSpecies := N;
End;

Function HasSpecies(Lo, Hi : LongInt) : LongInt;
Var A, N : LongInt; Seen : Array[0..NSP - 1] Of Byte;
Begin
  For A := 0 To NSP - 1 Do Seen[A] := 0;
  N := 0;
  For A := 0 To NAn - 1 Do
    If (AnSp[A] >= Lo) And (AnSp[A] <= Hi) And (Seen[AnSp[A]] = 0) Then
    Begin
      Seen[AnSp[A]] := 1; Inc(N);
    End;
  HasSpecies := N;
End;

{ valeur du zoo (score) }
Function ZooValue : LongInt;
Var I, V : LongInt;
Begin
  V := Money;
  For I := 0 To MN - 1 Do
    If ObjT[I] > 0 Then V := V + ObjPrice[ObjT[I] - 1] Div 2;
  For I := 0 To NAn - 1 Do V := V + SpPrice[AnSp[I]] Div 2;
  ZooValue := MaxI(0, V);
End;

Procedure GiveAward(K, Prize : LongInt);
Begin
  If (Awards And (1 Shl K)) <> 0 Then Exit;
  Awards := Awards Or (1 Shl K);
  Money := Money + Prize;
  News('Troph'#130'e : ' + AwName[K] + ' ! Prime de ' + NStr(Prize) + ' $');
  PlaySnd(SN_AWARD);
  { la demonstration ne donne pas de trophee a GAMERS.DLL }
  If (GmId >= 0) And (FnGmAward <> 0) And (DemoOn = 0) Then Dummy := DllCall(FnGmAward, GmId, 1 + K Mod 3, Z(AwName[K]), ZooValue);
End;

Procedure CheckAwards;
Begin
  If NAn > 0 Then GiveAward(0, 500);
  If CountSpecies >= 10 Then GiveAward(1, 5000);
  If TotVisitors >= 100 Then GiveAward(2, 1000);
  If TotVisitors >= 1000 Then GiveAward(3, 8000);
  If TotBirths > 0 Then GiveAward(4, 1500);
  If Rating >= 80 Then GiveAward(5, 10000);
  If HasSpecies(SP_DOLPHIN, SP_ORCA) + HasSpecies(SP_SPERM, SP_BOWHEAD) > 0 Then GiveAward(6, 5000);
  If HasSpecies(SP_PARA, SP_TREX) - HasSpecies(SP_PLESIO, SP_MAMMOTH) > 0 Then GiveAward(7, 20000);
  If HasSpecies(SP_UNICORN, SP_NESSIE) > 0 Then GiveAward(8, 50000);
  If Money >= 100000 Then GiveAward(9, 0);
  If (Clean >= 95) And (NVi > 60) And (Day >= MONDAYS * 6) Then GiveAward(10, 3000);
End;

{ note du zoo (0 a 100) }
Procedure ComputeRating;
Var A, S, N, V, L, I : LongInt;
Begin
  S := 0; N := 0;
  For A := 0 To NAn - 1 Do
  Begin
    S := S + AnHap[A]; Inc(N);
  End;
  If N > 0 Then AvgAnHap := S Div N Else AvgAnHap := 0;
  S := 0;
  For V := 0 To NVi - 1 Do S := S + ViHap[V];
  If NVi > 0 Then S := S Div NVi Else S := AvgVisHap Div 100;
  L := 0;
  For I := 0 To MN - 1 Do
    If Ter[I] = T_PATH Then L := L + Litter[I];
  Clean := Clamp(100 - L * 2, 0, 100);
  V := (AvgAnHap * 35 + S * 30 + MinI(100, CountSpecies * 9) * 20 + Clean * 15) Div 100;
  If NAn = 0 Then V := MinI(V, 15);
  V := V + HasSpecies(SP_UNICORN, SP_NESSIE) * 5;
  Rating := Clamp(V, 0, 100);
End;

Procedure CheckGoal;
Var Ok : Boolean;
Begin
  If GoalDone <> 0 Then Exit;
  If (GoalRating = 0) And (GoalVis = 0) And (GoalSpec = 0) And (GoalMoney = 0) And (GoalDino = 0) And (GoalMarine = 0) Then Exit;
  Ok := (Rating >= GoalRating) And (TotVisitors >= GoalVis) And (CountSpecies >= GoalSpec) And (Money >= GoalMoney);
  If GoalDino > 0 Then Ok := Ok And (HasSpecies(SP_PARA, SP_TREX) >= GoalDino);
  If GoalMarine > 0 Then Ok := Ok And (HasSpecies(SP_DOLPHIN, SP_TUNA) >= GoalMarine) And (TunnelVis > 0);
  If Ok Then
  Begin
    GoalDone := 1;
    News('Objectif atteint : bravo ! Le zoo continue, sans limite.');
    GiveAward(11, 25000);
    If (GmId >= 0) And (FnGmEnd <> 0) And (Reported = 0) And (DemoOn = 0) Then
    Begin
      Dummy := DllCall(FnGmEnd, GmId, ZooValue, 1, GameSteps Div 20);
      Reported := 1;
    End;
  End
  Else If (GoalYears > 0) And (Day >= GoalYears * MONDAYS * 12) And (GoalDone = 0) Then
  Begin
    GoalDone := 2;
    News('Le d'#130'lai de l''objectif est d'#130'pass'#130'. Vous pouvez continuer librement.');
  End;
End;

Procedure MonthTick;
Var K, S, Upk, I : LongInt;
Begin
  { salaires, entretien, nourriture }
  S := 0;
  For K := 0 To NSt - 1 Do S := S + StSalary[StK[K]];
  If S > 0 Then Spend(EX_SALARY, S);
  Upk := 0;
  For I := 0 To MN - 1 Do
    If ObjT[I] > 0 Then Upk := Upk + ObjUpk[ObjT[I] - 1];
  If Upk > 0 Then Spend(EX_UPKEEP, Upk);
  S := 0;
  For K := 0 To NAn - 1 Do S := S + 20 + SpPrice[AnSp[K]] Div 400;
  If S > 0 Then Spend(EX_FOOD, S);
  { les clotures s'usent }
  For I := 0 To MN - 1 Do
  Begin
    If FenN[I] <> 0 Then FenCN[I] := MaxI(0, FenCN[I] - 2 - Rnd(4));
    If FenW[I] <> 0 Then FenCW[I] := MaxI(0, FenCW[I] - 2 - Rnd(4));
  End;
  For K := 0 To NFIN - 1 Do
  Begin
    FinLast[K] := FinCur[K];
    FinYear[K] := FinYear[K] + FinCur[K];
    FinCur[K] := 0;
  End;
  VisLastMonth := VisToday;
  VisToday := 0;
  If Month = 0 Then
    For K := 0 To NFIN - 1 Do FinYear[K] := FinLast[K];
  News('Nouveau mois : ' + MonName[Month] + '. Bilan du mois pass'#130' : Zoo, Bilan financier.');
  If (Month = 11) Then NeedBg := 1;
  If (Month = 2) Then NeedBg := 1;
End;

Procedure DayTick;
Var A, E, K, B, Sp, N, M, I : LongInt;
Begin
  Inc(Day);
  { animaux : faim, sante, bonheur, naissances, maladies, evasions }
  For A := NAn - 1 DownTo 0 Do
  Begin
    Sp := AnSp[A];
    AnHun[A] := MaxI(0, AnHun[A] - 12);
    Inc(AnAge[A]);
    If AnBaby[A] > 0 Then Dec(AnBaby[A]);
    E := AnEn[A];
    AnHap[A] := (AnHap[A] + EvalHappy(A) * 3) Div 4;
    If AnHun[A] < 15 Then AnHea[A] := AnHea[A] - 6
    Else If (E > 0) And (EnPoop[E] > 10) Then AnHea[A] := AnHea[A] - 3
    Else AnHea[A] := MinI(100, AnHea[A] + 3);
    If (AnSick[A] = 0) And (AnHea[A] < 50) And (Rnd(12) = 0) Then
    Begin
      AnSick[A] := 1;
      News(SpName[Sp] + ' ' + AnNm[A] + ' est malade : nourrissez et nettoyez son enclos.');
    End;
    If (AnSick[A] <> 0) And (AnHea[A] > 80) Then AnSick[A] := 0;
    If AnSick[A] <> 0 Then AnHea[A] := AnHea[A] - 2;
    If AnHea[A] <= 0 Then
    Begin
      News('Triste nouvelle : ' + SpName[Sp] + ' ' + AnNm[A] + ' est mort.');
      DelAnimal(A);
      Continue;
    End;
    { naissance }
    If (AnFree[A] = 0) And (E > 0) And (AnBaby[A] = 0) And (AnSex[A] = 1) And (AnHap[A] >= 65) And (AnAge[A] > 20) Then
    Begin
      N := 0; M := 0;
      For B := 0 To NAn - 1 Do
        If (AnEn[B] = E) And (AnSp[B] = Sp) Then
        Begin
          Inc(N);
          If (AnSex[B] = 0) And (AnBaby[B] = 0) Then Inc(M);
        End;
      If (M > 0) And (N < SpGroup[Sp] * 2) And (Rnd(25) = 0) And (Sp <> SP_UNICORN) And (Sp <> SP_NESSIE) Then
      Begin
        B := AddAnimal(Sp, AnX[A] Div FP, AnZ[A] Div FP);
        If B >= 0 Then
        Begin
          AnBaby[B] := 30; AnEn[B] := E; AnX[B] := AnX[A] + 40; AnZ[B] := AnZ[A];
          Inc(TotBirths);
          News('Naissance au zoo : b'#130'b'#130' ' + SpName[Sp] + ' !');
          PlaySnd(SN_BIRTH);
        End;
      End;
    End;
    { evasion si la cloture est trop faible ou abimee }
    If AnPreg[A] > 0 Then Dec(AnPreg[A]);
    If (AnFree[A] = 0) And (E > 0) And (SpKind[Sp] <> 1) And (AnPreg[A] = 0) Then
      If EnMinF[E] < SpFence[Sp] * 20 Then
        If Rnd(MaxI(4, 18 - (SpFence[Sp] * 20 - EnMinF[E]) Div 6)) = 0 Then EscapeAnimal(A);
  End;
  { recherche }
  If ResBudget > 0 Then
  Begin
    Spend(EX_RESEARCH, ResBudget * 60);
    ResPts := ResPts + ResBudget;
    If (ResLevel < NTIER - 1) And (ResPts >= TierCost[ResLevel + 1]) Then
    Begin
      Inc(ResLevel);
      News('Recherche : ' + TierName[ResLevel] + ' disponibles !');
      PlaySnd(SN_DONE);
    End;
  End;
  ComputeRating;
  CheckAwards;
  CheckGoal;
  If (Day Mod MONDAYS) = 0 Then MonthTick;
  For E := 1 To NEn Do
    If EnViewT[E] > 0 Then EnViewT[E] := MaxI(0, EnViewT[E] - 20);
  NeedPanel := 1;
End;

{ arrivee des visiteurs }
Procedure SpawnVisitors;
Var Rate, Fair, V : LongInt;
Begin
  If (ZooOpen = 0) Or (EntX < 0) Then Exit;
  If DayT > DAYSTEPS * 80 Div 100 Then Exit;
  If NVi >= MAXV - 5 Then Exit;
  { attrait : note, especes, prix }
  Rate := 3 + Rating Div 4 + CountSpecies * 3;
  If NAn = 0 Then Rate := 1;
  Fair := 10 + Rating Div 5;
  If EntryPrice > Fair Then Rate := Rate * Fair Div MaxI(1, EntryPrice);
  If Rnd(1000) < Rate * 3 Then
  Begin
    V := AddVisitor;
    If V < 0 Then Exit;
    If ViMon[V] < EntryPrice Then
    Begin
      DelVisitor(V);
      Exit;
    End;
    ViMon[V] := ViMon[V] - EntryPrice;
    If EntryPrice > 0 Then Earn(IN_ENTRY, EntryPrice);
    Inc(TotVisitors);
    If EntryPrice > Fair + 10 Then Think(V, TH_PRICE);
  End;
End;

Procedure GameStep;
Var K : LongInt;
Begin
  Inc(GameSteps);
  Inc(DayT);
  If DayT >= DAYSTEPS Then
  Begin
    DayT := 0;
    DayTick;
  End;
  If TickerT > 0 Then Dec(TickerT);
  SpawnVisitors;
  For K := NAn - 1 DownTo 0 Do AnimalStep(K);
  For K := NVi - 1 DownTo 0 Do
    If K < NVi Then VisitorStep(K);
  For K := NSt - 1 DownTo 0 Do StaffStep(K);
  { visiteurs dans le tunnel }
  If (GameSteps And 63) = 0 Then
    For K := 0 To NVi - 1 Do
      If ObjT[TI(ViX[K] Div FP, ViZ[K] Div FP)] = O_TUNNEL + 1 Then
      Begin
        Inc(TunnelVis);
        ViHap[K] := MinI(100, ViHap[K] + 4);
        If Rnd(4) = 0 Then Think(K, TH_WOW);
      End;
End;

{ ==================================================================== }
{ Vue isometrique : projection, sol (image de fond), entites           }
{ ==================================================================== }
{ La vue tourne par quarts de tour (Rot) : une case du monde (x, z)
  devient une case affichee (a, b). Le sol est dessine dans l'image de
  fond Bg (refaite seulement quand la camera ou le terrain changent) ;
  a chaque image on la recopie, puis on dessine clotures, objets,
  animaux et personnages case par case, de l'arriere vers l'avant
  (ordre du peintre : a + b croissant). }

Var
  Fb, Bg : PBA;                   { image de la fenetre et fond (sol) }
  FbL, PrvL : PLA;                { la meme image en mots ; image deja affichee }
  PrvOk : LongInt;                { 1 : PrvL est ce que montre la fenetre }
  FbW, VW, VH : LongInt;          { largeur des lignes ; taille de la vue }
  Rot, Zoom, TW, Zi, Dv : LongInt;
  CamX, CamZ : LongInt;           { centre de la vue (monde, FP) }
  OffX, OffY : LongInt;           { decalage ecran }
  ShowGrid, HideFence, HideObj, ShowMap : LongInt;
  HovX, HovZ, HovOk : LongInt;    { case sous la souris }
  HovEdge, HovNorth : LongInt;    { bord sous la souris (clotures) }
  DragOn, DragX0, DragZ0 : LongInt;
  SelKind, SelIdx : LongInt;      { entite choisie : 0 aucune, 1 animal, 2 visiteur, 3 employe }
  GhostObj, GhostRot, GhostOk : LongInt;
  ElNx : Array[0..MAXA + MAXV + MAXS + 8] Of SmallInt;
  ElDp : Array[0..MAXA + MAXV + MAXS + 8] Of LongInt;
  Frames, FpsN, FpsT : LongInt;
  MiniImg : Array[0..MW * MH - 1] Of Byte;
  MiniT : LongInt;
  LutShirt, LutPants, LutHair : Array[0..7] Of Byte;

Const
  EL_VIS = MAXA; EL_STAFF = MAXA + MAXV; EL_PLAYER = MAXA + MAXV + MAXS;
  ShirtR : Array[0..7] Of Byte = (R_RED, R_YELLOW, R_GREEN, R_PURPLE, R_ORANGE, R_PINK, R_WHITE, R_BLUEG);
  PantsR : Array[0..7] Of Byte = (R_BLUE, R_KHAKI, R_GRAY, R_BROWN, R_BLUE, R_BLACK, R_CREAM, R_BLUE);
  HairR : Array[0..7] Of Byte = (R_BROWN, R_YELLOW, R_BLACK, R_REDBR, R_BROWN, R_GRAY, R_BLACK, R_TAWNY);

{ ---- projections ---- }

{ monde (FP) -> affiche (FP) }
Procedure W2D(Px, Pz : LongInt; Var Da, Db : LongInt);
Const M = MW * FP;
Begin
  Case Rot Of
    0 : Begin Da := Px; Db := Pz; End;
    1 : Begin Da := M - Pz; Db := Px; End;
    2 : Begin Da := M - Px; Db := M - Pz; End;
  Else
    Begin Da := Pz; Db := M - Px; End;
  End;
End;

Procedure D2W(Da, Db : LongInt; Var Px, Pz : LongInt);
Const M = MW * FP;
Begin
  Case Rot Of
    0 : Begin Px := Da; Pz := Db; End;
    1 : Begin Px := Db; Pz := M - Da; End;
    2 : Begin Px := M - Da; Pz := M - Db; End;
  Else
    Begin Px := M - Db; Pz := Da; End;
  End;
End;

{ case affichee -> case du monde }
Procedure D2WTile(A, B : LongInt; Var X, Z : LongInt);
Begin
  Case Rot Of
    0 : Begin X := A; Z := B; End;
    1 : Begin X := B; Z := MW - 1 - A; End;
    2 : Begin X := MW - 1 - A; Z := MH - 1 - B; End;
  Else
    Begin X := MW - 1 - B; Z := A; End;
  End;
End;

Procedure W2DTile(X, Z : LongInt; Var A, B : LongInt);
Begin
  Case Rot Of
    0 : Begin A := X; B := Z; End;
    1 : Begin A := MW - 1 - Z; B := X; End;
    2 : Begin A := MW - 1 - X; B := MH - 1 - Z; End;
  Else
    Begin A := Z; B := MW - 1 - X; End;
  End;
End;

{ hauteur (niveaux) d'un coin affiche }
Function CornerH(A, B : LongInt) : LongInt; Register;
Var X, Z : LongInt;
Begin
  Case Rot Of
    0 : Begin X := A; Z := B; End;
    1 : Begin X := B; Z := MW - A; End;
    2 : Begin X := MW - A; Z := MH - B; End;
  Else
    Begin X := MW - B; Z := A; End;
  End;
  If (X < 0) Or (Z < 0) Or (X > MW) Or (Z > MH) Then CornerH := 0
  Else CornerH := Hgt[HI(X, Z)];
End;

{ hauteur en points d'un nombre de niveaux (FP) }
Function HPx(HFp : LongInt) : LongInt; Register;
Begin
  HPx := (HFp * TW * 13) Div (64 * FP);
End;

Function ScrX(Da, Db : LongInt) : LongInt; Register;
Begin
  ScrX := ((Da - Db + 300 * FP) * TW) Div (2 * FP) - 150 * TW - OffX;
End;

Function ScrY(Da, Db, HFp : LongInt) : LongInt; Register;
Begin
  ScrY := ((Da + Db) * TW) Div (4 * FP) - HPx(HFp) - OffY;
End;

{ point du monde -> ecran }
Procedure W2S(Px, Pz, HFp : LongInt; Var Sx, Sy : LongInt);
Var Da, Db : LongInt;
Begin
  W2D(Px, Pz, Da, Db);
  Sx := ScrX(Da, Db); Sy := ScrY(Da, Db, HFp);
End;

Procedure SetZoom(Z : LongInt);
Begin
  Zoom := Clamp(Z, 0, 2);
  Case Zoom Of
    0 : Begin TW := 16; Zi := 0; Dv := 2; End;
    1 : Begin TW := 32; Zi := 0; Dv := 1; End;
  Else
    Begin TW := 64; Zi := 1; Dv := 1; End;
  End;
  NeedBg := 1;
End;

Procedure CamFix;
Var Da, Db, H : LongInt;
Begin
  CamX := Clamp(CamX, 0, MW * FP - 1); CamZ := Clamp(CamZ, 0, MH * FP - 1);
  W2D(CamX, CamZ, Da, Db);
  H := GroundAt(CamX, CamZ);
  OffX := 0; OffY := 0;
  OffX := ScrX(Da, Db) - VW Div 2;
  OffY := ScrY(Da, Db, H) - VH Div 2;
End;

{ ecran -> case du monde (en tenant compte du relief) ; False hors carte }
Function S2Tile(Sx, Sy : LongInt; Var X, Z : LongInt) : Boolean;
Var Ax, Ay, Da, Db, Px, Pz, H, K, A, B : LongInt;
Begin
  S2Tile := False;
  H := 0;
  For K := 0 To 2 Do
  Begin
    Ax := Sx + OffX + 150 * TW; Ay := Sy + OffY + HPx(H);
    { a - b = 2 Ax / TW - 300, a + b = 4 Ay / TW }
    Da := ((Ax * 2 * FP) Div TW - 300 * FP + (Ay * 4 * FP) Div TW) Div 2;
    Db := ((Ay * 4 * FP) Div TW - (Ax * 2 * FP) Div TW + 300 * FP) Div 2;
    If (Da < 0) Or (Db < 0) Or (Da >= MW * FP) Or (Db >= MH * FP) Then
    Begin
      If K = 2 Then Exit;
      H := 0;
      Continue;
    End;
    D2W(Da, Db, Px, Pz);
    Px := Clamp(Px, 0, MW * FP - 1); Pz := Clamp(Pz, 0, MH * FP - 1);
    H := GroundAt(Px, Pz);
    If IsWater(Ter[TI(Px Div FP, Pz Div FP)]) Then H := H - FP Div 2;
  End;
  If (Da < 0) Or (Db < 0) Or (Da >= MW * FP) Or (Db >= MH * FP) Then Exit;
  A := Da Div FP; B := Db Div FP;
  D2WTile(A, B, X, Z);
  { bord le plus proche (outil des clotures) }
  K := Da - A * FP; H := Db - B * FP;
  HovNorth := 0;
  If MinI(K, FP - K) < MinI(H, FP - H) Then
  Begin
    { bord a constant : arete vers a - 1 ou a + 1 }
    If K < FP - K Then HovEdge := 0 Else HovEdge := 2;
  End
  Else
  Begin
    If H < FP - H Then HovEdge := 1 Else HovEdge := 3;
  End;
  S2Tile := InMap(X, Z);
End;

{ ---- sol ---- }

Var
  TexTer, TexSh, TexWin : LongInt;

{ couleur d'un point du sol (Ax, Ay : coordonnees absolues) }
Function TexCol(Ax, Ay : LongInt) : LongInt; Register;
Var N, S, R, U, V, Q : LongInt;
Begin
  N := Hash(Ax, Ay, 7);
  S := TexSh;
  R := TexTer;
  Case TexTer Of
    T_GRASS, T_SAVAN, T_JUNGLE, T_MARSH :
      Begin
        If TexWin <> 0 Then
        Begin
          R := R_WHITE; S := S + 1;
          If (N And 63) < 4 Then
          Begin
            R := R_GRASS; S := 2;
          End
          Else If (N And 7) = 0 Then S := S - 1;
        End
        Else If TexTer = T_GRASS Then
        Begin
          R := R_GRASS;
          If (N And 31) < 5 Then S := S - 1 Else If (N And 31) > 28 Then S := S + 1;
          If (Hash(Ax Div 2, Ay, 3) And 63) = 0 Then S := S - 2;
          If (Hash(Ax Div 7, Ay Div 4, 5) And 7) = 0 Then S := S + 1;
        End
        Else If TexTer = T_SAVAN Then
        Begin
          R := R_SAVAN;
          If (N And 31) < 6 Then S := S - 1 Else If (N And 31) > 29 Then S := S + 1;
          If (N And 255) < 6 Then R := R_OLIVE;
          If (Hash(Ax Div 9, Ay Div 5, 11) And 7) = 0 Then S := S - 1;
        End
        Else If TexTer = T_JUNGLE Then
        Begin
          R := R_FOLI;
          If (N And 15) < 3 Then S := S - 1 Else If (N And 15) > 13 Then S := S + 1;
          If (N And 255) < 10 Then R := R_OLIVE;
          If (Hash(Ax Div 3, Ay Div 2, 13) And 15) = 0 Then S := S + 2;
        End
        Else
        Begin
          R := R_OLIVE;
          If (Hash(Ax Div 10, Ay Div 5, 17) And 3) = 0 Then
          Begin
            R := R_WATER; S := S - 1;
            If ((Ay + Ax Div 3 + N And 3) Mod 7) = 0 Then S := S + 2;
          End
          Else If (N And 15) < 3 Then S := S - 1
          Else If (N And 15) > 13 Then R := R_GRASS;
        End;
      End;
    T_SAND :
      Begin
        R := R_SAND;
        If (N And 15) < 3 Then S := S - 1 Else If (N And 15) > 13 Then S := S + 1;
        If (Hash(Ax Div 12, Ay Div 3, 19) And 7) = 0 Then S := S - 1;
      End;
    T_DIRT :
      Begin
        R := R_DIRT;
        If (N And 15) < 4 Then S := S - 1 Else If (N And 15) > 13 Then S := S + 1;
        If (N And 255) < 8 Then
        Begin
          R := R_ROCK; S := S + 1;
        End;
      End;
    T_SNOW :
      Begin
        R := R_WHITE; S := S + 1;
        If (N And 31) < 3 Then
        Begin
          R := R_BLUEG; S := 5;
        End
        Else If (N And 15) = 0 Then S := S - 1;
      End;
    T_ROCK :
      Begin
        R := R_ROCK;
        Q := Hash(Ax Div 6, Ay Div 3, 23) And 7;
        S := S + (Q Div 3) - 1;
        If (N And 15) < 2 Then S := S - 1;
        If ((Ax + Ay * 2 + Q * 5) Mod 23) = 0 Then S := S - 2;
      End;
    T_FRESH, T_SALT :
      Begin
        If TexTer = T_FRESH Then R := R_WATER Else R := R_SEA;
        S := S - 1;
        Q := (Ay * 2 + (Ax Div 4) + ISin((Ax * 9 + GameSteps * 0) And 1023) Div 4096) Mod 11;
        If Q = 0 Then S := S + 2 Else If Q = 1 Then S := S + 1;
        If (N And 63) = 0 Then S := S + 2;
      End;
    T_PATH :
      Begin
        R := R_CONC;
        U := (2 * Ay + Ax + 1000 * TW) Mod (TW Div 2);
        V := (2 * Ay - Ax + 1000 * TW) Mod (TW Div 2);
        If (U < 2) Or (V < 2) Then S := S - 2
        Else
        Begin
          Q := Hash((2 * Ay + Ax + 1000 * TW) Div (TW Div 2), (2 * Ay - Ax + 1000 * TW) Div (TW Div 2), 29) And 3;
          S := S + Q Div 2;
          If (N And 15) = 0 Then S := S - 1;
        End;
      End;
    20 :
      Begin
        { paroi de terre (talus, bord de la carte) }
        R := R_DIRT;
        If ((Ay + Hash(Ax Div 5, 0, 3) And 3) Mod 9) < 2 Then S := S - 1;
        If (N And 15) < 2 Then S := S + 1;
        If (N And 127) < 4 Then R := R_ROCK;
      End;
    21 :
      Begin
        { paroi rocheuse sous l'eau (bassin) }
        R := R_ROCK;
        If (N And 7) < 2 Then S := S - 1;
        If ((Ay + Ax Div 3) Mod 7) = 0 Then S := S - 1;
      End;
    22 :
      Begin
        { face du bord de la carte : eau }
        R := R_SEA;
        If (N And 7) = 0 Then S := S + 1;
      End;
  Else
    R := TexTer;
  End;
  TexCol := RAMP0 + R * NSH + Clamp(S, 0, 7);
End;

{ triangle rempli par le motif du sol courant }
Procedure TexTri(X1, Y1, X2, Y2, X3, Y3 : LongInt);
Var T, Y, Ya, Yb, Xa, Xb, X, B, I : LongInt;
Begin
  { tri par Y }
  If Y2 < Y1 Then Begin T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T; End;
  If Y3 < Y1 Then Begin T := X1; X1 := X3; X3 := T; T := Y1; Y1 := Y3; Y3 := T; End;
  If Y3 < Y2 Then Begin T := X2; X2 := X3; X3 := T; T := Y2; Y2 := Y3; Y3 := T; End;
  If Y3 = Y1 Then Exit;
  Ya := MaxI(Y1, ClY1); Yb := MinI(Y3, ClY2);
  For Y := Ya To Yb Do
  Begin
    Xa := X1 + (X3 - X1) * (Y - Y1) Div (Y3 - Y1);
    If Y < Y2 Then Xb := X1 + (X2 - X1) * (Y - Y1) Div (Y2 - Y1)
    Else If Y3 > Y2 Then Xb := X2 + (X3 - X2) * (Y - Y2) Div (Y3 - Y2)
    Else Xb := X2;
    If Xa > Xb Then Begin T := Xa; Xa := Xb; Xb := T; End;
    If Xa < ClX1 Then Xa := ClX1;
    If Xb > ClX2 Then Xb := ClX2;
    If Xa > Xb Then Continue;
    B := RowA(Y);
    For X := Xa To Xb Do TgtP^[B + X] := TexCol(X + OffX, Y + OffY);
  End;
End;

Procedure TexQuad(X1, Y1, X2, Y2, X3, Y3, X4, Y4 : LongInt);
Begin
  TexTri(X1, Y1, X2, Y2, X3, Y3);
  TexTri(X1, Y1, X3, Y3, X4, Y4);
End;

Function IsPathT(A, B : LongInt) : Boolean; Register;
Var X, Z : LongInt;
Begin
  If (A < 0) Or (B < 0) Or (A >= MW) Or (B >= MH) Then
  Begin
    IsPathT := False;
    Exit;
  End;
  D2WTile(A, B, X, Z);
  IsPathT := Ter[TI(X, Z)] = T_PATH;
End;

Function IsWaterT(A, B : LongInt) : Boolean; Register;
Var X, Z : LongInt;
Begin
  If (A < 0) Or (B < 0) Or (A >= MW) Or (B >= MH) Then
  Begin
    IsWaterT := False;
    Exit;
  End;
  D2WTile(A, B, X, Z);
  IsWaterT := IsWater(Ter[TI(X, Z)]);
End;

{ dessine une case affichee (a, b) dans le fond }
Procedure DrawTile(A, B : LongInt);
Var X, Z, T, H0, H1, H2, H3, Sx, Sy, X0, Y0, X1, Y1, X2, Y2, X3, Y3, Lw, Ly, D1, D2, Sh, K, Bs : LongInt;
Begin
  D2WTile(A, B, X, Z);
  T := Ter[TI(X, Z)];
  H0 := CornerH(A, B); H1 := CornerH(A + 1, B); H2 := CornerH(A + 1, B + 1); H3 := CornerH(A, B + 1);
  Sx := ScrX(A * FP, B * FP); Sy := ScrY(A * FP, B * FP, 0);
  TexWin := 0;
  If Winter And (T <> T_PATH) And Not IsWater(T) And (T <> T_SAND) And (T <> T_ROCK) And (T <> T_DIRT) Then TexWin := 1;
  If IsWater(T) Then
  Begin
    Lw := MinI(MinI(H0, H1), MinI(H2, H3)) * 2 - 1;     { demi-niveaux }
    Ly := (Lw * TW * 13) Div 128;
    { parois du bassin (aretes arriere) }
    X0 := Sx; Y0 := Sy - HPx(H0 * FP);
    X1 := Sx + TW Div 2; Y1 := Sy + TW Div 4 - HPx(H1 * FP);
    X3 := Sx - TW Div 2; Y3 := Sy + TW Div 4 - HPx(H3 * FP);
    { (seulement vers une case qui n'est pas de l'eau) }
    TexTer := 21; TexSh := 3;
    If Not IsWaterT(A - 1, B) Then TexQuad(X3, Y3, X0, Y0, X0, Sy - Ly, X3, Sy + TW Div 4 - Ly);
    TexSh := 4;
    If Not IsWaterT(A, B - 1) Then TexQuad(X0, Y0, X1, Y1, X1, Sy + TW Div 4 - Ly, X0, Sy - Ly);
    { surface }
    TexTer := T; TexSh := 4;
    TexQuad(Sx, Sy - Ly, Sx + TW Div 2, Sy + TW Div 4 - Ly, Sx, Sy + TW Div 2 - Ly, Sx - TW Div 2, Sy + TW Div 4 - Ly);
    H0 := Lw Div 2; H1 := H0; H2 := H0; H3 := H0;
    Y2 := Sy + TW Div 2 - Ly;
  End
  Else
  Begin
    X0 := Sx; Y0 := Sy - HPx(H0 * FP);
    X1 := Sx + TW Div 2; Y1 := Sy + TW Div 4 - HPx(H1 * FP);
    X2 := Sx; Y2 := Sy + TW Div 2 - HPx(H2 * FP);
    X3 := Sx - TW Div 2; Y3 := Sy + TW Div 4 - HPx(H3 * FP);
    TexTer := T;
    { moitie droite (vers +a) et gauche (vers +b) ; lumiere en haut a gauche }
    D1 := (H1 - H0) + (H2 - H1);
    D2 := (H3 - H0) + (H2 - H3);
    Sh := 4 - D1 + (D2 Div 2);
    If D1 = 0 Then Sh := 4 + D2 Div 2;
    TexSh := Clamp(Sh, 1, 6);
    TexTri(X0, Y0, X1, Y1, X2, Y2);
    Sh := 4 - D2 + D1 Div 3;
    If (D1 = 0) And (D2 = 0) Then Sh := 4;
    TexSh := Clamp(Sh, 1, 6);
    TexTri(X0, Y0, X2, Y2, X3, Y3);
    { bordures des allees }
    If T = T_PATH Then
    Begin
      K := Col(R_CONC, 1);
      If Not IsPathT(A, B - 1) Then Line(X0, Y0, X1, Y1, K);
      If Not IsPathT(A + 1, B) Then Line(X1, Y1, X2, Y2, K);
      If Not IsPathT(A, B + 1) Then Line(X2, Y2, X3, Y3, K);
      If Not IsPathT(A - 1, B) Then Line(X3, Y3, X0, Y0, K);
    End;
    If ShowGrid <> 0 Then
    Begin
      LineT(X0, Y0, X1, Y1, DarkT);
      LineT(X3, Y3, X0, Y0, DarkT);
    End;
  End;
  { faces du bord de la carte }
  Bs := TW Div 4 + TW Div 8;
  If A = MW - 1 Then
  Begin
    If IsWater(T) Then TexTer := 22 Else TexTer := 20;
    TexSh := 2;
    X1 := Sx + TW Div 2; X2 := Sx;
    Y1 := Sy + TW Div 4 - HPx(H1 * FP); Y2 := Sy + TW Div 2 - HPx(H2 * FP);
    TexQuad(X1, Y1, X2, Y2, X2, Sy + TW Div 2 + Bs, X1, Sy + TW Div 4 + Bs);
  End;
  If B = MH - 1 Then
  Begin
    If IsWater(T) Then TexTer := 22 Else TexTer := 20;
    TexSh := 4;
    X2 := Sx; X3 := Sx - TW Div 2;
    Y2 := Sy + TW Div 2 - HPx(H2 * FP); Y3 := Sy + TW Div 4 - HPx(H3 * FP);
    TexQuad(X3, Y3, X2, Y2, X2, Sy + TW Div 2 + Bs, X3, Sy + TW Div 4 + Bs);
  End;
End;

{ bornes des cases visibles : sommes s = a + b et differences k = a - b }
Var
  VsMin, VsMax, VkMin, VkMax : LongInt;

Procedure VisRange;
Var Q : LongInt;
Begin
  Q := TW Div 4;
  VsMin := (OffY - TW) Div Q - 1;
  VsMax := (OffY + VH + HPx(40 * FP) + TW) Div Q + 1;
  VsMin := MaxI(0, VsMin); VsMax := MinI(MW + MH - 2, VsMax);
  VkMin := (OffX + 150 * TW - TW) Div (TW Div 2) - 300 - 1;
  VkMax := (OffX + 150 * TW + VW + TW) Div (TW Div 2) - 300 + 1;
  VkMin := MaxI(-(MH - 1), VkMin); VkMax := MinI(MW - 1, VkMax);
End;

Procedure RenderBg;
Var S, K, A, B : LongInt;
Begin
  Target(Bg, FbW, CH, 1);
  SetClip(0, 0, VW - 1, VH - 1);
  Rect(0, 0, VW - 1, VH - 1, C_MAPBG);
  VisRange;
  For S := VsMin To VsMax Do
  Begin
    K := VkMin;
    If ((S + K) And 1) <> 0 Then Inc(K);
    While K <= VkMax Do
    Begin
      A := (S + K) Div 2; B := (S - K) Div 2;
      If (A >= 0) And (B >= 0) And (A < MW) And (B < MH) Then DrawTile(A, B);
      K := K + 2;
    End;
  End;
  NoClip;
  NeedBg := 0;
End;

{ ---- entites ---- }

{ direction affichee (0..4) et miroir pour un angle du monde (0..1023) }
Procedure DirOf(Ang : LongInt; Var D, Flip : LongInt); Register;
Var H, C : LongInt;
Begin
  H := (Ang + 256 * Rot) And 1023;
  C := ((128 - H + 64 + 2048) Div 128) And 7;
  If C <= 4 Then
  Begin
    D := C; Flip := 0;
  End
  Else
  Begin
    D := 8 - C; Flip := 1;
  End;
End;

{ image d'une creature, avec repli sur une image deja rendue }
Function CrPick(Cr, Fr, D : LongInt) : LongInt;
Var S, F, K : LongInt;
Begin
  S := CrSprite(Cr, Zi, Fr, D, False);
  If S >= 0 Then
  Begin
    CrPick := S;
    Exit;
  End;
  { repli : meme direction, autre image ; puis autre direction }
  For F := 0 To NFR - 1 Do
    If CrSpr[Cr, Zi, F * 5 + D] >= 0 Then
    Begin
      CrPick := CrSpr[Cr, Zi, F * 5 + D];
      Exit;
    End;
  For K := 0 To CRK - 1 Do
    If CrSpr[Cr, Zi, K] >= 0 Then
    Begin
      CrPick := CrSpr[Cr, Zi, K];
      Exit;
    End;
  CrPick := -1;
End;

{ silhouette d'attente (image pas encore rendue) }
Procedure Placeholder(X, Y, R, C : LongInt);
Begin
  OvalT(X, Y, R, R Div 2 + 1, DarkT);
  Oval(X, Y - R, R * 2 Div 3 + 1, R Div 2 + 1, C);
  Pix(X, Y - R - R Div 2, C_WHITE);
End;

Procedure Bubble(X, Y, Th : LongInt);
Var Bx, By : LongInt;
Begin
  If (Th = TH_NONE) Or (Zoom = 0) Then Exit;
  Bx := X; By := Y - 12;
  RRect(Bx - 9, By - 8, Bx + 9, By + 7, 3, C_BUBBLE);
  Frame2(Bx - 9, By - 8, Bx + 9, By + 7, C_BLACK);
  Pix(Bx - 9, By - 8, C_KEY); Pix(Bx + 9, By - 8, C_KEY);
  Disc(Bx - 3, By + 10, 2, C_BUBBLE); Ring(Bx - 3, By + 10, 2, C_BLACK);
  Pix(Bx - 6, By + 13, C_BLACK);
  Case Th Of
    TH_HUNGRY :
      Begin
        { hamburger }
        Oval(Bx, By - 2, 6, 3, Col(R_TAWNY, 5)); Rect(Bx - 6, By, Bx + 6, By + 1, Col(R_BROWN, 2));
        Rect(Bx - 6, By - 1, Bx + 6, By - 1, Col(R_GREEN, 4)); Rect(Bx - 5, By + 2, Bx + 5, By + 3, Col(R_TAWNY, 4));
      End;
    TH_THIRST :
      Begin
        Rect(Bx - 3, By - 5, Bx + 3, By + 4, Col(R_WHITE, 4)); Frame2(Bx - 3, By - 5, Bx + 3, By + 4, C_BLACK);
        Rect(Bx - 2, By - 2, Bx + 2, By + 3, Col(R_RED, 4)); Line(Bx + 1, By - 7, Bx + 2, By - 5, C_BLACK);
      End;
    TH_LOO : Small(Bx - 6, By - 3, 'WC', C_BLUEL, -1);
    TH_HAPPY :
      Begin
        Disc(Bx, By, 5, C_YELLOW); Ring(Bx, By, 5, C_BLACK);
        Pix(Bx - 2, By - 2, C_BLACK); Pix(Bx + 2, By - 2, C_BLACK);
        Line(Bx - 3, By + 2, Bx - 1, By + 3, C_BLACK); Line(Bx - 1, By + 3, Bx + 1, By + 3, C_BLACK);
        Line(Bx + 1, By + 3, Bx + 3, By + 2, C_BLACK);
      End;
    TH_ANGRY, TH_PRICE :
      Begin
        Disc(Bx, By, 5, C_RED); Ring(Bx, By, 5, C_BLACK);
        Line(Bx - 3, By - 3, Bx - 1, By - 2, C_BLACK); Line(Bx + 3, By - 3, Bx + 1, By - 2, C_BLACK);
        Line(Bx - 2, By + 3, Bx + 2, By + 3, C_BLACK);
        If Th = TH_PRICE Then Small(Bx + 4, By - 8, '$', C_GREEN, C_BLACK);
      End;
    TH_WOW :
      Begin
        Tri2(Bx, By - 6, Bx - 5, By + 4, Bx + 5, By + 4, C_GOLD); Tri2(Bx, By + 6, Bx - 5, By - 2, Bx + 5, By - 2, C_GOLD);
        Pix(Bx, By, C_WHITE);
      End;
    TH_DIRTY :
      Begin
        Rect(Bx - 3, By - 3, Bx + 3, By + 4, Col(R_GRAY, 3)); Rect(Bx - 4, By - 4, Bx + 4, By - 4, Col(R_GRAY, 5));
        Pix(Bx - 6, By - 6, Col(R_OLIVE, 3)); Pix(Bx + 5, By - 6, Col(R_OLIVE, 3)); Pix(Bx, By - 7, Col(R_OLIVE, 3));
      End;
    TH_TIRED : Small(Bx - 6, By - 3, 'Zz', C_BLUEL, -1);
    TH_FEAR : Small(Bx - 2, By - 3, '!', C_RED, -1);
    TH_ICE :
      Begin
        Tri2(Bx - 3, By - 1, Bx + 3, By - 1, Bx, By + 6, Col(R_TAWNY, 5));
        Disc(Bx, By - 3, 3, Col(R_PINK, 5));
      End;
  End;
End;

{ remplacement des rampes d'un visiteur (chemise, pantalon, cheveux) }
Procedure PeopleLut(V : LongInt);
Var K, C : LongInt;
Begin
  LutReset;
  C := ViCol[V];
  For K := 0 To 7 Do
  Begin
    SprLut[RAMP0 + R_RED * NSH + K] := RAMP0 + ShirtR[C And 7] * NSH + K;
    SprLut[RAMP0 + R_BLUE * NSH + K] := RAMP0 + PantsR[(C Shr 3) And 7] * NSH + K;
    SprLut[RAMP0 + R_BROWN * NSH + K] := RAMP0 + HairR[(C Shr 6) And 7] * NSH + K;
  End;
End;

Procedure WaterLut(Salt : Boolean);
Begin
  If Salt Then Move(SeaT, SprLut2, 256) Else Move(WaterT, SprLut2, 256);
End;

{ dessin d'un animal }
Procedure DrawAnimal(A : LongInt);
Var Sp, Fr, D, Fl, S, Sx, Sy, H, Wl, Dd, Jy, Dvv, I, K, Px, Pz, Hx, Hy : LongInt; Swim : Boolean;
Begin
  Sp := AnSp[A];
  DirOf(AnA[A], D, Fl);
  I := TI(AnX[A] Div FP, AnZ[A] Div FP);
  Swim := IsWater(Ter[I]) And (SpKind[Sp] <> 0);
  Case AnSt[A] Of
    AS_WALK : Fr := (AnFr[A] Div 3) And 3;
    AS_EAT : Fr := F_EAT;
    AS_SLEEP : Fr := F_SLEEP;
  Else
    Fr := F_IDLE;
  End;
  If SpKind[Sp] = 1 Then
  Begin
    { animaux marins : toujours en nage (images 0 a 3) }
    Fr := (GameSteps Div 3 + A * 5) And 3;
    If AnSt[A] = AS_WALK Then Fr := (AnFr[A] Div 2) And 3;
  End
  Else If Swim Then Fr := 7 + ((GameSteps Div 3 + A) And 3);
  Dvv := Dv;
  If AnBaby[A] > 0 Then Dvv := Dvv * 2;
  S := CrPick(Sp, Fr, D);
  H := GroundAt(AnX[A], AnZ[A]);
  If Swim Then H := MinH(AnX[A] Div FP, AnZ[A] Div FP) * FP - FP Div 2;
  W2S(AnX[A], AnZ[A], H, Sx, Sy);
  LutReset;
  If (SelKind = 1) And (SelIdx = A) Then
  Begin
    Ring(Sx, Sy, 10 Div Dvv + TW Div 4, C_YELLOW);
  End;
  If AnSick[A] <> 0 Then Move(GoodT, SprLut, 256);
  If S < 0 Then
  Begin
    Placeholder(Sx, Sy, MaxI(3, SpSc[Sp] * TW Div 400 Div Dvv), Col(R_TAWNY, 4));
    Exit;
  End;
  If Swim Then
  Begin
    WaterLut(Ter[I] = T_SALT);
    Wl := Sy;
    Jy := 0;
    If (AnSt[A] = AS_PLAY) And (SpKind[Sp] = 1) Then
    Begin
      { saut : arc de cercle }
      K := (24 - AnT[A]) * 512 Div 24;
      Jy := ISin(Clamp(K, 0, 512)) * (SprH(S) Div Dvv) Div 16384;
    End;
    { l'animal s'enfonce un peu (pas trop : il sortirait du bassin a
      l'ecran) ; sous la ligne d'eau Wl, il est vu a travers l'eau }
    K := SprAY(S) Div Dvv;
    Dd := MinI(K Div 2, TW Div 4);
    If SpKind[Sp] = 2 Then Wl := Sy + Dd - K Div 3 Else Wl := Sy + Dd - K Div 2;
    If (Sp = SP_SQUID) Or (Sp = SP_OCTO) Or (Sp = SP_SHARK) Or (Sp = SP_TUNA) Then Wl := Sy + Dd - K - 2;
    Dd := Dd - Jy;
    If TgtP = Fb Then WClip := Bg;
    DrawSprite(S, Sx, Sy + Dd, Fl, Dvv, Wl, 1);
    WClip := Nil;
    { remous }
    If Jy = 0 Then
    Begin
      K := MinI((SprW(S) Div Dvv) Div 4, TW Div 3);
      OvalT(Sx, Wl, MaxI(2, K), MaxI(1, K Div 3), LightT);
    End
    Else Oval(Sx, Wl, 3, 1, C_FOAM);
    { souffle des baleines }
    If ((Sp = SP_SPERM) Or (Sp = SP_HUMP) Or (Sp = SP_BOWHEAD) Or (Sp = SP_ORCA)) And
       (((GameSteps + A * 37) Mod 160) < 18) And (Jy = 0) Then
    Begin
      Px := AnX[A] + ICos(AnA[A]) * 3 Div 16384 * FP Div 4;
      Pz := AnZ[A] + ISin(AnA[A]) * 3 Div 16384 * FP Div 4;
      W2S(Px, Pz, H, Hx, Hy);
      K := ((GameSteps + A * 37) Mod 160);
      For I := 0 To 10 Do
        Pix(Hx + (Hash(I, K, A) Mod 7) - 3, Hy - 2 - K * 2 - (Hash(I, K, 9) Mod 8) * TW Div 32, C_FOAM);
      Oval(Hx, Hy - 2 - K * 2 - 3, 3 + K Div 3, 2, C_FOAM);
    End;
  End
  Else
    DrawSprite(S, Sx, Sy, Fl, Dvv, 30000, 0);
  LutReset;
End;

Procedure DrawPerson(Cr, Px, Pz, Ang, Fr, Th, Sel, V : LongInt; InWater, Tunnel : Boolean);
Var D, Fl, S, Sx, Sy, H, K : LongInt;
Begin
  DirOf(Ang, D, Fl);
  S := CrPick(Cr, Fr, D);
  H := GroundAt(Px, Pz);
  If InWater Then H := MinH(Px Div FP, Pz Div FP) * FP - FP Div 2;
  W2S(Px, Pz, H, Sx, Sy);
  If V >= 0 Then PeopleLut(V) Else LutReset;
  If Tunnel Then
    For K := 0 To 255 Do SprLut[K] := WaterT[SprLut[K]];
  If Sel <> 0 Then Ring(Sx, Sy, 6 + TW Div 8, C_YELLOW);
  If S < 0 Then
    Placeholder(Sx, Sy, MaxI(2, TW Div 8), Col(R_RED, 4))
  Else If InWater Then
  Begin
    WaterLut(True);
    DrawSprite(S, Sx, Sy + (SprAY(S) Div Dv) * 2 Div 3, Fl, Dv, Sy, 1);
    Ring(Sx, Sy, 3 + TW Div 16, C_FOAM);
  End
  Else DrawSprite(S, Sx, Sy, Fl, Dv, 30000, Ord(Tunnel));
  LutReset;
  If (Th <> TH_NONE) And (S >= 0) Then Bubble(Sx + 4, Sy - SprAY(S) Div Dv - 4, Th);
End;

Procedure DrawVisitor(V : LongInt);
Var Fr, Px, Pz, J, Nx, Nz, Th, X, Z : LongInt; InW, Tun : Boolean;
Begin
  If ViSt[V] = VS_HIDE Then Exit;
  Case ViSt[V] Of
    VS_WALK, VS_LEAVE, VS_FLEE : Fr := (ViFr[V] Div 3) And 3;
    VS_USE : Fr := 5;
    VS_SIT : Fr := 6;
  Else
    Fr := 4;
  End;
  Px := ViX[V]; Pz := ViZ[V]; InW := False;
  X := Px Div FP; Z := Pz Div FP;
  Tun := ObjT[TI(X, Z)] = O_TUNNEL + 1;
  { chacun marche un peu a cote du milieu de l'allee (pas en file indienne) }
  If Not Tun Then
  Begin
    Px := Px + (((ViCol[V] Shr 2) And 7) - 3) * FP Div 20;
    Pz := Pz + (((ViCol[V] Shr 6) And 7) - 3) * FP Div 20;
  End;
  If ViSt[V] = VS_SWIM Then
  Begin
    { baignade : dans l'eau la plus proche }
    For J := 1 To 4 Do
    Begin
      If InW Then Break;
      For Nz := Z - J To Z + J Do
      Begin
        If InW Then Break;
        For Nx := X - J To X + J Do
          If Not InW And InMap(Nx, Nz) Then
            If IsWater(Ter[TI(Nx, Nz)]) And (ObjT[TI(Nx, Nz)] = 0) Then
            Begin
              Px := Nx * FP + FP Div 2 + ICos((GameSteps * 6 + V * 100) And 1023) * (FP Div 3) Div 16384;
              Pz := Nz * FP + FP Div 2 + ISin((GameSteps * 6 + V * 100) And 1023) * (FP Div 3) Div 16384;
              InW := True;
            End;
      End;
    End;
    Fr := 4;
  End;
  Th := TH_NONE;
  If ViThT[V] > 0 Then Th := ViTh[V];
  DrawPerson(CR_PEOPLE + ViK[V], Px, Pz, ViA[V], Fr, Th, Ord((SelKind = 2) And (SelIdx = V)), V, InW, Tun);
End;

Procedure DrawStaff(S : LongInt);
Var Fr, Px, Pz, D, Fl, Sp, Sx, Sy, K : LongInt; Tun : Boolean;
Begin
  If StSt[S] = SS_WORK Then Fr := 5
  Else If StSt[S] = SS_GO Then Fr := (StFr[S] Div 3) And 3
  Else Fr := 4;
  Tun := ObjT[TI(StX[S] Div FP, StZ[S] Div FP)] = O_TUNNEL + 1;
  { chariot de l'employe d'entretien, derriere lui }
  If StK[S] = ST_CLEANER Then
  Begin
    Px := StX[S] - ICos(StA[S]) * (FP Div 2) Div 16384;
    Pz := StZ[S] - ISin(StA[S]) * (FP Div 2) Div 16384;
    DirOf(StA[S], D, Fl);
    Sp := CrPick(CR_CART, 4, D);
    W2S(Px, Pz, GroundAt(Px, Pz), Sx, Sy);
    LutReset;
    If Sp >= 0 Then DrawSprite(Sp, Sx, Sy, Fl, Dv, 30000, 0);
  End;
  K := -1;
  DrawPerson(CR_PEOPLE + StKind[StK[S]], StX[S], StZ[S], StA[S], Fr, TH_NONE, Ord((SelKind = 3) And (SelIdx = S)), K, False, Tun);
End;

{ joueur (mode visiteur) : fleche au-dessus }
Procedure DrawPlayer;
Var Sx, Sy, Fr, K : LongInt;
Begin
  If PlMoving <> 0 Then Fr := (PlFr Div 3) And 3 Else Fr := 4;
  If PlCarry <> 0 Then Fr := 5;
  If ViewOn = 0 Then K := CR_PEOPLE + PK_MAN Else K := CR_PEOPLE + PK_KEEPER;
  DrawPerson(K, PlX, PlZ, PlAng, Fr, TH_NONE, 1, -1, False, ObjT[TI(PlX Div FP, PlZ Div FP)] = O_TUNNEL + 1);
  W2S(PlX, PlZ, GroundAt(PlX, PlZ), Sx, Sy);
  Sy := Sy - TW * 5 Div 8 - 8 - ((GameSteps Div 2) And 3);
  Tri2(Sx - 5, Sy - 6, Sx + 5, Sy - 6, Sx, Sy, C_YELLOW);
  Line(Sx - 5, Sy - 6, Sx, Sy, C_BLACK); Line(Sx + 5, Sy - 6, Sx, Sy, C_BLACK); Line(Sx - 5, Sy - 6, Sx + 5, Sy - 6, C_BLACK);
End;

{ cloture sur une arete (case affichee (a, b), cote Side : 0 vers a - 1, 1 vers b - 1) }
Procedure DrawFenceEdge(A, B, Side, F, Cond : LongInt);
Var Da, Db, H, S, Sx, Sy, Fl, T, G, K : LongInt;
Begin
  T := F And 15; G := Ord(F >= 16);
  If (T <= 0) Or (T >= NFT) Then Exit;
  If Side = 1 Then
  Begin
    Da := A * FP + FP Div 2; Db := B * FP; Fl := 0;
    H := (CornerH(A, B) + CornerH(A + 1, B)) * FP Div 2;
  End
  Else
  Begin
    Da := A * FP; Db := B * FP + FP Div 2; Fl := 1;
    H := (CornerH(A, B) + CornerH(A, B + 1)) * FP Div 2;
  End;
  Sx := ScrX(Da, Db); Sy := ScrY(Da, Db, H);
  If HideFence <> 0 Then
  Begin
    If Fl = 0 Then Line(Sx - TW Div 4, Sy - TW Div 8, Sx + TW Div 4, Sy + TW Div 8, Col(R_BROWN, 2))
    Else Line(Sx + TW Div 4, Sy - TW Div 8, Sx - TW Div 4, Sy + TW Div 8, Col(R_BROWN, 2));
    Exit;
  End;
  S := FeSprite(T, G, Zi, False);
  LutReset;
  If Cond < 35 Then
    Move(DarkT, SprLut, 256);                       { demande 278 }
  If S >= 0 Then DrawSprite(S, Sx, Sy, Fl, Dv, 30000, 0)
  Else
  Begin
    If Fl = 0 Then
    Begin
      Line(Sx - TW Div 4, Sy - TW Div 8 - TW Div 4, Sx + TW Div 4, Sy + TW Div 8 - TW Div 4, Col(R_WOOD, 4));
      Line(Sx - TW Div 4, Sy - TW Div 8, Sx - TW Div 4, Sy - TW Div 8 - TW Div 4, Col(R_WOOD, 3));
    End
    Else
    Begin
      Line(Sx + TW Div 4, Sy - TW Div 8 - TW Div 4, Sx - TW Div 4, Sy + TW Div 8 - TW Div 4, Col(R_WOOD, 4));
      Line(Sx + TW Div 4, Sy - TW Div 8, Sx + TW Div 4, Sy - TW Div 8 - TW Div 4, Col(R_WOOD, 3));
    End;
  End;
  LutReset;
End;

{ objet d'une case }
Procedure DrawObject(X, Z, O, R : LongInt; Lut : LongInt);
Var H, Hh, C, Fl, S, Sx, Sy, K, I : LongInt;
Begin
  I := TI(X, Z);
  H := GroundAt(X * FP + FP Div 2, Z * FP + FP Div 2);
  If IsWater(Ter[I]) Then H := MinH(X, Z) * FP - FP Div 2;
  If O = O_TUNNEL Then H := MinH(X, Z) * FP - FP;
  W2S(X * FP + FP Div 2, Z * FP + FP Div 2, H, Sx, Sy);
  Hh := (R + Rot) And 3;
  Case Hh Of
    0 : Begin C := 0; Fl := 0; End;
    3 : Begin C := 1; Fl := 0; End;
    1 : Begin C := 0; Fl := 1; End;
  Else
    Begin C := 1; Fl := 1; End;
  End;
  If (HideObj <> 0) And (Lut = 0) Then
  Begin
    Oval(Sx, Sy, TW Div 8 + 1, TW Div 16 + 1, Col(R_OLIVE, 2));
    Exit;
  End;
  S := ObSprite(O, Zi, C, False);
  LutReset;
  If Lut = 1 Then Move(GoodT, SprLut, 256)
  Else If Lut = 2 Then Move(BadT, SprLut, 256);
  If S >= 0 Then DrawSprite(S, Sx, Sy, Fl, Dv, 30000, 0)
  Else
  Begin
    OvalT(Sx, Sy, TW Div 4, TW Div 8, DarkT);
    Rect(Sx - TW Div 8, Sy - TW Div 3, Sx + TW Div 8, Sy, Col(R_WOOD, 4));
  End;
  LutReset;
End;

{ dechets sur une case }
Procedure DrawLitter(A, B, I, N : LongInt);
Var K, Sx, Sy, Px, Py, C : LongInt;
Begin
  Sx := ScrX(A * FP + FP Div 2, B * FP + FP Div 2);
  Sy := ScrY(A * FP + FP Div 2, B * FP + FP Div 2, TileH4(I Mod MW, I Div MW) * FP Div 4);
  For K := 0 To MinI(N, 6) * 2 - 1 Do
  Begin
    Px := Sx + (Hash(I, K, 1) Mod (TW Div 2)) - TW Div 4;
    Py := Sy + (Hash(I, K, 2) Mod (TW Div 4)) - TW Div 8;
    If Encl[I] = 0 Then
    Begin
      C := Hash(I, K, 3) Mod 3;
      If C = 0 Then C := C_WHITE Else If C = 1 Then C := C_RED Else C := C_YELLOW;
      Pix(Px, Py, C); Pix(Px + 1, Py, C_LGRAY);
      If Zoom = 2 Then Pix(Px, Py + 1, C);
    End
    Else
    Begin
      Pix(Px, Py, Col(R_BROWN, 1)); Pix(Px + 1, Py, Col(R_BROWN, 2));
      If Zoom = 2 Then Begin Pix(Px, Py - 1, Col(R_BROWN, 3)); Pix(Px + 1, Py - 1, Col(R_BROWN, 1)); End;
    End;
  End;
End;

{ contour d'une case (curseur) }
Procedure TileOutline(X, Z, C : LongInt);
Var A, B, X0, Y0, X1, Y1, X2, Y2, X3, Y3 : LongInt;
Begin
  W2DTile(X, Z, A, B);
  X0 := ScrX(A * FP, B * FP); Y0 := ScrY(A * FP, B * FP, CornerH(A, B) * FP);
  X1 := ScrX((A + 1) * FP, B * FP); Y1 := ScrY((A + 1) * FP, B * FP, CornerH(A + 1, B) * FP);
  X2 := ScrX((A + 1) * FP, (B + 1) * FP); Y2 := ScrY((A + 1) * FP, (B + 1) * FP, CornerH(A + 1, B + 1) * FP);
  X3 := ScrX(A * FP, (B + 1) * FP); Y3 := ScrY(A * FP, (B + 1) * FP, CornerH(A, B + 1) * FP);
  Line(X0, Y0, X1, Y1, C); Line(X1, Y1, X2, Y2, C); Line(X2, Y2, X3, Y3, C); Line(X3, Y3, X0, Y0, C);
End;

{ arete du monde (case X, Z ; North : bord nord, sinon ouest) }
Procedure EdgeLine(X, Z : LongInt; North : Boolean; C : LongInt);
Var Px1, Pz1, Px2, Pz2, Sx1, Sy1, Sx2, Sy2 : LongInt;
Begin
  Px1 := X * FP; Pz1 := Z * FP;
  If North Then Begin Px2 := Px1 + FP; Pz2 := Pz1; End Else Begin Px2 := Px1; Pz2 := Pz1 + FP; End;
  W2S(Px1, Pz1, Hgt[HI(Px1 Div FP, Pz1 Div FP)] * FP, Sx1, Sy1);
  W2S(Px2, Pz2, Hgt[HI(Px2 Div FP, Pz2 Div FP)] * FP, Sx2, Sy2);
  Line(Sx1, Sy1, Sx2, Sy2, C); Line(Sx1, Sy1 - 1, Sx2, Sy2 - 1, C);
  Line(Sx1, Sy1 - TW Div 3, Sx2, Sy2 - TW Div 3, C);
  Line(Sx1, Sy1, Sx1, Sy1 - TW Div 3, C); Line(Sx2, Sy2, Sx2, Sy2 - TW Div 3, C);
End;

{ range une entite dans la liste de sa case (triee par profondeur) }
Procedure LinkEnt(E, Px, Pz : LongInt);
Var I, Da, Db, P, Q : LongInt;
Begin
  If (Px < 0) Or (Pz < 0) Or (Px >= MW * FP) Or (Pz >= MH * FP) Then Exit;
  I := TI(Px Div FP, Pz Div FP);
  W2D(Px, Pz, Da, Db);
  ElDp[E] := Da + Db;
  P := TileHd[I]; Q := -1;
  While (P >= 0) And (ElDp[P] <= ElDp[E]) Do
  Begin
    Q := P; P := ElNx[P];
  End;
  ElNx[E] := P;
  If Q < 0 Then TileHd[I] := E Else ElNx[Q] := E;
End;

Var
  CursorHook : LongInt;   { 1 : le curseur d'outil est dessine apres les entites }

Procedure DrawCursor; Forward;

Procedure RenderView;
Var S, K, A, B, X, Z, I, E, F, Nx, Nz, P, T, Cond : LongInt; North : Boolean;
Begin
  If NeedBg <> 0 Then RenderBg;
  Move(Bg^, Fb^, FbW * CH);
  Target(Fb, FbW, CH, 1);
  SetClip(0, 0, VW - 1, VH - 1);
  { listes d'entites par case }
  FillChar(TileHd, SizeOf(TileHd), $FF);        { -1 partout (demande 278) }
  For K := 0 To NAn - 1 Do LinkEnt(K, AnX[K], AnZ[K]);
  For K := 0 To NVi - 1 Do LinkEnt(EL_VIS + K, ViX[K], ViZ[K]);
  For K := 0 To NSt - 1 Do LinkEnt(EL_STAFF + K, StX[K], StZ[K]);
  If ViewOn >= 0 Then LinkEnt(EL_PLAYER, PlX, PlZ);
  VisRange;
  For S := VsMin To VsMax Do
  Begin
    K := VkMin;
    If ((S + K) And 1) <> 0 Then Inc(K);
    While K <= VkMax Do
    Begin
      A := (S + K) Div 2; B := (S - K) Div 2;
      K := K + 2;
      If (A < 0) Or (B < 0) Or (A >= MW) Or (B >= MH) Then Continue;
      D2WTile(A, B, X, Z);
      I := TI(X, Z);
      { clotures des aretes arriere }
      If A > 0 Then
      Begin
        D2WTile(A - 1, B, Nx, Nz);
        F := FenceBetween(X, Z, Nx, Nz);
        If F <> 0 Then
        Begin
          FenceCell(X, Z, Nx, Nz, P, North);
          If Nz = Z Then Cond := FenCW[P] Else Cond := FenCN[P];
          DrawFenceEdge(A, B, 0, F, Cond);
        End;
      End;
      If B > 0 Then
      Begin
        D2WTile(A, B - 1, Nx, Nz);
        F := FenceBetween(X, Z, Nx, Nz);
        If F <> 0 Then
        Begin
          FenceCell(X, Z, Nx, Nz, P, North);
          If Nz = Z Then Cond := FenCW[P] Else Cond := FenCN[P];
          DrawFenceEdge(A, B, 1, F, Cond);
        End;
      End;
      If Litter[I] > 0 Then DrawLitter(A, B, I, Litter[I]);
      { personnes dans le tunnel : avant la voute de verre }
      If ObjT[I] = O_TUNNEL + 1 Then
      Begin
        E := TileHd[I];
        While E >= 0 Do
        Begin
          If (E >= EL_VIS) And (E < EL_STAFF) Then DrawVisitor(E - EL_VIS)
          Else If (E >= EL_STAFF) And (E < EL_PLAYER) Then DrawStaff(E - EL_STAFF)
          Else If E = EL_PLAYER Then DrawPlayer;
          E := ElNx[E];
        End;
      End;
      If ObjT[I] > 0 Then DrawObject(X, Z, ObjT[I] - 1, ObjR[I], 0);
      E := TileHd[I];
      While E >= 0 Do
      Begin
        If E < EL_VIS Then DrawAnimal(E)
        Else If ObjT[I] <> O_TUNNEL + 1 Then
        Begin
          If E < EL_STAFF Then DrawVisitor(E - EL_VIS)
          Else If E < EL_PLAYER Then DrawStaff(E - EL_STAFF)
          Else DrawPlayer;
        End;
        E := ElNx[E];
      End;
    End;
  End;
  DrawCursor;
  NoClip;
End;

{ ==================================================================== }
{ Interface : palette d'outils, barre d'etat, mini-carte               }
{ ==================================================================== }

Const
  CT_INFO = 0; CT_TER = 1; CT_RELIEF = 2; CT_FENCE = 3; CT_PATH = 4; CT_PLANT = 5; CT_SHELT = 6; CT_FAC = 7;
  CT_MARINE = 8; CT_ANIMAL = 9; CT_STAFF = 10; CT_DEMOL = 11;
  NCAT = 12;
  CatName : Array[0..NCAT - 1] Of String[24] = (
    'Informations', 'Terrain', 'Relief', 'Cl'#147'tures', 'All'#130'es', 'Plantes et rochers', 'Abris et jouets',
    'Pour les visiteurs', 'Bassins et marins', 'Animaux', 'Personnel', 'D'#130'molir');
  CatHelp : Array[0..NCAT - 1] Of String[72] = (
    'Cliquez sur un animal, une personne ou un objet pour voir sa fiche.',
    'Glissez pour peindre un rectangle de terrain.',
    'Cliquez ou glissez : monter, abaisser ou aplanir le sol.',
    'Glissez : enclos ferm'#130' autour du rectangle ; clic : un seul c'#147't'#130'.',
    'Glissez pour tracer les all'#130'es des visiteurs.',
    'Cliquez pour planter ; R : tourner.',
    'Abris et jouets pour les enclos ; R : tourner.',
    'Kiosques, toilettes, bancs... pr'#138's des all'#130'es ; R : tourner.',
    'Tunnel sur l''eau, baignade au bord d''un bassin.',
    'Cliquez dans un enclos pour y placer l''animal.',
    'Cliquez sur une case pour embaucher et placer l''employ'#130'.',
    'Cliquez ou glissez pour d'#130'molir (remboursement partiel).');

Var
  Tool, ToolItem, ListTop, ListRows : LongInt;
  ItN : LongInt;
  ItV, ItPr, ItLock : Array[0..63] Of LongInt;
  ItNm : Array[0..63] Of String[30];
  MsX, MsY, MsIn : LongInt;
  HelpS : String[90];
  PalY0, ListY0, MiniX, MiniY : LongInt;

Function Locked(Tier : LongInt) : Boolean;
Begin
  Locked := (FreeMode = 0) And (Tier > ResLevel);
End;

Procedure ItAdd(V, Pr : LongInt; Nm : String; Lk : Boolean);
Begin
  If ItN > 63 Then Exit;
  ItV[ItN] := V; ItPr[ItN] := Pr; ItNm[ItN] := Nm; ItLock[ItN] := Ord(Lk);
  Inc(ItN);
End;

Procedure BuildItems;
Var K : LongInt;
Begin
  ItN := 0;
  Case Tool Of
    CT_TER : For K := 0 To T_MARSH Do ItAdd(K, TerPrice[K], TerName[K], False);
    CT_RELIEF :
      Begin
        ItAdd(0, 10, 'Monter', False); ItAdd(1, 10, 'Abaisser', False); ItAdd(2, 10, 'Aplanir', False);
      End;
    CT_FENCE :
      Begin
        For K := 1 To NFT - 1 Do ItAdd(K, FtPrice[K], FtName[K], Locked(FtTier[K]));
        ItAdd(16, 50, 'Porte (sur une cl'#147'ture)', False);
      End;
    CT_PATH :
      Begin
        ItAdd(0, TerPrice[T_PATH], 'All'#130'e', False); ItAdd(1, 0, 'Effacer l''all'#130'e', False);
      End;
    CT_PLANT, CT_SHELT, CT_FAC, CT_MARINE :
      For K := 0 To NOBJ - 1 Do
      Begin
        If (K = O_ENTRY) Then Continue;
        If ((Tool = CT_PLANT) And ((ObjCat[K] = OC_PLANT) Or (ObjCat[K] = OC_ROCK)) And (K <> O_ICEBERG)) Or
           ((Tool = CT_SHELT) And ((ObjCat[K] = OC_SHELTER) Or (ObjCat[K] = OC_TOY))) Or
           ((Tool = CT_FAC) And ((ObjCat[K] = OC_FAC) Or (ObjCat[K] = OC_DECO)) And (K <> O_STAFF)) Or
           ((Tool = CT_MARINE) And ((ObjCat[K] = OC_MARINE) Or (K = O_ICEBERG))) Then
          ItAdd(K, ObjPrice[K], ObjName[K], Locked(ObjTier[K]));
      End;
    CT_ANIMAL : For K := 0 To NSP - 1 Do ItAdd(K, SpPrice[K], SpName[K], Locked(SpTier[K]));
    CT_STAFF : For K := 0 To NSTK - 1 Do ItAdd(K, StSalary[K], StName[K], False);
  End;
  If CT_MARINE = Tool Then
  Begin
    ItAdd(1000 + T_FRESH, TerPrice[T_FRESH], 'Eau douce (terrain)', False);
    ItAdd(1000 + T_SALT, TerPrice[T_SALT], 'Eau sal'#130'e (terrain)', False);
  End;
  If ToolItem >= ItN Then ToolItem := 0;
End;

Procedure SetTool(T : LongInt);
Begin
  If Tool <> T Then
  Begin
    Tool := T; ToolItem := 0; ListTop := 0;
  End;
  BuildItems;
  GhostRot := 0;
  NeedPanel := 1;
End;

Function Money2(V : LongInt) : String;
Begin
  Money2 := NStr(V) + ' $';
End;

Procedure RText(Xr, Y : LongInt; S : String; C : LongInt);
Begin
  Text(Xr - Length(S) * 8, Y, S, C);
End;

{ ---- icones de la palette (dessin) ---- }

Procedure DrawIcon(K, X, Y : LongInt);
Var Cx, Cy, I : LongInt;
Begin
  Cx := X + 18; Cy := Y + 14;
  Case K Of
    CT_INFO :
      Begin
        Disc(Cx, Cy, 10, C_BLUEL); Ring(Cx, Cy, 10, C_TITLE);
        Rect(Cx - 1, Cy - 2, Cx + 1, Cy + 6, C_WHITE); Rect(Cx - 1, Cy - 6, Cx + 1, Cy - 5, C_WHITE);
      End;
    CT_TER :
      Begin
        Tri2(Cx - 14, Cy, Cx, Cy - 7, Cx + 14, Cy, Col(R_GRASS, 4)); Tri2(Cx - 14, Cy, Cx, Cy + 7, Cx + 14, Cy, Col(R_GRASS, 5));
        Tri2(Cx - 14, Cy, Cx, Cy + 7, Cx, Cy + 12, Col(R_DIRT, 4)); Tri2(Cx - 14, Cy, Cx - 14, Cy + 5, Cx, Cy + 12, Col(R_DIRT, 4));
        Tri2(Cx + 14, Cy, Cx, Cy + 7, Cx, Cy + 12, Col(R_DIRT, 2)); Tri2(Cx + 14, Cy, Cx + 14, Cy + 5, Cx, Cy + 12, Col(R_DIRT, 2));
      End;
    CT_RELIEF :
      Begin
        Tri2(Cx - 15, Cy + 10, Cx - 3, Cy - 9, Cx + 9, Cy + 10, Col(R_ROCK, 4));
        Tri2(Cx - 3, Cy + 10, Cx + 6, Cy - 3, Cx + 15, Cy + 10, Col(R_ROCK, 3));
        Tri2(Cx - 7, Cy - 3, Cx - 3, Cy - 9, Cx + 1, Cy - 3, C_WHITE);
        Tri2(Cx + 10, Cy - 9, Cx + 6, Cy - 14, Cx + 14, Cy - 14, C_GREEN);
      End;
    CT_FENCE :
      Begin
        For I := 0 To 3 Do Rect(Cx - 14 + I * 9, Cy - 9, Cx - 12 + I * 9, Cy + 10, Col(R_WOOD, 3 + (I And 1)));
        Rect(Cx - 16, Cy - 5, Cx + 15, Cy - 3, Col(R_WOOD, 5)); Rect(Cx - 16, Cy + 3, Cx + 15, Cy + 5, Col(R_WOOD, 5));
      End;
    CT_PATH :
      Begin
        Tri2(Cx - 15, Cy, Cx, Cy - 8, Cx + 15, Cy, Col(R_CONC, 5)); Tri2(Cx - 15, Cy, Cx, Cy + 8, Cx + 15, Cy, Col(R_CONC, 4));
        Line(Cx - 7, Cy - 4, Cx + 8, Cy + 4, Col(R_CONC, 2)); Line(Cx - 8, Cy + 4, Cx + 7, Cy - 4, Col(R_CONC, 2));
      End;
    CT_PLANT :
      Begin
        Rect(Cx - 2, Cy, Cx + 2, Cy + 11, Col(R_WOOD, 3));
        Disc(Cx, Cy - 4, 9, Col(R_FOLI, 4)); Disc(Cx - 4, Cy - 7, 4, Col(R_FOLI, 6)); Disc(Cx + 5, Cy - 1, 3, Col(R_FOLI, 2));
        Oval(Cx + 11, Cy + 9, 5, 3, Col(R_ROCK, 4));
      End;
    CT_SHELT :
      Begin
        Tri2(Cx - 14, Cy, Cx - 2, Cy - 11, Cx + 10, Cy, Col(R_SAVAN, 5));
        Rect(Cx - 11, Cy, Cx + 7, Cy + 10, Col(R_WOOD, 4)); Rect(Cx - 5, Cy + 3, Cx + 1, Cy + 10, Col(R_WOOD, 1));
        Disc(Cx + 12, Cy + 7, 4, C_RED); Pix(Cx + 11, Cy + 5, C_WHITE);
      End;
    CT_FAC :
      Begin
        Rect(Cx - 11, Cy - 2, Cx + 11, Cy + 11, Col(R_CREAM, 5));
        For I := 0 To 5 Do
          If (I And 1) = 0 Then Rect(Cx - 13 + I * 4 + 1, Cy - 8, Cx - 13 + I * 4 + 4, Cy - 2, C_RED)
          Else Rect(Cx - 13 + I * 4 + 1, Cy - 8, Cx - 13 + I * 4 + 4, Cy - 2, C_WHITE);
        Rect(Cx - 8, Cy + 2, Cx + 8, Cy + 5, Col(R_WOOD, 2));
        Disc(Cx + 13, Cy - 9, 3, C_YELLOW);
      End;
    CT_MARINE :
      Begin
        Rect(Cx - 15, Cy + 2, Cx + 15, Cy + 11, Col(R_SEA, 4));
        For I := 0 To 3 Do Line(Cx - 14 + I * 8, Cy + 2, Cx - 10 + I * 8, Cy, C_FOAM);
        Tri2(Cx - 4, Cy + 2, Cx + 1, Cy - 11, Cx + 6, Cy + 2, Col(R_GRAY, 3));
      End;
    CT_ANIMAL :
      Begin
        Oval(Cx, Cy + 5, 7, 6, Col(R_BROWN, 3));
        Disc(Cx - 9, Cy - 3, 3, Col(R_BROWN, 3)); Disc(Cx - 3, Cy - 8, 3, Col(R_BROWN, 3));
        Disc(Cx + 3, Cy - 8, 3, Col(R_BROWN, 3)); Disc(Cx + 9, Cy - 3, 3, Col(R_BROWN, 3));
      End;
    CT_STAFF :
      Begin
        Rect(Cx - 6, Cy + 2, Cx + 6, Cy + 12, Col(R_KHAKI, 4));
        Disc(Cx, Cy - 4, 6, Col(R_SKIN, 5)); Ring(Cx, Cy - 4, 6, C_BLACK);
        Rect(Cx - 10, Cy - 10, Cx + 10, Cy - 9, Col(R_KHAKI, 3)); Oval(Cx, Cy - 11, 6, 3, Col(R_KHAKI, 4));
        Pix(Cx - 2, Cy - 4, C_BLACK); Pix(Cx + 2, Cy - 4, C_BLACK);
      End;
    CT_DEMOL :
      Begin
        Rect(Cx - 3, Cy - 2, Cx + 2, Cy + 12, Col(R_WOOD, 3));
        Rect(Cx - 11, Cy - 10, Cx + 9, Cy - 3, Col(R_GRAY, 2)); Rect(Cx - 11, Cy - 10, Cx + 9, Cy - 9, Col(R_GRAY, 5));
        Line(Cx + 8, Cy + 2, Cx + 14, Cy + 9, C_RED); Line(Cx + 14, Cy + 2, Cx + 8, Cy + 9, C_RED);
      End;
  End;
End;

{ ---- mini-carte ---- }

Procedure BuildMini;
Var X, Z, I, C, T, K, A, B : LongInt;
Begin
  For Z := 0 To MH - 1 Do
    For X := 0 To MW - 1 Do
    Begin
      I := TI(X, Z);
      T := Ter[I];
      C := Col(TerRamp[T], 4);
      If Winter And (T <= T_MARSH) And Not IsWater(T) And (T <> T_SAND) And (T <> T_ROCK) And (T <> T_DIRT) Then
        C := Col(R_WHITE, 5);
      If ObjT[I] > 0 Then
      Begin
        K := ObjCat[ObjT[I] - 1];
        If K = OC_PLANT Then C := Col(R_FOLI, 2) Else If K = OC_FAC Then C := C_ORANGE Else C := Col(R_GRAY, 3);
      End;
      If (FenN[I] <> 0) Or (FenW[I] <> 0) Then C := Col(R_BROWN, 2);
      W2DTile(X, Z, A, B);
      MiniImg[B * MW + A] := C;
    End;
  For K := 0 To NAn - 1 Do
  Begin
    W2DTile(AnX[K] Div FP, AnZ[K] Div FP, A, B);
    If (A >= 0) And (B >= 0) And (A < MW) And (B < MH) Then MiniImg[B * MW + A] := C_YELLOW;
  End;
End;

Procedure DrawMini(X0, Y0 : LongInt);
Var A, B, K, Ca, Cb, Da, Db : LongInt;
Begin
  If (MiniT <= 0) Then
  Begin
    BuildMini; MiniT := 40;
  End;
  Dec(MiniT);
  Bevel(X0 - 2, Y0 - 2, X0 + MW + 1, Y0 + MH + 1, C_DGRAY, C_WHITE);
  Bevel(X0 - 1, Y0 - 1, X0 + MW, Y0 + MH, C_BLACK, C_LGRAY);
  For B := 0 To MH - 1 Do
  Begin
    K := RowA(Y0 + B) + X0;
    If (Y0 + B < 0) Or (Y0 + B >= CH) Then Continue;
    Move(MiniImg[B * MW], TgtP^[K], MW);           { une ligne (demande 278) }
  End;
  { personnes }
  For K := 0 To NVi - 1 Do
  Begin
    W2DTile(ViX[K] Div FP, ViZ[K] Div FP, A, B);
    Pix(X0 + A, Y0 + B, C_RED);
  End;
  { cadre de la vue : centre et etendue approximative }
  W2D(CamX, CamZ, Da, Db);
  Ca := Da Div FP; Cb := Db Div FP;
  K := VW * 2 Div TW Div 2;
  A := VH * 4 Div TW Div 2;
  { la vue est un losange dans l'espace des cases : on trace son contour }
  Line(X0 + Ca - (K + A) Div 2, Y0 + Cb + (K - A) Div 2, X0 + Ca + (K - A) Div 2, Y0 + Cb - (K + A) Div 2, C_WHITE);
  Line(X0 + Ca + (K - A) Div 2, Y0 + Cb - (K + A) Div 2, X0 + Ca + (K + A) Div 2, Y0 + Cb - (K - A) Div 2, C_WHITE);
  Line(X0 + Ca + (K + A) Div 2, Y0 + Cb - (K - A) Div 2, X0 + Ca - (K - A) Div 2, Y0 + Cb + (K + A) Div 2, C_WHITE);
  Line(X0 + Ca - (K - A) Div 2, Y0 + Cb + (K + A) Div 2, X0 + Ca - (K + A) Div 2, Y0 + Cb + (K - A) Div 2, C_WHITE);
End;

{ ---- palette ---- }

Procedure DrawPalette;
Var X0, K, X, Y, R, C, Lb, N : LongInt; S : String;
Begin
  X0 := VW;
  SetClip(X0, 0, CW - 1, VH - 1);
  Rect(X0, 0, CW - 1, VH - 1, C_GRAY);
  Bevel(X0, 0, CW - 1, VH - 1, C_WHITE, C_DGRAY);
  Line(X0, 0, X0, VH - 1, C_BLACK);
  For K := 0 To NCAT - 1 Do
  Begin
    X := X0 + 4 + (K Mod 4) * 40; Y := 4 + (K Div 4) * 33;
    ButtonFace(X, Y, X + 37, Y + 30, K = Tool);
    DrawIcon(K, X + 1, Y + 2);
  End;
  Y := 4 + 3 * 33 + 2;
  Rect(X0 + 3, Y, CW - 4, Y + 17, C_TITLE);
  TextB(X0 + 7, Y + 1, Fit(CatName[Tool], 18), C_WHITE);
  ListY0 := Y + 20;
  Lb := VH - MH - 12;
  If ShowMap = 0 Then Lb := VH - 40;
  ListRows := MaxI(1, (Lb - ListY0 - 2) Div 16);
  BuildItems;
  If ItN = 0 Then
  Begin
    { aide de l'outil }
    S := CatHelp[Tool];
    Y := ListY0 + 2; N := 0;
    While (Length(S) > 0) And (N < ListRows) Do
    Begin
      R := MinI(Length(S), 19);
      If R < Length(S) Then
        While (R > 1) And (S[R] <> ' ') Do Dec(R);
      Text(X0 + 6, Y, Copy(S, 1, R), C_TEXT);
      Delete(S, 1, R);
      Y := Y + 16; Inc(N);
    End;
  End
  Else
  Begin
    Rect(X0 + 3, ListY0, CW - 4, ListY0 + ListRows * 16 + 3, C_WHITE);
    Bevel(X0 + 3, ListY0, CW - 4, ListY0 + ListRows * 16 + 3, C_DGRAY, C_WHITE);
    If ToolItem < ListTop Then ListTop := ToolItem;
    If ToolItem >= ListTop + ListRows Then ListTop := ToolItem - ListRows + 1;
    ListTop := Clamp(ListTop, 0, MaxI(0, ItN - ListRows));
    For R := 0 To ListRows - 1 Do
    Begin
      K := ListTop + R;
      If K >= ItN Then Break;
      Y := ListY0 + 2 + R * 16;
      If ItLock[K] <> 0 Then C := C_DIM Else C := C_TEXT;
      If K = ToolItem Then
      Begin
        Rect(X0 + 5, Y, CW - 16, Y + 15, C_TITLE);
        C := C_WHITE;
      End;
      Text(X0 + 7, Y, Fit(ItNm[K], 18), C);
    End;
    { barre de defilement }
    If ItN > ListRows Then
    Begin
      Rect(CW - 14, ListY0 + 2, CW - 6, ListY0 + ListRows * 16 + 1, C_LGRAY);
      K := ListY0 + 2 + (ListRows * 16 - 12) * ListTop Div MaxI(1, ItN - ListRows);
      ButtonFace(CW - 14, K, CW - 6, K + 11, False);
    End;
    { prix de l'element choisi }
    Y := ListY0 + ListRows * 16 + 6;
    If (ToolItem < ItN) And (Y + 14 < Lb + 8) Then
    Begin
      If ItLock[ToolItem] <> 0 Then Text(X0 + 6, Y, 'Recherche requise', C_RED)
      Else If Tool = CT_STAFF Then Text(X0 + 6, Y, Money2(ItPr[ToolItem]) + '/mois', C_TEXT)
      Else Text(X0 + 6, Y, 'Prix : ' + Money2(ItPr[ToolItem]), C_TEXT);
    End;
  End;
  If ShowMap <> 0 Then
  Begin
    MiniX := X0 + (PalW - MW) Div 2; MiniY := VH - MH - 6;
    DrawMini(MiniX, MiniY);
  End;
  NoClip;
End;

{ ---- barre d'etat ---- }

Var
  SpeedX, RotX : LongInt;

Procedure Star(X, Y : LongInt; Full : Boolean);
Var C : LongInt;
Begin
  If Full Then C := C_GOLD Else C := C_LGRAY;
  Tri2(X, Y - 6, X - 6, Y + 4, X + 6, Y + 4, C);
  Tri2(X, Y + 7, X - 6, Y - 2, X + 6, Y - 2, C);
  If Full Then Pix(X, Y, C_YELLOW);
End;

Procedure DrawStatus;
Var Y, X, K, C : LongInt;
Begin
  Y := VH;
  NoClip;
  Rect(0, Y, CW - 1, CH - 1, C_GRAY);
  Line(0, Y, CW - 1, Y, C_WHITE);
  { argent }
  X := 4;
  Bevel(X, Y + 3, X + 112, Y + 20, C_DGRAY, C_WHITE);
  If Money < 0 Then C := C_RED Else C := C_GREENDK;
  If FreeMode <> 0 Then Text(X + 4, Y + 4, 'Mode libre', C_GREENDK)
  Else RText(X + 108, Y + 4, Money2(Money), C);
  X := X + 118;
  Bevel(X, Y + 3, X + 156, Y + 20, C_DGRAY, C_WHITE);
  Text(X + 4, Y + 4, Fit(DateStr(Day), 19), C_TEXT);
  X := X + 162;
  Bevel(X, Y + 3, X + 74, Y + 20, C_DGRAY, C_WHITE);
  { petit bonhomme + nombre }
  Disc(X + 8, Y + 8, 3, Col(R_SKIN, 5)); Rect(X + 5, Y + 12, X + 11, Y + 18, C_RED);
  Text(X + 16, Y + 4, IStr(NVi), C_TEXT);
  X := X + 80;
  For K := 0 To 4 Do Star(X + 8 + K * 14, Y + 11, Rating >= 10 + K * 20);
  X := X + 76;
  { vitesse }
  SpeedX := X;
  For K := 0 To 2 Do
  Begin
    ButtonFace(X + K * 20, Y + 3, X + K * 20 + 18, Y + 20, Speed = K);
    C := C_TEXT;
    Case K Of
      0 : Begin Rect(X + 6, Y + 7, X + 7, Y + 16, C); Rect(X + 11, Y + 7, X + 12, Y + 16, C); End;
      1 : Tri2(X + 26, Y + 7, X + 26, Y + 16, X + 32, Y + 11, C);
    Else
      Begin
        Tri2(X + 44, Y + 7, X + 44, Y + 16, X + 49, Y + 11, C); Tri2(X + 50, Y + 7, X + 50, Y + 16, X + 55, Y + 11, C);
      End;
    End;
  End;
  X := X + 62;
  RotX := X;
  If X + 84 < CW Then
  Begin
    ButtonFace(X, Y + 3, X + 18, Y + 20, False); Text(X + 5, Y + 4, '<', C_TEXT);
    ButtonFace(X + 20, Y + 3, X + 38, Y + 20, False); Text(X + 25, Y + 4, '>', C_TEXT);
    ButtonFace(X + 42, Y + 3, X + 60, Y + 20, False); Text(X + 47, Y + 4, '+', C_TEXT);
    ButtonFace(X + 62, Y + 3, X + 80, Y + 20, False); Text(X + 67, Y + 4, '-', C_TEXT);
  End;
  If X + 90 < CW - 60 Then
  Begin
    { message ou aide }
    Text(X + 88, Y + 4, Fit(HelpS, (CW - X - 92) Div 8), C_TEXT);
  End;
End;

{ bandeau des nouvelles et infos en haut de la vue }
Procedure DrawOverlay;
Var W, X, K, Y : LongInt; S, S2 : String;
Begin
  SetClip(0, 0, VW - 1, VH - 1);
  If (TickerT > 0) And (NewsN > 0) Then
  Begin
    S := NewsS[0];
    { trop long pour une ligne : coupe au dernier espace, deux lignes }
    K := (VW - 20) Div 8;
    S2 := '';
    If (Length(S) > K) And (K > 8) Then
    Begin
      Y := K;
      While (Y > K Div 2) And (S[Y] <> ' ') Do Dec(Y);
      If S[Y] <> ' ' Then Y := K;
      S2 := Copy(S, Y + 1, 255);
      S := Copy(S, 1, Y - 1);
    End;
    W := MinI(VW - 8, MaxI(Length(S), Length(S2)) * 8 + 12);
    X := (VW - W) Div 2;
    If S2 = '' Then Y := 23 Else Y := 41;
    RectT(X, 4, X + W, Y, DarkT);
    RectT(X, 4, X + W, Y, DarkT);
    Frame2(X, 4, X + W, Y, C_GOLD);
    Text(X + 6, 6, Fit(S, (W - 12) Div 8), C_WHITE);
    If S2 <> '' Then Text(X + 6, 24, Fit(S2, (W - 12) Div 8), C_WHITE);
  End;
  If ViewOn >= 0 Then
  Begin
    If ViewOn = 0 Then S := 'Visiteur' Else S := 'Gardien';
    S2 := S + ' : fl'#138'ches pour marcher, Espace : action, V : quitter';
    If Length(S2) * 8 + 8 <= VW Then S := S2 Else S := S + ' : fl'#138'ches, Espace : action, V : quitter';
    RectT(0, VH - 20, MinI(VW - 1, Length(S) * 8 + 8), VH - 1, DarkT);
    Text(4, VH - 18, Fit(S, (VW - 8) Div 8), C_YELLOW);
  End;
  If Speed = 0 Then
  Begin
    K := (VW - 72) Div 2;
    RectT(K, 30, K + 72, 50, DarkT);
    TextB(K + 12, 32, 'PAUSE', C_WHITE);
  End;
  { mode Demonstration (demande 312) : bandeau en bas a gauche }
  If DemoOn <> 0 Then
  Begin
    S := 'Touche ou clic : fin de la d'#130'monstration';
    W := MinI(VW - 2, MaxI(MaxI(Length(S), Length(DmMsg)), 13) * 8 + 12);
    RectT(0, VH - 56, W, VH - 1, DarkT);
    Frame2(0, VH - 56, W, VH - 1, C_GOLD);
    TextB(6, VH - 54, 'D'#144'MONSTRATION', C_YELLOW);
    Text(6, VH - 37, Fit(DmMsg, (W - 10) Div 8), C_WHITE);
    Text(6, VH - 19, Fit(S, (W - 10) Div 8), C_LGRAY);
  End;
  If RqN > 0 Then
  Begin
    S := 'Dessin des animaux... ' + IStr(RqN);
    { au-dessus de l'aide du mode visiteur }
    If ViewOn >= 0 Then Y := 21 Else Y := 0;
    { et au-dessus du bandeau de la demonstration }
    If DemoOn <> 0 Then Y := 57;
    RectT(VW - Length(S) * 8 - 10, VH - 20 - Y, VW - 1, VH - 1 - Y, DarkT);
    Text(VW - Length(S) * 8 - 6, VH - 18 - Y, S, C_LGRAY);
  End;
  NoClip;
End;

{ ==================================================================== }
{ Boites de dialogue dessinees dans la fenetre (style OS/2 Warp)       }
{ ==================================================================== }

Const
  DK_NONE = 0; DK_CATALOG = 1; DK_FIN = 2; DK_RATING = 3; DK_GOALS = 4; DK_STATS = 5; DK_PRICE = 6;
  DK_HIRE = 7; DK_STAFF = 8; DK_ANLIST = 9; DK_RESEARCH = 10; DK_ANIMAL = 11; DK_VISITOR = 12;
  DK_STAFFI = 13; DK_NEW = 14; DK_SAVE = 15; DK_LOAD = 16; DK_TUNNEL = 17; DK_ENCY = 18; DK_OBJ = 19;
  DK_ENCL = 20;
  { boutons }
  B_CLOSE = 1; B_OK = 2; B_BUY = 3; B_PREV = 4; B_NEXT = 5; B_SELL = 6; B_FIRE = 7; B_MINUS = 8; B_PLUS = 9;
  B_MINUS5 = 10; B_PLUS5 = 11; B_START = 12; B_UP = 13; B_DOWN = 14; B_ROT = 15; B_FOLLOW = 16;
  B_ROW = 100; B_HIRE = 200; B_SLOT = 300; B_MAP = 400; B_MODE = 500; B_FIRE2 = 600;

Var
  DlgK, DlgX, DlgY, DlgW, DlgH, DlgSel, DlgTop, DlgA, DlgB, DlgT : LongInt;
  BtN : LongInt;
  BtX1, BtY1, BtX2, BtY2, BtId : Array[0..63] Of LongInt;
  NewMap, NewMode : LongInt;
  SlotInfo : Array[0..3] Of String[60];

Procedure BtAdd(X1, Y1, X2, Y2, Id : LongInt);
Begin
  If BtN > 63 Then Exit;
  BtX1[BtN] := DlgX + X1; BtY1[BtN] := DlgY + Y1; BtX2[BtN] := DlgX + X2; BtY2[BtN] := DlgY + Y2; BtId[BtN] := Id;
  Inc(BtN);
End;

Procedure DBtn(X1, Y1, X2, Y2 : LongInt; S : String; Id : LongInt; On : Boolean);
Begin
  PushButton(DlgX + X1, DlgY + Y1, DlgX + X2, DlgY + Y2, S, On, Id = B_OK);
  If On Then BtAdd(X1, Y1, X2, Y2, Id);
End;

Procedure DTx(X, Y : LongInt; S : String; C : LongInt);
Begin
  Text(DlgX + X, DlgY + Y, S, C);
End;

Procedure DTxB(X, Y : LongInt; S : String; C : LongInt);
Begin
  TextB(DlgX + X, DlgY + Y, S, C);
End;

Procedure DTxR(Xr, Y : LongInt; S : String; C : LongInt);
Begin
  RText(DlgX + Xr, DlgY + Y, S, C);
End;

{ cadre de dialogue centre ; zone utile sous la barre de titre }
Procedure DlgFrame(Title : String; W, H : LongInt);
Begin
  NoClip;
  BtN := 0;
  W := MinI(W, CW - 4); H := MinI(H, CH - 4);
  DlgW := W; DlgH := H;
  DlgX := (CW - W) Div 2; DlgY := MaxI(0, (CH - H) Div 2);
  { ombre }
  RectT(DlgX + 6, DlgY + 6, DlgX + W + 5, DlgY + H + 5, DarkT);
  Rect(DlgX, DlgY, DlgX + W - 1, DlgY + H - 1, C_GRAY);
  Bevel(DlgX, DlgY, DlgX + W - 1, DlgY + H - 1, C_LGRAY, C_BLACK);
  Bevel(DlgX + 1, DlgY + 1, DlgX + W - 2, DlgY + H - 2, C_WHITE, C_DGRAY);
  Rect(DlgX + 4, DlgY + 4, DlgX + W - 5, DlgY + 21, C_TITLE);
  { case du menu systeme }
  ButtonFace(DlgX + 5, DlgY + 5, DlgX + 20, DlgY + 20, False);
  Rect(DlgX + 9, DlgY + 12, DlgX + 16, DlgY + 13, C_TEXT);
  CText(DlgX + W Div 2, DlgY + 5, Fit(Title, (W - 50) Div 8), C_WHITE);
  BtAdd(5, 5, 20, 20, B_CLOSE);
End;

{ cadre creux (zone de liste) }
Procedure Sunken(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(DlgX + X1, DlgY + Y1, DlgX + X2, DlgY + Y2, C);
  Bevel(DlgX + X1 - 1, DlgY + Y1 - 1, DlgX + X2 + 1, DlgY + Y2 + 1, C_DGRAY, C_WHITE);
End;

{ texte coupe en lignes de N caracteres ; rend le nombre de lignes }
Function Wrap(X, Y, N, MaxL : LongInt; S : String; C : LongInt) : LongInt;
Var R, L : LongInt;
Begin
  L := 0;
  While (Length(S) > 0) And (L < MaxL) Do
  Begin
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    R := MinI(Length(S), N);
    If R < Length(S) Then
    Begin
      While (R > 1) And (S[R + 1] <> ' ') And (S[R] <> ' ') Do Dec(R);
      If R <= 1 Then R := MinI(Length(S), N);
    End;
    DTx(X, Y + L * 16, Copy(S, 1, R), C);
    Delete(S, 1, R);
    Inc(L);
  End;
  Wrap := L;
End;

{ ---- photo d'une creature (rendue tout de suite en grand) ---- }
Procedure Photo(X, Y, W, H, Cr, Fr, D : LongInt; Sea : Boolean);
Var S, K, C : LongInt;
Begin
  { ciel et sol }
  For K := 0 To H - 1 Do
  Begin
    If Sea Then C := Col(R_SEA, Clamp(6 - K * 6 Div H, 1, 6))
    Else If K < H * 2 Div 3 Then
    Begin
      { ciel, puis une ligne d'arbres au loin }
      If K < H Div 4 Then C := C_SKY2
      Else If K < H * 17 Div 30 Then C := C_SKY
      Else C := Col(TerRamp[T_GRASS], 2 + (K And 1));
    End
    Else If Cr < NSP Then C := Col(TerRamp[SpBio1[Cr]], 4 + ((K * 7) And 1))
    Else C := Col(R_CONC, 5);
    Rect(DlgX + X, DlgY + Y + K, DlgX + X + W - 1, DlgY + Y + K, C);
  End;
  If (Cr < NSP) And Not Sea Then
    If IsWater(SpBio1[Cr]) Then Rect(DlgX + X, DlgY + Y + H * 2 Div 3, DlgX + X + W - 1, DlgY + Y + H - 1, Col(R_WATER, 4));
  Bevel(DlgX + X - 1, DlgY + Y - 1, DlgX + X + W, DlgY + Y + H, C_DGRAY, C_WHITE);
  S := CrSprite(Cr, 1, Fr, D, True);
  SetClip(DlgX + X, DlgY + Y, DlgX + X + W - 1, DlgY + Y + H - 1);
  If S >= 0 Then DrawSpriteFit(S, DlgX + X + 4, DlgY + Y + 4, W - 8, H - 8, 0)
  Else CText(DlgX + X + W Div 2, DlgY + Y + H Div 2 - 8, '(image)', C_WHITE);
  NoClip;
End;

Function BioStr(Sp : LongInt) : String;
Begin
  If SpBio2[Sp] <> SpBio1[Sp] Then BioStr := TerName[SpBio1[Sp]] + ', ' + TerName[SpBio2[Sp]]
  Else BioStr := TerName[SpBio1[Sp]];
End;

Function KindStr(Sp : LongInt) : String;
Begin
  Case SpKind[Sp] Of
    0 : KindStr := 'terrestre';
    1 : KindStr := 'aquatique';
  Else
    KindStr := 'amphibie (terre et eau)';
  End;
End;

{ ---- catalogue / encyclopedie ---- }
Procedure DlgCatalog(Ency : Boolean);
Var R, K, Y, C, Sp, N, Rows : LongInt; Sea : Boolean;
Begin
  If Ency Then DlgFrame('Encyclop'#130'die des animaux', 620, 400)
  Else DlgFrame('Acheter un animal', 620, 400);
  Rows := (DlgH - 70) Div 16;
  Sunken(10, 30, 200, 30 + Rows * 16 + 3, C_WHITE);
  DlgSel := Clamp(DlgSel, 0, NSP - 1);
  If DlgSel < DlgTop Then DlgTop := DlgSel;
  If DlgSel >= DlgTop + Rows Then DlgTop := DlgSel - Rows + 1;
  DlgTop := Clamp(DlgTop, 0, NSP - Rows);
  For R := 0 To Rows - 1 Do
  Begin
    K := DlgTop + R;
    If K >= NSP Then Break;
    Y := 32 + R * 16;
    C := C_TEXT;
    If Locked(SpTier[K]) Then C := C_DIM;
    If K = DlgSel Then
    Begin
      Rect(DlgX + 11, DlgY + Y, DlgX + 199, DlgY + Y + 15, C_TITLE); C := C_WHITE;
    End;
    DTx(14, Y, Fit(SpName[K], 23), C);
    BtAdd(11, Y, 199, Y + 15, B_ROW + K);
  End;
  DBtn(10, DlgH - 34, 100, DlgH - 10, '~Pr'#130'c'#130'dent', B_PREV, True);
  DBtn(110, DlgH - 34, 200, DlgH - 10, '~Suivant', B_NEXT, True);
  Sp := DlgSel;
  Sea := SpKind[Sp] = 1;
  If Sea Then Photo(216, 30, 220, 150, Sp, 0, 1, True) Else Photo(216, 30, 220, 150, Sp, F_IDLE, 1, False);
  DTxB(446, 32, Fit(SpName[Sp], 20), C_TITLE);
  DTx(446, 52, 'Animal ' + Fit(KindStr(Sp), 12), C_TEXT);
  DTx(446, 72, 'Prix : ' + Money2(SpPrice[Sp]), C_TEXT);
  DTx(446, 92, 'Groupe : ' + IStr(SpGroup[Sp]), C_TEXT);
  DTx(446, 112, 'Espace : ' + IStr(SpSpace[Sp]) + ' cases', C_TEXT);
  DTx(446, 132, 'C'#147'te : ' + IStr(SpFame[Sp]) + ' / 10', C_TEXT);
  If SpDanger[Sp] = 2 Then DTx(446, 152, 'Dangereux !', C_RED)
  Else If SpDanger[Sp] = 1 Then DTx(446, 152, 'Assez dangereux', C_ORANGE)
  Else DTx(446, 152, 'Inoffensif', C_GREENDK);
  Y := 190;
  DTx(216, Y, 'Habitat : ' + BioStr(Sp), C_TEXT); Y := Y + 16;
  DTx(216, Y, 'Plante pr'#130'f'#130'r'#130'e : ' + ObjName[SpPlant[Sp]], C_TEXT); Y := Y + 16;
  K := SpFence[Sp];
  N := 1;
  While (N < NFT - 1) And (FtStr[N] < K) Do Inc(N);
  DTx(216, Y, 'Cl'#147'ture : ' + FtName[N] + ' ou plus solide', C_TEXT); Y := Y + 20;
  Y := Y + Wrap(216, Y, 48, 5, SpFact1[Sp] + ' ' + SpFact2[Sp], C_BROWNUI) * 16;
  If Locked(SpTier[Sp]) Then
    DTx(216, DlgH - 54, 'Recherche requise : ' + TierName[SpTier[Sp]], C_RED);
  If Not Ency Then
    DBtn(DlgW - 260, DlgH - 34, DlgW - 110, DlgH - 10, '~Acheter et placer', B_BUY,
        Not Locked(SpTier[Sp]) And CanPay(SpPrice[Sp]));
  DBtn(DlgW - 100, DlgH - 34, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ---- bilan financier ---- }
Procedure DlgFinance;
Var K, Y, Ti, Te, Li, Le, Yi, Ye : LongInt;

  Procedure Row(Nm : String; A, B, C, Col0 : LongInt);
  Begin
    DTx(16, Y, Nm, Col0);
    DTxR(308, Y, NStr(A), Col0); DTxR(418, Y, NStr(B), Col0); DTxR(528, Y, NStr(C), Col0);
    Y := Y + 16;
  End;

Begin
  DlgFrame('Bilan financier', 560, 392);
  { colonnes en creux }
  Sunken(10, 30, 210, 340, C_WHITE);
  Sunken(216, 30, 312, 340, C_WHITE);
  Sunken(318, 30, 422, 340, C_WHITE);
  Sunken(428, 30, 532, 340, C_WHITE);
  Y := 32;
  DTxB(16, Y, 'Cat'#130'gorie', C_TITLE); DTxR(308, Y, 'Ce mois', C_TITLE); DTxR(418, Y, 'Mois pass'#130, C_TITLE);
  DTxR(528, Y, 'Ann'#130'e', C_TITLE);
  Y := Y + 20;
  DTx(16, Y, 'Recettes', C_GREENDK); Y := Y + 16;
  Ti := 0; Li := 0; Yi := 0;
  For K := IN_ENTRY To IN_SWIM Do
  Begin
    Row('  ' + FinName[K], FinCur[K], FinLast[K], FinYear[K] + FinCur[K], C_TEXT);
    Ti := Ti + FinCur[K]; Li := Li + FinLast[K]; Yi := Yi + FinYear[K] + FinCur[K];
  End;
  Row('Total des recettes', Ti, Li, Yi, C_GREENDK);
  Y := Y + 4;
  DTx(16, Y, 'D'#130'penses', C_RED); Y := Y + 16;
  Te := 0; Le := 0; Ye := 0;
  For K := EX_SALARY To EX_RESEARCH Do
  Begin
    Row('  ' + FinName[K], FinCur[K], FinLast[K], FinYear[K] + FinCur[K], C_TEXT);
    Te := Te + FinCur[K]; Le := Le + FinLast[K]; Ye := Ye + FinYear[K] + FinCur[K];
  End;
  Row('Total des d'#130'penses', Te, Le, Ye, C_RED);
  Y := Y + 6;
  Rect(DlgX + 12, DlgY + Y - 3, DlgX + 530, DlgY + Y - 3, C_DGRAY);
  { benefice : chaque colonne en vert ou en rouge selon son signe }
  DTx(16, Y, 'B'#130'n'#130'fice', C_TITLE);
  If Ti - Te >= 0 Then K := C_GREENDK Else K := C_RED;
  DTxR(308, Y, NStr(Ti - Te), K);
  If Li - Le >= 0 Then K := C_GREENDK Else K := C_RED;
  DTxR(418, Y, NStr(Li - Le), K);
  If Yi - Ye >= 0 Then K := C_GREENDK Else K := C_RED;
  DTxR(528, Y, NStr(Yi - Ye), K);
  Y := Y + 16;
  DTx(16, 350, 'Tr'#130'sorerie : ' + Money2(Money) + '   Valeur du zoo : ' + Money2(ZooValue), C_TEXT);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

{ ---- note du zoo ---- }
Procedure DlgRating;
Var K, Y : LongInt;

  Procedure GRow(Nm : String; V : LongInt);
  Begin
    DTx(16, Y, Nm, C_TEXT);
    Gauge(DlgX + 250, DlgY + Y + 3, DlgX + 450, DlgY + Y + 12, V, 100, HapCol(V));
    DTxR(500, Y, IStr(V) + ' %', C_TEXT);
    Y := Y + 20;
  End;

Begin
  DlgFrame('Note du zoo', 540, 400);
  ComputeRating;
  For K := 0 To 4 Do Star(DlgX + 30 + K * 30, DlgY + 46, Rating >= 10 + K * 20);
  DTxB(190, 38, 'Note : ' + IStr(Rating) + ' / 100', C_TITLE);
  Y := 70;
  GRow('Bonheur des animaux', AvgAnHap);
  K := 0;
  If NVi > 0 Then
  Begin
    For Y := 0 To NVi - 1 Do K := K + ViHap[Y];
    K := K Div NVi;
  End;
  Y := 90;
  GRow('Bonheur des visiteurs', K);
  GRow('Propret'#130' des all'#130'es', Clean);
  GRow('Vari'#130't'#130' des esp'#138'ces (' + IStr(CountSpecies) + ')', MinI(100, CountSpecies * 9));
  Y := Y + 6;
  DTxB(16, Y, 'Troph'#130'es', C_TITLE); Y := Y + 18;
  For K := 0 To NAW - 1 Do
  Begin
    If (Awards And (1 Shl K)) <> 0 Then
    Begin
      Disc(DlgX + 24 + (K Mod 2) * 260, DlgY + Y + 8 + (K Div 2) * 16, 5, C_GOLD);
      DTx(34 + (K Mod 2) * 260, Y + (K Div 2) * 16, Fit(AwName[K], 28), C_TEXT);
    End
    Else
    Begin
      Ring(DlgX + 24 + (K Mod 2) * 260, DlgY + Y + 8 + (K Div 2) * 16, 5, C_DGRAY);
      DTx(34 + (K Mod 2) * 260, Y + (K Div 2) * 16, Fit(AwName[K], 28), C_DIM);
    End;
  End;
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Var
  ScenName : String[40];
  GoalText : Array[0..3] Of String[70];

Procedure DlgGoals;
Var Y : LongInt;

  Procedure GLine(S : String; Ok : Boolean);
  Begin
    If Ok Then
    Begin
      Line(DlgX + 18, DlgY + Y + 8, DlgX + 22, DlgY + Y + 12, C_GREENDK);
      Line(DlgX + 22, DlgY + Y + 12, DlgX + 29, DlgY + Y + 3, C_GREENDK);
    End
    Else Frame2(DlgX + 18, DlgY + Y + 3, DlgX + 28, DlgY + Y + 13, C_DGRAY);
    DTx(36, Y, S, C_TEXT);
    Y := Y + 18;
  End;

Begin
  DlgFrame('Objectifs', 540, 330);
  DTxB(16, 32, ScenName, C_TITLE);
  Y := 54;
  Y := Y + Wrap(16, Y, 62, 3, GoalText[0], C_TEXT) * 16;
  Y := Y + 8;
  If FreeMode <> 0 Then DTx(16, Y, 'Mode libre : argent illimit'#130', tout est d'#130'bloqu'#130'.', C_GREENDK)
  Else If (GoalRating = 0) And (GoalVis = 0) And (GoalSpec = 0) And (GoalMoney = 0) And (GoalDino = 0) And (GoalMarine = 0) Then
    DTx(16, Y, 'Aucun objectif : construisez le zoo de vos r'#130'ves.', C_TEXT)
  Else
  Begin
    If GoalRating > 0 Then GLine('Note du zoo d''au moins ' + IStr(GoalRating) + ' (actuelle : ' + IStr(Rating) + ')', Rating >= GoalRating);
    If GoalVis > 0 Then GLine(NStr(GoalVis) + ' visiteurs au total (' + NStr(TotVisitors) + ')', TotVisitors >= GoalVis);
    If GoalSpec > 0 Then GLine(IStr(GoalSpec) + ' esp'#138'ces diff'#130'rentes (' + IStr(CountSpecies) + ')', CountSpecies >= GoalSpec);
    If GoalMoney > 0 Then GLine('Tr'#130'sorerie de ' + Money2(GoalMoney), Money >= GoalMoney);
    If GoalDino > 0 Then GLine(IStr(GoalDino) + ' esp'#138'ces pr'#130'historiques (' + IStr(HasSpecies(SP_PARA, SP_TREX)) + ')',
      HasSpecies(SP_PARA, SP_TREX) >= GoalDino);
    If GoalMarine > 0 Then GLine(IStr(GoalMarine) + ' esp'#138'ces marines et un tunnel visit'#130,
      (HasSpecies(SP_DOLPHIN, SP_TUNA) >= GoalMarine) And (TunnelVis > 0));
    If GoalYears > 0 Then DTx(16, Y + 4, 'D'#130'lai : ' + IStr(GoalYears) + ' an(s). Nous sommes le ' + DateStr(Day) + '.', C_TEXT);
    Y := Y + 24;
    If GoalDone = 1 Then DTxB(16, Y, 'Objectif atteint ! Bravo !', C_GREENDK)
    Else If GoalDone = 2 Then DTx(16, Y, 'D'#130'lai d'#130'pass'#130' : continuez librement.', C_RED);
  End;
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgStats;
Var Y, K, Th, Mo, Hap : LongInt; Cnt : Array[0..11] Of LongInt;
Const ThName : Array[1..11] Of String[18] = ('Faim', 'Soif', 'Toilettes', 'Content', 'F'#131'ch'#130, 'Waouh !',
  'Sale', 'Fatigu'#130, 'Trop cher', 'Peur', 'Glace');
Begin
  DlgFrame('Statistiques des visiteurs', 520, 360);
  For K := 0 To 11 Do Cnt[K] := 0;
  Mo := 0; Hap := 0;
  For K := 0 To NVi - 1 Do
  Begin
    Th := ViTh[K];
    If (Th > 0) And (Th <= 11) Then Inc(Cnt[Th]);
    Mo := Mo + ViMon[K]; Hap := Hap + ViHap[K];
  End;
  Y := 32;
  DTx(16, Y, 'Visiteurs dans le zoo : ' + IStr(NVi), C_TEXT); Y := Y + 18;
  DTx(16, Y, 'Visiteurs depuis l''ouverture : ' + NStr(TotVisitors), C_TEXT); Y := Y + 18;
  DTx(16, Y, 'Entr'#130'es ce mois : ' + IStr(VisToday) + '   (mois pass'#130' : ' + IStr(VisLastMonth) + ')', C_TEXT); Y := Y + 18;
  If NVi > 0 Then
  Begin
    DTx(16, Y, 'Bonheur moyen : ' + IStr(Hap Div NVi) + ' %', C_TEXT); Y := Y + 18;
    DTx(16, Y, 'Argent moyen en poche : ' + Money2(Mo Div NVi), C_TEXT); Y := Y + 18;
  End;
  DTx(16, Y, 'Prix d''entr'#130'e : ' + Money2(EntryPrice) + '   Baignades : ' + IStr(Swims), C_TEXT); Y := Y + 24;
  DTxB(16, Y, 'Ce que pensent les visiteurs', C_TITLE); Y := Y + 20;
  For K := 1 To 11 Do
  Begin
    DTx(16 + ((K - 1) Mod 2) * 250, Y + ((K - 1) Div 2) * 18, ThName[K], C_TEXT);
    DTxR(16 + ((K - 1) Mod 2) * 250 + 220, Y + ((K - 1) Div 2) * 18, IStr(Cnt[K]), C_TEXT);
  End;
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgPrice;
Var Fair : LongInt;
Begin
  DlgFrame('Prix d''entr'#130'e', 380, 200);
  DTx(20, 36, 'Prix du billet :', C_TEXT);
  Sunken(170, 34, 260, 52, C_WHITE);
  DTxR(254, 36, Money2(EntryPrice), C_TEXT);
  DBtn(20, 66, 70, 90, '-5', B_MINUS5, True);
  DBtn(76, 66, 126, 90, '-1', B_MINUS, True);
  DBtn(132, 66, 182, 90, '+1', B_PLUS, True);
  DBtn(188, 66, 238, 90, '+5', B_PLUS5, True);
  Fair := 10 + Rating Div 5;
  DTx(20, 104, 'Prix conseill'#130' : ' + Money2(Fair), C_TEXT);
  DTx(20, 122, 'Trop cher : moins de visiteurs.', C_DIM);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Const
  StDesc : Array[0..NSTK - 1] Of String[64] = (
    'Nourrit les animaux, nettoie les enclos, rattrape les fugueurs.',
    'Ramasse les d'#130'chets des all'#130'es et r'#130'pare les cl'#147'tures.',
    'Raconte les animaux : les visiteurs sont plus heureux.',
    'S''occupe des bassins et des animaux marins.');

Procedure DlgHire;
Var K, Y, N, J : LongInt;
Begin
  DlgFrame('Embaucher du personnel', 560, 380);
  For K := 0 To NSTK - 1 Do
  Begin
    Y := 30 + K * 78;
    Sunken(10, Y, 80, Y + 70, C_SKY);
    Photo(11, Y + 1, 68, 68, CR_PEOPLE + StKind[K], 4, 1, False);
    N := 0;
    For J := 0 To NSt - 1 Do
      If StK[J] = K Then Inc(N);
    DTxB(92, Y + 2, StName[K], C_TITLE);
    DTx(92, Y + 20, Money2(StSalary[K]) + ' par mois  (' + IStr(N) + ' au zoo)', C_TEXT);
    Wrap(92, Y + 38, 40, 2, StDesc[K], C_TEXT);
    DBtn(DlgW - 130, Y + 20, DlgW - 14, Y + 44, '~Embaucher', B_HIRE + K, NSt < MAXS);
  End;
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'Fermer', B_OK, True);
End;

Function JobStr(S : LongInt) : String;
Begin
  Case StSt[S] Of
    SS_GO : JobStr := 'en route';
    SS_WORK : JobStr := 'au travail';
  Else
    JobStr := 'disponible';
  End;
End;

Procedure DlgStaffList;
Var R, K, Y, Rows : LongInt;
Begin
  DlgFrame('Personnel', 560, 380);
  Rows := (DlgH - 80) Div 18;
  Sunken(10, 30, DlgW - 12, 30 + Rows * 18 + 3, C_WHITE);
  If NSt = 0 Then DTx(20, 40, 'Personne n''est embauch'#130'.', C_DIM);
  DlgTop := Clamp(DlgTop, 0, MaxI(0, NSt - Rows));
  For R := 0 To Rows - 1 Do
  Begin
    K := DlgTop + R;
    If K >= NSt Then Break;
    Y := 32 + R * 18;
    DTx(16, Y, Fit(StName[StK[K]] + ' ' + IStr(K + 1), 26), C_TEXT);
    DTx(230, Y, JobStr(K), C_TEXT);
    DTx(340, Y, Money2(StSalary[StK[K]]), C_TEXT);
    DBtn(DlgW - 110, Y, DlgW - 20, Y + 16, 'Renvoyer', B_FIRE2 + K, True);
  End;
  DBtn(10, DlgH - 30, 60, DlgH - 8, '^', B_UP, DlgTop > 0);
  DBtn(66, DlgH - 30, 116, DlgH - 8, 'v', B_DOWN, DlgTop + Rows < NSt);
  DTx(130, DlgH - 27, IStr(NSt) + ' employ'#130's', C_TEXT);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'Fermer', B_OK, True);
End;

Procedure DlgAnList;
Var R, K, Y, Rows : LongInt;
Begin
  DlgFrame('Liste des animaux', 600, 400);
  Rows := (DlgH - 96) Div 18;
  DTx(16, 30, 'Nom', C_TITLE); DTx(140, 30, 'Esp'#138'ce', C_TITLE); DTx(360, 30, 'Bonheur', C_TITLE);
  DTx(470, 30, 'Sant'#130, C_TITLE);
  Sunken(10, 48, DlgW - 12, 48 + Rows * 18 + 3, C_WHITE);
  If NAn = 0 Then DTx(20, 56, 'Aucun animal : ouvrez le catalogue (Animaux, Acheter).', C_DIM);
  DlgTop := Clamp(DlgTop, 0, MaxI(0, NAn - Rows));
  For R := 0 To Rows - 1 Do
  Begin
    K := DlgTop + R;
    If K >= NAn Then Break;
    Y := 50 + R * 18;
    DTx(16, Y, Fit(AnNm[K], 14), C_TEXT);
    DTx(140, Y, Fit(SpName[AnSp[K]], 26), C_TEXT);
    Gauge(DlgX + 360, DlgY + Y + 4, DlgX + 450, DlgY + Y + 12, AnHap[K], 100, HapCol(AnHap[K]));
    Gauge(DlgX + 470, DlgY + Y + 4, DlgX + 560, DlgY + Y + 12, AnHea[K], 100, HapCol(AnHea[K]));
    If AnFree[K] <> 0 Then DTx(568, Y, '!', C_RED);
    BtAdd(11, Y, DlgW - 13, Y + 17, B_ROW + K);
  End;
  DBtn(10, DlgH - 30, 60, DlgH - 8, '^', B_UP, DlgTop > 0);
  DBtn(66, DlgH - 30, 116, DlgH - 8, 'v', B_DOWN, DlgTop + Rows < NAn);
  DTx(130, DlgH - 27, IStr(NAn) + ' animaux, ' + IStr(CountSpecies) + ' esp'#138'ces', C_TEXT);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'Fermer', B_OK, True);
End;

Procedure DlgResearch;
Var K, Y, C : LongInt;
Begin
  DlgFrame('Recherche', 520, 380);
  Y := 32;
  For K := 0 To NTIER - 1 Do
  Begin
    If K <= ResLevel Then C := C_TEXT Else C := C_DIM;
    If K <= ResLevel Then
    Begin
      Line(DlgX + 18, DlgY + Y + 8, DlgX + 22, DlgY + Y + 12, C_GREENDK);
      Line(DlgX + 22, DlgY + Y + 12, DlgX + 29, DlgY + Y + 3, C_GREENDK);
    End
    Else Frame2(DlgX + 18, DlgY + Y + 3, DlgX + 28, DlgY + Y + 13, C_DGRAY);
    DTx(36, Y, TierName[K], C);
    If K = ResLevel + 1 Then
      Gauge(DlgX + 330, DlgY + Y + 4, DlgX + 490, DlgY + Y + 12, ResPts - TierCost[K - 1], TierCost[K] - TierCost[K - 1], C_BLUEL);
    Y := Y + 20;
  End;
  Y := Y + 8;
  DTx(16, Y, 'Budget : ' + IStr(ResBudget) + ' chercheur(s), ' + Money2(ResBudget * 60) + ' par jour', C_TEXT);
  DBtn(16, Y + 22, 66, Y + 46, '-', B_MINUS, ResBudget > 0);
  DBtn(72, Y + 22, 122, Y + 46, '+', B_PLUS, ResBudget < 10);
  If FreeMode <> 0 Then DTx(140, Y + 26, 'Mode libre : tout est d'#130'bloqu'#130'.', C_GREENDK);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgAnimal;
Var A, Sp, Y, E : LongInt;

  Procedure GRow(Nm : String; V : LongInt);
  Begin
    DTx(250, Y, Nm, C_TEXT);
    Gauge(DlgX + 410, DlgY + Y + 4, DlgX + 560, DlgY + Y + 12, V, 100, HapCol(V));
    Y := Y + 17;
  End;

Begin
  A := DlgSel;
  If (A < 0) Or (A >= NAn) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  Sp := AnSp[A];
  DlgFrame(SpName[Sp] + ' ' + AnNm[A], 580, 400);
  If SpKind[Sp] = 1 Then Photo(10, 30, 228, 160, Sp, 0, 1, True) Else Photo(10, 30, 228, 160, Sp, F_IDLE, 1, False);
  Y := 198;
  If AnSex[A] = 0 Then DTx(12, Y, 'M'#131'le', C_TEXT) Else DTx(12, Y, 'Femelle', C_TEXT);
  DTx(100, Y, IStr(AnAge[A] Div (MONDAYS * 12)) + ' an(s)', C_TEXT);
  Y := Y + 18;
  If AnBaby[A] > 0 Then Begin DTx(12, Y, 'Jeune', C_GREENDK); Y := Y + 18; End;
  If AnSick[A] <> 0 Then Begin DTx(12, Y, 'Malade !', C_RED); Y := Y + 18; End;
  If AnFree[A] <> 0 Then Begin DTx(12, Y, 'Echapp'#130' !', C_RED); Y := Y + 18; End;
  E := AnEn[A];
  If E > 0 Then
  Begin
    DTx(12, Y, 'Enclos ' + IStr(E) + ' : ' + IStr(EnTiles[E]) + ' cases', C_TEXT); Y := Y + 18;
    DTx(12, Y, 'Nourriture : ' + IStr(EnFood[E]) + ' %', C_TEXT); Y := Y + 18;
  End;
  Wrap(12, Y, 28, 7, SpFact1[Sp] + ' ' + SpFact2[Sp], C_BROWNUI);
  Y := 32;
  Dummy := EvalHappy(A);
  DTxB(250, Y, 'Bonheur', C_TITLE);
  Gauge(DlgX + 410, DlgY + Y + 4, DlgX + 560, DlgY + Y + 12, AnHap[A], 100, HapCol(AnHap[A]));
  Y := Y + 20;
  GRow('Sant'#130, AnHea[A]);
  GRow('Repas', AnHun[A]);
  Y := Y + 4;
  DTxB(250, Y, 'Son enclos', C_TITLE); Y := Y + 18;
  GRow('Terrain', HapBio);
  GRow('Espace', HapSpace);
  GRow('Compagnons', HapGroup);
  GRow('Abri', HapShel);
  GRow('Jouets', HapToy);
  GRow('Plantes', HapPlant);
  GRow('Propret'#130, HapClean);
  GRow('Cl'#147'ture', HapFence);
  DTx(250, Y + 2, 'Aime : ' + Fit(BioStr(Sp), 30), C_DIM);
  DBtn(DlgW - 300, DlgH - 30, DlgW - 200, DlgH - 8, '~Vendre', B_SELL, True);
  DBtn(DlgW - 190, DlgH - 30, DlgW - 110, DlgH - 8, 'Sui~vre', B_FOLLOW, True);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgVisitor;
Var V, Y : LongInt; S : String;

  Procedure GRow(Nm : String; Val : LongInt);
  Begin
    DTx(150, Y, Nm, C_TEXT);
    Gauge(DlgX + 280, DlgY + Y + 4, DlgX + 440, DlgY + Y + 12, Val, 100, HapCol(Val));
    Y := Y + 18;
  End;

Begin
  V := DlgSel;
  If (V < 0) Or (V >= NVi) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  Case ViK[V] Of
    PK_MAN : S := 'Visiteur';
    PK_WOMAN : S := 'Visiteuse';
  Else
    S := 'Enfant';
  End;
  DlgFrame(S + ' n'#248' ' + IStr(V + 1), 470, 300);
  Sunken(10, 30, 130, 170, C_SKY);
  Photo(11, 31, 118, 138, CR_PEOPLE + ViK[V], 4, 1, False);
  Y := 32;
  GRow('Bonheur', ViHap[V]);
  GRow('Rassasi'#130, 100 - ViHun[V]);
  GRow('D'#130'salt'#130'r'#130, 100 - ViThi[V]);
  GRow('Toilettes', 100 - ViLoo[V]);
  GRow('Energie', ViEne[V]);
  Y := Y + 6;
  DTx(150, Y, 'En poche : ' + Money2(ViMon[V]), C_TEXT); Y := Y + 18;
  DTx(150, Y, 'D'#130'pens'#130' : ' + Money2(ViSpent[V]), C_TEXT); Y := Y + 18;
  DTx(150, Y, 'Animaux vus : ' + IStr(ViSeen[V]), C_TEXT);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgStaffInfo;
Var S : LongInt;
Begin
  S := DlgSel;
  If (S < 0) Or (S >= NSt) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  DlgFrame(StName[StK[S]], 460, 240);
  Sunken(10, 30, 130, 170, C_SKY);
  Photo(11, 31, 118, 138, CR_PEOPLE + StKind[StK[S]], 5, 1, False);
  DTx(150, 34, 'Salaire : ' + Money2(StSalary[StK[S]]) + ' par mois', C_TEXT);
  DTx(150, 54, 'Etat : ' + JobStr(S), C_TEXT);
  DTx(150, 74, 'T'#130'ches faites : ' + IStr(StWork[S]), C_TEXT);
  Wrap(150, 100, 36, 3, StDesc[StK[S]], C_TEXT);
  DBtn(DlgW - 210, DlgH - 30, DlgW - 110, DlgH - 8, '~Renvoyer', B_FIRE, True);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Const
  NMAP = 4;
  MapName : Array[0..NMAP - 1] Of String[30] = (
    'Terrain vierge', 'Petit zoo de campagne', 'Zoo du bord de mer', 'Vall'#130'e perdue');
  MapDesc : Array[0..NMAP - 1] Of String[100] = (
    'Une prairie plate et 60 000 $ : tout est '#133' construire.',
    'Un petit zoo existe d'#130'j'#133' : lions, z'#138'bres et girafes.',
    'Une c'#147'te et la mer : bassins, dauphins, baleines, tunnel.',
    'Une vall'#130'e entour'#130'e de falaises : le pays des dinosaures.');

Procedure DlgNew;
Var K, Y : LongInt;
Begin
  DlgFrame('Nouvelle partie', 520, 340);
  DTxB(16, 30, 'Carte et sc'#130'nario', C_TITLE);
  For K := 0 To NMAP - 1 Do
  Begin
    Y := 50 + K * 44;
    Disc(DlgX + 24, DlgY + Y + 8, 6, C_WHITE); Ring(DlgX + 24, DlgY + Y + 8, 6, C_DGRAY);
    If NewMap = K Then Disc(DlgX + 24, DlgY + Y + 8, 3, C_BLACK);
    DTxB(38, Y, MapName[K], C_TEXT);
    Wrap(38, Y + 16, 58, 1, MapDesc[K], C_DIM);
    BtAdd(14, Y, DlgW - 14, Y + 34, B_MAP + K);
  End;
  Y := 232;
  DTxB(16, Y, 'Mode', C_TITLE);
  For K := 0 To 1 Do
  Begin
    Disc(DlgX + 24 + K * 220, DlgY + Y + 28, 6, C_WHITE); Ring(DlgX + 24 + K * 220, DlgY + Y + 28, 6, C_DGRAY);
    If NewMode = K Then Disc(DlgX + 24 + K * 220, DlgY + Y + 28, 3, C_BLACK);
    If K = 0 Then DTx(38, Y + 20, 'Sc'#130'nario (objectifs)', C_TEXT) Else DTx(258, Y + 20, 'Mode libre', C_TEXT);
    BtAdd(14 + K * 220, Y + 18, 210 + K * 220, Y + 38, B_MODE + K);
  End;
  DBtn(DlgW - 230, DlgH - 30, DlgW - 110, DlgH - 8, '~Commencer', B_START, True);
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'Annuler', B_CLOSE, True);
End;

Procedure DlgSlots(Save : Boolean);
Var K, Y : LongInt;
Begin
  If Save Then DlgFrame('Enregistrer la partie', 480, 280) Else DlgFrame('Charger une partie', 480, 280);
  DTx(16, 30, 'Fichier ZOO.SAV, emplacement :', C_TEXT);
  For K := 0 To 3 Do
  Begin
    Y := 54 + K * 44;
    Sunken(14, Y, DlgW - 16, Y + 36, C_WHITE);
    DTxB(22, Y + 2, 'Emplacement ' + IStr(K + 1), C_TITLE);
    DTx(22, Y + 19, Fit(SlotInfo[K], 54), C_TEXT);
    If Save Or (SlotInfo[K] <> '(vide)') Then BtAdd(14, Y, DlgW - 16, Y + 36, B_SLOT + K);
  End;
  DBtn(DlgW - 100, DlgH - 30, DlgW - 12, DlgH - 8, 'Annuler', B_CLOSE, True);
End;

{ vue du tunnel sous-marin : les animaux du bassin passent au-dessus }
Var
  TunEn : LongInt;

Procedure DlgTunnel;
Var X0, Y0, W, H, K, A, N, S, Px, Py, C, Sp, Fr, Fl, I : LongInt;
Begin
  DlgFrame('Dans le tunnel sous-marin', 600, 380);
  X0 := DlgX + 10; Y0 := DlgY + 28; W := DlgW - 20; H := DlgH - 70;
  { degrade bleu }
  For K := 0 To H - 1 Do
    Rect(X0, Y0 + K, X0 + W - 1, Y0 + K, Col(R_SEA, Clamp(6 - K * 6 Div H, 1, 6)));
  { rayons de lumiere }
  For K := 0 To 5 Do
  Begin
    Px := X0 + 40 + K * 100 + (ISin((DlgT * 3 + K * 150) And 1023) Div 1024);
    For I := 0 To H Div 2 Do
      If ((I + K) And 1) = 0 Then PixT(Px + I Div 3, Y0 + I, LightT);
  End;
  SetClip(X0, Y0, X0 + W - 1, Y0 + H - 1);
  { animaux du bassin }
  N := 0;
  For A := 0 To NAn - 1 Do
  Begin
    If (TunEn > 0) And (AnEn[A] <> TunEn) Then Continue;
    Sp := AnSp[A];
    If SpKind[Sp] = 0 Then Continue;
    Fr := (DlgT Div 3 + A) And 3;
    If SpKind[Sp] = 2 Then Fr := 7 + Fr;
    { de pres : la grande image (zi 1), la petite en attendant }
    S := CrSprite(Sp, 1, Fr, 2, False);
    If S < 0 Then S := CrSprite(Sp, 1, 0, 2, False);
    If S < 0 Then S := CrSprite(Sp, 0, Fr, 2, False);
    If S < 0 Then S := CrSprite(Sp, 0, 0, 2, False);
    If S < 0 Then Continue;
    C := (DlgT * (2 + A Mod 3) + A * 173) Mod (W + 300) - 150;
    Fl := A And 1;
    If Fl <> 0 Then Px := X0 + W - C Else Px := X0 + C;
    Py := Y0 + 30 + ((A * 97) Mod MaxI(1, H - 160)) + ISin((DlgT * 8 + A * 200) And 1023) * 6 Div 16384 + SprAY(S);
    LutReset;
    For I := 0 To 255 Do SprLut[I] := SeaT[I];
    DrawSprite(S, Px, Py, Fl, 1, 30000, 1);
    Inc(N);
  End;
  LutReset;
  { bulles }
  For K := 0 To 30 Do
  Begin
    Px := X0 + Hash(K, 1, 3) Mod W;
    Py := Y0 + H - ((DlgT * (2 + K Mod 3) + Hash(K, 2, 3)) Mod H);
    Ring(Px + ISin((DlgT * 20 + K * 90) And 1023) * 2 Div 16384, Py, 1 + K Mod 3, C_FOAM);
  End;
  { voute du tunnel (verre et armature) }
  For K := 0 To 6 Do
  Begin
    Px := X0 + K * W Div 6;
    Line(Px, Y0, Px, Y0 + H - 1, Col(R_GRAY, 2));
    Line(Px + 1, Y0, Px + 1, Y0 + H - 1, Col(R_GRAY, 5));
  End;
  Rect(X0, Y0 + H - 34, X0 + W - 1, Y0 + H - 1, Col(R_CONC, 3));
  Rect(X0, Y0 + H - 34, X0 + W - 1, Y0 + H - 32, Col(R_CONC, 6));
  { visiteurs dans le tunnel, de dos }
  For K := 0 To 2 Do
  Begin
    S := CrSprite(CR_PEOPLE + K, 1, 4, 4, False);
    If S < 0 Then S := CrSprite(CR_PEOPLE + K, 0, 4, 4, False);
    If S >= 0 Then DrawSprite(S, X0 + 120 + K * 170, Y0 + H - 8, K And 1, 1, 30000, 1);
  End;
  NoClip;
  If N = 0 Then CText(DlgX + DlgW Div 2, DlgY + 60, 'Aucun animal marin dans ce bassin.', C_WHITE);
  DBtn(DlgW - 100, DlgH - 32, DlgW - 12, DlgH - 10, 'OK', B_OK, True);
End;

Var
  ObjX, ObjZ : LongInt;

Procedure DlgObject;
Var O, I, Y, E, K, N : LongInt;
Begin
  I := TI(ObjX, ObjZ);
  O := ObjT[I] - 1;
  If O < 0 Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  DlgFrame(ObjName[O], 420, 220);
  Y := 34;
  DTx(16, Y, 'Prix : ' + Money2(ObjPrice[O]), C_TEXT); Y := Y + 18;
  If ObjUpk[O] > 0 Then Begin DTx(16, Y, 'Entretien : ' + Money2(ObjUpk[O]) + ' par mois', C_TEXT); Y := Y + 18; End;
  If ObjSell[O] > 0 Then Begin DTx(16, Y, 'Vente aux visiteurs : ' + Money2(ObjSell[O]), C_TEXT); Y := Y + 18; End;
  If O = O_DSWIM Then Begin DTx(16, Y, 'Baignades : ' + IStr(Swims) + ' (25 $ chacune)', C_TEXT); Y := Y + 18; End;
  If O = O_TUNNEL Then Begin DTx(16, Y, 'Passages : ' + IStr(TunnelVis), C_TEXT); Y := Y + 18; End;
  E := Encl[I];
  If E > 0 Then
  Begin
    N := 0;
    For K := 0 To NAn - 1 Do
      If AnEn[K] = E Then Inc(N);
    DTx(16, Y, 'Dans l''enclos ' + IStr(E) + ' (' + IStr(N) + ' animaux)', C_TEXT);
  End;
  DBtn(16, DlgH - 30, 110, DlgH - 8, '~Tourner', B_ROT, O <> O_ENTRY);
  DBtn(116, DlgH - 30, 216, DlgH - 8, '~Vendre', B_SELL, O <> O_ENTRY);
  If O = O_TUNNEL Then DBtn(222, DlgH - 30, 312, DlgH - 8, '~Visiter', B_FOLLOW, True);
  DBtn(DlgW - 90, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DlgEncl;
Var E, Y, K, T, N : LongInt;
Begin
  E := DlgSel;
  If (E <= 0) Or (E > NEn) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  DlgFrame('Enclos ' + IStr(E), 460, 330);
  Y := 32;
  DTx(16, Y, 'Surface : ' + IStr(EnTiles[E]) + ' cases (' + IStr(EnWater[E]) + ' d''eau)', C_TEXT); Y := Y + 18;
  DTx(16, Y, 'Nourriture : ' + IStr(EnFood[E]) + ' %   Crottes : ' + IStr(EnPoop[E]), C_TEXT); Y := Y + 18;
  DTx(16, Y, 'Solidit'#130' de la cl'#147'ture : ' + IStr(EnMinF[E]), C_TEXT); Y := Y + 18;
  If EnGate[E] < 0 Then Begin DTx(16, Y, 'Pas de porte : le personnel ne peut pas entrer !', C_RED); Y := Y + 18; End;
  DTx(16, Y, 'Abris : ' + IStr(EnShelter[E]) + '   Jouets : ' + IStr(EnToy[E]) + '   Plantes : ' + IStr(EnPlant[E]), C_TEXT);
  Y := Y + 24;
  DTxB(16, Y, 'Terrains', C_TITLE); Y := Y + 18;
  N := 0;
  For T := 0 To NTER - 1 Do
    If EnTer[E, T] > 0 Then
    Begin
      DTx(16 + (N Mod 2) * 210, Y + (N Div 2) * 16, Fit(TerName[T], 16) + ' ' + IStr(EnTer[E, T] * 100 Div MaxI(1, EnTiles[E])) + ' %', C_TEXT);
      Inc(N);
    End;
  Y := Y + ((N + 1) Div 2) * 16 + 8;
  DTxB(16, Y, 'Animaux', C_TITLE); Y := Y + 18;
  N := 0;
  For K := 0 To NAn - 1 Do
    If (AnEn[K] = E) And (N < 8) Then
    Begin
      DTx(16 + (N Mod 2) * 210, Y + (N Div 2) * 16, Fit(SpName[AnSp[K]], 24), C_TEXT);
      Inc(N);
    End;
  DBtn(DlgW - 90, DlgH - 30, DlgW - 12, DlgH - 8, 'OK', B_OK, True);
End;

Procedure DrawDialog;
Begin
  Case DlgK Of
    DK_CATALOG : DlgCatalog(False);
    DK_ENCY : DlgCatalog(True);
    DK_FIN : DlgFinance;
    DK_RATING : DlgRating;
    DK_GOALS : DlgGoals;
    DK_STATS : DlgStats;
    DK_PRICE : DlgPrice;
    DK_HIRE : DlgHire;
    DK_STAFF : DlgStaffList;
    DK_ANLIST : DlgAnList;
    DK_RESEARCH : DlgResearch;
    DK_ANIMAL : DlgAnimal;
    DK_VISITOR : DlgVisitor;
    DK_STAFFI : DlgStaffInfo;
    DK_NEW : DlgNew;
    DK_SAVE : DlgSlots(True);
    DK_LOAD : DlgSlots(False);
    DK_TUNNEL : DlgTunnel;
    DK_OBJ : DlgObject;
    DK_ENCL : DlgEncl;
  End;
End;

{ ==================================================================== }
{ Construction : terrain, relief, clotures, objets, animaux, personnel }
{ ==================================================================== }

Var
  Changed : LongInt;     { la carte a change : recalcul des enclos }

Function TryPay(V : LongInt) : Boolean;
Begin
  If CanPay(V) Then
  Begin
    If V > 0 Then Spend(EX_BUILD, V);
    TryPay := True;
  End
  Else
  Begin
    TryPay := False;
    HelpS := 'Pas assez d''argent (' + Money2(V) + ').';
    PlaySnd(SN_ERR);
  End;
End;

Procedure AfterBuild;
Begin
  If Changed <> 0 Then
  Begin
    ScanEnclosures;
    Changed := 0;
  End;
  NeedBg := 1; MiniT := 0; NeedPanel := 1;
End;

Function MarineObj(O : LongInt) : Boolean;
Begin
  MarineObj := (O = O_TUNNEL) Or (O = O_ICEBERG) Or (O = O_ROCK) Or (O = O_BOULDER) Or (O = O_REED);
End;

{ peint une case ; rend False si rien n'a change }
Function PaintTer(X, Z, T : LongInt) : Boolean;
Var I, O : LongInt;
Begin
  PaintTer := False;
  If Not InMap(X, Z) Then Exit;
  I := TI(X, Z);
  If Ter[I] = T Then Exit;
  If ObjT[I] = O_ENTRY + 1 Then Exit;
  If (X = 0) Or (Z = 0) Or (X = MW - 1) Or (Z = MH - 1) Then Exit;
  O := ObjT[I] - 1;
  If IsWater(T) And (O >= 0) And Not MarineObj(O) Then ObjT[I] := 0;
  If Not IsWater(T) And (O = O_TUNNEL) Then ObjT[I] := 0;
  Ter[I] := T;
  If IsWater(T) Then Litter[I] := 0;
  Changed := 1;
  PaintTer := True;
End;

Procedure PaintRect(X1, Z1, X2, Z2, T : LongInt);
Var X, Z, N, P : LongInt;
Begin
  If X1 > X2 Then Begin N := X1; X1 := X2; X2 := N; End;
  If Z1 > Z2 Then Begin N := Z1; Z1 := Z2; Z2 := N; End;
  N := 0;
  For Z := Z1 To Z2 Do
    For X := X1 To X2 Do
      If InMap(X, Z) And (Ter[TI(X, Z)] <> T) Then Inc(N);
  P := N * TerPrice[T];
  If N = 0 Then Exit;
  If Not TryPay(P) Then Exit;
  For Z := Z1 To Z2 Do
    For X := X1 To X2 Do Dummy := Ord(PaintTer(X, Z, T));
  PlaySnd(SN_BUILD);
  AfterBuild;
End;

{ relief : M 0 monter, 1 abaisser, 2 aplanir }
Procedure Relief(X, Z, M : LongInt);
Var C, V, Avg, Dx, Dz : LongInt;
Begin
  If Not InMap(X, Z) Then Exit;
  If (X = 0) Or (Z = 0) Or (X = MW - 1) Or (Z = MH - 1) Then Exit;
  If ObjT[TI(X, Z)] = O_ENTRY + 1 Then Exit;
  If Not TryPay(10) Then Exit;
  Avg := TileH4(X, Z) Div 4;
  For Dz := 0 To 1 Do
    For Dx := 0 To 1 Do
    Begin
      C := HI(X + Dx, Z + Dz);
      V := Hgt[C];
      Case M Of
        0 : V := V + 1;
        1 : V := V - 1;
      Else
        V := Avg;
      End;
      Hgt[C] := Clamp(V, 0, 24);
    End;
  PlaySnd(SN_BUILD);
  NeedBg := 1;
End;

{ cloture sur l'arete entre (X, Z) et (Nx, Nz) ; T 0 : enlever }
Function SetFence(X, Z, Nx, Nz, T : LongInt) : Boolean;
Var Ix : LongInt; North : Boolean;
Begin
  SetFence := False;
  If Not InMap(X, Z) Or Not InMap(Nx, Nz) Then Exit;
  FenceCell(X, Z, Nx, Nz, Ix, North);
  If Ix < 0 Then Exit;
  If North Then
  Begin
    If FenN[Ix] = T Then Exit;
    FenN[Ix] := T; FenCN[Ix] := 100;
  End
  Else
  Begin
    If FenW[Ix] = T Then Exit;
    FenW[Ix] := T; FenCW[Ix] := 100;
  End;
  Changed := 1;
  SetFence := True;
End;

{ enclos : cloture autour du rectangle, porte au milieu du cote Gs
  (0 nord, 1 est, 2 sud, 3 ouest ; -1 aucune) }
Procedure FenceRect(X1, Z1, X2, Z2, T, Gs : LongInt);
Var X, Z, N, G : LongInt;
Begin
  If X1 > X2 Then Begin N := X1; X1 := X2; X2 := N; End;
  If Z1 > Z2 Then Begin N := Z1; Z1 := Z2; Z2 := N; End;
  For X := X1 To X2 Do
  Begin
    G := 0;
    If (X = (X1 + X2) Div 2) And (Gs = 0) Then G := FT_GATE;
    Dummy := Ord(SetFence(X, Z1, X, Z1 - 1, T + G));
    G := 0;
    If (X = (X1 + X2) Div 2) And (Gs = 2) Then G := FT_GATE;
    Dummy := Ord(SetFence(X, Z2, X, Z2 + 1, T + G));
  End;
  For Z := Z1 To Z2 Do
  Begin
    G := 0;
    If (Z = (Z1 + Z2) Div 2) And (Gs = 3) Then G := FT_GATE;
    Dummy := Ord(SetFence(X1, Z, X1 - 1, Z, T + G));
    G := 0;
    If (Z = (Z1 + Z2) Div 2) And (Gs = 1) Then G := FT_GATE;
    Dummy := Ord(SetFence(X2, Z, X2 + 1, Z, T + G));
  End;
End;

{ voisin de la case du monde (X, Z) par l'arete affichee E (0 : a - 1,
  1 : b - 1, 2 : a + 1, 3 : b + 1) }
Procedure EdgeNb(X, Z, E : LongInt; Var Nx, Nz : LongInt);
Var A, B : LongInt;
Begin
  W2DTile(X, Z, A, B);
  Case E Of
    0 : Dec(A);
    1 : Dec(B);
    2 : Inc(A);
  Else
    Inc(B);
  End;
  If (A < 0) Or (B < 0) Or (A >= MW) Or (B >= MH) Then
  Begin
    Nx := -1; Nz := -1;
    Exit;
  End;
  D2WTile(A, B, Nx, Nz);
End;

Procedure FenceTool(X1, Z1, X2, Z2, Item : LongInt);
Var N, Nx, Nz, F, P, Ix, X, Z : LongInt; North : Boolean;
Begin
  If Item = 16 Then
  Begin
    { porte : sur la cloture existante sous la souris }
    EdgeNb(X2, Z2, HovEdge, Nx, Nz);
    F := FenceBetween(X2, Z2, Nx, Nz);
    If F = 0 Then
    Begin
      HelpS := 'Placez la porte sur une cl'#147'ture existante.';
      PlaySnd(SN_ERR);
      Exit;
    End;
    If Not TryPay(50) Then Exit;
    If (F And FT_GATE) <> 0 Then F := F And 15 Else F := F Or FT_GATE;
    FenceCell(X2, Z2, Nx, Nz, Ix, North);
    If North Then FenN[Ix] := F Else FenW[Ix] := F;
    Changed := 1;
    PlaySnd(SN_FENCE);
    AfterBuild;
    Exit;
  End;
  If (X1 = X2) And (Z1 = Z2) Then
  Begin
    EdgeNb(X2, Z2, HovEdge, Nx, Nz);
    If Nx < 0 Then Exit;
    If FenceBetween(X2, Z2, Nx, Nz) = Item Then Exit;
    If Not TryPay(FtPrice[Item]) Then Exit;
    Dummy := Ord(SetFence(X2, Z2, Nx, Nz, Item));
  End
  Else
  Begin
    If X1 > X2 Then Begin N := X1; X1 := X2; X2 := N; End;
    If Z1 > Z2 Then Begin N := Z1; Z1 := Z2; Z2 := N; End;
    N := 2 * (X2 - X1 + 1) + 2 * (Z2 - Z1 + 1);
    P := N * FtPrice[Item];
    If Not TryPay(P) Then Exit;
    { la porte : du cote de l'allee la plus proche }
    F := -1;
    For X := X1 To X2 Do
    Begin
      If InMap(X, Z1 - 1) And (Ter[TI(X, Z1 - 1)] = T_PATH) Then F := 0;
      If InMap(X, Z2 + 1) And (Ter[TI(X, Z2 + 1)] = T_PATH) Then F := 2;
    End;
    For Z := Z1 To Z2 Do
    Begin
      If InMap(X1 - 1, Z) And (Ter[TI(X1 - 1, Z)] = T_PATH) Then F := 3;
      If InMap(X2 + 1, Z) And (Ter[TI(X2 + 1, Z)] = T_PATH) Then F := 1;
    End;
    If F < 0 Then F := 2;
    FenceRect(X1, Z1, X2, Z2, Item, F);
  End;
  PlaySnd(SN_FENCE);
  AfterBuild;
End;

Function PlaceOk(X, Z, O : LongInt) : Boolean;
Var I : LongInt;
Begin
  PlaceOk := False;
  If Not InMap(X, Z) Then Exit;
  I := TI(X, Z);
  If ObjT[I] <> 0 Then Exit;
  If (X = 0) Or (Z = 0) Or (X = MW - 1) Or (Z = MH - 1) Then Exit;
  If O = O_TUNNEL Then
  Begin
    PlaceOk := IsWater(Ter[I]);
    Exit;
  End;
  If IsWater(Ter[I]) And Not MarineObj(O) Then Exit;
  If (O = O_ICEBERG) And Not IsWater(Ter[I]) Then Exit;
  PlaceOk := True;
End;

Function PlaceObj(X, Z, O, R : LongInt) : Boolean;
Var I : LongInt;
Begin
  PlaceObj := False;
  If Not PlaceOk(X, Z, O) Then
  Begin
    HelpS := 'Impossible de placer ' + ObjName[O] + ' ici.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  If Not TryPay(ObjPrice[O]) Then Exit;
  I := TI(X, Z);
  ObjT[I] := O + 1; ObjR[I] := R And 3;
  If (O = O_TUNNEL) Then Litter[I] := 0;
  Changed := 1;
  If ObjCat[O] = OC_PLANT Then PlaySnd(SN_PLANT) Else PlaySnd(SN_BUILD);
  AfterBuild;
  PlaceObj := True;
End;

Function PlaceAnimal(Sp, X, Z : LongInt) : LongInt;
Var I, A : LongInt;
Begin
  PlaceAnimal := -1;
  If Not InMap(X, Z) Then Exit;
  I := TI(X, Z);
  If Locked(SpTier[Sp]) Then
  Begin
    HelpS := 'Recherche n'#130'cessaire : ' + TierName[SpTier[Sp]] + '.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  If (Encl[I] = 0) Then
  Begin
    HelpS := 'Placez l''animal dans un enclos ferm'#130'.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  If (SpKind[Sp] = 1) And Not IsWater(Ter[I]) Then
  Begin
    HelpS := 'Cet animal vit dans l''eau : cliquez sur un bassin.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  If (SpKind[Sp] = 0) And IsWater(Ter[I]) Then
  Begin
    HelpS := 'Cet animal ne nage pas : cliquez sur la terre ferme.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  If Blocks(I) Then Exit;
  If Not TryPay(SpPrice[Sp]) Then Exit;
  FinCur[EX_BUILD] := FinCur[EX_BUILD] - SpPrice[Sp];
  FinCur[EX_ANIMAL] := FinCur[EX_ANIMAL] + SpPrice[Sp];
  A := AddAnimal(Sp, X, Z);
  If A >= 0 Then
  Begin
    AnAge[A] := 30 + Rnd(200);
    { alterner les sexes dans un enclos }
    If CountSp(Encl[I], Sp) > 1 Then
      If (CountSp(Encl[I], Sp) And 1) = 0 Then AnSex[A] := 1 Else AnSex[A] := 0;
    AnHap[A] := EvalHappy(A);
    PlaySnd(SpSnd[Sp]);
    If (SpKind[Sp] <> 1) And (EnMinF[Encl[I]] < SpFence[Sp] * 20) Then
      HelpS := 'Attention : cl'#147'ture trop faible pour cet animal, il risque de s'''#130'chapper !';
    News('Nouveau pensionnaire : ' + SpName[Sp] + ' ' + AnNm[A] + '.');
  End;
  PlaceAnimal := A;
  NeedPanel := 1; MiniT := 0;
End;

Function HireAt(K, X, Z : LongInt) : LongInt;
Var S : LongInt;
Begin
  HireAt := -1;
  If Not InMap(X, Z) Then Exit;
  If IsWater(Ter[TI(X, Z)]) Or Blocks(TI(X, Z)) Then
  Begin
    X := EntX; Z := EntZ;
  End;
  S := AddStaff(K, X, Z);
  If S >= 0 Then
  Begin
    News(StName[K] + ' embauch'#130' (' + Money2(StSalary[K]) + ' par mois).');
    PlaySnd(SN_BUY);
  End;
  HireAt := S;
End;

{ demolition d'une case : objet, sinon cloture sous la souris, sinon allee }
Function DemolishAt(X, Z, Edge : LongInt) : Boolean;
Var I, O, Nx, Nz, F : LongInt;
Begin
  DemolishAt := False;
  If Not InMap(X, Z) Then Exit;
  I := TI(X, Z);
  O := ObjT[I] - 1;
  If O >= 0 Then
  Begin
    If O = O_ENTRY Then Exit;
    ObjT[I] := 0;
    Earn(EX_BUILD, 0);
    Money := Money + ObjPrice[O] * 6 Div 10;
    FinCur[EX_BUILD] := FinCur[EX_BUILD] - ObjPrice[O] * 6 Div 10;
    Changed := 1;
    DemolishAt := True;
    Exit;
  End;
  If Edge >= 0 Then
  Begin
    EdgeNb(X, Z, Edge, Nx, Nz);
    F := FenceBetween(X, Z, Nx, Nz);
    If F <> 0 Then
    Begin
      Dummy := Ord(SetFence(X, Z, Nx, Nz, 0));
      Money := Money + FtPrice[F And 15] Div 2;
      FinCur[EX_BUILD] := FinCur[EX_BUILD] - FtPrice[F And 15] Div 2;
      DemolishAt := True;
      Exit;
    End;
  End;
  If Ter[I] = T_PATH Then
  Begin
    Ter[I] := T_GRASS; Litter[I] := 0;
    Changed := 1;
    DemolishAt := True;
  End;
End;

Procedure DemolishRect(X1, Z1, X2, Z2 : LongInt);
Var X, Z, N, K : LongInt;
Begin
  If X1 > X2 Then Begin N := X1; X1 := X2; X2 := N; End;
  If Z1 > Z2 Then Begin N := Z1; Z1 := Z2; Z2 := N; End;
  K := 0;
  If (X1 = X2) And (Z1 = Z2) Then
  Begin
    If DemolishAt(X1, Z1, HovEdge) Then Inc(K);
  End
  Else
  Begin
    For Z := Z1 To Z2 Do
      For X := X1 To X2 Do
        If DemolishAt(X, Z, -1) Then Inc(K);
    { clotures interieures et du bord du rectangle }
    For Z := Z1 To Z2 Do
      For X := X1 To X2 Do
      Begin
        If FenN[TI(X, Z)] <> 0 Then Begin Dummy := Ord(SetFence(X, Z, X, Z - 1, 0)); Inc(K); End;
        If FenW[TI(X, Z)] <> 0 Then Begin Dummy := Ord(SetFence(X, Z, X - 1, Z, 0)); Inc(K); End;
      End;
  End;
  If K > 0 Then
  Begin
    PlaySnd(SN_DEMOL);
    AfterBuild;
  End;
End;

{ vente d'un animal (au prix d'achat moins 40 %) }
Procedure SellAnimal(A : LongInt);
Begin
  If (A < 0) Or (A >= NAn) Then Exit;
  Money := Money + SpPrice[AnSp[A]] * 6 Div 10;
  FinCur[EX_ANIMAL] := FinCur[EX_ANIMAL] - SpPrice[AnSp[A]] * 6 Div 10;
  News(SpName[AnSp[A]] + ' ' + AnNm[A] + ' a rejoint un autre zoo.');
  DelAnimal(A);
  PlaySnd(SN_COIN);
End;

Procedure FireStaff(S : LongInt);
Begin
  If (S < 0) Or (S >= NSt) Then Exit;
  News(StName[StK[S]] + ' renvoy'#130'.');
  DelStaff(S);
End;

{ ==================================================================== }
{ Mode visiteur : on dirige un visiteur ou un gardien                   }
{ ==================================================================== }

Var
  KeyT : Array[0..3] Of LongInt;   { fleches tenues (gauche, droite, haut, bas) }
  FollowA : LongInt;               { animal suivi par la camera }

Procedure ViewMode(M : LongInt);
Var J : LongInt;
Begin
  If M = ViewOn Then M := -1;
  ViewOn := M;
  FollowA := -1;
  If M >= 0 Then
  Begin
    PlX := EntX * FP + FP Div 2; PlZ := EntZ * FP + FP Div 2; PlAng := 768; PlFr := 0; PlMoving := 0; PlCarry := 0;
    { premiere case d'allee devant l'entree }
    For J := 0 To 3 Do
      If InMap(EntX + DX4[J], EntZ + DZ4[J]) Then
        If Ter[TI(EntX + DX4[J], EntZ + DZ4[J])] = T_PATH Then
        Begin
          PlX := (EntX + DX4[J]) * FP + FP Div 2; PlZ := (EntZ + DZ4[J]) * FP + FP Div 2;
        End;
    CamX := PlX; CamZ := PlZ;
    If Zoom < 1 Then SetZoom(1);
    NeedBg := 1;
    If M = 0 Then HelpS := 'Mode visiteur : Espace pour acheter, regarder un animal.'
    Else HelpS := 'Mode gardien : Espace pour nourrir un enclos ou nettoyer.';
  End
  Else HelpS := '';
  NeedPanel := 1;
End;

Function PlOk(X1, Z1, X2, Z2 : LongInt) : Boolean;
Begin
  If (X1 = X2) And (Z1 = Z2) Then
  Begin
    PlOk := True;
    Exit;
  End;
  If ViewOn = 0 Then PlOk := VisStep(X1, Z1, X2, Z2) Else PlOk := StaffOk(X1, Z1, X2, Z2);
End;

Procedure PlayerStep;
Var Da, Db, Dx, Dz, Nx, Nz, V : LongInt;
Begin
  If ViewOn < 0 Then Exit;
  If PlCarry > 0 Then Dec(PlCarry);
  Da := 0; Db := 0;
  If KeyT[2] > 0 Then Begin Da := Da - 1; Db := Db - 1; End;
  If KeyT[3] > 0 Then Begin Da := Da + 1; Db := Db + 1; End;
  If KeyT[0] > 0 Then Begin Da := Da - 1; Db := Db + 1; End;
  If KeyT[1] > 0 Then Begin Da := Da + 1; Db := Db - 1; End;
  For V := 0 To 3 Do
    If KeyT[V] > 0 Then Dec(KeyT[V]);
  If (Da = 0) And (Db = 0) Then
  Begin
    PlMoving := 0;
    Exit;
  End;
  { direction affichee -> monde }
  Case Rot Of
    0 : Begin Dx := Da; Dz := Db; End;
    1 : Begin Dx := Db; Dz := -Da; End;
    2 : Begin Dx := -Da; Dz := -Db; End;
  Else
    Begin Dx := -Db; Dz := Da; End;
  End;
  V := 14;
  If (Dx <> 0) And (Dz <> 0) Then V := 10;
  Nx := PlX + Dx * V; Nz := PlZ + Dz * V;
  If PlOk(PlX Div FP, PlZ Div FP, Nx Div FP, Nz Div FP) Then
  Begin
    PlX := Nx; PlZ := Nz;
  End
  Else If PlOk(PlX Div FP, PlZ Div FP, Nx Div FP, PlZ Div FP) Then PlX := Nx
  Else If PlOk(PlX Div FP, PlZ Div FP, PlX Div FP, Nz Div FP) Then PlZ := Nz;
  PlAng := IAng(Dx, Dz);
  PlMoving := 1;
  Inc(PlFr);
  CamX := PlX; CamZ := PlZ;
  NeedBg := 1;
End;

Function NearestAnimal(Px, Pz, R : LongInt) : LongInt;
Var A, Best, D, Bd : LongInt;
Begin
  Best := -1; Bd := R * R;
  For A := 0 To NAn - 1 Do
  Begin
    D := Sqr((AnX[A] - Px) Div 16) + Sqr((AnZ[A] - Pz) Div 16);
    If D < Bd Then
    Begin
      Bd := D; Best := A;
    End;
  End;
  NearestAnimal := Best;
End;

Procedure OpenDlg(K : LongInt); Forward;

{ action (Espace) du mode visiteur ; rend un message }
Function PlayerAction : String;
Var X, Z, J, Nx, Nz, I, E, O, A, K : LongInt;
Begin
  PlayerAction := '';
  X := PlX Div FP; Z := PlZ Div FP;
  If ViewOn = 1 Then
  Begin
    { nettoyer : sa case ou une voisine }
    For J := -1 To 3 Do
    Begin
      If J < 0 Then Begin Nx := X; Nz := Z; End Else Begin Nx := X + DX4[J]; Nz := Z + DZ4[J]; End;
      If Not InMap(Nx, Nz) Then Continue;
      I := TI(Nx, Nz);
      If Litter[I] > 0 Then
      Begin
        Litter[I] := 0;
        PlCarry := 12;
        PlaySnd(SN_CLEAN);
        ScanEnclosures;
        PlayerAction := 'Vous ramassez les d'#130'chets.';
        Exit;
      End;
    End;
    { nourrir l'enclos ou l'on est, ou un enclos voisin (par-dessus la cloture) }
    For J := -1 To 3 Do
    Begin
      If J < 0 Then Begin Nx := X; Nz := Z; End Else Begin Nx := X + DX4[J]; Nz := Z + DZ4[J]; End;
      If Not InMap(Nx, Nz) Then Continue;
      E := Encl[TI(Nx, Nz)];
      If (E > 0) And (CountIn(E) > 0) Then
      Begin
        EnFood[E] := 100;
        For K := 0 To NAn - 1 Do
          If AnEn[K] = E Then AnHun[K] := MinI(100, AnHun[K] + 30);
        PlCarry := 16;
        PlaySnd(SN_EAT);
        PlayerAction := 'Vous nourrissez l''enclos ' + IStr(E) + '.';
        Exit;
      End;
    End;
    PlayerAction := 'Approchez-vous d''un enclos ou de d'#130'chets.';
    Exit;
  End;
  { visiteur : kiosque voisin }
  For J := 0 To 3 Do
  Begin
    Nx := X + DX4[J]; Nz := Z + DZ4[J];
    If Not InMap(Nx, Nz) Then Continue;
    O := ObjT[TI(Nx, Nz)] - 1;
    If (O >= 0) And (ObjSell[O] > 0) Then
    Begin
      Earn(IN_SHOP, ObjSell[O]);
      PlaySnd(SN_COIN);
      PlCarry := 20;
      PlayerAction := 'Vous achetez : ' + ObjName[O] + ' (' + Money2(ObjSell[O]) + ').';
      Exit;
    End;
  End;
  A := NearestAnimal(PlX, PlZ, 4 * FP Div 16);
  If A >= 0 Then
  Begin
    DlgSel := A;
    OpenDlg(DK_ANIMAL);
    PlayerAction := SpName[AnSp[A]] + ' ' + AnNm[A];
    Exit;
  End;
  PlayerAction := 'Rien ici. Approchez-vous d''un kiosque ou d''un enclos.';
End;

{ ==================================================================== }
{ Construction automatique (/AUTO) et cartes de depart                  }
{ ==================================================================== }

Const
  { especes construites par /AUTO, dans l'ordre }
  NAUTO = 30;
  AutoSp : Array[0..NAUTO - 1] Of Byte = (
    SP_ZEBRA, SP_GIRAFFE, SP_LION, SP_PENGUIN, SP_FLAMINGO, SP_ELEPH, SP_TIGER, SP_DOLPHIN, SP_HIPPO, SP_GORILLA,
    SP_PANDA, SP_POLAR, SP_CAMEL, SP_KANGA, SP_RHINO, SP_SEALION, SP_ORCA, SP_WOLF, SP_CROC, SP_PARA, SP_TRIC,
    SP_STEGO, SP_TREX, SP_APATO, SP_HUMP, SP_SPERM, SP_MAMMOTH, SP_UNICORN, SP_SHARK, SP_NESSIE);

  AutoDino : Array[0..9] Of Byte = (
    SP_PARA, SP_TRIC, SP_STEGO, SP_IGUANO, SP_APATO, SP_ALLO, SP_TREX, SP_SPINO, SP_MAMMOTH, SP_PLESIO);
  AutoSea : Array[0..9] Of Byte = (
    SP_DOLPHIN, SP_SEALION, SP_PENGUIN, SP_ORCA, SP_SHARK, SP_TUNA, SP_ESEAL, SP_POLAR, SP_HUMP, SP_SQUID);

Var
  AutoK, AutoT, AutoSlot : LongInt;

{ espece numero K de la liste de /AUTO (selon la carte) }
Function AutoPick(K : LongInt) : LongInt;
Begin
  K := K Mod (NAUTO + 10);
  If K < 10 Then
  Begin
    If Scen = 3 Then AutoPick := AutoDino[K]
    Else If Scen = 2 Then AutoPick := AutoSea[K]
    Else AutoPick := AutoSp[K];
  End
  Else AutoPick := AutoSp[(K - 10) Mod NAUTO];
End;

{ allee droite entre deux cases (horizontale puis verticale) }
Procedure PathLine(X1, Z1, X2, Z2 : LongInt);
Var X, Z, S : LongInt;
Begin
  If X1 <= X2 Then S := 1 Else S := -1;
  X := X1;
  While True Do
  Begin
    If InMap(X, Z1) And (ObjT[TI(X, Z1)] <> O_ENTRY + 1) Then
    Begin
      Ter[TI(X, Z1)] := T_PATH;
      If ObjT[TI(X, Z1)] <> 0 Then If Blocks(TI(X, Z1)) Then ObjT[TI(X, Z1)] := 0;
    End;
    If X = X2 Then Break;
    X := X + S;
  End;
  If Z1 <= Z2 Then S := 1 Else S := -1;
  Z := Z1;
  While True Do
  Begin
    If InMap(X2, Z) And (ObjT[TI(X2, Z)] <> O_ENTRY + 1) Then
    Begin
      Ter[TI(X2, Z)] := T_PATH;
      If ObjT[TI(X2, Z)] <> 0 Then If Blocks(TI(X2, Z)) Then ObjT[TI(X2, Z)] := 0;
    End;
    If Z = Z2 Then Break;
    Z := Z + S;
  End;
  Changed := 1;
End;

{ place un objet sans payer (cartes de depart) }
Procedure PutObj(X, Z, O, R : LongInt);
Begin
  If Not InMap(X, Z) Then Exit;
  ObjT[TI(X, Z)] := O + 1; ObjR[TI(X, Z)] := R And 3;
  Changed := 1;
End;

{ emplacements d'enclos le long des allees : la grille de /AUTO.
  Rangee de 4 enclos de 11 x 10 au nord et au sud de chaque allee
  est-ouest. }
Procedure SlotRect(K : LongInt; Var X1, Z1, X2, Z2, Gs : LongInt);
Var Row, Col, Zp : LongInt;
Begin
  Row := K Div 8; Col := (K Mod 8) Div 2;
  Zp := 100 - Row * 26;      { allee est-ouest de cette rangee }
  X1 := 30 + Col * 13; X2 := X1 + 10;
  If Col >= 2 Then
  Begin
    { l'allee de l'entree (x = 56) passe entre la 2e et la 3e colonne }
    X1 := X1 + 2; X2 := X2 + 2;
  End;
  If (K And 1) = 0 Then
  Begin
    Z1 := Zp - 11; Z2 := Zp - 2; Gs := 2;
  End
  Else
  Begin
    Z1 := Zp + 2; Z2 := Zp + 11; Gs := 0;
  End;
End;

Procedure AutoPaths;
Var R, Zp : LongInt;
Begin
  { allee de l'entree vers le nord, puis allees est-ouest }
  PathLine(EntX, EntZ - 1, EntX, 100 - 3 * 26);
  For R := 0 To 3 Do
  Begin
    Zp := 100 - R * 26;
    PathLine(28, Zp, 82, Zp);
    PathLine(28, Zp + 1, 28, Zp + 1);
  End;
  PathLine(28, 100, 28, 100 - 3 * 26);
  PathLine(82, 100, 82, 100 - 3 * 26);
End;

{ un enclos complet pour une espece, sur l'emplacement K }
Procedure BuildFor(Sp, K : LongInt; Pay : Boolean);
Var X1, Z1, X2, Z2, Gs, X, Z, T, F, N, J, A, C, O : LongInt; Ok : Boolean;
Begin
  SlotRect(K, X1, Z1, X2, Z2, Gs);
  T := SpBio1[Sp];
  { terrain }
  For Z := Z1 To Z2 Do
    For X := X1 To X2 Do
    Begin
      Dummy := Ord(PaintTer(X, Z, T));
      If (SpKind[Sp] = 2) And (X >= X2 - 3) And (Z >= Z1 + 2) And (Z <= Z2 - 2) Then
      Begin
        If T = T_SNOW Then Dummy := Ord(PaintTer(X, Z, T_SALT)) Else Dummy := Ord(PaintTer(X, Z, T_FRESH));
      End;
      If (SpKind[Sp] = 0) And (X > X1 + 1) And (Z > Z1 + 1) And (Hash(X, Z, Sp) Mod 4 = 0) Then
        Dummy := Ord(PaintTer(X, Z, SpBio2[Sp]));
      If (SpKind[Sp] = 1) Then
      Begin
        If (X = X1) Or (Z = Z1) Or (X = X2) Or (Z = Z2) Then Dummy := Ord(PaintTer(X, Z, T_SAND))
        Else Dummy := Ord(PaintTer(X, Z, T));
      End;
    End;
  { cloture assez solide }
  F := 1;
  While (F < NFT - 1) And (FtStr[F] < SpFence[Sp]) Do Inc(F);
  If (F = FT_IRON) And (SpKind[Sp] <> 0) Then F := FT_GLASS;
  If SpFence[Sp] <= 1 Then
    If (Sp = SP_PENGUIN) Or (SpKind[Sp] = 1) Then F := FT_GLASS Else F := FT_WOOD;
  FenceRect(X1, Z1, X2, Z2, F, Gs);
  { decor : plantes, rochers, abri, jouet }
  N := 0;
  For J := 0 To 40 Do
  Begin
    If N >= 5 Then Break;
    X := X1 + 1 + Hash(J, K, 1) Mod (X2 - X1 - 1); Z := Z1 + 1 + Hash(J, K, 2) Mod (Z2 - Z1 - 1);
    If (ObjT[TI(X, Z)] = 0) And Not IsWater(Ter[TI(X, Z)]) Then
    Begin
      If N < 3 Then O := SpPlant[Sp] Else If N = 3 Then O := O_ROCK Else O := O_BOULDER;
      If (O = O_ICEBERG) Then O := O_ICEROCK;
      PutObj(X, Z, O, J);
      Inc(N);
    End;
  End;
  If SpKind[Sp] = 1 Then
  Begin
    PutObj(X1 + 2, Z1 + 3, O_ROCK, 0);
    If (Sp = SP_DOLPHIN) Or (Sp = SP_ORCA) Then
    Begin
      { tunnel au milieu du bassin (les visiteurs passent dessous) ;
        baignade au bord, cote allee }
      X := (X1 + X2) Div 2;
      For Z := Z1 To Z2 Do
      Begin
        Ter[TI(X, Z)] := T;
        ObjT[TI(X, Z)] := O_TUNNEL + 1; ObjR[TI(X, Z)] := 0;
      End;
      If Gs = 2 Then Z := Z2 + 1 Else Z := Z1 - 1;
      PathLine(X, Z, X, Z);
      PutObj(X1 + 2, Z, O_DSWIM, 0);
    End;
  End
  Else
  Begin
    X := X1 + 1; Z := Z1 + 1;
    If ObjT[TI(X, Z)] <> 0 Then X := X + 1;
    If SpTier[Sp] >= 5 Then PutObj(X, Z, O_CAVE, 0) Else PutObj(X, Z, O_HUT, 1);
    PutObj(X2 - 1, Z1 + 1, O_TROUGH, 0);
    If (Sp = SP_GORILLA) Or (Sp = SP_PANDA) Then PutObj(X1 + 2, Z2 - 1, O_CLIMB, 0)
    Else If SpTier[Sp] < 5 Then PutObj(X1 + 2, Z2 - 1, O_LOG, 1);
  End;
  { borne devant l'enclos, kiosque, poubelle ou banc : sur la bande
    entre la cloture et l'allee }
  If Gs = 2 Then Z := Z2 + 1 Else Z := Z1 - 1;
  If InMap(X1 + 1, Z) And (Ter[TI(X1 + 1, Z)] <> T_PATH) Then PutObj(X1 + 1, Z, O_INFO, 0);
  If InMap(X2 - 1, Z) And (Ter[TI(X2 - 1, Z)] <> T_PATH) Then
    Case K Mod 6 Of
      0 : PutObj(X2 - 1, Z, O_DRINKS, 2);
      1 : PutObj(X2 - 1, Z, O_ICECR, 2);
      2 : PutObj(X2 - 1, Z, O_BENCH, 2);
      3 : PutObj(X2 - 1, Z, O_HOTDOG, 2);
      4 : PutObj(X2 - 1, Z, O_BIN, 0);
    Else
      PutObj(X2 - 1, Z, O_TOILET, 2);
    End;
  ScanEnclosures;
  Changed := 0;
  { animaux : un couple, plus selon le groupe }
  X := (X1 + X2) Div 2; Z := (Z1 + Z2) Div 2;
  N := MinI(SpGroup[Sp], 3);
  If N < 2 Then N := 2;
  If (Sp = SP_TREX) Or (Sp = SP_SPINO) Or (Sp = SP_NESSIE) Or (Sp = SP_SPERM) Or (Sp = SP_HUMP) Then N := 1;
  For J := 0 To N - 1 Do
  Begin
    Ok := False;
    For C := 0 To 30 Do
    Begin
      If Ok Then Break;
      X := X1 + 1 + Rnd(X2 - X1 - 1); Z := Z1 + 1 + Rnd(Z2 - Z1 - 1);
      If ((SpKind[Sp] = 1) = IsWater(Ter[TI(X, Z)])) Or (SpKind[Sp] = 2) Then
        If Not Blocks(TI(X, Z)) And (Encl[TI(X, Z)] > 0) Then Ok := True;
    End;
    If Not Ok Then Continue;
    If Pay Then
    Begin
      If Not CanPay(SpPrice[Sp]) Then Break;
      Spend(EX_ANIMAL, SpPrice[Sp]);
    End;
    A := AddAnimal(Sp, X, Z);
    If A >= 0 Then
    Begin
      AnSex[A] := J And 1; AnAge[A] := 40 + Rnd(300);
      EnFood[AnEn[A]] := 100;
    End;
  End;
  NeedBg := 1; MiniT := 0;
End;

{ une etape de /AUTO : un nouvel enclos de temps en temps, du personnel }
Procedure AutoStep;
Var Sp, N, K, J : LongInt;
Begin
  Inc(AutoT);
  If AutoT < 160 Then Exit;
  AutoT := 0;
  { personnel : un gardien pour deux enclos, un employe pour 40 visiteurs }
  N := 0; K := 0;
  For J := 0 To NSt - 1 Do
    If StK[J] = ST_KEEPER Then Inc(N) Else If StK[J] = ST_CLEANER Then Inc(K);
  If (N * 2 < AutoSlot) And CanPay(StSalary[ST_KEEPER]) Then
  Begin
    Dummy := HireAt(ST_KEEPER, EntX, EntZ - 1);
    Exit;
  End;
  If (K * 40 < NVi + 20) And (K < 6) Then
  Begin
    Dummy := HireAt(ST_CLEANER, EntX, EntZ - 1);
    Exit;
  End;
  If ResBudget < 3 Then ResBudget := 3;
  If AutoSlot >= 32 Then Exit;
  { prochaine espece disponible et abordable }
  For J := 0 To NAUTO + 9 Do
  Begin
    Sp := AutoPick(AutoK + J);
    If Locked(SpTier[Sp]) Then Continue;
    If CountSp(-1, Sp) > 0 Then Continue;
    If HasSpecies(Sp, Sp) > 0 Then Continue;
    If Not CanPay(SpPrice[Sp] * 2 + 6000) Then Continue;
    Spend(EX_BUILD, 4000);
    BuildFor(Sp, AutoSlot, True);
    Inc(AutoSlot);
    AutoK := AutoK + J + 1;
    News('Construction automatique : enclos pour ' + SpName[Sp] + '.');
    PlaySnd(SN_BUILD);
    Exit;
  End;
End;

{ ==================================================================== }
{ Cartes et scenarios                                                   }
{ ==================================================================== }

Procedure ClearMap;
Var I : LongInt;
Begin
  For I := 0 To MN - 1 Do
  Begin
    Ter[I] := T_GRASS; ObjT[I] := 0; ObjR[I] := 0; FenN[I] := 0; FenW[I] := 0; FenCN[I] := 100; FenCW[I] := 100;
    Encl[I] := 0; Litter[I] := 0; Owned[I] := 1;
  End;
  For I := 0 To (MW + 1) * (MH + 1) - 1 Do Hgt[I] := 4;
  NAn := 0; NVi := 0; NSt := 0; NEn := 0;
  For I := 0 To MAXE Do EnFood[I] := 100;
End;

{ colline douce autour de (Cx, Cz) }
Procedure Hill(Cx, Cz, R, H : LongInt);
Var X, Z, D, V : LongInt;
Begin
  For Z := Cz - R To Cz + R Do
    For X := Cx - R To Cx + R Do
      If (X >= 0) And (Z >= 0) And (X <= MW) And (Z <= MH) Then
      Begin
        D := ISqrt(Sqr(X - Cx) + Sqr(Z - Cz));
        If D < R Then
        Begin
          V := 4 + H * (R - D) Div R;
          If V > Hgt[HI(X, Z)] Then Hgt[HI(X, Z)] := Clamp(V, 0, 24);
        End;
      End;
End;

{ arbres et rochers au hasard dans un rectangle (decor, sans payer) }
Procedure Scatter(X1, Z1, X2, Z2, N : LongInt; O1, O2 : LongInt);
Var K, X, Z : LongInt;
Begin
  For K := 1 To N Do
  Begin
    X := X1 + Rnd(X2 - X1 + 1); Z := Z1 + Rnd(Z2 - Z1 + 1);
    If Not InMap(X, Z) Then Continue;
    If (ObjT[TI(X, Z)] = 0) And (Ter[TI(X, Z)] <> T_PATH) And Not IsWater(Ter[TI(X, Z)]) Then
      If Rnd(3) = 0 Then PutObj(X, Z, O2, Rnd(4)) Else PutObj(X, Z, O1, Rnd(4));
  End;
End;

Procedure TerRect(X1, Z1, X2, Z2, T : LongInt);
Var X, Z : LongInt;
Begin
  For Z := Z1 To Z2 Do
    For X := X1 To X2 Do
      If InMap(X, Z) Then Ter[TI(X, Z)] := T;
End;

Procedure SetGoals(R, V, S, M, D, Mar, Y : LongInt; T : String);
Begin
  GoalRating := R; GoalVis := V; GoalSpec := S; GoalMoney := M; GoalDino := D; GoalMarine := Mar; GoalYears := Y;
  GoalText[0] := T; GoalDone := 0;
End;

{ une partie commence pour GAMERS.DLL }
Procedure GmStartGame;
Begin
  If (TestMode = 0) And (AutoAll = 0) And (DemoOn = 0) And (FnGmStart <> 0) Then
  Begin
    If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then Dummy := DllCall(FnGmEnd, GmId, ZooValue, 2, GameSteps Div 20);
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End;
End;

Procedure NewGame(Map, Mode : LongInt);
Var K, X, Z : LongInt;
Begin
  ClearMap;
  Money := 60000; Day := 0; DayT := 0; EntryPrice := 15; Rating := 10; ResLevel := 0; ResPts := 0; ResBudget := 1;
  FreeMode := Mode; Scen := Map; GameSteps := 0;
  For K := 0 To NFIN - 1 Do Begin FinCur[K] := 0; FinLast[K] := 0; FinYear[K] := 0; End;
  TotVisitors := 0; TotBirths := 0; TotEscapes := 0; VisToday := 0; VisLastMonth := 0; AvgVisHap := 7000;
  AvgAnHap := 0; Clean := 100; Awards := 0; ZooOpen := 1; NewsN := 0; TickerT := 0; Swims := 0; TunnelVis := 0;
  AutoK := 0; AutoT := 100; AutoSlot := 0; FollowA := -1; SelKind := 0; DlgK := DK_NONE; ViewOn := -1;
  EntX := 56; EntZ := 122;
  ScenName := MapName[Map];
  { decor commun : bordure boisee }
  Scatter(1, 1, MW - 2, 8, 120, O_OAK, O_PINE);
  Scatter(1, 1, 10, MH - 2, 120, O_OAK, O_BIRCH);
  Scatter(MW - 10, 1, MW - 2, MH - 2, 120, O_PINE, O_OAK);
  Case Map Of
    0 :
      Begin
        Hill(20, 30, 14, 4); Hill(100, 20, 18, 6); Hill(110, 110, 12, 3);
        TerRect(96, 96, 106, 104, T_FRESH);
        SetGoals(50, 500, 6, 0, 0, 0, 3, 'Sur ce terrain vierge, cr'#130'ez un zoo de six esp'#138'ces qui attire 500 visiteurs et obtient une note de 50 en trois ans.');
      End;
    1 :
      Begin
        Money := 25000;
        Hill(110, 30, 14, 5);
        SetGoals(60, 1000, 10, 0, 0, 0, 4, 'Ce petit zoo de campagne a trois enclos. Agrandissez-le : dix esp'#138'ces, 1 000 visiteurs et une note de 60 en quatre ans.');
      End;
    2 :
      Begin
        Money := 90000; ResLevel := 2; ResPts := TierCost[2];
        { la mer a l'est, une plage }
        For Z := 0 To MH - 1 Do
          For X := 0 To MW - 1 Do
          Begin
            K := 96 + (ISin((Z * 9) And 1023) * 4) Div 16384;
            If X > K Then Ter[TI(X, Z)] := T_SALT
            Else If X > K - 5 Then Ter[TI(X, Z)] := T_SAND;
          End;
        For Z := 0 To MH Do
          For X := 0 To MW Do
            If X > 92 Then Hgt[HI(X, Z)] := 3;
        For K := 0 To MN - 1 Do
          If (Ter[K] = T_SALT) Or (Ter[K] = T_SAND) Then If ObjT[K] <> 0 Then ObjT[K] := 0;
        Scatter(84, 10, 92, 120, 30, O_PALM, O_ROCK);
        SetGoals(55, 800, 0, 0, 0, 4, 4, 'Au bord de la mer : pr'#130'sentez quatre esp'#138'ces marines, ouvrez un tunnel sous-marin et atteignez une note de 55.');
      End;
    3 :
      Begin
        Money := 400000; ResLevel := 5; ResPts := TierCost[5];
        { vallee entouree de falaises }
        For Z := 0 To MH Do
          For X := 0 To MW Do
          Begin
            K := MinI(MinI(X, MW - X), MinI(Z, MH - Z));
            If K < 14 Then Hgt[HI(X, Z)] := Clamp(4 + (14 - K) * 2 Div 3, 4, 14);
          End;
        For Z := 0 To MH - 1 Do
          For X := 0 To MW - 1 Do
            If (Hash(X Div 6, Z Div 6, 77) Mod 3 = 0) Then Ter[TI(X, Z)] := T_JUNGLE
            Else If (Hash(X Div 9, Z Div 9, 78) Mod 5 = 0) Then Ter[TI(X, Z)] := T_MARSH;
        TerRect(96, 20, 108, 34, T_FRESH);
        Scatter(12, 12, 116, 116, 200, O_FERN, O_JUNGLE);
        SetGoals(60, 600, 0, 0, 4, 0, 4, 'La vall'#130'e perdue cache des dinosaures. Pr'#130'sentez quatre esp'#138'ces pr'#130'historiques et obtenez une note de 60.');
      End;
  End;
  If FreeMode <> 0 Then
  Begin
    ResLevel := NTIER - 1; ResPts := TierCost[NTIER - 1]; Money := 0;
    GoalText[0] := 'Mode libre : argent illimit'#130' et toutes les esp'#138'ces d'#130'bloqu'#130'es.';
  End;
  { entree et allee principale }
  For Z := EntZ - 12 To EntZ + 2 Do
    For X := EntX - 6 To EntX + 6 Do
      If InMap(X, Z) Then ObjT[TI(X, Z)] := 0;
  Ter[TI(EntX, EntZ)] := T_PATH;
  PutObj(EntX, EntZ, O_ENTRY, 0);
  PathLine(EntX, EntZ - 1, EntX, EntZ - 6);
  PutObj(EntX - 1, EntZ - 3, O_FLOWERS, 0); PutObj(EntX + 1, EntZ - 3, O_FLOWERS, 0);
  PutObj(EntX + 1, EntZ - 5, O_INFO, 1); PutObj(EntX - 1, EntZ - 5, O_BIN, 0);
  If Map = 1 Then
  Begin
    { petit zoo existant : allees, trois enclos, kiosque, personnel }
    AutoPaths;
    BuildFor(SP_LION, 0, False);
    BuildFor(SP_ZEBRA, 1, False);
    BuildFor(SP_GIRAFFE, 3, False);
    AutoSlot := 4;
    PutObj(EntX + 1, 99, O_DRINKS, 0); PutObj(EntX - 1, 101, O_TOILET, 0);
    Dummy := AddStaff(ST_KEEPER, EntX, 100); Dummy := AddStaff(ST_CLEANER, EntX, 99);
  End
  Else If Map = 3 Then
  Begin
    AutoPaths;
    BuildFor(SP_PARA, 1, False);
    AutoSlot := 2;
    Dummy := AddStaff(ST_KEEPER, EntX, 100);
  End
  Else If Map = 2 Then
  Begin
    AutoPaths;
    Dummy := AddStaff(ST_KEEPER, EntX, 100);
  End
  Else PathLine(EntX, EntZ - 6, EntX, 100);
  ScanEnclosures;
  Changed := 0;
  CamX := EntX * FP; CamZ := 92 * FP;
  If (Map = 1) Or (Map = 3) Then
  Begin
    CamX := 43 * FP; CamZ := 101 * FP;
  End;
  Rot := 0;
  ComputeRating;
  NeedBg := 1; MiniT := 0; NeedPanel := 1;
  SetTool(CT_INFO);
  GmStartGame;
  If FreeMode <> 0 Then News('Mode libre sur la carte ' + MapName[Map] + '.')
  Else News('Bienvenue au zoo ! ' + Copy(GoalText[0], 1, 60));
End;

{ ==================================================================== }
{ Enregistrement : ZOO.SAV, quatre emplacements                         }
{ ==================================================================== }

Const
  SAVHDR = 512;
  SLOTSZ = 400000;

Var
  SavF : File;
  SavOk : Boolean;
  SV : Array[0..127] Of LongInt;
  { copie en memoire au lieu du fichier (demonstration, demande 312) :
    SavMem <> Nil, SavPos octets deja copies, SavMax taille du bloc }
  SavMem : PBA;
  SavPos, SavMax : LongInt;

Procedure SavBlock(A, N : LongInt; W : Boolean);
Var P : PByte;
Begin
  If Not SavOk Then Exit;
  P := Pointer(A);
  If SavMem <> Nil Then
  Begin
    If SavPos + N > SavMax Then
    Begin
      SavOk := False;
      Exit;
    End;
    If W Then Move(P^, SavMem^[SavPos], N) Else Move(SavMem^[SavPos], P^, N);
    SavPos := SavPos + N;
    Exit;
  End;
  If W Then BlockWrite(SavF, P^, N) Else BlockRead(SavF, P^, N);
  If IOResult <> 0 Then SavOk := False;
End;

Procedure Scalars(W : Boolean);
Var K : LongInt;

  Procedure X(Var V : LongInt);
  Begin
    If W Then SV[K] := V Else V := SV[K];
    Inc(K);
  End;

Begin
  K := 0;
  X(Money); X(Day); X(DayT); X(EntryPrice); X(Rating); X(ResLevel); X(ResPts); X(ResBudget); X(FreeMode); X(Scen);
  X(GameSteps); X(TotVisitors); X(TotBirths); X(TotEscapes); X(VisToday); X(VisLastMonth); X(AvgVisHap);
  X(AvgAnHap); X(Clean); X(Awards); X(ZooOpen); X(GoalRating); X(GoalVis); X(GoalSpec); X(GoalMoney); X(GoalYears);
  X(GoalDone); X(GoalDino); X(GoalMarine); X(EntX); X(EntZ); X(Swims); X(TunnelVis); X(NAn); X(NVi); X(NSt);
  X(CamX); X(CamZ); X(Rot); X(AutoK); X(AutoSlot);
End;

{ les donnees d'une partie, dans l'ordre de ZOO.SAV (fichier ou memoire) }
Procedure SavData(W : Boolean);
Begin
  SavBlock(LongInt(@SV), SizeOf(SV), W);
  SavBlock(LongInt(@Ter), SizeOf(Ter), W); SavBlock(LongInt(@Hgt), SizeOf(Hgt), W);
  SavBlock(LongInt(@ObjT), SizeOf(ObjT), W); SavBlock(LongInt(@ObjR), SizeOf(ObjR), W);
  SavBlock(LongInt(@FenN), SizeOf(FenN), W); SavBlock(LongInt(@FenW), SizeOf(FenW), W);
  SavBlock(LongInt(@FenCN), SizeOf(FenCN), W); SavBlock(LongInt(@FenCW), SizeOf(FenCW), W);
  SavBlock(LongInt(@Litter), SizeOf(Litter), W); SavBlock(LongInt(@EnFood), SizeOf(EnFood), W);
  SavBlock(LongInt(@FinCur), SizeOf(FinCur), W); SavBlock(LongInt(@FinLast), SizeOf(FinLast), W);
  SavBlock(LongInt(@FinYear), SizeOf(FinYear), W);
  SavBlock(LongInt(@AnSp), SizeOf(AnSp), W); SavBlock(LongInt(@AnX), SizeOf(AnX), W);
  SavBlock(LongInt(@AnZ), SizeOf(AnZ), W); SavBlock(LongInt(@AnA), SizeOf(AnA), W);
  SavBlock(LongInt(@AnAge), SizeOf(AnAge), W); SavBlock(LongInt(@AnSex), SizeOf(AnSex), W);
  SavBlock(LongInt(@AnHun), SizeOf(AnHun), W); SavBlock(LongInt(@AnHea), SizeOf(AnHea), W);
  SavBlock(LongInt(@AnHap), SizeOf(AnHap), W); SavBlock(LongInt(@AnFree), SizeOf(AnFree), W);
  SavBlock(LongInt(@AnBaby), SizeOf(AnBaby), W); SavBlock(LongInt(@AnSick), SizeOf(AnSick), W);
  SavBlock(LongInt(@AnId), SizeOf(AnId), W); SavBlock(LongInt(@AnNm), SizeOf(AnNm), W);
  SavBlock(LongInt(@ViX), SizeOf(ViX), W); SavBlock(LongInt(@ViZ), SizeOf(ViZ), W);
  SavBlock(LongInt(@ViK), SizeOf(ViK), W); SavBlock(LongInt(@ViCol), SizeOf(ViCol), W);
  SavBlock(LongInt(@ViMon), SizeOf(ViMon), W); SavBlock(LongInt(@ViHap), SizeOf(ViHap), W);
  SavBlock(LongInt(@ViHun), SizeOf(ViHun), W); SavBlock(LongInt(@ViThi), SizeOf(ViThi), W);
  SavBlock(LongInt(@ViLoo), SizeOf(ViLoo), W); SavBlock(LongInt(@ViEne), SizeOf(ViEne), W);
  SavBlock(LongInt(@ViSeen), SizeOf(ViSeen), W); SavBlock(LongInt(@ViSpent), SizeOf(ViSpent), W);
  SavBlock(LongInt(@StK), SizeOf(StK), W); SavBlock(LongInt(@StX), SizeOf(StX), W);
  SavBlock(LongInt(@StZ), SizeOf(StZ), W); SavBlock(LongInt(@StWork), SizeOf(StWork), W);
  SavBlock(LongInt(@NewsS), SizeOf(NewsS), W); SavBlock(LongInt(@NewsD), SizeOf(NewsD), W);
  SavBlock(LongInt(@GoalText), SizeOf(GoalText), W); SavBlock(LongInt(@ScenName), SizeOf(ScenName), W);
End;

{ etat en cours des animaux, visiteurs et employes (memoire seulement :
  la partie du joueur reprend exactement ou elle en etait apres la
  demonstration) }
Procedure SavLive(W : Boolean);
Begin
  SavBlock(LongInt(@AnTx), SizeOf(AnTx), W); SavBlock(LongInt(@AnTz), SizeOf(AnTz), W);
  SavBlock(LongInt(@AnSt), SizeOf(AnSt), W); SavBlock(LongInt(@AnT), SizeOf(AnT), W);
  SavBlock(LongInt(@AnFr), SizeOf(AnFr), W); SavBlock(LongInt(@AnSwim), SizeOf(AnSwim), W);
  SavBlock(LongInt(@AnPreg), SizeOf(AnPreg), W);
  SavBlock(LongInt(@ViA), SizeOf(ViA), W); SavBlock(LongInt(@ViSt), SizeOf(ViSt), W);
  SavBlock(LongInt(@ViT), SizeOf(ViT), W); SavBlock(LongInt(@ViTh), SizeOf(ViTh), W);
  SavBlock(LongInt(@ViThT), SizeOf(ViThT), W); SavBlock(LongInt(@ViTx), SizeOf(ViTx), W);
  SavBlock(LongInt(@ViTz), SizeOf(ViTz), W); SavBlock(LongInt(@ViGoal), SizeOf(ViGoal), W);
  SavBlock(LongInt(@ViNp), SizeOf(ViNp), W); SavBlock(LongInt(@ViPi), SizeOf(ViPi), W);
  SavBlock(LongInt(@ViAge), SizeOf(ViAge), W); SavBlock(LongInt(@ViFr), SizeOf(ViFr), W);
  SavBlock(LongInt(@ViLit), SizeOf(ViLit), W); SavBlock(LongInt(@ViPath), SizeOf(ViPath), W);
  SavBlock(LongInt(@StA), SizeOf(StA), W); SavBlock(LongInt(@StSt), SizeOf(StSt), W);
  SavBlock(LongInt(@StT), SizeOf(StT), W); SavBlock(LongInt(@StTx), SizeOf(StTx), W);
  SavBlock(LongInt(@StTz), SizeOf(StTz), W); SavBlock(LongInt(@StJob), SizeOf(StJob), W);
  SavBlock(LongInt(@StEn), SizeOf(StEn), W); SavBlock(LongInt(@StNp), SizeOf(StNp), W);
  SavBlock(LongInt(@StPi), SizeOf(StPi), W); SavBlock(LongInt(@StFr), SizeOf(StFr), W);
  SavBlock(LongInt(@StHome), SizeOf(StHome), W); SavBlock(LongInt(@StFx), SizeOf(StFx), W);
  SavBlock(LongInt(@StFz), SizeOf(StFz), W); SavBlock(LongInt(@StPath), SizeOf(StPath), W);
  SavBlock(LongInt(@NewsN), 4, W); SavBlock(LongInt(@TickerT), 4, W);
End;

Function SlotIO(Slot : LongInt; W : Boolean) : Boolean;
Var Hd : Array[0..SAVHDR - 1] Of Byte; K, Sz, Off, N : LongInt; Zb : Array[0..4095] Of Byte; S : String;
Begin
  SlotIO := False;
  For K := 0 To SAVHDR - 1 Do Hd[K] := 0;
  Assign(SavF, 'ZOO.SAV');
  Reset(SavF, 1);
  If IOResult <> 0 Then
  Begin
    If Not W Then Exit;
    Rewrite(SavF, 1);
    If IOResult <> 0 Then Exit;
    Hd[0] := Ord('Z'); Hd[1] := Ord('O'); Hd[2] := Ord('O'); Hd[3] := Ord('1');
    BlockWrite(SavF, Hd, SAVHDR);
    If IOResult <> 0 Then
    Begin
      Close(SavF);
      Exit;
    End;
  End
  Else
  Begin
    BlockRead(SavF, Hd, SAVHDR);
    If (IOResult <> 0) Or (Hd[0] <> Ord('Z')) Or (Hd[3] <> Ord('1')) Then
    Begin
      Close(SavF);
      Exit;
    End;
  End;
  SavOk := True;
  Off := SAVHDR + Slot * SLOTSZ;
  If W Then
  Begin
    { complete le fichier jusqu'a l'emplacement }
    Sz := FileSize(SavF);
    If Sz < Off Then
    Begin
      For K := 0 To 4095 Do Zb[K] := 0;
      Seek(SavF, Sz);
      While Sz < Off Do
      Begin
        N := MinI(4096, Off - Sz);
        BlockWrite(SavF, Zb, N);
        Sz := Sz + N;
      End;
    End;
    { description de l'emplacement dans l'en-tete }
    S := ScenName + ', ' + DateStr(Day) + ', ' + NStr(Money) + ' $';
    If FreeMode <> 0 Then S := ScenName + ' (libre), ' + DateStr(Day);
    S := Copy(S, 1, 60);
    Hd[8 + Slot * 64] := Length(S);
    For K := 1 To Length(S) Do Hd[8 + Slot * 64 + K] := Ord(S[K]);
    Seek(SavF, 0);
    BlockWrite(SavF, Hd, SAVHDR);
    Scalars(True);
  End
  Else
  Begin
    If Hd[8 + Slot * 64] = 0 Then
    Begin
      Close(SavF);
      Exit;
    End;
  End;
  Seek(SavF, Off);
  SavData(W);
  Close(SavF);
  If IOResult <> 0 Then SavOk := False;
  If Not SavOk Then Exit;
  If Not W Then
  Begin
    Scalars(False);
    { etats remis a zero }
    For K := 0 To NAn - 1 Do
    Begin
      AnSt[K] := AS_IDLE; AnT[K] := 10 + Rnd(40); AnTx[K] := AnX[K]; AnTz[K] := AnZ[K]; AnFr[K] := 0; AnPreg[K] := 0;
    End;
    For K := 0 To NVi - 1 Do
    Begin
      ViSt[K] := VS_WALK; ViT[K] := 0; ViTh[K] := 0; ViThT[K] := 0; ViTx[K] := ViX[K] Div FP; ViTz[K] := ViZ[K] Div FP;
      ViGoal[K] := -1; ViNp[K] := 0; ViPi[K] := 0; ViAge[K] := 0; ViFr[K] := 0; ViLit[K] := 0; ViA[K] := 0;
    End;
    For K := 0 To NSt - 1 Do
    Begin
      StSt[K] := SS_IDLE; StT[K] := 10; StTx[K] := StX[K] Div FP; StTz[K] := StZ[K] Div FP; StJob[K] := J_NONE;
      StEn[K] := 0; StNp[K] := 0; StPi[K] := 0; StFr[K] := 0; StHome[K] := 0; StA[K] := 0;
    End;
    NewsN := 8;
    ScanEnclosures;
    For K := 0 To NAn - 1 Do
      If AnFree[K] = 0 Then AnEn[K] := Encl[TI(AnX[K] Div FP, AnZ[K] Div FP)];
    ComputeRating;
    ViewOn := -1; FollowA := -1; SelKind := 0;
    NeedBg := 1; MiniT := 0; NeedPanel := 1;
  End;
  SlotIO := True;
End;

Procedure ReadSlots;
Var Hd : Array[0..SAVHDR - 1] Of Byte; K, J, N : LongInt;
Begin
  For K := 0 To 3 Do SlotInfo[K] := '(vide)';
  Assign(SavF, 'ZOO.SAV');
  Reset(SavF, 1);
  If IOResult <> 0 Then Exit;
  BlockRead(SavF, Hd, SAVHDR);
  If (IOResult = 0) And (Hd[0] = Ord('Z')) Then
    For K := 0 To 3 Do
    Begin
      N := Hd[8 + K * 64];
      If (N > 0) And (N <= 60) Then
      Begin
        SlotInfo[K] := '';
        For J := 1 To N Do SlotInfo[K] := SlotInfo[K] + Chr(Hd[8 + K * 64 + J]);
      End;
    End;
  Close(SavF);
  If IOResult <> 0 Then ;
End;

Procedure SaveSlot(K : LongInt);
Begin
  If SlotIO(K, True) Then
  Begin
    News('Partie enregistr'#130'e dans ZOO.SAV (emplacement ' + IStr(K + 1) + ').');
    PlaySnd(SN_DONE);
  End
  Else
  Begin
    News('Impossible d''enregistrer ZOO.SAV.');
    PlaySnd(SN_ERR);
  End;
End;

Procedure LoadSlot(K : LongInt);
Begin
  If SlotIO(K, False) Then
  Begin
    News('Partie charg'#130'e (emplacement ' + IStr(K + 1) + ').');
    PlaySnd(SN_DONE);
    SetTool(CT_INFO);
  End
  Else
  Begin
    News('Impossible de lire cet emplacement de ZOO.SAV.');
    PlaySnd(SN_ERR);
  End;
End;

{ ==================================================================== }
{ Souris, clavier, menus, fenetre PM                                    }
{ ==================================================================== }

Const
  CM_NEW = 101; CM_SAVE = 102; CM_LOAD = 103; CM_PAUSE = 104; CM_QUIT = 105; CM_DEMO = 106;
  CM_B0 = 200;          { 200 + categorie d'outil }
  CM_A_BUY = 301; CM_A_LIST = 302; CM_A_RES = 303;
  CM_S_HIRE = 401; CM_S_LIST = 402;
  CM_Z_PRICE = 501; CM_Z_FIN = 502; CM_Z_RATING = 503; CM_Z_GOALS = 504; CM_Z_STATS = 505; CM_Z_VISIT = 506;
  CM_Z_KEEPER = 507;
  CM_V_ROTL = 601; CM_V_ROTR = 602; CM_V_ZIN = 603; CM_V_ZOUT = 604; CM_V_MAP = 605; CM_V_GRID = 606;
  CM_V_HFENCE = 607; CM_V_HOBJ = 608; CM_V_TUNNEL = 609;
  CM_O_SOUND = 701; CM_O_MUSIC = 702; CM_O_SPD0 = 703; CM_O_SPD1 = 704; CM_O_SPD2 = 705; CM_O_EDGE = 706;
  CM_O_PAD = 707; CM_O_PADVIB = 708;
  CM_H_RULES = 801; CM_H_KEYS = 802; CM_H_ENCY = 803; CM_H_ABOUT = 804;

Var
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;
  BmW, BmH : LongInt;
  RDrag, RDX, RDY, RMoved, LDown : LongInt;
  EdgeOn, MusicOn, MusicT, MsT, LastHovX, LastHovZ : LongInt;
  Tick : LongInt;

Procedure StopDemo; Forward;

{ ---- curseur de l'outil (appele a la fin du dessin de la vue) ---- }
Procedure DrawCursor;
Var X1, Z1, X2, Z2, X, Z, N, C, Nx, Nz, O : LongInt; North : Boolean;
Begin
  If (HovOk = 0) Or (DlgK <> DK_NONE) Or (ViewOn >= 0) Then Exit;
  If (MsX >= VW) Or (MsY >= VH) Then Exit;
  C := C_WHITE;
  Case Tool Of
    CT_TER, CT_PATH, CT_DEMOL, CT_FENCE :
      Begin
        If Tool = CT_DEMOL Then C := C_RED;
        If DragOn = 1 Then
        Begin
          X1 := MinI(DragX0, HovX); X2 := MaxI(DragX0, HovX); Z1 := MinI(DragZ0, HovZ); Z2 := MaxI(DragZ0, HovZ);
          If (X2 - X1 + 1) * (Z2 - Z1 + 1) <= 900 Then
          Begin
            For Z := Z1 To Z2 Do
              For X := X1 To X2 Do
                If (Tool <> CT_FENCE) Or (X = X1) Or (X = X2) Or (Z = Z1) Or (Z = Z2) Then TileOutline(X, Z, C);
          End
          Else
          Begin
            TileOutline(X1, Z1, C); TileOutline(X2, Z2, C); TileOutline(X1, Z2, C); TileOutline(X2, Z1, C);
          End;
          N := (X2 - X1 + 1) * (Z2 - Z1 + 1);
          If Tool = CT_FENCE Then N := 2 * (X2 - X1 + 1) + 2 * (Z2 - Z1 + 1);
          If (ToolItem < ItN) And (Tool <> CT_DEMOL) Then
            TextOut(MsX + 14, MsY + 4, Money2(N * ItPr[ToolItem]), C_YELLOW, C_BLACK);
        End
        Else If Tool = CT_FENCE Then
        Begin
          EdgeNb(HovX, HovZ, HovEdge, Nx, Nz);
          If Nx >= 0 Then
          Begin
            FenceCell(HovX, HovZ, Nx, Nz, X, North);
            If X >= 0 Then EdgeLine(X Mod MW, X Div MW, North, C_YELLOW);
          End;
        End
        Else TileOutline(HovX, HovZ, C);
      End;
    CT_RELIEF, CT_ANIMAL, CT_STAFF, CT_INFO : TileOutline(HovX, HovZ, C);
    CT_PLANT, CT_SHELT, CT_FAC, CT_MARINE :
      If ToolItem < ItN Then
      Begin
        O := ItV[ToolItem];
        If O >= 1000 Then TileOutline(HovX, HovZ, C)
        Else
        Begin
          If PlaceOk(HovX, HovZ, O) And (ItLock[ToolItem] = 0) Then N := 1 Else N := 2;
          DrawObject(HovX, HovZ, O, GhostRot, N);
          TileOutline(HovX, HovZ, C);
        End;
      End;
  End;
End;

{ ---- camera ---- }

Procedure ScrollBy(Sx, Sy : LongInt);
Var Da, Db, Dx, Dz : LongInt;
Begin
  Da := ((Sx + 2 * Sy) * FP) Div TW;
  Db := ((2 * Sy - Sx) * FP) Div TW;
  Case Rot Of
    0 : Begin Dx := Da; Dz := Db; End;
    1 : Begin Dx := Db; Dz := -Da; End;
    2 : Begin Dx := -Da; Dz := -Db; End;
  Else
    Begin Dx := -Db; Dz := Da; End;
  End;
  CamX := CamX + Dx; CamZ := CamZ + Dz;
  FollowA := -1;
  NeedBg := 1;
End;

Procedure RotateView(D : LongInt);
Begin
  Rot := (Rot + D + 4) And 3;
  NeedBg := 1; MiniT := 0;
  PlaySnd(SN_CLICK);
End;

Procedure Resize(W, H : LongInt);
Begin
  CW := Clamp(W, 64, MaxVW); CH := Clamp(H, 64, MaxVH);
  FbW := (CW + 3) And Not 3;
  VW := MaxI(32, CW - PalW); VH := MaxI(32, CH - StatH);
  HdrInit(LongInt(@BmiV), FbW, CH);
  BmW := FbW; BmH := CH;
  NeedBg := 1; NeedPanel := 1; PrvOk := 0;
End;

{ ---- boites ---- }

Procedure OpenDlg(K : LongInt);
Begin
  DlgK := K; DlgTop := 0; DlgT := 0;
  If (K = DK_CATALOG) Or (K = DK_ENCY) Then
  Begin
    If (Tool = CT_ANIMAL) And (ToolItem < NSP) Then DlgSel := ToolItem Else DlgSel := 0;
  End;
  If (K = DK_SAVE) Or (K = DK_LOAD) Then ReadSlots;
  If K = DK_NEW Then
  Begin
    NewMap := Scen; NewMode := FreeMode;
  End;
  PlaySnd(SN_CLICK);
  DragOn := 0;
End;

Procedure CloseDlg;
Begin
  DlgK := DK_NONE;
  LastMs := NowMs; AccMs := 0;
  MsT := 0;
End;

Procedure ShowRules; Forward;

Procedure DlgCmd(Id : LongInt);
Var K : LongInt;
Begin
  If Id = B_CLOSE Then
  Begin
    CloseDlg;
    Exit;
  End;
  Case DlgK Of
    DK_CATALOG, DK_ENCY :
      Begin
        If (Id >= B_ROW) And (Id < B_ROW + NSP) Then DlgSel := Id - B_ROW
        Else If Id = B_PREV Then DlgSel := (DlgSel + NSP - 1) Mod NSP
        Else If Id = B_NEXT Then DlgSel := (DlgSel + 1) Mod NSP
        Else If Id = B_BUY Then
        Begin
          K := DlgSel;
          CloseDlg;
          SetTool(CT_ANIMAL);
          ToolItem := K;
          HelpS := 'Cliquez dans un enclos pour placer : ' + SpName[K] + '.';
        End
        Else If Id = B_OK Then CloseDlg;
      End;
    DK_PRICE :
      Begin
        Case Id Of
          B_MINUS : EntryPrice := EntryPrice - 1;
          B_PLUS : EntryPrice := EntryPrice + 1;
          B_MINUS5 : EntryPrice := EntryPrice - 5;
          B_PLUS5 : EntryPrice := EntryPrice + 5;
          B_OK : CloseDlg;
        End;
        EntryPrice := Clamp(EntryPrice, 0, 200);
      End;
    DK_HIRE :
      If (Id >= B_HIRE) And (Id < B_HIRE + NSTK) Then
      Begin
        Dummy := HireAt(Id - B_HIRE, EntX, EntZ - 1);
      End
      Else If Id = B_OK Then CloseDlg;
    DK_STAFF :
      If (Id >= B_FIRE2) And (Id < B_FIRE2 + MAXS) Then FireStaff(Id - B_FIRE2)
      Else If Id = B_UP Then DlgTop := MaxI(0, DlgTop - 5)
      Else If Id = B_DOWN Then DlgTop := DlgTop + 5
      Else If Id = B_OK Then CloseDlg;
    DK_ANLIST :
      If (Id >= B_ROW) And (Id < B_ROW + MAXA) Then
      Begin
        DlgSel := Id - B_ROW; DlgK := DK_ANIMAL;
      End
      Else If Id = B_UP Then DlgTop := MaxI(0, DlgTop - 5)
      Else If Id = B_DOWN Then DlgTop := DlgTop + 5
      Else If Id = B_OK Then CloseDlg;
    DK_RESEARCH :
      Case Id Of
        B_MINUS : ResBudget := MaxI(0, ResBudget - 1);
        B_PLUS : ResBudget := MinI(10, ResBudget + 1);
        B_OK : CloseDlg;
      End;
    DK_ANIMAL :
      Case Id Of
        B_SELL :
          Begin
            SellAnimal(DlgSel);
            CloseDlg;
          End;
        B_FOLLOW :
          Begin
            FollowA := DlgSel;
            CloseDlg;
          End;
        B_OK : CloseDlg;
      End;
    DK_STAFFI :
      Case Id Of
        B_FIRE :
          Begin
            FireStaff(DlgSel);
            CloseDlg;
          End;
        B_OK : CloseDlg;
      End;
    DK_NEW :
      If (Id >= B_MAP) And (Id < B_MAP + NMAP) Then NewMap := Id - B_MAP
      Else If (Id >= B_MODE) And (Id < B_MODE + 2) Then NewMode := Id - B_MODE
      Else If Id = B_START Then
      Begin
        CloseDlg;
        NewGame(NewMap, NewMode);
        PlaySnd(SN_START);
      End;
    DK_SAVE :
      If (Id >= B_SLOT) And (Id < B_SLOT + 4) Then
      Begin
        CloseDlg;
        SaveSlot(Id - B_SLOT);
      End;
    DK_LOAD :
      If (Id >= B_SLOT) And (Id < B_SLOT + 4) Then
      Begin
        CloseDlg;
        LoadSlot(Id - B_SLOT);
      End;
    DK_OBJ :
      Case Id Of
        B_ROT :
          Begin
            ObjR[TI(ObjX, ObjZ)] := (ObjR[TI(ObjX, ObjZ)] + 1) And 3;
            PlaySnd(SN_CLICK);
          End;
        B_SELL :
          Begin
            If DemolishAt(ObjX, ObjZ, -1) Then
            Begin
              PlaySnd(SN_DEMOL);
              AfterBuild;
            End;
            CloseDlg;
          End;
        B_FOLLOW :
          Begin
            TunEn := Encl[TI(ObjX, ObjZ)];
            DlgK := DK_TUNNEL; DlgT := 0;
          End;
        B_OK : CloseDlg;
      End;
  Else
    If Id = B_OK Then CloseDlg;
  End;
  NeedPanel := 1;
End;

Procedure DlgClick(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := BtN - 1 DownTo 0 Do
    If (X >= BtX1[K]) And (X <= BtX2[K]) And (Y >= BtY1[K]) And (Y <= BtY2[K]) Then
    Begin
      PlaySnd(SN_CLICK);
      DlgCmd(BtId[K]);
      Exit;
    End;
End;

{ ---- choix d'une entite sous la souris ---- }
Function PickEntity(X, Y : LongInt; Var Kind, Idx : LongInt) : Boolean;
Var K, Sx, Sy, D, Bd, H : LongInt;

  Procedure Try(Px, Pz, Hh, Kd, I : LongInt);
  Begin
    W2S(Px, Pz, GroundAt(Px, Pz), Sx, Sy);
    Sy := Sy - Hh Div 2;
    D := Sqr(Sx - X) + Sqr(Sy - Y);
    If D < Bd Then
    Begin
      Bd := D; Kind := Kd; Idx := I;
    End;
  End;

Begin
  Kind := 0; Idx := -1;
  Bd := Sqr(MaxI(10, TW Div 2));
  For K := 0 To NVi - 1 Do
    If ViSt[K] <> VS_HIDE Then Try(ViX[K], ViZ[K], TW * 3 Div 4, 2, K);
  For K := 0 To NSt - 1 Do Try(StX[K], StZ[K], TW * 3 Div 4, 3, K);
  Bd := Bd * 2;
  For K := 0 To NAn - 1 Do
  Begin
    H := TW * SpSc[AnSp[K]] Div 100;
    If SpKind[AnSp[K]] = 1 Then H := 0;
    Try(AnX[K], AnZ[K], H, 1, K);
  End;
  PickEntity := Idx >= 0;
End;

Procedure InfoClick;
Var K, I : LongInt;
Begin
  If PickEntity(MsX, MsY, K, I) Then
  Begin
    SelKind := K; SelIdx := I; DlgSel := I;
    Case K Of
      1 : OpenDlg(DK_ANIMAL);
      2 : OpenDlg(DK_VISITOR);
      3 : OpenDlg(DK_STAFFI);
    End;
    DlgSel := I;
    Exit;
  End;
  If HovOk = 0 Then Exit;
  I := TI(HovX, HovZ);
  If ObjT[I] > 0 Then
  Begin
    ObjX := HovX; ObjZ := HovZ;
    OpenDlg(DK_OBJ);
    Exit;
  End;
  If Encl[I] > 0 Then
  Begin
    OpenDlg(DK_ENCL);
    DlgSel := Encl[I];
  End;
End;

{ clic gauche dans la vue }
Procedure ViewDown;
Var It, V : LongInt;
Begin
  If HovOk = 0 Then Exit;
  If ToolItem < ItN Then
  Begin
    It := ToolItem; V := ItV[It];
    If (ItLock[It] <> 0) And (Tool <> CT_ANIMAL) Then
    Begin
      HelpS := 'Recherche n'#130'cessaire pour ' + ItNm[It] + '.';
      PlaySnd(SN_ERR);
      Exit;
    End;
  End
  Else V := 0;
  Case Tool Of
    CT_INFO : InfoClick;
    CT_TER, CT_PATH, CT_FENCE, CT_DEMOL :
      Begin
        DragOn := 1; DragX0 := HovX; DragZ0 := HovZ;
      End;
    CT_RELIEF :
      Begin
        Relief(HovX, HovZ, V);
        DragOn := 2; LastHovX := HovX; LastHovZ := HovZ;
      End;
    CT_PLANT, CT_SHELT, CT_FAC, CT_MARINE :
      If V >= 1000 Then
      Begin
        DragOn := 1; DragX0 := HovX; DragZ0 := HovZ;
      End
      Else Dummy := Ord(PlaceObj(HovX, HovZ, V, GhostRot));
    CT_ANIMAL : Dummy := PlaceAnimal(V, HovX, HovZ);
    CT_STAFF :
      If CanPay(StSalary[V]) Then Dummy := HireAt(V, HovX, HovZ);
  End;
End;

Procedure ViewUp;
Var V : LongInt;
Begin
  If DragOn = 1 Then
  Begin
    DragOn := 0;
    If ToolItem < ItN Then V := ItV[ToolItem] Else V := 0;
    Case Tool Of
      CT_TER : PaintRect(DragX0, DragZ0, HovX, HovZ, V);
      CT_PATH :
        If V = 0 Then PaintRect(DragX0, DragZ0, HovX, HovZ, T_PATH)
        Else PaintRect(DragX0, DragZ0, HovX, HovZ, T_GRASS);
      CT_FENCE : FenceTool(DragX0, DragZ0, HovX, HovZ, V);
      CT_DEMOL : DemolishRect(DragX0, DragZ0, HovX, HovZ);
      CT_MARINE : If V >= 1000 Then PaintRect(DragX0, DragZ0, HovX, HovZ, V - 1000);
    End;
  End;
  If DragOn = 2 Then DragOn := 0;
End;

Procedure PaletteClick(X, Y : LongInt);
Var K, R, X0 : LongInt;
Begin
  X0 := VW;
  For K := 0 To NCAT - 1 Do
    If (X >= X0 + 4 + (K Mod 4) * 40) And (X <= X0 + 41 + (K Mod 4) * 40) And (Y >= 4 + (K Div 4) * 33) And
       (Y <= 34 + (K Div 4) * 33) Then
    Begin
      SetTool(K);
      PlaySnd(SN_CLICK);
      HelpS := CatHelp[K];
      Exit;
    End;
  If (ItN > 0) And (Y >= ListY0) And (Y < ListY0 + ListRows * 16 + 2) Then
  Begin
    If (ItN > ListRows) And (X >= CW - 16) Then
    Begin
      If Y < ListY0 + ListRows * 8 Then ListTop := MaxI(0, ListTop - ListRows + 1)
      Else ListTop := MinI(ItN - ListRows, ListTop + ListRows - 1);
      If ToolItem < ListTop Then ToolItem := ListTop;
      If ToolItem >= ListTop + ListRows Then ToolItem := ListTop + ListRows - 1;
      Exit;
    End;
    R := (Y - ListY0 - 2) Div 16;
    If (R >= 0) And (ListTop + R < ItN) Then
    Begin
      ToolItem := ListTop + R;
      PlaySnd(SN_CLICK);
      If ItLock[ToolItem] <> 0 Then HelpS := 'Recherche n'#130'cessaire (Animaux, Recherche).'
      Else HelpS := ItNm[ToolItem] + ' : ' + Money2(ItPr[ToolItem]);
      If Tool = CT_ANIMAL Then
      Begin
        OpenDlg(DK_CATALOG);
        DlgSel := ToolItem;
      End;
    End;
    Exit;
  End;
  If (ShowMap <> 0) And (X >= MiniX) And (X < MiniX + MW) And (Y >= MiniY) And (Y < MiniY + MH) Then
  Begin
    D2W((X - MiniX) * FP + FP Div 2, (Y - MiniY) * FP + FP Div 2, CamX, CamZ);
    FollowA := -1;
    NeedBg := 1;
  End;
End;

Procedure StatusClick(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 2 Do
    If (X >= SpeedX + K * 20) And (X <= SpeedX + K * 20 + 18) Then
    Begin
      Speed := K;
      PlaySnd(SN_CLICK);
      Exit;
    End;
  If (X >= RotX) And (X <= RotX + 18) Then RotateView(-1)
  Else If (X >= RotX + 20) And (X <= RotX + 38) Then RotateView(1)
  Else If (X >= RotX + 42) And (X <= RotX + 60) Then SetZoom(Zoom + 1)
  Else If (X >= RotX + 62) And (X <= RotX + 80) Then SetZoom(Zoom - 1);
End;

Procedure MouseMove(Mp1 : LongInt);
Var X, Y, Ok : LongInt;
Begin
  { la demonstration tient la souris de la vue (curseur des outils) }
  If DemoOn <> 0 Then Exit;
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  If RDrag <> 0 Then
  Begin
    If (AbsI(X - RDX) + AbsI(Y - RDY)) > 2 Then RMoved := 1;
    If RMoved <> 0 Then ScrollBy(RDX - X, RDY - Y);
    RDX := X; RDY := Y;
  End;
  { le defilement par les bords ne part que si la souris a bouge }
  If (X <> MsX) Or (Y <> MsY) Then MsT := NowMs;
  MsX := X; MsY := Y;
  HovOk := 0;
  If (X >= 0) And (Y >= 0) And (X < VW) And (Y < VH) Then
  Begin
    MsIn := 1;
    If S2Tile(X, Y, HovX, HovZ) Then HovOk := 1;
    If (DragOn = 2) And (HovOk <> 0) And ((HovX <> LastHovX) Or (HovZ <> LastHovZ)) And (ToolItem < ItN) Then
    Begin
      Relief(HovX, HovZ, ItV[ToolItem]);
      LastHovX := HovX; LastHovZ := HovZ;
    End;
  End
  Else MsIn := 0;
End;

Procedure MouseDown(Mp1 : LongInt);
Var X, Y : LongInt;
Begin
  { un clic arrete la demonstration (et ne fait rien d'autre) }
  If DemoOn <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  MouseMove(Mp1);
  If AutoAll <> 0 Then AutoAll := 0;
  If DlgK <> DK_NONE Then
  Begin
    DlgClick(X, Y);
    Exit;
  End;
  If (X < VW) And (Y < VH) Then
  Begin
    If ViewOn >= 0 Then Exit;
    LDown := 1;
    ViewDown;
  End
  Else If (X >= VW) And (Y < VH) Then PaletteClick(X, Y)
  Else If Y >= VH Then StatusClick(X, Y);
End;

{ ---- aide ---- }

Procedure ShowRules;
Begin
  LClr;
  LAdd('Vous dirigez un zoo. Construisez des enclos (cl'#147'ture ferm'#130'e avec une porte), choisissez ');
  LAdd('le bon terrain, des plantes, un abri et des jouets, puis achetez les animaux dans le ');
  LAdd('catalogue (Animaux, Acheter). Chaque esp'#138'ce a ses besoins : terrain, espace, compagnons, ');
  LAdd('cl'#147'ture assez solide.'#13#10#13#10);
  LAdd('Les visiteurs entrent par l''entr'#130'e et suivent les all'#130'es. Ils paient le billet, ach'#138'tent ');
  LAdd('aux kiosques et cherchent toilettes, bancs et poubelles. Leurs bulles disent ce qui leur ');
  LAdd('manque. Les gardiens nourrissent les animaux, les employ'#130's ramassent les d'#130'chets et ');
  LAdd('r'#130'parent les cl'#147'tures, les soigneurs marins s''occupent des bassins.'#13#10#13#10);
  LAdd('Un animal heureux et en bonne sant'#130' peut avoir des petits ; une cl'#147'ture trop faible ou ');
  LAdd('ab'#238'm'#130'e le laisse s'''#130'chapper. La recherche d'#130'bloque de nouvelles esp'#138'ces, jusqu''aux ');
  LAdd('baleines, aux dinosaures et aux cr'#130'atures l'#130'gendaires. Bassins d''eau sal'#130'e : tunnel ');
  LAdd('sous-marin et baignade avec les dauphins.'#13#10#13#10);
  LAdd('La note du zoo d'#130'pend du bonheur des animaux et des visiteurs, de la propret'#130' et du ');
  LAdd('nombre d''esp'#138'ces. Suivez les objectifs du sc'#130'nario (Zoo, Objectifs).');
  Dummy := LMsgBox('R'#138'gles de Mon Zoo', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : outil de la palette (clic ou glisser), bouton droit : annuler ou faire glisser la ');
  LAdd('vue, clic sur un animal ou une personne : sa fiche, mini-carte : aller '#133' un endroit.'#13#10#13#10);
  LAdd('Fl'#138'ches : faire d'#130'filer la vue'#13#10);
  LAdd(', et . (ou Q et E) : tourner la vue'#13#10);
  LAdd('+ et - : zoom (trois niveaux)'#13#10);
  LAdd('R : tourner l''objet '#133' placer'#13#10);
  LAdd('Suppr : outil D'#130'molir     Echap : outil Informations'#13#10);
  LAdd('Espace : pause     1, 2, 3 : pause, normal, rapide'#13#10);
  LAdd('F2 : enregistrer     F3 : charger     F1 : r'#138'gles'#13#10);
  LAdd('V : mode visiteur (G : mode gardien) ; fl'#138'ches ou ZQSD pour marcher, Espace : action'#13#10);
  LAdd('A : acheter un animal     F : bilan financier'#13#10);
  LAdd('Partie, D'#130'monstration : le zoo se construit tout seul ; une touche, un clic ou un ');
  LAdd('bouton de la manette rend la main (votre partie reprend).'#13#10#13#10);
  LAdd('Manette : stick pour faire d'#130'filer ou marcher, A : action, B : pause, LB/RB : tourner, ');
  LAdd('X/Y : zoom.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

Var
  FpsV : LongInt;                 { images par seconde (dixiemes), mesurees a la minuterie }

Procedure ShowAbout;
Begin
  LClr;
  LAdd('Mon Zoo'#13#10'Jeu de gestion de zoo en vue isom'#130'trique pour OS2-Zero.'#13#10#13#10);
  LAdd('42 esp'#138'ces mod'#130'lis'#130'es en 3D et dessin'#130'es par le jeu lui-m'#136'me (pelage, rayures, ');
  LAdd('taches, ombres), visiteurs et personnel en dessin anim'#130', bassins, tunnel sous-marin, ');
  LAdd('dinosaures.'#13#10#13#10);
  LAdd('Sylvain Maltais (support@gladir.com)'#13#10'https://www.gladir.com/os2-0'#13#10#13#10);
  LAdd('Images rendues : ' + IStr(RendCnt) + ', ' + IStr(PoolUsed Div 1024) + ' Ko sur ' + IStr(PoolSz Div 1024) + ' Ko.');
  LAdd(#13#10'Affichage : ' + IStr(FpsV Div 10) + ',' + IStr(FpsV Mod 10) + ' images par seconde (' + IStr(CW) + ' x ' + IStr(CH) + ').');
  Dummy := LMsgBox(#133' propos de Mon Zoo', MB_OK Or MB_INFORMATION);
End;

{ ---- menus ---- }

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
  SetMark(CM_PAUSE, Speed = 0);
  SetMark(CM_O_SPD0, Speed = 0); SetMark(CM_O_SPD1, Speed = 1); SetMark(CM_O_SPD2, Speed = 2);
  SetMark(CM_O_SOUND, SoundOn <> 0); SetMark(CM_O_MUSIC, MusicOn <> 0); SetMark(CM_O_EDGE, EdgeOn <> 0);
  SetMark(CM_O_PAD, PadUse <> 0); SetMark(CM_O_PADVIB, PadVib <> 0);
  SetMark(CM_V_MAP, ShowMap <> 0); SetMark(CM_V_GRID, ShowGrid <> 0); SetMark(CM_V_HFENCE, HideFence <> 0);
  SetMark(CM_V_HOBJ, HideObj <> 0); SetMark(CM_Z_VISIT, ViewOn = 0); SetMark(CM_Z_KEEPER, ViewOn = 1);
  SetMark(CM_DEMO, DemoOn <> 0);
End;

{ ==================================================================== }
{ Demonstration (Partie -> Demonstration, demande 312)                  }
{ ==================================================================== }

{ La partie du joueur est mise de cote en memoire (SavData et SavLive,
  comme ZOO.SAV, plus l'etat en cours des personnages) ; la
  demonstration se joue sur une carte "Terrain vierge" a part, puis la
  partie du joueur est retablie telle quelle. Rien n'est ecrit dans
  ZOO.SAV, aucun trophee ni aucune partie n'est annonce a GAMERS.DLL.

  Deroulement, comme un joueur, a la minuterie (DemoTick, appele par
  TimerTick ; une etape attend DmDue) : choix de la prochaine espece
  abordable (liste de /AUTO, AutoPick), trace des allees d'une nouvelle
  rangee (outil Allees, la souris glisse case par case), terrain de
  l'enclos (outil Terrain, rectangle tire a la souris), cloture assez
  solide (outil Clotures), plantes, rochers, abri, mangeoire, jouet,
  borne et kiosque (un objet a la fois, son fantome d'abord), arrivee
  des animaux en gros plan (outil Animaux) avec la fiche du premier,
  embauche de gardiens et d'employes, puis le zoo vit en temps
  accelere (visiteurs, argent, recherche) pendant que la camera se
  promene, tourne et change de zoom, avec la fiche d'un visiteur ou
  d'un animal. Les vrais outils du jeu sont employes (PaintRect,
  FenceRect, PlaceObj, PlaceAnimal, HireAt) : prix, sons et nouvelles
  sont ceux d'une partie normale. Apres 16 enclos (deux rangees), vue
  d'ensemble puis une nouvelle demonstration recommence. }

Const
  DEMOSZ = 640000;           { copie de la partie du joueur }
  DEMOSLOTS = 16;            { enclos d'une demonstration }
  DP_START = 0; DP_CHOOSE = 1; DP_MOVE = 2; DP_PATH = 3; DP_TER = 4; DP_FENCE = 5; DP_OBJ = 6;
  DP_ANIMAL = 7; DP_STAFF = 8; DP_LIVE = 9; DP_FINAL = 10;

Var
  DemoBuf : PBA;
  DmPh, DmSub, DmDue, DmSp, DmSlot, DmRows, DmLoop, DmLives, DmWaitM : LongInt;
  DmX1, DmZ1, DmX2, DmZ2, DmGs : LongInt;         { enclos en construction }
  DmAx, DmAz, DmBx, DmBz, DmStep, DmSteps : LongInt; { glisser de la souris, de A vers B }
  DmTx, DmTz : LongInt;                          { cible de la camera (monde) }
  DmN, DmI, DmCard, DmSegN, DmSegI, DmCards : LongInt;
  DmOX, DmOZ, DmOO, DmOR : Array[0..39] Of LongInt;  { objets a poser (-1 : une case d'allee) }
  DmSX1, DmSZ1, DmSX2, DmSZ2 : Array[0..3] Of LongInt; { segments d'allee }
  { reglages du joueur pendant la demonstration }
  DkSpeed, DkZoom, DkTool, DkItem, DkView, DkGhost : LongInt;

{ copie de la partie (W) ou retour a la partie copiee }
Function DemoSnap(W : Boolean) : Boolean;
Begin
  DemoSnap := False;
  If DemoBuf = Nil Then DemoBuf := MemGet(DEMOSZ);
  If DemoBuf = Nil Then Exit;
  SavMem := DemoBuf; SavPos := 0; SavMax := DEMOSZ; SavOk := True;
  If W Then Scalars(True);
  SavData(W);
  SavLive(W);
  SavMem := Nil;
  If Not SavOk Then Exit;
  If Not W Then
  Begin
    Scalars(False);
    ScanEnclosures;
    Changed := 0;
    ComputeRating;
    NeedBg := 1; MiniT := 0; NeedPanel := 1;
  End;
  DemoSnap := True;
End;

{ la camera glisse vers la case (X, Z) }
Procedure DmLook(X, Z : LongInt);
Begin
  DmTx := X * FP + FP Div 2; DmTz := Z * FP + FP Div 2;
End;

Procedure DmCam;
Var D : LongInt;
Begin
  FollowA := -1;
  D := DmTx - CamX;
  If D <> 0 Then
  Begin
    If AbsI(D) <= 24 Then CamX := DmTx Else CamX := CamX + D Div 5;
    NeedBg := 1;
  End;
  D := DmTz - CamZ;
  If D <> 0 Then
  Begin
    If AbsI(D) <= 24 Then CamZ := DmTz Else CamZ := CamZ + D Div 5;
    NeedBg := 1;
  End;
End;

{ la "souris" de la demonstration sur la case (X, Z) : curseur de
  l'outil, fantome de l'objet, prix du rectangle }
Procedure DmHover(X, Z : LongInt);
Var Sx, Sy, Px, Pz : LongInt;
Begin
  HovX := X; HovZ := Z; HovOk := 1; HovEdge := 0;
  CamFix;
  Px := X * FP + FP Div 2; Pz := Z * FP + FP Div 2;
  W2S(Px, Pz, GroundAt(Px, Pz), Sx, Sy);
  MsX := Clamp(Sx, 0, VW - 1); MsY := Clamp(Sy, 0, VH - 1); MsIn := 1;
End;

{ choisit l'outil T et l'article V dans la palette }
Procedure DmTool(T, V : LongInt);
Var K : LongInt;
Begin
  If Tool <> T Then PlaySnd(SN_CLICK);
  SetTool(T);
  For K := 0 To ItN - 1 Do
    If ItV[K] = V Then ToolItem := K;
  HelpS := CatName[T];
End;

{ la souris glisse de (Ax, Az) a (Bx, Bz) en N pas, bouton enfonce }
Procedure DmDrag(Ax, Az, Bx, Bz, N : LongInt);
Begin
  DmAx := Ax; DmAz := Az; DmBx := Bx; DmBz := Bz; DmStep := 0; DmSteps := MaxI(1, N);
  DragOn := 1; DragX0 := Ax; DragZ0 := Az;
  DmHover(Ax, Az);
End;

Function DmDragStep : Boolean;
Begin
  If DmStep < DmSteps Then Inc(DmStep);
  DmHover(DmAx + (DmBx - DmAx) * DmStep Div DmSteps, DmAz + (DmBz - DmAz) * DmStep Div DmSteps);
  DmDragStep := DmStep >= DmSteps;
End;

{ terrain voulu dans l'enclos de l'espece Sp (comme BuildFor) }
Function DmTerAt(Sp, X, Z : LongInt) : LongInt;
Var T, R : LongInt;
Begin
  T := SpBio1[Sp]; R := T;
  If (SpKind[Sp] = 2) And (X >= DmX2 - 3) And (Z >= DmZ1 + 2) And (Z <= DmZ2 - 2) Then
  Begin
    If T = T_SNOW Then R := T_SALT Else R := T_FRESH;
  End;
  If (SpKind[Sp] = 0) And (X > DmX1 + 1) And (Z > DmZ1 + 1) And (Hash(X, Z, Sp) Mod 4 = 0) Then R := SpBio2[Sp];
  If SpKind[Sp] = 1 Then
  Begin
    If (X = DmX1) Or (Z = DmZ1) Or (X = DmX2) Or (Z = DmZ2) Then R := T_SAND Else R := T;
  End;
  DmTerAt := R;
End;

{ cloture assez solide pour l'espece (comme BuildFor) }
Function DmFence(Sp : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := 1;
  While (F < NFT - 1) And (FtStr[F] < SpFence[Sp]) Do Inc(F);
  If (F = FT_IRON) And (SpKind[Sp] <> 0) Then F := FT_GLASS;
  If SpFence[Sp] <= 1 Then
    If (Sp = SP_PENGUIN) Or (SpKind[Sp] = 1) Then F := FT_GLASS Else F := FT_WOOD;
  DmFence := F;
End;

{ nombre d'animaux achetes pour l'enclos (comme BuildFor) }
Function DmCount(Sp : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := MinI(SpGroup[Sp], 3);
  If N < 2 Then N := 2;
  If (Sp = SP_TREX) Or (Sp = SP_SPINO) Or (Sp = SP_NESSIE) Or (Sp = SP_SPERM) Or (Sp = SP_HUMP) Then N := 1;
  DmCount := N;
End;

{ prix approximatif de tout l'enclos de l'espece Sp dans l'emplacement K }
Function DmCost(Sp, K : LongInt) : LongInt;
Var X1, Z1, X2, Z2, Gs, C : LongInt;
Begin
  SlotRect(K, X1, Z1, X2, Z2, Gs);
  C := (X2 - X1 + 1) * (Z2 - Z1 + 1) * TerPrice[SpBio1[Sp]];
  C := C + (2 * (X2 - X1 + 1) + 2 * (Z2 - Z1 + 1)) * FtPrice[DmFence(Sp)];
  C := C + 3000 + DmCount(Sp) * SpPrice[Sp];
  If (Sp = SP_DOLPHIN) Or (Sp = SP_ORCA) Then C := C + (Z2 - Z1 + 1) * ObjPrice[O_TUNNEL] + ObjPrice[O_DSWIM];
  If K Div 8 >= DmRows Then C := C + 120 * TerPrice[T_PATH];
  DmCost := C + 2000;
End;

{ prochaine espece abordable de la liste de /AUTO ; -1 : aucune }
Function DmPick : LongInt;
Var J, Sp : LongInt;
Begin
  DmPick := -1;
  For J := 0 To NAUTO + 9 Do
  Begin
    Sp := AutoPick(AutoK + J);
    If Locked(SpTier[Sp]) Then Continue;
    If CountSp(-1, Sp) > 0 Then Continue;
    If HasSpecies(Sp, Sp) > 0 Then Continue;
    If Not CanPay(DmCost(Sp, AutoSlot)) Then Continue;
    AutoK := AutoK + J + 1;
    DmPick := Sp;
    Exit;
  End;
End;

{ case libre pour un objet du plan }
Function DmFree(X, Z : LongInt) : Boolean;
Var K : LongInt;
Begin
  DmFree := False;
  If Not InMap(X, Z) Then Exit;
  If ObjT[TI(X, Z)] <> 0 Then Exit;
  For K := 0 To DmN - 1 Do
    If (DmOX[K] = X) And (DmOZ[K] = Z) Then Exit;
  DmFree := True;
End;

Procedure DmAdd(X, Z, O, R : LongInt);
Begin
  If DmN > 39 Then Exit;
  DmOX[DmN] := X; DmOZ[DmN] := Z; DmOO[DmN] := O; DmOR[DmN] := R And 3;
  Inc(DmN);
End;

{ objets de l'enclos, dans l'ordre ou un joueur les poserait (decor de
  BuildFor : plantes, rochers, abri, mangeoire, jouet, borne, kiosque) }
Procedure DmPlan(Sp : LongInt);
Var J, X, Z, N, O, K : LongInt;
Begin
  DmN := 0; K := DmSlot;
  N := 0;
  For J := 0 To 40 Do
  Begin
    If N >= 5 Then Break;
    X := DmX1 + 1 + Hash(J, K, 1) Mod (DmX2 - DmX1 - 1); Z := DmZ1 + 1 + Hash(J, K, 2) Mod (DmZ2 - DmZ1 - 1);
    If DmFree(X, Z) And Not IsWater(Ter[TI(X, Z)]) And Not ((X = DmX1 + 1) And (Z = DmZ1 + 1)) Then
    Begin
      If N < 3 Then O := SpPlant[Sp] Else If N = 3 Then O := O_ROCK Else O := O_BOULDER;
      If O = O_ICEBERG Then O := O_ICEROCK;
      DmAdd(X, Z, O, J);
      Inc(N);
    End;
  End;
  If SpKind[Sp] = 1 Then
  Begin
    If DmFree(DmX1 + 2, DmZ1 + 3) Then DmAdd(DmX1 + 2, DmZ1 + 3, O_ROCK, 0);
    If (Sp = SP_DOLPHIN) Or (Sp = SP_ORCA) Then
    Begin
      { tunnel au milieu du bassin, case d'allee et baignade au bord }
      X := (DmX1 + DmX2) Div 2;
      For Z := DmZ1 To DmZ2 Do
        If ObjT[TI(X, Z)] <> O_TUNNEL + 1 Then DmAdd(X, Z, O_TUNNEL, 0);
      If DmGs = 2 Then Z := DmZ2 + 1 Else Z := DmZ1 - 1;
      DmAdd(X, Z, -1, 0);
      If DmFree(DmX1 + 2, Z) Then DmAdd(DmX1 + 2, Z, O_DSWIM, 0);
    End;
  End
  Else
  Begin
    X := DmX1 + 1; Z := DmZ1 + 1;
    If Not DmFree(X, Z) Then X := X + 1;
    If SpTier[Sp] >= 5 Then DmAdd(X, Z, O_CAVE, 0) Else DmAdd(X, Z, O_HUT, 1);
    If DmFree(DmX2 - 1, DmZ1 + 1) Then DmAdd(DmX2 - 1, DmZ1 + 1, O_TROUGH, 0);
    If DmFree(DmX1 + 2, DmZ2 - 1) Then
    Begin
      If (Sp = SP_GORILLA) Or (Sp = SP_PANDA) Then DmAdd(DmX1 + 2, DmZ2 - 1, O_CLIMB, 0)
      Else If SpTier[Sp] < 5 Then DmAdd(DmX1 + 2, DmZ2 - 1, O_LOG, 1);
    End;
  End;
  If DmGs = 2 Then Z := DmZ2 + 1 Else Z := DmZ1 - 1;
  If InMap(DmX1 + 1, Z) And (Ter[TI(DmX1 + 1, Z)] <> T_PATH) And DmFree(DmX1 + 1, Z) Then DmAdd(DmX1 + 1, Z, O_INFO, 0);
  If InMap(DmX2 - 1, Z) And (Ter[TI(DmX2 - 1, Z)] <> T_PATH) And DmFree(DmX2 - 1, Z) Then
    Case K Mod 6 Of
      0 : DmAdd(DmX2 - 1, Z, O_DRINKS, 2);
      1 : DmAdd(DmX2 - 1, Z, O_ICECR, 2);
      2 : DmAdd(DmX2 - 1, Z, O_BENCH, 2);
      3 : DmAdd(DmX2 - 1, Z, O_HOTDOG, 2);
      4 : DmAdd(DmX2 - 1, Z, O_BIN, 0);
    Else
      DmAdd(DmX2 - 1, Z, O_TOILET, 2);
    End;
End;

{ outil de la palette qui pose l'objet O }
Function DmObjTool(O : LongInt) : LongInt;
Begin
  If O < 0 Then DmObjTool := CT_PATH
  Else
    Case ObjCat[O] Of
      OC_PLANT, OC_ROCK : If O = O_ICEBERG Then DmObjTool := CT_MARINE Else DmObjTool := CT_PLANT;
      OC_SHELTER, OC_TOY : DmObjTool := CT_SHELT;
      OC_FAC, OC_DECO : DmObjTool := CT_FAC;
    Else
      DmObjTool := CT_MARINE;
    End;
End;

{ allees d'une nouvelle rangee : prolongement de l'allee de l'entree,
  puis vers l'ouest et vers l'est (la grille de /AUTO) }
Procedure DmPathPlan(R : LongInt);
Var Zp : LongInt;
Begin
  Zp := 100 - R * 26;
  DmSegN := 0;
  If R > 0 Then
  Begin
    DmSX1[0] := EntX; DmSZ1[0] := Zp + 25; DmSX2[0] := EntX; DmSZ2[0] := Zp;
    DmSegN := 1;
  End;
  DmSX1[DmSegN] := EntX - 1; DmSZ1[DmSegN] := Zp; DmSX2[DmSegN] := 28; DmSZ2[DmSegN] := Zp;
  Inc(DmSegN);
  DmSX1[DmSegN] := EntX + 1; DmSZ1[DmSegN] := Zp; DmSX2[DmSegN] := 82; DmSZ2[DmSegN] := Zp;
  Inc(DmSegN);
  DmSegI := 0;
End;

{ un zoo neuf pour la demonstration }
Procedure DemoReset;
Begin
  NewGame(0, 0);
  Money := 100000; ResBudget := 3;
  NewsN := 0; TickerT := 0;
  News('D'#130'monstration : un zoo se construit sur un terrain vierge.');
  AutoK := (DmLoop * 3) Mod 10; AutoSlot := 0;
  DmRows := 0; DmLives := 0; DmWaitM := 0; DmCards := 0;
  Speed := 1; SetZoom(1); Rot := 0;
  DmTx := CamX; DmTz := CamZ;
  DmTool(CT_INFO, 0);
  HovOk := 0; DragOn := 0; SelKind := 0;
  DmPh := DP_START; DmSub := 0; DmDue := NowMs + 2500;
  DmMsg := 'Un terrain vierge, 100 000 $';
  NeedBg := 1; MiniT := 0; NeedPanel := 1;
End;

Procedure DemoTitle;
Begin
  If Frame = 0 Then Exit;
  If DemoOn <> 0 Then Dummy := WinSetWindowText(Frame, Z2('Mon Zoo - D'#130'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z2('Mon Zoo'));
End;

Procedure StartDemo;
Var K : LongInt;
Begin
  If DemoOn <> 0 Then Exit;
  If DlgK <> DK_NONE Then CloseDlg;
  AutoAll := 0;
  If Not DemoSnap(True) Then
  Begin
    HelpS := 'M'#130'moire insuffisante pour la d'#130'monstration.';
    PlaySnd(SN_ERR);
    Exit;
  End;
  DkSpeed := Speed; DkZoom := Zoom; DkTool := Tool; DkItem := ToolItem; DkView := ViewOn; DkGhost := GhostRot;
  DemoOn := 1; DmLoop := 0;
  ViewOn := -1; DragOn := 0; RDrag := 0; LDown := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
  DemoReset;
  DemoTitle;
  SetMarks;
  PlaySnd(SN_START);
End;

Procedure StopDemo;
Begin
  If DemoOn = 0 Then Exit;
  DemoOn := 0;
  If DlgK <> DK_NONE Then CloseDlg;
  DragOn := 0; HovOk := 0; SelKind := 0; FollowA := -1;
  If Not DemoSnap(False) Then NewGame(0, 0);
  Speed := DkSpeed; SetZoom(DkZoom); SetTool(DkTool); ToolItem := DkItem; ViewOn := DkView; GhostRot := DkGhost;
  HelpS := 'Fin de la d'#130'monstration : votre partie reprend.';
  DmMsg := '';
  NeedBg := 1; MiniT := 0; NeedPanel := 1; PrvOk := 0;
  LastMs := NowMs; AccMs := 0;
  DemoTitle;
  SetMarks;
  PlaySnd(SN_CLICK);
End;

{ fin du mode Demonstration : vue d'ensemble, puis on recommence }
Procedure DmFinal;
Begin
  DmPh := DP_FINAL; DmSub := 0; DmDue := NowMs + 500;
End;

Procedure DmLive;
Begin
  DmPh := DP_LIVE; DmSub := 0; DmDue := NowMs + 400;
End;

Procedure DemoTick;
Var Now, K, X, Z, A, N, T, P, Nk, Nc : LongInt; Ok : Boolean;
Begin
  If DemoOn = 0 Then Exit;
  Now := NowMs;
  DmCam;
  If HovOk <> 0 Then DmHover(HovX, HovZ);
  If (Now < DmDue) And (DmDue - Now < 60000) Then Exit;
  Case DmPh Of
    DP_START :
      Begin
        DmPh := DP_CHOOSE; DmDue := Now + 200;
      End;
    DP_CHOOSE :
      Begin
        DmTool(CT_INFO, 0);
        HovOk := 0; DragOn := 0;
        If AutoSlot >= DEMOSLOTS Then
        Begin
          DmFinal;
          Exit;
        End;
        DmSlot := AutoSlot;
        SlotRect(DmSlot, DmX1, DmZ1, DmX2, DmZ2, DmGs);
        DmSp := DmPick;
        If DmSp < 0 Then
        Begin
          { pas assez d'argent : le zoo travaille encore un peu }
          Inc(DmWaitM);
          If DmWaitM > 8 Then DmFinal
          Else
          Begin
            DmMsg := 'On attend les recettes des visiteurs...';
            DmLive;
          End;
          Exit;
        End;
        DmWaitM := 0;
        DmMsg := 'Nouvel enclos : ' + SpName[DmSp];
        If Zoom <> 1 Then SetZoom(1);
        DmLook((DmX1 + DmX2) Div 2, (DmZ1 + DmZ2) Div 2);
        DmPh := DP_MOVE; DmDue := Now + 1500;
      End;
    DP_MOVE :
      Begin
        If DmSlot Div 8 >= DmRows Then
        Begin
          DmPathPlan(DmSlot Div 8);
          DmPh := DP_PATH;
        End
        Else DmPh := DP_TER;
        DmSub := 0; DmDue := Now + 200;
      End;
    DP_PATH :
      If DmSub = 0 Then
      Begin
        DmTool(CT_PATH, 0);
        DmMsg := 'Trac'#130' d''une all'#130'e';
        K := DmSegI;
        DmDrag(DmSX1[K], DmSZ1[K], DmSX2[K], DmSZ2[K], AbsI(DmSX2[K] - DmSX1[K]) + AbsI(DmSZ2[K] - DmSZ1[K]));
        DmLook(HovX, HovZ);
        DmSub := 1; DmDue := Now + 400;
      End
      Else
      Begin
        Ok := DmDragStep;
        DmLook(HovX, HovZ);
        DmDue := Now + 60;
        If Ok Then
        Begin
          K := DmSegI;
          PaintRect(DmSX1[K], DmSZ1[K], DmSX2[K], DmSZ2[K], T_PATH);
          { arbres sur le trace : enleves, comme PathLine }
          For Z := MinI(DmSZ1[K], DmSZ2[K]) To MaxI(DmSZ1[K], DmSZ2[K]) Do
            For X := MinI(DmSX1[K], DmSX2[K]) To MaxI(DmSX1[K], DmSX2[K]) Do
              If InMap(X, Z) And (ObjT[TI(X, Z)] <> 0) And (ObjT[TI(X, Z)] <> O_ENTRY + 1) Then
                If Blocks(TI(X, Z)) Then ObjT[TI(X, Z)] := 0;
          DragOn := 0;
          Inc(DmSegI);
          DmSub := 0; DmDue := Now + 700;
          If DmSegI >= DmSegN Then
          Begin
            Inc(DmRows);
            HovOk := 0;
            DmLook((DmX1 + DmX2) Div 2, (DmZ1 + DmZ2) Div 2);
            DmPh := DP_TER; DmDue := Now + 1200;
          End;
        End;
      End;
    DP_TER :
      If DmSub = 0 Then
      Begin
        T := SpBio1[DmSp];
        DmTool(CT_TER, T);
        DmMsg := SpName[DmSp] + ' : terrain (' + TerName[T] + ')';
        DmDrag(DmX1, DmZ1, DmX2, DmZ2, 12);
        DmSub := 1; DmDue := Now + 300;
      End
      Else If DmDragStep Then
      Begin
        N := 0;
        For Z := DmZ1 To DmZ2 Do
          For X := DmX1 To DmX2 Do
          Begin
            T := DmTerAt(DmSp, X, Z);
            If (Ter[TI(X, Z)] <> T) And CanPay(TerPrice[T]) Then
              If PaintTer(X, Z, T) Then
              Begin
                Spend(EX_BUILD, TerPrice[T]);
                Inc(N);
              End;
          End;
        If N > 0 Then PlaySnd(SN_BUILD);
        AfterBuild;
        DragOn := 0;
        DmPh := DP_FENCE; DmSub := 0; DmDue := Now + 800;
      End
      Else DmDue := Now + 90;
    DP_FENCE :
      If DmSub = 0 Then
      Begin
        K := DmFence(DmSp);
        DmTool(CT_FENCE, K);
        DmMsg := SpName[DmSp] + ' : cl'#147'ture (' + FtName[K] + ')';
        DmDrag(DmX1, DmZ1, DmX2, DmZ2, 10);
        DmSub := 1; DmDue := Now + 300;
      End
      Else If DmDragStep Then
      Begin
        K := DmFence(DmSp);
        P := (2 * (DmX2 - DmX1 + 1) + 2 * (DmZ2 - DmZ1 + 1)) * FtPrice[K];
        If TryPay(P) Then
        Begin
          FenceRect(DmX1, DmZ1, DmX2, DmZ2, K, DmGs);
          Changed := 1;
          PlaySnd(SN_FENCE);
          AfterBuild;
        End;
        DragOn := 0;
        DmPh := DP_OBJ; DmSub := 0; DmDue := Now + 800;
      End
      Else DmDue := Now + 90;
    DP_OBJ :
      If DmSub = 0 Then
      Begin
        DmPlan(DmSp);
        DmI := 0; DmSub := 1; DmDue := Now + 100;
      End
      Else If DmSub = 1 Then
      Begin
        If DmI >= DmN Then
        Begin
          HovOk := 0;
          DmPh := DP_ANIMAL; DmSub := 0; DmDue := Now + 600;
          Exit;
        End;
        A := DmOO[DmI];
        If A < 0 Then
        Begin
          DmTool(CT_PATH, 0);
          DmMsg := SpName[DmSp] + ' : all'#130'e vers le tunnel';
        End
        Else
        Begin
          DmTool(DmObjTool(A), A);
          DmMsg := SpName[DmSp] + ' : ' + ObjName[A];
        End;
        GhostRot := DmOR[DmI];
        DmHover(DmOX[DmI], DmOZ[DmI]);
        DmSub := 2;
        If A = O_TUNNEL Then DmDue := Now + 220 Else DmDue := Now + 600;
      End
      Else
      Begin
        A := DmOO[DmI]; X := DmOX[DmI]; Z := DmOZ[DmI];
        If A < 0 Then PaintRect(X, Z, X, Z, T_PATH)
        Else
        Begin
          If (A = O_TUNNEL) And Not IsWater(Ter[TI(X, Z)]) Then
            Dummy := Ord(PaintTer(X, Z, SpBio1[DmSp]));
          If PlaceOk(X, Z, A) Then Dummy := Ord(PlaceObj(X, Z, A, DmOR[DmI]));
        End;
        { la souris se leve : plus de fantome sur l'objet pose }
        HovOk := 0;
        Inc(DmI);
        DmSub := 1;
        If A = O_TUNNEL Then DmDue := Now + 80 Else DmDue := Now + 250;
      End;
    DP_ANIMAL :
      If DmSub = 0 Then
      Begin
        DmN := DmCount(DmSp); DmI := 0;
        DmTool(CT_ANIMAL, DmSp);
        DmMsg := 'Arriv'#130'e : ' + SpName[DmSp];
        SetZoom(2);
        DmLook((DmX1 + DmX2) Div 2, (DmZ1 + DmZ2) Div 2);
        DmSub := 1; DmDue := Now + 1000;
      End
      Else If DmSub = 1 Then
      Begin
        If DmI >= DmN Then
        Begin
          HovOk := 0;
          Inc(AutoSlot);
          DmPh := DP_STAFF; DmSub := 0; DmI := 0; DmDue := Now + 1500;
          Exit;
        End;
        { une case de l'enclos qui convient (comme BuildFor) }
        Ok := False;
        For K := 0 To 30 Do
        Begin
          If Ok Then Break;
          X := DmX1 + 1 + Rnd(DmX2 - DmX1 - 1); Z := DmZ1 + 1 + Rnd(DmZ2 - DmZ1 - 1);
          If ((SpKind[DmSp] = 1) = IsWater(Ter[TI(X, Z)])) Or (SpKind[DmSp] = 2) Then
            If Not Blocks(TI(X, Z)) And (Encl[TI(X, Z)] > 0) Then Ok := True;
        End;
        If Not Ok Then
        Begin
          Inc(DmI);
          Exit;
        End;
        DmHover(X, Z);
        DmSub := 2; DmDue := Now + 550;
      End
      Else If DmSub = 2 Then
      Begin
        A := PlaceAnimal(DmSp, HovX, HovZ);
        HovOk := 0;
        If A >= 0 Then EnFood[AnEn[A]] := 100;
        Inc(DmI);
        DmSub := 1; DmDue := Now + 650;
        If (DmI = 1) And (A >= 0) Then
        Begin
          DmCard := A;
          DmSub := 3; DmDue := Now + 900;
        End;
      End
      Else If DmSub = 3 Then
      Begin
        { la fiche du nouveau pensionnaire (panneau Informations) }
        HovOk := 0;
        If DmCard < NAn Then
        Begin
          SelKind := 1; SelIdx := DmCard;
          OpenDlg(DK_ANIMAL);
          DlgSel := DmCard;
          DmMsg := 'Fiche de l''animal : ' + SpName[AnSp[DmCard]];
          Inc(DmCards);
        End;
        DmSub := 4; DmDue := Now + 3800;
      End
      Else
      Begin
        If DlgK <> DK_NONE Then CloseDlg;
        SelKind := 0;
        DmMsg := 'Arriv'#130'e : ' + SpName[DmSp];
        DmSub := 1; DmDue := Now + 500;
      End;
    DP_STAFF :
      If DmSub = 0 Then
      Begin
        { un gardien pour deux enclos, un employe pour 40 visiteurs }
        Nk := 0; Nc := 0;
        For K := 0 To NSt - 1 Do
          If StK[K] = ST_KEEPER Then Inc(Nk) Else If StK[K] = ST_CLEANER Then Inc(Nc);
        DmN := -1;
        If (Nk * 2 < AutoSlot) And CanPay(StSalary[ST_KEEPER] * 2) Then DmN := ST_KEEPER
        Else If (Nc * 40 < NVi + 20) And (Nc < 6) And CanPay(StSalary[ST_CLEANER] * 2) Then DmN := ST_CLEANER;
        If (DmN < 0) Or (DmI >= 2) Then
        Begin
          DmLive;
          Exit;
        End;
        If Zoom <> 1 Then SetZoom(1);
        DmTool(CT_STAFF, DmN);
        DmMsg := 'Embauche : ' + StName[DmN];
        DmLook(EntX, EntZ - 5);
        DmHover(EntX, EntZ - 2);
        DmSub := 1; DmDue := Now + 1200;
      End
      Else
      Begin
        Dummy := HireAt(DmN, EntX, EntZ - 2);
        Inc(DmI);
        DmSub := 0; DmDue := Now + 900;
      End;
    DP_LIVE :
      If DmSub = 0 Then
      Begin
        DmTool(CT_INFO, 0);
        HovOk := 0;
        Speed := 2;
        Inc(DmLives);
        If DmLives Mod 3 = 0 Then SetZoom(0) Else SetZoom(1);
        If DmLives Mod 2 = 0 Then RotateView(1);
        If DmWaitM = 0 Then DmMsg := 'Le zoo vit : visiteurs et recettes, temps acc'#130'l'#130'r'#130;
        DmI := 0;
        DmSub := 1; DmDue := Now + 300;
      End
      Else If DmSub = 1 Then
      Begin
        Inc(DmI);
        If DmI > 4 Then
        Begin
          Speed := 1;
          DmPh := DP_CHOOSE; DmSub := 0; DmDue := Now + 300;
          Exit;
        End;
        { la camera se promene : un visiteur, un animal, l'entree }
        A := -1;
        If (NVi > 0) And (Rnd(2) = 0) Then
        Begin
          A := Rnd(NVi);
          If ViSt[A] = VS_HIDE Then A := -1
          Else
          Begin
            DmTx := ViX[A]; DmTz := ViZ[A];
          End;
        End;
        If (A < 0) And (NAn > 0) Then
        Begin
          A := Rnd(NAn);
          DmTx := AnX[A]; DmTz := AnZ[A];
        End;
        If A < 0 Then DmLook(EntX, EntZ - 8);
        If DmI = 3 Then
        Begin
          DmSub := 2; DmDue := Now + 1800;
        End
        Else DmDue := Now + 2300;
      End
      Else If DmSub = 2 Then
      Begin
        { fiche d'un visiteur (ou d'un animal) }
        A := -1;
        If (NVi > 0) And ((DmCards And 1) = 0) Then
        Begin
          A := Rnd(NVi);
          If ViSt[A] = VS_HIDE Then A := -1
          Else
          Begin
            DmTx := ViX[A]; DmTz := ViZ[A];
            SelKind := 2; SelIdx := A;
            OpenDlg(DK_VISITOR);
            DlgSel := A;
            DmMsg := 'Fiche d''un visiteur';
          End;
        End;
        If (A < 0) And (NAn > 0) Then
        Begin
          A := Rnd(NAn);
          DmTx := AnX[A]; DmTz := AnZ[A];
          SelKind := 1; SelIdx := A;
          OpenDlg(DK_ANIMAL);
          DlgSel := A;
          DmMsg := 'Fiche de l''animal : ' + SpName[AnSp[A]];
        End;
        Inc(DmCards);
        DmSub := 3; DmDue := Now + 3500;
      End
      Else
      Begin
        If DlgK <> DK_NONE Then CloseDlg;
        SelKind := 0;
        If DmWaitM = 0 Then DmMsg := 'Le zoo vit : visiteurs et recettes, temps acc'#130'l'#130'r'#130
        Else DmMsg := 'On attend les recettes des visiteurs...';
        DmSub := 1; DmDue := Now + 300;
      End;
    DP_FINAL :
      If DmSub = 0 Then
      Begin
        DmTool(CT_INFO, 0);
        HovOk := 0;
        News('D'#130'monstration : le zoo est complet ! Une nouvelle d'#130'monstration va commencer.');
        PlaySnd(SN_AWARD);
        DmMsg := 'Le zoo est complet : vue d''ensemble';
        SetZoom(0);
        DmLook(56, 86);
        Speed := 2;
        DmI := 0;
        DmSub := 1; DmDue := Now + 4000;
      End
      Else If DmI < 4 Then
      Begin
        RotateView(1);
        Inc(DmI);
        DmDue := Now + 4000;
      End
      Else
      Begin
        Inc(DmLoop);
        DemoReset;
      End;
  End;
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
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer...' + #9 + 'F2');
  MItem(MIS_TEXT, 0, CM_LOAD, '~Charger...' + #9 + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_PAUSE, 'P~ause' + #9 + 'Espace');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D'#130'monstration');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Construire');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_B0 + CT_TER, '~Terrain');
  MItem(MIS_TEXT, 0, CM_B0 + CT_RELIEF, '~Relief');
  MItem(MIS_TEXT, 0, CM_B0 + CT_FENCE, '~Cl'#147'tures');
  MItem(MIS_TEXT, 0, CM_B0 + CT_PATH, '~All'#130'es');
  MItem(MIS_TEXT, 0, CM_B0 + CT_PLANT, '~Plantes et rochers');
  MItem(MIS_TEXT, 0, CM_B0 + CT_SHELT, 'A~bris et jouets');
  MItem(MIS_TEXT, 0, CM_B0 + CT_FAC, '~Installations pour visiteurs');
  MItem(MIS_TEXT, 0, CM_B0 + CT_MARINE, 'Bassins et attractions ~marines');
  MSep;
  MItem(MIS_TEXT, 0, CM_B0 + CT_DEMOL, '~D'#130'molir' + #9 + 'Suppr');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1003, '~Animaux');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_A_BUY, '~Acheter...' + #9 + 'A');
  MItem(MIS_TEXT, 0, CM_A_LIST, '~Liste des animaux...');
  MItem(MIS_TEXT, 0, CM_A_RES, '~Recherche...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1004, 'P~ersonnel');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_S_HIRE, '~Embaucher...');
  MItem(MIS_TEXT, 0, CM_S_LIST, '~Liste du personnel...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1005, '~Zoo');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_Z_PRICE, '~Prix d''entr'#130'e...');
  MItem(MIS_TEXT, 0, CM_Z_FIN, '~Bilan financier...' + #9 + 'F');
  MItem(MIS_TEXT, 0, CM_Z_RATING, '~Note du zoo...');
  MItem(MIS_TEXT, 0, CM_Z_GOALS, '~Objectifs...');
  MItem(MIS_TEXT, 0, CM_Z_STATS, '~Statistiques des visiteurs...');
  MSep;
  MItem(MIS_TEXT, 0, CM_Z_VISIT, 'Mode ~visiteur' + #9 + 'V');
  MItem(MIS_TEXT, 0, CM_Z_KEEPER, 'Mode ~gardien' + #9 + 'G');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1006, 'A~ffichage');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_V_ROTL, 'Tourner vers la ~gauche' + #9 + ',');
  MItem(MIS_TEXT, 0, CM_V_ROTR, 'Tourner vers la ~droite' + #9 + '.');
  MItem(MIS_TEXT, 0, CM_V_ZIN, '~Rapprocher' + #9 + '+');
  MItem(MIS_TEXT, 0, CM_V_ZOUT, '~'#144'loigner' + #9 + '-');
  MSep;
  MItem(MIS_TEXT, 0, CM_V_MAP, '~Mini-carte');
  MItem(MIS_TEXT, 0, CM_V_GRID, 'G~rille');
  MItem(MIS_TEXT, 0, CM_V_HFENCE, 'Masquer les ~cl'#147'tures');
  MItem(MIS_TEXT, 0, CM_V_HOBJ, 'Masquer les ~objets');
  MSep;
  MItem(MIS_TEXT, 0, CM_V_TUNNEL, 'Vue du ~tunnel sous-marin');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1007, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_O_SOUND, '~Sons');
  MItem(MIS_TEXT, 0, CM_O_MUSIC, '~Musique');
  MSep;
  MItem(MIS_TEXT, 0, CM_O_SPD0, 'Vitesse : ~pause' + #9 + '1');
  MItem(MIS_TEXT, 0, CM_O_SPD1, 'Vitesse : ~normale' + #9 + '2');
  MItem(MIS_TEXT, 0, CM_O_SPD2, 'Vitesse : ~rapide' + #9 + '3');
  MSep;
  MItem(MIS_TEXT, 0, CM_O_EDGE, 'D'#130'filement par les ~bords');
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_O_PAD, 'Utiliser la ~manette');
  MItem(MIS_TEXT, Dis, CM_O_PADVIB, '~Vibrations de la manette');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1008, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_H_RULES, '~R'#138'gles' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_H_KEYS, '~Touches');
  MItem(MIS_TEXT, 0, CM_H_ENCY, '~Encyclop'#130'die des animaux...');
  MSep;
  MItem(MIS_TEXT, 0, CM_H_ABOUT, #133' ~propos de Mon Zoo');
  MenuClose;
  MenuClose;
End;

Procedure Command(C : LongInt);
Var K, I : LongInt;
Begin
  { une commande du menu (sauf Sons et Musique) arrete la demonstration :
    elle s'applique a la partie du joueur, retablie }
  If (DemoOn <> 0) And (C <> CM_O_SOUND) And (C <> CM_O_MUSIC) Then
  Begin
    StopDemo;
    If C = CM_DEMO Then
    Begin
      SetMarks;
      Exit;
    End;
  End;
  If (C <> CM_QUIT) And (DlgK <> DK_NONE) Then
    If (C <> CM_O_SOUND) And (C <> CM_O_MUSIC) Then CloseDlg;
  Case C Of
    CM_NEW : OpenDlg(DK_NEW);
    CM_SAVE : OpenDlg(DK_SAVE);
    CM_LOAD : OpenDlg(DK_LOAD);
    CM_PAUSE : If Speed = 0 Then Speed := 1 Else Speed := 0;
    CM_DEMO : StartDemo;
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_B0..CM_B0 + NCAT - 1 :
      Begin
        SetTool(C - CM_B0);
        HelpS := CatHelp[C - CM_B0];
      End;
    CM_A_BUY : OpenDlg(DK_CATALOG);
    CM_A_LIST : OpenDlg(DK_ANLIST);
    CM_A_RES : OpenDlg(DK_RESEARCH);
    CM_S_HIRE : OpenDlg(DK_HIRE);
    CM_S_LIST : OpenDlg(DK_STAFF);
    CM_Z_PRICE : OpenDlg(DK_PRICE);
    CM_Z_FIN : OpenDlg(DK_FIN);
    CM_Z_RATING : OpenDlg(DK_RATING);
    CM_Z_GOALS : OpenDlg(DK_GOALS);
    CM_Z_STATS : OpenDlg(DK_STATS);
    CM_Z_VISIT : ViewMode(0);
    CM_Z_KEEPER : ViewMode(1);
    CM_V_ROTL : RotateView(-1);
    CM_V_ROTR : RotateView(1);
    CM_V_ZIN : SetZoom(Zoom + 1);
    CM_V_ZOUT : SetZoom(Zoom - 1);
    CM_V_MAP : ShowMap := 1 - ShowMap;
    CM_V_GRID : Begin ShowGrid := 1 - ShowGrid; NeedBg := 1; End;
    CM_V_HFENCE : HideFence := 1 - HideFence;
    CM_V_HOBJ : HideObj := 1 - HideObj;
    CM_V_TUNNEL :
      Begin
        K := -1;
        For I := 0 To MN - 1 Do
          If (K < 0) And (ObjT[I] = O_TUNNEL + 1) Then K := I;
        If K < 0 Then
        Begin
          HelpS := 'Pas de tunnel : construisez-en un sur un bassin (Bassins et marins).';
          PlaySnd(SN_ERR);
        End
        Else
        Begin
          TunEn := Encl[K];
          OpenDlg(DK_TUNNEL);
        End;
      End;
    CM_O_SOUND : SoundOn := 1 - SoundOn;
    CM_O_MUSIC : Begin MusicOn := 1 - MusicOn; MusicT := 0; End;
    CM_O_SPD0 : Speed := 0;
    CM_O_SPD1 : Speed := 1;
    CM_O_SPD2 : Speed := 2;
    CM_O_EDGE : EdgeOn := 1 - EdgeOn;
    CM_O_PAD : PadUse := 1 - PadUse;
    CM_O_PADVIB : PadVib := 1 - PadVib;
    CM_H_RULES : ShowRules;
    CM_H_KEYS : ShowKeys;
    CM_H_ENCY : OpenDlg(DK_ENCY);
    CM_H_ABOUT : ShowAbout;
  End;
  SetMarks;
  NeedPanel := 1;
End;

{ ---- clavier ---- }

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
    $4B : R := 0;
    $4D : R := 1;
    $48 : R := 2;
    $50 : R := 3;
  End;
  { ZQSD en mode visiteur }
  If (R < 0) And (ViewOn >= 0) Then
  Begin
    Case Sc Of
      $1E, $10 : R := 0;
      $20 : R := 1;
      $11, $2C : R := 2;
      $1F : R := 3;
    End;
  End;
  DirKey := R;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, Sc, D : LongInt; S : String;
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
  { toute touche arrete la demonstration ; Ctrl et Alt vont ensuite a PM }
  If DemoOn <> 0 Then
  Begin
    StopDemo;
    If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then KeyChar := False;
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If AutoAll <> 0 Then AutoAll := 0;
  If DlgK <> DK_NONE Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ESC) Or (Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then CloseDlg
    Else If ((Fl And KC_CHAR) <> 0) And ((Ch = 27) Or (Ch = 13)) Then CloseDlg
    Else If (DlgK = DK_CATALOG) Or (DlgK = DK_ENCY) Then
    Begin
      If D = 2 Then DlgSel := (DlgSel + NSP - 1) Mod NSP;
      If D = 3 Then DlgSel := (DlgSel + 1) Mod NSP;
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin ShowRules; Exit; End;
      VK_F2 : Begin Command(CM_SAVE); Exit; End;
      VK_F3 : Begin Command(CM_LOAD); Exit; End;
      VK_DELETE : Begin Command(CM_B0 + CT_DEMOL); Exit; End;
      VK_ESC : Begin SetTool(CT_INFO); DragOn := 0; HelpS := ''; Exit; End;
      VK_PAGEUP : Begin RotateView(-1); Exit; End;
      VK_PAGEDOWN : Begin RotateView(1); Exit; End;
      VK_SPACE :
        Begin
          If ViewOn >= 0 Then
          Begin
            S := PlayerAction;
            If S <> '' Then HelpS := S;
          End
          Else Command(CM_PAUSE);
          Exit;
        End;
    End;
  End;
  If D >= 0 Then
  Begin
    If ViewOn >= 0 Then KeyT[D] := 8 Else KeyT[D] := 6;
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
        If ViewOn >= 0 Then
        Begin
          S := PlayerAction;
          If S <> '' Then HelpS := S;
        End
        Else Command(CM_PAUSE);
      '1' : Command(CM_O_SPD0);
      '2' : Command(CM_O_SPD1);
      '3' : Command(CM_O_SPD2);
      'V' : Command(CM_Z_VISIT);
      'G' : Command(CM_Z_KEEPER);
      'A' : If ViewOn < 0 Then Command(CM_A_BUY);
      'F' : Command(CM_Z_FIN);
      'R' :
        Begin
          GhostRot := (GhostRot + 1) And 3;
          PlaySnd(SN_CLICK);
        End;
      'Q' : If ViewOn < 0 Then RotateView(-1);
      'E' : If ViewOn < 0 Then RotateView(1);
      'I' :
        If ViewOn >= 0 Then
        Begin
          D := NearestAnimal(PlX, PlZ, 6 * FP Div 16);
          If D >= 0 Then
          Begin
            DlgSel := D;
            OpenDlg(DK_ANIMAL);
            DlgSel := D;
          End;
        End;
      '+', '=' : SetZoom(Zoom + 1);
      '-', '_' : SetZoom(Zoom - 1);
      ',', '<' : RotateView(-1);
      '.', '>' : RotateView(1);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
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
  For R := 0 To 3 Do GpSt[R] := 0;
  R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    PadPrev := GpSt[1];
    If Cn <> 0 Then HelpS := 'Manette branch'#130'e.' Else HelpS := 'Manette d'#130'branch'#130'e.';
    Exit;
  End;
  If Cn = 0 Then Exit;
  B := GpSt[1];
  Nw := B And Not PadPrev;
  PadPrev := B;
  { un bouton de la manette arrete la demonstration }
  If DemoOn <> 0 Then
  Begin
    If Nw <> 0 Then StopDemo;
    Exit;
  End;
  If DlgK <> DK_NONE Then
  Begin
    If (Nw And (GB_A Or GB_B)) <> 0 Then CloseDlg;
    Exit;
  End;
  If (Nw And (GB_B Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
  If (Nw And GB_LB) <> 0 Then RotateView(-1);
  If (Nw And GB_RB) <> 0 Then RotateView(1);
  If (Nw And GB_X) <> 0 Then SetZoom(Zoom + 1);
  If (Nw And GB_Y) <> 0 Then SetZoom(Zoom - 1);
  If (Nw And GB_VIEW) <> 0 Then Command(CM_Z_VISIT);
  If (Nw And GB_A) <> 0 Then
    If ViewOn >= 0 Then HelpS := PlayerAction Else Command(CM_Z_FIN);
  X := GpSt[2]; Y := GpSt[3];
  If ((B And GB_LEFT) <> 0) Or (X < -GP_DZ) Then KeyT[0] := 3;
  If ((B And GB_RIGHT) <> 0) Or (X > GP_DZ) Then KeyT[1] := 3;
  If ((B And GB_UP) <> 0) Or (Y > GP_DZ) Then KeyT[2] := 3;
  If ((B And GB_DOWN) <> 0) Or (Y < -GP_DZ) Then KeyT[3] := 3;
End;

{ ---- dessin complet et minuterie ---- }

Procedure RenderAll;
Begin
  If FollowA >= NAn Then FollowA := -1;
  If FollowA >= 0 Then
  Begin
    CamX := AnX[FollowA]; CamZ := AnZ[FollowA];
    NeedBg := 1;
  End;
  CamFix;
  RenderView;
  DrawOverlay;
  DrawPalette;
  DrawStatus;
  If DlgK <> DK_NONE Then DrawDialog;
  Inc(Frames);
End;

{ copie de toute l'image dans la fenetre ; Prv garde ce qui est affiche }
Procedure Blit(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := 0; P[2] := CW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := CW; P[7] := CH;
  Dummy := GpiDrawBits(H, LongInt(Fb), LongInt(@BmiV), 4, LongInt(@P), $CC, 0);
  If PrvL <> Nil Then Move(FbL^[0], PrvL^[0], FbW * CH);
  PrvOk := 1;
End;

{ copie des seules parties qui ont change depuis l'image precedente :
  GpiDrawBits convertit chaque point, c'est le plus long d'une image.
  L'image est coupee en bandes de 16 lignes ; dans chaque bande, on ne
  copie que les colonnes comprises entre le premier et le dernier mot
  de 32 bits qui differe. }
Procedure BlitDiff(H : LongInt);
Var P : Array[0..7] Of LongInt;
  W4, Y0, Y1, R, O, Xa, Xb, Bx1, Bx2 : LongInt;
Begin
  If (PrvL = Nil) Or (PrvOk = 0) Then
  Begin
    Blit(H);
    Exit;
  End;
  W4 := FbW Div 4;
  Y0 := 0;
  While Y0 < CH Do
  Begin
    Y1 := MinI(CH, Y0 + 16);
    Bx1 := W4; Bx2 := -1;
    For R := Y0 To Y1 - 1 Do
    Begin
      O := R * W4;
      Xa := 0;
      While (Xa < W4) And (FbL^[O + Xa] = PrvL^[O + Xa]) Do Inc(Xa);
      If Xa < W4 Then
      Begin
        Xb := W4 - 1;
        While FbL^[O + Xb] = PrvL^[O + Xb] Do Dec(Xb);
        If Xa < Bx1 Then Bx1 := Xa;
        If Xb > Bx2 Then Bx2 := Xb;
        Move(FbL^[O + Xa], PrvL^[O + Xa], (Xb - Xa + 1) * 4);
      End;
    End;
    If Bx2 >= 0 Then
    Begin
      P[0] := Bx1 * 4; P[1] := Y0; P[2] := MinI(CW, Bx2 * 4 + 4); P[3] := Y1;
      P[4] := P[0]; P[5] := Y0; P[6] := P[2]; P[7] := Y1;
      If P[2] > P[0] Then Dummy := GpiDrawBits(H, LongInt(Fb), LongInt(@BmiV), 4, LongInt(@P), $CC, 0);
    End;
    Y0 := Y1;
  End;
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  RenderAll;
  Blit(Hps);
  Dummy := WinEndPaint(Hps);
  { WinBeginPaint peut limiter le dessin a une partie : tout recopier au
    prochain tic }
  PrvOk := 0;
End;

Procedure TimerTick;
Var K, Now, Steps, N, Cap, Sp, Mx : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Or (Fb = Nil) Then Exit;
  Inc(Tick);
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
    For K := 0 To 3 Do KeyT[K] := 0;
    { on continue a rendre les images en attente }
    If (RqN > 0) And (MenuUp = 0) Then PumpCache(20);
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := NowMs;
  End;
  PadPoll;
  Now := NowMs;
  If (Now - FpsT >= 2000) Or (Now < FpsT) Then
  Begin
    If (FpsT > 0) And (Now > FpsT) Then FpsV := (Frames - FpsN) * 10000 Div (Now - FpsT);
    FpsN := Frames; FpsT := Now;
  End;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := STEPMS;
  AccMs := AccMs + K;
  Steps := AccMs Div STEPMS;
  AccMs := AccMs Mod STEPMS;
  Mx := 4;
  If Speed = 2 Then
  Begin
    Steps := Steps * 4; Mx := 12;
  End;
  If Steps > Mx Then Steps := Mx;
  If (Speed = 0) Or (DlgK <> DK_NONE) Then Steps := 0;
  If DlgK = DK_TUNNEL Then Inc(DlgT);
  For N := 1 To Steps Do
  Begin
    PlayerStep;
    GameStep;
    If AutoAll <> 0 Then AutoStep;
  End;
  If (Steps = 0) And (ViewOn >= 0) And (DlgK = DK_NONE) Then PlayerStep;
  { defilement : fleches, bords de la vue }
  If (ViewOn < 0) And (DlgK = DK_NONE) And (DemoOn = 0) Then
  Begin
    Sp := 12 + TW Div 4;
    If KeyT[0] > 0 Then ScrollBy(-Sp, 0);
    If KeyT[1] > 0 Then ScrollBy(Sp, 0);
    If KeyT[2] > 0 Then ScrollBy(0, -Sp Div 2);
    If KeyT[3] > 0 Then ScrollBy(0, Sp Div 2);
    For N := 0 To 3 Do
      If KeyT[N] > 0 Then Dec(KeyT[N]);
    If (EdgeOn <> 0) And (MsIn <> 0) And (RDrag = 0) And (DragOn = 0) And (Now - MsT < 4000) Then
    Begin
      If MsX < 6 Then ScrollBy(-Sp, 0);
      If (MsX >= VW - 6) And (MsX < VW) Then ScrollBy(Sp, 0);
      If MsY < 6 Then ScrollBy(0, -Sp Div 2);
      If (MsY >= VH - 6) And (MsY < VH) Then ScrollBy(0, Sp Div 2);
    End;
  End;
  { musique facultative : une petite ritournelle de temps en temps }
  If (MusicOn <> 0) And (Steps > 0) Then
  Begin
    Inc(MusicT);
    If MusicT > 600 Then
    Begin
      MusicT := 0;
      PlaySnd(SN_START);
    End;
  End;
  { images en attente : un peu de temps a chaque tic }
  If RqN > 0 Then
  Begin
    If Steps = 0 Then PumpCache(60) Else PumpCache(35);
  End;
  { mode Demonstration : une etape quand elle est due }
  If DemoOn <> 0 Then DemoTick;
  RenderAll;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDiff(Hps);
  Dummy := WinReleasePS(Hps);
  If (Tick And 15) = 0 Then SetMarks;
End;

Procedure CloseGame;
Begin
  If (GmId >= 0) And (Reported = 0) And (FnGmEnd <> 0) Then
  Begin
    Dummy := DllCall(FnGmEnd, GmId, ZooValue, 2, GameSteps Div 20);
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
        Resize(Rc[2] - Rc[0], Rc[3] - Rc[1]);
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_MOUSEMOVE :
      Begin
        MouseMove(Mp1);
        MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        MouseDown(Mp1);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        MouseMove(Mp1);
        If LDown <> 0 Then ViewUp;
        LDown := 0;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If DemoOn <> 0 Then StopDemo
        Else If DlgK <> DK_NONE Then CloseDlg
        Else
        Begin
          DragOn := 0;
          RDrag := 1; RMoved := 0; RDX := S16(Lo16(Mp1)); RDY := CH - 1 - S16(Hi16(Mp1));
          Dummy := WinSetCapture(HWND_DESKTOP, H);
        End;
        MainProc := 1;
      End;
    WM_BUTTON2UP :
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If (RDrag <> 0) And (RMoved = 0) Then
        Begin
          If Tool <> CT_INFO Then
          Begin
            SetTool(CT_INFO);
            HelpS := '';
          End
          Else SelKind := 0;
        End;
        RDrag := 0;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        { la partie du joueur d'abord (GAMERS.DLL recoit son score) }
        StopDemo;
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

Function MapSum : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To MN - 1 Do S := S * 31 + Ter[I] * 7 + ObjT[I] * 3 + FenN[I] + FenW[I] * 5;
  For I := 0 To NAn - 1 Do S := S * 17 + AnSp[I] + AnX[I];
  MapSum := S;
End;

Procedure RunTests;
Var K, X, Z, N, M0, E, A, B, S, V, T0, I, J, Px, Pz, Sx, Sy, Bad, Sum0, Sp, O : LongInt; Ok : Boolean;
  Msg : String; PvTmp : Pointer;
Begin
  TOk := 0; TBad := 0;
  Log('ZOO /TEST : essais de Mon Zoo');
  T0 := NowMs;
  InitRender;
  Verdict((GZ <> Nil) And (PoolP <> Nil), 'atelier de rendu et reserve d''images (' + IStr(PoolSz Div 1024) + ' Ko)');
  PvTmp := MemGet(MaxVW * MaxVH); Fb := PvTmp; FbL := PvTmp;
  Bg := MemGet(MaxVW * MaxVH);
  Verdict((Fb <> Nil) And (Bg <> Nil), 'images de la fenetre 1280 x 1024');
  Resize(CWant, CHWant);
  SetZoom(1);
  CacheReset;

  { 1. carte vierge }
  NewGame(0, 0);
  Verdict((ObjT[TI(EntX, EntZ)] = O_ENTRY + 1) And (Ter[TI(EntX, EntZ - 3)] = T_PATH), 'nouvelle partie : entree et allee');

  { 2. terrain }
  M0 := Money;
  PaintRect(40, 80, 49, 88, T_SAVAN);
  Verdict((Ter[TI(45, 84)] = T_SAVAN) And (Money = M0 - 90 * TerPrice[T_SAVAN]), 'terrain savane peint et paye');

  { 3. enclos ferme }
  PathLine(38, 90, EntX, 90); PathLine(EntX, 100, EntX, 90);
  FenceRect(40, 80, 49, 88, FT_IRON, 2);
  ScanEnclosures;
  E := Encl[TI(45, 84)];
  Verdict((E > 0) And (EnTiles[E] = 90), 'enclos ferme detecte (' + IStr(EnTiles[E]) + ' cases)');
  Verdict(EnGate[E] >= 0, 'porte de l''enclos trouvee');
  Verdict(EnMinF[E] >= 40, 'solidite de la cloture en fer forge (' + IStr(EnMinF[E]) + ')');

  { 4. enclos ouvert : une arete enlevee }
  Dummy := Ord(SetFence(42, 80, 42, 79, 0));
  ScanEnclosures;
  Verdict(Encl[TI(45, 84)] = 0, 'enclos ouvert : redevient public');
  Dummy := Ord(SetFence(42, 80, 42, 79, FT_IRON));
  ScanEnclosures;
  E := Encl[TI(45, 84)];
  Verdict(E > 0, 'enclos referme');

  { 5. achat d'un animal }
  M0 := Money;
  A := PlaceAnimal(SP_LION, 45, 84);
  Verdict((A >= 0) And (NAn = 1) And (Money = M0 - SpPrice[SP_LION]) And (AnEn[A] = E), 'achat d''un lion place dans l''enclos');
  B := PlaceAnimal(SP_LION, 45, 85);
  Ok := PlaceAnimal(SP_LION, 30, 95) < 0;
  Verdict(Ok, 'refus de placer un animal hors d''un enclos');

  { 6. bonheur selon le biome }
  PutObj(41, 81, O_HUT, 0); PutObj(42, 81, O_ACACIA, 0); PutObj(43, 81, O_LOG, 0);
  ScanEnclosures;
  V := EvalHappy(A);
  PaintRect(40, 80, 49, 88, T_SNOW);
  ScanEnclosures;
  S := EvalHappy(A);
  Verdict(V > S + 15, 'lion plus heureux en savane (' + IStr(V) + ') que dans la neige (' + IStr(S) + ')');
  PaintRect(40, 80, 49, 88, T_SAVAN);
  ScanEnclosures;

  { 7. gardien : nourrir }
  EnFood[E] := 0;
  For K := 0 To NAn - 1 Do AnHun[K] := 10;
  S := HireAt(ST_KEEPER, EntX, EntZ - 2);
  Ok := False;
  For K := 1 To 3000 Do
  Begin
    Steps(1);
    If EnFood[E] > 50 Then
    Begin
      Ok := True;
      Break;
    End;
  End;
  Verdict(Ok, 'le gardien nourrit l''enclos (' + IStr(K) + ' pas)');

  { 8. dechets et nettoyage }
  Litter[TI(EntX, EntZ - 4)] := 5; Litter[TI(45, 90)] := 4;
  S := HireAt(ST_CLEANER, EntX, EntZ - 2);
  Ok := False;
  For K := 1 To 3000 Do
  Begin
    Steps(1);
    If (Litter[TI(EntX, EntZ - 4)] = 0) And (Litter[TI(45, 90)] = 0) Then
    Begin
      Ok := True;
      Break;
    End;
  End;
  Verdict(Ok, 'l''employe d''entretien ramasse les dechets (' + IStr(K) + ' pas)');

  { 9. visiteurs : entree payante, allees }
  M0 := FinCur[IN_ENTRY];
  For K := 1 To 1500 Do Steps(1);
  Verdict(TotVisitors > 0, 'des visiteurs arrivent (' + IStr(TotVisitors) + ')');
  Verdict(FinCur[IN_ENTRY] + FinLast[IN_ENTRY] > M0, 'les billets d''entree rapportent');
  Bad := 0;
  For V := 0 To NVi - 1 Do
  Begin
    I := TI(ViX[V] Div FP, ViZ[V] Div FP);
    If (Ter[I] <> T_PATH) And (ObjT[I] <> O_ENTRY + 1) And (ObjT[I] <> O_TUNNEL + 1) Then Inc(Bad);
  End;
  Verdict((NVi > 0) And (Bad = 0), 'les visiteurs restent sur les allees (' + IStr(NVi) + ' visiteurs, ' + IStr(Bad) + ' hors allee)');
  N := 0;
  For V := 0 To NVi - 1 Do
    If ViSeen[V] > 0 Then Inc(N);
  Verdict(N > 0, 'des visiteurs regardent le lion (' + IStr(N) + ')');

  { 10. kiosque }
  ObjT[TI(EntX + 1, 95)] := 0;
  Ok := PlaceObj(EntX + 1, 95, O_DRINKS, 2);
  M0 := FinCur[IN_SHOP] + FinLast[IN_SHOP];
  For V := 0 To NVi - 1 Do ViThi[V] := 95;
  For K := 1 To 1200 Do Steps(1);
  Verdict(Ok And (FinCur[IN_SHOP] + FinLast[IN_SHOP] > M0), 'le kiosque de boissons vend (' + IStr(FinCur[IN_SHOP] + FinLast[IN_SHOP] - M0) + ' $)');

  { 11. salaires et bilan mensuel }
  For K := 0 To NFIN - 1 Do FinCur[K] := 0;
  N := 0;
  For K := 0 To NSt - 1 Do N := N + StSalary[StK[K]];
  M0 := Money;
  MonthTick;
  Verdict(FinLast[EX_SALARY] = N, 'salaires payes en fin de mois (' + IStr(N) + ' $)');
  Verdict((FinCur[EX_SALARY] = 0) And (FinLast[EX_FOOD] > 0) And (Money < M0), 'bilan mensuel : mois passe et nourriture');

  { 12. evasion par une cloture trop faible }
  PaintRect(60, 80, 69, 88, T_SNOW);
  FenceRect(60, 80, 69, 88, FT_WOOD, 2);
  PathLine(EntX, 90, 72, 90);
  ScanEnclosures;
  A := PlaceAnimal(SP_TIGER, 64, 84);
  If A < 0 Then
  Begin
    ResLevel := 1;
    A := PlaceAnimal(SP_TIGER, 64, 84);
  End;
  Ok := False;
  N := TotEscapes;
  For K := 1 To 200 Do
  Begin
    DayTick;
    If TotEscapes > N Then
    Begin
      Ok := True;
      Break;
    End;
  End;
  Verdict(Ok, 'un tigre s''echappe d''un enclos en bois (' + IStr(K) + ' jours)');
  Ok := False;
  For K := 1 To 4000 Do
  Begin
    Steps(1);
    Ok := True;
    For J := 0 To NAn - 1 Do
      If AnFree[J] <> 0 Then Ok := False;
    If Ok Then Break;
  End;
  Verdict(Ok, 'le gardien rattrape l''animal echappe (' + IStr(K) + ' pas)');

  { 13. naissance }
  PaintRect(20, 60, 29, 69, T_SAVAN);
  FenceRect(20, 60, 29, 69, FT_WOOD, 1);
  PathLine(31, 64, 31, 90);
  ScanEnclosures;
  A := PlaceAnimal(SP_ZEBRA, 24, 64); B := PlaceAnimal(SP_ZEBRA, 25, 65);
  If (A >= 0) And (B >= 0) Then
  Begin
    AnSex[A] := 0; AnSex[B] := 1; AnAge[A] := 100; AnAge[B] := 100;
  End;
  E := Encl[TI(24, 64)];
  N := TotBirths;
  For K := 1 To 400 Do
  Begin
    For J := 0 To NAn - 1 Do
      If AnEn[J] = E Then
      Begin
        AnHap[J] := 95; AnHea[J] := 100; AnHun[J] := 100;
      End;
    DayTick;
    If TotBirths > N Then Break;
  End;
  Verdict(TotBirths > N, 'naissance d''un zebre (' + IStr(K) + ' jours)');

  { 14. tunnel sous-marin }
  FreeMode := 1;
  BuildFor(SP_DOLPHIN, 8, False);
  ScanEnclosures;
  K := -1;
  For I := 0 To MN - 1 Do
    If (K < 0) And (ObjT[I] = O_TUNNEL + 1) Then K := I;
  Verdict(K >= 0, 'tunnel sous-marin construit avec le bassin des dauphins');
  If K >= 0 Then
  Begin
    X := K Mod MW; Z := K Div MW;
    Ok := VisStep(X, Z + 1, X, Z) Or VisStep(X, Z - 1, X, Z);
    Verdict(Ok And IsWater(Ter[K]), 'les visiteurs passent sous l''eau par le tunnel');
    A := -1;
    For J := 0 To NAn - 1 Do
      If AnSp[J] = SP_DOLPHIN Then A := J;
    Verdict((A >= 0) And AnOk(A, X, Z), 'les dauphins nagent au-dessus du tunnel');
  End;

  { 15. baignade avec les dauphins }
  V := AddVisitor;
  If V >= 0 Then
  Begin
    ViMon[V] := 100;
    M0 := FinCur[IN_SWIM];
    ViUse(V, O_DSWIM);
    Verdict((FinCur[IN_SWIM] = M0 + 25) And (ViSt[V] = VS_SWIM), 'baignade avec les dauphins payee (25 $)');
  End;
  FreeMode := 0;

  { 16. mode visiteur : nourrir et nettoyer }
  A := 0;
  For J := 0 To NAn - 1 Do
    If AnSp[J] = SP_ZEBRA Then A := J;
  E := AnEn[A];
  EnFood[E] := 0;
  ViewOn := 1;
  PlX := AnX[A]; PlZ := AnZ[A];
  Msg := PlayerAction;
  Verdict(EnFood[E] = 100, 'mode gardien : nourrir l''enclos (' + Msg + ')');
  PlX := EntX * FP + FP Div 2; PlZ := (EntZ - 4) * FP + FP Div 2;
  Litter[TI(EntX, EntZ - 4)] := 3;
  Msg := PlayerAction;
  Verdict(Litter[TI(EntX, EntZ - 4)] = 0, 'mode gardien : ramasser les dechets');
  ViewOn := 0;
  X := PlX; KeyT[2] := 5;
  For K := 1 To 5 Do PlayerStep;
  Verdict(PlX <> X, 'mode visiteur : le visiteur marche sur l''allee');
  ViewOn := -1;

  { 17. projection ecran <-> case, quatre orientations }
  Bad := 0;
  For Rot := 0 To 3 Do
  Begin
    CamX := 64 * FP; CamZ := 90 * FP;
    CamFix;
    For K := 0 To 40 Do
    Begin
      X := 52 + Hash(K, Rot, 1) Mod 24; Z := 80 + Hash(K, Rot, 2) Mod 20;
      Px := X * FP + FP Div 2; Pz := Z * FP + FP Div 2;
      W2S(Px, Pz, GroundAt(Px, Pz), Sx, Sy);
      If Not S2Tile(Sx, Sy, I, J) Or (I <> X) Or (J <> Z) Then Inc(Bad);
    End;
  End;
  Rot := 0;
  Verdict(Bad = 0, 'ecran <-> case dans les 4 orientations (' + IStr(Bad) + ' erreurs sur 164)');

  { 18. redimensionnement de l'image }
  Resize(800, 600);
  Ok := (VW = 800 - PalW) And (VH = 600 - StatH) And (FbW = 800);
  Resize(2000, 1500);
  Ok := Ok And (CW = MaxVW) And (CH = MaxVH);
  Resize(CWant, CHWant);
  Verdict(Ok And (FbW Mod 4 = 0), 'image qui suit la taille de la fenetre (limite 1280 x 1024)');

  { 19. rendu d'une image complete }
  N := NowMs;
  RenderAll;
  N := NowMs - N;
  K := 0;
  For I := 0 To FbW * CH - 1 Do
    If Fb^[I] <> Fb^[0] Then Inc(K);
  Verdict(K > 1000, 'rendu de la vue, palette et barre d''etat (' + IStr(N) + ' ms)');

  { 20. enregistrement et chargement }
  Sum0 := MapSum; M0 := Money; N := NAn;
  Ok := SlotIO(2, True);
  Money := 1; Ter[TI(70, 70)] := T_ROCK; NAn := 0;
  Ok := Ok And SlotIO(2, False);
  Verdict(Ok And (MapSum = Sum0) And (Money = M0) And (NAn = N), 'enregistrement et chargement (ZOO.SAV, emplacement 3)');

  { 21. demolition remboursee }
  ObjT[TI(EntX - 1, 94)] := 0;
  Ok := PlaceObj(EntX - 1, 94, O_BENCH, 0);
  M0 := Money;
  Ok := Ok And DemolishAt(EntX - 1, 94, -1);
  Verdict(Ok And (Money = M0 + ObjPrice[O_BENCH] * 6 Div 10), 'demolition : remboursement partiel');

  { 22. recherche }
  N := ResLevel; ResBudget := 10; ResPts := TierCost[MinI(NTIER - 1, ResLevel + 1)] - 5;
  DayTick;
  Verdict(ResLevel > N, 'la recherche debloque un niveau (' + TierName[ResLevel] + ')');

  { 23. note et trophees }
  ComputeRating;
  Verdict((Rating >= 0) And (Rating <= 100) And ((Awards And 1) <> 0), 'note du zoo (' + IStr(Rating) + ') et premier trophee');

  { 24. chemin du personnel : porte obligatoire }
  E := Encl[TI(45, 84)];
  PgEn := E;
  Ok := FindPath(EntX, EntZ - 2, PM_STAFF, PG_ENCL, 9000);
  FenceRect(40, 80, 49, 88, FT_IRON, -1);
  ScanEnclosures;
  PgEn := Encl[TI(45, 84)];
  Verdict(Ok And Not FindPath(EntX, EntZ - 2, PM_STAFF, PG_ENCL, 9000), 'le personnel entre par la porte (et pas sans porte)');

  { 25. une image de chaque espece, des personnages, des objets }
  N := NowMs; Bad := 0;
  For Sp := 0 To NSP - 1 Do
  Begin
    If SpKind[Sp] = 1 Then S := CrSprite(Sp, 0, 0, 1, True) Else S := CrSprite(Sp, 0, F_IDLE, 1, True);
    If (S < 0) Or (SprW(S) < 4) Or (SprH(S) < 4) Then
    Begin
      Inc(Bad);
      Log('    espece sans image : ' + SpName[Sp]);
    End;
  End;
  Verdict(Bad = 0, 'une image rendue pour chacune des 42 especes (' + IStr(NowMs - N) + ' ms)');
  N := NowMs; Bad := 0;
  For K := CR_PEOPLE To CR_CART Do
    If CrSprite(K, 0, 4, 1, True) < 0 Then Inc(Bad);
  For O := 0 To NOBJ - 1 Do
    If ObSprite(O, 0, 0, True) < 0 Then Inc(Bad);
  For K := 1 To NFT - 1 Do
    If (FeSprite(K, 0, 0, True) < 0) Or (FeSprite(K, 1, 0, True) < 0) Then Inc(Bad);
  Verdict(Bad = 0, 'personnages, 46 objets et clotures rendus (' + IStr(NowMs - N) + ' ms)');
  N := NowMs;
  S := CrSprite(SP_ELEPH, 1, 0, 1, True);
  Verdict(S >= 0, 'image en gros plan d''un elephant (' + IStr(NowMs - N) + ' ms, ' + IStr(SprW(S)) + ' x ' + IStr(SprH(S)) + ')');

  { 26. partie automatique sur la vallee perdue }
  NewGame(3, 1);
  AutoAll := 1;
  For K := 1 To 2500 Do Steps(1);
  AutoAll := 0;
  Verdict((HasSpecies(SP_PARA, SP_TREX) >= 2) And (NVi > 0), '/AUTO : la vallee perdue se peuple (' + IStr(CountSpecies) + ' especes, ' + IStr(NVi) + ' visiteurs)');
  N := NowMs;
  For K := 1 To 100 Do GameStep;
  Verdict(True, '100 pas de simulation avec ' + IStr(NAn) + ' animaux et ' + IStr(NVi) + ' visiteurs : ' + IStr(NowMs - N) + ' ms');
  N := NowMs;
  RenderAll;
  Verdict(True, 'une image de la vue : ' + IStr(NowMs - N) + ' ms (' + IStr(RqN) + ' images en attente)');

  { 27. mode Demonstration (demande 312) : la partie du joueur est mise de
    cote, la demonstration construit un zoo a part, une touche, un clic ou
    le menu rend la main et la partie du joueur reprend telle quelle }
  NewGame(1, 0);
  Steps(300);
  Sum0 := MapSum; M0 := Money; N := NAn; V := NVi; E := Day; S := NSt;
  StartDemo;
  Verdict((DemoOn <> 0) And (Scen = 0) And (NAn = 0) And (Money = 100000) And (Speed = 1),
          'Demonstration : partie a part, terrain vierge et 100 000 $');
  B := 0; J := 0;
  For K := 1 To 8000 Do
  Begin
    DmDue := 0;
    DemoTick;
    If DlgK = DK_ANIMAL Then B := B Or 1;
    If DlgK = DK_VISITOR Then B := B Or 2;
    If DragOn <> 0 Then B := B Or 4;
    If (DmPh = DP_OBJ) And (HovOk <> 0) Then B := B Or 8;
    If DmPh = DP_LIVE Then B := B Or 16;
    If (DlgK = DK_NONE) And (Speed > 0) Then
    Begin
      If Speed = 2 Then Steps(4) Else Steps(1);
    End;
    J := K;
    If (AutoSlot >= 4) And ((B And 2) <> 0) Then Break;
  End;
  Verdict((DemoOn <> 0) And (AutoSlot >= 3) And (NAn >= 4) And (Ter[TI(40, 100)] = T_PATH) And (NSt > 0),
          'Demonstration : allees, ' + IStr(AutoSlot) + ' enclos, ' + IStr(CountSpecies) + ' especes, ' + IStr(NAn) +
          ' animaux, ' + IStr(NSt) + ' employes, ' + IStr(NVi) + ' visiteurs en ' + IStr(J) + ' etapes');
  Verdict((B And 29) = 29, 'Demonstration : rectangles tires, objets poses, fiche d''animal, zoo en temps accelere (' +
          IStr(B) + ')');
  { zoo complet : vue d'ensemble, puis une nouvelle demonstration }
  AutoSlot := DEMOSLOTS; DmPh := DP_CHOOSE; DmSub := 0;
  For K := 1 To 20 Do
  Begin
    DmDue := 0;
    DemoTick;
  End;
  Verdict((DemoOn <> 0) And (DmLoop = 1) And (AutoSlot = 0) And (NAn = 0),
          'Demonstration complete (16 enclos) : vue d''ensemble puis nouvelle demonstration');
  Ok := KeyChar(KC_CHAR, Ord('x'));
  Verdict((DemoOn = 0) And Ok And (MapSum = Sum0) And (Money = M0) And (NAn = N) And (NVi = V) And (Day = E) And
          (NSt = S) And (Scen = 1), 'une touche arrete la demonstration : la partie du joueur reprend intacte');
  StartDemo;
  For K := 1 To 300 Do
  Begin
    DmDue := 0;
    DemoTick;
    If (DlgK = DK_NONE) And (Speed > 0) Then Steps(1);
  End;
  A := NAn;
  MouseDown(100 + (200 Shl 16));
  Verdict((DemoOn = 0) And (MapSum = Sum0) And (Money = M0) And (NAn = N), 'un clic arrete la demonstration (' +
          IStr(A) + ' animaux dans la demonstration)');
  Command(CM_DEMO);
  Ok := DemoOn <> 0;
  Command(CM_DEMO);
  Verdict(Ok And (DemoOn = 0) And (MapSum = Sum0) And (Money = M0), 'Partie -> Demonstration : marche, puis arret');
  Command(CM_DEMO);
  Command(CM_Z_FIN);
  Verdict((DemoOn = 0) And (DlgK = DK_FIN) And (MapSum = Sum0), 'une autre commande du menu arrete la demonstration');
  CloseDlg;

  Log('ZOO /TEST : ' + IStr(TOk) + ' reussis, ' + IStr(TBad) + ' echecs, ' + IStr(NowMs - T0) + ' ms');
  If TBad = 0 Then Log('ZOO TEST OK') Else Log('ZOO TEST ECHEC');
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
{ Mesure (/BENCH) : resultats sur COM1                                  }
{ ==================================================================== }
{ Sans fenetre ni attente : une partie de la carte "Petit zoo de
  campagne" se construit seule (/AUTO, graine fixe), puis le programme
  rend toutes les images 3D demandees, redessine plusieurs fois le sol
  (quatre orientations) et fait N images de jeu (un pas de simulation et
  un dessin complet de la fenetre par image, au zoom moyen puis au gros
  zoom). Il ecrit le temps de chaque partie et une empreinte de chaque
  resultat (carte, images, sol), pour comparer deux versions du
  programme : les empreintes doivent etre les memes. }

Var
  BnSum : LongInt;

Function FbSum : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To (FbW * CH) Div 4 - 1 Do S := S * 31 + FbL^[I];
  FbSum := S;
End;

Function BgSum : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To FbW * CH - 1 Do S := S * 31 + Bg^[I];
  BgSum := S;
End;

Function HexL(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  HexL := S;
End;

{ rend toutes les images 3D en attente ; rend le temps pris }
Function BnPump : LongInt;
Var T : LongInt;
Begin
  T := NowMs;
  While RqN > 0 Do PumpCache(100000000);
  BnPump := NowMs - T;
End;

{ une image : un pas de simulation, le dessin de la fenetre }
Procedure BnFrame(Var TSim, TView, TPanel, TSpr : LongInt);
Var T : LongInt;
Begin
  T := NowMs;
  GameStep;
  TSim := TSim + NowMs - T;
  T := NowMs;
  CamFix;
  RenderView;
  TView := TView + NowMs - T;
  T := NowMs;
  DrawOverlay;
  DrawPalette;
  DrawStatus;
  Inc(Frames);
  TPanel := TPanel + NowMs - T;
  BnSum := BnSum * 7 + FbSum;
  TSpr := TSpr + BnPump;
End;

Procedure RunBench(N : LongInt);
Var K, T0, T, TSim, TView, TPanel, TSpr, TAll, NImg : LongInt; PvTmp : Pointer;
Begin
  TAll := NowMs;
  Log('ZOO /BENCH : mesure de Mon Zoo (graine ' + IStr(Seed) + ', ' + IStr(N) + ' images)');
  LoadFont;
  InitRender;
  PvTmp := MemGet(MaxVW * MaxVH); Fb := PvTmp; FbL := PvTmp;
  Bg := MemGet(MaxVW * MaxVH);
  If (Fb = Nil) Or (Bg = Nil) Or (PoolP = Nil) Then
  Begin
    Log('ZOO /BENCH : memoire insuffisante');
    Exit;
  End;
  Resize(CWant, CHWant);
  SetZoom(1);
  CacheReset;
  { 1. simulation : le zoo se construit seul }
  NewGame(1, 0);
  AutoAll := 1;
  ScanEnclosures;
  T := NowMs;
  For K := 1 To 1500 Do
  Begin
    PlayerStep;
    GameStep;
    AutoStep;
  End;
  T := NowMs - T;
  AutoAll := 0;
  Log('BENCH SIM 1500 pas : ' + IStr(T) + ' ms (' + IStr(NAn) + ' animaux, ' + IStr(NVi) + ' visiteurs, ' +
      IStr(NSt) + ' employes) carte ' + HexL(MapSum));
  { 2. images 3D de la vue de depart }
  T := 0; NImg := RqDone;
  For K := 1 To 4 Do
  Begin
    CamFix;
    RenderView;
    T := T + BnPump;
  End;
  Log('BENCH SPRITES : ' + IStr(T) + ' ms (' + IStr(RqDone - NImg) + ' images rendues)');
  { 3. sol : quatre orientations, trois fois }
  T := NowMs; BnSum := 0;
  For K := 0 To 11 Do
  Begin
    Rot := K And 3;
    CamFix;
    RenderBg;
    BnSum := BnSum * 7 + BgSum;
  End;
  T := NowMs - T;
  Rot := 0; NeedBg := 1;
  Log('BENCH SOL 12 dessins : ' + IStr(T) + ' ms empreinte ' + HexL(BnSum));
  { 4. images de jeu, zoom moyen puis gros zoom }
  For K := 0 To 3 Do
  Begin
    Rot := K; NeedBg := 1;
    CamFix;
    RenderView;
    Dummy := BnPump;
  End;
  Rot := 0; NeedBg := 1;
  TSim := 0; TView := 0; TPanel := 0; TSpr := 0; BnSum := 0;
  T0 := NowMs;
  For K := 1 To N Do
  Begin
    If K = N Div 2 + 1 Then SetZoom(2);
    If (K Mod 25) = 0 Then
    Begin
      Rot := (K Div 25) And 3; NeedBg := 1;
    End;
    BnFrame(TSim, TView, TPanel, TSpr);
  End;
  T0 := NowMs - T0;
  Log('BENCH IMAGES ' + IStr(N) + ' : ' + IStr(T0 - TSpr) + ' ms hors images 3D (simulation ' + IStr(TSim) +
      ', vue ' + IStr(TView) + ', palette et barre ' + IStr(TPanel) + ', images 3D ' + IStr(TSpr) + ') empreinte ' + HexL(BnSum));
  SetZoom(1);
  Log('BENCH carte finale ' + HexL(MapSum) + ', ' + IStr(NAn) + ' animaux, ' + IStr(NVi) + ' visiteurs');
  Log('ZOO /BENCH : total ' + IStr(NowMs - TAll) + ' ms');
End;

Var
  Flg, ScW, ScH, FrW, FrH, M, K, E, X, Y, MapArg, FreeArg, BenchN : LongInt;
  DTim : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;
  PvTmp : Pointer;
  SeedArg : Boolean;

BEGIN
  For K := 0 To 15 Do DTim[K] := 0;
  Dummy := DosGetDateTime(LongInt(@DTim));
  Seed := DTim[0] * 3600 + DTim[1] * 60 + DTim[2] + DTim[3] * 7919;
  Client := 0; Frame := 0; Fb := Nil; Bg := Nil; FbL := Nil; PrvL := Nil; PrvOk := 0;
  IdLutOk := 0;
  SoundOn := 1; TestMode := 0; Modal := 0; AutoAll := 0; MenuUp := 0; MenuStale := 0; WasActive := 1;
  DemoOn := 0; DmMsg := ''; SavMem := Nil; DemoBuf := Nil;
  FpsV := 0; FpsN := 0; FpsT := 0;
  CW := CWant; CH := CHWant; FontH := 0; GmId := -1; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0;
  FnGmBest := 0; FnGmPlayer := 0; Reported := 1;
  PadOk := 0; GpMod := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
  Speed := 1; ShowMap := 1; ShowGrid := 0; HideFence := 0; HideObj := 0; EdgeOn := 1; MusicOn := 0;
  Rot := 0; Tool := CT_INFO; HelpS := ''; DlgK := DK_NONE; ViewOn := -1; FollowA := -1; RDrag := 0; LDown := 0;
  MapArg := 0; FreeArg := 0; BenchN := 0; SeedArg := False; BfsGen := 0; NewMap := 0; NewMode := 0; CacheGen := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then
    Begin
      Val(Copy(S, 7, 20), Seed, E);
      SeedArg := True;
    End;
    If (Length(S) > 5) And (Copy(S, 1, 5) = '/MAP:') Then Val(Copy(S, 6, 20), MapArg, E);
    If S = '/LIBRE' Then FreeArg := 1;
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then BenchN := 200;
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/BENCH:') Then
    Begin
      Val(Copy(S, 8, 20), BenchN, E);
      If (E <> 0) Or (BenchN < 2) Then BenchN := 200;
    End;
  End;
  MapArg := Clamp(MapArg, 0, NMAP - 1);
  InitSin;
  InitSqrt;
  InitPal;
  LutReset;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  If BenchN > 0 Then
  Begin
    SoundOn := 0;
    If Not SeedArg Then Seed := 12345;
    RunBench(BenchN);
    Halt(0);
  End;
  GmLoad;
  PadUse := 1;
  PadLoad;
  If PadOk = 0 Then PadUse := 0;
  MakeSounds;
  MdmInit;
  InitRender;
  PvTmp := MemGet(MaxVW * MaxVH); Fb := PvTmp; FbL := PvTmp;
  Bg := MemGet(MaxVW * MaxVH);
  PrvL := MemGet(MaxVW * MaxVH); PrvOk := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If (Fb = Nil) Or (Bg = Nil) Or (PoolP = Nil) Then
  Begin
    Dummy := Ask('M'#130'moire insuffisante pour Mon Zoo.', 'Mon Zoo', MB_OK Or MB_WARNING);
    Halt(1);
  End;
  LoadFont;
  PalToBmi;
  Resize(CWant, CHWant);
  SetZoom(1);
  CacheReset;
  NewGame(MapArg, FreeArg);
  If AutoAll <> 0 Then
  Begin
    { le zoo se construit tout seul : on commence par la grille d'allees }
    If (MapArg = 0) Then AutoPaths;
    AutoT := 1000;
    ScanEnclosures;
  End;
  Dummy := WinRegisterClass(Hab, Z('MONZOO'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('MONZOO'), Z2('Mon Zoo'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  ScW := WinQuerySysValue(HWND_DESKTOP, 20); ScH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScW - FrW) Div 2; Y := (ScH - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScH - FrH;
  If (GmId >= 0) Or (FnGmStart <> 0) Then Reported := 0;
  SetMarks;
  LastMs := NowMs; AccMs := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  PlaySnd(SN_START);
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
