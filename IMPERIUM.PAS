{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: IMPERIUM - jeu original de strategie 4X au tour par tour
                (explorer, s'etendre, exploiter, exterminer) pour le
                Presentation Manager d'OS2-Zero.
}

{ Imperium
  --------

  Le joueur dirige une civilisation de 4000 av. J.-C. a 2050 : il fonde des
  villes, les fait grandir, explore une carte hexagonale, recherche les
  technologies de huit eres, amenage le terrain avec ses ouvriers, leve des
  armees et affronte les autres civilisations dirigees par l'ordinateur.
  Imperium est un jeu original de strategie 4X au tour par tour ; ses regles
  suivent le cahier des regles de l'utilisateur (terrains, rendements,
  formule de combat, croissance, bonheur, vitesses, difficultes).

  Organisation du source (un seul fichier, en parties numerotees)
    Partie 1  : constantes de PM, types, outils (chaines, hasard, sinus)
    Partie 2  : appels systeme, COM1, memoire, GAMERS / GAMEPAD / MDM
    Partie 3  : palette de 256 couleurs (rampes de 8 teintes) et tables
    Partie 4  : dessin 2D dans les images en memoire, polices
    Partie 5  : tables du jeu (terrains, caracteristiques, ressources,
                amenagements, unites, batiments, technologies,
                civilisations, cites-Etats, promotions, difficultes)
    Partie 6  : etat de la partie (joueurs, carte, unites, villes)
    Partie 7  : la carte hexagonale (voisins, distances, bouclage est-ouest)
    Partie 8  : generateur de cartes (types de monde, 6 tailles)
    Partie 9  : brouillard de guerre a trois etats (incremental)
    Partie 10 : unites, deplacement, zone de controle, A* (tas binaire)
    Partie 11 : combat rapproche et a distance, promotions
    Partie 12 : villes (fondation, rendements, croissance, production,
                achat, frontieres, capture)
    Partie 13 : economie (or, science, bonheur, ages d'or, eres)
    Partie 14 : deroulement du tour
    Partie 15 : intelligence artificielle (cout borne par tour)
    Partie 16 : deroulement de la partie (manches, victoire)
    Partie 17 : nouvelle partie, memoire, effets
    Partie 18 : rendu - textures, geometrie des hexagones, cache de sprites
    Partie 19 : figurines, chevaux, engins, vehicules, navires
    Partie 20 : decor (arbres, montagnes, merveilles naturelles),
                amenagements, ressources, villes
    Partie 21 : la carte a l'ecran
    Partie 22 : interface - etat, petites icones, barre du haut
    Partie 23 : panneau de l'unite, minicarte, apercu du chemin, effets
    Partie 24 : conseiller, boites de dialogue (nouvelle partie, ville,
                technologies, galerie des unites...)
    Partie 25 : enregistrement, ordres, tour du joueur
    Partie 26 : image complete, souris, clavier, menus, fenetre PM
    Partie 27 : essais (/TEST) sur COM1
    Programme principal

  La carte
    Cases hexagonales a pointe en haut, lignes impaires decalees d'une
    demi-case, bouclage est-ouest (le monde est un cylindre). Chaque case
    a un terrain (ocean, cote, lac, prairie, plaine, desert, toundra,
    neige), un relief (plat, colline, montagne), une caracteristique
    (foret, jungle, marais, oasis, plaine inondable, glace, atoll,
    merveille naturelle), des rivieres sur ses aretes, une ressource, un
    amenagement, une route ou un chemin de fer et un proprietaire.

  Le rendu
    Vue en perspective cavaliere : les hexagones sont aplatis, les objets
    se dressent. Trois zooms. Le sol est peint point par point a partir de
    textures (herbe, sable, neige, banquise, eau animee) avec des
    transitions douces entre terrains, l'ecume des cotes, les rivieres et
    les frontieres ; le tout est garde dans une image de fond refaite
    quand la vue change. Les arbres, montagnes, maisons, amenagements,
    figurines et navires sont dessines par le programme a chaque zoom et
    gardes en cache (couleurs de la civilisation par table de
    correspondance). Les unites sont des escouades de figurines animees
    (marche, attaque, tir) ; les navires ont coque, mats, voiles et
    greement, sabords, cheminees et fumee, tourelles, antennes, drapeau et
    sillage (de la trireme a rames au porte-avions avec ses avions). Les
    villes changent selon leur taille et leur ere.

  L'interface
    Tout est dessine dans une image de 256 couleurs envoyee par
    GpiDrawBits (seules les bandes modifiees sont recopiees). Barre du
    haut (or, science, culture, bonheur, recherche, annee), panneau de
    l'unite avec portrait et actions, minicarte, bouton de fin de tour,
    info-bulle des cases, apercu du chemin avec les tours. Les boites
    (nouvelle partie, ville, technologies, civilisations, villes,
    capture, promotion, enregistrement, aide, galerie des unites) sont
    dessinees dans l'image a la maniere d'OS/2. Le conseiller Sophos, un
    hibou dessine, donne des conseils selon la situation (Ne plus
    afficher ; Options -> Assistant ; Aide -> Conseil du moment). Les
    tours des autres joueurs sont decoupes par la minuterie : le bureau
    n'est jamais bloque.

  Les dirigeants et la diplomatie
    Chaque dirigeant est un grand portrait de dessin anime (224 x 256)
    dessine par le programme : decor propre a sa civilisation, visage,
    coiffure, costume, et six humeurs (heureux, neutre, mefiant, furieux,
    moqueur, triste). Le portrait respire, cligne des yeux, regarde de
    cote, remue les levres quand il parle (avec un babil sonore) et
    tremble de colere ; son decor s'anime (bougies, petales, lanternes).
    Il parle dans une bulle, le texte s'ecrivant peu a peu. Scenes :
    premiere rencontre, declaration de guerre (par lui ou par le joueur),
    offre de paix, amitie, alliance defensive, denonciation, tribut,
    echanges, plaintes (villes trop proches, troupes a la frontiere,
    promesses), defaite. L'ecran d'echange a deux colonnes (or, or par
    tour, luxes, libre passage, ambassade, alliance, pacte de recherche,
    paix, villes) ; l'IA juge l'accord selon son opinion du joueur (raisons
    affichees), sa peur et sa personnalite, et propose elle-meme des
    accords. Les cites-Etats ont un emissaire dessine, une influence qui
    decroit, des quetes, des bonus d'ami et d'allie.

  Merveilles et victoires
    37 merveilles du monde, de l'Antiquite a l'ere de l'information, chacune
    avec une petite scene dessinee (liste a vignettes, annonce animee
    quand une merveille est achevee). Cinq victoires : domination, science
    (programme spatial et quatre pieces du vaisseau), culture, diplomatie
    (Congres mondial) et score en 2050 ; ecran de progression (F9) et
    ecran de fin avec le portrait du vainqueur.

  Enregistrement
    IMPERIUM.SAV, a cote de l'EXE : en-tete IMP2 (4 emplacements : taille
    et description), puis les parties compressees (RLE). L'emplacement 4
    recoit l'enregistrement automatique tous les 10 tours. Les reglages
    vont dans IMPERIUM.CFG. Lecture et ecriture par DosOpen.

  L'intelligence artificielle
    Cout borne et a peu pres constant par tour : A* avec tas binaire,
    limite de noeuds et chemins gardes d'un tour a l'autre ; cartes de
    menace et de distance calculees une fois par tour et par civilisation ;
    valeur des emplacements de ville mise a jour de facon incrementale ;
    armees menees par objectifs tenus plusieurs tours ; scores entiers mis
    en cache ; budget de temps par civilisation (les unites sans urgence
    finissent au tour suivant).

  Parametres
    /SEED:n     graine du hasard
    /TAILLE:n   taille de la carte de /AUTO (0 Minuscule ... 5 Immense)
    /NOSOUND    sans son
    /AUTO       partie de demonstration entre IA
    /JOUEUR     partie dont la civilisation du joueur est menee par l'IA
    /AVANCE:n   avec /AUTO ou /JOUEUR : joue d'abord n tours d'un coup
    /TEST       essais des regles et partie IA chronometree (carte
                standard, 8 civilisations, 16 cites-Etats, 300 tours),
                resultats sur COM1, puis fin
    /TEST:n     idem avec n tours
    /GALERIE:n  galerie des dirigeants sur le portrait n (/HUMEUR:m)
    /DIPLO:c    essai de diplomatie avec le dirigeant de la civilisation c,
                scene /SCENE:s (100 : ecran d'echange), apres /AVANCE:n
    /CS:t       visite d'une cite-Etat du type t
    /ECRAN:n    1 merveilles, 2 annonce de la merveille /SCENE:b, 3
                progression vers la victoire, 4 et 5 fin de partie gagnee
                ou perdue (type de victoire /SCENE:k)
}

Program Imperium;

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
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F7 = $26; VK_F8 = $27; VK_F9 = $28;
  { manette (GAMEPAD.DLL) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 9000;

  { fenetre : la vue occupe toute la zone cliente }
  CWant = 632; CHWant = 410;
  MaxVW = 1280; MaxVH = 1024;
  TopH = 20;                     { barre du haut (ressources, tour) }

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TBA = Array[0..16000000] Of Byte;
  PBA = ^TBA;
  TWA = Array[0..8000000] Of Word;
  PWA = ^TWA;
  TSA = Array[0..8000000] Of SmallInt;
  PSA = ^TSA;
  TLA = Array[0..4000000] Of LongInt;
  PLA = ^TLA;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..127] Of Byte;
  Seed, TestMode, AutoAll, SoundOn, Modal, MenuUp, MenuStale, WasActive : LongInt;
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

{ nombre signe : +3, -2 }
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

{ division entiere arrondie vers le haut (B > 0) }
Function CeilDiv(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then B := 1;
  If A <= 0 Then CeilDiv := 0 Else CeilDiv := (A + B - 1) Div B;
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
{ Partie 2 : appels systeme, COM1, memoire, DLL                         }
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
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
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

{ ecart de temps, en tenant compte du passage de minuit }
Function MsSince(T0 : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := NowMs - T0;
  If D < 0 Then D := D + 86400000;
  MsSince := D;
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

Procedure PadQuiet; Forward;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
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
  GameName = 'Imperium';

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

Procedure GmAwardS(S : String);
Begin
  If (FnGmAward <> 0) And (GmId >= 0) And (TestMode = 0) And (AutoAll = 0) Then
    Dummy := DllCall(FnGmAward, GmId, Z(S), 0, 0);
End;

{ ---- manette ---- }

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
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (AutoAll <> 0) Or (FnRumble = 0) Then Exit;
  Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
  RumbleT := T;
End;

{ ---- sons (MDM.DLL) : synthetises au demarrage ---- }

Const
  SndRate = 11025;
  SN_CLICK = 0; SN_MOVE = 1; SN_SWORD = 2; SN_ARROW = 3; SN_GUN = 4; SN_CANNON = 5; SN_DEATH = 6;
  SN_FOUND = 7; SN_TECH = 8; SN_BUILD = 9; SN_ERR = 10; SN_TURN = 11; SN_COIN = 12; SN_GROW = 13;
  SN_WAR = 14; SN_HORSE = 15; SN_ENGINE = 16; SN_SHIP = 17; SN_ADVICE = 18; SN_START = 19; SN_CAPTURE = 20;
  SN_PROMO = 21; SN_WORK = 22; SN_VOICEM = 23; SN_VOICEF = 24; SN_GRUMBLE = 25;
  NSND = 36;

Var
  SndBuf : PBA;
  SndBufSz : LongInt;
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

{ ton de F1 a F2 Hz ; Tri <> 0 : onde triangulaire (plus douce) }
Procedure AddToneW(N, F1, F2, Ms, Vol, Tri : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If (SndBuf = Nil) Or (NSndBuf + Len > SndBufSz) Then Exit;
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
  If (SndBuf = Nil) Or (NSndBuf + Len > SndBufSz) Then Exit;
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

{ ---- sons de la phase 3 et petites musiques d'epoque ----
  Mel ecrit une melodie : chaque note est une lettre (a = do3, m = do4,
  y = do5 ; un demi-ton par lettre) suivie d'une duree (1 a 9 fois Tp ms) ;
  '.' est un silence. Les six airs (antiquite, moyen age, renaissance,
  ere industrielle, ere moderne, ere de l'information) sont des
  compositions originales tres courtes, jouees au debut de la partie, au
  changement d'ere et de temps en temps au debut d'un tour. }
Const
  SN_RELIG = 26; SN_GP = 27; SN_POLICY = 28; SN_VOTE = 29; SN_MUS0 = 30;
  NSND3 = 36;
  MelFreq : Array[0..11] Of LongInt = (131, 139, 147, 156, 165, 175, 185, 196, 208, 220, 233, 247);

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

Procedure Phase3Sounds;
Begin
  SndPrio := 5; Mel(SN_RELIG, 'm3q3t3y6', 90, 32, 1); Mel(SN_RELIG, 't3q3m6', 110, 28, 1);
  SndPrio := 5; Mel(SN_GP, 'm1m1m1t4q1t6', 90, 40, 0);
  SndPrio := 4; Mel(SN_POLICY, 'q2t2v2y4', 80, 32, 1);
  SndPrio := 4; AddNoise(SN_VOTE, 40, 90, 4); AddSilence(SN_VOTE, 120); AddNoise(SN_VOTE, 40, 90, 4);
  SndPrio := 6;
  { antiquite : lyre pentatonique }
  Mel(SN_MUS0, 'm2o2q2t4q2o2m4.2q2t2v4t2q2o2m6', 110, 30, 1);
  { moyen age : mode de re }
  Mel(SN_MUS0 + 1, 'o2r2t2r2q2o2m2o6.2o2t2v2t2r2q2o6', 120, 30, 1);
  { renaissance : arpeges }
  Mel(SN_MUS0 + 2, 'm1q1t1y1t1q1m1q1o1r1v1r1o1r1m4.1t2s2q2o2m6', 100, 30, 1);
  { ere industrielle : marche }
  Mel(SN_MUS0 + 3, 'm2m1m1q2t2t1t1q2m2t2y4.2v2t2q2o2m6', 110, 28, 0);
  { ere moderne : cuivres }
  Mel(SN_MUS0 + 4, 't2t1v1t2q2r2t4.2y2w2v2t2q2t6', 100, 30, 0);
  { ere de l'information : boucle electronique }
  Mel(SN_MUS0 + 5, 'm1t1y1t1m1t1y1t1o1v1z1v1o1v1z1v1q1y1x1y1q6', 70, 26, 0);
End;

{ air de l'ere E }
Function MusFor(E : LongInt) : LongInt;
Begin
  If E <= 1 Then MusFor := SN_MUS0
  Else If E <= 2 Then MusFor := SN_MUS0 + 1
  Else If E <= 3 Then MusFor := SN_MUS0 + 2
  Else If E <= 4 Then MusFor := SN_MUS0 + 3
  Else If E <= 5 Then MusFor := SN_MUS0 + 4
  Else MusFor := SN_MUS0 + 5;
End;

Procedure MakeSounds;
Var K : LongInt;
Begin
  SndBufSz := 600000;
  SndBuf := MemGet(SndBufSz);
  NSndBuf := 0;
  For K := 0 To NSND - 1 Do SndLen[K] := 0;
  SndPrio := 0; AddTone(SN_CLICK, 1200, 1100, 25, 30);
  SndPrio := 1; AddNoise(SN_MOVE, 40, 30, 3); AddSilence(SN_MOVE, 60); AddNoise(SN_MOVE, 40, 30, 3);
  SndPrio := 3; AddTone(SN_SWORD, 2400, 1800, 40, 45); AddNoise(SN_SWORD, 60, 60, 1); AddTone(SN_SWORD, 2600, 2000, 50, 40);
  AddNoise(SN_SWORD, 80, 50, 2);
  SndPrio := 3; AddNoise(SN_ARROW, 120, 30, 1); AddTone(SN_ARROW, 900, 300, 80, 30);
  SndPrio := 3; AddNoise(SN_GUN, 30, 110, 1); AddNoise(SN_GUN, 160, 70, 4);
  SndPrio := 4; AddNoise(SN_CANNON, 60, 120, 3); AddNoise(SN_CANNON, 400, 90, 12);
  SndPrio := 3; AddToneW(SN_DEATH, 500, 140, 300, 50, 1);
  SndPrio := 4; AddNoise(SN_FOUND, 80, 60, 3); AddTone(SN_FOUND, 523, 523, 90, 45); AddTone(SN_FOUND, 659, 659, 90, 45);
  AddTone(SN_FOUND, 784, 784, 200, 50);
  SndPrio := 5; AddToneW(SN_TECH, 784, 784, 90, 45, 1); AddToneW(SN_TECH, 988, 988, 90, 45, 1);
  AddToneW(SN_TECH, 1175, 1175, 90, 45, 1); AddToneW(SN_TECH, 1568, 1568, 300, 50, 1);
  SndPrio := 3; AddNoise(SN_BUILD, 50, 70, 2); AddTone(SN_BUILD, 500, 300, 60, 40); AddNoise(SN_BUILD, 40, 50, 3);
  SndPrio := 2; AddTone(SN_ERR, 180, 160, 140, 50);
  SndPrio := 2; AddToneW(SN_TURN, 392, 392, 80, 40, 1); AddToneW(SN_TURN, 523, 523, 140, 40, 1);
  SndPrio := 3; AddTone(SN_COIN, 1568, 1568, 60, 50); AddTone(SN_COIN, 2093, 2093, 150, 50);
  SndPrio := 3; AddToneW(SN_GROW, 660, 880, 160, 40, 1);
  SndPrio := 6; AddNoise(SN_WAR, 100, 80, 8);
  For K := 1 To 3 Do Begin AddToneW(SN_WAR, 220, 220, 120, 60, 0); AddToneW(SN_WAR, 196, 196, 120, 60, 0); End;
  SndPrio := 2; AddNoise(SN_HORSE, 30, 50, 6); AddSilence(SN_HORSE, 50); AddNoise(SN_HORSE, 30, 50, 6);
  AddSilence(SN_HORSE, 50); AddNoise(SN_HORSE, 30, 50, 6);
  SndPrio := 2; AddNoise(SN_ENGINE, 400, 50, 10);
  SndPrio := 2; AddNoise(SN_SHIP, 300, 30, 2); AddToneW(SN_SHIP, 160, 140, 300, 30, 1);
  SndPrio := 4; AddToneW(SN_ADVICE, 880, 880, 70, 35, 1); AddToneW(SN_ADVICE, 1320, 1320, 120, 35, 1);
  SndPrio := 5; AddTone(SN_START, 392, 392, 120, 50); AddTone(SN_START, 523, 523, 120, 50);
  AddTone(SN_START, 659, 659, 120, 50); AddTone(SN_START, 784, 784, 300, 55);
  SndPrio := 6; AddNoise(SN_CAPTURE, 100, 80, 4); AddTone(SN_CAPTURE, 392, 392, 120, 50); AddTone(SN_CAPTURE, 523, 523, 120, 50);
  AddTone(SN_CAPTURE, 784, 784, 260, 55);
  SndPrio := 4; AddToneW(SN_PROMO, 1047, 1047, 80, 45, 1); AddToneW(SN_PROMO, 1568, 1568, 200, 45, 1);
  SndPrio := 1; AddNoise(SN_WORK, 30, 60, 1); AddSilence(SN_WORK, 90); AddNoise(SN_WORK, 30, 60, 1);
  { voix des dirigeants : un babil de syllabes (grave, aigue, grondante) }
  SndPrio := 4;
  For K := 0 To 6 Do
  Begin
    AddToneW(SN_VOICEM, 150 + (K * 37) Mod 60, 130 + (K * 53) Mod 70, 70 + (K Mod 3) * 20, 40, 1);
    AddSilence(SN_VOICEM, 25 + (K Mod 2) * 30);
    AddToneW(SN_VOICEF, 300 + (K * 41) Mod 110, 280 + (K * 59) Mod 120, 60 + (K Mod 3) * 20, 36, 1);
    AddSilence(SN_VOICEF, 25 + (K Mod 2) * 30);
  End;
  For K := 0 To 4 Do
  Begin
    AddTone(SN_GRUMBLE, 110 + (K * 29) Mod 40, 90, 90, 45);
    AddNoise(SN_GRUMBLE, 30, 30, 6);
  End;
  Phase3Sounds;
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
  R_BLACK = 0; R_GRAY = 1; R_WHITE = 2; R_GRASS = 3; R_PLAINS = 4; R_SAND = 5; R_TUNDRA = 6; R_DIRT = 7;
  R_ROCK = 8; R_FOLI = 9; R_JUNGLE = 10; R_COAST = 11; R_OCEAN = 12; R_WOOD = 13; R_SKIN = 14; R_STEEL = 15;
  R_GOLD = 16; R_RED = 17; R_BLUE = 18; R_PURPLE = 19; R_ORANGE = 20; R_CYAN = 21; R_GREEN = 22; R_ROOF = 23;
  R_WHEAT = 24; R_PINK = 25; R_TEAM1 = 26; R_TEAM2 = 27;
  NRAMP = 28;
  { couleurs de l'interface (apres les rampes : 226 a 255) }
  C_BLACK = 226; C_WHITE = 227; C_GRAY = 228; C_DGRAY = 229; C_LGRAY = 230; C_TITLE = 231; C_TEXT = 232;
  C_RED = 233; C_GREEN = 234; C_GOLD = 235; C_DIM = 236; C_PAPER = 237; C_SCI = 238; C_CULT = 239;
  C_FAITH = 240; C_HAPPY = 241; C_FOOD = 242; C_PROD = 243; C_BAR = 244; C_BAR2 = 245; C_TITLE2 = 246;
  C_YELLOW = 247; C_CYAN = 248; C_FOAM = 249; C_DEEP = 250; C_INFO = 251; C_BUBBLE = 252; C_CLOUD1 = 253;
  C_CLOUD2 = 254; C_SEL = 255;
  RampLo : Array[0..NRAMP - 1] Of LongInt = (
    $080808, $2E2C2A, $8890A0, $1E3A10, $4A4418, $6A5228, $3A3C30, $2E1C0C,
    $2A2622, $06200A, $042016, $0C4450, $06143A, $2A1406, $5A3018, $1E242E,
    $4A3000, $400404, $060C48, $200830, $4A1800, $003838, $042A08, $3A1006,
    $5A3E08, $4A0828, $400404, $4A3000);
  RampMid : Array[0..NRAMP - 1] Of LongInt = (
    $2A2A30, $8A8680, $D8DEE8, $5E9A2E, $A49C48, $D8BC7C, $8A8C70, $8A6038,
    $7E746A, $1E6A24, $1A7A40, $2A9AA8, $1A4C8A, $7A4A20, $D09868, $6E7C8E,
    $D8A820, $C42020, $2850C8, $7A30A8, $E07018, $20B0B0, $28A030, $B04A28,
    $D4A83A, $E0508C, $C42020, $D8A820);
  RampHi : Array[0..NRAMP - 1] Of LongInt = (
    $7A7A84, $E0DCD4, $FFFFFF, $B4DC6A, $E2D888, $FFF0C8, $D0D0B8, $D8B080,
    $CEC6BA, $74B850, $70D07A, $A0E8E8, $6AA0D8, $C8945A, $FFE0C0, $D4DEEA,
    $FFF4A0, $FF9C8C, $A0BCFF, $D6A8F0, $FFC888, $A0FFF4, $A8F098, $F0A078,
    $FFE89A, $FFC0DC, $FF9C8C, $FFF4A0);
  UiRGB : Array[0..29] Of LongInt = (
    $000000, $FFFFFF, $CCCCCC, $808080, $E6E6E6, $00007C, $101010, $D01818, $1C9A2C, $F6C428,
    $8C8C8C, $FFFCE8, $3C8CF0, $B060E0, $F0F0C8, $F8E040, $50C040, $D07828, $202830, $384858,
    $4060B0, $FFF060, $40D0E0, $E8F4FF, $0A2850, $3060C0, $FAFAFA, $3A3E48, $1C1E24, $FFFF80);

Var
  { tables de couleurs : brouillard (case exploree), ombre, eclairci,
    selection, refus, et decalage de teinte dans une rampe }
  FogT, DarkT, LightT, SelT, BadT, GoodT, NightT, WarmT : Array[0..255] Of Byte;
  ShadeT : Array[0..6, 0..255] Of Byte;
  TeamT : Array[0..63, 0..255] Of Byte;        { couleurs de chaque joueur }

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
  Col := RAMP0 + R * NSH + S;
End;

{ couleur la plus proche de C dans la palette (sans les rampes d'equipe) }
Function Nearest(C : LongInt) : LongInt;
Var K, D, Bd, B, R, G, Bl, Dr, Dg, Db : LongInt;
Begin
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; Bl := C And 255;
  Bd := MaxLongInt; B := C_BLACK;
  For K := RAMP0 To 254 Do
    If (K < Col(R_TEAM1, 0)) Or (K >= C_BLACK) Then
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
  TintLut(FogT, $283040, 52);
  TintLut(SelT, $FFF060, 40);
  TintLut(BadT, $FF2010, 50);
  TintLut(GoodT, $40FF60, 35);
  TintLut(NightT, $101840, 45);
  TintLut(WarmT, $FF9020, 30);
  { tables d'equipe : identite tant qu'aucun joueur n'est defini }
  For J := 0 To 63 Do
    For K := 0 To 255 Do TeamT[J, K] := K;
End;

{ table de couleurs d'un joueur : rampe 1 (vetements, drapeau) et rampe 2
  (bordures, ecusson) }
Procedure SetTeam(J, R1, R2 : LongInt);
Var K, S : LongInt;
Begin
  For K := 0 To 255 Do TeamT[J, K] := K;
  For S := 0 To NSH - 1 Do
  Begin
    TeamT[J, Col(R_TEAM1, S)] := Col(R1, S);
    TeamT[J, Col(R_TEAM2, S)] := Col(R2, S);
  End;
End;

{ ==================================================================== }
{ Partie 4 : dessin 2D dans les images en memoire                       }
{ ==================================================================== }

Var
  SvP : PBA; SvW, SvH, SvF, SvX1, SvY1, SvX2, SvY2 : LongInt;
  Font : Array[0..4095] Of Byte;
  Font8 : Array[0..2047] Of Byte;  { petite police 8 x 8 (bandeaux des villes) }
  FontH : LongInt;
  TgtP : PBA;
  TgtW, TgtH, TgtFlip, ClX1, ClY1, ClX2, ClY2 : LongInt;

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

{ garde et retablit la cible (dessin d'un sprite au milieu d'un rendu) }
Procedure PushTarget;
Begin
  SvP := TgtP; SvW := TgtW; SvH := TgtH; SvF := TgtFlip; SvX1 := ClX1; SvY1 := ClY1; SvX2 := ClX2; SvY2 := ClY2;
End;

Procedure PopTarget;
Begin
  TgtP := SvP; TgtW := SvW; TgtH := SvH; TgtFlip := SvF; ClX1 := SvX1; ClY1 := SvY1; ClX2 := SvX2; ClY2 := SvY2;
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

{ trait epais (W points) }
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

{ ellipse pleine (demi-axes Rx, Ry) }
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

Procedure Quad2(X1, Y1, X2, Y2, X3, Y3, X4, Y4, C : LongInt);
Begin
  Tri2(X1, Y1, X2, Y2, X3, Y3, C);
  Tri2(X1, Y1, X3, Y3, X4, Y4, C);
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

{ texte entoure (lisible sur la carte) }
Procedure TextOut(X, Y : LongInt; S : String; C, O : LongInt);
Begin
  Text(X - 1, Y, S, O); Text(X + 1, Y, S, O); Text(X, Y - 1, S, O); Text(X, Y + 1, S, O);
  Text(X, Y, S, C);
End;

{ petite police 8 x 8 (tiree de la police 8 x 16 : deux lignes reunies),
  chasse de 7 points }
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
  If Length(S) > N Then
  Begin
    S := Copy(S, 1, MaxI(1, N - 1));
    { pas d'espace ni de virgule avant le point de coupure }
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

{ ==================================================================== }
{ Partie 5 : tables du jeu                                              }
{ ==================================================================== }

Const
  MV = 30;                       { un point de deplacement = 30 unites }

  { ---- terrains (rendements de base du cahier) ---- }
  T_OCEAN = 0; T_COAST = 1; T_LAKE = 2; T_GRASS = 3; T_PLAINS = 4; T_DESERT = 5; T_TUNDRA = 6; T_SNOW = 7;
  NTER = 8;
  TerName : Array[0..NTER - 1] Of String[10] = ('Oc'#130'an', 'C'#147'te', 'Lac', 'Prairie', 'Plaine', 'D'#130'sert',
    'Toundra', 'Neige');
  TerFood : Array[0..NTER - 1] Of LongInt = (1, 1, 2, 2, 1, 0, 1, 0);
  TerProd : Array[0..NTER - 1] Of LongInt = (0, 0, 0, 0, 1, 0, 0, 0);
  TerGold : Array[0..NTER - 1] Of LongInt = (0, 1, 1, 0, 0, 0, 0, 0);

  { relief }
  E_FLAT = 0; E_HILL = 1; E_MOUNT = 2;

  { ---- caracteristiques ---- }
  F_NONE = 0; F_FOREST = 1; F_JUNGLE = 2; F_MARSH = 3; F_OASIS = 4; F_FLOOD = 5; F_ICE = 6; F_ATOLL = 7;
  F_NW = 8;                      { premiere merveille naturelle }
  NNW = 8;
  NFEAT = 16;
  FeatName : Array[0..NFEAT - 1] Of String[24] = ('', 'For'#136't', 'Jungle', 'Marais', 'Oasis',
    'Plaine inondable', 'Glace', 'Atoll', 'Mont Fuji', 'Kilimandjaro', 'Uluru', 'Grand Canyon',
    'Grande Barri'#138're', 'Geyser Old Faithful', 'Rocher de Gibraltar', 'Chutes Victoria');
  { rendements des merveilles naturelles : nourriture, production, or, science, culture, foi, bonheur }
  NWYield : Array[0..NNW - 1, 0..6] Of LongInt = (
    (0, 0, 1, 0, 3, 2, 1), (0, 2, 0, 1, 1, 2, 1), (1, 0, 0, 0, 2, 3, 1), (0, 0, 2, 3, 1, 0, 1),
    (3, 0, 1, 2, 0, 0, 1), (0, 0, 1, 4, 0, 0, 1), (0, 2, 3, 0, 0, 0, 1), (2, 0, 1, 0, 2, 1, 1));

  { ---- ressources ---- }
  RK_BONUS = 0; RK_STRAT = 1; RK_LUX = 2;
  R_NONE = 0; RS_WHEAT = 1; RS_FISH = 2; RS_CATTLE = 3; RS_SHEEP = 4; RS_DEER = 5; RS_BANANA = 6; RS_STONE = 7;
  RS_IRON = 8; RS_HORSE = 9; RS_COAL = 10; RS_OIL = 11; RS_ALU = 12; RS_URAN = 13;
  RS_GOLD = 14; RS_SILVER = 15; RS_GEMS = 16; RS_SILK = 17; RS_SPICE = 18; RS_WINE = 19; RS_COTTON = 20;
  RS_IVORY = 21; RS_SUGAR = 22; RS_SALT = 23; RS_MARBLE = 24; RS_COPPER = 25; RS_COCOA = 26; RS_CITRUS = 27;
  RS_PEARL = 28;
  NRES = 29;
  ResName : Array[0..NRES - 1] Of String[12] = ('', 'Bl'#130, 'Poissons', 'B'#130'tail', 'Moutons', 'Cerfs',
    'Bananes', 'Pierre', 'Fer', 'Chevaux', 'Charbon', 'P'#130'trole', 'Aluminium', 'Uranium', 'Or', 'Argent',
    'Diamants', 'Soie', #144'pices', 'Vin', 'Coton', 'Ivoire', 'Sucre', 'Sel', 'Marbre', 'Cuivre', 'Cacao',
    'Agrumes', 'Perles');
  ResKind : Array[0..NRES - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2);
  ResFood : Array[0..NRES - 1] Of LongInt = (0, 1, 2, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 1, 0);
  ResProd : Array[0..NRES - 1] Of LongInt = (0, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  ResGold : Array[0..NRES - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    2, 1, 2, 2, 2, 2, 2, 2, 2, 1, 2, 2, 1, 1, 2);
  { terrains admis : bits 0 ocean 1 cote 2 lac 3 prairie 4 plaine 5 desert 6 toundra 7 neige
    8 colline 9 foret 10 jungle 11 marais 12 plaine inondable }
  ResTerr : Array[0..NRES - 1] Of LongInt = (0, $1010, $0006, $0008, $0118, $0240, $0400, $0038,
    $0178, $0058, $0118, $0860, $0170, $0F00,
    $0130, $0160, $0560, $0200, $0600, $0018, $0038, $0018, $1800, $0070, $0138, $0138, $0600, $0418, $0002);
  { technologie qui revele la ressource (-1 : visible) }
  ResTech : Array[0..NRES - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, 11, 2, 41, 49, 47, 60,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1);

  { ---- amenagements ---- }
  I_NONE = 0; I_FARM = 1; I_MINE = 2; I_PASTURE = 3; I_PLANT = 4; I_CAMP = 5; I_QUARRY = 6; I_TPOST = 7;
  I_OIL = 8; I_LUMBER = 9; I_FORT = 10; I_FISH = 11; I_BARBCAMP = 12; I_RUINS = 13;
  I_ACADEMY = 14; I_MANUF = 15; I_CUSTOMS = 16; I_CITADEL = 17; I_LANDMARK = 18; I_HOLY = 19;
  NIMP = 20;
  ImpName : Array[0..NIMP - 1] Of String[22] = ('', 'Ferme', 'Mine', 'P'#131'turage', 'Plantation', 'Campement',
    'Carri'#138're', 'Comptoir commercial', 'Puits de p'#130'trole', 'Scierie', 'Fort', 'Bateaux de p'#136'che',
    'Campement barbare', 'Vestiges anciens', 'Acad'#130'mie', 'Manufacture', 'Douane', 'Citadelle',
    'Monument historique', 'Lieu saint');
  ImpFood : Array[0..NIMP - 1] Of LongInt = (0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0);
  ImpProd : Array[0..NIMP - 1] Of LongInt = (0, 0, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0);
  ImpGold : Array[0..NIMP - 1] Of LongInt = (0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 3, 0);
  ImpTech : Array[0..NIMP - 1] Of LongInt = (-1, 0, 4, 2, 6, 8, 10, 8, 49, 15, 23, 5, -1, -1, -1, -1, -1, -1, -1, -1);
  ImpTurns : Array[0..NIMP - 1] Of LongInt = (0, 6, 6, 5, 6, 5, 6, 5, 7, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  { amenagement qui exploite chaque ressource }
  ResImp : Array[0..NRES - 1] Of LongInt = (0, I_FARM, I_FISH, I_PASTURE, I_PASTURE, I_CAMP, I_PLANT, I_QUARRY,
    I_MINE, I_PASTURE, I_MINE, I_OIL, I_MINE, I_MINE, I_MINE, I_MINE, I_MINE, I_PLANT, I_PLANT, I_PLANT, I_PLANT,
    I_CAMP, I_PLANT, I_MINE, I_QUARRY, I_MINE, I_PLANT, I_PLANT, I_FISH);

  { ---- technologies (8 eres) ---- }
  TK_AGRI = 0; TK_POTT = 1; TK_ELEV = 2; TK_ARCH = 3; TK_MINE = 4; TK_SAIL = 5; TK_CALE = 6; TK_WRIT = 7;
  TK_TRAP = 8; TK_WHEL = 9; TK_MASO = 10; TK_BRON = 11; TK_OPTI = 12; TK_HORS = 13; TK_MATH = 14; TK_CONS = 15;
  TK_PHIL = 16; TK_MONN = 17; TK_IRON = 18; TK_DRAM = 19; TK_THEO = 20; TK_CIVS = 21; TK_EDUC = 22; TK_ENGI = 23;
  TK_MECA = 24; TK_CHIV = 25; TK_STEE = 26; TK_COMP = 27; TK_GUIL = 28; TK_ASTR = 29; TK_IMPR = 30; TK_POUD = 31;
  TK_BANQ = 32; TK_ACOU = 33; TK_NAVI = 34; TK_PHYS = 35; TK_METL = 36; TK_ECON = 37; TK_CHIM = 38; TK_ARCE = 39;
  TK_SCIT = 40; TK_INDU = 41; TK_RIFL = 42; TK_VAPE = 43; TK_CHFE = 44; TK_MILS = 45; TK_FERT = 46; TK_ELEC = 47;
  TK_DYNA = 48; TK_BIOL = 49; TK_RADI = 50; TK_REFR = 51; TK_REPL = 52; TK_CMBU = 53; TK_AVIA = 54; TK_TELE = 55;
  TK_PLAS = 56; TK_PENI = 57; TK_ELTR = 58; TK_RADA = 59; TK_ATOM = 60; TK_FISS = 61; TK_FUSE = 62; TK_COMB = 63;
  TK_ECOL = 64; TK_ORDI = 65; TK_ROBO = 66; TK_SATE = 67; TK_LASE = 68; TK_MOBI = 69; TK_NANO = 70; TK_MOND = 71;
  TK_PART = 72; TK_FUTU = 73;
  NTECH = 74;
  TechName : Array[0..NTECH - 1] Of String[26] = ('Agriculture', 'Poterie', #144'levage', 'Tir '#133' l''arc',
    'Exploitation mini'#138're', 'Navigation '#133' voile', 'Calendrier', #144'criture', 'Pi'#130'geage', 'Roue',
    'Ma'#135'onnerie', 'Travail du bronze', 'Optique', #144'quitation', 'Math'#130'matiques', 'Construction',
    'Philosophie', 'Monnaie', 'Travail du fer', 'Th'#130#131'tre et po'#130'sie', 'Th'#130'ologie',
    'Administration', #144'ducation', 'Ing'#130'nierie', 'M'#130'canique', 'Chevalerie', 'Acier', 'Boussole',
    'Guildes', 'Astronomie', 'Imprimerie', 'Poudre '#133' canon', 'Banque', 'Acoustique', 'Navigation',
    'Physique', 'M'#130'tallurgie', #144'conomie', 'Chimie', 'Arch'#130'ologie', 'Th'#130'orie scientifique',
    'Industrialisation', 'Rayures', 'Machine '#133' vapeur', 'Chemin de fer', 'Science militaire', 'Engrais',
    #144'lectricit'#130, 'Dynamite', 'Biologie', 'Radio', 'R'#130'frig'#130'ration', 'Pi'#138'ces interchangeables',
    'Moteur '#133' combustion', 'Aviation', 'T'#130'l'#130'graphe', 'Plastiques', 'P'#130'nicilline',
    #144'lectronique', 'Radar', 'Th'#130'orie atomique', 'Fission nucl'#130'aire', 'Fus'#130'es',
    'Armes combin'#130'es', #144'cologie', 'Informatique', 'Robotique', 'Satellites', 'Lasers',
    'Tactique mobile', 'Nanotechnologie', 'Mondialisation', 'Physique des particules', 'Technologie future');
  TechEra : Array[0..NTECH - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
    5, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7, 7);
  TPre1 : Array[0..NTECH - 1] Of LongInt = (-1, 0, 0, 0, 0, 1, 1, 1, 2, 2, 4, 4, 5, 9, 9, 10, 7, 11, 11, 7,
    16, 16, 20, 14, 23, 13, 18, 12, 17, 27, 24, 26, 28, 22, 29, 30, 31, 32, 31, 33, 33, 37, 36, 41, 43, 37, 38, 40, 38,
    39, 47, 47, 44, 52, 53, 47, 51, 49, 50, 54, 58, 60, 59, 56, 56, 60, 65, 62, 65, 65, 66, 67, 68, 70);
  TPre2 : Array[0..NTECH - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 3, 9, 6, -1, -1, -1,
    19, 8, 21, 15, -1, 21, -1, 14, -1, 22, 20, 24, 25, -1, -1, 29, 35, 30, -1, 37, 35, 36, 34, 40, -1, 38, 40, 36, 42,
    40, -1, 49, 47, 48, -1, -1, 53, 51, 55, 58, 49, 59, -1, 59, 57, 63, 62, 65, 61, 63, 68, 65, 67, 72);
  TPre3 : Array[0..NTECH - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 71);
  EraName : Array[0..7] Of String[14] = ('Antiquit'#130, 'Classique', 'Moyen '#131'ge', 'Renaissance',
    'Industrielle', 'Moderne', 'Atomique', 'Information');
  { cout de base selon la profondeur dans l'arbre }
  TechDepthCost : Array[0..15] Of LongInt = (20, 35, 55, 85, 120, 175, 275, 380, 485, 650, 850, 1150, 1500, 1900,
    2400, 3000);

  { ---- unites ---- }
  UC_CIVIL = 0; UC_RECON = 1; UC_MELEE = 2; UC_RANGED = 3; UC_MOUNTED = 4; UC_SIEGE = 5; UC_ARMOR = 6;
  UC_NAVM = 7; UC_NAVR = 8; UC_SPEAR = 9; UC_MRANGED = 10; UC_GUN = 11;
  UF_FOUND = 1; UF_WORK = 2; UF_SEA = 4; UF_COAST = 8; UF_TWICE = 16; UF_IGNTER = 32; UF_SIGHT = 64;
  UF_TRADE = 128; UF_RELIG = 256; UF_GREAT = 512; UF_NOMELEE = 1024;
  { figures (dessins) }
  FG_SETTLER = 0; FG_WORKER = 1; FG_WORKBOAT = 2; FG_CARAVAN = 3; FG_CARGO = 4; FG_MISSION = 5; FG_INQUIS = 6;
  FG_ARCHEO = 7; FG_GREAT = 8; FG_SCOUT = 9; FG_WARRIOR = 10; FG_ARCHER = 11; FG_SPEAR = 12; FG_CHARIOT = 13;
  FG_TRIREME = 14; FG_SWORD = 15; FG_HORSEMAN = 16; FG_CATAPULT = 17; FG_GALLEY = 18; FG_PIKE = 19; FG_XBOW = 20;
  FG_KNIGHT = 21; FG_MAA = 22; FG_TREBUCHET = 23; FG_GALLEASS = 24; FG_CARAVEL = 25; FG_MUSKET = 26;
  FG_CANNON = 27; FG_LANCER = 28; FG_FRIGATE = 29; FG_RIFLE = 30; FG_CAVALRY = 31; FG_ARTILLERY = 32;
  FG_GATLING = 33; FG_IRONCLAD = 34; FG_INFANTRY = 35; FG_MG = 36; FG_LANDSHIP = 37; FG_DESTROYER = 38;
  FG_BATTLESHIP = 39; FG_TANK = 40; FG_ROCKET = 41; FG_MECH = 42; FG_SUB = 43; FG_MTANK = 44; FG_ROBOT = 45;
  FG_ELEPHANT = 46; FG_CAMEL = 47; FG_LEGION = 48; FG_HOPLITE = 49; FG_SAMURAI = 50; FG_KESHIK = 51;
  FG_SHIPLINE = 52; FG_MINUTE = 53; FG_TERCIO = 54; FG_COSSACK = 55; FG_GALLEON = 56; FG_CRUISER = 57;
  FG_CARRIER = 58; FG_NUKESUB = 59; FG_MISSILE = 60; FG_TRANSPORT = 61;
  NFIG = 62;
  U_SETTLER = 0; U_WORKER = 1; U_WORKBOAT = 2; U_CARAVAN = 3; U_CARGO = 4; U_MISSION = 5; U_INQUIS = 6;
  U_ARCHEO = 7; U_GREAT = 8; U_SCOUT = 9; U_WARRIOR = 10; U_ARCHER = 11; U_SPEAR = 12; U_CHARIOT = 13;
  U_TRIREME = 14; U_SWORD = 15; U_HORSE = 16; U_CATAPULT = 17; U_GALLEY = 18; U_PIKE = 19; U_XBOW = 20;
  U_KNIGHT = 21; U_MAA = 22; U_TREBUCHET = 23; U_GALLEASS = 24; U_CARAVEL = 25; U_MUSKET = 26; U_CANNON = 27;
  U_LANCER = 28; U_FRIGATE = 29; U_RIFLE = 30; U_CAVALRY = 31; U_ARTILLERY = 32; U_GATLING = 33;
  U_IRONCLAD = 34; U_INFANTRY = 35; U_MG = 36; U_LANDSHIP = 37; U_DESTROYER = 38; U_BATTLESHIP = 39;
  U_TANK = 40; U_ROCKET = 41; U_MECH = 42; U_SUB = 43; U_MTANK = 44; U_ROBOT = 45;
  NUT = 72;
  U_GALLEON = 66; U_CRUISER = 67; U_CARRIER = 68; U_NUKESUB = 69; U_MISSILE = 70; U_TRANSPORT = 71;
  UName : Array[0..NUT - 1] Of String[26] = ('Colon', 'Ouvrier', 'Bateau de travail', 'Caravane',
    'Navire cargo', 'Missionnaire', 'Inquisiteur', 'Arch'#130'ologue', 'Personnage illustre', #144'claireur',
    'Guerrier', 'Archer', 'Lancier', 'Char archer', 'Trir'#138'me', #144'p'#130'iste', 'Cavalier', 'Catapulte',
    'Gal'#138're', 'Piquier', 'Arbal'#130'trier', 'Chevalier', 'Homme d''armes', 'Tr'#130'buchet',
    'Gal'#130'asse', 'Caravelle', 'Mousquetaire', 'Canon', 'Lancier '#133' cheval', 'Fr'#130'gate', 'Fusilier',
    'Cavalerie', 'Artillerie', 'Gatling', 'Cuirass'#130' blind'#130, 'Infanterie', 'Mitrailleuse',
    'Char d''assaut', 'Destroyer', 'Cuirass'#130, 'Char de combat', 'Artillerie fus'#130'e',
    'Infanterie m'#130'canis'#130'e', 'Sous-marin', 'Char moderne', 'Robot de combat g'#130'ant',
    'L'#130'gionnaire', 'Baliste', 'Char de guerre', 'Hoplite', 'Cavalier compagnon', 'Mousquetaire royal',
    'Lansquenet', 'Panzer', 'Archer long', 'Navire de ligne', 'Cosaque', 'Arbal'#138'te '#133' r'#130'p'#130'tition',
    'Samoura'#139, #144'l'#130'phant de guerre', 'Keshik', 'Minuteman', 'Chamelier', 'Arc babylonien', 'Tercio',
    'Conquistador', 'Galion', 'Croiseur', 'Porte-avions', 'Sous-marin nucl'#130'aire', 'Croiseur lance-missiles', 'Transport');
  UClass : Array[0..NUT - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 9, 10, 7, 2, 4, 5, 8, 9, 3, 4, 2, 5,
    8, 7, 11, 5, 4, 8, 11, 4, 5, 3, 7, 11, 3, 6, 7, 8, 6, 5, 11, 8, 6, 6,
    2, 5, 10, 9, 4, 11, 9, 6, 3, 7, 4, 3, 2, 10, 10, 11, 10, 3, 11, 4, 7, 8, 8, 8, 8, 0);
  UStr : Array[0..NUT - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 8, 5, 11, 6, 10, 14, 12, 7, 10, 16, 13, 20, 21,
    12, 16, 20, 24, 14, 25, 25, 34, 34, 21, 30, 45, 70, 60, 70, 55, 55, 85, 45, 83, 35, 100, 150,
    17, 8, 6, 13, 14, 28, 16, 90, 13, 35, 36, 13, 21, 9, 15, 24, 21, 6, 26, 20, 24, 45, 50, 50, 80, 0);
  URng : Array[0..NUT - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 0, 10, 0, 0, 0, 8, 16, 0, 18, 0, 0,
    14, 17, 0, 0, 20, 0, 28, 0, 0, 28, 30, 0, 0, 60, 0, 0, 65, 0, 60, 0, 60, 0, 0,
    0, 10, 10, 0, 0, 0, 0, 0, 18, 0, 0, 14, 0, 11, 16, 0, 17, 9, 0, 0, 0, 50, 60, 85, 100, 0);
  URange : Array[0..NUT - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 2, 0, 0, 0, 2, 2, 0, 2, 0, 0,
    2, 2, 0, 0, 2, 0, 2, 0, 0, 3, 1, 0, 0, 1, 0, 0, 3, 0, 3, 0, 3, 0, 0,
    0, 2, 2, 0, 0, 0, 0, 0, 3, 0, 0, 2, 0, 2, 2, 0, 2, 2, 0, 0, 0, 2, 4, 3, 3, 0);
  UMove : Array[0..NUT - 1] Of LongInt = (2, 2, 4, 2, 4, 4, 3, 4, 2, 2, 2, 2, 2, 4, 4, 2, 4, 2, 4, 2, 2, 4, 2,
    2, 3, 4, 2, 2, 4, 5, 2, 4, 2, 2, 4, 2, 2, 5, 6, 5, 5, 3, 3, 5, 5, 5,
    2, 2, 5, 2, 5, 2, 3, 6, 2, 5, 4, 2, 2, 3, 5, 2, 5, 2, 2, 5, 4, 5, 5, 6, 6, 5);
  UCost : Array[0..NUT - 1] Of LongInt = (106, 70, 56, 75, 100, 200, 150, 200, 0, 25, 40, 40, 56, 56, 45, 75, 75,
    75, 75, 90, 120, 120, 120, 120, 100, 120, 150, 185, 185, 185, 225, 225, 250, 225, 250, 320, 350, 350,
    380, 375, 375, 425, 375, 325, 425, 600,
    75, 75, 56, 56, 75, 150, 90, 375, 120, 185, 225, 120, 120, 56, 120, 150, 120, 40, 150, 120, 150, 300, 400, 450, 475, 150);
  UTech : Array[0..NUT - 1] Of LongInt = (-1, -1, 5, 2, 5, -2, -2, 39, -2, -1, -1, 3, 11, 9, 5, 18, 13, 14, 12,
    21, 24, 25, 26, 23, 27, 29, 31, 38, 36, 34, 42, 45, 48, 41, 43, 52, 52, 53, 53, 58, 63, 62, 69, 51, 68, 70,
    18, 14, 9, 11, 13, 31, 21, 63, 24, 34, 45, 24, 26, 9, 25, 31, 25, 3, 31, 25, 34, 47, 59, 61, 65, 53);
  URes : Array[0..NUT - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9, 0, 8, 9, 8, 0, 0, 0, 9, 8, 8,
    0, 0, 0, 0, 9, 8, 0, 9, 0, 0, 10, 0, 0, 11, 11, 11, 11, 12, 0, 0, 12, 13,
    8, 8, 0, 0, 9, 0, 0, 11, 0, 8, 9, 0, 8, 0, 9, 0, 9, 0, 0, 9, 0, 10, 11, 13, 12, 0);
  UUpg : Array[0..NUT - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 15, 20, 19, 21, 25, 22, 21, 23, 24, 26, 33, 28, 26, 27, 29, 66, 30,
    32, 31, 67, 35, 37, 41, 36, 38, 42, -1, 40, -1, 70, 44, -1, -1, 69, -1, -1, 22, 23, 21, 19, 21, 30, 26,
    44, 33, 67, 37, 33, 26, 21, 28, 30, 28, 20, 30, 28, 34, 39, -1, -1, -1, -1);
  UFig : Array[0..NUT - 1] Of LongInt = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
    21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45,
    48, 17, 13, 49, 16, 26, 19, 40, 11, 52, 55, 20, 50, 46, 51, 53, 47, 11, 54, 21, 56, 57, 58, 59, 60, 61);
  UFlags : Array[0..NUT - 1] Of LongInt = (1, 2, 6, 128, 132, 256, 256, 0, 512, 32, 0, 0, 0, 0, 12, 0, 0, 0, 12,
    0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 4, 0, 0, 0, 0, 4, 0, 0, 0, 4, 4, 0, 0, 0, 4, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 16, 0, 0, 0, 32, 0, 0, 0, 64, 4, 4, 4, 4, 4, 4);
  { civilisation proprietaire d'une unite exclusive et unite remplacee }
  UCiv : Array[0..NUT - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    0, 0, 1, 2, 2, 3, 4, 4, 5, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 14, -1, -1, -1, -1, -1, -1);
  URepl : Array[0..NUT - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    15, 17, 13, 12, 16, 26, 19, 40, 20, 29, 31, 20, 22, 13, 21, 26, 21, 11, 26, 21, -1, -1, -1, -1, -1, -1);

  { ---- batiments et merveilles ---- }
  BF_WORLD = 1; BF_NAT = 2; BF_COAST = 4; BF_RIVER = 8; BF_CAPITAL = 16; BF_SCIPOP = 32; BF_SEAFOOD = 64;
  BF_SEAPROD = 128; BF_NOBUILD = 256;
  B_PALACE = 0; B_MONUMENT = 1; B_GRANARY = 2; B_SHRINE = 3; B_BARRACKS = 4; B_LIBRARY = 5; B_WALLS = 6;
  B_STABLE = 7; B_LIGHTHOUSE = 8; B_WATERMILL = 9; B_TEMPLE = 10; B_MARKET = 11; B_COLOSSEUM = 12;
  B_AQUEDUCT = 13; B_WORKSHOP = 14; B_UNIVERSITY = 15; B_CASTLE = 16; B_GARDEN = 17; B_HARBOR = 18;
  B_BANK = 19; B_OPERA = 20; B_ARMORY = 21; B_SCHOOL = 22; B_HOSPITAL = 23; B_FACTORY = 24; B_ARSENAL = 25;
  B_MUSEUM = 26; B_STADIUM = 27; B_STOCK = 28; B_RADIO = 29; B_AIRPORT = 30; B_MILBASE = 31; B_SHELTER = 32;
  B_NUCLEAR = 33; B_SOLAR = 34; B_LAB = 35; B_POLICE = 36; B_SPACEF = 37;
  B_FIRSTWONDER = 52; B_LASTWONDER = 88;
  B_APOLLO = 89; B_SHIP1 = 90; NSHIP = 4;
  NBLD = 94;
  BName : Array[0..NBLD - 1] Of String[26] = ('Palais', 'Monument', 'Grenier', 'Sanctuaire', 'Caserne',
    'Biblioth'#138'que', 'Remparts', #144'curie', 'Phare', 'Moulin '#133' eau', 'Temple', 'March'#130, 'Colis'#130'e',
    'Aqueduc', 'Atelier', 'Universit'#130, 'Ch'#131'teau', 'Jardin', 'Port', 'Banque', 'Op'#130'ra', 'Armurerie',
    #144'cole publique', 'H'#147'pital', 'Usine', 'Arsenal', 'Mus'#130'e', 'Stade', 'Bourse', 'Tour de radio',
    'A'#130'roport', 'Base militaire', 'Abri antia'#130'rien', 'Centrale nucl'#130'aire', 'Centrale solaire',
    'Laboratoire de recherche', 'Commissariat', 'Usine spatiale',
    'Tombeau royal', 'Salon', 'Krepost', 'Pavillon des lettr'#130's', 'Dojo', 'Fort moghol', 'Camp de yourtes',
    'Gratte-ciel', 'Bazar', 'Mur d''Ishtar',
    'Coll'#138'ge national', #144'pop'#130'e h'#130'ro'#139'que', 'Compagnie des Indes', 'Cirque Maxime',
    'Pyramides', 'Stonehenge', 'Grande Biblioth'#138'que', 'Jardins suspendus', 'Colosse', 'Grand Phare',
    'Grande Muraille', 'Notre-Dame', 'Machu Picchu', 'Taj Mahal', 'Tour Eiffel', 'Statue de la Libert'#130,
    'Big Ben', 'Broadway', 'T'#130'lescope Hubble',
    'Temple d''Art'#130'mis', 'Mausol'#130'e', 'Statue de Zeus', 'Oracle', 'Arm'#130'e de terre cuite', 'Sainte-Sophie', 'Chich'#130'n Itz'#131, 'Angkor Vat', 'Alhambra', 'Observatoire royal', 'Th'#130#131'tre du Globe', 'Kremlin', 'Cit'#130' interdite', 'Galerie des Offices', 'Porte de Brandebourg', 'Neuschwanstein', 'Christ R'#130'dempteur', 'Op'#130'ra de Sydney', 'Pentagone', 'R'#130'seau mondial', 'Station spatiale', 'Grand collisionneur', 'Programme spatial', 'Fus'#130'e porteuse', 'Propulseurs', 'Module d''habitat', 'Caisson de survie');
  BCost : Array[0..NBLD - 1] Of LongInt = (0, 40, 60, 40, 75, 75, 75, 100, 75, 75, 100, 100, 100, 100, 120, 160,
    160, 120, 120, 200, 200, 160, 300, 360, 300, 300, 350, 450, 450, 600, 450, 450, 300, 600, 600, 600, 450, 600,
    100, 200, 75, 75, 75, 160, 100, 450, 100, 75,
    125, 125, 200, 150,
    185, 185, 185, 185, 185, 185, 185, 435, 435, 625, 1250, 1250, 1250, 1250, 2250,
    185, 185, 185, 210, 220, 435, 435, 435, 435, 500, 625, 625, 625, 625, 1000, 1000, 1250, 1500, 1500, 1800, 2000, 2250, 1500, 1200, 1200, 1200, 1200);
  BUpk : Array[0..NBLD - 1] Of LongInt = (0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 0, 1, 1, 2, 3, 0, 2, 2, 0, 2, 1, 3, 2,
    3, 0, 3, 2, 3, 3, 5, 0, 1, 3, 3, 3, 3, 3,
    0, 2, 1, 1, 1, 0, 1, 3, 0, 1,
    0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  BTech : Array[0..NBLD - 1] Of LongInt = (-2, -1, 1, 1, 11, 7, 10, 13, 5, 9, 16, 17, 15, 23, 28, 22, 25, 20, 27,
    32, 33, 26, 40, 49, 41, 44, 39, 51, 47, 50, 59, 55, 55, 61, 64, 65, 58, 66,
    16, 33, 11, 7, 11, 25, 13, 47, 17, 10,
    7, 11, 32, 15,
    10, 6, 7, 14, 11, 12, 15, 20, 28, 32, 41, 47, 37, 50, 67,
    3, 10, 11, 16, 15, 20, 21, 22, 25, 29, 30, 31, 32, 33, 45, 44, 50, 56, 63, 65, 67, 72, 67, 66, 68, 70, 69);
  BFlags : Array[0..NBLD - 1] Of LongInt = (272, 0, 0, 0, 0, 32, 0, 0, 68, 8, 0, 0, 0, 0, 0, 0, 0, 0, 132, 0, 0, 0,
    32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 32, 0, 0, 0, 0, 0, 0,
    2, 2, 2, 2,
    1, 1, 1, 1, 5, 5, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 18, 18, 18, 18, 18);
  BPre : Array[0..NBLD - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 5, 6, -1, -1,
    11, -1, 4, 15, -1, 14, 16, -1, -1, 19, -1, -1, 25, -1, 24, 24, 22, -1, 24,
    -1, -1, -1, -1, -1, 6, -1, 19, -1, -1,
    5, 4, 11, 12,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 37, 37, 37, 37, 37);
  BRes : Array[0..NBLD - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    10, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0, 0, 0, 12,
    0, 0, 0, 0, 0, 0, 9, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  BCiv : Array[0..NBLD - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    1, 3, 6, 7, 8, 9, 10, 11, 12, 13,
    -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1);
  BRepl : Array[0..NBLD - 1] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    10, 20, 4, 5, 4, 16, 7, 28, 11, 6,
    -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1);
  { effets : nourriture, production, or, science, culture, foi, bonheur }
  BYield : Array[0..NBLD - 1, 0..6] Of LongInt = (
    (0, 3, 3, 3, 1, 0, 0), (0, 0, 0, 0, 2, 0, 0), (2, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 1, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 1, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 1, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (2, 1, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 2, 1), (0, 0, 2, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 3), (0, 0, 0, 0, 0, 0, 0), (0, 2, 0, 0, 0, 0, 0), (0, 0, 0, 2, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 1, 0, 1), (0, 0, 0, 0, 0, 0, 0), (0, 0, 2, 0, 0, 0, 0),
    (0, 0, 0, 0, 3, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 3, 0, 0, 0), (5, 0, 0, 0, 0, 0, 0),
    (0, 4, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 5, 0, 0), (0, 0, 0, 0, 0, 0, 4),
    (0, 0, 3, 0, 0, 0, 0), (0, 0, 0, 0, 3, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 5, 0, 0, 0, 0, 0), (0, 5, 0, 0, 0, 0, 0), (0, 0, 0, 4, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 2), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 2, 2), (0, 0, 0, 0, 5, 0, 0), (0, 0, 0, 0, 1, 0, 0), (0, 0, 2, 1, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 2, 0, 0), (0, 2, 0, 0, 0, 0, 0), (0, 2, 4, 0, 0, 0, 0),
    (0, 0, 2, 0, 0, 0, 1), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 3, 0, 0, 0), (0, 0, 0, 0, 1, 0, 0), (0, 0, 4, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 5),
    (0, 2, 0, 0, 2, 0, 0), (0, 0, 0, 0, 1, 5, 0), (0, 0, 0, 3, 1, 0, 0), (6, 0, 0, 0, 1, 0, 0),
    (0, 0, 3, 0, 1, 0, 0), (1, 0, 0, 0, 1, 0, 0), (0, 0, 0, 0, 1, 0, 0), (0, 0, 0, 0, 1, 0, 10),
    (0, 0, 4, 0, 1, 0, 0), (0, 0, 0, 0, 2, 0, 4), (0, 0, 0, 0, 2, 0, 4), (0, 5, 0, 0, 2, 0, 0),
    (0, 0, 4, 0, 2, 0, 0), (0, 0, 0, 0, 6, 0, 0), (0, 0, 0, 6, 2, 0, 0),
    (2, 0, 0, 0, 1, 1, 1), (0, 0, 2, 0, 2, 1, 0), (0, 1, 0, 0, 1, 0, 1), (0, 0, 0, 2, 3, 0, 0), (0, 2, 0, 0, 1, 0, 0), (0, 0, 0, 0, 2, 4, 2), (0, 0, 0, 0, 2, 0, 3), (3, 0, 0, 1, 1, 0, 0), (0, 0, 0, 0, 1, 0, 2), (0, 0, 0, 4, 1, 0, 0), (0, 0, 0, 0, 3, 0, 2), (0, 0, 0, 0, 1, 0, 0), (0, 0, 5, 0, 1, 0, 2), (0, 0, 0, 0, 5, 0, 0), (0, 2, 0, 0, 1, 0, 0), (0, 0, 4, 0, 2, 0, 2), (0, 0, 0, 0, 5, 0, 2), (0, 0, 0, 0, 6, 0, 1), (0, 0, 0, 0, 1, 0, 0), (0, 0, 4, 4, 2, 0, 0), (0, 4, 0, 5, 2, 0, 0), (0, 0, 0, 8, 2, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0));
  { pourcentages : production, or, science, culture ; defense (dixiemes), points de vie, experience }
  BPct : Array[0..NBLD - 1, 0..6] Of LongInt = (
    (0, 0, 0, 0, 25, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 15), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 50, 50, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 25, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (10, 0, 0, 0, 0, 0, 0), (0, 0, 33, 0, 0, 0, 0),
    (0, 0, 0, 0, 75, 25, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 25, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 15), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (25, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 90, 25, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 25, 0, 0, 0, 0, 0), (0, 0, 0, 33, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 120, 25, 0),
    (0, 0, 0, 0, 0, 0, 0), (15, 0, 0, 0, 0, 0, 0), (15, 0, 0, 0, 0, 0, 0), (0, 0, 50, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 20, 0, 15), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 25), (0, 0, 0, 0, 75, 25, 0), (0, 0, 0, 0, 0, 0, 0), (0, 33, 0, 0, 0, 0, 0),
    (0, 25, 0, 0, 0, 0, 0), (0, 0, 0, 0, 60, 100, 0),
    (0, 0, 50, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 15), (0, 15, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 50, 50, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 25, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 50, 0, 0, 0, 0),
    (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 10, 0, 15), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 20, 25, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 25, 0, 15), (0, 0, 15, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 50, 50, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 15, 0, 0, 0), (0, 0, 0, 0, 0, 0, 25), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 30, 0, 30), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 25, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 0, 0));
  BIDX_FOOD = 0; BIDX_PROD = 1; BIDX_GOLD = 2; BIDX_SCI = 3; BIDX_CULT = 4; BIDX_FAITH = 5; BIDX_HAPPY = 6;
  BPC_PROD = 0; BPC_GOLD = 1; BPC_SCI = 2; BPC_CULT = 3; BPC_DEF = 4; BPC_HP = 5; BPC_XP = 6;

  { ---- civilisations ---- }
  NCIV = 15;
  CivName : Array[0..NCIV - 1] Of String[12] = ('Rome', #144'gypte', 'Gr'#138'ce', 'France', 'Allemagne',
    'Angleterre', 'Russie', 'Chine', 'Japon', 'Inde', 'Mongolie', #144'tats-Unis', 'Arabie', 'Babylone', 'Espagne');
  CivAdj : Array[0..NCIV - 1] Of String[12] = ('romain', #130'gyptien', 'grec', 'fran'#135'ais', 'allemand',
    'anglais', 'russe', 'chinois', 'japonais', 'indien', 'mongol', 'am'#130'ricain', 'arabe', 'babylonien',
    'espagnol');
  CivLeader : Array[0..NCIV - 1] Of String[20] = ('Auguste', 'Rams'#138's II', 'Alexandre', 'Napol'#130'on',
    'Bismarck', #144'lisabeth I'#138're', 'Catherine II', 'Wu Zetian', 'Oda Nobunaga', 'Gandhi', 'Gengis Khan',
    'George Washington', 'Haroun al-Rachid', 'Nabuchodonosor II', 'Isabelle');
  CivC1 : Array[0..NCIV - 1] Of LongInt = (19, 16, 21, 18, 15, 17, 24, 22, 2, 20, 23, 12, 9, 5, 25);
  CivC2 : Array[0..NCIV - 1] Of LongInt = (16, 18, 2, 2, 0, 2, 0, 2, 17, 22, 16, 2, 2, 18, 16);
  CivAbil : Array[0..NCIV - 1] Of String[26] = ('Routes de l''Empire', 'B'#131'tisseurs du Nil',
    'Ligue hell'#130'nique', 'Rayonnement des arts', 'Discipline prussienne', 'Ma'#140'tresse des mers',
    'Immensit'#130' russe', 'Art de la guerre', 'Voie du guerrier', 'Multitude', 'Cavaliers des steppes',
    'Fronti'#138're sans fin', 'Route des caravanes', 'Savoir de Sumer', 'Conqu'#136'te du Nouveau Monde');
  CivAbilT : Array[0..NCIV - 1] Of String[90] = (
    '+20% de production des b'#131'timents dans les villes reli'#130'es '#133' la capitale.',
    '+25% de production pour les merveilles.',
    'L''influence aupr'#138's des cit'#130's-'#144'tats baisse deux fois moins vite.',
    '+25% de culture dans les villes jusqu'#133' l'''#138're industrielle.',
    '-25% d''entretien des unit'#130's ; un campement barbare d'#130'truit peut rallier ses guerriers.',
    '+1 d'#130'placement et +1 vision pour les navires.',
    'Ressources strat'#130'giques doubl'#130'es ; +1 production sur ces cases.',
    '+15% de force pour les unit'#130's terrestres pr'#138's d''une ville amie.',
    'Les unit'#130's bless'#130'es combattent '#133' pleine force.',
    'Moiti'#130' moins de m'#130'contentement d'#150' '#133' la population.',
    '+1 d'#130'placement pour les unit'#130's mont'#130'es.',
    '+1 vision pour toutes les unit'#130's ; achat de cases moins cher.',
    '+2 or par route commerciale ; les luxes donnent +1 bonheur.',
    'Un savant offert avec l'''#130'criture ; +10% de science.',
    'Or et culture doubl'#130's pour la d'#130'couverte des merveilles naturelles.');
  { personnalite de l'IA : agressivite, expansion, science, merveilles (0 a 10) }
  CivAI : Array[0..NCIV - 1, 0..3] Of LongInt = (
    (7, 7, 5, 6), (4, 5, 5, 10), (6, 5, 6, 5), (6, 6, 5, 7), (8, 6, 6, 4), (6, 7, 6, 5), (6, 8, 5, 5),
    (7, 6, 7, 5), (9, 5, 4, 4), (2, 6, 7, 7), (10, 6, 3, 3), (5, 9, 6, 5), (5, 7, 6, 6), (4, 5, 10, 6),
    (7, 8, 4, 5));
  NCITYN = 12;
  CityNames : Array[0..NCIV * NCITYN - 1] Of String[18] = (
    'Rome', 'Antium', 'Cumes', 'N'#130'apolis', 'Ravenne', 'Arretium', 'Mediolanum', 'Arpinum', 'Circei', 'Setia',
    'Satricum', 'Ostie',
    'Th'#138'bes', 'Memphis', 'H'#130'liopolis', #144'l'#130'phantine', 'Alexandrie', 'Pi-Rams'#138's', 'Gizeh',
    'Abydos', 'Akhetaton', 'Edfou', 'Sa'#139's', 'Bubastis',
    'Ath'#138'nes', 'Sparte', 'Corinthe', 'Argos', 'Cnossos', 'Myc'#138'nes', 'Pharsale', #144'ph'#138'se',
    'Halicarnasse', 'Rhodes', #144'r'#130'trie', 'Pergame',
    'Paris', 'Orl'#130'ans', 'Lyon', 'Troyes', 'Tours', 'Marseille', 'Chartres', 'Avignon', 'Rouen', 'Grenoble',
    'Dijon', 'Amiens',
    'Berlin', 'Hambourg', 'Munich', 'Cologne', 'Francfort', 'Essen', 'Dortmund', 'Stuttgart', 'D'#129'sseldorf',
    'Br'#136'me', 'Hanovre', 'Leipzig',
    'Londres', 'York', 'Nottingham', 'Hastings', 'Canterbury', 'Coventry', 'Warwick', 'Newcastle', 'Oxford',
    'Liverpool', 'Douvres', 'Brighton',
    'Moscou', 'Saint-P'#130'tersbourg', 'Novgorod', 'Kazan', 'Smolensk', 'Vladimir', 'Iaroslavl', 'Rostov', 'Tver',
    'Pskov', 'Toula', 'Samara',
    'P'#130'kin', 'Shanghai', 'Canton', 'Nankin', 'Xi''an', 'Chengdu', 'Hangzhou', 'Luoyang', 'Kaifeng', 'Wuhan',
    'Suzhou', 'Harbin',
    'Kyoto', 'Osaka', 'Tokyo', 'Satsuma', 'Kagoshima', 'Nara', 'Nagoya', 'Sendai', 'Kamakura', 'Hiroshima',
    'Nagasaki', 'Sapporo',
    'Delhi', 'Bombay', 'Vijayanagara', 'Pataliputra', 'Varanasi', 'Agra', 'Calcutta', 'Lahore', 'Bangalore',
    'Hyderabad', 'Madurai', 'Ahmedabad',
    'Karakorum', 'Beshbalik', 'Turfan', 'Hami', 'Khovd', 'Ulaangom', 'Kharkhorin', 'Uliastai', 'Darkhan',
    'Erdenet', 'Choibalsan', 'Alta'#139,
    'Washington', 'New York', 'Boston', 'Philadelphie', 'Atlanta', 'Chicago', 'Seattle', 'San Francisco',
    'Los Angeles', 'Houston', 'Denver', 'Baltimore',
    'La Mecque', 'M'#130'dine', 'Damas', 'Bagdad', 'Bassora', 'Mossoul', 'Koufa', 'Alep', 'Djeddah', 'Ta'#137'f',
    'Sanaa', 'Riyad',
    'Babylone', 'Akkad', 'Dur-Kurigalzu', 'Nippur', 'Borsippa', 'Sippar', 'Opis', 'Mari', 'Shushan', 'Eshnunna',
    'Ellasar', 'Erech',
    'Madrid', 'S'#130'ville', 'Cordoue', 'Tol'#138'de', 'Barcelone', 'Valence', 'Saragosse', 'Grenade',
    'Salamanque', 'Burgos', 'Bilbao', 'Cadix');

  { ---- cites-Etats ---- }
  NCSN = 24;
  CS_MARIT = 0; CS_MILIT = 1; CS_CULT = 2; CS_MERC = 3; CS_RELIG = 4;
  CSName : Array[0..NCSN - 1] Of String[12] = ('Venise', 'Gen'#138've', 'Zanzibar', 'Tombouctou', 'Samarcande',
    'Sidon', 'Ur', 'Kaboul', 'Byblos', 'Lhassa', 'Florence', 'Monaco', 'Bruxelles', 'Varsovie', 'Riga', 'Quito',
    'Cuzco', 'Malacca', 'Bucarest', 'Hano'#139, 'Singapour', 'Belgrade', 'Mombasa', 'Kiev');
  CSType : Array[0..NCSN - 1] Of LongInt = (3, 2, 0, 3, 3, 0, 4, 1, 2, 4, 2, 0, 3, 1, 0, 4, 1, 3, 1, 2, 0, 1, 0, 4);
  CSTypeName : Array[0..4] Of String[12] = ('maritime', 'militariste', 'culturelle', 'mercantile', 'religieuse');
  CSC1 : Array[0..4] Of LongInt = (11, 23, 19, 16, 2);
  CSC2 : Array[0..4] Of LongInt = (2, 0, 2, 0, 16);

  { ---- promotions ---- }
  NPROMO = 16;
  PR_DRILL1 = 0; PR_DRILL2 = 1; PR_DRILL3 = 2; PR_SHOCK1 = 3; PR_SHOCK2 = 4; PR_SHOCK3 = 5; PR_SIEGE = 6;
  PR_MARCH = 7; PR_MEDIC = 8; PR_COVER = 9; PR_RANGE = 10; PR_MULTI = 11; PR_MOBIL = 12; PR_ACCUR = 13;
  PR_AMBUSH = 14; PR_HEAL = 15;
  PromoName : Array[0..NPROMO - 1] Of String[22] = ('Exercice I', 'Exercice II', 'Exercice III',
    'Escarmouche I', 'Escarmouche II', 'Escarmouche III', 'Si'#138'ge', 'Marche forc'#130'e', 'M'#130'decin',
    'Couverture', 'Port'#130'e', 'Tir multiple', 'Mobilit'#130, 'Pr'#130'cision', 'Embuscade', 'Soins');
  PromoText : Array[0..NPROMO - 1] Of String[44] = ('+15% en terrain d'#130'couvert',
    '+15% en terrain d'#130'couvert', '+15% en terrain d'#130'couvert', '+15% en terrain accident'#130,
    '+15% en terrain accident'#130, '+15% en terrain accident'#130, '+30% contre les villes',
    'Gu'#130'rit m'#136'me en se d'#130'pla'#135'ant', 'Soigne les unit'#130's voisines',
    '+33% de d'#130'fense contre les tirs', '+1 de port'#130'e', 'Deux attaques par tour',
    '+1 d'#130'placement', '+15% de tir sur terrain d'#130'couvert', '+25% contre les blind'#130's',
    'Gu'#130'rison rapide');
  PromoPre : Array[0..NPROMO - 1] Of LongInt = (-1, 0, 1, -1, 3, 4, -1, 1, -1, -1, 13, 10, 4, -1, 2, -1);
  { classes admises : bit par classe d'unite }
  PromoCls : Array[0..NPROMO - 1] Of LongInt = ($AF4, $AF4, $AF4, $AF4, $AF4, $AF4, $FFE, $AF4, $AF4, $AF4,
    $528, $528, $FFE, $528, $AF4, $FFE);
  XpLevel : Array[0..9] Of LongInt = (10, 30, 60, 100, 150, 210, 280, 360, 450, 550);

  { ---- difficultes et vitesses ---- }
  NDIFF = 8;
  DiffName : Array[0..NDIFF - 1] Of String[18] = ('Colon', 'Chef tribal', 'Seigneur de guerre', 'Prince', 'Roi',
    'Empereur', 'Immortel', 'Divinit'#130);
  DiffHappy : Array[0..NDIFF - 1] Of LongInt = (15, 12, 11, 9, 9, 9, 9, 9);
  DiffAICost : Array[0..NDIFF - 1] Of LongInt = (160, 140, 120, 100, 90, 85, 75, 60);
  DiffPlCost : Array[0..NDIFF - 1] Of LongInt = (60, 75, 90, 100, 100, 100, 100, 100);
  DiffAIUnits : Array[0..NDIFF - 1] Of LongInt = (0, 0, 0, 0, 1, 2, 3, 4);
  NSPEED = 4;
  SpeedName : Array[0..NSPEED - 1] Of String[10] = ('Rapide', 'Standard', #144'pique', 'Marathon');
  SpeedTurns : Array[0..NSPEED - 1] Of LongInt = (330, 500, 750, 1500);
  SpeedPct : Array[0..NSPEED - 1] Of LongInt = (67, 100, 150, 300);

  { ---- cartes ---- }
  NSIZE = 6;
  SizeName : Array[0..NSIZE - 1] Of String[10] = ('Duel', 'Minuscule', 'Petite', 'Standard', 'Grande', 'Immense');
  SizeW : Array[0..NSIZE - 1] Of LongInt = (40, 56, 66, 80, 104, 128);
  SizeH : Array[0..NSIZE - 1] Of LongInt = (24, 36, 42, 52, 64, 80);
  SizeCiv : Array[0..NSIZE - 1] Of LongInt = (2, 4, 6, 8, 10, 12);
  SizeCS : Array[0..NSIZE - 1] Of LongInt = (4, 8, 12, 16, 20, 24);
  NWORLD = 7;
  W_PANGAEA = 0; W_CONTINENTS = 1; W_ARCHIPEL = 2; W_EARTH = 3; W_ISLANDS = 4; W_LAKES = 5; W_FRACTAL = 6;
  WorldName : Array[0..NWORLD - 1] Of String[12] = ('Pang'#130'e', 'Continents', 'Archipel', 'Terre',
    #142'les', 'Lacs', 'Fractal');

  { ---- calendrier : (tours, mois par tour) en vitesse standard ---- }
  CalTurns : Array[0..6] Of LongInt = (75, 60, 50, 50, 60, 105, 100);
  CalMonths : Array[0..6] Of LongInt = (480, 300, 240, 60, 24, 12, 9);

{ ==================================================================== }
{ Partie 5 bis : tables de la culture, de la religion, des personnages  }
{ illustres, du commerce et du Congres mondial                          }
{ ==================================================================== }
{ Les effets des politiques, des principes d'ideologie et des croyances
  sont decrits par des couples (effet, valeur) : la somme des effets
  adoptes par un joueur est gardee dans P3[P].Eff (RecalcEff) et lue par
  les calculs du jeu (rendements des villes, bonheur, combat, entretien,
  tourisme...). Les effets immediats (ouvrier offert, age d'or,
  personnage illustre, technologie) ont un code a partir de 100. }

Const
  EF_CULT = 0; EF_CULTCAP = 1; EF_PROD = 2; EF_GOLD = 3; EF_SCI = 4; EF_FAITH = 5; EF_FOOD = 6; EF_FOODCAP = 7;
  EF_HAPPY = 8; EF_HAPPYC = 9; EF_PPROD = 10; EF_PGOLD = 11; EF_PSCI = 12; EF_PCULT = 13; EF_PFAITH = 14;
  EF_PFOOD = 15; EF_PWOND = 16; EF_PUNIT = 17; EF_PBLD = 18; EF_UPKEEP = 19; EF_XP = 20; EF_COMBAT = 21;
  EF_GA = 22; EF_TOUR = 23; EF_GP = 24; EF_TRADE = 25; EF_BORDER = 26; EF_POLC = 27; EF_CSINF = 28;
  EF_UNHAP = 29; EF_SPEC = 30; EF_BUY = 31; EF_DEFC = 32; EF_WORK = 33; EF_PSET = 34; EF_GWORK = 35;
  EF_KILL = 36; EF_ROUTES = 37; EF_NAVAL = 38; EF_CAPSCI = 39; EF_GARR = 40; EF_GOLDKILL = 41; EF_TOURW = 42;
  EF_RELSP = 43; EF_CSHAP = 44; EF_COASTP = 45; EF_HAPLUX = 46; EF_UPGR = 47; EF_BARBC = 48;
  NEFF = 49;
  EI_FREEPOL = 100; EI_WORKER = 101; EI_GA = 102; EI_GP = 103; EI_TECH = 104;

  { ---- politiques sociales : 9 branches de 7 (ouverture, 5 politiques,
    achevement) ---- }
  NBR = 9; NPB = 7; NPOL = 63;
  BR_TRAD = 0; BR_LIB = 1; BR_HON = 2; BR_PIETY = 3; BR_PATRON = 4; BR_AESTH = 5; BR_COMM = 6; BR_EXPLO = 7;
  BR_RATIO = 8;
  BrName : Array[0..NBR - 1] Of String[12] = ('Tradition', 'Libert'#130, 'Honneur', 'Pi'#130't'#130, 'M'#130'c'#130'nat',
    'Esth'#130'tique', 'Commerce', 'Exploration', 'Rationalisme');
  BrEra : Array[0..NBR - 1] Of LongInt = (0, 0, 0, 1, 2, 2, 2, 3, 3);
  BrText : Array[0..NBR - 1] Of String[70] = (
    'Petit empire, grande capitale : culture et croissance.',
    'Expansion rapide : colons, ouvriers, production des villes.',
    'La gloire des armes : combat, exp'#130'rience, butin des victoires.',
    'La foi au coeur de l'''#144'tat : foi, bonheur, temples.',
    'Amiti'#130' des cit'#130's-'#144'tats : influence et alliances.',
    'Les arts et le tourisme : chefs-d''oeuvre, culture, '#131'ges d''or.',
    'L''or et les routes commerciales : march'#130's, achats, luxes.',
    'La mer et les terres lointaines : navires, colonies, tr'#130'sors.',
    'La science avant tout : savants, universit'#130's, d'#130'couvertes.');
  PolName : Array[0..NPOL - 1] Of String[24] = (
    'Tradition', 'Aristocratie', 'Lois anciennes', 'Oligarchie', 'Monarchie', #144'lite fonci'#138're', 'Tradition accomplie',
    'Libert'#130, 'Collectivisme', 'Citoyennet'#130, 'R'#130'publique', 'Repr'#130'sentation', 'M'#130'ritocratie', 'Libert'#130' accomplie',
    'Honneur', 'Code du guerrier', 'Discipline', 'Caste militaire', 'Arm'#130'e de m'#130'tier', 'Tradition militaire',
    'Honneur accompli',
    'Pi'#130't'#130, 'Religion organis'#130'e', 'Mandat du ciel', 'Th'#130'ocratie', 'R'#130'forme', 'Libert'#130' de culte', 'Pi'#130't'#130' accomplie',
    'M'#130'c'#130'nat', 'Philanthropie', 'Salons lettr'#130's', #144'changes savants', 'Influence culturelle', 'H'#130'g'#130'monie marchande',
    'M'#130'c'#130'nat accompli',
    'Esth'#130'tique', 'Fraternit'#130' des arts', 'Centres culturels', 'Beaux-arts', 'Age florissant', 'Age d''or des arts',
    'Esth'#130'tique accomplie',
    'Commerce', 'Guildes marchandes', 'Mercantilisme', 'Protectionnisme', 'Entrepreneurs', 'Marine marchande',
    'Commerce accompli',
    'Exploration', 'Exp'#130'ditions maritimes', 'Colonies', 'Grande navigation', 'Tr'#130'sors enfouis', 'Cartographie',
    'Exploration accomplie',
    'Rationalisme', 'La'#139'cit'#130, 'Humanisme', 'Libre pens'#130'e', 'R'#130'volution scientifique', 'Souverainet'#130' du savoir',
    'Rationalisme accompli');
  PolText : Array[0..NPOL - 1] Of String[64] = (
    '+3 culture dans la capitale ; fronti'#138'res +25 % plus rapides',
    '+15 % de production pour les merveilles ; +2 bonheur',
    '+1 culture par ville ; +1 bonheur',
    'Garnisons : -20 % d''entretien ; villes +25 % en d'#130'fense',
    '+1 or par ville ; +2 bonheur',
    '+2 nourriture dans la capitale ; +10 % de croissance',
    '+15 % de croissance ; +1 nourriture par ville',
    '+1 culture par ville ; colons +15 % plus vite',
    'Colons +35 % plus vite ; +1 nourriture par ville',
    'Un ouvrier offert ; ouvriers +25 % plus rapides',
    '+1 production par ville ; b'#131'timents +5 %',
    'Politiques -15 % moins ch'#138'res ; '#131'ge d''or de 5 tours',
    '+1 bonheur par ville ; -5 % de m'#130'contentement',
    'Un personnage illustre offert ; +10 % de points',
    'Culture pour chaque ennemi tu'#130' ; +33 % contre les barbares',
    'Unit'#130's militaires +15 % plus vite ; +5 % au combat',
    '+10 % de force au combat ; +10 % d''exp'#130'rience',
    'Unit'#130' en garnison : +1 bonheur et +1 culture',
    'Am'#130'lioration des unit'#130's -33 % ; entretien -15 %',
    'Exp'#130'rience +50 %',
    'Or pour chaque ennemi tu'#130' ; +5 % au combat',
    '+1 foi par ville ; +10 % de foi',
    '+1 foi par ville ; +1 bonheur',
    '+25 % de foi ; +2 bonheur',
    '+1 or par ville ; +5 % d''or',
    '+1 culture par ville ; pression religieuse +25 %',
    '+10 % de culture ; +1 foi par ville',
    '+20 % de foi ; un proph'#138'te illustre offert',
    'Influence aupr'#138's des cit'#130's-'#144'tats +25 %',
    'Dons aux cit'#130's-'#144'tats +25 % d''influence',
    '+3 culture dans la capitale ; influence +10 %',
    '+1 science par ville ; influence +10 %',
    'Influence +15 % ; +1 bonheur',
    '+1 bonheur par cit'#130'-'#144'tat alli'#130'e',
    '+10 % de points de personnages ; influence +10 %',
    '+15 % de points de personnages ; +5 % de culture',
    '+1 culture par chef-d''oeuvre',
    '+3 culture dans la capitale ; +10 % de culture',
    '+10 % de tourisme ; +1 bonheur',
    '+1 tourisme par merveille du monde',
    'Ages d''or +50 % plus longs',
    'Un '#130'crivain illustre offert ; +15 % de tourisme',
    '+10 % d''or',
    '+2 or par route commerciale',
    'Achats -25 % moins chers',
    '+1 bonheur par ressource de luxe',
    '+10 % de points de personnages ; +10 % d''or',
    '+1 route commerciale ; +1 or par route',
    '+1 or par route ; +15 % d''or',
    'Navires : +1 d'#130'placement et +1 vision',
    '+1 production dans les villes c'#147'ti'#138'res',
    'Colons +15 % plus vite ; +1 culture par ville',
    '+1 route commerciale',
    '+10 % de tourisme ; +1 or par ville',
    '+10 % de points de personnages',
    '+15 % de tourisme ; +1 route commerciale',
    '+10 % de science',
    '+2 science par sp'#130'cialiste',
    '+2 bonheur ; +5 % de science',
    '+1 science par ville ; +5 % de science',
    '+25 % de science dans la capitale',
    '+10 % de science',
    'Une technologie offerte ; +5 % de science');
  PolE1 : Array[0..NPOL - 1] Of LongInt = (
    EF_CULTCAP, EF_PWOND, EF_CULT, EF_UPKEEP, EF_GOLD, EF_FOODCAP, EF_PFOOD,
    EF_CULT, EF_PSET, EI_WORKER, EF_PROD, EF_POLC, EF_HAPPYC, EI_GP,
    EF_KILL, EF_PUNIT, EF_COMBAT, EF_GARR, EF_UPGR, EF_XP, EF_GOLDKILL,
    EF_FAITH, EF_FAITH, EF_PFAITH, EF_GOLD, EF_CULT, EF_PCULT, EF_PFAITH,
    EF_CSINF, EF_CSINF, EF_CULTCAP, EF_SCI, EF_CSINF, EF_CSHAP, EF_GP,
    EF_GP, EF_GWORK, EF_CULTCAP, EF_TOUR, EF_TOURW, EF_GA, EI_GP,
    EF_PGOLD, EF_TRADE, EF_BUY, EF_HAPLUX, EF_GP, EF_ROUTES, EF_TRADE,
    EF_NAVAL, EF_COASTP, EF_PSET, EF_ROUTES, EF_TOUR, EF_GP, EF_TOUR,
    EF_PSCI, EF_SPEC, EF_HAPPY, EF_SCI, EF_CAPSCI, EF_PSCI, EI_TECH);
  PolV1 : Array[0..NPOL - 1] Of LongInt = (
    3, 15, 1, 20, 1, 2, 15,
    1, 35, 1, 1, 15, 1, 9,
    50, 15, 10, 1, 33, 50, 100,
    1, 1, 25, 1, 1, 10, 20,
    25, 25, 3, 1, 15, 1, 10,
    15, 1, 3, 10, 1, 50, 4,
    10, 2, 25, 1, 10, 1, 1,
    1, 1, 15, 1, 10, 10, 15,
    10, 2, 2, 1, 25, 10, 1);
  PolE2 : Array[0..NPOL - 1] Of LongInt = (
    EF_BORDER, EF_HAPPY, EF_HAPPY, EF_DEFC, EF_HAPPY, EF_PFOOD, EF_FOOD,
    EF_PSET, EF_FOOD, EF_WORK, EF_PBLD, EI_GA, EF_UNHAP, EF_GP,
    EF_BARBC, EF_COMBAT, EF_XP, -1, EF_UPKEEP, -1, EF_COMBAT,
    EF_PFAITH, EF_HAPPY, EF_HAPPY, EF_PGOLD, EF_RELSP, EF_FAITH, EI_GP,
    -1, -1, EF_CSINF, EF_CSINF, EF_HAPPY, -1, EF_CSINF,
    EF_PCULT, -1, EF_PCULT, EF_HAPPY, -1, -1, EF_TOUR,
    -1, -1, -1, -1, EF_PGOLD, EF_TRADE, EF_PGOLD,
    -1, -1, EF_CULT, -1, EF_GOLD, -1, EF_ROUTES,
    -1, -1, EF_PSCI, EF_PSCI, -1, -1, EF_PSCI);
  PolV2 : Array[0..NPOL - 1] Of LongInt = (
    25, 2, 1, 25, 2, 10, 1,
    15, 1, 25, 5, 5, 5, 10,
    33, 5, 10, 0, 15, 0, 5,
    10, 1, 2, 5, 25, 1, 8,
    0, 0, 10, 10, 1, 0, 10,
    5, 0, 10, 1, 0, 0, 15,
    0, 0, 0, 0, 10, 1, 15,
    0, 0, 1, 0, 1, 0, 1,
    0, 0, 5, 5, 0, 0, 5);

  { ---- ideologies (ere industrielle) : 12 principes chacune, 5 de
    niveau 1, 4 de niveau 2, 3 de niveau 3 ---- }
  NIDEO = 3; NTEN = 12;
  IdeoName : Array[0..NIDEO - 1] Of String[12] = ('D'#130'mocratie', 'Ordre', 'Autocratie');
  IdeoText : Array[0..NIDEO - 1] Of String[70] = (
    'Le peuple souverain : tourisme, science, commerce et cr'#130'ativit'#130'.',
    'L'''#144'tat b'#131'tisseur : production, croissance et grands projets.',
    'La nation en armes : combat, industrie de guerre et grandeur.');
  TenLvl : Array[0..NTEN - 1] Of LongInt = (1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3);
  TenName : Array[0..NIDEO * NTEN - 1] Of String[26] = (
    'Cr'#130'ativit'#130, 'Ing'#130'nieurs civils', #144'conomie de march'#130, 'Avant-garde', 'Volontaires',
    'Banlieues', 'Libre entreprise', 'M'#130'dias', 'Arsenal de la d'#130'mocratie',
    'Culture de masse', 'Soci'#130't'#130' du savoir', 'Concert des nations',
    'H'#130'ros du peuple', 'Planification', 'Fraternit'#130' ouvri'#138're', 'Jeunesse pionni'#138're', 'R'#130'alisme socialiste',
    #144'lectrification', 'Collectivisation', 'Universit'#130's du peuple', 'Patriotisme',
    'Plan quinquennal', 'Conqu'#136'te spatiale', 'R'#130'volution culturelle',
    #144'lite militaire', 'Industrie lourde', 'Culte du chef', 'Mobilisation', 'Police d'''#144'tat',
    'Guerre '#130'clair', 'Industrie de guerre', 'Futurisme', 'Gloire nationale',
    'Guerre totale', 'Empire', 'Grandeur nationale');
  TenText : Array[0..NIDEO * NTEN - 1] Of String[60] = (
    '+15 % de tourisme ; +5 % de culture', 'B'#131'timents +15 % plus vite', '+10 % d''or ; +2 bonheur',
    '+25 % de points de personnages', 'Unit'#130's +10 % plus vite ; +5 % au combat',
    '+1 nourriture et +1 bonheur par ville', 'Achats -25 % ; +2 or par route', '+25 % de tourisme',
    'Unit'#130's +15 % plus vite ; influence +20 %',
    '+34 % de tourisme', '+15 % de science', 'Influence +30 % ; +3 bonheur',
    '+15 % de points de personnages ; +5 % de production', '+10 % de production', '+1 bonheur par ville',
    '+10 % de science', '+15 % de culture',
    '+2 science par ville', '+25 % de croissance', '+2 science par sp'#130'cialiste ; +5 % de science',
    'Villes +50 % en d'#130'fense ; +5 % au combat',
    '+20 % de production', 'Merveilles et projets +33 %', '+34 % de tourisme ; +2 bonheur',
    'Exp'#130'rience +50 %', 'Unit'#130's +25 % plus vite', '+1 bonheur par ville ; villes +25 % en d'#130'fense',
    'Entretien des unit'#130's -33 %', '-15 % de m'#130'contentement',
    '+10 % de force au combat', '+10 % de production ; unit'#130's +10 % plus vite', '+25 % de tourisme',
    'Or et culture pour chaque ennemi tu'#130,
    '+15 % au combat ; unit'#130's +15 % plus vite', 'Influence +30 % ; +10 % d''or', '+34 % de tourisme ; +10 % de production');
  TenE1 : Array[0..NIDEO * NTEN - 1] Of LongInt = (
    EF_TOUR, EF_PBLD, EF_PGOLD, EF_GP, EF_PUNIT, EF_FOOD, EF_BUY, EF_TOUR, EF_PUNIT, EF_TOUR, EF_PSCI, EF_CSINF,
    EF_GP, EF_PPROD, EF_HAPPYC, EF_PSCI, EF_PCULT, EF_SCI, EF_PFOOD, EF_SPEC, EF_DEFC, EF_PPROD, EF_PWOND, EF_TOUR,
    EF_XP, EF_PUNIT, EF_HAPPYC, EF_UPKEEP, EF_UNHAP, EF_COMBAT, EF_PPROD, EF_TOUR, EF_GOLDKILL, EF_COMBAT, EF_CSINF, EF_TOUR);
  TenV1 : Array[0..NIDEO * NTEN - 1] Of LongInt = (
    15, 15, 10, 25, 10, 1, 25, 25, 15, 34, 15, 30,
    15, 10, 1, 10, 15, 2, 25, 2, 50, 20, 33, 34,
    50, 25, 1, 33, 15, 10, 10, 25, 100, 15, 30, 34);
  TenE2 : Array[0..NIDEO * NTEN - 1] Of LongInt = (
    EF_PCULT, -1, EF_HAPPY, -1, EF_COMBAT, EF_HAPPYC, EF_TRADE, -1, EF_CSINF, -1, -1, EF_HAPPY,
    EF_PPROD, -1, -1, -1, -1, -1, -1, EF_PSCI, EF_COMBAT, -1, -1, EF_HAPPY,
    -1, -1, EF_DEFC, -1, -1, -1, EF_PUNIT, -1, EF_KILL, EF_PUNIT, EF_PGOLD, EF_PPROD);
  TenV2 : Array[0..NIDEO * NTEN - 1] Of LongInt = (
    5, 0, 2, 0, 5, 1, 2, 0, 20, 0, 0, 3,
    5, 0, 0, 0, 0, 0, 0, 5, 5, 0, 0, 2,
    0, 0, 25, 0, 0, 0, 10, 0, 100, 15, 10, 10);

  { ---- religion : noms, croyances ---- }
  NRELN = 12; NRELMAX = 8;
  RelName : Array[0..NRELN - 1] Of String[16] = ('Christianisme', 'Islam', 'Bouddhisme', 'Hindouisme', 'Juda'#139'sme',
    'Tao'#139'sme', 'Confucianisme', 'Shinto'#139'sme', 'Zoroastrisme', 'Tengrisme', 'Sikhisme', 'Ja'#139'nisme');
  { religion preferee de chaque civilisation (ordre des civilisations) }
  CivRel : Array[0..NCIV - 1] Of LongInt = (0, 8, 0, 0, 0, 0, 0, 5, 7, 3, 9, 0, 1, 8, 0);
  { croyances : 0..13 pantheon, 14..19 fondateur, 20..27 fidele, 28..32 renforcement }
  BL_PANTH = 0; BL_FOUND = 1; BL_FOLLOW = 2; BL_ENH = 3;
  NBEL = 33;
  BelKind : Array[0..NBEL - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3);
  BelName : Array[0..NBEL - 1] Of String[24] = (
    'D'#130'esse des moissons', 'Dieu de la forge', 'Esprit de la for'#136't', 'D'#130'sert sacr'#130, 'Dieu des mers',
    'Rites de fertilit'#130, 'D'#130'esse de l''amour', 'Dieu de la guerre', 'Tradition orale', 'Oracle des pierres',
    'Feux sacr'#130's', 'Danse de l''aurore', 'Messager des dieux', 'B'#131'tisseurs divins',
    'D'#140'me', 'P'#138'lerinage', 'Fraternit'#130' universelle', 'Savoir sacr'#130, #144'vang'#130'lisme', 'Rayonnement',
    'Pri'#138're commune', 'Charit'#130, #144'coles monastiques', 'Art sacr'#130, 'Paix int'#130'rieure', 'March'#130's sacr'#130's',
    'Guildes pieuses', 'Cath'#130'drales',
    'Ferveur missionnaire', 'D'#130'fense de la foi', 'Saintes reliques', 'H'#130'ritage spirituel', 'Unit'#130' des croyants');
  BelText : Array[0..NBEL - 1] Of String[60] = (
    '+1 nourriture par ville', '+1 production par ville de 3 habitants ou plus',
    '+1 foi par for'#136't ou jungle travaill'#130'e', '+1 foi par d'#130'sert travaill'#130, '+1 nourriture par bateau de p'#136'che',
    '+10 % de croissance', '+1 bonheur par ville de 6 habitants ou plus', 'Foi pour chaque ennemi tu'#130,
    '+1 culture par plantation', '+1 culture par carri'#138're ou mine', '+1 culture par ville',
    '+1 foi par toundra travaill'#130'e', '+1 science par ville', '+15 % de production pour les merveilles',
    '+1 or pour 4 habitants fid'#138'les', '+2 foi par ville '#130'trang'#138're fid'#138'le', '+1 bonheur pour 3 villes fid'#138'les',
    '+1 science pour 2 villes fid'#138'les', 'Pression religieuse +30 %', '+1 culture par ville fid'#138'le',
    '+2 foi dans la ville', '+1 nourriture dans la ville', '+2 science dans la ville', '+2 culture dans la ville',
    '+1 bonheur par ville', '+2 or dans la ville', '+1 production dans la ville',
    '+1 culture et +1 bonheur si la ville a un temple',
    'Missionnaires : +1 conversion et +50 % de pression', 'Pression '#130'trang'#138're -50 % dans vos villes',
    'Ville sainte : +5 foi et +3 culture', 'Proph'#138'tes 30 % moins chers', '+10 % de production dans les villes fid'#138'les');

  { ---- personnages illustres ---- }
  NGP = 9;
  GP_SCI = 0; GP_ENG = 1; GP_MERC = 2; GP_ART = 3; GP_WRIT = 4; GP_MUS = 5; GP_GEN = 6; GP_ADM = 7; GP_PROPH = 8;
  GPName : Array[0..NGP - 1] Of String[20] = ('Savant illustre', 'Ing'#130'nieur illustre', 'Marchand illustre',
    'Artiste illustre', #144'crivain illustre', 'Musicien illustre', 'G'#130'n'#130'ral illustre', 'Amiral illustre',
    'Proph'#138'te illustre');
  GPShort : Array[0..NGP - 1] Of String[10] = ('Savant', 'Ing'#130'nieur', 'Marchand', 'Artiste', #144'crivain', 'Musicien',
    'G'#130'n'#130'ral', 'Amiral', 'Proph'#138'te');
  GPWho : Array[0..NGP * 8 - 1] Of String[22] = (
    'Archim'#138'de', 'Hypatie', 'Al-Khwarizmi', 'Copernic', 'Galil'#130'e', 'Isaac Newton', 'Marie Curie', 'Albert Einstein',
    'Imhotep', 'Vitruve', 'Al-Jazari', 'Brunelleschi', 'L'#130'onard de Vinci', 'James Watt', 'Gustave Eiffel', 'Nikola Tesla',
    'Cr'#130'sus', 'Marco Polo', 'Jacques Coeur', 'Jakob Fugger', 'C'#147'me de M'#130'dicis', 'Ibn Battuta', 'Adam Smith', 'Andrew Carnegie',
    'Phidias', 'Gu Kaizhi', 'Giotto', 'Michel-Ange', 'Rembrandt', 'Hokusai', 'Claude Monet', 'Frida Kahlo',
    'Hom'#138're', 'Virgile', 'Murasaki Shikibu', 'Dante', 'Shakespeare', 'Cervant'#138's', 'Victor Hugo', 'L'#130'on Tolsto'#139,
    'Hildegarde de Bingen', 'Palestrina', 'Jean-S'#130'bastien Bach', 'Mozart', 'Beethoven', 'Fr'#130'd'#130'ric Chopin', 'Verdi', 'Tcha'#139'kovski',
    'Sun Tzu', 'Hannibal', 'Jules C'#130'sar', 'Saladin', 'Jeanne d''Arc', 'Gustave Adolphe', 'Wellington', 'Joukov',
    'Th'#130'mistocle', 'Zheng He', 'Yi Sun-sin', 'Francis Drake', 'Michiel de Ruyter', 'Horatio Nelson', 'Farragut', 'Togo Heihachiro',
    'Augustin d''Hippone', 'Bodhidharma', 'Adi Shankara', 'Rumi', 'Ma'#139'monide', 'Fran'#135'ois d''Assise', 'Thomas d''Aquin', 'Kukai');
  GPAct1 : Array[0..NGP - 1] Of String[14] = ('Acad'#130'mie', 'Manufacture', 'Douane', 'Chef-d''oeuvre', #144'crit',
    'Composition', 'Citadelle', 'R'#130'parer', 'Religion');
  GPAct2 : Array[0..NGP - 1] Of String[14] = ('D'#130'couverte', 'Acc'#130'l'#130'rer', 'Mission', 'Age d''or', 'Trait'#130,
    'Tourn'#130'e', '', '', 'Propager');
  GPText : Array[0..NGP - 1] Of String[90] = (
    'Acad'#130'mie (+3 science sur la case) ou d'#130'couverte (science de plusieurs tours).',
    'Manufacture (+4 production sur la case) ou acc'#130'l'#130'rer la production de la ville.',
    'Douane (+4 or sur la case) ou mission commerciale (or, influence aupr'#138's d''une cit'#130'-'#144'tat).',
    'Chef-d''oeuvre dans un mus'#130'e, un temple ou le palais (culture et tourisme), ou '#131'ge d''or.',
    'Oeuvre litt'#130'raire dans une biblioth'#138'que, une universit'#130' ou le palais, ou trait'#130' politique (culture).',
    'Oeuvre musicale dans un op'#130'ra ou une tour de radio, ou tourn'#130'e de concerts (tourisme).',
    'Unit'#130's terrestres voisines : +15 % au combat. Citadelle : forteresse sur la case.',
    'Navires voisins : +15 % au combat. Peut r'#130'parer toute la flotte.',
    'Fonde ou renforce une religion, propage la foi dans une ville, ou b'#131'tit un lieu saint.');

  { ---- commerce ---- }
  TR_GOLD = 0; TR_FOOD = 1; TR_PROD = 2;

  { ---- Congres mondial : resolutions ---- }
  NCGR = 8;
  CG_ARTS = 0; CG_SCIENCE = 1; CG_GAMES = 2; CG_HERIT = 3; CG_CURRENCY = 4; CG_EMBARGO = 5; CG_BANLUX = 6;
  CG_NONPROLIF = 7;
  CgName : Array[0..NCGR - 1] Of String[32] = ('Programme des arts', 'Programme scientifique', 'Jeux mondiaux',
    'Patrimoine mondial', 'Monnaie mondiale', 'Embargo commercial', 'Interdiction d''un luxe', 'D'#130'sarmement');
  CgText : Array[0..NCGR - 1] Of String[90] = (
    'Toutes les civilisations : +10 % de culture ; l''h'#147'te gagne +10 % de tourisme.',
    'Toutes les civilisations : +10 % de science.',
    'Grande f'#136'te du sport : +2 bonheur partout, +15 % de tourisme pour l''h'#147'te.',
    'Les merveilles du monde donnent +1 tourisme de plus.',
    'Toutes les routes commerciales rapportent +2 or.',
    'Aucune route commerciale avec la civilisation vis'#130'e.',
    'Une ressource de luxe ne donne plus de bonheur.',
    'Entretien des unit'#130's +25 % pour tous.');
{ ==================================================================== }
{ Partie 6 : etat de la partie                                          }
{ ==================================================================== }
{ Les grandes structures sont allouees par MemGet (hors de la fenetre de
  4 Mo du programme). Indices des joueurs : 0 a MAXCIV-1 les
  civilisations, MAXCIV a MAXCIV+MAXCS-1 les cites-Etats, BARB les
  barbares. Une case est reperee par son indice I = Y * MapW + X. }

Const
  MAXCIV = 12; MAXCS = 24; BARB = 36; MAXPL = 37;
  MAXU = 3000; MAXC = 600; PATHMAX = 24;
  MAXW = 128; MAXH = 80; MAXN = MAXW * MAXH;
  PK_MAJOR = 0; PK_CS = 1; PK_BARB = 2;
  { drapeaux des cases }
  TF_CITY = 1; TF_FRESH = 2; TF_COASTAL = 4; TF_START = 8; TF_HILLRIV = 16;
  { ordres des unites }
  O_NONE = 0; O_FORT = 1; O_SLEEP = 2; O_GOTO = 3; O_BUILD = 4; O_EXPLORE = 5; O_AUTO = 6; O_SENTRY = 7;
  O_HEAL = 8;
  { drapeaux des unites }
  UFL_EMB = 1; UFL_ATT = 2; UFL_MOVED = 4; UFL_PROMO = 8; UFL_DONE = 16; UFL_ATT2 = 32; UFL_NEW = 64;
  { roles des unites de l'IA }
  AR_NONE = 0; AR_DEFEND = 1; AR_ARMY = 2; AR_EXPLORE = 3; AR_SETTLE = 4; AR_WORK = 5; AR_ESCORT = 6;
  AR_HEAL = 7; AR_PATROL = 8;
  { drapeaux des villes }
  CF_CAPITAL = 1; CF_ORIGCAP = 2; CF_PUPPET = 4; CF_RAZE = 8; CF_OCCUP = 16; CF_COAST = 32; CF_CS = 64;
  { ce qu'une ville construit }
  BK_NONE = 0; BK_UNIT = 1; BK_BLD = 2; BK_WEALTH = 3; BK_SCIENCE = 4;
  { relations }
  RF_OPEN = 1; RF_FRIEND = 2; RF_DENOUNCE = 4; RF_DEFPACT = 8; RF_RESEARCH = 16;

Type
  TTile = Record
    Ter, Elev, Feat, Res : Byte;
    ResQ, Imp, Road, River : Byte;      { River : un bit par arete (0 E, 1 SE, 2 SO, 3 O, 4 NO, 5 NE) }
    Owner, Pill, WProg, WImp : Byte;    { Owner : joueur + 1 (0 : personne) }
    Flags, Spare : Byte;
    City, Work, UM, UC, Area : SmallInt;
  End;
  TTileArr = Array[0..MAXN - 1] Of TTile;
  PTileArr = ^TTileArr;

  TUnit = Record
    Alive, Typ, Own, HP : Byte;
    Ord, Fort, Flags, Lvl : Byte;
    Role, PLen, PPos, Moved : Byte;
    Pos, OrdT, Promo, Id : LongInt;
    Mv, Xp, Op, Cargo : SmallInt;
  End;
  TUnitArr = Array[0..MAXU - 1] Of TUnit;
  PUnitArr = ^TUnitArr;

  TCity = Record
    Alive, Own, OrigOwn, Flags : Byte;
    Resist, Focus, BuildK, Fired : Byte;
    Dirty, Rel, Trade, Spare : Byte;
    GwA, GwW, GwM, Spare3 : Byte;        { oeuvres : art, ecrits, musique }
    Pos : LongInt;
    Name : String[19];
    Pop, BuildI, HP, Founded, CultN, NWork, Spec, Str : SmallInt;
    YF, YP, YG, YS, YC, YFa, Happy, Unhap, AiDanger, AiDef : SmallInt;
    Food, Prod, Cult : LongInt;
    Worked : Array[0..1] Of LongInt;
    QK : Array[0..3] Of Byte;
    QI : Array[0..3] Of SmallInt;
    RelP : Array[0..NRELMAX - 1] Of SmallInt;
    B : Array[0..NBLD - 1] Of Byte;
  End;
  TCityArr = Array[0..MAXC - 1] Of TCity;
  PCityArr = ^TCityArr;

  TPlayer = Record
    Alive, Kind, Civ, Human, C1, C2, Era, CSKind : Byte;
    Ideology, Religion, Pantheon, AiState : Byte;
    Gold, GoldRate, Sci, Cult, CultRate, Faith, FaithRate, Happy, GAProg, GATurns, GACount, Score : LongInt;
    PolicyBits, PolicyN, PolicyCost, StartPos, Kills, Losses, AiTimeMs, AiSkipped, LuxHappy : LongInt;
    CurTech, Capital, NCity, NUnit, NameIdx, AiWarT, AiNextWar, AiSettlers, AiMil, AiWork : SmallInt;
    GPPts : Array[0..8] Of LongInt;
    Ally, CSInfl : SmallInt;
    QuestK, QuestArg, QuestT, QuestN : SmallInt;     { quete d'une cite-Etat }
  End;

  TRel = Record
    Met, War, Flags, Emb : Byte;                      { Emb : ambassade de P chez Q }
    Turns, Attitude, WarWeary, PeaceT, Memory, Trust : SmallInt;
    { accords (P vers Q) : libre passage de P chez Q, alliance, pacte de
      recherche, amitie, denonciation de Q par P, or par tour et luxe donnes
      par P a Q, delai avant une nouvelle proposition }
    OpenT, DefT, ResT, FriendT, DenT, GptAmt, GptT, LuxR, LuxT, AskT : SmallInt;
    { villes de Q fondees pres de P, troupes de Q chez P, reputation de
      belliciste de Q, promesses de Q a P, influence (cites-Etats) }
    Near, Troops, Warmon, Promise, PromT, Infl : SmallInt;
  End;
  TRelArr = Array[0..MAXPL - 1, 0..MAXPL - 1] Of TRel;
  PRelArr = ^TRelArr;

  { armee de l'IA : un objectif tenu plusieurs tours }
  TOp = Record
    Alive, Own, State, Kind : Byte;
    Target, Rally : LongInt;            { case visee, case de rassemblement }
    TCity, Size, Age, Want : SmallInt;
    Front, Slow : SmallInt;             { distance de la queue de l'armee a la cible }
    Fails : SmallInt;                   { recherches de chemin sans issue }
  End;

Const
  MAXOP = 96;
  OPS_GATHER = 0; OPS_MARCH = 1; OPS_SIEGE = 2;

Var
  MapW, MapH, MapN, MapSize, WorldT, Turn, MaxTurn, GameSpeed, Diff, HumanP, NCivs, NCSs, GameOver : LongInt;
  NextId, BarbOn, GameSeed, Winner, WinKind, StartYearM : LongInt;
  T : PTileArr;
  U : PUnitArr;
  C : PCityArr;
  NU, NC : LongInt;                       { plus grand indice utilise + 1 }
  Pl : Array[0..MAXPL - 1] Of TPlayer;
  Rel : PRelArr;
  TechHave : PBA;                         { MAXPL * NTECH : 1 si connue }
  TechProg : PLA;                         { MAXPL * NTECH : science accumulee }
  ResHave : Array[0..MAXPL - 1, 0..NRES - 1] Of SmallInt;   { ressources reliees }
  ResUsed : Array[0..MAXPL - 1, 0..NRES - 1] Of SmallInt;   { strategiques mobilisees }
  Seen : Array[0..MAXCIV - 1] Of PWA;     { bit 15 explore, bits 0-14 nombre de regards }
  UPath : PWA;                            { MAXU * PATHMAX : chemins gardes }
  NbT : PLA;                              { MapN * 6 : voisins (-1 : hors carte) }
  Ops : Array[0..MAXOP - 1] Of TOp;
  BldOwner : Array[0..NBLD - 1] Of SmallInt;  { merveilles : ville qui l'a, -1 }
  TechCol, TechRow, TechCost0 : Array[0..NTECH - 1] Of LongInt;
  TechCols : LongInt;
  RingDX, RingDY : Array[0..1, 0..36] Of LongInt;
  { messages (notifications) }
  NoteS : Array[0..31] Of String[90];
  NoteT, NoteP : Array[0..31] Of LongInt;
  NoteN : LongInt;
  { evenements pour l'assistant et les phases suivantes }
  EvMet, EvWar, EvBarb, EvCity, EvTech, EvUnhappy, EvGrowth, EvCombat : LongInt;
  StatCapt, StatFound, StatRazed, StatCityAtt, StatOps, StatSiege, StatMelC, StatElim, StatTrim : LongInt;

{ ---- etat de la phase 3 : culture, religion, personnages illustres,
  commerce, Congres mondial ---- }
Const
  MAXTR = 320; TRPATH = 40;
  TF_DIG = 32;                          { site archeologique (apres l'Archeologie) }

Type
  TPl3 = Record
    PolB : Array[0..NBR - 1] Of Byte;     { bit 0 ouverture, bits 1 a 5 politiques, bit 6 achevement }
    Ideo, Pantheon, FoundRel, AiBr : SmallInt;
    TenB, CultPool, NPol, ProphN, Tour, GPGen, GPAdm, GWCount, Spies, SpyT : LongInt;
    GPBorn : Array[0..NGP - 1] Of SmallInt;
    TourAcc : Array[0..MAXCIV - 1] Of LongInt;
    Eff : Array[0..NEFF - 1] Of SmallInt;
  End;
  TRelig = Record
    Alive, Founder, Name, Enh : Byte;
    Holy, NCit, NFol, Spare : SmallInt;
    Bel : Array[0..3] Of SmallInt;        { 0 fondateur, 1 fidele, 2 fidele (renforcement), 3 renforcement }
  End;
  TTrade = Record
    Alive, Own, Sea, Kind : Byte;
    FromC, ToC, Left, Len : SmallInt;
    G1, G2, Sci, Res : SmallInt;          { or (origine), or (destination), science, nourriture ou production }
    Path : Array[0..TRPATH - 1] Of SmallInt;
  End;

Var
  Pl3 : Array[0..MAXPL - 1] Of TPl3;
  Relg : Array[0..NRELMAX - 1] Of TRelig;
  Trd : Array[0..MAXTR - 1] Of TTrade;
  NTrd, NRelg, PantN, DigDone : LongInt;
  { Congres mondial : fonde, hote, prochaine session, resolutions adoptees
    (bits), cible de l'embargo, luxe interdit, sessions, proposition en
    attente du vote du joueur }
  CgOn, CgHost, CgNext, CgRes, CgEmb, CgLux, CgSess, CgProp, CgArg, CgPend, CgFounder : LongInt;
  StatGP, StatRoutes, StatRelig, StatPol, StatGW, StatPill, StatConv : LongInt;
  StatBounty, StatRaid, StatBShip : LongInt;
{ effet E (politiques et principes) du joueur P }
Function PE(P, E : LongInt) : LongInt;
Begin
  If (P >= 0) And (P < MAXCIV) Then PE := Pl3[P].Eff[E] Else PE := 0;
End;

{ politique n (0 a NPOL-1) adoptee par P }
Function PolHas(P, N : LongInt) : Boolean;
Begin
  PolHas := False;
  If (P < 0) Or (P >= MAXCIV) Or (N < 0) Or (N >= NPOL) Then Exit;
  PolHas := ((Pl3[P].PolB[N Div NPB] Shr (N Mod NPB)) And 1) <> 0;
End;

{ resolution du Congres en vigueur }
Function CgHas(R : LongInt) : Boolean;
Begin
  CgHas := ((CgRes Shr R) And 1) <> 0;
End;

{ religion majoritaire de la ville (-1 : aucune) }
Function CityRel(Cn : LongInt) : LongInt;
Begin
  If (Cn < 0) Or (C^[Cn].Rel >= NRELMAX) Then CityRel := -1 Else CityRel := C^[Cn].Rel;
End;

{ croyance K de la religion majoritaire de la ville ? }
Function CityBel(Cn, B : LongInt) : Boolean;
Var R, K : LongInt;
Begin
  CityBel := False;
  R := CityRel(Cn);
  If R < 0 Then Exit;
  For K := 0 To 3 Do
    If Relg[R].Bel[K] = B Then CityBel := True;
End;

{ croyance fondatrice B de la religion fondee par P }
Function FounderBel(P, B : LongInt) : Boolean;
Var R : LongInt;
Begin
  FounderBel := False;
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  R := Pl3[P].FoundRel;
  If (R < 0) Or (R >= NRELMAX) Then Exit;
  FounderBel := (Relg[R].Bel[0] = B) Or (Relg[R].Bel[3] = B);
End;

Function HasPanth(P, B : LongInt) : Boolean;
Begin
  HasPanth := (P >= 0) And (P < MAXCIV) And (Pl3[P].Pantheon = B);
End;
{ ---- phase 3 : declarations anticipees (definies dans la partie 13 bis
  et dans la partie 15 bis) ---- }
Procedure Phase3Tile(I, P : LongInt; Var F, Pr, G, Sc, Cu, Fa : LongInt); Forward;
Procedure Phase3City(Cn : LongInt; Var SF, SP, SG, SS, SC, SFa, Hp, PP, PG, PS, PCu : LongInt); Forward;
Function Phase3Power(K : LongInt; Att : Boolean; Tgt : LongInt) : LongInt; Forward;
Procedure OnKill(P, Ty, Q : LongInt); Forward;
Function ProdPct(Cn : LongInt) : LongInt; Forward;
Procedure Phase3Happy(P : LongInt; Var H, Un : LongInt); Forward;
Procedure Phase3Economy(P : LongInt); Forward;
Procedure Phase3Round; Forward;
Function TradeFree(P : LongInt) : LongInt; Forward;
Function DigLeft : LongInt; Forward;
Procedure AiPhase3(P : LongInt); Forward;
Function TechAt(P, K : LongInt) : LongInt;
Begin
  TechAt := TechHave^[P * NTECH + K];
End;

Function HasTech(P, K : LongInt) : Boolean;
Begin
  If K < 0 Then HasTech := K = -1 Else HasTech := TechHave^[P * NTECH + K] <> 0;
End;

Function IsMajor(P : LongInt) : Boolean;
Begin
  IsMajor := (P >= 0) And (P < MAXCIV);
End;

Function PlName(P : LongInt) : String;
Begin
  If P = BARB Then PlName := 'Barbares'
  Else If (P >= MAXCIV) And (P < BARB) Then PlName := CSName[Pl[P].Civ]
  Else If (P >= 0) And (P < MAXCIV) Then PlName := CivName[Pl[P].Civ]
  Else PlName := '?';
End;

Function PlAdj(P : LongInt) : String;
Begin
  If P = BARB Then PlAdj := 'barbare'
  Else If (P >= MAXCIV) And (P < BARB) Then PlAdj := 'de ' + CSName[Pl[P].Civ]
  Else PlAdj := CivAdj[Pl[P].Civ];
End;

Function AtWar(A, B : LongInt) : Boolean;
Begin
  If (A = B) Or (A < 0) Or (B < 0) Then AtWar := False
  Else If (A = BARB) Or (B = BARB) Then AtWar := True
  Else AtWar := Rel^[A, B].War <> 0;
End;

{ annee en mois depuis l'an 0 (negatif avant J.-C.) }
Function YearOf(Tn : LongInt) : LongInt;
Var K, M, N, Sc : LongInt;
Begin
  M := -4000 * 12;
  Sc := SpeedPct[GameSpeed];
  K := 0;
  While (Tn > 0) And (K <= 6) Do
  Begin
    N := CalTurns[K] * Sc Div 100;
    If N < 1 Then N := 1;
    If Tn <= N Then
    Begin
      M := M + Tn * CalMonths[K] * 100 Div Sc;
      Tn := 0;
    End
    Else
    Begin
      M := M + CalTurns[K] * CalMonths[K];
      Tn := Tn - N;
    End;
    Inc(K);
  End;
  If Tn > 0 Then M := M + Tn * 6;
  YearOf := M;
End;

Function YearStr(Tn : LongInt) : String;
Var M, Y : LongInt;
Begin
  M := YearOf(Tn);
  If M < 0 Then
  Begin
    Y := (-M + 11) Div 12;
    YearStr := IStr(Y) + ' av. J.-C.';
  End
  Else
  Begin
    Y := M Div 12;
    If Y = 0 Then Y := 1;
    YearStr := IStr(Y) + ' apr. J.-C.';
  End;
End;

Procedure Note(P : LongInt; S : String);
Var K : LongInt;
Begin
  If (P <> HumanP) And (P >= 0) Then Exit;
  For K := 31 DownTo 1 Do
  Begin
    NoteS[K] := NoteS[K - 1]; NoteT[K] := NoteT[K - 1]; NoteP[K] := NoteP[K - 1];
  End;
  NoteS[0] := Copy(S, 1, 90); NoteT[0] := Turn; NoteP[0] := -1;
  If NoteN < 32 Then Inc(NoteN);
End;

{ notification rattachee a une case (clic : la vue s'y place) }
Procedure NoteAt(P, I : LongInt; S : String);
Begin
  If (P <> HumanP) And (P >= 0) Then Exit;
  Note(-1, S);
  NoteP[0] := I;
End;

{ ==================================================================== }
{ Partie 7 : la carte hexagonale                                        }
{ ==================================================================== }
{ Hexagones a pointe en haut, lignes impaires decalees d'une demi-case
  vers la droite. Directions : 0 E, 1 SE, 2 SO, 3 O, 4 NO, 5 NE. La carte
  boucle d'est en ouest. }

Function TX(I : LongInt) : LongInt;
Begin
  TX := I Mod MapW;
End;

Function TY(I : LongInt) : LongInt;
Begin
  TY := I Div MapW;
End;

{ case (X, Y) avec bouclage horizontal ; -1 hors de la carte en hauteur }
Function TileAt(X, Y : LongInt) : LongInt;
Begin
  If (Y < 0) Or (Y >= MapH) Then
  Begin
    TileAt := -1;
    Exit;
  End;
  While X < 0 Do X := X + MapW;
  While X >= MapW Do X := X - MapW;
  TileAt := Y * MapW + X;
End;

Function NbRaw(X, Y, D : LongInt) : LongInt;
Var Odd : Boolean;
Begin
  Odd := (Y And 1) = 1;
  Case D Of
    0 : NbRaw := TileAt(X + 1, Y);
    3 : NbRaw := TileAt(X - 1, Y);
    1 : If Odd Then NbRaw := TileAt(X + 1, Y + 1) Else NbRaw := TileAt(X, Y + 1);
    2 : If Odd Then NbRaw := TileAt(X, Y + 1) Else NbRaw := TileAt(X - 1, Y + 1);
    4 : If Odd Then NbRaw := TileAt(X, Y - 1) Else NbRaw := TileAt(X - 1, Y - 1);
    5 : If Odd Then NbRaw := TileAt(X + 1, Y - 1) Else NbRaw := TileAt(X, Y - 1);
  Else
    NbRaw := -1;
  End;
End;

Function Nb(I, D : LongInt) : LongInt;
Begin
  Nb := NbT^[I * 6 + D];
End;

Procedure BuildNb;
Var I, D : LongInt;
Begin
  For I := 0 To MapN - 1 Do
    For D := 0 To 5 Do NbT^[I * 6 + D] := NbRaw(I Mod MapW, I Div MapW, D);
End;

{ distance hexagonale (coordonnees cubiques, bouclage horizontal) }
Function HexDist(A, B : LongInt) : LongInt;
Var Ax, Ay, Bx, By, Q1, Q2, Dq, Dr, D, Best, K : LongInt;
Begin
  Ax := A Mod MapW; Ay := A Div MapW; Bx := B Mod MapW; By := B Div MapW;
  Q1 := Ax - (Ay - (Ay And 1)) Div 2; Q2 := Bx - (By - (By And 1)) Div 2;
  Dr := By - Ay;
  Best := MaxLongInt;
  For K := -1 To 1 Do
  Begin
    Dq := Q2 - Q1 + K * MapW;
    D := (AbsI(Dq) + AbsI(Dr) + AbsI(Dq + Dr)) Div 2;
    If D < Best Then Best := D;
  End;
  HexDist := Best;
End;

{ direction de A vers son voisin B (-1 si non voisins) }
Function DirTo(A, B : LongInt) : LongInt;
Var D : LongInt;
Begin
  DirTo := -1;
  For D := 0 To 5 Do
    If Nb(A, D) = B Then
    Begin
      DirTo := D;
      Exit;
    End;
End;

{ decalages des 37 cases du rayon 3, par anneaux (selon la parite de la
  ligne du centre) }
Procedure BuildRings;
Var P, N, R, D, K, X, Y, Cx, Cy, S, J : LongInt; Seen2 : Array[0..15, 0..15] Of Byte;
  Qx, Qy : Array[0..63] Of LongInt; Ok : Boolean;

  Function NbXY(X0, Y0, D0 : LongInt; Var X1, Y1 : LongInt) : Boolean;
  Var Odd : Boolean;
  Begin
    Odd := (Y0 And 1) = 1;
    X1 := X0; Y1 := Y0;
    Case D0 Of
      0 : X1 := X0 + 1;
      3 : X1 := X0 - 1;
      1 : Begin Y1 := Y0 + 1; If Odd Then X1 := X0 + 1; End;
      2 : Begin Y1 := Y0 + 1; If Not Odd Then X1 := X0 - 1; End;
      4 : Begin Y1 := Y0 - 1; If Not Odd Then X1 := X0 - 1; End;
      5 : Begin Y1 := Y0 - 1; If Odd Then X1 := X0 + 1; End;
    End;
    NbXY := True;
  End;

Begin
  For P := 0 To 1 Do
  Begin
    For X := 0 To 15 Do
      For Y := 0 To 15 Do Seen2[X, Y] := 0;
    Cx := 8; Cy := 8 + P;
    N := 1; Qx[0] := Cx; Qy[0] := Cy; Seen2[Cx, Cy] := 1;
    S := 0;
    For R := 1 To 3 Do
    Begin
      J := N;
      For K := S To J - 1 Do
        For D := 0 To 5 Do
        Begin
          Ok := NbXY(Qx[K], Qy[K], D, X, Y);
          If Seen2[X, Y] = 0 Then
          Begin
            Seen2[X, Y] := 1;
            Qx[N] := X; Qy[N] := Y;
            Inc(N);
          End;
        End;
      S := J;
    End;
    For K := 0 To 36 Do
    Begin
      RingDX[P, K] := Qx[K] - Cx; RingDY[P, K] := Qy[K] - Cy;
    End;
  End;
End;

{ case K (0 a 36) autour du centre I }
Function RingTile(I, K : LongInt) : LongInt;
Var X, Y, P : LongInt;
Begin
  X := I Mod MapW; Y := I Div MapW; P := Y And 1;
  RingTile := TileAt(X + RingDX[P, K], Y + RingDY[P, K]);
End;

Function IsWater(I : LongInt) : Boolean;
Begin
  IsWater := T^[I].Ter <= T_LAKE;
End;

Function IsLand(I : LongInt) : Boolean;
Begin
  IsLand := T^[I].Ter > T_LAKE;
End;

{ case ou une unite terrestre ne peut pas aller }
Function Impassable(I : LongInt) : Boolean;
Begin
  Impassable := (T^[I].Elev = E_MOUNT) Or (T^[I].Feat = F_ICE) Or (T^[I].Feat >= F_NW);
End;

Function HasRiver(I : LongInt) : Boolean;
Begin
  HasRiver := T^[I].River <> 0;
End;

Function TileOwner(I : LongInt) : LongInt;
Begin
  TileOwner := T^[I].Owner - 1;
End;

{ terrain accidente (defense, promotions) }
Function Rough(I : LongInt) : Boolean;
Begin
  Rough := (T^[I].Elev = E_HILL) Or (T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat = F_MARSH);
End;

{ eau douce : riviere, lac ou oasis voisins }
Procedure CalcFresh;
Var I, D, N : LongInt; F : Boolean;
Begin
  For I := 0 To MapN - 1 Do
  Begin
    T^[I].Flags := T^[I].Flags And Not (TF_FRESH Or TF_COASTAL);
    If IsLand(I) Then
    Begin
      F := T^[I].River <> 0;
      For D := 0 To 5 Do
      Begin
        N := Nb(I, D);
        If N >= 0 Then
        Begin
          If (T^[N].Ter = T_LAKE) Or (T^[N].Feat = F_OASIS) Then F := True;
          If IsWater(N) Then T^[I].Flags := T^[I].Flags Or TF_COASTAL;
        End;
      End;
      If F Then T^[I].Flags := T^[I].Flags Or TF_FRESH;
    End;
  End;
End;

{ ==================================================================== }
{ Partie 8 : generateur de cartes                                       }
{ ==================================================================== }
{ Hauteur : bruit de valeurs fractal (entier, periodique d'est en ouest)
  faconne selon le type de monde ; le seuil est choisi pour obtenir la
  part de terres voulue. Puis : cotes et lacs, collines et montagnes,
  climat (latitude, temperature, pluie), rivieres le long des aretes
  (descente de sommet en sommet), caracteristiques, ressources,
  merveilles naturelles, departs des civilisations et des cites-Etats. }

Const
  { carte stylisee de notre planete (40 x 20) }
  EarthMap : Array[0..19] Of String[40] = (
    '........................................',
    '....#######.......####..######..........',
    '...##########....#.##################...',
    '..###########....#####################..',
    '...#########......###################...',
    '.....######.....######.###########......',
    '......#####......######.#######.##......',
    '.......####......########..####.........',
    '........###......#######...###..#.......',
    '.........##......######....##...##......',
    '..........###.....#####.........####....',
    '..........#####...#####.........###.....',
    '..........######...####..........#.##...',
    '...........####....###.........#####....',
    '...........###.....##..........######...',
    '...........###.................######...',
    '...........##....................##.....',
    '..........##............................',
    '........................................',
    '...######################.....#######...');

Var
  GenH, GenR, GenRain : PLA;            { hauteur, crete, pluie (temporaires) }
  GenSeed : LongInt;

{ bruit de valeurs : NX cellules sur la largeur (periodique), cellule de
  CS cases en hauteur ; resultat 0..255 }
Function VNoise(X, Y, NX, CS, K : LongInt) : LongInt;
Var Fx, Fy, Ix, Iy, Ux, Uy, A, B, Cc, D, I1, J1, Top, Bot : LongInt;
Begin
  Fx := X * NX * 256 Div MapW;
  Fy := Y * 256 Div CS;
  Ix := Fx Div 256; Iy := Fy Div 256;
  Ux := Fx Mod 256; Uy := Fy Mod 256;
  Ux := Ux * Ux * (768 - 2 * Ux) Div 65536;
  Uy := Uy * Uy * (768 - 2 * Uy) Div 65536;
  I1 := (Ix + 1) Mod NX; J1 := Iy + 1;
  A := Hash(Ix Mod NX, Iy, K + GenSeed) And 255; B := Hash(I1, Iy, K + GenSeed) And 255;
  Cc := Hash(Ix Mod NX, J1, K + GenSeed) And 255; D := Hash(I1, J1, K + GenSeed) And 255;
  Top := A + (B - A) * Ux Div 256;
  Bot := Cc + (D - Cc) * Ux Div 256;
  VNoise := Top + (Bot - Top) * Uy Div 256;
End;

{ bruit fractal : Oct octaves a partir de cellules de Base cases }
Function Fbm(X, Y, Base, Oct, K : LongInt) : LongInt;
Var S, W, Tw, O, Cs, Nx : LongInt;
Begin
  S := 0; W := 256; Tw := 0; Cs := Base;
  For O := 0 To Oct - 1 Do
  Begin
    If Cs < 1 Then Cs := 1;
    Nx := MaxI(2, MapW Div Cs);
    S := S + VNoise(X, Y, Nx, Cs, K + O * 101) * W;
    Tw := Tw + W;
    W := W Div 2;
    Cs := Cs Div 2;
  End;
  Fbm := S Div Tw;
End;

{ distance horizontale avec bouclage }
Function WrapDX(A, B : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := AbsI(A - B);
  If D > MapW - D Then D := MapW - D;
  WrapDX := D;
End;

{ seuil pour obtenir Pct pour mille de cases au-dessus }
Function Threshold(Pct : LongInt) : LongInt;
Var Hist : Array[0..1023] Of LongInt; I, V, N, Want : LongInt;
Begin
  For I := 0 To 1023 Do Hist[I] := 0;
  For I := 0 To MapN - 1 Do
  Begin
    V := Clamp(GenH^[I], 0, 1023);
    Inc(Hist[V]);
  End;
  Want := MapN * Pct Div 1000;
  N := 0; V := 1023;
  While (V > 0) And (N + Hist[V] < Want) Do
  Begin
    N := N + Hist[V];
    Dec(V);
  End;
  Threshold := V;
End;

Procedure GenShape;
Var X, Y, I, K, NCen, Rx, Ry, Dx, Dy, F, Best, V, Land, Th, Ex, Ey, Fx, Fy, A, B : LongInt;
  CenX, CenY, CenR : Array[0..39] Of LongInt;
Begin
  NCen := 0;
  Case WorldT Of
    W_PANGAEA :
      Begin
        CenX[0] := MapW Div 2; CenY[0] := MapH Div 2; CenR[0] := MapW * 34 Div 100; NCen := 1;
        CenX[1] := MapW Div 2 + MapW Div 8 - Rnd(MapW Div 4); CenY[1] := MapH Div 2 + Rnd(5) - 2;
        CenR[1] := MapW * 22 Div 100; NCen := 2;
      End;
    W_CONTINENTS :
      Begin
        NCen := 2 + Ord(MapW >= 80);
        For K := 0 To NCen - 1 Do
        Begin
          CenX[K] := (K * MapW Div NCen + Rnd(MapW Div 10) + MapW Div 8) Mod MapW;
          CenY[K] := MapH Div 2 + Rnd(MapH Div 4) - MapH Div 8;
          CenR[K] := MapW * 22 Div 100 Div (NCen - 1);
          If CenR[K] < 8 Then CenR[K] := 8;
        End;
        For K := NCen To NCen * 2 - 1 Do
        Begin
          CenX[K] := (CenX[K - NCen] + Rnd(9) - 4 + MapW) Mod MapW;
          CenY[K] := Clamp(CenY[K - NCen] + Rnd(MapH Div 3) - MapH Div 6, 4, MapH - 5);
          CenR[K] := CenR[K - NCen] * 2 Div 3;
        End;
        NCen := NCen * 2;
      End;
    W_ARCHIPEL :
      Begin
        NCen := 8 + MapW Div 12;
        For K := 0 To NCen - 1 Do
        Begin
          CenX[K] := Rnd(MapW); CenY[K] := 4 + Rnd(MapH - 8); CenR[K] := 4 + Rnd(4) + MapW Div 40;
        End;
      End;
    W_ISLANDS :
      Begin
        NCen := MinI(40, 14 + MapW Div 5);
        For K := 0 To NCen - 1 Do
        Begin
          CenX[K] := Rnd(MapW); CenY[K] := 3 + Rnd(MapH - 6); CenR[K] := 2 + Rnd(3) + MapW Div 64;
        End;
      End;
  End;
  For Y := 0 To MapH - 1 Do
    For X := 0 To MapW - 1 Do
    Begin
      I := Y * MapW + X;
      V := Fbm(X, Y, MaxI(4, MapW Div 8), 4, 11) * 2;
      Case WorldT Of
        W_PANGAEA, W_CONTINENTS, W_ARCHIPEL, W_ISLANDS :
          Begin
            Best := -1000;
            For K := 0 To NCen - 1 Do
            Begin
              Dx := WrapDX(X, CenX[K]); Dy := (Y - CenY[K]) * 3 Div 2;
              Rx := CenR[K];
              F := 300 - (Dx * Dx + Dy * Dy) * 300 Div (Rx * Rx + 1);
              If F > Best Then Best := F;
            End;
            V := V + Best;
          End;
        W_EARTH :
          Begin
            Fx := X * 40 * 256 Div MapW; Fy := Y * 20 * 256 Div MapH;
            Ex := Fx Div 256; Ey := Fy Div 256;
            A := 0;
            For Dy := 0 To 1 Do
              For Dx := 0 To 1 Do
              Begin
                If EarthMap[Clamp(Ey + Dy, 0, 19)][((Ex + Dx) Mod 40) + 1] = '#' Then B := 300 Else B := 0;
                If Dx = 0 Then F := 256 - Fx Mod 256 Else F := Fx Mod 256;
                If Dy = 0 Then F := F * (256 - Fy Mod 256) Div 256 Else F := F * (Fy Mod 256) Div 256;
                A := A + B * F Div 256;
              End;
            V := V Div 2 + A;
          End;
        W_FRACTAL : V := Fbm(X, Y, MaxI(3, MapW Div 14), 5, 13) * 3;
        W_LAKES : V := Fbm(X, Y, MaxI(3, MapW Div 12), 4, 17) * 3;
      End;
      { pas de terres sur les rangees polaires }
      If (Y = 0) Or (Y = MapH - 1) Then V := V - 400;
      If (Y = 1) Or (Y = MapH - 2) Then V := V - 120;
      GenH^[I] := Clamp(V + 200, 0, 1023);
    End;
  Case WorldT Of
    W_PANGAEA : Land := 360;
    W_CONTINENTS : Land := 360;
    W_ARCHIPEL : Land := 300;
    W_EARTH : Land := 320;
    W_ISLANDS : Land := 230;
    W_LAKES : Land := 600;
  Else
    Land := 380;
  End;
  Th := Threshold(Land);
  For I := 0 To MapN - 1 Do
  Begin
    FillChar(T^[I], SizeOf(TTile), 0);
    T^[I].City := -1; T^[I].Work := -1; T^[I].UM := -1; T^[I].UC := -1;
    If GenH^[I] > Th Then T^[I].Ter := T_GRASS Else T^[I].Ter := T_OCEAN;
  End;
  { les lacs : mer interieure pour le monde des Lacs }
  If WorldT = W_LAKES Then
    For Y := 0 To MapH - 1 Do
      For X := 0 To MapW - 1 Do
        If (Y <= 1) Or (Y >= MapH - 2) Then T^[Y * MapW + X].Ter := T_OCEAN;
End;

{ remplissage : identifiant de zone (terres 1.., eaux 1000..) }
Procedure GenAreas;
Var I, J, D, N, Q0, Q1, Id, IdW, Cnt : LongInt; Q : PLA; W : Boolean;
Begin
  Q := MemGet(MapN * 4);
  For I := 0 To MapN - 1 Do T^[I].Area := 0;
  Id := 0; IdW := 1000;
  For I := 0 To MapN - 1 Do
    If T^[I].Area = 0 Then
    Begin
      W := IsWater(I);
      If W Then Begin Inc(IdW); T^[I].Area := IdW; End Else Begin Inc(Id); T^[I].Area := Id; End;
      Q0 := 0; Q1 := 1; Q^[0] := I; Cnt := 1;
      While Q0 < Q1 Do
      Begin
        J := Q^[Q0]; Inc(Q0);
        For D := 0 To 5 Do
        Begin
          N := Nb(J, D);
          If (N >= 0) And (T^[N].Area = 0) And (IsWater(N) = W) Then
          Begin
            T^[N].Area := T^[I].Area;
            Q^[Q1] := N; Inc(Q1); Inc(Cnt);
          End;
        End;
      End;
      { petite etendue d'eau fermee : lac }
      If W And (Cnt <= 14) Then
        For J := 0 To Q1 - 1 Do T^[Q^[J]].Ter := T_LAKE;
    End;
  Dummy := DosFreeMem(LongInt(Q));
End;

Function AreaSize(A : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MapN - 1 Do
    If T^[I].Area = A Then Inc(N);
  AreaSize := N;
End;

Procedure GenCoast;
Var I, D, N : LongInt;
Begin
  For I := 0 To MapN - 1 Do
    If T^[I].Ter = T_OCEAN Then
      For D := 0 To 5 Do
      Begin
        N := Nb(I, D);
        If (N >= 0) And IsLand(N) Then T^[I].Ter := T_COAST;
      End;
End;

Procedure GenRelief;
Var I, X, Y, V, Th1, Th2, Nl, D, N, Cnt : LongInt;
Begin
  For Y := 0 To MapH - 1 Do
    For X := 0 To MapW - 1 Do
    Begin
      I := Y * MapW + X;
      V := Fbm(X, Y, MaxI(3, MapW Div 16), 3, 23);
      { cretes : bruit replie }
      V := 255 - AbsI(V - 128) * 2;
      If IsLand(I) Then GenR^[I] := V + (GenH^[I] Div 4) Else GenR^[I] := 0;
    End;
  { seuils parmi les terres }
  For I := 0 To MapN - 1 Do
    If IsLand(I) Then GenH^[I] := Clamp(GenR^[I], 0, 1023) Else GenH^[I] := 0;
  Nl := 0;
  For I := 0 To MapN - 1 Do If IsLand(I) Then Inc(Nl);
  If Nl = 0 Then Exit;
  Th1 := Threshold(MaxI(1, Nl * 70 Div MapN));
  Th2 := Threshold(MaxI(1, Nl * 260 Div MapN));
  For I := 0 To MapN - 1 Do
    If IsLand(I) Then
    Begin
      If GenH^[I] > Th1 Then T^[I].Elev := E_MOUNT
      Else If (GenH^[I] > Th2) Or (Hash(I, 3, GenSeed) Mod 100 < 4) Then T^[I].Elev := E_HILL;
    End;
  { pas de montagne isolee sur une petite ile ni de case cernee }
  For I := 0 To MapN - 1 Do
    If T^[I].Elev = E_MOUNT Then
    Begin
      Cnt := 0;
      For D := 0 To 5 Do
      Begin
        N := Nb(I, D);
        If (N >= 0) And IsLand(N) And (T^[N].Elev <> E_MOUNT) Then Inc(Cnt);
      End;
      If Cnt <= 1 Then T^[I].Elev := E_HILL;
    End;
  { hauteur gardee pour les rivieres }
  For I := 0 To MapN - 1 Do
    If IsLand(I) Then GenH^[I] := GenR^[I] + T^[I].Elev * 200 Else GenH^[I] := -500;
End;

Procedure GenClimate;
Var I, X, Y, Lat, Tm, Rain, Ter : LongInt;
Begin
  For Y := 0 To MapH - 1 Do
    For X := 0 To MapW - 1 Do
    Begin
      I := Y * MapW + X;
      Lat := AbsI(Y * 2 - (MapH - 1)) * 100 Div MapH;
      Tm := 100 - Lat + (Fbm(X, Y, MaxI(3, MapW Div 10), 3, 31) - 128) Div 5;
      Rain := Fbm(X, Y, MaxI(3, MapW Div 12), 3, 37);
      GenRain^[I] := Rain;
      If IsLand(I) Then
      Begin
        If Tm < 14 Then Ter := T_SNOW
        Else If Tm < 28 Then Ter := T_TUNDRA
        Else If (Lat >= 12) And (Lat <= 42) And (Rain < 105) Then Ter := T_DESERT
        Else If Rain < 128 Then Ter := T_PLAINS
        Else Ter := T_GRASS;
        If (Ter = T_GRASS) And (Tm > 80) And (Rain < 150) Then Ter := T_PLAINS;
        T^[I].Ter := Ter;
      End
      Else If (Lat > 88) And (Hash(X, Y, 41) Mod 100 < 70) Then T^[I].Feat := F_ICE
      Else If (Lat > 80) And (Hash(X, Y, 43) Mod 100 < 25) Then T^[I].Feat := F_ICE;
      GenR^[I] := Tm;
    End;
End;

{ ---- rivieres : un sommet est (case, coin) ; le coin K est entre les
  aretes K-1 et K-2 (aretes : 0 E ... 5 NE ; l'arete D va du coin D+1 au
  coin D+2) ---- }

Procedure SetRiver(I, D : LongInt);
Var N : LongInt;
Begin
  N := Nb(I, D);
  If N < 0 Then Exit;
  T^[I].River := T^[I].River Or (1 Shl D);
  T^[N].River := T^[N].River Or (1 Shl ((D + 3) Mod 6));
End;

Function VertH(I, K : LongInt) : LongInt;
Var A, B, H : LongInt;
Begin
  A := Nb(I, (K + 4) Mod 6); B := Nb(I, (K + 5) Mod 6);
  H := GenH^[I];
  If A >= 0 Then H := H + GenH^[A] Else H := H - 500;
  If B >= 0 Then H := H + GenH^[B] Else H := H - 500;
  VertH := H;
End;

Function VertWet(I, K : LongInt) : Boolean;
Var A, B : LongInt;
Begin
  A := Nb(I, (K + 4) Mod 6); B := Nb(I, (K + 5) Mod 6);
  VertWet := IsWater(I) Or (A < 0) Or (B < 0) Or IsWater(A) Or IsWater(B);
End;

Procedure GenRivers;
Var R, NR, Tries, I, K, Steps, Bi, Bk, Bd, Bh, H, A, B, Da, Ci, Ck, Cd, Ni, Nk, J, Len : LongInt;
  EI, ED : Array[0..63] Of LongInt; Ok : Boolean;
Begin
  NR := 0;
  For I := 0 To MapN - 1 Do If IsLand(I) Then Inc(NR);
  NR := NR Div 45 + 2;
  Tries := 0; R := 0;
  While (R < NR) And (Tries < NR * 20) Do
  Begin
    Inc(Tries);
    I := Rnd(MapN);
    If Not IsLand(I) Or (T^[I].Elev = E_FLAT) Or (T^[I].Ter = T_SNOW) Or (T^[I].Ter = T_DESERT) And (Rnd(3) > 0) Then Continue;
    K := Rnd(6);
    Ci := I; Ck := K;
    Len := 0; Ok := False;
    For Steps := 0 To 40 Do
    Begin
      If VertWet(Ci, Ck) Then
      Begin
        Ok := Len >= 3;
        Break;
      End;
      { trois aretes partent du sommet : deux de la case Ci, une entre ses deux voisins }
      Bh := VertH(Ci, Ck); Bi := -1; Bk := 0; Bd := 0;
      { arete Ck-1 de Ci : vers le coin Ck+1 }
      Cd := (Ck + 5) Mod 6;
      H := VertH(Ci, (Ck + 1) Mod 6);
      If H < Bh Then Begin Bh := H; Bi := Ci; Bk := (Ck + 1) Mod 6; Bd := Cd; End;
      { arete Ck-2 de Ci : vers le coin Ck-1 }
      Cd := (Ck + 4) Mod 6;
      H := VertH(Ci, (Ck + 5) Mod 6);
      If H < Bh Then Begin Bh := H; Bi := Ci; Bk := (Ck + 5) Mod 6; Bd := Cd; End;
      { arete entre A (dir Ck-2) et B (dir Ck-1) }
      A := Nb(Ci, (Ck + 4) Mod 6); B := Nb(Ci, (Ck + 5) Mod 6);
      If (A >= 0) And (B >= 0) Then
      Begin
        Da := DirTo(A, B);
        If Da >= 0 Then
        Begin
          { le sommet commun est le coin Da+1 ou Da+2 de A ; l'autre bout est l'autre coin }
          If (Nb(A, (Da + 1 + 4) Mod 6) = Ci) Or (Nb(A, (Da + 1 + 5) Mod 6) = Ci) Then Nk := (Da + 2) Mod 6
          Else Nk := (Da + 1) Mod 6;
          H := VertH(A, Nk);
          If H < Bh Then Begin Bh := H; Bi := A; Bk := Nk; Bd := Da; End;
        End;
      End;
      If Bi < 0 Then Break;
      { l'arete choisie : celle de la case de depart vers le nouveau sommet }
      If Bi = Ci Then
      Begin
        EI[Len] := Ci; ED[Len] := Bd;
      End
      Else
      Begin
        EI[Len] := A; ED[Len] := Bd;
      End;
      Inc(Len);
      If Len > 60 Then Break;
      Ci := Bi; Ck := Bk;
    End;
    If Ok Then
    Begin
      For J := 0 To Len - 1 Do SetRiver(EI[J], ED[J]);
      Inc(R);
    End;
  End;
End;

Procedure GenFeatures;
Var I, X, Y, Rain, Tm, H : LongInt;
Begin
  For I := 0 To MapN - 1 Do
  Begin
    If Not IsLand(I) Or (T^[I].Elev = E_MOUNT) Then Continue;
    X := I Mod MapW; Y := I Div MapW;
    Rain := GenRain^[I]; Tm := GenR^[I];
    H := Hash(X, Y, 51 + GenSeed) Mod 100;
    Case T^[I].Ter Of
      T_GRASS, T_PLAINS :
        Begin
          If (Tm > 78) And (Rain > 140) And (H < 75) Then T^[I].Feat := F_JUNGLE
          Else If (Rain > 150) And (H < 65) Then T^[I].Feat := F_FOREST
          Else If (Rain > 128) And (H < 22) Then T^[I].Feat := F_FOREST
          Else If (T^[I].Ter = T_GRASS) And (T^[I].Elev = E_FLAT) And (Rain > 185) And (H < 30) Then
            T^[I].Feat := F_MARSH;
        End;
      T_TUNDRA : If (Rain > 120) And (H < 45) Then T^[I].Feat := F_FOREST;
      T_DESERT :
        Begin
          If (T^[I].River <> 0) And (T^[I].Elev = E_FLAT) Then T^[I].Feat := F_FLOOD
          Else If (T^[I].Elev = E_FLAT) And (H < 3) Then T^[I].Feat := F_OASIS;
        End;
    End;
  End;
  { atolls }
  For I := 0 To MapN - 1 Do
    If (T^[I].Ter = T_COAST) And (T^[I].Feat = F_NONE) And (AbsI((I Div MapW) * 2 - MapH) < MapH Div 2) And
       (Hash(I, 7, GenSeed) Mod 100 < 2) Then T^[I].Feat := F_ATOLL;
End;

Function ResOk(R, I : LongInt) : Boolean;
Var M, B : LongInt;
Begin
  M := ResTerr[R];
  B := 1 Shl T^[I].Ter;
  If T^[I].Elev = E_HILL Then B := B Or $100;
  Case T^[I].Feat Of
    F_FOREST : B := $200;
    F_JUNGLE : B := $400;
    F_MARSH : B := $800;
    F_FLOOD : B := $1000;
    F_OASIS, F_ICE, F_ATOLL : B := 0;
  End;
  If T^[I].Feat >= F_NW Then B := 0;
  If T^[I].Elev = E_MOUNT Then B := 0;
  ResOk := (M And B) <> 0;
End;

Procedure GenResources;
Var I, R, K, N, Pick : LongInt; Cand : Array[0..NRES - 1] Of LongInt;
Begin
  For I := 0 To MapN - 1 Do
  Begin
    If (T^[I].Feat = F_ICE) Or (T^[I].Elev = E_MOUNT) Then Continue;
    If T^[I].Ter = T_OCEAN Then Continue;
    K := Rnd(100);
    If IsWater(I) Then
    Begin
      If K < 11 Then T^[I].Res := RS_FISH
      Else If (K < 13) And (T^[I].Ter = T_COAST) Then T^[I].Res := RS_PEARL;
      Continue;
    End;
    If K >= 17 Then Continue;
    N := 0;
    For R := 1 To NRES - 1 Do
      If (R <> RS_FISH) And (R <> RS_PEARL) And ResOk(R, I) Then
      Begin
        Cand[N] := R; Inc(N);
        { les ressources de base sont plus frequentes }
        If (ResKind[R] = RK_BONUS) And (N < NRES) Then Begin Cand[N] := R; Inc(N); End;
      End;
    If N = 0 Then Continue;
    Pick := Cand[Rnd(N)];
    T^[I].Res := Pick;
    If ResKind[Pick] = RK_STRAT Then
    Begin
      If (Pick = RS_IRON) Or (Pick = RS_HORSE) Then T^[I].ResQ := 2 + Rnd(3)
      Else T^[I].ResQ := 1 + Rnd(3);
    End
    Else T^[I].ResQ := 1;
  End;
End;

{ merveilles naturelles }
Procedure GenWonders;
Var K, Want, Tries, I, NW, D, N, Ok : LongInt;
Begin
  Want := Clamp(MapSize + 3, 2, NNW);
  NW := 0; Tries := 0;
  While (NW < Want) And (Tries < 4000) Do
  Begin
    Inc(Tries);
    K := Rnd(NNW);
    { deja placee ? }
    Ok := 1;
    For I := 0 To MapN - 1 Do
      If T^[I].Feat = F_NW + K Then Ok := 0;
    If Ok = 0 Then Continue;
    I := Rnd(MapN);
    If (T^[I].Flags And TF_START) <> 0 Then Continue;
    Case K Of
      0, 1 : If Not IsLand(I) Or (T^[I].Elev = E_FLAT) Then Continue;
      2, 3, 5 : If Not IsLand(I) Or (T^[I].Elev = E_MOUNT) Then Continue;
      4 : If T^[I].Ter <> T_COAST Then Continue;
      6 : If Not IsLand(I) Or ((T^[I].Flags And TF_COASTAL) = 0) Then Continue;
      7 : If Not IsLand(I) Or (T^[I].River = 0) Then Continue;
    End;
    { pas a cote d'une autre merveille }
    Ok := 1;
    For D := 0 To 5 Do
    Begin
      N := Nb(I, D);
      If (N >= 0) And (T^[N].Feat >= F_NW) Then Ok := 0;
    End;
    If Ok = 0 Then Continue;
    T^[I].Feat := F_NW + K;
    T^[I].Res := 0;
    If K <> 4 Then T^[I].Elev := E_FLAT;
    Inc(NW);
  End;
End;

{ valeur d'un emplacement de ville (rendements du rayon 2) }
Function SiteValue(I : LongInt) : LongInt;
Var K, J, V, F, P : LongInt;
Begin
  V := 0;
  If Not IsLand(I) Or Impassable(I) Or (T^[I].Feat = F_MARSH) Then
  Begin
    SiteValue := -1000;
    Exit;
  End;
  For K := 0 To 18 Do
  Begin
    J := RingTile(I, K);
    If J < 0 Then Continue;
    F := TerFood[T^[J].Ter]; P := TerProd[T^[J].Ter];
    If T^[J].Elev = E_HILL Then Begin F := 0; P := 2; End;
    If T^[J].Elev = E_MOUNT Then Begin F := 0; P := 0; End;
    If T^[J].Feat = F_FOREST Then Begin F := 1; P := 1; End;
    If T^[J].Feat = F_JUNGLE Then Begin F := 1; P := 0; End;
    If T^[J].Feat = F_FLOOD Then F := F + 2;
    If T^[J].Feat = F_OASIS Then F := F + 3;
    If T^[J].Ter = T_OCEAN Then F := 1;
    If T^[J].Res > 0 Then
    Begin
      F := F + ResFood[T^[J].Res]; P := P + ResProd[T^[J].Res];
      If ResKind[T^[J].Res] = RK_LUX Then V := V + 6;
      If ResKind[T^[J].Res] = RK_STRAT Then V := V + 3;
    End;
    If T^[J].River <> 0 Then V := V + 1;
    V := V + F * 3 + P * 2;
    If K = 0 Then V := V + F * 2 + P;
  End;
  If (T^[I].Flags And TF_FRESH) <> 0 Then V := V + 10;
  If (T^[I].Flags And TF_COASTAL) <> 0 Then V := V + 6;
  If T^[I].Elev = E_HILL Then V := V + 6;
  If T^[I].Ter = T_DESERT Then V := V - 8;
  If T^[I].Ter = T_SNOW Then V := V - 25;
  If T^[I].Ter = T_TUNDRA Then V := V - 8;
  SiteValue := V;
End;

Var
  StartT : Array[0..MAXPL - 1] Of LongInt;

{ choix des departs : candidats echantillonnes, puis le plus eloigne des
  departs deja choisis (pondere par la valeur) }
Procedure GenStarts;
Var NCand, I, K, J, P, Best, Bv, V, Md, D, Tries, Ar, NPick, MinA : LongInt;
  CandT, CandV : Array[0..799] Of LongInt; ASz : PLA;
Begin
  ASz := MemGet(4 * 4200);
  For I := 0 To MapN - 1 Do
    If (T^[I].Area > 0) And (T^[I].Area < 4096) Then Inc(ASz^[T^[I].Area]);
  NCand := 0; Tries := 0;
  If (WorldT = W_ISLANDS) Or (WorldT = W_ARCHIPEL) Then MinA := 6 Else MinA := 24;
  While (NCand < 800) And (Tries < 30000) Do
  Begin
    Inc(Tries);
    I := Rnd(MapN);
    If Not IsLand(I) Or Impassable(I) Then Continue;
    If (I Div MapW < 3) Or (I Div MapW > MapH - 4) Then Continue;
    If ASz^[T^[I].Area] < MinA Then Continue;
    V := SiteValue(I);
    If V < 40 Then Continue;
    CandT[NCand] := I; CandV[NCand] := V; Inc(NCand);
  End;
  NPick := NCivs + NCSs;
  For P := 0 To MAXPL - 1 Do StartT[P] := -1;
  For K := 0 To NPick - 1 Do
  Begin
    If K < NCivs Then P := K Else P := MAXCIV + K - NCivs;
    Best := -1; Bv := -MaxLongInt;
    For I := 0 To NCand - 1 Do
    Begin
      Md := 99;
      For J := 0 To K - 1 Do
      Begin
        If J < NCivs Then D := StartT[J] Else D := StartT[MAXCIV + J - NCivs];
        If D >= 0 Then
        Begin
          D := HexDist(CandT[I], D);
          If D < Md Then Md := D;
        End;
      End;
      If Md < 4 Then Continue;
      If K < NCivs Then V := Md * 12 + CandV[I] Div 2 Else V := MinI(Md, 9) * 12 + CandV[I] Div 3;
      V := V + Rnd(10);
      If V > Bv Then Begin Bv := V; Best := I; End;
    End;
    If Best < 0 Then
    Begin
      { carte trop petite : n'importe quelle terre libre }
      For Tries := 0 To 5000 Do
      Begin
        I := Rnd(MapN);
        If IsLand(I) And Not Impassable(I) And ((T^[I].Flags And TF_START) = 0) Then
        Begin
          StartT[P] := I;
          Break;
        End;
      End;
    End
    Else StartT[P] := CandT[Best];
    If StartT[P] >= 0 Then
    Begin
      T^[StartT[P]].Flags := T^[StartT[P]].Flags Or TF_START;
      { le depart n'est pas une montagne, ni marais, ni foret dense au centre }
      T^[StartT[P]].Feat := F_NONE;
      If T^[StartT[P]].Elev = E_MOUNT Then T^[StartT[P]].Elev := E_HILL;
      If T^[StartT[P]].Ter = T_SNOW Then T^[StartT[P]].Ter := T_TUNDRA;
    End;
  End;
  Dummy := DosFreeMem(LongInt(ASz));
End;

{ vestiges anciens et premiers campements barbares }
Procedure GenRuins;
Var N, K, I, P, Ok, Tries : LongInt;
Begin
  N := 0;
  For I := 0 To MapN - 1 Do If IsLand(I) Then Inc(N);
  N := N Div 55;
  Tries := 0; K := 0;
  While (K < N) And (Tries < N * 30) Do
  Begin
    Inc(Tries);
    I := Rnd(MapN);
    If Not IsLand(I) Or Impassable(I) Or (T^[I].Res > 0) Or (T^[I].Imp <> 0) Then Continue;
    Ok := 1;
    For P := 0 To MAXPL - 1 Do
      If (StartT[P] >= 0) And (HexDist(I, StartT[P]) < 4) Then Ok := 0;
    If Ok = 0 Then Continue;
    T^[I].Imp := I_RUINS;
    Inc(K);
  End;
End;

Procedure GenerateMap;
Var I : LongInt;
Begin
  GenSeed := Seed And $FFFF;
  GenH := MemGet(MapN * 4); GenR := MemGet(MapN * 4); GenRain := MemGet(MapN * 4);
  BuildNb;
  GenShape;
  GenAreas;
  GenCoast;
  GenRelief;
  GenClimate;
  GenRivers;
  CalcFresh;
  GenFeatures;
  GenResources;
  GenWonders;
  GenAreas;
  CalcFresh;
  GenStarts;
  GenRuins;
  Dummy := DosFreeMem(LongInt(GenH)); Dummy := DosFreeMem(LongInt(GenR)); Dummy := DosFreeMem(LongInt(GenRain));
End;

{ ==================================================================== }
{ Partie 9 : brouillard de guerre a trois etats                         }
{ ==================================================================== }
{ Pour chaque civilisation et chaque case : bit 15 = exploree, bits 0-14
  = nombre de regards (unites, villes, cases du territoire). Une unite qui
  arrive ajoute son regard, celle qui part le retire : rien n'est
  recalcule pour toute la carte, sauf quand le relief change (foret
  abattue), par RecalcSight. Ligne de vue : collines, montagnes, forets et
  jungles cachent ce qui est derriere, sauf depuis une hauteur. }

Var
  SightDirty : LongInt;                 { 1 : la vue du joueur humain a change }

Procedure Meet(A, B : LongInt); Forward;

Function Visible(P, I : LongInt) : Boolean;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Visible := True
  Else Visible := (Seen[P]^[I] And $7FFF) <> 0;
End;

Function Explored(P, I : LongInt) : Boolean;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Explored := True
  Else Explored := (Seen[P]^[I] And $8000) <> 0;
End;

Function Blocks(I : LongInt) : Boolean;
Begin
  Blocks := (T^[I].Elev >= E_HILL) Or (T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat >= F_NW);
End;

Function Tall(I : LongInt) : Boolean;
Begin
  Tall := (T^[I].Elev >= E_HILL) Or (T^[I].Feat >= F_NW);
End;

Procedure SeeTile(P, I, Delta : LongInt);
Var V, U2, Cn : LongInt;
Begin
  V := Seen[P]^[I];
  If Delta > 0 Then
  Begin
    If (V And $7FFF) = 0 Then
    Begin
      If P = HumanP Then SightDirty := 1;
      { premier regard : rencontre d'une autre civilisation ? }
      U2 := T^[I].UM;
      If U2 < 0 Then U2 := T^[I].UC;
      If (U2 >= 0) And (U^[U2].Own <> P) Then Meet(P, U^[U2].Own);
      Cn := T^[I].City;
      If (Cn >= 0) And ((T^[I].Flags And TF_CITY) <> 0) And (C^[Cn].Own <> P) Then Meet(P, C^[Cn].Own);
    End;
    Seen[P]^[I] := (V + 1) Or $8000;
  End
  Else
  Begin
    If (V And $7FFF) > 0 Then
    Begin
      Seen[P]^[I] := V - 1;
      If ((V - 1) And $7FFF) = 0 Then If P = HumanP Then SightDirty := 1;
    End;
  End;
End;

{ ajoute (Delta = 1) ou retire (-1) le regard de rayon R depuis I }
Procedure AddSight(P, I, R, Delta : LongInt);
Var K, J, D, N, Nn, Hi, Ok, Cnt : LongInt; V2 : Array[0..36] Of Byte;
Begin
  If (P < 0) Or (P >= MAXCIV) Or (I < 0) Then Exit;
  If R > 3 Then R := 3;
  Hi := Ord(T^[I].Elev >= E_HILL);
  SeeTile(P, I, Delta);
  If R < 1 Then Exit;
  Cnt := 7;
  If R >= 2 Then Cnt := 19;
  If R >= 3 Then Cnt := 37;
  For K := 0 To 36 Do V2[K] := 0;
  For K := 1 To Cnt - 1 Do
  Begin
    J := RingTile(I, K);
    If J < 0 Then Continue;
    If K <= 6 Then Ok := 1
    Else
    Begin
      Ok := 0;
      If (Hi <> 0) Or Tall(J) Then Ok := 1
      Else
      Begin
        { une case intermediaire (voisine des deux, deja vue) qui ne cache pas }
        For D := 0 To 5 Do
        Begin
          N := Nb(J, D);
          If (N >= 0) And (Ok = 0) Then
            For Nn := 1 To Cnt - 1 Do
              If (Nn < K) And (V2[Nn] <> 0) And (RingTile(I, Nn) = N) Then
              Begin
                If (Nn <= 6) Or Not Blocks(N) Then
                  If Not Blocks(N) Then Ok := 1;
              End;
        End;
      End;
    End;
    If Ok <> 0 Then
    Begin
      V2[K] := 1;
      SeeTile(P, J, Delta);
    End;
  End;
End;

{ ==================================================================== }
{ Partie 10 : unites, deplacement, zone de controle, A*                 }
{ ==================================================================== }

Const
  MC_ALL = 1000;                        { le pas consomme tout le deplacement }
  WI_ROAD = 30; WI_RAIL = 31; WI_CHOP = 32; WI_REPAIR = 33;

Var
  FreeHint, UnitCountAll : LongInt;
  { recherche de chemin : tableaux par case, remis a zero par generation }
  PGen, PG, PFrom, PRem, PClosed : PLA;
  PGenCur : LongInt;
  HeapT, HeapF : PLA;
  HeapN, PathNodes, PathCalls : LongInt;

Function UnitIsCivil(K : LongInt) : Boolean;
Begin
  UnitIsCivil := UClass[U^[K].Typ] = UC_CIVIL;
End;

Function TypeNaval(Ty : LongInt) : Boolean;
Begin
  TypeNaval := (UFlags[Ty] And UF_SEA) <> 0;
End;

Function UnitNaval(K : LongInt) : Boolean;
Begin
  UnitNaval := (UFlags[U^[K].Typ] And UF_SEA) <> 0;
End;

Function HasPromo(K, P : LongInt) : Boolean;
Begin
  HasPromo := (U^[K].Promo And (1 Shl P)) <> 0;
End;

Function MaxMoves(K : LongInt) : LongInt;
Var M, Ty, Cv : LongInt;
Begin
  Ty := U^[K].Typ;
  M := UMove[Ty];
  If HasPromo(K, PR_MOBIL) Then Inc(M);
  Cv := -1;
  If IsMajor(U^[K].Own) Then Cv := Pl[U^[K].Own].Civ;
  If (Cv = 10) And ((UClass[Ty] = UC_MOUNTED) Or (UClass[Ty] = UC_MRANGED)) Then Inc(M);
  If (Cv = 5) And TypeNaval(Ty) Then Inc(M);
  If TypeNaval(Ty) And (U^[K].Own < MAXCIV) And (PE(U^[K].Own, EF_NAVAL) > 0) Then Inc(M);
  If (U^[K].Flags And UFL_EMB) <> 0 Then
  Begin
    M := 2;
    If HasTech(U^[K].Own, TK_NAVI) Then M := 3;
    If HasTech(U^[K].Own, TK_CMBU) Then M := 4;
  End;
  MaxMoves := M * MV;
End;

Function SightRange(K : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 2;
  If (UFlags[U^[K].Typ] And (UF_IGNTER Or UF_SIGHT)) <> 0 Then Inc(R);
  If UClass[U^[K].Typ] = UC_RECON Then R := 3;
  If IsMajor(U^[K].Own) And (Pl[U^[K].Own].Civ = 11) Then Inc(R);
  If (Pl[U^[K].Own].Civ = 5) And IsMajor(U^[K].Own) And UnitNaval(K) Then Inc(R);
  If (U^[K].Pos >= 0) And (T^[U^[K].Pos].Elev = E_HILL) And Not UnitNaval(K) Then Inc(R);
  If R > 3 Then R := 3;
  SightRange := R;
End;

{ case voisine d'une unite militaire ennemie ou d'une ville ennemie }
Function InZoc(P, I : LongInt) : Boolean;
Var D, N, M : LongInt;
Begin
  InZoc := False;
  For D := 0 To 5 Do
  Begin
    N := Nb(I, D);
    If N < 0 Then Continue;
    M := T^[N].UM;
    If (M >= 0) And AtWar(P, U^[M].Own) And Not UnitNaval(M) Then
    Begin
      InZoc := True;
      Exit;
    End;
    If ((T^[N].Flags And TF_CITY) <> 0) And AtWar(P, C^[T^[N].City].Own) Then
    Begin
      InZoc := True;
      Exit;
    End;
  End;
End;

{ le joueur P peut-il entrer sur le territoire de la case I ? }
Function MayEnterTerritory(P, I : LongInt) : Boolean;
Var O : LongInt;
Begin
  O := T^[I].Owner - 1;
  MayEnterTerritory := True;
  If (O < 0) Or (O = P) Or (P = BARB) Or (O = BARB) Then Exit;
  If Not IsMajor(O) Or Not IsMajor(P) Then Exit;
  If AtWar(P, O) Then Exit;
  If (Rel^[P, O].Flags And RF_OPEN) <> 0 Then Exit;
  MayEnterTerritory := False;
End;

{ cout du pas de A vers son voisin B pour une unite du type Ty du joueur
  P (unites MV) ; -1 : impossible ; MC_ALL : tout le deplacement }
Function StepCost(Ty, P, A, B : LongInt) : LongInt;
Var Cst, D, Fl : LongInt; WA, WB : Boolean;
Begin
  StepCost := -1;
  If B < 0 Then Exit;
  Fl := UFlags[Ty];
  WA := IsWater(A); WB := IsWater(B);
  If (Fl And UF_SEA) <> 0 Then
  Begin
    { navires : l'eau, ou une ville amie de la cote }
    If Not WB Then
    Begin
      If ((T^[B].Flags And TF_CITY) <> 0) And (C^[T^[B].City].Own = P) Then StepCost := MV;
      Exit;
    End;
    If T^[B].Feat = F_ICE Then Exit;
    If ((Fl And UF_COAST) <> 0) And (T^[B].Ter = T_OCEAN) Then Exit;
    If (T^[B].Ter = T_OCEAN) And (P >= 0) And (P < BARB) And Not HasTech(P, TK_ASTR) And (UClass[Ty] = UC_CIVIL) Then Exit;
    StepCost := MV;
    Exit;
  End;
  { unites terrestres }
  If Impassable(B) Then Exit;
  If WB Then
  Begin
    { embarquement }
    If (P < 0) Or (P >= BARB) Then Exit;
    If Not HasTech(P, TK_OPTI) Then Exit;
    If (T^[B].Ter = T_OCEAN) And Not HasTech(P, TK_ASTR) Then Exit;
    If WA Then StepCost := MV Else StepCost := MC_ALL;
    Exit;
  End;
  If WA Then
  Begin
    StepCost := MC_ALL;
    Exit;
  End;
  { routes et chemins de fer }
  If (T^[A].Road >= 1) And (T^[B].Road >= 1) And (T^[A].Pill And 2 = 0) And (T^[B].Pill And 2 = 0) Then
  Begin
    If (T^[A].Road = 2) And (T^[B].Road = 2) Then Cst := 3 Else Cst := MV Div 3;
    { traversee de riviere sur un pont (ingenierie) }
    D := DirTo(A, B);
    If (D >= 0) And ((T^[A].River And (1 Shl D)) <> 0) And Not HasTech(P, TK_ENGI) Then Cst := MC_ALL;
    StepCost := Cst;
    Exit;
  End;
  If (Fl And UF_IGNTER) <> 0 Then Cst := MV
  Else
  Begin
    Cst := MV;
    If (T^[B].Elev = E_HILL) Or (T^[B].Feat = F_FOREST) Or (T^[B].Feat = F_JUNGLE) Or (T^[B].Feat = F_MARSH) Then
      Cst := 2 * MV;
  End;
  D := DirTo(A, B);
  If (D >= 0) And ((T^[A].River And (1 Shl D)) <> 0) And ((Fl And UF_IGNTER) = 0) Then Cst := MC_ALL;
  StepCost := Cst;
End;

{ ---- creation et suppression ---- }

Function UnitAt(I : LongInt; Civil : Boolean) : LongInt;
Begin
  If Civil Then UnitAt := T^[I].UC Else UnitAt := T^[I].UM;
End;

Procedure PlaceOnTile(K : LongInt);
Var I : LongInt;
Begin
  I := U^[K].Pos;
  If UnitIsCivil(K) Then T^[I].UC := K Else T^[I].UM := K;
End;

Procedure LiftFromTile(K : LongInt);
Var I : LongInt;
Begin
  I := U^[K].Pos;
  If I < 0 Then Exit;
  If T^[I].UC = K Then T^[I].UC := -1;
  If T^[I].UM = K Then T^[I].UM := -1;
End;

Procedure UpdateEmbark(K : LongInt);
Begin
  If UnitNaval(K) Then Exit;
  If IsWater(U^[K].Pos) Then U^[K].Flags := U^[K].Flags Or UFL_EMB
  Else U^[K].Flags := U^[K].Flags And Not UFL_EMB;
End;

Function NewUnit(Ty, P, I : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  NewUnit := -1;
  K := -1;
  For J := 0 To MAXU - 1 Do
  Begin
    If U^[(FreeHint + J) Mod MAXU].Alive = 0 Then
    Begin
      K := (FreeHint + J) Mod MAXU;
      Break;
    End;
  End;
  If K < 0 Then Exit;
  FreeHint := (K + 1) Mod MAXU;
  FillChar(U^[K], SizeOf(TUnit), 0);
  U^[K].Alive := 1; U^[K].Typ := Ty; U^[K].Own := P; U^[K].HP := 100; U^[K].Pos := I;
  U^[K].Op := -1; U^[K].Cargo := -1; U^[K].OrdT := -1;
  Inc(NextId); U^[K].Id := NextId;
  U^[K].Flags := UFL_NEW;
  If K >= NU Then NU := K + 1;
  UpdateEmbark(K);
  U^[K].Mv := MaxMoves(K);
  PlaceOnTile(K);
  AddSight(P, I, SightRange(K), 1);
  If (URes[Ty] > 0) And (P >= 0) Then Inc(ResUsed[P, URes[Ty]]);
  Inc(Pl[P].NUnit);
  NewUnit := K;
End;

Procedure KillUnit(K : LongInt);
Var P : LongInt;
Begin
  If U^[K].Alive = 0 Then Exit;
  P := U^[K].Own;
  AddSight(P, U^[K].Pos, SightRange(K), -1);
  LiftFromTile(K);
  If (URes[U^[K].Typ] > 0) And (ResUsed[P, URes[U^[K].Typ]] > 0) Then Dec(ResUsed[P, URes[U^[K].Typ]]);
  U^[K].Alive := 0;
  Dec(Pl[P].NUnit);
  If U^[K].Op >= 0 Then
    If Ops[U^[K].Op].Size > 0 Then Dec(Ops[U^[K].Op].Size);
End;

{ ---- tas binaire de la recherche de chemin ---- }

Procedure HeapPush(Tl, F : LongInt);
Var I, P, Tt, Tf : LongInt;
Begin
  If HeapN >= MAXN Then Exit;
  I := HeapN; Inc(HeapN);
  HeapT^[I] := Tl; HeapF^[I] := F;
  While I > 0 Do
  Begin
    P := (I - 1) Div 2;
    If HeapF^[P] <= HeapF^[I] Then Break;
    Tt := HeapT^[P]; Tf := HeapF^[P];
    HeapT^[P] := HeapT^[I]; HeapF^[P] := HeapF^[I];
    HeapT^[I] := Tt; HeapF^[I] := Tf;
    I := P;
  End;
End;

Function HeapPop : LongInt;
Var I, L, R, M, Tt, Tf : LongInt;
Begin
  HeapPop := HeapT^[0];
  Dec(HeapN);
  If HeapN <= 0 Then Exit;
  HeapT^[0] := HeapT^[HeapN]; HeapF^[0] := HeapF^[HeapN];
  I := 0;
  While True Do
  Begin
    L := I * 2 + 1; R := L + 1; M := I;
    If (L < HeapN) And (HeapF^[L] < HeapF^[M]) Then M := L;
    If (R < HeapN) And (HeapF^[R] < HeapF^[M]) Then M := R;
    If M = I Then Break;
    Tt := HeapT^[M]; Tf := HeapF^[M];
    HeapT^[M] := HeapT^[I]; HeapF^[M] := HeapF^[I];
    HeapT^[I] := Tt; HeapF^[I] := Tf;
    I := M;
  End;
End;

Procedure NewSearch;
Begin
  Inc(PGenCur);
  If PGenCur > 2000000000 Then PGenCur := 1;
  HeapN := 0;
End;

{ A* pour l'unite K vers la case Goal. Rend le nombre de tours (0 : ce
  tour-ci) ou -1. Le chemin (les PATHMAX premiers pas) est garde dans
  UPath. Attack : la case d'arrivee peut porter un ennemi. MaxNodes :
  limite de noeuds (cout borne). }
Function FindPath(K, Goal, MaxNodes : LongInt; Attack : Boolean) : LongInt;
Var Start, P, Ty, Mm, Cur, D, Nn, G, Tn, Rem, Cst, NG, Nodes, Steps, I, M, J, HMul, Civ : LongInt;
  Zc, ZcN, Hum : Boolean; Buf : Array[0..511] Of LongInt; Nbf : LongInt;
Begin
  FindPath := -1;
  Inc(PathCalls);
  Start := U^[K].Pos; P := U^[K].Own; Ty := U^[K].Typ;
  U^[K].PLen := 0; U^[K].PPos := 0;
  If (Goal < 0) Or (Goal = Start) Then Exit;
  Mm := MaxMoves(K);
  If Mm <= 0 Then Exit;
  Hum := P = HumanP;
  Civ := Ord(UnitIsCivil(K));
  HMul := 20;
  NewSearch;
  PGen^[Start] := PGenCur; PG^[Start] := Mm - U^[K].Mv; PRem^[Start] := U^[K].Mv; PFrom^[Start] := -1;
  PClosed^[Start] := 0;
  HeapPush(Start, PG^[Start] + HexDist(Start, Goal) * HMul);
  Nodes := 0;
  While HeapN > 0 Do
  Begin
    Cur := HeapPop;
    If (PGen^[Cur] = PGenCur) And (PClosed^[Cur] = PGenCur) Then Continue;
    PClosed^[Cur] := PGenCur;
    If Cur = Goal Then Break;
    Inc(Nodes);
    If Nodes > MaxNodes Then Break;
    G := PG^[Cur]; Rem := PRem^[Cur];
    Tn := G Div Mm;
    If Rem <= 0 Then
    Begin
      Inc(Tn); Rem := Mm;
    End;
    Zc := InZoc(P, Cur);
    For D := 0 To 5 Do
    Begin
      Nn := NbT^[Cur * 6 + D];
      If Nn < 0 Then Continue;
      If (PGen^[Nn] = PGenCur) And (PClosed^[Nn] = PGenCur) Then Continue;
      Cst := StepCost(Ty, P, Cur, Nn);
      If Cst < 0 Then Continue;
      { cases inconnues du joueur humain : supposees praticables }
      If Hum And Not Explored(P, Nn) Then Cst := MV;
      If Not MayEnterTerritory(P, Nn) Then Continue;
      { unites et villes etrangeres }
      M := T^[Nn].UM;
      If (M >= 0) And (U^[M].Own <> P) Then
      Begin
        If Not ((Nn = Goal) And Attack) Then Continue;
      End;
      If (Civ = 1) And (T^[Nn].UC >= 0) And (U^[T^[Nn].UC].Own <> P) Then Continue;
      If (Civ = 1) And (M >= 0) And (U^[M].Own <> P) Then Continue;
      If ((T^[Nn].Flags And TF_CITY) <> 0) And (C^[T^[Nn].City].Own <> P) Then
        If Not ((Nn = Goal) And Attack) Then Continue;
      ZcN := Zc And InZoc(P, Nn) And (Civ = 0);
      If ZcN Or (Cst >= MC_ALL) Then NG := Tn * Mm + Mm
      Else NG := Tn * Mm + (Mm - MaxI(0, Rem - Cst));
      { case occupee par une unite amie : on la contourne si possible ; au
        premier pas, elle bloque (on ne peut pas s'y arreter) }
      If (M >= 0) And (Nn <> Goal) And (Civ = 0) And (U^[M].Own = P) Then
      Begin
        If Cur = Start Then Continue;
        NG := NG + Mm Div 2;
      End;
      If (PGen^[Nn] <> PGenCur) Or (NG < PG^[Nn]) Then
      Begin
        PGen^[Nn] := PGenCur; PClosed^[Nn] := 0;
        PG^[Nn] := NG; PFrom^[Nn] := Cur;
        If ZcN Or (Cst >= MC_ALL) Then PRem^[Nn] := 0 Else PRem^[Nn] := MaxI(0, Rem - Cst);
        HeapPush(Nn, NG + HexDist(Nn, Goal) * HMul);
      End;
    End;
  End;
  PathNodes := PathNodes + Nodes;
  If (PGen^[Goal] <> PGenCur) Or (PClosed^[Goal] <> PGenCur) Then Exit;
  { remonte le chemin }
  Nbf := 0; I := Goal;
  While (I <> Start) And (I >= 0) And (Nbf < 512) Do
  Begin
    Buf[Nbf] := I; Inc(Nbf);
    I := PFrom^[I];
  End;
  Steps := MinI(Nbf, PATHMAX);
  For J := 0 To Steps - 1 Do UPath^[K * PATHMAX + J] := Buf[Nbf - 1 - J];
  U^[K].PLen := Steps; U^[K].PPos := 0;
  FindPath := PG^[Goal] Div Mm;
End;

Procedure RuinsReward(K : LongInt); Forward;
Procedure CampCleared(K, I : LongInt); Forward;

{ deplace l'unite K sur sa voisine B (sans combat) ; rend False si le pas
  est impossible }
Function StepUnit(K, B : LongInt) : Boolean;
Var A, P, Cst, Q, R : LongInt; Zc : Boolean;
Begin
  StepUnit := False;
  A := U^[K].Pos; P := U^[K].Own;
  If (U^[K].Mv <= 0) Or (B < 0) Then Exit;
  Cst := StepCost(U^[K].Typ, P, A, B);
  If Cst < 0 Then Exit;
  If Not MayEnterTerritory(P, B) Then Exit;
  If UnitIsCivil(K) Then
  Begin
    If T^[B].UC >= 0 Then Exit;
    If (T^[B].UM >= 0) And (U^[T^[B].UM].Own <> P) Then Exit;
  End
  Else
  Begin
    If T^[B].UM >= 0 Then Exit;
    { une unite civile ennemie seule est capturee }
    If (T^[B].UC >= 0) And (U^[T^[B].UC].Own <> P) Then
    Begin
      If Not AtWar(P, U^[T^[B].UC].Own) Then Exit;
    End;
  End;
  If ((T^[B].Flags And TF_CITY) <> 0) And (C^[T^[B].City].Own <> P) Then Exit;
  Zc := (Not UnitIsCivil(K)) And InZoc(P, A) And InZoc(P, B);
  R := SightRange(K);
  AddSight(P, A, R, -1);
  LiftFromTile(K);
  U^[K].Pos := B;
  { capture d'un civil ennemi }
  Q := T^[B].UC;
  If (Not UnitIsCivil(K)) And (Q >= 0) And (U^[Q].Own <> P) Then
  Begin
    If (U^[Q].Typ = U_SETTLER) Or (U^[Q].Typ = U_WORKER) Then
    Begin
      Note(U^[Q].Own, 'Votre ' + UName[U^[Q].Typ] + ' a '#130't'#130' captur'#130' !');
      KillUnit(Q);
      If P <> BARB Then Q := NewUnit(U_WORKER, P, B)
      Else Q := -1;
      If Q >= 0 Then U^[Q].Mv := 0;
    End
    Else KillUnit(Q);
  End;
  PlaceOnTile(K);
  UpdateEmbark(K);
  AddSight(P, B, SightRange(K), 1);
  If Zc Or (Cst >= MC_ALL) Then U^[K].Mv := 0 Else U^[K].Mv := MaxI(0, U^[K].Mv - Cst);
  U^[K].Fort := 0;
  U^[K].Flags := U^[K].Flags Or UFL_MOVED;
  { l'ouvrier qui part abandonne son chantier }
  If (U^[K].Ord = O_BUILD) And (U^[K].OrdT <> B) Then U^[K].Ord := O_NONE;
  If T^[B].Imp = I_RUINS Then RuinsReward(K);
  If (T^[B].Imp = I_BARBCAMP) And Not UnitIsCivil(K) And (P <> BARB) Then Begin CsCampCleared(P, B); CampCleared(K, B); End;
  StepUnit := True;
End;

{ suit le chemin garde ; rend 0 arrive, 1 en route, -1 bloque }
Function FollowPath(K : LongInt) : LongInt;
Var Nx : LongInt;
Begin
  FollowPath := 1;
  While (U^[K].Mv > 0) And (U^[K].PPos < U^[K].PLen) Do
  Begin
    Nx := UPath^[K * PATHMAX + U^[K].PPos];
    If HexDist(U^[K].Pos, Nx) <> 1 Then
    Begin
      FollowPath := -1;
      Exit;
    End;
    If Not StepUnit(K, Nx) Then
    Begin
      FollowPath := -1;
      Exit;
    End;
    Inc(U^[K].PPos);
    If U^[K].Alive = 0 Then Exit;
  End;
  If U^[K].Pos = U^[K].OrdT Then FollowPath := 0
  Else If U^[K].PPos >= U^[K].PLen Then FollowPath := 2;
End;

{ ordre "aller a" : chemin garde, recalcule seulement s'il est bloque ou
  epuise ; rend True si l'unite est arrivee }
Function GotoTile(K, Goal, MaxNodes : LongInt) : Boolean;
Var R, Tries : LongInt;
Begin
  GotoTile := False;
  If U^[K].Pos = Goal Then
  Begin
    GotoTile := True;
    Exit;
  End;
  If (U^[K].OrdT <> Goal) Or (U^[K].PPos >= U^[K].PLen) Then
  Begin
    U^[K].OrdT := Goal;
    If FindPath(K, Goal, MaxNodes, False) < 0 Then Exit;
  End;
  Tries := 0;
  While (U^[K].Mv > 0) And (Tries < 3) Do
  Begin
    R := FollowPath(K);
    If R = 0 Then
    Begin
      GotoTile := True;
      Exit;
    End;
    If R = 1 Then Exit;
    Inc(Tries);
    If FindPath(K, Goal, MaxNodes, False) < 0 Then Exit;
  End;
End;

{ ==================================================================== }
{ Partie 11 : combat rapproche et a distance, promotions                }
{ ==================================================================== }
{ Dommages : D = 30 x (Fa / Fd)^1,2 x R, R tire entre 0,8 et 1,2 (cahier).
  La puissance 1,2 vient d'une table calculee au demarrage (rapport en
  1/64, jusqu'a 16). Force effective = force de base x (100 + bonus) / 100
  x (50 + PV / 2) / 100 (unites blessees moins fortes, sauf Japon). Les
  villes ont 200 PV (plus les remparts) et une force qui depend de leur
  population, de leurs defenses et de la garnison. }

Const
  FX_MELEE = 1; FX_RANGED = 2; FX_GUN = 3; FX_CANNON = 4; FX_DEATH = 5; FX_FOUND = 6; FX_CITYFIRE = 7;
  FX_PLANES = 8; FX_CAPTURE = 9; FX_TORPEDO = 10;

Var
  PowT : Array[0..1024] Of LongInt;     { (i / 64)^1,2 x 1000 }
  LastDmgA, LastDmgD : LongInt;         { derniers dommages (essais, affichage) }
  CombatRand : LongInt;                 { 0 : sans hasard (essais) }

Procedure FxAdd(Kind, A, B, P1 : LongInt); Forward;
Procedure CaptureCity(Cn, P, K : LongInt); Forward;
Function CityStrength(Cn : LongInt) : LongInt; Forward;

Procedure InitPow;
Var I : LongInt; R : Real;
Begin
  PowT[0] := 0;
  For I := 1 To 1024 Do
  Begin
    R := I / 64.0;
    R := Exp(1.2 * Ln(R)) * 1000.0;
    If R > 2.0E9 Then R := 2.0E9;
    PowT[I] := Round(R);
  End;
End;

{ dommages infliges par une force A a une force D (x100 chacune) }
Function Damage(Fa, Fd : LongInt) : LongInt;
Var Ix, V, Rr : LongInt;
Begin
  If Fd < 1 Then Fd := 1;
  Ix := Clamp(Fa * 64 Div Fd, 0, 1024);
  V := 30 * PowT[Ix];                   { x 1000 }
  If CombatRand <> 0 Then Rr := 80 + Rnd(41) Else Rr := 100;
  V := V Div 100 * Rr;
  Damage := (V + 500) Div 1000;
End;

Function UnitEra(Ty : LongInt) : LongInt;
Begin
  If UTech[Ty] >= 0 Then UnitEra := TechEra[UTech[Ty]] Else UnitEra := 0;
End;

{ manque de ressource strategique }
Function ResShort(K : LongInt) : Boolean;
Var R, P : LongInt;
Begin
  R := URes[U^[K].Typ]; P := U^[K].Own;
  ResShort := (R > 0) And (P < BARB) And (ResUsed[P, R] > ResHave[P, R]);
End;

Function NearOwnCity(P, I, R : LongInt) : Boolean;
Var K, J : LongInt;
Begin
  NearOwnCity := False;
  For K := 0 To 18 Do
  Begin
    If (R < 2) And (K > 6) Then Break;
    J := RingTile(I, K);
    If (J >= 0) And ((T^[J].Flags And TF_CITY) <> 0) And (C^[T^[J].City].Own = P) Then
    Begin
      NearOwnCity := True;
      Exit;
    End;
  End;
End;

{ nombre d'unites amies voisines de la case cible (encerclement) }
Function Flank(P, I, Except : LongInt) : LongInt;
Var D, N, M, Cnt : LongInt;
Begin
  Cnt := 0;
  For D := 0 To 5 Do
  Begin
    N := Nb(I, D);
    If N < 0 Then Continue;
    M := T^[N].UM;
    If (M >= 0) And (M <> Except) And (U^[M].Own = P) And Not UnitNaval(M) Then Inc(Cnt);
  End;
  Flank := Cnt;
End;

{ force effective (x100) de l'unite K : Att = attaque, Rng = tir,
  Tgt = case adverse, VsCity / VsCls : nature de l'adversaire }
Function UnitPower(K : LongInt; Att, Rng : Boolean; Tgt, VsCls : LongInt; VsCity : Boolean) : LongInt;
Var Ty, B, S, Here, Cls, P, Hp : LongInt; Open : Boolean;
Begin
  Ty := U^[K].Typ; P := U^[K].Own; Cls := UClass[Ty];
  If Rng Then S := URng[Ty] Else S := UStr[Ty];
  Here := U^[K].Pos;
  B := 0;
  { unite embarquee : defense faible }
  If (Not Att) And ((U^[K].Flags And UFL_EMB) <> 0) Then
  Begin
    S := 5 + UnitEra(Ty) * 4;
    UnitPower := S * 100 * (50 + U^[K].HP Div 2) Div 100;
    Exit;
  End;
  If Att Then Open := Not Rough(Tgt) Else Open := Not Rough(Here);
  { terrain du defenseur }
  If Not Att And Not UnitNaval(K) Then
  Begin
    If T^[Here].Elev = E_HILL Then B := B + 25;
    If (T^[Here].Feat = F_FOREST) Or (T^[Here].Feat = F_JUNGLE) Then B := B + 25;
    If T^[Here].Feat = F_MARSH Then B := B - 15;
    If T^[Here].Feat = F_FLOOD Then B := B - 10;
    If U^[K].Fort >= 2 Then B := B + 50 Else If U^[K].Fort = 1 Then B := B + 25;
    If T^[Here].Imp = I_FORT Then B := B + 50;
    If Rng And HasPromo(K, PR_COVER) Then B := B + 33;
  End;
  { promotions }
  If Open Then
  Begin
    If HasPromo(K, PR_DRILL1) Then B := B + 15;
    If HasPromo(K, PR_DRILL2) Then B := B + 15;
    If HasPromo(K, PR_DRILL3) Then B := B + 15;
    If Att And Rng And HasPromo(K, PR_ACCUR) Then B := B + 15;
  End
  Else
  Begin
    If HasPromo(K, PR_SHOCK1) Then B := B + 15;
    If HasPromo(K, PR_SHOCK2) Then B := B + 15;
    If HasPromo(K, PR_SHOCK3) Then B := B + 15;
  End;
  If VsCity And HasPromo(K, PR_SIEGE) Then B := B + 30;
  If (VsCls = UC_ARMOR) And HasPromo(K, PR_AMBUSH) Then B := B + 25;
  { classes }
  If (Cls = UC_SPEAR) And ((VsCls = UC_MOUNTED) Or (VsCls = UC_MRANGED)) Then B := B + 100;
  If Att And VsCity Then
  Begin
    If Cls = UC_SIEGE Then B := B + 200;
    If (Cls = UC_MOUNTED) Or (Cls = UC_MRANGED) Then B := B - 33;
    If Cls = UC_NAVR Then B := B + 50;
  End;
  { encerclement }
  If Att And Not Rng Then B := B + 10 * Flank(P, Tgt, K);
  { capacites }
  If IsMajor(P) Then
  Begin
    If (Pl[P].Civ = 7) And Not UnitNaval(K) And NearOwnCity(P, Here, 2) Then B := B + 15;
    If Pl[P].Happy <= -10 Then B := B - 33;
  End;
  If ResShort(K) Then B := B - 25;
  B := B + Phase3Power(K, Att, Tgt);
  If B < -90 Then B := -90;
  S := S * (100 + B);
  Hp := U^[K].HP;
  If IsMajor(P) And (Pl[P].Civ = 8) Then Hp := 100;
  UnitPower := S * (50 + Hp Div 2) Div 100;
End;

Procedure GainXp(K, V : LongInt);
Var L : LongInt;
Begin
  If U^[K].Alive = 0 Then Exit;
  If (V > 0) And (U^[K].Own < MAXCIV) Then
  Begin
    V := V * (100 + PE(U^[K].Own, EF_XP)) Div 100;
    If UnitNaval(K) Then Pl3[U^[K].Own].GPAdm := Pl3[U^[K].Own].GPAdm + V
    Else Pl3[U^[K].Own].GPGen := Pl3[U^[K].Own].GPGen + V;
  End;
  U^[K].Xp := MinI(30000, U^[K].Xp + V);
  L := MinI(U^[K].Lvl, 9);
  If U^[K].Xp >= XpLevel[L] Then U^[K].Flags := U^[K].Flags Or UFL_PROMO;
End;

Function PromoOk(K, P : LongInt) : Boolean;
Var Cls : LongInt;
Begin
  PromoOk := False;
  If HasPromo(K, P) Then Exit;
  Cls := UClass[U^[K].Typ];
  If (PromoCls[P] And (1 Shl Cls)) = 0 Then Exit;
  If (PromoPre[P] >= 0) And Not HasPromo(K, PromoPre[P]) Then Exit;
  PromoOk := True;
End;

Procedure ApplyPromo(K, P : LongInt);
Var L : LongInt;
Begin
  U^[K].Promo := U^[K].Promo Or (1 Shl P);
  Inc(U^[K].Lvl);
  L := MinI(U^[K].Lvl, 9);
  If U^[K].Xp < XpLevel[L] Then U^[K].Flags := U^[K].Flags And Not UFL_PROMO;
  If P = PR_HEAL Then U^[K].HP := MinI(100, U^[K].HP + 50);
End;

{ promotion choisie automatiquement (IA) }
Procedure AutoPromo(K : LongInt);
Var P, Best, Bv, V : LongInt;
Begin
  While (U^[K].Flags And UFL_PROMO) <> 0 Do
  Begin
    Best := -1; Bv := -1;
    For P := 0 To NPROMO - 1 Do
      If PromoOk(K, P) Then
      Begin
        V := 10 + Hash(U^[K].Id, P, 5) Mod 10;
        If (P = PR_SIEGE) And (UClass[U^[K].Typ] = UC_SIEGE) Then V := V + 20;
        If (P = PR_RANGE) Or (P = PR_MULTI) Then V := V + 15;
        If (P = PR_DRILL1) Or (P = PR_DRILL2) Or (P = PR_DRILL3) Then V := V + 8;
        If V > Bv Then Begin Bv := V; Best := P; End;
      End;
    If Best < 0 Then
    Begin
      U^[K].Flags := U^[K].Flags And Not UFL_PROMO;
      Exit;
    End;
    ApplyPromo(K, Best);
  End;
End;

Function UnitRange(K : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := URange[U^[K].Typ];
  If (R > 0) And HasPromo(K, PR_RANGE) Then Inc(R);
  UnitRange := R;
End;

Function IsRanged(K : LongInt) : Boolean;
Begin
  IsRanged := URng[U^[K].Typ] > 0;
End;

{ ligne de tir : a distance 2 ou plus, une case intermediaire qui cache
  bloque le tir (sauf depuis une hauteur) }
Function LineOfFire(A, B : LongInt) : Boolean;
Var D, N, Dist : LongInt; Ok : Boolean;
Begin
  Dist := HexDist(A, B);
  If Dist <= 1 Then
  Begin
    LineOfFire := True;
    Exit;
  End;
  If (T^[A].Elev >= E_HILL) Or Tall(B) Then
  Begin
    LineOfFire := True;
    Exit;
  End;
  Ok := False;
  For D := 0 To 5 Do
  Begin
    N := Nb(B, D);
    If (N >= 0) And (HexDist(A, N) = Dist - 1) And Not Blocks(N) Then Ok := True;
  End;
  LineOfFire := Ok;
End;

Function FxKindOf(K : LongInt) : LongInt;
Var E, Cls : LongInt;
Begin
  E := UnitEra(U^[K].Typ); Cls := UClass[U^[K].Typ];
  If U^[K].Typ = U_CARRIER Then FxKindOf := FX_PLANES
  Else If (U^[K].Typ = U_SUB) Or (U^[K].Typ = U_NUKESUB) Then FxKindOf := FX_TORPEDO
  Else If (Cls = UC_SIEGE) Or (Cls = UC_NAVR) And (E >= 3) Or (Cls = UC_ARMOR) Then FxKindOf := FX_CANNON
  Else If (E >= 3) And ((Cls = UC_GUN) Or (Cls = UC_RANGED) Or (Cls = UC_MOUNTED) Or (Cls = UC_MELEE)) Then FxKindOf := FX_GUN
  Else If IsRanged(K) Then FxKindOf := FX_RANGED
  Else FxKindOf := FX_MELEE;
End;

{ estimation (sans hasard) pour l'IA et le panneau : dommages infliges
  et subis par l'attaque de K sur la case B }
Procedure PredictAttack(K, B : LongInt; Var DmgD, DmgA : LongInt);
Var Fa, Fd, M, Cn, Old : LongInt; Rng, VsCity : Boolean;
Begin
  DmgD := 0; DmgA := 0;
  Rng := IsRanged(K) And (UStr[U^[K].Typ] < URng[U^[K].Typ] + 100);
  Rng := IsRanged(K);
  Cn := -1; M := T^[B].UM;
  If (T^[B].Flags And TF_CITY) <> 0 Then Cn := T^[B].City;
  VsCity := Cn >= 0;
  Old := CombatRand; CombatRand := 0;
  If VsCity Then
  Begin
    Fa := UnitPower(K, True, Rng, B, UC_MELEE, True);
    Fd := CityStrength(Cn) * 100;
    DmgD := Damage(Fa, Fd);
    If Not Rng Then DmgA := Damage(Fd, Fa);
  End
  Else If M >= 0 Then
  Begin
    Fa := UnitPower(K, True, Rng, B, UClass[U^[M].Typ], False);
    Fd := UnitPower(M, False, Rng, B, UClass[U^[K].Typ], False);
    DmgD := Damage(Fa, Fd);
    If Not Rng Then DmgA := Damage(Fd, Fa);
  End;
  CombatRand := Old;
End;

{ l'unite K peut-elle attaquer la case B ? }
Function CanAttack(K, B : LongInt) : Boolean;
Var P, M, Cn, Dist : LongInt;
Begin
  CanAttack := False;
  If (U^[K].Alive = 0) Or (U^[K].Mv <= 0) Or UnitIsCivil(K) Then Exit;
  If (UStr[U^[K].Typ] = 0) And (URng[U^[K].Typ] = 0) Then Exit;
  If (U^[K].Flags And UFL_EMB) <> 0 Then Exit;
  If (U^[K].Flags And UFL_ATT) <> 0 Then
    If Not ((UFlags[U^[K].Typ] And UF_TWICE) <> 0) And Not HasPromo(K, PR_MULTI) Or ((U^[K].Flags And UFL_ATT2) <> 0) Then Exit;
  P := U^[K].Own;
  Dist := HexDist(U^[K].Pos, B);
  M := T^[B].UM; Cn := -1;
  If (T^[B].Flags And TF_CITY) <> 0 Then Cn := T^[B].City;
  If Cn >= 0 Then
  Begin
    If Not AtWar(P, C^[Cn].Own) Then Exit;
  End
  Else
  Begin
    If (M < 0) And (T^[B].UC >= 0) And AtWar(P, U^[T^[B].UC].Own) And (Dist = 1) And Not IsRanged(K) Then
    Begin
      CanAttack := True;            { capture d'un civil }
      Exit;
    End;
    If (M < 0) Or Not AtWar(P, U^[M].Own) Then Exit;
  End;
  If IsRanged(K) Then
  Begin
    If (Dist > UnitRange(K)) Or Not LineOfFire(U^[K].Pos, B) Then Exit;
  End
  Else
  Begin
    If Dist <> 1 Then Exit;
    If UnitNaval(K) <> IsWater(B) Then
      If Not (UnitNaval(K) And (Cn >= 0)) Then Exit;
    If StepCost(U^[K].Typ, P, U^[K].Pos, B) < 0 Then
      If Not (UnitNaval(K) And (Cn >= 0)) Then Exit;
  End;
  CanAttack := True;
End;

{ combat : l'unite K attaque la case B. Rend True si l'attaque a eu lieu. }
Function Attack0(K, B : LongInt) : Boolean;
Var P, M, Cn, Fa, Fd, Da, Dd, A, Q, Fk : LongInt; Rng, Killed : Boolean;
Begin
  Attack0 := False;
  If Not CanAttack(K, B) Then Exit;
  Attack0 := True;
  P := U^[K].Own; A := U^[K].Pos;
  Rng := IsRanged(K);
  M := T^[B].UM; Cn := -1;
  If (T^[B].Flags And TF_CITY) <> 0 Then Cn := T^[B].City;
  Fk := FxKindOf(K);
  EvCombat := 1;
  { civil seul : capture directe }
  If (Cn < 0) And (M < 0) Then
  Begin
    If StepUnit(K, B) Then ;
    U^[K].Mv := 0;
    Exit;
  End;
  If (U^[K].Flags And UFL_ATT) <> 0 Then U^[K].Flags := U^[K].Flags Or UFL_ATT2;
  U^[K].Flags := U^[K].Flags Or UFL_ATT;
  U^[K].Fort := 0;
  If Cn >= 0 Then
  Begin
    { attaque d'une ville }
    Inc(StatCityAtt);
    If Not Rng Then Inc(StatMelC);
    Fa := UnitPower(K, True, Rng, B, UC_MELEE, True);
    Fd := CityStrength(Cn) * 100;
    Dd := Damage(Fa, Fd);
    If Rng Then Da := 0 Else Da := Damage(Fd, Fa);
    LastDmgA := Da; LastDmgD := Dd;
    FxAdd(Fk, A, B, 0);
    C^[Cn].HP := C^[Cn].HP - Dd;
    If Rng And (C^[Cn].HP < 1) Then C^[Cn].HP := 1;
    U^[K].HP := MaxI(0, U^[K].HP - Da);
    If U^[K].HP <= 0 Then
    Begin
      If C^[Cn].HP <= 0 Then C^[Cn].HP := 1;
      Inc(Pl[P].Losses);
      FxAdd(FX_DEATH, A, A, U^[K].Typ);
      KillUnit(K);
      Exit;
    End;
    GainXp(K, 5);
    If (C^[Cn].HP <= 0) And Not Rng And Not UnitNaval(K) Then
    Begin
      C^[Cn].HP := 1;
      CaptureCity(Cn, P, K);
    End
    Else If C^[Cn].HP <= 0 Then C^[Cn].HP := 1;
    If Rng Or UnitNaval(K) Then U^[K].Mv := 0 Else U^[K].Mv := MaxI(0, U^[K].Mv - MV);
    If Not Rng Then U^[K].Mv := 0;
    Exit;
  End;
  { unite contre unite }
  Q := U^[M].Own;
  Fa := UnitPower(K, True, Rng, B, UClass[U^[M].Typ], False);
  Fd := UnitPower(M, False, Rng, B, UClass[U^[K].Typ], False);
  { traversee de riviere }
  If Not Rng Then
  Begin
    A := DirTo(U^[K].Pos, B);
    If (A >= 0) And ((T^[U^[K].Pos].River And (1 Shl A)) <> 0) Then Fa := Fa * 80 Div 100;
    A := U^[K].Pos;
  End;
  Dd := Damage(Fa, Fd);
  If Rng Then Da := 0 Else Da := Damage(Fd, Fa);
  If UStr[U^[M].Typ] = 0 Then Da := 0;
  LastDmgA := Da; LastDmgD := Dd;
  FxAdd(Fk, A, B, 0);
  Killed := False;
  U^[M].HP := MaxI(0, U^[M].HP - Dd);
  If U^[M].HP <= 0 Then
  Begin
    Killed := True;
    U^[K].HP := MaxI(1, U^[K].HP - Da);
  End
  Else U^[K].HP := MaxI(0, U^[K].HP - Da);
  U^[M].Fort := 0;
  If U^[K].HP <= 0 Then
  Begin
    Inc(Pl[P].Losses); Inc(Pl[Q].Kills);
    FxAdd(FX_DEATH, A, A, U^[K].Typ);
    GainXp(M, 4);
    OnKill(Q, U^[K].Typ, P);
    KillUnit(K);
    Exit;
  End;
  If Rng Then GainXp(K, 2) Else GainXp(K, 5);
  If Not Killed Then GainXp(M, 3);
  If Killed Then
  Begin
    Inc(Pl[P].Kills); Inc(Pl[Q].Losses);
    FxAdd(FX_DEATH, B, B, U^[M].Typ);
    If Q <> BARB Then Note(Q, 'Votre ' + UName[U^[M].Typ] + ' a '#130't'#130' d'#130'truit par ' + PlName(P) + '.');
    OnKill(P, U^[M].Typ, Q);
    KillUnit(M);
    { l'attaquant au corps a corps prend la case }
    If Not Rng And (U^[K].Mv > 0) And (UnitNaval(K) = IsWater(B)) Then
    Begin
      If StepUnit(K, B) Then ;
    End;
  End;
  If Rng Then U^[K].Mv := 0
  Else U^[K].Mv := 0;
End;

{ ---- scenes de combat : releve des combats du joueur ----
  Attack0 fait le combat ; Attack l'entoure et, si l'option Scenes de
  combat est active et que le joueur humain est en cause sur une case
  qu'il voit, note les deux camps (type, proprietaire, points de vie avant
  et apres), le terrain et l'issue dans une petite file. L'interface
  montre ensuite la scene (boite DK_BATTLE). }

Type
  TBattle = Record
    AT, AO, AH0, AH1, DT, DO, DH0, DH1, Cn, CH0, CH1, CMax, Ter, Rng, Res, Sea, Era, Dmg1, Dmg2 : LongInt;
  End;

Const
  BTQ = 4;
  BT_GRASS = 0; BT_PLAINS = 1; BT_DESERT = 2; BT_SNOW = 3; BT_SEA = 4; BT_HILL = 5; BT_FOREST = 6;

Var
  BattleOn, BtlN, BtlT0, BtlKeep, BtlSnd, MusicOn, MusEra, BtlFige : LongInt;
  BtlQ : Array[0..BTQ - 1] Of TBattle;
  BtlCur : TBattle;

Function BtlTerrain(B : LongInt) : LongInt;
Begin
  If IsWater(B) Then BtlTerrain := BT_SEA
  Else If T^[B].Elev >= E_HILL Then BtlTerrain := BT_HILL
  Else If (T^[B].Feat = F_FOREST) Or (T^[B].Feat = F_JUNGLE) Then BtlTerrain := BT_FOREST
  Else
    Case T^[B].Ter Of
      T_PLAINS : BtlTerrain := BT_PLAINS;
      T_DESERT : BtlTerrain := BT_DESERT;
      T_TUNDRA, T_SNOW : BtlTerrain := BT_SNOW;
    Else BtlTerrain := BT_GRASS;
    End;
End;

Function Attack(K, B : LongInt) : Boolean;
Var Rec : Boolean; M, Ty, Ok : LongInt; Bt : TBattle;
Begin
  Rec := (BattleOn <> 0) And (HumanP >= 0) And (AutoAll = 0) And (TestMode = 0) And (BtlN < BTQ);
  If Rec Then Rec := CanAttack(K, B);
  M := -1;
  If Rec Then
  Begin
    M := T^[B].UM;
    FillChar(Bt, SizeOf(Bt), 0);
    Bt.Cn := -1;
    If (T^[B].Flags And TF_CITY) <> 0 Then Bt.Cn := T^[B].City;
    If (Bt.Cn < 0) And (M < 0) Then Rec := False;
  End;
  If Rec Then
  Begin
    If Bt.Cn >= 0 Then Bt.DO := C^[Bt.Cn].Own Else Bt.DO := U^[M].Own;
    Rec := ((U^[K].Own = HumanP) Or (Bt.DO = HumanP)) And Visible(HumanP, B);
  End;
  If Rec Then
  Begin
    Bt.AT := U^[K].Typ; Bt.AO := U^[K].Own; Bt.AH0 := U^[K].HP;
    If Bt.Cn >= 0 Then
    Begin
      Bt.DT := -1; Bt.CH0 := C^[Bt.Cn].HP;
      Bt.Era := Pl[Bt.DO].Era;
    End
    Else
    Begin
      Bt.DT := U^[M].Typ; Bt.DH0 := U^[M].HP;
    End;
    Bt.Ter := BtlTerrain(B);
    Bt.Rng := Ord(IsRanged(K));
    Bt.Sea := Ord(UnitNaval(K));
  End;
  LastDmgA := 0; LastDmgD := 0;
  Attack := Attack0(K, B);
  If Not Rec Then Exit;
  Ty := Bt.AT;
  If (U^[K].Alive <> 0) And (U^[K].Typ = Ty) Then Bt.AH1 := U^[K].HP Else Bt.AH1 := 0;
  Bt.Dmg1 := LastDmgA; Bt.Dmg2 := LastDmgD;
  If Bt.Cn >= 0 Then
  Begin
    Bt.CH1 := C^[Bt.Cn].HP;
    If C^[Bt.Cn].Own <> Bt.DO Then Bt.Res := 3
    Else If Bt.AH1 = 0 Then Bt.Res := 2
    Else Bt.Res := 0;
  End
  Else
  Begin
    Ok := 0;
    If (U^[M].Alive <> 0) And (U^[M].Typ = Bt.DT) And (U^[M].Own = Bt.DO) Then Ok := 1;
    If Ok <> 0 Then Bt.DH1 := U^[M].HP Else Bt.DH1 := 0;
    If Bt.DH1 = 0 Then Bt.Res := 1
    Else If Bt.AH1 = 0 Then Bt.Res := 2
    Else Bt.Res := 0;
  End;
  BtlQ[BtlN] := Bt;
  Inc(BtlN);
End;

{ tir d'une ville sur la case B }
Function CityBombard(Cn, B : LongInt) : Boolean;
Var M, Fa, Fd, Dd : LongInt;
Begin
  CityBombard := False;
  M := T^[B].UM;
  If (M < 0) Or (C^[Cn].Fired <> 0) Or Not AtWar(C^[Cn].Own, U^[M].Own) Then Exit;
  If HexDist(C^[Cn].Pos, B) > 2 Then Exit;
  Fa := CityStrength(Cn) * 100;
  Fd := UnitPower(M, False, True, B, UC_SIEGE, False);
  Dd := Damage(Fa, Fd);
  FxAdd(FX_CITYFIRE, C^[Cn].Pos, B, 0);
  C^[Cn].Fired := 1;
  U^[M].HP := MaxI(0, U^[M].HP - Dd);
  LastDmgD := Dd;
  If U^[M].HP <= 0 Then
  Begin
    Inc(Pl[U^[M].Own].Losses);
    FxAdd(FX_DEATH, B, B, U^[M].Typ);
    Note(U^[M].Own, 'Votre ' + UName[U^[M].Typ] + ' a '#130't'#130' d'#130'truit par les d'#130'fenses de ' + C^[Cn].Name + '.');
    KillUnit(M);
  End;
  CityBombard := True;
End;

{ ---- modernisation ---- }

{ unite exclusive de la civilisation du joueur P a la place de Ty }
Function CivUnitOf(P, Ty : LongInt) : LongInt;
Var K : LongInt;
Begin
  CivUnitOf := Ty;
  If Not IsMajor(P) Then Exit;
  For K := 46 To NUT - 1 Do
    If (URepl[K] = Ty) And (UCiv[K] = Pl[P].Civ) Then
    Begin
      CivUnitOf := K;
      Exit;
    End;
End;

{ unite de base remplacee par une unite exclusive }
Function BaseUnitOf(Ty : LongInt) : LongInt;
Begin
  If URepl[Ty] >= 0 Then BaseUnitOf := URepl[Ty] Else BaseUnitOf := Ty;
End;

Function UpgradeTarget(K : LongInt) : LongInt;
Var Ty, P, N, Guard, R : LongInt;
Begin
  UpgradeTarget := -1;
  Ty := U^[K].Typ; P := U^[K].Own;
  N := UUpg[Ty]; Guard := 0;
  While (N >= 0) And (Guard < 10) Do
  Begin
    Inc(Guard);
    If HasTech(P, UTech[N]) Then
    Begin
      R := CivUnitOf(P, N);
      UpgradeTarget := R;
      If (UUpg[N] >= 0) And HasTech(P, UTech[UUpg[N]]) Then N := UUpg[N] Else Exit;
    End
    Else Exit;
  End;
End;

Function UpgradeCost(K, N : LongInt) : LongInt;
Begin
  UpgradeCost := MaxI(10, (UCost[N] - UCost[U^[K].Typ]) * 3 Div 2 + 10) * (100 - MinI(50, PE(U^[K].Own, EF_UPGR))) Div 100;
End;

{ ==================================================================== }
{ Partie 12 : villes                                                    }
{ ==================================================================== }
{ Une ville exploite jusqu'a 36 cases autour de son centre (rayon 3). La
  culture etend ses frontieres case par case. Nourriture : 2 par
  habitant ; le surplus remplit le grenier jusqu'au seuil de croissance.
  Production : Tours = plafond((Cout - Accumule) / Production). }

Var
  GrowT : Array[0..63] Of LongInt;      { nourriture pour passer de N a N+1 }
  CapturePend, CaptureFrom : LongInt;   { ville prise par le joueur humain (choix a faire) }

Procedure InitGrowth;
Var I : LongInt; R : Real;
Begin
  For I := 0 To 63 Do
  Begin
    If I <= 1 Then R := 0.0 Else R := Exp(1.8 * Ln(I - 1.0));
    GrowT[I] := 15 + 6 * MaxI(0, I - 1) + Round(R);
  End;
End;

Function SpeedCost(V : LongInt) : LongInt;
Begin
  SpeedCost := MaxI(1, V * SpeedPct[GameSpeed] Div 100);
End;

{ cout ajuste par la vitesse et la difficulte }
Function PlayerCost(P, V : LongInt) : LongInt;
Begin
  V := SpeedCost(V);
  If P = HumanP Then V := V * DiffPlCost[Diff] Div 100
  Else If P < BARB Then V := V * DiffAICost[Diff] Div 100;
  PlayerCost := MaxI(1, V);
End;

Function FoodNeed(Cn : LongInt) : LongInt;
Begin
  FoodNeed := PlayerCost(C^[Cn].Own, GrowT[Clamp(C^[Cn].Pop, 1, 63)]);
End;

Function CityEra(Cn : LongInt) : LongInt;
Begin
  CityEra := Pl[C^[Cn].Own].Era;
End;

Function NextCityName(P : LongInt) : String;
Var K, Cv : LongInt; S : String;
Begin
  If P >= MAXCIV Then
  Begin
    If P < BARB Then NextCityName := CSName[Pl[P].Civ] Else NextCityName := 'Repaire';
    Exit;
  End;
  Cv := Pl[P].Civ;
  K := Pl[P].NameIdx;
  Inc(Pl[P].NameIdx);
  If K < NCITYN Then S := CityNames[Cv * NCITYN + K]
  Else S := 'Nouvelle ' + CityNames[Cv * NCITYN + (K Mod NCITYN)];
  NextCityName := Copy(S, 1, 19);
End;

Function CityAtTile(I : LongInt) : LongInt;
Begin
  If (I >= 0) And ((T^[I].Flags And TF_CITY) <> 0) Then CityAtTile := T^[I].City Else CityAtTile := -1;
End;

{ ---- rendements d'une case pour le joueur P ---- }

Procedure TileYield(I, P : LongInt; Var F, Pr, G, Sc, Cu, Fa : LongInt);
Var R, Im, Ft, Cn : LongInt; ResVis, GA : Boolean;
Begin
  F := TerFood[T^[I].Ter]; Pr := TerProd[T^[I].Ter]; G := TerGold[T^[I].Ter]; Sc := 0; Cu := 0; Fa := 0;
  Ft := T^[I].Feat;
  If T^[I].Elev = E_HILL Then Begin F := 0; Pr := 2; End;
  If T^[I].Elev = E_MOUNT Then Begin F := 0; Pr := 0; G := 0; End;
  Case Ft Of
    F_FOREST : Begin F := 1; Pr := 1; End;
    F_JUNGLE : Begin F := 1; Pr := 0; End;
    F_MARSH : F := MaxI(0, F - 1);
    F_OASIS : Begin F := F + 3; G := G + 1; End;
    F_FLOOD : F := F + 2;
    F_ICE : Begin F := 0; Pr := 0; G := 0; End;
    F_ATOLL : Begin F := F + 1; Pr := Pr + 1; End;
  End;
  If Ft >= F_NW Then
  Begin
    F := NWYield[Ft - F_NW, 0]; Pr := NWYield[Ft - F_NW, 1]; G := NWYield[Ft - F_NW, 2];
    Sc := NWYield[Ft - F_NW, 3]; Cu := NWYield[Ft - F_NW, 4]; Fa := NWYield[Ft - F_NW, 5];
    If IsMajor(P) And (Pl[P].Civ = 14) Then Begin G := G * 2; Cu := Cu * 2; End;
  End;
  If T^[I].River <> 0 Then G := G + 1;
  R := T^[I].Res;
  ResVis := (R > 0) And ((ResTech[R] < 0) Or (P < 0) Or HasTech(P, ResTech[R]));
  Im := T^[I].Imp;
  If (T^[I].Pill And 1) <> 0 Then Im := I_NONE;
  If ResVis Then
  Begin
    F := F + ResFood[R]; Pr := Pr + ResProd[R]; G := G + ResGold[R];
    If (ResKind[R] = RK_STRAT) And IsMajor(P) And (Pl[P].Civ = 6) Then Inc(Pr);
  End;
  If (Im > I_NONE) And (Im < I_BARBCAMP) Then
  Begin
    F := F + ImpFood[Im]; Pr := Pr + ImpProd[Im]; G := G + ImpGold[Im];
    If P >= 0 Then
    Begin
      If (Im = I_FARM) And HasTech(P, TK_FERT) Then Inc(F);
      If (Im = I_FARM) And ((T^[I].Flags And TF_FRESH) <> 0) And HasTech(P, TK_CIVS) Then Inc(F);
      If (Im = I_MINE) And HasTech(P, TK_CHIM) Then Inc(Pr);
      If (Im = I_TPOST) And HasTech(P, TK_ECON) Then Inc(G);
      If (Im = I_LUMBER) And HasTech(P, TK_SCIT) Then Inc(Pr);
    End;
    { les bonus d'amenagement sur ressource : +1 du type exploite }
    If ResVis And (ResImp[R] = Im) Then
    Begin
      If ResKind[R] = RK_LUX Then Inc(G) Else If ResFood[R] > 0 Then Inc(F) Else Inc(Pr);
    End;
  End;
  { mine sur une colline sans ressource }
  If (Im = I_MINE) And (T^[I].Elev = E_HILL) And Not ResVis Then Inc(Pr);
  { centre de ville }
  If (T^[I].Flags And TF_CITY) <> 0 Then
  Begin
    F := MaxI(F, 2); Pr := MaxI(Pr, 1); Inc(G);
    If T^[I].Elev = E_HILL Then F := MaxI(F, 2);
  End;
  { batiments de la ville proprietaire : phare, port }
  Cn := T^[I].City;
  If (Cn >= 0) And IsWater(I) Then
  Begin
    If C^[Cn].B[B_LIGHTHOUSE] <> 0 Then Inc(F);
    If C^[Cn].B[B_HARBOR] <> 0 Then Inc(Pr);
    If (BldOwner[56] = Cn) Then Inc(G);
  End;
  Phase3Tile(I, P, F, Pr, G, Sc, Cu, Fa);
  GA := (P >= 0) And (P < BARB) And (Pl[P].GATurns > 0);
  If GA And (G > 0) Then Inc(G);
End;

{ ---- frontieres ---- }

Procedure SetTileOwner(I, Cn : LongInt);
Var P, Old, W : LongInt;
Begin
  If Cn >= 0 Then P := C^[Cn].Own Else P := -1;
  Old := T^[I].Owner - 1;
  If (Old = P) And (T^[I].City = Cn) Then Exit;
  If (Old >= 0) And (Old < MAXCIV) Then AddSight(Old, I, 1, -1);
  W := T^[I].Work;
  If (W >= 0) And (W <> Cn) Then
  Begin
    T^[I].Work := -1;
    C^[W].Dirty := 1;
  End;
  T^[I].Owner := P + 1;
  T^[I].City := Cn;
  If (P >= 0) And (P < MAXCIV) Then AddSight(P, I, 1, 1);
End;

{ valeur d'une case pour l'extension des frontieres }
Function BorderScore(I, P : LongInt) : LongInt;
Var F, Pr, G, Sc, Cu, Fa, V : LongInt;
Begin
  TileYield(I, P, F, Pr, G, Sc, Cu, Fa);
  V := F * 6 + Pr * 5 + G * 3 + Sc * 4 + Cu * 4;
  If T^[I].Res > 0 Then
  Begin
    If ResKind[T^[I].Res] = RK_LUX Then V := V + 25 Else If ResKind[T^[I].Res] = RK_STRAT Then V := V + 15 Else V := V + 8;
  End;
  If T^[I].Feat >= F_NW Then V := V + 30;
  BorderScore := V;
End;

{ la prochaine case gagnee par la culture (rayon 3, voisine du territoire) }
Function NextBorderTile(Cn : LongInt) : LongInt;
Var K, J, D, N, P, Best, Bv, V, Adj, Dist : LongInt;
Begin
  P := C^[Cn].Own;
  Best := -1; Bv := -MaxLongInt;
  For K := 7 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    If (J < 0) Or (T^[J].Owner <> 0) Then Continue;
    Adj := 0;
    For D := 0 To 5 Do
    Begin
      N := Nb(J, D);
      If (N >= 0) And (T^[N].City = Cn) Then Adj := 1;
    End;
    If Adj = 0 Then Continue;
    If K <= 18 Then Dist := 2 Else Dist := 3;
    V := BorderScore(J, P) - Dist * 12 + Hash(J, Cn, 9) Mod 5;
    If V > Bv Then Begin Bv := V; Best := J; End;
  End;
  NextBorderTile := Best;
End;

Function BorderNeed(Cn : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := C^[Cn].CultN;
  BorderNeed := SpeedCost(15 + 8 * N + N * N Div 3) * (100 - MinI(50, PE(C^[Cn].Own, EF_BORDER))) Div 100;
End;

{ achat d'une case contre de l'or }
Function TileBuyCost(Cn, I : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 50 + 10 * C^[Cn].CultN + HexDist(C^[Cn].Pos, I) * 10;
  If IsMajor(C^[Cn].Own) And (Pl[C^[Cn].Own].Civ = 11) Then V := V Div 2;
  TileBuyCost := SpeedCost(V);
End;

{ ---- affectation des citoyens ---- }

Procedure AutoAssign(Cn : LongInt);
Var K, J, N, P, Wf, Wp, Wg, Ws, Pass, F, Pr, G, Sc, Cu, Fa, Best, Bv, V, Surplus, Need : LongInt;
  Sel : Array[0..36] Of Byte; Score : Array[0..36] Of LongInt; Ok : Array[0..36] Of Byte;
Begin
  P := C^[Cn].Own;
  { libere les cases }
  For K := 1 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    If (J >= 0) And (T^[J].Work = Cn) Then T^[J].Work := -1;
  End;
  C^[Cn].Worked[0] := 1; C^[Cn].Worked[1] := 0;
  For K := 0 To 36 Do Begin Sel[K] := 0; Ok[K] := 0; End;
  For K := 1 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    If J < 0 Then Continue;
    If (T^[J].City <> Cn) Or (T^[J].Work >= 0) Then Continue;
    If (T^[J].UM >= 0) And AtWar(P, U^[T^[J].UM].Own) Then Continue;
    Ok[K] := 1;
  End;
  Wf := 4; Wp := 3; Wg := 2; Ws := 2;
  Case C^[Cn].Focus Of
    1 : Wf := 8;
    2 : Wp := 7;
    3 : Wg := 6;
    4 : Ws := 6;
  End;
  If C^[Cn].Pop <= 3 Then Inc(Wf);
  For Pass := 0 To 1 Do
  Begin
    For K := 1 To 36 Do
    Begin
      Sel[K] := 0;
      If Ok[K] = 0 Then Continue;
      J := RingTile(C^[Cn].Pos, K);
      TileYield(J, P, F, Pr, G, Sc, Cu, Fa);
      Score[K] := F * Wf * 10 + Pr * Wp * 10 + G * Wg * 10 + Sc * Ws * 10 + Cu * 8 + Fa * 6 + 36 - K;
    End;
    N := 0; Surplus := 0;
    J := C^[Cn].Pos;
    TileYield(J, P, F, Pr, G, Sc, Cu, Fa);
    Surplus := F;
    While N < C^[Cn].Pop Do
    Begin
      Best := -1; Bv := -MaxLongInt;
      For K := 1 To 36 Do
        If (Ok[K] <> 0) And (Sel[K] = 0) And (Score[K] > Bv) Then
        Begin
          Bv := Score[K]; Best := K;
        End;
      If Best < 0 Then Break;
      Sel[Best] := 1; Inc(N);
      TileYield(RingTile(C^[Cn].Pos, Best), P, F, Pr, G, Sc, Cu, Fa);
      Surplus := Surplus + F;
    End;
    Need := C^[Cn].Pop * 2;
    If (Surplus >= Need) Or (Pass = 1) Then Break;
    Wf := Wf * 3;
  End;
  C^[Cn].NWork := 0;
  For K := 1 To 36 Do
    If Sel[K] <> 0 Then
    Begin
      J := RingTile(C^[Cn].Pos, K);
      T^[J].Work := Cn;
      If K < 32 Then C^[Cn].Worked[0] := C^[Cn].Worked[0] Or (1 Shl K)
      Else C^[Cn].Worked[1] := C^[Cn].Worked[1] Or (1 Shl (K - 32));
      Inc(C^[Cn].NWork);
    End;
  C^[Cn].Spec := MaxI(0, C^[Cn].Pop - C^[Cn].NWork);
  C^[Cn].Dirty := 0;
End;

Function TileWorked(Cn, K : LongInt) : Boolean;
Begin
  If K < 32 Then TileWorked := (C^[Cn].Worked[0] And (1 Shl K)) <> 0
  Else TileWorked := (C^[Cn].Worked[1] And (1 Shl (K - 32))) <> 0;
End;

{ ---- rendements de la ville ---- }

Function CityConnected(Cn : LongInt) : Boolean; Forward;

Procedure CityYields(Cn : LongInt);
Var K, J, P, F, Pr, G, Sc, Cu, Fa, SF, SP, SG, SS, SC, SFa, B, PP, PG, PS, PCu, Hp, Cv : LongInt;
Begin
  P := C^[Cn].Own;
  SF := 0; SP := 0; SG := 0; SS := 0; SC := 0; SFa := 0; Hp := 0;
  For K := 0 To 36 Do
    If (K = 0) Or TileWorked(Cn, K) Then
    Begin
      J := RingTile(C^[Cn].Pos, K);
      If J < 0 Then Continue;
      TileYield(J, P, F, Pr, G, Sc, Cu, Fa);
      SF := SF + F; SP := SP + Pr; SG := SG + G; SS := SS + Sc; SC := SC + Cu; SFa := SFa + Fa;
    End;
  { specialistes : +2 science chacun }
  SS := SS + C^[Cn].Spec * 2;
  { 1 science par habitant }
  SS := SS + C^[Cn].Pop;
  PP := 0; PG := 0; PS := 0; PCu := 0;
  For B := 0 To NBLD - 1 Do
    If C^[Cn].B[B] <> 0 Then
    Begin
      SF := SF + BYield[B, 0]; SP := SP + BYield[B, 1]; SG := SG + BYield[B, 2]; SS := SS + BYield[B, 3];
      SC := SC + BYield[B, 4]; SFa := SFa + BYield[B, 5]; Hp := Hp + BYield[B, 6];
      PP := PP + BPct[B, 0]; PG := PG + BPct[B, 1]; PS := PS + BPct[B, 2]; PCu := PCu + BPct[B, 3];
      If (BFlags[B] And BF_SCIPOP) <> 0 Then SS := SS + C^[Cn].Pop Div 2;
    End;
  { ville reliee a la capitale : or }
  If ((C^[Cn].Flags And CF_CAPITAL) = 0) And CityConnected(Cn) Then SG := SG + MaxI(1, C^[Cn].Pop Div 2);
  Cv := -1;
  If IsMajor(P) Then Cv := Pl[P].Civ;
  If (Cv = 3) And (Pl[P].Era < 4) Then PCu := PCu + 25;
  If Cv = 13 Then PS := PS + 10;
  If (P < BARB) And (Pl[P].GATurns > 0) Then PP := PP + 20;
  Phase3City(Cn, SF, SP, SG, SS, SC, SFa, Hp, PP, PG, PS, PCu);
  C^[Cn].YF := SF - C^[Cn].Pop * 2;
  C^[Cn].YP := SP * (100 + PP) Div 100;
  C^[Cn].YG := SG * (100 + PG) Div 100;
  C^[Cn].YS := SS * (100 + PS) Div 100;
  C^[Cn].YC := SC * (100 + PCu) Div 100;
  C^[Cn].YFa := SFa;
  C^[Cn].Happy := Hp;
  { marionnette : pas de science ni de culture pleines }
  If (C^[Cn].Flags And CF_PUPPET) <> 0 Then
  Begin
    C^[Cn].YS := C^[Cn].YS * 3 Div 4; C^[Cn].YC := C^[Cn].YC * 3 Div 4;
  End;
  If C^[Cn].Resist > 0 Then
  Begin
    C^[Cn].YP := 0; C^[Cn].YS := 0; C^[Cn].YG := 0; C^[Cn].YC := 0;
    If C^[Cn].YF > 0 Then C^[Cn].YF := 0;
  End;
End;

{ ---- force et defense ---- }

Function CityStrength(Cn : LongInt) : LongInt;
Var S, B, M, P : LongInt;
Begin
  P := C^[Cn].Own;
  S := 80 + C^[Cn].Pop * 7 + Pl[P].Era * 25;
  For B := 0 To NBLD - 1 Do
    If C^[Cn].B[B] <> 0 Then S := S + BPct[B, BPC_DEF];
  If T^[C^[Cn].Pos].Elev = E_HILL Then S := S + S Div 4;
  M := T^[C^[Cn].Pos].UM;
  If (M >= 0) And (U^[M].Own = P) And Not UnitNaval(M) Then S := S + UStr[U^[M].Typ] * 10 Div 6;
  If (C^[Cn].Flags And CF_CS) <> 0 Then S := S + 30;
  If (P >= 0) And (P < MAXCIV) Then S := S * (100 + PE(P, EF_DEFC)) Div 100;
  CityStrength := S Div 10;
End;

Function CityMaxHP(Cn : LongInt) : LongInt;
Var B, H : LongInt;
Begin
  H := 200;
  For B := 0 To NBLD - 1 Do
    If C^[Cn].B[B] <> 0 Then H := H + BPct[B, BPC_HP];
  CityMaxHP := H;
End;

{ ---- fondation ---- }

Function CanFoundAt(P, I : LongInt; Var Why : String) : Boolean;
Var K, J, O : LongInt;
Begin
  CanFoundAt := False; Why := '';
  If (I < 0) Or Not IsLand(I) Or Impassable(I) Then
  Begin
    Why := 'Terrain impropre '#133' une ville.';
    Exit;
  End;
  O := T^[I].Owner - 1;
  If (O >= 0) And (O <> P) Then
  Begin
    Why := 'Cette case appartient '#133' une autre civilisation.';
    Exit;
  End;
  For K := 0 To 36 Do
  Begin
    J := RingTile(I, K);
    If (J >= 0) And ((T^[J].Flags And TF_CITY) <> 0) Then
    Begin
      Why := 'Trop pr'#138's d''une autre ville (4 cases au moins entre les centres).';
      Exit;
    End;
  End;
  CanFoundAt := True;
End;

Procedure SetCapital(P, Cn : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
    Begin
      C^[K].Flags := C^[K].Flags And Not CF_CAPITAL;
      C^[K].B[B_PALACE] := 0;
    End;
  Pl[P].Capital := Cn;
  If Cn >= 0 Then
  Begin
    C^[Cn].Flags := C^[Cn].Flags Or CF_CAPITAL;
    C^[Cn].B[B_PALACE] := 1;
  End;
End;

Procedure ChooseProduction(Cn : LongInt); Forward;

Function FoundCity(P, I : LongInt) : LongInt;
Var Cn, K, J : LongInt;
Begin
  FoundCity := -1;
  Cn := -1;
  For K := 0 To MAXC - 1 Do
    If C^[K].Alive = 0 Then
    Begin
      Cn := K;
      Break;
    End;
  If Cn < 0 Then Exit;
  FillChar(C^[Cn], SizeOf(TCity), 0);
  If Cn >= NC Then NC := Cn + 1;
  C^[Cn].Alive := 1; C^[Cn].Own := P; C^[Cn].OrigOwn := P; C^[Cn].Pos := I;
  C^[Cn].Name := NextCityName(P);
  C^[Cn].Pop := 1; C^[Cn].Founded := Turn; C^[Cn].Rel := 255;
  C^[Cn].BuildK := BK_NONE; C^[Cn].BuildI := -1;
  If (P >= MAXCIV) And (P < BARB) Then C^[Cn].Flags := C^[Cn].Flags Or CF_CS;
  T^[I].Flags := T^[I].Flags Or TF_CITY;
  If T^[I].Feat <> F_FLOOD Then T^[I].Feat := F_NONE;
  T^[I].Imp := I_NONE;
  T^[I].Road := MaxI(T^[I].Road, 1);
  If (T^[I].Flags And TF_COASTAL) <> 0 Then C^[Cn].Flags := C^[Cn].Flags Or CF_COAST;
  { centre et premier anneau }
  T^[I].Owner := 0; T^[I].City := -1;
  SetTileOwner(I, Cn);
  For K := 1 To 6 Do
  Begin
    J := RingTile(I, K);
    If (J >= 0) And (T^[J].Owner = 0) Then SetTileOwner(J, Cn);
  End;
  AddSight(P, I, 2, 1);
  If Pl[P].NCity = 0 Then
  Begin
    SetCapital(P, Cn);
    C^[Cn].Flags := C^[Cn].Flags Or CF_ORIGCAP;
  End;
  Inc(Pl[P].NCity);
  Inc(StatFound);
  C^[Cn].HP := CityMaxHP(Cn);
  AutoAssign(Cn);
  CityYields(Cn);
  FxAdd(FX_FOUND, I, I, 0);
  EvCity := 1;
  DipFounded(P, I);
  FoundCity := Cn;
End;

{ ---- ce qu'une ville peut construire ---- }

Function ResFree(P, R : LongInt) : LongInt;
Begin
  If R <= 0 Then ResFree := 99 Else ResFree := ResHave[P, R] - ResUsed[P, R];
End;

Function CanBuildUnit(Cn, Ty : LongInt) : Boolean;
Var P, Cv, N : LongInt;
Begin
  CanBuildUnit := False;
  P := C^[Cn].Own;
  If (UTech[Ty] = -2) Or (UFlags[Ty] And UF_GREAT <> 0) Then Exit;
  If Not HasTech(P, UTech[Ty]) Then Exit;
  Cv := -1;
  If IsMajor(P) Then Cv := Pl[P].Civ;
  If (UCiv[Ty] >= 0) And (UCiv[Ty] <> Cv) Then Exit;
  { remplacee par une unite exclusive }
  If CivUnitOf(P, Ty) <> Ty Then Exit;
  If ((Ty = U_CARAVAN) Or (Ty = U_CARGO)) And (TradeFree(P) <= 0) Then Exit;
  If (Ty = U_ARCHEO) And (DigLeft <= 0) Then Exit;
  If TypeNaval(Ty) And ((C^[Cn].Flags And CF_COAST) = 0) Then Exit;
  If (Ty = U_SETTLER) And ((P >= MAXCIV) Or (C^[Cn].Pop < 2)) Then Exit;
  If (Ty = U_TRIREME) Or (Ty = U_GALLEY) Then
    If (C^[Cn].Flags And CF_COAST) = 0 Then Exit;
  If (URes[Ty] > 0) And (ResFree(P, URes[Ty]) < 1) Then Exit;
  { unite depassee : une meilleure est disponible plus loin dans la
    lignee (le guerrier sans fer est depasse par le mousquetaire) }
  N := UUpg[BaseUnitOf(Ty)]; Cv := 0;
  While (N >= 0) And (Cv < 8) Do
  Begin
    If HasTech(P, UTech[N]) And ((URes[N] = 0) Or (ResFree(P, URes[N]) >= 1)) Then Exit;
    N := UUpg[N]; Inc(Cv);
  End;
  CanBuildUnit := True;
End;

Function CivHasBld(P, B : LongInt) : Boolean;
Var K : LongInt;
Begin
  CivHasBld := False;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].B[B] <> 0) Then
    Begin
      CivHasBld := True;
      Exit;
    End;
End;

Function CanBuildBld(Cn, B : LongInt) : Boolean;
Var P, Cv, K, Fl : LongInt;
Begin
  CanBuildBld := False;
  P := C^[Cn].Own;
  Fl := BFlags[B];
  If (Fl And BF_NOBUILD) <> 0 Then Exit;
  If C^[Cn].B[B] <> 0 Then Exit;
  If Not HasTech(P, BTech[B]) Then Exit;
  { programme spatial et pieces du vaisseau : dans la capitale seulement }
  If ((Fl And BF_CAPITAL) <> 0) And (Pl[P].Capital <> Cn) Then Exit;
  If (B >= B_SHIP1) And (B < B_SHIP1 + NSHIP) And Not CivHasBld(P, B_APOLLO) Then Exit;
  Cv := -1;
  If IsMajor(P) Then Cv := Pl[P].Civ;
  If (BCiv[B] >= 0) And (BCiv[B] <> Cv) Then Exit;
  { remplace par un batiment exclusif }
  For K := 38 To 47 Do
    If (BRepl[K] = B) And (BCiv[K] = Cv) Then Exit;
  If (BRepl[B] >= 0) And (C^[Cn].B[BRepl[B]] <> 0) Then Exit;
  If (BPre[B] >= 0) And (C^[Cn].B[BPre[B]] = 0) Then
  Begin
    { le batiment exclusif compte pour celui qu'il remplace }
    Fl := 0;
    For K := 38 To 47 Do
      If (BRepl[K] = BPre[B]) And (C^[Cn].B[K] <> 0) Then Fl := 1;
    If Fl = 0 Then Exit;
    Fl := BFlags[B];
  End;
  If ((Fl And BF_COAST) <> 0) And ((C^[Cn].Flags And CF_COAST) = 0) Then Exit;
  If ((Fl And BF_RIVER) <> 0) And (T^[C^[Cn].Pos].River = 0) Then Exit;
  If ((Fl And BF_WORLD) <> 0) And (BldOwner[B] >= 0) Then Exit;
  If ((Fl And (BF_WORLD Or BF_NAT)) <> 0) And (P >= MAXCIV) Then Exit;
  If ((Fl And BF_NAT) <> 0) And CivHasBld(P, B) Then Exit;
  If (BRes[B] > 0) And (ResHave[P, BRes[B]] < 1) Then Exit;
  { une seule centrale par ville }
  If ((B = B_NUCLEAR) Or (B = B_SOLAR)) And ((C^[Cn].B[B_NUCLEAR] <> 0) Or (C^[Cn].B[B_SOLAR] <> 0)) Then Exit;
  { merveille deja en chantier ailleurs dans l'empire }
  If (Fl And (BF_WORLD Or BF_NAT)) <> 0 Then
    For K := 0 To NC - 1 Do
      If (K <> Cn) And (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].BuildK = BK_BLD) And (C^[K].BuildI = B) Then Exit;
  CanBuildBld := True;
End;

Function BuildCost(Cn, K, I : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If K = BK_UNIT Then V := UCost[I]
  Else If K = BK_BLD Then V := BCost[I];
  BuildCost := PlayerCost(C^[Cn].Own, V);
End;

Function BuildName(K, I : LongInt) : String;
Begin
  Case K Of
    BK_UNIT : BuildName := UName[I];
    BK_BLD : BuildName := BName[I];
    BK_WEALTH : BuildName := 'Richesse';
    BK_SCIENCE : BuildName := 'Recherche';
  Else
    BuildName := '(rien)';
  End;
End;

Function BuildTurns(Cn : LongInt) : LongInt;
Var Cst : LongInt;
Begin
  If (C^[Cn].BuildK <> BK_UNIT) And (C^[Cn].BuildK <> BK_BLD) Then
  Begin
    BuildTurns := 0;
    Exit;
  End;
  Cst := BuildCost(Cn, C^[Cn].BuildK, C^[Cn].BuildI);
  If C^[Cn].YP <= 0 Then BuildTurns := 999
  Else BuildTurns := MaxI(1, CeilDiv(Cst - C^[Cn].Prod, C^[Cn].YP));
End;

Function BuyCost(Cn : LongInt) : LongInt;
Var Cst, R : LongInt;
Begin
  BuyCost := -1;
  If (C^[Cn].BuildK <> BK_UNIT) And (C^[Cn].BuildK <> BK_BLD) Then Exit;
  If (C^[Cn].BuildK = BK_BLD) And ((BFlags[C^[Cn].BuildI] And (BF_WORLD Or BF_NAT)) <> 0) Then Exit;
  If (C^[Cn].Flags And CF_PUPPET) <> 0 Then Exit;
  Cst := BuildCost(Cn, C^[Cn].BuildK, C^[Cn].BuildI);
  R := MaxI(0, Cst - C^[Cn].Prod);
  If C^[Cn].BuildK = BK_UNIT Then R := R * 2 + 20 Else R := R * 2 + R Div 4 + 30;
  BuyCost := R * (100 - MinI(50, PE(C^[Cn].Own, EF_BUY))) Div 100;
End;

Procedure SetBuild(Cn, K, I : LongInt);
Begin
  If (C^[Cn].BuildK <> K) Or (C^[Cn].BuildI <> I) Then
  Begin
    { la production accumulee est gardee, mais une partie est perdue en changeant de categorie }
    If (C^[Cn].BuildK <> K) And (C^[Cn].BuildK <> BK_NONE) Then C^[Cn].Prod := C^[Cn].Prod * 3 Div 4;
  End;
  C^[Cn].BuildK := K; C^[Cn].BuildI := I;
End;

{ case libre pres de la ville pour une nouvelle unite }
Function SpawnTile(I, Ty : LongInt) : LongInt;
Var K, J : LongInt; Civ : Boolean;
Begin
  Civ := UClass[Ty] = UC_CIVIL;
  SpawnTile := -1;
  For K := 0 To 18 Do
  Begin
    J := RingTile(I, K);
    If J < 0 Then Continue;
    If TypeNaval(Ty) <> IsWater(J) Then
      If Not ((K = 0) And TypeNaval(Ty)) Then Continue;
    If Not TypeNaval(Ty) And Impassable(J) Then Continue;
    If Civ And (T^[J].UC >= 0) Then Continue;
    If Not Civ And (T^[J].UM >= 0) Then Continue;
    If (K > 0) And ((T^[J].Flags And TF_CITY) <> 0) Then Continue;
    SpawnTile := J;
    Exit;
  End;
End;

Function UnitXpBonus(Cn, Ty : LongInt) : LongInt;
Var B, X : LongInt;
Begin
  X := 0;
  If UClass[Ty] = UC_CIVIL Then
  Begin
    UnitXpBonus := 0;
    Exit;
  End;
  For B := 0 To NBLD - 1 Do
    If C^[Cn].B[B] <> 0 Then X := X + BPct[B, BPC_XP];
  UnitXpBonus := X;
End;

Function CityMakeUnit(Cn, Ty : LongInt) : LongInt;
Var J, K : LongInt;
Begin
  CityMakeUnit := -1;
  J := SpawnTile(C^[Cn].Pos, Ty);
  If J < 0 Then Exit;
  K := NewUnit(Ty, C^[Cn].Own, J);
  If K < 0 Then Exit;
  U^[K].Xp := UnitXpBonus(Cn, Ty);
  GainXp(K, 0);
  CityMakeUnit := K;
End;

{ ---- prise d'une ville ---- }

Procedure Eliminate(P : LongInt); Forward;
Procedure WonderQueue(B, P : LongInt); Forward;
Procedure DipPush0(P, Sc, Arg : LongInt); Forward;
Procedure DipFounded(P, I : LongInt); Forward;
Procedure DipCaptured(Old, P : LongInt); Forward;
Procedure DipEliminated(P : LongInt); Forward;
Procedure DealRes(P : LongInt); Forward;
Procedure CsCampCleared(P, I : LongInt); Forward;
Procedure CsWonderBuilt(P : LongInt); Forward;
Procedure RecalcResources(P : LongInt); Forward;

Procedure ChangeCityOwner(Cn, P : LongInt);
Var Old, K, J, Bb : LongInt;
Begin
  Old := C^[Cn].Own;
  AddSight(Old, C^[Cn].Pos, 2, -1);
  C^[Cn].Own := P;
  For K := 0 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    If (J >= 0) And (T^[J].City = Cn) Then
    Begin
      T^[J].City := -1;
      T^[J].Owner := Old + 1;
      SetTileOwner(J, Cn);
    End;
  End;
  AddSight(P, C^[Cn].Pos, 2, 1);
  Dec(Pl[Old].NCity); Inc(Pl[P].NCity);
  If (C^[Cn].Flags And CF_CAPITAL) <> 0 Then
  Begin
    C^[Cn].Flags := C^[Cn].Flags And Not CF_CAPITAL;
    C^[Cn].B[B_PALACE] := 0;
    Pl[Old].Capital := -1;
    { nouvelle capitale : la plus grande ville restante }
    Bb := -1;
    For K := 0 To NC - 1 Do
      If (C^[K].Alive <> 0) And (C^[K].Own = Old) And (K <> Cn) Then
        If (Bb < 0) Or (C^[K].Pop > C^[Bb].Pop) Then Bb := K;
    If Bb >= 0 Then SetCapital(Old, Bb);
  End;
  If (P >= MAXCIV) And (P < BARB) Then C^[Cn].Flags := C^[Cn].Flags Or CF_CS
  Else C^[Cn].Flags := C^[Cn].Flags And Not CF_CS;
  If Pl[P].NCity = 1 Then SetCapital(P, Cn);
  C^[Cn].BuildK := BK_NONE; C^[Cn].BuildI := -1; C^[Cn].Prod := 0;
  For K := 0 To 3 Do C^[Cn].QK[K] := 0;
  RecalcResources(Old); RecalcResources(P);
End;

Procedure CaptureCity(Cn, P, K : LongInt);
Var Old, M, Q, B : LongInt;
Begin
  Old := C^[Cn].Own;
  If P = BARB Then
  Begin
    { les barbares pillent la ville sans la garder }
    Pl[Old].Gold := Pl[Old].Gold Div 2;
    C^[Cn].Pop := MaxI(1, C^[Cn].Pop - 1);
    C^[Cn].HP := 50;
    Note(Old, 'Les barbares ont pill'#130' ' + C^[Cn].Name + ' !');
    Exit;
  End;
  { la garnison et les civils sont perdus ou captures }
  M := T^[C^[Cn].Pos].UM;
  If M >= 0 Then KillUnit(M);
  Q := T^[C^[Cn].Pos].UC;
  If Q >= 0 Then KillUnit(Q);
  ChangeCityOwner(Cn, P);
  Inc(StatCapt);
  DipCaptured(Old, P);
  C^[Cn].Pop := MaxI(1, C^[Cn].Pop - MaxI(1, C^[Cn].Pop Div 4));
  { une partie des batiments est detruite (pas les merveilles) }
  For B := 1 To NBLD - 1 Do
    If (C^[Cn].B[B] <> 0) And ((BFlags[B] And (BF_WORLD Or BF_NAT)) = 0) Then
      If Hash(Cn, B, Turn) Mod 100 < 40 Then C^[Cn].B[B] := 0;
  For B := 0 To NBLD - 1 Do
    If ((BFlags[B] And BF_NAT) <> 0) Then C^[Cn].B[B] := 0;
  C^[Cn].HP := 50;
  C^[Cn].Resist := MinI(10, C^[Cn].Pop);
  C^[Cn].Flags := C^[Cn].Flags Or CF_OCCUP;
  C^[Cn].Food := 0;
  { l'unite entre dans la ville }
  If (K >= 0) And (U^[K].Alive <> 0) Then
  Begin
    U^[K].Mv := MaxI(U^[K].Mv, 1);
    If StepUnit(K, C^[Cn].Pos) Then ;
    U^[K].Mv := 0;
  End;
  FxAdd(FX_CAPTURE, C^[Cn].Pos, C^[Cn].Pos, 0);
  Note(Old, C^[Cn].Name + ' est tomb'#130'e aux mains de ' + PlName(P) + ' !');
  NoteAt(P, C^[Cn].Pos, 'Vous avez pris ' + C^[Cn].Name + '.');
  If P = HumanP Then
  Begin
    CapturePend := Cn; CaptureFrom := Old;
  End
  Else
  Begin
    { IA : marionnette pour les petites villes, annexion sinon }
    If (C^[Cn].Pop <= 4) And ((C^[Cn].Flags And CF_ORIGCAP) = 0) Then C^[Cn].Flags := C^[Cn].Flags Or CF_PUPPET;
  End;
  AutoAssign(Cn);
  CityYields(Cn);
  If Pl[Old].NCity <= 0 Then Eliminate(Old);
End;

{ raser (destruction progressive : une population par tour) }
Procedure RazeCity(Cn : LongInt);
Begin
  If ((C^[Cn].Flags And CF_ORIGCAP) <> 0) Or (C^[Cn].OrigOwn >= MAXCIV) Then Exit;
  C^[Cn].Flags := C^[Cn].Flags Or CF_RAZE;
End;

Procedure DestroyCity(Cn : LongInt);
Var K, J, P : LongInt;
Begin
  P := C^[Cn].Own;
  For K := 0 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    If (J >= 0) And (T^[J].City = Cn) Then
    Begin
      SetTileOwner(J, -1);
      T^[J].Owner := 0; T^[J].City := -1;
    End;
    If (J >= 0) And (T^[J].Work = Cn) Then T^[J].Work := -1;
  End;
  AddSight(P, C^[Cn].Pos, 2, -1);
  T^[C^[Cn].Pos].Flags := T^[C^[Cn].Pos].Flags And Not TF_CITY;
  For K := 0 To NBLD - 1 Do
    If BldOwner[K] = Cn Then BldOwner[K] := -2;
  C^[Cn].Alive := 0; Inc(StatRazed);
  Dec(Pl[P].NCity);
  Note(P, C^[Cn].Name + ' a '#130't'#130' ras'#130'e.');
  If (C^[Cn].Flags And CF_CAPITAL) <> 0 Then SetCapital(P, -1);
  RecalcResources(P);
End;

{ ==================================================================== }
{ Partie 13 : economie, bonheur, technologies                           }
{ ==================================================================== }

Var
  ConnGen : LongInt;
  ConnMark : PLA;                       { case reliee a la capitale (generation par joueur) }
  ConnTag : Array[0..MAXPL - 1] Of LongInt;

{ reseau de routes depuis la capitale (une fois par tour et par joueur) }
Procedure CalcConnections(P : LongInt);
Var Q : PLA; Q0, Q1, I, D, N, Cap, O : LongInt;
Begin
  Inc(ConnGen);
  ConnTag[P] := ConnGen;
  Cap := Pl[P].Capital;
  If (Cap < 0) Or (C^[Cap].Alive = 0) Then Exit;
  Q := HeapT;                           { tableau de travail partage (hors recherche de chemin) }
  Q0 := 0; Q1 := 1; Q^[0] := C^[Cap].Pos; ConnMark^[C^[Cap].Pos] := ConnGen;
  While (Q0 < Q1) And (Q1 < MAXN - 6) Do
  Begin
    I := Q^[Q0]; Inc(Q0);
    For D := 0 To 5 Do
    Begin
      N := Nb(I, D);
      If (N < 0) Or (ConnMark^[N] = ConnGen) Then Continue;
      If (T^[N].Road = 0) And ((T^[N].Flags And TF_CITY) = 0) Then Continue;
      O := T^[N].Owner - 1;
      If (O >= 0) And AtWar(P, O) Then Continue;
      ConnMark^[N] := ConnGen;
      Q^[Q1] := N; Inc(Q1);
    End;
  End;
End;

Function CityConnected(Cn : LongInt) : Boolean;
Var P : LongInt;
Begin
  P := C^[Cn].Own;
  CityConnected := (ConnTag[P] > 0) And (ConnMark^[C^[Cn].Pos] = ConnTag[P]);
End;

{ ressources reliees : ressource revelee, amenagement adapte (ou centre de ville) }
Procedure RecalcResources(P : LongInt);
Var I, R, Q : LongInt;
Begin
  If (P < 0) Or (P >= MAXPL) Then Exit;
  For R := 0 To NRES - 1 Do ResHave[P, R] := 0;
  For I := 0 To MapN - 1 Do
  Begin
    R := T^[I].Res;
    If (R = 0) Or (T^[I].Owner <> P + 1) Then Continue;
    If (ResTech[R] >= 0) And Not HasTech(P, ResTech[R]) Then Continue;
    If ((T^[I].Flags And TF_CITY) = 0) And ((T^[I].Imp <> ResImp[R]) Or ((T^[I].Pill And 1) <> 0)) Then Continue;
    If ResKind[R] = RK_STRAT Then
    Begin
      Q := T^[I].ResQ;
      If IsMajor(P) And (Pl[P].Civ = 6) Then Q := Q * 2;
      ResHave[P, R] := ResHave[P, R] + Q;
    End
    Else Inc(ResHave[P, R]);
  End;
  DealRes(P);
End;

Function TechCost(P, K : LongInt) : LongInt;
Var V, N : LongInt;
Begin
  V := TechCost0[K];
  N := MaxI(0, Pl[P].NCity - 1);
  If IsMajor(P) Then V := V * (100 + 5 * MinI(N, 20)) Div 100;
  TechCost := PlayerCost(P, V);
End;

Function TechAvail(P, K : LongInt) : Boolean;
Begin
  TechAvail := (TechHave^[P * NTECH + K] = 0) And
    ((TPre1[K] < 0) Or HasTech(P, TPre1[K])) And ((TPre2[K] < 0) Or HasTech(P, TPre2[K])) And
    ((TPre3[K] < 0) Or HasTech(P, TPre3[K]));
End;

Procedure ChooseTech(P : LongInt); Forward;

Procedure GrantTech(P, K : LongInt);
Var E, J : LongInt;
Begin
  If TechHave^[P * NTECH + K] <> 0 Then Exit;
  TechHave^[P * NTECH + K] := 1;
  E := TechEra[K];
  If E > Pl[P].Era Then
  Begin
    Pl[P].Era := E;
    If P = HumanP Then Note(P, 'Votre civilisation entre dans l'''#138're ' + EraName[E] + '.');
  End;
  If Pl[P].CurTech = K Then Pl[P].CurTech := -1;
  { ressources revelees }
  For J := 1 To NRES - 1 Do
    If ResTech[J] = K Then RecalcResources(P);
  If P = HumanP Then
  Begin
    Note(P, 'D'#130'couverte : ' + TechName[K] + '.');
    EvTech := K + 1;
    PlaySnd(SN_TECH);
  End;
End;

Function CountTechs(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NTECH - 1 Do
    If TechHave^[P * NTECH + K] <> 0 Then Inc(N);
  CountTechs := N;
End;

Procedure Meet(A, B : LongInt);
Begin
  If (A < 0) Or (B < 0) Or (A = B) Or (A = BARB) Or (B = BARB) Then Exit;
  If Rel^[A, B].Met <> 0 Then Exit;
  Rel^[A, B].Met := 1; Rel^[B, A].Met := 1;
  Rel^[A, B].Turns := 0; Rel^[B, A].Turns := 0;
  If (A = HumanP) Or (B = HumanP) Then
  Begin
    If A = HumanP Then A := B;
    If A >= MAXCIV Then
    Begin
      Note(HumanP, 'Vous rencontrez la cit'#130'-'#144'tat ' + CSTypeName[Pl[A].CSKind] + ' de ' + PlName(A) + ' (+15 or).');
      Inc(Pl[HumanP].Gold, 15);
    End
    Else
    Begin
      Note(HumanP, 'Vous rencontrez ' + CivLeader[Pl[A].Civ] + ', dirigeant de ' + PlName(A) + '.');
      DipPush0(A, SC_MEET, 0);
    End;
    EvMet := A + 1;
  End;
End;

Procedure Eliminate(P : LongInt);
Var K : LongInt;
Begin
  If Pl[P].Alive = 0 Then Exit;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) Then KillUnit(K);
  Pl[P].Alive := 0;
  Inc(StatElim);
  Note(-1, PlName(P) + ' a '#130't'#130' an'#130'antie !');
  DipEliminated(P);
  If P = HumanP Then
  Begin
    GameOver := 1; Winner := -1; WinKind := 0;
  End;
End;

{ ---- bonheur ---- }

Procedure CalcHappiness(P : LongInt);
Var H, Un, K, R, Lux, Cv : LongInt;
Begin
  If P >= MAXCIV Then
  Begin
    Pl[P].Happy := 5;
    Exit;
  End;
  Cv := Pl[P].Civ;
  If P = HumanP Then H := DiffHappy[Diff] Else H := 12 + MaxI(0, Diff - 3) * 2;
  Lux := 0;
  For R := 1 To NRES - 1 Do
    If (ResKind[R] = RK_LUX) And (ResHave[P, R] > 0) Then Inc(Lux);
  H := H + Lux * 4;
  If Cv = 12 Then H := H + Lux;
  { cites-Etats mercantiles amies et alliees }
  For K := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[K].Alive <> 0) And (Pl[K].CSKind = CS_MERC) Then
    Begin
      If Pl[K].Ally = P Then H := H + 4
      Else If Rel^[K, P].Infl >= 30 Then H := H + 2;
    End;
  Pl[P].LuxHappy := Lux * 4;
  Un := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
    Begin
      H := H + C^[K].Happy;
      If (C^[K].Flags And CF_PUPPET) <> 0 Then Un := Un + 1 + C^[K].Pop * 2 Div 3
      Else
      Begin
        If Cv = 9 Then Un := Un + 2 + C^[K].Pop Div 2 Else Un := Un + 2 + (C^[K].Pop * 3 + 2) Div 4;
        If (C^[K].Flags And CF_OCCUP) <> 0 Then Un := Un + C^[K].Pop;
      End;
    End;
  Phase3Happy(P, H, Un);
  Pl[P].Happy := H - Un;
End;

{ ---- or, entretien ---- }

Function UnitUpkeep(P : LongInt) : LongInt;
Var N, Free, V : LongInt;
Begin
  N := 0;
  For V := 0 To NU - 1 Do
    If (U^[V].Alive <> 0) And (U^[V].Own = P) And (UClass[U^[V].Typ] <> UC_CIVIL) Then Inc(N);
  Free := 3 + Pl[P].NCity;
  N := MaxI(0, N - Free);
  V := N * (100 + Turn * 100 Div MaxI(1, MaxTurn Div 2)) Div 100;
  If IsMajor(P) And (Pl[P].Civ = 4) Then V := V * 3 Div 4;
  V := V * (100 - MinI(60, PE(P, EF_UPKEEP))) Div 100;
  If CgHas(CG_NONPROLIF) Then V := V * 5 Div 4;
  UnitUpkeep := V;
End;

Function BldUpkeep(P : LongInt) : LongInt;
Var K, B, V : LongInt;
Begin
  V := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
      For B := 0 To NBLD - 1 Do
        If C^[K].B[B] <> 0 Then V := V + BUpk[B];
  BldUpkeep := V;
End;

{ ---- vestiges anciens et campements barbares ---- }

Procedure RuinsReward(K : LongInt);
Var P, I, R, Tk, Best, Cn, J, N : LongInt;
Begin
  P := U^[K].Own; I := U^[K].Pos;
  T^[I].Imp := I_NONE;
  If P >= MAXCIV Then Exit;
  R := Rnd(6);
  Case R Of
    0, 1 :
      Begin
        N := 30 + Rnd(50);
        Inc(Pl[P].Gold, N);
        NoteAt(P, I, 'Vestiges anciens : vous trouvez ' + IStr(N) + ' pi'#138'ces d''or.');
      End;
    2 :
      Begin
        Best := -1;
        For Tk := 0 To NTECH - 1 Do
          If TechAvail(P, Tk) And ((Best < 0) Or (TechCost0[Tk] < TechCost0[Best])) Then Best := Tk;
        If Best >= 0 Then
        Begin
          NoteAt(P, I, 'Vestiges anciens : des parchemins vous apprennent ' + TechName[Best] + ' !');
          GrantTech(P, Best);
        End;
      End;
    3 :
      Begin
        For J := 0 To 36 Do
        Begin
          N := RingTile(I, J);
          If N >= 0 Then Seen[P]^[N] := Seen[P]^[N] Or $8000;
        End;
        SightDirty := 1;
        NoteAt(P, I, 'Vestiges anciens : une vieille carte r'#130'v'#138'le les environs.');
      End;
    4 :
      Begin
        Cn := -1;
        For J := 0 To NC - 1 Do
          If (C^[J].Alive <> 0) And (C^[J].Own = P) Then
            If (Cn < 0) Or (HexDist(C^[J].Pos, I) < HexDist(C^[Cn].Pos, I)) Then Cn := J;
        If Cn >= 0 Then
        Begin
          Inc(C^[Cn].Pop); C^[Cn].Dirty := 1;
          NoteAt(P, I, 'Vestiges anciens : des survivants rejoignent ' + C^[Cn].Name + ' (+1 habitant).');
        End
        Else Inc(Pl[P].Gold, 40);
      End;
    5 :
      Begin
        If UClass[U^[K].Typ] <> UC_CIVIL Then
        Begin
          U^[K].Xp := U^[K].Xp + 10;
          GainXp(K, 0);
          NoteAt(P, I, 'Vestiges anciens : vos soldats apprennent de vieilles tactiques (+10 exp'#130'rience).');
        End
        Else
        Begin
          Inc(Pl[P].Gold, 50);
          NoteAt(P, I, 'Vestiges anciens : 50 pi'#138'ces d''or.');
        End;
      End;
  End;
End;

Procedure CampCleared(K, I : LongInt);
Var P, N : LongInt;
Begin
  P := U^[K].Own;
  T^[I].Imp := I_NONE;
  N := 25 + Rnd(25);
  Inc(Pl[P].Gold, N);
  NoteAt(P, I, 'Campement barbare d'#130'truit : ' + IStr(N) + ' or.');
  { Allemagne : les guerriers du campement peuvent se rallier }
  If IsMajor(P) And (Pl[P].Civ = 4) And (Rnd(2) = 0) Then
    If NewUnit(CivUnitOf(P, U_WARRIOR), P, I) >= 0 Then Note(P, 'Des guerriers du campement se rallient '#133' vous.');
End;

{ score (tableau et victoire au pointage) }
Procedure CalcScore(P : LongInt);
Var K, S, B : LongInt;
Begin
  S := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
    Begin
      S := S + 10 + C^[K].Pop * 4;
      For B := B_FIRSTWONDER To B_LASTWONDER Do
        If C^[K].B[B] <> 0 Then S := S + 25;
    End;
  S := S + CountTechs(P) * 4;
  For K := 0 To MapN - 1 Do
    If T^[K].Owner = P + 1 Then Inc(S);
  Pl[P].Score := S;
End;

{ ==================================================================== }
{ Partie 13 bis : politiques sociales, ideologies, tourisme, religion,  }
{ personnages illustres, oeuvres, archeologie, routes commerciales      }
{ ==================================================================== }
{ Les politiques et les principes d'ideologie s'achetent avec la culture
  accumulee (CultPool, distincte de la culture de toute la partie, Cult).
  Leurs effets sont additionnes dans Pl3[P].Eff par RecalcEff ; les calculs
  du jeu les lisent par PE(P, effet). La religion suit le modele de la
  pression : chaque ville garde une pression par religion (RelP) que les
  villes voisines, les routes commerciales et les missionnaires augmentent ;
  la religion majoritaire donne ses croyances de fidele. Les personnages
  illustres naissent des points des batiments, des specialistes et des
  merveilles ; leurs oeuvres occupent les emplacements des batiments et
  donnent culture et tourisme. Le tourisme cumule d'une civilisation sur
  une autre, compare a la culture de toute la partie de celle-ci, donne
  l'influence culturelle (victoire culturelle : influente partout). }

Var
  TrGen, TrFrom, TrQ, TrDst : PLA;      { parcours en largeur des routes }
  TrGenCur : LongInt;
  IdeoUnh : Array[0..MAXCIV - 1] Of LongInt;   { mecontentement du a la pression ideologique }
  NwOwn, LmOwn : Array[0..MAXCIV - 1] Of LongInt;  { merveilles naturelles, monuments historiques }
  { evenements pour le joueur humain (boites de dialogue) }
  Ev3K, Ev3A : Array[0..15] Of LongInt;
  Ev3N, PanthAsked, PolAsked, IdeoAsked : LongInt;
  { destinations d'une route commerciale }
  TdN : LongInt;
  TdC, TdG, TdS, TdR, TdL : Array[0..23] Of LongInt;
  TdPath : Array[0..TRPATH - 1] Of SmallInt;
  TdPLen : LongInt;

Const
  EV_PANTH = 1; EV_GP = 2; EV_VOTE = 3; EV_IDEO = 4; EV_POLICY = 5; EV_RELFOUND = 6; EV_CGFOUND = 7;

Procedure Ev3Add(K, A : LongInt);
Var J : LongInt;
Begin
  If (HumanP < 0) Or (AutoAll <> 0) Or (TestMode <> 0) Then Exit;
  For J := 0 To Ev3N - 1 Do
    If (Ev3K[J] = K) And (Ev3A[J] = A) Then Exit;
  If Ev3N > 15 Then Exit;
  Ev3K[Ev3N] := K; Ev3A[Ev3N] := A;
  Inc(Ev3N);
End;

{ ---- effets ---- }

Procedure AddEff(P, E, V : LongInt);
Begin
  If (E >= 0) And (E < NEFF) Then Pl3[P].Eff[E] := Pl3[P].Eff[E] + V;
End;

Procedure RecalcEff(P : LongInt);
Var N, K : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  FillChar(Pl3[P].Eff, SizeOf(Pl3[P].Eff), 0);
  For N := 0 To NPOL - 1 Do
    If PolHas(P, N) Then
    Begin
      AddEff(P, PolE1[N], PolV1[N]); AddEff(P, PolE2[N], PolV2[N]);
    End;
  If (Pl3[P].Ideo >= 0) And (Pl3[P].Ideo < NIDEO) Then
    For K := 0 To NTEN - 1 Do
      If ((Pl3[P].TenB Shr K) And 1) <> 0 Then
      Begin
        N := Pl3[P].Ideo * NTEN + K;
        AddEff(P, TenE1[N], TenV1[N]); AddEff(P, TenE2[N], TenV2[N]);
      End;
  { croyances de la religion fondee }
  If FounderBel(P, 18) Then AddEff(P, EF_RELSP, 30);
  If FounderBel(P, 28) Then AddEff(P, EF_RELSP, 50);
  If HasPanth(P, 13) Then AddEff(P, EF_PWOND, 15);
End;

{ ---- politiques sociales ---- }

Function PolicyCostOf(P : LongInt) : LongInt;
Var N, V : LongInt;
Begin
  N := Pl3[P].NPol;
  V := 25 + 12 * N + 4 * N * N;
  V := V * (100 + 8 * MaxI(0, Pl[P].NCity - 1)) Div 100;
  V := V * (100 - MinI(50, PE(P, EF_POLC))) Div 100;
  PolicyCostOf := SpeedCost(V);
End;

Procedure SetPolBit(P, N : LongInt);
Begin
  Pl3[P].PolB[N Div NPB] := Pl3[P].PolB[N Div NPB] Or (1 Shl (N Mod NPB));
End;

Function PolAvail(P, N : LongInt) : Boolean;
Var B, K : LongInt;
Begin
  PolAvail := False;
  If (P < 0) Or (P >= MAXCIV) Or (N < 0) Or (N >= NPOL) Then Exit;
  If PolHas(P, N) Then Exit;
  B := N Div NPB; K := N Mod NPB;
  If Pl[P].Era < BrEra[B] Then Exit;
  If K = 6 Then Exit;
  If K = 0 Then
  Begin
    If (B = BR_PIETY) And PolHas(P, BR_RATIO * NPB) Then Exit;
    If (B = BR_RATIO) And PolHas(P, BR_PIETY * NPB) Then Exit;
    PolAvail := True;
    Exit;
  End;
  If Not PolHas(P, B * NPB) Then Exit;
  If (K = 3) And Not PolHas(P, B * NPB + 1) Then Exit;
  If (K = 4) And Not PolHas(P, B * NPB + 2) Then Exit;
  If (K = 5) And Not (PolHas(P, B * NPB + 3) And PolHas(P, B * NPB + 4)) Then Exit;
  PolAvail := True;
End;

Function BranchCount(P, B : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NPB - 1 Do
    If PolHas(P, B * NPB + K) Then Inc(N);
  BranchCount := N;
End;

Procedure SpawnGreat(P, Ty, Cn : LongInt); Forward;

{ effet immediat d'une politique ou d'un principe }
Procedure PolInstant(P, E, V : LongInt);
Var Cn, Tk, Best : LongInt;
Begin
  Cn := Pl[P].Capital;
  If (Cn < 0) Or (C^[Cn].Alive = 0) Then Exit;
  Case E Of
    EI_WORKER : If CityMakeUnit(Cn, U_WORKER) >= 0 Then ;
    EI_GA :
      Begin
        Pl[P].GATurns := Pl[P].GATurns + V * (100 + PE(P, EF_GA)) Div 100;
        Note(P, 'Un '#131'ge d''or commence !');
      End;
    EI_GP :
      Begin
        If V >= NGP Then V := GP_SCI + Rnd(3);
        SpawnGreat(P, V, Cn);
      End;
    EI_TECH :
      Begin
        Best := -1;
        For Tk := 0 To NTECH - 1 Do
          If TechAvail(P, Tk) And ((Best < 0) Or (TechCost0[Tk] < TechCost0[Best])) Then Best := Tk;
        If Best >= 0 Then
        Begin
          Note(P, 'R'#130'volution scientifique : vous d'#130'couvrez ' + TechName[Best] + '.');
          GrantTech(P, Best);
        End;
      End;
    EI_FREEPOL : Pl3[P].CultPool := Pl3[P].CultPool + PolicyCostOf(P);
  End;
End;

{ adopte la politique N (la culture a deja ete verifiee) }
Procedure AdoptPolicy(P, N : LongInt; Pay : Boolean);
Var B, K, F : LongInt;
Begin
  If Pay Then Pl3[P].CultPool := MaxI(0, Pl3[P].CultPool - PolicyCostOf(P));
  SetPolBit(P, N);
  Inc(Pl3[P].NPol);
  Inc(StatPol);
  PolInstant(P, PolE1[N], PolV1[N]);
  PolInstant(P, PolE2[N], PolV2[N]);
  { achevement de la branche }
  B := N Div NPB;
  F := 1;
  For K := 0 To 5 Do
    If Not PolHas(P, B * NPB + K) Then F := 0;
  If (F <> 0) And Not PolHas(P, B * NPB + 6) Then
  Begin
    SetPolBit(P, B * NPB + 6);
    PolInstant(P, PolE1[B * NPB + 6], PolV1[B * NPB + 6]);
    PolInstant(P, PolE2[B * NPB + 6], PolV2[B * NPB + 6]);
    Note(P, 'Branche ' + BrName[B] + ' achev'#130'e : ' + PolText[B * NPB + 6] + '.');
  End;
  RecalcEff(P);
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then C^[K].Dirty := 1;
End;

{ ---- ideologies ---- }

Function IdeoReady(P : LongInt) : Boolean;
Begin
  IdeoReady := (P >= 0) And (P < MAXCIV) And (Pl[P].Era >= 4) And (Pl3[P].Ideo < 0);
End;

Function TenCount(P, L : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NTEN - 1 Do
    If (TenLvl[K] = L) And (((Pl3[P].TenB Shr K) And 1) <> 0) Then Inc(N);
  TenCount := N;
End;

Function TenAvail(P, K : LongInt) : Boolean;
Var L : LongInt;
Begin
  TenAvail := False;
  If (P < 0) Or (P >= MAXCIV) Or (Pl3[P].Ideo < 0) Then Exit;
  If ((Pl3[P].TenB Shr K) And 1) <> 0 Then Exit;
  L := TenLvl[K];
  If L > 1 Then
    If TenCount(P, L - 1) <= TenCount(P, L) Then Exit;
  TenAvail := True;
End;

Procedure ChooseIdeo(P, I : LongInt);
Begin
  Pl3[P].Ideo := I; Pl3[P].TenB := 0;
  Pl[P].Ideology := I + 1;
  Note(-1, PlName(P) + ' adopte l''id'#130'ologie : ' + IdeoName[I] + '.');
  RecalcEff(P);
End;

Procedure AdoptTenet(P, K : LongInt; Pay : Boolean);
Begin
  If Pay Then Pl3[P].CultPool := MaxI(0, Pl3[P].CultPool - PolicyCostOf(P));
  Pl3[P].TenB := Pl3[P].TenB Or (1 Shl K);
  Inc(Pl3[P].NPol);
  RecalcEff(P);
End;

{ ---- oeuvres d'art ---- }

Function GwSlots(Cn, Cl : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  Case Cl Of
    0 :
      Begin
        N := C^[Cn].B[B_PALACE] + 2 * C^[Cn].B[B_MUSEUM] + C^[Cn].B[B_TEMPLE];
        If C^[Cn].B[80] <> 0 Then N := N + 3;
        N := N + C^[Cn].B[59] + C^[Cn].B[72];
      End;
    1 :
      Begin
        N := C^[Cn].B[B_LIBRARY] + C^[Cn].B[B_UNIVERSITY] + C^[Cn].B[48] + C^[Cn].B[49];
        N := N + 2 * C^[Cn].B[54] + 2 * C^[Cn].B[77];
      End;
    2 : N := C^[Cn].B[B_OPERA] + C^[Cn].B[B_RADIO] + 2 * C^[Cn].B[65] + C^[Cn].B[84];
  End;
  GwSlots := N;
End;

Function GwHave(Cn, Cl : LongInt) : LongInt;
Begin
  Case Cl Of
    0 : GwHave := C^[Cn].GwA;
    1 : GwHave := C^[Cn].GwW;
  Else
    GwHave := C^[Cn].GwM;
  End;
End;

Function CityGW(Cn : LongInt) : LongInt;
Begin
  CityGW := C^[Cn].GwA + C^[Cn].GwW + C^[Cn].GwM;
End;

{ ville de P ou placer une oeuvre de la classe Cl (-1 : aucune place) }
Function GwCity(P, Cl : LongInt) : LongInt;
Var K, Best : LongInt;
Begin
  Best := -1;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) And (GwHave(K, Cl) < GwSlots(K, Cl)) Then
      If (Best < 0) Or (K = Pl[P].Capital) Then Best := K;
  GwCity := Best;
End;

Function PlaceGW(P, Cl : LongInt) : Boolean;
Var Cn : LongInt;
Begin
  PlaceGW := False;
  Cn := GwCity(P, Cl);
  If Cn < 0 Then Exit;
  Case Cl Of
    0 : Inc(C^[Cn].GwA);
    1 : Inc(C^[Cn].GwW);
  Else
    Inc(C^[Cn].GwM);
  End;
  Inc(Pl3[P].GWCount); Inc(StatGW);
  C^[Cn].Dirty := 1;
  PlaceGW := True;
End;

Function GwTotal(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then N := N + CityGW(K);
  GwTotal := N;
End;

{ ---- rendements de la phase 3 ---- }

Procedure Phase3Tile(I, P : LongInt; Var F, Pr, G, Sc, Cu, Fa : LongInt);
Var Im : LongInt;
Begin
  Im := T^[I].Imp;
  If (T^[I].Pill And 1) <> 0 Then Im := I_NONE;
  Case Im Of
    I_ACADEMY : Begin Sc := Sc + 3; If (P >= 0) And HasTech(P, TK_ORDI) Then Sc := Sc + 2; End;
    I_MANUF : Pr := Pr + 4;
    I_CUSTOMS : G := G + 4;
    I_LANDMARK : Cu := Cu + 3;
    I_HOLY : Fa := Fa + 3;
    I_CITADEL : Pr := Pr + 1;
  End;
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  If Pl3[P].Pantheon < 0 Then Exit;
  Case Pl3[P].Pantheon Of
    2 : If (T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Then Inc(Fa);
    3 : If (T^[I].Ter = T_DESERT) And (T^[I].Elev = 0) Then Inc(Fa);
    4 : If Im = I_FISH Then Inc(F);
    8 : If Im = I_PLANT Then Inc(Cu);
    9 : If (Im = I_QUARRY) Or (Im = I_MINE) Then Inc(Cu);
    11 : If T^[I].Ter = T_TUNDRA Then Inc(Fa);
  End;
End;

Procedure Phase3City(Cn : LongInt; Var SF, SP, SG, SS, SC, SFa, Hp, PP, PG, PS, PCu : LongInt);
Var P, R, K, B, M, Fa2 : LongInt; Cap : Boolean;
Begin
  P := C^[Cn].Own;
  Cap := (C^[Cn].Flags And CF_CAPITAL) <> 0;
  { croyances de fidele de la religion majoritaire }
  R := CityRel(Cn);
  If R >= 0 Then
    For K := 1 To 3 Do
    Begin
      B := Relg[R].Bel[K];
      Case B Of
        20 : SFa := SFa + 2;
        21 : SF := SF + 1;
        22 : SS := SS + 2;
        23 : SC := SC + 2;
        24 : Hp := Hp + 1;
        25 : SG := SG + 2;
        26 : SP := SP + 1;
        27 : If C^[Cn].B[B_TEMPLE] <> 0 Then Begin SC := SC + 1; Hp := Hp + 1; End;
        32 : PP := PP + 10;
      End;
    End;
  If (R >= 0) And (Relg[R].Holy = Cn) And (Relg[R].Bel[3] = 30) Then
  Begin
    SFa := SFa + 5; SC := SC + 3;
  End;
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  { foi de base : palais, sanctuaire, temple }
  If Cap Then Inc(SFa);
  SFa := SFa + C^[Cn].B[B_SHRINE] + C^[Cn].B[B_TEMPLE];
  SC := SC + PE(P, EF_CULT); SP := SP + PE(P, EF_PROD); SG := SG + PE(P, EF_GOLD);
  SS := SS + PE(P, EF_SCI); SFa := SFa + PE(P, EF_FAITH); SF := SF + PE(P, EF_FOOD);
  If Cap Then
  Begin
    SC := SC + PE(P, EF_CULTCAP); SF := SF + PE(P, EF_FOODCAP); PS := PS + PE(P, EF_CAPSCI);
  End;
  PP := PP + PE(P, EF_PPROD); PG := PG + PE(P, EF_PGOLD); PS := PS + PE(P, EF_PSCI); PCu := PCu + PE(P, EF_PCULT);
  SS := SS + C^[Cn].Spec * PE(P, EF_SPEC);
  If (C^[Cn].Flags And CF_COAST) <> 0 Then SP := SP + PE(P, EF_COASTP);
  Hp := Hp + PE(P, EF_HAPPYC);
  M := T^[C^[Cn].Pos].UM;
  If (M >= 0) And (U^[M].Own = P) Then
  Begin
    Hp := Hp + PE(P, EF_GARR); SC := SC + PE(P, EF_GARR);
  End;
  Case Pl3[P].Pantheon Of
    0 : Inc(SF);
    1 : If C^[Cn].Pop >= 3 Then Inc(SP);
    6 : If C^[Cn].Pop >= 6 Then Inc(Hp);
    10 : Inc(SC);
    12 : Inc(SS);
  End;
  { croyances fondatrices : dans la capitale }
  R := Pl3[P].FoundRel;
  If Cap And (R >= 0) And (R < NRELMAX) Then
  Begin
    If FounderBel(P, 14) Then SG := SG + Relg[R].NFol Div 4;
    If FounderBel(P, 15) Then SFa := SFa + 2 * Relg[R].Spare;
    If FounderBel(P, 17) Then SS := SS + Relg[R].NCit Div 2;
    If FounderBel(P, 19) Then SC := SC + Relg[R].NCit;
  End;
  { oeuvres : culture }
  SC := SC + CityGW(Cn) * (2 + PE(P, EF_GWORK));
  If CgHas(CG_ARTS) Then PCu := PCu + 10;
  If CgHas(CG_SCIENCE) Then PS := PS + 10;
  Fa2 := PE(P, EF_PFAITH);
  If Fa2 <> 0 Then SFa := SFa * (100 + Fa2) Div 100;
End;

{ bonus de production selon ce qui est construit }
Function ProdPct(Cn : LongInt) : LongInt;
Var P, V, I : LongInt;
Begin
  ProdPct := 0;
  P := C^[Cn].Own;
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  I := C^[Cn].BuildI;
  V := 0;
  If C^[Cn].BuildK = BK_UNIT Then
  Begin
    If UClass[I] <> UC_CIVIL Then V := PE(P, EF_PUNIT);
    If I = U_SETTLER Then V := V + PE(P, EF_PSET);
  End
  Else If C^[Cn].BuildK = BK_BLD Then
  Begin
    If (BFlags[I] And (BF_WORLD Or BF_NAT)) <> 0 Then V := PE(P, EF_PWOND)
    Else V := PE(P, EF_PBLD);
  End;
  ProdPct := V;
End;

Function AlliedCS(P : LongInt) : LongInt;
Var Q, N : LongInt;
Begin
  N := 0;
  For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[Q].Alive <> 0) And (Pl[Q].Ally = P) Then Inc(N);
  AlliedCS := N;
End;

Procedure Phase3Happy(P : LongInt; Var H, Un : LongInt);
Var R : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  H := H + PE(P, EF_HAPPY);
  H := H + (Pl[P].LuxHappy Div 4) * PE(P, EF_HAPLUX);
  If CgHas(CG_BANLUX) And (CgLux > 0) And (CgLux < NRES) Then
    If ResHave[P, CgLux] > 0 Then H := H - 4;
  If CgHas(CG_GAMES) Then H := H + 2;
  H := H + PE(P, EF_CSHAP) * AlliedCS(P);
  R := Pl3[P].FoundRel;
  If (R >= 0) And (R < NRELMAX) And FounderBel(P, 16) Then H := H + Relg[R].NCit Div 3;
  Un := Un * (100 - MinI(50, PE(P, EF_UNHAP))) Div 100;
  Un := Un + IdeoUnh[P];
End;

{ ---- combat ---- }

Function Phase3Power(K : LongInt; Att : Boolean; Tgt : LongInt) : LongInt;
Var P, B, J, D, W, Q : LongInt; Nav : Boolean;
Begin
  P := U^[K].Own; B := 0;
  If (P >= 0) And (P < MAXCIV) Then
  Begin
    B := PE(P, EF_COMBAT);
    If (Tgt >= 0) And (T^[Tgt].UM >= 0) Then
    Begin
      Q := U^[T^[Tgt].UM].Own;
      If Q = BARB Then B := B + PE(P, EF_BARBC);
    End;
    { personnage illustre (general ou amiral) a 2 cases ou moins }
    Nav := UnitNaval(K);
    For D := 0 To 18 Do
    Begin
      J := RingTile(U^[K].Pos, D);
      If J < 0 Then Continue;
      W := T^[J].UC;
      If (W >= 0) And (U^[W].Own = P) And (U^[W].Typ = U_GREAT) Then
        If ((U^[W].Cargo = GP_GEN) And Not Nav) Or ((U^[W].Cargo = GP_ADM) And Nav) Then
        Begin
          B := B + 15;
          Break;
        End;
    End;
  End;
  If Not Att And (T^[U^[K].Pos].Imp = I_CITADEL) Then B := B + 100;
  Phase3Power := B;
End;

Procedure OnKill(P, Ty, Q : LongInt);
Var V : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  V := UStr[Ty];
  If PE(P, EF_KILL) > 0 Then Pl3[P].CultPool := Pl3[P].CultPool + V * PE(P, EF_KILL) Div 100;
  If PE(P, EF_GOLDKILL) > 0 Then Pl[P].Gold := Pl[P].Gold + V * PE(P, EF_GOLDKILL) Div 100;
  If Pl3[P].Pantheon = 7 Then Pl[P].Faith := Pl[P].Faith + V Div 2;
  { prime pour un barbare abattu }
  If Q = BARB Then
  Begin
    V := 8 + 4 * Pl[P].Era + PE(P, EF_BARBC) Div 10;
    Pl[P].Gold := Pl[P].Gold + V;
    Inc(StatBounty);
    If P = HumanP Then Note(P, 'Prime : +' + IStr(V) + ' or pour un barbare abattu.');
  End;
End;

{ ---- religion ---- }

Function MaxRelig : LongInt;
Begin
  MaxRelig := MinI(NRELMAX, NCivs Div 2 + 1);
End;

Function PantCost : LongInt;
Begin
  PantCost := SpeedCost(15 + 6 * PantN);
End;

Function ProphCost(P : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := SpeedCost(130 + 110 * Pl3[P].ProphN);
  If FounderBel(P, 31) Then V := V * 7 Div 10;
  ProphCost := V;
End;

Function BelTaken(B : LongInt) : Boolean;
Var P, R, K : LongInt;
Begin
  BelTaken := True;
  If BelKind[B] = BL_PANTH Then
  Begin
    For P := 0 To MAXCIV - 1 Do
      If (Pl[P].Alive <> 0) And (Pl3[P].Pantheon = B) Then Exit;
  End
  Else
    For R := 0 To NRELMAX - 1 Do
      If Relg[R].Alive <> 0 Then
        For K := 0 To 3 Do
          If Relg[R].Bel[K] = B Then Exit;
  BelTaken := False;
End;

Function RelNameTaken(N : LongInt) : Boolean;
Var R : LongInt;
Begin
  RelNameTaken := False;
  For R := 0 To NRELMAX - 1 Do
    If (Relg[R].Alive <> 0) And (Relg[R].Name = N) Then RelNameTaken := True;
End;

Procedure AdoptPantheon(P, B : LongInt);
Begin
  Pl[P].Faith := MaxI(0, Pl[P].Faith - PantCost);
  Pl3[P].Pantheon := B; Pl[P].Pantheon := B + 1;
  Inc(PantN);
  Note(-1, PlName(P) + ' adopte un panth'#130'on : ' + BelName[B] + '.');
  RecalcEff(P);
End;

{ fonde une religion (nom N, croyance fondatrice Bf, croyance de fidele Bo)
  dans la ville Cn ; rend l'indice de la religion ou -1 }
Function FoundRelig(P, Cn, N, Bf, Bo : LongInt) : LongInt;
Var R, K : LongInt;
Begin
  FoundRelig := -1;
  If (Pl3[P].FoundRel >= 0) Or (NRelg >= MaxRelig) Then Exit;
  R := -1;
  For K := 0 To NRELMAX - 1 Do
    If (R < 0) And (Relg[K].Alive = 0) Then R := K;
  If R < 0 Then Exit;
  FillChar(Relg[R], SizeOf(TRelig), 0);
  Relg[R].Alive := 1; Relg[R].Founder := P; Relg[R].Name := N; Relg[R].Holy := Cn;
  Relg[R].Bel[0] := Bf; Relg[R].Bel[1] := Bo; Relg[R].Bel[2] := -1; Relg[R].Bel[3] := -1;
  Pl3[P].FoundRel := R; Pl[P].Religion := R + 1;
  Inc(NRelg); Inc(StatRelig);
  For K := 0 To NRELMAX - 1 Do C^[Cn].RelP[K] := 0;
  C^[Cn].RelP[R] := 3000;
  C^[Cn].Rel := R;
  Relg[R].NCit := 1; Relg[R].NFol := C^[Cn].Pop;
  Note(-1, PlName(P) + ' fonde ' + RelName[N] + ' '#133' ' + C^[Cn].Name + '.');
  RecalcEff(P);
  FoundRelig := R;
End;

Procedure EnhanceRelig(P, Bo, Be : LongInt);
Var R : LongInt;
Begin
  R := Pl3[P].FoundRel;
  If (R < 0) Or (Relg[R].Enh <> 0) Then Exit;
  Relg[R].Enh := 1; Relg[R].Bel[2] := Bo; Relg[R].Bel[3] := Be;
  Note(-1, PlName(P) + ' renforce ' + RelName[Relg[R].Name] + ' : ' + BelName[Be] + '.');
  RecalcEff(P);
End;

{ premiere croyance libre du genre Kd (preference de l'IA : decalage Sh) }
Function FreeBelief(Kd, Sh : LongInt) : LongInt;
Var B, K, N : LongInt;
Begin
  FreeBelief := -1;
  N := 0;
  For B := 0 To NBEL - 1 Do
    If BelKind[B] = Kd Then Inc(N);
  If N = 0 Then Exit;
  For K := 0 To NBEL - 1 Do
  Begin
    B := (K + Sh) Mod NBEL;
    If (BelKind[B] = Kd) And Not BelTaken(B) Then
    Begin
      FreeBelief := B;
      Exit;
    End;
  End;
End;

{ ajoute une pression de la religion R dans la ville Cn }
Procedure AddPressure(Cn, R, V : LongInt);
Begin
  If (R < 0) Or (R >= NRELMAX) Then Exit;
  C^[Cn].RelP[R] := MinI(30000, C^[Cn].RelP[R] + V);
End;

{ religion majoritaire de la ville d'apres les pressions }
Procedure CityMajority(Cn : LongInt);
Var R, B, Bv, Tot : LongInt;
Begin
  B := -1; Bv := 0; Tot := 0;
  For R := 0 To NRELMAX - 1 Do
  Begin
    If Relg[R].Alive = 0 Then Begin C^[Cn].RelP[R] := 0; Continue; End;
    Tot := Tot + C^[Cn].RelP[R];
    If C^[Cn].RelP[R] > Bv Then Begin Bv := C^[Cn].RelP[R]; B := R; End;
  End;
  If (B >= 0) And (Bv >= 300) And (Bv * 2 > Tot) Then
  Begin
    If C^[Cn].Rel <> B Then
    Begin
      C^[Cn].Dirty := 1;
      If (C^[Cn].Own = HumanP) And (C^[Cn].Rel < NRELMAX) Then
        NoteAt(HumanP, C^[Cn].Pos, C^[Cn].Name + ' se convertit : ' + RelName[Relg[B].Name] + '.');
      Inc(StatConv);
    End;
    C^[Cn].Rel := B;
  End
  Else If (Bv < 150) Then C^[Cn].Rel := 255;
End;

{ propagation : une fois par manche }
Procedure RelRound;
Var A, B, R, S, D, Q, K : LongInt;
Begin
  If NRelg = 0 Then Exit;
  For A := 0 To NC - 1 Do
  Begin
    If C^[A].Alive = 0 Then Continue;
    R := CityRel(A);
    If R < 0 Then Continue;
    S := 6 + C^[A].Pop Div 3;
    If Relg[R].Holy = A Then S := S + 12;
    Q := Relg[R].Founder;
    S := S * (100 + PE(Q, EF_RELSP)) Div 100;
    For B := 0 To NC - 1 Do
    Begin
      If (B = A) Or (C^[B].Alive = 0) Then Continue;
      D := HexDist(C^[A].Pos, C^[B].Pos);
      If D > 10 Then Continue;
      K := S;
      If (C^[B].Own <> Q) And FounderBel(C^[B].Own, 29) And (Relg[R].Founder <> C^[B].Own) Then K := K Div 2;
      AddPressure(B, R, K);
    End;
  End;
  { routes commerciales : la religion voyage avec les marchands }
  For A := 0 To NTrd - 1 Do
    If Trd[A].Alive <> 0 Then
    Begin
      R := CityRel(Trd[A].FromC);
      If R >= 0 Then AddPressure(Trd[A].ToC, R, 8);
      R := CityRel(Trd[A].ToC);
      If R >= 0 Then AddPressure(Trd[A].FromC, R, 8);
    End;
  { usure et majorites }
  For R := 0 To NRELMAX - 1 Do
  Begin
    Relg[R].NCit := 0; Relg[R].NFol := 0; Relg[R].Spare := 0;
  End;
  For A := 0 To NC - 1 Do
  Begin
    If C^[A].Alive = 0 Then Continue;
    For R := 0 To NRELMAX - 1 Do
      If C^[A].RelP[R] > 0 Then C^[A].RelP[R] := C^[A].RelP[R] * 99 Div 100;
    CityMajority(A);
    R := CityRel(A);
    If R >= 0 Then
    Begin
      Inc(Relg[R].NCit); Relg[R].NFol := Relg[R].NFol + C^[A].Pop;
      If C^[A].Own <> Relg[R].Founder Then Inc(Relg[R].Spare);
    End;
  End;
End;

{ missionnaire, prophete : propagation dans la ville Cn }
Procedure SpreadAt(K, Cn : LongInt);
Var R, V, J, P : LongInt;
Begin
  P := U^[K].Own;
  R := U^[K].Cargo;
  If (R < 0) Or (R >= NRELMAX) Or (Relg[R].Alive = 0) Then Exit;
  If U^[K].Typ = U_GREAT Then
  Begin
    V := 2500;
    For J := 0 To NRELMAX - 1 Do
      If J <> R Then C^[Cn].RelP[J] := C^[Cn].RelP[J] Div 2;
  End
  Else
  Begin
    V := 900;
    If FounderBel(Relg[R].Founder, 28) Then V := V * 3 Div 2;
  End;
  AddPressure(Cn, R, V);
  CityMajority(Cn);
  NoteAt(P, C^[Cn].Pos, RelName[Relg[R].Name] + ' se r'#130'pand '#133' ' + C^[Cn].Name + '.');
  If U^[K].Typ = U_MISSION Then
  Begin
    If U^[K].Lvl > 1 Then
    Begin
      Dec(U^[K].Lvl); U^[K].Mv := 0;
    End
    Else KillUnit(K);
  End
  Else KillUnit(K);
End;

{ inquisiteur : chasse les autres religions de la ville }
Procedure PurgeAt(K, Cn : LongInt);
Var R, J : LongInt;
Begin
  R := U^[K].Cargo;
  For J := 0 To NRELMAX - 1 Do
    If J <> R Then C^[Cn].RelP[J] := 0;
  If (R >= 0) And (R < NRELMAX) Then AddPressure(Cn, R, 400);
  CityMajority(Cn);
  KillUnit(K);
End;

{ religion que propage le joueur P }
Function PlayerRel(P : LongInt) : LongInt;
Var Cn : LongInt;
Begin
  PlayerRel := -1;
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  If Pl3[P].FoundRel >= 0 Then Begin PlayerRel := Pl3[P].FoundRel; Exit; End;
  Cn := Pl[P].Capital;
  If (Cn >= 0) And (C^[Cn].Alive <> 0) Then PlayerRel := CityRel(Cn);
End;

Function FaithUnitCost(P, Ty : LongInt) : LongInt;
Begin
  Case Ty Of
    U_MISSION : FaithUnitCost := SpeedCost(140 + 10 * Pl[P].Era);
    U_INQUIS : FaithUnitCost := SpeedCost(120 + 10 * Pl[P].Era);
  Else
    FaithUnitCost := ProphCost(P) + SpeedCost(100);
  End;
End;

{ achat avec la foi dans la ville Cn ; rend l'unite ou -1 }
Function FaithBuy(Cn, Ty : LongInt) : LongInt;
Var P, K, R, Cst : LongInt;
Begin
  FaithBuy := -1;
  P := C^[Cn].Own;
  R := PlayerRel(P);
  If (R < 0) Or (CityRel(Cn) <> R) Then Exit;
  Cst := FaithUnitCost(P, Ty);
  If Pl[P].Faith < Cst Then Exit;
  K := CityMakeUnit(Cn, Ty);
  If K < 0 Then Exit;
  Pl[P].Faith := Pl[P].Faith - Cst;
  U^[K].Cargo := R;
  If Ty = U_MISSION Then
  Begin
    U^[K].Lvl := 2;
    If FounderBel(Relg[R].Founder, 28) Then U^[K].Lvl := 3;
  End;
  If Ty = U_GREAT Then
  Begin
    U^[K].Cargo := GP_PROPH;
    Inc(Pl3[P].ProphN);
  End;
  FaithBuy := K;
End;

{ ---- personnages illustres ---- }

Function GPCost(P, Ty : LongInt) : LongInt;
Var N : LongInt;
Begin
  Case Ty Of
    GP_SCI, GP_ENG, GP_MERC : N := Pl3[P].GPBorn[0] + Pl3[P].GPBorn[1] + Pl3[P].GPBorn[2];
    GP_ART, GP_WRIT, GP_MUS : N := Pl3[P].GPBorn[3] + Pl3[P].GPBorn[4] + Pl3[P].GPBorn[5];
  Else
    N := Pl3[P].GPBorn[Ty];
  End;
  If (Ty = GP_GEN) Or (Ty = GP_ADM) Then GPCost := 120 + 120 * N
  Else GPCost := SpeedCost(100 + 100 * N + 25 * N * N);
End;

{ nom du personnage illustre de l'unite K }
Function GPNameOf(K : LongInt) : String;
Var Ty : LongInt;
Begin
  Ty := U^[K].Cargo;
  If (Ty < 0) Or (Ty >= NGP) Then Ty := 0;
  GPNameOf := GPWho[Ty * 8 + (U^[K].Lvl And 7)];
End;

{ nom affiche d'une unite (les personnages illustres ont un nom propre) }
Function UnitTitle(K : LongInt) : String;
Begin
  If U^[K].Typ = U_GREAT Then UnitTitle := GPNameOf(K) + ' (' + GPShort[MaxI(0, MinI(NGP - 1, U^[K].Cargo))] + ')'
  Else UnitTitle := UName[U^[K].Typ];
End;

Var GpLastK : LongInt;

Procedure SpawnGreat(P, Ty, Cn : LongInt);
Var J, K, N : LongInt;
Begin
  If (Cn < 0) Or (C^[Cn].Alive = 0) Then Exit;
  J := SpawnTile(C^[Cn].Pos, U_GREAT);
  If J < 0 Then J := C^[Cn].Pos;
  K := NewUnit(U_GREAT, P, J);
  If K < 0 Then Exit;
  U^[K].Cargo := Ty;
  N := Pl3[P].GPBorn[Ty];
  U^[K].Lvl := (N + P * 3) And 7;
  Inc(Pl3[P].GPBorn[Ty]);
  If Ty = GP_PROPH Then Inc(Pl3[P].ProphN);
  Inc(StatGP);
  GpLastK := K;
  NoteAt(P, J, 'Un personnage illustre est n'#130' : ' + GPNameOf(K) + ', ' + GPName[Ty] + '.');
  If P = HumanP Then Ev3Add(EV_GP, K);
End;

{ points de personnages d'une ville, par type }
Var GpV : Array[0..NGP - 1] Of LongInt;

Procedure CityGPPts(Cn : LongInt);
Var K, B, Best : LongInt;
Begin
  For K := 0 To NGP - 1 Do GpV[K] := 0;
  GpV[GP_SCI] := C^[Cn].B[B_LIBRARY] + 2 * C^[Cn].B[B_UNIVERSITY] + 3 * C^[Cn].B[B_LAB] + C^[Cn].B[B_SCHOOL] + 3 * C^[Cn].B[48];
  GpV[GP_ENG] := 2 * C^[Cn].B[B_WORKSHOP] + 2 * C^[Cn].B[B_FACTORY];
  GpV[GP_MERC] := C^[Cn].B[B_MARKET] + 2 * C^[Cn].B[B_BANK] + 2 * C^[Cn].B[B_STOCK];
  GpV[GP_ART] := C^[Cn].B[B_TEMPLE] + 3 * C^[Cn].B[B_MUSEUM];
  GpV[GP_WRIT] := C^[Cn].B[B_MONUMENT] + C^[Cn].B[B_UNIVERSITY] + 3 * C^[Cn].B[49];
  GpV[GP_MUS] := 2 * C^[Cn].B[B_OPERA] + 2 * C^[Cn].B[B_RADIO] + C^[Cn].B[B_STADIUM];
  For B := B_FIRSTWONDER To B_LASTWONDER Do
    If C^[Cn].B[B] <> 0 Then GpV[B Mod 6] := GpV[B Mod 6] + 2;
  If C^[Cn].Spec > 0 Then
  Begin
    Best := GP_SCI;
    For K := 0 To 5 Do
      If GpV[K] > GpV[Best] Then Best := K;
    GpV[Best] := GpV[Best] + C^[Cn].Spec * 3;
  End;
End;

Procedure GPTurn(P : LongInt);
Var Cn, Ty, Pct, BestC, Bv : LongInt;
  S : Array[0..NGP - 1] Of LongInt;
  BC : Array[0..NGP - 1] Of LongInt;
Begin
  For Ty := 0 To NGP - 1 Do Begin S[Ty] := 0; BC[Ty] := -1; End;
  Bv := -1; BestC := -1;
  For Cn := 0 To NC - 1 Do
    If (C^[Cn].Alive <> 0) And (C^[Cn].Own = P) Then
    Begin
      CityGPPts(Cn);
      For Ty := 0 To 5 Do
        If GpV[Ty] > 0 Then
        Begin
          S[Ty] := S[Ty] + GpV[Ty];
          BC[Ty] := Cn;
        End;
    End;
  Pct := 100 + PE(P, EF_GP);
  If IsMajor(P) And (Pl[P].GATurns > 0) Then Pct := Pct + 15;
  For Ty := 0 To 5 Do
    Pl[P].GPPts[Ty] := Pl[P].GPPts[Ty] + S[Ty] * Pct Div 100;
  Pl[P].GPPts[GP_GEN] := Pl3[P].GPGen;
  Pl[P].GPPts[GP_ADM] := Pl3[P].GPAdm;
  For Ty := 0 To GP_ADM Do
    If Pl[P].GPPts[Ty] >= GPCost(P, Ty) Then
    Begin
      Cn := BC[Ty];
      If Cn < 0 Then Cn := Pl[P].Capital;
      If Ty = GP_GEN Then Begin Pl3[P].GPGen := Pl3[P].GPGen - GPCost(P, Ty); Pl[P].GPPts[Ty] := Pl3[P].GPGen; End
      Else If Ty = GP_ADM Then Begin Pl3[P].GPAdm := Pl3[P].GPAdm - GPCost(P, Ty); Pl[P].GPPts[Ty] := Pl3[P].GPAdm; End
      Else Pl[P].GPPts[Ty] := Pl[P].GPPts[Ty] - GPCost(P, Ty);
      SpawnGreat(P, Ty, Cn);
      Break;
    End;
End;

{ ---- archeologie ---- }

Var DigCnt : LongInt;

Function DigLeft : LongInt;
Begin
  DigLeft := DigCnt;
End;

Procedure PlaceDigs;
Var N, Tries, I : LongInt;
Begin
  DigDone := 1;
  N := 3 * NCivs + 6; Tries := 0;
  While (N > 0) And (Tries < 4000) Do
  Begin
    Inc(Tries);
    I := Rnd(MapN);
    If Not IsLand(I) Or Impassable(I) Then Continue;
    If (T^[I].Flags And (TF_CITY Or TF_DIG)) <> 0 Then Continue;
    If (T^[I].Imp <> I_NONE) Or (T^[I].Feat >= F_NW) Then Continue;
    T^[I].Flags := T^[I].Flags Or TF_DIG;
    Inc(DigCnt);
    Dec(N);
  End;
  Note(-1, 'L''arch'#130'ologie r'#130'v'#138'le des sites antiques sur la carte.');
End;

{ fouille par l'archeologue K : objet dans un musee, ou monument historique }
Procedure DigAt(K : LongInt);
Var I, P, O : LongInt;
Begin
  I := U^[K].Pos; P := U^[K].Own;
  If (T^[I].Flags And TF_DIG) = 0 Then Exit;
  T^[I].Flags := T^[I].Flags And Not TF_DIG;
  If DigCnt > 0 Then Dec(DigCnt);
  O := T^[I].Owner - 1;
  If PlaceGW(P, 0) Then NoteAt(P, I, 'Fouilles : un objet antique rejoint vos collections.')
  Else If (O = P) And ((T^[I].Flags And TF_CITY) = 0) Then
  Begin
    T^[I].Imp := I_LANDMARK; T^[I].Pill := 0;
    Inc(LmOwn[P]);
    NoteAt(P, I, 'Fouilles : un monument historique est restaur'#130'.');
  End
  Else
  Begin
    Pl3[P].CultPool := Pl3[P].CultPool + 200;
    Pl[P].Cult := Pl[P].Cult + 200;
    NoteAt(P, I, 'Fouilles : les d'#130'couvertes enrichissent votre culture.');
  End;
  KillUnit(K);
End;

{ ---- routes commerciales ---- }

Function TradeSlots(P : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If HasTech(P, TK_ELEV) Then Inc(N);
  If HasTech(P, TK_MONN) Then Inc(N);
  If HasTech(P, TK_COMP) Then Inc(N);
  If HasTech(P, TK_BANQ) Then Inc(N);
  If HasTech(P, TK_CHFE) Then Inc(N);
  If HasTech(P, TK_CMBU) Then Inc(N);
  If HasTech(P, TK_PENI) Then Inc(N);
  TradeSlots := N + PE(P, EF_ROUTES);
End;

Function TradeUsed(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NTrd - 1 Do
    If (Trd[K].Alive <> 0) And (Trd[K].Own = P) Then Inc(N);
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And ((U^[K].Typ = U_CARAVAN) Or (U^[K].Typ = U_CARGO)) Then Inc(N);
  TradeUsed := N;
End;

Function TradeFree(P : LongInt) : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then TradeFree := 0
  Else TradeFree := TradeSlots(P) - TradeUsed(P);
End;

Procedure TrAlloc;
Begin
  If TrGen <> Nil Then Exit;
  TrGen := MemGet(MAXN * 4); TrFrom := MemGet(MAXN * 4); TrQ := MemGet(MAXN * 4); TrDst := MemGet(MAXN * 4);
  FillChar(TrGen^, MAXN * 4, 0);
  TrGenCur := 0;
End;

{ parcours en largeur depuis la case A (Sea : par la mer), portee Rg }
Procedure TrBfs(A : LongInt; Sea : Boolean; Rg : LongInt);
Var H, Tl, I, D, N : LongInt; Ok : Boolean;
Begin
  TrAlloc;
  Inc(TrGenCur);
  If TrGenCur > 2000000000 Then Begin FillChar(TrGen^, MAXN * 4, 0); TrGenCur := 1; End;
  H := 0; Tl := 0;
  TrQ^[Tl] := A; Inc(Tl);
  TrGen^[A] := TrGenCur; TrFrom^[A] := -1; TrDst^[A] := 0;
  While H < Tl Do
  Begin
    I := TrQ^[H]; Inc(H);
    If TrDst^[I] >= Rg Then Continue;
    { on ne traverse pas une ville (on peut y arriver) }
    If (I <> A) And ((T^[I].Flags And TF_CITY) <> 0) Then Continue;
    For D := 0 To 5 Do
    Begin
      N := Nb(I, D);
      If N < 0 Then Continue;
      If TrGen^[N] = TrGenCur Then Continue;
      If (T^[N].Flags And TF_CITY) <> 0 Then Ok := True
      Else If Sea Then Ok := IsWater(N)
      Else Ok := IsLand(N) And Not Impassable(N);
      If Not Ok Then Continue;
      TrGen^[N] := TrGenCur; TrFrom^[N] := I; TrDst^[N] := TrDst^[I] + 1;
      TrQ^[Tl] := N; Inc(Tl);
    End;
  End;
End;

Function TrReached(I : LongInt) : Boolean;
Begin
  TrReached := (TrGen <> Nil) And (TrGen^[I] = TrGenCur);
End;

{ chemin (apres TrBfs) jusqu'a la case B, dans TdPath }
Procedure TrPathTo(B : LongInt);
Var N, I, K, Tt : LongInt;
Begin
  N := 0; I := B;
  While (I >= 0) And (N < TRPATH) Do
  Begin
    TdPath[N] := I; Inc(N);
    I := TrFrom^[I];
  End;
  For K := 0 To N Div 2 - 1 Do
  Begin
    Tt := TdPath[K]; TdPath[K] := TdPath[N - 1 - K]; TdPath[N - 1 - K] := Tt;
  End;
  TdPLen := N;
End;

Function TradeBlocked(P, Q : LongInt) : Boolean;
Begin
  TradeBlocked := AtWar(P, Q) Or (Q = BARB);
  If CgHas(CG_EMBARGO) And ((P = CgEmb) Or (Q = CgEmb)) And (P <> Q) Then TradeBlocked := True;
End;

{ rendement d'une route de la ville A vers la ville B }
Procedure TradeYield(A, B : LongInt; Sea : Boolean; Var G1, G2, Sci, Res : LongInt);
Var P, Q, Cv : LongInt;
Begin
  P := C^[A].Own; Q := C^[B].Own;
  G1 := 0; G2 := 0; Sci := 0; Res := 0;
  If P = Q Then
  Begin
    Res := 3 + C^[A].Pop Div 4;
    If Sea Then Res := Res + 1;
    Exit;
  End;
  G1 := 2 + C^[B].Pop Div 3 + PE(P, EF_TRADE);
  If Sea Then G1 := G1 + 2;
  If CgHas(CG_CURRENCY) Then G1 := G1 + 2;
  Cv := -1;
  If IsMajor(P) Then Cv := Pl[P].Civ;
  If Cv = 12 Then G1 := G1 + 2;
  If C^[B].B[B_MARKET] <> 0 Then Inc(G1);
  If C^[A].B[B_HARBOR] <> 0 Then Inc(G1);
  If Q < MAXCIV Then
  Begin
    G2 := 1 + C^[A].Pop Div 4;
    Sci := MaxI(0, (CountTechs(Q) - CountTechs(P)) Div 3);
  End
  Else G1 := G1 + 1;
End;

{ destinations possibles pour la route de l'unite K (dans la ville Cn) }
Procedure TradeDests(K, Cn : LongInt);
Var Sea : Boolean; B, Rg, P, G1, G2, Sci, Res, J, D, Mx, T2 : LongInt;
Begin
  TdN := 0;
  P := U^[K].Own;
  Sea := U^[K].Typ = U_CARGO;
  If Sea Then Rg := 20 Else Rg := 10;
  If HasTech(P, TK_CMBU) Then Rg := Rg + 5;
  TrBfs(C^[Cn].Pos, Sea, Rg);
  For B := 0 To NC - 1 Do
  Begin
    If (B = Cn) Or (C^[B].Alive = 0) Then Continue;
    If TdN >= 24 Then Break;
    If HexDist(C^[Cn].Pos, C^[B].Pos) > Rg Then Continue;
    If Not TrReached(C^[B].Pos) Then Continue;
    If TradeBlocked(P, C^[B].Own) Then Continue;
    If (C^[B].Own <> P) And (C^[B].Own < MAXCIV) And (Rel^[P, C^[B].Own].Met = 0) Then Continue;
    { deja une route entre ces deux villes }
    D := 0;
    For J := 0 To NTrd - 1 Do
      If (Trd[J].Alive <> 0) And (Trd[J].FromC = Cn) And (Trd[J].ToC = B) Then D := 1;
    If D <> 0 Then Continue;
    TradeYield(Cn, B, Sea, G1, G2, Sci, Res);
    TdC[TdN] := B; TdG[TdN] := G1; TdS[TdN] := Sci; TdR[TdN] := Res; TdL[TdN] := TrDst^[C^[B].Pos];
    Inc(TdN);
  End;
  { tri : meilleur rendement d'abord }
  For B := 0 To TdN - 2 Do
  Begin
    Mx := B;
    For J := B + 1 To TdN - 1 Do
      If TdG[J] * 2 + TdS[J] * 3 + TdR[J] * 2 > TdG[Mx] * 2 + TdS[Mx] * 3 + TdR[Mx] * 2 Then Mx := J;
    If Mx <> B Then
    Begin
      T2 := TdC[B]; TdC[B] := TdC[Mx]; TdC[Mx] := T2;
      T2 := TdG[B]; TdG[B] := TdG[Mx]; TdG[Mx] := T2;
      T2 := TdS[B]; TdS[B] := TdS[Mx]; TdS[Mx] := T2;
      T2 := TdR[B]; TdR[B] := TdR[Mx]; TdR[Mx] := T2;
      T2 := TdL[B]; TdL[B] := TdL[Mx]; TdL[Mx] := T2;
    End;
  End;
End;

{ etablit la route de l'unite K (dans la ville Cn) vers la ville B ;
  Kd : TR_GOLD, TR_FOOD ou TR_PROD (routes interieures) }
Function OpenRoute(K, Cn, B, Kd : LongInt) : Boolean;
Var R, J, G1, G2, Sci, Res : LongInt; Sea : Boolean;
Begin
  OpenRoute := False;
  R := -1;
  For J := 0 To MAXTR - 1 Do
    If (R < 0) And (Trd[J].Alive = 0) Then R := J;
  If R < 0 Then Exit;
  Sea := U^[K].Typ = U_CARGO;
  TrBfs(C^[Cn].Pos, Sea, 25);
  If Not TrReached(C^[B].Pos) Then Exit;
  TrPathTo(C^[B].Pos);
  TradeYield(Cn, B, Sea, G1, G2, Sci, Res);
  FillChar(Trd[R], SizeOf(TTrade), 0);
  Trd[R].Alive := 1; Trd[R].Own := U^[K].Own; Trd[R].FromC := Cn; Trd[R].ToC := B;
  If Sea Then Trd[R].Sea := 1;
  Trd[R].Kind := Kd;
  Trd[R].Left := SpeedCost(30);
  Trd[R].G1 := G1; Trd[R].G2 := G2; Trd[R].Sci := Sci; Trd[R].Res := Res;
  Trd[R].Len := TdPLen;
  For J := 0 To TdPLen - 1 Do Trd[R].Path[J] := TdPath[J];
  If R >= NTrd Then NTrd := R + 1;
  Inc(StatRoutes);
  NoteAt(U^[K].Own, C^[Cn].Pos, 'Route commerciale : ' + C^[Cn].Name + ' -> ' + C^[B].Name + '.');
  KillUnit(K);
  OpenRoute := True;
End;

{ revenus, expiration et pillage des routes du joueur P }
Procedure TradeTurn(P : LongInt);
Var R, J, I, M, Q, B, G, Tk : LongInt;
Begin
  For R := 0 To NTrd - 1 Do
  Begin
    If (Trd[R].Alive = 0) Or (Trd[R].Own <> P) Then Continue;
    If (C^[Trd[R].FromC].Alive = 0) Or (C^[Trd[R].ToC].Alive = 0) Or (C^[Trd[R].FromC].Own <> P) Then
    Begin
      Trd[R].Alive := 0;
      Continue;
    End;
    B := Trd[R].ToC; Q := C^[B].Own;
    { pillage : une unite ennemie sur le chemin }
    For J := 0 To Trd[R].Len - 1 Do
    Begin
      I := Trd[R].Path[J];
      M := T^[I].UM;
      If (M >= 0) And (U^[M].Own <> P) And ((U^[M].Own = BARB) Or AtWar(P, U^[M].Own)) Then
      Begin
        Trd[R].Alive := 0;
        Inc(StatPill);
        G := 40 + 10 * Pl[P].Era;
        If U^[M].Own < BARB Then Inc(Pl[U^[M].Own].Gold, G);
        NoteAt(P, I, 'Votre route commerciale ' + C^[Trd[R].FromC].Name + ' -> ' + C^[B].Name + ' a '#130't'#130' pill'#130'e !');
        If U^[M].Own < MAXCIV Then NoteAt(U^[M].Own, I, 'Vous pillez une route commerciale : ' + IStr(G) + ' or.');
        Break;
      End;
    End;
    If Trd[R].Alive = 0 Then Continue;
    If TradeBlocked(P, Q) And (Q <> P) Then
    Begin
      Trd[R].Alive := 0;
      Continue;
    End;
    If Q = P Then
    Begin
      If Trd[R].Kind = TR_PROD Then C^[B].Prod := C^[B].Prod + Trd[R].Res
      Else C^[B].Food := C^[B].Food + Trd[R].Res;
    End
    Else
    Begin
      Pl[P].Gold := Pl[P].Gold + Trd[R].G1;
      If Q < MAXCIV Then Pl[Q].Gold := Pl[Q].Gold + Trd[R].G2;
      Tk := Pl[P].CurTech;
      If (Trd[R].Sci > 0) And (Tk >= 0) Then TechProg^[P * NTECH + Tk] := TechProg^[P * NTECH + Tk] + Trd[R].Sci;
    End;
    Dec(Trd[R].Left);
    If Trd[R].Left <= 0 Then
    Begin
      Trd[R].Alive := 0;
      If P = HumanP Then NoteAt(P, C^[Trd[R].FromC].Pos, 'La route ' + C^[Trd[R].FromC].Name + ' -> ' + C^[B].Name + ' est arriv'#130'e '#133' son terme.');
    End;
  End;
  While (NTrd > 0) And (Trd[NTrd - 1].Alive = 0) Do Dec(NTrd);
End;

Function RouteBetween(P, Q : LongInt) : Boolean;
Var R : LongInt;
Begin
  RouteBetween := False;
  For R := 0 To NTrd - 1 Do
    If (Trd[R].Alive <> 0) Then
      If ((Trd[R].Own = P) And (C^[Trd[R].ToC].Own = Q)) Or ((Trd[R].Own = Q) And (C^[Trd[R].ToC].Own = P)) Then
      Begin
        RouteBetween := True;
        Exit;
      End;
End;

{ ---- tourisme et influence culturelle ---- }

Function TourismOf(P : LongInt) : LongInt;
Var V, Pct, W : LongInt;
Begin
  W := CountWorldWonders(P);
  V := 3 * GwTotal(P) + W * (1 + PE(P, EF_TOURW)) + 2 * NwOwn[P] + 3 * LmOwn[P];
  If CgHas(CG_HERIT) Then V := V + W;
  If Pl[P].Era >= 5 Then V := V + Pl[P].CultRate * 3 Div 4
  Else If Pl[P].Era >= 3 Then V := V + Pl[P].CultRate Div 2;
  Pct := 100 + PE(P, EF_TOUR);
  If HasTech(P, TK_RADI) Then Pct := Pct + 25;
  If HasTech(P, TK_ORDI) Then Pct := Pct + 50;
  If P = CgHost Then
  Begin
    If CgHas(CG_ARTS) Then Pct := Pct + 10;
    If CgHas(CG_GAMES) Then Pct := Pct + 15;
  End;
  If IsMajor(P) And (Pl[P].GATurns > 0) Then Pct := Pct + 25;
  TourismOf := V * Pct Div 100;
End;

{ influence de P sur Q, en pour cent }
Function InflPct(P, Q : LongInt) : LongInt;
Var A, B : LongInt;
Begin
  A := Pl3[P].TourAcc[Q];
  B := MaxI(1, Pl[Q].Cult);
  If A > 20000000 Then InflPct := A Div (B Div 100 + 1)
  Else InflPct := A * 100 Div B;
End;

Function InflName(V : LongInt) : String;
Begin
  If V < 10 Then InflName := 'Inconnue'
  Else If V < 30 Then InflName := 'Exotique'
  Else If V < 60 Then InflName := 'Famili'#138're'
  Else If V < 100 Then InflName := 'Populaire'
  Else If V < 200 Then InflName := 'Influente'
  Else InflName := 'Dominante';
End;

{ influent sur toutes les autres civilisations vivantes ? }
Function CultDominant(P : LongInt) : Boolean;
Var Q, N : LongInt;
Begin
  CultDominant := False;
  N := 0;
  For Q := 0 To MAXCIV - 1 Do
    If (Q <> P) And (Pl[Q].Alive <> 0) Then
    Begin
      If InflPct(P, Q) < 100 Then Exit;
      Inc(N);
    End;
  CultDominant := N >= 1;
End;

Function InflCount(P : LongInt) : LongInt;
Var Q, N : LongInt;
Begin
  N := 0;
  For Q := 0 To MAXCIV - 1 Do
    If (Q <> P) And (Pl[Q].Alive <> 0) And (InflPct(P, Q) >= 100) Then Inc(N);
  InflCount := N;
End;

Procedure TourTurn(P : LongInt);
Var Q, V, M : LongInt;
Begin
  V := TourismOf(P);
  Pl3[P].Tour := V;
  If V <= 0 Then Exit;
  For Q := 0 To MAXCIV - 1 Do
  Begin
    If (Q = P) Or (Pl[Q].Alive = 0) Then Continue;
    M := 100;
    { sans contact, le tourisme ne voyage qu'avec la radio }
    If Rel^[P, Q].Met = 0 Then
    Begin
      If Not HasTech(P, TK_RADI) Then Continue;
      M := 50;
    End;
    If (Rel^[P, Q].OpenT > 0) Or (Rel^[Q, P].OpenT > 0) Then M := M + 25;
    If RouteBetween(P, Q) Then M := M + 25;
    If (PlayerRel(P) >= 0) And (PlayerRel(P) = PlayerRel(Q)) Then M := M + 25;
    If (Pl3[P].Ideo >= 0) And (Pl3[Q].Ideo >= 0) And (Pl3[P].Ideo <> Pl3[Q].Ideo) Then M := M - 20;
    If Pl3[P].TourAcc[Q] < 1900000000 Then Pl3[P].TourAcc[Q] := Pl3[P].TourAcc[Q] + V * M Div 100;
  End;
End;

{ pression ideologique (une fois par manche) }
Procedure IdeoRound;
Var P, Q, N : LongInt;
Begin
  For P := 0 To MAXCIV - 1 Do
  Begin
    IdeoUnh[P] := 0;
    If (Pl[P].Alive = 0) Or (Pl3[P].Ideo < 0) Then Continue;
    N := 0;
    For Q := 0 To MAXCIV - 1 Do
      If (Q <> P) And (Pl[Q].Alive <> 0) And (Pl3[Q].Ideo >= 0) And (Pl3[Q].Ideo <> Pl3[P].Ideo) Then
        If InflPct(Q, P) >= 60 Then N := N + 3;
    IdeoUnh[P] := MinI(12, N);
  End;
End;

{ merveilles naturelles et monuments du territoire (une fois par manche) }
Procedure LandRound;
Var I, O : LongInt;
Begin
  FillChar(NwOwn, SizeOf(NwOwn), 0);
  FillChar(LmOwn, SizeOf(LmOwn), 0);
  DigCnt := 0;
  For I := 0 To MapN - 1 Do
  Begin
    If (T^[I].Flags And TF_DIG) <> 0 Then Inc(DigCnt);
    O := T^[I].Owner - 1;
    If (O < 0) Or (O >= MAXCIV) Then Continue;
    If T^[I].Feat >= F_NW Then Inc(NwOwn[O]);
    If (T^[I].Imp = I_LANDMARK) And ((T^[I].Pill And 1) = 0) Then Inc(LmOwn[O]);
  End;
End;

{ ---- tour d'un joueur (appele par EconomyTurn) ---- }

Procedure Phase3Economy(P : LongInt);
Var Cst : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  Pl3[P].CultPool := Pl3[P].CultPool + Pl[P].CultRate;
  GPTurn(P);
  TradeTurn(P);
  TourTurn(P);
  If (P <> HumanP) Or (AutoAll <> 0) Then AiPhase3(P)
  Else
  Begin
    { le joueur humain : avis et boites de dialogue }
    Cst := PolicyCostOf(P);
    If Pl3[P].CultPool >= Cst Then
    Begin
      If PolAsked = 0 Then
      Begin
        Note(P, 'Assez de culture pour une nouvelle politique sociale (menu Civilisation).');
        Ev3Add(EV_POLICY, 0);
        PolAsked := 1;
      End;
    End
    Else PolAsked := 0;
    { musique d'epoque : au changement d'ere et tous les 40 tours }
    If (MusicOn <> 0) And (Pl[P].Era <> MusEra) Then
    Begin
      MusEra := Pl[P].Era;
      PlaySnd(MusFor(MusEra));
    End
    Else If (MusicOn <> 0) And (Turn Mod 40 = 0) Then PlaySnd(MusFor(Pl[P].Era));
    If IdeoReady(P) And (IdeoAsked = 0) Then
    Begin
      IdeoAsked := 1;
      Ev3Add(EV_IDEO, 0);
    End;
    { redemande si le cout a monte entre-temps (pantheon d'une autre civilisation) }
    If (Pl3[P].Pantheon < 0) And (Pl[P].Faith < PantCost) Then PanthAsked := 0;
    If (Pl3[P].Pantheon < 0) And (Pl[P].Faith >= PantCost) And (PanthAsked = 0) And (FreeBelief(BL_PANTH, 0) >= 0) Then
    Begin
      PanthAsked := 1;
      Ev3Add(EV_PANTH, 0);
    End;
  End;
  { prophete : il nait de la foi }
  If (Pl3[P].Pantheon >= 0) And (Pl[P].Faith >= ProphCost(P)) And (Pl3[P].ProphN < 2) Then
    If ((Pl3[P].FoundRel < 0) And (NRelg < MaxRelig)) Or ((Pl3[P].FoundRel >= 0) And (Relg[Pl3[P].FoundRel].Enh = 0)) Then
    Begin
      Pl[P].Faith := Pl[P].Faith - ProphCost(P);
      SpawnGreat(P, GP_PROPH, Pl[P].Capital);
    End;
End;

{ ---- manche (appelee par EndRound) ---- }

Procedure CgRound; Forward;

Procedure Phase3Round;
Var P : LongInt;
Begin
  If DigDone = 0 Then
    For P := 0 To MAXCIV - 1 Do
      If (DigDone = 0) And (Pl[P].Alive <> 0) And HasTech(P, TK_ARCE) Then PlaceDigs;
  LandRound;
  RelRound;
  IdeoRound;
  CgRound;
End;

{ etat initial (nouvelle partie) }
Procedure Phase3Init;
Var P, K : LongInt;
Begin
  FillChar(Pl3, SizeOf(Pl3), 0);
  For P := 0 To MAXPL - 1 Do
  Begin
    Pl3[P].Ideo := -1; Pl3[P].Pantheon := -1; Pl3[P].FoundRel := -1; Pl3[P].AiBr := -1;
  End;
  FillChar(Relg, SizeOf(Relg), 0);
  FillChar(Trd, SizeOf(Trd), 0);
  For K := 0 To NRELMAX - 1 Do Relg[K].Holy := -1;
  NTrd := 0; NRelg := 0; PantN := 0; DigDone := 0; DigCnt := 0;
  CgOn := 0; CgHost := -1; CgNext := 0; CgRes := 0; CgEmb := -1; CgLux := 0; CgSess := 0; CgProp := 0;
  CgArg := 0; CgPend := 0; CgFounder := -1;
  StatGP := 0; StatRoutes := 0; StatRelig := 0; StatPol := 0; StatGW := 0; StatPill := 0; StatConv := 0;
  StatBounty := 0; StatRaid := 0; StatBShip := 0;
  Ev3N := 0; PanthAsked := 0; PolAsked := 0; IdeoAsked := 0;
  BtlN := 0; MusEra := -1;
  FillChar(IdeoUnh, SizeOf(IdeoUnh), 0);
  FillChar(NwOwn, SizeOf(NwOwn), 0);
  FillChar(LmOwn, SizeOf(LmOwn), 0);
End;
{ ==================================================================== }
{ Partie 14 : deroulement du tour                                       }
{ ==================================================================== }

Var
  StatTurnMs, StatMaxMs, StatMaxTurn : LongInt;

Procedure CompleteBuild(Cn : LongInt);
Var K, I, P, Cst, Uk : LongInt;
Begin
  P := C^[Cn].Own; K := C^[Cn].BuildK; I := C^[Cn].BuildI;
  Cst := BuildCost(Cn, K, I);
  If (K = BK_UNIT) And (C^[Cn].Prod >= Cst) Then
  Begin
    If Not CanBuildUnit(Cn, I) And Not ((I = U_SETTLER) And (C^[Cn].Pop >= 2)) Then
    Begin
      C^[Cn].BuildK := BK_NONE;
      Exit;
    End;
    Uk := CityMakeUnit(Cn, I);
    If Uk < 0 Then Exit;
    C^[Cn].Prod := C^[Cn].Prod - Cst;
    If I = U_SETTLER Then
    Begin
      Dec(C^[Cn].Pop); C^[Cn].Dirty := 1;
    End;
    NoteAt(P, C^[Cn].Pos, C^[Cn].Name + ' a form'#130' : ' + UName[I] + '.');
    C^[Cn].BuildK := BK_NONE;
  End
  Else If (K = BK_BLD) And (C^[Cn].Prod >= Cst) Then
  Begin
    If Not CanBuildBld(Cn, I) Then
    Begin
      If (BFlags[I] And BF_WORLD) <> 0 Then
      Begin
        Note(P, 'Une autre civilisation a achev'#130' ' + BName[I] + ' : la production est convertie en or.');
        Inc(Pl[P].Gold, C^[Cn].Prod Div 2);
        C^[Cn].Prod := 0;
      End;
      C^[Cn].BuildK := BK_NONE;
      Exit;
    End;
    C^[Cn].B[I] := 1;
    C^[Cn].Prod := C^[Cn].Prod - Cst;
    If (BFlags[I] And BF_WORLD) <> 0 Then
    Begin
      BldOwner[I] := Cn;
      Note(-1, PlName(P) + ' a achev'#130' ' + BName[I] + ' '#133' ' + C^[Cn].Name + '.');
      CsWonderBuilt(P);
      WonderQueue(I, P);
    End
    Else NoteAt(P, C^[Cn].Pos, C^[Cn].Name + ' a construit : ' + BName[I] + '.');
    If BPct[I, BPC_HP] > 0 Then C^[Cn].HP := C^[Cn].HP + BPct[I, BPC_HP];
    If (BRes[I] > 0) Then Inc(ResUsed[P, BRes[I]]);
    C^[Cn].BuildK := BK_NONE;
    If P = HumanP Then PlaySnd(SN_BUILD);
  End;
End;

{ file d'attente : l'element suivant }
Procedure NextInQueue(Cn : LongInt);
Var K : LongInt;
Begin
  While (C^[Cn].BuildK = BK_NONE) And (C^[Cn].QK[0] <> 0) Do
  Begin
    C^[Cn].BuildK := C^[Cn].QK[0]; C^[Cn].BuildI := C^[Cn].QI[0];
    For K := 0 To 2 Do
    Begin
      C^[Cn].QK[K] := C^[Cn].QK[K + 1]; C^[Cn].QI[K] := C^[Cn].QI[K + 1];
    End;
    C^[Cn].QK[3] := 0;
    If (C^[Cn].BuildK = BK_UNIT) And Not CanBuildUnit(Cn, C^[Cn].BuildI) Then C^[Cn].BuildK := BK_NONE;
    If (C^[Cn].BuildK = BK_BLD) And Not CanBuildBld(Cn, C^[Cn].BuildI) Then C^[Cn].BuildK := BK_NONE;
  End;
End;

Procedure CityTurn(Cn : LongInt);
Var P, F, Need, J, Keep, M, D, N : LongInt;
Begin
  P := C^[Cn].Own;
  C^[Cn].Fired := 0;
  If (C^[Cn].Flags And CF_RAZE) <> 0 Then
  Begin
    Dec(C^[Cn].Pop);
    If C^[Cn].Pop <= 0 Then
    Begin
      DestroyCity(Cn);
      Exit;
    End;
    C^[Cn].Dirty := 1;
  End;
  If C^[Cn].Resist > 0 Then
  Begin
    Dec(C^[Cn].Resist);
    If C^[Cn].Resist = 0 Then NoteAt(P, C^[Cn].Pos, C^[Cn].Name + ' ne r'#130'siste plus.');
  End;
  If (C^[Cn].Dirty <> 0) Or (Turn Mod 8 = Cn Mod 8) Then AutoAssign(Cn);
  CityYields(Cn);
  { croissance }
  F := C^[Cn].YF;
  If (F > 0) And (Pl[P].Happy < 0) And (P < MAXCIV) Then
  Begin
    If Pl[P].Happy <= -10 Then F := 0 Else F := F Div 4;
  End;
  If (F > 0) And (P < MAXCIV) Then F := F * (100 + PE(P, EF_PFOOD) + 10 * Ord(Pl3[P].Pantheon = 5)) Div 100;
  C^[Cn].Food := C^[Cn].Food + F;
  Need := FoodNeed(Cn);
  If C^[Cn].Food >= Need Then
  Begin
    Keep := 0;
    If C^[Cn].B[B_AQUEDUCT] <> 0 Then Keep := 40;
    C^[Cn].Food := (C^[Cn].Food - Need) + Need * Keep Div 100;
    If C^[Cn].Food > Need Then C^[Cn].Food := 0;
    Inc(C^[Cn].Pop);
    C^[Cn].Dirty := 1;
    If P = HumanP Then
    Begin
      NoteAt(P, C^[Cn].Pos, C^[Cn].Name + ' grandit : ' + IStr(C^[Cn].Pop) + ' habitants.');
      EvGrowth := 1;
    End;
  End
  Else If C^[Cn].Food < 0 Then
  Begin
    If C^[Cn].Pop > 1 Then
    Begin
      Dec(C^[Cn].Pop);
      C^[Cn].Dirty := 1;
      NoteAt(P, C^[Cn].Pos, 'Famine '#133' ' + C^[Cn].Name + ' !');
    End;
    C^[Cn].Food := 0;
  End;
  { production }
  If C^[Cn].BuildK = BK_NONE Then NextInQueue(Cn);
  If C^[Cn].BuildK = BK_NONE Then ChooseProduction(Cn);
  Case C^[Cn].BuildK Of
    BK_UNIT, BK_BLD :
      Begin
        C^[Cn].Prod := C^[Cn].Prod + C^[Cn].YP * (100 + ProdPct(Cn)) Div 100;
        CompleteBuild(Cn);
        If C^[Cn].BuildK = BK_NONE Then NextInQueue(Cn);
      End;
    BK_WEALTH : Inc(Pl[P].Gold, C^[Cn].YP Div 4);
    BK_SCIENCE : If Pl[P].CurTech >= 0 Then TechProg^[P * NTECH + Pl[P].CurTech] := TechProg^[P * NTECH + Pl[P].CurTech] + C^[Cn].YP Div 4;
  End;
  { culture : frontieres }
  C^[Cn].Cult := C^[Cn].Cult + C^[Cn].YC + 1;
  If C^[Cn].Cult >= BorderNeed(Cn) Then
  Begin
    J := NextBorderTile(Cn);
    If J >= 0 Then
    Begin
      C^[Cn].Cult := C^[Cn].Cult - BorderNeed(Cn);
      Inc(C^[Cn].CultN);
      SetTileOwner(J, Cn);
      C^[Cn].Dirty := 1;
      If T^[J].Res > 0 Then RecalcResources(P);
    End;
  End;
  { reparation : lente quand l'ennemi campe au pied des murs }
  N := 12;
  For D := 1 To 6 Do
  Begin
    J := RingTile(C^[Cn].Pos, D);
    If (J >= 0) And (T^[J].UM >= 0) And AtWar(P, U^[T^[J].UM].Own) Then N := 3;
  End;
  C^[Cn].HP := MinI(CityMaxHP(Cn), C^[Cn].HP + N);
  { la ville tire sur l'ennemi le plus faible a portee }
  If C^[Cn].Fired = 0 Then
  Begin
    M := -1; N := 999;
    For D := 1 To 18 Do
    Begin
      J := RingTile(C^[Cn].Pos, D);
      If (J >= 0) And (T^[J].UM >= 0) And AtWar(P, U^[T^[J].UM].Own) Then
        If U^[T^[J].UM].HP < N Then Begin N := U^[T^[J].UM].HP; M := J; End;
    End;
    If M >= 0 Then If CityBombard(Cn, M) Then ;
  End;
End;

{ guerison et remise des deplacements }
Procedure UnitsTurn(P : LongInt);
Var K, I, H, O, D, N, M : LongInt;
Begin
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (U^[K].Own <> P) Then Continue;
    I := U^[K].Pos;
    { ouvriers : avancement du chantier }
    If (U^[K].Ord = O_BUILD) And (U^[K].OrdT = I) Then
    Begin
      Inc(T^[I].WProg);
    End;
    If (U^[K].HP < 100) And (((U^[K].Flags And (UFL_MOVED Or UFL_ATT)) = 0) Or HasPromo(K, PR_MARCH)) Then
    Begin
      O := T^[I].Owner - 1;
      If (T^[I].Flags And TF_CITY) <> 0 Then H := 25
      Else If O = P Then H := 20
      Else If (O >= 0) And AtWar(P, O) Then H := 5
      Else H := 10;
      If UnitNaval(K) And (O <> P) Then H := 0;
      If HasPromo(K, PR_HEAL) Then H := H + 10;
      For D := 0 To 5 Do
      Begin
        N := Nb(I, D);
        If N < 0 Then Continue;
        M := T^[N].UM;
        If (M >= 0) And (U^[M].Own = P) And HasPromo(M, PR_MEDIC) Then H := H + 5;
      End;
      U^[K].HP := MinI(100, U^[K].HP + H);
    End;
    If (U^[K].Ord = O_FORT) And ((U^[K].Flags And UFL_MOVED) = 0) Then U^[K].Fort := MinI(2, U^[K].Fort + 1);
    If (U^[K].Ord = O_HEAL) And (U^[K].HP >= 100) Then U^[K].Ord := O_NONE;
    U^[K].Flags := U^[K].Flags And Not (UFL_MOVED Or UFL_ATT Or UFL_ATT2 Or UFL_DONE Or UFL_NEW);
    U^[K].Mv := MaxMoves(K);
  End;
End;

Function WorkTurns(I, W : LongInt) : LongInt;
Var N : LongInt;
Begin
  Case W Of
    WI_ROAD : N := 3;
    WI_RAIL : N := 3;
    WI_CHOP : N := 3;
    WI_REPAIR : N := 2;
  Else
    N := ImpTurns[W];
    If (T^[I].Feat = F_FOREST) And (W <> I_LUMBER) And (W <> I_CAMP) Then N := N + 3;
    If (T^[I].Feat = F_JUNGLE) And (W <> I_PLANT) And (W <> I_CAMP) And (W <> I_TPOST) Then N := N + 4;
    If (T^[I].Feat = F_MARSH) Then N := N + 4;
  End;
  WorkTurns := N;
End;

Procedure RecalcSight(P : LongInt); Forward;

{ chantiers acheves }
Procedure WorkersFinish(P : LongInt);
Var K, I, W, O : LongInt;
Begin
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (U^[K].Own <> P) Or (U^[K].Ord <> O_BUILD) Then Continue;
    I := U^[K].Pos;
    If U^[K].OrdT <> I Then Continue;
    W := T^[I].WImp;
    If T^[I].WProg < WorkTurns(I, W) Then Continue;
    T^[I].WProg := 0;
    Case W Of
      WI_ROAD : T^[I].Road := MaxI(T^[I].Road, 1);
      WI_RAIL : T^[I].Road := 2;
      WI_REPAIR : T^[I].Pill := 0;
      WI_CHOP :
        Begin
          T^[I].Feat := F_NONE;
          { la foret abattue donne de la production a la ville voisine }
          If (T^[I].City >= 0) Then C^[T^[I].City].Prod := C^[T^[I].City].Prod + 20;
          RecalcSight(P);
        End;
    Else
      If (T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat = F_MARSH) Then
        If (W <> I_LUMBER) And (W <> I_CAMP) And Not ((W = I_PLANT) And (T^[I].Feat = F_JUNGLE)) And
           Not ((W = I_TPOST) And (T^[I].Feat = F_JUNGLE)) And Not ((W = I_MINE) And (T^[I].Res > 0)) Then
        Begin
          If T^[I].Feat = F_FOREST Then If T^[I].City >= 0 Then C^[T^[I].City].Prod := C^[T^[I].City].Prod + 20;
          T^[I].Feat := F_NONE;
          RecalcSight(P);
        End;
      T^[I].Imp := W;
      T^[I].Pill := T^[I].Pill And Not 1;
      O := T^[I].Owner - 1;
      If O >= 0 Then RecalcResources(O);
    End;
    If T^[I].City >= 0 Then C^[T^[I].City].Dirty := 1;
    U^[K].Ord := O_NONE;
    T^[I].WImp := 0;
  End;
End;

Procedure ResearchTurn(P : LongInt);
Var S, K, Cst, Over : LongInt;
Begin
  S := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then S := S + C^[K].YS;
  If Pl[P].Happy <= -10 Then S := S Div 2;
  If (Pl[P].Gold <= 0) And (Pl[P].GoldRate < 0) Then S := S + Pl[P].GoldRate;
  S := MaxI(0, S);
  Pl[P].Sci := S;
  If Pl[P].CurTech < 0 Then ChooseTech(P);
  K := Pl[P].CurTech;
  If K < 0 Then Exit;
  TechProg^[P * NTECH + K] := TechProg^[P * NTECH + K] + S;
  Cst := TechCost(P, K);
  If TechProg^[P * NTECH + K] >= Cst Then
  Begin
    Over := TechProg^[P * NTECH + K] - Cst;
    GrantTech(P, K);
    Pl[P].CurTech := -1;
    ChooseTech(P);
    If Pl[P].CurTech >= 0 Then TechProg^[P * NTECH + Pl[P].CurTech] := TechProg^[P * NTECH + Pl[P].CurTech] + Over;
  End;
End;

Procedure EconomyTurn(P : LongInt);
Var K, G, Cu, Fa, Up, Th, J : LongInt;
Begin
  CalcConnections(P);
  G := 0; Cu := 0; Fa := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then CityTurn(K);
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
    Begin
      G := G + C^[K].YG; Cu := Cu + C^[K].YC; Fa := Fa + C^[K].YFa;
    End;
  Up := BldUpkeep(P) + UnitUpkeep(P);
  Pl[P].GoldRate := G - Up;
  Pl[P].Gold := Pl[P].Gold + G - Up;
  Pl[P].CultRate := Cu; Pl[P].Cult := Pl[P].Cult + Cu;
  Pl[P].FaithRate := Fa; Pl[P].Faith := Pl[P].Faith + Fa;
  { faillite : une unite est licenciee }
  If Pl[P].Gold < 0 Then
  Begin
    Pl[P].Gold := 0;
    For J := 0 To NU - 1 Do
      If (U^[J].Alive <> 0) And (U^[J].Own = P) And (UClass[U^[J].Typ] <> UC_CIVIL) Then
      Begin
        Note(P, 'Tr'#130'sor vide : votre ' + UName[U^[J].Typ] + ' est licenci'#130'.');
        KillUnit(J);
        Break;
      End;
  End;
  CalcHappiness(P);
  If Pl[P].Happy < 0 Then EvUnhappy := 1;
  { age d'or }
  If Pl[P].GATurns > 0 Then Dec(Pl[P].GATurns)
  Else If Pl[P].Happy > 0 Then
  Begin
    Pl[P].GAProg := Pl[P].GAProg + Pl[P].Happy;
    Th := SpeedCost(500 + 250 * Pl[P].GACount);
    If Pl[P].GAProg >= Th Then
    Begin
      Pl[P].GAProg := 0; Inc(Pl[P].GACount);
      Pl[P].GATurns := 10 * (100 + PE(P, EF_GA)) Div 100;
      Note(P, 'Un '#131'ge d''or commence !');
    End;
  End;
  Phase3Economy(P);
  ResearchTurn(P);
  WorkersFinish(P);
  If Turn Mod 10 = 0 Then CalcScore(P);
End;

{ ==================================================================== }
{ Partie 15 : intelligence artificielle                                 }
{ ==================================================================== }
{ Architecture (cout borne) :
  - au debut du tour d'une civilisation, trois cartes sont calculees une
    seule fois : AiThreat (force ennemie a deux cases ou moins de chaque
    case : un passage sur les unites ennemies x 19 cases), AiDist (distance
    a la plus proche ville amie, parcours en largeur multi-sources) et la
    liste des chantiers (cases a amenager autour des villes) ;
  - les sites de ville sont evalues une fois pour toute la partie (SiteV)
    et gardes dans une liste triee ; un colon choisit dans cette liste ;
  - les armees (Ops) ont un objectif tenu sur plusieurs tours : la ville
    ennemie la plus proche ; les unites se rassemblent, marchent, puis
    assiegent ; le chemin d'une unite est garde (UPath) et n'est recalcule
    que s'il est bloque ;
  - A* avec tas binaire et limite de noeuds (FindPath) ;
  - les evaluations (production, technologie) sont des scores entiers ;
  - budget de temps par civilisation (AiBudget ms) : au-dela, les unites
    restantes se fortifient (compteur AiSkipped).
  Aucune boucle unites x unites. }

Const
  AIN_PATH = 600;                       { noeuds A* par recherche ordinaire }
  AIN_LONG = 2500;                      { colons, armees }
  MAXSITE = 400;
  MAXJOB = 900;

Var
  AiThreat, AiDist, AiOwnStr : PSA;
  CityNear : PBA;                       { 1 : une ville a 3 cases ou moins }
  SiteV : PSA;
  SiteL : Array[0..MAXSITE - 1] Of LongInt;
  SiteN : LongInt;
  JobT, JobV : Array[0..MAXJOB - 1] Of LongInt;
  JobW : Array[0..MAXJOB - 1] Of SmallInt;
  JobN : LongInt;
  AiBudget, AiT0, AiP : LongInt;
  AiOver : Boolean;
  AiWarWith : Array[0..MAXPL - 1] Of SmallInt;   { cible de guerre principale }
  StatAiMs : Array[0..MAXPL - 1] Of LongInt;
  StatSkip : LongInt;

{ ---- diplomatie : opinions, accords, propositions ---- }
{ Chaque grande civilisation se fait une opinion de chacune des autres
  (Opinion) : guerre, denonciations, amitie, alliance defensive, ennemi
  commun, troupes a la frontiere, villes fondees trop pres, reputation de
  belliciste, accords honores, jalousie des merveilles, souvenirs (dons,
  promesses tenues ou rompues). L'opinion donne l'attitude affichee
  (Amical, Cordial, Neutre, Mefiant, Hostile) et l'humeur du portrait.
  Les accords (TDeal) sont des listes d'objets donnes par l'un ou l'autre
  camp : or, or par tour (30 tours), ressource de luxe (30 tours), libre
  passage (30 tours), ambassade, alliance defensive, pacte de recherche,
  paix, ville. L'IA evalue un accord en or : ce qu'elle recoit doit
  couvrir ce qu'elle donne, avec une marge qui depend de son opinion et
  de la menace (puissance militaire comparee). Les propositions de l'IA
  au joueur (paix, amitie, alliance, tribut, echange, plaintes) passent
  par une file de scenes (DipQ) ouvertes au debut du tour du joueur.
  Entre IA, la reponse est calculee directement. }

{ textes de la diplomatie (originaux) }
Const
  SL_WARDECL = 0; SL_WARRECV = 1; SL_PEACEOFF = 2; SL_PEACEYES = 3; SL_PEACENO = 4; SL_FRIEND = 5;
  SL_DEFPACT = 6; SL_DENOUNCE = 7; SL_DENRECV = 8; SL_DEMAND = 9; SL_DEMANDYES = 10; SL_DEMANDNO = 11;
  SL_TRADE = 12; SL_SETTLE = 13; SL_TROOPS = 14; SL_PROMISEOK = 15; SL_PROMISENO = 16; SL_HGREET0 = 17;
  SL_HGREET1 = 18; SL_HGREET2 = 19; SL_HGREET3 = 20; SL_HGREETW = 21; SL_DEALYES = 22; SL_DEALNO = 23;
  SL_DEALNEAR = 24; SL_FRIENDYES = 25; SL_FRIENDNO = 26; SL_REFUSED = 27; SL_BYE = 28; SL_DECLFRIEND = 29;
  SL_MOCKWEAK = 30; CL_GREET = 0; CL_FRIEND = 1; CL_ALLY = 2; CL_THANKS = 3; CL_WAR = 4;
  { premieres rencontres, un texte par dirigeant }
  DipMeetT : Array[0..14] Of String[160] = (
    'Salut, '#130'tranger. Je suis Auguste, premier citoyen de Rome. Toutes les routes m'#138'nent chez nous : veillez '#133' ne pas les barrer.',
    'Inclinez-vous devant Rams'#138's, fils du Soleil ! Mes pierres dureront mille ans, et mon nom bien davantage.',
    'Je suis Alexandre. Le monde est vaste et je n''en ai vu qu''un coin. Montrez-moi le v'#147'tre... avant que je vienne le visiter.',
    'Napol'#130'on, empereur des Fran'#135'ais. Vous tombez bien : j''adore les rencontres, surtout quand je choisis le terrain.',
    'Bismarck. Les beaux discours ne servent '#133' rien ; le fer et la patience, si. Parlons franchement, voulez-vous ?',
    'Je suis '#144'lisabeth, reine par la gr'#131'ce et par l''esprit. Mes navires ont vu vos c'#147'tes ; elles nous ont paru... charmantes.',
    'Catherine de toutes les Russies vous souhaite la bienvenue. Notre hiver est long, et notre m'#130'moire aussi.',
    'Vous '#136'tes devant Wu Zetian, imp'#130'ratrice de l''Empire du Milieu. On m''a sous-estim'#130'e une fois. Une seule.',
    'Oda Nobunaga. Je n''aime ni les flatteries ni les lenteurs. Dites ce que vous voulez, et faites vite.',
    'Bienvenue, ami. Je suis Gandhi. Cette terre a de quoi nourrir tout le monde ; apprenons '#133' la partager.',
    'Gengis Khan ! Les steppes n''ont pas de fronti'#138'res, et mes cavaliers non plus. Vous voil'#133' pr'#130'venu.',
    'George Washington, pour vous servir. Notre jeune nation aime la libert'#130', le commerce honn'#136'te et les bons voisins.',
    'La paix soit sur vous ! Je suis Haroun al-Rachid. A Bagdad, savants et marchands sont toujours les bienvenus.',
    'Nabuchodonosor, roi de Babylone, b'#131'tisseur de la porte bleue. Admirez mes jardins... mais de loin.',
    'Isabelle, reine de Castille et de Le'#162'n. Nous cherchons des terres nouvelles ; j''esp'#138're que les v'#147'tres ne sont pas '#133' prendre.');

  { derniers mots du dirigeant vaincu }
  DipDefeatT : Array[0..14] Of String[120] = (
    'Rome n''est plus... Mais m'#136'me les ruines finissent par raconter des histoires.',
    'Mes statues tomberont dans le sable. Le Soleil, lui, se l'#138'vera encore demain.',
    'J''ai voulu le monde entier, et il ne me reste rien. Quelle '#130'trange le'#135'on.',
    'Une d'#130'faite ? Non ! Un exil temporaire... Enfin, je l''esp'#138're.',
    'Le fer a parl'#130', et ce n'''#130'tait pas le mien. Bien jou'#130'.',
    'Une reine ne pleure pas. Elle range sa couronne... avec dignit'#130'.',
    'M'#136'me l''hiver n''a pas pu vous arr'#136'ter. La Russie s''en souviendra.',
    'Vous m''avez vaincue. '#144'crivez-le bien grand dans vos annales : ce fut difficile.',
    'Le cerisier perd ses fleurs. Le vent emporte tout.',
    'Vous avez gagn'#130' par la force. J''esp'#138're que vous trouverez quand m'#136'me la paix.',
    'Mes cavaliers sont dispers'#130's... Les steppes pleureront longtemps.',
    'La libert'#130' ne meurt pas avec une nation. Souvenez-vous-en.',
    'Les mille et une nuits s''ach'#138'vent. Que la derni'#138're soit cl'#130'mente.',
    'Babylone tombe... Les jardins ne fleuriront plus pour moi.',
    'La Castille s''incline. Mais l''histoire n''a pas dit son dernier mot.');

  { repliques : SL_xxx * 5 + personnalite }
  DipLineT : Array[0..154] Of String[120] = (
    'Assez parl'#130' ! Mes arm'#130'es marchent sur vos villes. Pr'#130'parez vos d'#130'fenses, si vous en avez.',
    'Vous menacez tout ce que j''ai construit. Je n''ai plus le choix : c''est la guerre !',
    'Les affaires sont les affaires : vos terres valent plus que votre amiti'#130'. C''est la guerre !',
    'Mes calculs sont formels : votre chute est la solution la plus '#130'l'#130'gante. Guerre.',
    'J''ai tout fait pour '#130'viter cela, mais vous ne me laissez aucune autre voie. C''est la guerre.',
    'Enfin ! J''attendais ce moment depuis longtemps. Vous allez le regretter am'#138'rement.',
    'Barbares ! Vous ne toucherez pas '#133' mes merveilles. Mon peuple se d'#130'fendra !',
    'Vous d'#130'chirez tous nos contrats ? Cela va vous co'#150'ter tr'#138's, tr'#138's cher.',
    'Quelle d'#130'cision irrationnelle. Les cons'#130'quences seront... instructives.',
    'Vous trahissez la confiance du monde entier. Tous jugeront votre geste.',
    'Cette guerre commence '#133' m''ennuyer. Signons la paix... pour l''instant.',
    'Assez de ruines. Reconstruisons, chacun chez soi. Voulez-vous la paix ?',
    'La guerre ruine le commerce. Faisons la paix, et reparlons affaires.',
    'Prolonger ce conflit n''a plus aucun sens. Je vous propose la paix.',
    'Tendons-nous la main. Nos peuples ont assez souffert.',
    'Soit. Rangez vos '#130'p'#130'es, je range les miennes. Pour cette fois.',
    'Enfin la paix ! Mes ouvriers vont pouvoir retourner aux chantiers.',
    'March'#130' conclu : la paix. Les caravanes peuvent repartir.',
    'Accord logique. La paix est sign'#130'e.',
    'Merci. Que cette paix dure longtemps.',
    'La paix ? Maintenant que je gagne ? Revenez quand vous aurez de quoi payer.',
    'Pas encore. Vous avez trop d'#130'truit pour que je l''oublie si vite.',
    'Une paix gratuite ? Je ne fais jamais d''affaires '#133' perte.',
    'Les conditions ne sont pas r'#130'unies. Refus'#130'.',
    'Je voudrais la paix, mais mon peuple exige davantage.',
    'Vous '#136'tes un adversaire que je respecte. Je pr'#130'f'#138're vous avoir '#133' mes c'#147't'#130's. Amis ?',
    'Construisons ensemble un monde plus beau. Proclamons notre amiti'#130' !',
    'Nos marchands s''entendent si bien... pourquoi pas nos peuples ? Amis ?',
    'Les donn'#130'es montrent que nous gagnons tous deux '#133' coop'#130'rer. Soyons amis.',
    'Je vous tends la main, sinc'#138'rement. Soyons amis devant le monde entier !',
    'Qui vous attaque m''attaque. Signons une alliance d'#130'fensive, et gare aux imprudents !',
    'Prot'#130'geons nos cit'#130's l''une l''autre. Une alliance d'#130'fensive, qu''en dites-vous ?',
    'Une alliance d'#130'fensive est le meilleur des contrats d''assurance. Signons !',
    'Une d'#130'fense commune r'#130'duit nos risques de moiti'#130'. Alliance ?',
    'Unis, personne n''osera nous menacer. Je propose une alliance d'#130'fensive.',
    'Je vous d'#130'nonce devant le monde entier ! Votre heure viendra.',
    'Votre conduite est indigne. Que tous sachent qui vous '#136'tes vraiment !',
    'J''avertis tous mes partenaires : on ne peut pas vous faire confiance.',
    'J''ai observ'#130' vos actes. Mon verdict : vous '#136'tes une menace.',
    'C''est avec tristesse que je vous d'#130'nonce. Vous m''y avez oblig'#130'.',
    'Vous me d'#130'noncez ? Moi ? Je ne l''oublierai pas.',
    'Des paroles bien am'#138'res... Elles vous retomberont dessus.',
    'Mauvaise publicit'#130' pour vous, pas pour moi.',
    'Accusation sans fondement. Not'#130'e tout de m'#136'me.',
    'Je regrette que vous en arriviez l'#133'.',
    'Mes arm'#130'es sont plus nombreuses que vos pi'#138'ces d''or. Donnez-moi % pi'#138'ces et je vous laisse tranquille.',
    'Mes chantiers manquent d''or. % pi'#138'ces, et nous resterons bons voisins.',
    'Petite taxe de bon voisinage : % pi'#138'ces d''or. C''est une affaire, croyez-moi.',
    'Statistiquement, il vous est plus s'#150'r de me verser % pi'#138'ces d''or.',
    'Je d'#130'teste demander, mais mon peuple a besoin de % pi'#138'ces d''or.',
    'Sage d'#130'cision. Vous vivrez encore un peu.',
    'Merci. Votre g'#130'n'#130'rosit'#130' sera grav'#130'e... quelque part.',
    'Un plaisir de faire affaire avec vous.',
    'Choix optimal. Merci.',
    'Merci, vraiment. Je ne l''oublierai pas.',
    'Vous refusez ? Tr'#138's bien. Souvenez-vous de ce jour.',
    'Avare ! Mon peuple ne vous le pardonnera pas.',
    'Mauvaise affaire pour vous. Tr'#138's mauvaise.',
    'Refus enregistr'#130'. J''en tirerai les conclusions.',
    'Dommage. J''esp'#130'rais mieux de vous.',
    'J''ai une offre pour vous. Acceptez vite, ma patience a des limites.',
    'J''ai une proposition qui profitera '#133' nos deux peuples. Jetez-y un coup d''oeil.',
    'Une affaire en or vous attend ! Regardez plut'#147't.',
    'J''ai pr'#130'par'#130' un '#130'change '#130'quitable. Voyez vous-m'#136'me.',
    'Un petit '#130'change entre amis ? Voici ce que je propose.',
    'Vous fondez vos villes sous mon nez ! Encore une et je viens les visiter... avec mes soldats.',
    'Vos colons s''installent sur MES terres de chantier. Ce n''est pas tr'#138's poli.',
    'Vous empi'#130'tez sur mes march'#130's avec ces nouvelles villes. Je n''aime pas '#135'a.',
    'Vos villes poussent bien pr'#138's des miennes. Co'#139'ncidence ? Je n''y crois pas.',
    'Vos nouvelles villes sont tr'#138's proches de mon peuple. Cela m''inqui'#138'te.',
    'Beaucoup de vos soldats tra'#140'nent pr'#138's de ma fronti'#138're. Une simple promenade, j''imagine ?',
    'Pourquoi tant de soldats pr'#138's de mes villes ? Mes ouvriers ont peur.',
    'Vos troupes '#133' ma fronti'#138're font fuir les caravanes. Retirez-les.',
    'Je compte beaucoup de vos soldats pr'#138's de chez moi. Trop.',
    'Vos arm'#130'es pr'#138's de ma fronti'#138're inqui'#138'tent mon peuple. Que se passe-t-il ?',
    'Hmm. Je vous crois... pour l''instant. Ne me d'#130'cevez pas.',
    'Merci. J''ai toujours pr'#130'f'#130'r'#130' les voisins attentionn'#130's.',
    'Parfait. Une promesse est un contrat, ne l''oubliez pas.',
    'Promesse enregistr'#130'e.',
    'Merci. Votre parole me suffit.',
    'Vraiment ? Alors nous verrons qui fait la loi ici.',
    'Quelle arrogance ! Je m''en souviendrai.',
    'Mauvaise r'#130'ponse. Le prix de nos '#130'changes vient d''augmenter.',
    'R'#130'ponse hostile. Je mets '#133' jour mon jugement.',
    'C''est triste. Je pensais que nous '#130'tions de bons voisins.',
    'Ah, mon ami ! Que puis-je pour vous ?',
    'Quel plaisir de vous voir ! Que voulez-vous b'#131'tir avec nous aujourd''hui ?',
    'Mon meilleur partenaire ! Une affaire '#133' me proposer ?',
    'Ravi de vous voir. Que puis-je faire pour vous ?',
    'Bienvenue, ami. Je vous '#130'coute avec plaisir.',
    'Oui ? Parlez.',
    'Je vous '#130'coute. Mais faites vite, mes chantiers m''attendent.',
    'Bonjour ! Le temps, c''est de l''or : que voulez-vous ?',
    'Je vous '#130'coute.',
    'Soyez le bienvenu. Que puis-je pour vous ?',
    'Encore vous. Soyez bref.',
    'Hmm. Que voulez-vous encore ?',
    'Vous ? Je compte mes pi'#138'ces avant de vous parler.',
    'Votre visite n'''#130'tait pas pr'#130'vue. Que voulez-vous ?',
    'Je reste prudent avec vous. Que voulez-vous ?',
    'Vous osez vous montrer ici ?! Parlez avant que je change d''avis.',
    'Vous ! Apr'#138's tout ce que vous avez fait ?',
    'Je ne fais pas affaire avec les gens de votre esp'#138'ce. Parlez vite.',
    'Votre pr'#130'sence est ind'#130'sirable. Que voulez-vous ?',
    'Je vous '#130'coute, mais ma patience a des limites.',
    'Venez-vous implorer la paix ? Je vous '#130'coute... en riant.',
    'Vous d'#130'truisez mes chantiers et vous venez parler ?',
    'La guerre co'#150'te cher, n''est-ce pas ? Que proposez-vous ?',
    'Nous sommes en guerre. Parlez quand m'#136'me.',
    'M'#136'me en guerre, je reste pr'#136't '#133' parler.',
    'March'#130' conclu. Ne vous habituez pas '#133' ma g'#130'n'#130'rosit'#130'.',
    'Excellent ! Ce march'#130' profitera '#133' nos deux peuples.',
    'March'#130' conclu ! Un plaisir de faire affaire avec vous.',
    #144'change accept'#130'. Les termes sont '#130'quitables.',
    'Avec plaisir. Que cet '#130'change renforce notre amiti'#130'.',
    'Vous plaisantez ? Revenez avec une vraie offre.',
    'Non. Ce march'#130' ne profiterait qu'''#133' vous.',
    'Ha ! Je ne suis pas n'#130' d''hier. Refus'#130'.',
    'Offre d'#130's'#130'quilibr'#130'e. Refus'#130'e.',
    'Je suis d'#130'sol'#130', je ne peux pas accepter cela.',
    'Presque... Ajoutez un petit quelque chose, et c''est d''accord.',
    'Il manque peu de chose. Un geste de plus ?',
    'On y est presque ! Encore un petit effort.',
    #144'cart faible. Ajustez l''offre.',
    'C''est presque juste. Un petit geste encore ?',
    'Amis ! Malheur '#133' ceux qui nous d'#130'fient.',
    'Amis ! Que nos peuples prosp'#138'rent ensemble.',
    'Amis ! Et associ'#130's, j''esp'#138're.',
    'Amiti'#130' confirm'#130'e. Excellente d'#130'cision.',
    'Amis ! Le monde entier le saura.',
    'Votre amiti'#130' ? Gagnez d''abord mon respect.',
    'Il est trop t'#147't pour parler d''amiti'#130'.',
    'L''amiti'#130', '#135'a se m'#130'rite. Plus tard, peut-'#136'tre.',
    'Donn'#130'es insuffisantes pour une amiti'#130'.',
    'Pas encore... Apprenons d''abord '#133' nous conna'#140'tre.',
    'Pff. Vous le regretterez.',
    'Dommage. Vraiment dommage.',
    'Une autre fois, alors. Peut-'#136'tre.',
    'Refus not'#130'.',
    'Je comprends. La porte reste ouverte.',
    'Allez. Et ne perdez pas mon temps.',
    'Au revoir. Mes chantiers m''appellent.',
    'Au revoir ! Revenez avec de bonnes affaires.',
    'Fin de l''entretien.',
    'Au revoir, et que la paix vous accompagne.',
    'Je ne frappe pas un ami dans le dos. Pas aujourd''hui.',
    'Nos accords me lient. Je ne peux pas faire cela.',
    'Rompre un contrat ? Mauvais pour les affaires.',
    'Incoh'#130'rent avec nos accords. Non.',
    'Jamais je ne trahirai un ami.',
    'Votre arm'#130'e me fait doucement rire. Revenez quand vous aurez grandi.',
    'Vos cit'#130's sont bien modestes. Les miennes sont plus belles.',
    'Votre tr'#130'sor fait piti'#130'. Je vous offrirais bien un pr'#136't... '#133' int'#130'r'#136't.',
    'Votre retard est... consid'#130'rable.',
    'Je ne me moque pas. Enfin, si, un peu.');

  CsLineT : Array[0..24] Of String[100] = (
    'Salut, capitaine ! Notre port est ouvert '#133' tous les navires amis.',
    'Notre garnison vous salue. Nous respectons les puissants.',
    'Bienvenue ! Nos artistes cherchent un m'#130'c'#138'ne g'#130'n'#130'reux.',
    'Bonjour, noble client ! Tout s''ach'#138'te ici, m'#136'me notre amiti'#130'.',
    'Que la paix soit avec vous. Nos temples prient pour les justes.',
    'Ami ! Nos p'#136'cheurs livrent du poisson frais '#133' vos cit'#130's.',
    'Ami ! Nos soldats s''entra'#140'nent aussi pour vous.',
    'Ami ! Nos po'#138'tes chantent d'#130'j'#133' votre nom.',
    'Ami ! Nos marchands vous font les meilleurs prix.',
    'Ami ! Nos pr'#136'tres prient pour votre peuple.',
    'Alli'#130' ! Notre flotte et nos greniers sont '#133' votre service.',
    'Alli'#130' ! Nos r'#130'giments marcheront avec les v'#147'tres.',
    'Alli'#130' ! Notre culture rayonne d'#130'sormais sous votre banni'#138're.',
    'Alli'#130' ! Nos caravanes vous apportent leurs plus beaux produits.',
    'Alli'#130' ! Notre foi soutient votre peuple.',
    'Merci ! Ce don remplira les cales de nos navires.',
    'Merci ! Nos soldats auront de nouvelles armes.',
    'Merci ! Nous allons b'#131'tir un th'#130#131'tre en votre honneur.',
    'Merci ! Voil'#133' un bel investissement.',
    'Merci ! Votre g'#130'n'#130'rosit'#130' sera b'#130'nie.',
    'Vous attaquez une petite cit'#130' ? Le monde jugera votre l'#131'chet'#130' !',
    'Vous voulez la guerre ? Nos remparts vous attendent.',
    'La guerre contre des artistes... Quelle honte.',
    'La guerre ? Tr'#138's mauvaise affaire, vous verrez.',
    'Que le ciel vous pardonne cette guerre.');

Procedure MakePeace(A, B : LongInt); Forward;
Procedure CsRound; Forward;
Procedure AiCsGifts(P : LongInt); Forward;
Procedure CsUpdateAlly(Cs : LongInt); Forward;

Const
  PE_CONQ = 0; PE_BUILD = 1; PE_MERCH = 2; PE_SCI = 3; PE_DIPLO = 4;
  CivPers : Array[0..NCIV - 1] Of LongInt = (1, 1, 4, 0, 0, 2, 1, 3, 0, 4, 0, 4, 2, 3, 2);
  PersName : Array[0..4] Of String[12] = ('conqu'#130'rant', 'b'#131'tisseur', 'marchand', 'savant', 'diplomate');
  { objets d'un accord }
  DI_GOLD = 0; DI_GPT = 1; DI_LUX = 2; DI_OPEN = 3; DI_EMB = 4; DI_DEF = 5; DI_RES = 6; DI_PEACE = 7;
  DI_CITY = 8; DI_FRIEND = 9;
  MAXDI = 10;
  DEALT = 30;              { duree des accords (tours) }
  RESCOST = 100;           { prix du pacte de recherche (or, chacun) }
  { scenes de la diplomatie }
  SC_GREET = 0; SC_MEET = 1; SC_WARDECL = 2; SC_WARRECV = 3; SC_PEACEOFF = 4; SC_FRIEND = 5; SC_DEFPACT = 6;
  SC_DENOUNCE = 7; SC_DEMAND = 8; SC_TRADE = 9; SC_SETTLE = 10; SC_TROOPS = 11; SC_DEFEAT = 12; SC_REPLY = 13;
  SC_CS = 14;
  MAXDQ = 8;

Type
  TDeal = Record
    N : LongInt;
    Sd, Kd, Vl : Array[0..MAXDI - 1] Of LongInt;   { Sd : 0 donne par A, 1 donne par B }
  End;

Var
  DipPow : Array[0..MAXPL - 1] Of LongInt;          { puissance militaire (une passe par manche) }
  OpRec, OpN : LongInt;
  OpTx : Array[0..11] Of String[40];
  OpV : Array[0..11] Of LongInt;
  DqN : LongInt;
  DqP, DqSc, DqArg : Array[0..MAXDQ - 1] Of LongInt;
  DqDeal : Array[0..MAXDQ - 1] Of TDeal;
  StatDeals, StatFriends, StatDenounce, StatPacts, StatDipWar : LongInt;

Function Pers(P : LongInt) : LongInt;
Begin
  If (P >= 0) And (P < MAXCIV) Then Pers := CivPers[Pl[P].Civ] Else Pers := PE_DIPLO;
End;

Function Agg(P : LongInt) : LongInt;
Begin
  If (P >= 0) And (P < MAXCIV) Then Agg := CivAI[Pl[P].Civ, 0] Else Agg := 3;
End;

Function DipLine(Sl, P : LongInt) : String;
Begin
  DipLine := DipLineT[Sl * 5 + Pers(P)];
End;

{ remplace % par un nombre }
Function Subst(S : String; V : LongInt) : String;
Var K : LongInt;
Begin
  K := Pos('%', S);
  If K > 0 Then S := Copy(S, 1, K - 1) + IStr(V) + Copy(S, K + 1, 255);
  Subst := S;
End;

Procedure OpAdd(S : String; V : LongInt);
Begin
  If (OpRec = 0) Or (V = 0) Or (OpN > 11) Then Exit;
  OpTx[OpN] := S; OpV[OpN] := V;
  Inc(OpN);
End;

Function CountWorldWonders(P : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := B_FIRSTWONDER To B_LASTWONDER Do
    If (BldOwner[K] >= 0) And (BldOwner[K] < MAXC) Then
      If (C^[BldOwner[K]].Alive <> 0) And (C^[BldOwner[K]].Own = P) Then Inc(N);
  CountWorldWonders := N;
End;

{ opinion de P sur Q (environ -100 a +100) ; OpRec <> 0 : garde les raisons }
Function Opinion(P, Q : LongInt) : LongInt;
Var V, K, W, R : LongInt;
Begin
  OpN := 0;
  V := 0;
  If (P < 0) Or (Q < 0) Or (P = Q) Then Begin Opinion := 0; Exit; End;
  W := 5 - Agg(P);
  OpAdd('Temp'#130'rament (' + PersName[Pers(P)] + ')', W);
  V := V + W;
  If (Q = HumanP) And (Diff > 3) Then
  Begin
    W := -(Diff - 3) * 3;
    OpAdd('M'#130'fiance envers vous', W);
    V := V + W;
  End;
  If Rel^[P, Q].War <> 0 Then
  Begin
    OpAdd('Nous sommes en guerre', -40);
    V := V - 40;
  End;
  If Rel^[Q, P].DenT > 0 Then Begin OpAdd('Vous nous avez d'#130'nonc'#130's', -30); V := V - 30; End;
  If Rel^[P, Q].DenT > 0 Then Begin OpAdd('Nous vous avons d'#130'nonc'#130's', -15); V := V - 15; End;
  If Rel^[P, Q].FriendT > 0 Then Begin OpAdd('D'#130'claration d''amiti'#130, 30); V := V + 30; End;
  If Rel^[P, Q].DefT > 0 Then Begin OpAdd('Alliance d'#130'fensive', 15); V := V + 15; End;
  If Rel^[P, Q].ResT > 0 Then Begin OpAdd('Pacte de recherche', 8); V := V + 8; End;
  If (Rel^[P, Q].OpenT > 0) Or (Rel^[Q, P].OpenT > 0) Then Begin OpAdd('Libre passage', 4); V := V + 4; End;
  If (Rel^[P, Q].Emb <> 0) And (Rel^[Q, P].Emb <> 0) Then Begin OpAdd('Ambassades', 3); V := V + 3; End;
  { ennemi commun ; guerre contre un ami }
  W := 0; R := 0;
  For K := 0 To MAXCIV - 1 Do
    If (K <> P) And (K <> Q) And (Pl[K].Alive <> 0) Then
    Begin
      If (Rel^[P, K].War <> 0) And (Rel^[Q, K].War <> 0) Then W := 15;
      If (Rel^[P, K].FriendT > 0) And (Rel^[Q, K].War <> 0) Then R := -15;
    End;
  If W <> 0 Then Begin OpAdd('Ennemi commun', W); V := V + W; End;
  If R <> 0 Then Begin OpAdd('En guerre contre nos amis', R); V := V + R; End;
  If (Rel^[P, Q].Troops >= 4) And (Rel^[P, Q].War = 0) Then
  Begin
    W := -MinI(20, Rel^[P, Q].Troops * 2);
    OpAdd('Troupes '#133' notre fronti'#138're', W);
    V := V + W;
  End;
  If Rel^[P, Q].Near > 0 Then
  Begin
    W := -MinI(24, Rel^[P, Q].Near * 6);
    OpAdd('Villes fond'#130'es pr'#138's de nous', W);
    V := V + W;
  End;
  If Rel^[P, Q].Warmon > 0 Then
  Begin
    W := -MinI(30, Rel^[P, Q].Warmon Div 4);
    OpAdd('Belliciste', W);
    V := V + W;
  End;
  If Rel^[P, Q].Trust <> 0 Then
  Begin
    W := Clamp(Rel^[P, Q].Trust Div 2, -30, 20);
    If W > 0 Then OpAdd('Accords honor'#130's', W) Else OpAdd('Promesses rompues', W);
    V := V + W;
  End;
  If Rel^[P, Q].Memory <> 0 Then
  Begin
    W := Clamp(Rel^[P, Q].Memory Div 2, -40, 25);
    If W > 0 Then OpAdd('Bons souvenirs (dons, aide)', W) Else OpAdd('Mauvais souvenirs', W);
    V := V + W;
  End;
  If (CivAI[Pl[P].Civ, 3] >= 7) Then
    If CountWorldWonders(Q) > CountWorldWonders(P) + 1 Then
    Begin
      OpAdd('Jalousie : vos merveilles', -8);
      V := V - 8;
    End;
  If (Agg(P) >= 7) And (DipPow[P] > DipPow[Q] * 2) And (DipPow[P] > 20) Then
  Begin
    OpAdd('Vous m'#130'prise (vous '#136'tes faible)', -6);
    V := V - 6;
  End;
  Opinion := Clamp(V, -100, 100);
End;

Function AttName(O : LongInt) : String;
Begin
  If O >= 40 Then AttName := 'Amical'
  Else If O >= 15 Then AttName := 'Cordial'
  Else If O > -15 Then AttName := 'Neutre'
  Else If O > -40 Then AttName := 'M'#130'fiant'
  Else AttName := 'Hostile';
End;

Function AttColor(O : LongInt) : LongInt;
Begin
  If O >= 15 Then AttColor := C_GREEN
  Else If O > -15 Then AttColor := C_TEXT
  Else AttColor := C_RED;
End;

{ ---- puissance et voisinage (une passe par manche) ---- }

Procedure DipCensus;
Var K, P, O : LongInt;
Begin
  For P := 0 To MAXPL - 1 Do DipPow[P] := 0;
  If Turn Mod 5 = 0 Then
    For P := 0 To MAXCIV - 1 Do
      For O := 0 To MAXCIV - 1 Do Rel^[P, O].Troops := 0;
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (UClass[U^[K].Typ] = UC_CIVIL) Then Continue;
    P := U^[K].Own;
    DipPow[P] := DipPow[P] + MaxI(UStr[U^[K].Typ], URng[U^[K].Typ]);
    If (Turn Mod 5 = 0) And (P < MAXCIV) Then
    Begin
      O := T^[U^[K].Pos].Owner - 1;
      If (O >= 0) And (O < MAXCIV) And (O <> P) Then Inc(Rel^[O, P].Troops);
    End;
  End;
End;

{ ---- accords ---- }

Procedure DealClr(Var D : TDeal);
Begin
  D.N := 0;
End;

Procedure DealAdd(Var D : TDeal; Sd, Kd, Vl : LongInt);
Var K : LongInt;
Begin
  For K := 0 To D.N - 1 Do
    If (D.Kd[K] = Kd) And ((D.Sd[K] = Sd) Or (Kd In [DI_DEF, DI_RES, DI_PEACE, DI_FRIEND])) Then
    Begin
      If Kd In [DI_GOLD, DI_GPT] Then D.Vl[K] := D.Vl[K] + Vl
      Else If Kd In [DI_LUX, DI_CITY] Then
      Begin
        If D.Vl[K] = Vl Then Exit;
        Continue;
      End;
      Exit;
    End;
  If D.N >= MAXDI Then Exit;
  D.Sd[D.N] := Sd; D.Kd[D.N] := Kd; D.Vl[D.N] := Vl;
  Inc(D.N);
End;

{ or deja promis par le cote Sd dans l'accord }
Function DealGoldOf(Var D : TDeal; Sd : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To D.N - 1 Do
    If (D.Kd[K] = DI_GOLD) And (D.Sd[K] = Sd) Then N := N + D.Vl[K];
  DealGoldOf := N;
End;

Procedure DealDel(Var D : TDeal; I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= D.N) Then Exit;
  For K := I To D.N - 2 Do
  Begin
    D.Sd[K] := D.Sd[K + 1]; D.Kd[K] := D.Kd[K + 1]; D.Vl[K] := D.Vl[K + 1];
  End;
  Dec(D.N);
End;

Function DealHas(Var D : TDeal; Kd : LongInt) : Boolean;
Var K : LongInt;
Begin
  DealHas := False;
  For K := 0 To D.N - 1 Do
    If D.Kd[K] = Kd Then DealHas := True;
End;

Function LuxName(R : LongInt) : String;
Begin
  LuxName := ResName[R];
End;

{ nom d'un objet de l'accord }
Function ItemName(Kd, Vl : LongInt) : String;
Begin
  Case Kd Of
    DI_GOLD : ItemName := IStr(Vl) + ' pi'#138'ces d''or';
    DI_GPT : ItemName := IStr(Vl) + ' or par tour (' + IStr(DEALT) + ' t.)';
    DI_LUX : ItemName := LuxName(Vl) + ' (' + IStr(DEALT) + ' tours)';
    DI_OPEN : ItemName := 'Libre passage (' + IStr(DEALT) + ' t.)';
    DI_EMB : ItemName := 'Ambassade';
    DI_DEF : ItemName := 'Alliance d'#130'fensive';
    DI_RES : ItemName := 'Pacte de recherche';
    DI_PEACE : ItemName := 'Trait'#130' de paix';
    DI_CITY : If (Vl >= 0) And (Vl < MAXC) Then ItemName := 'Ville : ' + C^[Vl].Name Else ItemName := 'Ville';
    DI_FRIEND : ItemName := 'D'#130'claration d''amiti'#130;
  Else ItemName := '?';
  End;
End;

{ valeur de la paix pour P en guerre contre Q (positive : P la veut) }
Function PeaceWant(P, Q : LongInt) : LongInt;
Var V, A, B : LongInt;
Begin
  A := MaxI(1, DipPow[P]); B := MaxI(1, DipPow[Q]);
  V := (B * 100 Div A - 100) * 2;
  V := V + Rel^[P, Q].Turns * 4 - Agg(P) * 10 - 20;
  If Pl[P].Happy < 0 Then V := V - Pl[P].Happy * 3;
  If Pl[P].NCity <= 2 Then V := V + 60;
  If Rel^[P, Q].Turns < 8 Then V := V - 80;
  PeaceWant := V;
End;

Function CityValue(Cn : LongInt) : LongInt;
Var V, B : LongInt;
Begin
  V := 150 + C^[Cn].Pop * 70;
  For B := 0 To NBLD - 1 Do
    If C^[Cn].B[B] <> 0 Then V := V + 25;
  CityValue := V;
End;

{ valeur d'un objet pour P (positive : P y gagne) ; Giver : celui qui le
  donne ; Other : l'autre camp ; -99999 : refus absolu }
Function ItemValue(P, Other, Giver, Kd, Vl : LongInt) : LongInt;
Var V, O, R : LongInt; Recv : Boolean;
Begin
  Recv := Giver <> P;
  O := Opinion(P, Other);
  V := 0;
  Case Kd Of
    DI_GOLD : If Recv Then V := Vl Else V := -Vl;
    DI_GPT : If Recv Then V := Vl * DEALT * 3 Div 4 Else V := -Vl * DEALT;
    DI_LUX :
      Begin
        R := Vl;
        If Recv Then
        Begin
          If ResHave[P, R] = 0 Then V := 110 Else V := 15;
        End
        Else
        Begin
          If ResHave[P, R] <= 1 Then V := -160 Else V := -35;
        End;
      End;
    DI_OPEN :
      If Recv Then V := 25
      Else
      Begin
        V := -30;
        If O < 0 Then V := V - 80;
        If DipPow[Other] > DipPow[P] Then V := V - 40;
      End;
    DI_EMB : If Recv Then V := 15 Else If O < -20 Then V := -99999 Else V := -5;
    DI_DEF :
      Begin
        If (O < 30) Or (Rel^[P, Other].War <> 0) Then V := -99999 Else V := 20;
        For R := 0 To MAXCIV - 1 Do
          If (R <> P) And (Pl[R].Alive <> 0) And (Rel^[Other, R].War <> 0) And (Rel^[P, R].War = 0) Then V := -99999;
      End;
    DI_RES :
      Begin
        If (O < 10) Or (Pl[P].Gold < RESCOST) Or (Rel^[P, Other].ResT > 0) Then V := -99999
        Else If Pers(P) = PE_SCI Then V := 60 Else V := 15;
      End;
    DI_PEACE : V := PeaceWant(P, Other);
    DI_CITY :
      If (Vl < 0) Or (Vl >= MAXC) Or (C^[Vl].Alive = 0) Then V := -99999
      Else If Recv Then V := CityValue(Vl)
      Else If (C^[Vl].Flags And CF_CAPITAL) <> 0 Then V := -99999
      Else V := -CityValue(Vl) * 2;
    DI_FRIEND : If O < 30 Then V := -99999 Else V := 20;
  End;
  ItemValue := V;
End;

{ l'IA P accepte-t-elle l'accord D entre A et B (P est A ou B) ? Gap :
  or qu'il manque a l'autre camp }
Function AiDealOk(P : LongInt; Var D : TDeal; A, B : LongInt; Var Gap : LongInt) : Boolean;
Var K, Gv, Gain, Loss, V, M, O, Other : LongInt;
Begin
  If P = A Then Other := B Else Other := A;
  Gain := 0; Loss := 0;
  For K := 0 To D.N - 1 Do
  Begin
    If D.Sd[K] = 0 Then Gv := A Else Gv := B;
    V := ItemValue(P, Other, Gv, D.Kd[K], D.Vl[K]);
    If V <= -99999 Then
    Begin
      Gap := 99999;
      AiDealOk := False;
      Exit;
    End;
    If V >= 0 Then Gain := Gain + V Else Loss := Loss - V;
  End;
  O := Opinion(P, Other);
  M := Clamp(120 - O Div 2, 80, 200);
  If (DipPow[Other] > DipPow[P] * 2) And (Pers(P) <> PE_CONQ) Then M := M - 15;
  If Other = HumanP Then M := M + Diff * 3;
  Gap := Loss * M Div 100 - Gain;
  If (D.N = 0) Or ((Gain = 0) And (Loss = 0)) Then Gap := 1;
  AiDealOk := Gap <= 0;
End;

Procedure SetRelFlag(P, Q, F : LongInt; On : Boolean);
Begin
  If On Then Rel^[P, Q].Flags := Rel^[P, Q].Flags Or F Else Rel^[P, Q].Flags := Rel^[P, Q].Flags And Not F;
End;

Procedure DipNote(A, B : LongInt; S : String);
Begin
  If HumanP < 0 Then Exit;
  If (A = HumanP) Or (B = HumanP) Or ((Rel^[HumanP, A].Met <> 0) And (Rel^[HumanP, B].Met <> 0)) Then Note(HumanP, S);
End;

Procedure SetFriends(A, B : LongInt);
Begin
  Rel^[A, B].FriendT := 60; Rel^[B, A].FriendT := 60;
  SetRelFlag(A, B, RF_FRIEND, True); SetRelFlag(B, A, RF_FRIEND, True);
  Inc(StatFriends);
  DipNote(A, B, PlName(A) + ' et ' + PlName(B) + ' proclament leur amiti'#130'.');
End;

Procedure SetDefPact(A, B : LongInt);
Begin
  Rel^[A, B].DefT := 40; Rel^[B, A].DefT := 40;
  SetRelFlag(A, B, RF_DEFPACT, True); SetRelFlag(B, A, RF_DEFPACT, True);
  Inc(StatPacts);
  DipNote(A, B, PlName(A) + ' et ' + PlName(B) + ' signent une alliance d'#130'fensive.');
End;

Procedure Denounce(A, B : LongInt);
Var K : LongInt;
Begin
  Rel^[A, B].DenT := 50;
  SetRelFlag(A, B, RF_DENOUNCE, True);
  Rel^[A, B].FriendT := 0; Rel^[B, A].FriendT := 0;
  SetRelFlag(A, B, RF_FRIEND, False); SetRelFlag(B, A, RF_FRIEND, False);
  Rel^[B, A].Memory := Rel^[B, A].Memory - 10;
  { les amis de A se mefient de B }
  For K := 0 To MAXCIV - 1 Do
    If (K <> A) And (K <> B) And (Rel^[K, A].FriendT > 0) Then Rel^[K, B].Memory := Rel^[K, B].Memory - 8;
  Inc(StatDenounce);
  DipNote(A, B, PlName(A) + ' d'#130'nonce ' + PlName(B) + ' devant le monde entier.');
End;

{ fin des accords entre A et B (guerre) }
Procedure BreakDeals(A, B : LongInt);
Var K, P, Q : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Begin P := A; Q := B; End Else Begin P := B; Q := A; End;
    If (Rel^[P, Q].DefT > 0) Or (Rel^[P, Q].FriendT > 0) Or (Rel^[P, Q].ResT > 0) Then
      If K = 0 Then Rel^[Q, P].Trust := Rel^[Q, P].Trust - 30;
    Rel^[P, Q].OpenT := 0; Rel^[P, Q].DefT := 0; Rel^[P, Q].ResT := 0; Rel^[P, Q].FriendT := 0;
    Rel^[P, Q].GptT := 0; Rel^[P, Q].GptAmt := 0;
    If Rel^[P, Q].LuxT > 0 Then Begin Rel^[P, Q].LuxT := 0; RecalcResources(P); RecalcResources(Q); End;
    Rel^[P, Q].Flags := Rel^[P, Q].Flags And Not (RF_OPEN Or RF_FRIEND Or RF_DEFPACT Or RF_RESEARCH);
  End;
End;

{ applique un accord entre A et B }
Procedure DealApply(A, B : LongInt; Var D : TDeal);
Var K, G, R, V : LongInt;
Begin
  For K := 0 To D.N - 1 Do
  Begin
    If D.Sd[K] = 0 Then Begin G := A; R := B; End Else Begin G := B; R := A; End;
    V := D.Vl[K];
    Case D.Kd[K] Of
      DI_GOLD :
        Begin
          V := MinI(V, MaxI(0, Pl[G].Gold));
          Pl[G].Gold := Pl[G].Gold - V; Pl[R].Gold := Pl[R].Gold + V;
        End;
      DI_GPT : Begin Rel^[G, R].GptAmt := V; Rel^[G, R].GptT := DEALT; End;
      DI_LUX :
        Begin
          Rel^[G, R].LuxR := V; Rel^[G, R].LuxT := DEALT;
          RecalcResources(G); RecalcResources(R);
        End;
      DI_OPEN : Begin Rel^[R, G].OpenT := DEALT; SetRelFlag(R, G, RF_OPEN, True); End;
      DI_EMB : Rel^[R, G].Emb := 1;
      DI_DEF : SetDefPact(A, B);
      DI_RES :
        Begin
          Pl[A].Gold := Pl[A].Gold - RESCOST; Pl[B].Gold := Pl[B].Gold - RESCOST;
          Rel^[A, B].ResT := 25; Rel^[B, A].ResT := 25;
          SetRelFlag(A, B, RF_RESEARCH, True); SetRelFlag(B, A, RF_RESEARCH, True);
        End;
      DI_PEACE : MakePeace(A, B);
      DI_CITY :
        If (V >= 0) And (V < MAXC) And (C^[V].Alive <> 0) And (C^[V].Own = G) Then
        Begin
          If T^[C^[V].Pos].UM >= 0 Then KillUnit(T^[C^[V].Pos].UM);
          If T^[C^[V].Pos].UC >= 0 Then KillUnit(T^[C^[V].Pos].UC);
          ChangeCityOwner(V, R);
          AutoAssign(V); CityYields(V);
          DipNote(G, R, C^[V].Name + ' passe de ' + PlName(G) + ' '#133' ' + PlName(R) + '.');
        End;
      DI_FRIEND : SetFriends(A, B);
    End;
  End;
  Rel^[A, B].Trust := MinI(40, Rel^[A, B].Trust + 4); Rel^[B, A].Trust := MinI(40, Rel^[B, A].Trust + 4);
  Rel^[A, B].Turns := Rel^[A, B].Turns;
  Inc(StatDeals);
End;

{ ressources de luxe echangees (appele a la fin de RecalcResources) }
Procedure DealRes(P : LongInt);
Var Q, R : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  For Q := 0 To MAXCIV - 1 Do
  Begin
    If Q = P Then Continue;
    If (Rel^[P, Q].LuxT > 0) And (Rel^[P, Q].LuxR > 0) Then
      ResHave[P, Rel^[P, Q].LuxR] := MaxI(0, ResHave[P, Rel^[P, Q].LuxR] - 1);
    If (Rel^[Q, P].LuxT > 0) And (Rel^[Q, P].LuxR > 0) Then
      Inc(ResHave[P, Rel^[Q, P].LuxR]);
  End;
  { luxes des cites-Etats alliees }
  For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[Q].Alive <> 0) And (Pl[Q].Ally = P) Then
      For R := 1 To NRES - 1 Do
        If (ResKind[R] = RK_LUX) And (ResHave[Q, R] > 0) Then Inc(ResHave[P, R]);
End;

{ ---- file des scenes pour le joueur humain ---- }

Function HumanLive : Boolean;
Begin
  HumanLive := (HumanP >= 0) And (AutoAll = 0) And (TestMode = 0);
End;

Procedure DipAutoAnswer(P, Sc, Arg : LongInt; Var D : TDeal); Forward;

Procedure DipPush(P, Sc, Arg : LongInt; Var D : TDeal);
Var K : LongInt;
Begin
  If HumanP < 0 Then Exit;
  If Not HumanLive Then
  Begin
    DipAutoAnswer(P, Sc, Arg, D);
    Exit;
  End;
  For K := 0 To DqN - 1 Do
    If (DqP[K] = P) And (DqSc[K] = Sc) Then Exit;
  If DqN >= MAXDQ Then Exit;
  DqP[DqN] := P; DqSc[DqN] := Sc; DqArg[DqN] := Arg; DqDeal[DqN] := D;
  Inc(DqN);
End;

Var
  DNone : TDeal;

Procedure DipPush0(P, Sc, Arg : LongInt);
Begin
  DNone.N := 0;
  DipPush(P, Sc, Arg, DNone);
End;

{ un pas de diplomatie de l'IA : reponse de la civilisation du joueur
  quand elle est jouee par l'IA (mode automatique) }
Procedure DipAutoAnswer(P, Sc, Arg : LongInt; Var D : TDeal);
Var H, Gap : LongInt;
Begin
  H := HumanP;
  Case Sc Of
    SC_PEACEOFF, SC_TRADE : If AiDealOk(H, D, H, P, Gap) Then DealApply(H, P, D);
    SC_FRIEND : If Opinion(H, P) >= 20 Then SetFriends(P, H);
    SC_DEFPACT : If Opinion(H, P) >= 35 Then SetDefPact(P, H);
    SC_DEMAND :
      If (DipPow[P] > DipPow[H] * 2) And (Pl[H].Gold >= Arg) Then
      Begin
        Pl[H].Gold := Pl[H].Gold - Arg; Pl[P].Gold := Pl[P].Gold + Arg;
        Rel^[P, H].Memory := Rel^[P, H].Memory + 5;
      End
      Else Rel^[P, H].Memory := Rel^[P, H].Memory - 8;
    SC_SETTLE, SC_TROOPS : Rel^[P, H].Memory := Rel^[P, H].Memory + 2;
  End;
End;

{ ---- evenements ---- }

{ P fonde une ville en I : les voisins s'en souviennent }
Procedure DipFounded(P, I : LongInt);
Var K, Q : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  For K := 0 To NC - 1 Do
  Begin
    If C^[K].Alive = 0 Then Continue;
    Q := C^[K].Own;
    If (Q = P) Or (Q >= MAXCIV) Or (Pl[Q].Alive = 0) Then Continue;
    If HexDist(C^[K].Pos, I) > 5 Then Continue;
    If Rel^[Q, P].Near >= 6 Then Continue;
    Inc(Rel^[Q, P].Near);
    { promesse rompue ? }
    If ((Rel^[Q, P].Promise And 1) <> 0) And (Rel^[Q, P].PromT > 0) Then
    Begin
      Rel^[Q, P].Trust := Rel^[Q, P].Trust - 25;
      Rel^[Q, P].Promise := Rel^[Q, P].Promise And Not 1;
      DipNote(Q, P, PlName(Q) + ' vous accuse d''avoir rompu votre promesse.');
    End;
  End;
End;

{ guerre declaree par A a B : reputation, alliances defensives }
Procedure DipWarDeclared(A, B : LongInt);
Var K : LongInt;
Begin
  If (B >= MAXCIV) And (B < BARB) And (A < MAXCIV) Then
  Begin
    Rel^[B, A].Infl := -60;
    If Pl[B].Ally = A Then CsUpdateAlly(B);
  End;
  If (A >= MAXCIV) Or (B >= MAXCIV) Then Exit;
  BreakDeals(A, B);
  Inc(StatDipWar);
  For K := 0 To MAXCIV - 1 Do
  Begin
    If (K = A) Or (K = B) Or (Pl[K].Alive = 0) Then Continue;
    If Rel^[K, A].Met <> 0 Then Rel^[K, A].Warmon := MinI(200, Rel^[K, A].Warmon + 15 + 10 * Ord(B >= MAXCIV));
    If Rel^[K, B].FriendT > 0 Then Rel^[K, A].Memory := Rel^[K, A].Memory - 15;
  End;
End;

{ ville Cn prise par P a Old }
Procedure DipCaptured(Old, P : LongInt);
Var K : LongInt;
Begin
  If (P >= MAXCIV) Or (Old < 0) Then Exit;
  Rel^[Old, P].Memory := Rel^[Old, P].Memory - 25;
  For K := 0 To MAXCIV - 1 Do
    If (K <> P) And (K <> Old) And (Pl[K].Alive <> 0) And (Rel^[K, P].Met <> 0) Then
      Rel^[K, P].Warmon := MinI(200, Rel^[K, P].Warmon + 8);
End;

{ ---- tour de diplomatie (fin de manche) : delais, or par tour, oubli ---- }

Procedure DipRound;
Var P, Q, Sc, V : LongInt; Recalc : Array[0..MAXCIV - 1] Of Byte;
Begin
  DipCensus;
  For P := 0 To MAXCIV - 1 Do Recalc[P] := 0;
  For P := 0 To MAXCIV - 1 Do
  Begin
    If Pl[P].Alive = 0 Then Continue;
    For Q := 0 To MAXCIV - 1 Do
    Begin
      If (Q = P) Or (Rel^[P, Q].Met = 0) Then Continue;
      If Rel^[P, Q].OpenT > 0 Then
      Begin
        Dec(Rel^[P, Q].OpenT);
        If Rel^[P, Q].OpenT = 0 Then SetRelFlag(P, Q, RF_OPEN, False);
      End;
      If Rel^[P, Q].DefT > 0 Then
      Begin
        Dec(Rel^[P, Q].DefT);
        If Rel^[P, Q].DefT = 0 Then SetRelFlag(P, Q, RF_DEFPACT, False);
      End;
      If Rel^[P, Q].FriendT > 0 Then
      Begin
        Dec(Rel^[P, Q].FriendT);
        If Rel^[P, Q].FriendT = 0 Then SetRelFlag(P, Q, RF_FRIEND, False);
      End;
      If Rel^[P, Q].DenT > 0 Then
      Begin
        Dec(Rel^[P, Q].DenT);
        If Rel^[P, Q].DenT = 0 Then SetRelFlag(P, Q, RF_DENOUNCE, False);
      End;
      If Rel^[P, Q].ResT > 0 Then
      Begin
        Dec(Rel^[P, Q].ResT);
        If Rel^[P, Q].ResT = 0 Then
        Begin
          SetRelFlag(P, Q, RF_RESEARCH, False);
          { fin du pacte : bond de la recherche }
          Sc := Pl[P].CurTech;
          If Sc >= 0 Then TechProg^[P * NTECH + Sc] := TechProg^[P * NTECH + Sc] + MaxI(20, Pl[P].Sci * 8);
          If P = HumanP Then Note(P, 'Le pacte de recherche avec ' + PlName(Q) + ' porte ses fruits.');
        End;
      End;
      If Rel^[P, Q].GptT > 0 Then
      Begin
        Dec(Rel^[P, Q].GptT);
        V := MinI(Rel^[P, Q].GptAmt, MaxI(0, Pl[P].Gold));
        Pl[P].Gold := Pl[P].Gold - V; Pl[Q].Gold := Pl[Q].Gold + V;
        If V < Rel^[P, Q].GptAmt Then
        Begin
          Rel^[P, Q].GptT := 0;
          Rel^[Q, P].Trust := Rel^[Q, P].Trust - 15;
        End;
      End;
      If Rel^[P, Q].LuxT > 0 Then
      Begin
        Dec(Rel^[P, Q].LuxT);
        If Rel^[P, Q].LuxT = 0 Then Begin Recalc[P] := 1; Recalc[Q] := 1; End;
      End;
      If Rel^[P, Q].AskT > 0 Then Dec(Rel^[P, Q].AskT);
      If Rel^[P, Q].PromT > 0 Then
      Begin
        Dec(Rel^[P, Q].PromT);
        If Rel^[P, Q].PromT = 0 Then Rel^[P, Q].Promise := 0;
      End;
      { promesse de retirer les troupes }
      If ((Rel^[P, Q].Promise And 2) <> 0) And (Rel^[P, Q].PromT = 10) And (Rel^[P, Q].Troops >= 4) Then
      Begin
        Rel^[P, Q].Trust := Rel^[P, Q].Trust - 20;
        Rel^[P, Q].Promise := Rel^[P, Q].Promise And Not 2;
      End;
      { oubli lent }
      If (Turn + P + Q) Mod 4 = 0 Then
      Begin
        If Rel^[P, Q].Memory > 0 Then Dec(Rel^[P, Q].Memory) Else If Rel^[P, Q].Memory < 0 Then Inc(Rel^[P, Q].Memory);
        If Rel^[P, Q].Warmon > 0 Then Dec(Rel^[P, Q].Warmon);
      End;
      If (Turn + P * 3 + Q) Mod 25 = 0 Then
        If Rel^[P, Q].Near > 0 Then Dec(Rel^[P, Q].Near);
      Rel^[P, Q].Memory := Clamp(Rel^[P, Q].Memory, -120, 60);
      Rel^[P, Q].Trust := Clamp(Rel^[P, Q].Trust, -60, 40);
    End;
  End;
  For P := 0 To MAXCIV - 1 Do
    If Recalc[P] <> 0 Then RecalcResources(P);
  CsRound;
End;

{ ---- l'IA fait de la diplomatie ---- }

{ ressource de luxe que P a en double et que Q n'a pas (0 : aucune) }
Function SpareLux(P, Q : LongInt) : LongInt;
Var R : LongInt;
Begin
  SpareLux := 0;
  For R := 1 To NRES - 1 Do
    If (ResKind[R] = RK_LUX) And (ResHave[P, R] >= 2) And (ResHave[Q, R] = 0) Then
    Begin
      SpareLux := R;
      Exit;
    End;
End;

Procedure AiDiplomacy(P : LongInt);
Var Q, O, Oq, Gap, R1, R2, Amt : LongInt; D : TDeal;
Begin
  If (P >= MAXCIV) Or (Pl[P].Alive = 0) Then Exit;
  AiCsGifts(P);
  For Q := 0 To MAXCIV - 1 Do
  Begin
    If (Q = P) Or (Pl[Q].Alive = 0) Or (Rel^[P, Q].Met = 0) Then Continue;
    If (Turn + Q) Mod 3 <> P Mod 3 Then Continue;
    If Rel^[P, Q].AskT > 0 Then Continue;
    O := Opinion(P, Q);
    { ambassades entre IA }
    If (Q <> HumanP) And (O >= -10) And (Rel^[P, Q].Emb = 0) Then
    Begin
      Rel^[P, Q].Emb := 1; Rel^[Q, P].Emb := 1;
    End;
    If Rel^[P, Q].War <> 0 Then
    Begin
      { proposition de paix au joueur }
      If (Q = HumanP) And (Rel^[P, Q].Turns >= 10) And (PeaceWant(P, Q) > 0) Then
      Begin
        DealClr(D);
        DealAdd(D, 1, DI_PEACE, 0);
        If (PeaceWant(P, Q) > 150) And (Pl[P].Gold > 100) Then DealAdd(D, 1, DI_GOLD, MinI(200, Pl[P].Gold Div 3));
        DipPush(P, SC_PEACEOFF, 0, D);
        Rel^[P, Q].AskT := 12;
      End;
      Continue;
    End;
    { amitie }
    If (O >= 35) And (Rel^[P, Q].FriendT = 0) And (Rel^[P, Q].DenT = 0) Then
    Begin
      Rel^[P, Q].AskT := 20;
      If Q = HumanP Then DipPush0(P, SC_FRIEND, 0)
      Else If Opinion(Q, P) >= 30 Then SetFriends(P, Q);
      Continue;
    End;
    { alliance defensive }
    If (O >= 50) And (Rel^[P, Q].FriendT > 0) And (Rel^[P, Q].DefT = 0) Then
    Begin
      Rel^[P, Q].AskT := 20;
      If Q = HumanP Then DipPush0(P, SC_DEFPACT, 0)
      Else If Opinion(Q, P) >= 45 Then SetDefPact(P, Q);
      Continue;
    End;
    { denonciation }
    If (O <= -40) And (Rel^[P, Q].DenT = 0) And (Rnd(3) = 0) Then
    Begin
      Denounce(P, Q);
      Rel^[P, Q].AskT := 15;
      If Q = HumanP Then DipPush0(P, SC_DENOUNCE, 0);
      Continue;
    End;
    { libre passage entre IA }
    If (Q <> HumanP) And (O >= 10) And (Rel^[P, Q].OpenT = 0) And (Opinion(Q, P) >= 10) Then
    Begin
      Rel^[P, Q].OpenT := DEALT; Rel^[Q, P].OpenT := DEALT;
      SetRelFlag(P, Q, RF_OPEN, True); SetRelFlag(Q, P, RF_OPEN, True);
      Rel^[P, Q].AskT := 5;
      Continue;
    End;
    { echange de luxe }
    R1 := SpareLux(P, Q); R2 := SpareLux(Q, P);
    If (O >= 0) And (R2 > 0) And (Rel^[Q, P].LuxT = 0) Then
    Begin
      DealClr(D);
      If Q = HumanP Then
      Begin
        { accord : A = joueur, B = IA }
        DealAdd(D, 0, DI_LUX, R2);
        If R1 > 0 Then DealAdd(D, 1, DI_LUX, R1)
        Else If Pl[P].Gold >= 120 Then DealAdd(D, 1, DI_GOLD, 100)
        Else DealAdd(D, 1, DI_GPT, 3);
        Rel^[P, Q].AskT := 15;
        DipPush(P, SC_TRADE, 0, D);
      End
      Else
      Begin
        DealAdd(D, 1, DI_LUX, R2);
        If R1 > 0 Then DealAdd(D, 0, DI_LUX, R1) Else DealAdd(D, 0, DI_GOLD, MinI(Pl[P].Gold, 90));
        Rel^[P, Q].AskT := 10;
        If AiDealOk(Q, D, P, Q, Gap) And AiDealOk(P, D, P, Q, Gap) Then DealApply(P, Q, D);
      End;
      Continue;
    End;
    If Q <> HumanP Then Continue;
    { plaintes au joueur }
    If (Rel^[P, Q].Near >= 2) And ((Rel^[P, Q].Promise And 1) = 0) And (Rnd(3) = 0) Then
    Begin
      Rel^[P, Q].AskT := 25;
      DipPush0(P, SC_SETTLE, 0);
      Continue;
    End;
    If (Rel^[P, Q].Troops >= 4) And ((Rel^[P, Q].Promise And 2) = 0) Then
    Begin
      Rel^[P, Q].AskT := 20;
      DipPush0(P, SC_TROOPS, 0);
      Continue;
    End;
    { tribut }
    If (Agg(P) >= 6) And (DipPow[P] > DipPow[Q] * 2) And (DipPow[P] > 30) And (O < 10) And (Pl[Q].Gold >= 60) And
      (Rnd(4) = 0) Then
    Begin
      Amt := Clamp(Pl[Q].Gold Div 2 Div 10 * 10, 50, 400);
      Rel^[P, Q].AskT := 30;
      DipPush0(P, SC_DEMAND, Amt);
      Continue;
    End;
  End;
End;

{ un grand dirigeant vaincu adresse ses derniers mots au joueur }
Procedure DipEliminated(P : LongInt);
Begin
  If (HumanP < 0) Or (P >= MAXCIV) Or (P = HumanP) Then Exit;
  If Rel^[HumanP, P].Met = 0 Then Exit;
  DipPush0(P, SC_DEFEAT, 0);
End;

{ ---- guerre et paix ---- }

Procedure DeclareWar(A, B : LongInt);
Var K : LongInt;
Begin
  If (A = B) Or (A < 0) Or (B < 0) Or (A = BARB) Or (B = BARB) Then Exit;
  If Rel^[A, B].War <> 0 Then Exit;
  Rel^[A, B].War := 1; Rel^[B, A].War := 1;
  Rel^[A, B].Turns := 0; Rel^[B, A].Turns := 0;
  Rel^[A, B].Met := 1; Rel^[B, A].Met := 1;
  Rel^[B, A].Memory := Rel^[B, A].Memory - 50;
  DipWarDeclared(A, B);
  If (B = HumanP) And (A < MAXCIV) Then DipPush0(A, SC_WARDECL, 0);
  If (A = HumanP) Or (B = HumanP) Then
  Begin
    EvWar := 1;
    If B = HumanP Then Note(HumanP, PlName(A) + ' vous d'#130'clare la guerre !')
    Else Note(HumanP, 'Vous '#136'tes en guerre contre ' + PlName(B) + '.');
  End
  Else If (HumanP >= 0) And (Rel^[HumanP, A].Met <> 0) Then
    Note(HumanP, PlName(A) + ' d'#130'clare la guerre '#133' ' + PlName(B) + '.');
  { les cites-etats alliees suivent leur allie }
  For K := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[K].Alive <> 0) And (Pl[K].Ally = B) And (Rel^[K, A].War = 0) Then
    Begin
      Rel^[K, A].War := 1; Rel^[A, K].War := 1;
    End;
  { les allies defensifs de B entrent en guerre contre A }
  If B < MAXCIV Then
    For K := 0 To MAXCIV - 1 Do
      If (K <> A) And (K <> B) And (Pl[K].Alive <> 0) And (Rel^[K, B].DefT > 0) And (Rel^[K, A].War = 0) Then
      Begin
        DipNote(K, A, PlName(K) + ' honore son alliance avec ' + PlName(B) + ' et entre en guerre.');
        DeclareWar(K, A);
      End;
End;

Procedure MakePeace(A, B : LongInt);
Begin
  If (A = BARB) Or (B = BARB) Or (A < 0) Or (B < 0) Then Exit;
  If Rel^[A, B].War = 0 Then Exit;
  Rel^[A, B].War := 0; Rel^[B, A].War := 0;
  Rel^[A, B].Turns := 0; Rel^[B, A].Turns := 0;
  Rel^[A, B].PeaceT := 10; Rel^[B, A].PeaceT := 10;
  If (A = HumanP) Or (B = HumanP) Then
  Begin
    If A = HumanP Then A := B;
    Note(HumanP, 'Paix sign'#130'e avec ' + PlName(A) + '.');
  End
  Else If (HumanP >= 0) And (Rel^[HumanP, A].Met <> 0) Then
    Note(HumanP, PlName(A) + ' et ' + PlName(B) + ' font la paix.');
End;

Function MilStrength(P : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And (UClass[U^[K].Typ] <> UC_CIVIL) Then
      S := S + MaxI(UStr[U^[K].Typ], URng[U^[K].Typ]);
  MilStrength := S;
End;

{ ---- sites de ville ---- }

Procedure BuildSites;
Var I, V : LongInt;
Begin
  SiteN := 0;
  For I := 0 To MapN - 1 Do
  Begin
    V := SiteValue(I);
    If (T^[I].Flags And TF_COASTAL) <> 0 Then V := V + 8;
    If (T^[I].Flags And TF_FRESH) <> 0 Then V := V + 10;
    If T^[I].Elev = E_HILL Then V := V + 6;
    SiteV^[I] := V;
  End;
  SiteN := 0;
  For I := 0 To MapN - 1 Do
    If SiteV^[I] >= 45 Then Inc(SiteN);
End;

{ ---- cartes du tour ---- }

Procedure AiMaps(P : LongInt);
Var K, I, J, S, Q, Q0, Q1, D, N : LongInt; Qu : PLA;
Begin
  For I := 0 To MapN - 1 Do
  Begin
    AiThreat^[I] := 0; AiOwnStr^[I] := 0; AiDist^[I] := 99;
  End;
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (UClass[U^[K].Typ] = UC_CIVIL) Then Continue;
    Q := U^[K].Own;
    If Q = P Then
    Begin
      AiOwnStr^[U^[K].Pos] := AiOwnStr^[U^[K].Pos] + MaxI(UStr[U^[K].Typ], URng[U^[K].Typ]);
      Continue;
    End;
    If Not AtWar(P, Q) Then Continue;
    If IsMajor(P) And Not Visible(P, U^[K].Pos) Then Continue;
    S := MaxI(UStr[U^[K].Typ], URng[U^[K].Typ]) * U^[K].HP Div 100;
    For J := 0 To 18 Do
    Begin
      I := RingTile(U^[K].Pos, J);
      If I >= 0 Then AiThreat^[I] := MinI(30000, AiThreat^[I] + S);
    End;
  End;
  { cases trop proches d'une ville pour en fonder une autre }
  FillChar(CityNear^, MapN, 0);
  For K := 0 To NC - 1 Do
    If C^[K].Alive <> 0 Then
      For J := 0 To 36 Do
      Begin
        I := RingTile(C^[K].Pos, J);
        If I >= 0 Then CityNear^[I] := 1;
      End;
  { distance aux villes amies }
  Qu := HeapT;
  Q0 := 0; Q1 := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then
    Begin
      AiDist^[C^[K].Pos] := 0; Qu^[Q1] := C^[K].Pos; Inc(Q1);
    End;
  While Q0 < Q1 Do
  Begin
    I := Qu^[Q0]; Inc(Q0);
    If AiDist^[I] >= 20 Then Continue;
    For D := 0 To 5 Do
    Begin
      N := NbT^[I * 6 + D];
      If (N < 0) Or (AiDist^[N] <= AiDist^[I] + 1) Then Continue;
      AiDist^[N] := AiDist^[I] + 1;
      If Q1 < MAXN Then Begin Qu^[Q1] := N; Inc(Q1); End;
    End;
  End;
End;

{ ---- amenagements ---- }

Function BestImp(I, P : LongInt) : LongInt;
Var R, W : LongInt;
Begin
  BestImp := -1;
  If (T^[I].Flags And TF_CITY) <> 0 Then Exit;
  If T^[I].Imp = I_BARBCAMP Then Exit;
  R := T^[I].Res;
  W := -1;
  If IsWater(I) Then
  Begin
    If (R > 0) And (ResImp[R] = I_FISH) And (T^[I].Imp = I_NONE) And HasTech(P, ImpTech[I_FISH]) Then W := I_FISH;
    BestImp := W;
    Exit;
  End;
  If Impassable(I) Then Exit;
  If (R > 0) And ((ResTech[R] < 0) Or HasTech(P, ResTech[R])) And (ResImp[R] > 0) And HasTech(P, ImpTech[ResImp[R]]) Then
    W := ResImp[R]
  Else If T^[I].Elev = E_HILL Then
  Begin
    If HasTech(P, ImpTech[I_MINE]) Then W := I_MINE;
  End
  Else If T^[I].Feat = F_FOREST Then
  Begin
    If HasTech(P, ImpTech[I_LUMBER]) Then W := I_LUMBER;
  End
  Else If (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat = F_MARSH) Then W := -1
  Else If (T^[I].Ter = T_GRASS) Or (T^[I].Ter = T_PLAINS) Or (T^[I].Feat = F_FLOOD) Or
    ((T^[I].Ter = T_DESERT) And ((T^[I].Flags And TF_FRESH) <> 0)) Or (T^[I].Ter = T_TUNDRA) Then
  Begin
    If HasTech(P, ImpTech[I_FARM]) Then W := I_FARM;
    If (T^[I].Ter = T_PLAINS) And ((T^[I].Flags And TF_FRESH) = 0) And (Rnd(3) = 0) And HasTech(P, ImpTech[I_TPOST]) Then W := I_TPOST;
  End
  Else If (T^[I].Ter = T_DESERT) And HasTech(P, ImpTech[I_TPOST]) Then W := I_TPOST;
  If W = T^[I].Imp Then
  Begin
    If (T^[I].Pill And 1) <> 0 Then W := WI_REPAIR Else W := -1;
  End;
  BestImp := W;
End;

{ un pas vers B (pour tracer une route entre deux villes) }
Function StepToward(A, B : LongInt) : LongInt;
Var D, N, Bd, Bn, Dd : LongInt;
Begin
  Bn := -1; Bd := 9999;
  For D := 0 To 5 Do
  Begin
    N := Nb(A, D);
    If (N < 0) Or Not IsLand(N) Or Impassable(N) Then Continue;
    Dd := HexDist(N, B) * 10;
    If T^[N].Road <> 0 Then Dd := Dd - 4;
    If T^[N].Elev = E_HILL Then Dd := Dd + 2;
    If Dd < Bd Then Begin Bd := Dd; Bn := N; End;
  End;
  StepToward := Bn;
End;

Procedure AddJob(I, W, V : LongInt);
Var K : LongInt;
Begin
  If JobN >= MAXJOB Then Exit;
  For K := 0 To JobN - 1 Do
    If JobT[K] = I Then Exit;
  JobT[JobN] := I; JobW[JobN] := W; JobV[JobN] := V; Inc(JobN);
End;

Procedure AiJobs(P : LongInt);
Var K, J, I, W, V, Cap, A, N, Steps : LongInt;
Begin
  JobN := 0;
  Cap := Pl[P].Capital;
  For K := 0 To NC - 1 Do
  Begin
    If (C^[K].Alive = 0) Or (C^[K].Own <> P) Then Continue;
    For J := 1 To 18 Do
    Begin
      I := RingTile(C^[K].Pos, J);
      If (I < 0) Or (T^[I].Owner <> P + 1) Or (AiThreat^[I] > 0) Then Continue;
      If (T^[I].WImp <> 0) And (T^[I].WProg > 0) Then Continue;
      W := BestImp(I, P);
      If W < 0 Then Continue;
      V := 20;
      If T^[I].Work = K Then V := V + 30;
      If T^[I].Res > 0 Then V := V + 25;
      If J <= 6 Then V := V + 5;
      If W = WI_REPAIR Then V := V + 20;
      If IsWater(I) Then V := V + 1000;   { reserve aux bateaux de travail }
      AddJob(I, W, V);
    End;
    { route vers la capitale }
    If (Cap >= 0) And (K <> Cap) And (C^[Cap].Alive <> 0) And Not CityConnected(K) And
       (T^[C^[K].Pos].Area = T^[C^[Cap].Pos].Area) And (HexDist(C^[K].Pos, C^[Cap].Pos) <= 14) And
       HasTech(P, TK_WHEL) Then
    Begin
      A := C^[K].Pos; Steps := 0;
      While (A <> C^[Cap].Pos) And (Steps < 16) Do
      Begin
        N := StepToward(A, C^[Cap].Pos);
        If N < 0 Then Break;
        If (T^[N].Road = 0) And ((T^[N].Flags And TF_CITY) = 0) Then
        Begin
          If (T^[N].Owner = 0) Or (T^[N].Owner = P + 1) Then AddJob(N, WI_ROAD, 45);
          Break;
        End;
        A := N; Inc(Steps);
      End;
    End;
  End;
End;

Procedure AiWorker(K : LongInt);
Var P, I, J, Best, Bv, V, W, D : LongInt; Boat : Boolean;
Begin
  P := U^[K].Own; I := U^[K].Pos;
  Boat := U^[K].Typ = U_WORKBOAT;
  { fuite si menace }
  If (AiThreat^[I] > 0) And (Not Boat) And ((T^[I].Flags And TF_CITY) = 0) Then
  Begin
    Best := -1; Bv := 999;
    For J := 0 To NC - 1 Do
      If (C^[J].Alive <> 0) And (C^[J].Own = P) And (HexDist(C^[J].Pos, I) < Bv) Then
      Begin
        Bv := HexDist(C^[J].Pos, I); Best := C^[J].Pos;
      End;
    If Best >= 0 Then If GotoTile(K, Best, AIN_PATH) Then ;
    U^[K].Ord := O_NONE;
    Exit;
  End;
  If (U^[K].Ord = O_BUILD) And (U^[K].OrdT = I) Then Exit;
  Best := -1; Bv := -9999;
  For J := 0 To JobN - 1 Do
  Begin
    If JobV[J] < 0 Then Continue;
    If Boat <> (JobV[J] >= 1000) Then Continue;
    D := HexDist(I, JobT[J]);
    V := (JobV[J] Mod 1000) - D * 6;
    If (Not Boat) And (T^[JobT[J]].Area <> T^[I].Area) Then Continue;
    If (T^[JobT[J]].UC >= 0) And (T^[JobT[J]].UC <> K) Then Continue;
    If V > Bv Then Begin Bv := V; Best := J; End;
  End;
  If Best < 0 Then
  Begin
    U^[K].Ord := O_SLEEP;
    Exit;
  End;
  W := JobW[Best];
  JobV[Best] := -1;
  If U^[K].Pos <> JobT[Best] Then
    If Not GotoTile(K, JobT[Best], AIN_PATH) Then Exit;
  If U^[K].Pos = JobT[Best] Then
  Begin
    If Boat Then
    Begin
      T^[U^[K].Pos].Imp := I_FISH;
      RecalcResources(P);
      If T^[U^[K].Pos].City >= 0 Then C^[T^[U^[K].Pos].City].Dirty := 1;
      KillUnit(K);
      Exit;
    End;
    If T^[U^[K].Pos].WImp <> W Then
    Begin
      T^[U^[K].Pos].WImp := W; T^[U^[K].Pos].WProg := 0;
    End;
    U^[K].Ord := O_BUILD; U^[K].OrdT := U^[K].Pos;
  End;
End;

{ ---- choix de la production ---- }

Function BestUnitOf(Cn, Cls1, Cls2 : LongInt) : LongInt;
Var Ty, Best, Bv, V, S : LongInt;
Begin
  Best := -1; Bv := 0;
  For Ty := 9 To NUT - 1 Do
  Begin
    If (UClass[Ty] <> Cls1) And (UClass[Ty] <> Cls2) Then Continue;
    If Not CanBuildUnit(Cn, Ty) Then Continue;
    S := MaxI(UStr[Ty], URng[Ty]);
    V := S * S * 10 Div MaxI(10, UCost[Ty]) + S * 4;
    If V > Bv Then Begin Bv := V; Best := Ty; End;
  End;
  BestUnitOf := Best;
End;

{ ---- cites-Etats : influence, amis et allies, quetes, bonus ---- }
{ Chaque grande civilisation a une influence aupres de chaque cite-Etat
  (Rel^[cite, civ].Infl). Elle baisse d'un point par tour (deux fois moins
  vite pour la Grece) et remonte vers zero quand elle est negative. Un don
  d'or ou une quete accomplie l'augmente. A 30 la civilisation est amie, a
  60 et en tete elle devient l'alliee (une seule a la fois) : la cite la
  suit a la guerre, lui donne ses ressources de luxe et son vote au
  congres mondial. Bonus selon le type : maritime (nourriture dans la
  capitale), militariste (unite offerte de temps en temps), culturelle
  (culture), mercantile (bonheur et luxe), religieuse (foi). La guerre
  fait tomber l'influence a -60. Quetes (une a la fois par cite, 40 tours) :
  don d'or, campement barbare a detruire, route vers la capitale,
  merveille du monde ; la premiere civilisation qui la remplit gagne 40
  points d'influence. }

Const
  QK_NONE = 0; QK_GOLD = 1; QK_CAMP = 2; QK_ROAD = 3; QK_WONDER = 4;
  CS_FRIEND = 30; CS_ALLY = 60;
  CsBonusT : Array[0..4] Of String[60] = (
    'Ami : +2 nourriture ; alli'#130' : +4, +1/ville',
    'Ami : unit'#130' offerte / 20 tours (alli'#130' 12)',
    'Ami : +2 culture ; alli'#130' : +5 culture',
    'Ami : +2 bonheur ; alli'#130' : +4 et ses luxes',
    'Ami : +1 foi/tour ; alli'#130' : +3 foi/tour');

Var
  StatCsGift, StatCsQuest, StatCsAlly : LongInt;

Function CsInf(Cs, Q : LongInt) : LongInt;
Begin
  CsInf := Rel^[Cs, Q].Infl;
End;

Function CsCity(Cs : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := Pl[Cs].Capital;
  CsCity := R;
  If (R >= 0) And (C^[R].Alive <> 0) And (C^[R].Own = Cs) Then Exit;
  CsCity := -1;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = Cs) Then Begin CsCity := K; Exit; End;
End;

{ allie : la plus forte influence d'au moins 60 (l'ancien allie garde la
  place en cas d'egalite) }
Procedure CsUpdateAlly(Cs : LongInt);
Var Q, Best, Bv, Old : LongInt;
Begin
  Old := Pl[Cs].Ally;
  Best := -1; Bv := CS_ALLY - 1;
  If (Old >= 0) And (Old < MAXCIV) And (Pl[Old].Alive <> 0) And (Rel^[Cs, Old].Infl >= CS_ALLY) Then
  Begin
    Best := Old; Bv := Rel^[Cs, Old].Infl;
  End;
  For Q := 0 To MAXCIV - 1 Do
    If (Pl[Q].Alive <> 0) And (Rel^[Cs, Q].War = 0) And (Rel^[Cs, Q].Infl > Bv) Then
    Begin
      Best := Q; Bv := Rel^[Cs, Q].Infl;
    End;
  If Best = Old Then Exit;
  Pl[Cs].Ally := Best;
  If Best >= 0 Then Inc(StatCsAlly);
  If (Old >= 0) And (Old < MAXCIV) Then RecalcResources(Old);
  If Best >= 0 Then
  Begin
    RecalcResources(Best);
    If Best = HumanP Then Note(HumanP, PlName(Cs) + ' devient votre alli'#130'e !')
    Else If (HumanP >= 0) And (Rel^[HumanP, Cs].Met <> 0) Then
      Note(HumanP, PlName(Cs) + ' s''allie '#133' ' + PlName(Best) + '.');
  End;
  If (Old = HumanP) And (Old >= 0) Then Note(HumanP, PlName(Cs) + ' n''est plus votre alli'#130'e.');
End;

Procedure CsAddInf(Cs, Q, V : LongInt);
Begin
  If (V > 0) And (Q >= 0) And (Q < MAXCIV) Then V := V * (100 + PE(Q, EF_CSINF)) Div 100;
  Rel^[Cs, Q].Infl := Clamp(Rel^[Cs, Q].Infl + V, -100, 200);
  CsUpdateAlly(Cs);
End;

{ don d'or de Q a la cite Cs ; rend l'influence gagnee }
Function CsGift(Q, Cs, G : LongInt) : LongInt;
Var V : LongInt;
Begin
  CsGift := 0;
  G := MinI(G, Pl[Q].Gold);
  If (G <= 0) Or (Rel^[Cs, Q].War <> 0) Then Exit;
  Pl[Q].Gold := Pl[Q].Gold - G;
  Pl[Cs].Gold := Pl[Cs].Gold + G Div 2;
  V := G * 12 Div (80 + Pl[Q].Era * 20);
  If (Pl[Cs].QuestK = QK_GOLD) And (G >= Pl[Cs].QuestArg) Then
  Begin
    V := V + 40;
    Pl[Cs].QuestK := QK_NONE;
    Inc(StatCsQuest);
    If Q = HumanP Then Note(Q, 'Qu'#136'te accomplie pour ' + PlName(Cs) + ' (+40 d''influence).');
  End;
  Inc(StatCsGift);
  CsAddInf(Cs, Q, V);
  CsGift := V;
End;

Procedure CsQuestDone(Cs, Q : LongInt);
Begin
  Pl[Cs].QuestK := QK_NONE;
  Inc(StatCsQuest);
  CsAddInf(Cs, Q, 40);
  If Q = HumanP Then Note(Q, 'Qu'#136'te accomplie pour ' + PlName(Cs) + ' (+40 d''influence).')
  Else If (HumanP >= 0) And (Rel^[HumanP, Cs].Met <> 0) Then
    Note(HumanP, PlName(Q) + ' a rempli la qu'#136'te de ' + PlName(Cs) + '.');
End;

{ un campement barbare detruit par P en I }
Procedure CsCampCleared(P, I : LongInt);
Var K : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  For K := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[K].Alive <> 0) And (Pl[K].QuestK = QK_CAMP) And (Pl[K].QuestArg = I) Then CsQuestDone(K, P);
End;

{ une merveille du monde achevee par P }
Procedure CsWonderBuilt(P : LongInt);
Var K : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  For K := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[K].Alive <> 0) And (Pl[K].QuestK = QK_WONDER) And (Rel^[K, P].Met <> 0) And (Rel^[K, P].War = 0) Then
      CsQuestDone(K, P);
End;

Function QuestText(Cs : LongInt) : String;
Begin
  Case Pl[Cs].QuestK Of
    QK_GOLD : QuestText := 'Offrez-nous ' + IStr(Pl[Cs].QuestArg) + ' pi'#138'ces d''or en une fois.';
    QK_CAMP : QuestText := 'D'#130'truisez le campement barbare pr'#138's de notre cit'#130'.';
    QK_ROAD : QuestText := 'Reliez notre cit'#130' '#133' votre capitale par une route.';
    QK_WONDER : QuestText := 'B'#131'tissez une merveille du monde.';
  Else QuestText := 'Aucune pour l''instant.';
  End;
End;

Procedure CsNewQuest(Cs : LongInt);
Var K, I, Cn, D, Bd : LongInt;
Begin
  Cn := CsCity(Cs);
  If Cn < 0 Then Exit;
  K := Rnd(4) + 1;
  If K = QK_CAMP Then
  Begin
    Pl[Cs].QuestArg := -1; Bd := 9;
    For I := 0 To MapN - 1 Do
      If T^[I].Imp = I_BARBCAMP Then
      Begin
        D := HexDist(I, C^[Cn].Pos);
        If D < Bd Then Begin Bd := D; Pl[Cs].QuestArg := I; End;
      End;
    If Pl[Cs].QuestArg < 0 Then K := QK_GOLD;
  End;
  If K = QK_GOLD Then Pl[Cs].QuestArg := 100 + 50 * Rnd(3) + 50 * Turn Div 100;
  Pl[Cs].QuestK := K;
  Pl[Cs].QuestT := 40;
End;

{ tour des cites-Etats (fin de manche) }
Procedure CsRound;
Var Cs, Q, Cn, Ty, V, St, Cap, U0, J : LongInt;
Begin
  For Cs := MAXCIV To MAXCIV + MAXCS - 1 Do
  Begin
    If Pl[Cs].Alive = 0 Then Continue;
    Ty := Pl[Cs].CSKind;
    Cn := CsCity(Cs);
    For Q := 0 To MAXCIV - 1 Do
    Begin
      If (Pl[Q].Alive = 0) Or (Rel^[Cs, Q].Met = 0) Then Continue;
      V := Rel^[Cs, Q].Infl;
      If Rel^[Cs, Q].War <> 0 Then V := MinI(V, -60)
      Else If V > 0 Then
      Begin
        If (Pl[Q].Civ <> 2) Or (Turn Mod 2 = 0) Then Dec(V);
      End
      Else If V < 0 Then Inc(V);
      Rel^[Cs, Q].Infl := V;
      If V < CS_FRIEND Then Continue;
      If Pl[Cs].Ally = Q Then St := 2 Else St := 1;
      Cap := Pl[Q].Capital;
      Case Ty Of
        CS_MARIT :
          If (Cap >= 0) And (C^[Cap].Alive <> 0) Then
          Begin
            If St = 2 Then C^[Cap].Food := C^[Cap].Food + 4 Else C^[Cap].Food := C^[Cap].Food + 2;
            If St = 2 Then
              For J := 0 To NC - 1 Do
                If (C^[J].Alive <> 0) And (C^[J].Own = Q) And (J <> Cap) Then Inc(C^[J].Food);
          End;
        CS_MILIT :
          If (Cap >= 0) And (C^[Cap].Alive <> 0) And ((Turn + Cs) Mod (20 - 8 * (St - 1)) = 0) Then
          Begin
            U0 := BestUnitOf(Cap, UC_MELEE, UC_GUN);
            If U0 < 0 Then U0 := BestUnitOf(Cap, UC_SPEAR, UC_RANGED);
            If U0 >= 0 Then
            Begin
              J := SpawnTile(C^[Cap].Pos, U0);
              If J >= 0 Then
                If NewUnit(U0, Q, J) >= 0 Then
                  If Q = HumanP Then NoteAt(Q, J, PlName(Cs) + ' vous offre une unit'#130' : ' + UName[U0] + '.');
            End;
          End;
        CS_CULT : If St = 2 Then Pl[Q].Cult := Pl[Q].Cult + 5 Else Pl[Q].Cult := Pl[Q].Cult + 2;
        CS_RELIG : If St = 2 Then Pl[Q].Faith := Pl[Q].Faith + 3 Else Pl[Q].Faith := Pl[Q].Faith + 1;
      End;
    End;
    { quetes }
    If Pl[Cs].QuestK <> QK_NONE Then
    Begin
      Dec(Pl[Cs].QuestT);
      If Pl[Cs].QuestT <= 0 Then Pl[Cs].QuestK := QK_NONE
      Else If (Pl[Cs].QuestK = QK_CAMP) And ((Pl[Cs].QuestArg < 0) Or (T^[Pl[Cs].QuestArg].Imp <> I_BARBCAMP)) Then
        Pl[Cs].QuestK := QK_NONE
      Else If (Pl[Cs].QuestK = QK_ROAD) And (Cn >= 0) And ((Turn + Cs) Mod 5 = 0) Then
        For Q := 0 To MAXCIV - 1 Do
          If (Pl[Q].Alive <> 0) And (Rel^[Cs, Q].Met <> 0) And (Rel^[Cs, Q].War = 0) And (Pl[Q].Capital >= 0) And
            (Pl[Cs].QuestK = QK_ROAD) Then
          Begin
            CalcConnections(Q);
            If ConnMark^[C^[Cn].Pos] = ConnTag[Q] Then CsQuestDone(Cs, Q);
          End;
    End
    Else If (Turn >= 12) And (Rnd(10) = 0) Then CsNewQuest(Cs);
    If (Turn + Cs) Mod 4 = 0 Then CsUpdateAlly(Cs);
  End;
End;

{ l'IA offre de l'or aux cites-Etats }
Procedure AiCsGifts(P : LongInt);
Var Cs, Best, Bv, V, G : LongInt;
Begin
  If (P >= MAXCIV) Or ((Turn + P) Mod 8 <> 0) Then Exit;
  G := 0;
  If Pl[P].Gold > 600 Then G := 300 Else If Pl[P].Gold > 320 Then G := 150;
  If (Pers(P) = PE_MERCH) Or (Pers(P) = PE_DIPLO) Or (Pl[P].Civ = 2) Then
    If Pl[P].Gold > 220 Then G := MaxI(G, 120);
  If G = 0 Then Exit;
  Best := -1; Bv := 0;
  For Cs := MAXCIV To MAXCIV + MAXCS - 1 Do
  Begin
    If (Pl[Cs].Alive = 0) Or (Rel^[Cs, P].Met = 0) Or (Rel^[Cs, P].War <> 0) Then Continue;
    V := 50 + Rel^[Cs, P].Infl;
    If Pl[Cs].Ally = P Then V := V + 20
    Else If (Pl[Cs].Ally >= 0) And (Rel^[Cs, Pl[Cs].Ally].Infl > Rel^[Cs, P].Infl + 80) Then V := V - 60;
    If Pl[Cs].QuestK = QK_GOLD Then If G >= Pl[Cs].QuestArg Then V := V + 40;
    If V > Bv Then Begin Bv := V; Best := Cs; End;
  End;
  If Best >= 0 Then V := CsGift(P, Best, G);
End;

Function CountOwn(P, Cls : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And (UClass[U^[K].Typ] = Cls) Then Inc(N);
  CountOwn := N;
End;

Function CountType(P, Ty : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And (U^[K].Typ = Ty) Then Inc(N);
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].BuildK = BK_UNIT) And (C^[K].BuildI = Ty) Then Inc(N);
  CountType := N;
End;

Function BldValue(Cn, B : LongInt) : LongInt;
Var P, V, Wat, J, I, Pers : LongInt;
Begin
  P := C^[Cn].Own;
  { course a l'espace : usine spatiale de la capitale, programme, pieces }
  If ((B >= B_APOLLO) And (B < B_SHIP1 + NSHIP)) Or (B = B_SPACEF) And (Cn = Pl[P].Capital) Then
  Begin
    V := 150;
    If IsMajor(P) Then V := V + CivAI[Pl[P].Civ, 2] * 15;
    If B > B_APOLLO Then V := V + 80;
    BldValue := V;
    Exit;
  End;
  V := BYield[B, 0] * 8 + BYield[B, 1] * 7 + BYield[B, 2] * 5 + BYield[B, 3] * 6 + BYield[B, 4] * 4 + BYield[B, 5] * 2;
  If Pl[P].Happy < 2 Then V := V + BYield[B, 6] * 14 Else V := V + BYield[B, 6] * 4;
  V := V + BPct[B, BPC_PROD] * C^[Cn].YP Div 6 + BPct[B, BPC_GOLD] * C^[Cn].YG Div 8 +
    BPct[B, BPC_SCI] * C^[Cn].YS Div 7 + BPct[B, BPC_CULT] * C^[Cn].YC Div 10;
  If (AiThreat^[C^[Cn].Pos] > 0) Or (AiDist^[C^[Cn].Pos] = 0) And (P >= MAXCIV) Then
    V := V + BPct[B, BPC_DEF] + BPct[B, BPC_HP] Div 3
  Else V := V + BPct[B, BPC_DEF] Div 6;
  If B = B_GRANARY Then V := V + 6 + C^[Cn].Pop;
  If B = B_AQUEDUCT Then If C^[Cn].Pop >= 8 Then V := V + 20 Else V := V - 10;
  If (BFlags[B] And BF_SCIPOP) <> 0 Then V := V + C^[Cn].Pop * 2;
  If (BFlags[B] And (BF_SEAFOOD Or BF_SEAPROD)) <> 0 Then
  Begin
    Wat := 0;
    For J := 1 To 18 Do
    Begin
      I := RingTile(C^[Cn].Pos, J);
      If (I >= 0) And IsWater(I) And (T^[I].City = Cn) Then Inc(Wat);
    End;
    V := V + Wat * 2 - 6;
  End;
  V := V - BUpk[B] * 5;
  If IsMajor(P) Then
  Begin
    Pers := CivAI[Pl[P].Civ, 2];
    V := V + BYield[B, 3] * Pers + BPct[B, BPC_SCI] * Pers Div 10;
  End;
  If (BFlags[B] And BF_WORLD) <> 0 Then
  Begin
    If Not IsMajor(P) Then Pers := 0 Else Pers := CivAI[Pl[P].Civ, 3];
    V := V * (5 + Pers) Div 10 + Pers * 3 - 15;
    If C^[Cn].YP < 8 Then V := V - 30;
  End;
  BldValue := V * 200 Div MaxI(40, BCost[B]);
End;

{ meilleur site de ville pres de From : boite de rayon 10 (valeurs de
  SiteV precalculees), puis verification des 8 meilleurs candidats }
Function SiteFor(P, From : LongInt; Var Dist : LongInt) : LongInt;
Var Dx, Dy, X0, Y0, X, Y, I, V, D, J, K, Q, Nc8 : LongInt; Why : String;
  CT, CV, CD : Array[0..7] Of LongInt;
Begin
  SiteFor := -1;
  Nc8 := 0;
  X0 := TX(From); Y0 := TY(From);
  For Dy := -10 To 10 Do
  Begin
    Y := Y0 + Dy;
    If (Y < 2) Or (Y >= MapH - 2) Then Continue;
    For Dx := -10 To 10 Do
    Begin
      X := (X0 + Dx + MapW) Mod MapW;
      I := Y * MapW + X;
      If (SiteV^[I] < 45) Or (CityNear^[I] <> 0) Then Continue;
      If T^[I].Area <> T^[From].Area Then Continue;
      If (T^[I].Owner <> 0) And (T^[I].Owner <> P + 1) Then Continue;
      If (T^[I].Flags And TF_CITY) <> 0 Then Continue;
      D := HexDist(I, From);
      If IsMajor(P) And Not Explored(P, I) And (D > 3) Then Continue;
      If AiThreat^[I] > 0 Then Continue;
      V := SiteV^[I] - D * 4;
      If AiDist^[I] < 99 Then V := V - AbsI(AiDist^[I] - 4) * 3;
      { insertion parmi les 8 meilleurs }
      If (Nc8 < 8) Or (V > CV[Nc8 - 1]) Then
      Begin
        If Nc8 < 8 Then Inc(Nc8);
        J := Nc8 - 1;
        While (J > 0) And (CV[J - 1] < V) Do
        Begin
          CT[J] := CT[J - 1]; CV[J] := CV[J - 1]; CD[J] := CD[J - 1];
          Dec(J);
        End;
        CT[J] := I; CV[J] := V; CD[J] := D;
      End;
    End;
  End;
  For K := 0 To Nc8 - 1 Do
  Begin
    I := CT[K];
    If (T^[I].UM >= 0) And (U^[T^[I].UM].Own <> P) Then Continue;
    If Not CanFoundAt(P, I, Why) Then Continue;
    { deja vise par un autre colon }
    Q := 0;
    For J := 0 To NU - 1 Do
      If (U^[J].Alive <> 0) And (U^[J].Own = P) And (U^[J].Typ = U_SETTLER) And (U^[J].OrdT = I) Then Q := 1;
    If Q <> 0 Then Continue;
    SiteFor := I; Dist := CD[K];
    Exit;
  End;
End;

{ taille d'armee voulue par l'IA (unites militaires terrestres) : bornee
  par le nombre de villes, plus grande en guerre }
Function AiArmyCap(P : LongInt) : LongInt;
Var W, Agg : LongInt;
Begin
  Agg := 5;
  If IsMajor(P) Then Agg := CivAI[Pl[P].Civ, 0];
  W := 2 + Pl[P].NCity * (3 + Agg Div 3) Div 2 + Pl[P].Era Div 2;
  If Not IsMajor(P) Then W := 2 + Pl[P].Era Div 2;
  If AiWarWith[P] >= 0 Then W := W * 2;
  AiArmyCap := W;
End;

{ en paix, l'IA licencie ses unites perimees en surnombre (une par tour) }
Procedure AiTrim(P : LongInt);
Var K, N, Best, Bv, V : LongInt;
Begin
  If AiWarWith[P] >= 0 Then Exit;
  N := 0; Best := -1; Bv := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And Not UnitIsCivil(K) And Not UnitNaval(K) And
       (UClass[U^[K].Typ] <> UC_CIVIL) Then
    Begin
      Inc(N);
      If U^[K].Op >= 0 Then Continue;
      V := (Pl[P].Era - UnitEra(U^[K].Typ)) * 10 + (100 - U^[K].HP) Div 10;
      If UpgradeTarget(K) >= 0 Then V := V + 5;
      If (T^[U^[K].Pos].Flags And TF_CITY) <> 0 Then V := V - 15;
      If V > Bv Then Begin Bv := V; Best := K; End;
    End;
  If (N > AiArmyCap(P) + 4) And (Best >= 0) And (Bv >= 10) Then
  Begin
    Inc(StatTrim);
    KillUnit(Best);
  End;
End;

Procedure AiProduction(Cn : LongInt);
Var P, Ty, B, V, BestK, BestI, Bv, Def, Mil, Want, Pers, Agg, Sets, Wk, Cnt, D, Th, Navy : LongInt;
  Major : Boolean;

  Procedure Try(K, I, S : LongInt);
  Begin
    If S > Bv Then
    Begin
      Bv := S; BestK := K; BestI := I;
    End;
  End;

Begin
  P := C^[Cn].Own;
  Major := IsMajor(P);
  BestK := BK_WEALTH; BestI := 0; Bv := 5;
  Def := 0;
  If T^[C^[Cn].Pos].UM >= 0 Then Def := 1;
  Th := AiThreat^[C^[Cn].Pos];
  Pers := 5; Agg := 5; Wk := 5;
  If Major Then
  Begin
    Pers := CivAI[Pl[P].Civ, 1]; Agg := CivAI[Pl[P].Civ, 0];
  End;
  Mil := Pl[P].AiMil;
  { defense }
  Ty := BestUnitOf(Cn, UC_GUN, UC_SPEAR);
  If Ty < 0 Then Ty := BestUnitOf(Cn, UC_MELEE, UC_SPEAR);
  D := BestUnitOf(Cn, UC_RANGED, UC_GUN);
  If Ty < 0 Then Ty := D;
  If (Ty >= 0) And (Def = 0) Then Try(BK_UNIT, Ty, 300 + Th);
  If (D >= 0) And (Th > 0) Then Try(BK_UNIT, D, 150 + Th);
  { colons }
  If Major And (Pl[P].Happy >= -3) And (C^[Cn].Pop >= 2) And CanBuildUnit(Cn, U_SETTLER) Then
  Begin
    Sets := CountType(P, U_SETTLER);
    Want := 2 + Pers Div 2 + SizeCiv[0] * 0;
    If (Pl[P].NCity + Sets < Want + MapN Div (220 * MaxI(1, NCivs))) And (Sets < 2) Then
    Begin
      If SiteFor(P, C^[Cn].Pos, D) >= 0 Then Try(BK_UNIT, U_SETTLER, 140 + Pers * 10 - Th - Pl[P].NCity * 6 + C^[Cn].YF * 4);
    End;
  End;
  { ouvriers }
  Wk := CountType(P, U_WORKER);
  If (Wk < (Pl[P].NCity * 2 + 1) Div 2 + Ord(Major)) And (Wk < 12) And CanBuildUnit(Cn, U_WORKER) Then
    Try(BK_UNIT, U_WORKER, 150 - Wk * 20);
  { bateaux de travail }
  If CanBuildUnit(Cn, U_WORKBOAT) And (CountType(P, U_WORKBOAT) = 0) Then
  Begin
    Cnt := 0;
    For D := 0 To JobN - 1 Do
      If (JobV[D] >= 1000) And (T^[JobT[D]].City = Cn) Then Inc(Cnt);
    If Cnt > 0 Then Try(BK_UNIT, U_WORKBOAT, 70 + Cnt * 20);
  End;
  { armee }
  Want := AiArmyCap(P);
  Cnt := CountOwn(P, UC_MELEE) + CountOwn(P, UC_RANGED) + CountOwn(P, UC_SPEAR) + CountOwn(P, UC_MOUNTED) +
    CountOwn(P, UC_SIEGE) + CountOwn(P, UC_ARMOR) + CountOwn(P, UC_GUN) + CountOwn(P, UC_RECON);
  If Cnt < Want Then
  Begin
    V := MinI(120, 30 + (Want - Cnt) * 15);
    If AiWarWith[P] >= 0 Then V := V + 80;
    If Turn < 12 Then V := V - 40;
    D := Rnd(6);
    If (AiWarWith[P] >= 0) And (CountOwn(P, UC_SIEGE) * 3 < CountOwn(P, UC_MELEE) + CountOwn(P, UC_GUN) + CountOwn(P, UC_MOUNTED) + 1) Then D := 4;
    Case D Of
      0 : Ty := BestUnitOf(Cn, UC_MELEE, UC_SPEAR);
      1 : Ty := BestUnitOf(Cn, UC_GUN, UC_MELEE);
      2 : Ty := BestUnitOf(Cn, UC_RANGED, UC_GUN);
      3 : Ty := BestUnitOf(Cn, UC_MOUNTED, UC_ARMOR);
      4 : Ty := BestUnitOf(Cn, UC_SIEGE, UC_ARMOR);
    Else Ty := BestUnitOf(Cn, UC_MELEE, UC_ARMOR);
    End;
    If Ty < 0 Then Ty := BestUnitOf(Cn, UC_MELEE, UC_SPEAR);
    If Ty < 0 Then Ty := BestUnitOf(Cn, UC_GUN, UC_ARMOR);
    If Ty >= 0 Then Try(BK_UNIT, Ty, V);
  End;
  { explorateur au debut }
  If Major And (Turn < 40) And (CountOwn(P, UC_RECON) = 0) And (Pl[P].NCity <= 2) Then Try(BK_UNIT, U_SCOUT, 90);
  { marine }
  If (C^[Cn].Flags And CF_COAST) <> 0 Then
  Begin
    Navy := CountOwn(P, UC_NAVM) + CountOwn(P, UC_NAVR);
    If Navy < Pl[P].NCity Div 3 + Ord(AiWarWith[P] >= 0) Then
    Begin
      Ty := BestUnitOf(Cn, UC_NAVM, UC_NAVR);
      If Ty >= 0 Then Try(BK_UNIT, Ty, 40 + 30 * Ord(AiWarWith[P] >= 0));
    End;
  End;
  { routes commerciales, archeologues }
  If Major And (Th = 0) Then
  Begin
    If CanBuildUnit(Cn, U_CARAVAN) Then Try(BK_UNIT, U_CARAVAN, 70 + C^[Cn].Pop * 3);
    If CanBuildUnit(Cn, U_CARGO) Then Try(BK_UNIT, U_CARGO, 65 + C^[Cn].Pop * 3);
    If CanBuildUnit(Cn, U_ARCHEO) And (CountType(P, U_ARCHEO) < MinI(2, DigLeft)) Then Try(BK_UNIT, U_ARCHEO, 75);
  End;
  { batiments }
  For B := 0 To NBLD - 1 Do
  Begin
    If Not CanBuildBld(Cn, B) Then Continue;
    V := BldValue(Cn, B);
    If Not Major Then V := V Div 2;
    Try(BK_BLD, B, V);
  End;
  If (BestK = BK_WEALTH) And HasTech(P, TK_EDUC) Then BestK := BK_SCIENCE;
  SetBuild(Cn, BestK, BestI);
End;

Procedure ChooseProduction(Cn : LongInt);
Begin
  If (C^[Cn].Own = HumanP) And (AutoAll = 0) Then
  Begin
    NoteAt(HumanP, C^[Cn].Pos, C^[Cn].Name + ' attend vos ordres de production.');
    EvCity := Cn + 1;
    Exit;
  End;
  AiProduction(Cn);
End;

{ ---- choix de la technologie ---- }

Procedure ChooseTech(P : LongInt);
Var K, J, V, Best, Bv, Sci, Agg, Won : LongInt;
Begin
  If (P = HumanP) And (AutoAll = 0) Then
  Begin
    EvTech := -1;
    Exit;
  End;
  Best := -1; Bv := -1;
  Sci := 5; Agg := 5; Won := 5;
  If IsMajor(P) Then
  Begin
    Agg := CivAI[Pl[P].Civ, 0]; Sci := CivAI[Pl[P].Civ, 2]; Won := CivAI[Pl[P].Civ, 3];
  End;
  For K := 0 To NTECH - 1 Do
  Begin
    If Not TechAvail(P, K) Then Continue;
    V := 100;
    For J := 0 To NUT - 1 Do
      If (UTech[J] = K) And (UStr[J] > 0) Then V := V + 10 + Agg * 3;
    For J := 0 To NBLD - 1 Do
      If BTech[J] = K Then
      Begin
        If (BFlags[J] And BF_WORLD) <> 0 Then V := V + Won * 3 Else V := V + 20;
        V := V + (BYield[J, 3] + BPct[J, BPC_SCI] Div 10) * Sci * 2;
        If BYield[J, 6] > 0 Then V := V + 30;
      End;
    For J := 1 To NRES - 1 Do
      If ResTech[J] = K Then V := V + 25;
    For J := 1 To NIMP - 1 Do
      If ImpTech[J] = K Then V := V + 30;
    { course a l'espace en fin de partie }
    If (Pl[P].Era >= 6) And ((K = TK_ROBO) Or (K = TK_SATE) Or (K = TK_LASE) Or (K = TK_MOBI) Or (K = TK_NANO)) Then
      V := V + 150 + Sci * 40;
    V := V * 1000 Div MaxI(1, TechCost0[K]) + Rnd(20);
    If V > Bv Then Begin Bv := V; Best := K; End;
  End;
  Pl[P].CurTech := Best;
End;

{ ---- amelioration des unites ---- }

Procedure UpgradeUnit(K : LongInt);
Var N, P, Cst, Sr : LongInt;
Begin
  N := UpgradeTarget(K);
  If N < 0 Then Exit;
  P := U^[K].Own;
  Cst := UpgradeCost(K, N);
  If Pl[P].Gold < Cst Then Exit;
  Dec(Pl[P].Gold, Cst);
  Sr := SightRange(K);
  AddSight(P, U^[K].Pos, Sr, -1);
  LiftFromTile(K);
  If (URes[U^[K].Typ] > 0) And (ResUsed[P, URes[U^[K].Typ]] > 0) Then Dec(ResUsed[P, URes[U^[K].Typ]]);
  U^[K].Typ := N;
  If URes[N] > 0 Then Inc(ResUsed[P, URes[N]]);
  U^[K].HP := MaxI(10, U^[K].HP * 9 Div 10);
  U^[K].Mv := 0;
  PlaceOnTile(K);
  AddSight(P, U^[K].Pos, SightRange(K), 1);
End;

{ ---- tactique ---- }

{ meilleure attaque pour l'unite K (voisins, ou portee pour le tir) }
Function AiAttack(K : LongInt; MinScore : LongInt) : Boolean;
Var I, J, B, Best, Bv, V, Dd, Da, R, Cnt, M : LongInt;
Begin
  AiAttack := False;
  If (U^[K].Mv <= 0) Or UnitIsCivil(K) Then Exit;
  I := U^[K].Pos;
  R := UnitRange(K);
  If Not IsRanged(K) Then R := 1;
  If R > 3 Then R := 3;
  Cnt := 7; If R >= 2 Then Cnt := 19; If R >= 3 Then Cnt := 37;
  Best := -1; Bv := MinScore;
  For J := 1 To Cnt - 1 Do
  Begin
    B := RingTile(I, J);
    If B < 0 Then Continue;
    M := T^[B].UM;
    If (M < 0) And ((T^[B].Flags And TF_CITY) = 0) And (T^[B].UC < 0) Then Continue;
    If Not CanAttack(K, B) Then Continue;
    PredictAttack(K, B, Dd, Da);
    V := Dd * 2 - Da * 3;
    If (T^[B].Flags And TF_CITY) <> 0 Then
    Begin
      If (C^[T^[B].City].HP - Dd <= 0) And Not IsRanged(K) Then V := V + 300
      Else If (C^[T^[B].City].HP <= Dd * 2) And Not IsRanged(K) Then V := V + 90
      Else V := V + 20;
      If (Not IsRanged(K)) And (Da >= U^[K].HP) Then V := -999;
      If (Not IsRanged(K)) And (C^[T^[B].City].HP - Dd > 0) Then
      Begin
        If C^[T^[B].City].HP * 2 > CityMaxHP(T^[B].City) Then
        Begin
          If Da * 3 > U^[K].HP * 2 Then V := V - 150 Else V := V - 45;
        End
        Else If Da * 2 > U^[K].HP Then V := V - 40
        Else V := V + 30;               { ville entamee : l'assaut use la garnison }
      End;
    End
    Else If M >= 0 Then
    Begin
      If Dd >= U^[M].HP Then V := V + 80 + UStr[U^[M].Typ];
      If (MinScore < 0) And (T^[B].City >= 0) And (C^[T^[B].City].Pos <> B) Then
        If HexDist(C^[T^[B].City].Pos, B) = 1 Then V := V + 25;   { garde au pied des murs }
      If Da >= U^[K].HP Then V := -999;
    End
    Else V := 60;                       { capture d'un civil }
    If V > Bv Then Begin Bv := V; Best := B; End;
  End;
  If Best >= 0 Then
  Begin
    If Attack(K, Best) Then AiAttack := True;
  End;
End;

{ case inexploree la plus proche (boite de rayon 9) }
Function ExploreTarget(K : LongInt) : LongInt;
Var I, X, Y, Dx, Dy, J, D, Best, Bd, P, X0, Y0 : LongInt;
Begin
  P := U^[K].Own; I := U^[K].Pos;
  X0 := TX(I); Y0 := TY(I);
  Best := -1; Bd := 999;
  For Dy := -9 To 9 Do
  Begin
    Y := Y0 + Dy;
    If (Y < 1) Or (Y >= MapH - 1) Then Continue;
    For Dx := -9 To 9 Do
    Begin
      X := (X0 + Dx + MapW) Mod MapW;
      J := Y * MapW + X;
      If Explored(P, J) Then Continue;
      If UnitNaval(K) And Not IsWater(J) Then Continue;
      If (Not UnitNaval(K)) And IsWater(J) Then Continue;
      D := HexDist(I, J) * 4 + Hash(J, K, 7) Mod 5;
      If T^[J].Area <> T^[I].Area Then If Not UnitNaval(K) Then D := D + 40;
      If D < Bd Then Begin Bd := D; Best := J; End;
    End;
  End;
  ExploreTarget := Best;
End;

Procedure Fortify(K : LongInt);
Begin
  U^[K].Ord := O_FORT;
  U^[K].Flags := U^[K].Flags Or UFL_DONE;
End;

Procedure AiExplore(K : LongInt);
Var G, Tr : LongInt;
Begin
  For Tr := 0 To 2 Do
  Begin
    If U^[K].Mv <= 0 Then Exit;
    G := U^[K].OrdT;
    If (G < 0) Or Explored(U^[K].Own, G) Or (U^[K].PPos >= U^[K].PLen) Then
    Begin
      G := ExploreTarget(K);
      If G < 0 Then
      Begin
        U^[K].Role := AR_NONE;
        Exit;
      End;
      U^[K].OrdT := -1;
    End;
    If GotoTile(K, G, AIN_PATH) Then U^[K].OrdT := -1
    Else If U^[K].PLen = 0 Then
    Begin
      { cible injoignable : on la marque exploree pour ne plus la viser }
      If IsMajor(U^[K].Own) Then Seen[U^[K].Own]^[G] := Seen[U^[K].Own]^[G] Or $8000;
      U^[K].OrdT := -1;
    End;
  End;
End;

Procedure AiSettler(K : LongInt);
Var P, G, D, Esc : LongInt; Why : String;
Begin
  P := U^[K].Own;
  G := U^[K].OrdT;
  If (G >= 0) And Not CanFoundAt(P, G, Why) Then G := -1;
  If G < 0 Then
  Begin
    G := SiteFor(P, U^[K].Pos, D);
    U^[K].OrdT := -1;
    If G < 0 Then
    Begin
      { aucun site : fonde sur place si possible }
      If CanFoundAt(P, U^[K].Pos, Why) And (SiteValue(U^[K].Pos) > 30) Then
        If FoundCity(P, U^[K].Pos) >= 0 Then KillUnit(K);
      Exit;
    End;
  End;
  If (Pl[P].NCity = 0) And CanFoundAt(P, U^[K].Pos, Why) Then
  Begin
    { premiere ville : sur place (ou a une case) }
    If FoundCity(P, U^[K].Pos) >= 0 Then KillUnit(K);
    Exit;
  End;
  If U^[K].Pos = G Then
  Begin
    If FoundCity(P, G) >= 0 Then KillUnit(K);
    Exit;
  End;
  Esc := 0;
  If GotoTile(K, G, AIN_LONG) Then
  Begin
    If (U^[K].Mv > 0) Or True Then
      If CanFoundAt(P, U^[K].Pos, Why) Then
        If FoundCity(P, U^[K].Pos) >= 0 Then KillUnit(K);
  End
  Else
  Begin
    If U^[K].PLen = 0 Then U^[K].OrdT := -1 Else U^[K].OrdT := G;
  End;
  If (U^[K].Alive <> 0) And (U^[K].OrdT < 0) Then U^[K].OrdT := G;
End;

{ ---- armees ---- }

Function NewOp(P, Target : LongInt) : LongInt;
Var K, Cn, Bd, J, D : LongInt;
Begin
  NewOp := -1;
  For K := 0 To MAXOP - 1 Do
    If Ops[K].Alive = 0 Then
    Begin
      FillChar(Ops[K], SizeOf(TOp), 0);
      Ops[K].Alive := 1; Ops[K].Own := P; Ops[K].Target := Target; Ops[K].State := OPS_GATHER;
      Ops[K].TCity := T^[Target].City;
      { ralliement : notre ville la plus proche de la cible }
      Cn := -1; Bd := 999;
      For J := 0 To NC - 1 Do
        If (C^[J].Alive <> 0) And (C^[J].Own = P) And (T^[C^[J].Pos].Area = T^[Target].Area) Then
        Begin
          D := HexDist(C^[J].Pos, Target);
          If D < Bd Then Begin Bd := D; Cn := J; End;
        End;
      If Cn < 0 Then Begin Ops[K].Alive := 0; Exit; End;
      Ops[K].Rally := C^[Cn].Pos;
      Ops[K].Want := 4 + Pl[P].Era Div 2;
      NewOp := K;
      Exit;
    End;
End;

Procedure AiOps(P : LongInt);
Var K, J, Cn, Tg, Bd, D, Have, Q, Need : LongInt;
Begin
  { fin des armees perimees }
  Have := -1;
  For K := 0 To MAXOP - 1 Do
  Begin
    If (Ops[K].Alive = 0) Or (Ops[K].Own <> P) Then Continue;
    Inc(Ops[K].Age);
    Tg := Ops[K].Target;
    Cn := T^[Tg].City;
    If ((T^[Tg].Flags And TF_CITY) = 0) Or (Cn < 0) Or (C^[Cn].Own = P) Or Not AtWar(P, C^[Cn].Own) Or (Ops[K].Age > 70) Or
       (Ops[K].Size = 0) And (Ops[K].Age > 3) Or (Ops[K].Fails > Ops[K].Size * 3 + 6) Then
    Begin
      Ops[K].Alive := 0;
      For J := 0 To NU - 1 Do
        If (U^[J].Alive <> 0) And (U^[J].Op = K) Then
        Begin
          U^[J].Op := -1; U^[J].Role := AR_NONE;
        End;
      Continue;
    End;
    Have := K;
    { cohesion : distance a la cible du membre le plus en arriere }
    D := 0;
    For J := 0 To NU - 1 Do
      If (U^[J].Alive <> 0) And (U^[J].Op = K) And (U^[J].HP >= 40) Then D := MaxI(D, HexDist(U^[J].Pos, Tg));
    Ops[K].Slow := D;
    { renforts : unites libres proches du ralliement }
    If (Ops[K].Size < Ops[K].Want) And (Ops[K].Age Mod 5 = 0) Then
      For J := 0 To NU - 1 Do
      Begin
        If Ops[K].Size >= Ops[K].Want + 2 Then Break;
        If (U^[J].Alive = 0) Or (U^[J].Own <> P) Or (U^[J].Op >= 0) Then Continue;
        If (U^[J].Role = AR_DEFEND) And ((T^[U^[J].Pos].Flags And TF_CITY) <> 0) Then Continue;
        If UnitIsCivil(J) Or UnitNaval(J) Or (UClass[U^[J].Typ] = UC_RECON) Then Continue;
        If HexDist(U^[J].Pos, Ops[K].Rally) > 12 Then Continue;
        U^[J].Op := K; U^[J].Role := AR_ARMY; Inc(Ops[K].Size);
      End;
  End;
  If (Have >= 0) Or (AiWarWith[P] < 0) Then Exit;
  { nouvelle armee : la ville ennemie la plus proche }
  Q := AiWarWith[P];
  Tg := -1; Bd := 999;
  For J := 0 To NC - 1 Do
    If (C^[J].Alive <> 0) And (C^[J].Own = Q) Then
    Begin
      If IsMajor(P) And Not Explored(P, C^[J].Pos) Then Continue;
      { distance par la terre : une de nos villes sur le meme continent }
      D := 999;
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And (C^[K].Own = P) And (T^[C^[K].Pos].Area = T^[C^[J].Pos].Area) Then
          D := MinI(D, HexDist(C^[K].Pos, C^[J].Pos));
      If D > 18 Then Continue;
      { la plus proche, et de preference la plus faible }
      D := D * 3 + CityStrength(J) Div 3;
      If C^[J].HP * 2 < CityMaxHP(J) Then D := D - 10;
      If D < Bd Then Begin Bd := D; Tg := C^[J].Pos; End;
    End;
  If Tg < 0 Then Exit;
  K := NewOp(P, Tg);
  If K < 0 Then Exit;
  { recrutement : unites libres hors garnison (un defenseur qui n'est pas
    dans une ville compte comme libre) }
  Need := Ops[K].Want + 2;
  For J := 0 To NU - 1 Do
  Begin
    If Need <= 0 Then Break;
    If (U^[J].Alive = 0) Or (U^[J].Own <> P) Or (U^[J].Op >= 0) Then Continue;
    If (U^[J].Role = AR_DEFEND) And ((T^[U^[J].Pos].Flags And TF_CITY) <> 0) Then Continue;
    If UnitIsCivil(J) Or UnitNaval(J) Or (UClass[U^[J].Typ] = UC_RECON) Then Continue;
    U^[J].Op := K; U^[J].Role := AR_ARMY; Inc(Ops[K].Size); Dec(Need);
  End;
  { trop peu de troupes : pas d'armee pour l'instant }
  If Ops[K].Size < 2 Then
  Begin
    For J := 0 To NU - 1 Do
      If (U^[J].Alive <> 0) And (U^[J].Op = K) Then Begin U^[J].Op := -1; U^[J].Role := AR_NONE; End;
    Ops[K].Alive := 0;
    Exit;
  End;
  Inc(StatOps);
End;

{ case de siege pour l'unite K autour de la ville en G : libre, praticable,
  la plus proche de l'unite ; -1 si aucune }
Var
  SgRes : Array[0..63] Of LongInt;      { cases de siege retenues ce tour (par joueur) }
  SgN, SgStamp : LongInt;

Function SiegeTile(K, G : LongInt) : LongInt;
Var J, N, Lim, Best, Bd, D, R : LongInt; Taken : Boolean;
Begin
  { reservations : remises a zero a chaque tour de chaque joueur }
  If SgStamp <> Turn * 64 + U^[K].Own Then
  Begin
    SgStamp := Turn * 64 + U^[K].Own; SgN := 0;
  End;
  Lim := 7;
  If IsRanged(K) And (UnitRange(K) >= 2) Then Lim := 19;
  Best := -1; Bd := 9999;
  For J := 1 To Lim - 1 Do
  Begin
    N := RingTile(G, J);
    If (N < 0) Or (N = U^[K].Pos) And False Then Continue;
    If IsWater(N) <> UnitNaval(K) Then Continue;
    If Impassable(N) Then Continue;
    If (T^[N].Flags And TF_CITY) <> 0 Then Continue;
    If (T^[N].UM >= 0) And (T^[N].UM <> K) Then Continue;
    If Not MayEnterTerritory(U^[K].Own, N) Then Continue;
    Taken := False;
    For R := 0 To SgN - 1 Do
      If SgRes[R] = N Then Taken := True;
    If Taken Then Continue;
    D := HexDist(U^[K].Pos, N) * 4;
    If T^[N].Elev = E_HILL Then D := D - 3;
    If (T^[N].Feat = F_FOREST) Or (T^[N].Feat = F_JUNGLE) Then D := D - 2;
    If IsRanged(K) And (HexDist(N, G) = 1) Then D := D + 12;
    If N = U^[K].OrdT Then D := D - 6;           { garder la meme case : pas de nouveau chemin }
    If D < Bd Then Begin Bd := D; Best := N; End;
  End;
  If (Best >= 0) And (SgN < 64) Then Begin SgRes[SgN] := Best; Inc(SgN); End;
  SiegeTile := Best;
End;

Procedure AiArmyUnit(K : LongInt);
Var O, G, D, J, N, M, Near : LongInt;
Begin
  O := U^[K].Op;
  If (O < 0) Or (Ops[O].Alive = 0) Then
  Begin
    U^[K].Op := -1; U^[K].Role := AR_NONE;
    Exit;
  End;
  If (U^[K].HP < 40) And (Ops[O].State <> OPS_SIEGE) Then
  Begin
    U^[K].Ord := O_HEAL;
    U^[K].Flags := U^[K].Flags Or UFL_DONE;
    Exit;
  End;
  If AiAttack(K, 10) Then
  Begin
    If U^[K].Alive = 0 Then Exit;
    If U^[K].Mv <= 0 Then Exit;
  End;
  Case Ops[O].State Of
    OPS_GATHER :
      Begin
        G := Ops[O].Rally;
        If HexDist(U^[K].Pos, G) > 2 Then
        Begin
          If GotoTile(K, G, AIN_LONG) Then ;
          If (U^[K].Alive <> 0) And (U^[K].PLen = 0) And (U^[K].Pos <> G) Then Inc(Ops[O].Fails);
        End
        Else Fortify(K);
        { assez d'unites au ralliement ? }
        If (U^[K].Alive <> 0) Then
        Begin
          Near := 0;
          For J := 0 To 18 Do
          Begin
            N := RingTile(G, J);
            If N < 0 Then Continue;
            M := T^[N].UM;
            If (M >= 0) And (U^[M].Op = O) Then Inc(Near);
          End;
          If (Near >= Ops[O].Want) Or (Near >= Ops[O].Size) And (Ops[O].Age > 6) Or (Ops[O].Age > 15) Then
            Ops[O].State := OPS_MARCH;
        End;
      End;
    OPS_MARCH, OPS_SIEGE :
      Begin
        G := Ops[O].Target;
        D := HexDist(U^[K].Pos, G);
        If (D <= 2) And (Ops[O].State <> OPS_SIEGE) Then Begin Ops[O].State := OPS_SIEGE; Inc(StatSiege); End;
        { en marche, la tete attend la queue (pas plus de 3 cases d'avance)
          avant d'entrer dans la zone de tir de la ville }
        If (Ops[O].State = OPS_MARCH) And (D <= 5) And (D < Ops[O].Slow - 3) Then
        Begin
          If Not AiAttack(K, 10) Then If U^[K].Alive <> 0 Then Fortify(K);
          Exit;
        End;
        If (D > UnitRange(K)) Or ((D > 1) And Not IsRanged(K)) Then
        Begin
          { approche : une case de siege libre autour de la cible (anneau 1
            pour le corps a corps, anneaux 1-2 pour le tir), la plus proche }
          N := SiegeTile(K, G);
          If D <= 6 Then J := AIN_PATH Else J := AIN_LONG;
          If (N >= 0) And GotoTile(K, N, J) Then ;
          { pas de chemin vers la case de siege : chemin d'attaque vers la
            ville (seulement de loin ; de pres, l'unite attend son tour) }
          If (U^[K].Alive <> 0) And (U^[K].Mv > 0) And (U^[K].Pos <> N) And ((N < 0) Or (U^[K].PLen = 0)) And (D > 4) Then
          Begin
            For M := 0 To 0 Do
              If U^[K].Mv > 0 Then
              Begin
                J := FindPath(K, G, AIN_LONG, True);
                If J < 0 Then Begin Inc(Ops[O].Fails); Break; End;
                If U^[K].PLen > 0 Then Dec(U^[K].PLen);   { ne pas entrer dans la ville }
                N := FollowPath(K);
                If (N >= 0) Or (U^[K].Alive = 0) Then Break;
              End;
          End;
          { toujours bloquee : un pas qui rapproche de la cible }
          If (U^[K].Alive <> 0) And (U^[K].Mv > 0) And (HexDist(U^[K].Pos, G) >= D) Then
            For M := 0 To 5 Do
            Begin
              N := Nb(U^[K].Pos, M);
              If (N >= 0) And (HexDist(N, G) < D) And (U^[K].Mv > 0) Then
                If StepUnit(K, N) Then Break;
            End;
        End;
        { au siege, une unite en bonne sante accepte un combat couteux pour
          degager les abords de la ville }
        If (U^[K].Alive <> 0) And (U^[K].Mv > 0) Then
        Begin
          If (Ops[O].State = OPS_SIEGE) And (U^[K].HP >= 70) Then J := -90 Else J := -40;
          If Not AiAttack(K, J) Then Fortify(K);
        End;
      End;
  End;
End;

{ ---- garnisons ---- }

Procedure AiGarrison(P : LongInt);
Var K, J, I, Best, Bd, D : LongInt;
Begin
  For K := 0 To NC - 1 Do
  Begin
    If (C^[K].Alive = 0) Or (C^[K].Own <> P) Then Continue;
    I := C^[K].Pos;
    If (T^[I].UM >= 0) And (U^[T^[I].UM].Own = P) Then
    Begin
      J := T^[I].UM;
      If (U^[J].Op < 0) And Not UnitNaval(J) Then U^[J].Role := AR_DEFEND;
      Continue;
    End;
    { appelle l'unite libre la plus proche }
    Best := -1; Bd := 8;
    For J := 0 To NU - 1 Do
    Begin
      If (U^[J].Alive = 0) Or (U^[J].Own <> P) Or UnitIsCivil(J) Or UnitNaval(J) Then Continue;
      If (U^[J].Role = AR_DEFEND) Or (U^[J].Op >= 0) Or (U^[J].Role = AR_EXPLORE) Then Continue;
      D := HexDist(U^[J].Pos, I);
      If D < Bd Then Begin Bd := D; Best := J; End;
    End;
    If Best >= 0 Then
    Begin
      U^[Best].Role := AR_DEFEND; U^[Best].OrdT := I; U^[Best].PLen := 0;
    End;
  End;
End;

Procedure AiDefender(K : LongInt);
Var I, Cn : LongInt;
Begin
  I := U^[K].Pos;
  If (T^[I].Flags And TF_CITY) <> 0 Then
  Begin
    If IsRanged(K) Then If AiAttack(K, 0) Then Exit;
    If AiAttack(K, 60) Then Exit;
    If U^[K].Alive <> 0 Then Fortify(K);
    Exit;
  End;
  If (U^[K].OrdT >= 0) And ((T^[U^[K].OrdT].Flags And TF_CITY) <> 0) Then
  Begin
    Cn := T^[U^[K].OrdT].City;
    If (Cn >= 0) And (C^[Cn].Own = U^[K].Own) And ((T^[U^[K].OrdT].UM < 0) Or (T^[U^[K].OrdT].UM = K)) Then
    Begin
      If GotoTile(K, U^[K].OrdT, AIN_PATH) Then Fortify(K)
      Else If U^[K].PLen = 0 Then U^[K].Role := AR_NONE;
      Exit;
    End;
  End;
  U^[K].Role := AR_NONE;
End;

Procedure AiFreeUnit(K : LongInt);
Var P, I, J, Best, Bd, D, B : LongInt;
Begin
  P := U^[K].Own; I := U^[K].Pos;
  If AiAttack(K, 20) Then Exit;
  If U^[K].Alive = 0 Then Exit;
  If U^[K].HP < 50 Then
  Begin
    U^[K].Ord := O_HEAL; U^[K].Flags := U^[K].Flags Or UFL_DONE;
    Exit;
  End;
  { exploration au debut de la partie }
  If (UClass[U^[K].Typ] = UC_RECON) Or ((Turn < 30) And IsMajor(P) And (U^[K].Id Mod 3 = 0) And Not UnitNaval(K)) Then
  Begin
    U^[K].Role := AR_EXPLORE;
    AiExplore(K);
    Exit;
  End;
  { menace sur une ville : y aller }
  Best := -1; Bd := 99;
  For J := 0 To NC - 1 Do
    If (C^[J].Alive <> 0) And (C^[J].Own = P) And (AiThreat^[C^[J].Pos] > 0) Then
    Begin
      D := HexDist(C^[J].Pos, I);
      If D < Bd Then Begin Bd := D; Best := C^[J].Pos; End;
    End;
  If (Best >= 0) And (Bd > 1) And (Bd < 12) Then
  Begin
    B := -1;
    For J := 1 To 6 Do
    Begin
      D := RingTile(Best, J);
      If (D >= 0) And (T^[D].UM < 0) And Not Impassable(D) And (UnitNaval(K) = IsWater(D)) Then B := D;
    End;
    If B >= 0 Then If GotoTile(K, B, AIN_PATH) Then ;
    Exit;
  End;
  { campement barbare proche }
  If Not UnitNaval(K) And (UStr[U^[K].Typ] >= 8) Then
    For J := 7 To 36 Do
    Begin
      B := RingTile(I, J);
      If (B >= 0) And (T^[B].Imp = I_BARBCAMP) And (T^[B].UM < 0) Then
      Begin
        If GotoTile(K, B, AIN_PATH) Then ;
        Exit;
      End;
    End;
  Fortify(K);
End;

Procedure AiNaval(K : LongInt);
Var P, J, Bd, D, Best : LongInt;
Begin
  P := U^[K].Own;
  If AiAttack(K, 0) Then Exit;
  If U^[K].Alive = 0 Then Exit;
  If U^[K].HP < 50 Then
  Begin
    Best := -1; Bd := 99;
    For J := 0 To NC - 1 Do
      If (C^[J].Alive <> 0) And (C^[J].Own = P) And ((C^[J].Flags And CF_COAST) <> 0) Then
      Begin
        D := HexDist(C^[J].Pos, U^[K].Pos);
        If D < Bd Then Begin Bd := D; Best := C^[J].Pos; End;
      End;
    If (Best >= 0) And (Bd > 0) Then If GotoTile(K, Best, AIN_PATH) Then ;
    Exit;
  End;
  If (Turn < 80) And (U^[K].Id Mod 2 = 0) Then
  Begin
    AiExplore(K);
    Exit;
  End;
  Fortify(K);
End;

{ ---- decisions de l'etat ---- }

{ distance (en cases, par la terre) entre les villes de P et celles de Q
  sur un meme continent ; 99 si aucune }
Function LandReach(P, Q : LongInt) : LongInt;
Var K, J, D : LongInt;
Begin
  D := 99;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = Q) And (AiDist^[C^[K].Pos] < D) Then
      For J := 0 To NC - 1 Do
        If (C^[J].Alive <> 0) And (C^[J].Own = P) And (T^[C^[J].Pos].Area = T^[C^[K].Pos].Area) Then
        Begin
          D := MinI(D, AiDist^[C^[K].Pos]);
          Break;
        End;
  LandReach := D;
End;

{ une armee de P assiege-t-elle une ville de Q deja bien entamee ? }
Function SiegeGoing(P, Q : LongInt) : Boolean;
Var K, Cn : LongInt;
Begin
  SiegeGoing := False;
  For K := 0 To MAXOP - 1 Do
    If (Ops[K].Alive <> 0) And (Ops[K].Own = P) And (Ops[K].State <> OPS_GATHER) And (Ops[K].Size >= 2) Then
    Begin
      Cn := T^[Ops[K].Target].City;
      If (Cn >= 0) And (C^[Cn].Own = Q) Then
        If (Ops[K].State = OPS_MARCH) Or (C^[Cn].HP * 3 < CityMaxHP(Cn) * 2) Then SiegeGoing := True;
    End;
End;

Procedure AiDiplo(P : LongInt);
Var Q, Best, Bv, V, MyS, D, Agg, K, J : LongInt;
Begin
  If Not IsMajor(P) Then
  Begin
    AiWarWith[P] := -1;
    For Q := 0 To MAXCIV - 1 Do
      If (Pl[Q].Alive <> 0) And AtWar(P, Q) Then AiWarWith[P] := Q;
    Exit;
  End;
  MyS := Pl[P].AiMil;
  Agg := CivAI[Pl[P].Civ, 0];
  AiDiplomacy(P);
  { paix : guerre longue ou perdue }
  For Q := 0 To MAXCIV + MAXCS - 1 Do
  Begin
    If (Q = P) Or (Pl[Q].Alive = 0) Or (Rel^[P, Q].War = 0) Then Continue;
    Inc(Rel^[P, Q].Turns);
    If Q = HumanP Then Continue;        { la paix avec le joueur passe par l'ecran de diplomatie }
    { pas de paix quand un siege va aboutir }
    If SiegeGoing(P, Q) And (Rel^[P, Q].Turns < 60) Then Continue;
    If (Rel^[P, Q].Turns > 35 + Agg * 2) And (Rnd(10) = 0) Or (Rel^[P, Q].Turns > 12) And (MyS * 2 < Pl[Q].AiMil) And (Rnd(4) = 0) Then
      MakePeace(P, Q);
  End;
  AiWarWith[P] := -1;
  For Q := 0 To MAXCIV + MAXCS - 1 Do
    If (Q <> P) And (Pl[Q].Alive <> 0) And (Rel^[P, Q].War <> 0) And (Pl[Q].NCity > 0) Then
      If (AiWarWith[P] < 0) Or (Q < MAXCIV) Then AiWarWith[P] := Q;
  If AiWarWith[P] >= 0 Then Exit;
  { declaration : voisin plus faible }
  If (Turn < 40 + (10 - Agg) * 6) Or (Pl[P].AiNextWar > Turn) Then Exit;
  Pl[P].AiNextWar := Turn + 5;
  Best := -1; Bv := 0;
  For Q := 0 To MAXCIV - 1 Do
  Begin
    If (Q = P) Or (Pl[Q].Alive = 0) Or (Rel^[P, Q].Met = 0) Or (Pl[Q].NCity = 0) Then Continue;
    If Rel^[P, Q].PeaceT > 0 Then Continue;
    If (Rel^[P, Q].FriendT > 0) Or (Rel^[P, Q].DefT > 0) Then Continue;
    D := LandReach(P, Q);
    If D > 12 Then Continue;
    V := MyS * 100 Div MaxI(1, Pl[Q].AiMil) - D * 4 + Agg * 8 - Opinion(P, Q) Div 2;
    For K := 0 To MAXCIV - 1 Do
      If (K <> P) And (K <> Q) And (Rel^[Q, K].DefT > 0) Then V := V - 25;
    If Q = HumanP Then V := V + Diff * 3 - 10;
    If V > Bv Then Begin Bv := V; Best := Q; End;
  End;
  { cite-Etat voisine et faible : proie des conquerants }
  If (Best < 0) Or (Bv <= 125) Then
    For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
    Begin
      If (Pl[Q].Alive = 0) Or (Rel^[P, Q].Met = 0) Or (Pl[Q].NCity = 0) Or (Agg < 6) Then Continue;
      If (Rel^[P, Q].PeaceT > 0) Or (Rel^[Q, P].Infl >= CS_FRIEND) Then Continue;
      D := LandReach(P, Q);
      If D > 8 Then Continue;
      V := MyS * 100 Div MaxI(1, Pl[Q].AiMil * 2) - D * 6 + Agg * 8 - 40;
      If (Pl[Q].Ally >= 0) And (Pl[Q].Ally <> P) Then V := V - 40;
      If V > Bv Then Begin Bv := V; Best := Q; End;
    End;
  If (Best >= 0) And (Bv > 125) And (Rnd(12 - Agg) = 0) Then
  Begin
    DeclareWar(P, Best);
    AiWarWith[P] := Best;
    Pl[P].AiNextWar := Turn + 30;
  End;
  For J := 0 To MAXPL - 1 Do
    If Rel^[P, J].PeaceT > 0 Then Dec(Rel^[P, J].PeaceT);
End;

Procedure AiCityGold(P : LongInt);
Var K, Best, Bv, V, Cst, B : LongInt;
Begin
  If Pl[P].Gold < 150 Then Exit;
  { ameliorations d'unites }
  If Turn Mod 4 = P Mod 4 Then
    For K := 0 To NU - 1 Do
      If (U^[K].Alive <> 0) And (U^[K].Own = P) And (Pl[P].Gold > 200) Then
        If UpgradeTarget(K) >= 0 Then UpgradeUnit(K);
  { achat dans la ville la plus menacee ou d'un colon }
  Best := -1; Bv := 0;
  For K := 0 To NC - 1 Do
  Begin
    If (C^[K].Alive = 0) Or (C^[K].Own <> P) Or (C^[K].BuildK <> BK_UNIT) And (C^[K].BuildK <> BK_BLD) Then Continue;
    If (C^[K].BuildK = BK_BLD) And ((BFlags[C^[K].BuildI] And BF_WORLD) <> 0) Then Continue;
    V := AiThreat^[C^[K].Pos] * 2 + 10;
    If (C^[K].BuildK = BK_UNIT) And (C^[K].BuildI = U_SETTLER) Then V := V + 30;
    If V > Bv Then Begin Bv := V; Best := K; End;
  End;
  { tresor abondant : un batiment ordinaire achete dans une ville qui construit une merveille }
  If (Best < 0) And (Pl[P].Gold > 500) Then
    For K := 0 To NC - 1 Do
      If (Best < 0) And (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].BuildK = BK_BLD) And (C^[K].QK[0] = 0) Then
      Begin
        C^[K].QK[0] := BK_BLD; C^[K].QI[0] := C^[K].BuildI;
        V := C^[K].Prod;
        C^[K].BuildK := BK_NONE; C^[K].Prod := 0;
        Bv := -999; Cst := -1;
        For B := 0 To B_FIRSTWONDER - 1 Do
          If CanBuildBld(K, B) And (BldValue(K, B) > Bv) Then Begin Bv := BldValue(K, B); Cst := B; End;
        If Cst >= 0 Then
        Begin
          C^[K].BuildK := BK_BLD; C^[K].BuildI := Cst; Best := K;
          C^[K].Prod := 0;
        End
        Else
        Begin
          C^[K].BuildK := BK_BLD; C^[K].BuildI := C^[K].QI[0]; C^[K].QK[0] := 0;
        End;
        { la production de la merveille est gardee pour plus tard }
        If Best = K Then Pl[P].Gold := Pl[P].Gold + V Div 2 Else C^[K].Prod := V;
      End;
  If Best >= 0 Then
  Begin
    Cst := BuyCost(Best);
    If (Cst > 0) And (Pl[P].Gold - Cst > 60 + Pl[P].NCity * 10) Then
    Begin
      Dec(Pl[P].Gold, Cst);
      C^[Best].Prod := BuildCost(Best, C^[Best].BuildK, C^[Best].BuildI);
      CompleteBuild(Best);
    End;
  End;
End;

Procedure AiTileBuy(P : LongInt);
Begin
End;

{ ---- tour d'une civilisation ---- }

Function AiTimeUp : Boolean;
Begin
  If Not AiOver Then
    If MsSince(AiT0) > AiBudget Then AiOver := True;
  AiTimeUp := AiOver;
End;

{ ==================================================================== }
{ Partie 15 bis : actions des personnages illustres, IA de la culture,  }
{ de la religion et du commerce, Congres mondial                        }
{ ==================================================================== }

Var
  RelFoundK : LongInt;                  { prophete qui attend le choix des croyances du joueur }
  GpMsg : String;                       { compte rendu de la derniere action }

{ amenagement d'un personnage illustre sur sa case }
Function GpImprove(K, Imp : LongInt) : Boolean;
Var I, P, J, D : LongInt;
Begin
  GpImprove := False;
  I := U^[K].Pos; P := U^[K].Own;
  If (T^[I].Owner - 1 <> P) Or Not IsLand(I) Or Impassable(I) Then
  Begin
    GpMsg := 'Il faut une case de votre territoire, hors des villes.';
    Exit;
  End;
  If (T^[I].Flags And TF_CITY) <> 0 Then
  Begin
    GpMsg := 'Impossible dans une ville : placez-vous sur une case voisine.';
    Exit;
  End;
  If (T^[I].Imp >= I_BARBCAMP) Then
  Begin
    GpMsg := 'Cette case porte d'#130'j'#133' un am'#130'nagement illustre.';
    Exit;
  End;
  If (T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat = F_MARSH) Then T^[I].Feat := F_NONE;
  T^[I].Imp := Imp; T^[I].Pill := 0; T^[I].WImp := 0; T^[I].WProg := 0;
  If Imp = I_CITADEL Then
    For D := 1 To 6 Do
    Begin
      J := RingTile(I, D);
      If (J >= 0) And (T^[J].Owner = 0) And (T^[I].City >= 0) Then SetTileOwner(J, T^[I].City);
    End;
  If T^[I].City >= 0 Then C^[T^[I].City].Dirty := 1;
  RecalcResources(P);
  GpMsg := ImpName[Imp] + ' construite.';
  GpImprove := True;
End;

{ ville du joueur P sur la case I ou voisine (-1 : aucune) }
Function CityNearTile(P, I : LongInt) : LongInt;
Var D, J, Cn : LongInt;
Begin
  CityNearTile := -1;
  For D := 0 To 6 Do
  Begin
    J := RingTile(I, D);
    If J < 0 Then Continue;
    If (T^[J].Flags And TF_CITY) <> 0 Then
    Begin
      Cn := T^[J].City;
      If (Cn >= 0) And ((P < 0) Or (C^[Cn].Own = P)) Then
      Begin
        CityNearTile := Cn;
        Exit;
      End;
    End;
  End;
End;

Procedure AiFoundRelig(P, Cn : LongInt);
Var N, K, Bf, Bo : LongInt;
Begin
  N := -1;
  If IsMajor(P) Then N := CivRel[Pl[P].Civ];
  If (N < 0) Or RelNameTaken(N) Then
    For K := 0 To NRELN - 1 Do
      If (N < 0) Or RelNameTaken(N) Then N := (K + P) Mod NRELN;
  Bf := FreeBelief(BL_FOUND, P * 2);
  Bo := FreeBelief(BL_FOLLOW, P * 3);
  If FoundRelig(P, Cn, N, Bf, Bo) >= 0 Then ;
End;

{ action A (1 ou 2) du personnage illustre K ; rend True si l'action a eu lieu }
Function GPAction(K, A : LongInt) : Boolean;
Var P, I, Ty, Cn, V, Q, R, Tk, J : LongInt; Ok : Boolean;
Begin
  Ok := False; GPAction := False;
  GpMsg := '';
  P := U^[K].Own; I := U^[K].Pos; Ty := U^[K].Cargo;
  Case Ty Of
    GP_SCI :
      If A = 1 Then Ok := GpImprove(K, I_ACADEMY)
      Else
      Begin
        Tk := Pl[P].CurTech;
        If Tk < 0 Then Begin GpMsg := 'Choisissez d''abord une recherche.'; Exit; End;
        V := MaxI(SpeedCost(150), Pl[P].Sci * 8);
        TechProg^[P * NTECH + Tk] := TechProg^[P * NTECH + Tk] + V;
        GpMsg := 'D'#130'couverte : +' + IStr(V) + ' points de recherche.';
        Ok := True;
      End;
    GP_ENG :
      If A = 1 Then Ok := GpImprove(K, I_MANUF)
      Else
      Begin
        Cn := CityNearTile(P, I);
        If Cn < 0 Then Begin GpMsg := 'Il faut '#136'tre dans une de vos villes ou '#133' c'#147't'#130'.'; Exit; End;
        V := SpeedCost(200 + 60 * Pl[P].Era);
        C^[Cn].Prod := C^[Cn].Prod + V;
        GpMsg := C^[Cn].Name + ' : +' + IStr(V) + ' production.';
        Ok := True;
      End;
    GP_MERC :
      If A = 1 Then Ok := GpImprove(K, I_CUSTOMS)
      Else
      Begin
        V := 150 + 60 * Pl[P].Era;
        Pl[P].Gold := Pl[P].Gold + V;
        Q := T^[I].Owner - 1;
        If (Q >= MAXCIV) And (Q < BARB) Then CsAddInf(Q, P, 40);
        GpMsg := 'Mission commerciale : +' + IStr(V) + ' or.';
        Ok := True;
      End;
    GP_ART, GP_WRIT, GP_MUS :
      If A = 1 Then
      Begin
        If PlaceGW(P, Ty - GP_ART) Then
        Begin
          GpMsg := 'Un chef-d''oeuvre rejoint vos collections (+2 culture, +2 tourisme).';
          Ok := True;
        End
        Else GpMsg := 'Aucun emplacement libre pour cette oeuvre (mus'#130'e, biblioth'#138'que, op'#130'ra...).';
      End
      Else
      Begin
        If Ty = GP_ART Then
        Begin
          V := 8 * (100 + PE(P, EF_GA)) Div 100;
          Pl[P].GATurns := Pl[P].GATurns + V;
          GpMsg := 'Un '#131'ge d''or de ' + IStr(V) + ' tours commence.';
        End
        Else If Ty = GP_WRIT Then
        Begin
          V := MaxI(SpeedCost(120), Pl[P].CultRate * 8);
          Pl3[P].CultPool := Pl3[P].CultPool + V;
          GpMsg := 'Trait'#130' politique : +' + IStr(V) + ' culture.';
        End
        Else
        Begin
          V := Pl3[P].Tour * 10 + 300;
          For Q := 0 To MAXCIV - 1 Do
            If (Q <> P) And (Pl[Q].Alive <> 0) And (Rel^[P, Q].Met <> 0) Then
              Pl3[P].TourAcc[Q] := Pl3[P].TourAcc[Q] + V;
          GpMsg := 'Tourn'#130'e de concerts : +' + IStr(V) + ' tourisme aupr'#138's de chaque civilisation.';
        End;
        Ok := True;
      End;
    GP_GEN :
      If A = 1 Then Ok := GpImprove(K, I_CITADEL)
      Else Begin GpMsg := 'Le g'#130'n'#130'ral inspire les troupes voisines.'; Exit; End;
    GP_ADM :
      If A = 1 Then
      Begin
        For J := 0 To NU - 1 Do
          If (U^[J].Alive <> 0) And (U^[J].Own = P) And UnitNaval(J) Then U^[J].HP := 100;
        GpMsg := 'Toute la flotte est r'#130'par'#130'e.';
        Ok := True;
      End
      Else Exit;
    GP_PROPH :
      Begin
        R := Pl3[P].FoundRel;
        If A = 1 Then
        Begin
          If (R < 0) And (NRelg < MaxRelig) Then
          Begin
            Cn := CityNearTile(P, I);
            If (Cn < 0) Or (C^[Cn].Pos <> I) Then
            Begin
              GpMsg := 'Le proph'#138'te doit se tenir dans une de vos villes.';
              Exit;
            End;
            If (P = HumanP) And (AutoAll = 0) And (TestMode = 0) Then
            Begin
              RelFoundK := K;
              Ev3Add(EV_RELFOUND, K);
              Exit;
            End;
            AiFoundRelig(P, Cn);
            GpMsg := 'Une religion est fond'#130'e.';
            Ok := True;
          End
          Else If (R >= 0) And (Relg[R].Enh = 0) Then
          Begin
            If (P = HumanP) And (AutoAll = 0) And (TestMode = 0) Then
            Begin
              RelFoundK := K;
              Ev3Add(EV_RELFOUND, K);
              Exit;
            End;
            EnhanceRelig(P, FreeBelief(BL_FOLLOW, P * 5 + 1), FreeBelief(BL_ENH, P));
            GpMsg := 'La religion est renforc'#130'e.';
            Ok := True;
          End
          Else Ok := GpImprove(K, I_HOLY);
        End
        Else
        Begin
          Cn := CityNearTile(-1, I);
          If R < 0 Then R := PlayerRel(P);
          If (Cn < 0) Or (R < 0) Then
          Begin
            GpMsg := 'Il faut une religion et une ville '#133' c'#147't'#130'.';
            Exit;
          End;
          U^[K].Cargo := R;
          SpreadAt(K, Cn);
          GpMsg := 'La foi se r'#130'pand.';
          Ok := True;
        End;
      End;
  End;
  If Ok And (U^[K].Alive <> 0) Then KillUnit(K);
  GPAction := Ok;
End;

{ ---- IA des unites de la phase 3 ---- }

{ case libre a cote de la ville Cn (pour un civil etranger) }
Function NextToCity(K, Cn : LongInt) : LongInt;
Var D, J, B, Bd : LongInt;
Begin
  If C^[Cn].Own = U^[K].Own Then Begin NextToCity := C^[Cn].Pos; Exit; End;
  B := -1; Bd := 999;
  For D := 1 To 6 Do
  Begin
    J := RingTile(C^[Cn].Pos, D);
    If (J < 0) Or Not IsLand(J) Or Impassable(J) Then Continue;
    If (T^[J].UC >= 0) And (T^[J].UC <> K) Then Continue;
    If (T^[J].UM >= 0) And (U^[T^[J].UM].Own <> U^[K].Own) Then Continue;
    If HexDist(U^[K].Pos, J) < Bd Then Begin Bd := HexDist(U^[K].Pos, J); B := J; End;
  End;
  NextToCity := B;
End;

Procedure AiTrader(K : LongInt);
Var P, Cn, B, Kd, Tg, J : LongInt;
Begin
  P := U^[K].Own;
  Inc(U^[K].Xp);
  Cn := -1;
  If (T^[U^[K].Pos].Flags And TF_CITY) <> 0 Then Cn := T^[U^[K].Pos].City;
  If (Cn >= 0) And (C^[Cn].Own = P) Then
  Begin
    TradeDests(K, Cn);
    If TdN > 0 Then
    Begin
      B := TdC[0];
      Kd := TR_GOLD;
      If C^[B].Own = P Then
      Begin
        If C^[B].Pop < 8 Then Kd := TR_FOOD Else Kd := TR_PROD;
      End;
      If OpenRoute(K, Cn, B, Kd) Then Exit;
    End;
  End;
  If U^[K].Xp > 12 Then
  Begin
    KillUnit(K);
    Exit;
  End;
  { une autre ville du joueur }
  Tg := -1;
  For J := 0 To NC - 1 Do
    If (C^[J].Alive <> 0) And (C^[J].Own = P) And (J <> Cn) Then
      If ((U^[K].Typ = U_CARAVAN) And (T^[C^[J].Pos].Area = T^[U^[K].Pos].Area)) Or ((U^[K].Typ = U_CARGO) And ((C^[J].Flags And CF_COAST) <> 0)) Then
        If (Tg < 0) Or ((J + U^[K].Id) Mod 5 = 0) Then Tg := J;
  If Tg >= 0 Then
  Begin
    If GotoTile(K, C^[Tg].Pos, 1500) Then ;
  End
  Else Fortify(K);
End;

Procedure AiMissionary(K : LongInt);
Var P, R, J, Best, Bd, D, Tg : LongInt;
Begin
  P := U^[K].Own; R := U^[K].Cargo;
  If (R < 0) Or (R >= NRELMAX) Or (Relg[R].Alive = 0) Then Begin KillUnit(K); Exit; End;
  Best := -1; Bd := 999;
  For J := 0 To NC - 1 Do
  Begin
    If (C^[J].Alive = 0) Or (CityRel(J) = R) Then Continue;
    If AtWar(P, C^[J].Own) Or (T^[C^[J].Pos].Area <> T^[U^[K].Pos].Area) Then Continue;
    D := HexDist(U^[K].Pos, C^[J].Pos);
    If C^[J].Own <> P Then D := D + 4;
    If (D < Bd) And (D < 18) Then Begin Bd := D; Best := J; End;
  End;
  If Best < 0 Then
  Begin
    Fortify(K);
    Exit;
  End;
  If HexDist(U^[K].Pos, C^[Best].Pos) <= 1 Then
  Begin
    SpreadAt(K, Best);
    Exit;
  End;
  Tg := NextToCity(K, Best);
  If Tg < 0 Then Begin Fortify(K); Exit; End;
  If GotoTile(K, Tg, 1500) Then ;
  If (U^[K].Alive <> 0) And (HexDist(U^[K].Pos, C^[Best].Pos) <= 1) And (U^[K].Mv > 0) Then SpreadAt(K, Best);
End;

Procedure AiInquisitor(K : LongInt);
Var P, R, J, Best : LongInt;
Begin
  P := U^[K].Own; R := U^[K].Cargo;
  Best := -1;
  For J := 0 To NC - 1 Do
    If (C^[J].Alive <> 0) And (C^[J].Own = P) And (C^[J].Rel < NRELMAX) And (C^[J].Rel <> R) And (T^[C^[J].Pos].Area = T^[U^[K].Pos].Area) Then
      If (Best < 0) Or (HexDist(U^[K].Pos, C^[J].Pos) < HexDist(U^[K].Pos, C^[Best].Pos)) Then Best := J;
  If Best < 0 Then Begin Fortify(K); Exit; End;
  If U^[K].Pos = C^[Best].Pos Then Begin PurgeAt(K, Best); Exit; End;
  If GotoTile(K, C^[Best].Pos, 1500) Then ;
  If (U^[K].Alive <> 0) And (U^[K].Pos = C^[Best].Pos) Then PurgeAt(K, Best);
End;

Procedure AiArcheo(K : LongInt);
Var P, I, Best, Bd, D, O : LongInt;
Begin
  P := U^[K].Own;
  If (T^[U^[K].Pos].Flags And TF_DIG) <> 0 Then Begin DigAt(K); Exit; End;
  Best := -1; Bd := 999;
  If DigLeft > 0 Then
    For I := 0 To MapN - 1 Do
      If (T^[I].Flags And TF_DIG) <> 0 Then
      Begin
        O := T^[I].Owner - 1;
        If (O >= 0) And (O <> P) Then Continue;
        If T^[I].Area <> T^[U^[K].Pos].Area Then Continue;
        D := HexDist(U^[K].Pos, I);
        If D < Bd Then Begin Bd := D; Best := I; End;
      End;
  If Best < 0 Then Begin KillUnit(K); Exit; End;
  If GotoTile(K, Best, 2500) Then ;
  If (U^[K].Alive <> 0) And (U^[K].Pos = Best) Then DigAt(K);
End;

{ case pour un amenagement illustre pres de la capitale }
Function GpSite(P : LongInt) : LongInt;
Var Cn, D, J, Best, Bv, V : LongInt;
Begin
  GpSite := -1;
  Cn := Pl[P].Capital;
  If (Cn < 0) Or (C^[Cn].Alive = 0) Then Exit;
  Best := -1; Bv := -999;
  For D := 1 To 18 Do
  Begin
    J := RingTile(C^[Cn].Pos, D);
    If (J < 0) Or (T^[J].Owner - 1 <> P) Or Not IsLand(J) Or Impassable(J) Then Continue;
    If ((T^[J].Flags And TF_CITY) <> 0) Or (T^[J].Imp >= I_BARBCAMP) Then Continue;
    If (T^[J].UC >= 0) And (U^[T^[J].UC].Typ <> U_GREAT) Then Continue;
    V := 10 - D;
    If T^[J].Res > 0 Then V := V - 8;
    If T^[J].Imp <> I_NONE Then V := V - 3;
    If V > Bv Then Begin Bv := V; Best := J; End;
  End;
  GpSite := Best;
End;

Procedure AiGreat(K : LongInt);
Var P, Ty, Tg, A, J, Best, Bd, Cn, R : LongInt;
Begin
  P := U^[K].Own; Ty := U^[K].Cargo;
  Inc(U^[K].Xp);
  A := 0;
  Case Ty Of
    GP_SCI : If Pl[P].Era >= 4 Then A := 2 Else A := 1;
    GP_ENG :
      Begin
        A := 1;
        Cn := Pl[P].Capital;
        If (Cn >= 0) And (C^[Cn].BuildK = BK_BLD) And ((BFlags[C^[Cn].BuildI] And BF_WORLD) <> 0) Then
        Begin
          If HexDist(U^[K].Pos, C^[Cn].Pos) <= 1 Then
          Begin
            If GPAction(K, 2) Then Exit;
          End
          Else
          Begin
            If GotoTile(K, C^[Cn].Pos, 1500) Then ;
            Exit;
          End;
        End;
      End;
    GP_MERC : If Pl[P].Era >= 5 Then A := 2 Else A := 1;
    GP_ART, GP_WRIT, GP_MUS :
      Begin
        If GwCity(P, Ty - GP_ART) >= 0 Then A := 1 Else If U^[K].Xp > 4 Then A := 2;
        If A = 0 Then Begin Fortify(K); Exit; End;
        If GPAction(K, A) Then Exit;
        If A = 1 Then If GPAction(K, 2) Then Exit;
        Fortify(K);
        Exit;
      End;
    GP_GEN, GP_ADM :
      Begin
        Best := -1; Bd := 999;
        For J := 0 To NU - 1 Do
          If (U^[J].Alive <> 0) And (U^[J].Own = P) And (UClass[U^[J].Typ] <> UC_CIVIL) And Not UnitNaval(J) And (T^[U^[J].Pos].Area = T^[U^[K].Pos].Area) Then
            If (HexDist(U^[K].Pos, U^[J].Pos) < Bd) And (U^[J].Role = AR_ARMY) Then
            Begin
              Bd := HexDist(U^[K].Pos, U^[J].Pos); Best := J;
            End;
        If (Ty = GP_ADM) And (U^[K].Xp Mod 20 = 19) Then If GPAction(K, 1) Then Exit;
        If (Best >= 0) And (Bd > 1) And (Ty = GP_GEN) And ((Turn + K) Mod 2 = 0) Then
        Begin
          If GotoTile(K, U^[Best].Pos, 1200) Then ;
        End
        Else Fortify(K);
        Exit;
      End;
    GP_PROPH :
      Begin
        R := Pl3[P].FoundRel;
        If ((R < 0) And (NRelg < MaxRelig)) Then
        Begin
          Cn := CityNearTile(P, U^[K].Pos);
          If (Cn >= 0) And (C^[Cn].Pos = U^[K].Pos) Then
          Begin
            If GPAction(K, 1) Then Exit;
          End;
          Cn := Pl[P].Capital;
          If Cn >= 0 Then If GotoTile(K, C^[Cn].Pos, 1500) Then ;
          If (U^[K].Alive <> 0) And (Cn >= 0) And (U^[K].Pos = C^[Cn].Pos) Then If GPAction(K, 1) Then ;
          Exit;
        End;
        If (R >= 0) And (Relg[R].Enh = 0) Then
        Begin
          If GPAction(K, 1) Then Exit;
        End;
        { propagation dans la ville la plus proche sans notre foi }
        R := PlayerRel(P);
        If R >= 0 Then
        Begin
          U^[K].Cargo := GP_PROPH;
          Best := -1; Bd := 999;
          For J := 0 To NC - 1 Do
            If (C^[J].Alive <> 0) And (CityRel(J) <> R) And Not AtWar(P, C^[J].Own) And (T^[C^[J].Pos].Area = T^[U^[K].Pos].Area) Then
              If HexDist(U^[K].Pos, C^[J].Pos) < Bd Then Begin Bd := HexDist(U^[K].Pos, C^[J].Pos); Best := J; End;
          If (Best >= 0) And (Bd <= 1) Then
          Begin
            If GPAction(K, 2) Then Exit;
          End;
          If (Best >= 0) And (Bd < 15) Then
          Begin
            Tg := NextToCity(K, Best);
            If Tg >= 0 Then If GotoTile(K, Tg, 1500) Then ;
            If (U^[K].Alive <> 0) And (HexDist(U^[K].Pos, C^[Best].Pos) <= 1) Then If GPAction(K, 2) Then ;
            Exit;
          End;
        End;
        A := 1;
      End;
  End;
  If A = 2 Then
  Begin
    If GPAction(K, 2) Then Exit;
    A := 1;
  End;
  { amenagement : aller sur la case choisie }
  Tg := GpSite(P);
  If Tg < 0 Then
  Begin
    If GPAction(K, 2) Then Exit;
    If U^[K].Xp > 30 Then KillUnit(K) Else Fortify(K);
    Exit;
  End;
  If U^[K].Pos <> Tg Then If GotoTile(K, Tg, 1500) Then ;
  If (U^[K].Alive <> 0) And (U^[K].Pos = Tg) Then
    If GPAction(K, 1) Then Exit;
End;

Procedure AiSpecial(K : LongInt);
Begin
  Case U^[K].Typ Of
    U_CARAVAN, U_CARGO : AiTrader(K);
    U_MISSION : AiMissionary(K);
    U_INQUIS : AiInquisitor(K);
    U_ARCHEO : AiArcheo(K);
    U_GREAT : AiGreat(K);
  End;
End;

{ ---- politiques : choix de l'IA ---- }

Function BrWant(P, B : LongInt) : LongInt;
Var Ag, Ex, Sc, Wo, V : LongInt;
Begin
  Ag := CivAI[Pl[P].Civ, 0]; Ex := CivAI[Pl[P].Civ, 1]; Sc := CivAI[Pl[P].Civ, 2]; Wo := CivAI[Pl[P].Civ, 3];
  V := 5;
  Case B Of
    BR_TRAD : V := 12 - Ex + Wo Div 2;
    BR_LIB : V := Ex + 2;
    BR_HON : V := Ag;
    BR_PIETY : Begin V := 3 + (10 - Sc) Div 3; If Pl3[P].FoundRel >= 0 Then V := V + 4; End;
    BR_PATRON : V := 4 + (10 - Ag) Div 3;
    BR_AESTH : V := Wo + 2;
    BR_COMM : V := 6;
    BR_EXPLO : V := 4;
    BR_RATIO : V := Sc + 2;
  End;
  BrWant := V;
End;

Function AiBestPolicy(P : LongInt) : LongInt;
Var N, B, V, Best, Bv, K : LongInt;
Begin
  Best := -1; Bv := -1000;
  For N := 0 To NPOL - 1 Do
  Begin
    If Not PolAvail(P, N) Then Continue;
    B := N Div NPB;
    V := BrWant(P, B) * 10 + BranchCount(P, B) * 7 + (7 - N Mod NPB);
    If (N Mod NPB = 0) And (BranchCount(P, B) = 0) Then V := V - 15;
    If V > Bv Then Begin Bv := V; Best := N; End;
  End;
  If Pl3[P].Ideo >= 0 Then
    For K := 0 To NTEN - 1 Do
      If TenAvail(P, K) Then
      Begin
        V := 95 + (3 - TenLvl[K]) * 6 + (K * 7 + P) Mod 5;
        If V > Bv Then Begin Bv := V; Best := 1000 + K; End;
      End;
  AiBestPolicy := Best;
End;

Function AiIdeoPick(P : LongInt) : LongInt;
Var Ag, Sc, Wo : LongInt;
Begin
  Ag := CivAI[Pl[P].Civ, 0]; Sc := CivAI[Pl[P].Civ, 2]; Wo := CivAI[Pl[P].Civ, 3];
  If Ag >= 8 Then AiIdeoPick := 2
  Else If (Sc >= 7) Or (Wo >= 7) Then AiIdeoPick := 0
  Else AiIdeoPick := 1;
End;

Function CountType3(P, Ty : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And (U^[K].Typ = Ty) Then Inc(N);
  CountType3 := N;
End;

Procedure AiPhase3(P : LongInt);
Var N, Tries, B, R, Cn, Best, K : LongInt;
Begin
  If Not IsMajor(P) Then Exit;
  If IdeoReady(P) Then ChooseIdeo(P, AiIdeoPick(P));
  Tries := 0;
  While (Pl3[P].CultPool >= PolicyCostOf(P)) And (Tries < 2) Do
  Begin
    Inc(Tries);
    N := AiBestPolicy(P);
    If N < 0 Then Break;
    If N >= 1000 Then AdoptTenet(P, N - 1000, True) Else AdoptPolicy(P, N, True);
  End;
  { pantheon }
  If (Pl3[P].Pantheon < 0) And (Pl[P].Faith >= PantCost) Then
  Begin
    B := FreeBelief(BL_PANTH, Pl[P].Civ * 3 + P);
    If B >= 0 Then AdoptPantheon(P, B);
  End;
  { achats avec la foi (une manche sur trois) }
  R := PlayerRel(P);
  If (R >= 0) And (Turn Mod 3 = P Mod 3) Then
  Begin
    { inquisiteur si une de nos villes a change de foi }
    If Pl3[P].FoundRel = R Then
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].Rel < NRELMAX) And (C^[K].Rel <> R) Then
          If (CountType3(P, U_INQUIS) = 0) And (Pl[P].Faith >= FaithUnitCost(P, U_INQUIS)) Then
          Begin
            Cn := Pl[P].Capital;
            If (Cn >= 0) And (CityRel(Cn) = R) Then If FaithBuy(Cn, U_INQUIS) >= 0 Then ;
            Break;
          End;
    If (Pl[P].Faith >= FaithUnitCost(P, U_MISSION)) And (CountType3(P, U_MISSION) < 2 + Ord(Pl3[P].FoundRel >= 0)) Then
    Begin
      Best := -1;
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And (C^[K].Own = P) And (CityRel(K) = R) Then
          If (Best < 0) Or (C^[K].Pop > C^[Best].Pop) Then Best := K;
      If Best >= 0 Then If FaithBuy(Best, U_MISSION) >= 0 Then ;
    End;
  End;
  { la foi sans religion possible : un age d'or }
  If (R < 0) And (NRelg >= MaxRelig) And (Pl[P].Faith > SpeedCost(600)) Then
  Begin
    Pl[P].Faith := Pl[P].Faith - SpeedCost(600);
    Pl[P].GATurns := Pl[P].GATurns + 5;
  End;
End;

{ ---- Congres mondial ---- }

Function CgDelegates(P : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 1 + AlliedCS(P);
  If CgOn <> 0 Then
  Begin
    If P = CgHost Then N := N + 2;
    If Pl[P].Era >= 5 Then Inc(N);
    If Pl[P].Era >= 7 Then Inc(N);
    If CountWorldWonders(P) >= 6 Then Inc(N);
  End;
  CgDelegates := N;
End;

{ interet de la resolution R (argument Ar) pour P : positif = favorable }
Function CgValue(P, R, Ar : LongInt) : LongInt;
Var V, Sc, Q, M, N : LongInt;
Begin
  Sc := CivAI[Pl[P].Civ, 2];
  V := 0;
  Case R Of
    CG_ARTS : Begin V := 2 + GwTotal(P) Div 2; If P = CgHost Then V := V + 3; End;
    CG_SCIENCE : V := Sc - 3;
    CG_GAMES : Begin V := 2; If Pl[P].Happy < 0 Then V := V + 4; If P = CgHost Then V := V + 3; End;
    CG_HERIT : V := CountWorldWonders(P) - 2;
    CG_CURRENCY : Begin V := -1; For Q := 0 To NTrd - 1 Do If (Trd[Q].Alive <> 0) And (Trd[Q].Own = P) Then Inc(V); End;
    CG_EMBARGO :
      If Ar = P Then V := -20
      Else If (Ar >= 0) And (Ar < MAXCIV) Then
      Begin
        If AtWar(P, Ar) Then V := 8
        Else If Opinion(P, Ar) < -20 Then V := 4
        Else V := -3;
        If RouteBetween(P, Ar) Then V := V - 4;
      End;
    CG_BANLUX :
      If (Ar > 0) And (Ar < NRES) Then
      Begin
        If ResHave[P, Ar] > 0 Then V := -8 Else V := 3;
      End;
    CG_NONPROLIF :
      Begin
        M := 0; N := 0;
        For Q := 0 To MAXCIV - 1 Do
          If Pl[Q].Alive <> 0 Then Begin M := M + Pl[Q].AiMil; Inc(N); End;
        If Pl[P].AiMil * MaxI(1, N) < M Then V := 5 Else V := -5;
        If CivAI[Pl[P].Civ, 0] >= 8 Then V := V - 4;
      End;
  End;
  CgValue := V;
End;

{ proposition de P : R + 1 (adopter) ou -(R + 1) (abroger) ; argument dans CgArg }
Function CgPropose(P : LongInt) : LongInt;
Var R, V, Bv, Best, Ar, BestA, Q, L : LongInt;
Begin
  Best := 0; Bv := 1; BestA := 0;
  For R := 0 To NCGR - 1 Do
  Begin
    Ar := 0;
    If CgHas(R) Then
    Begin
      If R = CG_EMBARGO Then Ar := CgEmb;
      If R = CG_BANLUX Then Ar := CgLux;
      V := -CgValue(P, R, Ar);
      If V > Bv Then Begin Bv := V; Best := -(R + 1); BestA := Ar; End;
      Continue;
    End;
    If R = CG_EMBARGO Then
    Begin
      Ar := -1; V := -999;
      For Q := 0 To MAXCIV - 1 Do
        If (Q <> P) And (Pl[Q].Alive <> 0) And (CgValue(P, R, Q) > V) Then Begin V := CgValue(P, R, Q); Ar := Q; End;
      If Ar < 0 Then Continue;
    End
    Else If R = CG_BANLUX Then
    Begin
      Ar := 0;
      For L := 1 To NRES - 1 Do
        If (ResKind[L] = RK_LUX) And (ResHave[P, L] = 0) And (Ar = 0) Then
          For Q := 0 To MAXCIV - 1 Do
            If (Q <> P) And (Pl[Q].Alive <> 0) And (ResHave[Q, L] > 0) Then Ar := L;
      If Ar = 0 Then Continue;
      V := CgValue(P, R, Ar);
    End
    Else V := CgValue(P, R, 0);
    If V > Bv Then Begin Bv := V; Best := R + 1; BestA := Ar; End;
  End;
  CgArg := BestA;
  CgPropose := Best;
End;

Function CgPropText(Pr, Ar : LongInt) : String;
Var S : String; R : LongInt;
Begin
  R := AbsI(Pr) - 1;
  If (R < 0) Or (R >= NCGR) Then Begin CgPropText := '(aucune)'; Exit; End;
  S := CgName[R];
  If (R = CG_EMBARGO) And (Ar >= 0) And (Ar < MAXPL) Then S := S + ' contre ' + PlName(Ar);
  If (R = CG_BANLUX) And (Ar > 0) And (Ar < NRES) Then S := S + ' : ' + ResName[Ar];
  If Pr < 0 Then S := 'Abroger : ' + S;
  CgPropText := S;
End;

Var CgYes, CgNo, CgLast : LongInt;

{ vote de la session : HV = vote du joueur humain (1 oui, -1 non, 0 abstention) }
Procedure CgSession(HV : LongInt);
Var P, D, V, R, Ar, Best : LongInt;
Begin
  CgPend := 0;
  R := AbsI(CgProp) - 1; Ar := CgArg;
  CgYes := 0; CgNo := 0;
  If (R >= 0) And (R < NCGR) Then
  Begin
    For P := 0 To MAXCIV - 1 Do
    Begin
      If Pl[P].Alive = 0 Then Continue;
      D := CgDelegates(P);
      If (P = HumanP) And (AutoAll = 0) And (TestMode = 0) Then V := HV
      Else
      Begin
        V := CgValue(P, R, Ar);
        If CgProp < 0 Then V := -V;
        If (CgHost >= 0) And (CgHost <> P) Then V := V + Opinion(P, CgHost) Div 25;
        If V > 1 Then V := 1 Else If V < -1 Then V := -1 Else V := 0;
      End;
      If V > 0 Then CgYes := CgYes + D Else If V < 0 Then CgNo := CgNo + D;
    End;
    CgLast := CgProp;
    If CgYes > CgNo Then
    Begin
      If CgProp > 0 Then
      Begin
        CgRes := CgRes Or (1 Shl R);
        If R = CG_EMBARGO Then CgEmb := Ar;
        If R = CG_BANLUX Then CgLux := Ar;
      End
      Else CgRes := CgRes And Not (1 Shl R);
      Note(-1, 'Congr'#138's mondial : adopt'#130'e (' + IStr(CgYes) + ' contre ' + IStr(CgNo) + ') - ' + CgPropText(CgProp, Ar) + '.');
    End
    Else Note(-1, 'Congr'#138's mondial : rejet'#130'e (' + IStr(CgYes) + ' contre ' + IStr(CgNo) + ') - ' + CgPropText(CgProp, Ar) + '.');
  End;
  Inc(CgSess);
  { nouvel hote : la civilisation qui a le plus de delegues }
  Best := CgHost;
  For P := 0 To MAXCIV - 1 Do
    If (Pl[P].Alive <> 0) And ((Best < 0) Or (Pl[Best].Alive = 0) Or (CgDelegates(P) > CgDelegates(Best) + 1)) Then Best := P;
  CgHost := Best;
  CgNext := Turn + SpeedCost(25);
  For P := 0 To MAXCIV - 1 Do
    If Pl[P].Alive <> 0 Then CalcHappiness(P);
End;

Procedure CgRound;
Var P, Q, N, M : LongInt;
Begin
  If CgPend <> 0 Then Exit;
  If CgOn = 0 Then
  Begin
    For P := 0 To MAXCIV - 1 Do
    Begin
      If (Pl[P].Alive = 0) Or (Pl[P].Era < 3) Then Continue;
      N := 0; M := 0;
      For Q := 0 To MAXCIV - 1 Do
        If (Q <> P) And (Pl[Q].Alive <> 0) Then
        Begin
          Inc(M);
          If Rel^[P, Q].Met <> 0 Then Inc(N);
        End;
      If (N * 2 >= M) Or (Pl[P].Era >= 4) Then
      Begin
        CgOn := 1; CgHost := P; CgFounder := P;
        CgNext := Turn + SpeedCost(15);
        Note(-1, 'Le Congr'#138's mondial est fond'#130' ; ' + PlName(P) + ' en est l''h'#147'te.');
        If HumanP >= 0 Then Ev3Add(EV_CGFOUND, 0);
        Exit;
      End;
    End;
    Exit;
  End;
  If Turn < CgNext Then Exit;
  If (CgHost < 0) Or (Pl[CgHost].Alive = 0) Then
  Begin
    For P := MAXCIV - 1 DownTo 0 Do
      If Pl[P].Alive <> 0 Then CgHost := P;
  End;
  CgProp := CgPropose(CgHost);
  If CgProp = 0 Then
  Begin
    { l'hote n'a rien a proposer : une autre civilisation propose }
    For P := 0 To MAXCIV - 1 Do
      If (CgProp = 0) And (Pl[P].Alive <> 0) And (P <> CgHost) Then CgProp := CgPropose(P);
  End;
  If CgProp = 0 Then
  Begin
    CgNext := Turn + SpeedCost(25);
    Exit;
  End;
  If (HumanP >= 0) And (Pl[HumanP].Alive <> 0) And (AutoAll = 0) And (TestMode = 0) Then
  Begin
    CgPend := 1;
    Ev3Add(EV_VOTE, 0);
    Exit;
  End;
  CgSession(0);
End;
Procedure AiTurn(P : LongInt);
Var K, N, Cn : LongInt;
Begin
  AiP := P; AiT0 := NowMs; AiOver := False;
  Pl[P].AiMil := MilStrength(P);
  AiMaps(P);
  AiDiplo(P);
  AiJobs(P);
  AiGarrison(P);
  AiOps(P);
  AiCityGold(P);
  AiTrim(P);
  { production des villes sans ordre }
  For Cn := 0 To NC - 1 Do
    If (C^[Cn].Alive <> 0) And (C^[Cn].Own = P) Then
    Begin
      If (C^[Cn].BuildK = BK_NONE) Or (C^[Cn].BuildK >= BK_WEALTH) And (Turn Mod 5 = 0) Then AiProduction(Cn);
    End;
  If Pl[P].CurTech < 0 Then ChooseTech(P);
  N := 0;
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (U^[K].Own <> P) Then Continue;
    Inc(N);
    If (N And 7) = 0 Then If AiTimeUp Then;
    If AiOver Then
    Begin
      Inc(Pl[P].AiSkipped); Inc(StatSkip);
      Continue;
    End;
    If (U^[K].Flags And UFL_PROMO) <> 0 Then AutoPromo(K);
    If U^[K].Typ = U_SETTLER Then AiSettler(K)
    Else If (U^[K].Typ = U_WORKER) Or (U^[K].Typ = U_WORKBOAT) Then AiWorker(K)
    Else If (U^[K].Typ >= U_CARAVAN) And (U^[K].Typ <= U_GREAT) Then AiSpecial(K)
    Else If UClass[U^[K].Typ] = UC_CIVIL Then Fortify(K)
    Else If UnitNaval(K) Then AiNaval(K)
    Else If U^[K].Role = AR_DEFEND Then AiDefender(K)
    Else If (U^[K].Role = AR_ARMY) And (U^[K].Op >= 0) Then AiArmyUnit(K)
    Else If U^[K].Role = AR_EXPLORE Then
    Begin
      If AiAttack(K, 40) Then Else If U^[K].Alive <> 0 Then AiExplore(K);
      If (U^[K].Alive <> 0) And (Turn > 60) And (UClass[U^[K].Typ] <> UC_RECON) Then U^[K].Role := AR_NONE;
    End
    Else AiFreeUnit(K);
  End;
  N := MsSince(AiT0);
  Pl[P].AiTimeMs := Pl[P].AiTimeMs + N;
  StatAiMs[P] := StatAiMs[P] + N;
End;

{ ---- barbares ---- }

{ type d'unite barbare selon l'epoque la plus avancee des civilisations }
{ ---- barbares actifs (phase 3) ----
  BarbEra : ere la plus avancee des civilisations (les campements et les
  troupes suivent les epoques). BarbShipType : navire pirate de l'ere.
  BarbCoast : case d'eau de mer voisine d'un campement cotier. BarbRaid :
  un barbare sur une case amenagee d'une civilisation la pille et vole un
  peu d'or. }
Function BarbEra : LongInt;
Var E, P : LongInt;
Begin
  E := 0;
  For P := 0 To MAXCIV - 1 Do
    If (Pl[P].Alive <> 0) And (Pl[P].Era > E) Then E := Pl[P].Era;
  BarbEra := E;
End;

Function BarbShipType : LongInt;
Var E : LongInt;
Begin
  E := BarbEra;
  If E <= 1 Then BarbShipType := U_TRIREME
  Else If E = 2 Then BarbShipType := U_GALLEY
  Else If E = 3 Then BarbShipType := U_GALLEASS
  Else If E = 4 Then BarbShipType := U_FRIGATE
  Else BarbShipType := U_IRONCLAD;
End;

Function BarbCoast(I : LongInt) : LongInt;
Var D, N : LongInt;
Begin
  BarbCoast := -1;
  For D := 0 To 5 Do
  Begin
    N := Nb(I, D);
    If (N >= 0) And (T^[N].Ter = T_COAST) And (T^[N].UM < 0) And (T^[N].UC < 0) Then
    Begin
      BarbCoast := N;
      Exit;
    End;
  End;
End;

Procedure BarbRaid(K : LongInt);
Var I, O, V : LongInt;
Begin
  I := U^[K].Pos;
  If (T^[I].Imp <= I_NONE) Or (T^[I].Imp = I_BARBCAMP) Or (T^[I].Imp = I_RUINS) Then Exit;
  If (T^[I].Owner = 0) Or ((T^[I].Pill And 1) <> 0) Or ((T^[I].Flags And TF_CITY) <> 0) Then Exit;
  O := T^[I].Owner - 1;
  If (O < 0) Or (O >= BARB) Then Exit;
  T^[I].Pill := T^[I].Pill Or 1;
  V := MinI(Pl[O].Gold, 5 + 3 * BarbEra);
  Pl[O].Gold := Pl[O].Gold - V;
  Inc(StatRaid);
  If O = HumanP Then NoteAt(O, I, 'Des barbares pillent un am'#130'nagement (-' + IStr(V) + ' or).');
End;

Function BarbUnitType : LongInt;
Var E, P : LongInt;
Begin
  E := 0;
  For P := 0 To MAXCIV - 1 Do
    If (Pl[P].Alive <> 0) And (Pl[P].Era > E) Then E := Pl[P].Era;
  Case E Of
    0 : If Rnd(3) = 0 Then BarbUnitType := U_ARCHER Else BarbUnitType := U_WARRIOR;
    1 : If Rnd(3) = 0 Then BarbUnitType := U_HORSE Else BarbUnitType := U_SPEAR;
    2 : If Rnd(3) = 0 Then BarbUnitType := U_XBOW Else BarbUnitType := U_SWORD;
    3 : If Rnd(3) = 0 Then BarbUnitType := U_KNIGHT Else BarbUnitType := U_PIKE;
    4 : If Rnd(3) = 0 Then BarbUnitType := U_LANCER Else BarbUnitType := U_MUSKET;
    5 : If Rnd(3) = 0 Then BarbUnitType := U_CAVALRY Else BarbUnitType := U_RIFLE;
  Else If Rnd(3) = 0 Then BarbUnitType := U_MG Else BarbUnitType := U_INFANTRY;
  End;
End;

Procedure BarbSpawnCamp;
Var Tr, I, J, P, Ok, Camps, Lim : LongInt;
Begin
  Camps := 0;
  For I := 0 To MapN - 1 Do
    If T^[I].Imp = I_BARBCAMP Then Inc(Camps);
  Lim := MapN Div 350 + 2;
  If Camps >= Lim Then Exit;
  For Tr := 0 To 40 Do
  Begin
    I := Rnd(MapN);
    If Not IsLand(I) Or Impassable(I) Or (T^[I].Owner <> 0) Or (T^[I].Imp <> I_NONE) Then Continue;
    If (T^[I].UM >= 0) Or (T^[I].UC >= 0) Or (T^[I].Res > 0) Then Continue;
    Ok := 1;
    For P := 0 To MAXCIV - 1 Do
      If (Pl[P].Alive <> 0) And Visible(P, I) Then Ok := 0;
    If Ok = 0 Then Continue;
    For J := 0 To 36 Do
    Begin
      P := RingTile(I, J);
      If (P >= 0) And (((T^[P].Flags And TF_CITY) <> 0) Or (T^[P].Imp = I_BARBCAMP)) Then Ok := 0;
    End;
    If Ok = 0 Then Continue;
    T^[I].Imp := I_BARBCAMP;
    If NewUnit(BarbUnitType, BARB, I) >= 0 Then ;
    Exit;
  End;
End;

Procedure BarbTurn;
Var K, I, J, N, Cnt, B, Bd, D, Tg, Bu, Ty : LongInt;
Begin
  If BarbOn = 0 Then Exit;
  If (Turn >= 8) And (Turn Mod 5 = 0) Then BarbSpawnCamp;
  { les campements forment des unites }
  Bu := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = BARB) Then Inc(Bu);
  If (Turn Mod 7 = 3) And (Bu < MapN Div 120 + 6) Then
    For I := 0 To MapN - 1 Do
      If (T^[I].Imp = I_BARBCAMP) And (Rnd(2) = 0) Then
      Begin
        Ty := BarbUnitType;
        If T^[I].UM < 0 Then B := I Else B := SpawnTile(I, Ty);
        If B >= 0 Then If NewUnit(Ty, BARB, B) >= 0 Then ;
        { campement cotier : navire pirate de temps en temps }
        If (BarbEra >= 1) And (Rnd(3) = 0) Then
        Begin
          B := BarbCoast(I);
          If B >= 0 Then
            If NewUnit(BarbShipType, BARB, B) >= 0 Then Inc(StatBShip);
        End;
      End;
  UnitsTurn(BARB);
  For K := 0 To NU - 1 Do
  Begin
    If (U^[K].Alive = 0) Or (U^[K].Own <> BARB) Then Continue;
    I := U^[K].Pos;
    { le gardien du campement reste }
    If (T^[I].Imp = I_BARBCAMP) Then
    Begin
      Cnt := 0;
      For J := 1 To 6 Do
      Begin
        N := RingTile(I, J);
        If (N >= 0) And (T^[N].UM >= 0) And (U^[T^[N].UM].Own = BARB) Then Inc(Cnt);
      End;
      If (Cnt = 0) And (U^[K].Id Mod 2 = 0) Then
      Begin
        If AiAttack(K, 30) Then;
        Continue;
      End;
    End;
    If AiAttack(K, -20) Then Continue;
    If U^[K].Alive = 0 Then Continue;
    { raid : pille l'amenagement sur lequel il se trouve }
    If Not UnitNaval(K) Then BarbRaid(K);
    { cible : ville ou unite la plus proche (rayon 3), sinon errance }
    Tg := -1; Bd := 99;
    For J := 7 To 36 Do
    Begin
      N := RingTile(I, J);
      If N < 0 Then Continue;
      If (((T^[N].Flags And TF_CITY) <> 0) Or (T^[N].UM >= 0) Or (T^[N].UC >= 0)) And (T^[N].Owner <> BARB + 1) Then
      Begin
        B := T^[N].UM;
        If (B >= 0) And (U^[B].Own = BARB) Then Continue;
        D := HexDist(I, N);
        If D < Bd Then Begin Bd := D; Tg := N; End;
      End;
    End;
    If Tg >= 0 Then
    Begin
      If FindPath(K, Tg, 200, True) >= 0 Then
      Begin
        If U^[K].PLen > 0 Then Dec(U^[K].PLen);
        If FollowPath(K) < 0 Then ;
      End;
      If U^[K].Alive <> 0 Then If AiAttack(K, -20) Then ;
    End
    Else
    Begin
      D := Rnd(6);
      N := Nb(I, D);
      { les navires pirates restent sur l'eau, les troupes a terre }
      If (N >= 0) And (IsWater(N) = UnitNaval(K)) Then If StepUnit(K, N) Then ;
    End;
  End;
End;

{ ---- cites-etats ---- }

Procedure CsTurn(P : LongInt);
Begin
  AiTurn(P);
End;

{ ==================================================================== }
{ Partie 16 : deroulement de la partie (manches, victoire)              }
{ ==================================================================== }
{ Une manche : chaque civilisation (dans l'ordre), puis les cites-etats,
  puis les barbares. Pour le joueur humain (joueur 0) : son economie au
  debut de sa manche, puis il joue ; "Fin du tour" lance les autres,
  traites par tranches sous WM_TIMER (RoundStep), avec une banniere. }

Var
  RoundP : LongInt;                     { prochain joueur a traiter dans la manche, -1 : manche finie }
  TurnT0 : LongInt;

Procedure CheckElimination;
Var P, K, Has : LongInt;
Begin
  For P := 0 To MAXCIV + MAXCS - 1 Do
  Begin
    If (Pl[P].Alive = 0) Or (Pl[P].NCity > 0) Then Continue;
    Has := 0;
    For K := 0 To NU - 1 Do
      If (U^[K].Alive <> 0) And (U^[K].Own = P) And (U^[K].Typ = U_SETTLER) Then Has := 1;
    If (Has = 0) And (Turn > 2) Then
    Begin
      Eliminate(P);
      If P = HumanP Then
      Begin
        GameOver := 1; Winner := -1; WinKind := 0;
      End;
    End;
  End;
End;

{ ---- victoires ----
  Cinq facons de gagner : domination (seule civilisation a garder sa
  capitale d'origine), science (programme spatial puis les quatre pieces
  du vaisseau dans la capitale), culture (culture accumulee superieure au
  seuil, un quart de plus que celle de la suivante, et au moins cinq
  merveilles du monde), diplomatie (Congres mondial, ouvert des qu'une
  civilisation connait la Mondialisation : un vote tous les 10 tours ; une
  voix par civilisation, plus une par cite-Etat alliee ; les amis declares
  et les allies d'un candidat mieux place lui donnent leurs voix ; il faut
  la majorite absolue) et score (le plus haut score en 2050). }

Const
  WK_ELIM = 0; WK_DOM = 1; WK_SCI = 2; WK_CULT = 3; WK_DIPLO = 4; WK_SCORE = 5;
  WinName : Array[0..5] Of String[24] = ('', 'Domination', 'Science', 'Culture', 'Diplomatie', 'Score');

Var
  VoteV : Array[0..MAXCIV - 1] Of SmallInt;  { voix du dernier vote }
  VoteNeed, VoteTop, VoteTurn, VoteCount, WinTurn : LongInt;

Function ShipParts(P : LongInt) : LongInt;
Var K, N, Cn : LongInt;
Begin
  N := 0;
  Cn := Pl[P].Capital;
  If (Cn >= 0) And (C^[Cn].Alive <> 0) And (C^[Cn].Own = P) Then
    For K := 0 To NSHIP - 1 Do
      If C^[Cn].B[B_SHIP1 + K] <> 0 Then Inc(N);
  ShipParts := N;
End;

Function CultNeed : LongInt;
Begin
  CultNeed := 6000 + NCivs * 250;
End;

{ culture de la deuxieme civilisation (pour la victoire culturelle de P) }
Function CultSecond(P : LongInt) : LongInt;
Var Q, B : LongInt;
Begin
  B := 0;
  For Q := 0 To MAXCIV - 1 Do
    If (Q <> P) And (Pl[Q].Alive <> 0) And (Pl[Q].Cult > B) Then B := Pl[Q].Cult;
  CultSecond := B;
End;

Function CongressOpen : Boolean;
Var P : LongInt;
Begin
  CongressOpen := False;
  For P := 0 To MAXCIV - 1 Do
    If (Pl[P].Alive <> 0) And HasTech(P, TK_MOND) Then CongressOpen := True;
End;

{ delegues d'une civilisation : une voix + une par cite-Etat alliee }
Function Delegates(P : LongInt) : LongInt;
Var Q, N : LongInt;
Begin
  N := 1;
  For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[Q].Alive <> 0) And (Pl[Q].Ally = P) Then Inc(N);
  If N < 0 Then N := 0;
  Delegates := CgDelegates(P);
End;

{ vote du Congres mondial ; rend le vainqueur ou -1 }
Function CongressVote : LongInt;
Var P, Q, Top, Tot, B : LongInt;
  Base : Array[0..MAXCIV - 1] Of LongInt;
Begin
  CongressVote := -1;
  Top := -1; Tot := 0;
  For P := 0 To MAXCIV - 1 Do
  Begin
    Base[P] := 0; VoteV[P] := 0;
    If Pl[P].Alive = 0 Then Continue;
    Base[P] := Delegates(P);
    Tot := Tot + Base[P];
    If (Top < 0) Or (Base[P] > Base[Top]) Then Top := P;
  End;
  For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Pl[Q].Alive <> 0) And (Pl[Q].Ally < 0) Then Inc(Tot);   { cite sans allie : abstention }
  If Top < 0 Then Exit;
  For P := 0 To MAXCIV - 1 Do
  Begin
    If Base[P] = 0 Then Continue;
    B := P;
    { un ami ou un allie mieux place recoit nos voix (l'humain vote pour lui) }
    If (P <> Top) And ((P <> HumanP) Or (AutoAll <> 0)) And (Base[Top] > Base[P]) Then
      If (Rel^[P, Top].FriendT > 0) Or (Rel^[P, Top].DefT > 0) Or (Opinion(P, Top) >= 40) Then B := Top;
    VoteV[B] := VoteV[B] + Base[P];
  End;
  VoteNeed := Tot Div 2 + 1;
  VoteTop := Top; VoteTurn := Turn; Inc(VoteCount);
  If VoteV[Top] >= VoteNeed Then CongressVote := Top;
End;

{ voix necessaires (estimation avant le premier vote) }
Function VoteNeedNow : LongInt;
Var Q, T2 : LongInt;
Begin
  If VoteNeed > 0 Then Begin VoteNeedNow := VoteNeed; Exit; End;
  T2 := 0;
  For Q := 0 To MAXCIV + MAXCS - 1 Do
    If Pl[Q].Alive <> 0 Then Inc(T2);
  VoteNeedNow := T2 Div 2 + 1;
End;

Procedure Win(P, Kind : LongInt);
Begin
  GameOver := 1; Winner := P; WinKind := Kind; WinTurn := Turn;
  Case Kind Of
    WK_SCI : Note(-1, PlName(P) + ' lance son vaisseau spatial : victoire scientifique !');
    WK_CULT : Note(-1, 'La culture de ' + PlName(P) + ' rayonne sur le monde : victoire culturelle !');
    WK_DIPLO : Note(-1, PlName(P) + ' est '#130'lu(e) '#133' la t'#136'te du Congr'#138's mondial : victoire diplomatique !');
  End;
End;

Procedure CheckVictory;
Var P, K, N, Best, Bv, Own, Caps : LongInt;
Begin
  If GameOver <> 0 Then Exit;
  { science, culture }
  For P := 0 To MAXCIV - 1 Do
  Begin
    If Pl[P].Alive = 0 Then Continue;
    If ShipParts(P) >= NSHIP Then
    Begin
      Win(P, WK_SCI);
      Exit;
    End;
    If (Turn > 100) And CultDominant(P) Then
    Begin
      Win(P, WK_CULT);
      Exit;
    End;
  End;
  { diplomatie : vote tous les 10 tours }
  If (Turn Mod 10 = 0) And CongressOpen Then
  Begin
    P := CongressVote;
    If (HumanP >= 0) And (Pl[HumanP].Alive <> 0) And (P < 0) Then
      Note(HumanP, 'Congr'#138's mondial : ' + PlName(VoteTop) + ' obtient ' + IStr(VoteV[VoteTop]) + ' voix sur ' + IStr(VoteNeed) + ' n'#130'cessaires.');
    If P >= 0 Then
    Begin
      Win(P, WK_DIPLO);
      Exit;
    End;
  End;
  { domination : une seule civilisation garde sa capitale d'origine }
  N := 0; Best := -1;
  For P := 0 To MAXCIV - 1 Do
    If Pl[P].Alive <> 0 Then
    Begin
      Caps := 0;
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And ((C^[K].Flags And CF_ORIGCAP) <> 0) And (C^[K].OrigOwn < MAXCIV) And (C^[K].Own = P) Then Inc(Caps);
      If Caps > 0 Then Begin Inc(N); Best := P; End;
    End;
  If (N = 1) And (NCivs > 1) Then
  Begin
    Own := 0;
    For K := 0 To NC - 1 Do
      If (C^[K].Alive <> 0) And ((C^[K].Flags And CF_ORIGCAP) <> 0) And (C^[K].OrigOwn < MAXCIV) Then
        If C^[K].Own = Best Then Inc(Own);
    Win(Best, WK_DOM);
    Note(-1, PlName(Best) + ' remporte une victoire par domination !');
    Exit;
  End;
  If Turn >= MaxTurn Then
  Begin
    Best := -1; Bv := -1;
    For P := 0 To MAXCIV - 1 Do
      If Pl[P].Alive <> 0 Then
      Begin
        CalcScore(P);
        If Pl[P].Score > Bv Then Begin Bv := Pl[P].Score; Best := P; End;
      End;
    Win(Best, WK_SCORE);
    Note(-1, 'Fin de la partie : ' + PlName(Best) + ' l''emporte aux points.');
  End;
End;

{ tour d'un joueur (economie, unites, IA) }
Procedure PlayerTurn(P : LongInt);
Begin
  If Pl[P].Alive = 0 Then Exit;
  EconomyTurn(P);
  If Pl[P].Alive = 0 Then Exit;
  UnitsTurn(P);
  If (P <> HumanP) Or (AutoAll <> 0) Then
  Begin
    If P < MAXCIV Then AiTurn(P) Else CsTurn(P);
  End;
End;

Procedure EndRound;
Var P : LongInt;
Begin
  BarbTurn;
  CheckElimination;
  DipRound;
  Phase3Round;
  For P := 0 To MAXPL - 1 Do
    If Pl[P].Alive <> 0 Then Pl[P].NUnit := Pl[P].NUnit;
  Inc(Turn);
  CheckVictory;
End;

{ manche complete sans joueur humain (essais, mode automatique) }
Procedure FullRound;
Var P : LongInt;
Begin
  For P := 0 To MAXCIV + MAXCS - 1 Do
    If Pl[P].Alive <> 0 Then PlayerTurn(P);
  EndRound;
End;

{ manche du joueur humain : traite les joueurs suivants par tranches ;
  rend True quand la manche est finie et que le joueur humain peut jouer }
Function RoundStep(BudgetMs : LongInt) : Boolean;
Var T0 : LongInt;
Begin
  RoundStep := False;
  T0 := NowMs;
  While RoundP >= 0 Do
  Begin
    If RoundP >= MAXCIV + MAXCS Then
    Begin
      EndRound;
      RoundP := -1;
      If (GameOver = 0) And (HumanP >= 0) Then PlayerTurn(HumanP);
      RoundStep := True;
      Exit;
    End;
    If (RoundP <> HumanP) And (Pl[RoundP].Alive <> 0) Then PlayerTurn(RoundP);
    Inc(RoundP);
    If MsSince(T0) > BudgetMs Then Exit;
  End;
  RoundStep := True;
End;

{ ==================================================================== }
{ Partie 17 : nouvelle partie, memoire, effets                          }
{ ==================================================================== }

Const
  MAXFX = 48;

Var
  FxK, FxA, FxB, FxP, FxT : Array[0..MAXFX - 1] Of LongInt;
  FxN, FxClock : LongInt;
  GameReady : Boolean;
  HumanCiv, NewSize, NewWorld, NewCivs, NewDiff, NewSpeed, NewCS : LongInt;

{ file des effets (combats...) visibles par le joueur humain }
Procedure FxAdd(Kind, A, B, P1 : LongInt);
Begin
  If (TestMode <> 0) Or (HumanP < 0) Or (FxN >= MAXFX) Then Exit;
  If Not Visible(HumanP, A) And Not Visible(HumanP, B) Then Exit;
  FxK[FxN] := Kind; FxA[FxN] := A; FxB[FxN] := B; FxP[FxN] := P1; FxT[FxN] := 0;
  Inc(FxN);
  Case Kind Of
    FX_MELEE : PlaySnd(SN_SWORD);
    FX_RANGED : PlaySnd(SN_ARROW);
    FX_GUN : PlaySnd(SN_GUN);
    FX_CANNON, FX_CITYFIRE, FX_TORPEDO : PlaySnd(SN_CANNON);
    FX_DEATH : PlaySnd(SN_DEATH);
  End;
End;

{ vue recalculee entierement (relief change, chargement) }
Procedure RecalcSight(P : LongInt);
Var I, K : LongInt;
Begin
  If (P < 0) Or (P >= MAXCIV) Then Exit;
  For I := 0 To MapN - 1 Do Seen[P]^[I] := Seen[P]^[I] And $8000;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) Then AddSight(P, U^[K].Pos, SightRange(K), 1);
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then AddSight(P, C^[K].Pos, 2, 1);
  For I := 0 To MapN - 1 Do
    If T^[I].Owner = P + 1 Then AddSight(P, I, 1, 1);
  If P = HumanP Then SightDirty := 1;
End;

{ profondeur de chaque technologie : colonne de l'arbre et cout }
Procedure InitTechs;
Var K, D, Col, Pass, N : LongInt; RowN : Array[0..20] Of LongInt;
Begin
  For K := 0 To NTECH - 1 Do TechCol[K] := 0;
  For Pass := 0 To 20 Do
    For K := 0 To NTECH - 1 Do
    Begin
      D := 0;
      If TPre1[K] >= 0 Then D := MaxI(D, TechCol[TPre1[K]] + 1);
      If TPre2[K] >= 0 Then D := MaxI(D, TechCol[TPre2[K]] + 1);
      If TPre3[K] >= 0 Then D := MaxI(D, TechCol[TPre3[K]] + 1);
      TechCol[K] := D;
    End;
  For K := 0 To 20 Do RowN[K] := 0;
  For K := 0 To NTECH - 1 Do
  Begin
    Col := MinI(TechCol[K], 20);
    TechRow[K] := RowN[Col]; Inc(RowN[Col]);
    N := MinI(TechCol[K], 15);
    TechCost0[K] := TechDepthCost[N] * (100 + TechEra[K] * 8) Div 100;
  End;
End;

Procedure AllocGame;
Var P : LongInt;
Begin
  If T <> Nil Then Exit;
  T := MemGet(SizeOf(TTileArr));
  U := MemGet(SizeOf(TUnitArr));
  C := MemGet(SizeOf(TCityArr));
  Rel := MemGet(SizeOf(TRelArr));
  TechHave := MemGet(MAXPL * NTECH);
  TechProg := MemGet(MAXPL * NTECH * 4);
  For P := 0 To MAXCIV - 1 Do Seen[P] := MemGet(MAXN * 2);
  UPath := MemGet(MAXU * PATHMAX * 2);
  NbT := MemGet(MAXN * 6 * 4);
  PGen := MemGet(MAXN * 4); PG := MemGet(MAXN * 4); PFrom := MemGet(MAXN * 4);
  PRem := MemGet(MAXN * 4); PClosed := MemGet(MAXN * 4);
  HeapT := MemGet((MAXN + 64) * 4); HeapF := MemGet((MAXN + 64) * 4);
  ConnMark := MemGet(MAXN * 4);
  AiThreat := MemGet(MAXN * 2); AiDist := MemGet(MAXN * 2); AiOwnStr := MemGet(MAXN * 2);
  SiteV := MemGet(MAXN * 2); CityNear := MemGet(MAXN);
End;

{ merveilles : dessin et annonces (voir la partie de l'interface) }
Var
  WbX, WbY, WSc : LongInt;
  WonSel, WonNew, WonNewP, WonNewC, WonT0 : LongInt;
  WonQ : Array[0..7] Of LongInt;         { annonces en attente : merveille + 1000 x joueur }
  WonQN, DlgT0End : LongInt;

Procedure ClearGame;
Var P : LongInt;
Begin
  FillChar(T^, SizeOf(TTileArr), 0);
  FillChar(U^, SizeOf(TUnitArr), 0);
  FillChar(C^, SizeOf(TCityArr), 0);
  FillChar(Rel^, SizeOf(TRelArr), 0);
  FillChar(TechHave^, MAXPL * NTECH, 0);
  FillChar(TechProg^, MAXPL * NTECH * 4, 0);
  For P := 0 To MAXCIV - 1 Do FillChar(Seen[P]^, MAXN * 2, 0);
  FillChar(PGen^, MAXN * 4, 0); FillChar(PClosed^, MAXN * 4, 0);
  FillChar(ConnMark^, MAXN * 4, 0);
  FillChar(Pl, SizeOf(Pl), 0);
  FillChar(Ops, SizeOf(Ops), 0);
  FillChar(ResHave, SizeOf(ResHave), 0);
  FillChar(ResUsed, SizeOf(ResUsed), 0);
  FillChar(ConnTag, SizeOf(ConnTag), 0);
  For P := 0 To NBLD - 1 Do BldOwner[P] := -1;
  For P := 0 To MAXPL - 1 Do
  Begin
    AiWarWith[P] := -1; StatAiMs[P] := 0;
  End;
  NU := 0; NC := 0; NextId := 0; FreeHint := 0; ConnGen := 0; PGenCur := 0;
  StatFound := 0; StatCapt := 0; StatRazed := 0;
  StatOps := 0; StatSiege := 0; StatMelC := 0; StatElim := 0; StatTrim := 0; StatCityAtt := 0;
  NoteN := 0; FxN := 0; GameOver := 0; Winner := -1; WinKind := 0; StatSkip := 0;
  PathNodes := 0; PathCalls := 0;
  EvMet := 0; EvWar := 0; EvBarb := 0; EvCity := 0; EvTech := 0; EvUnhappy := 0; EvGrowth := 0; EvCombat := 0;
  DqN := 0;
  VoteCount := 0; VoteTurn := 0; VoteNeed := 0; VoteTop := -1; WinTurn := 0; WonQN := 0;
  Phase3Init;
End;

{ nouvelle partie : taille, monde, civilisations, difficulte, vitesse ;
  Hum = civilisation du joueur (-1 : aucun joueur humain) }
Procedure NewGame(Sz, Wt, Nciv, Df, Sp, Hum, Sd : LongInt);
Var P, K, J, Cv, Cs, I, N, Tk : LongInt; Used : Array[0..31] Of Byte;
Begin
  AllocGame;
  ClearGame;
  Seed := Sd; GameSeed := Sd;
  MapW := SizeW[Sz]; MapH := SizeH[Sz]; MapN := MapW * MapH; MapSize := Sz;
  WorldT := Wt; Diff := Df; GameSpeed := Sp;
  NCivs := MinI(MAXCIV, MaxI(2, Nciv));
  NCSs := MinI(MAXCS, SizeCS[Sz]);
  If NewCS >= 0 Then NCSs := MinI(MAXCS, NewCS);
  MaxTurn := SpeedTurns[Sp];
  Turn := 0; BarbOn := 1;
  BuildRings;
  InitTechs;
  GenerateMap;
  BuildSites;
  { civilisations }
  For K := 0 To 31 Do Used[K] := 0;
  If Hum >= 0 Then HumanP := 0 Else HumanP := -1;
  For P := 0 To NCivs - 1 Do
  Begin
    If (P = 0) And (Hum >= 0) Then Cv := Hum
    Else
    Begin
      Repeat Cv := Rnd(NCIV) Until (Used[Cv] = 0) And ((Hum < 0) Or (Cv <> Hum));
    End;
    Used[Cv] := 1;
    Pl[P].Alive := 1; Pl[P].Kind := PK_MAJOR; Pl[P].Civ := Cv; Pl[P].Human := Ord(P = HumanP);
    Pl[P].C1 := CivC1[Cv]; Pl[P].C2 := CivC2[Cv];
    Pl[P].CurTech := -1; Pl[P].Capital := -1; Pl[P].Ally := -1;
    Pl[P].AiNextWar := 0;
    Pl[P].StartPos := StartT[P];
    SetTeam(P, CivC1[Cv], CivC2[Cv]);
  End;
  For K := 0 To 31 Do Used[K] := 0;
  For J := 0 To NCSs - 1 Do
  Begin
    P := MAXCIV + J;
    Repeat Cs := Rnd(NCSN) Until Used[Cs] = 0;
    Used[Cs] := 1;
    Pl[P].Alive := 1; Pl[P].Kind := PK_CS; Pl[P].Civ := Cs; Pl[P].CSKind := CSType[Cs];
    Pl[P].C1 := CSC1[Cs]; Pl[P].C2 := CSC2[Cs];
    Pl[P].CurTech := -1; Pl[P].Capital := -1; Pl[P].Ally := -1;
    Pl[P].StartPos := StartT[P];
    SetTeam(P, CSC1[Cs], CSC2[Cs]);
  End;
  Pl[BARB].Alive := 1; Pl[BARB].Kind := PK_BARB; Pl[BARB].Capital := -1; Pl[BARB].Ally := -1;
  SetTeam(BARB, R_RED, R_BLACK);
  For P := 0 To MAXPL - 1 Do Rel^[P, P].Met := 1;
  { unites de depart }
  For P := 0 To MAXPL - 1 Do
  Begin
    If (Pl[P].Alive = 0) Or (P = BARB) Then Continue;
    I := Pl[P].StartPos;
    If I < 0 Then
    Begin
      Pl[P].Alive := 0;
      Continue;
    End;
    If P < MAXCIV Then
    Begin
      If NewUnit(U_SETTLER, P, I) >= 0 Then ;
      K := SpawnTile(I, U_WARRIOR); If K >= 0 Then If NewUnit(U_WARRIOR, P, K) >= 0 Then ;
      K := SpawnTile(I, U_WORKER); If K >= 0 Then If NewUnit(U_WORKER, P, K) >= 0 Then ;
      If P <> HumanP Then
        For N := 1 To DiffAIUnits[Df] Do
        Begin
          If N = 2 Then Tk := U_SETTLER Else Tk := U_WARRIOR;
          K := SpawnTile(I, Tk); If K >= 0 Then If NewUnit(Tk, P, K) >= 0 Then ;
        End;
    End
    Else
    Begin
      K := FoundCity(P, I);
      J := SpawnTile(I, U_WARRIOR); If J >= 0 Then If NewUnit(U_WARRIOR, P, J) >= 0 Then ;
    End;
  End;
  For P := 0 To MAXPL - 1 Do
    If Pl[P].Alive <> 0 Then CalcHappiness(P);
  GameReady := True;
  SightDirty := 1;
End;

{ ==================================================================== }
{ Partie 18 : rendu - textures, geometrie des hexagones, sprites        }
{ ==================================================================== }
{ Trois niveaux de zoom : hexagones de 40, 60 et 88 points de large
  (hauteur 32, 48, 72 ; pas vertical 24, 36, 54 : vue cavaliere, un peu
  ecrasee). Pour chaque zoom, une table donne pour chaque point de la
  boite d'un hexagone : s'il lui appartient (centre le plus proche, dans
  une metrique ou l'hexagone ecrase redevient regulier), l'arete la plus
  proche et la distance a cette arete. Le sol est peint point par point a
  partir de textures 64 x 64 raccordables (coordonnees du monde : aucune
  couture), avec des transitions douces entre terrains (tramage pres des
  aretes), l'ecume des cotes, le sable des plages, les rivieres et les
  frontieres le long des aretes.
  Les sprites (arbres, montagnes, figurines, chevaux, engins, navires,
  maisons) sont dessines par programme a la premiere demande et gardes
  dans un cache : 0 = transparent, 1 = ombre portee (assombrit le fond).
  Les couleurs d'equipe (rampes R_TEAM1/R_TEAM2) sont remplacees a
  l'affichage par la table TeamT du joueur. }

Const
  NZOOM = 3;
  ZW : Array[0..NZOOM - 1] Of LongInt = (40, 60, 88);
  ZH : Array[0..NZOOM - 1] Of LongInt = (32, 48, 72);
  ZR : Array[0..NZOOM - 1] Of LongInt = (24, 36, 54);
  ZS : Array[0..NZOOM - 1] Of LongInt = (2, 3, 4);     { echelle des figurines (quarts) }
  NTEX = 13;
  TX_OCEAN = 0; TX_COAST = 1; TX_LAKE = 2; TX_GRASS = 3; TX_PLAINS = 4; TX_DESERT = 5; TX_TUNDRA = 6;
  TX_SNOW = 7; TX_FLOOD = 8; TX_SAND = 9; TX_MARSH = 10; TX_ROCK = 11; TX_ICE = 12;
  SPRMEM = 6000000;
  MAXSPR = 6000;
  SPRHASH = 4096;

Var
  Tex : Array[0..NTEX - 1] Of PBA;          { 64 x 64 chacune }
  HexT : Array[0..NZOOM - 1] Of PBA;        { (W+3) x (H+3) : 0 dehors, 1 + arete (0..5) dedans }
  HexD : Array[0..NZOOM - 1] Of PBA;        { distance a l'arete la plus proche (points x 2) }
  HexBW, HexBH : Array[0..NZOOM - 1] Of LongInt;
  HexSpanL, HexSpanR : Array[0..NZOOM - 1, 0..79] Of SmallInt;
  { cache des sprites }
  SprBuf : PBA;
  SprUsed, SprN : LongInt;
  SprKey, SprOfs : Array[0..MAXSPR - 1] Of LongInt;
  SprW, SprH, SprAx, SprAy : Array[0..MAXSPR - 1] Of SmallInt;
  SprNext : Array[0..MAXSPR - 1] Of SmallInt;
  SprHead : Array[0..SPRHASH - 1] Of SmallInt;
  { canevas de dessin des sprites }
  CanBuf : Array[0..256 * 192 - 1] Of Byte;
  CanW, CanH : LongInt;
  { origine et echelle des dessins de figurines }
  GOx, GOy, GZ, GDir : LongInt;

{ ---- textures ---- }

Function TNoise(X, Y, Cell, K : LongInt) : LongInt;
Var Fx, Fy, Ix, Iy, Ux, Uy, N, A, B, Cc, D, Top, Bot : LongInt;
Begin
  N := 64 Div Cell;
  Fx := X * 256 Div Cell; Fy := Y * 256 Div Cell;
  Ix := Fx Div 256; Iy := Fy Div 256;
  Ux := Fx Mod 256; Uy := Fy Mod 256;
  Ux := Ux * Ux * (768 - 2 * Ux) Div 65536;
  Uy := Uy * Uy * (768 - 2 * Uy) Div 65536;
  A := Hash(Ix Mod N, Iy Mod N, K) And 255; B := Hash((Ix + 1) Mod N, Iy Mod N, K) And 255;
  Cc := Hash(Ix Mod N, (Iy + 1) Mod N, K) And 255; D := Hash((Ix + 1) Mod N, (Iy + 1) Mod N, K) And 255;
  Top := A + (B - A) * Ux Div 256;
  Bot := Cc + (D - Cc) * Ux Div 256;
  TNoise := Top + (Bot - Top) * Uy Div 256;
End;

Function TFbm(X, Y, K : LongInt) : LongInt;
Begin
  TFbm := (TNoise(X, Y, 32, K) * 4 + TNoise(X, Y, 16, K + 1) * 2 + TNoise(X, Y, 8, K + 2) + TNoise(X, Y, 4, K + 3)) Div 8;
End;

Procedure MakeTextures;
Var K, X, Y, N, M, S, R, V, H : LongInt; P : PBA;
Begin
  For K := 0 To NTEX - 1 Do
  Begin
    If Tex[K] = Nil Then Tex[K] := MemGet(4096);
    P := Tex[K];
    For Y := 0 To 63 Do
      For X := 0 To 63 Do
      Begin
        N := TFbm(X, Y, K * 10 + 3);
        M := Hash(X, Y, K + 77) And 255;
        H := TNoise(X, Y, 8, K * 7 + 5);
        Case K Of
          TX_OCEAN :
            Begin
              S := 1 + N Div 90;
              { vagues : petits traits clairs }
              If (TNoise((X * 2 + Y) And 63, Y, 4, 91) > 200) And (M > 120) Then S := 4;
              V := Col(R_OCEAN, Clamp(S, 0, 7));
            End;
          TX_COAST :
            Begin
              S := 4 + Ord(N > 150) - Ord(N < 70);
              If (TNoise((X * 2 + Y) And 63, Y, 4, 92) > 215) And (M > 120) Then S := 6;
              V := Col(R_COAST, Clamp(S, 0, 7));
            End;
          TX_LAKE :
            Begin
              S := 3 + N Div 100;
              If (TNoise((X + Y * 2) And 63, X, 4, 93) > 215) Then S := 6;
              V := Col(R_COAST, Clamp(S, 0, 6));
            End;
          TX_GRASS :
            Begin
              S := 2 + N Div 64 + Ord(M > 200) - Ord(M < 30);
              V := Col(R_GRASS, Clamp(S, 1, 6));
              If (H > 190) And (M > 140) Then V := Col(R_FOLI, 4);
              If (M > 250) Then V := Col(R_WHEAT, 6);          { fleurs }
            End;
          TX_PLAINS :
            Begin
              S := 2 + N Div 64 + Ord(M > 210) - Ord(M < 25);
              V := Col(R_PLAINS, Clamp(S, 1, 6));
              If (H < 60) And (M > 100) Then V := Col(R_GRASS, 3 + M Mod 2);
              If (H > 200) And (M > 160) Then V := Col(R_DIRT, 4);
            End;
          TX_DESERT :
            Begin
              { dunes : bandes ondulees }
              R := (Y * 3 + TNoise(X, Y, 16, 33) Div 6) Mod 24;
              S := 3 + N Div 70 + Ord(R < 4) * 2 - Ord(R > 20);
              V := Col(R_SAND, Clamp(S, 1, 7));
              If M > 252 Then V := Col(R_ROCK, 4);
            End;
          TX_TUNDRA :
            Begin
              S := 2 + N Div 64 + Ord(M > 220) - Ord(M < 30);
              V := Col(R_TUNDRA, Clamp(S, 1, 6));
              If (H > 190) And (M > 120) Then V := Col(R_GRASS, 2);
              If (H < 40) And (M > 160) Then V := Col(R_WHITE, 5);
            End;
          TX_SNOW :
            Begin
              S := 4 + N Div 80 + Ord(M > 230);
              V := Col(R_WHITE, Clamp(S, 3, 7));
              If (H > 215) Then V := Col(R_CYAN, 6);
            End;
          TX_FLOOD :
            Begin
              S := 2 + N Div 70;
              V := Col(R_GRASS, Clamp(S, 1, 6));
              If (H > 140) Then V := Col(R_DIRT, 3 + M Mod 2);
              If (M > 235) Then V := Col(R_GRASS, 6);
            End;
          TX_SAND :
            Begin
              S := 4 + N Div 90 + Ord(M > 200);
              V := Col(R_SAND, Clamp(S, 2, 7));
            End;
          TX_MARSH :
            Begin
              S := 2 + N Div 80;
              V := Col(R_JUNGLE, Clamp(S, 1, 5));
              If H > 150 Then V := Col(R_COAST, 3 + M Mod 2);
              If (M > 200) And (H <= 150) Then V := Col(R_FOLI, 5);
            End;
          TX_ICE :
            Begin
              { banquise : plaques bleutees, fissures sombres, reflets }
              S := 5 + N Div 110;
              V := Col(R_CYAN, Clamp(S, 4, 7));
              If H > 170 Then V := Col(R_WHITE, 7);
              R := TNoise(X, Y, 16, 57);
              If (R > 122) And (R < 132) Then V := Col(R_COAST, 3);
              If (R > 118) And (R <= 122) Then V := Col(R_CYAN, 3);
              If M > 248 Then V := Col(R_WHITE, 7);
            End;
        Else
          S := 2 + N Div 60 + Ord(M > 200) - Ord(M < 40);
          V := Col(R_ROCK, Clamp(S, 0, 7));
        End;
        P^[Y * 64 + X] := V;
      End;
  End;
End;

{ ---- geometrie des hexagones ---- }

Procedure MakeHexTables;
Var Z, W, H, R, BW, BH, X, Y, Dx, Dy, D0, Dn, Best, Bd, K, Own, E, Ndx, Ndy : LongInt;
  NX, NY : Array[0..5] Of LongInt;
Begin
  For Z := 0 To NZOOM - 1 Do
  Begin
    W := ZW[Z]; H := ZH[Z]; R := ZR[Z];
    BW := W + 3; BH := H + 3;
    HexBW[Z] := BW; HexBH[Z] := BH;
    If HexT[Z] = Nil Then
    Begin
      HexT[Z] := MemGet(BW * BH); HexD[Z] := MemGet(BW * BH);
    End;
    { centres voisins : 0 E, 1 SE, 2 SO, 3 O, 4 NO, 5 NE }
    NX[0] := W; NY[0] := 0; NX[1] := W Div 2; NY[1] := R; NX[2] := -(W Div 2); NY[2] := R;
    NX[3] := -W; NY[3] := 0; NX[4] := -(W Div 2); NY[4] := -R; NX[5] := W Div 2; NY[5] := -R;
    For K := 0 To 79 Do Begin HexSpanL[Z, K] := 999; HexSpanR[Z, K] := -999; End;
    For Y := 0 To BH - 1 Do
      For X := 0 To BW - 1 Do
      Begin
        Dx := X - BW Div 2; Dy := Y - BH Div 2;
        D0 := Dx * Dx * 4 * R * R + Dy * Dy * 3 * W * W;
        Own := 1; Best := -1; Bd := MaxLongInt;
        For K := 0 To 5 Do
        Begin
          Ndx := Dx - NX[K]; Ndy := Dy - NY[K];
          Dn := Ndx * Ndx * 4 * R * R + Ndy * Ndy * 3 * W * W;
          If (Dn < D0) Or ((Dn = D0) And (K >= 3)) Then Own := 0;
          If Dn < Bd Then Begin Bd := Dn; Best := K; End;
        End;
        If Own <> 0 Then
        Begin
          HexT[Z]^[Y * BW + X] := 1 + Best;
          E := (Bd - D0) Div (4 * R * R * W);   { distance a la bissectrice x 2 }
          HexD[Z]^[Y * BW + X] := Clamp(E, 0, 255);
          If Y < 80 Then
          Begin
            If X < HexSpanL[Z, Y] Then HexSpanL[Z, Y] := X;
            If X > HexSpanR[Z, Y] Then HexSpanR[Z, Y] := X;
          End;
        End
        Else
        Begin
          HexT[Z]^[Y * BW + X] := 0; HexD[Z]^[Y * BW + X] := 255;
        End;
      End;
  End;
End;

{ ---- cache des sprites ---- }

Procedure SprFlush;
Var K : LongInt;
Begin
  SprUsed := 0; SprN := 0;
  For K := 0 To SPRHASH - 1 Do SprHead[K] := -1;
End;

Function SprFind(Key : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := SprHead[(Key Xor (Key Shr 12)) And (SPRHASH - 1)];
  While K >= 0 Do
  Begin
    If SprKey[K] = Key Then
    Begin
      SprFind := K;
      Exit;
    End;
    K := SprNext[K];
  End;
  SprFind := -1;
End;

{ prepare le canevas (W x H, transparent) ; l'ancre (Ax, Ay) est le point
  du sprite pose sur le point d'affichage }
Procedure CanBegin(W, H : LongInt);
Begin
  CanW := MinI(W, 256); CanH := MinI(H, 192);
  FillChar(CanBuf, CanW * CanH, 0);
  Target(@CanBuf, CanW, CanH, 0);
End;

{ range le canevas dans le cache (rogne les bords vides) }
Function CanStore(Key, Ax, Ay : LongInt) : LongInt;
Var X1, Y1, X2, Y2, X, Y, K, W, H, H2 : LongInt;
Begin
  X1 := CanW; Y1 := CanH; X2 := -1; Y2 := -1;
  For Y := 0 To CanH - 1 Do
    For X := 0 To CanW - 1 Do
      If CanBuf[Y * CanW + X] <> 0 Then
      Begin
        If X < X1 Then X1 := X;
        If X > X2 Then X2 := X;
        If Y < Y1 Then Y1 := Y;
        If Y > Y2 Then Y2 := Y;
      End;
  If X2 < 0 Then Begin X1 := 0; Y1 := 0; X2 := 0; Y2 := 0; End;
  W := X2 - X1 + 1; H := Y2 - Y1 + 1;
  If (SprN >= MAXSPR) Or (SprUsed + W * H > SPRMEM) Then SprFlush;
  K := SprN; Inc(SprN);
  SprKey[K] := Key; SprOfs[K] := SprUsed;
  SprW[K] := W; SprH[K] := H; SprAx[K] := Ax - X1; SprAy[K] := Ay - Y1;
  For Y := 0 To H - 1 Do Move(CanBuf[(Y1 + Y) * CanW + X1], SprBuf^[SprUsed + Y * W], W);
  SprUsed := SprUsed + W * H;
  H2 := (Key Xor (Key Shr 12)) And (SPRHASH - 1);
  SprNext[K] := SprHead[H2]; SprHead[H2] := K;
  CanStore := K;
End;

{ affiche le sprite K en (X, Y) dans la cible, via la table L (equipe) }
Procedure SprDraw(K, X, Y : LongInt; Var L : Array Of Byte);
Var Sx, Sy, W, H, X0, Y0, Xa, Xb, Ya, Yb, A, B, V : LongInt;
Begin
  If K < 0 Then Exit;
  W := SprW[K]; H := SprH[K];
  X0 := X - SprAx[K]; Y0 := Y - SprAy[K];
  Xa := MaxI(X0, ClX1); Xb := MinI(X0 + W - 1, ClX2);
  Ya := MaxI(Y0, ClY1); Yb := MinI(Y0 + H - 1, ClY2);
  If (Xa > Xb) Or (Ya > Yb) Then Exit;
  For Sy := Ya To Yb Do
  Begin
    A := SprOfs[K] + (Sy - Y0) * W - X0;
    B := RowA(Sy);
    For Sx := Xa To Xb Do
    Begin
      V := SprBuf^[A + Sx];
      If V > 1 Then TgtP^[B + Sx] := L[V]
      Else If V = 1 Then TgtP^[B + Sx] := DarkT[TgtP^[B + Sx]];
    End;
  End;
End;

{ meme chose avec une table de plus (brouillard, selection) }
Procedure SprDraw2(K, X, Y : LongInt; Var L, L2 : Array Of Byte);
Var Sx, Sy, W, H, X0, Y0, Xa, Xb, Ya, Yb, A, B, V : LongInt;
Begin
  If K < 0 Then Exit;
  W := SprW[K]; H := SprH[K];
  X0 := X - SprAx[K]; Y0 := Y - SprAy[K];
  Xa := MaxI(X0, ClX1); Xb := MinI(X0 + W - 1, ClX2);
  Ya := MaxI(Y0, ClY1); Yb := MinI(Y0 + H - 1, ClY2);
  If (Xa > Xb) Or (Ya > Yb) Then Exit;
  For Sy := Ya To Yb Do
  Begin
    A := SprOfs[K] + (Sy - Y0) * W - X0;
    B := RowA(Sy);
    For Sx := Xa To Xb Do
    Begin
      V := SprBuf^[A + Sx];
      If V > 1 Then TgtP^[B + Sx] := L2[L[V]]
      Else If V = 1 Then TgtP^[B + Sx] := DarkT[TgtP^[B + Sx]];
    End;
  End;
End;

{ ---- primitives des figurines (coordonnees de dessin : un homme mesure
  28 unites ; GZ quarts de point par unite ; GDir = 1 vers la droite,
  -1 vers la gauche) ---- }

Function FX(X : LongInt) : LongInt;
Begin
  FX := GOx + GDir * X * GZ Div 4;
End;

Function FY(Y : LongInt) : LongInt;
Begin
  FY := GOy + Y * GZ Div 4;
End;

Function FS(V : LongInt) : LongInt;
Begin
  FS := MaxI(0, V * GZ Div 4);
End;

Procedure FR(X1, Y1, X2, Y2, C : LongInt);
Var A, B : LongInt;
Begin
  A := FX(X1); B := FX(X2);
  If A > B Then Begin Rect(B, FY(Y1), A, FY(Y2), C); Exit; End;
  Rect(A, FY(Y1), B, FY(Y2), C);
End;

Procedure FD(X, Y, R, C : LongInt);
Begin
  Disc(FX(X), FY(Y), FS(R), C);
End;

Procedure FO(X, Y, Rx, Ry, C : LongInt);
Begin
  Oval(FX(X), FY(Y), FS(Rx), FS(Ry), C);
End;

Procedure FB(X, Y, Rx, Ry, Rmp, Base : LongInt);
Begin
  Ball(FX(X), FY(Y), MaxI(1, FS(Rx)), MaxI(1, FS(Ry)), Rmp, Base);
End;

Procedure FL(X1, Y1, X2, Y2, W, C : LongInt);
Begin
  ThickLine(FX(X1), FY(Y1), FX(X2), FY(Y2), MaxI(1, FS(W)), C);
End;

Procedure FT(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Begin
  Tri2(FX(X1), FY(Y1), FX(X2), FY(Y2), FX(X3), FY(Y3), C);
End;

Procedure FQ(X1, Y1, X2, Y2, X3, Y3, X4, Y4, C : LongInt);
Begin
  Quad2(FX(X1), FY(Y1), FX(X2), FY(Y2), FX(X3), FY(Y3), FX(X4), FY(Y4), C);
End;

Procedure FP(X, Y, C : LongInt);
Begin
  Rect(FX(X), FY(Y), FX(X) + MaxI(0, GZ Div 4 - 1), FY(Y) + MaxI(0, GZ Div 4 - 1), C);
End;

{ ombre portee au sol }
Procedure FShadow(X, Y, Rx, Ry : LongInt);
Begin
  Oval(FX(X), FY(Y), FS(Rx), MaxI(1, FS(Ry)), 1);
End;

{ ==================================================================== }
{ Partie 19 : figurines, chevaux, engins, vehicules                     }
{ ==================================================================== }
{ Chaque unite est une escouade de figurines dessinees par programme,
  avec leur epoque : casques (bandeau, cuir, bronze a cimier, galea,
  heaume conique, grand heaume, morion, tricorne, shako, kepi, casque
  plat, casque rond, casque moderne a lunettes, kabuto...), armes (lance,
  epee, arc, arbalete, pique, mousquet, fusil a baionnette, fusil
  d'assaut...), boucliers (rond, scutum, en amande, hoplon) et armures.
  Images d'animation : 0 repos, 1 et 2 marche, 3 et 4 attaque (coup
  porte, tir avec fumee). Les cavaliers montent des chevaux dessines
  avec encolure, criniere, queue et quatre jambes au galop. }

Const
  { casques }
  HM_HAIR = 0; HM_BAND = 1; HM_LEATHER = 2; HM_BRONZE = 3; HM_GALEA = 4; HM_CONE = 5; HM_GREAT = 6;
  HM_MORION = 7; HM_TRICORN = 8; HM_SHAKO = 9; HM_KEPI = 10; HM_BRODIE = 11; HM_M1 = 12; HM_MODERN = 13;
  HM_KABUTO = 14; HM_FUR = 15; HM_HARDHAT = 16; HM_HOOD = 17; HM_FEATHER = 18; HM_WIDE = 19;
  { armes }
  WP_NONE = 0; WP_CLUB = 1; WP_SPEAR = 2; WP_SWORD = 3; WP_BOW = 4; WP_XBOW = 5; WP_PIKE = 6; WP_MUSKET = 7;
  WP_RIFLE = 8; WP_ASSAULT = 9; WP_AXE = 10; WP_LANCE = 11; WP_KATANA = 12; WP_PICK = 13; WP_STAFF = 14;
  WP_SABER = 15; WP_BOOK = 16; WP_SHOVEL = 17; WP_LONGBOW = 18;
  { boucliers }
  SH_NONE = 0; SH_ROUND = 1; SH_SCUTUM = 2; SH_KITE = 3; SH_HOPLON = 4;
  { armures }
  AM_NONE = 0; AM_LEATHER = 1; AM_CHAIN = 2; AM_PLATE = 3; AM_CUIRASS = 4; AM_ROBE = 5; AM_COAT = 6;
  AM_WEBBING = 7; AM_VEST = 8;
  { jambes }
  LG_BARE = 0; LG_BROWN = 1; LG_TEAM = 2; LG_KHAKI = 3; LG_OLIVE = 4; LG_GRAY = 5; LG_WHITE = 6; LG_STEEL = 7;
  { tuniques }
  TU_TEAM = 0; TU_KHAKI = 1; TU_OLIVE = 2; TU_GRAY = 3; TU_BROWN = 4;

Var
  MHelm, MWeap, MShield, MArmor, MLegs, MTunic, MSkin, MCape, MPack : LongInt;
  Gx0, Gy0 : LongInt;

Function T1(S : LongInt) : LongInt; Begin T1 := Col(R_TEAM1, Clamp(S, 0, 7)); End;
Function T2(S : LongInt) : LongInt; Begin T2 := Col(R_TEAM2, Clamp(S, 0, 7)); End;
Function SK(S : LongInt) : LongInt; Begin SK := Col(R_SKIN, Clamp(S + MSkin, 0, 7)); End;
Function STL(S : LongInt) : LongInt; Begin STL := Col(R_STEEL, Clamp(S, 0, 7)); End;
Function WD(S : LongInt) : LongInt; Begin WD := Col(R_WOOD, Clamp(S, 0, 7)); End;
Function GD(S : LongInt) : LongInt; Begin GD := Col(R_GOLD, Clamp(S, 0, 7)); End;
Function GR(S : LongInt) : LongInt; Begin GR := Col(R_GRAY, Clamp(S, 0, 7)); End;
Function BK(S : LongInt) : LongInt; Begin BK := Col(R_BLACK, Clamp(S, 0, 7)); End;

{ place l'origine des dessins a (X, Y) unites du point d'ancrage }
Procedure At(X, Y : LongInt);
Begin
  GOx := Gx0 + GDir * X * GZ Div 4;
  GOy := Gy0 + Y * GZ Div 4;
End;

Function TunicC(S : LongInt) : LongInt;
Begin
  Case MTunic Of
    TU_KHAKI : TunicC := Col(R_PLAINS, Clamp(S, 0, 7));
    TU_OLIVE : TunicC := Col(R_FOLI, Clamp(S + 1, 0, 7));
    TU_GRAY : TunicC := Col(R_STEEL, Clamp(S - 1, 0, 7));
    TU_BROWN : TunicC := WD(S);
  Else TunicC := T1(S);
  End;
End;

Function LegC(S : LongInt) : LongInt;
Begin
  Case MLegs Of
    LG_BARE : LegC := SK(S);
    LG_BROWN : LegC := WD(S - 1);
    LG_TEAM : LegC := T2(S - 1);
    LG_KHAKI : LegC := Col(R_PLAINS, Clamp(S - 1, 0, 7));
    LG_OLIVE : LegC := Col(R_FOLI, Clamp(S, 0, 7));
    LG_GRAY : LegC := Col(R_STEEL, Clamp(S - 2, 0, 7));
    LG_WHITE : LegC := Col(R_WHITE, Clamp(S + 1, 0, 7));
  Else LegC := STL(S);
  End;
End;

{ arme tenue : main en (Hx, Hy), angle donne par le vecteur (Vx, Vy) }
Procedure DrawWeapon(Hx, Hy, Vx, Vy, F : LongInt);
Var L, Px, Py : LongInt;
Begin
  Case MWeap Of
    WP_CLUB :
      Begin
        FL(Hx - Vx Div 3, Hy - Vy Div 3, Hx + Vx, Hy + Vy, 2, WD(3));
        FD(Hx + Vx, Hy + Vy, 1, WD(2));
      End;
    WP_SPEAR, WP_PIKE, WP_LANCE :
      Begin
        If MWeap = WP_PIKE Then L := 3 Else If MWeap = WP_LANCE Then L := 3 Else L := 2;
        FL(Hx - Vx * L Div 3, Hy - Vy * L Div 3, Hx + Vx * L, Hy + Vy * L, 1, WD(4));
        Px := Hx + Vx * L; Py := Hy + Vy * L;
        FT(Px + Vx Div 3, Py + Vy Div 3, Px - Vy Div 6, Py + Vx Div 6, Px + Vy Div 6, Py - Vx Div 6, STL(6));
        If MWeap = WP_LANCE Then FT(Px - Vx Div 2, Py - Vy Div 2, Px - Vx Div 2 - 3, Py - Vy Div 2 + 2, Px - Vx Div 4, Py - Vy Div 4 + 2, T2(5));
      End;
    WP_SWORD, WP_KATANA, WP_SABER :
      Begin
        FL(Hx, Hy, Hx + Vx, Hy + Vy, 1, STL(6));
        FL(Hx + Vx Div 6, Hy + Vy Div 6, Hx + Vx * 5 Div 6, Hy + Vy * 5 Div 6, 1, STL(7));
        FL(Hx - Vy Div 5, Hy + Vx Div 5, Hx + Vy Div 5, Hy - Vx Div 5, 1, GD(4));
      End;
    WP_AXE :
      Begin
        FL(Hx - Vx Div 4, Hy - Vy Div 4, Hx + Vx, Hy + Vy, 1, WD(3));
        FT(Hx + Vx, Hy + Vy, Hx + Vx - Vy Div 3, Hy + Vy + Vx Div 3, Hx + Vx * 2 Div 3 - Vy Div 3, Hy + Vy * 2 Div 3 + Vx Div 3, STL(6));
      End;
    WP_BOW, WP_LONGBOW :
      Begin
        If MWeap = WP_LONGBOW Then L := 9 Else L := 7;
        { arc vertical devant la main, corde tiree selon l'image }
        FL(Hx + 1, Hy - L, Hx + 3, Hy - L Div 2, 1, WD(4));
        FL(Hx + 3, Hy - L Div 2, Hx + 3, Hy + L Div 2, 1, WD(4));
        FL(Hx + 3, Hy + L Div 2, Hx + 1, Hy + L, 1, WD(4));
        If F = 3 Then Px := Hx - 4 Else Px := Hx + 1;
        FL(Hx + 1, Hy - L, Px, Hy, 1, Col(R_WHITE, 5));
        FL(Px, Hy, Hx + 1, Hy + L, 1, Col(R_WHITE, 5));
        If F = 3 Then FL(Px, Hy, Hx + 6, Hy, 1, WD(5));
      End;
    WP_XBOW :
      Begin
        FL(Hx - 3, Hy, Hx + 6, Hy, 2, WD(3));
        FL(Hx + 5, Hy - 4, Hx + 5, Hy + 4, 1, STL(5));
        FL(Hx + 5, Hy - 4, Hx, Hy, 1, Col(R_WHITE, 5));
        FL(Hx + 5, Hy + 4, Hx, Hy, 1, Col(R_WHITE, 5));
      End;
    WP_MUSKET, WP_RIFLE, WP_ASSAULT :
      Begin
        If MWeap = WP_ASSAULT Then L := 9 Else L := 13;
        FL(Hx - Vx * 3 Div 10, Hy - Vy * 3 Div 10, Hx, Hy, 2, WD(3));
        If MWeap = WP_ASSAULT Then FL(Hx - Vx * 3 Div 10, Hy - Vy * 3 Div 10, Hx, Hy, 2, BK(3));
        FL(Hx, Hy, Hx + Vx * L Div 12, Hy + Vy * L Div 12, 1, STL(3));
        If MWeap = WP_RIFLE Then
          FL(Hx + Vx * L Div 12, Hy + Vy * L Div 12, Hx + Vx * (L + 3) Div 12, Hy + Vy * (L + 3) Div 12, 1, STL(7));
        If MWeap = WP_ASSAULT Then FR(Hx + 1, Hy, Hx + 2, Hy + 2, BK(2));
        If F = 4 Then
        Begin
          Px := Hx + Vx * (L + 2) Div 12; Py := Hy + Vy * (L + 2) Div 12;
          FD(Px + 1, Py, 2, Col(R_GOLD, 7));
          FD(Px + 4, Py - 1, 2, Col(R_WHITE, 5));
          FD(Px + 7, Py - 2, 3, Col(R_GRAY, 6));
        End;
      End;
    WP_PICK :
      Begin
        FL(Hx - Vx Div 4, Hy - Vy Div 4, Hx + Vx, Hy + Vy, 1, WD(4));
        FL(Hx + Vx - Vy Div 3, Hy + Vy + Vx Div 3, Hx + Vx + Vy Div 3, Hy + Vy - Vx Div 3, 1, STL(5));
      End;
    WP_SHOVEL :
      Begin
        FL(Hx - Vx Div 4, Hy - Vy Div 4, Hx + Vx, Hy + Vy, 1, WD(4));
        FD(Hx + Vx, Hy + Vy, 1, STL(5));
      End;
    WP_STAFF : FL(Hx, Hy - 12, Hx, Hy + 10, 1, WD(4));
    WP_BOOK :
      Begin
        FR(Hx, Hy - 2, Hx + 3, Hy + 1, Col(R_RED, 3));
        FR(Hx + 1, Hy - 2, Hx + 3, Hy - 2, Col(R_WHITE, 6));
      End;
  End;
End;

Procedure DrawShield(F : LongInt);
Var X : LongInt;
Begin
  If F >= 3 Then X := 4 Else X := 3;
  Case MShield Of
    SH_ROUND :
      Begin
        FD(X, -16, 4, T2(3)); FD(X, -16, 3, T2(5)); FD(X, -16, 1, STL(6));
      End;
    SH_SCUTUM :
      Begin
        FR(X - 1, -22, X + 3, -9, T1(3)); FR(X, -21, X + 3, -10, T1(5));
        FR(X + 1, -19, X + 2, -12, GD(6));
      End;
    SH_KITE :
      Begin
        FQ(X - 2, -21, X + 3, -21, X + 3, -14, X - 2, -14, T1(5));
        FT(X - 2, -14, X + 3, -14, X + 1, -8, T1(4));
        FR(X, -20, X + 1, -11, T2(6)); FR(X - 2, -18, X + 3, -17, T2(6));
      End;
    SH_HOPLON :
      Begin
        FD(X, -16, 5, GD(3)); FD(X, -16, 4, GD(5)); FD(X - 1, -17, 2, T1(5));
      End;
  End;
End;

Procedure DrawHelmet;
Begin
  Case MHelm Of
    HM_HAIR : Begin FO(-1, -26, 3, 2, BK(3)); FR(-3, -26, -2, -23, BK(3)); End;
    HM_BAND : Begin FO(-1, -26, 3, 2, BK(2)); FR(-3, -25, 3, -25, T2(5)); FL(-3, -25, -6, -22, 1, T2(4)); End;
    HM_LEATHER : Begin FO(0, -26, 4, 2, WD(4)); FR(-4, -25, 3, -25, WD(2)); End;
    HM_BRONZE :
      Begin
        FO(0, -26, 4, 3, GD(4)); FR(-3, -25, -2, -21, GD(3));
        FO(-1, -30, 4, 1, Col(R_RED, 4)); FL(-4, -30, -5, -26, 1, Col(R_RED, 3));
      End;
    HM_GALEA :
      Begin
        FO(0, -26, 4, 3, STL(5)); FR(-4, -24, -2, -21, STL(4)); FR(2, -25, 3, -22, STL(4));
        FR(-1, -32, 1, -28, Col(R_RED, 5));
      End;
    HM_CONE :
      Begin
        FT(-4, -25, 4, -25, 0, -31, STL(5)); FR(-4, -25, 4, -24, STL(3)); FR(1, -25, 1, -22, STL(4));
      End;
    HM_GREAT :
      Begin
        FR(-4, -29, 3, -21, STL(5)); FR(-4, -29, 3, -28, STL(6)); FR(0, -25, 3, -25, BK(1));
        FR(-4, -30, 0, -29, T2(5));
      End;
    HM_MORION :
      Begin
        FO(0, -27, 3, 2, STL(6)); FO(0, -25, 6, 1, STL(5)); FL(-2, -30, 2, -30, 1, STL(6));
      End;
    HM_TRICORN : Begin FO(0, -27, 5, 2, BK(2)); FT(-5, -27, 5, -27, 0, -30, BK(1)); FR(4, -28, 5, -27, GD(5)); End;
    HM_SHAKO : Begin FR(-3, -32, 3, -26, BK(2)); FR(-3, -27, 3, -26, GD(5)); FD(0, -33, 1, T2(6)); FR(1, -26, 5, -25, BK(1)); End;
    HM_KEPI : Begin FR(-3, -29, 2, -26, T2(4)); FR(1, -26, 5, -25, BK(2)); End;
    HM_BRODIE : Begin FO(0, -27, 3, 2, Col(R_FOLI, 3)); FO(0, -26, 6, 1, Col(R_FOLI, 4)); End;
    HM_M1 : Begin FO(0, -26, 4, 3, Col(R_FOLI, 4)); FR(-4, -25, 4, -24, Col(R_FOLI, 3)); End;
    HM_MODERN :
      Begin
        FO(0, -26, 4, 3, Col(R_FOLI, 2)); FR(-4, -25, 4, -24, Col(R_FOLI, 1));
        FR(0, -26, 3, -25, Col(R_CYAN, 5));
      End;
    HM_KABUTO :
      Begin
        FO(0, -26, 4, 3, BK(2)); FR(-5, -24, -2, -21, BK(3));
        FL(0, -28, -3, -32, 1, GD(6)); FL(0, -28, 3, -32, 1, GD(6));
      End;
    HM_FUR : Begin FO(0, -27, 4, 3, WD(5)); FR(-4, -25, 4, -24, WD(3)); End;
    HM_HARDHAT : Begin FO(0, -26, 4, 3, Col(R_GOLD, 6)); FR(-5, -24, 5, -24, Col(R_GOLD, 5)); End;
    HM_HOOD : Begin FO(0, -25, 4, 4, WD(3)); FD(1, -24, 2, SK(3)); End;
    HM_FEATHER : Begin FO(-1, -26, 3, 2, BK(2)); FL(-2, -27, -5, -33, 1, Col(R_WHITE, 6)); FL(-1, -27, -3, -32, 1, Col(R_RED, 5)); End;
    HM_WIDE : Begin FO(0, -27, 3, 2, WD(3)); FO(0, -25, 6, 1, WD(4)); End;
  End;
End;

{ un homme debout (vers la droite si GDir = 1), image F }
Procedure Man(X, Y, F : LongInt);
Var Fl, Bl, Ax, Ay, Vx, Vy, Hx, Hy : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 5, 1);
  { jambes }
  Case F Of
    1 : Begin Fl := 4; Bl := -3; End;
    2 : Begin Fl := -2; Bl := 3; End;
    3, 4 : Begin Fl := 5; Bl := -4; End;
  Else Begin Fl := 2; Bl := -2; End;
  End;
  FL(-1, -11, Bl, -1, 2, LegC(3));
  FL(1, -11, Fl, -1, 2, LegC(5));
  If MLegs <> LG_BARE Then
  Begin
    FR(Bl - 1, -1, Bl + 2, 0, BK(3)); FR(Fl - 1, -1, Fl + 2, 0, BK(3));
  End
  Else
  Begin
    FR(Bl - 1, -1, Bl + 2, 0, WD(2)); FR(Fl - 1, -1, Fl + 2, 0, WD(2));
  End;
  { cape }
  If MCape <> 0 Then FQ(-3, -21, -1, -21, -5, -9, -7, -10, T2(3));
  { sac }
  If MPack <> 0 Then FR(-6, -21, -3, -13, WD(3));
  { torse }
  FQ(-3, -21, 3, -21, 3, -11, -3, -11, TunicC(4));
  FQ(0, -21, 3, -21, 3, -11, 0, -11, TunicC(5));
  If MArmor = AM_ROBE Then FQ(-3, -21, 3, -21, 5, -1, -5, -1, TunicC(4));
  If MArmor = AM_COAT Then FQ(-3, -14, 3, -14, 4, -6, -4, -6, TunicC(3));
  Case MArmor Of
    AM_LEATHER : FQ(-3, -20, 3, -20, 3, -13, -3, -13, WD(4));
    AM_CHAIN : Begin FQ(-3, -21, 3, -21, 3, -9, -3, -9, GR(5)); FR(-2, -19, 2, -19, GR(4)); FR(-2, -15, 2, -15, GR(4)); End;
    AM_PLATE : Begin FQ(-3, -21, 3, -21, 3, -11, -3, -11, STL(5)); FR(0, -21, 2, -12, STL(7)); FR(-3, -12, 3, -10, STL(4)); End;
    AM_CUIRASS : Begin FQ(-3, -20, 3, -20, 3, -13, -3, -13, STL(6)); FR(1, -19, 2, -14, STL(7)); End;
    AM_WEBBING : Begin FL(-3, -21, 3, -12, 1, Col(R_PLAINS, 2)); FR(-3, -13, 3, -12, Col(R_PLAINS, 2)); End;
    AM_VEST : Begin FQ(-3, -20, 3, -20, 3, -12, -3, -12, Col(R_FOLI, 2)); FR(-2, -17, 2, -16, Col(R_FOLI, 1)); End;
  End;
  { col et ceinture aux couleurs du joueur }
  FR(-3, -12, 3, -11, T2(3));
  FR(-1, -21, 2, -20, T2(5));
  DrawShield(F);
  { tete }
  FD(0, -24, 3, SK(4));
  FD(1, -25, 1, SK(5));
  FP(2, -25, BK(0));
  DrawHelmet;
  { bras et arme }
  Ax := 1; Ay := -19;
  Case MWeap Of
    WP_SPEAR, WP_PIKE :
      Begin
        If F >= 3 Then Begin Hx := 6; Hy := -16; Vx := 9; Vy := -1; End
        Else Begin Hx := 4; Hy := -15; Vx := 1; Vy := -9; End;
        If F = 4 Then Hx := 8;
      End;
    WP_SWORD, WP_KATANA, WP_AXE, WP_CLUB, WP_SABER :
      Begin
        If F = 3 Then Begin Hx := 1; Hy := -25; Vx := -3; Vy := -6; End
        Else If F = 4 Then Begin Hx := 6; Hy := -17; Vx := 8; Vy := 1; End
        Else Begin Hx := 4; Hy := -14; Vx := 3; Vy := -6; End;
      End;
    WP_BOW, WP_LONGBOW, WP_XBOW :
      Begin
        Hx := 6; Hy := -19; Vx := 0; Vy := 0;
        FL(Ax, Ay, Hx, Hy, 1, TunicC(3));
      End;
    WP_MUSKET, WP_RIFLE, WP_ASSAULT :
      Begin
        If F >= 3 Then Begin Hx := 3; Hy := -20; Vx := 12; Vy := 0; End
        Else Begin Hx := 3; Hy := -13; Vx := 2; Vy := -12; End;
      End;
    WP_PICK, WP_SHOVEL :
      Begin
        If F = 3 Then Begin Hx := 2; Hy := -22; Vx := -2; Vy := -7; End
        Else If F = 4 Then Begin Hx := 5; Hy := -12; Vx := 6; Vy := 5; End
        Else Begin Hx := 3; Hy := -14; Vx := 2; Vy := -8; End;
      End;
  Else
    Hx := 3; Hy := -13; Vx := 0; Vy := -6;
  End;
  FL(Ax, Ay, Hx, Hy, 2, TunicC(3));
  DrawWeapon(Hx, Hy, Vx, Vy, F);
  FD(Hx, Hy, 1, SK(4));
End;

{ ---- chevaux ---- }

Procedure Horse(X, Y, F, Coat, Barding : LongInt);
Var A1, A2, B1, B2, Hc : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 11, 2);
  { jambes : galop selon l'image }
  Case F Mod 3 Of
    1 : Begin A1 := 4; A2 := -2; B1 := -3; B2 := 3; End;
    2 : Begin A1 := -2; A2 := 3; B1 := 4; B2 := -4; End;
  Else Begin A1 := 1; A2 := -1; B1 := 1; B2 := -1; End;
  End;
  Hc := Coat;
  FL(6, -12, 6 + A2, -1, 2, Col(Hc, 2));
  FL(-6, -12, -6 + B2, -1, 2, Col(Hc, 2));
  FL(7, -12, 7 + A1, -1, 2, Col(Hc, 3));
  FL(-5, -12, -5 + B1, -1, 2, Col(Hc, 3));
  FR(6 + A1, -1, 8 + A1, 0, BK(1)); FR(-6 + B1, -1, -4 + B1, 0, BK(1));
  FR(5 + A2, -1, 7 + A2, 0, BK(1)); FR(-7 + B2, -1, -5 + B2, 0, BK(1));
  { queue }
  FL(-9, -15, -12, -8 + (F Mod 2), 2, Col(Hc, 1));
  { corps }
  FB(0, -14, 9, 4, Hc, 4);
  { encolure et tete }
  FQ(5, -16, 9, -17, 12, -25, 8, -24, Col(Hc, 4));
  FQ(8, -24, 12, -25, 15, -21, 13, -20, Col(Hc, 5));
  FD(10, -24, 2, Col(Hc, 5));
  FP(11, -24, BK(0));
  FT(9, -26, 10, -26, 9, -28, Col(Hc, 3));
  { criniere }
  FL(6, -18, 9, -25, 1, Col(Hc, 1));
  If Barding <> 0 Then
  Begin
    FQ(-9, -17, 8, -17, 9, -9, -9, -9, T1(4));
    FQ(-9, -10, 9, -10, 9, -8, -9, -8, T2(5));
    FQ(8, -18, 11, -24, 12, -22, 9, -16, T1(5));
  End
  Else
  Begin
    { selle et tapis aux couleurs du joueur }
    FQ(-3, -18, 3, -18, 3, -12, -3, -12, T1(4));
    FR(-3, -12, 3, -12, T2(5));
  End;
End;

{ cavalier assis (dessine apres le cheval) }
Procedure Rider(X, Y, F : LongInt);
Var Hx, Hy, Vx, Vy : LongInt;
Begin
  At(X, Y);
  FL(0, -18, 2, -11, 2, LegC(4));
  FR(1, -11, 3, -10, BK(2));
  FQ(-2, -27, 3, -27, 3, -17, -2, -17, TunicC(4));
  FQ(0, -27, 3, -27, 3, -17, 0, -17, TunicC(5));
  Case MArmor Of
    AM_PLATE : Begin FQ(-2, -27, 3, -27, 3, -17, -2, -17, STL(5)); FR(0, -27, 2, -18, STL(7)); End;
    AM_CHAIN : FQ(-2, -27, 3, -27, 3, -17, -2, -17, GR(5));
    AM_CUIRASS : FQ(-2, -26, 3, -26, 3, -20, -2, -20, STL(6));
  End;
  If MCape <> 0 Then FQ(-2, -27, -1, -27, -7, -17, -8, -19, T2(3));
  FR(-2, -18, 3, -17, T2(3));
  At(X, Y - 6);
  If MShield <> SH_NONE Then DrawShield(0);
  FD(0, -24, 3, SK(4)); FD(1, -25, 1, SK(5)); FP(2, -25, BK(0));
  DrawHelmet;
  Case MWeap Of
    WP_LANCE :
      If F >= 3 Then Begin Hx := 5; Hy := -16; Vx := 10; Vy := 1; End
      Else Begin Hx := 4; Hy := -16; Vx := 4; Vy := -9; End;
    WP_SWORD, WP_SABER, WP_KATANA :
      If F = 3 Then Begin Hx := 1; Hy := -25; Vx := -2; Vy := -7; End
      Else If F = 4 Then Begin Hx := 6; Hy := -17; Vx := 8; Vy := 2; End
      Else Begin Hx := 4; Hy := -15; Vx := 4; Vy := -6; End;
    WP_BOW, WP_LONGBOW : Begin Hx := 6; Hy := -19; Vx := 0; Vy := 0; End;
    WP_RIFLE, WP_MUSKET :
      If F >= 3 Then Begin Hx := 3; Hy := -20; Vx := 12; Vy := 0; End
      Else Begin Hx := 3; Hy := -15; Vx := 4; Vy := -10; End;
  Else Begin Hx := 4; Hy := -15; Vx := 4; Vy := -6; End;
  End;
  FL(1, -19, Hx, Hy, 2, TunicC(3));
  DrawWeapon(Hx, Hy, Vx, Vy, F);
  FD(Hx, Hy, 1, SK(4));
End;

{ ---- engins de siege ---- }

Procedure Wheel(X, Y, R, C : LongInt);
Var K : LongInt;
Begin
  FD(X, Y, R, C);
  FD(X, Y, MaxI(1, R - 1), WD(5));
  For K := 0 To 3 Do
    FL(X, Y, X + R * ICos(K * 128) Div 16384, Y + R * ISin(K * 128) Div 16384, 1, C);
  FD(X, Y, 1, STL(4));
End;

Procedure Catapult(X, Y, F : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 13, 2);
  FR(-11, -6, 11, -3, WD(3)); FR(-11, -6, 11, -6, WD(5));
  Wheel(-8, -3, 3, WD(2)); Wheel(8, -3, 3, WD(2));
  FT(-3, -6, 3, -6, 0, -16, WD(4));
  FL(-2, -6, 0, -16, 1, WD(2));
  If F = 4 Then
  Begin
    FL(0, -12, 8, -22, 2, WD(5));
    FD(9, -23, 2, WD(3));
  End
  Else
  Begin
    FL(0, -12, -10, -7, 2, WD(5));
    FD(-11, -8, 2, WD(3)); FD(-11, -9, 1, GR(4));
  End;
  FL(-6, -6, 0, -12, 1, Col(R_WHITE, 4));
End;

Procedure Trebuchet(X, Y, F : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 13, 2);
  FR(-12, -4, 12, -2, WD(3));
  Wheel(-9, -2, 2, WD(2)); Wheel(9, -2, 2, WD(2));
  FL(-7, -4, 0, -26, 2, WD(4)); FL(7, -4, 0, -26, 2, WD(3));
  FL(-4, -14, 4, -14, 1, WD(2));
  If F = 4 Then
  Begin
    FL(4, -32, -6, -21, 2, WD(5));
    FR(-9, -22, -4, -16, GR(3));
    FL(4, -32, 10, -36, 1, WD(1));
    FD(11, -37, 1, GR(4));
  End
  Else
  Begin
    FL(-12, -10, 8, -32, 2, WD(5));
    FR(6, -35, 11, -29, GR(3)); FR(7, -34, 10, -30, GR(5));
    FL(-12, -10, -14, -3, 1, WD(1));
  End;
  FD(0, -26, 1, STL(4));
End;

Procedure Cannon(X, Y, F, Big : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 12, 2);
  FL(-11, -2, 0, -6, 2, WD(3));
  If Big <> 0 Then
  Begin
    FL(-6, -9, 14, -11, 3, STL(3));
    FL(-6, -10, 14, -12, 1, STL(5));
    FR(-2, -12, 3, -6, STL(4));
  End
  Else
  Begin
    FL(-5, -8, 11, -11, 3, GD(3));
    FL(-5, -9, 11, -12, 1, GD(6));
    FD(-6, -8, 2, GD(3));
  End;
  Wheel(-1, -5, 5, WD(2));
  If F = 4 Then
  Begin
    FD(16, -12, 3, Col(R_GOLD, 7)); FD(19, -13, 3, Col(R_ORANGE, 6));
    FD(22, -15, 5, Col(R_WHITE, 5)); FD(27, -18, 4, Col(R_GRAY, 6));
  End;
End;

Procedure Gatling(X, Y, F : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 10, 2);
  FL(-9, -2, 0, -6, 2, WD(3));
  FR(-4, -11, 2, -7, STL(3));
  FL(1, -10, 12, -10, 1, STL(4)); FL(1, -9, 12, -9, 1, STL(6)); FL(1, -8, 12, -8, 1, STL(4));
  FR(-6, -12, -4, -7, GD(5));
  Wheel(-1, -4, 4, WD(2));
  If F = 4 Then Begin FD(14, -9, 2, Col(R_GOLD, 7)); FD(17, -10, 2, Col(R_GRAY, 6)); End;
End;

Procedure RocketTruck(X, Y, F : LongInt);
Var K : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 15, 2);
  FR(-14, -8, 10, -3, Col(R_FOLI, 3));
  FR(6, -13, 13, -3, Col(R_FOLI, 4)); FR(8, -12, 12, -9, Col(R_CYAN, 4));
  FR(-12, -7, 4, -6, T1(4));
  For K := 0 To 3 Do Wheel(-11 + K * 7, -2, 2, BK(1));
  FQ(-13, -9, 3, -16, 4, -13, -12, -7, STL(3));
  For K := 0 To 3 Do FL(-11 + K * 4, -9 - K * 2, -6 + K * 4, -11 - K * 2, 1, STL(6));
  If F = 4 Then Begin FD(8, -20, 2, Col(R_WHITE, 6)); FL(-8, -12, 6, -21, 1, Col(R_ORANGE, 6)); FD(-10, -10, 4, Col(R_GRAY, 5)); End;
End;

{ ---- vehicules blindes ---- }

Procedure Tracks(X1, X2, Y, H : LongInt);
Var K : LongInt;
Begin
  FR(X1, Y - H, X2, Y, BK(2));
  FR(X1 + 1, Y - H + 1, X2 - 1, Y - 1, BK(3));
  K := X1 + 2;
  While K < X2 - 1 Do
  Begin
    FD(K, Y - H Div 2, MaxI(1, H Div 2 - 1), GR(3));
    K := K + 4;
  End;
End;

Procedure Landship(X, Y, F : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 16, 2);
  FQ(-15, -3, 14, -3, 17, -12, -12, -14, Col(R_PLAINS, 2));
  FQ(-15, -3, 14, -3, 16, -6, -14, -6, BK(3));
  FQ(-12, -14, 14, -14, 17, -12, -13, -12, Col(R_PLAINS, 4));
  FR(-4, -12, 4, -7, Col(R_PLAINS, 3));
  FL(2, -9, 9, -9, 2, STL(3));
  FR(-10, -11, -6, -9, T1(5));
  FD(-1, -10, 1, BK(1));
  If F = 4 Then Begin FD(11, -9, 2, Col(R_GOLD, 7)); FD(14, -11, 3, Col(R_GRAY, 6)); End;
  If F Mod 2 = 1 Then FD(-14, -15, 2, Col(R_GRAY, 4));
End;

Procedure Tank(X, Y, F, Modern : LongInt);
Var B : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 16, 2);
  If Modern <> 0 Then B := R_ROCK Else B := R_FOLI;
  Tracks(-14, 13, 0, 5);
  If Modern <> 0 Then
  Begin
    FQ(-15, -5, 14, -5, 16, -9, -13, -10, Col(B, 4));
    FQ(-9, -10, 6, -10, 8, -15, -6, -16, Col(B, 5));
    FL(6, -13, 24, -13, 2, Col(B, 3));
    FR(14, -14, 17, -12, Col(B, 2));
    FL(-5, -16, -7, -24, 1, BK(2));
  End
  Else
  Begin
    FQ(-14, -5, 13, -5, 14, -10, -13, -10, Col(B, 4));
    FQ(-7, -10, 5, -10, 5, -16, -6, -16, Col(B, 5));
    FD(-1, -16, 4, Col(B, 5));
    FL(4, -13, 17, -13, 2, Col(B, 3));
    FR(-3, -18, 1, -17, BK(2));
  End;
  FD(-9, -8, 2, T1(5)); FD(-9, -8, 1, T2(6));
  If F = 4 Then
  Begin
    If Modern <> 0 Then FD(26, -13, 3, Col(R_GOLD, 7)) Else FD(19, -13, 3, Col(R_GOLD, 7));
    FD(29 - 7 * Ord(Modern = 0), -15, 4, Col(R_GRAY, 6));
  End;
  If F Mod 2 = 1 Then FD(-15, -8, 1, Col(R_GRAY, 5));
End;

Procedure Ifv(X, Y, F : LongInt);
Begin
  At(X, Y);
  FShadow(0, 0, 15, 2);
  Tracks(-13, 12, 0, 4);
  FQ(-14, -4, 13, -4, 15, -9, -14, -12, Col(R_FOLI, 4));
  FR(-4, -15, 4, -11, Col(R_FOLI, 5));
  FL(3, -13, 14, -13, 1, STL(3));
  FR(-12, -9, -5, -7, T1(5));
  If F = 4 Then Begin FD(15, -13, 2, Col(R_GOLD, 7)); FD(18, -14, 2, Col(R_GRAY, 6)); End;
End;

Procedure Robot(X, Y, F : LongInt);
Var S : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 13, 2);
  If F Mod 2 = 1 Then S := 3 Else S := -1;
  FL(-4, -18, -7 - S, -2, 3, STL(3)); FL(4, -18, 6 + S, -2, 3, STL(4));
  FR(-10 - S, -3, -4 - S, 0, STL(2)); FR(3 + S, -3, 9 + S, 0, STL(2));
  FQ(-8, -32, 8, -32, 6, -17, -6, -17, STL(5));
  FQ(-8, -32, 0, -32, 0, -17, -6, -17, STL(4));
  FR(-5, -30, 5, -26, T1(5));
  FR(-3, -36, 3, -32, STL(6)); FR(-2, -35, 3, -34, Col(R_RED, 7));
  FL(8, -29, 18, -27, 3, STL(3)); FL(-8, -29, -11, -20, 2, STL(3));
  FR(14, -29, 19, -26, STL(2));
  If F = 4 Then Begin FD(21, -27, 3, Col(R_CYAN, 7)); FD(25, -27, 2, Col(R_WHITE, 7)); End;
End;

Procedure Chariot(X, Y, F : LongInt);
Begin
  Horse(X + 8, Y, F, R_WOOD, 0);
  At(X, Y);
  FL(-2, -10, 8, -12, 1, WD(2));
  FQ(-8, -14, 1, -14, 1, -6, -8, -6, WD(4));
  FR(-8, -14, 1, -13, T2(5));
  Wheel(-4, -5, 4, WD(2));
  Man(X - 4, Y - 6, F);
End;

Procedure Elephant(X, Y, F : LongInt);
Var A : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 13, 2);
  If F Mod 2 = 1 Then A := 2 Else A := 0;
  FR(-9 + A, -10, -6 + A, 0, GR(3)); FR(5 - A, -10, 8 - A, 0, GR(3));
  FR(-7, -10, -4, 0, GR(4)); FR(7, -10, 10, 0, GR(4));
  FB(0, -15, 11, 7, R_GRAY, 4);
  FB(10, -19, 5, 5, R_GRAY, 5);
  FL(13, -17, 15, -6, 2, GR(4));
  FL(12, -15, 17, -14, 1, Col(R_WHITE, 7));
  FO(7, -20, 2, 4, GR(3));
  FQ(-6, -27, 4, -27, 4, -21, -6, -21, T1(4));
  FR(-6, -27, 4, -26, T2(5));
End;

Procedure Camel(X, Y, F : LongInt);
Var A : LongInt;
Begin
  At(X, Y);
  FShadow(0, 0, 11, 2);
  If F Mod 2 = 1 Then A := 3 Else A := 0;
  FL(5, -12, 6 + A, 0, 1, Col(R_SAND, 2)); FL(-5, -12, -6 - A, 0, 1, Col(R_SAND, 2));
  FL(6, -12, 7 - A, 0, 1, Col(R_SAND, 3)); FL(-4, -12, -4 + A, 0, 1, Col(R_SAND, 3));
  FB(0, -14, 8, 4, R_SAND, 4);
  FB(-1, -18, 4, 3, R_SAND, 5);
  FL(6, -15, 10, -24, 2, Col(R_SAND, 4));
  FO(12, -24, 3, 1, Col(R_SAND, 4));
  FQ(-3, -21, 3, -21, 3, -16, -3, -16, T1(4));
End;

{ ---- navires ----
  Aussi detailles que les troupes a terre : coque, ligne de flottaison,
  bordages, mats, voiles carrees ou latines bombees, haubans, sabords
  avec leurs bouches a feu, rames, cheminees avec fumee, tourelles,
  superstructures, antennes, pavillon du joueur. Images 0 a 3 : sillage
  et pavillon animes ; image 4 : tir (eclairs et fumee). }

Procedure Wake(X1, X2, F : LongInt);
Var K, P : LongInt;
Begin
  { sillage a la poupe et vague d'etrave }
  P := F Mod 4;
  For K := 0 To 3 Do
    FO(X1 - 3 - K * 4 - P, 1 + K Mod 2, 3 - K Div 2, 1, Col(R_WHITE, 7 - K));
  FO(X2 - 1, 1, 3, 1, Col(R_WHITE, 7));
  FO(X2 - 5 - P, 2, 3, 1, Col(R_WHITE, 6));
  FR(X1, 1, X2 - 2, 1, Col(R_WHITE, 5));
  FO((X1 + X2) Div 2 + 3 - P * 2, 2, 2, 1, Col(R_WHITE, 6));
End;

Procedure Flag(X, Y, F : LongInt);
Var W : LongInt;
Begin
  W := F Mod 2;
  FL(X, Y, X, Y + 6, 1, GR(2));
  FQ(X, Y, X - 6, Y + W, X - 6, Y + 3 + W, X, Y + 3, T1(5));
  FR(X - 6, Y + 1 + W, X, Y + 1 + W, T2(6));
End;

Procedure WoodHull(X1, X2, Deck, Stern, Bow : LongInt);
Begin
  FQ(X1 + 3, 1, X2 - 5, 1, X2, Deck - Bow, X1, Deck - Stern, WD(3));
  FQ(X1 + 3, 1, X2 - 5, 1, X2 - 3, -2, X1 + 2, -2, WD(1));
  FQ(X1, Deck - Stern, X1 + 7, Deck - Stern, X1 + 7, Deck, X1, Deck, WD(4));
  FL(X1 + 1, Deck - Stern + 1, X2 - 1, Deck - Bow + 1, 1, WD(6));
  FL(X1 + 2, Deck + 3, X2 - 3, Deck + 3, 1, WD(5));
  FL(X1 + 2, Deck + 6, X2 - 5, Deck + 6, 1, T2(4));
End;

Procedure Mast(X, Top, Base : LongInt);
Begin
  FL(X, Top, X, Base, 1, WD(2));
End;

Procedure SquareSail(X, Top, W, H, F, Emblem : LongInt);
Var B : LongInt;
Begin
  B := 1 + F Mod 2;
  FQ(X - W, Top, X + W, Top, X + W + B, Top + H, X - W + B, Top + H, Col(R_WHITE, 5));
  FQ(X, Top, X + W, Top, X + W + B, Top + H, X + B, Top + H, Col(R_WHITE, 6));
  FL(X - W, Top, X + W, Top, 1, WD(2));
  If Emblem = 1 Then
  Begin
    FR(X - 1 + B Div 2, Top + 1, X + 1 + B Div 2, Top + H - 1, T1(5));
    FR(X - W + 1 + B Div 2, Top + H Div 2 - 1, X + W - 1 + B Div 2, Top + H Div 2, T1(5));
  End
  Else If Emblem = 2 Then
  Begin
    FR(X - W + 1, Top + 1, X + W, Top + 2, T1(5));
    FR(X - W + 2, Top + H - 2, X + W + B, Top + H - 1, T2(5));
  End;
End;

Procedure Lateen(X, Top, H, W, F : LongInt);
Begin
  FT(X, Top, X + 1 + F Mod 2, Top + H, X - W, Top + H, Col(R_WHITE, 6));
  FL(X + 2, Top - 1, X - W - 1, Top + H + 1, 1, WD(2));
End;

Procedure Rigging(X1, X2, Mx, Top : LongInt);
Begin
  FL(Mx, Top, X1, -6, 1, GR(4));
  FL(Mx, Top, X2, -7, 1, GR(4));
End;

Procedure Gunports(X1, X2, Y, N, F : LongInt);
Var K, X : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    X := X1 + (X2 - X1) * K Div MaxI(1, N - 1);
    FR(X, Y, X + 1, Y + 1, BK(0));
    FP(X + 1, Y, STL(2));
    If F = 4 Then
    Begin
      FD(X + 1, Y + 3, 1, Col(R_GOLD, 7));
      FD(X + 1, Y + 6, 2, Col(R_WHITE, 5));
    End;
  End;
End;

Procedure Oars(X1, X2, Y, N, F : LongInt);
Var K, X, D : LongInt;
Begin
  If F Mod 2 = 0 Then D := 3 Else D := -2;
  For K := 0 To N - 1 Do
  Begin
    X := X1 + (X2 - X1) * K Div MaxI(1, N - 1);
    FL(X, Y, X + D, Y + 7, 1, WD(5));
  End;
End;

Procedure SteelHull(X1, X2, Deck, B : LongInt);
Begin
  FQ(X1 + 1, 1, X2 - 7, 1, X2, Deck, X1, Deck, Col(B, 3));
  FQ(X1 + 1, 1, X2 - 7, 1, X2 - 6, -1, X1 + 1, -1, Col(R_RED, 2));
  FL(X1, Deck, X2, Deck, 1, Col(B, 6));
  FL(X1 + 2, Deck + 2, X2 - 4, Deck + 2, 1, Col(B, 4));
End;

Procedure Funnel(X, W, H, Base, F : LongInt);
Begin
  FR(X - W, Base - H, X + W, Base, BK(3));
  FR(X - W, Base - H, X + W, Base - H + 1, BK(1));
  FR(X - W, Base - H + 2, X + W, Base - H + 3, T1(5));
  FD(X - 2 - F Mod 4, Base - H - 2, 2, GR(5));
  FD(X - 5 - F Mod 4 * 2, Base - H - 4, 3, GR(4));
  FD(X - 9 - F Mod 4 * 2, Base - H - 5, 3, GR(3));
End;

Procedure Turret(X, Y, S, B, F : LongInt);
Begin
  FO(X, Y, S + 1, S Div 2 + 1, Col(B, 5));
  FR(X - S, Y - S Div 2, X + S, Y, Col(B, 4));
  FL(X + S - 1, Y - 1, X + S + 5 + S, Y - 2, 1, Col(B, 2));
  If S >= 3 Then FL(X + S - 1, Y - 2, X + S + 5 + S, Y - 3, 1, Col(B, 2));
  If F = 4 Then
  Begin
    FD(X + S + 7 + S, Y - 2, 2, Col(R_GOLD, 7));
    FD(X + S + 11 + S, Y - 4, 3, Col(R_WHITE, 5));
  End;
End;

Procedure Plane(X, Y : LongInt);
Begin
  FL(X - 3, Y, X + 3, Y, 1, GR(5));
  FL(X, Y - 2, X, Y + 2, 1, GR(6));
  FP(X + 3, Y, GR(7));
End;

Procedure Ship(Fg, F : LongInt);
Var B : LongInt;
Begin
  At(0, 0);
  B := R_STEEL;
  Case Fg Of
    FG_TRIREME :
      Begin
        Wake(-18, 20, F);
        Oars(-12, 12, -1, 7, F);
        WoodHull(-18, 20, -5, 3, 2);
        FL(18, -3, 23, -1, 2, GD(4));                 { eperon de bronze }
        FD(15, -6, 1, Col(R_WHITE, 7)); FP(15, -6, BK(0));
        Mast(0, -24, -5);
        SquareSail(0, -22, 7, 12, F, 2);
        Rigging(-16, 18, 0, -24);
        FL(-18, -8, -21, -13, 1, WD(4));
        Flag(0, -30, F);
      End;
    FG_GALLEY :
      Begin
        Wake(-20, 22, F);
        Oars(-14, 14, -2, 9, F);
        Oars(-12, 12, 0, 8, F + 1);
        WoodHull(-20, 22, -7, 5, 3);
        FR(-20, -14, -12, -12, WD(4)); FR(-19, -16, -13, -14, T1(4));
        Mast(1, -30, -7);
        SquareSail(1, -28, 9, 14, F, 1);
        Rigging(-18, 20, 1, -30);
        Flag(1, -36, F);
      End;
    FG_GALLEASS :
      Begin
        Wake(-22, 24, F);
        Oars(-14, 14, -1, 8, F);
        WoodHull(-22, 24, -8, 6, 4);
        Gunports(16, 21, -9, 2, F);
        Mast(-12, -26, -10); Mast(2, -32, -8); Mast(14, -26, -10);
        Lateen(-12, -24, 13, 9, F); Lateen(2, -30, 17, 11, F); Lateen(14, -24, 12, 8, F);
        Flag(2, -38, F);
      End;
    FG_CARAVEL :
      Begin
        Wake(-18, 20, F);
        WoodHull(-18, 20, -7, 6, 3);
        FR(-18, -15, -11, -13, WD(5));
        Mast(-9, -26, -9); Mast(4, -34, -7);
        Lateen(-9, -24, 14, 9, F);
        SquareSail(4, -31, 7, 10, F, 1);
        Lateen(4, -21, 12, 6, F);
        Rigging(-17, 19, 4, -34);
        Flag(4, -40, F);
      End;
    FG_GALLEON :
      Begin
        Wake(-22, 24, F);
        WoodHull(-22, 24, -8, 10, 5);
        FR(-22, -20, -12, -18, WD(5)); FR(-21, -24, -14, -20, WD(3)); FR(-20, -23, -15, -21, GD(5));
        FR(16, -15, 22, -13, WD(5));
        Gunports(-8, 14, -6, 6, F);
        Mast(-14, -30, -18); Mast(-1, -42, -8); Mast(12, -36, -10);
        Lateen(-14, -28, 12, 8, F);
        SquareSail(-1, -40, 9, 9, F, 1); SquareSail(-1, -29, 10, 11, F, 1);
        SquareSail(12, -34, 7, 8, F, 0); SquareSail(12, -24, 8, 9, F, 0);
        FL(12, -30, 27, -12, 1, WD(2));
        Rigging(-21, 25, -1, -42);
        Flag(-1, -48, F); Flag(-14, -36, F);
      End;
    FG_FRIGATE, FG_SHIPLINE :
      Begin
        Wake(-24, 26, F);
        WoodHull(-24, 26, -10, 6, 4);
        FR(-22, -9, 22, -8, Col(R_WHITE, 6));
        Gunports(-19, 20, -9, 9, F);
        If Fg = FG_SHIPLINE Then
        Begin
          FR(-22, -14, 22, -13, Col(R_GOLD, 5));
          Gunports(-19, 20, -14, 9, F);
        End;
        Mast(-14, -38, -10); Mast(0, -46, -10); Mast(13, -40, -10);
        SquareSail(-14, -36, 7, 8, F, 0); SquareSail(-14, -27, 8, 9, F, 0);
        SquareSail(0, -44, 8, 8, F, 0); SquareSail(0, -35, 9, 9, F, 0); SquareSail(0, -25, 10, 9, F, 0);
        SquareSail(13, -38, 7, 8, F, 0); SquareSail(13, -29, 8, 9, F, 0);
        FL(13, -34, 31, -13, 1, WD(2));
        FT(14, -31, 30, -14, 18, -15, Col(R_WHITE, 6));
        Rigging(-23, 27, 0, -46);
        Flag(0, -52, F); Flag(-22, -16, F);
      End;
    FG_IRONCLAD :
      Begin
        Wake(-20, 22, F);
        SteelHull(-20, 22, -5, R_ROCK);
        FQ(-10, -5, 10, -5, 7, -11, -7, -11, Col(R_ROCK, 4));
        Gunports(-6, 5, -9, 3, F);
        Funnel(-1, 2, 9, -11, F);
        Mast(9, -24, -5); FL(5, -20, 13, -20, 1, WD(2));
        Flag(-17, -14, F);
      End;
    FG_DESTROYER :
      Begin
        Wake(-24, 26, F);
        SteelHull(-24, 26, -6, B);
        FR(-6, -11, 8, -6, Col(B, 5)); FR(4, -15, 8, -11, Col(B, 6));
        FR(5, -14, 8, -13, Col(R_CYAN, 5));
        Funnel(-2, 2, 7, -11, F); Funnel(-8, 2, 6, -11, F);
        Turret(15, -7, 2, B, F); Turret(-17, -7, 2, B, F);
        Mast(6, -26, -15); FL(3, -22, 9, -22, 1, STL(2));
        Flag(-22, -14, F);
      End;
    FG_CRUISER :
      Begin
        Wake(-26, 28, F);
        SteelHull(-26, 28, -7, B);
        FR(-10, -12, 10, -7, Col(B, 5)); FR(2, -17, 9, -12, Col(B, 6)); FR(3, -16, 9, -15, Col(R_CYAN, 5));
        Funnel(-3, 2, 8, -12, F); Funnel(-8, 2, 8, -12, F);
        Turret(17, -8, 3, B, F); Turret(-19, -8, 3, B, F); Turret(12, -12, 2, B, F);
        Mast(5, -30, -17); FL(1, -25, 9, -25, 1, STL(2)); FL(5, -30, -24, -9, 1, GR(4));
        Flag(-24, -15, F);
      End;
    FG_BATTLESHIP :
      Begin
        Wake(-28, 30, F);
        SteelHull(-28, 30, -8, B);
        FQ(-12, -8, 12, -8, 10, -14, -10, -14, Col(B, 5));
        FR(-2, -26, 6, -14, Col(B, 5)); FR(0, -30, 5, -26, Col(B, 6)); FR(1, -29, 5, -28, Col(R_CYAN, 5));
        FR(-1, -22, 6, -21, Col(B, 3));
        Funnel(-6, 3, 8, -14, F);
        Turret(19, -9, 4, B, F); Turret(12, -14, 3, B, F); Turret(-20, -9, 4, B, F);
        Mast(3, -38, -30); FL(-1, -35, 7, -35, 1, STL(2)); FL(3, -38, -26, -10, 1, GR(4)); FL(3, -38, 28, -10, 1, GR(4));
        Flag(-26, -16, F);
      End;
    FG_CARRIER :
      Begin
        Wake(-30, 30, F);
        SteelHull(-28, 26, -7, B);
        FQ(-30, -7, 30, -7, 32, -10, -30, -10, Col(B, 5));
        FL(-28, -9, 28, -9, 1, Col(R_WHITE, 6));
        FR(-24, -9, 26, -9, Col(B, 4));
        FL(-20, -9, -16, -9, 1, Col(R_GOLD, 6)); FL(-6, -9, -2, -9, 1, Col(R_GOLD, 6)); FL(8, -9, 12, -9, 1, Col(R_GOLD, 6));
        FR(6, -20, 12, -10, Col(B, 5)); FR(7, -24, 11, -20, Col(B, 6)); FR(8, -19, 12, -18, Col(R_CYAN, 5));
        FL(9, -30, 9, -24, 1, STL(2)); FL(6, -27, 12, -27, 1, STL(2));
        Plane(-22, -11); Plane(-14, -11); Plane(-6, -11); Plane(18, -11);
        If F = 4 Then Begin Plane(26, -18); Plane(32, -22); End;
        Flag(-27, -17, F);
      End;
    FG_SUB :
      Begin
        Wake(-20, 20, F);
        FO(0, -1, 20, 3, BK(3)); FO(0, -2, 19, 1, BK(4));
        FR(-3, -9, 4, -2, BK(4)); FR(-3, -9, 4, -8, BK(5));
        FL(0, -14, 0, -9, 1, STL(3));
        FL(9, -4, 13, -5, 1, STL(3));
        FR(-1, -7, 2, -6, T1(5));
        If F = 4 Then Begin FL(14, 2, 30, 2, 1, Col(R_WHITE, 7)); FD(30, 2, 1, Col(R_WHITE, 7)); End;
      End;
    FG_NUKESUB :
      Begin
        Wake(-26, 26, F);
        FO(0, -1, 26, 4, BK(2)); FO(0, -3, 25, 1, BK(3));
        FQ(-3, -14, 5, -14, 6, -3, -4, -3, BK(3));
        FL(-6, -10, 8, -10, 1, BK(4));
        FL(1, -18, 1, -14, 1, STL(4));
        FR(-1, -8, 3, -7, T1(5));
        FT(-26, -2, -22, -8, -22, -2, BK(3));
        If F = 4 Then Begin FL(2, -16, 6, -30, 2, Col(R_WHITE, 7)); FD(6, -31, 2, Col(R_ORANGE, 7)); FD(1, -12, 4, Col(R_GRAY, 6)); End;
      End;
    FG_MISSILE :
      Begin
        Wake(-26, 28, F);
        SteelHull(-26, 28, -7, B);
        FQ(-10, -7, 10, -7, 8, -18, -7, -18, Col(B, 5));
        FQ(-4, -18, 6, -18, 4, -25, -2, -25, Col(B, 6));
        FR(-1, -22, 4, -21, Col(R_CYAN, 4));
        FL(1, -33, 1, -25, 1, STL(2)); FO(1, -31, 3, 1, STL(5));
        FR(13, -9, 20, -7, Col(B, 2)); FR(-20, -9, -13, -7, Col(B, 2));
        Turret(22, -8, 2, B, F);
        If F = 4 Then Begin FL(16, -10, 18, -26, 2, Col(R_WHITE, 7)); FD(18, -28, 2, Col(R_ORANGE, 7)); FD(16, -11, 4, Col(R_GRAY, 6)); End;
        Flag(-24, -14, F);
      End;
    FG_WORKBOAT :
      Begin
        Wake(-10, 12, F);
        WoodHull(-10, 12, -4, 2, 2);
        FR(-6, -10, -1, -4, WD(5)); FR(-5, -9, -2, -7, Col(R_CYAN, 5));
        Mast(4, -16, -4);
        FL(4, -15, 12, -6, 1, WD(4));
        FL(12, -6, 15, 1, 1, GR(5)); FL(10, -6, 13, 1, 1, GR(5));
        FO(14, 1, 3, 1, GR(4));
        MSkin := 0; MTunic := TU_BROWN; MHelm := HM_WIDE;
        At(1, -4); FD(0, -6, 1, SK(4)); FR(-1, -5, 1, -2, T1(5));
      End;
    FG_CARGO :
      Begin
        Wake(-18, 20, F);
        WoodHull(-18, 20, -7, 5, 3);
        FR(-6, -11, 0, -7, WD(4)); FR(2, -10, 8, -7, WD(5)); FR(-4, -14, 2, -11, WD(3));
        FR(-5, -12, -1, -12, T1(5));
        Mast(-10, -24, -9); Mast(6, -30, -7);
        SquareSail(-10, -22, 6, 9, F, 2); SquareSail(6, -28, 7, 11, F, 2);
        Rigging(-17, 19, 6, -30);
        Flag(6, -36, F);
      End;
    FG_TRANSPORT :
      Begin
        Wake(-24, 26, F);
        SteelHull(-24, 26, -7, B);
        FR(-12, -13, 12, -7, Col(B, 5));
        FR(-10, -11, 10, -10, BK(2));
        FR(2, -18, 9, -13, Col(B, 6)); FR(3, -17, 9, -16, Col(R_CYAN, 5));
        Funnel(-4, 3, 8, -13, F);
        FR(-20, -9, -14, -7, T1(5)); FR(16, -9, 22, -7, T1(5));
        Mast(14, -24, -7); Mast(-16, -22, -7);
        Flag(-22, -14, F);
      End;
  End;
End;

{ ---- escouades ---- }

Const
  LK_MEN = 0; LK_RIDERS = 1; LK_CHARIOT = 2; LK_ELEPH = 3; LK_CAMEL = 4; LK_CATA = 5; LK_TREB = 6; LK_CANNON = 7;
  LK_ARTY = 8; LK_GATLING = 9; LK_MG = 10; LK_ROCKET = 11; LK_LANDSHIP = 12; LK_TANK = 13; LK_MTANK = 14;
  LK_IFV = 15; LK_ROBOT = 16; LK_SHIP = 17; LK_SETTLER = 18; LK_WORKER = 19; LK_CIVIL = 20; LK_CARAVAN = 21;
  LK_GREAT = 22;

Var
  LayKind, LayN, LayCoat, LayBard : LongInt;

Procedure SetStyle(Fg : LongInt);
Begin
  MHelm := HM_HAIR; MWeap := WP_NONE; MShield := SH_NONE; MArmor := AM_NONE; MLegs := LG_BARE;
  MTunic := TU_TEAM; MSkin := 0; MCape := 0; MPack := 0;
  LayKind := LK_MEN; LayN := 3; LayCoat := R_WOOD; LayBard := 0;
  Case Fg Of
    FG_SETTLER : Begin LayKind := LK_SETTLER; MHelm := HM_WIDE; MWeap := WP_STAFF; MLegs := LG_BROWN; MPack := 1; End;
    FG_WORKER : Begin LayKind := LK_WORKER; MHelm := HM_LEATHER; MWeap := WP_PICK; MLegs := LG_BROWN; MTunic := TU_BROWN; End;
    FG_CARAVAN : Begin LayKind := LK_CARAVAN; MHelm := HM_HOOD; MWeap := WP_STAFF; MArmor := AM_ROBE; MLegs := LG_BROWN; End;
    FG_MISSION : Begin LayKind := LK_CIVIL; MHelm := HM_HAIR; MWeap := WP_BOOK; MArmor := AM_ROBE; MLegs := LG_BROWN; End;
    FG_INQUIS : Begin LayKind := LK_CIVIL; MHelm := HM_HOOD; MWeap := WP_BOOK; MArmor := AM_ROBE; MLegs := LG_BROWN; MTunic := TU_BROWN; End;
    FG_ARCHEO : Begin LayKind := LK_CIVIL; MHelm := HM_WIDE; MWeap := WP_SHOVEL; MLegs := LG_KHAKI; MTunic := TU_KHAKI; MPack := 1; End;
    FG_GREAT : Begin LayKind := LK_GREAT; MHelm := HM_HAIR; MWeap := WP_STAFF; MArmor := AM_ROBE; MLegs := LG_WHITE; MCape := 1; End;
    FG_SCOUT : Begin LayN := 2; MHelm := HM_FEATHER; MWeap := WP_BOW; MLegs := LG_BROWN; MTunic := TU_BROWN; MPack := 1; End;
    FG_WARRIOR : Begin MHelm := HM_BAND; MWeap := WP_CLUB; MShield := SH_NONE; MArmor := AM_LEATHER; MLegs := LG_BARE; End;
    FG_ARCHER : Begin MHelm := HM_LEATHER; MWeap := WP_BOW; MArmor := AM_LEATHER; MLegs := LG_BARE; End;
    FG_SPEAR : Begin MHelm := HM_BRONZE; MWeap := WP_SPEAR; MShield := SH_ROUND; MArmor := AM_LEATHER; End;
    FG_HOPLITE : Begin MHelm := HM_BRONZE; MWeap := WP_SPEAR; MShield := SH_HOPLON; MArmor := AM_CUIRASS; MCape := 1; End;
    FG_SWORD : Begin MHelm := HM_CONE; MWeap := WP_SWORD; MShield := SH_ROUND; MArmor := AM_CHAIN; MLegs := LG_BROWN; End;
    FG_LEGION : Begin MHelm := HM_GALEA; MWeap := WP_SWORD; MShield := SH_SCUTUM; MArmor := AM_CUIRASS; End;
    FG_SAMURAI : Begin MHelm := HM_KABUTO; MWeap := WP_KATANA; MArmor := AM_PLATE; MLegs := LG_TEAM; End;
    FG_PIKE : Begin MHelm := HM_MORION; MWeap := WP_PIKE; MArmor := AM_CUIRASS; MLegs := LG_TEAM; End;
    FG_TERCIO : Begin MHelm := HM_MORION; MWeap := WP_MUSKET; MArmor := AM_CUIRASS; MLegs := LG_TEAM; End;
    FG_XBOW : Begin MHelm := HM_CONE; MWeap := WP_XBOW; MArmor := AM_CHAIN; MLegs := LG_BROWN; End;
    FG_MAA : Begin MHelm := HM_GREAT; MWeap := WP_AXE; MShield := SH_KITE; MArmor := AM_PLATE; MLegs := LG_STEEL; End;
    FG_MUSKET : Begin MHelm := HM_TRICORN; MWeap := WP_MUSKET; MArmor := AM_COAT; MLegs := LG_WHITE; End;
    FG_MINUTE : Begin MHelm := HM_TRICORN; MWeap := WP_MUSKET; MTunic := TU_BROWN; MLegs := LG_BROWN; End;
    FG_RIFLE : Begin MHelm := HM_SHAKO; MWeap := WP_RIFLE; MArmor := AM_COAT; MLegs := LG_GRAY; End;
    FG_INFANTRY : Begin MHelm := HM_BRODIE; MWeap := WP_RIFLE; MTunic := TU_KHAKI; MLegs := LG_KHAKI; MArmor := AM_WEBBING; MPack := 1; End;
    FG_MECH : Begin LayKind := LK_IFV; End;
    FG_HORSEMAN : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_BRONZE; MWeap := WP_SPEAR; MShield := SH_ROUND; MCape := 1; End;
    FG_KNIGHT : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_GREAT; MWeap := WP_LANCE; MShield := SH_KITE; MArmor := AM_PLATE; LayBard := 1; LayCoat := R_GRAY; End;
    FG_LANCER : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_SHAKO; MWeap := WP_LANCE; MArmor := AM_COAT; LayCoat := R_DIRT; End;
    FG_CAVALRY : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_KEPI; MWeap := WP_SABER; MArmor := AM_COAT; LayCoat := R_BLACK; End;
    FG_COSSACK : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_FUR; MWeap := WP_SABER; MArmor := AM_COAT; LayCoat := R_DIRT; End;
    FG_KESHIK : Begin LayKind := LK_RIDERS; LayN := 2; MHelm := HM_FUR; MWeap := WP_BOW; MArmor := AM_LEATHER; LayCoat := R_PLAINS; End;
    FG_CHARIOT : Begin LayKind := LK_CHARIOT; LayN := 1; MHelm := HM_BAND; MWeap := WP_BOW; End;
    FG_ELEPHANT : Begin LayKind := LK_ELEPH; MHelm := HM_BAND; MWeap := WP_SPEAR; End;
    FG_CAMEL : Begin LayKind := LK_CAMEL; MHelm := HM_HOOD; MWeap := WP_BOW; MArmor := AM_ROBE; End;
    FG_CATAPULT : Begin LayKind := LK_CATA; MHelm := HM_LEATHER; MLegs := LG_BROWN; End;
    FG_TREBUCHET : Begin LayKind := LK_TREB; MHelm := HM_CONE; MLegs := LG_BROWN; MArmor := AM_LEATHER; End;
    FG_CANNON : Begin LayKind := LK_CANNON; MHelm := HM_TRICORN; MLegs := LG_WHITE; MArmor := AM_COAT; End;
    FG_ARTILLERY : Begin LayKind := LK_ARTY; MHelm := HM_BRODIE; MTunic := TU_KHAKI; MLegs := LG_KHAKI; End;
    FG_GATLING : Begin LayKind := LK_GATLING; MHelm := HM_KEPI; MLegs := LG_GRAY; MArmor := AM_COAT; End;
    FG_MG : Begin LayKind := LK_MG; MHelm := HM_M1; MTunic := TU_OLIVE; MLegs := LG_OLIVE; End;
    FG_ROCKET : Begin LayKind := LK_ROCKET; End;
    FG_LANDSHIP : Begin LayKind := LK_LANDSHIP; End;
    FG_TANK : Begin LayKind := LK_TANK; End;
    FG_MTANK : Begin LayKind := LK_MTANK; End;
    FG_ROBOT : Begin LayKind := LK_ROBOT; End;
  Else
    If (Fg = FG_WORKBOAT) Or (Fg = FG_CARGO) Or (Fg = FG_TRIREME) Or (Fg = FG_GALLEY) Or (Fg = FG_GALLEASS) Or
       (Fg = FG_CARAVEL) Or (Fg = FG_FRIGATE) Or (Fg = FG_IRONCLAD) Or (Fg = FG_DESTROYER) Or (Fg = FG_BATTLESHIP) Or
       (Fg = FG_SUB) Or (Fg = FG_SHIPLINE) Or (Fg >= FG_GALLEON) Then LayKind := LK_SHIP;
  End;
End;

{ figurine du servant d'un engin }
Procedure Crew(X, Y, F : LongInt);
Var W : LongInt;
Begin
  W := MWeap; MWeap := WP_NONE;
  If F >= 3 Then Man(X, Y, 1) Else Man(X, Y, 0);
  MWeap := W;
End;

{ dessine l'escouade Fg (image F) dans le canevas, ancre au centre bas }
Procedure DrawSquad(Fg, F : LongInt);
Var K, F2 : LongInt;
Begin
  SetStyle(Fg);
  At(0, 0);
  Case LayKind Of
    LK_MEN :
      Begin
        If LayN = 2 Then
        Begin
          Man(-6, -2, F); Man(7, 2, (F + Ord(F In [1, 2])) Mod 5);
        End
        Else
        Begin
          F2 := F;
          If F In [1, 2] Then F2 := 3 - F;
          Man(-10, -3, F); Man(10, -3, F2); Man(0, 3, F);
        End;
      End;
    LK_RIDERS :
      Begin
        Horse(-7, -2, F, LayCoat, LayBard); Rider(-7, -2, F);
        If LayCoat = R_WOOD Then K := R_DIRT Else K := LayCoat;
        Horse(8, 3, F + 1, K, LayBard); Rider(8, 3, F);
      End;
    LK_CHARIOT : Chariot(-4, 0, F);
    LK_ELEPH : Begin Elephant(0, 0, F); At(0, -8); Man(-1, -9, F); End;
    LK_CAMEL : Begin Camel(-6, -2, F); Rider(-7, 0, F); Camel(8, 3, F + 1); Rider(7, 5, F); End;
    LK_CATA : Begin Crew(-14, -2, F); Catapult(3, 0, F); End;
    LK_TREB : Begin Crew(-15, -2, F); Trebuchet(4, 0, F); End;
    LK_CANNON : Begin Crew(-14, -3, F); Cannon(3, 0, F, 0); Crew(13, 3, F); End;
    LK_ARTY : Begin Crew(-14, -3, F); Cannon(3, 0, F, 1); End;
    LK_GATLING : Begin Crew(-12, -2, F); Gatling(4, 1, F); End;
    LK_MG :
      Begin
        At(0, 0);
        FO(2, -2, 13, 3, Col(R_PLAINS, 3)); FO(2, -4, 11, 2, Col(R_PLAINS, 4));
        FO(-6, -5, 3, 2, Col(R_PLAINS, 5)); FO(4, -5, 3, 2, Col(R_PLAINS, 5));
        FL(2, -8, 12, -8, 2, BK(3)); FL(4, -8, 2, -3, 1, BK(2)); FL(4, -8, 7, -3, 1, BK(2));
        If F = 4 Then Begin FD(14, -8, 2, Col(R_GOLD, 7)); FD(17, -9, 2, Col(R_GRAY, 6)); End;
        MWeap := WP_NONE;
        At(-4, -2);
        FD(0, -8, 3, SK(4)); DrawHelmet; FR(-4, -6, 3, -3, TunicC(4));
        Man(-13, -3, 0);
      End;
    LK_ROCKET : RocketTruck(0, 0, F);
    LK_LANDSHIP : Landship(0, 0, F);
    LK_TANK : Tank(0, 0, F, 0);
    LK_MTANK : Tank(0, 0, F, 1);
    LK_IFV : Begin Ifv(2, 0, F); MHelm := HM_MODERN; MWeap := WP_ASSAULT; MTunic := TU_OLIVE; MLegs := LG_OLIVE; MArmor := AM_VEST; Man(-14, 2, F); End;
    LK_ROBOT : Robot(0, 0, F);
    LK_SHIP : Ship(Fg, F);
    LK_SETTLER :
      Begin
        At(6, -2);
        FShadow(0, 0, 10, 2);
        FL(-8, -6, 9, -8, 1, WD(2));
        FQ(-7, -14, 6, -14, 6, -6, -7, -6, WD(4));
        FO(-1, -15, 7, 4, Col(R_WHITE, 5)); FO(-1, -16, 6, 3, Col(R_WHITE, 6));
        FR(-5, -17, 3, -16, T1(5));
        Wheel(-2, -5, 4, WD(2));
        Man(-10, 2, F);
        MHelm := HM_HOOD; MWeap := WP_NONE; MArmor := AM_ROBE; MTunic := TU_TEAM; MPack := 0;
        Man(10, 4, F);
      End;
    LK_WORKER :
      Begin
        If F >= 3 Then Man(0, 0, F) Else Man(0, 0, F);
        MWeap := WP_SHOVEL; Man(-10, -3, (F + 2) Mod 5);
      End;
    LK_CIVIL : Man(0, 0, F);
    LK_CARAVAN :
      Begin
        Camel(2, 0, F);
        FR(-4, -22, 4, -17, WD(4)); FR(-3, -24, 2, -22, T1(5));
        Man(-12, -1, F);
      End;
    LK_GREAT :
      Begin
        At(0, 0);
        Ring(FX(0), FY(-16), FS(14), Col(R_GOLD, 7));
        Ring(FX(0), FY(-16), FS(13), Col(R_GOLD, 5));
        Man(0, 0, F);
      End;
  End;
End;

{ sprite d'unite (escouade complete), cree a la premiere demande }
Function UnitSprite(Fg, F, Z, Flip : LongInt) : LongInt;
Var Key, K, W, H : LongInt;
Begin
  Key := (1 Shl 28) Or (Fg Shl 8) Or (F Shl 4) Or (Z Shl 1) Or Flip;
  K := SprFind(Key);
  If K >= 0 Then
  Begin
    UnitSprite := K;
    Exit;
  End;
  { Z = NZOOM : echelle 5/4 ; NZOOM + 1 : echelle 2 (galerie, scenes de combat) }
  If Z < NZOOM Then GZ := ZS[Z] Else If Z = NZOOM Then GZ := 5 Else GZ := 8;
  If GZ <= 5 Then
  Begin
    W := MinI(160, 80 * GZ Div 4 * 2);
    H := MinI(128, 66 * GZ Div 4 + 8);
  End
  Else
  Begin
    W := 256; H := 192;
  End;
  PushTarget;
  CanBegin(W, H);
  Gx0 := W Div 2; Gy0 := H - 1 - 6 * GZ Div 4;
  If Flip <> 0 Then GDir := -1 Else GDir := 1;
  DrawSquad(Fg, F);
  GDir := 1;
  UnitSprite := CanStore(Key, Gx0, Gy0);
  PopTarget;
End;

{ ==================================================================== }
{ Partie 20 : decor (arbres, montagnes, merveilles naturelles),         }
{ amenagements, ressources, villes                                      }
{ ==================================================================== }

Const
  DC_TREE = 0; DC_PINE = 1; DC_SNOWPINE = 2; DC_JUNGLE = 3; DC_PALM = 4; DC_MOUNT = 5; DC_SNOWMT = 6; DC_REED = 7;
  DC_ROCK = 8; DC_BUSH = 9; DC_ICE = 10; DC_NW = 11; DC_IMP = 12; DC_RES = 13; DC_HOUSE = 14; DC_WALL = 15;
  DC_LAND = 16; DC_CAMP = 17; DC_RUINS = 18; DC_FIRE = 19; DC_FISHB = 20;
  { styles des maisons }
  HS_MUD = 0; HS_CLASSIC = 1; HS_MEDIEVAL = 2; HS_RENAIS = 3; HS_INDUS = 4; HS_MODERN = 5;

Procedure Tree(V : LongInt);
Begin
  At(0, 0);
  FShadow(1, 0, 5, 1);
  FL(0, 0, 0, -6, 2, WD(2));
  FB(-2, -9, 4, 4, R_FOLI, 3 + V Mod 2);
  FB(2, -10, 4, 4, R_FOLI, 4);
  FB(0, -13, 4, 4, R_FOLI, 5);
  FP(-1, -14, Col(R_GRASS, 7));
End;

Procedure Pine(Snow : LongInt);
Begin
  At(0, 0);
  FShadow(1, 0, 4, 1);
  FL(0, 0, 0, -3, 1, WD(2));
  FT(-5, -3, 5, -3, 0, -9, Col(R_FOLI, 2));
  FT(-4, -7, 4, -7, 0, -13, Col(R_FOLI, 3));
  FT(-3, -11, 3, -11, 0, -17, Col(R_FOLI, 4));
  FT(0, -3, 5, -3, 0, -9, Col(R_FOLI, 1));
  If Snow <> 0 Then
  Begin
    FT(-2, -14, 2, -14, 0, -17, Col(R_WHITE, 7));
    FL(-4, -7, -1, -8, 1, Col(R_WHITE, 6)); FL(-5, -3, -2, -4, 1, Col(R_WHITE, 6));
  End;
End;

Procedure JungleTree(V : LongInt);
Begin
  At(0, 0);
  FShadow(1, 0, 6, 1);
  FL(0, 0, 1, -9, 2, WD(1));
  FB(-3, -10, 5, 3, R_JUNGLE, 3);
  FB(3, -11, 5, 3, R_JUNGLE, 4);
  FB(0, -14, 5, 3, R_JUNGLE, 5);
  FL(1, -12, 7, -8, 1, Col(R_GRASS, 5)); FL(-1, -12, -7, -8, 1, Col(R_GRASS, 4));
  If V Mod 3 = 0 Then FP(2, -13, Col(R_RED, 6));
End;

Procedure Palm;
Begin
  At(0, 0);
  FShadow(2, 0, 4, 1);
  FL(0, 0, 2, -6, 1, WD(4)); FL(2, -6, 3, -12, 1, WD(3));
  FL(3, -12, 9, -9, 1, Col(R_GRASS, 4)); FL(3, -12, -3, -9, 1, Col(R_GRASS, 4));
  FL(3, -12, 7, -15, 1, Col(R_GRASS, 5)); FL(3, -12, -1, -15, 1, Col(R_GRASS, 5));
  FL(3, -12, 3, -16, 1, Col(R_GRASS, 6));
  FD(3, -11, 1, WD(2));
End;

{ montagne : deux sommets, faces eclairee et ombree, neige }
Procedure Mountain(V, Snow : LongInt);
Var H, W, H2 : LongInt;
Begin
  At(0, 0);
  H := 42 + V Mod 3 * 5; W := 26; H2 := 30 + V Mod 2 * 4;
  FShadow(6, 1, 30, 4);
  { second sommet en arriere (a gauche) }
  FT(-30, 2, 6, 2, -13, -H2, Col(R_ROCK, 3));
  FT(-13, -H2, 6, 2, -4, 2, Col(R_ROCK, 1));
  FL(-13, -H2, -18, -H2 Div 2, 1, Col(R_ROCK, 5));
  { troisieme sommet (a droite, plus bas) }
  FT(10, 2, 34, 2, 24, -H2 + 8, Col(R_ROCK, 2));
  FT(24, -H2 + 8, 34, 2, 28, 2, Col(R_ROCK, 1));
  { sommet principal : face eclairee a gauche, face a l'ombre a droite }
  FT(-W + 6, 2, 5, -H, 5, 2, Col(R_ROCK, 5));
  FT(5, -H, W + 10, 2, 5, 2, Col(R_ROCK, 3));
  FT(5, -H, 14, -H Div 2, 5, 2, Col(R_ROCK, 2));
  { aretes et ravines }
  FL(5, -H, -1, -H Div 2, 1, Col(R_ROCK, 7));
  FL(-1, -H Div 2, -8, -6, 1, Col(R_ROCK, 6));
  FL(5, -H, 14, -H Div 2, 1, Col(R_ROCK, 1));
  FL(14, -H Div 2, 20, -4, 1, Col(R_ROCK, 1));
  FL(-10, -8, -4, -18, 1, Col(R_ROCK, 4));
  FL(9, -14, 12, -24, 1, Col(R_ROCK, 4));
  FL(-16, -4, -12, -10, 1, Col(R_ROCK, 4));
  If Snow <> 0 Then
  Begin
    FT(-2, -H + 14, 5, -H, 5, -H + 14, Col(R_WHITE, 7));
    FT(5, -H, 12, -H + 14, 5, -H + 14, Col(R_WHITE, 5));
    FT(-2, -H + 14, 2, -H + 19, 5, -H + 14, Col(R_WHITE, 6));
    FT(5, -H + 14, 9, -H + 18, 12, -H + 14, Col(R_WHITE, 4));
    FT(-18, -H2 + 9, -13, -H2, -8, -H2 + 9, Col(R_WHITE, 6));
    FT(-13, -H2, -8, -H2 + 9, -11, -H2 + 12, Col(R_WHITE, 4));
  End;
  { eboulis et touffes au pied }
  FO(-12, 0, 8, 2, Col(R_GRASS, 2)); FO(20, 1, 7, 2, Col(R_GRASS, 2));
  FD(-20, 0, 2, Col(R_ROCK, 4)); FD(26, 1, 2, Col(R_ROCK, 3)); FD(2, 1, 2, Col(R_ROCK, 4));
End;

Procedure Reed;
Begin
  At(0, 0);
  FL(0, 0, -1, -6, 1, Col(R_GRASS, 4)); FL(1, 0, 2, -7, 1, Col(R_GRASS, 5)); FL(-1, 0, -3, -5, 1, Col(R_GRASS, 3));
  FR(1, -8, 2, -6, WD(3));
End;

Procedure RockS;
Begin
  At(0, 0);
  FB(0, -2, 3, 2, R_ROCK, 4); FB(3, -1, 2, 1, R_ROCK, 3);
End;

Procedure Bush;
Begin
  At(0, 0);
  FB(0, -2, 3, 2, R_FOLI, 4); FB(2, -3, 2, 2, R_FOLI, 5);
End;

Procedure IceBlock(V : LongInt);
Begin
  At(0, 0);
  FQ(-6, 0, 6, 0, 4, -5 - V Mod 3, -5, -4, Col(R_WHITE, 7));
  FQ(6, 0, 8, -2, 6, -6 - V Mod 3, 4, -5 - V Mod 3, Col(R_CYAN, 6));
End;

{ merveilles naturelles (une par numero) }
Procedure NatWonder(N : LongInt);
Var K : LongInt;
Begin
  At(0, 0);
  Case N Of
    0 :
      Begin  { mont Fuji : cone parfait enneige }
        FShadow(3, 0, 26, 3);
        FT(-26, 0, 0, -38, 26, 0, Col(R_ROCK, 4));
        FT(0, -38, 26, 0, 6, 0, Col(R_ROCK, 2));
        FT(-11, -22, 0, -38, 11, -22, Col(R_WHITE, 7));
        FT(0, -38, 11, -22, 3, -22, Col(R_WHITE, 5));
        For K := 0 To 4 Do FT(-11 + K * 5, -22, -8 + K * 5, -18 + K Mod 2 * 2, -6 + K * 5, -22, Col(R_WHITE, 6));
        FR(-3, -38, 3, -37, Col(R_ROCK, 3));
      End;
    1 :
      Begin  { Kilimandjaro : sommet plat et neige, pentes vertes }
        FShadow(3, 0, 26, 3);
        FQ(-26, 0, -8, -30, 8, -30, 26, 0, Col(R_ROCK, 4));
        FQ(4, -30, 8, -30, 26, 0, 8, 0, Col(R_ROCK, 2));
        FQ(-10, -27, -8, -30, 8, -30, 10, -27, Col(R_WHITE, 7));
        FO(-14, -4, 12, 4, Col(R_FOLI, 3)); FO(12, -3, 10, 3, Col(R_FOLI, 2));
      End;
    2 :
      Begin  { Uluru : rocher rouge arrondi }
        FShadow(2, 0, 26, 3);
        FB(0, -9, 24, 10, R_ORANGE, 3);
        FR(-24, -2, 24, 0, Col(R_ORANGE, 1));
        For K := 0 To 5 Do FL(-16 + K * 6, -16 + AbsI(K - 2), -15 + K * 6, -4, 1, Col(R_ORANGE, 2));
      End;
    3 :
      Begin  { Grand Canyon : falaises en strates }
        For K := 0 To 4 Do
        Begin
          FQ(-28 + K * 2, -K * 4, 28 - K * 2, -K * 4, 26 - K * 2, -K * 4 - 4, -26 + K * 2, -K * 4 - 4, Col(R_ORANGE, 2 + K Mod 3));
          FR(-26 + K * 2, -K * 4 - 4, 26 - K * 2, -K * 4 - 4, Col(R_SAND, 5));
        End;
        FQ(-4, 0, 4, 0, 2, -20, -2, -20, Col(R_DIRT, 1));
        FL(0, -2, 1, -18, 1, Col(R_COAST, 5));
      End;
    4 :
      Begin  { Grande Barriere : coraux colores dans l'eau }
        For K := 0 To 11 Do
          FB(-24 + (K * 37) Mod 48, -2 - (K * 13) Mod 10, 3, 2, R_PINK + (K Mod 3) * 0, 3 + K Mod 4);
        For K := 0 To 6 Do FB(-20 + K * 7, -4 + K Mod 2 * 3, 2, 1, R_ORANGE, 5);
        For K := 0 To 4 Do FB(-16 + K * 8, -8 + K Mod 2 * 2, 2, 1, R_PURPLE, 5);
      End;
    5 :
      Begin  { geyser : panache de vapeur }
        FO(0, -1, 10, 3, Col(R_COAST, 5)); FO(0, -1, 7, 2, Col(R_CYAN, 6));
        For K := 0 To 6 Do FD(-1 + K Mod 2 * 2, -6 - K * 5, 3 + K Div 2, Col(R_WHITE, 7 - K Mod 2));
        FB(-14, -3, 5, 3, R_ROCK, 3); FB(14, -3, 5, 3, R_ROCK, 4);
      End;
    6 :
      Begin  { rocher de Gibraltar }
        FShadow(2, 0, 24, 3);
        FQ(-24, 0, -18, -30, -10, -34, 24, 0, Col(R_ROCK, 5));
        FT(-10, -34, 24, 0, 0, 0, Col(R_ROCK, 3));
        FO(-12, -20, 5, 3, Col(R_FOLI, 3)); FO(0, -10, 6, 3, Col(R_FOLI, 4));
      End;
  Else
    Begin  { chutes Victoria : falaise, rideau d'eau, brume }
      FQ(-26, 0, 26, 0, 24, -18, -24, -18, Col(R_ROCK, 3));
      FR(-24, -20, 24, -18, Col(R_FOLI, 3));
      FR(-14, -18, 14, 0, Col(R_WHITE, 6));
      For K := 0 To 6 Do FL(-12 + K * 4, -18, -12 + K * 4, 0, 1, Col(R_COAST, 6));
      For K := 0 To 4 Do FD(-12 + K * 6, -2, 4, Col(R_WHITE, 7));
    End;
  End;
End;

{ ---- amenagements ---- }

Procedure Furrows(X1, Y1, X2, Y2, C1, C2 : LongInt);
Var Y : LongInt;
Begin
  FQ(X1, Y1, X2, Y1, X2 + 3, Y2, X1 + 3, Y2, C1);
  Y := Y1 + 1;
  While Y < Y2 Do
  Begin
    FL(X1 + (Y - Y1) * 3 Div MaxI(1, Y2 - Y1), Y, X2 + (Y - Y1) * 3 Div MaxI(1, Y2 - Y1), Y, 1, C2);
    Y := Y + 2;
  End;
End;

Procedure SmallHouse(X, Y, Wall, Roof : LongInt);
Begin
  FR(X - 3, Y - 4, X + 2, Y, Wall);
  FR(X + 2, Y - 4, X + 4, Y - 1, DarkT[Wall]);
  FT(X - 4, Y - 4, X + 5, Y - 4, X, Y - 8, Roof);
  FR(X - 1, Y - 2, X, Y, WD(1));
End;

Procedure Animal(X, Y, Kind : LongInt);
Var C : LongInt;
Begin
  Case Kind Of
    0 : C := Col(R_WHITE, 6);
    1 : C := Col(R_WOOD, 3);
  Else C := Col(R_DIRT, 4);
  End;
  FO(X, Y - 2, 3, 1, C);
  FD(X + 3, Y - 3, 1, C);
  FL(X - 2, Y - 1, X - 2, Y, 1, BK(2)); FL(X + 2, Y - 1, X + 2, Y, 1, BK(2));
End;

{ ---- amenagements de la phase 3 : chacun son dessin ----
  Academie (observatoire a coupole et lunette), manufacture (ateliers a
  toit en dents de scie, cheminee qui fume), douane (entrepot, caisses,
  tonneaux, enseigne doree), citadelle (fort en etoile a tours crenelees),
  lieu de memoire (arc de triomphe et obelisque), lieu saint (temple a
  degres, coupole doree, flamme) et site de fouilles (N = 20 : fosse,
  piquets, cordeau, pelle et tessons). }
Procedure Improve3(N, V : LongInt);
Var K : LongInt;
Begin
  Case N Of
    I_ACADEMY :
      Begin
        FShadow(0, 4, 16, 3);
        FR(-15, 1, 15, 4, Col(R_WHITE, 4));
        FR(-13, -8, 13, 1, Col(R_WHITE, 6));
        FR(5, -8, 13, 1, Col(R_WHITE, 4));
        For K := 0 To 4 Do FR(-11 + K * 5, -7, -10 + K * 5, 0, Col(R_GRAY, 4));
        FR(-14, -10, 14, -8, Col(R_WHITE, 7));
        FD(0, -11, 7, Col(R_STEEL, 5));
        FD(-1, -12, 5, Col(R_STEEL, 6));
        FR(-8, -11, 8, -9, Col(R_WHITE, 7));
        FL(1, -14, 9, -20, 2, Col(R_STEEL, 2));
        FD(9, -20, 1, Col(R_CYAN, 6));
        FL(-1, -16, -1, -18, 1, Col(R_STEEL, 3));
        Flag(-12, -18, V);
      End;
    I_MANUF :
      Begin
        FShadow(0, 4, 17, 3);
        FR(-16, -6, 8, 4, Col(R_ROOF, 3));
        FR(-16, -6, 8, -5, Col(R_ROOF, 5));
        For K := 0 To 3 Do
        Begin
          FT(-16 + K * 6, -6, -10 + K * 6, -6, -10 + K * 6, -12, Col(R_ROCK, 3));
          FL(-10 + K * 6, -12, -10 + K * 6, -6, 1, Col(R_CYAN, 5));
        End;
        For K := 0 To 3 Do FR(-14 + K * 6, -2, -12 + K * 6, 1, Col(R_GOLD, 6));
        FR(-4, 0, 0, 4, WD(2));
        FR(9, -20, 13, 4, Col(R_ROOF, 2));
        FR(9, -20, 13, -19, Col(R_ROCK, 2));
        FD(12, -23, 3, Col(R_GRAY, 4));
        FD(15, -27, 4, Col(R_GRAY, 5));
        FD(19, -32, 4, Col(R_GRAY, 6));
        FR(-20, 2, -17, 4, STL(4)); FD(-18, 4, 1, BK(1));
      End;
    I_CUSTOMS :
      Begin
        FShadow(0, 4, 17, 3);
        FR(-15, -7, 3, 4, WD(4));
        For K := 0 To 5 Do FL(-14 + K * 3, -6, -14 + K * 3, 3, 1, WD(3));
        FT(-17, -7, 5, -7, -6, -15, Col(R_ROOF, 4));
        FR(-9, -3, -3, 4, WD(1));
        FD(-6, -11, 3, GD(6)); FD(-6, -11, 1, GD(3));
        FR(6, -2, 11, 3, WD(5)); FL(6, -2, 11, 3, 1, WD(3)); FL(11, -2, 6, 3, 1, WD(3));
        FR(11, 0, 16, 4, WD(4)); FR(8, -7, 13, -2, WD(3));
        FO(17, 2, 2, 3, WD(2)); FL(15, 1, 19, 1, 1, STL(3));
        FL(-18, 4, -18, -12, 1, WD(2)); FR(-18, -12, -14, -9, Col(R_TEAM1, 4));
      End;
    I_CITADEL :
      Begin
        FShadow(0, 5, 18, 3);
        FQ(-18, 4, 18, 4, 14, -4, -14, -4, Col(R_ROCK, 3));
        FT(-18, 4, -22, 0, -14, -4, Col(R_ROCK, 2)); FT(18, 4, 22, 0, 14, -4, Col(R_ROCK, 2));
        FR(-12, -12, 12, -2, Col(R_ROCK, 5));
        FR(-12, -12, 12, -11, Col(R_ROCK, 6));
        For K := 0 To 5 Do FR(-12 + K * 4, -14, -10 + K * 4, -12, Col(R_ROCK, 6));
        FR(-16, -16, -10, -2, Col(R_ROCK, 4)); FR(10, -16, 16, -2, Col(R_ROCK, 4));
        FR(-17, -18, -15, -16, Col(R_ROCK, 6)); FR(-13, -18, -11, -16, Col(R_ROCK, 6));
        FR(11, -18, 13, -16, Col(R_ROCK, 6)); FR(15, -18, 17, -16, Col(R_ROCK, 6));
        FR(-3, -7, 3, -2, BK(1)); FD(0, -7, 3, BK(1));
        FR(-14, -12, -13, -9, BK(2)); FR(13, -12, 14, -9, BK(2));
        Flag(0, -26, V);
      End;
    I_LANDMARK :
      Begin
        FShadow(0, 4, 16, 3);
        FR(-14, 1, 10, 4, Col(R_WHITE, 4));
        FR(-12, -14, -6, 1, Col(R_WHITE, 6)); FR(2, -14, 8, 1, Col(R_WHITE, 6));
        FR(-6, -14, 2, -8, Col(R_WHITE, 6));
        FD(-2, -7, 4, BK(2)); FR(-6, -7, 2, 1, BK(2));
        FR(-14, -18, 10, -14, Col(R_WHITE, 7));
        FR(-14, -19, 10, -18, GD(5));
        FL(-10, -11, -8, -11, 1, Col(R_GRAY, 5)); FL(4, -11, 6, -11, 1, Col(R_GRAY, 5));
        FD(-2, -21, 2, Col(R_STEEL, 4));
        FQ(13, 4, 18, 4, 17, -16, 14, -16, Col(R_SAND, 6));
        FT(14, -16, 17, -16, 15, -20, GD(6));
      End;
    I_HOLY :
      Begin
        FShadow(0, 5, 17, 3);
        FR(-16, 1, 16, 4, Col(R_WHITE, 3));
        FR(-13, -2, 13, 1, Col(R_WHITE, 4));
        FR(-10, -13, 10, -2, Col(R_WHITE, 6));
        For K := 0 To 4 Do FR(-9 + K * 4, -12, -8 + K * 4, -2, Col(R_WHITE, 7));
        FR(-11, -15, 11, -13, Col(R_WHITE, 7));
        FD(0, -16, 6, GD(5)); FD(-1, -17, 4, GD(7));
        FR(-7, -16, 7, -14, Col(R_WHITE, 7));
        FL(0, -22, 0, -27, 1, GD(6));
        FD(0, -29, 2, Col(R_ORANGE, 6)); FD(0, -30, 1, Col(R_GOLD, 7));
        FR(-2, -8, 1, -2, WD(1));
      End;
    20 :
      Begin
        { site de fouilles }
        FO(0, 1, 14, 6, Col(R_DIRT, 3));
        FO(0, 1, 11, 4, Col(R_DIRT, 1));
        FR(-6, 0, -2, 2, Col(R_DIRT, 5)); FR(2, -1, 7, 1, Col(R_DIRT, 4));
        FO(-3, 1, 2, 1, Col(R_WHITE, 7)); FO(4, 2, 2, 1, Col(R_ORANGE, 4));
        FL(-15, 3, -15, -6, 1, WD(4)); FL(15, 3, 15, -6, 1, WD(4));
        FL(0, -5, 0, -12, 1, WD(4));
        FL(-15, -5, 0, -11, 1, Col(R_WHITE, 6)); FL(0, -11, 15, -5, 1, Col(R_WHITE, 6));
        FL(10, 3, 16, -10, 1, WD(3)); FQ(8, 3, 12, 3, 11, 7, 7, 6, STL(5));
        FR(-14, 4, -9, 7, WD(5)); FL(-14, 4, -9, 4, 1, WD(6));
      End;
  End;
End;

Procedure Improvement(N, V : LongInt);
Var K : LongInt;
Begin
  At(0, 0);
  Case N Of
    I_FARM :
      Begin
        Furrows(-18, -4, -2, 4, Col(R_WHEAT, 5), Col(R_WHEAT, 3));
        Furrows(0, -6, 14, 2, Col(R_GRASS, 5), Col(R_GRASS, 3));
        Furrows(-8, 5, 8, 11, Col(R_PLAINS, 5), Col(R_DIRT, 4));
        FL(-19, 4, 16, 4, 1, WD(3));
        SmallHouse(13, 9, Col(R_WHITE, 5), Col(R_ROOF, 4));
      End;
    I_MINE :
      Begin
        FB(0, -2, 12, 6, R_DIRT, 3);
        FQ(-4, -1, 4, -1, 3, -8, -3, -8, BK(0));
        FL(-5, 0, -4, -9, 1, WD(4)); FL(5, 0, 4, -9, 1, WD(4)); FL(-5, -9, 5, -9, 2, WD(5));
        FL(-2, 1, -14, 6, 1, STL(4)); FL(2, 1, -10, 7, 1, STL(4));
        FR(-12, 2, -7, 5, WD(3)); FB(-10, 1, 2, 1, R_ROCK, 3);
        FB(9, 2, 3, 2, R_ROCK, 4);
      End;
    I_PASTURE :
      Begin
        For K := 0 To 6 Do FL(-16 + K * 5, 6 - K Mod 2, -16 + K * 5, 2 - K Mod 2, 1, WD(4));
        FL(-16, 3, 14, 2, 1, WD(5)); FL(-16, 5, 14, 4, 1, WD(5));
        FL(-16, -8, -16, 4, 1, WD(4)); FL(14, -8, 14, 4, 1, WD(4)); FL(-16, -8, 14, -8, 1, WD(5));
        Animal(-8, -1, V Mod 3); Animal(4, -3, V Mod 3); Animal(-2, 3, (V + 1) Mod 3);
      End;
    I_PLANT :
      Begin
        For K := 0 To 4 Do
        Begin
          FB(-14 + K * 7, -6, 2, 2, R_FOLI, 4); FB(-11 + K * 7, 0, 2, 2, R_FOLI, 5); FB(-14 + K * 7, 6, 2, 2, R_FOLI, 4);
        End;
        SmallHouse(14, 0, Col(R_WHITE, 6), Col(R_WOOD, 3));
      End;
    I_CAMP :
      Begin
        FT(-8, 2, 2, 2, -3, -8, WD(5)); FT(-3, -8, 2, 2, -1, 2, WD(3));
        FL(-3, -8, -4, -11, 1, WD(2)); FL(-3, -8, -1, -11, 1, WD(2));
        FL(6, 2, 6, -6, 1, WD(3)); FL(12, 2, 12, -6, 1, WD(3)); FL(6, -5, 12, -5, 1, WD(3));
        FR(7, -4, 11, -2, Col(R_DIRT, 5));
      End;
    I_QUARRY :
      Begin
        FQ(-14, 2, 12, 2, 10, -8, -12, -8, Col(R_ROCK, 5));
        FQ(-12, -8, 10, -8, 8, -12, -10, -12, Col(R_WHITE, 5));
        FR(-8, -4, -2, 0, Col(R_WHITE, 6)); FR(0, -5, 6, -1, Col(R_WHITE, 4)); FR(-4, -8, 2, -5, Col(R_WHITE, 7));
        FR(8, 2, 13, 5, Col(R_WHITE, 5));
      End;
    I_TPOST :
      Begin
        SmallHouse(-4, 4, WD(4), WD(2));
        FR(4, -2, 12, 2, WD(5)); FR(4, -4, 12, -3, Col(R_RED, 4));
        Flag(9, -14, V);
        FB(-12, 4, 2, 2, R_SAND, 5);
      End;
    I_OIL :
      Begin
        FL(-5, 4, 0, -16, 1, STL(3)); FL(5, 4, 0, -16, 1, STL(3));
        FL(-4, 0, 4, 0, 1, STL(3)); FL(-3, -6, 3, -6, 1, STL(3)); FL(-2, -11, 2, -11, 1, STL(3));
        FL(-4, 0, 3, -6, 1, STL(2)); FL(4, 0, -3, -6, 1, STL(2));
        FL(8, 3, 14, -4, 2, BK(3)); FD(14, -4, 2, BK(2)); FR(7, 0, 11, 4, Col(R_RED, 3));
      End;
    I_LUMBER :
      Begin
        FR(-8, -6, 6, 2, WD(4)); FR(6, -6, 9, 1, WD(2)); FT(-9, -6, 10, -6, 0, -12, WD(2));
        FD(9, -2, 3, STL(5));
        For K := 0 To 2 Do FL(-16, 4 - K * 2, -8, 4 - K * 2, 2, WD(5 - K Mod 2));
      End;
    I_FORT :
      Begin
        FQ(-16, 4, 16, 4, 12, -6, -12, -6, Col(R_DIRT, 4));
        FQ(-12, -6, 12, -6, 10, -9, -10, -9, Col(R_DIRT, 6));
        For K := 0 To 4 Do FR(-12 + K * 6, -12, -10 + K * 6, -9, Col(R_ROCK, 5));
        Flag(0, -22, V);
      End;
    I_FISH :
      Begin
        FQ(-8, 0, 6, 0, 9, -3, -10, -3, WD(3));
        FL(-1, -3, -1, -12, 1, WD(2)); FT(-1, -12, -1, -5, 5, -5, Col(R_WHITE, 6));
        FL(6, -2, 14, 2, 1, GR(5)); FL(-8, -2, -14, 2, 1, GR(5));
        FO(14, 2, 3, 1, GR(4)); FO(-14, 2, 3, 1, GR(4));
      End;
    I_BARBCAMP :
      Begin
        FT(-14, 2, -2, 2, -8, -10, WD(3)); FT(-8, -10, -2, 2, -5, 2, WD(1));
        FT(2, 0, 14, 0, 8, -9, Col(R_DIRT, 5)); FT(8, -9, 14, 0, 11, 0, Col(R_DIRT, 3));
        FL(-1, 4, -1, -16, 1, WD(2));
        FR(-1, -16, 6, -11, Col(R_RED, 3)); FD(2, -14, 1, Col(R_WHITE, 7));
        FD(4, 6, 2, Col(R_ORANGE, 6)); FD(4, 5, 1, Col(R_GOLD, 7)); FD(3, 1, 2, Col(R_GRAY, 5));
        If V >= 1 Then
        Begin
          { palissade de pieux }
          For K := 0 To 8 Do
          Begin
            FL(-18 + K * 4, 8, -18 + K * 4, 2, 1, WD(3 + K Mod 2));
            FT(-19 + K * 4, 2, -17 + K * 4, 2, -18 + K * 4, 0, WD(5));
          End;
          FL(-18, 5, 15, 5, 1, WD(2));
        End;
        If V >= 2 Then
        Begin
          { tour de guet et petit canon }
          FR(14, -14, 20, 6, WD(3)); FR(13, -16, 21, -14, WD(5));
          FL(13, -16, 17, -22, 1, WD(2)); FL(21, -16, 17, -22, 1, WD(2));
          FL(-20, 4, -12, 1, 2, BK(3)); FD(-17, 5, 2, WD(2));
        End;
      End;
    I_RUINS :
      Begin
        FR(-10, -10, -7, 2, Col(R_WHITE, 5)); FR(-10, -11, -6, -10, Col(R_WHITE, 6));
        FR(-2, -6, 1, 2, Col(R_WHITE, 4));
        FR(6, -14, 9, 2, Col(R_WHITE, 5)); FR(5, -15, 10, -14, Col(R_WHITE, 7));
        FL(-6, 3, 4, 4, 2, Col(R_WHITE, 4)); FB(12, 3, 3, 1, R_ROCK, 4); FB(-14, 3, 2, 1, R_ROCK, 5);
      End;
    I_ACADEMY, I_MANUF, I_CUSTOMS, I_CITADEL, I_LANDMARK, I_HOLY, 20 : Improve3(N, V);
  End;
End;

{ ---- icones des ressources (pastille) ---- }

Procedure ResIcon(R : LongInt);
Begin
  At(0, 0);
  FD(0, 0, 6, Col(R_WHITE, 7));
  FD(0, 0, 5, Col(R_BLACK, 1));
  Case R Of
    RS_WHEAT : Begin FL(-2, 3, 0, -3, 1, Col(R_WHEAT, 6)); FL(2, 3, 0, -3, 1, Col(R_WHEAT, 6)); FL(0, 3, 0, -4, 1, Col(R_WHEAT, 7)); End;
    RS_FISH : Begin FO(0, 0, 3, 1, Col(R_CYAN, 6)); FT(-3, 0, -5, -2, -5, 2, Col(R_CYAN, 5)); End;
    RS_CATTLE : Begin FO(0, 0, 3, 2, Col(R_WOOD, 4)); FD(3, -1, 1, Col(R_WOOD, 5)); FP(-2, -2, Col(R_WHITE, 7)); End;
    RS_SHEEP : Begin FO(0, 0, 3, 2, Col(R_WHITE, 7)); FD(3, -1, 1, BK(2)); End;
    RS_DEER : Begin FO(0, 1, 3, 1, Col(R_DIRT, 5)); FL(2, 0, 3, -4, 1, Col(R_WOOD, 5)); FL(3, -3, 5, -4, 1, Col(R_WOOD, 5)); End;
    RS_BANANA : Begin FO(0, 0, 3, 1, Col(R_GOLD, 7)); FO(1, -2, 2, 1, Col(R_GOLD, 6)); End;
    RS_STONE : Begin FB(-1, 1, 3, 2, R_ROCK, 5); FB(2, -1, 2, 2, R_ROCK, 4); End;
    RS_IRON : Begin FR(-3, -1, 3, 2, STL(4)); FR(-2, -2, 2, -1, STL(6)); End;
    RS_HORSE : Begin FO(0, 1, 3, 1, Col(R_WOOD, 4)); FL(2, 0, 4, -3, 1, Col(R_WOOD, 4)); FL(-2, 2, -2, 4, 1, Col(R_WOOD, 3)); End;
    RS_COAL : Begin FB(0, 0, 3, 3, R_BLACK, 3); End;
    RS_OIL : Begin FD(0, 1, 2, BK(1)); FT(-2, 1, 2, 1, 0, -4, BK(1)); FP(-1, 0, Col(R_WHITE, 5)); End;
    RS_ALU : Begin FR(-3, -2, 3, 2, Col(R_WHITE, 5)); FR(-3, -2, 3, -2, Col(R_WHITE, 7)); End;
    RS_URAN : Begin FD(0, 0, 3, Col(R_GREEN, 7)); FD(0, 0, 1, BK(1)); End;
    RS_GOLD : Begin FB(0, 0, 3, 2, R_GOLD, 5); End;
    RS_SILVER : Begin FB(0, 0, 3, 2, R_WHITE, 4); End;
    RS_GEMS : Begin FT(-3, -1, 3, -1, 0, 3, Col(R_CYAN, 6)); FQ(-2, -3, 2, -3, 3, -1, -3, -1, Col(R_CYAN, 7)); End;
    RS_SILK : Begin FQ(-3, 2, 1, -3, 3, -2, -1, 3, Col(R_PINK, 6)); End;
    RS_SPICE : Begin FD(-1, 1, 1, Col(R_RED, 5)); FD(1, -1, 1, Col(R_ORANGE, 6)); FD(1, 2, 1, Col(R_GOLD, 5)); End;
    RS_WINE : Begin FD(-1, 1, 1, Col(R_PURPLE, 4)); FD(1, 1, 1, Col(R_PURPLE, 5)); FD(0, -1, 1, Col(R_PURPLE, 4)); FL(0, -2, 1, -4, 1, Col(R_GRASS, 5)); End;
    RS_COTTON : Begin FD(-1, 0, 2, Col(R_WHITE, 7)); FD(2, 1, 1, Col(R_WHITE, 6)); End;
    RS_IVORY : Begin FL(-3, 2, 2, -3, 2, Col(R_WHITE, 7)); End;
    RS_SUGAR : Begin FL(-1, 3, -1, -3, 1, Col(R_GRASS, 6)); FL(1, 3, 2, -3, 1, Col(R_GRASS, 5)); End;
    RS_SALT : Begin FT(-3, 2, 3, 2, 0, -3, Col(R_WHITE, 7)); End;
    RS_MARBLE : Begin FR(-3, -2, 3, 2, Col(R_WHITE, 7)); FL(-2, -1, 2, 1, 1, Col(R_GRAY, 5)); End;
    RS_COPPER : Begin FB(0, 0, 3, 2, R_ORANGE, 4); End;
    RS_COCOA : Begin FO(0, 0, 2, 3, Col(R_WOOD, 4)); End;
    RS_CITRUS : Begin FD(-1, 1, 2, Col(R_ORANGE, 6)); FD(2, -1, 1, Col(R_GOLD, 7)); End;
    RS_PEARL : Begin FD(0, 0, 2, Col(R_WHITE, 7)); FP(-1, -1, Col(R_PINK, 7)); End;
  End;
End;

{ ---- maisons des villes ---- }

Procedure House(Style, V, Big : LongInt);
Var Wl, Rf, H, W, K : LongInt;
Begin
  At(0, 0);
  W := 4 + V Mod 2; H := 4 + V Mod 3;
  Case Style Of
    HS_MUD : Begin Wl := Col(R_SAND, 4 + V Mod 2); Rf := Col(R_WHEAT, 4); End;
    HS_CLASSIC : Begin Wl := Col(R_WHITE, 5 + V Mod 2); Rf := Col(R_ROOF, 4); End;
    HS_MEDIEVAL : Begin Wl := Col(R_WHITE, 4 + V Mod 2); Rf := Col(R_ROOF, 2 + V Mod 2); H := H + 1; End;
    HS_RENAIS : Begin Wl := Col(R_SAND, 6); Rf := Col(R_STEEL, 3); H := H + 2; End;
    HS_INDUS : Begin Wl := Col(R_ROOF, 3 + V Mod 2); Rf := Col(R_ROCK, 3); H := H + 2; End;
  Else
    Begin Wl := Col(R_STEEL, 4 + V Mod 3); Rf := Col(R_STEEL, 2); H := H + 4 + V Mod 4 * 3; End;
  End;
  If Big <> 0 Then
  Begin
    W := W + 2;
    If Style >= HS_INDUS Then H := H + 10 + V Mod 3 * 5 Else H := H + 3;
  End;
  FShadow(2, 0, W + 2, 1);
  FR(-W, -H, W - 1, 0, Wl);
  FQ(W - 1, 0, W + 2, -2, W + 2, -H - 2, W - 1, -H, DarkT[Wl]);
  If Style >= HS_INDUS Then
  Begin
    FQ(-W, -H, W - 1, -H, W + 2, -H - 2, -W + 3, -H - 2, LightT[Wl]);
    K := -H + 2;
    While K < -2 Do
    Begin
      FR(-W + 1, K, W - 2, K, Col(R_CYAN, 3 + (V + K) Mod 3));
      K := K + 3;
    End;
    If (Style = HS_INDUS) And (Big <> 0) Then
    Begin
      FR(W - 3, -H - 10, W - 1, -H, Col(R_ROOF, 2));
      FD(W - 4, -H - 12, 2, GR(5)); FD(W - 7, -H - 14, 3, GR(4));
    End;
  End
  Else If Style = HS_MUD Then
  Begin
    FR(-W, -H - 1, W - 1, -H, Rf);
    FR(-1, -3, 0, 0, WD(1));
  End
  Else
  Begin
    FT(-W - 1, -H, W, -H, 0, -H - 5, Rf);
    FQ(0, -H - 5, W, -H, W + 3, -H - 2, 3, -H - 7, DarkT[Rf]);
    FR(-1, -3, 0, 0, WD(1));
    If H > 5 Then FR(-W + 1, -H + 2, -W + 2, -H + 3, Col(R_GOLD, 6));
  End;
End;

{ batiment remarquable du centre (palais, temple, chateau, tour) }
Procedure Landmark(Style, Capital : LongInt);
Var K : LongInt;
Begin
  At(0, 0);
  FShadow(3, 0, 12, 2);
  Case Style Of
    HS_MUD, HS_CLASSIC :
      Begin  { temple a colonnes }
        FR(-10, -3, 10, 0, Col(R_WHITE, 4));
        For K := 0 To 5 Do FR(-9 + K * 3, -12, -8 + K * 3, -3, Col(R_WHITE, 7));
        FR(-11, -14, 11, -12, Col(R_WHITE, 5));
        FT(-11, -14, 11, -14, 0, -20, Col(R_WHITE, 6));
        If Style = HS_MUD Then FT(-11, -14, 11, -14, 0, -20, Col(R_SAND, 6));
      End;
    HS_MEDIEVAL :
      Begin  { donjon }
        FR(-7, -22, 6, 0, Col(R_ROCK, 5)); FR(6, -22, 8, -1, Col(R_ROCK, 3));
        For K := 0 To 3 Do FR(-7 + K * 4, -25, -5 + K * 4, -22, Col(R_ROCK, 6));
        FR(-1, -6, 1, 0, WD(1)); FR(-4, -16, -3, -14, BK(1)); FR(2, -16, 3, -14, BK(1));
        Flag(0, -33, 0);
      End;
    HS_RENAIS :
      Begin  { coupole }
        FR(-9, -12, 9, 0, Col(R_SAND, 6)); FR(9, -12, 11, -1, Col(R_SAND, 4));
        FB(0, -15, 7, 6, R_COAST, 4); FL(0, -24, 0, -20, 1, GD(6));
        For K := 0 To 3 Do FR(-7 + K * 4, -9, -6 + K * 4, -4, Col(R_WHITE, 7));
      End;
  Else
    Begin  { tour moderne }
      FR(-5, -40, 4, 0, Col(R_STEEL, 5)); FQ(4, 0, 7, -2, 7, -42, 4, -40, Col(R_STEEL, 3));
      K := -38;
      While K < -2 Do Begin FR(-4, K, 3, K, Col(R_CYAN, 5)); K := K + 3; End;
      FL(0, -48, 0, -40, 1, STL(2));
    End;
  End;
  If Capital <> 0 Then
  Begin
    FT(-3, -1, 3, -1, 0, -5, Col(R_GOLD, 7));
  End;
End;

Procedure CityWall(Style : LongInt);
Var K, C : LongInt;
Begin
  At(0, 0);
  If Style >= HS_INDUS Then C := Col(R_ROCK, 4) Else C := Col(R_ROCK, 5);
  FL(-24, 6, 24, 6, 3, C);
  FL(-24, 6, -28, -4, 3, C); FL(24, 6, 28, -4, 3, C);
  For K := 0 To 6 Do FR(-22 + K * 7, 3, -20 + K * 7, 4, Col(R_ROCK, 6));
  FR(-30, -8, -26, 6, Col(R_ROCK, 6)); FR(26, -8, 30, 6, Col(R_ROCK, 6));
  FR(-3, 0, 3, 8, Col(R_ROCK, 6)); FR(-1, 3, 1, 8, WD(1));
End;

Function DecorKey(Kind, V, Z : LongInt) : LongInt;
Begin
  DecorKey := (2 Shl 28) Or (Kind Shl 16) Or (V Shl 4) Or Z;
End;

{ sprite de decor (cree a la premiere demande) }
Function DecorSprite(Kind, V, Z : LongInt) : LongInt;
Var Key, K, W, H : LongInt;
Begin
  Key := DecorKey(Kind, V, Z);
  K := SprFind(Key);
  If K >= 0 Then
  Begin
    DecorSprite := K;
    Exit;
  End;
  GZ := ZS[Z]; GDir := 1;
  { les maisons sont dessinees plus grandes que les figurines }
  If Kind = DC_HOUSE Then GZ := ZS[Z] * 3 Div 2;
  W := MinI(160, 72 * GZ Div 4 + 8);
  H := MinI(128, 62 * GZ Div 4 + 8);
  PushTarget;
  CanBegin(W, H);
  Gx0 := W Div 2; Gy0 := H - 1 - 12 * GZ Div 4;
  Case Kind Of
    DC_TREE : Tree(V);
    DC_PINE : Pine(0);
    DC_SNOWPINE : Pine(1);
    DC_JUNGLE : JungleTree(V);
    DC_PALM : Palm;
    DC_MOUNT : Mountain(V, 0);
    DC_SNOWMT : Mountain(V, 1);
    DC_REED : Reed;
    DC_ROCK : RockS;
    DC_BUSH : Bush;
    DC_ICE : IceBlock(V);
    DC_NW : NatWonder(V);
    DC_IMP : Improvement(V Mod 64, V Div 64);
    DC_RES : ResIcon(V);
    DC_HOUSE : House(V Mod 8, V Div 16, (V Div 8) Mod 2);
    DC_LAND : Landmark(V Mod 8, V Div 8);
    DC_WALL : CityWall(V);
  End;
  DecorSprite := CanStore(Key, Gx0, Gy0);
  PopTarget;
End;

{ ==================================================================== }
{ Partie 21 : la carte a l'ecran                                        }
{ ==================================================================== }
{ Bg : fond de la carte (sol, decor, villes), recalcule quand la vue
  change ; Scr : image affichee (copie de Bg + unites, bandeaux, effets,
  interface), recopiee dans la fenetre par GpiDrawBits. Les deux images
  ont la taille de la zone client, lignes de bas en haut (format PM). }

Var
  Scr, Bg : PBA;
  ScrW, ScrH : LongInt;                 { taille des images (= zone client) }
  Zoom, ViewX, ViewY : LongInt;         { coin haut-gauche de la vue, en points du monde }
  BgDirty, GridOn, YieldOn, ResOn : Boolean;
  CloudTex : PBA;
  Bayer : Array[0..63] Of Byte;
  TileTex : Array[0..6] Of LongInt;
  MapTop, MapBot : LongInt;             { zone de la carte a l'ecran (lignes) }
  { minicarte }
  MiniB : PBA;
  MiniW, MiniH : LongInt;
  MiniDirty : Boolean;

Procedure InitRender;
Var X, Y, B, V : LongInt;
Begin
  { matrice de tramage de Bayer 8 x 8 }
  For Y := 0 To 7 Do
    For X := 0 To 7 Do
    Begin
      V := 0;
      For B := 0 To 2 Do
        V := V Or ((((X Xor Y) Shr B) And 1) Shl (5 - 2 * B)) Or (((Y Shr B) And 1) Shl (4 - 2 * B));
      Bayer[Y * 8 + X] := V;
    End;
  If CloudTex = Nil Then CloudTex := MemGet(4096);
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      V := TFbm(X, Y, 501);
      If V > 150 Then CloudTex^[Y * 64 + X] := C_CLOUD1
      Else If V > 110 Then CloudTex^[Y * 64 + X] := Col(R_GRAY, 0)
      Else CloudTex^[Y * 64 + X] := C_CLOUD2;
      If (Hash(X, Y, 9) And 255) > 250 Then CloudTex^[Y * 64 + X] := Col(R_GRAY, 1);
    End;
End;

Function MapPixW : LongInt;
Begin
  MapPixW := MapW * ZW[Zoom];
End;

Function MapPixH : LongInt;
Begin
  MapPixH := MapH * ZR[Zoom] + ZH[Zoom] Div 4;
End;

Procedure ClampView;
Begin
  ViewX := ViewX Mod MapPixW;
  If ViewX < 0 Then ViewX := ViewX + MapPixW;
  ViewY := Clamp(ViewY, -ZH[Zoom], MaxI(-ZH[Zoom], MapPixH - (MapBot - MapTop) + ZH[Zoom]));
End;

{ centre de la case I a l'ecran (peut etre hors ecran) ; tient compte du
  bouclage : la copie la plus proche du centre de la vue }
Procedure TileScreen(I : LongInt; Var Sx, Sy : LongInt);
Var X, Y, W, Pw : LongInt;
Begin
  X := TX(I); Y := TY(I);
  W := ZW[Zoom]; Pw := MapPixW;
  Sx := X * W + (Y And 1) * (W Div 2) + W Div 2 - ViewX;
  While Sx < -W * 2 Do Sx := Sx + Pw;
  While Sx > ScrW + W * 2 Do Sx := Sx - Pw;
  Sy := Y * ZR[Zoom] + ZH[Zoom] Div 2 - ViewY + MapTop;
End;

{ case sous le point (Px, Py) de l'ecran, -1 si aucune }
Function ScreenTile(Px, Py : LongInt) : LongInt;
Var Wx, Wy, R, C, Dr, Dc, Cx, Cy, D, Bd, Best, W, H, Rr, Rc : LongInt;
Begin
  ScreenTile := -1;
  If (Py < MapTop) Or (Py >= MapBot) Then Exit;
  W := ZW[Zoom]; H := ZH[Zoom]; Rr := ZR[Zoom];
  Wx := Px + ViewX; Wy := Py - MapTop + ViewY;
  R := (Wy - H Div 2) Div Rr;
  If Wy - H Div 2 < 0 Then R := -1;
  Best := -1; Bd := MaxLongInt;
  For Dr := -1 To 2 Do
  Begin
    Rc := R + Dr;
    If (Rc < 0) Or (Rc >= MapH) Then Continue;
    C := (Wx - (Rc And 1) * (W Div 2)) Div W;
    If Wx - (Rc And 1) * (W Div 2) < 0 Then C := C - 1;
    For Dc := -1 To 1 Do
    Begin
      Cx := (C + Dc) * W + (Rc And 1) * (W Div 2) + W Div 2;
      Cy := Rc * Rr + H Div 2;
      D := (Wx - Cx) * (Wx - Cx) * 4 * Rr * Rr + (Wy - Cy) * (Wy - Cy) * 3 * W * W;
      If D < Bd Then
      Begin
        Bd := D;
        Best := Rc * MapW + (((C + Dc) Mod MapW) + MapW) Mod MapW;
      End;
    End;
  End;
  ScreenTile := Best;
End;

Procedure CenterOn(I : LongInt);
Begin
  If I < 0 Then Exit;
  ViewX := TX(I) * ZW[Zoom] + (TY(I) And 1) * (ZW[Zoom] Div 2) + ZW[Zoom] Div 2 - ScrW Div 2;
  ViewY := TY(I) * ZR[Zoom] + ZH[Zoom] Div 2 - (MapBot - MapTop) Div 2;
  ClampView;
  BgDirty := True;
End;

{ texture de sol d'une case }
Function GroundTex(I : LongInt) : LongInt;
Begin
  Case T^[I].Ter Of
    T_OCEAN : GroundTex := TX_OCEAN;
    T_COAST : GroundTex := TX_COAST;
    T_LAKE : GroundTex := TX_LAKE;
    T_GRASS : GroundTex := TX_GRASS;
    T_PLAINS : GroundTex := TX_PLAINS;
    T_DESERT : GroundTex := TX_DESERT;
    T_TUNDRA : GroundTex := TX_TUNDRA;
  Else GroundTex := TX_SNOW;
  End;
  If T^[I].Feat = F_FLOOD Then GroundTex := TX_FLOOD;
  If T^[I].Feat = F_MARSH Then GroundTex := TX_MARSH;
  If T^[I].Feat = F_ICE Then GroundTex := TX_ICE;
  If T^[I].Elev = E_MOUNT Then GroundTex := TX_ROCK;
End;

{ peint le sol d'une case (centre ecran Sx, Sy) }
Procedure PaintGround(I, Sx, Sy : LongInt);
Var Z, BW, BH, X, Y, Px, Py, A, Hd, E, D, Tx, N, Own, NOwn, V, Wx, Wy, Rw, Bw2, Bl, Vis, Hill, Hs, Mx, My, K, Rv, OwnC,
  OwnC2, Ox, Oy, Water, NWater, Exp : LongInt;
  NbI : Array[0..5] Of LongInt; NbW : Array[0..5] Of Byte; NbO : Array[0..5] Of LongInt;
  Ht, HdT, Tp : PBA;
Begin
  Z := Zoom; BW := HexBW[Z]; BH := HexBH[Z];
  Ht := HexT[Z]; HdT := HexD[Z];
  Ox := Sx - BW Div 2; Oy := Sy - BH Div 2;
  Exp := Ord(Explored(HumanP, I));
  Vis := Ord(Visible(HumanP, I));
  Tx := GroundTex(I);
  Water := Ord(IsWater(I));
  For D := 0 To 5 Do
  Begin
    N := Nb(I, D); NbI[D] := N;
    If N >= 0 Then
    Begin
      TileTex[D] := GroundTex(N); NbW[D] := Ord(IsWater(N)); NbO[D] := T^[N].Owner;
      If Not Explored(HumanP, N) Then NbO[D] := -1;
    End
    Else Begin TileTex[D] := Tx; NbW[D] := Water; NbO[D] := T^[I].Owner; End;
  End;
  Own := T^[I].Owner;
  If Own > 0 Then
  Begin
    OwnC := TeamT[Own - 1, Col(R_TEAM1, 5)]; OwnC2 := TeamT[Own - 1, Col(R_TEAM1, 7)];
  End
  Else Begin OwnC := 0; OwnC2 := 0; End;
  Rv := T^[I].River;
  Rw := 2 + Z * 2;                      { largeur des rivieres (x2) }
  Bw2 := 3 + Z;                         { bordure }
  Bl := 6 + Z * 5;                      { largeur des transitions (x2) }
  Hill := Ord(T^[I].Elev = E_HILL);
  Hs := Hash(I, 5, 1);
  For Y := 0 To BH - 1 Do
  Begin
    Py := Oy + Y;
    If (Py < MapTop) Or (Py >= MapBot) Then Continue;
    A := RowA(Py);
    For X := 0 To BW - 1 Do
    Begin
      Hd := Ht^[Y * BW + X];
      If Hd = 0 Then Continue;
      Px := Ox + X;
      If (Px < 0) Or (Px >= ScrW) Then Continue;
      Wx := (Px + ViewX) And 63; Wy := (Py + ViewY) And 63;
      If Exp = 0 Then
      Begin
        TgtP^[A + Px] := CloudTex^[((Py + ViewY Div 2) And 63) * 64 + ((Px + ViewX Div 2) And 63)];
        Continue;
      End;
      D := Hd - 1; E := HdT^[Y * BW + X];
      Tp := Tex[Tx];
      { transition douce vers la case voisine }
      If (E < Bl) And (TileTex[D] <> Tx) And (NbW[D] = Water) Then
        If Bayer[(Py And 7) * 8 + (Px And 7)] * 2 * Bl < (Bl - E) * 64 Then Tp := Tex[TileTex[D]];
      V := Tp^[Wy * 64 + Wx];
      { cotes : plage et ecume }
      If NbW[D] <> Water Then
      Begin
        If Water = 0 Then
        Begin
          If E < 3 + Z * 2 Then V := Tex[TX_SAND]^[Wy * 64 + Wx];
        End
        Else
        Begin
          If E < 2 + Z Then V := Col(R_WHITE, 6 + (Wx + Wy) And 1)
          Else If E < 6 + Z * 3 Then V := LightT[V];
        End;
      End;
      { collines : deux bosses eclairees en haut a gauche }
      If Hill <> 0 Then
      Begin
        Mx := X - BW Div 2 + (Hs And 7) - 3; My := Y - BH Div 2;
        K := (Mx * Mx + My * My * 2) * 64 Div MaxI(1, BW * BW Div 6);
        If K < 64 Then
        Begin
          If Mx + My < -2 Then V := ShadeT[5 - K Div 32, V]
          Else If Mx + My > 2 Then V := ShadeT[1 + K Div 32, V];
        End;
      End;
      { rivieres le long des aretes }
      If ((Rv Shr D) And 1) <> 0 Then
      Begin
        If E < Rw Then V := Col(R_COAST, 4 + Ord(E < Rw Div 2) + (Wx Xor Wy) And 1)
        Else If E < Rw + 2 Then V := DarkT[V];
      End;
      { frontieres }
      If (Own > 0) And (NbO[D] <> Own) And (NbO[D] >= 0) Then
      Begin
        If E < 2 Then V := OwnC
        Else If E < Bw2 * 2 Then
          If Bayer[(Py And 7) * 8 + (Px And 7)] * Bw2 * 2 < (Bw2 * 2 - E) * 40 Then V := OwnC2;
      End;
      If GridOn And (E = 0) Then V := DarkT[V];
      If Vis = 0 Then V := FogT[V];
      TgtP^[A + Px] := V;
    End;
  End;
End;

{ positions des arbres dans une case (fractions de la case, x 100) }
Const
  TreeX : Array[0..8] Of LongInt = (-28, 4, 30, -14, 18, -32, 0, 26, -6);
  TreeY : Array[0..8] Of LongInt = (-30, -34, -22, -10, -8, 6, 10, 14, 26);
  HouseX : Array[0..13] Of LongInt = (-22, 22, -32, 32, 0, -24, 24, -10, 12, -34, 34, -16, 16, 0);
  HouseY : Array[0..13] Of LongInt = (-24, -24, -10, -10, -14, 4, 4, 0, -2, 14, 14, 20, 20, 26);

Procedure DecorAt(Kind, V, X, Y, Vis : LongInt);
Var K : LongInt;
Begin
  K := DecorSprite(Kind, V, Zoom);
  If Vis <> 0 Then SprDraw(K, X, Y, TeamT[63]) Else SprDraw(K, X, Y, FogT);
End;

Procedure DecorAtT(Kind, V, X, Y, Vis, P : LongInt);
Var K : LongInt;
Begin
  K := DecorSprite(Kind, V, Zoom);
  If Vis <> 0 Then SprDraw(K, X, Y, TeamT[P]) Else SprDraw2(K, X, Y, TeamT[P], FogT);
End;

Function CityStyle(Cn : LongInt) : LongInt;
Var E : LongInt;
Begin
  E := CityEra(Cn);
  Case E Of
    0 : CityStyle := HS_MUD;
    1 : CityStyle := HS_CLASSIC;
    2 : CityStyle := HS_MEDIEVAL;
    3 : CityStyle := HS_RENAIS;
    4 : CityStyle := HS_INDUS;
  Else CityStyle := HS_MODERN;
  End;
End;

Procedure PaintRoads(I, Sx, Sy, Vis : LongInt);
Var D, N, X2, Y2, W, Rr, C1, C2 : LongInt;
Begin
  If (T^[I].Road = 0) And ((T^[I].Flags And TF_CITY) = 0) Then Exit;
  W := ZW[Zoom]; Rr := ZR[Zoom];
  For D := 0 To 5 Do
  Begin
    N := Nb(I, D);
    If (N < 0) Or ((T^[N].Road = 0) And ((T^[N].Flags And TF_CITY) = 0)) Then Continue;
    If Not Explored(HumanP, N) Then Continue;
    Case D Of
      0 : Begin X2 := Sx + W Div 2; Y2 := Sy; End;
      1 : Begin X2 := Sx + W Div 4; Y2 := Sy + Rr Div 2; End;
      2 : Begin X2 := Sx - W Div 4; Y2 := Sy + Rr Div 2; End;
      3 : Begin X2 := Sx - W Div 2; Y2 := Sy; End;
      4 : Begin X2 := Sx - W Div 4; Y2 := Sy - Rr Div 2; End;
    Else Begin X2 := Sx + W Div 4; Y2 := Sy - Rr Div 2; End;
    End;
    If (T^[I].Road >= 2) And (T^[N].Road >= 2) Then
    Begin
      C1 := Col(R_ROCK, 2); C2 := Col(R_STEEL, 6);
      If Vis = 0 Then Begin C1 := FogT[C1]; C2 := FogT[C2]; End;
      ThickLine(Sx, Sy, X2, Y2, 2 + Zoom, C1);
      Line(Sx, Sy - 1, X2, Y2 - 1, C2);
      Line(Sx, Sy + 1, X2, Y2 + 1, C2);
    End
    Else
    Begin
      C1 := Col(R_DIRT, 3); C2 := Col(R_DIRT, 5);
      If Vis = 0 Then Begin C1 := FogT[C1]; C2 := FogT[C2]; End;
      ThickLine(Sx, Sy, X2, Y2, 2 + Zoom, C1);
      ThickLine(Sx, Sy, X2, Y2, 1 + Zoom Div 2, C2);
    End;
  End;
End;

{ decor d'une case : arbres, montagnes, amenagement, ville }
Procedure PaintDecor(I, Sx, Sy : LongInt);
Var Vis, W, H, K, N, V, Hs, X, Y, Cn, St, P, F : LongInt;
Begin
  If Not Explored(HumanP, I) Then Exit;
  Vis := Ord(Visible(HumanP, I));
  W := ZW[Zoom]; H := ZH[Zoom];
  Hs := Hash(I, 11, 3);
  PaintRoads(I, Sx, Sy, Vis);
  F := T^[I].Feat;
  Cn := -1;
  If (T^[I].Flags And TF_CITY) <> 0 Then Cn := T^[I].City;
  If F >= F_NW Then
  Begin
    DecorAt(DC_NW, F - F_NW, Sx, Sy + H Div 5, Vis);
    Exit;
  End;
  If T^[I].Elev = E_MOUNT Then
  Begin
    If (T^[I].Ter = T_SNOW) Or (T^[I].Ter = T_TUNDRA) Or (Hs Mod 3 = 0) Then K := DC_SNOWMT Else K := DC_MOUNT;
    DecorAt(K, Hs Mod 3, Sx, Sy + H Div 5, Vis);
    Exit;
  End;
  If Cn < 0 Then
  Begin
    Case F Of
      F_FOREST, F_JUNGLE :
        Begin
          If F = F_JUNGLE Then K := DC_JUNGLE
          Else If (T^[I].Ter = T_TUNDRA) Then K := DC_PINE
          Else If (T^[I].Ter = T_SNOW) Then K := DC_SNOWPINE
          Else If (Hs And 1) = 0 Then K := DC_TREE Else K := DC_PINE;
          N := 7 + (Hs Mod 3);
          If T^[I].Imp <> I_NONE Then N := 4;
          For V := 0 To N - 1 Do
          Begin
            X := Sx + TreeX[V] * W Div 100 + (Hash(I, V, 7) Mod 5) - 2;
            Y := Sy + TreeY[V] * H Div 100 + (Hash(I, V, 8) Mod 3);
            If (T^[I].Imp <> I_NONE) And (V Mod 2 = 1) Then Continue;
            DecorAt(K, (Hs + V) Mod 3, X, Y, Vis);
          End;
        End;
      F_MARSH :
        For V := 0 To 4 Do DecorAt(DC_REED, 0, Sx + TreeX[V * 2] * W Div 110, Sy + TreeY[V * 2] * H Div 120, Vis);
      F_OASIS :
        Begin
          If Vis <> 0 Then Oval(Sx - W Div 10, Sy, W Div 6, H Div 10, Col(R_COAST, 5))
          Else Oval(Sx - W Div 10, Sy, W Div 6, H Div 10, FogT[Col(R_COAST, 5)]);
          DecorAt(DC_PALM, 0, Sx + W Div 6, Sy, Vis);
          DecorAt(DC_PALM, 0, Sx - W Div 4, Sy - H Div 6, Vis);
          DecorAt(DC_PALM, 0, Sx + W Div 12, Sy + H Div 5, Vis);
        End;
      F_ICE :
        For V := 0 To 3 Do DecorAt(DC_ICE, V, Sx + TreeX[V * 2 + 1] * W Div 100, Sy + TreeY[V * 2 + 1] * H Div 100, Vis);
      F_ATOLL :
        Begin
          If Vis <> 0 Then Begin Oval(Sx, Sy, W Div 4, H Div 7, Col(R_SAND, 6)); Oval(Sx, Sy, W Div 6, H Div 12, Col(R_COAST, 6)); End;
          DecorAt(DC_PALM, 0, Sx + W Div 6, Sy, Vis);
        End;
    Else
      If T^[I].Elev = E_HILL Then
      Begin
        If (Hs Mod 3) = 0 Then DecorAt(DC_ROCK, 0, Sx + W Div 5, Sy + H Div 6, Vis);
        If (Hs Mod 4) = 1 Then DecorAt(DC_BUSH, 0, Sx - W Div 5, Sy + H Div 8, Vis);
      End
      Else If (T^[I].Ter = T_DESERT) And (Hs Mod 4 = 0) Then DecorAt(DC_ROCK, 0, Sx + W Div 6, Sy - H Div 6, Vis)
      Else If (T^[I].Ter = T_GRASS) And (Hs Mod 5 = 0) And (T^[I].Imp = I_NONE) Then DecorAt(DC_BUSH, 0, Sx - W Div 5, Sy - H Div 7, Vis)
      Else If (T^[I].Ter = T_TUNDRA) And (Hs Mod 4 = 0) And (T^[I].Imp = I_NONE) Then DecorAt(DC_PINE, 0, Sx + W Div 5, Sy, Vis);
    End;
    If T^[I].Imp <> I_NONE Then
    Begin
      P := T^[I].Owner - 1;
      If P < 0 Then P := 63;
      If T^[I].Imp = I_BARBCAMP Then
      Begin
        { le campement change avec les epoques : tentes, palissade, fortin }
        P := BARB;
        DecorAtT(DC_IMP, I_BARBCAMP + 64 * MinI(2, BarbEra Div 2), Sx, Sy + H Div 6, Vis, P);
      End
      Else DecorAtT(DC_IMP, T^[I].Imp, Sx, Sy + H Div 6, Vis, P);
      If (T^[I].Pill And 1) <> 0 Then
      Begin
        Disc(Sx + W Div 8, Sy - H Div 10, 2 + Zoom, Col(R_GRAY, 3));
        Disc(Sx + W Div 6, Sy - H Div 5, 3 + Zoom, Col(R_GRAY, 2));
      End;
    End;
    { site de fouilles (apres l'Archeologie) }
    If ((T^[I].Flags And TF_DIG) <> 0) And (HumanP >= 0) Then
      If HasTech(HumanP, TK_ARCE) Then DecorAtT(DC_IMP, 20, Sx + W Div 8, Sy + H Div 5, Vis, 63);
    { ressource : visible si connue du joueur }
    If ResOn And (T^[I].Res > 0) And ((ResTech[T^[I].Res] < 0) Or HasTech(HumanP, ResTech[T^[I].Res])) Then
      DecorAt(DC_RES, T^[I].Res, Sx - W Div 4, Sy - H Div 6, 1);
    Exit;
  End;
  { ville : maisons selon la taille et l'epoque, monument central, remparts }
  P := C^[Cn].Own;
  St := CityStyle(Cn);
  N := MinI(14, 4 + C^[Cn].Pop Div 2);
  For V := 0 To 13 Do
  Begin
    If V = 4 Then DecorAtT(DC_LAND, St + 8 * Ord((C^[Cn].Flags And CF_CAPITAL) <> 0), Sx, Sy - H Div 7, Vis, P);
    If V >= N Then Continue;
    X := Sx + HouseX[V] * W Div 100;
    Y := Sy + HouseY[V] * H Div 100;
    K := St + 8 * Ord((V < 3) And (C^[Cn].Pop >= 8)) + 16 * ((Hs + V) Mod 6);
    DecorAtT(DC_HOUSE, K, X, Y, Vis, P);
  End;
  If C^[Cn].B[B_WALLS] <> 0 Then DecorAtT(DC_WALL, St, Sx, Sy + H Div 4, Vis, P);
End;

{ fond complet de la carte }
Procedure RenderBg;
Var R, C, R0, R1, C0, C1, I, Sx, Sy, W, H, Rr, Pass : LongInt;
Begin
  Target(Bg, ScrW, ScrH, 1);
  SetClip(0, MapTop, ScrW - 1, MapBot - 1);
  Rect(0, MapTop, ScrW - 1, MapBot - 1, C_CLOUD2);
  W := ZW[Zoom]; H := ZH[Zoom]; Rr := ZR[Zoom];
  R0 := MaxI(0, (ViewY - H) Div Rr - 1);
  R1 := MinI(MapH - 1, (ViewY + (MapBot - MapTop) + H) Div Rr + 1);
  C0 := ViewX Div W - 2;
  C1 := (ViewX + ScrW) Div W + 2;
  For Pass := 0 To 1 Do
    For R := R0 To R1 Do
      For C := C0 To C1 Do
      Begin
        I := R * MapW + ((C Mod MapW) + MapW) Mod MapW;
        Sx := C * W + (R And 1) * (W Div 2) + W Div 2 - ViewX;
        Sy := R * Rr + H Div 2 - ViewY + MapTop;
        If Pass = 0 Then PaintGround(I, Sx, Sy) Else PaintDecor(I, Sx, Sy);
      End;
  NoClip;
  BgDirty := False;
End;

{ ---- minicarte ---- }

Function MiniColor(I : LongInt) : LongInt;
Var O : LongInt;
Begin
  If Not Explored(HumanP, I) Then
  Begin
    MiniColor := C_CLOUD2;
    Exit;
  End;
  O := T^[I].Owner;
  If (T^[I].Flags And TF_CITY) <> 0 Then MiniColor := C_WHITE
  Else If (O > 0) And IsLand(I) Then MiniColor := TeamT[O - 1, Col(R_TEAM1, 4 + Ord(T^[I].Elev > 0))]
  Else
    Case T^[I].Ter Of
      T_OCEAN : MiniColor := Col(R_OCEAN, 3);
      T_COAST, T_LAKE : MiniColor := Col(R_COAST, 4);
      T_GRASS : MiniColor := Col(R_GRASS, 4 - Ord(T^[I].Feat = F_FOREST) * 2);
      T_PLAINS : MiniColor := Col(R_PLAINS, 4 - Ord(T^[I].Feat = F_FOREST) * 2);
      T_DESERT : MiniColor := Col(R_SAND, 5);
      T_TUNDRA : MiniColor := Col(R_TUNDRA, 4);
    Else MiniColor := Col(R_WHITE, 6);
    End;
  If T^[I].Elev = E_MOUNT Then MiniColor := Col(R_ROCK, 5);
  If (O > 0) And Not IsLand(I) Then MiniColor := TeamT[O - 1, Col(R_TEAM1, 2)];
End;

Procedure RenderMini;
Var X, Y, I, Sx, V : LongInt;
Begin
  If MiniB = Nil Then MiniB := MemGet(256 * 160);
  MiniW := MapW * 2; MiniH := MapH * 2;
  If MiniW > 200 Then Begin MiniW := MapW + MapW Div 2; MiniH := MapH + MapH Div 2; End;
  For Y := 0 To MiniH - 1 Do
    For X := 0 To MiniW - 1 Do
    Begin
      I := (Y * MapH Div MiniH) * MapW;
      Sx := (X * MapW Div MiniW + (Y * MapH Div MiniH And 1) * Ord(Odd(X))) Mod MapW;
      V := MiniColor(I + Sx);
      MiniB^[Y * 256 + X] := V;
    End;
  MiniDirty := False;
End;

{ ---- unites et bandeaux (a chaque image) ---- }

Const
  MAXANIM = 1;

Var
  AnimK, AnimFrom, AnimTo, AnimT, AnimN : LongInt;   { glissement de l'unite qui se deplace }
  Tick : LongInt;                                    { compteur d'images (animations) }
  SelU, SelC, HoverT : LongInt;                      { unite, ville choisies ; case survolee }

{ petit ecusson de l'unite : couleur du joueur et symbole de sa classe }
Procedure UnitFlag(X, Y, K : LongInt);
Var P, C1, C2, Cl : LongInt;
Begin
  P := U^[K].Own;
  C1 := TeamT[P, Col(R_TEAM1, 4)]; C2 := TeamT[P, Col(R_TEAM2, 6)];
  Rect(X, Y, X + 9, Y + 9, C_BLACK);
  Rect(X + 1, Y + 1, X + 8, Y + 8, C1);
  Cl := UClass[U^[K].Typ];
  Case Cl Of
    UC_CIVIL : Disc(X + 4, Y + 4, 2, C2);
    UC_MELEE, UC_SPEAR : Begin Line(X + 2, Y + 7, X + 7, Y + 2, C2); Line(X + 2, Y + 2, X + 7, Y + 7, C2); End;
    UC_RANGED, UC_MRANGED : Begin Line(X + 2, Y + 7, X + 7, Y + 2, C2); Rect(X + 5, Y + 2, X + 7, Y + 2, C2); Rect(X + 7, Y + 2, X + 7, Y + 4, C2); End;
    UC_MOUNTED : Begin Rect(X + 2, Y + 4, X + 7, Y + 5, C2); Rect(X + 6, Y + 2, X + 7, Y + 4, C2); End;
    UC_SIEGE : Begin Disc(X + 3, Y + 6, 1, C2); Line(X + 3, Y + 5, X + 7, Y + 2, C2); End;
    UC_ARMOR : Begin Rect(X + 2, Y + 4, X + 7, Y + 7, C2); Rect(X + 4, Y + 2, X + 8, Y + 3, C2); End;
    UC_NAVM, UC_NAVR : Begin Rect(X + 2, Y + 6, X + 7, Y + 7, C2); Rect(X + 4, Y + 2, X + 4, Y + 6, C2); End;
    UC_GUN : Begin Line(X + 2, Y + 7, X + 7, Y + 2, C2); Pix(X + 2, Y + 6, C2); End;
  Else Rect(X + 3, Y + 3, X + 6, Y + 6, C2);
  End;
  If U^[K].HP < 100 Then
  Begin
    Rect(X, Y + 10, X + 9, Y + 11, C_BLACK);
    If U^[K].HP > 60 Then Rect(X, Y + 10, X + U^[K].HP * 9 Div 100, Y + 11, C_GREEN)
    Else If U^[K].HP > 30 Then Rect(X, Y + 10, X + U^[K].HP * 9 Div 100, Y + 11, C_GOLD)
    Else Rect(X, Y + 10, X + U^[K].HP * 9 Div 100, Y + 11, C_RED);
  End;
  If (U^[K].Flags And UFL_PROMO) <> 0 Then Disc(X + 10, Y, 2, C_YELLOW);
End;

{ image d'animation d'une unite }
Function UnitFrame(K : LongInt) : LongInt;
Var F, Cl : LongInt;
Begin
  F := 0;
  Cl := UClass[U^[K].Typ];
  If K = AnimK Then F := 1 + (Tick Div 2) Mod 2
  Else If UnitNaval(K) Then F := (Tick Div 3 + K) Mod 4
  Else If (U^[K].Ord = O_BUILD) And (U^[K].Typ = U_WORKER) Then F := 3 + (Tick Div 3) Mod 2;
  If (Cl = UC_ARMOR) And (K <> AnimK) Then F := (Tick Div 4) Mod 2;
  UnitFrame := F;
End;

Procedure DrawUnitAt(K, X, Y, F : LongInt; Fogged : Boolean);
Var S, Flip : LongInt;
Begin
  Flip := U^[K].Moved And 1;
  S := UnitSprite(UFig[U^[K].Typ], F, Zoom, Flip);
  If K = SelU Then
  Begin
    OvalT(X, Y + 1, ZW[Zoom] * 3 Div 10, ZH[Zoom] Div 10 + 1, SelT);
    If (Tick Div 3) Mod 2 = 0 Then Ring(X, Y, 3 + Zoom, C_YELLOW);
  End;
  SprDraw(S, X, Y, TeamT[U^[K].Own]);
  UnitFlag(X - ZW[Zoom] Div 3 - 4, Y - ZH[Zoom] Div 2, K);
End;

{ bandeau d'une ville : nom, population, production, defense }
Procedure CityBanner(Cn, X, Y : LongInt);
Var P, W, C1, C2, X1, Bt, Need, L : LongInt; S : String;
Begin
  P := C^[Cn].Own;
  S := C^[Cn].Name;
  L := Length(S) * 7;
  W := L + 34;
  X1 := X - W Div 2;
  C1 := TeamT[P, Col(R_TEAM1, 3)]; C2 := TeamT[P, Col(R_TEAM2, 6)];
  Rect(X1 - 1, Y - 1, X1 + W, Y + 12, C_BLACK);
  Rect(X1, Y, X1 + W - 1, Y + 11, C1);
  Rect(X1, Y, X1 + W - 1, Y, TeamT[P, Col(R_TEAM1, 5)]);
  { population }
  Rect(X1, Y, X1 + 13, Y + 11, C2);
  If C^[Cn].Pop >= 10 Then Text8(X1 + 1, Y + 2, IStr(C^[Cn].Pop), C1) Else Text8(X1 + 4, Y + 2, IStr(C^[Cn].Pop), C1);
  If (C^[Cn].Flags And CF_CAPITAL) <> 0 Then
  Begin
    Pix(X1 + 17, Y + 3, C_YELLOW); Rect(X1 + 16, Y + 4, X1 + 18, Y + 4, C_YELLOW); Pix(X1 + 17, Y + 5, C_YELLOW);
  End;
  Text8(X1 + 20, Y + 2, S, C_WHITE);
  { force de defense }
  Rect(X1 + W - 13, Y + 1, X1 + W - 2, Y + 10, C_BLACK);
  Text8(X1 + W - 12 + Ord(CityStrength(Cn) < 10) * 3, Y + 2, IStr(MinI(99, CityStrength(Cn))), C_WHITE);
  { production (joueur) et points de vie }
  If (P = HumanP) And (C^[Cn].BuildK In [BK_UNIT, BK_BLD]) Then
  Begin
    Need := BuildCost(Cn, C^[Cn].BuildK, C^[Cn].BuildI);
    Bt := W * MinI(Need, C^[Cn].Prod) Div MaxI(1, Need);
    Rect(X1, Y + 12, X1 + W - 1, Y + 13, C_BLACK);
    Rect(X1, Y + 12, X1 + Bt - 1, Y + 13, C_PROD);
  End;
  If C^[Cn].HP < CityMaxHP(Cn) Then
  Begin
    Rect(X1, Y - 4, X1 + W - 1, Y - 2, C_BLACK);
    Rect(X1, Y - 4, X1 + (W - 1) * C^[Cn].HP Div CityMaxHP(Cn), Y - 2, C_GREEN);
  End;
  If (C^[Cn].Flags And CF_RAZE) <> 0 Then Text8(X1 + W + 2, Y + 2, '!', C_RED);
  If C^[Cn].Resist > 0 Then Text8(X1 - 8, Y + 2, '*', C_RED);
End;

{ ---- routes commerciales sur la carte ----
  Pointilles de la couleur du proprietaire entre les cases du trajet
  (routes du joueur, et routes des autres sur les cases visibles), et un
  petit convoi qui avance le long du trajet : chameau et chariot sur terre,
  voilier ou cargo sur mer. }
Procedure Convoy(X, Y, Sea, P, Dir : LongInt);
Var C1, C2, S : LongInt;
Begin
  C1 := TeamT[P, Col(R_TEAM1, 4)]; C2 := TeamT[P, Col(R_TEAM2, 6)];
  S := 1 + Ord(Zoom >= 3);
  If Sea <> 0 Then
  Begin
    Quad2(X - 6 * S, Y - 1, X + 6 * S, Y - 1, X + 4 * S, Y + 2 * S, X - 4 * S, Y + 2 * S, Col(R_WOOD, 3));
    Line(X, Y - 1, X, Y - 9 * S, Col(R_WOOD, 2));
    Tri2(X + Dir, Y - 8 * S, X + Dir, Y - 2, X + Dir * 6 * S, Y - 2, Col(R_WHITE, 7));
    Rect(X - 1, Y - 10 * S, X + 2, Y - 9 * S, C1);
    Line(X - 7 * S, Y + 2 * S + 1, X + 7 * S, Y + 2 * S + 1, Col(R_OCEAN, 6));
  End
  Else
  Begin
    { chameau }
    Oval(X - Dir * 4 * S, Y - 3 * S, 3 * S, 2 * S, Col(R_SAND, 4));
    Disc(X - Dir * 4 * S, Y - 5 * S, S + 1, Col(R_SAND, 5));
    Line(X - Dir * 7 * S, Y - 4 * S, X - Dir * 8 * S, Y - 7 * S, Col(R_SAND, 3));
    Line(X - Dir * 6 * S, Y - 2 * S, X - Dir * 6 * S, Y, Col(R_SAND, 2));
    Line(X - Dir * 2 * S, Y - 2 * S, X - Dir * 2 * S, Y, Col(R_SAND, 2));
    { chariot bache }
    Rect(X, Y - 5 * S, X + Dir * 6 * S, Y - 2 * S, Col(R_WOOD, 4));
    Oval(X + Dir * 3 * S, Y - 5 * S, 3 * S, 2 * S, Col(R_WHITE, 6));
    Rect(X + Dir * S, Y - 4 * S, X + Dir * 2 * S, Y - 3 * S, C1);
    Disc(X + Dir * S, Y - S, S, Col(R_WOOD, 1)); Disc(X + Dir * 5 * S, Y - S, S, Col(R_WOOD, 1));
    Pix(X + Dir * 4 * S, Y - 6 * S, C2);
  End;
End;

Procedure DrawRoutes3;
Var R, J, A, B, Ax, Ay, Bx, By, K, N, D, Ph, C1, W, Mx, My, Fr, Dir : LongInt; Mine : Boolean;
Begin
  If (HumanP < 0) Or (NTrd <= 0) Then Exit;
  W := ZW[Zoom];
  For R := 0 To NTrd - 1 Do
  Begin
    If (Trd[R].Alive = 0) Or (Trd[R].Len < 2) Then Continue;
    Mine := Trd[R].Own = HumanP;
    C1 := TeamT[Trd[R].Own, Col(R_TEAM2, 6)];
    For J := 0 To Trd[R].Len - 2 Do
    Begin
      A := Trd[R].Path[J]; B := Trd[R].Path[J + 1];
      If (A < 0) Or (B < 0) Then Continue;
      If Mine Then
      Begin
        If Not Explored(HumanP, A) Then Continue;
      End
      Else If Not Visible(HumanP, A) Then Continue;
      TileScreen(A, Ax, Ay); TileScreen(B, Bx, By);
      If AbsI(Bx - Ax) > W * 2 Then Continue;
      If (Ax < -W) Or (Ax > ScrW + W) Or (Ay < MapTop - W) Or (Ay > MapBot + W) Then Continue;
      N := MaxI(1, MaxI(AbsI(Bx - Ax), AbsI(By - Ay)) Div 7);
      For K := 0 To N - 1 Do
      Begin
        { pointilles cernes de noir : visibles sur tous les terrains }
        Mx := Ax + (Bx - Ax) * K Div N; My := Ay + (By - Ay) * K Div N;
        Rect(Mx - 1, My - 1, Mx + 2, My + 2, C_BLACK);
        Rect(Mx, My, Mx + 1, My + 1, C1);
      End;
    End;
    { le convoi }
    D := (Trd[R].Len - 1) * 8;
    Ph := (Tick + R * 13) Mod (D * 2);
    If Ph >= D Then Begin Ph := D * 2 - 1 - Ph; Fr := -1; End Else Fr := 1;
    J := Ph Div 8;
    A := Trd[R].Path[J]; B := Trd[R].Path[MinI(Trd[R].Len - 1, J + 1)];
    If (A < 0) Or (B < 0) Then Continue;
    If Not Visible(HumanP, A) Then Continue;
    TileScreen(A, Ax, Ay); TileScreen(B, Bx, By);
    If AbsI(Bx - Ax) > W * 2 Then Bx := Ax;
    Mx := Ax + (Bx - Ax) * (Ph Mod 8) Div 8; My := Ay + (By - Ay) * (Ph Mod 8) Div 8;
    If (Mx < -20) Or (Mx > ScrW + 20) Then Continue;
    If (Bx - Ax) * Fr >= 0 Then Dir := 1 Else Dir := -1;
    Convoy(Mx, My + 2, Ord(IsWater(A)), Trd[R].Own, Dir);
  End;
End;

Procedure DrawMapUnits;
Var R, C, R0, R1, C0, C1, I, Sx, Sy, W, H, Rr, K, M, Ax, Ay, Bx, By, F : LongInt; Vis : Boolean;
Begin
  W := ZW[Zoom]; H := ZH[Zoom]; Rr := ZR[Zoom];
  R0 := MaxI(0, (ViewY - H) Div Rr - 1);
  R1 := MinI(MapH - 1, (ViewY + (MapBot - MapTop) + H) Div Rr + 1);
  C0 := ViewX Div W - 2;
  C1 := (ViewX + ScrW) Div W + 2;
  SetClip(0, MapTop, ScrW - 1, MapBot - 1);
  For R := R0 To R1 Do
    For C := C0 To C1 Do
    Begin
      I := R * MapW + ((C Mod MapW) + MapW) Mod MapW;
      If Not Explored(HumanP, I) Then Continue;
      Vis := Visible(HumanP, I);
      Sx := C * W + (R And 1) * (W Div 2) + W Div 2 - ViewX;
      Sy := R * Rr + H Div 2 - ViewY + MapTop;
      If HoverT = I Then
      Begin
        Ring(Sx, Sy, W Div 3, C_WHITE);
      End;
      If Not Vis Then Continue;
      K := T^[I].UC; M := T^[I].UM;
      If (K >= 0) And (K <> AnimK) Then
      Begin
        If M >= 0 Then DrawUnitAt(K, Sx - W Div 5, Sy + H Div 8, UnitFrame(K), False)
        Else DrawUnitAt(K, Sx, Sy + H Div 5, UnitFrame(K), False);
      End;
      If (M >= 0) And (M <> AnimK) Then
      Begin
        If ((T^[I].Flags And TF_CITY) <> 0) Then DrawUnitAt(M, Sx + W Div 6, Sy + H * 3 Div 10, UnitFrame(M), False)
        Else If K >= 0 Then DrawUnitAt(M, Sx + W Div 8, Sy + H Div 4, UnitFrame(M), False)
        Else DrawUnitAt(M, Sx, Sy + H Div 5, UnitFrame(M), False);
      End;
    End;
  { unite en mouvement : glisse d'une case a l'autre }
  If (AnimK >= 0) And (U^[AnimK].Alive <> 0) Then
  Begin
    TileScreen(AnimFrom, Ax, Ay); TileScreen(AnimTo, Bx, By);
    If AbsI(Bx - Ax) > W * 2 Then Bx := Ax;
    F := UnitFrame(AnimK);
    DrawUnitAt(AnimK, Ax + (Bx - Ax) * AnimT Div MaxI(1, AnimN), Ay + (By - Ay) * AnimT Div MaxI(1, AnimN) + H Div 5, F, False);
  End;
  DrawRoutes3;
  { bandeaux des villes }
  For R := R0 To R1 Do
    For C := C0 To C1 Do
    Begin
      I := R * MapW + ((C Mod MapW) + MapW) Mod MapW;
      If ((T^[I].Flags And TF_CITY) = 0) Or Not Explored(HumanP, I) Then Continue;
      Sx := C * W + (R And 1) * (W Div 2) + W Div 2 - ViewX;
      Sy := R * Rr + H Div 2 - ViewY + MapTop;
      CityBanner(T^[I].City, Sx, Sy - H Div 2 - 8);
    End;
  NoClip;
End;


{ ==================================================================== }
{ Partie 22 : interface - etat, petites icones, barre du haut            }
{ ==================================================================== }
{ L'ecran : barre des ressources en haut (TopH lignes), la carte dessous.
  Par-dessus la carte : messages (en haut a gauche), conseiller (en haut a
  droite), panneau de l'unite choisie (en bas a gauche), minicarte et
  bouton du tour (en bas a droite), bulle d'information de la case
  survolee. Les boites de dialogue (nouvelle partie, ville, technologies,
  enregistrement...) sont dessinees dans l'image elle-meme, a l'OS/2 :
  cadre gris, barre de titre, boutons en relief. Chaque bouton visible est
  inscrit dans une table (BtAdd) que le clic de la souris consulte. }

Const
  DK_NONE = 0; DK_NEW = 1; DK_CITY = 2; DK_TECH = 3; DK_CAPTURE = 4; DK_SAVE = 6; DK_LOAD = 7;
  DK_ABOUT = 8; DK_HELP = 9; DK_PROMO = 10; DK_CIVS = 11; DK_END = 12; DK_SOON = 13; DK_KEYS = 14;
  DK_CITIES = 15; DK_TITLE = 16; DK_UNITS = 17; DK_LEADERS = 18; DK_DIPLO = 19;
  { boutons des boites }
  B_OK = 1; B_CLOSE = 2; B_CANCEL = 3; B_YES = 4; B_NO = 5; B_PREV = 6; B_NEXT = 7; B_BUY = 8;
  B_UP = 9; B_DOWN = 10; B_LEFT = 11; B_RIGHT = 12; B_ANNEX = 13; B_PUPPET = 14; B_RAZE = 15;
  B_QUIT = 16; B_NEWG = 17; B_WATCH = 18; B_FOCUS = 20;      { 20 a 24 : orientation de la ville }
  B_SEL = 100;          { 100 + n : choix d'une valeur (nouvelle partie) }
  B_DEC = 140; B_INC = 160;
  B_LIST = 1000;        { 1000 + n : element d'une liste }
  B_TILE = 3000;        { 3000 + n : case de la ville (0 a 36) }
  B_WAR = 3100; B_PEACE = 3200;
  B_QUEUE = 3300;       { 3300 + n : retirer de la file }
  B_TALK = 3400;        { 3400 + n : parler au joueur n }
  { commandes de l'ecran principal (boutons et menus) }
  CM_NEW = 101; CM_SAVE = 102; CM_LOAD = 103; CM_QUIT = 104; CM_ENDTURN = 105; CM_NEXTU = 106; CM_AUTO = 107;
  CM_ZIN = 201; CM_ZOUT = 202; CM_GRID = 203; CM_YIELD = 204; CM_RES = 205; CM_CAPITAL = 206; CM_MINI = 207;
  CM_TECH = 301; CM_CITIES = 302; CM_CIVS = 303; CM_POLICY = 304; CM_RELIG = 305; CM_DIPLO = 306;
  CM_GREAT = 307; CM_TRADE = 308; CM_WONDERS = 309; CM_VICT = 310; CM_CITYSCR = 311;
  CM_SOUND = 401; CM_ADVON = 402; CM_EDGE = 403; CM_FASTAI = 404; CM_PAD = 405;
  CM_BATTLE = 406; CM_MUSIC = 407;
  CM_RULES = 501; CM_KEYS = 502; CM_TIP = 503; CM_ABOUT = 504; CM_UNITS = 505; CM_LEADERS = 506;
  { actions des unites }
  CU_FOUND = 601; CU_FORT = 602; CU_SLEEP = 603; CU_SKIP = 604; CU_HEAL = 605; CU_EXPLORE = 606;
  CU_AUTO = 607; CU_ROAD = 608; CU_CHOP = 609; CU_REPAIR = 610; CU_UPGRADE = 611; CU_PROMO = 612;
  CU_DISBAND = 613; CU_WAKE = 614; CU_PILLAGE = 615; CU_RAIL = 616;
  CU_GP1 = 617; CU_GP2 = 618; CU_SPREAD = 619; CU_PURGE = 620; CU_DIG = 621; CU_ROUTE = 622;
  CM_CONGRESS = 312;
  CU_IMP = 650;         { 650 + amenagement }
  CM_NOTE = 700;        { 700 + n : message (la vue s'y place) }
  CM_ADVOK = 750; CM_ADVHIDE = 751;
  CM_TOPGOLD = 760; CM_TOPSCI = 761;
  { panneau de l'unite }
  PNW = 328; PNH = 124;
  FXDUR = 18;
  NADV = 31;

Var
  DlgK, DlgSel, DlgTop, DlgArg, DlgX, DlgY, DlgW, DlgH, DlgPage, DlgHov : LongInt;
  BtN : LongInt;
  BtX1, BtY1, BtX2, BtY2, BtId : Array[0..199] Of LongInt;
  MsX, MsY, MsIn, LDown, LDX, LDY, LMoved, DragVX, DragVY, MiniDrag, MsT : LongInt;
  KeyT : Array[0..3] Of LongInt;
  { apercu du chemin de l'unite choisie }
  PvN, PvGoal, PvU, PvAtt, PvDmgD, PvDmgA : LongInt;
  PvT, PvTn : Array[0..PATHMAX - 1] Of LongInt;
  ActU : LongInt;                        { unite qui suit son chemin (anime) }
  StatusS : String;
  StatusT : LongInt;
  { conseiller }
  AdvOn, AdvMask, AdvShown, AdvCur, AdvForced : LongInt;
  { textes flottants (dommages) }
  FtN : LongInt;
  FtI, FtT, FtC : Array[0..15] Of LongInt;
  FtS : Array[0..15] Of String[12];
  { options, divers }
  EdgeOn, FastAI, MiniOn, BtnHov, LastTurnSeen, Frames : LongInt;
  NewSel : Array[0..5] Of LongInt;       { civ, taille, monde, difficulte, vitesse, adversaires }
  SlotInfo : Array[0..3] Of String[63];
  TechGoal, TechScroll, CityList : LongInt;
  CityTiles : Array[0..36] Of LongInt;
  BmiOk : LongInt;
  PrvB : PBA;
  PrvOk : LongInt;

{ ---- petites icones des ressources (12 x 12) ---- }

Procedure IcoGold(X, Y : LongInt);
Begin
  Disc(X + 6, Y + 6, 5, Col(R_GOLD, 2));
  Disc(X + 6, Y + 6, 4, Col(R_GOLD, 5));
  Disc(X + 5, Y + 5, 2, Col(R_GOLD, 7));
  Rect(X + 6, Y + 3, X + 6, Y + 9, Col(R_GOLD, 2));
End;

Procedure IcoSci(X, Y : LongInt);
Begin
  { fiole }
  Rect(X + 5, Y + 1, X + 7, Y + 5, Col(R_WHITE, 5));
  Tri2(X + 1, Y + 11, X + 11, Y + 11, X + 6, Y + 3, Col(R_BLUE, 5));
  Tri2(X + 3, Y + 11, X + 9, Y + 11, X + 6, Y + 7, Col(R_CYAN, 6));
  Rect(X + 4, Y + 1, X + 8, Y + 1, Col(R_WHITE, 7));
End;

Procedure IcoCult(X, Y : LongInt);
Begin
  { note de musique / lyre stylisee }
  Disc(X + 4, Y + 9, 3, Col(R_PURPLE, 5));
  Rect(X + 6, Y + 1, X + 7, Y + 9, Col(R_PURPLE, 4));
  Rect(X + 7, Y + 1, X + 10, Y + 3, Col(R_PURPLE, 6));
End;

{ icones de la barre du haut : foi (flamme sur une coupe) et tourisme
  (valise) }
Procedure IcoFaith(X, Y : LongInt);
Begin
  Tri2(X + 2, Y + 7, X + 9, Y + 7, X + 5, Y - 1, Col(R_ORANGE, 6));
  Disc(X + 5, Y + 5, 2, Col(R_GOLD, 7));
  Rect(X + 1, Y + 8, X + 10, Y + 9, Col(R_GOLD, 4));
  Rect(X + 4, Y + 10, X + 7, Y + 10, Col(R_GOLD, 3));
End;

Procedure IcoTour(X, Y : LongInt);
Begin
  Rect(X + 1, Y + 3, X + 10, Y + 10, Col(R_WOOD, 4));
  Rect(X + 1, Y + 3, X + 10, Y + 3, Col(R_WOOD, 6));
  Rect(X + 4, Y + 1, X + 7, Y + 2, Col(R_WOOD, 2));
  Rect(X + 1, Y + 6, X + 10, Y + 6, Col(R_GOLD, 6));
End;

Procedure IcoHappy(X, Y, V : LongInt);
Var C : LongInt;
Begin
  If V >= 0 Then C := Col(R_GOLD, 6) Else C := Col(R_RED, 5);
  Disc(X + 6, Y + 6, 5, C_BLACK);
  Disc(X + 6, Y + 6, 4, C);
  Pix(X + 4, Y + 4, C_BLACK); Pix(X + 8, Y + 4, C_BLACK);
  If V >= 0 Then
  Begin
    Pix(X + 3, Y + 7, C_BLACK); Rect(X + 4, Y + 8, X + 8, Y + 8, C_BLACK); Pix(X + 9, Y + 7, C_BLACK);
  End
  Else
  Begin
    Pix(X + 3, Y + 9, C_BLACK); Rect(X + 4, Y + 8, X + 8, Y + 8, C_BLACK); Pix(X + 9, Y + 9, C_BLACK);
  End;
End;

Procedure IcoFood(X, Y : LongInt);
Begin
  { epi de ble }
  Rect(X + 6, Y + 3, X + 6, Y + 11, Col(R_WHEAT, 3));
  Oval(X + 4, Y + 4, 1, 2, Col(R_WHEAT, 6)); Oval(X + 8, Y + 4, 1, 2, Col(R_WHEAT, 6));
  Oval(X + 4, Y + 7, 1, 2, Col(R_WHEAT, 5)); Oval(X + 8, Y + 7, 1, 2, Col(R_WHEAT, 5));
  Oval(X + 6, Y + 2, 1, 2, Col(R_WHEAT, 7));
End;

Procedure IcoProd(X, Y : LongInt);
Begin
  { marteau }
  ThickLine(X + 2, Y + 11, X + 8, Y + 4, 2, Col(R_WOOD, 4));
  Quad2(X + 4, Y + 3, X + 9, Y + 0, X + 12, Y + 4, X + 7, Y + 7, Col(R_STEEL, 4));
  Line(X + 5, Y + 3, X + 9, Y + 1, Col(R_STEEL, 7));
End;

Procedure IcoStr(X, Y : LongInt);
Begin
  { epee }
  ThickLine(X + 2, Y + 10, X + 10, Y + 2, 2, Col(R_STEEL, 6));
  Line(X + 2, Y + 7, X + 5, Y + 10, Col(R_GOLD, 4));
  Line(X + 3, Y + 7, X + 5, Y + 9, Col(R_GOLD, 5));
End;

Procedure IcoMove(X, Y : LongInt);
Begin
  { botte }
  Rect(X + 4, Y + 1, X + 7, Y + 8, Col(R_WOOD, 3));
  Rect(X + 4, Y + 8, X + 11, Y + 10, Col(R_WOOD, 3));
  Rect(X + 5, Y + 2, X + 6, Y + 7, Col(R_WOOD, 5));
End;

{ ---- texte d'etat (bas de l'ecran) ---- }

Procedure Status(S : String);
Begin
  StatusS := S; StatusT := 160;
End;

{ ---- boutons ---- }

Procedure BtAdd(X1, Y1, X2, Y2, Id : LongInt);
Begin
  If BtN > 199 Then Exit;
  BtX1[BtN] := DlgX + X1; BtY1[BtN] := DlgY + Y1; BtX2[BtN] := DlgX + X2; BtY2[BtN] := DlgY + Y2; BtId[BtN] := Id;
  Inc(BtN);
End;

Function BtHit(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  BtHit := 0;
  For K := BtN - 1 DownTo 0 Do
    If (X >= BtX1[K]) And (X <= BtX2[K]) And (Y >= BtY1[K]) And (Y <= BtY2[K]) Then
    Begin
      BtHit := BtId[K];
      Exit;
    End;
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

Procedure DTxC(Xc, Y : LongInt; S : String; C : LongInt);
Begin
  CText(DlgX + Xc, Y + DlgY, S, C);
End;

{ cadre de dialogue centre, a l'OS/2 : ombre, bordure, barre de titre }
Procedure DlgFrame(Title : String; W, H : LongInt);
Begin
  NoClip;
  BtN := 0;
  W := MinI(W, CW - 4); H := MinI(H, CH - 4);
  DlgW := W; DlgH := H;
  DlgX := MaxI(0, (CW - W) Div 2); DlgY := MaxI(0, (CH - H) Div 2);
  RectT(DlgX + 6, DlgY + 6, DlgX + W + 5, DlgY + H + 5, DarkT);
  Rect(DlgX, DlgY, DlgX + W - 1, DlgY + H - 1, C_GRAY);
  Bevel(DlgX, DlgY, DlgX + W - 1, DlgY + H - 1, C_LGRAY, C_BLACK);
  Bevel(DlgX + 1, DlgY + 1, DlgX + W - 2, DlgY + H - 2, C_WHITE, C_DGRAY);
  Rect(DlgX + 4, DlgY + 4, DlgX + W - 5, DlgY + 21, C_TITLE);
  ButtonFace(DlgX + 5, DlgY + 5, DlgX + 20, DlgY + 20, False);
  Rect(DlgX + 9, DlgY + 12, DlgX + 16, DlgY + 13, C_TEXT);
  CText(DlgX + W Div 2, DlgY + 5, Fit(Title, (W - 50) Div 8), C_WHITE);
  BtAdd(5, 5, 20, 20, B_CLOSE);
End;

{ cadre creux }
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

{ nombre de lignes que Wrap ecrirait }
Function WrapN(N, MaxL : LongInt; S : String) : LongInt;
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
    Delete(S, 1, R);
    Inc(L);
  End;
  WrapN := L;
End;

{ case a cocher }
Procedure CheckBox(X, Y : LongInt; S : String; On : Boolean; Id : LongInt);
Begin
  Rect(DlgX + X, DlgY + Y + 2, DlgX + X + 11, DlgY + Y + 13, C_WHITE);
  Bevel(DlgX + X, DlgY + Y + 2, DlgX + X + 11, DlgY + Y + 13, C_DGRAY, C_LGRAY);
  If On Then
  Begin
    Line(DlgX + X + 2, DlgY + Y + 7, DlgX + X + 4, DlgY + Y + 10, C_BLACK);
    Line(DlgX + X + 4, DlgY + Y + 10, DlgX + X + 9, DlgY + Y + 4, C_BLACK);
    Line(DlgX + X + 3, DlgY + Y + 7, DlgX + X + 5, DlgY + Y + 10, C_BLACK);
  End;
  DTx(X + 16, Y, S, C_TEXT);
  BtAdd(X, Y, X + 16 + Length(S) * 8, Y + 15, Id);
End;

{ ---- etat de la partie vu par l'interface ---- }

Function HumanTurn : Boolean;
Begin
  HumanTurn := GameReady And (HumanP >= 0) And (RoundP < 0) And (GameOver = 0) And (AutoAll = 0);
End;

Function MyUnit(K : LongInt) : Boolean;
Begin
  MyUnit := (K >= 0) And (K < NU) And (U^[K].Alive <> 0) And (U^[K].Own = HumanP);
End;

{ unite qui attend des ordres }
Function Waiting(K : LongInt) : Boolean;
Begin
  Waiting := MyUnit(K) And (U^[K].Mv > 0) And (U^[K].Ord = O_NONE) And ((U^[K].Flags And UFL_DONE) = 0) And
    (U^[K].Role <> AR_WORK) And (U^[K].Role <> AR_EXPLORE);
End;

Function NextUnit(From : LongInt) : LongInt;
Var N, K : LongInt;
Begin
  NextUnit := -1;
  If (HumanP < 0) Or (NU = 0) Then Exit;
  K := From;
  For N := 1 To NU Do
  Begin
    Inc(K);
    If K >= NU Then K := 0;
    If Waiting(K) Then
    Begin
      NextUnit := K;
      Exit;
    End;
  End;
End;

{ premiere ville du joueur sans production }
Function IdleCity : LongInt;
Var K : LongInt;
Begin
  IdleCity := -1;
  If HumanP < 0 Then Exit;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = HumanP) And (C^[K].BuildK = BK_NONE) And
       ((C^[K].Flags And CF_PUPPET) = 0) Then
    Begin
      IdleCity := K;
      Exit;
    End;
End;

Function NeedTech : Boolean;
Var K : LongInt;
Begin
  NeedTech := False;
  If (HumanP < 0) Or (Pl[HumanP].CurTech >= 0) Then Exit;
  For K := 0 To NTECH - 1 Do
    If TechAvail(HumanP, K) Then
    Begin
      NeedTech := True;
      Exit;
    End;
End;

{ technologie disponible la moins chere menant a G (but de recherche) }
Function TechToward(P, G : LongInt) : LongInt;
Var Best, Bc, K, Depth : LongInt;
  Need : Array[0..NTECH - 1] Of Byte;

  Procedure Mark(K : LongInt);
  Begin
    If (K < 0) Or HasTech(P, K) Or (Need[K] <> 0) Then Exit;
    Need[K] := 1;
    Mark(TPre1[K]); Mark(TPre2[K]); Mark(TPre3[K]);
  End;

Begin
  TechToward := -1;
  If (G < 0) Or HasTech(P, G) Then Exit;
  For K := 0 To NTECH - 1 Do Need[K] := 0;
  Mark(G);
  Best := -1; Bc := MaxLongInt; Depth := 0;
  For K := 0 To NTECH - 1 Do
    If (Need[K] <> 0) And TechAvail(P, K) And (TechCost(P, K) < Bc) Then
    Begin
      Bc := TechCost(P, K); Best := K;
    End;
  TechToward := Best;
End;

{ ---- barre du haut ---- }

{ science par tour estimee d'apres les villes (comme ResearchTurn) }
Function SciRate(P : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = P) Then S := S + C^[K].YS;
  If Pl[P].Happy <= -10 Then S := S Div 2;
  If (Pl[P].Gold <= 0) And (Pl[P].GoldRate < 0) Then S := S + Pl[P].GoldRate;
  SciRate := MaxI(0, S);
End;

Procedure DrawTopBar;
Var X, P, K, Tn, Cst, Xr, Sr : LongInt; S : String;
Begin
  NoClip;
  Rect(0, 0, ScrW - 1, TopH - 1, C_GRAY);
  Bevel(0, 0, CW - 1, TopH - 1, C_WHITE, C_DGRAY);
  If Not GameReady Then Exit;
  P := HumanP;
  If P < 0 Then
  Begin
    Text(6, 2, 'Partie automatique - tour ' + IStr(Turn) + ' - ' + YearStr(Turn), C_TEXT);
    Exit;
  End;
  X := 4;
  IcoGold(X, 4); X := X + 14;
  S := NStr(Pl[P].Gold) + ' (' + SStr(Pl[P].GoldRate) + ')';
  Text(X, 2, S, C_TEXT); BtAdd(X - 14, 1, X + Length(S) * 8, TopH - 2, CM_TOPGOLD);
  X := X + Length(S) * 8 + 8;
  IcoSci(X, 4); X := X + 14;
  S := SStr(SciRate(P));
  Text(X, 2, S, C_SCI); X := X + Length(S) * 8 + 8;
  IcoCult(X, 4); X := X + 14;
  S := SStr(Pl[P].CultRate);
  Text(X, 2, S, C_CULT); BtAdd(X - 14, 1, X + Length(S) * 8, TopH - 2, CM_POLICY);
  X := X + Length(S) * 8 + 8;
  IcoHappy(X, 4, Pl[P].Happy); X := X + 14;
  S := IStr(Pl[P].Happy);
  If Pl[P].GATurns > 0 Then S := S + ' (' + #131'ge d''or ' + IStr(Pl[P].GATurns) + ')';
  If Pl[P].Happy < 0 Then Text(X, 2, S, C_RED) Else Text(X, 2, S, C_TEXT);
  X := X + Length(S) * 8 + 8;
  IcoFaith(X, 4); X := X + 13;
  S := NStr(Pl[P].Faith);
  Text(X, 2, S, C_FAITH); BtAdd(X - 13, 1, X + Length(S) * 8, TopH - 2, CM_RELIG);
  X := X + Length(S) * 8 + 8;
  If Pl3[P].Tour > 0 Then
  Begin
    IcoTour(X, 4); X := X + 13;
    S := NStr(Pl3[P].Tour);
    Text(X, 2, S, C_TEXT); BtAdd(X - 13, 1, X + Length(S) * 8, TopH - 2, CM_VICT);
    X := X + Length(S) * 8 + 8;
  End;
  { a droite : annee et tour }
  S := YearStr(Turn) + '  T' + IStr(Turn);
  Xr := CW - 6 - Length(S) * 8;
  Text(Xr, 2, S, C_TEXT);
  { au milieu : recherche en cours }
  K := Pl[P].CurTech;
  If K >= 0 Then
  Begin
    Cst := TechCost(P, K);
    Sr := SciRate(P);
    If Sr > 0 Then Tn := MaxI(1, CeilDiv(Cst - TechProg^[P * NTECH + K], Sr)) Else Tn := 999;
    S := TechName[K] + ' (' + IStr(Tn) + ')';
    S := Fit(S, (Xr - X - 24) Div 8);
    If Xr - X > 60 Then
    Begin
      Gauge(X, 4, X + 6, TopH - 5, TechProg^[P * NTECH + K], Cst, C_SCI);
      Text(X + 10, 2, S, C_SCI);
    End;
  End
  Else If RoundP < 0 Then
  Begin
    S := Fit('Choisir une recherche', (Xr - X - 8) Div 8);
    If (Tick Div 10) Mod 2 = 0 Then Text(X, 2, S, C_RED) Else Text(X, 2, S, C_TEXT);
  End;
  BtAdd(X, 1, Xr - 8, TopH - 2, CM_TOPSCI);
End;

{ ---- messages (en haut a gauche) ---- }

Procedure DrawNotes;
Var K, N, Y, W, C, L, J, H2 : LongInt; S, S2 : String;
Begin
  If HumanP < 0 Then Exit;
  N := 0; Y := TopH + 4;
  For K := 0 To NoteN - 1 Do
  Begin
    If NoteT[K] < Turn - 1 Then Break;
    If N >= 5 Then Break;
    { message long : coupe sur deux lignes a un espace }
    S := NoteS[K];
    If Length(S) < 4 Then Continue;
    L := (CW - 300) Div 8;
    S2 := '';
    If Length(S) > L Then
    Begin
      J := L;
      While (J > L Div 2) And (S[J] <> ' ') Do Dec(J);
      If J <= L Div 2 Then J := L;
      S2 := Fit(Copy(S, J + 1, 255), L);
      S := Copy(S, 1, J);
    End;
    W := MaxI(Length(S), Length(S2)) * 8 + 8;
    H2 := 17 + Ord(S2 <> '') * 16;
    RectT(4, Y, 4 + W, Y + H2, DarkT);
    RectT(4, Y, 4 + W, Y + H2, DarkT);
    If NoteT[K] = Turn Then C := C_WHITE Else C := C_LGRAY;
    Text(8, Y + 1, S, C);
    If S2 <> '' Then Text(8, Y + 17, S2, C);
    If NoteP[K] >= 0 Then BtAdd(4, Y, 4 + W, Y + H2, CM_NOTE + K);
    Y := Y + H2 + 2; Inc(N);
    If S2 <> '' Then Inc(N);
  End;
  { texte d'etat : au-dessus du panneau }
  If (StatusT > 0) And (StatusS <> '') Then
  Begin
    S := Fit(StatusS, (CW - 16) Div 8);
    W := Length(S) * 8 + 8;
    K := (CW - W) Div 2;
    Y := CH - PNH - 26;
    If Y < TopH + 110 Then Y := TopH + 110;
    RectT(K, Y, K + W, Y + 17, DarkT);
    RectT(K, Y, K + W, Y + 17, DarkT);
    Text(K + 4, Y + 1, S, C_YELLOW);
  End;
End;

{ ==================================================================== }
{ Partie 23 : panneau de l'unite, minicarte, effets, image complete     }
{ ==================================================================== }

{ l'amenagement W est-il possible sur la case I pour le joueur P ? }
Function ImpOk(I, P, W : LongInt) : Boolean;
Var R : LongInt;
Begin
  ImpOk := False;
  If (I < 0) Or (W <= 0) Or (W > I_FORT) Then Exit;
  If ((T^[I].Flags And TF_CITY) <> 0) Or IsWater(I) Or Impassable(I) Then Exit;
  If (T^[I].Imp = W) Or (T^[I].Imp = I_BARBCAMP) Then Exit;
  If (ImpTech[W] >= 0) And Not HasTech(P, ImpTech[W]) Then Exit;
  If (T^[I].Owner <> P + 1) And (W <> I_FORT) Then Exit;
  R := T^[I].Res;
  If (R > 0) And (ResTech[R] >= 0) And Not HasTech(P, ResTech[R]) Then R := 0;
  Case W Of
    I_FARM :
      ImpOk := (T^[I].Elev = E_FLAT) And ((T^[I].Ter = T_GRASS) Or (T^[I].Ter = T_PLAINS) Or (T^[I].Ter = T_TUNDRA) Or
        (T^[I].Feat = F_FLOOD) Or ((T^[I].Ter = T_DESERT) And ((T^[I].Flags And TF_FRESH) <> 0))) And
        (T^[I].Feat <> F_OASIS) And ((R = 0) Or (ResImp[R] = I_FARM));
    I_MINE : ImpOk := ((T^[I].Elev = E_HILL) And ((R = 0) Or (ResImp[R] = I_MINE))) Or ((R > 0) And (ResImp[R] = I_MINE));
    I_PASTURE, I_PLANT, I_CAMP, I_QUARRY, I_OIL : ImpOk := (R > 0) And (ResImp[R] = W);
    I_TPOST : ImpOk := (T^[I].Ter <> T_SNOW) And (T^[I].Feat <> F_OASIS) And ((R = 0) Or (ResKind[R] <> RK_STRAT));
    I_LUMBER : ImpOk := (T^[I].Feat = F_FOREST) And (R = 0);
    I_FORT : ImpOk := (T^[I].Owner = 0) Or (T^[I].Owner = P + 1);
  End;
End;

{ ---- actions proposees pour l'unite choisie ---- }

Var
  ActN : LongInt;
  ActId : Array[0..11] Of LongInt;
  ActS : Array[0..11] Of String[10];
  ActOn : Array[0..11] Of Boolean;

Procedure ActAdd(Id : LongInt; S : String; On : Boolean);
Begin
  If ActN > 11 Then Exit;
  ActId[ActN] := Id; ActS[ActN] := S; ActOn[ActN] := On;
  Inc(ActN);
End;

{ actions des unites de la phase 3 (personnages illustres, foi, archeologie,
  commerce) : en tete de liste pour rester visibles dans le panneau }
Procedure BuildActions3(K : LongInt);
Var I, P, Ty, G, R, Cn : LongInt; Ok : Boolean;
Begin
  I := U^[K].Pos; P := U^[K].Own; Ty := U^[K].Typ;
  Ok := U^[K].Mv > 0;
  Case Ty Of
    U_GREAT :
      Begin
        G := MaxI(0, MinI(NGP - 1, U^[K].Cargo));
        Case G Of
          GP_SCI : Begin ActAdd(CU_GP1, 'Acad'#130'mie', Ok); ActAdd(CU_GP2, 'D'#130'couvrir', Ok); End;
          GP_ENG : Begin ActAdd(CU_GP1, 'Manufact.', Ok); ActAdd(CU_GP2, 'Acc'#130'l'#130'rer', Ok); End;
          GP_MERC : Begin ActAdd(CU_GP1, 'Douane', Ok); ActAdd(CU_GP2, 'Mission', Ok); End;
          GP_ART, GP_WRIT, GP_MUS :
            Begin
              ActAdd(CU_GP1, 'Oeuvre', Ok);
              If G = GP_ART Then ActAdd(CU_GP2, 'Age d''or', Ok)
              Else If G = GP_WRIT Then ActAdd(CU_GP2, 'Trait'#130, Ok)
              Else ActAdd(CU_GP2, 'Tourn'#130'e', Ok);
            End;
          GP_GEN : ActAdd(CU_GP1, 'Citadelle', Ok);
          GP_ADM : ActAdd(CU_GP1, 'R'#130'parer', Ok);
        Else
          Begin
            R := Pl3[P].FoundRel;
            If (R < 0) And (NRelg < MaxRelig) Then ActAdd(CU_GP1, 'Religion', Ok And ((T^[I].Flags And TF_CITY) <> 0))
            Else If (R >= 0) And (Relg[R].Enh = 0) Then ActAdd(CU_GP1, 'Renforcer', Ok)
            Else ActAdd(CU_GP1, 'Lieu saint', Ok);
            ActAdd(CU_GP2, 'Propager', Ok And (CityNearTile(-1, I) >= 0) And (PlayerRel(P) >= 0));
          End;
        End;
      End;
    U_MISSION :
      ActAdd(CU_SPREAD, 'Propager', Ok And (CityNearTile(-1, I) >= 0));
    U_INQUIS :
      Begin
        Cn := -1;
        If (T^[I].Flags And TF_CITY) <> 0 Then Cn := T^[I].City;
        If Cn >= 0 Then
          If C^[Cn].Own <> P Then Cn := -1;
        ActAdd(CU_PURGE, 'Purifier', Ok And (Cn >= 0));
      End;
    U_ARCHEO :
      ActAdd(CU_DIG, 'Fouiller', Ok And ((T^[I].Flags And TF_DIG) <> 0));
    U_CARAVAN, U_CARGO :
      ActAdd(CU_ROUTE, 'Commerce', Ok And ((T^[I].Flags And TF_CITY) <> 0));
  End;
End;

Procedure BuildActions(K : LongInt);
Var I, P, W, N, Ty, Cl : LongInt; Why : String;
Begin
  ActN := 0;
  If Not MyUnit(K) Then Exit;
  I := U^[K].Pos; P := U^[K].Own; Ty := U^[K].Typ; Cl := UClass[Ty];
  BuildActions3(K);
  If (UFlags[Ty] And UF_FOUND) <> 0 Then ActAdd(CU_FOUND, '~Fonder', CanFoundAt(P, I, Why) And (U^[K].Mv > 0));
  If Ty = U_WORKER Then
  Begin
    If T^[I].Road = 0 Then ActAdd(CU_ROAD, '~Route', HasTech(P, TK_WHEL) And Not IsWater(I) And Not Impassable(I))
    Else If (T^[I].Road = 1) And HasTech(P, TK_CHFE) Then ActAdd(CU_RAIL, 'Rail', True);
    N := 0;
    For W := 1 To I_LUMBER Do
      If (N < 3) And ImpOk(I, P, W) Then
      Begin
        ActAdd(CU_IMP + W, Fit(ImpName[W], 9), True);
        Inc(N);
      End;
    If ((T^[I].Feat = F_FOREST) Or (T^[I].Feat = F_JUNGLE) Or (T^[I].Feat = F_MARSH)) And (T^[I].Owner = P + 1) Then
      ActAdd(CU_CHOP, 'D'#130'fricher', HasTech(P, TK_BRON) Or (T^[I].Feat = F_MARSH) And HasTech(P, TK_MASO));
    If (T^[I].Pill And 1) <> 0 Then ActAdd(CU_REPAIR, 'R'#130'parer', True);
    ActAdd(CU_AUTO, '~Auto', True);
  End
  Else If Ty = U_WORKBOAT Then
  Begin
    If (T^[I].Res > 0) And (ResImp[T^[I].Res] = I_FISH) And (T^[I].Imp = I_NONE) Then
      ActAdd(CU_IMP + I_FISH, 'P'#136'cheries', True);
    ActAdd(CU_AUTO, '~Auto', True);
  End;
  If Cl <> UC_CIVIL Then
  Begin
    If Not UnitNaval(K) Or ((T^[I].Flags And TF_CITY) <> 0) Then ActAdd(CU_FORT, 'Fortifier', True);
    If U^[K].HP < 100 Then ActAdd(CU_HEAL, '~Soigner', True);
    If (U^[K].Flags And UFL_PROMO) <> 0 Then ActAdd(CU_PROMO, '~Promotion', True);
    W := UpgradeTarget(K);
    If W >= 0 Then ActAdd(CU_UPGRADE, 'Am'#130'liorer', (T^[I].Owner = P + 1) And (Pl[P].Gold >= UpgradeCost(K, W)));
    If (T^[I].Imp > 0) And (T^[I].Imp < I_BARBCAMP) And (T^[I].Owner > 0) And (T^[I].Owner - 1 <> P) And
       AtWar(P, T^[I].Owner - 1) And ((T^[I].Pill And 1) = 0) Then ActAdd(CU_PILLAGE, 'Piller', True);
  End;
  If (Cl = UC_RECON) Or UnitNaval(K) Or (Cl <> UC_CIVIL) Then ActAdd(CU_EXPLORE, '~Explorer', True);
  If (U^[K].Ord <> O_NONE) Or (U^[K].Role = AR_WORK) Or (U^[K].Role = AR_EXPLORE) Then ActAdd(CU_WAKE, 'R'#130'veiller', True)
  Else ActAdd(CU_SLEEP, '~Veille', True);
  ActAdd(CU_SKIP, 'Passer', True);
  ActAdd(CU_DISBAND, 'Dissoudre', True);
End;

{ ---- panneau de l'unite (en bas a gauche) ---- }

Procedure DrawUnitPanel;
Var K, X0, Y0, S, Ty, J, Bx, By, Mm, V, Ix, Fr : LongInt; Str : String;
Begin
  K := SelU;
  If Not MyUnit(K) Then Exit;
  Ty := U^[K].Typ;
  X0 := 0; Y0 := CH - PNH;
  Rect(X0, Y0, X0 + PNW - 1, CH - 1, C_GRAY);
  Bevel(X0, Y0, X0 + PNW - 1, CH - 1, C_WHITE, C_DGRAY);
  Bevel(X0 + 1, Y0 + 1, X0 + PNW - 2, CH - 2, C_LGRAY, C_GRAY);
  { portrait : ciel, sol, la troupe en grand }
  Rect(X0 + 5, Y0 + 5, X0 + 80, Y0 + 37, Col(R_BLUE, 6));
  Rect(X0 + 5, Y0 + 22, X0 + 80, Y0 + 30, Col(R_BLUE, 7));
  If UnitNaval(K) Then
  Begin
    Rect(X0 + 5, Y0 + 38, X0 + 80, Y0 + 68, Col(R_OCEAN, 4));
    For J := 0 To 5 Do Rect(X0 + 8 + J * 12, Y0 + 46 + (J Mod 3) * 7, X0 + 13 + J * 12, Y0 + 46 + (J Mod 3) * 7, Col(R_OCEAN, 6));
  End
  Else
  Begin
    Rect(X0 + 5, Y0 + 38, X0 + 80, Y0 + 68, Col(R_GRASS, 4));
    For J := 0 To 7 Do Pix(X0 + 9 + J * 9, Y0 + 44 + (J * 5) Mod 20, Col(R_GRASS, 6));
  End;
  Bevel(X0 + 4, Y0 + 4, X0 + 81, Y0 + 69, C_DGRAY, C_WHITE);
  SetClip(X0 + 5, Y0 + 5, X0 + 80, Y0 + 68);
  Fr := 0;
  If UnitNaval(K) Then Fr := (Tick Div 3) Mod 4;
  S := UnitSprite(UFig[Ty], Fr, 2, 0);
  SprDraw(S, X0 + 43, Y0 + 60, TeamT[U^[K].Own]);
  NoClip;
  { textes }
  Ix := X0 + 88;
  TextB(Ix, Y0 + 4, Fit(UName[Ty], (PNW - 92) Div 8), C_TEXT);
  Str := '';
  If UStr[Ty] > 0 Then
  Begin
    IcoStr(Ix, Y0 + 23);
    Str := IStr(UStr[Ty]);
    If URng[Ty] > 0 Then Str := Str + '  tir ' + IStr(URng[Ty]) + ' (' + IStr(UnitRange(K)) + ')';
    Text(Ix + 14, Y0 + 21, Str, C_TEXT);
  End
  Else Text(Ix, Y0 + 21, 'Unit'#130' civile', C_TEXT);
  IcoMove(Ix, Y0 + 39);
  Mm := MaxMoves(K);
  Str := IStr(CeilDiv(U^[K].Mv, MV)) + '/' + IStr(Mm Div MV);
  Text(Ix + 14, Y0 + 37, Str, C_TEXT);
  { sante }
  V := U^[K].HP;
  Text(Ix + 64, Y0 + 37, 'PV', C_TEXT);
  If V > 60 Then J := C_GREEN Else If V > 30 Then J := C_GOLD Else J := C_RED;
  Gauge(Ix + 84, Y0 + 41, X0 + PNW - 10, Y0 + 48, V, 100, J);
  { experience, ordres }
  Str := 'Exp. ' + IStr(U^[K].Xp) + '/' + IStr(XpLevel[MinI(9, U^[K].Lvl)]);
  If U^[K].Lvl > 0 Then Str := Str + '  niv. ' + IStr(U^[K].Lvl);
  Case U^[K].Ord Of
    O_FORT : Str := 'Fortifi'#130 + ' (+' + IStr(U^[K].Fort * 25) + '%)';
    O_SLEEP : Str := 'En veille';
    O_GOTO : Str := 'En route';
    O_HEAL : Str := 'Se soigne';
    O_BUILD : Str := 'Chantier : ' + IStr(T^[U^[K].Pos].WProg) + '/' + IStr(WorkTurns(U^[K].Pos, T^[U^[K].Pos].WImp));
  End;
  If U^[K].Role = AR_WORK Then Str := 'Travail automatique';
  If U^[K].Role = AR_EXPLORE Then Str := 'Exploration';
  If (U^[K].Flags And UFL_EMB) <> 0 Then Str := 'Embarqu'#130'e';
  Text(Ix, Y0 + 53, Fit(Str, (PNW - 92) Div 8), C_DIM);
  { boutons d'action : deux rangees de quatre }
  BuildActions(K);
  For J := 0 To MinI(ActN, 8) - 1 Do
  Begin
    Bx := X0 + 4 + (J Mod 4) * 80; By := Y0 + 74 + (J Div 4) * 24;
    PushButton(Bx, By, Bx + 77, By + 20, ActS[J], ActOn[J], False);
    If ActOn[J] Then BtAdd(Bx, By, Bx + 77, By + 20, ActId[J]);
  End;
End;

{ ---- minicarte et bouton du tour (en bas a droite) ---- }

Var
  MiniX, MiniY : LongInt;

Procedure DrawMiniMap;
Var X, Y, Vx, Vw, Vy, Vh, A, Mx, Bx, Bw, Lbl, C : LongInt; S : String;
Begin
  If MiniDirty Or (MiniB = Nil) Then RenderMini;
  MiniX := CW - MiniW - 6; MiniY := CH - MiniH - 6;
  If MiniOn <> 0 Then
  Begin
    Rect(MiniX - 4, MiniY - 4, CW - 1, CH - 1, C_GRAY);
    Bevel(MiniX - 4, MiniY - 4, CW - 1, CH - 1, C_WHITE, C_DGRAY);
    Bevel(MiniX - 1, MiniY - 1, MiniX + MiniW, MiniY + MiniH, C_DGRAY, C_WHITE);
    For Y := 0 To MiniH - 1 Do
    Begin
      A := RowA(MiniY + Y);
      Move(MiniB^[Y * 256], TgtP^[A + MiniX], MiniW);
    End;
    { cadre de la vue }
    Vx := ViewX * MiniW Div MaxI(1, MapPixW);
    Vw := MaxI(4, ScrW * MiniW Div MaxI(1, MapPixW));
    Vy := MaxI(0, ViewY) * MiniH Div MaxI(1, MapPixH);
    Vh := MaxI(4, (MapBot - MapTop) * MiniH Div MaxI(1, MapPixH));
    SetClip(MiniX, MiniY, MiniX + MiniW - 1, MiniY + MiniH - 1);
    For Mx := 0 To 1 Do
    Begin
      Frame2(MiniX + Vx - Mx * MiniW, MiniY + Vy, MiniX + Vx + Vw - Mx * MiniW, MiniY + MinI(MiniH - 1, Vy + Vh), C_WHITE);
    End;
    NoClip;
    BtAdd(MiniX - DlgX, MiniY - DlgY, MiniX + MiniW - 1 - DlgX, MiniY + MiniH - 1 - DlgY, CM_MINI);
  End;
  { bouton du tour }
  Bw := MaxI(MiniW + 8, 186);
  Bx := CW - Bw - 2;
  If MiniOn <> 0 Then Y := MiniY - 32 Else Y := CH - 30;
  Lbl := 0;
  If RoundP >= 0 Then S := 'Tour des autres...'
  Else If GameOver <> 0 Then Begin S := 'Partie termin'#130'e'; Lbl := 4; End
  Else If NeedTech Then Begin S := 'Choisir une recherche'; Lbl := 1; End
  Else If IdleCity >= 0 Then Begin S := 'Choisir une production'; Lbl := 1; End
  Else If NextUnit(SelU) >= 0 Then Begin S := 'Unit'#130' suivante'; Lbl := 2; End
  Else Begin S := 'Tour suivant'; Lbl := 3; End;
  If (AutoAll <> 0) Then S := 'Mode automatique';
  ButtonFace(Bx, Y, Bx + Bw - 1, Y + 25, False);
  If Lbl = 3 Then
  Begin
    Rect(Bx + 3, Y + 3, Bx + Bw - 4, Y + 22, C_TITLE);
    If (Tick Div 12) Mod 2 = 0 Then C := C_WHITE Else C := C_YELLOW;
  End
  Else If Lbl = 1 Then C := C_RED
  Else C := C_TEXT;
  If RoundP >= 0 Then
  Begin
    Rect(Bx + 3, Y + 18, Bx + 3 + (Bw - 7) * MinI(RoundP, MAXCIV + MAXCS) Div (MAXCIV + MAXCS), Y + 22, C_SCI);
    C := C_DIM;
  End;
  CText(Bx + Bw Div 2, Y + 4, Fit(S, (Bw - 8) Div 8), C);
  If (Lbl > 0) And ((AutoAll = 0) Or (Lbl = 4)) Then BtAdd(Bx - DlgX, Y - DlgY, Bx + Bw - 1 - DlgX, Y + 25 - DlgY, CM_ENDTURN);
End;

{ ---- apercu du chemin et bulle de la case survolee ---- }

Procedure UpdatePreview;
Var K, G, Sv, J, Mm, Pl0, Pp0, Tn : LongInt; Save : Array[0..PATHMAX - 1] Of LongInt;
Begin
  K := SelU; G := HoverT;
  If (K = PvU) And (G = PvGoal) Then Exit;
  PvU := K; PvGoal := G; PvN := 0; PvAtt := 0;
  If Not MyUnit(K) Or (G < 0) Or (G = U^[K].Pos) Or Not HumanTurn Then Exit;
  If CanAttack(K, G) Then
  Begin
    PvAtt := 1;
    PredictAttack(K, G, PvDmgD, PvDmgA);
    If IsRanged(K) Then Exit;
  End;
  If U^[K].Mv <= 0 Then Mm := 0;
  { le chemin garde de l'unite est preserve }
  For J := 0 To PATHMAX - 1 Do Save[J] := UPath^[K * PATHMAX + J];
  Pl0 := U^[K].PLen; Pp0 := U^[K].PPos;
  Sv := U^[K].Mv;
  If U^[K].Mv <= 0 Then U^[K].Mv := MaxMoves(K);
  Tn := FindPath(K, G, AIN_LONG, PvAtt <> 0);
  If Tn >= 0 Then
  Begin
    Mm := MaxI(1, MaxMoves(K));
    PvN := U^[K].PLen;
    For J := 0 To PvN - 1 Do
    Begin
      PvT[J] := UPath^[K * PATHMAX + J];
      PvTn[J] := MaxI(0, PG^[PvT[J]] - 1) Div Mm;
      If Sv <= 0 Then Inc(PvTn[J]);
    End;
  End;
  U^[K].Mv := Sv;
  For J := 0 To PATHMAX - 1 Do UPath^[K * PATHMAX + J] := Save[J];
  U^[K].PLen := Pl0; U^[K].PPos := Pp0;
End;

Procedure DrawPreview;
Var J, Sx, Sy, Px, Py, C, Last : LongInt;
Begin
  If (PvN = 0) Or Not MyUnit(SelU) Or (PvU <> SelU) Then Exit;
  SetClip(0, MapTop, CW - 1, MapBot - 1);
  TileScreen(U^[SelU].Pos, Px, Py);
  Last := -1;
  For J := 0 To PvN - 1 Do
  Begin
    TileScreen(PvT[J], Sx, Sy);
    If PvTn[J] = 0 Then C := C_WHITE Else If PvTn[J] = 1 Then C := C_YELLOW Else C := C_GOLD;
    If AbsI(Sx - Px) < ZW[Zoom] * 2 Then
    Begin
      ThickLine(Px, Py, Sx, Sy, 2, C_BLACK);
      Line(Px, Py, Sx, Sy, C);
    End;
    Disc(Sx, Sy, 2 + Zoom, C_BLACK); Disc(Sx, Sy, 1 + Zoom, C);
    If (PvTn[J] <> Last) And ((J = PvN - 1) Or (PvTn[J + 1] <> PvTn[J])) And (PvTn[J] > 0) Then
    Begin
      Disc(Sx, Sy, 7, C_BLACK); Disc(Sx, Sy, 6, C);
      Small(Sx - 1 - Ord(PvTn[J] >= 10) * 2, Sy - 2, IStr(PvTn[J]), C_BLACK, -1);
      Last := PvTn[J];
    End;
    Px := Sx; Py := Sy;
  End;
  NoClip;
End;

{ bulle d'information : terrain, rendements, unites ; estimation du combat }
Procedure DrawTileTip;
Var I, X, Y, W, H, N, F, Pr, G, Sc, Cu, Fa, K, P, Bx : LongInt; L : Array[0..7] Of String[60]; S : String;
Begin
  I := HoverT;
  If (I < 0) Or (LDown <> 0) Or (DlgK <> DK_NONE) Or (MsY < MapTop) Then Exit;
  If Not Explored(HumanP, I) Then Exit;
  If MsSince(MsT) < 350 Then Exit;
  N := 0;
  S := TerName[T^[I].Ter];
  If T^[I].Elev = E_HILL Then S := S + ', colline';
  If T^[I].Elev = E_MOUNT Then S := 'Montagne';
  If T^[I].Feat > 0 Then S := S + ', ' + FeatName[T^[I].Feat];
  If HasRiver(I) Then S := S + ', rivi'#138're';
  L[N] := S; Inc(N);
  If (T^[I].Flags And TF_CITY) <> 0 Then
  Begin
    K := T^[I].City;
    L[N] := C^[K].Name + ' (' + PlName(C^[K].Own) + '), force ' + IStr(CityStrength(K)); Inc(N);
  End
  Else If T^[I].Owner > 0 Then
  Begin
    L[N] := 'Territoire : ' + PlName(T^[I].Owner - 1); Inc(N);
  End;
  If (T^[I].Res > 0) And ((ResTech[T^[I].Res] < 0) Or HasTech(HumanP, ResTech[T^[I].Res])) Then
  Begin
    L[N] := 'Ressource : ' + ResName[T^[I].Res]; Inc(N);
  End;
  If (T^[I].Imp > 0) Then
  Begin
    S := ImpName[T^[I].Imp];
    If (T^[I].Pill And 1) <> 0 Then S := S + ' (pill'#130')';
    If T^[I].Road = 1 Then S := S + ', route';
    If T^[I].Road = 2 Then S := S + ', voie ferr'#130'e';
    L[N] := S; Inc(N);
  End
  Else If T^[I].Road > 0 Then
  Begin
    If T^[I].Road = 1 Then L[N] := 'Route' Else L[N] := 'Voie ferr'#130'e';
    Inc(N);
  End;
  If Visible(HumanP, I) Then
  Begin
    K := T^[I].UM;
    If (K >= 0) Then
    Begin
      L[N] := UName[U^[K].Typ] + ' (' + PlAdj(U^[K].Own) + ') ' + IStr(U^[K].HP) + '%'; Inc(N);
    End;
    K := T^[I].UC;
    If (K >= 0) And (N < 7) Then
    Begin
      L[N] := UName[U^[K].Typ] + ' (' + PlAdj(U^[K].Own) + ')'; Inc(N);
    End;
  End;
  If (PvAtt <> 0) And (PvGoal = I) And (N < 7) Then
  Begin
    L[N] := 'Attaque : -' + IStr(PvDmgD) + ' / vous : -' + IStr(PvDmgA); Inc(N);
  End;
  TileYield(I, MaxI(0, HumanP), F, Pr, G, Sc, Cu, Fa);
  W := 0;
  For K := 0 To N - 1 Do W := MaxI(W, Length(L[K]) * 8);
  W := MaxI(W, 150) + 10;
  H := N * 16 + 22;
  X := MsX + 18; Y := MsY + 18;
  If X + W > CW - 2 Then X := MsX - W - 6;
  If Y + H > CH - 2 Then Y := MsY - H - 6;
  X := MaxI(0, X); Y := MaxI(TopH, Y);
  RectT(X + 3, Y + 3, X + W + 3, Y + H + 3, DarkT);
  Rect(X, Y, X + W, Y + H, C_PAPER);
  Frame2(X, Y, X + W, Y + H, C_BLACK);
  For K := 0 To N - 1 Do
    If (K = N - 1) And (PvAtt <> 0) And (PvGoal = I) Then Text(X + 5, Y + 3 + K * 16, L[K], C_RED)
    Else Text(X + 5, Y + 3 + K * 16, L[K], C_TEXT);
  { rendements en icones }
  Bx := X + 5; Y := Y + 4 + N * 16;
  IcoFood(Bx, Y); Text(Bx + 13, Y - 2, IStr(F), C_TEXT); Bx := Bx + 30;
  IcoProd(Bx, Y); Text(Bx + 13, Y - 2, IStr(Pr), C_TEXT); Bx := Bx + 30;
  IcoGold(Bx, Y); Text(Bx + 13, Y - 2, IStr(G), C_TEXT); Bx := Bx + 30;
  If Sc > 0 Then Begin IcoSci(Bx, Y); Text(Bx + 13, Y - 2, IStr(Sc), C_TEXT); Bx := Bx + 30; End;
  If Cu > 0 Then Begin IcoCult(Bx, Y); Text(Bx + 13, Y - 2, IStr(Cu), C_TEXT); End;
End;

{ ---- effets (combats, fondations) ---- }

Procedure FloatText(I : LongInt; S : String; C : LongInt);
Begin
  If FtN > 15 Then Exit;
  FtI[FtN] := I; FtS[FtN] := S; FtC[FtN] := C; FtT[FtN] := 0;
  Inc(FtN);
End;

Procedure FxStep;
Var K, J : LongInt;
Begin
  K := 0;
  While K < FxN Do
  Begin
    Inc(FxT[K]);
    If FxT[K] > FXDUR Then
    Begin
      For J := K To FxN - 2 Do
      Begin
        FxK[J] := FxK[J + 1]; FxA[J] := FxA[J + 1]; FxB[J] := FxB[J + 1]; FxP[J] := FxP[J + 1]; FxT[J] := FxT[J + 1];
      End;
      Dec(FxN);
    End
    Else Inc(K);
  End;
  K := 0;
  While K < FtN Do
  Begin
    Inc(FtT[K]);
    If FtT[K] > 30 Then
    Begin
      For J := K To FtN - 2 Do
      Begin
        FtI[J] := FtI[J + 1]; FtS[J] := FtS[J + 1]; FtC[J] := FtC[J + 1]; FtT[J] := FtT[J + 1];
      End;
      Dec(FtN);
    End
    Else Inc(K);
  End;
End;

Procedure Burst(X, Y, R, T : LongInt);
Var K, A, Rr : LongInt;
Begin
  Disc(X, Y, R, Col(R_ORANGE, 6));
  Disc(X, Y, R * 2 Div 3, Col(R_GOLD, 7));
  Disc(X, Y, R Div 3, C_WHITE);
  For K := 0 To 7 Do
  Begin
    A := K * 128 + T * 16;
    Rr := R + 3 + (K And 1) * 3;
    Line(X + ICos(A) * R Div 1024, Y + ISin(A) * R Div 1024, X + ICos(A) * Rr Div 1024, Y + ISin(A) * Rr Div 1024, Col(R_GOLD, 6));
  End;
End;

Procedure Smoke(X, Y, R, T : LongInt);
Begin
  Disc(X - R Div 2, Y - T Div 2, R, Col(R_GRAY, 4));
  Disc(X + R Div 2, Y - T Div 2 - 2, R * 3 Div 4, Col(R_GRAY, 5));
  Disc(X, Y - T - R Div 2, R * 2 Div 3, Col(R_GRAY, 6));
End;

Procedure DrawFx;
Var K, T0, Ax, Ay, Bx, By, X, Y, H, J, R, Sx, Sy : LongInt;
Begin
  If (FxN = 0) And (FtN = 0) Then Exit;
  SetClip(0, MapTop, CW - 1, MapBot - 1);
  For K := 0 To FxN - 1 Do
  Begin
    T0 := FxT[K];
    TileScreen(FxA[K], Ax, Ay); TileScreen(FxB[K], Bx, By);
    If AbsI(Bx - Ax) > ZW[Zoom] * 6 Then Bx := Ax;
    Ay := Ay + ZH[Zoom] Div 8; By := By + ZH[Zoom] Div 8;
    Case FxK[K] Of
      FX_MELEE :
        Begin
          { choc : etincelles autour du defenseur, puis poussiere }
          X := (Ax + Bx) Div 2 + (Bx - Ax) Div 4; Y := (Ay + By) Div 2 - 4;
          If T0 < 10 Then
          Begin
            For J := 0 To 5 Do
            Begin
              R := (Hash(J, T0, FxB[K]) Mod 12) - 6;
              Line(X + R, Y - 8 + J * 2, X - R, Y + 2 + J, Col(R_GOLD, 7));
            End;
            Burst(X, Y, 3 + T0 Div 2, T0);
          End
          Else Smoke(X, Y + 4, 4 + (T0 - 10) Div 2, T0 - 10);
        End;
      FX_RANGED :
        Begin
          { volee de fleches en arc }
          If T0 < 12 Then
            For J := 0 To 2 Do
            Begin
              X := Ax + (Bx - Ax) * T0 Div 12 + (J - 1) * 4;
              H := (T0 * (12 - T0)) Div 2;
              Y := Ay + (By - Ay) * T0 Div 12 - H - 8 + J * 2;
              Line(X, Y, X - (Bx - Ax) Div 14 - 2, Y + 2 - (T0 - 6) Div 2, C_BLACK);
              Pix(X, Y, C_WHITE);
            End
          Else Smoke(Bx, By, 3, T0 - 12);
        End;
      FX_GUN :
        Begin
          If T0 < 6 Then Burst(Ax + (Bx - Ax) Div 5, Ay - 6, 3, T0);
          Smoke(Ax + (Bx - Ax) Div 5, Ay - 4, 3 + T0 Div 3, T0 Div 2);
          If (T0 > 3) And (T0 < 12) Then
            For J := 0 To 3 Do Pix(Bx + (Hash(J, T0, 3) Mod 15) - 7, By - (Hash(J, T0, 4) Mod 12), C_WHITE);
        End;
      FX_CANNON, FX_CITYFIRE, FX_TORPEDO :
        Begin
          { boulet ou obus : arc, puis explosion et fumee }
          If T0 < 10 Then
          Begin
            X := Ax + (Bx - Ax) * T0 Div 10;
            H := (T0 * (10 - T0)) * 2 Div 3;
            If FxK[K] = FX_TORPEDO Then H := 0;
            Y := Ay + (By - Ay) * T0 Div 10 - H - 6;
            Disc(X, Y, 2, C_BLACK);
            If T0 < 3 Then Burst(Ax, Ay - 6, 4, T0);
            Smoke(Ax, Ay - 6, 3 + T0 Div 2, T0);
          End
          Else If T0 < 15 Then Burst(Bx, By - 4, 4 + (T0 - 10) * 2, T0)
          Else Smoke(Bx, By, 6, T0 - 15);
        End;
      FX_DEATH :
        Begin
          Smoke(Ax, Ay, 5 + T0 Div 3, T0);
          If T0 < 8 Then Burst(Ax, Ay - 4, 3, T0);
        End;
      FX_FOUND, FX_CAPTURE :
        Begin
          { etincelles dorees qui montent }
          For J := 0 To 9 Do
          Begin
            R := ZW[Zoom] Div 3 + T0;
            X := Ax + ICos(J * 102 + T0 * 20) * R Div 1024;
            Y := Ay - T0 * 2 + ISin(J * 102 + T0 * 20) * R Div 3072;
            Disc(X, Y, 1, Col(R_GOLD, 7 - (J And 1)));
          End;
          If FxK[K] = FX_CAPTURE Then Ring(Ax, Ay - 6, 4 + T0, C_WHITE);
        End;
      FX_PLANES :
        Begin
          X := Ax + (Bx - Ax) * T0 Div FXDUR; Y := Ay + (By - Ay) * T0 Div FXDUR - 20;
          Tri2(X - 6, Y, X + 6, Y, X, Y - 3, C_DGRAY); Rect(X - 2, Y - 6, X + 1, Y + 4, C_DGRAY);
        End;
    End;
  End;
  { textes flottants }
  For K := 0 To FtN - 1 Do
  Begin
    TileScreen(FtI[K], Sx, Sy);
    Sy := Sy - ZH[Zoom] Div 2 - FtT[K];
    TextOut(Sx - Length(FtS[K]) * 4, Sy, FtS[K], FtC[K], C_BLACK);
  End;
  NoClip;
End;

{ ==================================================================== }
{ Partie 24 : conseiller, boites de dialogue                            }
{ ==================================================================== }
{ Le conseiller est un hibou savant (Sophos) dessine par le programme :
  il apparait en haut a droite avec une bulle quand une situation merite
  un conseil (premier colon, recherche a choisir, ville sans production,
  barbares, guerre, mecontentement...). Chaque conseil n'est donne qu'une
  fois par partie ; "Ne plus afficher" le retire pour de bon (fichier
  IMPERIUM.CFG) ; Options -> Assistant le coupe ; Aide -> Conseil du
  moment le rappelle. }

Const
  AdvText : Array[0..NADV - 1] Of String[250] = (
    'Bienvenue dans Imperium ! Votre colon peut fonder la capitale : choisissez-le, puis appuyez sur B ou sur le bouton Fonder. Une case pr'#138's d''une rivi'#138're, de la mer ou sur une colline est un bon choix.',
    'Vos savants attendent une direction. Ouvrez l''arbre des technologies (touche T) et choisissez une recherche ; une technologie lointaine peut servir de but : le chemin sera suivi tout seul.',
    'Une ville n''a rien '#133' produire. Ouvrez-la (double-clic) et choisissez une unit'#130' ou un b'#131'timent. Clic droit dans la liste : ajouter '#133' la file d''attente.',
    'Vos ouvriers am'#130'nagent les cases : fermes pour la nourriture, mines sur les collines, routes entre les villes. Le bouton Auto les laisse travailler seuls.',
    'Les '#130'claireurs d'#130'couvrent la carte : ruines anciennes, merveilles naturelles et voisins. Le bouton Explorer les fait avancer tout seuls.',
    'Une seule ville ne fait pas un empire ! Construisez un colon (la ville doit avoir deux habitants) et fondez une deuxi'#138'me ville '#133' quelques cases de la premi'#138're.',
    'Des barbares r'#147'dent pr'#138's de vos terres ! Gardez une unit'#130' dans chaque ville et d'#130'truisez leurs campements : ils rapportent de l''or.',
    'Vous avez rencontr'#130' une autre civilisation. Le menu Civilisation, Empire et relations, montre les puissances connues et permet de faire la guerre ou la paix.',
    'La guerre est d'#130'clar'#130'e ! Fortifiez vos unit'#130's sur les collines et dans les villes. Survolez un ennemi avec une unit'#130' choisie : l''estimation du combat s''affiche.',
    'Votre peuple est m'#130'content et grandit moins vite. Construisez des temples et des ar'#138'nes, et am'#130'nagez des ressources de luxe pour retrouver le bonheur.',
    'Votre tr'#130'sor diminue. Les unit'#130's et les b'#131'timents co'#150'tent de l''entretien : construisez des march'#130's et des postes de traite, et reliez vos villes par des routes.',
    'Une unit'#130' a gagn'#130' assez d''exp'#130'rience pour une promotion. Choisissez-la avec le bouton Promotion : bonus selon le terrain, contre les villes, soins...',
    'Pour prendre une ville, affaiblissez d''abord sa d'#130'fense avec des archers, des catapultes ou des canons, puis entrez-y avec une unit'#130' de m'#136'l'#130'e.',
    'Une de vos villes ne grandit plus. Dans l'''#130'cran de la ville, faites travailler des cases riches en nourriture, ou construisez un grenier.',
    'Les merveilles du monde ne se b'#131'tissent qu''une fois sur toute la Terre : la premi'#138're civilisation qui en ach'#138've une l''emporte. Elles donnent des bonus puissants.',
    'Une nouvelle '#138're commence ! De nouvelles unit'#130's apparaissent : am'#130'liorez les anciennes (bouton Am'#130'liorer, sur votre territoire, contre de l''or).',
    'Un '#131'ge d''or commence ! Pendant quelques tours, la production augmente. Le bonheur en exc'#130'dent remplit d'#130'j'#133' la jauge du prochain.',
    'Une ville bless'#130'e se soigne un peu chaque tour. Des remparts et un ch'#131'teau renforcent sa d'#130'fense, et elle bombarde seule les ennemis proches.',
    'Les cit'#130's-'#144'tats sont de petits peuples ind'#130'pendants. Offrez-leur de l''or et remplissez leurs qu'#136'tes : amies, puis alli'#130'es, elles vous donnent bonus et voix au Congr'#138's.',
    'Pensez '#133' enregistrer votre partie (F2). Une sauvegarde automatique est faite tous les dix tours dans le dernier emplacement.',
    'Vos villes c'#147'ti'#138'res peuvent construire des navires : tri'#138'res d''abord, puis caravelles, fr'#130'gates et cuirass'#130's. Ils explorent, gardent les c'#147'tes et bombardent.',
    'Raccourcis : Entr'#130'e pour le tour suivant, N pour l''unit'#130' suivante, + et - pour le zoom, clic droit (ou clic gauche) pour d'#130'placer ou attaquer, T pour les technologies.',
    'Votre culture suffit pour une politique sociale. Ouvrez le carnet des politiques (touche O) : Tradition pour un petit empire solide, Libert'#130' pour s'''#130'tendre vite.',
    'Votre foi suffit pour un panth'#130'on : choisissez une croyance (menu Civilisation, Religions du monde). Chaque croyance n''appartient qu'''#133' une seule civilisation.',
    'Un personnage illustre attend vos ordres. Choisissez-le : ses actions (acad'#130'mie, manufacture, oeuvre, d'#130'couverte...) sont dans le panneau de l''unit'#130'.',
    'Vous pouvez ouvrir une route commerciale. Formez une caravane dans une ville, puis donnez-lui l''ordre Commerce : l'''#130'cran montre le gain de chaque destination.',
    'Une religion '#130'trang'#138're gagne vos villes. Achetez un inquisiteur avec la foi pour la chasser, ou des missionnaires pour r'#130'pandre la v'#147'tre.',
    'Votre civilisation entre dans l'''#138're industrielle : choisissez une id'#130'ologie dans le carnet des politiques (onglet Id'#130'ologie). Ce choix est d'#130'finitif.',
    'Le Congr'#138's mondial est fond'#130'. Ses r'#130'solutions s''appliquent '#133' tous ; vos cit'#130's-'#144'tats alli'#130'es votent avec vous (touche X).',
    'L''Arch'#130'ologie r'#130'v'#138'le des sites de fouilles sur la carte. Formez des arch'#130'ologues : chaque fouille donne un objet d''art ou un lieu de m'#130'moire.',
    'Le tourisme compte d'#130'sormais : oeuvres, merveilles et lieux de m'#130'moire rendent votre culture influente chez les autres (F9 : progression vers la victoire).');

Function AdvCond(N : LongInt) : Boolean;
Var P, K, Cn : LongInt; B : Boolean;
Begin
  AdvCond := False;
  P := HumanP;
  If P < 0 Then Exit;
  B := False;
  Case N Of
    0 : B := (Pl[P].NCity = 0) And (Turn < 10);
    1 : B := NeedTech And (Pl[P].NCity > 0);
    2 : B := IdleCity >= 0;
    3 :
      For K := 0 To NU - 1 Do
        If Waiting(K) And (U^[K].Typ = U_WORKER) And (Pl[P].NCity > 0) Then B := True;
    4 :
      For K := 0 To NU - 1 Do
        If Waiting(K) And (UClass[U^[K].Typ] = UC_RECON) Then B := True;
    5 :
      If (Pl[P].NCity = 1) And (Turn >= 20) Then
      Begin
        B := True;
        For K := 0 To NU - 1 Do
          If MyUnit(K) And (U^[K].Typ = U_SETTLER) Then B := False;
        For K := 0 To NC - 1 Do
          If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].BuildK = BK_UNIT) And (C^[K].BuildI = U_SETTLER) Then B := False;
      End;
    6 : B := EvBarb <> 0;
    7 : B := EvMet <> 0;
    8 : B := EvWar <> 0;
    9 : B := Pl[P].Happy < 0;
    10 : B := (Pl[P].GoldRate < 0) And (Turn > 5);
    11 :
      For K := 0 To NU - 1 Do
        If MyUnit(K) And ((U^[K].Flags And UFL_PROMO) <> 0) Then B := True;
    12 :
      For K := 0 To MAXCIV - 1 Do
        If (K <> P) And (Pl[K].Alive <> 0) And AtWar(P, K) Then
          For Cn := 0 To NC - 1 Do
            If (C^[Cn].Alive <> 0) And (C^[Cn].Own = K) And Explored(P, C^[Cn].Pos) Then B := True;
    13 :
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].YF <= 0) And (C^[K].Pop >= 2) Then B := True;
    14 :
      For K := B_FIRSTWONDER To B_LASTWONDER Do
        If (BTech[K] >= 0) And HasTech(P, BTech[K]) And (BldOwner[K] < 0) Then B := True;
    15 : B := Pl[P].Era >= 1;
    16 : B := Pl[P].GATurns > 0;
    17 :
      For K := 0 To NC - 1 Do
        If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].HP < CityMaxHP(K)) Then B := True;
    18 :
      For K := MAXCIV To MAXCIV + MAXCS - 1 Do
        If (Pl[K].Alive <> 0) And (Rel^[P, K].Met <> 0) Then B := True;
    19 : B := Turn >= 20;
    20 :
      If Turn > 30 Then
      Begin
        For K := 0 To NC - 1 Do
          If (C^[K].Alive <> 0) And (C^[K].Own = P) And ((C^[K].Flags And CF_COAST) <> 0) Then B := True;
        For K := 0 To NU - 1 Do
          If MyUnit(K) And UnitNaval(K) Then B := False;
      End;
    21 : B := True;
    22 : B := (Pl3[P].CultPool >= PolicyCostOf(P)) And (Pl[P].NCity > 0);
    23 : B := (Pl3[P].Pantheon < 0) And (Pl[P].Faith >= PantCost) And (FreeBelief(BL_PANTH, 0) >= 0);
    24 :
      For K := 0 To NU - 1 Do
        If Waiting(K) And (U^[K].Typ = U_GREAT) Then B := True;
    25 : B := (Turn > 40) And HasTech(P, UTech[U_CARAVAN]) And (TradeFree(P) > 0) And (CountType(P, U_CARAVAN) + CountType(P, U_CARGO) = 0);
    26 :
      If PlayerRel(P) >= 0 Then
        For Cn := 0 To NC - 1 Do
          If (C^[Cn].Alive <> 0) And (C^[Cn].Own = P) And (CityRel(Cn) >= 0) And (CityRel(Cn) <> PlayerRel(P)) Then B := True;
    27 : B := IdeoReady(P) And (Pl3[P].Ideo < 0);
    28 : B := CgOn <> 0;
    29 : B := (DigLeft > 0) And HasTech(P, TK_ARCE);
    30 : B := (Pl[P].Era >= 4) And (Pl3[P].Tour > 0);
  End;
  AdvCond := B;
End;

{ choisit le conseil a montrer (Force : meme deja vu ou masque) }
Procedure AdvCheck(Force : Boolean);
Var N, J : LongInt;
Begin
  If (HumanP < 0) Or (AutoAll <> 0) Then Exit;
  If Not Force And ((AdvOn = 0) Or (AdvCur >= 0)) Then Exit;
  For J := 0 To NADV - 1 Do
  Begin
    { le conseil 21 (raccourcis) vient en dernier }
    If J >= 21 Then N := J + 1 Else N := J;
    If J = NADV - 1 Then N := 21;
    If (N = 21) And Not Force Then Continue;
    If Not Force And (((AdvMask Shr N) And 1) <> 0) Then Continue;
    If Not Force And (((AdvShown Shr N) And 1) <> 0) Then Continue;
    If AdvCond(N) Then
    Begin
      AdvCur := N; AdvForced := Ord(Force);
      AdvShown := AdvShown Or (1 Shl N);
      PlaySnd(SN_ADVICE);
      Exit;
    End;
  End;
End;

{ le hibou savant (X, Y : haut-gauche, environ 72 x 92) }
Procedure DrawOwl(X, Y : LongInt);
Var Cx, Blink, K : LongInt;
Begin
  Cx := X + 36;
  { branche }
  ThickLine(X, Y + 88, X + 72, Y + 84, 4, Col(R_WOOD, 3));
  Line(X, Y + 86, X + 72, Y + 82, Col(R_WOOD, 5));
  Oval(X + 64, Y + 80, 5, 2, Col(R_FOLI, 4));
  { corps }
  Oval(Cx, Y + 60, 24, 26, Col(R_WOOD, 2));
  Oval(Cx, Y + 60, 22, 24, Col(R_WOOD, 4));
  Oval(Cx, Y + 64, 15, 18, Col(R_SAND, 5));
  For K := 0 To 5 Do
  Begin
    Line(Cx - 8 + (K Mod 3) * 8, Y + 56 + (K Div 3) * 9, Cx - 5 + (K Mod 3) * 8, Y + 59 + (K Div 3) * 9, Col(R_WOOD, 3));
    Line(Cx - 2 + (K Mod 3) * 8, Y + 56 + (K Div 3) * 9, Cx - 5 + (K Mod 3) * 8, Y + 59 + (K Div 3) * 9, Col(R_WOOD, 3));
  End;
  { ailes : la droite tient un rouleau }
  Oval(Cx - 22, Y + 62, 7, 17, Col(R_WOOD, 2));
  Oval(Cx - 21, Y + 61, 5, 15, Col(R_WOOD, 3));
  Oval(Cx + 24, Y + 54, 7, 13, Col(R_WOOD, 2));
  Rect(Cx + 18, Y + 40, Cx + 36, Y + 46, Col(R_WHITE, 6));
  Oval(Cx + 18, Y + 43, 2, 4, Col(R_WHITE, 4)); Oval(Cx + 36, Y + 43, 2, 4, Col(R_WHITE, 4));
  Line(Cx + 21, Y + 42, Cx + 33, Y + 42, Col(R_GRAY, 3)); Line(Cx + 21, Y + 44, Cx + 31, Y + 44, Col(R_GRAY, 3));
  { pattes }
  Rect(Cx - 9, Y + 84, Cx - 4, Y + 86, Col(R_ORANGE, 5)); Rect(Cx + 4, Y + 84, Cx + 9, Y + 86, Col(R_ORANGE, 5));
  { tete : aigrettes, disque facial, lunettes, bec }
  Tri2(Cx - 24, Y + 8, Cx - 12, Y + 18, Cx - 22, Y + 24, Col(R_WOOD, 3));
  Tri2(Cx + 24, Y + 8, Cx + 12, Y + 18, Cx + 22, Y + 24, Col(R_WOOD, 3));
  Oval(Cx, Y + 28, 23, 19, Col(R_WOOD, 2));
  Oval(Cx, Y + 28, 21, 17, Col(R_WOOD, 4));
  Oval(Cx - 9, Y + 28, 10, 10, Col(R_SAND, 6));
  Oval(Cx + 9, Y + 28, 10, 10, Col(R_SAND, 6));
  Blink := Ord((Tick Mod 110) < 4);
  If Blink = 0 Then
  Begin
    Disc(Cx - 9, Y + 28, 6, C_WHITE); Disc(Cx + 9, Y + 28, 6, C_WHITE);
    Disc(Cx - 8, Y + 29, 3, C_BLACK); Disc(Cx + 10, Y + 29, 3, C_BLACK);
    Pix(Cx - 9, Y + 27, C_WHITE); Pix(Cx + 9, Y + 27, C_WHITE);
  End
  Else
  Begin
    Rect(Cx - 14, Y + 28, Cx - 4, Y + 29, C_BLACK); Rect(Cx + 4, Y + 28, Cx + 14, Y + 29, C_BLACK);
  End;
  Ring(Cx - 9, Y + 28, 8, Col(R_GOLD, 3)); Ring(Cx + 9, Y + 28, 8, Col(R_GOLD, 3));
  Rect(Cx - 1, Y + 27, Cx + 1, Y + 27, Col(R_GOLD, 3));
  Tri2(Cx - 4, Y + 34, Cx + 4, Y + 34, Cx, Y + 42, Col(R_ORANGE, 5));
  Line(Cx - 3, Y + 34, Cx + 3, Y + 34, Col(R_ORANGE, 7));
  { toque de savant }
  Quad2(Cx - 18, Y + 9, Cx, Y + 3, Cx + 18, Y + 9, Cx, Y + 15, C_BLACK);
  Rect(Cx - 9, Y + 10, Cx + 9, Y + 14, Col(R_BLACK, 2));
  Line(Cx, Y + 9, Cx + 14, Y + 13, Col(R_GOLD, 6));
  Rect(Cx + 13, Y + 13, Cx + 15, Y + 19, Col(R_GOLD, 6));
End;

Procedure DrawAdvisor;
Var X, Y, W, H, L, Bx : LongInt;
Begin
  If (AdvCur < 0) Or (HumanP < 0) Or (DlgK <> DK_NONE) Then Exit;
  W := 296;
  X := CW - W - 84; Y := TopH + 6;
  If X < 4 Then X := 4;
  DlgX := 0; DlgY := 0;
  L := WrapN((W - 16) Div 8, 8, AdvText[AdvCur]);
  H := 22 + L * 16 + 32;
  Rect(X, Y, X + W, Y + H, C_PAPER);
  Frame2(X, Y, X + W, Y + H, C_BLACK);
  Tri2(X + W, Y + 30, X + W + 14, Y + 40, X + W, Y + 48, C_PAPER);
  Line(X + W, Y + 30, X + W + 14, Y + 40, C_BLACK); Line(X + W + 14, Y + 40, X + W, Y + 48, C_BLACK);
  TextB(X + 8, Y + 4, 'Sophos, votre conseiller', C_TITLE);
  L := Wrap(X + 8, Y + 22, (W - 16) Div 8, 8, AdvText[AdvCur], C_TEXT);
  Bx := Y + H - 26;
  BtAdd(X, Y, X + W, Y + H, CM_ADVOK + 100);
  PushButton(X + 8, Bx, X + 100, Bx + 20, 'Compris', True, True);
  BtAdd(X + 8, Bx, X + 100, Bx + 20, CM_ADVOK);
  If AdvForced = 0 Then
  Begin
    PushButton(X + 110, Bx, X + W - 8, Bx + 20, 'Ne plus afficher', True, False);
    BtAdd(X + 110, Bx, X + W - 8, Bx + 20, CM_ADVHIDE);
  End;
  DrawOwl(CW - 80, Y + 4);
End;

{ ==================================================================== }
{ Partie 24 bis : portraits des dirigeants (dessin anime)               }
{ ==================================================================== }
{ Chaque dirigeant est une caricature originale dessinee par le
  programme, au style des dessins animes : grosse tete, traits exageres,
  contour noir de deux points autour de chaque piece, couleurs vives et
  ombres en aplats (deux ou trois teintes, sans degrade). Le portrait
  fait 224 x 256 points ; il est fait de trois couches :
  - le decor du palais (opaque), propre a chaque civilisation ;
  - le personnage (costume, cou, tete, nez, cheveux, coiffe, barbe),
    transparent autour, pose sur le decor avec un leger mouvement de
    respiration (ou un tremblement de colere) ;
  - les traits animes, redessines a chaque image : yeux (clignement,
    regard qui se deplace, paupieres selon l'humeur), sourcils, bouche
    (forme selon l'humeur, et quatre formes qui alternent pendant que le
    dirigeant parle), moustache qui suit la bouche, lunettes, et les
    effets de dessin anime : rougeur et fumee de la colere, larmes de la
    defaite, etincelles de la joie.
  Le decor et le personnage sont dessines une seule fois dans deux
  images en memoire (cache par dirigeant) : l'animation ne coute que la
  recopie et les traits du visage.
  Humeurs : content, neutre, mefiant, furieux, moqueur, abattu. }

Const
  PORW = 224; PORH = 256;
  MO_HAPPY = 0; MO_NEUTRAL = 1; MO_WARY = 2; MO_ANGRY = 3; MO_MOCK = 4; MO_SAD = 5;
  NMOOD = 6;
  NPOR = 22;              { 15 dirigeants, 5 emissaires, 2 tampons }
  MoodName : Array[0..NMOOD - 1] Of String[10] = ('Content', 'Neutre', 'M'#130'fiant', 'Furieux', 'Moqueur', 'Abattu');
  { moustaches }
  MU_NONE = 0; MU_WALRUS = 1; MU_THIN = 2; MU_DROOP = 3; MU_FULL = 4; MU_CURL = 5; MU_GRAY = 6;

Var
  PorBg, PorCh : Array[0..NPOR - 1] Of PBA;
  PorKey : Array[0..NPOR - 1] Of LongInt;
  PX, PY : Array[0..39] Of LongInt;
  PN, OL : LongInt;
  { parametres du visage courant }
  FcX, FcY, FcRx, FcRy, FcJaw, FcEyeDx, FcEyeY, FcEyeRx, FcEyeRy, FcIris, FcBrowR, FcBrowS, FcBrowW : LongInt;
  FcMouthY, FcMouthW, FcSkinR, FcSkinS, FcMust, FcMustR, FcMustS, FcFem, FcGlass, FcKohl, FcLip : LongInt;
  FcCheekY, FcNoseY, FcPhase, FcBeard, FcBrowY : LongInt;
  PorWho : LongInt;
  PorClipH : LongInt;        { hauteur visible du portrait (ecran d'echange) }

{ ---- primitives a contour noir ---- }

Function CR(R, S : LongInt) : LongInt;
Begin
  CR := Col(R, Clamp(S, 0, 7));
End;

Procedure PtClr;
Begin
  PN := 0;
End;

Procedure Pt(X, Y : LongInt);
Begin
  If PN < 40 Then
  Begin
    PX[PN] := X; PY[PN] := Y;
    Inc(PN);
  End;
End;

{ polygone plein (points PX, PY) par balayage }
Procedure PolyFill(Cl : LongInt);
Var Y, Y0, Y1, K, J, N, Tm : LongInt; Xs : Array[0..39] Of LongInt;
Begin
  If PN < 3 Then Exit;
  Y0 := PY[0]; Y1 := PY[0];
  For K := 1 To PN - 1 Do
  Begin
    If PY[K] < Y0 Then Y0 := PY[K];
    If PY[K] > Y1 Then Y1 := PY[K];
  End;
  Y0 := MaxI(Y0, ClY1); Y1 := MinI(Y1, ClY2);
  For Y := Y0 To Y1 Do
  Begin
    N := 0;
    For K := 0 To PN - 1 Do
    Begin
      J := K + 1;
      If J >= PN Then J := 0;
      If ((PY[K] <= Y) And (PY[J] > Y)) Or ((PY[J] <= Y) And (PY[K] > Y)) Then
        If N < 40 Then
        Begin
          Xs[N] := PX[K] + (Y - PY[K]) * (PX[J] - PX[K]) Div (PY[J] - PY[K]);
          Inc(N);
        End;
    End;
    For K := 1 To N - 1 Do
    Begin
      Tm := Xs[K]; J := K - 1;
      While J >= 0 Do
      Begin
        If Xs[J] <= Tm Then Break;
        Xs[J + 1] := Xs[J];
        Dec(J);
      End;
      Xs[J + 1] := Tm;
    End;
    K := 0;
    While K + 1 < N Do
    Begin
      Rect(Xs[K], Y, Xs[K + 1], Y, Cl);
      K := K + 2;
    End;
  End;
End;

{ polygone a contour noir (epaisseur OL) }
Procedure OPoly(Cl : LongInt);
Var K, J : LongInt;
Begin
  If OL > 0 Then
    For K := 0 To PN - 1 Do
    Begin
      J := K + 1;
      If J >= PN Then J := 0;
      ThickLine(PX[K], PY[K], PX[J], PY[J], OL * 2 + 1, C_BLACK);
    End;
  PolyFill(Cl);
End;

Procedure OOval(Cx, Cy, Rx, Ry, Cl : LongInt);
Begin
  If OL > 0 Then Oval(Cx, Cy, Rx + OL, Ry + OL, C_BLACK);
  Oval(Cx, Cy, Rx, Ry, Cl);
End;

{ ombre en aplats : lumiere en haut a gauche }
Procedure CelFill(Cx, Cy, Rx, Ry, R, Base : LongInt);
Var Dy, Dx, W, V, S : LongInt;
Begin
  If Rx < 1 Then Rx := 1;
  If Ry < 1 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    For Dx := -W To W Do
    Begin
      V := Dx * 256 Div Rx + Dy * 256 Div Ry;
      S := Base;
      If V > 110 Then Dec(S);
      If V > 250 Then Dec(S);
      If V < -230 Then Inc(S);
      Pix(Cx + Dx, Cy + Dy, CR(R, S));
    End;
  End;
End;

Procedure OCel(Cx, Cy, Rx, Ry, R, Base : LongInt);
Begin
  If OL > 0 Then Oval(Cx, Cy, Rx + OL, Ry + OL, C_BLACK);
  CelFill(Cx, Cy, Rx, Ry, R, Base);
End;

Procedure ORect(X1, Y1, X2, Y2, Cl : LongInt);
Begin
  If OL > 0 Then Rect(X1 - OL, Y1 - OL, X2 + OL, Y2 + OL, C_BLACK);
  Rect(X1, Y1, X2, Y2, Cl);
End;

{ rectangle ombre : bande claire a gauche, sombre a droite }
Procedure CelRect(X1, Y1, X2, Y2, R, Base : LongInt);
Var W : LongInt;
Begin
  If OL > 0 Then Rect(X1 - OL, Y1 - OL, X2 + OL, Y2 + OL, C_BLACK);
  W := X2 - X1 + 1;
  Rect(X1, Y1, X2, Y2, CR(R, Base));
  Rect(X1, Y1, X1 + W Div 6, Y2, CR(R, Base + 1));
  Rect(X2 - W Div 4, Y1, X2, Y2, CR(R, Base - 1));
End;

Procedure OLine(X1, Y1, X2, Y2, W, Cl : LongInt);
Begin
  If OL > 0 Then ThickLine(X1, Y1, X2, Y2, W + OL * 2, C_BLACK);
  ThickLine(X1, Y1, X2, Y2, W, Cl);
End;

Procedure OTri(X1, Y1, X2, Y2, X3, Y3, Cl : LongInt);
Begin
  PtClr; Pt(X1, Y1); Pt(X2, Y2); Pt(X3, Y3);
  OPoly(Cl);
End;

Procedure OQuad(X1, Y1, X2, Y2, X3, Y3, X4, Y4, Cl : LongInt);
Begin
  PtClr; Pt(X1, Y1); Pt(X2, Y2); Pt(X3, Y3); Pt(X4, Y4);
  OPoly(Cl);
End;

{ ovale tramee (transparence a 50 %) }
Procedure DOval(Cx, Cy, Rx, Ry, Cl : LongInt);
Var Dy, W, X : LongInt;
Begin
  If Ry < 1 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256) Div (Ry * 16);
    For X := Cx - W To Cx + W Do
      If ((X + Cy + Dy) And 1) = 0 Then Pix(X, Cy + Dy, Cl);
  End;
End;

{ degrade vertical tramee d'une rampe (teintes S1 -> S2) }
Procedure VGrad(X1, Y1, X2, Y2, R, S1, S2 : LongInt);
Var Y, X, H, V, S, F, A : LongInt;
Begin
  H := MaxI(1, Y2 - Y1);
  For Y := Y1 To Y2 Do
  Begin
    V := S1 * 64 + (S2 - S1) * 64 * (Y - Y1) Div H;
    S := V Div 64; F := V - S * 64;
    If (Y < ClY1) Or (Y > ClY2) Then Continue;
    A := RowA(Y);
    For X := MaxI(X1, ClX1) To MinI(X2, ClX2) Do
      If Bayer[(Y And 7) * 8 + (X And 7)] < F Then TgtP^[A + X] := CR(R, S + 1) Else TgtP^[A + X] := CR(R, S);
  End;
End;

{ feuille (laurier, olivier) : losange oriente (angle sur 1024) }
Procedure Leaf(X, Y, L, Wd, Ang, Cl : LongInt);
Var Cx, Sy, Px, Py : LongInt;
Begin
  Cx := ICos(Ang); Sy := ISin(Ang);
  Px := -Sy; Py := Cx;
  PtClr;
  Pt(X - Cx * L Div 32768, Y - Sy * L Div 32768);
  Pt(X + Px * Wd Div 16384, Y + Py * Wd Div 16384);
  Pt(X + Cx * L Div 32768, Y + Sy * L Div 32768);
  Pt(X - Px * Wd Div 16384, Y - Py * Wd Div 16384);
  OPoly(Cl);
End;

{ bouclette de cheveux }
Procedure Curl(X, Y, R, Rmp, S : LongInt);
Begin
  OCel(X, Y, R, R, Rmp, S);
  Pix(X - R Div 3, Y - R Div 3, CR(Rmp, S + 2));
  Pix(X - R Div 3 + 1, Y - R Div 3, CR(Rmp, S + 2));
End;

{ joyau a facettes }
Procedure Jewel(X, Y, R, Rmp : LongInt);
Begin
  OL := 1;
  OCel(X, Y, R, R, Rmp, 5);
  Pix(X - R Div 2, Y - R Div 2, C_WHITE);
  OL := 2;
End;

{ ---- la tete ---- }

Function EllIn(Dx, Dy, Rx, Ry : LongInt) : Boolean;
Begin
  If (Rx < 1) Or (Ry < 1) Then EllIn := False
  Else EllIn := Dx * Dx * 256 Div (Rx * Rx) + Dy * Dy * 256 Div (Ry * Ry) <= 256;
End;

{ forme de la tete : crane + machoire (FcJaw : 0 ovale, 1 carree,
  2 ronde et joufflue, 3 longue, 4 large, 5 fine) ; G : marge }
Function HeadIn(Dx, Dy, G : LongInt) : Boolean;
Var Rx, Ry, Jy, Jrx, Jry, W : LongInt;
Begin
  Rx := FcRx + G; Ry := FcRy + G;
  HeadIn := True;
  If EllIn(Dx, Dy, Rx, Ry) Then Exit;
  Case FcJaw Of
    1 :
      Begin
        { machoire carree : rectangle aux coins arrondis }
        Jy := FcRy * 55 Div 100;
        W := FcRx * 86 Div 100 + G;
        If (Dy >= 0) And (Dy <= FcRy + 8 + G) And (AbsI(Dx) <= W) Then
        Begin
          If Dy > FcRy + 8 - 16 Then
          Begin
            If EllIn(AbsI(Dx) - (W - 16), Dy - (FcRy + 8 - 16), 16 + G Div 2, 16 + G) Or (AbsI(Dx) <= W - 16) Then Exit;
          End
          Else Exit;
        End;
        HeadIn := False;
        Exit;
      End;
    2 : Begin Jy := FcRy * 25 Div 100; Jrx := FcRx * 98 Div 100; Jry := FcRy * 82 Div 100; End;
    3 : Begin Jy := FcRy * 48 Div 100; Jrx := FcRx * 70 Div 100; Jry := FcRy * 76 Div 100; End;
    4 : Begin Jy := FcRy * 30 Div 100; Jrx := FcRx * 104 Div 100; Jry := FcRy * 72 Div 100; End;
    5 : Begin Jy := FcRy * 42 Div 100; Jrx := FcRx * 64 Div 100; Jry := FcRy * 70 Div 100; End;
  Else
    Begin Jy := FcRy * 36 Div 100; Jrx := FcRx * 80 Div 100; Jry := FcRy * 72 Div 100; End;
  End;
  HeadIn := EllIn(Dx, Dy - Jy, Jrx + G, Jry + G);
End;

{ tete complete : cou, oreilles, visage ombre, joues ; Nose : forme du
  nez (0 bouton, 1 boule, 2 droit et long, 3 busque, 4 large) ; Ear :
  taille des oreilles (0 : cachees) }
Procedure CartoonHead(Nose, Ear : LongInt);
Var X, Y, Dx, Dy, V, S, Sk, B, Y0, Y1 : LongInt;
Begin
  Sk := FcSkinR; B := FcSkinS;
  OL := 2;
  { cou }
  PtClr;
  Pt(FcX - FcRx * 40 Div 100, FcY + FcRy * 60 Div 100); Pt(FcX + FcRx * 40 Div 100, FcY + FcRy * 60 Div 100);
  Pt(FcX + FcRx * 46 Div 100, FcY + FcRy + 44); Pt(FcX - FcRx * 46 Div 100, FcY + FcRy + 44);
  OPoly(CR(Sk, B - 1));
  Rect(FcX - FcRx * 40 Div 100, FcY + FcRy + 6, FcX + FcRx * 40 Div 100, FcY + FcRy + 12, CR(Sk, B - 2));
  { oreilles }
  If Ear > 0 Then
  Begin
    OCel(FcX - FcRx + 3, FcY + 8, Ear * 2 Div 3, Ear, Sk, B);
    OCel(FcX + FcRx - 3, FcY + 8, Ear * 2 Div 3, Ear, Sk, B - 1);
    Oval(FcX - FcRx + 3, FcY + 9, Ear Div 3, Ear * 2 Div 3, CR(Sk, B - 2));
    Oval(FcX + FcRx - 3, FcY + 9, Ear Div 3, Ear * 2 Div 3, CR(Sk, B - 3));
  End;
  { visage : contour puis aplats }
  Y0 := FcY - FcRy - 3; Y1 := FcY + FcRy * 2;
  For Y := Y0 To Y1 Do
  Begin
    Dy := Y - FcY;
    For X := FcX - FcRx - 12 To FcX + FcRx + 12 Do
    Begin
      Dx := X - FcX;
      If HeadIn(Dx, Dy, 0) Then
      Begin
        V := Dx * 256 Div FcRx + Dy * 200 Div FcRy;
        S := B;
        If V > 120 Then Dec(S);
        If V > 300 Then Dec(S);
        If V < -250 Then Inc(S);
        If Dy > FcRy * 105 Div 100 Then Dec(S);
        Pix(X, Y, CR(Sk, S));
      End
      Else If HeadIn(Dx, Dy, 2) Then Pix(X, Y, C_BLACK);
    End;
  End;
  { joues roses }
  DOval(FcX - FcEyeDx - 6, (FcY + FcCheekY), 11, 6, CR(R_PINK, 6));
  DOval(FcX + FcEyeDx + 6, (FcY + FcCheekY), 11, 6, CR(R_PINK, 5));
  { nez }
  OL := 2;
  Case Nose Of
    0 : OCel(FcX + 1, (FcY + FcNoseY), 7, 6, Sk, B);
    1 :
      Begin
        OCel(FcX + 1, (FcY + FcNoseY) + 1, 11, 9, Sk, B);
        Disc(FcX - 4, (FcY + FcNoseY) + 5, 1, CR(Sk, B - 3)); Disc(FcX + 6, (FcY + FcNoseY) + 5, 1, CR(Sk, B - 3));
      End;
    2 :
      Begin
        ThickLine(FcX - 1, (FcY + FcNoseY) - 18, FcX + 5, (FcY + FcNoseY) - 2, 3, CR(Sk, B - 2));
        OCel(FcX + 3, (FcY + FcNoseY) + 1, 8, 7, Sk, B);
        Oval(FcX - 4, (FcY + FcNoseY) + 4, 3, 2, CR(Sk, B - 1));
      End;
    3 :
      Begin
        ThickLine(FcX - 2, (FcY + FcNoseY) - 18, FcX + 6, (FcY + FcNoseY) - 4, 3, CR(Sk, B - 2));
        OCel(FcX + 4, (FcY + FcNoseY), 9, 8, Sk, B);
        Oval(FcX + 4, (FcY + FcNoseY) + 7, 6, 2, CR(Sk, B - 2));
      End;
  Else
    Begin
      OCel(FcX, (FcY + FcNoseY) + 1, 13, 8, Sk, B);
      Disc(FcX - 5, (FcY + FcNoseY) + 4, 2, CR(Sk, B - 3)); Disc(FcX + 5, (FcY + FcNoseY) + 4, 2, CR(Sk, B - 3));
    End;
  End;
  Pix(FcX - 2, (FcY + FcNoseY) - 2, CR(Sk, 7)); Pix(FcX - 1, (FcY + FcNoseY) - 2, CR(Sk, 7));
End;

{ ---- traits animes (dans l'image affichee, Ox / Oy : coin du portrait) ---- }

Var
  AnOx, AnOy : LongInt;

{ un oeil : centre (Ex, Ey), demi-axes, paupiere du haut (Top : part
  cachee en 1/16, Slope : inclinaison, positive = coin interieur plus
  bas), paupiere du bas (Bot), regard (Gx, Gy), Side : -1 oeil gauche }
Procedure Eye(Ex, Ey, Rx, Ry, Top, Slope, Bot, Gx, Gy, Side : LongInt);
Var X, Y, Dx, Dy, W, Lt, Lb, Ir, Pu, Cl, Sk, Ix, Iy, Kh : LongInt;
Begin
  Sk := CR(FcSkinR, FcSkinS);
  Ir := Rx * 60 Div 100; Pu := Rx * 32 Div 100;
  Ix := Ex + Gx; Iy := Ey + Gy;
  Oval(Ex, Ey, Rx + 2, Ry + 2, C_BLACK);
  For Dy := -Ry To Ry Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256 + Ry * 16) Div (Ry * 16);
    Y := Ey + Dy;
    For Dx := -W To W Do
    Begin
      X := Ex + Dx;
      { paupieres : limite haute et basse a cette colonne }
      Lt := Ey - Ry + (2 * Ry * Top) Div 16 - Slope * Dx * Side Div MaxI(1, Rx);
      Lb := Ey + Ry - (2 * Ry * Bot) Div 16;
      If (Y < Lt) Or (Y > Lb) Then Cl := Sk
      Else If (X - Ix) * (X - Ix) + (Y - Iy) * (Y - Iy) <= Pu * Pu Then Cl := C_BLACK
      Else If (X - Ix) * (X - Ix) + (Y - Iy) * (Y - Iy) <= Ir * Ir Then
      Begin
        If Y < Iy - Ir Div 3 Then Cl := CR(FcIris, 3) Else Cl := CR(FcIris, 4);
      End
      Else If Dx * 3 > W * 2 Then Cl := CR(R_WHITE, 5)
      Else Cl := CR(R_WHITE, 7);
      Pix(X, Y, Cl);
    End;
  End;
  { reflet }
  Rect(Ix - Pu, Iy - Pu, Ix - Pu + 1, Iy - Pu + 1, C_WHITE);
  { traits des paupieres }
  For Dx := -Rx To Rx Do
  Begin
    W := Ry * ISqrt(Rx * Rx * 256 - Dx * Dx * 256) Div (Rx * 16);
    Lt := Ey - Ry + (2 * Ry * Top) Div 16 - Slope * Dx * Side Div MaxI(1, Rx);
    If Lt < Ey - W Then Lt := Ey - W;
    If Lt <= Ey + W Then
    Begin
      Kh := 2;
      If (Top > 1) Or (FcKohl <> 0) Then Kh := 3;
      Rect(Ex + Dx, Lt - Kh + 1, Ex + Dx, Lt, C_BLACK);
    End;
    Lb := Ey + Ry - (2 * Ry * Bot) Div 16;
    If (Bot > 0) And (Lb >= Ey - W) And (Lb <= Ey + W) Then Rect(Ex + Dx, Lb, Ex + Dx, Lb + 1, C_BLACK);
  End;
  { cils (dames) et khol }
  If FcFem <> 0 Then
  Begin
    Lt := Ey - Ry + (2 * Ry * Top) Div 16;
    ThickLine(Ex - Side * Rx, Lt + Ry Div 2, Ex - Side * (Rx + 5), Lt + Ry Div 2 - 5, 2, C_BLACK);
    ThickLine(Ex - Side * (Rx - 3), Lt + 2, Ex - Side * (Rx + 2), Lt - 4, 2, C_BLACK);
  End;
  If FcKohl <> 0 Then
    ThickLine(Ex - Side * Rx, Ey, Ex - Side * (Rx + 9), Ey - 3, 3, C_BLACK);
End;

{ oeil ferme (clignement) ou rieur (Happy : arc vers le haut) }
Procedure EyeShut(Ex, Ey, Rx, Ry, Happy : LongInt);
Var Dx, Dy, Px, Py : LongInt;
Begin
  If Happy = 0 Then
  Begin
    Oval(Ex, Ey, Rx + 1, Ry + 1, CR(FcSkinR, FcSkinS));
    Px := Ex - Rx; Py := Ey;
    For Dx := -Rx To Rx Do
    Begin
      Dy := Ry * ISqrt(Rx * Rx * 256 - Dx * Dx * 256) Div (Rx * 16) Div 3;
      ThickLine(Px, Py, Ex + Dx, Ey + Dy, 3, C_BLACK);
      Px := Ex + Dx; Py := Ey + Dy;
    End;
    If FcFem <> 0 Then
    Begin
      ThickLine(Ex - Rx + 3, Ey + 3, Ex - Rx, Ey + 7, 2, C_BLACK);
      ThickLine(Ex + Rx - 3, Ey + 3, Ex + Rx, Ey + 7, 2, C_BLACK);
    End;
  End
  Else
  Begin
    Oval(Ex, Ey, Rx + 1, Ry + 1, CR(FcSkinR, FcSkinS));
    Px := Ex - Rx; Py := Ey + 3;
    For Dx := -Rx To Rx Do
    Begin
      Dy := Ry * ISqrt(Rx * Rx * 256 - Dx * Dx * 256) Div (Rx * 16) * 2 Div 3;
      ThickLine(Px, Py, Ex + Dx, Ey + 3 - Dy, 3, C_BLACK);
      Px := Ex + Dx; Py := Ey + 3 - Dy;
    End;
  End;
End;

{ sourcil : Inner / Outer = decalage vertical des bouts, Arch = bosse }
Procedure Brow(Cx, Cy, Side, Inner, Outer, Arch : LongInt);
Var X1, Y1, X2, Y2, Xm, Ym, W, Cl : LongInt;
Begin
  W := FcBrowW;
  X1 := Cx + Side * (FcEyeRx + 4); Y1 := Cy + Outer;          { bout exterieur }
  X2 := Cx - Side * (FcEyeRx - 2); Y2 := Cy + Inner;          { bout interieur }
  Xm := (X1 + X2) Div 2; Ym := (Y1 + Y2) Div 2 - Arch;
  Cl := CR(FcBrowR, FcBrowS);
  ThickLine(X1, Y1, Xm, Ym, W + 2, C_BLACK); ThickLine(Xm, Ym, X2, Y2, W + 3, C_BLACK);
  ThickLine(X1, Y1, Xm, Ym, W - 1, Cl); ThickLine(Xm, Ym, X2, Y2, W, Cl);
  If W >= 7 Then
  Begin
    { sourcils broussailleux }
    ThickLine(X2, Y2 - 2, X2 - Side * 3, Y2 - 6, 2, Cl);
    ThickLine(Xm, Ym - 2, Xm + Side * 2, Ym - 6, 2, Cl);
    ThickLine(X1, Y1 - 1, X1 + Side * 4, Y1 - 4, 2, Cl);
  End;
End;

{ bouche : coins releves de CuL / CuR (negatif : tombants), ouverture H,
  dents (Teeth : 0 aucune, 1 en haut, 2 serrees en haut et en bas) }
Procedure Mouth(Mx, My, Hw, CuL, CuR, H, Teeth : LongInt);
Var X, Tp, Bt, Cu, T2, Y, Cl, Tt, PxL, PyL, Lc : LongInt;
Begin
  If Hw < 2 Then Hw := 2;
  Tt := MaxI(2, H Div 3);
  Lc := C_BLACK;
  If FcLip <> 0 Then Lc := CR(R_RED, 3);
  If H <= 1 Then
  Begin
    { bouche fermee : un trait courbe }
    PxL := Mx - Hw; PyL := My - CuL;
    For X := -Hw To Hw Do
    Begin
      If X < 0 Then Cu := CuL Else Cu := CuR;
      T2 := X * X * 256 Div (Hw * Hw);
      Tp := My - Cu * T2 Div 256;
      ThickLine(PxL, PyL, Mx + X, Tp, 3, C_BLACK);
      PxL := Mx + X; PyL := Tp;
    End;
    If FcLip <> 0 Then
    Begin
      Oval(Mx, My + 3, Hw * 2 Div 3, 2, CR(R_RED, 4));
      Rect(Mx - Hw Div 3, My - 3, Mx + Hw Div 3, My - 2, CR(R_RED, 4));
    End;
    { fossettes }
    Pix(Mx - Hw - 2, My - CuL - 1, C_BLACK); Pix(Mx + Hw + 2, My - CuR - 1, C_BLACK);
    Exit;
  End;
  For X := -Hw To Hw Do
  Begin
    If X < 0 Then Cu := CuL Else Cu := CuR;
    T2 := X * X * 256 Div (Hw * Hw);
    Tp := My - Cu * T2 Div 256;
    Bt := Tp + H * (256 - T2) Div 256;
    For Y := Tp To Bt Do
    Begin
      If (Teeth > 0) And (Y < Tp + Tt) Then Cl := CR(R_WHITE, 7)
      Else If (Teeth = 2) And (Y > Bt - Tt) Then Cl := CR(R_WHITE, 6)
      Else If (Y > Bt - H Div 3) And (AbsI(X) * 10 < Hw * 6) Then Cl := CR(R_PINK, 4)
      Else Cl := CR(R_RED, 0);
      Pix(Mx + X, Y, Cl);
    End;
    Rect(Mx + X, Tp - 2, Mx + X, Tp, Lc);
    Rect(Mx + X, Bt, Mx + X, Bt + 2, Lc);
    If FcLip <> 0 Then Pix(Mx + X, Bt + 3, CR(R_RED, 5));
  End;
  Rect(Mx - Hw - 2, My - CuL - 2, Mx - Hw, My - CuL + 1, Lc);
  Rect(Mx + Hw, My - CuR - 2, Mx + Hw + 2, My - CuR + 1, Lc);
  If Teeth = 2 Then Rect(Mx - Hw + 3, (My + My + H) Div 2, Mx + Hw - 3, (My + My + H) Div 2, CR(R_GRAY, 4));
End;

{ moustache, qui se souleve quand la bouche s'ouvre }
Procedure Mustache(Mx, My, Kind, Lift : LongInt);
Var Cl, Cd, K : LongInt;
Begin
  If Kind = MU_NONE Then Exit;
  Cl := CR(FcMustR, FcMustS); Cd := CR(FcMustR, FcMustS - 2);
  My := My - Lift;
  OL := 2;
  Case Kind Of
    MU_WALRUS :
      Begin
        { grosse moustache en brosse qui cache la levre }
        OCel(Mx - 13, My - 4, 16, 9, FcMustR, FcMustS);
        OCel(Mx + 13, My - 4, 16, 9, FcMustR, FcMustS - 1);
        OTri(Mx - 28, My - 4, Mx - 34, My + 10, Mx - 18, My + 2, Cl);
        OTri(Mx + 28, My - 4, Mx + 34, My + 10, Mx + 18, My + 2, Cd);
        Rect(Mx - 24, My - 4, Mx + 24, My + 1, Cl);
        For K := 0 To 9 Do
          Line(Mx - 25 + K * 5, My - 8, Mx - 27 + K * 5, My + 4, CR(FcMustR, FcMustS + 1));
      End;
    MU_THIN :
      Begin
        OLine(Mx - 4, My - 6, Mx - 18, My - 1, 3, Cl);
        OLine(Mx + 4, My - 6, Mx + 18, My - 1, 3, Cl);
      End;
    MU_DROOP :
      Begin
        { longue moustache tombante (Gengis Khan) }
        OLine(Mx - 3, My - 7, Mx - 16, My - 2, 4, Cl);
        OLine(Mx + 3, My - 7, Mx + 16, My - 2, 4, Cl);
        OLine(Mx - 16, My - 2, Mx - 20, My + 22 + Lift, 3, Cl);
        OLine(Mx + 16, My - 2, Mx + 20, My + 22 + Lift, 3, Cl);
      End;
    MU_FULL :
      Begin
        OCel(Mx - 9, My - 5, 12, 6, FcMustR, FcMustS);
        OCel(Mx + 9, My - 5, 12, 6, FcMustR, FcMustS - 1);
      End;
    MU_CURL :
      Begin
        OLine(Mx - 3, My - 6, Mx - 16, My - 3, 4, Cl);
        OLine(Mx + 3, My - 6, Mx + 16, My - 3, 4, Cl);
        OLine(Mx - 16, My - 3, Mx - 21, My - 9, 3, Cl);
        OLine(Mx + 16, My - 3, Mx + 21, My - 9, 3, Cl);
      End;
    MU_GRAY :
      Begin
        OCel(Mx - 8, My - 5, 10, 5, FcMustR, FcMustS);
        OCel(Mx + 8, My - 5, 10, 5, FcMustR, FcMustS - 1);
        OLine(Mx - 14, My - 3, Mx - 17, My + 4, 2, Cl);
        OLine(Mx + 14, My - 3, Mx + 17, My + 4, 2, Cl);
      End;
  End;
End;

{ etincelle (joie) }
Procedure Sparkle(X, Y, R, Cl : LongInt);
Begin
  ThickLine(X - R, Y, X + R, Y, 2, Cl);
  ThickLine(X, Y - R, X, Y + R, 2, Cl);
  Line(X - R Div 2, Y - R Div 2, X + R Div 2, Y + R Div 2, Cl);
  Line(X - R Div 2, Y + R Div 2, X + R Div 2, Y - R Div 2, Cl);
End;

{ les traits animes du visage ; Talk : le dirigeant parle ; Dy : decalage
  vertical (respiration) ; Dx : tremblement }
Procedure FaceAnim(Mood, Talk, Ddx, Ddy : LongInt);
Var Ex1, Ex2, Ey, Gx, Gy, Top, Slope, Bot, Blink, Ph, Mx, My, Hw, CuL, CuR, H, Th, K, Bi, Bo, Ba, Sh, Fr,
  By, Rx, Ry, Bl2, Bi2, Bo2, Ba2, Lift : LongInt;
Begin
  Ex1 := AnOx + FcX - FcEyeDx + Ddx; Ex2 := AnOx + FcX + FcEyeDx + Ddx;
  Ey := AnOy + FcY + FcEyeY + Ddy;
  Rx := FcEyeRx; Ry := FcEyeRy;
  Ph := Tick + FcPhase;
  K := Ph Mod 331;
  Blink := Ord((Ph Mod 113) < 3) Or Ord((K = 40) Or (K = 41) Or (K = 46) Or (K = 47));
  Fr := (Tick Div 3) Mod 4;
  { regard : vers le joueur, coups d'oeil de cote de temps en temps }
  Gx := 0; Gy := 1;
  K := (Ph Div 70) Mod 6;
  If K = 2 Then Gx := -Rx Div 3;
  If K = 4 Then Gx := Rx Div 3;
  Top := 3; Slope := 0; Bot := 0;
  Bi := 0; Bo := 0; Ba := 3;
  Bi2 := 0; Bo2 := 0; Ba2 := 3;
  Case Mood Of
    MO_HAPPY : Begin Top := 2; Bot := 3; Bi := -3; Bo := -1; Ba := 5; Bi2 := -3; Bo2 := -1; Ba2 := 5; End;
    MO_WARY :
      Begin
        Top := 6; Bot := 3; Slope := 1; Gx := Rx * 2 Div 5; If K >= 3 Then Gx := -Rx * 2 Div 5;
        Bi := 3; Bo := 2; Ba := 1; Bi2 := -4; Bo2 := -2; Ba2 := 4;
      End;
    MO_ANGRY : Begin Top := 5; Slope := 5; Bot := 1; Gy := 0; Gx := 0; Bi := 8; Bo := -5; Ba := 0; Bi2 := 8; Bo2 := -5; Ba2 := 0; End;
    MO_MOCK : Begin Top := 5; Bot := 2; Gx := Rx Div 4; Gy := -1; Bi := -7; Bo := -4; Ba := 6; Bi2 := 3; Bo2 := 2; Ba2 := 1; End;
    MO_SAD : Begin Top := 5; Slope := -4; Bot := 0; Gy := 3; Bi := -6; Bo := 4; Ba := 1; Bi2 := -6; Bo2 := 4; Ba2 := 1; End;
  End;
  { les sourcils suivent la parole }
  Sh := 0;
  If (Talk <> 0) And (Fr = 2) Then Sh := -2;
  If (Mood = MO_HAPPY) And (Talk = 0) And (((Ph Div 90) Mod 3) = 1) Then
  Begin
    EyeShut(Ex1, Ey, Rx, Ry, 1); EyeShut(Ex2, Ey, Rx, Ry, 1);
  End
  Else If Blink <> 0 Then
  Begin
    EyeShut(Ex1, Ey, Rx, Ry, 0); EyeShut(Ex2, Ey, Rx, Ry, 0);
  End
  Else
  Begin
    Eye(Ex1, Ey, Rx, Ry, Top, Slope, Bot, Gx, Gy, -1);
    If Mood = MO_MOCK Then Eye(Ex2, Ey, Rx, Ry, 8, 0, 3, Gx, Gy, 1)
    Else Eye(Ex2, Ey, Rx, Ry, Top, Slope, Bot, Gx, Gy, 1);
  End;
  By := Ey - Ry - 9 + FcBrowY;
  Brow(Ex1, By + Sh, -1, Bi, Bo, Ba);
  Brow(Ex2, By + Sh, 1, Bi2, Bo2, Ba2);
  { lunettes rondes }
  If FcGlass <> 0 Then
  Begin
    Ring(Ex1, Ey, Rx + 5, C_BLACK); Ring(Ex1, Ey, Rx + 6, C_BLACK);
    Ring(Ex2, Ey, Rx + 5, C_BLACK); Ring(Ex2, Ey, Rx + 6, C_BLACK);
    ThickLine(Ex1 + Rx + 5, Ey - 2, Ex2 - Rx - 5, Ey - 2, 2, C_BLACK);
    ThickLine(Ex1 - Rx - 6, Ey - 2, Ex1 - Rx - 16, Ey - 4, 2, C_BLACK);
    ThickLine(Ex2 + Rx + 6, Ey - 2, Ex2 + Rx + 16, Ey - 4, 2, C_BLACK);
    Pix(Ex1 - Rx + 1, Ey - Ry + 2, C_WHITE); Pix(Ex2 - Rx + 1, Ey - Ry + 2, C_WHITE);
  End;
  { bouche }
  Mx := AnOx + FcX + Ddx; My := AnOy + FcY + FcMouthY + Ddy;
  Hw := FcMouthW Div 2;
  CuL := 0; CuR := 0; H := 0; Th := 1;
  Case Mood Of
    MO_HAPPY : Begin CuL := 7; CuR := 7; H := 9; End;
    MO_NEUTRAL : Begin CuL := 1; CuR := 1; H := 0; End;
    MO_WARY : Begin CuL := -2; CuR := 1; H := 0; Hw := Hw * 2 Div 3; Mx := Mx + 3; End;
    MO_ANGRY : Begin CuL := -6; CuR := -6; H := 10; Th := 2; End;
    MO_MOCK : Begin CuL := -1; CuR := 8; H := 0; Mx := Mx + 4; End;
    MO_SAD : Begin CuL := -6; CuR := -6; H := 0; Hw := Hw * 3 Div 4; End;
  End;
  If Talk <> 0 Then
  Begin
    { quatre formes qui alternent pendant la parole }
    Case Fr Of
      0 : H := MaxI(H Div 2, 3);
      1 : H := MaxI(H, 11);
      2 : Begin H := 7; Hw := Hw * 3 Div 4; End;
      3 : H := MaxI(H, 15);
    End;
    If Mood = MO_ANGRY Then Begin H := H + 3; Hw := Hw + 3; End;
    If (Th = 1) And (H < 6) Then Th := 1;
  End;
  Lift := H Div 4;
  Mouth(Mx, My, Hw, CuL, CuR, H, Th);
  Mustache(Mx, My, FcMust, Lift);
  { effets }
  Case Mood Of
    MO_ANGRY :
      Begin
        OvalT(Ex1 - 4, Ey + Ry + 10, 13, 7, BadT); OvalT(Ex2 + 4, Ey + Ry + 10, 13, 7, BadT);
        { veine de colere sur le front }
        K := AnOx + FcX + FcRx Div 2 + Ddx; Bl2 := AnOy + FcY - FcRy * 6 Div 10 + Ddy;
        ThickLine(K - 6, Bl2 - 2, K - 1, Bl2 - 2, 3, CR(R_RED, 4)); ThickLine(K + 1, Bl2 - 2, K + 6, Bl2 - 2, 3, CR(R_RED, 4));
        ThickLine(K - 6, Bl2 + 3, K - 1, Bl2 + 3, 3, CR(R_RED, 4)); ThickLine(K + 1, Bl2 + 3, K + 6, Bl2 + 3, 3, CR(R_RED, 4));
        { fumee qui sort des oreilles }
        For K := 0 To 2 Do
        Begin
          Bl2 := (Tick * 2 + K * 11) Mod 34;
          OL := 1;
          OOval(AnOx + FcX - FcRx - 8 - Bl2 Div 3 + Ddx, AnOy + FcY - Bl2 + Ddy, 4 + Bl2 Div 6, 3 + Bl2 Div 8, CR(R_WHITE, 6 - Bl2 Div 12));
          OOval(AnOx + FcX + FcRx + 8 + Bl2 Div 3 + Ddx, AnOy + FcY - Bl2 + Ddy, 4 + Bl2 Div 6, 3 + Bl2 Div 8, CR(R_WHITE, 6 - Bl2 Div 12));
          OL := 2;
        End;
      End;
    MO_HAPPY :
      Begin
        K := (Tick Div 4) Mod 12;
        If K < 4 Then Sparkle(AnOx + FcX + FcRx + 12, AnOy + FcY - FcRy + 6, 2 + K * 2, CR(R_GOLD, 7));
        If (K >= 6) And (K < 10) Then Sparkle(AnOx + FcX - FcRx - 10, AnOy + FcY - FcRy + 20, 2 + (K - 6) * 2, CR(R_GOLD, 7));
      End;
    MO_SAD :
      Begin
        { larmes qui coulent }
        K := (Tick * 2) Mod 40;
        OL := 1;
        OOval(Ex1 + 2, Ey + Ry + 2 + K, 3, 4, CR(R_CYAN, 6));
        OOval(Ex2 - 2, Ey + Ry + 2 + (K + 20) Mod 40, 3, 4, CR(R_CYAN, 6));
        OL := 2;
      End;
    MO_WARY :
      Begin
        { goutte de sueur }
        K := (Tick Div 2) Mod 30;
        If K < 20 Then
        Begin
          OL := 1;
          OOval(AnOx + FcX + FcRx - 4 + Ddx, AnOy + FcY - FcRy Div 2 + K Div 2 + Ddy, 3, 5, CR(R_CYAN, 6));
          OL := 2;
        End;
      End;
    MO_MOCK :
      Begin
        If ((Tick Div 6) Mod 4) < 2 Then
        Begin
          Text8(AnOx + FcX + FcRx + 4, AnOy + FcY + FcMouthY - 14, 'h', C_BLACK);
          Text8(AnOx + FcX + FcRx + 10, AnOy + FcY + FcMouthY - 20, 'h', C_BLACK);
        End;
      End;
  End;
End;

{ ---- decors et costumes : pieces communes ---- }

{ colonne cannelee avec chapiteau et base }
Procedure Column(X, Y1, Y2, W, R, S : LongInt);
Var K : LongInt;
Begin
  OL := 2;
  CelRect(X - W Div 2, Y1 + 10, X + W Div 2, Y2 - 8, R, S);
  K := X - W Div 2 + 4;
  While K < X + W Div 2 - 2 Do
  Begin
    Rect(K, Y1 + 12, K, Y2 - 10, CR(R, S - 2));
    K := K + 5;
  End;
  CelRect(X - W Div 2 - 6, Y1, X + W Div 2 + 6, Y1 + 9, R, S + 1);
  OCel(X - W Div 2 - 4, Y1 + 9, 4, 4, R, S);
  OCel(X + W Div 2 + 4, Y1 + 9, 4, 4, R, S - 1);
  CelRect(X - W Div 2 - 5, Y2 - 8, X + W Div 2 + 5, Y2, R, S);
End;

{ rideau a plis verticaux }
Procedure Drape(X1, Y1, X2, Y2, R, S, Folds : LongInt);
Var X, V, W : LongInt;
Begin
  W := MaxI(1, X2 - X1);
  For X := X1 To X2 Do
  Begin
    V := ISin((X - X1) * 1024 * Folds Div W) * 2 Div 16384;
    Rect(X, Y1, X, Y2, CR(R, S + V));
    If V <= -2 Then Rect(X, Y1, X, Y2, CR(R, S - 3));
  End;
  Frame2(X1, Y1, X2, Y2, C_BLACK);
End;

{ draperie en feston en haut du decor }
Procedure Swag(X1, X2, Y, Depth, R, S : LongInt);
Var X, B, W, V : LongInt;
Begin
  W := MaxI(1, X2 - X1);
  For X := X1 To X2 Do
  Begin
    B := Y + Depth * ISin((X - X1) * 512 Div W) Div 16384;
    V := ISin((X - X1) * 1024 * 3 Div W) * 2 Div 16384;
    Rect(X, 0, X, B, CR(R, S + V));
    Rect(X, B - 4, X, B - 2, CR(R, S - 2));
    Rect(X, B + 1, X, B + 2, C_BLACK);
  End;
End;

{ bandes : recolore FromC en ToC une bande sur deux (Period points) }
Procedure Stripes(X1, Y1, X2, Y2, FromC, ToC, Period : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    If ((Y Div MaxI(1, Period Div 2)) And 1) = 0 Then
      For X := X1 To X2 Do
        If GetPix(X, Y) = FromC Then Pix(X, Y, ToC);
End;

{ recolore une teinte dans un rectangle (motifs) }
Procedure Recolor(X1, Y1, X2, Y2, FromC, ToC : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If GetPix(X, Y) = FromC Then Pix(X, Y, ToC);
End;

{ epaules et buste ; W : demi-largeur aux epaules }
Procedure Shoulders(R, S, W : LongInt);
Begin
  OL := 2;
  PtClr;
  Pt(112 - 34, FcY + FcRy + 24); Pt(112 + 34, FcY + FcRy + 24);
  Pt(112 + W, FcY + FcRy + 52); Pt(112 + W + 12, 262); Pt(112 - W - 12, 262); Pt(112 - W, FcY + FcRy + 52);
  OPoly(CR(R, S));
  PtClr;
  Pt(112 + 40, FcY + FcRy + 30); Pt(112 + W, FcY + FcRy + 52); Pt(112 + W + 12, 262); Pt(112 + 60, 262);
  PolyFill(CR(R, S - 1));
  PtClr;
  Pt(112 - W + 6, FcY + FcRy + 54); Pt(112 - 50, FcY + FcRy + 40); Pt(112 - 60, 262); Pt(112 - W - 4, 262);
  PolyFill(CR(R, S + 1));
End;

{ couronne a fleurons : centre X, base Y, demi-largeur W, hauteur H }
Procedure Crown(X, Y, W, H, R, Jw : LongInt);
Var K, N, Px : LongInt;
Begin
  OL := 2;
  N := 5;
  For K := 0 To N - 1 Do
  Begin
    Px := X - W + K * 2 * W Div (N - 1);
    OTri(Px - 6, Y - 6, Px + 6, Y - 6, Px, Y - H, CR(R_GOLD, 6 - (K Mod 2)));
    OCel(Px, Y - H, 3, 3, R_GOLD, 7);
  End;
  CelRect(X - W - 4, Y - 8, X + W + 4, Y, R_GOLD, 6);
  For K := 0 To 2 Do Jewel(X - W + 6 + K * (W - 6), Y - 4, 3, Jw);
End;

{ fenetre a petits carreaux, avec ciel }
Procedure SkyWindow(X1, Y1, X2, Y2, Sky : LongInt);
Var K : LongInt;
Begin
  OL := 3;
  ORect(X1, Y1, X2, Y2, CR(R_WOOD, 3));
  VGrad(X1 + 4, Y1 + 4, X2 - 4, Y2 - 4, Sky, 5, 7);
End;

Procedure WindowBars(X1, Y1, X2, Y2 : LongInt);
Var K : LongInt;
Begin
  Rect((X1 + X2) Div 2 - 1, Y1 + 4, (X1 + X2) Div 2 + 1, Y2 - 4, CR(R_WOOD, 3));
  K := Y1 + (Y2 - Y1) Div 3;
  Rect(X1 + 4, K - 1, X2 - 4, K + 1, CR(R_WOOD, 3));
  K := Y1 + (Y2 - Y1) * 2 Div 3;
  Rect(X1 + 4, K - 1, X2 - 4, K + 1, CR(R_WOOD, 3));
End;

{ bouton dore }
Procedure Button(X, Y : LongInt);
Begin
  OL := 1;
  OCel(X, Y, 3, 3, R_GOLD, 6);
  OL := 2;
End;

{ epaulette a franges }
Procedure Epaulette(X, Y, Side : LongInt);
Var K : LongInt;
Begin
  OL := 2;
  OCel(X, Y, 20, 8, R_GOLD, 6);
  For K := 0 To 8 Do
    OLine(X - 18 + K * 4, Y + 6, X - 19 + K * 4 + Side, Y + 18, 2, CR(R_GOLD, 5 + (K And 1)));
  OCel(X, Y - 1, 12, 5, R_GOLD, 7);
End;

{ chevelure bouclee le long d'un arc d'ellipse (angles sur 1024) }
Procedure CurlArc(Cx, Cy, Rx, Ry, A1, A2, N, R, Rmp, S : LongInt);
Var K, A : LongInt;
Begin
  OL := 2;
  For K := 0 To N - 1 Do
  Begin
    A := A1 + (A2 - A1) * K Div MaxI(1, N - 1);
    Curl(Cx + Rx * ICos(A) Div 16384, Cy + Ry * ISin(A) Div 16384, R + (K Mod 2), Rmp, S - (K Mod 2));
  End;
End;

{ calotte de cheveux sur le crane (de l'angle A1 a A2, sens horaire
  ecran : 512 a gauche, 768 en haut, 0 a droite) }
Procedure HairCap(Rmp, S, Low : LongInt);
Begin
  OL := 2;
  PtClr;
  Pt(FcX - FcRx - 3, FcY + Low);
  Pt(FcX - FcRx - 2, FcY - FcRy Div 3);
  Pt(FcX - FcRx * 3 Div 4, FcY - FcRy * 4 Div 5);
  Pt(FcX - FcRx Div 3, FcY - FcRy - 6);
  Pt(FcX + FcRx Div 3, FcY - FcRy - 6);
  Pt(FcX + FcRx * 3 Div 4, FcY - FcRy * 4 Div 5);
  Pt(FcX + FcRx + 2, FcY - FcRy Div 3);
  Pt(FcX + FcRx + 3, FcY + Low);
  Pt(FcX + FcRx - 6, FcY + Low);
  Pt(FcX + FcRx - 9, FcY - FcRy * 6 Div 10);
  Pt(FcX + FcRx Div 3, FcY - FcRy * 8 Div 10);
  Pt(FcX - FcRx Div 3, FcY - FcRy * 8 Div 10);
  Pt(FcX - FcRx + 9, FcY - FcRy * 6 Div 10);
  Pt(FcX - FcRx + 6, FcY + Low);
  OPoly(CR(Rmp, S));
End;

{ etoiles et lune (ciel de nuit) }
Procedure Stars(X1, Y1, X2, Y2, N, Sd : LongInt);
Var K, X, Y : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    X := X1 + Hash(K, Sd, 1) Mod MaxI(1, X2 - X1);
    Y := Y1 + Hash(K, Sd, 2) Mod MaxI(1, Y2 - Y1);
    Pix(X, Y, CR(R_WHITE, 7));
    If K Mod 5 = 0 Then
    Begin
      Pix(X - 1, Y, CR(R_WHITE, 5)); Pix(X + 1, Y, CR(R_WHITE, 5));
      Pix(X, Y - 1, CR(R_WHITE, 5)); Pix(X, Y + 1, CR(R_WHITE, 5));
    End;
  End;
End;

{ coupole a bulbe (Russie, Arabie) }
Procedure Onion(X, Y, W, H, R, S : LongInt);
Begin
  OL := 2;
  PtClr;
  Pt(X - W Div 2, Y); Pt(X - W * 6 Div 10, Y - H Div 3); Pt(X - W Div 3, Y - H * 3 Div 4);
  Pt(X, Y - H); Pt(X + W Div 3, Y - H * 3 Div 4); Pt(X + W * 6 Div 10, Y - H Div 3); Pt(X + W Div 2, Y);
  OPoly(CR(R, S));
  OLine(X, Y - H, X, Y - H - 6, 1, CR(R_GOLD, 6));
  Rect(X - 3, Y - H - 4, X + 3, Y - H - 4, CR(R_GOLD, 6));
End;

{ lion ou aurochs stylise de briques emaillees (Babylone) }
Procedure GlazeBeast(X, Y, Dir, Lion : LongInt);
Var D : LongInt;
Begin
  OL := 1;
  D := Dir;
  OCel(X, Y, 18, 8, R_GOLD, 6);
  OCel(X + D * 18, Y - 6, 7, 6, R_GOLD, 6);
  OLine(X - D * 14, Y + 6, X - D * 14, Y + 16, 3, CR(R_GOLD, 5));
  OLine(X - D * 5, Y + 6, X - D * 6, Y + 16, 3, CR(R_GOLD, 5));
  OLine(X + D * 6, Y + 6, X + D * 7, Y + 16, 3, CR(R_GOLD, 5));
  OLine(X + D * 14, Y + 6, X + D * 15, Y + 16, 3, CR(R_GOLD, 5));
  OLine(X - D * 18, Y - 2, X - D * 26, Y - 10, 2, CR(R_GOLD, 5));
  If Lion <> 0 Then OCel(X + D * 15, Y - 6, 7, 8, R_ORANGE, 4)
  Else
  Begin
    OLine(X + D * 20, Y - 11, X + D * 26, Y - 18, 2, CR(R_WHITE, 6));
  End;
  Pix(X + D * 21, Y - 7, C_BLACK);
  OL := 2;
End;

{ rosette blanche (frise) }
Procedure Rosette(X, Y : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 7 Do Disc(X + 4 * ICos(K * 128) Div 16384, Y + 4 * ISin(K * 128) Div 16384, 1, CR(R_WHITE, 7));
  Disc(X, Y, 2, CR(R_GOLD, 6));
End;

{ rose des Tudor }
Procedure TudorRose(X, Y : LongInt);
Var K : LongInt;
Begin
  OL := 1;
  For K := 0 To 4 Do OCel(X + 6 * ICos(K * 205) Div 16384, Y + 6 * ISin(K * 205) Div 16384, 4, 4, R_RED, 4);
  For K := 0 To 4 Do OCel(X + 3 * ICos(K * 205 + 100) Div 16384, Y + 3 * ISin(K * 205 + 100) Div 16384, 3, 3, R_WHITE, 6);
  Disc(X, Y, 2, CR(R_GOLD, 7));
  OL := 2;
End;

{ ---- les quinze dirigeants : decor (Bg) ---- }

Procedure BgRome;
Var K : LongInt;
Begin
  VGrad(0, 0, PORW - 1, PORH - 1, R_RED, 3, 1);
  OL := 1;
  For K := 0 To 1 Do
  Begin
    Frame2(44 + K * 92, 60, 88 + K * 92, 190, CR(R_GOLD, 5));
    Frame2(47 + K * 92, 63, 85 + K * 92, 187, C_BLACK);
  End;
  Rect(0, 200, PORW - 1, PORH - 1, CR(R_BLACK, 2));
  Rect(0, 198, PORW - 1, 200, CR(R_GOLD, 5));
  Column(16, 20, 255, 22, R_WHITE, 6);
  Column(208, 20, 255, 22, R_WHITE, 5);
  { enseigne a l'aigle (aquila) }
  OL := 2;
  OLine(46, 70, 46, 255, 4, CR(R_WOOD, 4));
  OCel(46, 118, 14, 14, R_GOLD, 5);
  OCel(46, 118, 9, 9, R_GOLD, 6);
  For K := 0 To 7 Do Leaf(46 + 12 * ICos(K * 128) Div 16384, 118 + 12 * ISin(K * 128) Div 16384, 7, 2, K * 128 + 256, CR(R_GOLD, 7));
  OTri(46, 58, 18, 40, 38, 66, CR(R_GOLD, 6));
  OTri(46, 58, 74, 40, 54, 66, CR(R_GOLD, 5));
  OCel(46, 60, 7, 9, R_GOLD, 6);
  OCel(46, 50, 5, 5, R_GOLD, 7);
  OTri(49, 50, 55, 52, 49, 53, CR(R_ORANGE, 5));
  ORect(30, 80, 62, 92, CR(R_RED, 4));
  Text8(33, 82, 'SPQR', CR(R_GOLD, 7));
  Swag(0, PORW - 1, 6, 26, R_PURPLE, 4);
End;

Procedure BgEgypt;
Var K, X, Y : LongInt;
Begin
  VGrad(0, 0, PORW - 1, 120, R_BLUE, 7, 5);
  Rect(0, 120, PORW - 1, PORH - 1, CR(R_SAND, 5));
  { soleil }
  OL := 2;
  For K := 0 To 11 Do ThickLine(48, 40, 48 + 34 * ICos(K * 85) Div 16384, 40 + 34 * ISin(K * 85) Div 16384, 3, CR(R_GOLD, 6));
  OCel(48, 40, 20, 20, R_GOLD, 7);
  { pyramide au loin }
  OTri(130, 120, 214, 120, 172, 66, CR(R_SAND, 6));
  OTri(172, 66, 214, 120, 186, 120, CR(R_SAND, 4));
  { murs a hieroglyphes }
  OL := 2;
  ORect(0, 110, 34, PORH - 1, CR(R_SAND, 5));
  ORect(190, 110, PORW - 1, PORH - 1, CR(R_SAND, 4));
  For Y := 0 To 8 Do
    For X := 0 To 1 Do
    Begin
      K := Hash(X, Y, 77) Mod 5;
      Case K Of
        0 : Disc(10 + X * 12 + 186 * (Y Mod 2), 120 + Y * 15, 3, CR(R_OCEAN, 3));
        1 : Rect(6 + X * 12 + 186 * (Y Mod 2), 117 + Y * 15, 14 + X * 12 + 186 * (Y Mod 2), 120 + Y * 15, CR(R_RED, 3));
        2 : Begin Line(10 + X * 12 + 186 * (Y Mod 2), 114 + Y * 15, 10 + X * 12 + 186 * (Y Mod 2), 124 + Y * 15, C_BLACK); Disc(10 + X * 12 + 186 * (Y Mod 2), 114 + Y * 15, 2, C_BLACK); End;
        3 : Tri2(6 + X * 12 + 186 * (Y Mod 2), 124 + Y * 15, 14 + X * 12 + 186 * (Y Mod 2), 124 + Y * 15, 10 + X * 12 + 186 * (Y Mod 2), 116 + Y * 15, CR(R_CYAN, 3));
      Else
        Begin Oval(10 + X * 12 + 186 * (Y Mod 2), 120 + Y * 15, 4, 2, CR(R_GREEN, 3)); Pix(13 + X * 12 + 186 * (Y Mod 2), 119 + Y * 15, C_BLACK); End;
      End;
    End;
  { colonnes papyriformes }
  Column(24, 60, 255, 18, R_SAND, 6);
  Column(200, 60, 255, 18, R_SAND, 5);
  Rect(15, 140, 33, 148, CR(R_GREEN, 3)); Rect(191, 140, 209, 148, CR(R_GREEN, 3));
  Rect(15, 150, 33, 154, CR(R_RED, 3)); Rect(191, 150, 209, 154, CR(R_RED, 3));
  OTri(4, 60, 44, 60, 24, 40, CR(R_GREEN, 4));
  OTri(180, 60, 220, 60, 200, 40, CR(R_GREEN, 4));
End;

Procedure BgGreece;
Var K : LongInt;
Begin
  VGrad(0, 0, PORW - 1, 150, R_BLUE, 7, 5);
  VGrad(0, 150, PORW - 1, 190, R_OCEAN, 4, 3);
  Rect(0, 190, PORW - 1, PORH - 1, CR(R_SAND, 6));
  OL := 2;
  { temple sur le promontoire }
  OQuad(0, 150, 70, 150, 90, 176, 0, 176, CR(R_ROCK, 5));
  For K := 0 To 4 Do Column(8 + K * 13, 92, 150, 7, R_WHITE, 6);
  OTri(-4, 92, 72, 92, 34, 70, CR(R_WHITE, 6));
  OTri(8, 89, 60, 89, 34, 76, CR(R_BLUE, 4));
  { rameau d'olivier }
  OLine(150, 0, 224, 40, 3, CR(R_WOOD, 3));
  For K := 0 To 7 Do
  Begin
    Leaf(160 + K * 8, 4 + K * 4, 9, 3, 900 - K * 30, CR(R_FOLI, 5 - (K Mod 2)));
    Leaf(158 + K * 8, 14 + K * 4, 9, 3, 200 + K * 20, CR(R_FOLI, 4));
    If K Mod 3 = 1 Then OCel(164 + K * 8, 18 + K * 4, 3, 4, R_PURPLE, 3);
  End;
  { nuages }
  OL := 0;
  Oval(150, 70, 30, 9, CR(R_WHITE, 7)); Oval(172, 64, 20, 9, CR(R_WHITE, 7)); Oval(185, 72, 20, 7, CR(R_WHITE, 6));
  OL := 2;
End;

Procedure BgFrance;
Var K, X, Y : LongInt;
Begin
  VGrad(0, 0, PORW - 1, PORH - 1, R_BLUE, 3, 2);
  { abeilles imperiales }
  For Y := 0 To 7 Do
    For X := 0 To 7 Do
      If ((X + Y) And 1) = 0 Then
      Begin
        Oval(8 + X * 28, 12 + Y * 32, 3, 2, CR(R_GOLD, 6));
        Pix(6 + X * 28, 10 + Y * 32, CR(R_GOLD, 7)); Pix(10 + X * 28, 10 + Y * 32, CR(R_GOLD, 7));
      End;
  OL := 2;
  { boiseries dorees }
  Frame2(20, 20, 203, 236, CR(R_GOLD, 6)); Frame2(22, 22, 201, 234, CR(R_GOLD, 4));
  { medaillon : N dans une couronne de laurier }
  OCel(112, 48, 40, 34, R_GOLD, 5);
  OCel(112, 48, 32, 27, R_BLUE, 3);
  For K := 0 To 13 Do
    Leaf(112 + 36 * ICos(K * 73 + 300) Div 16384, 48 + 31 * ISin(K * 73 + 300) Div 16384, 7, 3, K * 73 + 556, CR(R_GOLD, 7));
  ThickLine(98, 66, 98, 30, 5, CR(R_GOLD, 7)); ThickLine(126, 66, 126, 30, 5, CR(R_GOLD, 7));
  ThickLine(98, 30, 126, 66, 5, CR(R_GOLD, 7));
  { rideau rouge }
  Drape(0, 0, 30, PORH - 1, R_RED, 4, 4);
  Drape(194, 0, PORW - 1, PORH - 1, R_RED, 3, 4);
  OCel(30, 150, 6, 10, R_GOLD, 6); OCel(194, 150, 6, 10, R_GOLD, 6);
End;

Procedure BgGermany;
Var K : LongInt;
Begin
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_WOOD, 2));
  For K := 0 To 7 Do
  Begin
    Rect(K * 28, 0, K * 28 + 2, PORH - 1, CR(R_WOOD, 1));
    Frame2(K * 28 + 6, 20, K * 28 + 22, 110, CR(R_WOOD, 3));
    Frame2(K * 28 + 6, 130, K * 28 + 22, 240, CR(R_WOOD, 3));
  End;
  { fenetre grise }
  SkyWindow(140, 16, 214, 120, R_GRAY);
  OL := 0;
  Oval(170, 60, 22, 7, CR(R_GRAY, 7)); Oval(190, 80, 18, 6, CR(R_GRAY, 7));
  WindowBars(140, 16, 214, 120);
  { ecu a l'aigle }
  OL := 2;
  PtClr; Pt(14, 24); Pt(76, 24); Pt(76, 80); Pt(45, 104); Pt(14, 80); OPoly(CR(R_GOLD, 6));
  OCel(45, 58, 9, 12, R_BLACK, 2);
  OCel(45, 42, 6, 6, R_BLACK, 2);
  OTri(45, 50, 18, 34, 22, 64, CR(R_BLACK, 2));
  OTri(45, 50, 72, 34, 68, 64, CR(R_BLACK, 2));
  OTri(38, 66, 52, 66, 45, 84, CR(R_BLACK, 2));
  OTri(50, 41, 57, 43, 50, 45, CR(R_RED, 4));
  { bibliotheque }
  For K := 0 To 5 Do Rect(4 + K * 6, 150 + (K Mod 2) * 4, 8 + K * 6, 190, CR(R_RED + (K Mod 3), 3));
  Rect(0, 190, 44, 194, CR(R_WOOD, 4));
End;

Procedure BgEngland;
Var X, Y : LongInt;
Begin
  VGrad(0, 0, PORW - 1, PORH - 1, R_RED, 2, 1);
  For Y := 0 To 5 Do
    For X := 0 To 5 Do
      If ((X + Y) And 1) = 0 Then TudorRose(14 + X * 40, 18 + Y * 42);
  { dossier du trone dore }
  OL := 3;
  PtClr; Pt(36, 255); Pt(36, 60); Pt(70, 30); Pt(112, 14); Pt(154, 30); Pt(188, 60); Pt(188, 255);
  OPoly(CR(R_GOLD, 5));
  PtClr; Pt(52, 255); Pt(52, 70); Pt(80, 46); Pt(112, 34); Pt(144, 46); Pt(172, 70); Pt(172, 255);
  OPoly(CR(R_RED, 3));
  OCel(112, 24, 8, 8, R_GOLD, 6);
  OCel(40, 58, 7, 7, R_GOLD, 6); OCel(184, 58, 7, 7, R_GOLD, 6);
  OL := 2;
End;

Procedure BgRussia;
Var K : LongInt;
Begin
  VGrad(0, 0, PORW - 1, PORH - 1, R_CYAN, 4, 2);
  OL := 3;
  { fenetre sur la place enneigee }
  ORect(132, 10, 216, 150, CR(R_GOLD, 5));
  VGrad(136, 14, 212, 146, R_BLUE, 5, 7);
  Rect(136, 120, 212, 146, CR(R_WHITE, 7));
  OL := 2;
  ORect(146, 92, 202, 122, CR(R_RED, 3));
  Onion(156, 92, 18, 30, R_GREEN, 4);
  Onion(192, 92, 18, 30, R_BLUE, 4);
  Onion(174, 82, 24, 42, R_RED, 4);
  Stripes(150, 50, 200, 92, CR(R_RED, 4), CR(R_WHITE, 6), 6);
  For K := 0 To 4 Do Rect(150 + K * 11, 104, 154 + K * 11, 112, C_BLACK);
  Rect(172, 14, 176, 146, CR(R_GOLD, 5)); Rect(136, 78, 212, 81, CR(R_GOLD, 5));
  { cadres rococo }
  OL := 2;
  OCel(40, 60, 26, 34, R_GOLD, 5);
  OCel(40, 60, 20, 28, R_CYAN, 2);
  For K := 0 To 5 Do Leaf(40 + 24 * ICos(K * 170) Div 16384, 60 + 32 * ISin(K * 170) Div 16384, 6, 3, K * 170, CR(R_GOLD, 7));
  { applique a bougies }
  OLine(20, 170, 20, 200, 3, CR(R_GOLD, 5));
  OLine(10, 180, 30, 180, 3, CR(R_GOLD, 5));
  ORect(8, 168, 12, 180, CR(R_WHITE, 7)); ORect(28, 168, 32, 180, CR(R_WHITE, 7));
End;

Procedure BgChina;
Var K, X, Y : LongInt;
Begin
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_RED, 1));
  { ecran dore au dragon }
  OL := 3;
  ORect(30, 14, 194, 200, CR(R_GOLD, 5));
  VGrad(34, 18, 190, 196, R_GOLD, 6, 4);
  OL := 2;
  X := 40; Y := 120;
  For K := 0 To 15 Do
  Begin
    OCel(44 + K * 9, 110 + 30 * ISin(K * 110) Div 16384, 9, 9, R_RED, 4);
    Pix(42 + K * 9, 106 + 30 * ISin(K * 110) Div 16384, CR(R_GOLD, 7));
  End;
  OCel(186, 110 + 30 * ISin(16 * 110) Div 16384, 13, 11, R_RED, 5);
  OTri(190, 96, 204, 82, 196, 100, CR(R_GOLD, 7));
  Disc(190, 106 + 30 * ISin(16 * 110) Div 16384, 2, C_BLACK);
  For K := 0 To 6 Do OCel(60 + K * 20, 50 + (K Mod 2) * 10, 7, 4, R_WHITE, 6);
  { piliers laques }
  CelRect(4, 0, 26, PORH - 1, R_RED, 4);
  CelRect(198, 0, 220, PORH - 1, R_RED, 4);
  Rect(4, 40, 26, 46, CR(R_GOLD, 6)); Rect(198, 40, 220, 46, CR(R_GOLD, 6));
  Rect(4, 200, 26, 206, CR(R_GOLD, 6)); Rect(198, 200, 220, 206, CR(R_GOLD, 6));
  { lanternes }
  For K := 0 To 1 Do
  Begin
    X := 44 + K * 136;
    OLine(X, 0, X, 20, 1, CR(R_GOLD, 5));
    OCel(X, 34, 13, 15, R_RED, 5);
    Rect(X - 7, 19, X + 7, 21, CR(R_GOLD, 6)); Rect(X - 7, 47, X + 7, 49, CR(R_GOLD, 6));
    Line(X - 6, 22, X - 6, 46, CR(R_RED, 3)); Line(X + 6, 22, X + 6, 46, CR(R_RED, 3));
    OLine(X, 50, X, 62, 2, CR(R_GOLD, 6));
  End;
End;

Procedure BgJapan;
Var K, X, Y : LongInt;
Begin
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_WHITE, 6));
  { paravent dore : pin et montagne }
  OL := 2;
  ORect(48, 0, 176, 200, CR(R_GOLD, 6));
  OTri(60, 150, 170, 150, 122, 60, CR(R_BLUE, 4));
  OTri(108, 76, 136, 76, 122, 60, CR(R_WHITE, 7));
  OLine(70, 200, 90, 120, 5, CR(R_WOOD, 2));
  OLine(84, 140, 120, 130, 3, CR(R_WOOD, 2));
  OCel(126, 128, 20, 8, R_FOLI, 3); OCel(92, 116, 18, 7, R_FOLI, 4);
  { cloisons de papier }
  For K := 0 To 1 Do
  Begin
    X := K * 176;
    Rect(X, 0, X + 47, PORH - 1, CR(R_WHITE, 7));
    Frame2(X, 0, X + 47, PORH - 1, CR(R_WOOD, 2));
    Rect(X + 23, 0, X + 24, PORH - 1, CR(R_WOOD, 2));
    For Y := 0 To 7 Do Rect(X, Y * 32, X + 47, Y * 32 + 1, CR(R_WOOD, 2));
  End;
  { branche de cerisier }
  OLine(0, 30, 60, 50, 3, CR(R_WOOD, 2));
  OLine(30, 40, 50, 20, 2, CR(R_WOOD, 2));
  OL := 1;
  For K := 0 To 9 Do OCel(6 + K * 6 + (K Mod 3) * 2, 30 + (K * 7) Mod 22, 3, 3, R_PINK, 6);
  OL := 2;
  { banniere au mon a cinq lobes }
  ORect(182, 70, 220, 200, CR(R_WHITE, 6));
  OCel(201, 110, 14, 14, R_BLACK, 2);
  For K := 0 To 4 Do OCel(201 + 6 * ICos(K * 205 - 256) Div 16384, 110 + 6 * ISin(K * 205 - 256) Div 16384, 4, 4, R_WHITE, 6);
End;

Procedure BgIndia;
Var K : LongInt;
Begin
  VGrad(0, 0, PORW - 1, PORH - 1, R_SAND, 6, 4);
  OL := 3;
  { arc polylobe ouvert sur le ciel }
  PtClr;
  Pt(40, 200); Pt(40, 90); Pt(54, 66); Pt(70, 52); Pt(90, 42); Pt(112, 30); Pt(134, 42); Pt(154, 52); Pt(170, 66);
  Pt(184, 90); Pt(184, 200);
  OPoly(CR(R_BLUE, 6));
  OL := 2;
  VGrad(44, 40, 180, 200, R_ORANGE, 6, 4);
  For K := 0 To 4 Do OCel(54 + K * 29, 60 - ((K * (4 - K)) * 6), 8, 6, R_SAND, 6);
  { soleil couchant }
  OCel(150, 150, 16, 16, R_GOLD, 7);
  Rect(40, 170, 184, 200, CR(R_GREEN, 3));
  { guirlande de soucis }
  For K := 0 To 12 Do OCel(20 + K * 15, 10 + (K * (12 - K)) Div 2, 5, 5, R_ORANGE, 5 + (K Mod 2));
  { rouet (charkha) }
  OL := 2;
  Ring(36, 216, 26, C_BLACK); Ring(36, 216, 25, CR(R_WOOD, 4)); Ring(36, 216, 24, C_BLACK);
  For K := 0 To 7 Do Line(36, 216, 36 + 24 * ICos(K * 128) Div 16384, 216 + 24 * ISin(K * 128) Div 16384, CR(R_WOOD, 3));
  OCel(36, 216, 4, 4, R_WOOD, 5);
  ORect(4, 240, 90, 248, CR(R_WOOD, 4));
  Line(36, 192, 100, 230, CR(R_WHITE, 7));
End;

Procedure BgMongol;
Var K, X : LongInt;
Begin
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_RED, 2));
  { treillis de la yourte }
  For K := -10 To 20 Do
  Begin
    Line(K * 16, 120, K * 16 + 136, 256, CR(R_WOOD, 4));
    Line(K * 16, 256, K * 16 + 136, 120, CR(R_WOOD, 4));
  End;
  { perches du toit }
  For K := 0 To 10 Do ThickLine(112, -40, K * 24 - 10, 120, 3, CR(R_ORANGE, 4));
  Rect(0, 116, PORW - 1, 122, CR(R_ORANGE, 3));
  { tapis }
  Rect(0, 230, PORW - 1, PORH - 1, CR(R_BLUE, 3));
  For K := 0 To 13 Do Tri2(K * 16, 255, K * 16 + 16, 255, K * 16 + 8, 238, CR(R_GOLD, 5));
  { etendard a queues de cheval (tug) }
  OL := 2;
  OLine(198, 20, 198, 255, 3, CR(R_WOOD, 3));
  OTri(192, 22, 204, 22, 198, 8, CR(R_GOLD, 6));
  For K := 0 To 8 Do
  Begin
    X := 190 + K * 2;
    OLine(X, 26, X - 6 + K, 80 + (K Mod 3) * 6, 2, CR(R_WHITE, 6 - (K Mod 2)));
  End;
End;

Procedure BgUSA;
Var K, Y : LongInt;
Begin
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_SAND, 5));
  Rect(0, 190, PORW - 1, PORH - 1, CR(R_WOOD, 3));
  Rect(0, 188, PORW - 1, 190, CR(R_WOOD, 5));
  OL := 3;
  { drapeau a treize bandes et treize etoiles en cercle }
  ORect(132, 20, 214, 92, CR(R_WHITE, 7));
  For K := 0 To 6 Do Rect(132, 20 + K * 11, 214, 25 + K * 11, CR(R_RED, 4));
  Rect(132, 20, 168, 56, CR(R_BLUE, 3));
  For K := 0 To 12 Do Pix(150 + 12 * ICos(K * 79) Div 16384, 38 + 12 * ISin(K * 79) Div 16384, C_WHITE);
  For K := 0 To 12 Do Pix(151 + 12 * ICos(K * 79) Div 16384, 38 + 12 * ISin(K * 79) Div 16384, C_WHITE);
  OLine(130, 20, 130, 190, 3, CR(R_GOLD, 5));
  OCel(130, 16, 4, 4, R_GOLD, 6);
  { cadre et pupitre }
  OL := 3;
  ORect(10, 30, 70, 110, CR(R_GOLD, 5));
  VGrad(16, 36, 64, 104, R_FOLI, 4, 2);
  OL := 2;
  OCel(40, 70, 10, 13, R_SKIN, 5);
  Rect(30, 84, 50, 104, CR(R_BLACK, 2));
  { plume et encrier }
  ORect(176, 176, 196, 192, CR(R_BLACK, 2));
  OLine(186, 176, 210, 130, 2, CR(R_WHITE, 7));
  For Y := 0 To 6 Do Line(190 + Y * 3, 168 - Y * 6, 196 + Y * 3, 166 - Y * 6, CR(R_WHITE, 6));
End;

Procedure BgArabia;
Var K, X, Y : LongInt;
Begin
  { mosaique }
  For Y := 0 To 31 Do
    For X := 0 To 27 Do
    Begin
      K := ((X + Y) Mod 4);
      If K = 0 Then Rect(X * 8, Y * 8, X * 8 + 7, Y * 8 + 7, CR(R_COAST, 4))
      Else If K = 2 Then Rect(X * 8, Y * 8, X * 8 + 7, Y * 8 + 7, CR(R_OCEAN, 3))
      Else Rect(X * 8, Y * 8, X * 8 + 7, Y * 8 + 7, CR(R_WHITE, 6));
      Pix(X * 8 + 3, Y * 8 + 3, CR(R_GOLD, 6));
    End;
  { arc outrepasse sur la nuit }
  OL := 4;
  PtClr;
  Pt(36, 256); Pt(36, 96); Pt(30, 70); Pt(44, 40); Pt(76, 18); Pt(112, 12); Pt(148, 18); Pt(180, 40); Pt(194, 70);
  Pt(188, 96); Pt(188, 256);
  OPoly(CR(R_OCEAN, 1));
  OL := 2;
  VGrad(40, 16, 184, 256, R_OCEAN, 1, 3);
  Stars(42, 20, 182, 150, 40, 9);
  { croissant de lune }
  OCel(150, 50, 14, 14, R_GOLD, 7);
  Oval(156, 46, 12, 12, CR(R_OCEAN, 1));
  { minaret }
  ORect(54, 90, 66, 200, CR(R_SAND, 4));
  ORect(50, 110, 70, 114, CR(R_SAND, 5));
  Onion(60, 90, 14, 18, R_SAND, 5);
  Rect(40, 200, 184, 256, CR(R_SAND, 3));
  { lampe de cuivre }
  OLine(176, 0, 176, 26, 1, CR(R_GOLD, 4));
  OCel(176, 36, 12, 10, R_GOLD, 5);
  OTri(168, 42, 184, 42, 176, 54, CR(R_GOLD, 4));
End;

Procedure BgBabylon;
Var X, Y, K : LongInt;
Begin
  { briques emaillees bleues }
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_OCEAN, 4));
  For Y := 0 To 31 Do
  Begin
    Rect(0, Y * 8, PORW - 1, Y * 8, CR(R_OCEAN, 2));
    For X := 0 To 14 Do Rect(X * 16 + (Y And 1) * 8, Y * 8, X * 16 + (Y And 1) * 8, Y * 8 + 7, CR(R_OCEAN, 2));
  End;
  For K := 0 To 6 Do Pix(Hash(K, 3, 4) Mod PORW, Hash(K, 3, 5) Mod PORH, CR(R_COAST, 6));
  { frises de rosettes }
  Rect(0, 4, PORW - 1, 18, CR(R_OCEAN, 2));
  Rect(0, 236, PORW - 1, 250, CR(R_OCEAN, 2));
  For K := 0 To 13 Do Begin Rosette(8 + K * 16, 11); Rosette(8 + K * 16, 243); End;
  { lions et aurochs }
  GlazeBeast(34, 60, 1, 1);
  GlazeBeast(190, 60, -1, 0);
  GlazeBeast(30, 140, 1, 0);
  GlazeBeast(194, 140, -1, 1);
End;

Procedure BgSpain;
Var X, Y, K : LongInt;
Begin
  { pierre du chateau }
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_ROCK, 4));
  For Y := 0 To 15 Do
  Begin
    Rect(0, Y * 16, PORW - 1, Y * 16, CR(R_ROCK, 2));
    For X := 0 To 7 Do Rect(X * 32 + (Y And 1) * 16, Y * 16, X * 32 + (Y And 1) * 16, Y * 16 + 15, CR(R_ROCK, 2));
  End;
  { vitrail }
  OL := 3;
  PtClr; Pt(80, 120); Pt(80, 50); Pt(96, 26); Pt(112, 18); Pt(128, 26); Pt(144, 50); Pt(144, 120);
  OPoly(CR(R_BLUE, 4));
  For K := 0 To 11 Do
    Rect(84 + (K Mod 4) * 15, 52 + (K Div 4) * 22, 96 + (K Mod 4) * 15, 70 + (K Div 4) * 22, CR(R_RED + (K Mod 4), 5));
  OL := 2;
  { bannieres : Castille (chateau d'or sur gueules) et Leon (lion pourpre) }
  ORect(10, 0, 56, 150, CR(R_RED, 4));
  OTri(10, 150, 56, 150, 33, 170, CR(R_RED, 4));
  ORect(22, 50, 44, 80, CR(R_GOLD, 6));
  ORect(18, 42, 26, 56, CR(R_GOLD, 6)); ORect(30, 40, 36, 56, CR(R_GOLD, 6)); ORect(40, 42, 48, 56, CR(R_GOLD, 6));
  Rect(31, 66, 35, 80, C_BLACK);
  ORect(168, 0, 214, 150, CR(R_WHITE, 6));
  OTri(168, 150, 214, 150, 191, 170, CR(R_WHITE, 6));
  OCel(191, 64, 12, 9, R_PURPLE, 4);
  OCel(200, 52, 6, 7, R_PURPLE, 4);
  OLine(184, 70, 182, 84, 3, CR(R_PURPLE, 4)); OLine(198, 70, 200, 84, 3, CR(R_PURPLE, 4));
  OLine(180, 60, 172, 48, 2, CR(R_PURPLE, 4));
End;

{ ---- parametres du visage de chaque dirigeant ---- }

Procedure FaceDefault;
Begin
  FcX := 112; FcY := 114; FcRx := 52; FcRy := 58; FcJaw := 0;
  FcEyeDx := 21; FcEyeY := -6; FcEyeRx := 12; FcEyeRy := 14; FcIris := R_WOOD;
  FcBrowR := R_BLACK; FcBrowS := 3; FcBrowW := 5; FcBrowY := 0;
  FcMouthY := 32; FcMouthW := 30; FcSkinR := R_SKIN; FcSkinS := 5;
  FcMust := MU_NONE; FcMustR := R_BLACK; FcMustS := 3; FcFem := 0; FcGlass := 0; FcKohl := 0; FcLip := 0;
  FcCheekY := 16; FcNoseY := 12; FcPhase := 0; FcBeard := 0;
End;

{ Who : 0..14 dirigeants (ordre des civilisations), 100 + n : emissaire
  de la cite-Etat n }
{ ---- portraits des personnages illustres (Who = 200 + 8 x type + n) :
  meme dessin anime que les dirigeants ; la tenue suit le metier et
  l'epoque (n : 0 antiquite ... 7 epoque contemporaine) ---- }

Function GpFemale(Ix : LongInt) : Boolean;
Begin
  GpFemale := (Ix = 1) Or (Ix = 6) Or (Ix = 31) Or (Ix = 34) Or (Ix = 40) Or (Ix = 52);
End;

Procedure GpFaceParams(Who : LongInt);
Var H, Ix, L : LongInt;
Begin
  Ix := (Who - 200) Mod 72; L := Ix Mod 8;
  H := Hash(Who, 29, 13);
  FcRx := 47 + H Mod 8; FcRy := 53 + (H Div 8) Mod 7; FcJaw := (H Div 56) Mod 6; FcY := 120;
  Case (H Div 400) Mod 5 Of
    0, 1 : Begin FcSkinR := R_SKIN; FcSkinS := 6; End;
    2 : Begin FcSkinR := R_SKIN; FcSkinS := 4; End;
    3 : Begin FcSkinR := R_DIRT; FcSkinS := 5; End;
  Else Begin FcSkinR := R_WOOD; FcSkinS := 5; End;
  End;
  FcIris := R_WOOD;
  If (H Div 9) Mod 3 = 0 Then FcIris := R_BLUE;
  If L >= 5 Then FcBrowR := R_GRAY Else FcBrowR := R_BLACK;
  If (H Div 5) Mod 4 = 1 Then FcBrowR := R_WOOD;
  FcBrowS := 2 + (H Div 11) Mod 3; FcBrowW := 4 + (H Div 13) Mod 3;
  FcMustR := FcBrowR; FcMustS := FcBrowS;
  Case (H Div 17) Mod 5 Of
    0 : FcMust := MU_FULL;
    1 : FcMust := MU_THIN;
    2 : FcMust := MU_WALRUS;
  Else FcMust := MU_NONE;
  End;
  If (L <= 2) And ((H Div 23) Mod 2 = 0) Then FcBeard := 1;
  If (Ix Div 8 = GP_SCI) And (L >= 3) Then FcGlass := Ord((H Div 3) Mod 2 = 0);
  If GpFemale(Ix) Then
  Begin
    FcFem := 1; FcLip := 1; FcMust := MU_NONE; FcBeard := 0; FcBrowW := 3; FcMouthW := 20; FcRx := 46;
  End;
End;

Procedure FaceParams(Who : LongInt);
Var H, Ty : LongInt;
Begin
  FaceDefault;
  FcPhase := Who * 37;
  Case Who Of
    0 : { Auguste }
      Begin
        FcRx := 50; FcRy := 58; FcJaw := 5; FcSkinS := 5; FcBrowR := R_WOOD; FcBrowS := 2; FcIris := R_WOOD;
        FcMouthW := 26;
      End;
    1 : { Ramses II }
      Begin
        FcRx := 50; FcRy := 60; FcJaw := 3; FcSkinR := R_DIRT; FcSkinS := 5; FcKohl := 1; FcIris := R_BLACK;
        FcBrowR := R_BLACK; FcBrowS := 1; FcBrowW := 4; FcMouthY := 34; FcMouthW := 28; FcNoseY := 14;
      End;
    2 : { Alexandre }
      Begin
        FcRx := 50; FcRy := 56; FcJaw := 5; FcSkinS := 6; FcIris := R_BLUE; FcBrowR := R_GOLD; FcBrowS := 3;
        FcMouthW := 28;
      End;
    3 : { Napoleon }
      Begin
        FcRx := 54; FcRy := 56; FcJaw := 2; FcSkinS := 6; FcIris := R_STEEL; FcBrowR := R_BLACK; FcBrowS := 3;
        FcBrowW := 6; FcMouthW := 26; FcY := 118;
      End;
    4 : { Bismarck }
      Begin
        FcRx := 58; FcRy := 58; FcJaw := 4; FcSkinS := 5; FcIris := R_BLUE; FcEyeRx := 10; FcEyeRy := 11;
        FcBrowR := R_GRAY; FcBrowS := 6; FcBrowW := 8; FcBrowY := 3; FcMust := MU_WALRUS; FcMustR := R_GRAY;
        FcMustS := 6; FcMouthY := 36; FcMouthW := 32; FcNoseY := 14; FcY := 118;
      End;
    5 : { Elisabeth Ire }
      Begin
        FcRx := 46; FcRy := 56; FcJaw := 5; FcSkinS := 6; FcFem := 1; FcLip := 1; FcIris := R_WOOD;
        FcBrowR := R_ORANGE; FcBrowS := 3; FcBrowW := 3; FcBrowY := -3; FcMouthW := 20; FcEyeDx := 19;
        FcEyeRx := 11; FcY := 112;
      End;
    6 : { Catherine II }
      Begin
        FcRx := 52; FcRy := 54; FcJaw := 2; FcSkinS := 6; FcFem := 1; FcLip := 1; FcIris := R_BLUE;
        FcBrowR := R_WOOD; FcBrowS := 3; FcBrowW := 4; FcMouthW := 22; FcY := 120;
      End;
    7 : { Wu Zetian }
      Begin
        FcRx := 48; FcRy := 56; FcJaw := 5; FcSkinS := 6; FcFem := 1; FcLip := 1; FcIris := R_WOOD;
        FcEyeRy := 11; FcEyeRx := 12; FcBrowR := R_BLACK; FcBrowS := 2; FcBrowW := 3; FcMouthW := 20; FcY := 122;
      End;
    8 : { Oda Nobunaga }
      Begin
        FcRx := 48; FcRy := 60; FcJaw := 3; FcSkinS := 6; FcIris := R_BLACK; FcEyeRy := 12;
        FcBrowR := R_BLACK; FcBrowS := 1; FcBrowW := 6; FcMust := MU_THIN; FcMustR := R_BLACK; FcMustS := 2;
        FcMouthW := 26; FcMouthY := 34; FcY := 122;
      End;
    9 : { Gandhi }
      Begin
        FcRx := 50; FcRy := 60; FcJaw := 5; FcSkinR := R_WOOD; FcSkinS := 5; FcIris := R_BLACK; FcGlass := 1;
        FcEyeRx := 10; FcEyeRy := 11; FcBrowR := R_GRAY; FcBrowS := 5; FcBrowW := 3; FcMust := MU_GRAY;
        FcMustR := R_GRAY; FcMustS := 6; FcMouthY := 36; FcMouthW := 26; FcNoseY := 14;
      End;
    10 : { Gengis Khan }
      Begin
        FcRx := 56; FcRy := 56; FcJaw := 4; FcSkinR := R_SKIN; FcSkinS := 4; FcIris := R_WOOD; FcEyeRy := 9;
        FcEyeRx := 12; FcBrowR := R_BLACK; FcBrowS := 1; FcBrowW := 7; FcMust := MU_DROOP; FcMustR := R_BLACK;
        FcMustS := 2; FcMouthY := 34; FcMouthW := 26; FcY := 124;
      End;
    11 : { Washington }
      Begin
        FcRx := 48; FcRy := 60; FcJaw := 3; FcSkinS := 6; FcIris := R_STEEL; FcBrowR := R_GRAY; FcBrowS := 4;
        FcBrowW := 5; FcMouthY := 36; FcMouthW := 26; FcNoseY := 14;
      End;
    12 : { Haroun al-Rachid }
      Begin
        FcRx := 50; FcRy := 56; FcJaw := 0; FcSkinR := R_DIRT; FcSkinS := 6; FcIris := R_WOOD;
        FcBrowR := R_BLACK; FcBrowS := 1; FcBrowW := 6; FcMust := MU_FULL; FcMustR := R_BLACK; FcMustS := 2;
        FcBeard := 1; FcMouthY := 32; FcMouthW := 24; FcY := 122;
      End;
    13 : { Nabuchodonosor II }
      Begin
        FcRx := 50; FcRy := 56; FcJaw := 1; FcSkinR := R_DIRT; FcSkinS := 6; FcKohl := 1; FcIris := R_BLACK;
        FcBrowR := R_BLACK; FcBrowS := 1; FcBrowW := 6; FcMust := MU_CURL; FcMustR := R_BLACK; FcMustS := 2;
        FcBeard := 1; FcMouthY := 30; FcMouthW := 24; FcY := 120;
      End;
    14 : { Isabelle Ire }
      Begin
        FcRx := 50; FcRy := 54; FcJaw := 2; FcSkinS := 6; FcFem := 1; FcLip := 1; FcIris := R_BLUE;
        FcBrowR := R_ORANGE; FcBrowS := 4; FcBrowW := 3; FcMouthW := 20; FcY := 122;
      End;
  Else If Who >= 200 Then GpFaceParams(Who)
  Else
    Begin
      { emissaire : visage tire de son numero }
      H := Hash(Who, 41, 7);
      Ty := CSType[(Who - 100) Mod NCSN];
      FcRx := 48 + H Mod 7; FcRy := 52 + (H Div 7) Mod 6; FcJaw := (H Div 50) Mod 6;
      FcY := 124;
      Case (H Div 300) Mod 4 Of
        0 : Begin FcSkinR := R_SKIN; FcSkinS := 6; End;
        1 : Begin FcSkinR := R_SKIN; FcSkinS := 4; End;
        2 : Begin FcSkinR := R_DIRT; FcSkinS := 5; End;
      Else Begin FcSkinR := R_WOOD; FcSkinS := 5; End;
      End;
      FcIris := R_WOOD + ((H Div 7) Mod 2) * (R_BLUE - R_WOOD);
      FcBrowR := R_BLACK; FcBrowS := 2 + (H Div 11) Mod 3; FcBrowW := 4 + (H Div 13) Mod 3;
      FcMustR := FcBrowR; FcMustS := FcBrowS;
      Case Ty Of
        CS_MARIT : FcMust := MU_FULL;
        CS_MILIT : FcMust := MU_CURL;
        CS_CULT : FcMust := MU_THIN;
        CS_MERC : FcMust := MU_NONE;
      Else FcMust := MU_NONE;
      End;
      If (Ty = CS_RELIG) Or (Ty = CS_MERC) Then
        If (H Div 17) Mod 2 = 0 Then Begin FcFem := 1; FcLip := 1; FcMust := MU_NONE; FcBrowW := 3; End;
    End;
  End;
End;

{ menton (bas de la tete, ordonnee absolue) }
Function ChinY : LongInt;
Var Dy : LongInt;
Begin
  Dy := FcRy * 2;
  While (Dy > 0) And Not HeadIn(0, Dy, 0) Do Dec(Dy);
  ChinY := FcY + Dy;
End;

{ barbe : Top = haut de la barbe sous la bouche (relatif a FcY), elle
  remonte sur les joues ; Extra : longueur sous le menton ; Square : barbe
  carree (Babylone) }
Var BrTop, BrCh, BrEx, BrSq : LongInt;

Function InBeard(Dx, Dy, G : LongInt) : Boolean;
Var B : Boolean;
Begin
  InBeard := False;
  If Dy <= BrTop - AbsI(Dx) * 30 Div FcRx - G Then Exit;
  B := HeadIn(Dx, Dy, G + 2);
  If Not B Then
  Begin
    If BrSq <> 0 Then
      B := (AbsI(Dx) <= FcRx * 66 Div 100 + G) And (Dy >= 0) And (Dy <= BrCh + BrEx + G)
    Else
      B := EllIn(Dx, Dy - BrCh, FcRx * 62 Div 100 + G, BrEx + G);
  End;
  InBeard := B;
End;

Procedure Beard(Rmp, S, Top, Extra, Square : LongInt);
Var X, Y, Dx, Dy, V, Sh : LongInt;
Begin
  BrTop := Top; BrCh := ChinY - FcY; BrEx := Extra; BrSq := Square;
  For Y := FcY + Top - 40 To FcY + BrCh + Extra + 4 Do
  Begin
    Dy := Y - FcY;
    For X := FcX - FcRx - 8 To FcX + FcRx + 8 Do
    Begin
      Dx := X - FcX;
      If InBeard(Dx, Dy, 0) Then
      Begin
        If EllIn(Dx, Dy - FcMouthY - 3, FcMouthW Div 2 + 7, 12) Then
          Pix(X, Y, CR(FcSkinR, FcSkinS - 1))
        Else
        Begin
          V := Dx * 256 Div FcRx + (Dy - BrCh) * 160 Div MaxI(1, BrEx + 20);
          Sh := S;
          If V > 110 Then Dec(Sh);
          If V < -200 Then Inc(Sh);
          If Hash(X Div 2, Y, 3) Mod 6 = 0 Then Dec(Sh);
          Pix(X, Y, CR(Rmp, Sh));
        End;
      End
      Else If InBeard(Dx, Dy, 2) Then Pix(X, Y, C_BLACK);
    End;
  End;
End;

{ demi-dome (casque, calotte) ombre, coupe a l'ordonnee Cut }
Procedure Dome(Cx, Cy, Rx, Ry, Cut, R, S : LongInt);
Begin
  SetClip(0, 0, PORW - 1, Cut);
  OCel(Cx, Cy, Rx, Ry, R, S);
  NoClip;
  Rect(Cx - Rx - 2, Cut - 1, Cx + Rx + 2, Cut, C_BLACK);
End;

{ col en anneaux concentriques (Egypte) autour du cou }
Procedure Usekh(Cy, W, H : LongInt);
Var K, Cl : LongInt;
Begin
  SetClip(0, Cy, PORW - 1, PORH - 1);
  Oval(FcX, Cy, W + 3, H + 3, C_BLACK);
  For K := 0 To 5 Do
  Begin
    Case K Mod 3 Of
      0 : Cl := CR(R_GOLD, 6);
      1 : Cl := CR(R_COAST, 5);
    Else Cl := CR(R_RED, 4);
    End;
    Oval(FcX, Cy, W - K * 8, H - K * 6, Cl);
  End;
  For K := 0 To 30 Do
    Disc(FcX + (W - 2) * ICos(K * 17) Div 16384, Cy + (H - 2) * ISin(K * 17) Div 16384, 2, CR(R_COAST, 6));
  { le cou reprend sa place }
  Oval(FcX, Cy, FcRx * 46 Div 100 + 2, 10, C_BLACK);
  Oval(FcX, Cy, FcRx * 46 Div 100, 8, CR(FcSkinR, FcSkinS - 1));
  NoClip;
End;

{ ---- les personnages ---- }

{ 0 : Auguste -- couronne de laurier, toge a bande pourpre }
Procedure ChRome;
Var K, A, Hl : LongInt;
Begin
  CartoonHead(2, 10);
  Shoulders(R_WHITE, 6, 70);
  { tunique rouge sous la toge }
  OTri(FcX - 24, FcY + FcRy + 24, FcX + 24, FcY + FcRy + 24, FcX, FcY + FcRy + 52, CR(R_RED, 4));
  { pan de toge en diagonale, bordure pourpre }
  OQuad(FcX - 76, FcY + FcRy + 52, FcX - 50, FcY + FcRy + 32, FcX + 62, 262, FcX + 20, 262, CR(R_WHITE, 7));
  OLine(FcX - 64, FcY + FcRy + 40, FcX + 44, 262, 9, CR(R_PURPLE, 4));
  For K := 0 To 3 Do Line(FcX - 40 + K * 22, FcY + FcRy + 60 + K * 8, FcX - 20 + K * 24, 255, CR(R_WHITE, 4));
  { fibule d'or }
  OL := 2;
  OCel(FcX - 56, FcY + FcRy + 44, 9, 9, R_GOLD, 6);
  Jewel(FcX - 56, FcY + FcRy + 44, 4, R_RED);
  { cheveux courts a meches en virgule }
  HairCap(R_WOOD, 3, -8);
  Hl := FcY - FcRy * 7 Div 10;
  For K := 0 To 6 Do
  Begin
    OTri(FcX - 38 + K * 12, Hl - 8, FcX - 26 + K * 12, Hl - 8, FcX - 36 + K * 12 + (K Mod 2) * 4, Hl + 8, CR(R_WOOD, 3 + (K Mod 2)));
  End;
  { laurier d'or }
  For K := 0 To 8 Do
  Begin
    A := 600 + K * 20;
    Leaf(FcX + (FcRx + 4) * ICos(A) Div 16384, FcY - 14 + (FcRy - 2) * ISin(A) Div 16384, 16, 5, A + 256 - 40, CR(R_GOLD, 6 - (K Mod 2)));
    A := 1000 - K * 20;
    Leaf(FcX + (FcRx + 4) * ICos(A) Div 16384, FcY - 14 + (FcRy - 2) * ISin(A) Div 16384, 16, 5, A + 256 + 40, CR(R_GOLD, 5 + (K Mod 2)));
  End;
  OCel(FcX, FcY - FcRy - 10, 5, 5, R_GOLD, 7);
End;

{ 1 : Ramses II -- nemes raye bleu et or, cobra, barbe postiche, col }
Procedure ChEgypt;
Var K, Hb, Cy : LongInt;
Begin
  { pans du nemes derriere les epaules }
  OL := 2;
  PtClr;
  Pt(FcX - FcRx - 8, FcY - FcRy * 5 Div 10); Pt(FcX + FcRx + 8, FcY - FcRy * 5 Div 10);
  Pt(FcX + FcRx + 22, FcY + FcRy + 52); Pt(FcX + FcRx - 2, FcY + FcRy + 56);
  Pt(FcX - FcRx + 2, FcY + FcRy + 56); Pt(FcX - FcRx - 22, FcY + FcRy + 52);
  OPoly(CR(R_GOLD, 6));
  Stripes(0, FcY - FcRy, PORW - 1, FcY + FcRy + 60, CR(R_GOLD, 6), CR(R_BLUE, 4), 10);
  { torse nu, epaules }
  Shoulders(R_DIRT, 5, 72);
  CartoonHead(3, 0);
  Cy := FcY + FcRy + 20;
  Usekh(Cy, 84, 54);
  { barbe postiche tressee }
  Hb := ChinY;
  OQuad(FcX - 9, Hb - 4, FcX + 9, Hb - 4, FcX + 7, Hb + 32, FcX - 7, Hb + 32, CR(R_BLUE, 4));
  For K := 0 To 5 Do Rect(FcX - 8, Hb + K * 6, FcX + 8, Hb + K * 6 + 2, CR(R_GOLD, 6));
  OCel(FcX, Hb + 33, 8, 4, R_GOLD, 6);
  { calotte du nemes, bandeau d'or }
  PtClr;
  Pt(FcX - FcRx - 8, FcY - FcRy * 4 Div 10); Pt(FcX - FcRx - 4, FcY - FcRy * 8 Div 10);
  Pt(FcX - FcRx Div 2, FcY - FcRy - 10); Pt(FcX + FcRx Div 2, FcY - FcRy - 10);
  Pt(FcX + FcRx + 4, FcY - FcRy * 8 Div 10); Pt(FcX + FcRx + 8, FcY - FcRy * 4 Div 10);
  Pt(FcX + FcRx - 4, FcY - FcRy * 3 Div 10); Pt(FcX + FcRx - 12, FcY - FcRy * 6 Div 10);
  Pt(FcX - FcRx + 12, FcY - FcRy * 6 Div 10); Pt(FcX - FcRx + 4, FcY - FcRy * 3 Div 10);
  OPoly(CR(R_GOLD, 6));
  Stripes(FcX - FcRx - 10, FcY - FcRy - 12, FcX + FcRx + 10, FcY - FcRy * 3 Div 10, CR(R_GOLD, 6), CR(R_BLUE, 4), 10);
  OQuad(FcX - FcRx + 10, FcY - FcRy * 6 Div 10 - 4, FcX + FcRx - 10, FcY - FcRy * 6 Div 10 - 4,
    FcX + FcRx - 12, FcY - FcRy * 6 Div 10 + 2, FcX - FcRx + 12, FcY - FcRy * 6 Div 10 + 2, CR(R_GOLD, 7));
  { cobra (uraeus) }
  OCel(FcX, FcY - FcRy * 6 Div 10 - 14, 7, 12, R_GOLD, 6);
  OCel(FcX, FcY - FcRy * 6 Div 10 - 24, 5, 5, R_GOLD, 7);
  Pix(FcX - 2, FcY - FcRy * 6 Div 10 - 25, CR(R_RED, 4)); Pix(FcX + 2, FcY - FcRy * 6 Div 10 - 25, CR(R_RED, 4));
  Jewel(FcX, FcY - FcRy * 6 Div 10 - 12, 3, R_RED);
End;

{ 2 : Alexandre -- boucles d'or, casque corinthien releve, cimier rouge }
Procedure ChGreece;
Var K, X, Hy, Ty : LongInt;
Begin
  { boucles derriere la tete }
  CurlArc(FcX, FcY - 2, FcRx + 6, FcRy + 2, 330, 1206, 16, 9, R_GOLD, 5);
  CartoonHead(2, 10);
  { cuirasse de bronze }
  Shoulders(R_GOLD, 4, 72);
  Line(FcX, FcY + FcRy + 40, FcX, 255, CR(R_GOLD, 2));
  For K := 0 To 1 Do
  Begin
    X := FcX - 26 + K * 52;
    OL := 0;
    Oval(X, FcY + FcRy + 66, 22, 3, CR(R_GOLD, 2));
  End;
  Ring(FcX - 26, FcY + FcRy + 82, 3, CR(R_GOLD, 2)); Ring(FcX + 26, FcY + FcRy + 82, 3, CR(R_GOLD, 2));
  { manteau bleu sur les epaules }
  OL := 2;
  OQuad(FcX - 84, FcY + FcRy + 60, FcX - 52, FcY + FcRy + 34, FcX - 30, FcY + FcRy + 44, FcX - 70, 262, CR(R_BLUE, 4));
  OQuad(FcX + 84, FcY + FcRy + 60, FcX + 52, FcY + FcRy + 34, FcX + 30, FcY + FcRy + 44, FcX + 70, 262, CR(R_BLUE, 3));
  OCel(FcX - 46, FcY + FcRy + 44, 8, 8, R_GOLD, 6);
  { meches sur le front }
  For K := 0 To 4 Do Curl(FcX - 30 + K * 15, FcY - FcRy * 7 Div 10, 9, R_GOLD, 5 + (K Mod 2));
  { casque releve sur le crane }
  Hy := FcY - FcRy * 6 Div 10 - 6;
  Dome(FcX, Hy, FcRx + 2, 34, Hy, R_GOLD, 5);
  OQuad(FcX - FcRx - 4, Hy - 4, FcX + FcRx + 4, Hy - 4, FcX + FcRx - 6, Hy + 4, FcX - FcRx + 6, Hy + 4, CR(R_GOLD, 6));
  { porte-cimier et crin rouge }
  OTri(FcX - 6, Hy - 32, FcX + 6, Hy - 32, FcX, Hy - 44, CR(R_GOLD, 6));
  PtClr;
  For K := 0 To 10 Do Pt(FcX - 56 + K * 11, Hy - 40 - 30 * ISin(K * 51) Div 16384);
  Pt(FcX + 58, Hy - 18); Pt(FcX + 40, Hy - 30); Pt(FcX - 40, Hy - 30); Pt(FcX - 60, Hy - 16);
  OPoly(CR(R_RED, 4));
  For K := 0 To 18 Do
  Begin
    X := FcX - 50 + K * 6;
    Ty := Hy - 40 - 28 * ISin((X - FcX + 56) * 512 Div 112) Div 16384;
    Line(X, Ty + 4, X - 3, Hy - 32, CR(R_RED, 2 + (K Mod 3)));
  End;
End;

{ 3 : Napoleon -- bicorne, meche, col brode, epaulettes }
Procedure ChFrance;
Var K, Hy, Cy : LongInt;
Begin
  CartoonHead(2, 9);
  Shoulders(R_BLUE, 2, 74);
  Cy := FcY + FcRy + 24;
  { revers blancs }
  OTri(FcX - 34, Cy, FcX - 4, Cy, FcX - 8, 255, CR(R_WHITE, 6));
  OTri(FcX + 34, Cy, FcX + 4, Cy, FcX + 8, 255, CR(R_WHITE, 5));
  Rect(FcX - 6, Cy, FcX + 6, 255, CR(R_WHITE, 7));
  For K := 0 To 4 Do Begin Button(FcX - 26, Cy + 24 + K * 18); Button(FcX + 26, Cy + 24 + K * 18); End;
  { col rouge brode d'or }
  OQuad(FcX - 36, Cy - 14, FcX + 36, Cy - 14, FcX + 38, Cy + 6, FcX - 38, Cy + 6, CR(R_RED, 4));
  For K := 0 To 6 Do Leaf(FcX - 30 + K * 10, Cy - 4, 8, 2, 128 * (K Mod 2) + 64, CR(R_GOLD, 6));
  Epaulette(FcX - 66, Cy + 18, -1);
  Epaulette(FcX + 66, Cy + 18, 1);
  { Legion d'honneur }
  ORect(FcX - 56, Cy + 40, FcX - 46, Cy + 52, CR(R_RED, 4));
  OL := 1;
  For K := 0 To 4 Do OTri(FcX - 51, Cy + 62, FcX - 51 + 9 * ICos(K * 205 - 256) Div 16384, Cy + 62 + 9 * ISin(K * 205 - 256) Div 16384,
    FcX - 51 + 9 * ICos(K * 205 - 216) Div 16384, Cy + 62 + 9 * ISin(K * 205 - 216) Div 16384, CR(R_WHITE, 7));
  OL := 2;
  { cheveux bruns et la meche }
  HairCap(R_WOOD, 2, 0);
  PtClr;
  Pt(FcX - 18, FcY - FcRy * 8 Div 10); Pt(FcX + 6, FcY - FcRy * 8 Div 10); Pt(FcX - 4, FcY - FcRy * 5 Div 10 + 2);
  Pt(FcX - 14, FcY - FcRy * 4 Div 10 + 2); Pt(FcX - 10, FcY - FcRy * 6 Div 10);
  OPoly(CR(R_WOOD, 2));
  { bicorne porte en bataille }
  Hy := FcY - FcRy * 6 Div 10;
  PtClr;
  Pt(FcX - FcRx - 40, Hy + 2); Pt(FcX - FcRx - 10, Hy - 18); Pt(FcX - 30, Hy - 40); Pt(FcX, Hy - 46);
  Pt(FcX + 30, Hy - 40); Pt(FcX + FcRx + 10, Hy - 18); Pt(FcX + FcRx + 40, Hy + 2);
  Pt(FcX + 30, Hy - 10); Pt(FcX, Hy - 12); Pt(FcX - 30, Hy - 10);
  OPoly(CR(R_BLACK, 3));
  Line(FcX - FcRx - 30, Hy - 4, FcX - 30, Hy - 30, CR(R_BLACK, 6));
  Line(FcX - 30, Hy - 30, FcX + 10, Hy - 36, CR(R_BLACK, 6));
  { cocarde }
  OL := 2;
  OCel(FcX - FcRx + 2, Hy - 22, 11, 11, R_BLUE, 4);
  Oval(FcX - FcRx + 2, Hy - 22, 7, 7, CR(R_WHITE, 7));
  Oval(FcX - FcRx + 2, Hy - 22, 3, 3, CR(R_RED, 4));
End;

{ 4 : Bismarck -- casque a pointe, grosse moustache, croix de fer }
Procedure ChGermany;
Var K, Hy, Cy : LongInt;
Begin
  CartoonHead(1, 10);
  Shoulders(R_STEEL, 3, 78);
  Cy := FcY + FcRy + 24;
  { col montant jaune et boutons }
  OQuad(FcX - 34, Cy - 12, FcX + 34, Cy - 12, FcX + 36, Cy + 6, FcX - 36, Cy + 6, CR(R_GOLD, 5));
  For K := 0 To 4 Do Button(FcX, Cy + 22 + K * 16);
  Rect(FcX - 1, Cy + 8, FcX + 1, 255, CR(R_STEEL, 1));
  Epaulette(FcX - 68, Cy + 20, -1);
  Epaulette(FcX + 68, Cy + 20, 1);
  { croix de fer }
  OL := 2;
  OQuad(FcX + 30, Cy + 36, FcX + 42, Cy + 36, FcX + 39, Cy + 48, FcX + 33, Cy + 48, CR(R_BLACK, 2));
  OQuad(FcX + 30, Cy + 66, FcX + 42, Cy + 66, FcX + 39, Cy + 54, FcX + 33, Cy + 54, CR(R_BLACK, 2));
  OQuad(FcX + 21, Cy + 45, FcX + 21, Cy + 57, FcX + 33, Cy + 54, FcX + 33, Cy + 48, CR(R_BLACK, 2));
  OQuad(FcX + 51, Cy + 45, FcX + 51, Cy + 57, FcX + 39, Cy + 54, FcX + 39, Cy + 48, CR(R_BLACK, 2));
  Rect(FcX + 33, Cy + 48, FcX + 39, Cy + 54, CR(R_BLACK, 2));
  Frame2(FcX + 24, Cy + 38, FcX + 48, Cy + 64, CR(R_WHITE, 5));
  { favoris gris }
  OCel(FcX - FcRx + 4, FcY + 12, 8, 16, R_GRAY, 5);
  OCel(FcX + FcRx - 4, FcY + 12, 8, 16, R_GRAY, 4);
  { casque a pointe }
  Hy := FcY - FcRy * 5 Div 10;
  Dome(FcX, Hy + 6, FcRx + 4, 50, Hy, R_BLACK, 3);
  OL := 0;
  Oval(FcX - 20, Hy - 30, 10, 6, CR(R_BLACK, 6));
  OL := 2;
  OQuad(FcX - FcRx - 10, Hy - 2, FcX + FcRx + 10, Hy - 2, FcX + FcRx - 4, Hy + 8, FcX - FcRx + 4, Hy + 8, CR(R_BLACK, 2));
  Rect(FcX - FcRx - 2, Hy - 3, FcX + FcRx + 2, Hy - 1, CR(R_GOLD, 6));
  { plaque a l'aigle }
  OCel(FcX, Hy - 18, 15, 13, R_GOLD, 6);
  OTri(FcX, Hy - 22, FcX - 13, Hy - 30, FcX - 9, Hy - 14, CR(R_GOLD, 7));
  OTri(FcX, Hy - 22, FcX + 13, Hy - 30, FcX + 9, Hy - 14, CR(R_GOLD, 7));
  Disc(FcX, Hy - 18, 3, CR(R_GOLD, 3));
  { pointe }
  OCel(FcX, Hy - 46, 9, 5, R_GOLD, 5);
  OTri(FcX - 6, Hy - 48, FcX + 6, Hy - 48, FcX, Hy - 78, CR(R_GOLD, 6));
  OCel(FcX, Hy - 78, 3, 3, R_GOLD, 7);
End;

{ 5 : Elisabeth Ire -- fraise en eventail, cheveux roux, perles }
Procedure ChEngland;
Var K, A, Cy, X, Y : LongInt;
Begin
  { fraise de dentelle en eventail derriere la tete }
  Cy := FcY + FcRy + 18;
  OL := 2;
  OCel(FcX, Cy, 96, 92, R_WHITE, 7);
  For K := 0 To 20 Do
  Begin
    A := 512 + K * 512 Div 20;
    Line(FcX + 30 * ICos(A) Div 16384, Cy + 30 * ISin(A) Div 16384, FcX + 94 * ICos(A) Div 16384, Cy + 90 * ISin(A) Div 16384, CR(R_WHITE, 4));
    Disc(FcX + 92 * ICos(A + 12) Div 16384, Cy + 88 * ISin(A + 12) Div 16384, 2, CR(R_WHITE, 5));
  End;
  Shoulders(R_RED, 3, 62);
  { corsage brode : losanges d'or et perles }
  For Y := 0 To 4 Do
    For X := -3 To 3 Do
    Begin
      Line(FcX + X * 22 - 11, Cy + 30 + Y * 18, FcX + X * 22, Cy + 21 + Y * 18, CR(R_GOLD, 6));
      Line(FcX + X * 22 + 11, Cy + 30 + Y * 18, FcX + X * 22, Cy + 21 + Y * 18, CR(R_GOLD, 6));
      Disc(FcX + X * 22, Cy + 21 + Y * 18, 2, CR(R_WHITE, 7));
    End;
  OTri(FcX - 22, Cy + 14, FcX + 22, Cy + 14, FcX, 262, CR(R_GOLD, 5));
  For K := 0 To 5 Do Jewel(FcX, Cy + 26 + K * 14, 3, R_RED);
  CartoonHead(2, 0);
  { collier de perles }
  For K := 0 To 14 Do
  Begin
    A := 64 + K * 384 Div 14;
    Disc(FcX + 34 * ICos(A) Div 16384, Cy + 8 + 24 * ISin(A) Div 16384, 3, C_BLACK);
    Disc(FcX + 34 * ICos(A) Div 16384, Cy + 8 + 24 * ISin(A) Div 16384, 2, CR(R_WHITE, 7));
  End;
  OCel(FcX, Cy + 34, 6, 8, R_RED, 4);
  { cheveux roux boucles }
  HairCap(R_ORANGE, 4, -16);
  CurlArc(FcX, FcY - 10, FcRx + 2, FcRy - 2, 560, 976, 12, 10, R_ORANGE, 4);
  For K := 0 To 5 Do Curl(FcX - 30 + K * 12, FcY - FcRy * 7 Div 10 - 2, 8, R_ORANGE, 5);
  { perles dans les cheveux }
  For K := 0 To 8 Do Disc(FcX - 40 + K * 10, FcY - FcRy * 8 Div 10 - 6 + AbsI(K - 4) * 3, 2, CR(R_WHITE, 7));
  { petite couronne }
  Crown(FcX, FcY - FcRy - 6, 22, 22, R_GOLD, R_BLUE);
End;

{ 6 : Catherine II -- cheveux poudres, couronne imperiale, hermine }
Procedure ChRussia;
Var K, Cy, Hy : LongInt;
Begin
  CartoonHead(0, 0);
  Shoulders(R_WHITE, 6, 78);
  Cy := FcY + FcRy + 24;
  { taches d'hermine }
  For K := 0 To 15 Do
  Begin
    If (K Mod 8) < 4 Then
      Rect(FcX - 82 + (K Mod 4) * 12 + (K Div 8) * 6, Cy + 28 + (K Div 4) * 18, FcX - 80 + (K Mod 4) * 12 + (K Div 8) * 6, Cy + 34 + (K Div 4) * 18, CR(R_BLACK, 1))
    Else
      Rect(FcX + 46 + (K Mod 4) * 12, Cy + 28 + (K Div 4) * 18, FcX + 48 + (K Mod 4) * 12, Cy + 34 + (K Div 4) * 18, CR(R_BLACK, 1));
  End;
  { robe d'or }
  OQuad(FcX - 36, Cy - 4, FcX + 36, Cy - 4, FcX + 30, 262, FcX - 30, 262, CR(R_GOLD, 6));
  For K := 0 To 6 Do Line(FcX - 30, Cy + 10 + K * 14, FcX + 30, Cy + 10 + K * 14, CR(R_GOLD, 4));
  { decollete }
  OQuad(FcX - 30, Cy - 6, FcX + 30, Cy - 6, FcX + 16, Cy + 14, FcX - 16, Cy + 14, CR(FcSkinR, FcSkinS - 1));
  { grand cordon bleu en echarpe }
  OQuad(FcX - 70, Cy + 8, FcX - 50, Cy, FcX + 64, 256, FcX + 40, 262, CR(R_BLUE, 5));
  { plaque etoilee }
  OL := 1;
  For K := 0 To 7 Do OTri(FcX + 40, Cy + 50, FcX + 40 + 14 * ICos(K * 128) Div 16384, Cy + 50 + 14 * ISin(K * 128) Div 16384,
    FcX + 40 + 6 * ICos(K * 128 + 64) Div 16384, Cy + 50 + 6 * ISin(K * 128 + 64) Div 16384, CR(R_WHITE, 6));
  OL := 2;
  OCel(FcX + 40, Cy + 50, 5, 5, R_BLUE, 5);
  { cheveux poudres, rouleaux sur les cotes }
  HairCap(R_WHITE, 5, 6);
  OCel(FcX, FcY - FcRy - 6, FcRx - 8, 22, R_WHITE, 5);
  For K := 0 To 2 Do
  Begin
    Curl(FcX - FcRx - 4, FcY - 18 + K * 14, 9, R_WHITE, 5);
    Curl(FcX + FcRx + 4, FcY - 18 + K * 14, 9, R_WHITE, 4);
  End;
  For K := 0 To 5 Do Curl(FcX - 32 + K * 13, FcY - FcRy * 7 Div 10 - 2, 7, R_WHITE, 6);
  { couronne imperiale : deux demi-spheres, perles et croix }
  Hy := FcY - FcRy - 12;
  OCel(FcX - 13, Hy - 10, 13, 18, R_GOLD, 5);
  OCel(FcX + 13, Hy - 10, 13, 18, R_GOLD, 4);
  For K := 0 To 4 Do Begin Disc(FcX - 13, Hy - 24 + K * 7, 2, CR(R_WHITE, 7)); Disc(FcX + 13, Hy - 24 + K * 7, 2, CR(R_WHITE, 7)); End;
  OQuad(FcX - 28, Hy + 2, FcX + 28, Hy + 2, FcX + 26, Hy + 10, FcX - 26, Hy + 10, CR(R_GOLD, 6));
  For K := 0 To 4 Do Jewel(FcX - 20 + K * 10, Hy + 6, 2, R_RED + (K Mod 2));
  OLine(FcX, Hy - 30, FcX, Hy - 44, 3, CR(R_GOLD, 6));
  OLine(FcX - 6, Hy - 38, FcX + 6, Hy - 38, 3, CR(R_GOLD, 6));
  Jewel(FcX, Hy - 28, 4, R_RED);
End;

{ 7 : Wu Zetian -- chignons, couronne au phenix, pampilles }
Procedure ChChina;
Var K, X, Cy, Hy : LongInt;
Begin
  { chignons noirs }
  OL := 2;
  OCel(FcX - 30, FcY - FcRy - 18, 24, 22, R_BLACK, 3);
  OCel(FcX + 30, FcY - FcRy - 18, 24, 22, R_BLACK, 2);
  CartoonHead(0, 0);
  Shoulders(R_RED, 4, 72);
  Cy := FcY + FcRy + 24;
  { col croise : blanc dessous, bande d'or }
  OQuad(FcX - 30, Cy - 6, FcX - 18, Cy - 6, FcX + 30, Cy + 50, FcX + 14, Cy + 56, CR(R_WHITE, 7));
  OQuad(FcX - 40, Cy - 2, FcX - 26, Cy - 8, FcX + 38, Cy + 52, FcX + 24, Cy + 62, CR(R_GOLD, 6));
  OQuad(FcX + 30, Cy - 6, FcX + 42, Cy - 2, FcX + 6, Cy + 30, FcX - 2, Cy + 22, CR(R_GOLD, 6));
  { nuages brodes }
  For K := 0 To 3 Do
  Begin
    X := FcX - 70 + (K Mod 2) * 120 + (K Div 2) * 14;
    Ring(X, Cy + 40 + (K Div 2) * 34, 6, CR(R_GOLD, 6)); Ring(X + 9, Cy + 42 + (K Div 2) * 34, 4, CR(R_GOLD, 6));
    Ring(X - 8, Cy + 43 + (K Div 2) * 34, 4, CR(R_GOLD, 6));
  End;
  { cheveux noirs lisses }
  HairCap(R_BLACK, 3, -4);
  OL := 0;
  Line(FcX - 30, FcY - FcRy + 4, FcX - 44, FcY - 20, CR(R_BLACK, 6));
  Line(FcX + 22, FcY - FcRy + 2, FcX + 40, FcY - 24, CR(R_BLACK, 6));
  OL := 2;
  { fleur rouge sur le front }
  For K := 0 To 4 Do Disc(FcX + 3 * ICos(K * 205) Div 16384, FcY - FcRy * 6 Div 10 + 1 + 3 * ISin(K * 205) Div 16384, 2, CR(R_RED, 4));
  { couronne d'or au phenix }
  Hy := FcY - FcRy * 7 Div 10 - 4;
  OQuad(FcX - FcRx + 6, Hy, FcX + FcRx - 6, Hy, FcX + FcRx - 14, Hy - 14, FcX - FcRx + 14, Hy - 14, CR(R_GOLD, 6));
  For K := 0 To 4 Do Jewel(FcX - 28 + K * 14, Hy - 7, 3, R_GREEN + (K Mod 2) * (R_RED - R_GREEN));
  OCel(FcX, Hy - 26, 10, 12, R_GOLD, 6);
  OTri(FcX - 6, Hy - 30, FcX - 40, Hy - 52, FcX - 30, Hy - 20, CR(R_GOLD, 7));
  OTri(FcX + 6, Hy - 30, FcX + 40, Hy - 52, FcX + 30, Hy - 20, CR(R_GOLD, 5));
  OTri(FcX - 4, Hy - 36, FcX + 4, Hy - 36, FcX, Hy - 58, CR(R_RED, 4));
  Jewel(FcX, Hy - 26, 4, R_RED);
  { epingles et pampilles }
  For K := 0 To 1 Do
  Begin
    X := FcX - 50 + K * 100;
    OLine(X, Hy - 6, X - (1 - 2 * K) * 10, Hy - 20, 2, CR(R_GOLD, 6));
    Line(X, Hy, X, Hy + 40, CR(R_GOLD, 5));
    Disc(X, Hy + 14, 2, CR(R_RED, 5)); Disc(X, Hy + 26, 2, CR(R_GOLD, 7)); Disc(X, Hy + 38, 3, CR(R_RED, 4));
    Line(X - 6, Hy + 2, X - 6, Hy + 30, CR(R_GOLD, 5)); Disc(X - 6, Hy + 31, 2, CR(R_GOLD, 7));
    Line(X + 6, Hy + 2, X + 6, Hy + 30, CR(R_GOLD, 5)); Disc(X + 6, Hy + 31, 2, CR(R_GOLD, 7));
  End;
End;

{ 8 : Oda Nobunaga -- casque au croissant d'or, armure laquee }
Procedure ChJapan;
Var K, J, Hy, Cy, X, A : LongInt;
Begin
  Hy := FcY - FcRy * 5 Div 10;
  { couvre-nuque en lames, de chaque cote }
  OL := 2;
  For K := 0 To 3 Do
  Begin
    OQuad(FcX - FcRx - 4 - K * 7, Hy + K * 13, FcX - FcRx + 14, Hy + K * 13, FcX - FcRx + 12, Hy + K * 13 + 12, FcX - FcRx - 12 - K * 7, Hy + K * 13 + 14, CR(R_BLACK, 3));
    OQuad(FcX + FcRx + 4 + K * 7, Hy + K * 13, FcX + FcRx - 14, Hy + K * 13, FcX + FcRx - 12, Hy + K * 13 + 12, FcX + FcRx + 12 + K * 7, Hy + K * 13 + 14, CR(R_BLACK, 2));
    Rect(FcX - FcRx - 10 - K * 7, Hy + K * 13 + 10, FcX - FcRx + 10, Hy + K * 13 + 11, CR(R_RED, 4));
    Rect(FcX + FcRx - 10, Hy + K * 13 + 10, FcX + FcRx + 10 + K * 7, Hy + K * 13 + 11, CR(R_RED, 4));
  End;
  CartoonHead(2, 0);
  { barbiche }
  OTri(FcX - 6, ChinY - 6, FcX + 6, ChinY - 6, FcX + 1, ChinY + 12, CR(R_BLACK, 2));
  { armure : lames rouges lacees }
  Shoulders(R_RED, 3, 74);
  Cy := FcY + FcRy + 26;
  For J := 0 To 6 Do
  Begin
    Rect(FcX - 90, Cy + 6 + J * 12, FcX + 90, Cy + 7 + J * 12, C_BLACK);
    For K := -6 To 6 Do Rect(FcX + K * 14, Cy + 8 + J * 12, FcX + K * 14 + 1, Cy + 16 + J * 12, CR(R_WHITE, 5));
  End;
  { grandes epaulieres }
  For K := 0 To 1 Do
  Begin
    X := FcX - 72 + K * 144;
    OQuad(X - 22, Cy + 6, X + 22, Cy + 6, X + 26 - K * 8, 262, X - 26 + K * 8 + 8, 262, CR(R_BLACK, 3));
    For J := 0 To 4 Do Rect(X - 22, Cy + 18 + J * 14, X + 22, Cy + 19 + J * 14, CR(R_GOLD, 5));
  End;
  { gorgerin }
  OQuad(FcX - 30, Cy - 10, FcX + 30, Cy - 10, FcX + 34, Cy + 8, FcX - 34, Cy + 8, CR(R_BLACK, 3));
  { mon a cinq lobes }
  OCel(FcX, Cy + 40, 12, 12, R_GOLD, 6);
  For K := 0 To 4 Do OCel(FcX + 6 * ICos(K * 205 - 256) Div 16384, Cy + 40 + 6 * ISin(K * 205 - 256) Div 16384, 3, 3, R_BLACK, 2);
  { bol du casque }
  Dome(FcX, Hy + 4, FcRx + 6, 52, Hy, R_BLACK, 3);
  For K := -3 To 3 Do Line(FcX + K * 12, Hy - 44 + AbsI(K) * 4, FcX + K * 15, Hy - 2, CR(R_BLACK, 5));
  OQuad(FcX - FcRx - 12, Hy, FcX + FcRx + 12, Hy, FcX + FcRx, Hy + 8, FcX - FcRx, Hy + 8, CR(R_BLACK, 2));
  { ailerons rabattus }
  OQuad(FcX - FcRx - 4, Hy - 6, FcX - FcRx - 24, Hy - 22, FcX - FcRx - 26, Hy + 4, FcX - FcRx - 4, Hy + 14, CR(R_RED, 4));
  OQuad(FcX + FcRx + 4, Hy - 6, FcX + FcRx + 24, Hy - 22, FcX + FcRx + 26, Hy + 4, FcX + FcRx + 4, Hy + 14, CR(R_RED, 3));
  { croissant d'or }
  For K := 0 To 15 Do
  Begin
    A := 560 + K * 26;
    X := 10 - AbsI(K - 8);
    If X < 2 Then X := 2;
    OLine(FcX + 54 * ICos(A) Div 16384, Hy - 22 + 40 * ISin(A) Div 16384,
      FcX + 54 * ICos(A + 26) Div 16384, Hy - 22 + 40 * ISin(A + 26) Div 16384, X, CR(R_GOLD, 6));
  End;
  For K := 0 To 15 Do
  Begin
    A := 560 + K * 26;
    X := 10 - AbsI(K - 8);
    If X < 2 Then X := 2;
    ThickLine(FcX + 54 * ICos(A) Div 16384, Hy - 22 + 40 * ISin(A) Div 16384,
      FcX + 54 * ICos(A + 26) Div 16384, Hy - 22 + 40 * ISin(A + 26) Div 16384, X, CR(R_GOLD, 6));
    Pix(FcX + 50 * ICos(A) Div 16384, Hy - 22 + 37 * ISin(A) Div 16384, CR(R_GOLD, 7));
  End;
  OCel(FcX, Hy - 10, 8, 8, R_GOLD, 6);
End;

{ 9 : Gandhi -- crane chauve, grandes oreilles, chale blanc, lunettes }
Procedure ChIndia;
Var K, Cy : LongInt;
Begin
  CartoonHead(2, 16);
  Shoulders(R_WHITE, 6, 64);
  Cy := FcY + FcRy + 24;
  { chale drape sur l'epaule }
  OQuad(FcX - 72, Cy + 30, FcX - 40, Cy + 4, FcX + 70, 262, FcX + 20, 262, CR(R_WHITE, 7));
  For K := 0 To 4 Do Line(FcX - 50 + K * 16, Cy + 24 + K * 6, FcX - 20 + K * 22, 255, CR(R_WHITE, 4));
  Line(FcX - 30, Cy, FcX - 10, Cy + 40, CR(R_WHITE, 4));
  { couronne de cheveux gris tres courts }
  For K := 0 To 9 Do
  Begin
    Pix(FcX - FcRx + 4 + (K Mod 3), FcY - 14 + K * 2, CR(R_GRAY, 6));
    Pix(FcX + FcRx - 6 - (K Mod 3), FcY - 14 + K * 2, CR(R_GRAY, 6));
  End;
  OL := 0;
  { reflet sur le crane }
  Oval(FcX - 16, FcY - FcRy + 16, 12, 6, CR(R_WOOD, 7));
  Oval(FcX - 22, FcY - FcRy + 15, 3, 2, CR(R_WHITE, 7));
  OL := 2;
  { rides du front }
  Line(FcX - 18, FcY - FcRy * 6 Div 10, FcX + 18, FcY - FcRy * 6 Div 10, CR(R_WOOD, 3));
  Line(FcX - 14, FcY - FcRy * 7 Div 10, FcX + 14, FcY - FcRy * 7 Div 10, CR(R_WOOD, 3));
End;

{ 10 : Gengis Khan -- bonnet de fourrure, tresses, manteau borde d'or }
Procedure ChMongol;
Var K, Hy, Cy, X : LongInt;
Begin
  { tresses derriere les oreilles }
  OL := 2;
  For K := 0 To 1 Do
  Begin
    X := FcX - FcRx + 2 + K * (FcRx * 2 - 4);
    OLine(X, FcY + 4, X - (1 - 2 * K) * 6, FcY + FcRy + 40, 7, CR(R_BLACK, 2));
    For Hy := 0 To 5 Do Line(X - 3, FcY + 10 + Hy * 10, X + 3, FcY + 14 + Hy * 10, CR(R_BLACK, 5));
  End;
  CartoonHead(4, 10);
  Shoulders(R_BLUE, 3, 80);
  Cy := FcY + FcRy + 24;
  { col de fourrure }
  For K := 0 To 10 Do Curl(FcX - 50 + K * 10, Cy - 2 + AbsI(K - 5) * 2, 9, R_WOOD, 4 + (K Mod 2));
  { bordure d'or croisee }
  OQuad(FcX - 20, Cy + 8, FcX - 8, Cy + 6, FcX + 32, 262, FcX + 16, 262, CR(R_GOLD, 6));
  For K := 0 To 4 Do Disc(FcX - 8 + K * 9, Cy + 30 + K * 18, 2, CR(R_RED, 4));
  { petite barbe }
  OTri(FcX - 8, ChinY - 6, FcX + 8, ChinY - 6, FcX, ChinY + 16, CR(R_BLACK, 2));
  { bonnet : bord de fourrure et sommet rouge }
  Hy := FcY - FcRy * 6 Div 10;
  OTri(FcX - FcRx + 6, Hy - 4, FcX + FcRx - 6, Hy - 4, FcX + 4, Hy - 72, CR(R_RED, 4));
  OTri(FcX + 4, Hy - 72, FcX + FcRx - 6, Hy - 4, FcX + 20, Hy - 4, CR(R_RED, 3));
  For K := 0 To 4 Do Line(FcX - 20 + K * 10, Hy - 6, FcX + 4, Hy - 66, CR(R_GOLD, 5));
  OCel(FcX + 4, Hy - 72, 6, 6, R_GOLD, 6);
  OLine(FcX + 4, Hy - 78, FcX + 30, Hy - 100, 2, CR(R_WHITE, 6));
  OCel(FcX, Hy + 2, FcRx + 10, 14, R_WOOD, 4);
  For K := 0 To 16 Do Curl(FcX - FcRx - 4 + K * (FcRx * 2 + 8) Div 16, Hy + 6 - (K Mod 2) * 6, 6, R_WOOD, 4 + (K Mod 2));
  { rabats d'oreilles }
  OCel(FcX - FcRx - 4, Hy + 22, 10, 18, R_WOOD, 4);
  OCel(FcX + FcRx + 4, Hy + 22, 10, 18, R_WOOD, 3);
End;

{ 11 : Washington -- perruque poudree a rouleaux, habit bleu et chamois }
Procedure ChUSA;
Var K, Cy : LongInt;
Begin
  { catogan : noeud noir derriere }
  OL := 2;
  OTri(FcX + FcRx - 4, FcY + 30, FcX + FcRx + 26, FcY + 18, FcX + FcRx + 22, FcY + 46, CR(R_BLACK, 2));
  OTri(FcX + FcRx - 4, FcY + 30, FcX + FcRx + 20, FcY + 52, FcX + FcRx + 2, FcY + 58, CR(R_BLACK, 2));
  CartoonHead(3, 0);
  Shoulders(R_BLUE, 2, 74);
  Cy := FcY + FcRy + 24;
  { revers chamois }
  OQuad(FcX - 38, Cy - 4, FcX - 14, Cy - 4, FcX - 8, 262, FcX - 30, 262, CR(R_SAND, 6));
  OQuad(FcX + 38, Cy - 4, FcX + 14, Cy - 4, FcX + 8, 262, FcX + 30, 262, CR(R_SAND, 5));
  { jabot de dentelle }
  For K := 0 To 4 Do OCel(FcX, Cy + 2 + K * 10, 13 - K, 6, R_WHITE, 7);
  For K := 0 To 4 Do Begin Button(FcX - 22, Cy + 30 + K * 16); Button(FcX + 22, Cy + 30 + K * 16); End;
  Epaulette(FcX - 66, Cy + 18, -1);
  Epaulette(FcX + 66, Cy + 18, 1);
  { perruque poudree }
  HairCap(R_WHITE, 6, -2);
  For K := 0 To 4 Do Line(FcX - 30 + K * 15, FcY - FcRy - 2, FcX - 40 + K * 20, FcY - FcRy * 6 Div 10, CR(R_WHITE, 4));
  OL := 2;
  For K := 0 To 1 Do
  Begin
    OCel(FcX - FcRx - 6, FcY - 6 + K * 18, 12, 9, R_WHITE, 6);
    OCel(FcX + FcRx + 6, FcY - 6 + K * 18, 12, 9, R_WHITE, 5);
    Ring(FcX - FcRx - 6, FcY - 6 + K * 18, 4, CR(R_WHITE, 3));
    Ring(FcX + FcRx + 6, FcY - 6 + K * 18, 4, CR(R_WHITE, 3));
  End;
End;

{ 12 : Haroun al-Rachid -- turban a joyau et aigrette, barbe noire }
Procedure ChArabia;
Var K, Hy, Cy : LongInt;
Begin
  CartoonHead(3, 9);
  Shoulders(R_GREEN, 3, 76);
  Cy := FcY + FcRy + 24;
  { bordure brodee d'or du manteau }
  OQuad(FcX - 40, Cy - 4, FcX - 26, Cy - 4, FcX - 16, 262, FcX - 32, 262, CR(R_GOLD, 6));
  OQuad(FcX + 40, Cy - 4, FcX + 26, Cy - 4, FcX + 16, 262, FcX + 32, 262, CR(R_GOLD, 5));
  For K := 0 To 6 Do Begin Disc(FcX - 28 + K, Cy + 10 + K * 16, 2, CR(R_RED, 4)); Disc(FcX + 28 - K, Cy + 10 + K * 16, 2, CR(R_RED, 4)); End;
  Rect(FcX - 22, Cy, FcX + 22, 255, CR(R_WHITE, 6));
  Beard(R_BLACK, 2, 14, 30, 0);
  { turban blanc enroule }
  Hy := FcY - FcRy * 6 Div 10;
  OCel(FcX, Hy - 18, FcRx + 14, 34, R_WHITE, 6);
  For K := 0 To 4 Do
  Begin
    OL := 0;
    Line(FcX - FcRx - 8 + K * 6, Hy - 4 - K * 8, FcX + FcRx + 4, Hy - 30 - K * 4, CR(R_WHITE, 4));
  End;
  OL := 2;
  OQuad(FcX - FcRx - 12, Hy - 6, FcX + FcRx + 12, Hy - 6, FcX + FcRx + 8, Hy + 6, FcX - FcRx - 8, Hy + 6, CR(R_GOLD, 6));
  OCel(FcX, Hy - 52, 10, 10, R_WHITE, 6);
  { joyau et aigrette }
  OCel(FcX, Hy - 18, 11, 13, R_GOLD, 6);
  Jewel(FcX, Hy - 18, 7, R_RED);
  For K := 0 To 4 Do OLine(FcX + 2, Hy - 30, FcX + 10 + K * 5, Hy - 70 + K * 4, 2, CR(R_WHITE, 7 - (K Mod 2)));
End;

{ 13 : Nabuchodonosor II -- haute tiare, barbe carree bouclee }
Procedure ChBabylon;
Var K, J, Hy, Cy, Cb, X, Y : LongInt;
Begin
  { longue chevelure bouclee derriere la nuque }
  OL := 2;
  OCel(FcX - FcRx + 4, FcY + FcRy - 2, 18, 30, R_BLACK, 2);
  OCel(FcX + FcRx - 4, FcY + FcRy - 2, 18, 30, R_BLACK, 2);
  CartoonHead(3, 8);
  Shoulders(R_RED, 3, 74);
  Cy := FcY + FcRy + 24;
  { chale frange bleu a bordure d'or }
  OQuad(FcX - 80, Cy + 40, FcX - 48, Cy + 6, FcX + 72, 252, FcX + 20, 262, CR(R_BLUE, 3));
  OLine(FcX - 62, Cy + 22, FcX + 48, 258, 4, CR(R_GOLD, 6));
  For K := 0 To 12 Do Line(FcX - 80 + K * 8, Cy + 40 + K * 12, FcX - 84 + K * 8, Cy + 50 + K * 12, CR(R_GOLD, 5));
  { collier }
  For K := 0 To 8 Do Disc(FcX - 32 + K * 8, Cy + 12 - AbsI(K - 4) * 2, 3, CR(R_GOLD, 6));
  { barbe carree a rangs de boucles }
  Beard(R_BLACK, 2, 12, 46, 1);
  Cb := ChinY;
  For J := 0 To 4 Do
    For K := 0 To 5 Do
    Begin
      X := FcX - 26 + K * 10 + (J Mod 2) * 5; Y := Cb - 2 + J * 10;
      Ring(X, Y, 3, CR(R_BLACK, 5));
      Pix(X - 1, Y - 2, CR(R_BLACK, 7)); Pix(X, Y - 2, CR(R_BLACK, 7));
    End;
  { cheveux sous la tiare }
  HairCap(R_BLACK, 2, 4);
  { haute tiare (polos) a bandes de lapis et rosettes }
  Hy := FcY - FcRy * 6 Div 10;
  OQuad(FcX - FcRx + 4, Hy, FcX + FcRx - 4, Hy, FcX + FcRx - 12, Hy - 74, FcX - FcRx + 12, Hy - 74, CR(R_GOLD, 5));
  Rect(FcX - FcRx + 6, Hy - 16, FcX + FcRx - 6, Hy - 8, CR(R_OCEAN, 4));
  Rect(FcX - FcRx + 12, Hy - 52, FcX + FcRx - 12, Hy - 46, CR(R_OCEAN, 4));
  For K := 0 To 3 Do Rosette(FcX - 27 + K * 18, Hy - 30);
  OTri(FcX - 14, Hy - 74, FcX + 14, Hy - 74, FcX, Hy - 92, CR(R_GOLD, 6));
  Rect(FcX - FcRx + 4, Hy - 2, FcX + FcRx - 4, Hy, CR(R_GOLD, 7));
End;

{ 14 : Isabelle Ire -- voile, couronne, robe de velours, croix }
Procedure ChSpain;
Var K, Cy, Hy : LongInt;
Begin
  { voile blanc derriere la tete }
  OL := 2;
  PtClr;
  Pt(FcX - FcRx - 14, FcY - FcRy * 6 Div 10); Pt(FcX, FcY - FcRy - 16); Pt(FcX + FcRx + 14, FcY - FcRy * 6 Div 10);
  Pt(FcX + FcRx + 26, FcY + FcRy + 40); Pt(FcX - FcRx - 26, FcY + FcRy + 40);
  OPoly(CR(R_WHITE, 6));
  Line(FcX - FcRx - 6, FcY, FcX - FcRx - 16, FcY + FcRy + 36, CR(R_WHITE, 4));
  Line(FcX + FcRx + 6, FcY, FcX + FcRx + 16, FcY + FcRy + 36, CR(R_WHITE, 4));
  CartoonHead(2, 0);
  Shoulders(R_RED, 2, 70);
  Cy := FcY + FcRy + 24;
  { encolure carree brodee d'or }
  ORect(FcX - 40, Cy + 2, FcX + 40, Cy + 10, CR(R_GOLD, 6));
  For K := 0 To 7 Do Disc(FcX - 35 + K * 10, Cy + 6, 2, CR(R_WHITE, 7));
  For K := 0 To 5 Do
  Begin
    Line(FcX - 70 + K * 28, Cy + 20, FcX - 56 + K * 28, 255, CR(R_GOLD, 4));
    Line(FcX - 56 + K * 28, Cy + 20, FcX - 70 + K * 28, 255, CR(R_GOLD, 4));
  End;
  { croix d'or }
  Line(FcX, Cy + 10, FcX, Cy + 30, CR(R_GOLD, 5));
  OLine(FcX, Cy + 30, FcX, Cy + 58, 5, CR(R_GOLD, 6));
  OLine(FcX - 10, Cy + 40, FcX + 10, Cy + 40, 5, CR(R_GOLD, 6));
  Jewel(FcX, Cy + 40, 3, R_RED);
  { cheveux blond roux, raie au milieu }
  HairCap(R_ORANGE, 5, 2);
  OL := 0;
  Line(FcX, FcY - FcRy - 4, FcX, FcY - FcRy * 8 Div 10, CR(R_ORANGE, 2));
  For K := 0 To 3 Do
  Begin
    Line(FcX - 6 - K * 8, FcY - FcRy * 8 Div 10 + K * 3, FcX - 14 - K * 8, FcY - FcRy * 4 Div 10 + K * 6, CR(R_ORANGE, 3));
    Line(FcX + 6 + K * 8, FcY - FcRy * 8 Div 10 + K * 3, FcX + 14 + K * 8, FcY - FcRy * 4 Div 10 + K * 6, CR(R_ORANGE, 3));
  End;
  OL := 2;
  { couronne }
  Hy := FcY - FcRy - 2;
  Crown(FcX, Hy + 6, 30, 26, R_GOLD, R_GREEN);
End;

{ emissaires des cites-Etats (selon le type) }
Procedure ChEnvoy(Who : LongInt);
Var K, Hy, Cy, Ty, Tc, Tc2, X : LongInt;
Begin
  Ty := CSType[(Who - 100) Mod NCSN];
  Case Hash(Who, 3, 3) Mod 4 Of
    0 : Begin Tc := R_PURPLE; Tc2 := R_RED; End;
    1 : Begin Tc := R_GREEN; Tc2 := R_BLUE; End;
    2 : Begin Tc := R_CYAN; Tc2 := R_PURPLE; End;
  Else Begin Tc := R_ORANGE; Tc2 := R_GREEN; End;
  End;
  If Ty = CS_RELIG Then
  Begin
    If Hash(Who, 4, 4) Mod 2 = 0 Then Begin Tc := R_WOOD; Tc2 := R_WOOD; End Else Begin Tc := R_WHITE; Tc2 := R_GOLD; End;
  End;
  Hy := FcY - FcRy * 6 Div 10;
  CartoonHead(Hash(Who, 5, 9) Mod 5, 9 * Ord(Ty <> CS_RELIG));
  Case Ty Of
    CS_MARIT :
      Begin
        Shoulders(R_BLUE, 2, 72);
        Cy := FcY + FcRy + 24;
        OTri(FcX - 30, Cy - 2, FcX + 30, Cy - 2, FcX, Cy + 40, CR(R_WHITE, 7));
        For K := 0 To 3 Do Begin Button(FcX - 22, Cy + 26 + K * 18); Button(FcX + 22, Cy + 26 + K * 18); End;
        Beard(FcBrowR, FcBrowS, 20, 12, 0);
        HairCap(FcBrowR, FcBrowS, -4);
        { tricorne }
        OTri(FcX - FcRx - 20, Hy + 2, FcX + FcRx + 20, Hy + 2, FcX, Hy - 40, CR(R_BLUE, 2));
        Line(FcX - FcRx - 16, Hy, FcX + FcRx + 16, Hy, CR(R_GOLD, 6));
        Line(FcX - FcRx - 16, Hy + 1, FcX + FcRx + 16, Hy + 1, CR(R_GOLD, 6));
        OCel(FcX, Hy - 14, 7, 7, R_GOLD, 6);
      End;
    CS_MILIT :
      Begin
        Shoulders(R_RED, 3, 76);
        Cy := FcY + FcRy + 24;
        For K := 0 To 4 Do OLine(FcX - 20, Cy + 20 + K * 14, FcX + 20, Cy + 20 + K * 14, 2, CR(R_GOLD, 6));
        Epaulette(FcX - 66, Cy + 18, -1);
        Epaulette(FcX + 66, Cy + 18, 1);
        HairCap(FcBrowR, FcBrowS, -6);
        { casque a plumet }
        Dome(FcX, Hy + 4, FcRx + 4, 46, Hy, R_STEEL, 5);
        OQuad(FcX - FcRx - 8, Hy - 2, FcX + FcRx + 8, Hy - 2, FcX + FcRx, Hy + 6, FcX - FcRx, Hy + 6, CR(R_GOLD, 6));
        For K := 0 To 6 Do OLine(FcX, Hy - 40, FcX - 30 + K * 10, Hy - 70 - (3 - AbsI(K - 3)) * 6, 4, CR(Tc, 4 + (K Mod 2)));
      End;
    CS_CULT :
      Begin
        Shoulders(R_WHITE, 5, 70);
        Cy := FcY + FcRy + 24;
        { foulard }
        OQuad(FcX - 30, Cy - 6, FcX + 30, Cy - 6, FcX + 20, Cy + 10, FcX - 20, Cy + 10, CR(Tc, 4));
        OQuad(FcX + 6, Cy + 6, FcX + 22, Cy + 6, FcX + 30, Cy + 60, FcX + 14, Cy + 62, CR(Tc, 3));
        For K := 0 To 5 Do Disc(FcX - 50 + K * 8, Cy + 40 + (K Mod 3) * 10, 3, CR(R_RED + K Mod 5, 5));
        HairCap(FcBrowR, FcBrowS, 6);
        For K := 0 To 4 Do Curl(FcX - FcRx - 2, FcY - 18 + K * 10, 6, FcBrowR, FcBrowS);
        { beret }
        OCel(FcX - 8, Hy - 14, FcRx + 8, 18, Tc2, 4);
        OLine(FcX - 8, Hy - 32, FcX - 6, Hy - 40, 2, CR(Tc2, 4));
      End;
    CS_MERC :
      Begin
        Shoulders(Tc, 4, 78);
        Cy := FcY + FcRy + 24;
        OQuad(FcX - 34, Cy - 4, FcX - 20, Cy - 4, FcX - 12, 262, FcX - 26, 262, CR(R_GOLD, 6));
        OQuad(FcX + 34, Cy - 4, FcX + 20, Cy - 4, FcX + 12, 262, FcX + 26, 262, CR(R_GOLD, 6));
        { chaine d'or et medaille }
        For K := 0 To 10 Do Disc(FcX + 30 * ICos(64 + K * 38) Div 16384, Cy + 4 + 30 * ISin(64 + K * 38) Div 16384, 2, CR(R_GOLD, 6));
        OCel(FcX, Cy + 36, 9, 9, R_GOLD, 6);
        Text8(FcX - 3, Cy + 29, '$', CR(R_GOLD, 3));
        If FcFem <> 0 Then
        Begin
          HairCap(FcBrowR, FcBrowS, 20);
          For K := 0 To 5 Do Curl(FcX - FcRx - 2 + (K Mod 2) * (FcRx * 2 + 4), FcY + (K Div 2) * 12, 8, FcBrowR, FcBrowS);
        End;
        { fez a gland }
        OQuad(FcX - 30, Hy + 2, FcX + 30, Hy + 2, FcX + 22, Hy - 34, FcX - 22, Hy - 34, CR(R_RED, 4));
        OLine(FcX, Hy - 34, FcX + 26, Hy - 20, 2, CR(R_BLACK, 2));
        OCel(FcX + 26, Hy - 14, 3, 7, R_BLACK, 3);
      End;
  Else
    Begin
      { religieux : capuche }
      Shoulders(Tc, 3, 70);
      Cy := FcY + FcRy + 24;
      OLine(FcX, Cy + 10, FcX, Cy + 46, 4, CR(R_GOLD, 6));
      OLine(FcX - 10, Cy + 22, FcX + 10, Cy + 22, 4, CR(R_GOLD, 6));
      OL := 2;
      PtClr;
      Pt(FcX - FcRx - 14, FcY + FcRy + 20); Pt(FcX - FcRx - 12, FcY - FcRy Div 2); Pt(FcX - FcRx Div 2, FcY - FcRy - 16);
      Pt(FcX + FcRx Div 2, FcY - FcRy - 16); Pt(FcX + FcRx + 12, FcY - FcRy Div 2); Pt(FcX + FcRx + 14, FcY + FcRy + 20);
      Pt(FcX + FcRx - 2, FcY + FcRy + 20); Pt(FcX + FcRx - 4, FcY - FcRy Div 2); Pt(FcX, FcY - FcRy * 8 Div 10);
      Pt(FcX - FcRx + 4, FcY - FcRy Div 2); Pt(FcX - FcRx + 2, FcY + FcRy + 20);
      OPoly(CR(Tc, 5));
      Line(FcX - FcRx - 4, FcY - FcRy Div 2 + 4, FcX - FcRx - 6, FcY + FcRy + 16, CR(Tc, 3));
      Line(FcX + FcRx + 4, FcY - FcRy Div 2 + 4, FcX + FcRx + 6, FcY + FcRy + 16, CR(Tc, 3));
      X := 0;
    End;
  End;
End;

{ ---- decors des emissaires ---- }
Procedure BgEnvoy(Who : LongInt);
Var K, Ty, Tc : LongInt;
Begin
  Ty := CSType[(Who - 100) Mod NCSN];
  Tc := CSC1[Ty];
  Case Ty Of
    CS_MARIT :
      Begin
        VGrad(0, 0, PORW - 1, 150, R_BLUE, 7, 5);
        VGrad(0, 150, PORW - 1, PORH - 1, R_OCEAN, 4, 2);
        OL := 2;
        { voilier au loin, phare }
        OQuad(150, 150, 210, 150, 200, 162, 160, 162, CR(R_WOOD, 3));
        OTri(178, 148, 178, 100, 206, 146, CR(R_WHITE, 7));
        OTri(176, 148, 176, 110, 154, 146, CR(R_WHITE, 6));
        ORect(20, 70, 36, 160, CR(R_WHITE, 6));
        Rect(20, 96, 36, 106, CR(R_RED, 4)); Rect(20, 128, 36, 138, CR(R_RED, 4));
        OCel(28, 66, 10, 8, R_GOLD, 7);
        For K := 0 To 9 Do Line(K * 24, 170 + (K Mod 3) * 20, K * 24 + 12, 170 + (K Mod 3) * 20, CR(R_OCEAN, 5));
      End;
    CS_MILIT :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_ROCK, 3));
        For K := 0 To 15 Do Rect(0, K * 16, PORW - 1, K * 16, CR(R_ROCK, 1));
        OL := 2;
        ORect(70, 20, 154, 100, CR(Tc, 4));
        OCel(112, 60, 24, 28, R_STEEL, 5);
        OLine(20, 30, 90, 170, 4, CR(R_STEEL, 6)); OLine(204, 30, 134, 170, 4, CR(R_STEEL, 6));
        OLine(30, 60, 50, 44, 4, CR(R_GOLD, 5)); OLine(194, 60, 174, 44, 4, CR(R_GOLD, 5));
      End;
    CS_CULT :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_PLAINS, 6));
        OL := 3;
        ORect(10, 20, 70, 90, CR(R_GOLD, 5));
        VGrad(14, 24, 66, 86, R_BLUE, 6, 4);
        OCel(40, 70, 18, 8, R_GRASS, 4);
        ORect(160, 30, 214, 110, CR(R_GOLD, 5));
        VGrad(164, 34, 210, 106, R_ORANGE, 6, 3);
        OL := 2;
        OCel(187, 70, 10, 13, R_SKIN, 5);
        { chevalet }
        OLine(20, 250, 40, 140, 3, CR(R_WOOD, 4)); OLine(70, 250, 46, 140, 3, CR(R_WOOD, 4));
        ORect(16, 150, 74, 196, CR(R_WHITE, 7));
        For K := 0 To 4 Do Disc(26 + K * 10, 172, 4, CR(R_RED + K, 5));
      End;
    CS_MERC :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_ORANGE, 2));
        For K := 0 To 6 Do Rect(K * 32, 0, K * 32 + 14, PORH - 1, CR(R_ORANGE, 3));
        OL := 2;
        { balance et pieces }
        OLine(40, 60, 40, 200, 3, CR(R_GOLD, 5));
        OLine(10, 70, 70, 70, 3, CR(R_GOLD, 5));
        OTri(4, 110, 28, 110, 16, 70, CR(R_GOLD, 6)); OTri(52, 110, 76, 110, 64, 70, CR(R_GOLD, 6));
        For K := 0 To 7 Do OCel(170 + (K Mod 3) * 14, 230 - K * 6, 9, 4, R_GOLD, 6 - (K Mod 2));
        For K := 0 To 4 Do ORect(150 + K * 12, 40 + (K Mod 2) * 10, 158 + K * 12, 110, CR(R_RED + (K Mod 3), 4));
      End;
  Else
    Begin
      Rect(0, 0, PORW - 1, PORH - 1, CR(R_ROCK, 2));
      OL := 3;
      PtClr; Pt(80, 140); Pt(80, 60); Pt(112, 24); Pt(144, 60); Pt(144, 140);
      OPoly(CR(R_GOLD, 6));
      For K := 0 To 5 Do Rect(86 + (K Mod 3) * 18, 64 + (K Div 3) * 36, 100 + (K Mod 3) * 18, 94 + (K Div 3) * 36, CR(R_BLUE + K Mod 3, 5));
      OL := 2;
      For K := 0 To 1 Do
      Begin
        ORect(20 + K * 170, 150, 32 + K * 170, 230, CR(R_WHITE, 7));
        OCel(26 + K * 170, 144, 3, 6, R_GOLD, 7);
      End;
    End;
  End;
End;

{ ---- cache des portraits ---- }

Const
  NPSLOT = 6;
Var
  PsWho : Array[0..NPSLOT - 1] Of LongInt;
  PsAge : Array[0..NPSLOT - 1] Of LongInt;
  PsBg, PsCh : Array[0..NPSLOT - 1] Of PBA;
  PsClock : LongInt;
  PsInit : LongInt;

{ le decor d'un dirigeant }
Procedure BgGreat(Who : LongInt);
Var K, Ty, X, Y : LongInt;
Begin
  Ty := ((Who - 200) Mod 72) Div 8;
  OL := 2;
  Case Ty Of
    GP_SCI :
      Begin
        VGrad(0, 0, PORW - 1, PORH - 1, R_BLUE, 1, 3);
        For K := 0 To 40 Do Pix(Hash(Who, K, 1) Mod PORW, Hash(Who, K, 2) Mod 150, CR(R_WHITE, 5 + K Mod 3));
        { lunette astronomique et globe }
        OQuad(150, 40, 214, 10, 220, 22, 156, 52, CR(R_GOLD, 5));
        OLine(176, 46, 160, 120, 3, CR(R_WOOD, 3)); OLine(186, 42, 206, 120, 3, CR(R_WOOD, 3));
        OCel(36, 190, 28, 28, R_CYAN, 4);
        OLine(8, 190, 64, 190, 2, CR(R_GOLD, 6)); OLine(36, 162, 36, 218, 2, CR(R_GOLD, 6));
      End;
    GP_ENG :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_BLUE, 4));
        For K := 0 To 14 Do
        Begin
          Line(K * 16, 0, K * 16, PORH - 1, CR(R_BLUE, 5));
          Line(0, K * 18, PORW - 1, K * 18, CR(R_BLUE, 5));
        End;
        { engrenages du plan }
        For K := 0 To 1 Do
        Begin
          X := 30 + K * 160; Y := 60 + K * 30;
          OCel(X, Y, 24, 24, R_STEEL, 6);
          OCel(X, Y, 9, 9, R_BLUE, 4);
        End;
        OLine(10, 150, 60, 110, 2, CR(R_WHITE, 7)); OLine(60, 110, 110, 150, 2, CR(R_WHITE, 7));
      End;
    GP_MERC :
      Begin
        VGrad(0, 0, PORW - 1, 120, R_ORANGE, 7, 5);
        Rect(0, 120, PORW - 1, PORH - 1, CR(R_SAND, 5));
        { etals et sacs d'or }
        ORect(6, 70, 70, 150, CR(R_WOOD, 4));
        OTri(0, 74, 76, 74, 38, 40, CR(R_RED, 4));
        ORect(156, 80, 218, 150, CR(R_WOOD, 4));
        OTri(150, 84, 224, 84, 187, 48, CR(R_GREEN, 4));
        For K := 0 To 4 Do OCel(20 + K * 12, 160 + (K Mod 2) * 6, 7, 6, R_GOLD, 6);
      End;
    GP_ART :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_RED, 2));
        { tableaux encadres, chevalet }
        ORect(8, 30, 70, 100, CR(R_GOLD, 5));
        VGrad(13, 35, 65, 95, R_BLUE, 6, 4);
        OCel(39, 80, 20, 8, R_GRASS, 4);
        ORect(160, 24, 216, 90, CR(R_GOLD, 5));
        VGrad(165, 29, 211, 85, R_ORANGE, 6, 3);
        OCel(188, 50, 9, 9, R_GOLD, 7);
        OLine(170, 120, 150, 250, 3, CR(R_WOOD, 3)); OLine(200, 120, 220, 250, 3, CR(R_WOOD, 3));
      End;
    GP_WRIT :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_WOOD, 2));
        { rayonnages de livres }
        For Y := 0 To 4 Do
        Begin
          Rect(0, 20 + Y * 48, PORW - 1, 24 + Y * 48, CR(R_WOOD, 4));
          For X := 0 To 27 Do
            Rect(X * 8 + 1, 24 + Y * 48 - 30 - Hash(Who, X, Y) Mod 8, X * 8 + 6, 20 + Y * 48, CR(R_RED + (X + Y) Mod 4, 3 + X Mod 3));
        End;
      End;
    GP_MUS :
      Begin
        Rect(0, 0, PORW - 1, PORH - 1, CR(R_RED, 3));
        For K := 0 To 6 Do Rect(K * 34, 0, K * 34 + 6, PORH - 1, CR(R_RED, 2));
        Rect(0, 0, PORW - 1, 18, CR(R_GOLD, 5));
        { notes de musique }
        For K := 0 To 3 Do
        Begin
          X := 20 + K * 52; Y := 60 + (K Mod 2) * 30;
          OCel(X, Y, 7, 5, R_GOLD, 6);
          OLine(X + 6, Y, X + 6, Y - 28, 2, CR(R_GOLD, 6));
          OLine(X + 6, Y - 28, X + 16, Y - 22, 2, CR(R_GOLD, 6));
        End;
      End;
    GP_GEN :
      Begin
        VGrad(0, 0, PORW - 1, 140, R_ORANGE, 6, 3);
        Rect(0, 140, PORW - 1, PORH - 1, CR(R_GRASS, 3));
        { etendards et fumee }
        For K := 0 To 2 Do
        Begin
          X := 20 + K * 90;
          OLine(X, 160, X, 70, 2, CR(R_WOOD, 3));
          OQuad(X, 72, X + 34, 78, X + 30, 96, X, 92, CR(R_RED + K, 4));
        End;
        For K := 0 To 5 Do OCel(30 + K * 34, 150 - (K Mod 2) * 10, 18, 10, R_GRAY, 5);
      End;
    GP_ADM :
      Begin
        VGrad(0, 0, PORW - 1, 140, R_BLUE, 7, 5);
        VGrad(0, 140, PORW - 1, PORH - 1, R_OCEAN, 4, 2);
        { voiliers }
        For K := 0 To 1 Do
        Begin
          X := 20 + K * 140;
          OQuad(X, 140, X + 50, 140, X + 42, 152, X + 8, 152, CR(R_WOOD, 3));
          OTri(X + 24, 138, X + 24, 86, X + 48, 134, CR(R_WHITE, 7));
          OTri(X + 22, 138, X + 22, 96, X + 4, 134, CR(R_WHITE, 6));
        End;
      End;
  Else
    Begin
      { temple et rayons }
      VGrad(0, 0, PORW - 1, PORH - 1, R_GOLD, 7, 4);
      For K := 0 To 11 Do Line(112, 0, K * 20, PORH - 1, CR(R_GOLD, 7));
      For K := 0 To 3 Do ORect(10 + K * 58, 60, 26 + K * 58, 240, CR(R_WHITE, 6));
      OTri(0, 62, 224, 62, 112, 20, CR(R_WHITE, 5));
    End;
  End;
  RectT(0, 0, PORW - 1, 3, DarkT); RectT(0, PORH - 4, PORW - 1, PORH - 1, DarkT);
End;

Procedure ChGreat(Who : LongInt);
Var Ix, Ty, L, Hy, Cy, K, Rb, Fem : LongInt;
Begin
  Ix := (Who - 200) Mod 72; Ty := Ix Div 8; L := Ix Mod 8;
  Fem := Ord(GpFemale(Ix));
  Hy := FcY - FcRy * 6 Div 10;
  Cy := FcY + FcRy + 24;
  CartoonHead(Hash(Who, 5, 9) Mod 5, 9);
  Case Ty Of
    GP_SCI : Rb := R_PURPLE;
    GP_ENG : Rb := R_STEEL;
    GP_MERC : Rb := R_GREEN;
    GP_ART : Rb := R_ORANGE;
    GP_WRIT : Rb := R_WOOD;
    GP_MUS : Rb := R_BLACK;
    GP_GEN : Rb := R_RED;
    GP_ADM : Rb := R_BLUE;
  Else Rb := R_WHITE;
  End;
  If L <= 2 Then
  Begin
    { toge ou robe antique : drape en diagonale }
    Shoulders(Rb, 4, 70);
    OLine(FcX - 50, Cy + 6, FcX + 40, Cy + 70, 8, CR(R_WHITE, 6));
  End
  Else If L <= 5 Then
  Begin
    { pourpoint et collerette }
    Shoulders(Rb, 3, 74);
    For K := 0 To 6 Do OCel(FcX - 30 + K * 10, Cy - 2, 7, 5, R_WHITE, 7);
    For K := 0 To 3 Do Button(FcX, Cy + 24 + K * 18);
  End
  Else
  Begin
    { habit moderne : veste, chemise, cravate }
    Shoulders(Rb, 2, 74);
    OTri(FcX - 22, Cy - 4, FcX + 22, Cy - 4, FcX, Cy + 44, CR(R_WHITE, 7));
    OQuad(FcX - 4, Cy + 2, FcX + 4, Cy + 2, FcX + 7, Cy + 40, FcX - 7, Cy + 40, CR(R_RED, 3));
  End;
  { coiffure }
  If Fem <> 0 Then
  Begin
    HairCap(FcBrowR, FcBrowS, 30);
    For K := 0 To 3 Do Curl(FcX - FcRx - 4 + (K Mod 2) * (FcRx * 2 + 8), FcY + 20 + (K Div 2) * 22, 11, FcBrowR, FcBrowS);
  End
  Else If (L < 6) Or (Hash(Who, 7, 7) Mod 3 > 0) Then HairCap(FcBrowR, FcBrowS, -2 - 4 * (L Mod 3));
  If FcBeard <> 0 Then Beard(FcBrowR, FcBrowS, 20, 14 + L, 0);
  { attribut du metier }
  Case Ty Of
    GP_SCI :
      Begin
        { parchemin roule a la main et medaille }
        OCel(FcX + 60, Cy + 60, 10, 30, R_WHEAT, 6);
        OCel(FcX - 40, Cy + 40, 9, 9, R_GOLD, 6);
      End;
    GP_ENG :
      Begin
        If L >= 6 Then Dome(FcX, Hy + 6, FcRx + 6, 40, Hy, R_GOLD, 6)
        Else OCel(FcX + 54, Cy + 50, 14, 14, R_STEEL, 6);
        OLine(FcX - 66, Cy + 70, FcX - 30, Cy + 30, 3, CR(R_STEEL, 6));
      End;
    GP_MERC :
      Begin
        { chapeau de feutre et chaine d'or }
        OCel(FcX, Hy - 2, FcRx + 22, 10, R_BLACK + Ord(L > 4) * R_WOOD, 3);
        Dome(FcX, Hy - 4, FcRx - 4, 26, Hy - 4, R_BLACK + Ord(L > 4) * R_WOOD, 2);
        For K := 0 To 8 Do OCel(FcX - 32 + K * 8, Cy + 14 + AbsI(K - 4) * -2 + 8, 4, 4, R_GOLD, 6);
      End;
    GP_ART :
      Begin
        { beret et palette }
        OCel(FcX - 6, Hy - 4, FcRx + 6, 16, R_RED, 3);
        OCel(FcX + 56, Cy + 58, 26, 18, R_WOOD, 5);
        OCel(FcX + 46, Cy + 52, 5, 4, R_BLUE, 5); OCel(FcX + 60, Cy + 50, 5, 4, R_RED, 5); OCel(FcX + 70, Cy + 60, 5, 4, R_GOLD, 6);
      End;
    GP_WRIT :
      Begin
        { couronne de laurier (anciens) ou plume }
        If L <= 3 Then
          For K := 0 To 5 Do
          Begin
            Leaf(FcX - FcRx + K * 6, Hy + 6 - K * 2, 14, 5, 30, CR(R_GREEN, 4));
            Leaf(FcX + FcRx - K * 6, Hy + 6 - K * 2, 14, 5, 150, CR(R_GREEN, 4));
          End;
        OLine(FcX + 50, Cy + 80, FcX + 76, Cy + 10, 2, CR(R_WHITE, 7));
        OTri(FcX + 70, Cy + 14, FcX + 84, Cy - 4, FcX + 78, Cy + 22, CR(R_WHITE, 6));
      End;
    GP_MUS :
      Begin
        { noeud papillon ou jabot, baguette }
        OTri(FcX - 14, Cy + 4, FcX, Cy + 10, FcX - 14, Cy + 16, CR(R_WHITE, 7));
        OTri(FcX + 14, Cy + 4, FcX, Cy + 10, FcX + 14, Cy + 16, CR(R_WHITE, 7));
        OLine(FcX + 40, Cy + 70, FcX + 90, Cy + 20, 2, CR(R_WHITE, 7));
      End;
    GP_GEN :
      Begin
        Epaulette(FcX - 66, Cy + 18, -1); Epaulette(FcX + 66, Cy + 18, 1);
        If L <= 2 Then
        Begin
          Dome(FcX, Hy + 4, FcRx + 4, 44, Hy, R_GOLD, 5);
          For K := 0 To 6 Do OLine(FcX, Hy - 38, FcX - 30 + K * 10, Hy - 64 - (3 - AbsI(K - 3)) * 5, 4, CR(R_RED, 4));
        End
        Else If L <= 5 Then
        Begin
          If Fem <> 0 Then Dome(FcX, Hy + 6, FcRx + 4, 42, Hy, R_STEEL, 6)
          Else OTri(FcX - FcRx - 26, Hy + 4, FcX + FcRx + 26, Hy + 4, FcX, Hy - 30, CR(R_BLACK, 2));
        End
        Else
        Begin
          OCel(FcX, Hy - 2, FcRx + 10, 9, R_GREEN, 2);
          Dome(FcX, Hy - 2, FcRx, 24, Hy - 2, R_GREEN, 3);
          OCel(FcX, Hy - 12, 6, 5, R_GOLD, 6);
        End;
        For K := 0 To 2 Do OCel(FcX - 40 + K * 10, Cy + 40, 4, 4, R_GOLD + Ord(K = 1), 6);
      End;
    GP_ADM :
      Begin
        Epaulette(FcX - 66, Cy + 18, -1); Epaulette(FcX + 66, Cy + 18, 1);
        If L <= 5 Then OTri(FcX - FcRx - 28, Hy + 4, FcX + FcRx + 28, Hy + 4, FcX, Hy - 34, CR(R_BLUE, 1))
        Else
        Begin
          OCel(FcX, Hy - 2, FcRx + 10, 9, R_BLUE, 1);
          Dome(FcX, Hy - 2, FcRx, 24, Hy - 2, R_WHITE, 7);
        End;
        OLine(FcX - FcRx - 20, Hy + 2, FcX + FcRx + 20, Hy + 2, 2, CR(R_GOLD, 6));
        For K := 0 To 4 Do OLine(FcX - 24, Cy + 30 + K * 12, FcX + 24, Cy + 30 + K * 12, 2, CR(R_GOLD, 6));
      End;
  Else
    Begin
      { capuche et aureole }
      OCel(FcX, Hy - 20, FcRx + 18, 12, R_GOLD, 7);
      OCel(FcX, Hy - 20, FcRx + 10, 7, R_GOLD, 5);
      Shoulders(R_WOOD, 3, 72);
      Sparkle(FcX - 70, Hy - 10, 8, CR(R_GOLD, 7)); Sparkle(FcX + 72, Hy, 6, CR(R_GOLD, 7));
    End;
  End;
End;
Procedure DrawPorBg(Who : LongInt);
Begin
  OL := 2;
  Case Who Of
    0 : BgRome;
    1 : BgEgypt;
    2 : BgGreece;
    3 : BgFrance;
    4 : BgGermany;
    5 : BgEngland;
    6 : BgRussia;
    7 : BgChina;
    8 : BgJapan;
    9 : BgIndia;
    10 : BgMongol;
    11 : BgUSA;
    12 : BgArabia;
    13 : BgBabylon;
    14 : BgSpain;
  Else If Who >= 200 Then BgGreat(Who) Else BgEnvoy(Who);
  End;
  { vignette : bords assombris }
  RectT(0, 0, PORW - 1, 3, DarkT); RectT(0, PORH - 4, PORW - 1, PORH - 1, DarkT);
  RectT(0, 4, 3, PORH - 5, DarkT); RectT(PORW - 4, 4, PORW - 1, PORH - 5, DarkT);
End;

Procedure DrawPorCh(Who : LongInt);
Begin
  OL := 2;
  Case Who Of
    0 : ChRome;
    1 : ChEgypt;
    2 : ChGreece;
    3 : ChFrance;
    4 : ChGermany;
    5 : ChEngland;
    6 : ChRussia;
    7 : ChChina;
    8 : ChJapan;
    9 : ChIndia;
    10 : ChMongol;
    11 : ChUSA;
    12 : ChArabia;
    13 : ChBabylon;
    14 : ChSpain;
  Else If Who >= 200 Then ChGreat(Who) Else ChEnvoy(Who);
  End;
End;

{ rend la case du cache qui contient ce portrait (le dessine au besoin) }
Function PorSlot(Who : LongInt) : LongInt;
Var K, B : LongInt;
Begin
  If PsInit = 0 Then
  Begin
    For K := 0 To NPSLOT - 1 Do Begin PsWho[K] := -1; PsAge[K] := 0; PsBg[K] := Nil; PsCh[K] := Nil; End;
    PsInit := 1;
  End;
  Inc(PsClock);
  For K := 0 To NPSLOT - 1 Do
    If PsWho[K] = Who Then
    Begin
      PsAge[K] := PsClock;
      PorSlot := K;
      Exit;
    End;
  B := 0;
  For K := 1 To NPSLOT - 1 Do
    If PsAge[K] < PsAge[B] Then B := K;
  If PsBg[B] = Nil Then PsBg[B] := MemGet(PORW * PORH);
  If PsCh[B] = Nil Then PsCh[B] := MemGet(PORW * PORH);
  PsWho[B] := Who; PsAge[B] := PsClock;
  PorSlot := B;
  If (PsBg[B] = Nil) Or (PsCh[B] = Nil) Then Exit;
  PushTarget;
  FaceParams(Who);
  Target(PsBg[B], PORW, PORH, 0);
  Rect(0, 0, PORW - 1, PORH - 1, CR(R_GRAY, 3));
  DrawPorBg(Who);
  Target(PsCh[B], PORW, PORH, 0);
  FillChar(PsCh[B]^[0], PORW * PORH, 0);
  DrawPorCh(Who);
  PopTarget;
End;

{ petites animations du decor (flammes, petales, etoiles) }
Var PfX, PfY : LongInt;

Procedure Flame(Fx, Fy : LongInt);
Var F : LongInt;
Begin
  F := (Tick + Fx * 3) Mod 6;
  OL := 1;
  OOval(PfX + Fx, PfY + Fy - 4 - F Div 3, 3, 5 + (F Mod 3), CR(R_ORANGE, 6));
  Oval(PfX + Fx, PfY + Fy - 3, 1, 3, CR(R_GOLD, 7));
  OL := 2;
End;

Procedure PorBgAnim(Who, X, Y : LongInt);
Var K, F, Px, Py : LongInt;
Begin
  PfX := X; PfY := Y;
  Case Who Of
    6 : Begin Flame(10, 166); Flame(30, 166); End;
    8 :
      For K := 0 To 3 Do
      Begin
        F := (Tick + K * 37) Mod 150;
        Px := X + 10 + (K * 53 + F) Mod 200 + 6 * ISin(F * 20) Div 16384;
        Py := Y + 30 + F * 3 Div 2;
        If Py < Y + PORH - 4 Then
        Begin
          Disc(Px, Py, 2, CR(R_PINK, 6)); Pix(Px + 1, Py - 1, CR(R_WHITE, 7));
        End;
      End;
    12 :
      Begin
        Flame(176, 56);
        For K := 0 To 5 Do
          If ((Tick Div 8 + K * 3) Mod 7) = 0 Then
            Sparkle(X + 42 + Hash(K, 9, 1) Mod 140, Y + 20 + Hash(K, 9, 2) Mod 130, 2, CR(R_WHITE, 7));
      End;
    1 :
      Begin
        F := (Tick Div 4) Mod 16;
        If F < 5 Then Sparkle(X + 60, Y + 30, F + 2, CR(R_WHITE, 7));
      End;
    7 :
      Begin
        F := 2 * ISin(Tick * 12) Div 16384;
        Line(X + 44 + F, Y + 62, X + 44 + F, Y + 70, CR(R_RED, 5));
        Line(X + 180 - F, Y + 62, X + 180 - F, Y + 70, CR(R_RED, 5));
      End;
    14 :
      Begin
        F := (Tick Div 6) Mod 12;
        If F < 6 Then RectT(X + 84, Y + 52, X + 140, Y + 118, LightT);
      End;
  End;
  If Who >= 100 Then
    If CSType[(Who - 100) Mod NCSN] = CS_RELIG Then Begin Flame(26, 150); Flame(196, 150); End;
End;

{ dessine le portrait anime en (X, Y) dans la cible courante ; Talk : le
  dirigeant parle ; Shake : tremblement (colere) }
Procedure DrawPortrait(X, Y, Who, Mood, Talk : LongInt);
Var Sl, R, A, Sy, Br, Dx, J, V, Xa, Xb : LongInt; Sp, Cp : PBA;
Begin
  Sl := PorSlot(Who);
  Sp := PsBg[Sl]; Cp := PsCh[Sl];
  If (Sp = Nil) Or (Cp = Nil) Then Exit;
  FaceParams(Who);
  PushTarget;
  If (PorClipH <= 0) Or (PorClipH > PORH) Then PorClipH := PORH;
  SetClip(X, Y, X + PORW - 1, Y + PorClipH - 1);
  Xa := MaxI(X, ClX1); Xb := MinI(X + PORW - 1, ClX2);
  If Xb < Xa Then Begin PopTarget; Exit; End;
  { respiration ; tremblement de colere }
  Case (Tick Div 10) Mod 4 Of
    0 : Br := 0;
    1, 3 : Br := 1;
  Else Br := 2;
  End;
  Dx := 0;
  If (Mood = MO_ANGRY) And (Talk <> 0) Then Dx := ((Tick Div 2) Mod 3) - 1;
  For R := 0 To PORH - 1 Do
  Begin
    Sy := Y + R;
    If (Sy < ClY1) Or (Sy > ClY2) Then Continue;
    A := RowA(Sy);
    Move(Sp^[R * PORW + Xa - X], TgtP^[A + Xa], Xb - Xa + 1);
  End;
  PorBgAnim(Who, X, Y);
  For R := 0 To PORH - 1 - Br Do
  Begin
    Sy := Y + R + Br;
    If (Sy < ClY1) Or (Sy > ClY2) Then Continue;
    A := RowA(Sy);
    For J := 0 To PORW - 1 Do
    Begin
      V := Cp^[R * PORW + J];
      If V <> 0 Then
        If (X + J + Dx >= Xa) And (X + J + Dx <= Xb) Then TgtP^[A + X + J + Dx] := V;
    End;
  End;
  AnOx := X; AnOy := Y;
  OL := 2;
  FaceAnim(Mood, Talk, Dx, Br);
  PopTarget;
End;


{ ---- nouvelle partie ---- }

Function NewMaxOpp : LongInt;
Begin
  NewMaxOpp := MinI(NCIV - 1, SizeCiv[NewSel[1]] + 2) - 1;
End;

Procedure DrawNewGame;
Var K, Y, Cv, X2 : LongInt; S : String; Lbl : Array[0..5] Of String[20];
Begin
  DlgFrame('Nouvelle partie d''Imperium', 520, 380);
  Lbl[0] := 'Civilisation'; Lbl[1] := 'Taille de la carte'; Lbl[2] := 'Type de monde';
  Lbl[3] := 'Difficult'#130; Lbl[4] := 'Vitesse'; Lbl[5] := 'Adversaires';
  NewSel[5] := Clamp(NewSel[5], 1, NewMaxOpp);
  For K := 0 To 5 Do
  Begin
    Y := 32 + K * 30;
    DTx(12, Y + 3, Lbl[K], C_TEXT);
    Case K Of
      0 : If NewSel[0] = 0 Then S := 'Au hasard' Else S := CivName[NewSel[0] - 1] + ' (' + CivLeader[NewSel[0] - 1] + ')';
      1 : S := SizeName[NewSel[1]] + ' (' + IStr(SizeW[NewSel[1]]) + ' x ' + IStr(SizeH[NewSel[1]]) + ')';
      2 : S := WorldName[NewSel[2]];
      3 : S := DiffName[NewSel[3]];
      4 : S := SpeedName[NewSel[4]] + ' (' + IStr(SpeedTurns[NewSel[4]]) + ' tours)';
    Else S := IStr(NewSel[5]) + ' civilisation(s), ' + IStr(SizeCS[NewSel[1]]) + ' cit'#130's-'#144'tats';
    End;
    DBtn(168, Y, 192, Y + 21, '<', B_DEC + K, True);
    Sunken(198, Y + 1, 478, Y + 20, C_WHITE);
    DTx(204, Y + 3, Fit(S, 34), C_TEXT);
    DBtn(484, Y, 508, Y + 21, '>', B_INC + K, True);
  End;
  { la civilisation choisie : banniere et capacite }
  Y := 218;
  Sunken(12, Y, 508, Y + 92, C_PAPER);
  If NewSel[0] > 0 Then
  Begin
    Cv := NewSel[0] - 1;
    SetTeam(63 - 1, CivC1[Cv], CivC2[Cv]);
    { petite banniere aux couleurs de la civilisation }
    Rect(DlgX + 22, DlgY + Y + 10, DlgX + 24, DlgY + Y + 84, Col(R_WOOD, 3));
    Rect(DlgX + 25, DlgY + Y + 12, DlgX + 70, DlgY + Y + 46, TeamT[62, Col(R_TEAM1, 4)]);
    Rect(DlgX + 25, DlgY + Y + 26, DlgX + 70, DlgY + Y + 32, TeamT[62, Col(R_TEAM2, 6)]);
    Disc(DlgX + 47, DlgY + Y + 29, 7, TeamT[62, Col(R_TEAM2, 6)]);
    Disc(DlgX + 47, DlgY + Y + 29, 4, TeamT[62, Col(R_TEAM1, 4)]);
    X2 := 84;
    DTxB(X2, Y + 6, CivName[Cv] + ' - ' + CivLeader[Cv], C_TITLE);
    DTx(X2, Y + 26, CivAbil[Cv], C_TEXT);
    K := Wrap(X2, Y + 44, (500 - X2) Div 8, 3, CivAbilT[Cv], C_TEXT);
  End
  Else
  Begin
    DTxB(24, Y + 6, 'Civilisation tir'#130'e au sort', C_TITLE);
    K := Wrap(24, Y + 28, 58, 4, 'Quinze peuples de l''histoire, chacun avec sa capacit'#130' propre, ses couleurs, ses noms de villes et sa personnalit'#130' (agressivit'#130', expansion, science, merveilles).', C_DIM);
  End;
  DTx(12, DlgH - 54, 'Imperium : jeu original de strat'#130'gie 4X au tour par tour.', C_DIM);
  DBtn(DlgW - 230, DlgH - 32, DlgW - 122, DlgH - 10, '~Commencer', B_OK, True);
  DBtn(DlgW - 114, DlgH - 32, DlgW - 12, DlgH - 10, 'Annuler', B_CANCEL, True);
End;

{ ---- ecran de la ville ---- }

Var
  ChN : LongInt;
  ChK, ChI : Array[0..159] Of LongInt;

Procedure BuildChoices(Cn : LongInt);
Var Ty, B : LongInt;
Begin
  ChN := 0;
  For Ty := 0 To NUT - 1 Do
    If CanBuildUnit(Cn, Ty) And (ChN < 150) Then
    Begin
      ChK[ChN] := BK_UNIT; ChI[ChN] := Ty; Inc(ChN);
    End;
  For B := 0 To NBLD - 1 Do
    If CanBuildBld(Cn, B) And (ChN < 156) Then
    Begin
      ChK[ChN] := BK_BLD; ChI[ChN] := B; Inc(ChN);
    End;
  ChK[ChN] := BK_WEALTH; ChI[ChN] := 0; Inc(ChN);
  ChK[ChN] := BK_SCIENCE; ChI[ChN] := 0; Inc(ChN);
End;

Function TerColor(I : LongInt) : LongInt;
Var C : LongInt;
Begin
  Case T^[I].Ter Of
    T_OCEAN : C := Col(R_OCEAN, 3);
    T_COAST, T_LAKE : C := Col(R_COAST, 4);
    T_GRASS : C := Col(R_GRASS, 4);
    T_PLAINS : C := Col(R_PLAINS, 4);
    T_DESERT : C := Col(R_SAND, 5);
    T_TUNDRA : C := Col(R_TUNDRA, 4);
  Else C := Col(R_WHITE, 6);
  End;
  If T^[I].Feat = F_FOREST Then C := Col(R_FOLI, 3);
  If T^[I].Feat = F_JUNGLE Then C := Col(R_JUNGLE, 3);
  If T^[I].Feat = F_MARSH Then C := Col(R_JUNGLE, 4);
  If T^[I].Elev = E_HILL Then C := ShadeT[2, C];
  If T^[I].Elev = E_MOUNT Then C := Col(R_ROCK, 4);
  If T^[I].Feat = F_ICE Then C := Col(R_CYAN, 6);
  TerColor := C;
End;

Procedure SmallHex(Cx, Cy, R, C : LongInt);
Var W : LongInt;
Begin
  W := R * 866 Div 1000;
  Tri2(Cx - W, Cy - R Div 2, Cx + W, Cy - R Div 2, Cx, Cy - R, C);
  Rect(Cx - W, Cy - R Div 2, Cx + W, Cy + R Div 2, C);
  Tri2(Cx - W, Cy + R Div 2, Cx + W, Cy + R Div 2, Cx, Cy + R, C);
End;

{ position relative (points) de la case J par rapport a la case I }
Procedure RelPos(I, J, Hw, Rs : LongInt; Var Dx, Dy : LongInt);
Var X1, X2, Y1, Y2 : LongInt;
Begin
  X1 := TX(I) * 2 + (TY(I) And 1); X2 := TX(J) * 2 + (TY(J) And 1);
  Y1 := TY(I); Y2 := TY(J);
  Dx := X2 - X1;
  If Dx > MapW Then Dx := Dx - MapW * 2;
  If Dx < -MapW Then Dx := Dx + MapW * 2;
  Dx := Dx * Hw Div 2; Dy := (Y2 - Y1) * Rs;
End;

Procedure ToggleWork(Cn, K : LongInt);
Var J : LongInt;
Begin
  J := RingTile(C^[Cn].Pos, K);
  If (J < 0) Or (K = 0) Or (T^[J].City <> Cn) Then Exit;
  If TileWorked(Cn, K) Then
  Begin
    If K < 32 Then C^[Cn].Worked[0] := C^[Cn].Worked[0] And Not (1 Shl K)
    Else C^[Cn].Worked[1] := C^[Cn].Worked[1] And Not (1 Shl (K - 32));
    T^[J].Work := -1;
    Dec(C^[Cn].NWork); Inc(C^[Cn].Spec);
  End
  Else If (C^[Cn].Spec > 0) And (T^[J].Work < 0) Then
  Begin
    If K < 32 Then C^[Cn].Worked[0] := C^[Cn].Worked[0] Or (1 Shl K)
    Else C^[Cn].Worked[1] := C^[Cn].Worked[1] Or (1 Shl (K - 32));
    T^[J].Work := Cn;
    Inc(C^[Cn].NWork); Dec(C^[Cn].Spec);
  End
  Else Status('Tous les habitants travaillent : lib'#130'rez d''abord une case.');
  CityYields(Cn);
  PlaySnd(SN_CLICK);
End;

Procedure DrawCity;
Var Cn, K, J, Dx, Dy, Cx, Cy, X, Y, F, Pr, G, Sc, Cu, Fa, N, Need, Tn, Nr, Rows, Cst, Lx, Bc, Col2 : LongInt;
  S : String;
Const
  FocusName : Array[0..4] Of String[12] = (#144'quilibre', 'Nourriture', 'Production', 'Or', 'Science');
Begin
  Cn := DlgArg;
  If (Cn < 0) Or (C^[Cn].Alive = 0) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  S := C^[Cn].Name + ' - ' + IStr(C^[Cn].Pop) + ' habitant';
  If C^[Cn].Pop > 1 Then S := S + 's';
  If (C^[Cn].Flags And CF_CAPITAL) <> 0 Then S := S + ' (capitale)';
  If (C^[Cn].Flags And CF_PUPPET) <> 0 Then S := S + ' (marionnette)';
  DlgFrame(S, 624, 404);
  { carte des cases de la ville }
  Sunken(8, 28, 207, 177, Col(R_OCEAN, 2));
  Cx := DlgX + 108; Cy := DlgY + 102;
  SetClip(DlgX + 8, DlgY + 28, DlgX + 207, DlgY + 177);
  For K := 0 To 36 Do
  Begin
    J := RingTile(C^[Cn].Pos, K);
    CityTiles[K] := J;
    If J < 0 Then Continue;
    RelPos(C^[Cn].Pos, J, 26, 20, Dx, Dy);
    X := Cx + Dx; Y := Cy + Dy;
    If Not Explored(HumanP, J) Then
    Begin
      SmallHex(X, Y, 14, C_CLOUD2);
      Continue;
    End;
    Bc := TerColor(J);
    If T^[J].City <> Cn Then Bc := FogT[Bc];
    SmallHex(X, Y, 15, C_BLACK);
    SmallHex(X, Y, 14, Bc);
    If K = 0 Then
    Begin
      Rect(X - 6, Y - 5, X + 6, Y + 3, Col(R_ROOF, 4)); Tri2(X - 8, Y - 5, X + 8, Y - 5, X, Y - 11, Col(R_ROOF, 2));
    End
    Else If TileWorked(Cn, K) Then
    Begin
      { habitant au travail }
      Disc(X, Y - 6, 3, Col(R_SKIN, 5)); Rect(X - 3, Y - 3, X + 3, Y + 2, TeamT[C^[Cn].Own, Col(R_TEAM1, 4)]);
    End;
    TileYield(J, C^[Cn].Own, F, Pr, G, Sc, Cu, Fa);
    For N := 0 To MinI(F, 4) - 1 Do Rect(X - 9 + N * 3, Y + 5, X - 8 + N * 3, Y + 6, Col(R_GREEN, 6));
    For N := 0 To MinI(Pr, 4) - 1 Do Rect(X - 9 + N * 3, Y + 8, X - 8 + N * 3, Y + 9, Col(R_ORANGE, 6));
    For N := 0 To MinI(G, 4) - 1 Do Rect(X + 2 + N * 3, Y + 5, X + 3 + N * 3, Y + 6, Col(R_GOLD, 7));
    If (T^[J].Res > 0) And ((ResTech[T^[J].Res] < 0) Or HasTech(HumanP, ResTech[T^[J].Res])) Then
      Disc(X + 7, Y - 5, 2, Col(R_PINK, 6));
    If (K > 0) And (T^[J].City = Cn) Then BtAdd(X - 10 - DlgX, Y - 10 - DlgY, X + 10 - DlgX, Y + 10 - DlgY, B_TILE + K);
  End;
  NoClip;
  { rendements }
  Y := 184;
  CityYields(Cn);
  IcoFood(DlgX + 10, DlgY + Y + 2);
  Need := FoodNeed(Cn);
  S := 'Nourriture ' + SStr(C^[Cn].YF);
  If C^[Cn].YF > 0 Then S := S + ' (' + IStr(CeilDiv(Need - C^[Cn].Food, C^[Cn].YF)) + ' t.)'
  Else If C^[Cn].YF < 0 Then S := S + ' (famine)';
  DTx(26, Y, S, C_TEXT);
  Gauge(DlgX + 26, DlgY + Y + 16, DlgX + 200, DlgY + Y + 19, C^[Cn].Food, Need, C_FOOD);
  Y := Y + 22;
  IcoProd(DlgX + 10, DlgY + Y + 2); DTx(26, Y, 'Production ' + IStr(C^[Cn].YP), C_TEXT); Y := Y + 17;
  IcoGold(DlgX + 10, DlgY + Y + 2); DTx(26, Y, 'Or ' + SStr(C^[Cn].YG), C_TEXT);
  IcoSci(DlgX + 106, DlgY + Y + 2); DTx(122, Y, 'Sc. ' + IStr(C^[Cn].YS), C_TEXT); Y := Y + 17;
  IcoCult(DlgX + 10, DlgY + Y + 2); DTx(26, Y, 'Culture ' + IStr(C^[Cn].YC), C_TEXT);
  IcoStr(DlgX + 106, DlgY + Y + 2); DTx(122, Y, 'D'#130'f. ' + IStr(CityStrength(Cn)), C_TEXT); Y := Y + 17;
  DTx(10, Y, 'Sp'#130'c. ' + IStr(C^[Cn].Spec) + '  PV ' + IStr(C^[Cn].HP) + '/' + IStr(CityMaxHP(Cn)), C_DIM);
  Y := Y + 18;
  DBtn(8, Y, 207, Y + 20, 'Orientation : ' + FocusName[C^[Cn].Focus Mod 5], B_FOCUS, (C^[Cn].Flags And CF_PUPPET) = 0);
  { batiments }
  Y := Y + 26;
  Sunken(8, Y, 207, DlgH - 10, C_PAPER);
  N := 0;
  For K := 0 To NBLD - 1 Do
    If C^[Cn].B[K] <> 0 Then
    Begin
      Lx := 11 + (N Mod 2) * 99; J := Y + 3 + (N Div 2) * 10;
      If J + 8 > DlgH - 12 Then Break;
      If K >= B_FIRSTWONDER Then Col2 := C_CULT Else Col2 := C_TEXT;
      Text8(DlgX + Lx, DlgY + J, Fit(BName[K], 13), Col2);
      Inc(N);
    End;
  If N = 0 Then Text8(DlgX + 12, DlgY + Y + 4, 'Aucun b'#131'timent', C_DIM);
  { production en cours }
  X := 216;
  Sunken(X, 28, DlgW - 10, 92, C_PAPER);
  If C^[Cn].BuildK = BK_NONE Then
  Begin
    DTxB(X + 6, 32, 'Rien en production', C_RED);
    DTx(X + 6, 52, 'Choisissez dans la liste ci-dessous.', C_DIM);
  End
  Else
  Begin
    S := BuildName(C^[Cn].BuildK, C^[Cn].BuildI);
    DTxB(X + 6, 32, Fit(S, 30), C_TITLE);
    If C^[Cn].BuildK In [BK_UNIT, BK_BLD] Then
    Begin
      Cst := BuildCost(Cn, C^[Cn].BuildK, C^[Cn].BuildI);
      Gauge(DlgX + X + 6, DlgY + 52, DlgX + X + 250, DlgY + 59, C^[Cn].Prod, Cst, C_PROD);
      DTx(X + 6, 64, IStr(C^[Cn].Prod) + '/' + IStr(Cst) + ' - ' + IStr(BuildTurns(Cn)) + ' tour(s)', C_TEXT);
      Cst := BuyCost(Cn);
      If Cst > 0 Then
        DBtn(DlgW - 150, 34, DlgW - 16, 56, 'Acheter ' + IStr(Cst), B_BUY, Pl[HumanP].Gold >= Cst);
    End
    Else DTx(X + 6, 52, 'La production est convertie.', C_DIM);
  End;
  { file d'attente }
  S := '';
  For K := 0 To 3 Do
    If C^[Cn].QK[K] <> 0 Then
    Begin
      Lx := X + 6 + K * 96;
      Text8(DlgX + Lx, DlgY + 80, Fit(IStr(K + 1) + '.' + BuildName(C^[Cn].QK[K], C^[Cn].QI[K]), 13), C_DIM);
      BtAdd(Lx, 78, Lx + 92, 89, B_QUEUE + K);
    End;
  { liste des choix }
  BuildChoices(Cn);
  Rows := (DlgH - 36 - 100) Div 16;
  DlgTop := Clamp(DlgTop, 0, MaxI(0, ChN - Rows));
  Sunken(X, 100, DlgW - 30, 100 + Rows * 16, C_WHITE);
  For Nr := 0 To Rows - 1 Do
  Begin
    K := DlgTop + Nr;
    If K >= ChN Then Break;
    Y := 100 + Nr * 16;
    If (ChK[K] = C^[Cn].BuildK) And (ChI[K] = C^[Cn].BuildI) Then
      Rect(DlgX + X, DlgY + Y, DlgX + DlgW - 30, DlgY + Y + 15, C_SEL);
    S := BuildName(ChK[K], ChI[K]);
    If ChK[K] = BK_UNIT Then
    Begin
      Col2 := C_TEXT;
      If UStr[ChI[K]] > 0 Then S := S + ' (' + IStr(UStr[ChI[K]]) + ')';
    End
    Else If (ChK[K] = BK_BLD) And (ChI[K] >= B_FIRSTWONDER) Then Col2 := C_CULT
    Else If ChK[K] = BK_BLD Then Col2 := C_TITLE
    Else Col2 := C_DIM;
    DTx(X + 4, Y, Fit(S, 30), Col2);
    If ChK[K] In [BK_UNIT, BK_BLD] Then
    Begin
      Cst := BuildCost(Cn, ChK[K], ChI[K]);
      If C^[Cn].YP > 0 Then Tn := MaxI(1, CeilDiv(Cst, C^[Cn].YP)) Else Tn := 999;
      DTxR(DlgW - 34, Y, IStr(Cst) + ' ' + IStr(Tn) + 't', C_DIM);
    End;
    BtAdd(X, Y, DlgW - 30, Y + 15, B_LIST + K);
  End;
  DBtn(DlgW - 27, 100, DlgW - 10, 120, #24, B_UP, DlgTop > 0);
  DBtn(DlgW - 27, 100 + Rows * 16 - 20, DlgW - 10, 100 + Rows * 16, #25, B_DOWN, DlgTop + Rows < ChN);
  { boutons du bas }
  DBtn(X, DlgH - 32, X + 120, DlgH - 10, '< Pr'#130'c'#130'dente', B_PREV, True);
  DBtn(X + 126, DlgH - 32, X + 246, DlgH - 10, 'Suivante >', B_NEXT, True);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ville suivante / precedente du joueur }
Function CityStep(Cn, D : LongInt) : LongInt;
Var N, K : LongInt;
Begin
  CityStep := Cn;
  K := Cn;
  For N := 1 To NC Do
  Begin
    K := K + D;
    If K >= NC Then K := 0;
    If K < 0 Then K := NC - 1;
    If (C^[K].Alive <> 0) And (C^[K].Own = HumanP) Then
    Begin
      CityStep := K;
      Exit;
    End;
  End;
End;

Procedure BuyNow(Cn : LongInt);
Var Cst : LongInt;
Begin
  Cst := BuyCost(Cn);
  If (Cst <= 0) Or (Pl[HumanP].Gold < Cst) Then
  Begin
    PlaySnd(SN_ERR);
    Exit;
  End;
  Dec(Pl[HumanP].Gold, Cst);
  C^[Cn].Prod := BuildCost(Cn, C^[Cn].BuildK, C^[Cn].BuildI);
  CompleteBuild(Cn);
  NextInQueue(Cn);
  PlaySnd(SN_COIN);
  BgDirty := True;
End;

{ ---- arbre des technologies ---- }

Const
  TBW = 122; TBH = 26; TCP = 140; TRP = 31;

Var
  TechMaxCol : LongInt;

Function TechUnlocks(K : LongInt) : String;
Var S : String; J : LongInt;
Begin
  S := '';
  For J := 0 To NUT - 1 Do
    If (UTech[J] = K) And (UCiv[J] < 0) And (Length(S) < 200) Then S := S + UName[J] + ', ';
  For J := 0 To NBLD - 1 Do
    If (BTech[J] = K) And (BCiv[J] < 0) And (Length(S) < 200) Then S := S + BName[J] + ', ';
  For J := 1 To NIMP - 1 Do
    If (ImpTech[J] = K) And (Length(S) < 200) Then S := S + ImpName[J] + ', ';
  For J := 1 To NRES - 1 Do
    If (ResTech[J] = K) And (Length(S) < 200) Then S := S + ResName[J] + ' (ressource), ';
  If K = TK_WHEL Then S := S + 'routes, ';
  If K = TK_CHFE Then S := S + 'voies ferr'#130'es, ';
  If Length(S) > 2 Then S := Copy(S, 1, Length(S) - 2) Else S := 'Progr'#138's de la science.';
  TechUnlocks := S;
End;

Procedure TechBoxPos(K : LongInt; Var X, Y : LongInt);
Begin
  X := 10 + (TechCol[K] - TechScroll) * TCP;
  Y := 48 + TechRow[K] * TRP;
End;

Procedure DrawTech;
Var K, X, Y, X2, Y2, Pp, P, Bc, Tc, Cst, Hv, J, Cols, MaxRow, E, Le, Sr : LongInt; S : String;
Begin
  P := HumanP;
  If P >= 0 Then Sr := SciRate(P) Else Sr := 0;
  DlgFrame('Technologies', 624, 404);
  TechMaxCol := 0; MaxRow := 0;
  For K := 0 To NTECH - 1 Do
  Begin
    TechMaxCol := MaxI(TechMaxCol, TechCol[K]); MaxRow := MaxI(MaxRow, TechRow[K]);
  End;
  Cols := (DlgW - 20) Div TCP;
  TechScroll := Clamp(TechScroll, 0, MaxI(0, TechMaxCol + 1 - Cols));
  Sunken(6, 26, DlgW - 8, DlgH - 76, C_PAPER);
  SetClip(DlgX + 6, DlgY + 26, DlgX + DlgW - 8, DlgY + DlgH - 76);
  { eres en tete des colonnes }
  Le := -1;
  For J := TechScroll To TechMaxCol Do
  Begin
    E := 99;
    For K := 0 To NTECH - 1 Do
      If TechCol[K] = J Then E := MinI(E, TechEra[K]);
    If (E <> Le) And (E < 8) Then
    Begin
      X := 10 + (J - TechScroll) * TCP;
      Rect(DlgX + X - 4, DlgY + 27, DlgX + X - 4, DlgY + DlgH - 77, C_LGRAY);
      DTx(X, 29, EraName[E], C_TITLE);
      Le := E;
    End;
  End;
  { liens vers les prealables }
  For K := 0 To NTECH - 1 Do
  Begin
    TechBoxPos(K, X, Y);
    For J := 0 To 2 Do
    Begin
      If J = 0 Then Pp := TPre1[K] Else If J = 1 Then Pp := TPre2[K] Else Pp := TPre3[K];
      If Pp < 0 Then Continue;
      TechBoxPos(Pp, X2, Y2);
      If HasTech(P, Pp) Then Tc := C_BLACK Else Tc := C_DGRAY;
      Line(DlgX + X2 + TBW, DlgY + Y2 + TBH Div 2, DlgX + X - 8, DlgY + Y + TBH Div 2, Tc);
      Rect(DlgX + X - 8, DlgY + Y + TBH Div 2, DlgX + X, DlgY + Y + TBH Div 2, Tc);
    End;
  End;
  { cases }
  Hv := -1;
  For K := 0 To NTECH - 1 Do
  Begin
    TechBoxPos(K, X, Y);
    If (X + TBW < 0) Or (X > DlgW) Then Continue;
    If HasTech(P, K) Then Begin Bc := Col(R_GREEN, 5); Tc := C_BLACK; End
    Else If K = Pl[P].CurTech Then Begin Bc := C_TITLE; Tc := C_WHITE; End
    Else If TechAvail(P, K) Then Begin Bc := C_WHITE; Tc := C_TEXT; End
    Else Begin Bc := C_LGRAY; Tc := C_DIM; End;
    Rect(DlgX + X, DlgY + Y, DlgX + X + TBW, DlgY + Y + TBH, Bc);
    Frame2(DlgX + X, DlgY + Y, DlgX + X + TBW, DlgY + Y + TBH, C_BLACK);
    If K = TechGoal Then Frame2(DlgX + X - 2, DlgY + Y - 2, DlgX + X + TBW + 2, DlgY + Y + TBH + 2, C_RED);
    Text8(DlgX + X + 4, DlgY + Y + 3, Fit(TechName[K], 16), Tc);
    If Not HasTech(P, K) Then
    Begin
      Cst := TechCost(P, K);
      If Sr > 0 Then J := MaxI(1, CeilDiv(Cst - TechProg^[P * NTECH + K], Sr)) Else J := 999;
      Text8(DlgX + X + 4, DlgY + Y + 14, IStr(Cst) + ' (' + IStr(J) + ' t.)', Tc);
      If TechProg^[P * NTECH + K] > 0 Then
        Rect(DlgX + X + 1, DlgY + Y + TBH - 2, DlgX + X + 1 + (TBW - 2) * MinI(Cst, TechProg^[P * NTECH + K]) Div MaxI(1, Cst), DlgY + Y + TBH - 1, C_SCI);
    End
    Else Text8(DlgX + X + 4, DlgY + Y + 14, 'connue', Tc);
    If (MsX >= DlgX + X) And (MsX <= DlgX + X + TBW) And (MsY >= DlgY + Y) And (MsY <= DlgY + Y + TBH) Then Hv := K;
    If (Y + TBH < DlgH - 76) Then BtAdd(X, Y, X + TBW, Y + TBH, B_LIST + K);
  End;
  NoClip;
  { description }
  If Hv < 0 Then Hv := Pl[P].CurTech;
  If Hv < 0 Then Hv := TechGoal;
  If Hv >= 0 Then
  Begin
    DTxB(10, DlgH - 70, TechName[Hv] + ' (' + EraName[TechEra[Hv]] + ')', C_TITLE);
    J := Wrap(10, DlgH - 54, (DlgW - 240) Div 8, 2, 'D'#130'bloque : ' + TechUnlocks(Hv), C_TEXT);
  End
  Else DTx(10, DlgH - 70, 'Cliquez sur une technologie : recherche, ou but '#133' atteindre.', C_DIM);
  DBtn(DlgW - 226, DlgH - 32, DlgW - 196, DlgH - 10, '<', B_LEFT, TechScroll > 0);
  DBtn(DlgW - 190, DlgH - 32, DlgW - 160, DlgH - 10, '>', B_RIGHT, TechScroll + Cols <= TechMaxCol);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

Procedure PickTech(K : LongInt);
Var P, N : LongInt;
Begin
  P := HumanP;
  If HasTech(P, K) Then Exit;
  If TechAvail(P, K) Then
  Begin
    Pl[P].CurTech := K;
    If TechGoal = K Then TechGoal := -1;
  End
  Else
  Begin
    TechGoal := K;
    N := TechToward(P, K);
    If N >= 0 Then Pl[P].CurTech := N;
  End;
  EvTech := 0;
  PlaySnd(SN_CLICK);
End;

{ ---- petites boites ---- }

Procedure DrawCapture;
Var Cn, Y : LongInt; Orig : Boolean;
Begin
  Cn := CapturePend;
  If (Cn < 0) Or (C^[Cn].Alive = 0) Then
  Begin
    DlgK := DK_NONE; CapturePend := -1;
    Exit;
  End;
  Orig := (C^[Cn].Flags And CF_ORIGCAP) <> 0;
  DlgFrame('Ville conquise', 440, 200);
  DTxB(14, 32, 'Vous avez pris ' + C^[Cn].Name + ' !', C_TITLE);
  Y := Wrap(14, 54, 52, 4, 'Annexer : la ville est '#133' vous mais r'#130'siste et m'#130'contente un temps. Marionnette : elle garde ses choix, moins de m'#130'contentement. Raser : elle dispara'#140't peu '#133' peu (pas une capitale).', C_TEXT);
  DBtn(14, DlgH - 34, 144, DlgH - 10, '~Annexer', B_ANNEX, True);
  DBtn(152, DlgH - 34, 288, DlgH - 10, '~Marionnette', B_PUPPET, True);
  DBtn(296, DlgH - 34, 426, DlgH - 10, '~Raser', B_RAZE, Not Orig);
End;

Procedure DrawPromo;
Var K, N, Y : LongInt;
Begin
  DlgFrame('Promotion', 420, 360);
  If Not MyUnit(SelU) Then
  Begin
    DlgK := DK_NONE;
    Exit;
  End;
  DTx(12, 30, 'Choisissez une promotion pour : ' + Fit(UName[U^[SelU].Typ], 18), C_TEXT);
  N := 0;
  For K := 0 To NPROMO - 1 Do
    If PromoOk(SelU, K) Then
    Begin
      Y := 54 + N * 34;
      If Y > DlgH - 70 Then Break;
      DBtn(12, Y, 160, Y + 26, PromoName[K], B_LIST + K, True);
      DTx(168, Y + 5, Fit(PromoText[K], 30), C_DIM);
      Inc(N);
    End;
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Plus tard', B_OK, True);
End;

Procedure DrawSlots(Save : Boolean);
Var K, Y : LongInt; S : String;
Begin
  If Save Then DlgFrame('Enregistrer la partie', 480, 250) Else DlgFrame('Charger une partie', 480, 250);
  DTx(12, 30, 'Fichier IMPERIUM.SAV - choisissez un emplacement :', C_TEXT);
  For K := 0 To 3 Do
  Begin
    Y := 54 + K * 34;
    S := IStr(K + 1) + '. ' + SlotInfo[K];
    If K = 3 Then S := S + ' [auto]';
    DBtn(12, Y, DlgW - 12, Y + 26, Fit(S, 54), B_LIST + K, Save Or (Copy(SlotInfo[K], 1, 1) <> '('));
  End;
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Annuler', B_CANCEL, True);
End;

Procedure DrawCivs;
Var P, Y, N, K, R, O, Tot : LongInt; S : String;
Begin
  DlgFrame('Empire et relations', 620, 400);
  P := HumanP;
  CalcScore(P);
  DTxB(12, 30, Fit(PlName(P) + ' - ' + CivLeader[Pl[P].Civ] + ' - ' + EraName[Pl[P].Era], 72), C_TITLE);
  DTx(12, 48, 'Villes ' + IStr(Pl[P].NCity) + '   Score ' + IStr(Pl[P].Score) + '   Technologies ' + IStr(CountTechs(P)) +
    '   Or ' + IStr(Pl[P].Gold), C_TEXT);
  Sunken(10, 70, DlgW - 12, DlgH - 42, C_WHITE);
  DTx(32, 71, 'Civilisation', C_TITLE); DTx(300, 71, 'Statut', C_TITLE); DTx(420, 71, 'Attitude', C_TITLE);
  N := 0; Tot := 0;
  For K := 0 To MAXCIV + MAXCS - 1 Do
  Begin
    If (K = P) Or (Pl[K].Alive = 0) Or (Rel^[P, K].Met = 0) Then Continue;
    Inc(Tot);
    If Tot <= DlgPage * 12 Then Continue;
    If N >= 12 Then Continue;
    Y := 90 + N * 21;
    If K < MAXCIV Then S := PlName(K) + ' (' + CivLeader[Pl[K].Civ] + ')'
    Else S := PlName(K) + ' (' + CSTypeName[Pl[K].CSKind] + ')';
    Rect(DlgX + 14, DlgY + Y + 3, DlgX + 24, DlgY + Y + 13, TeamT[K, Col(R_TEAM1, 4)]);
    DTx(30, Y, Fit(S, 33), C_TEXT);
    If AtWar(P, K) Then DTx(300, Y, 'Guerre', C_RED)
    Else If (K < MAXCIV) And (Rel^[K, P].DefT > 0) Then DTx(300, Y, 'Alliance', C_GREEN)
    Else If (K < MAXCIV) And (Rel^[K, P].FriendT > 0) Then DTx(300, Y, 'Amis', C_GREEN)
    Else If (K >= MAXCIV) And (Pl[K].Ally = P) Then DTx(300, Y, 'Alli'#130'e', C_GREEN)
    Else DTx(300, Y, 'Paix', C_TEXT);
    If K < MAXCIV Then
    Begin
      O := Opinion(K, P);
      DTx(420, Y, AttName(O), AttColor(O));
      DBtn(DlgW - 104, Y, DlgW - 18, Y + 19, 'Parler', B_TALK + K, True);
    End
    Else
    Begin
      R := Rel^[K, P].Infl;
      If R >= 30 Then DTx(420, Y, 'Influence ' + IStr(R), C_GREEN)
      Else If R < 0 Then DTx(420, Y, 'Influence ' + IStr(R), C_RED)
      Else DTx(420, Y, 'Influence ' + IStr(R), C_TEXT);
      DBtn(DlgW - 104, Y, DlgW - 18, Y + 19, 'Visiter', B_TALK + K, True);
    End;
    Inc(N);
  End;
  If Tot = 0 Then DTx(16, 92, 'Aucune autre puissance rencontr'#130'e.', C_DIM);
  If Tot > 12 Then
  Begin
    DBtn(12, DlgH - 32, 100, DlgH - 10, '< ~Pr'#130'c.', B_PREV, DlgPage > 0);
    DBtn(106, DlgH - 32, 194, DlgH - 10, '~Suiv. >', B_NEXT, (DlgPage + 1) * 12 < Tot);
  End;
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ---- bulle de parole et galerie des dirigeants ---- }

Var
  GalWho, GalMood, GalT0, GalLine, GalArg, MoodArg, DiploArg, SceneArg, CsArg, EcranArg : LongInt;

{ texte coupe en lignes (coordonnees absolues), au plus Chars caracteres
  affiches (texte qui apparait peu a peu) ; rend le nombre de lignes }
Function WrapAbs(X, Y, N, MaxL, Chars : LongInt; S : String; C : LongInt) : LongInt;
Var R, L, Shown : LongInt; Ln : String;
Begin
  L := 0; Shown := 0;
  While (Length(S) > 0) And (L < MaxL) Do
  Begin
    While (Length(S) > 0) And (S[1] = ' ') Do Begin Delete(S, 1, 1); Inc(Shown); End;
    R := MinI(Length(S), N);
    If R < Length(S) Then
    Begin
      While (R > 1) And (S[R + 1] <> ' ') And (S[R] <> ' ') Do Dec(R);
      If R <= 1 Then R := MinI(Length(S), N);
    End;
    Ln := Copy(S, 1, R);
    If Shown + R > Chars Then Ln := Copy(Ln, 1, MaxI(0, Chars - Shown));
    If Length(Ln) > 0 Then Text(X, Y + L * 16, Ln, C);
    Shown := Shown + R;
    Delete(S, 1, R);
    Inc(L);
  End;
  WrapAbs := L;
End;

{ bulle blanche a contour noir, pointe vers la gauche (le portrait) }
Procedure Bubble(X1, Y1, X2, Y2, Ty : LongInt);
Var K : LongInt;
Begin
  RRect(X1 - 2, Y1 - 2, X2 + 2, Y2 + 2, 12, C_BLACK);
  RRect(X1, Y1, X2, Y2, 10, C_WHITE);
  If Ty < 0 Then Exit;
  For K := 0 To 13 Do
  Begin
    Rect(X1 - 16 + K, Ty - 1 + K Div 2, X1 + 2, Ty - 1 + K Div 2, C_BLACK);
    Rect(X1 - 14 + K, Ty + 1 + K Div 2, X1 + 2, Ty + 1 + K Div 2, C_WHITE);
  End;
  Line(X1 - 16, Ty - 1, X1 + 1, Ty + 12, C_BLACK);
  Line(X1 - 16, Ty - 2, X1 + 1, Ty - 2, C_BLACK);
End;

{ cadre dore autour d'un portrait (coordonnees absolues) }
Procedure PorFrame(X, Y : LongInt);
Begin
  Rect(X - 5, Y - 5, X + PORW + 4, Y + PORH + 4, Col(R_GOLD, 3));
  Bevel(X - 5, Y - 5, X + PORW + 4, Y + PORH + 4, Col(R_GOLD, 7), Col(R_GOLD, 1));
  Bevel(X - 4, Y - 4, X + PORW + 3, Y + PORH + 3, Col(R_GOLD, 6), Col(R_GOLD, 2));
  Bevel(X - 1, Y - 1, X + PORW, Y + PORH, C_BLACK, C_BLACK);
End;

{ numero de portrait -> emissaire d'un type de cite-Etat (galerie) }
Function GalPortrait(G : LongInt) : LongInt;
Var K : LongInt;
Begin
  If G < NCIV Then GalPortrait := G
  Else
  Begin
    GalPortrait := 100;
    For K := 0 To NCSN - 1 Do
      If CSType[K] = G - NCIV Then
      Begin
        GalPortrait := 100 + K;
        Exit;
      End;
  End;
End;

Const
  NGAL = 20;     { 15 dirigeants et 5 emissaires }
  GalSay : Array[0..NMOOD - 1] Of String[90] = (
    'Quelle joie de vous voir ! Nos deux peuples sont faits pour s''entendre.',
    'Nous vous saluons. Que voulez-vous de nous aujourd''hui ?',
    'Hmm... Vos soldats sont bien nombreux pr'#138's de ma fronti'#138're.',
    'Assez ! Vous paierez cher cette insolence. Aux armes !',
    'Vous ? Me menacer ? Ha ! Mes cuisiniers me font plus peur.',
    'Tout est perdu... Le monde se souviendra de nous.');

Procedure DrawLeaderGallery;
Var Px, Py, K, Who, Ch, Tk : LongInt; S : String;
Begin
  DlgFrame('Galerie des dirigeants', 616, 346);
  Px := DlgX + 14; Py := DlgY + 34;
  Who := GalPortrait(GalWho);
  Tk := Tick - GalT0;
  Ch := Tk * 2;
  PorFrame(Px, Py);
  DrawPortrait(Px, Py, Who, GalMood, Ord(Ch < Length(GalSay[GalMood]) + 4));
  { plaque du nom }
  If GalWho < NCIV Then S := CivLeader[GalWho] Else S := 'Envoy'#130' de ' + CSName[Who - 100];
  DTxB(252, 32, S, C_TITLE);
  If GalWho < NCIV Then S := 'Dirigeant : ' + CivName[GalWho]
  Else S := 'Cit'#130'-'#144'tat ' + CSTypeName[GalWho - NCIV];
  DTx(252, 50, S, C_TEXT);
  DTx(252, 68, 'Humeur : ' + MoodName[GalMood], C_DIM);
  Bubble(DlgX + 262, DlgY + 90, DlgX + DlgW - 16, DlgY + 166, DlgY + 112);
  K := WrapAbs(DlgX + 274, DlgY + 98, 40, 4, Ch, GalSay[GalMood], C_BLACK);
  { humeurs }
  For K := 0 To NMOOD - 1 Do
    DBtn(256 + (K Mod 3) * 116, 182 + (K Div 3) * 26, 366 + (K Mod 3) * 116, 204 + (K Div 3) * 26, MoodName[K],
      B_SEL + K, K <> GalMood);
  DBtn(256, 244, 366, 266, '~Parler', B_YES, True);
  DBtn(256, 304, 340, 326, '< ~Pr'#130'c.', B_PREV, True);
  DBtn(348, 304, 432, 326, '~Suiv. >', B_NEXT, True);
  DTx(380, 248, IStr(GalWho + 1) + ' / ' + IStr(NGAL), C_DIM);
  DBtn(DlgW - 110, DlgH - 42, DlgW - 14, DlgH - 20, 'Fermer', B_OK, True);
End;

Procedure GalClick(B : LongInt);
Begin
  If (B >= B_SEL) And (B < B_SEL + NMOOD) Then Begin GalMood := B - B_SEL; GalT0 := Tick; End;
  If B = B_YES Then GalT0 := Tick;
  If B = B_PREV Then Begin GalWho := (GalWho + NGAL - 1) Mod NGAL; GalT0 := Tick; End;
  If B = B_NEXT Then Begin GalWho := (GalWho + 1) Mod NGAL; GalT0 := Tick; End;
End;

{ ---- ecran de diplomatie : portrait anime, paroles, accords ---- }

Var
  DipWho, DipSc, DipArg, DipMood, DipT0, DipMode, DipOp, DipPorW : LongInt;
  DipText : String;
  DipDl : TDeal;
  DrN : LongInt;
  DrTx : Array[0..11] Of String[40];
  DrV : Array[0..11] Of LongInt;

Function DipWhoPortrait(P : LongInt) : LongInt;
Begin
  If P < MAXCIV Then DipWhoPortrait := Pl[P].Civ Else DipWhoPortrait := 100 + Pl[P].Civ;
End;

Function Female(P : LongInt) : Boolean;
Begin
  Female := (P < MAXCIV) And (Pl[P].Civ In [5, 6, 7, 14]);
End;

Procedure DipVoice;
Begin
  If DipMood = MO_ANGRY Then PlaySnd(SN_GRUMBLE)
  Else If Female(DipWho) Then PlaySnd(SN_VOICEF)
  Else PlaySnd(SN_VOICEM);
End;

Procedure DipSay(S : String; Mood : LongInt);
Begin
  DipText := S; DipMood := Mood; DipT0 := Tick;
  DipVoice;
End;

{ opinion de l'IA sur le joueur et ses raisons (affichees) }
Procedure DipRefresh;
Var K : LongInt;
Begin
  If (DipWho < 0) Or (HumanP < 0) Or (DipWho >= MAXCIV) Then Begin DrN := 0; DipOp := 0; Exit; End;
  OpRec := 1;
  DipOp := Opinion(DipWho, HumanP);
  OpRec := 0;
  DrN := OpN;
  For K := 0 To OpN - 1 Do Begin DrTx[K] := OpTx[K]; DrV[K] := OpV[K]; End;
End;

Function MoodOf(O : LongInt) : LongInt;
Begin
  If O >= 30 Then MoodOf := MO_HAPPY
  Else If O > -15 Then MoodOf := MO_NEUTRAL
  Else If O > -40 Then MoodOf := MO_WARY
  Else MoodOf := MO_ANGRY;
End;

{ phrase d'accueil quand le joueur vient parler }
Procedure DipGreet;
Var H : LongInt;
Begin
  H := HumanP;
  DipSc := SC_GREET;
  If Rel^[DipWho, H].War <> 0 Then
  Begin
    If DipPow[DipWho] > DipPow[H] Then DipSay(DipLine(SL_HGREETW, DipWho), MO_MOCK)
    Else DipSay(DipLine(SL_HGREETW, DipWho), MO_WARY);
  End
  Else If (Agg(DipWho) >= 7) And (DipOp < 15) And (DipPow[DipWho] > DipPow[H] * 2) And (DipPow[DipWho] > 20) Then
    DipSay(DipLine(SL_MOCKWEAK, DipWho), MO_MOCK)
  Else If DipOp >= 30 Then DipSay(DipLine(SL_HGREET0, DipWho), MO_HAPPY)
  Else If DipOp > -15 Then DipSay(DipLine(SL_HGREET1, DipWho), MO_NEUTRAL)
  Else If DipOp > -40 Then DipSay(DipLine(SL_HGREET2, DipWho), MO_WARY)
  Else DipSay(DipLine(SL_HGREET3, DipWho), MO_ANGRY);
End;

Procedure DipReply(S : String; Mood : LongInt);
Begin
  DipRefresh;
  DipSc := SC_REPLY; DipMode := 0;
  DipSay(S, Mood);
End;

{ ouvre une scene de diplomatie avec le joueur P }
Procedure DipOpen(P, Sc, Arg : LongInt; Var D : TDeal);
Var Cv : LongInt;
Begin
  If (P < 0) Or (HumanP < 0) Then Exit;
  DipWho := P; DipSc := Sc; DipArg := Arg; DipDl := D; DipMode := 0;
  DipPorW := DipWhoPortrait(P);
  OpenDlg(DK_DIPLO);
  DipRefresh;
  Cv := Pl[P].Civ;
  Case Sc Of
    SC_GREET : DipGreet;
    SC_MEET :
      If Pers(P) = PE_CONQ Then DipSay(DipMeetT[Cv], MO_MOCK) Else DipSay(DipMeetT[Cv], MO_HAPPY);
    SC_WARDECL :
      If (Pers(P) = PE_CONQ) And (DipPow[P] > DipPow[HumanP]) Then DipSay(DipLine(SL_WARDECL, P), MO_MOCK)
      Else DipSay(DipLine(SL_WARDECL, P), MO_ANGRY);
    SC_WARRECV : DipSay(DipLine(SL_WARRECV, P), MO_ANGRY);
    SC_PEACEOFF : DipSay(DipLine(SL_PEACEOFF, P), MO_NEUTRAL);
    SC_FRIEND : DipSay(DipLine(SL_FRIEND, P), MO_HAPPY);
    SC_DEFPACT : DipSay(DipLine(SL_DEFPACT, P), MO_HAPPY);
    SC_DENOUNCE : DipSay(DipLine(SL_DENOUNCE, P), MO_ANGRY);
    SC_DEMAND : DipSay(Subst(DipLine(SL_DEMAND, P), Arg), MO_MOCK);
    SC_TRADE : DipSay(DipLine(SL_TRADE, P), MO_HAPPY);
    SC_SETTLE : DipSay(DipLine(SL_SETTLE, P), MO_WARY);
    SC_TROOPS : DipSay(DipLine(SL_TROOPS, P), MO_WARY);
    SC_DEFEAT : DipSay(DipDefeatT[Cv], MO_SAD);
  End;
End;

Procedure DipTalk(P : LongInt);
Begin
  DNone.N := 0;
  DipOpen(P, SC_GREET, 0, DNone);
End;

{ scene suivante de la file }
Procedure DipNextQueued;
Var K, P, Sc, Arg : LongInt; D : TDeal;
Begin
  If DqN <= 0 Then Exit;
  P := DqP[0]; Sc := DqSc[0]; Arg := DqArg[0]; D := DqDeal[0];
  For K := 0 To DqN - 2 Do
  Begin
    DqP[K] := DqP[K + 1]; DqSc[K] := DqSc[K + 1]; DqArg[K] := DqArg[K + 1]; DqDeal[K] := DqDeal[K + 1];
  End;
  Dec(DqN);
  { une proposition devenue sans objet est oubliee }
  If (Sc <> SC_DEFEAT) And (Pl[P].Alive = 0) Then Exit;
  If (Sc = SC_PEACEOFF) And (Rel^[P, HumanP].War = 0) Then Exit;
  If (Sc In [SC_FRIEND, SC_DEFPACT, SC_TRADE, SC_DEMAND]) And (Rel^[P, HumanP].War <> 0) Then Exit;
  DipOpen(P, Sc, Arg, D);
End;

{ ---- dessin ---- }

Procedure PorFrameH(X, Y, H : LongInt);
Begin
  Rect(X - 5, Y - 5, X + PORW + 4, Y + H + 4, Col(R_GOLD, 3));
  Bevel(X - 5, Y - 5, X + PORW + 4, Y + H + 4, Col(R_GOLD, 7), Col(R_GOLD, 1));
  Bevel(X - 4, Y - 4, X + PORW + 3, Y + H + 3, Col(R_GOLD, 6), Col(R_GOLD, 2));
  Bevel(X - 1, Y - 1, X + PORW, Y + H, C_BLACK, C_BLACK);
End;

Function DipChars : LongInt;
Begin
  DipChars := (Tick - DipT0) * 3 Div 2;
End;

Function DipTalking : LongInt;
Begin
  DipTalking := Ord(DipChars < Length(DipText) + 6);
End;

Function SignStr(V : LongInt) : String;
Begin
  If V > 0 Then SignStr := '+' + IStr(V) Else SignStr := IStr(V);
End;

Function StatusText(P : LongInt) : String;
Var H : LongInt;
Begin
  H := HumanP;
  If Rel^[P, H].War <> 0 Then StatusText := 'En guerre depuis ' + IStr(Rel^[P, H].Turns) + ' tours'
  Else If Rel^[P, H].DefT > 0 Then StatusText := 'Alliance d'#130'fensive (' + IStr(Rel^[P, H].DefT) + ' t.)'
  Else If Rel^[P, H].FriendT > 0 Then StatusText := 'Amis (' + IStr(Rel^[P, H].FriendT) + ' tours)'
  Else If Rel^[P, H].DenT > 0 Then StatusText := 'Vous a d'#130'nonc'#130
  Else If Rel^[H, P].DenT > 0 Then StatusText := 'D'#130'nonc'#130' par vous'
  Else StatusText := 'En paix';
End;

Function PowerText(P : LongInt) : String;
Var A, B : LongInt;
Begin
  A := MaxI(1, DipPow[P]); B := MaxI(1, DipPow[HumanP]);
  If A * 10 > B * 20 Then PowerText := 'Arm'#130'e bien plus forte'
  Else If A * 10 > B * 12 Then PowerText := 'Arm'#130'e plus forte'
  Else If A * 12 >= B * 10 Then PowerText := 'Arm'#130'e comparable '#133' la v'#147'tre'
  Else If A * 20 >= B * 10 Then PowerText := 'Arm'#130'e plus faible'
  Else PowerText := 'Arm'#130'e bien plus faible';
End;

{ liste des objets d'un camp (Sd) dans un cadre ; rend le nombre }
Function DealList(X, Y, Sd, MaxN, W : LongInt; Click : Boolean) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To DipDl.N - 1 Do
    If (DipDl.Sd[K] = Sd) Or ((Sd = 2) And (DipDl.Kd[K] In [DI_PEACE, DI_DEF, DI_RES, DI_FRIEND])) Then
    Begin
      If (Sd <> 2) And (DipDl.Kd[K] In [DI_PEACE, DI_DEF, DI_RES, DI_FRIEND]) Then Continue;
      If N >= MaxN Then Break;
      DTx(X, Y + N * 17, Fit(ItemName(DipDl.Kd[K], DipDl.Vl[K]), W), C_TEXT);
      If Click Then BtAdd(X - 2, Y + N * 17, X + W * 8, Y + N * 17 + 16, 4100 + K);
      Inc(N);
    End;
  DealList := N;
End;

Procedure DrawDiploTalk;
Var Px, Py, P, H, Y, K, N, By : LongInt; S : String; HasDeal : Boolean;
Begin
  P := DipWho; H := HumanP;
  Px := DlgX + 12; Py := DlgY + 30;
  PorFrameH(Px, Py, PORH);
  PorClipH := PORH;
  DrawPortrait(Px, Py, DipPorW, DipMood, DipTalking);
  { plaque du nom }
  DTxB(8, 294, Fit(CivLeader[Pl[P].Civ], 29), C_TITLE);
  DTx(8, 311, Fit(PlName(P) + ' - ' + PersName[Pers(P)], 29), C_TEXT);
  DTx(8, 328, 'Attitude : ', C_TEXT);
  DTx(96, 328, AttName(DipOp) + ' (' + SignStr(DipOp) + ')', AttColor(DipOp));
  If Rel^[P, H].War <> 0 Then DTx(8, 345, Fit(StatusText(P), 29), C_RED) Else DTx(8, 345, Fit(StatusText(P), 29), C_TEXT);
  DTx(8, 362, Fit(PowerText(P), 29), C_DIM);
  DTx(8, 379, Fit('Or : ' + IStr(Pl[P].Gold) + '   Villes : ' + IStr(Pl[P].NCity), 29), C_DIM);
  { bulle }
  HasDeal := (DipSc In [SC_PEACEOFF, SC_TRADE]) And (DipDl.N > 0);
  If HasDeal Then By := 110 Else By := 126;
  Bubble(DlgX + 264, DlgY + 30, DlgX + DlgW - 12, DlgY + By, DlgY + 58);
  K := WrapAbs(DlgX + 276, DlgY + 37, 40, (By - 40) Div 16, DipChars, DipText, C_BLACK);
  Y := By + 10;
  If HasDeal Then
  Begin
    Sunken(264, Y, DlgW - 12, Y + 84, C_WHITE);
    DTx(268, Y + 1, 'Il vous donne :', C_GREEN);
    N := DealList(276, Y + 17, 1, 2, 20, False);
    N := N + DealList(276, Y + 17 + N * 17, 2, 2 - N, 20, False);
    DTx(446, Y + 1, 'Il demande :', C_RED);
    N := DealList(454, Y + 17, 0, 3, 19, False);
    Y := Y + 92;
  End;
  { reponses }
  Case DipSc Of
    SC_GREET :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~'#144'changer...', 4001, True);
        If Rel^[P, H].War <> 0 Then DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Proposer la ~paix...', 4003, True)
        Else DBtn(264, Y + 25, DlgW - 12, Y + 46, 'D'#130'clarer la ~guerre', 4002, True);
        DBtn(264, Y + 50, DlgW - 12, Y + 71, 'D'#130'claration d''~amiti'#130, 4004,
          (Rel^[P, H].War = 0) And (Rel^[P, H].FriendT = 0));
        DBtn(264, Y + 75, DlgW - 12, Y + 96, 'Alliance ~d'#130'fensive', 4005,
          (Rel^[P, H].FriendT > 0) And (Rel^[P, H].DefT = 0));
        DBtn(264, Y + 100, DlgW - 12, Y + 121, 'D'#130'~noncer', 4006, (Rel^[P, H].War = 0) And (Rel^[H, P].DenT = 0));
        DBtn(264, Y + 125, DlgW - 12, Y + 146, 'Au ~revoir', 4007, True);
      End;
    SC_REPLY :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Autre chose...', 4020, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Au ~revoir', 4007, True);
      End;
    SC_MEET :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Salutations ! Parlons un peu.', 4020, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Au ~revoir', 4007, True);
      End;
    SC_WARDECL :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Nous verrons bien !', 4007, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Proposer la ~paix...', 4003, True);
      End;
    SC_WARRECV, SC_DEFEAT : DBtn(264, Y, DlgW - 12, Y + 21, '~Adieu', 4007, True);
    SC_PEACEOFF, SC_TRADE :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Accepter', 4010, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, '~Refuser', 4011, True);
        DBtn(264, Y + 50, DlgW - 12, Y + 71, '~N'#130'gocier...', 4012, True);
      End;
    SC_FRIEND :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Avec plaisir, soyons amis !', 4013, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, '~Non merci', 4011, True);
      End;
    SC_DEFPACT :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Signons cette alliance !', 4014, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, '~Pas maintenant', 4011, True);
      End;
    SC_DENOUNCE :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Comme vous voudrez.', 4007, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, '~Le d'#130'noncer '#133' mon tour', 4006, Rel^[H, P].DenT = 0);
      End;
    SC_DEMAND :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~Payer ' + IStr(DipArg) + ' pi'#138'ces d''or', 4015, Pl[H].Gold >= DipArg);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, '~Jamais !', 4016, True);
      End;
    SC_SETTLE :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, '~D'#130'sol'#130's, nous ferons attention.', 4017, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Nous nous ~installons o'#151' nous voulons.', 4018, True);
      End;
    SC_TROOPS :
      Begin
        DBtn(264, Y, DlgW - 12, Y + 21, 'Nous allons les ~retirer.', 4017, True);
        DBtn(264, Y + 25, DlgW - 12, Y + 46, 'Elles ~resteront l'#133'.', 4018, True);
      End;
  End;
  { ce que l'IA pense du joueur }
  If (DipSc <> SC_DEFEAT) And (DipSc <> SC_GREET) Or (Y + 150 < 288) Then
  Begin
    Sunken(264, 292, DlgW - 12, DlgH - 10, C_WHITE);
    DTx(268, 293, Fit('Ce que pense ' + CivLeader[Pl[P].Civ] + ' de vous :', 42), C_TITLE);
    N := 0;
    For K := 0 To DrN - 1 Do
    Begin
      If N >= 5 Then Break;
      If AbsI(DrV[K]) < 3 Then Continue;
      DTx(272, 310 + N * 16, Fit(DrTx[K], 36), C_TEXT);
      If DrV[K] > 0 Then DTxR(DlgW - 18, 310 + N * 16, SignStr(DrV[K]), C_GREEN)
      Else DTxR(DlgW - 18, 310 + N * 16, SignStr(DrV[K]), C_RED);
      Inc(N);
    End;
    If N = 0 Then DTx(272, 310, 'Rien de particulier.', C_DIM);
  End;
End;

Procedure DrawDiploTrade;
Var Px, Py, P, H, K, X, G, N : LongInt; S : String;
Begin
  P := DipWho; H := HumanP;
  Px := DlgX + 12; Py := DlgY + 30;
  PorFrameH(Px, Py, 176);
  PorClipH := 176;
  DrawPortrait(Px, Py, DipPorW, DipMood, DipTalking);
  PorClipH := PORH;
  Bubble(DlgX + 8, DlgY + 218, DlgX + 240, DlgY + DlgH - 10, -1);
  K := WrapAbs(DlgX + 18, DlgY + 226, 27, 10, DipChars, DipText, C_BLACK);
  { colonnes }
  For G := 0 To 1 Do
  Begin
    X := 250 + G * 186;
    If G = 0 Then DTxB(X, 28, 'Vous donnez', C_RED) Else DTxB(X, 28, 'Vous recevez', C_GREEN);
    Sunken(X, 46, X + 176, 166, C_WHITE);
    N := DealList(X + 4, 48, G, 7, 21, True);
    If N = 0 Then DTx(X + 4, 48, '(rien)', C_DIM);
    DBtn(X, 172, X + 85, 192, 'Or +10', 4200 + G * 20, Pl[H * (1 - G) + P * G].Gold >= 10);
    DBtn(X + 91, 172, X + 176, 192, 'Or +50', 4201 + G * 20, Pl[H * (1 - G) + P * G].Gold >= 50);
    DBtn(X, 196, X + 85, 216, 'Or/t +2', 4202 + G * 20, True);
    DBtn(X + 91, 196, X + 176, 216, 'Luxe', 4203 + G * 20, True);
    DBtn(X, 220, X + 85, 240, 'Passage', 4204 + G * 20, Rel^[P, H].War = 0);
    DBtn(X + 91, 220, X + 176, 240, 'Ambassade', 4205 + G * 20, Rel^[P, H].War = 0);
    DBtn(X, 244, X + 176, 264, 'Ville...', 4206 + G * 20, True);
  End;
  DTx(250, 272, 'Accords communs :', C_TITLE);
  DBtn(250, 290, 336, 310, 'Paix', 4240, Rel^[P, H].War <> 0);
  DBtn(342, 290, 428, 310, 'Alliance', 4241, Rel^[P, H].War = 0);
  DBtn(436, 290, 522, 310, 'Recherche', 4242, Rel^[P, H].War = 0);
  DBtn(528, 290, 612, 310, 'Amiti'#130, 4243, (Rel^[P, H].War = 0) And (Rel^[P, H].FriendT = 0));
  N := DealList(254, 316, 2, 2, 40, True);
  DTx(250, 346, Fit('Votre or : ' + IStr(Pl[H].Gold) + ' (' + SignStr(Pl[H].GoldRate) + '/t)   Le sien : ' +
    IStr(Pl[P].Gold), 46), C_DIM);
  DBtn(250, DlgH - 32, 330, DlgH - 10, '~Proposer', 4300, DipDl.N > 0);
  DBtn(336, DlgH - 32, 484, DlgH - 10, '~Que voulez-vous ?', 4301, True);
  DBtn(490, DlgH - 32, 552, DlgH - 10, '~Effacer', 4302, DipDl.N > 0);
  DBtn(558, DlgH - 32, DlgW - 12, DlgH - 10, 'Retour', 4303, True);
End;

Procedure DrawCsScene; Forward;

Procedure DrawDiplo;
Var S : String;
Begin
  If DipWho >= MAXCIV Then
  Begin
    DrawCsScene;
    Exit;
  End;
  S := CivLeader[Pl[DipWho].Civ] + ' - ' + PlName(DipWho);
  If DipMode = 1 Then S := S + ' : '#130'change';
  DlgFrame(S, 624, 404);
  If DipMode = 1 Then DrawDiploTrade Else DrawDiploTalk;
End;

Procedure DrawCities;
Var K, Y, N : LongInt; S : String;
Begin
  DlgFrame('Villes', 560, 380);
  Sunken(10, 30, DlgW - 12, DlgH - 42, C_WHITE);
  DTx(14, 32, 'Ville', C_TITLE); DTx(200, 32, 'Pop.', C_TITLE); DTx(250, 32, 'Production', C_TITLE);
  N := 0;
  For K := 0 To NC - 1 Do
  Begin
    If (C^[K].Alive = 0) Or (C^[K].Own <> HumanP) Then Continue;
    Y := 52 + N * 18;
    If Y > DlgH - 60 Then Break;
    DTx(14, Y, Fit(C^[K].Name, 22), C_TEXT);
    DTx(200, Y, IStr(C^[K].Pop), C_TEXT);
    S := BuildName(C^[K].BuildK, C^[K].BuildI);
    If C^[K].BuildK In [BK_UNIT, BK_BLD] Then S := S + ' (' + IStr(BuildTurns(K)) + ')';
    If C^[K].BuildK = BK_NONE Then DTx(250, Y, '(rien)', C_RED) Else DTx(250, Y, Fit(S, 36), C_DIM);
    BtAdd(10, Y, DlgW - 12, Y + 17, B_LIST + K);
    Inc(N);
  End;
  If N = 0 Then DTx(16, 54, 'Aucune ville.', C_DIM);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ boite de texte (aide, touches, a propos, bientot) : LBuf, lignes separees par #10 }
Procedure DrawTextBox(Title : String; W, H : LongInt);
Var K, Y, L : LongInt; S : String;
Begin
  DlgFrame(Title, W, H);
  Sunken(10, 30, DlgW - 12, DlgH - 42, C_PAPER);
  Y := 34; S := '';
  For K := 0 To LLen - 1 Do
  Begin
    If LBuf[K] = 10 Then
    Begin
      If Y < DlgH - 58 Then L := Wrap(16, Y, (DlgW - 36) Div 8, 6, S, C_TEXT) Else L := 1;
      If S = '' Then L := 1;
      Y := Y + L * 16;
      S := '';
    End
    Else If LBuf[K] <> 13 Then S := S + Chr(LBuf[K]);
  End;
  If S <> '' Then L := Wrap(16, Y, (DlgW - 36) Div 8, 6, S, C_TEXT);
  If DlgK = DK_HELP Then
  Begin
    DBtn(10, DlgH - 32, 130, DlgH - 10, '< Pr'#130'c'#130'dente', B_PREV, DlgPage > 0);
    DBtn(136, DlgH - 32, 256, DlgH - 10, 'Suivante >', B_NEXT, DlgPage < 8);
  End;
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ---- galerie des unites (Aide) : chaque escouade en grand, animee ---- }

Var
  GalL : Array[0..NUT - 1] Of LongInt;
  GalN : LongInt;

{ liste des types de la page : DlgArg = 0 troupes terrestres et civils,
  1 navires ; tri par ere puis par cout }
Procedure GalBuild;
Var Ty, I, J, A, B : LongInt;
Begin
  GalN := 0;
  For Ty := 0 To NUT - 1 Do
    If (UTech[Ty] <> -2) And (TypeNaval(Ty) = (DlgArg = 1)) Then
    Begin
      GalL[GalN] := Ty; Inc(GalN);
    End;
  For I := 1 To GalN - 1 Do
  Begin
    J := I; A := GalL[I];
    While J > 0 Do
    Begin
      B := GalL[J - 1];
      If (UnitEra(B) * 1000 + UCost[B]) <= (UnitEra(A) * 1000 + UCost[A]) Then Break;
      GalL[J] := B; Dec(J);
    End;
    GalL[J] := A;
  End;
End;

Procedure DrawGallery;
Var K, N, Ty, Cx, Cy, X0, Y0, J, Fr, S, Pages, Cw2, Ch2 : LongInt; Str : String;
Begin
  DlgFrame('Galerie des unit'#130's', 628, 412);
  GalBuild;
  { six unites par page, dessinees a l'echelle 2 (GZ = 8) }
  Pages := (GalN + 5) Div 6;
  If DlgPage >= Pages Then DlgPage := Pages - 1;
  If DlgPage < 0 Then DlgPage := 0;
  Cw2 := (DlgW - 20) Div 3; Ch2 := 168;
  For N := 0 To 5 Do
  Begin
    K := DlgPage * 6 + N;
    If K >= GalN Then Break;
    Ty := GalL[K];
    Cx := 10 + (N Mod 3) * Cw2; Cy := 28 + (N Div 3) * Ch2;
    X0 := DlgX + Cx; Y0 := DlgY + Cy;
    { ciel, horizon, sol ou mer }
    Rect(X0, Y0, X0 + Cw2 - 5, Y0 + 70, Col(R_BLUE, 6));
    Rect(X0, Y0 + 30, X0 + Cw2 - 5, Y0 + 52, Col(R_BLUE, 7));
    Disc(X0 + 24 + N * 23, Y0 + 14, 5, Col(R_WHITE, 7)); Disc(X0 + 33 + N * 23, Y0 + 12, 7, Col(R_WHITE, 7));
    If TypeNaval(Ty) Then
    Begin
      Rect(X0, Y0 + 71, X0 + Cw2 - 5, Y0 + 128, Col(R_OCEAN, 4));
      Rect(X0, Y0 + 71, X0 + Cw2 - 5, Y0 + 74, Col(R_OCEAN, 5));
      For J := 0 To 13 Do
        Rect(X0 + 4 + (J * 29) Mod (Cw2 - 16), Y0 + 80 + (J Mod 5) * 12, X0 + 12 + (J * 29) Mod (Cw2 - 16), Y0 + 80 + (J Mod 5) * 12, Col(R_OCEAN, 6));
    End
    Else
    Begin
      Rect(X0, Y0 + 66, X0 + Cw2 - 5, Y0 + 72, Col(R_GRASS, 2));
      Rect(X0, Y0 + 71, X0 + Cw2 - 5, Y0 + 128, Col(R_GRASS, 4));
      For J := 0 To 19 Do Pix(X0 + 5 + (J * 37) Mod (Cw2 - 12), Y0 + 78 + (J * 11) Mod 48, Col(R_GRASS, 6));
    End;
    Bevel(X0 - 1, Y0 - 1, X0 + Cw2 - 4, Y0 + 129, C_DGRAY, C_WHITE);
    { l'escouade : marche, puis attaque (ou tir) de temps en temps }
    Fr := ((Tick Div 4) + N * 3) Mod 8;
    If Fr >= 6 Then Fr := 4 Else Fr := Fr Mod 4;
    If TypeNaval(Ty) Then Fr := ((Tick Div 3) + N) Mod 4;
    If (TypeNaval(Ty)) And (((Tick Div 20) + N) Mod 5 = 0) And (UStr[Ty] > 0) Then Fr := 4;
    SetClip(X0, Y0, X0 + Cw2 - 5, Y0 + 128);
    S := UnitSprite(UFig[Ty], Fr, NZOOM + 1, 0);
    SprDraw(S, X0 + (Cw2 - 5) Div 2, Y0 + 121, TeamT[MaxI(0, HumanP)]);
    NoClip;
    { nom et caracteristiques }
    TextB(X0, Y0 + 131, Fit(UName[Ty], (Cw2 - 4) Div 8), C_TEXT);
    If UStr[Ty] > 0 Then
    Begin
      IcoStr(X0, Y0 + 149);
      Str := IStr(UStr[Ty]);
      If URng[Ty] > 0 Then Str := Str + '/' + IStr(URng[Ty]);
      Text(X0 + 13, Y0 + 147, Str, C_TEXT);
    End
    Else Text(X0, Y0 + 147, 'civil', C_TEXT);
    IcoMove(X0 + 64, Y0 + 149);
    Text(X0 + 77, Y0 + 147, IStr(UMove[Ty]), C_TEXT);
    Text(X0 + 98, Y0 + 147, Fit(EraName[UnitEra(Ty)], (Cw2 - 104) Div 8), C_DGRAY);
  End;
  DBtn(10, DlgH - 32, 130, DlgH - 10, '< Pr'#130'c'#130'dente', B_PREV, DlgPage > 0);
  DBtn(136, DlgH - 32, 256, DlgH - 10, 'Suivante >', B_NEXT, DlgPage < Pages - 1);
  If DlgArg = 0 Then
    DBtn(266, DlgH - 32, 386, DlgH - 10, 'Navires', B_SEL, True)
  Else
    DBtn(266, DlgH - 32, 386, DlgH - 10, 'Troupes', B_SEL, True);
  DTx(396, DlgH - 27, IStr(DlgPage + 1) + '/' + IStr(Pages), C_TEXT);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ==================================================================== }
{ Partie 25 : enregistrement, ordres, tour du joueur, minuterie          }
{ ==================================================================== }
{ IMPERIUM.SAV : en-tete "IMP2", quatre emplacements (taille et
  description de 60 caracteres), puis les donnees des emplacements les
  unes apres les autres, compressees par plages (RLE). Le fichier est a
  cote de l'executable ; si ce dossier est en lecture seule (CD), C:\.
  Un emplacement contient les variables de la partie et les tableaux
  utiles (cases, unites, villes, joueurs, relations, technologies, vue de
  chaque civilisation, chemins, armees de l'IA, messages). }

Const
  SAVHDR = 260;
  SAVMAX = 3000000;
  FILEMAX = 8000000;

Var
  SavRaw, SavZ, SavFile : PBA;
  SavPos, SavLen : LongInt;
  SavOk : Boolean;
  SavDir : String;
  TitleMode, WaitT, AutoSaveOn : LongInt;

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
Var H, Act, R, N : LongInt;
Begin
  ReadWhole := -1;
  H := 0; Act := 0;
  If DosOpen(Z(SavDir + Name), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then
  Begin
    H := 0;
    If DosOpen(Z('C:\' + Name), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  End;
  N := 0;
  Repeat
    Act := 0;
    R := DosRead(H, LongInt(Buf) + N, MinI(65536, Max - N), LongInt(@Act));
    If (R <> 0) Then Break;
    N := N + Act;
  Until (Act = 0) Or (N >= Max);
  Dummy := DosClose(H);
  ReadWhole := N;
End;

Function WriteWhole(Name : String; Buf : PBA; N : LongInt) : Boolean;
Var H, Act, R, W : LongInt;
Begin
  WriteWhole := False;
  H := 0; Act := 0;
  If DosOpen(Z(SavDir + Name), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    H := 0;
    If DosOpen(Z('C:\' + Name), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  End;
  W := 0;
  While W < N Do
  Begin
    Act := 0;
    R := DosWrite(H, LongInt(Buf) + W, MinI(65536, N - W), LongInt(@Act));
    If (R <> 0) Or (Act <= 0) Then Break;
    W := W + Act;
  End;
  Dummy := DosClose(H);
  WriteWhole := W = N;
End;

{ ---- serialisation ---- }

Procedure SvBlock(A, N : LongInt; W : Boolean);
Var P : PBA;
Begin
  If Not SavOk Then Exit;
  If SavPos + N > SAVMAX Then
  Begin
    SavOk := False;
    Exit;
  End;
  P := Pointer(A);
  If W Then Move(P^, SavRaw^[SavPos], N) Else Move(SavRaw^[SavPos], P^, N);
  SavPos := SavPos + N;
End;

Procedure SvL(Var V : LongInt; W : Boolean);
Begin
  SvBlock(LongInt(@V), 4, W);
End;

{ donnees de la phase 3 : politiques, religions, routes, Congres mondial }
Procedure Phase3IO(W : Boolean);
Begin
  SvBlock(LongInt(@Pl3), SizeOf(Pl3), W);
  SvBlock(LongInt(@Relg), SizeOf(Relg), W);
  SvL(NTrd, W); SvL(NRelg, W); SvL(PantN, W); SvL(DigDone, W); SvL(DigCnt, W);
  If (NTrd < 0) Or (NTrd > MAXTR) Then NTrd := 0;
  SvBlock(LongInt(@Trd), NTrd * SizeOf(TTrade), W);
  SvL(CgOn, W); SvL(CgHost, W); SvL(CgNext, W); SvL(CgRes, W); SvL(CgEmb, W); SvL(CgLux, W); SvL(CgSess, W);
  SvL(CgProp, W); SvL(CgArg, W); SvL(CgPend, W); SvL(CgFounder, W); SvL(CgLast, W); SvL(CgYes, W); SvL(CgNo, W);
  SvL(StatGP, W); SvL(StatRoutes, W); SvL(StatRelig, W); SvL(StatPol, W); SvL(StatGW, W); SvL(StatPill, W); SvL(StatConv, W);
  SvL(VoteCount, W); SvL(VoteNeed, W); SvL(VoteTop, W); SvL(VoteTurn, W); SvL(WinTurn, W);
  SvBlock(LongInt(@VoteV), SizeOf(VoteV), W);
End;

Procedure GameIO(W : Boolean);
Var P, Mn : LongInt;
Begin
  SvL(MapW, W); SvL(MapH, W); SvL(MapN, W); SvL(MapSize, W); SvL(WorldT, W); SvL(Turn, W); SvL(MaxTurn, W);
  SvL(GameSpeed, W); SvL(Diff, W); SvL(HumanP, W); SvL(NCivs, W); SvL(NCSs, W); SvL(GameOver, W); SvL(NextId, W);
  SvL(BarbOn, W); SvL(GameSeed, W); SvL(Winner, W); SvL(WinKind, W); SvL(StartYearM, W); SvL(NU, W); SvL(NC, W);
  SvL(Seed, W); SvL(CapturePend, W); SvL(CaptureFrom, W); SvL(TechGoal, W); SvL(AdvShown, W); SvL(HumanCiv, W);
  SvL(NoteN, W); SvL(FreeHint, W);
  If Not W Then
  Begin
    If (MapW < 16) Or (MapW > MAXW) Or (MapH < 8) Or (MapH > MAXH) Or (MapN <> MapW * MapH) Or (NU < 0) Or (NU > MAXU) Or
       (NC < 0) Or (NC > MAXC) Then
    Begin
      SavOk := False;
      Exit;
    End;
  End;
  Mn := MapN;
  SvBlock(LongInt(T), Mn * SizeOf(TTile), W);
  SvBlock(LongInt(U), NU * SizeOf(TUnit), W);
  SvBlock(LongInt(C), NC * SizeOf(TCity), W);
  SvBlock(LongInt(@Pl), SizeOf(Pl), W);
  SvBlock(LongInt(Rel), SizeOf(TRelArr), W);
  SvBlock(LongInt(TechHave), MAXPL * NTECH, W);
  SvBlock(LongInt(TechProg), MAXPL * NTECH * 4, W);
  SvBlock(LongInt(@ResHave), SizeOf(ResHave), W);
  SvBlock(LongInt(@ResUsed), SizeOf(ResUsed), W);
  For P := 0 To MAXCIV - 1 Do SvBlock(LongInt(Seen[P]), Mn * 2, W);
  SvBlock(LongInt(UPath), NU * PATHMAX * 2, W);
  SvBlock(LongInt(@Ops), SizeOf(Ops), W);
  SvBlock(LongInt(@BldOwner), SizeOf(BldOwner), W);
  SvBlock(LongInt(@NoteS), SizeOf(NoteS), W);
  SvBlock(LongInt(@NoteT), SizeOf(NoteT), W);
  SvBlock(LongInt(@NoteP), SizeOf(NoteP), W);
  SvBlock(LongInt(@AiWarWith), SizeOf(AiWarWith), W);
  Phase3IO(W);
End;

{ compression par plages : $E5, longueur, octet }
Function Pack(Src : PBA; N : LongInt; Dst : PBA) : LongInt;
Var I, J, R, B : LongInt;
Begin
  I := 0; J := 0;
  While I < N Do
  Begin
    B := Src^[I];
    R := 1;
    While (I + R < N) And (R < 255) And (Src^[I + R] = B) Do Inc(R);
    If (R >= 4) Or (B = $E5) Then
    Begin
      Dst^[J] := $E5; Dst^[J + 1] := R; Dst^[J + 2] := B;
      J := J + 3; I := I + R;
    End
    Else
    Begin
      Dst^[J] := B; Inc(J); Inc(I);
    End;
  End;
  Pack := J;
End;

Function Unpack(Src : PBA; N : LongInt; Dst : PBA; Max : LongInt) : LongInt;
Var I, J, R, K : LongInt;
Begin
  I := 0; J := 0;
  While (I < N) And (J < Max) Do
  Begin
    If Src^[I] = $E5 Then
    Begin
      R := Src^[I + 1];
      For K := 1 To R Do
        If J < Max Then
        Begin
          Dst^[J] := Src^[I + 2]; Inc(J);
        End;
      I := I + 3;
    End
    Else
    Begin
      Dst^[J] := Src^[I]; Inc(J); Inc(I);
    End;
  End;
  Unpack := J;
End;

Procedure SavAlloc;
Begin
  If SavRaw = Nil Then SavRaw := MemGet(SAVMAX);
  If SavZ = Nil Then SavZ := MemGet(SAVMAX + SAVMAX Div 64 + 16);
  If SavFile = Nil Then SavFile := MemGet(FILEMAX);
End;

Procedure ReadSlots;
Var N, K, J, L : LongInt;
Begin
  For K := 0 To 3 Do SlotInfo[K] := '(vide)';
  SavAlloc;
  If (SavRaw = Nil) Or (SavFile = Nil) Then Exit;
  N := ReadWhole('IMPERIUM.SAV', SavFile, FILEMAX);
  If (N < SAVHDR) Or (SavFile^[0] <> Ord('I')) Or (SavFile^[3] <> Ord('3')) Then Exit;
  For K := 0 To 3 Do
  Begin
    L := SavFile^[4 + K * 64 + 4];
    If (RdL(LongInt(SavFile) + 4 + K * 64) > 0) And (L > 0) And (L <= 59) Then
    Begin
      SlotInfo[K] := '';
      For J := 1 To L Do SlotInfo[K] := SlotInfo[K] + Chr(SavFile^[4 + K * 64 + 4 + J]);
    End;
  End;
End;

Function SaveSlot(Slot : LongInt) : Boolean;
Var N, K, Sz, Off, Ns, Zn : LongInt; S : String;
  Szs : Array[0..3] Of LongInt; Offs : Array[0..3] Of LongInt; Hdr : Array[0..SAVHDR - 1] Of Byte;
Begin
  SaveSlot := False;
  SavAlloc;
  If (SavRaw = Nil) Or (SavZ = Nil) Or (SavFile = Nil) Then Exit;
  SavPos := 0; SavOk := True;
  GameIO(True);
  If Not SavOk Then Exit;
  Zn := Pack(SavRaw, SavPos, SavZ);
  { fichier existant : les autres emplacements sont gardes }
  N := ReadWhole('IMPERIUM.SAV', SavFile, FILEMAX);
  For K := 0 To SAVHDR - 1 Do Hdr[K] := 0;
  For K := 0 To 3 Do Begin Szs[K] := 0; Offs[K] := 0; End;
  If (N >= SAVHDR) And (SavFile^[0] = Ord('I')) And (SavFile^[3] = Ord('3')) Then
  Begin
    Move(SavFile^[0], Hdr[0], SAVHDR);
    Off := SAVHDR;
    For K := 0 To 3 Do
    Begin
      Szs[K] := RdL(LongInt(@Hdr) + 4 + K * 64);
      Offs[K] := Off; Off := Off + Szs[K];
    End;
    If Off > N Then For K := 0 To 3 Do Szs[K] := 0;
  End;
  Hdr[0] := Ord('I'); Hdr[1] := Ord('M'); Hdr[2] := Ord('P'); Hdr[3] := Ord('3');
  S := Fit(PlName(MaxI(0, HumanP)) + ' - tour ' + IStr(Turn) + ' - ' + YearStr(Turn) + ' - ' + SizeName[MapSize], 59);
  For K := 0 To 63 Do Hdr[4 + Slot * 64 + 4 + (K Mod 60)] := 0;
  WrL(LongInt(@Hdr) + 4 + Slot * 64, Zn);
  Hdr[4 + Slot * 64 + 4] := Length(S);
  For K := 1 To Length(S) Do Hdr[4 + Slot * 64 + 4 + K] := Ord(S[K]);
  { nouveau fichier : en-tete, puis les quatre emplacements dans l'ordre }
  If SavRaw = Nil Then Exit;
  Ns := SAVHDR;
  For K := 0 To 3 Do
    If K = Slot Then Ns := Ns + Zn Else Ns := Ns + Szs[K];
  If Ns > FILEMAX Then Exit;
  { on compose dans SavRaw (deja serialise : plus utile) }
  Move(Hdr[0], SavRaw^[0], SAVHDR);
  Off := SAVHDR;
  For K := 0 To 3 Do
  Begin
    If K = Slot Then
    Begin
      If Off + Zn > SAVMAX Then Exit;
      Move(SavZ^[0], SavRaw^[Off], Zn); Off := Off + Zn;
    End
    Else If Szs[K] > 0 Then
    Begin
      If Off + Szs[K] > SAVMAX Then Exit;
      Move(SavFile^[Offs[K]], SavRaw^[Off], Szs[K]); Off := Off + Szs[K];
      WrL(LongInt(SavRaw) + 4 + K * 64, Szs[K]);
    End
    Else WrL(LongInt(SavRaw) + 4 + K * 64, 0);
  End;
  SaveSlot := WriteWhole('IMPERIUM.SAV', SavRaw, Off);
End;

Procedure AfterLoad;
Var P : LongInt;
Begin
  DqN := 0;
  BuildNb;
  BuildRings;
  InitTechs;
  BuildSites;
  For P := 0 To MAXPL - 1 Do
    If Pl[P].Alive <> 0 Then
    Begin
      If P = BARB Then SetTeam(P, R_RED, R_BLACK) Else SetTeam(P, Pl[P].C1, Pl[P].C2);
    End;
  For P := 0 To MAXCIV - 1 Do
    If Pl[P].Alive <> 0 Then CalcConnections(P);
  For P := 0 To MAXCIV - 1 Do RecalcEff(P);
  LandRound; IdeoRound;
  Ev3N := 0;
  GameReady := True;
  RoundP := -1;
  SightDirty := 1;
End;

Function LoadSlot(Slot : LongInt) : Boolean;
Var N, K, Off, Sz, Got : LongInt;
Begin
  LoadSlot := False;
  SavAlloc;
  If (SavRaw = Nil) Or (SavFile = Nil) Then Exit;
  N := ReadWhole('IMPERIUM.SAV', SavFile, FILEMAX);
  If (N < SAVHDR) Or (SavFile^[0] <> Ord('I')) Or (SavFile^[3] <> Ord('3')) Then Exit;
  Off := SAVHDR;
  For K := 0 To Slot - 1 Do Off := Off + RdL(LongInt(SavFile) + 4 + K * 64);
  Sz := RdL(LongInt(SavFile) + 4 + Slot * 64);
  If (Sz <= 0) Or (Off + Sz > N) Then Exit;
  Got := Unpack(PBA(LongInt(SavFile) + Off), Sz, SavRaw, SAVMAX);
  AllocGame;
  ClearGame;
  SavPos := 0; SavOk := True;
  GameIO(False);
  If Not SavOk Or (SavPos > Got) Then
  Begin
    GameReady := False;
    Exit;
  End;
  AfterLoad;
  LoadSlot := True;
End;

{ ---- options (IMPERIUM.CFG) ---- }

Procedure SaveCfg;
Var B : Array[0..31] Of LongInt;
Begin
  If (TestMode <> 0) Then Exit;
  B[0] := $43504D49; B[1] := SoundOn; B[2] := AdvOn; B[3] := AdvMask; B[4] := EdgeOn; B[5] := FastAI;
  B[6] := MiniOn; B[7] := Zoom;
  B[8] := 2 + BattleOn; B[9] := 2 + MusicOn;
  If WriteWhole('IMPERIUM.CFG', PBA(@B), 40) Then ;
End;

Procedure LoadCfg;
Var B : Array[0..31] Of LongInt;
Begin
  B[0] := 0; B[8] := 0; B[9] := 0;
  If ReadWhole('IMPERIUM.CFG', PBA(@B), 40) < 32 Then Exit;
  If B[0] <> $43504D49 Then Exit;
  SoundOn := B[1] And 1; AdvOn := B[2] And 1; AdvMask := B[3]; EdgeOn := B[4] And 1; FastAI := B[5] And 1;
  MiniOn := B[6] And 1; Zoom := Clamp(B[7], 0, NZOOM - 1);
  If (B[8] And 2) <> 0 Then BattleOn := B[8] And 1;
  If (B[9] And 2) <> 0 Then MusicOn := B[9] And 1;
End;

{ ==================================================================== }
{ ordres des unites et du joueur                                        }
{ ==================================================================== }

Procedure PrepAi;
Begin
  AiP := HumanP; AiT0 := NowMs; AiOver := False;
  AiMaps(HumanP);
  AiJobs(HumanP);
End;

Procedure CenterIfOff(I : LongInt);
Var Sx, Sy : LongInt;
Begin
  If I < 0 Then Exit;
  TileScreen(I, Sx, Sy);
  If (Sx < 60) Or (Sx > CW - 60) Or (Sy < MapTop + 50) Or (Sy > MapBot - PNH - 10) Then CenterOn(I);
End;

Procedure SelectNext;
Begin
  SelU := NextUnit(SelU);
  PvU := -2;
  If SelU >= 0 Then CenterIfOff(U^[SelU].Pos);
End;

Procedure OpenDlg(K : LongInt);
Begin
  DlgK := K; DlgTop := 0; DlgSel := 0; DlgPage := 0;
  LDown := 0; MiniDrag := 0;
  If (K = DK_SAVE) Or (K = DK_LOAD) Then ReadSlots;
  PlaySnd(SN_CLICK);
End;

Procedure CloseDlg;
Begin
  If DlgK = DK_CAPTURE Then
  Begin
    { choix par defaut : annexion }
    CapturePend := -1;
  End;
  DlgK := DK_NONE;
  PvU := -2;
  BgDirty := True;
  If HumanTurn And Not MyUnit(SelU) Then SelectNext;
End;

Procedure OpenCity(Cn : LongInt);
Begin
  If (Cn < 0) Or (C^[Cn].Alive = 0) Or (C^[Cn].Own <> HumanP) Then Exit;
  OpenDlg(DK_CITY);
  DlgArg := Cn;
End;

Procedure StartWork(K, W : LongInt);
Var I : LongInt;
Begin
  I := U^[K].Pos;
  If T^[I].WImp <> W Then
  Begin
    T^[I].WImp := W; T^[I].WProg := 0;
  End;
  U^[K].Ord := O_BUILD; U^[K].OrdT := I; U^[K].Role := AR_NONE;
  U^[K].Mv := 0;
  PlaySnd(SN_WORK);
End;

Function EnemyAt(B, P : LongInt) : Boolean;
Var M : LongInt;
Begin
  EnemyAt := False;
  If B < 0 Then Exit;
  M := T^[B].UM;
  If (M >= 0) And (U^[M].Own <> P) And AtWar(P, U^[M].Own) Then EnemyAt := True;
  If ((T^[B].Flags And TF_CITY) <> 0) And (C^[T^[B].City].Own <> P) And AtWar(P, C^[T^[B].City].Own) Then EnemyAt := True;
End;

Procedure DoAttack(K, B : LongInt);
Var A : LongInt;
Begin
  A := U^[K].Pos;
  LastDmgD := 0; LastDmgA := 0;
  If Attack(K, B) Then
  Begin
    If LastDmgD > 0 Then FloatText(B, '-' + IStr(LastDmgD), C_RED);
    If LastDmgA > 0 Then FloatText(A, '-' + IStr(LastDmgA), C_YELLOW);
    BgDirty := True; MiniDirty := True;
    EvCombat := 1;
    If CapturePend >= 0 Then OpenDlg(DK_CAPTURE)
    Else If (BtlN > 0) And (DlgK = DK_NONE) Then BtlNext;
  End;
  PvU := -2;
  If Not MyUnit(K) Or (U^[K].Mv <= 0) Then SelectNext;
End;

Procedure OrderTo(K, B : LongInt);
Var Tn : LongInt;
Begin
  If Not MyUnit(K) Or (B < 0) Or Not HumanTurn Then Exit;
  If B = U^[K].Pos Then Exit;
  If CanAttack(K, B) Then
  Begin
    DoAttack(K, B);
    Exit;
  End;
  If U^[K].Mv <= 0 Then
  Begin
    { ordre pour les tours suivants }
    U^[K].Ord := O_GOTO; U^[K].OrdT := B; U^[K].Role := AR_NONE; U^[K].PLen := 0; U^[K].PPos := 0;
    SelectNext;
    Exit;
  End;
  Tn := FindPath(K, B, AIN_LONG, EnemyAt(B, U^[K].Own));
  If Tn < 0 Then
  Begin
    Status('Impossible d''aller jusque-l'#133'.');
    PlaySnd(SN_ERR);
    Exit;
  End;
  U^[K].Ord := O_GOTO; U^[K].OrdT := B; U^[K].Role := AR_NONE;
  ActU := K;
  PvU := -2;
End;

{ un pas de l'unite qui suit son chemin (appele a chaque image) }
Procedure StepActU;
Var K, Nx, A, Sa, Sb, Dy : LongInt; Ok : Boolean;
Begin
  K := ActU;
  If Not MyUnit(K) Or (U^[K].Ord <> O_GOTO) Then
  Begin
    ActU := -1;
    Exit;
  End;
  If U^[K].Pos = U^[K].OrdT Then
  Begin
    U^[K].Ord := O_NONE; ActU := -1;
    If U^[K].Mv <= 0 Then SelectNext;
    Exit;
  End;
  If U^[K].Mv <= 0 Then
  Begin
    ActU := -1;
    SelectNext;
    Exit;
  End;
  If U^[K].PPos >= U^[K].PLen Then
    If FindPath(K, U^[K].OrdT, AIN_LONG, EnemyAt(U^[K].OrdT, U^[K].Own)) < 0 Then
    Begin
      U^[K].Ord := O_NONE; ActU := -1;
      Exit;
    End;
  Nx := UPath^[K * PATHMAX + U^[K].PPos];
  If (Nx = U^[K].OrdT) And EnemyAt(Nx, U^[K].Own) Then
  Begin
    U^[K].Ord := O_NONE; ActU := -1;
    If CanAttack(K, Nx) Then DoAttack(K, Nx);
    Exit;
  End;
  A := U^[K].Pos;
  TileScreen(A, Sa, Dy); TileScreen(Nx, Sb, Dy);
  Ok := StepUnit(K, Nx);
  If Not Ok Then
  Begin
    { chemin bloque : un nouvel essai }
    If FindPath(K, U^[K].OrdT, AIN_LONG, EnemyAt(U^[K].OrdT, U^[K].Own)) >= 0 Then
    Begin
      Nx := UPath^[K * PATHMAX];
      TileScreen(Nx, Sb, Dy);
      Ok := StepUnit(K, Nx);
    End;
    If Not Ok Then
    Begin
      U^[K].Ord := O_NONE; ActU := -1;
      Status('Le chemin est bloqu'#130'.');
      Exit;
    End;
    U^[K].PPos := 1;
  End
  Else Inc(U^[K].PPos);
  If U^[K].Alive = 0 Then
  Begin
    ActU := -1;
    Exit;
  End;
  If Sb < Sa Then U^[K].Moved := 1 Else If Sb > Sa Then U^[K].Moved := 0;
  AnimK := K; AnimFrom := A; AnimTo := Nx; AnimT := 0; AnimN := 3 + Zoom;
  If UClass[U^[K].Typ] = UC_MOUNTED Then PlaySnd(SN_HORSE)
  Else If UClass[U^[K].Typ] = UC_ARMOR Then PlaySnd(SN_ENGINE)
  Else If UnitNaval(K) Then PlaySnd(SN_SHIP)
  Else PlaySnd(SN_MOVE);
  CenterIfOff(Nx);
  If U^[K].Pos = U^[K].OrdT Then U^[K].Ord := O_NONE;
End;

Procedure UnitCmd3(K, Cm : LongInt); Forward;

Procedure UnitCmd(Cm : LongInt);
Var K, I, P, Cn, W : LongInt; Why : String;
Begin
  K := SelU;
  If Not MyUnit(K) Or Not HumanTurn Then Exit;
  I := U^[K].Pos; P := HumanP;
  ActU := -1;
  If (Cm >= CU_GP1) And (Cm <= CU_ROUTE) Then
  Begin
    UnitCmd3(K, Cm);
    Exit;
  End;
  Case Cm Of
    CU_FOUND :
      If CanFoundAt(P, I, Why) And (U^[K].Mv > 0) Then
      Begin
        Cn := FoundCity(P, I);
        KillUnit(K);
        SelU := -1;
        PlaySnd(SN_FOUND);
        BgDirty := True; MiniDirty := True;
        If Cn >= 0 Then OpenCity(Cn);
        Exit;
      End
      Else
      Begin
        Status(Why); PlaySnd(SN_ERR);
        Exit;
      End;
    CU_FORT : Begin Fortify(K); U^[K].Role := AR_NONE; End;
    CU_SLEEP : Begin U^[K].Ord := O_SLEEP; U^[K].Role := AR_NONE; End;
    CU_SKIP : U^[K].Flags := U^[K].Flags Or UFL_DONE;
    CU_HEAL : Begin U^[K].Ord := O_HEAL; U^[K].Role := AR_NONE; End;
    CU_WAKE :
      Begin
        U^[K].Ord := O_NONE; U^[K].Role := AR_NONE; U^[K].Flags := U^[K].Flags And Not UFL_DONE;
        PlaySnd(SN_CLICK);
        Exit;
      End;
    CU_EXPLORE :
      Begin
        U^[K].Role := AR_EXPLORE; U^[K].Ord := O_NONE; U^[K].OrdT := -1; U^[K].PLen := 0;
        PrepAi; AiExplore(K);
      End;
    CU_AUTO :
      Begin
        U^[K].Role := AR_WORK; U^[K].Ord := O_NONE;
        PrepAi; If U^[K].Alive <> 0 Then AiWorker(K);
        If (U^[K].Alive <> 0) And (U^[K].Ord = O_SLEEP) Then U^[K].Ord := O_NONE;
      End;
    CU_ROAD : StartWork(K, WI_ROAD);
    CU_RAIL : StartWork(K, WI_RAIL);
    CU_CHOP : StartWork(K, WI_CHOP);
    CU_REPAIR : StartWork(K, WI_REPAIR);
    CU_UPGRADE :
      Begin
        UpgradeUnit(K);
        PlaySnd(SN_COIN);
        Exit;
      End;
    CU_PROMO :
      Begin
        OpenDlg(DK_PROMO);
        Exit;
      End;
    CU_PILLAGE :
      Begin
        T^[I].Pill := T^[I].Pill Or 1;
        Inc(Pl[P].Gold, 20);
        U^[K].Mv := MaxI(0, U^[K].Mv - MV);
        If T^[I].City >= 0 Then C^[T^[I].City].Dirty := 1;
        If T^[I].Owner > 0 Then RecalcResources(T^[I].Owner - 1);
        BgDirty := True;
        Status('Am'#130'nagement pill'#130' : +20 or.');
        PlaySnd(SN_COIN);
        If U^[K].Mv > 0 Then Exit;
      End;
    CU_DISBAND :
      Begin
        If Ask('Dissoudre cette unit'#130' (' + UName[U^[K].Typ] + ') ?', 'Imperium', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        KillUnit(K);
        SelU := -1;
      End;
  Else
    If (Cm > CU_IMP) And (Cm < CU_IMP + NIMP) Then
    Begin
      W := Cm - CU_IMP;
      If (W = I_FISH) And (U^[K].Typ = U_WORKBOAT) Then
      Begin
        T^[I].Imp := I_FISH;
        RecalcResources(P);
        If T^[I].City >= 0 Then C^[T^[I].City].Dirty := 1;
        KillUnit(K);
        SelU := -1;
        BgDirty := True;
        PlaySnd(SN_WORK);
      End
      Else StartWork(K, W);
    End;
  End;
  PvU := -2;
  If Not MyUnit(SelU) Or Not Waiting(SelU) Then SelectNext;
End;

{ ---- debut et fin du tour du joueur ---- }

Procedure AutoSave;
Begin
  If (HumanP < 0) Or (TestMode <> 0) Or (AutoSaveOn = 0) Then Exit;
  If SaveSlot(3) Then Status('Sauvegarde automatique (emplacement 4).');
End;

Procedure HumanTurnStart;
Var K, N, D, M, J : LongInt; Need : Boolean;
Begin
  RoundP := -1;
  If (HumanP < 0) Or (GameOver <> 0) Then
  Begin
    If GameOver <> 0 Then OpenDlg(DK_END);
    Exit;
  End;
  { unites automatiques et ordres en cours }
  Need := False;
  For K := 0 To NU - 1 Do
    If MyUnit(K) And ((U^[K].Role = AR_WORK) Or (U^[K].Role = AR_EXPLORE)) Then Need := True;
  If Need Then
  Begin
    PrepAi;
    For K := 0 To NU - 1 Do
      If MyUnit(K) Then
      Begin
        If U^[K].Role = AR_WORK Then
        Begin
          AiWorker(K);
          If MyUnit(K) And (U^[K].Ord = O_SLEEP) Then U^[K].Ord := O_NONE;
        End
        Else If U^[K].Role = AR_EXPLORE Then
        Begin
          AiExplore(K);
          If MyUnit(K) And (U^[K].Role <> AR_EXPLORE) Then Note(HumanP, 'Exploration termin'#130'e.');
        End;
      End;
  End;
  For K := 0 To NU - 1 Do
    If MyUnit(K) And (U^[K].Ord = O_GOTO) Then
      If GotoTile(K, U^[K].OrdT, AIN_LONG) Then U^[K].Ord := O_NONE
      Else If U^[K].PLen = 0 Then U^[K].Ord := O_NONE;
  { reveil des unites en veille quand un ennemi approche }
  For K := 0 To NU - 1 Do
    If MyUnit(K) And ((U^[K].Ord = O_SLEEP) Or (U^[K].Ord = O_FORT) And (UClass[U^[K].Typ] = UC_CIVIL)) Then
      For D := 0 To 18 Do
      Begin
        J := RingTile(U^[K].Pos, D);
        If J < 0 Then Continue;
        M := T^[J].UM;
        If (M >= 0) And (U^[M].Own <> HumanP) And AtWar(HumanP, U^[M].Own) And Visible(HumanP, J) Then
        Begin
          U^[K].Ord := O_NONE;
          Break;
        End;
      End;
  { recherche : le but choisi d'avance }
  If (Pl[HumanP].CurTech < 0) And (TechGoal >= 0) Then
  Begin
    N := TechToward(HumanP, TechGoal);
    If N >= 0 Then Pl[HumanP].CurTech := N Else TechGoal := -1;
  End;
  SelU := -1;
  SelectNext;
  BgDirty := True; MiniDirty := True; PvU := -2;
  If (Turn > 0) And (Turn Mod 10 = 0) Then AutoSave;
  If CapturePend >= 0 Then OpenDlg(DK_CAPTURE)
  Else If NeedTech And (Pl[HumanP].NCity > 0) Then OpenDlg(DK_TECH);
  AdvCur := -1;
  AdvCheck(False);
  EvMet := 0; EvWar := 0; EvBarb := 0;
  PlaySnd(SN_TURN);
End;

Procedure EndTurn;
Var K : LongInt;
Begin
  If Not HumanTurn Then Exit;
  If NeedTech Then
  Begin
    OpenDlg(DK_TECH);
    Exit;
  End;
  K := IdleCity;
  If K >= 0 Then
  Begin
    OpenCity(K);
    CenterOn(C^[K].Pos);
    Exit;
  End;
  SelU := -1; ActU := -1; AnimK := -1; PvU := -2; AdvCur := -1; HoverT := -1;
  RoundP := 0;
  PlaySnd(SN_CLICK);
End;

{ nouvelle partie selon la boite (ou titre : partie de demonstration) }
Procedure StartGame(Human : Boolean);
Var Cv, K : LongInt;
Begin
  NewCS := -1;
  If Human Then
  Begin
    If NewSel[0] = 0 Then Cv := Rnd(NCIV) Else Cv := NewSel[0] - 1;
    HumanCiv := Cv;
    NewGame(NewSel[1], NewSel[2], NewSel[5] + 1, NewSel[3], NewSel[4], Cv, Seed + NowMs);
    TitleMode := 0;
  End
  Else
  Begin
    NewGame(1, W_CONTINENTS, 4, 3, 0, -1, Seed);
    TitleMode := 1;
  End;
  SelU := -1; ActU := -1; AnimK := -1; FxN := 0; FtN := 0; PvU := -2; HoverT := -1;
  CapturePend := -1; TechGoal := -1; AdvShown := 0; AdvCur := -1; TechScroll := 0;
  BgDirty := True; MiniDirty := True;
  If HumanP >= 0 Then
  Begin
    CenterOn(Pl[HumanP].StartPos);
    RoundP := -1;
    PlayerTurn(HumanP);
    HumanTurnStart;
    If (GmId < 0) And (FnGmStart <> 0) And (TestMode = 0) Then GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End
  Else
  Begin
    K := MAXCIV;
    CenterOn(Pl[0].StartPos);
    RoundP := 0;
  End;
End;

{ ---- textes d'aide ---- }

Procedure HelpPage(N : LongInt);
Begin
  LClr;
  Case N Of
    0 :
      Begin
        LAdd('Imperium est un jeu original de strat'#130'gie 4X au tour par tour : explorer, s'''#130'tendre, ');
        LAdd('exploiter et conqu'#130'rir. Vous guidez une civilisation de l''Antiquit'#130' '#133' l'''#138're de l''information.'#10#10);
        LAdd('Fondez des villes avec les colons. Chaque ville exploite les cases autour d''elle (rayon 3) : ');
        LAdd('nourriture pour grandir, production pour construire, or, science et culture. La culture ');
        LAdd('agrandit le territoire case par case.'#10#10);
        LAdd('Les ouvriers am'#130'nagent les cases (fermes, mines, p'#131'turages, plantations, routes). Les ressources ');
        LAdd('de luxe am'#130'nag'#130'es donnent du bonheur ; les ressources strat'#130'giques (fer, chevaux...) permettent ');
        LAdd('certaines unit'#130's.');
      End;
    1 :
      Begin
        LAdd('Les unit'#130's se d'#130'placent sur une grille d''hexagones. For'#136'ts, jungles, collines et rivi'#138'res ');
        LAdd('co'#150'tent plus de mouvement. Une unit'#130' militaire qui entre pr'#138's d''un ennemi s''arr'#136'te (zone de ');
        LAdd('contr'#147'le). Une seule unit'#130' militaire et une seule unit'#130' civile par case.'#10#10);
        LAdd('Combat : les dommages d'#130'pendent du rapport des forces (terrain, fortification, flanc, ');
        LAdd('promotions, sant'#130'). Les unit'#130's '#133' distance tirent sans riposte. Une ville se d'#130'fend seule, ');
        LAdd('bombarde les ennemis proches et tombe quand une unit'#130' de m'#136'l'#130'e y entre '#133' z'#130'ro point de vie.'#10#10);
        LAdd('L''exp'#130'rience donne des promotions. Les unit'#130's p'#130'rim'#130'es s''am'#130'liorent contre de l''or.');
      End;
    2 :
      Begin
        LAdd('La science d'#130'bloque 74 technologies en huit '#138'res. Le bonheur de l''empire baisse avec le ');
        LAdd('nombre de villes et d''habitants : temples, ar'#138'nes et luxes le rel'#138'vent. Un bonheur n'#130'gatif ');
        LAdd('ralentit la croissance ; un exc'#130'dent m'#138'ne aux '#131'ges d''or.'#10#10);
        LAdd('L''or paie l''entretien des b'#131'timents et des unit'#130's, et permet d''acheter une production. ');
        LAdd('Des barbares surgissent des campements dans les terres inexplor'#130'es. Les cit'#130's-'#144'tats sont ');
        LAdd('des peuples ind'#130'pendants.'#10#10);
        LAdd('Diplomatie (menu Civilisation) : parlez aux dirigeants, '#130'changez or, luxes, libre passage, ');
        LAdd('pactes et villes ; offrez de l''or aux cit'#130's-'#144'tats. Victoires : domination, science (vaisseau ');
        LAdd('spatial), culture, diplomatie (Congr'#138's mondial) ou score en 2050 (F9 : progression, F8 : merveilles).');
      End;
    3 :
      Begin
        LAdd('Politiques sociales (touche O). La culture de chaque tour remplit une r'#130'serve ; quand elle ');
        LAdd('atteint le co'#150't affich'#130', adoptez une politique dans le carnet.'#10);
        LAdd('Neuf branches : Tradition, Libert'#130', Honneur, Pi'#130't'#130', M'#130'c'#130'nat, Esth'#130'tique, Commerce, ');
        LAdd('Exploration et Rationalisme, chacune ouverte avec une '#138're.'#10);
        LAdd('Une branche compte sept politiques : l''ouverture, cinq politiques au choix, puis ');
        LAdd('l''ach'#138'vement, offert quand les six autres sont prises.'#10);
        LAdd('Chaque politique de plus co'#150'te davantage, et un grand empire paie plus cher.'#10#10);
        LAdd('Id'#130'ologies. Avec l'''#138're industrielle, choisissez une id'#130'ologie : D'#130'mocratie, Ordre ou ');
        LAdd('Autocratie. Elle a douze principes en trois niveaux, pay'#130's avec la culture.'#10);
        LAdd('Un niveau demande plus de principes du niveau d''en dessous.'#10);
        LAdd('Une id'#130'ologie '#130'trang'#138're plus influente que la v'#147'tre m'#130'contente votre peuple.');
      End;
    4 :
      Begin
        LAdd('Religion (touche L). Sanctuaires, temples et lieux saints donnent de la foi.'#10);
        LAdd('Assez de foi : un panth'#130'on, c''est-'#133'-dire une croyance pour tout l''empire.'#10);
        LAdd('Ensuite nait un proph'#138'te illustre : dans une de vos villes, il fonde une religion (nom, ');
        LAdd('embl'#138'me, croyance fondatrice, croyance de fid'#138'le). Un second proph'#138'te la renforce.'#10#10);
        LAdd('La religion se r'#130'pand seule depuis les villes voisines, la ville sainte et les routes ');
        LAdd('commerciales. Missionnaires et proph'#138'tes la propagent, les inquisiteurs chassent les ');
        LAdd('autres religions d''une de vos villes.'#10);
        LAdd('Une ville suit la religion de la majorit'#130' de ses habitants et en re'#135'oit les croyances de fid'#138'le.'#10#10);
        LAdd('La foi ach'#138'te missionnaires, inquisiteurs et proph'#138'tes (menu Religions du monde).');
      End;
    5 :
      Begin
        LAdd('Personnages illustres (touche J). Sp'#130'cialistes, merveilles et politiques donnent des points ; ');
        LAdd('neuf sortes de personnages naissent quand la jauge est pleine.'#10#10);
        LAdd('Savant : acad'#130'mie ou d'#130'couverte. Ing'#130'nieur : manufacture ou production acc'#130'l'#130'r'#130'e. ');
        LAdd('Marchand : douane ou mission commerciale.'#10);
        LAdd('Artiste, '#130'crivain, musicien : une oeuvre dans un mus'#130'e, une biblioth'#138'que, un op'#130'ra, un temple ');
        LAdd('ou le palais (culture et tourisme), ou un '#131'ge d''or, un trait'#130', une tourn'#130'e.'#10);
        LAdd('G'#130'n'#130'ral et amiral : n'#130's des combats, ils donnent +15 % aux unit'#130's voisines.'#10);
        LAdd('Proph'#138'te : fonde ou renforce une religion, la propage ou b'#131'tit un lieu saint.'#10#10);
        LAdd('Les actions apparaissent dans le panneau de l''unit'#130' et dans l''annonce de naissance.');
      End;
    6 :
      Begin
        LAdd('Routes commerciales (touche K). Une caravane, ou un cargo dans un port, part d''une de vos ');
        LAdd('villes avec l''ordre Commerce.'#10'Vers l'''#130'tranger : or et science ; vers vos villes : ');
        LAdd('nourriture ou production. Une route dure 30 tours et son trajet est trac'#130' sur la carte.'#10);
        LAdd('Une route qui passe pr'#138's d''ennemis ou de barbares peut '#136'tre pill'#130'e.'#10#10);
        LAdd('Arch'#130'ologie : des sites de fouilles apparaissent ; l''arch'#130'ologue en tire un objet d''art ');
        LAdd('ou restaure un lieu de m'#130'moire.'#10#10);
        LAdd('Tourisme : oeuvres, merveilles, lieux de m'#130'moire et culture le produisent. Votre ');
        LAdd('influence sur une civilisation monte quand votre tourisme cumul'#130' d'#130'passe sa culture.'#10);
        LAdd('Libre passage, routes, religion commune et radio l''augmentent. Victoire culturelle : ');
        LAdd(#136'tre dominant aupr'#138's de toutes les autres civilisations.');
      End;
    7 :
      Begin
        LAdd('Congr'#138's mondial (touche X). Fond'#130' d'#138's la Renaissance, il vote des r'#130'solutions : ');
        LAdd('programmes des arts ou de la science, jeux mondiaux, embargo, interdiction d''un luxe...'#10);
        LAdd('Les d'#130'l'#130'gu'#130's viennent de chaque civilisation, des cit'#130's-'#144'tats alli'#130'es, de l''h'#147'te et ');
        LAdd('des merveilles. Avec la Mondialisation, le vote des Nations unies donne la victoire diplomatique.'#10#10);
        LAdd('Barbares. Leurs campements et leurs troupes suivent les '#138'res. Ils pillent les cases ');
        LAdd('am'#130'nag'#130'es et volent de l''or ; les campements c'#147'tiers lancent des navires pirates.'#10);
        LAdd('Chaque barbare abattu rapporte une prime ; d'#130'truire un campement aussi.'#10#10);
        LAdd('Options : sc'#138'nes de combat (vignette anim'#130'e de vos combats) et musique d'''#130'poque.');
      End;
  Else
    Begin
      LAdd('Souris : clic sur une unit'#130' pour la choisir, clic ou clic droit sur une case pour y aller ');
      LAdd('ou attaquer, double-clic sur une ville pour l''ouvrir, glisser pour d'#130'placer la carte.'#10#10);
      LAdd('Entr'#130'e : tour suivant     N : unit'#130' suivante     Fl'#138'ches : d'#130'filer'#10);
      LAdd('B : fonder une ville     F : fortifier     S : veille     Espace : passer'#10);
      LAdd('R : route     I : am'#130'nagement     A : ouvrier automatique     E : explorer'#10);
      LAdd('U : am'#130'liorer     H : soigner     C : centrer     Suppr : dissoudre'#10);
      LAdd('+ et - : zoom     G : grille     Y : rendements     T : technologies'#10);
      LAdd('O : politiques     L : religions     J : personnages     K : commerce     X : Congr'#138's'#10);
      LAdd('F1 : aide     F2 : enregistrer     F3 : charger     F4 : empire     F5 : villes'#10);
      LAdd('F6 : unit'#130's     F7 : dirigeants     F8 : merveilles     F9 : victoires');
    End;
  End;
End;

Procedure AboutText;
Begin
  LClr;
  LAdd('Imperium'#10'Jeu original de strat'#130'gie 4X au tour par tour pour OS2-Zero.'#10#10);
  LAdd('Carte hexagonale g'#130'n'#130'r'#130'e (sept types de mondes), quinze civilisations, cit'#130's-'#144'tats, ');
  LAdd('barbares, 72 unit'#130's dessin'#130'es en escouades de figurines, navires gr'#130'ement'#130's, villes qui ');
  LAdd('changent avec les '#138'res, intelligence artificielle, diplomatie avec des dirigeants anim'#130's qui ');
  LAdd('parlent, 37 merveilles du monde dessin'#130'es et cinq victoires.'#10#10);
  LAdd('Sylvain Maltais (support@gladir.com)'#10'https://www.gladir.com/os2-0');
End;

Procedure SoonText(S : String);
Begin
  LClr;
  LAdd(S + ' : cette partie du jeu arrive dans une prochaine version d''Imperium.'#10#10);
  LAdd('Les donn'#130'es sont d'#130'j'#133' pr'#130'vues dans la partie (politiques, religion, grands personnages, ');
  LAdd('routes commerciales).');
End;

{ ---- dessin de la boite ouverte ---- }

{ ---- merveilles du monde : images dessinees, liste, annonce ----
  Chaque merveille a une petite scene dessinee en unites de 64 x 48 (WbX,
  WbY : coin, WSc : echelle 1 a 3) : ciel, sol, puis le monument (formes
  pleines, contour noir aux grandes echelles). }

Const
  DK_WONDERS = 20; DK_WONNEW = 21; DK_VICT = 22;
  DK_POLICY = 23; DK_RELIG = 24; DK_PANTH = 25; DK_RELFOUND = 26; DK_GREAT = 27; DK_GPNEW = 28;
  DK_TRADE = 29; DK_VOTE = 30; DK_IDEO = 31; DK_BATTLE = 32; DK_CONGRESS = 33;
  WPAGE = 12;
  NWOND = B_LASTWONDER - B_FIRSTWONDER + 1;


Function WX(X : LongInt) : LongInt;
Begin
  WX := WbX + X * WSc;
End;

Function WY(Y : LongInt) : LongInt;
Begin
  WY := WbY + Y * WSc;
End;

{ rectangle plein en unites (bornes incluses) }
Procedure WR(X1, Y1, X2, Y2, Cl : LongInt);
Begin
  Rect(WX(X1), WY(Y1), WX(X2 + 1) - 1, WY(Y2 + 1) - 1, Cl);
End;

Procedure WOR(X1, Y1, X2, Y2, Cl : LongInt);
Begin
  If WSc >= 2 Then Rect(WX(X1) - 1, WY(Y1) - 1, WX(X2 + 1), WY(Y2 + 1), C_BLACK);
  WR(X1, Y1, X2, Y2, Cl);
End;

Procedure WT(X1, Y1, X2, Y2, X3, Y3, Cl : LongInt);
Begin
  Tri2(WX(X1), WY(Y1), WX(X2), WY(Y2), WX(X3), WY(Y3), Cl);
End;

Procedure WOT(X1, Y1, X2, Y2, X3, Y3, Cl : LongInt);
Begin
  If WSc >= 2 Then
  Begin
    OL := 1; OTri(WX(X1), WY(Y1), WX(X2), WY(Y2), WX(X3), WY(Y3), Cl); OL := 0;
  End
  Else WT(X1, Y1, X2, Y2, X3, Y3, Cl);
End;

Procedure WL(X1, Y1, X2, Y2, Cl : LongInt);
Begin
  ThickLine(WX(X1), WY(Y1), WX(X2), WY(Y2), WSc, Cl);
End;

Procedure WO(Cx, Cy, Rx, Ry, Cl : LongInt);
Begin
  If WSc >= 2 Then Oval(WX(Cx), WY(Cy), Rx * WSc + 1, Ry * WSc + 1, C_BLACK);
  Oval(WX(Cx), WY(Cy), Rx * WSc, Ry * WSc, Cl);
End;

{ demi-ovale (coupole) : haut d'une ellipse }
Procedure WDome(Cx, Cy, Rx, Ry, Cl : LongInt);
Var Dy, W, R2 : LongInt;
Begin
  Rx := Rx * WSc; Ry := MaxI(1, Ry * WSc);
  Cx := WX(Cx); Cy := WY(Cy);
  For Dy := -Ry To 0 Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256) Div (Ry * 16);
    If WSc >= 2 Then Rect(Cx - W - 1, Cy + Dy - 1, Cx + W + 1, Cy + Dy, C_BLACK);
  End;
  For Dy := -Ry To 0 Do
  Begin
    W := Rx * ISqrt(Ry * Ry * 256 - Dy * Dy * 256) Div (Ry * 16);
    R2 := W Div 3;
    Rect(Cx - W, Cy + Dy, Cx + W, Cy + Dy, Cl);
    If W > 2 Then Rect(Cx - W + 1, Cy + Dy, Cx - W + R2 Div 2 + 1, Cy + Dy, CR(R_WHITE, 7));
  End;
End;

Procedure WCol(X, Y1, Y2, Cl : LongInt);
Begin
  WOR(X, Y1, X + 1, Y2, Cl);
End;

{ fond : ciel (jour, soir ou espace) et sol }
Procedure WSky(Kind, GroundR : LongInt);
Begin
  Case Kind Of
    0 : VGrad(WX(0), WY(0), WX(64) - 1, WY(36), R_CYAN, 4, 7);
    1 : VGrad(WX(0), WY(0), WX(64) - 1, WY(36), R_ORANGE, 3, 7);
    2 : Begin
          Rect(WX(0), WY(0), WX(64) - 1, WY(48) - 1, CR(R_BLACK, 1));
          Stars(WX(0), WY(0), WX(64) - 1, WY(48) - 1, 18 * WSc, 77);
        End;
  End;
  If GroundR >= 0 Then VGrad(WX(0), WY(36), WX(64) - 1, WY(48) - 1, GroundR, 5, 3);
End;

Procedure WSun(X, Y : LongInt);
Begin
  Disc(WX(X), WY(Y), 3 * WSc, CR(R_GOLD, 7));
  Disc(WX(X), WY(Y), 2 * WSc, C_YELLOW);
End;

Procedure WCloud(X, Y : LongInt);
Begin
  Oval(WX(X), WY(Y), 5 * WSc, 2 * WSc, CR(R_WHITE, 7));
  Oval(WX(X + 3), WY(Y - 1), 3 * WSc, 2 * WSc, CR(R_WHITE, 7));
End;

Procedure WWater(Y : LongInt);
Var K : LongInt;
Begin
  VGrad(WX(0), WY(Y), WX(64) - 1, WY(48) - 1, R_OCEAN, 5, 3);
  For K := 0 To 6 Do
    WL(K * 10 + 2, Y + 3 + (K Mod 3) * 3, K * 10 + 6, Y + 3 + (K Mod 3) * 3, CR(R_COAST, 7));
End;

{ temple a colonnes et fronton }
Procedure WTemple(X1, X2, Y1, Y2, NCol, Cl : LongInt);
Var K, W : LongInt;
Begin
  WOR(X1 - 2, Y2, X2 + 2, Y2 + 2, CR(R_WHITE, 5));
  WOR(X1 - 1, Y1, X2 + 1, Y1 + 2, Cl);
  W := (X2 - X1) Div MaxI(1, NCol - 1);
  For K := 0 To NCol - 1 Do WCol(X1 + K * W - 1, Y1 + 3, Y2 - 1, CR(R_WHITE, 6));
  WOT(X1 - 3, Y1, X2 + 3, Y1, (X1 + X2) Div 2, Y1 - 6, Cl);
End;

{ personnage-statue stylise (tete, corps, bras) }
Procedure WStatue(Cx, Y, H, Rm, Arm : LongInt);
Begin
  WOR(Cx - 4, Y + H - 4, Cx + 4, Y + H, CR(R_ROCK, 4));                    { socle }
  WOT(Cx - 4, Y + H - 4, Cx + 4, Y + H - 4, Cx, Y + 6, CR(Rm, 4));         { toge }
  WO(Cx, Y + 4, 2, 2, CR(Rm, 5));                                          { tete }
  Case Arm Of
    0 : Begin WL(Cx + 2, Y + 9, Cx + 5, Y, CR(Rm, 5)); WO(Cx + 5, Y - 1, 1, 2, C_YELLOW); End;  { flambeau }
    1 : Begin WL(Cx - 2, Y + 9, Cx - 9, Y + 8, CR(Rm, 5)); WL(Cx + 2, Y + 9, Cx + 9, Y + 8, CR(Rm, 5)); End;
    2 : WL(Cx + 2, Y + 10, Cx + 6, Y + 14, CR(Rm, 5));
  End;
End;

Procedure WMinaret(X, Y1, Y2, Cl : LongInt);
Begin
  WOR(X, Y1, X + 1, Y2, Cl);
  WOT(X - 1, Y1, X + 2, Y1, X, Y1 - 4, Cl);
End;

Procedure WPagodaRoof(Cx, Y, W, Cl : LongInt);
Begin
  WOT(Cx - W - 2, Y + 3, Cx + W + 2, Y + 3, Cx, Y - 2, Cl);
  WL(Cx - W - 3, Y + 3, Cx - W - 1, Y + 1, Cl);
  WL(Cx + W + 3, Y + 3, Cx + W + 1, Y + 1, Cl);
End;

Procedure WOnion(Cx, Y, R, Cl : LongInt);
Begin
  WO(Cx, Y, R, R, Cl);
  WOT(Cx - R + 1, Y - R + 1, Cx + R - 1, Y - R + 1, Cx, Y - R - 3, Cl);
End;

Procedure WonderPic(X, Y, B, Sc : LongInt);
Var K, J, Ws : LongInt;
Begin
  WbX := X; WbY := Y; WSc := Sc;
  SetClip(X, Y, X + 64 * Sc - 1, Y + 48 * Sc - 1);
  OL := 0;
  Case B Of
    52 : Begin { pyramides }
           WSky(1, R_SAND); WSun(50, 9);
           WOT(4, 40, 30, 40, 17, 18, CR(R_SAND, 6)); WT(17, 18, 30, 40, 20, 40, CR(R_SAND, 4));
           WOT(24, 40, 60, 40, 42, 12, CR(R_SAND, 6)); WT(42, 12, 60, 40, 47, 40, CR(R_SAND, 4));
           For K := 1 To 5 Do WL(42 - K * 3, 12 + K * 5, 42 + K * 3, 12 + K * 5, CR(R_SAND, 3));
         End;
    53 : Begin { cercle de pierres }
           WSky(0, R_GRASS); WCloud(14, 8);
           For K := 0 To 4 Do
           Begin
             J := 6 + K * 12;
             WOR(J, 24 + Abs(2 - K), J + 2, 39, CR(R_ROCK, 5)); WOR(J + 6, 24 + Abs(2 - K), J + 8, 39, CR(R_ROCK, 4));
             WOR(J - 1, 21 + Abs(2 - K), J + 9, 23 + Abs(2 - K), CR(R_ROCK, 6));
           End;
         End;
    54, 80 : Begin { bibliotheque, galerie : grand edifice a colonnes }
           WSky(0, R_PLAINS); WCloud(48, 7);
           If B = 54 Then WTemple(10, 54, 18, 38, 7, CR(R_WHITE, 6))
           Else
           Begin
             WOR(4, 16, 60, 38, CR(R_SAND, 6));
             For K := 0 To 8 Do WOR(6 + K * 6, 22, 8 + K * 6, 37, CR(R_WHITE, 6));
             WOR(2, 13, 62, 16, CR(R_ROOF, 4));
           End;
           If B = 54 Then For K := 0 To 2 Do WOR(26 + K * 5, 30, 28 + K * 5, 37, CR(R_WHEAT, 6));
         End;
    55 : Begin { jardins suspendus }
           WSky(1, R_SAND); WSun(52, 8);
           For K := 0 To 3 Do
           Begin
             WOR(8 + K * 6, 38 - K * 7, 56 - K * 6, 41 - K * 7, CR(R_SAND, 5 - K Mod 2));
             For J := 0 To 5 - K Do WO(11 + K * 6 + J * 8, 37 - K * 7, 3, 2, CR(R_FOLI, 4 + J Mod 2));
           End;
           WL(32, 10, 32, 38, CR(R_CYAN, 6));
         End;
    56 : Begin { colosse sur le port }
           WSky(0, -1); WWater(36); WSun(10, 8);
           WOR(4, 36, 20, 40, CR(R_ROCK, 4)); WOR(44, 36, 60, 40, CR(R_ROCK, 4));
           WL(18, 36, 28, 22, CR(R_ORANGE, 4)); WL(46, 36, 36, 22, CR(R_ORANGE, 4));
           WOT(26, 24, 38, 24, 32, 10, CR(R_ORANGE, 5));
           WO(32, 8, 3, 3, CR(R_ORANGE, 5));
           WL(36, 14, 44, 4, CR(R_ORANGE, 5)); WO(44, 3, 1, 2, C_YELLOW);
         End;
    57 : Begin { grand phare }
           WSky(1, -1); WWater(36);
           WOR(18, 30, 46, 40, CR(R_WHITE, 5));
           WOR(23, 16, 41, 30, CR(R_WHITE, 6));
           WOR(27, 6, 37, 16, CR(R_WHITE, 7));
           WO(32, 4, 3, 3, C_YELLOW);
           If (Tick Div 8) Mod 2 = 0 Then Begin WL(35, 4, 62, 0, CR(R_GOLD, 7)); WL(29, 4, 2, 0, CR(R_GOLD, 7)); End;
         End;
    58 : Begin { grande muraille }
           WSky(0, R_GRASS); WCloud(46, 6);
           WOT(0, 40, 26, 40, 12, 18, CR(R_GRASS, 3)); WOT(22, 40, 64, 40, 44, 14, CR(R_GRASS, 4));
           For K := 0 To 15 Do
           Begin
             J := 30 - Abs(K * 4 - 26) Div 2 - (K Mod 3);
             WOR(K * 4, J, K * 4 + 3, J + 5, CR(R_ROCK, 5));
             If K Mod 2 = 0 Then WR(K * 4, J - 2, K * 4 + 1, J - 1, CR(R_ROCK, 5));
           End;
           WOR(28, 18, 34, 26, CR(R_ROCK, 4)); WOT(27, 18, 35, 18, 31, 14, CR(R_ROOF, 3));
         End;
    59 : Begin { cathedrale gothique }
           WSky(0, R_ROCK); WCloud(10, 6);
           WOR(12, 14, 22, 40, CR(R_ROCK, 5)); WOR(42, 14, 52, 40, CR(R_ROCK, 5));
           WOR(22, 22, 42, 40, CR(R_ROCK, 6));
           WOT(21, 22, 43, 22, 32, 12, CR(R_ROCK, 6));
           WO(32, 27, 4, 4, CR(R_BLUE, 5)); WO(32, 27, 2, 2, CR(R_RED, 5));
           WOT(28, 40, 36, 40, 32, 32, CR(R_WOOD, 2));
           For K := 0 To 1 Do Begin WOR(14 + K * 30, 18, 15 + K * 30, 24, CR(R_BLUE, 3)); WOR(19 + K * 30, 18, 20 + K * 30, 24, CR(R_BLUE, 3)); End;
         End;
    60 : Begin { cite des montagnes }
           WSky(0, R_GRASS); WCloud(50, 10);
           WOT(-4, 44, 40, 44, 20, 6, CR(R_ROCK, 4)); WOT(20, 44, 68, 44, 46, 14, CR(R_ROCK, 5));
           For K := 0 To 4 Do WOR(14 + K * 2, 30 + K * 2, 52 - K * 2, 31 + K * 2, CR(R_GRASS, 4 + K Mod 2));
           For K := 0 To 3 Do WOR(20 + K * 7, 25, 24 + K * 7, 29, CR(R_ROCK, 6));
         End;
    61, 72 : Begin { coupole et minarets }
           If B = 61 Then WSky(1, R_GREEN) Else WSky(0, R_SAND);
           If B = 61 Then Begin K := CR(R_WHITE, 7); J := CR(R_WHITE, 5); End Else Begin K := CR(R_PINK, 5); J := CR(R_RED, 4); End;
           WOR(16, 26, 48, 40, J);
           WDome(32, 26, 11, 13, K);
           WMinaret(6, 14, 40, K); WMinaret(56, 14, 40, K);
           If B = 72 Then Begin WMinaret(12, 20, 40, K); WMinaret(50, 20, 40, K); End;
           WOR(28, 30, 36, 40, CR(R_WOOD, 2));
           If B = 61 Then WWater(42);
         End;
    62 : Begin { tour de fer }
           WSky(1, R_GRASS);
           WL(14, 42, 30, 6, CR(R_STEEL, 3)); WL(50, 42, 34, 6, CR(R_STEEL, 3));
           WL(20, 42, 31, 8, CR(R_STEEL, 4)); WL(44, 42, 33, 8, CR(R_STEEL, 4));
           WOR(19, 28, 45, 29, CR(R_STEEL, 4)); WOR(25, 18, 39, 19, CR(R_STEEL, 4));
           For K := 0 To 5 Do WL(16 + K * 2, 40 - K * 6, 48 - K * 2, 40 - K * 6, CR(R_STEEL, 2));
           WL(32, 6, 32, 0, CR(R_STEEL, 5));
         End;
    63, 83 : Begin { statue au flambeau, statue aux bras ouverts }
           If B = 63 Then Begin WSky(0, -1); WWater(38); WOR(22, 34, 42, 40, CR(R_ROCK, 5)); WStatue(32, 6, 28, R_GREEN, 0); End
           Else Begin WSky(1, -1); WOT(-6, 48, 70, 48, 32, 28, CR(R_JUNGLE, 3)); WStatue(32, 8, 24, R_WHITE, 1); End;
         End;
    64 : Begin { tour de l'horloge }
           WSky(0, R_ROCK); WCloud(50, 8);
           WOR(26, 12, 38, 42, CR(R_SAND, 5));
           WO(32, 18, 4, 4, CR(R_WHITE, 7));
           WL(32, 18, 32, 15, C_BLACK); WL(32, 18, 34, 19, C_BLACK);
           WOT(25, 12, 39, 12, 32, 2, CR(R_STEEL, 3));
           For K := 0 To 3 Do WOR(28, 26 + K * 4, 36, 27 + K * 4, CR(R_SAND, 3));
           WOR(4, 30, 26, 42, CR(R_SAND, 4)); WOR(38, 30, 60, 42, CR(R_SAND, 4));
         End;
    65, 77 : Begin { theatre }
           WSky(1, R_DIRT);
           If B = 65 Then
           Begin
             WOR(8, 14, 56, 42, CR(R_PURPLE, 3));
             WOR(10, 16, 54, 24, CR(R_RED, 5));
             For K := 0 To 10 Do If ((K + Tick Div 6) Mod 2) = 0 Then WR(11 + K * 4, 15, 12 + K * 4, 15, C_YELLOW) Else WR(11 + K * 4, 25, 12 + K * 4, 25, C_YELLOW);
             For K := 0 To 2 Do WOR(16 + K * 12, 30, 24 + K * 12, 42, CR(R_GOLD, 5));
           End
           Else
           Begin
             WO(32, 30, 26, 12, CR(R_WOOD, 4)); WO(32, 30, 18, 8, CR(R_DIRT, 3));
             WOR(6, 18, 58, 30, CR(R_WHITE, 6));
             For K := 0 To 8 Do WOR(8 + K * 6, 18, 8 + K * 6, 30, CR(R_WOOD, 2));
             WOT(4, 18, 60, 18, 32, 10, CR(R_WHEAT, 4));
           End;
         End;
    66, 87 : Begin { satellite, station spatiale }
           WSky(2, -1);
           WO(10, 44, 16, 10, CR(R_OCEAN, 5)); WO(6, 42, 6, 3, CR(R_GREEN, 4));
           If B = 66 Then
           Begin
             WOR(26, 18, 40, 26, CR(R_STEEL, 6));
             WOR(10, 20, 24, 24, CR(R_BLUE, 4)); WOR(42, 20, 56, 24, CR(R_BLUE, 4));
             WO(33, 16, 4, 2, CR(R_STEEL, 3));
           End
           Else
           Begin
             WOR(20, 20, 46, 24, CR(R_STEEL, 6)); WOR(30, 14, 34, 32, CR(R_STEEL, 5));
             For K := 0 To 1 Do Begin WOR(8 + K * 40, 10, 16 + K * 40, 34, CR(R_BLUE, 4)); WL(16 + K * 32, 22, 20 + K * 26, 22, CR(R_STEEL, 4)); End;
           End;
           If (Tick Div 10) Mod 2 = 0 Then Pix(WX(33), WY(13), C_RED);
         End;
    67 : Begin WSky(0, R_PLAINS); WCloud(12, 8); WTemple(8, 56, 16, 38, 9, CR(R_WHITE, 6)); WOR(30, 24, 34, 37, CR(R_GOLD, 5)); End;
    68 : Begin { mausolee : colonnes et toit en gradins }
           WSky(1, R_SAND);
           WOR(14, 30, 50, 40, CR(R_WHITE, 5));
           For K := 0 To 5 Do WCol(16 + K * 6, 18, 29, CR(R_WHITE, 7));
           For K := 0 To 3 Do WOR(14 + K * 4, 14 - K * 2, 50 - K * 4, 17 - K * 2, CR(R_SAND, 6 - K Mod 2));
           WOR(30, 2, 34, 7, CR(R_GOLD, 5));
         End;
    69 : Begin { statue assise }
           WSky(0, R_PLAINS);
           WTemple(10, 54, 10, 40, 2, CR(R_WHITE, 6));
           WOR(24, 30, 40, 38, CR(R_GOLD, 4)); WOT(26, 30, 38, 30, 32, 14, CR(R_GOLD, 6)); WO(32, 13, 3, 3, CR(R_GOLD, 6));
           WL(38, 22, 42, 30, CR(R_GOLD, 6));
         End;
    70 : Begin { oracle : temple sur la falaise, fumees }
           WSky(1, -1);
           WOT(-4, 48, 50, 48, 18, 22, CR(R_ROCK, 4)); WOR(0, 40, 64, 47, CR(R_ROCK, 3));
           WTemple(8, 28, 14, 24, 4, CR(R_WHITE, 6));
           For K := 0 To 2 Do WO(38 + K * 6, 16 - K * 4 - (Tick Div 9) Mod 3, 3 + K, 2, CR(R_WHITE, 5));
         End;
    71 : Begin { armee de terre cuite }
           WSky(0, R_DIRT);
           For J := 0 To 2 Do
             For K := 0 To 6 Do
             Begin
               Ws := 6 + K * 8 + J * 2;
               WOR(Ws, 22 + J * 7, Ws + 3, 27 + J * 7, CR(R_ORANGE, 3 + J));
               WO(Ws + 1, 20 + J * 7, 1, 1, CR(R_ORANGE, 4 + J));
             End;
         End;
    73 : Begin { pyramide a degres }
           WSky(0, R_JUNGLE);
           For K := 0 To 4 Do WOR(8 + K * 5, 38 - K * 5, 56 - K * 5, 42 - K * 5, CR(R_ROCK, 4 + K Mod 2));
           WOR(29, 10, 35, 41, CR(R_ROCK, 6));
           WOR(27, 8, 37, 14, CR(R_ROCK, 5)); WOR(30, 10, 34, 14, C_BLACK);
           WO(8, 30, 5, 6, CR(R_JUNGLE, 4)); WO(58, 30, 5, 6, CR(R_JUNGLE, 4));
         End;
    74 : Begin { temple aux tours en bouton de lotus }
           WSky(1, -1); WWater(38);
           WOR(8, 28, 56, 38, CR(R_SAND, 4));
           For K := 0 To 4 Do
           Begin
             J := 12 + K * 10; Ws := 14 + Abs(2 - K) * 4;
             WO(J, Ws + 6, 3, 8, CR(R_SAND, 5)); WOT(J - 2, Ws, J + 2, Ws, J, Ws - 6, CR(R_SAND, 5));
           End;
         End;
    75 : Begin { palais aux arcades }
           WSky(1, R_SAND);
           WOR(4, 18, 60, 40, CR(R_ORANGE, 4));
           For K := 0 To 6 Do Begin WOR(7 + K * 8, 28, 11 + K * 8, 40, CR(R_DIRT, 2)); WO(9 + K * 8, 28, 2, 2, CR(R_DIRT, 2)); End;
           WOR(26, 8, 38, 18, CR(R_ORANGE, 5));
           For K := 0 To 6 Do WR(5 + K * 8, 16, 7 + K * 8, 17, CR(R_ORANGE, 5));
         End;
    76 : Begin { observatoire }
           WSky(2, R_GRASS);
           WOR(18, 26, 46, 40, CR(R_WHITE, 5));
           WDome(32, 26, 12, 12, CR(R_STEEL, 5));
           WL(32, 20, 46, 8, CR(R_STEEL, 3)); WOR(30, 18, 34, 20, C_BLACK);
           WO(52, 8, 2, 2, CR(R_WHITE, 7));
         End;
    78 : Begin { forteresse aux bulbes }
           WSky(0, R_TUNDRA); WCloud(54, 6);
           WOR(2, 28, 62, 40, CR(R_RED, 3));
           For K := 0 To 9 Do WR(3 + K * 6, 26, 5 + K * 6, 27, CR(R_RED, 3));
           WOR(26, 18, 38, 28, CR(R_WHITE, 6)); WOnion(32, 14, 5, CR(R_GOLD, 6));
           WOR(12, 20, 18, 28, CR(R_RED, 4)); WOnion(15, 17, 3, CR(R_GREEN, 5));
           WOR(46, 20, 52, 28, CR(R_RED, 4)); WOnion(49, 17, 3, CR(R_BLUE, 5));
         End;
    79 : Begin { cite interdite }
           WSky(1, R_ROCK);
           WOR(10, 32, 54, 40, CR(R_RED, 4));
           WPagodaRoof(32, 28, 24, CR(R_GOLD, 5));
           WOR(16, 20, 48, 28, CR(R_RED, 5));
           WPagodaRoof(32, 16, 18, CR(R_GOLD, 6));
           For K := 0 To 4 Do WR(18 + K * 7, 34, 20 + K * 7, 40, CR(R_RED, 2));
         End;
    81 : Begin { porte monumentale }
           WSky(0, R_ROCK);
           WOR(6, 16, 58, 20, CR(R_SAND, 6));
           For K := 0 To 5 Do WOR(8 + K * 9, 21, 12 + K * 9, 40, CR(R_SAND, 5));
           WOR(26, 10, 38, 15, CR(R_STEEL, 3)); WO(32, 8, 3, 2, CR(R_STEEL, 3));
         End;
    82 : Begin { chateau sur la colline }
           WSky(0, -1); WOT(-8, 48, 72, 48, 32, 22, CR(R_FOLI, 4));
           WOR(20, 16, 44, 34, CR(R_WHITE, 7));
           For K := 0 To 2 Do
           Begin
             J := 18 + K * 12;
             WOR(J, 8 + (K Mod 2) * 4, J + 4, 26, CR(R_WHITE, 6));
             WOT(J - 1, 8 + (K Mod 2) * 4, J + 5, 8 + (K Mod 2) * 4, J + 2, 1 + (K Mod 2) * 4, CR(R_BLUE, 4));
           End;
           For K := 0 To 3 Do WR(23 + K * 5, 20, 24 + K * 5, 22, CR(R_BLUE, 2));
         End;
    84 : Begin { opera aux coques }
           WSky(1, -1); WWater(36);
           WOR(6, 32, 58, 36, CR(R_SAND, 5));
           WOT(10, 32, 26, 32, 22, 12, CR(R_WHITE, 7)); WOT(22, 32, 40, 32, 36, 8, CR(R_WHITE, 7));
           WOT(36, 32, 54, 32, 50, 14, CR(R_WHITE, 6));
         End;
    85 : Begin { pentagone vu d'en haut }
           WSky(0, R_GRASS);
           PtClr;
           For K := 0 To 4 Do Pt(WX(32) + ICos(K * 205 - 256) * 20 * WSc Div 16384, WY(26) + ISin(K * 205 - 256) * 16 * WSc Div 16384);
           If WSc >= 2 Then OL := 1;
           OPoly(CR(R_ROCK, 6)); OL := 0;
           PtClr;
           For K := 0 To 4 Do Pt(WX(32) + ICos(K * 205 - 256) * 9 * WSc Div 16384, WY(26) + ISin(K * 205 - 256) * 7 * WSc Div 16384);
           PolyFill(CR(R_GRASS, 4));
         End;
    86 : Begin { reseau mondial : globe et liaisons }
           WSky(2, -1);
           WO(32, 24, 16, 16, CR(R_OCEAN, 5));
           WO(26, 18, 6, 5, CR(R_GREEN, 4)); WO(38, 30, 5, 6, CR(R_GREEN, 4));
           For K := 0 To 5 Do
             WL(32 + ICos(K * 170 + Tick * 4) * 18 Div 16384, 24 + ISin(K * 170 + Tick * 4) * 18 Div 16384,
                32 + ICos(K * 170 + 400 + Tick * 4) * 18 Div 16384, 24 + ISin(K * 170 + 400 + Tick * 4) * 18 Div 16384, C_CYAN);
         End;
    88 : Begin { grand collisionneur : anneau et faisceaux }
           WSky(0, R_GRASS);
           WO(32, 36, 26, 8, CR(R_STEEL, 5)); WO(32, 36, 22, 5, CR(R_GRASS, 4));
           K := (Tick * 16) Mod 1024;
           Disc(WX(32) + ICos(K) * 24 * WSc Div 16384, WY(36) + ISin(K) * 6 * WSc Div 16384, WSc + 1, C_YELLOW);
           Disc(WX(32) - ICos(K) * 24 * WSc Div 16384, WY(36) - ISin(K) * 6 * WSc Div 16384, WSc + 1, C_CYAN);
           WOR(44, 14, 58, 30, CR(R_WHITE, 6)); WOR(46, 18, 56, 20, CR(R_BLUE, 4));
         End;
  Else
    Begin
      WSky(0, R_GRASS);
      WTemple(16, 48, 18, 38, 5, CR(R_WHITE, 6));
    End;
  End;
  NoClip;
  If Sc >= 2 Then Frame2(X - 1, Y - 1, X + 64 * Sc, Y + 48 * Sc, C_BLACK);
End;

{ texte des effets d'un batiment, d'apres ses tables }
Function BldEffects(B : LongInt) : String;
Var S : String;
  Procedure Add(V : LongInt; N : String; Pc : Boolean);
  Begin
    If V = 0 Then Exit;
    If S <> '' Then S := S + ', ';
    S := S + '+' + IStr(V);
    If Pc Then S := S + ' %';
    S := S + ' ' + N;
  End;
Begin
  S := '';
  Add(BYield[B, 0], 'nourriture', False); Add(BYield[B, 1], 'production', False);
  Add(BYield[B, 2], 'or', False); Add(BYield[B, 3], 'science', False);
  Add(BYield[B, 4], 'culture', False); Add(BYield[B, 5], 'foi', False);
  Add(BYield[B, 6], 'bonheur', False);
  Add(BPct[B, BPC_PROD], 'production', True); Add(BPct[B, BPC_GOLD], 'or', True);
  Add(BPct[B, BPC_SCI], 'science', True); Add(BPct[B, BPC_CULT], 'culture', True);
  If BPct[B, BPC_DEF] > 0 Then Add(BPct[B, BPC_DEF] Div 10, 'd'#130'fense', False);
  Add(BPct[B, BPC_HP], 'PV de la ville', False); Add(BPct[B, BPC_XP], 'exp'#130'rience', True);
  If B = 56 Then S := S + ', +1 or par case d''eau';
  If S = '' Then S := 'aucun effet direct';
  BldEffects := S;
End;

{ etat d'une merveille vu par le joueur P }
Function WonderState(B, P : LongInt; Var Cl : LongInt) : String;
Var Cn, K : LongInt;
Begin
  Cn := BldOwner[B];
  If Cn >= 0 Then
  Begin
    If C^[Cn].Own = P Then Cl := C_GREEN Else Cl := C_RED;
    If (P >= 0) And (C^[Cn].Own <> P) And (Rel^[P, C^[Cn].Own].Met = 0) Then WonderState := 'Achev'#130'e (civilisation inconnue)'
    Else WonderState := C^[Cn].Name + ' (' + PlName(C^[Cn].Own) + ')';
    Exit;
  End;
  If Cn = -2 Then
  Begin
    Cl := C_DIM; WonderState := 'D'#130'truite'; Exit;
  End;
  If P >= 0 Then
    For K := 0 To NC - 1 Do
      If (C^[K].Alive <> 0) And (C^[K].Own = P) And (C^[K].BuildK = BK_BLD) And (C^[K].BuildI = B) Then
      Begin
        Cl := C_GOLD; WonderState := 'En chantier : ' + C^[K].Name; Exit;
      End;
  If (P >= 0) And HasTech(P, BTech[B]) Then Begin Cl := C_TEXT; WonderState := 'Disponible'; End
  Else Begin Cl := C_DIM; WonderState := 'Requiert : ' + TechName[BTech[B]]; End;
End;

Procedure DrawWonders;
Var K, B, X, Y, Cl, P, N, Mine, Done : LongInt; S : String;
Begin
  DlgFrame('Merveilles du monde', 620, 404);
  P := HumanP;
  Mine := 0; Done := 0;
  For B := B_FIRSTWONDER To B_LASTWONDER Do
    If BldOwner[B] >= 0 Then
    Begin
      Inc(Done);
      If C^[BldOwner[B]].Own = P Then Inc(Mine);
    End;
  DTx(14, 30, IStr(Done) + ' merveilles achev'#130'es sur ' + IStr(NWOND) + ', dont ' + IStr(Mine) + ' '#133' vous.', C_TEXT);
  DTx(DlgW - 110, 30, 'Page ' + IStr(DlgPage + 1) + ' / ' + IStr((NWOND + WPAGE - 1) Div WPAGE), C_DIM);
  { vignettes : 4 colonnes x 3 rangees }
  For K := 0 To WPAGE - 1 Do
  Begin
    B := B_FIRSTWONDER + DlgPage * WPAGE + K;
    If B > B_LASTWONDER Then Break;
    X := 12 + (K Mod 4) * 150; Y := 46 + (K Div 4) * 81;
    If B = WonSel Then Rect(DlgX + X - 2, DlgY + Y - 2, DlgX + X + 145, DlgY + Y + 78, C_GOLD);
    Sunken(X, Y, X + 143, Y + 76, C_PAPER);
    WonderPic(DlgX + X + 4, DlgY + Y + 4, B, 1);
    DTx(X + 72, Y + 4, Fit(EraName[TechEra[BTech[B]]], 9), C_DIM);
    S := WonderState(B, P, Cl);
    If (BldOwner[B] >= 0) And (P >= 0) And (C^[BldOwner[B]].Own <> P) And (Rel^[P, C^[BldOwner[B]].Own].Met = 0) Then DTx(X + 72, Y + 22, 'Inconnue', Cl)
    Else If BldOwner[B] >= 0 Then DTx(X + 72, Y + 22, Fit(PlName(C^[BldOwner[B]].Own), 9), Cl)
    Else If Cl = C_GOLD Then DTx(X + 72, Y + 22, 'Chantier', Cl)
    Else If Cl = C_TEXT Then DTx(X + 72, Y + 22, 'Libre', Cl)
    Else DTx(X + 72, Y + 22, Fit(TechName[BTech[B]], 9), Cl);
    DTx(X + 4, Y + 56, Fit(BName[B], 17), C_TITLE);
    BtAdd(X, Y, X + 143, Y + 76, B_LIST + B);
  End;
  { detail de la merveille choisie }
  B := WonSel;
  If (B < B_FIRSTWONDER) Or (B > B_LASTWONDER) Then B := B_FIRSTWONDER;
  Y := 292;
  Sunken(10, Y, DlgW - 12, DlgH - 38, C_PAPER);
  WonderPic(DlgX + 16, DlgY + Y + 6, B, 1);
  DTxB(88, Y + 4, BName[B], C_TITLE);
  DTx(88, Y + 20, EraName[TechEra[BTech[B]]] + ' ; ' + TechName[BTech[B]] + ' ; co'#150't ' + IStr(BCost[B]), C_DIM);
  S := WonderState(B, P, Cl);
  DTx(88, Y + 36, Fit(S, 62), Cl);
  DTx(88, Y + 52, Fit('Effets : ' + BldEffects(B) + '.', 64), C_TEXT);
  DBtn(10, DlgH - 32, 130, DlgH - 10, '< Pr'#130'c'#130'dente', B_PREV, DlgPage > 0);
  DBtn(136, DlgH - 32, 256, DlgH - 10, 'Suivante >', B_NEXT, (DlgPage + 1) * WPAGE < NWOND);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

Procedure WondersClick(B : LongInt);
Begin
  If (B = B_PREV) And (DlgPage > 0) Then Dec(DlgPage);
  If (B = B_NEXT) And ((DlgPage + 1) * WPAGE < NWOND) Then Inc(DlgPage);
  If (B >= B_LIST + B_FIRSTWONDER) And (B <= B_LIST + B_LASTWONDER) Then Begin WonSel := B - B_LIST; PlaySnd(SN_CLICK); End;
End;

{ annonce d'une merveille achevee (file d'attente, montree au joueur) }
Procedure WonderQueue(B, P : LongInt);
Begin
  If (HumanP < 0) Or (TestMode <> 0) Then Exit;
  If (P <> HumanP) And (Rel^[HumanP, P].Met = 0) Then Exit;
  If WonQN < 8 Then Begin WonQ[WonQN] := B + 1000 * P; Inc(WonQN); End;
End;

Procedure WonderNext;
Var K : LongInt;
Begin
  If WonQN <= 0 Then Exit;
  WonNew := WonQ[0] Mod 1000; WonNewP := WonQ[0] Div 1000;
  For K := 1 To WonQN - 1 Do WonQ[K - 1] := WonQ[K];
  Dec(WonQN);
  WonNewC := BldOwner[WonNew];
  WonT0 := Tick;
  OpenDlg(DK_WONNEW);
  PlaySnd(SN_BUILD);
End;

Procedure DrawWonderNew;
Var K, X, Y, R : LongInt; S : String;
Begin
  DlgFrame('Merveille du monde', 470, 330);
  X := DlgX + (DlgW - 192) Div 2; Y := DlgY + 32;
  { rayons dores autour de l'image }
  For K := 0 To 11 Do
  Begin
    R := (K * 85 + (Tick - WonT0) * 3) Mod 1024;
    ThickLine(X + 96, Y + 72, X + 96 + ICos(R) * 150 Div 16384, Y + 72 + ISin(R) * 95 Div 16384, 3, CR(R_GOLD, 6));
  End;
  Rect(X - 4, Y - 4, X + 195, Y + 147, CR(R_GOLD, 5));
  WonderPic(X, Y, WonNew, 3);
  If (Tick - WonT0) Mod 20 < 10 Then Sparkle(X + 180, Y + 10, 6, C_WHITE) Else Sparkle(X + 12, Y + 130, 5, C_WHITE);
  CText(DlgX + DlgW Div 2, DlgY + 186, BName[WonNew], C_TITLE);
  If WonNewP = HumanP Then S := 'Votre peuple a achev'#130' cette merveille'
  Else S := PlName(WonNewP) + ' a achev'#130' cette merveille';
  If (WonNewC >= 0) And (WonNewC < NC) Then S := S + ' '#133' ' + C^[WonNewC].Name;
  S := S + ' (' + EraName[TechEra[BTech[WonNew]]] + ').';
  K := Wrap(16, 208, 54, 2, S, C_TEXT);
  K := Wrap(16, 244, 54, 2, 'Effets : ' + BldEffects(WonNew) + '.', C_DIM);
  If WonNewP = HumanP Then S := '~Magnifique !' Else S := '~Dommage...';
  DBtn(DlgW Div 2 - 60, DlgH - 32, DlgW Div 2 + 60, DlgH - 10, S, B_OK, True);
End;

{ ---- progression vers la victoire ---- }

{ embleme d'un type de victoire (32 x 32 a l'echelle 1) }
Procedure VictEmblem(X, Y, Kind, Sc : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  Cx := X + 16 * Sc; Cy := Y + 16 * Sc;
  Disc(Cx, Cy, 15 * Sc + 1, C_BLACK);
  Case Kind Of
    WK_DOM :
      Begin
        Disc(Cx, Cy, 15 * Sc, CR(R_RED, 4));
        ThickLine(Cx - 9 * Sc, Cy + 9 * Sc, Cx + 9 * Sc, Cy - 9 * Sc, 2 * Sc, CR(R_STEEL, 6));
        ThickLine(Cx + 9 * Sc, Cy + 9 * Sc, Cx - 9 * Sc, Cy - 9 * Sc, 2 * Sc, CR(R_STEEL, 6));
        Rect(Cx - 3 * Sc, Cy - 3 * Sc, Cx + 3 * Sc, Cy + 3 * Sc, CR(R_GOLD, 6));
      End;
    WK_SCI :
      Begin
        Disc(Cx, Cy, 15 * Sc, CR(R_BLUE, 2));
        Stars(Cx - 12 * Sc, Cy - 12 * Sc, Cx + 12 * Sc, Cy + 12 * Sc, 6 * Sc, 5);
        Oval(Cx, Cy - 2 * Sc, 3 * Sc, 9 * Sc, CR(R_WHITE, 7));
        Tri2(Cx - 6 * Sc, Cy + 8 * Sc, Cx - 2 * Sc, Cy + 2 * Sc, Cx - 2 * Sc, Cy + 8 * Sc, CR(R_RED, 5));
        Tri2(Cx + 6 * Sc, Cy + 8 * Sc, Cx + 2 * Sc, Cy + 2 * Sc, Cx + 2 * Sc, Cy + 8 * Sc, CR(R_RED, 5));
        Disc(Cx, Cy - 4 * Sc, Sc + 1, CR(R_CYAN, 6));
        Oval(Cx, Cy + 10 * Sc, 2 * Sc, 3 * Sc, CR(R_ORANGE, 7));
      End;
    WK_CULT :
      Begin
        Disc(Cx, Cy, 15 * Sc, CR(R_PURPLE, 4));
        Oval(Cx - 4 * Sc, Cy, 6 * Sc, 7 * Sc, CR(R_WHITE, 7));
        Oval(Cx + 5 * Sc, Cy + 2 * Sc, 6 * Sc, 7 * Sc, CR(R_GOLD, 6));
        Disc(Cx - 6 * Sc, Cy - 2 * Sc, Sc, C_BLACK); Disc(Cx - 2 * Sc, Cy - 2 * Sc, Sc, C_BLACK);
        Disc(Cx + 3 * Sc, Cy, Sc, C_BLACK); Disc(Cx + 7 * Sc, Cy, Sc, C_BLACK);
        ThickLine(Cx - 6 * Sc, Cy + 3 * Sc, Cx - 2 * Sc, Cy + 3 * Sc, Sc, C_BLACK);
        ThickLine(Cx + 3 * Sc, Cy + 6 * Sc, Cx + 7 * Sc, Cy + 6 * Sc, Sc, C_BLACK);
      End;
    WK_DIPLO :
      Begin
        Disc(Cx, Cy, 15 * Sc, CR(R_CYAN, 5));
        Ring(Cx, Cy, 9 * Sc, CR(R_WHITE, 7)); Ring(Cx, Cy, 5 * Sc, CR(R_WHITE, 7));
        Line(Cx - 9 * Sc, Cy, Cx + 9 * Sc, Cy, CR(R_WHITE, 7)); Line(Cx, Cy - 9 * Sc, Cx, Cy + 9 * Sc, CR(R_WHITE, 7));
        For K := 0 To 6 Do
        Begin
          Disc(Cx + ICos(256 + K * 85) * 12 * Sc Div 16384, Cy + ISin(256 + K * 85) * 12 * Sc Div 16384, Sc + 1, CR(R_GREEN, 6));
          Disc(Cx - ICos(256 + K * 85) * 12 * Sc Div 16384, Cy + ISin(256 + K * 85) * 12 * Sc Div 16384, Sc + 1, CR(R_GREEN, 6));
        End;
      End;
  Else
    Begin
      Disc(Cx, Cy, 15 * Sc, CR(R_GOLD, 5));
      PtClr;
      For K := 0 To 9 Do
        If K Mod 2 = 0 Then Pt(Cx + ICos(K * 102 - 256) * 12 * Sc Div 16384, Cy + ISin(K * 102 - 256) * 12 * Sc Div 16384)
        Else Pt(Cx + ICos(K * 102 - 256) * 5 * Sc Div 16384, Cy + ISin(K * 102 - 256) * 5 * Sc Div 16384);
      PolyFill(CR(R_WHITE, 7));
    End;
  End;
End;

Procedure VBar(X, Y, W, V, Mx, Cl : LongInt);
Var F : LongInt;
Begin
  Rect(DlgX + X, DlgY + Y, DlgX + X + W, DlgY + Y + 7, C_BLACK);
  Rect(DlgX + X + 1, DlgY + Y + 1, DlgX + X + W - 1, DlgY + Y + 6, C_LGRAY);
  F := Clamp(V * (W - 2) Div MaxI(1, Mx), 0, W - 2);
  If F > 0 Then Rect(DlgX + X + 1, DlgY + Y + 1, DlgX + X + F, DlgY + Y + 6, Cl);
End;

Procedure DrawVict;
Var P, K, Y, N, Caps, CapT, X, Tl, Kc : LongInt; Known : Boolean; S : String;
  Ord2 : Array[0..MAXCIV - 1] Of LongInt;
Begin
  DlgFrame('Progression vers la victoire', 620, 404);
  CapT := 0;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And ((C^[K].Flags And CF_ORIGCAP) <> 0) And (C^[K].OrigOwn < MAXCIV) Then Inc(CapT);
  { en-tetes : les cinq victoires }
  For K := 1 To 5 Do
  Begin
    X := 150 + (K - 1) * 92;
    VictEmblem(DlgX + X + 26, DlgY + 28, K, 1);
    CText(DlgX + X + 42, DlgY + 64, WinName[K], C_TITLE);
  End;
  { ordre : le joueur d'abord, puis les autres civilisations }
  N := 0;
  If (HumanP >= 0) And (HumanP < MAXCIV) Then Begin Ord2[0] := HumanP; N := 1; End;
  For P := 0 To MAXCIV - 1 Do
    If (P <> HumanP) And (P < NCivs) Then Begin Ord2[N] := P; Inc(N); End;
  Sunken(10, 80, DlgW - 12, 80 + 8 + N * 30, C_PAPER);
  For K := 0 To N - 1 Do
  Begin
    P := Ord2[K];
    Y := 86 + K * 30;
    Known := (P = HumanP) Or (HumanP < 0) Or (Rel^[HumanP, P].Met <> 0);
    If Not Known Then
    Begin
      DTx(16, Y + 6, 'Civilisation inconnue', C_DIM);
      Continue;
    End;
    If Pl[P].Alive = 0 Then
    Begin
      DTx(16, Y + 6, Fit(PlName(P), 16), C_DIM); DTx(150, Y + 6, 'an'#130'antie', C_DIM);
      Continue;
    End;
    If P = HumanP Then Tl := C_TITLE Else Tl := C_TEXT;
    DTxB(16, Y, Fit(PlName(P), 16), Tl);
    DTx(16, Y + 14, Fit(CivLeader[Pl[P].Civ], 16), C_DIM);
    Caps := 0;
    For X := 0 To NC - 1 Do
      If (C^[X].Alive <> 0) And ((C^[X].Flags And CF_ORIGCAP) <> 0) And (C^[X].OrigOwn < MAXCIV) And (C^[X].Own = P) Then Inc(Caps);
    { domination }
    VBar(150, Y + 2, 84, Caps, MaxI(1, CapT), CR(R_RED, 5));
    DTx(150, Y + 12, IStr(Caps) + '/' + IStr(CapT) + ' capit.', C_DIM);
    { science }
    VBar(242, Y + 2, 84, ShipParts(P) + Ord(CivHasBld(P, B_APOLLO)), NSHIP + 1, CR(R_BLUE, 5));
    If CivHasBld(P, B_APOLLO) Then S := IStr(ShipParts(P)) + '/' + IStr(NSHIP) + ' pi'#138'ces'
    Else S := IStr(CountTechs(P)) + ' techs';
    DTx(242, Y + 12, S, C_DIM);
    { culture }
    Kc := 0;
    For X := 0 To MAXCIV - 1 Do
      If (X <> P) And (Pl[X].Alive <> 0) Then Inc(Kc);
    VBar(334, Y + 2, 84, InflCount(P), MaxI(1, Kc), CR(R_PURPLE, 5));
    DTx(334, Y + 12, 'infl. ' + IStr(InflCount(P)) + '/' + IStr(Kc), C_DIM);
    { diplomatie }
    VBar(426, Y + 2, 84, Delegates(P), VoteNeedNow, CR(R_CYAN, 5));
    DTx(426, Y + 12, IStr(Delegates(P)) + '/' + IStr(VoteNeedNow) + ' voix', C_DIM);
    { score }
    CalcScore(P);
    VBar(518, Y + 2, 84, Pl[P].Score, 1500, CR(R_GOLD, 5));
    DTx(518, Y + 12, IStr(Pl[P].Score) + ' pts', C_DIM);
  End;
  Y := 96 + N * 30;
  If CongressOpen Then
  Begin
    S := 'Nations unies : prochain vote au tour ' + IStr((Turn Div 10 + 1) * 10);
    If VoteCount > 0 Then S := S + ' ; dernier vote : ' + PlName(VoteTop) + ', ' + IStr(VoteV[VoteTop]) + ' voix sur ' + IStr(VoteNeed);
  End
  Else If CgOn <> 0 Then S := 'Congr'#138's mondial (h'#147'te : ' + PlName(CgHost) + ') ; le vote des Nations unies viendra avec la Mondialisation.'
  Else S := 'Congr'#138's mondial : il sera fond'#130' '#133' la Renaissance ; les Nations unies voteront avec la Mondialisation.';
  K := Wrap(14, Y, 74, 2, S, C_TEXT);
  K := Wrap(14, Y + 34, 74, 3, 'Science : programme spatial puis 4 pi'#138'ces du vaisseau dans la capitale. Culture : '#136'tre ' +
    'dominant (tourisme) aupr'#138's de toutes les autres civilisations. Score : le plus haut en 2050 (encore ' + IStr(MaxI(0, MaxTurn - Turn)) + ' tours).', C_DIM);
  DBtn(DlgW - 110, DlgH - 32, DlgW - 12, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ---- ecran de fin de partie : le dirigeant du vainqueur, l'embleme de la
  victoire, le bilan ---- }

Function EndQuote(Mine : Boolean) : String;
Begin
  If Winner < 0 Then EndQuote := 'Notre peuple n''est plus... Puisse l''histoire se souvenir de nous.'
  Else If Mine Then
    Case WinKind Of
      WK_DOM : EndQuote := 'Toutes les capitales du monde ont pli'#130' devant nous. Notre empire est sans rival !';
      WK_SCI : EndQuote := 'Notre vaisseau file vers les '#130'toiles. Le savoir de notre peuple a vaincu la nuit !';
      WK_CULT : EndQuote := 'Le monde entier lit nos livres, chante nos airs et admire nos merveilles !';
      WK_DIPLO : EndQuote := 'Les nations m''ont choisi pour les guider. La paix portera notre nom !';
    Else EndQuote := 'L''histoire retiendra que notre civilisation fut la plus grande de toutes !';
    End
  Else
    Case WinKind Of
      WK_DOM : EndQuote := 'Votre capitale est '#133' moi, comme toutes les autres. Inclinez-vous !';
      WK_SCI : EndQuote := 'Pendant que vous regardiez vos champs, mon peuple a conquis les '#130'toiles !';
      WK_CULT : EndQuote := 'Vos enfants chantent mes chansons. Ma culture a gagn'#130' sans un seul soldat.';
      WK_DIPLO : EndQuote := 'Le monde m''a '#130'lu. Vous auriez d'#150' vous faire plus d''amis...';
    Else EndQuote := 'Les livres d''histoire parleront de moi. De vous ? Une note en bas de page.';
    End;
End;

Procedure DrawEnd;
Var S : String; K, Px, Py, Who, Mood, P, Nc2, Ch : LongInt; Mine : Boolean;
Begin
  DlgFrame('Fin de la partie', 610, 404);
  Mine := (Winner = HumanP) And (HumanP >= 0);
  P := Winner;
  If P < 0 Then P := HumanP;
  If P < 0 Then P := 0;
  Who := Pl[P].Civ;
  If Winner < 0 Then Mood := MO_SAD Else If Mine Then Mood := MO_HAPPY Else Mood := MO_MOCK;
  Px := DlgX + 16; Py := DlgY + 36;
  PorClipH := PORH;
  PorFrame(Px, Py);
  If DlgSel = 0 Then Begin DlgT0End := Tick; DlgSel := 1; End;
  Ch := (Tick - DlgT0End) * 2;
  DrawPortrait(Px, Py, Who, Mood, Ord(Ch < 90));
  { titre et embleme }
  If Mine Then DTxB(256, 34, 'Victoire !', C_GREEN) Else DTxB(256, 34, 'D'#130'faite', C_RED);
  If (Winner >= 0) And (WinKind >= 1) And (WinKind <= 5) Then
  Begin
    VictEmblem(DlgX + DlgW - 84, DlgY + 30, WinKind, 2);
    DTx(256, 52, 'Victoire : ' + WinName[WinKind], C_TITLE);
  End;
  If Mine Then
  Begin
    If WinKind = WK_DOM Then S := 'Vous dominez le monde : votre empire est le seul '#133' garder sa capitale.'
    Else If WinKind = WK_SCI Then S := 'Votre vaisseau spatial a quitt'#130' la Terre : victoire scientifique.'
    Else If WinKind = WK_CULT Then S := 'Votre culture rayonne sur tous les peuples : victoire culturelle.'
    Else If WinKind = WK_DIPLO Then S := 'Le Congr'#138's mondial vous a '#130'lu '#133' sa t'#136'te : victoire diplomatique.'
    Else S := 'Votre civilisation l''emporte aux points '#133' la fin des temps.';
  End
  Else If Winner >= 0 Then S := PlName(Winner) + ' (' + CivLeader[Pl[Winner].Civ] + ') remporte la partie.'
  Else S := 'Votre civilisation a disparu de l''histoire.';
  K := Wrap(256, 72, 34, 3, S, C_TEXT);
  { paroles du dirigeant }
  Bubble(DlgX + 256, DlgY + 124, DlgX + DlgW - 16, DlgY + 200, DlgY + 150);
  K := WrapAbs(DlgX + 268, DlgY + 132, 38, 4, Ch, EndQuote(Mine), C_BLACK);
  { bilan du joueur }
  If HumanP >= 0 Then
  Begin
    CalcScore(HumanP);
    Nc2 := 0;
    For K := 0 To NC - 1 Do If (C^[K].Alive <> 0) And (C^[K].Own = HumanP) Then Inc(Nc2);
    Sunken(256, 212, DlgW - 14, 292, C_PAPER);
    DTx(264, 218, 'Votre bilan (' + PlName(HumanP) + ')', C_TITLE);
    DTx(264, 236, 'Score : ' + IStr(Pl[HumanP].Score) + '    Tour : ' + IStr(Turn) + ' (' + YearStr(Turn) + ')', C_TEXT);
    DTx(264, 254, 'Villes : ' + IStr(Nc2) + '    Merveilles : ' + IStr(CountWorldWonders(HumanP)), C_TEXT);
    DTx(264, 272, 'Technologies : ' + IStr(CountTechs(HumanP)) + '    Culture : ' + IStr(Pl[HumanP].Cult), C_TEXT);
  End;
  DBtn(256, 306, DlgW - 14, 330, '~Progression des civilisations...', B_SEL, True);
  DBtn(16, DlgH - 34, 196, DlgH - 10, '~Nouvelle partie', B_NEWG, True);
  DBtn(204, DlgH - 34, 380, DlgH - 10, 'Regarder', B_WATCH, True);
  DBtn(388, DlgH - 34, DlgW - 14, DlgH - 10, '~Quitter', B_QUIT, True);
End;

{ ==================================================================== }
{ Partie 25 bis : ecrans de la phase 3 (carnet des politiques, religions }
{ du monde, personnages illustres, routes commerciales, Congres mondial) }
{ ==================================================================== }
{ Les ecrans a plusieurs pages sont des carnets a l'OS/2 : page blanche,
  reliure a spirale a gauche, onglets a droite, fleches de page et
  "Page n sur m" en bas. Les boutons ont les numeros B3_*. }

Const
  B3_TAB = 7000; B3_ITEM = 7100; B3_ACT = 7400; B3_PGPREV = 7490; B3_PGNEXT = 7491;

Var
  NbTab : Array[0..11] Of String[14];
  RfName, RfBf, RfBo : LongInt;           { choix de la fondation d'une religion }
  NbSel : LongInt;                        { politique ou principe choisi }

{ ---- carnet ---- }

{ singulier ou pluriel selon N }
Function Plur(N : LongInt; S1, S2 : String) : String;
Begin
  If (N = 1) Or (N = -1) Then Plur := S1 Else Plur := S2;
End;

{ ---- scene de combat (boite DK_BATTLE) ----
  Vignette de 300 x 160 : ciel, horizon et sol selon le terrain de la case
  attaquee (prairie, plaine, desert, neige, colline, foret, mer), les deux
  escouades dessinees a l'echelle 2 (navires a l'echelle 5/4), l'assaillant
  a gauche, le defenseur (ou les remparts et les maisons de la ville) a
  droite. Deroulement selon le temps T (images de la minuterie) :
  approche (T < 14), melee ou tir (14 a 34 : etincelles, poussiere,
  fumee, projectiles), puis issue (le vaincu palit et disparait dans la
  fumee) ; les barres de vie descendent pendant la melee. }

Procedure BtlCloud(X, Y, R : LongInt);
Begin
  Disc(X, Y, R, Col(R_WHITE, 7)); Disc(X + R, Y + 2, R - 1, Col(R_WHITE, 7));
  Disc(X - R, Y + 2, R - 2, Col(R_WHITE, 6)); Rect(X - R * 2 + 2, Y + 2, X + R * 2 - 1, Y + R - 1, Col(R_WHITE, 7));
End;

Procedure BtlBack(X0, Y0, W, H, Ter, T : LongInt);
Var K, Gc, Gc2, Y, X, S : LongInt;
Begin
  If Ter = BT_SNOW Then
  Begin
    Rect(X0, Y0, X0 + W - 1, Y0 + 50, Col(R_GRAY, 5));
    Rect(X0, Y0 + 50, X0 + W - 1, Y0 + 96, Col(R_GRAY, 6));
  End
  Else
  Begin
    Rect(X0, Y0, X0 + W - 1, Y0 + 34, Col(R_BLUE, 5));
    Rect(X0, Y0 + 34, X0 + W - 1, Y0 + 66, Col(R_BLUE, 6));
    Rect(X0, Y0 + 66, X0 + W - 1, Y0 + 96, Col(R_BLUE, 7));
    If Ter = BT_DESERT Then Disc(X0 + 240, Y0 + 22, 11, Col(R_GOLD, 7)) Else Disc(X0 + 250, Y0 + 20, 8, Col(R_GOLD, 7));
  End;
  BtlCloud(X0 + 50 + (T Div 6) Mod 40, Y0 + 18, 7);
  BtlCloud(X0 + 170 + (T Div 8) Mod 30, Y0 + 32, 5);
  Case Ter Of
    BT_SEA :
      Begin
        Rect(X0, Y0 + 90, X0 + W - 1, Y0 + H - 1, Col(R_OCEAN, 3));
        Rect(X0, Y0 + 90, X0 + W - 1, Y0 + 93, Col(R_OCEAN, 5));
        Rect(X0, Y0 + 120, X0 + W - 1, Y0 + H - 1, Col(R_OCEAN, 2));
        For K := 0 To 17 Do
        Begin
          X := X0 + ((K * 53 + T * (1 + K Mod 3)) Mod (W + 20)) - 10;
          Y := Y0 + 98 + (K * 7) Mod 56;
          Rect(X, Y, X + 6 + K Mod 4, Y, Col(R_OCEAN, 6));
        End;
        Exit;
      End;
    BT_DESERT : Begin Gc := Col(R_SAND, 5); Gc2 := Col(R_SAND, 3); End;
    BT_PLAINS : Begin Gc := Col(R_PLAINS, 4); Gc2 := Col(R_PLAINS, 2); End;
    BT_SNOW : Begin Gc := Col(R_WHITE, 6); Gc2 := Col(R_TUNDRA, 4); End;
    BT_HILL : Begin Gc := Col(R_GRASS, 3); Gc2 := Col(R_GRASS, 2); End;
  Else
    Begin Gc := Col(R_GRASS, 4); Gc2 := Col(R_GRASS, 2); End;
  End;
  { reliefs lointains }
  If Ter = BT_SNOW Then
  Begin
    Tri2(X0 + 10, Y0 + 96, X0 + 120, Y0 + 96, X0 + 64, Y0 + 44, Col(R_ROCK, 4));
    Tri2(X0 + 50, Y0 + 62, X0 + 78, Y0 + 62, X0 + 64, Y0 + 44, Col(R_WHITE, 7));
    Tri2(X0 + 140, Y0 + 96, X0 + 290, Y0 + 96, X0 + 214, Y0 + 52, Col(R_ROCK, 3));
    Tri2(X0 + 196, Y0 + 66, X0 + 232, Y0 + 66, X0 + 214, Y0 + 52, Col(R_WHITE, 7));
  End
  Else If Ter = BT_DESERT Then
  Begin
    Oval(X0 + 60, Y0 + 98, 80, 16, Col(R_SAND, 4)); Oval(X0 + 230, Y0 + 100, 90, 18, Col(R_SAND, 6));
  End
  Else
  Begin
    Oval(X0 + 50, Y0 + 98, 90, 20, Col(R_GRASS, 2)); Oval(X0 + 220, Y0 + 100, 110, 16, Col(R_FOLI, 3));
  End;
  Rect(X0, Y0 + 96, X0 + W - 1, Y0 + H - 1, Gc);
  If Ter = BT_HILL Then
  Begin
    Oval(X0 + 70, Y0 + 132, 110, 30, Gc2); Oval(X0 + 70, Y0 + 136, 106, 28, Gc);
  End;
  For K := 0 To 30 Do
  Begin
    X := X0 + (K * 37) Mod W; Y := Y0 + 100 + (K * 13) Mod 58;
    Rect(X, Y, X + 2 + K Mod 3, Y, Gc2);
  End;
  { arbres en lisiere }
  If (Ter = BT_FOREST) Or (Ter = BT_GRASS) Or (Ter = BT_HILL) Then
  Begin
    If Ter = BT_FOREST Then S := 7 Else S := 3;
    For K := 0 To S - 1 Do
      SprDraw(DecorSprite(DC_TREE, K Mod 3, 2), X0 + 20 + K * 300 Div S + (K * 17) Mod 20, Y0 + 98 + (K Mod 2) * 4, TeamT[0]);
  End;
End;

Function BtlStyle(E : LongInt) : LongInt;
Begin
  Case E Of
    0 : BtlStyle := HS_MUD;
    1 : BtlStyle := HS_CLASSIC;
    2 : BtlStyle := HS_MEDIEVAL;
    3 : BtlStyle := HS_RENAIS;
    4 : BtlStyle := HS_INDUS;
  Else BtlStyle := HS_MODERN;
  End;
End;

{ remparts et maisons de la ville assiegee, avec flammes si elle souffre }
Procedure BtlCity(X, Gy, E, P, Burn, T : LongInt);
Var K, St, Wc, Wc2 : LongInt;
Begin
  St := BtlStyle(E);
  For K := 0 To 4 Do
    SprDraw(DecorSprite(DC_HOUSE, St + 8 * Ord(K = 2) + 16 * K, 2), X - 34 + K * 20, Gy - 34 - (K Mod 2) * 6, TeamT[P]);
  If E >= 4 Then Begin Wc := Col(R_ROCK, 3); Wc2 := Col(R_ROCK, 5); End Else Begin Wc := Col(R_ROCK, 4); Wc2 := Col(R_ROCK, 6); End;
  Rect(X - 56, Gy - 30, X + 70, Gy, Wc);
  Rect(X - 56, Gy - 30, X + 70, Gy - 28, Wc2);
  For K := 0 To 12 Do Rect(X - 56 + K * 10, Gy - 36, X - 51 + K * 10, Gy - 30, Wc);
  { tours }
  Rect(X - 64, Gy - 48, X - 44, Gy, Wc2); Rect(X - 64, Gy - 48, X - 44, Gy - 46, Col(R_ROCK, 7));
  For K := 0 To 2 Do Rect(X - 64 + K * 8, Gy - 54, X - 60 + K * 8, Gy - 48, Wc2);
  Rect(X - 56, Gy - 38, X - 52, Gy - 30, C_BLACK);
  Rect(X + 46, Gy - 46, X + 64, Gy, Wc2);
  For K := 0 To 2 Do Rect(X + 46 + K * 7, Gy - 52, X + 49 + K * 7, Gy - 46, Wc2);
  { porte }
  Rect(X - 12, Gy - 18, X + 8, Gy, Col(R_WOOD, 1)); Disc(X - 2, Gy - 18, 10, Col(R_WOOD, 1));
  Rect(X - 12, Gy - 30, X + 8, Gy - 26, Wc);
  { banniere }
  Line(X + 55, Gy - 52, X + 55, Gy - 68, Col(R_WOOD, 2));
  Rect(X + 56, Gy - 68, X + 66, Gy - 62, TeamT[P, Col(R_TEAM1, 4)]);
  If Burn <> 0 Then
  Begin
    For K := 0 To 3 Do
    Begin
      Disc(X - 40 + K * 30, Gy - 34 - (T + K * 3) Mod 6, 4, Col(R_ORANGE, 6));
      Disc(X - 40 + K * 30, Gy - 37 - (T + K * 3) Mod 6, 2, Col(R_GOLD, 7));
      Disc(X - 38 + K * 30, Gy - 46 - (T * 2 + K * 5) Mod 18, 5, Col(R_GRAY, 3 + K Mod 3));
    End;
  End;
End;

{ etincelles, poussiere et fumee de la melee autour de (X, Y) }
Procedure BtlClash(X, Y, T, Guns : LongInt);
Var K, Px, Py : LongInt;
Begin
  For K := 0 To 5 Do
  Begin
    Px := X + ((T * 7 + K * 13) Mod 36) - 18;
    Py := Y - 10 - ((T * 5 + K * 11) Mod 34);
    If K Mod 2 = 0 Then Disc(Px, Py, 1 + K Mod 3, Col(R_GOLD, 7)) Else Pix(Px, Py, C_WHITE);
  End;
  Oval(X - 10, Y - 2, 18 + T Mod 6, 5, Col(R_DIRT, 5));
  Oval(X + 12, Y - 4, 12 + T Mod 4, 4, Col(R_DIRT, 6));
  If Guns <> 0 Then
    For K := 0 To 2 Do Disc(X - 20 + K * 20, Y - 30 - (T * 3 + K * 7) Mod 20, 5 + (T + K) Mod 4, Col(R_GRAY, 5 + K Mod 2));
End;

Procedure BtlNext;
Var J : LongInt;
Begin
  If BtlN <= 0 Then Exit;
  BtlCur := BtlQ[0];
  For J := 0 To BtlN - 2 Do BtlQ[J] := BtlQ[J + 1];
  Dec(BtlN);
  OpenDlg(DK_BATTLE);
  BtlT0 := Tick; BtlSnd := 0;
End;

Procedure DrawBattle;
Var X0, Y0, W, H, T, Ax, Dx, Fa, Fd, S, Gy, Za, Zd, Hp, V, Mid, Guns, K, Px, Py : LongInt;
  ADead, DDead, Naval : Boolean; St : String;
Begin
  DlgFrame('Combat', 340, 296);
  X0 := DlgX + 20; Y0 := DlgY + 30; W := 300; H := 160;
  T := Tick - BtlT0;
  If T < 0 Then T := 0;
  If BtlKeep <> 0 Then T := T Mod 72;
  If BtlFige > 0 Then T := BtlFige;
  If (T >= 14) And (BtlSnd = 0) Then
  Begin
    BtlSnd := 1;
    If (BtlCur.Sea <> 0) Or (UnitEra(BtlCur.AT) >= 4) Then PlaySnd(SN_CANNON)
    Else If UnitEra(BtlCur.AT) >= 3 Then PlaySnd(SN_GUN)
    Else If BtlCur.Rng <> 0 Then PlaySnd(SN_ARROW)
    Else If UClass[BtlCur.AT] = UC_MOUNTED Then PlaySnd(SN_HORSE)
    Else PlaySnd(SN_SWORD);
  End;
  Naval := (BtlCur.Ter = BT_SEA) Or (BtlCur.Sea <> 0);
  If Naval Then Gy := Y0 + 128 Else Gy := Y0 + 136;
  SetClip(X0, Y0, X0 + W - 1, Y0 + H - 1);
  If Naval And (BtlCur.Cn < 0) Then BtlBack(X0, Y0, W, H, BT_SEA, T) Else BtlBack(X0, Y0, W, H, BtlCur.Ter, T);
  ADead := (BtlCur.AH1 = 0) And (T >= 34);
  DDead := (BtlCur.Cn < 0) And (BtlCur.DH1 = 0) And (T >= 34);
  Guns := Ord(UnitEra(BtlCur.AT) >= 3);
  { ville assiegee }
  If BtlCur.Cn >= 0 Then BtlCity(X0 + 222, Gy, BtlCur.Era, BtlCur.DO, Ord((T >= 18) And (BtlCur.CH1 < BtlCur.CH0)), T);
  { positions et images }
  Ax := X0 + 70; Dx := X0 + 228;
  If (BtlCur.Rng = 0) And (BtlCur.Cn < 0) Then Ax := Ax + MinI(T, 14) * 4
  Else If BtlCur.Rng = 0 Then Ax := Ax + MinI(T, 14) * 3;
  If T < 14 Then Fa := (T Div 3) Mod 4
  Else If T < 34 Then Begin If (T Div 3) Mod 2 = 0 Then Fa := 4 Else Fa := 1; End
  Else Fa := 0;
  If (BtlCur.Rng <> 0) And (T >= 14) Then Begin If T < 22 Then Fa := 4 Else Fa := 0; End;
  If (T >= 14) And (T < 34) And (BtlCur.Rng = 0) Then Begin If (T Div 3) Mod 2 = 1 Then Fd := 4 Else Fd := 2; End Else Fd := 0;
  If Naval Then
  Begin
    Fa := (T Div 3) Mod 4; Fd := (T Div 3 + 2) Mod 4;
    If (T >= 14) And (T < 30) And ((T Div 4) Mod 2 = 0) Then Fa := 4;
    If (T >= 18) And (T < 32) And ((T Div 4) Mod 2 = 1) And (BtlCur.Cn < 0) Then Fd := 4;
  End;
  If Naval Then Za := NZOOM Else Za := NZOOM + 1;
  Zd := Za;
  If (BtlCur.Cn < 0) And TypeNaval(BtlCur.DT) Then Zd := NZOOM;
  { defenseur (sur terre, une seconde ligne plus petite en arriere) }
  If (BtlCur.Cn < 0) And Not (DDead And (T >= 46)) Then
  Begin
    If Not Naval And Not DDead Then
    Begin
      S := UnitSprite(UFig[BtlCur.DT], (Fd + 1) Mod 4, NZOOM, 1);
      SprDraw2(S, Dx + 40, Gy - 18, TeamT[BtlCur.DO], FogT);
    End;
    S := UnitSprite(UFig[BtlCur.DT], Fd, Zd, 1);
    If DDead Then SprDraw2(S, Dx, Gy + Ord(Naval) * ((T Div 5) Mod 2), TeamT[BtlCur.DO], FogT)
    Else SprDraw(S, Dx, Gy + Ord(Naval) * ((T Div 5) Mod 2), TeamT[BtlCur.DO]);
  End;
  { assaillant (et sa seconde ligne) }
  If Not (ADead And (T >= 46)) Then
  Begin
    If Not Naval And Not ADead Then
    Begin
      S := UnitSprite(UFig[BtlCur.AT], (Fa + 2) Mod 4, NZOOM, 0);
      SprDraw2(S, Ax - 44, Gy - 18, TeamT[BtlCur.AO], FogT);
    End;
    S := UnitSprite(UFig[BtlCur.AT], Fa, Za, 0);
    If ADead Then SprDraw2(S, Ax, Gy + Ord(Naval) * ((T Div 5 + 1) Mod 2), TeamT[BtlCur.AO], FogT)
    Else SprDraw(S, Ax, Gy + Ord(Naval) * ((T Div 5 + 1) Mod 2), TeamT[BtlCur.AO]);
  End;
  { projectiles du tir }
  If ((BtlCur.Rng <> 0) Or Naval) And (T >= 14) And (T < 30) Then
  Begin
    V := (T - 14) * 100 Div 16;
    Px := Ax + 30 + (Dx - Ax - 50) * V Div 100;
    Py := Gy - 40 - (V * (100 - V)) Div 60;
    If Guns <> 0 Then
    Begin
      Disc(Px, Py, 2, C_BLACK);
      If T < 18 Then Begin Disc(Ax + 34, Gy - 30, 6, Col(R_GRAY, 6)); Disc(Ax + 38, Gy - 30, 3, Col(R_GOLD, 7)); End;
    End
    Else
      For K := 0 To 2 Do Line(Px - 6 + K * 5, Py + K * 3, Px + K * 5, Py - 2 + K * 3, Col(R_WOOD, 2));
  End;
  { melee : etincelles et poussiere }
  Mid := (Ax + Dx) Div 2;
  If BtlCur.Cn >= 0 Then Mid := X0 + 160;
  If (T >= 14) And (T < 36) And (BtlCur.Rng = 0) And Not Naval Then BtlClash(Mid, Gy, T, Guns);
  If (T >= 22) And (T < 40) And ((BtlCur.Rng <> 0) Or Naval) Then
  Begin
    If BtlCur.Cn >= 0 Then Px := X0 + 200 Else Px := Dx;
    Disc(Px, Gy - 24, 4 + (T - 22) Div 2, Col(R_ORANGE, 6));
    Disc(Px, Gy - 24, 2 + (T - 22) Div 4, Col(R_GOLD, 7));
    Disc(Px - 6, Gy - 36 - (T - 22), 6, Col(R_GRAY, 5));
  End;
  { le vaincu disparait dans la fumee }
  If (T >= 34) And (ADead Or DDead) Then
  Begin
    If ADead Then Px := Ax Else Px := Dx;
    For K := 0 To 3 Do
      Disc(Px - 12 + K * 8, Gy - 10 - ((T - 34) * (2 + K Mod 2)) Mod 50, 6 + K Mod 3, Col(R_GRAY, 4 + K Mod 3));
  End;
  NoClip;
  Bevel(X0 - 1, Y0 - 1, X0 + W, Y0 + H, C_DGRAY, C_WHITE);
  { camps et barres de vie }
  V := Clamp(T - 14, 0, 20);
  DTxB(20, 196, Fit(UName[BtlCur.AT], 18), C_TEXT);
  DTx(20, 212, Fit(PlName(BtlCur.AO), 18), C_TEXT);
  Hp := BtlCur.AH0 + (BtlCur.AH1 - BtlCur.AH0) * V Div 20;
  VBar(20, 232, 140, Hp, 100, C_GREEN);
  If BtlCur.Cn >= 0 Then
  Begin
    DTxR(320, 196, Fit(C^[BtlCur.Cn].Name, 18), C_TEXT);
    Hp := BtlCur.CH0 + (BtlCur.CH1 - BtlCur.CH0) * V Div 20;
    VBar(180, 232, 140, Hp, CityMaxHP(BtlCur.Cn), C_RED);
  End
  Else
  Begin
    DTxR(320, 196, Fit(UName[BtlCur.DT], 18), C_TEXT);
    Hp := BtlCur.DH0 + (BtlCur.DH1 - BtlCur.DH0) * V Div 20;
    VBar(180, 232, 140, Hp, 100, C_GREEN);
  End;
  DTxR(320, 212, Fit(PlName(BtlCur.DO), 18), C_TEXT);
  If T >= 34 Then
  Begin
    Case BtlCur.Res Of
      1 : If BtlCur.AO = HumanP Then St := 'Victoire : l''ennemi est d'#130'truit !' Else St := 'Votre unit'#130' est d'#130'truite.';
      2 : If BtlCur.AO = HumanP Then St := 'D'#130'faite : votre unit'#130' est d'#130'truite.' Else St := 'Victoire : l''assaillant est repouss'#130' !';
      3 : If BtlCur.AO = HumanP Then St := 'La ville est prise !' Else St := 'Votre ville est tomb'#130'e !';
    Else
      St := 'Les deux camps survivent (-' + IStr(BtlCur.Dmg1) + ' / -' + IStr(BtlCur.Dmg2) + ').';
    End;
    DTxC(170, 244, St, C_TITLE);
  End;
  DBtn(DlgW - 110, DlgH - 30, DlgW - 14, DlgH - 8, 'Continuer', B_OK, True);
End;

Procedure NoteBook(Title : String; W, H, NT, Cur : LongInt);
Var K, Y, X1, Y1, X2, Y2, Tc : LongInt;
Begin
  DlgFrame(Title, W, H);
  X1 := 14; Y1 := 30; X2 := W - 104; Y2 := H - 46;
  { pages empilees, page courante }
  Rect(DlgX + X1 + 5, DlgY + Y1 + 5, DlgX + X2 + 5, DlgY + Y2 + 5, C_DGRAY);
  Rect(DlgX + X1 + 3, DlgY + Y1 + 3, DlgX + X2 + 3, DlgY + Y2 + 3, C_WHITE);
  Frame2(DlgX + X1 + 3, DlgY + Y1 + 3, DlgX + X2 + 3, DlgY + Y2 + 3, C_DGRAY);
  Rect(DlgX + X1, DlgY + Y1, DlgX + X2, DlgY + Y2, C_PAPER);
  Frame2(DlgX + X1, DlgY + Y1, DlgX + X2, DlgY + Y2, C_BLACK);
  { onglets a droite }
  For K := 0 To NT - 1 Do
  Begin
    Y := Y1 + 6 + K * 26;
    If K = Cur Then
    Begin
      Rect(DlgX + X2 - 1, DlgY + Y, DlgX + W - 14, DlgY + Y + 22, C_PAPER);
      Line(DlgX + X2, DlgY + Y, DlgX + W - 14, DlgY + Y, C_BLACK);
      Line(DlgX + X2, DlgY + Y + 22, DlgX + W - 14, DlgY + Y + 22, C_BLACK);
      Line(DlgX + W - 14, DlgY + Y, DlgX + W - 14, DlgY + Y + 22, C_BLACK);
      Tc := C_TITLE;
    End
    Else
    Begin
      Rect(DlgX + X2 + 4, DlgY + Y, DlgX + W - 16, DlgY + Y + 22, C_LGRAY);
      Bevel(DlgX + X2 + 4, DlgY + Y, DlgX + W - 16, DlgY + Y + 22, C_WHITE, C_DGRAY);
      Tc := C_TEXT;
    End;
    DTx(X2 + 9, Y + 4, Fit(NbTab[K], 10), Tc);
    BtAdd(X2 + 2, Y, W - 14, Y + 22, B3_TAB + K);
  End;
  { reliure a spirale }
  For Y := Y1 + 10 To Y2 - 6 Do
    If (Y - Y1 - 10) Mod 16 = 0 Then
    Begin
      Rect(DlgX + X1 + 7, DlgY + Y + 1, DlgX + X1 + 10, DlgY + Y + 4, C_DGRAY);
      Oval(DlgX + X1 + 1, DlgY + Y + 2, 8, 4, C_GRAY);
      Oval(DlgX + X1 + 1, DlgY + Y + 2, 6, 2, C_LGRAY);
      Line(DlgX + X1 - 7, DlgY + Y + 3, DlgX + X1 + 8, DlgY + Y + 1, C_BLACK);
    End;
  { pages }
  If NT > 1 Then
  Begin
    DTxR(X2 - 66, Y2 - 21, 'Page ' + IStr(Cur + 1) + ' sur ' + IStr(NT), C_DIM);
    DBtn(X2 - 60, Y2 - 24, X2 - 36, Y2 - 4, '<', B3_PGPREV, Cur > 0);
    DBtn(X2 - 30, Y2 - 24, X2 - 6, Y2 - 4, '>', B3_PGNEXT, Cur < NT - 1);
  End;
End;

{ case a cocher dessinee (sans bouton) }
Procedure TickBox(X, Y : LongInt; On, Avail : Boolean);
Var Fc : LongInt;
Begin
  If Avail Then Fc := C_WHITE Else Fc := C_LGRAY;
  Rect(DlgX + X, DlgY + Y, DlgX + X + 12, DlgY + Y + 12, Fc);
  Bevel(DlgX + X, DlgY + Y, DlgX + X + 12, DlgY + Y + 12, C_DGRAY, C_WHITE);
  If On Then
  Begin
    ThickLine(DlgX + X + 2, DlgY + Y + 6, DlgX + X + 5, DlgY + Y + 10, 2, C_GREEN);
    ThickLine(DlgX + X + 5, DlgY + Y + 10, DlgX + X + 11, DlgY + Y + 2, 2, C_GREEN);
  End;
End;

{ emblemes des branches de politiques (dessin original) }
Procedure BranchIcon(X, Y, B : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  Cx := DlgX + X + 18; Cy := DlgY + Y + 18;
  Disc(Cx, Cy, 18, Col(R_GOLD, 3));
  Disc(Cx, Cy, 16, Col(R_GOLD, 6));
  Case B Of
    BR_TRAD :
      Begin
        { couronne }
        Rect(Cx - 10, Cy + 2, Cx + 10, Cy + 7, Col(R_RED, 4));
        For K := 0 To 2 Do Tri2(Cx - 10 + K * 10, Cy + 2, Cx - 4 + K * 10, Cy + 2, Cx - 7 + K * 10 + 3, Cy - 9, Col(R_RED, 4));
      End;
    BR_LIB :
      Begin
        { flambeau }
        Rect(Cx - 2, Cy - 2, Cx + 2, Cy + 11, Col(R_WOOD, 4));
        Disc(Cx, Cy - 6, 5, Col(R_ORANGE, 6)); Disc(Cx, Cy - 8, 3, Col(R_GOLD, 7));
      End;
    BR_HON :
      Begin
        { epees croisees }
        ThickLine(Cx - 9, Cy - 9, Cx + 9, Cy + 9, 2, Col(R_STEEL, 6));
        ThickLine(Cx + 9, Cy - 9, Cx - 9, Cy + 9, 2, Col(R_STEEL, 6));
        Rect(Cx - 11, Cy + 7, Cx - 7, Cy + 11, Col(R_WOOD, 3)); Rect(Cx + 7, Cy + 7, Cx + 11, Cy + 11, Col(R_WOOD, 3));
      End;
    BR_PIETY :
      Begin
        { lampe et flamme }
        Oval(Cx, Cy + 5, 9, 4, Col(R_WOOD, 4));
        Disc(Cx, Cy - 3, 4, Col(R_ORANGE, 6)); Disc(Cx, Cy - 6, 2, Col(R_GOLD, 7));
      End;
    BR_PATRON :
      Begin
        { deux mains : poignee }
        Oval(Cx - 5, Cy, 7, 5, Col(R_SKIN, 5)); Oval(Cx + 5, Cy, 7, 5, Col(R_SKIN, 4));
      End;
    BR_AESTH :
      Begin
        { masque de theatre }
        Disc(Cx, Cy, 9, Col(R_WHITE, 7));
        Disc(Cx - 4, Cy - 2, 2, C_BLACK); Disc(Cx + 4, Cy - 2, 2, C_BLACK);
        Line(Cx - 4, Cy + 4, Cx + 4, Cy + 4, C_BLACK); Pix(Cx - 5, Cy + 3, C_BLACK); Pix(Cx + 5, Cy + 3, C_BLACK);
      End;
    BR_COMM :
      Begin
        { pieces d'or empilees }
        For K := 0 To 3 Do Oval(Cx, Cy + 7 - K * 4, 8, 3, Col(R_GOLD, 4 + K Mod 2));
      End;
    BR_EXPLO :
      Begin
        { rose des vents }
        Tri2(Cx, Cy - 12, Cx - 3, Cy, Cx + 3, Cy, Col(R_RED, 4));
        Tri2(Cx, Cy + 12, Cx - 3, Cy, Cx + 3, Cy, Col(R_BLUE, 3));
        Tri2(Cx - 12, Cy, Cx, Cy - 3, Cx, Cy + 3, Col(R_BLUE, 3));
        Tri2(Cx + 12, Cy, Cx, Cy - 3, Cx, Cy + 3, Col(R_BLUE, 3));
      End;
  Else
    Begin
      { atome }
      Disc(Cx, Cy, 3, Col(R_RED, 5));
      Ring(Cx, Cy, 11, Col(R_BLUE, 3));
      Oval(Cx, Cy, 11, 4, Col(R_BLUE, 4)); Oval(Cx, Cy, 9, 2, Col(R_GOLD, 6));
      Disc(Cx, Cy, 3, Col(R_RED, 5));
    End;
  End;
End;

{ ---- carnet des politiques sociales ---- }

Procedure DrawPolicy;
Var P, B, K, N, Y, Cst, Tc, Lv, Sel : LongInt; Av, Hv : Boolean; S : String;
Begin
  P := HumanP;
  For K := 0 To NBR - 1 Do NbTab[K] := BrName[K];
  NbTab[NBR] := 'Id'#130'ologie';
  If DlgPage > NBR Then DlgPage := 0;
  NoteBook('Politiques sociales', 620, 404, NBR + 1, DlgPage);
  Cst := PolicyCostOf(P);
  S := 'Culture : ' + IStr(Pl3[P].CultPool) + ' / ' + IStr(Cst) + ' (+' + IStr(Pl[P].CultRate) + ' par tour)';
  If Pl3[P].CultPool >= Cst Then Tc := C_GREEN Else Tc := C_DIM;
  B := DlgPage;
  Sel := NbSel;
  If B < NBR Then
  Begin
    BranchIcon(30, 36, B);
    DTxB(74, 36, BrName[B], C_TITLE);
    DTxR(500, 36, IStr(BranchCount(P, B)) + ' / 7', C_DIM);
    If Pl[P].Era < BrEra[B] Then DTx(74, 54, 'Disponible '#133' l'''#138're : ' + EraName[BrEra[B]], C_RED)
    Else K := Wrap(74, 54, 53, 2, BrText[B], C_TEXT);
    DTx(30, 88, S, Tc);
    If (Sel < B * NPB) Or (Sel >= B * NPB + NPB) Then Sel := -1;
    For K := 0 To NPB - 1 Do
    Begin
      N := B * NPB + K;
      Y := 108 + K * 32;
      Av := PolAvail(P, N);
      Hv := PolHas(P, N);
      If N = Sel Then Rect(DlgX + 26, DlgY + Y - 2, DlgX + 512, DlgY + Y + 29, C_SEL);
      TickBox(30, Y + 2, Hv, Av);
      If Hv Then Tc := C_GREEN Else If Av Then Tc := C_TEXT Else Tc := C_DIM;
      If K = 0 Then S := ' (ouverture)' Else If K = 6 Then S := ' (ach'#138'vement)' Else S := '';
      DTxB(50, Y - 1, PolName[N] + S, Tc);
      DTx(50, Y + 13, Fit(PolText[N], 58), C_DIM);
      If K < 6 Then BtAdd(26, Y - 2, 512, Y + 29, B3_ITEM + N);
    End;
    DBtn(30, 334, 200, 354, '~Adopter', B3_ACT + 10, (Sel >= 0) And PolAvail(P, Sel) And (Pl3[P].CultPool >= Cst));
  End
  Else
  Begin
    { ideologie }
    BranchIcon(30, 36, 9);
    DTxB(74, 36, 'Id'#130'ologie', C_TITLE);
    DTx(74, 54, S, Tc);
    If Pl3[P].Ideo < 0 Then
    Begin
      If IdeoReady(P) Then
      Begin
        K := Wrap(30, 84, 58, 2, 'Votre civilisation entre dans l'''#138're industrielle : choisissez une id'#130'ologie. Ce choix est d'#130'finitif.', C_TEXT);
        For K := 0 To NIDEO - 1 Do
        Begin
          Y := 126 + K * 64;
          DBtn(30, Y, 180, Y + 26, IdeoName[K], B3_ACT + K, True);
          N := Wrap(190, Y, 38, 3, IdeoText[K], C_DIM);
        End;
      End
      Else K := Wrap(30, 84, 58, 4, 'Les id'#130'ologies (D'#130'mocratie, Ordre, Autocratie) s''ouvrent '#133' l'''#138're industrielle. Chacune a douze principes en trois niveaux, pay'#130's avec la culture comme les politiques.', C_TEXT);
    End
    Else
    Begin
      DTxB(200, 36, IdeoName[Pl3[P].Ideo], C_TEXT);
      If IdeoUnh[P] > 0 Then DTx(300, 36, 'pression : -' + IStr(IdeoUnh[P]) + ' bonheur', C_RED);
      If (Sel < 0) Or (Sel >= NTEN) Then Sel := -1;
      Lv := 0;
      For K := 0 To NTEN - 1 Do
      Begin
        N := Pl3[P].Ideo * NTEN + K;
        Y := 80 + K * 20 + (TenLvl[K] - 1) * 8;
        If TenLvl[K] <> Lv Then
        Begin
          Lv := TenLvl[K];
          DTx(26, Y, 'N' + IStr(Lv), C_DIM);
        End;
        Av := TenAvail(P, K);
        Hv := ((Pl3[P].TenB Shr K) And 1) <> 0;
        If K = Sel Then Rect(DlgX + 50, DlgY + Y - 2, DlgX + 296, DlgY + Y + 17, C_SEL);
        TickBox(54, Y + 2, Hv, Av);
        If Hv Then Tc := C_GREEN Else If Av Then Tc := C_TEXT Else Tc := C_DIM;
        DTx(72, Y, Fit(TenName[N], 28), Tc);
        BtAdd(50, Y - 2, 296, Y + 17, B3_ITEM + 100 + K);
      End;
      { fiche du principe choisi }
      Sunken(306, 80, 510, 326, C_WHITE);
      If Sel >= 0 Then
      Begin
        N := Pl3[P].Ideo * NTEN + Sel;
        K := Wrap(312, 86, 24, 2, TenName[N], C_TITLE);
        DTx(312, 122, 'Niveau ' + IStr(TenLvl[Sel]), C_DIM);
        K := Wrap(312, 144, 24, 5, TenText[N], C_TEXT);
        If TenLvl[Sel] > 1 Then
          K := Wrap(312, 240, 24, 4, 'Il faut plus de principes du niveau ' + IStr(TenLvl[Sel] - 1) + ' que de ce niveau.', C_DIM);
      End
      Else K := Wrap(312, 86, 24, 6, 'Choisissez un principe dans la liste pour en lire l''effet.', C_DIM);
      DBtn(30, 334, 200, 354, '~Adopter', B3_ACT + 11, (Sel >= 0) And TenAvail(P, Sel) And (Pl3[P].CultPool >= Cst));
    End;
  End;
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Fermer', B_OK, True);
End;

Procedure ClickPolicy(B : LongInt);
Var P, N : LongInt;
Begin
  P := HumanP;
  If (B >= B3_TAB) And (B < B3_TAB + 12) Then Begin DlgPage := B - B3_TAB; NbSel := -1; End
  Else If B = B3_PGPREV Then Begin DlgPage := MaxI(0, DlgPage - 1); NbSel := -1; End
  Else If B = B3_PGNEXT Then Begin DlgPage := MinI(NBR, DlgPage + 1); NbSel := -1; End
  Else If (B >= B3_ACT) And (B < B3_ACT + NIDEO) Then
  Begin
    If IdeoReady(P) And (Pl3[P].Ideo < 0) Then ChooseIdeo(P, B - B3_ACT);
    NbSel := -1;
    PlaySnd(SN_TECH);
  End
  Else If (B >= B3_ITEM) And (B < B3_ITEM + 200) Then
  Begin
    N := B - B3_ITEM;
    If N >= 100 Then NbSel := N - 100 Else NbSel := N;
    PlaySnd(SN_CLICK);
  End
  Else If (B = B3_ACT + 10) Or (B = B3_ACT + 11) Then
  Begin
    If Pl3[P].CultPool < PolicyCostOf(P) Then
    Begin
      Status('Pas assez de culture : il faut ' + IStr(PolicyCostOf(P)) + ' points.');
      PlaySnd(SN_ERR);
      Exit;
    End;
    N := NbSel;
    If N < 0 Then Exit;
    If B = B3_ACT + 11 Then
    Begin
      If TenAvail(P, N) Then AdoptTenet(P, N, True) Else Exit;
      Status('Principe adopt'#130' : ' + TenName[Pl3[P].Ideo * NTEN + N] + '.');
    End
    Else
    Begin
      If PolAvail(P, N) Then AdoptPolicy(P, N, True) Else Exit;
      Status('Politique adopt'#130'e : ' + PolName[N] + '.');
    End;
    NbSel := -1;
    PlaySnd(SN_POLICY);
    BgDirty := True;
  End;
End;

{ ---- religions du monde ---- }

Function RelColor(N : LongInt) : LongInt;
Begin
  Case N Mod 12 Of
    0 : RelColor := R_BLUE;
    1 : RelColor := R_GREEN;
    2 : RelColor := R_ORANGE;
    3 : RelColor := R_RED;
    4 : RelColor := R_PURPLE;
    5 : RelColor := R_CYAN;
    6 : RelColor := R_GOLD;
    7 : RelColor := R_PINK;
    8 : RelColor := R_ROOF;
    9 : RelColor := R_GRASS;
    10 : RelColor := R_STEEL;
  Else RelColor := R_WOOD;
  End;
End;

{ embleme abstrait et original d'une religion (N : nom 0..11) : disque de
  couleur propre, et un motif parmi quatre (perles en couronne, rayons,
  double croissant, etoile de triangles), coeur dore }
Procedure RelSymbol(Cx, Cy, R, N : LongInt);
Var K, Np, Rm, A, X, Y, X2, Y2 : LongInt;
Begin
  Rm := RelColor(N);
  Disc(Cx, Cy, R, Col(Rm, 1));
  Disc(Cx, Cy, R - 2, Col(Rm, 4));
  Np := 3 + (N * 7) Mod 5;
  Case N Mod 4 Of
    0 :
      For K := 0 To Np - 1 Do
      Begin
        A := K * 1024 Div Np + 768;
        Disc(Cx + ICos(A) * (R - 5) Div 16384, Cy + ISin(A) * (R - 5) Div 16384, MaxI(1, R Div 5), Col(R_WHITE, 7));
      End;
    1 :
      For K := 0 To Np - 1 Do
      Begin
        A := K * 1024 Div Np + 768;
        ThickLine(Cx, Cy, Cx + ICos(A) * (R - 4) Div 16384, Cy + ISin(A) * (R - 4) Div 16384, 2, Col(R_WHITE, 7));
      End;
    2 :
      Begin
        Disc(Cx - R Div 5, Cy, R * 3 Div 5, Col(R_WHITE, 7));
        Disc(Cx + R Div 8, Cy - R Div 8, R Div 2, Col(Rm, 4));
        Disc(Cx + R Div 2, Cy - R Div 3, MaxI(1, R Div 6), Col(R_WHITE, 7));
      End;
  Else
    For K := 0 To Np - 1 Do
    Begin
      A := K * 1024 Div Np + 768;
      X := Cx + ICos(A) * (R - 4) Div 16384; Y := Cy + ISin(A) * (R - 4) Div 16384;
      X2 := Cx + ICos(A + 512 Div Np) * (R Div 3) Div 16384; Y2 := Cy + ISin(A + 512 Div Np) * (R Div 3) Div 16384;
      Tri2(Cx, Cy, X, Y, X2, Y2, Col(R_WHITE, 7));
    End;
  End;
  If N Mod 4 <> 2 Then
  Begin
    If (N Div 4) Mod 2 = 0 Then Disc(Cx, Cy, MaxI(2, R Div 4), Col(R_GOLD, 6))
    Else Ring(Cx, Cy, MaxI(2, R Div 3), Col(R_GOLD, 6));
  End;
  Ring(Cx, Cy, R, C_BLACK);
End;

{ ville du joueur ou acheter avec la foi }
Function FaithCity : LongInt;
Var R, K, Cn : LongInt;
Begin
  FaithCity := -1;
  R := PlayerRel(HumanP);
  If R < 0 Then Exit;
  Cn := SelC;
  If (Cn >= 0) And (Cn < NC) Then
    If (C^[Cn].Alive <> 0) And (C^[Cn].Own = HumanP) And (CityRel(Cn) = R) Then
    Begin
      FaithCity := Cn;
      Exit;
    End;
  For K := 0 To NC - 1 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = HumanP) And (CityRel(K) = R) Then
    Begin
      FaithCity := K;
      Exit;
    End;
End;

Procedure DrawRelig;
Var P, R, K, Y, N, Cn, Fc : LongInt; S : String;
Begin
  P := HumanP;
  DlgFrame('Religions du monde', 620, 404);
  Sunken(12, 30, DlgW - 14, 104, C_PAPER);
  DTxB(20, 34, 'Foi : ' + IStr(Pl[P].Faith) + ' (+' + IStr(Pl[P].FaithRate) + ' par tour)', C_TEXT);
  If Pl3[P].Pantheon >= 0 Then S := 'Panth'#130'on : ' + BelName[Pl3[P].Pantheon]
  Else S := 'Panth'#130'on : aucun (co'#150't ' + IStr(PantCost) + ' foi)';
  DTx(20, 52, Fit(S, 38), C_TEXT);
  If Pl3[P].FoundRel >= 0 Then S := 'Religion fond'#130'e : ' + RelName[Relg[Pl3[P].FoundRel].Name]
  Else If NRelg >= MaxRelig Then S := 'Plus aucune religion '#133' fonder.'
  Else If Pl3[P].Pantheon < 0 Then S := 'Proph'#138'te : un panth'#130'on d''abord.'
  Else S := 'Proph'#138'te : ' + IStr(Pl[P].Faith) + ' / ' + IStr(ProphCost(P)) + ' foi';
  DTx(20, 70, Fit(S, 38), C_DIM);
  Fc := FaithCity;
  If Fc >= 0 Then DTx(20, 86, Fit('Achats '#133' ' + C^[Fc].Name, 38), C_DIM)
  Else DTx(20, 86, 'Achats : une ville de votre religion', C_DIM);
  DBtn(334, 34, DlgW - 22, 54, 'Choisir un panth'#130'on...', B3_ACT,
    (Pl3[P].Pantheon < 0) And (Pl[P].Faith >= PantCost) And (FreeBelief(BL_PANTH, 0) >= 0));
  DBtn(334, 58, 466, 78, 'Missionn. ' + IStr(FaithUnitCost(P, U_MISSION)), B3_ACT + 1, (Fc >= 0) And (Pl[P].Faith >= FaithUnitCost(P, U_MISSION)));
  DBtn(470, 58, DlgW - 22, 78, 'Inquisit. ' + IStr(FaithUnitCost(P, U_INQUIS)), B3_ACT + 2, (Fc >= 0) And (Pl[P].Faith >= FaithUnitCost(P, U_INQUIS)));
  DBtn(334, 80, DlgW - 22, 100, 'Proph'#138'te illustre ' + IStr(FaithUnitCost(P, U_GREAT)), B3_ACT + 3, (Fc >= 0) And (Pl[P].Faith >= FaithUnitCost(P, U_GREAT)));
  { liste des religions }
  Sunken(12, 112, DlgW - 14, DlgH - 44, C_PAPER);
  N := 0;
  For R := 0 To NRELMAX - 1 Do
  Begin
    If Relg[R].Alive = 0 Then Continue;
    Y := 116 + N * 30;
    RelSymbol(DlgX + 30, DlgY + Y + 13, 13, Relg[R].Name);
    DTxB(50, Y - 1, Fit(RelName[Relg[R].Name], 16), C_TITLE);
    Cn := Relg[R].Holy;
    S := PlName(Relg[R].Founder);
    If (Cn >= 0) And (Cn < NC) Then
      If C^[Cn].Alive <> 0 Then S := S + ', ' + C^[Cn].Name;
    DTx(50, Y + 13, Fit(S, 24), C_DIM);
    DTx(250, Y - 1, IStr(Relg[R].NCit) + Plur(Relg[R].NCit, ' ville', ' villes') + ', ' + IStr(Relg[R].NFol) + ' fid'#138'les', C_TEXT);
    If Relg[R].Enh <> 0 Then DTxR(DlgW - 22, Y - 1, 'renforc'#130'e', C_DIM);
    S := '';
    For K := 0 To 3 Do
      If Relg[R].Bel[K] >= 0 Then
      Begin
        If S <> '' Then S := S + ', ';
        S := S + BelName[Relg[R].Bel[K]];
      End;
    DTx(250, Y + 13, Fit(S, 44), C_DIM);
    Inc(N);
  End;
  { vos villes par religion majoritaire }
  If (N > 0) And (N <= 7) Then
  Begin
    S := '';
    For R := -1 To NRELMAX - 1 Do
    Begin
      K := 0;
      For Cn := 0 To NC - 1 Do
        If (C^[Cn].Alive <> 0) And (C^[Cn].Own = P) And (CityRel(Cn) = R) Then Inc(K);
      If K = 0 Then Continue;
      If S <> '' Then S := S + ', ';
      If R < 0 Then S := S + 'sans religion ' + IStr(K)
      Else S := S + RelName[Relg[R].Name] + ' ' + IStr(K);
    End;
    DTxB(18, DlgH - 66, 'Vos villes :', C_TEXT);
    K := Wrap(122, DlgH - 66, 60, 1, S, C_TEXT);
  End;
  If N = 0 Then K := Wrap(24, 124, 70, 5, 'Aucune religion n''est encore fond'#130'e. La foi des sanctuaires et des temples donne d''abord un panth'#130'on, puis un proph'#138'te illustre qui fonde une religion dans une de vos villes.', C_DIM);
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Fermer', B_OK, True);
End;

Procedure ClickRelig(B : LongInt);
Var Fc, K, Ty : LongInt;
Begin
  If B = B3_ACT Then
  Begin
    OpenDlg(DK_PANTH);
    RfBf := -1;
    Exit;
  End;
  If (B >= B3_ACT + 1) And (B <= B3_ACT + 3) Then
  Begin
    Fc := FaithCity;
    If Fc < 0 Then Exit;
    Case B - B3_ACT Of
      1 : Ty := U_MISSION;
      2 : Ty := U_INQUIS;
    Else Ty := U_GREAT;
    End;
    K := FaithBuy(Fc, Ty);
    If K >= 0 Then
    Begin
      If Ty = U_GREAT Then
      Begin
        U^[K].Lvl := Pl3[HumanP].GPBorn[GP_PROPH] And 7;
        Inc(Pl3[HumanP].GPBorn[GP_PROPH]);
      End;
      Status(UnitTitle(K) + ' rejoint ' + C^[Fc].Name + '.');
      PlaySnd(SN_BUILD);
    End
    Else PlaySnd(SN_ERR);
  End;
End;

Procedure DrawPanth;
Var B, N, Y : LongInt; Tk : Boolean;
Begin
  DlgFrame('Choisir un panth'#130'on', 620, 404);
  DTx(16, 30, 'Une croyance n''appartient qu'''#133' une civilisation. Co'#150't : ' + IStr(PantCost) + ' foi.', C_TEXT);
  Sunken(12, 50, DlgW - 14, DlgH - 44, C_PAPER);
  N := 0;
  For B := 0 To NBEL - 1 Do
  Begin
    If BelKind[B] <> BL_PANTH Then Continue;
    Y := 53 + N * 22;
    Tk := BelTaken(B);
    If B = RfBf Then Rect(DlgX + 13, DlgY + Y - 1, DlgX + DlgW - 15, DlgY + Y + 19, C_SEL);
    If Tk Then DTx(18, Y, Fit(BelName[B], 22), C_DIM) Else DTxB(18, Y, Fit(BelName[B], 22), C_TITLE);
    DTx(202, Y, Fit(BelText[B], 50), C_DIM);
    If Not Tk Then BtAdd(13, Y - 1, DlgW - 15, Y + 19, B3_ITEM + B);
    Inc(N);
  End;
  DBtn(DlgW - 230, DlgH - 34, DlgW - 110, DlgH - 10, '~Adopter', B_OK, (RfBf >= 0) And (Pl[HumanP].Faith >= PantCost));
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Annuler', B_CANCEL, True);
End;

Procedure ClickPanth(B : LongInt);
Begin
  If (B >= B3_ITEM) And (B < B3_ITEM + NBEL) Then
  Begin
    RfBf := B - B3_ITEM;
    PlaySnd(SN_CLICK);
  End
  Else If B = B_OK Then
  Begin
    If (RfBf >= 0) And (Pl3[HumanP].Pantheon < 0) And (Pl[HumanP].Faith >= PantCost) And Not BelTaken(RfBf) Then
    Begin
      AdoptPantheon(HumanP, RfBf);
      Status('Panth'#130'on adopt'#130' : ' + BelName[RfBf] + '.');
      PlaySnd(SN_RELIG);
      BgDirty := True;
    End;
    CloseDlg;
  End;
End;

{ fondation ou renforcement d'une religion par le prophete DlgArg }
Procedure DrawRelFound;
Var K, Y, N, Kd, X, Col0 : LongInt; Enh, Tk : Boolean;
Begin
  Enh := Pl3[HumanP].FoundRel >= 0;
  If Enh Then DlgFrame('Renforcer la religion', 620, 404) Else DlgFrame('Fonder une religion', 620, 404);
  If Not Enh Then
  Begin
    For K := 0 To NRELN - 1 Do
    Begin
      X := 14 + (K Mod 6) * 99; Y := 30 + (K Div 6) * 30;
      Tk := RelNameTaken(K);
      If K = RfName Then Rect(DlgX + X - 1, DlgY + Y - 1, DlgX + X + 96, DlgY + Y + 27, C_SEL);
      RelSymbol(DlgX + X + 13, DlgY + Y + 13, 12, K);
      If Tk Then DTx(X + 28, Y + 5, Fit(RelName[K], 8), C_DIM) Else DTx(X + 28, Y + 5, Fit(RelName[K], 8), C_TEXT);
      If Not Tk Then BtAdd(X - 1, Y - 1, X + 96, Y + 27, B3_ACT + K);
    End;
    Y := 96;
  End
  Else
  Begin
    DTx(16, 30, Fit(RelName[Relg[Pl3[HumanP].FoundRel].Name] + ' : choisissez une croyance de fid'#138'le et un renforcement.', 74), C_TEXT);
    Y := 54;
  End;
  For X := 0 To 1 Do
  Begin
    If Enh Then Kd := BL_FOLLOW + X Else Kd := BL_FOUND + X;
    Col0 := 12 + X * 300;
    Case Kd Of
      BL_FOUND : DTxB(Col0 + 4, Y, 'Croyance fondatrice', C_TITLE);
      BL_FOLLOW : DTxB(Col0 + 4, Y, 'Croyance de fid'#138'le', C_TITLE);
    Else DTxB(Col0 + 4, Y, 'Renforcement', C_TITLE);
    End;
    Sunken(Col0, Y + 18, Col0 + 294, DlgH - 44, C_PAPER);
    N := 0;
    For K := 0 To NBEL - 1 Do
    Begin
      If BelKind[K] <> Kd Then Continue;
      Tk := BelTaken(K);
      If Enh Then Y := Y + 0;
      If ((X = 0) And (K = RfBf)) Or ((X = 1) And (K = RfBo)) Then
        Rect(DlgX + Col0 + 1, DlgY + Y + 20 + N * 29, DlgX + Col0 + 293, DlgY + Y + 47 + N * 29, C_SEL);
      If Tk Then DTx(Col0 + 4, Y + 20 + N * 29, Fit(BelName[K], 36), C_DIM)
      Else DTxB(Col0 + 4, Y + 20 + N * 29, Fit(BelName[K], 36), C_TEXT);
      DTx(Col0 + 4, Y + 33 + N * 29, Fit(BelText[K], 36), C_DIM);
      If Not Tk Then BtAdd(Col0 + 1, Y + 20 + N * 29, Col0 + 293, Y + 47 + N * 29, B3_ITEM + X * 100 + K);
      Inc(N);
    End;
  End;
  DBtn(DlgW - 230, DlgH - 34, DlgW - 110, DlgH - 10, '~Confirmer', B_OK, (RfBf >= 0) And (RfBo >= 0) And (Enh Or (RfName >= 0)));
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Annuler', B_CANCEL, True);
  If Not Enh And (RfName < 0) Then DTx(16, DlgH - 30, 'Choisissez un nom, puis deux croyances.', C_DIM);
End;

Procedure ClickRelFound(B : LongInt);
Var K, Cn, P : LongInt;
Begin
  P := HumanP;
  If (B >= B3_ACT) And (B < B3_ACT + NRELN) Then RfName := B - B3_ACT
  Else If (B >= B3_ITEM) And (B < B3_ITEM + 100) Then RfBf := B - B3_ITEM
  Else If (B >= B3_ITEM + 100) And (B < B3_ITEM + 200) Then RfBo := B - B3_ITEM - 100
  Else If B = B_OK Then
  Begin
    K := DlgArg;
    If (K < 0) Or (K >= NU) Then Begin CloseDlg; Exit; End;
    If (U^[K].Alive = 0) Or (U^[K].Typ <> U_GREAT) Then Begin CloseDlg; Exit; End;
    If Pl3[P].FoundRel < 0 Then
    Begin
      Cn := CityNearTile(P, U^[K].Pos);
      If (Cn >= 0) And (RfName >= 0) And (RfBf >= 0) And (RfBo >= 0) Then
        If FoundRelig(P, Cn, RfName, RfBf, RfBo) >= 0 Then KillUnit(K);
    End
    Else If (RfBf >= 0) And (RfBo >= 0) Then
    Begin
      EnhanceRelig(P, RfBf, RfBo);
      KillUnit(K);
    End;
    SelU := -1;
    PlaySnd(SN_RELIG);
    CloseDlg;
    BgDirty := True;
    Exit;
  End;
  PlaySnd(SN_CLICK);
End;

{ ---- personnages illustres ---- }

Procedure DrawGreat;
Var P, Ty, Y, K, N, Cs, Wh : LongInt;
Begin
  P := HumanP;
  DlgFrame('Personnages illustres', 620, 404);
  If (DlgSel < 0) Or (DlgSel >= NGP) Then DlgSel := 0;
  Sunken(12, 30, 362, DlgH - 44, C_PAPER);
  For Ty := 0 To NGP - 1 Do
  Begin
    Y := 34 + Ty * 36;
    If Ty = DlgSel Then Rect(DlgX + 13, DlgY + Y - 2, DlgX + 361, DlgY + Y + 31, C_SEL);
    DTxB(18, Y, GPName[Ty], C_TEXT);
    If Ty = GP_PROPH Then
    Begin
      Cs := ProphCost(P);
      VBar(18, Y + 19, 180, Pl[P].Faith, Cs, Col(R_GOLD, 5));
      DTx(206, Y + 15, IStr(Pl[P].Faith) + ' / ' + IStr(Cs) + ' foi', C_DIM);
    End
    Else
    Begin
      Cs := GPCost(P, Ty);
      VBar(18, Y + 19, 180, Pl[P].GPPts[Ty], Cs, Col(R_PURPLE, 5));
      DTx(206, Y + 15, IStr(Pl[P].GPPts[Ty]) + ' / ' + IStr(Cs), C_DIM);
    End;
    DTxR(356, Y, IStr(Pl3[P].GPBorn[Ty]) + Plur(Pl3[P].GPBorn[Ty], ' n'#130, ' n'#130's'), C_DIM);
    BtAdd(13, Y - 2, 361, Y + 31, B3_ITEM + Ty);
  End;
  Ty := DlgSel;
  Wh := Ty * 8 + ((Pl3[P].GPBorn[Ty] + P * 3) And 7);
  DrawPortrait(DlgX + 382, DlgY + 28, 200 + Wh, MO_NEUTRAL, 0);
  DTxB(382, 288, Fit('Prochain : ' + GPWho[Wh], 28), C_TITLE);
  K := Wrap(382, 306, 28, 4, GPText[Ty], C_TEXT);
  N := 0;
  For K := 0 To NU - 1 Do
    If (U^[K].Alive <> 0) And (U^[K].Own = P) And (U^[K].Typ = U_GREAT) Then Inc(N);
  DTx(16, DlgH - 30, 'En vie : ' + IStr(N) + '    Oeuvres : ' + IStr(GwTotal(P)) + '    Sites : ' + IStr(DigLeft), C_TEXT);
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Fermer', B_OK, True);
End;

{ annonce de la naissance d'un personnage illustre (unite DlgArg) }
Procedure DrawGPNew;
Var K, Ty, N : LongInt;
Begin
  K := DlgArg;
  If (K < 0) Or (K >= NU) Then Begin DlgK := DK_NONE; Exit; End;
  If (U^[K].Alive = 0) Or (U^[K].Typ <> U_GREAT) Then Begin DlgK := DK_NONE; Exit; End;
  Ty := MaxI(0, MinI(NGP - 1, U^[K].Cargo));
  DlgFrame('Un personnage illustre est n'#130, 560, 332);
  DrawPortrait(DlgX + 12, DlgY + 30, 200 + Ty * 8 + (U^[K].Lvl And 7), MO_HAPPY, (Tick Div 4) Mod 2);
  DTxB(248, 34, GPNameOf(K), C_TITLE);
  DTx(248, 52, GPName[Ty], C_TEXT);
  N := CityNearTile(U^[K].Own, U^[K].Pos);
  If N >= 0 Then DTx(248, 70, Fit('N'#130' '#133' ' + C^[N].Name + ', ' + YearStr(Turn), 37), C_TEXT);
  N := Wrap(248, 98, 37, 7, GPText[Ty], C_TEXT);
  DBtn(248, DlgH - 66, 398, DlgH - 42, GPAct1[Ty], B3_ACT + 1, True);
  If GPAct2[Ty] <> '' Then DBtn(404, DlgH - 66, DlgW - 14, DlgH - 42, GPAct2[Ty], B3_ACT + 2, True);
  DBtn(DlgW - 120, DlgH - 34, DlgW - 14, DlgH - 10, 'Plus tard', B_OK, True);
End;

Procedure ClickGPNew(B : LongInt);
Var K : LongInt;
Begin
  K := DlgArg;
  If (B = B3_ACT + 1) Or (B = B3_ACT + 2) Then
  Begin
    If (K < 0) Or (K >= NU) Then Begin CloseDlg; Exit; End;
    If U^[K].Alive = 0 Then Begin CloseDlg; Exit; End;
    If GPAction(K, B - B3_ACT) Then
    Begin
      Status(GpMsg);
      PlaySnd(SN_TECH);
      SelU := -1;
      If DlgK = DK_GPNEW Then CloseDlg;
    End
    Else
    Begin
      If DlgK = DK_GPNEW Then CloseDlg;
      If GpMsg <> '' Then Status(GpMsg);
      If U^[K].Alive <> 0 Then
      Begin
        SelU := K;
        CenterOn(U^[K].Pos);
      End;
    End;
    BgDirty := True;
  End;
End;

{ ---- routes commerciales ---- }

Procedure DrawTrade;
Var P, K, Y, N, Cn, R, Q, M : LongInt; S : String; Car : Boolean;
Begin
  P := HumanP;
  DlgFrame('Routes commerciales', 620, 404);
  K := SelU;
  Car := False;
  If MyUnit(K) Then
    Car := ((U^[K].Typ = U_CARAVAN) Or (U^[K].Typ = U_CARGO)) And ((T^[U^[K].Pos].Flags And TF_CITY) <> 0);
  DTx(16, 30, 'Routes et caravanes : ' + IStr(TradeUsed(P)) + ' sur ' + IStr(TradeSlots(P)) + '  ('#144'levage, Monnaie, Boussole, Banque...)', C_TEXT);
  Sunken(12, 50, DlgW - 14, 204, C_PAPER);
  If Car Then
  Begin
    Cn := T^[U^[K].Pos].City;
    TradeDests(K, Cn);
    DTxB(18, 54, Fit(UName[U^[K].Typ] + ' '#133' ' + C^[Cn].Name + ' : choisissez une destination', 72), C_TITLE);
    For N := 0 To MinI(TdN, 7) - 1 Do
    Begin
      Y := 74 + N * 18;
      R := TdC[N]; Q := C^[R].Own;
      DTx(18, Y, Fit(C^[R].Name, 14), C_TEXT);
      DTx(136, Y, Fit(PlName(Q), 12), C_DIM);
      DTx(232, Y, IStr(TdL[N]) + ' c.', C_DIM);
      If Q = P Then
      Begin
        DTx(276, Y, '+' + IStr(TdR[N]) + ' nourr./prod.', C_TEXT);
        DBtn(404, Y, 500, Y + 16, 'Nourriture', B3_ITEM + N, True);
        DBtn(504, Y, DlgW - 20, Y + 16, 'Production', B3_ITEM + 100 + N, True);
      End
      Else
      Begin
        S := '+' + IStr(TdG[N]) + ' or';
        If TdS[N] > 0 Then S := S + ', +' + IStr(TdS[N]) + ' sci.';
        DTx(276, Y, S, C_TEXT);
        DBtn(404, Y, DlgW - 20, Y + 16, #144'tablir la route', B3_ITEM + N, True);
      End;
    End;
    If TdN = 0 Then DTx(18, 80, 'Aucune ville accessible (port'#130'e, guerre ou embargo).', C_DIM);
  End
  Else
  Begin
    N := Wrap(18, 56, 72, 4, 'Formez une caravane (ou un cargo dans une ville c'#147'ti'#138're), placez-la dans une de vos villes et donnez l''ordre Commerce.', C_DIM);
    N := Wrap(18, 56 + N * 16 + 6, 72, 5, 'Une route vers une autre civilisation rapporte or et science, une route int'#130'rieure de la nourriture ou de la production ; elle dure 30 tours. Ennemis et barbares pillent les routes qui passent pr'#138's d''eux.', C_DIM);
  End;
  { routes en cours }
  DTxB(16, 212, 'Routes en cours', C_TITLE);
  Sunken(12, 230, DlgW - 14, DlgH - 44, C_PAPER);
  N := 0; M := 0;
  For R := 0 To NTrd - 1 Do
  Begin
    If (Trd[R].Alive = 0) Or (Trd[R].Own <> P) Then Continue;
    Inc(M);
    If N >= 7 Then Continue;
    Y := 234 + N * 17;
    DTx(18, Y, Fit(C^[Trd[R].FromC].Name + ' -> ' + C^[Trd[R].ToC].Name, 30), C_TEXT);
    If C^[Trd[R].ToC].Own = P Then
    Begin
      If Trd[R].Kind = TR_PROD Then S := '+' + IStr(Trd[R].Res) + ' production' Else S := '+' + IStr(Trd[R].Res) + ' nourriture';
    End
    Else
    Begin
      S := '+' + IStr(Trd[R].G1) + ' or';
      If Trd[R].Sci > 0 Then S := S + ', +' + IStr(Trd[R].Sci) + ' science';
    End;
    If Trd[R].Sea <> 0 Then S := S + ' (mer)';
    DTx(270, Y, S, C_DIM);
    DTxR(DlgW - 22, Y, IStr(Trd[R].Left) + ' tours', C_DIM);
    Inc(N);
  End;
  If M = 0 Then DTx(18, 236, 'Aucune route pour le moment.', C_DIM)
  Else If M > N Then DTx(18, DlgH - 30, 'et ' + IStr(M - N) + ' autres routes', C_DIM);
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Fermer', B_OK, True);
End;

Procedure ClickTrade(B : LongInt);
Var K, Cn, N, Kd : LongInt;
Begin
  K := SelU;
  If Not MyUnit(K) Then Exit;
  If (T^[U^[K].Pos].Flags And TF_CITY) = 0 Then Exit;
  If (B < B3_ITEM) Or (B >= B3_ITEM + 200) Then Exit;
  Cn := T^[U^[K].Pos].City;
  N := B - B3_ITEM; Kd := TR_FOOD;
  If N >= 100 Then Begin N := N - 100; Kd := TR_PROD; End;
  TradeDests(K, Cn);
  If N >= TdN Then Exit;
  If C^[TdC[N]].Own <> HumanP Then Kd := TR_GOLD;
  If OpenRoute(K, Cn, TdC[N], Kd) Then
  Begin
    Status('Route ouverte : ' + C^[Cn].Name + ' -> ' + C^[TdC[N]].Name + '.');
    SelU := -1;
    PlaySnd(SN_COIN);
    CloseDlg;
    BgDirty := True;
  End;
End;

{ ---- Congres mondial ---- }

Procedure DrawVote;
Var N, R : LongInt;
Begin
  DlgFrame('Congr'#138's mondial : session', 540, 330);
  DTx(16, 32, 'H'#147'te : ' + PlName(CgHost) + '   Session ' + IStr(CgSess + 1), C_TEXT);
  Sunken(12, 54, DlgW - 14, 200, C_PAPER);
  DTxB(20, 60, 'Proposition :', C_TITLE);
  N := Wrap(20, 78, 62, 2, CgPropText(CgProp, CgArg), C_TEXT);
  R := AbsI(CgProp) - 1;
  If (R >= 0) And (R < NCGR) Then N := Wrap(20, 116, 62, 4, CgText[R], C_DIM);
  N := Wrap(16, 208, 64, 3, 'Vos d'#130'l'#130'gu'#130's : ' + IStr(CgDelegates(HumanP)) + '. Les cit'#130's-'#144'tats alli'#130'es votent avec vous ; la majorit'#130' des voix exprim'#130'es l''emporte.', C_TEXT);
  DBtn(16, DlgH - 40, 176, DlgH - 14, '~Pour', B3_ACT + 1, True);
  DBtn(184, DlgH - 40, 344, DlgH - 14, '~Contre', B3_ACT + 2, True);
  DBtn(352, DlgH - 40, DlgW - 14, DlgH - 14, 'Ab~stention', B3_ACT + 3, True);
End;

Procedure ClickVote(B : LongInt);
Var V : LongInt;
Begin
  If (B < B3_ACT + 1) Or (B > B3_ACT + 3) Then Exit;
  Case B - B3_ACT Of
    1 : V := 1;
    2 : V := -1;
  Else V := 0;
  End;
  If CgPend <> 0 Then CgSession(V);
  CloseDlg;
  Status('Congr'#138's : ' + IStr(CgYes) + ' voix pour, ' + IStr(CgNo) + ' contre.');
End;

Procedure DrawCongress;
Var P, K, Y, N : LongInt; S : String;
Begin
  DlgFrame('Congr'#138's mondial', 600, 404);
  If CgOn = 0 Then
    K := Wrap(16, 34, 70, 6, 'Le Congr'#138's mondial n''existe pas encore. Il sera fond'#130' quand une civilisation atteindra la Renaissance en connaissant la moiti'#130' des autres (ou d'#136's l'''#138're industrielle). Ses sessions votent des r'#130'solutions qui s''appliquent '#133' tous.', C_TEXT)
  Else
  Begin
    DTx(16, 32, 'H'#147'te : ' + PlName(CgHost) + '   Sessions : ' + IStr(CgSess) + '   Prochaine : tour ' + IStr(CgNext), C_TEXT);
    DTxB(16, 52, 'R'#130'solutions en vigueur', C_TITLE);
    Sunken(12, 70, DlgW - 14, 200, C_PAPER);
    N := 0;
    For K := 0 To NCGR - 1 Do
      If CgHas(K) And (N < 7) Then
      Begin
        Y := 74 + N * 18;
        If K = CG_EMBARGO Then S := CgPropText(K + 1, CgEmb) Else If K = CG_BANLUX Then S := CgPropText(K + 1, CgLux) Else S := CgName[K];
        DTx(18, Y, Fit(S, 70), C_TEXT);
        Inc(N);
      End;
    If N = 0 Then DTx(18, 76, 'Aucune.', C_DIM);
    If CgLast <> 0 Then DTx(16, 206, Fit('Dernier vote : ' + CgPropText(CgLast, CgArg) + ' (' + IStr(CgYes) + ' pour, ' + IStr(CgNo) + ' contre)', 72), C_DIM);
  End;
  DTxB(16, 228, 'D'#130'l'#130'gu'#130's', C_TITLE);
  Sunken(12, 246, DlgW - 14, DlgH - 44, C_PAPER);
  N := 0;
  For P := 0 To NCivs - 1 Do
  Begin
    If Pl[P].Alive = 0 Then Continue;
    If (HumanP >= 0) And (P <> HumanP) And (Rel^[HumanP, P].Met = 0) Then Continue;
    If N >= 12 Then Break;
    Y := 250 + (N Div 2) * 18;
    DTx(18 + (N Mod 2) * 290, Y, Fit(PlName(P), 18) + ' : ' + IStr(CgDelegates(P)), C_TEXT);
    Inc(N);
  End;
  DTx(16, DlgH - 30, Fit('Victoire diplomatique : ' + IStr(VoteNeedNow) + ' voix (Nations unies)', 58), C_DIM);
  DBtn(DlgW - 100, DlgH - 34, DlgW - 14, DlgH - 10, 'Fermer', B_OK, True);
End;

{ ---- aiguillage ---- }

Procedure DrawDialog3;
Begin
  Case DlgK Of
    DK_POLICY : DrawPolicy;
    DK_RELIG : DrawRelig;
    DK_PANTH : DrawPanth;
    DK_RELFOUND : DrawRelFound;
    DK_GREAT : DrawGreat;
    DK_GPNEW : DrawGPNew;
    DK_TRADE : DrawTrade;
    DK_VOTE : DrawVote;
    DK_CONGRESS : DrawCongress;
    DK_BATTLE : DrawBattle;
  End;
End;

Procedure DlgClick3(B : LongInt);
Begin
  If (B = B_OK) And (DlgK <> DK_RELFOUND) And (DlgK <> DK_PANTH) Then
  Begin
    CloseDlg;
    Exit;
  End;
  Case DlgK Of
    DK_POLICY : ClickPolicy(B);
    DK_RELIG : ClickRelig(B);
    DK_PANTH : ClickPanth(B);
    DK_RELFOUND : ClickRelFound(B);
    DK_GREAT : If (B >= B3_ITEM) And (B < B3_ITEM + NGP) Then DlgSel := B - B3_ITEM;
    DK_GPNEW : ClickGPNew(B);
    DK_TRADE : ClickTrade(B);
    DK_VOTE : ClickVote(B);
  End;
End;

{ premiere branche ou une politique peut etre adoptee }
Function PolPage(P : LongInt) : LongInt;
Var B, K : LongInt;
Begin
  PolPage := 0;
  For B := 0 To NBR - 1 Do
    For K := 0 To NPB - 2 Do
      If PolAvail(P, B * NPB + K) Then
      Begin
        PolPage := B;
        Exit;
      End;
End;

{ evenements de la phase 3 : une boite a la fois, pendant le tour du joueur }
Procedure Ev3Next;
Var K, A, J : LongInt;
Begin
  If Ev3N <= 0 Then Exit;
  K := Ev3K[0]; A := Ev3A[0];
  For J := 0 To Ev3N - 2 Do
  Begin
    Ev3K[J] := Ev3K[J + 1];
    Ev3A[J] := Ev3A[J + 1];
  End;
  Dec(Ev3N);
  Case K Of
    EV_PANTH :
      If (Pl3[HumanP].Pantheon < 0) And (Pl[HumanP].Faith >= PantCost) Then
      Begin
        OpenDlg(DK_PANTH);
        RfBf := -1;
      End
      Else PanthAsked := 0;
    EV_GP :
      If (A >= 0) And (A < NU) Then
        If (U^[A].Alive <> 0) And (U^[A].Own = HumanP) And (U^[A].Typ = U_GREAT) Then
        Begin
          OpenDlg(DK_GPNEW);
          DlgArg := A;
          PlaySnd(SN_GP);
        End;
    EV_VOTE : If CgPend <> 0 Then Begin OpenDlg(DK_VOTE); PlaySnd(SN_VOTE); End;
    EV_IDEO :
      If IdeoReady(HumanP) And (Pl3[HumanP].Ideo < 0) Then
      Begin
        OpenDlg(DK_POLICY);
        DlgPage := NBR; NbSel := -1;
      End;
    EV_POLICY :
      If Pl3[HumanP].CultPool >= PolicyCostOf(HumanP) Then
      Begin
        OpenDlg(DK_POLICY);
        DlgPage := PolPage(HumanP); NbSel := -1;
      End;
    EV_CGFOUND : OpenDlg(DK_CONGRESS);
    EV_RELFOUND :
      If (A >= 0) And (A < NU) Then
        If (U^[A].Alive <> 0) And (U^[A].Own = HumanP) Then
        Begin
          OpenDlg(DK_RELFOUND);
          DlgArg := A;
          RfName := -1; RfBf := -1; RfBo := -1;
          If Pl3[HumanP].FoundRel < 0 Then
          Begin
            RfName := CivRel[Pl[HumanP].Civ Mod NCIV];
            If RelNameTaken(RfName) Then RfName := -1;
          End;
        End;
  End;
End;

{ ordres des unites de la phase 3 }
Procedure UnitCmd3(K, Cm : LongInt);
Var I, P, Cn : LongInt;
Begin
  I := U^[K].Pos; P := U^[K].Own;
  Case Cm Of
    CU_GP1, CU_GP2 :
      If GPAction(K, Cm - CU_GP1 + 1) Then
      Begin
        Status(GpMsg); PlaySnd(SN_TECH); SelU := -1;
      End
      Else If GpMsg <> '' Then Begin Status(GpMsg); PlaySnd(SN_ERR); End;
    CU_SPREAD :
      Begin
        Cn := CityNearTile(-1, I);
        If (Cn >= 0) And (U^[K].Mv > 0) Then
        Begin
          SpreadAt(K, Cn);
          Status('La foi se r'#130'pand '#133' ' + C^[Cn].Name + '.');
          If U^[K].Alive = 0 Then SelU := -1;
          PlaySnd(SN_TECH);
        End
        Else Begin Status('Placez l''unit'#130' dans une ville ou '#133' c'#147't'#130'.'); PlaySnd(SN_ERR); End;
      End;
    CU_PURGE :
      If (T^[I].Flags And TF_CITY) <> 0 Then
        If C^[T^[I].City].Own = P Then
        Begin
          PurgeAt(K, T^[I].City);
          Status('Les religions '#130'trang'#138'res quittent ' + C^[T^[I].City].Name + '.');
          SelU := -1; PlaySnd(SN_TECH);
        End;
    CU_DIG :
      If (T^[I].Flags And TF_DIG) <> 0 Then
      Begin
        DigAt(K);
        Status('Fouilles termin'#130'es.');
        SelU := -1; PlaySnd(SN_BUILD);
      End;
    CU_ROUTE : OpenDlg(DK_TRADE);
  End;
  BgDirty := True; MiniDirty := True;
End;

{ deux cases voisines libres pres de la case I (Sea : sur l'eau) pour une
  scene de combat d'essai }
Function BtlSpot(I, Sea : LongInt; Var B : LongInt) : LongInt;
Var J, D, K, N : LongInt;
Begin
  BtlSpot := -1; B := -1;
  For K := 7 To 60 Do
  Begin
    J := RingTile(I, K);
    If J < 0 Then Continue;
    If (IsWater(J) <> (Sea <> 0)) Or (T^[J].UM >= 0) Or (T^[J].UC >= 0) Or ((T^[J].Flags And TF_CITY) <> 0) Then Continue;
    If (Sea = 0) And (T^[J].Elev = E_MOUNT) Then Continue;
    For D := 0 To 5 Do
    Begin
      N := Nb(J, D);
      If N < 0 Then Continue;
      If (IsWater(N) <> (Sea <> 0)) Or (T^[N].UM >= 0) Or (T^[N].UC >= 0) Or ((T^[N].Flags And TF_CITY) <> 0) Then Continue;
      If (Sea = 0) And (T^[N].Elev = E_MOUNT) Then Continue;
      BtlSpot := J; B := N;
      Exit;
    End;
  End;
End;

{ /ECRAN:n de la phase 3 (essais et captures) : 6 politiques, 7 ideologie,
  8 religions, 9 personnages illustres (/SCENE:type), 10 naissance d'un
  personnage illustre (/SCENE:type), 11 routes commerciales (avec une
  caravane), 12 Congres, 13 vote du Congres, 14 fondation d'une religion,
  15 pantheon }
Procedure EcranTest3(H : LongInt);
Var K, Cn, J, Q3 : LongInt;
Begin
  Cn := Pl[H].Capital;
  Ev3N := 0;
  { captures : pas de conseiller par-dessus les ecrans d'essai }
  AdvOn := 0; AdvCur := -1;
  Case EcranArg Of
    6 : Begin OpenDlg(DK_POLICY); DlgPage := PolPage(H); NbSel := -1; End;
    7 :
      Begin
        If (Pl3[H].Ideo < 0) And (Pl[H].Era < 4) Then
          For K := 0 To NTECH - 1 Do
            If (TechEra[K] <= 4) And Not HasTech(H, K) Then GrantTech(H, K);
        OpenDlg(DK_POLICY); DlgPage := NBR; NbSel := -1;
        If Pl3[H].Ideo >= 0 Then
          For K := 0 To NTEN - 1 Do
            If (NbSel < 0) And TenAvail(H, K) Then NbSel := K;
      End;
    8 : OpenDlg(DK_RELIG);
    9 : Begin OpenDlg(DK_GREAT); DlgSel := Clamp(SceneArg, 0, NGP - 1); End;
    10 :
      If Cn >= 0 Then
      Begin
        SpawnGreat(H, Clamp(SceneArg, 0, NGP - 1), Cn);
        Ev3Next;
      End;
    11 :
      If Cn >= 0 Then
      Begin
        { une place libre pour la caravane d'essai }
        For K := NU - 1 DownTo 0 Do
          If (TradeFree(H) <= 0) And (U^[K].Alive <> 0) And (U^[K].Own = H) And ((U^[K].Typ = U_CARAVAN) Or (U^[K].Typ = U_CARGO)) Then KillUnit(K);
        K := CityMakeUnit(Cn, U_CARAVAN);
        If K >= 0 Then
        Begin
          U^[K].Pos := C^[Cn].Pos;
          SelU := K;
        End;
        OpenDlg(DK_TRADE);
      End;
    12 : OpenDlg(DK_CONGRESS);
    13 :
      Begin
        If CgOn = 0 Then
        Begin
          CgOn := 1; CgHost := H; CgFounder := H; CgNext := Turn;
        End;
        CgProp := 0;
        For J := 0 To MAXCIV - 1 Do
          If (CgProp = 0) And (Pl[J].Alive <> 0) Then CgProp := CgPropose(J);
        If CgProp = 0 Then Begin CgProp := CG_ARTS + 1; CgArg := 0; End;
        CgPend := 1;
        OpenDlg(DK_VOTE);
      End;
    14 :
      If Cn >= 0 Then
      Begin
        K := NewUnit(U_GREAT, H, C^[Cn].Pos);
        If K >= 0 Then
        Begin
          U^[K].Cargo := GP_PROPH; U^[K].Lvl := 2;
          OpenDlg(DK_RELFOUND); DlgArg := K;
          RfName := -1; RfBf := -1; RfBo := -1;
          If Pl3[H].FoundRel < 0 Then
          Begin
            RfName := CivRel[Pl[H].Civ Mod NCIV];
            If RelNameTaken(RfName) Then RfName := -1;
          End;
        End;
      End;
    15 :
      Begin
        If Pl[H].Faith < PantCost Then Pl[H].Faith := PantCost;
        OpenDlg(DK_PANTH); RfBf := -1;
      End;
    16, 17, 18 :
      If Cn >= 0 Then
      Begin
        { scene de combat : 16 sur terre, 17 sur mer, 18 assaut d'une ville
          (/SCENE:a+100*d : types de l'assaillant et du defenseur) }
        BtlKeep := 1; BattleOn := 1; BtlN := 0;
        If EcranArg = 18 Then
        Begin
          J := -1;
          For K := 1 To 6 Do
            If (J < 0) And (RingTile(C^[Cn].Pos, K) >= 0) Then
              If IsLand(RingTile(C^[Cn].Pos, K)) And (T^[RingTile(C^[Cn].Pos, K)].Elev <> E_MOUNT) Then J := RingTile(C^[Cn].Pos, K);
          If J >= 0 Then
          Begin
            If T^[J].UM >= 0 Then KillUnit(T^[J].UM);
            If T^[J].UC >= 0 Then KillUnit(T^[J].UC);
          End;
          If J >= 0 Then
          Begin
            K := NewUnit(Clamp(SceneArg Mod 100, 0, NUT - 1), BARB, J);
            If K >= 0 Then
            Begin
              U^[K].Mv := MaxMoves(K);
              If Attack(K, C^[Cn].Pos) Then ;
            End;
          End;
        End
        Else
        Begin
          J := BtlSpot(C^[Cn].Pos, Ord(EcranArg = 17), Cn);
          If J >= 0 Then
          Begin
            K := NewUnit(Clamp(SceneArg Mod 100, 0, NUT - 1), H, J);
            Q3 := NewUnit(Clamp(SceneArg Div 100, 0, NUT - 1), BARB, Cn);
            If (K >= 0) And (Q3 >= 0) Then
            Begin
              U^[K].Mv := MaxMoves(K);
              CenterOn(J);
              If Attack(K, Cn) Then ;
            End;
          End;
        End;
        BtlNext;
      End;
    19 : Begin OpenDlg(DK_UNITS); DlgArg := SceneArg Mod 2; DlgPage := SceneArg Div 2; End;
  End;
End;
Procedure DrawDialog;
Begin
  Case DlgK Of
    DK_NEW : DrawNewGame;
    DK_CITY : DrawCity;
    DK_TECH : DrawTech;
    DK_CAPTURE : DrawCapture;
    DK_PROMO : DrawPromo;
    DK_SAVE : DrawSlots(True);
    DK_LOAD : DrawSlots(False);
    DK_CIVS : DrawCivs;
    DK_CITIES : DrawCities;
    DK_END : DrawEnd;
    DK_HELP : Begin HelpPage(DlgPage); DrawTextBox('R'#138'gles d''Imperium (' + IStr(DlgPage + 1) + '/9)', 620, 396); End;
    DK_ABOUT : Begin AboutText; DrawTextBox(#133' propos d''Imperium', 520, 280); End;
    DK_SOON : DrawTextBox('Bient'#147't', 480, 220);
    DK_UNITS : DrawGallery;
    DK_LEADERS : DrawLeaderGallery;
    DK_DIPLO : DrawDiplo;
    DK_WONDERS : DrawWonders;
    DK_WONNEW : DrawWonderNew;
    DK_VICT : DrawVict;
  Else DrawDialog3;
  End;
End;

{ ---- clics de l'ecran de diplomatie ---- }

Procedure CsClick(B : LongInt); Forward;

{ premiere ressource de luxe que G peut donner (absente de l'accord) }
Function NextLux(G, R, Sd : LongInt) : LongInt;
Var K, J : LongInt; Used : Boolean;
Begin
  NextLux := 0;
  For K := 1 To NRES - 1 Do
  Begin
    If (ResKind[K] <> RK_LUX) Or (ResHave[G, K] <= 0) Then Continue;
    Used := False;
    For J := 0 To DipDl.N - 1 Do
      If (DipDl.Kd[J] = DI_LUX) And (DipDl.Vl[J] = K) And (DipDl.Sd[J] = Sd) Then Used := True;
    If Rel^[G, R].LuxT > 0 Then
      If Rel^[G, R].LuxR = K Then Used := True;
    If Not Used Then
    Begin
      NextLux := K;
      If ResHave[R, K] = 0 Then Exit;
    End;
  End;
End;

Function NextCity(G, Sd : LongInt) : LongInt;
Var K, J : LongInt; Used : Boolean;
Begin
  NextCity := -1;
  For K := 0 To NC - 1 Do
  Begin
    If (C^[K].Alive = 0) Or (C^[K].Own <> G) Or ((C^[K].Flags And CF_CAPITAL) <> 0) Then Continue;
    Used := False;
    For J := 0 To DipDl.N - 1 Do
      If (DipDl.Kd[J] = DI_CITY) And (DipDl.Vl[J] = K) Then Used := True;
    If Not Used Then
    Begin
      NextCity := K;
      Exit;
    End;
  End;
End;

Procedure DipEnterTrade(Peace : Boolean);
Begin
  DipMode := 1;
  DealClr(DipDl);
  If Peace Or (Rel^[DipWho, HumanP].War <> 0) Then DealAdd(DipDl, 0, DI_PEACE, 0);
  DipSay('Voyons ce que vous proposez.', MoodOf(DipOp));
End;

{ l'IA propose ses conditions (completer l'accord) }
Procedure DipBalance;
Var Gap, H, P, V, R : LongInt;
Begin
  H := HumanP; P := DipWho;
  If DipDl.N = 0 Then
  Begin
    { rien sur la table : l'IA demande ce qui l'interesse }
    R := NextLux(H, P, 0);
    If (R > 0) And (ResHave[P, R] = 0) Then DealAdd(DipDl, 0, DI_LUX, R)
    Else If Pl[H].Gold >= 50 Then DealAdd(DipDl, 0, DI_GOLD, 50)
    Else Begin DipSay(DipLine(SL_REFUSED, P), MO_NEUTRAL); Exit; End;
  End;
  If AiDealOk(P, DipDl, H, P, Gap) Then
  Begin
    DipSay('Cet accord me convient tel quel.', MO_HAPPY);
    Exit;
  End;
  If Gap >= 99999 Then
  Begin
    DipSay('Certaines de ces conditions sont hors de question.', MO_WARY);
    Exit;
  End;
  V := (Gap + 9) Div 10 * 10;
  If Pl[H].Gold >= V + DealGoldOf(DipDl, 0) Then DealAdd(DipDl, 0, DI_GOLD, V)
  Else
  Begin
    V := Gap * 4 Div 3 Div DEALT + 1;
    If V <= MaxI(3, Pl[H].GoldRate) Then DealAdd(DipDl, 0, DI_GPT, V)
    Else
    Begin
      R := NextLux(H, P, 0);
      If R > 0 Then DealAdd(DipDl, 0, DI_LUX, R)
      Else
      Begin
        DipSay('Vous n''avez rien qui m''int'#130'resse assez.', MO_WARY);
        Exit;
      End;
    End;
  End;
  If AiDealOk(P, DipDl, H, P, Gap) Then DipSay('Voici mes conditions. Qu''en dites-vous ?', MO_NEUTRAL)
  Else DipSay('C''est un d'#130'but... mais il en faudra davantage.', MO_WARY);
End;

Procedure DipPropose;
Var Gap, H, P : LongInt; Peace : Boolean;
Begin
  H := HumanP; P := DipWho;
  Peace := DealHas(DipDl, DI_PEACE);
  If AiDealOk(P, DipDl, H, P, Gap) Then
  Begin
    DealApply(H, P, DipDl);
    DealClr(DipDl);
    PlaySnd(SN_COIN);
    If Peace Then DipReply(DipLine(SL_PEACEYES, P), MO_HAPPY)
    Else DipReply(DipLine(SL_DEALYES, P), MO_HAPPY);
    Exit;
  End;
  If Peace And (Gap > 80) Then DipSay(DipLine(SL_PEACENO, P), MO_MOCK)
  Else If (Gap < 99999) And (Gap <= 60) Then DipSay(DipLine(SL_DEALNEAR, P), MO_WARY)
  Else If DipOp < -15 Then DipSay(DipLine(SL_DEALNO, P), MO_ANGRY)
  Else DipSay(DipLine(SL_DEALNO, P), MO_WARY);
End;

Procedure DiploClick(B : LongInt);
Var H, P, G, K, V, Gap : LongInt;
Begin
  H := HumanP; P := DipWho;
  If P >= MAXCIV Then Begin CsClick(B); Exit; End;
  Case B Of
    4001 : DipEnterTrade(False);
    4002 :
      Begin
        If Ask('D'#130'clarer la guerre '#133' ' + PlName(P) + ' ?', 'Diplomatie', MB_YESNO Or MB_QUERY) = MBID_YES Then
        Begin
          If (Rel^[P, H].FriendT > 0) Or (Rel^[P, H].DefT > 0) Then
            For K := 0 To MAXCIV - 1 Do
              If (K <> H) And (Rel^[K, H].Met <> 0) Then Rel^[K, H].Trust := Rel^[K, H].Trust - 20;
          DeclareWar(H, P);
          PlaySnd(SN_WAR);
          DipReply(DipLine(SL_WARRECV, P), MO_ANGRY);
          DipSc := SC_WARRECV;
        End;
      End;
    4003 : DipEnterTrade(True);
    4004 :
      If Opinion(P, H) >= 30 Then
      Begin
        SetFriends(P, H);
        DipReply(DipLine(SL_FRIENDYES, P), MO_HAPPY);
      End
      Else DipReply(DipLine(SL_FRIENDNO, P), MO_WARY);
    4005 :
      Begin
        DealClr(DipDl); DealAdd(DipDl, 0, DI_DEF, 0);
        If AiDealOk(P, DipDl, H, P, Gap) Or (Gap < 99999) Then
        Begin
          SetDefPact(H, P);
          DipReply(DipLine(SL_DEALYES, P), MO_HAPPY);
        End
        Else DipReply(DipLine(SL_REFUSED, P), MO_WARY);
        DealClr(DipDl);
      End;
    4006 :
      If Ask('D'#130'noncer ' + PlName(P) + ' devant le monde entier ?', 'Diplomatie', MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        Denounce(H, P);
        DipReply(DipLine(SL_DENRECV, P), MO_ANGRY);
      End;
    4007 : CloseDlg;
    4010 :
      Begin
        DealApply(H, P, DipDl);
        PlaySnd(SN_COIN);
        If DealHas(DipDl, DI_PEACE) Then DipReply(DipLine(SL_PEACEYES, P), MO_HAPPY)
        Else DipReply(DipLine(SL_DEALYES, P), MO_HAPPY);
        DealClr(DipDl);
      End;
    4011 :
      Begin
        Rel^[P, H].Memory := Rel^[P, H].Memory - 3;
        DealClr(DipDl);
        DipReply(DipLine(SL_REFUSED, P), MO_WARY);
      End;
    4012 :
      Begin
        DipMode := 1;
        DipSay('N'#130'gocions. Modifiez l''offre, puis proposez-la-moi.', MO_NEUTRAL);
      End;
    4013 :
      Begin
        SetFriends(P, H);
        DipReply(DipLine(SL_FRIENDYES, P), MO_HAPPY);
      End;
    4014 :
      Begin
        SetDefPact(P, H);
        DipReply(DipLine(SL_DEALYES, P), MO_HAPPY);
      End;
    4015 :
      Begin
        V := MinI(DipArg, Pl[H].Gold);
        Pl[H].Gold := Pl[H].Gold - V; Pl[P].Gold := Pl[P].Gold + V;
        Rel^[P, H].Memory := Rel^[P, H].Memory + 5;
        PlaySnd(SN_COIN);
        DipReply(DipLine(SL_DEMANDYES, P), MO_MOCK);
      End;
    4016 :
      Begin
        Rel^[P, H].Memory := Rel^[P, H].Memory - 8;
        DipReply(DipLine(SL_DEMANDNO, P), MO_ANGRY);
        If (Agg(P) >= 7) And (Rnd(2) = 0) Then
        Begin
          DeclareWar(P, H);
          DipSc := SC_WARDECL;
          DipSay(DipLine(SL_WARDECL, P), MO_ANGRY);
          DqN := 0;
        End;
      End;
    4017 :
      Begin
        If DipSc = SC_SETTLE Then Begin Rel^[P, H].Promise := Rel^[P, H].Promise Or 1; Rel^[P, H].PromT := 30; End
        Else Begin Rel^[P, H].Promise := Rel^[P, H].Promise Or 2; Rel^[P, H].PromT := 20; End;
        Rel^[P, H].Memory := Rel^[P, H].Memory + 3;
        DipReply(DipLine(SL_PROMISEOK, P), MO_NEUTRAL);
      End;
    4018 :
      Begin
        Rel^[P, H].Memory := Rel^[P, H].Memory - 10;
        DipReply(DipLine(SL_PROMISENO, P), MO_ANGRY);
      End;
    4020 : Begin DipRefresh; DipGreet; End;
    4300 : DipPropose;
    4301 : DipBalance;
    4302 : Begin DealClr(DipDl); DipSay('Reprenons depuis le d'#130'but.', MoodOf(DipOp)); End;
    4303 : Begin DipMode := 0; DipRefresh; DipGreet; End;
  Else
    If (B >= 4100) And (B < 4100 + MAXDI) Then DealDel(DipDl, B - 4100)
    Else If (B >= 4200) And (B < 4240) Then
    Begin
      G := (B - 4200) Div 20; K := (B - 4200) Mod 20;
      If G = 0 Then V := H Else V := P;
      Case K Of
        0 : DealAdd(DipDl, G, DI_GOLD, MinI(10, Pl[V].Gold));
        1 : DealAdd(DipDl, G, DI_GOLD, MinI(50, Pl[V].Gold));
        2 : DealAdd(DipDl, G, DI_GPT, 2);
        3 :
          Begin
            If G = 0 Then K := NextLux(H, P, 0) Else K := NextLux(P, H, 1);
            If K > 0 Then DealAdd(DipDl, G, DI_LUX, K) Else PlaySnd(SN_ERR);
          End;
        4 : DealAdd(DipDl, G, DI_OPEN, 0);
        5 : DealAdd(DipDl, G, DI_EMB, 0);
        6 :
          Begin
            K := NextCity(V, G);
            If K >= 0 Then DealAdd(DipDl, G, DI_CITY, K) Else PlaySnd(SN_ERR);
          End;
      End;
      { pas plus d'or que le tresor }
      For K := 0 To DipDl.N - 1 Do
        If DipDl.Kd[K] = DI_GOLD Then
        Begin
          If DipDl.Sd[K] = 0 Then V := H Else V := P;
          DipDl.Vl[K] := MinI(DipDl.Vl[K], MaxI(0, Pl[V].Gold));
        End;
    End
    Else If (B >= 4240) And (B <= 4243) Then
      Case B Of
        4240 : DealAdd(DipDl, 0, DI_PEACE, 0);
        4241 : DealAdd(DipDl, 0, DI_DEF, 0);
        4242 : DealAdd(DipDl, 0, DI_RES, 0);
        4243 : DealAdd(DipDl, 0, DI_FRIEND, 0);
      End;
  End;
End;

{ ---- visite d'une cite-Etat : l'emissaire ---- }

Function CsLine(Cl, Cs : LongInt) : String;
Begin
  CsLine := CsLineT[Cl * 5 + Pl[Cs].CSKind];
End;

Function CsMood(Cs : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := Rel^[Cs, HumanP].Infl;
  If Rel^[Cs, HumanP].War <> 0 Then CsMood := MO_ANGRY
  Else If V >= CS_FRIEND Then CsMood := MO_HAPPY
  Else If V >= 0 Then CsMood := MO_NEUTRAL
  Else CsMood := MO_WARY;
End;

Procedure CsGreet;
Var Cs : LongInt;
Begin
  Cs := DipWho;
  If Rel^[Cs, HumanP].War <> 0 Then DipSay(CsLine(CL_WAR, Cs), MO_ANGRY)
  Else If Pl[Cs].Ally = HumanP Then DipSay(CsLine(CL_ALLY, Cs), MO_HAPPY)
  Else If Rel^[Cs, HumanP].Infl >= CS_FRIEND Then DipSay(CsLine(CL_FRIEND, Cs), MO_HAPPY)
  Else DipSay(CsLine(CL_GREET, Cs), CsMood(Cs));
End;

Procedure CsVisit(Cs : LongInt);
Begin
  If (Cs < MAXCIV) Or (HumanP < 0) Then Exit;
  DipWho := Cs; DipSc := SC_CS; DipMode := 0; DipArg := 0;
  DipPorW := DipWhoPortrait(Cs);
  OpenDlg(DK_DIPLO);
  CsGreet;
End;

Procedure DrawCsScene;
Var Px, Py, Cs, H, Y, X, V, K, N, Al, Q : LongInt; S : String;
Begin
  Cs := DipWho; H := HumanP;
  DlgFrame('Cit'#130'-'#144'tat de ' + PlName(Cs) + ' (' + CSTypeName[Pl[Cs].CSKind] + ')', 624, 404);
  Px := DlgX + 12; Py := DlgY + 30;
  PorFrameH(Px, Py, PORH);
  PorClipH := PORH;
  DrawPortrait(Px, Py, DipPorW, DipMood, DipTalking);
  DTxB(8, 294, Fit('Envoy'#130' de ' + PlName(Cs), 29), C_TITLE);
  DTx(8, 311, Fit('Cit'#130'-'#144'tat ' + CSTypeName[Pl[Cs].CSKind], 29), C_TEXT);
  Al := Pl[Cs].Ally;
  If Al >= 0 Then S := PlName(Al) Else S := 'personne';
  If Al = H Then DTx(8, 328, Fit('Alli'#130'e de : vous', 29), C_GREEN) Else DTx(8, 328, Fit('Alli'#130'e de : ' + S, 29), C_TEXT);
  If Rel^[Cs, H].War <> 0 Then DTx(8, 345, 'En guerre contre vous', C_RED)
  Else DTx(8, 345, 'En paix avec vous', C_TEXT);
  DTx(8, 362, Fit('Villes : ' + IStr(Pl[Cs].NCity) + '   Or : ' + IStr(Pl[Cs].Gold), 29), C_DIM);
  { bulle }
  Bubble(DlgX + 264, DlgY + 30, DlgX + DlgW - 12, DlgY + 110, DlgY + 58);
  K := WrapAbs(DlgX + 276, DlgY + 37, 40, 4, DipChars, DipText, C_BLACK);
  { influence }
  Sunken(264, 120, DlgW - 12, 240, C_WHITE);
  V := Rel^[Cs, H].Infl;
  If Al = H Then S := 'Alli'#130 Else If V >= CS_FRIEND Then S := 'Ami' Else If V < 0 Then S := 'Hostile' Else S := 'Neutre';
  DTx(268, 122, 'Votre influence : ' + IStr(V) + '  (' + S + ')', C_TEXT);
  { jauge de -60 a 120 : reperes ami (30) et allie (60) }
  X := DlgX + 272;
  Rect(X, DlgY + 142, X + 324, DlgY + 152, C_LGRAY);
  Bevel(X - 1, DlgY + 141, X + 325, DlgY + 153, C_DGRAY, C_WHITE);
  K := (Clamp(V, -60, 120) + 60) * 324 Div 180;
  If V >= 0 Then Rect(X + 108, DlgY + 143, X + K, DlgY + 151, C_GREEN)
  Else Rect(X + K, DlgY + 143, X + 108, DlgY + 151, C_RED);
  Rect(X + 108, DlgY + 140, X + 108, DlgY + 154, C_BLACK);
  Rect(X + 162, DlgY + 138, X + 162, DlgY + 156, C_TITLE);
  Rect(X + 216, DlgY + 138, X + 216, DlgY + 156, C_GOLD);
  Text8(X + 150, DlgY + 156, 'ami', C_TITLE);
  Text8(X + 202, DlgY + 156, 'alli'#130, C_GOLD);
  DTx(268, 172, Fit(CsBonusT[Pl[Cs].CSKind], 42), C_DIM);
  DTx(268, 190, 'Qu'#136'te :', C_TITLE);
  K := WrapAbs(DlgX + 332, DlgY + 190, 34, 2, 255, QuestText(Cs), C_TEXT);
  If Pl[Cs].QuestK <> QK_NONE Then
  Begin
    If Pl[Cs].QuestT > 1 Then DTx(268, 222, 'Il reste ' + IStr(Pl[Cs].QuestT) + ' tours.', C_DIM)
    Else DTx(268, 222, 'Dernier tour pour la qu'#136'te.', C_DIM);
  End;
  { autres influences }
  N := 0;
  S := '';
  For Q := 0 To MAXCIV - 1 Do
    If (Q <> H) And (Pl[Q].Alive <> 0) And (Rel^[H, Q].Met <> 0) And (Rel^[Cs, Q].Infl >= 10) And (N < 3) Then
    Begin
      If S <> '' Then S := S + ', ';
      S := S + PlName(Q) + ' ' + IStr(Rel^[Cs, Q].Infl);
      Inc(N);
    End;
  If S = '' Then S := 'aucune';
  DTx(264, 246, Fit('Autres influences : ' + S, 43), C_DIM);
  { actions }
  Y := 268;
  DBtn(264, Y, 378, Y + 21, 'Offrir 100 or', 4500, (Pl[H].Gold >= 100) And (Rel^[Cs, H].War = 0));
  DBtn(384, Y, 498, Y + 21, 'Offrir 250 or', 4501, (Pl[H].Gold >= 250) And (Rel^[Cs, H].War = 0));
  DBtn(504, Y, DlgW - 12, Y + 21, 'Offrir 500 or', 4502, (Pl[H].Gold >= 500) And (Rel^[Cs, H].War = 0));
  If Rel^[Cs, H].War <> 0 Then
    DBtn(264, Y + 28, DlgW - 12, Y + 49, 'Proposer la ~paix', 4503, Rel^[Cs, H].Turns >= 8)
  Else DBtn(264, Y + 28, DlgW - 12, Y + 49, 'D'#130'clarer la ~guerre', 4503, Al <> H);
  DTx(264, Y + 60, Fit('Votre or : ' + IStr(Pl[H].Gold), 40), C_DIM);
  DBtn(DlgW - 120, DlgH - 32, DlgW - 12, DlgH - 10, 'Au ~revoir', 4007, True);
End;

Procedure CsClick(B : LongInt);
Var Cs, H, V : LongInt;
Begin
  Cs := DipWho; H := HumanP;
  Case B Of
    4500, 4501, 4502 :
      Begin
        Case B Of
          4500 : V := CsGift(H, Cs, 100);
          4501 : V := CsGift(H, Cs, 250);
        Else V := CsGift(H, Cs, 500);
        End;
        PlaySnd(SN_COIN);
        DipSay(CsLine(CL_THANKS, Cs) + ' (+' + IStr(V) + ' d''influence)', MO_HAPPY);
      End;
    4503 :
      If Rel^[Cs, H].War <> 0 Then
      Begin
        MakePeace(H, Cs);
        Rel^[Cs, H].Infl := -20;
        DipSay('Soit. La paix, mais nous n''oublierons pas.', MO_WARY);
      End
      Else If Ask('D'#130'clarer la guerre '#133' ' + PlName(Cs) + ' ?', 'Cit'#130'-'#144'tat', MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        DeclareWar(H, Cs);
        PlaySnd(SN_WAR);
        DipSay(CsLine(CL_WAR, Cs), MO_ANGRY);
      End;
    4007 : CloseDlg;
  End;
End;

{ /DIPLO:n [/SCENE:s] : partie jouee par l'IA pendant /AVANCE:n tours, puis
  scene de diplomatie avec le dirigeant n (essais et captures) ; /SCENE:100 :
  ecran d'echange ; /CS:t : visite d'une cite-Etat du type t }
Procedure DiploTestStart;
Var K, Q, H : LongInt; D : TDeal;
Begin
  SizeArg := Clamp(SizeArg, 0, NSIZE - 1);
  K := (Clamp(DiploArg, 0, NCIV - 1) + 1) Mod NCIV;
  NewGame(SizeArg, W_CONTINENTS, SizeCiv[SizeArg], 3, 1, K, Seed);
  AutoAll := 1;
  For K := 1 To AdvArg Do
    If GameOver = 0 Then FullRound;
  AutoAll := 0; RoundP := -1; TitleMode := 0;
  H := HumanP;
  DipCensus;
  For K := NC - 1 DownTo 0 Do
    If (C^[K].Alive <> 0) And (C^[K].Own = H) Then CenterOn(C^[K].Pos);
  BgDirty := True; MiniDirty := True;
  If CsArg >= 0 Then
  Begin
    For Q := MAXCIV To MAXCIV + MAXCS - 1 Do
      If (Pl[Q].Alive <> 0) And (Pl[Q].CSKind = CsArg Mod 5) Then
      Begin
        Meet(H, Q);
        If Pl[Q].QuestK = QK_NONE Then CsNewQuest(Q);
        DqN := 0;
        CsVisit(Q);
        Exit;
      End;
    Exit;
  End;
  Q := -1;
  For K := 0 To MAXCIV - 1 Do
    If (K <> H) And (Pl[K].Alive <> 0) And (Pl[K].Civ = DiploArg) Then Q := K;
  If Q < 0 Then
    For K := 0 To MAXCIV - 1 Do
      If (Q < 0) And (K <> H) And (Pl[K].Alive <> 0) Then Q := K;
  If Q < 0 Then Exit;
  Pl[Q].Civ := Clamp(DiploArg, 0, NCIV - 1);
  Meet(H, Q);
  { /ECRAN:n : ecrans des merveilles et des victoires (essais, captures) }
  If EcranArg > 0 Then
  Begin
    DqN := 0; WonQN := 0;
    Case EcranArg Of
      1 : Begin
            OpenDlg(DK_WONDERS); WonSel := B_FIRSTWONDER;
            For K := B_LASTWONDER DownTo B_FIRSTWONDER Do
              If BldOwner[K] >= 0 Then WonSel := K;
            DlgPage := (WonSel - B_FIRSTWONDER) Div WPAGE;
          End;
      2 : Begin
            K := Clamp(SceneArg, B_FIRSTWONDER, B_LASTWONDER);
            If (BldOwner[K] < 0) And (Pl[Q].Capital >= 0) Then
            Begin
              BldOwner[K] := Pl[Q].Capital; C^[Pl[Q].Capital].B[K] := 1;
            End;
            If BldOwner[K] >= 0 Then
            Begin
              WonderQueue(K, C^[BldOwner[K]].Own);
              WonderNext;
            End;
          End;
      3 : OpenDlg(DK_VICT);
      4 : Begin Win(H, Clamp(SceneArg, 1, 5)); OpenDlg(DK_END); End;
      5 : Begin Win(Q, Clamp(SceneArg, 1, 5)); OpenDlg(DK_END); End;
    Else EcranTest3(H);
    End;
    Exit;
  End;
  DealClr(D);
  If (SceneArg = SC_WARDECL) Or (SceneArg = SC_PEACEOFF) Then
  Begin
    DeclareWar(Q, H);
    Rel^[Q, H].Turns := 12; Rel^[H, Q].Turns := 12;
    DealAdd(D, 1, DI_PEACE, 0);
    If SceneArg = SC_PEACEOFF Then DealAdd(D, 1, DI_GOLD, 80);
  End;
  If SceneArg = SC_TRADE Then
  Begin
    K := SpareLux(H, Q);
    If K > 0 Then DealAdd(D, 0, DI_LUX, K) Else DealAdd(D, 0, DI_OPEN, 0);
    DealAdd(D, 1, DI_GOLD, 120); DealAdd(D, 1, DI_EMB, 0);
  End;
  DqN := 0;
  DipCensus;
  If SceneArg = 100 Then
  Begin
    DipTalk(Q);
    DipEnterTrade(False);
    DealAdd(DipDl, 0, DI_GOLD, MinI(100, Pl[H].Gold)); DealAdd(DipDl, 0, DI_OPEN, 0);
    DealAdd(DipDl, 1, DI_EMB, 0); DealAdd(DipDl, 1, DI_GPT, 3);
    DipBalance;
  End
  Else DipOpen(Q, SceneArg, 150, D);
End;

Procedure DlgClick(X, Y : LongInt; Right : Boolean);
Var B, K, Cn, P : LongInt;
Begin
  B := BtHit(X, Y);
  If Right And (DlgK = DK_CITY) And (B >= B_LIST) And (B < B_LIST + 160) Then
  Begin
    Cn := DlgArg; K := B - B_LIST;
    For P := 0 To 3 Do
      If C^[Cn].QK[P] = 0 Then
      Begin
        C^[Cn].QK[P] := ChK[K]; C^[Cn].QI[P] := ChI[K];
        If C^[Cn].BuildK = BK_NONE Then NextInQueue(Cn);
        PlaySnd(SN_CLICK);
        Exit;
      End;
    Exit;
  End;
  If Right Then
  Begin
    If DlgK <> DK_NEW Then CloseDlg;
    Exit;
  End;
  If B = 0 Then Exit;
  If (B = B_CLOSE) Or (B = B_CANCEL) Then
  Begin
    If (DlgK = DK_CAPTURE) Then Exit;
    CloseDlg;
    Exit;
  End;
  If DlgK >= DK_POLICY Then
  Begin
    DlgClick3(B);
    Exit;
  End;
  Case DlgK Of
    DK_NEW :
      If B = B_OK Then
      Begin
        DlgK := DK_NONE;
        StartGame(True);
      End
      Else If (B >= B_DEC) And (B < B_DEC + 6) Then
      Begin
        K := B - B_DEC;
        Case K Of
          0 : NewSel[0] := (NewSel[0] + NCIV) Mod (NCIV + 1);
          1 : NewSel[1] := (NewSel[1] + NSIZE - 1) Mod NSIZE;
          2 : NewSel[2] := (NewSel[2] + NWORLD - 1) Mod NWORLD;
          3 : NewSel[3] := (NewSel[3] + NDIFF - 1) Mod NDIFF;
          4 : NewSel[4] := (NewSel[4] + NSPEED - 1) Mod NSPEED;
          5 : NewSel[5] := MaxI(1, NewSel[5] - 1);
        End;
        If K = 1 Then NewSel[5] := SizeCiv[NewSel[1]] - 1;
        PlaySnd(SN_CLICK);
      End
      Else If (B >= B_INC) And (B < B_INC + 6) Then
      Begin
        K := B - B_INC;
        Case K Of
          0 : NewSel[0] := (NewSel[0] + 1) Mod (NCIV + 1);
          1 : NewSel[1] := (NewSel[1] + 1) Mod NSIZE;
          2 : NewSel[2] := (NewSel[2] + 1) Mod NWORLD;
          3 : NewSel[3] := (NewSel[3] + 1) Mod NDIFF;
          4 : NewSel[4] := (NewSel[4] + 1) Mod NSPEED;
          5 : NewSel[5] := MinI(NewMaxOpp, NewSel[5] + 1);
        End;
        If K = 1 Then NewSel[5] := SizeCiv[NewSel[1]] - 1;
        PlaySnd(SN_CLICK);
      End;
    DK_CITY :
      Begin
        Cn := DlgArg;
        If B = B_OK Then CloseDlg
        Else If B = B_PREV Then Begin DlgArg := CityStep(Cn, -1); DlgTop := 0; CenterOn(C^[DlgArg].Pos); End
        Else If B = B_NEXT Then Begin DlgArg := CityStep(Cn, 1); DlgTop := 0; CenterOn(C^[DlgArg].Pos); End
        Else If B = B_BUY Then BuyNow(Cn)
        Else If B = B_UP Then DlgTop := MaxI(0, DlgTop - 4)
        Else If B = B_DOWN Then DlgTop := DlgTop + 4
        Else If B = B_FOCUS Then
        Begin
          C^[Cn].Focus := (C^[Cn].Focus + 1) Mod 5;
          AutoAssign(Cn); CityYields(Cn);
          PlaySnd(SN_CLICK);
        End
        Else If (B >= B_QUEUE) And (B < B_QUEUE + 4) Then
        Begin
          For P := B - B_QUEUE To 2 Do
          Begin
            C^[Cn].QK[P] := C^[Cn].QK[P + 1]; C^[Cn].QI[P] := C^[Cn].QI[P + 1];
          End;
          C^[Cn].QK[3] := 0;
        End
        Else If (B >= B_TILE) And (B <= B_TILE + 36) Then ToggleWork(Cn, B - B_TILE)
        Else If (B >= B_LIST) And (B < B_LIST + 160) Then
        Begin
          K := B - B_LIST;
          If (C^[Cn].Flags And CF_PUPPET) <> 0 Then
          Begin
            Status('Une marionnette choisit seule sa production.');
            Exit;
          End;
          SetBuild(Cn, ChK[K], ChI[K]);
          EvCity := 0;
          PlaySnd(SN_CLICK);
        End;
      End;
    DK_TECH :
      If B = B_OK Then CloseDlg
      Else If B = B_LEFT Then Dec(TechScroll)
      Else If B = B_RIGHT Then Inc(TechScroll)
      Else If (B >= B_LIST) And (B < B_LIST + NTECH) Then
      Begin
        PickTech(B - B_LIST);
        If Not NeedTech Then CloseDlg;
      End;
    DK_CAPTURE :
      Begin
        Cn := CapturePend;
        If (Cn >= 0) And (C^[Cn].Alive <> 0) Then
        Begin
          If B = B_ANNEX Then C^[Cn].Flags := C^[Cn].Flags And Not CF_PUPPET
          Else If B = B_PUPPET Then C^[Cn].Flags := C^[Cn].Flags Or CF_PUPPET
          Else If B = B_RAZE Then C^[Cn].Flags := C^[Cn].Flags Or CF_RAZE;
          CalcHappiness(HumanP);
        End;
        CapturePend := -1;
        DlgK := DK_NONE;
        BgDirty := True;
      End;
    DK_PROMO :
      If B = B_OK Then CloseDlg
      Else If (B >= B_LIST) And (B < B_LIST + NPROMO) And MyUnit(SelU) Then
      Begin
        ApplyPromo(SelU, B - B_LIST);
        PlaySnd(SN_PROMO);
        CloseDlg;
      End;
    DK_SAVE, DK_LOAD :
      If (B >= B_LIST) And (B < B_LIST + 4) Then
      Begin
        K := B - B_LIST;
        If DlgK = DK_SAVE Then
        Begin
          CloseDlg;
          If SaveSlot(K) Then
          Begin
            Status('Partie enregistr'#130'e (emplacement ' + IStr(K + 1) + ').'); PlaySnd(SN_BUILD);
          End
          Else Begin Status('Impossible d''enregistrer IMPERIUM.SAV.'); PlaySnd(SN_ERR); End;
        End
        Else
        Begin
          CloseDlg;
          If LoadSlot(K) Then
          Begin
            SelU := -1; ActU := -1; AnimK := -1; FxN := 0; FtN := 0; PvU := -2; TitleMode := 0; AdvCur := -1;
            If HumanP >= 0 Then
            Begin
              CenterOn(Pl[HumanP].StartPos);
              For P := 0 To NC - 1 Do
                If (C^[P].Alive <> 0) And (C^[P].Own = HumanP) And ((C^[P].Flags And CF_CAPITAL) <> 0) Then CenterOn(C^[P].Pos);
              SelectNext;
            End
            Else RoundP := 0;
            BgDirty := True; MiniDirty := True;
            Status('Partie charg'#130'e (emplacement ' + IStr(K + 1) + ').');
            PlaySnd(SN_BUILD);
          End
          Else
          Begin
            Status('Impossible de lire cet emplacement.');
            PlaySnd(SN_ERR);
            If Not GameReady Then StartGame(False);
          End;
        End;
      End;
    DK_CIVS :
      If B = B_OK Then CloseDlg
      Else If B = B_PREV Then DlgPage := MaxI(0, DlgPage - 1)
      Else If B = B_NEXT Then Inc(DlgPage)
      Else If (B >= B_TALK) And (B < B_TALK + MAXPL) Then
      Begin
        K := B - B_TALK;
        If K < MAXCIV Then DipTalk(K) Else CsVisit(K);
      End
      Else If (B >= B_WAR) And (B < B_WAR + MAXPL) Then
      Begin
        K := B - B_WAR;
        If Ask('D'#130'clarer la guerre '#133' ' + PlName(K) + ' ?', 'Imperium', MB_YESNO Or MB_QUERY) = MBID_YES Then
        Begin
          DeclareWar(HumanP, K);
          PlaySnd(SN_WAR);
        End;
      End
      Else If (B >= B_PEACE) And (B < B_PEACE + MAXPL) Then
      Begin
        K := B - B_PEACE;
        { l'IA accepte si la guerre lui coute ou si elle est plus faible }
        If (MilStrength(K) * 10 < MilStrength(HumanP) * 12) Or (Rel^[K, HumanP].Turns > 25) Then
        Begin
          MakePeace(HumanP, K);
          Note(HumanP, PlName(K) + ' accepte la paix.');
          Status(PlName(K) + ' accepte la paix.');
        End
        Else Status(PlName(K) + ' refuse la paix pour le moment.');
      End;
    DK_CITIES :
      If B = B_OK Then CloseDlg
      Else If (B >= B_LIST) And (B < B_LIST + MAXC) Then
      Begin
        K := B - B_LIST;
        CenterOn(C^[K].Pos);
        OpenCity(K);
      End;
    DK_END :
      If B = B_NEWG Then Begin DlgK := DK_NEW; End
      Else If B = B_SEL Then OpenDlg(DK_VICT)
      Else If B = B_WATCH Then
      Begin
        CloseDlg;
        If HumanP >= 0 Then GameOver := 0;
        HumanP := -1; RoundP := 0;
        BgDirty := True; MiniDirty := True;
      End
      Else If B = B_QUIT Then Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    DK_HELP :
      If B = B_OK Then CloseDlg
      Else If B = B_PREV Then DlgPage := MaxI(0, DlgPage - 1)
      Else If B = B_NEXT Then DlgPage := MinI(8, DlgPage + 1);
    DK_UNITS :
      If B = B_OK Then CloseDlg
      Else If B = B_PREV Then DlgPage := MaxI(0, DlgPage - 1)
      Else If B = B_NEXT Then Inc(DlgPage)
      Else If B = B_SEL Then Begin DlgArg := 1 - DlgArg; DlgPage := 0; End;
    DK_LEADERS :
      If B = B_OK Then CloseDlg Else GalClick(B);
    DK_DIPLO : DiploClick(B);
    DK_WONDERS :
      If B = B_OK Then CloseDlg Else WondersClick(B);
    DK_VICT :
      If B = B_OK Then
      Begin
        If GameOver <> 0 Then OpenDlg(DK_END) Else CloseDlg;
      End;
  Else
    If B = B_OK Then CloseDlg;
  End;
End;

{ ==================================================================== }
{ Partie 26 : image complete, souris, clavier, menus, fenetre PM         }
{ ==================================================================== }

Const
  CM_MINITOG = 208;

Var
  MenuT : Array[0..4095] Of Byte;
  MenuLen, MDepth : LongInt;
  MStk, MCnt : Array[0..7] Of LongInt;

Procedure Resize(W, H : LongInt);
Begin
  CW := Clamp(W, 160, MaxVW); CH := Clamp(H, 160, MaxVH);
  ScrW := (CW + 3) And Not 3; ScrH := CH;
  HdrInit(LongInt(@BmiV), ScrW, ScrH);
  MapTop := TopH; MapBot := ScrH;
  If GameReady Then ClampView;
  BgDirty := True; PrvOk := 0;
End;

Procedure SetZoom(Z : LongInt);
Var I : LongInt;
Begin
  Z := Clamp(Z, 0, NZOOM - 1);
  If Z = Zoom Then Exit;
  I := ScreenTile(CW Div 2, (MapTop + MapBot) Div 2);
  Zoom := Z;
  If I >= 0 Then CenterOn(I) Else ClampView;
  BgDirty := True; PvU := -2;
End;

{ rendements sur la carte (touche Y) }
Procedure DrawYields;
Var R, C2, R0, R1, C0, C1, I, Sx, Sy, W, H, Rr, F, Pr, G, Sc, Cu, Fa, N : LongInt;
Begin
  W := ZW[Zoom]; H := ZH[Zoom]; Rr := ZR[Zoom];
  R0 := MaxI(0, (ViewY - H) Div Rr - 1);
  R1 := MinI(MapH - 1, (ViewY + (MapBot - MapTop) + H) Div Rr + 1);
  C0 := ViewX Div W - 1; C1 := (ViewX + ScrW) Div W + 1;
  SetClip(0, MapTop, CW - 1, MapBot - 1);
  For R := R0 To R1 Do
    For C2 := C0 To C1 Do
    Begin
      I := R * MapW + ((C2 Mod MapW) + MapW) Mod MapW;
      If Not Explored(HumanP, I) Then Continue;
      Sx := C2 * W + (R And 1) * (W Div 2) + W Div 2 - ViewX;
      Sy := R * Rr + H Div 2 - ViewY + MapTop;
      TileYield(I, MaxI(0, HumanP), F, Pr, G, Sc, Cu, Fa);
      For N := 0 To MinI(F, 5) - 1 Do Begin Rect(Sx - 10 + N * 4, Sy + 6, Sx - 8 + N * 4, Sy + 8, C_BLACK); Rect(Sx - 10 + N * 4, Sy + 6, Sx - 9 + N * 4, Sy + 7, Col(R_GREEN, 6)); End;
      For N := 0 To MinI(Pr, 5) - 1 Do Begin Rect(Sx - 10 + N * 4, Sy + 10, Sx - 8 + N * 4, Sy + 12, C_BLACK); Rect(Sx - 10 + N * 4, Sy + 10, Sx - 9 + N * 4, Sy + 11, Col(R_ORANGE, 6)); End;
      For N := 0 To MinI(G, 5) - 1 Do Begin Rect(Sx - 10 + N * 4, Sy + 14, Sx - 8 + N * 4, Sy + 16, C_BLACK); Rect(Sx - 10 + N * 4, Sy + 14, Sx - 9 + N * 4, Sy + 15, Col(R_GOLD, 7)); End;
    End;
  NoClip;
End;

Procedure RenderAll;
Begin
  BtN := 0; DlgX := 0; DlgY := 0;
  If (Scr = Nil) Or (Bg = Nil) Then Exit;
  If Not GameReady Then
  Begin
    Target(Scr, ScrW, ScrH, 1);
    Rect(0, 0, ScrW - 1, ScrH - 1, C_DGRAY);
    If DlgK <> DK_NONE Then DrawDialog;
    Exit;
  End;
  If SightDirty <> 0 Then
  Begin
    BgDirty := True; MiniDirty := True; SightDirty := 0;
  End;
  If BgDirty Then RenderBg;
  Move(Bg^[0], Scr^[0], ScrW * ScrH);
  Target(Scr, ScrW, ScrH, 1);
  NoClip;
  DrawMapUnits;
  If YieldOn Then DrawYields;
  DrawPreview;
  DrawFx;
  NoClip;
  DrawTopBar;
  DrawNotes;
  DrawUnitPanel;
  DrawMiniMap;
  DrawAdvisor;
  DrawTileTip;
  If DlgK <> DK_NONE Then
  Begin
    BtN := 0;
    DrawDialog;
  End;
  Inc(Frames);
End;

{ copie dans la fenetre : seules les bandes qui ont change }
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

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  RenderAll;
  Blit(Hps);
  Dummy := WinEndPaint(Hps);
  PrvOk := 0;
End;

{ ---- souris ---- }

Function OverUi(X, Y : LongInt) : Boolean;
Begin
  OverUi := True;
  If Y < MapTop Then Exit;
  If BtHit(X, Y) <> 0 Then Exit;
  If MyUnit(SelU) And (X < PNW) And (Y >= CH - PNH) Then Exit;
  If (MiniOn <> 0) And (X >= MiniX - 4) And (Y >= MiniY - 36) Then Exit;
  If (AdvCur >= 0) And (X >= CW - 384) And (Y < TopH + 180) Then Exit;
  OverUi := False;
End;

Procedure MiniGo(X, Y : LongInt);
Var Tx, Ty : LongInt;
Begin
  Tx := Clamp((X - MiniX) * MapW Div MaxI(1, MiniW), 0, MapW - 1);
  Ty := Clamp((Y - MiniY) * MapH Div MaxI(1, MiniH), 0, MapH - 1);
  CenterOn(Ty * MapW + Tx);
End;

Procedure MouseMove(Mp1 : LongInt);
Var X, Y, Ht : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  If (X <> MsX) Or (Y <> MsY) Then MsT := NowMs;
  MsX := X; MsY := Y; MsIn := 1;
  If DlgK <> DK_NONE Then Exit;
  If MiniDrag <> 0 Then
  Begin
    MiniGo(X, Y);
    Exit;
  End;
  If LDown <> 0 Then
  Begin
    If (AbsI(X - LDX) + AbsI(Y - LDY)) > 5 Then LMoved := 1;
    If LMoved <> 0 Then
    Begin
      ViewX := DragVX - (X - LDX); ViewY := DragVY - (Y - LDY);
      ClampView;
      BgDirty := True;
    End;
    Exit;
  End;
  If GameReady And Not OverUi(X, Y) Then Ht := ScreenTile(X, Y) Else Ht := -1;
  If Ht <> HoverT Then
  Begin
    HoverT := Ht;
    UpdatePreview;
  End;
End;

Procedure MapClick(X, Y : LongInt);
Var I, M, Cc, Cn : LongInt; OwnM, OwnC : Boolean;
Begin
  I := ScreenTile(X, Y);
  If (I < 0) Or Not GameReady Then Exit;
  If HumanP < 0 Then
  Begin
    CenterOn(I);
    Exit;
  End;
  M := T^[I].UM; Cc := T^[I].UC;
  OwnM := MyUnit(M); OwnC := MyUnit(Cc);
  Cn := -1;
  If ((T^[I].Flags And TF_CITY) <> 0) Then Cn := T^[I].City;
  If (Cn >= 0) And (C^[Cn].Own = HumanP) Then
    If (Not OwnM And Not OwnC) Or (MyUnit(SelU) And (U^[SelU].Pos = I)) Then
    Begin
      OpenCity(Cn);
      Exit;
    End;
  If OwnM Or OwnC Then
  Begin
    If OwnM And OwnC And (SelU = M) Then SelU := Cc
    Else If OwnM Then SelU := M
    Else SelU := Cc;
    PvU := -2; ActU := -1;
    PlaySnd(SN_CLICK);
    Exit;
  End;
  If MyUnit(SelU) And HumanTurn Then
  Begin
    OrderTo(SelU, I);
    Exit;
  End;
  If Cn >= 0 Then Status(C^[Cn].Name + ' (' + PlName(C^[Cn].Own) + '), ' + IStr(C^[Cn].Pop) + ' habitants, force ' + IStr(CityStrength(Cn)));
End;

Procedure Command(Cm : LongInt); Forward;

Procedure MouseDown(Mp1 : LongInt);
Var X, Y, B : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  MouseMove(Mp1);
  If DlgK <> DK_NONE Then
  Begin
    DlgClick(X, Y, False);
    Exit;
  End;
  B := BtHit(X, Y);
  If B = CM_MINI Then
  Begin
    MiniDrag := 1;
    MiniGo(X, Y);
    Exit;
  End;
  If B <> 0 Then
  Begin
    Command(B);
    Exit;
  End;
  If Y >= MapTop Then
  Begin
    LDown := 1; LDX := X; LDY := Y; LMoved := 0; DragVX := ViewX; DragVY := ViewY;
  End;
End;

Procedure MouseUp(Mp1 : LongInt);
Var X, Y : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  MiniDrag := 0;
  If LDown <> 0 Then
  Begin
    LDown := 0;
    If LMoved = 0 Then MapClick(X, Y);
  End;
End;

Procedure MouseRight(Mp1 : LongInt);
Var X, Y, I : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  If DlgK <> DK_NONE Then
  Begin
    DlgClick(X, Y, True);
    Exit;
  End;
  If OverUi(X, Y) Then Exit;
  I := ScreenTile(X, Y);
  If MyUnit(SelU) And (I >= 0) Then OrderTo(SelU, I);
End;

Procedure MouseDbl(Mp1 : LongInt);
Var X, Y, I : LongInt;
Begin
  X := S16(Lo16(Mp1)); Y := CH - 1 - S16(Hi16(Mp1));
  If (DlgK <> DK_NONE) Or OverUi(X, Y) Or Not GameReady Then Exit;
  I := ScreenTile(X, Y);
  If (I >= 0) And ((T^[I].Flags And TF_CITY) <> 0) Then OpenCity(T^[I].City);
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
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_ADVON, AdvOn <> 0); SetMark(CM_EDGE, EdgeOn <> 0);
  SetMark(CM_FASTAI, FastAI <> 0); SetMark(CM_GRID, GridOn); SetMark(CM_YIELD, YieldOn); SetMark(CM_RES, ResOn);
  SetMark(CM_AUTO, AutoAll <> 0); SetMark(CM_MINITOG, MiniOn <> 0);
  SetMark(CM_BATTLE, BattleOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0);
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
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1001, '~Fichier');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie...');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer...' + #9 + 'F2');
  MItem(MIS_TEXT, 0, CM_LOAD, '~Charger...' + #9 + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1002, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENDTURN, '~Tour suivant' + #9 + 'Entr'#130'e');
  MItem(MIS_TEXT, 0, CM_NEXTU, '~Unit'#130' suivante' + #9 + 'N');
  MItem(MIS_TEXT, 0, CM_CITYSCR, '~Ville choisie...');
  MSep;
  MItem(MIS_TEXT, 0, CM_AUTO, 'Mode ~automatique (l''IA joue)');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1003, 'A~ffichage');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_ZIN, '~Rapprocher' + #9 + '+');
  MItem(MIS_TEXT, 0, CM_ZOUT, '~'#144'loigner' + #9 + '-');
  MItem(MIS_TEXT, 0, CM_CAPITAL, '~Capitale' + #9 + 'D'#130'but');
  MSep;
  MItem(MIS_TEXT, 0, CM_GRID, '~Grille' + #9 + 'G');
  MItem(MIS_TEXT, 0, CM_YIELD, 'Re~ndements' + #9 + 'Y');
  MItem(MIS_TEXT, 0, CM_RES, 'Ressou~rces');
  MItem(MIS_TEXT, 0, CM_MINITOG, '~Minicarte');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1004, '~Civilisation');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_TECH, '~Technologies...' + #9 + 'T');
  MItem(MIS_TEXT, 0, CM_CITIES, '~Villes...' + #9 + 'F5');
  MItem(MIS_TEXT, 0, CM_CIVS, '~Empire et relations...' + #9 + 'F4');
  MSep;
  MItem(MIS_TEXT, 0, CM_DIPLO, '~Diplomatie et cit'#130's-'#144'tats...');
  MItem(MIS_TEXT, 0, CM_POLICY, '~Politiques sociales...' + #9 + 'O');
  MItem(MIS_TEXT, 0, CM_RELIG, '~Religions du monde...' + #9 + 'L');
  MItem(MIS_TEXT, 0, CM_GREAT, 'Personnages ~illustres...' + #9 + 'J');
  MItem(MIS_TEXT, 0, CM_TRADE, 'Routes ~commerciales...' + #9 + 'K');
  MItem(MIS_TEXT, 0, CM_CONGRESS, 'Congr'#138's ~mondial...' + #9 + 'X');
  MItem(MIS_TEXT, 0, CM_WONDERS, '~Merveilles du monde...' + #9 + 'F8');
  MItem(MIS_TEXT, 0, CM_VICT, '~Progression vers la victoire...' + #9 + 'F9');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1005, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_TEXT, 0, CM_ADVON, '~Assistant');
  MItem(MIS_TEXT, 0, CM_EDGE, 'D'#130'filement par les ~bords');
  MItem(MIS_TEXT, 0, CM_FASTAI, 'Tours de l''IA ~rapides');
  MItem(MIS_TEXT, 0, CM_BATTLE, 'Sc'#138'nes de ~combat');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 1006, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles' + #9 + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MItem(MIS_TEXT, 0, CM_TIP, '~Conseil du moment');
  MItem(MIS_TEXT, 0, CM_UNITS, '~Galerie des unit'#130's' + #9 + 'F6');
  MItem(MIS_TEXT, 0, CM_LEADERS, 'Galerie des ~dirigeants' + #9 + 'F7');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, #133' ~propos d''Imperium');
  MenuClose;
  MenuClose;
  Dis := 0;
End;

Procedure Soon(S : String);
Begin
  SoonText(S);
  OpenDlg(DK_SOON);
End;

Procedure Command(Cm : LongInt);
Var K : LongInt;
Begin
  If (Cm >= CU_FOUND) And (Cm < CM_NOTE) Then
  Begin
    UnitCmd(Cm);
    Exit;
  End;
  If (Cm >= CM_NOTE) And (Cm < CM_NOTE + 32) Then
  Begin
    K := Cm - CM_NOTE;
    If NoteP[K] >= 0 Then CenterOn(NoteP[K]);
    Exit;
  End;
  Case Cm Of
    CM_NEW : OpenDlg(DK_NEW);
    CM_SAVE :
      If HumanP >= 0 Then OpenDlg(DK_SAVE) Else Status('Aucune partie '#133' enregistrer : commencez une partie.');
    CM_LOAD : OpenDlg(DK_LOAD);
    CM_QUIT : Dummy := WinPostMsg(Frame, WM_CLOSE, 0, 0);
    CM_ENDTURN :
      If DlgK = DK_NONE Then
      Begin
        If (GameOver <> 0) And (RoundP < 0) Then OpenDlg(DK_END)
        Else If NeedTech Or (IdleCity >= 0) Then EndTurn
        Else If NextUnit(SelU) >= 0 Then SelectNext
        Else EndTurn;
      End;
    CM_NEXTU : SelectNext;
    CM_CITYSCR :
      If MyUnit(SelU) And ((T^[U^[SelU].Pos].Flags And TF_CITY) <> 0) Then OpenCity(T^[U^[SelU].Pos].City)
      Else If (HumanP >= 0) And (Pl[HumanP].Capital >= 0) Then OpenCity(Pl[HumanP].Capital);
    CM_AUTO :
      If HumanP >= 0 Then
      Begin
        AutoAll := 1 - AutoAll;
        If (AutoAll <> 0) And (RoundP < 0) Then RoundP := 0;
        SelU := -1;
      End;
    CM_ZIN : SetZoom(Zoom + 1);
    CM_ZOUT : SetZoom(Zoom - 1);
    CM_CAPITAL :
      If (HumanP >= 0) And (Pl[HumanP].Capital >= 0) Then CenterOn(C^[Pl[HumanP].Capital].Pos);
    CM_GRID : Begin GridOn := Not GridOn; BgDirty := True; End;
    CM_YIELD : YieldOn := Not YieldOn;
    CM_RES : Begin ResOn := Not ResOn; BgDirty := True; End;
    CM_MINITOG : MiniOn := 1 - MiniOn;
    CM_TECH : If HumanP >= 0 Then OpenDlg(DK_TECH);
    CM_TOPSCI : If HumanP >= 0 Then OpenDlg(DK_TECH);
    CM_CITIES : If HumanP >= 0 Then OpenDlg(DK_CITIES);
    CM_CIVS, CM_TOPGOLD : If HumanP >= 0 Then OpenDlg(DK_CIVS);
    CM_DIPLO : OpenDlg(DK_CIVS);
    CM_POLICY : If HumanP >= 0 Then Begin OpenDlg(DK_POLICY); DlgPage := PolPage(HumanP); NbSel := -1; End;
    CM_RELIG : If HumanP >= 0 Then OpenDlg(DK_RELIG);
    CM_GREAT : If HumanP >= 0 Then OpenDlg(DK_GREAT);
    CM_TRADE : If HumanP >= 0 Then OpenDlg(DK_TRADE);
    CM_CONGRESS : If HumanP >= 0 Then OpenDlg(DK_CONGRESS);
    CM_WONDERS : Begin OpenDlg(DK_WONDERS); If (WonSel < B_FIRSTWONDER) Or (WonSel > B_LASTWONDER) Then WonSel := B_FIRSTWONDER; End;
    CM_VICT : OpenDlg(DK_VICT);
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_ADVON : Begin AdvOn := 1 - AdvOn; If AdvOn = 0 Then AdvCur := -1; End;
    CM_EDGE : EdgeOn := 1 - EdgeOn;
    CM_FASTAI : FastAI := 1 - FastAI;
    CM_BATTLE : Begin BattleOn := 1 - BattleOn; SaveCfg; End;
    CM_MUSIC : Begin MusicOn := 1 - MusicOn; SaveCfg; End;
    CM_RULES : OpenDlg(DK_HELP);
    CM_KEYS : Begin OpenDlg(DK_HELP); DlgPage := 8; End;
    CM_TIP : Begin AdvCur := -1; AdvCheck(True); End;
    CM_ABOUT : OpenDlg(DK_ABOUT);
    CM_UNITS : Begin OpenDlg(DK_UNITS); DlgArg := 0; End;
    CM_LEADERS : Begin OpenDlg(DK_LEADERS); GalWho := 0; GalMood := MO_NEUTRAL; GalT0 := Tick; End;
    CM_ADVOK : AdvCur := -1;
    CM_ADVHIDE :
      Begin
        If AdvCur >= 0 Then AdvMask := AdvMask Or (1 Shl AdvCur);
        AdvCur := -1;
        SaveCfg;
      End;
  End;
  SetMarks;
End;

{ ---- clavier ---- }

Function DirKey(Fl, Vk : LongInt) : LongInt;
Begin
  DirKey := -1;
  If (Fl And KC_VIRTUALKEY) = 0 Then Exit;
  Case Vk Of
    VK_LEFT : DirKey := 0;
    VK_RIGHT : DirKey := 1;
    VK_UP : DirKey := 2;
    VK_DOWN : DirKey := 3;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, D : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  D := DirKey(Fl, Vk);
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
  If DlgK <> DK_NONE Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
    Begin
      If (DlgK <> DK_CAPTURE) And Not ((DlgK = DK_NEW) And Not GameReady) Then CloseDlg;
    End
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Begin
      If DlgK = DK_NEW Then Begin DlgK := DK_NONE; StartGame(True); End
      Else If DlgK <> DK_CAPTURE Then CloseDlg;
    End
    Else If DlgK = DK_TECH Then
    Begin
      If D = 0 Then Dec(TechScroll);
      If D = 1 Then Inc(TechScroll);
    End
    Else If DlgK = DK_CITY Then
    Begin
      If D = 2 Then DlgTop := MaxI(0, DlgTop - 1);
      If D = 3 Then Inc(DlgTop);
      If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEUP) Then DlgArg := CityStep(DlgArg, -1);
      If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEDOWN) Then DlgArg := CityStep(DlgArg, 1);
    End
    Else If DlgK = DK_HELP Then
    Begin
      If D = 0 Then DlgPage := MaxI(0, DlgPage - 1);
      If D = 1 Then DlgPage := MinI(8, DlgPage + 1);
    End
    Else If DlgK = DK_POLICY Then
    Begin
      If D = 0 Then Begin DlgPage := MaxI(0, DlgPage - 1); NbSel := -1; End;
      If D = 1 Then Begin DlgPage := MinI(NBR, DlgPage + 1); NbSel := -1; End;
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_SAVE); Exit; End;
      VK_F3 : Begin Command(CM_LOAD); Exit; End;
      VK_F4 : Begin Command(CM_CIVS); Exit; End;
      VK_F5 : Begin Command(CM_CITIES); Exit; End;
      VK_F6 : Begin Command(CM_UNITS); Exit; End;
      VK_F7 : Begin Command(CM_LEADERS); Exit; End;
      VK_F8 : Begin Command(CM_WONDERS); Exit; End;
      VK_F9 : Begin Command(CM_VICT); Exit; End;
      VK_ESC : Begin SelU := -1; ActU := -1; PvU := -2; AdvCur := -1; Exit; End;
      VK_ENTER, VK_NEWLINE : Begin EndTurn; Exit; End;
      VK_DELETE : Begin Command(CU_DISBAND); Exit; End;
      VK_HOME : Begin Command(CM_CAPITAL); Exit; End;
      VK_SPACE : Begin Command(CU_SKIP); Exit; End;
    End;
  End;
  If D >= 0 Then
  Begin
    KeyT[D] := 8;
    Exit;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' : Command(CU_SKIP);
      'N' : Command(CM_NEXTU);
      'B' : Command(CU_FOUND);
      'F' : Command(CU_FORT);
      'S' : Command(CU_SLEEP);
      'H' : Command(CU_HEAL);
      'E' : Command(CU_EXPLORE);
      'A' : Command(CU_AUTO);
      'R' : Command(CU_ROAD);
      'U' : Command(CU_UPGRADE);
      'P' : Command(CU_PROMO);
      'I' :
        If MyUnit(SelU) Then
        Begin
          D := BestImp(U^[SelU].Pos, HumanP);
          If (D > 0) And (D < NIMP) And (ImpOk(U^[SelU].Pos, HumanP, D) Or (D = I_FISH)) Then Command(CU_IMP + D)
          Else Status('Aucun am'#130'nagement utile ici.');
        End;
      'C' : If MyUnit(SelU) Then CenterOn(U^[SelU].Pos);
      'T' : Command(CM_TECH);
      'O' : Command(CM_POLICY);
      'L' : Command(CM_RELIG);
      'J' : Command(CM_GREAT);
      'K' : Command(CM_TRADE);
      'X' : Command(CM_CONGRESS);
      'G' : Command(CM_GRID);
      'Y' : Command(CM_YIELD);
      'M' : Command(CM_MINITOG);
      '+', '=' : SetZoom(Zoom + 1);
      '-', '_' : SetZoom(Zoom - 1);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ---- minuterie : tours de l'IA par tranches, animations, defilement ---- }

Procedure TimerTick;
Var K, Cap, Sp, Budget : LongInt; Done : Boolean;
Begin
  If (Modal <> 0) Or (Client = 0) Or (Scr = Nil) Then Exit;
  Inc(Tick);
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Then Exit;
  If GameReady Then
  Begin
    { manche des autres joueurs, par tranches de quelques dizaines de ms }
    If RoundP >= 0 Then
    Begin
      If (DlgK = DK_NONE) Or (HumanP < 0) Or (DlgK = DK_SOON) Then
      Begin
        If FastAI <> 0 Then Budget := 120 Else Budget := 40;
        If (HumanP < 0) And (DlgK <> DK_NONE) Then Budget := 15;
        Done := RoundStep(Budget);
        If Done Then
        Begin
          MiniDirty := True; BgDirty := True;
          If (HumanP >= 0) And (AutoAll = 0) Then HumanTurnStart
          Else
          Begin
            RoundP := -1;
            If GameOver <> 0 Then
            Begin
              If (HumanP >= 0) Then OpenDlg(DK_END);
            End
            Else WaitT := 10;
          End;
        End;
      End;
    End
    Else If HumanTurn And (DlgK = DK_NONE) And (WonQN > 0) Then WonderNext
    Else If HumanTurn And (DlgK = DK_NONE) And (DqN > 0) Then DipNextQueued
    Else If HumanTurn And (DlgK = DK_NONE) And (BtlN > 0) Then BtlNext
    Else If HumanTurn And (DlgK = DK_NONE) And (Ev3N > 0) Then Ev3Next
    Else If HumanTurn And (DlgK = DK_NONE) And (CgPend <> 0) Then OpenDlg(DK_VOTE)
    Else If ((HumanP < 0) Or (AutoAll <> 0)) And (GameOver = 0) Then
    Begin
      { partie de l'IA seule : une manche apres une courte pause }
      If WaitT > 0 Then Dec(WaitT) Else RoundP := 0;
    End;
    { glissement d'une unite, puis pas suivant }
    If AnimK >= 0 Then
    Begin
      Inc(AnimT);
      If AnimT >= AnimN Then AnimK := -1;
    End
    Else If ActU >= 0 Then StepActU;
    FxStep;
    If StatusT > 0 Then Dec(StatusT);
    If (DlgK = DK_BATTLE) And (BtlKeep = 0) And (Tick - BtlT0 > 170) Then CloseDlg;
    { defilement : fleches, bords de la fenetre }
    If DlgK = DK_NONE Then
    Begin
      Sp := 10 + ZW[Zoom] Div 4;
      If KeyT[0] > 0 Then Begin ViewX := ViewX - Sp; BgDirty := True; End;
      If KeyT[1] > 0 Then Begin ViewX := ViewX + Sp; BgDirty := True; End;
      If KeyT[2] > 0 Then Begin ViewY := ViewY - Sp; BgDirty := True; End;
      If KeyT[3] > 0 Then Begin ViewY := ViewY + Sp; BgDirty := True; End;
      For K := 0 To 3 Do
        If KeyT[K] > 0 Then Dec(KeyT[K]);
      If (EdgeOn <> 0) And (MsIn <> 0) And (LDown = 0) And (MsSince(MsT) < 4000) And
         (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
      Begin
        If MsX < 4 Then Begin ViewX := ViewX - Sp; BgDirty := True; End;
        If MsX >= CW - 4 Then Begin ViewX := ViewX + Sp; BgDirty := True; End;
        If (MsY >= TopH) And (MsY < TopH + 4) Then Begin ViewY := ViewY - Sp; BgDirty := True; End;
        If MsY >= CH - 4 Then Begin ViewY := ViewY + Sp; BgDirty := True; End;
      End;
      If BgDirty Then ClampView;
    End;
    { la ville ou la technologie demandee par le tour }
    If (AdvCur >= 0) And (AdvForced = 0) And (Tick Mod 25 = 0) Then
      If Not AdvCond(AdvCur) Then AdvCur := -1;
    If HumanTurn And (DlgK = DK_NONE) And (AdvCur < 0) And (Tick Mod 50 = 0) Then AdvCheck(False);
    { fin de partie signalee aux GAMERS }
    If (GameOver <> 0) And (Reported = 0) And (GmId >= 0) And (FnGmEnd <> 0) And (HumanP >= 0) Then
    Begin
      CalcScore(HumanP);
      Dummy := DllCall(FnGmEnd, GmId, Pl[HumanP].Score, Ord(Winner = HumanP) + 1, Turn);
      Reported := 1;
    End;
  End;
  RenderAll;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitDiff(Hps);
  Dummy := WinReleasePS(Hps);
  If (Tick And 31) = 0 Then SetMarks;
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
        MouseUp(Mp1);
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
        MouseRight(Mp1);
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
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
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
{ Partie 27 : essais automatiques (/TEST)                               }
{ ==================================================================== }
{ Les essais des regles, puis une partie entre IA seulement (carte
  standard, 8 civilisations, 16 cites-etats) : temps par tranche de 50
  tours, tour le plus long, nombre de villes et d'unites. Tout est ecrit
  sur COM1. }

Var
  TestFail, TestOk, Q2, TestTurns : LongInt;

Procedure Check(B : Boolean; S : String);
Begin
  If B Then
  Begin
    Inc(TestOk);
    Log('  ok   ' + S);
  End
  Else
  Begin
    Inc(TestFail);
    Log('  ECHEC ' + S);
  End;
End;

Function CountLand : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MapN - 1 Do If IsLand(I) Then Inc(N);
  CountLand := N;
End;

Procedure TestMaps;
Var Sz, W, I, Land, Riv, Res, Nw, St, P, Mt : LongInt;
Begin
  Log('-- generateur de cartes --');
  For Sz := 0 To NSIZE - 1 Do
    For W := 0 To NWORLD - 1 Do
    Begin
      If (Sz <> 3) And (W <> 1) Then Continue;
      NewCS := -1;
      NewGame(Sz, W, SizeCiv[Sz], 3, 1, -1, 1000 + Sz * 7 + W);
      Land := CountLand; Riv := 0; Res := 0; Nw := 0; Mt := 0;
      For I := 0 To MapN - 1 Do
      Begin
        If T^[I].River <> 0 Then Inc(Riv);
        If T^[I].Res > 0 Then Inc(Res);
        If T^[I].Feat >= F_NW Then Inc(Nw);
        If T^[I].Elev = E_MOUNT Then Inc(Mt);
      End;
      St := 0;
      For P := 0 To MAXPL - 1 Do If (Pl[P].Alive <> 0) And (P <> BARB) Then Inc(St);
      Log('  ' + SizeName[Sz] + ' / ' + WorldName[W] + ' ' + IStr(MapW) + 'x' + IStr(MapH) + ' terres ' +
        IStr(Land * 100 Div MapN) + '% montagnes ' + IStr(Mt) + ' rivieres ' + IStr(Riv) + ' ressources ' + IStr(Res) +
        ' merveilles ' + IStr(Nw) + ' joueurs ' + IStr(St) + '/' + IStr(NCivs + NCSs));
      Check((Land > MapN Div 8) And (Land < MapN * 3 Div 4), 'proportion de terres');
      Check(St = NCivs + NCSs, 'tous les joueurs ont un depart');
    End;
End;

Procedure TestRules;
Var I, J, K, K2, Cn, D, Da, Dd, N, P, Tn : LongInt; Why : String;
Begin
  Log('-- regles --');
  NewCS := 0;
  NewGame(1, W_PANGAEA, 2, 3, 1, -1, 4242);
  { voisinage et distances avec bouclage }
  I := 5 * MapW + 0;
  J := Nb(I, 3);
  Check(TX(J) = MapW - 1, 'bouclage est-ouest');
  Check(HexDist(I, J) = 1, 'distance de voisin = 1');
  K := 0;
  For D := 0 To 5 Do If HexDist(I, Nb(I, D)) = 1 Then Inc(K);
  Check(K = 6, 'six voisins a distance 1');
  Check(HexDist(RingTile(I, 36), I) = 3, 'anneau 3');
  { combat : 30 x (Fa/Fd)^1,2 }
  CombatRand := 0;
  Dd := Damage(140, 80); Da := Damage(80, 140);
  Log('  dommages force 14 contre 8 : ' + IStr(Dd) + ' et ' + IStr(Da));
  Check((Dd >= 55) And (Dd <= 60) And (Da >= 14) And (Da <= 18), 'formule des dommages');
  Check(Damage(100, 100) = 30, 'forces egales : 30');
  { fondation, croissance, production }
  P := 0;
  K := -1;
  For J := 0 To NU - 1 Do If (U^[J].Alive <> 0) And (U^[J].Own = P) And (U^[J].Typ = U_SETTLER) Then K := J;
  Check(K >= 0, 'colon de depart');
  I := U^[K].Pos;
  Check(CanFoundAt(P, I, Why), 'fondation possible au depart');
  Cn := FoundCity(P, I);
  KillUnit(K);
  Check((Cn >= 0) And (Pl[P].NCity = 1) And (Pl[P].Capital = Cn), 'ville fondee, capitale');
  Check(T^[I].Owner = P + 1, 'case centrale possedee');
  N := 0;
  For J := 0 To 6 Do If T^[RingTile(I, J)].Owner = P + 1 Then Inc(N);
  Check(N = 7, 'territoire initial (7 cases)');
  Check(Not CanFoundAt(P, RingTile(I, 8), Why), 'pas de ville a 2 cases');
  SetBuild(Cn, BK_UNIT, U_WARRIOR);
  K2 := Pl[P].NUnit;
  For Tn := 1 To 30 Do
  Begin
    EconomyTurn(P); UnitsTurn(P);
  End;
  Log('  apres 30 tours : population ' + IStr(C^[Cn].Pop) + ', unites ' + IStr(Pl[P].NUnit) + ', or ' + IStr(Pl[P].Gold) +
    ', science ' + IStr(Pl[P].Sci));
  Check(C^[Cn].Pop >= 2, 'croissance de la ville');
  Check(Pl[P].NUnit > K2, 'unite produite');
  { technologies }
  GrantTech(P, TK_BRON);
  Check(HasTech(P, TK_BRON), 'technologie accordee');
  Check(Not TechAvail(P, TK_IRON) Or HasTech(P, TK_BRON), 'prerequis');
  { chemin et combat }
  K := -1;
  For J := 0 To NU - 1 Do If (U^[J].Alive <> 0) And (U^[J].Own = P) And (U^[J].Typ = U_WARRIOR) Then K := J;
  Check(K >= 0, 'guerrier');
  If K >= 0 Then
  Begin
    N := -1;
    For J := 0 To 36 Do
    Begin
      D := RingTile(U^[K].Pos, J);
      If (D >= 0) And (HexDist(D, U^[K].Pos) = 3) And IsLand(D) And Not Impassable(D) And (T^[D].UM < 0) Then N := D;
    End;
    If N >= 0 Then
    Begin
      D := FindPath(K, N, 2000, False);
      Log('  chemin a 3 cases : ' + IStr(D) + ' tour(s), ' + IStr(U^[K].PLen) + ' pas');
      Check((D >= 0) And (U^[K].PLen >= 3), 'A* trouve un chemin');
    End;
  End;
  { capture d'une ville }
  Q2 := 1;
  K2 := -1;
  For J := 0 To NU - 1 Do If (U^[J].Alive <> 0) And (U^[J].Own = Q2) And (U^[J].Typ = U_SETTLER) Then K2 := J;
  If K2 >= 0 Then
  Begin
    Cn := FoundCity(Q2, U^[K2].Pos);
    KillUnit(K2);
    DeclareWar(P, Q2);
    Check(AtWar(P, Q2) And AtWar(Q2, P), 'declaration de guerre');
    C^[Cn].HP := 0;
    K := NewUnit(U_SWORD, P, SpawnTile(C^[Cn].Pos, U_SWORD));
    CaptureCity(Cn, P, K);
    Check((C^[Cn].Alive = 0) Or (C^[Cn].Own = P), 'ville capturee (ou rasee)');
    CheckElimination;
    Check(Pl[Q2].Alive = 0, 'civilisation sans ville eliminee');
  End;
  CombatRand := 1;
End;

{ essais de la phase 2 : accords, opinion, cites-Etats, merveilles,
  victoires, combat contre une ville }
Procedure TestPhase2;
Var P, Q, R, Cs, K, Cn, Cn2, Gap, V0, O1, O2, B, I, Dd, Da, Dd2, G0 : LongInt; D : TDeal;
Begin
  Log('-- phase 2 : diplomatie, cites-Etats, merveilles, victoires, sieges --');
  NewCS := 4;
  NewGame(1, W_PANGAEA, 3, 3, 1, -1, 999);
  For K := 1 To 3 Do FullRound;
  P := 0; Q := 1; R := 2;
  Meet(P, Q); Meet(P, R); Meet(Q, R);
  DipCensus;
  { accords }
  DealClr(D);
  Pl[Q].Gold := 200;
  DealAdd(D, 1, DI_GOLD, 100);
  Check(Not AiDealOk(Q, D, P, Q, Gap), 'accord refuse : 100 or demandes sans contrepartie (ecart ' + IStr(Gap) + ')');
  DealClr(D);
  Pl[P].Gold := 500;
  DealAdd(D, 0, DI_GOLD, 300); DealAdd(D, 1, DI_OPEN, 0);
  Check(AiDealOk(Q, D, P, Q, Gap), 'accord accepte : 300 or contre le libre passage (ecart ' + IStr(Gap) + ')');
  G0 := Pl[Q].Gold;
  DealApply(P, Q, D);
  Check((Pl[P].Gold = 200) And (Pl[Q].Gold = G0 + 300), 'accord applique (or transfere)');
  { opinion et denonciation }
  O1 := Opinion(Q, P);
  Denounce(P, Q);
  O2 := Opinion(Q, P);
  Log('  opinion de ' + PlName(Q) + ' : ' + IStr(O1) + ' puis ' + IStr(O2) + ' apres la denonciation');
  Check(O2 < O1, 'la denonciation fait baisser l''opinion');
  { cites-Etats : don, alliance, declin, quete }
  Cs := -1;
  For K := MAXCIV To MAXCIV + MAXCS - 1 Do
    If (Cs < 0) And (Pl[K].Alive <> 0) And (Pl[K].NCity > 0) Then Cs := K;
  Check(Cs >= 0, 'cite-Etat presente');
  If Cs >= 0 Then
  Begin
    Meet(P, Cs);
    Pl[P].Gold := 3000;
    V0 := Rel^[Cs, P].Infl;
    K := CsGift(P, Cs, 250);
    Check(Rel^[Cs, P].Infl > V0, 'don d''or : influence ' + IStr(V0) + ' -> ' + IStr(Rel^[Cs, P].Infl));
    For K := 1 To 6 Do If Rel^[Cs, P].Infl < CS_ALLY + 20 Then I := CsGift(P, Cs, 250);
    Check(Pl[Cs].Ally = P, 'alliance avec la cite-Etat (influence ' + IStr(Rel^[Cs, P].Infl) + ')');
    V0 := Rel^[Cs, P].Infl;
    For K := 1 To 5 Do CsRound;
    Check(Rel^[Cs, P].Infl < V0, 'l''influence decroit avec le temps (' + IStr(V0) + ' -> ' + IStr(Rel^[Cs, P].Infl) + ')');
    Pl[Cs].QuestK := QK_NONE;
    CsNewQuest(Cs);
    Check(Pl[Cs].QuestK <> QK_NONE, 'quete de la cite-Etat : ' + IStr(Pl[Cs].QuestK));
  End;
  { merveilles : exclusivite }
  Cn := Pl[P].Capital; Cn2 := Pl[Q].Capital;
  Check((Cn >= 0) And (Cn2 >= 0), 'capitales');
  If (Cn >= 0) And (Cn2 >= 0) Then
  Begin
    B := B_FIRSTWONDER;
    GrantTech(P, BTech[B]); GrantTech(Q, BTech[B]);
    Check(CanBuildBld(Cn, B) And CanBuildBld(Cn2, B), 'merveille disponible pour deux civilisations');
    C^[Cn].BuildK := BK_BLD; C^[Cn].BuildI := B; C^[Cn].Prod := BuildCost(Cn, BK_BLD, B);
    CompleteBuild(Cn);
    Check(BldOwner[B] = Cn, 'merveille achevee : ' + BName[B]);
    Check(Not CanBuildBld(Cn2, B), 'merveille du monde exclusive');
    Check(CountWorldWonders(P) = 1, 'compte des merveilles');
    { victoire scientifique }
    GameOver := 0; Winner := -1;
    C^[Cn].B[B_APOLLO] := 1;
    For K := 0 To NSHIP - 1 Do C^[Cn].B[B_SHIP1 + K] := 1;
    CheckVictory;
    Check((GameOver = 1) And (Winner = P) And (WinKind = WK_SCI), 'victoire scientifique (4 pieces dans la capitale)');
    For K := 0 To NSHIP - 1 Do C^[Cn].B[B_SHIP1 + K] := 0;
    { victoire culturelle }
    GameOver := 0; Winner := -1;
    V0 := Turn;
    Turn := MaxI(Turn, 101);
    For K := 0 To MAXCIV - 1 Do Begin Pl[K].Cult := 1000; Pl3[Q].TourAcc[K] := 0; End;
    CheckVictory;
    Check(GameOver = 0, 'pas de victoire culturelle sans influence');
    For K := 0 To MAXCIV - 1 Do Pl3[Q].TourAcc[K] := 1200;
    CheckVictory;
    Check((GameOver = 1) And (Winner = Q) And (WinKind = WK_CULT), 'victoire culturelle (influente sur toutes les civilisations)');
    For K := 0 To MAXCIV - 1 Do Pl3[Q].TourAcc[K] := 0;
    Turn := V0;
    Pl[Q].Cult := 100;
    { victoire diplomatique }
    GameOver := 0; Winner := -1;
    GrantTech(P, TK_MOND);
    For K := MAXCIV To MAXCIV + MAXCS - 1 Do If Pl[K].Alive <> 0 Then Pl[K].Ally := P;
    Turn := (Turn Div 10 + 1) * 10;
    CheckVictory;
    Log('  Congres : ' + IStr(VoteV[P]) + ' voix pour ' + PlName(P) + ', ' + IStr(VoteNeed) + ' necessaires');
    Check((GameOver = 1) And (Winner = P) And (WinKind = WK_DIPLO), 'victoire diplomatique (Congres mondial)');
    For K := MAXCIV To MAXCIV + MAXCS - 1 Do Pl[K].Ally := -1;
    GameOver := 0; Winner := -1;
    { combat contre une ville : un guerrier n'entame qu'a peine les murs,
      une catapulte fait bien plus de degats }
    DeclareWar(P, Q);
    I := SpawnTile(C^[Cn2].Pos, U_WARRIOR);
    If (I >= 0) And (HexDist(I, C^[Cn2].Pos) > 1) Then I := -1;
    If I >= 0 Then
    Begin
      K := NewUnit(U_WARRIOR, P, I);
      PredictAttack(K, C^[Cn2].Pos, Dd, Da);
      KillUnit(K);
      K := NewUnit(U_CATAPULT, P, I);
      PredictAttack(K, C^[Cn2].Pos, Dd2, Da);
      KillUnit(K);
      Log('  ville de force ' + IStr(CityStrength(Cn2)) + ' (' + IStr(C^[Cn2].HP) + ' PV) : guerrier ' + IStr(Dd) + ', catapulte ' + IStr(Dd2));
      Check((Dd < 40) And (Dd2 > Dd * 2), 'il faut des engins de siege contre une ville');
    End;
    Check(AiArmyCap(P) <= 4 + Pl[P].NCity * 3 + Pl[P].Era, 'armee de l''IA bornee par le nombre de villes');
  End;
  GameOver := 0; Winner := -1;
End;

Var TestSeed : LongInt;

{ statistiques de la phase 3 (journal de la partie IA) }
Procedure LogPhase3;
Var P, Tm, Tp, Im, Ip, N : LongInt;
Begin
  Tm := 0; Tp := -1; Im := 0; Ip := -1;
  For P := 0 To MAXCIV - 1 Do
    If Pl[P].Alive <> 0 Then
    Begin
      If Pl3[P].Tour > Tm Then Begin Tm := Pl3[P].Tour; Tp := P; End;
      N := InflCount(P);
      If N > Im Then Begin Im := N; Ip := P; End;
    End;
  Log('      politiques ' + IStr(StatPol) + ' religions ' + IStr(NRelg) + ' pantheons ' + IStr(PantN) + ' conversions ' + IStr(StatConv) +
    ' illustres ' + IStr(StatGP) + ' oeuvres ' + IStr(StatGW) + ' routes ' + IStr(StatRoutes) + ' (pillees ' + IStr(StatPill) + ')' +
    ' congres ' + IStr(CgSess) + ' res. ' + IStr(CgRes) + ' tourisme max ' + IStr(Tm) + ' influent sur ' + IStr(Im) +
    ' ; barbares : primes ' + IStr(StatBounty) + ' raids ' + IStr(StatRaid) + ' navires ' + IStr(StatBShip));
End;

Procedure TestAiGame(Turns : LongInt);
Var Tn, T0, T1, Dt, SliceMs, SliceMax, MaxMs, MaxT, P, K, Nc2, Nu2, Alive, Cs, Tech, Pop, Wars, J : LongInt;
Begin
  Log('-- partie IA : carte standard, 8 civilisations, 16 cites-etats --');
  NewCS := 16;
  NewGame(3, W_CONTINENTS, 8, 3, 1, -1, TestSeed);
  MaxTurn := Turns + 10;
  AiBudget := 400;
  Log('  carte ' + IStr(MapW) + 'x' + IStr(MapH) + ', joueurs ' + IStr(NCivs) + ' + ' + IStr(NCSs));
  SliceMs := 0; SliceMax := 0; MaxMs := 0; MaxT := 0;
  T0 := NowMs;
  For Tn := 1 To Turns Do
  Begin
    T1 := NowMs;
    FullRound;
    Dt := MsSince(T1);
    SliceMs := SliceMs + Dt;
    If Dt > SliceMax Then SliceMax := Dt;
    If Dt > MaxMs Then Begin MaxMs := Dt; MaxT := Turn; End;


    If Tn Mod 50 = 0 Then
    Begin
      Nc2 := 0; Nu2 := 0; Alive := 0; Cs := 0; Pop := 0; Wars := 0;
      For K := 0 To NC - 1 Do If C^[K].Alive <> 0 Then Begin Inc(Nc2); Pop := Pop + C^[K].Pop; End;
      For K := 0 To NU - 1 Do If U^[K].Alive <> 0 Then Inc(Nu2);
      For P := 0 To MAXCIV - 1 Do If Pl[P].Alive <> 0 Then Inc(Alive);
      For P := MAXCIV To MAXCIV + MAXCS - 1 Do If Pl[P].Alive <> 0 Then Inc(Cs);
      For P := 0 To MAXCIV - 1 Do For J := P + 1 To MAXCIV - 1 Do If (Pl[P].Alive <> 0) And (Pl[J].Alive <> 0) And (Rel^[P, J].War <> 0) Then Inc(Wars);
      Tech := 0;
      For P := 0 To MAXCIV - 1 Do If Pl[P].Alive <> 0 Then Tech := MaxI(Tech, CountTechs(P));
      Log('  tours ' + IStr(Tn - 49) + '-' + IStr(Tn) + ' : ' + IStr(SliceMs) + ' ms (moy. ' + IStr(SliceMs Div 50) +
        ' ms/tour, max ' + IStr(SliceMax) + ') ' + YearStr(Turn) + ' villes ' + IStr(Nc2) + ' pop ' + IStr(Pop) +
        ' unites ' + IStr(Nu2) + ' civs ' + IStr(Alive) + ' CE ' + IStr(Cs) + ' guerres ' + IStr(Wars) + ' techs max ' + IStr(Tech));
      Log('      fondees ' + IStr(StatFound) + ' prises ' + IStr(StatCapt) + ' rasees ' + IStr(StatRazed) + ' armees ' + IStr(StatOps) + ' sieges ' + IStr(StatSiege) + ' assauts ' + IStr(StatCityAtt) + ' (c.a.c. ' + IStr(StatMelC) + ') elim ' + IStr(StatElim) + ' licencies ' + IStr(StatTrim));
      LogPhase3;
      SliceMs := 0; SliceMax := 0;
    End;
  End;
  Dt := MsSince(T0);
  Log('  total ' + IStr(Turns) + ' tours : ' + IStr(Dt) + ' ms ; tour le plus long : ' + IStr(MaxMs) + ' ms (tour ' + IStr(MaxT) + ')');
  Log('  A* : ' + IStr(PathCalls) + ' recherches, ' + IStr(PathNodes) + ' noeuds ; unites sautees (budget) : ' + IStr(StatSkip));
  For P := 0 To MAXCIV - 1 Do
    If P < NCivs Then
    Begin
      If Pl[P].Alive <> 0 Then CalcScore(P);
      Log('  ' + CivName[Pl[P].Civ] + ' : ' + IStr(Pl[P].NCity) + ' villes, ' + IStr(Pl[P].NUnit) + ' unites, ' +
        IStr(CountTechs(P)) + ' techs, ' + EraName[Pl[P].Era] + ', or ' + IStr(Pl[P].Gold) + ', score ' + IStr(Pl[P].Score));
      Log('      culture ' + IStr(Pl[P].Cult) + ', merv. ' + IStr(CountWorldWonders(P)) + ', vaisseau ' + IStr(ShipParts(P) + Ord(CivHasBld(P, B_APOLLO)) * 10) + ', voix ' + IStr(Delegates(P)) +
        ', IA ' + IStr(StatAiMs[P]) + ' ms, victoires ' + IStr(Pl[P].Kills) + ', pertes ' + IStr(Pl[P].Losses) +
        Copy(' (eliminee)', 1, 11 * Ord(Pl[P].Alive = 0)));
    End;
  If Winner >= 0 Then Log('  vainqueur : ' + PlName(Winner) + ' (' + WinName[WinKind] + ', tour ' + IStr(WinTurn) + ')');
  Log('  votes du Congres : ' + IStr(VoteCount) + ' ; seuil de culture ' + IStr(CultNeed));
  Check(Turn >= Turns, 'partie menee a son terme');
End;

{ ---- essais de la phase 3 ---- }
Procedure TestPhase3;
Var P, Q, Cn, Cn2, Cn3, K, I, V, V0, N, R, Ku, B, G0, F0, Tr : LongInt; S : String; Ok : Boolean;
Begin
  Log('-- phase 3 : politiques, religion, personnages illustres, commerce, Congres --');
  NewCS := 4;
  NewGame(1, W_PANGAEA, 3, 3, 1, -1, 4242);
  For K := 1 To 4 Do FullRound;
  P := 0; Q := 1;
  Meet(P, Q); Meet(P, 2); Meet(Q, 2);
  Cn := Pl[P].Capital; Cn2 := Pl[Q].Capital;
  Check((Cn >= 0) And (Cn2 >= 0), 'capitales des deux civilisations');
  If (Cn < 0) Or (Cn2 < 0) Then Exit;
  { politiques sociales }
  V0 := PolicyCostOf(P);
  Check(PolAvail(P, BR_TRAD * NPB) And Not PolAvail(P, BR_TRAD * NPB + 1), 'ouverture de la branche avant ses politiques');
  Check(Not PolAvail(P, BR_RATIO * NPB), 'Rationalisme verrouill'#130' avant la Renaissance');
  Pl3[P].CultPool := 100000;
  CityYields(Cn); V := C^[Cn].YC;
  AdoptPolicy(P, BR_TRAD * NPB, True);
  CityYields(Cn);
  Check(C^[Cn].YC >= V + 3, 'Tradition : +3 culture dans la capitale (' + IStr(V) + ' -> ' + IStr(C^[Cn].YC) + ')');
  Check(PolicyCostOf(P) > V0, 'co'#150't croissant des politiques (' + IStr(V0) + ' -> ' + IStr(PolicyCostOf(P)) + ')');
  For K := 1 To 5 Do AdoptPolicy(P, BR_TRAD * NPB + K, True);
  Check(PolHas(P, BR_TRAD * NPB + 6), 'branche achev'#130'e automatiquement');
  { ideologie }
  V0 := Pl[P].Era;
  Pl[P].Era := 4;
  Check(IdeoReady(P), 'id'#130'ologie '#133' l'''#138're industrielle');
  ChooseIdeo(P, 2);
  Check(TenAvail(P, 0) And Not TenAvail(P, 5), 'principe de niveau 2 verrouill'#130);
  AdoptTenet(P, 0, True); AdoptTenet(P, 1, True);
  Check(TenAvail(P, 5), 'niveau 2 ouvert par deux principes de niveau 1');
  Check(PE(P, EF_XP) >= 50, 'principe appliqu'#130' (exp'#130'rience +' + IStr(PE(P, EF_XP)) + ' %)');
  Pl[P].Era := V0;
  { religion }
  Pl[P].Faith := 1000;
  K := FreeBelief(BL_PANTH, 0);
  AdoptPantheon(P, K);
  Check((Pl3[P].Pantheon = K) And BelTaken(K), 'panth'#130'on adopt'#130' et r'#130'serv'#130' : ' + BelName[K]);
  R := FoundRelig(P, Cn, 0, 14, 20);
  Check((R >= 0) And (CityRel(Cn) = R), 'religion fond'#130'e, ville sainte convertie');
  Cn3 := -1;
  For I := 0 To MapN - 1 Do
    If (Cn3 < 0) And (HexDist(C^[Cn].Pos, I) >= 5) And (HexDist(C^[Cn].Pos, I) <= 7) And CanFoundAt(P, I, S) Then
      Cn3 := FoundCity(P, I);
  Check(Cn3 >= 0, 'deuxi'#138'me ville fond'#130'e');
  If Cn3 >= 0 Then
  Begin
    For K := 1 To 40 Do RelRound;
    Check(CityRel(Cn3) = R, 'propagation par la pression (' + IStr(C^[Cn3].RelP[R]) + ')');
  End;
  Pl[P].Faith := 5000;
  Ku := FaithBuy(Cn, U_MISSION);
  Check((Ku >= 0) And (U^[Ku].Cargo = R), 'missionnaire achet'#130' avec la foi');
  If Ku >= 0 Then
  Begin
    For K := 0 To NRELMAX - 1 Do C^[Cn2].RelP[K] := 0;
    SpreadAt(Ku, Cn2);
    Check(CityRel(Cn2) = R, 'missionnaire : ' + C^[Cn2].Name + ' convertie');
  End;
  RelRound;
  Check(Relg[R].NCit >= 2, 'villes fid'#138'les : ' + IStr(Relg[R].NCit));
  { personnages illustres }
  SpawnGreat(P, GP_ENG, Cn);
  Ku := GpLastK;
  Check((U^[Ku].Typ = U_GREAT) And (U^[Ku].Cargo = GP_ENG), 'ing'#130'nieur illustre : ' + GPNameOf(Ku));
  V0 := C^[Cn].Prod;
  Ok := GPAction(Ku, 2);
  Check(Ok And (C^[Cn].Prod > V0), 'acc'#130'l'#130'ration de la production (' + IStr(V0) + ' -> ' + IStr(C^[Cn].Prod) + ')');
  C^[Cn].B[B_MUSEUM] := 1;
  SpawnGreat(P, GP_ART, Cn);
  Ku := GpLastK;
  V0 := GwTotal(P);
  Ok := GPAction(Ku, 1);
  Check(Ok And (GwTotal(P) = V0 + 1), 'chef-d''oeuvre plac'#130' (' + IStr(GwSlots(Cn, 0)) + ' emplacements d''art)');
  Pl[P].GPPts[GP_SCI] := GPCost(P, GP_SCI);
  N := StatGP;
  GPTurn(P);
  Check(StatGP = N + 1, 'naissance par les points de personnages');
  SpawnGreat(P, GP_SCI, Cn);
  Ku := GpLastK;
  I := GpSite(P);
  If I >= 0 Then
  Begin
    LiftFromTile(Ku); U^[Ku].Pos := I; PlaceOnTile(Ku);
    Ok := GPAction(Ku, 1);
    TileYield(I, P, V, V0, N, G0, F0, Tr);
    Check(Ok And (T^[I].Imp = I_ACADEMY) And (G0 >= 3), 'acad'#130'mie : ' + IStr(G0) + ' science sur la case');
  End;
  { routes commerciales }
  GrantTech(P, TK_ELEV);
  Check(TradeFree(P) >= 1, 'emplacement de route commerciale');
  Ku := CityMakeUnit(Cn, U_CARAVAN);
  Check(Ku >= 0, 'caravane form'#130'e');
  If Ku >= 0 Then
  Begin
    LiftFromTile(Ku); U^[Ku].Pos := C^[Cn].Pos; PlaceOnTile(Ku);
    TradeDests(Ku, Cn);
    If TdN > 0 Then S := C^[TdC[0]].Name + ', ' + IStr(TdG[0]) + ' or, ' + IStr(TdR[0]) + ' nourriture' Else S := '';
    Check(TdN > 0, 'destinations : ' + IStr(TdN) + ' (' + S + ')');
    If TdN > 0 Then
    Begin
      B := TdC[0];
      Ok := OpenRoute(Ku, Cn, B, TR_FOOD);
      Tr := -1;
      For K := 0 To NTrd - 1 Do If (Trd[K].Alive <> 0) And (Trd[K].FromC = Cn) Then Tr := K;
      Check(Ok And (Tr >= 0), 'route '#130'tablie (' + IStr(Trd[MaxI(0, Tr)].Len) + ' cases)');
      G0 := Pl[P].Gold; F0 := C^[B].Food;
      TradeTurn(P);
      Check((Pl[P].Gold > G0) Or (C^[B].Food > F0), 'revenu de la route');
      If (Tr >= 0) And (Trd[Tr].Len > 2) Then
      Begin
        I := Trd[Tr].Path[1];
        If T^[I].UM < 0 Then
        Begin
          K := NewUnit(U_WARRIOR, BARB, I);
          TradeTurn(P);
          Check(Trd[Tr].Alive = 0, 'route pill'#130'e par les barbares');
          If K >= 0 Then KillUnit(K);
        End;
      End;
    End;
  End;
  { tourisme et influence }
  Pl[Q].Cult := 1000;
  Pl3[P].TourAcc[Q] := 2500;
  Check(InflPct(P, Q) = 250, 'influence culturelle : ' + InflName(InflPct(P, Q)));
  { combat : general illustre }
  SpawnGreat(P, GP_GEN, Cn);
  Ku := GpLastK;
  K := NewUnit(U_WARRIOR, P, U^[Ku].Pos);
  If K >= 0 Then
  Begin
    Check(Phase3Power(K, True, -1) >= 15, 'g'#130'n'#130'ral illustre : +' + IStr(Phase3Power(K, True, -1)) + ' % au combat');
    KillUnit(K);
  End;
  { Congres mondial }
  For K := 0 To 2 Do Pl[K].Era := MaxI(Pl[K].Era, 3);
  CgRound;
  Check(CgOn <> 0, 'Congr'#138's mondial fond'#130' (h'#147'te : ' + PlName(CgHost) + ')');
  CgNext := Turn;
  CgRound;
  Check(CgSess = 1, 'session : ' + CgPropText(CgLast, CgArg) + ' (' + IStr(CgYes) + ' pour, ' + IStr(CgNo) + ' contre)');
  Check(CgDelegates(CgHost) >= 3, 'd'#130'l'#130'gu'#130's de l''h'#147'te : ' + IStr(CgDelegates(CgHost)));
  { barbares actifs : prime, pillage d'un amenagement, navire pirate }
  G0 := Pl[P].Gold; N := StatBounty;
  OnKill(P, U_WARRIOR, BARB);
  Check((Pl[P].Gold > G0) And (StatBounty = N + 1), 'prime pour un barbare abattu (+' + IStr(Pl[P].Gold - G0) + ' or)');
  Ok := False;
  For I := 0 To MapN - 1 Do
    If Not Ok And (T^[I].Owner = P + 1) And (T^[I].Imp > I_NONE) And (T^[I].Imp <> I_BARBCAMP) And (T^[I].Imp <> I_RUINS) And
      ((T^[I].Flags And TF_CITY) = 0) And (T^[I].UM < 0) And (T^[I].UC < 0) Then
    Begin
      T^[I].Pill := 0;
      K := NewUnit(U_WARRIOR, BARB, I);
      If K >= 0 Then
      Begin
        Ok := True;
        Pl[P].Gold := 100; N := StatRaid;
        BarbRaid(K);
        Check(((T^[I].Pill And 1) <> 0) And (Pl[P].Gold < 100) And (StatRaid = N + 1), 'raid barbare : am'#130'nagement pill'#130', ' + IStr(100 - Pl[P].Gold) + ' or vol'#130's');
        KillUnit(K);
      End;
    End;
  If Not Ok Then Log('  (pas d''am'#130'nagement libre pour le raid barbare)');
  { enregistrement puis relecture en memoire (Phase3IO dans GameIO) }
  SavAlloc;
  If SavRaw <> Nil Then
  Begin
    V0 := Pl3[P].Pantheon; N := NTrd; V := CgSess; R := NRelg; B := Pl3[P].Tour; K := Relg[0].NCit;
    SavPos := 0; SavOk := True;
    GameIO(True);
    Ok := SavOk;
    Pl3[P].Pantheon := -1; NTrd := 0; CgSess := 0; NRelg := 0; Pl3[P].Tour := -5; Relg[0].NCit := -7;
    SavPos := 0;
    GameIO(False);
    Check(Ok And SavOk And (Pl3[P].Pantheon = V0) And (NTrd = N) And (CgSess = V) And (NRelg = R) And (Pl3[P].Tour = B) And (Relg[0].NCit = K),
      'enregistrement et relecture de la phase 3 (' + IStr(SavPos) + ' octets)');
  End;
  Check((UFlags[BarbShipType] And UF_SEA) <> 0, 'navire pirate de l'''#130'poque : ' + UName[BarbShipType]);
End;
End;
Procedure RunTests;
Begin
  TestMode := 1;
  TestOk := 0; TestFail := 0;
  Log('IMPERIUM /TEST');
  InitPow; InitGrowth;
  TestMaps;
  TestRules;
  TestPhase2;
  TestPhase3;
  TestAiGame(TestTurns);
  Log('IMPERIUM /TEST : ' + IStr(TestOk) + ' reussis, ' + IStr(TestFail) + ' echecs');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Flg, ScW, ScH, FrW, FrH, M, K, E, X, Y, AutoArg, AdvArg, SizeArg : LongInt;
  DTim : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  Dummy := DosGetDateTime(LongInt(@DTim));
  Seed := DTim[0] * 3600 + DTim[1] * 60 + DTim[2] + DTim[3] * 7919;
  Client := 0; Frame := 0; Scr := Nil; Bg := Nil; PrvB := Nil; PrvOk := 0;
  BattleOn := 1; MusicOn := 1; BtlKeep := 0; BtlN := 0; BtlFige := 0;
  SoundOn := 1; TestMode := 0; Modal := 0; AutoAll := 0; MenuUp := 0; MenuStale := 0; WasActive := 1;
  CW := CWant; CH := CHWant; FontH := 0; GmId := -1; Reported := 1; AutoArg := 0; AdvArg := 0; SizeArg := 2;
  DlgK := DK_NONE; SelU := -1; SelC := -1; ActU := -1; AnimK := -1; HoverT := -1; PvU := -2; RoundP := -1;
  AdvOn := 1; AdvMask := 0; AdvCur := -1; EdgeOn := 0; FastAI := 0; MiniOn := 1; Zoom := 1; TechGoal := -1;
  GridOn := False; YieldOn := False; ResOn := True; CapturePend := -1; AutoSaveOn := 1;
  NewSel[0] := 0; NewSel[1] := 2; NewSel[2] := W_CONTINENTS; NewSel[3] := 3; NewSel[4] := 1; NewSel[5] := 5;
  TestTurns := 300; TestSeed := 777; GalArg := 0; MoodArg := MO_NEUTRAL; DiploArg := -1; SceneArg := SC_GREET; CsArg := -1; EcranArg := 0;
  For K := 0 To 3 Do KeyT[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then
    Begin
      Val(Copy(S, 7, 20), Seed, E);
      TestSeed := Seed;
    End;
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/TEST:') Then
    Begin
      Val(Copy(S, 7, 20), TestTurns, E);
      TestMode := 1;
    End;
    If S = '/TEST' Then TestMode := 1;
    If S = '/AUTO' Then AutoArg := 1;
    If S = '/JOUEUR' Then AutoArg := 2;
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/AVANCE:') Then Val(Copy(S, 9, 20), AdvArg, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/TAILLE:') Then Val(Copy(S, 9, 20), SizeArg, E);
    If S = '/NOSOUND' Then SoundOn := 0;
    If (Length(S) > 9) And (Copy(S, 1, 9) = '/GALERIE:') Then Val(Copy(S, 10, 20), GalArg, E);
    If (Length(S) > 8) And (Copy(S, 1, 8) = '/HUMEUR:') Then Val(Copy(S, 9, 20), MoodArg, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/DIPLO:') Then Val(Copy(S, 8, 20), DiploArg, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/SCENE:') Then Val(Copy(S, 8, 20), SceneArg, E);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/FIGE:') Then Val(Copy(S, 7, 20), BtlFige, E);
    If (Length(S) > 4) And (Copy(S, 1, 4) = '/CS:') Then Val(Copy(S, 5, 20), CsArg, E);
    If (Length(S) > 7) And (Copy(S, 1, 7) = '/ECRAN:') Then Val(Copy(S, 8, 20), EcranArg, E);
  End;
  InitSin;
  InitPal;
  InitPow; InitGrowth;
  If TestMode <> 0 Then
  Begin
    SoundOn := 0;
    RunTests;
    Halt(0);
  End;
  SetSavDir;
  GmLoad;
  PadLoad;
  MakeSounds;
  MdmInit;
  Scr := MemGet(MaxVW * MaxVH);
  Bg := MemGet(MaxVW * MaxVH);
  PrvB := MemGet(MaxVW * MaxVH);
  SprBuf := MemGet(SPRMEM);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If (Scr = Nil) Or (Bg = Nil) Or (SprBuf = Nil) Then
  Begin
    Dummy := Ask('M'#130'moire insuffisante pour Imperium.', 'Imperium', MB_OK Or MB_WARNING);
    Halt(1);
  End;
  LoadFont;
  MakeFont8;
  LoadCfg;
  SprFlush; MakeTextures; MakeHexTables; InitRender;
  PalToBmi;
  Resize(CWant, CHWant);
  StartGame(False);
  If (DiploArg >= 0) Or (CsArg >= 0) Or (EcranArg > 0) Then DiploTestStart
  Else If GalArg > 0 Then
  Begin
    { /GALERIE:n : la galerie des dirigeants sur le portrait n (essais, captures) }
    OpenDlg(DK_LEADERS);
    GalWho := Clamp(GalArg - 1, 0, NGAL - 1); GalMood := Clamp(MoodArg, 0, NMOOD - 1); GalT0 := 0;
  End
  Else If AutoArg = 0 Then OpenDlg(DK_NEW)
  Else
  Begin
    { partie de l'IA seule ; /AVANCE:n joue d'abord n tours d'un coup }
    SizeArg := Clamp(SizeArg, 0, NSIZE - 1);
    { /JOUEUR : partie avec une civilisation humaine jouee par l'IA
      (mode automatique) : brouillard, combats animes, ecrans du joueur }
    If AutoArg = 2 Then
    Begin
      NewGame(SizeArg, W_CONTINENTS, SizeCiv[SizeArg], 3, 1, Seed Mod NCIV, Seed);
      AutoAll := 1;
    End
    Else NewGame(SizeArg, W_CONTINENTS, SizeCiv[SizeArg], 3, 1, -1, Seed);
    TitleMode := 0;
    For K := 1 To AdvArg Do
      If GameOver = 0 Then FullRound;
    RoundP := 0;
    For K := NC - 1 DownTo 0 Do
      If (C^[K].Alive <> 0) And (C^[K].Pop >= 3) And ((HumanP < 0) Or (C^[K].Own = HumanP)) Then CenterOn(C^[K].Pos);
    BgDirty := True; MiniDirty := True;
  End;
  Dummy := WinRegisterClass(Hab, Z('IMPERIUM'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('IMPERIUM'), Z2('Imperium'), 0, 0, 0, LongInt(@Client));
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
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  PadQuiet;
  Dummy := WinDestroyWindow(Frame);
END.
